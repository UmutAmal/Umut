extends RefCounted
class_name SafeArea
## ÇENTİK / GÜVENLİ ALAN — üst köşelerdeki arayüz çentiğin altında kalmasın.
##
## SORUN: 2017 sonrası telefonların çoğunda ekranın bir kısmı KULLANILAMAZ —
## çentik, delik kamera, yuvarlatılmış köşeler, altta gezinme çubuğu. Oyun tüm
## ekranı kaplıyor ama o bölgelere çizilen şey ya kesilir ya parmakla
## erişilemez. Bizde risk ÜST KÖŞELERDE: duraklatma düğmesi (sağ üst), skor
## (orta üst), dalga/can göstergeleri — tam çentiğin oturduğu bant.
##
## NEDEN MASAÜSTÜNDE ÖLÇÜLEMİYOR, KOD YİNE DE DOĞRU:
## `DisplayServer.get_display_safe_area()` masaüstünde TÜM EKRANI döndürür,
## yani boşluk sıfır çıkar ve bu kod hiçbir şey yapmaz. Cihazda gerçek güvenli
## alanı verir ve boşluk devreye girer. Bu yapaylık değil, doğru davranış:
## masaüstünde çentik yok, boşluk da olmamalı. "Ölçemiyorum" demek "yanlış
## olabilir" değil, "burada etkisi yok" demek.
##
## BİRİM DÖNÜŞÜMÜ — ATLANIRSA BOŞLUK YANLIŞ ÇIKAR:
## Güvenli alan CİHAZ PİKSELİYLE gelir (ör. 1080×2400), arayüz ise TUVAL
## biriminde çalışır (720×1280) ve `canvas_items` ile ölçeklenir. Ham pikseli
## doğrudan kullanmak yoğun ekranlı telefonda boşluğu iki-üç katına çıkarır.


static func uygula(kok: Control, alt_da := false) -> void:
	if kok == null or not kok.is_inside_tree():
		return
	var vp := kok.get_viewport()
	if vp == null:
		return
	# ── PENCERE DEĞİL EKRAN — İKİSİ AYNI DEĞİL ──────────────────────────────
	#
	# BULUNAN HATA: ilk sürüm güvenli alanı `window_get_size()` ile oranlıyordu.
	# `get_display_safe_area()` EKRAN koordinatı döndürür. Mobilde pencere =
	# ekran olduğu için fark etmez, ama MASAÜSTÜNDE fark eder ve ölçüldü:
	# bu Mac'te pencere 720×1280, ekran 2940×1702 ve güvenli alan (0, 66) —
	# o 66 piksel macOS MENÜ ÇUBUĞU. Kod bunu çentik sanıp duraklatma düğmesini
	# 14'ten 80'e itti. Yani "masaüstünde etkisiz" iddiam yanlıştı.
	#
	# İki katmanlı koruma: (1) oran EKRANA göre hesaplanır, (2) pencere ekranı
	# kaplamıyorsa (yani tam ekran değiliz, masaüstündeyiz) hiç uygulanmaz.
	var ekran := DisplayServer.screen_get_size()
	var pencere := DisplayServer.window_get_size()
	if ekran.x <= 0 or ekran.y <= 0:
		return
	if pencere.x < ekran.x - 2 or pencere.y < ekran.y - 2:
		return                      # tam ekran değil → çentik kavramı geçersiz
	var guvenli := DisplayServer.get_display_safe_area()
	var tuval := vp.get_visible_rect().size
	var ox := tuval.x / float(ekran.x)
	var oy := tuval.y / float(ekran.y)
	var sol := maxf(0.0, float(guvenli.position.x)) * ox
	var ust := maxf(0.0, float(guvenli.position.y)) * oy
	var sag := maxf(0.0, float(ekran.x - guvenli.end.x)) * ox
	var alt := (maxf(0.0, float(ekran.y - guvenli.end.y)) * oy) if alt_da else 0.0
	if sol <= 0.5 and ust <= 0.5 and sag <= 0.5 and alt <= 0.5:
		return                      # masaüstü ya da çentiksiz cihaz: dokunma
	kok.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kok.offset_left = sol
	kok.offset_top = ust
	kok.offset_right = -sag
	kok.offset_bottom = -alt


## DÖRT KENARIN PAYI (tuval biriminde) — tek kaynak.
##
## Dönen `Vector4`: (sol, üst, sağ, alt). `ust_bosluk`/`alt_bosluk` artık
## bunun ince sarmalayıcıları; üç ayrı yerde aynı dönüşümü yazmak, birini
## düzeltip ötekini unutmanın kısa yolu.
##
## NEDEN DÖRDÜ BİRDEN GEREKLİ — iPhone 18 Pro / iOS 27'de ÖLÇÜLDÜ:
##
##   dikey  : ekran 1206×2622, güvenli (0,186)+1206×2334
##            → sol 0    üst 111.0  sağ 0    alt 60.9   (tuval 720×1565)
##   yatay  : ekran 2622×1206, güvenli (186,0)+2250×1146
##            → sol 111.0 üst 0    sağ 111.0 alt 35.8   (tuval 1565×720)
##
## Yani YATAY oyunlarda üst pay SIFIR ve tehlike YANLARDA. Yalnız `ust_bosluk`
## kullanan kod yatayda hiçbir şey yapmaz ve doğru çalıştığını sanır —
## dört bibo oyununun duraklat düğmesinde tam olarak bu oldu.
static func paylar(kok: Node) -> Vector4:
	if kok == null or not kok.is_inside_tree():
		return Vector4.ZERO
	var vp := kok.get_viewport()
	if vp == null:
		return Vector4.ZERO
	# Aynı gerekçe (bkz. `uygula`): ekran ile pencere karıştırılırsa masaüstünde
	# menü çubuğu çentik sanılır.
	var ekran := DisplayServer.screen_get_size()
	var pencere := DisplayServer.window_get_size()
	if ekran.x <= 0 or ekran.y <= 0:
		return Vector4.ZERO
	if pencere.x < ekran.x - 2 or pencere.y < ekran.y - 2:
		return Vector4.ZERO
	var guvenli := DisplayServer.get_display_safe_area()
	if OS.get_name() == "Android":
		guvenli = _android_guvenli(ekran)
	var tuval := vp.get_visible_rect().size
	var ox := tuval.x / float(ekran.x)
	var oy := tuval.y / float(ekran.y)
	return Vector4(
		maxf(0.0, float(guvenli.position.x)) * ox,
		maxf(0.0, float(guvenli.position.y)) * oy,
		maxf(0.0, float(ekran.x - guvenli.end.x)) * ox,
		maxf(0.0, float(ekran.y - guvenli.end.y)) * oy)


## Yalnız ÜST boşluk (tuval biriminde) — kendi yerleşimini `_draw()` ile yapan
## HUD'lar için (bkz. night-hunt).
static func ust_bosluk(kok: Node) -> float:
	return paylar(kok).y


## Yalnız ALT boşluk — iPhone'un ana ekran çubuğu, Android'in gezinme çubuğu.
static func alt_bosluk(kok: Node) -> float:
	return paylar(kok).w


## Yalnız SOL / SAĞ boşluk — YATAY oyunlarda tehlikeli olan kenarlar.
static func sol_bosluk(kok: Node) -> float:
	return paylar(kok).x


static func sag_bosluk(kok: Node) -> float:
	return paylar(kok).z


## ── ANDROID'DE GÜVENLİ ALAN DEĞİL, ÇENTİK OKUNUR ───────────────────────────
##
## ÖLÇÜLDÜ (2026-09-25, Android 16 emülatörü, 1080×2400):
##     get_display_safe_area() → (0,128) + 1080×2272   → üst pay 85.3 tuval
## Yani Android durum çubuğu kadar bir bant "güvensiz" bildiriliyor. **Ama o
## çubuk ekranda YOK:** oyunlar tam ekran/immersive çalışıyor. Payı uygulamak
## hiçbir şeyi korumuyor, yalnız üstte 85 birimlik ÖLÜ BANT açıyor.
##
## Kanıt zinciri: değişiklikten sonra card-royale'in yeniden üretilen mağaza
## karesinde içerik 128 piksel aşağı kaymıştı ve tarifteki dokunuş
## koordinatları ıskalayıp yanlış kategoriyi açtı. 128 px = 85.3 tuval × 1.5.
##
## Doğru ölçü Android'de ÇENTİKTİR: `get_display_cutouts()` fiziksel olarak
## ekranı kapatan dikdörtgenleri verir. Çentiksiz cihazda boş döner (pay 0),
## çentikli telefonda gerçek geometriyi verir. iOS'te böyle bir API yok ve
## gerekmiyor: orada `get_display_safe_area()` zaten fiziksel kapanmayı
## anlatıyor (Dynamic Island + yuvarlak köşeler + ana ekran çubuğu).
static func _android_guvenli(ekran: Vector2i) -> Rect2i:
	var sol := 0
	var ust := 0
	var sag := 0
	var alt := 0
	for c in DisplayServer.get_display_cutouts():
		var r: Rect2 = c
		# Çentik hangi kenara yakınsa o kenarın payını büyütür.
		if r.position.x <= 1.0:
			sol = maxi(sol, int(r.end.x))
		if r.end.x >= float(ekran.x) - 1.0:
			sag = maxi(sag, int(float(ekran.x) - r.position.x))
		if r.position.y <= 1.0:
			ust = maxi(ust, int(r.end.y))
		if r.end.y >= float(ekran.y) - 1.0:
			alt = maxi(alt, int(float(ekran.y) - r.position.y))
	return Rect2i(sol, ust, ekran.x - sol - sag, ekran.y - ust - alt)
