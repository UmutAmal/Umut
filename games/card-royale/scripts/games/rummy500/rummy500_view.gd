extends CardGameBase
## Rummy 500 (simplified) vs AI. Draw, lay down melds (sets/runs) to score their pip value,
## then discard. Empty your hand to end the round; higher melded score wins.

const CW := 84.0
const CH := 118.0

var _stock: Array = []
var _discard: Array = []
var _hand: Array = []
var _ai: Array = []
var _pscore := 0
var _ascore := 0
var _phase := "draw"      # draw | play
var _sel: Array = []
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _score: Label

func _ready() -> void:
	_chrome("RUMMY 500")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 56), 28, Color("#FFE07A"))
	_score = label(_bar, "", Vector2(0, 690), Vector2(720, 40), 26, Color("#CDE6C4"))
	button("DESTE", Vector2(60, alt_y(1104)), Vector2(150, 74), func(): draw_stock())
	button("SERİ AÇ", Vector2(230, alt_y(1104)), Vector2(150, 74), func(): meld())
	button("YENİ", Vector2(400, alt_y(1104)), Vector2(150, 74), func(): new_game())
	new_game()

func new_game() -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, _rng)
	_hand = d.slice(0, 7)
	_ai = d.slice(7, 14)
	_discard = [d[14]]
	_stock = d.slice(15, d.size())
	for c in _ai:
		c.face_up = false
	_pscore = 0
	_ascore = 0
	_phase = "draw"
	_sel = []
	_over = false
	_msg = tr("DESTE çek")
	_render()

func draw_stock() -> void:
	if _phase != "draw" or _over or _stock.is_empty():
		return
	_hand.append(_stock.pop_back())
	_phase = "play"
	_msg = tr("MELD yap veya bir kart AT")
	_juice.play("stock", 1.0, -6.0)
	_render()

func meld() -> void:
	if _phase != "play" or _over or _sel.size() < 3:
		return
	var group: Array = []
	for i in _sel:
		group.append(_hand[i])
	if not Rummy.is_meld(group):
		_msg = tr("GEÇERSİZ MELD")
		_render()
		return
	var idxs := _sel.duplicate()
	idxs.sort()
	idxs.reverse()
	for i in idxs:
		_hand.remove_at(i)
	for c in group:
		_pscore += Rummy.val(c)
	_sel = []
	_juice.play("win", 1.05, -4.0)
	if _hand.is_empty():
		_finish()
	_render()

func discard(i: int) -> void:
	if _phase != "play" or _over or i < 0 or i >= _hand.size():
		return
	var c: PlayingCard = _hand[i]
	_hand.remove_at(i)
	c.face_up = true
	_discard.append(c)
	_sel = []
	_juice.play("place", 1.0, -4.0)
	if _hand.is_empty():
		_finish()
		return
	_ai_turn()
	_phase = "draw"
	_msg = tr("DESTE çek")
	_render()

func _ai_turn() -> void:
	if _over:
		return
	if not _stock.is_empty():
		_ai.append(_stock.pop_back())
	# greedily meld a set (3+ same rank), scoring it
	var byrank := {}
	for c in _ai:
		if not byrank.has(c.rank):
			byrank[c.rank] = []
		byrank[c.rank].append(c)
	for r in byrank:
		if byrank[r].size() >= 3:
			for c in byrank[r]:
				_ai.erase(c)
				_ascore += Rummy.val(c)
	# discard the highest remaining card
	if not _ai.is_empty():
		var wi := 0
		for i in _ai.size():
			if Rummy.val(_ai[i]) > Rummy.val(_ai[wi]):
				wi = i
		var d: PlayingCard = _ai[wi]
		_ai.remove_at(wi)
		d.face_up = true
		_discard.append(d)
	if _ai.is_empty() or _stock.is_empty():
		_finish()

func _finish() -> void:
	_over = true
	if _pscore >= _ascore:
		_msg = tr("KAZANDIN  %d-%d") % [_pscore, _ascore]
		celebrate("KAZANDIN!")
	else:
		_msg = tr("AI KAZANDI  %d-%d") % [_ascore, _pscore]
	_render()

func _hand_x(i: int, n: int) -> float:
		# Bölen `n` idi: el `n-1` ADIM + BİR TAM KART kadar yer kaplar, yani
	# son kartın genişliği hesaba katılmıyordu ve kalabalık ellerde kartlar
	# ekranın iki yanından TAŞIYORDU (ölçüldü: 13 kartlık el -4.5..724.5,
	# tasarım eni 720). Bkz. `core/trick_game.gd::_hand_x` notu.
	var step := minf(CW + 8.0, (720.0 - 30.0 - CW) / float(maxi(n - 1, 1)))
	return (720.0 - (step * (n - 1) + CW)) * 0.5 + i * step

func _input(event: InputEvent) -> void:
	if _phase != "play" or _over:
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	# long-standing convention here: tap toggles selection; double-region tap discards.
	for i in range(_hand.size() - 1, -1, -1):
		if Rect2(Vector2(_hand_x(i, _hand.size()), 780), Vector2(CW, CH)).has_point(p):
			if _sel.has(i):
				discard(i)      # tap an already-selected card to discard it
			else:
				_sel.append(i)
				_render()
			return

func _render() -> void:
	clear_cards()
	for i in _ai.size():
		card_node(_ai[i] if _over else PlayingCard.new(2, 0, false), Vector2(_hand_x(i, _ai.size()), 150), CW, CH)
	if not _discard.is_empty():
		card_node(_discard.back(), Vector2((720 - CW) * 0.5, 540), CW, CH)
	for i in _hand.size():
		var art := card_node(_hand[i], Vector2(_hand_x(i, _hand.size()), 780), CW, CH)
		if _sel.has(i):
			art.modulate = Color(1.4, 1.3, 0.7)
	if _info:
		_info.text = _msg
	if _score:
		_score.text = tr("SEN: %d  AI: %d  DESTE: %d") % [_pscore, _ascore, _stock.size()]
