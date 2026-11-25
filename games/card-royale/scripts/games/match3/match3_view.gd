extends CardGameBase
## Match-3 Kart — swap two adjacent tiles to line up 3+ of the same rank; matches clear,
## tiles fall, new ones drop in, and cascades chain. Tiles are the low cards A–6. Score-based.

const COLS := 6
const ROWS := 8
const TYPES := 6          # ranks 1..6
const TW := 104.0
const TH := 104.0
const GAP := 6.0

var _grid: Array = []     # COLS*ROWS ints (0..5), -1 = empty
var _sel := -1
var _score := 0
var _rng: RandomNumberGenerator
var _stat: Label

func _ready() -> void:
	_chrome(tr("MATCH-3 KART"))
	_rng = Deck.make_rng(0)
	_stat = label(_bar, "", Vector2(0, alt_y(1040)), Vector2(720, 40), 30, Color("#FFE07A"))
	button("YENİ", Vector2(260, alt_y(1108)), Vector2(200, 74), func(): new_game())
	new_game()

func _idx(c: int, r: int) -> int:
	return r * COLS + c

func _origin() -> Vector2:
	var bw := COLS * TW + (COLS - 1) * GAP
	return Vector2((720.0 - bw) * 0.5, 160.0)

func _cell_pos(cell: int) -> Vector2:
	return _origin() + Vector2((cell % COLS) * (TW + GAP), (cell / COLS) * (TH + GAP))

func new_game() -> void:
	_grid = []
	_grid.resize(COLS * ROWS)
	for i in _grid.size():
		_grid[i] = _rng.randi_range(0, TYPES - 1)
	# reroll any starting matches so the board opens quiet
	var guard := 0
	while not _find_matches().is_empty() and guard < 200:
		for i in _find_matches():
			_grid[i] = _rng.randi_range(0, TYPES - 1)
		guard += 1
	_sel = -1
	_score = 0
	_render()

func _find_matches() -> Array:
	var marked := {}
	for r in ROWS:
		var run := 1
		for c in range(1, COLS):
			if _grid[_idx(c, r)] == _grid[_idx(c - 1, r)] and _grid[_idx(c, r)] != -1:
				run += 1
			else:
				if run >= 3:
					for k in run:
						marked[_idx(c - 1 - k, r)] = true
				run = 1
		if run >= 3:
			for k in run:
				marked[_idx(COLS - 1 - k, r)] = true
	for c in COLS:
		var run := 1
		for r in range(1, ROWS):
			if _grid[_idx(c, r)] == _grid[_idx(c, r - 1)] and _grid[_idx(c, r)] != -1:
				run += 1
			else:
				if run >= 3:
					for k in run:
						marked[_idx(c, r - 1 - k)] = true
				run = 1
		if run >= 3:
			for k in run:
				marked[_idx(c, ROWS - 1 - k)] = true
	return marked.keys()

## Clear matches, drop, refill, repeat. Returns the total tiles cleared.
func _resolve() -> int:
	var total := 0
	while true:
		var m := _find_matches()
		if m.is_empty():
			break
		total += m.size()
		for i in m:
			_grid[i] = -1
		# gravity per column
		for c in COLS:
			var stack: Array = []
			for r in range(ROWS - 1, -1, -1):
				if _grid[_idx(c, r)] != -1:
					stack.append(_grid[_idx(c, r)])
			for r in range(ROWS - 1, -1, -1):
				var k := ROWS - 1 - r
				_grid[_idx(c, r)] = stack[k] if k < stack.size() else _rng.randi_range(0, TYPES - 1)
	_score += total
	return total

func _adjacent(a: int, b: int) -> bool:
	return absi(a % COLS - b % COLS) + absi(a / COLS - b / COLS) == 1

func tap(cell: int) -> void:
	if cell < 0 or cell >= _grid.size():
		return
	if _sel == -1:
		_sel = cell
		_render()
		return
	if _sel == cell:
		_sel = -1
		_render()
		return
	if _adjacent(_sel, cell):
		var a := _sel
		_sel = -1
		_grid[a] ^= _grid[cell]; _grid[cell] ^= _grid[a]; _grid[a] ^= _grid[cell]  # swap
		if _find_matches().is_empty():
			_grid[a] ^= _grid[cell]; _grid[cell] ^= _grid[a]; _grid[a] ^= _grid[cell]  # swap back
			_juice.play("invalid", 0.7, -8.0)
		else:
			_resolve()
			_juice.play("place", 1.1, -3.0)
	else:
		_sel = cell
	_render()

func _input(event: InputEvent) -> void:
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for i in _grid.size():
		if Rect2(_cell_pos(i), Vector2(TW, TH)).has_point(p):
			tap(i)
			return

func _render() -> void:
	clear_cards()
	for i in _grid.size():
		if _grid[i] == -1:
			continue
		var art := card_node(PlayingCard.new(_grid[i] + 1, PlayingCard.Suit.SPADES, true), _cell_pos(i), TW, TW * 1.0)
		if i == _sel:
			art.modulate = Color(1.4, 1.3, 0.7)
	if _stat:
		_stat.text = tr("SKOR  %d") % _score
