extends CardGameBase
## Yaniv vs AI. Each turn discard a valid group (a single card, a set of equal rank, or a
## run of 3+ in one suit), then draw one. Call YANIV when your hand totals ≤ 7 (A=1, face=10):
## lowest hand wins — but if the AI ties or beats you (Assaf), you lose.

const CW := 92.0
const CH := 129.0

var _stock: Array = []
var _discard: Array = []
var _hand: Array = []
var _ai: Array = []
var _sel: Array = []      # selected indices in your hand
var _turn := "p"
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _val_label: Label

func _ready() -> void:
	_chrome("YANIV")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 56), 28, Color("#FFE07A"))
	_val_label = label(_bar, "", Vector2(0, 690), Vector2(720, 40), 26, Color("#CDE6C4"))
	button("AT + ÇEK", Vector2(140, alt_y(1104)), Vector2(200, 74), func(): discard_draw())
	button("YANIV", Vector2(360, alt_y(1104)), Vector2(200, 74), func(): call_yaniv())
	new_game()

func new_game() -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, _rng)
	_hand = d.slice(0, 5)
	_ai = d.slice(5, 10)
	_discard = [d[10]]
	_stock = d.slice(11, d.size())
	for c in _ai:
		c.face_up = false
	_sel = []
	_turn = "p"
	_over = false
	_msg = tr("GRUP SEÇ + AT")
	_render()

func hand_value(hand: Array) -> int:
	var v := 0
	for c in hand:
		v += Rummy.val(c)
	return v

func _valid_group(cards: Array) -> bool:
	if cards.size() == 1:
		return true
	return Rummy.is_set(cards) or Rummy.is_run(cards)

func discard_draw() -> void:
	if _turn != "p" or _over or _sel.is_empty():
		return
	var group: Array = []
	for i in _sel:
		group.append(_hand[i])
	if not _valid_group(group):
		_msg = tr("GEÇERSİZ GRUP")
		_render()
		return
	# remove selected (high→low indices) and discard them
	var idxs := _sel.duplicate()
	idxs.sort()
	idxs.reverse()
	for i in idxs:
		_hand.remove_at(i)
	for c in group:
		c.face_up = true
	_discard = group
	_sel = []
	_replenish()
	if not _stock.is_empty():
		_hand.append(_stock.pop_back())
	_juice.play("place", 1.0, -4.0)
	_turn = "ai"
	_render()
	_ai_turn()

func call_yaniv() -> void:
	if _turn != "p" or _over:
		return
	if hand_value(_hand) > 7:
		_msg = tr("EL 7'DEN FAZLA")
		_render()
		return
	_finish(true)

func _ai_turn() -> void:
	if _over:
		return
	# discard the highest single card, then draw
	var wi := 0
	for i in _ai.size():
		if Rummy.val(_ai[i]) > Rummy.val(_ai[wi]):
			wi = i
	var c: PlayingCard = _ai[wi]
	_ai.remove_at(wi)
	c.face_up = true
	_discard = [c]
	_replenish()
	if not _stock.is_empty():
		_ai.append(_stock.pop_back())
	if hand_value(_ai) <= 7 and _rng.randf() < 0.7:
		_finish(false)
		return
	_turn = "p"
	_msg = tr("GRUP SEÇ + AT")
	_render()

func _replenish() -> void:
	if _stock.is_empty() and _discard.size() > 0:
		_stock = _discard.duplicate()
		Deck.shuffle(_stock, _rng)
		_discard = [_stock.pop_back()]

func _finish(player_called: bool) -> void:
	_over = true
	var pv := hand_value(_hand)
	var av := hand_value(_ai)
	for c in _ai:
		c.face_up = true
	if player_called:
		if pv <= av:
			_msg = tr("YANIV! SEN %d, AI %d") % [pv, av]
			celebrate("KAZANDIN!")
		else:
			_msg = tr("ASSAF! AI %d ≤ %d") % [av, pv]
	else:
		_msg = tr("AI YANIV — AI %d, SEN %d") % [av, pv]
	_render()

func _hand_x(i: int, n: int) -> float:
		# Bölen `n` idi: el `n-1` ADIM + BİR TAM KART kadar yer kaplar, yani
	# son kartın genişliği hesaba katılmıyordu ve kalabalık ellerde kartlar
	# ekranın iki yanından TAŞIYORDU (ölçüldü: 13 kartlık el -4.5..724.5,
	# tasarım eni 720). Bkz. `core/trick_game.gd::_hand_x` notu.
	var step := minf(CW + 10.0, (720.0 - 40.0 - CW) / float(maxi(n - 1, 1)))
	return (720.0 - (step * (n - 1) + CW)) * 0.5 + i * step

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
	for i in range(_hand.size() - 1, -1, -1):
		if Rect2(Vector2(_hand_x(i, _hand.size()), 780), Vector2(CW, CH)).has_point(p):
			if _sel.has(i):
				_sel.erase(i)
			else:
				_sel.append(i)
			_render()
			return

func _render() -> void:
	clear_cards()
	for i in _ai.size():
		card_node(_ai[i] if _over else PlayingCard.new(2, 0, false), Vector2(_hand_x(i, _ai.size()), 150), CW, CH)
	if not _discard.is_empty():
		for i in _discard.size():
			card_node(_discard[i], Vector2(280 + i * 30, 540), CW, CH)
	for i in _hand.size():
		var art := card_node(_hand[i], Vector2(_hand_x(i, _hand.size()), 780), CW, CH)
		if _sel.has(i):
			art.modulate = Color(1.4, 1.3, 0.7)
	if _info:
		_info.text = _msg
	if _val_label:
		_val_label.text = tr("EL DEĞERİ: %d      DESTE: %d") % [hand_value(_hand), _stock.size()]
