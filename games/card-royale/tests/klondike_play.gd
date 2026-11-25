extends SceneTree
## Headless playthrough of the interactive Klondike view: stock flip + undo, a legal
## tableau move (auto-flip), and a crafted near-win that auto-completes to a real win.

var _f := 0
var _v: Node

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Klondike.tscn").instantiate()
	root.add_child(_v)

func _clear_all() -> void:
	for id in _v._pile_ids():
		_v.pile(id).cards.clear()

func _place(pile_id: String, card_id: String) -> void:
	var c = _v.find(card_id)
	c.face_up = true
	_v.pile(pile_id).cards.append(c)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	# ---- stock flip + undo ----
	_v.new_game(777)
	var s0: int = _v.pile("stock").size()
	_v.do_stock()
	var flip_ok: bool = _v.pile("stock").size() == s0 - 1 and _v.pile("waste").size() == 1 \
		and _v.pile("waste").top().face_up
	_v.undo()
	var undo_ok: bool = _v.pile("stock").size() == s0 and _v.pile("waste").is_empty()

	# ---- legal tableau move: red 6 onto black 7 ----
	_clear_all()
	_place("t0", "0_7")   # 7♠ (black)
	_place("t1", "1_6")   # 6♥ (red)
	_v._layout(false)
	var did: bool = _v.do_move("t1", 0, "t0")
	var move_ok: bool = did and _v.pile("t0").size() == 2 and _v.pile("t1").is_empty()
	# illegal move rejected: a red 7 cannot land on a red 6
	_place("t2", "2_7")   # 7♦ red
	var bad: bool = _v.do_move("t2", 0, "t0")   # 7♦ onto 6♥ top of t0 -> illegal
	var reject_ok: bool = not bad and _v.pile("t2").size() == 1

	# ---- crafted near-win → auto-complete to a real win ----
	_clear_all()
	for suit in 4:
		for r in range(1, 13):            # A..Q per suit onto its foundation
			_place("f%d" % suit, "%d_%d" % [suit, r])
	for suit in 4:
		_place("t%d" % suit, "%d_13" % suit)   # the four Kings on tableau tops
	_v._layout(false)
	var kings := 0
	for suit in 4:
		if _v.try_auto_foundation("t%d" % suit):
			kings += 1
	var win_ok: bool = kings == 4 and _v.is_won() and _v._won

	var ok: bool = flip_ok and undo_ok and move_ok and reject_ok and win_ok
	print("[play] flip=%s undo=%s move=%s reject=%s win=%s(kings=%d) -> %s" % [
		str(flip_ok), str(undo_ok), str(move_ok), str(reject_ok), str(win_ok), kings,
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
