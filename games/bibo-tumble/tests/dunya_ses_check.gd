extends SceneTree
## DÜNYA SESİ — OTUZ İKİ DÜNYA DÖRDE SIKIŞMASIN.
##
## NEDEN VAR — ÜRETİLMİŞ KUSUR (2026-11-22)
## ═══════════════════════════════════════════════════════════════════════
## `apply_world()` müziği şöyle seçiyordu:
##
##     ["tumble_theme", "tumble_site", "tumble_sky", "tumble_night"][clampi(w, 0, 3)]
##
## Oyun 4 dünyayken doğruydu. 32 dünyaya çıkınca `clampi` 3'ten büyük her
## indisi 3'e çekti ve **28 dünya (%87,5) gece müziği + cırcır böceği**
## ile çalmaya başladı — "ÇÖL — GÜNDÜZ" parkurunda bile.
##
## Hiçbir kapı göremezdi: seçim çalışıyor, dosya var, hata yok. Yanlış
## dosya çalıyor. Ses testleri dosyaların VARLIĞINI ölçüyordu, DAĞILIMINI
## değil.
##
## BU TEST DAĞILIMI ÖLÇER
## ══════════════════════
## 1. Her dünyanın müziği ve ambiyansı GERÇEKTEN var olan bir dosya mı.
## 2. Hiçbir parça dünyaların yarısından fazlasını kaplamıyor mu.
##    (Eski kod %87,5 ile bu eşiği ikiye katlıyordu.)
## 3. Gece dünyaları gece müziği, gece OLMAYANLAR almıyor mu.
## 4. Dört parçanın DÖRDÜ de kullanılıyor mu — kullanılmayan parça,
##    yapılmış ama oyuncuya ulaşmayan içeriktir
##    (`umuty-uretilen-ama-ulasilmayan-icerik`).
const EN_COK_PAY := 0.50

var _hata: Array[String] = []


func _initialize() -> void:
	var sahne := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	var m: Node = (load(sahne) as PackedScene).instantiate()
	root.add_child(m)
	await process_frame
	await process_frame

	var dunyalar: Array = m.get("WORLDS")
	if dunyalar == null or dunyalar.is_empty():
		_hata.append("WORLDS boş — veri yüklenmemiş, YARGI VERİLEMEZ")
		_bitir()
		return

	var muzik_sayac: Dictionary = {}
	var amb_sayac: Dictionary = {}
	for w in dunyalar.size():
		var mus := String(m.call("dunya_muzigi", w))
		var amb := String(m.call("dunya_ambiyansi", w))
		var vakit := String((dunyalar[w] as Dictionary).get("vakit", ""))
		var ad := String((dunyalar[w] as Dictionary).get("name", "d%d" % w))

		var myol := "res://assets/audio/music/%s.ogg" % mus
		if not ResourceLoader.exists(myol):
			_hata.append("%s: müzik dosyası YOK — %s" % [ad, myol])
		var ayol := "res://assets/audio/proc/%s.ogg" % amb
		if not ResourceLoader.exists(ayol):
			_hata.append("%s: ambiyans dosyası YOK — %s" % [ad, ayol])

		# (3) Gece ↔ gece müziği, iki yönlü.
		if vakit == "gece" and mus != "tumble_night":
			_hata.append("%s: GECE ama müzik '%s'" % [ad, mus])
		if vakit != "gece" and mus == "tumble_night":
			_hata.append("%s: vakit '%s' ama GECE müziği çalıyor" % [ad, vakit])

		muzik_sayac[mus] = int(muzik_sayac.get(mus, 0)) + 1
		amb_sayac[amb] = int(amb_sayac.get(amb, 0)) + 1

	# (2) Tek parça çoğunluğu kaplamasın.
	for k in muzik_sayac:
		var pay := float(muzik_sayac[k]) / float(dunyalar.size())
		if pay > EN_COK_PAY:
			_hata.append("müzik '%s' dünyaların %%%d'ini kaplıyor (en çok %%%d)"
					% [k, int(pay * 100.0), int(EN_COK_PAY * 100.0)])
	for k in amb_sayac:
		var pay2 := float(amb_sayac[k]) / float(dunyalar.size())
		if pay2 > EN_COK_PAY:
			_hata.append("ambiyans '%s' dünyaların %%%d'ini kaplıyor" % [k, int(pay2 * 100.0)])

	# (4) Dört parçanın dördü de kullanılsın.
	for gerekli in ["tumble_theme", "tumble_site", "tumble_sky", "tumble_night"]:
		if not muzik_sayac.has(gerekli):
			_hata.append("'%s' HİÇBİR dünyada çalmıyor — ulaşılmayan içerik" % gerekli)

	print("[dunya_ses] %d dünya · müzik dağılımı %s" % [dunyalar.size(), muzik_sayac])
	print("[dunya_ses] ambiyans dağılımı %s" % [amb_sayac])
	_bitir()


func _bitir() -> void:
	for h in _hata:
		print("  ✗ " + h)
	if _hata.is_empty():
		print("[dunya_ses] -> GEÇTİ")
		quit(0)
	else:
		print("[dunya_ses] başarısız: %d bulgu" % _hata.size())
		quit(1)
