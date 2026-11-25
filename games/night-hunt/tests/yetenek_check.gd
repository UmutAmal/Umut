extends SceneTree
## YETENEK SİSTEMİ: 24'ÜN HEPSİ TEKLİF EDİLİYOR MU, HEPSİ BAĞLI MI?
## Çıkış 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## Yetenek sistemi yazıldı (`systems/yetenek.gd`, 430 satır) ve 24 yetenek
## `data/content/yetenekler.json` içine kondu — ama depoda `Yetenek` adı
## KENDİ DOSYASI DIŞINDA HİÇBİR YERDE GEÇMİYORDU. Yani sistem vardı, oyuncu
## yoktu: 24 yeteneğin TAMAMI ölü içerikti ve hiçbir test bunu görmüyordu.
##
## Bu, bu deponun en sık tekrarlanan kusuru (98 hikâye bölümü, 70 arena,
## 6 dalga tipi) ama burada en uç hâliyle: içeriğin %100'ü erişilemezdi.
## Bu yüzden test önce ŞUNU sorar: sistem gerçekten oyuna bağlı mı?
##
##   A. BAĞLI MI     — sahne `Yetenek`i kuruyor mu, dalga temizlenince
##                     yükseliş açılıyor mu?
##   B. ERİŞİLEBİLİR — 500 koşuda 24 yeteneğin hepsi teklif ediliyor mu?
##                     Dağılım ne kadar çarpık?
##   C. ETKİLİ Mİ    — her yeteneğin bir OKUYANI var mı? Kataloğa yazılıp
##                     hiçbir çağrı noktasında okunmayan yetenek, sayaçta
##                     görünen ama oyunda olmayan bir şeydir.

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


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	_a_bagli_mi()
	_b_erisilebilirlik()
	_c_etkili_mi()
	if _hatalar.is_empty():
		print("[yetenek] PASS")
		quit(0)
	else:
		for h in _hatalar:
			print("FAIL: " + h)
		quit(1)
	return true


## ── A) SİSTEM SAHNEYE BAĞLI MI ─────────────────────────────────────────────
func _a_bagli_mi() -> void:
	if _m.yetenek == null:
		_hatalar.append("sahne Yetenek sistemini kurmuyor — 24 yeteneğin tamamı ölü içerik")
		return
	if _m.yetenek.katalog.size() < 24:
		_hatalar.append("katalogda %d yetenek var, 24 bekleniyor"
			% _m.yetenek.katalog.size())
	# Yükseliş gerçekten üretiliyor mu (dalga temizlenmesini beklemeden,
	# üretim kodunun aynısı çağrılarak).
	var teklif: Array = _m.yetenek.yukselis()
	if teklif.size() != _m.yetenek.TEKLIF:
		_hatalar.append("yükseliş %d teklif verdi, %d bekleniyor"
			% [teklif.size(), _m.yetenek.TEKLIF])
	# Seçim gerçekten taşınıyor mu
	if not teklif.is_empty():
		var ilk := String(teklif[0])
		_m.yetenek.sec(ilk)
		if not _m.yetenek.var_mi(ilk):
			_hatalar.append("seçilen yetenek (%s) taşınanlara girmiyor" % ilk)
	# KAP: aynı anda taşınabilecek yetenek sınırlı olmalı. Sınır yoksa
	# oyuncu zamanla hepsini toplar ve seçim anı anlamını yitirir.
	for k in _m.yetenek.katalog:
		_m.yetenek.sec(String((k as Dictionary).get("anahtar", "")))
	if _m.yetenek.tasinan.size() > _m.yetenek.SLOT:
		_hatalar.append("kap taşıyor: %d yetenek taşınıyor, sınır %d"
			% [_m.yetenek.tasinan.size(), _m.yetenek.SLOT])


## ── B) 24'ÜN HEPSİ TEKLİF EDİLİYOR MU ──────────────────────────────────────
## `teklif_uret` SAF bir fonksiyon (yan etkisi yok), bu yüzden 500 koşuyu
## sahne kurmadan benzetebiliyoruz. Sahne kurup dalga temizlemek dakikalar
## sürerdi ve test kimse koşturmadığı için çürürdü.
func _b_erisilebilirlik() -> void:
	if _m.yetenek == null:
		return
	var y = _m.yetenek
	var sayim := {}
	for k in y.katalog:
		sayim[String((k as Dictionary).get("anahtar", ""))] = 0
	# Farklı koşular = farklı tohum. Farklı DURUMLAR da denenmeli: teklif
	# havuzu o dalgada ölçülen sıkıntıya göre ağırlıklandığı için tek bir
	# durumla ölçmek havuzun bir kısmını hiç görmemek demektir.
	var durumlar: Array = [
		{}, {"kusatma": 1.0}, {"dayanikli": 1.0}, {"mesafe": 1.0},
		{"karanlik": 1.0}, {"muhimmat": 1.0}, {"hayatta": 1.0},
	]
	for kosu in 500:
		var elde: Array = []
		for seviye in range(1, 9):
			var durum: Dictionary = durumlar[(kosu + seviye) % durumlar.size()]
			var t: Array = y.teklif_uret(seviye, durum, elde, kosu)
			for a in t:
				var ad := String(a)
				sayim[ad] = int(sayim.get(ad, 0)) + 1
			if not t.is_empty():
				elde.append(String(t[0]))
	var hic: Array = []
	var en_az := 1 << 30
	var en_cok := 0
	for a in sayim.keys():
		var n: int = int(sayim[a])
		if n == 0:
			hic.append(String(a))
		en_az = mini(en_az, n)
		en_cok = maxi(en_cok, n)
	if not hic.is_empty():
		_hatalar.append("500 koşuda hiç teklif edilmeyen %d yetenek: %s"
			% [hic.size(), str(hic)])
	else:
		print("[yetenek] 500 koşu · 24 yetenek · en az %d, en çok %d teklif (çarpıklık %.1f×)"
			% [en_az, en_cok, float(en_cok) / maxf(float(en_az), 1.0)])
		# ÇARPIKLIK DA BİR KUSURDUR: 40 kat fark, pratikte "hiç çıkmıyor"
		# demektir. Sıfır olmaması yetmez.
		if float(en_cok) / maxf(float(en_az), 1.0) > 8.0:
			_hatalar.append("teklif dağılımı çok çarpık (%.1f×) — bazı yetenekler pratikte görülmez"
				% (float(en_cok) / maxf(float(en_az), 1.0)))


## ── C) HER YETENEĞİN BİR OKUYANI VAR MI ────────────────────────────────────
## Kataloğa yazılıp hiçbir çağrı noktasında okunmayan yetenek, seçildiğinde
## HİÇBİR ŞEY yapmaz. Oyuncu için bu, bozuk bir vaattir.
##
## Ölçüm iki yoldan yapılıyor:
##   1. Sistemin kendi içinde bir davranışı var mı (`savurma_hazir`,
##      `kanama_tik`, `olum_bildir`, `ikinci_nefes_kullan`, `acilis_acik`
##      gibi adlandırılmış yollar).
##   2. Oyun kodu `etkin()`/`guc()`/`var_mi()` ile o anahtarı okuyor mu.
## İkisinden hiçbiri yoksa yetenek ölüdür.
func _c_etkili_mi() -> void:
	if _m.yetenek == null:
		return
	var kaynak := ""
	for yol in ["res://scripts/main.gd", "res://scripts/entities/player.gd",
			"res://scripts/systems/yetenek.gd"]:
		var f := FileAccess.open(yol, FileAccess.READ)
		if f:
			kaynak += f.get_as_text()
			f.close()
	var okunmayan: Array = []
	for k in _m.yetenek.katalog:
		var kd: Dictionary = k
		var anahtar := String(kd.get("anahtar", ""))
		# Anahtarın kaynakta geçmesi yetmez — KATALOĞUN KENDİSİ de kaynakta
		# değil JSON'da, yani buradaki eşleşme gerçekten bir çağrı noktasıdır.
		if kaynak.find('"%s"' % anahtar) < 0:
			okunmayan.append(anahtar)
	if not okunmayan.is_empty():
		_hatalar.append("%d yetenek hiçbir çağrı noktasında okunmuyor — seçilse de hiçbir şey yapmaz: %s"
			% [okunmayan.size(), str(okunmayan)])
