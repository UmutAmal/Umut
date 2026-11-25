class_name Board2048
extends RefCounted
## Pure 2048 model — no nodes, fully unit-testable. Grid size is configurable (3/4/5…).
## move() returns an animation plan (slides + merges) so the view can tween tiles.
## Grid is indexed grid[y][x]; cells are Vector2i(x=col, y=row). 0 = empty.

const UNDO_MAX := 8
const BLOCK := -1   # immovable wall cell (ENGELLİ mode)

const LEFT := 0
const RIGHT := 1
const UP := 2
const DOWN := 3

var size := 4
var grid: Array = []
var blockers: Array = []   # Vector2i wall cells, re-applied on every reset
var score := 0
var _rng := RandomNumberGenerator.new()
var _undo: Array = []   # snapshots: {"grid": Array, "score": int}

func _init(board_size := 4, seed_val := 0) -> void:
	size = clampi(board_size, 2, 8)
	if seed_val != 0:
		_rng.seed = seed_val
	else:
		_rng.randomize()
	reset()

func reset() -> void:
	grid = []
	for _y in size:
		var row: Array = []
		row.resize(size)
		row.fill(0)
		grid.append(row)
	for c in blockers:
		grid[c.y][c.x] = BLOCK
	score = 0
	_undo.clear()
	spawn_random()
	spawn_random()

## Set immovable wall cells, then start a fresh board around them.
func setup_blockers(cells: Array) -> void:
	blockers = cells.duplicate()
	reset()

# ---- queries -------------------------------------------------------------

func _empty_cells() -> Array:
	var out: Array = []
	for y in size:
		for x in size:
			if int(grid[y][x]) == 0:
				out.append(Vector2i(x, y))
	return out

func max_tile() -> int:
	var m := 0
	for y in size:
		for x in size:
			m = maxi(m, int(grid[y][x]))
	return m

func has_reached(target: int) -> bool:
	return max_tile() >= target

func can_move() -> bool:
	if not _empty_cells().is_empty():
		return true
	for y in size:
		for x in size:
			var v := int(grid[y][x])
			if v <= 0:   # empty handled above; walls never merge
				continue
			if x + 1 < size and int(grid[y][x + 1]) == v:
				return true
			if y + 1 < size and int(grid[y + 1][x]) == v:
				return true
	return false

func can_undo() -> bool:
	return not _undo.is_empty()

# ---- spawning ------------------------------------------------------------

func spawn_random() -> Dictionary:
	var cells := _empty_cells()
	if cells.is_empty():
		return {}
	var cell: Vector2i = cells[_rng.randi() % cells.size()]
	var val := 4 if _rng.randf() < 0.1 else 2
	grid[cell.y][cell.x] = val
	return {"cell": cell, "value": val}

# ---- movement ------------------------------------------------------------

func _line_cells(dir: int, i: int) -> Array:
	var cells: Array = []
	match dir:
		LEFT:
			for x in size:
				cells.append(Vector2i(x, i))
		RIGHT:
			for x in size:
				cells.append(Vector2i(size - 1 - x, i))
		UP:
			for y in size:
				cells.append(Vector2i(i, y))
		DOWN:
			for y in size:
				cells.append(Vector2i(i, size - 1 - y))
	return cells

func move(dir: int) -> Dictionary:
	if dir < LEFT or dir > DOWN:
		return {"moved": false, "slides": [], "merges": [], "gained": 0}
	var snap := _snapshot()
	var slides: Array = []
	var merges: Array = []
	var gained := 0

	for i in size:
		var cells := _line_cells(dir, i)
		# split the line into segments separated by walls; compress each independently
		var seg: Array = []
		for idx in range(cells.size() + 1):
			var wall: bool = idx < cells.size() and int(grid[cells[idx].y][cells[idx].x]) == BLOCK
			if idx == cells.size() or wall:
				gained += _compress_segment(seg, slides, merges)
				seg = []
			else:
				seg.append(cells[idx])

	var moved: bool = not slides.is_empty() or not merges.is_empty()
	if moved:
		score += gained
		_undo.append(snap)
		if _undo.size() > UNDO_MAX:
			_undo.pop_front()
	return {"moved": moved, "slides": slides, "merges": merges, "gained": gained}

## Compress + merge one wall-free segment toward its front; append slides/merges, return points.
func _compress_segment(seg: Array, slides: Array, merges: Array) -> int:
	if seg.is_empty():
		return 0
	var seq: Array = []
	for cell in seg:
		var v := int(grid[cell.y][cell.x])
		if v > 0:
			seq.append({"v": v, "from": cell})
	var new_vals: Array = []
	new_vals.resize(seg.size())
	new_vals.fill(0)
	var gained := 0
	var write := 0
	var j := 0
	while j < seq.size():
		var dest: Vector2i = seg[write]
		var cur: Dictionary = seq[j]
		if j + 1 < seq.size() and int(seq[j + 1]["v"]) == int(cur["v"]):
			var nv := int(cur["v"]) * 2
			merges.append({"a": cur["from"], "b": seq[j + 1]["from"], "to": dest, "value": nv})
			new_vals[write] = nv
			gained += nv
			j += 2
		else:
			if cur["from"] != dest:
				slides.append({"from": cur["from"], "to": dest, "value": int(cur["v"])})
			new_vals[write] = int(cur["v"])
			j += 1
		write += 1
	for k in seg.size():
		grid[seg[k].y][seg[k].x] = new_vals[k]
	return gained

func undo() -> bool:
	if _undo.is_empty():
		return false
	var snap: Dictionary = _undo.pop_back()
	grid = snap["grid"]
	score = int(snap["score"])
	return true

# ---- persistence ---------------------------------------------------------

func _snapshot() -> Dictionary:
	var g: Array = []
	for y in size:
		var row: Array = []
		for x in size:
			row.append(int(grid[y][x]))
		g.append(row)
	return {"grid": g, "score": score}

func serialize() -> Dictionary:
	return _snapshot()

func load_state(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY or not d.has("grid"):
		return false
	var g = d["grid"]
	if typeof(g) != TYPE_ARRAY or g.size() != size:
		return false
	var ng: Array = []
	for y in size:
		var row = g[y]
		if typeof(row) != TYPE_ARRAY or row.size() != size:
			return false
		var nr: Array = []
		for x in size:
			var cell = row[x]
			# reject a corrupted save (non-scalar / invalid cell) so we fall back to a fresh board instead of crashing
			if typeof(cell) != TYPE_INT and typeof(cell) != TYPE_FLOAT:
				return false
			var iv := int(cell)
			if iv < BLOCK:   # only 0 (empty), -1 (wall), or positive tiles are valid
				return false
			nr.append(iv)
		ng.append(nr)
	grid = ng
	score = int(d.get("score", 0))
	_undo.clear()
	return true
