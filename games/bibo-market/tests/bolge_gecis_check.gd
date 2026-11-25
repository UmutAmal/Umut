extends SceneTree
## BÖLGE GEÇİŞİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — BÖLGE MİMARİSİNİN TEK GERÇEK TEHLİKESİ
## ═══════════════════════════════════════════════════════════════════════════
##
## Katalog 24 zincire çıktı ama tahtada bölge başına 3 zincir çalışıyor
## (bkz. `aktif_sinir_check.gd`: 24 zincir aynı tahtada %67 kilit).
##
## Bu çözümün kendi tuzağı var ve SESSİZDİR:
##
##   Bölge değişince yeni zincirler doğmaya başlar. Tahtada duran ESKİ
##   bölgenin eşyaları kalırsa bir daha ASLA eşini bulamaz — eşleri artık
##   doğmuyor. O hücreler ölü ağırlığa döner, tahta yavaşça kilitlenir ve
##   oyuncu sebebini göremez. Kilit anında değil, GÜNLER SONRA gelir.
##
## Kodda süpürme var. Bu test süpürmenin gerçekten çalıştığını kanıtlar.

var _f := 0
var _m: Node
var _asama := 0
var _hatalar: Array[String] = []
var _sonuc := {}

func _initialize() -> void:
	# SaveBus bir autoload; SceneTree betiğinde doğrudan adla erişilemez.
	# Kaydı diskten silmek hem daha basit hem de gerçek ilk açılışı taklit eder.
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

	if _asama == 0:
		_asama = 1

		# ── 1) AÇILIŞ BÖLGESİ ───────────────────────────────────────────────
		if int(_m.bolge) != 0:
			_hatalar.append("1. günde bölge %d — 0 olmalıydı" % int(_m.bolge))
		# Bant GDD §4c'den: altı tahtayı sıkıştırır (3 zincirde sabırlı
		# oyuncu turların %38'inde tavanda), üstü eşleşmeyi çökertir.
		# `aktif_sinir_check` aynı bandı veri tarafında denetler.
		if (_m._aktif as Array).size() < 4 or (_m._aktif as Array).size() > 5:
			_hatalar.append("aktif zincir sayısı %d — 4-5 arası olmalı"
				% (_m._aktif as Array).size())

		# ── 2) DOĞAN ZİNCİR HEP AKTİF Mİ ────────────────────────────────────
		# `_aktif_zincir()` tek giriş noktası. 500 çekilişte bir kez bile
		# bölge dışına çıkarsa tahtaya yabancı eşya düşüyor demektir.
		for _i in 500:
			var z: int = int(_m._aktif_zincir())
			if not (_m._aktif as Array).has(z):
				_hatalar.append("_aktif_zincir() bölge dışı zincir verdi: %d" % z)
				break

		# ── 3) BÖLGE HİKÂYEYİ GEÇMEZ, AMA HİKÂYEYLE BİRLİKTE İLERLER ────────
		#
		# Bölge açılışı iki kapıya bağlı: gün takvimi VE okunan bölüm.
		# Küçük olan kazanır. Sebebi ölçülmüştü: eski hızlı takvimle
		# (43 günde 8 bölge) oyuncu yazılmış 160 bölümün ancak ~45'ini
		# görüyordu; kalan 115 bölüm oyunda VAR ama oyuncuya ULAŞMIYORDU.
		#
		# Bu bölüm iki şeyi birden kanıtlar: (a) bölge hikâyeyi geçemez,
		# (b) hikâye ilerleyince sekiz bölgenin hepsine ulaşılır.
		var sb := root.get_node("/root/SaveBus")
		var onceki := -1
		var okunan_bolge_asildi := false
		for g in range(1, 200):
			_m.day = g
			# Günde bir bölüm okunuyor.
			sb.set_value("hikaye_ilerleme", mini(g, (_m.STORY as Array).size()))
			var b: int = int(_m._gunun_bolgesi())
			if b < onceki:
				_hatalar.append("gün %d'de bölge GERİ gitti (%d → %d)" % [g, onceki, b])
				break
			if b > int(_m._hikayenin_bolgesi()):
				okunan_bolge_asildi = true
			onceki = b
		if okunan_bolge_asildi:
			_hatalar.append("bölge hikâyeyi geçti — aradaki bölümler atlanır")
		if onceki < 7:
			_hatalar.append("200 gün ve tüm bölümler okunduğu hâlde son bölgeye ulaşılmadı: %d" % onceki)
		sb.set_value("hikaye_ilerleme", 0)

		# ── 4) ASIL SINAV — SÜPÜRME ─────────────────────────────────────────
		# Tahtayı KASITLI olarak 0. bölgenin zincirleriyle doldur, sonra
		# 1. bölgeye geç. Süpürme çalışmazsa bu eşyalar ölü ağırlık kalır.
		_m.day = 1
		_m.bolge = 0
		_m._bolge_uygula()
		var eski: Array = (_m._aktif as Array).duplicate()
		for i in _m.grid.size():
			if _m.grid[i] != null and not (_m.grid[i] as Dictionary).has("gen"):
				(_m.grid[i]["node"] as Node).queue_free()
				_m.grid[i] = null
		var kondu := 0
		for i2 in _m.grid.size():
			if _m.grid[i2] == null and kondu < 10:
				_m.spawn_at(i2, kondu % 3, int(eski[kondu % eski.size()]))
				kondu += 1
		_sonuc["kondu"] = kondu
		_sonuc["coin_once"] = int(_m.total_coins)
		return false

	if _asama == 1:
		_asama = 2
		# Geçişi yap.
		var kazanc: int = int(_m._bolge_gecis(1))
		_sonuc["kazanc"] = kazanc

		# 4a) Yeni bölgenin zincirleri eskisiyle aynı olmamalı.
		if int(_m.bolge) != 1:
			_hatalar.append("geçiş sonrası bölge %d — 1 olmalıydı" % int(_m.bolge))

		# 4b) TAHTADA YABANCI ZİNCİR KALMAMALI — testin çekirdeği.
		var kalan := 0
		for i in _m.grid.size():
			if _m.grid[i] == null or (_m.grid[i] as Dictionary).has("gen"):
				continue
			if not (_m._aktif as Array).has(int(_m.grid[i]["chain"])):
				kalan += 1
		if kalan > 0:
			_hatalar.append("geçişten sonra %d yabancı eşya tahtada kaldı — bunlar bir daha birleşemez (kalıcı kilit)" % kalan)

		# 4c) Süpürme oyuncuya KAZANÇ olarak dönmeli, sessiz kayıp değil.
		if int(_sonuc.get("kondu", 0)) > 0 and kazanc <= 0:
			_hatalar.append("%d eşya süpürüldü ama coin verilmedi — oyuncu sessiz kayıp yaşar"
				% int(_sonuc["kondu"]))
		if int(_m.total_coins) != int(_sonuc.get("coin_once", 0)) + kazanc:
			_hatalar.append("coin toplamı tutmadı")
		return false

	# ── 5) GEÇİŞ SONRASI TAHTA OYNANABİLİR Mİ ──────────────────────────────
	# Süpürme tahtayı boşaltır; oyun yeni eşya doğurabilmeli.
	var dogdu := 0
	for _i3 in 6:
		if _m.spawn_new():
			dogdu += 1
	if dogdu == 0:
		_hatalar.append("geçişten sonra hiç eşya doğmadı — tahta ölü")
	for i4 in _m.grid.size():
		if _m.grid[i4] == null or (_m.grid[i4] as Dictionary).has("gen"):
			continue
		if not (_m._aktif as Array).has(int(_m.grid[i4]["chain"])):
			_hatalar.append("geçiş sonrası doğan eşya bölge dışı: zincir %d"
				% int(_m.grid[i4]["chain"]))
			break

	if _hatalar.is_empty():
		print("[bolge_gecis] PASS — %d eşya süpürüldü · +%d coin · yabancı kalmadı · %d yeni doğdu"
			% [int(_sonuc.get("kondu", 0)), int(_sonuc.get("kazanc", 0)), dogdu])
		quit(0)
	else:
		for h in _hatalar:
			print("[bolge_gecis] HATA: %s" % h)
		quit(1)
	return true
