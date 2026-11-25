extends SceneTree
## SONUÇ KARTI TAŞMA ÖLÇÜMÜ — düğme metinleri dile göre uzuyor ve panelden
## taşabiliyor (Fransızca/İspanyolca en uzun). Godot düğmesi metin sığmazsa
## KENDİLİĞİNDEN genişler, yani `size` atamak genişliği garanti ETMEZ.
##
## Beş dilde gerçek dikdörtgenler ölçülür. Exit 0 = PASS.
const DILLER := ["tr", "en", "de", "es", "fr"]
var _i := 0
var _f := 0
var _m: Node
var _hata := 0

func _initialize() -> void:
	_kur()

func _kur() -> void:
	TranslationServer.set_locale(DILLER[_i])
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	var ps: PackedScene = load(yol) if yol != "" else null
	if ps == null:
		print("[sonuc] ana sahne yüklenemedi"); quit(1); return
	_m = ps.instantiate()
	root.add_child(_m)
	_f = 0

func _process(_d: float) -> bool:
	_f += 1
	if _m == null:
		quit(1)
		return true
	if _f < 6:
		return false
	var panel := _m.get("_panel") as Control
	if panel == null:
		print("[sonuc] sonuç paneli yok"); quit(1); return true
	_olc(panel, DILLER[_i])
	_m.queue_free()
	_m = null
	_i += 1
	if _i < DILLER.size():
		_kur()
		return false
	if _hata > 0:
		print("[sonuc] %d taşma" % _hata); quit(1); return true
	print("[sonuc] %d dil · sonuç kartında taşma yok" % DILLER.size())
	quit(0)
	return true

func _olc(panel: Control, dil: String) -> void:
	for ch in panel.get_children():
		var c := ch as Control
		if c == null:
			continue
		var gen: float = maxf(c.size.x, c.get_combined_minimum_size().x)
		var yuk: float = maxf(c.size.y, c.get_combined_minimum_size().y)
		var etiket: String = (c as Button).text if c is Button else String(c.name)
		if etiket.strip_edges() == "":
			continue
		if c.position.x + gen > panel.size.x + 0.5:
			print("[sonuc] %s: '%s' sağ=%.1f > panel=%.1f" % [dil, etiket, c.position.x + gen, panel.size.x])
			_hata += 1
		if c.position.y + yuk > panel.size.y + 0.5:
			print("[sonuc] %s: '%s' alt=%.1f > panel=%.1f" % [dil, etiket, c.position.y + yuk, panel.size.y])
			_hata += 1
