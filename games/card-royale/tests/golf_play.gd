extends SceneTree
## Golf: deal shape, stock turn, a ±1 play, an illegal play rejected, and clearing the
## board to win.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Golf.tscn").instantiate()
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

	_v.new_game(321, false)
	var tab := 0
	for c in 7:
		tab += _v.pile("t%d" % c).size()
	var deal_ok: bool = tab == 35 and _v.pile("stock").size() == 16 and _v.pile("f0").size() == 1

	# stock turn: one card leaves stock, foundation grows
	var s0: int = _v.pile("stock").size()
	_v.do_stock()
	var stock_ok: bool = _v.pile("stock").size() == s0 - 1 and _v.pile("f0").size() == 2

	# a ±1 play + an illegal one
	_clear()
	_put("f0", "0_7")   # 7♠ on the play pile
	_put("t0", "1_6")   # 6♥ (rank 6 = 7-1) → legal
	_put("t1", "0_4")   # 4♠ (|4-7|=3) → illegal onto the 7
	_v._layout(false)
	var play_ok: bool = _v.do_move("t0", 0, "f0") and _v.pile("f0").size() == 2 and _v.pile("t0").is_empty()
	var reject_ok: bool = not _v.do_move("t1", 0, "f0")   # foundation top is now 6♥; 4♠ can't play

	# clear the board to win: last tableau card plays onto the foundation
	_clear()
	_put("f0", "0_5")   # foundation top 5♠
	_put("t0", "1_6")   # last tableau card 6♥ (6 = 5+1)
	_v._layout(false)
	_v.do_move("t0", 0, "f0")
	var win_ok: bool = _v.is_won() and _v._won

	var ok: bool = deal_ok and stock_ok and play_ok and reject_ok and win_ok
	print("[golf] deal=%s stock=%s play=%s reject=%s win=%s -> %s" % [
		str(deal_ok), str(stock_ok), str(play_ok), str(reject_ok), str(win_ok),
		("PASS" if ok else "FAIL")])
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
