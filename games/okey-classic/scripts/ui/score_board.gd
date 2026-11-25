class_name OkeyScoreBoard
extends Control
## ÇETELE — el el puan geçmişi.
##
## NEDEN GEREKLİ: okey tek elle oynanmaz, MAÇ oynanır. 101'de eleme puan
## birikimine bağlıdır ve oyuncu "kaç puandayım, kim önde, hangi elde ne oldu"
## sorusuna cevap bulamazsa maçın anlamı kalmaz. Gerçek masada bunun karşılığı
## kâğıda tutulan çeteledir.
##
## Gösterilen: her elin satırı + toplam. 101'de eleme sınırına yaklaşan oyuncu
## KIRMIZI ile işaretlenir — okeyde asıl gerilim oradadır.

signal closed()

var rows: Array = []        # her el: [p0, p1, p2, p3]
var totals: Array = [0, 0, 0, 0]
var names: Array = [tr("SEN"), "Bot 1", "Bot 2", "Bot 3"]
var elimination := 101
var accent := "#FFD166"
var _font: Font

func setup(rows_: Array, totals_: Array, names_: Array, elim: int,
		accent_: String, font: Font = null) -> void:
	rows = rows_
	totals = totals_
	names = names_
	elimination = elim
	accent = accent_
	_font = font
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		closed.emit()
		queue_free()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.03, 0.82), true)
	var w: float = minf(size.x * 0.80, 620.0)
	var h: float = minf(size.y * 0.82, 520.0)
	var at := Vector2(size.x * 0.5 - w * 0.5, size.y * 0.5 - h * 0.5)
	var a := Color(accent)
	draw_rect(Rect2(at + Vector2(4, 8), Vector2(w, h)), Color(0, 0, 0, 0.5), true)
	draw_rect(Rect2(at, Vector2(w, h)), Color(0.07, 0.11, 0.09, 0.98), true)
	draw_rect(Rect2(at, Vector2(w, h)), a, false, 2.0)

	var f: Font = _font if _font else ThemeDB.fallback_font
	draw_string(f, at + Vector2(24.0, 46.0), tr("ÇETELE"), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, a)
	# sütun başlıkları
	var colw: float = (w - 96.0) / 4.0
	for i in 4:
		var nm := String(names[i])
		var nw := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_CENTER, -1, 17).x
		draw_string(f, at + Vector2(72.0 + float(i) * colw + (colw - nw) * 0.5, 84.0),
					nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1, 1, 1, 0.85))
	draw_line(at + Vector2(20.0, 94.0), at + Vector2(w - 20.0, 94.0), Color(1, 1, 1, 0.20), 1.5)

	# son 10 el
	var start: int = maxi(0, rows.size() - 10)
	var y := 120.0
	for r in range(start, rows.size()):
		var row: Array = rows[r]
		draw_string(f, at + Vector2(24.0, y), "%d." % (r + 1),
					HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.55))
		for i in 4:
			var v: int = int(row[i])
			var txt := ("%+d" % v) if v != 0 else "0"
			var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 17).x
			var col := Color(1, 1, 1, 0.88)
			# `txt` her zaman `"%+d"` ile basılıyor (yukarıda), yani
			# artı/eksi işareti durumu renkten bağımsız taşıyor; renk
			# yalnız pekiştirme.
			# renk-denetimi: işaret metinde (%+d)
			if v < 0:
				col = Color("#7DE8A0")      # puan düşmek İYİdir (101'de amaç bu)
			elif v >= 200:
				col = Color("#FF6B57")      # açılmama cezası
			draw_string(f, at + Vector2(72.0 + float(i) * colw + (colw - tw) * 0.5, y),
						txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, col)
		y += 26.0

	# toplam
	draw_line(at + Vector2(20.0, y + 4.0), at + Vector2(w - 20.0, y + 4.0),
			  Color(1, 1, 1, 0.24), 1.5)
	y += 34.0
	draw_string(f, at + Vector2(24.0, y), tr("TOPLAM"), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, a)
	for i in 4:
		var t: int = int(totals[i])
		var txt2 := str(t)
		var tw2 := f.get_string_size(txt2, HORIZONTAL_ALIGNMENT_CENTER, -1, 24).x
		# ELEME SINIRINA YAKLAŞAN KIRMIZI — maçın gerilimi burada
		var col2 := Color("#FFFFFF")
		if t >= elimination:
			col2 = Color("#FF4A3A")
		elif t >= int(float(elimination) * 0.75):
			col2 = Color("#FFA13A")
		draw_string(f, at + Vector2(72.0 + float(i) * colw + (colw - tw2) * 0.5, y),
					txt2, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, col2)
	# eleme bilgisi
	draw_string(f, at + Vector2(24.0, h - 26.0),
				tr("%d puana ulaşan elenir  ·  kapatmak için dokun") % elimination,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.55))
