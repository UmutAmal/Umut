extends SceneTree
## Scorpion: deal shape (49 tableau, first 4 cols bury 3), stock deals 3, a same-suit move,
## and a completing move that removes a full K→A run and, filling all four, wins.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Scorpion.tscn").instantiate()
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

	_v.new_game(444, false)
	var tab := 0
	var down_ok := true
	for c in 7:
		var p = _v.pile("t%d" % c)
		tab += p.size()
		var down := 0
		for card in p.cards:
			if not card.face_up:
				down += 1
		if (c < 4 and down != 3) or (c >= 4 and down != 0):
			down_ok = false
	var deal_ok: bool = tab == 49 and down_ok and _v.pile("stock").size() == 3

	# stock deals one onto each of the first three columns
	var before := [_v.pile("t0").size(), _v.pile("t1").size(), _v.pile("t2").size()]
	_v.do_stock()
	var stock_ok: bool = _v.pile("stock").is_empty() \
		and _v.pile("t0").size() == before[0] + 1 \
		and _v.pile("t1").size() == before[1] + 1 \
		and _v.pile("t2").size() == before[2] + 1

	# same-suit build: 7♠ onto 8♠
	_clear()
	_put("t0", "0_8")
	_put("t1", "0_7")
	_v._layout(false)
	var move_ok: bool = _v.do_move("t1", 0, "t0") and _v.pile("t0").size() == 2

	# completing move removes a full K→A spade run; fill the other 3 foundations first → win
	_clear()
	for i in 3:
		var suit := i + 1                       # hearts/diamonds/clubs foundations pre-filled
		for r in range(13, 0, -1):
			_put("f%d" % i, "%d_%d" % [suit, r])
	for r in range(13, 1, -1):                  # spades K..2 stacked on t0 (12 cards)
		_put("t0", "0_%d" % r)
	_put("t1", "0_1")                           # the spade Ace
	_v._layout(false)
	_v.do_move("t1", 0, "t0")                    # A onto 2 → K..A complete → removed to f3
	var win_ok: bool = _v.pile("f3").size() == 13 and _v.pile("t0").is_empty() and _v.is_won() and _v._won

	var ok: bool = deal_ok and stock_ok and move_ok and win_ok
	print("[scorpion] deal=%s stock=%s move=%s win=%s -> %s" % [
		str(deal_ok), str(stock_ok), str(move_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
