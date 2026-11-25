extends Node3D
class_name HazardActor
## A sweeping arena hazard that damages the player on contact.
## Kind/tint come from the arena's hazard string; motion is a simple X sweep for now.

@export var tint := Color("#FF6B57")
@export var span := 9.0
@export var sweep_speed := 1.4
@export var damage := 1

var _t := 0.0
var _cd := 0.0
var _base := Vector3.ZERO
var _player: Node3D

func _ready() -> void:
	add_to_group("hazard")
	_base = position
	var m := get_node_or_null("Mesh") as MeshInstance3D
	if m:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.emission_enabled = true
		mat.emission = tint
		mat.emission_energy_multiplier = 0.5
		m.set_surface_override_material(0, mat)

func _process(delta: float) -> void:
	_t += delta
	position.x = _base.x + sin(_t * sweep_speed) * span
	if _cd > 0.0:
		_cd -= delta
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
	if _player and global_position.distance_to(_player.global_position) < 1.7 and _cd <= 0.0:
		if _player.has_method("take_damage"):
			_player.take_damage(damage)
			_cd = 0.8
			get_tree().call_group("camera_rig", "shake", 0.25)
