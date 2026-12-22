extends Control
class_name BiboVirtualJoystick
## On-screen thumbstick. Drag inside it to steer Bibo. Works with touch and mouse.
## Exposes get_axis() -> Vector2 in [-1,1]; x = right, y = down(screen) = toward camera.

@export var max_radius := 90.0

var value := Vector2.ZERO
var _active := false

func _ready() -> void:
	add_to_group("joystick")
	custom_minimum_size = Vector2(240.0, 240.0)
	size = Vector2(240.0, 240.0)
	mouse_filter = Control.MOUSE_FILTER_STOP

func get_axis() -> Vector2:
	return value

func _draw() -> void:
	var c := size * 0.5
	draw_circle(c, max_radius, Color(1, 1, 1, 0.08))
	draw_arc(c, max_radius, 0.0, TAU, 48, Color("#57E3FF"), 4.0, true)
	draw_circle(c + value * max_radius, 34.0, Color("#FF6B57"))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.pressed:
			_active = true
			_update(event.position)
		else:
			_active = false
			value = Vector2.ZERO
			queue_redraw()
	elif _active and (event is InputEventScreenDrag or event is InputEventMouseMotion):
		_update(event.position)

func _update(pos: Vector2) -> void:
	var off := pos - size * 0.5
	if off.length() > max_radius:
		off = off.normalized() * max_radius
	value = off / max_radius
	queue_redraw()
