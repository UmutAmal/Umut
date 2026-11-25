class_name NightLighting
extends Node
## 2B IŞIKLANDIRMA — gece avının çekirdeği.
##
## NEDEN GEREKLİ (ölçümle): gece karesinde parlaklık standart sapması 0.049
## çıktı, sanat sınırımız 0.16. Yani sahne "karanlık" değil TEKDÜZEydi — her
## piksel aynı koyulukta. Karanlık, ancak yanında ışık varsa okunur.
##
## ÇÖZÜM MEKANİĞİN KENDİSİ: avcının feneri. Dekor değil oynanış:
##   · fener yalnız ÖNÜ aydınlatır → oyuncu arkasını göremez, dönmek gerekir
##   · düşman gözleri karanlıkta parlar → uzaktaki tehdit gözle bulunur
##   · namlu alevi anlık ışık verir → ateş etmek konumu ele verir
## Böylece "gece" bir renk filtresi değil, bilgi kısıtı hâline gelir.
##
## `CanvasModulate` yalnız DÜNYA katmanını karartır; arka plan ve HUD ayrı
## `CanvasLayer`larda olduğu için etkilenmez — bu tam olarak istediğimiz şey.

static var _tex: Texture2D

## Işıklar için tek seferlik yarıçaplı degrade dokusu. Varlık dosyası yok.
static func radial() -> Texture2D:
	if _tex != null:
		return _tex
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 256
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	_tex = t
	return _tex

static func make_light(color: Color, energy: float, scale: float,
					   mode := Light2D.BLEND_MODE_ADD) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = radial()
	l.color = color
	l.energy = energy
	l.texture_scale = scale
	l.blend_mode = mode
	return l

## Gece katsayısına göre dünya karartması.
## TAM KARANLIK YAPILMAZ: uzaktaki düşman tümden görünmez olursa oyun haksız olur.
##
## 0.46'DAN 0.72'YE ÇIKARILDI (ölçümle): `CanvasModulate` ÇARPAR, yani ışık
## kaynaklarını da söndürür. Yanan bir pencere #FFD98A iken ekranda (117,95,94)
## çıkıyordu — 255×0.46'nın tam karşılığı. Gece bir pencerenin sahnedeki en
## parlak şeylerden biri olması gerekir; çamur rengi olması yanlış.
## KARANLIK PALETTEN GELİR, çarpandan değil: gökyüzü #070518, zemin #140F26.
## Çarpan yalnız ton verir.
static func ambient(night: float) -> Color:
	return Color(1, 1, 1, 1).lerp(Color(0.72, 0.68, 0.88), night)
