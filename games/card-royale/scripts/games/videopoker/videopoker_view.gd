extends CardGameBase
## Video Poker (Jacks or Better). Deal 5, tap cards to HOLD, draw once, get paid on the
## Jacks-or-Better table. A persisted bankroll with a fixed 5 bet.

const CW := 122.0
const CH := 171.0
const BET := 5

var _shoe: Array = []
var _hand: Array = []
var _held: Array = []
var _state := "deal"     # deal | draw
var _bank := 200
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _bank_label: Label
var _act_btn: Button

func _ready() -> void:
	_chrome("VIDEO POKER")
	_rng = Deck.make_rng(0)
	_bank = int(Save.get_value("vpoker_bank", 200))
	if _bank < BET:
		_bank = 200
	_info = label(_bar, "TUT + ÇEK", Vector2(0, 700), Vector2(720, 60), 34, Color("#FFE07A"))
	_bank_label = label(_bar, "", Vector2(0, alt_y(1030)), Vector2(720, 40), 28, Color("#CDE6C4"))
	_act_btn = button(tr("DAĞIT"), Vector2(210, alt_y(1108)), Vector2(300, 74), func(): _action())
	deal()

func _draw_card() -> PlayingCard:
	if _shoe.size() < 10:
		_shoe = Deck.standard(true)
		Deck.shuffle(_shoe, _rng)
	var c: PlayingCard = _shoe.pop_back()
	c.face_up = true
	return c

func deal() -> void:
	if _bank < BET:
		_bank = 200
	_bank -= BET
	_hand = []
	_held = [false, false, false, false, false]
	for _i in 5:
		_hand.append(_draw_card())
	_state = "draw"
	_msg = tr("TUT + ÇEK")
	_juice.play("deal", 1.0, -8.0)
	_render()

func draw() -> void:
	for i in 5:
		if not _held[i]:
			_hand[i] = _draw_card()
	var res := Poker.evaluate(_hand)
	var win: int = int(res["pay"]) * BET
	_bank += win
	# ÇEVRİLECEK ŞEY BİÇİM KALIBI DEĞİL, EL ADI. `tr("%s%s")` anlamsız bir
	# anahtar arıyordu (sözlükte yok, ham dönüyordu) ve asıl çevrilmesi
	# gereken `res["name"]` hiç çevrilmiyordu.
	_msg = "%s%s" % [tr(String(res["name"])), ("   +%d" % win) if win > 0 else ""]
	_state = "deal"
	Save.set_value("vpoker_bank", _bank)
	if win > 0:
		_juice.play("win", 1.0)
	_render()

func toggle_hold(i: int) -> void:
	if _state != "draw" or i < 0 or i >= 5:
		return
	_held[i] = not _held[i]
	_juice.play("flip", 1.0, -8.0)
	_render()

func _action() -> void:
	if _state == "draw":
		draw()
	else:
		deal()

func _slot_x(i: int) -> float:
	return (720.0 - (5.0 * CW + 4.0 * 12.0)) * 0.5 + i * (CW + 12.0)

func _input(event: InputEvent) -> void:
	if _state != "draw":
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for i in 5:
		if Rect2(Vector2(_slot_x(i), 360), Vector2(CW, CH)).has_point(p):
			toggle_hold(i)
			return

func _render() -> void:
	clear_cards()
	for c in _bar.get_children():
		if c is Label and String(c.name).begins_with("hold"):
			c.queue_free()
	for i in _hand.size():
		card_node(_hand[i], Vector2(_slot_x(i), 360), CW, CH)
		if _held[i]:
			var tag := label(_bar, "TUT", Vector2(_slot_x(i), 330), Vector2(CW, 28), 22, Color("#FFD98A"))
			tag.name = "hold%d" % i
	if _info:
		_info.text = _msg
	if _bank_label:
		_bank_label.text = tr("BANKA: %d      BAHİS: %d") % [_bank, BET]
	if _act_btn:
		_act_btn.text = tr("ÇEK") if _state == "draw" else tr("DAĞIT")
