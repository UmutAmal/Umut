class_name MeldArea
extends Control
## 101 PER ALANI — açılan serilerin serildiği kafes.
##
## Referans 101 ekranında masanın ortası ızgara desenlidir ve açılan perler oraya
## dizilir. Alan BOŞKEN DE çizilir: oyuncuya hedefi gösterir. Normal Okey'de açma
## mekaniği olmadığı için bu alan hiç oluşturulmaz.

var accent := "#FFD166"
var melds: Array = []
var seat := 0
var tile_skin: Dictionary = {}
var indicator: OkeyTile
var font: Font

const SLOT_W := 44.0
const SLOT_H := 60.0

func _draw() -> void:
	# kafes zemini — çuhadan biraz koyu, ince ızgara
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.16), true)
	var a := Color(accent)
	draw_rect(Rect2(Vector2.ZERO, size), Color(a.r, a.g, a.b, 0.30), false, 2.0)
	var cols: int = int(size.x / SLOT_W)
	var rows: int = int(size.y / SLOT_H)
	for r in rows:
		for c in cols:
			draw_rect(Rect2(Vector2(float(c) * SLOT_W + 2.0, float(r) * SLOT_H + 2.0),
							Vector2(SLOT_W - 4.0, SLOT_H - 4.0)),
					  Color(1, 1, 1, 0.055), false, 1.0)
	# açılan perler — sahibinin rengiyle etiketli sıralar
	var y := 6.0
	for i in 4:
		var p: int = (seat + i) % 4
		var groups: Array = melds[p] if p < melds.size() else []
		if groups.is_empty():
			continue
		var x := 8.0
		for g in groups:
			for t in g:
				var tv := TileView.new()
				tv.setup(t, tile_skin, indicator, font)
				tv.scale = Vector2(0.62, 0.62)
				tv.position = Vector2(x, y)
				tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
				add_child(tv)
				x += TileView.W * 0.62 + 2.0
			x += 10.0                     # perler arası boşluk
		y += SLOT_H
