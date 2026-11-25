extends SceneTree
## Umuty QA — DETERMİNİSTİK EKRAN YAKALAMA.
##
## NEDEN MOVIE-MAKER DEĞİL: `--write-movie` ile alınan kareler koşudan koşuya değişiyor.
## ÖLÇÜLDÜ (Meteorfall/Ccg, 3 bağımsız yakalama, tüm karelerin medyanı):
##     gürültü ≈ 0.039  ·  gerçek regresyon sinyali ≈ 0.045  →  S/G yalnızca 1.2
## Yani nabız/parçacık gürültüsü, yakalamak istediğimiz hatayla aynı büyüklükte.
## Küçültme de kurtarmıyor (0.125 ölçekte bile S/G 1.8).
##
## ÇÖZÜM — üç ayaklı determinizm:
##   1) KARE SAYISIYLA bekleme (duvar saati değil): aynı sayıda _process → aynı animasyon fazı
##   2) `Engine.time_scale = 0`: yakalama anında tüm tween/animasyon DONAR
##   3) Parçacık yayıcıları durdurulur ve rastgele tohumlar sabitlenir
##
## Kullanım:
##   QA_SCENE=Klondike QA_OUT=/tmp/x.png godot --path <proje> -s res://tools_qa_shoot.gd
## (dosya proje köküne kopyalanarak çalıştırılır; capture.py bunu otomatik yapar)

var _f := 0
var _node: Node
var _settle := 90        # ~3 sn @30fps — giriş animasyonlarının oturması için
var _yol := ""           # sahne yolu (dil verildiyse ilk karede kurulur)

func _initialize() -> void:
	seed(12345)                       # global RNG sabit
	var scene := OS.get_environment("QA_SCENE")
	var path := "res://scenes/%s.tscn" % scene if scene != "" else ""
	if path == "" or not ResourceLoader.exists(path):
		path = ProjectSettings.get_setting("application/run/main_scene", "")
	if not ResourceLoader.exists(path):
		push_error("QA: sahne bulunamadı")
		quit(1)
		return
	# ── SIRA KRİTİK: DİL ve ÇÖZÜNÜRLÜK SAHNEDEN ÖNCE ───────────────────────
	#
	# Görünüm etiketlerini `_ready()` içinde `tr()` ile kuruyor. Dili sahne
	# eklendikten SONRA değiştirmek hiçbir şeyi çevirmez — ölçüldü: QA_LANG=de
	# verilip sahne önce kurulunca kare TÜRKÇE çıktı (KRUPİYE · SEN · BAHİS).
	# Aynı sebep çözünürlük için de geçerli: yerleşim `size`a bakarak kuruluyor.
	#
	# İkisi de BOŞSA hiçbir şey değişmez — `visual.py` referansları aynı kalır.
	_yol = path
	_res_uygula()
	# ── DİL VERİLDİYSE SAHNE BİR KARE GECİKİR ──────────────────────────────
	#
	# `Loc` autoload'ı düğüm olarak vardır ama `_ready()`i HENÜZ ÇALIŞMAMIŞTIR;
	# çalıştığında `set_locale(kayıtlı)` ile benim ayarımın ÜSTÜNE YAZAR.
	# Ölçüldü: `QA_LANG=de` verildi, sahne `_initialize()`te kuruldu ve kare
	# TÜRKÇE çıktı (KRUPİYE · SEN · BAHİS · ÇEK · DUR).
	#
	# Bu yüzden dil istendiğinde sahne İLK KAREDE, autoload `_ready`inden ve
	# dil ayarından SONRA kurulur. QA_LANG boşsa eski yol birebir korunur —
	# `visual.py`nin 64 referansı etkilenmez.
	if OS.get_environment("QA_LANG") == "":
		_node = load(path).instantiate()
		root.add_child(_node)
	# NOT: determinizasyon BURADA YAPILAMAZ. `_initialize()` içinde eklenen düğümün `_ready()`'si
	# henüz çalışmamıştır; RNG'yi burada set etsek `_ready()` gelip üstüne RASTGELE RNG yazar
	# (ölçüldü: el her koşuda farklı çıkıyordu). Bu yüzden ilk _process karesinde yapılır.
	var s := OS.get_environment("QA_SETTLE")
	if s != "":
		_settle = int(s)


## SABİT DAĞITIM — görsel regresyonun ön şartı.
## KÖK NEDEN (ölçümle bulundu): `Deck.make_rng(0)` aslında `rng.randomize()` çağırıyor,
## yani "tohum 0" = RASTGELE. Bu yüzden her koşuda farklı el dağıtılıyor ve iki yakalama
## arasındaki fark (0.05) gerçek regresyon sinyaliyle (0.045) aynı büyüklükte çıkıyordu —
## fark ısı haritası da farkın tam EL KARTLARI bandında (y 800-960) yoğunlaştığını gösterdi.
## Burada oyunun RNG'si sabit tohumla değiştirilip yeniden dağıtım tetiklenir.
## ÜÇ AYAK — hepsi gerekli, biri eksik olunca kare deterministik OLMUYOR:
##   (a) `_rng` varsa sabit tohumla değiştir
##   (b) karıştırılmış "shoe/ayakkabı" dizilerini boşalt ki yeni RNG ile YENİDEN karışsınlar
##       (VideoPoker `_ready`'de zaten rastgele karışmış `_shoe`'dan çekiyordu; RNG'yi
##        değiştirmek tek başına yetmiyordu)
##   (c) sıfırlama metodunu SABİT TOHUMLA çağır — `_rng` OLMAYAN oyunlar için de.
##       SolitaireView ailesinin `_rng`'si yok; tohumu `new_game(seed, animate)` alıyor ve
##       `_ready` bunu Save'den okuyor (varsayılan 0 = RASTGELE). Eskiden `_rng` yoksa erken
##       dönüyorduk ve TÜM solitaire oyunları rastgele dağıtımla yakalanıyordu.
## `_rng` alanını SAHNE KÖKÜNDE ve İÇ NESNELERDE sabit tohumla değiştirir.
## Neden iç nesneler: Aurora'nın tahta mantığı ayrı bir nesnede (`_board`) ve KENDİ `_rng`'si
## var; yalnız kökü tohumlamak yetmiyordu (taşlar her koşuda farklı hücrede beliriyor,
## fark 0.1444 çıkıyordu). Global `seed()` de yetmez — Board kendi RNG örneğini kullanıyor.
func _seed_rngs(o: Object, depth := 0) -> void:
	if o == null or depth > 2:
		return
	for pd in o.get_property_list():
		if not (int(pd["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var nm := String(pd["name"])
		var val = o.get(nm)
		if val is RandomNumberGenerator:
			var r := RandomNumberGenerator.new()
			r.seed = 987654321
			o.set(nm, r)
		elif val is Object and not (val is Node) and val.has_method("get_property_list"):
			_seed_rngs(val, depth + 1)          # iç mantık nesneleri (Board2048 gibi)

func _determinize(v: Node) -> void:
	# Global RNG'yi TEKRAR tohumla: bazı oyunlar `_ready()` içinde `randomize()` çağırıp
	# `_initialize`'daki tohumumuzu eziyor (Aurora 2048 böyle — taşlar her koşuda farklı
	# hücrelerde beliriyor ve fark 0.1455 çıkıyordu).
	seed(12345)
	_seed_rngs(v)
	for shoe_name in ["_shoe", "_draw", "_stock"]:
		var arr = v.get(shoe_name)
		if arr is Array:
			(arr as Array).clear()
	# sıfırlama metodunu imzasına göre çağır (oyunlar farklı imzalar kullanıyor)
	# Sıfırlama metodu adları oyundan oyuna değişiyor. Sıra ÖNEMLİ: en "tam" sıfırlama
	# önce denenir; `deal`/`play_round` en sonda çünkü yan etkileri var (bahis düşme vb.)
	# ve yalnız başka sıfırlama yoksa kullanılmalı.
	# (VideoPoker'da hiç new_game YOK — `_ready()` sonunda `deal()` çağırıyor; bu yüzden
	#  eskiden RNG değiştirilse bile yeniden dağıtım OLMUYOR ve kare deterministik çıkmıyordu.)
	for m in ["new_game", "_on_new_game", "new_round", "_start_fight", "new_hand", "restart", "deal", "play_round"]:
		if not v.has_method(m):
			continue
		var argc := -1
		for d in v.get_method_list():
			if String(d["name"]) == m:
				argc = (d["args"] as Array).size()
				break
		if argc == 0:
			v.call(m)
		elif argc >= 2:
			v.call(m, 4242, false)      # (seed, animate=false)
		elif argc == 1:
			v.call(m, 4242)
		return

## Çözünürlük turlar arasında değişir: dar/geniş/tablet oranları aynı ekranın
## bambaşka kusurlarını gösterir. Boşsa hiçbir şey yapmaz.
func _res_uygula() -> void:
	var res := OS.get_environment("QA_RES")
	if res == "":
		return
	var wh := res.split("x")
	if wh.size() != 2:
		return
	var boy := Vector2i(int(wh[0]), int(wh[1]))
	if boy.x > 0 and boy.y > 0:
		DisplayServer.window_set_size(boy)
		root.size = boy


func _process(_dt: float) -> bool:
	_f += 1
	if _f == 1 and _node == null:
		# Dil istendi: autoload `_ready`i artık çalıştı, dili kur ve sahneyi şimdi aç.
		var dil := OS.get_environment("QA_LANG")
		# ── KAYDA DA YAZILIR ───────────────────────────────────────────────
		# Dört bibo oyunu `Loc` autoload'ı KULLANMIYOR; kabuk kendi `_ready`inde
		# `SaveBus.get_value("locale")` okuyor, boşsa **işletim sisteminin
		# dilini** alıyor. Yakalama kum havuzunda kayıt boş ve bu Mac Türkçe
		# olduğu için QA_LANG ne olursa olsun kareler TÜRKÇE çıkıyordu —
		# oysa cihazda (İngilizce sistem) doğru çalışıyor. Yani bu bir OYUN
		# kusuru değil, ÖLÇÜM kusuruydu: tur "dört oyun çevrilmemiş" derdi.
		# ── AMA BU TEK BAŞINA YETMİYOR (2026-09-25'te ölçüldü) ────────────
		# Buradaki `set_value` çağrısı SİLİNİYOR: oyun kendi `_ready`inde
		# `SaveBus.configure("bibo_dash", {...})` çağırıyor, `configure` da
		# `_game_id != game_id` gördüğü için `load_state()` ile `_state`i
		# baştan kuruyor. `QA_LANG=es` ile alınan kare hâlâ Türkçe çıkıyordu.
		# Asıl çözüm `capture.py::_kayit_tohumla`da: kayıt DOSYASI önceden
		# yazılıyor, `configure` onu okuyor ve değer yaşıyor. Buradaki çağrı
		# zararsız ve `Loc` kullanmayan başka bir yol çıkarsa işe yarar diye
		# duruyor — ama tek dayanak DEĞİL.
		var sb := root.get_node_or_null("/root/SaveBus")
		if sb != null and sb.has_method("set_value"):
			sb.call("set_value", "locale", dil)
		var loc := root.get_node_or_null("/root/Loc")
		if loc != null and loc.has_method("set_locale"):
			loc.call("set_locale", dil)
		else:
			TranslationServer.set_locale(dil)
		_res_uygula()
		_node = load(_yol).instantiate()
		root.add_child(_node)
		return false
	if _f == 1:
		_determinize(_node)      # _ready() çalıştıktan SONRA
		# ── QA_PLAY: MENÜYÜ GEÇ, OYUNU YAKALA ────────────────────────────
		#
		# NEDEN EKLENDİ: referans kareler MENÜYÜ yakalıyordu. Beş 3B oyunun
		# beşinde de `docs/qa/baselines/*.png` ana menü karesiydi; oyun ekranı
		# görsel regresyon kapsamının TAMAMEN DIŞINDAYDI. Menünün arkasından
		# sızan 3B sahne kısmi fark üretiyordu ama korunan şey oynanış değildi.
		#
		# VARSAYILAN AÇIK. Bir zamanlar `QA_PLAY` değişkenine bağlıydı ama bu
		# TUZAK üretiyordu: referans değişkenle kaydedilip sonraki koşu onsuz
		# yapılırsa her sahne "regresyon" der. Menüyü atlamak her durumda daha
		# doğru ölçüm olduğu için koşulsuz hâle getirildi.
		# GÜVENLİ: `_menuyu_gec` `qa_play()` yöntemi olan düğüm arar. card-royale
		# sahnelerinde GameShell yok, bu yüzden orada sessizce hiçbir şey yapmaz —
		# 48 kart sahnesinin referansları etkilenmez.
		# Kapatmak gerekirse: QA_NO_PLAY=1
		if OS.get_environment("QA_NO_PLAY") == "":
			_menuyu_gec(root)
		return false
	# ── MODALLARI KAPAT — MENÜDEN BİRKAÇ KARE SONRA ──────────────────────
	#
	# Menü geçildikten sonra bazı oyunlar ANINDA bir panel açıyor (bibo-market
	# ilk gün hikâyesi). O panel `on_play` sırasında doğduğu için AYNI karede
	# kapatılamaz — henüz ağaçta yok. Bu yüzden ayrı bir kare gerekiyor.
	# Referans market'te menüden sonra hikâye panelini yakalıyordu: menüden
	# iyi ama yine oynanış değil.
	if _f == 8 and OS.get_environment("QA_NO_PLAY") == "":
		_modallari_kapat(root)
		return false
	# ── QA_EKRAN: KODLA KURULAN EKRANLARI YAKALA ─────────────────────────
	#
	# NEDEN EKLENDİ (2026-10-31): `docs/qa/baselines/` altında 64 referans var
	# ve 57'si tek oyunun (card-royale) masaları, 7'si yedi oyunun TEK ana
	# karesi. **Ayarlar · duraklat · sonuç · dükkân ekranlarının tabanı sekiz
	# oyunun sekizinde de YOK.** Yani o dört ekran sınıfı tamamen korumasız:
	# ayarlar paneli baştan aşağı bozulsa kapı yeşil kalır.
	#
	# Bu ekranlar `.tscn` DEĞİL — kodla kuruluyor, bu yüzden `QA_SCENE` ile
	# yüklenemezler. Çözüm, depoda zaten yerleşik olan deseni izliyor:
	# `qa_play()` ve `qa_dismiss()` gibi, YÖNTEM VARLIĞINA göre arama.
	# Her oyun `qa_ekran(ad: String) -> bool` uygularsa o ekranı açar.
	#
	# ⚠ SIRA: menü geçildikten ve modallar kapandıktan SONRA (_f == 10).
	# Daha erken çağırmak panelin üstüne menüyü açık bırakır; daha geç
	# çağırmak `_settle` (90) öncesi oturma payını yer.
	# Uygulamayan oyun/ekranda sessizce hiçbir şey olmaz ve mevcut 64
	# referans etkilenmez — QA_EKRAN boşken bu blok hiç çalışmaz.
	if _f == 10:
		var ekran := OS.get_environment("QA_EKRAN")
		if ekran != "":
			if not _ekran_ac(root, ekran):
				push_error("QA: '%s' ekranı açılamadı — qa_ekran() uygulayan düğüm yok" % ekran)
				quit(3)
				return true
		return false
	if _f < _settle:
		return false
	if _f == _settle:
		_freeze(root)                 # parçacıkları durdur
		Engine.time_scale = 0.0       # tween/animasyon dondur
		return false
	if _f < _settle + 3:              # donmanın yerleşmesi için birkaç kare
		return false
	var img := root.get_texture().get_image()
	var out := OS.get_environment("QA_OUT")
	if out == "":
		out = "res://qa_shot.png"
	img.save_png(out)
	quit(0)
	return true

## Parçacık yayıcılarını durdurur (donmuş karede rastgele dağılım kalmasın).
## ⚠ ANİMASYON FAZI DA DONDURULUR — YOKSA REFERANS KENDİLİĞİNDEN SAPAR.
##
## `Engine.time_scale = 0` zamanı durdurur ama durdurduğu AN'ı seçmez:
## `AnimationPlayer` o ana kadar KAÇ saniye ilerlediyse orada kalır ve bu,
## varlık yükleme süresine bağlıdır. Sonuç, bu depoda beş kez görülen
## sahte regresyon: fark TAMAMEN karakterin adım fazında, yol/ışık/arayüz
## birebir aynı (`visual.py` künyesinde ölçümü var: 0,0124-0,0390).
## Bir oturumda `bibo-bash__main` 0,0395 ile kırmızı yandı, hemen ardından
## üç ardışık yakalama BİREBİR aynı çıktı — yani gürültü koşu İÇİNDE değil,
## koşular ARASINDA.
##
## Çözüm: dondurmadan önce her `AnimationPlayer`ı SABİT bir zamana çek.
## 0.0 seçildi çünkü her klipte tanımlı tek zaman odur; `seek(0, true)`
## pozu hemen uygular (`update` parametresi).
##
## ⚠ BU DEĞİŞİKLİK ANİMASYONLU SAHNELERİN TABANINI KAYDIRIR. Etkilenen
## sahneler yeniden kaydedildi ve KARELERİNE BAKILDI; etkilenmeyenler
## (durağan arayüz ekranları) aynı kaldı.
func _freeze(n: Node) -> void:
	if n is CPUParticles2D:
		(n as CPUParticles2D).emitting = false
	elif n is GPUParticles2D:
		(n as GPUParticles2D).emitting = false
	elif n is AnimationPlayer:
		var ap := n as AnimationPlayer
		if ap.is_playing():
			ap.seek(0.0, true)
	for c in n.get_children():
		_freeze(c)


## Ağaçta `qa_play()` yöntemi olan ilk düğümü bul ve çağır (GameShell).
## Sınıf adına göre değil YÖNTEM VARLIĞINA göre arar: `GameShell` her oyunda
## ayrı bir kopya olduğu için tek bir sınıf kimliği yok.
func _menuyu_gec(n: Node) -> bool:
	if n.has_method("qa_play"):
		n.call("qa_play")
		return true
	for c in n.get_children():
		if _menuyu_gec(c):
			return true
	return false


## Ağaçtaki TÜM `qa_dismiss()` yöntemlerini çağır (açık modal panelleri kapatır).
## `_menuyu_gec`ten farkı: ilkinde durmaz, hepsini gezer — bir sahnede birden
## çok panel açık olabilir.
func _modallari_kapat(n: Node) -> void:
	if n.has_method("qa_dismiss"):
		n.call("qa_dismiss")
	for c in n.get_children():
		_modallari_kapat(c)


## Ağaçta `qa_ekran(ad)` yöntemi olan ilk düğümü bul ve çağır.
## `_menuyu_gec` ile aynı gerekçe: `GameShell` her oyunda ayrı bir kopya
## olduğu için tek bir sınıf kimliği yok; yöntem varlığına göre aranır.
## DÖNÜŞ: ekran gerçekten açıldıysa true. Yöntem false döndürürse (o oyun
## o ekranı tanımıyorsa) arama devam eder — bir oyunda birden çok kabuk
## olabilir (card-royale'de hub + masa görünümü).
func _ekran_ac(n: Node, ad: String) -> bool:
	if n.has_method("qa_ekran"):
		if bool(n.call("qa_ekran", ad)):
			return true
	for c in n.get_children():
		if _ekran_ac(c, ad):
			return true
	return false
