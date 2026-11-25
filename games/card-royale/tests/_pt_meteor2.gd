extends SceneTree

var v
var f := 0
var L := []
var endbtn = null

func _initialize() -> void:
	v = load("res://scenes/GoktasiSeferi.tscn").instantiate()
	root.add_child(v)

func walk(n: Node, d: int) -> void:
	if n is Button:
		var cons = n.get_signal_connection_list("pressed")
		var names := []
		for c in cons:
			names.append(str(c.get("callable")))
		L.append("[pt] BTN '%s' pos=%s vis=%s conns=%d %s" % [n.text, str(n.position), str(n.visible), cons.size(), str(names)])
		if "TUR" in n.text:
			endbtn = n
	for c in n.get_children():
		walk(c, d + 1)

func snap(tag: String) -> void:
	var ps = v.get("_pstat")
	L.append("[pt] %s hp=%s over=%s HUD='%s'" % [tag, str(v.get("_hp")), str(v.get("_over")), (str(ps.text) if ps != null else "?")])

func click(b: Button) -> void:
	# real input: press+release inside the button's global rect
	var c := b.get_global_rect().get_center()
	var d := InputEventMouseButton.new()
	d.button_index = MOUSE_BUTTON_LEFT; d.pressed = true; d.position = c
	root.get_viewport().push_input(d)
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT; u.pressed = false; u.position = c
	root.get_viewport().push_input(u)

func _process(_dt: float) -> bool:
	f += 1
	if f == 2:
		walk(v, 0)
		snap("start")
	elif f in [4, 6, 8, 10, 12, 14]:
		if endbtn != null:
			click(endbtn)
	elif f in [5, 7, 9, 11, 13, 15]:
		snap("after_click_f%d" % (f - 1))
	elif f == 17:
		for l in L:
			print(l)
		quit(0)
	return false
