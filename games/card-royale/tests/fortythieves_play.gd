extends SceneTree
## Forty Thieves (two decks): deal shape, a build-down-by-suit move, a foundation auto-move,
## a stock turn, and an is_won check filling all eight foundations from the 104-card pool.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/FortyThieves.tscn").instantiate()
	root.add_child(_v)

func _clear() -> void:
	for id in _v._pile_ids():
		_v.pile(id).cards.clear()

func _put(pile_id: String, card_id: String) -> void:
	var c = _v.find(card_id)
	c.face_up = true
	_v.pile(pile_id).cards.append(c)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game(246, false)
	var tab := 0
	var sizes_ok := true
	for c in 10:
		var p = _v.pile("t%d" % c)
		tab += p.size()
		if p.size() != 4:
			sizes_ok = false
	var deal_ok: bool = tab == 40 and sizes_ok and _v.pile("stock").size() == 64

	# stock turn (on the fresh deal, before any crafting clears the stock)
	var s0: int = _v.pile("stock").size()
	_v.do_stock()
	var stock_ok: bool = _v.pile("waste").size() == 1 and _v.pile("stock").size() == s0 - 1

	# build down by suit: 6♠ onto 7♠
	_clear()
	_put("t0", "0_7")
	_put("t1", "0_6")
	_v._layout(false)
	var move_ok: bool = _v.do_move("t1", 0, "t0") and _v.pile("t0").size() == 2

	# foundation auto-move: a lone Ace goes up
	_put("t2", "3_1")   # ace of clubs
	var auto_ok: bool = _v.try_auto_foundation("t2")
	var found_has := false
	for i in 8:
		if _v.pile("f%d" % i).size() == 1:
			found_has = true
	auto_ok = auto_ok and found_has

	# is_won: fill all eight foundations from the pool
	_clear()
	var pool: Array = _v._all.values()
	var pi := 0
	for fnd in 8:
		for _k in 13:
			var c = pool[pi]
			pi += 1
			c.face_up = true
			_v.pile("f%d" % fnd).cards.append(c)
	var win_ok: bool = _v.is_won()

	var ok: bool = deal_ok and move_ok and auto_ok and stock_ok and win_ok
	print("[ft] deal=%s move=%s auto=%s stock=%s win=%s -> %s" % [
		str(deal_ok), str(move_ok), str(auto_ok), str(stock_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
