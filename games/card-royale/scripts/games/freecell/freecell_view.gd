extends SolitaireView
## FreeCell on the shared SolitaireView engine. 8 columns, 4 free cells, supermove rule.

func game_key() -> String: return "freecell"
func game_title() -> String: return "FREECELL"

func _metrics() -> void:
	CW = 80.0
	CH = 112.0
	GAP = 8.0
	MARGIN = 12.0
	TOP_Y = 30.0

func setup_piles() -> void:
	for i in 4:
		add_pile("c%d" % i, Pile.Type.FREE, Vector2(MARGIN + i * (CW + GAP), TOP_Y))
	var fx0 := 720.0 - MARGIN - (4.0 * CW + 3.0 * GAP)
	for i in 4:
		add_pile("f%d" % i, Pile.Type.FOUNDATION, Vector2(fx0 + i * (CW + GAP), TOP_Y))
	var ty := TOP_Y + CH + 30.0
	for i in 8:
		add_pile("t%d" % i, Pile.Type.TABLEAU, Vector2(MARGIN + i * (CW + GAP), ty), 26.0, 26.0, true)

func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, rng)
	for i in d.size():
		pile("t%d" % (i % 8)).push(d[i])

func deal_sequence() -> Array:
	var seq: Array = []
	for c in 8:
		for i in pile("t%d" % c).size():
			seq.append({"id": "t%d" % c, "index": i})
	return seq

func deal_source() -> Vector2:
	return Vector2(360, TOP_Y)

func pick_group(id: String, index: int) -> Array:
	var p := pile(id)
	var c := p.at(index)
	if c == null:
		return []
	if id[0] == "t":
		var slice: Array = []
		for i in range(index, p.size()):
			slice.append(p.at(i))
		if FreeCell.is_run(slice):
			var ids: Array = []
			for cc in slice:
				ids.append(cc.uid)
			return ids
		if index == p.size() - 1:
			return [c.uid]
		return []
	if index != p.size() - 1:
		return []
	return [c.uid]

func max_supermove(to_id: String) -> int:
	var free_empty := 0
	for i in 4:
		if pile("c%d" % i).is_empty():
			free_empty += 1
	var empty_cols := 0
	for i in 8:
		if pile("t%d" % i).is_empty():
			empty_cols += 1
	if to_id[0] == "t" and pile(to_id).is_empty():
		empty_cols -= 1
	empty_cols = maxi(empty_cols, 0)
	return (1 + free_empty) * int(pow(2.0, float(empty_cols)))

func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	var from := pile(from_id)
	var to := pile(to_id)
	var moving := from.at(from_index)
	if moving == null:
		return false
	var group_size := from.size() - from_index
	if to_id[0] == "f":
		return group_size == 1 and FreeCell.can_stack_foundation(moving, to.top())
	if to_id[0] == "c":
		return group_size == 1 and to.is_empty()
	if to_id[0] == "t":
		return group_size <= max_supermove(to_id) and FreeCell.can_stack_tableau(moving, to.top())
	return false

func on_tap(id: String, index: int) -> void:
	var p := pile(id)
	if index == p.size() - 1:
		try_auto_foundation(id)

func try_auto_foundation(from_id: String) -> bool:
	var p := pile(from_id)
	var c := p.top()
	if c == null:
		return false
	for i in 4:
		if FreeCell.can_stack_foundation(c, pile("f%d" % i).top()):
			return do_move(from_id, p.size() - 1, "f%d" % i)
	return false

func is_won() -> bool:
	for i in 4:
		if pile("f%d" % i).size() != 13:
			return false
	return true
