extends Node2D

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")

# ── QA KANCALARI YALNIZ HATA AYIKLAMA DERLEMESİNDE OKUNUR ───────────────────
#
# Bu dosyadaki `OS.get_environment(...)` çağrıları geliştirme/ölçüm kancasıdır.
# Denetimde bulundu: yayın koduna gömülü duruyorlardı ve bazıları oynanışı
# doğrudan değiştiriyordu — `TUMBLE_COURSE` kayda `course_unlocked` yazıp TÜM
# bölümleri kalıcı açıyor, `NH_QA_AIM` nişanı devralıp otomatik ateş ediyor,
# `DASH_DIST` mesafeyi ileri sarıyor.
#
# GERÇEKÇİ CİDDİYET: normal bir Android/iOS cihazında kullanıcı uygulamaya
# ortam değişkeni geçiremez (kök ya da adb gerekir), yani telefonda pratik bir
# istismar değildi. Ama masaüstü dışa aktarımında tek satırlık bir kabuk
# komutuyla çalışır ve her hâlükârda hata ayıklama kancasının yayın
# derlemesinde durmasının bir gerekçesi yok.
#
# `OS.is_debug_build()` editörden/kaynaktan koşarken true döner, dışa
# aktarılmış YAYIN derlemesinde false. Böylece QA araçları (tools/qa/*)
# çalışmaya devam eder, oyuncunun eline geçen sürümde kanca ölüdür.

## KADRAJ DERECELENDİRMESİ — vinyet + köşe soluklaştırma + ayrık tonlama.
## Ölçüm altı oyunun altısında da histogramın GÖLGE bandının boş olduğunu
## gösterdi; siyah çıpası olmayan görüntü ne kadar renk katılırsa katılsın
## "yıkanmış" görünür. Bkz. addons/umuty_engine/scripts/frame_grade.gd
const FRAME_GRADE := preload("res://addons/umuty_engine/scripts/frame_grade.gd")
## Night Hunt — ana sahne. Arazi, oyuncu, düşman dalgaları, atış çözümü.
##
## SORUMLULUK: bu dosya akışı sürer. Ragdoll fiziği `entities/ragdoll.gd`de,
## silah verisi `core/weapons.gd`de, arazi `systems/terrain.gd`de.

const WAVE_BASE := 3
const SPAWN_AHEAD := 620.0

var terrain: Terrain
## Bu koşunun haritası. Boşsa eski rastgele arazi kullanılır.
var _harita: Dictionary = {}
var player: HunterPlayer
var enemies: Array = []
## Editör dışında yaratılan betiklerde `class_name` kayıtlı olmayabilir;
## `preload` her durumda çözülür (bkz. touch_controls.gd başlığı).
const TOUCH_CONTROLS := preload("res://scripts/systems/touch_controls.gd")
## DONATIM EKRANI — `class_name` kullanmıyor (gerekçe o dosyanın başında:
## genel sınıf önbelleği editörsüz koşumda güncellenmiyor).
const DONATIM := preload("res://scripts/ui/donatim.gd")
## ZAMAN KANALI — hit-stop ve yavaş çekim. Ölçüm (`tools/qa/his.py`) bu oyunda
## zaman kanalının HİÇ kullanılmadığını gösterdi: her olay 1-2 kanalda kalıyordu.
const TIME_FX := preload("res://addons/umuty_engine/scripts/time_fx.gd")
var _zaman = null
var _touch = null
var barrels: Array = []
var wave := 1

## Yükseliş sistemi. Dalga temizlenince oyuncuya üç yetenek teklif edilir,
## biri seçilir; aynı anda en çok `Yetenek.SLOT` (4) taşınır.
var yetenek: Yetenek = null
var score := 0
## GÜNLÜK SERİ + HAFTALIK MEYDAN OKUMA — `addons/umuty_engine/scripts/`
## altındaki iki saf mantık sınıfı (11 oyunda aynı md5). Koşu bitince işlenir.
var seri: RefCounted = null
var etkinlik: RefCounted = null
var kills := 0
var _rng := RandomNumberGenerator.new()
var _cam: Camera2D

## Kameranın en alçak zeminin ne kadar altını gösterebileceği (dünya px).
## Gerekçe ve ölçüm `_cam.limit_bottom` atamasının başında.
##
## 180 → 100 (2026-09-24, insan gözü denetimi). Cihazda ölçüldü: zemin bandı
## y=713'te başlıyordu, yani **ekranın %34'ü** düz tekrarlayan kahverengi bir
## doku ve içinde HİÇBİR ŞEY yok — ne oynanış ne derinlik. Büyük stüdyo
## ölçütünde ekranın üçte birini boş dokuya vermek savunulamaz. 100'de bant
## yarıya iner ve kazanılan yer gökyüzüne gider; uçan düşmanlar (Hayalet Uçan,
## Vampir Tırmanan) zaten orada yaşıyor, yani alan oyunun ihtiyacı olan yere
## geçiyor. Oyuncunun ayakları hâlâ rahat görünüyor (oyuncu ~80 px).
const ZEMIN_ALTI_PAY := 100
var _hud: NightHud
var _night := 0.0            # 0 = gündüz, 1 = gece

## ── QA NİŞAN YARDIMI — YALNIZ OTOMATİK YAKALAMA İÇİN ────────────────────────
##
## SORUN ÖLÇÜLDÜ: `tools/qa/play.py` botu bu oyunda 150 saniyede dalga 1'i
## geçemiyor. Gökyüzü rengi beş ayrı zaman noktasında birebir aynı çıktı
## (RGB 61,138,192). Sebep botun beceriksizliği değil, KONTROL MODELİ:
## nişan `get_global_mouse_position()`e kilitli, bot ise fareyi rastgele
## oynatıyor — ateş ediyor ama mermiler boşa gidiyor.
##
## SONUCU CİDDİ: gece/gündüz döngüsü `gece = (dalga−1)/9` ile ilerlediği için
## bot hep gündüzde kalıyor. Yani oyunun İMZA MEKANİĞİ ve görsel kimliği olan
## gece sahnesi otomatik regresyon ölçümlerinde HİÇ görülmüyordu.
##
## ÇÖZÜM: genel botun düşmanları bilmesi mümkün değil — ama oyun biliyor.
## `NH_QA_AIM` ortam değişkeni ayarlıysa nişan en yakın CANLI düşmana kilitlenir.
## Normal oyunda bu değişken yoktur ve tek satır bile çalışmaz; oyuncu deneyimi
## kesinlikle etkilenmez. Otomatik nişan bir OYUN kolaylığı değil, ÖLÇÜM aracıdır.
## ── DALGA SABRI: BEKLEMENİN FİYATI ──────────────────────────────────────
##
## Dalga yalnız BÜTÜN düşmanlar ölünce ilerliyor. Yani hiç öldürmeyen bir
## oyuncu sonsuza kadar bekleyebilir: ölçüldü (`tools/qa/denge_nh.py`),
## bacak-spam politikası üç tohumun birinde hiç ölmeden **dalga 2'de 8
## öldürmeyle** takıldı — kaybedilemeyen ve ilerlenemeyen bir durum.
##
## Topallatma oyuncuya zaman SATIYOR (bkz. `ragdoll.gd` TOPAL_SURE). Satılan
## şeyin fiyatı sabit kalırsa satın alma sınırsız olur. Öfke o fiyatı
## yükseltir: `DALGA_SABRI` saniyeden sonra hayatta kalan düşmanlar
## hızlanmaya başlar. Beklemek hâlâ geçerli bir taktik, ama artık bir bedeli
## var — "zaman kaynağı" ancak böyle bir kaynaktır.
const DALGA_SABRI := 45.0     # sn — bu süreye kadar öfke yok
const OFKE_ARTIS := 0.25      # her OFKE_ADIM saniyede eklenen çarpan
const OFKE_ADIM := 20.0       # sn
const OFKE_TAVAN := 2.5       # çarpan üst sınırı
var _dalga_t := 0.0

var _qa_nisan := false
var _qa_aim := Vector2.ZERO
## QA tohumu verildiyse nişan fareye değil sabit bir noktaya bakar (bkz. _process).
var _qa_sabit_nisan := false


## ── QA KANCASI: ORTAM DEĞİŞKENİ **VEYA** KOMUT SATIRI ─────────────────────
##
## Yukarıdaki künye kancaların yayın derlemesinde ölü olduğunu anlatıyor ve bu
## doğru. Anlatmadığı şey şu: Android'de uygulamaya ortam değişkeni GEÇİRMEK
## de mümkün değil (`adb shell am start` bunu desteklemiyor), yani kancaların
## hiçbiri CİHAZDA hiç çalışmamıştı — yalnız masaüstü ölçümlerinde.
##
## Bedeli mağaza karelerinde görüldü (2026-11-08): dokunulmayan oyun 28.
## saniyede bitiyor (`touch_controls.gd` ölçümü), otomatik nişan açılamıyordu,
## ve dört mağaza karesinin dördü de "AV BİTTİ · DALGA 1 · PUAN 0" ölüm
## paneliydi. Mağazada oyuncunun anında öldüğü reklam ediliyordu.
##
## Cihazda çalışan yol `user://.qa_bayrak` dosyasıdır (gerekçesi gövdede).
##     adb shell run-as <paket> sh -c 'printf %s --nh-qa-aim > files/.qa_bayrak'
## Aynı `OS.is_debug_build()` kapısının arkasında — yayın derlemesinde ölü,
## üstelik yayın derlemesi `run-as` da kabul etmez.
func _qa_kanca(cevre: String, bayrak: String) -> String:
	if not OS.is_debug_build():
		return ""
	var d := OS.get_environment(cevre)
	if d != "":
		return d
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
		return ""
	var f := FileAccess.open("user://.qa_bayrak", FileAccess.READ)
	if f == null:
		return ""
	for a in f.get_as_text().strip_edges().split(",", false):
		var t := (a as String).strip_edges()
		if t == bayrak:
			return "1"
		if t.begins_with(bayrak + "="):
			return t.substr(bayrak.length() + 1)
	return ""

func _ready() -> void:
	# ── SİMGE YEDEĞİ ────────────────────────────────────────────────────
	# Android 15+ renkli emoji yazı tipini Godot çizemiyor; simgeler
	# ekranda SESSİZCE kayboluyor. Pakete konan tek-renk simge yüzü her
	# yazı tipine yedek olarak bağlanır. (bkz. simge_yedegi.gd)
	SIMGE_YEDEGI.kur()
	# ── PALET BAĞLANIR ──────────────────────────────────────────────────
	# `UiKit` renkleri bir palet kaynağına bakar; atanmazsa dosyadaki eski
	# sabitler (240° mor ikincil düğme) kullanılır ve o mor bu oyunun ton
	# ailesiyle hiç kesişmiyor — "tek karede üç ton ailesi" bulgusunun
	# üçüncü ailesi buydu. Bağlanınca düğme oyunun kendi rampasından gelir.
	# Kontrast bağlamadan ÖNCE ölçüldü (bkz. BUTUNLUK_OLCUMU §30): roller
	# birer kademe kaydırıldıktan sonra yazı/gövde 6,39–9,65:1, WCAG AA üstü.
	UiKit.palet = load("res://assets/palet.tres")
	UiKit.tipografi = load("res://assets/tipografi.tres")
	Hareket.etkin = load("res://assets/hareket.tres")
	# ── SERİ + MEYDAN OKUMA YÜKLENİR (işlenmez) ─────────────────────────
	# İşleme koşu bitiminde (`_oyuncu_oldu`). Burada yalnız kayıt okunur.
	seri = load("res://addons/umuty_engine/scripts/seri.gd").sozlukten(
		SaveBus.get_value("seri", {}))
	etkinlik = load("res://addons/umuty_engine/scripts/etkinlik.gd").sec(
		load("res://addons/umuty_engine/scripts/etkinlik.gd").hafta_anahtari(
			Time.get_date_string_from_system()))
	etkinlik.yukle(SaveBus.get_value("etkinlik", {}), etkinlik.anahtar)
	_qa_nisan = _qa_kanca("NH_QA_AIM", "--nh-qa-aim") != ""
	# ── QA: SABİT TOHUM ──────────────────────────────────────────────────────
	#
	# `randomize()` arazi biçimini, varil yerlerini ve düşman doğuşunu her
	# koşuda değiştiriyor. Görsel regresyon bunu GÜRÜLTÜ olarak ölçtü ve sahne
	# eşiğini 0.2573'e kalibre etti — o kadar yüksek bir eşik referansı
	# işlevsiz kılar, çünkü gerçek bir bozulma bile altında kalır.
	# `NH_SEED` ayarlıysa dünya SABİT kurulur. Normal oyunda değişken yoktur.
	var _sd := _qa_kanca("NH_SEED", "--nh-seed")
	if _sd != "":
		_rng.seed = int(_sd)
		_qa_sabit_nisan = true
	else:
		_rng.randomize()
	# ── DONATIM EKRANI — KOŞU KURULMADAN ÖNCE ───────────────────────────────
	#
	# Ekran dünyadan ÖNCE açılır, çünkü seçimin biri HARİTA: arazi kurulduktan
	# sonra seçim yapmak sahneyi yeniden yüklemeyi gerektirirdi.
	#
	# ⚠ KOŞUL `current_scene == self` — BU BİR TEST ARKA KAPISI DEĞİL.
	# Ekran `get_tree().paused = true` yapar ve dalga doğumunu onaya kadar
	# bekletir; yani TÜM ağacı durdurur. Bunu yapma hakkı yalnız GERÇEKTEN
	# çalışan sahnenin vardır. `tests/` altındaki 20 test bu sahneyi
	# `root.add_child(...)` ile bir alt düğüm olarak kuruyor (o yolda
	# `current_scene` boş kalır) — orada ağacı durdurmak, ölçüm yapan koşucuyu
	# da durdurmak olurdu. Aynı kural `tools/qa` sondaları için de geçerli.
	if get_tree().current_scene == self:
		_donatim_ac()
		return
	_kosuyu_kur()


## ═══════════════════════════════════════════════════════════════════════════
## QA EKRAN KANCASI — GÖRSEL KAPININ KODLA KURULAN EKRANLARI GÖREBİLMESİ İÇİN
## ═══════════════════════════════════════════════════════════════════════════
##
## NEDEN VAR: `tools/qa/shoot.gd` artık `QA_EKRAN` ortam değişkeni ayarlıysa
## ağaçta `qa_ekran` YÖNTEMİ olan düğümü arıyor (sınıf adına göre değil) ve
## hiçbir düğüm ekranı açamazsa yakalamayı çıkış kodu 3 ile DÜŞÜRÜYOR.
## Gerekçe o dosyada yazılı: `docs/qa/baselines/` altındaki referansların
## tamamı ANA KARE; ayarlar · duraklat · sonuç ekranlarının tabanı sekiz
## oyunun sekizinde de yoktu, yani o ekranlar baştan aşağı bozulsa kapı
## YEŞİL kalıyordu. Boş/yanlış kareyi kaydedip "✓" demek bu deponun en
## pahalı tuzağı.
##
## Bu ekranlar `.tscn` DEĞİL — kodla kuruluyor, bu yüzden `QA_SCENE` ile
## yüklenemezler; yöntem varlığına göre arama tek yol.
##
## İKİ AD VERİLDİ:
##   · "ayarlar" — night-hunt'ın TEK ayar yüzeyi künye panelidir (menü yok);
##     dil, titreşim ve müzik anahtarlarının üçü de orada. İstenen ad bu.
##   · "donatim" — silah/harita seçim ekranı. İSTENMEDİ, EKLENDİ: ekran
##     2026-10-31'de doğdu ve HİÇ referansı yok, yani 24 silah kartının
##     düzeni, kilit etiketleri ve aile uyarısı şu an tamamen korumasız.
##     Yeni bir ekranı korumasız bırakmak, az önce kapatılan kusurun
##     aynısıdır.
##
## DÖNÜŞ: ekran gerçekten açıldıysa true. Tanımadığı ad için FALSE döner —
## `shoot.gd` aramaya devam edebilsin ve açılamayan ekran SESSİZCE
## başarıya yazılmasın.
##
## Normal oyunda hiçbir yerden çağrılmaz.
func qa_ekran(ad: String) -> bool:
	match ad:
		"ayarlar":
			# HUD yoksa (donatım ekranı hâlâ açıkken) ayar paneli YOK.
			# `false` dönmek doğrusu: "açtım" demek sahte yeşil olurdu.
			if _hud == null or not _hud.has_method("_kunye_ac"):
				return false
			# ⚠ DURAKLAMA KALDIRILIYOR. Panel `get_tree().paused`a bakmıyor
			# ama `shoot.gd` kareyi almadan önce `Engine.time_scale = 0`
			# yapıyor; ağaç duraklı kalırsa panelin açılış tween'i hiç
			# koşmaz ve kare YARI SAYDAM yakalanır.
			get_tree().paused = false
			_hud.call("_kunye_ac")
			return true
		"donatim":
			# Donatım ekranı `_donatim_ac()` ile zaten açılıyor ve ağacı
			# duraklatıyor; QA yolunda yapılacak şey onu BULMAK, yeniden
			# kurmak değil (ikinci bir ekran kaydı iki kez yazardı).
			for k in get_children():
				if k is CanvasLayer:
					for c in (k as CanvasLayer).get_children():
						if c.has_method("qa_secili"):
							return true
			# ── AÇIK DEĞİLSE AÇ ───────────────────────────────────────────
			# ÖLÇÜLDÜ (2026-10-31): `shoot.gd` kareyi almadan önce
			# `_menuyu_gec()` (qa_play) çağırıyor ve donatım ekranı o yolda
			# KAPANIYOR. Yalnız "açık mı" diye bakan ilk sürüm bu yüzden
			# hep `false` döndü ve taban HİÇ ALINAMADI — yani deponun en
			# yeni ekranı görsel kapının tamamen dışında kalıyordu.
			# Kurmak güvenli: `_donatim_ac()` ağacı kendisi duraklatıyor ve
			# ekran kayda ancak ONAY'a basılınca yazıyor.
			_donatim_ac()
			for k2 in get_children():
				if k2 is CanvasLayer:
					for c2 in (k2 as CanvasLayer).get_children():
						if c2.has_method("qa_secili"):
							return true
			return false
		# ⚠ ÖLÜM PERDESİNİN TABANI YOKTU (eklendi 2026-11-22).
		# Oyuncu HER ölümde bu perdeyi görüyor: dalga · puan · en iyi +
		# iki düğme. Yerleşimi beş dilde hiç ölçülmemişti ve görsel
		# referansı da yoktu — kodla kurulduğu için `QA_SCENE` ile
		# yüklenemiyor, kanca olmadan hiçbir kapı göremez.
		# Sabit sayılar: puan oyundan gelirse taban her koşuda değişir
		# (`umuty-zamana-bagli-referans`).
		"bitis":
			if _hud == null or not _hud.has_method("oyun_sonu"):
				return false
			get_tree().paused = false
			_hud.call("oyun_sonu", 3, 0, 0)
			return true
	return false


## Donatım ekranı: oyuncu iki silahını ve haritasını seçer, sonra koşu kurulur.
##
## Ekran kayda yazar (`nh_silah_1`, `nh_silah_2`, `nh_harita`); `_kosuyu_kur()`
## aşağıda o kaydı OKUR. Yani ekran ile koşu arasındaki tek bağ KAYIT —
## ekranı kaldırsan koşu yine kurulur, koşuyu değiştirsen ekran bozulmaz.
func _donatim_ac() -> void:
	# ── MÜZİK: SES SİSTEMİ MENÜDEN ÖNCE DOĞAR ───────────────────────────────
	# `_audio` eskiden `_kosuyu_kur()` içinde kuruluyordu, yani donatım ekranı
	# açıkken ses sistemi HENÜZ YOKTU ve menü bağlamı çalınamazdı. Kurulum
	# öne alındı; `_sesi_kur()` bir kezlik olduğu için `_kosuyu_kur()` yolu
	# (testlerin kullandığı yol) değişmeden çalışmaya devam eder.
	_sesi_kur()
	_audio.muzik("menu")
	var kat := CanvasLayer.new()
	# HUD katmanı 8; donatım onun ÜSTÜNDE olmalı, yoksa koşu kurulduğunda
	# HUD ekranın üstüne biner (HUD daha sonra doğar diye güvenmek kırılgan).
	kat.layer = 9
	add_child(kat)
	var ekran = DONATIM.new()
	kat.add_child(ekran)
	ekran.kur(maxi(wave, int(SaveBus.get_value("nh_en_iyi_dalga", 1))))
	ekran.hazir.connect(func() -> void:
		kat.queue_free()
		get_tree().paused = false
		_kosuyu_kur())
	get_tree().paused = true


## Ses sistemini BİR KEZ kurar. İki giriş yolu var (`_donatim_ac` ve
## `_kosuyu_kur`) ve ikisi de çağırıyor; ikinci çağrı hiçbir şey yapmaz.
##
## NEDEN BİR KEZLİK: iki `NightAudio` düğümü iki ortam akışı, iki müzik çifti
## ve 28 havuz yuvası demek olurdu — üstelik ikinci ortam katmanı birincinin
## üstüne binip gece sesini iki kat gürültülü yapardı.
func _sesi_kur() -> void:
	if _audio != null:
		return
	_audio = NightAudio.new()
	add_child(_audio)


func _kosuyu_kur() -> void:
	_build_world()
	_sesi_kur()
	# DALGA BAĞLAMI: menü parçasından koşu parçasına çapraz solma. Donatım
	# ekranından geçilmeyen yolda (testler, QA sondaları) bu doğrudan koşu
	# müziğini başlatır — `muzik()` aynı bağlamı iki kez almazsa iş yapmaz.
	_audio.muzik("dalga")
	_build_hud()
	# ── DOKUNMATİK KONTROL ───────────────────────────────────────────────────
	# Bu oyun 2026-08-19'a kadar TELEFONDA HİÇ OYNANAMIYORDU: hareket, nişan,
	# ateş, şarjör ve silah değiştirmenin tamamı klavye/fareye bağlıydı.
	# Katman masaüstü girdisini KALDIRMAZ, yanına eklenir.
	_zaman = TIME_FX.new()
	add_child(_zaman)
	_touch = TOUCH_CONTROLS.new()
	add_child(_touch)
	_touch.jump_pressed.connect(func() -> void: player.touch_jump = true)
	_touch.reload_pressed.connect(func() -> void: player.start_reload())
	_touch.weapon_cycled.connect(func(d: int) -> void: player.cycle_weapon(d))
	# ── IŞIKLAR ──────────────────────────────────────────────────────────────
	# FENER: avcının elindeki ışık. Yalnız baktığı yönü aydınlatır — arkası
	# karanlık kalır ve dönmek bir KARAR hâline gelir.
	_lantern = NightLighting.make_light(Color(1.0, 0.94, 0.76), 0.5, 3.1)
	add_child(_lantern)
	# NAMLU ALEVİ: ateş ettikçe parlar, hızla söner. Ateş etmek konumu ele verir.
	_muzzle = NightLighting.make_light(Color(1.0, 0.82, 0.45), 0.0, 1.7)
	add_child(_muzzle)
	# QA/hata ayıklama: NH_WAVE=10 ile gece dalgasını doğrudan yakalayabilmek için.
	var _w := _qa_kanca("NH_WAVE", "--nh-wave")
	if _w != "":
		wave = maxi(1, int(_w))
	# ── YETENEK SİSTEMİ BAĞLANIYOR ─────────────────────────────────────────
	# `scripts/systems/yetenek.gd` (430 satır) ve `data/content/yetenekler.json`
	# (24 yetenek) yazılmıştı ama HİÇBİR YERDEN ÇAĞRILMIYORDU: depoda
	# `Yetenek` adı yalnız kendi dosyasında geçiyordu. Yani sistem vardı,
	# oyuncu yoktu. Bu deponun en sık tekrarlanan kusuru — içerik üretilir,
	# sayaç yeşil olur, oyuncu hiç görmez (98 hikâye bölümü, 70 arena,
	# 6 dalga tipi). Burada kusur en uç hâlindeydi: içeriğin TAMAMI ölüydü.
	yetenek = Yetenek.new()
	yetenek.name = "Yetenek"
	add_child(yetenek)
	# TOHUM DETERMİNİSTİK: aynı tohum aynı teklif dizisi demek, yani bot
	# tekrarı ve görsel regresyon çalışır. QA `NH_SEED` ile başka bir diziyi
	# de yakalayabilsin diye ortam değişkeni okunuyor — `NH_WAVE` ile aynı
	# desen.
	var _tohum_s := _qa_kanca("NH_SEED", "--nh-seed")
	yetenek.kur(int(_tohum_s) if _tohum_s != "" else 20260822)
	player.yetenek = yetenek
	# ── KAP: KOŞUDA İKİ SİLAH TAŞINIR ──────────────────────────────────────
	# Katalogda 24 silah var ama oyuncu bir koşuda ikisini taşır. Sebep
	# `weapons.gd` başındaki kuralın devamı: silah bir SORUYA cevaptır ve
	# cevabı koşu başında seçmek bir karardır. 24 silah arasında tuşla
	# dolaşmak o kararı ortadan kaldırır — envanter gezmek oynanış değildir.
	#
	# Açılış dalgaya bağlı: ilk koşuda oyuncunun önünde 24 seçenek yoktur.
	var _acik := Weapons.acik(maxi(wave, int(SaveBus.get_value("nh_en_iyi_dalga", 1))))
	var _bir := String(SaveBus.get_value("nh_silah_1", ""))
	var _iki := String(SaveBus.get_value("nh_silah_2", ""))
	var _sec: Array = []
	# ── AYNI KİMLİK İKİ KEZ SAYILMAZ ────────────────────────────────────────
	# Kayıtta iki anahtar AYNI silahı gösteriyorsa (elle bozulmuş kayıt ya da
	# ekranın gelecekteki bir sürümü) eski kod ikisini de ekliyordu: oyuncu
	# aynı tüfeği iki yuvada taşıyor ve `cycle_weapon` hiçbir şey değiştirmiyor
	# gibi görünüyordu. Tekrarı burada kesmek, geri düşüşün ikinci yuvayı
	# FARKLI bir aileyle doldurmasını da sağlıyor.
	var _alindi: Dictionary = {}
	for _wid in [_bir, _iki]:
		if _wid == "" or _alindi.has(_wid):
			continue
		for _aday in _acik:
			if String((_aday as Dictionary)["id"]) == _wid:
				_alindi[_wid] = true
				_sec.append(_aday)
				break
	while _sec.size() < 2 and _sec.size() < _acik.size():
		# Varsayılan çift, FARKLI ailelerden seçilir: aynı ailenin iki
		# kademesini taşımak "iki silah" hissi vermez, aynı cevabın iki tonu olur.
		var _eklendi := false
		for _aday2 in _acik:
			var _wd: Dictionary = _aday2
			var _var_mi := _alindi.has(String(_wd["id"]))
			for _s2 in _sec:
				if String((_s2 as Dictionary).get("aile", "")) == String(_wd.get("aile", "")):
					_var_mi = true
			if not _var_mi:
				_alindi[String(_wd["id"])] = true
				_sec.append(_wd)
				_eklendi = true
				break
		# ── SONSUZ DÖNGÜ KORUMASI ───────────────────────────────────────────
		# Eski koşul yalnız `_sec.size() == 0` iken kırıyordu. Elde BİR silah
		# varken açık katalogdaki her silah aynı aileden olsa (tek aileli bir
		# katalog ya da kayıt bozulması) `for` hiçbir şey eklemez, `while`
		# koşulu da sağlanmaya devam eder: oyun AÇILIŞTA DONAR. Ölçülebilir
		# ölçüt "bu turda ekleme oldu mu" — ilerleme yoksa çıkılır.
		if not _eklendi:
			break
	# ── SEÇİLEN SİLAH GERÇEKTEN ELE ALINIR ──────────────────────────────────
	#
	# ÖLÇÜLEN KUSUR: `player.tasinan = _sec` yazılıyordu ama `player.weapon`
	# hâlâ kurulumdaki `Weapons.hepsi()[0]` idi ve `_equip()` bir daha hiç
	# çağrılmıyordu. Yani koşu, taşınan ikiliye AİT OLMAYAN bir silahla
	# başlıyordu; oyuncu silah değiştirince (`cycle_weapon`) ancak o zaman
	# kümeye giriyordu. Varsayılan ikilinin ilki tesadüfen katalogun ilk
	# silahı olduğu için kusur hiç görünmedi — donatım ekranı geldiğinde
	# "seçtiğim silah elimde değil" diye görünürdü.
	player.kusan(_sec)
	# TERS TEPKİ sahne işi: oyuncu yalnız "şok istiyorum" der, patlamayı
	# sahne kurar. Oyuncunun patlama yaratması, oyuncu sınıfını sahneye
	# bağımlı yapardı ve `damage_test` gibi sahnesiz testler kırılırdı.
	player.ters_tepki_istendi.connect(
		func(konum: Vector2, yaricap: float, hasar: float) -> void:
			_on_explosion(konum, yaricap, hasar))
	_spawn_wave()

var _backdrop: NightBackdrop
var _mod: CanvasModulate
var _lantern: PointLight2D
var _muzzle: PointLight2D
var _audio: NightAudio

func _build_world() -> void:
	# ARKA PLAN EN ALTTA: z_index negatif, kamerayı takip eder.
	_backdrop = NightBackdrop.new()
	_backdrop.view = get_viewport_rect().size
	add_child(_backdrop)

	# DÜNYA KARARTMASI — yalnız oyun katmanını etkiler (arka plan/HUD ayrı katmanda)
	_mod = CanvasModulate.new()
	add_child(_mod)

	terrain = Terrain.new()
	add_child(terrain)
	# ── HARİTA SEÇİMİ ──────────────────────────────────────────────────────
	# Harita bir arka plan değil taktik zemin: hangi haritada oynadığın hangi
	# oyunu oynadığını değiştirir. Seçim koşu öncesi kaydedilir; kayıt yoksa
	# açılmış haritalar arasında dönüşümlü ilerler — böylece oyuncu hepsini
	# görür ve hiçbir harita ölü içerik olarak kalmaz.
	_harita = {}
	var _hacik := Terrain.acik(maxi(1, int(SaveBus.get_value("nh_en_iyi_dalga", 1))))
	if not _hacik.is_empty():
		var _hsec := String(SaveBus.get_value("nh_harita", ""))
		for _h in _hacik:
			if String((_h as Dictionary)["id"]) == _hsec:
				_harita = _h
		if _harita.is_empty():
			# ── "SIRAYLA" ARTIK BİR SEÇİM, SESSİZ BİR VARSAYILAN DEĞİL ────────
			#
			# Döndürmenin gerekçesi yukarıda duruyor ve geçerli: her haritanın
			# görülmesi. Değişen tek şey, sıranın NE ZAMAN ilerlediği. Eskiden
			# her açılışta ilerliyordu; artık yalnız oyuncu donatım ekranında
			# SIRAYLA'yı seçtiyse (`nh_harita == "sirayla"`).
			#
			# NEDEN: sıra, oyuncunun kararı olmadan kayda yazılan tek değerdi ve
			# "ikinci açılış birinciden başka harita verir" demek, ölçüm yapan
			# her koşumun İKİNCİSİNİ birincisinden farklı bir arazide yapmak
			# anlamına geliyordu (`run_tests.py --twice` aynı sanal-kutuda ikinci
			# kez koşar). Karar oyuncuya bağlanınca hem ölçüm tekrarlanabilir
			# oluyor hem de döndürme oyuncunun AÇIKÇA istediği şey oluyor.
			var _sira := int(SaveBus.get_value("nh_harita_sira", 0))
			_harita = _hacik[_sira % _hacik.size()]
			if _hsec == "sirayla":
				SaveBus.set_value("nh_harita_sira", _sira + 1)
	if _harita.is_empty():
		terrain.build(70, _rng.randi())
	else:
		terrain.build_harita(_harita, _rng.randi())

	player = HunterPlayer.new()
	player.position = Vector2(140.0, terrain.ground_y(140.0) - 60.0)
	add_child(player)
	player.fired.connect(_on_fired)
	# ÖLÜM SİNYALİ BAĞLANIR — bağlanmazsa oyuncu ölür ama oyun devam eder,
	# yani kayıp durumu yine yok hükmünde olur.
	player.oldu.connect(_oyuncu_oldu)
	player.dry_fired.connect(func(): if _audio: _audio.play("bos_tetik", player.muzzle()))
	player.reload_started.connect(func(): if _audio: _audio.play("sarjor", player.global_position))

	_cam = Camera2D.new()
	_cam.position_smoothing_enabled = true
	_cam.position_smoothing_speed = 6.0
	_cam.zoom = Vector2(1.0, 1.0)
	# ── KAMERA SINIRI — HARİTANIN DIŞINI GÖSTERMESİN (2026-08-29) ─────────
	#
	# ÖLÇÜLDÜ (görsel referans `night-hunt__main.png`): dalga başında ekranın
	# SOL YARISI boştu. Zemin dünya x=0'dan başlıyor, oyuncu x≈165'te
	# doğuyor, kamera onu ortalayınca x=-475'ten itibaren HİÇBİR ŞEY olmayan
	# bölgeyi çiziyordu — ekranda düz bir bej alan ve x=475'te sert bir dikey
	# dikiş. Oyunun ilk gördüğü kare buydu.
	#
	# Godot'ta sınır varsayılanı ±10.000.000, yani "sınır yok". Kurulumda
	# yazılmadığı için hiç fark edilmemiş; oynanışı bozmadığı ve test
	# etmediği için de hiçbir şey düşmemiş. Yalnız BAKINCA görülüyor.
	_cam.limit_left = 0
	_cam.limit_right = int(terrain.width_px())
	# ── DİKEY SINIR — EKRANIN YARISI DOLU ZEMİNDİ (2026-08-30) ───────────
	#
	# Yatay sınır konmuştu ama dikey açık kalmıştı. ÖLÇÜLDÜ (emülatör,
	# 2220×1080): zemin çizgisinin ALTI ekranın **%46,1**'ini kaplıyordu —
	# üç ayrı sütunda da aynı. Kamera oyuncuyu ortaladığı için ayaklarının
	# altındaki ~330 px yalnız tuğla dolgusuydu; içinde OYNANACAK HİÇBİR ŞEY
	# yok. Üstelik uçan düşmanlar (Hayalet Uçan, Vampir Tırmanan) gökyüzünde
	# olduğu için asıl daraltılan alan oyunun ihtiyacı olan alandı.
	#
	# `ground_y()` en alçak zemini y=0 verir (yukarısı negatif). limit_bottom
	# dünya y'si olarak yazılır: 180 → en alçak zeminin 180 px altı. 720 px
	# görüntü alanında bu ≈ %25 dolgu; oyuncu ekranın %71'ine iner ve üstte
	# gökyüzü açılır.
	_cam.limit_bottom = ZEMIN_ALTI_PAY
	_cam.limit_smoothed = true
	player.add_child(_cam)
	_cam.make_current()

	# variller — arazi boyunca serpiştirilir
	for i in 9:
		var x: float = 380.0 + float(i) * 260.0 + _rng.randf_range(-60.0, 60.0)
		var b := ExplosiveBarrel.new()
		b.position = Vector2(x, terrain.ground_y(x) - 40.0)
		b.exploded.connect(_on_explosion)
		add_child(b)
		barrels.append(b)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	# HUD KADRAJ DERECELENDİRMESİNİN ÜSTÜNDE: vinyet arayüzün üstüne düşerse
	# okunurluk artmaz, azalır. Post etki katmanı 1'de duruyor.
	layer.layer = 8
	add_child(layer)
	_hud = NightHud.new()
	layer.add_child(_hud)
	# ── YÜKSELİŞ SEÇİMİ BAĞLANIR ──────────────────────────────────────────
	# `call_group("hud", "yukselis_ac", ...)` grup ÜYELİĞİ olmadan sessizce
	# düşüyordu; yetenek sistemi bu yüzden oyuncuya hiç ulaşmıyordu.
	_hud.add_to_group("hud")
	_hud.yukselis_secildi.connect(_yukselis_secildi)
	# Yetenek kuşanınca oyuncuya SÖYLE. `yetenek_kusanildi` atılıyordu ama
	# hiçbir yere bağlı değildi: seçim sonrası tek geri bildirim ekranın
	# kapanmasıydı, hangi yeteneğin geldiği yazmıyordu.
	if yetenek != null:
		yetenek.yetenek_kusanildi.connect(func(anahtar: String) -> void:
			var k: Dictionary = yetenek.kayit(anahtar)
			if _hud and not k.is_empty():
				_hud.hint(tr("KUŞANILDI: %s") % tr(String(k.get("ad", "")))))

	_hud.yukselis_birakildi.connect(_yukselis_birakildi)
	# ── MÜZİK AYARI ────────────────────────────────────────────────────────
	# Künye panelindeki anahtar `music_on`u YAZAR; çalan parçayı ise ses
	# sistemi bilir. HUD'un `_audio`ya erişimi yok (ve olmamalı), bağ burada.
	# Bağlanmazsa düğme "MÜZİK: KAPALI" yazar ve parça çalmaya devam eder —
	# ayarın yalan söylediği klasik yol.
	_hud.muzik_ayari_degisti.connect(func() -> void:
		if _audio:
			_audio.muzik_yenile())
	_hud.setup(get_viewport_rect().size)
	# CAN GÖSTERGESİ: `hasar_aldi` hiçbir yere bağlı değildi ve HUD'da can
	# öğesi yoktu — oyuncu canını göremiyor, aniden ölüyordu.
	player.hasar_aldi.connect(func(kalan): _hud.set_can(kalan))
	_hud.set_can(player.health, player.CAN_MAX)
	player.ammo_changed.connect(func(a, m, r): _hud.set_ammo(a, m, r))
	player.weapon_changed.connect(func(w): _hud.set_weapon(w))
	_hud.set_weapon(player.weapon)
	_hud.set_ammo(player.in_mag, int(player.weapon["mag"]), false)

## GECE/GÜNDÜZ — tema mekaniğe bağlanır, dekor kalmaz.
## Gece kurtadamlar hızlanır ve daha çok gelir; gündüz vampirler zayıflar.
## Dalga ilerledikçe gece çöker: oyun kendiliğinden zorlaşır ve ATMOSFER değişir.
## ── GECE ARTIK DÖNGÜ, EĞRİ DEĞİL (2026-08-20) ─────────────────────────────
##
## Eskiden `clampf((wave-1)/9.0, 0, 1)` idi: TEK YÖNLÜ. 10. dalgadan sonra gece
## 1,0'da sabitleniyor ve gündüz bir daha ASLA gelmiyordu. Vampir ailesi
## (gündüz ağırlıklı) 10. dalgadan sonra hiç görünmüyordu — 24 düşmanın yarısı
## ölü içerik demekti.
##
## Döngü: 12 dalgada bir tam gün. Böylece her aile düzenli olarak dönüyor ve
## "gece kurt, gündüz vampir" kuralı oyuncuya defalarca öğretilebiliyor.
## İlk dalgalar bilerek gündüz başlıyor (öğrenme kolay tarafta).
const GUN_DONGUSU := 12

func _night_factor() -> float:
	var faz := float((wave - 1) % GUN_DONGUSU) / float(GUN_DONGUSU)
	# 0 → gündüz, 0.5 → tam gece, 1 → yine gündüz. Yumuşak geçiş için sinüs.
	return 0.5 - 0.5 * cos(faz * TAU)

## ── İÇERİK VERİDEN (2026-08-20) ────────────────────────────────────────────
## Düşman ve dalga tipleri artık JSON'dan geliyor. `_spawn_wave` eskiden her
## şeyi elle kodluyordu ve tek ayrım `kurt: bool` idi — iki tür.
var _dusmanlar_veri: Array = []
var _dalgalar_veri: Array = []
var _dalga_tipi: Dictionary = {}

func _nh_icerik_yukle() -> void:
	for ad in [["dusmanlar", "dusmanlar"], ["dalga_tipleri", "dalgalar"]]:
		var f := FileAccess.open("res://data/content/%s.json" % ad[0], FileAccess.READ)
		if f == null:
			continue
		var v = JSON.parse_string(f.get_as_text())
		f.close()
		if v is Dictionary:
			if ad[0] == "dusmanlar":
				_dusmanlar_veri = (v as Dictionary).get("dusmanlar", [])
			else:
				_dalgalar_veri = (v as Dictionary).get("dalgalar", [])


## Bu dalgaya uygun tipi seçer. SAF: sahne kurmadan çağrılabilir, yani
## `wave_test` 40 dalgayı düşman yaratmadan benzetebilir.
func dalga_tipi_sec(w: int, gece: float) -> Dictionary:
	if _dalgalar_veri.is_empty():
		return {}
	var uygun: Array = []
	for d in _dalgalar_veri:
		var dd: Dictionary = d
		if gece >= float(dd.get("gece_alt", 0.0)) - 0.001 \
				and gece <= float(dd.get("gece_ust", 1.0)) + 0.001:
			uygun.append(dd)
	if uygun.is_empty():
		uygun = _dalgalar_veri
	# ── SEÇİM GÜN DÖNGÜSÜNDEN SÜRÜLÜR ─────────────────────────────────────
	#
	# İlk formül `(w * 7 + 3) % boyut` idi ve test ölçtü: **400 dalgada
	# 24 tipin yalnız 18'i seçiliyordu — 6 tanesi ULAŞILAMAZDI.**
	#
	# Kök neden formül değil, PERİYOT ÇAKIŞMASI: gece döngüsü 12 dalgada bir
	# tekrarlıyor, yani belirli bir gece seviyesi w=1,13,25… değerlerinde
	# ziyaret ediliyor. Adım (12) ile süzülmüş liste boyu ortak çarpan
	# paylaşınca `w % boyut` o listenin ancak birkaç indeksine düşüyor.
	#
	# Çözüm: indeksi DÖNGÜ SAYISI sürsün. Aynı gece seviyesine her dönüşte
	# döngü sayısı bir artar, dolayısıyla liste tam tur atar.
	# Ölçüldü: 400 dalgada **24/24**.
	#
	# Deterministik kalıyor — `NH_SEED` altında görsel regresyon temelleri
	# kararlı olmalı, rastgelelik onu bozardı.
	var tur: int = w / GUN_DONGUSU
	return uygun[(tur + w) % uygun.size()]


func _spawn_wave() -> void:
	_night = _night_factor()
	if _dusmanlar_veri.is_empty():
		_nh_icerik_yukle()
	_dalga_tipi = dalga_tipi_sec(wave, _night)
	var count: int = WAVE_BASE + wave
	# Yetenek teklifleri "bu dalgada ne zorladı" ölçümüne bakıyor; ölçüm her
	# dalga başında sıfırlanmazsa teklif bir önceki dalganın sıkıntısını
	# çözmeye çalışır ve oyuncuya geç kalmış bir cevap verir.
	if yetenek != null:
		yetenek.dalga_sifirla(count, 0.0, _night)
	var kurt_sayisi: int = int(round(float(count) * _night))
	for i in count:
		# DOĞUŞ MESAFESİ HARİTADAN: dar bir kanyonda düşman yakından, açık
		# düzlükte uzaktan gelir. Aynı dalga, farklı harita, farklı sınav.
		var _sa: float = float(_harita.get("dogus_mesafe", SPAWN_AHEAD))
		# DOĞUŞ ARAZİ İÇİNDE KALIR: oyuncu haritanın sağ ucuna dayanırsa
		# doğuş noktası arazinin dışına düşüyor, düşman boşlukta doğup
		# uçuruma iniyordu — dalga hiç savaşılmadan "temizlenmiş" sayılırdı.
		var x: float = minf(player.global_position.x + _sa + float(i) * 90.0,
			terrain.width_px() - 60.0)
		var e := ActiveRagdoll.new()
		# GECE = KURTADAM (hızlı, dayanıklı) · GÜNDÜZ = VAMPİR (yavaş, kırılgan)
		# KURTADAM SAYISI ZARLA DEĞİL ORANLA BELİRLENİR.
		#
		# Her düşman için ayrı zar atınca dalga başına kurtadam oranı sapıyordu:
		# 4. dalga %57, 5. dalga %50 gibi. Sayı arttığı için toplam can genelde
		# yine yükseliyor ama HER ZAMAN değil — `wave_test` bazı koşularda
		# "zorluk geriye düştü" diyordu ve haklıydı. Bu bir test kararsızlığı
		# değil, GERÇEK bir tasarım kusuru: oyuncu ilerlediğini hissetmeli.
		#
		# Oran artık dalgadan doğrudan türetiliyor; ilk `kurt_sayisi` düşman
		# kurtadam olur. Yan fayda: gece mekaniği oyuncuya OKUNUR hâle gelir —
		# "gece ilerledikçe kurt artıyor" artık istatistik değil kural.
		# ── TÜR VERİDEN SEÇİLİR ────────────────────────────────────────────
		# Eskiden tek ayrım `kurt: bool` idi — iki tür. Artık dalga tipinin
		# karışımından ve gece ağırlığından seçiliyor.
		var kayit: Dictionary = _dusman_sec(i)
		var kurt: bool = i < kurt_sayisi
		e.position = Vector2(x, terrain.ground_y(x) - 60.0)
		add_child(e)
		# SIRA ÖNEMLİ: `kind` ve `walk_dir` çizim düğümlerini `build()` KURDUĞU
		# için ondan ÖNCE atanmalı. İlk sürümde sonra atanıyordu ve tür siluete
		# hiç yansımıyordu — düşmanlar tek tip mor lekeydi.
		e.kind = 1 if kurt else 0
		e.walk_dir = -1.0
		# Aynı türden düşmanlar birbirinin kopyası olmasın diye ton oynatılır.
		var jit: float = _rng.randf_range(-0.09, 0.09)
		var base: Color = Color("#7A5A3A") if kurt else Color("#8A6BA8")
		# TON RASTGELE DEĞİL VERİDEN: `jit` rastgele kayması tam olarak
		# `varyant.gd`'nin reddettiği kümelenmeydi (doğum günü paradoksu).
		# Kayıttaki tonlar 24 parçaya EŞİT dağıtılmış durumda.
		var renk: Color = Color(String(kayit.get("ton_hex", ""))) if kayit.has("ton_hex") \
			else Color.from_hsv(fposmod(base.h + jit, 1.0), base.s, base.v)
		e.build(renk, float(kayit.get("can", 120.0 if kurt else 80.0)))
		e.walk_speed = float(kayit.get("hiz", 86.0 if kurt else 58.0)) \
			* (0.9 + _night * 0.35) * float(_dalga_tipi.get("sayi_carpan", 1.0)) * 0.9
		# GÖZ İZİ: karanlıkta düşmanın gözü daha parlak yanar — görmek,
		# "karanlık" durumunun cevabı. Taban değer düşmanı gece bile
		# görünür kılar, çarpan parlaklığı ölçekler.
		var _gi_taban := 0.0
		var _gi_carpan := 1.0
		if yetenek != null:
			_gi_taban = yetenek.etkin("goz_izi", "taban", 0.0)
			_gi_carpan = yetenek.etkin("goz_izi", "carpan", 1.0)
		e.eye_glow = maxf(_night * 2.4 * _gi_carpan, _gi_taban)
		e.died.connect(_on_enemy_died.bind(e))
		e.limb_broken.connect(func(_l): if _audio: _audio.play("uzuv_kopma", e.torso_position()))
		# ACI SESİ: isabet ettin ama öldürmedin — oyuncunun en çok ihtiyaç
		# duyduğu bilgi bu. Perde uzuv çarpanına bağlı: kafa vuruşu tiz,
		# bacak vuruşu pes. Böylece NEREYE vurduğun DUYULUR.
		e.aci_verdi.connect(func(konum: Vector2, carpan: float) -> void:
			if _audio:
				_audio.play("isabet_et", konum, 0.0,
					clampf(0.85 + carpan * 0.22, 0.85, 1.5)))
		enemies.append(e)
	if _hud:
		_hud.set_wave(wave, count, _night)
	if _audio:
		_audio.play("dalga_basi")
		_audio.set_night(_night)
		# GECE ULUMASI: dalga başında, gece katsayısı yüksekse. Oyuncu zorluğun
		# geldiğini gökyüzünden GÖRÜR, ulumadan DUYAR.
		if _night > 0.4:
			_audio.play("uluma", player.global_position + Vector2(520.0, -120.0),
						-6.0 + _night * 6.0)
		elif _night < 0.4:
			_audio.play("tislama", player.global_position + Vector2(460.0, -60.0))

func _process(_d: float) -> void:
	if player == null:
		return
	# arka plan kamerayı takip eder ve gece değerini alır
	if _backdrop:
		# CanvasLayer ekran uzayında — taşımaya gerek yok, yalnız paralaks ve gece.
		_backdrop.cam_x = player.global_position.x
		_backdrop.night = _night
		_backdrop.refresh()
	if terrain:
		terrain.set_night(_night)
	if _mod:
		# GECE GÖRÜŞÜ: ortam karartması yumuşar. Geceyi kaldırmaz —
		# kaldırsaydı oyunun kimliğini silerdi — okunur hâle getirir.
		var _ay := 0.0
		if yetenek != null:
			_ay = yetenek.etkin("gece_gorusu", "aydinlik", 0.0)
		_mod.color = NightLighting.ambient(maxf(_night - _ay, 0.0))
	# FENER: oyuncunun baktığı yönde, ondan biraz önde. Gece güçlenir.
	if _lantern:
		_lantern.global_position = player.global_position + player.aim * 78.0 + Vector2(0.0, -8.0)
		# FENER GÜCÜ: enerji ve yarıçap çarpanı.
		var _fe := 1.0
		var _fy := 1.0
		if yetenek != null:
			_fe = yetenek.etkin("fener_gucu", "enerji_carpan", 1.0)
			_fy = yetenek.etkin("fener_gucu", "yaricap_carpan", 1.0)
		# HARİTANIN GÖRÜŞÜ: kanyon ve çukur karanlıktır, düzlük açıktır.
		# Aynı gece, farklı harita, farklı görüş — haritanın taktik vaadinin
		# yarısı buradan geliyor.
		var _hg := float(_harita.get("gorus", 1.0))
		_lantern.energy = (0.55 + _night * 2.10) * _fe * _hg
		_lantern.texture_scale = 3.1 * _fy * _hg
	if _muzzle:
		_muzzle.energy = maxf(0.0, _muzzle.energy - 9.0 * _d)
	# ── QA'DA NİŞAN FAREYE BAKAMAZ — REFERANS KARE FARE KONUMUNU SAKLIYORDU ──
	#
	# BULUNAN DETERMİNİZM AÇIĞI: nişan `get_global_mouse_position()`'dan
	# geliyordu, yani İŞLETİM SİSTEMİ İMLECİNİN o andaki yerinden. Yakalama
	# sırasında imleç neredeyse avcının kolu oraya dönüyordu.
	#
	# Sonucu sinsiydi: aynı oturumda imleç kıpırdamadığı için kareler bire bir
	# aynı çıkıyor (ölçüldü: ardışık iki yakalama arası fark 0.0000), ama
	# BAŞKA BİR OTURUMDA imleç başka yerde olduğu için referans tutmuyordu.
	# Yani görsel regresyon, kodda hiçbir değişiklik olmadan 0.0135'lik sahte
	# "regresyon" bildiriyordu ve referans kare, kaydedildiği andaki fare
	# konumunu da saklıyordu.
	#
	# NOT — ÖNCEKİ TEŞHİSİM YANLIŞTI: aynı 0.0135'i ragdoll'un duvar saatine
	# bağlamıştım. O da gerçek bir hataydı ve düzeltildi (düşmanlar ragdoll),
	# AMA OYUNCU RAGDOLL DEĞİL (bkz. entities/player.gd:5) — bu farkın sebebi
	# o değil, fareymiş. Referansı yeniden kaydedince geçmesini "doğrulama"
	# sanmıştım; oysa yalnız o oturumun fare konumunu sabitlemiştim.
	#
	# ÇÖZÜM: QA tohumu verilmişse (yani deterministik ölçüm modundaysak) nişan
	# oyuncunun önünde SABİT bir noktaya kilitlenir. Ateş etmez, sahneyi
	# değiştirmez, yalnız kolu belirli bir yöne sabitler. Normal oyunda
	# `NH_SEED` yoktur ve tek satırı bile çalışmaz.
	# Dokunmatik çubuğun değeri her kare oyuncuya aktarılır. Oyuncu sınıfı
	# katmanı TANIMAZ; yalnız bir sayı okur. Böylece dokunmatik katman
	# olmadan da (masaüstü, test, QA botu) oyuncu aynen çalışır.
	if _touch != null:
		player.touch_axis = _touch.yatay
	if _qa_nisan:
		player.aim_at(_qa_aim)
	elif _qa_sabit_nisan:
		player.aim_at(player.global_position + Vector2(260.0, -40.0))
	elif _touch != null and _touch.nisan_var:
		player.aim_at(_touch.nisan_dunya)
	elif _touch != null and _touch.dokunma_kullanildi:
		# Parmak kalktıktan sonra nişan SON YERİNDE kalır. Fareye dönmek
		# yanlış olurdu: dokunmatik cihazda fare imleci ekranın ortasında
		# takılı durur ve nişan oraya sıçrar.
		pass
	else:
		player.aim_at(get_global_mouse_position())
	# QA modunda tetik de çekilir. NEDEN GEREKLİ: `tools/qa/play.gd` motorun
	# yerleşik `ui_*` eylemlerini BİLEREK dışlıyor (genel bot her oyunda menü
	# tuşlarına basmasın diye), yani ateş eylemi `ui_accept`e hiç basılmıyor.
	# Bot yalnız fare tıklamasıyla ~0.8 sn'de bir tek atış yapabiliyordu ve
	# nişan düzeldikten sonra bile dalga 2'de takıldı (ölçüldü).
	# `try_fire()` atış hızını, şarjörü ve şarjör değişimini kendi denetler —
	# burada hile yok, yalnız tetiğe basan bir parmak var.
	if _qa_nisan or Input.is_action_pressed("ui_accept"):
		player.try_fire()
	elif _touch != null:
		# ── İKİ ŞEMA (rakip taramasından) ────────────────────────────────
		# VARSAYILAN: nişan bir düşmanın üstündeyken tetik OYUNDA, oyuncuda
		#   değil. Mobilde aynı anda iki hassas iş yaptırmak sıradan oyuncuyu
		#   eler; Dead Trigger 2'nin varsayılan şeması tam olarak budur.
		# GELİŞMİŞ: ateş düğmesi görünür, otomatik ateş kapalı.
		if _touch.otomatik_ates:
			if _touch.nisan_var and _hedef_nisanda():
				player.try_fire()
		elif _touch.ates_basili():
			player.try_fire()
	# ── TEMAS HASARI (2026-08-20) ──────────────────────────────────────────
	# Düşman oyuncunun içinden geçip gidiyordu: `health` hiç azalmıyor,
	# katmanlar hiç karşılaşmıyordu. Kaybedilemeyen bir nişancıda dalga
	# baskısı da yetenek değeri de yoktur.
	#
	# Mesafe kullanılıyor, katman DEĞİL: katmanları oynatmak mermi taramasını
	# ve zemin maskesini de etkiler — geri alınabilir bir çözüm değil.
	_kenar_duvari()
	_dusman_takip()
	_ucurum_denetimi()
	_temas_hasari()
	_yetenek_tik(_d)
	# dalga temizlendi mi?
	_dalga_t += _d
	var ofke: float = 1.0
	if _dalga_t > DALGA_SABRI:
		ofke = minf(1.0 + (_dalga_t - DALGA_SABRI) / OFKE_ADIM * OFKE_ARTIS, OFKE_TAVAN)
	var live := 0
	for e in enemies:
		if is_instance_valid(e) and (e as ActiveRagdoll).alive:
			live += 1
			(e as ActiveRagdoll).ofke = ofke
	_qa_nisan_guncelle()
	if live == 0 and not enemies.is_empty():
		enemies.clear()
		# ── YÜKSELİŞ ANI ───────────────────────────────────────────────────
		# Dalga temizlendi: oyuncunun koşu içinde verdiği ASIL karar burada.
		# Teklif, o dalgada ÖLÇÜLEN sıkıntıya göre ağırlıklanıyor (bkz.
		# `Yetenek.durum_olc()`), yani "kalabalık ezdi" ile "mermi bitti"
		# farklı üçlüler getiriyor.
		if yetenek != null:
			var teklif: Array = yetenek.yukselis()
			if not teklif.is_empty():
				# Arayüze ANAHTAR değil KAYIT gider: ad, açıklama, renk ve simge
				# orada; HUD veri dosyasını tanımak zorunda kalmaz.
				var kayitlar: Array = []
				for a in teklif:
					kayitlar.append(yetenek.kayit(String(a)))
				get_tree().call_group("hud", "yukselis_ac", kayitlar)
		wave += 1
		_dalga_t = 0.0     # sabır her dalgada sıfırlanır
		_spawn_wave()

## Oyuncu bir yükseliş seçti. Yuva boşsa kuşanılır; DOLUYSA `sec()` false döner
## ve `bekleyen` dolar — o zaman hangisinin bırakılacağı sorulur.
func _yukselis_secildi(anahtar: String) -> void:
	if yetenek == null:
		return
	if yetenek.sec(anahtar):
		return
	var tasinan_kayitlar: Array = []
	for a in yetenek.tasinan:
		tasinan_kayitlar.append(yetenek.kayit(String(a)))
	if tasinan_kayitlar.is_empty():
		return
	if _hud:
		_hud.yukselis_ac([], tasinan_kayitlar)


## Dolu yuvada değiş tokuş: seçilen bırakılır, bekleyen kuşanılır.
func _yukselis_birakildi(birakilan: String) -> void:
	if yetenek != null:
		yetenek.birak(birakilan)


## ── YETENEKLERİN KARE BAŞI İŞİ ─────────────────────────────────────────────
## Yetenek sisteminin mantığı `systems/yetenek.gd` içinde; burası yalnız onu
## OYUNA bağlar. Ayrım bilinçli: sistem sahne kurmadan sınanabilir kalsın diye
## (saf fonksiyonlar + sayaçlar), sahneye dokunan her şey burada dursun.
func _yetenek_tik(delta: float) -> void:
	if yetenek == null:
		return
	yetenek.gece_yaz(_night)
	# KANAMA: işaretli düşmanlar zamanla erir. Sözlük id -> hasar döner.
	var kan: Dictionary = yetenek.kanama_tik(delta)
	if not kan.is_empty():
		for e in enemies:
			if not is_instance_valid(e):
				continue
			var rag := e as ActiveRagdoll
			if not rag.alive:
				yetenek.kanama_unut(rag.get_instance_id())
				continue
			var pay = kan.get(rag.get_instance_id(), null)
			if pay != null:
				rag.hit(1, float(pay), Vector2.ZERO)
	# SAVURMA: kuşatıldığında şok dalgası. Eşik ve bekleme yetenek verisinde.
	var yakin := 0
	for e in enemies:
		if is_instance_valid(e) and (e as ActiveRagdoll).alive:
			if (e as ActiveRagdoll).torso_position().distance_to(
					player.global_position) < yetenek.guc("savurma", "esik_mesafe", 150.0):
				yakin += 1
	if yakin > 0:
		yetenek.yakin_bildir()
	if yetenek.savurma_hazir(yakin):
		var r := yetenek.guc("savurma", "yaricap", 190.0)
		_on_explosion(player.global_position, r, yetenek.guc("savurma", "hasar", 30.0))
		yetenek.savurma_kullanildi()


## NİŞAN BİR DÜŞMANIN ÜSTÜNDE Mİ — otomatik ateşin tetiği.
##
## Fizik ışını yerine AÇISAL test kullanılıyor. İki sebep:
##   1) Ucuz: kare başına birkaç nokta çarpımı, ışın taraması değil.
##   2) Affedici: mobilde parmak titrer. Işın "tam üstünde" ister; açısal
##      koni "yeterince yakın" der. Otomatik şemanın amacı zaten oyuncuyu
##      piksel avcılığından kurtarmaktır.
##
## Koni yarı açısı 7° — geniş tutmak oyunu kendisi oynar hâle getirir, dar
## tutmak otomatik şemanın anlamını yok eder.
const OTO_KONI_COS := 0.9925   # cos(7°)
## ── YAKIN MENZİLDE AÇI DEĞİL YANAL UZAKLIK ─────────────────────────────────
##
## Tek başına açısal koni, tolerans MESAFEYLE BÜYÜDÜĞÜ için yakın düşmanı
## dışarıda bırakıyordu. Ölçüldü (2026-08-31, başsız): düşmanın gövdesi
## oyuncunun merkezinden HER ZAMAN 24 px yukarıda. Yatay nişan alan bir
## oyuncu için o 24 px'in açısı mesafeyle şöyle değişiyor:
##
##     uzaklık 663 px → 2.1°   ✓ koninin içinde
##     uzaklık 210 px → 6.6°   ✓ sınırda
##     uzaklık 159 px → 8.7°   ✗ DIŞARIDA
##     uzaklık  66 px → 21.3°  ✗ çok dışarıda
##
## Yani otomatik ateş, düşman YAKLAŞTIKÇA — yani tam gerektiği anda — çalışmayı
## bırakıyordu. Emülatörde ölçüldü: yatay nişanla üç tur boyunca SIFIR isabet,
## şarjör dolu, oyuncu öldü.
##
## Kural artık İKİSİNİN DE geçerli olduğu bir "ya/ya da": ya açısal koninin
## içinde (uzak menzilde nişan hassasiyeti korunur), ya da nişan ışınına dik
## uzaklık gövde yarıçapından küçük (yakında "artı düşmanın üstünde" demek
## budur). Uzakta koni daha geniştir (663 px'te 7° ≈ 81 px), yani hassasiyet
## azalmaz; yakında yanal tolerans devreye girer.
const OTO_YANAL := 52.0        # px — düşman gövdesinin kabaca yarıçapı

func _hedef_nisanda() -> bool:
	if player == null:
		return false
	var menzil: float = float(player.weapon.get("range", 400.0))
	for e in enemies:
		if not is_instance_valid(e) or not (e as ActiveRagdoll).alive:
			continue
		var d: Vector2 = (e as ActiveRagdoll).torso_position() - player.global_position
		var uz := d.length()
		if uz > menzil or uz < 1.0:
			continue
		var yon := d / uz
		var cosa: float = yon.dot(player.aim)
		if cosa >= OTO_KONI_COS:
			return true
		# ARKAYA ATEŞ ETMEZ: nişan ışını düşmanın ters yönündeyse yanal
		# uzaklık küçük olsa bile hedef değildir.
		if cosa <= 0.0:
			continue
		# |d × â| = |d|·sin θ = nişan ışınına DİK uzaklık (â birim vektör).
		if absf(d.cross(player.aim)) <= OTO_YANAL:
			return true
	return false


func _unhandled_input(e: InputEvent) -> void:
	# OYUNCU YOKKEN GİRDİ GELEBİLİR: donatım ekranı açıkken koşu henüz
	# kurulmamıştır. Kaplama fareyi yutar ama KLAVYE olayları buraya düşer ve
	# `player.try_fire()` çalışma anında "Nil üzerinde çağrı" hatası verirdi —
	# `_process` aynı korumayı zaten taşıyor, bu yol atlanmıştı.
	if player == null:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var mb := e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			player.try_fire()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			player.cycle_weapon(1)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			player.cycle_weapon(-1)
	elif e is InputEventKey and (e as InputEventKey).pressed:
		var k := (e as InputEventKey).keycode
		if k == KEY_R:
			player.start_reload()
		elif k >= KEY_1 and k <= KEY_3:
			player.cycle_weapon(int(k) - int(KEY_1) - player.weapon_i)

## ATIŞ ÇÖZÜMÜ — ışın taraması, uzuv tespiti, delme.
##
## Uzva göre hasar burada belirlenir: ışın hangi RigidBody2D'ye çarptıysa
## `ragdoll.limb_of()` onu uzva çevirir. Bu, "nereye vurduğun önemli" vaadinin
## teknik karşılığıdır.
func _on_fired(from: Vector2, dir: Vector2, w: Dictionary) -> void:
	# NAMLU ALEVİ: anlık ışık patlaması. `_process` içinde hızla söner.
	if _muzzle:
		_muzzle.global_position = from
		_muzzle.energy = 2.4
	if _audio:
		_audio.play(String(w.get("ses", "atis_tabanca")), from)
	var space := get_world_2d().direct_space_state
	var pellets: int = int(w["pellets"])
	# ── YETENEK ÇARPANLARI ATIŞIN BAŞINDA TEK YERDE ────────────────────────
	# `etkin()` yetenek taşınmıyorken "kapalı" değeri döndürür, yani bu blok
	# yetenek sistemi olmadan da silahın özgün sayılarını verir. Çarpanları
	# tek yerde toplamak, 24 yeteneği 24 ayrı `if` zincirine dağıtmaktan
	# hem okunur hem de kataloğa sadık: hangi alanın kim tarafından
	# değiştirildiği tek bakışta görünüyor.
	var y_menzil := 1.0
	var y_sacilma := 1.0
	var y_delme := 0
	if yetenek != null:
		y_menzil = yetenek.etkin("uzun_namlu", "menzil_carpan", 1.0)
		y_sacilma = yetenek.etkin("uzun_namlu", "sacilma_carpan", 1.0)
		y_delme = int(yetenek.etkin("delici_cekirdek", "delme", 0.0))
	for p in pellets:
		var spread: float = float(w["spread"]) * y_sacilma
		var d: Vector2 = dir.rotated(_rng.randf_range(-spread, spread))
		var origin := from
		var pierce: int = int(w["pierce"]) + y_delme
		var hits := 0
		while hits <= pierce:
			var q := PhysicsRayQueryParameters2D.create(
				origin, origin + d * float(w["range"]) * y_menzil, 1 | 4 | 8)
			var hit := space.intersect_ray(q)
			if not hit:
				break
			var col = hit["collider"]
			var at: Vector2 = hit["position"]
			# YÜZEYE GÖRE İSABET SESİ: oyuncu neye vurduğunu bakmadan, DUYARAK
			# anlar. Gece oyununda bu bir konfor değil, bilgi kanalıdır.
			if col is RigidBody2D and col.get_parent() is ActiveRagdoll:
				_impact(at, "isabet_et")
			elif col is ExplosiveBarrel:
				_impact(at, "isabet_varil")
			else:
				_impact(at, "isabet_tas")
			if col is RigidBody2D and col.get_parent() is ActiveRagdoll:
				var rag := col.get_parent() as ActiveRagdoll
				var limb := rag.limb_of(col)
				# ── YETENEK: HASAR VE UZUV ÇARPANLARI ────────────────────
				# `etkin()` yetenek taşınmıyorsa "kapalı" değeri döndürür,
				# yani bu satırlar yetenek sistemi olmadan da aynı sonucu
				# verir. Etkiyi çağrı noktasına koymak, 24 ayrı `if` zinciri
				# yazmaktan hem kısa hem de kataloğa sadık.
				var hasar := float(w["damage"])
				var itki := float(w["impulse"])
				if yetenek != null:
					# AY BEREKETİ: gece ilerledikçe güçlenir. `_night` 0-1.
					hasar *= 1.0 + (yetenek.etkin("ay_bereketi", "gece_carpan", 1.0)
						- 1.0) * _night
					# BACAK KIRAN: bacak uzuvları (3 ve üstü) daha çok yer —
					# düşmanı YAVAŞLATIR, öldürmez. Ölçütü `dusman_ilerleme`.
					if limb >= 3:
						hasar *= yetenek.etkin("bacak_kiran", "uzuv_carpan", 1.0)
					# SON MERMİ: şarjörün son fişeği ödüllendirilir. Boşaltıp
					# doldurmak yerine SON mermiyi saklamayı öğretir.
					if player.in_mag <= 1:
						hasar *= yetenek.etkin("son_mermi", "carpan", 1.0)
					# AĞIR DARBE: geri savurur — mesafe kazandırır.
					itki *= yetenek.etkin("agir_darbe", "itki_carpan", 1.0)
					# İNFAZ: canı eşiğin altındaki düşmanı bitirir. Uzun
					# kuyruğu kesmek, "dayanıklı" durumunun cevabı.
					var oran := yetenek.etkin("infaz", "oran", 0.0)
					if oran > 0.0 and rag.health <= rag.max_health * oran:
						hasar = maxf(hasar, rag.health)
					yetenek.hasar_bildir(hasar)
					if yetenek.var_mi("kanama"):
						yetenek.kanama_isle(rag.get_instance_id())
					# PATLAYICI SİLAH: silahın kendi patlama yarıçapı (yetenek
					# değil, silah özelliği). `patlayici` ailesinin imza ekseni.
					var wp := float(w.get("patlama", 0.0))
					if wp > 0.0:
						_on_explosion(at, wp, float(w["damage"]) * 0.6)
					# PATLAYICI MERMİ: isabet noktasında küçük patlama.
					var py := yetenek.etkin("patlayici_mermi", "yaricap", 0.0)
					if py > 0.0:
						_on_explosion(at, py,
							yetenek.guc("patlayici_mermi", "hasar", 12.0))
					# AĞIR DARBE geri itmesi (piksel): itki dışında konum da
					# oynar, yoksa ağır düşmanlarda etki görülmez.
					var geri := yetenek.etkin("agir_darbe", "geri_px", 0.0)
					if geri > 0.0:
						rag.geri_it(d * geri)
				rag.hit(limb, hasar, d * itki)
				score += 10
				# ── İSABETİN HİSSİ ──────────────────────────────────────
				# Ölçüldü: isabet tek kanalda kalıyordu (yalnız ışık). Bir
				# nişancı oyununda "değdi" hissini veren an budur.
				#
				# HIT-STOP kafa/gövde ayrımı yapar: kafa vuruşu daha uzun
				# durur, çünkü uzuv sistemi kafayı zaten ödüllendiriyor
				# (bkz. ragdoll.gd) ve his o kararı DUYURMALI.
				var kafa := limb == 0
				if _zaman:
					_zaman.hit_stop(80.0 if kafa else 45.0, 0.06 if kafa else 0.12)
				_shake(5.0 if kafa else 2.5)
				_haptik("orta" if kafa else "hafif")
			elif col is ExplosiveBarrel:
				(col as ExplosiveBarrel).hit(float(w["damage"]), d * float(w["impulse"]))
				break
			else:
				break               # zemin — delme burada durur
			hits += 1
			origin = at + d * 6.0
	_shake(float(w["recoil"]) * 0.02)

func _on_explosion(at: Vector2, radius: float, damage: float) -> void:
	if _audio:
		_audio.play("patlama", at)
	# Patlama sahnedeki en büyük olaydır; geri bildirim hiyerarşisinde de en
	# üstte olmalı — isabetten güçlü sarsıntı, ölümden güçlü haptik.
	if _zaman:
		_zaman.hit_stop(110.0, 0.05)
	_shake(14.0)
	_haptik("agir")
	if _muzzle:
		_muzzle.global_position = at
		_muzzle.energy = 3.2
	for e in enemies:
		if not is_instance_valid(e):
			continue
		var rag := e as ActiveRagdoll
		for i in rag.bodies.size():
			var b := rag.bodies[i] as RigidBody2D
			var away: Vector2 = b.global_position - at
			var dist: float = away.length()
			if dist > radius:
				continue
			# YAKINLIKLA ÖLÇEKLİ: patlamanın merkezindeki düşman parçalanır,
			# kenardaki savrulur. Sabit hasar patlamayı anlamsızlaştırırdı.
			var k: float = 1.0 - dist / radius
			rag.hit(i, damage * k, away.normalized() * 620.0 * k)
	# ZİNCİRLEME: varil varili patlatır — ANINDA, ertelemeden.
	#
	# İlk sürüm `call_deferred("explode")` kullanıyordu ve zincir her sıçramada
	# bir kare bekliyordu. Üç varillik bir dizide ikinci sıçrama bazen hiç
	# gerçekleşmiyordu (ölçüldü: dört koşunun birinde 3 yerine 2 patlama).
	# Erteleme gereksizdi: `explode()` zaten `_boom` bayrağıyla korunuyor,
	# yani doğrudan çağrı sonsuz özyinelemeye giremez. Üstelik zincirin ANINDA
	# yürümesi oynanış açısından da doğru — patlama zinciri gecikmeli değil,
	# tek bir gürültü olarak hissedilmeli.
	for b2 in barrels:
		if is_instance_valid(b2) and b2.global_position.distance_to(at) < radius:
			(b2 as ExplosiveBarrel).explode()
	_shake(9.0)
	if _hud:
		_hud.flash()

## Yakındaki canlı düşmanlar oyuncuya hasar verir.
##
## Hasar ORANLI değil SABİT: her temas 12 can. Oyuncunun kaç düşmana değdiği
## ekranda okunamaz, o yüzden hasar da tek düşman gibi hissedilmeli — yoksa
## kalabalıkta oyuncu neden öldüğünü anlayamaz. Dokunulmazlık penceresi
## (0,8 sn) zaten üst üste vuruşu engelliyor.
const TEMAS_MESAFE := 34.0
const TEMAS_HASAR := 12.0

## Bu dalgada `i`. düşmanın kaydı. Dalga tipinin karışımı önceliklidir;
## yoksa gece ağırlığına göre seçilir.
##
## Veri yoksa BOŞ döner ve eski davranış (kurt/vampir) sürer — içerik eksikse
## oyun durmamalı.
func _dusman_sec(i: int) -> Dictionary:
	if _dusmanlar_veri.is_empty():
		return {}
	var karisim: Array = _dalga_tipi.get("karisim", [])
	if not karisim.is_empty():
		var hedef := String(karisim[i % karisim.size()])
		for d in _dusmanlar_veri:
			if String((d as Dictionary).get("id", "")) == hedef:
				return d
	# Gece ağırlığına göre: geceyse kurt ailesi, gündüzse vampir baskın.
	var en_iyi: Dictionary = {}
	var en_puan := -1.0
	for d2 in _dusmanlar_veri:
		var dd: Dictionary = d2
		var p: float = float(dd.get("gece_agirlik", 0.5)) * _night \
			+ float(dd.get("gunduz_agirlik", 0.5)) * (1.0 - _night)
		p += float((i * 13 + int(dd.get("ton_indeks", 0))) % 7) * 0.02
		if p > en_puan:
			en_puan = p
			en_iyi = dd
	return en_iyi


## ═══════════════════════════════════════════════════════════════════════════
## DÜŞMAN OYUNCUYU İZLER — yoksa dalga hiç bitmez
## ═══════════════════════════════════════════════════════════════════════════
##
## `walk_dir` doğuşta -1 (sola) atanıp bir daha hiç değişmiyordu. Oyuncu bir
## engel değil: düşman içinden geçip sonsuza kadar sola yürüyordu. Dalganın
## bittiği `live == 0` ile anlaşıldığı ve kaçan düşman `alive` kaldığı için
## **dalga bir daha asla bitmiyordu** — oyun ne kazanılıyor ne kaybediliyordu.
##
## 2026-08-31, cihazda 1. dalga: dört vampir göründü, oyuncunun yanından geçti,
## ekrandan kayboldu; "0 erlegt", "WELLE 1" ve tam can öylece kaldı.
##
## HİSTEREZİS: oyuncunun tam üstünde yön her karede değişirse düşman titrer ve
## `art.facing` çırpınır. 40 px'lik ölü bant bunu keser — o mesafede zaten
## temas hasarı (34 px) devrededir, yani "kararsız" bölge oynanışta yok.
const TAKIP_OLU_BANT := 40.0

func _dusman_takip() -> void:
	if player == null:
		return
	var px: float = player.global_position.x
	for e in enemies:
		if not is_instance_valid(e):
			continue
		var rag := e as ActiveRagdoll
		if not rag.alive:
			continue
		var dx: float = px - rag.torso_position().x
		if absf(dx) < TAKIP_OLU_BANT:
			continue
		rag.walk_dir = signf(dx)


## ═══════════════════════════════════════════════════════════════════════════
## KENAR DUVARI — haritanın kenarı DİPSİZ BOŞLUKTU
## ═══════════════════════════════════════════════════════════════════════════
##
## Ölçüldü (2026-08-31, başsız): oyuncu 140'ta doğuyor ve sola yürürse
## **x = −238'e kadar gidip düşüyor** — arazi 0'da bitiyor ama orada duvar yok.
## Yani oyuncunun doğduğu yerin 140 px solunda görünmez, dipsiz bir uçurum
## vardı; iki saniye sola yürümek koşuyu bitiriyordu ve oyuncu NEDEN öldüğünü
## göremiyordu (kamera `limit_left = 0`'da durduğu için düşüş ekran dışında).
##
## Haritanın ORTASINDAKİ uçurumlar bilerek ölümcül (bkz. `_ucurum_denetimi`) —
## onlar tasarım. Haritanın KENARI ise tasarım değil, eksik sınır. Duvar,
## oyuncunun beklediği davranıştır: yürürsün, durursun.
const KENAR_PAY := 40.0

func _kenar_duvari() -> void:
	if player == null or terrain == null:
		return
	var en: float = terrain.width_px()
	var x: float = clampf(player.global_position.x, KENAR_PAY, en - KENAR_PAY)
	if not is_equal_approx(x, player.global_position.x):
		player.global_position.x = x
		# Duvara toslayınca hız da kesilmeli, yoksa oyuncu duvara "yaslanıp"
		# kaydırma girdisini biriktirir ve bırakınca sıçrar.
		player.velocity.x = 0.0


## ═══════════════════════════════════════════════════════════════════════════
## UÇURUM — dünyanın altında ölüm düzlemi YOKTU
## ═══════════════════════════════════════════════════════════════════════════
##
## Haritaların bir kısmında (kanyon, çukur) zemin kesintili: aralarında dipsiz
## boşluklar var. `ragdoll.gd` zemin bulamayınca "düşmeye başla" diyor ve
## sonsuza kadar düşüyor; `player.gd` de `is_on_floor()` false olduğu sürece
## yerçekimiyle iniyor. Hiçbiri bir tabana çarpmıyor çünkü taban yok.
##
## İKİ AYRI KİLİT ÜRETİYORDU:
##   · Düşen DÜŞMAN `alive` kalır → `live` asla 0 olmaz → dalga hiç bitmez
##     (40 numaralı kusurun ikinci, haritaya bağlı biçimi).
##   · Düşen OYUNCU ne ölür ne yere değer → oyun sessizce donar.
##
## `ground_y()` en alçak zemini y = 0 verir (yukarısı negatif), kameranın alt
## sınırı 180'dir. 600 hem her ikisinin de çok altında hem de en derin meşru
## zeminden uzakta: buraya düşen bir şey oyunun içinde değildir.
##
## Düşen düşman PUAN VERMEZ — öldürülmedi, kayboldu. Ama dalgadan DÜŞÜLÜR,
## yoksa oyuncu ulaşamayacağı bir düşmanı beklerdi.
const UCURUM_DIP := 600.0

func _ucurum_denetimi() -> void:
	for e in enemies:
		if not is_instance_valid(e):
			continue
		var rag := e as ActiveRagdoll
		if rag.torso_position().y > UCURUM_DIP:
			rag.queue_free()
	if player != null and not bool(player.get("down")) \
			and player.global_position.y > UCURUM_DIP:
		player.ucuruma_dustu()


func _temas_hasari() -> void:
	if player == null or bool(player.get("down")):
		return
	for e in enemies:
		if not is_instance_valid(e) or not (e as ActiveRagdoll).alive:
			continue
		if (e as ActiveRagdoll).torso_position().distance_to(player.global_position) < TEMAS_MESAFE:
			player.hasar_al(TEMAS_HASAR)
			return                    # tek temas yeter; gerisi dokunulmazlıkta


## Oyuncu düştü: koşu biter, ses çalar, HUD bildirir.
func _oyuncu_oldu() -> void:
	if _audio:
		_audio.play("oyun_sonu", player.global_position if player else Vector2.ZERO)
		# MÜZİK ÇEKİLİR. `oyun_sonu` çalgısı zaten çalıyor ve ölüm anında
		# sessizlik müzikten güçlüdür: parça devam etse sonuç ekranı "koşu
		# sürüyor" gibi duyulurdu. Boş bağlam = sus (bkz. audio.gd MUZIK).
		_audio.muzik("")
	# ── EN İYİ DALGA KAYDEDİLİR ────────────────────────────────────────────
	# `nh_en_iyi_dalga` iki yerde OKUNUYORDU (silah kilidi ve harita kilidi)
	# ama HİÇBİR YERDE YAZILMIYORDU — yani ikisi de sonsuza kadar 1'de kalıyor,
	# oyuncu ne silah ne harita açabiliyordu. Kaydın doğal yeri koşunun bittiği
	# an: burası.
	var _eski: int = int(SaveBus.get_value("nh_en_iyi_dalga", 1))
	var _en_iyi: int = maxi(_eski, wave)
	if _en_iyi > _eski:
		SaveBus.set_value("nh_en_iyi_dalga", _en_iyi)
	# `has_method()` koruması KALDIRILDI: yöntem kaybolursa sessizce değil
	# gürültüyle bildirilsin (bkz. hud.gd::oyun_sonu künyesi).
	if _hud:
		_hud.oyun_sonu(wave, score, _en_iyi)
	# ── GÜNLÜK SERİ + HAFTALIK MEYDAN OKUMA ────────────────────────────────
	# Koşu BİTİNCE işlenir, açılışta değil: menüyü açıp kapatan oyuncuya
	# hak etmediği seri verilmemeli (bkz. seri.gd künyesi).
	# night-hunt'ta yerelleştirme CSV'si ve `hint` yok; bildirim düz Türkçe
	# ve `has_method` korumalı — yöntem yoksa sessizce atlanır, çökmez.
	if seri != null:
		var sr: Dictionary = seri.isle(Time.get_date_string_from_system())
		if sr["degisti"]:
			SaveBus.set_value("seri", seri.sozluk())
			if _hud and _hud.has_method("hint"):
				if sr["dondurma_kullanildi"]:
					_hud.call("hint", "SERİ KORUNDU: %d ★" % int(sr["seri"]))
				elif sr["dondurma_kazanildi"]:
					_hud.call("hint", "DONDURMA KAZANDIN ★")
				elif int(sr["odul"]) > 0:
					_hud.call("hint", "%d GÜNLÜK SERİ! 🎉" % int(sr["odul"]))
	if etkinlik != null:
		etkinlik.ekle("kosu", 1)
		var er: Dictionary = etkinlik.ekle("skor", score)
		var odul: int = etkinlik.odul_al()
		SaveBus.set_value("etkinlik", etkinlik.sozluk())
		if _hud and _hud.has_method("hint"):
			if odul > 0:
				_hud.call("hint", "HAFTALIK ÖDÜL: +%d" % odul)
			elif er["yeni_tamam"]:
				_hud.call("hint", "HAFTANIN GÖREVİ TAMAM! ★")
	set_process(false)


func _on_enemy_died(e: ActiveRagdoll) -> void:
	if _audio:
		_audio.play("olum", e.torso_position())
	# ── YETENEK: ÖLÜM ÖDÜLLERİ ─────────────────────────────────────────────
	# `olum_bildir()` hangi ödülün hak edildiğini SİSTEM tarafında hesaplar
	# (her kaçıncı ölümde, ne kadar) ve bir liste döndürür. Karar sistemde,
	# uygulama burada — böylece "her 3 ölümde 1 şarjör" gibi kurallar
	# main.gd'ye sızmıyor.
	if yetenek != null:
		yetenek.kanama_unut(e.get_instance_id())
		# ZİNCİR FİTİLİ: ölen düşman patlar ve komşularını tetikler.
		# Kalabalığın kendi yoğunluğunu ona karşı çevirir — "kuşatma"
		# durumunun cevabı. Yarıçap ve hasar KATALOGDAN, buradan değil.
		var zy := yetenek.etkin("zincir_fitili", "yaricap_carpan", 0.0)
		if zy > 0.0:
			_on_explosion(e.torso_position(), 120.0 * zy,
				30.0 * yetenek.etkin("zincir_fitili", "hasar_carpan", 1.0))
		for odul in yetenek.olum_bildir():
			var od: Dictionary = odul
			match String(od.get("tur", "")):
				"mermi":
					player.mermi_ekle(int(od.get("miktar", 0)))
				"can":
					# METODUN ADI `iyilesme`. İlk yazımda `iyiles` çağrılmıştı:
					# GDScript ördek tipli olduğu için DERLEME TEMİZ GEÇTİ ve
					# hata ancak bir düşman öldüğünde patlardı. Bu depoda aynı
					# sınıf hata (`String()` ile `id` yerine `uid`) iki testi
					# çalışma anında düşürmüştü — derleme, çağrının varlığını
					# kanıtlamaz.
					player.iyilesme(float(od.get("miktar", 0.0)))
	# ── ÖLÜMÜN HİSSİ ────────────────────────────────────────────────────────
	# Ölçüldü: ölüm tek kanalda kalıyordu (yalnız ses). Oysa bu oyunun İMZA
	# ANI bu: ragdoll bu depodaki tek gerçek fizik sistemi ve ölüm onun
	# sahneye çıktığı an. Kısa bir yavaş çekim o anı GÖSTERİR — araştırmanın
	# "beklenti ihlali ancak GÖRÜLDÜĞÜ sürece etkilidir" bulgusu.
	#
	# 260 ms gerçek zaman: fark edilecek kadar uzun, akışı kesmeyecek kadar
	# kısa. Ölçek 0.42 — durdurmuyor, ağırlaştırıyor.
	if _zaman:
		_zaman.yavas(260.0, 0.42)
	_shake(7.0)
	_haptik("sert")
	if _muzzle:
		# Ölüm anını kısa bir ışık vurgusuyla çerçevele.
		_muzzle.global_position = e.torso_position()
		_muzzle.energy = 1.6
	kills += 1
	score += 100
	if _hud:
		_hud.set_score(score, kills)

func _impact(at: Vector2, ses := "isabet_tas") -> void:
	if _audio:
		_audio.play(ses, at)
	# En sık tekrarlanan olay: en KÜÇÜK tepki. Hiyerarşi budur — burayı
	# gürültülü yapmak, isabetin ve ölümün anlamını yer.
	_shake(0.9)
	var s := ImpactSpark.new()
	s.position = at
	add_child(s)

## HAPTİK — PAYLAŞILAN GEÇİDE BAĞLI.
##
## `Input.vibrate_handheld(sure)` çağrısı **iOS'ta süreyi YOK SAYAR** (araştırma
## bulgusu): özenle ayarlanmış 12-45 ms'lik değerler iPhone'da tek tip uzun bir
## uğultuya döner. Bu yüzden titreşim SIKLIĞI kısılır: yalnız gerçekten önemli
## anlarda (isabet, ölüm, patlama) çalar, her atışta değil.
##
## ⚠ DEĞİŞTİ (2026-10-31) — bu işlev ham ms alıp `Input.vibrate_handheld`i KENDİ
## çağırıyordu. Üç kusur iç içeydi:
##
##   1. MOBİL DENETİMİ YOKTU. Masaüstünde `vibrate_handheld` sessizce hiçbir
##      şey yapmaz ama sayaç yine artıyordu — ölçüm "titreşti" diyordu,
##      titremiyordu. Bu deponun en pahalı kusur sınıfı (bkz. KALAN_ISLER
##      "sessiz yol kusurları").
##   2. ŞİDDET ÖLÇEĞİ YERELDİ. 12/22/30/45 bu dosyada elle yazılıydı;
##      `hareket.gd`deki dört kademe (10/20/35/45) ise ÖLÇÜLMÜŞ bir karar ve
##      `haptik_agir`ın 45 olmasının üç bağımsız kaynağından BİRİ tam bu
##      dosyanın 45'iydi. Yerel sayılar ölçekten ayrışırsa aynı olay iki
##      oyunda farklı hissedilir ve bunu hiçbir test görmez.
##   3. AYAR DENETİMİ KOPYAYDI. `SaveBus.get_value("haptic_on", ...)` burada
##      bir kez daha yazılıydı; geçit zaten `Hareket.haptik_acik()` ile aynı
##      şeyi yapıyor ve kayıt otobüsünün ADININ oyundan oyuna değiştiğini de
##      (SaveBus / Save) orada çözüyor.
##
## Artık `Input.vibrate_handheld`in TEK çağrı yeri `Hareket.dokun()` (bkz.
## addons/umuty_engine/scripts/hareket.gd "HAPTİK GEÇİDİ").
##
## ESKİ ms → KADEME — `Hareket.haptik_kademe()` ile BİREBİR aynı sonuç, ama
## kademe BURADA yazılı, çünkü o işlevin künyesi "yeni kod kademeyi doğrudan
## yazmalı" diyor (biçim dizgisiyle kurulan yol ölçüme görünmez):
##   isabet gövde 12 → hafif (10)  ·  isabet kafa 22 → orta (20)
##   düşman ölümü 30 → sert  (35)  ·  patlama      45 → agir (45)
##
## ⚠ SAYAÇ KÜNYESİ DÜZELTİLDİ. Eskiden "`his.py` kanalı görebilsin ve test
## 'hiç titreşmedi' diyebilsin" yazıyordu; ÖLÇÜLDÜ, İKİSİ DE YANLIŞTI —
## `grep -rn haptik_sayaci` depoda yalnız bu dosyayı buluyor. Sayaç artık
## `dokun()`un DÖNÜŞÜNÜ sayar, yani "izin verildi VE gerçekten titreşti".
## Neden hâlâ bir testi yok: geçit `OS.has_feature("mobile")` ile başlıyor,
## yani masaüstünde koşan her test için dönüş zorunlu olarak `false`. Mobil
## olmayan bir testte bu sayacı olumlu beklemek sahte kırmızı, olumsuz
## beklemek sahte yeşil üretirdi. Alan hata ayıklama içindir; künye artık
## bunu söylüyor ve olmayan bir okuyucuyu varmış gibi anlatmıyor.
var haptik_sayaci := 0

func _haptik(kademe: String) -> void:
	if Hareket.dokun(kademe):
		haptik_sayaci += 1


func _shake(amount: float) -> void:
	if _cam == null:
		return
	var tw := _cam.create_tween()
	for i in 4:
		tw.tween_property(_cam, "offset",
			Vector2(_rng.randf_range(-amount, amount), _rng.randf_range(-amount, amount)),
			Hareket.sure("sarsinti")).set_trans(Hareket.gecis("sarsinti")).set_ease(Hareket.yumusama("sarsinti"))
	tw.tween_property(_cam, "offset", Vector2.ZERO, Hareket.sure("sarsinti_son")) \
		.set_trans(Hareket.gecis("sarsinti_son")).set_ease(Hareket.yumusama("sarsinti_son"))

## QA nişanını en yakın canlı düşmana kilitle (yalnız `NH_QA_AIM` ayarlıysa).
##
## Gövde merkezine değil hafif YUKARISINA nişan alınır: uzuv sisteminde kafa
## ödüllendirilir (bkz. ragdoll.gd) ve ayrıca yerdeki bacaklara sıkmak dalgayı
## temizlemez. Amaç botu iyi nişancı yapmak değil, dalgaların İLERLEMESİNİ
## sağlayıp gece sahnesinin ölçüme girmesini mümkün kılmak.
func _qa_nisan_guncelle() -> void:
	if not _qa_nisan or player == null:
		return
	var en_yakin: ActiveRagdoll = null
	var en_kisa := INF
	for e in enemies:
		if not is_instance_valid(e) or not (e as ActiveRagdoll).alive:
			continue
		var n := e as ActiveRagdoll
		var d: float = n.torso_position().distance_squared_to(player.global_position)
		if d < en_kisa:
			en_kisa = d
			en_yakin = n
	if en_yakin:
		_qa_aim = en_yakin.torso_position() + Vector2(0.0, -26.0)
	else:
		# düşman yoksa ileriye bak — nişan son ölünün üstünde donmasın
		_qa_aim = player.global_position + Vector2(400.0, -20.0)


## QA — FİGÜR–ZEMİN SONDASI BAĞLANTISI.
##
## Sonda "oyuncunun bakması gereken şey" ile "arkasındaki yüzey" arasındaki
## kontrastı ölçer. Hangi düğümün kahraman olduğunu oyundan başkası bilemez:
## night-hunt'ta kahraman HEDEFLER ve AVCININ KENDİSİDİR. Arazi, gökyüzü,
## fıçılar, ışık havuzları ve HUD dışarıda kalır — onlar zemindir, zaten
## kıyaslamanın öbür tarafıdır.
##
## AVCI DA KAHRAMANDIR: bu oyunun tasarım sözü "karanlıkta göz parıltısıyla
## düşman bulmak". Karanlık, oyuncunun KENDİ siluetini de yiyebilir ve bu tam
## olarak ölçülmesi gereken risktir; kahraman listesinden çıkarmak, kapının
## en çok bakması gereken figürü kör noktada bırakırdı.
##
## ÖLÜLER DIŞARIDA: yerde yatan ragdoll artık karar bilgisi taşımaz, dekordur.
## Onu saymak "ölçülen figür sayısı"nı şişirir ve ortancayı yere yatmış,
## gölgede kalmış gövdelerle aşağı çeker.
func qa_figure_nodes() -> Array:
	var out: Array = []
	if player != null and is_instance_valid(player):
		out.append(player)
	for e in enemies:
		if is_instance_valid(e) and (e as ActiveRagdoll).alive:
			out.append(e)
	return out
