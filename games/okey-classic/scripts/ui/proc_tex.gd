class_name OkeyTex
extends RefCounted
## PROSEDÜREL DOKULAR — ahşap, çuha, kâğıt. Sıfır varlık.
##
## NEDEN: düz renk yüzey ucuz görünür. Gerçek okey masasının inandırıcılığı üç
## dokudan gelir: cilalı CEVİZ KENAR, dokuma ÇUHA ve mat TAŞ yüzeyi. Bunları PNG
## olarak taşımak 5 masa × 2 doku = 10 büyük dosya demek; burada `FastNoiseLite`
## ile üretilip önbelleğe alınıyor — birkaç KB bellek, her çözünürlükte keskin.

static var _cache: Dictionary = {}

## AHŞAP: uzun damarlar + ince gözenek. Damar yönü yatay (kenar bandı için).
static func wood(base: Color, px := 256) -> ImageTexture:
	var key := "w%s%d" % [base.to_html(), px]
	if _cache.has(key):
		return _cache[key]
	var n := FastNoiseLite.new()
	n.seed = 20260729
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = 0.012
	var fine := FastNoiseLite.new()
	fine.seed = 771
	fine.frequency = 0.14
	var img := Image.create_empty(px, px, false, Image.FORMAT_RGB8)
	for y in px:
		for x in px:
			# damar: y ekseninde sıkıştırılmış gürültü → uzun yatay çizgiler
			var g: float = n.get_noise_2d(float(x) * 0.6, float(y) * 7.0) * 0.5 + 0.5
			g = pow(g, 1.6)
			var f: float = fine.get_noise_2d(float(x), float(y)) * 0.5 + 0.5
			var v: float = 0.82 + g * 0.30 + f * 0.06
			img.set_pixel(x, y, Color(base.r * v, base.g * v, base.b * v))
	var t := ImageTexture.create_from_image(img)
	_cache[key] = t
	return t

## ÇUHA: ince dokuma + hafif renk oynaması. Düz yeşil "boyanmış duvar" gibi durur.
static func felt(base: Color, px := 256) -> ImageTexture:
	var key := "f%s%d" % [base.to_html(), px]
	if _cache.has(key):
		return _cache[key]
	var n := FastNoiseLite.new()
	n.seed = 4242
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = 0.35
	var blotch := FastNoiseLite.new()
	blotch.seed = 99
	blotch.frequency = 0.018
	var img := Image.create_empty(px, px, false, Image.FORMAT_RGB8)
	for y in px:
		for x in px:
			# dokuma: iki eksende ince tarama
			var weave: float = (sin(float(x) * 1.6) + sin(float(y) * 1.6)) * 0.012
			var g: float = n.get_noise_2d(float(x), float(y)) * 0.028
			var b: float = blotch.get_noise_2d(float(x), float(y)) * 0.055
			var v: float = 1.0 + weave + g + b
			img.set_pixel(x, y, Color(clampf(base.r * v, 0, 1),
									  clampf(base.g * v, 0, 1),
									  clampf(base.b * v, 0, 1)))
	var t := ImageTexture.create_from_image(img)
	_cache[key] = t
	return t

## TAŞ YÜZEYİ: mat kemik/fildişi dokusu — çok ince benek.
static func stone(base: Color, px := 128) -> ImageTexture:
	var key := "s%s%d" % [base.to_html(), px]
	if _cache.has(key):
		return _cache[key]
	var n := FastNoiseLite.new()
	n.seed = 313
	n.frequency = 0.22
	var img := Image.create_empty(px, px, false, Image.FORMAT_RGB8)
	for y in px:
		for x in px:
			var v: float = 1.0 + n.get_noise_2d(float(x), float(y)) * 0.030
			img.set_pixel(x, y, Color(clampf(base.r * v, 0, 1),
									  clampf(base.g * v, 0, 1),
									  clampf(base.b * v, 0, 1)))
	var t := ImageTexture.create_from_image(img)
	_cache[key] = t
	return t

## DAMASK ÇUHA — referans uygulamalarda masa DÜZ yeşil değil, tekrar eden eşkenar
## dörtgen/damask desenlidir. Desen düz rengi "boyanmış duvar" olmaktan çıkarır ve
## masaya derinlik verir. Bu, benim düz çuhamla rakiplerin masası arasındaki en
## belirgin farktı.
static func damask(base: Color, px := 128) -> ImageTexture:
	var key := "d%s%d" % [base.to_html(), px]
	if _cache.has(key):
		return _cache[key]
	var img := Image.create_empty(px, px, false, Image.FORMAT_RGB8)
	var n := FastNoiseLite.new()
	n.seed = 8181
	n.frequency = 0.30
	var half := float(px) * 0.5
	for y in px:
		for x in px:
			# eşkenar dörtgen ızgara: |dx| + |dy| döngüsel
			var fx: float = fmod(float(x), half) / half
			var fy: float = fmod(float(y), half) / half
			var d: float = absf(fx - 0.5) + absf(fy - 0.5)
			# desen çizgisi: belirli aralıkta hafif açılma
			var line: float = 0.0
			if d > 0.44 and d < 0.52:
				line = 0.055
			elif d < 0.13:
				line = 0.030
			var g: float = n.get_noise_2d(float(x), float(y)) * 0.020
			var v: float = 1.0 + line + g
			img.set_pixel(x, y, Color(clampf(base.r * v, 0, 1),
									  clampf(base.g * v, 0, 1),
									  clampf(base.b * v, 0, 1)))
	var t := ImageTexture.create_from_image(img)
	_cache[key] = t
	return t
