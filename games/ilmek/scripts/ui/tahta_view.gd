class_name IlmekTahtaView
extends Control
## İLMEK — TAHTA GÖRÜNÜMÜ. TEK `_draw()`.
##
## ⚠ GÖRÜNÜM DOKUNUŞU YUTMAMALI. `MOUSE_FILTER_STOP` olan tam ekran bir
## Control bütün dokunuşları tüketir ve köke hiç ulaşmaz; payanda'da bu
## tam olarak oldu ve ON BİR KAPI YEŞİLKEN oyun cihazda OYNANAMIYORDU
## (`umuty-dokunusu-yutan-gorunum`). Burada da yerleştirme kökten
## sürülüyor, bu yüzden görünüm IGNORE.
##
## ⚠ RENK TEK TAŞIYICI DEĞİL. Üç iplik renkle AYRIŞMAZ; her ipliğin kendi
## DOKUSU var (düz · çapraz tarama · nokta). Renk körlüğünde dokuma okunur
## kalır ve `tools/qa/renk.py` kapısı bunu denetler. Doku bir süs değil,
## kuralın okunabilirliğinin koşulu: oyuncunun "bu sırada hangi iplik
## eksik" sorusunu renkten bağımsız cevaplayabilmesi gerekiyor.

const Kural := preload("res://scripts/core/kural.gd")

## ── DOKUMA PALETİ ──────────────────────────────────────────────────────────
## ⚠ AİLE AYRI OLMALI. Mozaik Sudoku soğuk cam, Payanda gece amberi; bu
## oyun KÖK BOYA tonları. Üç oyunun ekran görüntüsü yan yana konduğunda
## birbirinden ayırt edilebilmeli (mağaza sayfasında tam olarak böyle
## duruyorlar).
## ⚠ AÇIKLIK YÜKSELTİLDİ (2026-11-19) — AMA GEREKÇE İLK SANDIĞIM DEĞİL.
## KAYIT DÜRÜST OLSUN DİYE İKİSİ DE YAZILI.
##
## `figureground.py` üç parçanın ikisini 3:1 eşiğinin ALTINDA ölçtü
## (1,57:1 · 1,76:1) ve bu renkleri açmama sebep oldu. SONRADAN anlaşıldı
## ki O ÖLÇÜM BOZUKTU: parçalar doğrudan bir `HBoxContainer` çocuğuydu ve
## kapı bir figürü gizleyince kardeşleri kayıyordu; ölçülen "zemin"
## 0,06 çıkıyordu, oysa arka plan 0,005. Düzen düzeltilince (her parça
## sabit bir yuvada — künyesi `main.gd`de) ESKİ renkler de geçiyor:
## 3,67 · 3,86 · 7,10.
##
## Açık renkler yine de KORUNDU, iki ölçülmüş sebeple:
##   · pay: 3,67 yerine 4,64 — metin standardına (4,5:1) yaklaşıyor ve
##     cihaz parlaklığı düşükken fark burada yaşanıyor;
##   · eski çivit, tezgâh ÇERÇEVESİNE karşı 2,95:1 idi — yani zeminde
##     geçip kenarda düşen bir renkti. Yenisi 3,6:1.
##
## Tonlar DEĞİŞMEDİ (kök boya 10°, çivit 210°, safran 39°); yalnız
## açıklık arttı. Basamaklar KASITLA ayrı (0,235 · 0,300 · 0,417): gri
## tonlamada da üç iplik birbirinden ayrılsın.
const IPLIK_RENK := [
	Color(0.799, 0.411, 0.334),   # 0 · kök boya kırmızısı · L 0,235
	Color(0.425, 0.599, 0.775),   # 1 · çivit mavisi · L 0,300
	Color(0.851, 0.643, 0.255),   # 2 · safran sarısı · L 0,417
]
const IPLIK_KOYU := [
	Color(0.440, 0.197, 0.149),
	Color(0.187, 0.312, 0.437),
	Color(0.464, 0.341, 0.111),
]
const ZEMIN := Color(0.086, 0.067, 0.055)       # tezgâh gölgesi
const CERCEVE := Color(0.165, 0.129, 0.106)     # tezgâh kerestesi
const HUCRE_BOS := Color(0.118, 0.094, 0.078)
const IZGARA := Color(0.204, 0.165, 0.137)

const PAY := 0.055              ## hücreler arası boşluk (hücre boyuna oran)
const YUVARLAK := 0.18          ## hücre köşe yuvarlaması (hücre boyuna oran)

var kural: IlmekKural
## SALON KİPİ — tahta oynanmıyor, yalnız BAKILIYOR.
## ⚠ SALONDA ÖĞRETME KATMANI KAPALI. Tıkalı hat nabzı oyunun en güçlü
## sinyali; menüde, oyuncunun hiçbir şey yapamadığı bir anda yanıp
## sönerse anlamı AŞINIR. Bir sinyal her yerde çalıyorsa hiçbir yerde
## çalmıyordur.
var salon_kipi := false
## Sürüklenen parçanın ön izlemesi: {parca: int, iplik: int, s: int, t: int,
## gecerli: bool} — boşsa ön izleme yok.
var onizleme: Dictionary = {}

## Temizlik animasyonu: her kayıt {hucreler: Array, t: float, iplik: int}
var _mekikler: Array = []
## Tıkalı hatların nabzı — kuralı ÖĞRETEN tek şey (GDD §7).
var _nabiz := 0.0

var _hucre := 0.0
var _sol := 0.0
var _ust := 0.0


func _ready() -> void:
	# ⚠ Künyesi dosya başında. Değiştirmeden önce oku.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(dt: float) -> void:
	_nabiz = fmod(_nabiz + dt, TAU)
	var canli := false
	for m in _mekikler:
		m["t"] = float(m["t"]) + dt * 3.4
		if float(m["t"]) < 1.0:
			canli = true
	if not canli and not _mekikler.is_empty():
		_mekikler.clear()
	queue_redraw()


## Bir temizliği görsel olarak başlat — hat boyunca giden MEKİK.
## ⚠ "PATLAMA" DEĞİL. Tür standardı parçaları patlatır; burada hareket
## dokuma hareketidir ve oyunun kimliği oradan geliyor (GDD §8).
func mekik_at(hucreler: Array) -> void:
	_mekikler.append({"hucreler": hucreler.duplicate(), "t": 0.0})
	queue_redraw()


## Model koordinatı → ekran dikdörtgeni.
func hucre_rect(s: int, t: int) -> Rect2:
	var p := _hucre * PAY
	return Rect2(_sol + float(t) * _hucre + p * 0.5,
			_ust + float(s) * _hucre + p * 0.5,
			_hucre - p, _hucre - p)


## Ekran noktası → model hücresi. Dışarıdaysa (-1, -1).
func hucre_bul(nokta: Vector2) -> Vector2i:
	if kural == null or _hucre <= 0.0:
		return Vector2i(-1, -1)
	var t := int(floor((nokta.x - _sol) / _hucre))
	var s := int(floor((nokta.y - _ust) / _hucre))
	if s < 0 or s >= kural.en or t < 0 or t >= kural.en:
		return Vector2i(-1, -1)
	return Vector2i(s, t)


func _olcuyu_kur() -> void:
	if kural == null:
		return
	# ⚠ ÇERÇEVE PAYI HESABA KATILIR. Izgara `size`ın tamamını alırsa
	# tezgâh çerçevesi (grow 0,16 + 0,06 hücre) dikdörtgenin DIŞINA taşar
	# ve kenarda kesilir. İlk yakalanan karede tam olarak bu oldu.
	var pay := 1.0 + 0.44 / float(kural.en)
	var kenar: float = minf(size.x, size.y) / pay
	_hucre = kenar / float(kural.en)
	_sol = (size.x - kenar) * 0.5
	_ust = (size.y - kenar) * 0.5


func _draw() -> void:
	if kural == null:
		return
	_olcuyu_kur()
	var kenar := _hucre * float(kural.en)
	var cerceve := Rect2(_sol, _ust, kenar, kenar).grow(_hucre * 0.16)

	# ── TEZGÂH ───────────────────────────────────────────────────────────
	draw_rect(cerceve.grow(_hucre * 0.06), ZEMIN, true)
	_yuvarlak_rect(cerceve, CERCEVE, _hucre * 0.22)

	# ── BOŞ HÜCRELER — TEK DOKU, TEK ÇAĞRIDA TOPLANIR ────────────────────
	# ⚠ SIRALAMA BÜTÇENİN KENDİSİ: aynı dokuyla art arda yapılan çağrılar
	# motorda TEK çizime toplanıyor. Hücreleri satır-sütun gezip araya
	# başka doku karıştırmak toplamayı bozar ve 453 çağrıya geri döneriz.
	var bos := bos_doku()
	for s2 in kural.en:
		for t in kural.en:
			if kural.tahta[s2 * kural.en + t] == Kural.BOS:
				draw_texture_rect(bos, hucre_rect(s2, t), false)

	# ── TIKALI HATLAR — KURALI ÖĞRETEN KATMAN ────────────────────────────
	# ⚠ PAZARLIK KONUSU DEĞİL (GDD §7). Oyuncu "dolu sıra neden gitmedi"
	# sorusunu metinsiz cevaplayabilmeli: hat EKSİK İPLİĞİN renginde nabız
	# atar. Ses kanalı aynı anda o ipliğin NOTASINI susturur.
	var nb := 0.5 + 0.5 * sin(_nabiz * 2.6)
	for hat in ([] if salon_kipi else kural.tikali_hatlar()):
		var eksik := kural.eksik_iplikler(hat)
		if eksik.is_empty():
			continue
		var r: Color = IPLIK_RENK[eksik[0]]
		for h in hat:
			var rc := hucre_rect(h / kural.en, h % kural.en).grow(_hucre * 0.04)
			_yuvarlak_cerceve(rc, Color(r.r, r.g, r.b, 0.25 + 0.45 * nb),
					_hucre * YUVARLAK, maxf(2.0, _hucre * 0.055))

	# ── DOLU HÜCRELER — İPLİĞE GÖRE GRUPLANMIŞ ───────────────────────────
	for iplik in Kural.RENK:
		var tex := iplik_dokusu(iplik)
		for s3 in kural.en:
			for t2 in kural.en:
				if kural.tahta[s3 * kural.en + t2] == iplik:
					draw_texture_rect(tex, hucre_rect(s3, t2), false)

	# ── ÇÖZGÜ TELLERİ — DOKUMANIN ÜSTÜNDEN GEÇER ─────────────────────────
	# ⚠ ÇİZİM SIRASI BİR TASARIM KARARI. İlk yazımda çözgü hücrelerin
	# ALTINA çiziliyordu ve ızgara çizgisi gibi duruyordu; dolu tahta
	# "renkli kareler" oluyordu. Üstten geçince her hücre GERİLMİŞ TELİN
	# ALTINDAN geçen bir atkı gibi okunuyor — oyunun kimliği (tezgâh)
	# buradan geliyor ve maliyeti dokuz çizgi.
	for t3 in kural.en + 1:
		var x := _sol + float(t3) * _hucre
		draw_line(Vector2(x, _ust), Vector2(x, _ust + kenar),
				Color(0.93, 0.89, 0.82, 0.13), maxf(1.0, _hucre * 0.05))

	# ── ÖN İZLEME ────────────────────────────────────────────────────────
	if not onizleme.is_empty():
		var pi: int = int(onizleme.get("parca", -1))
		if pi >= 0:
			var ip: int = int(onizleme.get("iplik", 0))
			var gs: int = int(onizleme.get("s", 0))
			var gt: int = int(onizleme.get("t", 0))
			var ok: bool = bool(onizleme.get("gecerli", false))
			for h in Kural.PARCALAR[pi]:
				var rs: int = gs + h.x
				var rt: int = gt + h.y
				if rs < 0 or rs >= kural.en or rt < 0 or rt >= kural.en:
					continue
				var rc := hucre_rect(rs, rt)
				if ok:
					draw_texture_rect(iplik_dokusu(ip), rc, false,
							Color(1, 1, 1, 0.46))
				else:
					# ⚠ GEÇERSİZ YERLEŞİM KIRMIZI DEĞİL NÖTR. Kırmızı bu
					# oyunda BİR İPLİĞİN RENGİ; aynı rengi "olmaz"
					# anlamında da kullanmak iki ayrı şeyi tek işarete
					# yüklerdi ve oyuncunun kuralı okumasını bozardı.
					# Geçersizlik RENKLE değil BİÇİMLE söyleniyor.
					_yuvarlak_cerceve(rc, Color(0.86, 0.84, 0.80, 0.55),
							_hucre * YUVARLAK, maxf(2.0, _hucre * 0.045))

	# ── MEKİK (temizlik) ─────────────────────────────────────────────────
	for m in _mekikler:
		var tt: float = clampf(float(m["t"]), 0.0, 1.0)
		var hc: Array = m["hucreler"]
		for i in hc.size():
			var pay := float(i) / maxf(float(hc.size() - 1), 1.0)
			# Mekik soldan sağa geçiyor: her hücre SIRAYLA parlıyor.
			var a := clampf(1.0 - absf(tt - pay) * 4.0, 0.0, 1.0)
			if a <= 0.0:
				continue
			var h2: int = hc[i]
			var rc2 := hucre_rect(h2 / kural.en, h2 % kural.en) \
					.grow(_hucre * 0.05 * a)
			draw_texture_rect(bos, rc2, false,
					Color(1.0, 0.96, 0.88, a * 0.85))


## ── BİR İPLİK HÜCRESİ ─────────────────────────────────────────────────────
## ⚠ ARTIK TEK ÇAĞRI. Desen dokuya pişirildi (künyesi dosya sonunda);
## eski elle çizim hücre başına ~17 çağrı harcıyordu ve `perf.py` 453
## ölçmüştü (bütçe 200).
func _iplik_ciz(rc: Rect2, iplik: int, alfa: float) -> void:
	draw_texture_rect(iplik_dokusu(iplik), rc, false,
			Color(1.0, 1.0, 1.0, alfa))


## ── ÇİZİM YARDIMCILARI ─────────────────────────────────────────────────────
## ⚠ `draw_style_box` KULLANILMADI: her hücre için bir StyleBox kaynağı
## yaratmak çizim başına ayırma demek. Yuvarlak köşe elle kuruluyor ve
## tek `draw_rect` + dört `draw_circle` ile çiziliyor — çizim bütçesi
## (≤200) bu oyunun kısıtı, sonradan optimizasyon değil.
func _yuvarlak_rect(rc: Rect2, renk: Color, yuv: float) -> void:
	var y := minf(yuv, minf(rc.size.x, rc.size.y) * 0.5)
	draw_rect(Rect2(rc.position.x + y, rc.position.y, rc.size.x - y * 2.0,
			rc.size.y), renk, true)
	draw_rect(Rect2(rc.position.x, rc.position.y + y, rc.size.x,
			rc.size.y - y * 2.0), renk, true)
	draw_circle(rc.position + Vector2(y, y), y, renk)
	draw_circle(Vector2(rc.end.x - y, rc.position.y + y), y, renk)
	draw_circle(Vector2(rc.position.x + y, rc.end.y - y), y, renk)
	draw_circle(rc.end - Vector2(y, y), y, renk)


func _yuvarlak_cerceve(rc: Rect2, renk: Color, yuv: float, kal: float) -> void:
	var y := minf(yuv, minf(rc.size.x, rc.size.y) * 0.5)
	draw_line(Vector2(rc.position.x + y, rc.position.y),
			Vector2(rc.end.x - y, rc.position.y), renk, kal)
	draw_line(Vector2(rc.position.x + y, rc.end.y),
			Vector2(rc.end.x - y, rc.end.y), renk, kal)
	draw_line(Vector2(rc.position.x, rc.position.y + y),
			Vector2(rc.position.x, rc.end.y - y), renk, kal)
	draw_line(Vector2(rc.end.x, rc.position.y + y),
			Vector2(rc.end.x, rc.end.y - y), renk, kal)
	draw_arc(rc.position + Vector2(y, y), y, PI, PI * 1.5, 6, renk, kal)
	draw_arc(Vector2(rc.end.x - y, rc.position.y + y), y, PI * 1.5, TAU, 6,
			renk, kal)
	draw_arc(Vector2(rc.position.x + y, rc.end.y - y), y, PI * 0.5, PI, 6,
			renk, kal)
	draw_arc(rc.end - Vector2(y, y), y, 0.0, PI * 0.5, 6, renk, kal)

# ── DOKUMA DOKUSU — HÜCRE BİR KARE DEĞİL, BİR ÖRGÜDÜR ──────────────────────
## ⚠ BU BÖLÜM İKİ SORUNU BİRDEN ÇÖZDÜ — VE ÖNCE ÖLÇÜLDÜ.
##
## 1. ÇİZİM BÜTÇESİ. Her hücre elle çiziliyordu: iki yuvarlak dikdörtgen
##    (6+6 çağrı), bir ışık çizgisi, dörde kadar nokta — hücre başına ~17.
##    8×8 tahtada `perf.py` **453 çizim** ölçtü; telefon bütçesi 200.
##    Desen artık BİR KEZ dokuya pişiriliyor ve hücre tek `draw_texture_rect`
##    ile çiziliyor; aynı dokulu çağrılar motor tarafından TEK çağrıda
##    toplanıyor (bu yüzden `_draw()` hücreleri İPLİĞE GÖRE GRUPLAYARAK
##    geziyor — sıralama bir süs değil, bütçenin kendisi).
##
## 2. GÖRÜNÜŞ. Eski desen (düz · çapraz çizgi · dört nokta) ekranda
##    "şeker" gibi duruyordu; sahibin "görseller berbat" eleştirisi tam da
##    bu jenerikliğe karşıydı. Üç desen artık GERÇEK ÖRGÜ YAPILARIDIR:
##      iplik 0 → BEZAYAĞI (1×1): en temel dokuma, ince taneli
##      iplik 1 → DİMİ (twill): çapraz rips — kot kumaşının dokusu
##      iplik 2 → PANAMA (2×2): iri bloklar, kalın taneli
##    Üçü GRİ TONLAMADA da ayrışır (ince · çapraz · iri) — renk körlüğünde
##    tek taşıyıcı budur ve `renk.py` kapısı bunu denetliyor.
const DOKU_BOY := 128
static var _doku_onbellek: Dictionary = {}


## İpliğin dokusu — bir kez üretilir, hep yeniden kullanılır.
static func iplik_dokusu(iplik: int) -> ImageTexture:
	var anahtar := "iplik%d" % iplik
	if _doku_onbellek.has(anahtar):
		return _doku_onbellek[anahtar]
	var d := DOKU_BOY
	var im := Image.create(d, d, false, Image.FORMAT_RGBA8)
	var renk: Color = IPLIK_RENK[iplik]
	var koyu: Color = IPLIK_KOYU[iplik]
	var yuv := float(d) * YUVARLAK
	var kenar := float(d) * 0.055
	# Örgü hücresinin boyu: bezayağı ince, panama iri.
	var adim := float(d) / (10.0 if iplik == 0 else (9.0 if iplik == 1 else 6.0))
	for y in d:
		for x in d:
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			if not _yuvarlak_icinde(fx, fy, float(d), yuv):
				im.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			if not _yuvarlak_icinde(fx, fy, float(d), yuv, kenar):
				im.set_pixel(x, y, koyu)
				continue
			var i := int(floor(fx / adim))
			var j := int(floor(fy / adim))
			# ÜSTTEKİ İPLİK YATAY MI DİKEY Mİ — örgü yapısı burada.
			var yatay: bool
			match iplik:
				1:
					yatay = ((i + j) % 4) < 2        # DİMİ — çapraz rips
				2:
					yatay = (((i / 2) + (j / 2)) % 2) == 0   # PANAMA — 2×2
				_:
					yatay = ((i + j) % 2) == 0       # BEZAYAĞI — 1×1
			# Üstteki iplik yuvarlak durur: kendi ekseninde ışık alır.
			var t: float = (fmod(fy, adim) / adim) if yatay else (fmod(fx, adim) / adim)
			var kubbe := sin(t * PI)
			# ⚠ KOYULTMA PAYLARI ÖLÇÜMLE KISILDI (0,42→0,30 · 0,30→0,20).
			# Örgü hâlâ okunuyor ama figürün ORTALAMA parlaklığı
			# `figureground.py` eşiğinin üstünde kalıyor; desen uğruna
			# okunurluk verilmiyor.
			var c := renk if yatay else renk.lerp(koyu, 0.30)
			c = c.lerp(Color.WHITE, kubbe * (0.17 if yatay else 0.09))
			c = c.lerp(koyu, (1.0 - kubbe) * 0.20)
			# Üst kenarda tezgâh ışığı — hücre düz bir levha gibi durmasın.
			if fy < float(d) * 0.16:
				c = c.lerp(Color.WHITE, 0.10 * (1.0 - fy / (float(d) * 0.16)))
			im.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
	var tex := ImageTexture.create_from_image(im)
	_doku_onbellek[anahtar] = tex
	return tex


## Boş hücre — gerilmiş çözgünün arkasındaki tezgâh gölgesi.
static func bos_doku() -> ImageTexture:
	if _doku_onbellek.has("bos"):
		return _doku_onbellek["bos"]
	var d := DOKU_BOY
	var im := Image.create(d, d, false, Image.FORMAT_RGBA8)
	var yuv := float(d) * YUVARLAK
	for y in d:
		for x in d:
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			if not _yuvarlak_icinde(fx, fy, float(d), yuv):
				im.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			# Hafif bir derinlik: üstü biraz koyu, altı biraz açık.
			var k := HUCRE_BOS.lerp(ZEMIN, 0.35 * (1.0 - fy / float(d)))
			im.set_pixel(x, y, Color(k.r, k.g, k.b, 1.0))
	var tex := ImageTexture.create_from_image(im)
	_doku_onbellek["bos"] = tex
	return tex


## Yuvarlak köşeli karenin içinde mi (isteğe bağlı iç pay ile).
static func _yuvarlak_icinde(x: float, y: float, d: float, yuv: float,
		pay := 0.0) -> bool:
	var a := pay
	var b := d - pay
	if x < a or x > b or y < a or y > b:
		return false
	var r := maxf(yuv - pay, 0.0)
	var cx: float = clampf(x, a + r, b - r)
	var cy: float = clampf(y, a + r, b - r)
	return Vector2(x - cx, y - cy).length() <= r + 0.5

