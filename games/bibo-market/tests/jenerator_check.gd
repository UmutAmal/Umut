extends SceneTree
## JENERATÖR ↔ BÖLGE BAĞI. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Jeneratörler artık bölgeye bağlı: 8 bölge × 5 jeneratör (3 kendi + 2 devralınan) = 24. Bağlamada tek
## bir hata oyunu SESSİZCE oynanamaz hâle getirir:
##
##   Bir bölgede iki jeneratör AYNI zinciri beslerse, üçüncü zincire hiç eşya
##   gelmez. O zincirin siparişleri asla karşılanamaz, albümü asla dolmaz ve
##   oyuncu sebebini göremez — ekranda her şey normal görünür.
##
## İkinci hata: jeneratörün beslediği zincir bölge dışında kalırsa tahtaya
## yabancı eşya düşer ve bir daha eşini bulamaz (kalıcı kilit).
##
## Test bütün bölgeleri tek tek dolaşır; hiçbiri atlanmaz.

var _f := 0
var _m: Node
var _hatalar: Array[String] = []

func _initialize() -> void:
	_kaydi_sil()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _kaydi_sil() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false

	var jl: Array = _m._jeneratorler
	if jl.is_empty():
		_hatalar.append("jeneratorler.json yüklenmedi")
	var bolge_sayisi: int = (_m._bolgeler as Array).size()
	# Bölge başına 5 jeneratör: kendi 3'ü + komşudan devralınan 2'si.
	# Gerekçe GDD §4c — 3 aktif zincirde sabırlı oyuncu tahtayı tavanda
	# tutuyordu (%38) ve bu yalnız bir oyun tarzını affeden bir tasarımdı.
	const BOLGE_BASINA := 5
	if jl.size() != bolge_sayisi * BOLGE_BASINA:
		_hatalar.append("%d jeneratör var, %d olmalı (%d bölge × %d)"
			% [jl.size(), bolge_sayisi * BOLGE_BASINA, bolge_sayisi, BOLGE_BASINA])

	# ── HER BÖLGE TEK TEK ──────────────────────────────────────────────────
	# Denetim JENERATÖR ÖRNEĞİ üzerinden yapılır. Eski sürüm mekanik adıyla
	# (`_jen("saksi")`) soruyordu ve mekaniğin İLK örneğini alıyordu; aynı
	# mekanikten iki örnek olan bölgelerde ikincisi hiç denetlenmezdi.
	for b in bolge_sayisi:
		_m.bolge = b
		_m._bolge_uygula()
		var aktif: Array = (_m._aktif as Array)
		var kayit: Array = (_m._jenler as Array)
		var beslenen: Dictionary = {}
		var bolge_adlari: Dictionary = {}
		if kayit.size() != aktif.size():
			_hatalar.append("bölge %d: %d zincir aktif ama %d jeneratör kurulu"
				% [b, aktif.size(), kayit.size()])
		for gi in kayit.size():
			var j: Dictionary = kayit[gi]
			var ad := String(j.get("ad", ""))
			if ad == "":
				_hatalar.append("bölge %d · %d. jeneratör adsız" % [b, gi])
			# Ad bölge İÇİNDE benzersiz olmalı. Bölgeler ARASINDA aynı ad
			# artık kusur değil: devralınan jeneratör bilerek komşununkiyle
			# aynı adı taşır — oyuncu onu tanısın diye.
			if bolge_adlari.has(ad):
				_hatalar.append("bölge %d · aynı ad iki jeneratörde: '%s'" % [b, ad])
			bolge_adlari[ad] = gi

			var z: int = int(aktif[int(j.get("yuva", gi)) % aktif.size()])
			# 1) BÖLGE İÇİNDE Mİ
			if not aktif.has(z):
				_hatalar.append("bölge %d · '%s' bölge dışı zincir besliyor: %d"
					% [b, ad, z])
			# 2) ÇAKIŞMA VAR MI — testin çekirdeği
			if beslenen.has(z):
				_hatalar.append("bölge %d · '%s' ile '%s' AYNI zinciri (%d) besliyor — bir zincire hiç eşya gelmez"
					% [b, String(beslenen[z]), ad, z])
			beslenen[z] = ad

			# 3) RENK GEÇERLİ Mİ
			var r: Color = j.get("renk", Color(0, 0, 0, 0))
			if r.a <= 0.0:
				_hatalar.append("bölge %d · '%s' rengi geçersiz" % [b, ad])

			# 4) TAHTADA GERÇEKTEN DURUYOR MU — kayıt ile tahta ayrışmasın
			var hc := int(j.get("cell", -1))
			if hc < 0 or hc >= _m.grid.size() or _m.grid[hc] == null \
					or not (_m.grid[hc] as Dictionary).has("gen"):
				_hatalar.append("bölge %d · '%s' kayıtta var ama tahtada yok" % [b, ad])
			elif int((_m.grid[hc] as Dictionary).get("jen", -1)) != gi:
				_hatalar.append("bölge %d · '%s' hücresi başka jeneratöre işaret ediyor — dokunma yanlış yere gider"
					% [b, ad])

		# Her aktif zincir beslenmeli; beslenmeyen zincir sipariş verir ama
		# eşyası gelmez.
		if beslenen.size() != aktif.size():
			_hatalar.append("bölge %d: %d zincir var ama %d tanesi besleniyor"
				% [b, aktif.size(), beslenen.size()])

	# ── BÖLGE AMBİYANSI ────────────────────────────────────────────────────
	# Her bölgenin kendi atmosferi olmalı ve ikisi aynı olmamalı: aynı ses
	# iki bölgede çalarsa bölge değişimi kulakta HİÇ duyulmaz ve mimarinin
	# yarısı boşa gider.
	var ambler: Dictionary = {}
	for b3 in bolge_sayisi:
		_m.bolge = b3
		_m._bolge_uygula()
		var a := String(_m._bolge_ambiyansi())
		if a == "":
			_hatalar.append("bölge %d ambiyanssız" % b3)
			continue
		if ambler.has(a):
			_hatalar.append("bölge %d ve %d aynı ambiyansı ('%s') kullanıyor — bölge değişimi duyulmaz"
				% [int(ambler[a]), b3, a])
		ambler[a] = b3
		if not ResourceLoader.exists("res://assets/audio/proc/%s.ogg" % a):
			_hatalar.append("bölge %d · ambiyans dosyası yok: %s" % [b3, a])

	# ── AÇILIŞTA YERLEŞİM BELİRLENİMLİ Mİ ──────────────────────────────────
	# Jeneratörler tahtanın sabit mobilyasıdır; her açılışta AYNI yerde
	# olmalılar. Bir süre öyle değildi: kurulum açılış eşyalarından SONRA
	# çalışıyordu, eşyalar tercih hücrelerini kapıyor ve jeneratör en yakın
	# boşa kayıyordu — iki koşu iki farklı yerleşim üretti, biri köşeye
	# düştü. Ekran görüntüsünde fark edildi; test o hâlde de GEÇİYORDU.
	for gy in (_m._jenler as Array).size():
		var jy: Dictionary = (_m._jenler as Array)[gy]
		if int(jy.get("cell", -1)) != int(_m._jen_tercih(gy)):
			_hatalar.append("açılışta %d. jeneratör hücre %d'de — tercihi %d; yerleşim kaymış"
				% [gy, int(jy.get("cell", -1)), int(_m._jen_tercih(gy))])

	# ── AYNI MEKANİKTEN İKİNCİ ÖRNEĞE DOKUNMA ──────────────────────────────
	#
	# Bu denetim olmadan test bir kusuru GÖREMİYORDU ve bunu karşı sınama
	# gösterdi: dokunma yönlendirmesi hücredeki `jen` yerine mekanik adına
	# göre yapılsa (eski `_jen_bul(kind)` yolu) ikinci sandığa dokunmak
	# BİRİNCİ sandığı harcar, yanlış zinciri doğurur — ve tüm testler yine
	# geçerdi, çünkü hiçbiri ikinci örneğe dokunmuyordu.
	#
	# Bölge 0'da iki sandık (yuva 0 ve 3) ve iki saksı (yuva 1 ve 4) var.
	_m.bolge = 0
	_m._bolge_uygula()
	for ic in _m.grid.size():
		if _m.grid[ic] != null and not (_m.grid[ic] as Dictionary).has("gen"):
			(_m.grid[ic]["node"] as Node).queue_free()
			_m.grid[ic] = null
	var mek_say: Dictionary = {}
	for jx in (_m._jenler as Array):
		var mk2 := String((jx as Dictionary).get("mekanik", ""))
		mek_say[mk2] = int(mek_say.get(mk2, 0)) + 1
	var ikizli := false
	for gi2 in (_m._jenler as Array).size():
		var j2: Dictionary = (_m._jenler as Array)[gi2]
		var mk3 := String(j2.get("mekanik", ""))
		if int(mek_say.get(mk3, 0)) < 2 or gi2 == int(_m._jen_bul(mk3)):
			continue        # yalnız İKİNCİ (ve sonraki) örnekleri dene
		ikizli = true
		var ilk: int = int(_m._jen_bul(mk3))
		var ilk_sarj: int = int((_m._jenler as Array)[ilk].get("sarj", 0))
		var bekl_zincir: int = int((_m._aktif as Array)[
			int(j2.get("yuva", gi2)) % (_m._aktif as Array).size()])
		j2["sarj"] = 3
		_m.total_coins = 999           # fırınsa bedeli karşılasın
		var once: int = _m._count_items()
		_m.tap_cell(int(j2.get("cell", -1)))
		if _m._count_items() != once + 1:
			_hatalar.append("ikinci '%s' örneğine dokunma eşya doğurmadı" % mk3)
			continue
		var bulundu2 := false
		for ic2 in _m.grid.size():
			if _m.grid[ic2] == null or (_m.grid[ic2] as Dictionary).has("gen"):
				continue
			if int(_m.grid[ic2]["chain"]) == bekl_zincir and int(_m.grid[ic2]["tier"]) == 0:
				bulundu2 = true
		if not bulundu2:
			_hatalar.append("ikinci '%s' örneği yanlış zincir doğurdu — %d bekleniyordu"
				% [mk3, bekl_zincir])
		if int(_m._mek_maks(mk3)) > 0:
			if int(j2.get("sarj", 0)) != 2:
				_hatalar.append("ikinci '%s' örneğinin şarjı düşmedi (%d)"
					% [mk3, int(j2.get("sarj", 0))])
			if int((_m._jenler as Array)[ilk].get("sarj", 0)) != ilk_sarj:
				_hatalar.append("ikinci '%s' örneğine dokunmak BİRİNCİ örneğin şarjını harcadı"
					% mk3)
	if not ikizli:
		_hatalar.append("bölge 0'da aynı mekanikten iki örnek yok — bu denetim hiçbir şey sınamıyor")

	# ── GERÇEK DOĞUM DENEMESİ ──────────────────────────────────────────────
	# Tanım doğru olabilir ama kod başka yerden zincir seçiyor olabilir.
	# Son bölgede gerçekten eşya doğurup zincirini denetle.
	_m.bolge = maxi(bolge_sayisi - 1, 0)
	_m._bolge_uygula()
	for i in _m.grid.size():
		if _m.grid[i] != null and not (_m.grid[i] as Dictionary).has("gen"):
			(_m.grid[i]["node"] as Node).queue_free()
			_m.grid[i] = null
	var dogdu := 0
	for _k in 12:
		if _m.spawn_new():
			dogdu += 1
	for i2 in _m.grid.size():
		if _m.grid[i2] == null or (_m.grid[i2] as Dictionary).has("gen"):
			continue
		if not (_m._aktif as Array).has(int(_m.grid[i2]["chain"])):
			_hatalar.append("son bölgede doğan eşya bölge dışı: zincir %d"
				% int(_m.grid[i2]["chain"]))
			break

	if _hatalar.is_empty():
		print("[jenerator] PASS — %d jeneratör · %d bölge × 5 jeneratör (3 kendi + 2 devralınan) · çakışma yok · %d benzersiz ambiyans · %d eşya doğdu"
			% [jl.size(), bolge_sayisi, ambler.size(), dogdu])
		quit(0)
	else:
		for h in _hatalar:
			print("[jenerator] HATA: %s" % h)
		quit(1)
	return true
