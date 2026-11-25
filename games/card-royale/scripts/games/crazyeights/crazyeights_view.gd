extends CardGameBase
## Crazy Eights vs one AI. Play a card matching the discard's rank or suit; 8s are wild and
## set the suit (auto-picked as your most-held suit). Can't play → draw. Empty your hand to win.

const CW := 92.0
const CH := 129.0

var _stock: Array = []
var _discard: Array = []
var _hand: Array = []     # you
var _ai: Array = []
var _wild := -1           # active suit after an 8 (-1 = none)
var _turn := "p"          # p | ai
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _counts: Label

func _ready() -> void:
	_chrome("CRAZY EIGHTS")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 60), 30, Color("#FFE07A"))
	_counts = label(_bar, "", Vector2(0, alt_y(1032)), Vector2(720, 40), 26, Color("#CDE6C4"))
	button(tr("ÇEK"), Vector2(180, alt_y(1104)), Vector2(180, 74), func(): draw())
	button("YENİ", Vector2(380, alt_y(1104)), Vector2(160, 74), func(): new_game())
	new_game()

func new_game() -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, _rng)
	_hand = d.slice(0, 7)
	_ai = d.slice(7, 14)
	_discard = [d[14]]
	_stock = d.slice(15, d.size())
	_wild = -1
	_turn = "p"
	_over = false
	_msg = tr("SEN OYNA")
	for c in _ai:
		c.face_up = false
	_render()

func _top() -> PlayingCard:
	return _discard.back()

func _valid(c: PlayingCard) -> bool:
	if c.rank == 8:
		return true
	if _wild >= 0:
		return c.suit == _wild
	var t := _top()
	return c.rank == t.rank or c.suit == t.suit

func _most_suit(hand: Array) -> int:
	var count := [0, 0, 0, 0]
	for c in hand:
		if c.rank != 8:
			count[c.suit] += 1
	var best := 0
	for s in 4:
		if count[s] > count[best]:
			best = s
	return best

func play(index: int) -> bool:
	if _turn != "p" or _over or index < 0 or index >= _hand.size():
		return false
	var c: PlayingCard = _hand[index]
	if not _valid(c):
		return false
	_hand.remove_at(index)
	c.face_up = true
	_discard.append(c)
	_wild = _most_suit(_hand) if c.rank == 8 else -1
	_juice.play("place", 1.0, -4.0)
	if _hand.is_empty():
		_finish("p")
		return true
	_turn = "ai"
	_render()
	ai_turn()
	return true

func draw() -> void:
	if _turn != "p" or _over:
		return
	_replenish()
	if not _stock.is_empty():
		var c: PlayingCard = _stock.pop_back()
		c.face_up = true
		_hand.append(c)
		_juice.play("stock", 1.0, -6.0)
	_turn = "ai"
	_render()
	ai_turn()

func ai_turn() -> void:
	if _turn != "ai" or _over:
		return
	var idx := -1
	for i in _ai.size():          # prefer a non-8 valid card
		if _ai[i].rank != 8 and _valid(_ai[i]):
			idx = i
			break
	if idx == -1:
		for i in _ai.size():
			if _valid(_ai[i]):
				idx = i
				break
	if idx >= 0:
		var c: PlayingCard = _ai[idx]
		_ai.remove_at(idx)
		c.face_up = true
		_discard.append(c)
		_wild = _most_suit(_ai) if c.rank == 8 else -1
		if _ai.is_empty():
			_finish("ai")
			return
	else:
		_replenish()
		if not _stock.is_empty():
			_ai.append(_stock.pop_back())
	_turn = "p"
	_msg = tr("SEN OYNA")
	_render()

func _replenish() -> void:
	if _stock.is_empty() and _discard.size() > 1:
		var top: PlayingCard = _discard.pop_back()
		_stock = _discard
		_discard = [top]
		Deck.shuffle(_stock, _rng)

func _finish(who: String) -> void:
	_over = true
	if who == "p":
		_msg = tr("KAZANDIN!")
		celebrate("KAZANDIN!")
	else:
		_msg = tr("AI KAZANDI")
	_render()

func _hand_x(i: int, n: int) -> float:
		# Bölen `n` idi: el `n-1` ADIM + BİR TAM KART kadar yer kaplar, yani
	# son kartın genişliği hesaba katılmıyordu ve kalabalık ellerde kartlar
	# ekranın iki yanından TAŞIYORDU (ölçüldü: 13 kartlık el -4.5..724.5,
	# tasarım eni 720). Bkz. `core/trick_game.gd::_hand_x` notu.
	var step := minf(CW + 8.0, (720.0 - 40.0 - CW) / float(maxi(n - 1, 1)))
	var total := step * (n - 1) + CW
	return (720.0 - total) * 0.5 + i * step

func _input(event: InputEvent) -> void:
	if _turn != "p" or _over:
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for i in range(_hand.size() - 1, -1, -1):   # topmost (rightmost) first
		if Rect2(Vector2(_hand_x(i, _hand.size()), 760), Vector2(CW, CH)).has_point(p):
			play(i)
			return

func _render() -> void:
	clear_cards()
	# AI hand (backs), top
	for i in _ai.size():
		var back := PlayingCard.new(2, 0, false)
		card_node(back, Vector2(_hand_x(i, _ai.size()), 150), CW, CH)
	# discard top, center
	card_node(_top(), Vector2((720 - CW) * 0.5, 540), CW, CH)
	# your hand, bottom
	for i in _hand.size():
		card_node(_hand[i], Vector2(_hand_x(i, _hand.size()), 760), CW, CH)
	if _info:
		var wild := "" if _wild < 0 else "   RENK: %s" % ["♠", "♥", "♦", "♣"][_wild]
		_info.text = _msg + wild
	if _counts:
		_counts.text = tr("SEN: %d      AI: %d      STOK: %d") % [_hand.size(), _ai.size(), _stock.size()]
