extends SceneTree

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/RenkKacisi.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game()
	var deal_ok: bool = _v._hand.size() == 7 and _v._ai.size() == 7 and _v._stock.size() == 37

	_v._discard = [PlayingCard.new(7, PlayingCard.Suit.SPADES, true)]
	_v._wild = -1
	var valid_ok: bool = _v._valid(PlayingCard.new(7, PlayingCard.Suit.HEARTS)) \
		and _v._valid(PlayingCard.new(8, PlayingCard.Suit.CLUBS)) \
		and not _v._valid(PlayingCard.new(3, PlayingCard.Suit.HEARTS))

	# draw-two: playing a 2 makes the opponent draw 2 and grants another turn
	_v._hand = [PlayingCard.new(2, PlayingCard.Suit.SPADES, true)]
	_v._ai = [PlayingCard.new(9, PlayingCard.Suit.HEARTS, true)]
	var ai0: int = _v._ai.size()
	var again: bool = _v._apply(PlayingCard.new(2, PlayingCard.Suit.SPADES), true)
	var draw2_ok: bool = again and _v._ai.size() == ai0 + 2

	# queen = skip → another turn
	var skip_ok: bool = _v._apply(PlayingCard.new(12, PlayingCard.Suit.SPADES), true)

	# winning play empties the hand
	_v._over = false
	_v._turn = "p"
	_v._discard = [PlayingCard.new(5, PlayingCard.Suit.SPADES, true)]
	_v._hand = [PlayingCard.new(5, PlayingCard.Suit.HEARTS, true)]
	_v.play(0)
	var win_ok: bool = _v._over and _v._hand.is_empty()

	var ok: bool = deal_ok and valid_ok and draw2_ok and skip_ok and win_ok
	print("[uno] deal=%s valid=%s draw2=%s skip=%s win=%s -> %s" % [
		str(deal_ok), str(valid_ok), str(draw2_ok), str(skip_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
