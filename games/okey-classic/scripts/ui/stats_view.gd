class_name OkeyStatsView
extends Control
## İSTATİSTİK EKRANI — oyuncunun kendi geçmişi ve bir sonraki skin kilidi.

signal closed()

var data: Dictionary = {}
var accent := "#FFD166"
var _font: Font

func setup(d: Dictionary, accent_: String, font: Font = null) -> void:
	data = d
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
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.03, 0.84), true)
	var w: float = minf(size.x * 0.72, 560.0)
	var h: float = minf(size.y * 0.80, 470.0)
	var at := Vector2(size.x * 0.5 - w * 0.5, size.y * 0.5 - h * 0.5)
	var a := Color(accent)
	draw_rect(Rect2(at + Vector2(4, 8), Vector2(w, h)), Color(0, 0, 0, 0.5), true)
	draw_rect(Rect2(at, Vector2(w, h)), Color(0.07, 0.11, 0.09, 0.98), true)
	draw_rect(Rect2(at, Vector2(w, h)), a, false, 2.0)
	var f: Font = _font if _font else ThemeDB.fallback_font
	draw_string(f, at + Vector2(24.0, 46.0), tr("İSTATİSTİK"), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, a)

	var hands := int(data.get("okey_hands", 0))
	var wins := int(data.get("okey_wins", 0))
	var oran: float = 100.0 * float(wins) / float(maxi(hands, 1))
	var best = data.get("okey_best", 9999)
	var mins := int(float(data.get("okey_time_total", 0.0)) / 60.0)
	var satir := [
		[tr("Oynanan el"), str(hands)],
		[tr("Kazanılan el"), "%d  (%%%.0f)" % [wins, oran]],
		[tr("En iyi puan"), "—" if int(best) >= 9999 else str(best)],
		[tr("En uzun seri"), str(int(data.get("okey_streak_best", 0)))],
		[tr("Şu anki seri"), str(int(data.get("okey_streak", 0)))],
		[tr("Çiftten bitirme"), str(int(data.get("okey_pair_wins", 0)))],
		[tr("Masada geçen süre"), tr("%d dk") % mins],
	]
	var y := 100.0
	for r in satir:
		draw_string(f, at + Vector2(28.0, y), String(r[0]),
					HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, 0.72))
		var v := String(r[1])
		var vw := f.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		draw_string(f, at + Vector2(w - 28.0 - vw, y), v,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 0.95))
		y += 40.0
	# SKİN KİLİDİ İLERLEMESİ — "el" sayacının neden önemli olduğu burada görünür.
	# Kilit koşulu görünmezse oyuncu skinleri keyfî sanır.
	var nxt := 0
	var ad := ""
	for t in OkeySkins.TILES:
		if int(t["unlock"]) > hands:
			nxt = int(t["unlock"])
			ad = String(t["ad"])
			break
	if nxt > 0:
		draw_string(f, at + Vector2(28.0, h - 44.0),
					tr("Sonraki taş skini «%s» — %d el sonra") % [ad, nxt - hands],
					HORIZONTAL_ALIGNMENT_LEFT, -1, 16, a)
	draw_string(f, at + Vector2(28.0, h - 18.0), tr("kapatmak için dokun"),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.5))
