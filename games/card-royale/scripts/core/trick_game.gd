class_name TrickGame
extends CardGameBase
## Shared trick-taking engine (4 seats: you = 0, AI = 1..3). Handles the deal, follow-suit
## legality, trick resolution with an optional trump, a simple AI, and round/hand flow.
## Subclasses (Hearts / Spades / Batak) set the trump, per-card points, lead restrictions,
## and scoring. Tap a legal card in your hand; the AI seats then play out the trick.

## Elin masada bekletildiği süre (sn) ve AI kartları arasındaki ritim — trick oyunlarının
## okunabilirliği tamamen buna bağlı (eskiden dördü de tek karede oynanıyordu).
const TRICK_HOLD := 0.85
const AI_BEAT := 0.42

const CW := 92.0
const CH := 129.0

var _hands: Array = [[], [], [], []]
var _trick: Array = []        # [{seat:int, card:PlayingCard}]
var _leader := 0
var _turn := 0
var _tricks := [0, 0, 0, 0]
var _round: Array = []        # per-hand round points (subclass-defined)
var _over := false
var _hearts_broken := false
var _msg := ""
var _rng: RandomNumberGenerator
var _trick_gen := 0        # el/tur nesli — geciken zamanlayıcılar taze eli bozmasın
var _info: Label
var _stat: Label

# ---- overridable ----
func title() -> String: return "TRICK"
func trump() -> int: return -1
func card_points(_c: PlayingCard) -> int: return 0
func can_lead(_seat: int, _card: PlayingCard) -> bool: return true   # e.g. Hearts lead rule
func first_leader() -> int: return 0
func on_hand_end() -> void: pass
func on_round_start() -> void: pass

func _ready() -> void:
	_chrome(title())
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 56), 28, Color("#FFE07A"))
	_stat = label(_bar, "", Vector2(0, alt_y(1030)), Vector2(720, 40), 26, Color("#CDE6C4"))
	button("YENİ", Vector2(260, alt_y(1104)), Vector2(200, 74), func(): new_round())
	new_round()

func new_round() -> void:
	var d := Deck.standard(true)
	Deck.shuffle(d, _rng)
	_hands = [d.slice(0, 13), d.slice(13, 26), d.slice(26, 39), d.slice(39, 52)]
	for s in [1, 2, 3]:
		for c in _hands[s]:
			c.face_up = false
	_tricks = [0, 0, 0, 0]
	_round = [0, 0, 0, 0]
	_trick = []
	_trick_gen += 1
	_hearts_broken = false
	_over = false
	on_round_start()
	_leader = first_leader()
	_turn = _leader
	_msg = tr("SEN OYNA") if _turn == 0 else "..."
	_render()
	if _turn != 0:
		_ai_run()

## Cards seat may legally play right now.
func legal_moves(seat: int) -> Array:
	var hand: Array = _hands[seat]
	if _trick.is_empty():
		var out: Array = []
		for c in hand:
			if can_lead(seat, c):
				out.append(c)
		return out if not out.is_empty() else hand
	var led: int = _trick[0]["card"].suit
	var follow: Array = []
	for c in hand:
		if c.suit == led:
			follow.append(c)
	return follow if not follow.is_empty() else hand

func _is_legal(seat: int, card: PlayingCard) -> bool:
	for c in legal_moves(seat):
		if c == card:
			return true
	return false

func play(seat: int, card: PlayingCard) -> bool:
	if _over or _turn != seat or not _is_legal(seat, card):
		return false
	_hands[seat].erase(card)
	card.face_up = true
	if card.suit == PlayingCard.Suit.HEARTS:
		_hearts_broken = true
	_trick.append({"seat": seat, "card": card})
	_juice.play("place", 1.0, -5.0)
	if _trick.size() == 4:
		_resolve_trick()
	else:
		_turn = (seat + 1) % 4
		_render()          # oynanan kart MASADA GÖRÜNSÜN (eksikti: kart görünmeden yok oluyordu)
	return true

func _resolve_trick() -> void:
	var led: int = _trick[0]["card"].suit
	var tr := trump()
	var best: Dictionary = _trick[0]
	for e in _trick:
		var c: PlayingCard = e["card"]
		var bc: PlayingCard = best["card"]
		var c_tr: bool = tr >= 0 and c.suit == tr
		var b_tr: bool = tr >= 0 and bc.suit == tr
		if c_tr and not b_tr:
			best = e
		elif c_tr == b_tr and c.suit == bc.suit and _rank_val(c) > _rank_val(bc):
			best = e
		elif not b_tr and not c_tr and c.suit == led and bc.suit != led:
			best = e
	var winner: int = best["seat"]
	# PUANLAMA SENKRON KALIR — testler _resolve_trick()'i doğrudan çağırıp anında kontrol ediyor.
	_tricks[winner] += 1
	for e in _trick:
		_round[winner] += card_points(e["card"])
	_leader = winner
	_turn = winner
	_msg = tr("EL ALINDI") if winner == 0 else "..."
	_render()                     # 4 kart MASADA DURUYOR — el kimin gittiği görülebilsin
	# Kartları bir an tut, SONRA temizle. Eskiden _trick anında boşaltılıyordu: oyuncu
	# ne kendi kartını ne de eli görebiliyordu (dört kart tek karede oynanıp yok oluyordu).
	var gen := _trick_gen
	var t := get_tree()
	if t == null:
		_after_trick(winner, gen)
	else:
		t.create_timer(TRICK_HOLD).timeout.connect(func() -> void: _after_trick(winner, gen))

## Elin görsel bekletmesi bitti: masayı temizle, sırayı devret.
## `gen` yeni el/tur başlarsa eski zamanlayıcının taze eli silmesini engeller.
func _after_trick(winner: int, gen: int) -> void:
	if gen != _trick_gen or _over:
		return
	_trick = []
	if _hands[0].is_empty():
		_finish_hand()
		return
	_msg = tr("SEN OYNA") if winner == 0 else "..."
	_render()
	if winner != 0:
		_ai_run()

func _rank_val(c: PlayingCard) -> int:
	return 14 if c.rank == 1 else c.rank      # ace high

func _finish_hand() -> void:
	on_hand_end()
	_over = true
	_render()

## AI plays until it's the human's turn (or the trick/hand resolves).
## AI SIRASI — kartları TEK TEK, ritimle oynar. Eskiden while döngüsü üçünü de aynı karede
## oynuyordu: oyuncu hiçbir AI kartını göremiyordu. Sahne ağacı yoksa (testler) senkron kalır.
func _ai_run() -> void:
	var t := get_tree()
	if t == null:
		while not _over and _turn != 0 and _trick.size() < 4:
			_ai_play_one()
		return
	_ai_step(_trick_gen)

func _ai_step(gen: int) -> void:
	if gen != _trick_gen or _over or _turn == 0 or _trick.size() >= 4:
		return
	_ai_play_one()
	if _turn == 0 or _trick.size() >= 4 or _over:
		return
	var t := get_tree()
	if t:
		t.create_timer(AI_BEAT).timeout.connect(func() -> void: _ai_step(gen))

func _ai_play_one() -> void:
	var seat := _turn
	var moves := legal_moves(seat)
	if moves.is_empty():
		return
	var card: PlayingCard = _ai_choose(seat, moves)
	play(seat, card)

## Simple AI: dump the highest point-card when it can't help, else the lowest card.
func _ai_choose(_seat: int, moves: Array) -> PlayingCard:
	var best: PlayingCard = moves[0]
	for c in moves:
		if _rank_val(c) < _rank_val(best):
			best = c
	return best

func _hand_x(i: int, n: int) -> float:
	# ── SON KARTIN GENİŞLİĞİ HESABA KATILMALI ──────────────────────────────
	# Bölen `n` idi ama el `n-1` ADIM + BİR TAM KART genişliğinde yer kaplar.
	# 13 kartlık standart el (Hearts/Spades) ÖLÇÜLDÜ:
	#     step = (720-30)/13 = 53.1  →  el  -4.5 .. 724.5   (tasarım eni 720)
	# Yani ilk ve son kart EKRANIN İKİ YANINDAN da kırpılıyordu; cihazda
	# ekranın sol ve sağ kenarında kart beyazı ölçüldü. Az kartlı ellerde
	# sığdığı için (n=8'de 12..708) hiç fark edilmemiş.
	# Doğru bölme: kalan genişlikten BİR kart düşüp `n-1` adıma bölmek.
	#     yeni:  step = (720-30-92)/12 = 49.8  →  el  15 .. 705
	var step := minf(CW + 8.0, (720.0 - 30.0 - CW) / float(maxi(n - 1, 1)))
	return (720.0 - (step * (n - 1) + CW)) * 0.5 + i * step

func _input(event: InputEvent) -> void:
	if _over or _turn != 0:
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for i in range(_hands[0].size() - 1, -1, -1):
		if Rect2(Vector2(_hand_x(i, _hands[0].size()), 760), Vector2(CW, CH)).has_point(p):
			if play(0, _hands[0][i]):
				if not _over and _turn != 0:
					_ai_run()
			return

func _render() -> void:
	clear_cards()
	# opponent hand counts (backs) across the top
	for s in [1, 2, 3]:
		var bx: float = 60.0 + (int(s) - 1) * 220.0
		for j in mini(_hands[s].size(), 8):
			card_node(PlayingCard.new(2, 0, false), Vector2(bx + j * 6, 150), CW * 0.7, CH * 0.7)
	# current trick, centered by seat
	var seat_pos := {0: Vector2(314, 560), 1: Vector2(150, 440), 2: Vector2(314, 340), 3: Vector2(470, 440)}
	for e in _trick:
		card_node(e["card"], seat_pos[e["seat"]], CW, CH)
	# your hand
	for i in _hands[0].size():
		card_node(_hands[0][i], Vector2(_hand_x(i, _hands[0].size()), 760), CW, CH)
	if _info:
		_info.text = _msg
	if _stat:
		_stat.text = tr("EL  SEN:%d  R1:%d  R2:%d  R3:%d") % [_tricks[0], _tricks[1], _tricks[2], _tricks[3]]
