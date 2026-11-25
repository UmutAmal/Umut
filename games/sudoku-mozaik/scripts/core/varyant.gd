class_name SudokuVaryant
extends RefCounted
## ON İKİ VARYANT — hepsi VERİ, hiçbiri ayrı algoritma.
##
## İki aşamalı kurulum, çünkü bazı varyantların ipucu verisi ÇÖZÜMDEN türer:
##   1. `kural(ad, tohum)`                   → ızgara + gruplar
##   2. `ek_kisit(ad, kural, cozum, tohum)`  → kafes/sandviç/parite/ardışık/termo
##
## ═══════════════════════════════════════════════════════════════════════════
## HER AŞAMA KENDİ TOHUMUNDAN KENDİ RNG'SİNİ KURAR — PAYLAŞILAN AKIŞ YOK
## ═══════════════════════════════════════════════════════════════════════════
## Önce tek bir `RandomNumberGenerator` elden ele geçiyordu. Çalışıyordu, ama
## bir maliyeti vardı: ek kısıtlar ancak ARADAKİ adım (tam çözüm arayışı)
## birebir yeniden koşturulursa üretilebiliyordu, çünkü o adım rastgele
## akışını tüketiyor. Yani bulmaca paketi kafesleri, termoları, sandviç
## ipuçlarını TEK TEK saklamak zorundaydı.
##
## Aşama başına bağımsız tohum bunu ortadan kaldırır: paket yalnız
## **ipuçlu tahta + çözüm + tohum** saklar; ek kısıtlar yüklemede ARAMA
## YAPMADAN yeniden türetilir (`SudokuUretici.kur`). Paket küçülür, ve daha
## önemlisi paketteki veri ile oyundaki kural TEK KAYNAKTAN gelir — ikisi
## ayrışamaz.
##
## Killer kafesinin toplamı ya da sandviç ipucu, çözüm bilinmeden yazılamaz;
## uydurulmuş bir toplam bulmacayı çözülemez yapar. Bu yüzden üretici önce
## TAM çözümü kurar, ek kısıtları ondan türetir, SONRA ipuçlarını siler.

## 4-komşuluk yönleri — döngü içinde literal yazmak her yinelemede ayırma
## demektir (bkz. kural.gd KOMSU künyesi).
const KOMSU := [[-1, 0], [1, 0], [0, -1], [0, 1]]

## ── JIGSAW KARIŞTIRMA MİKTARI — ÖLÇÜLMÜŞ BİR TAKAS ──────────────────────
## Hücre başına kaç başarılı bölge takası yapılacağı. Değer BÜYÜDÜKÇE
## bölgeler daha düzensiz (daha "jigsaw") olur AMA yılan gibi incelir ve
## bulmacanın ÇÖZÜMÜ KALMAYABİLİR: rastgele bağlı bir dokuz-bölge bölüntüsü
## her zaman geçerli bir jigsaw sudoku kabul etmez. Hücre başına 3 takasta
## üretici bütün tohumlarda "tam çözüm kurulamadı" verdi.
## ⚠ Bu sabiti değiştirmeden önce `tools/qa` altındaki jigsaw sondasını
## koştur: çözülebilirlik oranı ölçülmeden değiştirilemez.
static var JIGSAW_TAKAS_KAT := 3

const ADLAR := ["klasik", "jigsaw", "kosegen", "killer", "sandvic", "hiper",
				"cifttek", "ardisik", "termo", "merkez", "mini", "dev"]

## Aşama tohumları: aynı `tohum` girdisinden ÇAKIŞMAYAN akışlar türetir.
## Çarpanlar altın-oran/murmur sabitleri; amaç yakın tohumların yakın
## akışlar üretmemesi (1, 2, 3 ... tohumlarıyla paket üretiliyor).
const T_KURAL := 0x9E3779B9
const T_EK := 0x85EBCA6B
const T_COZUM := 0xC2B2AE35
const T_SILME := 0x27D4EB2F


static func _rng(tohum: int, tuz: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = tohum ^ tuz
	return r


## Varyantın ızgara kenarı
static func kenar(ad: String) -> int:
	match ad:
		"mini": return 6
		"dev": return 16
		_: return 9


## Kutu ölçüsü (en × boy) — jigsaw'da kullanılmaz.
static func kutu(ad: String) -> Vector2i:
	match ad:
		"mini": return Vector2i(3, 2)     # 3 geniş, 2 yüksek
		"dev": return Vector2i(4, 4)
		_: return Vector2i(3, 3)


## ── 1. AŞAMA: ızgara + gruplar ───────────────────────────────────────────
static func kural(ad: String, tohum: int) -> SudokuKural:
	var rng := _rng(tohum, T_KURAL)
	var n := kenar(ad)
	var k := SudokuKural.new(n)
	# satırlar ve sütunlar — her varyantta var
	for s in n:
		var g := PackedInt32Array()
		for t in n:
			g.append(s * n + t)
		k.gruplar.append(g)
	for t2 in n:
		var g2 := PackedInt32Array()
		for s2 in n:
			g2.append(s2 * n + t2)
		k.gruplar.append(g2)

	k.bolge_bas = k.gruplar.size()
	if ad == "jigsaw":
		var jg: Dictionary = _jigsaw_bolgeler(n, rng)
		for b in jg["bolgeler"]:
			k.gruplar.append(b)
		k.temel_cozum = jg["cozum"]
	else:
		var kb := kutu(ad)
		for by in range(0, n, kb.y):
			for bx in range(0, n, kb.x):
				var g3 := PackedInt32Array()
				for dy in kb.y:
					for dx in kb.x:
						g3.append((by + dy) * n + (bx + dx))
				k.gruplar.append(g3)
	k.bolge_son = k.gruplar.size()

	# ⚠ Buradan sonraki gruplar EK BÖLGEDİR (köşegen, hiper, merkez): çizimde
	# kalın sınır değil, boyanan alan olarak görünürler.
	match ad:
		"kosegen":
			var d1 := PackedInt32Array()
			var d2 := PackedInt32Array()
			for i in n:
				d1.append(i * n + i)
				d2.append(i * n + (n - 1 - i))
			k.gruplar.append(d1)
			k.gruplar.append(d2)
		"hiper":
			# Windoku: 3×3 kutuların ARASINDAKİ dört bölge (sütun/satır 1-3 ve 5-7)
			for oy in [1, 5]:
				for ox in [1, 5]:
					var g4 := PackedInt32Array()
					for dy in 3:
						for dx in 3:
							g4.append((oy + dy) * n + (ox + dx))
					k.gruplar.append(g4)
		"merkez":
			# Dokuz kutunun MERKEZ hücresi tek bölge sayılır.
			var g5 := PackedInt32Array()
			for by2 in [1, 4, 7]:
				for bx2 in [1, 4, 7]:
					g5.append(by2 * n + bx2)
			k.gruplar.append(g5)
	# ⚠ `ardisik_acik` BURADA AÇILMAZ — 1. aşama yalnız GRUP kuralını kurar.
	#
	# BULUNAN KUSUR (2026-11-12): bayrak burada açılıyordu. `ardisik` listesi
	# henüz boş olduğu için kural "işaretsiz komşu ardışık OLAMAZ" diye
	# okunuyordu — yani TAM çözüm arayışı, hiçbir ortogonal komşusu ardışık
	# olmayan bir 9×9 sudoku arıyordu. Böyle bir çözüm varsa bile arama ağacı
	# devasadır: `ardisik` varyantının üretimi on beş dakikada bitmedi ve
	# teşhis "çözücü yavaş" diye başladı. Yavaşlık değildi; kural yanlış
	# sırada açılmıştı. Bayrak artık `ek_kisit()` içinde, işaretlerle BİRLİKTE
	# açılıyor.
	k.dizinle()
	return k


## ── 2. AŞAMA: çözümden türeyen ek kısıtlar ───────────────────────────────
static func ek_kisit(ad: String, k: SudokuKural, cozum: PackedInt32Array,
					 tohum: int) -> void:
	var rng := _rng(tohum, T_EK)
	var n := k.n
	match ad:
		"killer":
			k.kafesler = _kafesler(k, cozum, rng)
		"sandvic":
			# Bütün satır/sütunlara ipucu verilmez: hepsini vermek bulmacayı
			# aritmetik alıştırmasına çevirir. Yarısı rastgele seçilir ve
			# üretici gerisini ipucu silerek dengeler.
			for s in n:
				if rng.randf() < 0.55:
					var dz := PackedInt32Array()
					for t in n:
						dz.append(cozum[s * n + t])
					k.sandvic_satir[s] = SudokuKural._sandvic_topla(dz)
			for t2 in n:
				if rng.randf() < 0.55:
					var dz2 := PackedInt32Array()
					for s2 in n:
						dz2.append(cozum[s2 * n + t2])
					k.sandvic_sutun[t2] = SudokuKural._sandvic_topla(dz2)
		"cifttek":
			# Hücrelerin bir kısmına parite işareti. Tamamını işaretlemek
			# bilgiyi bedavaya verir; üçte bir ölçüldü ve tek-çözüme en
			# çok katkı veren orandı (bkz. tests/uretim_kaniti.gd).
			for i in k.hucre_sayisi:
				if rng.randf() < 0.34:
					k.cift_tek[i] = 1 if cozum[i] % 2 == 0 else 2
		"ardisik":
			k.ardisik = _ardisik_ciftler(k, cozum)
			k.ardisik_acik = true      # işaretlerle BİRLİKTE açılır
		"termo":
			k.termolar = _termolar(k, cozum, rng)
		_:
			pass
	# Ek kısıtlar yazıldı: hücre başına doğrudan erişim dizinlerini KUR.
	# Çağrılmazsa kurallar doğru ama üretim ölçülemez kadar yavaş kalır
	# (bkz. kural.gd'deki ölçüm künyesi).
	k.ek_dizinle()


## KILLER KAFESLERİ — komşu hücreleri 2-4'lük gruplara böler.
## Kafes içinde DEĞER TEKRARI YASAK olduğu için büyüme sırasında denetlenir.
static func _kafesler(k: SudokuKural, cozum: PackedInt32Array,
					  rng: RandomNumberGenerator) -> Array:
	var n := k.n
	var atanan := PackedInt32Array()
	atanan.resize(k.hucre_sayisi)
	atanan.fill(-1)
	var kafesler: Array = []
	var sira := PackedInt32Array()
	for i in k.hucre_sayisi:
		sira.append(i)
	_karistir_pi(sira, rng)
	for bas in sira:
		if atanan[bas] >= 0:
			continue
		var hedef_boy := 2 + rng.randi_range(0, 2)        # 2-4
		var hc := PackedInt32Array([bas])
		atanan[bas] = kafesler.size()
		var gorulen: int = 1 << (cozum[bas] - 1)
		while hc.size() < hedef_boy:
			var adaylar: Array = []
			for h in hc:
				for d in KOMSU:
					var s := h / n + int(d[0])
					var t := h % n + int(d[1])
					if s < 0 or s >= n or t < 0 or t >= n:
						continue
					var kom := s * n + t
					if atanan[kom] >= 0:
						continue
					var bit: int = 1 << (cozum[kom] - 1)
					if gorulen & bit:
						continue                       # kafeste tekrar olmaz
					adaylar.append(kom)
			if adaylar.is_empty():
				break
			var sec: int = adaylar[rng.randi_range(0, adaylar.size() - 1)]
			atanan[sec] = kafesler.size()
			gorulen |= 1 << (cozum[sec] - 1)
			hc.append(sec)
		var toplam: int = 0
		for h2 in hc:
			toplam += cozum[h2]
		kafesler.append({"hucreler": hc, "toplam": toplam})
	return kafesler


## ARDIŞIK İŞARETLERİ — çözümde 1 fark eden TÜM komşu çiftleri.
## ⚠ Hepsi işaretlenir, çünkü kural çift yönlüdür: işaretsiz komşu ardışık
## OLAMAZ. Rastgele bir kısmını işaretlemek kuralı yalana çevirir.
static func _ardisik_ciftler(k: SudokuKural, cozum: PackedInt32Array) -> Array:
	var n := k.n
	var out: Array = []
	for s in n:
		for t in n:
			var h := s * n + t
			if t + 1 < n and absi(cozum[h] - cozum[h + 1]) == 1:
				out.append([h, h + 1])
			if s + 1 < n and absi(cozum[h] - cozum[h + n]) == 1:
				out.append([h, h + n])
	return out


## TERMOMETRELER — çözümde KESİN ARTAN komşu zincirleri.
static func _termolar(k: SudokuKural, cozum: PackedInt32Array,
					  rng: RandomNumberGenerator) -> Array:
	var n := k.n
	var kullanilan := PackedInt32Array()
	kullanilan.resize(k.hucre_sayisi)
	var out: Array = []
	var sira := PackedInt32Array()
	for i in k.hucre_sayisi:
		sira.append(i)
	_karistir_pi(sira, rng)
	for bas in sira:
		if kullanilan[bas] == 1:
			continue
		var yol := PackedInt32Array([bas])
		var son := bas
		while yol.size() < 5:
			var adaylar: Array = []
			for d in KOMSU:
				var s := son / n + int(d[0])
				var t := son % n + int(d[1])
				if s < 0 or s >= n or t < 0 or t >= n:
					continue
				var kom := s * n + t
				if kullanilan[kom] == 1:
					continue
				if cozum[kom] > cozum[son]:
					adaylar.append(kom)
			if adaylar.is_empty():
				break
			son = adaylar[rng.randi_range(0, adaylar.size() - 1)]
			kullanilan[son] = 1
			yol.append(son)
		if yol.size() >= 3:
			kullanilan[bas] = 1
			out.append(yol)
			if out.size() >= 7:
				break
		else:
			# Kısa yol atılır. ⚠ Ara hücrelerin işaretini GERİ ALMAK zorunlu:
			# atılan yolun hücreleri işaretli kalırsa sonraki termolara
			# kapanır ve ızgaranın bir bölgesi sessizce boş kalır.
			for h3 in yol:
				kullanilan[h3] = 0
	return out


## JIGSAW BÖLGELERİ — n bitişik bölge, her biri n hücre.
##
## ⚠ BU YOL ÜÇ KEZ BOZULDU. DÖRDÜNCÜSÜNÜ YAZMADAN ÖNCE OKU.
##
## BİRİNCİ KUSUR (sessiz): "tohumlardan büyüt, sıkışırsan yeniden dene,
## tükenirse DÜZENLİ KUTUYA düş". Ölçüldü: 2000 denemenin 2000'i sıkıştı,
## 200 tohumun 200'ünde kutu yedeğine düşüldü — yani "PARÇALI" varyantı
## oyuncuya baştan beri KLASİK sudoku veriyordu. Kök sebep tek satırdı:
## `(hucreler[b] as PackedInt32Array).append(h)` bir KOPYAYA yazıyor
## (Packed*Array değer tipidir), bölgeler hiç büyümüyordu. Kanıt testi
## göremedi, çünkü "27 grup · 9 hücre · tam kapsam · bitişik" ölçütlerini
## düzenli kutu düzeni de sağlıyor.
##
## İKİNCİ KUSUR (gürültülü): yedek yol kaldırılıp bölgeler SERBESTÇE
## karıştırıldı (tek koşul bağlılık + eşit boy). Bölgeler düzensizleşti
## ama bulmacalar çözülemez oldu: **rastgele bağlı, eşit boylu bir
## dokuz-bölge bölüntüsü geçerli bir jigsaw sudoku kabul ETMEK ZORUNDA
## DEĞİLDİR.** Ölçüldü: tohumların ancak yarısı çözülebiliyordu ve
## `uret()` bulmaca başına 25 saniyeyi aştı (kısıtlı yolda 465 ms).
##
## ÜÇÜNCÜ KUSUR (nadir ama BİRİNCİNİN AYNISI): çözülebilirlik yapı
## değişmezine çevrildi (aşağıda), ama kısıt sert olduğu için 40 tohumun
## 2'sinde HİÇBİR takas tutmadı ve o tohumlar düzenli kutu olarak çıktı —
## yani birinci kusur seyrelmiş hâliyle geri geldi.
##
## ŞİMDİKİ YOL — ÇÖZÜLEBİLİRLİK YAPI DEĞİŞMEZİ + KUTU DÜZENİ YASAK.
## 1. Aramasız bir klasik sudoku çözümü kurulur (`_temel_cozum`: bilinen
##    kalıp + geçerliliği koruyan permütasyonlar, mikrosaniyeler).
## 2. Düzenli kutular o çözüm için geçerli bölgelerdir; oradan başlanır.
## 3. Bölgeler iki adımlı hücre geçişiyle karıştırılır. Bir geçiş ancak
##    ŞU ÜÇÜ birden sağlanırsa kabul edilir: iki bölge de BAĞLI · iki
##    bölge de n hücre · iki bölgede de RAKAM TEKRARI YOK. Üçüncü koşul
##    temel çözümü sonuna kadar geçerli tutar, yani üretilen her
##    bölüntünün en az bir çözümü OLDUĞU KANITLIDIR.
## 4. **Sonuç düzenli kutu düzenine EŞİTSE kabul edilmez**: taze
##    rastgelelikle yeniden karıştırılır. Altı turda da kutu çıkarsa bu
##    bir kusurdur ve SESSİZ GEÇMEZ (`push_error`).
##
## Yedek yol YOKTUR. "Sessizce klasiğe düşmek" artık ne mümkün ne de sessiz.
static func _jigsaw_bolgeler(n: int, rng: RandomNumberGenerator) -> Dictionary:
	var kb := 3 if n % 3 == 0 else 0
	if kb == 0:
		# jigsaw yalnız n=9 için kullanılıyor; başka kenar gelirse düzenli
		# kutuya düşmek yerine SATIR bölgeleri verilir (hâlâ geçerli).
		var sat: Array = []
		for s0 in n:
			var g := PackedInt32Array()
			for t0 in n:
				g.append(s0 * n + t0)
			sat.append(g)
		return {"bolgeler": sat, "cozum": PackedInt32Array()}

	var son_bolge := PackedInt32Array()
	var son_cozum := PackedInt32Array()
	for tur in 6:
		var cozum := _temel_cozum(n, rng)
		var bolge := _jigsaw_karistir(n, rng, cozum, kb)
		son_bolge = bolge
		son_cozum = cozum
		if not _hepsi_kutu(bolge, n, kb):
			return {"bolgeler": _bolgelere_ayir(bolge, n), "cozum": cozum}
	# Buraya düşmek bir KUSURDUR: altı turda da hiçbir takas tutmamış
	# demektir. Sessizce klasik sudoku sevk etmektense gürültü çıkar.
	push_error("jigsaw: altı turda da düzenli kutu düzeni çıktı — " +
			"bölge karıştırıcı çalışmıyor")
	return {"bolgeler": _bolgelere_ayir(son_bolge, n), "cozum": son_cozum}


## Düzenli kutulardan başlayıp iki adımlı hücre geçişiyle karıştırır.
## Döndürür: hücre → bölge indeksi.
static func _jigsaw_karistir(n: int, rng: RandomNumberGenerator,
		cozum: PackedInt32Array, kb: int) -> PackedInt32Array:
	var bolge := PackedInt32Array()
	bolge.resize(n * n)
	for s in n:
		for t in n:
			bolge[s * n + t] = (s / kb) * (n / kb) + (t / kb)
	# Bölge başına RAKAM MASKESİ. Değişmez: her bölgede her rakam en çok
	# bir kez. Maske sayesinde "bu geçiş temel çözümü bozar mı" sorusu
	# O(1) — ilk yazımda her aday için n*n hücre taranıyordu ve kural
	# kurma 390 ms sürüyordu (yükleme anında kabul edilemez; şimdi ~75 ms).
	var maske := PackedInt32Array()
	maske.resize(n)
	for i in n * n:
		maske[bolge[i]] |= 1 << (cozum[i] - 1)

	var hedef := n * n * JIGSAW_TAKAS_KAT
	var basarili := 0
	var deneme := n * n * 400
	while deneme > 0 and basarili < hedef:
		deneme -= 1
		# ── 1. ADIM: A'dan bir hücre B'ye geçer ──────────────────────────
		# ⚠ İKİ KOMŞU HÜCREYİ DOĞRUDAN TAKAS ETMEK HER ZAMAN BAŞARISIZDIR
		# ve bu ölçüldü (0/243 takas tuttu). Sebep: B'den gelen hücrenin
		# A içindeki TEK komşusu, aynı anda A'dan çıkan hücredir; takas
		# bittiğinde yeni hücre A'ya hiçbir yerden bağlı olmaz. Geçiş bu
		# yüzden iki adımlı ve araya bağlılık denetimi giriyor.
		var h := rng.randi_range(0, n * n - 1)
		var a := bolge[h]
		var b := -1
		for d in KOMSU:
			var s2 := h / n + int(d[0])
			var t2 := h % n + int(d[1])
			if s2 < 0 or s2 >= n or t2 < 0 or t2 >= n:
				continue
			var kb2 := bolge[s2 * n + t2]
			if kb2 != a:
				b = kb2
				break
		if b < 0:
			continue
		var dh := 1 << (cozum[h] - 1)
		var b_vardi := (maske[b] & dh) != 0
		bolge[h] = b
		if not _bagli(bolge, a, n):
			bolge[h] = a
			continue
		var maske_a := maske[a] & ~dh      # A artık dh'yi kaybetti
		# ── 2. ADIM: B'den bir hücre A'ya geçer (boylar eşitlenir) ───────
		# Rakam koşulu maskeden okunur:
		#  · c'nin rakamı A'da (h çıktıktan sonra) BULUNMAMALI,
		#  · h'nin rakamı B'de zaten varsa, B'den çıkacak hücre tam olarak
		#    o rakamı taşımalı — yoksa B'de tekrar kalır.
		var adaylar: Array = []
		for c in n * n:
			if c == h or bolge[c] != b:
				continue
			var dc := 1 << (cozum[c] - 1)
			if (maske_a & dc) != 0:
				continue
			if b_vardi and dc != dh:
				continue
			for d2 in KOMSU:
				var s3 := c / n + int(d2[0])
				var t3 := c % n + int(d2[1])
				if s3 < 0 or s3 >= n or t3 < 0 or t3 >= n:
					continue
				if bolge[s3 * n + t3] == a:
					adaylar.append(c)
					break
		if adaylar.is_empty():
			bolge[h] = a
			continue
		var sec: int = adaylar[rng.randi_range(0, adaylar.size() - 1)]
		var dc2 := 1 << (cozum[sec] - 1)
		bolge[sec] = a
		if _bagli(bolge, a, n) and _bagli(bolge, b, n):
			maske[a] = maske_a | dc2
			maske[b] = (maske[b] | dh) if b_vardi else ((maske[b] | dh) & ~dc2)
			basarili += 1
		else:
			bolge[sec] = b
			bolge[h] = a
	return bolge


## Bölüntü DÜZENLİ KUTU düzeninin aynısı mı? Öyleyse bu bir jigsaw değildir.
static func _hepsi_kutu(bolge: PackedInt32Array, n: int, kb: int) -> bool:
	for s in n:
		for t in n:
			var kutu := (s / kb) * (n / kb) + (t / kb)
			# Bölge indeksleri yeniden numaralanmış olabilir; kutu
			# düzeninde AYNI kutudaki her hücre aynı bölgede olmalı ve
			# farklı kutudakiler farklı bölgede. İlk hücreyle karşılaştır.
			var ilk := (s / kb * kb) * n + (t / kb * kb)
			if bolge[s * n + t] != bolge[ilk]:
				return false
	return true


static func _bolgelere_ayir(bolge: PackedInt32Array, n: int) -> Array:
	var kova: Array = []
	for b in n:
		kova.append([])
	for i in n * n:
		# ⚠ `(out[i] as PackedInt32Array).append(x)` YAZMAZ — değer tipi,
		# `as` geçici kopya üretir. Birinci kusurun kök sebebi buydu.
		(kova[bolge[i]] as Array).append(i)
	var out: Array = []
	for b2 in n:
		out.append(PackedInt32Array(kova[b2]))
	return out


## Bir bölgenin hücreleri ortogonal olarak BAĞLI mı? Geçiş denetimi.
static func _bagli(bolge: PackedInt32Array, idx: int, n: int) -> bool:
	var bas := -1
	var say := 0
	for i in n * n:
		if bolge[i] == idx:
			say += 1
			if bas < 0:
				bas = i
	if bas < 0:
		return false
	var gorulen := {}
	var yigin: Array = [bas]
	gorulen[bas] = true
	while not yigin.is_empty():
		var h: int = yigin.pop_back()
		for d in KOMSU:
			var s := h / n + int(d[0])
			var t := h % n + int(d[1])
			if s < 0 or s >= n or t < 0 or t >= n:
				continue
			var k := s * n + t
			if bolge[k] == idx and not gorulen.has(k):
				gorulen[k] = true
				yigin.append(k)
	return gorulen.size() == say


## ARAMASIZ KLASİK SUDOKU ÇÖZÜMÜ — jigsaw bölgelerinin çözülebilirlik çapası.
## Bilinen kalıp `(3*(r%3) + r/3 + c) % n` geçerli bir sudokudur; üstüne
## geçerliliği KORUYAN permütasyonlar uygulanır (rakamlar · bant içi satır ·
## bantlar · yığın içi sütun · yığınlar). Geri izleme yok, bütçe yok,
## başarısızlık yok.
static func _temel_cozum(n: int, rng: RandomNumberGenerator) -> PackedInt32Array:
	var kb := 3
	var bant := n / kb
	var rakam: Array = []
	for i in n:
		rakam.append(i + 1)
	_karistir(rakam, rng)
	var bant_sira: Array = []
	for i in bant:
		bant_sira.append(i)
	_karistir(bant_sira, rng)
	var yeni_satir: Array = []
	for b in bant_sira:
		var ic: Array = []
		for j in kb:
			ic.append(int(b) * kb + j)
		_karistir(ic, rng)
		for x in ic:
			yeni_satir.append(x)
	var yigin_sira: Array = []
	for i in bant:
		yigin_sira.append(i)
	_karistir(yigin_sira, rng)
	var yeni_sutun: Array = []
	for y in yigin_sira:
		var ic2: Array = []
		for j2 in kb:
			ic2.append(int(y) * kb + j2)
		_karistir(ic2, rng)
		for x2 in ic2:
			yeni_sutun.append(x2)

	var out := PackedInt32Array()
	out.resize(n * n)
	for r in n:
		for c in n:
			var kr: int = yeni_satir[r]
			var kc: int = yeni_sutun[c]
			var temel: int = (kb * (kr % kb) + kr / kb + kc) % n
			out[r * n + c] = rakam[temel]
	return out


## PackedInt32Array için ayrı karıştırıcı: GDScript'te `Array` imzası
## PackedInt32Array kabul etmez, ve `for x in Array` gövdede TİPSİZ değişken
## üretir — `var y := x` satırı derlenmez. Paketli dizi `int` verir.
static func _karistir_pi(a: PackedInt32Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := a[i]
		a[i] = a[j]
		a[j] = tmp


static func _karistir(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = a[i]
		a[i] = a[j]
		a[j] = tmp
