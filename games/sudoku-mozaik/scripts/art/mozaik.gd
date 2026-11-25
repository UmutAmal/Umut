class_name Mozaik
extends RefCounted
## MOZAİK KİMLİĞİ — varyantı AYIRT EDEN görsel veri.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN RENK DEĞİL GEOMETRİ
## ═══════════════════════════════════════════════════════════════════════════
## "Her varyant farklı görünsün" isteğinin kolay yolu her varyanta ayrı bir
## renk şeması vermektir. Bu depoda o yol kapalı: palet kapısı oyun başına
## ≤12 ayırt edilebilir renk kümesi istiyor (ölçüm 2026-10-16: sekiz oyunda
## 1828 renk, 705'i tek kullanımlık). On iki şema o bütçeyi tek başına yer.
##
## Ayrışma bu yüzden üç yerden gelir ve ikisi BEDAVADIR:
##   1. BÖLGE GEOMETRİSİ — jigsaw, hiper, merkez, 6×6, 16×16 zaten farklı
##   2. MOZAİK DESENİ — varyant başına prosedürel derz/kırık örüntüsü (burada)
##   3. EK KISIT ÇİZİMİ — kafes, termometre, nokta, parite, sandviç şeridi
##
## Tek renk serbestliği `ton`: aynı palet rampasının TON KAYDIRMASI. Bir ton
## kaydırması yeni bir renk kümesi doğurmaz (aynı aile, aynı değer bandı), ama
## on iki ekranı birbirinden ayırır.

## Varyant kimliği. `ton` derece cinsinden ton kaydırması, `desen` örüntü kimliği.
const KIMLIK := {
	"klasik":  {"ton":   0.0, "desen": 0},
	"jigsaw":  {"ton":  26.0, "desen": 1},
	"kosegen": {"ton": -22.0, "desen": 2},
	"killer":  {"ton":  48.0, "desen": 3},
	"sandvic": {"ton": -44.0, "desen": 4},
	"hiper":   {"ton":  14.0, "desen": 5},
	"cifttek": {"ton": -14.0, "desen": 6},
	"ardisik": {"ton":  36.0, "desen": 7},
	"termo":   {"ton": -32.0, "desen": 8},
	"merkez":  {"ton":  58.0, "desen": 9},
	"mini":    {"ton": -56.0, "desen": 10},
	"dev":     {"ton":  70.0, "desen": 11},
}


## Varyantın vurgu rengi: temel vurgunun ton kaydırılmış hâli.
## Doygunluk ve DEĞER KORUNUR — değer bandı paletin ölçülmüş kararıdır, ton
## kaydırması onu bozmamalı (bkz. `umuty-olculmus-karari-bozma`).
static func vurgu(varyant: String, taban: Color) -> Color:
	var d: float = float((KIMLIK.get(varyant, {}) as Dictionary).get("ton", 0.0))
	if is_zero_approx(d):
		return taban
	var h := taban.h + d / 360.0
	h = h - floor(h)
	return Color.from_hsv(h, taban.s, taban.v, taban.a)


static func desen_no(varyant: String) -> int:
	return int((KIMLIK.get(varyant, {}) as Dictionary).get("desen", 0))


## ── MOZAİK DERZLERİ ──────────────────────────────────────────────────────
## Tahta plakasının içine ÇOK SOLUK çizilen kırık çizgileri üretir. Dönen
## değer çift sayıda noktadan oluşur: [a0, b0, a1, b1, …] — `draw_multiline`
## tek çağrıda çizer, yani desen çizim bütçesine 1 çağrı ekler.
##
## ⚠ Desen 0..1 BİRİM KARE içinde üretilir; ölçekleme çağırana aittir. Böylece
## aynı desen hem salon karosunda hem tam tahtada aynı karakterde görünür ve
## çözünürlüğe bağlı olmaz.
static func derzler(desen: int, tohum: int = 7) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum * 1013 + desen
	var p := PackedVector2Array()
	match desen:
		0:   # klasik — düz derz, kare kıymık
			for i in range(1, 8):
				var u := float(i) / 8.0
				p.append(Vector2(u, 0.0)); p.append(Vector2(u, 1.0))
				p.append(Vector2(0.0, u)); p.append(Vector2(1.0, u))
		1:   # jigsaw — düzensiz kırık zincir
			for _i in 26:
				var a := Vector2(rng.randf(), rng.randf())
				for _j in 3:
					var b := a + Vector2(rng.randf_range(-0.22, 0.22),
										 rng.randf_range(-0.22, 0.22))
					p.append(a); p.append(b)
					a = b
		2:   # köşegen — 45° derz
			for i2 in range(-8, 9):
				var o := float(i2) / 8.0
				p.append(Vector2(clampf(o, 0.0, 1.0), clampf(-o, 0.0, 1.0)))
				p.append(Vector2(clampf(o + 1.0, 0.0, 1.0), clampf(1.0 - o, 0.0, 1.0)))
		3:   # killer — tuğla şaşırtma
			for r in 9:
				var y := float(r) / 9.0
				p.append(Vector2(0.0, y)); p.append(Vector2(1.0, y))
				var kay := 0.0 if r % 2 == 0 else 0.5
				for c in 5:
					var x := fmod(float(c) / 5.0 + kay / 5.0, 1.0)
					p.append(Vector2(x, y)); p.append(Vector2(x, minf(y + 1.0 / 9.0, 1.0)))
		4:   # sandviç — yatay bant
			for r2 in 14:
				var y2 := float(r2) / 14.0
				p.append(Vector2(0.0, y2)); p.append(Vector2(1.0, y2))
		5:   # hiper — iç içe kare
			for i3 in range(1, 7):
				var m := float(i3) / 14.0
				p.append(Vector2(m, m)); p.append(Vector2(1.0 - m, m))
				p.append(Vector2(1.0 - m, m)); p.append(Vector2(1.0 - m, 1.0 - m))
				p.append(Vector2(1.0 - m, 1.0 - m)); p.append(Vector2(m, 1.0 - m))
				p.append(Vector2(m, 1.0 - m)); p.append(Vector2(m, m))
		6:   # çift-tek — dama
			for r3 in 9:
				for c3 in 9:
					if (r3 + c3) % 2 != 0:
						continue
					var o3 := Vector2(float(c3) / 9.0, float(r3) / 9.0)
					var s3 := Vector2(1.0 / 9.0, 1.0 / 9.0)
					p.append(o3); p.append(o3 + Vector2(s3.x, 0))
					p.append(o3 + Vector2(s3.x, 0)); p.append(o3 + s3)
					p.append(o3 + s3); p.append(o3 + Vector2(0, s3.y))
					p.append(o3 + Vector2(0, s3.y)); p.append(o3)
		7:   # ardışık — noktalı zincir
			for r4 in 10:
				var y4 := (float(r4) + 0.5) / 10.0
				for c4 in 22:
					var x4 := (float(c4) + 0.5) / 22.0
					p.append(Vector2(x4 - 0.012, y4)); p.append(Vector2(x4 + 0.012, y4))
		8:   # termo — uzun dikey şerit
			for c5 in 16:
				var x5 := (float(c5) + 0.5) / 16.0
				var y5 := rng.randf() * 0.3
				p.append(Vector2(x5, y5)); p.append(Vector2(x5, y5 + 0.7))
		9:   # merkez — ışınsal
			var m9 := Vector2(0.5, 0.5)
			for i9 in 28:
				var a9 := TAU * float(i9) / 28.0
				var d9 := Vector2(cos(a9), sin(a9))
				p.append(m9 + d9 * 0.12); p.append(m9 + d9 * 0.52)
		10:  # mini — iri kıymık
			for i10 in range(1, 4):
				var u10 := float(i10) / 4.0
				p.append(Vector2(u10, 0.0)); p.append(Vector2(u10, 1.0))
				p.append(Vector2(0.0, u10)); p.append(Vector2(1.0, u10))
		_:   # dev — ince ağ
			for i11 in range(1, 16):
				var u11 := float(i11) / 16.0
				p.append(Vector2(u11, 0.0)); p.append(Vector2(u11, 1.0))
				p.append(Vector2(0.0, u11)); p.append(Vector2(1.0, u11))
	return p


## Desenin birim karesini `alan` dikdörtgenine ölçekler.
static func olcekle(birim: PackedVector2Array, alan: Rect2) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(birim.size())
	for i in birim.size():
		out[i] = alan.position + Vector2(birim[i].x * alan.size.x,
										 birim[i].y * alan.size.y)
	return out


## ── BÖLGE BOYAMA ─────────────────────────────────────────────────────────
## Komşu bölgeler AYNI tonu almamalı, yoksa jigsaw'da bölge sınırı kaybolur.
## Açgözlü boyama yeter; ton sayısı 2'de tutulur çünkü alternasyon klasik
## sudoku'nun tanınmış görünümüdür ve bölge sınırı ayrıca KALIN ÇİZGİYLE
## çizilir, yani boyama tek başına taşımak zorunda değil.
static func bolge_tonlari(k: SudokuKural, ton_sayisi := 2) -> PackedInt32Array:
	var sayi := k.bolge_son - k.bolge_bas
	var out := PackedInt32Array()
	if sayi <= 0:
		return out
	out.resize(sayi)
	out.fill(-1)
	var komsu: Array = []
	for _i in sayi:
		komsu.append({})
	for h in k.hucre_sayisi:
		var b := k.bolge_of(h)
		if b < 0:
			continue
		var s := h / k.n
		var t := h % k.n
		for d in SudokuKural.KOMSU:
			var s2: int = s + int(d[0])
			var t2: int = t + int(d[1])
			if s2 < 0 or s2 >= k.n or t2 < 0 or t2 >= k.n:
				continue
			var b2 := k.bolge_of(s2 * k.n + t2)
			if b2 >= 0 and b2 != b:
				(komsu[b - k.bolge_bas] as Dictionary)[b2 - k.bolge_bas] = true
	for i2 in sayi:
		var yasak := {}
		for j in (komsu[i2] as Dictionary):
			if out[int(j)] >= 0:
				yasak[out[int(j)]] = true
		var sec := 0
		while sec < ton_sayisi and yasak.has(sec):
			sec += 1
		out[i2] = sec % ton_sayisi
	return out


## ── SALON KAROSU: DURUM DOKUSU ───────────────────────────────────────────
## Karo artık piksel piksel çizilen bir resim DEĞİL; oyun tahtasıyla aynı
## gölgelendiriciden (`mozaik_yuzey.gdshader`, kip 1) geçen küçük bir çini
## pano. Burada üretilen tek şey o gölgelendiricinin okuduğu NxN durum
## dokusu: hangi hücre dolu, hangi kenar bölge sınırı.
##
## NEDEN DEĞİŞTİ: ilk hâli `Image` üzerine elle çizilmiş düz bir diyagramdı —
## malzeme yok, derinlik yok, ışık yok. Salon duvarı on iki gri kareden
## oluşuyordu ve tahtayla aynı oyuna ait görünmüyordu. Ayrıca 240×240'lık
## on iki resmi `set_pixel` ile kurmak açılışta saniyeler yiyordu.
##
## DOKU KANALLARI (kip 1):
##   R  0.00 boş · 0.33 verilmiş karo · 0.66 aksan karosu
##   G  0 (salonda vurgu yok)
##   B  sağ kenar bölge sınırı (0/1)
##   A  alt kenar bölge sınırı (0/1)
static var _durum_onbellek: Dictionary = {}


static func karo_durumu(varyant: String) -> ImageTexture:
	if _durum_onbellek.has(varyant):
		return _durum_onbellek[varyant]
	# Tohum sabit: salon karosu her açılışta AYNI görünmeli.
	var k := SudokuVaryant.kural(varyant, 7)
	var n := k.n
	var im := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 991 + desen_no(varyant)

	# ── İMZA: VARYANTIN KENDİ GEOMETRİSİ ─────────────────────────────────
	# ⚠ RASTGELE DESEN YETMEZ. Gölgelendiriciye geçerken karolar rastgele
	# doldurulmuştu ve ekran görüntüsünde on iki karonun yedisi birbirinin
	# aynıydı — "her varyant farklı görünür" vaadi salon düzeyinde yine
	# tutulmuyordu. Aksan sırlı hücreler artık varyantın GERÇEK kuralından
	# geliyor: köşegende köşegen, hiperde hiper bölgeler, merkezde kutu
	# merkezleri, kafeste kafes öbekleri, sandviçte kenar şeridi.
	var aksanli := {}
	match varyant:
		"kosegen":
			for i in n:
				aksanli[i * n + i] = true
				aksanli[i * n + (n - 1 - i)] = true
		"hiper":
			for gi in range(k.bolge_son, k.gruplar.size()):
				for c in k.gruplar[gi]:
					aksanli[c] = true
		"merkez":
			for gi2 in range(k.bolge_son, k.gruplar.size()):
				for c2 in k.gruplar[gi2]:
					aksanli[c2] = true
		"sandvic":
			for i2 in n:
				aksanli[i2 * n] = true          # sol kenar şeridi
				aksanli[i2] = true              # üst kenar şeridi
		"cifttek":
			for c3 in k.hucre_sayisi:
				if (c3 / n + c3 % n) % 2 == 0 and rng.randf() < 0.55:
					aksanli[c3] = true
		"ardisik":
			for _i3 in 7:
				var c4: int = rng.randi_range(0, k.hucre_sayisi - 1)
				if (c4 % n) + 1 < n:
					aksanli[c4] = true
					aksanli[c4 + 1] = true      # komşu ÇİFTLER
		"killer":
			for _i4 in 5:
				var c5: int = rng.randi_range(0, k.hucre_sayisi - 1)
				aksanli[c5] = true              # 2-3 hücrelik kafes öbekleri
				if (c5 % n) + 1 < n:
					aksanli[c5 + 1] = true
				if c5 + n < k.hucre_sayisi and rng.randf() < 0.5:
					aksanli[c5 + n] = true
		"termo":
			# ampulden uca giden bağlı zincir
			var c6: int = rng.randi_range(0, n - 1) * n
			for adim in 4:
				aksanli[c6] = true
				if (c6 % n) + 1 >= n:
					break
				c6 += 1
		_:
			for _i5 in maxi(n / 2, 3):
				aksanli[rng.randi_range(0, k.hucre_sayisi - 1)] = true

	for h in k.hucre_sayisi:
		var s2 := h / n
		var t2 := h % n
		var r := 0.0
		if aksanli.has(h):
			r = 0.66                            # aksan sırlı karo
		elif rng.randf() < 0.30:
			r = 0.33                            # sıradan dolu karo
		var sag := 1.0 if (t2 + 1 < n and not k.ayni_bolge(h, h + 1)) else 0.0
		var alt := 1.0 if (s2 + 1 < n and not k.ayni_bolge(h, h + n)) else 0.0
		im.set_pixel(t2, s2, Color(r, 0.0, sag, alt))
	var dk := ImageTexture.create_from_image(im)
	_durum_onbellek[varyant] = dk
	return dk


## ── ESKİ RESİM ÜRETECİ ───────────────────────────────────────────────────
## Aşağıdaki `karo_dokusu` artık SALONDA KULLANILMIYOR (yerine gölgelendirici
## geçti). Mağaza görselleri ve belgeler için duruyor; silinmedi çünkü
## bir kullanıcısı var ve "kullanılmıyor" demek "silinebilir" demek değil
## (`umuty-olu-varlik-taramasi-tuzagi`).
## ── SALON KAROSU DOKUSU ──────────────────────────────────────────────────
## Varyantın kimliğini TEK BAKIŞTA veren küçük bir resim üretir: bölge
## geometrisi + mozaik deseni + ton kaydırması.
##
## NEDEN DOKU, NEDEN İÇ İÇE KONTROL DEĞİL: salon karosu gerçek bir `Button`
## olmak zorunda (dokunma hedefi ve erişilebilirlik kapıları gerçek
## kontrolleri ölçüyor). Düğmenin üstüne çizim yapan ikinci bir `Control`
## koymak `ortusme.py` için üst üste binen iki dikdörtgen demek olurdu.
## Düğmenin kendi `icon` yuvası bu işi bedavaya yapıyor: tek kontrol, tek
## dikdörtgen, tam görsel kimlik.
##
## ⚠ `Image` üzerine çizmek `draw_*` değildir: yuvarlatma, çizgi ve dolgu
## elle yazılır. Küçük ve kasıtlı bir yardımcı küme burada duruyor; UiKit'in
## alt çizgili yardımcılarına dayanmak onları kamu arayüzü yapardı.
## ⚠ ÖNBELLEK ŞART. Doku `Image` üzerine PİKSEL PİKSEL çiziliyor (GDScript'te
## `set_pixel` ucuz değil): 240×240 bir karo yüz binden fazla yazma demek ve
## salon on iki karo kuruyor. Salon her geri dönüşte yeniden kuruluyor; önbellek
## olmadan tahtadan salona dönmek saniyeler sürüyordu (açılış testi 120 sn
## sınırını bu yüzden aştı). Anahtar renkleri de içerir: dil ya da palet
## değişirse doku yeniden üretilmeli.
static var _karo_onbellek: Dictionary = {}


static func karo_dokusu(varyant: String, boyut: int, yuzey: Color,
						cizgi: Color, aksan: Color) -> ImageTexture:
	var anahtar := "%s|%d|%s|%s|%s" % [varyant, boyut, yuzey.to_html(),
									   cizgi.to_html(), aksan.to_html()]
	if _karo_onbellek.has(anahtar):
		return _karo_onbellek[anahtar]
	var im := Image.create(boyut, boyut, false, Image.FORMAT_RGBA8)
	im.fill(Color(0, 0, 0, 0))
	var a := vurgu(varyant, aksan)
	var pay := int(boyut * 0.06)
	var ic := boyut - pay * 2
	_im_yuvarlak(im, pay, pay, ic, ic, int(boyut * 0.16), yuzey)

	# Bölge geometrisi — gerçek kuralın ızgarasından, uydurmadan.
	# Tohum sabit (7): salon karosu her açılışta AYNI görünmeli.
	# ⚠ `SudokuVaryant.kural`, çıplak `kural(...)` DEĞİL: bu sınıfın kendi
	# kapsamında `kural` adlı bir işlev yok ve çıplak çağrı dosyanın TAMAMINI
	# derlenemez yapıyordu. Sonuç yanıltıcıydı: hata mesajları `Mozaik.vurgu`
	# "yok" diyordu (sınıf hiç doğmadığı için), yani teşhis yanlış dosyaya
	# bakıyordu. Bir sınıf derlenmezse ÜYELERİNİN HİÇBİRİ yoktur.
	var k := SudokuVaryant.kural(varyant, 7)
	var n := k.n
	var h := float(ic) / float(n)

	# ── BÖLGE ALTERNASYONU — PARÇALI'nın okunmasını SAĞLAYAN şey ─────────
	# İlk hâlinde karo yalnız bölge SINIRINI çiziyordu ve 2 px'lik gri bir
	# çizgi 240 px'lik bir ikonda görünmüyordu: PARÇALI karosu KLASİK'ten
	# ayırt edilemiyordu, yani jigsaw'ın tek görsel imzası kayıptı. Dama
	# boyaması düzensiz bölgeleri tek bakışta okutuyor.
	var tonlar := bolge_tonlari(k)
	for c0 in k.hucre_sayisi:
		var b0 := k.bolge_of(c0)
		if b0 < 0 or tonlar.is_empty():
			continue
		if tonlar[b0 - k.bolge_bas] != 1:
			continue
		_im_kutu(im, pay + int((c0 % n) * h), pay + int((c0 / n) * h),
				 maxi(int(h), 1), maxi(int(h), 1), Color(0.0, 0.0, 0.0, 0.07))
	# ek bölgeler (köşegen/hiper/merkez) aksanla boyanır
	for gi in range(k.bolge_son, k.gruplar.size()):
		for c in k.gruplar[gi]:
			_im_kutu(im, pay + int((c % n) * h), pay + int((c / n) * h),
					 maxi(int(h), 1), maxi(int(h), 1), Color(a.r, a.g, a.b, 0.30))
	# bölge sınırları — kalınlık 0,012 → 0,020: ikon ölçeğinde ince çizgi yok olur
	for c2 in k.hucre_sayisi:
		var sx := pay + int((c2 % n) * h)
		var sy := pay + int((c2 / n) * h)
		var kal := maxi(int(boyut * 0.020), 2)
		if (c2 % n) + 1 < n and not k.ayni_bolge(c2, c2 + 1):
			_im_kutu(im, sx + int(h) - kal / 2, sy, kal, maxi(int(h), 1), cizgi)
		if (c2 / n) + 1 < n and not k.ayni_bolge(c2, c2 + n):
			_im_kutu(im, sx, sy + int(h) - kal / 2, maxi(int(h), 1), kal, cizgi)
	# ── VARYANTIN EK KISIT İMZASI ────────────────────────────────────────
	# İLK HÂLİ ÇALIŞMIYORDU ve bunu ancak BAKINCA gördüm: karo yalnız bölge
	# geometrisini çiziyordu, oysa on iki varyantın YEDİSİ aynı 3×3 kutu
	# düzenini kullanıyor. Salon duvarında KLASİK · KAFES · SANDVİÇ ·
	# ÇİFT-TEK · ARDIŞIK · TERMOMETRE · PARÇALI karoları birbirinin aynıydı —
	# yani "her varyant farklı görünür" vaadi karo düzeyinde HİÇ tutulmamıştı.
	#
	# Buradaki işaretler SEMBOLİKTİR, gerçek bulmaca verisi değil: ek kısıtlar
	# çözümden türüyor ve bir ikon için çözüm üretmek saçma olurdu. Ama işaret
	# TÜRÜ gerçektir — oyuncu karoda gördüğü şeyi tahtada da görür.
	_imza(im, varyant, pay, h, n, a, cizgi)
	# çerçeve
	_im_cerceve(im, pay, pay, ic, ic, maxi(int(boyut * 0.016), 1), cizgi)
	var dk := ImageTexture.create_from_image(im)
	_karo_onbellek[anahtar] = dk
	return dk


static func _imza(im: Image, varyant: String, pay: int, h: float, n: int,
				  a: Color, cizgi: Color) -> void:
	# ⚠ LAMBDA YOK. İlk yazımda hücre köşesi `hx`/`hy` adlı iki lambdayla
	# hesaplanıyordu; `Callable.call()` Variant döndürdüğü için `var x := hx.call(c)`
	# satırları DERLENMEDİ ve bütün dosya düştü. Bir sınıf derlenmezse
	# ÜYELERİNİN HİÇBİRİ yoktur — hata mesajları `Mozaik.vurgu` "yok" diyordu
	# ve teşhis yanlış dosyaya bakıyordu. Düz aritmetik hem derlenir hem hızlı.
	var rng := RandomNumberGenerator.new()
	rng.seed = 991 + desen_no(varyant)
	var kal := maxi(int(h * 0.10), 1)
	match varyant:
		"killer":
			for _i in 5:
				var c: int = rng.randi_range(0, n * n - 1)
				var w: int = int(h * (1.0 if rng.randf() < 0.5 else 2.0))
				var hh: int = int(h * (2.0 if rng.randf() < 0.5 else 1.0))
				_im_kesikli_cerceve(im, pay + int((c % n) * h) + kal,
									pay + int((c / n) * h) + kal,
									w - kal, hh - kal, maxi(int(h * 0.14), 2),
									maxi(int(h * 0.30), 3), cizgi)
		"termo":
			for _i2 in 3:
				var c2: int = rng.randi_range(0, n * n - 1)
				var t2: int = c2 % n
				var uz: int = mini(3, n - t2)
				if uz < 2:
					continue
				var x2: int = pay + int(t2 * h)
				var y2: int = pay + int((c2 / n) * h)
				_im_disk(im, x2 + int(h * 0.5), y2 + int(h * 0.5),
						 int(h * 0.34), Color(a.r, a.g, a.b, 0.55))
				_im_kutu(im, x2 + int(h * 0.5), y2 + int(h * 0.36),
						 int(h * (uz - 0.5)), maxi(int(h * 0.28), 2),
						 Color(a.r, a.g, a.b, 0.55))
		"ardisik":
			for _i3 in 7:
				var c3: int = rng.randi_range(0, n * n - 1)
				if (c3 % n) + 1 >= n:
					continue
				_im_disk(im, pay + int(((c3 % n) + 1) * h),
						 pay + int((c3 / n) * h) + int(h * 0.5),
						 maxi(int(h * 0.24), 3), cizgi)
		"cifttek":
			for _i4 in 8:
				var c4: int = rng.randi_range(0, n * n - 1)
				var x4: int = pay + int((c4 % n) * h) + int(h * 0.22)
				var y4: int = pay + int((c4 / n) * h) + int(h * 0.22)
				var m4: int = maxi(int(h * 0.56), 3)
				if rng.randf() < 0.5:
					_im_kutu(im, x4, y4, m4, m4, Color(a.r, a.g, a.b, 0.40))
				else:
					_im_cerceve(im, x4, y4, m4, m4, maxi(int(h * 0.10), 1),
								Color(a.r, a.g, a.b, 0.65))
		"sandvic":
			# ⚠ ŞERİT PLAKANIN İÇİNDE. İlk yazımda ızgaranın SOLUNA, yani
			# yuvarlatılmış plakanın dışına çiziliyordu; ekranda karonun
			# solunda havada duran kopuk yeşil lekeler olarak görünüyordu.
			for r5 in n:
				if r5 % 2 == 1:
					continue
				_im_kutu(im, pay + int(h * 0.12), pay + int(r5 * h) + int(h * 0.22),
						 maxi(int(h * 0.74), 4), maxi(int(h * 0.54), 4),
						 Color(a.r, a.g, a.b, 0.78))
		_:
			pass
	# dolu hücre lekeleri — karo boş bir ızgara gibi durmasın
	for _i5 in maxi(n, 6):
		var c6: int = rng.randi_range(0, n * n - 1)
		var m6: int = maxi(int(h * 0.26), 2)
		_im_kutu(im, pay + int((c6 % n) * h) + int(h * 0.30),
				 pay + int((c6 / n) * h) + int(h * 0.30),
				 m6, m6, Color(a.r, a.g, a.b, 0.85))


static func _im_disk(im: Image, cx: int, cy: int, r: int, c: Color) -> void:
	for yy in range(-r, r + 1):
		for xx in range(-r, r + 1):
			if xx * xx + yy * yy > r * r:
				continue
			var px := cx + xx
			var py := cy + yy
			if px < 0 or py < 0 or px >= im.get_width() or py >= im.get_height():
				continue
			im.set_pixel(px, py, c)


static func _im_kesikli_cerceve(im: Image, x: int, y: int, w: int, h: int,
								kal: int, adim: int, c: Color) -> void:
	var i := 0
	while i < w:
		var uz := mini(maxi(adim / 2, 1), w - i)
		_im_kutu(im, x + i, y, uz, kal, c)
		_im_kutu(im, x + i, y + h - kal, uz, kal, c)
		i += adim
	var j := 0
	while j < h:
		var uz2 := mini(maxi(adim / 2, 1), h - j)
		_im_kutu(im, x, y + j, kal, uz2, c)
		_im_kutu(im, x + w - kal, y + j, kal, uz2, c)
		j += adim


static func _im_kutu(im: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var x0 := maxi(x, 0)
	var y0 := maxi(y, 0)
	var x1 := mini(x + w, im.get_width())
	var y1 := mini(y + h, im.get_height())
	for yy in range(y0, y1):
		for xx in range(x0, x1):
			var alt := im.get_pixel(xx, yy)
			im.set_pixel(xx, yy, alt.blend(c) if alt.a > 0.0 else c)


static func _im_cerceve(im: Image, x: int, y: int, w: int, h: int,
						kal: int, c: Color) -> void:
	_im_kutu(im, x, y, w, kal, c)
	_im_kutu(im, x, y + h - kal, w, kal, c)
	_im_kutu(im, x, y, kal, h, c)
	_im_kutu(im, x + w - kal, y, kal, h, c)


static func _im_yuvarlak(im: Image, x: int, y: int, w: int, h: int,
						 r: int, c: Color) -> void:
	var rr := mini(r, mini(w, h) / 2)
	for yy in h:
		for xx in w:
			var dx := 0
			var dy := 0
			if xx < rr:
				dx = rr - xx
			elif xx >= w - rr:
				dx = xx - (w - rr - 1)
			if yy < rr:
				dy = rr - yy
			elif yy >= h - rr:
				dy = yy - (h - rr - 1)
			if dx * dx + dy * dy > rr * rr:
				continue
			var px := x + xx
			var py := y + yy
			if px < 0 or py < 0 or px >= im.get_width() or py >= im.get_height():
				continue
			im.set_pixel(px, py, c)
