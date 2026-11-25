extends SolitaireView
## TriPeaks — a board game on the shared engine. 28 cards in three overlapping peaks; a
## card is "free" once the two cards covering it below are gone. Tap a free card that is
## one rank away (with A–K wrap) from the waste top to sweep it there; tap the stock to
## turn the next card. Clear all three peaks to win. (Tap-driven; no dragging.)

## For each of the 28 board slots, the two slots directly covering it below (empty = free).
const COVERS := [
	[3, 4], [5, 6], [7, 8],
	[9, 10], [10, 11], [12, 13], [13, 14], [15, 16], [16, 17],
	[18, 19], [19, 20], [20, 21], [21, 22], [22, 23], [23, 24], [24, 25], [25, 26], [26, 27],
	[], [], [], [], [], [], [], [], [], [],
]

func game_key() -> String: return "tripeaks"
func game_title() -> String: return "TRI PEAKS"

func _metrics() -> void:
	CW = 62.0
	CH = 86.0
	GAP = 6.0
	MARGIN = 13.0
	TOP_Y = 20.0

func _row_of(idx: int) -> int:
	if idx < 3: return 0
	if idx < 9: return 1
	if idx < 18: return 2
	return 3

func setup_piles() -> void:
	var dy := 30.0
	var pos: Array = []
	pos.resize(28)
	# base row (18..27) laid out left→right, then each upper card centers over its two covers
	for i in 10:
		pos[18 + i] = Vector2(MARGIN + i * (CW + GAP), TOP_Y + 3.0 * dy)
	for idx in range(17, -1, -1):
		var cov: Array = COVERS[idx]
		var mid: float = (pos[cov[0]].x + pos[cov[1]].x) * 0.5
		pos[idx] = Vector2(mid, TOP_Y + _row_of(idx) * dy)
	for i in 28:
		add_pile("b%d" % i, Pile.Type.TABLEAU, pos[i], 0.0, 0.0, false, false)
	# stock + waste sit below the peaks
	var ty := TOP_Y + 3.0 * dy + CH + 34.0
	add_pile("stock", Pile.Type.STOCK, Vector2(MARGIN + 2.0 * (CW + GAP), ty))
	add_pile("waste", Pile.Type.WASTE, Vector2(MARGIN + 4.0 * (CW + GAP), ty))

func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, rng)
	for i in 28:
		var c: PlayingCard = d[i]
		c.face_up = true
		pile("b%d" % i).push(c)
	var wc: PlayingCard = d[28]
	wc.face_up = true
	pile("waste").push(wc)
	for i in range(29, d.size()):
		var c: PlayingCard = d[i]
		c.face_up = false
		pile("stock").push(c)

func deal_sequence() -> Array:
	var seq: Array = []
	for i in 28:
		seq.append({"id": "b%d" % i, "index": 0})
	return seq

func deal_source() -> Vector2:
	return origin("stock")

func is_free(id: String) -> bool:
	if id[0] != "b":
		return false
	var idx := int(id.substr(1))
	if pile(id).is_empty():
		return false
	for child in COVERS[idx]:
		if not pile("b%d" % int(child)).is_empty():
			return false
	return true

func _adjacent(a: int, b: int) -> bool:
	return absi(a - b) == 1 or (a == 1 and b == 13) or (a == 13 and b == 1)

func pick_group(_id: String, _index: int) -> Array:
	return []   # tap-driven; nothing is dragged

func can_drop(from_id: String, _from_index: int, to_id: String) -> bool:
	if to_id != "waste":
		return false
	var c := pile(from_id).top()
	var w := pile("waste").top()
	return c != null and w != null and is_free(from_id) and _adjacent(c.rank, w.rank)

func on_tap(id: String, _index: int) -> void:
	if id == "stock":
		do_stock()
		return
	if id[0] == "b" and can_drop(id, 0, "waste"):
		do_move(id, 0, "waste")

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

func is_won() -> bool:
	for i in 28:
		if not pile("b%d" % i).is_empty():
			return false
	return true
