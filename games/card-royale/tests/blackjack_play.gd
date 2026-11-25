extends SceneTree
## Blackjack: hand values (aces flex), outcome comparison, bankroll settlement, a valid deal,
## and dealer drawing to 17 on stand.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Blackjack.tscn").instantiate()
	root.add_child(_v)

func _h(defs: Array) -> Array:
	var out: Array = []
	for d in defs:
		out.append(PlayingCard.new(d[0], d[1]))
	return out

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	var value_ok: bool = _v._value(_h([[1, 0], [13, 0]])) == 21 \
		and _v._value(_h([[1, 0], [1, 1], [9, 0]])) == 21 \
		and _v._value(_h([[1, 0], [5, 0], [13, 0]])) == 16 \
		and _v._value(_h([[10, 0], [10, 1], [10, 2]])) == 30

	_v._player = _h([[13, 0], [10, 0]])   # 20
	_v._dealer = _h([[13, 1], [9, 0]])    # 19
	var o1: bool = _v._outcome() == "win"
	_v._player = _h([[5, 0], [6, 0]])     # 11
	_v._dealer = _h([[10, 0], [7, 0]])    # 17
	var o2: bool = _v._outcome() == "lose"
	_v._player = _h([[10, 0], [8, 0]])    # 18
	_v._dealer = _h([[10, 1], [8, 1]])    # 18
	var o3: bool = _v._outcome() == "push"
	var outcome_ok: bool = o1 and o2 and o3

	_v._bankroll = 1000
	_v._finish("win")
	var bank_win: bool = _v._bankroll == 1100
	_v._bankroll = 1000
	_v._finish("lose")
	var bank_lose: bool = _v._bankroll == 900
	_v._bankroll = 1000
	_v._finish("blackjack")
	var bank_bj: bool = _v._bankroll == 1150
	var bank_ok: bool = bank_win and bank_lose and bank_bj

	_v.deal()
	var deal_ok: bool = _v._player.size() == 2 and _v._dealer.size() == 2 \
		and (_v._state == "player" or _v._state == "result")

	# dealer must draw to at least 17 on a stand
	_v._state = "player"
	_v._player = _h([[13, 0], [10, 0]])   # 20, safe
	_v._dealer = _h([[5, 0], [6, 0]])     # 11 → must draw
	_v.stand()
	var dealer_ok: bool = _v._value(_v._dealer) >= 17 and _v._state == "result"

	var ok: bool = value_ok and outcome_ok and bank_ok and deal_ok and dealer_ok
	print("[blackjack] value=%s outcome=%s bank=%s deal=%s dealer17=%s -> %s" % [
		str(value_ok), str(outcome_ok), str(bank_ok), str(deal_ok), str(dealer_ok), ("PASS" if ok else "FAIL")])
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
