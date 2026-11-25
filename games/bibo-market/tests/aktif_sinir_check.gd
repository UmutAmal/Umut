extends SceneTree
## AKTİF ZİNCİR SINIRI. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — BİR PLANI REDDETTİREN ÖLÇÜMÜN KALICI HÂLİ
## ═══════════════════════════════════════════════════════════════════════════
##
## Genişleme planının ilk sürümü "bibo-market 3 zincir → 24 zincir" diyordu ve
## sahibi "anlamsız yönde genişleme" diye reddetti. Ölçüm haklı olduğunu
## gösterdi: 24 zinciri AYNI TAHTAYA koymak tahtayı kalıcı olarak kilitliyor.
##
## Sebep aritmetik. Birleşme için iki eşyanın aynı (zincir, kademe) kutusunda
## olması gerekir. Zincir sayısı arttıkça kutu sayısı artar, eşya sayısı
## sabit kalır — eşleşme olasılığı çöker. Bu, oynanışın kendisini bozar.
##
## Çözüm: 24 zincir **katalogda** durur, tahtada bölgenin birkaç tanesi
## çalışır. Travel Town "82 jeneratör var, 5'i aktif" der; bizdeki karşılığı
## budur.
##
## Bu test o güvenceyi kalıcı kılar. Biri ileride bölge yapısını atlayıp
## katalogdaki 24 zinciri doğrudan tahtaya bağlarsa test düşer.
##
## ── SINIR 4 → 5, YENİ ÖLÇÜMLE (2026-09-28) ────────────────────────────────
## Üstteki ölçüm 22 hücrede yapılmıştı. Tahta 7×7'ye (44 kullanılır hücre) ve
## arz zamanlı yenilemeye geçince `tools/qa/denge.py` taraması tersini gösterdi:
## 3 aktif zincirde SABIRLI oyuncu turların %38'inde tahtayı tavanda tutuyor.
## Karşı sınama sebebi verdi — "önce en yüksek kademeyi birleştir" oynayan
## 3 zincirde sıkışıyor (%38,1), tabandan oynayan sıkışmıyor (%3,4): tasarım
## tek bir oyun tarzını zorunlu kılıyordu. 5 aktif zincirde iki tarz da
## güvenli (%1,1 / %0,0). Tahta büyütmek çözmüyor — 100 hücrede bile %22,4.
## Yani ALT sınır da vardır: az zincir de en az çok zincir kadar bozar.
##
## Beşinci ve dördüncü zincir KOMŞU BÖLGEDEN DEVRALINIR (`devralinan`), yeni
## içerik uydurulmaz: ayırt edilebilir çizilemeyen zincir içerik değildir.
## Yan faydası, bölge geçişinin kesme yerine geçiş olması.

const HUCRE := 44        # 7×7 tahta eksi 5 jeneratör hücresi
const AKTIF_TAVAN := 5   # bir bölgede aynı anda en çok bu kadar zincir
const AKTIF_TABAN := 4   # ve en az bu kadar (sıkışma alt sınırı)
const DENEME := 20000
const KADEME := 10

func _initialize() -> void:
	var hatalar: Array[String] = []

	# ── 1) BÖLGE YAPISI — aktif sınır veride mi ────────────────────────────
	var f := FileAccess.open("res://data/content/bolgeler.json", FileAccess.READ)
	if f == null:
		hatalar.append("bolgeler.json yok — aktif sınırı taşıyacak yapı eksik")
	else:
		var b = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(b) != TYPE_ARRAY or (b as Array).is_empty():
			hatalar.append("bolgeler.json boş ya da dizi değil")
		else:
			var gorulen: Dictionary = {}
			for bol in b:
				var zl: Array = (bol as Dictionary).get("zincirler", [])
				# ASIL ŞART: bant. Üstü eşleşmeyi çökertir, altı tahtayı sıkıştırır.
				if zl.size() > AKTIF_TAVAN:
					hatalar.append("bölge '%s' %d zincir taşıyor — en çok %d"
						% [String(bol.get("id", "?")), zl.size(), AKTIF_TAVAN])
				if zl.size() < AKTIF_TABAN:
					hatalar.append("bölge '%s' %d zincir — en az %d olmalı"
						% [String(bol.get("id", "?")), zl.size(), AKTIF_TABAN])
				# Bir zincirin tek bir SAHİBİ olmalı. Komşunun devraldığı
				# zincir sahiplik saymaz ama KEYFİ de olamaz: `devralinan`
				# alanında yazılı olmalı, yoksa "hangi bölge neyi besliyor"
				# sorusunun cevabı koda gömülü tahmine döner.
				# JSON sayıları float gelir; Array.has() int/float karışımında
				# eşleşmez. Karşılaştırmadan önce ikisi de int'e çevrilir.
				var zint: Array[int] = []
				for z in zl:
					zint.append(int(z))
				var dint: Array[int] = []
				for d in (bol as Dictionary).get("devralinan", []):
					dint.append(int(d))
				for d in dint:
					if not zint.has(d):
						hatalar.append("bölge '%s' devraldığı %d zinciri aktif listesinde taşımıyor"
							% [String(bol.get("id", "?")), d])
				for z in zint:
					if dint.has(z):
						continue          # devralınan: sahiplik iddiası yok
					if gorulen.has(z):
						hatalar.append("zincir %d iki bölgenin de SAHİBİ: '%s' ve '%s'"
							% [z, String(gorulen[z]), String(bol.get("id", "?"))])
					gorulen[z] = String(bol.get("id", "?"))
			# Katalogdaki her zincir bir bölgeye ait olmalı; sahipsiz zincir
			# tahtaya nereden geleceği belirsiz demektir.
			var uf := FileAccess.open("res://data/content/urunler.json", FileAccess.READ)
			if uf != null:
				var u = JSON.parse_string(uf.get_as_text())
				uf.close()
				var kat: Dictionary = {}
				for satir in u:
					kat[int((satir as Dictionary).get("zincir", -1))] = true
				for zk in kat.keys():
					if not gorulen.has(zk):
						hatalar.append("zincir %d hiçbir bölgeye ait değil" % int(zk))

	# ── 2) BENZETİM — az zincir çalışır, çok zincir kilitler ───────────────
	# Kademe dağılımı gerçekçi: jeneratörler alt kademe üretir, üst kademeler
	# siparişle tahtadan çıkar. P(kademe t) ∝ 0.5^t.
	var uc := _benzet(AKTIF_TAVAN, 8)
	var uc_garantisiz := _benzet(AKTIF_TAVAN, 8, false)
	var yirmidort := _benzet(24, 8, false)
	var uc_dolu := _benzet(AKTIF_TAVAN, 17)

	# 3 zincirle SEYREK tahtada bile kilit oranı düşük olmalı.
	if uc.kilit > 0.05:
		hatalar.append("5 zincir · 8 eşya → kilit %%%.1f — %%5'in altında olmalı"
			% (uc.kilit * 100.0))
	# Dolu tahtada kilit pratik olarak sıfır olmalı.
	if uc_dolu.kilit > 0.001:
		hatalar.append("5 zincir · 17 eşya → kilit %%%.2f — sıfıra yakın olmalı"
			% (uc_dolu.kilit * 100.0))

	# ── 3) TESTİN AYIRT ETME GÜCÜ ──────────────────────────────────────────
	# Bu ölçüt olmadan test "her şey iyi" der ve hiçbir şey korumaz.
	# 24 zincirin BELİRGİN biçimde kötü olduğu görülmeli — görülmüyorsa
	# benzetim gerçeği yansıtmıyordur ve teste güvenilemez.
	if yirmidort.kilit < uc_garantisiz.kilit * 3.0:
		hatalar.append("benzetim ayırt edemiyor: 24 zincir kilidi %%%.1f, 5 zincir %%%.1f — fark yetersiz"
			% [yirmidort.kilit * 100.0, uc_garantisiz.kilit * 100.0])
	if yirmidort.cift >= uc_garantisiz.cift:
		hatalar.append("benzetim ayırt edemiyor: 24 zincirde çift sayısı düşmemiş")

	if hatalar.is_empty():
		print("[aktif_sinir] PASS — 5 zincir/8 eşya: %.2f çift · kilit %%%.1f | 17 eşya: %.2f çift · kilit %%%.2f | 24 zincir/8 eşya: %.2f çift · kilit %%%.1f"
			% [uc.cift, uc.kilit * 100.0, uc_dolu.cift, uc_dolu.kilit * 100.0,
			   yirmidort.cift, yirmidort.kilit * 100.0])
		quit(0)
	else:
		for h in hatalar:
			print("[aktif_sinir] HATA: %s" % h)
		quit(1)


## Tahtayı `esya` adet eşyayla `zincir` adet zincirden doldurur; ortalama
## birleşebilir çift sayısını ve kilit oranını döndürür.
func _benzet(zincir: int, esya: int, garanti: bool = true) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260820        # sabit tohum — sonuç tekrarlanabilir
	var toplam_cift := 0
	var kilit := 0
	for _d in DENEME:
		# (zincir, kademe) kutularına dağıt. Hücre konumu önemsiz: komşuluk
		# şartı 2026-08-19'da kaldırıldı, birleşme tahtanın her yerinden olur.
		var kutu: Dictionary = {}
		for _e in esya:
			# ── İLK HAMLE GARANTİSİ (oyundaki `_arz_zinciri`) ──────────────
			# Eşyalar TEK TEK gelir, hepsi birden değil. Birleşebilir çift
			# yokken rastgele zincir vermek seyrek tahtayı kilitliyordu
			# (5 zincir · 8 eşya → %13,2). Oyun o anda yalnız duran bir
			# kademe-0 eşyanın zincirini doğurur; benzetim de öyle yapmalı,
			# yoksa test oyunun yapmadığı bir şeyi ölçer.
			var z := -1
			var k := 0
			if garanti and not _cift_var(kutu):
				var yalniz: Array[int] = []
				for anh in kutu.keys():
					if int(anh) % KADEME == 0 and int(kutu[anh]) == 1:
						yalniz.append(int(anh) / KADEME)
				if not yalniz.is_empty():
					z = yalniz[rng.randi() % yalniz.size()]
			if z < 0:
				z = rng.randi() % zincir
				k = _kademe(rng)
			var anahtar := z * KADEME + k
			kutu[anahtar] = int(kutu.get(anahtar, 0)) + 1
		var cift := 0
		for adet in kutu.values():
			var n := int(adet)
			cift += n * (n - 1) / 2       # aynı kutudaki her ikili birleşebilir
		toplam_cift += cift
		if cift == 0:
			kilit += 1
	return {
		"cift": float(toplam_cift) / float(DENEME),
		"kilit": float(kilit) / float(DENEME),
	}


## Kutularda birleşebilir çift var mı.
func _cift_var(kutu: Dictionary) -> bool:
	for adet in kutu.values():
		if int(adet) >= 2:
			return true
	return false


## Gerçekçi kademe dağılımı: P(t) ∝ 0.5^t, 0–9 arası.
func _kademe(rng: RandomNumberGenerator) -> int:
	var t := 0
	while t < KADEME - 1 and rng.randf() < 0.5:
		t += 1
	return t
