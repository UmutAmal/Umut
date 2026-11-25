extends SceneTree
## KOLEKSİYON ÇERÇEVESİ. Exit 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## İçerik 30'dan 240'a çıkacak. Koleksiyon psikolojisi araştırması toplama
## güdüsünün iki şarta bağlı olduğunu ölçüyor: yapı görünür olmalı ve set
## tamamlanmaya yakın hissettirmeli. İkincisi kodda `az_kaldi()` olarak yaşıyor
## ve eşiği (%70) bir tasarım kararıdır — sessizce kaymamalı.
##
## Ayrıca "yeni parça mı" ayrımı sınanır: kutlama YALNIZ yeni parçada
## çalmalı. Her tekrarda çalan bir kutlama, kutlama olmaktan çıkar.

const K := preload("res://addons/umuty_engine/scripts/koleksiyon.gd")

func _initialize() -> void:
	var hatalar: Array[String] = []
	var k = K.new("test_albumu")
	var parcalar := ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j"]
	k.set_tanimla("s1", "Set 1", parcalar)

	# 1) YENİ PARÇA AYRIMI
	if not k.bulundu("s1", "a"):
		hatalar.append("ilk buluş 'yeni' dönmedi")
	if k.bulundu("s1", "a"):
		hatalar.append("aynı parça ikinci kez 'yeni' döndü — kutlama tekrar çalar")

	# 2) TAMAMLANMA ORANI
	if absf(float(k.tamamlanma("s1")) - 0.1) > 0.001:
		hatalar.append("1/10 için tamamlanma %.3f — 0.100 olmalıydı" % k.tamamlanma("s1"))

	# 3) "AZ KALDI" EŞİĞİ — tasarım kararı, sessizce kaymamalı
	for p in ["b", "c", "d", "e", "f"]:
		k.bulundu("s1", p)
	if k.az_kaldi("s1"):
		hatalar.append("6/10'da 'az kaldı' dedi — eşik %70 olmalıydı")
	k.bulundu("s1", "g")
	if not k.az_kaldi("s1"):
		hatalar.append("7/10'da 'az kaldı' demedi — eşik %70 olmalıydı")

	# 4) TAMAMLANMIŞ SET 'az kaldı' DEĞİLDİR
	for p in ["h", "i", "j"]:
		k.bulundu("s1", p)
	if k.az_kaldi("s1"):
		hatalar.append("tamamlanmış set hâlâ 'az kaldı' diyor")
	if absf(float(k.tamamlanma("s1")) - 1.0) > 0.001:
		hatalar.append("tamamlanma 1.0 değil")

	# 5) EN YAKIN SET — arayüzün en üste koyacağı şey
	k.set_tanimla("s2", "Set 2", ["x", "y", "z", "w"])
	k.set_tanimla("s3", "Set 3", ["m", "n", "o", "p"])
	k.bulundu("s2", "x")
	k.bulundu("s3", "m")
	k.bulundu("s3", "n")
	if k.en_yakin_set() != "s3":
		hatalar.append("en yakın set '%s' — 's3' olmalıydı (2/4 > 1/4)" % k.en_yakin_set())

	# 6) EKSİKLER
	var eksik: Array = k.eksikler("s2")
	if eksik.size() != 3 or eksik.has("x"):
		hatalar.append("eksikler yanlış: %s" % str(eksik))

	if hatalar.is_empty():
		print("[koleksiyon] PASS — yeni-parça ayrımı · oran · %70 eşiği · en yakın set · eksikler")
		quit(0)
	else:
		for h in hatalar:
			print("[koleksiyon] HATA: %s" % h)
		quit(1)
