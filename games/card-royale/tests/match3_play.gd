extends SceneTree

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Match3.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game()
	var full: bool = _v._grid.size() == 6 * 8
	var quiet: bool = _v._find_matches().is_empty()   # no matches on a fresh board
	var deal_ok: bool = full and quiet

	# force a horizontal three-in-a-row → detected + resolved (board refills, score up)
	_v._grid[0] = 3
	_v._grid[1] = 3
	_v._grid[2] = 3
	var found_ok: bool = _v._find_matches().size() >= 3
	var s0: int = _v._score
	var cleared: int = _v._resolve()
	var no_holes := true
	for x in _v._grid:
		if int(x) == -1:
			no_holes = false
	var resolve_ok: bool = cleared >= 3 and _v._score > s0 and no_holes and _v._find_matches().is_empty()

	var ok: bool = deal_ok and found_ok and resolve_ok
	print("[match3] deal=%s found=%s resolve=%s(cleared=%d) -> %s" % [
		str(deal_ok), str(found_ok), str(resolve_ok), cleared, ("PASS" if ok else "FAIL")])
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
