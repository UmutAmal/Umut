extends SceneTree
## Spades: a trump (spade) beats higher cards of the led suit in trick resolution.

var _v: Node
var _f := 0

func _c(r: int, s: int) -> PlayingCard:
	return PlayingCard.new(r, s)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Spades.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_round()
	var deal_ok := true
	for s in 4:
		if _v._hands[s].size() != 13:
			deal_ok = false
	var trump_ok: bool = _v.trump() == PlayingCard.Suit.SPADES

	# A♣ led, but seat 1 plays the 2♠ (trump) → seat 1 wins despite A♣/K♣
	_v._hands = [[], [], [], []]
	_v._tricks = [0, 0, 0, 0]
	_v._round = [0, 0, 0, 0]
	_v._trick = [
		{"seat": 0, "card": _c(1, PlayingCard.Suit.CLUBS)},
		{"seat": 1, "card": _c(2, PlayingCard.Suit.SPADES)},
		{"seat": 2, "card": _c(13, PlayingCard.Suit.CLUBS)},
		{"seat": 3, "card": _c(3, PlayingCard.Suit.CLUBS)},
	]
	_v._resolve_trick()
	var win_ok: bool = _v._tricks[1] == 1

	var ok: bool = deal_ok and trump_ok and win_ok
	print("[spades] deal=%s trump=%s trumpwin=%s -> %s" % [str(deal_ok), str(trump_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
