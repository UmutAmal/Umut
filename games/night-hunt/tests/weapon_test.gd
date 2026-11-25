extends SceneTree
## SİLAH TESTİ — "üç silah var ama üçü de aynı oynanıyor" tuzağını yakalar.
##
## Şartname üç silahın ÜÇ AYRI SORUYA cevap olduğunu söylüyor: tabanca uzuv
## nişanı, pompalı kalabalık, tüfek sıralı düşman. Bu iddia sayıya dökülmezse
## kolayca "aynı şey ama daha çok hasar" hâline gelir — referansın hatası budur.
##
## SINANAN: hiçbir silah HER mesafede en iyi olmamalı. Her silahın kendi
## menzil bandında AÇIK ARA önde olduğu bir bölge bulunmalı; yoksa oyuncunun
## silah seçmesi bir karar değil, alışkanlık olur.

func _initialize() -> void:
	var hata := 0
	var L: Array = Weapons.hepsi()
	# ── ÖNCE VERİ SAĞLAM MI ────────────────────────────────────────────────
	# Üreticinin ilk sürümü `reload` alanını yazmayı unutmuştu. GDScript
	# eksik anahtarda sıfır döndürdüğü için BÜTÜN etkin DPS'ler 0 çıktı ve
	# bu test "hiçbir mesafede net kazanan yok" diye TASARIM hatası raporladı.
	# Oysa hata veridendi. Ölçüm aleti önce kendi girdisini denetlemeli,
	# yoksa yanlış yeri gösterir.
	var zorunlu := ["damage", "pellets", "spread", "rpm", "pierce", "mag",
		"reload", "range", "impulse"]
	for w0 in L:
		for alan0 in zorunlu:
			if not (w0 as Dictionary).has(alan0):
				print("  ✗ %s silahında '%s' alanı YOK — ölçüm yapılamaz"
					% [(w0 as Dictionary).get("ad", "?"), alan0])
				hata += 1
	if hata > 0:
		print("\nHATA: %d (veri eksik — tasarım ölçümü atlandı)" % hata)
		quit(hata)
	print("silah eksenleri:")
	print("  %-9s %7s %5s %8s %6s %6s %7s %7s"
		% ["ad", "hasar", "saçma", "saçılma", "atış/dk", "delme", "şarjör", "menzil"])
	for w in L:
		print("  %-9s %7.0f %5d %8.3f %6.0f %6d %7d %7.0f"
			% [w["ad"], w["damage"], w["pellets"], w["spread"], w["rpm"],
			   w["pierce"], w["mag"], w["range"]])

	# ── EKSEN AYRIŞMASI: hiçbir iki silah aynı profile sahip olmamalı ────────
	# ── EKSEN LİSTESİ EKSİKTİ ──────────────────────────────────────────────
	# `impulse` ve `patlama` gerçek silah eksenleri olduğu hâlde listede
	# yoktu: üç silah varken ikisini de kimse kullanmıyordu, o yüzden
	# fark etmiyordu. Katalog 24 silaha çıkınca eksikliği ölçümü bozdu —
	# itkisi üç katına çıkan bir silah "hiç ayrışmamış" sayılıyordu.
	# Eksen listesi silahın SAHİP OLDUĞU eksenleri kapsamalı, testin
	# yazıldığı gün kullanılanları değil.
	var eksen := ["damage", "spread", "rpm", "pierce", "mag", "range",
		"pellets", "impulse", "patlama"]
	for i in L.size():
		for j in range(i + 1, L.size()):
			var farkli := 0
			for e in eksen:
				var a: float = float(L[i][e])
				var b: float = float(L[j][e])
				# %35'ten fazla fark = anlamlı ayrışma
				if absf(a - b) / maxf(maxf(a, b), 0.001) > 0.35:
					farkli += 1
			# 24 silahta 276 çift var; hepsini basmak çıktıyı okunmaz yapar.
			# Yalnız KUSURLU çiftler yazılır — bir test, geçen durumları
			# değil kırılan durumları anlatmalı.
			if farkli < 4:
				print("    ✗ %s ↔ %s yalnız %d eksende ayrışıyor (sınır 4)"
					% [L[i]["ad"], L[j]["ad"], farkli])
				hata += 1

	# ── DURUMSAL ÜSTÜNLÜK: her silah bir mesafede AÇIK ARA önde olmalı ──────
	# Etkin DPS = tek atış hasarı × saçma × isabet oranı × atış/sn.
	# İsabet oranı saçılmadan ve menzilden düşürülür: uzakta saçılma büyür,
	# menzil dışında sıfırlanır. Delme, hedef sırasının uzunluğuyla ödüllenir.
	print("\netkin DPS (hedef genişliği 26 px):")
	var mesafeler := [120.0, 380.0, 900.0]
	var sirali := {120.0: 1.0, 380.0: 1.7, 900.0: 2.4}   # uzakta düşman dizilir
	var kazanan := {}
	print("  %-9s %10s %10s %10s" % ["ad", "yakın", "orta", "uzak"])
	for w in L:
		var satir := "  %-9s" % w["ad"]
		for d in mesafeler:
			satir += "%10.1f" % _dps(w, d, float(sirali[d]))
		print(satir)
	# ── ÜSTÜNLÜK AİLELER ARASINDA ÖLÇÜLÜR ──────────────────────────────────
	# Eski ölçüm en iyi İKİ SİLAHI karşılaştırıyordu. 24 silahta birinci ve
	# ikinci çoğu zaman AYNI AİLENİN iki kademesi olur ve aralarındaki fark
	# doğal olarak küçüktür — ölçüt "bu mesafede doğru silah yok" der, oysa
	# doğru CEVAP nettir, yalnız iki kademesi vardır.
	# Sorunun doğru hâli: bu mesafede doğru AİLE belli mi?
	for d in mesafeler:
		var aile_en := {}
		for w in L:
			var aid2 := String((w as Dictionary).get("aile", String(w["ad"])))
			var v: float = _dps(w, d, float(sirali[d]))
			aile_en[aid2] = maxf(float(aile_en.get(aid2, -1.0)), v)
		var en := -1.0
		var ikinci := -1.0
		var ad := ""
		for aid2 in aile_en.keys():
			var v2: float = float(aile_en[aid2])
			if v2 > en:
				ikinci = en
				en = v2
				ad = String(aid2)
			elif v2 > ikinci:
				ikinci = v2
		kazanan[d] = ad
		var ustunluk: float = (en - ikinci) / maxf(en, 0.001)
		print("  %4.0f px → %-10s ailesi (ikinci aileye %%%.0f üstün)"
			% [d, ad, ustunluk * 100.0])
		if ustunluk < 0.12:
			print("    ✗ bu mesafede net bir doğru AİLE yok (sınır %12)")
			hata += 1
	var benzersiz := {}
	for d in mesafeler:
		benzersiz[kazanan[d]] = true
	print("\nfarklı mesafelerde kazanan silah sayısı: %d/3" % benzersiz.size())
	if benzersiz.size() < 3:
		print("  ✗ bir mesafede kazanan başka mesafede de kazanıyor")
		hata += 1

	# ── 24 SİLAHTA ÖLÇÜT DEĞİŞMEK ZORUNDA ──────────────────────────────────
	# Eski ölçüt "her silah bir mesafede kazanmalı" idi ve ÜÇ silahla
	# anlamlıydı. Yirmi dört silahla üç mesafe en çok üç kazanan verir; ölçüt
	# olduğu gibi bırakılsaydı 21 silah otomatik kırmızı olurdu — yani ölçüt
	# tasarımı değil, kendi varsayımını sınıyor olurdu.
	#
	# Ölçeklenen doğru soru şu: BİR SİLAHI SEÇMEK İÇİN SEBEP VAR MI?
	# Sebep, o silahın hiçbir başka silah tarafından TÜM eksenlerde
	# geçilmemesidir (Pareto). Ezilen silah, katalogda görünen ama seçilmesi
	# için hiçbir gerekçe olmayan ölü içeriktir.
	var ters := {"spread": true}          # saçılmada KÜÇÜK olan iyidir
	# `patlama` LİSTEDE OLMALI: patlayıcı ailesinin TEK üstünlüğü o. Listeye
	# koymayınca üç patlayıcı silah "tüm eksenlerde eziliyor" göründü —
	# ölçüm, ölçmediği ekseni yok saymış olur.
	var pareto := ["damage", "pellets", "spread", "rpm", "pierce", "mag",
		"range", "impulse", "patlama"]
	var ezilen: Array = []
	for i3 in L.size():
		for j3 in L.size():
			if i3 == j3:
				continue
			var kotu := false
			var en_az_bir := false
			for e3 in pareto:
				var av: float = float(L[i3][e3])
				var bv: float = float(L[j3][e3])
				if is_equal_approx(av, bv):
					continue
				var b_iyi: bool = (bv < av) if ters.has(e3) else (bv > av)
				if b_iyi:
					en_az_bir = true
				else:
					kotu = true
					break
			if not kotu and en_az_bir:
				ezilen.append("%s ← %s" % [L[i3]["ad"], L[j3]["ad"]])
				break
	if not ezilen.is_empty():
		print("  ✗ %d silah tüm eksenlerde eziliyor (seçilmeleri için sebep yok): %s"
			% [ezilen.size(), str(ezilen.slice(0, 5))])
		hata += 1
	else:
		print("  ✓ hiçbir silah ezilmiyor — %d silahın her birinin bir sebebi var"
			% L.size())

	# ── HER AİLE KENDİ SORUSUNU KAZANMALI ──────────────────────────────────
	# Aile bir soruya cevaptır; imza ekseninde başka ailelere yenilen bir
	# aile, o sorunun cevabı olmaktan çıkar ve başka bir ailenin soluk
	# kopyasına döner.
	var imza := {"nisan": ["spread", false], "sacma": ["pellets", true],
		"delici": ["pierce", true], "hizli": ["rpm", true],
		"agir": ["impulse", true], "patlayici": ["patlama", true],
		"uzun": ["range", true], "hafif": ["mag", true]}
	for aid in imza.keys():
		var alan: String = String((imza[aid] as Array)[0])
		var buyuk: bool = bool((imza[aid] as Array)[1])
		var bizim := -1e30
		var rakip := -1e30
		for w2 in L:
			var v2: float = float((w2 as Dictionary).get(alan, 0.0))
			if not buyuk:
				v2 = -v2
			if String((w2 as Dictionary).get("aile", "")) == aid:
				bizim = maxf(bizim, v2)
			else:
				rakip = maxf(rakip, v2)
		if bizim <= rakip:
			print("  ✗ %s ailesi imza ekseninde (%s) önde değil" % [aid, alan])
			hata += 1
	if hata == 0:
		print("  ✓ %d ailenin her biri kendi imza ekseninde önde" % imza.size())
	print("\nHATA: %d" % hata)
	quit(hata)

## Verilen mesafede etkin DPS. `sira` o mesafede arka arkaya dizilen ortalama
## düşman sayısı — delme yeteneği ancak burada değer kazanır.
func _dps(w: Dictionary, mesafe: float, sira: float) -> float:
	if mesafe > float(w["range"]):
		return 0.0
	var hedef := 26.0
	var yayilma: float = float(w["spread"]) * mesafe * 2.0
	var isabet: float = clampf(hedef / maxf(yayilma, hedef), 0.0, 1.0)
	var carpan: float = 1.0 + minf(float(w["pierce"]), sira - 1.0) * 0.85
	var atis_sn: float = float(w["rpm"]) / 60.0
	# şarjör doldurma da hıza dahil — küçük şarjörün bedeli olmalı
	var dongu: float = float(w["mag"]) / maxf(atis_sn, 0.01) + float(w["reload"])
	var verim: float = (float(w["mag"]) / maxf(atis_sn, 0.01)) / maxf(dongu, 0.01)
	return float(w["damage"]) * float(w["pellets"]) * isabet * carpan * atis_sn * verim
