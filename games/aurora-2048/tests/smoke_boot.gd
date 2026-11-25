extends SceneTree
## Aurora 2048 smoke: board model correctness + the scene boots with live tiles.
## Exit 0 = PASS. Run after --import.

var _m: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false

	# ---- board model ----
	var B = load("res://scripts/board.gd")
	var b = B.new(4, 999)
	b.grid = [[2, 2, 0, 0], [4, 0, 4, 0], [0, 0, 0, 0], [8, 8, 8, 8]]
	b.score = 0
	var res = b.move(b.LEFT)
	var move_ok: bool = res["merges"].size() == 4 and int(res["gained"]) == 44 and b.score == 44 \
		and int(b.grid[0][0]) == 4 and int(b.grid[1][0]) == 8 and int(b.grid[3][0]) == 16 and int(b.grid[3][1]) == 16

	b.grid = [[2, 4, 8, 16], [4, 8, 16, 32], [8, 16, 32, 64], [16, 32, 64, 128]]
	var nomove_ok: bool = not bool(b.move(b.LEFT)["moved"]) and not b.can_move()

	b.grid = [[2, 2, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]
	b.score = 0
	b._undo.clear()
	b.move(b.LEFT)
	var undo_ok: bool = b.undo() and int(b.grid[0][0]) == 2 and int(b.grid[0][1]) == 2 and b.score == 0

	b.grid[0][0] = 2048
	var win_ok: bool = b.has_reached(2048) and not b.has_reached(4096)
	var ser = b.serialize()
	var b2 = B.new(4, 1)
	var ser_ok: bool = b2.load_state(ser) and int(b2.grid[0][0]) == 2048

	# ---- board sizes (game modes) ----
	var b3 = B.new(3, 7)
	b3.grid = [[2, 2, 0], [0, 0, 0], [4, 0, 4]]
	b3.score = 0
	b3.move(b3.LEFT)
	var b5 = B.new(5, 3)
	var modes_ok: bool = b3.size == 3 and b3.grid.size() == 3 and b3.grid[0].size() == 3 \
		and int(b3.grid[0][0]) == 4 and int(b3.grid[2][0]) == 8 \
		and b5.size == 5 and b5.grid.size() == 5 and b5.grid[0].size() == 5 \
		and _m.MODES.size() >= 5

	# ---- themes ----
	var T = load("res://scripts/theme.gd")
	var theme_ok: bool = T.count() >= 12 and T.tile(2).has("a") \
		and T.is_unlocked(0, 0) and not T.is_unlocked(3, 0) and T.is_unlocked(3, 1024)

	# ---- daily challenge ----
	var daily_ok: bool = _m._daily_goal().has("target") and _m._daily_goal().has("label") and _m._today_day() > 19000

	# ---- scene boots with tiles ----
	var scene_ok: bool = _m != null and _m._board != null and _m._tiles.size() >= 2 and _m._best >= 0
	var layout_ok: bool = _m._cell > 100.0 and _m._cell < 160.0

	var ok: bool = move_ok and nomove_ok and undo_ok and win_ok and ser_ok and modes_ok and daily_ok and scene_ok and layout_ok and theme_ok
	print("[smoke] move=%s nomove=%s undo=%s win=%s ser=%s modes=%s daily=%s theme=%s scene=%s(tiles=%d cell=%.1f) layout=%s -> %s" % [
		str(move_ok), str(nomove_ok), str(undo_ok), str(win_ok), str(ser_ok), str(modes_ok), str(daily_ok), str(theme_ok),
		str(scene_ok), _m._tiles.size(), _m._cell, str(layout_ok), ("PASS" if ok else "FAIL")])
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
