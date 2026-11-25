extends SceneTree

var v
var f := 0
var L := []
var pre := {}
var snap_before := ""
var cell_src := ""
var cell_pre := 0
var back_target := ""

func _initialize() -> void:
	v = load("res://scenes/FreeCell.tscn").instantiate()
	root.add_child(v)

func lg(s: String) -> void:
	L.append("[pt] " + s)

func tap(p: Vector2) -> void:
	var d := InputEventMouseButton.new()
	d.button_index = MOUSE_BUTTON_LEFT
	d.pressed = true
	d.position = p
	v.call("_input", d)
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT
	u.pressed = false
	u.position = p
	v.call("_input", u)

func drag(a: Vector2, b: Vector2) -> void:
	var d := InputEventMouseButton.new()
	d.button_index = MOUSE_BUTTON_LEFT
	d.pressed = true
	d.position = a
	v.call("_input", d)
	for t in [0.15, 0.4, 0.7, 1.0]:
		var m := InputEventMouseMotion.new()
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		m.position = a.lerp(b, t) + Vector2(0, 2)
		v.call("_input", m)
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT
	u.pressed = false
	u.position = b
	v.call("_input", u)

func cpos(id: String, i: int) -> Vector2:
	var p = v.pile(id)
	var y: float = v.call("_card_y", id, i)
	var h: float = v.CH if i == p.size() - 1 else float(v.get("_fan_up")[id])
	return Vector2(v.call("origin", id).x + v.CW * 0.5, y + h * 0.5)

func slot(id: String) -> Vector2:
	return v.call("origin", id) + Vector2(v.CW, v.CH) * 0.5

func board() -> String:
	var s := ""
	for id in v.call("_pile_ids"):
		s += "%s:%d " % [id, v.pile(id).size()]
	return s

func nm(c) -> String:
	return "-" if c == null else c.rank_label() + c.suit_label()

func put(id: String, cid: String):
	var c = v.call("find", cid)
	c.face_up = true
	v.pile(id).push(c)
	return c

func clear_all() -> void:
	for id in v.call("_pile_ids"):
		v.pile(id).cards.clear()

func _process(_dt: float) -> bool:
	f += 1
	if f == 1:
		return false

	if f == 2:
		v.call("new_game", 42, false)
		lg("DEAL " + board())
		var kapali := 0
		for i in 8:
			for c in v.pile("t%d" % i).cards:
				if not c.face_up:
					kapali += 1
		lg("kapali kart sayisi=%d (bekl 0)  toplam=%d (bekl 52)" % [kapali, 52])
		if kapali != 0:
			lg(">>> BUG: FreeCell'de kapali kart var")
		return false

	# ============ 1) TABLEAU -> BOS HUCRE ============
	if f == 3:
		cell_src = "t0"
		cell_pre = v.pile("t0").size()
		pre["moves"] = v.get("_moves")
		lg("1) t0 ustu %s -> c0 | once t0=%d c0=%d moves=%d" % [nm(v.pile("t0").top()), cell_pre, v.pile("c0").size(), pre["moves"]])
		drag(cpos("t0", cell_pre - 1), slot("c0"))
		return false
	if f == 4:
		lg("   sonra t0=%d(bekl %d) c0=%d(bekl 1) moves=%d(bekl %d) c0Ust=%s" % [
			v.pile("t0").size(), cell_pre - 1, v.pile("c0").size(), v.get("_moves"), int(pre["moves"]) + 1, nm(v.pile("c0").top())])
		if v.pile("c0").size() != 1 or v.pile("t0").size() != cell_pre - 1:
			lg("   >>> BUG: hucreye tasima calismadi")
		return false

	# ============ 2) DOLU HUCREYE BIRAKMA REDDEDILMELI ============
	if f == 5:
		snap_before = board()
		lg("2) t1 ustu %s -> DOLU c0" % nm(v.pile("t1").top()))
		drag(cpos("t1", v.pile("t1").size() - 1), slot("c0"))
		return false
	if f == 6:
		lg("   board ayni mi: %s (c0=%d)" % [str(snap_before == board()), v.pile("c0").size()])
		if snap_before != board():
			lg("   >>> BUG: dolu hucreye kart kabul edildi\n   once: %s\n   sonra: %s" % [snap_before, board()])
		return false

	# ============ 3) HUCREDEN GERI TABLEAU'YA ============
	if f == 7:
		# kurgulu tahta: c0=9♦, t0=10♠ -> hucreden geri koyulabilmeli
		clear_all()
		put("c0", "2_9")
		put("t0", "0_10")
		v.call("_layout", false)
		back_target = ""
		for i in 8:
			if v.call("can_drop", "c0", 0, "t%d" % i):
				back_target = "t%d" % i
				break
		if back_target == "":
			lg("3) hucredeki kart icin uygun sutun yok - atlandi")
			return false
		pre["t"] = v.pile(back_target).size()
		pre["moves"] = v.get("_moves")
		lg("3) c0(%s) -> %s(ust %s) | once t=%d" % [nm(v.pile("c0").top()), back_target, nm(v.pile(back_target).top()), pre["t"]])
		drag(slot("c0"), slot(back_target))
		return false
	if f == 8:
		if back_target != "":
			lg("   sonra c0=%d(bekl 0) %s=%d(bekl %d) moves=%d(bekl %d)" % [
				v.pile("c0").size(), back_target, v.pile(back_target).size(), int(pre["t"]) + 1,
				v.get("_moves"), int(pre["moves"]) + 1])
			if v.pile("c0").size() != 0 or v.pile(back_target).size() != int(pre["t"]) + 1:
				lg("   >>> BUG: hucreden geri tasima calismadi")
		return false

	# ============ 4) GERI AL ============
	if f == 9:
		pre["b"] = board()
		v.call("undo")
		return false
	if f == 10:
		lg("4) GERI AL -> c0=%d(bekl 1) %s=%d(bekl 1)" % [v.pile("c0").size(), back_target, v.pile(back_target).size()])
		if v.pile("c0").size() != 1 or v.pile(back_target).size() != 1:
			lg("   >>> BUG: undo hucre hamlesini geri almadi")
		return false

	# ============ 5) SUPERMOVE (3'lu dizi) ============
	if f == 11:
		clear_all()
		put("t0", "0_9")            # 9 maca
		put("t1", "1_8")            # 8 kupa
		put("t1", "0_7")            # 7 maca
		put("t1", "1_6")            # 6 kupa
		v.call("_layout", false)
		var mx: int = v.call("max_supermove", "t0")
		lg("5) SUPERMOVE t1=[8H,7S,6H] -> t0=[9S] ; max_supermove(t0)=%d" % mx)
		var g: Array = v.call("pick_group", "t1", 0)
		lg("   pick_group(t1,0) boyut=%d (bekl 3)" % g.size())
		pre["moves"] = v.get("_moves")
		drag(cpos("t1", 0), slot("t0"))
		return false
	if f == 12:
		lg("   sonra t0=%d(bekl 4) t1=%d(bekl 0) t0Ust=%s(bekl 6♥) moves=%d(bekl %d)" % [
			v.pile("t0").size(), v.pile("t1").size(), nm(v.pile("t0").top()), v.get("_moves"), int(pre["moves"]) + 1])
		if v.pile("t0").size() != 4 or v.pile("t1").size() != 0:
			lg("   >>> BUG: supermove calismadi")
		return false

	# ============ 6) KAPASITE ASIMI REDDEDILMELI ============
	if f == 13:
		clear_all()
		put("t0", "0_9")
		put("t1", "1_8"); put("t1", "0_7"); put("t1", "1_6")
		# 4 hucreyi doldur, tum sutunlari dolu yap -> kapasite 1
		put("c0", "3_2"); put("c1", "3_3"); put("c2", "3_4"); put("c3", "3_5")
		put("t2", "2_2"); put("t3", "2_3"); put("t4", "2_4")
		put("t5", "2_5"); put("t6", "2_6"); put("t7", "2_7")
		v.call("_layout", false)
		var mx: int = v.call("max_supermove", "t0")
		lg("6) KAPASITE: hucreler dolu, bos sutun yok -> max_supermove(t0)=%d (bekl 1)" % mx)
		snap_before = board()
		drag(cpos("t1", 0), slot("t0"))
		return false
	if f == 14:
		lg("   board ayni mi: %s (t0=%d t1=%d)" % [str(snap_before == board()), v.pile("t0").size(), v.pile("t1").size()])
		if snap_before != board():
			lg("   >>> BUG: kapasite asan supermove kabul edildi\n   once: %s\n   sonra: %s" % [snap_before, board()])
		return false

	# ============ 7) AS -> FOUNDATION (dokunus) ============
	if f == 15:
		clear_all()
		put("t0", "0_1")     # as maca
		put("t1", "0_2")     # 2 maca
		v.call("_layout", false)
		lg("7) t0=A♠ dokunus | f toplam=%d" % (v.pile("f0").size() + v.pile("f1").size() + v.pile("f2").size() + v.pile("f3").size()))
		tap(cpos("t0", 0))
		return false
	if f == 16:
		var tot := 0
		for i in 4:
			tot += v.pile("f%d" % i).size()
		lg("   sonra f toplam=%d(bekl 1) t0=%d(bekl 0)" % [tot, v.pile("t0").size()])
		if tot != 1:
			lg("   >>> BUG: as dokunusu foundation'a gitmedi")
		lg("7b) t1=2♠ dokunus (as ustune gitmeli)")
		tap(cpos("t1", 0))
		return false
	if f == 17:
		var tot := 0
		for i in 4:
			tot += v.pile("f%d" % i).size()
		lg("   sonra f toplam=%d(bekl 2) t1=%d(bekl 0)" % [tot, v.pile("t1").size()])
		if tot != 2:
			lg("   >>> BUG: 2'li foundation'a gitmedi")
		return false

	# ============ 8) KAZANMA ============
	if f == 18:
		clear_all()
		for s in 4:
			for r in range(1, 14):
				if s == 3 and r == 13:
					continue
				put("f%d" % s, "%d_%d" % [s, r])
		put("t0", "3_13")
		v.call("_layout", false)
		lg("8) KAZANMA: f=%d/%d/%d/%d t0=%s won=%s" % [
			v.pile("f0").size(), v.pile("f1").size(), v.pile("f2").size(), v.pile("f3").size(),
			nm(v.pile("t0").top()), str(v.get("_won"))])
		tap(cpos("t0", 0))
		return false
	if f == 19:
		lg("   sonra f3=%d(bekl 13) won=%s(bekl true)" % [v.pile("f3").size(), str(v.get("_won"))])
		if not bool(v.get("_won")):
			lg("   >>> BUG: FreeCell kazanma tetiklenmedi")
		var lbl := 0
		for n in v.get_children():
			if n is Label and n.text.begins_with("KAZAND"):
				lbl += 1
		lg("   kazanma etiketi=%d" % lbl)
		return false
	if f == 20:
		lg("FINAL " + board())
		for l in L:
			print(l)
		quit(0)
	return false
