class_name TileView
extends Control
## OKEY TAŞI — gerçek taşa göre yeniden çizildi.
##
## KULLANICI GERÇEK OKEY UYGULAMASI EKRAN GÖRÜNTÜLERİ GÖNDERDİ ve benimkinin
## benzemediğini söyledi. Karşılaştırınca en utanç verici eksik ortaya çıktı:
##
##   HER GERÇEK OKEY TAŞINDA RAKAMIN ALTINDA RENKLİ BİR NOKTA VARDIR.
##
## Bu nokta süs değil, taşın KİMLİĞİDİR — okey taşını rummikub taşından, kağıttan,
## dominodan ayıran işaret odur. Bende hiç yoktu; taşlarım "üstünde rakam yazan
## beyaz dikdörtgen"di. Fotoğraflardaki taşlarda nokta rakamla AYNI RENKTE ve
## rakamın hemen altında, ortalanmış durur.
##
## Diğer düzeltmeler (fotoğraflardan):
##   · gövde daha BEYAZ (fildişi değil kemik beyazı) ve köşeler daha yuvarlak
##   · rakam taşın ÜST YARISINDA, nokta alt yarıda — ikisi birlikte dikey denge
##   · sahte okey: rakam yerine YILDIZ, altında yine nokta
##   · kalınlık hissi alt kenardaki koyu şeritten gelir (gerçek taş kalındır)

const W := 62.0
const H := 88.0

var tile: OkeyTile
var skin: Dictionary = {}
var indicator: OkeyTile
var face_up := true
var selected := false
var _font: Font

func setup(t: OkeyTile, sk: Dictionary, ind: OkeyTile, font: Font = null) -> void:
	tile = t
	skin = sk
	indicator = ind
	_font = font
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	queue_redraw()

func _draw() -> void:
	var body := Color(String(skin.get("body", "#F5F1E6")))
	var edge := Color(String(skin.get("edge", "#C9BFA6")))
	var w: float = size.x - 2.0
	var h: float = size.y - 4.0

	# gölge
	draw_rect(Rect2(Vector2(2.5, 5.0), Vector2(w, h)), Color(0, 0, 0, 0.26), true)

	if not face_up:
		draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)),
				  Color(String(skin.get("back", "#3A6B52"))), true)
		draw_rect(Rect2(Vector2(4, 4), Vector2(w - 8.0, h - 8.0)), Color(1, 1, 1, 0.07), false, 2.0)
		return

	# KALINLIK: alt kenarda koyu şerit — gerçek okey taşı kalındır ve alt kenarı görünür
	draw_rect(Rect2(Vector2(0.0, 4.0), Vector2(w, h - 4.0)), edge.darkened(0.22), true)
	# yüzey
	draw_texture_rect(OkeyTex.stone(body), Rect2(Vector2.ZERO, Vector2(w, h - 5.0)), true)
	# üst-sol ışık
	draw_line(Vector2(1.5, 1.5), Vector2(w - 1.5, 1.5), body.lightened(0.55), 2.5)
	draw_line(Vector2(1.5, 1.5), Vector2(1.5, h - 6.0), body.lightened(0.40), 2.5)
	# sağ kenar hafif gölge
	draw_line(Vector2(w - 1.0, 2.0), Vector2(w - 1.0, h - 6.0), edge.darkened(0.10), 2.0)
	# ── ÇİFT TONLU KENARLIK ────────────────────────────────────────────────
	# Ölçüldü: koyu takımlar koyu masalarda kayboluyordu (Gece/Lacivert
	# 1,02:1). İki iç içe kontur — biri koyu biri açık — hangi çuhanın
	# üstünde olursa olsun taşın sınırını görünür kılar.
	# Kenarlık ÇİZİM sırasının sonunda değil burada: rakam ve nokta bunun
	# üstüne gelmeli, yoksa kenarlık rakamı keser.
	var rim: Array = OkeySkins.rim_tones(skin)
	draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(w, h - 5.0)),
		Color(rim[0] as Color, 0.85), false, 1.0)
	draw_rect(Rect2(Vector2(1.0, 1.0), Vector2(w - 2.0, h - 7.0)),
		Color(rim[1] as Color, 0.55), false, 1.0)

	if selected:
		draw_rect(Rect2(Vector2(-1, -1), Vector2(w + 2.0, h - 2.0)), Color("#FFD166"), false, 3.0)

	if tile == null:
		return
	var f: Font = _font if _font else ThemeDB.fallback_font
	var cols: Array = skin.get("colors", ["#D9A520", "#2E6BC0", "#22262E", "#C0392E"])

	if tile.is_false_joker:
		# SAHTE OKEY: yıldız + altında nokta (gerçek taşta da böyle)
		var jc := Color(String(skin.get("joker", "#2E9E56")))
		_star(Vector2(w * 0.5, h * 0.40), 15.0, jc)
		draw_circle(Vector2(w * 0.5, h * 0.70), 4.6, jc)
		return

	var col := Color(String(cols[tile.color]))
	var txt := str(tile.number)
	# ── RAKAM BİÇİMİ: RENGİN YANINDA İKİNCİ EKSEN ──────────────────────────
	# Takımlar yalnız renkle ayrılsaydı renk körü bir oyuncu için ayrım
	# olmazdı. `rakam` alanı taşın rakamını da değiştirir: boyut, kalınlık
	# ve genişlik. Alan yoksa özgün görünüm korunur — eski beş takım
	# olduğu gibi çizilmeye devam eder.
	var bicim := String(skin.get("rakam", ""))
	var fs := 34
	var kalinlik := 0.0
	var genislik := 1.0
	match bicim:
		"iri":
			fs = 42                 # az gören için en büyük rakam
			kalinlik = 1.6
		"kalin":
			fs = 36
			kalinlik = 2.2          # kontur kalınlığı: gece okuması
		"genis":
			fs = 34
			genislik = 1.22         # yatay gerdirme: biçim farkı okunur
	var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x * genislik
	# RAKAM — üst yarıda
	var yer := Vector2((w - tw) * 0.5, h * 0.50)
	if genislik != 1.0:
		# Yatay gerdirme: dönüşümle çiz, sonra geri al. `draw_set_transform`
		# yalnız sonraki çizimleri etkiler; noktayı bozmamak için hemen
		# sıfırlanıyor.
		draw_set_transform(Vector2(yer.x, 0.0), 0.0, Vector2(genislik, 1.0))
		draw_string(f, Vector2(0.0, h * 0.50), txt,
					HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		if kalinlik > 0.0:
			# Kontur: rakamı gövdeden koparır. Kontrastı olan bir rakam,
			# düşük kontrastlı bir gövdede bile okunur.
			draw_string_outline(f, yer, txt, HORIZONTAL_ALIGNMENT_LEFT, -1,
				fs, int(kalinlik * 2.0), Color(body.lightened(0.35), 0.9))
		draw_string(f, yer, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	# ── NOKTA: OKEY TAŞININ İMZASI ───────────────────────────────────────────
	# Rakamla aynı renkte, rakamın altında, ortalanmış. Bu olmadan taş okey taşı
	# değildir; fotoğraflardaki her taşta var.
	draw_circle(Vector2(w * 0.5, h * 0.70), 4.6, col)
	# OKEY İŞARETİ — bu taş o elin okeyiyse köşede altın nokta
	if indicator != null and tile.is_okey(indicator):
		draw_circle(Vector2(w - 9.0, 9.0), 5.0, Color("#FFD166"))
		draw_circle(Vector2(w - 9.0, 9.0), 2.2, Color(0.18, 0.12, 0.02))

func _star(c: Vector2, rad: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + float(i) * PI / 5.0
		var rr: float = rad if i % 2 == 0 else rad * 0.46
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, col)
