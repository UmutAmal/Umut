extends SceneTree

var v
var f := 0
var L := []
var pre := {}
var snap_before := ""
var deals := 0
var run_move = null

func _initialize() -> void:
	v = load("res://scenes/Spider.tscn").instantiate()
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

func tb() -> String:
	var s := ""
	for i in 10:
		s += "%d " % v.pile("t%d" % i).size()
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

# ayni takimda, verilen ruteden bir kart bul (kullanilmayanlardan)
func pick_card(pool: Array, suit: int, rank: int):
	for c in pool:
		if c.suit == suit and c.rank == rank:
			pool.erase(c)
			return c
	return null

func find_run_move():
	for a in 10:
		var pa = v.pile("t%d" % a)
		for i in pa.size():
			var c = pa.at(i)
			if c == null or not c.face_up:
				continue
			if (v.call("pick_group", "t%d" % a, i) as Array).is_empty():
				continue
			for b in 10:
				if a == b or v.pile("t%d" % b).is_empty():
					continue
				if v.call("can_drop", "t%d" % a, i, "t%d" % b):
					return {"a": "t%d" % a, "i": i, "b": "t%d" % b}
	return null

func _process(_dt: float) -> bool:
	f += 1
	if f == 1:
		return false

	if f == 2:
		v.call("new_game", 5, false)
		var tot := 0
		for id in v.call("_pile_ids"):
			tot += v.pile(id).size()
		lg("DEAL %s | toplam kart=%d (bekl 104)" % [board(), tot])
		var acik := 0
		for i in 10:
			acik += v.pile("t%d" % i).call("face_up_count")
		lg("tableau=%s acik=%d (bekl 10)" % [tb(), acik])
		if tot != 104:
			lg(">>> BUG: toplam kart 104 degil")
		if v.pile("stock").size() != 50:
			lg(">>> BUG: stok 50 degil")
		return false

	# ============ 1) STOK DAGITIMI ============
	if f == 3:
		pre["stock"] = v.pile("stock").size()
		pre["cols"] = []
		for i in 10:
			pre["cols"].append(v.pile("t%d" % i).size())
		pre["moves"] = v.get("_moves")
		lg("1) STOK dokunusu | once stock=%d tableau=%s moves=%d" % [pre["stock"], tb(), pre["moves"]])
		tap(slot("stock"))
		return false
	if f == 4:
		var ok := true
		for i in 10:
			if v.pile("t%d" % i).size() != int(pre["cols"][i]) + 1:
				ok = false
		lg("   sonra stock=%d(bekl %d) tableau=%s moves=%d(bekl %d) herSutun+1=%s" % [
			v.pile("stock").size(), int(pre["stock"]) - 10, tb(), v.get("_moves"), int(pre["moves"]) + 1, str(ok)])
		if v.pile("stock").size() != int(pre["stock"]) - 10 or not ok:
			lg("   >>> BUG: stok dagitimi yanlis")
		var acik := 0
		for i in 10:
			var p = v.pile("t%d" % i)
			if p.top().face_up:
				acik += 1
		lg("   dagitilan kartlarin acik olani=%d/10" % acik)
		if acik != 10:
			lg("   >>> BUG: dagitilan kartlar acik gelmedi")
		return false

	# ============ 2) GERI AL (stok dagitimini) ============
	if f == 5:
		v.call("undo")
		return false
	if f == 6:
		var ok := true
		for i in 10:
			if v.pile("t%d" % i).size() != int(pre["cols"][i]):
				ok = false
		lg("2) GERI AL -> stock=%d(bekl %d) tableau=%s dogru=%s" % [
			v.pile("stock").size(), pre["stock"], tb(), str(ok)])
		if v.pile("stock").size() != int(pre["stock"]) or not ok:
			lg("   >>> BUG: stok dagitiminin undo'su calismadi")
		return false

	# ============ 3) TABLEAU HAMLESI ============
	if f == 7:
		run_move = find_run_move()
		if run_move == null:
			lg("3) legal tableau hamlesi yok - atlandi")
			return false
		pre["a"] = v.pile(run_move["a"]).size()
		pre["b"] = v.pile(run_move["b"]).size()
		pre["moves"] = v.get("_moves")
		lg("3) DRAG %s[%d]=%s -> %s(ust %s) | once a=%d b=%d" % [
			run_move["a"], run_move["i"], nm(v.pile(run_move["a"]).at(int(run_move["i"]))),
			run_move["b"], nm(v.pile(run_move["b"]).top()), pre["a"], pre["b"]])
		drag(cpos(run_move["a"], int(run_move["i"])), slot(run_move["b"]))
		return false
	if f == 8:
		if run_move != null:
			var n: int = int(pre["a"]) - int(run_move["i"])
			lg("   sonra a=%d(bekl %d) b=%d(bekl %d) moves=%d(bekl %d)" % [
				v.pile(run_move["a"]).size(), int(pre["a"]) - n,
				v.pile(run_move["b"]).size(), int(pre["b"]) + n,
				v.get("_moves"), int(pre["moves"]) + 1])
			if v.pile(run_move["a"]).size() != int(pre["a"]) - n or v.pile(run_move["b"]).size() != int(pre["b"]) + n:
				lg("   >>> BUG: tableau hamlesi yanlis")
			var pa = v.pile(run_move["a"])
			if not pa.is_empty() and not pa.top().face_up:
				lg("   >>> BUG: kaynak sutunun yeni ustu cevrilmedi")
			else:
				lg("   flip-ok kaynak ust=%s" % nm(pa.top()))
		return false

	# ============ 4) KARISIK TAKIM GRUBU SURUKLENEMEMELI ============
	if f == 9:
		clear_all()
		var pool := all_cards()
		v.pile("t0").push(pick_card(pool, 0, 9))    # 9♠
		v.pile("t0").push(pick_card(pool, 1, 8))    # 8♥  (karisik takim)
		v.pile("t1").push(pick_card(pool, 0, 10))   # 10♠
		for i in 10:
			for c in v.pile("t%d" % i).cards:
				c.face_up = true
		v.call("_layout", false)
		var g: Array = v.call("pick_group", "t0", 0)
		lg("4) t0=[9♠,8♥] karisik ; pick_group(t0,0) boyut=%d (bekl 0)" % g.size())
		if g.size() != 0:
			lg("   >>> BUG: karisik takim grubu suruklenebiliyor")
		snap_before = board()
		drag(cpos("t0", 0), slot("t1"))
		return false
	if f == 10:
		lg("   surukleme sonrasi board ayni mi: %s (t0=%d t1=%d)" % [str(snap_before == board()), v.pile("t0").size(), v.pile("t1").size()])
		if snap_before != board():
			lg("   >>> BUG: karisik grup tasindi\n   once: %s\n   sonra: %s" % [snap_before, board()])
		return false

	# ============ 5) TAM K->A DIZISI FOUNDATION'A SUPURULMELI ============
	if f == 11:
		clear_all()
		var pool := all_cards()
		for r in range(13, 1, -1):
			v.pile("t0").push(pick_card(pool, 0, r))   # K..2 maca
		v.pile("t1").push(pick_card(pool, 0, 1))       # A maca
		for i in 10:
			for c in v.pile("t%d" % i).cards:
				c.face_up = true
		v.call("_layout", false)
		pre["moves"] = v.get("_moves")
		lg("5) t0=K..2♠ (%d kart), t1=A♠ ; A♠ -> t0 surukle" % v.pile("t0").size())
		drag(cpos("t1", 0), slot("t0"))
		return false
	if f == 12:
		var ftot := 0
		for i in 8:
			ftot += v.pile("f%d" % i).size()
		lg("   sonra t0=%d(bekl 0) t1=%d(bekl 0) f0=%d(bekl 13) f-toplam=%d moves=%d" % [
			v.pile("t0").size(), v.pile("t1").size(), v.pile("f0").size(), ftot, v.get("_moves")])
		if v.pile("f0").size() != 13 or v.pile("t0").size() != 0:
			lg("   >>> BUG: tam dizi foundation'a supurulmedi")
		return false

	# ============ 6) SUPURMENIN GERI ALINMASI ============
	if f == 13:
		v.call("undo")
		return false
	if f == 14:
		lg("6) GERI AL -> t0=%d(bekl 12) t1=%d(bekl 1) f0=%d(bekl 0)" % [
			v.pile("t0").size(), v.pile("t1").size(), v.pile("f0").size()])
		if v.pile("f0").size() != 0 or v.pile("t0").size() != 12 or v.pile("t1").size() != 1:
			lg("   >>> BUG: supurmenin undo'su calismadi")
		return false

	# ============ 7) BOS SUTUN VARKEN STOK DAGITIMI ============
	if f == 15:
		clear_all()
		var pool := all_cards()
		for i in 10:
			if i == 3:
				continue                       # t3 BOS birakiliyor
			var c = pool.pop_back()
			c.face_up = true
			v.pile("t%d" % i).push(c)
		for j in 20:
			var c2 = pool.pop_back()
			c2.face_up = false
			v.pile("stock").push(c2)
		v.call("_layout", false)
		pre["moves"] = v.get("_moves")
		lg("7) BOS SUTUN t3 varken stok dokunusu | stock=%d tableau=%s" % [v.pile("stock").size(), tb()])
		tap(slot("stock"))
		return false
	if f == 16:
		lg("   sonra stock=%d tableau=%s t3=%d moves=%d(bekl %d)" % [
			v.pile("stock").size(), tb(), v.pile("t3").size(), v.get("_moves"), int(pre["moves"]) + 1])
		if v.pile("t3").size() > 0:
			lg("   NOT: bos sutuna da kart dagitildi (standart Spider'da bos sutun varken dagitim YASAK)")
		return false

	# ============ 8) STOK TUKENINCE DOKUNUS ============
	if f >= 17 and f <= 30:
		if not v.pile("stock").is_empty():
			deals += 1
			tap(slot("stock"))
			return false
		if not pre.has("empty_logged"):
			pre["empty_logged"] = true
			pre["moves"] = v.get("_moves")
			snap_before = board()
			lg("8) stok bitti (%d dagitim sonrasi) -> bos stoka dokunus" % deals)
			tap(slot("stock"))
			return false
		lg("   sonra moves=%d(bekl %d) board ayni mi: %s" % [v.get("_moves"), pre["moves"], str(snap_before == board())])
		if int(v.get("_moves")) != int(pre["moves"]) or snap_before != board():
			lg("   >>> BUG: bos stoka dokunus durum degistirdi")
		f = 40
		return false

	# ============ 9) KAZANMA ============
	if f == 41:
		clear_all()
		var pool := all_cards()
		var run: Array = []
		for r in range(13, 0, -1):
			run.append(pick_card(pool, 0, r))
		# f0..f6 -> 13'er dolgu kart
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
		lg("9) KAZANMA: f dolu=%d/8, t0=%d kart (K..2♠), t1=A♠, won=%s" % [7, v.pile("t0").size(), str(v.get("_won"))])
		drag(cpos("t1", 0), slot("t0"))
		return false
	if f == 42:
		lg("   sonra f7=%d(bekl 13) won=%s(bekl true)" % [v.pile("f7").size(), str(v.get("_won"))])
		if not bool(v.get("_won")):
			lg("   >>> BUG: Spider kazanma tetiklenmedi")
		var lbl := 0
		for n in v.get_children():
			if n is Label and n.text.begins_with("KAZAND"):
				lbl += 1
		lg("   kazanma etiketi=%d" % lbl)
		return false
	if f == 43:
		lg("FINAL " + board())
		for l in L:
			print(l)
		quit(0)
	return false
