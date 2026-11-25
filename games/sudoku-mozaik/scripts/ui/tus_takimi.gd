class_name SudokuTusTakimi
extends VBoxContainer
## TUŞ TAKIMI — tek elle erişilebilir alt şerit.
##
## ⚠ `Button.size` BİR İSTEKTİR, ÇİZİLEN BOY DEĞİL. `UiKit.apply_button`
## düğmeyi `TOUCH_MIN` (88 px) değerine büyütür ve büyümenin YARISI kadar
## YUKARI kaydırır. Alt şeritte duran bir tuş bu yüzden ekranın dışına
## taşabilir; `GROW_DIRECTION_BEGIN` büyümeyi yukarı değil aşağı sabitler.
## Depo bu tuzağı beş ayrı yerde ödedi (`umuty-dokunma-hedefi`).
##
## ⚠ RAKAM TUŞU "TÜKENDİ" DİYE GİZLENMEZ, SOLUKLAŞTIRILIR. Gizlenen tuş
## düzeni kaydırır ve oyuncunun kas hafızasını bozar; dokuz tuşun yeri
## oyun boyunca sabit kalır.

signal rakam_basildi(deger: int)
signal sil_basildi()
signal kalem_basildi(acik: bool)
signal geri_basildi()
signal ipucu_basildi()
signal otomatik_kalem_basildi()

const BOSLUK := 10
const SATIR_ESIK := 10          ## bu kadar ve altı tek satır, üstü iki satır

var kalem_kipi := false

var _font: Font
var _vurgu := Color("#43D6C4")
var _n := 9
var _rakam_dugme: Array = []
var _kalem_dugme: Button
var _geri_dugme: Button
var _rakam_izgara: GridContainer


func kur(n: int, font: Font, vurgu: Color) -> void:
	_n = n
	_font = font
	_vurgu = vurgu
	for c in get_children():
		c.queue_free()
	_rakam_dugme.clear()
	add_theme_constant_override("separation", BOSLUK)

	# ── EYLEM SATIRI ──────────────────────────────────────────────────────
	var eylem := HBoxContainer.new()
	eylem.add_theme_constant_override("separation", BOSLUK)
	eylem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(eylem)
	_kalem_dugme = _dugme(tr("KALEM"), "secondary")
	_kalem_dugme.pressed.connect(_kalem_cevir)
	eylem.add_child(_kalem_dugme)
	var oto := _dugme(tr("OTO NOT"), "secondary")
	oto.pressed.connect(func(): otomatik_kalem_basildi.emit())
	eylem.add_child(oto)
	var sil := _dugme(tr("SİL"), "secondary")
	sil.pressed.connect(func(): sil_basildi.emit())
	eylem.add_child(sil)
	_geri_dugme = _dugme(tr("GERİ AL"), "secondary")
	_geri_dugme.pressed.connect(func(): geri_basildi.emit())
	eylem.add_child(_geri_dugme)
	var ipucu := _dugme(tr("İPUCU"), "primary")
	ipucu.pressed.connect(func(): ipucu_basildi.emit())
	eylem.add_child(ipucu)

	# ── RAKAM IZGARASI ────────────────────────────────────────────────────
	# Sütun sayısı ızgara kenarından türer: 16×16'da dokuz tuşluk tek satır
	# 67 px'e düşer ve dokunma hedefinin altına iner. İki satır 135 px verir.
	_rakam_izgara = GridContainer.new()
	_rakam_izgara.columns = n if n <= SATIR_ESIK else int(ceil(n / 2.0))
	_rakam_izgara.add_theme_constant_override("h_separation", BOSLUK)
	_rakam_izgara.add_theme_constant_override("v_separation", BOSLUK)
	_rakam_izgara.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_rakam_izgara)
	for d in range(1, n + 1):
		var b := _rakam_tusu(SudokuTahtaView.etiket(d))
		b.pressed.connect(rakam_basildi.emit.bind(d))
		_rakam_izgara.add_child(b)
		_rakam_dugme.append(b)
	_kalem_gorunum()


func _dugme(metin: String, tur: String) -> Button:
	var b := Button.new()
	b.text = metin
	b.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# ⚠ BÜYÜME AŞAĞI: künyesi dosya başında.
	b.grow_vertical = Control.GROW_DIRECTION_END
	if _font != null:
		b.add_theme_font_override("font", _font)
	UiKit.apply_button(b, _vurgu, tur)
	return b


## ── RAKAM TUŞU = ÇİNİ KARO ───────────────────────────────────────────────
## Tuş takımı tahtayla AYNI malzemeden olmalı. İlk hâlinde tahta sırlı çini
## panoydu, tuşlar jenerik yuvarlatılmış düğme: ekranın iki yarısı iki ayrı
## oyuna ait gibi duruyordu. Artık her tuş, tahtadaki karonun aynısı —
## `mozaik_yuzey.gdshader` kip 1, tek hücrelik ızgara.
##
## Eylem satırı (KALEM/SİL/GERİ AL) BİLEREK koyu kalıyor: hiyerarşi lazım.
## Oyuncunun yüz kez basacağı şey rakam tuşudur; onu öne çıkaran şey öteki
## satırın geri çekilmesi.
func _rakam_tusu(metin: String) -> Button:
	var b := Button.new()
	b.text = metin
	b.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.grow_vertical = Control.GROW_DIRECTION_END
	b.clip_contents = false
	if _font != null:
		b.add_theme_font_override("font", _font)
	b.add_theme_font_size_override("font_size", UiKit.punto("value"))
	if not ResourceLoader.exists("res://shaders/mozaik_yuzey.gdshader"):
		UiKit.apply_button(b, _vurgu, "primary")
		return b
	for yuva in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(yuva, StyleBoxEmpty.new())
	var koyu := UiKit.renk("metin", Color("#141516"))
	b.add_theme_color_override("font_color", koyu)
	b.add_theme_color_override("font_hover_color", koyu)
	b.add_theme_color_override("font_pressed_color", koyu)
	b.add_theme_color_override("font_disabled_color", Color(koyu.r, koyu.g, koyu.b, 0.45))

	var yuz := ColorRect.new()
	yuz.show_behind_parent = true
	yuz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yuz.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/mozaik_yuzey.gdshader")
	m.set_shader_parameter("kip", 1)
	m.set_shader_parameter("n", 1.0)
	m.set_shader_parameter("durum", _tek_karo_durumu())
	m.set_shader_parameter("hucre_px", 90.0)
	m.set_shader_parameter("pano_min", Vector2(0.02, 0.05))
	m.set_shader_parameter("pano_boy", Vector2(0.96, 0.86))
	m.set_shader_parameter("izgara_min", Vector2(0.02, 0.05))
	m.set_shader_parameter("izgara_boy", Vector2(0.96, 0.86))
	m.set_shader_parameter("koseler", 0.16)
	var yuzey := UiKit.renk("panel", Color("#D8DEE2"))
	var yatak := UiKit.renk("kenar", Color("#666A6D"))
	m.set_shader_parameter("pano_ust", yatak.darkened(0.06))
	m.set_shader_parameter("pano_alt", yatak.darkened(0.24))
	m.set_shader_parameter("karo_ust", yuzey.lightened(0.10))
	m.set_shader_parameter("karo_alt", yuzey.darkened(0.11))
	m.set_shader_parameter("derz_renk", UiKit.renk("metin", Color("#141516")).lerp(yatak, 0.30))
	m.set_shader_parameter("oyuk_renk", yuzey.darkened(0.09))
	m.set_shader_parameter("aksan", _vurgu)
	yuz.material = m
	b.add_child(yuz)
	return b


## Tek hücrelik durum dokusu: aksan sırlı dolu karo. Bütün tuşlar aynı
## dokuyu paylaşır — on altı ayrı 1×1 doku üretmek israf olurdu.
static var _tek_doku: ImageTexture = null

static func _tek_karo_durumu() -> ImageTexture:
	if _tek_doku == null:
		var im := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		im.set_pixel(0, 0, Color(0.66, 0.0, 0.0, 0.0))
		_tek_doku = ImageTexture.create_from_image(im)
	return _tek_doku


func _kalem_cevir() -> void:
	kalem_kipi = not kalem_kipi
	_kalem_gorunum()
	kalem_basildi.emit(kalem_kipi)


func kalem_ayarla(acik: bool) -> void:
	kalem_kipi = acik
	_kalem_gorunum()


func _kalem_gorunum() -> void:
	if _kalem_dugme == null:
		return
	# Kip göstergesi METİNDE de var: yalnız renk değiştirmek, renk körü
	# oyuncuya kipin açık olduğunu hiç söylemez.
	_kalem_dugme.text = tr("KALEM ✓") if kalem_kipi else tr("KALEM")
	UiKit.apply_button(_kalem_dugme, _vurgu, "primary" if kalem_kipi else "secondary")


## Tahtadan gelen sayaçlarla tuşları tazeler: tükenen rakam SOLUKLAŞIR.
func sayaclari_tazele(durum: SudokuDurum) -> void:
	if durum == null:
		return
	for i in _rakam_dugme.size():
		var b: Button = _rakam_dugme[i]
		var kalan := durum.kural.n - durum.sayac(i + 1)
		b.disabled = kalan <= 0
		b.modulate = Color(1, 1, 1, 1.0 if kalan > 0 else 0.42)
	if _geri_dugme != null:
		_geri_dugme.disabled = not durum.geri_alinabilir()
