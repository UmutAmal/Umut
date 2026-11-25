extends CardGameBase
## Pişti (Turkish) vs AI. Play a card to the middle; if it matches the top card's rank (or is
## a Jack) you capture the whole pile — a "pişti" if the pile was a single card. Most points
## when the deck runs out wins. Points: each J/A = 1, 10♦ = 3, 2♣ = 2, pişti = 10.

const CW := 100.0
const CH := 140.0

var _deck: Array = []
var _hand: Array = []     # you
var _ai: Array = []
var _pile: Array = []     # middle
var _pcap: Array = []     # your captured cards
var _acap: Array = []
var _ppisti := 0
var _apisti := 0
var _last := "p"          # who captured last (gets leftover pile)
var _turn := "p"
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _score: Label

func _ready() -> void:
	_chrome(tr("PİŞTİ"))
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 60), 30, Color("#FFE07A"))
	_score = label(_bar, "", Vector2(0, alt_y(1032)), Vector2(720, 40), 26, Color("#CDE6C4"))
	button("YENİ", Vector2(260, alt_y(1104)), Vector2(200, 74), func(): new_game())
	new_game()

func new_game() -> void:
	_deck = Deck.standard(true)
	Deck.shuffle(_deck, _rng)
	_pile = []
	for _i in 4:
		_pile.append(_deck.pop_back())
	_hand = []
	_ai = []
	_pcap = []
	_acap = []
	_ppisti = 0
	_apisti = 0
	_last = "p"
	_over = false
	_deal_hands()
	_turn = "p"
	_msg = tr("SEN OYNA")
	_render()

func _deal_hands() -> void:
	for _i in 4:
		if not _deck.is_empty():
			_hand.append(_deck.pop_back())
		if not _deck.is_empty():
			_ai.append(_deck.pop_back())

func _captures(card: PlayingCard) -> bool:
	if card.rank == 11:            # Jack captures anything
		return true
	if _pile.is_empty():
		return false
	return card.rank == _pile.back().rank

func play(index: int) -> bool:
	if _turn != "p" or _over or index < 0 or index >= _hand.size():
		return false
	_resolve(_hand[index], true)
	_hand.remove_at(index)
	_juice.play("place", 1.0, -4.0)
	_after_play()
	if not _over:
		_turn = "ai"
		_render()
		_ai_turn()
	return true

func _ai_turn() -> void:
	if _turn != "ai" or _over:
		return
	if _ai.is_empty():
		_turn = "p"
		return
	# AI: capture if possible (prefer non-Jack), else dump the lowest card
	var idx := -1
	for i in _ai.size():
		if _ai[i].rank != 11 and _captures(_ai[i]):
			idx = i
			break
	if idx == -1:
		for i in _ai.size():
			if _captures(_ai[i]):
				idx = i
				break
	if idx == -1:
		idx = 0
		for i in _ai.size():
			if _ai[i].rank < _ai[idx].rank:
				idx = i
	_resolve(_ai[idx], false)
	_ai.remove_at(idx)
	_after_play()
	if not _over:
		_turn = "p"
		_msg = tr("SEN OYNA")
		_render()

func _resolve(card: PlayingCard, by_player: bool) -> void:
	# YAKALAMA HAVUZA EKLEMEDEN ÖNCE, BİR KEZ hesaplanır.
	# HATA: eskiden `_captures(card)` bir de append'ten SONRA çağrılıyordu; o anda
	# `_pile.back()` kartın KENDİSİ olduğu için `card.rank == _pile.back().rank` HER ZAMAN
	# doğru çıkıyor ve OYNANAN HER KART havuzu yakalıyordu — Pişti'nin tüm kuralı çöküyordu.
	var cap: bool = _captures(card)
	# Pişti: masada tek kart varken yakalamak. Vale her şeyi yakaladığı için vale-pişti de sayılır
	# (Türk kuralı); eski koşul rütbe eşitliği şart koştuğundan vale-piştiyi kaçırıyordu.
	var pisti: bool = cap and _pile.size() == 1
	_pile.append(card)
	if cap:
		if by_player:
			_pcap += _pile
			if pisti:
				_ppisti += 1
			_last = "p"
		else:
			_acap += _pile
			if pisti:
				_apisti += 1
			_last = "ai"
		_pile = []
		_juice.play("win", 1.1, -4.0)

func _after_play() -> void:
	if _hand.is_empty() and _ai.is_empty():
		if not _deck.is_empty():
			_deal_hands()
		else:
			_finish()

func _finish() -> void:
	# leftover middle pile goes to the last capturer
	if _last == "p":
		_pcap += _pile
	else:
		_acap += _pile
	_pile = []
	_over = true
	var ps := _points(_pcap) + _ppisti * 10
	var as_ := _points(_acap) + _apisti * 10
	# most cards gets +3
	if _pcap.size() > _acap.size():
		ps += 3
	elif _acap.size() > _pcap.size():
		as_ += 3
	if ps >= as_:
		_msg = tr("KAZANDIN  %d-%d") % [ps, as_]
		celebrate("KAZANDIN!")
	else:
		_msg = tr("AI KAZANDI  %d-%d") % [as_, ps]
	_render()

func _points(cap: Array) -> int:
	var p := 0
	for c in cap:
		if c.rank == 11 or c.rank == 1:
			p += 1
		elif c.rank == 10 and c.suit == PlayingCard.Suit.DIAMONDS:
			p += 3
		elif c.rank == 2 and c.suit == PlayingCard.Suit.CLUBS:
			p += 2
	return p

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
		if Rect2(Vector2(_hand_x(i, _hand.size()), 760), Vector2(CW, CH)).has_point(p):
			play(i)
			return

func _render() -> void:
	clear_cards()
	for i in _ai.size():
		card_node(PlayingCard.new(2, 0, false), Vector2(_hand_x(i, _ai.size()), 150), CW, CH)
	if not _pile.is_empty():
		card_node(_pile.back(), Vector2((720 - CW) * 0.5, 520), CW, CH)
	for i in _hand.size():
		card_node(_hand[i], Vector2(_hand_x(i, _hand.size()), 760), CW, CH)
	if _info:
		_info.text = _msg
	if _score:
		_score.text = tr("SEN: %d kart      AI: %d kart      DESTE: %d") % [_pcap.size(), _acap.size(), _deck.size()]
