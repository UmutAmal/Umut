extends SceneTree

var v
var f := 0
var L := []
var seed_used := 0
var t_move = null
var pre_a := 0
var pre_b := 0
var pre_moves := 0
var snap_before := ""
var w_pre_waste := 0
var w_pre_t := 0
var w_target := ""
var found_from := ""
var pre_f := 0
var stock_taps := 0
var recycled := false

func _initialize() -> void:
	v = load("res://scenes/Klondike.tscn").instantiate()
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

func find_t_move():
	for a in 7:
		var pa = v.pile("t%d" % a)
		for i in pa.size():
			var c = pa.at(i)
			if c == null or not c.face_up:
				continue
			if (v.call("pick_group", "t%d" % a, i) as Array).is_empty():
				continue
			for b in 7:
				if a == b:
					continue
				if v.pile("t%d" % b).is_empty():
					continue
				if v.call("can_drop", "t%d" % a, i, "t%d" % b):
					return {"a": "t%d" % a, "i": i, "b": "t%d" % b}
	return null

func _process(_dt: float) -> bool:
	f += 1
	if f == 1:
		return false

	# ---- seed ara: baslangicta legal tableau hamlesi olan bir dagitim bul
	if f == 2:
		for s in range(1, 60):
			v.call("new_game", s, false)
			if find_t_move() != null:
				seed_used = s
				break
		lg("seed=%d  DEAL %s" % [seed_used, board()])
		var s2 := ""
		for i in 7:
			s2 += "t%d=%s " % [i, nm(v.pile("t%d" % i).top())]
		lg("TABLEAU-TOPS " + s2)
		return false

	# ================= 1) TABLEAU SURUKLEME =================
	if f == 3:
		t_move = find_t_move()
		pre_a = v.pile(t_move["a"]).size()
		pre_b = v.pile(t_move["b"]).size()
		pre_moves = v.get("_moves")
		lg("1) DRAG %s[%d]=%s -> %s | once a=%d b=%d moves=%d" % [
			t_move["a"], t_move["i"], nm(v.pile(t_move["a"]).at(t_move["i"])), t_move["b"], pre_a, pre_b, pre_moves])
		drag(cpos(t_move["a"], int(t_move["i"])), slot(t_move["b"]))
		return false
	if f == 4:
		var n: int = pre_a - int(t_move["i"])
		var a2: int = v.pile(t_move["a"]).size()
		var b2: int = v.pile(t_move["b"]).size()
		lg("   sonra a=%d(bekl %d) b=%d(bekl %d) moves=%d(bekl %d) hedefUst=%s" % [
			a2, pre_a - n, b2, pre_b + n, v.get("_moves"), pre_moves + 1, nm(v.pile(t_move["b"]).top())])
		if a2 != pre_a - n or b2 != pre_b + n:
			lg("   >>> BUG: surukleme model degisimi yanlis")
		if int(v.get("_moves")) != pre_moves + 1:
			lg("   >>> BUG: hamle sayaci artmadi")
		var pa = v.pile(t_move["a"])
		if not pa.is_empty() and not pa.top().face_up:
			lg("   >>> BUG: kaynak sutunun yeni ustu cevrilmedi")
		else:
			lg("   flip-ok: kaynak ust=%s (acik=%s)" % [nm(pa.top()), str(pa.top().face_up if pa.top() else true)])
		return false

	# ================= 2) GERI AL =================
	if f == 5:
		lg("2) GERI AL")
		v.call("undo")
		return false
	if f == 6:
		lg("   sonra a=%d(bekl %d) b=%d(bekl %d) moves=%d" % [
			v.pile(t_move["a"]).size(), pre_a, v.pile(t_move["b"]).size(), pre_b, v.get("_moves")])
		if v.pile(t_move["a"]).size() != pre_a or v.pile(t_move["b"]).size() != pre_b:
			lg("   >>> BUG: undo tableau hamlesini geri almadi")
		var back = v.pile(t_move["a"]).at(int(t_move["i"]))
		lg("   geri gelen kart=%s acik=%s" % [nm(back), str(back.face_up if back else false)])
		return false

	# ================= 3) STOK DOKUNUSU =================
	if f == 7:
		lg("3) STOK stock=%d waste=%d moves=%d" % [v.pile("stock").size(), v.pile("waste").size(), v.get("_moves")])
		tap(slot("stock"))
		return false
	if f == 8:
		lg("   1 dokunus -> stock=%d waste=%d moves=%d wasteUst=%s acik=%s" % [
			v.pile("stock").size(), v.pile("waste").size(), v.get("_moves"),
			nm(v.pile("waste").top()), str(v.pile("waste").top().face_up)])
		if v.pile("waste").size() != 1 or v.pile("stock").size() != 23:
			lg("   >>> BUG: stok dokunusu yanlis")
		return false

	# ================= 4) WASTE -> TABLEAU =================
	if f >= 9 and f <= 40:
		# waste ustu bir tableau'ya konabiliyor mu? degilse stok cevir
		w_target = ""
		for i in 7:
			if not v.pile("t%d" % i).is_empty() and v.call("can_drop", "waste", v.pile("waste").size() - 1, "t%d" % i):
				w_target = "t%d" % i
				break
		if w_target == "":
			if v.pile("stock").is_empty():
				lg("4) waste->tableau icin uygun kart bulunamadi (stok bitti)")
				f = 41
				return false
			tap(slot("stock"))
			return false
		w_pre_waste = v.pile("waste").size()
		w_pre_t = v.pile(w_target).size()
		pre_moves = v.get("_moves")
		lg("4) WASTE->%s karti=%s | once waste=%d t=%d moves=%d" % [w_target, nm(v.pile("waste").top()), w_pre_waste, w_pre_t, pre_moves])
		drag(slot("waste"), slot(w_target))
		f = 41
		return false
	if f == 42:
		if w_target != "":
			lg("   sonra waste=%d(bekl %d) %s=%d(bekl %d) moves=%d(bekl %d) hedefUst=%s" % [
				v.pile("waste").size(), w_pre_waste - 1, w_target, v.pile(w_target).size(), w_pre_t + 1,
				v.get("_moves"), pre_moves + 1, nm(v.pile(w_target).top())])
			if v.pile("waste").size() != w_pre_waste - 1 or v.pile(w_target).size() != w_pre_t + 1:
				lg("   >>> BUG: waste->tableau surukleme calismadi")
		return false

	# ================= 5) GECERSIZ BIRAKMA =================
	if f == 43:
		snap_before = board()
		# t0 ustundeki karti bilerek uyumsuz bir sutuna surukle
		var src := ""
		var dst := ""
		for a in 7:
			var pa = v.pile("t%d" % a)
			if pa.is_empty():
				continue
			for b in 7:
				if a == b or v.pile("t%d" % b).is_empty():
					continue
				if not v.call("can_drop", "t%d" % a, pa.size() - 1, "t%d" % b):
					src = "t%d" % a
					dst = "t%d" % b
					break
			if src != "":
				break
		lg("5) GECERSIZ: %s ustu (%s) -> %s" % [src, nm(v.pile(src).top()), dst])
		drag(cpos(src, v.pile(src).size() - 1), slot(dst))
		return false
	if f == 44:
		lg("   board degismedi mi: %s" % str(snap_before == board()))
		if snap_before != board():
			lg("   >>> BUG: gecersiz birakma modeli degistirdi\n   once: %s\n   sonra: %s" % [snap_before, board()])
		return false

	# ================= 6) STOKU TUKET + GERI DONUSUM =================
	if f >= 45 and f <= 120:
		if recycled:
			lg("   geri donusum -> stock=%d(bekl %d) waste=%d(bekl 0) moves=%d(bekl %d)" % [
				v.pile("stock").size(), w_pre_waste, v.pile("waste").size(), v.get("_moves"), pre_moves + 1])
			if v.pile("stock").size() != w_pre_waste or v.pile("waste").size() != 0:
				lg("   >>> BUG: stok geri donusumu calismadi")
			var kap := 0
			for c in v.pile("stock").cards:
				if not c.face_up:
					kap += 1
			lg("   stokta kapali=%d / %d" % [kap, v.pile("stock").size()])
			if kap != v.pile("stock").size():
				lg("   >>> BUG: geri donusumde kartlar kapatilmadi")
			# 6b) bos stok + bos waste -> hicbir sey olmamali
			f = 130
			return false
		if not v.pile("stock").is_empty():
			stock_taps += 1
			tap(slot("stock"))
			return false
		recycled = true
		lg("6) stok bitti (toplam %d dokunus): stock=%d waste=%d moves=%d" % [
			stock_taps, v.pile("stock").size(), v.pile("waste").size(), v.get("_moves")])
		pre_moves = v.get("_moves")
		w_pre_waste = v.pile("waste").size()
		tap(slot("stock"))
		return false
	# ---- 6b) geri donusumu GERI AL
	if f == 131:
		lg("6b) geri donusumu GERI AL (once stock=%d waste=%d)" % [v.pile("stock").size(), v.pile("waste").size()])
		v.call("undo")
		return false
	if f == 132:
		lg("   sonra stock=%d(bekl 0) waste=%d(bekl %d)" % [v.pile("stock").size(), v.pile("waste").size(), w_pre_waste])
		if v.pile("stock").size() != 0 or v.pile("waste").size() != w_pre_waste:
			lg("   >>> BUG: geri donusumun undo'su calismadi")
		var ac := 0
		for c in v.pile("waste").cards:
			if c.face_up:
				ac += 1
		lg("   waste'de acik=%d / %d" % [ac, v.pile("waste").size()])
		if ac != v.pile("waste").size():
			lg("   >>> BUG: undo sonrasi waste kartlari kapali kaldi")
		# 6c) hem stok hem waste bos -> dokunmak hicbir sey yapmamali
		v.pile("waste").cards.clear()
		v.pile("stock").cards.clear()
		pre_moves = v.get("_moves")
		tap(slot("stock"))
		return false
	if f == 133:
		lg("6c) bos stok+bos waste dokunusu -> moves=%d(bekl %d)" % [v.get("_moves"), pre_moves])
		if int(v.get("_moves")) != pre_moves:
			lg("   >>> BUG: bos stok dokunusu hamle sayaci artirdi")
		f = 200
		return false

	# ================= 7) KAZANMA =================
	if f == 201:
		# elle neredeyse-bitmis tahta kur: 3 foundation dolu, 4.'de 12 kart, K t0'da
		for id in v.call("_pile_ids"):
			v.pile(id).cards.clear()
		for s in 4:
			for r in range(1, 14):
				if s == 3 and r == 13:
					continue
				var c = v.call("find", "%d_%d" % [s, r])
				c.face_up = true
				v.pile("f%d" % s).push(c)
		var k = v.call("find", "3_13")
		k.face_up = true
		v.pile("t0").push(k)
		v.call("_layout", false)
		lg("7) KAZANMA testi: f0=%d f1=%d f2=%d f3=%d t0=%s won=%s" % [
			v.pile("f0").size(), v.pile("f1").size(), v.pile("f2").size(), v.pile("f3").size(),
			nm(v.pile("t0").top()), str(v.get("_won"))])
		tap(cpos("t0", 0))
		return false
	if f == 202:
		lg("   K dokunusu sonrasi f3=%d(bekl 13) t0=%d(bekl 0) won=%s(bekl true)" % [
			v.pile("f3").size(), v.pile("t0").size(), str(v.get("_won"))])
		if not bool(v.get("_won")):
			lg("   >>> BUG: tum foundation dolu ama kazanma tetiklenmedi")
		var lbl := 0
		for n in v.get_children():
			if n is Label and n.text.begins_with("KAZAND"):
				lbl += 1
		lg("   kazanma etiketi sayisi=%d" % lbl)
		return false
	if f == 203:
		lg("FINAL " + board())
		for l in L:
			print(l)
		quit(0)
	return false
