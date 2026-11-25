extends CardGameBase
## On Aşama — tek AI'ya karşı. 10 faz sırayla; her faz belirli meld gerektirir.
## Çift deste (104), 10'ar kart. Sırayla ÇEK (stok/atık) → AT. Elin fazı tamamlıyorsa
## YERLEŞTİR ile bir üst faza geç. Önce 10. fazı tamamlayan kazanır.
## Fazlar (klasik): 1) 2×üçlü set  2) set3+dizi4  3) set4+dizi4  4) dizi7  5) dizi8
##   6) dizi9  7) 2×dörtlü set  8) 7 aynı renk  9) set5+set2  10) set5+set3

const CW := 78.0
const CH := 109.0
const PHASES := [
	{"sets": [3, 3]}, {"sets": [3], "run": 4}, {"sets": [4], "run": 4},
	{"run": 7}, {"run": 8}, {"run": 9}, {"sets": [4, 4]},
	{"color": 7}, {"sets": [5, 2]}, {"sets": [5, 3]},
]
const PHASE_TXT := [
	"2 ÜÇLÜ SET", "SET3 + DİZİ4", "SET4 + DİZİ4", "DİZİ 7", "DİZİ 8",
	"DİZİ 9", "2 DÖRTLÜ SET", "7 AYNI RENK", "SET5 + SET2", "SET5 + SET3",
]

var _stock: Array = []
var _discard: Array = []
var _hand: Array = []
var _ai: Array = []
var _you_phase := 0
var _ai_phase := 0
var _turn := "p"          # p | ai
var _drew := false
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _phase_lbl: Label
var _sel := -1            # atmak için seçili el kartı

func _ready() -> void:
	_chrome("ON AŞAMA")
	_rng = Deck.make_rng(0)
	# ── DURUM YAZISI KARTLARIN ÜSTÜNE BİNİYORDU ────────────────────────────
	# y=452 idi; stok ve atık kartları y=440'ta ve 109 px yüksekliğinde, yani
	# 440–549 bandını kaplıyor. Yazı tam ortalarından geçiyordu: "Senin sıran —
	# ÇEK" cümlesinin son kelimesi 10♦ kartının üstünde okunmaz hâldeydi
	# (2026-08-31, 1. gözle tur). Rakip eli 150–258'de bitiyor; 348 ikisinin
	# arasındaki boşlukta ve iki taraftan da uzak.
	_info = label(_bar, "", Vector2(0, 348), Vector2(720, 56), 28, Color("#FFE07A"))
	_phase_lbl = label(_bar, "", Vector2(0, alt_y(1028)), Vector2(720, 40), 24, Color("#CDE6C4"))
	button("STOK ÇEK", Vector2(60, alt_y(1100)), Vector2(200, 70), func(): draw_stock())
	button("YERLEŞTİR", Vector2(270, alt_y(1100)), Vector2(200, 70), func(): lay_down())
	button("YENİ", Vector2(480, alt_y(1100)), Vector2(170, 70), func(): new_game())
	new_game()

func new_game() -> void:
	_you_phase = 0
	_ai_phase = 0
	_start_hand()

func _start_hand() -> void:
	var d := Deck.double(true)
	Deck.shuffle(d, _rng)
	_hand = d.slice(0, 10)
	_ai = d.slice(10, 20)
	for c in _ai:
		c.face_up = false
	_discard = [d[20]]
	_stock = d.slice(21, d.size())
	_turn = "p"
	_drew = false
	_over = false
	_sel = -1
	_msg = tr("Senin sıran — ÇEK")
	_sort_hand()
	_juice.play("deal", 1.0, -4.0)
	_render()

func _sort_hand() -> void:
	_hand.sort_custom(func(a, b):
		if a.suit != b.suit:
			return a.suit < b.suit
		return a.rank < b.rank)

# ---- oyuncu turu ----

func draw_stock() -> void:
	if _over or _turn != "p" or _drew:
		return
	if _stock.is_empty():
		_recycle()
	_hand.append(_stock.pop_back())
	_drew = true
	_sort_hand()
	_msg = tr("Bir kart AT (kart seç → STOK ÇEK yerine tekrar dokun)")
	_juice.play("deal", 1.05, -6.0)
	_render()

func _recycle() -> void:
	var top: PlayingCard = _discard.pop_back()
	_stock = _discard
	Deck.shuffle(_stock, _rng)
	_discard = [top]

## Faz tamamlandıysa ilerlet (yerleştir); değilse uyar.
func lay_down() -> void:
	if _over or _turn != "p" or not _drew:
		return
	if _phase_met(_hand, _you_phase):
		_you_phase += 1
		_juice.play("win", 1.0, -3.0)
		if _you_phase >= 10:
			_over = true
			celebrate("KAZANDIN! Faz 10 tamam")
			_render()
			return
		banner("FAZ TAMAM! → %d" % (_you_phase + 1))
		# yerleştirdikten sonra elden en yüksek kartı at
		_discard_index(_highest_index())
	else:
		_msg = tr("Faz henüz tamam değil: %s") % tr(String(PHASE_TXT[_you_phase]))
		_render()

## El kartına dokununca: seçiliyse AT, değilse seç.
func _tap_hand(i: int) -> void:
	if _over or _turn != "p" or not _drew:
		return
	if _sel == i:
		_discard_index(i)
	else:
		_sel = i
		_render()

func _discard_index(i: int) -> void:
	if i < 0 or i >= _hand.size():
		return
	_discard.append(_hand.pop_at(i))
	_sel = -1
	_drew = false
	_juice.play("place", 1.0, -5.0)
	_end_turn()

func _highest_index() -> int:
	var hi := 0
	for i in _hand.size():
		if _rank_v(_hand[i]) > _rank_v(_hand[hi]):
			hi = i
	return hi

func _rank_v(c: PlayingCard) -> int:
	return 14 if c.rank == 1 else c.rank

func _end_turn() -> void:
	_turn = "ai"
	_msg = tr("Rakip oynuyor...")
	_render()
	call_deferred("_ai_turn")

# ---- AI turu ----

func _ai_turn() -> void:
	if _over:
		return
	if _stock.is_empty():
		_recycle()
	_ai.append(_stock.pop_back())
	if _phase_met(_ai, _ai_phase):
		_ai_phase += 1
		if _ai_phase >= 10:
			_over = true
			for c in _ai:
				c.face_up = true
			banner("RAKİP KAZANDI", Color("#F2A6A6"))
			_render()
			return
	# AI en yüksek kartı atar
	var hi := 0
	for i in _ai.size():
		if _rank_v(_ai[i]) > _rank_v(_ai[hi]):
			hi = i
	_discard.append(_ai.pop_at(hi))
	_turn = "p"
	_drew = false
	_msg = tr("Senin sıran — ÇEK  (Faz: %s)") % PHASE_TXT[_you_phase]
	_render()

# ---- faz meld tespiti (açgözlü, ayrık alt kümeler) ----

func _phase_met(hand: Array, phase: int) -> bool:
	var req: Dictionary = PHASES[phase]
	var pool: Array = hand.duplicate()
	if req.has("color"):
		return _has_suit(pool, int(req["color"]))
	if req.has("sets"):
		for sz in req["sets"]:
			var used := _take_set(pool, int(sz))
			if used.is_empty():
				return false
			for c in used:
				pool.erase(c)
	if req.has("run"):
		var r := _take_run(pool, int(req["run"]))
		if r.is_empty():
			return false
	return true

## En sık rank'tan tam `size` kart al (yoksa []).
func _take_set(pool: Array, size: int) -> Array:
	var byrank := {}
	for c in pool:
		if not byrank.has(c.rank):
			byrank[c.rank] = []
		byrank[c.rank].append(c)
	for r in byrank:
		if byrank[r].size() >= size:
			return (byrank[r] as Array).slice(0, size)
	return []

## `length` ardışık farklı-rank kart al (herhangi suit; her rank bir kez).
func _take_run(pool: Array, length: int) -> Array:
	var byrank := {}
	for c in pool:
		if not byrank.has(_rank_v(c)):
			byrank[_rank_v(c)] = c
	var vals: Array = byrank.keys()
	vals.sort()
	var best: Array = []
	var cur: Array = []
	for i in vals.size():
		if i > 0 and int(vals[i]) == int(vals[i - 1]) + 1:
			cur.append(byrank[vals[i]])
		else:
			cur = [byrank[vals[i]]]
		if cur.size() >= length:
			best = cur.slice(0, length)
			break
	return best

func _has_suit(pool: Array, count: int) -> bool:
	var bysuit := {}
	for c in pool:
		bysuit[c.suit] = int(bysuit.get(c.suit, 0)) + 1
		if int(bysuit[c.suit]) >= count:
			return true
	return false

# ---- girdi + çizim ----

func _input(event: InputEvent) -> void:
	if _over or _turn != "p" or not _drew:
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for i in range(_hand.size() - 1, -1, -1):
		if Rect2(_hand_pos(i), Vector2(CW, CH)).has_point(p):
			_tap_hand(i)
			return

func _hand_pos(i: int) -> Vector2:
	var per := 10
	var row := i / per
	var col := i % per
	var n: int = mini(_hand.size() - row * per, per)
		# Bölen `n` idi: el `n-1` ADIM + BİR TAM KART kadar yer kaplar, yani
	# son kartın genişliği hesaba katılmıyordu ve kalabalık ellerde kartlar
	# ekranın iki yanından TAŞIYORDU (ölçüldü: 13 kartlık el -4.5..724.5,
	# tasarım eni 720). Bkz. `core/trick_game.gd::_hand_x` notu.
	var step := minf(CW + 4.0, (720.0 - 24.0 - CW) / float(maxi(n - 1, 1)))
	var x := (720.0 - (step * (n - 1) + CW)) * 0.5 + col * step
	return Vector2(x, 720 + row * (CH + 16))

func _render() -> void:
	clear_cards()
	# rakip el sayısı (üst, kapalı)
	for j in mini(_ai.size(), 11):
		card_node(PlayingCard.new(2, 0, false), Vector2(90 + j * 46, 150), CW * 0.72, CH * 0.72)
	# atık + stok
	if not _discard.is_empty():
		card_node(_discard[_discard.size() - 1], Vector2(410, 440), CW, CH)
	card_node(PlayingCard.new(2, 0, false), Vector2(230, 440), CW, CH)
	# senin elin (seçili kart yükselir)
	for i in _hand.size():
		var pos := _hand_pos(i)
		if i == _sel:
			pos.y -= 22
		card_node(_hand[i], pos, CW, CH)
	if _info:
		_info.text = _msg
	if _phase_lbl:
		_phase_lbl.text = tr("SEN Faz %d (%s)  ·  RAKİP Faz %d") % [_you_phase + 1, tr(String(PHASE_TXT[_you_phase])), _ai_phase + 1]
