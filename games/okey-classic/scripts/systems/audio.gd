class_name OkeyAudio
extends Node
## SES YÖNETİMİ — okey masasının duyulan tarafı.
##
## NEDEN GEREKLİ: sessiz bir okey masası ölü hissettirir. Gerçek masada taşın
## ıstakaya çarpma sesi, dağıtımın hışırtısı ve okey yapanın sevinci vardır.
## Ticari okey uygulamalarının hepsinde bu katman var ve bizde HİÇ YOKTU.
##
## SES SEÇİMLERİ ÖLÇÜMLE YAPILDI (tools/qa/pitchdir.py + ffmpeg volumedetect):
##   taş koyma   : impactWood_medium (0.33 sn, ahşap) — okey taşı ahşap ıstakaya çarpar
##   taş alma    : card-slide (0.60 sn, sürtünme)
##   dağıtım     : card-shuffle (3.06 sn)
##   kazanma     : jingles_HIT12 — perde yönü YÜKSELEN (3.34×), ölçülen en güçlü
##   kaybetme    : jingles_PIZZI00 — ALÇALAN (0.42×)
##   arayüz      : ui/click, ui/select
## Kazanma sesini kulakla değil ÖLÇÜYLE seçmenin sebebi: yükselen perde zafer,
## alçalan perde kayıp demektir; bunu tersine koymak oyuncuya yanlış duygu verir.

const BANK := {
	"place":   ["res://assets/audio/impact/impactWood_medium_000.ogg",
				"res://assets/audio/impact/impactWood_medium_001.ogg",
				"res://assets/audio/impact/impactWood_medium_002.ogg"],
	"pick":    ["res://assets/audio/casino/card-slide-1.ogg",
				"res://assets/audio/casino/card-slide-2.ogg"],
	"deal":    ["res://assets/audio/casino/card-shuffle.ogg"],
	"win":     ["res://assets/audio/jingles/jingles_HIT12.ogg"],
	"lose":    ["res://assets/audio/jingles/jingles_PIZZI00.ogg"],
	"click":   ["res://assets/audio/ui/click_001.ogg"],
	"select":  ["res://assets/audio/ui/select_001.ogg"],
	"error":   ["res://assets/audio/ui/error_003.ogg"],
}

const POOL_SIZE := 10

var _bank: Dictionary = {}
var _pool: Array = []
var _i := 0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	_ensure_bus("SFX")
	for k in BANK:
		var arr: Array = []
		for p in BANK[k]:
			if ResourceLoader.exists(p):
				arr.append(load(p))
		if not arr.is_empty():
			_bank[k] = arr
	# HAVUZ: tek player olsaydı hızlı ardışık taş sesleri BİRBİRİNİ KESERDİ.
	# Okeyde dağıtım sırasında 55 taş üst üste düşer; havuz katmanlanmayı sağlar.
	for _i2 in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_muzigi_kur()
	apply_levels()


## ── MÜZİK: DOSYALAR VARDI, HİÇ ÇALMIYORDU (2026-11-01) ───────────────────
##
## `assets/audio/music/okey_menu.ogg` ve `okey_tema.ogg` üretilmişti ama
## kodda **tek bir referansı yoktu** — `grep -rn 'audio/music' scripts/`
## sıfır satır döndürüyordu. `olu_varlik.py` ikisini de "ölü varlık" diye
## gösterdi ve bulgu oradan çıktı.
##
## ⚠ VE `icerik.py` BU BOŞLUĞU GİZLİYORDU: ses ölçütü "müzik var mı" diye
## DOSYA sayıyordu, referans değil. Yani "✓ 2 parça" yazarken oyunda
## hiç müzik yoktu. Hafızadaki kural: *"✓ ama sıfır şey ölçüldü."*
##
## Döngü AKIŞIN KENDİ bayrağıyla — `finished.connect(play)` zinciri sarmada
## bir kare boşluk bırakıyor (aurora'nın künyesinde ölçülmüş).
const MUZIK_MENU := "res://assets/audio/music/okey_menu.ogg"
const MUZIK_MASA := "res://assets/audio/music/okey_tema.ogg"

var _muzik: AudioStreamPlayer


func _muzigi_kur() -> void:
	# ⚠ BUS DÜZENDE OLMALI, ÇALIŞMA ANINDA YARATILMAMALI (2026-11-07).
	# İlk yazımda yalnız `_ensure_bus("Music")` vardı: bus çalışma anında
	# VARSAYILAN ayarlarla doğuyordu ve `default_bus_layout.tres`teki
	# ölçülmüş trim ile Duck (SFX sidechain) ATLANIYORDU. `release_gate.py`
	# yakaladı: *"düzende OLMAYAN bus'a yazıyor: Music … Godot sesi Master'a
	# düşürür, ölçülmüş trim atlanır."*
	# İlginç olan: düzen `Duck` sıkıştırıcısını ZATEN tanımlıyordu ama hiçbir
	# bus kullanmıyordu — Music için hazırlanıp eklenmemişti. Şimdi bus/4
	# olarak düzende; aşağıdaki çağrı yalnız savunma (düzen yüklenemezse).
	_ensure_bus("Music")
	_muzik = AudioStreamPlayer.new()
	_muzik.bus = "Music"
	_muzik.volume_db = -14.0
	add_child(_muzik)
	_muzik.add_to_group("game_music")
	muzik_cal(MUZIK_MENU)


## Bağlama göre parça değiştirir; aynı parça çalıyorsa dokunmaz
## (yeniden başlatmak sahne geçişinde duyulabilir bir kesinti yaratır).
func muzik_cal(yol: String) -> void:
	if _muzik == null or not ResourceLoader.exists(yol):
		return
	if _muzik.stream != null and _muzik.stream.resource_path == yol:
		return
	var st: AudioStream = load(yol)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	_muzik.stream = st
	_muzik.play()

func _ensure_bus(nm: String) -> void:
	if AudioServer.get_bus_index(nm) >= 0:
		return
	var i := AudioServer.bus_count
	AudioServer.add_bus(i)
	AudioServer.set_bus_name(i, nm)
	AudioServer.set_bus_send(i, "Master")

func apply_levels() -> void:
	var sb = get_node_or_null("/root/SaveBus")
	var v := 0.9
	if sb:
		v = float(sb.call("get_value", "okey_sfx", 0.9))
	# Kaydırıcı düzenin ölçülmüş tabanına EKLENİR, onu silmez (SesSeviye).
	# SFX alt bus'ların (Jingle · UI) da üstü olduğu için tek çağrı yeter.
	SesSeviye.uygula("SFX", v)

## Ses çal. `vary` perde varyasyonu ekler — aynı sesin üst üste tekrarı
## makineli tüfek gibi duyulur; ±%6 perde bunu doğal yapar.
func play(id: String, vol_db := 0.0, vary := true) -> void:
	if not _bank.has(id) or _pool.is_empty():
		return
	var arr: Array = _bank[id]
	var p: AudioStreamPlayer = _pool[_i]
	_i = (_i + 1) % _pool.size()
	p.stream = arr[_rng.randi() % arr.size()]
	p.pitch_scale = _rng.randf_range(0.94, 1.06) if vary else 1.0
	p.volume_db = vol_db
	# Havuz paylaşımlı: bus çalma anında akışın yoluna göre seçilir (SesBus).
	SesBus.yonlendir(p)
	p.play()
