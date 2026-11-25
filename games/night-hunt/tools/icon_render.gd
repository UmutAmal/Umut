extends SceneTree
## İKON + MAĞAZA AFİŞİ RENDER — OYUNUN KENDİ SANAT DİLİYLE.
##
## NEDEN KODLA RENDER: ikonu ayrı bir çizim programında yapmak, ikon ile oyunun
## birbirine benzememesi riskini doğurur — kullanıcı diğer altı projede tam olarak
## bunu eleştirdi ("ikonlar çok kötüydü"). Burada ikon oyundaki kurtadamın AYNI
## biçim dilini kullanır ve mağaza afişi de AYNI koddan çıkar; üçü asla ayrışamaz.
##
## KOMPOZİSYON KURALI: mağaza ikonu 48 px'te de okunmalı. Bu yüzden tek güçlü
## siluet + tek parlak odak (dolunay) seçildi. Silah, şehir, HUD gibi ayrıntılar
## bilerek dışarıda bırakıldı — kalabalık ikon küçükken lekeye döner.
##
## ÜÇ DENEME GEÇTİ, ikisi ölçülerek elendi:
##  1) CEPHEDEN kafa → yuvarlak kafa + iri yuvarlak göz + yana açık kulak.
##     Sonuç kurtadam değil BAYKUŞ gibi okundu. Cepheden yırtıcı kafası hangi
##     tür olursa olsun aynı arketipe düşer.
##  2) PROFİL ama burun çok ince, kulak boynuz gibi uzun, kenar ışığı 0.014
##     kalınlıkta → siluetin üstünde METAL BIÇAK gibi durdu; göz halesi 0.052
##     yarıçapla DÜRBÜN LENSİ gibi okundu.
##  3) Kalın-kısa burun konisi, geriye yatık orta boy kulak, ince kenar ışığı,
##     küçük kor göz. 48/96/144 px önizlemeyle doğrulandı.
##
## KULLANIM:
##   ICON_MODE=icon|feature  ICON_OUT=<yol>  godot --path . -s res://tools/icon_render.gd

func _initialize() -> void:
	var mode: String = OS.get_environment("ICON_MODE")
	var dim := Vector2i(1024, 500) if mode == "feature" else Vector2i(1024, 1024)
	root.size = dim
	root.content_scale_size = dim
	DisplayServer.window_set_size(dim)
	match mode:
		"feature":
			root.add_child(FeatureArt.new())
		"adaptive", "mono":
			# ANDROID UYARLANABİLİR İKON: başlatıcı ön planı yuvarlak/kare/damla
			# gibi farklı maskelerle kırpar. Güvenli alan yalnız ORTADAKİ ~%66'dır;
			# konuyu kenara dayamak, cihazların bir kısmında kesilmesi demektir.
			# Bu yüzden ön plan SAYDAM zemine, %66 ölçekte, ortalanmış çizilir.
			root.transparent_bg = true
			var a := AdaptiveArt.new()
			a.mono = mode == "mono"
			root.add_child(a)
		_:
			root.add_child(IconArt.new())

var _f := 0

func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	var out: String = OS.get_environment("ICON_OUT")
	if out == "":
		out = "res://icon.png"
	var img := root.get_texture().get_image()
	img.save_png(out)
	print("yazıldı: %s  (%dx%d)" % [out, img.get_width(), img.get_height()])
	quit(0)
	return true


## ── KURT SİLUETİ: hem ikon hem afiş bunu kullanır ───────────────────────────
## `ci` hedef CanvasItem'dır. İlk sürümde siluet ayrı bir Node2D'ye çizdirilmeye
## çalışıldı; o düğüm ağaçta olmadığı için HİÇBİR ŞEY çizilmiyordu. Çizim çağrısı
## daima gerçekten boyanan CanvasItem üzerinden gitmelidir.
class WolfShape:
	static func paint(ci: CanvasItem, s: float, org: Vector2, roofs := true) -> void:
		var fur := Color("#0B0714")
		var pts := PackedVector2Array()
		for q in [
			[0.165, 0.408], [0.205, 0.366], [0.292, 0.344],   # burun → alın
			[0.348, 0.314], [0.374, 0.258], [0.400, 0.284],
			[0.426, 0.156],                                    # KULAK UCU
			[0.480, 0.294], [0.524, 0.334], [0.562, 0.392],
			# ENSE KÜRKÜ tırtıklı: düz eğri KÖPEK gibi okunur, kurt değil
			[0.620, 0.428], [0.594, 0.470], [0.666, 0.508],
			[0.636, 0.552], [0.714, 0.598], [0.682, 0.642],
			[0.764, 0.700], [0.736, 0.744],
			[0.830, 0.822], [0.862, 0.905],                    # omuz → taban
			[0.298, 0.905], [0.318, 0.780], [0.292, 0.686],
			[0.306, 0.606], [0.260, 0.550], [0.212, 0.498], [0.176, 0.452],
		]:
			pts.append(org + Vector2(q[0] * s, q[1] * s))

		# AY IŞIĞI KENARI — fark edilmemeli, yalnız hacmi ima etmeli.
		var rim := PackedVector2Array()
		for i in 8:
			rim.append(pts[i] + Vector2(-s * 0.006, -s * 0.005))
		ci.draw_polyline(rim, Color(0.82, 0.84, 1.0, 0.30), s * 0.0055, true)
		ci.draw_colored_polygon(pts, fur)

		# AĞIZ: uluma açıklığı, arkaya doğru daralan kama
		ci.draw_colored_polygon(_poly(s, org, [[0.190, 0.400], [0.340, 0.430],
											   [0.205, 0.478]]), Color("#2B1330"))
		ci.draw_colored_polygon(_poly(s, org, [[0.225, 0.438], [0.312, 0.436],
											   [0.240, 0.462]]), Color("#6E2438"))
		# köpek dişleri: küçük ve çene hattına yapışık
		ci.draw_colored_polygon(_poly(s, org, [[0.206, 0.408], [0.226, 0.412],
											   [0.212, 0.438]]), Color("#F6F0DE"))
		ci.draw_colored_polygon(_poly(s, org, [[0.219, 0.468], [0.239, 0.462],
											   [0.230, 0.440]]), Color("#F6F0DE"))

		# GÖZ: dar eğik yarık + küçük kor. Yuvarlak göz baykuş yapar.
		var ep := org + Vector2(0.330 * s, 0.366 * s)
		for k in 5:
			var f := float(k) / 4.0
			ci.draw_circle(ep, s * 0.010 + f * s * 0.026,
						   Color(1.0, 0.55, 0.10, 0.13 * (1.0 - f)))
		ci.draw_colored_polygon(_poly(s, org, [[0.310, 0.372], [0.350, 0.354],
											   [0.354, 0.364], [0.314, 0.382]]),
							   Color("#FFC24A"))
		# kaş: öfke ifadesi tek çizgiyle gelir
		ci.draw_colored_polygon(_poly(s, org, [[0.296, 0.356], [0.368, 0.328],
											   [0.372, 0.346], [0.300, 0.374]]), fur)

		if roofs:
			var base: float = org.y + s * 0.905
			ci.draw_rect(Rect2(Vector2(org.x, base), Vector2(s, s * 0.10)), Color("#05030C"))
			var rr := RandomNumberGenerator.new()
			rr.seed = 77
			var x: float = org.x
			while x < org.x + s:
				var bw: float = rr.randf_range(s * 0.050, s * 0.110)
				var bh: float = rr.randf_range(s * 0.018, s * 0.058)
				ci.draw_rect(Rect2(Vector2(x, base - bh), Vector2(bw, bh + 4.0)),
							 Color("#05030C"))
				x += bw + rr.randf_range(2.0, 9.0)

	static func _poly(s: float, org: Vector2, qs: Array) -> PackedVector2Array:
		var o := PackedVector2Array()
		for q in qs:
			o.append(org + Vector2(q[0] * s, q[1] * s))
		return o

	## Dolunay — ikon ve afiş aynı ayı kullanır.
	static func moon(ci: CanvasItem, c: Vector2, r: float) -> void:
		for k in 14:
			var f := float(k) / 13.0
			ci.draw_circle(c, r + f * r * 0.55, Color(1.0, 0.94, 0.76, 0.050 * (1.0 - f)))
		ci.draw_circle(c, r, Color("#FFF7E2"))
		ci.draw_circle(c + Vector2(-r * 0.32, -r * 0.23), r * 0.167, Color("#E7DCC0"))
		ci.draw_circle(c + Vector2(r * 0.25, r * 0.25), r * 0.124, Color("#EADFC5"))
		ci.draw_circle(c + Vector2(r * 0.11, -r * 0.47), r * 0.087, Color("#ECE2CA"))


class IconArt extends Node2D:
	const S := 1024.0

	func _draw() -> void:
		var c := Vector2(S * 0.5, S * 0.5)
		# GECE GÖĞÜ: vinyet — yuvarlak köşeli maskede bile derinlik verir
		for i in 46:
			var t := 1.0 - float(i) / 45.0
			draw_circle(c, S * 0.80 * t + S * 0.06,
						Color("#41215F").lerp(Color("#07051A"), 1.0 - t))
		var rng := RandomNumberGenerator.new()
		rng.seed = 20260730
		for i in 54:
			draw_circle(Vector2(rng.randf() * S, rng.randf() * S * 0.80),
						rng.randf_range(1.4, 4.2),
						Color(1, 1, 1, rng.randf_range(0.16, 0.66)))
		WolfShape.moon(self, Vector2(S * 0.55, S * 0.40), S * 0.275)
		WolfShape.paint(self, S, Vector2.ZERO, true)


class FeatureArt extends Node2D:
	## PLAY STORE AFİŞİ 1024x500. Metin SAĞDA durur: dar ekranda afişin solu
	## kırpılsa bile başlık okunur kalır. Mağaza afişlerinde en sık yapılan hata
	## başlığı ortaya koyup kırptırmaktır.
	const W := 1024.0
	const H := 500.0

	func _draw() -> void:
		for i in 40:
			var t := float(i) / 39.0
			draw_rect(Rect2(Vector2(0.0, t * H), Vector2(W, H / 40.0 + 1.0)),
					  Color("#0A0722").lerp(Color("#3E1F5C"), pow(t, 0.8)), true)
		var rng := RandomNumberGenerator.new()
		rng.seed = 4242
		for i in 70:
			draw_circle(Vector2(rng.randf() * W, rng.randf() * H * 0.8),
						rng.randf_range(1.0, 2.6), Color(1, 1, 1, rng.randf_range(0.15, 0.6)))
		WolfShape.moon(self, Vector2(W * 0.235, H * 0.40), H * 0.235)
		# siluet: afiş yüksekliğine göre ölçeklenir, çatı şeridi ayrı çizilir
		WolfShape.paint(self, H * 0.98, Vector2(W * 0.055, H * 0.02), false)
		draw_rect(Rect2(Vector2(0.0, H * 0.90), Vector2(W, H * 0.10)), Color("#05030C"))
		var rr := RandomNumberGenerator.new()
		rr.seed = 77
		var x := 0.0
		while x < W:
			var bw: float = rr.randf_range(W * 0.030, W * 0.070)
			var bh: float = rr.randf_range(H * 0.020, H * 0.070)
			draw_rect(Rect2(Vector2(x, H * 0.90 - bh), Vector2(bw, bh + 4.0)),
					  Color("#05030C"))
			x += bw + rr.randf_range(2.0, 12.0)
		var f := ThemeDB.fallback_font
		draw_string(f, Vector2(W * 0.47, H * 0.46), "NIGHT HUNT",
					HORIZONTAL_ALIGNMENT_LEFT, -1, 66, Color("#FFF3D6"))
		draw_rect(Rect2(Vector2(W * 0.472, H * 0.52), Vector2(W * 0.19, 4.0)),
				  Color("#FFC24A"), true)
		draw_string(f, Vector2(W * 0.472, H * 0.63), "Vurduğun yer önemli",
					HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#C9A6E8"))


class AdaptiveArt extends Node2D:
	## Android uyarlanabilir ikon ÖN PLANI. Zemin ayrı bir düz katman olduğu için
	## burada yalnız konu çizilir ve güvenli alan içinde tutulur.
	## `mono` tek renk (tema ikonu) sürümüdür — Android 13+ tek renkli ikon ister.
	const S := 1024.0
	var mono := false

	func _draw() -> void:
		var sc := S * 0.62                      # güvenli alan
		var org := Vector2(S * 0.5 - sc * 0.5, S * 0.5 - sc * 0.52)
		if mono:
			# TEK RENK: yalnız dış hat. Ay ve göz de aynı renge iner, yoksa
			# tema ikonu lekeye döner.
			var pts := PackedVector2Array()
			for q in [[0.165,0.408],[0.205,0.366],[0.292,0.344],[0.348,0.314],
					  [0.374,0.258],[0.400,0.284],[0.426,0.156],[0.480,0.294],
					  [0.524,0.334],[0.562,0.392],[0.620,0.428],[0.594,0.470],
					  [0.666,0.508],[0.636,0.552],[0.714,0.598],[0.682,0.642],
					  [0.764,0.700],[0.736,0.744],[0.830,0.822],[0.862,0.905],
					  [0.298,0.905],[0.318,0.780],[0.292,0.686],[0.306,0.606],
					  [0.260,0.550],[0.212,0.498],[0.176,0.452]]:
				pts.append(org + Vector2(q[0] * sc, q[1] * sc))
			draw_colored_polygon(pts, Color(1, 1, 1, 1))
			draw_colored_polygon(WolfShape._poly(sc, org,
				[[0.190,0.400],[0.340,0.430],[0.205,0.478]]), Color(0, 0, 0, 0))
		else:
			WolfShape.moon(self, org + Vector2(sc * 0.55, sc * 0.40), sc * 0.245)
			WolfShape.paint(self, sc, org, false)
