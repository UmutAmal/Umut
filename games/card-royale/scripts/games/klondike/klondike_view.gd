extends SolitaireView
## Klondike on the shared SolitaireView engine. Only the pile set, deal, and rules differ.

func game_key() -> String: return "klondike"
func game_title() -> String: return "KLONDİKE"

func setup_piles() -> void:
	add_pile("stock", Pile.Type.STOCK, Vector2(MARGIN, TOP_Y))
	add_pile("waste", Pile.Type.WASTE, Vector2(MARGIN + CW + GAP, TOP_Y))
	var fx0 := 720.0 - MARGIN - (4.0 * CW + 3.0 * GAP)
	for i in 4:
		add_pile("f%d" % i, Pile.Type.FOUNDATION, Vector2(fx0 + i * (CW + GAP), TOP_Y))
	var ty := TOP_Y + CH + 34.0
	for i in 7:
		add_pile("t%d" % i, Pile.Type.TABLEAU, Vector2(MARGIN + i * (CW + GAP), ty), 32.0, 18.0, true)

func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(false)
	Deck.shuffle(d, rng)
	var idx := 0
	for col in 7:
		for row in range(col + 1):
			var c: PlayingCard = d[idx]
			idx += 1
			c.face_up = (row == col)
			pile("t%d" % col).push(c)
	while idx < d.size():
		var c: PlayingCard = d[idx]
		idx += 1
		c.face_up = false
		pile("stock").push(c)

func deal_sequence() -> Array:
	var seq: Array = []
	for r in 7:
		for c in range(r, 7):
			seq.append({"id": "t%d" % c, "index": r})
	return seq

func deal_source() -> Vector2:
	return origin("stock")

func pick_group(id: String, index: int) -> Array:
	if id == "stock":
		return []
	var p := pile(id)
	var c := p.at(index)
	if c == null or not c.face_up:
		return []
	if id[0] == "t":
		var ids: Array = []
		for i in range(index, p.size()):
			ids.append(p.at(i).uid)
		return ids
	if index != p.size() - 1:
		return []
	return [c.uid]

func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	var from := pile(from_id)
	var to := pile(to_id)
	var moving := from.at(from_index)
	if moving == null:
		return false
	if to_id[0] == "f":
		return (from.size() - from_index == 1) and Klondike.can_stack_foundation(moving, to.top())
	if to_id[0] == "t":
		return Klondike.can_stack_tableau(moving, to.top())
	return false

func post_move(from_id: String) -> void:
	if from_id[0] == "t":
		var p := pile(from_id)
		if not p.is_empty() and not p.top().face_up:
			p.top().face_up = true
			_juice.play("flip", 1.0, -6.0)

func on_tap(id: String, index: int) -> void:
	if id == "stock":
		do_stock()
		return
	var p := pile(id)
	if index == p.size() - 1:
		try_auto_foundation(id)

func is_won() -> bool:
	for i in 4:
		if pile("f%d" % i).size() != 13:
			return false
	return true

func do_stock() -> void:
	if pile("stock").is_empty() and pile("waste").is_empty():
		return
	_snapshot()
	if not pile("stock").is_empty():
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
	var p := pile(from_id)
	var c := p.top()
	if c == null or not c.face_up:
		return false
	for i in 4:
		if Klondike.can_stack_foundation(c, pile("f%d" % i).top()):
			return do_move(from_id, p.size() - 1, "f%d" % i)
	return false
