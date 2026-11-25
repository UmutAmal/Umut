class_name OkeyRoundButton
extends Control
## YUVARLAK EYLEM DÜĞMESİ — referanstaki turuncu daireler.
##
## Referans uygulamalarda oyun eylemleri (SERİ AÇ · ÇİFT AÇ · İŞLE · GERİ AL) masanın
## köşelerinde YUVARLAK TURUNCU düğmelerdir. Dikdörtgen menü düğmesi değil, çünkü
## bunlar menü değil OYUN HAMLESİ — ayrı bir görsel sınıf olmaları oyuncunun onları
## masanın parçası olarak okumasını sağlar.
##
## Gövde: dış koyu halka + iç turuncu geçiş + üst iç parlaklık + alt dudak.

signal pressed()

var label := tr("SERİ")
var sub := ""
var enabled := true
var _font: Font
var _down := false

func setup(at: Vector2, rad: float, label_: String, sub_: String, font: Font = null) -> void:
	label = label_
	sub = sub_
	_font = font
	size = Vector2(rad * 2.0, rad * 2.0)
	position = at - size * 0.5
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_down = (e as InputEventMouseButton).pressed
		queue_redraw()
		if not _down and enabled:
			pressed.emit()

func _draw() -> void:
	var c := size * 0.5
	var r: float = size.x * 0.5
	var off: float = 3.0 if _down else 0.0
	# gölge
	draw_circle(c + Vector2(0, 5.0 - off), r, Color(0, 0, 0, 0.40))
	# alt dudak (koyu turuncu)
	draw_circle(c + Vector2(0, 4.0 - off), r - 1.0, Color("#8A3A08") if enabled else Color(0.25, 0.25, 0.28))
	# gövde geçişi: üstten alta açıktan koyuya
	var top := Color("#FFA53A") if enabled else Color(0.42, 0.42, 0.46)
	var bot := Color("#E8730E") if enabled else Color(0.32, 0.32, 0.36)
	for i in 22:
		var t := float(i) / 21.0
		var rr: float = r - 1.0 - t * 0.4
		draw_circle(c + Vector2(0.0, -off + (t - 0.5) * (r * 0.06)), rr, top.lerp(bot, t))
	# üst iç parlaklık
	draw_arc(c + Vector2(0, -off - r * 0.30), r * 0.62, PI * 1.12, PI * 1.88, 24,
			 Color(1, 1, 1, 0.30), 5.0)
	# dış halka
	draw_arc(c + Vector2(0, -off), r - 1.0, 0.0, TAU, 48, Color("#7A3206"), 2.5)

	var f: Font = _font if _font else ThemeDB.fallback_font
	var fs := 17 if sub == "" else 16
	# METİN DAİREYE SIĞDIRILIR — ÖLÇÜLDÜ (tests/yuvarlak_dugme_tasma.gd):
	# etiket eskiden `draw_string(..., -1, fs)` ile TEK SATIR, sarmasız ve
	# kırpmasız çiziliyordu; genişliği kendisi ölçüp ORTALADIĞI için uzun metin
	# dairenin İKİ YANINDAN birden taşıyordu. Türkçe "SERİ AÇ" 80 px daireye
	# sığdığı için hiç görülmemiş; Fransızca karşılığı **195 px**, yani çapın
	# 2,4 katı. Dört dilde toplam 16 taşma vardı.
	#
	# Çözüm iki katmanlı: önce boşluktan İKİ SATIRA sarılır, sonra sığana kadar
	# punto küçültülür (taban 11). Böylece bugünkü metinler sığar ve YARIN
	# eklenecek uzun bir çeviri de düğmeyi bozamaz.
	var ic: float = r * 2.0 - 10.0
	var satirlar := _sigdir(f, label, fs, ic)
	var lfs: int = int(satirlar[0])
	var l1: String = String(satirlar[1])
	var l2: String = String(satirlar[2])
	var y: float = c.y - off + (5.0 if sub == "" else -2.0)
	if l2 != "":
		y -= float(lfs) * 0.45
	var renk: Color = Color("#FFFFFF") if enabled else Color(1, 1, 1, 0.45)
	var w := f.get_string_size(l1, HORIZONTAL_ALIGNMENT_CENTER, -1, lfs).x
	draw_string(f, Vector2(c.x - w * 0.5, y), l1, HORIZONTAL_ALIGNMENT_LEFT, -1, lfs, renk)
	if l2 != "":
		var w2b := f.get_string_size(l2, HORIZONTAL_ALIGNMENT_CENTER, -1, lfs).x
		draw_string(f, Vector2(c.x - w2b * 0.5, y + float(lfs) * 0.95), l2,
					HORIZONTAL_ALIGNMENT_LEFT, -1, lfs, renk)
	if sub != "":
		var w2 := f.get_string_size(sub, HORIZONTAL_ALIGNMENT_CENTER, -1, 13).x
		draw_string(f, Vector2(c.x - w2 * 0.5, y + 17.0), sub,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1, 0.80))


## Metni `ic` genişliğine sığdır: en çok iki satır, punto `fs`ten 11'e kadar iner.
## Döner: [punto, satır1, satır2]. Tek satır yetiyorsa satır2 boştur.
## STATİK DEĞİL — çizim sırasında çağrılır ve yalnız ölçüm yapar.
func _sigdir(f: Font, metin: String, fs: int, ic: float) -> Array:
	if f.get_string_size(metin, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x <= ic:
		return [fs, metin, ""]
	var kelimeler := metin.split(" ", false)
	var punto := fs
	while punto >= 11:
		if f.get_string_size(metin, HORIZONTAL_ALIGNMENT_CENTER, -1, punto).x <= ic:
			return [punto, metin, ""]
		if kelimeler.size() >= 2:
			# En dengeli bölme noktasını ara: iki satırın uzunu en küçük olsun.
			var en_iyi := -1
			var en_dar := 1.0e9
			for b in range(1, kelimeler.size()):
				var a := " ".join(kelimeler.slice(0, b))
				var c2 := " ".join(kelimeler.slice(b))
				var g: float = maxf(
					f.get_string_size(a, HORIZONTAL_ALIGNMENT_CENTER, -1, punto).x,
					f.get_string_size(c2, HORIZONTAL_ALIGNMENT_CENTER, -1, punto).x)
				if g < en_dar:
					en_dar = g
					en_iyi = b
			if en_iyi > 0 and en_dar <= ic:
				return [punto, " ".join(kelimeler.slice(0, en_iyi)),
						" ".join(kelimeler.slice(en_iyi))]
		punto -= 1
	# 11 puntoda bile sığmıyorsa en dengeli bölmeyle 11'de çiz — kırpmak yerine
	# küçük ama TAM metin göstermek yeğdir; düğmenin ne yaptığı okunmalı.
	if kelimeler.size() >= 2:
		var orta: int = int(kelimeler.size() / 2)
		return [11, " ".join(kelimeler.slice(0, orta)), " ".join(kelimeler.slice(orta))]
	return [11, metin, ""]
