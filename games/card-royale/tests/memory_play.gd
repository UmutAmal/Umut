extends SceneTree
## Memory Match: 16 cards form 8 pairs; a matched pair sticks, a mismatch flips back; clear
## all pairs to win.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Memory.tscn").instantiate()
	root.add_child(_v)

func _by_id() -> Dictionary:
	var m := {}
	for i in _v._slots.size():
		var idc: String = _v._slots[i]["card"].id()
		if not m.has(idc):
			m[idc] = []
		m[idc].append(i)
	return m

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game(777)
	var byid := _by_id()
	var pairs_ok: bool = byid.size() == 8 and int(_v._slots.size()) == 16
	for k in byid:
		if byid[k].size() != 2:
			pairs_ok = false

	# match a real pair
	var first: Array = byid.values()[0]
	_v.tap(first[0])
	_v.tap(first[1])
	var match_ok: bool = _v._matched == 1 and _v._slots[first[0]]["matched"] and _v._slots[first[1]]["matched"]

	# mismatch: two cards of different ids flip back (busy set, not matched)
	var a: int = byid.values()[1][0]
	var b: int = byid.values()[2][0]
	_v.tap(a)
	_v.tap(b)
	var mismatch_ok: bool = _v._busy and not _v._slots[a]["matched"] and not _v._slots[b]["matched"] and _v._first == -1

	# fresh board, clear every pair → win
	_v.new_game(777)
	var by2 := _by_id()
	for k in by2:
		var pr: Array = by2[k]
		_v.tap(pr[0])
		_v.tap(pr[1])
	var win_ok: bool = _v._matched == 8 and _v._won

	var ok: bool = pairs_ok and match_ok and mismatch_ok and win_ok
	print("[memory] pairs=%s match=%s mismatch=%s win=%s -> %s" % [
		str(pairs_ok), str(match_ok), str(mismatch_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
