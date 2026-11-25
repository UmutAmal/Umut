extends SceneTree
## PROSEDÜREL VARYANT ÜRETECİ. Exit 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## Genişleme planı 30 ürünü 240'a çıkarıyor. Hepsine ayrı model bulmak mümkün
## değil; varyant üreteci bu açığı kapatacak. Ama bir varyant üreteci iki
## şekilde sessizce başarısız olur:
##
##   1. **Ayırt edilemez varyantlar üretir** — sekiz "farklı" ürün aslında
##      aynı görünür. İçerik sayacı 240 der, oyuncu 30 görür.
##   2. **Değer bandını bozar** — parlaklığı oynatırsa figür–zemin okunurluğu
##      çöker. Bu depoda ölçüldü: bandın dışına çıkmak dokuz eşyanın dokuzunu
##      da 3:1 eşiğinin altına düşürmüştü.
##
## Bu test ikisini de kilitler.

const V := preload("res://addons/umuty_engine/scripts/varyant.gd")

func _initialize() -> void:
	var hatalar: Array[String] = []

	# ── Sekiz varyant üret ──────────────────────────────────────────────────
	var tonlar: Array[float] = []
	var degerler: Array[float] = []
	var kokler: Array[Node3D] = []
	for i in 8:
		var kok := Node3D.new()
		var mi := MeshInstance3D.new()
		mi.mesh = BoxMesh.new()
		var mat := StandardMaterial3D.new()
		# KAHRAMAN bandının ortası: v sabit tutulacak, ton kayacak.
		mat.albedo_color = Color.from_hsv(0.08, 0.62, 0.70)
		mi.set_surface_override_material(0, mat)
		kok.add_child(mi)
		root.add_child(kok)
		# EŞİT DAĞITIM: indeks/toplam verilince ton çembere garantili aralıklarla
		# yerleşir. Bu test ilk sürümde rastgele dağıtımı REDDETTİ.
		V.uygula(kok, 1000 + i * 37, {"olcek": 0.08, "indeks": i, "toplam": 8})
		kokler.append(kok)
		tonlar.append(V.ton_kimligi(kok))
		var m2 := (mi.get_active_material(0) as StandardMaterial3D)
		degerler.append(m2.albedo_color.v)

	# ── 1) DEĞER KORUNDU MU — bandın garantisi ─────────────────────────────
	for i in degerler.size():
		if absf(degerler[i] - 0.70) > 0.001:
			hatalar.append("varyant %d parlaklığı değişti: %.3f (0.700 olmalıydı)"
				% [i, degerler[i]])

	# ── 2) DETERMİNİZM — aynı tohum aynı sonuç ─────────────────────────────
	var a := Node3D.new()
	var ma := MeshInstance3D.new()
	ma.mesh = BoxMesh.new()
	var mata := StandardMaterial3D.new()
	mata.albedo_color = Color.from_hsv(0.08, 0.62, 0.70)
	ma.set_surface_override_material(0, mata)
	a.add_child(ma)
	root.add_child(a)
	V.uygula(a, 1000, {"olcek": 0.08, "indeks": 0, "toplam": 8})
	if absf(V.ton_kimligi(a) - tonlar[0]) > 0.0001:
		hatalar.append("aynı tohum farklı sonuç verdi — üreteç deterministik değil")

	# ── 3) AYIRT EDİLEBİLİRLİK ─────────────────────────────────────────────
	# Sekiz varyantın tonları birbirinden yeterince uzak olmalı. Eşik 0.04
	# (~14°): altında insan gözü ikisini "aynı renk" görür.
	var en_yakin := 1.0
	var cift := ""
	for i in tonlar.size():
		for j in range(i + 1, tonlar.size()):
			var d: float = V.ton_mesafesi(tonlar[i], tonlar[j])
			if d < en_yakin:
				en_yakin = d
				cift = "%d-%d" % [i, j]
	if en_yakin < 0.04:
		hatalar.append("en yakın iki varyant (%s) yalnız %.3f ton uzakta — ayırt edilemez"
			% [cift, en_yakin])

	# ── 4) DAİRESEL MESAFE DOĞRU MU ────────────────────────────────────────
	# 0.98 ile 0.02 arası 0.04 olmalı, 0.96 değil. Ton bir ÇEMBERDİR.
	if absf(V.ton_mesafesi(0.98, 0.02) - 0.04) > 0.0001:
		hatalar.append("dairesel ton mesafesi yanlış: %.3f (0.040 olmalıydı)"
			% V.ton_mesafesi(0.98, 0.02))

	# ── 5) GEOMETRİ OYNADI MI ──────────────────────────────────────────────
	var ayni := true
	for k in kokler:
		if absf(k.scale.x - k.scale.y) > 0.0001:
			ayni = false
			break
	if ayni:
		hatalar.append("hiçbir varyantta oran oynamamış — hepsi tekdüze ölçekli")

	# ── 6) DOYGUNLUK KÖRLÜĞÜ — ÖLÇÜMÜN YALAN SÖYLEDİĞİ YER ─────────────────
	#
	# İndirilen dokulu modellerde `albedo_color` beyaza yakın bir ÇARPANDIR
	# (doygunluk ≈ 0). `from_hsv(h, 0, v)` h ne olursa olsun aynı griyi verir:
	# ton kayar, ekranda hiçbir şey değişmez. Ama `ton_kimligi()` h okuduğu
	# için test **tam ayrım raporlar** — araç "sekiz varyant uzak" der,
	# oyuncu sekiz özdeş gri görür.
	#
	# Bu ölçüt gri bir modelle çalışır ve GÖRÜNÜR farkı ölçer.
	var gri_kokler: Array[Node3D] = []
	for i2 in 8:
		var k2 := Node3D.new()
		var m2 := MeshInstance3D.new()
		m2.mesh = BoxMesh.new()
		var mat2 := StandardMaterial3D.new()
		mat2.albedo_color = Color(0.82, 0.82, 0.82)   # dokulu modelin tipik çarpanı
		m2.set_surface_override_material(0, mat2)
		k2.add_child(m2)
		root.add_child(k2)
		V.uygula(k2, 500 + i2 * 13, {"olcek": 0.0, "indeks": i2, "toplam": 8})
		gri_kokler.append(k2)

	var en_yakin_gorunur := 1.0
	for i3 in gri_kokler.size():
		for j3 in range(i3 + 1, gri_kokler.size()):
			var d3: float = V.gorunur_mesafe(
				V.renk_kimligi(gri_kokler[i3]), V.renk_kimligi(gri_kokler[j3]))
			en_yakin_gorunur = minf(en_yakin_gorunur, d3)
	if en_yakin_gorunur < 0.03:
		hatalar.append("gri modelde görünür ayrım %.3f — ton kayıyor ama EKRANDA fark yok (doygunluk tabanı çalışmıyor)"
			% en_yakin_gorunur)

	# ── 7) KÖK ÖLÇEĞİ EZİLMİYOR ────────────────────────────────────────────
	# İndirilen GLB'ler `kok.scale` ile oyun ölçeğine getiriliyor. Varyant
	# üzerine yazarsa o normalizasyon sıfırlanır ve nesne yanlış boyda kalır.
	var olcekli := Node3D.new()
	var mo := MeshInstance3D.new()
	mo.mesh = BoxMesh.new()
	mo.set_surface_override_material(0, StandardMaterial3D.new())
	olcekli.add_child(mo)
	root.add_child(olcekli)
	olcekli.scale = Vector3(0.25, 0.25, 0.25)     # model normalizasyonu
	V.uygula(olcekli, 77, {"olcek": 0.08, "indeks": 0, "toplam": 8})
	if olcekli.scale.x > 0.35 or olcekli.scale.x < 0.15:
		hatalar.append("kök ölçeği ezildi: 0.25 iken %.3f oldu — model normalizasyonu sıfırlanıyor"
			% olcekli.scale.x)

	if hatalar.is_empty():
		print("[varyant] PASS — 8 varyant · değer korundu · deterministik · en yakın ton %.3f · gri modelde görünür ayrım %.3f · kök ölçeği korundu"
			% [en_yakin, en_yakin_gorunur])
		quit(0)
	else:
		for h in hatalar:
			print("[varyant] HATA: %s" % h)
		quit(1)
