extends SceneTree
## SKİN ERİŞİLEBİLİRLİK TESTİ — her taş skininde DÖRT rengin de gövde üstünde
## okunur olması gerekir. "Güzel ama okunmayan" skin oyuncuya taşını yanlış okutur.

func _initialize() -> void:
	var fail := 0
	var checked := 0
	print("%-10s %-9s %s" % ["skin", "renk", "kontrast"])
	for s in OkeySkins.TILES:
		for i in (s["colors"] as Array).size():
			var col: String = s["colors"][i]
			var r: float = OkeySkins.contrast(col, String(s["body"]))
			checked += 1
			var ok := r >= 3.0
			if not ok:
				fail += 1
				print("  ✗ %-10s %-9s %.2f:1 (gerek 3.0)" % [s["ad"], OkeyTile.COLOR_NAMES[i], r])
	# masa skinleri: vurgu rengi çuhanın üstünde okunmalı
	for t in OkeySkins.TABLES:
		var r2: float = OkeySkins.contrast(String(t["accent"]), String(t["felt"]))
		checked += 1
		if r2 < 3.0:
			fail += 1
			print("  ✗ masa %-14s vurgu/çuha %.2f:1" % [t["ad"], r2])
	# ── EKSİK OLAN ÜÇ DENETİM ──────────────────────────────────────────────
	# Yukarıdaki iki döngü taşı KENDİ gövdesine, masayı KENDİ çuhasına karşı
	# ölçüyordu. Oysa oyuncu taşı masanın üstünde görüyor ve renkleri
	# BİRBİRİNDEN ayırmak zorunda. Üç boşluk vardı:

	# 1) TAŞ MASANIN ÜSTÜNDE DURUYOR MU — 8 takım × 24 masa = 192 kombinasyon.
	#    Gövde çuhaya karışırsa taşın kendisi görünmez; renkler ne kadar
	#    okunur olursa olsun oyuncu taşı bulamaz.
	var en_dusuk := 99.0
	var en_dusuk_ad := ""
	for s2 in OkeySkins.TILES:
		for t2 in OkeySkins.TABLES:
			# GÖVDE DEĞİL KENARLIK ölçülüyor. Taşın gövdesi çuhaya
			# karışabilir — kimlik gereği koyu bir takım koyu bir masada
			# doğal olarak yakın tondadır. Ayırt edilmesi gereken şey
			# taşın SINIRI ve onu çift tonlu kenarlık taşıyor.
			var r3: float = OkeySkins.rim_contrast(s2, String(t2["felt"]))
			checked += 1
			if r3 < en_dusuk:
				en_dusuk = r3
				en_dusuk_ad = "%s / %s" % [s2["ad"], t2["ad"]]
			# Gövde-çuha eşiği taş-içi eşikten düşük: burada okunacak bir
			# metin yok, yalnız NESNE SINIRI ayırt edilecek. 1.6:1 sınır
			# değeri elle bakılarak doğrulandı — altında taş çuhaya gömülüyor.
			if r3 < 1.6:
				fail += 1
				print("  ✗ taş/masa %-24s kenarlık/çuha %.2f:1 (gerek 1.6)"
					% ["%s / %s" % [s2["ad"], t2["ad"]], r3])
	print("  en zayıf taş/masa çifti: %s (%.2f:1)" % [en_dusuk_ad, en_dusuk])

	# 2) DÖRT RENK BİRBİRİNDEN AYRILIYOR MU — okeyde asıl iş bu.
	#    Hepsi gövdeye karşı okunur olup birbirine benzeyebilir; o zaman
	#    oyuncu rakamı görür ama rengi karıştırır ve yanlış per kurar.
	for s3 in OkeySkins.TILES:
		var cols: Array = s3["colors"]
		for i in cols.size():
			for j in range(i + 1, cols.size()):
				# ÖLÇÜT WCAG DEĞİL. WCAG kontrastı "zemin üstünde okunur mu"
				# sorusunu cevaplar; buradaki soru "bu iki rengi birbirinden
				# ayırabiliyor muyum". Mavi ile kırmızı aynı parlaklıkta
				# olabilir ve yine de ayrılır. İlk sürüm bu ikisini
				# karıştırdı ve sağlam takımları kırmızı gösterdi.
				checked += 1
				if not OkeySkins.ayrilir_mi(String(cols[i]), String(cols[j])):
					fail += 1
					print("  ✗ %-12s %s ↔ %s ayrılmıyor (ton %.3f · parlaklık %.2f:1)"
						% [s3["ad"], OkeyTile.COLOR_NAMES[i],
						   OkeyTile.COLOR_NAMES[j],
						   OkeySkins.ton_mesafesi(String(cols[i]), String(cols[j])),
						   OkeySkins.contrast(String(cols[i]), String(cols[j]))])

	# 3) AYRIM YALNIZ RENGE YASLANMAMALI. Renk körü oyuncu için renk bir
	#    eksen değildir. En az bir takım rakam biçimini de değiştirmeli
	#    (`rakam` alanı) — yoksa erişilebilirlik iddiası ölçülemez.
	var bicimli := 0
	for s4 in OkeySkins.TILES:
		if String((s4 as Dictionary).get("rakam", "")) != "":
			bicimli += 1
	if bicimli == 0:
		fail += 1
		print("  ✗ hiçbir takım rakam biçimini değiştirmiyor — ayrım tamamen renge yaslı")
	else:
		print("  ✓ %d takım rakam biçimiyle ikinci eksen taşıyor" % bicimli)

	print("\n[okey/skin] %d denetim · %d sorunlu" % [checked, fail])
	print("  masa skini: %d · taş skini: %d" % [OkeySkins.TABLES.size(), OkeySkins.TILES.size()])
	quit(1 if fail > 0 else 0)
