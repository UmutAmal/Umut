extends SceneTree
## Pyramid: deal shape, freeness, King-alone removal, a sum-to-13 pair removal via two taps,
## stock turn, and clearing the pyramid to win.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Pyramid.tscn").instantiate()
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

	_v.new_game(159, false)
	var pyr := 0
	for i in 28:
		pyr += _v.pile("p%d" % i).size()
	var deal_ok: bool = pyr == 28 and _v.pile("stock").size() == 24 and _v.pile("done").is_empty()

	var free_ok: bool = _v.is_free("p21") and _v.is_free("p27") \
		and not _v.is_free("p0") and not _v.is_free("p9")

	# a King removes on its own
	_clear()
	_put("p27", "0_13")
	_v.on_tap("p27", 0)
	var king_ok: bool = _v.pile("done").size() == 1 and _v.pile("p27").is_empty()

	# a 6 + 7 = 13 pair removes via two taps
	_clear()
	_put("p26", "0_6")
	_put("p27", "0_7")
	_v.on_tap("p26", 0)          # select
	_v.on_tap("p27", 0)          # completes the pair
	var pair_ok: bool = _v.pile("done").size() == 2 and _v.pile("p26").is_empty() and _v.pile("p27").is_empty()

	# non-pair keeps the board (5 + 6 ≠ 13 → second just becomes the selection)
	_clear()
	_put("p26", "0_5")
	_put("p27", "0_6")
	_v.on_tap("p26", 0)
	_v.on_tap("p27", 0)
	var nopair_ok: bool = _v.pile("p26").size() == 1 and _v.pile("p27").size() == 1

	# stock turn
	_clear()
	_put("stock", "2_9")
	_v.on_tap("stock", 0)
	var stock_ok: bool = _v.pile("waste").size() == 1 and _v.pile("stock").is_empty()

	# clear the pyramid → win
	for i in 28:
		_v.pile("p%d" % i).cards.clear()
	var win_ok: bool = _v.is_won()

	var ok: bool = deal_ok and free_ok and king_ok and pair_ok and nopair_ok and stock_ok and win_ok
	print("[pyramid] deal=%s free=%s king=%s pair=%s nopair=%s stock=%s win=%s -> %s" % [
		str(deal_ok), str(free_ok), str(king_ok), str(pair_ok), str(nopair_ok), str(stock_ok), str(win_ok),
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
