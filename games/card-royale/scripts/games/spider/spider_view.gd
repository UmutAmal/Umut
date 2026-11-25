extends SolitaireView
## Spider — two decks, 10 columns. Build DOWN by rank (any suit); a group is movable only
## if it's a same-suit descending run. The stock deals one card onto every column. A full
## K→A same-suit run is swept to a foundation. Clear all eight suits to win.

func game_key() -> String: return "spider"
func game_title() -> String: return "SPIDER"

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
	for i in 8:
		add_pile("f%d" % i, Pile.Type.FOUNDATION, Vector2(_col_x(i + 2), TOP_Y))
	var ty := TOP_Y + CH + 26.0
	for i in 10:
		add_pile("t%d" % i, Pile.Type.TABLEAU, Vector2(_col_x(i), ty), 24.0, 13.0, true)

func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.double(false)
	Deck.shuffle(d, rng)
	var idx := 0
	for col in 10:
		var n := 6 if col < 4 else 5   # 4×6 + 6×5 = 54 dealt
		for row in n:
			var c: PlayingCard = d[idx]
			idx += 1
			c.face_up = (row == n - 1)
			pile("t%d" % col).push(c)
	while idx < d.size():              # 50 remain in stock
		var c: PlayingCard = d[idx]
		idx += 1
		c.face_up = false
		pile("stock").push(c)

func deal_sequence() -> Array:
	var seq: Array = []
	for c in 10:
		for i in pile("t%d" % c).size():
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
	var run := true    # a movable group must be a same-suit descending run
	for i in range(index, p.size() - 1):
		var a := p.at(i)
		var b := p.at(i + 1)
		if a.suit != b.suit or b.rank != a.rank - 1:
			run = false
			break
	if run:
		var ids: Array = []
		for i in range(index, p.size()):
			ids.append(p.at(i).uid)
		return ids
	if index == p.size() - 1:
		return [c.uid]
	return []

func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	if to_id[0] != "t":
		return false
	var moving := pile(from_id).at(from_index)
	if moving == null:
		return false
	var top := pile(to_id).top()
	if top == null:
		return true                 # empty column takes anything
	return moving.rank == top.rank - 1   # build down by rank, any suit

func on_tap(id: String, _index: int) -> void:
	if id == "stock":
		do_stock()

func do_stock() -> void:
	if pile("stock").is_empty():
		return
	_snapshot()
	for col in 10:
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

func _flip_and_remove() -> void:
	_flip_tops()
	for i in 10:
		_try_remove("t%d" % i)
	_flip_tops()

func _flip_tops() -> void:
	for i in 10:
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
	for i in 8:
		if pile("f%d" % i).is_empty():
			fnd = i
			break
	if fnd < 0:
		return
	pile("f%d" % fnd).push_many(p.take_from(start))
	_juice.play("win", 1.2, -2.0)

func is_won() -> bool:
	for i in 8:
		if pile("f%d" % i).size() != 13:
			return false
	return true
