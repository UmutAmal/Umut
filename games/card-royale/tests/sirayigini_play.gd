extends SceneTree

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/SiraYigini.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game()
	var deal_ok: bool = _v._stock.size() == 20 and _v._hand.size() == 5 and _v._draw.size() == 23 \
		and _v._builds[0].is_empty()

	# play a 1 from hand onto an empty build pile
	_v._hand[0] = PlayingCard.new(1, 0, true)
	var did: bool = _v.try_play_hand(0)
	var hand_ok: bool = did and _v._builds[0].size() == 1 and _v._builds[0].back().rank == 1

	# a 2 on top of that pile from the stock
	_v._stock[_v._stock.size() - 1] = PlayingCard.new(2, 0, true)
	var s0: int = _v._stock.size()
	var did2: bool = _v.try_play_stock()
	var stock_ok: bool = did2 and _v._builds[0].size() == 2 and _v._stock.size() == s0 - 1

	# emptying the stock wins
	_v._builds = [[], [], [], []]
	_v._stock = [PlayingCard.new(1, 0, true)]
	_v._won = false
	_v.try_play_stock()
	var win_ok: bool = _v._won and _v._stock.is_empty()

	var ok: bool = deal_ok and hand_ok and stock_ok and win_ok
	print("[sirayigini] deal=%s hand=%s stock=%s win=%s -> %s" % [
		str(deal_ok), str(hand_ok), str(stock_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
