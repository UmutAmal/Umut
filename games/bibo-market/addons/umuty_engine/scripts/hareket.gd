## HAREKET ÖLÇEĞİ — oyunun TEK zamanlama ve eğri kaynağı.
##
## NEDEN VAR
## =========
## 2026-10-16 ölçümü: sekiz oyunda **187 tween çağrısı, 47 farklı süre değeri**.
## 0,22 (×17) · 0,24 (×4) · 0,26 (×9) · 0,28 (×3) — dört ayrı sabit, gözle aynı
## süre. Bir stüdyo hareket ölçeği 4-6 kademedir. Hiçbir ortak dosya yoktu.
##
## İkinci ölçüm: `set_trans` çağrılan 10 tween'de `set_ease` ÇAĞRILMIYOR.
## Godot'un varsayılanı EASE_IN_OUT'tur ve bu bir KARAR değil UNUTMADIR —
## UI basmaları yavaş başlayıp yavaş bitiyor, hepsi hafif ağır hissettiriyor.
##
## YAPI
## ====
## İki katman, palet ile aynı ayrım:
##   İLKEL:    altı süre kademesi (anlik … cok_uzun)
##   ANLAMSAL: olay sınıfı → (süre, trans, ease) üçlüsü
##
## Kod olay sınıfını kullanır, süreyi değil:
##     Hareket.uygula(tw, "ui_acilma").tween_property(panel, "scale", hedef, 0)
##     # ya da
##     var h := HAREKET.olay("yerlesme")
##     tw.set_trans(h.trans).set_ease(h.ease)
##     tw.tween_property(n, "position", p, h.sure)
##
## SÜRELER NEREDEN GELİYOR
## =======================
## Ölçülen dağılımın yoğunlaştığı altı banttan: 0,10/0,12/0,16 · 0,22/0,26 ·
## 0,40 · 0,70 · 1,20. Değerler gözlemlenen kümelerin ağırlık merkezine oturdu,
## uydurulmadı.
class_name Hareket
extends Resource

## İlkel süre kademeleri (saniye)
@export var anlik: float = 0.08        ## dokunma geri bildirimi — 5 kare @60
@export var kisa: float = 0.14         ## durum değişimi
@export var orta: float = 0.24         ## panel açılma, nesne yerleşme
@export var uzun: float = 0.40         ## geçiş, kutlama başlangıcı
@export var cok_uzun: float = 0.70     ## ödül dizisi
@export var devasa: float = 1.20       ## tam ekran sahne

## ── GEÇİŞ OLMAYAN ÜÇ ZAMAN ─────────────────────────────────────────────────
## 2026-10-30'da sekiz oyunun 139 tween çağrısı dengeli parantezle ayrıştırıldı
## (satır sonu `grep`i `.set_trans(...)` zincirlenen çağrıları KAÇIRIYORDU —
## ilk ölçüm 65 literal gördü, doğrusu 130). Altı kademeye oturan: 122/130,
## ortalama bağıl sapma %12. Oturmayan 8 çağrı rastgele dağılmıyordu, üç
## KÜMEDE toplanıyordu ve hiçbiri bir GEÇİŞ değildi:
##
##   0,03–0,05 ×6  ekran sarsıntısının TEK ADIMI (night-hunt `_shake`,
##                 card-royale `shake` ve `_drop`). Toplam sarsıntı 0,20–0,25 sn;
##                 adımı `anlik`e (0,08) yuvarlamak sarsıntıyı 0,40 sn yapar —
##                 görünür biçimde ağırlaşır. Bu bir kademe eksikliğidir.
##   1,60      ×2  bibo-dash menü başlığının NEFESİ (`set_loops`, 1,0↔0,82).
##                 Geçiş değil DÖNGÜ YARIM PERİYODU; `devasa`ya (1,20) oturması
##                 %33 sapmayla teknik olarak mümkün ama anlam yanlış olur.
##   2,60      ×1  card-royale kilit uyarısının SÖNMEDEN ÖNCEKİ BEKLEMESİ.
##                 Bu bir hareket süresi değil OKUMA süresidir.
##
## Üçü de ölçeğe zorlanmadı; ADLANDIRILDI. Bir ölçeğin dürüstlüğü, kapsamadığı
## şeyi kapsıyormuş gibi yapmamasıdır.
@export var sarsinti_adim: float = 0.04   ## tek sarsıntı adımı (ölçülen 0,03–0,05)
@export var nefes: float = 1.60           ## döngüsel soluklanmanın yarım periyodu
@export var okuma_taban: float = 1.40     ## bir bildirimi okumaya başlama payı
@export var okuma_karakter: float = 0.032 ## karakter başına ek süre (≈31 krk/sn)

## Olay sınıfı → {"sure": float, "trans": int, "ease": int}
## Boşsa `_varsayilan_olaylar()` kullanılır.
@export var olaylar: Dictionary = {}

## Haptik DÖRT kademe (ms) — iOS süreyi yoksayar, orada tekrar sayısıyla ayrışır
@export var haptik_hafif: int = 10
@export var haptik_orta: int = 20
@export var haptik_sert: int = 35

## `haptik_agir` 2026-10-31'de EKLENDİ ve uydurulmadı: ölçeğin en üst kademesi
## 35 iken depoda elle yazılmış ÜÇ değer onun ÜSTÜNDEYDİ —
##   52 ms  patron ölümü        (`bibo-bash/scripts/entities/boss_actor.gd`)
##   45 ms  darbe rampasının tepesi (`bibo-bash/.../impact_feedback.gd`)
##   45 ms  night-hunt ölüm haptiği (`night-hunt/scripts/main.gd`)
## Ortancası 45 ve araştırma reçetesinin (docs/INSAN_ARASTIRMASI.md F11)
## Android "heavy" eşlemesi de 45. Üç bağımsız kaynak aynı sayıyı söylediği
## için kademe 45 oldu — ölçeğin kendi içinden seçilmedi.
##
## ⚠ TUZAK: 10/20/35 DEĞİŞTİRİLMEDİ. O üç sayı ölçülmüş bir karardı; yeni bir
## kademe eklemek onları yeniden ayarlamak için bahane değil. Sekiz
## `hareket.tres` kopyası BİREBİR AYNI kalmalı — biri kayarsa aynı olay iki
## oyunda farklı hissedilir ve bunu hiçbir test görmez.
@export var haptik_agir: int = 45

## Ölçekteki kademe adları — `haptik_ms` ve denetim araçlarının tek doğrusu.
##
## ⚠ TUZAK: dizi `Array[String]` olarak TİPLENDİ. Tipsiz bırakılsa döngü
## değişkeni `Variant` olur ve `haptik_ms(ad)` çağrısı derleyici denetiminden
## KAÇAR — kademe adını yanlış yazan bir çağrı yeri ancak çalışma anında,
## telefonda görülürdü.
const HAPTIK_KADEMELER: Array[String] = ["hafif", "orta", "sert", "agir"]


## ═══════════════════════════════════════════════════════════════════════════
## STATİK CEPHE — çağrı yerinin gördüğü tek yüz
## ═══════════════════════════════════════════════════════════════════════════
##
## NEDEN SINIFIN KENDİSİNDE, `UiKit`TE DEĞİL
## İlk deneme erişimcileri `UiKit`e koydu; palet ve tipografi orada duruyordu,
## tutarlı görünüyordu. İki sebeple geri alındı:
##   1. aurora-2048'de `ui_kit.gd` YOK. Sekiz oyunun yedisi bir biçimde,
##      biri başka biçimde yazsaydı göçün amacı olan tekliği göç kendisi
##      bozardı.
##   2. `kaynak_baglilik.py` bağlılığı `Hareket.` deseniyle sayar. Çağrı yeri
##      `UiKit.sure(...)` yazdığı sürece ölçüm SIFIR görür — kapı, yapılan işi
##      göremez. Ölçülmeyen iş yapılmamış sayılır.
##
## Kullanım (oyun açılışında bir kez):
##     Hareket.etkin = load("res://assets/hareket.tres")
## Çağrı yerinde:
##     tw.tween_property(n, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
##       .set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
static var etkin: Resource = null
static var _yedek: Resource = null


## Bağlı kaynak; bağlanmamışsa sınıfın kendi varsayılan ölçeği. `null` DÖNMEZ:
## hareketsiz kalmaktansa ortak ölçekle hareket etmek doğrudur.
static func _kaynak() -> Resource:
	if etkin != null:
		return etkin
	if _yedek == null:
		_yedek = Hareket.new()
	return _yedek


## `ease` ADI KULLANILMADI: GDScript'in genel `ease(x, egri)` fonksiyonu var
## ve sınıf içinde aynı adlı bir metot onu gölgeler.
static func tanim(ad: String) -> Dictionary:
	return _kaynak().olay(ad)


static func sure(ad: String) -> float:
	return float(tanim(ad)["sure"])


static func gecis(ad: String) -> int:
	return int(tanim(ad)["trans"])


static func yumusama(ad: String) -> int:
	return int(tanim(ad)["ease"])


## Bir bildirimin ekranda kalma süresi — `okuma_suresi`nin statik yüzü.
static func okuma(metin: String) -> float:
	return _kaynak().okuma_suresi(metin)


## ═══════════════════════════════════════════════════════════════════════════
## HAPTİK GEÇİDİ — `Input.vibrate_handheld`in TEK çağrı yeri
## ═══════════════════════════════════════════════════════════════════════════
##
## NEDEN VAR
## =========
## 2026-10-31 ölçümü: depoda 26 canlı `Input.vibrate_handheld` çağrı yeri,
## yalnız 9'u `haptic_on` ayarına saygılı. Üç ayrı kusur sınıfı iç içeydi:
##
##   1. DENETİMSİZ (10 yol) — `ui_kit.gd:552` yalnız `OS.has_feature("mobile")`
##      bakıyordu ve o dosya YEDİ oyuna kopyalanmış durumda. Yani ayarlardan
##      "TİTREŞİM: KAPALI" seçen oyuncunun telefonu yedi oyunun HER DÜĞME
##      BASIŞINDA titriyordu — ayarın yalan söylediği en sık yol.
##      `impact_feedback.gd:41` (eşik üstü her darbe) ve
##      `solitaire_view.gd:438` (_after_move → 56 kart oyununun HER kart
##      hareketi) de denetimsizdi.
##   2. ÖLÜ ANAHTAR (3 yol) — `SaveBus.get_value("titresim", true)`.
##      `titresim` hiçbir yerde YAZILMAYAN bir anahtardı (`olu_anahtar.py`
##      beş oyunda ölü gösteriyordu), yani koşul HER ZAMAN `true` dönüyordu.
##      Nöbetçi var GİBİ duruyordu; yoktu. Gerçek anahtar `haptic_on` —
##      `game_shell.gd` ve `audio_bus.gd` YAZDIĞI anahtar bu.
##   3. YANLIŞ KANAL (1 yol) — card-royale `juice.gd:108` SES bayrağına
##      (`muted`) bakıyordu: sesi kısınca titreşim susuyor, titreşimi
##      kapatınca hiçbir şey olmuyordu.
##
## NEDEN AUTOLOAD DEĞİL, BURADA
## ===========================
## Araştırma reçetesi (docs/INSAN_ARASTIRMASI.md F11/F12) ayrı bir `HapticBus`
## autoload'u öneriyor. Bu depoda o yol DAHA PAHALI ve DAHA KIRILGAN:
##   a. Autoload sekiz ayrı `project.godot`a satır eklemek demek. O dosyalar
##      bu göçün kapsamı dışında ve birinde kayma olursa oyun HİÇ AÇILMAZ —
##      en pahalı başarısızlık biçimi.
##   b. Kayıt autoload'unun ADI oyundan oyuna DEĞİŞİYOR: altı oyunda `SaveBus`,
##      aurora-2048 ve card-royale'de `Save`. Yani yeni autoload da adı
##      yoklamak zorunda kalırdı; Node olmanın kazancı SIFIR.
##   c. ŞİDDET ÖLÇEĞİ ZATEN BURADA (`haptik_hafif` … `haptik_agir`). Geçit ile
##      ölçek ayrı dosyalara düşerse "izin var mı" ile "ne kadar sert" zamanla
##      ayrışır. Aynı dosyada ayrışamaz.
##   d. `hareket.gd` SEKİZ OYUNUN HEPSİNDE var — `ui_kit.gd` aurora-2048'de
##      YOK. Geçidi kite koymak aurora'yı kapsam DIŞINDA bırakırdı; buraya
##      koymak aurora'nın tek dosyasına bile dokunmadan onu da kapsıyor.
##   e. `kaynak_baglilik.py` bağlılığı `Hareket.` deseniyle sayıyor; geçit
##      burada olunca göç ÖLÇÜLEBİLİR oluyor. Ölçülmeyen iş yapılmamış sayılır.
##
## STATİK İŞLEVDEN AUTOLOAD'A ERİŞİM — DOĞRULANDI
## =============================================
## `Hareket` bir `Resource`; statik işlevin `self`i, ağacı, `get_node`u yok.
## Tek yol `Engine.get_main_loop()` → `SceneTree.root.get_node_or_null(ad)`.
## Üç ayrı başarısızlık biçimi var ve üçü de yakalanıyor:
##   · ana döngü `SceneTree` DEĞİL (araç/CLI/test bağlamı) → `as` null verir
##   · `root` henüz yok (açılışın ilk karesi) → null
##   · bulunan düğümde `get_value` YOK (ad çakışması) → `has_method` eler
## Hiçbiri bulunamazsa ayar AÇIK sayılır. Yön KASITLI: bir göç kendiliğinden
## bir kanalı KAPATMAMALIDIR, yoksa "hiçbir şey titremiyor" kusurunu sessizce
## üretiriz ve bu, düzelttiğimiz kusurdan daha zor görülür.
static var _kayit_dugumu: Node = null


## Ayarın bugünkü değeri. Bulunamazsa `true` — yukarıdaki yön kararı.
##
## ⚠ TUZAK — `d.get_value(...)` DEĞİL `d.call("get_value", ...)`: `d` statik
## olarak `Node` tipli ve `Node`da `get_value` diye bir yöntem YOK. Doğrudan
## çağrı GDScript'te çalışma anı hatası değil DERLEME hatasıdır — sekiz oyun
## birden açılmazdı. Kayıt otobüsü `class_name` taşımadığı (autoload olduğu)
## için tip bilgisi burada yok; depodaki yerleşik çözüm `call` ile çağırmak
## (bkz. `okey-classic/scripts/ui/menu_view.gd:66`, aynı durum, aynı biçim).
static func haptik_acik() -> bool:
	var d := _kayit_otobusu()
	if d == null:
		return true
	return bool(d.call("get_value", "haptic_on", true))


## ⚠ TUZAK: düğüm önbelleğe alınıyor AMA her seferinde `is_instance_valid` ile
## doğrulanıyor. Autoload sahne değişiminde yaşar, uygulama kapanışında ölür;
## geçerlilik kontrolü olmasa kapanış karesinde serbest bırakılmış düğüme
## erişilirdi — çökme, hem de yalnız kapanışta görülen türden.
static func _kayit_otobusu() -> Node:
	if _kayit_dugumu != null and is_instance_valid(_kayit_dugumu):
		return _kayit_dugumu
	_kayit_dugumu = null
	var dongu := Engine.get_main_loop() as SceneTree
	if dongu == null or dongu.root == null:
		return null
	# İki ad yoklanıyor: altı oyunda `SaveBus`, aurora-2048 ve card-royale'de
	# `Save`. Sıra önemli — `SaveBus` olan oyunda `Save` diye bir düğüm yok,
	# tersi de öyle; ikisi birden bulunursa ilki kazanır.
	for ad: String in ["SaveBus", "Save"]:
		var n := dongu.root.get_node_or_null(NodePath(ad))
		if n != null and n.has_method("get_value"):
			_kayit_dugumu = n
			return n
	return null


## Kademe adı → milisaniye. Tanımsız ad UYARIR ve `hafif`e düşer; sessizce
## 0 ms dönmez — 0 ms "titremedi" demektir ve hiçbir yerde görünmez.
##
## ⚠ TUZAK — ÖZELLİK ADLARI NEDEN ELLE YAZILDI: ilk yazımda gövde tek satırdı,
## `k.get("haptik_" + kademe)`. Çalışıyordu AMA `olu_deger.py` dört kademeden
## üçünü ÖLÜ göstermeye başladı (haptik adayları 16 → 24): araç kaynak metninde
## adı arıyor, biçim dizgisiyle kurulan yolu GÖREMİYOR. Yani değerler gerçekten
## bağlıydı, ölçüm bağlı olmadığını söylüyordu — ve bu depoda ölçülmeyen iş
## yapılmamış sayılır. Dört satır tekrar, görünmez bağlılıktan iyidir.
static func haptik_ms(kademe: String) -> int:
	var k := _kaynak()
	match kademe:
		"hafif":
			return int(k.get("haptik_hafif"))
		"orta":
			return int(k.get("haptik_orta"))
		"sert":
			return int(k.get("haptik_sert"))
		"agir":
			return int(k.get("haptik_agir"))
	push_warning("Hareket: tanımsız haptik kademesi '%s'" % kademe)
	return int(k.get("haptik_hafif"))


## Elle yazılmış bir ms değerini ölçeğin EN YAKIN kademesine çevirir.
##
## NEDEN VAR: `juice.haptic(ms)`i ham ms ile çağıran iki dosya
## (`memory_view.gd:110`, `kuletirmanisi_view.gd:85`) bu göçün kapsamı dışında.
## İmzayı bozmadan onları da geçide sokmanın yolu, ms'yi KAPIDA kademeye
## çevirmek. Yeni kod bunu çağırmamalı — kademeyi doğrudan yazmalı.
static func haptik_kademe(ms: int) -> String:
	var en_iyi := "hafif"
	var en_yakin := 1 << 30
	for ad: String in HAPTIK_KADEMELER:
		var fark := absi(ms - haptik_ms(ad))
		if fark < en_yakin:
			en_yakin = fark
			en_iyi = ad
	return en_iyi


## TEK ÇAĞRI YERİ. `Input.vibrate_handheld` depoda BURADAN BAŞKA yerde
## çağrılmamalı; regresyon kilidinin denetlediği şey tam olarak budur
## (bkz. 'motor_dogrulamasi' / tools/qa haptik kapısı).
##
## Titreştiyse `true` döner. Dönüş değeri SÜS DEĞİL: "kaç çağrı gerçekten
## geçti" ölçülemezse kapı, nöbetçiyi doğru sayıp YANLIŞ SORUYOR olabilir.
static func dokun(kademe: String = "hafif") -> bool:
	if not OS.has_feature("mobile"):
		return false
	if not haptik_acik():
		return false
	Input.vibrate_handheld(haptik_ms(kademe))
	return true


func _varsayilan_olaylar() -> Dictionary:
	## Olay sınıfı başına eğri. Her girdide ease AÇIKÇA yazılıdır —
	## eksik bırakmak Godot'ta sessizce EASE_IN_OUT demektir.
	return {
		"ui_basma":   {"sure": anlik,    "trans": Tween.TRANS_QUAD,    "ease": Tween.EASE_OUT},
		"ui_acilma":  {"sure": orta,     "trans": Tween.TRANS_BACK,    "ease": Tween.EASE_OUT},
		"ui_kapanma": {"sure": kisa,     "trans": Tween.TRANS_QUAD,    "ease": Tween.EASE_IN},
		"yerlesme":   {"sure": uzun,     "trans": Tween.TRANS_SPRING,  "ease": Tween.EASE_OUT},
		"kutlama":    {"sure": cok_uzun, "trans": Tween.TRANS_ELASTIC, "ease": Tween.EASE_OUT},
		"carpma":     {"sure": kisa,     "trans": Tween.TRANS_EXPO,    "ease": Tween.EASE_OUT},
		## `tasima` ÖLÇÜMLE DÜZELTİLDİ (SINE+IN_OUT → QUAD+OUT): depodaki yedi
		## "bir şeyi yerine taşı" çağrısının YEDİSİ de yavaşlayarak varıyordu
		## (QUAD+OUT ×5, CUBIC+OUT ×2). Hiçbiri yavaş BAŞLAMIYORDU. IN_OUT
		## ölçeğin kendi içinden seçilmişti; kod başka bir şey söylüyor.
		## Süreler 0,12 · 0,16 ×2 · 0,26 · 0,28 · 0,40 → ortanca 0,21 ≈ orta.
		"tasima":     {"sure": orta,     "trans": Tween.TRANS_QUAD,    "ease": Tween.EASE_OUT},
		## `solma` ÖLÇÜMLE DÜZELTİLDİ (orta 0,24 → uzun 0,40): depodaki 13 sönme
		## çağrısı 0,25 · 0,30 · 0,35 · 0,40 · 0,45×3 · 0,50×3 · 0,60 · 0,70 —
		## ortancası 0,45. 0,24 ölçeğin kendi içinden seçilmişti, koddan değil.
		"solma":      {"sure": uzun,     "trans": Tween.TRANS_SINE,    "ease": Tween.EASE_OUT},
		"sahne":      {"sure": devasa,   "trans": Tween.TRANS_CUBIC,   "ease": Tween.EASE_IN_OUT},

		## ── OYNANIŞ SINIFLARI ──────────────────────────────────────────────
		## İlk dokuz sınıfın altısı UI olayıydı; sözlük oyun KODU ölçülmeden
		## yazılmıştı. 139 çağrı sayılınca en kalabalık üç hareket UI değildi:
		##   10× vuruş       (4 oyunda `punch`, bibo-market `_wobble`/`try_serve`)
		##   10× toparlanma  (aynı hareketlerin dinlenme konumuna dönüşü)
		##   12× belirme     (açılan panelin `modulate:a` eşlikçisi)
		## Bunları `ui_basma`ya zorlamak adlandırmayı yalan yapardı: bir yumruk
		## düğmeye basmak değildir ve ikisi ileride AYRI ayarlanacaktır.
		##
		## Süreler ölçülen değerlerden: vuruş 0,06–0,08 → anlik · toparlanma
		## 0,10–0,12 → kisa · belirme 0,13–0,22 → kisa. EĞRİLER ise ölçümden
		## GELMİYOR, çünkü ölçülen eğri yoktu: bu 32 çağrının 22'si doğrusaldı.
		## Vuruş EXPO+OUT (sert çıkış), dönüş SINE+IN_OUT (yumuşak oturuş) —
		## hızlı-çık/yavaş-dön asimetrisi yumruğu yumruk yapan şeydir.
		"vurus":         {"sure": anlik, "trans": Tween.TRANS_EXPO, "ease": Tween.EASE_OUT},
		"toparlanma":    {"sure": kisa,  "trans": Tween.TRANS_SINE, "ease": Tween.EASE_IN_OUT},
		"belirme":       {"sure": kisa,  "trans": Tween.TRANS_SINE, "ease": Tween.EASE_OUT},

		## `vurgu` DİNLENME BOYUNU AŞAR, `ui_acilma` ona OTURUR. Bugün ikisinin
		## sayıları aynı; ayrı adlandırılmalarının sebebi ileride ayrışacak
		## olmaları değil, BUGÜN ayrı şeyler olmaları: biri paneli açar, biri
		## patronu patlatır. Ölçülen 6 çağrı: ×1,45 · ×1,15 · ×1,12 · ×1,1 ×3,
		## süreler 0,12–0,30, ortanca 0,20.
		"vurgu":         {"sure": orta,  "trans": Tween.TRANS_BACK, "ease": Tween.EASE_OUT},

		## `salinim` ÜÇ ADIMLI BİR SALLANMANIN TEK ADIMIDIR, toplamı değil.
		## bibo-market aynı "kibar ret sallanması"nı iki yerde ayrı yazmıştı:
		##   `_wobble`     0,06 · 0,10 · 0,06  (toplam 0,22)
		##   `try_serve`   0,08 · 0,12 · 0,08  (toplam 0,28)
		## Aynı dosyada, aynı hareket, iki farklı zamanlama — teşhisin
		## ("her biri bağımsız") tek dosya içindeki hâli. Tek adım `anlik`
		## olunca toplam 0,24 olur; ikisinin arasına oturur.
		"salinim":       {"sure": anlik,    "trans": Tween.TRANS_SINE, "ease": Tween.EASE_IN_OUT},

		## `yukselis` — olayın yerinde beliren ve yükselerek sönen sayı/yazı.
		## Dört oyunda var ve üçünde zaten QUAD+OUT: aurora `_float_text` 0,70 ·
		## card-royale `pop_number` 0,70 · bibo-dash `_pop_text3d` 0,60 ·
		## bibo-bash `_sayi_pop` 0,90 (tek doğrusal olan). Ortak değer 0,70.
		"yukselis":      {"sure": cok_uzun, "trans": Tween.TRANS_QUAD, "ease": Tween.EASE_OUT},

		## Kart çevirme iki YARIM harekettir ve eğrileri terstir: kapanırken
		## hızlanır (IN), açılırken yavaşlar (OUT). Tek sınıfa sıkıştırılamaz.
		## Spec olarak `ui_kapanma` ile aynı olmaları sorun değil: anlamları
		## ayrı olduğu için ileride ÇAĞRI YERİ ARAMADAN ayrışabilirler.
		"cevirme_kapanis": {"sure": kisa, "trans": Tween.TRANS_QUAD, "ease": Tween.EASE_IN},
		"cevirme_acilis":  {"sure": kisa, "trans": Tween.TRANS_QUAD, "ease": Tween.EASE_OUT},

		## ── DOĞRUSALLIĞIN AÇIK KARAR OLDUĞU İKİ OLAY ───────────────────────
		## Depodaki 139 tween'in 68'i ne `set_trans` ne `set_ease` çağırıyor;
		## Godot'ta bu TRANS_LINEAR demektir. Çoğunda bu bir UNUTMADIR — ama
		## sarsıntıda DEĞİL: sarsıntı rastgele iki nokta arasında gidip gelir,
		## araya eğri koymak titremeyi yumuşatır ve "sarsıntı" olmaktan çıkarır.
		## Burada doğrusal, yazılmadığı için değil, YAZILDIĞI için doğrusaldır.
		"sarsinti":     {"sure": sarsinti_adim, "trans": Tween.TRANS_LINEAR, "ease": Tween.EASE_IN_OUT},
		"sarsinti_son": {"sure": anlik,         "trans": Tween.TRANS_QUAD,   "ease": Tween.EASE_OUT},
		"nefes_dongu":  {"sure": nefes,         "trans": Tween.TRANS_SINE,   "ease": Tween.EASE_IN_OUT},
	}


## Olay tanımı. Tanımsız olay UYARIR ve "tasima"ya düşer — sessizce
## rastgele bir zamanlama vermez.
func olay(ad: String) -> Dictionary:
	var kaynak: Dictionary = olaylar if not olaylar.is_empty() else _varsayilan_olaylar()
	if kaynak.has(ad):
		return kaynak[ad]
	push_warning("Hareket: tanımsız olay '%s'" % ad)
	return kaynak.get("tasima", {"sure": orta, "trans": Tween.TRANS_SINE, "ease": Tween.EASE_OUT})


## Tween'i olay sınıfına göre hazırlar ve GERİ DÖNDÜRÜR (zincirlenebilir).
## Süreyi çağıran yazmaz — `sure(ad)` ile alır.
func uygula(tw: Tween, ad: String) -> Tween:
	var o := olay(ad)
	return tw.set_trans(int(o["trans"])).set_ease(int(o["ease"]))



## Tanımlı olay adları — denetim araçları için.
func olay_adlari() -> Array:
	return (olaylar if not olaylar.is_empty() else _varsayilan_olaylar()).keys()


## Bir bildirimin ekranda kalma süresi — sabit değil, METNİN UZUNLUĞUNA bağlı.
## 2,6 sn tek bir yerde elle yazılmıştı ve o metin 38 karakterdi; aynı sabit
## 12 karakterlik bir uyarıda gereksiz bekletir, 80 karakterlikte okunmadan
## kaçar. Taban + karakter modeli ikisini de düzeltir.
func okuma_suresi(metin: String) -> float:
	return okuma_taban + float(metin.length()) * okuma_karakter
