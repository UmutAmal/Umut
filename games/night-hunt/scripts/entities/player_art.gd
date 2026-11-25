class_name PlayerArt
extends Node2D
## OYUNCU ÇİZİMİ — kod-çizimli. Referansın piksel üslubu TAKLİT EDİLMEZ.
##
## İLK SÜRÜM YANLIŞTI: beyaz gömlek + mavi pantolon + daire kafa. Ekran
## görüntüsünde gece sahnesinin ortasında "çöp adam" gibi duruyordu ve
## AVCI olduğu hiç okunmuyordu. Bir kahramanın kim olduğu siluetten belli
## olmalı: geniş şapka, uçuşan pardösü, çizme, omuz askısı.
##
## Silah nişan yönünde uzanır — oyuncunun nereye baktığı tek bakışta bellidir.
## Pardösü koşarken arkaya savrulur; hareket hissi ayrı animasyon değil, tek
## bir açı hesabı.

var aim := Vector2.RIGHT
var moving := false
var _t := 0.0

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var coat := Color("#3B2A46")          # pardösü — mor-kahve, gece paletiyle uyumlu
	var coat_lit := Color("#54405F")
	var shirt := Color("#B9A98C")
	var skin := Color("#E8C4A0")
	var leather := Color("#4A3524")
	var steel := Color("#20242C")
	var lean: float = clampf(aim.x, -1.0, 1.0)
	var f: float = 1.0 if lean >= 0.0 else -1.0
	var step: float = sin(_t * 11.0) * (6.0 if moving else 0.0)
	var sway: float = sin(_t * 2.4) * 1.6      # dururken hafif nefes salınımı

	_siluet(lean, f, step, sway)

	# ── PARDÖSÜ ETEĞİ (arkada) — koşarken savrulur ──────────────────────────
	var flare: float = (10.0 if moving else 3.0) + absf(step) * 0.5
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9.0, -6.0), Vector2(9.0, -6.0),
		Vector2(11.0 - f * flare, 24.0), Vector2(-11.0 - f * flare, 24.0)]),
		coat.darkened(0.22))

	# ── BACAKLAR + ÇİZMELER ─────────────────────────────────────────────────
	for sx in [-1.0, 1.0]:
		var sgn: float = sx * step
		draw_line(Vector2(sx * 4.0, 8.0), Vector2(sx * 5.0 + sgn, 25.0),
				  steel.lightened(0.10) if sx < 0.0 else steel, 7.0)
		# çizme burnu baktığı yöne
		draw_colored_polygon(PackedVector2Array([
			Vector2(sx * 5.0 + sgn - 4.0, 24.0), Vector2(sx * 5.0 + sgn + f * 9.0, 24.5),
			Vector2(sx * 5.0 + sgn + f * 8.0, 30.0), Vector2(sx * 5.0 + sgn - 4.0, 30.0)]),
			leather.darkened(0.25) if sx < 0.0 else leather)

	# ── GÖVDE: gömlek üstüne açık pardösü ───────────────────────────────────
	draw_line(Vector2(0.0, -14.0 + sway * 0.3), Vector2(0.0, 10.0), shirt, 11.0)
	for sx in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(sx * 2.0, -19.0), Vector2(sx * 10.0, -17.0),
			Vector2(sx * 11.0, 8.0), Vector2(sx * 3.0, 8.0)]),
			coat if sx * f > 0.0 else coat.darkened(0.20))
	# omuz askısı — çapraz kayış, avcı olduğunu anlatan ayrıntı
	draw_line(Vector2(-8.0, -17.0), Vector2(7.0, 4.0), leather, 3.4)
	draw_circle(Vector2(1.0, -7.0), 2.2, Color("#C8A64A"))
	# kemer + fişeklik
	draw_rect(Rect2(Vector2(-10.0, 6.0), Vector2(20.0, 5.0)), leather.darkened(0.15), true)
	for i in 4:
		draw_rect(Rect2(Vector2(-8.0 + float(i) * 4.6, 6.6), Vector2(2.4, 3.8)),
				  Color("#C9A24E"), true)

	# ── KAFA + GENİŞ KENARLI ŞAPKA ──────────────────────────────────────────
	var hp := Vector2(lean * 2.0, -25.0 + sway * 0.4)
	draw_circle(hp, 8.4, skin)
	draw_arc(hp, 8.4, 0.0, TAU, 18, skin.darkened(0.45), 1.6)
	# sakal gölgesi — yüz düz bir daire gibi durmasın
	draw_circle(hp + Vector2(f * 1.5, 3.4), 5.4, skin.darkened(0.22))
	draw_circle(hp + Vector2(f * 3.2, -1.0), 1.5, Color("#20161A"))   # göz
	# şapka: kenar + kubbe + bant
	draw_colored_polygon(PackedVector2Array([
		Vector2(hp.x - 17.0, hp.y - 5.0), Vector2(hp.x + 17.0, hp.y - 5.0),
		Vector2(hp.x + 14.0, hp.y - 9.0), Vector2(hp.x - 14.0, hp.y - 9.0)]), coat_lit)
	draw_colored_polygon(PackedVector2Array([
		Vector2(hp.x - 9.0, hp.y - 8.0), Vector2(hp.x + 9.0, hp.y - 8.0),
		Vector2(hp.x + 7.0, hp.y - 20.0), Vector2(hp.x - 7.0, hp.y - 20.0)]), coat_lit)
	draw_rect(Rect2(Vector2(hp.x - 9.0, hp.y - 12.0), Vector2(18.0, 3.4)), leather, true)

	# ── SİLAH: nişan yönünde. Namlu + dipçik + kabza. ────────────────────────
	var a := aim.normalized()
	var n := Vector2(-a.y, a.x)
	var grip := Vector2(0.0, -8.0)
	draw_line(grip - a * 10.0, grip + a * 34.0, steel, 6.0)               # gövde
	draw_line(grip + a * 14.0, grip + a * 36.0, Color("#4A5260"), 3.2)    # namlu
	draw_line(grip - a * 10.0 + n * 3.0, grip - a * 2.0 + n * 5.0, leather, 5.0)  # dipçik
	draw_circle(grip + a * 8.0, 2.4, Color("#6A727E"))                    # sürgü
	# eller silahı kavrar
	draw_line(Vector2(0.0, -10.0), grip + a * 16.0, coat_lit, 5.4)
	draw_circle(grip + a * 16.0, 3.0, skin)
	draw_circle(grip + a * 2.0, 2.8, skin)


## ── SİLUET KONTURU — FİGÜRÜ ZEMİNDEN AYIRAN TEK ŞEY ─────────────────────────
##
## ÖLÇÜLDÜ (`tools/qa/figureground.py`, 2026-09-30): avcı 1,58:1 ile sahnenin
## EN KÖTÜ figürüydü — beş figürün en düşüğü, ve kahramanın kendisi. Sebep
## ekranda görülüyor: figür ORTA tonda (0,263) ve zemin bandı AÇIK (0,446);
## yani ne koyu bir siluet ne parlak bir vurgu, ikisinin arasında bir leke.
##
## Kontur, değer bandı kaldıracının tükendiği yerde kalan tek araç: figürün
## kendi renklerini KORUYARAK kenarına sert bir sınır koyar. Gündüz sahnesinde
## açık zemine karşı kazanç verir; gece sahnesinde zemin zaten koyu olduğu için
## görünmez kalır ve zararı olmaz — yani kazandığı yerde kazanır, ötekinde
## nötrdür. (Değer bandını hedef değil TABAN olarak uygulama kuralının 2B'deki
## karşılığı: mevcut sanat yönüne dokunma, üstüne ekle.)
func _siluet(lean: float, f: float, step: float, sway: float) -> void:
	var k := Color("#13101A")     # konturun kendisi: paletin en koyu ucu
	var g := 3.0                  # şişirme yarıçapı (px)
	# pardösü eteği
	var flare: float = (10.0 if moving else 3.0) + absf(step) * 0.5
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9.0 - g, -6.0 - g), Vector2(9.0 + g, -6.0 - g),
		Vector2(11.0 + g - f * flare, 24.0 + g), Vector2(-11.0 - g - f * flare, 24.0 + g)]), k)
	# bacaklar ve çizmeler
	for sx in [-1.0, 1.0]:
		var sgn: float = sx * step
		draw_line(Vector2(sx * 4.0, 8.0), Vector2(sx * 5.0 + sgn, 25.0), k, 7.0 + g * 2.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(sx * 5.0 + sgn - 4.0 - g, 24.0), Vector2(sx * 5.0 + sgn + f * 9.0 + g, 24.5 - g),
			Vector2(sx * 5.0 + sgn + f * 8.0 + g, 30.0 + g), Vector2(sx * 5.0 + sgn - 4.0 - g, 30.0 + g)]), k)
	# gövde
	draw_line(Vector2(0.0, -19.0 - g), Vector2(0.0, 10.0), k, 22.0 + g)
	# kafa ve şapka
	var hp := Vector2(lean * 2.0, -25.0 + sway * 0.4)
	draw_circle(hp, 8.4 + g, k)
	draw_colored_polygon(PackedVector2Array([
		Vector2(hp.x - 17.0 - g, hp.y - 5.0 + g), Vector2(hp.x + 17.0 + g, hp.y - 5.0 + g),
		Vector2(hp.x + 14.0 + g, hp.y - 9.0 - g), Vector2(hp.x - 14.0 - g, hp.y - 9.0 - g)]), k)
	draw_colored_polygon(PackedVector2Array([
		Vector2(hp.x - 9.0 - g, hp.y - 8.0), Vector2(hp.x + 9.0 + g, hp.y - 8.0),
		Vector2(hp.x + 7.0 + g, hp.y - 20.0 - g), Vector2(hp.x - 7.0 - g, hp.y - 20.0 - g)]), k)
	# silah — nişan yönünde uzanan kol siluetin bir parçası
	var a := aim.normalized()
	draw_line(Vector2(0.0, -8.0) - a * 10.0, Vector2(0.0, -8.0) + a * 34.0, k, 6.0 + g * 2.0)
