extends SceneTree
## TriPeaks: deal shape, freeness (base free / covered not, and uncovering), a ±1 play onto
## the waste, A–K wrap, stock turn, and clearing the peaks to win.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/TriPeaks.tscn").instantiate()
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

	_v.new_game(753, false)
	var board := 0
	for i in 28:
		board += _v.pile("b%d" % i).size()
	var deal_ok: bool = board == 28 and _v.pile("waste").size() == 1 and _v.pile("stock").size() == 23

	# freeness: base row free, covered rows not
	var free_ok: bool = _v.is_free("b18") and _v.is_free("b27") \
		and not _v.is_free("b0") and not _v.is_free("b9")
	# uncover b9 by clearing its two covers (b18, b19)
	_v.pile("b18").cards.clear()
	_v.pile("b19").cards.clear()
	var uncover_ok: bool = _v.is_free("b9")

	# a ±1 play onto the waste
	_clear()
	_put("waste", "0_7")
	_put("b27", "1_6")
	var play_ok: bool = _v.do_move("b27", 0, "waste") and _v.pile("waste").size() == 2 and _v.pile("b27").is_empty()

	# A–K wrap
	_clear()
	_put("waste", "0_1")     # ace on the waste
	_put("b27", "1_13")      # king is one away (wrap)
	var wrap_ok: bool = _v.do_move("b27", 0, "waste")

	# stock turn
	_clear()
	_put("waste", "0_5")
	_put("stock", "2_9")
	var s0: int = _v.pile("stock").size()
	_v.do_stock()
	var stock_ok: bool = _v.pile("waste").size() == 2 and _v.pile("stock").size() == s0 - 1

	# clear the peaks → win
	for i in 28:
		_v.pile("b%d" % i).cards.clear()
	var win_ok: bool = _v.is_won()

	var ok: bool = deal_ok and free_ok and uncover_ok and play_ok and wrap_ok and stock_ok and win_ok
	print("[tripeaks] deal=%s free=%s uncover=%s play=%s wrap=%s stock=%s win=%s -> %s" % [
		str(deal_ok), str(free_ok), str(uncover_ok), str(play_ok), str(wrap_ok), str(stock_ok), str(win_ok),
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
