extends Node
class_name AudioDirector
## Layered, pitch-varied audio (playbook §4.4). Every cue has multiple random
## layers + pitch jitter so it never repeat-fatigues; combo pitch RISES with
## progress so progress is audible. Music loops under everything and ducks
## briefly on big impacts.

const SFX := "res://assets/audio/sfx/"
const UI := "res://assets/audio/ui/"
const JIN := "res://assets/audio/jingles/"
const MUSIC := "res://assets/audio/music/bash_theme.ogg"
## Bölge-özel müzik (4 bölge = 4 gerçek parça; Kevin MacLeod CC-BY, lisans README'de):
## 0 sabah-ferah "Run Amok" · 1 günbatımı-parti "Monkeys Spinning Monkeys" ·
## 2 bulutlu-çarşı "Fluffing a Duck" · 3 gece-neon "Sneaky Snitch"
const REGION_MUSIC := [
	"res://assets/audio/music/bash_theme.ogg",
	"res://assets/audio/music/bash_bolge_parti.ogg",
	"res://assets/audio/music/bash_bolge_carsi.ogg",
	"res://assets/audio/music/bash_bolge_gece.ogg",
]

var _banks: Dictionary = {}       # cue -> Array[AudioStream]
var _players: Array = []          # pooled one-shot players
var _pool_i := 0
var _music: AudioStreamPlayer
var _duck := 0.0

func _ready() -> void:
	add_to_group("audio")
	_bank("break_wood", SFX, ["impactWood_medium_000", "impactWood_medium_001", "impactWood_medium_002"])
	# ── MALZEME BANKALARI (2026-08-20) ─────────────────────────────────────
	# ÖLÇÜLEN KUSUR: `play_impact` her kırılmada `break_wood` çalıyordu —
	# **64 prop ailesinin hepsi tahta sesi çıkarıyordu.** Cam da tahta gibi
	# çatırdıyor, metal de. Kırma bu oyunun ÇEKİRDEK FİİLİ; en çok
	# tekrarlanan anın tek sesi olması en pahalı kusurdur.
	#
	# Aynı kusur bibo-market'te zincir sesleri için ölçülüp düzeltilmişti.
	# Aileler `prop_families.json`'daki `malzeme` alanından geliyor.
	_bank("kir_tahta", SFX, ["impactWood_medium_000", "impactWood_medium_001", "impactWood_medium_002"])
	_bank("kir_metal", SFX, ["impactMetal_medium_000", "impactMetal_medium_001", "impactMetal_medium_002"])
	_bank("kir_cam", SFX, ["impactGlass_light_000", "impactGlass_light_001", "impactGlass_light_002"])
	_bank("kir_kumas", SFX, ["impactSoft_medium_000", "impactSoft_medium_001", "impactSoft_medium_002"])
	# `impactMining` yalnız İKİ dosya taşıyor (_000, _001); üçüncüsünü
	# yazmak taşın üçte bir ihtimalle SESSİZ kırılması demekti — test
	# yakaladı. Ağır plaka hem üç varyantlı hem de taş için daha doğru.
	_bank("kir_tas", SFX, ["impactPlate_heavy_000", "impactPlate_heavy_001", "impactPlate_heavy_002"])
	_bank("kir_plastik", SFX, ["impactTin_medium_000", "impactTin_medium_001", "impactTin_medium_002"])
	_bank("break_heavy", SFX, ["impactWood_heavy_000", "impactWood_heavy_001", "impactWood_heavy_002"])
	_bank("hit_soft", SFX, ["impactSoft_medium_000", "impactSoft_medium_001", "impactSoft_medium_002"])
	_bank("bop", SFX, ["impactSoft_heavy_000", "impactSoft_heavy_001", "impactSoft_heavy_002"])
	_bank("slam", SFX, ["impactPlate_medium_000", "impactPlate_medium_001", "impactPlate_medium_002"])
	_bank("land", SFX, ["impactWood_light_000", "impactWood_light_001", "impactWood_light_002"])
	_bank("combo_blip", UI, ["click_001", "click_002"])
	_bank("ui_click", UI, ["click_001", "select_001"])
	_bank("win", JIN, ["jingles_NES00", "jingles_HIT00"])
	_bank("fail", JIN, ["jingles_SAX00", "jingles_SAX01"])

	for i in 10: # one-shot pool
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_players.append(p)

	call_deferred("_setup_music")   # main._ready görev tipini yazdıktan SONRA oku

func _setup_music() -> void:
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	# bölge-özel parça (boss görevinde override kazanır)
	var mpath := String(REGION_MUSIC[int(SaveBus.get_value("bash_arena", 0)) % REGION_MUSIC.size()])
	if not ResourceLoader.exists(mpath):
		mpath = MUSIC
	if String(SaveBus.get_value("bash_music_override", "")) != "":
		mpath = String(SaveBus.get_value("bash_music_override", ""))
	var m: AudioStream = load(mpath) if ResourceLoader.exists(mpath) else null
	if m:
		_music.stream = m
		_music.volume_db = -12.0
		add_child(_music)
		_music.add_to_group("game_music")
		_music.finished.connect(_music.play) # manual loop (gerçek parça — pitch hilesi kalktı)
		_music.play()

	call_deferred("_connect_signals")

func _connect_signals() -> void:
	var mission := get_tree().get_first_node_in_group("mission")
	if mission and mission.has_signal("finished") and not mission.finished.is_connected(_on_mission_finished):
		mission.finished.connect(_on_mission_finished)
	var hype := get_tree().get_first_node_in_group("hype")
	if hype and hype.has_signal("changed") and not hype.changed.is_connected(_on_hype_changed):
		hype.changed.connect(_on_hype_changed)

func _process(delta: float) -> void:
	if _music == null:
		return
	if _duck > 0.0:
		_duck -= delta
		_music.volume_db = -18.0
	else:
		_music.volume_db = move_toward(_music.volume_db, -12.0, delta * 20.0)

## Called by ImpactFeedback with the same impulse/tags — audio joins the stack.
func play_impact(impulse: float, tags: Array) -> void:
	var t := clampf(impulse / 12.0, 0.0, 1.0)
	if tags.has("slam") or tags.has("kill"):
		play("slam", 0.9 + t * 0.2)
		play("break_heavy", 0.8)
		_duck = 0.5
	elif tags.has("break"):
		# MALZEME ETİKETİ VARSA ONA GÖRE ÇAL. Etiket yoksa eski davranış
		# (tahta) sürer — veri eksikse ses kesilmemeli.
		var banka := "break_wood"
		for m in ["tahta", "metal", "cam", "kumas", "tas", "plastik"]:
			if tags.has(m):
				banka = "kir_" + m
				break
		play(banka, randf_range(0.95, 1.1))
		_duck = 0.2
	elif tags.has("hit"):
		play("hit_soft", randf_range(0.95, 1.15))
	else:
		play("land", randf_range(0.9, 1.05))

func _on_hype_changed(_score: int, combo: int) -> void:
	if combo > 1:
		# progression-encoded pitch: the chain is audible
		play("combo_blip", clampf(0.9 + float(combo) * 0.07, 0.9, 2.2))

func _on_mission_finished(won: bool, _medal: String) -> void:
	if _music:
		_music.stop()
	play("win" if won else "fail", 1.0)

func play(cue: String, pitch: float = 1.0) -> void:
	var bank: Array = _banks.get(cue, [])
	if bank.is_empty():
		return
	var p: AudioStreamPlayer = _players[_pool_i % _players.size()]
	_pool_i += 1
	p.stream = bank[randi() % bank.size()]
	p.pitch_scale = pitch * randf_range(0.97, 1.03)
	# Havuz paylaşımlı: bus çalma anında akışın yoluna göre seçilir (SesBus).
	SesBus.yonlendir(p)
	p.play()

## Havuzu kurar — ve her adın VARYANTLARINI kendiliğinden ekler.
##
## NEDEN (2026-11-01 ölçüldü): `assets/audio/` altında `_v1`/`_v2` ekli
## **40 varyant dosyası** duruyordu ve HİÇBİRİ çağrılmıyordu. Gerçek
## varyantlar: `impactSoft_medium_000` 0,118 sn · `_v1` 0,129 · `_v2` 0,110
## — perde kaydırılmış kopyalar, üretilmiş ve normalize edilmiş. Yani
## pakete giriyorlardı ama ses çeşitliliğine hiç katkı vermiyorlardı:
## ölü ağırlık olarak sevk edilen HAZIR kalite.
##
## Listeler elle düzenlenmedi: 17 `_bank` çağrısının her biri kendi gerekçesiyle
## yazılmış ve onlara dokunmak o gerekçeleri bulandırırdı. Varyant arama
## BURADA, tek yerde yapılır — yeni bir varyant dosyası eklendiği an
## kendiliğinden havuza girer, kod değişmeden.
##
## `ResourceLoader.exists` zaten koruyor: varyantı olmayan ses eskisi gibi
## tek dosyayla kalır. Kapsama kısmi (128 tabanın 20'sinde varyant var) ve
## bu sorun değil — derinleşen havuz, derinleşmeyenden iyidir.
const VARYANT_EK := ["_v1", "_v2", "_v3"]

func _bank(cue: String, dir: String, names: Array) -> void:
	var streams: Array = []
	for n in names:
		var path: String = dir + n + ".ogg"
		if ResourceLoader.exists(path):
			streams.append(load(path))
		for ek in VARYANT_EK:
			var vpath: String = dir + n + ek + ".ogg"
			if ResourceLoader.exists(vpath):
				streams.append(load(vpath))
	_banks[cue] = streams
