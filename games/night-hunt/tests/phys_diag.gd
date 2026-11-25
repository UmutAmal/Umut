extends SceneTree
var _f := 0
var _b: RigidBody2D
var _y0 := 0.0
func _initialize() -> void:
	var n := Node2D.new()
	root.add_child(n)
	_b = RigidBody2D.new()
	_b.position = Vector2(100, 0)
	var c := CollisionShape2D.new()
	var s := CircleShape2D.new()
	s.radius = 10.0
	c.shape = s
	_b.add_child(c)
	n.add_child(_b)
	_y0 = _b.position.y
func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		print("ağaçta mı: ", _b.is_inside_tree(), "  duraklı mı: ", paused)
		print("fizik FPS: ", Engine.physics_ticks_per_second)
	if _f < 90: return false
	print("serbest düşüş: y %.1f → %.1f  (fark %.1f)" % [_y0, _b.position.y, _b.position.y - _y0])
	print("fizik kareleri: ", Engine.get_physics_frames())
	quit(0)
	return true
