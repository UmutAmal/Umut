extends CardGameBase
## War — the deck splits 26/26. Each round both flip their top card; higher rank takes both.
## A tie means WAR: three cards down, one up, winner takes the lot. Hold all 52 to win.

const CW := 132.0
const CH := 184.0

var _p1: Array = []      # your pile (index 0 = bottom, back = top)
var _p2: Array = []      # dealer's pile
var _table: Array = []   # cards in play this round
var _pending = null      # bu turun kartları GÖRÜLDÜKTEN sonra bir sonraki turda toplanır (kazanan yığın)
var _msg := ""
var _over := false
var _rng: RandomNumberGenerator
var _info: Label
var _counts: Label

func _ready() -> void:
	_chrome(tr("SAVAŞ"))
	_rng = Deck.make_rng(0)
	label(_bar, "KRUPİYE", Vector2(30, 120), Vector2(200, 30), 22, Color("#FF9E80"))
	label(_bar, "SEN", Vector2(30, 730), Vector2(200, 30), 22, Color("#A5D6A7"))
	_info = label(_bar, "", Vector2(0, 500), Vector2(720, 90), 32, Color("#FFE07A"))
	_counts = label(_bar, "", Vector2(0, alt_y(1040)), Vector2(720, 40), 28, Color("#CDE6C4"))
	button("OYNA", Vector2(150, alt_y(1108)), Vector2(220, 74), func(): play_round())
	button("YENİ", Vector2(390, alt_y(1108)), Vector2(180, 74), func(): new_game())
	new_game()

func new_game() -> void:
	var d := Deck.standard(false)
	Deck.shuffle(d, _rng)
	_p1 = d.slice(0, 26)
	_p2 = d.slice(26, 52)
	_table = []
	_over = false
	_msg = tr("OYNA'ya bas")
	_render()

## One round. Returns "p1" / "p2" / "war" / "over".
## Çevrilen kartlar bu turda GÖRÜNÜR kalır; kazanana bir SONRAKİ tur başında toplanır —
## böylece oyuncu hangi kartların karşılaştığını ve kimin kazandığını görebilir.
func play_round() -> String:
	if _over:
		return "over"
	# önceki turun görülen kartlarını topla
	if _pending != null:
		_win_pile(_pending)
		_pending = null
	if _p1.is_empty() or _p2.is_empty():
		_finish()
		return "over"
	return _flip()

func _flip() -> String:
	var a: PlayingCard = _p1.pop_back()
	var b: PlayingCard = _p2.pop_back()
	a.face_up = true
	b.face_up = true
	_table.append(a)
	_table.append(b)
	_juice.play("stock", 1.0, -6.0)
	var ra := 14 if a.rank == 1 else a.rank    # ace high
	var rb := 14 if b.rank == 1 else b.rank
	if ra > rb:
		_pending = _p1
		_msg = tr("KAZANDIN")
		_render()
		return "p1"
	elif rb > ra:
		_pending = _p2
		_msg = tr("KRUPİYE")
		_render()
		return "p2"
	# BERABERE → SAVAŞ: 3 kapalı + 1 açık her taraftan
	_msg = tr("SAVAŞ!")
	for _k in 3:
		if not _p1.is_empty():
			_table.append(_p1.pop_back())
		if not _p2.is_empty():
			_table.append(_p2.pop_back())
	if _p1.is_empty() or _p2.is_empty():
		_finish()
		return "over"
	return _flip()   # savaşın belirleyici açık çiftini çevir

func _win_pile(winner: Array) -> void:
	for c in _table:
		c.face_up = false
		winner.push_front(c)
	_table = []

func _finish() -> void:
	_over = true
	if _p2.is_empty() and not _p1.is_empty():
		_msg = tr("OYUNU KAZANDIN!")
		celebrate("KAZANDIN!")
	elif _p1.is_empty():
		_msg = tr("KRUPİYE KAZANDI")
	_render()

func _render() -> void:
	clear_cards()
	# deste yığınları (sol) — arka kartlar; boşsa çizilmez
	if _p2.size() > 0:
		_pile_backs(Vector2(46, 156))
	if _p1.size() > 0:
		_pile_backs(Vector2(46, 766))
	# savaş kartları (orta) — krupiye üst, sen alt
	if _table.size() >= 2:
		card_node(_table[_table.size() - 1], Vector2(294, 176), CW, CH)   # krupiye flip
		card_node(_table[_table.size() - 2], Vector2(294, 636), CW, CH)   # senin flip
		if _table.size() > 2:                                             # SAVAŞ: aradaki kapalılar
			_pile_backs(Vector2(486, 406), mini(3, (_table.size() - 2) / 2))
	if _info:
		_info.text = _msg
	if _counts:
		_counts.text = tr("SEN: %d      KRUPİYE: %d") % [_p1.size(), _p2.size()]

## Bir deste yığınını temsil eden üst üste binmiş arka kartlar.
func _pile_backs(pos: Vector2, n := 4) -> void:
	var bw := CW * 0.84
	var bh := CH * 0.84
	for i in n:
		card_node(PlayingCard.new(1, 0, false), pos + Vector2(i * 2.5, -i * 2.5), bw, bh)
