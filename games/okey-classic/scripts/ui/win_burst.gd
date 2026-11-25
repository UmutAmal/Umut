class_name WinBurst
extends Control
## KAZANMA KUTLAMASI — konfeti + altın patlama + "OKEY!" yazısı.
##
## Referans uygulamalarda el bitince ekran kutlar; bende hiçbir şey olmuyordu, oyun
## sessizce duruyordu. Kazanma anı oyunun DUYGUSAL zirvesidir ve bir oyuncunun
## uygulamayı tekrar açma sebebi odur.
##
## Konfeti prosedürel: 90 parça, her biri kendi rengi/hızı/dönüşüyle. Parçacık
## sistemi yerine el yordamı çizim, çünkü Control katmanında kalması gerekiyor
## (HUD'un üstünde) ve 90 dikdörtgen çizmek bedava.

const COUNT := 90

var _t := 0.0
var _pieces: Array = []
var _title := "OKEY!"
var _sub := ""
var _font: Font
var _accent := Color("#FFD166")

func start(title: String, sub: String, accent: String, font: Font = null) -> void:
	_title = title
	_sub = sub
	_accent = Color(accent)
	_font = font
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var cols := ["#FFD166", "#FF6B57", "#57E3FF", "#B8FF65", "#FF8AD8", "#FFFFFF"]
	for i in COUNT:
		_pieces.append({
			"p": Vector2(rng.randf_range(0.0, size.x), rng.randf_range(-size.y * 0.5, 0.0)),
			"v": Vector2(rng.randf_range(-40.0, 40.0), rng.randf_range(180.0, 420.0)),
			"r": rng.randf_range(0.0, TAU),
			"w": rng.randf_range(4.0, 5.0) * rng.randf_range(1.4, 2.6),
			"h": rng.randf_range(7.0, 13.0),
			"c": Color(cols[rng.randi() % cols.size()]),
			"s": rng.randf_range(4.0, 9.0),
		})
	set_process(true)

func _process(dt: float) -> void:
	_t += dt
	for pc in _pieces:
		pc["p"] += pc["v"] * dt
		pc["r"] += pc["s"] * dt
		pc["v"].y += 90.0 * dt          # yerçekimi
	queue_redraw()
	if _t > 5.0:
		queue_free()

func _draw() -> void:
	# ALTIN PATLAMA — merkezden dışa açılan halka, ilk 0.8 sn
	if _t < 0.9:
		var k: float = _t / 0.9
		var r: float = size.x * 0.10 + k * size.x * 0.55
		draw_arc(size * 0.5, r, 0.0, TAU, 64,
				 Color(_accent.r, _accent.g, _accent.b, (1.0 - k) * 0.7), 10.0 * (1.0 - k))
	# konfeti
	for pc in _pieces:
		var p: Vector2 = pc["p"]
		if p.y > size.y + 30.0:
			continue
		var w: float = pc["w"]
		var h: float = pc["h"]
		var rot: float = pc["r"]
		var pts := PackedVector2Array()
		for q in [Vector2(-w, -h), Vector2(w, -h), Vector2(w, h), Vector2(-w, h)]:
			pts.append(p + q.rotated(rot) * 0.5)
		draw_colored_polygon(pts, pc["c"])
	# BAŞLIK — geriye yaylanan ölçekle girer
	var f: Font = _font if _font else ThemeDB.fallback_font
	var k2: float = clampf(_t / 0.45, 0.0, 1.0)
	var sc: float = 1.0 + (1.0 - k2) * 0.6
	var fs := int(76.0 * sc)
	var tw := f.get_string_size(_title, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
	var at := Vector2(size.x * 0.5 - tw * 0.5, size.y * 0.42)
	for d in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3)]:
		draw_string(f, at + d, _title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.10, 0.06, 0.02))
	draw_string(f, at, _title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, _accent)
	if _sub != "":
		var sw := f.get_string_size(_sub, HORIZONTAL_ALIGNMENT_CENTER, -1, 26).x
		draw_string(f, Vector2(size.x * 0.5 - sw * 0.5, size.y * 0.42 + 44.0), _sub,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1, 1, 1, 0.92))
