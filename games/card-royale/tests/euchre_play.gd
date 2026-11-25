extends SceneTree
## Euchre: 24 kart 5''+li dağıtım, sol bower koz sayılır, koz eli alır.
var _v: Node
var _f := 0
func _c(r: int, s: int) -> PlayingCard: return PlayingCard.new(r, s)
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Euchre.tscn").instantiate()
	root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	_v.new_round()
	var deal_ok: bool = _v._hands[0].size() == 5 and _v._hands[3].size() == 5
	# koz = maça; sol bower = kupa vale (aynı renk DEĞİL) → hayır. Siyah: maça/sinek.
	# koz SPADES(0) ise sol bower = CLUBS(3) vale.
	_v._trump = PlayingCard.Suit.SPADES
	var left := _c(11, PlayingCard.Suit.CLUBS)
	var eff_ok: bool = _v._eff_suit(left) == PlayingCard.Suit.SPADES
	var rank_ok: bool = _v._euchre_val(_c(11, PlayingCard.Suit.SPADES)) > _v._euchre_val(left) and _v._euchre_val(left) > _v._euchre_val(_c(1, PlayingCard.Suit.SPADES))
	# A♥ lider, koltuk1 sol bower(J♣) oynar → koz alır
	_v._hands = [[],[],[],[]]
	_v._tricks = [0,0,0,0]
	_v._trick = [
		{"seat": 0, "card": _c(1, PlayingCard.Suit.HEARTS)},
		{"seat": 1, "card": _c(11, PlayingCard.Suit.CLUBS)},
		{"seat": 2, "card": _c(13, PlayingCard.Suit.HEARTS)},
		{"seat": 3, "card": _c(10, PlayingCard.Suit.HEARTS)},
	]
	_v._resolve_trick()
	var win_ok: bool = _v._tricks[1] == 1
	var ok: bool = deal_ok and eff_ok and rank_ok and win_ok
	print("[euchre] deal=%s leftbower=%s rank=%s trumpwin=%s -> %s" % [str(deal_ok),str(eff_ok),str(rank_ok),str(win_ok),("PASS" if ok else "FAIL")])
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
