extends CardGameBase
## Gin Rummy vs AI. Draw from the stock or the discard, then discard. Knock when your
## deadwood (unmelded pips) is ≤ 10 — gin (0) is a bonus. Score = the deadwood difference.

const CW := 84.0
const CH := 118.0

var _stock: Array = []
var _discard: Array = []
var _hand: Array = []
var _ai: Array = []
var _phase := "draw"      # draw | discard | knockopt
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _dw: Label
var _b_stock: Button
var _b_disc: Button
var _b_knock: Button
var _b_cont: Button

func _ready() -> void:
	_chrome("GIN RUMMY")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 56), 28, Color("#FFE07A"))
	_dw = label(_bar, "", Vector2(0, 690), Vector2(720, 40), 26, Color("#CDE6C4"))
	_b_stock = button("DESTE", Vector2(24, alt_y(1104)), Vector2(160, 74), func(): draw_stock())
	_b_disc = button("ATIK", Vector2(196, alt_y(1104)), Vector2(160, 74), func(): draw_discard())
	_b_knock = button("KAPA", Vector2(368, alt_y(1104)), Vector2(160, 74), func(): knock())
	_b_cont = button("DEVAM", Vector2(540, alt_y(1104)), Vector2(156, 74), func(): _pass())
	new_game()

func new_game() -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, _rng)
	_hand = d.slice(0, 10)
	_ai = d.slice(10, 20)
	_discard = [d[20]]
	_stock = d.slice(21, d.size())
	for c in _ai:
		c.face_up = false
	_phase = "draw"
	_over = false
	_msg = tr("DESTE ya da ATIK çek")
	_render()

func draw_stock() -> void:
	if _phase != "draw" or _over or _stock.is_empty():
		return
	_hand.append(_stock.pop_back())
	_phase = "discard"
	_msg = tr("BİR KART AT")
	_juice.play("stock", 1.0, -6.0)
	_render()

func draw_discard() -> void:
	if _phase != "draw" or _over or _discard.is_empty():
		return
	_hand.append(_discard.pop_back())
	_phase = "discard"
	_msg = tr("BİR KART AT")
	_render()

func discard(i: int) -> void:
	if _phase != "discard" or _over or i < 0 or i >= _hand.size():
		return
	var c: PlayingCard = _hand[i]
	_hand.remove_at(i)
	c.face_up = true
	_discard.append(c)
	_juice.play("place", 1.0, -4.0)
	if Rummy.deadwood(_hand) <= 10:
		_phase = "knockopt"
		_msg = tr("KNOCK yapabilirsin")
	else:
		_ai_turn()
	_render()

func knock() -> void:
	if _over or _hand.size() != 10 or Rummy.deadwood(_hand) > 10:
		return
	_finish(true)

func _pass() -> void:
	if _phase != "knockopt":
		return
	_ai_turn()
	_render()

func _ai_turn() -> void:
	if _over:
		return
	# draw: take the discard if it lowers deadwood, else the stock
	var take_disc := false
	if not _discard.is_empty():
		var test := _ai.duplicate()
		test.append(_discard.back())
		var best := Rummy.deadwood(test)
		var worst_i := _worst(test)
		test.remove_at(worst_i)
		if Rummy.deadwood(test) < Rummy.deadwood(_ai):
			take_disc = true
	if take_disc:
		_ai.append(_discard.pop_back())
	elif not _stock.is_empty():
		_ai.append(_stock.pop_back())
	# discard the highest-deadwood card
	if _ai.size() > 10:
		var wi := _worst(_ai)
		var d: PlayingCard = _ai[wi]
		_ai.remove_at(wi)
		d.face_up = true
		_discard.append(d)
	_phase = "draw"
	_msg = tr("DESTE ya da ATIK çek")
	if Rummy.deadwood(_ai) <= 10 and _rng.randf() < 0.6:
		_finish(false)
	elif _stock.size() < 3:
		_finish(_deadwood_hand() <= Rummy.deadwood(_ai))

func _worst(hand: Array) -> int:
	# the card whose removal leaves the least deadwood
	var best_i := 0
	var best_dw := 999
	for i in hand.size():
		var t := hand.duplicate()
		t.remove_at(i)
		var dw := Rummy.deadwood(t)
		if dw < best_dw:
			best_dw = dw
			best_i = i
	return best_i

func _deadwood_hand() -> int:
	return Rummy.deadwood(_hand)

func _finish(player_knocked: bool) -> void:
	_over = true
	var pd := Rummy.deadwood(_hand)
	var ad := Rummy.deadwood(_ai)
	var diff := ad - pd
	if player_knocked:
		if diff > 0:
			_msg = tr("KNOCK! +%d (sen %d, AI %d)") % [diff, pd, ad]
			celebrate("KAZANDIN!")
		else:
			_msg = tr("AL-DÖN! AI +%d") % (-diff + 10)
	else:
		if diff >= 0:
			_msg = tr("AI KNOCK — SEN %d, AI %d") % [pd, ad]
		else:
			_msg = tr("AI KNOCK kazandı")
	for c in _ai:
		c.face_up = true
	_render()

func _hand_x(i: int, n: int) -> float:
		# Bölen `n` idi: el `n-1` ADIM + BİR TAM KART kadar yer kaplar, yani
	# son kartın genişliği hesaba katılmıyordu ve kalabalık ellerde kartlar
	# ekranın iki yanından TAŞIYORDU (ölçüldü: 13 kartlık el -4.5..724.5,
	# tasarım eni 720). Bkz. `core/trick_game.gd::_hand_x` notu.
	var step := minf(CW + 6.0, (720.0 - 24.0 - CW) / float(maxi(n - 1, 1)))
	return (720.0 - (step * (n - 1) + CW)) * 0.5 + i * step

func _input(event: InputEvent) -> void:
	if _phase != "discard" or _over:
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
			discard(i)
			return

func _render() -> void:
	clear_cards()
	for i in _ai.size():
		card_node(_ai[i] if _over else PlayingCard.new(2, 0, false), Vector2(_hand_x(i, _ai.size()), 150), CW, CH)
	if not _stock.is_empty():
		card_node(PlayingCard.new(2, 0, false), Vector2(250, 540), CW, CH)
	if not _discard.is_empty():
		card_node(_discard.back(), Vector2(390, 540), CW, CH)
	for i in _hand.size():
		card_node(_hand[i], Vector2(_hand_x(i, _hand.size()), 780), CW, CH)
	if _info:
		_info.text = _msg
	if _dw:
		_dw.text = tr("DEADWOOD: %d      DESTE: %d") % [Rummy.deadwood(_hand), _stock.size()]
	if _b_stock:
		_b_stock.disabled = _phase != "draw" or _over
		_b_disc.disabled = _phase != "draw" or _over or _discard.is_empty()
		_b_knock.disabled = _over or _hand.size() != 10 or Rummy.deadwood(_hand) > 10
		_b_cont.disabled = _phase != "knockopt"
