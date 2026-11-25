extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_v = load("res://scenes/KuleTirmanisi.tscn").instantiate()
	root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	return _f >= 30
