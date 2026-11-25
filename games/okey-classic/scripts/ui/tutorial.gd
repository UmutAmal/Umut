class_name OkeyTutorial
extends Control
## ÖĞRETİCİ — ilk açılışta beş adımda okey.
##
## NEDEN GEREKLİ: okey Türkiye'de bilinen bir oyun ama uygulamanın KENDİ kuralları
## (hangi taş alınabilir, gösterge ne işe yarar, okey hangisi) öğrenilmek zorunda.
## Öğretici olmayan okey uygulamasında yeni oyuncu ilk elde ne yapacağını bilemez,
## rastgele dokunur ve çıkar.
##
## TASARIM: metin duvarı DEĞİL. Her adım masanın BİR PARÇASINI karartmadan bırakır
## ("işaret et ve anlat"), tek cümle söyler, dokununca ilerler. Beş adım, çünkü
## daha fazlası okunmaz.

signal finished()

## ── `const` DEĞİL: `tr()` SABİT İFADE DEĞİLDİR ────────────────────────────
##
## Bu dizi `const STEPS` idi ve ilk öğenin başlığında `tr("GÖSTERGE")` vardı.
## `tr()` çalışma-anı fonksiyonudur; sabit ifade olamaz. Sonuç:
##
##     Parse Error: Assigned value for constant "STEPS" isn't a constant expression
##     Compile Error: Failed to compile depended scripts  (main.gd:0)
##
## Yani **okey-classic'in tamamı derlenmiyordu** — oyun gerçek cihazda hiç
## açılmazdı. On testin onu da geçiyordu, çünkü okey testlerinin HİÇBİRİ
## `Main.tscn`'i yüklemiyor: kusur test kapsamının dışındaydı.
## `tools/qa/derleme.py` eklendiği ilk koşuda bunu yakaladı.
##
## Düzeltme sabiti değişkene çevirmekle kalmıyor: başlıklar artık ÇEVİRİ
## ANAHTARI olarak duruyor ve `tr()` gösterim anında çağrılıyor. Böylece dil
## değiştiğinde öğretici de değişir — `const` içinde çözülmüş metin, dil
## değişse bile eski dilde donup kalırdı.
var STEPS := [
	{"t": "GÖSTERGE", "d": "Bu taşın BİR ÜSTÜ o elin okeyidir. Okey her taşın yerine geçer.",
	 "r": Rect2(0.40, 0.36, 0.20, 0.22)},
	{"t": "ISTAKAN", "d": "Taşların burada. Sürükleyerek dizebilir, DİZ düğmesiyle otomatik dizdirebilirsin.",
	 "r": Rect2(0.26, 0.62, 0.48, 0.32)},
	{"t": "TAŞ ÇEK", "d": "Sıran gelince ortadaki desteye dokunarak taş çek.",
	 "r": Rect2(0.34, 0.36, 0.14, 0.22)},
	{"t": "SOLDAKİNİN ATTIĞI", "d": "Yalnız SOLUNDAKİ oyuncunun attığı taşı alabilirsin. Altın çerçeveli olan odur.",
	 "r": Rect2(0.08, 0.36, 0.16, 0.24)},
	{"t": "PER YAP", "d": "Aynı renkten ardışık üç taş (5-6-7) ya da aynı sayıdan farklı renk üç taş (7-7-7). Hepsini perleyince bitirirsin.",
	 "r": Rect2(0.26, 0.62, 0.48, 0.32)},
]

var _i := 0
var _font: Font
var accent := "#FFD166"

func setup(accent_: String, font: Font = null) -> void:
	accent = accent_
	_font = font
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

## ATLA düğmesinin alanı. Çizim ve girdi AYNI hesabı kullanır — ayrı ayrı
## yazılırsa biri değişince diğeri kayar ve düğme görünürde başka yerde olur.
func _atla_alani() -> Rect2:
	return Rect2(size.x - 132.0, 24.0, 108.0, 44.0)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		# ── ATLA — ÖLÇÜTLE GEREKÇELENDİRİLDİ ────────────────────────────────
		#
		# Bu öğretici 5 ADIM ve hepsi zorunluydu: oyuncu oyuna girmeden önce
		# beş kez dokunmak zorundaydı. Sektör ölçütü ilk tur turunu EN FAZLA
		# İKİ adımla sınırlamayı öneriyor; ayrıca "aha" anı 90 saniyeyi geçerse
		# oyuncuların önemli kısmı ikinci oturuma dönmüyor.
		#
		# İÇERİK SİLİNMEDİ: öğretici isteyen için olduğu gibi duruyor. Eklenen
		# tek şey çıkış kapısı — okey'i zaten bilen bir oyuncu (Türkiye'de
		# çoğunluk) tek dokunuşla masaya oturabiliyor.
		if _atla_alani().has_point((e as InputEventMouseButton).position):
			finished.emit()
			queue_free()
			return
		_i += 1
		if _i >= STEPS.size():
			finished.emit()
			queue_free()
			return
		queue_redraw()

func _draw() -> void:
	var st: Dictionary = STEPS[_i]
	# ── BAŞLIK **VE AÇIKLAMA** GÖSTERİM ANINDA ÇEVRİLİR ────────────────────
	# Yalnız başlık çevriliyordu. Cihazda görüldü (2026-08-31, İngilizce okey,
	# ilk el): kutunun başlığı "INDICATOR" yazarken gövdesi ham Türkçe
	# kalıyordu — "Bu taşın BİR ÜSTÜ o elin okeyidir." Yarı çevrilmiş bir
	# öğretici, çevrilmemiş olandan daha kötü görünür.
	st = st.duplicate()
	st["t"] = tr(String(st.get("t", "")))
	st["d"] = tr(String(st.get("d", "")))
	var rr: Rect2 = st["r"]
	var hole := Rect2(rr.position * size, rr.size * size)
	# KARARTMA DELİKLİ: anlatılan bölge açık kalır, gerisi kararır.
	# Tüm ekranı karartıp üstüne yazmak "işaret etme" etkisini yok eder.
	var d := Color(0.02, 0.03, 0.02, 0.80)
	draw_rect(Rect2(0, 0, size.x, hole.position.y), d, true)
	draw_rect(Rect2(0, hole.end.y, size.x, size.y - hole.end.y), d, true)
	draw_rect(Rect2(0, hole.position.y, hole.position.x, hole.size.y), d, true)
	draw_rect(Rect2(hole.end.x, hole.position.y, size.x - hole.end.x, hole.size.y), d, true)
	# vurgu çerçevesi
	var a := Color(accent)
	draw_rect(hole, a, false, 3.0)
	for i in 3:
		draw_rect(hole.grow(float(i) * 3.0), Color(a.r, a.g, a.b, 0.16 - float(i) * 0.05),
				  false, 2.0)

	var f: Font = _font if _font else ThemeDB.fallback_font
	# metin kutusu: deliğin ters tarafında dursun ki üstünü örtmesin
	var bw := minf(size.x * 0.66, 620.0)
	var bh := 116.0
	var by: float = (hole.end.y + 26.0) if hole.get_center().y < size.y * 0.5 \
		else (hole.position.y - bh - 26.0)
	var bx: float = size.x * 0.5 - bw * 0.5
	draw_rect(Rect2(bx + 3.0, by + 5.0, bw, bh), Color(0, 0, 0, 0.5), true)
	draw_rect(Rect2(bx, by, bw, bh), Color(0.07, 0.11, 0.09, 0.98), true)
	draw_rect(Rect2(bx, by, bw, bh), a, false, 2.0)
	draw_string(f, Vector2(bx + 20.0, by + 34.0), String(st["t"]),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 22, a)
	draw_multiline_string(f, Vector2(bx + 20.0, by + 62.0), String(st["d"]),
						  HORIZONTAL_ALIGNMENT_LEFT, bw - 40.0, 17, 2,
						  Color(1, 1, 1, 0.92))
	# Adım sayacı da çevrilir: "devam için dokun" ham Türkçeydi.
	var adim := tr("%d / %d  ·  devam için dokun") % [_i + 1, STEPS.size()]
	draw_string(f, Vector2(bx + bw - 210.0, by + bh - 12.0), adim,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.55))

	# ── ATLA DÜĞMESİ ────────────────────────────────────────────────────────
	# Sağ üstte, karartmanın üstünde. Belirgin ama baskın değil: öğretici hâlâ
	# varsayılan yol, atlamak bilinçli bir tercih.
	var ar := _atla_alani()
	draw_rect(Rect2(ar.position + Vector2(2, 3), ar.size), Color(0, 0, 0, 0.45), true)
	draw_rect(ar, Color(0.07, 0.11, 0.09, 0.95), true)
	draw_rect(ar, Color(a.r, a.g, a.b, 0.75), false, 2.0)
	draw_string(f, ar.position + Vector2(22.0, 29.0), tr("ATLA ✕"),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1, 1, 1, 0.88))
