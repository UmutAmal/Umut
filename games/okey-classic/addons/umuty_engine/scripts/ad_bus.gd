extends Node
class_name AdBus
## Umuty — REKLAM YERLEŞİM KATMANI.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN AYRI BİR KATMAN
## ═══════════════════════════════════════════════════════════════════════════
##
## Reklam servisi (AdMob) kullanıcının hesabına bağlı ve henüz yok. Ama reklamın
## NEREDE ve NE SIKLIKTA çıkacağı bir ÜRÜN kararıdır, servisten bağımsızdır.
## Bu dosya o kararı tutar; servis geldiğinde yalnız `_goster_gercek()` doldurulur
## ve sekiz oyunun tamamı tek noktadan bağlanmış olur.
##
## Servis yokken reklam yerine görünür bir YER TUTUCU çıkar. Böylece yerleşim
## ve sıklık, tek satır SDK yazmadan gerçek oyunda denenebilir.
##
## ═══════════════════════════════════════════════════════════════════════════
## SIKLIK SINIRI — "BIKTIRMADAN" DEDİĞİMİZ ŞEYİN TEKNİK KARŞILIĞI
## ═══════════════════════════════════════════════════════════════════════════
##
## Her kayıpta reklam göstermek, oyuncuyu kaybettiren şeyin ta kendisidir:
## oyuncu zaten kaybetmiş, canı sıkkın ve tam o anda önüne 30 saniyelik video
## çıkıyor. Sektörde bunun çözümü reklamı kaldırmak DEĞİL, seyreltmektir:
##
##   · İLK N KAYIP MUAF — yeni oyuncu daha oyunu tanımadan reklam görmez.
##     İlk oturumda reklam görmek, bir daha açmama sebeplerinin başında gelir.
##   · KAYIP ARALIĞI — her kayıpta değil, her `KAYIP_ARALIGI` kayıpta bir.
##   · ZAMAN ARALIĞI — iki reklam arasında en az `MIN_SANIYE`. Üst üste hızlı
##     kaybedilen kısa turlarda sayaç dolsa bile zaman engeli devreye girer.
##
## Üçü birden gerekli. Yalnız sayaç koyarsan, 15 saniyede üç kez ölen oyuncu
## yine reklam yer; yalnız zaman koyarsan, uzun oynayan her turda reklam görür.

## İlk kaç kayıp tamamen muaf (oyuncu oyunu tanısın).
## Gerçek reklam servisi (AdMob) bağlandı mı? false iken yayın
## derlemesinde hiçbir reklam perdesi gösterilmez (bkz. _goster).
const SERVIS_BAGLI := false

const MUAF_KAYIP := 3
## Muafiyet bittikten sonra kaç kayıpta bir reklam.
const KAYIP_ARALIGI := 3
## İki reklam arasındaki en az süre (saniye).
const MIN_SANIYE := 90.0

## Kayıt anahtarları — cihazda kalıcı, oturumlar arası sayar.
const K_KAYIP := "ad_kayip_sayisi"
const K_SON := "ad_son_gosterim_unix"

signal reklam_kapandi()

## Reklam açılmadan ÖNCEKİ ağaç/ses durumu — kapanınca aynen geri konur.
var _onceki_duraklatma := false
var _onceki_sessiz := false
var _yer_tutucu: CanvasLayer


## ── KALICILIK: HER OYUNDA ÇALIŞMALI ────────────────────────────────────────
##
## İlk sürüm doğrudan `SaveBus` çağırıyordu ve aurora-2048'de PARSE HATASI
## verdi — o oyunun kendi kayıt sistemi var, `SaveBus` diye bir otomatik yükleme
## yok. Ortak bir modül, konduğu oyunun iç yapısını VARSAYAMAZ.
##
## Çözüm: `SaveBus` varsa kullanılır (oyunlar arası tutarlılık), yoksa
## `user://reklam.cfg` dosyasına yazılır. İkisi de yoksa bile çökmez.

## ── MAĞAZA KARESİ ÇEKİLİRKEN YER TUTUCU ÇİZİLMEZ ───────────────────────────
##
## Mağaza kareleri HATA AYIKLAMA derlemesinden alınıyor (yayın derlemesi imza
## anahtarı istiyor, o da henüz yok). Yer tutucu tam da hata ayıklama
## derlemesinde çizildiği için okey'in dört mağaza karesinin ÜÇÜNDE masanın
## üstünde "REKLAM" yazan gri bir kutu duruyordu — oyuncunun yayın sürümünde
## ASLA görmeyeceği bir şey. Araç ölçüyü ve kenar yoğunluğunu denetliyordu,
## karede ne YAZDIĞINI değil.
##
## Apple bunu "App Completeness", Google "yanıltıcı mağaza görseli" başlığında
## reddeder. `--magaza-kare` bayrağı YALNIZ hata ayıklama derlemesinde okunur
## ve yer tutucuyu yayın derlemesindeki gibi susturur; akışın geri kalanı
## (zamanlayıcı döngüsü, reklamsız denetimi) aynen sürer.
static func _magaza_karesi_mi() -> bool:
	if not OS.is_debug_build():
		return false
	# ── NEDEN DOSYA, NEDEN ORTAM DEĞİŞKENİ DEĞİL ──────────────────────────
	# ÖLÇÜLDÜ (2026-11-08, emülatöre sonda konarak): Android'de uygulamaya ne
	# ortam değişkeni ne de `am start --esa command_line_args` ile komut satırı
	# geçirilebiliyor. Üç anahtar da denendi (command_line_args,
	# command_line_params, command_line); `OS.get_cmdline_args()` her seferinde
	# yalnız dışa aktarma ön ayarının gömülü argümanını döndürdü.
	#
	# Sonucu şu: depodaki `OS.get_environment("NH_QA_AIM")` türü kancaların
	# hepsi CİHAZDA HİÇ ÇALIŞMAMIŞTI — yalnız masaüstü ölçümlerinde. Bu,
	# "hiçbir şey yapmayan çağrı yolu" kusur sınıfının bir örneği.
	#
	# Cihazda çalışan yol: hata ayıklama derlemesi `adb run-as` ile
	# yazılabilir, yayın derlemesi değil. QA aracı bayrakları
	# `user://.qa_bayrak` dosyasına virgülle ayırarak yazar.
	if not FileAccess.file_exists("user://.qa_bayrak"):
		return false
	var f := FileAccess.open("user://.qa_bayrak", FileAccess.READ)
	if f == null:
		return false
	# `strip_edges()` SAVUNMA AMAÇLI: araç `printf %s` ile satır sonu YAZMIYOR,
	# ama dosya elle ya da `echo` ile yazılırsa sondaki "\n" son bayrağa
	# yapışır ve eşleşme sessizce kaçar.
	for b in f.get_as_text().strip_edges().split(",", false):
		if (b as String).strip_edges() == "--magaza-kare":
			return true
	return false

func _oku(anahtar: String, varsayilan):
	# NOT: `:=` KULLANILAMAZ — koşullu ifadenin tipi çıkarılamıyor ve parse hatası
	# verir ("Cannot infer the type"). Açık tip zorunlu.
	var sb: Node = null
	var ml := Engine.get_main_loop()
	if ml and ml.has_method("get_root"):
		sb = (ml as SceneTree).root.get_node_or_null("/root/SaveBus")
	if sb and sb.has_method("get_value"):
		return sb.call("get_value", anahtar, varsayilan)
	var cf := ConfigFile.new()
	if cf.load("user://reklam.cfg") != OK:
		return varsayilan
	return cf.get_value("reklam", anahtar, varsayilan)


func _yaz(anahtar: String, deger) -> void:
	# NOT: `:=` KULLANILAMAZ — koşullu ifadenin tipi çıkarılamıyor ve parse hatası
	# verir ("Cannot infer the type"). Açık tip zorunlu.
	var sb: Node = null
	var ml := Engine.get_main_loop()
	if ml and ml.has_method("get_root"):
		sb = (ml as SceneTree).root.get_node_or_null("/root/SaveBus")
	if sb and sb.has_method("set_value"):
		sb.call("set_value", anahtar, deger)
		return
	var cf := ConfigFile.new()
	cf.load("user://reklam.cfg")            # yoksa boş başlar, sorun değil
	cf.set_value("reklam", anahtar, deger)
	cf.save("user://reklam.cfg")


## Bir kayıp yaşandı. Reklam gösterilmesi gerekiyorsa gösterir.
## Dönüş: reklam gösterildi mi (oyunun akışı beklemeli mi).
func kayip_oldu(kok: Node) -> bool:
	# ── REKLAMSIZ SÜRÜM ALINDIYSA HİÇBİR REKLAM ÇIKMAZ ──────────────────────
	# Satın alma bir SÖZDÜR. "Reklamsız" alan oyuncuya bir kez bile reklam
	# göstermek, para iadesi ve kötü yorumdan daha ağır bir güven kaybıdır.
	# Bu kontrol EN BAŞTA durur: sayaç bile artmaz, yoksa sürümü sonradan alan
	# oyuncu geçmiş kayıplarının borcunu ödemiş olurdu.
	if _reklamsiz_mi():
		return false
	var n := int(_oku(K_KAYIP, 0)) + 1
	_yaz(K_KAYIP, n)
	if n <= MUAF_KAYIP:
		return false
	if (n - MUAF_KAYIP) % KAYIP_ARALIGI != 0:
		return false
	# ── SAAT GERİ ALINARAK REKLAMDAN KAÇILAMAZ ─────────────────────────────
	#
	# BULUNAN İSTİSMAR: 90 saniyelik kilit `Time.get_unix_time_from_system()`
	# ile ölçülüyordu, yani CİHAZ SAATİNE. Telefonun saatini ileri alan oyuncu
	# `K_SON` alanına uzak bir gelecek yazdırıyor; sonra saati geri aldığında
	# `simdi - son` kalıcı olarak NEGATİF kalıyor ve koşul bir daha asla
	# geçmiyordu. Tek seferlik bir ayarla reklamlar temelli susuyordu.
	#
	# ÇÖZÜM: kayıtlı zaman gelecekteyse bu ancak saatin oynatılmasıyla olur —
	# o değer çöptür, şimdiki zamana çekilir. Böylece kilit en fazla bir kez
	# atlatılır, kalıcı olarak devre dışı bırakılamaz.
	#
	# TAM KORUMA SUNUCU İSTER ve bu oyunlar çevrimdışı; amaç kusursuzluk değil,
	# "bir kez ayarla, ömür boyu reklamsız" açığını kapatmak.
	var son := float(_oku(K_SON, 0.0))
	var simdi := float(Time.get_unix_time_from_system())
	if son > simdi:
		son = simdi
		_yaz(K_SON, simdi)
	if simdi - son < MIN_SANIYE:
		return false
	_yaz(K_SON, simdi)
	_goster(kok)
	return true


## Reklamı göster. Servis bağlanınca burası SDK çağrısına döner.
##
## ── SERVİS BAĞLI DEĞİLKEN YER TUTUCU EKRANA ÇIKMAZ ─────────────────────────
##
## BULUNAN KUSUR: aşağıdaki yer tutucu, gerçek bir reklam servisi olmadığı hâlde
## oyuncuya TAM EKRAN "REKLAM YERİ (servis bağlanınca video gelecek)" perdesi
## gösteriyordu — hem de `layer = 90` ile her şeyin üstünde. Bu hâliyle yayına
## çıkan derlemede oyuncu, her birkaç kayıpta bir hata ayıklama metni görürdü.
## Apple bunu "App Completeness" (yer tutucu/işlevsiz içerik) kapsamında,
## Google da "kullanıcıyı yanıltan içerik" kapsamında REDDEDER.
##
## Yer tutucunun kendisi geliştirme sırasında işe yarıyor (akışı görmek için),
## bu yüzden silinmedi: `SERVIS_BAGLI` ve hata ayıklama derlemesi koşuluna
## bağlandı. Yayın derlemesinde (`OS.is_debug_build()` false) hiç çizilmez.
func _goster(kok: Node) -> void:
	if not SERVIS_BAGLI and (not OS.is_debug_build() or _magaza_karesi_mi()):
		# Servis yok ve bu bir yayın derlemesi: hiçbir şey gösterme, sessizce geç.
		# Sayaç zaten arttı; gerçek servis bağlanınca akış olduğu gibi çalışır.
		reklam_kapandi.emit()
		return
	# TODO(reklam-servisi): AdMob geldiğinde burası
	#   InterstitialAd.show()  →  kapanınca `reklam_kapandi` yayınla
	# olacak. Yer tutucu o zaman silinir.
	# ── REKLAM AÇIKKEN OYUN DURUR VE SES SUSAR ─────────────────────────────
	#
	# BULUNAN KUSUR: perde açılıyordu ama oyun ARKADA ÇALIŞMAYA DEVAM
	# EDİYORDU. Gerçek bir tam ekran reklamda bunun iki sonucu var:
	#   1) Oyuncu ekranı göremezken simülasyon sürüyor — yani reklam yüzünden
	#      ölüyor ya da ilerleme kaybediyor. Oyun mağazalarında en sık şikâyet
	#      edilen reklam kusurlarından biri budur.
	#   2) Oyun müziği reklamın sesiyle üst üste biniyor.
	#
	# ÖNCEKİ DURUM SAKLANIYOR: oyun ZATEN duraklatılmış olabilir (sonuç paneli,
	# duraklatma menüsü). Reklam kapanınca körü körüne `paused = false` yapmak
	# o menüleri de açardı. Aynısı ses için: susturulmuş oyunu açmamalıyız.
	_onceki_duraklatma = kok.get_tree().paused
	_onceki_sessiz = AudioServer.is_bus_mute(0)
	kok.get_tree().paused = true
	AudioServer.set_bus_mute(0, true)

	_yer_tutucu = CanvasLayer.new()
	_yer_tutucu.layer = 90        # her şeyin üstünde
	# Ağaç duraklatıldığı için perde de duraklatılırsa hiç çizilmez.
	_yer_tutucu.process_mode = Node.PROCESS_MODE_ALWAYS
	kok.add_child(_yer_tutucu)

	var arka := ColorRect.new()
	arka.color = Color(0.02, 0.02, 0.04, 0.94)
	arka.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_yer_tutucu.add_child(arka)

	var yazi := Label.new()
	yazi.text = "REKLAM YERİ\n(servis bağlanınca video gelecek)"
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	yazi.add_theme_font_size_override("font_size", 26)
	yazi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_yer_tutucu.add_child(yazi)

	# Yer tutucu 2.5 saniyede kapanır; gerçek reklam kendi süresini kullanacak.
	kok.get_tree().create_timer(2.5).timeout.connect(_kapat)


func _kapat() -> void:
	if _yer_tutucu and is_instance_valid(_yer_tutucu):
		# Ağacı ve sesi reklam ÖNCESİNDEKİ hâline döndür — körü körüne açma
		# (bkz. `_goster` içindeki gerekçe).
		var ml := Engine.get_main_loop()
		if ml and ml.has_method("get_root"):
			(ml as SceneTree).paused = _onceki_duraklatma
		AudioServer.set_bus_mute(0, _onceki_sessiz)
		_yer_tutucu.queue_free()
	_yer_tutucu = null
	reklam_kapandi.emit()


## Reklamsız sürüm satın alınmış mı. `IapBus` yoksa (henüz eklenmemiş oyun)
## güvenli varsayım: alınmamış.
func _reklamsiz_mi() -> bool:
	var yol := "res://addons/umuty_engine/scripts/iap_bus.gd"
	if not ResourceLoader.exists(yol):
		return false
	var iap = load(yol).new()
	var sonuc: bool = iap.sahip_mi(iap.URUN_REKLAMSIZ)
	iap.free()
	return sonuc


## Test/hata ayıklama: sayaçları sıfırla.
func sifirla() -> void:
	_yaz(K_KAYIP, 0)
	_yaz(K_SON, 0.0)


## ═══════════════════════════════════════════════════════════════════════════
## MASA BANDI — okey'e özel, kullanıcının açık isteği
## ═══════════════════════════════════════════════════════════════════════════
##
## "okey oyununda ekstra olarak masada bir köşeye belki de ıstakaya falan
##  dikdörtgen ya da kare reklam koymak, belli bir süre durup giden ve arada
##  gelen"
##
## KONUM: SAĞ ÜST — Bot 2 ile Bot 3 panelleri arasındaki boşluk.
##
## SOL ÜST DENENDİ VE EKRANDA REDDEDİLDİ: orada "SENİN SIRAN — taş at · yığın 48"
## durum yazısı ve Bot 1 panelinin üstü var; bant ikisini birden kapattı.
## Reklamın oyun bilgisini örtmesi, reklamı kaldırmaktan daha kötüdür — oyuncu
## sırasının geldiğini göremez.
##
## ISTAKAYA YAKIN KOYMAK DA REDDEDİLDİ: taş sürüklerken parmağın altında kalır
## ve yanlışlıkla reklama basılır. Bu gelir açısından da kötüdür — yanlış
## tıklama Google tarafından cezalandırılır, hesap askıya alınabilir.
##
## RİTİM: `GORUNUR_SN` kadar durur, `GIZLI_SN` kadar kaybolur, tekrar gelir.
## Sürekli duran bant masayı kalabalıklaştırır; hiç gelmeyen bant gelir üretmez.
## ── BOYUT AdMob FORMATINA OTURTULDU (300×250 "MEDIUM_RECTANGLE" oranı) ─────
##
## BULUNAN KUSUR: 268×210 idi ve bu HİÇBİR AdMob banner formatına karşılık
## gelmiyor. Geçerli formatlar (dp): 320×50, 320×100, 300×250, 468×60, 728×90.
## Yer tutucu keyfi bir orandayken gerçek `BannerAd` yerleştirildiğinde reklam
## ya kırpılır ya da esneyip bozulur — ikisi de Google'ın "reklam görünürlüğü"
## kurallarına takılır.
##
## 300×250 seçildi çünkü masa köşesine oturan tek DİKDÖRTGEN format bu; öteki
## dördü ince şerittir ve okey masasında yatay şerit ya ıstakayı ya panelleri
## keser. Oran birebir korunuyor: 264×220 = 300×250 × 0.88. Tuval birimi ile dp
## aynı şey DEĞİL (1280×720 tuval cihaza göre ölçekleniyor); burada garanti
## edilen ORAN, mutlak boyutu gerçek SDK belirleyecek.
##
## Genişlik 268→264 daralınca sağ kenar 1112→1108 oldu; Bot 2 ile Bot 3
## panelleri arasındaki boşlukta kalmaya devam ediyor (tuval 1280 geniş).
const BANT_BOYUT := Vector2(264.0, 220.0)
const BANT_KONUM := Vector2(844.0, 120.0)
const GORUNUR_SN := 25.0
const GIZLI_SN := 45.0
## Oyun başlar başlamaz bant çıkmaz — oyuncu önce masayı görsün.
const ILK_GECIKME_SN := 20.0

var _bant: CanvasLayer
var _bant_kok: Node
## MENÜ AÇIKKEN BANT ÇIKMAZ — bu bir MASA bandıdır.
##
## CİHAZDA GÖRÜLDÜ (okey, 2026-08-30): bant konumu (844,120)+264×220 ana menü
## kartının sağ kenarına, tam KURALLAR düğmesinin üstüne düşüyordu. Katman 15
## menünün (10) üstünde olduğu için düğme bandın ALTINDA kalıyordu.
##
## NEDEN CİDDİ: bu dosyanın `_bant_goster` içindeki notu tam olarak bu riski
## anlatıyor — oyuncu bir arayüz öğesine dokunmak isterken parmağı banda denk
## gelirse bu YANLIŞLIKLA REKLAM TIKLAMASI olur; Google bunu geçersiz trafik
## sayar, yaptırımı HESAP ASKIYA ALMADIR. Orada katman düşünülmüş, menünün
## kendisinin de dokunulacak düğmeler taşıdığı atlanmıştı.
##
## Bant yalnız MASADA gösterilir; menü kapanınca döngü kaldığı yerden sürer.
var _menu_acik := false


## Masa bandını başlat. Oyun sahnesinden bir kez çağrılır.
func bant_baslat(kok: Node) -> void:
	if _reklamsiz_mi():
		return                    # reklamsız sürüm: bant hiç başlamaz
	_bant_kok = kok
	kok.get_tree().create_timer(ILK_GECIKME_SN).timeout.connect(_bant_goster)


func _bant_goster() -> void:
	if _bant_kok == null or not is_instance_valid(_bant_kok):
		return
	# ── SATIN ALMA HER DÖNGÜDE KONTROL EDİLİR, YALNIZ BAŞLANGIÇTA DEĞİL ─────
	#
	# BULUNAN HATA: `bant_baslat()` reklamsız kontrolünü BİR KEZ, `_ready`
	# anında yapıyordu. Oyuncu oyun SIRASINDA ayarlardan reklamsız sürümü
	# alırsa bant çalışmaya devam ediyordu — para ödendi, reklam duruyor.
	# Interstitial'da bu sorun yok (`kayip_oldu` her seferinde kontrol ediyor);
	# yalnız bant kendi zamanlayıcı döngüsüyle döndüğü için kaçmıştı.
	if _reklamsiz_mi():
		_bant_kok = null          # döngüyü kalıcı olarak durdur
		return
	if _menu_acik:
		# Menü açık: bandı çizme ama DÖNGÜYÜ SÜRDÜR — menü kapanınca çıkar.
		_bant_kok.get_tree().create_timer(2.0).timeout.connect(_bant_goster)
		return
	# ── YER TUTUCU BANT YAYINDA ÇİZİLMEZ ───────────────────────────────────
	#
	# Bu koruma ARA REKLAMDA vardı (`_goster`, yukarısı) ama BANTTA YOKTU.
	# Cihazda görüldü (2026-08-31, okey, ilk el): masanın ortasında "REKLAM"
	# yazan sahte bir kutu belirdi ve gösterge taşının üstüne bindi. Koruma
	# olmadığı için bu kutu YAYIN derlemesinde de çıkardı.
	#
	# Apple bunu "App Completeness" (yer tutucu/işlevsiz içerik), Google da
	# "kullanıcıyı yanıltan içerik" kapsamında REDDEDER — ara reklam künyesi
	# bunu zaten yazıyordu; eksik olan aynı satırın burada da olmasıydı.
	#
	# Yer tutucu geliştirmede işe yarıyor, bu yüzden silinmedi: hata ayıklama
	# derlemesinde çizilmeye devam eder, döngü de sürer ki servis bağlanınca
	# akış olduğu gibi çalışsın.
	if not SERVIS_BAGLI and (not OS.is_debug_build() or _magaza_karesi_mi()):
		_bant_kok.get_tree().create_timer(GORUNUR_SN).timeout.connect(_bant_goster)
		return
	# TODO(reklam-servisi): AdMob geldiğinde burası BannerAd yerleşimi olacak.
	_bant = CanvasLayer.new()
	# ── KATMAN 40 DEĞİL 15 — YORUM DOĞRUYDU, SAYI YANLIŞTI ─────────────────
	#
	# Burada 40 yazıyordu ve yanındaki yorum "duraklat/modal altında" diyordu.
	# Yorumun anlattığı şey doğruydu, sayı onu sağlamıyordu. Okey'deki gerçek
	# katmanlar (scripts/main.gd):
	#     masa 5 · menü 10 · çetele 20/25/26 · öğretici 28 · duraklatma 30
	# 40, bunların HEPSİNİN üstü. Yani bant duraklatma menüsünün ve öğreticinin
	# üzerine çiziliyordu.
	#
	# NEDEN CİDDİ: `scripts/ui/score_board.gd:100` panelde "kapatmak için dokun"
	# yazıyor. Oyuncu paneli kapatmak için ekrana dokunduğunda parmağı bandın
	# üstüne denk gelirse bu YANLIŞLIKLA REKLAM TIKLAMASI olur. Google bunu
	# geçersiz trafik sayar; yaptırımı gelir kesintisi ve HESAP ASKIYA ALMADIR.
	# Bu dosyanın başındaki "ıstakaya yakın koyma" gerekçesiyle aynı hata —
	# orada konum düşünülmüş, burada katman atlanmış.
	#
	# 15: masanın ve menünün üstünde (bant görünür), tüm pencerelerin altında
	# (pencere açıkken bant onun arkasında kalır, dokunuşu çalamaz).
	_bant.layer = 15
	_bant_kok.add_child(_bant)

	var kutu := ColorRect.new()
	kutu.color = Color(0.06, 0.09, 0.07, 0.92)
	kutu.position = BANT_KONUM
	kutu.size = BANT_BOYUT
	_bant.add_child(kutu)

	var cerceve := ReferenceRect.new()
	cerceve.border_color = Color(1.0, 0.82, 0.40, 0.55)
	cerceve.border_width = 2.0
	cerceve.editor_only = false
	cerceve.position = BANT_KONUM
	cerceve.size = BANT_BOYUT
	_bant.add_child(cerceve)

	var yazi := Label.new()
	yazi.text = "REKLAM"
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	yazi.add_theme_font_size_override("font_size", 20)
	yazi.position = BANT_KONUM
	yazi.size = BANT_BOYUT
	_bant.add_child(yazi)

	_bant_kok.get_tree().create_timer(GORUNUR_SN).timeout.connect(_bant_gizle)


func _bant_gizle() -> void:
	if _bant and is_instance_valid(_bant):
		_bant.queue_free()
	_bant = null
	if _bant_kok and is_instance_valid(_bant_kok):
		_bant_kok.get_tree().create_timer(GIZLI_SN).timeout.connect(_bant_goster)


## Menü/tam ekran arayüz açıldı veya kapandı. Açıkken masa bandı çizilmez.
func bant_menu_durumu(acik: bool) -> void:
	_menu_acik = acik
	if acik and _bant and is_instance_valid(_bant):
		_bant.queue_free()
		_bant = null
