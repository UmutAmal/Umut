extends SolitaireView
## Golf — a different shape entirely (proves the base isn't Klondike-only): no tableau
## building. One growing foundation; play any tableau-top card that is ±1 rank from the
## foundation top (no wrap). Tap the stock to turn the next card onto the foundation.
## Clear all 35 tableau cards to win.

func game_key() -> String: return "golf"
func game_title() -> String: return "GOLF"

func setup_piles() -> void:
	add_pile("stock", Pile.Type.STOCK, Vector2(MARGIN, TOP_Y))
	add_pile("f0", Pile.Type.FOUNDATION, Vector2(MARGIN + 2.0 * (CW + GAP), TOP_Y))
	var ty := TOP_Y + CH + 34.0
	for i in 7:
		add_pile("t%d" % i, Pile.Type.TABLEAU, Vector2(MARGIN + i * (CW + GAP), ty), 30.0, 30.0, true)

func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, rng)
	var idx := 0
	for col in 7:
		for _row in 5:
			var c: PlayingCard = d[idx]
			idx += 1
			c.face_up = true
			pile("t%d" % col).push(c)
	while idx < d.size():
		var c: PlayingCard = d[idx]
		idx += 1
		c.face_up = false
		pile("stock").push(c)
	# seed the foundation with one card so the first plays have a reference
	var first := pile("stock").pop()
	first.face_up = true
	pile("f0").push(first)

func deal_sequence() -> Array:
	var seq: Array = []
	for c in 7:
		for i in 5:
			seq.append({"id": "t%d" % c, "index": i})
	return seq

func deal_source() -> Vector2:
	return origin("stock")

func pick_group(id: String, index: int) -> Array:
	if id[0] != "t":
		return []
	var p := pile(id)
	# BOŞ SÜTUN KORUMASI: boş yığına dokununca index = -1 gelir; eski kod önce
	# `index != p.size()-1` (-1 != -1 → false) kontrolünü geçip `p.at(-1)` ile
	# null dereference veriyordu.
	if p.is_empty() or index < 0 or index != p.size() - 1:
		return []
	return [p.at(index).uid]

func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	if to_id != "f0":
		return false
	var moving := pile(from_id).at(from_index)
	var top := pile("f0").top()
	if moving == null or top == null:
		return false
	return absi(moving.rank - top.rank) == 1

func on_tap(id: String, index: int) -> void:
	if id == "stock":
		do_stock()
		return
	if id[0] == "t" and index == pile(id).size() - 1:
		if can_drop(id, index, "f0"):
			do_move(id, index, "f0")

func do_stock() -> void:
	if pile("stock").is_empty():
		return
	_snapshot()
	var c := pile("stock").pop()
	c.face_up = true
	pile("f0").push(c)
	_juice.play("stock", randf_range(0.98, 1.04), -6.0)
	_moves += 1
	_after_move()

func is_won() -> bool:
	for i in 7:
		if not pile("t%d" % i).is_empty():
			return false
	return true
