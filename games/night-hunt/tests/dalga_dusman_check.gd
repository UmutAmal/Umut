extends SceneTree
## DÜŞMAN VE DALGA TİPİ SİSTEMİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## İki sistem de HİÇ YOKTU: `_spawn_wave()` her şeyi elle kodluyordu ve tek
## ayrım `kurt: bool` idi — iki tür. Sistem eklenirken üç sessiz hata mümkün:
##
## **1. GECE EKSENİ TÜKENİYORDU.** `(wave-1)/9` TEK YÖNLÜYDÜ: 10. dalgadan
## sonra gece 1,0'da sabitleniyor ve gündüz bir daha ASLA gelmiyordu. Vampir
## ailesi 10. dalgadan sonra hiç görünmüyordu — **24 düşmanın yarısı ölü
## içerik**. Sayaç "24 düşman" der, oyuncu 12 görür.
##
## **2. RASTGELE TON KÜMELENMESİ.** `jit = randf_range(-0.09, 0.09)` tam olarak
## `varyant.gd`'nin reddettiği doğum günü paradoksudur: rastgele N nokta bir
## çembere eşit dağılmaz.
##
## **3. ULAŞILAMAZ DALGA TİPİ.** Gece bandı kapsanmayan bir tip hiç seçilmez.

func _initialize() -> void:
	var hatalar: Array[String] = []

	var dus: Array = _json("res://data/content/dusmanlar.json").get("dusmanlar", [])
	var dal: Array = _json("res://data/content/dalga_tipleri.json").get("dalgalar", [])
	if dus.size() != 24:
		hatalar.append("%d düşman — 24 olmalı" % dus.size())
	if dal.size() != 24:
		hatalar.append("%d dalga tipi — 24 olmalı" % dal.size())

	# ── 1) GECE DÖNGÜ MÜ — her aile düzenli dönüyor mu ─────────────────────
	var m := load("res://scenes/Main.tscn")
	var sahne: Node = m.instantiate()
	root.add_child(sahne)
	var gunduz_gorulen := false
	var gece_gorulen := false
	for w in range(1, 40):
		sahne.wave = w
		var g: float = float(sahne._night_factor())
		if g < 0.25:
			gunduz_gorulen = true
		if g > 0.75:
			gece_gorulen = true
	if not gunduz_gorulen:
		hatalar.append("40 dalgada hiç gündüz olmadı — gündüz aileleri ölü içerik")
	if not gece_gorulen:
		hatalar.append("40 dalgada hiç gece olmadı")
	# Gece 10. dalgadan SONRA da dönmeli — eski kusurun tam noktası.
	var sonra_gunduz := false
	for w2 in range(11, 40):
		sahne.wave = w2
		if float(sahne._night_factor()) < 0.25:
			sonra_gunduz = true
			break
	if not sonra_gunduz:
		hatalar.append("10. dalgadan sonra gündüz hiç gelmiyor — gece ekseni tek yönlü")

	# ── 2) HER DALGA TİPİ ULAŞILABİLİR Mİ — çekirdek ───────────────────────
	sahne._nh_icerik_yukle()
	var secilen: Dictionary = {}
	for w3 in range(1, 400):
		sahne.wave = w3
		var g3: float = float(sahne._night_factor())
		var t: Dictionary = sahne.dalga_tipi_sec(w3, g3)
		if not t.is_empty():
			secilen[String(t.get("id", ""))] = true
	if secilen.size() < dal.size():
		hatalar.append("400 dalgada %d/%d dalga tipi seçildi — %d tanesi ULAŞILAMAZ"
			% [secilen.size(), dal.size(), dal.size() - secilen.size()])

	# ── 3) TON AYRIMI — rastgele kümelenme yok ─────────────────────────────
	var tonlar: Array = []
	for d in dus:
		tonlar.append(Color(String((d as Dictionary).get("ton_hex", "#FFFFFF"))).h)
	var en_yakin := 1.0
	for i in tonlar.size():
		for j in range(i + 1, tonlar.size()):
			var dd: float = absf(float(tonlar[i]) - float(tonlar[j]))
			dd = minf(dd, 1.0 - dd)
			en_yakin = minf(en_yakin, dd)
	if en_yakin < 0.035:
		hatalar.append("en yakın iki düşman tonu %.3f (%.1f°) — ayırt edilemezler"
			% [en_yakin, en_yakin * 360.0])

	# ── 4) HER SİLAH EKSENİNİN KARŞILIĞI VAR MI ────────────────────────────
	# Bir eksende hiç düşman yoksa o silah HİÇ doğru seçim olmaz.
	var eks: Dictionary = {}
	for d2 in dus:
		eks[String((d2 as Dictionary).get("zayif_eksen", ""))] = true
	for e in ["isabet", "menzil", "atis_hizi"]:
		if not eks.has(e):
			hatalar.append("'%s' ekseninde hiç düşman yok — o silah hiç doğru olmaz" % e)

	# ── 5) KARIŞIMLAR GEÇERLİ Mİ ───────────────────────────────────────────
	var did: Dictionary = {}
	for d3 in dus:
		did[String((d3 as Dictionary).get("id", ""))] = true
	for t2 in dal:
		var k: Array = (t2 as Dictionary).get("karisim", [])
		if k.is_empty():
			hatalar.append("'%s' karışımı boş — dalga boş doğar"
				% String((t2 as Dictionary).get("id", "")))
		for x in k:
			if not did.has(String(x)):
				hatalar.append("'%s' var olmayan düşmana işaret ediyor: %s"
					% [String((t2 as Dictionary).get("id", "")), String(x)])

	# ── 6) SEÇİM DETERMİNİSTİK Mİ ──────────────────────────────────────────
	# Görsel regresyon temelleri `NH_SEED` altında kararlı olmalı.
	sahne.wave = 7
	var a := String(sahne.dalga_tipi_sec(7, 0.5).get("id", ""))
	for _r in 20:
		if String(sahne.dalga_tipi_sec(7, 0.5).get("id", "")) != a:
			hatalar.append("dalga tipi seçimi deterministik değil — görsel regresyon bozulur")
			break

	if hatalar.is_empty():
		print("[dalga_dusman] PASS — %d düşman · %d dalga tipi · hepsi ulaşılabilir · en yakın ton %.1f° · gece döngü"
			% [dus.size(), dal.size(), en_yakin * 360.0])
		quit(0)
	else:
		for h in hatalar:
			print("[dalga_dusman] HATA: %s" % h)
		quit(1)


func _json(yol: String) -> Dictionary:
	var f := FileAccess.open(yol, FileAccess.READ)
	if f == null:
		return {}
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	return v if v is Dictionary else {}
