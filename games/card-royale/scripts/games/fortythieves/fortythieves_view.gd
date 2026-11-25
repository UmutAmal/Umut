extends SolitaireView
## Forty Thieves — two decks, 10 columns of 4 (all face-up), 8 foundations (A→K by suit),
## a stock you turn one card at a time to the waste (no redeal). Build DOWN by SUIT, move a
## single card at a time. Fill all eight foundations to win.

func game_key() -> String: return "fortythieves"
func game_title() -> String: return "FORTY THIEVES"

func _metrics() -> void:
	CW = 64.0
	CH = 90.0
	GAP = 6.0
	MARGIN = 13.0
	TOP_Y = 26.0

func _col_x(col: int) -> float:
	return MARGIN + col * (CW + GAP)

func setup_piles() -> void:
	add_pile("stock", Pile.Type.STOCK, Vector2(_col_x(0), TOP_Y))
	add_pile("waste", Pile.Type.WASTE, Vector2(_col_x(1), TOP_Y))
	for i in 8:
		add_pile("f%d" % i, Pile.Type.FOUNDATION, Vector2(_col_x(i + 2), TOP_Y))
	var ty := TOP_Y + CH + 26.0
	for i in 10:
		add_pile("t%d" % i, Pile.Type.TABLEAU, Vector2(_col_x(i), ty), 24.0, 24.0, true)

func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.double(true)
	Deck.shuffle(d, rng)
	var idx := 0
	for col in 10:
		for _row in 4:
			var c: PlayingCard = d[idx]
			idx += 1
			c.face_up = true
			pile("t%d" % col).push(c)
	while idx < d.size():
		var c: PlayingCard = d[idx]
		idx += 1
		c.face_up = false
		pile("stock").push(c)

func deal_sequence() -> Array:
	var seq: Array = []
	for c in 10:
		for i in 4:
			seq.append({"id": "t%d" % c, "index": i})
	return seq

func deal_source() -> Vector2:
	return origin("stock")

func pick_group(id: String, index: int) -> Array:
	if id[0] != "t" and id != "waste":
		return []
	var p := pile(id)
	if p.is_empty() or index != p.size() - 1:
		return []                 # single top card only
	return [p.top().uid]

func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	var moving := pile(from_id).at(from_index)
	if moving == null:
		return false
	if to_id[0] == "f":
		return Klondike.can_stack_foundation(moving, pile(to_id).top())
	if to_id[0] == "t":
		var top := pile(to_id).top()
		if top == null:
			return true           # empty column takes any card
		return moving.suit == top.suit and moving.rank == top.rank - 1
	return false

func on_tap(id: String, index: int) -> void:
	if id == "stock":
		do_stock()
		return
	if (id[0] == "t" or id == "waste") and index == pile(id).size() - 1:
		try_auto_foundation(id)

func do_stock() -> void:
	if pile("stock").is_empty():
		return
	_snapshot()
	var c := pile("stock").pop()
	c.face_up = true
	pile("waste").push(c)
	_juice.play("stock", randf_range(0.98, 1.04), -6.0)
	_moves += 1
	_after_move()

func try_auto_foundation(from_id: String) -> bool:
	var c := pile(from_id).top()
	if c == null:
		return false
	for i in 8:
		if Klondike.can_stack_foundation(c, pile("f%d" % i).top()):
			return do_move(from_id, pile(from_id).size() - 1, "f%d" % i)
	return false

func is_won() -> bool:
	for i in 8:
		if pile("f%d" % i).size() != 13:
			return false
	return true
