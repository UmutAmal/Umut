extends SceneTree
## Canfield: deal shape + base rank, wrap-aware foundation (A on K same suit) and tableau
## (K on A alternating colour), reserve auto-refill of an emptied column, and is_won.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Canfield.tscn").instantiate()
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

	_v.new_game(135, false)
	var deal_ok: bool = _v.pile("reserve").size() == 13 and _v.pile("f0").size() == 1 \
		and _v.pile("stock").size() == 34 and _v._base == _v.pile("f0").top().rank
	for i in 4:
		if _v.pile("t%d" % i).size() != 1:
			deal_ok = false

	# wrap foundation: A♠ onto K♠ (same suit, rank wraps 13→1)
	_clear()
	_put("f0", "0_13")   # king of spades on the foundation
	_put("t0", "0_1")    # ace of spades
	_v._layout(false)
	var found_wrap_ok: bool = _v.do_move("t0", 0, "f0") and _v.pile("f0").size() == 2

	# wrap tableau: red K onto black A (alt colour, rank wraps 1→13)
	_clear()
	_put("t0", "0_1")    # ace of spades (black)
	_put("t1", "1_13")   # king of hearts (red)
	_v._layout(false)
	var tab_wrap_ok: bool = _v.do_move("t1", 0, "t0") and _v.pile("t0").size() == 2

	# reserve auto-refill: emptying a column pulls the reserve's top card in
	_clear()
	_v._base = 1                       # foundations start on Aces for this check
	_put("reserve", "2_5")            # one card waiting in the reserve
	_put("t0", "0_1")                 # a lone ace to send to a foundation
	_v._layout(false)
	_v.try_auto_foundation("t0")       # ace → empty foundation → t0 empties → refills
	var refill_ok: bool = _v.pile("t0").size() == 1 and _v.pile("reserve").is_empty() and _v.pile("f0").size() == 1

	# is_won: fill all four foundations from the 52-card pool
	_clear()
	var pool: Array = _v._all.values()
	var pi := 0
	for fnd in 4:
		for _k in 13:
			var c = pool[pi]
			pi += 1
			c.face_up = true
			_v.pile("f%d" % fnd).cards.append(c)
	var win_ok: bool = _v.is_won()

	var ok: bool = deal_ok and found_wrap_ok and tab_wrap_ok and refill_ok and win_ok
	print("[canfield] deal=%s foundWrap=%s tabWrap=%s refill=%s win=%s -> %s" % [
		str(deal_ok), str(found_wrap_ok), str(tab_wrap_ok), str(refill_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
