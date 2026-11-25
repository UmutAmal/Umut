class_name ImpactSpark
extends Node2D
## İsabet kıvılcımı — vuruşun görüldüğünü söyleyen en ucuz geri bildirim.
var _t := 0.0
func _process(dt: float) -> void:
	_t += dt
	queue_redraw()
	if _t > 0.22:
		queue_free()
func _draw() -> void:
	var k: float = 1.0 - _t / 0.22
	for i in 6:
		var a := TAU * float(i) / 6.0 + _t * 6.0
		draw_line(Vector2.ZERO, Vector2(cos(a), sin(a)) * (18.0 * (1.0 - k) + 4.0),
				  Color(1.0, 0.86, 0.4, k), 2.0)
