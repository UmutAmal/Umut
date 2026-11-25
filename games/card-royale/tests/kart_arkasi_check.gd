extends SceneTree
## KART ARKASI KOLEKSİYONU: 120 ARKA GERÇEKTEN AYRI VE ULAŞILABİLİR Mİ?
## Çıkış 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## Kart arkası prosedürel çiziliyor, yani "120 arka" bir dosya sayısı değil
## bir AYIRT EDİLEBİLİRLİK iddiası. Bu depoda aynı iddia bir kez çürüdü:
## 104 kozmetik üretildi, sayaç yeşil oldu, ama hepsi aynı eksende (ton)
## üretildiği için birbirinden ayrılmıyordu. Ölçülen kural: **ton farkı
## 0,04'ün (14,4°) altındaysa göz ayırt etmez.**
##
## Dört soru sorulur:
##   A. KATALOG    — 120 arka yüklendi mi?
##   B. BİÇİM      — renk ÇIKARILSA geriye kaç farklı arka kalır? Cevap
##                   düşükse ayrım renge yaslıdır ve iddia çürüktür.
##   C. TON        — aynı biçimi paylaşan arkaların tonu ölçülebilir
##                   uzaklıkta mı? (`varyant.gd::gorunur_mesafe`, doygunluğu
##                   da sayar: iki gri arasındaki "ton farkı" ekranda yoktur)
##   D. ULAŞILABİLİR — hepsi açılabiliyor mu, kilit gerçek mi, ve seçilen
##                   arka ÇİZİME gerçekten ulaşıyor mu?

const VARYANT := preload("res://addons/umuty_engine/scripts/varyant.gd")

var _f := 0
var _m: Node
var _hatalar: Array[String] = []


func _initialize() -> void:
	var d := DirAccess.open("user://")
	if d:
		for f in d.get_files():
			if f.ends_with(".save"):
				d.remove(f)
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _hs(hex: String) -> Vector2:
	var c := Color(hex)
	return Vector2(c.h, c.s)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	var ts = _store()
	if ts == null:
		_hatalar.append("ThemeStore bulunamadı — arka koleksiyonu sınanamıyor")
		return _bitir()
	var kat: Array = ts.arkalar()

	_a_katalog(kat)
	_b_bicim(kat)
	_c_ton(kat)
	_d_ulasilabilir(ts, kat)
	_e_yuzler(ts)
	return _bitir()


func _store():
	for yol in ["/root/ThemeStore", "/root/Themes"]:
		if root.has_node(yol):
			return root.get_node(yol)
	# Otoload değilse sahnede ara
	for c in _m.get_children():
		if c.has_method("arkalar"):
			return c
	if _m.has_method("arkalar"):
		return _m
	for c in root.get_children():
		if c.has_method("arkalar"):
			return c
	return null


func _bitir() -> bool:
	if _hatalar.is_empty():
		print("[arka] PASS")
		quit(0)
	else:
		for h in _hatalar:
			print("FAIL: " + h)
		quit(1)
	return true


## ── E) SEKİZ KART YÜZÜ GERÇEKTEN FARKLI ÇİZİYOR MU ─────────────────────────
## `FACE_STYLE` bir sayı; sayıyı değiştirip çizimin değişmediği bir dünyada
## "8 kart yüzü" iddiası boştur.
##
## Ölçüm ATLAS DAMGASI üzerinden yapılıyor, piksel karşılaştırmasıyla değil.
## Sebep: kartlar tek bir atlasa bir kez rasterleştiriliyor ve her kare o
## atlastan çiziliyor (bkz. `CardArt._palette_stamp` notu). Biçim damgaya
## girmiyorsa atlas GEÇERSİZ SAYILMAZ ve sekiz yüz aynı görünür — tema
## renklerinde ve arka motifinde yaşanan hatanın aynısı. Yani buradaki
## soru "çizim farklı mı" değil, "farklı çizim ekrana ULAŞIYOR mu".
##
## Ayrıca `dört renk` biçiminin gerçekten dört ayrı renk verdiği ölçülüyor:
## klasik destede kupa ile karo AYNI kırmızıdır ve hızlı oyunda karışır;
## bu biçimin tek varlık sebebi o karışmayı bitirmek.
func _e_yuzler(ts) -> void:
	var yuzler: Array = ts.yuzler()
	if yuzler.size() < 8:
		_hatalar.append("%d kart yüzü var, hedef 8" % yuzler.size())
		return
	var eski := CardArt.FACE_STYLE
	var imzalar := {}
	for i in yuzler.size():
		CardArt.FACE_STYLE = i
		# Parmak izi: yüz biçimi atlas damgasına girmeli, yoksa biçim
		# değişince eski atlas kullanılmaya devam eder ve sekiz yüz aynı
		# görünür (tema renklerinde ve motifte yaşanan hatanın aynısı).
		var d := CardArt._palette_stamp()
		if imzalar.has(d):
			_hatalar.append("%s ile %s aynı atlas damgasını üretiyor — biçim değişimi görünmez"
				% [String((yuzler[i] as Dictionary)["ad"]),
				   String(imzalar[d])])
		imzalar[d] = String((yuzler[i] as Dictionary)["ad"])
	CardArt.FACE_STYLE = eski

	# DÖRT RENK: dört tür dört AYRI renk almalı ve ikisi birbirine
	# karışmamalı. Ton mesafesi 0,04'ün altındaysa ayrım yoktur.
	var renkler: Array = CardArt.DORT_RENK
	if renkler.size() != 4:
		_hatalar.append("dört renkli deste paleti %d renk taşıyor" % renkler.size())
		return
	for i in 4:
		for j in range(i + 1, 4):
			var a: Color = renkler[i]
			var b: Color = renkler[j]
			var d2: float = VARYANT.gorunur_mesafe(Vector2(a.h, a.s), Vector2(b.h, b.s))
			# Ton VEYA parlaklık ayırabilir; ikisi de yoksa iki tür karışır.
			var parlak: float = absf(a.get_luminance() - b.get_luminance())
			if d2 < 0.04 and parlak < 0.12:
				_hatalar.append("dört renkli destede %d. ve %d. tür ayrılmıyor (ton %.3f, parlaklık %.3f)"
					% [i, j, d2, parlak])
	print("[arka] 8 kart yüzü ayrı damga üretiyor · dört renkli deste ayrışıyor")


func _a_katalog(kat: Array) -> void:
	if kat.size() < 120:
		_hatalar.append("katalogda %d arka var, hedef 120" % kat.size())


## ── B) RENK ÇIKARILSA GERİYE NE KALIR ──────────────────────────────────────
## Bu, "120 arka" iddiasının en dürüst sınavı. Ayrım renge yaslıysa renk
## çıkınca sayı çöker. Burada beklenen: 8 geometri × 5 yoğunluk = 40 biçim.
func _b_bicim(kat: Array) -> void:
	var bicim := {}
	for a in kat:
		var ad: Dictionary = a
		bicim["%d|%d" % [int(ad.get("motif", 0)), int(ad.get("yogunluk", 0))]] = true
	print("[arka] renk çıkarılınca kalan biçim: %d / %d arka" % [bicim.size(), kat.size()])
	if bicim.size() < 40:
		_hatalar.append("renk çıkarılınca yalnız %d biçim kalıyor — ayrım renge yaslı"
			% bicim.size())


## ── C) AYNI BİÇİMİ PAYLAŞANLARIN TONU AYRILIYOR MU ─────────────────────────
## Aynı geometri ve yoğunlukta iki arka varsa onları ayıracak tek şey tondur.
## `gorunur_mesafe` doygunluğu da sayar — iki soluk rengin "ton farkı"
## ekranda yoktur ve bu fonksiyon onu 0 döndürür.
func _c_ton(kat: Array) -> void:
	var en_yakin := 9.0
	var cift := ""
	for i in kat.size():
		for j in range(i + 1, kat.size()):
			var a: Dictionary = kat[i]
			var b: Dictionary = kat[j]
			if int(a.get("motif", 0)) != int(b.get("motif", 0)):
				continue
			if int(a.get("yogunluk", 0)) != int(b.get("yogunluk", 0)):
				continue
			var d: float = VARYANT.gorunur_mesafe(
				_hs(String(a["back"])), _hs(String(b["back"])))
			if d < en_yakin:
				en_yakin = d
				cift = "%s ↔ %s" % [a.get("ad", "?"), b.get("ad", "?")]
			if d < 0.04:
				_hatalar.append("%s ile %s aynı biçimde ve tonları ayrılmıyor (%.4f < 0,04)"
					% [a.get("ad", "?"), b.get("ad", "?"), d])
	if cift != "":
		print("[arka] aynı biçimdeki en yakın ton çifti: %s (%.4f)" % [cift, en_yakin])


## ── D) ULAŞILABİLİR Mİ VE ÇİZİME VARIYOR MU ────────────────────────────────
func _d_ulasilabilir(ts, kat: Array) -> void:
	# Hepsi 240 rozette açılmalı — oyunda o kadar rozet var.
	var acik: Array = ts.acik_arkalar(240)
	if acik.size() != kat.size():
		_hatalar.append("240 rozette yalnız %d/%d arka açık — kalanı ölü içerik"
			% [acik.size(), kat.size()])
	if ts.acik_arkalar(0).is_empty():
		_hatalar.append("hiçbir arka baştan açık değil — oyuncu ilk kartı çizemez")

	# KİLİT GERÇEK Mİ: açılmamış bir arka kuşanılabiliyorsa kilit süstür.
	var en_pahali: Dictionary = {}
	for a in kat:
		if int((a as Dictionary).get("rozet", 0)) > int(en_pahali.get("rozet", -1)):
			en_pahali = a
	if not en_pahali.is_empty() and int(en_pahali.get("rozet", 0)) > 0:
		if ts.arka_kusan(String(en_pahali["id"]), 0):
			_hatalar.append("%s rozet 0 ile kuşanıldı — kilit gerçek değil"
				% en_pahali.get("ad", "?"))

	# ── SEÇİLEN ARKA ÇİZİME ULAŞIYOR MU ────────────────────────────────────
	# Katalog doğru olsa da `apply()` onu CardArt'a taşımıyorsa oyuncu hep
	# aynı arkayı görür. Bu, bu depodaki en sık hatanın (içerik dosyada
	# durur, oyunda görünmez) tam şekli.
	var hedef: Dictionary = kat[7]
	if not ts.arka_kusan(String(hedef["id"]), 240):
		_hatalar.append("açık bir arka kuşanılamadı: %s" % hedef.get("ad", "?"))
		return
	if not CardArt.BACK.is_equal_approx(Color(String(hedef["back"]))):
		_hatalar.append("kuşanılan arkanın rengi CardArt'a geçmiyor")
	if CardArt.BACK_MOTIF != int(hedef["motif"]):
		_hatalar.append("kuşanılan arkanın motifi CardArt'a geçmiyor (%d ≠ %d)"
			% [CardArt.BACK_MOTIF, int(hedef["motif"])])
	if not is_equal_approx(CardArt.BACK_DENSITY, float(hedef["yogunluk_olcek"])):
		_hatalar.append("kuşanılan arkanın yoğunluğu CardArt'a geçmiyor (%.2f ≠ %.2f)"
			% [CardArt.BACK_DENSITY, float(hedef["yogunluk_olcek"])])

	# YOĞUNLUK ATLAS PARMAK İZİNE GİRİYOR MU: girmezse yoğunluk değişince
	# eski atlas kullanılmaya devam eder ve beş yoğunluk aynı görünür.
	var damga_a := CardArt._palette_stamp()
	CardArt.BACK_DENSITY = float(hedef["yogunluk_olcek"]) * 1.7
	var damga_b := CardArt._palette_stamp()
	CardArt.BACK_DENSITY = float(hedef["yogunluk_olcek"])
	if damga_a == damga_b:
		_hatalar.append("yoğunluk atlas parmak izine girmiyor — değişince eski atlas kalır")
