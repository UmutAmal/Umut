class_name UiKit
extends RefCounted
## Umuty — ARAYÜZ KİTİ (paylaşılan tasarım dili).
##
## NEDEN VAR: beş oyunun menü düğmeleri TEK DÜZ RENK + 2 px çerçeveydi. Ekran
## görüntülerinde en çok "amatör" hissi veren şey buydu: gövde derinliği yok, basılma
## karşılığı yok, birincil eylem ile künye düğmesi aynı ağırlıkta.
##
## AAA mobil arayüzlerin (Brawl Stars, Subway Surfers, Royal Match) ortak dili:
##   1. GÖVDE DERİNLİĞİ — düğmenin altında koyu bir "dudak" var; düğme bir nesne gibi
##      duruyor, boyanmış bir dikdörtgen gibi değil.
##   2. BASILMA = DUDAĞIN YUTULMASI — basınca düğme dudak kadar AŞAĞI iner ve dudak
##      incelir. Ölçek küçültmek (eski hâl) dokunma hissi vermez; oturma verir.
##   3. ÜST İÇ PARLAKLIK — yukarıdan gelen ışık yanılsaması, yüzeyi cansız bırakmaz.
##   4. HİYERARŞİ — birincil eylem doygun ve büyük; ikincil sönük; üçüncül yalnız ikon.
##   5. PERDE — menü canlı oyun dünyasının üstündeyse arkasına koyu perde konur;
##      yazı hiçbir zaman zeminle boğuşmaz.
##
## Godot'un `StyleBoxFlat`'ı GRADYAN DESTEKLEMEZ. Bu yüzden düğme gövdesi burada
## 9-PARÇA DOKUSU olarak üretilir (yuvarlatılmış köşe + dikey geçiş + dudak + parlaklık)
## ve `StyleBoxTexture` ile esnetilir. Doku bir kez üretilip önbelleğe alınır.
##
## AURORA HARİÇ: `games/aurora-2048` kullanıcı tarafından bitmiş ilan edildi (yalnız ses).

# ── TASARIM BELİRTECİ ────────────────────────────────────────────────────────
const GRID := 8.0                     # tüm boşluklar bunun katı
const TYPE_TITLE := 76
const TYPE_PRIMARY := 42
const TYPE_SECONDARY := 30
const TYPE_CAPTION := 22
const RADIUS := 26
const LIP := 10                       # gövde dudağının kalınlığı (px)
const TOUCH_MIN := 88.0               # Material 48dp @ 720px taban

## ── PALET KANCASI (2026-10-22) ──────────────────────────────────────────────
##
## NEDEN: `apply_button`in "secondary" dalı MOR'u SABİT yazıyordu
##   top = Color(0.22, 0.19, 0.34)   → ton ≈253°
##   font_color = "#EDE7FF"          → lavanta
## ve bu dosya yedi oyuna kopyalanmış durumda. Yani bibo-market'in ekranındaki
## üç renk ailesinden biri (tahta 180° turkuaz · dükkân 30° amber · menü 240°
## MOR) tek tek oyunlardan değil, PAYLAŞILAN KİTTEN geliyordu.
##
## Çözüm: kit bir palet kaynağına bakar. `palet` atanmışsa renkler ondan
## türetilir; atanmamışsa BUGÜNKÜ davranış aynen sürer — yani bu değişiklik
## hiçbir oyunu kendiliğinden bozmaz, yalnız paleti bağlayan oyunu düzeltir.
##
## Oyun açılışında bir kez kurulur:
##     UiKit.palet = load("res://assets/palet.tres")
static var palet: Resource = null

## Tipografi ölçeği kaynağı. Atanmazsa aşağıdaki `PUNTO` sabiti kullanılır.
## Değerler `tipografi.tres` ile BİREBİR aynı olduğu için bağlamak tek pikseli
## değiştirmez — görsel kapının 0.0000 vermesi göçün doğruluğunun kanıtıdır.
##     UiKit.tipografi = load("res://assets/tipografi.tres")
static var tipografi: Resource = null

## Palet rolünden renk — kit DIŞINDAN çağrılan hâl. `_p` özel kalır ki
## kitin kendi iç kullanımı tek yerden görülebilsin.
static func renk(rol: String, yedek: Color) -> Color:
	return _p(rol, yedek)

## Palet rolünden renk; palet yoksa `yedek` döner.
static func _p(rol: String, yedek: Color) -> Color:
	if palet == null or not palet.has_method("al"):
		return yedek
	return palet.al(rol)

## Anlamsal rolden punto; kaynak yoksa `PUNTO` sabitine düşer.
## Rol adından punto — TİPOGRAFİ KAYNAĞINDAN geçerek.
##
## NEDEN GENEL (2026-10-31): çağrı yerleri `UiKit.PUNTO["caption"]` diye
## SABİTİ doğrudan okuyordu. Çalışıyor ama `tipografi.tres`i BAYPAS ediyor:
## ölçek oyun başına değiştirilemiyor ve `kaynak_baglilik.py` o çağrıyı
## "elle yazılmış" sayıyor. Etiket kuran her yer `apply_label(rol)`
## kullanamıyor (bazıları kendi `Label`ını kuruyor), bu yüzden rol→punto
## çözümü genel bir kapıdan da verilir.
static func punto(rol: String) -> int:
	return _punto(rol)


static func _punto(rol: String) -> int:
	if tipografi != null and tipografi.has_method("al"):
		return int(tipografi.al(rol))
	return int(PUNTO.get(rol, 30))

## ═══════════════════════════════════════════════════════════════════════════
## BİÇİM KATMANI — "biçim ortak, renk oyuna ait"
## ═══════════════════════════════════════════════════════════════════════════
##
## NEDEN VAR — SAYILDI, TAHMİN EDİLMEDİ (2026-10-02):
## Referans karelere gözle bakıldı ve altı oyunun altısında aynı teşhis çıktı:
## çekirdek oyun sanatı (taşlar, kartlar, karakterler, yol) iyi; yer tutucu
## duran şey HUD ve çerçeve. Sonra kutular sayıldı:
##     bibo-market 13 reçete · 10 ayrı köşe yarıçapı
##     bibo-bash   11 reçete ·  9 ayrı köşe yarıçapı (tek HUD karesinde 4 dil)
##     bibo-dash   11 reçete ·  3'ü köşesiz düz ColorRect
##     bibo-tumble  6 reçete
##     aurora-2048 13 StyleBoxFlat — ama HEPSİ TEK DİLBİLGİSİNİ izliyor
## Aurora'nın "tasarım sistemi var" hissi bir tema dosyasından gelmiyor;
## on üç ayrı çağrının aynı kurallara uymasından geliyor.
##
## BU DOSYA ZATEN BELİRTEÇ TANIMLIYORDU AMA KULLANMIYORDU: `RADIUS` sabiti
## dosyanın HİÇBİR yerinde okunmuyordu, `TYPE_*` yalnız `apply_button`
## içinde. Yani sözleşme yazılmış, imzalanmamıştı.
##
## TAŞINAN ŞEY YALNIZ BİÇİMDİR: köşe yarıçapı merdiveni, kenar kalınlığı,
## kenar rengi bandı, gölge kuralı, iç kenar boşluğu.
## TAŞINMAYAN: dolgu rengi, accent, yazı rampası, yazı tipi yüzü. Bunlar
## oyunun KİMLİĞİ ve her çağrıda parametre kalır — bu yüzden ortak biçim
## oyunları birbirine benzetmez. Düğmelerde bu model (`apply_button` accent
## parametresi) zaten çalışıyor; burada panel/kart/plakaya genişletiliyor.

## Rol merdiveni — aurora-2048'den ölçülerek çıkarıldı.
## panel 32 (diyalog 34/32/28 arası) · kart 20 (18/20) · hap 24 · düğme 22 ·
## plaka 14 (HUD etiketi). Rol arttıkça yüzey öne çıkar ve yarıçap büyür.
const R_PANEL := 32
const R_CARD := 20
const R_PILL := 24
const R_BUTTON := 22
const R_PLATE := 14

## Kenar kuralı: her zaman 2 px; SEÇİLİ olan 3 px ve vurgu renginde.
## Aurora'da bu kural on üç kutunun on üçünde de aynı.
const BORDER := 2
const BORDER_SEL := 3
## Kenar rengi bir BANT: beyazın %6-%20 alfası. Sabit bir gri değil, çünkü
## kenarın işi yüzeyi ayırmak — altındaki dolgu koyulaştıkça aynı alfa daha
## çok iş görür.
const EDGE := Color(1, 1, 1, 0.10)
## Perde alfa kademeleri (aurora: 0.72 oyun sonu · 0.75 istatistik · 0.88 künye)

## ── PERDE SAF SİYAHTIR, MARKA YÜZEYİ DEĞİL ─────────────────────────────────
## Eskiden `Color(0.03, 0.02, 0.07)` — mor-siyah. Bu sabit yedi oyuna
## KOPYALANMIŞ kitin içindeydi, yani bibo-market'in turuncu dükkânını da
## night-hunt'ın yeşil gecesini de aynı MORLA karartıyordu. Paletin
## belgelenen "üç renk ailesinden biri paylaşılan kitten geliyor" sızıntısının
## en geniş yüzeyi buydu.
##
## Yerine paletten bir rol KONMADI, bilerek: perde bir yüzey değil bir
## PARLAKLIK İŞLEMİDİR. Saf siyah yapı gereği ton taşımaz (hiçbir oyunun
## rengini başka oyuna sızdıramaz) ve rampanın en koyu kademesinden de
## koyudur, yani karartma gücü zayıflamaz. Ölçüldü: beyaz bir sahnede
## %62 alfayla panel/karartılmış-zemin kontrastı siyahta 5,74:1, nötr
## rampanın k900'ünde (#222222) 4,55:1 — ikincisi AA sınırına değiyor.
static func perde_renk(alfa: float) -> Color:
	return Color(0, 0, 0, alfa)

## Pasif (devre dışı) düğme yüzeyi — oyunun `kenar` rolünden türetilir.
## Eskiden üç sabit gri yazılıydı; pasif düğme, oyunun nötr rampası neye
## oturursa ona oturmalı, kite gömülü bir griye değil.
static func _pasif(koyulat: float) -> Color:
	var c := _p("kenar", Color(0.2, 0.2, 0.22)).darkened(koyulat)
	return Color(c.r, c.g, c.b, 0.6)

## Gölge/kontur rengi — oyunun kendi `golge` rolünden. Üretilen paletlerde
## nötr rampa saf gri olduğu için bugün ton taşımaz; bir oyun nötrünü
## tonlarsa gölgesi de onunla birlikte kayar. İstenen davranış budur.
static func golge_renk(alfa: float) -> Color:
	var c := _p("golge", Color(0.05, 0.03, 0.10))
	return Color(c.r, c.g, c.b, alfa)

## GÖLGE YALNIZ EN ÖNDEKİ YÜZEYDE. Aurora'da 13 kutunun yalnız 2'sinde gölge
## var; derinlik gölgeyle değil SAYDAMLIK MERDİVENİYLE kuruluyor. Her kutuya
## gölge vermek derinliği yok eder — hepsi aynı yükseklikte durur.
## Gölge İKİ ÖLÇEKTE: öne çıkan diyalog derin (aurora diyaloğu 30, bibo menü
## kartı 26), dünyanın üstündeki HUD plakası sığ (8). Tek sayıya indirmek
## ikisinden birini bozardı — merdiven role göredir, tek değere değil.
const GOLGE := Color(0, 0, 0, 0.50)
const GOLGE_BOY_PANEL := 26
const GOLGE_BOY_PLAKA := 8
const GOLGE_KAY_PANEL := Vector2(0, 10)
const GOLGE_KAY_PLAKA := Vector2(0, 3)


## Rol adına göre biçimlenmiş panel kutusu. `dolgu` ÇAĞIRANA aittir.
##
## `ton`: "panel" | "card" | "card_selected" | "pill" | "plate"
## `vurgu`: KİMLİK RENGİ. Verilirse kenar rengi olur — her tonda geçerlidir,
## çünkü kenarın rengi oyunun kimliğidir ve taşınan şey yalnız BİÇİMDİR
## (yarıçap, kalınlık, gölge, iç boşluk). Verilmezse nötr EDGE kullanılır.
## `ic_pay` ve `golge` İSTEĞE BAĞLI GEÇERSİZ KILMA — İNCE DENETİMLER İÇİN.
##
## ÖLÇÜLEN KIRILMA NOKTALARI (envanter, 2026-10-03): kitin varsayılanları
## kalın kutular için doğru ama ince denetimleri BOZUYOR:
##   · ilerleme çubuğu (`hud_market.gd`): içerik payı 12, çubuk 26 px —
##     pay çubuğun yarısından büyük, dolgu katmanı eziliyor
##   · buzz ölçeri (`hud_dash.gd`): `R_PLATE` 14, ölçer yüksekliğinin
##     yarısından büyük — Godot köşeyi kırpıyor
## Bu yüzden bu iki kutu kit'e HİÇ bağlanmamıştı. Artık bağlanabilirler:
## pay ve gölge çağıran tarafından kapatılabiliyor, biçim dili (renk, kenar,
## yuvarlaklık mantığı) yine tek yerden geliyor.
static func panel_style(dolgu: Color, ton := "panel",
						vurgu := Color(0, 0, 0, 0),
						ic_pay := -1, golge := true) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = dolgu
	var r := R_PANEL
	var kalinlik := BORDER
	var kenar := EDGE
	var golgeli := false
	var ic := 24
	match ton:
		"card":
			r = R_CARD
			ic = 18
		"card_selected":
			r = R_CARD
			kalinlik = BORDER_SEL
			ic = 18
		"pill":
			r = R_PILL
			ic = 16
		"plate":
			r = R_PLATE
			kalinlik = 0
			ic = 12
			golgeli = true       # plaka canlı 3B dünyanın ÜSTÜNDE durur
		"ince":
			# İNCE DENETİM (çubuk, ölçer): yuvarlaklık YÜKSEKLİKTEN türetilir,
			# sabit değil. Çağıran yüksekliği `ic_pay` ile değil, aşağıdaki
			# `ince_style()` yardımcısıyla verir.
			r = R_PLATE
			kalinlik = 0
			ic = 0
			golgeli = false
		_:
			r = R_PANEL
			golgeli = true       # diyalog en öndeki yüzeydir
	sb.corner_radius_top_left = r
	sb.corner_radius_top_right = r
	sb.corner_radius_bottom_left = r
	sb.corner_radius_bottom_right = r
	sb.border_width_left = kalinlik
	sb.border_width_right = kalinlik
	sb.border_width_top = kalinlik
	sb.border_width_bottom = kalinlik
	sb.border_color = kenar
	if ic_pay >= 0:
		ic = ic_pay
	sb.content_margin_left = ic
	sb.content_margin_right = ic
	sb.content_margin_top = ic
	sb.content_margin_bottom = ic
	if vurgu.a > 0.0:
		kenar = vurgu
	if golgeli and golge:
		sb.shadow_color = golge_renk(GOLGE.a)
		var plaka := ton == "plate"
		sb.shadow_size = GOLGE_BOY_PLAKA if plaka else GOLGE_BOY_PANEL
		sb.shadow_offset = GOLGE_KAY_PLAKA if plaka else GOLGE_KAY_PANEL
	sb.border_color = kenar
	return sb


## ── İNCE DENETİM KUTUSU: YÜKSEKLİĞE GÖRE YUVARLAK, PAYSIZ, GÖLGESİZ ───────
##
## Çubuk ve ölçerlerin tek doğru yuvarlaklığı yüksekliğin yarısıdır (hap
## biçimi); sabit bir yarıçap ince denetimde ya kırpılır ya köşeli kalır.
static func ince_style(dolgu: Color, yukseklik: float) -> StyleBoxFlat:
	var sb := panel_style(dolgu, "ince", Color(0, 0, 0, 0), 0, false)
	var r := int(maxf(2.0, floorf(yukseklik * 0.5)))
	sb.corner_radius_top_left = r
	sb.corner_radius_top_right = r
	sb.corner_radius_bottom_left = r
	sb.corner_radius_bottom_right = r
	return sb


## İlerleme çubuğunu kit diline bağlar — arka plan ve dolgu birlikte.
static func apply_bar(b: ProgressBar, zemin: Color, dolgu: Color,
					  yukseklik := 0.0) -> void:
	if b == null:
		return
	var h := yukseklik
	if h <= 0.0:
		h = maxf(b.custom_minimum_size.y, b.size.y)
	if h <= 0.0:
		h = 16.0
	b.add_theme_stylebox_override("background", ince_style(zemin, h))
	b.add_theme_stylebox_override("fill", ince_style(dolgu, h))


## ── HANGİ TİPİN HANGİ YUVASI VAR ──────────────────────────────────────────
##
## ÖLÇÜLEN SESSİZ KUSUR: `apply_panel` Panel dışındaki her tipe `"normal"`
## yazıyordu. `HSlider`de böyle bir yuva YOK (`slider`, `grabber_area`
## var), `ScrollContainer`da da yok (`panel`). Godot olmayan bir yuvaya
## yazılan geçersiz kılmayı sessizce saklar: hata yok, görünürde değişiklik
## yok. Bu yüzden iki denetim "kit'e bağlandı" sanılıp hiç bağlanmamıştı.
##
## Harita yuvayı TİPTEN türetir; tanımadığı tipte `"panel"` varsa onu,
## yoksa `"normal"` dener ve İKİSİ DE YOKSA UYARIR. Sessizce geçmez.
static func _panel_yuvasi(c: Control) -> String:
	if c is PanelContainer or c is Panel or c is ScrollContainer:
		return "panel"
	if c is Button or c is LineEdit or c is TextEdit:
		return "normal"
	if c.has_theme_stylebox("panel"):
		return "panel"
	if c.has_theme_stylebox("normal"):
		return "normal"
	return ""


## Kutuyu bir `Control`e uygula. Yuva tipten bulunur; bulunamazsa UYARIR.
static func apply_panel(c: Control, dolgu: Color, ton := "panel",
						vurgu := Color(0, 0, 0, 0)) -> void:
	if c == null:
		return
	var yuva := _panel_yuvasi(c)
	if yuva == "":
		push_warning("UiKit.apply_panel: %s tipinde panel yuvası yok — "
			% c.get_class() + "kutu UYGULANMADI (ince denetim için "
			+ "`ince_style`/`apply_bar` kullanın)")
		return
	c.add_theme_stylebox_override(yuva, panel_style(dolgu, ton, vurgu))


## ETİKET ROLLERİ — punto merdiveni aurora'dan, kontur bibo'lardan.
##
## Aurora kontur HİÇ kullanmıyor (outline_size 0 kez): yazıları kapalı
## panellerin içinde duruyor. Dört bibo oyunu ise canlı 3B dünyanın üstüne
## yazıyor ve konturu bu yüzden kullanıyor. Bu fark BİLİNÇLİ korunur —
## `kontur` parametresi çağırana bırakılır, biçim merdiveni ortaktır.
## ── MERDİVEN VERİDEN GENİŞLETİLDİ (2026-10-09) ───────────────────────────
##
## Merdiven tanımlıydı ve HİÇ KULLANILMIYORDU: sekiz oyunda 126 ham
## `font_size` override, kit çağrısı sıfır. Sebebi ölçünce anlaşıldı —
## depoda kullanılan 27 ayrı punto var ve en kalabalık kümeler merdivende
## YOKTU:
##     26 → 15 kez · 30 → 13 · 22 → 9 · 28 → 9 · 24 → 6 · 20 → 6 · 17-19 → 9
## Yani merdiven gerçeğin yarısını karşılamıyordu ve herkes ham sayıya
## dönüyordu. İki basamak eklendi (`micro` 18, `label` 26); MEVCUT BASAMAKLAR
## OYNATILMADI, yani önceden hizalı olan hiçbir şey kaymaz.
const PUNTO := {
	"title": 72, "panel_title": 46, "value": 42,
	"body": 30, "label": 26, "caption": 22, "micro": 18, "muted": 22,
}

static func apply_label(l: Label, rol := "body", renk := Color.WHITE,
						yazi: Font = null, kontur := 0) -> void:
	if l == null:
		return
	l.add_theme_font_size_override("font_size", _punto(rol))
	l.add_theme_color_override("font_color", renk)
	if yazi != null:
		l.add_theme_font_override("font", yazi)
	if kontur > 0:
		l.add_theme_constant_override("outline_size", kontur)
		l.add_theme_color_override("font_outline_color", golge_renk(0.8))

static var _tex_cache: Dictionary = {}

## Yuvarlatılmış köşeli, dikey geçişli, alt dudaklı düğme gövdesi üretir.
static func body_texture(top: Color, bottom: Color, lip: Color) -> ImageTexture:
	var key := "%s|%s|%s" % [top.to_html(), bottom.to_html(), lip.to_html()]
	if _tex_cache.has(key):
		return _tex_cache[key]
	const W := 128
	const H := 128
	const R := 30.0                    # doku uzayındaki köşe yarıçapı
	const LIP_PX := 26.0               # doku uzayındaki dudak kalınlığı
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			# yuvarlatılmış dikdörtgen kapsaması (kenar yumuşatmalı)
			var dx: float = maxf(maxf(R - float(x), float(x) - (W - 1 - R)), 0.0)
			var dy: float = maxf(maxf(R - float(y), float(y) - (H - 1 - R)), 0.0)
			var d: float = sqrt(dx * dx + dy * dy)
			var cov: float = clampf(R - d + 0.5, 0.0, 1.0)
			if cov <= 0.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var t: float = float(y) / float(H - 1)
			var c: Color
			if float(y) >= float(H) - LIP_PX:
				c = lip                                   # ALT DUDAK
			else:
				c = top.lerp(bottom, pow(t, 0.85))        # dikey geçiş
				# ÜST İÇ PARLAKLIK: ilk birkaç satır ışık alır
				var hl: float = clampf(1.0 - float(y) / 7.0, 0.0, 1.0)
				c = c.lerp(Color(1, 1, 1, 1), hl * 0.30)
			# SAYDAMLIK KORUNUR: `c.a = cov` yazmak KAYNAK rengin alfasını EZİYORDU.
			# "ghost" stili %6 opaklık ister ama doku %100 opak çıkıyordu — menüdeki
			# ‹ › düğmeleri beyaz bloklar hâlinde görünüyordu. Doğrusu kaynağın
			# alfasını kapsama ile ÇARPMAK.
			c.a *= cov
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[key] = tex
	return tex

static func _sb(top: Color, bottom: Color, lip: Color) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = body_texture(top, bottom, lip)
	# 9-parça: köşeler esnemez, orta bölge esner
	# MARJLAR KÜÇÜK DÜĞMEYE GÖRE: 34 px'lik köşe marjı 56 px genişlikteki ok
	# düğmelerinde taşıyor ve gövde bozuluyordu (34+34 = 68 > 56).
	sb.texture_margin_left = 22
	sb.texture_margin_right = 22
	sb.texture_margin_top = 22
	sb.texture_margin_bottom = 22
	return sb

## İKİNCİL GÖVDEYİ AKSANIN TONUNA BOYA — PARLAKLIĞI DEĞİŞTİRMEDEN.
##
## ── NEDEN BÖYLE (2026-10-30) ──────────────────────────────────────────────
## `apply_button` imzasında `accent` var ve "primary" dalı onu kullanıyordu;
## "secondary" dalı ise HİÇ OKUMUYORDU. Depodaki 23 çağrının 10'u o dala
## düşüyor ve onunun ONU DA anlamlı bir renk geçiriyor (bibo'larda `#FFC857`,
## night-hunt'ta `#F2C230`, bash HUD'unda `#FF6B57`, card-royale'de temanın
## masa rengi). Yani on çağrı yerinin ifade ettiği niyet sessizce yere
## düşüyordu — imzada duran ama okunmayan parametre, bu deponun en pahalı
## kusur sınıfı.
##
## NEDEN DOĞRUDAN `accent.darkened(...)` DEĞİL: ikincil gövdenin parlaklığı
## paletten geliyor ve ÖLÇÜLMÜŞ (yazı kontrastı 12,70:1). Aksanı doğrudan
## koyultmak o ölçümü çöpe atardı; 0,50 koyultmada `#FFD166` 4,43:1'e düşüyor,
## yani eşiğin ALTINA. Bu yüzden aksandan yalnız TON ve DOYGUNLUK alınır,
## PARLAKLIK tabandan korunur. Ölçüldü: altı gerçek aksanın hepsinde yazı
## kontrastı 9,13–12,64:1 — paletin kendi değeriyle aynı bantta.
##
## Doygunluk 0,55: aksan okunur ama koyu gövdede çiğ durmaz. Doygunluğu
## olmayan bir aksan (gri/beyaz/siyah) taşınacak ton içermez, taban korunur.
static func _aksan_tonu(taban: Color, accent: Color, doygunluk := 0.55) -> Color:
	if accent.s <= 0.02:
		return taban
	return Color.from_hsv(accent.h, clampf(accent.s * doygunluk, 0.0, 1.0),
			taban.v, taban.a)


## Düğmeye kit dilini uygular.
##   kind: "primary" (birincil eylem) · "secondary" · "ghost" (yalnız yazı)
##
## `accent` ÜÇ DALIN İKİSİNDE OKUNUR: "primary" gövdeyi doğrudan ondan kurar,
## "secondary" gövdenin TONUNU ondan alır (parlaklık paletten). "ghost" kasıtlı
## olarak nötrdür — yalnız yazı düğmesi, aksan taşımaz.
static func apply_button(b: Button, accent: Color, kind := "secondary",
		font: Font = null, font_size := 0) -> void:
	var fs := font_size
	if fs <= 0:
		fs = TYPE_PRIMARY if kind == "primary" else TYPE_SECONDARY
	if font:
		b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", fs)
	b.add_theme_constant_override("outline_size", 0)

	var top: Color
	var bot: Color
	var lip: Color
	match kind:
		"primary":
			top = accent.lightened(0.26)
			bot = accent
			lip = accent.darkened(0.42)
			# Birincil düğme yazısı: vurgu üstünde okunacak koyu ton.
			# Eski sabit #1A1024 de bir mor-siyahtı.
			var pyazi := _p("golge", Color("#1A1024"))
			b.add_theme_color_override("font_color", pyazi)
			b.add_theme_color_override("font_hover_color", pyazi)
			b.add_theme_color_override("font_pressed_color", pyazi)
		"ghost":
			top = Color(1, 1, 1, 0.06)
			bot = Color(1, 1, 1, 0.03)
			lip = Color(1, 1, 1, 0.10)
			# Hayalet düğme perdelenmiş sahnenin üstünde durur; yazısı bu yüzden
			# `metin` DEĞİL `metin_perde` rolünden gelir (bkz. palet.py gerekçesi).
			b.add_theme_color_override("font_color", _p("metin_perde", Color("#CFC6E8")))
		_:
			# İKİNCİL DÜĞME — palet varsa NÖTR rampadan, yoksa eski mor.
			# Eski sabitler (0.22,0.19,0.34) ton 253°'de bir mor ailesiydi ve
			# oyunun kendi paletiyle hiç kesişmiyordu.
			#
			# Gövde sonra AKSANIN TONUNA boyanır (`_aksan_tonu`, gerekçesi
			# orada). Parlaklık değişmez, yani paletin ölçülmüş kontrastı
			# birebir korunur; değişen yalnız düğmenin hangi aileye ait
			# göründüğü. Yazı rengi paletten gelmeye devam eder.
			top = _aksan_tonu(_p("dugme_ikincil_ust", Color(0.22, 0.19, 0.34, 0.96)), accent)
			bot = _aksan_tonu(_p("dugme_ikincil", Color(0.15, 0.13, 0.25, 0.96)), accent)
			lip = _aksan_tonu(_p("dugme_ikincil", Color(0.09, 0.08, 0.16, 0.98)), accent).darkened(0.38)
			var yazi := _p("dugme_ikincil_yazi", Color("#EDE7FF"))
			b.add_theme_color_override("font_color", yazi)
			b.add_theme_color_override("font_hover_color", yazi.lightened(0.25))
			b.add_theme_color_override("font_pressed_color", yazi.lightened(0.25))

	var normal := _sb(top, bot, lip)
	# İÇERİK DUDAĞIN ÜSTÜNDE DURSUN: yazı ortalanınca dudağa doğru kayıyor
	normal.content_margin_bottom = LIP
	b.add_theme_stylebox_override("normal", normal)

	var hover := _sb(top.lightened(0.10), bot.lightened(0.10), lip)
	hover.content_margin_bottom = LIP
	b.add_theme_stylebox_override("hover", hover)

	# BASILI: dudak incelir + içerik aşağı iner → düğme fiziksel olarak OTURUR
	var pressed := _sb(top.darkened(0.06), bot.darkened(0.06), lip)
	pressed.content_margin_top = LIP
	pressed.content_margin_bottom = 0
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("disabled", _sb(
		_pasif(0.00), _pasif(0.22), _pasif(0.45)))

	# BASINCA AŞAĞI KAY: gövde dudağın içine gömülür (ölçek küçültmek yerine)
	if not b.button_down.is_connected(_press_down):
		b.button_down.connect(_press_down.bind(b))
		b.button_up.connect(_press_up.bind(b))

## ── BASIŞ ZANAATI ──────────────────────────────────────────────────────────
##
## ESKİ HÂLİ: basınca düğme 5 px aşağı kayıyor, bırakınca geri dönüyordu.
## Ticari mobil arayüzde basış DÖRT şeyi birden yapar ve dördü de ayrı iş görür:
##
##   1. ANINDA ÖLÇEK KÜÇÜLMESİ — tween YOK. Basışın görsel karşılığı gecikirse
##      arayüz "ağır" hissedilir; tepki 0 ms olmalı. Yalnız DÖNÜŞ animasyonlu.
##   2. GÖVDE DUDAĞININ YUTULMASI — düğme fiziksel olarak çöker (mevcut davranış).
##   3. YAYLANARAK DÖNÜŞ — hedefi aşıp oturur. Tam hedefte kilitlenen dönüş
##      mekanik okur; aşma "malzeme" hissi verir.
##   4. PARLAMA — bırakma anında kısa bir aydınlanma. Dokunmanın KAYDEDİLDİĞİNİ
##      söyler; özellikle dokunmatik ekranda parmak düğmeyi kapattığı için
##      görsel onay parmağın çevresinden okunmalı.
##
## Ölçek merkezi düğmenin ortası olmalı, yoksa düğme köşesinden büzülür.
## ── TABAN KONUM BİR KEZ YAZILIR, BIRAKIŞTA TÜKETİLİR ───────────────────────
##
## Eski hâli `ui_y0`'ı HER basışta koşulsuz yazıyordu — yani düğme o an
## neredeyse orayı "dinlenme konumu" ilan ediyordu. İki senaryoda yanlış:
##
##   A. Dönüş tween'i (0,16 sn) bitmeden gelen basışta `position.y` tween
##      ORTASINDA bir ara değerdir. ÖLÇÜLDÜ: 2/6/20/40 hızlı basışta kayma
##      2,0 / 1,7 / 1,4 / 1,5 px — birikmiyor ama ~2 px'lik sabit bir
##      noktaya oturuyor ve orada kalıyor.
##   B. Düğme BASILIYKEN gizlenirse `button_up` hiç gelmez; bir sonraki
##      basış zaten kaymış konumu taban alır. ÖLÇÜLDÜ: TAM 5 px (= LIP/2),
##      kalıcı. bibo-market'te gerçek — SAT düğmesi `hud_market._process`
##      içinde seçime göre her kare gizlenip gösteriliyor.
##
## Bedeli hizalama: aynı satırdaki düğmelerden biri dokunulup öteki
## dokunulmayınca satır eğri durur. Sessiz kusur: hata yok, test yoktu.
##
## Düzeltme üç parça: (1) taban YALNIZ yoksa yazılır, (2) bırakışta
## TÜKETİLİR, (3) uçuştaki dönüş tween'i yeni basışta öldürülür — yoksa
## eski tween ölçeği 1.0'a çekerken yeni basış 0,955 yazıyor ve ikisi
## birbiriyle dövüşüyor. Konum da artık tabandan MUTLAK hesaplanıyor
## (`+=` değil), böylece ikinci basış çift kaydırma yapamaz.
static func _press_down(b: Button) -> void:
	# TABAN YALNIZ YOKSA YAZILIR. Varsa, dönüş hâlâ uçuşta demektir ve o
	# andaki `position.y` bir ARA DEĞERDİR — onu taban yazmak kaymanın
	# kaynağıydı.
	if not b.has_meta("ui_y0"):
		b.set_meta("ui_y0", b.position.y)
	if b.has_meta("ui_tw"):
		var tw_eski = b.get_meta("ui_tw")
		if tw_eski is Tween and (tw_eski as Tween).is_valid():
			(tw_eski as Tween).kill()
		b.remove_meta("ui_tw")
	b.pivot_offset = b.size * 0.5
	# MUTLAK, `+=` DEĞİL: bırakış kaçırılmışsa `+=` ikinci kez kaydırırdı.
	b.position.y = float(b.get_meta("ui_y0")) + float(LIP) * 0.5
	# ANINDA: tween kullanılmıyor. Basış tepkisi gecikmemeli.
	b.scale = Vector2(0.955, 0.94)
	# ── TİTREŞİM ARTIK AYARA SAYGILI (2026-10-31) ──────────────────────────
	#
	# ESKİ HÂLİ: `if OS.has_feature("mobile"): Input.vibrate_handheld(12)`
	# Ayara HİÇ bakmıyordu. Bu dosya YEDİ oyuna kopyalanmış durumda, yani
	# ayarlardan "TİTREŞİM: KAPALI" seçen oyuncunun telefonu yedi oyunun HER
	# DÜĞME BASIŞINDA titriyordu. Ayarın yalan söylediği en sık yol buydu ve
	# oyuncunun gördüğü ilk şey menüdür — yani kusur ilk on saniyede görünür.
	#
	# Elle yazılan 12 ms de ölçeğe bağlandı (`haptik_hafif` = 10 ms): düğme
	# basışı ölçeğin EN HAFİF kademesidir, kendi sabitini taşımamalı.
	#
	# ⚠ NEDEN `Hareket` VE NEDEN BURADAN ÇAĞRILIYOR: `UiKit` statik işlevlerden
	# oluşan bir `RefCounted`; ne ağacı ne autoload erişimi var. Nöbetçiyi
	# buraya yazmak `Engine.get_main_loop()` numarasını YEDİ KOPYAYA birden
	# dağıtmak olurdu. `Hareket` ise sekiz oyunun hepsinde duruyor
	# (aurora-2048'de `ui_kit.gd` YOK, `hareket.gd` VAR) ve şiddet ölçeğini
	# zaten o taşıyor. Gerekçenin tamamı `hareket.gd` → HAPTİK GEÇİDİ başlığında.
	Hareket.dokun("hafif")

static func _press_up(b: Button) -> void:
	if not b.has_meta("ui_y0"):
		return
	var y0: float = float(b.get_meta("ui_y0"))
	b.pivot_offset = b.size * 0.5
	var tw := b.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(b, "position:y", y0, 0.16) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# ÖLÇEK AŞARAK OTURUR: 0.955 → 1.03 → 1.00. Elastik geçiş bunu tek adımda
	# verir ve "yaylandı" hissi buradan gelir.
	tw.tween_property(b, "scale", Vector2.ONE, 0.26) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	b.set_meta("ui_tw", tw)
	# ── TABAN DÖNÜŞ BİTİNCE TÜKETİLİR, BIRAKIŞ ANINDA DEĞİL ────────────
	# İlk denemede `ui_y0` burada hemen siliniyordu ve kayma BÜYÜDÜ
	# (1,8 → 10,7 px): dönüş hâlâ uçuşurken gelen basış tabanı yok bulup
	# ara değeri yeni taban yazıyordu. Taban, düğme gerçekten dinlenme
	# konumuna OTURANA KADAR yaşamalı. Dönüş tamamlanınca silinmesi,
	# yerleşim düğmeyi sonradan taşırsa bir sonraki basışın taze ölçmesini
	# sağlar — iki gereksinim de böyle karşılanıyor.
	var bitti := func() -> void:
		if not is_instance_valid(b):
			return
		if b.has_meta("ui_y0"):
			b.remove_meta("ui_y0")
		if b.has_meta("ui_tw"):
			b.remove_meta("ui_tw")
	tw.finished.connect(bitti, CONNECT_ONE_SHOT)
	_parlama(b)


## Bırakma parlaması — düğmenin üstünde kısa, yumuşak bir aydınlanma.
static func _parlama(b: Button) -> void:
	var r := ColorRect.new()
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.color = Color(1, 1, 1, 0.30)
	b.add_child(r)
	var t := r.create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_property(r, "color:a", 0.0, 0.22)
	t.tween_callback(r.queue_free)


## ── ÇİZİLMİŞ İKON SETİ ─────────────────────────────────────────────────────
##
## Arayüzde ikon yerine metin ya da emoji kullanmak, o arayüzün "yapılmadığını"
## anlatır. Bu set ikonları KODLA çizer: ölçekten bağımsız keskin, tek renkli,
## paletle uyumlu ve sıfır varlık dosyası.
##
## Tasarım kuralları: tek çizgi kalınlığı (stroke), yuvarlatılmış uçlar, 24x24
## kadrana oturan silüet, dolgu yerine çizgi (mobilde küçük boyutta okunur).
const IKONLAR := ["oyna", "duraklat", "ayar", "ses", "sessiz", "geri", "kapat",
				  "yeniden", "kilit", "yildiz", "kalp", "jeton", "artı", "onay"]


static func ikon(ad: String, boyut := 48, renk := Color.WHITE) -> ImageTexture:
	var im := Image.create(boyut, boyut, false, Image.FORMAT_RGBA8)
	im.fill(Color(0, 0, 0, 0))
	var s := float(boyut)
	var kalinlik: float = maxf(s * 0.085, 2.0)
	match ad:
		"oyna":
			_ucgen(im, Vector2(s * 0.34, s * 0.24), Vector2(s * 0.34, s * 0.76),
				   Vector2(s * 0.76, s * 0.5), renk)
		"duraklat":
			# ÇUBUK KALINLIĞI: 1.6× ince kaldı, ekranda soluk okundu.
			# Duraklat ikonu küçük boyutta da net görünmeli — mobilde bu düğme
			# genellikle ekranın en küçük dokunma hedefidir.
			_kutu(im, s * 0.30, s * 0.24, kalinlik * 2.4, s * 0.52, renk)
			_kutu(im, s * 0.56, s * 0.24, kalinlik * 2.4, s * 0.52, renk)
		"kapat":
			_cizgi(im, Vector2(s * 0.30, s * 0.30), Vector2(s * 0.70, s * 0.70), kalinlik, renk)
			_cizgi(im, Vector2(s * 0.70, s * 0.30), Vector2(s * 0.30, s * 0.70), kalinlik, renk)
		"onay":
			_cizgi(im, Vector2(s * 0.26, s * 0.52), Vector2(s * 0.44, s * 0.70), kalinlik, renk)
			_cizgi(im, Vector2(s * 0.44, s * 0.70), Vector2(s * 0.76, s * 0.30), kalinlik, renk)
		"artı":
			_cizgi(im, Vector2(s * 0.5, s * 0.26), Vector2(s * 0.5, s * 0.74), kalinlik, renk)
			_cizgi(im, Vector2(s * 0.26, s * 0.5), Vector2(s * 0.74, s * 0.5), kalinlik, renk)
		"geri":
			_cizgi(im, Vector2(s * 0.62, s * 0.26), Vector2(s * 0.34, s * 0.5), kalinlik, renk)
			_cizgi(im, Vector2(s * 0.34, s * 0.5), Vector2(s * 0.62, s * 0.74), kalinlik, renk)
		"yildiz":
			_yildiz(im, Vector2(s * 0.5, s * 0.5), s * 0.34, s * 0.15, renk)
		"kalp":
			_kalp(im, Vector2(s * 0.5, s * 0.54), s * 0.34, renk)
		"jeton":
			_halka_ikon(im, Vector2(s * 0.5, s * 0.5), s * 0.32, kalinlik, renk)
			_halka_ikon(im, Vector2(s * 0.5, s * 0.5), s * 0.16, kalinlik * 0.7, renk)
		# ── BEŞ İKON BİLDİRİLMİŞTİ AMA ÇİZİLMİYORDU (düzeltildi 2026-11-22) ──
		# `IKONLAR` sabiti on dört ad sayıyor; `match` yalnız DOKUZUNU
		# çiziyordu. Kalan beşi (`ayar` · `ses` · `sessiz` · `yeniden` ·
		# `kilit`) aşağıdaki `_` dalına düşüp **düz bir halka** olarak
		# çiziliyordu. Somut sonuç: card-royale hub'ında kilitli temanın
		# üstündeki "kilit" nişanı kilit değil daire görünüyordu — oysa o
		# nişan tam olarak "kilitli tema açık olandan ayırt edilemiyordu"
		# kusurunu kapatmak için eklenmişti. Bildirilmiş ama çizilmeyen ad,
		# dizgeyle çağrılan her aramada olduğu gibi SESSİZCE yedeğe düşer
		# (`umuty-dizge-rol-yedegi`).
		"kilit":
			# Gövde + üstünde kilit kolu (shackle). Dolu gövde küçük boyutta
			# halkadan ayırt edilir; kol çizgi olarak kalır.
			_dolu_dikdortgen(im, Rect2(s * 0.28, s * 0.46, s * 0.44, s * 0.34), renk)
			_cizgi(im, Vector2(s * 0.37, s * 0.46), Vector2(s * 0.37, s * 0.34),
				   kalinlik, renk)
			_cizgi(im, Vector2(s * 0.63, s * 0.46), Vector2(s * 0.63, s * 0.34),
				   kalinlik, renk)
			_cizgi(im, Vector2(s * 0.37, s * 0.34), Vector2(s * 0.5, s * 0.26),
				   kalinlik, renk)
			_cizgi(im, Vector2(s * 0.63, s * 0.34), Vector2(s * 0.5, s * 0.26),
				   kalinlik, renk)
		"ayar":
			# Dişli yerine üç kaydırıcı: küçük boyutta dişli lapa olur.
			for k in 3:
				var yy := s * (0.30 + 0.20 * float(k))
				_cizgi(im, Vector2(s * 0.24, yy), Vector2(s * 0.76, yy),
					   kalinlik * 0.9, renk)
				var tx := s * (0.38 + 0.16 * float((k + 1) % 3))
				_dolu_dikdortgen(im, Rect2(tx - kalinlik, yy - kalinlik * 1.9,
						kalinlik * 2.0, kalinlik * 3.8), renk)
		"ses":
			_ucgen(im, Vector2(s * 0.40, s * 0.36), Vector2(s * 0.40, s * 0.64),
				   Vector2(s * 0.22, s * 0.50), renk)
			_dolu_dikdortgen(im, Rect2(s * 0.22, s * 0.40, s * 0.18, s * 0.20), renk)
			_cizgi(im, Vector2(s * 0.52, s * 0.38), Vector2(s * 0.58, s * 0.50),
				   kalinlik * 0.8, renk)
			_cizgi(im, Vector2(s * 0.58, s * 0.50), Vector2(s * 0.52, s * 0.62),
				   kalinlik * 0.8, renk)
			_cizgi(im, Vector2(s * 0.64, s * 0.32), Vector2(s * 0.72, s * 0.50),
				   kalinlik * 0.8, renk)
			_cizgi(im, Vector2(s * 0.72, s * 0.50), Vector2(s * 0.64, s * 0.68),
				   kalinlik * 0.8, renk)
		"sessiz":
			_ucgen(im, Vector2(s * 0.40, s * 0.36), Vector2(s * 0.40, s * 0.64),
				   Vector2(s * 0.22, s * 0.50), renk)
			_dolu_dikdortgen(im, Rect2(s * 0.22, s * 0.40, s * 0.18, s * 0.20), renk)
			# ⚠ ÇARPI, "ses"TEN AYIRAN TEK ŞEY OLMAMALI diye kalın çizilir:
			# iki ikon küçük boyutta karışırsa ayar düğmesi okunmaz olur.
			_cizgi(im, Vector2(s * 0.54, s * 0.38), Vector2(s * 0.78, s * 0.62),
				   kalinlik, renk)
			_cizgi(im, Vector2(s * 0.78, s * 0.38), Vector2(s * 0.54, s * 0.62),
				   kalinlik, renk)
		"yeniden":
			# Açık halka + ok ucu: "tekrar" anlamı yönden gelir.
			_yay_ikon(im, Vector2(s * 0.5, s * 0.5), s * 0.26, kalinlik, renk,
					  -2.4, 2.1)
			_ucgen(im, Vector2(s * 0.62, s * 0.18), Vector2(s * 0.84, s * 0.26),
				   Vector2(s * 0.64, s * 0.38), renk)
		_:
			# ⚠ BURAYA DÜŞEN AD BİR KUSURDUR, SÜSLEME DEĞİL. `IKONLAR`
			# listesinde olmayan bir ad verilmişse çağrı yeri yanlıştır;
			# halka "bir şey çizildi" der ama ne olduğunu söylemez.
			_halka_ikon(im, Vector2(s * 0.5, s * 0.5), s * 0.32, kalinlik, renk)
	return ImageTexture.create_from_image(im)


static func _nokta(im: Image, p: Vector2, r: float, c: Color) -> void:
	var x0 := int(maxf(p.x - r, 0.0))
	var x1 := int(minf(p.x + r, float(im.get_width() - 1)))
	var y0 := int(maxf(p.y - r, 0.0))
	var y1 := int(minf(p.y + r, float(im.get_height() - 1)))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var d := Vector2(float(x) + 0.5, float(y) + 0.5).distance_to(p)
			if d <= r:
				# KENAR YUMUŞATMA: keskin piksel merdiveni "ucuz" okur.
				var a: float = clampf(r - d, 0.0, 1.0)
				var mevcut := im.get_pixel(x, y)
				im.set_pixel(x, y, Color(c.r, c.g, c.b, maxf(mevcut.a, c.a * a)))


static func _cizgi(im: Image, a: Vector2, b: Vector2, w: float, c: Color) -> void:
	var n := int(maxf(a.distance_to(b), 1.0)) * 2
	for i in n + 1:
		_nokta(im, a.lerp(b, float(i) / float(n)), w * 0.5, c)


static func _kutu(im: Image, x: float, y: float, w: float, h: float, c: Color) -> void:
	_cizgi(im, Vector2(x + w * 0.5, y), Vector2(x + w * 0.5, y + h), w, c)


## ── DOLU ŞEKİL — ÇOKGEN TARAMASIYLA ───────────────────────────────────────
##
## ÖLÇÜLEN KUSUR: kalp, yıldız ve oyna üçgeni içlerini "kenardan merkeze ince
## çizgi yelpazesi" ile dolduruyordu. Yelpaze ARADA BOŞLUK BIRAKIR: üç ikonun
## da **en yüksek alfası 0.79 ve TAM OPAK PİKSELİ SIFIRDI**. Ekranda çizgili ve
## soluk çıkıyorlardı.
##
## Cihazda ölçüldü (bibo-bash, canlı sahne): kalpler kendi plakalarına karşı
## **1.12:1** kontrasttaydı — WCAG'ın grafik ölçütü 3.0:1. Yani oyuncu canını
## OKUYAMIYORDU. Aynı yardımcı bibo-tumble'ın CESARET yıldızlarını ve menü
## "oyna" üçgenini de çiziyor.
##
## Çözüm: nokta-çokgen içinde mi testiyle GERÇEK dolgu + kenarda yarım piksel
## yumuşatma. Sonuç tam opak ve kenarı düzgün.
static func _dolu_cokgen(im: Image, pts: PackedVector2Array, c: Color) -> void:
	if pts.size() < 3:
		return
	var mn := pts[0]
	var mx := pts[0]
	for v in pts:
		mn = Vector2(minf(mn.x, v.x), minf(mn.y, v.y))
		mx = Vector2(maxf(mx.x, v.x), maxf(mx.y, v.y))
	var x0: int = maxi(int(floor(mn.x)) - 1, 0)
	var y0: int = maxi(int(floor(mn.y)) - 1, 0)
	var x1: int = mini(int(ceil(mx.x)) + 1, im.get_width() - 1)
	var y1: int = mini(int(ceil(mx.y)) + 1, im.get_height() - 1)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			# 2×2 örnekleme: kenar pikselleri kısmi alfa alır (yumuşatma).
			var vur := 0
			for oy in [0.25, 0.75]:
				for ox in [0.25, 0.75]:
					if Geometry2D.is_point_in_polygon(Vector2(float(x) + ox, float(y) + oy), pts):
						vur += 1
			if vur == 0:
				continue
			var a: float = float(vur) / 4.0
			var eski := im.get_pixel(x, y)
			var yeni := Color(c.r, c.g, c.b, maxf(eski.a, c.a * a))
			im.set_pixel(x, y, yeni)


static func _ucgen(im: Image, a: Vector2, b: Vector2, cc: Vector2, c: Color) -> void:
	_dolu_cokgen(im, PackedVector2Array([a, b, cc]), c)


static func _yildiz(im: Image, m: Vector2, dis: float, ic: float, c: Color) -> void:
	var pts: Array = []
	for i in 10:
		var a := -PI * 0.5 + float(i) * PI / 5.0
		var r: float = dis if i % 2 == 0 else ic
		pts.append(m + Vector2(cos(a), sin(a)) * r)
	var pv := PackedVector2Array()
	for v in pts:
		pv.append(v as Vector2)
	_dolu_cokgen(im, pv, c)


static func _kalp(im: Image, m: Vector2, r: float, c: Color) -> void:
	var n := 60
	var pts: Array = []
	for i in n:
		var t := float(i) / float(n) * TAU
		# klasik kalp parametrik denklemi
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		pts.append(m + Vector2(x, y) * (r / 17.0))
	var pv := PackedVector2Array()
	for v in pts:
		pv.append(v as Vector2)
	_dolu_cokgen(im, pv, c)


## Dolu dikdörtgen — `_kutu` çizgi tabanlı olduğu için ayrı.
static func _dolu_dikdortgen(im: Image, r: Rect2, c: Color) -> void:
	_dolu_cokgen(im, PackedVector2Array([
			r.position, r.position + Vector2(r.size.x, 0.0),
			r.position + r.size, r.position + Vector2(0.0, r.size.y)]), c)


## Yay (açık halka) — `_halka_ikon`un açı aralıklı hâli.
static func _yay_ikon(im: Image, m: Vector2, r: float, w: float, c: Color,
					  bas: float, bit: float) -> void:
	var n := int(maxf(r * 8.0, 24.0))
	var onceki := Vector2.ZERO
	for i in range(n + 1):
		var t := bas + (bit - bas) * (float(i) / float(n))
		var p := m + Vector2(cos(t), sin(t)) * r
		if i > 0:
			_cizgi(im, onceki, p, w, c)
		onceki = p

static func _halka_ikon(im: Image, m: Vector2, r: float, w: float, c: Color) -> void:
	var n := int(maxf(r * 8.0, 24.0))
	for i in n:
		var a := float(i) / float(n) * TAU
		_nokta(im, m + Vector2(cos(a), sin(a)) * r, w * 0.5, c)

## Menünün arkasına koyu perde — yazı canlı dünyayla boğuşmasın.
static func scrim(parent: Control, strength := 0.62) -> ColorRect:
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.color = perde_renk(strength)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.z_index = -1
	parent.add_child(r)
	parent.move_child(r, 0)
	return r

## ── İKON SATIRI ────────────────────────────────────────────────────────────
##
## Can, cesaret, yıldız gibi SAYILABİLİR durumlar metin karakteriyle
## ("♥♥♥·· " gibi) gösteriliyordu. Üç sorunu var: yazı tipine bağlı (bazı
## tiplerde glif yok, kutu çıkıyor), boyut ve hizası metin satırına esir, ve
## dolu/boş ayrımı ancak farklı KARAKTERLE yapılabiliyor — oysa doğru ayrım
## aynı şeklin SOLUK hâlidir.
##
## Bu yardımcı bir kutu içinde ikon dizisi kurar ve `guncelle` ile doldurur.
## Dolu ikonlar tam renkte, boşlar aynı şeklin %22 saydam hâli — göz "kaç tane
## var" ve "kaç tane olabilir" sorularını tek bakışta cevaplar.
static func ikon_satiri(parent: Node, ad: String, toplam: int, boyut := 30,
						renk := _p("vurgu", Color("#FF6B57")), aralik := 4,
						plaka := true) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", aralik)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex := ikon(ad, boyut * 2, renk)      # 2× çözünürlük: ölçekte keskin
	for i in toplam:
		var r := TextureRect.new()
		r.texture = tex
		r.custom_minimum_size = Vector2(boyut, boyut)
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(r)
	parent.add_child(box)
	# ARKA PLAKA: bu ikonlar CANLI OYUN DÜNYASININ üstünde duruyor. Oturumun
	# başında aynı sorunu metin okumaları için ölçüp düzeltmiştik (WCAG 4.5:1);
	# ikon da aynı kurala tabidir — parlak bir sahnede kırmızı kalp kaybolur.
	# PLAKA KUTUNUN ÇOCUĞU DEĞİL, KARDEŞİ OLMALI.
	#
	# İlk denemede `ColorRect`i `HBoxContainer`ın içine koydum; kap onu bir
	# yerleşim öğesi sayıp ikonlar arasına yerleştirdi — arka plan olmadı,
	# kalpler arasında boşluk açtı. Kap sınıfları TÜM çocuklarını dizer;
	# arka plan öğesi kabın DIŞINDA ve ARKASINDA durmalı.
	# ── PLAKA KÖŞESİZ `ColorRect` DEĞİL, KİT DİLİNDE `Panel` ──────────────
	#
	# SAYILDI (2026-10-02): bibo-bash'in oyun içi HUD karesinde AYNI ANDA
	# dört ayrı kutu dili görünüyordu — r14 etiket plakası, bu KÖŞESİZ kalp
	# plakası, r18 duyuru plakası ve dokulu düğme gövdesi. Dördünün aynı
	# karede durması, "tasarım sistemi yok" hissinin tam kaynağı.
	# bibo-tumble'da da aynısı (CESARET yıldız satırı); bibo-dash `plaka`yı
	# kapatarak kaçınmış ama o da ikonları zeminsiz bırakıyor.
	#
	# Çözüm plakayı KALDIRMAK değil (ikonlar canlı 3B dünyanın üstünde,
	# zemin okunurluk için gerekli) — onu KİT DİLİNE sokmak. `panel_style`
	# ile tek yerden geliyor; yarıçap, gölge ve iç boşluk HUD etiket
	# plakasıyla artık birebir aynı. Yedi oyunda tek değişiklikle düzelir.
	#
	# Karartma değeri ÖLÇÜLMÜŞ haliyle korunuyor: 0.55 alfa.
	if plaka:
		var arka := Panel.new()
		arka.add_theme_stylebox_override(
			"panel", panel_style(perde_renk(0.55), "plate"))
		arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
		arka.size = Vector2(float(toplam) * (float(boyut) + float(aralik)) + 12.0,
							float(boyut) + 12.0)
		parent.add_child(arka)
		parent.move_child(arka, box.get_index())
		box.set_meta("ui_plaka", arka)
	return box


## Satırı doldur. `dolu` kadar ikon tam renkte, gerisi soluk.
##
## Plaka kutunun kardeşi olduğu için konumu buradan izlenir — çağıran taraf
## kutuyu taşıdığında plaka geride kalmasın.
static func ikon_satiri_guncelle(box: HBoxContainer, dolu: int) -> void:
	if box == null or not is_instance_valid(box):
		return
	if box.has_meta("ui_plaka"):
		var arka = box.get_meta("ui_plaka")
		if is_instance_valid(arka):
			(arka as Control).position = box.position - Vector2(6.0, 6.0)
	for i in box.get_child_count():
		var r := box.get_child(i) as TextureRect
		if r == null:
			continue
		r.modulate = Color(1, 1, 1, 1.0) if i < dolu else Color(1, 1, 1, 0.22)
