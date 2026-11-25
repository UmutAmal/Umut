extends SceneTree
## Batak: a koz (random trump) is chosen each round and drives trick resolution.

var _v: Node
var _f := 0

func _c(r: int, s: int) -> PlayingCard:
	return PlayingCard.new(r, s)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Batak.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_round()
	var koz_ok: bool = _v._koz >= 0 and _v._koz <= 3 and _v.trump() == _v._koz

	# force koz = diamonds; a diamond beats a higher led heart
	_v._koz = PlayingCard.Suit.DIAMONDS
	_v._hands = [[], [], [], []]
	_v._tricks = [0, 0, 0, 0]
	_v._round = [0, 0, 0, 0]
	_v._trick = [
		{"seat": 0, "card": _c(13, PlayingCard.Suit.HEARTS)},
		{"seat": 1, "card": _c(2, PlayingCard.Suit.DIAMONDS)},
		{"seat": 2, "card": _c(1, PlayingCard.Suit.HEARTS)},
		{"seat": 3, "card": _c(9, PlayingCard.Suit.HEARTS)},
	]
	_v._resolve_trick()
	var win_ok: bool = _v._tricks[1] == 1

	var ok: bool = koz_ok and win_ok
	print("[batak] koz=%s trumpwin=%s -> %s" % [str(koz_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
