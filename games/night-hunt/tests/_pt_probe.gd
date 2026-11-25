extends SceneTree
## GEÇİCİ TEŞHİS — ragdoll Node2D konumu ile gövde konumu ayrışıyor mu?
var _n: Node
var _f := 0
func _initialize() -> void:
	OS.set_environment("NH_SEED", "7")
	_n = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_n)

func _process(_d: float) -> bool:
	_f += 1
	if _f % 400 != 0:
		return false
	var es: Array = _n.get("enemies")
	if es.is_empty():
		return false
	var e = es[0]
	print("f=%d oyuncu.x=%.0f can=%.1f | dusman node.x=%.0f govde.x=%.0f"
		% [_f, _n.player.global_position.x, _n.player.health,
		   e.global_position.x, e.torso_position().x])
	if _f >= 2600:
		quit(0)
		return true
	return false
