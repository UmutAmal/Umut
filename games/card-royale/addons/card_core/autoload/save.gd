extends Node
## Card Royale — generic self-contained key/value save shared by every game in the app.
## Writes are COALESCED: set_value/set_many mark dirty; the file flushes at most once per
## frame (and on app pause/close/exit). Each game namespaces its own keys ("klondike_best"…).

const PATH := "user://card_royale.save"

var _data: Dictionary = {}
var _dirty := false

func _ready() -> void:
	load_all()

func load_all() -> void:
	_data = {}
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			if typeof(parsed) == TYPE_DICTIONARY:
				_data = parsed
	_dirty = false

func get_value(key: String, default_val = null):
	return _data.get(key, default_val)

func set_value(key: String, v) -> void:
	_data[key] = v
	_dirty = true

## Kayıttaki TÜM anahtarlar. İlerlemeyi tarayan sistemler (ustalık yolu, tema
## kilidi) oyun listesini ayrıca taşımak zorunda kalmasın diye var: liste
## `hub.gd::CATS`'te yaşıyor ve bazı oyunlar kaydı BAŞKA anahtarla yazıyor
## (`ccg_view.gd` `game_title().to_lower()` kullanıyor). Listeyi kopyalamak o
## uyumsuzluğu ikinci kez çoğaltırdı; kaydın kendisini taramak, oyunların
## GERÇEKTEN yazdığını sayar.
func keys() -> PackedStringArray:
	var o := PackedStringArray()
	for k in _data.keys():
		o.append(String(k))
	return o

func set_many(d: Dictionary) -> void:
	for k in d:
		_data[k] = d[k]
	_dirty = true

func _process(_dt: float) -> void:
	if _dirty:
		_flush()

## Tüm ilerlemeyi siler (ayarlar ekranındaki VERİYİ SIFIRLA). Dosya anında yazılır.
func wipe() -> void:
	_data = {}
	_dirty = true
	_flush()

func flush() -> void:
	if _dirty:
		_flush()

func _flush() -> void:
	_dirty = false
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(_data))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED \
			or what == NOTIFICATION_WM_CLOSE_REQUEST \
			or what == NOTIFICATION_EXIT_TREE:
		if _dirty:
			_flush()
