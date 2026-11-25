class_name AuroraTile
extends Control
## One jewel tile: shader-drawn frosted-glass body + centered number.
## Positioned by pixel; scale pivots on its own center for pops.

static var _shader: Shader

var value := 0
var cell_size := 137.5
var glow_pad := 24.0
var _rect: ColorRect
var _label: Label
var _mat: ShaderMaterial
var _crown := false

func setup(v: int, cs: float, num_font: Font) -> void:
	value = v
	cell_size = cs
	size = Vector2(cs, cs)
	pivot_offset = Vector2(cs, cs) * 0.5
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	if _shader == null:
		_shader = load("res://shaders/tile_glass.gdshader")
	_mat = ShaderMaterial.new()
	_mat.shader = _shader

	_rect = ColorRect.new()
	_rect.material = _mat
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.position = Vector2(-glow_pad, -glow_pad)
	_rect.size = Vector2(cs + glow_pad * 2.0, cs + glow_pad * 2.0)
	add_child(_rect)

	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.size = Vector2(cs, cs)
	if num_font:
		_label.add_theme_font_override("font", num_font)
	add_child(_label)

	_apply()

func _apply() -> void:
	var pal := palette(value)
	_mat.set_shader_parameter("rect_size", _rect.size)
	_mat.set_shader_parameter("corner", cell_size * 0.16)
	_mat.set_shader_parameter("pad", glow_pad)
	_mat.set_shader_parameter("color_a", pal["a"])
	_mat.set_shader_parameter("color_b", pal["b"])
	_mat.set_shader_parameter("rim", pal["rim"])
	_mat.set_shader_parameter("glow", pal["glow"])
	_mat.set_shader_parameter("crown", 1.0 if _crown else 0.0)
	_label.text = str(value)
	_label.add_theme_font_size_override("font_size", _font_size(value, cell_size))
	# YAZI RENGİ KUTU RENGİNE UYARLANIR — sabit beyaz YANLIŞTI.
	# Ölçüldü: açık mavi "4" kutusunda (#59A2F2) beyaz yazı 2.5:1 veriyordu (gerek 3:1,
	# 66 px yazı "büyük metin" sayılır). 2048 türünün klasik çözümü: açık kutuda koyu
	# yazı, koyu kutuda açık yazı. Kutunun iki gradyan ucunun ortalaması ölçüt alınır.
	var face: Color = (Color(pal["a"]) + Color(pal["b"])) * 0.5
	# EŞİK TAHMİNİ DEĞİL, KESİN SEÇİM: iki aday için GERÇEK WCAG kontrastı hesaplanır ve
	# yüksek olan kullanılır. Sabit 0.52 parlaklık eşiği orta tonlarda yanılıyordu —
	# "2" kutusu 2.9:1'de kalmıştı (gerek 3:1), yani eşik yanlış tarafı seçiyordu.
	# UÇ ADAYLAR: en yüksek kontrast neyse o. Yumuşatılmış tonlar (#F7F9FF / #10182A)
	# orta parlaklıktaki "2" kutusunda en iyi seçimle bile tam 3.0:1'de kalıyordu — yani
	# sınırın üstünde pay YOKTU. Saf beyaz ve neredeyse-siyah, aynı seçim mantığıyla
	# %4–17 daha fazla kontrast verir ve 2048 türünün klasik görünümünü bozmaz.
	var light := Color("#FFFFFF")
	var dark := Color("#080C16")
	var use_light: bool = _wcag(light, face) >= _wcag(dark, face)
	_label.add_theme_color_override("font_color", light if use_light else dark)
	_label.add_theme_color_override("font_shadow_color",
		Color(0, 0, 0, 0.30) if use_light else Color(1, 1, 1, 0.30))
	_label.add_theme_constant_override("shadow_offset_x", 0)
	_label.add_theme_constant_override("shadow_offset_y", 3)

func set_shimmer_phase(p: float) -> void:
	if _mat:
		_mat.set_shader_parameter("phase", p)

## Target-tier jewel (value >= mode goal): breathes + glows in-shader (no per-frame GDScript).
func set_crown(on: bool) -> void:
	if _crown == on:
		return
	_crown = on
	if _mat:
		_mat.set_shader_parameter("crown", 1.0 if on else 0.0)

static func _font_size(v: int, cs: float) -> int:
	var base := 66
	if v >= 100:
		base = 54
	if v >= 1000:
		base = 42
	if v >= 10000:
		base = 34
	return int(base * cs / 137.5)

## Per-value gemstone palette — delegated to the active theme (a=top, b=bottom gradient;
## rim=inner light; glow=outer halo w/ alpha).
static func palette(v: int) -> Dictionary:
	return AuroraTheme.tile(v)

# ---- juice animations ----

func pop_spawn() -> void:
	scale = Vector2(0.1, 0.1)
	modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
	tw.tween_property(self, "modulate:a", 1.0, Hareket.sure("belirme")) \
		.set_trans(Hareket.gecis("belirme")).set_ease(Hareket.yumusama("belirme"))

func pop_merge() -> void:
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.20, 1.20), Hareket.sure("vurus")) \
		.set_trans(Hareket.gecis("vurus")).set_ease(Hareket.yumusama("vurus"))
	tw.tween_property(self, "scale", Vector2.ONE, Hareket.sure("toparlanma")) \
		.set_trans(Hareket.gecis("toparlanma")).set_ease(Hareket.yumusama("toparlanma"))
	var fl := create_tween()
	modulate = Color(1.6, 1.6, 1.6, 1.0)
	fl.tween_property(self, "modulate", Color(1, 1, 1, 1), Hareket.sure("toparlanma")) \
		.set_trans(Hareket.gecis("toparlanma")).set_ease(Hareket.yumusama("toparlanma"))

func move_to(target: Vector2, t: float) -> void:
	var tw := create_tween()
	tw.tween_property(self, "position", target, t) \
		.set_trans(Hareket.gecis("tasima")).set_ease(Hareket.yumusama("tasima"))

## WCAG 2.1 kontrast oranı. `Color.get_luminance()` KULLANILMAZ: o sRGB bileşenlerini
## doğrusallaştırmadan ağırlıklandırır ve WCAG oranı için doğru büyüklük değildir.
static func _wcag(a: Color, b: Color) -> float:
	var la := _rel_lum(a)
	var lb := _rel_lum(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)

static func _rel_lum(c: Color) -> float:
	var v := [c.r, c.g, c.b]
	var o := [0.0, 0.0, 0.0]
	for i in 3:
		var x: float = v[i]
		o[i] = x / 12.92 if x <= 0.04045 else pow((x + 0.055) / 1.055, 2.4)
	return 0.2126 * o[0] + 0.7152 * o[1] + 0.0722 * o[2]
