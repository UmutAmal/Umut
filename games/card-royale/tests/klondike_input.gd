extends SceneTree
## Proves the full touch pipeline (hit-test → pick → begin drag → move → drop) by feeding
## synthetic InputEventScreenTouch/Drag through the view — the one path headless logic tests
## skip. Drags a 6♥ from one column onto a 7♠ in another and asserts the model committed.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Klondike.tscn").instantiate()
	root.add_child(_v)

func _touch(pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.pressed = pressed
	e.position = pos
	_v._input(e)

func _drag(pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = pos
	_v._input(e)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	# clean crafted board: 7♠ alone on t0, 6♥ alone on t1
	_v.new_game(777, false)
	for id in _v._pile_ids():
		_v.pile(id).cards.clear()
	var seven: PlayingCard = _v.find("0_7")
	seven.face_up = true
	_v.pile("t0").cards.append(seven)
	var six: PlayingCard = _v.find("1_6")
	six.face_up = true
	_v.pile("t1").cards.append(six)
	_v._layout(false)

	var half := Vector2(_v.CW, _v.CH) * 0.5
	var p_six: Vector2 = _v._card_pos("t1", 0) + half
	var p_seven: Vector2 = _v._card_pos("t0", 0) + half

	# press on the 6♥, drag past the 8px threshold, move onto the 7♠ column, release
	_touch(p_six, true)
	_drag(p_six + Vector2(24, 6))
	_drag((p_six + p_seven) * 0.5)
	_drag(p_seven)
	_touch(p_seven, false)

	var moved_ok: bool = _v.pile("t0").size() == 2 and _v.pile("t1").is_empty() \
		and _v.pile("t0").top().id() == "1_6"

	# a drag that drops on empty felt must snap back (no move)
	_v.pile("t0").cards.pop_back()   # 7♠ alone again on t0
	_v.pile("t1").cards.append(six)
	six.face_up = true
	_v._layout(false)
	_touch(_v._card_pos("t1", 0) + half, true)
	_drag(_v._card_pos("t1", 0) + half + Vector2(24, 0))
	_drag(Vector2(360, 900))               # empty felt
	_touch(Vector2(360, 900), false)
	var snapback_ok: bool = _v.pile("t1").size() == 1 and _v.pile("t0").size() == 1

	var ok: bool = moved_ok and snapback_ok
	print("[input] drag_move=%s snapback=%s -> %s" % [str(moved_ok), str(snapback_ok), ("PASS" if ok else "FAIL")])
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
