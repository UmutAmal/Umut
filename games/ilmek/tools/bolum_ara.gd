extends SceneTree
## İLMEK — BÖLÜM ARAYICI (üretim aracı, oyuna girmez).
##
## ═══════════════════════════════════════════════════════════════════════════
## ÇÖZÜLEBİLİRLİK PYTHON'DA DEĞİL, OYUNUN KENDİ MODELİNDE KANITLANIR
## ═══════════════════════════════════════════════════════════════════════════
## GDD §9 bölüm modu için `solvable.py` istiyor. Ayrı bir Python modeli
## yazmak, `kural.gd` ile AYRIŞMA riski demek: iki model bir gün birbirinden
## kayar ve "çözülebilir" damgası geçersizleşir — üstelik sessizce. Depo bu
## sınıf kusuru biliyor (`umuty-sessiz-yol-kusurlari`).
##
## Bu araç `IlmekKural`ın KENDİSİNİ kullanıyor: arama, oyuncunun yaptığı
## hamlelerin aynısını yapıyor. Bulunan çözüm bir KANITTIR. Bulunamaması
## kanıt değildir (arama eksik olabilir) — bu yüzden yalnız ÇÖZÜMÜ BULUNAN
## adaylar bölüm oluyor.
##
## Kullanım:
##   godot --headless --path games/ilmek -s res://tools/bolum_ara.gd
## Çıktı: `scripts/core/bolumler.gd`e yapıştırılacak satırlar.

const Kural := preload("res://scripts/core/kural.gd")

## Tahta desenleri — '.' boş · 'r' kök boya · 'b' çivit · 'y' safran.
## ⚠ DESENLER ELLE KURULDU, RASTGELE ÜRETİLMEDİ. GDD §6: "bölüm modunda
## tahta hazır gelir ve oyuncu kaç hamlede çözeceğini bilir." Rastgele bir
## tahta "problem" değil "gürültü"dür; her desen BİR ŞEY ÖĞRETİYOR.
const DESENLER := [
	# 1 — KURALIN KENDİSİ: sıra dolmaya yakın ama SAFRAN hiç yok.
	["........", "........", "........", "........",
	 "........", "........", "........", "rbrbrb.."],
	# 2 — İKİ SIRA, İKİ FARKLI EKSİK: üstte safran, altta çivit eksik.
	["........", "........", "........", "........",
	 "........", "rbrbrb..", "........", "ryryry.."],
	# 3 — SÜTUN: eksiklik dikeyde de olur, göz oraya alışkın değil.
	["r.......", "b.......", "r.......", "b.......",
	 "r.......", "b.......", "........", "........"],
	# 4 — TIKALI HAT: sıra DOLU ama iki iplik taşıyor, GİTMİYOR.
	#     Dolu sıraya parça konamaz; oyuncu kesişen sütunu açmalı.
	["........", "..r.....", "..b.....", "rbrbrbrb",
	 "..b.....", "..r.....", "........", "........"],
	# 5 — TIKALI HAT + DAĞINIK MALZEME: çözüm aşağıda kuruluyor.
	["........", "........", "........", "rbrbrbrb",
	 "........", "........", "..ryb...", "..bry..."],
	# 6 — DAR ALAN: tahta yarı dolu, yerleşecek yer az.
	["ryb.ryb.", "byr.byr.", "........", "ryb.ryb.",
	 "byr.byr.", "........", "rb.yrb.y", "........"],
	# 7 — İKİ TIKALI SIRA: ikisi de dolu, ikisi de gitmiyor.
	["........", "rbrbrbrb", "........", "ybybybyb",
	 "........", "........", "rybryb..", "........"],
	# 8 — SIKIŞIK: tıkalı sıra + dolu tahta + dar bütçe.
	["rbyrby..", "........", "ybrybr..", "........",
	 "brybry..", "........", "rbrbrbrb", "........"],
]
## Her bölüm için hedef (temizlenecek hat) — desenle aynı sırada.
const HEDEFLER := [1, 2, 1, 3, 2, 2, 3, 3]
## ⚠ ZORLUK EĞRİSİ BİR BANT, TEK SAYI DEĞİL — VE BU BİR KUSURDAN DOĞDU.
## İlk koşuda yalnız ÜST sınır vardı; sekiz bölümün hepsi çözülebilir
## çıktı ama bölüm 4 BEŞ hamlelik bütçede BİR hamlede bitiyordu, bölüm 1
## üç hamlelik bütçede bir hamlede. Yani "çözülebilir" damgası geçmişti
## ama ortada BULMACA YOKTU: bütçe optimumun beş katıysa oyuncu hiçbir
## şey planlamaz. GDD §6 bu modun ayırt edici yanını "oyuncu kaç hamlede
## çözeceğini BİLİR" diye yazıyor; bilgi ancak bütçe DARSA anlam taşır.
##
## Artık her bölüm için bir ASGARİ de var: çözüm bundan kısaysa aday
## elenir ve başka tohum denenir. Işın araması derinlik derinlik ilerlediği
## için bulduğu uzunluk en kısaya yakındır — yani "asgari" gerçekten
## "daha hızlı bitirilemiyor" demek.
const ASGARI := [1, 3, 2, 3, 3, 4, 4, 5]
const AZAMI := [2, 5, 4, 5, 5, 7, 7, 9]
## Her desen için denenecek tohum sayısı.
const TOHUM_DENEME := 240
## Işın genişliği — her derinlikte tutulan en iyi durum sayısı.
const ISIN := 900


func _harf(c: String) -> int:
	match c:
		"r":
			return 0
		"b":
			return 1
		"y":
			return 2
	return Kural.BOS


func _kur(tohum: int, desen: Array) -> IlmekKural:
	var k := Kural.new()
	k.kur(tohum, 8)
	for s in desen.size():
		var sat: String = String(desen[s])
		for t in mini(sat.length(), k.en):
			var v := _harf(sat[t].to_lower())
			if v != Kural.BOS:
				k.tahta[s * k.en + t] = v
	return k


## Durumu kopyala — arama yan etkisiz olmalı.
func _kopya(k: IlmekKural) -> IlmekKural:
	var y := Kural.new()
	y.en = k.en
	y.tahta = k.tahta.duplicate()
	y.teklif = k.teklif.duplicate()
	y.renkler = k.renkler.duplicate()
	y.puan = k.puan
	y.hamle = k.hamle
	y.bitti = k.bitti
	y._rng = RandomNumberGenerator.new()
	y._rng.seed = k._rng.seed
	y._rng.state = k._rng.state
	y._hatlari_kur()
	return y


## IŞIN ARAMASI — çözüm bulunursa hamle sayısını, bulunmazsa −1 döndürür.
## ⚠ EKSİK ARAMA "ÇÖZÜLEMEZ" DEMEZ. Bulunan çözüm kanıttır; bulunamaması
## yalnız "bu aramada bulunamadı"dır. Bu yüzden eleme YÖNÜ tek taraflı:
## aday ancak ÇÖZÜMÜ GÖRÜLDÜĞÜNDE bölüm oluyor.
func _coz(bas: IlmekKural, hedef: int, azami: int) -> int:
	var kat: Array = [{"d": bas, "hat": 0, "h": 0}]
	for derinlik in azami:
		var sonraki: Array = []
		for durum in kat:
			var k: IlmekKural = durum["d"]
			if k.bitti:
				continue
			for i in k.teklif.size():
				if k.teklif[i] < 0:
					continue
				for s in k.en:
					for t in k.en:
						if not k.sigar_mi(k.teklif[i], s, t):
							continue
						var y := _kopya(k)
						var p := y.koy(i, s, t)
						if p < 0.0:
							continue
						var hat: int = int(durum["hat"]) + y.son_temizlenen.size()
						if hat >= hedef:
							return derinlik + 1
						sonraki.append({"d": y, "hat": hat,
								"h": int(durum["h"]) + 1})
		if sonraki.is_empty():
			break
		# Işın: çok temizleyen ve AZ DOLU olan durumlar önde.
		sonraki.sort_custom(func(a, b):
			if int(a["hat"]) != int(b["hat"]):
				return int(a["hat"]) > int(b["hat"])
			return (a["d"] as IlmekKural).doluluk() \
					< (b["d"] as IlmekKural).doluluk())
		kat = sonraki.slice(0, ISIN)
	return -1


func _initialize() -> void:
	print("── İLMEK BÖLÜM ARAYICI ──")
	var satirlar: Array[String] = []
	for b in DESENLER.size():
		var desen: Array = DESENLER[b]
		var hedef: int = HEDEFLER[b]
		var azami: int = AZAMI[b]
		var asgari: int = ASGARI[b]
		var bulundu := false
		for deneme in TOHUM_DENEME:
			var tohum := 90000 + b * 1000 + deneme
			var k := _kur(tohum, desen)
			var n := _coz(k, hedef, azami)
			if n > 0 and n < ASGARI[b]:
				continue          # fazla kolay — başka tohum
			if n > 0:
				# ⚠ BÜTÇE KANITA GÖRE: optimum + 1 hamle merhamet.
				# Sabit bir bütçe ya çok gevşek ya imkânsız olur; kanıt
				# her bölümün KENDİ zorluğunu söylüyor.
				var butce: int = n + 1
				print("  bölüm %d → tohum %d · %d hat · kanıt %d hamle · "
						% [b + 1, tohum, hedef, n]
						+ "bütçe %d (bant %d-%d)" % [butce, asgari, azami])
				satirlar.append("\t{\"tohum\": %d, \"hedef\": %d, \"hamle\": %d, \"kanit\": %d},"
						% [tohum, hedef, butce, n])
				bulundu = true
				break
		if not bulundu:
			print("  ✗ bölüm %d — %d tohumda çözüm BULUNAMADI (hedef %d, bütçe %d)"
					% [b + 1, TOHUM_DENEME, hedef, azami])
			satirlar.append("\t# bölüm %d ÇÖZÜLEMEDİ" % (b + 1))
	print("\n── bolumler.gd için ──")
	for s in satirlar:
		print(s)
	quit(0)
