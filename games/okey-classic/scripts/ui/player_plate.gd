class_name PlayerPlate
extends Control
## OYUNCU LEVHASI — rakiplerin masadaki temsili.
##
## REFERANSTAN ALINDI: kullanıcının gönderdiği iki gerçek okey uygulaması ekran
## görüntüsünde rakipler ISTAKA olarak DEĞİL, dikey/yatay isim levhası olarak
## duruyor. Levhada dört şey var ve dördü de işlevsel:
##   1. FOTOĞRAF   — kimin oturduğu (bizde prosedürel portre)
##   2. AD         — dikey levhada 90° döndürülmüş
##   3. SÜRE ÇUBUĞU— sırası gelenin kalan süresi, yeşil dolgu
##   4. PUAN       — 101'de puan sürekli görünür olmalı (amaç puanı düşürmek)
## Sırası gelen levha YEŞİL PARLAMA ile çerçevelenir.
##
## Ben ilk sürümde rakiplere ıstaka çizmiştim; masayı doldurdu ama referansa
## benzemedi ve taş sayısı dışında hiçbir bilgi vermiyordu.

enum Side { LEFT, TOP, RIGHT }

var who := "Bot"
var tone := "#C0392E"
var score := 0
var tiles := 14
var active := false
var progress := 0.0        # 0..1 — sıradaki oyuncunun kalan süresi
var side: int = Side.LEFT
var _font: Font

func setup(at: Vector2, side_: int, who_: String, tone_: String, score_: int,
		tiles_: int, active_: bool, prog: float, font: Font = null) -> void:
	side = side_
	who = who_
	tone = tone_
	score = score_
	tiles = tiles_
	active = active_
	progress = prog
	_font = font
	size = Vector2(72.0, 250.0) if side != Side.TOP else Vector2(280.0, 74.0)
	position = at - size * 0.5
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	# SIRA PARLAMASI — referansta sırası gelen levha yeşil hâleyle çevrili
	if active:
		for i in 5:
			var g := float(i) * 2.6
			draw_rect(Rect2(Vector2(-g, -g), size + Vector2(g * 2.0, g * 2.0)),
					  Color(0.30, 1.0, 0.45, 0.10 - float(i) * 0.017), false, 3.0)
	# gövde: koyu levha
	draw_rect(Rect2(Vector2(2, 4), size), Color(0, 0, 0, 0.35), true)
	draw_rect(r, Color(0.10, 0.11, 0.13, 0.96), true)
	draw_rect(r, Color(1, 1, 1, 0.12) if not active else Color(0.35, 1.0, 0.50, 0.75),
			  false, 2.0)

	var f: Font = _font if _font else ThemeDB.fallback_font
	if side == Side.TOP:
		_portrait(Vector2(38.0, 37.0), 30.0)
		_bar(Rect2(74.0, 42.0, size.x - 88.0, 12.0))
		draw_string(f, Vector2(74.0, 30.0), who, HORIZONTAL_ALIGNMENT_LEFT, -1, 18,
					Color(1, 1, 1, 0.94))
		_badge(Vector2(size.x - 92.0, 54.0), tr("PUAN %d") % score)
	else:
		_portrait(Vector2(size.x * 0.5, 40.0), 26.0)
		# dikey ad — referansta levhada isim 90° döndürülmüş
		draw_set_transform(Vector2(size.x * 0.5 + 9.0, 78.0), PI * 0.5, Vector2.ONE)
		draw_string(f, Vector2.ZERO, who, HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
					Color(1, 1, 1, 0.90))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_bar(Rect2(size.x * 0.5 - 5.0, 78.0, 10.0, size.y - 118.0), true)
		_badge(Vector2(4.0, size.y - 34.0), "%d" % score)

## Prosedürel portre — fotoğraf yerine renk kimlikli silüet.
func _portrait(c: Vector2, rad: float) -> void:
	var col := Color(tone)
	draw_rect(Rect2(c - Vector2(rad, rad), Vector2(rad * 2.0, rad * 2.0)),
			  col.darkened(0.45), true)
	draw_circle(c + Vector2(0.0, -rad * 0.22), rad * 0.36, col.lightened(0.42))
	draw_circle(c + Vector2(0.0, rad * 0.62), rad * 0.60, col.lightened(0.22))
	draw_rect(Rect2(c - Vector2(rad, rad), Vector2(rad * 2.0, rad * 2.0)),
			  Color(1, 1, 1, 0.22), false, 2.0)

## SÜRE ÇUBUĞU — sırası gelende dolu, diğerlerinde sönük.
func _bar(r: Rect2, vertical := false) -> void:
	draw_rect(r, Color(0, 0, 0, 0.55), true)
	var p: float = clampf(progress, 0.0, 1.0) if active else 0.0
	if p > 0.0:
		var fill := Rect2(r.position, Vector2(r.size.x, r.size.y * p) if vertical
						  else Vector2(r.size.x * p, r.size.y))
		draw_rect(fill, Color(0.25, 0.92, 0.42), true)
	draw_rect(r, Color(1, 1, 1, 0.18), false, 1.0)

func _badge(at: Vector2, txt: String) -> void:
	var f: Font = _font if _font else ThemeDB.fallback_font
	var w: float = f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 12.0
	draw_rect(Rect2(at, Vector2(w, 20.0)), Color(0.86, 0.86, 0.88), true)
	draw_string(f, at + Vector2(6.0, 15.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
				Color(0.10, 0.10, 0.12))
