extends Node3D

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")
## Bibo Market — 5x5 tap-to-merge board in 3D. No physics: taps map straight to
## grid math, so the whole game is a few dozen draw calls (mobile-cheapest).

## ── TAHTA 5×5 → 7×7 (2026-09-28) ──────────────────────────────────────────
## `tools/qa/denge.py` ile 20.000 oturum benzetildi. 25 hücrelik tahtada
## oturumların **%100'ü tıkanıyor**, doluluk %42'de kalıyor ve ilk tepe ödül
## 19,7 gün uzakta. Travel Town'ın değişmezi ise tahtanın **%75-80 DOLU**
## kalmasıdır — seçeneği yaratan şey o yoğunluk.
##
## Doğrulanmış yapılandırma: 49 hücre · 7 kademe · 10 aktif zincir · arz ×20.
## Beş kapı ölçütünün beşi de geçiyor (doluluk %80,4, tıkanma %0).
## Ayrıntı: `games/bibo-market/docs/GDD.md` §4b.
const SIZE := 7
const CELL := 1.6

# ── TAHTA GEOMETRİSİ SIZE/CELL'DEN TÜRETİLİR ────────────────────────────
#
# 2026-10-14'te EMÜLATÖRDE ELLE OYNANARAK bulundu: oyun oynanamıyordu.
# Hiçbir ürün sürüklenemiyor, dokunuşlar bir hücre şaşıyordu. On yedi kapı
# yeşildi; kusuru yalnız oynamak gösterdi.
#
# Kök sebep: tahta GDD §M3 ile 25 → 49 hücreye (SIZE 5 → 7) çıkarıldı, ama
# vuruş testindeki ortalama sabiti 5'liktendi. Çizim tarafı `(SIZE-1)/2`
# kullanıyordu (bkz. §"Oyun alanı" notu), vuruş tarafı sabit `2.0`. İkisi
# bir hücre ayrışınca gördüğün yer dokunduğun yer olmaktan çıktı.
#
# DERS (bellekteki "çekirdek sabit değişimi" kuralının bedeli ödenmiş hâli):
# bir çekirdek sabit değişince ona bağlı HER TÜREV elle aranmalı. Burada
# arama gereği ortadan kaldırıldı — türevler artık hesaplanıyor.
const YARI_HUCRE := (SIZE - 1) * 0.5            # hücre indeksinin merkezi (7 → 3.0)
const TAHTA_YARI := YARI_HUCRE * CELL           # merkezden son hücre merkezine (4.8)
const TAHTA_KENAR := TAHTA_YARI + CELL * 0.5    # tahtanın fiziksel kenarı (5.6)
const MUSTERI_ARALIK := 2.9                     # müşteri yuvaları arası mesafe
const MUSTERI_KAYMA := 0.5                      # sıra sağa kaydırması (dükkâncıya yer)
const MUSTERI_Z := -(TAHTA_KENAR + 1.1)         # tahtanın ARKASINDA dursunlar (-6.7)
## ÜÇ ZİNCİR × 10 SEVİYE. Gıda ilk 8 seviyesi CC0 GLB; üst 2 kademe + çiçek +
## zanaat tamamen prosedürel (sıfır-varlık kuralı).
const CHAIN_NAMES := ["GIDA", "ÇİÇEK", "ZANAAT"]
const CHAIN_LEN := 10
## Albüm paneli kenar payı ve sütun arası boşluk — yerleşim bunlardan
## hesaplanır, sabit panel genişliği YOKTUR (bkz. show_album künyesi).
const ALBUM_KENAR := 24.0
const ALBUM_BOSLUK := 8.0
const FOOD_PATHS := [
	"res://assets/models/food/carrot.glb", "res://assets/models/food/apple.glb",
	"res://assets/models/food/orange.glb", "res://assets/models/food/pineapple.glb",
	"res://assets/models/food/watermelon.glb", "res://assets/models/food/burger.glb",
	"res://assets/models/food/pizza.glb", "res://assets/models/food/cake-birthday.glb",
]
const ITEM_NAMES := [
	["Havuç", "Elma", "Portakal", "Ananas", "Karpuz", "Burger", "Pizza",
		"Doğum Günü Pastası", "Ziyafet Tepsisi", "Altın Ziyafet"],
	["Tohum", "Filiz", "Tomurcuk", "Papatya", "Lale", "Gül", "Orkide",
		"Çiçek Sepeti", "Çiçek Tacı", "Muhteşem Buket"],
	["Yumak", "Kumaş Topu", "Şapka", "Çanta", "Sepet", "Halı", "Vazo",
		"Fener", "Heykelcik", "Altın Saat"],
]

## ── ÜRÜN VERİSİ ARTIK JSON'DA ───────────────────────────────────────────────
##
## `data/content/urunler.json` — 30 satır (3 zincir × 10 kademe).
## Genişleme planı bunu **240 satıra** çıkarmayı öngörüyor. Koda gömülü kalsaydı
## 4800 satırlık bu dosya iki katına çıkardı: gözden geçirilemez, test edilemez,
## çevirmene verilemez.
##
## `ITEM_NAMES` sabiti YEDEK olarak duruyor: JSON okunamazsa oyun eski tabloyla
## çalışmaya devam eder. Bozuk bir veri dosyası oyunu AÇILMAZ hâle getirmemeli;
## hata `_icerik.hatalar` içinde toplanır ve yayın kapısı onu görür.
const ICERIK_DB := preload("res://addons/umuty_engine/scripts/icerik_db.gd")
const EKONOMI := preload("res://addons/umuty_engine/scripts/ekonomi.gd")
const GOREV_ZINCIRI := preload("res://addons/umuty_engine/scripts/gorev_zinciri.gd")
## KOLEKSİYON — psikoloji bulgusunun kod karşılığı: yapı görünür olmalı,
## set tamamlanmaya yakın hissettirmeli. İçerik 8 katına çıkarken albüm
## eklemezsek fazlalık "bolluk" değil "gürültü" olur.
const KOLEKSIYON := preload("res://addons/umuty_engine/scripts/koleksiyon.gd")
var koleksiyon = null
var _icerik = null
var _urun_ad: Dictionary = {}      # "zincir:kademe" → ad
var _urun_id: Dictionary = {}      # "zincir:kademe" → katalog kimliği
var _urun_model: Dictionary = {}   # "zincir:kademe" → model yolu


const VFX_FX := preload("res://addons/umuty_engine/scripts/fx_library.gd")

func _icerik_yukle() -> void:
	_icerik = ICERIK_DB.new()
	_icerik.yukle()
	_icerik.dogrula("urunler", {"id": "str", "zincir": "int", "kademe": "int", "ad": "str"})
	# Zincir başına bir koleksiyon seti. Set adı ilk ürünün zincirinden gelir;
	# 24 zincire çıkıldığında bu kod DEĞİŞMEDEN çalışmaya devam eder.
	koleksiyon = KOLEKSIYON.new("market_albumu")
	var set_parcalari := {}
	for satir in _icerik.veri.get("urunler", []):
		if not (satir is Dictionary):
			continue
		var zin := int(satir.get("zincir", -1))
		var k := "%d:%d" % [zin, int(satir.get("kademe", -1))]
		_urun_ad[k] = String(satir.get("ad", ""))
		_urun_id[k] = String(satir.get("id", k))
		if satir.has("model"):
			_urun_model[k] = String(satir["model"])
		var sid := "zincir_%d" % zin
		if not set_parcalari.has(sid):
			set_parcalari[sid] = []
		(set_parcalari[sid] as Array).append(String(satir.get("id", k)))
	for sid in set_parcalari.keys():
		koleksiyon.set_tanimla(String(sid), String(sid), set_parcalari[sid])
	koleksiyon.yukle(SaveBus)
	if not _icerik.hatalar.is_empty():
		# Ekranda göstermiyoruz — oyuncunun sorunu değil. Kapı okur.
		for h in _icerik.hatalar:
			push_warning("[icerik] %s" % h)


# ═══════════════════════════════════════════════════════════════════════════
# BÖLGE SİSTEMİ — KATALOG 24 ZİNCİR, TAHTA 3 ZİNCİR
# ═══════════════════════════════════════════════════════════════════════════
#
# Genişleme planının ilk sürümü "3 zincir → 24 zincir" diyordu ve reddedildi.
# Benzetim (22 hücre, 20.000 deneme, `aktif_sinir_check.gd`) sebebini gösterdi:
#
#     3 zincir · 8 eşya  → 3,11 birleşebilir çift · kilit %2,9
#     3 zincir · 17 eşya → 15,08 çift · kilit %0,00
#    24 zincir · 8 eşya  → 0,39 çift · **kilit %67,3**
#
# Birleşme için iki eşyanın aynı (zincir, kademe) kutusunda olması gerekir.
# Zincir sayısı artınca kutu sayısı artar, eşya sayısı sabit kalır; eşleşme
# olasılığı çöker. 24 zinciri aynı tahtaya koymak oyunun kendisini bozar.
#
# Çözüm Travel Town'ınkiyle aynı: 82 jeneratör VAR, tahtada 5'i ÇALIŞIR.
# Bizde 24 zincir katalogda durur, tahtada bölgenin 3'ü çalışır.

## ═══════════════════════════════════════════════════════════════════════════
## BÖLGE AÇILIŞI — HİKÂYEYLE AYNI HIZDA
## ═══════════════════════════════════════════════════════════════════════════
##
## İlk değerler [1, 4, 8, 13, 19, 26, 34, 43] idi: sekiz bölge 43 günde
## açılıyordu. Ama hikâye bölge başına 20 bölüm ve günde bir bölüm açılıyor —
## yani 160 bölüm 160 gün eder.
##
## ÖLÇÜLDÜ: eski takvimle oyuncu 43. günde son bölgeye varıyor ve yazılmış
## 160 bölümün ancak ~45'ini görüyordu. Geri kalan 115 bölüm oyunda VAR ama
## oyuncuya HİÇ ULAŞMIYORDU. İçerik sayacı "160" der, oyuncu 45 görür —
## genişlemenin en sinsi başarısızlık biçimi tam budur.
##
## İki düzeltme birlikte çalışır:
##   1. Takvim ~20 gün aralığa çekildi (bölge başına 20 bölüme denk).
##   2. Bölge ayrıca HİKÂYEYE bağlandı: `_gunun_bolgesi()` gün ve okunan
##      bölüm arasından KÜÇÜK olanı seçer. Böylece bölge hikâyeyi asla
##      geçemez ve hiçbir bölüm atlanmaz.
const BOLGE_GUN := [1, 21, 41, 61, 81, 101, 121, 141]

## ═══════════════════════════════════════════════════════════════════════════
## EKONOMİ — ENERJİ + ÜÇLÜ PARA
## ═══════════════════════════════════════════════════════════════════════════
##
## Sayılar uydurulmadı: 1 enerji / 2 dakika · en çok 100 · tam dolum 3s20dk.
## Travel Town ve Merge Mansion birebir aynı (`docs/RAKIP_TARAMASI.md`).
##
## ── MEVCUT DENGE KORUNARAK BAĞLANDI ────────────────────────────────────────
## Günlük sandık hakkı (`gen_charges`) ayarlanmış ve çalışıyor; kaldırmak
## dengeyi baştan kurmayı gerektirirdi. Onun yerine enerji İKİNCİ YOL olarak
## eklendi: günlük hak bitince oyuncu bekleyebilir ya da enerji harcayabilir.
## Böylece kısıtlama bir DUVAR değil, bir KARAR olur — ki türün tamamı
## bunun üstüne kuruludur.
##
## ── ÜÇ PARANIN HER BİRİNİN KENDİ KAYNAĞI VE KENDİ GİDERİ VAR ───────────────
## Kaynağı olmayan para ölü koddur; gideri olmayan para birikip anlamsızlaşır.
##   coin    : müşteriye hizmet → fırın (KILN_COST)
##   elmas   : albüm seti tamamlama + VIP sipariş → anında tam enerji
##   malzeme : ürün satışı + bölge süpürmesi → günlük sandık hakkı (+1)
const ENERJI_SANDIK := 5      ## günlük hak bitince bir sandık kaç enerji
const ELMAS_ENERJI := 1       ## anında tam enerji kaç elmas
const MALZEME_HAK := 10       ## +1 günlük hak kaç malzeme

var eko                            # Ekonomi
var gorev                          # GorevZinciri
var _bolgeler: Array = []          # bolgeler.json
var _jeneratorler: Array = []      # jeneratorler.json (8 bölge × 3 mekanik)
var _zincir_sesleri: Array = []    # sesler.json — zincir başına malzeme sesi
var _ses_oyuncular: Array = []     # havuz
var bolge := 0                     # etkin bölge indeksi
var _aktif: Array = [0, 1, 2]      # etkin bölgenin zincirleri


## Katalogdaki zincir sayısı. Sabit yazmak yerine veriden okunur: katalog
## büyüdüğünde albüm ve keşif maskesi kendiliğinden büyür.
## Zincir görünen adı. İlk üçü çeviri anahtarı kullanır (mevcut yerelleştirme
## korunur); yeni zincirlerin adı katalogdan gelir.
func _zincir_ad(c: int) -> String:
	if c < CHAIN_NAMES.size():
		return tr(CHAIN_NAMES[c])
	# YEDEK YOL DA ÇEVRİLİR: `ilk` bir ÜRÜN ADI (ham Türkçe anahtar), üstteki
	# `CHAIN_NAMES` dalı gibi `tr()`'den geçmeliydi; "ZİNCİR %d" ise hiç anahtarı yoktu.
	var ilk: String = String(_urun_ad.get("%d:0" % c, ""))
	return tr(ilk) if ilk != "" else tr("MKT_CHAIN_N") % c


func _zincir_sayisi() -> int:
	var en := 0
	for satir in _icerik.veri.get("urunler", []):
		if satir is Dictionary:
			en = maxi(en, int(satir.get("zincir", 0)) + 1)
	return maxi(en, 3)


## ═══════════════════════════════════════════════════════════════════════════
## GÜNLÜK GÖREV ZİNCİRİ — oyunun fiillerine bağlanır
## ═══════════════════════════════════════════════════════════════════════════
##
## Zincir modülü tek başına hiçbir şey yapmaz: `ilerlet()` çağrılmazsa çubuk
## hiç dolmaz ve 12 görev veride ölü durur. Bu yüzden oyunun BEŞ fiilinin
## hepsi tek tek bağlanır — birleşme · servis · satış · jeneratör · kademe.
func _gorev_yukle() -> void:
	var f := FileAccess.open("res://data/content/gorevler.json", FileAccess.READ)
	if f == null:
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if not (v is Array) or (v as Array).is_empty():
		return
	gorev = GOREV_ZINCIRI.new("mkt_gorev_")
	var tanimlar: Array = []
	for g in v:
		tanimlar.append({"tur": String((g as Dictionary).get("tur", "")),
			"hedef": int((g as Dictionary).get("hedef", 1)),
			"ad": String((g as Dictionary).get("ad", "")),
			"odul": (g as Dictionary).get("odul", {})})
	gorev.tanimla(tanimlar)
	gorev.yukle(SaveBus)


## Bir fiil gerçekleşti. Tek giriş noktası — beş çağrı yeri de buradan geçer ki
## biri unutulursa fark edilsin.
## ── KAYDETME GECİKTİRİLİR (denetimde ölçüldü) ──────────────────────────────
##
## Burada her çağrıda `gorev.kaydet(SaveBus)` vardı. `SaveBus.set_value` HER
## çağrıda tüm durumu JSON'a çevirip diske yazıyor ve `kaydet()` üç anahtar
## yazıyor → **olay başına 3 tam dosya yazımı**. Birleşme bu oyunun en sık
## fiili; arka arkaya 5-6'lık bir zincir ~2 saniyede **15-18 tam yazım**
## üretiyordu. Görev tamamlanan birleşmede 7 yazıma çıkıyordu, üstelik
## `_gorev_teslim` de ayrıca kaydettiği için üçü GEREKSİZ tekrardı.
##
## Mobil ana iş parçacığında senkron I/O — takılmanın doğrudan sebebi.
## Artık kirli bayrak konur, yazma gün sınırında ve tamamlanmada yapılır.
var _gorev_kirli := false

func gorev_ilerlet(tur: String, adet := 1) -> void:
	if gorev == null:
		return
	gorev.ilerlet(tur, adet)
	_gorev_kirli = true
	if gorev.tamam_mi():
		_gorev_teslim()          # teslim kendi içinde kaydeder


## Bekleyen görev ilerlemesini diske yazar. Gün sınırında ve teslimde çağrılır.
func gorev_kaydet() -> void:
	if gorev != null and _gorev_kirli:
		gorev.kaydet(SaveBus)
		_gorev_kirli = false


func _gorev_teslim() -> void:
	var g: Dictionary = gorev.teslim()
	if g.is_empty():
		return
	var o: Dictionary = g.get("odul", {})
	var para := String(o.get("para", "coin"))
	var adet := int(o.get("adet", 0))
	if adet > 0:
		if para == "coin":
			# Oyunun coin'i ayrı bir değişkende tutuluyor (`total_coins`);
			# Ekonomi'nin coin kesesine yazmak İKİNCİ, görünmeyen bir coin
			# sistemi doğururdu. Tek kaynak korunur.
			total_coins += adet
			SaveBus.set_value("total_coins", total_coins)
		elif eko != null:
			eko.para_ekle(para, adet)
	# Tip AÇIK yazılır: `:=` ile Dictionary.get() Variant döndürür ve bu depoda
	# uyarılar hata sayıldığı için derleme durur. Sessiz bir tuzak: hata
	# main.gd'de değil, sahneyi betiksiz açan testte görünür.
	var simge: String = String({"coin": "🪙", "elmas": "💎", "malzeme": "🧱"}.get(para, ""))
	get_tree().call_group("hud", "flash_merge",
		tr("MKT_F_QUEST_DONE") % [tr(String(g.get("ad", ""))), adet, simge])
	if _glow:
		_glow.pulse(Color("#FFC857"), 0.24, 1.0)
	_play(2, 1.25)
	_gorev_kirli = true
	gorev_kaydet()


func _bolge_yukle() -> void:
	var f := FileAccess.open("res://data/content/bolgeler.json", FileAccess.READ)
	if f == null:
		push_warning("[bolge] bolgeler.json yok — ilk üç zincire düşülüyor")
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Array and not (v as Array).is_empty():
		_bolgeler = v
	var sf := FileAccess.open("res://data/content/sesler.json", FileAccess.READ)
	if sf != null:
		var sv = JSON.parse_string(sf.get_as_text())
		sf.close()
		if sv is Array:
			_zincir_sesleri = sv
	var jf := FileAccess.open("res://data/content/jeneratorler.json", FileAccess.READ)
	if jf != null:
		var jv = JSON.parse_string(jf.get_as_text())
		jf.close()
		if jv is Array:
			_jeneratorler = jv
	bolge = int(SaveBus.get_value("mkt_bolge", 0))
	_bolge_uygula()


func _bolge_uygula() -> void:
	if _bolgeler.is_empty():
		return
	bolge = clampi(bolge, 0, _bolgeler.size() - 1)
	var zl: Array = (_bolgeler[bolge] as Dictionary).get("zincirler", [0, 1, 2])
	_aktif = []
	for z in zl:
		_aktif.append(int(z))
	if _aktif.is_empty():
		_aktif = [0, 1, 2]
	# ── JENERATÖRLER DE BÖLGEYLE DEĞİŞİR ──────────────────────────────────
	# Eski `_jen(mekanik)` her çağrıda `bolge`'ye bakıyordu, dolayısıyla ad,
	# renk ve beslenen zincir bölgeyle KENDİLİĞİNDEN değişiyordu. Kayıt
	# (`_jenler`) bakmaz — bir kez kurulur. Burada yeniden kurulmazsa bölge
	# değişince tahtada ÖNCEKİ bölgenin jeneratörleri kalır: yeni bölgenin
	# iki zinciri hiç beslenmez, eski adlar ekranda durur. Çağrı başarılı
	# görünür, oyun yanlış çalışır.
	if not _booting:
		_jenler_kur()
	# BÖLGENİN KENDİ ATMOSFERİ: bölge değiştiğini oyuncuya söylemeden
	# hissettiren en ucuz yol. Ambiyans dosyaları zaten vardı ve yalnız biri
	# ("amb_shop") kullanılıyordu — sekizi de sekiz bölgeye dağıtıldı.
	# ── KIRIK KARŞILAŞTIRMA KALDIRILDI (denetimde bulundu) ─────────────────
	# Burada "önceki ambiyans" şöyle hesaplanıyordu:
	#     var _onceki_amb := _bolge_ambiyansi()
	# Ama `_bolge_ambiyansi()` `bolge` değişkenini okur ve HER İKİ çağıran da
	# (`_bolge_yukle`, `_bolge_gecis`) `bolge`'yi ZATEN yeni değere atadıktan
	# sonra buraya giriyor. Yani "önceki" ile "yeni" her zaman AYNI çıkıyor ve
	# `_amb_set` ASLA çağrılmıyordu: ambiyans yalnız açılışta kuruluyor,
	# bölge değişince değişmiyordu. Müzik değişiyordu — yani bölge tam da
	# yorumun uyardığı gibi YARIM değişiyordu.
	#
	# Karşılaştırmaya hiç gerek yok: `_amb_set` zaten kendi içinde "aynı parça
	# zaten çalıyorsa dokunma" denetimi yapıyor. Koşulsuz çağrılır.
	var yeni_amb := _bolge_ambiyansi()
	if yeni_amb != "":
		_amb_set(yeni_amb, -18.0)
	# BÖLGENİN KENDİ PARÇASI. Müzik atmosferin en büyük kolu; ambiyans
	# değişip müzik aynı kalırsa bölge yarım değişmiş gibi duyulur.
	if _music != null and not _booting:
		_pick_music()
		if _music.stream == null or _music.stream.resource_path != _track:
			if ResourceLoader.exists(_track):
				_music.stream = _muzik_akisi(_track)
				_music.play()


## ═══════════════════════════════════════════════════════════════════════════
## ZİNCİR BAŞINA MALZEME SESİ
## ═══════════════════════════════════════════════════════════════════════════
##
## Eskiden 24 zincirin hepsi aynı sesi çıkarıyordu: birleşme sesi küçük bir
## arayüz havuzundan seçiliyordu ve yalnız PERDE kademeye göre değişiyordu.
## Yani sebze birleştirmekle metal alet birleştirmek kulakta AYNI şeydi.
## Birleşme oyunun en çok tekrarlanan anı; 240 üründe bu tekdüzelik en pahalı
## kusur olurdu.
##
## Artık her zincirin kendi malzemesi var (Kenney Impact Sounds, CC0):
## cam bardak cam, tencere metal, ekmek tahta. Oyuncu bir süre sonra hangi
## zinciri birleştirdiğini BAKMADAN duyar.
func _zincir_sesi_cal(zincir: int, kademe: int, kombo: int) -> bool:
	if _zincir_sesleri.is_empty():
		return false
	var tanim: Dictionary = {}
	for z in _zincir_sesleri:
		if z is Dictionary and int(z.get("zincir", -1)) == zincir:
			tanim = z
			break
	if tanim.is_empty():
		return false
	var dosyalar: Array = tanim.get("dosyalar", [])
	if dosyalar.is_empty():
		return false
	var yol := String(dosyalar[randi() % dosyalar.size()])
	if not ResourceLoader.exists(yol):
		return false
	# Havuz: aynı anda birden çok birleşme olabilir, tek oynatıcı keserdi.
	if _ses_oyuncular.size() < 6:
		var yeni := AudioStreamPlayer.new()
		yeni.bus = "SFX"
		add_child(yeni)
		_ses_oyuncular.append(yeni)
	var pl: AudioStreamPlayer = _ses_oyuncular[randi() % _ses_oyuncular.size()]
	pl.stream = load(yol)
	# PERDE HEM KADEMEYE HEM KOMBOYA BAĞLI — kombo duyulmazsa öğrenilemez.
	pl.pitch_scale = clampf(0.9 + float(kademe) * 0.11 + float(kombo - 1) * 0.08,
		0.85, 2.1) * randf_range(0.98, 1.02)
	# Zincir havuzu paylaşımlı ve akışı her çağrıda değişiyor (24 zincir,
	# farklı aileler) → bus çalma anında yolundan seçilir.
	SesBus.yonlendir(pl)
	pl.play()
	return true


## NOT — `_jen_zincir(mekanik)` ve `_jen_renk(mekanik)` KALDIRILDI
## (2026-09-28). İkisi de "bir mekanikten bir örnek vardır" varsayımına
## dayanıyor ve mekaniğin İLK örneğini döndürüyordu. Bölge başına 5
## jeneratöre çıkınca (ikisi komşudan devralınıyor, yani aynı mekanikten
## iki örnek var) sessizce yanlış zinciri/rengi verirlerdi: çağrı başarılı
## görünür, oyun yanlış eşyayı doğururdu. Kimse çağırmıyor olsa bile
## bırakmak sonraki değişikliği yanlış yola davet ederdi.
## Doğru yol jeneratör ÖRNEĞİ üzerinden: `_jenler[idx]` · `grid[i]["jen"]`.


## ── MEKANİK KURALLARI — üçü de BURADA, başka hiçbir yerde ───────────────
## Şarj tavanı. -1: bu mekanikte şarj yok (fırın coin yakar).
func _mek_maks(mekanik: String) -> int:
	match mekanik:
		"sandik": return gen_max()
		"saksi":  return PLANTER_MAX
		_:        return -1


## Bir şarjın birikme süresi, saniye. 0: zamanla dolmaz.
func _mek_regen(mekanik: String) -> float:
	match mekanik:
		"sandik": return GEN_REGEN
		"saksi":  return PLANTER_REGEN
		_:        return 0.0


## Bir dokunuşun coin bedeli.
func _mek_bedel(mekanik: String) -> int:
	return KILN_COST if mekanik == "firin" else 0


## Kayıt anahtarı. Jeneratör başına ayrı; kimlik veriden gelir.
func _jen_anahtar(j: Dictionary) -> String:
	return "jen_sarj_%s" % String(j.get("kimlik", "?"))


## Mekaniğin ilk örneğinin dizini; yoksa -1.
func _jen_bul(mekanik: String) -> int:
	for i in _jenler.size():
		if String((_jenler[i] as Dictionary).get("mekanik", "")) == mekanik:
			return i
	return -1


## "+SANDIK" düğmesinin ve malzeme-hakkının bağlı olduğu sandık.
## Tek giriş noktası: iki ayrı kopya olsaydı biri ikinci sandığı unuturdu.
func _ana_sandik() -> Dictionary:
	var i := _jen_bul("sandik")
	return _jenler[i] if i >= 0 else {}


## Etkin bölgenin ambiyans dosya adı.
func _bolge_ambiyansi() -> String:
	if _bolgeler.is_empty() or bolge < 0 or bolge >= _bolgeler.size():
		return ""
	return String((_bolgeler[bolge] as Dictionary).get("ambiyans", ""))


## ═══════════════════════════════════════════════════════════════════════════
## M2 — GÜNÜN TALEBİ: ÜÇ SİPARİŞ AYNI ZİNCİRDE YARIŞIR
## ═══════════════════════════════════════════════════════════════════════════
##
## GDD'deki ilk M2 tasarımı "üç rakip sipariş, farklı zincir, farklı vade"
## diyordu. Benzetim onu ÇÜRÜTTÜ (bkz. GDD §4d): üç sipariş üç ayrı zincirde
## olduğunda üç ayrı jeneratörle beslenir — rekabet etmezler, üç bağımsız iş
## olurlar. Ölçüm acımasızdı: süresiz ve beş zincirli bugünkü sistemde ÜÇ
## FARKLI oynama politikası da siparişlerin **%100'ünü** teslim ediyor,
## yani politikalar arası yayılım **0,0 puan**. Sid Meier'in ölçütüyle:
## her seçim aynı yere çıkıyorsa ortada seçim yoktur.
##
## Karar, siparişler AYNI kıt girdiyi paylaşınca doğuyor. Havuz tek zincire
## indirilip sabır 300 hamleye çekilince yayılım **9,1 puana** çıkıyor
## (1.500 oturum): açgözlü %82,5 · yayılan %71,3 · odaklı %71,3. Öteki kapı
## ölçütleri bozulmuyor (çorak %37,3 · sıkışma %3,3 · maks seçenek 6,38).
##
## Temada da oturuyor: "bugün pazar çiçek istiyor". Talep her gün dönüyor,
## böylece beş zincirin hepsi sırayla gün yüzü görüyor.

## SABIR ÇUBUĞU — sipariş balonunun altında, KISALARAK azalır.
##
## Görünmeyen kısıt karar değil CEZA'dır: oyuncu neden müşterinin gittiğini
## göremezse "oyun beni cezalandırdı" der, "yanlış tercih yaptım" demez.
## Asıl işaret UZUNLUK; renk yalnız destekler (renk tek başına bilgi
## taşıyamaz — XAG kuralı, `tools/qa/renk.py` denetliyor).
func _sabir_cubugu(node: Node3D) -> MeshInstance3D:
	var zemin := MeshInstance3D.new()
	var zm := BoxMesh.new()
	zm.size = Vector3(1.6, 0.11, 0.06)
	zemin.mesh = zm
	zemin.position = Vector3(0.0, 3.80, 0.0)
	var zmat := StandardMaterial3D.new()
	zmat.albedo_color = Color(0.13, 0.12, 0.14, 1.0)
	zmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	zemin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	zemin.set_surface_override_material(0, zmat)
	node.add_child(zemin)

	var dolu := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(1.52, 0.07, 0.08)
	dolu.mesh = dm
	dolu.position = Vector3(0.0, 3.80, 0.0)
	var dmat2 := StandardMaterial3D.new()
	dmat2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dolu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dolu.set_surface_override_material(0, dmat2)
	node.add_child(dolu)
	return dolu


func _sabir_ciz(c: Dictionary) -> void:
	var cub = c.get("cubuk")
	if cub == null or not is_instance_valid(cub):
		return
	var oran := clampf(float(int(c.get("sabir", 0))) / float(MUSTERI_SABRI), 0.0, 1.0)
	var mi: MeshInstance3D = cub
	# Çubuk SOL kenardan sabit kalarak kısalır: ortadan kısalmak "azalıyor"
	# yerine "uzaklaşıyor" gibi okunur.
	mi.scale = Vector3(maxf(oran, 0.001), 1.0, 1.0)
	mi.position.x = -0.76 * (1.0 - oran)
	var mat := mi.get_surface_override_material(0)
	if mat is StandardMaterial3D:
		# Sakinden sıcağa: uzunluk zaten bilgiyi taşıyor, renk pekiştiriyor.
		(mat as StandardMaterial3D).albedo_color = (
			Color("#7ED957") if oran > 0.5
			else (Color("#FFC44D") if oran > 0.2 else Color("#FF6B57")))


## HAMLE SAYACI VE SABIR — TEK GİRİŞ NOKTASI.
##
## `moves += 1` üç ayrı yerde yazılıydı (doğum, birleştirme, jeneratör).
## Sabrı da o üç yere ayrı ayrı eklemek, birini unutmaya açık kapı bırakırdı;
## bu depoda en pahalı kusur sınıfı tam olarak bu (bkz. desen taraması).
## Bir hamlenin YAN ETKİSİ olan her şey buradan geçer.
func _hamle() -> void:
	moves += 1
	for slot in customers.size():
		var c = customers[slot]
		if c == null:
			continue
		c["sabir"] = int(c.get("sabir", MUSTERI_SABRI)) - 1
		if int(c["sabir"]) <= 0:
			_musteri_ayrilir(slot)
		else:
			_sabir_ciz(c)


## Sabrı biten müşteri gider ve yerine yenisi gelir.
##
## CEZA YOK — ne can, ne para kesintisi. Kayıp zaten FIRSAT kaybı: o
## siparişin ödemesi alınamadı. Rahat bir birleştirme oyununda bundan
## fazlası baskı değil bıkkınlık üretir. (Gelir kararı: kayıpta reklam
## kuralı burada ÇALIŞMAZ; müşteri gitmesi "kayıp" değildir.)
func _musteri_ayrilir(slot: int) -> void:
	if slot < 0 or slot >= customers.size() or customers[slot] == null:
		return
	get_tree().call_group("hud", "flash_merge", tr("MKT_F_CUSTOMER_LEFT"))
	var n = customers[slot]["node"]
	if is_instance_valid(n):
		(n as Node).queue_free()
	_spawn_customer(slot)


## Bugün hangi zincire talep var. Günden TÜRETİLİR — rastgele değil, çünkü
## oyuncunun "yarın ne gelecek" diye plan yapabilmesi kararın parçası.
func _gunun_talebi() -> int:
	if _aktif.is_empty():
		return 0
	return int(_aktif[(day - 1) % _aktif.size()])


## Müşterinin sabrı, HAMLE cinsinden. Duvar saatiyle değil: saatle ölçmek
## telefonu bırakmayı cezalandırır ve enerji tasarımıyla çelişir.
const MUSTERI_SABRI := 300

## Siparişlerin çekildiği farklı zincir sayısı. 1 = hepsi günün talebinden.
## `tools/qa/denge.py` bunu KAYNAKTAN okur; burada yazılı olmasının sebebi
## budur. Ölçüm (1.500 oturum, politikalar arası yayılım):
##   havuz 5 → 1,7-2,5 p · havuz 3 → 2,7-3,5 p · havuz 2 → 6,0-6,6 p
##   havuz 1 → 9,1-11,2 p   ← seçim ancak burada doğuyor
const TALEP_HAVUZU := 1


## Tahtaya/siparişe gelecek zinciri seçer. `randi() % 3` yerine BURASI çağrılır;
## tek giriş noktası olması şart — iki ayrı kopya olsaydı biri bölgeyi
## unutur ve tahtaya yabancı zincir düşerdi.
func _aktif_zincir() -> int:
	return int(_aktif[randi() % _aktif.size()])


## Günün gerektirdiği bölge. Gün takvimi ile hikâye ilerlemesinin KÜÇÜĞÜ.
##
## Hikâye sınırı olmasaydı bölge hikâyeyi geçer ve aradaki bölümler atlanırdı.
func _gunun_bolgesi() -> int:
	var b := 0
	for i in BOLGE_GUN.size():
		if day >= int(BOLGE_GUN[i]):
			b = i
	b = mini(b, maxi(_bolgeler.size() - 1, 0))
	return mini(b, _hikayenin_bolgesi())


## Okunan son bölümün ait olduğu bölge. Hiç okunmadıysa 0.
func _hikayenin_bolgesi() -> int:
	if STORY.is_empty():
		return maxi(_bolgeler.size() - 1, 0)
	var okundu := int(SaveBus.get_value("hikaye_ilerleme", 0))
	var i := clampi(okundu - 1, 0, STORY.size() - 1)
	return int((STORY[i] as Dictionary).get("bolge", 0))


## ═══════════════════════════════════════════════════════════════════════════
## BÖLGE GEÇİŞİ — KALICI KİLİT TUZAĞI
## ═══════════════════════════════════════════════════════════════════════════
##
## Bölge değişince yeni zincirler doğmaya başlar. Ama tahtada duran ESKİ
## bölgenin eşyaları kalırsa bir daha ASLA eşini bulamaz: eşleri artık
## doğmuyor. O hücreler ölü ağırlık olur ve tahta yavaşça kilitlenir —
## üstelik oyuncu sebebini göremez.
##
## Bu, bölge mimarisinin tek gerçek tehlikesidir ve sessizdir.
##
## Çözüm: geçişte eski eşyalar SÜPÜRÜLÜR ve coin'e çevrilir. Oyuncu kayıp
## değil kazanç görür ("dünkü stok satıldı"), tahta temiz açılır.
func _bolge_gecis(yeni: int) -> int:
	var eski_zincirler := _aktif.duplicate()
	bolge = yeni
	SaveBus.set_value("mkt_bolge", bolge)
	_bolge_uygula()
	var kazanc := 0
	for i in grid.size():
		if grid[i] == null or (grid[i] as Dictionary).has("gen"):
			continue
		var z := int(grid[i]["chain"])
		if _aktif.has(z):
			continue                     # yeni bölgede de geçerli — kalsın
		if not eski_zincirler.has(z):
			continue                     # zaten yabancı değil
		kazanc += 2 + int(grid[i]["tier"]) * 3
		(grid[i]["node"] as Node).queue_free()
		grid[i] = null
	# SÜPÜRÜLEN HÜCRE SEÇİLİYSE HALKA BOŞTA KALIR — seçim temizlenir.
	if selected >= 0 and (selected >= grid.size() or grid[selected] == null):
		_select(-1)
	if kazanc > 0:
		total_coins += kazanc
		SaveBus.set_value("total_coins", total_coins)
		if eko != null:
			eko.para_ekle("malzeme", maxi(kazanc / 4, 1))
	return kazanc


func _item_name(chain: int, tier: int) -> String:
	# TEK KAPI: tüm ürün adları buradan çevrilir.
	var k := "%d:%d" % [chain, tier]
	if _urun_ad.has(k):
		return tr(String(_urun_ad[k]))
	return tr(String(ITEM_NAMES[chain][tier]))   # yedek: koda gömülü tablo

## KASABA HİKÂYESİ: 20 bölüm, her gün başında bir sahne. Kayıp Tarif Defteri
## gizemi 20 günde çözülür; kasabalılar dükkânla birlikte açılır.
# ═══════════════════════════════════════════════════════════════════════════
# HİKÂYE — KODDAN VERİYE TAŞINDI (2026-08-20)
# ═══════════════════════════════════════════════════════════════════════════
#
# 20 bölüm koddaki sabit dizideydi. Hedef 160; bölümler artık
# `data/content/hikaye.json`'da ve bölgeye göre gruplu.
#
# TAŞIMANIN ASIL SEBEBİ BİR TAŞMA HATASI:
# İlerleme eskiden BİT MASKESİYLE tutuluyordu (`mask & (1 << ch)`). 20 bölümde
# sorunsuz; 160 bölümde `1 << 159` 64 bitlik tam sayıyı TAŞIRIR ve maske
# sessizce bozulur — 63. bölümden sonrası ya hiç görünmez ya her gün tekrar
# görünür. Ekranda hata yok, yalnız hikâye bozuk.
#
# Maske kaldırıldı. Bölümler sıralı okunduğu için tek bir SAYAÇ yeter:
# "kaçıncı bölüme kadar okundu". Taşma sorunu kökten yok olur.
var STORY: Array = []


func _hikaye_yukle() -> void:
	var f := FileAccess.open("res://data/content/hikaye.json", FileAccess.READ)
	if f == null:
		push_warning("[hikaye] hikaye.json yok")
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Array:
		STORY = v


## Etkin bölgenin bölümleri (sırayla).
func _bolge_hikayesi() -> Array:
	var o: Array = []
	for h in STORY:
		if h is Dictionary and int(h.get("bolge", 0)) == bolge:
			o.append(h)
	return o

var _ads: Node
## Bu sıkışma zaten kayıp olarak sayıldı mı? (bkz. _check_deadlock)
var _kilit_bildirildi := false
var _story_layer: CanvasLayer
var _hud: CanvasLayer

## Gün başı hikâye sahnesi: bölüm = min(day, 20) - 1; bir kez gösterilir.
## Bir sonraki okunmamış bölümü açar.
##
## MASKE YERİNE SAYAÇ: bölümler sırayla okunur, dolayısıyla "kaçıncıya kadar
## okundu" tek sayı yeter. Eski bit maskesi 63. bölümden sonra taşıyordu.
func maybe_show_story() -> void:
	if STORY.is_empty():
		return
	# ── GÜNDE EN ÇOK BİR BÖLÜM ─────────────────────────────────────────────
	# Sayaç her çağrıda ilerlediği için gün içinde ikinci bir çağrı ikinci
	# bölümü açardı. Eski maske bunu gün numarasıyla engelliyordu; sayaç
	# modelinde güvence AYRICA yazılmalı. Test bunu yakaladı.
	var son_gun := int(SaveBus.get_value("hikaye_gun", -1))
	if son_gun == day:
		return
	var okundu := int(SaveBus.get_value("hikaye_ilerleme", 0))
	if okundu >= STORY.size():
		return
	# NOT: ilerleme artık ÖNE ÇEKİLMİYOR. Bölge hikâyeyi geçemediği için
	# (bkz. `_gunun_bolgesi`) geride kalmış bölüm olmaz; çekme yapsaydık
	# aradaki bölümleri atlatırdı.
	SaveBus.set_value("hikaye_ilerleme", okundu + 1)
	SaveBus.set_value("hikaye_gun", day)
	show_story(okundu)


## Etkin bölgenin ilk bölümünün genel sırası.
func _bolge_ilk_bolum() -> int:
	for i in STORY.size():
		if int((STORY[i] as Dictionary).get("bolge", 0)) >= bolge:
			return i
	return 0

## QA: açık hikâye panelini kapat.
##
## NEDEN VAR: görsel regresyon referansı menüyü geçtikten SONRA hikâye
## panelinde ("BÖLÜM 1 — KÖŞEDEKİ DÜKKÂN") takılıyordu. Panel dokunuş beklediği
## için yakalama oynanışı değil modalı ölçüyordu. `tools/qa/shoot.gd` bu yöntemi
## YÖNTEM VARLIĞINA göre arayıp çağırır; normal oyunda hiçbir yerden çağrılmaz.
func qa_dismiss() -> void:
	if _story_layer:
		_story_layer.queue_free()
		_story_layer = null


func show_story(ch: int) -> void:
	if ch < 0 or ch >= STORY.size():
		return
	if _story_layer:
		_story_layer.queue_free()
	_story_layer = CanvasLayer.new()
	_story_layer.layer = 22
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.03, 0.02, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_story_layer.add_child(dim)
	var panel := Panel.new()
	panel.size = Vector2(600, 520)
	panel.position = Vector2(60, 340)
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.16, 0.11, 0.08, 0.97)
	ps.set_corner_radius_all(26)
	ps.border_color = Color("#FFC857")
	ps.set_border_width_all(3)
	panel.add_theme_stylebox_override("panel", ps)
	_story_layer.add_child(panel)
	var font: Font = null
	if ResourceLoader.exists("res://assets/fonts/baloo2/Baloo2[wght].ttf"):
		font = load("res://assets/fonts/baloo2/Baloo2[wght].ttf")
	var title := Label.new()
	title.text = tr("MKT_CHAPTER") % [ch + 1, tr(String(STORY[ch]["t"]))]
	title.size = Vector2(600, 54)
	title.position = Vector2(0, 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	title.add_theme_color_override("font_color", Color("#FFE2A8"))
	panel.add_child(title)
	var lines: Array = STORY[ch]["l"]
	for k in lines.size():
		var lb := Label.new()
		# SIRA KRİTİK: `set_size()` değeri `get_combined_minimum_size()` ile alttan
		# kırpar; autowrap KAPALIYKEN bir `Label`ın en küçük genişliği metnin TEK
		# SATIRLIK genişliğidir. `size` önce yazılırsa uzun metin kutuyu BÜYÜTÜR ve
		# sonradan autowrap açmak boyutu geri KÜÇÜLTMEZ. (Ölçüldü 2026-08-31,
		# night-hunt Fransızca yükseliş kartı: istenen 268 px, gerçek 346 px —
		# metin kartın dışına taşıyordu. Yalnız o dilde görünen bir kusurdu.)
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
		lb.text = tr(String(lines[k]))
		lb.size = Vector2(540, 96)
		lb.position = Vector2(30, 96 + k * 100)
		lb.add_theme_color_override("font_color", Color("#FFF2D8") if k % 2 == 0 else Color("#C9E8A8"))
		panel.add_child(lb)
	var btn := Button.new()
	btn.text = tr("MKT_STORY_NEXT")
	btn.position = Vector2(190, 436)
	btn.custom_minimum_size = Vector2(220, 56)
	btn.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	btn.add_theme_color_override("font_color", Color("#10141F"))
	# KİTE BAĞLANDI: eskiden normal/hover/pressed AYNI StyleBox'tı — yani düğmeye
	# basınca hiçbir şey olmuyordu, dokunma karşılıksızdı. Kit gövde dudağını yutarak
	# fiziksel bir oturma hissi verir ve menüdeki düğmelerle aynı dili konuşur.
	UiKit.apply_button(btn, Color("#FFC857"), "primary", font, 26)
	btn.pressed.connect(func() -> void:
		_story_layer.queue_free()
		_story_layer = null)
	panel.add_child(btn)
	add_child(_story_layer)
	_play(2, 1.2)

## Sandık kapasitesi ve yenileme ritmi. Benzetimle seçildi (bkz. GDD §4b):
## hedef, 46 kullanılabilir hücreyi %75-80 dolu tutacak arz.
const GEN_MAX := 12       # sandık: aynı anda en çok şarj
const GEN_REGEN := 30.0   # sandık: saniyede bir şarj biriktirme süresi


## SANDIK HAKKI GÜNE GÖRE BÜYÜR.
##
## NEDEN: "+ SANDIK" düğmesi artık BEDELLİ (sahibinin 2026-08-19 kararı) ve
## bedelsizken oyunun tek sınırsız arz kanalıydı. Bedel koyup hakkı sabit
## bırakmak oyunu bitirilemez yapardı: talep her gün büyüyor (müşteri sayısı
## 4+gün, istenen kademe de yükseliyor) ama arz sabit kalırdı.
##
## Hesap: gün başına müşteri = 4+gün, müşteri başına ortalama ~1,6 kalem.
## Kalem başına ortalama maliyet kademe dağılımına bağlı ve günle artıyor.
## Formül talebin doğrusal bileşenini takip eder; kalan farkı saksı (zaman)
## ve fırın (coin) kapatır — üç kanalın hepsi kullanılsın diye kasten böyle.
func gen_max() -> int:
	return GEN_MAX + 2 * maxi(day - 1, 0)
const PLANTER_MAX := 12   # saksı: aynı anda en çok (3 → 12, aynı gerekçe)
const PLANTER_REGEN := 30.0   # saksı: saniyede bir şarj biriktirme süresi
const KILN_COST := 8      # fırın: parça başına coin

var grid: Array = []          # 25 x {tier:int, node:Node3D} or null
var selected := -1
var score := 0
var moves := 0
var chain := 0                # kombo sayacı — art arda birleşme (eşya zinciri DEĞİL)
var _son_birlesme := -999.0   # sn; kombo penceresi bunun üstünden ölçülür

## KOMBO PENCERESİ: bir sonraki birleşmeyi kasıtlı yapmaya yetecek kadar geniş,
## tesadüfen zincirlenmeyecek kadar dar. Sürükleme yolu eklendiği için oyuncu
## artık iki hamleyi 2,5 saniyede rahatça yapabiliyor.
const KOMBO_PENCERE := 2.5
var best_tier := 0
## Customer service — the Market identity: real characters order real items.
var day := 1
var day_target := 5
var served := 0
var total_coins := 0
var day_done := false
var customers: Array = []     # 3 x {tier:int, node:Node3D}
## ═══════════════════════════════════════════════════════════════════════════
## JENERATÖR KAYDI — ÜÇ MEKANİK, N ÖRNEK
## ═══════════════════════════════════════════════════════════════════════════
##
## Önceki sürümde üç jeneratör üç ayrı değişken çifti (`gen_cell`/`gen_charges`),
## üç ayrı dokunma işlevi ve iki ayrı pip çizicisiydi. Dördüncüyü eklemek
## dördüncü kopyayı gerektiriyordu — bu depoda en pahalıya mal olan kusur
## sınıfı tam olarak budur (bir yeri düzeltip kopyasını unutmak).
##
## Neden N örnek gerekti: `tools/qa/denge.py` taraması (bkz. GDD §4c) aktif
## zincir 3'te SABIRLI oyuncunun turların %38'inde tahtayı tavanda tuttuğunu
## ölçtü. Karşı sınama sebebi gösterdi — "önce en yüksek kademeyi birleştir"
## oynayan biri 3 zincirde sıkışıyor (%38,1), tabandan oynayan sıkışmıyor
## (%3,4); yani tasarım tek bir oyun tarzını zorunlu kılıyordu. Aktif zincir
## 5'te her iki tarz da güvenli (%1,1 / %0,0). Tahta büyütmek ÇÖZMÜYOR: 100
## hücrede bile akt=3 sıkışması %22,4 ve çoraklık kötüleşiyor.
##
## Üç MEKANİK korunuyor (sandık "kaç hakkım kaldı", saksı "beklemeye değer mi",
## fırın "harcamaya değer mi"); çoğalan şey örnek sayısı. Travel Town'da da 82
## jeneratör bir avuç mekanik tipinden türer.
var _jenler: Array = []       # {kimlik, mekanik, yuva, cell, sarj, t}
## Keşif maskesi zincir başına bir tam sayı. Katalog 3'ten 24 zincire çıktı;
## dizi artık SABİT DEĞİL, katalogdan boyutlanır (`_icerik_yukle` sonrası).
var seen: Array = []          # zincir başına keşif maskesi -> albüm
var _album: CanvasLayer
var _booting := true
var _glow: ScreenGlow
var _shell: GameShell
var _resto_root: Node3D    # restoration layer — the shop blooms with the days
const RESTO_DAYS := [2, 3, 5, 7, 10, 12, 14, 17, 20, 23, 26, 30]   # 12 kademe — 6+ dükkân DIŞI
var _cam: Camera3D
var _ring: MeshInstance3D
var _audio: Array = []
var _music: AudioStreamPlayer
var _track := "res://assets/audio/music/market_theme.ogg"

## ═══════════════════════════════════════════════════════════════════════════
## MÜZİK SEÇİMİ — ÖNCE OLAY, SONRA BÖLGE
## ═══════════════════════════════════════════════════════════════════════════
##
## Pazar günü her bölgede kendi parçasını çalar: olay bölgeden ÖNCE gelir,
## çünkü pazar günü ayrıcalıklı bir andır ve o ayrıcalık bölgeye göre
## değişmemeli. Normal günlerde bölgenin kendi parçası çalar.
##
## Fırın ve Deniz bölgelerinin henüz kendi parçası yok; ana temaya düşerler.
## Bilinçli boşluk — sahte çeşitlilik üretmektense eksiği görünür bırakmak
## doğru (`bolge_muzik_check.gd` bunu sayıyor).
func _pick_music() -> void:
	if _is_event_day():
		_track = "res://assets/audio/music/market_sunday.ogg"
		return
	var m := _bolge_muzigi()
	_track = m if m != "" else "res://assets/audio/music/market_theme.ogg"


## Etkin bölgenin müzik yolu; tanımsızsa boş.
func _bolge_muzigi() -> String:
	if _bolgeler.is_empty() or bolge < 0 or bolge >= _bolgeler.size():
		return ""
	var y := String((_bolgeler[bolge] as Dictionary).get("muzik", ""))
	return y if y != "" and ResourceLoader.exists(y) else ""

func _ready() -> void:
	# ── SİMGE YEDEĞİ ────────────────────────────────────────────────────
	# Android 15+ renkli emoji yazı tipini Godot çizemiyor; simgeler
	# ekranda SESSİZCE kayboluyor. Pakete konan tek-renk simge yüzü her
	# yazı tipine yedek olarak bağlanır. (bkz. simge_yedegi.gd)
	SIMGE_YEDEGI.kur()
	# ── PALETİ KİTE BAĞLA ───────────────────────────────────────────────
	# `UiKit.apply_button` ikincil düğmeyi MOR sabitlerle çiziyordu
	# (ton ≈253°, yazı #EDE7FF) ve o sabitler PAYLAŞILAN kitin içindeydi.
	# Ölçülen "tek karede üç ton ailesi" bulgusunun üçüncü ailesi buydu:
	# tahta 180° turkuaz · dükkân 30° amber · menü 240° mor.
	# Palet bağlanınca kit nötr rampadan besleniyor; bağlanmazsa eski
	# davranış sürer (geriye dönük uyumlu).
	UiKit.palet = load("res://assets/palet.tres")
	UiKit.tipografi = load("res://assets/tipografi.tres")
	Hareket.etkin = load("res://assets/hareket.tres")
	# ── PALET RAMPASI ŞİMDİLİK KAPALI (0.0) — ÖLÇÜMLE ───────────────────
	# Rampa 14 ayrı CC0 paketini tek palete sokmak için eklendi ama
	# bibo-market'te FİGÜR-ZEMİN ile ÇATIŞIYOR. Ölçüldü (figureground.py):
	#     karışım 0,00 → en düşük 3,67:1 · 16/16 geçti
	#     karışım 0,10 → en düşük 3,13:1 · 16/16 (pay yalnız 0,13)
	#     karışım 0,18 → en düşük 2,59:1 · 7/16 DÜŞTÜ
	#     karışım 0,30 → en düşük 1,82:1 · 10/16 DÜŞTÜ
	#
	# Sebep yapısal: bu oyunun figür-zemin ayrımı TON KARŞITLIĞINA dayanıyor
	# (tahta ~193°, eşyalar ~20-40° — `_build_board`da ölçümle seçilmiş).
	# Tek aileli rampa her şeyi aynı tona çekince o karşıtlık siliniyor.
	#
	# Doğru çözüm rampayı kapatmak değil, TON KORUYAN bir sürüm yazmak:
	# yeniden eşleme AİLE İÇİNDE kalmalı (shade/tint normalizasyonu), tonu
	# değiştirmemeli. O yazılana kadar katman kapalı duruyor — altyapı hazır.
	STYLIZE.rampa_kur(load("res://assets/palet_rampa.png"), 0.0)
	# Kontur altyapısı hazır, KAPALI. Gündüz dönüşümü yapılırsa açılır.
	STYLIZE.kontur_kur(0.0)
	add_to_group("world")
	_glow = ScreenGlow.attach(self)
	SaveBus.configure("bibo_market", {"best_tier": 0, "day": 1, "total_coins": 0,
		"seen_0": 0, "seen_1": 0, "seen_2": 0})
	_shell = GameShell.attach(self, {
		"title": "BIBO MARKET",
		# Dükkân oyunu: tabela + raf düzeni (bkz. game_shell `_build_menu_vitrin`).
		"menu_layout": "vitrin",
		"subtitle": "MKT_SUB",
		"accent": Color("#FFC857"),
		"font": "res://assets/fonts/baloo2/Baloo2[wght].ttf",
		"pause_on_menu": true,
		"on_play": func() -> void:
			# HİKÂYE ARTIK BURADA AÇILMIYOR — bkz. `_merge()` sonundaki not.
			if _hud:
				_hud.visible = true,
		"on_restart": func() -> void:
			get_tree().reload_current_scene(),
		"extra_buttons": [
			{ "label": "MKT_ALBUM_BTN", "cb": func() -> void:
				show_album() },
		],
		"stats": func() -> String:
			var found := 0
			for c in seen.size():
				for t in CHAIN_LEN:
					if (int(seen[c]) & (1 << t)) != 0:
						found += 1
			# ── PAYDA SABİT YAZILMAZ ──────────────────────────────────────
			# `MKT_STATS` beş dilde "keşif %d/30" diyordu. 30, katalog ÜÇ
			# zincirken doğruydu; katalog 24 zincir × 10 kademe = 240 ürüne
			# çıkınca ekran "keşif 5/30" yazmaya başladı — oyuncuya hem
			# yanlış hem kırık görünen bir sayı. Satır 186'daki künye
			# "katalog büyüdüğünde albüm ve keşif maskesi kendiliğinden
			# büyür" diyor; büyümeyen tek şey GÖSTERİMDİ.
			# Payda artık maskeden hesaplanıyor, bir daha bayatlayamaz.
			var toplam := seen.size() * CHAIN_LEN
			return tr("MKT_STATS") % [day, total_coins, found, toplam],
		"menu_music": "res://assets/audio/music/market_menu.ogg",
		# 2026-11-08: hem MacLeod (CC-BY) hem CC0 bölge parçaları ÖZGÜN
		# parçalarla değiştirildi (`tools/assets/muzik.py`, bibo-market
		# ailesi: 10 parça). Artık atıf zorunluluğu YOK; sevk edilmeyen
		# eseri kredilemek yanlış beyan olacağı için eski metin kaldırıldı.
		"credits_extra": tr("SHELL_CR_MUSIC_OWN"),
	})
	_icerik_yukle()
	eko = EKONOMI.new(SaveBus, "mkt_")
	_gorev_yukle()
	_bolge_yukle()
	_hikaye_yukle()
	grid.resize(SIZE * SIZE)
	_build_environment()
	_build_board()
	_build_cozy()
	_apply_restoration(false)
	_build_camera()
	_setup_audio()
	best_tier = int(SaveBus.get_value("best_tier", 0))
	day = int(SaveBus.get_value("day", 1))
	total_coins = int(SaveBus.get_value("total_coins", 0))
	day_target = 4 + day
	# HUD MENÜDE SUSAR — dash ve tumble'ın kuralı burada da eksikti. Emülatörde
	# ölçüldü: ana menü açıkken "⚡", "WALK", "+ SANDIK" ve "ALBÜM" tuşları kartın
	# çevresinde okunur biçimde duruyordu. Perde dokunmayı kesiyor, yani kusur
	# görsel; ama oyuncuya "menüdeyim ama oyun da açık" hissi veriyor.
	_hud = HudMarket.new()
	add_child(_hud)
	_hud.visible = false
	for i in 3:
		_spawn_customer(i)

	seen.resize(maxi(3, _zincir_sayisi()))
	for c in seen.size():
		seen[c] = int(SaveBus.get_value("seen_%d" % c, 0))
	# ── SIRA: ÖNCE JENERATÖR, SONRA EŞYA ──────────────────────────────────
	# Jeneratörler açılış eşyalarından SONRA kuruluyordu; eşyalar beşli zar
	# desenindeki tercih hücrelerini kapınca jeneratör en yakın boşa kayıyor
	# ve iki koşu iki farklı yerleşim üretiyordu. Jeneratör tahtanın sabit
	# mobilyasıdır, eşya gelip geçicidir — önce sabit olan konur.
	_jenler_kur()

	# ── AÇILIŞ TAHTASI — HÜCRE SAYISIYLA ÖLÇEKLENİR ───────────────────────
	# Sabit 6 idi ve 25 hücrede %24 doluluk demekti. Tahta 49 hücreye çıkınca
	# aynı 6 eşya %12'ye düştü: ekran görüntüsünde tahta çorak görünüyordu ve
	# oyunun ilk izlenimi "burada bir şey yok" oluyordu. Benzetimdeki denge
	# doluluğu %40 üstü; açılış onun biraz altında, geri dönülen tahta hissi
	# için. Jeneratör hücreleri zaten dolu olduğundan kullanılır alan üzerinden.
	var acilis: int = int(round(float(grid.size() - _jenler.size()) * 0.25))
	for i in maxi(acilis, 6):
		spawn_new()
	# HAMLE SAYACI SIFIRLANIR — HUD'DA GÖRÜLEN KUSUR.
	#
	# `spawn_new()` her çağrıda `moves += 1` yapıyor. Açılışta altı kez
	# çağrıldığı için oyuncu ekrana daha DOKUNMADAN HUD'da "HAMLE 6" yazıyordu.
	# Sayaç oyuncunun yaptığı işi anlatmalı; oyunun kendi kurulumunu değil.
	moves = 0
	_booting = false
	_shell.show_menu()
	print("[BiboMarket] board ready — items=%d day=%d customers=%d" % [_count_items(), day, customers.size()])
	# ── EFEKT GÖLGELENDİRİCİLERİNİ MENÜDE DERLET ──────────────────────────
	# Flaş/halka/parçacık malzemeleri ilk kullanımda derleniyor ve her
	# derleme kareyi ~75-130 ms donduruyor. Burada yapılınca oyuncu
	# oynarken görmüyor. (Künye: `FxLibrary.isit`.)
	# EN SONDA: sahne tam kurulmadan çağrılırsa geçici nesneler sahne
	# geçişlerine karışıyor — bibo-market'te ölçüldü ve test düştü.
	VFX_FX.isit(self, Vector3(0.0, -2.0, -6.0))

func _build_environment() -> void:
	# ── IŞIK SÖZLEŞMESİ (2026-10-22) ────────────────────────────────────
	# Enerji ve eğri artık `assets/isik.tres`ten gelir; renk ve açı sahnenin.
	# Önceki değerler (güneş 0,65 / ambient 0,55) güneş/ambient oranını 1,18'e
	# düşürüyordu ve sahne düzleşiyordu — dört 3B oyunun dördü farklı orandaydı
	# (0,59–1,10 etkin aydınlık). Sözleşme oranı 1,8–3,2 bandına bağlar.
	# TAHTA RENGİNE DOKUNULMAZ: #3F5A63 ölçülmüş bir karardır (bkz. _build_board).
	var _isik: Resource = load("res://assets/isik.tres")
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58.0, -28.0, 0.0)
	sun.light_energy = 0.65
	sun.light_color = Color("#FFF3E0")
	if _isik != null:
		_isik.uygula_gunes(sun)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 25.0
	add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	# ARKA PLAN DÜZ RENKTİ → GÖKYÜZÜ YOK. Ölçülen karede tezgâhın çevresi bomboş beyaz
	# bir hiçlikti (piksellerin %39.6'sı patlamış) ve sahne havada asılı duruyordu.
	# Prosedürel gök hem derinlik hem de ortam rengi verir.
	var sky := Sky.new()
	var proc := ProceduralSkyMaterial.new()
	proc.sky_top_color = Color("#5EA8D8")
	proc.sky_horizon_color = Color("#E8D2A8")
	proc.ground_horizon_color = Color("#C9A878")
	proc.ground_bottom_color = Color("#8E7A58")
	sky.sky_material = proc
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#D8CFC0")
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.08
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.1
	if _isik != null:
		_isik.uygula_ortam(env)       # yoğunluk ve eğriyi sözleşme belirler
	# uzak zemin göğe erisin; tezgâh havada asılı kalmasın
	env.fog_enabled = true
	env.fog_light_color = Color("#DCC8A4")
	env.fog_density = 0.0045
	ArtDirector.grade(env, 0.54)
	ArtDirector.key(sun, 1.20)
	# ── `key()` YEREL GÖLGE AYARINI EZİYOR — YARISI ZATEN BİLİNİYORMUŞ ────
	# `ArtDirector.key()` içinde `shadow_enabled = true` ve
	# `directional_shadow_max_distance = SHADOW_DIST_DESKTOP (130)` var, yani
	# 1013'te yazılan 25,0 siliniyor. Kod bunu BİLİYORDU: aşağıdaki 30,0
	# satırı tam da o yüzden `key()`'den SONRA duruyor.
	# Eksik olan gölge KİPİYDİ. `ArtDirector.key_mobile()` kipi ORTHOGONAL'a
	# çeker ve bibo-market onu çağırmayan TEK ArtDirector kullanıcısıydı
	# (bibo-dash ve bibo-tumble çağırıyor) — desen taramasıyla bulundu.
	#
	# UYARI: bu bloğun sırası önemli. `shadow_enabled` ile oynayan bir
	# denemeyi `key()`'den ÖNCE yazmak hiçbir şey yapmaz; bu tuzağa bir kez
	# düşüldü ve "gölge çizimi hiç etkilemiyor" gibi yanlış bir sonuç verdi.
	ArtDirector.key_mobile(sun)
	sun.directional_shadow_max_distance = 30.0
	ArtDirector.fill_light(self)
	# ── OYUN ALANI ANAHTAR IŞIĞI ────────────────────────────────────────────
	#
	# NEDEN AYRI BİR IŞIK: figür–zemin ölçümü tahtadaki eşyaların albedolarının
	# yalnız 0.31–0.58 katı parlaklıkta çizildiğini gösterdi. Yani oyun alanı
	# yetersiz aydınlıktı ve bu iki şeyi birden bozuyordu:
	#   · Kontrast: WCAG oranında pay ve paydaya sabit 0.05 eklenir. Her ikisini
	#     birden KARARTMAK oranı 1'e iter, AYDINLATMAK ise açar. Yani karanlık
	#     bir oyun alanı, palet ne olursa olsun okunurluğu düşürür.
	#   · Görünüş: ticari birleştirme oyunları parlak ve neşelidir; bizim kare
	#     çamurlu duruyordu.
	#
	# NEDEN ALBEDO İLE DEĞİL IŞIKLA: dokulu modellerde `albedo_color` bir
	# ÇARPANDIR ve beyazın üstüne çıkamaz — motor kırpar. Ölçüldü: çarpanı
	# 1.46'dan 2.26'ya çıkarmak ekranda %1 değişim yaptı. Dolayısıyla hazır
	# varlıkları aydınlatmanın TEK yolu sahnenin ışığıdır.
	#
	# NEDEN YÜKSEKTE: y=9'da merkeze uzaklık 9.0, en uzak köşeye 9.9 — yalnız
	# %10 fark. Alçak bir ışık, kaldırdığımız "ışık havuzu" kusurunu bu kez
	# gerçek ışıkla geri getirirdi.
	# ── YÜKSEKLİK TAHTADAN TÜRETİLİR (2026-09-28) ─────────────────────────
	# y=9 sabit yazılıydı ve yukarıdaki "%10 fark" hesabı 5×5 tahta içindi:
	# yarım köşegen 3,2·√2 = 4,53 → köşe uzaklığı 10,1, merkez 9,0.
	# Tahta 7×7'ye çıkınca yarım köşegen 4,8·√2 = 6,79 oldu; köşe uzaklığı
	# 11,3, yani fark %25 ve ters-kareyle köşe **%37 sönük**.
	# `tools/qa/figureground.py` bunu doğrudan gördü: "ışık çarpanı figürler
	# arasında 3 kattan fazla değişiyor — sorun palette değil AYDINLATMADA",
	# 16 figürün 5'i 3:1 eşiğinin altında.
	#
	# Fark %10'un altında kalsın istiyorsak: h² + d² ≤ 1,21h² → h ≥ d/0,458.
	# Enerji uzaklığın karesiyle azaldığı için aynı oranda yükseltilir.
	var _yari := float(SIZE - 1) * 0.5 * CELL * sqrt(2.0)
	var _h := maxf(9.0, _yari / 0.458)
	var tezgah_isik := OmniLight3D.new()
	tezgah_isik.position = Vector3(0.0, _h, -0.4)
	tezgah_isik.omni_range = 26.0 * (_h / 9.0)
	tezgah_isik.light_energy = 1.5 * pow(_h / 9.0, 2.0)
	tezgah_isik.light_color = Color("#FFF6E6")
	tezgah_isik.shadow_enabled = false   # ikinci gölge takımı hem pahalı hem kirli
	add_child(tezgah_isik)
	we.environment = env
	add_child(we)

## DEĞER YAPISI — `addons/umuty_engine/scripts/value_scale.gd`.
## `class_name` yerine `preload`: yeni bir global sınıf ancak proje yeniden içe
## aktarıldıktan sonra çözülür; `preload` derleme anında bağlanır.
const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")
const FRAME_GRADE := preload("res://addons/umuty_engine/scripts/frame_grade.gd")
## REKLAM YERLEŞİMİ — sıklık sınırı ad_bus.gd içinde.
const AD_BUS := preload("res://addons/umuty_engine/scripts/ad_bus.gd")
## YÜZEY KİTİ — yordamsal normal harita + pürüzlülük değişimi + kenar ışığı.
## Değer yapısı ve kadraj düzeldikten sonra kalan tek büyük eksik buydu: yakın
## planda her yüzey hâlâ TEK RENK ve DÜZDÜ, yani ışığa tepki vermiyordu.
const SURFACE := preload("res://addons/umuty_engine/scripts/surface_kit.gd")
## ANİMASYON ZANAATI — dükkâncı ve müşteriler tamamen HAREKETSİZDİ.
## Birleştirme oyununda kamera sabit ve tahta durgun; sahnedeki tek canlılık
## kaynağı karakterler. Nefes alan bir figür, hareketsiz olandan tümüyle
## farklı okunur ve maliyeti sıfıra yakındır.
const ANIM_KIT := preload("res://addons/umuty_engine/scripts/anim_kit.gd")
## GERÇEK MODELLENMİŞ KARAKTER — dükkâncı ve müşteriler için.
## 44 modüler parça karıştırılarak her müşteri farklı çıkıyor.
const USE_HUMAN := true
const HUMAN_RIG := preload("res://scripts/systems/human_rig.gd")
var _anims: Array = []
## STİLİZE YÜZEY — düz Lambert yerine basamaklı ışık + soğuk gölge + kenar ışığı.
## Ucuz görünmenin kaynağı renk değil YÜZEY MODELİ; bkz. shaders/stylized_surface.
const STYLIZE := preload("res://addons/umuty_engine/scripts/stylize.gd")


func _build_board() -> void:
	# warm counter under the board
	var counter := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(SIZE * CELL + 1.2, 0.5, SIZE * CELL + 1.2)
	counter.mesh = cm
	counter.position = Vector3(0.0, -0.3, 0.0)
	var cmat := StandardMaterial3D.new()
	# TEZGÂH ÇERÇEVESİ ZEMİN BANDINA İNER: tahtayı çevreleyen yüzey ondan koyu
	# olmalı, yoksa oyun alanı çerçeveye karışır ve kadraj dağılır.
	cmat.albedo_color = Color("#4A5238")
	VS.apply(cmat, VS.Band.ZEMIN, 0.62)
	SURFACE.apply(cmat, "cizik", 4.0, 0.0)   # ahşap damarı: yönlü uzun izler
	counter.set_surface_override_material(0, cmat)
	add_child(counter)
	# ── KAROLAR TEK ÇİZİM ÇAĞRISINDA ──────────────────────────────────────
	# 49 karo 49 ayrı `MeshInstance3D` idi; gölge geçişiyle birlikte ~98 çizim
	# çağrısı, yalnız boş zemin için. `perf.py` bibo-market'i 498 çizimde
	# ölçüyor (bütçe 200, `docs/STUDYO_STANDARDI.md` §5).
	#
	# Dönüştürme ancak karolar ÖZDEŞ olduğu için mümkün: dama deseni ve ışık
	# havuzu 2026-08-18'de ölçümle kaldırılmıştı (aşağıdaki gerekçeler), yani
	# bugün hepsi aynı ağ ve aynı malzeme. Hücreye bağlı bir salınım yeniden
	# denenirse MultiMesh'in `use_colors`'ı gerekir — `dama` değişkeni o yüzden
	# hâlâ duruyor.
	for i in SIZE * SIZE:
		var t := MeshInstance3D.new()
		var tm := BoxMesh.new()
		tm.size = Vector3(CELL - 0.12, 0.12, CELL - 0.12)
		t.mesh = tm
		t.position = _cell_pos(i)
		var mat := StandardMaterial3D.new()
		# TAHTA GÖZLERİ — BU PROJENİN EN AĞIR GÖRSEL HATASI BURADAYDI.
		# Eski albedo `#EADFC8` (parlaklık 0.87) idi; üzerinde duran eşyaların
		# parlaklığı 0.45–0.70. Yani oyunun KAHRAMANI zemininden DAHA KOYUYDU.
		# Göz her zaman en açık ve en doygun alana gider — oyuncunun bakması
		# gereken eşya, boş tahtanın altında kalıyordu. Ölçüm bunu dört ayrı
		# göstergeden birden söylüyordu: patlama 0.435, ton_araligi 0.000,
		# vurgu_isik 0.000, gölge_orani 0.015.
		# Tahta artık OYUN bandında (0.22–0.42): sakin, orta-koyu, düşük doygun.
		# IŞIK HAVUZU KALDIRILDI — ÖLÇÜMLE. (2026-08-18)
		#
		# Buraya bir "ışık havuzu" konmuştu: tahtanın ortası açık, kenarları
		# koyu. Amacı doğruydu (histogramın parlak bandını doldurmak) ama
		# BEDELİ ölçülmemişti. `tools/qa/figureground.py` ölçtü:
		#
		#   AYNI eşya (albedo 0.456) bir hücrede ekranda 0.108, başka hücrede
		#   0.064 parlaklıkla çiziliyordu. Işık çarpanı 0.14× ile 1.31× arası —
		#   YANİ 9,4 KAT. Dokuz eşyanın dokuzu da 3:1 eşiğinin altındaydı,
		#   ortanca 1.11:1. Pratikte eşyalar tahtadan ayırt edilemiyordu.
		#
		# Kök sebep: havuz OYUN YÜZEYİNİN ÜSTÜNDEYDİ. Oyun yüzeyi eşyanın
		# ölçüldüğü referanstır; referans hücreden hücreye 9 kat değişirse
		# eşyanın okunurluğu artık eşyanın kendi rengiyle ilgili olmaktan
		# çıkar, hangi hücreye düştüğüyle ilgili hâle gelir. Bu bir kumar.
		#
		# Doğru yer: kadrajın parlak ucunu KAHRAMAN doldurur — bu zaten
		# `value_scale.gd`'nin kendi kuralı. Tonal aralık oyun alanından değil
		# ÇEVREDEN (fon, ön plan propları, vinyet) gelmeli.
		#
		# DAMA DESENİ DE KALDIRILDI — ÖLÇÜMLE.
		#
		# Havuz kaldırıldıktan sonra kalan tek başarısız iki eşya, tam olarak
		# damanın AÇIK karelerinde duran ikisiydi (2.34:1 ve 2.84:1; koyu
		# karedekiler 3.07 ve 3.51). Yani dama, kontrastı hücreye göre kumar
		# hâline getiren şeyin küçük ölçekli kalıntısıydı.
		#
		# Hücre ayrımı için damaya gerek yok: karolar zaten CELL-0.12 boyutunda
		# kesiliyor ve aralarındaki koyu DERZ BOŞLUĞU ayrımı veriyor. Derz
		# ayrımı bedava — eşyanın altındaki yüzeyin değerini hiç değiştirmiyor.
		var dama := 0.0
		# TON: ZEYTİN YEŞİLİNDEN DERİN ÇAM-MAVİSİNE (2026-08-18). İki ölçülebilir
		# sebep, ikisi de aynı yönü gösteriyor:
		#
		# 1) TON AYRIMI. Eski #6E7A4E'nin tonu ~75°, eşyalarınki (meyve, çiçek,
		#    zanaat) ~20–40°. Aradaki 45°, kodun iddia ettiği "tamamlayıcı
		#    renk" DEĞİL — ikisi de aynı sıcak-toprak ailesinde. Yeni ton ~193°,
		#    yani eşyaların gerçek karşıtı. Ayrım artık hem değerde hem tonda.
		#
		# 2) PARLAKLIK. İnsan gözü yeşile en duyarlıdır: doğrusal parlaklıkta
		#    yeşil kanalın ağırlığı 0.7152, mavininki 0.0722. Aynı HSV değerinde
		#    duran yeşil bir yüzey, mavi-yeşil bir yüzeyden KAT KAT parlak
		#    ölçülür. Tahta değer bandının zaten TABANINDAYDI (v=0.22) — daha
		#    fazla koyultmak bandın dışına çıkmak olurdu. Tonu kaydırmak aynı
		#    kazancı band içinde kalarak verir.
		# ── GÜNDÜZ DÖNÜŞÜMÜ DENENDİ VE GERİ ALINDI (2026-10-22) ──────────
		# Sahibi "kökten yeniden" dedi; denendi ve ÖLÇÜLDÜ. Üç adım:
		#   1. tahta #3F5A63 → #CFE0E4 .......... tahta koyu %11→%8, yetmedi
		#      (albedo 0,89 ekranda 0,38; pozlama 0,54 ve ambient tavanı eziyor)
		#   2. + ArtDirector kelepçeleri kalktı .. TAHTA koyu %1 / açık %45  ✓
		#      ama figür-zemin 9/16 eşiğin ALTINA düştü
		#   3. + value_scale gündüz bandı ....... tahta BEYAZA PATLADI,
		#      16/16 düştü — çünkü eşya renkleri `value_scale`den değil
		#      ÜRÜN KATALOĞUNDAN geliyor (240 ürün); bant yalnız zemini çevirdi.
		#
		# Yön doğru ama eksik parça büyük: aydınlık zeminde okunurluk
		# parlaklıkla değil DOYGUNLUK + KONTUR ile taşınır, ve bunun için
		# 24 zincirin 240 ürününün değer/doygunluğu TERSİNE tasarlanmalı.
		# Altyapı hazır bırakıldı: kontur geçişi (`kontur.gdshader`),
		# oyun başına ambient tavanı (`ArtDirector.ambient_tavan`),
		# gündüz bandı (`ValueScale.kip = "gunduz"`). Üçü de VARSAYILAN KAPALI.
		mat.albedo_color = Color("#3F5A63")
		# BAND İÇİNDE ALT UÇ: tahta sakin ve orta-koyu kalmalı. En sık yapılan
		# hata burayı açmaktır; o an kahraman kaybolur.
		# BAND TABANINA İNDİ — HESAPLA. Ölçülen figür albedo parlaklığı 0.457,
		# tahta 0.272 idi; WCAG doğrusal karşılığı 2.3:1, eşik 3.0:1. Eşiği
		# tutturmak için ya figür ~%16 açılacak ya tahta ~%25 koyulacak. İkisi
		# birden yapıldı, böylece hiçbiri kendi bandının dışına taşmıyor.
		# DAMA KALKINCA TABAN DÜŞTÜ: eski koyu kareler t=0.06'daydı, dama
		# sıfırlanınca hepsi t=0.12'ye ÇIKTI ve o kareler üstündeki eşyalar
		# kontrast kaybetti (başarısız sayısı 2'den 4'e). Ortalama değil ALT
		# değer korunmalı — tahta artık bandın tabanında.
		## ── TAHTA BAND TABANINDAN ÇIKARILDI — ÖNCEKİ KARAR BOZUK BİR
		## ÖLÇÜME DAYANIYORDU (2026-10-02) ──────────────────────────────
		##
		## Yukarıdaki gerekçe ("WCAG 2,3:1, eşik 3:1, tahta %25 koyulaştırıldı")
		## `figureground.py`'nin O ZAMANKİ hâline dayanıyor. O araçta iki kusur
		## vardı ve ikisi de kontrastı OLDUĞUNDAN KÖTÜ gösteriyordu:
		##   1. `_tek_gizle()` figürün KÖKÜNÜ gizliyordu; temas gölgesi diski
		##      eşyanın ÇOCUĞU olduğu ve Godot'ta görünürlük HİYERARŞİK olduğu
		##      için `qa_zemin` kaçamağı hiç çalışmıyordu. İkinci geçişte disk
		##      de kayboluyor, araç o piksellerde TAHTAYI TAHTAYLA kıyaslıyordu.
		##   2. Albedo gama-kodlu, ekran parlaklığı doğrusal okunuyordu.
		##
		## İkisi onarıldıktan sonra AYNI SANATLA ölçüm: en düşük kontrast
		## 2,83 → **5,60:1**, ortanca 3,72 → **10,74:1**, eşik altı 1/16 → 0/16.
		## Yani tahta, VAR OLMAYAN bir kusuru düzeltmek için karartılmış.
		##
		## YENİ DEĞER ÖLÇÜLEREK SEÇİLDİ (onarılmış araç, 7×7 tahta, gün 1 —
		## en kötü hâl, çünkü T1 eşyalar bandın en sönük ucunda):
		##     t      eşik altı   en düşük kontrast   tahta ekran L
		##     0,00      0/16           5,60             0,0231
		##     0,35      0/16           4,09             0,0549
		##     0,42      0/16           3,67             0,0600   ← seçildi
		##     0,48      0/16           3,32             0,0694
		##     0,55      2/16           2,95             0,0814
		## 0,42: tahta 2,6 kat parlak, eşiğin %22 üstünde pay kalıyor.
		## 0,48 reddedildi — yalnız %10 pay; tahta günlere göre değişiyor.
		## 0,55 reddedildi — kapıyı geçmiyor.
		VS.apply(mat, VS.Band.OYUN, clampf(0.42 + dama, 0.0, 1.0))
		# NOT: `dama` sıfır; ifade, ileride hücreye bağlı bir salınım denenirse
		# ölçümün nereye bakacağını göstersin diye duruyor.
		mat.roughness = 0.84
		# GRANİT DOKUSU SEYRELTİLDİ: 1.9 ölçekte desen, ürün detayıyla AYNI
		# uzamsal frekanstaydı ve kamuflaj yapıyordu — göz ikisini tek doku
		# olarak birleştiriyor. Ölçek küçülünce desen büyür, frekansı düşer;
		# yüzey hâlâ seramik gibi okur ama artık ürünle yarışmaz.
		SURFACE.apply(mat, "granit", 0.85, 0.0)
		# ── KABARTMA GÜCÜ 0,5 → 0,15 (figür–zemin ölçümüyle) ──────────────
		# Granit kiti albedo'yu değil NORMAL ve PÜRÜZLÜLÜK haritasını
		# değiştirir; yani ışığın karodan karoya nasıl yansıdığını. Ölçüm
		# bunun okunurluğu bozduğunu gösterdi: `figureground.py` eşiği
		# geçemeyen figür sayısı kabartma gücüne göre
		#   0,50 → 5/16 · 0,30 → 4/16 · 0,15 → 2/16 · 0,00 → 2/16
		# Yani 0,15, dokuyu TAMAMEN atmakla aynı okunurluğu veriyor ama
		# yüzey karakterini koruyor. Kod zaten bu sınıfı biliyordu
		# ("desen ürün detayıyla aynı frekansta, kamuflaj yapıyor") ama
		# ölçeği seyreltmekle yetinmişti; asıl değişken kabartma gücüymüş.
		mat.normal_scale = 0.15
		t.set_surface_override_material(0, mat)
		# ── KARO GÖLGE ÇİZDİRMEZ ──────────────────────────────────────────
		# Karo zeminin kendisi: 0,12 birim kalınlığında ve yatay. Düşürdüğü
		# gölge komşu karonun üstüne denk gelir ve kadrajda GÖRÜNMEZ, ama
		# gölge geçişinde 49 ayrı çizim çağrısı eder. `tools/qa/cizim.py`
		# ölçtü: gölge geçişi 473 çağrının 193'ü.
		t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(t)
	# selection ring
	_ring = MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.55
	rm.outer_radius = 0.7
	_ring.mesh = rm
	var rmat := StandardMaterial3D.new()
	# SEÇİM HALKASI TEK VURGU ÖĞESİDİR: karenin en parlak yeri burası olmalı ki
	# oyuncu neyi seçtiğini bir bakışta görsün.
	rmat.albedo_color = Color("#FF6B57")
	VS.apply(rmat, VS.Band.VURGU, 0.55)
	rmat.emission_energy_multiplier = 1.4
	_ring.set_surface_override_material(0, rmat)
	_ring.visible = false
	add_child(_ring)
	# warm shop-wall backdrop behind the customer row — characters pop against it
	var wall := MeshInstance3D.new()
	var wm := BoxMesh.new()
	wm.size = Vector3(13.0, 4.6, 0.4)
	wall.mesh = wm
	wall.position = Vector3(0.0, 2.3, -8.2)
	var wmat := StandardMaterial3D.new()
	# ARKA DUVAR KARENİN SİYAH UCUNU DOLDURUR. Bu band boş kaldığında görüntü
	# "sisli" görünür; altı oyunda da eksik olan tam olarak buydu.
	wmat.albedo_color = Color("#D98B5F")
	VS.apply(wmat, VS.Band.ZEMIN, 0.45)
	SURFACE.apply(wmat, "puruz", 6.0, 0.0)   # sıva dokusu
	wall.set_surface_override_material(0, wmat)
	add_child(wall)
	var shelf := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(13.0, 0.25, 0.9)
	shelf.mesh = sm
	shelf.position = Vector3(0.0, 3.4, -7.9)
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color("#B96F49")
	VS.apply(smat, VS.Band.ZEMIN, 0.72)
	shelf.set_surface_override_material(0, smat)
	add_child(shelf)
	# shopkeeper Bibo at the side of the counter (doesn't block customers)
	var keeper := Node3D.new()
	# Dükkâncı: sıranın SOLUNDA ve BİR ADIM GERİDE. z farkı (-7.2 vs -5.5)
	# tepeden bakan kamerada dikey ayrım da veriyor, yani yan yana değil
	# "tezgâhın arkasında" okunuyor. x=-3.9 ile ilk müşteri (-1.9) arasında
	# 2.0 birim var — çakışma yok — ve sol kenarı çerçevenin içinde kalıyor.
	keeper.position = Vector3(-3.9, 0.0, -7.2)
	keeper.rotation.y = PI # face the shop front
	add_child(keeper)
	# ── ÖLÇEK 0.85 → 1.60 ────────────────────────────────────────────────────
	#
	# ÖLÇÜLDÜ: dükkâncı ekran yüksekliğinin yalnız %4.7'sini kaplıyordu — figür
	# değil, koyu bir benek. Sebep birleşimli: kamera DİK AÇIYLA (-64°) bakıyor
	# ve dik duran gövde cos(64°) = 0.44 ile kısalıyor, üstelik dikey kadrajda
	# görünür yükseklik 17 dünya birimi.
	#
	# KAMERAYA DOKUNULAMAZ: ortografik kamera `KEEP_WIDTH` ile kurulu ve
	# `size = 9.6` TAHTA GENİŞLİĞİNİN her zaman sığması için seçilmiş. Küçültmek
	# tahtayı kırpar. Bu yüzden büyütmenin tek kolu figürün kendisi.
	var krig: Node3D = (HUMAN_RIG.attach(keeper, "character-a", 1.60) if USE_HUMAN
			else BiboRig.attach(keeper, "character-a", 1.15))
	krig.set_state("idle") # breathing behind the counter
	_canlandir(krig, 0.9)

## COZY PASS: floor+rug, shelf props, string lights, hanging plants, window
## light shafts, dust motes, vignette — the shop feels lived-in and warm.
## Bir rig'e animasyon kiti tak ve nefes dürtüsü ver.
##
## `nefes` katsayısı: dükkâncı sakin (0.9), müşteriler sabırsız (1.3). Aynı
## döngüde farklı tempolar, kalabalığın "kopya" görünmesini engeller.
func _canlandir(rig: Node3D, nefes := 1.0) -> void:
	if rig == null:
		return
	var a = ANIM_KIT.tak(rig)
	for ad in ["Antenna", "Anten", "ArmL", "ArmR"]:
		var n: Node = rig.find_child(ad, true, false)
		if n is Node3D:
			a.ikincil_ekle(n as Node3D, 0.14, 0.9)
	_anims.append({"a": a, "nefes": nefes, "t": randf() * TAU})


func _build_cozy() -> void:
	# wooden floor + a soft rug under the counter
	var floor_m := MeshInstance3D.new()
	var fm := PlaneMesh.new()
	fm.size = Vector2(30.0, 30.0)
	floor_m.mesh = fm
	floor_m.position = Vector3(0.0, -0.56, -2.0)
	var fmat := StandardMaterial3D.new()
	# ZEMİN OYUN ALANINDAN KOYU OLMALI. Ölçülen karede tahtanın ÇEVRESİ
	# tahtadan daha açıktı; yani sahne ölçeğinde değer yapısı hâlâ tersti ve
	# göz kadranın kenarlarına kaçıyordu. Arka plan geri çekilmeli.
	fmat.albedo_color = Color(0.52, 0.46, 0.40)
	fmat.albedo_texture = ProcTex.wood("#8A6A4A")   # real plank floor, zero-asset
	fmat.uv1_scale = Vector3(10.0, 10.0, 1.0)
	fmat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fmat.roughness = 1.0
	floor_m.set_surface_override_material(0, fmat)
	add_child(floor_m)
	var rug := MeshInstance3D.new()
	var rm2 := BoxMesh.new()
	rm2.size = Vector3(SIZE * CELL + 3.6, 0.05, SIZE * CELL + 3.0)
	rug.mesh = rm2
	rug.position = Vector3(0.0, -0.53, 0.2)
	var rgm := StandardMaterial3D.new()
	rgm.albedo_color = Color("#B85C4A")
	VS.apply(rgm, VS.Band.ZEMIN, 0.78)
	rgm.roughness = 1.0
	rug.set_surface_override_material(0, rgm)
	add_child(rug)
	# two stocked shelves: jars & crates in warm colors
	var shelf2 := MeshInstance3D.new()
	var s2m := BoxMesh.new()
	s2m.size = Vector3(13.0, 0.25, 0.9)
	shelf2.mesh = s2m
	shelf2.position = Vector3(0.0, 2.35, -7.9)
	var s2mat := StandardMaterial3D.new()
	s2mat.albedo_color = Color("#B96F49")
	shelf2.set_surface_override_material(0, s2mat)
	add_child(shelf2)
	var prop_cols := [Color("#E05858"), Color("#F0A030"), Color("#8FBF5A"), Color("#7FC8F5"), Color("#D8B878")]
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for shelf_y in [3.55, 2.5]:
		var px := -5.6
		while px < 5.6:
			var jar := MeshInstance3D.new()
			if rng.randf() < 0.55:
				var jm := CylinderMesh.new()
				jm.top_radius = rng.randf_range(0.16, 0.22)
				jm.bottom_radius = jm.top_radius
				jm.height = rng.randf_range(0.32, 0.5)
				jar.mesh = jm
			else:
				var bm2 := BoxMesh.new()
				var s := rng.randf_range(0.3, 0.44)
				bm2.size = Vector3(s, s * rng.randf_range(0.7, 1.1), s)
				jar.mesh = bm2
			jar.position = Vector3(px, float(shelf_y) + 0.24, -7.9)
			var jmat := StandardMaterial3D.new()
			jmat.albedo_color = prop_cols[rng.randi() % prop_cols.size()]
			jmat.roughness = 0.7
			jar.set_surface_override_material(0, jmat)
			add_child(jar)
			px += rng.randf_range(0.55, 1.1)
	# ── DUVARDAKİ AMPUL DİZİSİ — TEK ÇİZİM ÇAĞRISI ────────────────────────
	# 11 ampul 11 ayrı `MeshInstance3D` idi ve üstelik GÖLGE ÇİZDİRİYORDU:
	# ışık almayan, yayıcı bir ampulün gölge düşürmesi hem fiziksel olarak
	# saçma hem de ikinci geçiş demek. `tools/qa/cizim.py` ölçtü: 11 yüzey ×
	# 2 geçiş = 20 çizim çağrısı, yalnız süs için.
	#
	# Toplu çizim BURADA güvenli, tahta karolarında DEĞİLDİ: karolar ışık
	# alıyor ve bu motor yapılandırmasında ışık listesi nesne başına olduğu
	# için birleştirmek aydınlatmayı bozuyordu (figür/zemin 5/16 → 16/16).
	# Ampuller unshaded+yayıcı: hiç ışık almıyorlar, birleştirmenin
	# aydınlatmaya etkisi YOK.
	var _ampul := MultiMeshInstance3D.new()
	_ampul.name = "ampuller"
	var _amm := MultiMesh.new()
	_amm.transform_format = MultiMesh.TRANSFORM_3D
	var _abm := SphereMesh.new()
	_abm.radius = 0.09
	_abm.height = 0.18
	_abm.radial_segments = 8
	_abm.rings = 4
	_amm.mesh = _abm
	_amm.instance_count = 11
	for k in 11:
		var t := float(k) / 10.0
		_amm.set_instance_transform(k, Transform3D(Basis(), Vector3(
			lerpf(-6.0, 6.0, t), 4.25 - sin(t * PI) * 0.5, -7.85)))
	_ampul.multimesh = _amm
	var blmat := StandardMaterial3D.new()
	blmat.albedo_color = Color("#FFE2A8")
	blmat.emission_enabled = true
	blmat.emission = Color("#FFD9A0")
	blmat.emission_energy_multiplier = 2.2
	blmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ampul.material_override = blmat
	_ampul.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ampul)
	# hanging plants at the wall corners
	for hx in [-6.1, 6.1]:
		var pot := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.28
		pm.bottom_radius = 0.2
		pm.height = 0.3
		pot.mesh = pm
		pot.position = Vector3(float(hx), 3.9, -7.8)
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color("#C96F45")
		pot.set_surface_override_material(0, pmat)
		add_child(pot)
		for g in 3:
			var leaf := MeshInstance3D.new()
			var lm := SphereMesh.new()
			lm.radius = 0.22
			lm.height = 0.44
			lm.radial_segments = 8
			lm.rings = 4
			leaf.mesh = lm
			leaf.position = pot.position + Vector3(rng.randf_range(-0.2, 0.2), 0.22 + rng.randf_range(0.0, 0.15), rng.randf_range(-0.1, 0.1))
			var lmat := StandardMaterial3D.new()
			lmat.albedo_color = Color("#6FA84E")
			leaf.set_surface_override_material(0, lmat)
			add_child(leaf)
	# window light shafts falling across the shop
	for sx in [2.2, 4.0]:
		var shaft := MeshInstance3D.new()
		var shm := QuadMesh.new()
		shm.size = Vector2(1.7, 8.5)
		shaft.mesh = shm
		shaft.position = Vector3(float(sx), 2.6, -4.0)
		shaft.rotation_degrees = Vector3(-18.0, 0.0, -24.0)
		var shmat := StandardMaterial3D.new()
		shmat.albedo_color = Color(1.0, 0.91, 0.75, 0.13)
		shmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		shmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		shaft.set_surface_override_material(0, shmat)
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shaft)
	# dust motes floating in the light
	var pt := CPUParticles3D.new()
	pt.amount = 10
	pt.lifetime = 4.0
	pt.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	pt.emission_box_extents = Vector3(4.5, 1.8, 4.0)
	pt.position = Vector3(1.0, 2.4, -3.0)
	pt.gravity = Vector3(0.0, 0.08, 0.0)
	var qm2 := QuadMesh.new()
	qm2.size = Vector2(0.05, 0.05)
	var mmat := StandardMaterial3D.new()
	mmat.albedo_color = Color(1.0, 0.9, 0.7, 0.75)
	mmat.emission_enabled = true
	mmat.emission = Color("#FFE2B0")
	mmat.emission_energy_multiplier = 1.2
	mmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm2.material = mmat
	pt.mesh = qm2
	add_child(pt)
	_build_foreground()
	# KADRAJ DERECELENDİRMESİ — eski vinyet ölçülebilir bir etki üretmiyordu
	# (alfa 0.30 ve `smoothstep(0.55, 0.97)` yüzünden yalnız köşe uçlarına
	# dokunuyordu; ölçülen koyu piksel oranı 0.002'de kaldı). `FrameGrade`
	# vinyet + köşe soluklaştırma + ayrık tonlama + film tanesini birlikte
	# uygular ve histogramın gölge bandını gerçekten doldurur.
	var _fg := FRAME_GRADE.kur(self, "sicak")
	# STİLİZE GEÇİŞ EN SONDA: sahnedeki bütün mesh'ler doğduktan sonra tek
	# seferde çevrilir. Tek tek çevirmek sürdürülemez — yeni bir prop
	# eklendiğinde biri unutulur ve sahnede iki farklı yüzey modeli olur.
	var _cev := STYLIZE.apply_tree(self, "ic_mekan")
	print("[BiboMarket] stilize yüzey: %d malzeme" % _cev)
	_stil_kancasi_kur()
	# ÖLÇÜMLE KISILDI: tahta OYUN bandına indikten sonra vinyet gereğinden fazla
	# katkı yapıyordu (gölge 0.315, hedef ~0.22). Değer yapısı düzeldikçe son
	# işlemin yükü azalır — ikisi birbirinin yerine geçmez, birbirini tamamlar.
	_fg.guc = 0.38
	# VİNYET OYUN ALANININ DIŞINA ÇEKİLDİ (2026-08-18, figür–zemin ölçümüyle).
	#
	# `frame_grade.gd`'nin kendi başlığı bunu zaten söylüyordu: "oyun alanının
	# üstüne vinyet düşerse okunurluk DÜŞER; oysa amaç tersi." Ama 0.52
	# başlangıçla tahtanın dış hücreleri vinyetin içinde kalıyordu.
	#
	# Vinyet ÇARPIMSAL karartma yapar. WCAG oranında pay ve paydaya sabit 0.05
	# eklendiği için, iki değeri birden küçültmek oranı 1'e doğru İTER — yani
	# vinyet oyun alanının üstünde okunurluğu ölçülebilir biçimde düşürüyordu.
	#
	# Tahtanın en dış köşesi bu kadrajda r≈0.84'e denk geliyor; başlangıç 0.78'e
	# çekildi. Vinyet hâlâ kadrajı çerçeveliyor ve gölge bandını dolduruyor,
	# ama artık oynanışın olduğu yüzeye dokunmuyor.
	_fg.baslangic = 0.78
	_fg.uygula()

## DEKORU OYUN ALANINDAN DIŞARI İTER — ELLE AYAR DEĞİL, KURAL.
##
## Karede kitaplık ve dolap tahtanın hücrelerinin ÜSTÜNE biniyordu. Tek tek
## koordinat düzeltmek işe yarardı ama kalıcı olmazdı: bir sonraki prop, bir
## sonraki ölçek değişikliği ya da farklı bir ekran oranı aynı hatayı geri
## getirir. Kural koda konursa bir daha olamaz.
##
## Oyun alanı: hücre merkezleri ±(SIZE-1)/2·CELL, karo yarı genişliği
## (CELL-0.12)/2. Buna küçük bir pay eklenir. Dekor bu dikdörtgene giriyorsa
## EN AZ hareket ettirecek eksen boyunca dışarı itilir — böylece düzen bozulmaz,
## yalnız çakışma kalkar.
func _oyun_alanindan_it(n: Node3D) -> void:
	var yari: float = float(SIZE - 1) * 0.5 * CELL + (CELL - 0.12) * 0.5 + 0.3
	var kutu := AABB()
	var ilk := true
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null:
			continue
		var d := mi.global_transform * mi.mesh.get_aabb()
		if ilk:
			kutu = d
			ilk = false
		else:
			kutu = kutu.merge(d)
	if ilk:
		return
	# Dikdörtgen kesişmiyorsa iş yok.
	if kutu.position.x > yari or kutu.end.x < -yari:
		return
	if kutu.position.z > yari or kutu.end.z < -yari:
		return
	# Dört yönden hangisi en ucuz? Nesne hangi tarafta duruyorsa o tarafa itilir.
	var sag := yari - kutu.position.x       # +x yönüne itmek için gereken
	var sol := kutu.end.x + yari            # -x yönüne
	var arka := yari - kutu.position.z
	var on := kutu.end.z + yari
	var en: float = minf(minf(sag, sol), minf(arka, on))
	if en == sol:
		n.position.x -= sol + 0.05
	elif en == sag:
		n.position.x += sag + 0.05
	elif en == on:
		n.position.z -= on + 0.05
	else:
		n.position.z += arka + 0.05


## ÖN PLAN: DÜKKÂNIN ÖN YARISI + GERÇEK IŞIK KAYNAKLARI.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — ÖLÇÜMDEN GELDİ, "biraz daha süs olsun" demekten değil
## ═══════════════════════════════════════════════════════════════════════════
##
## `ton_araligi` 0.260 ölçüldü (eşik 0.55) ve histogram sebebi tek başına söyledi:
##
##     gölge  %64.5  (hedef %22)  → hedefin 2.9 KATI
##     orta   %31.9  (hedef %35)  → neredeyse yerinde
##     ışık   % 3.6  (hedef %14)  → hedefin DÖRTTE BİRİ
##
## Yani sahne "biraz karanlık" değil; SADECE karanlık. Parlak hiçbir şey yok.
## Bölge ölçümü de bunu doğruladı: sahne V=0.44'te tavan yapıyor, yani
## `value_scale.gd`'nin KAHRAMAN (0.55–0.85) ve VURGU (0.90–1.00) bantları
## tamamen boş. Ürünler zaten V=0.92–1.00 ama kadranın yalnız %1.4'ünü kaplıyor.
##
## Satır profili ölü alanı tam yerinden gösterdi: oyun alanının %19'u
## (tahtanın ÖNÜ, z > +4) %100 koyu, ortalama V=0.11. Mevcut `_build_cozy`
## süslemesinin TAMAMI tahtanın ARKASINDA (raflar z=−7.9); ön plan hiç
## doldurulmamıştı.
##
## ═══════════════════════════════════════════════════════════════════════════
## İKİ AYRI İŞ, TEK İŞLEV
## ═══════════════════════════════════════════════════════════════════════════
##
## 1. ÖN PLAN DOLGUSU — ölü alana dükkânın ön yarısı kurulur. Bu, açık duran
##    "iç mekân detayı" maddesini de kapatır: kullanılan modeller
##    `Ultimate House Interior Pack` (CC0) içinden geliyor.
##
## 2. IŞIK KAYNAKLARI — prop eklemek TEK BAŞINA ışık bandını doldurmaz; koyu
##    prop koyu kalır. Bir dükkânda ışık bandını dolduran şey LAMBALARDIR.
##    Işıklı tabelalar ve tavan lambaları hem gerçekçi hem ölçülebilir:
##    yayıcı yüzey doğrudan ışık bandına yazar.
##
## GÖRÜNÜR ALAN HESAPLANDI, TAHMİN EDİLMEDİ: kamera ortografik, `size = 9.6`
## (KEEP_WIDTH) → x ∈ [−4.8, +4.8]. Dikey kadrajda görünür yükseklik 17.07
## dünya birimi; −64° eğimde zemin z ∈ [−10.1, +8.8] arası görünüyor.
## Tahta z ∈ ±TAHTA_YARI (SIZE × CELL'den türetilir). Boş şerit: z > +4.
func _build_foreground() -> void:
	var kok := Node3D.new()
	kok.name = "OnPlan"
	add_child(kok)
	var rng := RandomNumberGenerator.new()
	rng.seed = 97

	# ── 1) ÖN PLAN MOBİLYASI ────────────────────────────────────────────────
	# Modeller ön ŞERİDE (z 4.4–7.6) ve YAN BOŞLUKLARA (|x| > 3.4) konur.
	# Tahtanın üstüne hiçbir şey gelmez — oynanış alanı kutsaldır.
	var yerlesim := [
		# model, x, z, ölçek, y-dönüş
		["Shelf_Small2",       -4.1, 5.4, 1.0,  0.35],   # büyük raf kadraj dışına taşıyordu
		["Kitchen_2Drawers",   -1.4, 6.5, 0.85, 0.25],  # tam ortadaydı, dikkat çekiyordu
		["Shelf_Small1",        3.8, 5.0, 1.0, -0.35],
		["Houseplant_3",       -4.3, 6.5, 1.1,  0.0],
		["Houseplant_1",        4.4, 6.4, 1.0,  0.0],
		["Stool",              -2.4, 6.3, 1.0,  0.6],
		["Table_RoundSmall",    2.4, 6.4, 0.9, -0.4],
		["Houseplant_5",       -4.4, 1.2, 1.0,  0.0],
		["Houseplant_2",        4.5, 0.6, 1.0,  0.0],
		["Kitchen_CabinetSmall", 4.4, 3.2, 1.0, -0.5],
		["Bookshelf",          -4.5, 3.0, 1.0,  0.5],
	]
	# DEKOR PALETİ — kendi değerini kendi taşır.
	#
	# İLK DENEMEDE MODELLER KENDİ GLB MALZEMELERİYLE BIRAKILDI VE EKRANDA
	# GÖRÜNMEDİLER. Macenta boyama deneyi hepsinin doğru konumda ÇİZİLDİĞİNİ
	# kanıtladı — sorun görünürlük değil DEĞERDİ: koyu malzeme + vinyetli ön
	# plan = zeminden ayırt edilemeyen siyah kütle. Ölçülen piksel (23,20,11).
	#
	# Bu yüzden dekorun rengi modele bırakılmıyor, burada YAZILIYOR. Değerler
	# `value_scale.gd`'nin OYUN bandının üst ucunda (0.38–0.52): tahtadan
	# (0.38) hafif açık, kahramandan (ürünler, 0.9+) belirgin koyu. Böylece
	# ön plan okunur ama dikkati oynanıştan çalmaz.
	# İKİNCİ AYAR — İLK PALET FAZLA AÇIKTI. Ekranda ölçüldü: dekor V=0.67–0.89
	# çıkıyordu, yani KAHRAMAN bandına (0.55–0.85) tırmanmış ve ürünlerle
	# (V=0.99) yarışır hâle gelmişti; üstelik tahtanın kendisinden (V=0.43)
	# daha parlaktı. Dekorun kuralı basittir: OYUN ALANINDAN KOYU OLACAK.
	# Yazılan değerler ~%25 düşürüldü ve dolgu ışığı 2.4 → 0.9'a çekildi;
	# ikisi çarpım hâlinde etki ediyordu, yalnız birini düşürmek yetmezdi.
	var palet := [Color("#4A3826"), Color("#53412E"), Color("#413221"),
				  Color("#3F5730"), Color("#574434")]
	for y in yerlesim:
		var yol := "res://assets/models/interior/%s.glb" % String(y[0])
		if not ResourceLoader.exists(yol):
			continue   # eksik model sahneyi çökertmez, sessizce atlanır
		var n: Node3D = (load(yol) as PackedScene).instantiate()
		n.position = Vector3(float(y[1]), 0.0, float(y[2]))
		var s: float = float(y[3])
		n.scale = Vector3(s, s, s)
		n.rotation.y = float(y[4])
		var bitki := String(y[0]).begins_with("Houseplant")
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			# ÖN PLAN GÖLGE ATMAZ: bu nesneler oynanışın parçası değil, dekor.
			# Gölge atsalardı tahtaya uzanan uzun gölgeler hücreleri okunmaz yapardı.
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var dm := StandardMaterial3D.new()
			dm.albedo_color = (palet[3] if bitki else palet[rng.randi() % 3])
			dm.roughness = 0.92
			m.material_override = dm
		kok.add_child(n)
		_oyun_alanindan_it(n)

	# ── 2) IŞIK BANDI: TEZGÂH ÜSTÜ AYDINLATMA ───────────────────────────────
	#
	# İLK YERLEŞİM YANLIŞTI VE EKRAN BUNU HEMEN GÖSTERDİ: lambalar y=4.6 / z≈4.6
	# ve 0.4'e konmuştu; tepeden bakan ortografik kamerada bunlar TAHTANIN
	# ÜSTÜNE düşüyor ve üç dev beyaz leke hâlinde oyun hücrelerini kapatıyordu.
	# Ölçüm 6/6 vermişti — çünkü lekeler ışık bandını dolduruyordu. Sayı geçti,
	# oyun bozuldu. Ölçüt asla ekranın yerine geçmez.
	#
	# KONUM ARTIK HESAPLA SEÇİLİYOR. Ekranda dikey konum (P−C)·yukarı ile
	# bulunur; yukarı = (0, 0.438, −0.899). Tahtanın ALT kenarı (y=0, z=3.2)
	# −3.46'da. Bir nesnenin tahtayı kapatmaması için değeri bundan KÜÇÜK
	# (ön planda) ya da tahtanın ÜST kenarından (z=−3.2 → +2.29) BÜYÜK olmalı.
	# Lambalar tezgâhın üstüne, yani müşteri sırasının arkasına alındı:
	# y=3.2 / z=−7.4 → (3.2−12)(0.438) + (−7.4−5.2)(−0.899) = +7.47. Tahtanın
	# çok üstünde, HUD şeridinin hemen altında — dükkânın tavan aydınlatması.
	for lp in [Vector3(-3.0, 3.2, -7.4), Vector3(0.0, 3.2, -7.4), Vector3(3.0, 3.2, -7.4)]:
		var lamba := MeshInstance3D.new()
		var lm := CylinderMesh.new()
		lm.top_radius = 0.42
		lm.bottom_radius = 0.52
		lm.height = 0.26
		lm.radial_segments = 14
		lamba.mesh = lm
		lamba.position = lp
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color("#FFF3D6")
		lmat.emission_enabled = true
		lmat.emission = Color("#FFE9B8")
		lmat.emission_energy_multiplier = 2.6
		lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lamba.set_surface_override_material(0, lmat)
		lamba.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kok.add_child(lamba)
		# Lambanın ALTINDAKİ havuz ışığı — dükkânı gerçekten aydınlatır ve
		# zemine sıcak bir daire düşürür. Menzil dar tutuldu: geniş menzil
		# bütün sahneyi yıkar ve değer yapısını yeniden düzleştirirdi.
		var om := OmniLight3D.new()
		om.position = lp + Vector3(0.0, -0.4, 0.0)
		om.light_color = Color("#FFDFAE")
		# GÜÇ 1.9 → 4.2, MENZİL 7.5 → 12.0.
		#
		# `ton_araligi` 0.266'da takılıydı ve sebebi histogramda açıktı: ışık
		# bandı (parlaklık > 0.65) kadranın yalnız %3.6'sıydı. Bandı DEKORU
		# parlatarak doldurmak denendi ve yanlış çıktı — dekor kahraman bandına
		# tırmanıp ürünlerle yarıştı. Doğru çözüm dekoru değil, TEZGÂHI
		# aydınlatmak: bir dükkânda en parlak yatay yüzey tezgâhtır ve müşteri
		# sırası (kadranın ~%16'sı) tam orada duruyor. Fiziksel olarak da doğru:
		# tavan lambası altındaki yüzeyi aydınlatır.
		om.light_energy = 4.2
		om.omni_range = 12.0
		om.shadow_enabled = false      # 3 gölgeli ışık bu sahnede gereksiz maliyet
		kok.add_child(om)

	# ── 2a) TEZGÂH DENENDİ VE GERİ ALINDI ──────────────────────────────────
	#
	# `ton_araligi` 0.330'da takılıydı; ışık bandını doldurmak için müşteri
	# sırasının önüne tam genişlikte açık ahşap bir tezgâh kondu. EKRAN REDDETTİ:
	# yüzey patlayıp beyaz bir şeride döndü, kadrajı tam ortadan ikiye böldü ve
	# müşteriler onun üstünde duruyormuş gibi göründü. Ölçüm de onayladı —
	# `ufuk_kesiği` 0.177 → 0.342 (sert yatay çizgi cezası).
	#
	# DERS: bu sahnede ışık bandını GEOMETRİ EKLEYEREK doldurmak, doldurduğundan
	# fazlasını bozuyor. Kalan eksik `ton_araligi` olarak açık bırakıldı ve
	# sebebi docs/KALAN_ISLER.md'ye yazıldı: kapalı mekân, gökyüzü yok, sıcak
	# ve loş bir dükkân — bu tür doğal olarak ışık bandı fakiridir.

	# ── 2b) ÖN PLANI AYDINLATAN AYRI IŞIK ───────────────────────────────────
	# Tezgâh lambaları arkada kaldı; ön plandaki dekor onlardan ışık almaz ve
	# ilk denemede tam da bu yüzden siyah kütle gibi durdu. Görünmeyen bir
	# dolgu ışığı ön şeridi kaldırır. GÖRÜNÜR GÖVDESİ YOK — bir lamba gövdesi
	# buraya konsaydı yine tahtanın önüne düşerdi.
	for fp in [Vector3(-3.0, 3.4, 5.6), Vector3(3.0, 3.4, 5.6)]:
		var fo := OmniLight3D.new()
		fo.position = fp
		fo.light_color = Color("#FFE3B8")
		fo.light_energy = 0.9   # 2.4 dekoru patlatıyordu (bkz. palet notu)
		fo.omni_range = 9.0
		fo.shadow_enabled = false
		kok.add_child(fo)

	# ── 3) DÜKKÂN TABELASI ──────────────────────────────────────────────────
	# İLK KONUM YANLIŞTI: z=5.9 / y=3.1 → ekranda −4.53, yani tahtanın hemen
	# ALTINA yapışan sarı bir çubuk. Tabela dükkânın ARKASINDA, tezgâhın
	# üstünde durur — hem gerçek hayatta öyledir hem de oynanış alanını
	# kirletmez. y=2.4 / z=−7.9 → (2.4−12)(0.438) + (−13.1)(−0.899) = +7.57.
	var tabela := MeshInstance3D.new()
	var tm2 := BoxMesh.new()
	tm2.size = Vector3(4.6, 0.8, 0.14)
	tabela.mesh = tm2
	tabela.position = Vector3(0.0, 2.4, -7.9)
	tabela.rotation.x = 0.30           # kameraya hafif dönük (arkada olduğu için ters yön)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color("#FFC857")
	tmat.emission_enabled = true
	tmat.emission = Color("#FFB33C")
	tmat.emission_energy_multiplier = 1.8
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tabela.set_surface_override_material(0, tmat)
	tabela.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kok.add_child(tabela)


func _build_camera() -> void:
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.keep_aspect = Camera3D.KEEP_WIDTH # portrait: the BOARD WIDTH must always fit
	# ── KAMERA GENİŞLİĞİ TAHTADAN TÜRETİLİR ───────────────────────────────
	# Sabit 9,6 idi ve 5×5 tahtaya (5×1,6 = 8,0 birim) uyuyordu. Tahta 7×7'ye
	# çıkınca genişlik 11,2 olur ve sabit kamera tahtayı KESERDİ. Türetilmiş
	# değer SIZE=5'te birebir 9,6 verir — eski davranış korunur.
	_cam.size = float(SIZE) * CELL + 1.6
	_cam.position = Vector3(0.0, 12.0, 5.2)
	_cam.rotation_degrees = Vector3(-64.0, 0.0, 0.0)
	_cam.current = true
	add_child(_cam)

## Hücre merkezinin dünya konumu. Tahta ORİJİNDE ortalanır.
##
## Eski kod ortalama payını `- 2.0` diye SABİT yazıyordu; bu `(5-1)/2`, yani
## yalnız 5×5 için doğruydu. Tahta 7×7'ye çıkınca board 1,6 birim sağa kaydı
## ve kameradan taştı — karede sağ sütun kesildi. Pay artık SIZE'dan türetilir.
func _cell_pos(i: int) -> Vector3:
	var cx := i % SIZE
	var cz := i / SIZE
	var orta := float(SIZE - 1) * 0.5
	return Vector3((float(cx) - orta) * CELL, 0.1, (float(cz) - orta) * CELL)

func _count_items() -> int:
	var n := 0
	for g in grid:
		if g != null:
			n += 1
	return n

## ---- game api (also used by tests) ----

func spawn_at(i: int, tier: int, chain := 0) -> void:
	if grid[i] != null:
		return
	var node := _item_node(chain, tier)
	# ADLANDIRMA QA İÇİN: ölçüm raporunda "@Node3D@212" hiçbir şey söylemiyordu.
	# Zincir/kademe/hücre üçlüsü, düşük kontrast çıkan eşyanın hangisi olduğunu
	# doğrudan gösterir. Ada bakan oynanış kodu yok; yalnız teşhis içindir.
	node.name = "z%d_t%d_h%d" % [chain, tier, i]
	node.position = _cell_pos(i) + Vector3(0.0, 0.15, 0.0)
	node.scale = Vector3(0.2, 0.2, 0.2)
	add_child(node)
	var tw := create_tween()
	tw.tween_property(node, "scale", Vector3.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
	grid[i] = { "chain": chain, "tier": tier, "node": node }
	_mark_seen(chain, tier)

## Görsel fabrikası: gıda GLB'leri + prosedürel her şey.
##
## TEK GEÇİŞ NOKTASI: her eşya buradan çıktığı için değer bandı ve temas gölgesi
## burada uygulanır. Onlarca ayrı üretici işlevin her birine ayrı ayrı eklemek
## hem tekrar hem de "biri unutulur" riski demekti.
func _item_node(chain: int, tier: int) -> Node3D:
	var n: Node3D
	var model_k := "%d:%d" % [chain, tier]
	if _urun_model.has(model_k):
		n = _fit_model(String(_urun_model[model_k]), Vector3(1.1, 1.0, 1.1))
	elif chain == 0 and tier < FOOD_PATHS.size():
		n = _fit_model(FOOD_PATHS[tier], Vector3(1.1, 1.0, 1.1))
	elif chain == 0:
		n = _make_feast(tier)
	elif chain == 1:
		n = _make_flower(tier)
	elif chain == 2:
		n = _make_craft(tier)
	elif tier >= 9:
		# ── SIRA ÖNEMLİ ───────────────────────────────────────────────────
		# Zafer kompozisyonu, AMACA YAZILMIŞ üreticilerden SONRA gelir.
		# İlk denememde en öne koymuştum ve kendi testim yakaladı: zincir 1
		# (Tohum→…→Muhteşem Buket) `_make_flower` ile gerçek çiçek üretiyor,
		# zincir 2 (Yumak→…→Altın Saat) `_make_craft` ile gerçek el işi.
		# Kompozisyoncu onların önüne geçince ikisi de modelsiz kalıp yine
		# aynı yedeğe düşüyordu — düzeltmek isterken bozuyordum.
		n = _zafer_kompozisyonu(chain)
	else:
		n = _make_craft(tier)
	_hero_pass(n, tier)
	# EŞYAYA KONTUR — çevirmeden. `_hero_pass` eşyayı bilerek `no_stylize`
	# yapıyor (toon kuantalaması ölçülmüş değeri eziyor); kontur `next_pass`
	# olduğu için o kararı bozmadan görsel sınırı ekler. Kalınlık 0 ise
	# hiçbir şey olmaz.
	STYLIZE.kontur_ekle(n)
	_contact_shadow(n)
	# ── EŞYA GERÇEK GÖLGE ÇİZDİRMEZ — ZATEN TEMAS DİSKİ TAŞIYOR ───────────
	# Bu projede eşyaların gerçek gölgesi ÖLÇÜLDÜ ve pratikte yoktu:
	# `gölge_orani 0.015`, yani kadranın %1,5'i. Eşyalar tahtanın üstünde
	# yüzüyor görünüyordu ve çözüm `_contact_shadow()` yumuşak diskiydi.
	# Görünmeyen gölge yine de gölge geçişinde çizilir: `tools/qa/cizim.py`
	# gölge geçişini 193 çağrı ölçtü. Diski olan bir eşyanın ikinci bir
	# gölgeye ihtiyacı yok.
	_golge_kapat(n)
	return n


## Düğümü ve tüm alt ağacını gölge çizdirmez yapar.
func _golge_kapat(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = \
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_golge_kapat(c)


## KAHRAMAN GEÇİŞİ: eşyanın tüm yüzeylerini KAHRAMAN bandına taşır.
##
## Kademe yükseldikçe band içinde yukarı çıkılır (t artar): T1 sakin, T10
## göz kamaştırıcı. Böylece kademe farkı SAYIYLA değil GÖRÜNTÜYLE okunur —
## oyuncunun "hangisi daha değerli" sorusuna bakmadan cevap verebilmesi gerekir.
func _hero_pass(n: Node3D, tier: int) -> void:
	# ── EŞYALAR TOON YENİDEN AYDINLATMASININ DIŞINDA ────────────────────────
	#
	# ÖLÇÜLDÜ (`figureground.py`, 2026-09-30): stilize kancası açılıp eşyalar
	# da çevrilince figür/zemin başarısızlığı **1/16 → 5/16**, en düşük oran
	# 2.83 → 2.36'ya düştü. Düşenlerin hepsi tahta eşyasıydı (z0_t0_h42,
	# z4_t0_h8 …); müşteriler ve dekor etkilenmedi.
	#
	# Sebep yapısal: bu işlev eşyanın değerini KAHRAMAN bandına (0.72–0.98)
	# ölçüyle oturtur. Toon gölgelendirici ise aydınlatmayı üç basamağa
	# kuantalar ve gölge basamağını 0.36 derinlikle çarpar — yani buradaki
	# ölçülmüş değeri yeniden ezer. Değeri ölçümle kontrol edilen bir yüzey,
	# o kontrolü iptal eden bir aydınlatma modeline giremez.
	#
	# `no_stylize` tam olarak bunun için var. Karar burada duruyor çünkü
	# bandı uygulayan yer burası; ikisi ayrılırsa biri diğerini sessizce bozar.
	n.add_to_group("no_stylize")
	# BAND İÇİ KONUM: T1 bile bandın alt ucunda kalmamalı — ölçümde ışık bandı
	# 0.027'de kaldı, yani kadranda parlak alan yok denecek kadar azdı. Eşyalar
	# kahramandır; kadranın parlak ucunu DOLDURMASI gereken şey onlar.
	# BAND İÇİ TABAN 0.52 → 0.72 (2026-08-18, figür–zemin ölçümüyle). T1 eşya
	# bandın alt ucunda kalınca tahtayla arasındaki WCAG oranı 2.3:1'de takılıyordu;
	# eşik 3:1. Kademe farkı korunuyor — yalnız başlangıç noktası yükseldi.
	var t: float = clampf(0.72 + float(tier) * 0.048, 0.72, 0.98)
	for mi in _all_meshes(n):
		# ── TÜM YÜZEYLER, YALNIZ SIFIRINCI DEĞİL ──────────────────────────
		# Burada `get_active_material(0)` / `set_surface_override_material(0)`
		# yazıyordu. Katalogda kullanılan 202 modelin **40'ı çok yüzeyli**
		# (peynir 12, çift burger 10, pizza 8, karpuz 8 yüzey). O eşyalarda
		# yalnız BİR yüzey kahraman bandına, kenar ışığına ve pürüz kitine
		# giriyordu; geri kalanı ham içe aktarma malzemesiyle kalıyordu.
		# Sonuç sessiz: eşya çiziliyor, hata yok, ama yarısı başka bir
		# değer bandında duruyor ve okunurluk ölçümü onu öyle görüyor.
		var yuzey: int = maxi(mi.get_surface_override_material_count(), 1)
		for y in yuzey:
			var m: Material = mi.get_active_material(y)
			if m == null:
				continue
			var sm: StandardMaterial3D = m as StandardMaterial3D
			if sm == null:
				continue
			var kopya := sm.duplicate() as StandardMaterial3D
			VS.apply(kopya, VS.Band.KAHRAMAN, t)
			# KAHRAMAN YÜZEYİ: ince pürüz + KENAR IŞIĞI. Kenar ışığı silueti
			# zeminden ayırır; ticari mobil oyunlarda okunurluğu sağlayan en
			# ucuz ve en etkili numara budur.
			SURFACE.apply(kopya, "puruz", 3.0, 0.42)
			mi.set_surface_override_material(y, kopya)


func _all_meshes(n: Node) -> Array:
	var out: Array = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_all_meshes(c))
	return out


## TEMAS GÖLGESİ — nesnenin zemine oturduğunu söyleyen tek görsel ipucu.
##
## `gl_compatibility` işleyicisinde SSAO yok; yönlü ışığın gölge haritası da bu
## ölçekteki küçük nesnelerde temas noktasını yakalamıyor. Ölçülen sonuç:
## gölge_orani 0.015 — yani eşyalar tahtanın üstünde YÜZÜYORDU.
## Çözüm ticari mobil oyunların standart numarası: nesnenin altına yumuşak
## kenarlı, saydam, koyu bir disk. Ucuz, güvenilir ve her zaman doğru yerde.
func _contact_shadow(n: Node3D) -> void:
	var q := MeshInstance3D.new()
	# QA: gölge FİGÜRÜN DEĞİL ZEMİNİN parçasıdır. Figür–zemin sondası ikinci
	# geçişte figürü gizlerken bunu görünür bırakır; yoksa gölgenin bulunduğu
	# pikseller "figür" sanılır ve tahta kendi gölgesiyle kıyaslanır.
	q.add_to_group("qa_zemin")
	var qm := QuadMesh.new()
	qm.size = Vector2(1.05, 1.05)
	q.mesh = qm
	q.rotation_degrees.x = -90.0
	q.position.y = 0.075          # tahta yüzeyinin hemen üstü (z-kavgası olmasın)
	# ── SAHTE GÖLGE GERÇEK GÖLGE ÇİZDİRMEZ ────────────────────────────────
	# Bu disk zaten gölgenin KENDİSİ. Gölge çizdirmesi hem fiziksel olarak
	# saçma (ışık almayan bir yüzey başkasını karartıyor) hem de bedava
	# israf: `tools/qa/cizim.py` ölçtü, 19 disk × 2 geçiş = 36 çizim çağrısı.
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.10, 0.06, 0.03, 0.55)
	m.albedo_texture = _golge_dokusu()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.set_surface_override_material(0, m)
	n.add_child(q)


## Yumuşak yuvarlak gölge dokusu — tek seferlik, tüm eşyalar paylaşır.
static var _golge_tex: Texture2D

func _golge_dokusu() -> Texture2D:
	if _golge_tex != null:
		return _golge_tex
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55),
								 Color(1, 1, 1, 0.0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 128
	t.height = 128
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	_golge_tex = t
	return _golge_tex

## Gıda 9-10: ziyafet tepsisi ve altın ziyafet (prosedürel prestij).
func _make_feast(tier: int) -> Node3D:
	var root := Node3D.new()
	var tray := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.55
	tm.bottom_radius = 0.6
	tm.height = 0.1
	tray.mesh = tm
	tray.position = Vector3(0.0, 0.05, 0.0)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color("#FFD166") if tier >= 9 else Color("#C8CFDB")
	tmat.metallic = 0.7
	tmat.roughness = 0.3
	if tier >= 9:
		tmat.emission_enabled = true
		tmat.emission = Color("#FFC857")
		tmat.emission_energy_multiplier = 0.5
	tray.set_surface_override_material(0, tmat)
	root.add_child(tray)
	var cols := [Color("#E05858"), Color("#8FBF5A"), Color("#F0A030"), Color("#F26B7A")]
	for k in 4:
		var f := MeshInstance3D.new()
		var fm := SphereMesh.new()
		fm.radius = 0.16
		fm.height = 0.32
		fm.radial_segments = 8
		fm.rings = 4
		f.mesh = fm
		var ang := TAU * float(k) / 4.0
		f.position = Vector3(cos(ang) * 0.3, 0.22, sin(ang) * 0.3)
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = cols[k]
		f.set_surface_override_material(0, fmat)
		root.add_child(f)
	var top := MeshInstance3D.new()
	var topm := CylinderMesh.new()
	topm.top_radius = 0.12
	topm.bottom_radius = 0.2
	topm.height = 0.3
	top.mesh = topm
	top.position = Vector3(0.0, 0.3, 0.0)
	var topmat := StandardMaterial3D.new()
	topmat.albedo_color = Color("#FFF2D8")
	top.set_surface_override_material(0, topmat)
	root.add_child(top)
	return root

## Çiçek zinciri: saksı + tier'la büyüyen gövde/taç (renk paleti kademeli).
func _make_flower(tier: int) -> Node3D:
	var root := Node3D.new()
	var pot := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.24 + float(tier) * 0.014
	pm.bottom_radius = 0.18 + float(tier) * 0.012
	pm.height = 0.26
	pot.mesh = pm
	pot.position = Vector3(0.0, 0.13, 0.0)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color("#C96F45")
	pot.set_surface_override_material(0, pmat)
	root.add_child(pot)
	if tier == 0:
		var seed_m := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.09
		sm.height = 0.14
		sm.radial_segments = 8
		sm.rings = 4
		seed_m.mesh = sm
		seed_m.position = Vector3(0.0, 0.3, 0.0)
		var smat := StandardMaterial3D.new()
		smat.albedo_color = Color("#7A5230")
		seed_m.set_surface_override_material(0, smat)
		root.add_child(seed_m)
		return root
	var petal_cols := [Color("#8FBF5A"), Color("#8FBF5A"), Color("#F5F7FC"), Color("#FFD166"),
		Color("#FF8A5C"), Color("#F26B7A"), Color("#C86BD8"), Color("#FF6BC8"), Color("#FFD166")]
	var stems := 3 if tier >= 8 else 1
	for st in stems:
		var sx := 0.0 if stems == 1 else (float(st) - 1.0) * 0.22
		var stem := MeshInstance3D.new()
		var stm := CylinderMesh.new()
		stm.top_radius = 0.03
		stm.bottom_radius = 0.04
		stm.height = 0.2 + float(tier) * 0.07
		stem.mesh = stm
		stem.position = Vector3(sx, 0.26 + stm.height * 0.5, 0.0)
		var stmat := StandardMaterial3D.new()
		stmat.albedo_color = Color("#6FA84E")
		stem.set_surface_override_material(0, stmat)
		root.add_child(stem)
		var head_y := 0.26 + stm.height + 0.05
		var pc := 4 + tier
		for k in pc:
			var petal := MeshInstance3D.new()
			var pem := SphereMesh.new()
			pem.radius = 0.06 + float(tier) * 0.008
			pem.height = pem.radius * 2.0
			pem.radial_segments = 6
			pem.rings = 3
			petal.mesh = pem
			var ang := TAU * float(k) / float(pc)
			var pr := 0.08 + float(tier) * 0.012
			petal.position = Vector3(sx + cos(ang) * pr, head_y, sin(ang) * pr)
			var pemat := StandardMaterial3D.new()
			pemat.albedo_color = petal_cols[mini(tier - 1, petal_cols.size() - 1)]
			if tier >= 9:
				pemat.emission_enabled = true
				pemat.emission = pemat.albedo_color
				pemat.emission_energy_multiplier = 0.35
			petal.set_surface_override_material(0, pemat)
			root.add_child(petal)
		var center := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 0.06
		cm.height = 0.12
		cm.radial_segments = 6
		cm.rings = 3
		center.mesh = cm
		center.position = Vector3(sx, head_y + 0.02, 0.0)
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color("#FFC857")
		center.set_surface_override_material(0, cmat)
		root.add_child(center)
	return root

## Zanaat zinciri: 10 el işi nesne — tier başına farklı primitif kombosu.


## ═══════════════════════════════════════════════════════════════════════════
## ZAFER KOMPOZİSYONU — zincirin tepesi, o zincirin KENDİ ürünlerinden kurulur
## ═══════════════════════════════════════════════════════════════════════════
##
## BULUNAN KUSUR (2026-09-27): 24 zincirin 18'inde en üst kademenin (9) model
## alanı BOŞTU. Boş kalınca `_item_node` `_make_craft(tier)` yedeğine düşüyor —
## ve o işlev ilkel şekillerden (küre/torus/silindir/kutu) yapılmış, üstelik
## ZİNCİR 2'nin adlarına göre yazılmış: yumak, şapka, çanta, halı, vazo.
##
## Sonuç: "Meyve Sepeti", "Burger Menü", "Asya Ziyafeti", "Kahve Servisi",
## "Tatlı Şöleni" — on sekiz ayrı zincirin ödülü de EKRANDA AYNI kutu-silindir
## "altın saat" olarak çiziliyordu. Birleştirme oyununun bütün amacı o tepeye
## çıkmaktır; oyuncu on adım birleştirip her seferinde aynı şeyi alıyordu.
##
## ÇÖZÜM YENİ MODEL ARAMAK DEĞİL. Ödül, oyuncunun AZ ÖNCE BİRLEŞTİRDİĞİ
## ürünlerden kurulur: bir taban (tabak/kâse/tahta/tava) üstüne o zincirin
## alt kademelerinden üç-dört model dizilir. Böylece
##   · her zincirin ödülü BAŞKA görünür (24 ayrı kompozisyon),
##   · ödül "yaptığın işin toplamı" olduğunu GÖRSEL olarak söyler,
##   · tek bir yeni varlık indirmeden, elimizdeki 208 gıda modeliyle olur.
## ⚠ YOLLAR `food/` DEĞİL `food2/` — YEDİSİ DE YANLIŞ DİZİNDEYDİ.
## Ölçüldü (2026-11-22): yukarıdaki yedi taban modelinin HİÇBİRİ
## `assets/models/food/` altında yok, yedisi de `food2/` altında.
## `ResourceLoader.exists()` false dönüyor, `if` bloğu atlanıyor ve
## **zincir tepesindeki ödülün TABANI (tabak/kâse/tahta/tava) hiçbir
## zincirde çizilmiyordu** — yani bu dosyanın yukarıdaki künyesinde
## anlatılan "bir taban üstüne alt kademeleri diz" tasarımının yarısı
## sessizce yok sayılıyordu. Hata yok, uyarı yok: yol var olmayan bir
## dosyayı gösteriyor ve kod nazikçe vazgeçiyor
## (`umuty-sessiz-yol-kusurlari`).
const ZAFER_TABAN := {
	0: "res://assets/models/food2/plate-dinner.glb",
	3: "res://assets/models/food2/bowl.glb",
	4: "res://assets/models/food2/cutting-board.glb",
	5: "res://assets/models/food2/cutting-board-round.glb",
	6: "res://assets/models/food2/plate-deep.glb",
	7: "res://assets/models/food2/cutting-board.glb",
	8: "res://assets/models/food2/plate-dinner.glb",
	9: "res://assets/models/food2/pan.glb",
	10: "res://assets/models/food2/plate-dinner.glb",
	11: "res://assets/models/food2/bag.glb",
}
const ZAFER_VARSAYILAN := "res://assets/models/food2/plate-dinner.glb"

## Kompozisyonda kullanılacak kademeler — alttan üste doğru üç örnek.
## Tepe kademenin kendisi alınmaz (modeli yok, zaten kurduğumuz şey o).
const ZAFER_KADEMELER := [3, 6, 8]


func _zafer_kompozisyonu(chain: int) -> Node3D:
	var kok := Node3D.new()
	var taban_yol: String = String(ZAFER_TABAN.get(chain, ZAFER_VARSAYILAN))
	if ResourceLoader.exists(taban_yol):
		var taban := _fit_model(taban_yol, Vector3(1.15, 0.30, 1.15))
		kok.add_child(taban)

	# Zincirin kendi ürünleri — varsa modeli olanlar seçilir.
	var secilen: Array[String] = []
	for kad in ZAFER_KADEMELER:
		var k := "%d:%d" % [chain, kad]
		if _urun_model.has(k):
			var y := String(_urun_model[k])
			if ResourceLoader.exists(y) and not secilen.has(y):
				secilen.append(y)
	# Yeterli model yoksa aynı zincirin herhangi bir kademesinden tamamla.
	if secilen.size() < 2:
		for kad in range(9):
			var k2 := "%d:%d" % [chain, kad]
			if _urun_model.has(k2):
				var y2 := String(_urun_model[k2])
				if ResourceLoader.exists(y2) and not secilen.has(y2):
					secilen.append(y2)
			if secilen.size() >= 3:
				break
	if secilen.is_empty():
		return _make_craft(9)          # hiç model yoksa eski yedek

	# DİZİLİM: tabanın üstünde küçük bir yay. Tek sıra "istiflenmiş" durur;
	# hafif açı ve yükseklik farkı elle dizilmiş hissi verir.
	var n := secilen.size()
	for i in n:
		var parca := _fit_model(secilen[i], Vector3(0.52, 0.46, 0.52))
		var a: float = (float(i) / maxf(1.0, float(n - 1)) - 0.5) * 1.35
		parca.position = Vector3(sin(a) * 0.30, 0.16 + (0.05 if i == n / 2 else 0.0),
			cos(a) * 0.16 - 0.06)
		parca.rotation.y = a * 0.7
		kok.add_child(parca)
	return kok



func _make_craft(tier: int) -> Node3D:
	var root := Node3D.new()
	var base_col: Color = [Color("#E05858"), Color("#F0A030"), Color("#8FBF5A"), Color("#57A8C8"),
		Color("#C86BD8"), Color("#F26B7A"), Color("#7FC8F5"), Color("#FFD166"),
		Color("#C8CFDB"), Color("#FFD166")][tier]
	match tier:
		0:   # yumak
			_craft_part(root, SphereMesh.new(), Vector3(0.0, 0.3, 0.0), base_col, Vector3(0.6, 0.6, 0.6))
			_craft_part(root, TorusMesh.new(), Vector3(0.0, 0.3, 0.0), base_col.darkened(0.25), Vector3(0.34, 0.34, 0.34))
		1:   # kumaş topu
			_craft_part(root, CylinderMesh.new(), Vector3(0.0, 0.25, 0.0), base_col, Vector3(0.55, 0.5, 0.55))
			_craft_part(root, BoxMesh.new(), Vector3(0.25, 0.42, 0.0), base_col.lightened(0.2), Vector3(0.3, 0.08, 0.4))
		2:   # şapka
			_craft_part(root, CylinderMesh.new(), Vector3(0.0, 0.14, 0.0), base_col, Vector3(0.85, 0.08, 0.85))
			_craft_part(root, CylinderMesh.new(), Vector3(0.0, 0.34, 0.0), base_col.darkened(0.15), Vector3(0.45, 0.4, 0.45))
		3:   # çanta
			_craft_part(root, BoxMesh.new(), Vector3(0.0, 0.28, 0.0), base_col, Vector3(0.65, 0.5, 0.3))
			_craft_part(root, TorusMesh.new(), Vector3(0.0, 0.6, 0.0), base_col.darkened(0.3), Vector3(0.3, 0.3, 0.3))
		4:   # sepet
			_craft_part(root, CylinderMesh.new(), Vector3(0.0, 0.25, 0.0), Color("#C9803E"), Vector3(0.7, 0.45, 0.7))
			_craft_part(root, SphereMesh.new(), Vector3(-0.12, 0.5, 0.05), Color("#E05858"), Vector3(0.25, 0.25, 0.25))
			_craft_part(root, SphereMesh.new(), Vector3(0.14, 0.5, -0.06), Color("#8FBF5A"), Vector3(0.25, 0.25, 0.25))
		5:   # halı
			_craft_part(root, BoxMesh.new(), Vector3(0.0, 0.06, 0.0), base_col, Vector3(0.95, 0.08, 0.7))
			_craft_part(root, BoxMesh.new(), Vector3(0.0, 0.11, 0.0), base_col.lightened(0.3), Vector3(0.6, 0.02, 0.4))
		6:   # vazo
			_craft_part(root, CylinderMesh.new(), Vector3(0.0, 0.3, 0.0), base_col, Vector3(0.4, 0.55, 0.4))
			_craft_part(root, CylinderMesh.new(), Vector3(0.0, 0.62, 0.0), base_col.lightened(0.15), Vector3(0.22, 0.14, 0.22))
		7:   # fener (parlar)
			_craft_part(root, BoxMesh.new(), Vector3(0.0, 0.32, 0.0), Color("#2E3440"), Vector3(0.42, 0.55, 0.42))
			var glow := _craft_part(root, BoxMesh.new(), Vector3(0.0, 0.32, 0.0), Color("#FFE2A8"), Vector3(0.3, 0.4, 0.3))
			var gm := glow.get_surface_override_material(0) as StandardMaterial3D
			gm.emission_enabled = true
			gm.emission = Color("#FFD9A0")
			gm.emission_energy_multiplier = 1.4
		8:   # heykelcik
			_craft_part(root, BoxMesh.new(), Vector3(0.0, 0.1, 0.0), Color("#8A8F9C"), Vector3(0.5, 0.16, 0.5))
			_craft_part(root, SphereMesh.new(), Vector3(0.0, 0.42, 0.0), base_col, Vector3(0.4, 0.5, 0.4))
			_craft_part(root, SphereMesh.new(), Vector3(0.0, 0.75, 0.0), base_col.lightened(0.2), Vector3(0.26, 0.26, 0.26))
		9:   # altın saat (parlar)
			var ring := _craft_part(root, TorusMesh.new(), Vector3(0.0, 0.42, 0.0), base_col, Vector3(0.62, 0.62, 0.62))
			var rm := ring.get_surface_override_material(0) as StandardMaterial3D
			rm.metallic = 0.85
			rm.roughness = 0.25
			rm.emission_enabled = true
			rm.emission = Color("#FFC857")
			rm.emission_energy_multiplier = 0.6
			_craft_part(root, CylinderMesh.new(), Vector3(0.0, 0.42, 0.0), Color("#FFF2D8"), Vector3(0.4, 0.06, 0.4))
			_craft_part(root, BoxMesh.new(), Vector3(0.0, 0.12, 0.0), Color("#7A5230"), Vector3(0.3, 0.24, 0.2))
	return root

func _craft_part(parent: Node3D, mesh: Mesh, pos: Vector3, col: Color, scl: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.scale = scl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.65
	mi.set_surface_override_material(0, mat)
	parent.add_child(mi)
	return mi

## QA — FİGÜR–ZEMİN SONDASI BAĞLANTISI.
##
## Sonda "oyuncunun bakması gereken şey" ile "arkasındaki yüzey" arasındaki
## kontrastı ölçer. Hangi düğümün kahraman olduğunu oyundan başkası bilemez:
## burada kahraman tahtadaki EŞYALARDIR. Tahta, tezgâh, süsleme ve HUD dışarıda
## kalır — onlar zemindir, zaten kıyaslamanın öbür tarafıdır.
func qa_figure_nodes() -> Array:
	var out: Array = []
	for g in grid:
		if g != null and g.has("node") and is_instance_valid(g["node"]):
			out.append(g["node"])
	return out


## "+ SANDIK" DÜĞMESİNİN KAPISI — ARTIK BEDELLİ.
##
## ÖLÇÜLEN KUSUR: düğme `spawn_new()`'u doğrudan çağırıyordu; bedelsiz ve
## sınırsız. Sonuç: sandığın günlük şarjı, saksının 45 saniyelik büyümesi ve
## fırının 8 coin'i **hiçbir şey ifade etmiyordu** — oyuncu düğmeye basıp
## tahtayı istediği kadar doldurabiliyordu. Kıtlık yoksa KARAR da yoktur;
## sahibinin "oyun mantığı çok zayıf" eleştirisinin ölçülebilir karşılığı buydu.
##
## Düğme artık sandığın hakkını harcar. Rastgele zincir vermesi KORUNDU:
## jeneratörler SEÇİLİ zincir verir, düğme RASTGELE — yani şarj "kontrol"
## satın alır. İki kanal arasında gerçek bir tercih doğar.
func spawn_requested() -> bool:
	if day_done:
		return false
	var _s := _ana_sandik()
	if int(_s.get("sarj", 0)) <= 0:
		# İKİNCİ YOL: günlük hak bitti ama enerji varsa oyun durmaz.
		# "Yarın gel" bir duvardır; "beklersen bedava, acelen varsa enerji"
		# bir karardır.
		if eko != null and eko.harca(ENERJI_SANDIK):
			if not spawn_new():
				eko.enerji_ekle(ENERJI_SANDIK)   # tahta doluysa enerji İADE
				get_tree().call_group("hud", "flash_merge", tr("MKT_F_COUNTER_FULL"))
				_play(0, 0.6)
				return false
			get_tree().call_group("hud", "flash_merge",
				tr("MKT_F_ENERGY_SPENT") % [ENERJI_SANDIK, eko.enerji()])
			_check_deadlock()
			return true
		get_tree().call_group("hud", "flash_merge", tr("MKT_F_CRATE_NO_ENERGY"))
		_play(0, 0.6)
		return false
	if not spawn_new():
		get_tree().call_group("hud", "flash_merge", tr("MKT_F_COUNTER_FULL"))
		_play(0, 0.6)
		return false
	_s["sarj"] = int(_s.get("sarj", 0)) - 1
	SaveBus.set_value(_jen_anahtar(_s), int(_s["sarj"]))
	_jen_pipleri_yenile()
	# SIKIŞMA DENETİMİ — denetimde eksik bulundu.
	# Jeneratöre dokunma yolu (`_tap_jen`) bunu
	# çağırıyordu, "+SANDIK" çağırmıyordu. Oyuncu düğmeyle son boş hücreyi
	# doldurup birleşecek çift bırakmazsa "HAMLE YOK" uyarısı HİÇ çıkmıyordu;
	# sıkışma ancak bir sonraki satışta görülüyor, o an ise sayaç yanlış.
	_check_deadlock()
	return true


## ═══════════════════════════════════════════════════════════════════════════
## PARA GİDERLERİ — kaynağı olan her paranın gideri de var
## ═══════════════════════════════════════════════════════════════════════════
##
## Gideri olmayan para birikir ve anlamsızlaşır: oyuncu kazandığını görür ama
## kazanmanın bir karşılığı olmaz. Üç paranın da tek ve NET bir işi var.

## ELMAS → anında tam enerji. Sert paranın işi BEKLEMEYİ SATIN ALMAKTIR.
func elmasla_enerji() -> bool:
	if eko == null:
		return false
	if eko.enerji() >= EKONOMI.ENERJI_MAX:
		get_tree().call_group("hud", "flash_merge", tr("MKT_F_ENERGY_FULL"))
		return false
	if not eko.ode("elmas", ELMAS_ENERJI):
		get_tree().call_group("hud", "flash_merge", tr("MKT_F_NO_GEMS"))
		_play(0, 0.6)
		return false
	eko.enerji_ekle(EKONOMI.ENERJI_MAX)
	get_tree().call_group("hud", "flash_merge", tr("MKT_F_ENERGY_REFILL") % ELMAS_ENERJI)
	_play(2, 1.3)
	return true


## MALZEME → +1 günlük sandık hakkı. İnşa malzemesinin işi KAPASİTE ALMAKTIR.
func malzemeyle_hak() -> bool:
	if eko == null:
		return false
	if not eko.ode("malzeme", MALZEME_HAK):
		get_tree().call_group("hud", "flash_merge", tr("MKT_F_NO_PARTS"))
		_play(0, 0.6)
		return false
	var sd := _ana_sandik()
	if sd.is_empty():
		return false
	sd["sarj"] = mini(int(sd.get("sarj", 0)) + 1, _mek_maks("sandik"))
	SaveBus.set_value(_jen_anahtar(sd), int(sd["sarj"]))
	_jen_pipleri_yenile()
	get_tree().call_group("hud", "flash_merge", tr("MKT_F_CRATE_CHARGE") % MALZEME_HAK)
	_play(2, 1.15)
	return true


## İLK HAMLE GARANTİSİ — seyrek tahtada kilidi önler.
##
## Aktif zincir 3'ten 5'e çıkınca `aktif_sinir_check` ölçtü: 5 zincir ve
## yalnız 8 eşyayla tahtanın %13,2'sinde birleşebilir ÇİFT YOK. Dolu tahtada
## sorun değil (arz 330/gün) ama tahtanın yeni boşaldığı an tam olarak bu
## hâldir — ve oyuncu o anda hiçbir şey yapamaz.
##
## Kural: birleşme mümkün DEĞİLSE, rastgele zincir yerine tahtada YALNIZ
## duran bir kademe-0 eşyanın zinciri doğar; çift hemen oluşur. Öyle bir
## eşya yoksa rastgele seçilir — bir sonraki çağrı onu yalnız görüp
## eşleyeceği için garanti en geç iki doğumda gerçekleşir.
##
## Yalnız RASTGELE kanala uygulanır. Jeneratöre dokunmak KENDİ zincirini
## vermeye devam eder: jeneratörün kimliği tam olarak budur ve onu duruma
## göre değiştirmek oyuncunun kurduğu güveni bozar.
func _arz_zinciri() -> int:
	if _any_merge_possible():
		return _aktif_zincir()
	var yalniz: Array[int] = []
	for i in grid.size():
		if grid[i] == null or (grid[i] as Dictionary).has("gen"):
			continue
		if int(grid[i].get("tier", -1)) == 0:
			yalniz.append(int(grid[i]["chain"]))
	if yalniz.is_empty():
		return _aktif_zincir()
	return yalniz[randi() % yalniz.size()]


func spawn_new() -> bool:
	var empties: Array = []
	for i in grid.size():
		if grid[i] == null:
			empties.append(i)
	if empties.is_empty():
		return false
	spawn_at(empties[randi() % empties.size()], 0, _arz_zinciri())
	_hamle()
	_play(0, 1.0)
	return true

func tap_cell(i: int) -> void:
	if day_done or i < 0 or i >= grid.size():
		return
	if grid[i] == null:
		_select(-1)
		return
	if grid[i].has("gen"):
		# Hangi jeneratöre dokunulduğu HÜCREDE yazılı. Eskiden `kind`
		# mekaniğe eşlenip tek örneğe gidiliyordu; aynı mekanikten iki
		# örnek olunca o yol ikisini de birinciye yönlendirirdi.
		_tap_jen(int(grid[i].get("jen", -1)))
		return
	if selected == -1 or selected == i:
		_select(i if selected != i else -1)
		return
	if _birlesebilir(selected, i):
		_merge(selected, i)
	else:
		_select(i)

## İKİ HÜCRE BİRLEŞEBİLİR Mİ — TÜRÜN TEMEL KURALI, TEK YERDE.
##
## ═══════════════════════════════════════════════════════════════════════════
## KOMŞULUK ŞARTI KALDIRILDI (2026-08-19) — HESAPLA
## ═══════════════════════════════════════════════════════════════════════════
##
## Eskiden birleşme için iki eşyanın YAN YANA olması gerekiyordu
## (`_adjacent()`, Manhattan mesafesi 1). Ticari birleştirme oyunlarında böyle
## bir şart YOKTUR: eşya tahtanın herhangi bir yerinden alınıp herhangi bir
## eşinin üstüne bırakılır. Şart, türün temel fiilini kapatıyordu.
##
## BEDELİ ÖLÇÜLDÜ. Açılış tahtası 6 eşyayı 25 hücreye rastgele dağıtıyor ve her
## eşyanın zinciri 3'ten rastgele seçiliyor. 400.000 denemelik benzetim:
##
##     komşuluk şartı VARKEN  → oyunların %49,3'ü SIFIR HAMLEYLE açılıyor
##     komşuluk şartı YOKKEN  → %0,0
##
## İkinci sonuç şansa bağlı değil, güvercin yuvası ilkesi: 6 eşya 3 zincire
## dağıtılırsa en az ikisi aynı zincirdedir. Yani şartı kaldırmak "ilk hamle
## garanti" bulgusunu da tek başına çözüyor.
##
## Kural TEK BİR YERDE tanımlı olmalı: dokunma yolu, sürükleme yolu ve tıkanma
## denetimi aynı fonksiyonu çağırır. Üç ayrı kopya olsaydı biri güncellenmeden
## kalır ve tıkanma denetimi oyuncunun yapabildiği hamleyi göremezdi.
func _birlesebilir(a: int, b: int) -> bool:
	if a < 0 or b < 0 or a == b or a >= grid.size() or b >= grid.size():
		return false
	if grid[a] == null or grid[b] == null:
		return false
	if grid[a].has("gen") or grid[b].has("gen"):
		return false
	if int(grid[a]["tier"]) != int(grid[b]["tier"]):
		return false
	if int(grid[a]["chain"]) != int(grid[b]["chain"]):
		return false
	return int(grid[b]["tier"]) < CHAIN_LEN - 1


## Komşuluk — artık BİRLEŞME kuralı değil. Yalnız tanı/test amaçlı duruyor.
func _adjacent(a: int, b: int) -> bool:
	var ax := a % SIZE
	var az := a / SIZE
	var bx := b % SIZE
	var bz := b / SIZE
	return absi(ax - bx) + absi(az - bz) == 1

func _merge(from: int, to: int) -> void:
	var new_tier: int = grid[to]["tier"] + 1
	var chain_i: int = grid[to]["chain"]
	(grid[from]["node"] as Node).queue_free()
	(grid[to]["node"] as Node).queue_free()
	grid[from] = null
	grid[to] = null
	spawn_at(to, new_tier, chain_i)
	gorev_ilerlet("birlesme")
	if new_tier > best_tier:
		gorev_ilerlet("kademe")
	# ── KOMBO ÇARPANI ÖLÜ KODDU — MEKANİZMASI BULUNDU ───────────────────────
	#
	# `chain` her birleşmede artıyordu ama `_merge()` sonunda `_select(-1)`
	# çağrılıyor, `_select()` de `chain = 0 if i == -1 else chain` satırıyla
	# onu SIFIRLIYORDU. Yani puanlama anında `chain` her zaman 1'di ve
	# `score += (kademe+1) * 10 * chain` çarpanı hiç çalışmıyordu.
	#
	# Kombo artık ZAMANA bağlı: art arda ve hızlı yapılan birleşmeler birikir,
	# duraklayınca sıfırlanır. Sıfırlamayı seçime bağlamak yanlıştı — seçim
	# birleşmenin kendi akışının parçası, oyuncunun ritminin değil.
	var simdi := float(Time.get_ticks_msec()) * 0.001
	if simdi - _son_birlesme <= KOMBO_PENCERE:
		chain += 1
	else:
		chain = 1
	_son_birlesme = simdi
	score += (new_tier + 1) * 10 * chain
	_hamle()
	_select(-1)
	Vfx.burst(self, _cell_pos(to) + Vector3.UP, Color("#FFC857"), "star")
	var bildirim := _item_name(chain_i, new_tier)
	if chain >= 2:
		bildirim = "%s  ×%d" % [bildirim, chain]
	get_tree().call_group("hud", "flash_merge", bildirim)
	# merge sesi: 3 varyanttan rastgele + zincirle tırmanan pitch (tekdüzelik kırıcı)
	# PERDE HEM KADEMEYE HEM KOMBOYA BAĞLI: kombo görünmezse oyuncu onu
	# öğrenemez, öğrenemezse peşine düşmez. Duyulabilir olması şart.
	# Zincirin kendi malzeme sesi; harita yoksa eski arayüz havuzuna düşülür.
	if not _zincir_sesi_cal(chain_i, new_tier, chain):
		_play([1, 3, 4][randi() % 3],
			  clampf(0.9 + float(new_tier) * 0.12 + float(chain - 1) * 0.09, 0.9, 2.2))
	if new_tier >= 5:   # İMZA AN: Burger ve üstü birleşmeler ekranı ısıtır
		_glow.pulse(Color("#FFB84A"), 0.24 + 0.05 * float(new_tier - 5), 1.0)
		_juice_extra_burst(new_tier)
	if new_tier > best_tier:
		best_tier = new_tier
		SaveBus.set_value("best_tier", best_tier)
	_check_deadlock()
	# ── HİKÂYE BİRLEŞTİRMEDEN SONRA GELİR ───────────────────────────────────
	#
	# ÖNCEDEN: hikâye paneli `on_play` içinde, yani OYNA'ya basar basmaz
	# açılıyordu. Oyuncu tek bir taş bile birleştirmeden üç satır diyalog
	# okuyordu ve o anda henüz ne oynadığını bilmiyordu.
	#
	# EMSALE BAKILDI, KARAR ORADAN GELDİ (kullanıcı talimatı: "emsallerinde
	# nasılsa öyle olsun"):
	#   · Merge Mansion — açılışta doğrudan tahtaya girilir; kaynaklara göre
	#     "ilk yapacağın şeylerden biri nesneleri sürükleyip birleştirmek".
	#     Hikâye ilerledikçe açılır.
	#   · Gossip Harbor — hikâye sahneleri GÖREV TAMAMLANINCA gelir; yani
	#     hikâye oynamanın ÖDÜLÜDÜR, önündeki kapı değil.
	# Ayrıca sektör ölçütü: "aha" anı 90 saniyeyi geçerse oyuncuların önemli
	# kısmı ikinci oturuma dönmüyor.
	#
	# HİKÂYE SİLİNMEDİ, SIRASI DEĞİŞTİ. `maybe_show_story()` kendi içinde
	# "bu bölüm görüldü mü" maskesine bakıyor, bu yüzden her birleştirmede
	# çağrılması güvenli — bir kez gösterip susar.
	maybe_show_story()

func _juice_extra_burst(tier: int) -> void:
	for i in mini(tier - 3, 4):
		Vfx.burst(self, Vector3(randf_range(-2.5, 2.5), 1.2, randf_range(-2.5, 2.5)),
			_confetti_color(tier), "star")

## Tier renkli konfeti — üst seviye birleşme kutlaması.
func _confetti_color(tier: int) -> Color:
	var pal := [Color("#FFC857"), Color("#FF8A5C"), Color("#FF6B9A")]
	return pal[tier % pal.size()]

## RESTORASYON KATMANI: her kilometre-taşı gününde dükkâna kalıcı yeni güzellik gelir.
## Oyuncunun emeği mekâna işler — merge-shop türünün asıl bağ kurma döngüsü.
func _resto_level() -> int:
	var lvl := 0
	for d in RESTO_DAYS:
		if day >= int(d):
			lvl += 1
	return lvl

func _apply_restoration(announce: bool) -> void:
	var lvl := _resto_level()
	var had := -1
	if _resto_root:
		had = int(_resto_root.get_meta("lvl", 0))
		_resto_root.queue_free()
	_resto_root = Node3D.new()
	_resto_root.set_meta("lvl", lvl)
	add_child(_resto_root)
	if lvl >= 1:   # Gün 2 — duvara iki renkli tablo
		for i in 2:
			_wall_art(Vector3(-4.6 + i * 9.2, 3.1, -7.88), [Color("#F0A030"), Color("#7FC8F5")][i])
	if lvl >= 2:   # Gün 3 — tezgah köşelerine çiçek saksıları
		for x in [-4.6, 4.6]:
			_floor_plant(Vector3(float(x), -0.5, 4.6))
	if lvl >= 3:   # Gün 5 — raf üstüne parlayan akvaryum
		_aquarium(Vector3(-4.2, 2.74, -7.9))
	if lvl >= 4:   # Gün 7 — onur plaketi
		_wall_art(Vector3(0.0, 3.15, -7.88), Color("#FFD166"), true)
	if lvl >= 6:   # Gün 12 — kaldırım fenerleri (sokak ısınıyor)
		for x in [-5.4, 5.4]:
			var pole := MeshInstance3D.new()
			var plm := CylinderMesh.new()
			plm.top_radius = 0.05
			plm.bottom_radius = 0.08
			plm.height = 2.4
			pole.mesh = plm
			pole.position = Vector3(float(x), 0.65, 5.6)
			var plmat := StandardMaterial3D.new()
			plmat.albedo_color = Color("#2E3440")
			pole.set_surface_override_material(0, plmat)
			_resto_root.add_child(pole)
			var head := MeshInstance3D.new()
			var hm2 := SphereMesh.new()
			hm2.radius = 0.16
			hm2.height = 0.32
			hm2.radial_segments = 8
			hm2.rings = 4
			head.mesh = hm2
			head.position = Vector3(float(x), 1.95, 5.6)
			var hmat2 := StandardMaterial3D.new()
			hmat2.albedo_color = Color("#FFE2A8")
			hmat2.emission_enabled = true
			hmat2.emission = Color("#FFD9A0")
			hmat2.emission_energy_multiplier = 2.0
			hmat2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			head.set_surface_override_material(0, hmat2)
			_resto_root.add_child(head)
	if lvl >= 7:   # Gün 14 — vitrin tentesi (kırmızı-beyaz çizgili)
		for k in 6:
			var seg := MeshInstance3D.new()
			var sgm := BoxMesh.new()
			sgm.size = Vector3(1.05, 0.06, 1.0)
			seg.mesh = sgm
			seg.position = Vector3(-2.65 + float(k) * 1.06, 4.05, -7.2)
			seg.rotation_degrees = Vector3(18.0, 0.0, 0.0)
			var sgmat := StandardMaterial3D.new()
			sgmat.albedo_color = Color("#E05858") if k % 2 == 0 else Color("#F5F7FC")
			seg.set_surface_override_material(0, sgmat)
			_resto_root.add_child(seg)
	if lvl >= 8:   # Gün 17 — kaldırım çiçeklikleri
		for x in [-3.2, 3.2]:
			var box2 := MeshInstance3D.new()
			var bxm := BoxMesh.new()
			bxm.size = Vector3(1.4, 0.36, 0.5)
			box2.mesh = bxm
			box2.position = Vector3(float(x), -0.35, 5.6)
			var bxmat := StandardMaterial3D.new()
			bxmat.albedo_color = Color("#8A5A3B")
			box2.set_surface_override_material(0, bxmat)
			_resto_root.add_child(box2)
			for f in 4:
				var fl := MeshInstance3D.new()
				var flm := SphereMesh.new()
				flm.radius = 0.1
				flm.height = 0.2
				flm.radial_segments = 6
				flm.rings = 3
				fl.mesh = flm
				fl.position = Vector3(float(x) - 0.5 + float(f) * 0.33, -0.08, 5.6)
				var flmat := StandardMaterial3D.new()
				flmat.albedo_color = [Color("#F26B7A"), Color("#FFD166"), Color("#FF6BC8"), Color("#7FC8F5")][f]
				fl.set_surface_override_material(0, flmat)
				_resto_root.add_child(fl)
	if lvl >= 9:   # Gün 20 — raf üstü kuş yuvası + kuşlar
		var nest := MeshInstance3D.new()
		var nm2 := CylinderMesh.new()
		nm2.top_radius = 0.26
		nm2.bottom_radius = 0.18
		nm2.height = 0.16
		nest.mesh = nm2
		nest.position = Vector3(4.4, 3.62, -7.9)
		var nmat := StandardMaterial3D.new()
		nmat.albedo_color = Color("#8A6A42")
		nest.set_surface_override_material(0, nmat)
		_resto_root.add_child(nest)
		for b in 2:
			var bird := MeshInstance3D.new()
			var bmm := SphereMesh.new()
			bmm.radius = 0.09
			bmm.height = 0.16
			bmm.radial_segments = 8
			bmm.rings = 4
			bird.mesh = bmm
			bird.position = Vector3(4.3 + float(b) * 0.2, 3.78, -7.9)
			var bmat3 := StandardMaterial3D.new()
			bmat3.albedo_color = [Color("#7FC8F5"), Color("#FFD166")][b]
			bird.set_surface_override_material(0, bmat3)
			_resto_root.add_child(bird)
	if lvl >= 10:   # Gün 23 — üçüncü raf + ekstra kavanoz sırası
		var shelf3 := MeshInstance3D.new()
		var s3m := BoxMesh.new()
		s3m.size = Vector3(13.0, 0.25, 0.9)
		shelf3.mesh = s3m
		shelf3.position = Vector3(0.0, 1.45, -7.9)
		var s3mat := StandardMaterial3D.new()
		s3mat.albedo_color = Color("#B96F49")
		shelf3.set_surface_override_material(0, s3mat)
		_resto_root.add_child(shelf3)
		for k in 8:
			var jar2 := MeshInstance3D.new()
			var j2m := CylinderMesh.new()
			j2m.top_radius = 0.18
			j2m.bottom_radius = 0.18
			j2m.height = 0.4
			jar2.mesh = j2m
			jar2.position = Vector3(-4.9 + float(k) * 1.4, 1.78, -7.9)
			var j2mat := StandardMaterial3D.new()
			j2mat.albedo_color = [Color("#E05858"), Color("#F0A030"), Color("#8FBF5A"), Color("#7FC8F5")][k % 4]
			jar2.set_surface_override_material(0, j2mat)
			_resto_root.add_child(jar2)
	if lvl >= 11:   # Gün 26 — parlayan sokak tabelası: BİBO MARKET
		var board := MeshInstance3D.new()
		var brm := BoxMesh.new()
		brm.size = Vector3(4.6, 0.9, 0.14)
		board.mesh = brm
		board.position = Vector3(0.0, 4.35, -7.7)
		var brmat := StandardMaterial3D.new()
		brmat.albedo_color = Color("#2E3440")
		board.set_surface_override_material(0, brmat)
		_resto_root.add_child(board)
		var txt := Label3D.new()
		txt.text = "BİBO MARKET"
		txt.font_size = 120
		txt.modulate = Color("#FFD166")
		txt.outline_size = 6   # 3B tabela: kontur/yazı oranı ~%10
		txt.outline_modulate = Color("#7A5230")
		txt.position = Vector3(0.0, 4.35, -7.6)
		txt.pixel_size = 0.006
		_resto_root.add_child(txt)
	if lvl >= 12:   # Gün 30 — zafer çelengi + altın saat dekoru (dükkân efsane oldu)
		var wreath := MeshInstance3D.new()
		var wm2 := TorusMesh.new()
		wm2.inner_radius = 0.4
		wm2.outer_radius = 0.62
		wreath.mesh = wm2
		wreath.position = Vector3(0.0, 3.15, -7.82)
		var wmat2 := StandardMaterial3D.new()
		wmat2.albedo_color = Color("#6FA84E")
		wreath.set_surface_override_material(0, wmat2)
		_resto_root.add_child(wreath)
		for k in 6:
			var berry := MeshInstance3D.new()
			var bem := SphereMesh.new()
			bem.radius = 0.07
			bem.height = 0.14
			bem.radial_segments = 6
			bem.rings = 3
			berry.mesh = bem
			var ang := TAU * float(k) / 6.0
			berry.position = Vector3(cos(ang) * 0.5, 3.15 + sin(ang) * 0.5, -7.78)
			var bemat := StandardMaterial3D.new()
			bemat.albedo_color = Color("#FFD166") if k % 2 == 0 else Color("#E05858")
			bemat.emission_enabled = true
			bemat.emission = bemat.albedo_color
			bemat.emission_energy_multiplier = 0.6
			berry.set_surface_override_material(0, bemat)
			_resto_root.add_child(berry)
	# ── RENK DENETİMİ: YANLIŞ ALARM, GEREKÇESİ ─────────────────────────
	# `tools/qa/renk.py` bu bloğu aday gösteriyor çünkü içinde hem kırmızı
	# hem yeşil var ve blok bir `if`in gövdesinde. Ama bu flamalar SÜS:
	# dört renk `k % 4` ile SIRAYLA dağıtılıyor, hiçbir DURUMU anlatmıyor.
	# Kırmızı-yeşil kuralı durum bilgisi için geçerlidir; dekoratif palet
	# kısıtlanamaz, yoksa oyunlar iki renk eksik kalır.
	# renk-denetimi: süs — durum bilgisi değil, dekoratif palet.
	if lvl >= 5:   # Gün 10 — ön flama dizisi
		for k in 9:
			var t := float(k) / 8.0
			var flag := MeshInstance3D.new()
			var fm2 := PrismMesh.new()
			fm2.size = Vector3(0.3, 0.34, 0.02)
			flag.mesh = fm2
			flag.rotation_degrees = Vector3(180, 0, 0)
			flag.position = Vector3(lerpf(-5.5, 5.5, t), 4.5 - sin(t * PI) * 0.35, 5.2)
			var fmat3 := StandardMaterial3D.new()
			fmat3.albedo_color = [Color("#FF6B57"), Color("#FFC857"), Color("#8FBF5A"), Color("#57A8C8")][k % 4]
			fmat3.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			flag.set_surface_override_material(0, fmat3)
			_resto_root.add_child(flag)
	if announce and lvl > had and had >= 0:
		get_tree().call_group("hud", "flash_merge", tr("MKT_F_SHOP_PRETTIER"))
		if _glow:
			_glow.pulse(Color("#8FBF5A"), 0.30, 1.2)
		_play(2, 1.4)

func _wall_art(pos: Vector3, col: Color, gold_frame := false) -> void:
	var frame := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(1.15, 0.9, 0.06)
	frame.mesh = fm
	frame.position = pos
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color("#FFD166") if gold_frame else Color("#8A5A3B")
	frame.set_surface_override_material(0, fmat)
	_resto_root.add_child(frame)
	var art := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(0.95, 0.7, 0.02)
	art.mesh = am
	art.position = pos + Vector3(0, 0, 0.05)
	var amat := StandardMaterial3D.new()
	amat.albedo_color = col
	art.set_surface_override_material(0, amat)
	_resto_root.add_child(art)

func _floor_plant(pos: Vector3) -> void:
	var pot := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.34
	pm.bottom_radius = 0.26
	pm.height = 0.5
	pot.mesh = pm
	pot.position = pos + Vector3(0, 0.25, 0)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color("#C96F45")
	pot.set_surface_override_material(0, pmat)
	_resto_root.add_child(pot)
	for g in 4:
		var leaf := MeshInstance3D.new()
		var lm := SphereMesh.new()
		lm.radius = 0.24
		lm.height = 0.48
		lm.radial_segments = 8
		lm.rings = 4
		leaf.mesh = lm
		leaf.position = pos + Vector3(randf_range(-0.18, 0.18), 0.6 + randf_range(0.0, 0.2), randf_range(-0.15, 0.15))
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color("#6FA84E")
		leaf.set_surface_override_material(0, lmat)
		_resto_root.add_child(leaf)

func _aquarium(pos: Vector3) -> void:
	var tank := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(1.3, 0.62, 0.5)
	tank.mesh = tm
	tank.position = pos
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.35, 0.8, 0.9, 0.5)
	tmat.emission_enabled = true
	tmat.emission = Color("#57E3FF")
	tmat.emission_energy_multiplier = 0.5
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tank.set_surface_override_material(0, tmat)
	_resto_root.add_child(tank)
	for f in 3:
		var fish := MeshInstance3D.new()
		var fim := SphereMesh.new()
		fim.radius = 0.07
		fim.height = 0.1
		fim.radial_segments = 8
		fim.rings = 4
		fish.mesh = fim
		fish.position = pos + Vector3(randf_range(-0.4, 0.4), randf_range(-0.15, 0.15), 0.0)
		var fmat2 := StandardMaterial3D.new()
		fmat2.albedo_color = [Color("#FF8A5C"), Color("#FFD166"), Color("#F26B7A")][f]
		fmat2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fish.set_surface_override_material(0, fmat2)
		_resto_root.add_child(fish)

## ═══════════════════════════════════════════════════════════════════════════
## JENERATÖRLER — kurulum, dokunma, şarj, pip
## ═══════════════════════════════════════════════════════════════════════════

## Jeneratörün oturacağı tercih edilen hücre. Eskiden sabit yazılıydı
## (sandık 12, saksı 7, fırın 17) ve bunlar 5×5 tahtanın ORTA SÜTUNUYDU;
## tahta 7×7'ye çıkınca sandık ortadan kaydı, çünkü 7×7'nin ortası 24.
## Artık SIZE'den türüyor: merkez + dört çapraz komşu (beşli zar deseni).
func _jen_tercih(idx: int) -> int:
	var orta := SIZE * SIZE / 2
	var ofset := [0, -SIZE - 1, -SIZE + 1, SIZE - 1, SIZE + 1,
		-SIZE, SIZE, -1, 1]
	var o: int = int(ofset[idx % ofset.size()])
	var h := orta + o
	return h if h >= 0 and h < SIZE * SIZE else orta


## Tercih dolu ise TERCİHE EN YAKIN boş hücre. Önceki sürüm indeks 0'dan
## itibaren ilk boşu alıyordu ve jeneratör tahtanın köşesine kaçıyordu —
## beşli zar deseni bozuluyor, iki jeneratör üst üste biniyordu. Görselde
## "Kasa" sol üst köşede çıktığı için fark edildi.
func _free_gen_cell(prefer: int) -> int:
	if prefer >= 0 and prefer < grid.size() and grid[prefer] == null:
		return prefer
	var px := prefer % SIZE
	var pz := prefer / SIZE
	var en_iyi := -1
	var en_yakin := 1 << 30
	for i in grid.size():
		if grid[i] != null:
			continue
		var d := absi(i % SIZE - px) + absi(i / SIZE - pz)
		if d < en_yakin:
			en_yakin = d
			en_iyi = i
	return en_iyi


## Etkin bölgenin jeneratörlerini kurar. Sayı VERİDEN gelir, sabit değil.
func _jenler_kur() -> void:
	var tanimlar: Array = []
	for j in _jeneratorler:
		if j is Dictionary and int(j.get("bolge", -1)) == bolge:
			tanimlar.append(j)
	# ── YENİDEN KURMA, AYNIYSA DOKUNMA ────────────────────────────────────
	# `_bolge_uygula()` bölge değişmese de çağrılabiliyor. Her çağrıda
	# jeneratörleri söküp yeniden koymak, tahtada o sırada eşya varsa
	# tercih hücrelerini kaçırıp deseni bozuyordu — iki koşu iki farklı
	# yerleşim üretiyordu. Takım aynıysa hiçbir şey yapılmaz.
	if not tanimlar.is_empty() and _jenler.size() == tanimlar.size():
		var ayni := true
		for i in tanimlar.size():
			if String((_jenler[i] as Dictionary).get("kimlik", "")) \
					!= String((tanimlar[i] as Dictionary).get("id", "")):
				ayni = false
				break
		if ayni:
			_jenler_tamamla()   # eksik kalan varsa yalnız onu yerleştir
			return
	if tanimlar.is_empty():
		tanimlar = [{"id": "b0_sandik", "mekanik": "sandik", "yuva": 0,
				"ad": "Sandık", "renk": "#C9803E"},
			{"id": "b0_saksi", "mekanik": "saksi", "yuva": 1,
				"ad": "Fide Saksısı", "renk": "#8FBF5A"},
			{"id": "b0_firin", "mekanik": "firin", "yuva": 2,
				"ad": "Fırın", "renk": "#FF8A3E"}]
	# Tahtada duran eski jeneratörler temizlenir — bölge değişiminde
	# kalırlarsa ölü hücre olurlar (aynı tuzağın jeneratör hâli).
	for j in _jenler:
		var c := int((j as Dictionary).get("cell", -1))
		if c >= 0 and c < grid.size() and grid[c] != null and grid[c].has("gen"):
			var n = grid[c]["node"]
			if is_instance_valid(n):
				(n as Node).queue_free()
			grid[c] = null
	_jenler.clear()
	for i in tanimlar.size():
		var t: Dictionary = tanimlar[i]
		var cell := _free_gen_cell(_jen_tercih(i))
		if cell < 0:
			continue   # tahta tıka basa dolu — satıştan sonra yeniden denenir
		var mek := String(t.get("mekanik", "sandik"))
		var renk := Color(String(t.get("renk", "#C9803E")))
		var node := Node3D.new()
		node.position = _cell_pos(cell) + Vector3(0.0, 0.15, 0.0)
		add_child(node)
		match mek:
			"saksi": _jen_govde_saksi(node, renk)
			"firin": _jen_govde_firin(node, renk)
			_:       _jen_govde_sandik(node, renk)
		_jen_ornek(node, int(_aktif[int(t.get("yuva", i)) % _aktif.size()]))
		grid[cell] = {"chain": int(t.get("yuva", i)), "tier": -1, "node": node,
			"gen": true, "kind": mek, "jen": i}
		var maks := _mek_maks(mek)
		var j := {"kimlik": String(t.get("id", t.get("kimlik", "jen%d" % i))), "mekanik": mek,
			"yuva": int(t.get("yuva", i)), "ad": String(t.get("ad", "")),
			"renk": renk, "cell": cell, "sarj": 0, "t": 0.0}
		if maks > 0:
			j["sarj"] = clampi(int(SaveBus.get_value(_jen_anahtar(j), maks)), 0, maks)
		_jenler.append(j)
		_jen_pip_yenile(_jenler.size() - 1)


## Tahtada eksik kalan jeneratörü yerleştirir (tıka basa dolu tahtada
## kurulamamış olabilir). Her satıştan/gün dönüşünden sonra çağrılır.
func _jenler_tamamla() -> void:
	for i in _jenler.size():
		var j: Dictionary = _jenler[i]
		var c := int(j.get("cell", -1))
		if c >= 0 and c < grid.size() and grid[c] != null and grid[c].has("gen"):
			continue
		var cell := _free_gen_cell(_jen_tercih(i))
		if cell < 0:
			continue
		var node := Node3D.new()
		node.position = _cell_pos(cell) + Vector3(0.0, 0.15, 0.0)
		add_child(node)
		match String(j.get("mekanik", "sandik")):
			"saksi": _jen_govde_saksi(node, j.get("renk", Color.WHITE))
			"firin": _jen_govde_firin(node, j.get("renk", Color.WHITE))
			_:       _jen_govde_sandik(node, j.get("renk", Color.WHITE))
		_jen_ornek(node, int(_aktif[int(j.get("yuva", i)) % _aktif.size()]))
		grid[cell] = {"chain": int(j.get("yuva", i)), "tier": -1, "node": node,
			"gen": true, "kind": String(j.get("mekanik", "sandik")), "jen": i}
		j["cell"] = cell
		_jen_pip_yenile(i)


## ---- gövdeler: üç mekaniğin görünüşü (içerik, mantık değil) ----

## SANDIK: kehribar erzak sandığı — kapak + yeşil kayış.
func _jen_govde_sandik(node: Node3D, renk: Color) -> void:
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.0, 0.7, 1.0)
	box.mesh = bm
	box.position = Vector3(0.0, 0.35, 0.0)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = renk
	bmat.roughness = 0.85
	box.set_surface_override_material(0, bmat)
	node.add_child(box)
	var lid := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(1.08, 0.16, 1.08)
	lid.mesh = lm
	lid.position = Vector3(0.0, 0.76, 0.0)
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = renk.darkened(0.25)
	lid.set_surface_override_material(0, lmat)
	node.add_child(lid)
	var strap := MeshInstance3D.new()
	var sm2 := BoxMesh.new()
	sm2.size = Vector3(0.16, 0.74, 1.02)
	strap.mesh = sm2
	strap.position = Vector3(0.0, 0.37, 0.0)
	var smat2 := StandardMaterial3D.new()
	smat2.albedo_color = renk.lightened(0.35)
	strap.set_surface_override_material(0, smat2)
	node.add_child(strap)


## FİDE SAKSISI: terrakota saksı — zamanla şarj olur.
func _jen_govde_saksi(node: Node3D, renk: Color) -> void:
	var pot := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.42
	pm.bottom_radius = 0.3
	pm.height = 0.5
	pot.mesh = pm
	pot.position = Vector3(0.0, 0.25, 0.0)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color("#C96F45")
	pot.set_surface_override_material(0, pmat)
	node.add_child(pot)
	var soil := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.38
	sm.bottom_radius = 0.38
	sm.height = 0.06
	soil.mesh = sm
	soil.position = Vector3(0.0, 0.5, 0.0)
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color("#5A4632")
	soil.set_surface_override_material(0, smat)
	node.add_child(soil)
	for k in 3:
		var sprout := MeshInstance3D.new()
		var spm := SphereMesh.new()
		spm.radius = 0.08
		spm.height = 0.16
		spm.radial_segments = 6
		spm.rings = 3
		sprout.mesh = spm
		sprout.position = Vector3(-0.18 + float(k) * 0.18, 0.58, 0.0)
		var spmat := StandardMaterial3D.new()
		spmat.albedo_color = renk
		sprout.set_surface_override_material(0, spmat)
		node.add_child(sprout)


## FIRIN: taş kubbe + kor ağzı — coin yakar.
func _jen_govde_firin(node: Node3D, renk: Color) -> void:
	var dome := MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 0.5
	dm.height = 0.7
	dome.mesh = dm
	dome.position = Vector3(0.0, 0.3, 0.0)
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color("#8A8F9C")
	dmat.roughness = 0.9
	dome.set_surface_override_material(0, dmat)
	node.add_child(dome)
	var mouth := MeshInstance3D.new()
	var mm := BoxMesh.new()
	mm.size = Vector3(0.34, 0.26, 0.2)
	mouth.mesh = mm
	mouth.position = Vector3(0.0, 0.24, 0.42)
	var mmat := StandardMaterial3D.new()
	mmat.albedo_color = renk.darkened(0.2)
	mmat.emission_enabled = true
	mmat.emission = renk
	mmat.emission_energy_multiplier = 1.2
	mouth.set_surface_override_material(0, mmat)
	node.add_child(mouth)
	var chimney := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.09
	cm.bottom_radius = 0.11
	cm.height = 0.35
	chimney.mesh = cm
	chimney.position = Vector3(0.14, 0.72, -0.1)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color("#5A6270")
	chimney.set_surface_override_material(0, cmat)
	node.add_child(chimney)


## ÜRETTİĞİNİ ÜSTÜNDE TAŞI — hangi jeneratör hangi zinciri besliyor.
##
## Bölge başına 5 jeneratöre çıkınca aynı mekanikten iki örnek oldu: iki
## sandık, iki saksı. Verideki renkler ayrıydı (#C9803E ↔ #B4772F) ama
## 89 piksellik hücrede AYNI görünüyorlar — ekran görüntüsünde fark edildi.
## Zaten renk tek başına bilgi taşıyamaz (XAG kuralı, `renk.py` denetliyor).
##
## Çözüm Travel Town'ınki: jeneratör ürettiği ürünün küçük bir örneğini
## üstünde taşır. Oyuncu "hangisi havuç veriyor" sorusunu BAKMADAN değil,
## bakarak ve okuyarak cevaplar. Yeni varlık gerekmez — zincirin kademe-0
## modeli zaten var.
func _jen_ornek(node: Node3D, zincir: int) -> void:
	var ornek := _item_node(zincir, 0)
	if ornek == null:
		return
	ornek.name = "ornek"
	ornek.scale = Vector3(0.38, 0.38, 0.38)
	ornek.position = Vector3(0.0, 0.94, 0.0)
	node.add_child(ornek)


## ---- şarj göstergesi ----

## ORAN ÇUBUĞU, HAK BAŞINA NOKTA DEĞİL.
##
## Sandıkta zaten böyleydi; saksıda DEĞİLDİ ve `PLANTER_MAX` 3'ten 12'ye
## çıkarılınca saksının üstü 12 noktalı 1,87 birimlik bir tarağa dönüştü —
## hücre 1,6 birim, yani komşu hücrelere taşıyordu. Aynı düzeltmenin
## kopyasını unutmak bu depodaki en pahalı kusur sınıfı; artık TEK çizici var.
## 10 bölme × 0,12 aralık = 1,08 birim; hücre 1,6 birim. Önceki 0,15 aralık
## 1,35 + nokta çapı ≈ hücre genişliği ediyordu ve çubuk komşu hücreye
## taşıyordu — ekran görüntüsünde görüldü.
const JEN_PIP_BOLME := 10

## Çubuk TEK çizim çağrısı. Her nokta ayrı `MeshInstance3D` idi: dört
## şarjlı jeneratör × 10 nokta = 40 çizim çağrısı, yalnız şarj göstergesi
## için. `perf.py` bibo-market'i 570 çizimde ölçtü (bütçe 200) — depo
## genelinde açık bir sorun, ama buradaki payı ucuz kapanıyor.
## `MultiMeshInstance3D` 10 noktayı tek çağrıda çizer: 40 → 4.
func _jen_pip_yenile(idx: int) -> void:
	if idx < 0 or idx >= _jenler.size():
		return
	var j: Dictionary = _jenler[idx]
	var c := int(j.get("cell", -1))
	if c < 0 or c >= grid.size() or grid[c] == null:
		return
	var host: Node3D = grid[c]["node"]
	if not is_instance_valid(host):
		return
	var toplam := _mek_maks(String(j.get("mekanik", "sandik")))
	var eski_cubuk := host.get_node_or_null("pipler")
	if toplam <= 0:
		if eski_cubuk != null:
			eski_cubuk.queue_free()
		return   # fırının şarjı yok — gösterecek bir şey de yok
	var dolu: int = clampi(int(ceil(float(int(j.get("sarj", 0)))
		* float(JEN_PIP_BOLME) / float(toplam))), 0, JEN_PIP_BOLME)

	var mmi: MultiMeshInstance3D
	if eski_cubuk is MultiMeshInstance3D:
		mmi = eski_cubuk as MultiMeshInstance3D
	else:
		if eski_cubuk != null:
			eski_cubuk.queue_free()
		mmi = MultiMeshInstance3D.new()
		mmi.name = "pipler"
		var kure := SphereMesh.new()
		kure.radius = 0.06
		kure.height = 0.12
		kure.radial_segments = 8
		kure.rings = 4
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = kure
		mm.instance_count = JEN_PIP_BOLME
		mmi.multimesh = mm
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.emission_enabled = true
		mat.emission_energy_multiplier = 0.7
		mmi.material_override = mat
		host.add_child(mmi)

	var sonuk := Color(0.25, 0.22, 0.2, 1.0)
	var canli: Color = j.get("renk", Color.WHITE)
	for k in JEN_PIP_BOLME:
		mmi.multimesh.set_instance_transform(k, Transform3D(Basis(), Vector3(
			(float(k) - float(JEN_PIP_BOLME - 1) * 0.5) * 0.12, 1.28, 0.0)))
		mmi.multimesh.set_instance_color(k, canli if k < dolu else sonuk)


func _jen_pipleri_yenile() -> void:
	for i in _jenler.size():
		_jen_pip_yenile(i)


## ---- dokunma ----

func _gen_target(from_cell: int) -> int:
	for i in grid.size():
		if grid[i] == null and _adjacent(from_cell, i):
			return i
	for i in grid.size():
		if grid[i] == null:
			return i
	return -1


## Tek dokunma yolu. Üç mekanik burada AYRILIR, başka hiçbir yerde:
## kaynağı denetle → hedef bul → tüket → doğur → geri bildirim.
func _tap_jen(idx: int) -> void:
	_select(-1)
	if idx < 0 or idx >= _jenler.size():
		return
	var j: Dictionary = _jenler[idx]
	var c := int(j.get("cell", -1))
	if c < 0 or c >= grid.size() or grid[c] == null:
		return
	var host: Node3D = grid[c]["node"]
	var mek := String(j.get("mekanik", "sandik"))
	var maks := _mek_maks(mek)
	var bedel := _mek_bedel(mek)

	if maks > 0 and int(j.get("sarj", 0)) <= 0:
		get_tree().call_group("hud", "flash_merge", tr(
			"MKT_F_SEED_GROWING" if mek == "saksi" else "MKT_F_CRATE_EMPTY"))
		_wobble(host)
		_play(0, 0.6)
		return
	if bedel > 0 and total_coins < bedel:
		get_tree().call_group("hud", "flash_merge", tr("MKT_KILN_NEED") % bedel)
		_wobble(host)
		_play(0, 0.6)
		return
	var target := _gen_target(c)
	if target < 0:
		get_tree().call_group("hud", "flash_merge", tr("MKT_F_COUNTER_FULL"))
		_wobble(host)
		_play(0, 0.6)
		return

	if maks > 0:
		j["sarj"] = int(j.get("sarj", 0)) - 1
		SaveBus.set_value(_jen_anahtar(j), int(j["sarj"]))
		_jen_pip_yenile(idx)
	if bedel > 0:
		total_coins -= bedel
		SaveBus.set_value("total_coins", total_coins)
	spawn_at(target, 0, int(_aktif[int(j.get("yuva", 0)) % _aktif.size()]))
	gorev_ilerlet("jenerator")
	_hamle()
	Vfx.burst(self, _cell_pos(c) + Vector3.UP, j.get("renk", Color.WHITE),
		"spark" if mek == "firin" else "star")
	_play(0, 1.25 if mek == "saksi" else (0.9 if mek == "firin" else 1.15))
	_check_deadlock()


func _wobble(node: Node3D) -> void:
	var tw := create_tween()
	tw.tween_property(node, "rotation:z", 0.12, Hareket.sure("salinim")) \
		.set_trans(Hareket.gecis("salinim")).set_ease(Hareket.yumusama("salinim"))
	tw.tween_property(node, "rotation:z", -0.12, Hareket.sure("salinim")) \
		.set_trans(Hareket.gecis("salinim")).set_ease(Hareket.yumusama("salinim"))
	tw.tween_property(node, "rotation:z", 0.0, Hareket.sure("salinim")) \
		.set_trans(Hareket.gecis("salinim")).set_ease(Hareket.yumusama("salinim"))

## ---- economy: selling frees space (and solves board-full deadlocks) ----

func sell_selected() -> int:
	if selected < 0 or grid[selected] == null or grid[selected].has("gen"):
		return 0
	var tier: int = grid[selected]["tier"]
	var grid_chain: int = grid[selected]["chain"]
	# SATIŞ DA KATLANARAK — VE BU BİR HATAYI DÜZELTİYOR.
	# Eski formül (kademe+1)×5 ile birleştirmek DEĞER KAYBETTİRİYORDU:
	#   iki kademe-1 ürün = 2×10 = 20 coin
	#   birleşince kademe-2 = 15 coin        → 5 coin BUHARLAŞIYOR
	# Oyunun temel fiili oyuncuyu fakirleştiriyordu. 5×2^kademe ile
	# birleştirme değer-nötr olur (2×5×2^T = 5×2^(T+1)); kazanç sipariş
	# karşılamaktan gelir, ki servis 12×2^T ödüyor — satıştan 2,4 kat iyi.
	# Böylece "sat" bir kaçış kapısı olarak kalır, strateji olmaz.
	var pay := 5 * (1 << tier)
	(grid[selected]["node"] as Node).queue_free()
	grid[selected] = null
	total_coins += pay
	SaveBus.set_value("total_coins", total_coins)
	# MALZEME satıştan gelir: satmak "kayıp" olmaktan çıkıp bir KAYNAĞA
	# dönüşür. Üst kademe daha çok malzeme verir — pahalı ürünü satmak
	# gerçek bir tercih olur.
	if eko != null:
		eko.para_ekle("malzeme", 1 + tier)
	gorev_ilerlet("satis")
	get_tree().call_group("hud", "flash_merge", tr("MKT_SOLD") % [_item_name(grid_chain, tier), pay])
	_play(2, 1.3)
	_select(-1)
	return pay

## Tahtada birleştirilebilir bir çift var mı?
##
## Komşuluk şartı kalkınca bu denetim de değişmek ZORUNDAYDI: eski hâli yalnız
## sağdaki ve alttaki komşuya bakıyordu. Öyle kalsaydı oyuncunun rahatlıkla
## yapabildiği bir birleşme varken oyun "tıkandın" diyecek, üstelik o an reklam
## gösterecekti. Kural tek yerde (`_birlesebilir`) durduğu için burada da aynı
## tanım kullanılıyor.
##
## Karşılaştırma çift döngü değil SAYIM: (zincir, kademe) ikilisinden iki tane
## varsa birleşme vardır. 25 hücrede fark küçük ama denetim dört ayrı yerden
## çağrılıyor ve niyeti daha okunur anlatıyor.
func _any_merge_possible() -> bool:
	var sayim := {}
	for i in grid.size():
		if grid[i] == null or grid[i].has("gen"):
			continue
		var t: int = int(grid[i]["tier"])
		if t >= CHAIN_LEN - 1:
			continue          # son kademe birleşmez
		var k := "%d:%d" % [int(grid[i]["chain"]), t]
		if sayim.has(k):
			return true
		sayim[k] = 1
	return false

func _check_deadlock() -> void:
	if day_done or _booting:
		return
	var sikisti := _count_items() >= grid.size() and not _any_merge_possible()
	# ── AYNI SIKIŞMA BİR KEZ SAYILIR ────────────────────────────────────────
	#
	# BULUNAN KUSUR: burada mandal yoktu. `_check_deadlock()` DÖRT yerden
	# çağrılıyor (satış, yerleştirme, birleştirme, gün akışı); tahta bir kez
	# dolup kilitlendiğinde oyuncunun her hamlesi bu bloğu yeniden çalıştırıyor
	# ve `kayip_oldu()` her seferinde SAYACI ARTIRIYORDU.
	#
	# Sonucu doğrudan "bıktırmadan" şartını bozuyor: reklam kuralı "ilk 3 kayıp
	# muaf, sonra her 3 kayıpta bir, aralarında en az 90 sn". 90 sn kuralı o
	# anda reklam GÖSTERİMİNİ engelliyor ama sayaç şişmeye devam ediyor —
	# oyuncu sıkışmadan çıkıp bir süre sonra bir kez daha sıkıştığında reklam
	# anında geliyor. Yani tasarlanan aralık kâğıt üstünde kalıyor.
	#
	# Mandal, sıkışma ÇÖZÜLDÜĞÜNDE sıfırlanır: her yeni sıkışma bir kayıp
	# sayılır, aynı sıkışmanın içindeki hamleler sayılmaz. HUD uyarısı da
	# böylece her hamlede tekrar yanıp sönmüyor.
	if not sikisti:
		_kilit_bildirildi = false
		return
	if _kilit_bildirildi:
		return
	_kilit_bildirildi = true
	_vox_play("curious", -8.0)
	get_tree().call_group("hud", "flash_merge", tr("MKT_F_NO_MOVES"))
	# REKLAM: bu oyunun "kayıp" anı budur — tahta doldu ve birleştirilecek
	# hiçbir çift kalmadı. Ölüm yok, ama oyuncunun sıkıştığı an bu.
	if _ads == null:
		_ads = AD_BUS.new()
		add_child(_ads)
	_ads.kayip_oldu(self)

## ---- collection album: every discovery is celebrated and remembered ----

func _mark_seen(chain: int, tier: int) -> void:
	if tier < 0:
		return
	# KOLEKSİYON: yeni parça ise kaydet. Eski bit maskesi de korunuyor
	# (albüm arayüzü ona bağlı); yeni çerçeve "az kaldı" vurgusunu getiriyor.
	if koleksiyon != null:
		# ── KİMLİK KATALOGDAN OKUNUR (2026-08-20 düzeltmesi) ───────────────
		# Eskiden kimlik koddaki üç adlık listeden üretiliyordu; 3 ve üstü
		# zincirler için "z7_2" gibi bir ad uyduruyordu. Ama katalogdaki
		# gerçek kimlik "ekmek_2". Eşleşmeyince `bulundu()` hep false döner:
		# **21 zincirin koleksiyonu sessizce hiç işlemezdi** — albümde
		# ilerleme durur, "az kaldı" vurgusu hiç çalışmaz, oyuncu sebebini
		# göremezdi. Katalog büyüdüğü an ortaya çıkan bir kusur.
		var pid := String(_urun_id.get("%d:%d" % [chain, tier], ""))
		if pid != "" and koleksiyon.bulundu("zincir_%d" % chain, pid):
			koleksiyon.kaydet(SaveBus)
			# SET TAMAMLANDI MI — elmasın kaynağı burası.
			if eko != null and koleksiyon.tamamlanma("zincir_%d" % chain) >= 1.0:
				var bayrak := "mkt_set_odul_%d" % chain
				if int(SaveBus.get_value(bayrak, 0)) == 0:
					SaveBus.set_value(bayrak, 1)
					eko.para_ekle("elmas", 3)
					get_tree().call_group("hud", "flash_merge",
						tr("MKT_F_SET_DONE"))
	var bit := 1 << tier
	if int(seen[chain]) & bit:
		return
	seen[chain] = int(seen[chain]) | bit
	SaveBus.set_value("seen_%d" % chain, seen[chain])
	if not _booting:
		_vox_play("cheer", -8.0)
		get_tree().call_group("hud", "flash_merge", tr("MKT_DISCOVER") % _item_name(chain, tier))
		Vfx.burst(self, Vector3(0.0, 1.5, 0.0), Color("#57E3FF"), "star")
		_play(2, 1.6)

func show_album() -> void:
	if _album:
		_album.queue_free()
	_album = CanvasLayer.new()
	_album.layer = 20
	# ── DURAKLAMIŞ AĞAÇTA İŞLEMELİ ─────────────────────────────────────────
	# Bu panel ANA MENÜDEN açılıyor ve menü açıkken kabuk ağacı
	# duraklatıyor (`pause_on_menu: true`). Varsayılan `process_mode`
	# devralınır (PAUSABLE), yani panelin düğmeleri duraklamış ağaçta
	# GİRDİ ALMAZ. Cihazda ölçüldü (Android 16): kostüm paneli açılıyor,
	# KAPAT tıklanmıyor, kostüm seçilemiyor — ve geri tuşu Godot
	# varsayılanıyla oyundan çıkıyor. Yani oyuncu panele girince
	# SIKIŞIYOR. Çökme yok, hata yok; panel çizilip ölü duruyor.
	_album.process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.03, 0.02, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_album.add_child(dim)
	# ── PANEL GENİŞLİĞİ ZİNCİR SAYISINDAN HESAPLANIR ──────────────────────
	#
	# BULUNAN KUSUR (2026-11-08): panel 600 px sabitti ve sütunlar
	# `28 + ci * 184` konumlanıyordu. Dördüncü sütun 580'de başlıyor
	# (156 px taşma), beşinci 764'te — yani TAMAMEN dışarıda. Alttaki künye
	# "oyuncunun şu an oynadığı ÜÇÜ gösterilir" diyordu ama `bolgeler.json`
	# sekiz bölgenin SEKİZİNDE de BEŞ zincir tanımlıyor. Yani her bölgede
	# iki zincir görünmüyordu — istisna değil, oynanışın tamamı.
	#
	# Mağaza karesinde de görüldü: albüm karesinin dördüncü sütunu kesik.
	# Künye ile veri ayrışmış; sabit sayı ayrışmayı görünmez kılmıştı.
	# Artık ölçü `_aktif.size()`den geliyor ve ekran genişliğiyle sınırlı.
	var n_zincir: int = maxi(1, _aktif.size())
	var vw: float = get_viewport().get_visible_rect().size.x
	var panel_w: float = minf(ALBUM_KENAR * 2.0 + n_zincir * 184.0 - ALBUM_BOSLUK,
							  vw - 80.0)
	var sutun_adim: float = (panel_w - ALBUM_KENAR * 2.0 + ALBUM_BOSLUK) / float(n_zincir)
	var kart_w: float = sutun_adim - ALBUM_BOSLUK
	var panel := Panel.new()
	panel.size = Vector2(panel_w, 760)
	panel.position = Vector2((vw - panel_w) * 0.5, 240)
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.16, 0.11, 0.08, 0.97)
	ps.set_corner_radius_all(26)
	ps.border_color = Color("#FFC857")
	ps.set_border_width_all(3)
	panel.add_theme_stylebox_override("panel", ps)
	_album.add_child(panel)
	var font: Font = null
	if ResourceLoader.exists("res://assets/fonts/baloo2/Baloo2[wght].ttf"):
		font = load("res://assets/fonts/baloo2/Baloo2[wght].ttf")
	var title := Label.new()
	title.text = tr("MKT_ALBUM")
	title.size = Vector2(panel_w, 60)
	title.position = Vector2(0, 22)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", UiKit.PUNTO["value"])
	title.add_theme_color_override("font_color", Color("#FFE2A8"))
	panel.add_child(title)
	# Albüm ETKİN BÖLGENİN zincirlerini gösterir. 24 zincirin hepsini tek
	# panele sığdırmak okunmaz bir duvar olurdu; bölgenin zincirleri
	# gösterilir (bugün sekiz bölgede de BEŞ), bölge değişince albüm değişir.
	for ci in _aktif.size():
		var c: int = int(_aktif[ci])
		var head := Label.new()
		head.text = _zincir_ad(c)
		head.size = Vector2(kart_w, 28)
		head.position = Vector2(ALBUM_KENAR + ci * sutun_adim, 72)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		head.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
		head.add_theme_color_override("font_color",
			[Color("#FFC857"), Color("#FF6BC8"), Color("#7FC8F5"), Color("#8CE99A")][ci % 4])
		panel.add_child(head)
		for t in CHAIN_LEN:
			var card := Panel.new()
			card.position = Vector2(ALBUM_KENAR + ci * sutun_adim, 104 + t * 57)
			card.size = Vector2(kart_w, 50)
			var found: bool = (int(seen[c]) & (1 << t)) != 0
			var cs := StyleBoxFlat.new()
			cs.bg_color = Color(0.32, 0.22, 0.12, 0.95) if found else Color(0.1, 0.08, 0.06, 0.9)
			cs.set_corner_radius_all(12)
			cs.border_color = Color("#FFC857") if found else Color(1, 1, 1, 0.08)
			cs.set_border_width_all(2)
			card.add_theme_stylebox_override("panel", cs)
			panel.add_child(card)
			var nm := Label.new()
			nm.text = ("%d. %s" % [t + 1, _item_name(c, t)]) if found else "%d. ???" % (t + 1)
			nm.size = Vector2(168, 44)
			nm.position = Vector2(8, 3)
			nm.clip_text = true
			nm.add_theme_font_size_override("font_size", UiKit.PUNTO["micro"])
			nm.add_theme_color_override("font_color", Color("#FFF2D8") if found else Color("#7A6A58"))
			card.add_child(nm)
	var close := Button.new()
	close.text = tr("MKT_CLOSE")
	close.position = Vector2((panel_w - 220.0) * 0.5, 686)
	close.custom_minimum_size = Vector2(220, 56)
	close.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	close.add_theme_color_override("font_color", Color("#10141F"))
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color("#FFC857")
	bst.set_corner_radius_all(16)
	close.add_theme_stylebox_override("normal", bst)
	close.add_theme_stylebox_override("hover", bst)
	close.add_theme_stylebox_override("pressed", bst)
	close.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	close.pressed.connect(func() -> void:
		_album.queue_free()
		_album = null)
	panel.add_child(close)
	add_child(_album)

var _fps_t := 0.0

func _physics_process(delta: float) -> void:
	# ── SANDIK RİTMİ: GÜNLÜK HAKTAN ZAMANLI YENİLEMEYE (2026-09-28) ───────
	# Eski model "günde N hak" idi ve gün-1 arzı 26 taban eşya veriyordu.
	# Benzetim (20.000 oturum) gösterdi ki tahta bu arzla %42 dolulukta kalıyor
	# ve oturumların %100'ü tıkanıyor; Travel Town'ın değişmezi ise tahtanın
	# %75-80 DOLU kalması. Enerjiyi şişirmek ÇÖZÜM DEĞİL — 100 maks / 3s20dk
	# dolum rakiple birebir doğrulanmış bir sayı ve ona dokunulmuyor.
	# Doğrusu jeneratörün kendi ritmi: saksıda zaten çalışan zamanlı yenileme
	# sandığa da geldi. Oyuncu oynadıkça arz akar, beklerse birikir.
	for gi in _jenler.size():
		var gj: Dictionary = _jenler[gi]
		var gmaks := _mek_maks(String(gj.get("mekanik", "")))
		var gper := _mek_regen(String(gj.get("mekanik", "")))
		if gmaks <= 0 or gper <= 0.0 or int(gj.get("sarj", 0)) >= gmaks:
			continue
		gj["t"] = float(gj.get("t", 0.0)) + delta
		if float(gj["t"]) >= gper:
			gj["t"] = 0.0
			gj["sarj"] = int(gj.get("sarj", 0)) + 1
			SaveBus.set_value(_jen_anahtar(gj), int(gj["sarj"]))
			_jen_pip_yenile(gi)
			if String(gj.get("mekanik", "")) == "saksi":
				get_tree().call_group("hud", "flash_merge", tr("MKT_F_SEED_READY"))
	_fps_t += delta
	if _fps_t >= 2.0:
		_fps_t = 0.0
		if OS.is_debug_build():
			print("[fps] %.0f" % Performance.get_monitor(Performance.TIME_FPS))

## ---- customers: the living order queue ----

## ÇOKLU-KALEM SİPARİŞ + VIP: gün ilerledikçe 2-3 kalem; VIP altın diskli, 2× öder.
func _spawn_customer(slot: int) -> void:
	var n_items := 1
	if day >= 5:
		n_items = 1 + randi() % 3
	elif day >= 3:
		n_items = 1 + randi() % 2
	var vip: bool = day >= 3 and randf() < (0.4 if _is_event_day() else 0.2)
	var items: Array = []
	for k in n_items:
		items.append({ "chain": _gunun_talebi(), "tier": randi_range(0, mini(2 + day, 5)) })
	var node := Node3D.new()
	# ── SIRA ARALIĞI VE MERKEZİ — DÜKKÂNCIYLA ÇAKIŞMAYI ÖNLER ───────────────
	#
	# BULUNAN HATA (sahibi bildirdi, kareyle doğrulandı): müşteriler
	# -3.4 / 0 / +3.4 idi, dükkâncı -4.15. Yani dükkâncıyla ilk müşteri
	# arasında YALNIZ 0.75 birim vardı; karakter genişliği bundan fazla
	# olduğu için ikisi İÇ İÇE giriyordu. Ayrıca dükkâncının sol kenarı
	# kameranın ±4.8 çerçevesine dayandığı için yarısı ekran dışında kalıyordu.
	#
	# KÖK SEBEP — ESKİYEN VARSAYIM: koddaki "dükkâncı müşterileri engellemez"
	# yorumu, karakter ölçeği 0.8 (≈1.44 m) iken doğruydu. Ölçek sonradan
	# 1.50'ye çıkarıldı (≈2.70 m) ama ARALIK GÖZDEN GEÇİRİLMEDİ. Bir sayıyı
	# büyütüp ona bağlı olanları güncellememenin klasik sonucu.
	#
	# YENİ DÜZEN: aralık 3.4 → 2.9, sıra 0.5 birim SAĞA kaydırıldı. Böylece
	# solda dükkâncıya yer açılıyor, sağdaki müşteri (+3.4) hâlâ çerçevenin
	# içinde kalıyor.
	# z ARTIK TÜREV: -5.5 sabiti SIZE 5 tahtasına göreydi (kenar -4.0).
	# SIZE 7'de kenar -5.6'ya indi ve müşteriler tahtanın İÇİNDE kaldı —
	# emülatör karesinde baldırlarından aşağısı tahtaya gömülü görünüyordu.
	node.position = Vector3(
		(float(slot) - 1.0) * MUSTERI_ARALIK + MUSTERI_KAYMA, 0.0, MUSTERI_Z)
	node.rotation.y = PI # face the counter
	# `tools/qa/gorunurluk.py` bu gruptan ölçüyor: müşterilerin ekranda
	# GERÇEKTEN kaç piksel tuttuğu, kutu izdüşümüyle değil iki geçişli fark
	# maskesiyle ölçülmeli (kutunun %82'si arka plan çıktı).
	node.add_to_group("musteri")
	# ── MÜŞTERİLER DE TOON YENİDEN AYDINLATMASININ DIŞINDA ──────────────────
	#
	# ÖLÇÜLDÜ (`tests/musteri_gorunur_check.gd`, 2026-09-30): çevrilince
	# müşterilerin görünür pikseli **12.518 → 11.722**'ye düştü. O testin
	# eşiği tahminle değil kalibrasyonla konmuştu (kusurlu hâl 11.065 px,
	# düzgün hâl 12.518 px; kapı aradaki boşlukta) — yani bu düşüş boşluğun
	# KÖTÜ tarafına kayma demek.
	#
	# Sebep eşyalarınkiyle aynı: toon gölgelendirici aydınlatmayı üç basamağa
	# kuantalar, karakterin kenarındaki geçiş pikselleri zemin basamağına
	# yapışır ve fark maskesinden düşer. Parlaklık ölçütü hâlâ geçiyordu —
	# yani kayıp parlaklıkta değil SİLUETTE; bu yüzden ekrandan bakınca
	# "daha iyi" görünüyordu ve yalnız kalibre edilmiş kapı yakaladı.
	#
	# `human_rig` bu karakterlerin değerini zaten ölçüyle ayarlıyor
	# (`_opaklastir`, ton katma). Ölçülmüş değer yeniden aydınlatılmaz.
	node.add_to_group("no_stylize")
	add_child(node)
	# HER MÜŞTERİ FARKLI: `char_id` tohum görevi görüyor, 14.641 kombinasyondan
	# biri çıkıyor. Aynı üç modelin tekrarı kalabalığı "kopya ordusu" yapardı.
	if USE_HUMAN:
		# ÖLÇEK 0.8 → 1.50 — dükkâncıyla aynı gerekçe (bkz. yukarıdaki not).
		# Dükkâncıdan (1.60) bilinçli olarak bir tık küçük: sahnenin sahibi o,
		# müşteri sırası ona göre okunmalı.
		HUMAN_RIG.attach(node, "character-%s" % char(97 + (randi() % 11)), 1.50)
	else:
		CharacterRig.attach(node, CharacterRig.VARIANTS[1 + (randi() % 7)], 0.0, 1.05)
	# ── MÜŞTERİ ANİMASYONU 30 Hz ─────────────────────────────────────────
	# ÖLÇÜLDÜ: oynanış karesi 16,6 ms; oynatıcıların hepsini durdurmak onu
	# 6,1 ms'ye indiriyor — yani karenin %63'ü animasyon→iskelet yolunda
	# (4 figür × 79 kemik). DÜKKÂNCI HARİÇ TUTULUR: sahnenin sahibi o ve
	# kameraya en yakın figür; yalnız SIRA BEKLEYEN müşteriler seyreltilir.
	# Tribünden (20 Hz) daha yüksek seçildi çünkü müşteriler ön planda ve
	# kameraya yakın; 20 Hz'de nefes alışları kesik okunabilirdi.
	AnimLod.kalabalik_yap(node, 30.0)
	# MÜŞTERİLER DE NEFES ALIR — ve dükkâncıdan HIZLI. Sıra bekleyen müşteri
	# sabırsızdır; aynı tempoda nefes alan üç figür "kopya" görünür.
	# Rastgele sapma da ekleniyor ki üçü senkron sallanmasın.
	#
	# ÖNEMLİ: `CharacterRig.attach()` `AnimationPlayer` DÖNDÜRÜR, gövde düğümünü
	# değil. Dönüşü `Node3D` sanıp tip denetimi yazmak ayrıştırma hatası verdi
	# ("Expression is of type AnimationPlayer so it can't be of type Node3D") ve
	# main.gd hiç yüklenmedi — bibo-market 5 testin 5'ini birden kaybetti.
	# Ölçeklenecek olan şey müşteri KÖKÜ; kit zaten oraya takılmalı.
	_canlandir(node, randf_range(1.15, 1.45))
	# order bubble: pedestal disc, wanted items side by side; VIP = glowing gold
	var disc := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	# DİSK KÜÇÜLDÜ: 0.55 yarıçap, üstündeki 0.55 ölçekli eşyanın yaklaşık iki
	# katı çapındaydı — yani kap, içeriğinden dört-beş kat büyük bir alan
	# kaplıyordu. Oyuncunun okuması gereken şey SİPARİŞ, kabın kendisi değil.
	# Yeni ölçü içeriği sarar, taşımaz.
	dm.top_radius = 0.36 + 0.26 * float(n_items - 1)
	dm.bottom_radius = dm.top_radius
	dm.height = 0.08
	disc.mesh = dm
	# BALON YÜKSEKLİĞİ FİGÜR BOYUNA BAĞLIDIR, SABİT DEĞİL.
	#
	# 3.0 değeri müşteri ölçeği 0.8 (≈1.44 m boy) iken seçilmişti ve kafanın
	# 1.56 m üstünde duruyordu. Ölçek 1.50'ye çıkınca (≈2.70 m) balon kafanın
	# yalnız 0.30 m üstünde kaldı; dik açılı kamerada bu, balonun DOĞRUDAN
	# KAFANIN ÜSTÜNE binmesi demek — sipariş de yüz de okunmuyordu.
	# Aynı boşluk korunuyor: 2.70 + 1.45 = 4.15.
	disc.position = Vector3(0.0, 4.15, 0.0) # clearly ABOVE the head — a thought bubble
	var dmat := StandardMaterial3D.new()
	# DİSK KOYULDU — FİGÜR–ZEMİN MANTIĞININ AYNISI.
	#
	# Eski renk #FFF7E8 (parlaklık ~0.96) kadrajdaki EN PARLAK nesneydi. Ama bu
	# disk bir KAP: üstünde duran sipariş eşyalarının ZEMİNİ. Zemin kahramandan
	# parlak olduğunda göz kaba gider, siparişe değil — tahtada düzelttiğimiz
	# hatanın aynısı, bu kez havada.
	#
	# Disk artık OYUN bandında; üstündeki eşyalar `_item_node()` üzerinden zaten
	# KAHRAMAN bandına giriyor, yani ayrım kendiliğinden doğuyor.
	dmat.albedo_color = Color("#4A4034") if vip else Color("#39414A")
	VS.apply(dmat, VS.Band.OYUN, 0.18)
	if vip:
		# VIP AYRIMI PARLAK DOLGUYLA DEĞİL KENAR IŞIĞIYLA: dolgu parlatmak
		# siparişi tekrar okunmaz yapardı. Kenar ışığı silueti ayırır, alanı
		# aydınlatmaz.
		dmat.rim_enabled = true
		dmat.rim = 0.9
		dmat.rim_tint = 0.1
		dmat.emission_enabled = true
		dmat.emission = Color("#FFC857")
		dmat.emission_energy_multiplier = 0.18
	disc.set_surface_override_material(0, dmat)
	node.add_child(disc)
	for k in n_items:
		var it: Dictionary = items[k]
		var want := _item_node(int(it["chain"]), int(it["tier"]))
		# SİPARİŞ EŞYASI BÜYÜDÜ: 0.55 ölçekte, dik kamerada okunmayacak kadar
		# küçüktü. Oyuncunun tek yapması gereken şey "ne istiyor" sorusuna
		# bakarak cevap vermek; o okuma kadrajın en net şeylerinden biri olmalı.
		want.scale = Vector3(0.82, 0.82, 0.82)
		want.position = Vector3((float(k) - float(n_items - 1) * 0.5) * 0.78, 4.24, 0.0)
		node.add_child(want)
	if customers.size() <= slot:
		customers.resize(slot + 1)
	customers[slot] = { "items": items, "node": node, "vip": vip,
		"sabir": MUSTERI_SABRI, "cubuk": _sabir_cubugu(node) }
	_sabir_ciz(customers[slot])

## Tap a customer: if the board holds their item, serve it (consume + coins).
func try_serve(slot: int) -> bool:
	if slot < 0 or slot >= customers.size() or day_done:
		return false
	var c: Dictionary = customers[slot]
	# tüm kalemler tezgahta mı? (her kaleme AYRI hücre)
	var cells: Array = []
	for it in c["items"]:
		var found := -1
		for i in grid.size():
			if grid[i] != null and not grid[i].has("gen") and not cells.has(i) \
					and grid[i]["tier"] == int(it["tier"]) and grid[i]["chain"] == int(it["chain"]):
				found = i
				break
		if found < 0:
			cells = []
			break
		cells.append(found)
	if not cells.is_empty():
		var pay := 0
		for k in cells.size():
			var it2: Dictionary = c["items"][k]
			# ── DEĞER KATLANARAK ARTAR ──────────────────────────────────────
			# ÖLÇÜLEN KUSUR: ödül DOĞRUSAL (kademe+1)×15, maliyet ise
			# KATLANARAK artıyordu (kademe T bir ürün = 2^T temel ürün).
			# Sonuç tablosu:
			#   kademe 0: maliyet  8 coin, ödül 15 →  +7
			#   kademe 2: maliyet 32 coin, ödül 45 → +13
			#   kademe 3: maliyet 64 coin, ödül 60 →  -4   ← ZARAR başlıyor
			#   kademe 5: maliyet 256 coin, ödül 90 → -166
			# Yani üst kademe üretmek oyuncuyu FAKİRLEŞTİRİYORDU; oysa oyunun
			# tüm ilerlemesi üst kademeye çıkmak üzerine kurulu.
			#
			# Yeni değer 12×2^kademe: fırın maliyeti 8×2^kademe olduğu için
			# kâr marjı HER KADEMEDE sabit %50. Ekonomi artık ölçekleniyor.
			pay += 12 * (1 << int(it2["tier"]))
			(grid[cells[k]]["node"] as Node).queue_free()
			grid[cells[k]] = null
		if bool(c.get("vip", false)):
			pay *= 2
			# ELMASIN İKİNCİ KAYNAĞI: VIP sipariş. Nadir para nadir andan
			# gelmeli; her servisten elmas verilseydi "sert para" olmazdı.
			if eko != null:
				eko.para_ekle("elmas", 1)
		if _is_event_day():
			pay = int(float(pay) * 1.5)   # PAZAR GÜNÜ: kasaba alışverişte
		total_coins += pay
		SaveBus.set_value("total_coins", total_coins)
		served += 1
		gorev_ilerlet("servis")
		score += pay
		Vfx.burst(self, (c["node"] as Node3D).global_position + Vector3.UP * 2.0, Color("#FFC857"), "star")
		var tag: String = tr("MKT_PAY_VIP") if bool(c.get("vip", false)) else tr("MKT_PAY")
		get_tree().call_group("hud", "flash_merge", tag % pay)
		_play(2, clampf(0.95 + float(cells.size()) * 0.15, 0.95, 1.8))
		if bool(c.get("vip", false)) and _glow:
			_glow.pulse(Color("#FFD166"), 0.22, 0.9)
		(c["node"] as Node).queue_free()
		_spawn_customer(slot)
		if served >= day_target:
			day_done = true
			get_tree().call_group("hud", "show_day_done", day, total_coins)
		return true
	# no matching item: polite refusal wobble
	var n := c["node"] as Node3D
	var tw := create_tween()
	tw.tween_property(n, "rotation:z", 0.12, Hareket.sure("salinim")) \
		.set_trans(Hareket.gecis("salinim")).set_ease(Hareket.yumusama("salinim"))
	tw.tween_property(n, "rotation:z", -0.12, Hareket.sure("salinim")) \
		.set_trans(Hareket.gecis("salinim")).set_ease(Hareket.yumusama("salinim"))
	tw.tween_property(n, "rotation:z", 0.0, Hareket.sure("salinim")) \
		.set_trans(Hareket.gecis("salinim")).set_ease(Hareket.yumusama("salinim"))
	_play(0, 0.7)
	return false

func _is_event_day() -> bool:
	return day % 7 == 6 or day % 7 == 0   # haftanın 6. ve 7. günleri: PAZAR

func next_day() -> void:
	day += 1
	SaveBus.set_value("day", day)
	maybe_show_story()
	_pick_music()
	if _music and _music.stream and _music.stream.resource_path != _track and ResourceLoader.exists(_track):
		_music.stream = _muzik_akisi(_track)
		_music.play()
	if _is_event_day():
		get_tree().call_group("hud", "flash_merge", tr("MKT_F_MARKET_DAY"))
		if _glow:
			_glow.pulse(Color("#FF6BC8"), 0.26, 1.2)
	day_target = 4 + day
	served = 0
	day_done = false
	# ── BÖLGE AÇILIŞI ──────────────────────────────────────────────────────
	# Gün sınırında yapılır: tahta zaten yenileniyor, süpürme burada en az
	# rahatsız edici. Gün ORTASINDA yapılsaydı oyuncunun kurduğu düzen
	# elinden alınırdı.
	# GÜN BAŞI ÖN DOLUMU: sıradaki görev %60-90 dolu başlar. Oyuncunun dün
	# yaptığı iş sayılır — sahte ilerleme değil, hedef ona göre ayarlanır.
	if gorev != null:
		# ULAŞILAMAZ GÖREVİ ATLA — önce durgunluk, sonra ön dolum.
		# "1 kez yeni kademe aç" görevi en çok 9 kez tetiklenebilir
		# (`best_tier` kalıcı, tavan CHAIN_LEN-1). Zincir 12 görevde bir ona
		# döndüğü için tükendiğinde KALICI kilitleniyordu (~55. gün).
		if gorev.durgunluk_izle():
			get_tree().call_group("hud", "flash_merge", tr("MKT_F_QUEST_SKIPPED"))
		var _grng := RandomNumberGenerator.new()
		_grng.seed = day * 7919
		gorev.gun_basi(_grng)
		_gorev_kirli = true
		gorev_kaydet()
	var _yeni_bolge := _gunun_bolgesi()
	if _yeni_bolge != bolge:
		var _kazanc := _bolge_gecis(_yeni_bolge)
		var _bad := String((_bolgeler[bolge] as Dictionary).get("ad", "")) \
			if bolge < _bolgeler.size() else ""
		get_tree().call_group("hud", "flash_merge",
			tr("MKT_F_NEW_ZONE") % [tr(_bad), _kazanc])
		if _glow:
			_glow.pulse(Color("#7FC8F5"), 0.30, 1.4)
	_apply_restoration(true)
	# fresh supplies: the crate refills every morning
	# Sabah sandıklar dolar; zamanla dolan saksılar kendi ritmini sürdürür.
	for dj in _jenler:
		if String((dj as Dictionary).get("mekanik", "")) == "sandik":
			dj["sarj"] = _mek_maks("sandik")
			SaveBus.set_value(_jen_anahtar(dj), int(dj["sarj"]))
	_jenler_tamamla() # tıka basa dolu tahtada kurulamamış olabilir
	_jen_pipleri_yenile()
	for slot in customers.size():
		if customers[slot] != null:
			(customers[slot]["node"] as Node).queue_free()
		_spawn_customer(slot)

func _select(i: int) -> void:
	var degisti := selected != i
	selected = i
	_ring.visible = i != -1
	if i != -1:
		_ring.position = _cell_pos(i) + Vector3(0.0, 0.25, 0.0)
		if degisti:
			# ── SEÇİM ANI SESSİZ VE HAREKETSİZDİ ────────────────────────────
			# Ölçüldü (`tools/qa/his.py`): seçim **0 kanal**. Oysa bu, oyuncunun
			# en sık yaptığı eylem — her birleştirme en az bir seçimle başlıyor.
			# En sık tekrarlanan eyleme hiç tepki vermemek, oyunu "ölü"
			# hissettiren şeyin ta kendisi.
			#
			# Tepki KÜÇÜK tutuldu (hiyerarşi): birleşme 4+ kanal alıyor, seçim
			# 3 kanalla yetiniyor ve hiçbiri ekranı sarsmıyor. Sık olan olayı
			# gürültülü yapmak, imza anının anlamını yer.
			_play(3, 1.12)
			if grid[i] != null and is_instance_valid(grid[i]["node"]):
				var n := grid[i]["node"] as Node3D
				n.scale = Vector3.ONE * 1.14
				var tw := n.create_tween()
				tw.tween_property(n, "scale", Vector3.ONE, Hareket.sure("ui_acilma")) \
					.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
			# ── ÖLÜ ANAHTAR DÜZELTİLDİ (2026-10-31) ─────────────────────────
			# `titresim` yazılmayan bir anahtardı → koşul her zaman `true`.
			# Oysa bu oyunun ayarlar ekranı (`game_shell.gd:372`) "TİTREŞİM"
			# satırını `haptic_on` üstünden gösteriyor: oyuncu kapatıyor, seçim
			# titreşimi devam ediyordu. Elle yazılan 8 ms → `haptik_hafif`
			# (10 ms); seçim en sık olay, yani ölçeğin en hafif kademesi.
			Hareket.dokun("hafif")

## ═══════════════════════════════════════════════════════════════════════════
## GİRDİ — DOKUNMA **VE** SÜRÜKLE-BIRAK
## ═══════════════════════════════════════════════════════════════════════════
##
## NEDEN SÜRÜKLEME EKLENDİ: birleştirme türünün temel fiili sürüklemektir.
## Oyuncu eşyayı parmağıyla alır, eşinin üstüne bırakır. Bizde yalnız "seç ve
## ikinciye dokun" vardı; üstelik iki eşyanın yan yana olması şartıyla. Bu iki
## kısıt birlikte oyunların %49,3'ünü sıfır hamleyle açıyordu (bkz.
## `_birlesebilir` başlığındaki hesap).
##
## DOKUNMA YOLU KORUNDU. Sürüklemenin yerine geçmiyor, yanına ekleniyor:
##   · kısa dokunuş  → eski davranış (seç / seçiliyle birleştir)
##   · basılı sürükle → eşyayı taşı, hedefin üstünde bırak
## Tek elle oynayan ve büyük ekranda parmağı uzağa yetişmeyen oyuncu için
## dokunma yolu hâlâ tam bir çözüm; sürükleme onu zenginleştiriyor.
##
## AYRIM EŞİĞİ: basma noktasından `SURUKLE_ESIK` piksel uzaklaşılmadan sürükleme
## başlamaz. Eşiksiz uygulamada her dokunuş minik bir sürükleme olur (parmak
## asla tam sabit durmaz) ve dokunma yolu pratikte ölür.
##
## BOŞ HÜCREYE BIRAKMAK TAŞIMADIR, hamle değil. Türde oyuncu tahtayı düzenler:
## aynı zinciri bir araya toplar, yer açar. Bunu yasaklamak oyuncudan planlama
## aracını almak olurdu. Puan/hamle sayacı artmaz — çünkü birleşme olmadı.

const SURUKLE_ESIK := 14.0        # piksel; altı "dokunuş" sayılır
const SURUKLE_KALDIR := 0.85      # sürüklenen eşya bu kadar yükselir
const SURUKLE_BUYUT := 1.18       # ve bu kadar büyür — parmağın altında kalmasın

var _surukle_kaynak := -1         # sürüklenen hücre; -1 = sürükleme yok
var _surukle_basladi := false     # eşik aşıldı mı
var _basma_ekran := Vector2.ZERO
var _surukle_dugum: Node3D = null


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if (event as InputEventScreenTouch).pressed:
			_girdi_basti((event as InputEventScreenTouch).position)
		else:
			_girdi_birakti((event as InputEventScreenTouch).position)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_girdi_basti(mb.position)
		else:
			_girdi_birakti(mb.position)
	elif event is InputEventScreenDrag:
		_girdi_hareket((event as InputEventScreenDrag).position)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mm.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_girdi_hareket(mm.position)


## Ekran noktasını tahtanın y=0 düzlemine düşürür. Kamera dik ve sabit olduğu
## için fizik gerekmiyor; saf ışın-düzlem kesişimi.
func _ekrandan_duzleme(pos: Vector2) -> Vector3:
	var from := _cam.project_ray_origin(pos)
	var dir := _cam.project_ray_normal(pos)
	if absf(dir.y) < 0.0001:
		return Vector3.INF
	return from + dir * (-from.y / dir.y)


## Düzlem noktası hangi hücre? Tahta dışıysa -1.
func _duzlemden_hucre(p: Vector3) -> int:
	if p == Vector3.INF:
		return -1
	# `2.0` SABİTİ DEĞİL, TÜREV: SIZE 5→7 olunca 2.0 bir hücre şaşırtıyordu.
	var cx := int(roundf(p.x / CELL + YARI_HUCRE))
	var cz := int(roundf(p.z / CELL + YARI_HUCRE))
	if cx < 0 or cx >= SIZE or cz < 0 or cz >= SIZE:
		return -1
	return cz * SIZE + cx


func _girdi_basti(pos: Vector2) -> void:
	_basma_ekran = pos
	_surukle_kaynak = -1
	_surukle_basladi = false
	_surukle_dugum = null
	var p := _ekrandan_duzleme(pos)
	if p == Vector3.INF:
		return
	# TEZGÂH SIRASI: müşteriye dokunmak servis eder. Sürüklemeye girmez.
	# EŞİK TAHTA KENARINDAN TÜRETİLİR. Sabit -4.0 iken SIZE 7'de tahtanın
	# ÜST SIRASI (z = -4.8) bu bölgenin içinde kalıyordu: o sıradaki hiçbir
	# ürüne dokunulamıyor, dokunuş servise gidiyordu.
	if p.z < -TAHTA_KENAR:
		# Yuva seçimi YERLEŞTİRMENİN TERSİ olmalı. Yerleştirme
		# `(slot-1)*MUSTERI_ARALIK + MUSTERI_KAYMA`; buradaki eski `3.4`
		# bir önceki düzenin aralığıydı ve yanlış müşteriyi servis ediyordu.
		var slot := clampi(
			int(roundf((p.x - MUSTERI_KAYMA) / MUSTERI_ARALIK + 1.0)), 0, 2)
		try_serve(slot)
		return
	var i := _duzlemden_hucre(p)
	if i < 0 or day_done:
		return
	# Jeneratörler sürüklenmez — onlar tahtaya sabit üreticiler.
	if grid[i] != null and not grid[i].has("gen"):
		_surukle_kaynak = i
		_surukle_dugum = grid[i]["node"] as Node3D


func _girdi_hareket(pos: Vector2) -> void:
	if _surukle_kaynak < 0 or not is_instance_valid(_surukle_dugum):
		return
	if not _surukle_basladi:
		if pos.distance_to(_basma_ekran) < SURUKLE_ESIK:
			return
		_surukle_basladi = true
		_surukle_dugum.scale = Vector3.ONE * SURUKLE_BUYUT
		# Seçim halkası kaynağı işaretlemeye devam etsin: oyuncu nereden
		# aldığını görsün, geri bırakma hedefi belli olsun.
		_select(_surukle_kaynak)
		_play(3, 1.05)
	var p := _ekrandan_duzleme(pos)
	if p == Vector3.INF:
		return
	_surukle_dugum.position = Vector3(p.x, SURUKLE_KALDIR, p.z)
	# HEDEF VURGUSU: üstünde durulan hücre geçerli bir eş ise halka oraya
	# atlar. Oyuncu bırakmadan ÖNCE sonucu görür — "bırakınca ne olacak"
	# sorusu tahmine kalmaz.
	var h := _duzlemden_hucre(p)
	if h >= 0 and _birlesebilir(_surukle_kaynak, h):
		_ring.visible = true
		_ring.position = _cell_pos(h) + Vector3(0.0, 0.25, 0.0)
	else:
		_select(_surukle_kaynak)


func _girdi_birakti(pos: Vector2) -> void:
	var kaynak := _surukle_kaynak
	var dugum := _surukle_dugum
	var suruklendi := _surukle_basladi
	_surukle_kaynak = -1
	_surukle_basladi = false
	_surukle_dugum = null
	if kaynak < 0:
		return
	# ── KISA DOKUNUŞ: eski davranış aynen ────────────────────────────────────
	if not suruklendi:
		tap_cell(kaynak)
		return
	if not is_instance_valid(dugum):
		return
	dugum.scale = Vector3.ONE
	var hedef := _duzlemden_hucre(_ekrandan_duzleme(pos))
	# ── BİRLEŞTİR ────────────────────────────────────────────────────────────
	if hedef >= 0 and _birlesebilir(kaynak, hedef):
		# `_merge` her iki düğümü de siler ve hedefte yenisini doğurur; taşınmış
		# düğümün konumunu geri koymaya gerek yok.
		_merge(kaynak, hedef)
		# İLK OTURUM REHBERİ: fiil öğrenildi, yazı sönsün (bkz. hud_market).
		if _hud != null and is_instance_valid(_hud) and _hud.has_method("rehber_ogrenildi"):
			_hud.call("rehber_ogrenildi")
		return
	# ── BOŞ HÜCREYE TAŞI ─────────────────────────────────────────────────────
	if hedef >= 0 and hedef != kaynak and grid[hedef] == null:
		grid[hedef] = grid[kaynak]
		grid[kaynak] = null
		dugum.position = _cell_pos(hedef) + Vector3(0.0, 0.15, 0.0)
		_select(-1)
		_play(0, 0.95)
		# Taşıma tahtanın durumunu değiştirir; tıkanma denetimi yenilenmeli.
		_check_deadlock()
		return
	# ── GEÇERSİZ HEDEF: YERİNE DÖN ───────────────────────────────────────────
	# Sessizce yutmak yerine görünür bir geri dönüş: oyuncu hamlesinin
	# reddedildiğini anlamalı, yoksa oyunu "takıldı" sanır.
	var tw := create_tween()
	tw.tween_property(dugum, "position", _cell_pos(kaynak) + Vector3(0.0, 0.15, 0.0),
					  Hareket.sure("tasima")).set_trans(Hareket.gecis("tasima")).set_ease(Hareket.yumusama("tasima"))
	_select(-1)


## ---- helpers ----

func _fit_model(path: String, box: Vector3) -> Node3D:
	var root := Node3D.new()
	var inst: Node3D = load(path).instantiate()
	root.add_child(inst)
	var mi := _first_mesh(inst)
	if mi and mi.mesh:
		var a: AABB = mi.mesh.get_aabb()
		if a.size.x > 0.001 and a.size.y > 0.001 and a.size.z > 0.001:
			var s: float = minf(box.x / a.size.x, minf(box.y / a.size.y, box.z / a.size.z))
			inst.scale = Vector3(s, s, s)
			var c := a.position + a.size * 0.5
			inst.position = Vector3(-c.x * s, -a.position.y * s, -c.z * s)
	return root

func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var r := _first_mesh(c)
		if r:
			return r
	return null

## ── MÜZİK AKIŞI: DÖNGÜ MOTORDA, `finished` SİNYALİYLE DEĞİL ───────────────
##
## ÖLÇÜLDÜ (2026-10-31): bibo-market'in **on müzik dosyasının onunda da**
## `.import` içinde `loop=false` ve bölge müziğine bağlı HİÇBİR `finished`
## sinyali yok. Yani parça bitiyor ve müzik BÜSBÜTÜN SUSUYOR. En kısa dört
## parça 16,6–24,9 sn; oyuncu yarım dakikada sessizliğe düşüyordu.
## (Menü müziği etkilenmiyor: `game_shell.gd:186` onu elle döngülüyor.)
##
## NEDEN `finished.connect(play)` DEĞİL: o yol kareden kareye yeniden
## başlatıyor ve sarmada duyulabilir bir BOŞLUK bırakıyor — "her sarmada
## sessizliğe soluyor" bulgusunun kaynağı bu desen. Vorbis'in kendi döngüsü
## örnek düzeyinde kesintisiz.
##
## ⚠ `load()` ÖNBELLEKLİ BİR KAYNAK DÖNDÜRÜR: burada `loop`u açmak o akışı
## kullanan HERKESİ etkiler. Müzik için istenen budur; ses efektlerinde
## ASLA yapılmamalı (tek atışlık ses sonsuza kadar çalardı).
func _muzik_akisi(yol: String) -> AudioStream:
	var s: AudioStream = load(yol)
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	elif s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = true
	elif s is AudioStreamWAV:
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	return s


func _setup_audio() -> void:
	# 0-1 klik · 2 win · 3-4 select-pop · 5-6 confirm  (merge = havuzdan rastgele)
	for p in ["res://assets/audio/ui/click_001.ogg",
			"res://assets/audio/ui/click_002.ogg",
			"res://assets/audio/jingles/jingles_NES00.ogg",
			"res://assets/audio/ui/select_001.ogg",
			"res://assets/audio/ui/select_002.ogg",
			"res://assets/audio/ui/confirmation_001.ogg",
			"res://assets/audio/ui/confirmation_002.ogg"]:
		var pl := AudioStreamPlayer.new()
		# Bu havuzda her yuvanın akışı SABİT (indeksle çalınır), bu yüzden bus
		# kurulumda bir kez seçilir: 0-1 ve 3-6 arayüz, 2 jingle.
		pl.bus = SesBus.bus(p)
		if ResourceLoader.exists(p):
			pl.stream = load(p)
		add_child(pl)
		_audio.append(pl)
	_pick_music()
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	if ResourceLoader.exists(_track):
		_music.stream = _muzik_akisi(_track)
		_music.volume_db = -14.0
		add_child(_music)
		_music.add_to_group("game_music")
		_music.play()
	# Bölgenin ambiyansı; tanım yoksa eski sabit dükkân sesi.
	var _ba := _bolge_ambiyansi()
	_amb_set(_ba if _ba != "" else "amb_shop", -18.0)

func _play(idx: int, pitch: float) -> void:
	if idx < _audio.size():
		var p: AudioStreamPlayer = _audio[idx]
		p.pitch_scale = pitch * randf_range(0.98, 1.02)
		p.play()

## ---- FAZ S: Bibo vokalleri + ambiyans katmanı (prosedürel, özgün) ----
var _vox: AudioStreamPlayer
var _amb: AudioStreamPlayer
const _VOX_N := {"jump": 3, "hit": 3, "cheer": 3, "sad": 2, "curious": 2}

func _vox_play(kind: String, vol_db := -6.0) -> void:
	if _vox == null:
		_vox = AudioStreamPlayer.new()
		# Vokal kendi bus'ında: ölçülen trim ve Music kısması oraya göre.
		_vox.bus = "Vox"
		add_child(_vox)
	var path := "res://assets/audio/proc/vox_%s_%d.ogg" % [kind, randi() % int(_VOX_N.get(kind, 1))]
	if ResourceLoader.exists(path):
		_vox.stream = load(path)
		_vox.volume_db = vol_db
		_vox.pitch_scale = randf_range(0.97, 1.05)
		SesBus.yonlendir(_vox)
		_vox.play()

func _amb_set(amb_name: String, vol_db := -14.0) -> void:
	if _amb == null:
		_amb = AudioStreamPlayer.new()
		_amb.bus = "Ambiyans"
		add_child(_amb)
	var path := "res://assets/audio/proc/%s.ogg" % amb_name
	if not ResourceLoader.exists(path):
		return
	if _amb.stream and _amb.stream.resource_path == path and _amb.playing:
		return
	var st: AudioStream = load(path)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	_amb.stream = st
	_amb.volume_db = vol_db
	SesBus.yonlendir(_amb)
	_amb.play()


# ═══════════════════════════════════════════════════════════════════════════
# STİLİZE KANCASI — GEÇİŞTEN SONRA DOĞAN YÜZEYLER
# ═══════════════════════════════════════════════════════════════════════════
#
# `STYLIZE.apply_tree` TEK SEFERLİK bir geçiştir ve kurulumun sonunda koşar.
# Ama bu oyunda nesnelerin çoğu oynanış SIRASINDA doğar: her birleşmede yeni
# eşya, her jeneratör dokunuşunda yeni ürün, her müşteride yeni karakter.
# Hepsi geçişi kaçırıyordu.
#
# ÖLÇÜLDÜ (`tools/qa/malzeme.py`, 2026-09-30): 107 yüzey stilize, **111 yüzey
# kaçak**. Yani sahnenin YARISINDAN FAZLASI düz Lambert kalıyordu ve kaçanlar
# tam olarak oyuncunun en çok baktığı şeylerdi — 27 tahta eşyası, 25 müşteri
# yüzeyi, 14 saksı, jeneratör ürün örnekleri. `stylize.gd`in kendi başlığının
# "tutarsızlığın en görünür hâli" dediği durum, bu oyunda çoğunluktaydı.
#
# NEDEN ELLE ÇAĞRI DEĞİL: doğum yolları dağınık (birleşme, jeneratör, sandık,
# müşteri, zanaat). Her birine bir satır eklemek, `stylize.gd`in başlığında
# yazan kusurun aynısını üretir — "yeni bir prop eklendiğinde biri unutulur".
# `node_added` tek boğaz noktasıdır ve unutulamaz.
#
# NEDEN ERTELENMİŞ: düğüm ağaca EKLENDİĞİNDE malzemesi çoğu yolda henüz
# yazılmamıştır (`add_child` sonra `set_surface_override_material`). Aynı
# karede ertelenip toplu işlenince, doğuran işlev dönmüş ve malzeme yerine
# oturmuş olur.
var _stil_bekleyen: Array[Node] = []
var _stil_acik := false


func _stil_kancasi_kur() -> void:
	if _stil_acik:
		return
	_stil_acik = true
	get_tree().node_added.connect(_stil_dogdu)


func _stil_dogdu(n: Node) -> void:
	if not (n is MeshInstance3D):
		return
	if _stil_bekleyen.is_empty():
		call_deferred("_stil_uygula")
	_stil_bekleyen.append(n)


func _stil_uygula() -> void:
	for n in _stil_bekleyen:
		if is_instance_valid(n) and n.is_inside_tree() and not _stil_disinda(n):
			STYLIZE.apply_tree(n, "ic_mekan")
	_stil_bekleyen.clear()


## `no_stylize` ATA düğümde de geçerlidir.
##
## `apply_tree` grubu yalnız yürümeye BAŞLADIĞI düğümde sınar; kanca ise tek
## tek mesh'lerle çağrılıyor, yani eşya kökündeki etiket oraya hiç ulaşmazdı.
## Etiketi alt ağaca yaymak, "bu nesneye dokunma" niyetinin tek düğüme
## daralmasını engeller.
func _stil_disinda(n: Node) -> bool:
	var p: Node = n
	while p != null:
		if p.is_in_group("no_stylize"):
			return true
		p = p.get_parent()
	return false
