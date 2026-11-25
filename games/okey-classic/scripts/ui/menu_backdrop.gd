class_name MenuBackdrop
extends Control
## MENÜ ARKA PLANI — masanın kendi dokusu + dekoratif taşlar.
##
## NEDEN: menü düz renk bir zemindi ve oyunla hiçbir bağı yoktu. Menü ile masa
## AYNI MEKÂN gibi okunmalı: aynı ahşap, aynı çuha, aynı altın bant. Ayrıca
## köşelerde dağınık duran birkaç okey taşı "burası bir okey masası" der —
## metin okumadan anlaşılan tek şey budur.

var tone := "#0E3A26"
var felt := "#1E6B45"
var accent := "#FFD166"

func _draw() -> void:
	# ÖLÇÜ VIEWPORT'TAN: `size` çizim anında çapa turuna göre değişebiliyor ve
	# çuha alanı kayıyordu (altın bant yalnız sol üstte görünüyordu). Arka plan
	# tam ekranı kaplayacağı için ölçüsünü doğrudan viewport'tan alır.
	var vp: Vector2 = get_viewport_rect().size
	draw_texture_rect(OkeyTex.wood(Color(tone).lightened(0.20)),
					  Rect2(Vector2.ZERO, vp), true)
	var inner := Rect2(vp * 0.055, vp * 0.89)
	draw_rect(inner.grow(3.0), Color(accent).darkened(0.45), true)
	draw_texture_rect(OkeyTex.felt(Color(felt)), inner, true)
	# merkez aydınlığı
	for i in 10:
		var t := float(i) / 10.0
		draw_circle(vp * 0.5, vp.x * (0.08 + t * 0.32), Color(1, 1, 1, 0.010))
	# DEKORATİF TAŞLAR — kartın SOLUNDA ve SAĞINDA, kartın altında kalmasınlar.
	# İlk sürümde köşelere koydum ve kart hepsini örttü; menü yine çıplak göründü.
	var lx: float = vp.x * 0.14
	var rx: float = vp.x * 0.86
	var spots := [Vector2(lx, vp.y * 0.26), Vector2(lx - 30.0, vp.y * 0.52),
				  Vector2(lx + 16.0, vp.y * 0.76), Vector2(rx, vp.y * 0.24),
				  Vector2(rx + 26.0, vp.y * 0.50), Vector2(rx - 18.0, vp.y * 0.78)]
	var rots := [-0.20, 0.26, -0.12, 0.22, -0.28, 0.16]
	var cols := ["#A87F17", "#2E6BC0", "#C0392E", "#22262E", "#A87F17", "#2E6BC0"]
	var nums := ["7", "13", "★", "4", "11", "9"]
	for i in spots.size():
		_ghost_tile(spots[i], rots[i], Color(cols[i]), nums[i])

## Arka planda duran soluk taş — dikkat çekmemeli, mekânı anlatmalı.
func _ghost_tile(at: Vector2, rot: float, num_col: Color, num: String) -> void:
	var w := 68.0
	var h := 96.0
	var pts := PackedVector2Array()
	for p in [Vector2(-w, -h), Vector2(w, -h), Vector2(w, h), Vector2(-w, h)]:
		pts.append(at + p.rotated(rot) * 0.5)
	# gölge
	var sh := PackedVector2Array()
	for p in pts:
		sh.append(p + Vector2(3, 5))
	draw_colored_polygon(sh, Color(0, 0, 0, 0.16))
	# gövde: fildişi ama soluk — dikkat çekmemeli, mekânı anlatmalı
	draw_colored_polygon(pts, Color(0.95, 0.92, 0.85, 0.20))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(1, 1, 1, 0.16), 2.0)
	var f: Font = ThemeDB.fallback_font
	var tw: float = f.get_string_size(num, HORIZONTAL_ALIGNMENT_CENTER, -1, 34).x
	draw_string(f, at + Vector2(-tw * 0.5, 12.0), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 34,
				Color(num_col.r, num_col.g, num_col.b, 0.34))
