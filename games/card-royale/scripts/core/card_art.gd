class_name CardArt
extends Control
## The heart of Card Royale: a playing card drawn entirely in code — no image assets.
## Crisp at any size, fully themeable, one renderer for all ~50 games. Suit symbols are
## real parametric shapes (heart curve, spade, club, diamond); pip layouts follow the
## classic arrangement; A/J/Q/K get their own compositions. face_down draws a themed back.

# ---- palette (themeable later via set_palette) ----
static var FACE_BG := Color("#FBF8F0")
static var RED := Color("#D83A34")
static var BLACK := Color("#23262E")
static var BORDER := Color("#E3DCCC")
static var BACK := Color("#12414F")
static var BACK_ACCENT := Color("#46C2D2")
## ── KART ARKASI MOTİFİ: İKİNCİ ALGISAL EKSEN ───────────────────────────────
## Salon rengi tek başına yetmez. Bu depoda ölçülmüş kural: ton farkı 0,04'ün
## (14,4°) altındaysa insan gözü ayırt EDEMEZ; 104 kozmetik ilk üretimde tam
## bu yüzden birbirine benzemişti. Kart arkası da 8 salonda yalnız renkle
## ayrılsaydı oyuncu salon değiştirdiğini fark etmezdi.
##
## Motif GEOMETRİDİR: ağ deseni, merkez şekli ve köşe süsü birlikte değişir.
## Renk hiç değişmese bile iki motif bir bakışta ayrılır.
static var BACK_MOTIF := 0
## Desen yoğunluğu: ağ adımını ve motif tekrarını ölçekler. 1,0 = dengeli.
## Geometri ile birlikte ikinci BİÇİM eksenidir — renk çıkarılsa bile
## 8 motif × 5 yoğunluk = 40 farklı arka kalır.
static var BACK_DENSITY := 1.0

## ── KART YÜZÜ BİÇİMİ ───────────────────────────────────────────────────────
## Kart yüzünün işi süslenmek değil OKUNMAK: oyuncu elini yelpaze tuttuğunda
## yalnız köşe indeksini görür ve rütbeyi ile türü ORADAN okur. Bu yüzden
## sekiz yüz biçimi süsleme ekseninde değil OKUNURLUK ekseninde ayrılıyor:
## indeksin boyu, kaç köşede olduğu, pip düzeni ve türün renkle mi yoksa
## yalnız şekille mi ayrıldığı.
##
##   0 klasik      iki köşe indeks · klasik pip düzeni (özgün görünüm)
##   1 iri indeks  büyük köşe indeksi, küçük pip — az gören oyuncu
##   2 dört köşe   dört köşede indeks — yelpaze hangi yöne açılırsa açılsın
##   3 minimal     pip yok, ortada büyük rütbe+tür — en sade
##   4 çerçeve     iç cetvelli, indeks çerçeve içinde
##   5 dört renk   HER TÜR AYRI RENK — kupa/karo karışmasını bitirir
##   6 dev orta    ortada devasa tür simgesi, küçük indeks
##   7 dizgi       rütbe iri rakam, tür küçük — tipografik
##
## `dört renk` bir süs değil erişilebilirlik kazancıdır: klasik destede kupa
## ve karo AYNI KIRMIZI olduğu için kırmızı-yeşil renk körü olmayan
## oyuncular bile hızlı oyunda karıştırır. Dört renkli deste bunun bilinen
## çözümüdür.
static var FACE_STYLE := 0

## Dört renkli deste paleti: maça · kupa · sinek · karo.
## Tonları birbirinden uzak seçildi; `dört renk` biçimi bunu kullanır.
const DORT_RENK := [Color("#23262E"), Color("#D83A34"),
					Color("#1E7A46"), Color("#1F5FC0")]

static var _font: Font
static var _heart_cache: PackedVector2Array
static var _spade_cache: PackedVector2Array

var card: PlayingCard

# ---- DOKU ATLASI: kart vektör çizimini kareden kareye tekrar etmemek için ------------
## ÖLÇÜLEN SORUN: kartlar `_draw()` ile vektör olarak çiziliyor. Komutlar önbelleklense de
## HER KARE GPU'ya yeniden gönderiliyor — Spider'da 1992 çizim çağrısı / 8.37 ms.
## Deney (kart çizimi tek düz dikdörtgene indirildi): 1.05 ms / 31 çağrı → kare maliyetinin
## **%87'si** kart vektör çizimi. Ayrıca 1/4 çözünürlük denemesinde süre DEĞİŞMEDİ (%0),
## yani darboğaz doldurma değil CPU tarafında komut sayısı.
##
## ÇÖZÜM: 52 yüz + 1 arka yüzü TEK SubViewport'ta bir kez rasterleştir, sonra her kart tek
## dokulu dörtgen olarak çizilsin. Godot bunları toplu işler → çağrı sayısı düşer.
## Çizim kodu DEĞİŞMEZ: atlas da aynı `_draw_face`/`_draw_back` ile üretilir, üstelik
## kartın GERÇEK boyutunda — yani ölçek/bulanıklık farkı yok.
const ATLAS_PAD := 8.0        # gövde gölgesi (3.5, 5.0) kadar dışarı taşıyor; kırpılmasın
const ATLAS_COLS := 14        # 13 rütbe + arka yüz için 1 sütun

## BOYUTA GÖRE SÖZLÜK — "ilk boyut kazanır" kuralı YETERSİZDİ.
## Ölçüldü: Match3 kartları KARE (TW×TW) çiziyor; sahnedeki ilk kart farklı boyutta
## olduğu için atlas ona kilitleniyor ve ızgaranın 64 kartı doğrudan vektörle çiziliyordu
## → 841 çizim çağrısı / 4.06 ms, yani atlasın kazancı o sahneye hiç ulaşmıyordu.
## Artık her boyut kendi atlasını alır. ÜST SINIR var: bir sahne çok sayıda farklı boyut
## kullanırsa bellek şişmesin (her atlas ~3 MB); sınır dolunca kalanlar vektörle çizilir.
static var _atlases: Dictionary = {}      # "WxH" → Texture2D
static var _atlas_cells: Dictionary = {}  # "WxH" → Vector2
static var _atlas_stamp := ""
const ATLAS_MAX := 3
## Üretim tavanı: palet her karede değişirse sonsuz yeniden üretime düşmeyelim.
const BUILD_CAP := 8
static var _builds := 0
static var _atlas_busy := false
## ATLASIN İÇİNDEKİ kart mı? DÜĞÜM BAŞINA, statik DEĞİL.
## KÖK NEDEN (ölçüldü): bu bayrak önce statikti ve atlas üretilirken (~3 kare) AÇIK kalıyordu.
## O pencerede çizilen SAHNE kartları da "atlasın içindeymiş" sanılıp vektör yoluna düşüyor,
## üstelik `_ready()` onları `_live`'a EKLEMİYOR — dolayısıyla atlas hazır olunca gönderilen
## `queue_redraw()` onlara ulaşmıyor ve sahne ömrü boyunca vektörde kalıyorlar.
## Match3 tam olarak bunu yaşıyordu: 48 kart, 821 çizim çağrısı, atlasın hiçbir faydası yok
## (atlaslı 821 / atlassız 793 — fark yok). Klondike'ta kartlar pencereden ÖNCE çizildiği
## için sorun görünmüyordu; yani hata zamanlamaya bağlıydı ve sahneden sahneye değişiyordu.
var _in_atlas := false
static var _live: Array[CardArt] = []

## Palet parmak izi: tema değişince atlas GEÇERSİZ olur. Statik değişkenler sahne yeniden
## yüklense de yaşadığı için bu kontrol şart — aksi halde tema değiştirince eski renkli
## atlas kullanılmaya devam ederdi.
static func _palette_stamp() -> String:
	# MOTİF DE PARMAK İZİNE GİRER. Girmezse motif değişince atlas geçersiz
	# sayılmaz ve eski geometriyle çizilmiş kartlar kullanılmaya devam eder —
	# tema renklerinde yaşanan hatanın aynısı.
	return "%s|%s|%s|%s|%s|%s|%d|%.2f|%d" % [FACE_BG, RED, BLACK, BORDER, BACK,
		BACK_ACCENT, BACK_MOTIF, BACK_DENSITY, FACE_STYLE]

func set_card(c: PlayingCard) -> void:
	card = c
	queue_redraw()

## Atlası ÜRETEN yardımcı düğüm.
## NEDEN AYRI DÜĞÜM, `await` DEĞİL: ilk sürüm `await RenderingServer.frame_post_draw`
## kullanıyordu ve özel `SceneTree` sürücüsünde (QA sondası) coroutine ASLA geri dönmüyordu —
## atlas hiç üretilmedi, ölçüm hiç değişmedi ve hata da basılmadı (sessiz kilit).
## Ayrıca ilk sürüm üretimi `_draw()` içinden tetikliyordu; çizim sırasında ağaca düğüm
## eklemek Godot'ta güvenilir değil. Kare sayan sıradan bir `_process` her iki sorunu da
## ortadan kaldırır ve motor kipinden bağımsız çalışır.
class _AtlasBuilder extends Node:
	var vp: SubViewport
	var cell := Vector2.ZERO
	var _n := 0

	func _process(_d: float) -> void:
		_n += 1
		if _n < 3:               # SubViewport'un en az bir kez çizmesi için pay
			return
		var img: Image = null
		if is_instance_valid(vp) and vp.get_texture() != null:
			img = vp.get_texture().get_image()
		if img != null and img.get_width() > 0:
			CardArt._atlases[CardArt._key(cell)] = ImageTexture.create_from_image(img)
			CardArt._atlas_cells[CardArt._key(cell)] = cell
			CardArt._atlas_stamp = CardArt._palette_stamp()
		CardArt._atlas_busy = false
		for c in CardArt._live:
			if is_instance_valid(c):
				c.queue_redraw()
		if is_instance_valid(vp):
			vp.queue_free()
		queue_free()

func _ready() -> void:
	if not _in_atlas:
		_live.append(self)
		# ÜRETİMİ ÇİZİMDEN AYIR: `_draw()` içinde ağaç değiştirmek güvenilir değil.
		call_deferred("_request_atlas")

func _request_atlas() -> void:
	if card == null or size.x <= 0.0 or size.y <= 0.0:
		return
	# BAŞSIZ MODDA ATLAS ÜRETİLMEZ. Başsız sunucuda hiçbir şey çizilmediği için
	# `SubViewport`un dokusu nesne olarak var ama iç kaynağı boş; `get_image()`
	# çağrısı motorun içinden `Parameter "t" is null` hatası veriyor ve her
	# başsız testin çıktısını kirletiyordu. Atlas tamamen görsel bir hızlandırma;
	# mantık testleri ona bağlı değil. Ayrıca ürettiği ertelenmiş düğüm
	# yaratma/serbest bırakma trafiği testlerin zamanlamasını da oynatıyordu.
	if DisplayServer.get_name() == "headless":
		return
	var want := Vector2(roundf(size.x), roundf(size.y))
	if _atlas_busy:
		return
	if _atlas_stamp != _palette_stamp():
		_atlases.clear()                 # tema değişti → hepsi geçersiz
		_atlas_cells.clear()
	if _atlases.has(_key(want)):
		return
	if _atlases.size() >= ATLAS_MAX:
		return                           # bellek sınırı; bu boyut vektörle çizilir
	_build_atlas(want)

func _exit_tree() -> void:
	_live.erase(self)

static func _key(v: Vector2) -> String:
	return "%dx%d" % [int(v.x), int(v.y)]

func _atlas_region(cell: Vector2) -> Rect2:
	var cw := cell.x + ATLAS_PAD * 2.0
	var ch := cell.y + ATLAS_PAD * 2.0
	if card.face_up:
		return Rect2(float(card.rank - 1) * cw, float(card.suit) * ch, cw, ch)
	return Rect2(13.0 * cw, 0.0, cw, ch)

## Atlas bu boyut ve palet için hazır mı? Değilse bu kare doğrudan (vektör) çizilir.
## ÜRETİM BURADAN TETİKLENMEZ — `_ready()` içinde ertelenmiş olarak yapılır.
func _atlas_ready(w: float, h: float) -> bool:
	if _atlas_stamp != _palette_stamp():
		return false
	return _atlases.has(_key(Vector2(roundf(w), roundf(h))))

func _build_atlas(cell: Vector2) -> void:
	_atlas_busy = true
	_builds += 1
	var cw := cell.x + ATLAS_PAD * 2.0
	var ch := cell.y + ATLAS_PAD * 2.0
	var vp := SubViewport.new()
	vp.size = Vector2i(int(cw * float(ATLAS_COLS)), int(ch * 4.0))
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for suit in 4:
		for rank in range(1, 14):
			var a := CardArt.new()
			a.size = cell
			a.position = Vector2(float(rank - 1) * cw + ATLAS_PAD, float(suit) * ch + ATLAS_PAD)
			a._in_atlas = true      # kendi kendine bağımlılık olmasın: vektörle çizilsin
			a.set_card(PlayingCard.new(rank, suit, true))
			vp.add_child(a)
	var back := CardArt.new()
	back.size = cell
	back.position = Vector2(13.0 * cw + ATLAS_PAD, ATLAS_PAD)
	back._in_atlas = true
	back.set_card(PlayingCard.new(1, 0, false))
	vp.add_child(back)
	get_tree().root.add_child(vp)
	var b := _AtlasBuilder.new()
	# DURAKLATMADAN ETKİLENME: oyunlar menüde ağacı durduruyor; yapıcı işlemezse
	# `_atlas_busy` sonsuza dek açık kalır ve atlas hiç üretilmez.
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	vp.process_mode = Node.PROCESS_MODE_ALWAYS
	b.vp = vp
	b.cell = cell
	get_tree().root.add_child(b)

static func _get_font() -> Font:
	if _font == null and ResourceLoader.exists("res://assets/fonts/sora/Sora.ttf"):
		var fv := FontVariation.new()
		fv.base_font = load("res://assets/fonts/sora/Sora.ttf")
		fv.variation_opentype = {0x77676874: 720.0}   # 'wght' = 720 (bold indices read clean)
		_font = fv
	return _font

func _draw() -> void:
	if card == null:
		return
	var w := size.x
	var h := size.y
	# Atlas yolu: tek dokulu dörtgen. Hazır değilse (ilk kare, farklı boyut, tema değişimi)
	# doğrudan vektör çizimine düşülür — görüntü her iki yolda AYNIdır, tek fark maliyet.
	# KENDİ KENDİNİ ONARMA: atlas hazır değilse ÜRETİMİ YENİDEN İSTE.
	# ÖLÇÜLDÜ: Match3'te atlas "104x104" için üretiliyordu ama kartlar yine vektörle
	# çiziliyordu (811 çizim çağrısı; stub deneyi bunun %98'inin kart olduğunu gösterdi).
	# Kök neden: palet, atlas üretildikten SONRA yeniden uygulanıyor (kabuk/tema geç
	# bağlanıyor) → damga tutmuyor. Üretim yalnız `_ready()`'den isteniyordu, dolayısıyla
	# hiçbir kart bir daha istemiyor ve sahne ömrü boyunca vektörde kalıyordu.
	if not _in_atlas and w > 0.0 and h > 0.0 and not _atlas_ready(w, h) and not _atlas_busy:
		if _builds < BUILD_CAP:
			call_deferred("_request_atlas")
	if not _in_atlas and w > 0.0 and h > 0.0 and _atlas_ready(w, h):
		var cell := Vector2(roundf(w), roundf(h))
		draw_texture_rect_region(
			_atlases[_key(cell)],
			Rect2(-ATLAS_PAD, -ATLAS_PAD, w + ATLAS_PAD * 2.0, h + ATLAS_PAD * 2.0),
			_atlas_region(cell))
		return
	if card.face_up:
		_draw_face(w, h)
	else:
		_draw_back(w, h)

# ---- face -----------------------------------------------------------------

## ÖLÇEĞE DUYARLI DETAY (LOD) — kritik ders: oyunlar kartları 78-96px çiziyor, galeri ise
## 128-200px. Tüm ince detayı (figür, kâğıt dokusu, iç cetvel, çok katmanlı pip) küçük
## kartta çizmek OKUNAKLILIĞI ÖLDÜRÜYOR — çamura dönüyor. Küçükte sadelik + iri indeks,
## büyükte tam premium. Eşik 112px.
func _rich(w: float) -> bool:
	return w >= 112.0

func _draw_face(w: float, h: float) -> void:
	var rich := _rich(w)
	var rad := int(w * 0.11)
	_body_shadow(w, h, rad)                      # felt üstünde yükselme (premium derinlik)
	var body := StyleBoxFlat.new()
	body.bg_color = FACE_BG
	body.set_corner_radius_all(rad)
	body.border_color = BORDER
	body.set_border_width_all(2)
	draw_style_box(body, Rect2(Vector2.ZERO, Vector2(w, h)))
	if rich:
		_face_grain(w, h)                        # kâğıt dokusu (küçükte kir gibi görünür)
		_inner_rule(w, h, rad)                   # iç cetvel (küçükte üçüncü çizgi = gürültü)
	_gloss_top(w, h, rad, 0.14)                  # üst kaplama parlaması (içerik üstte → net)

	var yb: int = posmod(FACE_STYLE, 8)
	# DÖRT RENKLİ DESTE: kupa ve karo aynı kırmızıyı paylaşmayı bırakır.
	var col := RED if card.is_red() else BLACK
	if yb == 5:
		col = DORT_RENK[posmod(card.suit, 4)]

	# Köşe indeksi: iki köşe klasik, `dört köşe` biçiminde dördü de.
	# Yelpaze sola açılan bir oyuncu klasik destede üst-sol indeksi göremez;
	# dört köşe onu her iki yönde de okunur yapar.
	_draw_index(Vector2(w * 0.045, h * 0.045), w, col)
	draw_set_transform(Vector2(w, h), PI, Vector2.ONE)
	_draw_index(Vector2(w * 0.045, h * 0.045), w, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if yb == 2:
		draw_set_transform(Vector2(w, 0.0), 0.0, Vector2(-1.0, 1.0))
		_draw_index(Vector2(w * 0.045, h * 0.045), w, col)
		draw_set_transform(Vector2(0.0, h), 0.0, Vector2(1.0, -1.0))
		_draw_index(Vector2(w * 0.045, h * 0.045), w, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if yb == 4:
		# ÇERÇEVE: iç cetvel indeksi kart gövdesinden ayırır.
		draw_rect(Rect2(Vector2(w * 0.035, h * 0.030),
			Vector2(w * 0.22, h * 0.20)), Color(col, 0.30), false, 1.6)

	if card.rank == 1:
		_draw_ace(w, h, col)
	elif card.rank <= 10:
		if yb == 3:
			# MİNİMAL: pip yok. Ortada büyük rütbe + tür. En sade okuma:
			# sayı saymak yerine tek bir işaret okunur.
			var fm := _get_font()
			if fm:
				draw_string(fm, Vector2(0.0, h * 0.56), card.rank_label(),
					HORIZONTAL_ALIGNMENT_CENTER, w, int(w * 0.42), col)
			_draw_suit(Vector2(w * 0.5, h * 0.70), w * 0.16, card.suit, col)
		elif yb == 6:
			# DEV ORTA: tek devasa tür simgesi + küçük rütbe. Tür uzaktan
			# okunur, rütbe yakından.
			_draw_suit(Vector2(w * 0.5, h * 0.52), w * 0.40, card.suit,
				Color(col, 0.85))
			var f6 := _get_font()
			if f6:
				draw_string(f6, Vector2(0.0, h * 0.60), card.rank_label(),
					HORIZONTAL_ALIGNMENT_CENTER, w, int(w * 0.22), FACE_BG)
		elif yb == 7:
			# DİZGİ: rütbe iri rakam, tür küçük ve altında.
			var f7 := _get_font()
			if f7:
				draw_string(f7, Vector2(0.0, h * 0.58), card.rank_label(),
					HORIZONTAL_ALIGNMENT_CENTER, w, int(w * 0.46), col)
			_draw_suit(Vector2(w * 0.5, h * 0.74), w * 0.12, card.suit, col)
		else:
			# `iri indeks` biçiminde pip küçülür: dikkat köşeye toplanmalı.
			var olcek: float = 0.115 if yb == 1 else (0.145 if rich else 0.165)
			var ps := w * olcek
			for p in _pips(card.rank):
				_pip(Vector2(p.x * w, p.y * h), ps, col)
	elif rich:
		_draw_court(w, h, col)
	else:
		_draw_court_small(w, h, col)

## Küçük ölçekte COURT: ÇERÇEVE YOK — yalnız iri rütbe harfi + altında takım nişanı.
## KRİTİK: solitaire sütunlarında kartlar üst üste biner ve her karttan yalnız ÜST ~%21'lik
## şerit görünür. Panel çerçevesi (h*0.145'te başlıyordu) tam o şeridin içine düşüp her
## J/Q/K'da çirkin bir "⌐" kancası çiziyordu — sütunlar dağınık görünüyordu. Artık tüm
## içerik şeridin ALTINDA (h*0.34+), şeritte yalnız köşe indeksi kalır: temiz sütun.
func _draw_court_small(w: float, h: float, col: Color) -> void:
	var f := _get_font()
	var fs := int(w * 0.46)
	if f:
		draw_string(f, Vector2(0, h * 0.60), card.rank_label(),
			HORIZONTAL_ALIGNMENT_CENTER, w, fs, col)
	_draw_suit(Vector2(w * 0.5, h * 0.78), w * 0.19, card.suit, col)

## Kâğıt dokusu: seyrek, çok soluk noktalar. Düz renk yerine basılı karton hissi verir.
func _face_grain(w: float, h: float) -> void:
	var step := maxf(6.0, w * 0.07)
	var y := step
	var row := 0
	while y < h - step:
		var x := step * (0.5 if row % 2 == 0 else 1.0)
		while x < w - step * 0.5:
			draw_circle(Vector2(x, y), 0.7, Color(0.45, 0.40, 0.32, 0.05))
			x += step
		y += step
		row += 1

## İç cetvel: gövdenin biraz içinde ince çerçeve — gerçek kartların baskı kenarı.
func _inner_rule(w: float, h: float, rad: int) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.set_corner_radius_all(maxi(rad - 4, 2))
	sb.border_color = Color(BORDER.darkened(0.25), 0.55)
	sb.set_border_width_all(1)
	draw_style_box(sb, Rect2(4.5, 4.5, w - 9.0, h - 9.0))

## Gölgeli pip: ana şekil + altına koyu ton + üstüne ince parlama (düz tek renk yerine hacim).
func _pip(c: Vector2, s: float, col: Color) -> void:
	if not _rich(size.x):
		_draw_suit(c, s, card.suit, col)          # küçükte TEK katman = keskin siluet
		return
	_draw_suit(c + Vector2(0, s * 0.05), s, card.suit, col.darkened(0.32))
	_draw_suit(c, s, card.suit, col)
	_draw_suit(c - Vector2(s * 0.04, s * 0.06), s * 0.55, card.suit, Color(1, 1, 1, 0.16))

## AS: büyük süslü amblem — madalyon halkası + ışınlar + iri pip. (Eskiden yalnız büyük pip.)
func _draw_ace(w: float, h: float, col: Color) -> void:
	var c := Vector2(w * 0.5, h * 0.5)
	if not _rich(w):
		_pip(c, w * 0.46, col)                    # küçükte süs yok: tek iri, net amblem
		return
	var r := minf(w, h) * 0.30
	draw_arc(c, r * 1.28, 0.0, TAU, 48, Color(col.r, col.g, col.b, 0.30), maxf(1.0, w * 0.008), true)
	draw_arc(c, r * 1.40, 0.0, TAU, 48, Color(col.r, col.g, col.b, 0.16), maxf(1.0, w * 0.005), true)
	for i in 12:                                   # ışın taçları
		var a := TAU * float(i) / 12.0
		var d := Vector2(cos(a), sin(a))
		draw_line(c + d * r * 1.46, c + d * r * 1.62, Color(col.r, col.g, col.b, 0.22), maxf(1.0, w * 0.006), true)
	_pip(c, w * 0.44, col)

## KÖŞE İNDEKSİ — solitaire fanının GÖRÜNEN ŞERİDİNE sığmak zorunda.
## ÖLÇÜLEN HATA: tableau fan adımı 32px, eski indeks 38.6px yer istiyordu → takım nişanı
## üstteki kartın ALTINDA KALIYORDU (kullanıcı "kartlar üst üste biniyor" diye bunu gördü).
## Yeni yerleşim ~26px'e sığar: 32px şeritte 6px pay kalır, nişan her zaman görünür.
const _FAN_STRIP := 0.26        # kart yüksekliğinin bu oranı her koşulda görünür sayılır

func _draw_index(origin: Vector2, w: float, col: Color) -> void:
	var lbl := card.rank_label()
	var two := lbl.length() >= 2
	# İRİ İNDEKS: az gören oyuncu için köşe rakamı büyür. Pip küçüldüğü için
	# kart kalabalıklaşmaz — dikkat köşeye toplanır.
	var buyut: float = 1.34 if posmod(FACE_STYLE, 8) == 1 else 1.0
	var fs := int(w * (0.150 if two else 0.185) * buyut)
	var cw := w * 0.24
	var baseline := origin.y * 0.85 + w * 0.165   # sabit taban çizgisi (rütbeler hizalı kalır)
	var f := _get_font()
	if f:
		draw_string(f, Vector2(origin.x, baseline), lbl, HORIZONTAL_ALIGNMENT_CENTER, cw, fs, col)
	# nişan rütbenin hemen altında, sıkı: küçük kartta büyütülür (kupa/karo ayrımı için)
	var ss := w * (0.100 if _rich(w) else 0.118)
	_draw_suit(Vector2(origin.x + cw * 0.5, baseline + w * 0.062), ss, card.suit, col)

## COURT (J/Q/K) — gerçek kartlar gibi AYNALI YARIM FİGÜR.
## Eskiden yalnız çerçeve içinde büyük harf vardı; kartların "ucuz" görünmesinin ana sebebi
## buydu. Şimdi her yarıda taç/başlık + yüz + yaka + cüppe + tutulan nesne çizilir; alt yarı
## 180° döndürülür (klasik iskambil kompozisyonu).
func _draw_court(w: float, h: float, col: Color) -> void:
	var inset := Vector2(w * 0.115, h * 0.105)
	var rect := Rect2(inset, Vector2(w, h) - inset * 2.0)
	var panel := StyleBoxFlat.new()
	panel.bg_color = col.lightened(0.88).lerp(Color("#FBF6EC"), 0.42)   # sıcak fildişi taban (siyah takımda gri durmasın)
	panel.set_corner_radius_all(int(w * 0.05))
	panel.border_color = col
	panel.set_border_width_all(2)
	draw_style_box(panel, rect)
	var inner := StyleBoxFlat.new()
	inner.bg_color = Color(0, 0, 0, 0)
	inner.set_corner_radius_all(int(w * 0.04))
	inner.border_color = Color(col.r, col.g, col.b, 0.32)
	inner.set_border_width_all(1)
	draw_style_box(inner, rect.grow(-4.0))
	# iki yarı: üst dik, alt 180° döndürülmüş (kart nasıl tutulursa tutulsun doğru görünür)
	_court_half(rect, col)
	draw_set_transform(Vector2(w, h), PI, Vector2.ONE)
	_court_half(rect, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# ortadaki ayraç şerit + küçük takım nişanı
	var my := h * 0.5
	draw_line(Vector2(rect.position.x + 3, my), Vector2(rect.end.x - 3, my), Color(col.r, col.g, col.b, 0.45), 1.5)
	_draw_suit(Vector2(rect.position.x + w * 0.10, my), w * 0.075, card.suit, col)
	_draw_suit(Vector2(rect.end.x - w * 0.10, my), w * 0.075, card.suit, col)

## Bir yarım figür: rect'in ÜST yarısına çizer (alt yarı çağıran tarafından döndürülür).
func _court_half(rect: Rect2, col: Color) -> void:
	var w := rect.size.x
	var cx := rect.get_center().x
	var top := rect.position.y
	var skin := Color("#F6D9BE")
	var dark := col.darkened(0.30)
	var gold := Color("#D9A441")
	var rank := card.rank

	# --- cüppe (omuzlar) — yarıyı dolduran yamuk
	var sh_y := top + w * 0.72
	var bot := rect.get_center().y
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - w * 0.30, bot), Vector2(cx - w * 0.20, sh_y),
		Vector2(cx + w * 0.20, sh_y), Vector2(cx + w * 0.30, bot)]), col)
	# cüppe iç paneli (kontrast)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - w * 0.09, bot), Vector2(cx - w * 0.06, sh_y + w * 0.04),
		Vector2(cx + w * 0.06, sh_y + w * 0.04), Vector2(cx + w * 0.09, bot)]), col.lightened(0.55))
	# --- yaka (fırfır): zikzak şerit
	var col_pts := PackedVector2Array()
	var n := 7
	for i in n + 1:
		var t := float(i) / float(n)
		var x := cx - w * 0.21 + w * 0.42 * t
		col_pts.append(Vector2(x, sh_y + (0.0 if i % 2 == 0 else w * 0.05)))
	col_pts.append(Vector2(cx + w * 0.21, sh_y - w * 0.05))
	col_pts.append(Vector2(cx - w * 0.21, sh_y - w * 0.05))
	draw_colored_polygon(col_pts, Color("#FBF6EC"))
	# --- baş
	var head_c := Vector2(cx, sh_y - w * 0.17)
	draw_circle(head_c, w * 0.125, skin)
	draw_arc(head_c, w * 0.125, 0.0, TAU, 24, Color(dark.r, dark.g, dark.b, 0.5), 1.2, true)
	# saç/sakal blokları
	draw_colored_polygon(PackedVector2Array([
		head_c + Vector2(-w * 0.125, -w * 0.02), head_c + Vector2(-w * 0.16, w * 0.10),
		head_c + Vector2(-w * 0.06, w * 0.13), head_c + Vector2(-w * 0.09, -w * 0.02)]), dark)
	draw_colored_polygon(PackedVector2Array([
		head_c + Vector2(w * 0.125, -w * 0.02), head_c + Vector2(w * 0.16, w * 0.10),
		head_c + Vector2(w * 0.06, w * 0.13), head_c + Vector2(w * 0.09, -w * 0.02)]), dark)
	# gözler
	draw_circle(head_c + Vector2(-w * 0.045, -w * 0.01), w * 0.017, Color("#2A2118"))
	draw_circle(head_c + Vector2(w * 0.045, -w * 0.01), w * 0.017, Color("#2A2118"))

	# --- başlık: K taç, Q taç (yuvarlak taşlı), J tüylü şapka
	var hy := head_c.y - w * 0.125
	if rank == 13:                                   # KING — sivri taç
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - w * 0.17, hy), Vector2(cx - w * 0.17, hy - w * 0.11),
			Vector2(cx - w * 0.085, hy - w * 0.04), Vector2(cx, hy - w * 0.15),
			Vector2(cx + w * 0.085, hy - w * 0.04), Vector2(cx + w * 0.17, hy - w * 0.11),
			Vector2(cx + w * 0.17, hy)]), gold)
		for gx in [-0.17, 0.0, 0.17]:
			draw_circle(Vector2(cx + w * gx, hy - w * (0.11 if absf(gx) > 0.01 else 0.15)), w * 0.022, col)
	elif rank == 12:                                 # QUEEN — yuvarlak taçlı tiara
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - w * 0.16, hy), Vector2(cx - w * 0.13, hy - w * 0.075),
			Vector2(cx + w * 0.13, hy - w * 0.075), Vector2(cx + w * 0.16, hy)]), gold)
		for gx in [-0.11, 0.0, 0.11]:
			draw_circle(Vector2(cx + w * gx, hy - w * 0.085), w * 0.028, gold)
			draw_circle(Vector2(cx + w * gx, hy - w * 0.085), w * 0.014, col)
	else:                                            # JACK — tüylü şapka
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - w * 0.17, hy), Vector2(cx - w * 0.12, hy - w * 0.085),
			Vector2(cx + w * 0.14, hy - w * 0.075), Vector2(cx + w * 0.17, hy)]), col)
		draw_line(Vector2(cx + w * 0.10, hy - w * 0.07), Vector2(cx + w * 0.22, hy - w * 0.19),
			gold, maxf(1.5, w * 0.018), true)        # tüy
	draw_rect(Rect2(cx - w * 0.175, hy - w * 0.012, w * 0.35, w * 0.026), gold)   # taç bandı

	# --- tutulan nesne: K kılıç · Q çiçek · J asa
	var hx := cx + w * 0.245
	if rank == 13:
		draw_line(Vector2(hx, bot), Vector2(hx, sh_y - w * 0.30), Color("#C8CDD6"), maxf(2.0, w * 0.030), true)
		draw_line(Vector2(hx - w * 0.055, sh_y - w * 0.05), Vector2(hx + w * 0.055, sh_y - w * 0.05),
			gold, maxf(1.5, w * 0.022), true)
	elif rank == 12:
		draw_line(Vector2(hx, bot), Vector2(hx, sh_y - w * 0.14), Color("#7BA05B"), maxf(1.5, w * 0.018), true)
		for i in 5:
			var a := TAU * float(i) / 5.0
			draw_circle(Vector2(hx, sh_y - w * 0.20) + Vector2(cos(a), sin(a)) * w * 0.042, w * 0.034, Color("#F2C6D8"))
		draw_circle(Vector2(hx, sh_y - w * 0.20), w * 0.030, gold)
	else:
		draw_line(Vector2(hx, bot), Vector2(hx, sh_y - w * 0.22), Color("#9A6B3F"), maxf(1.5, w * 0.020), true)
		draw_circle(Vector2(hx, sh_y - w * 0.26), w * 0.045, gold)

# ---- back -----------------------------------------------------------------

func _draw_back(w: float, h: float) -> void:
	var rad := int(w * 0.11)
	_body_shadow(w, h, rad)
	var body := StyleBoxFlat.new()
	body.bg_color = BACK
	body.set_corner_radius_all(rad)
	body.border_color = BACK.lightened(0.18)
	body.set_border_width_all(2)
	draw_style_box(body, Rect2(Vector2.ZERO, Vector2(w, h)))

	var inner := StyleBoxFlat.new()
	inner.bg_color = BACK.lightened(0.07)
	inner.set_corner_radius_all(int(w * 0.07))
	var ac := BACK_ACCENT
	ac.a = 0.55
	inner.border_color = ac
	inner.set_border_width_all(2)
	draw_style_box(inner, Rect2(Vector2(w * 0.09, h * 0.065), Vector2(w * 0.82, h * 0.87)))

	# ---- guilloche deseni: çapraz ağ + madalyon rozet + köşe süsleri ----
	# (Eskiden yalnız 3 iç içe baklava vardı — boş ve ucuz duruyordu.)
	var c := Vector2(w * 0.5, h * 0.5)
	var rich := _rich(w)
	var m: int = posmod(BACK_MOTIF, 8)
	if rich:                                        # ağ yalnız büyük kartta (küçükte moiré)
		_back_ag(m, w, h)
	_back_merkez(m, c, w)
	if rich:
		_back_kose(m, w, h)
	_gloss_top(w, h, rad, 0.10)


## ── MOTİF: AĞ DESENİ ───────────────────────────────────────────────────────
## Sekiz salon, sekiz ağ. Hepsi aynı vurgu rengini kullanır — ayrım tamamen
## geometriden gelir, çünkü ayrımı renge yüklemek bu depoda ölçülerek
## reddedildi.
func _back_ag(m: int, w: float, h: float) -> void:
	var net := Color(BACK_ACCENT, 0.13)
	var pad := 6.0
	# YOĞUNLUK: adım küçüldükçe desen sıklaşır. Bu satır olmadan `yogunluk`
	# alanı katalogda durur ama ekranda hiçbir şey değiştirmez — yani beş
	# yoğunluğun beşi de aynı arka olurdu ve 120 arka aslında 24 olurdu.
	var yog: float = clampf(BACK_DENSITY, 0.4, 2.0)
	match m:
		0:                                          # madalyon: 45° çapraz ağ
			var t0 := -h
			while t0 < w + h:
				_diag(t0, 1.0, w, h, pad, net)
				_diag(t0, -1.0, w, h, pad, net)
				t0 += w * 0.16 / yog
		1:                                          # dokuma: sık dik ızgara
			var x := pad
			while x < w - pad:
				draw_line(Vector2(x, pad), Vector2(x, h - pad), net, 1.0, true)
				x += w * 0.085 / yog
			var y := pad
			while y < h - pad:
				draw_line(Vector2(pad, y), Vector2(w - pad, y), net, 1.0, true)
				y += w * 0.085 / yog
		2:                                          # yıldız: merkezden ışın
			for i in int(24.0 * yog):
				var a := TAU * float(i) / 24.0
				draw_line(Vector2(w * 0.5, h * 0.5),
					Vector2(w * 0.5, h * 0.5) + Vector2(cos(a), sin(a)) * h,
					Color(BACK_ACCENT, 0.09), 1.0, true)
		3:                                          # altıgen kafes
			var r := w * 0.11 / yog
			var sy := r * 1.5
			var row := 0
			var yy := pad
			while yy < h + sy:
				var xx := pad + (0.0 if row % 2 == 0 else r * 0.87)
				while xx < w + r:
					_cokgen(Vector2(xx, yy), r * 0.82, 6, net)
					xx += r * 1.74
				yy += sy
				row += 1
		4:                                          # dalga: eşmerkezli yaylar
			var k := 1
			while float(k) * w * 0.11 / yog < h:
				draw_arc(Vector2(w * 0.5, h * 0.5), float(k) * w * 0.11 / yog,
					0.0, TAU, 40, net, 1.0, true)
				k += 1
		5:                                          # baklava kafes (iri)
			var t1 := -h
			while t1 < w + h:
				_diag(t1, 1.0, w, h, pad, net)
				_diag(t1, -1.0, w, h, pad, net)
				t1 += w * 0.30 / yog
		6:                                          # güneş: kalın ışın demeti
			for i in int(12.0 * yog):
				var a2 := TAU * float(i) / 12.0
				draw_line(Vector2(w * 0.5, h * 0.5),
					Vector2(w * 0.5, h * 0.5) + Vector2(cos(a2), sin(a2)) * h,
					Color(BACK_ACCENT, 0.16), 2.4, true)
		_:                                          # labirent: iç içe çerçeve
			var i2 := 0
			while float(i2) * w * 0.09 / yog < w * 0.42:
				var o := pad + float(i2) * w * 0.09 / yog
				draw_rect(Rect2(Vector2(o, o), Vector2(w - o * 2.0, h - o * 2.0)),
					net, false, 1.0)
				i2 += 1


## ── MOTİF: MERKEZ ŞEKLİ ────────────────────────────────────────────────────
func _back_merkez(m: int, c: Vector2, w: float) -> void:
	var koyu := Color(BACK.darkened(0.25), 0.85)
	match m:
		1:                                          # dokuma: kare madalyon
			draw_rect(Rect2(c - Vector2(w * 0.26, w * 0.26),
				Vector2(w * 0.52, w * 0.52)), koyu)
			draw_rect(Rect2(c - Vector2(w * 0.26, w * 0.26),
				Vector2(w * 0.52, w * 0.52)), Color(BACK_ACCENT, 0.55), false, 2.0)
			draw_rect(Rect2(c - Vector2(w * 0.17, w * 0.17),
				Vector2(w * 0.34, w * 0.34)), Color(BACK_ACCENT, 0.35), false, 1.2)
		2, 6:                                       # yıldız / güneş
			draw_circle(c, w * 0.28, koyu)
			var uc: int = 6 if m == 2 else 12
			var pts := PackedVector2Array()
			for i in uc * 2:
				var a := TAU * float(i) / float(uc * 2) - PI * 0.5
				var r: float = w * (0.27 if i % 2 == 0 else 0.13)
				pts.append(c + Vector2(cos(a), sin(a)) * r)
			pts.append(pts[0])
			draw_polyline(pts, Color(BACK_ACCENT, 0.60), 1.8, true)
		3:                                          # altıgen
			draw_circle(c, w * 0.28, koyu)
			_cokgen(c, w * 0.26, 6, Color(BACK_ACCENT, 0.60), 2.0)
			_cokgen(c, w * 0.17, 6, Color(BACK_ACCENT, 0.38), 1.4)
		4:                                          # dalga: iç içe halka
			draw_circle(c, w * 0.28, koyu)
			for k in 3:
				draw_arc(c, w * (0.26 - float(k) * 0.07), 0.0, TAU, 40,
					Color(BACK_ACCENT, 0.30 + float(k) * 0.14), 1.6, true)
		5:                                          # baklava
			draw_circle(c, w * 0.28, koyu)
			for k in 3:
				var sz := w * (0.26 - float(k) * 0.075)
				draw_polyline(PackedVector2Array([
					c + Vector2(0, -sz), c + Vector2(sz * 0.72, 0),
					c + Vector2(0, sz), c + Vector2(-sz * 0.72, 0),
					c + Vector2(0, -sz)]),
					Color(BACK_ACCENT, 0.32 + float(k) * 0.16), 1.8, true)
		7:                                          # labirent: köşeli spiral
			draw_rect(Rect2(c - Vector2(w * 0.26, w * 0.26),
				Vector2(w * 0.52, w * 0.52)), koyu)
			for k in 3:
				var o := w * (0.24 - float(k) * 0.075)
				draw_rect(Rect2(c - Vector2(o, o), Vector2(o * 2.0, o * 2.0)),
					Color(BACK_ACCENT, 0.30 + float(k) * 0.15), false, 1.8)
		_:                                          # 0 — özgün madalyon (kimlik)
			draw_circle(c, w * 0.30, koyu)
			draw_arc(c, w * 0.30, 0.0, TAU, 40, Color(BACK_ACCENT, 0.55), 2.0, true)
			draw_arc(c, w * 0.235, 0.0, TAU, 36, Color(BACK_ACCENT, 0.35), 1.2, true)
			for i in 8:
				var a3 := TAU * float(i) / 8.0
				var dir := Vector2(cos(a3), sin(a3))
				draw_line(c + dir * w * 0.10, c + dir * w * 0.215,
					Color(BACK_ACCENT, 0.45), 1.6, true)
			for k in 2:
				var sd := w * (0.15 - float(k) * 0.062)
				draw_polyline(PackedVector2Array([
					c + Vector2(0, -sd), c + Vector2(sd * 0.68, 0),
					c + Vector2(0, sd), c + Vector2(-sd * 0.68, 0),
					c + Vector2(0, -sd)]),
					Color(BACK_ACCENT, 0.45 + float(k) * 0.25), 1.8, true)


## ── MOTİF: KÖŞE SÜSÜ ───────────────────────────────────────────────────────
func _back_kose(m: int, w: float, h: float) -> void:
	var renk := Color(BACK_ACCENT, 0.30)
	for cx in [w * 0.20, w * 0.80]:
		for cy in [h * 0.13, h * 0.87]:
			var pk := Vector2(cx, cy)
			match m:
				1, 7:
					draw_rect(Rect2(pk - Vector2(w * 0.05, w * 0.05),
						Vector2(w * 0.10, w * 0.10)), renk, false, 1.4)
				3:
					_cokgen(pk, w * 0.055, 6, renk, 1.4)
				2, 6:
					for i in 4:
						var a := TAU * float(i) / 4.0 + PI * 0.25
						draw_line(pk, pk + Vector2(cos(a), sin(a)) * w * 0.06,
							renk, 1.4, true)
				5:
					draw_polyline(PackedVector2Array([
						pk + Vector2(0, -w * 0.055), pk + Vector2(w * 0.04, 0),
						pk + Vector2(0, w * 0.055), pk + Vector2(-w * 0.04, 0),
						pk + Vector2(0, -w * 0.055)]), renk, 1.4, true)
				_:
					draw_arc(pk, w * 0.062, 0.0, TAU, 18, renk, 1.4, true)


## Düzgün çokgen çerçevesi — altıgen kafes ve altıgen madalyon kullanıyor.
func _cokgen(c: Vector2, r: float, n: int, renk: Color, kalinlik := 1.0) -> void:
	var pts := PackedVector2Array()
	for i in n + 1:
		var a := TAU * float(i) / float(n) - PI * 0.5
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	draw_polyline(pts, renk, kalinlik, true)

## 45° çapraz çizgiyi kart dikdörtgenine KIRPARAK çizer (yoksa desen kartın dışına taşar —
## arka desende bu gerçek bir hataydı: çizgiler feltin üstüne yayılıyordu).
## x0 = y=pad hizasındaki x; sgn=+1 sağa-aşağı, -1 sola-aşağı.
func _diag(x0: float, sgn: float, w: float, h: float, pad: float, col: Color) -> void:
	var lo := pad
	var hi := h - pad
	var xlo := pad
	var xhi := w - pad
	# x(y) = x0 + sgn * (y - pad)  →  y aralığını x sınırlarıyla kes
	var ya := lo
	var yb := hi
	if sgn > 0.0:
		ya = maxf(lo, lo + (xlo - x0))
		yb = minf(hi, lo + (xhi - x0))
	else:
		ya = maxf(lo, lo + (x0 - xhi))
		yb = minf(hi, lo + (x0 - xlo))
	if yb <= ya:
		return
	draw_line(Vector2(x0 + sgn * (ya - lo), ya), Vector2(x0 + sgn * (yb - lo), yb), col, 1.0, true)

# ---- premium derinlik yardımcıları (BattleArt tekniğiyle uyumlu, iskambil için ince) ------

## Yumuşak düşme gölgesi (iki katman, sağ-alta kayık) — kartı feltin üstüne kaldırır.
## Control sınırının dışına taşar (clip yok) → yığınlarda alttaki karta doğal gölge düşer.
func _body_shadow(w: float, h: float, rad: int) -> void:
	var s1 := StyleBoxFlat.new()
	s1.bg_color = Color(0, 0, 0, 0.22)
	s1.set_corner_radius_all(rad)
	draw_style_box(s1, Rect2(3.5, 5.0, w, h))
	var s2 := StyleBoxFlat.new()
	s2.bg_color = Color(0, 0, 0, 0.13)
	s2.set_corner_radius_all(rad)
	draw_style_box(s2, Rect2(1.5, 2.5, w, h))

## Üst kaplama parlaması: üst ~%34'e beyaz jel, aşağı sönümlenir. Köşeler yarıçap kadar
## içerlek → yuvarlak gövdenin dışına taşmaz. İçerik (pip/indeks) sonra çizilir → net kalır.
func _gloss_top(w: float, h: float, rad: int, amount: float) -> void:
	var inset := float(rad)
	var r := Rect2(inset, 2.0, w - inset * 2.0, h * 0.34)
	if r.size.x <= 0.0:
		return
	var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	var top := Color(1, 1, 1, amount)
	var bot := Color(1, 1, 1, 0.0)
	draw_polygon(pts, PackedColorArray([top, top, bot, bot]))

# ---- suit shapes ----------------------------------------------------------

func _draw_suit(center: Vector2, sz: float, suit: int, color: Color) -> void:
	match suit:
		PlayingCard.Suit.DIAMONDS:
			draw_colored_polygon(_scaled(_unit_diamond(), center, sz), color)
		PlayingCard.Suit.HEARTS:
			draw_colored_polygon(_scaled(_unit_heart(), center, sz), color)
		PlayingCard.Suit.SPADES:
			draw_colored_polygon(_scaled(_unit_spade(), center, sz), color)
			draw_colored_polygon(_scaled(_unit_stem(), center, sz), color)
		PlayingCard.Suit.CLUBS:
			var r := sz * 0.27
			draw_circle(center + Vector2(0, -sz * 0.17), r, color)
			draw_circle(center + Vector2(-sz * 0.25, sz * 0.13), r, color)
			draw_circle(center + Vector2(sz * 0.25, sz * 0.13), r, color)
			draw_colored_polygon(_scaled(_unit_stem(), center, sz), color)

func _scaled(unit: PackedVector2Array, center: Vector2, sz: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in unit:
		out.append(center + p * sz)
	return out

static func _unit_diamond() -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, -0.52), Vector2(0.34, 0), Vector2(0, 0.52), Vector2(-0.34, 0)])

static func _unit_stem() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-0.055, 0.10), Vector2(0.055, 0.10), Vector2(0.18, 0.48), Vector2(-0.18, 0.48)])

## Classic heart curve, sampled + normalized to a unit height box (point down, lobes up).
static func _unit_heart() -> PackedVector2Array:
	if _heart_cache.is_empty():
		var raw: Array = []
		var n := 56
		for i in n:
			var t := TAU * float(i) / float(n)
			var x := pow(sin(t), 3.0) * 16.0
			var y := 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
			raw.append(Vector2(x, -y))   # screen y is down → negate so lobes sit up top
		var minx := 1.0e9
		var maxx := -1.0e9
		var miny := 1.0e9
		var maxy := -1.0e9
		for p in raw:
			minx = minf(minx, p.x); maxx = maxf(maxx, p.x)
			miny = minf(miny, p.y); maxy = maxf(maxy, p.y)
		var hgt := maxy - miny
		var cx := (minx + maxx) * 0.5
		var cy := (miny + maxy) * 0.5
		var arr := PackedVector2Array()
		for p in raw:
			arr.append(Vector2((p.x - cx) / hgt, (p.y - cy) / hgt))
		_heart_cache = arr
	return _heart_cache

## Spade = heart flipped vertically (point up), completed by a stem drawn separately.
static func _unit_spade() -> PackedVector2Array:
	if _spade_cache.is_empty():
		var arr := PackedVector2Array()
		for p in _unit_heart():
			arr.append(Vector2(p.x, -p.y))
		_spade_cache = arr
	return _spade_cache

# ---- pip layouts (x,y in 0..1 card-face space) ----------------------------

const _L := 0.34
const _C := 0.50
const _R := 0.66

static func _pips(rank: int) -> Array:
	match rank:
		2: return [Vector2(_C, 0.30), Vector2(_C, 0.70)]
		3: return [Vector2(_C, 0.28), Vector2(_C, 0.50), Vector2(_C, 0.72)]
		4: return [Vector2(_L, 0.30), Vector2(_R, 0.30), Vector2(_L, 0.70), Vector2(_R, 0.70)]
		5: return [Vector2(_L, 0.30), Vector2(_R, 0.30), Vector2(_C, 0.50), Vector2(_L, 0.70), Vector2(_R, 0.70)]
		6: return [Vector2(_L, 0.30), Vector2(_R, 0.30), Vector2(_L, 0.50), Vector2(_R, 0.50), Vector2(_L, 0.70), Vector2(_R, 0.70)]
		7: return [Vector2(_L, 0.30), Vector2(_R, 0.30), Vector2(_C, 0.40), Vector2(_L, 0.50), Vector2(_R, 0.50), Vector2(_L, 0.70), Vector2(_R, 0.70)]
		8: return [Vector2(_L, 0.30), Vector2(_R, 0.30), Vector2(_C, 0.40), Vector2(_L, 0.50), Vector2(_R, 0.50), Vector2(_C, 0.60), Vector2(_L, 0.70), Vector2(_R, 0.70)]
		9: return [Vector2(_L, 0.29), Vector2(_R, 0.29), Vector2(_L, 0.43), Vector2(_R, 0.43), Vector2(_C, 0.50), Vector2(_L, 0.57), Vector2(_R, 0.57), Vector2(_L, 0.71), Vector2(_R, 0.71)]
		10: return [Vector2(_L, 0.28), Vector2(_R, 0.28), Vector2(_C, 0.37), Vector2(_L, 0.43), Vector2(_R, 0.43), Vector2(_L, 0.57), Vector2(_R, 0.57), Vector2(_C, 0.63), Vector2(_L, 0.72), Vector2(_R, 0.72)]
		_: return []
