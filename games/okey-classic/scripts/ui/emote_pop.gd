class_name EmotePop
extends Control
## Bir oyuncunun üstünde beliren emoji baloncuğu.

var emoji := "👏"
var _t := 0.0
var _font: Font

func start(at: Vector2, e: String, font: Font = null) -> void:
	emoji = e
	_font = font
	size = Vector2(64.0, 64.0)
	position = at - size * 0.5
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(dt: float) -> void:
	_t += dt
	position.y -= dt * 22.0
	modulate.a = clampf(1.0 - (_t - 1.4) / 0.6, 0.0, 1.0)
	queue_redraw()
	if _t > 2.0:
		queue_free()

func _draw() -> void:
	var f: Font = _font if _font else ThemeDB.fallback_font
	var k: float = clampf(_t / 0.22, 0.0, 1.0)
	var r: float = 26.0 * (0.6 + k * 0.4)
	draw_circle(Vector2(32.0, 34.0), r, Color(0, 0, 0, 0.32))
	draw_circle(Vector2(32.0, 32.0), r, Color(0.97, 0.97, 1.0, 0.96))
	draw_string(f, Vector2(32.0 - r * 0.62, 32.0 + r * 0.42), emoji,
				HORIZONTAL_ALIGNMENT_LEFT, -1, int(r * 1.4), Color(0.1, 0.1, 0.12))
