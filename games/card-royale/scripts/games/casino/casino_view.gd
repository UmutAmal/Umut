extends CardGameBase
## Casino (simplified fishing) vs AI. Play a hand card to CAPTURE all table cards of the same
## rank (they go to your pile with it); no match trails your card onto the table. Deal continues
## until the deck is out. Score: most cards +2, each Ace +1, 2♠ +1, 10♦ +2. Higher total wins.

const CW := 88.0
const CH := 123.0

var _stock: Array = []
var _table: Array = []
var _hand: Array = []
var _ai: Array = []
var _pcap: Array = []
var _acap: Array = []
var _last := "p"
var _turn := "p"
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _score: Label

func _ready() -> void:
	_chrome("CASINO")
	_rng = Deck.make_rng(0)
	# ── DURUM YAZISI MASA KARTLARININ ÜSTÜNE BİNİYORDU ─────────────────────
	# Yazı y=470'te, masa kartları da y=470'te açılıyor (aşağıda
	# `card_node(..., Vector2(_hand_x(i, ...), 470), CW, CH)`). İkisi TAM aynı
	# satırdaydı: "BİR KART OYNA" kartların üst kenarını kesip okunmaz hâle
	# geliyordu (2026-08-31, 2. gözle tur — Türkçe metin daha uzun olduğu için
	# çarpışma İngilizcede gözden kaçmıştı). Rakip eli 150'de başlıyor ve
	# CH kadar sürüyor; 366 ikisinin arasındaki boşlukta.
	_info = label(_bar, "", Vector2(0, 366), Vector2(720, 56), 28, Color("#FFE07A"))
	_score = label(_bar, "", Vector2(0, alt_y(1030)), Vector2(720, 40), 26, Color("#CDE6C4"))
	button("YENİ", Vector2(260, alt_y(1104)), Vector2(200, 74), func(): new_game())
	new_game()

func new_game() -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, _rng)
	_table = d.slice(0, 4)
	_hand = d.slice(4, 8)
	_ai = d.slice(8, 12)
	_stock = d.slice(12, d.size())
	for c in _ai:
		c.face_up = false
	_pcap = []
	_acap = []
	_last = "p"
	_turn = "p"
	_over = false
	_msg = tr("BİR KART OYNA")
	_render()

func _capture_with(card: PlayingCard, mine: bool) -> void:
	var taken: Array = []
	for c in _table:
		if c.rank == card.rank:
			taken.append(c)
	if taken.is_empty():
		card.face_up = true
		_table.append(card)         # trail
	else:
		for c in taken:
			_table.erase(c)
		if mine:
			_pcap.append_array(taken)
			_pcap.append(card)
		else:
			_acap.append_array(taken)
			_acap.append(card)
		_last = "p" if mine else "ai"
		_juice.play("win", 1.05, -4.0)

func play(i: int) -> bool:
	if _turn != "p" or _over or i < 0 or i >= _hand.size():
		return false
	var c: PlayingCard = _hand[i]
	_hand.remove_at(i)
	_capture_with(c, true)
	_after_play()
	if not _over:
		_turn = "ai"
		_render()
		_ai_turn()
	return true

func _ai_turn() -> void:
	if _over or _ai.is_empty():
		if not _over:
			_turn = "p"
		return
	# capture if possible (take the card that grabs the most), else trail the lowest
	var best_i := -1
	var best_take := 0
	for i in _ai.size():
		var t := 0
		for c in _table:
			if c.rank == _ai[i].rank:
				t += 1
		if t > best_take:
			best_take = t
			best_i = i
	if best_i == -1:
		best_i = 0
		for i in _ai.size():
			if _ai[i].rank < _ai[best_i].rank:
				best_i = i
	var c: PlayingCard = _ai[best_i]
	_ai.remove_at(best_i)
	_capture_with(c, false)
	_after_play()
	if not _over:
		_turn = "p"
		_msg = tr("BİR KART OYNA")
		_render()

func _after_play() -> void:
	if _hand.is_empty() and _ai.is_empty():
		if not _stock.is_empty():
			for _k in 4:
				if not _stock.is_empty():
					_hand.append(_stock.pop_back())
				if not _stock.is_empty():
					var a: PlayingCard = _stock.pop_back()
					a.face_up = false
					_ai.append(a)
		else:
			_finish()

func _finish() -> void:
	_over = true
	if _last == "p":
		_pcap += _table
	else:
		_acap += _table
	_table = []
	var ps := _pts(_pcap)
	var as_ := _pts(_acap)
	if _pcap.size() > _acap.size():
		ps += 2
	elif _acap.size() > _pcap.size():
		as_ += 2
	if ps >= as_:
		_msg = tr("KAZANDIN  %d-%d") % [ps, as_]
		celebrate("KAZANDIN!")
	else:
		_msg = tr("AI KAZANDI  %d-%d") % [as_, ps]
	_render()

func _pts(cap: Array) -> int:
	var p := 0
	for c in cap:
		if c.rank == 1:
			p += 1
		elif c.rank == 2 and c.suit == PlayingCard.Suit.SPADES:
			p += 1
		elif c.rank == 10 and c.suit == PlayingCard.Suit.DIAMONDS:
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
		if Rect2(Vector2(_hand_x(i, _hand.size()), 780), Vector2(CW, CH)).has_point(p):
			play(i)
			return

func _render() -> void:
	clear_cards()
	for i in _ai.size():
		card_node(_ai[i] if _over else PlayingCard.new(2, 0, false), Vector2(_hand_x(i, _ai.size()), 150), CW, CH)
	for i in _table.size():
		card_node(_table[i], Vector2(_hand_x(i, maxi(_table.size(), 1)), 470), CW, CH)
	for i in _hand.size():
		card_node(_hand[i], Vector2(_hand_x(i, _hand.size()), 780), CW, CH)
	if _info:
		_info.text = _msg
	if _score:
		_score.text = tr("SEN: %d kart  AI: %d kart  DESTE: %d") % [_pcap.size(), _acap.size(), _stock.size()]
