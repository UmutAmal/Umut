extends CardGameBase
## Sıra Yığını (solo). Empty your 20-card stock by playing onto 4 shared build piles that
## go 1→12. Play from your hand or your stock top; refill the hand to 5. A pile that reaches
## 12 is cleared and recycled. Clear the stock to win.

const CW := 92.0
const CH := 129.0

var _draw: Array = []
var _completed: Array = []
var _stock: Array = []
var _hand: Array = []
var _builds: Array = []      # 4 arrays of PlayingCard
var _won := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _stat: Label

func _ready() -> void:
	_chrome("SIRA YIĞINI")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 56), 28, Color("#FFE07A"))
	_stat = label(_bar, "", Vector2(0, alt_y(1032)), Vector2(720, 40), 26, Color("#CDE6C4"))
	button("YENİ", Vector2(260, alt_y(1104)), Vector2(200, 74), func(): new_game())
	new_game()

func new_game() -> void:
	var full: Array = []
	for s in 4:
		for r in range(1, 13):        # ranks 1..12, four suits → 48 cards
			full.append(PlayingCard.new(r, s, true))
	Deck.shuffle(full, _rng)
	_stock = full.slice(0, 20)
	_hand = full.slice(20, 25)
	_draw = full.slice(25, full.size())
	_completed = []
	_builds = [[], [], [], []]
	_won = false
	_msg = tr("STOK'U BİTİR")
	_render()

func _next(b: int) -> int:
	return _builds[b].size() + 1

func _place(c: PlayingCard, b: int) -> void:
	_builds[b].append(c)
	if _builds[b].size() == 12:
		_completed += _builds[b]
		_builds[b] = []
	_juice.play("place", 1.0, -4.0)

func try_play_hand(i: int) -> bool:
	if _won or i < 0 or i >= _hand.size():
		return false
	var c: PlayingCard = _hand[i]
	for b in 4:
		if _next(b) == c.rank:
			_place(c, b)
			_hand.remove_at(i)
			if _hand.is_empty():
				_refill()
			_render()
			return true
	return false

func try_play_stock() -> bool:
	if _won or _stock.is_empty():
		return false
	var c: PlayingCard = _stock.back()
	for b in 4:
		if _next(b) == c.rank:
			_place(c, b)
			_stock.pop_back()
			if _stock.is_empty():
				_finish()
			_render()
			return true
	return false

func _refill() -> void:
	while _hand.size() < 5:
		if _draw.is_empty():
			if _completed.is_empty():
				break
			_draw = _completed
			_completed = []
			Deck.shuffle(_draw, _rng)
		_hand.append(_draw.pop_back())

func _finish() -> void:
	_won = true
	_msg = tr("KAZANDIN!")
	celebrate("KAZANDIN!")

func _build_x(b: int) -> float:
	return (720.0 - (4.0 * CW + 3.0 * 16.0)) * 0.5 + b * (CW + 16.0)

func _hand_x(i: int) -> float:
	var n := _hand.size()
		# Bölen `n` idi: el `n-1` ADIM + BİR TAM KART kadar yer kaplar, yani
	# son kartın genişliği hesaba katılmıyordu ve kalabalık ellerde kartlar
	# ekranın iki yanından TAŞIYORDU (ölçüldü: 13 kartlık el -4.5..724.5,
	# tasarım eni 720). Bkz. `core/trick_game.gd::_hand_x` notu.
	var step := minf(CW + 10.0, (720.0 - 40.0 - CW) / float(maxi(n - 1, 1)))
	return (720.0 - (step * (n - 1) + CW)) * 0.5 + i * step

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
	# stock top
	if Rect2(Vector2(40, 560), Vector2(CW, CH)).has_point(p):
		try_play_stock()
		return
	for i in range(_hand.size() - 1, -1, -1):
		if Rect2(Vector2(_hand_x(i), 760), Vector2(CW, CH)).has_point(p):
			try_play_hand(i)
			return

func _render() -> void:
	clear_cards()
	if not _stock.is_empty():
		card_node(_stock.back(), Vector2(40, 560), CW, CH)
	for b in 4:
		if _builds[b].is_empty():
			continue
		card_node(_builds[b].back(), Vector2(_build_x(b), 300), CW, CH)
	for i in _hand.size():
		card_node(_hand[i], Vector2(_hand_x(i), 760), CW, CH)
	if _info:
		_info.text = _msg
	if _stat:
		_stat.text = tr("STOK: %d      DESTE: %d") % [_stock.size(), _draw.size()]
