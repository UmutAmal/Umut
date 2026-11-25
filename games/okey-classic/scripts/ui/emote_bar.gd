class_name EmoteBar
extends Control
## EMOJİ TEPKİLERİ — masadaki tek "sosyal" katman.
##
## Ticari okey uygulamalarında oyuncular birbirine emoji atar. Bizde rakipler bot,
## ama tek yönlü bile olsa bu katman masayı canlandırır: oyuncu tepki verir, BOTLAR
## DA duruma göre karşılık verir (kaybedince üzgün, kazanınca sevinçli).
##
## Emoji AZ tutulur: altı tane. Ticari uygulamalarda otuz emoji vardır ve hiçbiri
## hatırlanmaz; altı tane hepsi tanınır.

signal picked(emoji: String)

const EMOJIS := ["👏", "😄", "😮", "😅", "🤔", "🔥"]

var accent := "#FFD166"
var _open := false
var _font: Font

func setup(at: Vector2, accent_: String, font: Font = null) -> void:
	accent = accent_
	_font = font
	size = Vector2(52.0, 52.0)
	position = at
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton) or not (e as InputEventMouseButton).pressed:
		return
	var lp: Vector2 = (e as InputEventMouseButton).position
	if not _open:
		_open = true
		size = Vector2(52.0, 52.0 + float(EMOJIS.size()) * 46.0)
		queue_redraw()
		return
	# hangi emojiye basıldı?
	var i := int((lp.y - 52.0) / 46.0)
	if i >= 0 and i < EMOJIS.size():
		picked.emit(EMOJIS[i])
	_open = false
	size = Vector2(52.0, 52.0)
	queue_redraw()

func _draw() -> void:
	var f: Font = _font if _font else ThemeDB.fallback_font
	var a := Color(accent)
	# tetik düğmesi
	draw_circle(Vector2(26.0, 29.0), 24.0, Color(0, 0, 0, 0.34))
	draw_circle(Vector2(26.0, 26.0), 23.0, Color(0.10, 0.14, 0.12, 0.95))
	draw_arc(Vector2(26.0, 26.0), 23.0, 0.0, TAU, 32, Color(a.r, a.g, a.b, 0.55), 2.0)
	draw_string(f, Vector2(12.0, 35.0), "😊", HORIZONTAL_ALIGNMENT_LEFT, -1, 24,
				Color(1, 1, 1, 0.95))
	if not _open:
		return
	for i in EMOJIS.size():
		var y := 52.0 + float(i) * 46.0
		draw_circle(Vector2(26.0, y + 22.0), 20.0, Color(0.10, 0.14, 0.12, 0.95))
		draw_arc(Vector2(26.0, y + 22.0), 20.0, 0.0, TAU, 28, Color(1, 1, 1, 0.16), 1.5)
		draw_string(f, Vector2(13.0, y + 30.0), EMOJIS[i],
					HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1, 0.95))
