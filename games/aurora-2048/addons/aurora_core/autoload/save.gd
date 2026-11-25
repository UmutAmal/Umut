extends Node
## Aurora 2048 — tiny self-contained save (best score, resume board, settings).
## Writes are COALESCED: set_value/set_many mark dirty and the file is flushed at most
## once per frame (and on app pause/close/exit), instead of re-serializing the whole
## dictionary on every call. The move pipeline touches ~5 keys/move → 1 disk write.

const PATH := "user://aurora2048.save"

var _data: Dictionary = {}
var _dirty := false

func _ready() -> void:
	load_all()

func load_all() -> void:
	_data = {"best": 0, "grid": [], "score": 0, "muted": false, "won_shown": false}
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			if typeof(parsed) == TYPE_DICTIONARY:
				for k in parsed:
					_data[k] = parsed[k]
	_dirty = false

func get_value(key: String, default_val = null):
	return _data.get(key, default_val)

func set_value(key: String, v) -> void:
	_data[key] = v
	_dirty = true

func set_many(d: Dictionary) -> void:
	for k in d:
		_data[k] = d[k]
	_dirty = true

func _process(_dt: float) -> void:
	if _dirty:
		_flush()

## ── VERİYİ SİL — GİZLİLİK METNİNİN SÖZ VERDİĞİ ŞEY ───────────────────────
##
## `docs/PRIVACY_POLICY.md` oyuncuya yerel kaydını silebileceğini söylüyor.
## 2026-11-08'de ölçüldü: aurora'da böyle bir yol YOKTU — ne bu dosyada bir
## `wipe()`, ne arayüzde bir düğme. Söz veren belge, tutmayan ürün.
## (card-royale'in `card_core/save.gd:53`'ünde zaten vardı; aurora'nınki
## eksikti çünkü iki oyun ortak `save_bus`u kullanmıyor.)
##
## Hem BELLEKTEKİ durum hem DİSKTEKİ dosya silinir; `_dirty` temizlenir ki
## bir sonraki `_process` eski veriyi geri yazmasın — yalnız dosyayı silmek
## "sildim" demeyi haklı çıkarmaz.
func wipe() -> void:
	_data.clear()
	_dirty = false
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	if FileAccess.file_exists(PATH):
		var d := DirAccess.open("user://")
		if d:
			d.remove(PATH.get_file())

func flush() -> void:
	if _dirty:
		_flush()

func _flush() -> void:
	_dirty = false
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(_data))

func _notification(what: int) -> void:
	# persist promptly when the app is backgrounded / closing (Android may kill it)
	if what == NOTIFICATION_APPLICATION_PAUSED \
			or what == NOTIFICATION_WM_CLOSE_REQUEST \
			or what == NOTIFICATION_EXIT_TREE:
		if _dirty:
			_flush()
