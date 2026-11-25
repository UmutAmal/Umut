extends CardGameBase
## Texas Hold'em — tek AI'ya karşı bire bir. 2 kapalı kart + 5 ortak kart
## (flop/turn/river). CALL ile sokaklar açılır, FOLD pası verir; river'da 7'den en
## iyi 5 kart karşılaştırılır (Poker.evaluate). Sabit ante, kalıcı kasa.

const CW := 96.0
const CH := 134.0
const ANTE := 50

var _stock: Array = []
var _you: Array = []
var _ai: Array = []
var _board: Array = []
var _stage := "pre"       # pre | flop | turn | river | show
var _over := false
var _bank := 1000
var _pot := 0
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _bank_lbl: Label

func _ready() -> void:
	_chrome("TEXAS HOLD'EM")
	_rng = Deck.make_rng(0)
	_bank = int(Save.get_value("holdem_bank", 1000))
	if _bank < ANTE:
		_bank = 1000
	label(_bar, "RAKİP", Vector2(0, 96), Vector2(720, 30), 22, Color("#FF9E80"))
	label(_bar, "SEN", Vector2(0, 800), Vector2(720, 30), 22, Color("#A5D6A7"))
	_info = label(_bar, "", Vector2(0, 458), Vector2(720, 60), 30, Color("#FFE07A"))
	_bank_lbl = label(_bar, "", Vector2(0, alt_y(1030)), Vector2(720, 40), 26, Color("#CDE6C4"))
	button("CALL", Vector2(120, alt_y(1104)), Vector2(180, 74), func(): advance())
	button("FOLD", Vector2(320, alt_y(1104)), Vector2(150, 74), func(): fold())
	button("YENİ", Vector2(490, alt_y(1104)), Vector2(130, 74), func(): new_game())
	new_game()

func new_game() -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, _rng)
	_stock = d
	_you = [_stock.pop_back(), _stock.pop_back()]
	_ai = [_stock.pop_back(), _stock.pop_back()]
	for c in _ai:
		c.face_up = false
	_board = []
	_stage = "pre"
	_over = false
	_bank -= ANTE
	_pot = ANTE * 2   # AI da eşit ante koyar
	_msg = tr("Kartların — CALL ile flop")
	_juice.play("deal", 1.0, -4.0)
	_render()

## CALL: bir sonraki sokağı aç; river'dan sonra showdown.
func advance() -> void:
	if _over:
		return
	match _stage:
		"pre":
			_stage = "flop"
			for i in 3:
				_board.append(_stock.pop_back())
			_msg = tr("FLOP")
		"flop":
			_stage = "turn"
			_board.append(_stock.pop_back())
			_msg = tr("TURN")
		"turn":
			_stage = "river"
			_board.append(_stock.pop_back())
			_msg = tr("RIVER")
		"river":
			_showdown()
			return
	_juice.play("place", 1.0, -5.0)
	_render()

func fold() -> void:
	if _over:
		return
	_over = true
	_stage = "show"
	_msg = tr("PAS — pot rakibe (%d)") % _pot
	_settle(false)

func _showdown() -> void:
	_over = true
	_stage = "show"
	for c in _ai:
		c.face_up = true
	var yk := _best7(_you + _board)
	var ak := _best7(_ai + _board)
	var cmp := _cmp_key(yk["key"], ak["key"])
	if cmp > 0:
		_msg = tr("%s KAZANDI! +%d") % [yk["name"], _pot]
		_settle(true)
	elif cmp < 0:
		_msg = tr("Rakip: %s — kaybettin") % ak["name"]
		_settle(false)
	else:
		_msg = tr("BERABERE — pot bölüşüldü")
		_bank += _pot / 2
		_finish()

func _settle(won: bool) -> void:
	if won:
		_bank += _pot
		celebrate("KAZANDIN!")
	else:
		banner("KAYBETTİN", Color("#F2A6A6"))
		reklam_kayip()   # sıklık sınırı AdBus içinde
	_finish()

func _finish() -> void:
	Save.set_value("holdem_bank", _bank)
	if _bank < ANTE:
		_bank = 1000   # yeniden başla (iflas koruması)
		Save.set_value("holdem_bank", _bank)
	_render()

# ---- 7'den en iyi 5 ----

## 21 kombinasyondan en güçlü 5'liyi seç. key: [kategori_pay, kicker...].
func _best7(seven: Array) -> Dictionary:
	var best: Dictionary = {}
	for combo in _combos5(seven):
		var k := _hand_key(combo)
		if best.is_empty() or _cmp_key(k["key"], best["key"]) > 0:
			best = k
	return best

func _hand_key(five: Array) -> Dictionary:
	var ev: Dictionary = Poker.evaluate(five)
	# rank gruplarını (adet desc, değer desc) sırala → kicker dizisi
	var counts := {}
	for c in five:
		var v: int = 14 if c.rank == 1 else c.rank
		counts[v] = int(counts.get(v, 0)) + 1
	var groups: Array = counts.keys()
	groups.sort_custom(func(a, b):
		if int(counts[a]) != int(counts[b]):
			return int(counts[a]) > int(counts[b])
		return int(a) > int(b))
	var key: Array = [int(ev["pay"])]
	for g in groups:
		key.append(int(g))
	return {"key": key, "name": String(ev["name"])}

func _cmp_key(a: Array, b: Array) -> int:
	for i in mini(a.size(), b.size()):
		if int(a[i]) != int(b[i]):
			return 1 if int(a[i]) > int(b[i]) else -1
	return 0

## 5-kart kombinasyonları (n küçük: 5/6/7).
func _combos5(cards: Array) -> Array:
	var out: Array = []
	var n := cards.size()
	for a in n:
		for b in range(a + 1, n):
			for c in range(b + 1, n):
				for dd in range(c + 1, n):
					for e in range(dd + 1, n):
						out.append([cards[a], cards[b], cards[c], cards[dd], cards[e]])
	return out

func _render() -> void:
	clear_cards()
	# AI kartları (üst)
	for i in _ai.size():
		card_node(_ai[i], Vector2(250 + i * 110, 150), CW, CH)
	# ortak kart yuvaları (5 boş çerçeve) — kartlar geldikçe üstünü kaplar
	for i in 5:
		_board_slot(Vector2(70 + i * 118, 540))
	# ortak kartlar (orta)
	for i in _board.size():
		card_node(_board[i], Vector2(70 + i * 118, 540), CW, CH)
	# senin kartların (alt)
	for i in _you.size():
		card_node(_you[i], Vector2(300 + i * 110, 850), CW, CH)
	if _info:
		_info.text = _msg
	if _bank_lbl:
		_bank_lbl.text = tr("KASA: %d  ·  POT: %d") % [_bank, _pot]

## Boş ortak-kart yuvası (ince çerçeve).
func _board_slot(pos: Vector2) -> void:
	var p := Panel.new()
	p.position = pos
	p.size = Vector2(CW, CH)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := StyleBoxFlat.new()
	s.bg_color = Color(1, 1, 1, 0.03)
	s.set_corner_radius_all(int(CW * 0.11))
	s.border_color = Color(1, 1, 1, 0.13)
	s.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", s)
	_card_layer.add_child(p)
