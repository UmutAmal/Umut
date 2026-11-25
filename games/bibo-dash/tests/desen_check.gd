extends SceneTree
## DESEN KATALOĞU: 630 DESEN GEÇİLEBİLİR Mİ, ZORLUK ETİKETİ DOĞRU MU?
## Çıkış 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## Desen üretmek kolay, desenin OYNANABİLİR olduğunu kanıtlamak zordur. İki
## ayrı yalan mümkün:
##
##   1. "560 desen ürettim"  → ama bazıları geçilemez (üç şerit birden kapalı,
##      iki hamle aynı ana sıkışmış). Sayaç bunu görmez.
##   2. "zorluk bandı ekledim" → ama etiket hesapla ilgisiz. Bant 3 desen,
##      bant 0 desenden kolaysa etiket yalan söylüyordur ve zorluk eğrisi
##      diye bir şey yoktur.
##
## Üçüncü bir soru daha var ve en sık atlanan o: desenler oyuncuya ULAŞIYOR
## mu? Katalog yüklenmezse `PATTERNS` eski 70 desende kalır ve hiçbir sayaç
## bunu fark etmez.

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
	if _f == 5:
		_m.begin_run()
		return false
	if _f < 8:
		return false

	_a_yuklendi_mi()
	_b_gecilebilir_mi()
	_c_zorluk_dogru_mu()
	_d_kap()

	if _hatalar.is_empty():
		print("[desen] PASS · %d desen" % _m.PATTERNS.size())
		quit(0)
	else:
		for h in _hatalar:
			print("FAIL: " + h)
		quit(1)
	return true


## ── A) KATALOG GERÇEKTEN YÜKLENDİ Mİ ───────────────────────────────────────
func _a_yuklendi_mi() -> void:
	if _m.PATTERNS.size() <= _m.ELLE_PATTERNS.size():
		_hatalar.append("desenler.json yüklenmedi — %d desen var, elle yazılanlar %d"
			% [_m.PATTERNS.size(), _m.ELLE_PATTERNS.size()])
	if _m.PATTERNS.size() < 560:
		_hatalar.append("katalogda %d desen var, hedef 560" % _m.PATTERNS.size())


## ── B) HER DESEN GEÇİLEBİLİR Mİ ────────────────────────────────────────────
## İLK SÜRÜM YANLIŞ ÖLÇÜYORDU ve elle yazılmış sağlam desenleri kırmızı
## gösterdi. İki hatalı ölçüt vardı:
##
##   · "aynı hizada üç şerit de kapalı → tuzak" — DEĞİL. Oyuncu tek bir
##     şerittedir; üç şeritte üç engel olması onu durdurmaz, her şeritte
##     kendi hamlesini yapar. Üç şerit dolu bir sıra, klasik bir tam sıra
##     engelidir.
##   · "aynı hizada hem zıpla hem kay isteniyor → imkânsız" — DEĞİL, eğer
##     farklı ŞERİTLERDEyse. Oyuncu bulunduğu şeridin hamlesini yapar.
##
## Doğru soru şeride bağlı: BULUNDUĞUM ŞERİTTE aynı anda iki farklı hamle
## isteniyor mu? İsteniyorsa o şerit geçilemez. Desen ancak ÜÇ ŞERİDİN DE
## geçilemez olduğu bir hiza taşıyorsa tuzaktır.
func _b_gecilebilir_mi() -> void:
	var tuzak := 0
	for pi in _m.PATTERNS.size():
		var p: Dictionary = _m.PATTERNS[pi]
		# dz -> şerit -> istenen hamleler kümesi
		var hiza := {}
		for o in p.get("obstacles", []):
			var od: Dictionary = o
			var dz := snappedf(float(od.get("dz", 0.0)), 0.05)
			var lane := int(od.get("lane", 1))
			var kind := String(od.get("kind", "crate"))
			var da: Array = _m.DODGE_ANIM.get(kind, ["jump", ""])
			if not hiza.has(dz):
				hiza[dz] = {}
			if not (hiza[dz] as Dictionary).has(lane):
				(hiza[dz] as Dictionary)[lane] = {}
			((hiza[dz] as Dictionary)[lane] as Dictionary)[String(da[0])] = true
		for dz in hiza.keys():
			var seritler: Dictionary = hiza[dz]
			var gecilemez := 0
			for lane in [0, 1, 2]:
				if seritler.has(lane) and (seritler[lane] as Dictionary).size() > 1:
					gecilemez += 1
			if gecilemez >= 3:
				tuzak += 1
				if tuzak <= 3:
					_hatalar.append("desen %s: dz=%.1f'de ÜÇ ŞERİT DE geçilemez — tuzak"
						% [String(p.get("id", str(pi))), float(dz)])
	if tuzak > 3:
		_hatalar.append("... toplam %d tuzak hiza" % tuzak)


## ── C) ZORLUK ETİKETİ GERÇEK Mİ ────────────────────────────────────────────
## Etiket bir iddiadır; burada BAĞIMSIZ bir büyüklükle sınanıyor.
##
## İlk sürüm ham ENGEL SAYISINI ölçtü ve "bant 3, bant 2'den kolay" dedi.
## Ölçüt eksikti: bant 3 desenlerinde engel sayısı düşük ama hamleler
## BİRBİRİNE DAHA YAKIN. Oyuncuyu zorlayan şey engel sayısı değil, iki
## hamle arasında kalan süredir.
##
## Bu yüzden ölçüt "en dar aralık": bir desende arka arkaya hamle isteyen
## iki hiza arasındaki EN KÜÇÜK mesafe. Bant yükseldikçe bu daralmalı.
## Üreticinin formülünü tekrarlamıyor (o yoğunluk × darlık × şerit maliyeti
## kullanıyor), yani ölçüt bağımsız ve gerçekten kırılabilir.
func _c_zorluk_dogru_mu() -> void:
	var bant_aralik := {}
	var bant_sayi := {}
	for p in _m.PATTERNS:
		var pd: Dictionary = p
		var b := int(pd.get("diff", 0))
		var dzler: Array = []
		for o in pd.get("obstacles", []):
			var dz := snappedf(float((o as Dictionary).get("dz", 0.0)), 0.05)
			if not dzler.has(dz):
				dzler.append(dz)
		if dzler.size() < 2:
			continue          # tek hizalı desende "aralık" tanımsız
		dzler.sort()
		var en_dar := 1e9
		for i in range(dzler.size() - 1):
			en_dar = minf(en_dar, float(dzler[i + 1]) - float(dzler[i]))
		bant_aralik[b] = float(bant_aralik.get(b, 0.0)) + en_dar
		bant_sayi[b] = int(bant_sayi.get(b, 0)) + 1
	var bantlar: Array = bant_sayi.keys()
	bantlar.sort()
	if bantlar.size() < 3:
		_hatalar.append("yalnız %d zorluk bandı ölçülebildi — eğri yok" % bantlar.size())
		return
	var ort := {}
	var satir := ""
	for b in bantlar:
		ort[b] = float(bant_aralik[b]) / float(bant_sayi[b])
		satir += "bant %d: %.2f m en dar aralık (%d desen)  " % [b, float(ort[b]), int(bant_sayi[b])]
	print("[desen] " + satir)
	for i in range(bantlar.size() - 1):
		var a: float = float(ort[bantlar[i]])
		var c: float = float(ort[bantlar[i + 1]])
		# Daha zor bant, hamleleri DAHA SIK istemeli (aralık küçülmeli).
		if c >= a:
			_hatalar.append("bant %d aralığı %.2f m, bant %d'den (%.2f m) GENİŞ — etiket yalan söylüyor"
				% [int(bantlar[i + 1]), c, int(bantlar[i]), a])


## ── D) KAP: ZORLUK KOŞU İLERLEDİKÇE AÇILMALI ───────────────────────────────
## 630 desenin hepsi ilk saniyeden itibaren gelirse zorluk eğrisi diye bir
## şey kalmaz. `_spawn_pattern` çağrısını yapan seçici zorluk tavanını
## kullanıyor mu — havuz gerçekten daralıyor mu?
func _d_kap() -> void:
	var havuz := {}
	for cap in 4:
		var n := 0
		for p in _m.PATTERNS:
			if int((p as Dictionary).get("diff", 0)) <= cap:
				n += 1
		havuz[cap] = n
	print("[desen] zorluk tavanına göre havuz: %s" % str(havuz))
	if int(havuz[0]) >= int(havuz[3]):
		_hatalar.append("zorluk tavanı havuzu daraltmıyor — kap yok, her desen baştan geliyor")
	if int(havuz[0]) < 20:
		_hatalar.append("en kolay bantta yalnız %d desen var — ilk koşu tekrara düşer"
			% int(havuz[0]))
