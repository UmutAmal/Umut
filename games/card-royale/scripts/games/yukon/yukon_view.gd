extends SolitaireView
## Yukon — Klondike's rowdier cousin: no stock, all-but-the-buried cards face-up, and you
## may grab ANY face-up card together with everything piled on it (the group needn't be an
## ordered run — only the bottom card must land legally). Tableau/foundation rules match
## Klondike, so we reuse its static rule checks.

func game_key() -> String: return "yukon"
func game_title() -> String: return "YUKON"

func setup_piles() -> void:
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
	# Klondike-style base: column i has i face-down + 1 face-up
	for col in 7:
		for row in range(col + 1):
			var c: PlayingCard = d[idx]
			idx += 1
			c.face_up = (row == col)
			pile("t%d" % col).push(c)
	# then 4 extra face-up cards onto columns 1..6  (28 + 24 = 52)
	for col in range(1, 7):
		for _e in 4:
			var c: PlayingCard = d[idx]
			idx += 1
			c.face_up = true
			pile("t%d" % col).push(c)

func deal_sequence() -> Array:
	var seq: Array = []
	for c in 7:
		for i in pile("t%d" % c).size():
			seq.append({"id": "t%d" % c, "index": i})
	return seq

func deal_source() -> Vector2:
	return Vector2(360, TOP_Y)

func pick_group(id: String, index: int) -> Array:
	var p := pile(id)
	var c := p.at(index)
	if c == null or not c.face_up:
		return []
	if id[0] == "f":
		if index != p.size() - 1:
			return []
		return [c.uid]
	var ids: Array = []   # any face-up card carries everything above it
	for i in range(index, p.size()):
		ids.append(p.at(i).uid)
	return ids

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
	var p := pile(id)
	if index == p.size() - 1:
		try_auto_foundation(id)

func try_auto_foundation(from_id: String) -> bool:
	var p := pile(from_id)
	var c := p.top()
	if c == null or not c.face_up:
		return false
	for i in 4:
		if Klondike.can_stack_foundation(c, pile("f%d" % i).top()):
			return do_move(from_id, p.size() - 1, "f%d" % i)
	return false

func is_won() -> bool:
	for i in 4:
		if pile("f%d" % i).size() != 13:
			return false
	return true
