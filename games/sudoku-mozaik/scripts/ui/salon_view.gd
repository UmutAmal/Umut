class_name SudokuSalonView
extends Control
## SALON — mozaik duvarı: on iki varyant karosu.
##
## ═══════════════════════════════════════════════════════════════════════════
## SALON YALNIZ PAKETTE OLANI GÖSTERİR
## ═══════════════════════════════════════════════════════════════════════════
## Zorluk düğmeleri sabit dört tane DEĞİL: `SudokuPaket.zorluklar()` ne derse
## o. 6×6 Mini'de "zor" matematiksel olarak çıkmıyor (paket üretiminde ölçüldü:
## 240 denemede 0 bulmaca) ve o düğmeyi menüde göstermek, oyuncunun karşısına
## ya boş bir ekran ya yanlış etiketli bir tahta koymak olurdu.
##
## Depodaki en pahalı kusur sınıfı bu: ÜRETİLEN AMA ULAŞILMAYAN içerik ve onun
## aynadaki görüntüsü — SUNULAN AMA OLMAYAN içerik. night-hunt'ın 24 silahından
## 22'si oyuncuya hiç ulaşmamıştı ve bütün testler yeşildi.

signal bulmaca_istendi(varyant: String, zorluk: String)
signal gunluk_istendi()
signal surdur_istendi()
signal ayarlar_istendi()
signal kunye_istendi()

## Karo dokusunun piksel boyu. 192 → 240: ilk ekran görüntüsünde minik
## kalıyordu ve mozaik deseni okunmuyordu — karonun tamamı 320 px genişken
## resim 90 px görünüyordu.
const KARO_DOKU := 240
## Karonun yüksekliği. 248 → 304: dört sıra × 304 + başlık ≈ ekranın tamamı.
## 248'de salonun altında 390 px boş siyah kalıyordu — ekran bitmemiş
## görünüyordu ve mozaik duvarı "duvar" olmuyordu.
const KARO_BOY := 344

var _paket: SudokuPaket
var _ustalik: SudokuUstalik
var _p
var _font: Font
var _loc: Node
var _zorluk_panel: PanelContainer
var _kok: VBoxContainer


func kur(paket: SudokuPaket, ustalik: SudokuUstalik, palet, font: Font,
		 loc: Node) -> void:
	_paket = paket
	_ustalik = ustalik
	_p = palet
	_font = font if font != null else ThemeDB.fallback_font
	_loc = loc
	_insa()


func _renk(rol: String, yedek: Color) -> Color:
	if _p != null and _p.has_method("al"):
		var c = _p.call("al", rol)
		if c is Color:
			return c
	return yedek


func _vt(v: String) -> String:
	if _loc != null and _loc.has_method("varyant_ad"):
		return String(_loc.call("varyant_ad", v))
	return v.to_upper()


func _zt(z: String) -> String:
	if _loc != null and _loc.has_method("zorluk_ad"):
		return String(_loc.call("zorluk_ad", z))
	return z.to_upper()


func _insa() -> void:
	for c in get_children():
		c.queue_free()
	_zorluk_panel = null
	var zemin := _renk("zemin", Color("#141516"))
	var perde := _renk("metin_perde", Color("#F4FBFF"))
	var vurgu := _renk("vurgu", Color("#2FB5A8"))

	# Salon da aynı gece duvarına oturur — iki ekran arasında geçiş yaparken
	# arka planın değişmemesi oyunu TEK MEKÂN gibi hissettiriyor.
	var fon := ColorRect.new()
	fon.set_anchors_preset(Control.PRESET_FULL_RECT)
	fon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fon.color = zemin
	if ResourceLoader.exists("res://shaders/mozaik_fon.gdshader"):
		var fm := ShaderMaterial.new()
		fm.shader = load("res://shaders/mozaik_fon.gdshader")
		fm.set_shader_parameter("ust_renk", zemin.lightened(0.10))
		fm.set_shader_parameter("alt_renk", zemin.darkened(0.35))
		fm.set_shader_parameter("isik_renk", vurgu.darkened(0.58))
		fm.set_shader_parameter("toz_renk", _renk("vurgu_acik", Color("#69D6CC")))
		fm.set_shader_parameter("isik_y", 0.34)   # salonda ışık BAŞLIĞIN arkasında
		fon.material = fm
	add_child(fon)

	var kaydir := ScrollContainer.new()
	kaydir.set_anchors_preset(Control.PRESET_FULL_RECT)
	kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(kaydir)
	_kok = VBoxContainer.new()
	_kok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kok.add_theme_constant_override("separation", 18)
	kaydir.add_child(_kok)
	var pay := MarginContainer.new()
	pay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kok.add_child(pay)
	# ⚠ GÜVENLİ ALAN SALONDA DA GEREKLİ: başlık ekranın en üstünde ve
	# çentiğin tam altında duruyor. Yalnız tahtayı korumak, menüyü çentiğe
	# yedirmek demek olurdu.
	var g := SafeArea.paylar(pay)
	pay.add_theme_constant_override("margin_left", 28 + int(g.x))
	pay.add_theme_constant_override("margin_top", 40 + int(g.y))
	pay.add_theme_constant_override("margin_right", 28 + int(g.z))
	pay.add_theme_constant_override("margin_bottom", 48 + int(g.w))
	var ic := VBoxContainer.new()
	ic.add_theme_constant_override("separation", 18)
	pay.add_child(ic)

	# ── BAŞLIK ────────────────────────────────────────────────────────────
	var baslik := Label.new()
	baslik.text = tr("MOZAİK") + " SUDOKU"
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.apply_label(baslik, "title", perde, _font)
	ic.add_child(baslik)

	# ── SERİ ŞERİDİ ───────────────────────────────────────────────────────
	var seri := _ustalik.gunluk_seri()
	var seri_yazi := Label.new()
	seri_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# ⚠ `%d` SAYISI ARGÜMANLA UYUŞMAK ZORUNDA: uyuşmazsa GDScript dizeyi HAM
	# basar ve bozuk ekran referansa kaydedilir (`umuty-ceviri-belirteci`).
	seri_yazi.text = "%s · %d %s" % [tr("SERİ"), seri, tr("gün")]
	UiKit.apply_label(seri_yazi, "label", _renk("vurgu_acik", Color("#69D6CC")), _font)
	ic.add_child(seri_yazi)

	# ── GÜNÜN MOZAİĞİ ─────────────────────────────────────────────────────
	var bugun := SudokuUstalik.bugun()
	var gun_v := gunun_varyanti(bugun)
	var gunluk := Button.new()
	var oynandi := _ustalik.gunluk_oynandi(bugun)
	gunluk.text = "%s — %s" % [tr("GÜNÜN MOZAİĞİ"), _vt(gun_v)]
	if oynandi:
		gunluk.text += "  ✓"
	gunluk.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN + 16)
	gunluk.grow_vertical = Control.GROW_DIRECTION_END
	gunluk.add_theme_font_override("font", _font)
	UiKit.apply_button(gunluk, vurgu, "secondary" if oynandi else "primary")
	gunluk.pressed.connect(func(): gunluk_istendi.emit())
	ic.add_child(gunluk)

	# ── SÜRDÜR ────────────────────────────────────────────────────────────
	if _ustalik.surdur_var():
		var d := _ustalik.surdur_oku()
		var surdur := Button.new()
		surdur.text = "%s — %s / %s" % [tr("SÜRDÜR"),
			_vt(String(d.get("varyant", ""))), _zt(String(d.get("zorluk", "")))]
		surdur.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
		surdur.grow_vertical = Control.GROW_DIRECTION_END
		surdur.add_theme_font_override("font", _font)
		UiKit.apply_button(surdur, vurgu, "secondary")
		surdur.pressed.connect(func(): surdur_istendi.emit())
		ic.add_child(surdur)

	# ── MOZAİK DUVARI ─────────────────────────────────────────────────────
	var izgara := GridContainer.new()
	izgara.columns = 3
	izgara.add_theme_constant_override("h_separation", 14)
	izgara.add_theme_constant_override("v_separation", 14)
	izgara.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ic.add_child(izgara)
	var yuzey := _renk("panel", Color("#D8DEE2"))
	var kenar := _renk("kenar", Color("#666A6D"))
	for v in _paket.varyantlar():
		izgara.add_child(_karo(v, yuzey, kenar, vurgu, perde))

	# ── ALT ŞERİT ─────────────────────────────────────────────────────────
	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 14)
	alt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ic.add_child(alt)
	var ayar := Button.new()
	ayar.text = tr("AYARLAR")
	ayar.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
	ayar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ayar.grow_vertical = Control.GROW_DIRECTION_END
	ayar.add_theme_font_override("font", _font)
	UiKit.apply_button(ayar, vurgu, "secondary")
	ayar.pressed.connect(func(): ayarlar_istendi.emit())
	alt.add_child(ayar)
	var kunye := Button.new()
	kunye.text = tr("KÜNYE")
	kunye.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
	kunye.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kunye.grow_vertical = Control.GROW_DIRECTION_END
	kunye.add_theme_font_override("font", _font)
	UiKit.apply_button(kunye, vurgu, "secondary")
	kunye.pressed.connect(func(): kunye_istendi.emit())
	alt.add_child(kunye)


## Günün varyantı — TARİHTEN türer, rastgele değil. Aynı gün herkeste aynı
## varyant; yarın başkası. Takvim gibi davranması oyuncunun "bugün ne var"
## diye açmasını sağlayan şey.
func gunun_varyanti(gun: int) -> String:
	var liste := _paket.varyantlar()
	if liste.is_empty():
		return "klasik"
	return String(liste[posmod(gun, liste.size())])


func _karo(v: String, yuzey: Color, kenar: Color, aksan: Color,
		   perde: Color) -> Control:
	# ── KARO = KÜÇÜK ÇİNİ PANO ───────────────────────────────────────────
	# Düğmenin kendi gövdesi KALDIRILDI (`StyleBoxEmpty`); zemin, derz,
	# kabartma karo ve pervaz ışığı oyun tahtasıyla AYNI gölgelendiriciden
	# geliyor (kip 1). Sebep: ilk hâlinde salon düz dikdörtgenlerden
	# oluşuyordu ve tahtayla aynı oyuna ait görünmüyordu — menüyle oyun
	# arasında malzeme sürekliliği yoktu.
	#
	# Düğme yine gerçek bir `Button`: dokunma hedefi, odak ve erişilebilirlik
	# kapıları gerçek kontrolleri ölçüyor. Değişen tek şey onu neyin BOYADIĞI.
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, KARO_BOY)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.grow_vertical = Control.GROW_DIRECTION_END
	b.clip_contents = false
	b.add_theme_font_override("font", _font)
	var va := Mozaik.vurgu(v, aksan)
	for yuva in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(yuva, StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", perde)

	var yuz := ColorRect.new()
	yuz.show_behind_parent = true
	yuz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yuz.set_anchors_preset(Control.PRESET_FULL_RECT)
	yuz.color = Color(1, 1, 1, 1)
	if ResourceLoader.exists("res://shaders/mozaik_yuzey.gdshader"):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/mozaik_yuzey.gdshader")
		m.set_shader_parameter("kip", 1)
		m.set_shader_parameter("n", float(SudokuVaryant.kenar(v)))
		m.set_shader_parameter("durum", Mozaik.karo_durumu(v))
		m.set_shader_parameter("hucre_px", 24.0)
		# ⚠ IZGARA KARE OLMALI. İlk yazımda ızgara oranı karonun oranından
		# bağımsız verilmişti (0,78 × 0,60) ve hücreler DİKDÖRTGEN çıktı —
		# sudoku hücresi karedir, dikdörtgen hücre oyunu yanlış tanıtır.
		# Karo 332×344 varsayımıyla kare kenar hesaplanıyor; oran değişirse
		# `_insa` sütun sayısıyla birlikte burası da güncellenmeli.
		var karo_en := 332.0
		var kare := minf(karo_en * 0.92 * 0.86, float(KARO_BOY) * 0.695 * 0.88)
		var gw := kare / karo_en
		var gh := kare / float(KARO_BOY)
		m.set_shader_parameter("pano_min", Vector2(0.04, 0.025))
		m.set_shader_parameter("pano_boy", Vector2(0.92, 0.695))
		m.set_shader_parameter("izgara_min", Vector2((1.0 - gw) * 0.5,
			0.025 + (0.695 - gh) * 0.5))
		m.set_shader_parameter("izgara_boy", Vector2(gw, gh))
		m.set_shader_parameter("koseler", 0.045)
		# Yatak koyu, karo açık — gerekçe `mozaik_yuzey.gdshader` başında.
		m.set_shader_parameter("pano_ust", kenar.darkened(0.06))
		m.set_shader_parameter("pano_alt", kenar.darkened(0.24))
		m.set_shader_parameter("karo_ust", yuzey.lightened(0.10))
		m.set_shader_parameter("karo_alt", yuzey.darkened(0.11))
		m.set_shader_parameter("derz_renk", UiKit.renk("metin", Color("#141516")).lerp(kenar, 0.30))
		m.set_shader_parameter("oyuk_renk", yuzey.darkened(0.09))
		m.set_shader_parameter("aksan", va)
		yuz.material = m
		b.add_child(yuz)
	else:
		UiKit.apply_button(b, va, "secondary")

	# ── AD VE YILDIZ: PANONUN ALTINDA, GECE ZEMİNDE ──────────────────────
	# ⚠ `Button.text` düğmenin ORTASINA yazar ve ad panonun üstüne düşüyordu:
	# açık gri çininin üstünde beyaz yazı = okunmaz. Etiket ayrı bir düğüm
	# olarak panonun ALTINA, koyu zemine konuyor.
	var zs := _paket.zorluklar(v)
	var ust := _ustalik.varyant_ustaligi(v, zs)
	var dolu := mini(int(round(ust * 3.0)), 3)
	var ad := Label.new()
	ad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ad.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	ad.offset_top = -92.0
	ad.offset_bottom = -10.0
	ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ad.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# ⚠ USTALIK HEM YAZI HEM BİÇİM: yalnız renk kullanmak renk körü oyuncuya
	# hiçbir şey söylemez.
	ad.text = "%s\n%s" % [_vt(v), "★".repeat(dolu) + "☆".repeat(3 - dolu)]
	UiKit.apply_label(ad, "label", perde, _font)
	b.add_child(ad)

	b.pressed.connect(_zorluk_ac.bind(v))
	return b


## Zorluk seçimi — varyant karosuna dokununca açılan şerit.
func _zorluk_ac(v: String) -> void:
	if _zorluk_panel != null:
		_zorluk_panel.queue_free()
		_zorluk_panel = null
	var zs := _paket.zorluklar(v)
	var perde := UiKit.scrim(self, 0.66)
	var kutu := PanelContainer.new()
	UiKit.apply_panel(kutu, _renk("zemin_alt", Color("#2F3133")), "panel")
	kutu.set_anchors_preset(Control.PRESET_CENTER)
	kutu.anchor_left = 0.5
	kutu.anchor_right = 0.5
	kutu.anchor_top = 0.5
	kutu.anchor_bottom = 0.5
	kutu.offset_left = -330
	kutu.offset_right = 330
	kutu.offset_top = -330
	kutu.offset_bottom = 330
	add_child(kutu)
	_zorluk_panel = kutu
	perde.gui_input.connect(func(e):
		if (e is InputEventScreenTouch and (e as InputEventScreenTouch).pressed) \
				or (e is InputEventMouseButton and (e as InputEventMouseButton).pressed):
			perde.queue_free()
			kutu.queue_free()
			_zorluk_panel = null)

	var pay := MarginContainer.new()
	pay.add_theme_constant_override("margin_left", 26)
	pay.add_theme_constant_override("margin_right", 26)
	pay.add_theme_constant_override("margin_top", 24)
	pay.add_theme_constant_override("margin_bottom", 24)
	kutu.add_child(pay)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	pay.add_child(vb)

	var ad := Label.new()
	ad.text = _vt(v)
	ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.apply_label(ad, "panel_title", _renk("metin_perde", Color("#F4FBFF")), _font)
	vb.add_child(ad)
	var kural := Label.new()
	kural.text = String(_loc.call("varyant_kural", v)) if _loc != null \
		and _loc.has_method("varyant_kural") else ""
	kural.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kural.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.apply_label(kural, "caption", _renk("metin_soluk", Color("#9AA3AA")), _font)
	vb.add_child(kural)

	for z in zs:
		var zs2 := String(z)
		var b := Button.new()
		var yildiz := _ustalik.en_iyi_yildiz(v, zs2)
		var sure := _ustalik.en_iyi_sure(v, zs2)
		var ek := ""
		if sure > 0.0:
			ek = "   %02d:%02d" % [int(sure) / 60, int(sure) % 60]
		b.text = "%s  %s%s" % [_zt(zs2),
			"★".repeat(yildiz) + "☆".repeat(SudokuUstalik.YILDIZ_EN_COK - yildiz), ek]
		b.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.grow_vertical = Control.GROW_DIRECTION_END
		b.add_theme_font_override("font", _font)
		UiKit.apply_button(b, Mozaik.vurgu(v, _renk("vurgu", Color("#2FB5A8"))), "primary")
		b.pressed.connect(func():
			perde.queue_free()
			kutu.queue_free()
			_zorluk_panel = null
			bulmaca_istendi.emit(v, zs2))
		vb.add_child(b)
		var ipucu := Label.new()
		ipucu.text = String(_loc.call("zorluk_kural", zs2)) if _loc != null \
			and _loc.has_method("zorluk_kural") else ""
		ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiKit.apply_label(ipucu, "micro", _renk("metin_soluk", Color("#9AA3AA")), _font)
		vb.add_child(ipucu)

	var kapat := Button.new()
	kapat.text = tr("KAPAT")
	kapat.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
	kapat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# ⚠ BÜYÜME AŞAĞI: panelin ALTINDAKİ düğme `TOUCH_MIN`e büyürken yukarı
	# kayarsa üstündeki ögenin üzerine biner. Depo bu kusuru dört ayrı künye
	# ekranında ödedi (`umuty-dokunma-hedefi`).
	kapat.grow_vertical = Control.GROW_DIRECTION_BEGIN
	kapat.add_theme_font_override("font", _font)
	UiKit.apply_button(kapat, _renk("vurgu", Color("#2FB5A8")), "secondary")
	kapat.pressed.connect(func():
		perde.queue_free()
		kutu.queue_free()
		_zorluk_panel = null)
	vb.add_child(kapat)


func tazele() -> void:
	_insa()
