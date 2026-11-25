extends SceneTree
## PAYLAŞIM KARTI. Exit 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## Paylaşılan görsel oyunun vitrinidir; sahibinin "organik büyüme" kararıyla
## tek dağıtım kanalıdır. Ezilmiş bir kare doğrudan zarar verir ve kodu
## okuyarak fark edilmez — yatay kareyi dikey çerçeveye ölçeklemek ekranda
## gayet masum görünen üç satırdır.
##
## Bu test ezilmeyi SAYIYLA yasaklar.

const PK := preload("res://addons/umuty_engine/scripts/paylasim_karti.gd")

func _initialize() -> void:
	var hatalar: Array[String] = []

	# Gerçek dünyadan kaynak boyutları: yatay oyun, dikey oyun, kare.
	var kaynaklar := [Vector2i(1920, 1080), Vector2i(1080, 1920), Vector2i(1000, 1000)]

	# ── 1) EZİLME YOK — ana ölçüt ──────────────────────────────────────────
	for ad in PK.CERCEVELER.keys():
		var c: Vector2i = PK.CERCEVELER[ad]
		for k in kaynaklar:
			for kip in [PK.SIGDIR, PK.DOLDUR]:
				var r: Rect2i = PK.yerlesim(k, c, kip)
				var e: float = PK.ezilme(k, r)
				# Yuvarlama payı: ±%1. Bunun ötesi gerçek ezilmedir.
				if absf(e - 1.0) > 0.01:
					hatalar.append("%s · kaynak %dx%d · kip %d → ezilme %.3f (1.000 olmalı)"
						% [ad, k.x, k.y, kip, e])

	# ── 2) SIGDIR gerçekten SIĞDIRIYOR mu ──────────────────────────────────
	for ad2 in PK.CERCEVELER.keys():
		var c2: Vector2i = PK.CERCEVELER[ad2]
		var r2: Rect2i = PK.yerlesim(Vector2i(1920, 1080), c2, PK.SIGDIR)
		if r2.size.x > c2.x + 1 or r2.size.y > c2.y + 1:
			hatalar.append("%s · SIGDIR çerçeveyi taşırdı: %dx%d > %dx%d"
				% [ad2, r2.size.x, r2.size.y, c2.x, c2.y])

	# ── 3) DOLDUR gerçekten DOLDURUYOR mu ──────────────────────────────────
	for ad3 in PK.CERCEVELER.keys():
		var c3: Vector2i = PK.CERCEVELER[ad3]
		var r3: Rect2i = PK.yerlesim(Vector2i(1920, 1080), c3, PK.DOLDUR)
		if r3.size.x < c3.x - 1 or r3.size.y < c3.y - 1:
			hatalar.append("%s · DOLDUR boşluk bıraktı: %dx%d < %dx%d"
				% [ad3, r3.size.x, r3.size.y, c3.x, c3.y])

	# ── 4) ORTALAMA — bant/kırpma iki yana eşit ────────────────────────────
	var c4: Vector2i = PK.CERCEVELER["hikaye"]
	var r4: Rect2i = PK.yerlesim(Vector2i(1920, 1080), c4, PK.SIGDIR)
	var ust: int = r4.position.y
	var alt: int = c4.y - (r4.position.y + r4.size.y)
	if absi(ust - alt) > 1:
		hatalar.append("bantlar eşit değil: üst %d, alt %d" % [ust, alt])

	# ── 5) MARKA ŞERİDİ ORANSAL MI ─────────────────────────────────────────
	# Sabit piksel verilirse 1200x630'da şerit devleşir. Şerit hiçbir
	# çerçevede yüksekliğin %20'sini geçmemeli.
	for ad5 in PK.CERCEVELER.keys():
		var c5: Vector2i = PK.CERCEVELER[ad5]
		var s5: Rect2i = PK.marka_seridi(c5)
		var oran: float = float(s5.size.y) / float(c5.y)
		if oran > 0.20:
			hatalar.append("%s · marka şeridi yüksekliğin %%%.0f'i — çok büyük"
				% [ad5, oran * 100.0])
		if s5.position.y + s5.size.y != c5.y:
			hatalar.append("%s · marka şeridi alta yaslı değil" % ad5)

	# ── 6) GÜVENLİ ALAN ŞERİTLE ÇAKIŞMIYOR ─────────────────────────────────
	for ad6 in PK.CERCEVELER.keys():
		var c6: Vector2i = PK.CERCEVELER[ad6]
		var g: Rect2i = PK.guvenli_alan(c6)
		var s6: Rect2i = PK.marka_seridi(c6)
		if g.position.y + g.size.y > s6.position.y:
			hatalar.append("%s · güvenli alan marka şeridinin altına taşıyor" % ad6)
		if g.size.x <= 0 or g.size.y <= 0:
			hatalar.append("%s · güvenli alan boş: %dx%d" % [ad6, g.size.x, g.size.y])

	# ── 7) SIFIR KAYNAK ÇÖKMÜYOR ───────────────────────────────────────────
	var rs: Rect2i = PK.yerlesim(Vector2i(0, 0), c4, PK.DOLDUR)
	if rs.size.x <= 0:
		hatalar.append("sıfır boyutlu kaynak geçersiz yerleşim döndürdü")

	# ── 8) MARKA ŞERİDİ GERÇEKTEN BASILIYOR MU ─────────────────────────────
	#
	# `marka_seridi()` hesaplanıyor olması yetmez — `beste()` onu KULLANMAZSA
	# üretilen kart markasızdır ve modülün var oluş gerekçesi (organik büyüme:
	# paylaşılan görsel oyunun adını taşısın) fiilen kapalıdır. Denetimde tam
	# bu durum bulundu: iki yardımcı da hesaplanıp hiç çağrılmıyordu.
	#
	# Ölçüm: kartın alt şerit bölgesindeki pikseller, YAKALANAN görüntünün
	# oradaki pikselinden FARKLI olmalı. Aynıysa şerit basılmamış demektir.
	var kaynak_img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	kaynak_img.fill(Color(0.2, 0.9, 0.3))          # göze çarpan yeşil
	var kart: Image = PK.beste(kaynak_img, "kare", PK.DOLDUR)
	var c8: Vector2i = PK.CERCEVELER["kare"]
	var serit: Rect2i = PK.marka_seridi(c8)
	# Şeridin ortasından örnek al.
	var orta := Vector2i(c8.x / 2, serit.position.y + serit.size.y / 2)
	var p8: Color = kart.get_pixelv(orta)
	if p8.is_equal_approx(Color(0.2, 0.9, 0.3)):
		hatalar.append("marka şeridi basılmamış — kart MARKASIZ, paylaşılan görsel oyunun adını taşımaz")
	# Vurgu çizgisi de olmalı: koyu sahnede şerit kaybolmasın.
	var cizgi := Vector2i(c8.x / 2, maxi(serit.position.y - 2, 0))
	var pc: Color = kart.get_pixelv(cizgi)
	if pc.is_equal_approx(p8):
		hatalar.append("şerit ile görüntü arasında vurgu çizgisi yok — koyu sahnede şerit görünmez")

	if hatalar.is_empty():
		print("[paylasim] PASS — 3 çerçeve × 3 kaynak × 2 kip · ezilme yok · şerit oransal")
		quit(0)
	else:
		for h in hatalar:
			print("[paylasim] HATA: %s" % h)
		quit(1)
