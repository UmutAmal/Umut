extends SceneTree
var _n: Node
var _t0 := 0
func _initialize() -> void:
	OS.set_environment("NH_SEED", "7")
	_n = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_n)
	_t0 = Time.get_ticks_msec()

func _process(_d: float) -> bool:
	if Engine.get_physics_frames() >= 600:
		print("600 fizik karesi: %d ms" % (Time.get_ticks_msec() - _t0))
		quit(0)
		return true
	return false
