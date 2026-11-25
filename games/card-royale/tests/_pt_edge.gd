extends SceneTree
## Kenar durumlar: kazanma sonrasi YENI, bos sutun kurallari, uzun sutun tasmasi, HUD butonlari.

var v
var f := 0
var L := []
var scene := ""
var pre := {}

func _initialize() -> void:
	scene = OS.get_environment("PTSCENE")
	if scene == "":
		scene = "Klondike"
	v = load("res://scenes/%s.tscn" % scene).instantiate()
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

func clear_all() -> void:
	for id in v.call("_pile_ids"):
		v.pile(id).cards.clear()

func all_cards() -> Array:
	var out: Array = []
	var d: Dictionary = v.get("_all")
	for k in d:
		out.append(d[k])
	return out

func pick_card(pool: Array, suit: int, rank: int):
	for c in pool:
		if c.suit == suit and c.rank == rank:
			pool.erase(c)
			return c
	return null

func win_labels() -> int:
	var n := 0
	for c in v.get_children():
		if c is Label and c.text.begins_with("KAZAND"):
			n += 1
	return n

func hud_button(txt: String) -> Button:
	for c in v.get_children():
		if c is CanvasLayer:
			for b in c.get_children():
				if b is Button and b.text.begins_with(txt):
					return b
	return null

func _process(_dt: float) -> bool:
	f += 1
	if f == 1:
		return false

	# ============ A) KAZANDIKTAN SONRA "YENI" ============
	if f == 2:
		v.call("new_game", 11, false)
		clear_all()
		var suits := 4 if scene != "Spider" else 8
		if scene == "Spider":
			var pool := all_cards()
			for i in 7:
				for j in 13:
					v.pile("f%d" % i).push(pool.pop_back())
			var run: Array = []
			for r in range(13, 0, -1):
				run.append(pick_card(pool, 0, r))
			for k in range(0, 12):
				v.pile("t0").push(run[k])
			v.pile("t1").push(run[12])
			for i in 10:
				for c in v.pile("t%d" % i).cards:
					c.face_up = true
			v.call("_layout", false)
			drag(cpos("t1", 0), slot("t0"))
		else:
			for s in 4:
				for r in range(1, 14):
					if s == 3 and r == 13:
						continue
					var c = v.call("find", "%d_%d" % [s, r])
					c.face_up = true
					v.pile("f%d" % s).push(c)
			var k2 = v.call("find", "3_13")
			k2.face_up = true
			v.pile("t0").push(k2)
			v.call("_layout", false)
			tap(cpos("t0", 0))
		return false
	if f == 3:
		lg("A) %s kazanildi: won=%s  KAZANDIN-etiketi=%d" % [scene, str(v.get("_won")), win_labels()])
		var sv := root.get_node_or_null("/root/Save")
		if sv:
			pre["wins"] = int(sv.call("get_value", v.call("game_key") + "_wins", 0))
			lg("   kayitli galibiyet=%d  best_moves=%s" % [pre["wins"], str(sv.call("get_value", v.call("game_key") + "_best_moves", 0))])
		# HUD "YENI" dugmesine bas
		var b := hud_button("YEN")
		if b == null:
			lg("   >>> HUD 'YENI' dugmesi bulunamadi")
			return false
		lg("   HUD 'YENI' basiliyor...")
		b.pressed.emit()
		return false
	if f == 4:
		lg("   yeni oyun sonrasi: won=%s  tahta=%s" % [str(v.get("_won")), board()])
		lg("   >>> EKRANDA KALAN 'KAZANDIN!' etiketi sayisi=%d (bekl 0)" % win_labels())
		if win_labels() > 0:
			var lb: Label = null
			for c in v.get_children():
				if c is Label and c.text.begins_with("KAZAND"):
					lb = c
			lg("   >>> BUG: kazanma yazisi yeni oyunda da duruyor (pos=%s, font=%d, gorunur=%s)" % [
				str(lb.position), lb.get_theme_font_size("font_size"), str(lb.visible)])
		return false

	# ============ B) TEKRAR KAZAN -> ETIKET BIRIKIYOR MU ============
	if f == 5:
		clear_all()
		if scene == "Spider":
			var pool := all_cards()
			for i in 7:
				for j in 13:
					v.pile("f%d" % i).push(pool.pop_back())
			var run: Array = []
			for r in range(13, 0, -1):
				run.append(pick_card(pool, 0, r))
			for k in range(0, 12):
				v.pile("t0").push(run[k])
			v.pile("t1").push(run[12])
			for i in 10:
				for c in v.pile("t%d" % i).cards:
					c.face_up = true
			v.call("_layout", false)
			drag(cpos("t1", 0), slot("t0"))
		else:
			for s in 4:
				for r in range(1, 14):
					if s == 3 and r == 13:
						continue
					var c = v.call("find", "%d_%d" % [s, r])
					c.face_up = true
					v.pile("f%d" % s).push(c)
			var k2 = v.call("find", "3_13")
			k2.face_up = true
			v.pile("t0").push(k2)
			v.call("_layout", false)
			tap(cpos("t0", 0))
		return false
	if f == 6:
		lg("B) 2. kazanmadan sonra ekrandaki 'KAZANDIN!' etiketi=%d (bekl 1)" % win_labels())
		if win_labels() > 1:
			lg("   >>> BUG: kazanma yazilari ust uste birikiyor")
		return false

	# ============ C) HUD 'GERI AL' DUGMESI ============
	if f == 7:
		var b := hud_button("GER")
		lg("C) HUD 'GERI AL' dugmesi var mi: %s" % str(b != null))
		return false

	# ============ D) OYUNA OZEL KURAL KENARLARI ============
	if f == 8:
		v.call("new_game", 3, false)
		clear_all()
		if scene == "Klondike":
			var q = v.call("find", "0_12"); q.face_up = true
			v.pile("t1").push(q)
			var k = v.call("find", "0_13"); k.face_up = true
			v.pile("t2").push(k)
			v.call("_layout", false)
			lg("D) Klondike: BOS sutun t0'a Q♠ (yasak) ve K♠ (serbest)")
			drag(cpos("t1", 0), slot("t0"))
		elif scene == "FreeCell":
			var q = v.call("find", "0_12"); q.face_up = true
			v.pile("t1").push(q)
			v.call("_layout", false)
			lg("D) FreeCell: BOS sutun t0'a Q♠ (serbest olmali)")
			drag(cpos("t1", 0), slot("t0"))
		else:
			var pool := all_cards()
			var c9 = pick_card(pool, 0, 9); c9.face_up = true
			v.pile("t1").push(c9)
			v.call("_layout", false)
			lg("D) Spider: BOS sutun t0'a 9♠ (serbest olmali)")
			drag(cpos("t1", 0), slot("t0"))
		return false
	if f == 9:
		lg("   sonuc t0=%d t1=%d %s" % [v.pile("t0").size(), v.pile("t1").size(), board()])
		if scene == "Klondike":
			if v.pile("t0").size() != 0:
				lg("   >>> BUG: bos sutuna Q kabul edildi (sadece K olmali)")
			drag(cpos("t2", 0), slot("t0"))
		return false
	if f == 10:
		if scene == "Klondike":
			lg("   K♠ -> bos t0 sonuc t0=%d(bekl 1) t2=%d(bekl 0)" % [v.pile("t0").size(), v.pile("t2").size()])
			if v.pile("t0").size() != 1:
				lg("   >>> BUG: K bos sutuna konamadi")
		return false

	# ============ E) UZUN SUTUN: EKRANDAN TASMA ============
	if f == 11:
		v.call("new_game", 3, false)
		clear_all()
		var pool := all_cards()
		var n := 40 if scene == "Spider" else 20
		var placed := 0
		if scene == "Spider":
			# 40 kart: uc kez K->A inen dizi (Spider'da rank-1 kurali)
			var want := [13,12,11,10,9,8,7,6,5,4,3,2,1]
			for rep in 4:
				for r in want:
					var c = null
					for s in 4:
						c = pick_card(pool, s, r)
						if c != null:
							break
					if c == null:
						continue
					c.face_up = true
					v.pile("t0").push(c)
					placed += 1
					if placed >= n:
						break
				if placed >= n:
					break
		else:
			for i in n:
				var c = pool.pop_back()
				c.face_up = true
				v.pile("t0").push(c)
				placed += 1
		v.call("_layout", false)
		var nodes: Dictionary = v.get("_nodes")
		var last = v.pile("t0").at(v.pile("t0").size() - 1)
		var lastpos: Vector2 = nodes[last.uid].position
		lg("E) t0'da %d kart | en alt kartin ust-y=%.0f alt-y=%.0f (ekran 1280, HUD basligi 1064, dugmeler 1180)" % [
			placed, lastpos.y, lastpos.y + v.CH])
		if lastpos.y + v.CH > 1280.0:
			lg("   >>> BUG: kart EKRAN DISINA tasti")
		elif lastpos.y + v.CH > 1180.0:
			lg("   >>> BUG: kart HUD dugmelerinin altina girdi (erisilemez/gorunmez)")
		elif lastpos.y + v.CH > 1064.0:
			lg("   >>> NOT: kart HUD baslik/istatistik seridinin altinda kaliyor")
		# yine de vurulabiliyor mu
		var h = v.call("_hit", cpos("t0", v.pile("t0").size() - 1))
		lg("   en alt karta dokunma isabet: %s" % str(h))
		return false

	if f == 12:
		lg("FINAL " + board())
		for l in L:
			print(l)
		quit(0)
	return false
