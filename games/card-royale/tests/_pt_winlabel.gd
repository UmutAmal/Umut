extends SceneTree
## KAZANDIN! yazisi yeni oyunda temizleniyor mu, ust uste birikiyor mu?

var v
var f := 0
var L := []
var scene := ""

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

func labels() -> int:
	var n := 0
	for c in v.get_children():
		if c is Label and c.text.begins_with("KAZAND"):
			n += 1
	return n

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

## tahtayi "tek hamlede kazanilir" hale getir ve o hamleyi yap
func setup_and_win() -> void:
	clear_all()
	if scene == "Spider":
		var pool := all_cards()
		var run: Array = []
		for r in range(13, 0, -1):
			run.append(pick_card(pool, 0, r))
		for i in 7:
			for j in 13:
				v.pile("f%d" % i).push(pool.pop_back())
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

func _process(_dt: float) -> bool:
	f += 1
	if f == 1:
		return false
	if f == 2:
		v.call("new_game", 11, false)
		lg("=== %s === basta etiket=%d" % [scene, labels()])
		setup_and_win()
		return false
	if f == 3:
		lg("1. KAZANMA: won=%s etiket=%d" % [str(v.get("_won")), labels()])
		# YENI oyun (animasyonsuz, HUD dugmesiyle ayni cagri)
		v.call("new_game", 22, false)
		return false
	if f == 4:
		lg("YENI OYUN sonrasi: won=%s tahta-hazir  EKRANDA KALAN etiket=%d (bekl 0)" % [str(v.get("_won")), labels()])
		if labels() > 0:
			for c in v.get_children():
				if c is Label and c.text.begins_with("KAZAND"):
					lg("   >>> BUG kalan yazi: '%s' pos=%s boyut=%s fontSize=%d gorunur=%s" % [
						c.text, str(c.position), str(c.size), c.get_theme_font_size("font_size"), str(c.visible)])
		setup_and_win()
		return false
	if f == 5:
		lg("2. KAZANMA sonrasi etiket=%d (bekl 1)" % labels())
		if labels() > 1:
			lg("   >>> BUG: her kazanmada yeni bir yazi ekleniyor, eskiler silinmiyor")
		v.call("new_game", 33, false)
		return false
	if f == 6:
		setup_and_win()
		return false
	if f == 7:
		lg("3. KAZANMA sonrasi etiket=%d (bekl 1)" % labels())
		# juice parcaciklari birikiyor mu
		var part = v.get("_particles")
		lg("parcacik dugumu cocuk sayisi=%d" % (part.get_child_count() if part else -1))
		for l in L:
			print(l)
		quit(0)
	return false
