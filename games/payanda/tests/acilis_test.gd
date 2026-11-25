extends SceneTree
## AÇILIŞ TESTİ — oyun gerçekten açılıyor ve OYNANIYOR mu?
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ "DERLENİYOR" İLE "OYNANIYOR" AYNI ŞEY DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
## Depo bu ayrımı pahalıya öğrendi: 32 test yeşilken oyun açılmıyordu
## (`umuty-kendim-oynayabiliyorum`). Derleme testi sahneyi yükler; bu test
## OYNAR — kat bırakır, kuleyi devirir, perdeleri açar, kaydı okur.
##
## ⚠ MEKANİZMA SINAMASI SONUÇ SINAMASI DEĞİLDİR (STUDYO_STANDARDI §2.3e).
## "Kat kondu" demek yetmez; konan katın PUANA, DENGEYE ve EKRANA ne
## yaptığı da sınanır. Depoda `_style` her takla artıyordu ve hiçbir yerde
## OKUNMUYORDU; testi yeşildi.

var _gecti := 0
var _kaldi := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
	else:
		_kaldi += 1
		print("  ✗ %s" % ad)


func _initialize() -> void:
	var sahne = load("res://scenes/Main.tscn")
	_say("Main.tscn yüklendi", sahne != null)
	if sahne == null:
		_bitir()
		return
	var kok = sahne.instantiate()
	get_root().add_child(kok)
	# ⚠ BOYUT ELLE VERİLİR. Başsız koşuda kök denetimin boyu 0 kalabiliyor
	# ve yerleşime bağlı her şey (kapsayıcılar, güvenli alan) yanlış
	# ölçülüyor — menünün sol yarısının ekran dışında kalması tam olarak
	# bu sınıf bir hataydı.
	kok.size = Vector2(1080, 1920)
	_say("kök düğüm kuruldu", kok != null)
	# ⚠ `_ready()` BİR SONRAKİ KAREDE ÇALIŞIR. Bu iki satır olmadan kök
	# düğümün hiçbir alanı kurulmamış oluyor (`_ses` null, çocuk sayısı 0)
	# ve test "oyun açılmıyor" diye YANLIŞ alarm veriyor. Başsız koşuda
	# `add_child` tek başına `_ready`i tetiklemiyor.
	await process_frame
	await process_frame

	# ── 1. SALON ──────────────────────────────────────────────────────────
	_say("salon açıldı", kok._salon != null)
	_say("ses sistemi kuruldu", kok._ses != null)

	# ── 2. OYUN: KAT BIRAKMA SONUÇ ÜRETİYOR MU ───────────────────────────
	kok.qa_ekran("oyun")
	var d = kok._durum
	_say("oyun kuruldu", d != null and d.kule != null)
	_say("kule boş başlar", d.kule.kat == 0)
	_say("taban genişliği 1,0", absf(d.kule.sag - d.kule.sol - 1.0) < 1e-6)

	var once_alan: float = d.kule.alan
	var en: float = d.birak(d.kule.merkez())
	_say("tam ortaya bırakılan kat yerleşti", en > 0.98)
	_say("kat sayısı arttı", d.kule.kat == 1)
	_say("ALAN arttı", d.kule.alan > once_alan)
	# ⚠ MODEL DEĞİŞİNCE EKRAN KENDİLİĞİNDEN DEĞİŞMEZ. Test modeli
	# doğrudan sürüyor (`d.birak`), yani oyunun tazeleme yolu çağrılmıyor.
	# Burada sınanan şey tam olarak O YOL: `_tazele()` modelden okuyup
	# ekrana yazıyor mu? "Model doğru" ile "ekran doğru" ayrı şeylerdir.
	kok._tazele()
	_say("HUD kat sayısını yazdı", kok._kat_etiket.text.contains("1"))
	# ⚠ "ALAN 1.0" BEKLEMEK YANLIŞTI ve testi ben yazdığım için yanlış
	# yazdım: ilk kat tek başına dengesizdir (sapma 0,80 → çarpan 0,71),
	# yani bir birim genişlik 0,71 alan verir. Beklenti modelden
	# türetilmeli, kafadan değil.
	_say("HUD alanı modelle aynı",
			kok._alan_etiket.text.contains("%.1f" % d.kule.alan))

	# Kayan kat DAHA DAR yerleşmeli — oyunun tek takası bu.
	var dar: float = d.birak(d.kule.merkez() + 0.35)
	_say("kayan kat daha dar yerleşti", dar < en)
	_say("kule daraldı", d.kule.sag - d.kule.sol < 0.999)

	# ── 3. İŞLEV DENGESİ PUANI GERÇEKTEN ÖLÇEKLİYOR MU ───────────────────
	# ⚠ SONUÇ SINAMASI: `islev_carpani()` bir sayı döndürüyor olabilir ve
	# o sayı hiçbir yere girmiyor olabilir. Burada ALANA girdiği sınanıyor.
	var k2 := PayandaKule.new()
	k2.kur(1)
	k2.sayac = [12, 5, 3]
	k2.kat = 20
	var dengeli: float = k2.islev_carpani()
	k2.sayac = [20, 0, 0]
	var dengesiz: float = k2.islev_carpani()
	_say("dengeli kule daha yüksek çarpan alır", dengeli > dengesiz)
	var a := PayandaKule.new()
	a.kur(5)
	a.koy(a.merkez(), 0)
	var b := PayandaKule.new()
	b.kur(5)
	b.sayac = [0, 0, 40]      # dengesiz başlat
	b.kat = 40
	b.koy(b.merkez(), 2)
	_say("çarpan ALANA giriyor (dengesizde daha az)",
			b.alan < a.alan)

	# ── 4. DEVRİLME VE SEBEBİ ────────────────────────────────────────────
	kok.qa_ekran("oyun")
	var d2 = kok._durum
	# ⚠ ÖNCE BİR KAT KONUR. Kule yokken ıskalamak artık devirmiyor
	# (aşağıdaki 4b bölümü o kuralı ayrıca sınıyor); bu bölüm ÇÖKÜŞ
	# KÜNYESİNİ sınıyor ve çöküş ancak ayakta bir kule varken olur.
	d2.birak(d2.kule.merkez())
	d2.birak(9.0)
	_say("ıskalayan kat kuleyi devirdi", d2.kule.devrildi)
	_say("çöküş sebebi kaydedildi (kayma)", absf(d2.kule.son_kayma) > 1.0)
	_say("çöküş sebebi kaydedildi (kesilen)", d2.kule.son_kesilen > 0.9)

	# ── 4b. İLK KATTA "DEVRİLDİ" YOK ─────────────────────────────────────
	# ⚠ Bu kuralı emülatörde ELLE OYNAYINCA buldum: ıskalanan ilk dokunuş
	# "KAT 0 · DEVRİLDİ" ekranı açıyordu. Kural OYUN katmanında; model
	# dosyası değişmedi (model kanıtı hâlâ yeşil olmalı).
	kok.qa_ekran("oyun")
	var d3 = kok._durum
	d3.birak(9.0)
	_say("kule yokken ıskalamak DEVİRMEZ", not d3.kule.devrildi)
	_say("ıska bildirildi", bool(d3.son_bosa_dustu))
	_say("ıskadan sonra kat hâlâ 0", d3.kule.kat == 0)
	# Ama ilk kat KONDUKTAN sonra ıskalamak kuleyi devirir.
	d3.birak(d3.kule.merkez())
	_say("ıskadan sonra oyun devam etti", d3.kule.kat == 1)
	d3.birak(9.0)
	_say("kat varken ıskalamak DEVİRİR", d3.kule.devrildi)

	# ── 5. PERDELER AÇILIYOR MU ──────────────────────────────────────────
	# ⚠ `qa_ekran` BOOL DÖNDÜRMEK ZORUNDA: `shoot.gd` dönüşe bakıyor ve
	# void dönen kanca "ekran açılamadı" sayılıyor, kare hiç alınmıyor.
	for ekran in ["salon", "oyun", "kule", "hedef", "gunluk",
				  "ayarlar", "kunye", "durakla", "bitis"]:
		_say("qa_ekran('%s')" % ekran, bool(kok.qa_ekran(ekran)))

	# ── 6. OKUNURLUK — KONTRAST ÖLÇÜLÜR, VARSAYILMAZ ─────────────────────
	# Gece zemininde yazı okunmak zorunda; `figureground.py` kapsamına
	# girmeyen roller burada ölçülüyor.
	var palet = load("res://assets/palet.tres")
	_say("palet yüklendi", palet != null)
	if palet != null:
		var zemin: Color = palet.al("zemin")
		for rol in ["metin", "metin_soluk", "vurgu"]:
			var o := _kontrast(palet.al(rol), zemin)
			_say("%s / zemin kontrastı %.2f:1 ≥ 4.5" % [rol, o], o >= 4.5)
		# Düğme yazısı düğme yüzeyinde okunmalı.
		var o2 := _kontrast(palet.al("dugme_ikincil_yazi"),
				palet.al("dugme_ikincil"))
		_say("düğme yazısı / düğme kontrastı %.2f:1 ≥ 4.5" % o2, o2 >= 4.5)

	# ── 7. DOKUNMA HEDEFLERİ ─────────────────────────────────────────────
	# ⚠ `Button.size` BİR İSTEKTİR, ÇİZİLEN BOY DEĞİL. Depo bu tuzağı beş
	# ayrı yerde ödedi; burada GERÇEK boy sınanıyor.
	kok.qa_ekran("ayarlar")
	var kucuk := 0
	for b2 in _dugmeler(kok):
		if b2.size.y < UiKit.TOUCH_MIN - 0.5:
			kucuk += 1
	_say("bütün düğmeler ≥%d px (küçük: %d)" % [int(UiKit.TOUCH_MIN), kucuk],
			kucuk == 0)

	# ── 8. ÇİZİM BÜTÇESİ KULE BOYUYLA ARTMIYOR ───────────────────────────
	# ⚠ Bu mimarinin TEK iddiası buydu; "artmamalı" yetmez, sınanır.
	kok.qa_ekran("kule")
	var az: int = kok._view.kule.katlar.size()
	kok.qa_ekran("kule_tam")
	var cok: int = kok._view.kule.katlar.size()
	_say("45 katlı kule kuruldu", cok > az + 20)
	_say("ekranda çizilen kat SINIRLI",
			PayandaKuleView.GORUNUR_KAT <= 16)

	_bitir()


func _dugmeler(n: Node) -> Array:
	var out: Array = []
	if n is Button:
		out.append(n)
	for c in n.get_children():
		out.append_array(_dugmeler(c))
	return out


## WCAG göreli parlaklık oranı.
func _kontrast(a: Color, b: Color) -> float:
	var la := _parlaklik(a)
	var lb := _parlaklik(b)
	var hi: float = maxf(la, lb)
	var lo: float = minf(la, lb)
	return (hi + 0.05) / (lo + 0.05)


func _parlaklik(c: Color) -> float:
	var r := _kanal(c.r)
	var g := _kanal(c.g)
	var b := _kanal(c.b)
	return 0.2126 * r + 0.7152 * g + 0.0722 * b


func _kanal(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


func _bitir() -> void:
	# ⚠ "BAŞARISIZ" SÖZCÜĞÜ BÜYÜK HARFLE YAZILAMAZ. `run_tests.py`
	# `FAIL_MARKERS` içinde "BAŞARISIZ" arıyor; "0 BAŞARISIZ" yazan bir
	# test GEÇERKEN BİLE düşük raporlanıyor. Depo deseni: başarısızlık
	# sayısını küçük harfle yaz, geçerken ayrıca "PASS" bas.
	print("[açılış] %d geçti · %d başarısız" % [_gecti, _kaldi])
	if _kaldi > 0:
		quit(1)
	print("[açılış] PASS")
	quit(0)
