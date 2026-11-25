extends Control
## Ekrana ölçüm yazar. Kare alınınca cevap görülür — günlük gerekmez.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	queue_redraw()
	# Bazı değerler ilk karede henüz oturmuyor; ikinci kez de çiz.
	await get_tree().process_frame
	await get_tree().process_frame
	queue_redraw()

func _draw() -> void:
	var vp := get_viewport_rect().size
	var ekran := DisplayServer.screen_get_size()
	var pencere := DisplayServer.window_get_size()
	var guvenli := DisplayServer.get_display_safe_area()
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#101018"))

	# GÜVENLİ ALANI TUVAL BİRİMİNE ÇEVİR (safe_area.gd ile aynı oran mantığı).
	var ox := vp.x / maxf(1.0, float(ekran.x))
	var oy := vp.y / maxf(1.0, float(ekran.y))
	var ust := float(guvenli.position.y) * oy
	var alt := float(ekran.y - guvenli.end.y) * oy
	var sol := float(guvenli.position.x) * ox
	var sag := float(ekran.x - guvenli.end.x) * ox
	# Güvensiz bantlar KIRMIZI, güvenli alan YEŞİL çerçeve.
	draw_rect(Rect2(0, 0, vp.x, ust), Color(1, 0.2, 0.2, 0.55))
	draw_rect(Rect2(0, vp.y - alt, vp.x, alt), Color(1, 0.2, 0.2, 0.55))
	draw_rect(Rect2(0, 0, sol, vp.y), Color(1, 0.2, 0.2, 0.55))
	draw_rect(Rect2(vp.x - sag, 0, sag, vp.y), Color(1, 0.2, 0.2, 0.55))
	draw_rect(Rect2(sol, ust, vp.x - sol - sag, vp.y - ust - alt), Color(0, 1, 0.4, 1.0), false, 3.0)

	var f := ThemeDB.fallback_font
	var satirlar := [
		"OS          %s / %s" % [OS.get_name(), OS.get_model_name()],
		"locale      %s  (dil: %s)" % [OS.get_locale(), OS.get_locale_language()],
		"viewport    %d x %d" % [vp.x, vp.y],
		"screen      %d x %d" % [ekran.x, ekran.y],
		"window      %d x %d" % [pencere.x, pencere.y],
		"safe_area   pos %d,%d  size %d x %d" % [guvenli.position.x, guvenli.position.y, guvenli.size.x, guvenli.size.y],
		"-> ust %.1f  alt %.1f  sol %.1f  sag %.1f (tuval)" % [ust, alt, sol, sag],
		"screen_scale %.2f  dpi %d" % [DisplayServer.screen_get_scale(), DisplayServer.screen_get_dpi()],
		"KAPI: pencere<ekran ? %s" % [str(pencere.x < ekran.x - 2 or pencere.y < ekran.y - 2)],
		"cutouts    %s" % [str(DisplayServer.get_display_cutouts())],
		"SafeArea.paylar = %s" % [str(_kitaplik_payi())],
	]
	var y := ust + 40.0
	for s in satirlar:
		draw_string(f, Vector2(sol + 14.0, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
		y += 30.0


## Kitaplığın GERÇEKTEN döndürdüğü değer. Yukarıdaki satırlar ham motor
## verisi; asıl soru oyunların kullandığı `SafeArea.paylar()` ne veriyor.
func _kitaplik_payi() -> Vector4:
	var yol := "res://addons/umuty_engine/scripts/safe_area.gd"
	if not ResourceLoader.exists(yol):
		return Vector4(-1, -1, -1, -1)
	var SA = load(yol)
	return SA.paylar(self)
