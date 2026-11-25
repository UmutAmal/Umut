class_name PickRing
extends Control
## ALINABİLİR TAŞ HALKASI — soldakinin attığı taşı çevreleyen altın halka.
##
## Okeyde YALNIZ soldakinin attığı alınabilir. Yeni oyuncu bunu bilmez ve
## masadaki her taşa dokunmaya çalışır; halka kuralı öğretmeden gösterir.

var accent := "#FFD166"

func _draw() -> void:
	var a := Color(accent)
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(a.r, a.g, a.b, 0.14), true)
	draw_rect(r, a, false, 2.5)
	# köşe çentikleri — "buraya dokun" işareti
	var L := 12.0
	for corner in [Vector2(0, 0), Vector2(size.x, 0), Vector2(0, size.y), size]:
		var sx: float = 1.0 if corner.x == 0.0 else -1.0
		var sy: float = 1.0 if corner.y == 0.0 else -1.0
		draw_line(corner, corner + Vector2(L * sx, 0), a, 4.0)
		draw_line(corner, corner + Vector2(0, L * sy), a, 4.0)
