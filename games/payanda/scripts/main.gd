extends Control
## PAYANDA — KÖK DENETLEYİCİ.
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ `UiKit.palet` VE `UiKit.tipografi` STATİKTİR VE OYUN ATAMAZSA KİT
## KENDİ YEDEK RENKLERİNİ KULLANIR
## ═══════════════════════════════════════════════════════════════════════════
## Sudoku'da tam olarak bu atlandı: `assets/palet.tres` yazılmış, ölçülmüş,
## belgelenmişti ama `UiKit.palet` HİÇ atanmadığı için kit mor yedek
## ailesiyle çiziyordu — `figureground.py` 14/15 ekranı eşiğin altında
## ölçtü ve teşhis "karo kontrastı düşük" sanıldı. Gerçek sebep paletin hiç
## OKUNMAMASIYDI. Depodaki en pahalı kusur sınıfı: hiçbir şey yapmayan
## çağrı yolu (`umuty-sessiz-yol-kusurlari`). Aşağıdaki satırlar SİLİNEMEZ.

enum Ekran { SALON, OYUN }

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")
const KAT_SURESI := 0.26          ## bırak → temas animasyonu (s)
const YUKSEK_KAT := 18            ## bu kattan sonra müzik değişir

var _palet: Resource
var _font: Font
var _durum := PayandaDurum.new()
var _ekran := Ekran.SALON
var _salon: PayandaSalon
var _view: PayandaKuleView
var _hud: Control
var _kat_etiket: Label
var _alan_etiket: Label
var _denge_etiket: Label
## ⚠ ETİKETLERİN SABİT YUVALARI — künyesi `_kur_hud()` içinde.
## Kapsayıcı çocuğu gizlenince kardeşleri kaydığı için figür-zemin
## ölçümü geçersiz oluyordu; yuvalar o kaymayı durduruyor.
var _kat_yuva: Control
var _alan_yuva: Control
var _denge_yuva: Control
var _ipucu: Label
var _kip_etiket: Label
var _durakla_dugme: Button
var _perde: Control
var _ses: PayandaSes
var _sb: Node

var _dusuyor := false
var _dusme_t := 0.0
var _bekleyen_x := 0.0


func _ready() -> void:
	# ⚠ SİMGE YEDEK YAZI TİPİ KURULUR — YOKSA SİMGELER SESSİZCE KAYBOLUR.
	# Android 15'ten beri `NotoColorEmoji.ttf` COLRv1 biçiminde ve Godot
	# 4.6.2 onu çizemiyor; sistem yedeğine düşen her simge ekranda GÖRÜNMEZ
	# olur (ölçüldü, `docs/ELLE_TEST_BULGULARI.md` §82). Bu oyun `→ ◄`
	# kullanıyor, yani geri düğmesinin oku bu satır olmadan boş bir kutu.
	# Dokuz oyun bunu çağırıyordu, bu oyun ÇAĞIRMIYORDU
	# (bulundu 2026-11-22, `tools/qa/yol.py` paketlenmemiş yolu gösterince).
	SIMGE_YEDEGI.kur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_sb = get_node_or_null("/root/SaveBus")
	_palet = load("res://assets/palet.tres") if \
			ResourceLoader.exists("res://assets/palet.tres") else null
	_font = ThemeDB.fallback_font
	if ResourceLoader.exists("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf"):
		_font = load("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf")
	# ⚠ KİTE PALETİ VER — künyesi dosya başında.
	UiKit.palet = _palet
	UiKit.tipografi = load("res://assets/tipografi.tres") if \
			ResourceLoader.exists("res://assets/tipografi.tres") else null
	if ResourceLoader.exists("res://assets/hareket.tres"):
		Hareket.etkin = load("res://assets/hareket.tres")

	_ses = PayandaSes.new()
	add_child(_ses)
	# ── BAŞSIZ ARAÇLAR İÇİN EKRAN KANCASI ────────────────────────────────
	# ⚠ `perf.py` ana sahneyi olduğu gibi açıyor; oyun SALONDA başladığı
	# için ölçülen şey menüydü (14 çizim çağrısı). Oysa bütçenin asıl
	# sınandığı yer DOLU KULEDİR: on üç kat, pencereler, işlev rozetleri.
	# Menüyü ölçüp "bütçe tamam" demek, ölçülmeyeni ölçülmüş saymaktır —
	# deponun tekrar eden kusur sınıfı. Araç bir ekran istediyse oradan
	# başla.
	var istek := OS.get_environment("QA_EKRAN")
	if istek == "":
		istek = _bayraktan_ekran()
	if istek != "" and qa_ekran(istek):
		set_process(true)
		return
	_salona_don()
	set_process(true)


# ── EKRANLAR ───────────────────────────────────────────────────────────────
func _temizle() -> void:
	for c in get_children():
		if c == _ses:
			continue
		c.queue_free()
	_salon = null
	_view = null
	_hud = null
	_perde = null
	_kat_etiket = null
	_alan_etiket = null
	_denge_etiket = null
	_kat_yuva = null
	_alan_yuva = null
	_denge_yuva = null
	_ipucu = null


func _salona_don() -> void:
	_temizle()
	_ekran = Ekran.SALON
	_salon = PayandaSalon.new()
	add_child(_salon)
	_salon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_salon.kur(_palet, _font, _kayit_f("en_iyi_alan"),
			int(_kayit_f("en_iyi_kat")))
	_salon.kip_secildi.connect(_oyuna_gir)
	_salon.ayarlar_istendi.connect(_ayarlar_ac)
	_salon.kunye_istendi.connect(_kunye_ac)
	_ses.muzik("salon")


func _oyuna_gir(kip: int, tohum := 0) -> void:
	_temizle()
	_ekran = Ekran.OYUN
	# ⚠ HEDEF SIRASI KAYITTAN GELİR. Kayıtsız bir ilerleme, oyuncunun
	# kazandığı şeyi her açılışta geri alır; depo bunu bir ölçüt sayıyor.
	_view = PayandaKuleView.new()
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kur_hud()
	_durum.basla(kip, int(_kayit_f("hedef_no")), tohum)
	_view.kur(_durum.kule, _durum.vinc, _palet, _font)
	_view.siradaki_ayarla(_durum.siradaki_tip, _durum.siradaki_islev)
	_dusuyor = false
	_tazele()
	_ses.muzik("oyun")


## Etiketi sabit boyutlu bir yuvaya sarar ve yuvayı kapsayıcıya ekler.
## ⚠ YUVA `MOUSE_FILTER_IGNORE`: HUD dokunuşu yutmamalı (payanda'da tam
## ekran bir görünüm STOP'ken oyun oynanamıyordu — `umuty-dokunusu-yutan-gorunum`).
func _etiket_yuvasi(kapsayici: Control, etiket: Label) -> Control:
	var yuva := Control.new()
	yuva.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yuva.custom_minimum_size = etiket.get_minimum_size()
	kapsayici.add_child(yuva)
	etiket.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	yuva.add_child(etiket)
	return yuva


## Yuvanın genişliğini etiketin GÜNCEL metninden tazele.
## ⚠ YALNIZ BÜYÜTÜR. Küçültmek, sayı kısalınca (ör. "KAT 10" → "KAT 9")
## satırın yeniden yerleşmesi demek; HUD oyun sırasında ZIPLAMAZ ve
## figür-zemin ölçümü de kaymaz.
func _yuva_tazele(yuva: Control, etiket: Label) -> void:
	if yuva == null or etiket == null:
		return
	var g := etiket.get_minimum_size()
	if g.x > yuva.custom_minimum_size.x or g.y > yuva.custom_minimum_size.y:
		yuva.custom_minimum_size = Vector2(
				maxf(g.x, yuva.custom_minimum_size.x),
				maxf(g.y, yuva.custom_minimum_size.y))


func _kur_hud() -> void:
	_hud = Control.new()
	add_child(_hud)
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pay := SafeArea.paylar(self)

	var ust := HBoxContainer.new()
	ust.add_theme_constant_override("separation", 12)
	ust.position = Vector2(24.0 + pay.x, pay.y + 18.0)
	_hud.add_child(ust)
	# ⚠ HER ETİKET SABİT BİR YUVANIN İÇİNDE — VE BU BİR ÖLÇÜM GEREĞİ.
	# Etiketler doğrudan `HBoxContainer`ın çocuğu olduğunda, bir tanesini
	# gizlemek KARDEŞLERİNİ YENİDEN YERLEŞTİRİYOR.
	# `tools/qa/figureground.py` figürü `visible = false` yapıp sahneyi
	# yeniden çizerek ölçüyor; kardeşler kayınca ölçtüğü fark artık o
	# figürün maskesi değil, BÜTÜN SATIRIN KAYMASININ İZİ oluyor.
	#
	# Bu sınıf kusur ilmek'te ÖLÇÜLDÜ (2026-11-20): tepsi parçaları
	# doğrudan kapsayıcı çocuğuyken kapı "zemin parlaklığı 0,06" diyordu
	# — gerçek arka plan 0,005 — ve üç figürün ikisini 3:1 eşiğinin
	# ALTINDA gösteriyordu. Sabit yuvalardan sonra zemin 0,005'e,
	# kontrastlar 4,64 · 5,46 · 7,10'a çıktı. Sorun figürlerde değil
	# DÜZENDEYDİ. payanda bu yüzden o kapının listesinde hiç yoktu.
	#
	# ⚠ YUVA GENİŞLİĞİ METİNDEN TÜRÜYOR, SABİT SAYI DEĞİL: "KAT 7" ile
	# "DENGE 100%" aynı kutuya sığmaz ve beş dilin çevirileri Türkçeden
	# uzun. Genişlik `_tazele()` içinde her metin değişiminde
	# tazeleniyor; gizlenen etiketin yuvası SON BİLİNEN boyutunda kalıyor.
	_kat_etiket = _fis(tr("KAT"))
	_alan_etiket = _fis(tr("ALAN"))
	_denge_etiket = _fis(tr("DENGE"))
	_kat_yuva = _etiket_yuvasi(ust, _kat_etiket)
	_alan_yuva = _etiket_yuvasi(ust, _alan_etiket)
	_denge_yuva = _etiket_yuvasi(ust, _denge_etiket)

	# Duraklat düğmesi — dokunma hedefi TOUCH_MIN, sağ üstte.
	_durakla_dugme = Button.new()
	_durakla_dugme.text = "II"
	_durakla_dugme.custom_minimum_size = Vector2(UiKit.TOUCH_MIN,
			UiKit.TOUCH_MIN)
	# ⚠ SAĞ ÜSTE ANCHOR'LA BAĞLANIR. `size.x` burada henüz 0 olabilir;
	# aritmetikle konumlandırmak düğmeyi ekranın soluna atıyordu.
	_durakla_dugme.anchor_left = 1.0
	_durakla_dugme.anchor_right = 1.0
	_durakla_dugme.offset_left = -UiKit.TOUCH_MIN - 24.0 - pay.z
	_durakla_dugme.offset_right = -24.0 - pay.z
	_durakla_dugme.offset_top = pay.y + 18.0
	_durakla_dugme.offset_bottom = pay.y + 18.0 + UiKit.TOUCH_MIN
	_durakla_dugme.grow_vertical = Control.GROW_DIRECTION_END
	_durakla_dugme.mouse_filter = Control.MOUSE_FILTER_STOP
	UiKit.apply_button(_durakla_dugme,
			UiKit.renk("dugme_ikincil", Color("#8A6A2E")), "secondary", _font)
	_durakla_dugme.pressed.connect(_durakla_ac)
	_hud.add_child(_durakla_dugme)

	# ── KİP ŞERİDİ: HEDEF VE GÜNLÜK TOHUMU ──────────────────────────────
	# ⚠ GÜNLÜK KİPTE TOHUM GÖRÜNÜR OLMALI (okey-classic ve aurora-2048 ile
	# aynı desen): oyuncular aynı günün kulesini ancak hangi kule olduğunu
	# görebilirlerse karşılaştırabilir. Hedefli kipte de hedef EKRANDA
	# durmalı — menüde bir kez gösterilip unutulan hedef, hedef değildir.
	# ⚠ ŞERİT İÇERİĞİNE GÖRE GENİŞLER, EKRANI BAŞTAN SONA KAPLAMAZ.
	# `PRESET_TOP_WIDE` ile kurulduğunda kenardan kenara uzanıyordu ve
	# oyunun kendi arayüzü değil İŞLETİM SİSTEMİ çubuğu gibi okunuyordu.
	# Kapsayıcı, beş dilde değişen uzunlukta da ortada tutuyor
	# (`tasma.py` beş dili ölçüyor ve çeviriler Türkçeden uzun).
	var kip_kutu := CenterContainer.new()
	kip_kutu.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	kip_kutu.offset_top = pay.y + 120.0
	kip_kutu.offset_bottom = pay.y + 190.0
	kip_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(kip_kutu)
	_kip_etiket = _fis("")
	_kip_etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kip_etiket.visible = false
	kip_kutu.add_child(_kip_etiket)

	# ⚠ ÖĞRETİCİ METİN EKRANIN ALTINDA VE TEK SATIR: oyuncunun bakacağı yer
	# kule, yazı değil. İlk üç katta görünür, sonra kaybolur.
	_ipucu = Label.new()
	_ipucu.text = tr("Dokun ve katı bırak.")
	_ipucu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ipucu.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_ipucu.position.y = -82.0 - pay.w
	_ipucu.add_theme_font_override("font", _font)
	_ipucu.add_theme_font_size_override("font_size", UiKit.punto("caption"))
	_ipucu.add_theme_color_override("font_color",
			UiKit.renk("metin", Color("#F2F4F7")))
	_hud.add_child(_ipucu)


func _fis(metin: String) -> Label:
	var l := Label.new()
	l.text = metin
	l.add_theme_font_override("font", _font)
	l.add_theme_font_size_override("font_size", UiKit.punto("caption"))
	l.add_theme_color_override("font_color",
			UiKit.renk("metin", Color("#F2F4F7")))
	# ⚠ ARKALIK YETERİNCE AÇIK OLMALI. İlk yazımda zemin rengine %8 beyaz
	# katılmıştı ve fişler gece zemininde GÖRÜNMÜYORDU. Okunurluk
	# `figureground.py` ölçütüdür, estetik tercih değil.
	#
	# ⚠ %22 DE YETMİYORDU — VE BUNU İKİ YIL SONRA ÖLÇTÜK (2026-11-20).
	# Yukarıdaki künye "%8 → %22" düzeltmesini anlatıyor ama o değer HİÇ
	# ÖLÇÜLMEDİ: payanda `figureground.py` kapısının oyun listesinde
	# YOKTU, dolayısıyla kapı bu oyun hakkında hiçbir şey söylemiyordu
	# ("ölçülmedi" ile "temiz" aynı sessizliği üretiyor —
	# `tools/qa/kapsam.py` künyesi). Liste düzeltilip HUD etiketleri
	# ölçülebilir yuvalara alınınca gerçek sayı çıktı: **2,48 · 2,52 ·
	# 2,63 : 1**, üçü de 3:1 eşiğinin ALTINDA.
	#
	# ⚠ ÖLÇÜLEN ŞEY YAZI DEĞİL FİŞ. Yazı rengi #E6EEFF (L=0,86) yani
	# parlak; kapının gördüğü, etiketin ARKASINDAKİ bu koyu fiş ve o fiş
	# gece şehrinden ayrışmıyordu. Yani metin okunuyordu, HUD'un kendisi
	# zemine gömülüyordu.
	#
	# 0,34 KEYFİ DEĞİL VE DAHA FAZLASI YANLIŞ OLURDU — ÖLÇÜLDÜ:
	#   fiş ↔ gece zemini : 3,43 · 3,47 · 3,58 : 1  (grafik öge eşiği 3:1)
	#   yazı ↔ fiş        : 5,42 : 1                (metin eşiği 4,5:1)
	# İki ölçüt AYRI ve her biri kendi seviyesinde karşılanıyor: fiş bir
	# GRAFİK ÖGE (WCAG 1.4.11 → 3:1), üstündeki yazı METİN (→ 4,5:1).
	#
	# ⚠ FİŞİ DAHA ÇOK AÇMAK İKİ ŞEYİ BİRDEN BOZAR: yazı ↔ fiş kontrastını
	# DÜŞÜRÜR (fiş parladıkça beyaz yazıya yaklaşır) ve payanda'nın gece
	# amberi kimliğinden çalar. 0,34 iki eşiği de geçen EN KÜÇÜK değer.
	#
	# ⚠ TAHMİNİM FAZLA İYİMSERDİ, KAYDA GEÇSİN: fiş parlaklığından
	# türettiğim model 0,34 için 4,4:1 öngörüyordu, ölçülen 3,43 çıktı.
	# Model, parlak yazının kutudaki payının fiş parlaklığıyla
	# ÖLÇEKLENDİĞİNİ varsayıyordu; ölçeklenmiyor. Hesap yön verir,
	# KARARI ÖLÇÜM verir.
	var sb := StyleBoxFlat.new()
	sb.bg_color = UiKit.renk("zemin", Color("#0B0E14")).lerp(
			Color(1, 1, 1, 1), 0.34)
	sb.bg_color.a = 0.92
	sb.border_color = UiKit.renk("kenar", Color("#4A5468")).lightened(0.25)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(10)
	l.add_theme_stylebox_override("normal", sb)
	return l


# ── OYUN DÖNGÜSÜ ───────────────────────────────────────────────────────────
func _process(dt: float) -> void:
	if _ekran != Ekran.OYUN or _view == null or _perde != null:
		return
	if _dusuyor:
		_dusme_t += dt / KAT_SURESI
		_view.dusme_t = _dusme_t
		if _dusme_t >= 1.0:
			_dusuyor = false
			_view.dusen_kat = -1
			_temas()
		return
	_durum.vinc.ilerle(dt)
	_view.siradaki_ayarla(_durum.siradaki_tip, _durum.siradaki_islev)


func _gui_input(e: InputEvent) -> void:
	if _ekran != Ekran.OYUN or _dusuyor or _perde != null:
		return
	if _durum.kule.devrildi:
		return
	var bas: bool = (e is InputEventScreenTouch and e.pressed) \
			or (e is InputEventMouseButton and e.pressed
				and e.button_index == MOUSE_BUTTON_LEFT)
	if bas:
		_birak()
		accept_event()


func _birak() -> void:
	# ⚠ BIRAK → TEMAS < 80 ms OLMALI (GDD §7) AMA DÜŞÜŞ GÖRÜNMELİ.
	# İkisi çelişir gibi durur; çelişmez: ölçülen şey GİRDİ GECİKMESİDİR,
	# yani dokunuşla tepkinin BAŞLAMASI arasındaki süre. Vinç dokunulduğu
	# ANDA durur, kanca parlar, ses çalar, titreşim gider — hepsi aynı
	# karede. Düşüş animasyonu ondan SONRA akar.
	_durum.vinc.duruyor = true
	_bekleyen_x = _durum.vinc.x()
	_dusuyor = true
	_dusme_t = 0.0
	_view.dusen_kat = _durum.siradaki_tip
	_view.dusme_x = _bekleyen_x
	_view.dusme_t = 0.0
	_ses.cal("birak")
	Hareket.dokun("hafif")
	_view.parlat()


func _temas() -> void:
	# ⚠ ÖNCE DENGEYİ OKU, SONRA KATI KOY. `islev_carpani()` kat eklendikten
	# sonra değişiyor; "denge yeni mi sağlandı" sorusu ancak ÖNCESİ ve
	# SONRASI karşılaştırılarak cevaplanır.
	var onceki_denge := _durum.kule.islev_carpani()
	var en := _durum.birak(_bekleyen_x)
	var oran := clampf(en / PayandaKule.TABAN_GENISLIK, 0.0, 1.0)
	_view.sarsinti = 0.35 if _durum.kule.devrildi else clampf(
			(1.0 - oran) * 0.5, 0.05, 0.3)
	if _durum.son_bosa_dustu:
		# Blok temelin yanına düştü: kule yok, devrilme yok. Geri bildirim
		# yine de VAR — sessiz bir ıska "dokunuşum işlemedi mi?" dedirtir.
		_ses.temas(0.0)
		Hareket.dokun("orta")
		_tazele()
		return
	if _durum.kule.devrildi:
		_ses.cal("devrildi")
		_ses.muzik("bitis")
		_tazele()
		_bitis_ac()
		return
	# ÜÇ KANAL: ses hizalamayı PERDEYLE söyler, titreşim SERTLİKLE söyler,
	# ekrandaki çubuk GENİŞLİKLE söyler (GDD §7).
	_ses.temas(oran)
	var yeni_denge := _durum.kule.islev_carpani()
	if yeni_denge > onceki_denge and yeni_denge > 1.20:
		_ses.cal("denge", -3.0)
	if _durum.hedef_tamam():
		_ses.cal("hedef")
		_hedef_ac()
		return
	# Yükseklik KULAKTAN duyulsun: yukarıda müzik değişir.
	_ses.muzik("yuksek" if _durum.kule.kat >= YUKSEK_KAT else "oyun")
	Hareket.dokun("orta" if oran < 0.80 else "hafif")
	_tazele()


func _tazele() -> void:
	if _kat_etiket == null:
		return
	var k := _durum.kule
	_kat_etiket.text = "%s %d" % [tr("KAT"), k.kat]
	_alan_etiket.text = "%s %.1f" % [tr("ALAN"), k.alan]
	# ⚠ YÜZDE HAM ÇARPANDAN TÜRETİLMEZ — İKİ YANLIŞI BİRDEN ÜRETİYORDU.
	# Eski satır `carpan / 1.35` idi:
	#   · KAT 0'da model nötr 1,0 döndürüyor → ekranda "DENGE 74%".
	#     Hiç kat yokken dengenin %74 olması oyuncuya ANLAMSIZ bir
	#     başlangıç durumu bildiriyordu (referans karesinde görüldü:
	#     `payanda__main__oyun.png`, KAT 0 · ALAN 0.0 · DENGE 74%).
	#   · Çarpanın tabanı 0,40; yani en kötü denge bile %30 görünüyordu ve
	#     göstergenin ALT ÜÇTE BİRİ hiç kullanılmıyordu. Gösterge kendi
	#     aralığı hakkında yanlış bilgi veriyordu.
	# Artık aralık [TABAN, TEPE] → [%0, %100] ve KAT 0'da sayı yerine
	# tire var: olmayan bir durumu sayıyla bildirmektense BİLDİRMEMEK.
	if k.kat == 0:
		_denge_etiket.text = "%s —" % tr("DENGE")
	else:
		var ac: float = (k.islev_carpani() - PayandaKule.CARPAN_TABAN) \
				/ (PayandaKule.CARPAN_TEPE - PayandaKule.CARPAN_TABAN)
		_denge_etiket.text = "%s %d%%" % [tr("DENGE"),
				int(round(clampf(ac, 0.0, 1.0) * 100.0))]
	_yuva_tazele(_kat_yuva, _kat_etiket)
	_yuva_tazele(_alan_yuva, _alan_etiket)
	_yuva_tazele(_denge_yuva, _denge_etiket)
	if _kip_etiket != null:
		match _durum.kip:
			PayandaDurum.Kip.HEDEFLI:
				_kip_etiket.visible = true
				_kip_etiket.text = "%s · %s" % [tr("HEDEF"),
						_durum.hedef_metni()]
			PayandaDurum.Kip.GUNLUK:
				_kip_etiket.visible = true
				_kip_etiket.text = "%s · %s" % [tr("GÜNLÜK"),
						_durum.gun_etiketi()]
			_:
				_kip_etiket.visible = false
	if _ipucu != null:
		_ipucu.visible = k.kat < 3 and not k.devrildi
		if k.kat == 1:
			_ipucu.text = tr("Tam ortaya denk gelirse kule GENİŞ kalır.")
		elif k.kat == 2:
			_ipucu.text = tr("Üç işlevi dengele: pencereler yanar.")


# ── PERDELER ───────────────────────────────────────────────────────────────
## ⚠ TEK PERDE KURUCUSU. Dört perde (ayarlar · künye · duraklat · bitiş)
## aynı iskeleti paylaşır; dördünü ayrı yazmak dördünde ayrı hizalama ve
## dokunma hatası demekti. `ortusme.py` opak panelleri sayıyor.
func _perde_kur(baslik: String) -> VBoxContainer:
	_perde = Control.new()
	add_child(_perde)
	_perde.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_perde.mouse_filter = Control.MOUSE_FILTER_STOP
	var fon := ColorRect.new()
	_perde.add_child(fon)
	fon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fon.color = UiKit.perde_renk(0.78)
	fon.mouse_filter = Control.MOUSE_FILTER_STOP

	# ⚠ PANEL İÇERİĞİNE GÖRE BÜYÜR, SABİT BOYLA DEĞİL. Sabit 660 px
	# yükseklikte bitiş perdesinin altında boş bir blok kalıyordu; dört
	# perdenin içeriği farklı uzunlukta ve hepsini aynı kutuya sokmak
	# ikisinde boşluk, birinde taşma demekti (`tasma.py` beş dili ölçüyor
	# ve çeviriler Türkçeden uzun).
	var orta := CenterContainer.new()
	_perde.add_child(orta)
	orta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	orta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 0)
	UiKit.apply_panel(panel, UiKit.renk("zemin_alt", Color("#161B26")))
	orta.add_child(panel)

	var ic := MarginContainer.new()
	ic.add_theme_constant_override("margin_left", 28)
	ic.add_theme_constant_override("margin_right", 28)
	ic.add_theme_constant_override("margin_top", 26)
	ic.add_theme_constant_override("margin_bottom", 26)
	panel.add_child(ic)
	var sutun := VBoxContainer.new()
	sutun.add_theme_constant_override("separation", 16)
	sutun.alignment = BoxContainer.ALIGNMENT_CENTER
	ic.add_child(sutun)

	var b := Label.new()
	b.text = baslik
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_font_override("font", _font)
	## ⚠ ROL "heading" DEĞİL "panel_title". `heading` diye bir rol YOK ve
	## `UiKit.punto()` tanımsız rolde sessizce GÖVDEYE (30) düşüyor: perde
	## başlığı gövde metniyle aynı puntoya iniyordu, yani başlık BAŞLIK gibi
	## okunmuyordu. `push_warning` yalnız düzenleyici günlüğüne yazar,
	## başsız koşuda kimse görmez — kapı `tools/qa/rol.py` ile kuruldu.
	b.add_theme_font_size_override("font_size", UiKit.punto("panel_title"))
	b.add_theme_color_override("font_color",
			UiKit.renk("metin", Color("#F2F4F7")))
	sutun.add_child(b)
	return sutun


func _perde_kapat() -> void:
	if _perde != null:
		_perde.queue_free()
		_perde = null


func _dugme(sutun: VBoxContainer, metin: String, tur := "secondary") -> Button:
	var b := Button.new()
	b.text = metin
	b.custom_minimum_size = Vector2(0, UiKit.TOUCH_MIN)
	# ⚠ BÜYÜME AŞAĞI: `UiKit.apply_button` düğmeyi TOUCH_MIN'e büyütür ve
	# büyümenin YARISI kadar YUKARI kaydırır; depo bu tuzağı beş ayrı yerde
	# ödedi (`umuty-dokunma-hedefi`).
	b.grow_vertical = Control.GROW_DIRECTION_END
	UiKit.apply_button(b, UiKit.renk("vurgu", Color("#E0A33E")), tur, _font)
	b.pressed.connect(func(): _ses.cal("dugme"))
	sutun.add_child(b)
	return b


func _ayarlar_ac() -> void:
	_perde_kapat()
	var s := _perde_kur(tr("AYARLAR"))
	# ⚠ ANAHTARLAR DÖNGÜDEN DEĞİL, TEK TEK VE HARFİ HARFİNE YAZILIR.
	#
	# İlk yazımda üç ayar bir döngüyle kuruluyordu ve yazma çağrısı
	# `_kayit_yaz(ad, ...)` biçimindeydi — `ad` bir DEĞİŞKEN. Kod
	# çalışıyordu ama `tools/qa/olu_anahtar.py` üç anahtarı da "okunuyor,
	# hiç yazılmıyor" diye raporladı: değişkenle kurulan anahtar hiçbir
	# tarayıcıya görünmez. Aynı tuzağın varlık yolu biçimi deponun
	# künyelerinde duruyor (`umuty-olu-varlik-taramasi-tuzagi`).
	#
	# Çözüm aracı gevşetmek değil KODU ÖLÇÜLEBİLİR yazmaktır: üç satır
	# uzadı, karşılığında ayarların gerçekten yazıldığı KANITLANABİLİR
	# oldu. Deponun en pahalı kusur sınıfı tam buydu — sudoku'da ayar
	# `haptik_on` yazarken motor `haptic_on` okuyordu ve titreşim ayarı
	# hiçbir şey yapmıyordu; hiçbir test görmedi (`umuty-olu-anahtar`).
	var b_ses := _dugme(s, "")
	_ayar_yaz(b_ses, "ses_acik", "SES")
	b_ses.pressed.connect(func():
		_kayit_yaz("ses_acik", not _kayit_b("ses_acik"))
		_ayar_yaz(b_ses, "ses_acik", "SES")
		_ses.seviyeleri_uygula())
	var b_muzik := _dugme(s, "")
	_ayar_yaz(b_muzik, "muzik_acik", "MÜZİK")
	b_muzik.pressed.connect(func():
		_kayit_yaz("muzik_acik", not _kayit_b("muzik_acik"))
		_ayar_yaz(b_muzik, "muzik_acik", "MÜZİK")
		_ses.seviyeleri_uygula())
	var b_hap := _dugme(s, "")
	_ayar_yaz(b_hap, "haptic_on", "TİTREŞİM")
	b_hap.pressed.connect(func():
		# ⚠ ANAHTAR ADI MOTORUNKİYLE BİREBİR AYNI: `Hareket.haptik_acik()`
		# tam olarak "haptic_on" okuyor. Bir harf farkı ayarı sessizce
		# ölü bırakır.
		_kayit_yaz("haptic_on", not _kayit_b("haptic_on"))
		_ayar_yaz(b_hap, "haptic_on", "TİTREŞİM"))
	var dil := _dugme(s, "%s · %s" % [tr("DİL"), Loc.locale_name()])
	dil.pressed.connect(func():
		Loc.toggle()
		_perde_kapat()
		_ayarlar_ac())
	# ── VERİLERİ SIFIRLA — İKİ DOKUNUŞ ONAYI ────────────────────────────────
	#
	# `docs/PRIVACY_POLICY.md` oyuncuya yerel kaydını oyun İÇİNDEN
	# silebileceğini söylüyor. 2026-11-20'de ölçüldü: bu denetim sekiz oyunda
	# VARDI, üçünde (`ilmek` · `payanda` · `sudoku-mozaik`) YOKTU — yani
	# politika tutulmayan bir söz veriyordu.
	# `addons/umuty_engine/autoload/save_bus.gd` künyesi bu sınıfı şöyle
	# tarif ediyor: KVKK/GDPR'de silme hakkının bir MEKANİZMASI olmalı,
	# çalışmayan düğme o yükümlülüğü karşılamaz. OLMAYAN DÜĞME DE KARŞILAMAZ.
	#
	# İKİ ADIM ŞART: geri alınamaz ve onay kutusu yok. İlk dokunuş düğmeyi
	# UYARIYA çevirir, ikincisi siler. En iyi yaşanabilir alan skoru
	# saatlerin karşılığıdır; tek dokunuşla gitmemeli.
	#
	# ⚠ SİLDİKTEN SONRA EKRAN YENİDEN KURULMAK ZORUNDA. Kayıt gidince salonda
	# eski en iyi skorun durması "silinmedi" izlenimi verir — oyuncu için
	# sonuç çalışmayan düğmeyle aynıdır.
	var sil_hazir := [false]
	var b_sil := _dugme(s, tr("VERİLERİ SIFIRLA"))
	b_sil.pressed.connect(func():
		if not sil_hazir[0]:
			sil_hazir[0] = true
			b_sil.text = tr("EMİN MİSİN? DOKUN")
			return
		if _sb != null and _sb.has_method("wipe"):
			_sb.call("wipe")
		get_tree().reload_current_scene())
	_dugme(s, tr("KAPAT"), "primary").pressed.connect(_perde_kapat)


func _ayar_yaz(b: Button, anahtar: String, etiket: String) -> void:
	# ⚠ DURUM YAZIYLA DA TAŞINIR, YALNIZ RENKLE DEĞİL: renk körü oyuncuya
	# açık/kapalı farkı yalnız renkle söylenemez.
	b.text = "%s · %s" % [tr(etiket),
			tr("AÇIK") if _kayit_b(anahtar) else tr("KAPALI")]


func _kunye_ac() -> void:
	_perde_kapat()
	var s := _perde_kur(tr("KÜNYE"))
	for metin in ["\"Payanda\" bir yapıyı ayakta tutan destektir.",
				  "Tüm ses ve görseller bu depoda üretildi."]:
		var l := Label.new()
		l.text = tr(metin)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", _font)
		l.add_theme_font_size_override("font_size", UiKit.punto("body"))
		l.add_theme_color_override("font_color",
				UiKit.renk("metin_soluk", Color("#A7B0C0")))
		s.add_child(l)
	_gizlilik_blogu(s)
	_dugme(s, tr("KAPAT"), "primary").pressed.connect(_perde_kapat)


## ⚠ GİZLİLİK METNİ OYUNUN İÇİNDE DE OLMAK ZORUNDA — ve bu bir BAĞLANTI
## DEĞİL, METİN. KVKK md. 10 veri sorumlusunun KİMLİĞİNİ bildirmeyi ister;
## "veri toplamıyoruz" demek bunu TEK BAŞINA karşılamaz, oyuncunun
## başvuracağı bir muhatap belli olmalı. Payanda bu metin olmadan "yayına
## hazır" sayılıyordu; `magaza.py` 2026-11-19'da eksiği bildirdi.
##
## ⚠ URL YAZILMAZ. Gizlilik politikasının barındırma ADRESİ henüz yok
## (`docs/PRIVACY_POLICY.md` bunu kendi içinde açık iş olarak taşıyor).
## Uydurma bir adres mağaza incelemesinde ÖLÜ BAĞLANTI olurdu; bu yüzden
## metnin özü oyunun İÇİNDE, tam hâliyle duruyor. Adres yayımlandığında
## buraya bağlantı EKLENİR, bu metin KALDIRILMAZ.
##
## Satırlar sudoku-mozaik ve ilmek ile BİREBİR aynı anahtarlar: üç oyunda
## üç ayrı metin, üç ayrı yerde eskiyen üç ayrı taahhüt demekti.
##
## ⚠ PUNTO `caption`, ARALIK 6: blok yedi satır ve `body` puntoda perde
## beş dilde ekrandan taşıyordu. Blok kendi kutusunda duruyor ki yedi
## satır tek bir okuma birimi gibi görünsün, künyenin geri kalanı değil.
func _gizlilik_blogu(sutun: VBoxContainer) -> void:
	var kutu := VBoxContainer.new()
	kutu.add_theme_constant_override("separation", 6)
	sutun.add_child(kutu)
	for metin in [tr("— GİZLİLİK —"),
				  tr("Bu oyun HİÇBİR kişisel veri toplamaz."),
				  tr("İnternet bağlantısı kullanılmaz; analiz yoktur."),
				  tr("Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider."),
				  tr("Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz."),
				  tr("Veri sorumlusu: Umut Amal · Türkiye"),
				  "umutamalusa@gmail.com"]:
		var l := Label.new()
		l.text = String(metin)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", _font)
		l.add_theme_font_size_override("font_size", UiKit.punto("caption"))
		# Başlık vurguda, gövde soluk metinde. İKİSİNİN DE zemine karşı
		# kontrastı `acilis_test.gd` içinde her koşuda ölçülüyor (≥ 4,5:1);
		# yeni bir renk uydurmak o kapının dışına çıkmak olurdu.
		l.add_theme_color_override("font_color",
				UiKit.renk("vurgu", Color("#E0A33E")) if String(metin).begins_with("—")
				else UiKit.renk("metin_soluk", Color("#A7B0C0")))
		kutu.add_child(l)


func _durakla_ac() -> void:
	if _ekran != Ekran.OYUN:
		return
	_perde_kapat()
	_durum.vinc.duruyor = true
	var s := _perde_kur(tr("DURAKLAT"))
	_dugme(s, tr("DEVAM"), "primary").pressed.connect(func():
		_perde_kapat()
		_durum.vinc.duruyor = false)
	_dugme(s, tr("YENİDEN")).pressed.connect(func():
		_perde_kapat()
		_oyuna_gir(_durum.kip))
	_dugme(s, tr("AYARLAR")).pressed.connect(_ayarlar_ac)
	_dugme(s, tr("ÇIK")).pressed.connect(func():
		_perde_kapat()
		_salona_don())


## Hedef tamamlandı — sıradaki hedefe geç.
## ⚠ OYUN BURADA BİTMEZ, HEDEF BİTER. Kule ayakta; oyuncu isterse devam
## eder (sonsuz gibi) ya da sıradaki hedefe geçer. Ayakta duran bir kuleyi
## "kazandın" diye yıkmak, oyunun fantezisine (yıkmadan dik tutmak) ters.
func _hedef_ac() -> void:
	_perde_kapat()
	_durum.vinc.duruyor = true
	var sonraki := mini(_durum.hedef_no + 1, PayandaDurum.HEDEFLER.size() - 1)
	if sonraki > int(_kayit_f("hedef_no")):
		_kayit_yaz("hedef_no", float(sonraki))
	var s := _perde_kur(tr("TAMAMLANDI"))
	var k := _durum.kule
	var l := Label.new()
	l.text = "%s %d · %s %.1f" % [tr("KAT"), k.kat, tr("ALAN"), k.alan]
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", _font)
	l.add_theme_font_size_override("font_size", UiKit.punto("body"))
	l.add_theme_color_override("font_color",
			UiKit.renk("metin", Color("#F2F4F7")))
	s.add_child(l)
	if _durum.hedef_no < PayandaDurum.HEDEFLER.size() - 1:
		_dugme(s, tr("HEDEF"), "primary").pressed.connect(func():
			_perde_kapat()
			_oyuna_gir(PayandaDurum.Kip.HEDEFLI))
	_dugme(s, tr("DEVAM")).pressed.connect(func():
		_perde_kapat()
		_durum.vinc.duruyor = false)
	_dugme(s, tr("ÇIK")).pressed.connect(func():
		_perde_kapat()
		_salona_don())


func _bitis_ac() -> void:
	_perde_kapat()
	var k := _durum.kule
	var rekor := k.alan > _kayit_f("en_iyi_alan")
	if rekor:
		_kayit_yaz("en_iyi_alan", k.alan)
		_kayit_yaz("en_iyi_kat", float(k.kat))
		_ses.cal("rekor")
	var s := _perde_kur(tr("DEVRİLDİ"))
	# ⚠ ÇÖKÜŞ %100 OKUNUR SEBEPLİ OLMALI (GDD §7). Oyuncu neden
	# devrildiğini TAHMİN ETMEMELİ; sebebin iki sayısı ekranda.
	for metin in [tr("Son kat %s birim kaydı.") % ("%.2f" % absf(k.son_kayma)),
				  tr("Kesilen genişlik: %s") % ("%.2f" % k.son_kesilen),
				  "%s %d · %s %.1f" % [tr("KAT"), k.kat, tr("ALAN"), k.alan]]:
		var l := Label.new()
		l.text = metin
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_override("font", _font)
		l.add_theme_font_size_override("font_size", UiKit.punto("body"))
		l.add_theme_color_override("font_color",
				UiKit.renk("metin", Color("#F2F4F7")))
		s.add_child(l)
	if rekor:
		var r := Label.new()
		r.text = tr("YENİ REKOR")
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.add_theme_font_override("font", _font)
		## ⚠ AYNI KUSUR (bkz. perde başlığı). Burada rol `value`: sayı/skor
		## kademesi (42) — perde başlığının (46) BİR kademe altında, gövdenin
		## (30) üstünde. Rekor satırı başlıkla yarışmamalı, ondan sonra
		## okunmalı.
		r.add_theme_font_size_override("font_size", UiKit.punto("value"))
		r.add_theme_color_override("font_color",
				UiKit.renk("vurgu", Color("#E0A33E")))
		s.add_child(r)
	_dugme(s, tr("TEKRAR DENE"), "primary").pressed.connect(func():
		_perde_kapat()
		_oyuna_gir(_durum.kip))
	_dugme(s, tr("ÇIK")).pressed.connect(func():
		_perde_kapat()
		_salona_don())


# ── KAYIT ──────────────────────────────────────────────────────────────────
func _kayit_f(anahtar: String) -> float:
	if _sb != null and _sb.has_method("get_value"):
		return float(_sb.call("get_value", anahtar, 0.0))
	return 0.0


func _kayit_b(anahtar: String) -> bool:
	if _sb != null and _sb.has_method("get_value"):
		return bool(_sb.call("get_value", anahtar, true))
	return true


func _kayit_yaz(anahtar: String, deger) -> void:
	if _sb != null and _sb.has_method("set_value"):
		_sb.call("set_value", anahtar, deger)


# ── QA KANCALARI ───────────────────────────────────────────────────────────
## ⚠ `bool` DÖNDÜRMEK ZORUNDA. `tools/qa/shoot.gd` dönüş değerine bakıyor;
## void dönen bir kanca "ekran açılamadı" sayılır ve kare HİÇ ALINMAZ
## (sessizce None döner) — kanca var, kapı yok.
##
## ⚠ BU ADLARIN `tools/qa/visual.py` HEDEF LİSTESİNDE DE OLMASI GEREKİR.
## Kanca tek başına bir kapı değildir; listelenmeyen ekran hiç ölçülmez.
## ⚠ QA EKRANLARI SABİT TOHUMLA KURULUR.
## "Sonsuz" kipi tohumu duvar saatinden alıyor (doğru oynanış kararı) ama
## yakalama için felaket: her koşuda BAŞKA bir kule, başka kat tipleri,
## başka vinç fazı. `visual.py` farkı gürültü sayıp sahne eşiğini 0,18'e
## kalibre ediyordu — o eşikte referans hiçbir şey ölçmez.
const QA_TOHUM := 20261112


## ⚠ QA EKRANLARINDA VİNÇ DURDURULUR. Yakalama 90 kare "oturma" süresi
## bekliyor ve o süre boyunca `_process` gerçek `dt` ile koşuyor: vinç
## salınıyor, asılı kat her koşuda BAŞKA bir yerde yakalanıyor.
## `visual.py` farkı gürültü sayıp sahne eşiğini 0,19'a kalibre ediyordu —
## o kadar yüksek bir eşik referansı işlevsiz kılar, gerçek bir gerileme
## de altında kalır (aynı tuzak night-hunt'ta bir kez ödendi).
func _qa_dondur() -> void:
	_durum.vinc.duruyor = true
	if _view != null:
		_view.kamerayi_otur()


## Cihazda ölçüm ekranı istemenin TEK çalışan yolu.
##
## ⚠ ANDROID'DE ORTAM DEĞİŞKENİ DE KOMUT SATIRI DA OYUNA ULAŞMIYOR.
## Depo bunu bir kez ölçtü: `QA_EKRAN=kule adb shell am start …` ve
## `--ek-args` denendi, ikisi de sessizce hiçbir şey yapmadı — oyun
## salonda açıldı ve mağaza karesi menü oldu. Çalışan yol, uygulamanın
## kendi `files/` dizinine `run-as` ile yazılan bir dosyadır
## (`umuty-android-qa-kancasi`). `tools/qa/magaza_kare.py` bayrakları
## virgülle ayırarak oraya yazıyor.
##
## ⚠ YALNIZ HATA AYIKLAMA DERLEMESİNDE. Yayın derlemesinde bu yol ölüdür;
## aksi hâlde cihazdaki bir dosya oyunun açılış ekranını değiştirebilirdi.
const BAYRAK_EKRAN := "--payanda-ekran="


func _bayraktan_ekran() -> String:
	if not OS.is_debug_build():
		return ""
	if not FileAccess.file_exists("user://.qa_bayrak"):
		return ""
	var f := FileAccess.open("user://.qa_bayrak", FileAccess.READ)
	if f == null:
		return ""
	var ham := f.get_as_text()
	f.close()
	for parca in ham.split(","):
		var tek := parca.strip_edges()
		if tek.begins_with(BAYRAK_EKRAN):
			return tek.substr(BAYRAK_EKRAN.length())
	return ""


func qa_ekran(ad: String) -> bool:
	match ad:
		"salon":
			_salona_don()
			return true
		"oyun":
			_oyuna_gir(PayandaDurum.Kip.SONSUZ, QA_TOHUM)
			_qa_dondur()
			return true
		"hedef":
			_oyuna_gir(PayandaDurum.Kip.HEDEFLI, QA_TOHUM)
			_kule_kur(9)
			_qa_dondur()
			return true
		"gunluk":
			# ⚠ HEDEFLİ EKRANINDAN GÖRÜNÜR BİÇİMDE FARKLI OLMALI. İkisi de
			# 7-9 katlık kule gösterdiğinde mağaza listelemesinde iki slot
			# aynı resmi harcıyordu (`release_gate` fark 0,018 ile
			# "GÖZLE bak" dedi ve haklıydı). Günlük kipi daha YÜKSEK bir
			# kule ve farklı bir tohumla gösteriliyor: aynı oyunun başka
			# bir ânı.
			# ⚠ ÜÇÜNCÜ KEZ AYARLANDI ve sebebi her seferinde ÖLÇÜLDÜ.
			# Önce 7 kat (hedefli ekranıyla fark 0,018), sonra 19 kat
			# (bu sefer KULE ekranıyla fark 0,020) — iki mağaza slotu
			# aynı resmi harcıyordu. Günlük kipi artık oyunun BAŞKA BİR
			# ÂNINI gösteriyor: işin başı, temel ve şehir görünürken.
			_oyuna_gir(PayandaDurum.Kip.GUNLUK, QA_TOHUM + 7717)
			_kule_kur(3)
			_qa_dondur()
			return true
		"kule_tam":
			# ⚠ EN KÖTÜ DURUM ÖLÇÜLSÜN DİYE VAR. `GORUNUR_KAT` ekranda
			# çizilen kat sayısını 14'e sabitliyor; teoride 60 katlık bir
			# kule de aynı maliyete çıkmalı. "Olmalı" yetmez — ölçülür.
			_oyuna_gir(PayandaDurum.Kip.SONSUZ, QA_TOHUM)
			_kule_kur(45)
			_qa_dondur()
			return true
		"kule":
			_oyuna_gir(PayandaDurum.Kip.SONSUZ, QA_TOHUM)
			_kule_kur(13)
			_qa_dondur()
			return true
		"ayarlar":
			_oyuna_gir(PayandaDurum.Kip.SONSUZ, QA_TOHUM)
			_qa_dondur()
			_ayarlar_ac()
			return true
		"kunye":
			_salona_don()
			_kunye_ac()
			return true
		"durakla":
			_oyuna_gir(PayandaDurum.Kip.SONSUZ, QA_TOHUM)
			_kule_kur(6)
			_qa_dondur()
			_durakla_ac()
			return true
		"bitis":
			_oyuna_gir(PayandaDurum.Kip.SONSUZ, QA_TOHUM)
			_kule_kur(5)
			_durum.birak(9.0)
			_tazele()
			_qa_dondur()
			_bitis_ac()
			return true
		_:
			return false


## Nişancı oyuncu: her katı alt katın merkezine yakın bırakır. Sapma
## KÜÇÜK ve DETERMİNİSTİK — mükemmel bir kule gerçek oynanışı temsil
## etmez ve görsel tabanı yanıltırdı.
func _kule_kur(kac: int) -> void:
	for i in kac:
		var m := _durum.kule.merkez()
		_durum.birak(m + sin(float(i) * 1.7) * 0.055)
	_tazele()
	# ⚠ KAMERAYI OTURT: yumuşatılmış takip ölçümü belirlenimsiz yapıyor.
	_view.kamerayi_otur()


## ⚠ BU KANCA BU OYUNDA EKSİK ÖLÇER — BİLEREK VE KAYITLI.
##
## `figureground.py` figürleri TEK TEK GİZLEYİP arkalarını ölçüyor. Bu
## oyunun figürleri (vinç rayı, asılı blok, kulenin tepe katı) ayrı düğüm
## DEĞİL; hepsi `kule_view.gd` içindeki tek bir `_draw()` çağrısında
## çiziliyor — tasarım kararı, çizim bütçesi bu oyunun kısıtı (GDD §8).
## Gizlenebilecek bir düğüm yok, dolayısıyla o yöntem burada çalışmaz.
##
## `_view`i listeye koymak ÇÖZÜM DEĞİLDİ ve bir süre öyle duruyordu:
## `_view` tam ekran bir Control, ekran dikdörtgeni BÜTÜN EKRAN, yani
## "figürün arkası" diye ölçülecek bir şey kalmıyor. Yeşil ya da kırmızı,
## çıkan sayı anlamsız olurdu.
##
## Doğru çözüm, görünümün figür DİKDÖRTGENLERİNİ bildirmesi ve sondanın
## gizleme yerine ÇEVRE HALKASINI örneklemesi (künyesi
## `docs/KALAN_ISLER.md` §0z-az). O yol açılana kadar bu kapı payanda
## hakkında YARGI VERMİYOR — ve bunu açıkça söylüyor.
func qa_figure_nodes() -> Array:
	var out: Array = []
	for l in [_kat_etiket, _alan_etiket, _denge_etiket]:
		if l != null:
			out.append(l)
	return out
