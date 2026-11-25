extends SolitaireView
## Scorpion — a one-deck Spider cousin. Build DOWN by SUIT; grab any face-up card with
## everything on top (Spider-style, group needn't be ordered). An empty column takes a King.
## When a column's top 13 cards form a full K→A same-suit run, it's whisked to a foundation.
## The 3-card stock deals one onto each of the first three columns. Clear all four suits to win.

func game_key() -> String: return "scorpion"
func game_title() -> String: return "SCORPION"

func _metrics() -> void:
	CW = 88.0
	CH = 123.2

func setup_piles() -> void:
	add_pile("stock", Pile.Type.STOCK, Vector2(MARGIN, TOP_Y))
	var fx0 := 720.0 - MARGIN - (4.0 * CW + 3.0 * GAP)
	for i in 4:
		add_pile("f%d" % i, Pile.Type.FOUNDATION, Vector2(fx0 + i * (CW + GAP), TOP_Y))
	var ty := TOP_Y + CH + 34.0
	for i in 7:
		add_pile("t%d" % i, Pile.Type.TABLEAU, Vector2(MARGIN + i * (CW + GAP), ty), 26.0, 16.0, true)

func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(false)
	Deck.shuffle(d, rng)
	var idx := 0
	for col in 7:
		for row in 7:
			var c: PlayingCard = d[idx]
			idx += 1
			c.face_up = not (col < 4 and row < 3)   # first 4 cols bury their top 3 rows
			pile("t%d" % col).push(c)
	while idx < d.size():                            # 3 cards remain in stock
		var c: PlayingCard = d[idx]
		idx += 1
		c.face_up = false
		pile("stock").push(c)

func deal_sequence() -> Array:
	var seq: Array = []
	for c in 7:
		for i in 7:
			seq.append({"id": "t%d" % c, "index": i})
	return seq

func deal_source() -> Vector2:
	return origin("stock")

func pick_group(id: String, index: int) -> Array:
	if id[0] != "t":
		return []
	var p := pile(id)
	var c := p.at(index)
	if c == null or not c.face_up:
		return []
	var ids: Array = []
	for i in range(index, p.size()):
		ids.append(p.at(i).uid)
	return ids

func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	if to_id[0] != "t":
		return false
	var moving := pile(from_id).at(from_index)
	if moving == null:
		return false
	var top := pile(to_id).top()
	if top == null:
		return moving.rank == 13          # empty column takes a King (+ its group)
	return moving.suit == top.suit and moving.rank == top.rank - 1

func on_tap(id: String, _index: int) -> void:
	if id == "stock":
		do_stock()

func do_stock() -> void:
	if pile("stock").is_empty():
		return
	_snapshot()
	for col in 3:
		if pile("stock").is_empty():
			break
		var c := pile("stock").pop()
		c.face_up = true
		pile("t%d" % col).push(c)
	_juice.play("stock", 0.95, -6.0)
	_moves += 1
	_flip_and_remove()
	_after_move()

func post_move(_from_id: String) -> void:
	_flip_and_remove()

## Flip any newly-exposed tableau top, then sweep completed K→A same-suit runs to a foundation.
func _flip_and_remove() -> void:
	_flip_tops()
	for i in 7:
		_try_remove("t%d" % i)
	_flip_tops()

func _flip_tops() -> void:
	for i in 7:
		var p := pile("t%d" % i)
		if not p.is_empty() and not p.top().face_up:
			p.top().face_up = true

func _try_remove(col_id: String) -> void:
	var p := pile(col_id)
	if p.size() < 13:
		return
	var start := p.size() - 13
	var suit := p.at(start).suit
	for k in 13:
		var c := p.at(start + k)
		if not c.face_up or c.suit != suit or c.rank != 13 - k:
			return
	var fnd := -1
	for i in 4:
		if pile("f%d" % i).is_empty():
			fnd = i
			break
	if fnd < 0:
		return
	pile("f%d" % fnd).push_many(p.take_from(start))
	_juice.play("win", 1.2, -2.0)

func is_won() -> bool:
	for i in 4:
		if pile("f%d" % i).size() != 13:
			return false
	return true
