extends SceneTree
## TEŞHİS KOŞUSU (test değil): 320 parkurun HEPSİNİ dener, ilk hatada durmaz.
## Amaç, üreticideki DESENİ görmek. Tek tek hata avlamak her turda 20 dakikalık
## Godot koşusu demekti; bu koşu bir kerede tüm hataları listeler.
var _m: Node
var course := -1
var t := 0.0
var _last_fails := 0
var _fall_x := 0.0
var _hatalar: Array = []
var _dusme: Array = []

func _initialize() -> void:
	var d := DirAccess.open("user://")
	if d:
		for f in d.get_files():
			if f.ends_with(".save"):
				d.remove(f)
	Engine.time_scale = 3.0
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _start(i: int) -> void:
	var bus: Node = root.get_node("/root/SaveBus")
	bus.set_value("course_unlocked", 9)
	_m._load_course(i)
	_m.state = "run"
	_m.player.running = true
	course = i
	t = 0.0
	_last_fails = 0
	_dusme = []

func _on_pad(x: float) -> bool:
	for row in _m.plats:
		if row.size() == 4 and typeof(row[3]) == TYPE_STRING and String(row[3]) == "b":
			if x >= float(row[0]) and x <= float(row[0]) + float(row[2]):
				return true
	return false

func _ground_at(x: float) -> bool:
	for row in _m.plats:
		if row.size() < 6 and x >= float(row[0]) and x <= float(row[0]) + float(row[2]):
			return true
	var k := 0
	for row in _m.plats:
		if row.size() >= 6:
			if k >= _m._movers.size():
				break
			var mv: Dictionary = _m._movers[k]
			var body: Node3D = mv["body"]
			var w := float(row[2])
			var cx := body.position.x
			if x >= cx - w * 0.5 and x <= cx + w * 0.5:
				return true
			k += 1
	return false

func _sonraki() -> void:
	if course + 1 >= _m.COURSES.size():
		_rapor()
		return
	_start(course + 1)

func _rapor() -> void:
	print("\n===== TEŞHİS ÖZETİ =====")
	print("başarısız parkur: %d / %d" % [_hatalar.size(), _m.COURSES.size()])
	for h in _hatalar:
		print(h)
	quit(0)

func _process(delta: float) -> bool:
	if _m == null or _m.player == null:
		return false
	if course == -1:
		_start(0)
		return false
	t += delta
	var p = _m.player
	if _m.fails > _last_fails:
		_last_fails = _m.fails
		_dusme.append(snappedf(_fall_x, 0.1))
	if p.global_position.y > -1.0:
		_fall_x = p.global_position.x
	if _m.state == "done":
		_sonraki()
		return false
	if t > 150.0 or _m.fails > 12:
		# hangi boşlukta öldüğünü de yaz — desen orada görünüyor
		var yer := "?"
		var pl: Array = _m.plats
		var fx: float = _dusme[-1] if _dusme.size() > 0 else _fall_x
		for j in range(pl.size()):
			var a: Array = pl[j]
			var sol := float(a[0])
			var sag := sol + float(a[2])
			if fx >= sol and fx <= sag:
				yer = "platform %d [%.1f-%.1f] ÜSTÜNDE" % [j, sol, sag]
				break
			if j + 1 < pl.size() and fx > sag and fx < float(pl[j + 1][0]):
				yer = "boşluk %d→%d (%.1f-%.1f, %.2f m, Δy %+.2f, a=%s, ag=%.1f)" % [
					j, j + 1, sag, float(pl[j + 1][0]),
					float(pl[j + 1][0]) - sag,
					float(pl[j + 1][1]) - float(a[1]),
					("normal" if a.size() < 4 else str(a[3])),
					float(a[2])]
				break
		_hatalar.append("  parkur %-3d %-22s düşüş x=%.1f · %s · sandık %s" % [
			course, String(_m.COURSES[course]["ad"]).substr(0, 22), fx, yer,
			str(_m.crates_x)])
		_sonraki()
		return false
	var px: float = p.global_position.x
	var need := false
	if p.is_on_floor():
		for cx in _m.crates_x:
			var d2 := float(cx) - px
			if d2 > 0.4 and d2 < 2.1:
				need = true
	if not _ground_at(px + 1.6) and _ground_at(px + 0.4):
		need = true
	if _on_pad(px):
		need = false
	if need:
		p.jump_pressed()
	return false
