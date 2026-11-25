extends SceneTree
## Spider (two decks): deal shape, same-suit run pickup + move, completed-run removal, and
## an is_won check filling all eight foundations from the full 104-card pool.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Spider.tscn").instantiate()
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

	_v.new_game(888, false)
	var tab := 0
	var shape_ok := true
	for c in 10:
		var p = _v.pile("t%d" % c)
		tab += p.size()
		if (c < 4 and p.size() != 6) or (c >= 4 and p.size() != 5):
			shape_ok = false
	var deal_ok: bool = tab == 54 and shape_ok and _v.pile("stock").size() == 50

	# same-suit run [9♠,8♠] is pickable and moves onto a 10 (any suit)
	_clear()
	_put("t0", "0_9")
	_put("t0", "0_8")
	_put("t1", "1_10")
	_v._layout(false)
	var pick_ok: bool = _v.pick_group("t0", 0).size() == 2
	var move_ok: bool = _v.do_move("t0", 0, "t1") and _v.pile("t1").size() == 3 and _v.pile("t0").is_empty()

	# completed K→A spade run is swept to a foundation
	_clear()
	for r in range(13, 1, -1):
		_put("t0", "0_%d" % r)   # spades K..2
	_put("t1", "0_1")            # spade Ace
	_v._layout(false)
	_v.do_move("t1", 0, "t0")
	var remove_ok: bool = _v.pile("f0").size() == 13 and _v.pile("t0").is_empty()

	# is_won: fill all eight foundations from the 104-card pool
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

	var ok: bool = deal_ok and pick_ok and move_ok and remove_ok and win_ok
	print("[spider] deal=%s pick=%s move=%s remove=%s win=%s -> %s" % [
		str(deal_ok), str(pick_ok), str(move_ok), str(remove_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
