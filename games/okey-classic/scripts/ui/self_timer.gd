class_name SelfTimer
extends Control
## Oyuncunun kendi süre şeridi — ıstakanın üstünde.
## Son 5 saniyede kırmızıya döner ve nabız atar; süre baskısı hissedilmeli.

var progress := 1.0
var accent := "#FFD166"

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.45), true)
	var p: float = clampf(progress, 0.0, 1.0)
	var col := Color(accent)
	if p < 0.25:
		# SON ÇEYREK KIRMIZI: sayı okumadan "acele et" der
		col = Color("#FF5C4A")
	elif p < 0.5:
		col = Color("#FFA13A")
	draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * p, size.y)), col, true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.16), false, 1.0)
