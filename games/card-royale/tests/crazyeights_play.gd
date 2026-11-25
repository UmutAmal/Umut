extends SceneTree
## Crazy Eights: deal shape, validity (rank/suit/8/wild), a legal play, and a winning play.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/CrazyEights.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game()
	var deal_ok: bool = _v._hand.size() == 7 and _v._ai.size() == 7 \
		and _v._discard.size() == 1 and _v._stock.size() == 37

	# validity against a known discard top (7♠), wild off
	_v._discard = [PlayingCard.new(7, PlayingCard.Suit.SPADES, true)]
	_v._wild = -1
	var valid_ok: bool = _v._valid(PlayingCard.new(7, PlayingCard.Suit.HEARTS)) \
		and _v._valid(PlayingCard.new(3, PlayingCard.Suit.SPADES)) \
		and _v._valid(PlayingCard.new(8, PlayingCard.Suit.CLUBS)) \
		and not _v._valid(PlayingCard.new(3, PlayingCard.Suit.HEARTS))
	# wild forces the chosen suit
	_v._wild = PlayingCard.Suit.DIAMONDS
	var wild_ok: bool = _v._valid(PlayingCard.new(2, PlayingCard.Suit.DIAMONDS)) \
		and not _v._valid(PlayingCard.new(2, PlayingCard.Suit.SPADES))

	# a legal play removes from hand + grows the discard
	_v._wild = -1
	_v._turn = "p"
	_v._discard = [PlayingCard.new(5, PlayingCard.Suit.SPADES, true)]
	_v._hand = [PlayingCard.new(5, PlayingCard.Suit.HEARTS, true), PlayingCard.new(9, PlayingCard.Suit.CLUBS, true)]
	var did: bool = _v.play(0)
	var play_ok: bool = did and _v._hand.size() == 1

	# emptying the hand wins
	_v._over = false
	_v._turn = "p"
	_v._discard = [PlayingCard.new(5, PlayingCard.Suit.SPADES, true)]
	_v._hand = [PlayingCard.new(5, PlayingCard.Suit.CLUBS, true)]
	_v.play(0)
	var win_ok: bool = _v._over and _v._hand.is_empty()

	var ok: bool = deal_ok and valid_ok and wild_ok and play_ok and win_ok
	print("[crazy8] deal=%s valid=%s wild=%s play=%s win=%s -> %s" % [
		str(deal_ok), str(valid_ok), str(wild_ok), str(play_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
