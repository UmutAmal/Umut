extends SceneTree
var _f := 0
var _m: Node
func _initialize() -> void:
	_m = (load(String(ProjectSettings.get_setting("application/run/main_scene",""))) as PackedScene).instantiate()
	root.add_child(_m)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false
	var pl = get_first_node_in_group("player")
	print("player grubunda: %s" % ("VAR" if pl else "YOK"))
	var hud = null
	for n in root.get_children():
		hud = _bul(n)
		if hud: break
	if hud == null:
		print("HUD bulunamadı"); quit(1); return true
	var box = hud.get("_hp_box")
	if box == null:
		print("_hp_box YOK — ilk doldurma hiç çalışmamış"); quit(1); return true
	var dolu := 0; var toplam := 0
	for c in (box as Node).get_children():
		var r := c as TextureRect
		if r == null: continue
		toplam += 1
		if r.modulate.a > 0.9: dolu += 1
	print("kalp: %d/%d dolu" % [dolu, toplam])
	if pl: print("oyuncu hp=%s max=%s" % [str(pl.call("hp")), str(pl.get("max_hp"))])
	quit(0)
	return true
func _bul(n: Node):
	if n.get("_hp_box") != null or (n.has_method("_on_hp_changed")): return n
	for c in n.get_children():
		var r = _bul(c)
		if r: return r
	return null
