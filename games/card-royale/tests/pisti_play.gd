extends SceneTree

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Pisti.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game()
	var shape_ok: bool = _v._hand.size() == 4 and _v._ai.size() == 4 and _v._pile.size() == 4 and _v._deck.size() == 40

	_v._pile = [PlayingCard.new(7, PlayingCard.Suit.SPADES, true)]
	var cap_ok: bool = _v._captures(PlayingCard.new(7, PlayingCard.Suit.HEARTS)) \
		and _v._captures(PlayingCard.new(11, PlayingCard.Suit.CLUBS)) \
		and not _v._captures(PlayingCard.new(3, PlayingCard.Suit.HEARTS))

	# a matching play captures the pile
	_v._turn = "p"
	_v._over = false
	_v._pile = [PlayingCard.new(7, PlayingCard.Suit.SPADES, true)]
	_v._hand = [PlayingCard.new(7, PlayingCard.Suit.HEARTS, true), PlayingCard.new(3, PlayingCard.Suit.CLUBS, true)]
	_v._ai = [PlayingCard.new(4, PlayingCard.Suit.DIAMONDS, true), PlayingCard.new(5, PlayingCard.Suit.CLUBS, true)]
	_v._pcap = []
	_v.play(0)
	var capture_ok: bool = _v._pcap.size() >= 2

	var ok: bool = shape_ok and cap_ok and capture_ok
	print("[pisti] shape=%s cap=%s capture=%s -> %s" % [str(shape_ok), str(cap_ok), str(capture_ok), ("PASS" if ok else "FAIL")])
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
