class_name ValueScale
extends RefCounted
## Umuty — DEĞER YAPISI (value structure).
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## `ArtDirector` bir TABAN denetimidir: pozlama patlamasın, gölge açık olsun,
## sis olsun. O kuralları geçmek bir sahnenin "kusursuz" olmasını sağlar ama
## "iyi" olmasını sağlamaz. Ticari bir oyun karesini amatör bir kareden ayıran
## şey kusursuzluk değil, KOMPOZİSYONDUR — ve kompozisyonun temeli DEĞERDİR
## (rengin açıklık/koyuluk derecesi).
##
## ÖLÇÜLEN DURUM (tools/qa/polish.py, gerçek oyun kareleri):
##
##   oyun            ton_araligi   derinlik   detay_egimi   vurgu_isik
##   bibo-market        0.000       0.257        1.253        0.000
##   bibo-tumble        0.017       0.040        1.315        0.004
##   bibo-bash          0.339       0.017        0.930        0.022
##   bibo-dash          0.505       0.186        0.436        0.030
##   night-hunt         0.195       0.581        1.801        0.031
##   okey-classic       0.265       0.000        1.357        0.018
##   hedef              0.55+       0.10+        1.15+        0.004–0.05
##
## ALTI OYUNUN ALTISINDA DA `ton_araligi` SINIFTA KALDI. Yani hiçbirinde
## histogramın üç bölgesi (gölge / orta / ışık) birden dolu değil; görüntüler
## orta tonlara sıkışmış ve bu yüzden "sisli", "ucuz", "düz" duruyor.
##
## ═══════════════════════════════════════════════════════════════════════════
## KÖK SEBEP: DEĞER İLİŞKİSİ TERS KURULMUŞ
## ═══════════════════════════════════════════════════════════════════════════
##
## bibo-market'te tahta gözlerinin albedosu `#EADFC8` idi — parlaklık 0.87.
## Üzerinde duran meyve/çiçek/zanaat eşyalarının parlaklığı ise 0.45–0.70.
## Yani OYUNUN KAHRAMANI, ZEMİNİNDEN DAHA KOYU. Göz her zaman en açık ve en
## doygun alana gider; burada o alan boş tahta. Oyuncunun bakması gereken şey
## arka planın altında kalıyor.
##
## Bu tek hata dört ölçütü birden bozuyor:
##   · tahta kareyi kapladığı için piksellerin %43'ü patlıyor → ton_araligi = 0
##   · eşyalar zeminden koyu olduğu için "pop" etmiyor → detay_egimi düşük
##   · beyaza yakın yüzeyde vurgu görünmez → vurgu_isik = 0
##   · her şey aynı açıklıkta olduğu için katman yok → derinlik düşük
##
## ═══════════════════════════════════════════════════════════════════════════
## KURAL: DÖRT DEĞER BANDI
## ═══════════════════════════════════════════════════════════════════════════
##
## Ticari sanat yönü sahneyi dört banda ayırır ve her öğeyi bir banda ATAR:
##
##   ZEMİN   (0.06–0.18)  En koyu. Arka duvar, uzak zemin, çerçeve dışı.
##                        Görevi geri çekilmek ve karenin siyah ucunu doldurmak.
##                        Bu band boşsa görüntü sisli görünür — çoğu amatör
##                        karede eksik olan tam olarak budur.
##
##   OYUN ALANI (0.22–0.42) Tahta, pist, zemin. Orta-koyu ve DÜŞÜK doygunlukta.
##                        Kahramanın üzerinde durduğu sakin yüzey. En sık yapılan
##                        hata burayı açık yapmaktır; o an kahraman kaybolur.
##
##   KAHRAMAN (0.55–0.85)  Etkileşilen her şey: eşyalar, oyuncu, düşman, kart.
##                        En yüksek doygunluk ve en yüksek değer karşıtlığı
##                        burada olur. Oyuncunun gözü buraya çakılmalı.
##
##   VURGU    (0.90–1.00)  Yalnız küçük alanlar: parıltı, seçim halkası, ışık
##                        kaynağı, kritik uyarı. Kareye oranı %2'yi geçmemeli;
##                        geçerse "vurgu" olmaktan çıkıp gürültü olur.
##
## Bandlar ARALIK verir, tek değer değil: aynı bandın içinde çeşitlilik olmalı,
## yoksa sahne poster gibi düzleşir.
##
## ═══════════════════════════════════════════════════════════════════════════
## RENK NASIL TAŞINIR
## ═══════════════════════════════════════════════════════════════════════════
##
## `band()` bir rengin TONUNU korur, yalnız değerini ve doygunluğunu bandına
## taşır. Sanat yönü kararı (hangi ton) tasarımcınındır; bu modül yalnız o
## kararın DEĞER YAPISINA uymasını sağlar. Tonu değiştirmek, sanat yönünü
## koda devretmek olurdu — yanlış olur.
##
## Doygunluk bandla birlikte ayarlanır çünkü değer ve doygunluk algıda
## ayrılmaz: koyu bir yüzey yüksek doygunlukta "neon" görünür, açık bir yüzey
## yüksek doygunlukta "plastik". Her bandın kendi doygunluk tavanı var.

enum Band { ZEMIN, OYUN, KAHRAMAN, VURGU }

## band -> [deger_alt, deger_ust, doygunluk_alt, doygunluk_ust]
const BANDS := {
	Band.ZEMIN:    [0.06, 0.18, 0.10, 0.42],
	Band.OYUN:     [0.22, 0.42, 0.12, 0.40],
	Band.KAHRAMAN: [0.55, 0.85, 0.45, 0.95],
	Band.VURGU:    [0.90, 1.00, 0.00, 0.85],
}

## ── GÜNDÜZ BANDI (2026-10-22) ───────────────────────────────────────────────
##
## Yukarıdaki tablo "GECE/İÇ MEKÂN" mantığıdır: zemin koyu, kahraman PARLAK.
## Kendi içinde tutarlı ve ölçülerek kurulmuş. Ama rakip bandı (%59 açık)
## AYDINLIK zemin istiyor ve o zaman kahramanın parlak olması imkânsız —
## zeminden daha parlak bir şey kalmıyor.
##
## Gündüz mantığı TERSİDİR ve ticari merge oyunlarının tamamı onu kullanır:
##   zemin AÇIK ve düşük doygun · kahraman ORTA-KOYU ve YÜKSEK doygun
##   okunurluğu parlaklık değil DOYGUNLUK + KONTUR taşır (WCAG 1.4.11).
##
## Oyun başına seçilir; varsayılan değişmedi, diğer üç oyun etkilenmez.
## Bandlar GEOMETRİK KISITTAN hesaplandı, tahminle değil.
##
## Aydınlık zeminde okunurluğu kontur taşır ve konturun geçerli sayılması için
## HEM zeminden HEM dolgudan 3:1 ayrışması gerekir (WCAG 1.4.11, `min` kuralı).
## Doğrusal parlaklıkta zemin b, eşya i, kontur o için:
##     (b+0.05)/(o+0.05) ≥ 3   ve   (i+0.05)/(o+0.05) ≥ 3
## b = 0.60 (sRGB ~0.80) alındığında o ≤ 0.167 ve i ≥ 3(o+0.05)−0.05.
## o = 0.10 (sRGB ~0.35) seçilince i ≥ 0.40 (sRGB ~0.66) çıkıyor.
##
## Yani eşya zeminden YALNIZCA BİRAZ koyu olmalı; ayrımı DOYGUNLUK ve KONTUR
## yapar. İlk denemem eşyayı 0.32–0.56'ya indirmişti ve kontur dolgudan
## ayrışamıyordu (min 1.9:1) — ölçümle elendi.
const BANDS_GUNDUZ := {
	Band.ZEMIN:    [0.66, 0.80, 0.05, 0.22],
	Band.OYUN:     [0.74, 0.88, 0.04, 0.18],   # tahta: açık, neredeyse nötr
	Band.KAHRAMAN: [0.56, 0.74, 0.70, 1.00],   # eşya: hafif koyu, ÇOK doygun
	Band.VURGU:    [0.88, 1.00, 0.30, 1.00],   # vurgu: parlak küçük alan
}

## "gece" (varsayılan) ya da "gunduz"
static var kip: String = "gece"

static func _bands() -> Dictionary:
	return BANDS_GUNDUZ if kip == "gunduz" else BANDS

const AD := {
	Band.ZEMIN: "ZEMİN", Band.OYUN: "OYUN ALANI",
	Band.KAHRAMAN: "KAHRAMAN", Band.VURGU: "VURGU",
}


## Bir rengi bandına taşı. Ton korunur; değer ve doygunluk banda sıkıştırılır.
##
## `t` 0–1: band içindeki konum. Aynı banddaki nesnelere farklı `t` vererek
## çeşitlilik korunur — hepsini bandın ortasına koymak sahneyi düzleştirir.
static func band(c: Color, b: int, t := 0.5) -> Color:
	var r: Array = _bands()[b]
	var h := c.h
	var s := c.s
	var v_alt: float = float(r[0])
	var v_ust: float = float(r[1])
	var s_alt: float = float(r[2])
	var s_ust: float = float(r[3])
	# DEĞER: bandın içinde `t` konumuna yerleştir.
	var v: float = lerpf(v_alt, v_ust, clampf(t, 0.0, 1.0))
	# DOYGUNLUK: kaynak doygunluğu bandın penceresine SIKIŞTIRILIR, EZİLMEZ.
	# Ezmek (sabit değer atamak) tasarımcının ton kararını yok ederdi.
	#
	# ── NÖTR RENKLER BOYANMAZ (2026-09-29) ───────────────────────────────
	# Sıkıştırma doygunluğu TABANA da zorluyordu (KAHRAMAN'da 0,45). Nötr
	# bir rengin tonu ANLAMSIZ bir sayıdır: gri bir kot HSV'de rastgele bir
	# ton taşır ve doygunluk yükseltilince o ton ORTAYA ÇIKAR. Ekranda
	# görüldü (bibo-tumble karakteri): gri kot YEŞİL, lacivert ayakkabı MOR.
	# Ölçüt bunu göremedi çünkü kontrast gerçekten artıyordu — sayı
	# iyileşirken oyun bozuluyordu.
	#
	# Kaynak zaten doygunsa banda sıkıştırılır; nötrse doygunluğu korunur
	# (yalnız tavan uygulanır). Eşik 0,18: altındaki renkler gözde "gri".
	if s < 0.18:
		s = minf(s, s_ust)
	else:
		s = clampf(s, s_alt, s_ust)
	return Color.from_hsv(h, s, v, c.a)


## Bir malzemenin albedosunu banda taşı ve banda uygun yüzey karakteri ver.
##
## PÜRÜZLÜLÜK NEDEN BANDA BAĞLI: koyu zemin yüzeyleri mat olmalı (parlarsa
## dikkat çeker ve geri çekilmez); kahraman yüzeyleri hafif parlak olmalı ki
## VURGU alsın — `vurgu_isik` ölçütü sıfır çıkan sahnelerde eksik olan tam
## olarak buydu, her yüzey %90 pürüzlüydü ve hiçbir şey ışık yakalamıyordu.
## ── ÖLÇÜLDÜ VE ÇÜRÜDÜ: PARLAKLIK HEDEFLEME TEK BAŞINA ÇARE DEĞİL ─────────
##
## Bandın birimi (HSV V) ile kapının birimi (WCAG parlaklığı) AYNI DEĞİL ve
## fark büyük — aynı V'de renkler dört kat ayrışıyor:
##     #814DD5 mor V 0,835 → parlaklık 0,148 · #CFD1D5 gri V 0,835 → 0,637
## Bu gözlem doğru ve önemli. Ama ondan çıkardığım çözüm YANLIŞTI: tonu
## koruyup doygunluk feda ederek bütün kahraman yüzeylerini aynı parlaklığa
## (0,45) oturtan bir katman yazıldı, bibo-bash'te açıldı ve ÖLÇÜLDÜ:
##     eşik altı 29 → 30 · ortanca 3,16 → 2,91  (yani biraz KÖTÜLEŞTİ)
## Sebep: figürü açmak yetmiyor, çünkü o figürlerin ZEMİNİ de aynı rendere
## seviyesinde (ölçülen zemin 0,33–0,40). Kontrast bir ÇİFTİN özelliğidir;
## tek tarafı iyileştirmek çifti ayırmıyor.
## Kod silindi — ispatlanmamış kod bırakılmaz. Bulgu `docs/KALAN_ISLER.md`
## 0z-z'de duruyor; çözüm zemin tarafından geçiyor.
static func apply(mat: StandardMaterial3D, b: int, t := 0.5) -> void:
	mat.albedo_color = _bandla_doku_farkinda(mat, b, t)
	match b:
		Band.ZEMIN:
			mat.roughness = 0.95
			mat.metallic = 0.0
		Band.OYUN:
			mat.roughness = 0.82
			mat.metallic = 0.0
		Band.KAHRAMAN:
			# 0.55 pürüzlülük: yüzeyde geniş ve yumuşak bir vurgu bırakır.
			# Daha düşüğü plastik, daha yükseği kâğıt gibi durur.
			mat.roughness = 0.55
			mat.metallic = 0.02
			mat.rim_enabled = true
			# KENAR IŞIĞI: nesnenin siluetini arka plandan ayırır. Ticari mobil
			# oyunlarda kahraman öğelerin okunmasını sağlayan en ucuz numara.
			mat.rim = 0.35
			mat.rim_tint = 0.4
		Band.VURGU:
			mat.roughness = 0.35
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			mat.emission_energy_multiplier = 0.9


## ═══════════════════════════════════════════════════════════════════════════
## DOKU FARKINDALIĞI — BANDIN SESSİZ KAÇAĞI, ÖLÇÜLEREK BULUNDU (2026-08-18)
## ═══════════════════════════════════════════════════════════════════════════
##
## `apply()` yalnız `albedo_color`'u ayarlıyordu. DOKUSUZ malzemede bu doğru:
## nihai renk albedo_color'un kendisidir. DOKULU malzemede ise yanlış —
## Godot nihai albedoyu `albedo_color × doku` olarak hesaplar, yani ayarladığımız
## değer bir ÇARPAN'dır, sonuç değil.
##
## İndirilen CC0 modellerin neredeyse tamamı böyledir: `albedo_color` beyaz
## (parlaklık 1.00) ve renk dokudan gelir. O modellere band uygulandığında
## albedo_color griye iner (örn. KAHRAMAN → 0.706) ve doku ORTALAMASI ile
## çarpılır. Doku ortalaması 0.35 ise nihai değer 0.25 olur: band OYUN'un bile
## altı. Yani band, tam da en çok güvendiğimiz yerde — hazır varlıklarda —
## sessizce devre dışı kalıyordu.
##
## ÖLÇÜLEN KANIT (bibo-market, `tools/qa/figureground.py`):
##   gıda modelleri albedo_color parlaklığı 0.456 → EKRANDA 0.067–0.112.
##   Aynı sahnedeki PROSEDÜREL eşyalar (dokusuz) aynı ışıkta 0.215–0.298.
##   Yani fark ışıktan değil, dokunun çarpanından geliyordu.
##
## ÇÖZÜM: hedefi doku ortalamasına BÖL. Böylece `albedo_color × doku` çarpımı
## istenen banda düşer. Çarpan 4.0 ile sınırlanır — çok koyu dokularda sınırsız
## bölme rengi patlatır ve doku detayını yakar; o durumda "elimden gelen bu"
## deyip sınırda durmak, sessizce yanlış değer üretmekten iyidir.
##
## TAVAN NEDEN 4.0: albedo_color 1'in üstüne çıktığında doku detayı korunur,
## yalnız nihai renk ışıkla çarpıldıktan SONRA 1.0'da kırpılırsa yanar. Ölçülen
## ışık çarpanı bu sahnede 0.14×–0.65×; yani kırpılmaya çok mesafe var. Tavan
## ölçülen paya göre seçildi, tahminle değil.
##
## MALİYET: doku ortalaması 16×16'ya küçültülmüş kopyadan bir kez hesaplanır ve
## dokunun kendisinde önbelleklenir. Sahne kurulumunda birkaç yüz mikrosaniye.
static var _doku_ort: Dictionary = {}
static var _doku_tavan: Dictionary = {}


## Dokunun ÜST UÇ parlaklığı (98. yüzdelik). Kırpma sınırını bu belirler.
##
## NEDEN 98. YÜZDELİK, MUTLAK EN BÜYÜK DEĞİL: tek bir parlak texel (dikiş izi,
## sıkıştırma çöpü, minik bir vurgu) tavanı gereksiz yere aşağı çeker ve
## düzeltmeyi neredeyse tamamen iptal ederdi. Yüzdelik, o tek pikseli görmezden
## gelirken gövdenin gerçek üst ucunu korur.
static func doku_tavani(t: Texture2D) -> float:
	if t == null:
		return 1.0
	var anahtar := t.get_rid().get_id()
	if _doku_tavan.has(anahtar):
		return _doku_tavan[anahtar]
	doku_ortalamasi(t)          # iki istatistik tek geçişte doldurulur
	return _doku_tavan.get(anahtar, 1.0)


static func doku_ortalamasi(t: Texture2D) -> float:
	if t == null:
		return 1.0
	var anahtar := t.get_rid().get_id()
	if _doku_ort.has(anahtar):
		return _doku_ort[anahtar]
	var img: Image = t.get_image()
	if img == null:
		_doku_ort[anahtar] = 1.0
		return 1.0
	img = img.duplicate()
	if img.is_compressed():
		# Sıkıştırılmış dokudan piksel okunamaz; açmak gerekir. Başarısız
		# olursa 1.0 döner — yani düzeltme yapılmaz, ESKİ davranış sürer.
		if img.decompress() != OK:
			_doku_ort[anahtar] = 1.0
			return 1.0
	img.resize(16, 16, Image.INTERPOLATE_BILINEAR)
	var top := 0.0
	var ag := 0.0
	var ls: Array[float] = []
	for y in 16:
		for x in 16:
			var c := img.get_pixel(x, y)
			# SAYDAM PİKSEL SAYILMAZ: yaprak/çit gibi kesme-alfa dokularda
			# boş alan ortalamayı sahte biçimde koyultur.
			if c.a < 0.5:
				continue
			var l := c.get_luminance()
			top += l * c.a
			ag += c.a
			ls.append(l)
	var o: float = 1.0 if ag < 0.001 else clampf(top / ag, 0.02, 1.0)
	_doku_ort[anahtar] = o
	ls.sort()
	_doku_tavan[anahtar] = 1.0 if ls.is_empty() else clampf(
		ls[mini(int(float(ls.size()) * 0.98), ls.size() - 1)], 0.02, 1.0)
	return o


static func _bandla_doku_farkinda(mat: StandardMaterial3D, b: int, t: float) -> Color:
	if mat.albedo_texture == null:
		return band(mat.albedo_color, b, t)
	# ── DOKULU MALZEME: ÇARPAN NÖTR KALIR ───────────────────────────────────
	#
	# `band()` doygunluğu bandın penceresine KELEPÇELER. Dokusuz malzemede bu
	# doğru: renk kararı orada yaşar. Dokulu malzemede yıkıcı — çünkü indirilen
	# modellerin `albedo_color`'u BEYAZDIR (doygunluk 0) ve kelepçe onu KAHRAMAN
	# bandının alt sınırına, yani doygunluk 0.45'e çeker. Beyazın tonu 0
	# olduğundan sonuç KIRMIZIYA boyanmış bir çarpan olur: model hem yanlış
	# renge kayar hem de parlaklık kaybeder.
	#
	# ÖLÇÜLEN KANIT: hedef değer 0.766 iken gıda modellerinin etkin albedosu
	# 0.495'te kalıyordu — aradaki fark tam olarak bu doygunluk kelepçesiydi.
	#
	# Dokulu malzemede ton ve doygunluk DOKUNUN İŞİDİR. Bandın işi yalnız
	# DEĞERDİR. Bu yüzden çarpanın rengine dokunulmaz, yalnız ölçeklenir.
	var r: Array = _bands()[b]
	var hedef_v: float = lerpf(float(r[0]), float(r[1]), clampf(t, 0.0, 1.0))
	var o := doku_ortalamasi(mat.albedo_texture)
	var c := mat.albedo_color
	var mevcut: float = maxf(c.get_luminance(), 0.02)
	var istenen: float = hedef_v / (mevcut * o)
	# ── KIRPMA SINIRI — GÖZLE YAKALANDI, SONRA HESAPLANDI ───────────────────
	#
	# Çarpanı serbest bırakmak ölçüte yarıyor ama RENGİ BOZUYOR. Godot nihai
	# albedoyu 1.0'da kırpar; çarpan büyüdükçe önce en parlak kanal doyar, sonra
	# ikincisi... ve renk BEYAZA doğru yıkanır. bibo-market karesinde bu gözle
	# görüldü: turuncu havuçlar beyaz-sarı lekelere dönmüştü. Ölçüm "3:1 geçti"
	# diyordu çünkü kontrast gerçekten artmıştı — ama oyun daha kötü görünüyordu.
	# Ölçütün sessiz kaldığı yer tam olarak burasıdır.
	#
	# Sınır: dokunun ÜST UCU çarpandan sonra 1.0'ı aşmasın. Böylece hiçbir texel
	# kırpılmaz, ton ve doygunluk aynen korunur. Bedeli, çok koyu dokularda
	# hedefe ulaşılamamasıdır — o durumda doğru cevap çalışma anında zorlamak
	# değil, DAHA PARLAK BİR VARLIK seçmek ya da sahnenin ışığını açmaktır.
	var tavan := doku_tavani(mat.albedo_texture)
	var kirpma_siniri: float = 0.98 / maxf(mevcut * tavan, 0.001)
	var k: float = clampf(minf(istenen, kirpma_siniri), 0.05, 4.0)
	return Color(c.r * k, c.g * k, c.b * k, c.a)


## Bir rengin hangi banda düştüğünü söyler — denetim için.
static func band_of(c: Color) -> int:
	var v := c.get_luminance()
	if v < 0.20:
		return Band.ZEMIN
	if v < 0.48:
		return Band.OYUN
	if v < 0.88:
		return Band.KAHRAMAN
	return Band.VURGU


## DENETLEYİCİ — verilen renk listesi değer yapısına uyuyor mu.
##
## `beklenen` sözlüğü: {"tahta": Band.OYUN, "eşya": Band.KAHRAMAN, ...}
## `gercek` sözlüğü:   {"tahta": Color(...), "eşya": Color(...), ...}
static func audit(beklenen: Dictionary, gercek: Dictionary) -> PackedStringArray:
	var bad := PackedStringArray()
	for k in beklenen.keys():
		if not gercek.has(k):
			continue
		var c: Color = gercek[k]
		var istenen: int = int(beklenen[k])
		var bulunan := band_of(c)
		if bulunan != istenen:
			bad.append("%s: parlaklık %.2f → %s bandında, oysa %s olmalı"
				% [String(k), c.get_luminance(), AD[bulunan], AD[istenen]])
	# EN AĞIR HATA: kahramanın oyun alanından KOYU olması. Göz en açık alana
	# gider; kahraman zemininden koyuysa oyuncu arka plana bakar.
	if gercek.has("kahraman") and gercek.has("oyun"):
		var kh: float = (gercek["kahraman"] as Color).get_luminance()
		var oy: float = (gercek["oyun"] as Color).get_luminance()
		if kh <= oy:
			bad.append("DEĞER İLİŞKİSİ TERS: kahraman %.2f ≤ oyun alanı %.2f — "
				% [kh, oy] + "göz zemine gider, kahraman kaybolur")
	return bad
