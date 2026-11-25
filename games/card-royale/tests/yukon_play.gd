extends SceneTree
## Yukon: deal shape (cols 1,6,7,8,9,10,11; col i has i face-down), a grab-any-face-up
## group move, and a crafted near-win auto-complete.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Yukon.tscn").instantiate()
	root.add_child(_v)

func _clear() -> void:
	for id in _v._pile_ids():
		_v.pile(id).cards.clear()

func _put(pile_id: String, card_id: String, up := true) -> void:
	var c = _v.find(card_id)
	c.face_up = up
	_v.pile(pile_id).cards.append(c)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game(555, false)
	var sizes := [1, 6, 7, 8, 9, 10, 11]
	var shape_ok := true
	var facedown_ok := true
	var total := 0
	for c in 7:
		var p = _v.pile("t%d" % c)
		total += p.size()
		if p.size() != sizes[c]:
			shape_ok = false
		var down := 0
		for card in p.cards:
			if not card.face_up:
				down += 1
		if down != c:            # column i buries exactly i cards
			facedown_ok = false
	var deal_ok: bool = total == 52 and shape_ok and facedown_ok

	# grab-any-group: a messy 2-card group whose BOTTOM lands legally (6♥ onto 7♠)
	_clear()
	_put("t0", "0_7")                 # 7♠ (black)
	_put("t1", "1_6")                 # 6♥ (red, bottom of the moved group)
	_put("t1", "0_2")                 # 2♠ sitting on top (not a valid run, but Yukon carries it)
	_v._layout(false)
	var did: bool = _v.do_move("t1", 0, "t0")   # move [6♥,2♠] onto 7♠
	var group_ok: bool = did and _v.pile("t0").size() == 3 and _v.pile("t1").is_empty() \
		and _v.pile("t0").top().id() == "0_2"

	# crafted near-win → auto-complete
	_clear()
	for suit in 4:
		for r in range(1, 13):
			_put("f%d" % suit, "%d_%d" % [suit, r])
	for suit in 4:
		_put("t%d" % suit, "%d_13" % suit)
	_v._layout(false)
	var kings := 0
	for suit in 4:
		if _v.try_auto_foundation("t%d" % suit):
			kings += 1
	var win_ok: bool = kings == 4 and _v.is_won() and _v._won

	var ok: bool = deal_ok and group_ok and win_ok
	print("[yukon] deal=%s group=%s win=%s(k=%d) -> %s" % [
		str(deal_ok), str(group_ok), str(win_ok), kings, ("PASS" if ok else "FAIL")])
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
