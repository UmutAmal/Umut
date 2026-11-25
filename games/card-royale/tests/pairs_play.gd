extends SceneTree
## Kart Çifti: deal 52 across 8 columns; two equal-rank tops remove as a pair; clear to win.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Pairs.tscn").instantiate()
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

	_v.new_game(101, false)
	var tab := 0
	for c in 8:
		tab += _v.pile("t%d" % c).size()
	var deal_ok: bool = tab == 52 and _v.pile("done").is_empty()

	# equal-rank pair removes
	_clear()
	_put("t0", "0_5")
	_put("t1", "1_5")
	_v.on_tap("t0", 0)
	_v.on_tap("t1", 0)
	var pair_ok: bool = _v.pile("done").size() == 2 and _v.pile("t0").is_empty() and _v.pile("t1").is_empty()

	# non-pair keeps the board
	_clear()
	_put("t0", "0_5")
	_put("t1", "1_6")
	_v.on_tap("t0", 0)
	_v.on_tap("t1", 0)
	var nopair_ok: bool = _v.pile("t0").size() == 1 and _v.pile("t1").size() == 1

	# clear board → win
	for i in 8:
		_v.pile("t%d" % i).cards.clear()
	var win_ok: bool = _v.is_won()

	var ok: bool = deal_ok and pair_ok and nopair_ok and win_ok
	print("[pairs] deal=%s pair=%s nopair=%s win=%s -> %s" % [
		str(deal_ok), str(pair_ok), str(nopair_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
