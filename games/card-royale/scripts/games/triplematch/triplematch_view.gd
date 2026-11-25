extends CardGameBase
## Triple Match — a 3×3 board; tap three cards of the SAME RANK to clear them; empty slots
## refill from the stock. Clear the board and the stock to win.

const N := 9
const CW := 140.0
const CH := 196.0
const GAP := 16.0

var _board: Array = []   # 9 entries: PlayingCard or null
var _stock: Array = []
var _sel: Array = []
var _nodes: Array = []   # CardArt per slot (or null)
var _matches := 0
var _won := false
var _rng: RandomNumberGenerator
var _stat: Label

func _ready() -> void:
	_chrome("TRIPLE MATCH")
	_rng = Deck.make_rng(0)
	_stat = label(_bar, "", Vector2(0, alt_y(1040)), Vector2(720, 40), 28, Color("#CDE6C4"))
	button("YENİ", Vector2(260, alt_y(1108)), Vector2(200, 74), func(): new_game())
	new_game()

func _origin() -> Vector2:
	var bw := 3 * CW + 2 * GAP
	return Vector2((720.0 - bw) * 0.5, 220.0)

func _slot_pos(i: int) -> Vector2:
	return _origin() + Vector2((i % 3) * (CW + GAP), (i / 3) * (CH + GAP))

func new_game(seed_val := 0) -> void:
	var s := seed_val
	if s == 0:
		s = _rng.randi_range(1, 900000)
	var deck := Deck.standard(true)
	Deck.shuffle(deck, Deck.make_rng(s))
	_board = []
	for i in N:
		_board.append(deck[i])
	_stock = deck.slice(N, deck.size())
	_sel = []
	_matches = 0
	_won = false
	_render()

func tap(i: int) -> void:
	if _won or i < 0 or i >= N or _board[i] == null:
		return
	if _sel.has(i):
		_sel.erase(i)
	else:
		_sel.append(i)
	if _sel.size() == 3:
		var r0: int = _board[_sel[0]].rank
		var same: bool = _board[_sel[1]].rank == r0 and _board[_sel[2]].rank == r0
		if same:
			for j in _sel:
				_board[j] = _stock.pop_back() if not _stock.is_empty() else null
			_matches += 1
			_juice.play("place", 1.15, -3.0)
			if _is_clear():
				_won = true
				banner("TAMAM!")
		else:
			_juice.play("invalid", 0.7, -8.0)
		_sel = []
	else:
		_juice.play("flip", 1.05, -8.0)
	_render()

func _is_clear() -> bool:
	if not _stock.is_empty():
		return false
	for c in _board:
		if c != null:
			return false
	return true

func _input(event: InputEvent) -> void:
	if _won:
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for i in N:
		if _board[i] != null and Rect2(_slot_pos(i), Vector2(CW, CH)).has_point(p):
			tap(i)
			return

func _render() -> void:
	clear_cards()
	_nodes = []
	for i in N:
		if _board[i] == null:
			_nodes.append(null)
			continue
		var art := card_node(_board[i], _slot_pos(i), CW, CH)
		if _sel.has(i):
			art.modulate = Color(1.4, 1.3, 0.7)
		_nodes.append(art)
	if _stat:
		_stat.text = tr("EŞLEŞME  %d      STOK  %d") % [_matches, _stock.size()]
