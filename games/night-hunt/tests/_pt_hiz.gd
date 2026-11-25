extends SceneTree
## GEÇİCİ — fizik karesi başına DUVAR SAATİ maliyeti ve time_scale etkisi.
var _n: Node
var _t0 := 0
var _p0 := 0
var _asama := 0
func _initialize() -> void:
	OS.set_environment("NH_SEED", "7")
	_n = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_n)
	_t0 = Time.get_ticks_msec()
	_p0 = Engine.get_physics_frames()

func _process(_d: float) -> bool:
	var pf := Engine.get_physics_frames() - _p0
	if _asama == 0 and pf >= 300:
		var ms := Time.get_ticks_msec() - _t0
		print("time_scale=1  : 300 fizik karesi %d ms (%.0f kare/sn)" % [ms, 300000.0 / maxf(ms, 1)])
		Engine.time_scale = 8.0
		_t0 = Time.get_ticks_msec()
		_p0 = Engine.get_physics_frames()
		_asama = 1
		return false
	if _asama == 1 and pf >= 300:
		var ms2 := Time.get_ticks_msec() - _t0
		print("time_scale=8  : 300 fizik karesi %d ms (%.0f kare/sn)" % [ms2, 300000.0 / maxf(ms2, 1)])
		Engine.time_scale = 20.0
		_t0 = Time.get_ticks_msec()
		_p0 = Engine.get_physics_frames()
		_asama = 2
		return false
	if _asama == 2 and pf >= 300:
		var ms3 := Time.get_ticks_msec() - _t0
		print("time_scale=20 : 300 fizik karesi %d ms (%.0f kare/sn)" % [ms3, 300000.0 / maxf(ms3, 1)])
		quit(0)
		return true
	return false
