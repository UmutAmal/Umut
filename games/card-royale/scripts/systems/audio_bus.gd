extends Node
## Card Royale — uygulama geneli SES OTOBÜSÜ (autoload).
## Godot'ta ses yolu yoktu: her şey Master'da çalıyordu, seviye kontrolü imkânsızdı.
## Burada gerçek "Music" + "SFX" bus'ları runtime'da kurulur, seviyeler Save'de kalıcıdır,
## ve müzik AİLEYE göre seçilir (solitaire sakin · strateji düşünceli · savaş gergin ·
## casual caz). Sahne değişiminde aynı aile çalıyorsa müzik KESİLMEZ (kaldığı yerden sürer).

const FAMILY_TRACK := {
	"solitaire": "res://assets/audio/music/cr_solitaire.ogg",
	"strategy":  "res://assets/audio/music/cr_strategy.ogg",
	"battle":    "res://assets/audio/music/cr_battle.ogg",
	"casual":    "res://assets/audio/music/cr_casual.ogg",
}

## Oyun anahtarı (game_key / sahne adı, küçük harf) → aile. Eşleşmeyen = "casual".
const GAME_FAMILY := {
	"klondike": "solitaire", "spider": "solitaire", "freecell": "solitaire",
	"pyramid": "solitaire", "tripeaks": "solitaire", "golf": "solitaire",
	"yukon": "solitaire", "fortythieves": "solitaire", "canfield": "solitaire",
	"scorpion": "solitaire", "memory": "solitaire", "pairs": "solitaire",
	"triplematch": "solitaire", "match3": "solitaire",
	"hearts": "strategy", "spades": "strategy", "euchre": "strategy",
	"pisti": "strategy", "batak": "strategy", "king": "strategy",
	"yaniv": "strategy", "casino": "strategy", "ginrummy": "strategy",
	"rummy500": "strategy",
	# ── 2026-08-29 EKLENEN SEKİZ OYUN ─────────────────────────────────────
	# Eşleme yoksa `play_for` sessizce "casual"a düşer: oyun çalışır, müzik
	# çalar, hiçbir test düşmez — ama SOLITAIRE oynarken casino müziği duyulur.
	# Yeni oyun eklerken en kolay unutulan satır burasıdır.
	"asyukari": "solitaire", "kusatilmiskale": "solitaire",
	"guzellucie": "solitaire", "bosluklar": "solitaire",
	"budala": "strategy", "scopa": "strategy",
	"krible": "strategy", "kanasta": "strategy",
	"kuletirmanisi": "battle", "cantazindani": "battle", "golgehirsizi": "battle",
	"goktasiseferi": "battle", "rogueadv": "battle", "indieslies": "battle",
	"pirates": "battle", "ccg": "battle", "siraduellosu": "battle",
	"canavararenasi": "battle", "diyarbuyuculeri": "battle", "enerjiustalari": "battle",
	"gizemyolu": "battle", "dungeoncards": "battle", "guardians": "battle",
}

var _music: AudioStreamPlayer
var _family := ""
var music_vol := 0.7      # 0..1
var sfx_vol := 0.9        # 0..1
var haptic_on := true

func _ready() -> void:
	# gerçek bus'lar (yoksa kur) — seviye kontrolü ancak böyle mümkün
	_ensure_bus("Music")
	_ensure_bus("SFX")
	music_vol = float(Save.get_value("music_vol", 0.7))
	sfx_vol = float(Save.get_value("sfx_vol", 0.9))
	haptic_on = bool(Save.get_value("haptic_on", true))
	_apply_levels()
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	_music.finished.connect(func() -> void: _music.play())   # elle döngü

func _ensure_bus(nm: String) -> void:
	if AudioServer.get_bus_index(nm) >= 0:
		return
	var i := AudioServer.bus_count
	AudioServer.add_bus(i)
	AudioServer.set_bus_name(i, nm)
	AudioServer.set_bus_send(i, "Master")

## 0..1 seviyeyi dB'ye çevirir; 0 = tam sessiz (mute değil, gerçek sıfır).
func _apply_levels() -> void:
	# Kaydırıcı düzenin ölçülmüş tabanına EKLENİR, onu silmez (SesSeviye).
	SesSeviye.uygula("Music", music_vol, -6.0)   # müzik efektlerin altında
	SesSeviye.uygula("SFX", sfx_vol)

func set_music_vol(v: float) -> void:
	music_vol = clampf(v, 0.0, 1.0)
	Save.set_value("music_vol", music_vol)
	_apply_levels()

func set_sfx_vol(v: float) -> void:
	sfx_vol = clampf(v, 0.0, 1.0)
	Save.set_value("sfx_vol", sfx_vol)
	_apply_levels()

func set_haptic(on: bool) -> void:
	haptic_on = on
	Save.set_value("haptic_on", on)

func haptic(ms := 12) -> void:
	if haptic_on and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)

## Oyun anahtarına göre aile müziğini çalar. Aynı aile zaten çalıyorsa dokunmaz
## (oyundan oyuna geçişte müzik kesilmez — süreklilik premium hissin parçası).
func play_for(game_key: String) -> void:
	var fam := String(GAME_FAMILY.get(game_key.to_lower(), "casual"))
	play_family(fam)

func play_family(fam: String) -> void:
	if _music == null:
		return
	if fam == _family and _music.playing:
		return
	var path := String(FAMILY_TRACK.get(fam, ""))
	if path == "" or not ResourceLoader.exists(path):
		return
	_family = fam
	_music.stream = load(path)
	_music.play()

func stop_music() -> void:
	_family = ""
	if _music:
		_music.stop()
