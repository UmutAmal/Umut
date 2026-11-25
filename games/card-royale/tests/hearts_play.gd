extends SceneTree
## Exercises the shared trick engine via Hearts: deal, follow-suit legality, points, and
## trick-winner resolution (highest of the led suit when there's no trump).

var _v: Node
var _f := 0

func _c(r: int, s: int) -> PlayingCard:
	return PlayingCard.new(r, s)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Hearts.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_round()
	# 52 cards conserved across hands + any in-progress trick (an AI leader may pre-play)
	var total: int = _v._trick.size()
	for s in 4:
		total += _v._hands[s].size()
	var deal_ok: bool = total == 52

	# must follow the led suit when able
	_v._trick = [{"seat": 0, "card": _c(5, PlayingCard.Suit.HEARTS)}]
	_v._hands[1] = [_c(3, PlayingCard.Suit.HEARTS), _c(9, PlayingCard.Suit.SPADES)]
	var lm: Array = _v.legal_moves(1)
	var follow_ok: bool = lm.size() == 1 and lm[0].suit == PlayingCard.Suit.HEARTS
	# no card of the led suit → anything goes
	_v._hands[1] = [_c(9, PlayingCard.Suit.SPADES), _c(4, PlayingCard.Suit.CLUBS)]
	var nofollow_ok: bool = _v.legal_moves(1).size() == 2

	var pts_ok: bool = _v.card_points(_c(12, PlayingCard.Suit.SPADES)) == 13 \
		and _v.card_points(_c(7, PlayingCard.Suit.HEARTS)) == 1 \
		and _v.card_points(_c(7, PlayingCard.Suit.CLUBS)) == 0

	# trick winner: highest club (no trump) → seat 1's Jack; the 2♥ scores 1 point
	_v._hands = [[], [], [], []]
	_v._tricks = [0, 0, 0, 0]
	_v._round = [0, 0, 0, 0]
	_v._trick = [
		{"seat": 0, "card": _c(9, PlayingCard.Suit.CLUBS)},
		{"seat": 1, "card": _c(11, PlayingCard.Suit.CLUBS)},
		{"seat": 2, "card": _c(2, PlayingCard.Suit.HEARTS)},
		{"seat": 3, "card": _c(4, PlayingCard.Suit.CLUBS)},
	]
	_v._resolve_trick()
	var winner_ok: bool = _v._tricks[1] == 1 and _v._round[1] == 1

	var ok: bool = deal_ok and follow_ok and nofollow_ok and pts_ok and winner_ok
	print("[hearts] deal=%s follow=%s nofollow=%s pts=%s winner=%s -> %s" % [
		str(deal_ok), str(follow_ok), str(nofollow_ok), str(pts_ok), str(winner_ok), ("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

## TESTİ İDEMPOTENT YAP — kendi ön koşulunu kur.
## NEDEN: kayıt kalıcı olduğu için testler ardışık koşularda BİRİKEN durumla karşılaşıyordu.
## Ölçüldü (bibo-market/smoke_boot, aynı sanal-kutuda 6 koşu):
##   coins=135 → 300 → 495 → 820(FAIL) → 1075 → çöküş
## Yani test ilk üç koşuda yeşil, dördüncüde kırmızı. Bir test kendi ön koşulunu
## kurmuyorsa verdiği yeşil bilgi taşımaz.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
