extends SceneTree
## GÜNLÜK GÖREV HAVUZU VERİSİ. Exit 0 = PASS.
##
## ── NEDEN AYRI TEST ────────────────────────────────────────────────────────
##
## `gorev_check.gd` zincir MEKANİĞİNİ ölçüyor (ön dolum, taşıma, teslim).
## Bu test VERİYİ ölçüyor: havuzdaki görevler oynanabilir mi.
##
## İkisi ayrı çünkü ayrı bozulurlar. Mekanik kusursuz olabilir ama havuzda
## "60 ürün birleştir" yazıyorsa görev günlük olmaktan çıkar ve zincir kırılır;
## oyuncu her gün aynı yarım görevle karşılaşır.
##
## Ölçülen sessiz kusurlar:
##   1. Hedef günlük oturuma sığmıyor → zincir kırılır
##   2. Oyunun bir fiili hiç ödüllendirilmiyor → o fiil ölü hisseder
##   3. Sert para (elmas) sık dağıtılıyor → sertliğini kaybeder
##   4. Ödül türü tanımsız → sessizce hiçbir şey verilmez

const GZ := preload("res://addons/umuty_engine/scripts/gorev_zinciri.gd")

## Bir günlük oturumun üst sınırı. Tipik gün hedefi 4+gün müşteri; oyuncu
## 15-40 birleşme yapıyor. Bunun belirgin üstü "yarın işi" olur.
const GUNLUK_UST := 25

func _initialize() -> void:
	var hatalar: Array[String] = []

	var f := FileAccess.open("res://data/content/gorevler.json", FileAccess.READ)
	if f == null:
		print("[gorev_verisi] HATA: gorevler.json yok")
		quit(1)
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if not (v is Array) or (v as Array).is_empty():
		print("[gorev_verisi] HATA: gorevler.json boş ya da dizi değil")
		quit(1)
		return
	var havuz: Array = v

	var turler: Dictionary = {}
	var oduller: Dictionary = {}
	var adlar: Dictionary = {}

	for i in havuz.size():
		var g: Dictionary = havuz[i]
		var ad := String(g.get("ad", ""))
		var tur := String(g.get("tur", ""))
		var hedef := int(g.get("hedef", 0))

		if ad.strip_edges() == "":
			hatalar.append("görev %d adsız" % i)
		if adlar.has(ad):
			hatalar.append("görev adı yineleniyor: '%s'" % ad)
		adlar[ad] = true
		if tur == "":
			hatalar.append("görev %d ('%s') türsüz" % [i, ad])
		turler[tur] = int(turler.get(tur, 0)) + 1

		# ── 1) HEDEF GÜNLÜK OTURUMA SIĞIYOR MU ─────────────────────────────
		if hedef < 1:
			hatalar.append("'%s' hedefi %d — en az 1 olmalı" % [ad, hedef])
		elif hedef > GUNLUK_UST:
			hatalar.append("'%s' hedefi %d — günlük üst sınır %d, bu görev 'yarın işi' olur ve zincir kırılır"
				% [ad, hedef, GUNLUK_UST])

		# ── 2) ÖDÜL GEÇERLİ Mİ ─────────────────────────────────────────────
		var o: Dictionary = g.get("odul", {})
		var para := String(o.get("para", ""))
		var adet := int(o.get("adet", 0))
		if para == "":
			hatalar.append("'%s' ödülsüz" % ad)
		elif not ["coin", "elmas", "malzeme"].has(para):
			hatalar.append("'%s' tanımsız para veriyor: '%s' — sessizce hiçbir şey verilmez"
				% [ad, para])
		if adet < 1:
			hatalar.append("'%s' ödül adedi %d" % [ad, adet])
		oduller[para] = int(oduller.get(para, 0)) + 1

	# ── 3) OYUNUN HER FİİLİ ÖDÜLLENDİRİLİYOR MU ────────────────────────────
	for gerekli in ["birlesme", "servis", "satis", "jenerator"]:
		if not turler.has(gerekli):
			hatalar.append("'%s' fiili hiçbir görevde yok — o fiil ödülsüz kalır" % gerekli)

	# ── 4) SERT PARA SEYREK Mİ ─────────────────────────────────────────────
	var elmas := int(oduller.get("elmas", 0))
	if float(elmas) > float(havuz.size()) / 3.0:
		hatalar.append("elmas ödülü %d/%d görevde — üçte birden sık, sert para sertliğini kaybeder"
			% [elmas, havuz.size()])
	if elmas == 0:
		hatalar.append("hiçbir görev elmas vermiyor — sert paranın kaynağı yok")

	# ── 5) HAVUZ ZİNCİRİ BESLEYECEK KADAR UZUN MU ──────────────────────────
	# Çok kısa havuz ikinci gün tahmin edilebilir olur.
	if havuz.size() < 8:
		hatalar.append("havuzda yalnız %d görev var — ikinci gün tekrar başlar" % havuz.size())

	# ── 6) VERİ ZİNCİRLE GERÇEKTEN ÇALIŞIYOR MU ────────────────────────────
	# Tanımları gerçek zincire yükleyip bir tur döndür.
	var z = GZ.new("t_veri_")
	var tanimlar: Array = []
	for g2 in havuz:
		tanimlar.append({"tur": String((g2 as Dictionary).get("tur", "")),
			"hedef": int((g2 as Dictionary).get("hedef", 1)),
			"ad": String((g2 as Dictionary).get("ad", ""))})
	z.tanimla(tanimlar)
	var tamamlanan := 0
	for _tur in havuz.size():
		var g3: Dictionary = z.etkin()
		if g3.is_empty():
			hatalar.append("zincir boş görev döndürdü")
			break
		z.ilerlet(String(g3.get("tur", "")), int(g3.get("hedef", 1)))
		if not z.tamam_mi():
			hatalar.append("'%s' hedefi kadar ilerlendi ama tamamlanmadı"
				% String(g3.get("ad", "")))
			break
		z.teslim()
		tamamlanan += 1
	if tamamlanan != havuz.size():
		hatalar.append("havuzun tamamı dönülemedi: %d/%d" % [tamamlanan, havuz.size()])

	if hatalar.is_empty():
		print("[gorev_verisi] PASS — %d görev · türler %s · elmas %d/%d (seyrek) · havuz tam tur döndü"
			% [havuz.size(), str(turler), elmas, havuz.size()])
		quit(0)
	else:
		for h in hatalar:
			print("[gorev_verisi] HATA: %s" % h)
		quit(1)
