extends SceneTree
## Uc solitaire'i GERCEK girdi olaylariyla yuzlerce hamle oynatir ve her hamleden sonra
## degismezleri dogrular: kart sayisi, uid tekilligi, dugum sayisi, ekran-ici konum,
## hamle sayaci, undo dogrulugu.

var v
var f := 0
var L := []
var rng := RandomNumberGenerator.new()
var moves_done := 0
var total_cards := 0
var fails := 0
var stock_key := ""
var scene := ""
var pending = null
var pre_state := {}
var undo_checks := 0
var undo_fail := 0
var last_board := ""

func _initialize() -> void:
	scene = OS.get_environment("PTSCENE")
	if scene == "":
		scene = "Klondike"
	rng.seed = 20260726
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
	for t in [0.12, 0.35, 0.6, 0.85, 1.0]:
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

# ---- degismezler ----
func check(tag: String) -> void:
	var ids: Array = v.call("_pile_ids")
	var tot := 0
	var seen := {}
	for id in ids:
		for c in v.pile(id).cards:
			tot += 1
			if seen.has(c.uid):
				lg(">>> BUG [%s] AYNI KART IKI YERDE: uid=%s (%s)" % [tag, c.uid, nm(c)])
				fails += 1
			seen[c.uid] = id
	if tot != total_cards:
		lg(">>> BUG [%s] KART KAYBOLDU/COGALDI: %d (bekl %d) | %s" % [tag, tot, total_cards, board()])
		fails += 1
	var nodes: Dictionary = v.get("_nodes")
	if nodes.size() != total_cards:
		lg(">>> BUG [%s] dugum sayisi %d != %d" % [tag, nodes.size(), total_cards])
		fails += 1
	for uid in seen:
		if not nodes.has(uid):
			lg(">>> BUG [%s] uid=%s icin gorsel dugum yok" % [tag, uid])
			fails += 1
			break
	# konum: layout'u anlik uygula ve ekran disi kart var mi bak
	v.call("_layout", false)
	for id in ids:
		var p = v.pile(id)
		for i in p.size():
			var c = p.at(i)
			var node = nodes[c.uid]
			var want: Vector2 = v.call("_card_pos", id, i)
			if node.position.distance_to(want) > 0.6:
				lg(">>> BUG [%s] %s[%d]=%s dugum konumu %s, olmasi gereken %s" % [tag, id, i, nm(c), str(node.position), str(want)])
				fails += 1
				return
			if node.position.y + v.CH > 1064.0:
				lg(">>> BUG [%s] %s[%d]=%s HUD altina tasti (y=%.0f, sutun %d kart)" % [tag, id, i, nm(c), node.position.y, p.size()])
				fails += 1
				return

# ---- legal hamle listesi ----
func legal_moves() -> Array:
	var out: Array = []
	var ids: Array = v.call("_pile_ids")
	for src in ids:
		if src == "stock":
			continue
		var p = v.pile(src)
		for i in p.size():
			var g: Array = v.call("pick_group", src, i)
			if g.is_empty():
				continue
			for dst in ids:
				if dst == src or dst == "stock" or dst == "waste":
					continue
				if v.call("can_drop", src, i, dst):
					out.append({"src": src, "i": i, "dst": dst, "n": p.size() - i})
	return out

func _process(_dt: float) -> bool:
	f += 1
	if f == 1:
		return false
	if f == 2:
		v.call("new_game", 4242, false)
		var ids: Array = v.call("_pile_ids")
		total_cards = 0
		for id in ids:
			total_cards += v.pile(id).size()
		stock_key = "stock" if v.get("_piles").has("stock") else ""
		lg("=== %s === toplam kart=%d  %s" % [scene, total_cards, board()])
		check("dagitim")
		return false

	if f >= 3 and f < 3000:
		if moves_done >= 260:
			f = 3000
			return false
		# onceki hamlenin sonucunu DOGRULA
		if pending != null:
			var src: String = pending["src"]
			var dst: String = pending["dst"]
			var n: int = pending["n"]
			var a2: int = v.pile(src).size()
			var b2: int = v.pile(dst).size()
			var moved := (a2 == int(pending["pa"]) - n) and (b2 >= int(pending["pb"]) + n - 13)
			if a2 == int(pending["pa"]) and b2 == int(pending["pb"]):
				lg(">>> BUG legal hamle GIRDIYE TEPKI VERMEDI: %s[%d](%s) -> %s ; %s ust=%s" % [
					src, pending["i"], pending["card"], dst, dst, pending["dtop"]])
				fails += 1
			elif not moved:
				lg(">>> BUG hamle yanlis uygulandi: %s %d->%d (bekl %d), %s %d->%d (bekl %d)" % [
					src, pending["pa"], a2, int(pending["pa"]) - n, dst, pending["pb"], b2, int(pending["pb"]) + n])
				fails += 1
			if int(v.get("_moves")) != int(pending["pm"]) + 1:
				lg(">>> BUG hamle sayaci: %d -> %d (bekl %d)" % [pending["pm"], v.get("_moves"), int(pending["pm"]) + 1])
				fails += 1
			check("hamle%d" % moves_done)
			pending = null
			if bool(v.get("_won")):
				lg("KAZANILDI (%d hamle sonra)" % moves_done)
				f = 3000
				return false
			# her 25 hamlede bir UNDO dogrulugu
			if moves_done % 25 == 0:
				undo_checks += 1
				var before := board()
				v.call("undo")
				check("undo%d" % moves_done)
				if board() != last_board:
					lg(">>> BUG undo onceki tahtaya donmedi:\n    undo sonrasi: %s\n    beklenen   : %s" % [board(), last_board])
					undo_fail += 1
					fails += 1
			return false

		var lm := legal_moves()
		# ilerleme icin: foundation hamlelerini oncele, bazen de stok cek
		var fnd: Array = []
		for m0 in lm:
			if String(m0["dst"])[0] == "f":
				fnd.append(m0)
		if not fnd.is_empty() and rng.randf() < 0.75:
			lm = fnd
		elif stock_key != "" and rng.randf() < 0.35 and not v.pile("stock").is_empty():
			lm = []
		if lm.is_empty():
			if stock_key != "" and not (v.pile("stock").is_empty() and (not v.get("_piles").has("waste") or v.pile("waste").is_empty())):
				var pm := int(v.get("_moves"))
				last_board = board()
				tap(slot("stock"))
				if int(v.get("_moves")) != pm + 1:
					lg(">>> BUG stok dokunusu tepki vermedi (stock=%d)" % v.pile("stock").size())
					fails += 1
				moves_done += 1
				check("stok%d" % moves_done)
				return false
			lg("hamle kalmadi (%d hamleden sonra) %s" % [moves_done, board()])
			f = 3000
			return false
		var m: Dictionary = lm[rng.randi_range(0, lm.size() - 1)]
		last_board = board()
		pending = {
			"src": m["src"], "dst": m["dst"], "i": m["i"], "n": m["n"],
			"pa": v.pile(m["src"]).size(), "pb": v.pile(m["dst"]).size(),
			"pm": int(v.get("_moves")),
			"card": nm(v.pile(m["src"]).at(int(m["i"]))),
			"dtop": nm(v.pile(m["dst"]).top()),
		}
		moves_done += 1
		drag(cpos(m["src"], int(m["i"])), slot(m["dst"]))
		return false

	if f == 3001:
		lg("SONUC %s: %d hamle, %d undo kontrolu (%d hatali), toplam HATA=%d" % [scene, moves_done, undo_checks, undo_fail, fails])
		lg("son tahta: " + board())
		for l in L:
			print(l)
		quit(0)
	return false
