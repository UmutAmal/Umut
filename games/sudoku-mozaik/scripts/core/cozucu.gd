class_name SudokuCozucu
extends RefCounted
## ÇÖZÜCÜ — hem çözer, hem KAÇ çözüm olduğunu sayar, hem ZORLUK derecelendirir.
##
## ═══════════════════════════════════════════════════════════════════════════
## ÜÇ İŞ TEK SINIFTA, ÇÜNKÜ ÜÇÜ DE AYNI ÇIKARIM MOTORUNU KULLANIR
## ═══════════════════════════════════════════════════════════════════════════
## · `coz()`      — geri izlemeli, çözüm SAYAR (üretici tek-çözüm için kullanır)
## · `derece()`   — yalnız insan tekniğiyle çözülüyor mu, hangi teknikle
## · `tam_coz()`  — boş tahtadan rastgele TAM çözüm (üreticinin ilk adımı)
##
## Zorluk, "kaç ipucu var" ile ÖLÇÜLMEZ. Bu yaygın ve yanlış bir vekildir:
## 24 ipuçlu bir tahta kolay, 30 ipuçlu başka bir tahta uzman olabilir.
## Ölçülen şey ÇÖZÜM YOLUDUR — bulmacayı bitirmek için gereken en zor teknik:
##     kolay = yalnız TEK ADAY · orta = GİZLİ TEK gerekti
##     zor   = ÇIPLAK ÇİFT gerekti · uzman = bunlar yetmedi
## Bu, deponun "ölçemediğini iddia etme" kuralının bulmaca karşılığı.
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ ADAY MASKESİ ARTIRIMLI GÜNCELLENİR (ÖLÇÜLDÜ, 2026-11-12)
## ═══════════════════════════════════════════════════════════════════════════
## İlk yazımda arama ağacının HER düğümünde `adaylar()` sıfırdan hesaplanıyordu
## (9×9'da ≈ 27 grup × 9 hücre + 81 hücre × 3 grup ≈ 500 işlem). Üretici bir
## bulmaca için `coz()`'u ~81 kez, `coz()` da düğüm başına bir kez çağırıyor;
## maliyet çarpılıyor.
##
## Grup kısıtı ARTIRIMLI tutulabilir ve sonuç BİREBİR AYNIDIR: `h` hücresine
## `d` yazıldığında, yalnız `h`'nin gruplarındaki hücrelerden `d` biti silinir.
## Kayıp yok, çünkü maske tanımı tam olarak bu: `tam & ~(grupların kullandığı)`.
##
## Ek kısıtlı varyantlar (killer, ardışık, termo) artırımlı YAPILAMAZ: uzak bir
## hücre dolduğunda bir kafesin toplam sınırı değişir, yani bu kısıtlar YEREL
## değildir. O varyantlarda tam hesap sürüyor — doğruluk hızdan önce gelir.

## Zorluk basamakları. ⚠ ÜÇÜNCÜ BASAMAK TEK TEKNİK DEĞİL, BİR KÜME:
## çıplak çift · gizli çift · işaretçi (kutu↔satır elemesi). Sebep ölçüldü:
## yalnız çıplak çift varken `hedef=zor` istenen tahtaların çoğu "orta"da
## kalıyordu (bkz. sonda çıktısı 2026-11-12) — çünkü çıplak çiftin GEREKLİ
## olduğu an nadirdir; bir sonraki silme bulmacayı doğrudan tahmine atıyordu.
## Basamak ne kadar seyrekse etiket o kadar yalan söyler: "zor" diye bir
## basamak sunup hiç üretememek, basamağı olmamasından kötüdür.
enum Teknik { TEK_ADAY, GIZLI_TEK, ILERI, TAHMIN }

const DERECE_AD := ["kolay", "orta", "zor", "uzman"]
## Üçüncü basamakta hangi teknikler var — arayüz ipucu metni buradan okur.
const ILERI_TEKNIKLER := ["çıplak çift", "gizli çift", "işaretçi"]

var _k: SudokuKural
var _pahali: bool = false       ## grup dışı YEREL kısıt var mı (tam tazeleme şart)
var _maskeli: bool = false      ## ardışık/termo (maske biçiminde uygulanır)
var _kafesli: bool = false      ## killer kafesi (değer başına denetim)
var _dugum: int = 0             ## bu aramada gezilen düğüm
var _butce: int = 0             ## 0 = sınırsız
var _asildi: bool = false       ## bütçe doldu mu (sayı GÜVENİLMEZ)


## Kesişen grup çiftleri: [gi, gj, kesisim]. İŞARETÇİ tekniği bunları gezer.
## Bir kez kurulur, çünkü gruplar üretim boyunca değişmez.
var _kesisimler: Array = []


func _init(kural: SudokuKural) -> void:
	_k = kural
	_kesisim_kur()
	# ⚠ SANDVİÇ BURAYA GİRMEZ: sandviç YEREL bir kısıt değil, satır/sütun
	# dolduğunda anlam kazanan bir TOPLAM kısıtı. Aday elemede her (hücre,
	# değer) için denemek hem yanlış (1 ve n'in yeri bilinmiyor) hem pahalı.
	# Sandviç yalnız `gecerli_mi()` ile, tahta dolduğunda denetlenir.
	_pahali = kural.ek_kisit_var()
	_maskeli = kural.ardisik_acik or not kural.termolar.is_empty()
	_kafesli = kural.kafes_var()


## En az İKİ hücre paylaşan her yönlü grup çiftini listeler. Tek hücre
## paylaşan çiftler (ör. satır × sütun) işaretçi için bilgi taşımaz.
func _kesisim_kur() -> void:
	_kesisimler = []
	var n_g := _k.gruplar.size()
	for gi in n_g:
		var a: PackedInt32Array = _k.gruplar[gi]
		var kume := {}
		for h in a:
			kume[h] = true
		for gj in n_g:
			if gj == gi:
				continue
			var kesisim := PackedInt32Array()
			for h2 in _k.gruplar[gj]:
				if kume.has(h2):
					kesisim.append(h2)
			if kesisim.size() >= 2 and kesisim.size() < a.size():
				_kesisimler.append([gi, gj, kesisim])


## Her hücre için aday maskesi. Dolu hücrenin maskesi 0'dır. TAM hesap.
func adaylar(tahta: PackedInt32Array) -> PackedInt32Array:
	var tam := _k.tam_maske()
	# 1) grup başına KULLANILAN değer maskesi — her grup bir kez taranır
	var grup_kullanilan := PackedInt32Array()
	grup_kullanilan.resize(_k.gruplar.size())
	for gi in _k.gruplar.size():
		var m: int = 0
		for h in _k.gruplar[gi]:
			var v: int = tahta[h]
			if v > 0:
				m |= 1 << (v - 1)
		grup_kullanilan[gi] = m
	# 2) hücre maskesi = tam & ~(gruplarının birleşimi) & parite
	var cik := PackedInt32Array()
	cik.resize(_k.hucre_sayisi)
	for i in _k.hucre_sayisi:
		if tahta[i] != 0:
			cik[i] = 0
			continue
		var yasak: int = 0
		for gi2 in _k.hucre_gruplari[i]:
			yasak |= grup_kullanilan[gi2]
		var m2: int = tam & ~yasak & _k.parite_maske(i)
		# ARDIŞIK ve TERMO: maske olarak uygulanır — hücre başına sabit iş.
		if _maskeli and m2 != 0:
			m2 &= _k.komsu_maske(tahta, i) & _k.termo_maske(tahta, i)
		# KAFES: değer başına denetlenmek zorunda olan TEK kısıt.
		if _kafesli and m2 != 0:
			var m3: int = 0
			for d2 in range(1, _k.n + 1):
				if (m2 & (1 << (d2 - 1))) and _k.kafes_uyar(tahta, i, d2):
					m3 |= 1 << (d2 - 1)
			m2 = m3
		cik[i] = m2
	return cik


## ARTIRIMLI YAYILIM — `h`'ye `d` yazıldıktan sonra maskeyi günceller.
## Yalnız grup kısıtı için geçerlidir; `_pahali` iken ÇAĞRILMAZ.
func _yay(ad: PackedInt32Array, h: int, d: int) -> void:
	var bit: int = 1 << (d - 1)
	ad[h] = 0
	for gi in _k.hucre_gruplari[h]:
		for i in _k.gruplar[gi]:
			ad[i] &= ~bit


## Yerleştirme sonrası maskeyi tazele: ucuz yolda artırımlı, pahalı yolda tam.
func _tazele(t: PackedInt32Array, ad: PackedInt32Array, h: int, d: int) -> PackedInt32Array:
	if _pahali:
		return adaylar(t)
	_yay(ad, h, d)
	return ad


static func _bit_say(m: int) -> int:
	var c := 0
	while m != 0:
		m &= m - 1
		c += 1
	return c


static func _ilk_bit(m: int) -> int:
	var d := 1
	while m != 0:
		if m & 1:
			return d
		m >>= 1
		d += 1
	return 0


# ── İNSAN TEKNİKLERİ ─────────────────────────────────────────────────────
# Doldurma teknikleri doldurdukları HÜCREYİ döndürür (-1 = ilerleme yok);
# maske tazelemesi çağırana bırakılır, çünkü ucuz/pahalı yol seçimi orada.

## TEK ADAY — bir hücrenin tek adayı kaldıysa o değer oraya yazılır.
func _tek_aday(t: PackedInt32Array, ad: PackedInt32Array) -> int:
	for i in _k.hucre_sayisi:
		if t[i] == 0 and _bit_say(ad[i]) == 1:
			t[i] = _ilk_bit(ad[i])
			return i
	return -1


## GİZLİ TEK — bir grupta bir değerin tek olası hücresi varsa oraya yazılır.
func _gizli_tek(t: PackedInt32Array, ad: PackedInt32Array) -> int:
	for gi in _k.gruplar.size():
		var g: PackedInt32Array = _k.gruplar[gi]
		for d in range(1, _k.n + 1):
			var bit: int = 1 << (d - 1)
			var yer: int = -1
			var say: int = 0
			var zaten := false
			for h in g:
				if t[h] == d:
					zaten = true
					break
				if t[h] == 0 and (ad[h] & bit):
					yer = h
					say += 1
					if say > 1:
						break
			if zaten or say != 1:
				continue
			t[yer] = d
			return yer
	return -1


## ÇIPLAK ÇİFT — aynı grupta aynı iki adaya sahip iki hücre, o iki değeri
## gruptaki DİĞER hücrelerden eler. Eleme GERÇEKTEN uygulanır (yalnız
## "gerekti" denip geçilmez), yoksa derece döngüsü ilerlemez.
func _ciplak_cift(t: PackedInt32Array, ad: PackedInt32Array) -> bool:
	var elendi := false
	for gi in _k.gruplar.size():
		var g: PackedInt32Array = _k.gruplar[gi]
		for a in g.size():
			var ha: int = g[a]
			if t[ha] != 0 or _bit_say(ad[ha]) != 2:
				continue
			for b in range(a + 1, g.size()):
				var hb: int = g[b]
				if t[hb] != 0 or ad[hb] != ad[ha]:
					continue
				var cift: int = ad[ha]
				for h2 in g:
					if h2 == ha or h2 == hb or t[h2] != 0:
						continue
					if ad[h2] & cift:
						ad[h2] &= ~cift
						elendi = true
	return elendi


## GİZLİ ÇİFT — bir grupta iki değer YALNIZ aynı iki hücrede mümkünse, o iki
## hücre başka hiçbir değeri alamaz. (Çıplak çiftin aynadaki görüntüsü.)
func _gizli_cift(t: PackedInt32Array, ad: PackedInt32Array) -> bool:
	var elendi := false
	for gi in _k.gruplar.size():
		var g: PackedInt32Array = _k.gruplar[gi]
		# değer → o gruptaki olası hücrelerin konum maskesi
		var konum := PackedInt32Array()
		konum.resize(_k.n)
		for p in g.size():
			var h: int = g[p]
			if t[h] != 0:
				continue
			for d in range(1, _k.n + 1):
				if ad[h] & (1 << (d - 1)):
					konum[d - 1] |= 1 << p
		for d1 in range(1, _k.n + 1):
			if _bit_say(konum[d1 - 1]) != 2:
				continue
			for d2 in range(d1 + 1, _k.n + 1):
				if konum[d2 - 1] != konum[d1 - 1]:
					continue
				var ikili: int = (1 << (d1 - 1)) | (1 << (d2 - 1))
				for p2 in g.size():
					if not (konum[d1 - 1] & (1 << p2)):
						continue
					var h2: int = g[p2]
					if ad[h2] & ~ikili:
						ad[h2] &= ikili
						elendi = true
	return elendi


## İŞARETÇİ — kesişen iki grup. Bir değerin `gi` içindeki tüm olası hücreleri
## kesişimde kalıyorsa, o değer `gj`nin kesişim DIŞINDAKİ hücrelerinden
## elenir. Klasik "kutu→satır" (pointing) ve "satır→kutu" (box-line) elemesinin
## ikisini de tek kuralla kapsar; jigsaw ve hiper bölgelerde de çalışır,
## çünkü kural grup geometrisine değil KESİŞİME dayanır.
func _isaretci(t: PackedInt32Array, ad: PackedInt32Array) -> bool:
	var elendi := false
	for ucgen in _kesisimler:
		var gi: int = int(ucgen[0])
		var gj: int = int(ucgen[1])
		var kesisim: PackedInt32Array = ucgen[2]
		var k_kume := {}
		for h in kesisim:
			k_kume[h] = true
		for d in range(1, _k.n + 1):
			var bit: int = 1 << (d - 1)
			var disarida := false
			var icerde := false
			var yerlesmis := false
			for h2 in _k.gruplar[gi]:
				if t[h2] == d:
					yerlesmis = true
					break
				if t[h2] != 0 or not (ad[h2] & bit):
					continue
				if k_kume.has(h2):
					icerde = true
				else:
					disarida = true
					break
			if yerlesmis or disarida or not icerde:
				continue
			for h3 in _k.gruplar[gj]:
				if k_kume.has(h3) or t[h3] != 0:
					continue
				if ad[h3] & bit:
					ad[h3] &= ~bit
					elendi = true
	return elendi


## İnsan tekniğiyle çözülebilir mi, ve en zor hangi teknik gerekti?
## Döndürür: {"cozuldu": bool, "derece": 0..3}
func derece(baslangic: PackedInt32Array) -> Dictionary:
	var t := baslangic.duplicate()
	var ad := adaylar(t)
	var bos := 0
	for i0 in _k.hucre_sayisi:
		if t[i0] == 0:
			bos += 1
	var en_zor := 0
	var guvenlik := _k.hucre_sayisi * 4 + 64
	while guvenlik > 0:
		guvenlik -= 1
		if bos == 0:
			return {"cozuldu": true, "derece": en_zor}
		# çelişki: boş hücrenin hiç adayı yok
		for i in _k.hucre_sayisi:
			if t[i] == 0 and ad[i] == 0:
				return {"cozuldu": false, "derece": Teknik.TAHMIN}
		var h := _tek_aday(t, ad)
		if h >= 0:
			en_zor = maxi(en_zor, Teknik.TEK_ADAY)
			ad = _tazele(t, ad, h, t[h])
			bos -= 1
			continue
		h = _gizli_tek(t, ad)
		if h >= 0:
			en_zor = maxi(en_zor, Teknik.GIZLI_TEK)
			ad = _tazele(t, ad, h, t[h])
			bos -= 1
			continue
		# ÜÇÜNCÜ BASAMAK — ucuzdan pahalıya sıralı; biri ilerletirse yeter
		if _ciplak_cift(t, ad) or _gizli_cift(t, ad) or _isaretci(t, ad):
			en_zor = maxi(en_zor, Teknik.ILERI)
			continue
		return {"cozuldu": false, "derece": Teknik.TAHMIN}
	return {"cozuldu": false, "derece": Teknik.TAHMIN}


## ── OYUNCU TARAFI: İPUCU VE ÇAKIŞMA ──────────────────────────────────────

## SIRADAKİ MANTIKLI ADIM — ipucu bir cevap değil bir DERSTİR.
##
## Oyuncuya "şu hücreye 7 yaz" demek bulmacayı bir adım kısaltır ve hiçbir şey
## öğretmez. Oyuncu teknikleri öğrenmezse bir üst zorluğa hiç geçmez; tutunma
## farkı tam burada. Bu yüzden ipucu KULLANILAN TEKNİĞİ ve GEREKÇENİN YERİNİ
## (hangi grup) birlikte döndürür; arayüz bunu cümleye çevirir.
##
## Dönen sözlük:
##   tur     : "yerlestir" (mantıkla bulundu) · "ac" (mantık yetmedi, çözümden)
##             · "cakisma" (tahtada hatalı rakam var, önce o düzeltilmeli)
##   teknik  : Teknik.* — "ac" ve "cakisma" için TAHMIN
##   hucre   : hedef hücre · deger : yazılacak değer
##   grup    : gerekçenin geçtiği grup indeksi (-1 = grup bazlı değil)
##   ileri   : üçüncü basamak tekniği gerekti mi (ILERI_TEKNIKLER adı)
func ipucu_adimi(tahta: PackedInt32Array, cozum: PackedInt32Array) -> Dictionary:
	# 1) Tahtada çözümle çelişen bir rakam varsa mantık yürütmek ANLAMSIZDIR:
	#    aday maskeleri yanlış daralmıştır ve ipucu oyuncuyu daha derin bir
	#    çıkmaza sokar. Önce hata gösterilir.
	if not cozum.is_empty():
		for i0 in _k.hucre_sayisi:
			if tahta[i0] != 0 and tahta[i0] != cozum[i0]:
				return {"tur": "cakisma", "teknik": Teknik.TAHMIN,
						"hucre": i0, "deger": cozum[i0], "grup": -1, "ileri": ""}
	var t := tahta.duplicate()
	var ad := adaylar(t)
	var guvenlik := _k.hucre_sayisi * 4 + 64
	var ileri_ad := ""
	while guvenlik > 0:
		guvenlik -= 1
		var h := _tek_aday_bul(t, ad)
		if h >= 0:
			return {"tur": "yerlestir", "teknik": Teknik.TEK_ADAY, "hucre": h,
					"deger": _ilk_bit(ad[h]), "grup": -1, "ileri": ileri_ad}
		var gt := _gizli_tek_bul(t, ad)
		if int(gt.get("hucre", -1)) >= 0:
			return {"tur": "yerlestir", "teknik": Teknik.GIZLI_TEK,
					"hucre": int(gt["hucre"]), "deger": int(gt["deger"]),
					"grup": int(gt["grup"]), "ileri": ileri_ad}
		# Üçüncü basamak yalnız ELER; eleme sonrası yukarıdaki iki teknik
		# yeniden denenir. Hangi tekniğin kapıyı açtığı KAYDEDİLİR ki ipucu
		# metni "işaretçi sayesinde" diyebilsin.
		if _ciplak_cift(t, ad):
			ileri_ad = ILERI_TEKNIKLER[0]
			continue
		if _gizli_cift(t, ad):
			ileri_ad = ILERI_TEKNIKLER[1]
			continue
		if _isaretci(t, ad):
			ileri_ad = ILERI_TEKNIKLER[2]
			continue
		break
	# 2) Mantık yetmedi — çözümden en az adaylı boş hücre açılır.
	#    ⚠ Bu durum DÜRÜSTÇE ayrı bir `tur` ile bildirilir. "Mantıkla buldum"
	#    diye sunmak, oyuncuya öğretemediğimiz bir şeyi öğrettiğimizi
	#    iddia etmek olurdu.
	if cozum.is_empty():
		return {"tur": "yok", "teknik": Teknik.TAHMIN, "hucre": -1,
				"deger": 0, "grup": -1, "ileri": ileri_ad}
	var en_az := _k.n + 1
	var sec := -1
	for i in _k.hucre_sayisi:
		if tahta[i] != 0:
			continue
		var c := _bit_say(ad[i])
		if c > 0 and c < en_az:
			en_az = c
			sec = i
	if sec < 0:
		for i2 in _k.hucre_sayisi:
			if tahta[i2] == 0:
				sec = i2
				break
	if sec < 0:
		return {"tur": "yok", "teknik": Teknik.TAHMIN, "hucre": -1,
				"deger": 0, "grup": -1, "ileri": ileri_ad}
	return {"tur": "ac", "teknik": Teknik.TAHMIN, "hucre": sec,
			"deger": cozum[sec], "grup": -1, "ileri": ileri_ad}


## Yazmadan bulur — `_tek_aday` tahtayı DEĞİŞTİRİR, ipucu değiştirmemeli.
func _tek_aday_bul(t: PackedInt32Array, ad: PackedInt32Array) -> int:
	for i in _k.hucre_sayisi:
		if t[i] == 0 and _bit_say(ad[i]) == 1:
			return i
	return -1


func _gizli_tek_bul(t: PackedInt32Array, ad: PackedInt32Array) -> Dictionary:
	for gi in _k.gruplar.size():
		var g: PackedInt32Array = _k.gruplar[gi]
		for d in range(1, _k.n + 1):
			var bit: int = 1 << (d - 1)
			var yer: int = -1
			var say: int = 0
			var zaten := false
			for h in g:
				if t[h] == d:
					zaten = true
					break
				if t[h] == 0 and (ad[h] & bit):
					yer = h
					say += 1
					if say > 1:
						break
			if zaten or say != 1:
				continue
			return {"hucre": yer, "deger": d, "grup": gi}
	return {"hucre": -1}


## ÇAKIŞAN HÜCRELER — aynı grupta aynı değeri iki kez yazan hücreler, artı
## yerel ek kısıtı bozan hücreler. Arayüz bunları işaretler.
##
## ⚠ ÇÖZÜMLE KARŞILAŞTIRMAZ. "Çözümden farklı" ile "kuralı bozuyor" aynı şey
## değildir: oyuncu geçerli ama çözüme götürmeyen bir rakam yazmış olabilir ve
## bunu anında kırmızıya boyamak oyunu çözmez, oyuncuyu çözer. Kural ihlali
## nesnel, çözüm sapması değil — ayar ekranındaki "katı denetim" seçeneği
## ikincisini ayrı bir kip olarak sunar.
func cakismalar(tahta: PackedInt32Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	out.resize(_k.hucre_sayisi)
	for gi in _k.gruplar.size():
		var yer := {}
		for h in _k.gruplar[gi]:
			var v: int = tahta[h]
			if v == 0:
				continue
			if yer.has(v):
				out[h] = 1
				out[int(yer[v])] = 1
			else:
				yer[v] = h
	for i in _k.hucre_sayisi:
		var v2: int = tahta[i]
		if v2 == 0 or out[i] == 1:
			continue
		var ct := _k.cift_tek[i]
		if (ct == 1 and v2 % 2 != 0) or (ct == 2 and v2 % 2 == 0):
			out[i] = 1
			continue
		# Ek kısıt denetimi için hücre geçici boşaltılır: `ek_uyar` "bu değer
		# buraya KONABİLİR Mİ" sorusuna yanıt verir, hücrenin kendi değerini
		# çakışma saymaması gerekir.
		var yedek := tahta[i]
		tahta[i] = 0
		var olur := _k.ek_uyar(tahta, i, yedek)
		tahta[i] = yedek
		if not olur:
			out[i] = 1
	return out


## GERİ İZLEME — çözüm SAYAR. `en_cok` kadar bulunca durur (tek-çözüm
## denetimi için 2 yeterlidir; tamamını saymak boşuna iştir).
##
## `dugum_butcesi` > 0 ise arama o kadar düğümde kesilir ve `asildi` true
## döner. ⚠ `asildi` true iken `sayi` GÜVENİLMEZDİR: "ikinci çözüm yok"
## kanıtlanmamış, yalnız bulunamamıştır. Üretici bu durumda ipucu silmeyi
## REDDEDER — kanıtlanmamış tek-çözümlülük iddiası etmez. Bütçe üretimin
## asılmasını da engeller (killer/16×16'da arama ağacı çok büyüyebilir).
## Döndürür: {"sayi": int, "cozum": PackedInt32Array, "asildi": bool}
func coz(baslangic: PackedInt32Array, en_cok: int = 2,
		 dugum_butcesi: int = 0) -> Dictionary:
	var t := baslangic.duplicate()
	var bulunan := PackedInt32Array()
	var sayac := [0]
	_dugum = 0
	_butce = dugum_butcesi
	_asildi = false
	_geri_izle(t, adaylar(t), en_cok, sayac, bulunan, null)
	return {"sayi": sayac[0], "cozum": bulunan, "asildi": _asildi}


## TEK ÇÖZÜM KALDI MI — `hucre` boşaltıldıktan sonra çağrılır.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN `coz(tahta, 2)` DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
## `coz(tahta, 2)` "ikinci çözüm YOK" demek için TÜM ağacı tüketmek zorundadır.
## Oysa ikinci çözüm varsa, mutlaka `hucre`ye doğru değerden BAŞKA bir değer
## koyar — çünkü tahtanın geri kalanı değişmedi. O hâlde soruyu tersine
## çevirmek yeter: "`hucre`ye w (≠ doğru) koyup tahta tamamlanabiliyor mu?"
## Her w için BİR çözüm aramak (ya da çelişkiye düşmek) tüm ağacı tüketmekten
## kat kat ucuzdur; yanlış değer çoğu zaman birkaç düğümde çelişkiye düşer.
##
## ⚠ Aynı sebeple ÇİFT hücre atomik silinmez: simetrik silmede iki hücre SIRA
## İLE boşaltılıp her biri ayrı sınanır. İkincisi geçmezse İKİSİ de geri
## konur — simetri korunur, kanıt tek hücre sondasıyla kalır.
##
## Döndürür: {"tek": bool, "asildi": bool}
func tek_mi(tahta: PackedInt32Array, hucre: int, dogru: int,
			dugum_butcesi: int = 0) -> Dictionary:
	# ⚠ BÜTÇE ALTERNATİFLER ARASINDA PAYLAŞILIR. Her alternatif için `coz()`
	# çağırmak bütçeyi sıfırlıyordu, yani gerçek sınır `butçe × alternatif
	# sayısı` oluyordu (9×9'da sekiz kat). `ardisik` üretimi tam bu yüzden
	# bitmiyordu: ipuçsuz bir tahtada sekiz alternatif, her biri bütçeyi
	# sonuna kadar yiyor. Sayaç burada bir kez sıfırlanır.
	_dugum = 0
	_butce = dugum_butcesi
	_asildi = false
	var ad := adaylar(tahta)
	var maske: int = ad[hucre]
	for w in range(1, _k.n + 1):
		if w == dogru or not (maske & (1 << (w - 1))):
			continue
		tahta[hucre] = w
		var sayac := [0]
		var bulunan := PackedInt32Array()
		_geri_izle(tahta, adaylar(tahta), 1, sayac, bulunan, null)
		tahta[hucre] = 0
		if _asildi:
			return {"tek": false, "asildi": true, "dugum": _dugum}
		if sayac[0] >= 1:
			return {"tek": false, "asildi": false, "dugum": _dugum}
	return {"tek": true, "asildi": false, "dugum": _dugum}


## Boş tahtadan RASTGELE tam çözüm. Üreticinin ilk adımı; ek kısıtlar bu
## çözümden türediği için burada yalnız grup kuralı işler.
## Döndürür: boş PackedInt32Array = başarısız.
##
## ⚠ BU ARAMANIN DA BÜTÇESİ VAR. Bütçesiz bırakılmıştı ve bir kural sıralama
## kusuru (bkz. varyant.gd `ardisik_acik` künyesi) üretimi SESSİZCE sonsuza
## kadar asmıştı: çözücü, hiçbir ortogonal komşusu ardışık olmayan bir 9×9
## sudoku arıyordu. Pratikte ulaşılmaz bir kural kümesi saatler süren bir arama
## olarak değil, BOŞ sonuç olarak dönmeli — üretici bunu "tam çözüm
## kurulamadı" diye bildirir ve kusur ilk denemede GÖRÜNÜR.
func tam_coz(rng: RandomNumberGenerator, dugum_butcesi: int = 0) -> PackedInt32Array:
	var t := PackedInt32Array()
	t.resize(_k.hucre_sayisi)
	var bulunan := PackedInt32Array()
	var sayac := [0]
	_dugum = 0
	# Bütçe ızgarayla ÜSTEL değil doğrusal büyüyemez: 16×16'da boş tahtadan
	# tam çözüm arayışı bazı tohumlarda derin geri izleme istiyor. 400×256 =
	# 102 400 düğüm ÜÇ tohumda yetmedi (paket üretimi 2026-11-12) ve o tohumlar
	# boşa gitti. 9×9 için 400 kat bol; 16×16 için 2000 kat ölçüldü.
	var kat: int = 2000 if _k.n >= 16 else 400
	_butce = dugum_butcesi if dugum_butcesi > 0 else kat * _k.hucre_sayisi
	_asildi = false
	_geri_izle(t, adaylar(t), 1, sayac, bulunan, rng)
	if _asildi:
		return PackedInt32Array()
	return bulunan


func _geri_izle(t: PackedInt32Array, ad: PackedInt32Array, en_cok: int,
				sayac: Array, bulunan: PackedInt32Array, rng) -> bool:
	_dugum += 1
	if _butce > 0 and _dugum > _butce:
		_asildi = true
		return true          # sarmalı çöz; `asildi` kararı çağırana bırakır
	# En az adaylı hücreyi seç (MRV) — arama ağacını kökten budar.
	var en_az := _k.n + 1
	var hedef := -1
	for i in _k.hucre_sayisi:
		if t[i] != 0:
			continue
		var c := _bit_say(ad[i])
		if c == 0:
			return false                      # çelişki
		if c < en_az:
			en_az = c
			hedef = i
			if c == 1:
				break
	if hedef < 0:
		# tahta dolu — TOPLAM kısıtlar (sandviç, killer toplamı) ancak burada
		# kesin denetlenebilir
		if not _k.gecerli_mi(t):
			return false
		sayac[0] += 1
		if bulunan.is_empty():
			bulunan.append_array(t)
		return sayac[0] >= en_cok
	var maske: int = ad[hedef]
	var sira := PackedInt32Array()
	for d in range(1, _k.n + 1):
		if maske & (1 << (d - 1)):
			sira.append(d)
	if rng != null:
		for i2 in range(sira.size() - 1, 0, -1):
			var j: int = rng.randi_range(0, i2)
			var tmp := sira[i2]
			sira[i2] = sira[j]
			sira[j] = tmp
	for d2 in sira:
		t[hedef] = d2
		var alt: PackedInt32Array
		if _pahali:
			alt = adaylar(t)
		else:
			alt = ad.duplicate()
			_yay(alt, hedef, d2)
		if _geri_izle(t, alt, en_cok, sayac, bulunan, rng):
			t[hedef] = 0
			return true
		t[hedef] = 0
	return false
