class_name PayandaSalon
extends Control
## SALON — kip seçimi.
##
## ⚠ SALON DA BİR ŞEHİR GECESİDİR. Menü ile oyun aynı malzemeden olmalı;
## yoksa ekranın iki hâli iki ayrı oyuna ait gibi görünür. Sudoku'da tam
## olarak bu yaşandı ve düzeltildi (`umuty-gorsel-malzeme-kapisi`): tahta
## çini panoydu, salon düz dikdörtgendi. Burada aynı `gece_sehir`
## gölgelendiricisi arkada duruyor ve başlığın altında KÜÇÜK BİR KULE
## siluet olarak çizilerek oyunun ne olduğu bir bakışta söyleniyor.

signal kip_secildi(kip: int)
signal ayarlar_istendi()
signal kunye_istendi()

const KULE_KAT := 7

var _font: Font
var _p
var _yuzey: ColorRect
var _en_iyi := 0.0
var _en_kat := 0


func kur(palet, font: Font, en_iyi: float, en_kat: int) -> void:
	_p = palet
	_font = font
	_en_iyi = en_iyi
	_en_kat = en_kat
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for c in get_children():
		c.queue_free()
	_kur_fon()
	_kur_icerik()


var _mat: ShaderMaterial
var _zaman := 0.0


## ⚠ ZAMAN GÖLGELENDİRİCİYE BURADAN GİDER — künyesi
## `shaders/gece_sehir.gdshader` içinde. Ölçüm belirlenimli olsun diye.
func _process(dt: float) -> void:
	_zaman += dt
	if _mat != null:
		_mat.set_shader_parameter("zaman", _zaman)


func _renk(rol: String, yedek: Color) -> Color:
	if _p != null and _p.has_method("al"):
		var c = _p.call("al", rol)
		if c is Color:
			return c
	return yedek


func _kur_fon() -> void:
	_yuzey = ColorRect.new()
	_yuzey.show_behind_parent = true
	_yuzey.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# ⚠ `set_anchors_preset` TEK BAŞINA YETMEZ, OFSETLERİ SIFIRLAMAZ.
	# Düğüm ağaca eklendiğinde ebeveynin boyu henüz 0 olabilir ve anchor
	# hesabı 0×0 bir dikdörtgen verir: ekranda arka plan HİÇ ÇIKMAZ,
	# yerine motorun gri temizleme rengi görünür. `..._and_offsets_...`
	# ofsetleri de sıfırlar ve düğüm yerleşim turunda doğru büyür.
	_yuzey.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_yuzey.color = _renk("zemin", Color("#0B0E14"))
	add_child(_yuzey)
	if ResourceLoader.exists("res://shaders/gece_sehir.gdshader"):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/gece_sehir.gdshader")
		# ⚠ MALZEME DÜĞÜME BAĞLANIYOR. Bu satırın unutulması ekranda
		# sessizce DÜZ BEYAZ bir dikdörtgen bırakıyor; çıktıda tek satır
		# hata olmuyor (`umuty-golgelendirici-sessiz-hatalari`).
		_yuzey.material = m
		_mat = m
		set_process(true)


func _kur_icerik() -> void:
	# ⚠ YERLEŞİM KAPSAYICIYLA KURULUR, ANCHOR ARİTMETİĞİYLE DEĞİL.
	# İlk yazımda sütun `anchor 0.5 + offset ±300` ile konumlandırılmıştı;
	# düğüm ağaca eklendiğinde ebeveynin boyu 0 olduğu için 0,5 anchor
	# x=0 veriyordu ve menünün SOL YARISI ekran dışında kalıyordu.
	# Kapsayıcılar yerleşimi yerleşim turunda yapar, yani boyut sonradan
	# gelse de doğru çalışır.
	var pay := SafeArea.paylar(self)
	var kenar := MarginContainer.new()
	kenar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kenar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kenar.add_theme_constant_override("margin_left", int(40.0 + pay.x))
	kenar.add_theme_constant_override("margin_right", int(40.0 + pay.z))
	kenar.add_theme_constant_override("margin_top", int(60.0 + pay.y))
	kenar.add_theme_constant_override("margin_bottom", int(60.0 + pay.w))
	add_child(kenar)
	var orta := CenterContainer.new()
	orta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kenar.add_child(orta)
	var sutun := VBoxContainer.new()
	sutun.add_theme_constant_override("separation", 18)
	sutun.custom_minimum_size = Vector2(560, 0)
	orta.add_child(sutun)

	var baslik := Label.new()
	baslik.text = "PAYANDA"
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.add_theme_font_override("font", _font)
	baslik.add_theme_font_size_override("font_size", UiKit.punto("title"))
	baslik.add_theme_color_override("font_color",
			_renk("metin", Color("#F2F4F7")))
	sutun.add_child(baslik)

	var alt := Label.new()
	# ⚠ ALT BAŞLIK OYUNUN NE OLDUĞUNU SÖYLER. Marka adı tek başına
	# İngilizce konuşan bir oyuncuya hiçbir şey anlatmıyor; mağaza
	# listelemesi de bu cümleden türüyor.
	alt.text = tr("Dokun ve katı bırak.")
	alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alt.add_theme_font_override("font", _font)
	alt.add_theme_font_size_override("font_size", UiKit.punto("caption"))
	alt.add_theme_color_override("font_color",
			_renk("metin_soluk", Color("#A7B0C0")))
	sutun.add_child(alt)

	var kule := Control.new()
	kule.custom_minimum_size = Vector2(0, 300)
	kule.draw.connect(_ciz_kule.bind(kule))
	sutun.add_child(kule)

	for veri in [[PayandaDurum.Kip.SONSUZ, "SONSUZ", "primary"],
				 [PayandaDurum.Kip.HEDEFLI, "HEDEFLİ", "secondary"],
				 [PayandaDurum.Kip.GUNLUK, "GÜNLÜK", "secondary"]]:
		var b := Button.new()
		b.text = tr(String(veri[1]))
		b.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
		# ⚠ BÜYÜME AŞAĞI: `UiKit.apply_button` düğmeyi TOUCH_MIN'e büyütür
		# ve büyümenin YARISI kadar YUKARI kaydırır; depo bu tuzağı beş
		# ayrı yerde ödedi (`umuty-dokunma-hedefi`).
		b.grow_vertical = Control.GROW_DIRECTION_END
		UiKit.apply_button(b, _renk("vurgu", Color("#E0A33E")),
				String(veri[2]), _font)
		b.pressed.connect(func(): kip_secildi.emit(int(veri[0])))
		sutun.add_child(b)

	if _en_kat > 0:
		var rekor := Label.new()
		rekor.text = "%s  %d %s · %.1f" % [tr("EN İYİ"), _en_kat,
				tr("KAT"), _en_iyi]
		rekor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rekor.add_theme_font_override("font", _font)
		rekor.add_theme_font_size_override("font_size", UiKit.punto("caption"))
		rekor.add_theme_color_override("font_color",
				_renk("vurgu", Color("#E0A33E")))
		sutun.add_child(rekor)

	var satir := HBoxContainer.new()
	satir.alignment = BoxContainer.ALIGNMENT_CENTER
	satir.add_theme_constant_override("separation", 14)
	sutun.add_child(satir)
	for veri2 in [["AYARLAR", 0], ["KÜNYE", 1]]:
		var b2 := Button.new()
		b2.text = tr(String(veri2[0]))
		b2.custom_minimum_size = Vector2(230, UiKit.TOUCH_MIN)
		b2.grow_vertical = Control.GROW_DIRECTION_END
		UiKit.apply_button(b2, _renk("dugme_ikincil", Color("#8A6A2E")),
				"secondary", _font)
		if int(veri2[1]) == 0:
			b2.pressed.connect(func(): ayarlar_istendi.emit())
		else:
			b2.pressed.connect(func(): kunye_istendi.emit())
		satir.add_child(b2)


## Başlığın altındaki küçük kule — oyun ne olduğunu SÖYLEMEDEN gösterir.
## Aynı çizim dili: gömülü katlar, yanan pencereler, vinç rayı.
func _ciz_kule(c: Control) -> void:
	var g := c.size
	if g.x <= 0.0:
		return
	var kat_h := g.y / float(KULE_KAT + 1)
	var mer := g.x * 0.5
	var isik := _renk("vurgu", Color("#E0A33E"))
	var taban := _renk("panel", Color("#55607A"))
	for i in KULE_KAT:
		# Üst katlar daralır: kulenin ANLAMI (hizalama kalitesi) siluetten
		# okunsun.
		var en := lerpf(200.0, 120.0, float(i) / float(KULE_KAT - 1))
		var y := g.y - float(i + 1) * kat_h
		var r := Rect2(mer - en * 0.5, y, en, kat_h - 4.0)
		var kr := taban.lerp(Color(0.52, 0.42, 0.28), 0.18 * float(i % 3))
		c.draw_rect(r, kr, true)
		c.draw_rect(Rect2(r.position, Vector2(r.size.x, 3.0)),
				kr.lightened(0.35), true)
		var say := int(en / 20.0)
		for j in say:
			if (j * 7 + i * 13) % 5 == 0:
				continue
			var pr := Rect2(r.position.x + 8.0 + float(j) * 20.0,
					r.position.y + kat_h * 0.30, 6.0, kat_h * 0.34)
			c.draw_rect(pr, isik, true)
	# Vinç rayı
	var ry := g.y - float(KULE_KAT + 1) * kat_h + 10.0
	c.draw_rect(Rect2(mer - 170.0, ry, 340.0, 7.0),
			_renk("kenar", Color("#4A5468")).lightened(0.25), true)
