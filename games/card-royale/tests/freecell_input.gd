extends SceneTree
## FreeCell touch pipeline: drag a card onto a tableau build, and drag a card into a free
## cell — via synthetic InputEventScreenTouch/Drag through the view's _input.

var _v: Node
var _f := 0

func _touch(pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.pressed = pressed
	e.position = pos
	_v._input(e)

func _drag(pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = pos
	_v._input(e)

func _do_drag(fromv: Vector2, tov: Vector2) -> void:
	_touch(fromv, true)
	_drag(fromv + Vector2(24, 4))
	_drag((fromv + tov) * 0.5)
	_drag(tov)
	_touch(tov, false)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/FreeCell.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	_v.new_game(999, false)
	for id in _v._pile_ids():
		_v.pile(id).cards.clear()
	var seven = _v.find("0_7"); seven.face_up = true
	_v.pile("t0").cards.append(seven)
	var six = _v.find("1_6"); six.face_up = true
	_v.pile("t1").cards.append(six)
	_v._layout(false)
	var half := Vector2(_v.CW, _v.CH) * 0.5

	# drag 6♥ (t1) onto 7♠ (t0)
	_do_drag(_v._card_pos("t1", 0) + half, _v._card_pos("t0", 0) + half)
	var build_ok: bool = _v.pile("t0").size() == 2 and _v.pile("t1").is_empty()

	# drag the 6♥ (now top of t0) into free cell c0
	_do_drag(_v._card_pos("t0", 1) + half, _v._card_pos("c0", 0) + half)
	var cell_ok: bool = _v.pile("c0").size() == 1 and _v.pile("t0").size() == 1

	var ok: bool = build_ok and cell_ok
	print("[fcinput] build=%s cell=%s -> %s" % [str(build_ok), str(cell_ok), ("PASS" if ok else "FAIL")])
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
