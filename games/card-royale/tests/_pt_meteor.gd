extends SceneTree

var v
var f := 0
var L := []
var btn = null

func _initialize() -> void:
	v = load("res://scenes/GoktasiSeferi.tscn").instantiate()
	root.add_child(v)

func _find_btn(n: Node):
	if n is Button:
		return n
	for c in n.get_children():
		var r = _find_btn(c)
		if r != null:
			return r
	return null

func snap(tag: String) -> void:
	var ps = v.get("_pstat")
	var txt := ""
	if ps != null:
		txt = str(ps.text)
	L.append("[pt] %s hp=%s block=%s intent=%s over=%s phase=%s HUD='%s'" % [
		tag, str(v.get("_hp")), str(v.get("_block")), str(v.get("_intent")),
		str(v.get("_over")), str(v.get("_phase")), txt])

func _process(_dt: float) -> bool:
	f += 1
	if f == 2:
		btn = _find_btn(v)
		if btn == null:
			L.append("[pt] NO BUTTON FOUND")
		else:
			L.append("[pt] button text='%s' pressed_connections=%d" % [btn.text, btn.get_signal_connection_list("pressed").size()])
		snap("start")
	# Press the real END TURN button on separate frames; never play a block card.
	elif f in [4, 6, 8, 10, 12]:
		if btn != null:
			btn.emit_signal("pressed")
	elif f in [5, 7, 9, 11, 13]:
		snap("after_press_f%d" % (f - 1))
	elif f == 15:
		# Fallback: if the button did nothing, drive end_turn() directly to test the clamp.
		L.append("[pt] --- direct end_turn() path ---")
		snap("pre_direct")
	elif f in [16, 18, 20, 22, 24]:
		v.call("end_turn")
	elif f in [17, 19, 21, 23, 25]:
		snap("after_direct_f%d" % (f - 1))
	elif f == 27:
		for l in L:
			print(l)
		quit(0)
	return false
