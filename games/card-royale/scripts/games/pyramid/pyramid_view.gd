extends SolitaireView
## Pyramid — a board game: 28 cards in a 7-row pyramid. Remove pairs of exposed cards whose
## ranks sum to 13 (A=1 … K=13); a King is removed on its own. A card is exposed when the two
## cards resting on it are gone. Tap the stock to turn a card to the waste (which can pair
## too). Clear the whole pyramid to win. (Tap two cards; no dragging.)

const TRI := [0, 1, 3, 6, 10, 15, 21, 28]   # triangular offsets for rows 0..7

var _cov: Dictionary = {}   # slot idx -> [covering idx, covering idx]
var _sel := ""              # currently selected free card's pile id ("" = none)

func game_key() -> String: return "pyramid"
func game_title() -> String: return "PYRAMID"

func _metrics() -> void:
	CW = 64.0
	CH = 90.0
	GAP = 6.0
	MARGIN = 12.0
	TOP_Y = 24.0

func setup_piles() -> void:
	var sx := 47.0
	var dy := 42.0
	for r in 7:
		for i in range(r + 1):
			var idx: int = TRI[r] + i
			if r < 6:
				_cov[idx] = [TRI[r + 1] + i, TRI[r + 1] + i + 1]
			else:
				_cov[idx] = []
			var x := 360.0 - CW * 0.5 + (float(i) - float(r) * 0.5) * sx
			add_pile("p%d" % idx, Pile.Type.TABLEAU, Vector2(x, TOP_Y + r * dy), 0.0, 0.0, false, false)
	var ty := TOP_Y + 6.0 * dy + CH + 26.0
	add_pile("stock", Pile.Type.STOCK, Vector2(MARGIN + (CW + GAP), ty))
	add_pile("waste", Pile.Type.WASTE, Vector2(MARGIN + 3.0 * (CW + GAP), ty))
	add_pile("done", Pile.Type.FOUNDATION, Vector2(720.0 - MARGIN - CW, TOP_Y))

func deal_into(rng: RandomNumberGenerator) -> void:
	# SEÇİMİ SIFIRLA: `_sel` yeni oyunu aşıyordu — önceki oyundan kalan seçimle ilk dokunuş
	# oyuncunun seçmediği bir kartı da eşleştirip yok ediyordu.
	_sel = ""
	var d := Deck.standard(true)
	Deck.shuffle(d, rng)
	for i in 28:
		var c: PlayingCard = d[i]
		c.face_up = true
		pile("p%d" % i).push(c)
	for i in range(28, d.size()):
		var c: PlayingCard = d[i]
		c.face_up = false
		pile("stock").push(c)

func deal_sequence() -> Array:
	var seq: Array = []
	for i in 28:
		seq.append({"id": "p%d" % i, "index": 0})
	return seq

func deal_source() -> Vector2:
	return origin("stock")

func is_free(id: String) -> bool:
	if id == "waste":
		return not pile("waste").is_empty()
	if id[0] == "p":
		if pile(id).is_empty():
			return false
		for child in _cov[int(id.substr(1))]:
			if not pile("p%d" % int(child)).is_empty():
				return false
		return true
	return false

func pick_group(_id: String, _index: int) -> Array:
	return []   # tap-driven

func on_tap(id: String, _index: int) -> void:
	if id == "stock":
		_deselect()
		do_stock()
		return
	if not is_free(id):
		return
	var c := pile(id).top()
	if c == null:
		return
	if c.rank == 13:                 # a King clears on its own
		_deselect()
		_remove([id])
		return
	if _sel == "":
		_select(id)
	elif _sel == id:
		_deselect()
	else:
		var sc := pile(_sel).top()
		if sc != null and sc.rank + c.rank == 13:
			var pair := [_sel, id]
			_deselect()
			_remove(pair)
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
			c.face_up = true
			pile("done").push(c)
	_juice.play("place", 1.1, -3.0)
	_moves += 1
	_after_move()

func do_stock() -> void:
	if pile("stock").is_empty() and pile("waste").is_empty():
		return
	_snapshot()
	if not pile("stock").is_empty():
		var c := pile("stock").pop()
		c.face_up = true
		pile("waste").push(c)
	else:
		while not pile("waste").is_empty():
			var c := pile("waste").pop()
			c.face_up = false
			pile("stock").push(c)
	_juice.play("stock", randf_range(0.98, 1.04), -6.0)
	_moves += 1
	_after_move()

func is_won() -> bool:
	for i in 28:
		if not pile("p%d" % i).is_empty():
			return false
	return true
