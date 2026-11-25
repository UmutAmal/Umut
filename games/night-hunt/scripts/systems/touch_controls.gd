extends CanvasLayer
## DOKUNMATİK KONTROL — oyunun telefonda oynanabilmesini sağlayan katman.
##
## NOT — `class_name` KULLANILMIYOR, BİLEREK. Bu dosya editör dışında yaratıldı;
## Godot `class_name`leri yalnız proje taranırken `global_script_class_cache.cfg`
## dosyasına yazar. Kayıt olmadan `TouchControls.new()` çözülemez, `main.gd`
## derlenmez ve oyun sessizce açılmaz — ölçüldü: üç test zaman aşımına düştü,
## hata mesajı vermeden. `preload()` bu tuzağa hiç düşmez ve taşınabilirdir.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — BU OYUN TELEFONDA HİÇ OYNANAMIYORDU
## ═══════════════════════════════════════════════════════════════════════════
##
## Ölçüm (2026-08-19): night-hunt'ta girdi yollarının TAMAMI masaüstüne aitti.
##   hareket : Input.get_axis("ui_left","ui_right")   → klavye
##   zıplama : ui_up                                   → klavye
##   nişan   : get_global_mouse_position()             → fare
##   ateş    : fare sol tuş / ui_accept                → fare+klavye
##   şarjör  : KEY_R                                   → klavye
##   silah   : fare tekerleği / KEY_1..3               → fare+klavye
## Yani mobil bir oyun olarak tasarlanmış bir oyunda mobil girdi SIFIRDI.
## İçerik eklemenin bir anlamı yoktu; oyun açılıp hiçbir şey yapılamıyordu.
##
## ═══════════════════════════════════════════════════════════════════════════
## ŞEMA NEREDEN GELDİ — RAKİP TARAMASI (docs/RAKIP_TARAMASI.md)
## ═══════════════════════════════════════════════════════════════════════════
##
## Türün iki lideri aynı iki kararı vermiş:
##
## · Into the Dead 2 (PikPok): **ekranın SOL yarısı hareket**. Sağ taraf
##   oyuncuyu yormaz; nişan büyük ölçüde otomatiktir.
##
## · Dead Trigger 2 (Madfinger): **İKİ AYRI ŞEMA** sunuyor.
##     VARSAYILAN → oyuncu yalnız NİŞAN ALIR; hedef artının altına girdiğinde
##                  ATEŞ KENDİLİĞİNDEN edilir. Ateş düğmesi YOKTUR.
##     GELİŞMİŞ   → ateş düğmesi + nişan (ADS) düğmesi, daha yüksek isabet.
##
## Buradaki asıl fikir şu: **mobilde aynı anda iki hassas iş yaptırma.**
## Nişan almak zaten zor; üstüne bir de ateş düğmesine basmak, sıradan oyuncuyu
## eler. Bu yüzden varsayılan şemada tetik oyundadır, oyuncuda değil.
##
## ═══════════════════════════════════════════════════════════════════════════
## BİZİM ŞEMAMIZ
## ═══════════════════════════════════════════════════════════════════════════
##
##   SOL BÖLGE (ekranın sol %38'i)
##     · parmağın indiği yer çubuğun MERKEZİ olur (sabit çubuk değil).
##       Sabit çubuk, parmağın nereye ineceğini oyuncuya dayatır ve küçük
##       ekranda sürekli ıskalanır.
##     · yatay kaydırma → yürüme (ölü bölge var; parmak asla tam sabit durmaz)
##     · yukarı savurma → zıplama
##
##   SAĞ BÖLGE (kalan alan)
##     · parmak nereye giderse NİŞAN oraya gider (dünya koordinatına çevrilir)
##     · VARSAYILAN: nişan bir düşmanın üstündeyken **otomatik ateş**
##     · GELİŞMİŞ : ateş düğmesi görünür, otomatik ateş kapalı
##
##   SABİT DÜĞMELER: şarjör · silah değiştir · şema anahtarı
##
## Masaüstü girdisi HİÇ KALDIRILMADI: klavye/fare aynen çalışır. Bu katman
## yalnız dokunma olaylarını dinler ve dokunma varken devreye girer.

signal jump_pressed()
signal reload_pressed()
signal weapon_cycled(delta: int)

## Sol bölgenin ekran genişliğine oranı. 0.38: başparmağın rahat eriştiği alan;
## daha genişi sağdaki nişan alanını yer, daha darı hareketi zorlaştırır.

## Çentik payı — YATAY oyunda tehlike yanlarda: iPhone 18 Pro / iOS 27'de
## sol 111.0, sağ 111.0, alt 35.8 tuval birimi. Ateş/şarj/silah sütunu sağ
## alta, şema anahtarı sol üste çapalı; ikisi de bu bandın içindeydi.
const SAFE_AREA := preload("res://addons/umuty_engine/scripts/safe_area.gd")
var _pay := Vector4.ZERO

const SOL_ORAN := 0.38
## Çubuğun tam güce ulaştığı piksel mesafesi (dp değil piksel — içerik ölçeği
## `content_scale_size` ile sabitlendiği için tasarım çözünürlüğünde ölçülür).
const CUBUK_YARICAP := 110.0
## ÖLÜ BÖLGE: parmak asla tam sabit durmaz. Ölü bölge yoksa karakter kendi
## kendine sürüklenir ve oyuncu "kayıyor" der.
const OLU_BOLGE := 0.18
## Yukarı savurmanın zıplama sayılması için gereken en küçük dikey mesafe.
const ZIPLAMA_ESIK := 70.0

var yatay := 0.0            ## -1..1 — oyuncu bunu okur
var nisan_dunya := Vector2.ZERO
var nisan_var := false      ## sağ bölgede parmak var mı
var otomatik_ates := true   ## VARSAYILAN ŞEMA (Dead Trigger 2 dersi)
var dokunma_kullanildi := false  ## bir kez dokunulduysa masaüstü imleci gizlenir

## ── İLK OTURUM REHBERİ ─────────────────────────────────────────────────────
##
## ÖLÇÜLDÜ (2026-09-24, emülatör, temiz kurulum): oyunu açıp hiçbir şeye
## dokunmadan bekledim. 14. saniyede şarjör 12/12 ve can tam; 21. saniyede can
## %35; 28. saniyede "JAGD VORBEI". **Şarjörden tek mermi eksilmedi.**
##
## Sebep kusur değil, TASARIM: varsayılan şema otomatik ateş ve otomatik ateş
## `nisan_var` şartına bağlı (`main.gd` → `if _touch.nisan_var and
## _hedef_nisanda()`). Yani silah, oyuncu SAĞ yarıda parmak tutarken ateş eder.
## Bu doğru bir karar — yoksa oyun kendi kendini oynar.
##
## Kusur olan şey şu: bunu ekranda SÖYLEYEN hiçbir şey yok. Üstelik
## `_gorunurluk_guncelle()` denetimleri ilk dokunuşa kadar gizliyor, yani yeni
## oyuncu BOŞ bir ekran görüyor. Otomatik şemada ateş düğmesi de gizli. Oyunu
## ilk açan kişi için görünen tek şey AUTO düğmesi.
##
## İlk 30 saniye bir oyunun en pahalı 30 saniyesidir. Rehber iki yarıyı da
## adıyla gösterir ve KULLANILDIKÇA söner: sol yarı kullanılınca sol yazı,
## sağ yarı kullanılınca sağ yazı gider. İkisi de kullanılınca kayda yazılır
## ve bir daha hiç çıkmaz.
const REHBER_ANAHTAR := "nh_kontrol_ogrenildi"
const REHBER_SURE := 22.0        # sn — kullanılmasa bile bu kadar sonra siner

var _rehber: Control = null
var _rehber_sol: Label = null
var _rehber_sag: Label = null
var _rehber_sol_bitti := false
var _rehber_sag_bitti := false
var _rehber_sayac := 0.0

var _sol_parmak := -1
var _sag_parmak := -1
var _sol_merkez := Vector2.ZERO
var _sol_en_yuksek := 0.0   ## zıplama savurması için en yukarı gidilen mesafe
var _cubuk: Control
var _cubuk_bas: Control
var _ates_dugmesi: Button
var _sema_dugmesi: Button


func _ready() -> void:
	layer = 5
	_kur_gorsel()
	_uygula_sema()
	_gorunurluk_guncelle()
	_rehberi_kur()


## ── GÖRSELLER YALNIZ DOKUNMATİK CİHAZDA ─────────────────────────────────────
##
## Görsel regresyon yakaladı: dokunmatik düğmeler MASAÜSTÜ karesinde de
## çiziliyordu (fark 0.0361). Fare/klavyeyle oynayan biri için o düğmeler
## gereksiz kalabalık ve kadrajın üçte birini yiyor.
##
## GİRDİ İŞLEME HER ZAMAN AÇIK KALIR, yalnız ÇİZİM koşullu: dokunmatik ekran
## varsa ya da oyuncu bir kez dokunduysa görünür. Böylece hibrit cihazda
## (dokunmatik ekranlı dizüstü) parmakla dokunan biri arayüzü anında görür,
## fare kullanan görmez. Girdiyi de gizleseydik, o cihazda dokunma ölü kalırdı.
func _gorunurluk_guncelle() -> void:
	var goster := DisplayServer.is_touchscreen_available() or dokunma_kullanildi
	for c in get_children():
		if c is CanvasItem:
			(c as CanvasItem).visible = goster
	if _cubuk:
		# Çubuk ayrıca parmağa bağlı: dokunmatik cihazda bile parmak yokken
		# ekranda asılı durmamalı.
		_cubuk.visible = goster and _sol_parmak != -1
	if _ates_dugmesi:
		_ates_dugmesi.visible = goster and not otomatik_ates


func _ekran() -> Vector2:
	return get_viewport().get_visible_rect().size


func _sol_bolge_mi(p: Vector2) -> bool:
	return p.x < _ekran().x * SOL_ORAN


## ── NEDEN `_input` VE `_unhandled_input` DEĞİL — ÖLÇÜLEREK BULUNDU ────────
##
## İlk sürüm `_unhandled_input` kullanıyordu ve SOL bölge hiç çalışmıyordu
## (sağ bölge çalışıyordu). Sebep: HUD katmanı ekranı kaplayan Control'ler
## içeriyor ve dokunuşu GUI aşamasında YUTUYOR; `_unhandled_input`'a hiç
## ulaşmıyordu. Bu gerçek telefonda da aynen olurdu — yani test bir kurgu
## hatasını değil, GERÇEK bir kusuru yakaladı.
##
## `_input` GUI'den ÖNCE çalışır, dolayısıyla HUD'un altında kalmayız. Ama o
## zaman da KENDİ düğmelerimizi eziyor olurduk; bu yüzden dokunuş bir düğmenin
## üstündeyse hiç dokunmadan geçiririz ve GUI kendi işini yapar.
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var t := e as InputEventScreenTouch
		if _dugme_uzerinde(t.position):
			return
		if t.pressed:
			_bas(t.index, t.position)
		else:
			_birak(t.index, t.position)
		get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag:
		var d := e as InputEventScreenDrag
		# Sürükleme SAHİPLENİLMİŞ bir parmaktan geliyorsa düğme denetimi
		# yapılmaz: parmak düğmenin üstünden geçse bile hareket/nişan sürer.
		if d.index != _sol_parmak and d.index != _sag_parmak:
			return
		_surukle(d.index, d.position)
		get_viewport().set_input_as_handled()


## Dokunuş kendi düğmelerimizden birinin üstünde mi?
func _dugme_uzerinde(pos: Vector2) -> bool:
	for b in [_ates_dugmesi, _sema_dugmesi]:
		if b != null and b.visible and Rect2(b.global_position, b.size).has_point(pos):
			return true
	for c in get_children():
		if c is VBoxContainer:
			for b2 in (c as Node).get_children():
				if b2 is Button and (b2 as Button).visible \
						and Rect2((b2 as Button).global_position, (b2 as Button).size).has_point(pos):
					return true
	return false


func _bas(index: int, pos: Vector2) -> void:
	var ilk := not dokunma_kullanildi
	dokunma_kullanildi = true
	if ilk:
		_gorunurluk_guncelle()
	if _sol_bolge_mi(pos):
		if _sol_parmak != -1:
			return
		_sol_parmak = index
		# ÇUBUK PARMAĞIN ALTINDA DOĞAR: sabit konumlu çubuk küçük ekranda
		# sürekli ıskalanıyor. Parmağın indiği nokta merkez olur.
		_sol_merkez = pos
		_sol_en_yuksek = 0.0
		_cubuk_goster(true, pos)
		_rehber_sondur(true)
	else:
		if _sag_parmak != -1:
			return
		_sag_parmak = index
		nisan_var = true
		_nisani_guncelle(pos)
		_rehber_sondur(false)


func _surukle(index: int, pos: Vector2) -> void:
	if index == _sol_parmak:
		var d := pos - _sol_merkez
		var oran: float = clampf(d.x / CUBUK_YARICAP, -1.0, 1.0)
		# Ölü bölgeyi kırptıktan sonra kalan aralık yeniden 0..1'e yayılır;
		# yoksa ölü bölgenin hemen dışında değer SIÇRAR ve kontrol sert olur.
		if absf(oran) < OLU_BOLGE:
			yatay = 0.0
		else:
			var isaret: float = signf(oran)
			yatay = isaret * (absf(oran) - OLU_BOLGE) / (1.0 - OLU_BOLGE)
		_sol_en_yuksek = minf(_sol_en_yuksek, d.y)
		if _sol_en_yuksek <= -ZIPLAMA_ESIK:
			_sol_en_yuksek = 0.0
			jump_pressed.emit()
		_cubuk_bas_konum(d)
	elif index == _sag_parmak:
		_nisani_guncelle(pos)


func _birak(index: int, _pos: Vector2) -> void:
	if index == _sol_parmak:
		_sol_parmak = -1
		yatay = 0.0
		_cubuk_goster(false, Vector2.ZERO)
	elif index == _sag_parmak:
		_sag_parmak = -1
		nisan_var = false


func _nisani_guncelle(ekran_pos: Vector2) -> void:
	var kamera := get_viewport().get_camera_2d()
	if kamera == null:
		nisan_dunya = ekran_pos
		return
	# Ekran → dünya. Kamera yakınlaştırması ve kaydırması hesaba katılır;
	# yoksa nişan kameranın gittiği yönde kayar.
	var merkez := _ekran() * 0.5
	nisan_dunya = kamera.get_screen_center_position() + (ekran_pos - merkez) / kamera.zoom


## Şema anahtarı: otomatik ateş ↔ ateş düğmesi.
func sema_degistir() -> void:
	otomatik_ates = not otomatik_ates
	_uygula_sema()


func _uygula_sema() -> void:
	if _ates_dugmesi:
		_ates_dugmesi.visible = (not otomatik_ates) \
			and (DisplayServer.is_touchscreen_available() or dokunma_kullanildi)
	if _sema_dugmesi:
		# HAM TÜRKÇEYDİ: İngilizce cihazda yan yana "ŞARJ" ve "WEAPON" görünüyordu.
		# HAM ANAHTAR ATANIR, `tr()` DEĞİL: `tr()` sonucu donmuş bir dizedir ve
		# oyuncu dili değiştirince Godot onu bir daha çeviremez. Ham anahtar
		# yazılınca `Control` her dil değişiminde kendisi çevirir.
		_sema_dugmesi.text = "OTO" if otomatik_ates else "ELLE"
		_sigdir(_sema_dugmesi)


## ═══════════════════════════════════════════════════════════════════════════
## GÖRSEL — dokunma hedefleri GÖRÜNÜR olmalı
## ═══════════════════════════════════════════════════════════════════════════
##
## Görünmez dokunma alanı, oyuncuya "burada bir şey yok" der. Bu depoda daha
## önce ölçüldü: dokunma hedefi ≥44 dp (Material 48 dp) olmalı, yoksa parmak
## ıskalıyor. Düğmeler o eşiğin üstünde tutuldu.
const DUGME := Vector2(96.0, 96.0)


func _kur_gorsel() -> void:
	# ── SOL: sanal çubuk (parmak inince görünür) ──────────────────────────
	_cubuk = Control.new()
	_cubuk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cubuk.visible = false
	add_child(_cubuk)
	var halka := _daire(CUBUK_YARICAP, Color(1, 1, 1, 0.16))
	halka.position = -Vector2(CUBUK_YARICAP, CUBUK_YARICAP)
	_cubuk.add_child(halka)
	_cubuk_bas = _daire(44.0, Color(1, 0.92, 0.78, 0.34))
	_cubuk_bas.position = -Vector2(44.0, 44.0)
	_cubuk.add_child(_cubuk_bas)

	# ── SAĞ ALT: sabit düğmeler ───────────────────────────────────────────
	# GENİŞLİK EN UZUN ETİKETTEN GELİR, hepsi aynı olur.
	#
	# Önceki çözüm metni KÜÇÜLTÜYORDU: Almanca "NACHLADEN" 96 px daireye
	# sığsın diye 22 puntodan 13'e iniyordu. Cihazda bakınca kusuru gördüm —
	# sütunda üç düğme var, ortadakinin yazısı diğer ikisinin yarısı kadar.
	# Sığıyor ama bakımsız duruyor; oyuncu "burada bir şey ters" diye okur.
	#
	# Asıl kısıt "kutu 96 px olmalı" değil, "kutu ekran dışına taşmamalı"ydı.
	# Kutu SAĞ kenara çapalı olduğu için sola doğru büyüyebilir: taşma riski
	# yok. Genişliği o dildeki EN UZUN etiketten hesaplayıp ÜÇÜNE DE veriyorum;
	# böylece punto sabit kalır, üç düğme aynı boyda olur ve sütun hizalanır.
	# Türkçede üçü de kısa → 96 px daire; Almancada üçü de 150 px hap.
	_pay = SAFE_AREA.paylar(self)
	_kutu = VBoxContainer.new()
	_kutu.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_kutu.add_theme_constant_override("separation", 12)
	add_child(_kutu)
	var kutu := _kutu

	_ates_dugmesi = _dugme("ATEŞ", Color("#C8503C"))
	_ates_dugmesi.button_down.connect(func() -> void: _ates_basili = true)
	_ates_dugmesi.button_up.connect(func() -> void: _ates_basili = false)
	kutu.add_child(_ates_dugmesi)

	var sarj := _dugme("ŞARJ", Color("#3C6EC8"))
	sarj.pressed.connect(func() -> void: reload_pressed.emit())
	kutu.add_child(sarj)

	var silah := _dugme("SİLAH", Color("#5A5A6E"))
	silah.pressed.connect(func() -> void: weapon_cycled.emit(1))
	kutu.add_child(silah)
	_genislik_esitle()

	# ── SOL ÜST: şema anahtarı ────────────────────────────────────────────
	# Dead Trigger 2 iki şemayı AYARLARDA saklıyor; biz ekranda tutuyoruz
	# çünkü oyuncunun ilk oturumda hangisinin ona uyduğunu denemesi gerekir.
	_sema_dugmesi = _dugme("OTO", Color("#2E7D52"))
	_sema_dugmesi.custom_minimum_size = Vector2(120.0, 64.0)
	_sema_dugmesi.set_anchors_preset(Control.PRESET_TOP_LEFT)
	# ── HUD'UN SOL SÜTUNUNUN ALTINA ───────────────────────────────────────
	# (24, 24) idi ve HUD'un sol sütunuyla ÇAKIŞIYORDU: mermi fişekleri
	# (26, 26)'dan başlıyor, can çubuğu (26, 62)'de, doldurma yazısı (26, 92)'de.
	# Cihazda fişekler düğmenin ALTINDA kalıyordu — headless karede dokunma
	# denetimleri hiç çizilmediği için bu hiç görülmemişti.
	# Sol sütun y≈110'da biter; silah adı en altta (size.y - 52). Arası boş.
	_sema_dugmesi.position = Vector2(24.0 + _pay.x, 116.0 + _pay.y)
	_sema_dugmesi.pressed.connect(sema_degistir)
	add_child(_sema_dugmesi)


var _kutu: VBoxContainer
var _ates_basili := false


## Gelişmiş şemada ateş düğmesi basılı mı? (Otomatik şemada hep false.)
func ates_basili() -> bool:
	return _ates_basili and not otomatik_ates


func _dugme(yazi: String, renk: Color) -> Button:
	var b := Button.new()
	b.text = yazi
	b.custom_minimum_size = DUGME
	b.focus_mode = Control.FOCUS_NONE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(renk.r, renk.g, renk.b, 0.72)
	st.set_corner_radius_all(int(DUGME.x * 0.5))
	st.border_color = Color(1, 1, 1, 0.28)
	st.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", st)
	var st2 := st.duplicate() as StyleBoxFlat
	st2.bg_color = Color(renk.r, renk.g, renk.b, 0.95)
	b.add_theme_stylebox_override("pressed", st2)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.95))
	b.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
	_sigdir(b)
	return b


## ═══════════════════════════════════════════════════════════════════════════
## METNİ KUTUSUNA SIĞDIR — daire daire kalsın, ekran dışına taşmasın
## ═══════════════════════════════════════════════════════════════════════════
##
## `Button` metin sığmazsa KENDİLİĞİNDEN genişler; `custom_minimum_size` yalnız
## bir ALT sınırdır. Burada iki şey birden bozuluyordu (2026-08-31, cihazda
## ölçüldü):
##
##   1. 96 geniş kutuda köşe yarıçapı 48 = daire. 138 geniş kutuda aynı yarıçap
##      = hap. Üç düğmeden biri hap, ikisi daire: hizasız bir sütun.
##   2. Kutu SAĞ kenara çapalı (`PRESET_BOTTOM_RIGHT`, x = -96-24). Genişleyen
##      düğme sağa doğru büyür — yani EKRANIN DIŞINA.
##
## Ölçüm: tr "ŞARJ" sığıyor, en "WEAPON" 100 px, es "RECARGAR" 117 px,
## fr "RECHARGER" 132 px, de "NACHLADEN" 138 px — 96 px kutuda. Yani Türkçe
## cihazda görünmeyen bir kusur, Alman oyuncunun ekranının dışına taşıyordu.
##
## ÇÖZÜM: yerleşim sabit kalır, PUNTO küçülür (22 → en az 12). Kısaltma ya da
## "..." yok: düğmenin ne yaptığı okunabilmeli. `clip_text` son güvencedir —
## 12 puntoda bile sığmayan bir dil çıkarsa düğme yine de büyümez.
const SIGDIR_PUNTO := 22
const SIGDIR_ALT := 12


func _sigdir(b: Button) -> void:
	var en: float = b.custom_minimum_size.x
	if en <= 0.0:
		return
	b.clip_text = true          # kutu metin yüzünden asla büyümesin
	var p := SIGDIR_PUNTO
	b.add_theme_font_size_override("font_size", p)
	while p > SIGDIR_ALT:
		# `clip_text` açıkken en küçük boy metni saymaz; genişliği doğrudan
		# yazı tipinden ölçmek gerekir. Kenar payı: stil kutusunun iki yanı.
		if _metin_eni(b, p) <= en - 12.0:
			return
		p -= 1
		b.add_theme_font_size_override("font_size", p)


func _metin_eni(b: Button, punto: int) -> float:
	var f: Font = b.get_theme_font("font")
	if f == null:
		f = ThemeDB.fallback_font
	return f.get_string_size(
		atr(b.text), HORIZONTAL_ALIGNMENT_CENTER, -1.0, punto).x


## Oyuncu oyun içinde dil değiştirince (künye panelindeki 🌐 düğmesi) Godot
## ham anahtarları yeniden çevirir — ama punto hesabı eski dile göredir.
## Yeniden sığdırılmazsa uzun karşılık kırpılır.
func _notification(ne: int) -> void:
	if ne == NOTIFICATION_TRANSLATION_CHANGED:
		# Sıra önemli: önce GENİŞLİK (yeni dilin en uzun etiketine göre),
		# sonra sığdırma. Tersi olursa punto eski genişliğe göre küçülür.
		_genislik_esitle()
		for b in _tum_dugmeler():
			_sigdir(b)


func _tum_dugmeler() -> Array[Button]:
	var liste: Array[Button] = []
	for c in get_children():
		if c is Button:
			liste.append(c as Button)
		elif c is VBoxContainer:
			for b in (c as Node).get_children():
				if b is Button:
					liste.append(b as Button)
	return liste


func _daire(yaricap: float, renk: Color) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(yaricap * 2.0, yaricap * 2.0)
	c.size = c.custom_minimum_size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		c.draw_circle(Vector2(yaricap, yaricap), yaricap, renk))
	return c


func _cubuk_goster(ac: bool, merkez: Vector2) -> void:
	_cubuk.visible = ac
	if ac:
		_cubuk.position = merkez
		_cubuk_bas.position = -Vector2(44.0, 44.0)


func _cubuk_bas_konum(d: Vector2) -> void:
	var k: Vector2 = d.limit_length(CUBUK_YARICAP)
	_cubuk_bas.position = k - Vector2(44.0, 44.0)


## Sağ alt sütundaki üç düğmeye AYNI genişliği ver: o dildeki en uzun etiket
## neyse o. Kutu sağ kenara çapalı, sola doğru büyür; ekran dışına taşmaz.
func _genislik_esitle() -> void:
	if _kutu == null:
		return
	var dugmeler: Array[Button] = []
	for c in _kutu.get_children():
		if c is Button:
			dugmeler.append(c as Button)
	if dugmeler.is_empty():
		return
	var en := DUGME.x
	for b in dugmeler:
		var f: Font = b.get_theme_font("font")
		if f == null:
			f = ThemeDB.fallback_font
		# 22 punto sabit; yan boşluk iki yanda 26 px (yuvarlak uçta metin
		# kenara yapışmasın diye daire yarıçapından biraz fazla).
		en = maxf(en, f.get_string_size(atr(b.text),
			HORIZONTAL_ALIGNMENT_CENTER, -1.0, SIGDIR_PUNTO).x + 52.0)
	for b in dugmeler:
		b.custom_minimum_size = Vector2(en, DUGME.y)
		b.size = Vector2(en, DUGME.y)
	_kutu.custom_minimum_size = Vector2(en, 0.0)
	_kutu.size = Vector2(en, _kutu.size.y)
	_kutu.position = Vector2(-en - 24.0 - _pay.z,
		-3.0 * (DUGME.y + 12.0) - 24.0 - _pay.w)


## ═══════════════════════════════════════════════════════════════════════════
## İLK OTURUM REHBERİ
## ═══════════════════════════════════════════════════════════════════════════

func _rehberi_kur() -> void:
	if not DisplayServer.is_touchscreen_available():
		return                      # fare/klavyede iki yarı diye bir şey yok
	var sb: Node = Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")
	if sb and bool(sb.call("get_value", REHBER_ANAHTAR, false)):
		return                      # bu oyuncu öğrendi
	_rehber = Control.new()
	_rehber.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rehber.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rehber)
	var ekran := _ekran()
	var ayirici := ekran.x * SOL_ORAN

	# İki yarıyı ayıran ince çizgi: "ekran ikiye bölünmüş" bilgisini tek
	# bakışta veriyor. Yazıdan daha hızlı okunuyor.
	var cizgi := ColorRect.new()
	# Aydınlık gökyüzünde %10 beyaz görünmüyor (cihazda bakıldı); iki bölgeyi
	# ayıran çizgi yazıdan önce okunmalı.
	cizgi.color = Color(1, 1, 1, 0.22)
	cizgi.position = Vector2(ayirici - 1.0, ekran.y * 0.30)
	cizgi.size = Vector2(2.0, ekran.y * 0.44)
	cizgi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rehber.add_child(cizgi)

	_rehber_sol = _rehber_yazi(tr("YÜRÜ · ZIPLA"), tr("basılı tut, yukarı çek"),
		Vector2(0.0, ekran.y * 0.40), ayirici)
	_rehber_sag = _rehber_yazi(tr("NİŞAN AL"), tr("basılı tut — silah kendi ateş eder"),
		Vector2(ayirici, ekran.y * 0.40), ekran.x - ayirici)


func _rehber_yazi(bas: String, alt: String, konum: Vector2, en: float) -> Label:
	var kap := Label.new()
	# ── SIRA: ÖNCE `autowrap_mode`, SONRA `size` ───────────────────────────
	# `set_size()` değeri `get_combined_minimum_size()` ile alttan kırpar.
	# Autowrap KAPALIYKEN bir `Label`ın en küçük genişliği metnin TEK SATIRLIK
	# genişliğidir; `size` önce yazılırsa uzun çeviri kutuyu BÜYÜTÜR ve
	# sonradan autowrap açmak boyutu geri KÜÇÜLTMEZ. Kapı bu sırayı denetliyor
	# (`denetim_autowrap_sirasi`) ve kendi yazdığım kodu yakaladı.
	kap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	kap.text = bas + "\n" + alt
	kap.position = konum
	kap.size = Vector2(en, 120.0)
	kap.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	kap.add_theme_color_override("font_color", Color(1, 1, 1, 0.88))
	kap.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	kap.add_theme_constant_override("outline_size", 8)
	kap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rehber.add_child(kap)
	# Hafif nabız: durağan yazı arka plan sanılıyor, kıpırdayan yazı okunuyor.
	var tw := kap.create_tween()
	tw.set_loops()
	tw.tween_property(kap, "modulate:a", 0.45, Hareket.sure("nefes_dongu")) \
		.set_trans(Hareket.gecis("nefes_dongu")).set_ease(Hareket.yumusama("nefes_dongu"))
	tw.tween_property(kap, "modulate:a", 1.0, Hareket.sure("nefes_dongu")) \
		.set_trans(Hareket.gecis("nefes_dongu")).set_ease(Hareket.yumusama("nefes_dongu"))
	return kap


func _rehber_sondur(sol: bool) -> void:
	if _rehber == null:
		return
	var l: Label = _rehber_sol if sol else _rehber_sag
	if sol:
		if _rehber_sol_bitti:
			return
		_rehber_sol_bitti = true
	else:
		if _rehber_sag_bitti:
			return
		_rehber_sag_bitti = true
	if l != null:
		var tw := l.create_tween()          # nabız tween'ini bu ezer
		tw.tween_property(l, "modulate:a", 0.0, Hareket.sure("solma")) \
			.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
		tw.tween_callback(l.queue_free)
	if _rehber_sol_bitti and _rehber_sag_bitti:
		_rehberi_bitir()


func _rehberi_bitir() -> void:
	# Kayda YALNIZ iki yarı da kullanılınca yazılır. Süre dolduğu için sinen
	# rehber "öğrenildi" sayılmaz; oyuncu bir dahaki açılışta yine görür.
	var sb: Node = Engine.get_main_loop().root.get_node_or_null("/root/SaveBus")
	if sb and _rehber_sol_bitti and _rehber_sag_bitti:
		sb.call("set_value", REHBER_ANAHTAR, true)
	if _rehber != null:
		_rehber.queue_free()
		_rehber = null


func _process(delta: float) -> void:
	if _rehber == null:
		return
	_rehber_sayac += delta
	if _rehber_sayac >= REHBER_SURE:
		_rehberi_bitir()
