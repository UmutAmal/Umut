class_name BarrelArt
extends Node2D
## Varil çizimi — kırmızı gövde, sarı uyarı şeridi.

func _draw() -> void:
	var body := Color("#B03828")
	var band := Color("#F2C230")
	draw_rect(Rect2(Vector2(-13.0, -19.0), Vector2(26.0, 38.0)), body, true)
	draw_rect(Rect2(Vector2(-13.0, -6.0), Vector2(26.0, 7.0)), band, true)
	draw_rect(Rect2(Vector2(-13.0, -19.0), Vector2(26.0, 38.0)), body.darkened(0.45), false, 2.0)
	# tepe halkası
	draw_arc(Vector2(0.0, -19.0), 13.0, PI, TAU, 12, body.lightened(0.25), 2.5)
