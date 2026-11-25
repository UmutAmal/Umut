class_name LimbArt
extends Node2D
## UZUV ÇİZİMİ — kod-çizimli, sıfır varlık.
##
## Referansın piksel üslubu TAKLİT EDİLMEZ (hukuki sınır + kendi kimliğimiz).
##
## İLK SÜRÜM YANLIŞTI: altı uzvun altısı da tek mor renkti. Ekran görüntüsünde
## düşman "mor leke" gibi okunuyordu — kurtadam mı vampir mi anlaşılmıyordu.
## Bir düşman türü oyuncuya SİLUETTEN belli olmalı; renk farkı yetmez, ŞEKİL
## farkı gerekir. Bu yüzden artık her uzuv türe göre AYRI çizilir:
##   · vampir   : soluk ten, sivri saç, kırmızı pelerin, siyah takım, sivri diş
##   · kurtadam : kürk, sivri kulak + burun (profilden çıkıntı), pençe, yırtık pantolon
## Uzuv kutusu aynı kalır (fizik değişmez) — yalnız içine çizilen şey değişir.

enum Kind { VAMPIR, KURTADAM }

var limb := 0
var half := Vector2(10.0, 20.0)
var tone := Color("#8A6BA8")
var kind := Kind.VAMPIR
var facing := -1.0
## Uzuv hasarı 0–100. Düştükçe yara izi ve kan görünür — hasar GÖRÜNÜR olmalı.
var damage := 0.0
## Arka uzuv mu — gövdenin gerisinde kalanlar koyulaştırılır (derinlik ipucu).
var back := false

func _capsule(h: Vector2, c: Color) -> void:
	draw_circle(Vector2(0.0, -h.y + h.x), h.x, c)
	draw_circle(Vector2(0.0, h.y - h.x), h.x, c)
	draw_rect(Rect2(Vector2(-h.x, -h.y + h.x),
					Vector2(h.x * 2.0, (h.y - h.x) * 2.0)), c, true)

func _outline(h: Vector2, c: Color, w := 2.0) -> void:
	draw_arc(Vector2(0.0, -h.y + h.x), h.x, PI, TAU, 14, c, w)
	draw_arc(Vector2(0.0, h.y - h.x), h.x, 0.0, PI, 14, c, w)
	draw_line(Vector2(-h.x, -h.y + h.x), Vector2(-h.x, h.y - h.x), c, w)
	draw_line(Vector2(h.x, -h.y + h.x), Vector2(h.x, h.y - h.x), c, w)

func _draw() -> void:
	var wolf := kind == Kind.KURTADAM
	# ── PALET: türe göre. `tone` dalga rengi olarak hafif karıştırılır ki
	#    aynı türden düşmanlar birbirinin kopyası gibi durmasın.
	var fur := Color("#6B5136").lerp(tone, 0.22)      # kurtadam kürkü
	var skin := Color("#D8CFC0").lerp(tone, 0.18)     # vampir teni
	var suit := Color("#241A2E").lerp(tone, 0.30)     # vampir takımı
	var cape := Color("#8E1220").lerp(tone, 0.15)     # pelerin
	if back:
		fur = fur.darkened(0.34)
		skin = skin.darkened(0.30)
		suit = suit.darkened(0.34)
	var body: Color = fur if wolf else suit
	var dark := body.darkened(0.45)

	match limb:
		0:  _head(wolf, fur, skin, dark)
		1:  _torso(wolf, fur, suit, cape, dark)
		2, 3: _arm(wolf, fur, suit, skin, dark)
		_:  _leg(wolf, fur, suit, dark)

	# ── HASAR: uzuv canı düştükçe koyu yara lekeleri. Oyuncu hangi uzvu
	#    vurduğunu GÖRSÜN — sayı okumadan.
	if damage > 0.01:
		var n := int(clampf(damage * 3.0, 1.0, 4.0))
		var rng := RandomNumberGenerator.new()
		rng.seed = limb * 977 + 31
		for i in n:
			var p := Vector2(rng.randf_range(-half.x * 0.7, half.x * 0.7),
							 rng.randf_range(-half.y * 0.7, half.y * 0.7))
			draw_circle(p, rng.randf_range(1.8, 3.4), Color(0.35, 0.03, 0.05,
					clampf(damage, 0.0, 1.0) * 0.85))

func _head(wolf: bool, fur: Color, skin: Color, dark: Color) -> void:
	if wolf:
		# KULAKLAR — siluetin en ayırt edici parçası, kafadan ÖNCE çizilir
		for sx in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([
				Vector2(sx * 4.5, -half.y + 2.0), Vector2(sx * 9.5, -half.y - 9.0),
				Vector2(sx * 10.0, -half.y + 3.5)]), fur.darkened(0.12))
		_capsule(half, fur)
		# BURUN/AĞIZ — baktığı yöne uzanan çıkıntı
		var f: float = facing
		draw_colored_polygon(PackedVector2Array([
			Vector2(f * 3.0, -3.0), Vector2(f * 15.5, 1.5),
			Vector2(f * 14.5, 6.0), Vector2(f * 2.5, 7.0)]), fur.lightened(0.10))
		draw_circle(Vector2(f * 14.2, 2.4), 2.2, Color("#1A1116"))
		# DİŞLER
		for i in 3:
			var tx: float = f * (6.5 + i * 3.4)
			draw_colored_polygon(PackedVector2Array([
				Vector2(tx - 1.4, 4.0), Vector2(tx + 1.4, 4.0), Vector2(tx, 8.0)]),
				Color("#F2EAD8"))
		_outline(half, dark)
		draw_circle(Vector2(-3.0, -4.5), 2.6, Color("#FFE9A8"))
		draw_circle(Vector2(4.5, -4.5), 2.6, Color("#FFE9A8"))
		draw_circle(Vector2(-3.0, -4.5), 1.2, Color("#3A1508"))
		draw_circle(Vector2(4.5, -4.5), 1.2, Color("#3A1508"))
	else:
		_capsule(half, skin)
		# SİVRİ SAÇ (widow's peak) — vampirin imzası
		draw_colored_polygon(PackedVector2Array([
			Vector2(-half.x, -half.y + 2.0), Vector2(half.x, -half.y + 2.0),
			Vector2(half.x - 1.0, -2.0), Vector2(0.0, 4.0), Vector2(-half.x + 1.0, -2.0)]),
			Color("#150E1C"))
		_outline(half, dark)
		draw_circle(Vector2(-4.0, -1.0), 2.8, Color("#FFF3D0"))
		draw_circle(Vector2(4.0, -1.0), 2.8, Color("#FFF3D0"))
		draw_circle(Vector2(-4.0, -1.0), 1.4, Color("#B02020"))
		draw_circle(Vector2(4.0, -1.0), 1.4, Color("#B02020"))
		# SİVRİ DİŞLER
		for tx in [-3.5, 3.5]:
			draw_colored_polygon(PackedVector2Array([
				Vector2(tx - 1.5, 6.0), Vector2(tx + 1.5, 6.0), Vector2(tx, 11.0)]),
				Color("#FFFFFF"))

func _torso(wolf: bool, fur: Color, suit: Color, cape: Color, dark: Color) -> void:
	if wolf:
		_capsule(half, fur)
		# KARIN KÜRKÜ — açık leke, gövdeye hacim verir
		draw_colored_polygon(PackedVector2Array([
			Vector2(-half.x * 0.45, -half.y + 6.0), Vector2(half.x * 0.45, -half.y + 6.0),
			Vector2(half.x * 0.30, half.y - 4.0), Vector2(-half.x * 0.30, half.y - 4.0)]),
			fur.lightened(0.24))
		# YIRTIK PANTOLON KUŞAĞI — dönüşmüş insan olduğu okunur
		draw_rect(Rect2(Vector2(-half.x, half.y - 9.0), Vector2(half.x * 2.0, 7.0)),
				  Color("#2E2A3A"), true)
	else:
		# PELERİN gövdeden geniş — silueti vampir yapan şey bu
		var cw: float = half.x * 1.85
		draw_colored_polygon(PackedVector2Array([
			Vector2(-cw * 0.55, -half.y + 4.0), Vector2(cw * 0.55, -half.y + 4.0),
			Vector2(cw, half.y + 6.0), Vector2(-cw, half.y + 6.0)]), cape.darkened(0.35))
		_capsule(half, suit)
		# YAKA — iki kanat
		for sx in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([
				Vector2(0.0, -half.y + 3.0), Vector2(sx * half.x * 1.5, -half.y - 4.0),
				Vector2(sx * half.x * 0.9, -half.y + 12.0)]), cape)
		# GÖMLEK YAKASI + madalyon
		draw_colored_polygon(PackedVector2Array([
			Vector2(-4.0, -half.y + 4.0), Vector2(4.0, -half.y + 4.0),
			Vector2(0.0, -half.y + 16.0)]), Color("#E8E2D4"))
		draw_circle(Vector2(0.0, -half.y + 19.0), 2.6, Color("#C8A64A"))
	_outline(half, dark)

func _arm(wolf: bool, fur: Color, suit: Color, skin: Color, dark: Color) -> void:
	_capsule(half, fur if wolf else suit)
	_outline(half, dark)
	if wolf:
		# PENÇELER — kolun ucunda üç tırnak
		for i in 3:
			var cx: float = (float(i) - 1.0) * 3.4
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 1.3, half.y - 3.0), Vector2(cx + 1.3, half.y - 3.0),
				Vector2(cx, half.y + 6.0)]), Color("#EDE4CE"))
	else:
		draw_circle(Vector2(0.0, half.y - half.x), half.x * 0.92, skin)
		draw_arc(Vector2(0.0, half.y - half.x), half.x * 0.92, 0.0, TAU, 14,
				 skin.darkened(0.4), 1.6)

func _leg(wolf: bool, fur: Color, suit: Color, dark: Color) -> void:
	_capsule(half, fur if wolf else suit.darkened(0.18))
	_outline(half, dark)
	if wolf:
		# DİZ ALTI KÜRK PÜSKÜLÜ + pençe ayak
		draw_colored_polygon(PackedVector2Array([
			Vector2(-half.x, 0.0), Vector2(half.x, 0.0),
			Vector2(half.x * 0.6, 7.0), Vector2(-half.x * 0.6, 7.0)]), fur.lightened(0.16))
		draw_colored_polygon(PackedVector2Array([
			Vector2(-half.x, half.y - 2.0), Vector2(facing * half.x * 2.4, half.y - 1.0),
			Vector2(facing * half.x * 2.2, half.y + 4.0), Vector2(-half.x, half.y + 4.0)]),
			fur.darkened(0.18))
	else:
		# AYAKKABI — parlak siyah, vampiri "giyimli" gösterir
		draw_colored_polygon(PackedVector2Array([
			Vector2(-half.x, half.y - 4.0), Vector2(facing * half.x * 2.2, half.y - 3.0),
			Vector2(facing * half.x * 2.0, half.y + 3.0), Vector2(-half.x, half.y + 3.0)]),
			Color("#12101A"))
