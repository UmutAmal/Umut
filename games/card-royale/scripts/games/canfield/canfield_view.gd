extends SolitaireView
## Canfield — a reserve of 13, four tableau columns, four foundations that all start on a
## seeded base rank and build UP by suit with WRAP (…K,A,2…). Tableau builds DOWN by
## alternating colour with wrap. Stock turns three to the waste (unlimited redeals). An
## emptied tableau column auto-refills from the reserve. Fill all foundations to win.

var _base := 1   # the rank every foundation starts on (seeded at deal)

func game_key() -> String: return "canfield"
func game_title() -> String: return "CANFIELD"

func _metrics() -> void:
	CW = 80.0
	CH = 112.0
	GAP = 8.0
	MARGIN = 12.0
	TOP_Y = 28.0

func setup_piles() -> void:
	add_pile("reserve", Pile.Type.STOCK, Vector2(MARGIN, TOP_Y))
	add_pile("stock", Pile.Type.STOCK, Vector2(MARGIN + (CW + GAP), TOP_Y))
	add_pile("waste", Pile.Type.WASTE, Vector2(MARGIN + 2.0 * (CW + GAP), TOP_Y))
	var fx0 := 720.0 - MARGIN - (4.0 * CW + 3.0 * GAP)
	for i in 4:
		add_pile("f%d" % i, Pile.Type.FOUNDATION, Vector2(fx0 + i * (CW + GAP), TOP_Y))
	var ty := TOP_Y + CH + 34.0
	for i in 4:
		add_pile("t%d" % i, Pile.Type.TABLEAU, Vector2(MARGIN + i * (CW + GAP), ty), 26.0, 26.0, true)

func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(false)
	Deck.shuffle(d, rng)
	var idx := 0
	for i in 13:
		var c: PlayingCard = d[idx]
		idx += 1
		c.face_up = (i == 12)         # reserve shows only its top
		pile("reserve").push(c)
	var bc: PlayingCard = d[idx]      # the base-rank card seeds the first foundation
	idx += 1
	bc.face_up = true
	pile("f0").push(bc)
	_base = bc.rank
	for i in 4:
		var c: PlayingCard = d[idx]
		idx += 1
		c.face_up = true
		pile("t%d" % i).push(c)
	while idx < d.size():
		var c: PlayingCard = d[idx]
		idx += 1
		c.face_up = false
		pile("stock").push(c)

func deal_sequence() -> Array:
	var seq: Array = []
	for i in pile("reserve").size():
		seq.append({"id": "reserve", "index": i})
	for c in 4:
		for i in pile("t%d" % c).size():
			seq.append({"id": "t%d" % c, "index": i})
	return seq

func deal_source() -> Vector2:
	return origin("stock")

# ---- wrap-aware rules ----

func _wrap_next(r: int) -> int:
	return (r % 13) + 1               # 13 → 1

func _wrap_prev(r: int) -> int:
	return 13 if r == 1 else r - 1    # 1 → 13

func _can_found(moving: PlayingCard, top: PlayingCard) -> bool:
	if top == null:
		return moving.rank == _base
	return moving.suit == top.suit and moving.rank == _wrap_next(top.rank)

func _can_tab(moving: PlayingCard, top: PlayingCard) -> bool:
	if top == null:
		return true
	return moving.is_red() != top.is_red() and moving.rank == _wrap_prev(top.rank)

func _is_run(cards: Array) -> bool:
	for i in range(cards.size() - 1):
		if not _can_tab(cards[i + 1], cards[i]):
			return false
	return true

func pick_group(id: String, index: int) -> Array:
	if id == "reserve" or id == "waste":
		var p := pile(id)
		if p.is_empty() or index != p.size() - 1:
			return []
		return [p.top().uid]
	if id[0] == "t":
		var p := pile(id)
		var c := p.at(index)
		if c == null or not c.face_up:
			return []
		var slice: Array = []
		for i in range(index, p.size()):
			slice.append(p.at(i))
		if _is_run(slice):
			var ids: Array = []
			for cc in slice:
				ids.append(cc.uid)
			return ids
		if index == p.size() - 1:
			return [c.uid]
	return []

func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	var moving := pile(from_id).at(from_index)
	if moving == null:
		return false
	if to_id[0] == "f":
		return (pile(from_id).size() - from_index == 1) and _can_found(moving, pile(to_id).top())
	if to_id[0] == "t":
		return _can_tab(moving, pile(to_id).top())
	return false

func post_move(_from_id: String) -> void:
	# an emptied column auto-refills from the reserve
	for i in 4:
		if pile("t%d" % i).is_empty() and not pile("reserve").is_empty():
			var c := pile("reserve").pop()
			c.face_up = true
			pile("t%d" % i).push(c)
			if not pile("reserve").is_empty():
				pile("reserve").top().face_up = true

func on_tap(id: String, index: int) -> void:
	if id == "stock":
		do_stock()
		return
	if (id == "reserve" or id == "waste" or id[0] == "t") and index == pile(id).size() - 1:
		try_auto_foundation(id)

func do_stock() -> void:
	if pile("stock").is_empty() and pile("waste").is_empty():
		return
	_snapshot()
	if not pile("stock").is_empty():
		for _k in 3:
			if pile("stock").is_empty():
				break
			var c := pile("stock").pop()
			c.face_up = true
			pile("waste").push(c)
		_juice.play("stock", randf_range(0.98, 1.04), -6.0)
	else:
		while not pile("waste").is_empty():
			var c := pile("waste").pop()
			c.face_up = false
			pile("stock").push(c)
		_juice.play("stock", 0.8, -6.0)
	_moves += 1
	_after_move()

func try_auto_foundation(from_id: String) -> bool:
	var c := pile(from_id).top()
	if c == null:
		return false
	for i in 4:
		if _can_found(c, pile("f%d" % i).top()):
			return do_move(from_id, pile(from_id).size() - 1, "f%d" % i)
	return false

func is_won() -> bool:
	for i in 4:
		if pile("f%d" % i).size() != 13:
			return false
	return true
