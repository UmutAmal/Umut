extends SolitaireView
## Kart Çifti — a pairs solitaire on the shared engine. 52 cards across 8 columns; tap two
## exposed column tops of EQUAL RANK to remove the pair. Clear the board to win. (Tap-driven.)

var _sel := ""

func game_key() -> String: return "pairs"
func game_title() -> String: return "KART ÇİFTİ"

func _metrics() -> void:
	CW = 76.0
	CH = 106.0
	GAP = 6.0
	MARGIN = 14.0
	TOP_Y = 30.0

func setup_piles() -> void:
	add_pile("done", Pile.Type.FOUNDATION, Vector2(720.0 - MARGIN - CW, TOP_Y))
	var ty := TOP_Y + CH + 20.0
	for i in 8:
		add_pile("t%d" % i, Pile.Type.TABLEAU, Vector2(MARGIN + i * (CW + GAP), ty), 22.0, 22.0, true)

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

func pick_group(_id: String, _index: int) -> Array:
	return []   # tap-driven

func on_tap(id: String, index: int) -> void:
	if id[0] != "t" or index != pile(id).size() - 1 or pile(id).is_empty():
		return
	if _sel == "":
		_select(id)
	elif _sel == id:
		_deselect()
	else:
		var a := pile(_sel).top()
		var b := pile(id).top()
		if a != null and b != null and a.rank == b.rank:
			var s := _sel
			_deselect()
			_remove([s, id])
		else:
			_deselect()
			_select(id)

func _select(id: String) -> void:
	_sel = id
	var c := pile(id).top()
	if c:
		_nodes[c.uid].modulate = Color(1.4, 1.3, 0.7)

func _deselect() -> void:
	if _sel != "":
		var c := pile(_sel).top()
		if c and _nodes.has(c.uid):
			_nodes[c.uid].modulate = Color.WHITE
		_sel = ""

func _remove(ids: Array) -> void:
	_snapshot()
	for id in ids:
		var c := pile(id).pop()
		if c:
			pile("done").push(c)
	_juice.play("place", 1.15, -3.0)
	_moves += 1
	_after_move()

func is_won() -> bool:
	for i in 8:
		if not pile("t%d" % i).is_empty():
			return false
	return true
