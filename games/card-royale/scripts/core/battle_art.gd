class_name BattleArt
extends RefCounted
## Görüntüsüz PREMIUM savaş-kartı/jeton çizimi. Gradyan gövde, yumuşak gölge, nadirlik
## glow'u, kabartma kenar, cam parlaması, derinlikli (gölge+ana+parlama) ikonlar, cam can
## barı. Hedef: bibo (Fable) 3A çıtası. CardArt stiliyle uyumlu, sıfır asset.

const FRAME := Color("#1B2430")
const CREAM := Color("#F4ECD8")
const INK := Color("#161B22")
const GOLD := Color("#FFD166")

static func _font() -> Font:
	if ResourceLoader.exists("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf"):
		return load("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf")
	return ThemeDB.fallback_font

# ---- düşük seviye görsel yardımcılar ----
static func _rrect(cv: CanvasItem, r: Rect2, rad: float, col: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(rad))
	cv.draw_style_box(sb, r)

static func _rrect_line(cv: CanvasItem, r: Rect2, rad: float, col: Color, wd: float) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.set_corner_radius_all(int(rad))
	sb.border_color = col
	sb.set_border_width_all(int(wd))
	cv.draw_style_box(sb, r)

## Dikey gradyan dolgu (köşeler alttaki yuvarlak çerçeveden okunur).
static func _grad(cv: CanvasItem, r: Rect2, top: Color, bot: Color) -> void:
	var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	cv.draw_polygon(pts, PackedColorArray([top, top, bot, bot]))

## Yumuşak dış glow (nadirlik/seçim). Büyüyen yarı-saydam katmanlar.
static func _glow(cv: CanvasItem, r: Rect2, rad: float, col: Color, layers := 5) -> void:
	for i in layers:
		var e := float(i + 1) * 3.4
		var a := 0.16 * float(layers - i) / float(layers)
		_rrect(cv, r.grow(e), rad + e, Color(col.r, col.g, col.b, a))

## Üst cam parlaması (kartın üst yarısına ince beyaz jel).
static func _gloss(cv: CanvasItem, r: Rect2, rad: float) -> void:
	var hr := Rect2(r.position + Vector2(2, 2), Vector2(r.size.x - 4, r.size.y * 0.42))
	_grad(cv, hr, Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.0))

# ---- ana kart ----
## def: {title, icon, cost(-1 gizli), lines:[{icon,val}], color, rare(0-2), dim, sel}
static func draw_card(cv: CanvasItem, w: float, h: float, def: Dictionary) -> void:
	var accent := Color(String(def.get("color", "#6C7A89")))
	var rare: int = int(def.get("rare", 0))
	var dim: bool = bool(def.get("dim", false))
	var sel: bool = bool(def.get("sel", false))
	var f := _font()
	var full := Rect2(0, 0, w, h)
	# gölge (iki katman)
	_rrect(cv, Rect2(4, 6, w, h), 15, Color(0, 0, 0, 0.28))
	_rrect(cv, Rect2(2, 3, w, h), 15, Color(0, 0, 0, 0.22))
	# nadirlik / seçim glow'u
	if sel:
		_glow(cv, full, 15, GOLD, 6)
	elif rare >= 1:
		_glow(cv, full, 15, [accent, Color("#5DADE2"), GOLD][clampi(rare, 0, 2)], 4)
	# dış çerçeve (metalik gradyan)
	var border: Color = [Color("#48566A"), Color("#5DADE2"), GOLD][clampi(rare, 0, 2)]
	_rrect(cv, full, 15, border.darkened(0.25))
	_grad(cv, Rect2(1, 1, w - 2, h - 2), border.lightened(0.12), border.darkened(0.35))
	# iç gövde (koyu gradyan)
	var body := Rect2(4, 4, w - 8, h - 8)
	_rrect(cv, body, 12, FRAME)
	_grad(cv, Rect2(6, 6, w - 12, h - 12), FRAME.lightened(0.10), Color("#0E141B"))
	# üst bant (tema)
	var band := Rect2(8, 8, w - 16, h * 0.185)
	_rrect(cv, band, 8, accent.darkened(0.1))
	_grad(cv, band.grow(-1), accent.lightened(0.18), accent.darkened(0.18))
	# sanat penceresi
	var art := Rect2(8, band.end.y + 3, w - 16, h * 0.42)
	_rrect(cv, art, 8, accent.darkened(0.62).lerp(FRAME, 0.35))
	_grad(cv, art.grow(-2), accent.darkened(0.42), Color("#0C1219"))
	# sanat arkası ışıltısı (radyal his: azalan halkalar)
	var ac := art.get_center()
	for i in 4:
		cv.draw_circle(ac, minf(art.size.x, art.size.y) * (0.46 - i * 0.09), Color(accent.r, accent.g, accent.b, 0.06))
	# büyük ikon (derinlikli)
	draw_icon3(cv, ac, minf(art.size.x, art.size.y) * 0.34, String(def.get("icon", "star")), accent)
	_rrect_line(cv, art, 8, Color(1, 1, 1, 0.08), 1.0)
	# başlık (gölgeli)
	# ── BAŞLIK ÇİZİM ANINDA ÇEVRİLİR ───────────────────────────────────────
	# Kart adları (`"name"` alanı) 14 oyun dosyasında Türkçe tanımlı ve buraya
	# `title` olarak geliyordu; `draw_string` ham basıyordu. Sözlükte ZATEN
	# çevirisi olan 41 ad bile hiç çevrilmiyordu — çünkü çeviri yolu yoktu.
	# Burası tüm kart sanatının tek geçiş noktası: bir düzeltme 40+ oyunu kapsar.
	#
	# STATİK BAĞLAMDA `tr()` YOK; `TranslationServer` aynı işi yapar
	# (`tr()` zaten onun sarmalayıcısıdır) — bkz. okey `variants.gd` notu.
	var title := TranslationServer.translate(String(def.get("title", "")))
	var ty := band.position.y + band.size.y * 0.74
	cv.draw_string(f, Vector2(9, ty + 1.5), title, HORIZONTAL_ALIGNMENT_CENTER, w - 18, int(h * 0.088), Color(0, 0, 0, 0.5))
	cv.draw_string(f, Vector2(8, ty), title, HORIZONTAL_ALIGNMENT_CENTER, w - 18, int(h * 0.088), CREAM)
	# efekt rozetleri
	var lines: Array = def.get("lines", [])
	var by := art.end.y + 7
	for ln in lines:
		_badge(cv, Vector2(11, by), w - 22, h * 0.112, String(ln.get("icon", "")), String(ln.get("val", "")), f)
		by += h * 0.128
	# cam parlaması
	_gloss(cv, body, 12)
	# maliyet mücevheri
	var cost: int = int(def.get("cost", -1))
	if cost >= 0:
		_gem(cv, Vector2(w - 15, 15), 15.0, accent, str(cost), f)
	# kaplamalar
	if sel:
		_rrect_line(cv, full, 15, GOLD, 4.0)
	if dim:
		_rrect(cv, body, 12, Color(0.04, 0.05, 0.08, 0.6))

## Maliyet/enerji mücevheri (rim + iç gölge + cam noktası).
static func _gem(cv: CanvasItem, c: Vector2, r: float, col: Color, txt: String, f: Font) -> void:
	cv.draw_circle(c + Vector2(0, 1.5), r + 1.5, Color(0, 0, 0, 0.4))
	cv.draw_circle(c, r, Color("#0E1620"))
	cv.draw_circle(c, r - 2.0, col.darkened(0.1))
	cv.draw_circle(c, r - 2.0, Color(0, 0, 0, 0))
	for i in 3:
		cv.draw_circle(c + Vector2(0, r * 0.12 * i), (r - 2.0) * (1.0 - i * 0.16), col.lightened(0.06 * i))
	cv.draw_circle(c + Vector2(-r * 0.28, -r * 0.34), r * 0.28, Color(1, 1, 1, 0.55))
	cv.draw_string(f, Vector2(c.x - r, c.y + r * 0.5), txt, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, int(r * 1.5), INK)

# ---- jeton (düşman/minion/kule) ----
## def: {title, icon, color, hp, max, atk(-1 gizle), sub, sel, dead}
static func draw_token(cv: CanvasItem, w: float, h: float, def: Dictionary) -> void:
	var accent := Color(String(def.get("color", "#7B241C")))
	var f := _font()
	var dead: bool = bool(def.get("dead", false))
	var sel: bool = bool(def.get("sel", false))
	var full := Rect2(0, 0, w, h)
	_rrect(cv, Rect2(2, 4, w, h), 13, Color(0, 0, 0, 0.28))
	if sel and not dead:
		_glow(cv, full, 13, GOLD, 5)
	# çerçeve + gradyan gövde
	_rrect(cv, full, 13, (accent.darkened(0.3) if not dead else Color("#2C3844")))
	var inner := Rect2(3, 3, w - 6, h - 6)
	_rrect(cv, inner, 11, accent.lerp(FRAME, 0.3) if not dead else Color("#323E4A"))
	_grad(cv, inner.grow(-1), (accent.lightened(0.08) if not dead else Color("#3A4652")).lerp(FRAME, 0.3), Color("#0E141B"))
	# başlık şeridi
	cv.draw_string(f, Vector2(3, h * 0.19), TranslationServer.translate(String(def.get("title", ""))), HORIZONTAL_ALIGNMENT_CENTER, w - 6, int(h * 0.115), Color("#E8E0CC"))
	# ikon (derinlikli)
	draw_icon3(cv, Vector2(w * 0.5, h * 0.42), minf(w, h) * 0.24, String(def.get("icon", "skull")), accent.lightened(0.05) if not dead else Color("#5A6672"))
	# cam can barı
	var mx: int = maxi(1, int(def.get("max", 1)))
	var hp: int = maxi(0, int(def.get("hp", 0)))
	var frac := clampf(float(hp) / float(mx), 0.0, 1.0)
	var bar := Rect2(6, h * 0.63, w - 12, h * 0.15)
	_rrect(cv, bar, 6, Color("#0A0F14"))
	if frac > 0.0:
		var col := Color("#E74C3C").lerp(Color("#2ECC71"), frac)
		var fill := Rect2(bar.position.x + 1.5, bar.position.y + 1.5, (bar.size.x - 3) * frac, bar.size.y - 3)
		_rrect(cv, fill, 5, col.darkened(0.15))
		_grad(cv, fill.grow(-0.5), col.lightened(0.25), col.darkened(0.1))
	cv.draw_string(f, Vector2(6, bar.position.y + bar.size.y * 0.82), "%d/%d" % [hp, mx], HORIZONTAL_ALIGNMENT_CENTER, w - 12, int(h * 0.11), CREAM)
	# atk + alt yazı
	var atk: int = int(def.get("atk", -1))
	var foot := ("⚔%d" % atk) if atk >= 0 else ""
	# ALT YAZI DA ÇEVRİLİR: `title` zaten `TranslationServer.translate()`ten
	# geçiyordu ama `sub` ham basılıyordu. Sonuç: İngilizce arayüzde rozetin
	# üstü "ENEMY", altı "niyet" yazıyordu (2026-08-31, 1. gözle tur).
	var sub := TranslationServer.translate(String(def.get("sub", "")))
	if sub != "":
		foot += ("  " if foot != "" else "") + sub
	if foot != "":
		cv.draw_string(f, Vector2(4, h - 6), foot, HORIZONTAL_ALIGNMENT_CENTER, w - 8, int(h * 0.115), Color("#FFCE93"))
	_gloss(cv, inner, 11)
	if sel and not dead:
		_rrect_line(cv, full, 13, GOLD, 3.5)

## Kahraman/üs paneli — büyük cam can barı.
static func draw_gauge(cv: CanvasItem, w: float, h: float, title: String, hp: int, mx: int, col: Color, right := "") -> void:
	var f := _font()
	_rrect(cv, Rect2(0, 0, w, h), 11, Color("#0E141B"))
	var bar := Rect2(4, 4, w - 8, h - 8)
	_rrect(cv, bar, 8, Color("#070B0F"))
	var frac := clampf(float(maxi(hp, 0)) / float(maxi(mx, 1)), 0.0, 1.0)
	if frac > 0.0:
		var fill := Rect2(bar.position.x + 2, bar.position.y + 2, (bar.size.x - 4) * frac, bar.size.y - 4)
		_rrect(cv, fill, 6, col.darkened(0.12))
		_grad(cv, fill.grow(-1), col.lightened(0.22), col.darkened(0.12))
	cv.draw_string(f, Vector2(14, h * 0.68), "%s  %d/%d" % [TranslationServer.translate(title), hp, mx], HORIZONTAL_ALIGNMENT_LEFT, w - 20, int(h * 0.44), CREAM)
	if right != "":
		cv.draw_string(f, Vector2(w - 220, h * 0.68), right, HORIZONTAL_ALIGNMENT_RIGHT, 210, int(h * 0.4), GOLD)

# ---- ikon: derinlikli sarmalayıcı (gölge + ana + üst parlama) ----
static func draw_icon3(cv: CanvasItem, c: Vector2, s: float, kind: String, col: Color) -> void:
	draw_icon(cv, c + Vector2(s * 0.05, s * 0.08), s, kind, col.darkened(0.55))     # gölge
	draw_icon(cv, c, s, kind, col.lerp(Color("#E8E8E8"), 0.12))                     # ana
	draw_icon(cv, c + Vector2(-s * 0.05, -s * 0.07), s * 0.82, kind, Color(1, 1, 1, 0.22))  # üst parlama

# ---- ikon kütüphanesi (prosedürel) ----
static func draw_icon(cv: CanvasItem, c: Vector2, s: float, kind: String, col: Color) -> void:
	match kind:
		"sword":
			cv.draw_colored_polygon(_pts(c, s, [[-0.13, 0.55], [0.13, 0.55], [0.11, -0.5], [0.0, -0.82], [-0.11, -0.5]]), col)
			cv.draw_line(c + Vector2(-0.42 * s, 0.5 * s), c + Vector2(0.42 * s, 0.5 * s), col.darkened(0.25), s * 0.16)
			cv.draw_rect(_r(c, s, -0.08, 0.55, 0.16, 0.28), col.darkened(0.35))
		"shield":
			cv.draw_colored_polygon(_pts(c, s, [[0.0, -0.82], [0.72, -0.5], [0.62, 0.42], [0.0, 0.86], [-0.62, 0.42], [-0.72, -0.5]]), col)
			cv.draw_colored_polygon(_pts(c, s * 0.62, [[0.0, -0.82], [0.72, -0.5], [0.62, 0.42], [0.0, 0.86], [-0.62, 0.42], [-0.72, -0.5]]), col.darkened(0.28))
		"hammer":
			cv.draw_rect(_r(c, s, -0.38, -0.58, 0.76, 0.42), col)
			cv.draw_rect(_r(c, s, -0.38, -0.58, 0.76, 0.12), col.lightened(0.2))
			cv.draw_rect(_r(c, s, -0.1, -0.16, 0.2, 0.92), col.darkened(0.2))
		"axe":
			cv.draw_colored_polygon(_pts(c, s, [[-0.1, -0.72], [0.72, -0.42], [0.62, 0.22], [-0.1, 0.02]]), col)
			cv.draw_rect(_r(c, s, -0.13, -0.72, 0.16, 1.5), col.darkened(0.25))
		"skull":
			cv.draw_circle(c + Vector2(0, -s * 0.1), s * 0.64, col)
			cv.draw_rect(_r(c, s, -0.3, 0.34, 0.6, 0.42), col)
			cv.draw_circle(c + Vector2(-s * 0.26, -s * 0.1), s * 0.18, Color("#0C0F16"))
			cv.draw_circle(c + Vector2(s * 0.26, -s * 0.1), s * 0.18, Color("#0C0F16"))
			cv.draw_circle(c + Vector2(-s * 0.2, -s * 0.16), s * 0.06, Color(1, 1, 1, 0.5))
			cv.draw_rect(_r(c, s, -0.06, 0.14, 0.12, 0.2), Color("#0C0F16"))
		"flame":
			cv.draw_colored_polygon(_pts(c, s, [[0.0, -0.88], [0.52, -0.1], [0.42, 0.62], [0.0, 0.88], [-0.42, 0.62], [-0.52, -0.1]]), col)
			cv.draw_colored_polygon(_pts(c, s * 0.58, [[0.0, -0.6], [0.42, 0.12], [0.0, 0.62], [-0.42, 0.12]]), col.lightened(0.45))
		"bolt":
			cv.draw_colored_polygon(_pts(c, s, [[0.12, -0.86], [-0.42, 0.08], [-0.04, 0.08], [-0.16, 0.86], [0.42, -0.14], [0.04, -0.14]]), col)
		"coin":
			cv.draw_circle(c, s * 0.78, col.darkened(0.2))
			cv.draw_circle(c, s * 0.62, col)
			cv.draw_circle(c, s * 0.44, col.darkened(0.16))
			cv.draw_string(_font(), c + Vector2(-s * 0.28, s * 0.3), "$", HORIZONTAL_ALIGNMENT_CENTER, s * 0.56, int(s * 0.82), col.lightened(0.55))
		"potion":
			cv.draw_circle(c + Vector2(0, s * 0.22), s * 0.52, col)
			cv.draw_circle(c + Vector2(-s * 0.16, s * 0.05), s * 0.16, Color(1, 1, 1, 0.4))
			cv.draw_rect(_r(c, s, -0.17, -0.78, 0.34, 0.52), col.darkened(0.22))
			cv.draw_rect(_r(c, s, -0.22, -0.82, 0.44, 0.12), col.darkened(0.35))
		"eye":
			cv.draw_colored_polygon(_pts(c, s, [[-0.82, 0.0], [-0.35, -0.42], [0.35, -0.42], [0.82, 0.0], [0.35, 0.42], [-0.35, 0.42]]), col)
			cv.draw_circle(c, s * 0.34, Color("#0C0F16"))
			cv.draw_circle(c, s * 0.18, col.lightened(0.4))
			cv.draw_circle(c + Vector2(-s * 0.08, -s * 0.08), s * 0.06, Color(1, 1, 1, 0.7))
		"magnet":
			cv.draw_arc(c + Vector2(0, s * 0.1), s * 0.6, PI, TAU, 20, col, s * 0.34)
			cv.draw_rect(_r(c, s, -0.64, 0.08, 0.26, 0.55), Color("#C0392B"))
			cv.draw_rect(_r(c, s, 0.38, 0.08, 0.26, 0.55), Color("#ADB5BD"))
		"aura":
			cv.draw_arc(c, s * 0.72, 0, TAU, 30, col, s * 0.14)
			cv.draw_arc(c, s * 0.5, 0, TAU, 24, col.lightened(0.2), s * 0.1)
			cv.draw_circle(c, s * 0.28, col.lightened(0.3))
		"tower":
			cv.draw_rect(_r(c, s, -0.42, -0.2, 0.84, 0.92), col)
			cv.draw_rect(_r(c, s, -0.42, -0.2, 0.84, 0.14), col.lightened(0.18))
			for i in 3:
				cv.draw_rect(_r(c, s, -0.42 + i * 0.32, -0.56, 0.18, 0.36), col.darkened(0.12))
		"trap":
			cv.draw_rect(_r(c, s, -0.72, 0.34, 1.44, 0.2), col.darkened(0.3))
			for i in 4:
				cv.draw_colored_polygon(_pts(c, s, [[-0.56 + i * 0.36, 0.34], [-0.41 + i * 0.36, -0.52], [-0.26 + i * 0.36, 0.34]]), col)
		"bird":
			cv.draw_arc(c + Vector2(-s * 0.3, 0), s * 0.42, PI * 1.08, TAU * 0.99, 12, col, s * 0.16)
			cv.draw_arc(c + Vector2(s * 0.3, 0), s * 0.42, PI * 1.01, TAU * 0.9, 12, col, s * 0.16)
		"gun":
			cv.draw_rect(_r(c, s, -0.72, -0.22, 1.24, 0.36), col)
			cv.draw_rect(_r(c, s, -0.72, -0.22, 1.24, 0.1), col.lightened(0.2))
			cv.draw_rect(_r(c, s, -0.56, 0.1, 0.32, 0.56), col.darkened(0.22))
		"rocket":
			cv.draw_colored_polygon(_pts(c, s, [[0.0, -0.86], [0.3, -0.2], [0.3, 0.5], [-0.3, 0.5], [-0.3, -0.2]]), col)
			cv.draw_colored_polygon(_pts(c, s, [[-0.3, 0.5], [0.3, 0.5], [0.52, 0.86], [-0.52, 0.86]]), Color("#E67E22"))
			cv.draw_circle(c + Vector2(0, -s * 0.1), s * 0.16, Color("#5DADE2"))
		"crown":
			cv.draw_colored_polygon(_pts(c, s, [[-0.72, 0.5], [-0.72, -0.32], [-0.36, 0.12], [0.0, -0.52], [0.36, 0.12], [0.72, -0.32], [0.72, 0.5]]), col)
			for gx in [-0.72, 0.0, 0.72]:
				cv.draw_circle(c + Vector2(gx * s, -0.36 * s), s * 0.1, col.lightened(0.4))
			cv.draw_rect(_r(c, s, -0.72, 0.36, 1.44, 0.18), col.darkened(0.2))
		_:
			cv.draw_colored_polygon(_star(c, s), col)

# ---- iç yardımcılar ----
static func _badge(cv: CanvasItem, pos: Vector2, w: float, h: float, icon: String, val: String, f: Font) -> void:
	_rrect(cv, Rect2(pos, Vector2(w, h)), 7, Color("#0C1219"))
	_rrect_line(cv, Rect2(pos, Vector2(w, h)), 7, Color(1, 1, 1, 0.06), 1.0)
	if icon != "":
		draw_icon3(cv, pos + Vector2(h * 0.62, h * 0.5), h * 0.34, icon, Color("#FFCE93"))
	cv.draw_string(f, Vector2(pos.x + h * 1.15, pos.y + h * 0.74), val, HORIZONTAL_ALIGNMENT_LEFT, w - h, int(h * 0.62), CREAM)

static func _pts(c: Vector2, s: float, arr: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in arr:
		out.append(c + Vector2(p[0] * s, p[1] * s))
	return out

static func _r(c: Vector2, s: float, x: float, y: float, w: float, h: float) -> Rect2:
	return Rect2(c + Vector2(x * s, y * s), Vector2(w * s, h * s))

static func _star(c: Vector2, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 10:
		var a := PI * 2.0 * float(i) / 10.0 - PI * 0.5
		var r := s * (0.92 if i % 2 == 0 else 0.42)
		out.append(c + Vector2(cos(a) * r, sin(a) * r))
	return out
