class_name IndicatorStand
extends Control
## GÖSTERGE KAİDESİ — altın çerçeveli küçük sehpa.
## Gösterge masanın en önemli bilgisidir (okeyi o belirler); tek başına ve
## vurgulu durması gerekir, sıradan bir taş gibi değil.

var accent := "#FFD166"

func _draw() -> void:
	var a := Color(accent)
	# gölge
	draw_rect(Rect2(Vector2(3, 6), size), Color(0, 0, 0, 0.32), true)
	# koyu kaide
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.09, 0.07, 0.92), true)
	# altın çerçeve — dışta kalın, içte ince
	draw_rect(Rect2(Vector2.ZERO, size), a.darkened(0.30), false, 3.0)
	draw_rect(Rect2(Vector2(5, 5), size - Vector2(10, 10)), a, false, 1.5)
	# köşe süsleri
	for cx in [8.0, size.x - 8.0]:
		for cy in [8.0, size.y - 8.0]:
			draw_circle(Vector2(cx, cy), 2.6, a)
