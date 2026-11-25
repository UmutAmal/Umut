class_name RackFrame
extends Control
## ISTAKA — referanstaki gerçek ahşap ıstaka.
##
## Referans uygulamalarda ıstaka düz bir çıta DEĞİL: turuncu-tan renkli, damarlı
## AHŞAP bir gövde, köşelerinde METAL KÖŞEBENTLER, iki kat arasında ayırıcı çıta ve
## önde taşları tutan bir DUDAK var. Benim düz renkli çıtam bu yüzden "oyuncak"
## görünüyordu.

var tone := "#0E3A26"
var accent := "#FFD166"

const WOOD := "#B8763A"        # referanstaki turuncu-tan ahşap
const WOOD_DARK := "#6E421D"
const METAL := "#8A8F98"

func _draw() -> void:
	var w := size.x
	var h := size.y
	# düşen gölge
	draw_rect(Rect2(Vector2(4, 8), size), Color(0, 0, 0, 0.42), true)
	# ahşap gövde
	draw_texture_rect(OkeyTex.wood(Color(WOOD)), Rect2(Vector2.ZERO, size), true)
	# üst pah (ışık) ve alt gölge — kalınlık hissi
	draw_rect(Rect2(Vector2.ZERO, Vector2(w, 5.0)), Color(WOOD).lightened(0.34), true)
	draw_rect(Rect2(Vector2(0, h - 7.0), Vector2(w, 7.0)), Color(WOOD_DARK), true)
	# İKİ KAT ARASI AYIRICI ÇITA
	var mid := h * 0.5
	draw_rect(Rect2(Vector2(0, mid - 3.0), Vector2(w, 6.0)), Color(WOOD_DARK).lightened(0.10), true)
	draw_rect(Rect2(Vector2(0, mid - 3.0), Vector2(w, 2.0)), Color(WOOD).lightened(0.22), true)
	# ÖN DUDAK — taşların kaymasını engelleyen çıkıntı
	draw_rect(Rect2(Vector2(0, h - 14.0), Vector2(w, 8.0)), Color(WOOD).lightened(0.16), true)
	# METAL KÖŞEBENTLER — referansta ıstakanın dört köşesinde koyu metal parçalar
	var bw := 16.0
	for cx in [0.0, w - bw]:
		for cy in [0.0, h - 26.0]:
			var r := Rect2(Vector2(cx, cy), Vector2(bw, 26.0))
			draw_rect(r, Color(METAL).darkened(0.35), true)
			draw_rect(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)),
					  Color(METAL), true)
			draw_circle(r.get_center(), 2.6, Color(METAL).darkened(0.55))
