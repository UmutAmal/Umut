class_name SudokuKural
extends RefCounted
## SUDOKU KURAL MODELİ — on iki varyantın TEK veri yapısı.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN TEK MODEL
## ═══════════════════════════════════════════════════════════════════════════
## Her varyant için ayrı çözücü yazmak bu depoda iki kez cezalandırılmış bir
## desendir: kopya kod kendi içinde tutarlı kalır ve AYRIŞIR (bkz.
## card-royale'in iki `ccg_view.gd` kopyası). Burada varyant bir ALGORİTMA
## değil, bir VERİ: hangi hücre kümeleri "1..N'i bir kez içermeli" ve üstüne
## hangi ek kısıtlar var.
##
## Böylece tek çözücü, tek üretici, tek tek-çözüm kanıtı on iki varyantı da
## kapsar — ve yeni varyant eklemek kod değil veri yazmak olur.
##
## ═══════════════════════════════════════════════════════════════════════════
## ADAY MASKESİ — neden bit maskesi
## ═══════════════════════════════════════════════════════════════════════════
## Hücre adayları `int` bit maskesinde tutulur (1 → bit 0, 2 → bit 1 …).
## 16×16 varyantı 16 değer ister; 32-bit tamsayı rahatça yeter. Küme işlemleri
## (kesişim, çıkarma, sayma) tek komut olur — 9×9'da 81 hücre × her eleme
## adımı, 16×16'da 256 hücre; dizi tabanlı küme burada ölçülebilir biçimde
## yavaştır ve üretici bu döngüyü binlerce kez koşar.
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ EK KISITLAR DİZİNLENMEK ZORUNDA (ÖLÇÜLDÜ, 2026-11-12)
## ═══════════════════════════════════════════════════════════════════════════
## İlk yazımda `aday_mi()` ek kısıtları DÜZ LİSTE üzerinde arıyordu: her
## (hücre, değer) çifti için ~27 kafesin hepsi, ~100 ardışık çiftinin hepsi,
## tüm termo yolları taranıyordu. Maliyet:
##     ardışık · adaylar() başına ≈ 81 × 9 × 4 × 100 ≈ 290 000 işlem
##     üretici bir bulmaca için adaylar()'ı binlerce kez çağırır
## Sonuç: üretim ÖLÇÜLDÜ, on beş dakikada bitmedi (12 varyantlık sonda
## zaman aşımına düştü). Hiçbir kural yanlış değildi — yalnız erişim deseni
## yanlıştı.
##
## Şimdi `ek_dizinle()` hücre başına doğrudan erişim kuruyor:
##     hücre → kafes indeksi (tek)        · hücre → termo yol/konum listesi
##     ardışık çiftleri → sözlük anahtarı (O(1) sorgu)
## Ayrıca çözücü artık `aday_mi()` değil `ek_uyar()` çağırıyor: grup ve parite
## denetimi aday MASKESİNDE toplu yapıldığı için `aday_mi()` içinde yeniden
## yapılması saf tekrardı (adaylar() başına ≈ 20 000 gereksiz işlem).

## 4-komşuluk yönleri. ⚠ SINIF DÜZEYİNDE SABİT: işlev içinde yazılan bir
## dizi literali HER ÇAĞRIDA yeniden ayrılır. `komsu_maske` aday hesabında
## hücre başına çağrılıyor, yani 9×9'da `adaylar()` başına 81 ayırma —
## ölçülebilir ve tamamen gereksiz bir maliyet.
const KOMSU := [[-1, 0], [1, 0], [0, -1], [0, 1]]

## Izgara kenarı (6 · 9 · 16)
var n: int = 9
## Hücre sayısı = n*n
var hucre_sayisi: int = 81

## "Bu kümedeki hücreler 1..n değerlerini BİRER KEZ içerir" kümeleri.
## Satırlar, sütunlar, kutular/jigsaw bölgeleri, köşegenler, hiper bölgeler,
## merkez-nokta bölgesi — hepsi aynı listeye girer.
var gruplar: Array = []

## BÖLGE gruplarının aralığı [bas, son) — kutular ya da jigsaw bölgeleri.
## Satır ve sütun da birer gruptur; çizim kalın çizgiyi yalnız BÖLGE
## sınırlarına atmak zorunda, yoksa her hücre kalın çerçeveli çıkar.
## Köşegen/hiper/merkez gibi EK bölgeler de bu aralığın DIŞINDA kalır:
## onlar sınır değil, boyanan alanlardır.
## ARAMASIZ BİLİNEN BİR ÇÖZÜM — yalnız jigsaw doldurur.
## Jigsaw bölgeleri, bu çözümün her bölgede dokuz FARKLI rakam bırakması
## koşuluyla karıştırılır; yani bölüntünün en az bir çözümü OLDUĞU
## KANITLIDIR. Üretici, kendi rastgele araması bütçeyi aşarsa buna düşer
## ve tohum boşa gitmez (bkz. `uretici.gd` künyesi).
var temel_cozum := PackedInt32Array()

var bolge_bas: int = 0
var bolge_son: int = 0

## Hücre → o hücreyi içeren grupların indeksleri. Aday hesabı her hücrede
## TÜM grupları taramasın diye kurulur (9×9'da 27 grup var, hücre başına 3).
var hucre_gruplari: Array = []

# ── EK KISITLAR — varyanta göre doldurulur, boşsa yok sayılır ─────────────

## KILLER kafesleri: [{"hucreler": PackedInt32Array, "toplam": int}]
## Kafes içinde değerler TEKRAR ETMEZ (standart killer kuralı).
var kafesler: Array = []

## SANDVİÇ ipuçları: satır/sütun indeksi → 1 ile n arasındaki hücrelerin
## toplamı. -1 = ipucu yok.
var sandvic_satir: PackedInt32Array = PackedInt32Array()
var sandvic_sutun: PackedInt32Array = PackedInt32Array()

## ÇİFT-TEK işaretleri: hücre → 0 yok · 1 ÇİFT olmalı · 2 TEK olmalı
var cift_tek: PackedInt32Array = PackedInt32Array()

## ARDIŞIK: işaretli komşu çiftleri [a, b] — değerleri 1 fark etmeli.
## ⚠ STANDART KURAL ÇİFT YÖNLÜDÜR: işaretlenmemiş komşu çiftler ardışık
## OLMAMALIDIR. Tek yönlü uygulamak bulmacayı çözülemez hâle getirmez ama
## tek-çözümlülüğü bozar — ipucu bilgisi yarıya iner.
var ardisik: Array = []
var ardisik_acik: bool = false

## TERMOMETRE yolları: her yol hücre dizisi; değerler yol boyunca KESİN artar.
var termolar: Array = []

# ── DİZİNLER (ek_dizinle() kurar) ─────────────────────────────────────────
var _kafes_of: PackedInt32Array = PackedInt32Array()   ## hücre → kafes, -1 yok
var _termo_of: Array = []                              ## hücre → [[yol, konum]]
var _ardisik_kume: Dictionary = {}                     ## a*hucre+b → true
var _parite_maske: PackedInt32Array = PackedInt32Array()  ## hücre → izinli bitler


## ── KURUCU ───────────────────────────────────────────────────────────────
func _init(kenar: int = 9) -> void:
	n = kenar
	hucre_sayisi = n * n
	cift_tek = PackedInt32Array()
	cift_tek.resize(hucre_sayisi)
	sandvic_satir = PackedInt32Array()
	sandvic_satir.resize(n)
	sandvic_sutun = PackedInt32Array()
	sandvic_sutun.resize(n)
	for i in n:
		sandvic_satir[i] = -1
		sandvic_sutun[i] = -1
	ek_dizinle()


## Grup listesi bittikten SONRA çağrılır: hücre → grup dizinini kurar.
func dizinle() -> void:
	hucre_gruplari = []
	hucre_gruplari.resize(hucre_sayisi)
	for i in hucre_sayisi:
		hucre_gruplari[i] = PackedInt32Array()
	for gi in gruplar.size():
		for h in gruplar[gi]:
			var d: PackedInt32Array = hucre_gruplari[h]
			d.append(gi)
			hucre_gruplari[h] = d


## Ek kısıtlar yazıldıktan SONRA çağrılır. Çağrılmazsa kısıtlar DOĞRU ama
## erişim YAVAŞ olur; `ek_kisit()` sonunda çağrılır ve kanıt testi
## dizinlerin kısıt listesiyle tutarlı olduğunu da sınar.
func ek_dizinle() -> void:
	_kafes_of = PackedInt32Array()
	_kafes_of.resize(hucre_sayisi)
	_kafes_of.fill(-1)
	for ki in kafesler.size():
		for h in kafesler[ki]["hucreler"]:
			_kafes_of[h] = ki
	_termo_of = []
	_termo_of.resize(hucre_sayisi)
	for i in hucre_sayisi:
		_termo_of[i] = []
	for ti in termolar.size():
		var yol: PackedInt32Array = termolar[ti]
		for p in yol.size():
			(_termo_of[yol[p]] as Array).append([ti, p])
	_ardisik_kume = {}
	for ci in ardisik:
		_ardisik_kume[int(ci[0]) * hucre_sayisi + int(ci[1])] = true
		_ardisik_kume[int(ci[1]) * hucre_sayisi + int(ci[0])] = true
	_parite_maske = PackedInt32Array()
	_parite_maske.resize(hucre_sayisi)
	var tam := tam_maske()
	for i2 in hucre_sayisi:
		var ct := cift_tek[i2]
		if ct == 0:
			_parite_maske[i2] = tam
			continue
		var m: int = 0
		for d in range(1, n + 1):
			if (ct == 1 and d % 2 == 0) or (ct == 2 and d % 2 != 0):
				m |= 1 << (d - 1)
		_parite_maske[i2] = m


## `h` hücresinin bölge indeksi (bolge_bas..bolge_son), yoksa -1.
func bolge_of(h: int) -> int:
	for gi in hucre_gruplari[h]:
		if gi >= bolge_bas and gi < bolge_son:
			return gi
	return -1


## İki komşu hücre AYNI bölgede mi — kalın çizgi kararı.
func ayni_bolge(a: int, b: int) -> bool:
	var ba := bolge_of(a)
	return ba >= 0 and ba == bolge_of(b)


## Hücrenin parite maskesi (ÇİFT/TEK işareti). İşaret yoksa tüm değerler.
func parite_maske(hucre: int) -> int:
	return _parite_maske[hucre] if _parite_maske.size() == hucre_sayisi else tam_maske()


## Tüm değerlerin maskesi (1..n hepsi açık).
func tam_maske() -> int:
	return (1 << n) - 1


## Bu kuralda grup dışı YEREL kısıt var mı? (aday maskesi tazelenmek zorunda)
func ek_kisit_var() -> bool:
	return not kafesler.is_empty() or ardisik_acik or not termolar.is_empty()


## Kafes var mı — DEĞER BAŞINA denetim gerektiren tek kısıt budur.
func kafes_var() -> bool:
	return not kafesler.is_empty()


## ── DEĞERDEN BAĞIMSIZ MASKELER ───────────────────────────────────────────
## Ardışık ve termometre kısıtları YEREL ve DEĞER BAŞINA SORGULANMAYA GEREK
## DUYMAYAN kısıtlardır: komşu/konum bilgisinden doğrudan bir izin maskesi
## çıkar. Önce değer başına `ek_uyar` çağrılıyordu — adaylar() başına
## 81 × 9 × 4 ≈ 2900 sorgu. ÖLÇÜLDÜ: `ardisik` üretimi bu yüzden dakikalar
## sürüyordu (sonda 2026-11-12, on dakikada bitmedi). Maske biçiminde aynı
## iş hücre başına 4 işlemdir — dokuz kat az.

## ARDIŞIK: işaretli komşuyla değer 1 fark ETMELİ, işaretsiz komşuyla
## ETMEMELİ. İki kural da maskeye çevrilir.
func komsu_maske(tahta: PackedInt32Array, hucre: int) -> int:
	if not ardisik_acik:
		return tam_maske()
	var izin := tam_maske()
	var sat := hucre / n
	var sut := hucre % n
	for d in KOMSU:
		var s2: int = sat + int(d[0])
		var t2: int = sut + int(d[1])
		if s2 < 0 or s2 >= n or t2 < 0 or t2 >= n:
			continue
		var komsu: int = s2 * n + t2
		var v: int = tahta[komsu]
		if v == 0:
			continue
		var yakin: int = 0
		if v > 1:
			yakin |= 1 << (v - 2)
		if v < n:
			yakin |= 1 << v
		if _ardisik_kume.has(hucre * hucre_sayisi + komsu):
			izin &= yakin            # ardışık OLMAK zorunda
		else:
			izin &= ~yakin           # ardışık OLMAMAK zorunda
		if izin == 0:
			return 0
	return izin


## TERMOMETRE: yol boyunca kesin artış. Komşu hücrelerin değerleri ve
## hücrenin yoldaki konumu bir değer BANDI verir.
func termo_maske(tahta: PackedInt32Array, hucre: int) -> int:
	var liste: Array = _termo_of[hucre] if _termo_of.size() == hucre_sayisi else []
	if liste.is_empty():
		return tam_maske()
	var alt := 1
	var ust := n
	for par in liste:
		var yol: PackedInt32Array = termolar[int(par[0])]
		var idx: int = int(par[1])
		# konumdan gelen taban/tavan: baştan idx adım sonra en az idx+1
		alt = maxi(alt, idx + 1)
		ust = mini(ust, n - (yol.size() - 1 - idx))
		if idx > 0:
			var sol: int = tahta[yol[idx - 1]]
			if sol != 0:
				alt = maxi(alt, sol + 1)
		if idx < yol.size() - 1:
			var sag: int = tahta[yol[idx + 1]]
			if sag != 0:
				ust = mini(ust, sag - 1)
	if alt > ust:
		return 0
	var m: int = 0
	for d2 in range(alt, ust + 1):
		m |= 1 << (d2 - 1)
	return m


## YALNIZ KAFES — değer başına denetlenmek zorunda olan tek kısıt.
func kafes_uyar(tahta: PackedInt32Array, hucre: int, deger: int) -> bool:
	var ki := _kafes_of[hucre]
	if ki < 0:
		return true
	var hc: PackedInt32Array = kafesler[ki]["hucreler"]
	var toplam: int = deger
	var bos: int = 0
	var gorulen: int = 1 << (deger - 1)
	for h in hc:
		if h == hucre:
			continue
		var v: int = tahta[h]
		if v == 0:
			bos += 1
		elif v == deger:
			return false
		else:
			toplam += v
			gorulen |= 1 << (v - 1)
	var hedef: int = int(kafesler[ki]["toplam"])
	if toplam > hedef:
		return false
	# ⚠ DİZİ AYIRMADAN: bu işlev `adaylar()` başına ~2900 kez çağrılıyor
	# (81 hücre × 9 değer × kafes taraması). İçinde bir PackedInt32Array
	# ayırmak ölçülen maliyetin TAMAMIYDI — killer üretimi 1000 düğümde
	# 1,1 saniye sürüyordu, yani düğüm başına 1,1 ms. Arama değil, ayırma.
	# Kullanılmamış en küçük/en büyük `bos` değer doğrudan bit taramasıyla
	# toplanır.
	var asgari: int = 0
	var azami: int = 0
	if bos > 0:
		var alinan: int = 0
		var d4: int = 1
		while alinan < bos and d4 <= n:
			if not (gorulen & (1 << (d4 - 1))):
				asgari += d4
				alinan += 1
			d4 += 1
		if alinan < bos:
			return false           # kafeste yetecek kadar farklı değer yok
		alinan = 0
		var d5: int = n
		while alinan < bos and d5 >= 1:
			if not (gorulen & (1 << (d5 - 1))):
				azami += d5
				alinan += 1
			d5 -= 1
	if toplam + asgari > hedef:
		return false
	if toplam + azami < hedef:
		return false
	return true


## YALNIZ EK KISITLAR — grup ve parite denetimi YAPMAZ.
## Çözücü bunu çağırır: grup kısıtı aday maskesinde toplu, parite
## `parite_maske()` ile uygulanır; burada tekrarlamak saf israftır.
func ek_uyar(tahta: PackedInt32Array, hucre: int, deger: int) -> bool:
	if not kafes_uyar(tahta, hucre, deger):
		return false
	var bit: int = 1 << (deger - 1)
	if not (komsu_maske(tahta, hucre) & bit):
		return false
	if not (termo_maske(tahta, hucre) & bit):
		return false
	return true


## Bir hücreye bir değer konabilir mi? TÜM yerel kısıtlar (grup + parite + ek).
## Arayüz ve testler bunu kullanır; çözücü hız için `ek_uyar()` kullanır.
## Killer toplamı ve sandviç gibi TOPLAM kısıtları tahta DOLDUĞUNDA
## `gecerli_mi()` ile kesinleşir.
func aday_mi(tahta: PackedInt32Array, hucre: int, deger: int) -> bool:
	var ct := cift_tek[hucre]
	if ct == 1 and deger % 2 != 0:
		return false
	if ct == 2 and deger % 2 == 0:
		return false
	for gi in hucre_gruplari[hucre]:
		for h in gruplar[gi]:
			if h != hucre and tahta[h] == deger:
				return false
	return ek_uyar(tahta, hucre, deger)


## ARDIŞIK KURALI ÇİFT YÖNLÜ (künyesi `ardisik` alanında).
func _ardisik_uyar(tahta: PackedInt32Array, hucre: int, deger: int) -> bool:
	var sat := hucre / n
	var sut := hucre % n
	for d in KOMSU:
		var s2: int = sat + int(d[0])
		var t2: int = sut + int(d[1])
		if s2 < 0 or s2 >= n or t2 < 0 or t2 >= n:
			continue
		var komsu: int = s2 * n + t2
		var v: int = tahta[komsu]
		if v == 0:
			continue
		var isaretli: bool = _ardisik_kume.has(hucre * hucre_sayisi + komsu)
		var fark := absi(v - deger)
		if isaretli and fark != 1:
			return false
		if not isaretli and fark == 1:
			return false
	return true


## DOLU bir tahtanın bütün kısıtları sağlayıp sağlamadığı — üretici ve kanıt
## aracı bunu son söz olarak kullanır. Aday elemesi ucuz olsun diye bazı
## kısıtları atlar; bu işlev HİÇBİRİNİ atlamaz ve DİZİN KULLANMAZ: kısıt
## listelerinin kendisini okur, böylece bozuk bir dizin burada saklanamaz.
func gecerli_mi(tahta: PackedInt32Array) -> bool:
	for g in gruplar:
		var gorulen: int = 0
		for h in g:
			var v: int = tahta[h]
			if v < 1 or v > n:
				return false
			var bit: int = 1 << (v - 1)
			if gorulen & bit:
				return false
			gorulen |= bit
	for i in hucre_sayisi:
		var ct := cift_tek[i]
		if ct == 1 and tahta[i] % 2 != 0:
			return false
		if ct == 2 and tahta[i] % 2 == 0:
			return false
	for k in kafesler:
		var toplam: int = 0
		var gor: int = 0
		for h in k["hucreler"]:
			var v2: int = tahta[h]
			toplam += v2
			var b2: int = 1 << (v2 - 1)
			if gor & b2:
				return false
			gor |= b2
		if toplam != int(k["toplam"]):
			return false
	if ardisik_acik:
		# ⚠ Dizin yerine LİSTEYİ oku: dizin bayatsa kanıt testi görmeli.
		for s in n:
			for t in n:
				var h2 := s * n + t
				if t + 1 < n and not _cift_uyar(tahta, h2, h2 + 1):
					return false
				if s + 1 < n and not _cift_uyar(tahta, h2, h2 + n):
					return false
	for yol in termolar:
		for i3 in range(1, yol.size()):
			if tahta[yol[i3]] <= tahta[yol[i3 - 1]]:
				return false
	for s2 in n:
		if sandvic_satir[s2] >= 0:
			var dizi := PackedInt32Array()
			for t2 in n:
				dizi.append(tahta[s2 * n + t2])
			if _sandvic_topla(dizi) != sandvic_satir[s2]:
				return false
	for t3 in n:
		if sandvic_sutun[t3] >= 0:
			var dizi2 := PackedInt32Array()
			for s3 in n:
				dizi2.append(tahta[s3 * n + t3])
			if _sandvic_topla(dizi2) != sandvic_sutun[t3]:
				return false
	return true


## İki komşunun ardışık kuralına uyup uymadığı — LİSTEDEN okur.
func _cift_uyar(tahta: PackedInt32Array, a: int, b: int) -> bool:
	var isaretli := false
	for ci in ardisik:
		if (int(ci[0]) == a and int(ci[1]) == b) or (int(ci[0]) == b and int(ci[1]) == a):
			isaretli = true
			break
	var fark := absi(tahta[a] - tahta[b])
	if isaretli:
		return fark == 1
	return fark != 1


## SANDVİÇ: 1 ile n arasında kalan hücrelerin toplamı (ikisi dışarıda).
static func _sandvic_topla(dizi: PackedInt32Array) -> int:
	var a := -1
	var b := -1
	for i in dizi.size():
		if dizi[i] == 1:
			a = i
		elif dizi[i] == dizi.size():
			b = i
	if a < 0 or b < 0:
		return -1
	var lo: int = mini(a, b)
	var hi: int = maxi(a, b)
	var t: int = 0
	for i2 in range(lo + 1, hi):
		t += dizi[i2]
	return t


## Sandviç ipucu kısmi tahtada elenebilir mi? HAYIR — 1 ve n'in yeri
## bilinmeden toplam hesaplanamaz. Bu yüzden sandviç yalnız `gecerli_mi`de
## denetlenir (bkz. cozucu.gd `_geri_izle` tahta-dolu dalı).
func sandvicli_mi() -> bool:
	for v in sandvic_satir:
		if v >= 0:
			return true
	for v in sandvic_sutun:
		if v >= 0:
			return true
	return false
