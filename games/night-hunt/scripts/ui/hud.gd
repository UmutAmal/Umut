class_name NightHud
extends Control
## HUD — mermi, silah, dalga, skor.
##
## REFERANSTAN: sol üstte fişek sayacı ve altın. Bizde ek olarak SİLAH ADI ve
## DALGA/GECE göstergesi var, çünkü bizde silah seçimi ve gece/gündüz gerçek birer
## mekanik — göstergesi olmayan mekanik yok sayılır.

var _ammo := 0
var _mag := 0
var _reloading := false
var _weapon: Dictionary = {}
var _wave := 1
var _count := 0
var _night := 0.0
var _score := 0
var _kills := 0
var _flash := 0.0
## ── CAN — HUD'DA HİÇ GÖSTERİLMİYORDU ──────────────────────────────────────
## Oyuncunun canı vardı (100), hasar alıyordu, sıfırda ölüyordu; `player.gd`
## bunu `hasar_aldi` sinyaliyle duyuruyordu ama sinyal HİÇBİR YERE BAĞLI
## DEĞİLDİ ve HUD'da can öğesi YOKTU. Oyuncu ne kadar canı kaldığını göremiyor,
## ANİDEN ölüyordu. Dalga hayatta kalma oyununda bu, her saniye hissedilen bir
## eksik. (`player.gd:18` notu, canın hiç azalmadığı ESKİ kusuru anlatıyor —
## hasar düzeltilmiş ama GÖSTERGE eklenmemiş.)
## ── ÇENTİK / ANA EKRAN ÇUBUĞU PAYI ─────────────────────────────────────────
## HUD dört kenara da yapışık çiziyor (mermi sol üst, dalga sağ üst, silah sol
## alt, künye sağ alt). iPhone'da YATAY modda tehlike yanlarda:
## iPhone 18 Pro / iOS 27'de ölçüldü → sol 111.0, sağ 111.0, alt 35.8, üst 0
## (tuval birimi, 1565×720). Ölçülmeden önce "DALGA 1 · 4 düşman" satırı
## güvenli alanın 88 birim dışındaydı ve mermi çubuğunun yarısı çentiğin
## altında kalıyordu. Çentiksiz cihazda dördü de 0; davranış değişmez.
const SAFE_AREA := preload("res://addons/umuty_engine/scripts/safe_area.gd")
var _pay := Vector4.ZERO

var _can := 100.0
var _can_max := 100.0
var _font: Font
var _vp := Vector2(1280, 720)

func setup(vp: Vector2) -> void:
	# `set_anchors_preset` YALNIZ çapayı ayarlar, kenar boşluklarını değil; boyut
	# (0,0)'da kalıyordu ve HUD sol üste sıkışıp kırpılıyordu (ekran görüntüsüyle
	# yakalandı: skor ortalanacağına x=0'da çizildi). `size` yazmak ise çapalı
	# Control'de uyarı üretir. İkisini birden doğru yapan API bu:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = ThemeDB.fallback_font
	_vp = vp
	_pay = SAFE_AREA.paylar(self)
	set_process(true)
	_kunye_dugmesi_kur()

## Can değişti (hasar ya da iyileşme). `main.gd` bunu `player.hasar_aldi`'ya bağlar.
func set_can(v: float, mx: float = -1.0) -> void:
	if mx > 0.0:
		_can_max = mx
	_can = clampf(v, 0.0, _can_max)
	queue_redraw()


func set_ammo(a: int, m: int, r: bool) -> void:
	_ammo = a
	_mag = m
	_reloading = r
	queue_redraw()

func set_weapon(w: Dictionary) -> void:
	_weapon = w
	queue_redraw()

func set_wave(w: int, c: int, night: float) -> void:
	_wave = w
	_count = c
	_night = night
	queue_redraw()

func set_score(s: int, k: int) -> void:
	_score = s
	_kills = k
	queue_redraw()

func flash() -> void:
	_flash = 1.0

func _process(dt: float) -> void:
	if _flash > 0.0:
		_flash = maxf(_flash - dt * 3.0, 0.0)
		queue_redraw()

## ── HUD PLAKASI — ÖLÇÜLDÜ, TAHMİN EDİLMEDİ (2026-11-11) ────────────────────
##
## night-hunt HUD'u anlık kiple (`_draw`) çiziliyor ve bu yüzden diğer yedi
## oyundaki `HudBackdrop` ona hiç uygulanmamıştı. Muafiyet ÖRTÜŞME ölçümü
## içindi (`ortusme.py` gerekçesi), OKUNURLUK için değil — ama kimse ayırmadı.
##
## Referans karede ölçüldü (docs/qa/baselines/night-hunt__main, gündüz göğü):
##     DALGA 1 · 4 düşman   3,35:1
##     GÜNDÜZ · vampir      2,73:1
##     skor "0"             2,36:1
##     "0 avlandı"          2,37:1
##     silah notu           3,70:1
## WCAG AA eşiği 4,5:1. Yani oyunun EN PARLAK sahnesinde beş okumanın beşi de
## sınıfta kalıyordu — ve bu, oyunun açılış karesi.
##
## a=0,78 koyu plaka gök parlaklığını (L≈0,22) L≈0,056'ya indirir; en düşük
## okuma 2,36 → ~6,0:1 olur. Değer diğer yedi oyunun plakasıyla (0,82) aynı
## aileden, biraz daha hafif: night-hunt'ın HUD'u oyun alanının ÜSTÜNDE duruyor
## ve nişan çizgisini kapatmamalı.
const PLAKA_RENK := Color(0.04, 0.03, 0.07, 0.78)
const PLAKA_PAY := 12.0

## BİÇEM KUTUSU BİR KEZ KURULUR. `_draw()` her karede çağrılıyor; orada dört
## `StyleBoxFlat` üretmek saniyede 240 nesne demekti (oyun döngüsünde çöp).
var _plaka_sb: StyleBoxFlat = null

func _plaka(r: Rect2) -> void:
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return
	if _plaka_sb == null:
		_plaka_sb = StyleBoxFlat.new()
		_plaka_sb.bg_color = PLAKA_RENK
		_plaka_sb.set_corner_radius_all(14)
	draw_style_box(_plaka_sb, r)


func _draw() -> void:
	var f: Font = _font
	# Kenarlar tek yerde: her `26.0` yerine bunlar kullanılır.
	var sol := 26.0 + _pay.x
	var ustp := _pay.y
	var sagk := size.x - _pay.z
	var altk := size.y - _pay.w
	var ortax := _pay.x + (size.x - _pay.x - _pay.z) * 0.5
	# patlama parlaması
	if _flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.75, 0.35, _flash * 0.20), true)

	# ── SOL ÜST PLAKA ───────────────────────────────────────────────────────
	# Fişekler + can çubuğu + (varsa) doldurma ipucu tek blok.
	var _ipucu_var: bool = _reloading or _ammo == 0
	var _sol_en: float = maxf(float(maxi(_mag - 1, 0)) * 13.0 + 9.0, 156.0)
	_plaka(Rect2(Vector2(sol - PLAKA_PAY, ustp + 26.0 - 10.0),
				 Vector2(_sol_en + PLAKA_PAY * 2.0,
						 (84.0 if _ipucu_var else 62.0))))

	# ── MERMİ — sol üst, fişek olarak ÇİZİLİR ────────────────────────────────
	# Sayı yerine fişek çizmek "kaç atışım kaldı" sorusunu okumadan cevaplar.
	var x := sol
	for i in _mag:
		var dolu: bool = i < _ammo
		var r := Rect2(Vector2(x + float(i) * 13.0, 26.0 + ustp), Vector2(9.0, 26.0))
		draw_rect(r, Color("#F2C230") if dolu else Color(1, 1, 1, 0.16), true)
		if dolu:
			draw_rect(Rect2(r.position, Vector2(9.0, 7.0)), Color("#C08A18"), true)
	# ── CAN ÇUBUĞU — mermi fişeklerinin hemen altında ───────────────────────
	# Mermi FİŞEK olarak çiziliyor; can ÇUBUK olarak çizilir. İki farklı biçim,
	# iki farklı kaynak: bakışta karışmazlar.
	var cw := 156.0
	var cy := 62.0 + ustp
	draw_rect(Rect2(Vector2(sol, cy), Vector2(cw, 10.0)), Color(0, 0, 0, 0.45), true)
	var oran: float = (_can / _can_max) if _can_max > 0.0 else 0.0
	# Renk canla birlikte kayar: sayı okumadan "kötü" hissi.
	# İKİ AŞAMALI — doğrudan yeşil→kırmızı karışımı ortada ÇAMURUMSU KAHVE
	# veriyordu (kareye bakılınca görüldü) ve "tehlike" okunmuyordu. Ara durak
	# kehribar: yarı canda net bir uyarı rengi çıkar.
	var ct: Color
	if oran > 0.5:
		ct = Color("#F2C230").lerp(Color("#4CAF50"), clampf((oran - 0.5) * 2.0, 0.0, 1.0))
	else:
		ct = Color("#E5484D").lerp(Color("#F2C230"), clampf(oran * 2.0, 0.0, 1.0))
	draw_rect(Rect2(Vector2(sol, cy), Vector2(cw * oran, 10.0)), ct, true)
	if oran <= 0.25:
		draw_rect(Rect2(Vector2(sol, cy), Vector2(cw, 10.0)), Color("#E5484D"), false, 2.0)

	if _reloading:
		draw_string(f, Vector2(sol, 92.0 + ustp), tr("DOLDURULUYOR…"),
					HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#FF9A5A"))
	elif _ammo == 0:
		# ── İPUCU CİHAZA GÖRE ──────────────────────────────────────────────
		# "R İLE DOLDUR" bir KLAVYE ipucudur. Telefonda R tuşu yok; oyuncu
		# mermisi bitince ekranda kendisine olmayan bir tuşu gösteren bir
		# yazı görüyordu (2026-08-31, emülatörde görüldü). Dokunmatik cihazda
		# doğru cevap sağ alttaki ŞARJ düğmesidir.
		draw_string(f, Vector2(sol, 92.0 + ustp),
					tr("ŞARJA BAS") if DisplayServer.is_touchscreen_available()
					else tr("R İLE DOLDUR"),
					HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#FF6B57"))

	# ── SİLAH ────────────────────────────────────────────────────────────────
	if not _weapon.is_empty():
		# Plaka genişliği İKİ SATIRIN ÖLÇÜLEN enine göre: beş dilde farklı ve
		# sabit bir sayı yazmak Almanca/Fransızca'da metni plakanın dışında
		# bırakırdı.
		var _ad := tr(String(_weapon.get("ad", "")))
		var _not := tr(String(_weapon.get("not", "")))
		var _sen: float = maxf(f.get_string_size(_ad, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x,
							   f.get_string_size(_not, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
		_plaka(Rect2(Vector2(sol - PLAKA_PAY, altk - 74.0),
					 Vector2(_sen + PLAKA_PAY * 2.0, 56.0)))
		draw_string(f, Vector2(sol, altk - 52.0), tr(String(_weapon.get("ad", ""))),
					HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#F2EDE0"))
		draw_string(f, Vector2(sol, altk - 28.0), tr(String(_weapon.get("not", ""))),
					HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.55))

	# ── DALGA + GECE ─────────────────────────────────────────────────────────
	# Gece göstergesi bir çubuk: doldukça kurtadam oranı artıyor demek.
	var w := 190.0
	var at := Vector2(sagk - w - 26.0, 26.0 + ustp)
	var _dalga_m := tr("DALGA %d  ·  %d düşman") % [_wave, _count]
	var _gece_m := tr("GÜNDÜZ · vampir") if _night < 0.5 else tr("GECE · kurtadam")
	var _sag_en: float = maxf(w,
		maxf(f.get_string_size(_dalga_m, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x,
			 f.get_string_size(_gece_m, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x))
	_plaka(Rect2(at + Vector2(-PLAKA_PAY, -8.0),
				 Vector2(_sag_en + PLAKA_PAY * 2.0, 70.0)))
	draw_string(f, at + Vector2(0.0, 16.0), _dalga_m,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#F2EDE0"))
	draw_rect(Rect2(at + Vector2(0.0, 26.0), Vector2(w, 8.0)), Color(0, 0, 0, 0.45), true)
	draw_rect(Rect2(at + Vector2(0.0, 26.0), Vector2(w * _night, 8.0)),
			  Color(0.45, 0.35, 0.85), true)
	draw_string(f, at + Vector2(0.0, 52.0), _gece_m,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.72))

	# ── SKOR ─────────────────────────────────────────────────────────────────
	var s := "%d" % _score
	var sw := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	var _kk := tr("%d avlandı") % _kills
	var _kw := f.get_string_size(_kk, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var _orta_en: float = maxf(sw, _kw)
	_plaka(Rect2(Vector2(ortax - _orta_en * 0.5 - PLAKA_PAY, ustp + 12.0),
				 Vector2(_orta_en + PLAKA_PAY * 2.0, 58.0)))
	draw_string(f, Vector2(ortax - sw * 0.5, 42.0 + ustp), s,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#FFD166"))
	draw_string(f, Vector2(ortax - _kw * 0.5, 62.0 + ustp), _kk,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.62))


## ── KÜNYE & GİZLİLİK DÜĞMESİ ───────────────────────────────────────────────
##
## night-hunt'ta duraklatma menüsü ya da herhangi bir menü YOK — yalnız bu HUD
## var. Denetimde iki eksik çıktı ve ikisi de tek ekranla kapanıyor:
##   · oyun içi GİZLİLİK metni hiç yoktu (KVKK md. 10 veri sorumlusunun
##     kimliğini bildirmeyi ister),
##   · Godot MIT telif bildirimi oyuncunun ulaşabileceği hiçbir yerde yoktu.
##
## HUD `MOUSE_FILTER_IGNORE` — dokunuşu oynanışa bırakıyor. Düğme kendi
## filtresiyle eklenir; küçük ve köşede durur, nişan alanını kapatmaz.
## ── YÜKSELİŞ SEÇİMİ ────────────────────────────────────────────────────────
##
## BULUNAN KUSUR: `main.gd:570` her dalga sonunda
## `call_group("hud", "yukselis_ac", teklif)` çağırıyordu ama "hud" grubuna
## HİÇBİR düğüm eklenmiyordu VE burada `yukselis_ac()` YOKTU. `call_group`
## sessizce hiçbir şey yapar — hata bile vermez.
##
## Sonuç: 24 yetenekli, 430 satırlık, testli yetenek sistemi vardı; etkileri
## 24 çağrı yerine bağlıydı; ama `sec()`/`birak()` HİÇBİR YERDEN çağrılmıyordu.
## Yani oyuncu tek bir yetenek bile alamıyordu — ilerleme sistemi ölüydü.
## (`tests/grup_cagrisi.gd` bu sınıfı artık sekiz oyunda da kilitliyor.)
signal yukselis_secildi(anahtar: String)
signal yukselis_birakildi(birakilan: String)
## Künye panelindeki müzik anahtarı değişti. `main.gd` bunu `NightAudio`ya
## bağlar; HUD'un ses sistemine doğrudan erişimi YOK (ve olmamalı — bu dosya
## sahneyi tanımaz, yalnız arayüzü çizer).
signal muzik_ayari_degisti()

var _yukselis_kok: Control = null

## `kayitlar`: `yetenek.kayit()` sözlükleri (ad, aciklama, durum_ad, ton_hex, simge).
## `tasinan_kayitlar` doluysa YUVA DOLU demektir: oyuncu önce bırakacağını seçer.
func yukselis_ac(kayitlar: Array, tasinan_kayitlar: Array = []) -> void:
	if _yukselis_kok != null and is_instance_valid(_yukselis_kok):
		return                                   # zaten açık
	var birakma := not tasinan_kayitlar.is_empty()
	var liste: Array = tasinan_kayitlar if birakma else kayitlar
	if liste.is_empty():
		return
	# Seçim sırasında dünya durur; kaplama duraklamadan etkilenmez.
	get_tree().paused = true
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.02, 0.05, 0.88)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dim)
	_yukselis_kok = dim

	var baslik := Label.new()
	baslik.text = tr("YUVA DOLU — BİRİNİ BIRAK") if birakma else tr("YÜKSELİŞ — BİRİNİ SEÇ")
	baslik.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	baslik.offset_left = -360.0
	baslik.offset_right = 360.0
	baslik.offset_top = 92.0
	baslik.offset_bottom = 136.0
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	baslik.add_theme_color_override("font_color", Color("#C08A18"))
	dim.add_child(baslik)

	# Kartlar ÇAPAYLA ortalanır — `_vp` sabitine güvenmek yerine (bkz. künye notu).
	var kart_g := 300.0
	var ara := 24.0
	var n := liste.size()
	var toplam := float(n) * kart_g + float(n - 1) * ara
	for i in n:
		var kayit: Dictionary = liste[i]
		var x := -toplam * 0.5 + float(i) * (kart_g + ara)
		dim.add_child(_yukselis_kart(kayit, x, kart_g, birakma))


## Tek yükseliş kartı: renkli kenar, simge, ad, açıklama, durum etiketi.
func _yukselis_kart(kayit: Dictionary, x: float, g: float, birakma: bool) -> Control:
	var b := Button.new()
	b.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	b.offset_left = x
	b.offset_right = x + g
	b.offset_top = -150.0
	b.offset_bottom = 150.0
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = false
	var ton := Color(String(kayit.get("ton_hex", "#C08A18")))
	for durum in ["normal", "hover", "pressed"]:
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.07, 0.07, 0.11, 0.98) if durum != "hover" else Color(0.11, 0.11, 0.16, 0.99)
		st.set_corner_radius_all(18)
		st.border_color = ton
		st.set_border_width_all(3 if durum == "pressed" else 2)
		b.add_theme_stylebox_override(durum, st)
	b.text = ""
	var anahtar := String(kayit.get("anahtar", ""))
	b.pressed.connect(func() -> void:
		_yukselis_kapat()
		if birakma:
			yukselis_birakildi.emit(anahtar)
		else:
			yukselis_secildi.emit(anahtar))

	var simge := Label.new()
	simge.text = String(kayit.get("simge", "◆"))
	simge.position = Vector2(0.0, 22.0)
	simge.size = Vector2(g, 56.0)
	simge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	simge.add_theme_font_size_override("font_size", UiKit.PUNTO["panel_title"])
	simge.add_theme_color_override("font_color", ton)
	simge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(simge)

	# ── SIRA KRİTİK: AUTOWRAP VE PUNTO, `size`DAN ÖNCE ─────────────────────
	#
	# `Control.set_size()` değeri `get_combined_minimum_size()` ile ALTTAN
	# KIRPAR. Autowrap KAPALIYKEN bir `Label`ın en küçük genişliği metnin TEK
	# SATIRLIK genişliğidir. Yani `size` önce yazılırsa uzun metin kutuyu
	# BÜYÜTÜR; sonradan autowrap açmak en küçük boyu 1'e indirir ama BOYUTU
	# GERİ KÜÇÜLTMEZ.
	#
	# Ölçüldü (2026-08-31, Fransızca yükseliş kartı): istenen 268 px, gerçek
	# **346 px**. Açıklama kartın sağ kenarından taşıp iki kartın arasına
	# yazıyordu ve son kelime kesiliyordu. Türkçe/İngilizce/Almanca metinler
	# 268'e sığdığı için kusur YALNIZ Fransızcada görünüyordu.
	var ad := Label.new()
	ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ad.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	ad.text = tr(String(kayit.get("ad", "")))
	ad.position = Vector2(14.0, 88.0)
	ad.size = Vector2(g - 28.0, 60.0)
	ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ad.add_theme_color_override("font_color", Color("#F2EEE6"))
	ad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ad)

	var acik := Label.new()
	acik.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	acik.add_theme_font_size_override("font_size", UiKit.PUNTO["micro"])
	acik.text = tr(String(kayit.get("aciklama", "")))
	acik.position = Vector2(16.0, 152.0)
	acik.size = Vector2(g - 32.0, 90.0)
	acik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	acik.add_theme_color_override("font_color", Color("#B9B4C6"))
	acik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(acik)

	var etiket := Label.new()
	etiket.text = tr(String(kayit.get("durum_ad", "")))
	etiket.position = Vector2(0.0, 254.0)
	etiket.size = Vector2(g, 26.0)
	etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiket.add_theme_font_size_override("font_size", 15)
	etiket.add_theme_color_override("font_color", ton)
	etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(etiket)
	return b


func _yukselis_kapat() -> void:
	if _yukselis_kok != null and is_instance_valid(_yukselis_kok):
		_yukselis_kok.queue_free()
	_yukselis_kok = null
	get_tree().paused = false


func _kunye_dugmesi_kur() -> void:
	var b := Button.new()
	b.text = "ⓘ"
	b.tooltip_text = tr("Künye ve gizlilik")
	# ── KONUM ÇAPAYLA, `_vp` İLE DEĞİL ─────────────────────────────────────
	#
	# İlk sürüm `Vector2(_vp.x - 52, _vp.y - 52)` yazıyordu ve düğme
	# (1228, 1228)'e düştü — yani EKRANIN ALTINA, görünmez oldu. Ölçüldü:
	# `_vp.y` beklenen 720 değil 1280 geldi.
	#
	# Ders daha genel: `get_viewport_rect().size` bir ANLIK değerdir; ekran
	# döndüğünde, pencere boyutlandığında ya da farklı çözünürlüklü bir
	# cihazda o an ne ise odur. Mutlak piksel konumu bu değere yaslanınca
	# arayüz cihazdan cihaza kayar. ÇAPA (anchor) ise oranla çalışır ve
	# yeniden boyutlanmayı motor kendisi halleder.
	b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	# Çentik payı: yatayda SAĞ kenar 111 birim, alt 35.8 birim kullanılamaz.
	# Pay eklenmeden düğme iPhone'da yuvarlatılmış köşenin altında kalıyordu.
	b.offset_left = -52.0 - _pay.z
	b.offset_top = -52.0 - _pay.w
	b.offset_right = -12.0 - _pay.z
	b.offset_bottom = -12.0 - _pay.w
	# ── BÜYÜME SOLA VE YUKARI ──────────────────────────────────────────────
	# Konum çapayla doğru kuruldu ama BOY hâlâ bir istekti: "ⓘ" glifi + varsayılan
	# biçemin yan dolgusu 40 px kutuya sığmıyor, düğme en küçük boyuna büyüyor ve
	# büyüme varsayılan olarak SAĞA/AŞAĞI oluyor — yani ekranın dışına.
	# Kareye bakılınca görüldü (2026-11-09, docs/qa/baselines/night-hunt__main):
	# dairenin sağ yarısı 1280 sınırının ötesinde kalmıştı.
	# Aynı tuzağın künyesi `touch_controls.gd::_sigdir` içinde yazılı ("kutu SAĞ
	# kenara çapalı, genişleyen düğme EKRANIN DIŞINA büyür") ama o düzeltme
	# yalnız dokunma denetimlerine uygulanmış, DESEN DEPODA ARANMAMIŞTI.
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	b.grow_vertical = Control.GROW_DIRECTION_BEGIN
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.modulate = Color(1, 1, 1, 0.55)      # oynanışı bölmesin, sessiz dursun
	b.pressed.connect(_kunye_ac)
	add_child(b)


func _kunye_ac() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.02, 0.04, 0.9)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	# ── GENİŞLİK 660 → 760 ──────────────────────────────────────────────────
	# Alt sırada artık ÜÇ düğme var (dil · titreşim · kapat). 660'ta üçü
	# 10 px'lik bir boşlukla sıkışıyordu ve `Button` metni sığmazsa kutuyu
	# KENDİLİĞİNDEN büyütür (`dokunma_dugme_tasma.gd` ölçümü: Almanca
	# "NACHLADEN" 96 px kutuda 138 px yer istiyordu) — yani Almanca ya da
	# Fransızca açılışta düğmeler üst üste binerdi. 760'ta aralar 20/48 px.
	# ── YÜKSEKLİK 520 → 620 ────────────────────────────────────────────────
	# Dördüncü ayar düğmesi (müzik) geldi ve alt sıraya SIĞMIYOR: o sırada
	# zaten üç düğme var (dil · titreşim · kapat) ve yukarıdaki genişlik
	# künyesi neden sıkışamayacağını yazıyor — Almanca/Fransızca metin
	# kutuyu kendiliğinden büyütüyor, düğmeler üst üste biniyor.
	# Çözüm İKİNCİ SIRA. Yükseklik 100 px arttı, böylece kaydırma alanı
	# BUGÜNKÜ 340 px'i korur (h − 280); paneli büyütmek yerine kaydırmayı
	# kısaltmak gizlilik metnini daha da daraltırdı.
	# 620 px, 720 px'lik tasarım yüksekliğinde 50 px üst/alt pay bırakır.
	var w := 760.0
	var h := 620.0
	var panel := Panel.new()
	# Panel de ÇAPAYLA ortalanır — `_vp` ile değil (yukarıdaki gerekçe).
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -w * 0.5
	panel.offset_top = -h * 0.5
	panel.offset_right = w * 0.5
	panel.offset_bottom = h * 0.5
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.06, 0.09, 0.99)
	st.set_corner_radius_all(20)
	st.border_color = Color("#C08A18")
	st.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", st)
	dim.add_child(panel)

	var baslik := Label.new()
	baslik.text = tr("KÜNYE & GİZLİLİK")
	baslik.position = Vector2(0.0, 18.0)
	baslik.size = Vector2(w, 36.0)
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	baslik.add_theme_color_override("font_color", Color("#C08A18"))
	panel.add_child(baslik)

	var kaydir := ScrollContainer.new()
	kaydir.position = Vector2(36.0, 68.0)
	# Kaydırma alanı KAPAT düğmesinden önce bitmeli; okey'de ilk sürümde metin
	# düğmenin dibinde satır ortasından kesiliyordu (kareye bakılınca görüldü).
	# h − 180 DEĞİL h − 280: alt sıranın ÜSTÜNE bir ayar sırası daha girdi.
	# 180 kalsaydı kaydırma alanı müzik düğmesinin üstüne binerdi — metin
	# düğmenin dibinde kesilirdi, aşağıdaki okey dersinin aynısı.
	kaydir.size = Vector2(w - 72.0, h - 280.0)
	panel.add_child(kaydir)

	var metin := Label.new()
	metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	metin.custom_minimum_size = Vector2(w - 92.0, 0.0)
	metin.add_theme_font_size_override("font_size", UiKit.PUNTO["micro"])
	metin.add_theme_color_override("font_color", Color("#E6E6EE"))
	metin.text = "\n".join([
		tr("— GİZLİLİK —"),
		tr("Bu oyun HİÇBİR kişisel veri toplamaz."),
		tr("İnternet bağlantısı kullanılmaz; reklam ve analiz yoktur."),
		tr("Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider."),
		"",
		# LİSANS VE ATIF SATIRLARI ÇEVRİLMEZ: özel ad, e-posta, dosya adı ve
		# telif metni her dilde AYNEN kalmalı. `tr()` ile sarılıydılar ve
		# sözlükte karşılıkları olmadığı için zaten ham dönüyorlardı —
		# yani davranış aynı, ama artık niyet AÇIK ve denetim onları
		# "eksik çeviri" diye bildirmiyor.
		tr("Veri sorumlusu: Umut Amal · Türkiye"),
		"umutamalusa@gmail.com",
		"",
		tr("— MOTOR —"),
		"Godot Engine (MIT) · godotengine.org",
		"Copyright (c) 2014-present Godot Engine contributors.",
		"Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.",
		"",
		tr("— SES —"),
		tr("Depo betiğiyle üretildi (scripts/generate_night_hunt_audio.py)."),
		tr("Üçüncü taraf ses kullanılmıyor."),
		"",
		tr("Tam lisans metinleri uygulamayla birlikte gelir:"),
		"THIRD_PARTY_LICENSES.txt",
		"",
		tr("— OYUN —"),
		tr("© Umuty — tüm görseller kod ile çizilmiştir."),
	])
	kaydir.add_child(metin)

	# ── DİL DEĞİŞTİRME ──────────────────────────────────────────────────────
	#
	# NEDEN BURADA: night-hunt'ta menü YOK, tek arayüz bu panel. Oyun beş dile
	# çevrildi ama seçici olmazsa `Loc` yalnız açılışta cihaz dilini alır ve
	# oyuncu değiştiremez — ulaşılamayan çeviri yok sayılır.
	#
	# PANEL YENİDEN KURULUR: Godot düz etiket anahtarlarını dil değişince
	# kendisi çevirir, ama bu paneldeki metinler `"\n".join([...])` ile TEK bir
	# dizeye birleştirildiği için o yol işlemez. Paneli kapatıp yeniden açmak
	# en yalın ve en güvenilir çözüm.
	var loc := get_node_or_null("/root/Loc")
	if loc:
		# ── KÜNYE PANELİNİN İKİ DÜĞMESİ DE TEMASIZDI ──────────────────────
		# `Button.new()` + metin + konum, başka hiçbir şey: motorun varsayılan
		# gri teması. Sonuç panelindeki "YENİDEN BAŞLA" ile aynı kusurdu ve
		# aynı dosyada duruyordu (desen taramasıyla bulundu — bir kusuru
		# düzeltince aynı desenin başka örneklerini de aramak gerekiyor).
		# Yükseklik 50 → 88: dokunma eşiği. Panelin dibiyle arası korunsun
		# diye y de 38 yukarı alındı (alt kenar h-18'de kalıyor).
		var dil := Button.new()
		dil.text = "🌐  " + String(loc.call("locale_name"))
		dil.position = Vector2(36.0, h - 106.0)
		dil.custom_minimum_size = Vector2(200.0, UiKit.TOUCH_MIN)
		dil.size = dil.custom_minimum_size
		dil.focus_mode = Control.FOCUS_NONE
		UiKit.apply_button(dil, Color("#F2C230"), "secondary", _font, 22)
		dil.pressed.connect(func() -> void:
			loc.call("toggle")
			dim.queue_free()
			_kunye_ac())
		panel.add_child(dil)

	# ── MÜZİK ANAHTARI ──────────────────────────────────────────────────────
	#
	# NEDEN GEREKLİ: bu oyuna 2026-10-31'de müzik EKLENDİ (öncesinde 16 ses,
	# 0 müzik). Kapatma yolu olmayan müzik, kapatılamayan titreşimle aynı
	# kusurdur: oyuncunun kendi cihazındaki bir kanalı yönetememesi. Ayar
	# anahtarı ile parça AYNI değişiklikte geldi — sonraya bırakılsa
	# `music_on` yine "okunan ama yazılmayan" ölü anahtar olurdu
	# (`tools/qa/olu_anahtar.py` bu deseni bibo-dash'te hâlâ görüyor).
	#
	# İKİNCİ SIRA: alt sıra dolu (dil · titreşim · kapat), bkz. yükseklik
	# künyesi. Konum dil düğmesiyle hizalı (x = 36) ki iki sıra bir ızgara
	# gibi okunsun.
	var muzik_acik := bool(SaveBus.get_value("music_on", true))
	var muz := Button.new()
	muz.text = tr("MÜZİK: AÇIK") if muzik_acik else tr("MÜZİK: KAPALI")
	muz.position = Vector2(36.0, h - 204.0)
	muz.custom_minimum_size = Vector2(220.0, UiKit.TOUCH_MIN)
	muz.size = muz.custom_minimum_size
	muz.focus_mode = Control.FOCUS_NONE
	muz.clip_text = true
	UiKit.apply_button(muz, Color("#F2C230"), "secondary", _font, 22)
	_punto_sigdir(muz, 220.0, 22)
	muz.pressed.connect(func() -> void:
		SaveBus.set_value("music_on", not muzik_acik)
		# ⚠ İŞARET ATILMAK ZORUNDA. Anahtarı yazmak YETMEZ: müzik o anda
		# ÇALIYOR ve kimse ona "dur" demezse ayar yalan söyler — düğme
		# "KAPALI" yazar, parça devam eder. Bu dosyada aynı kusur daha önce
		# `yukselis_secildi` işaretinde yaşandı (atılıyordu, bağlı değildi);
		# `main.gd` bu işareti `_audio.muzik_yenile()`ye bağlıyor.
		muzik_ayari_degisti.emit()
		# Panel yeniden kurulur — metin durumu anlatıyor (dil düğmesi notu).
		dim.queue_free()
		_kunye_ac())
	panel.add_child(muz)

	# ── TİTREŞİM ANAHTARI ───────────────────────────────────────────────────
	#
	# NEDEN BURADA: night-hunt'ta menü YOK; dil seçicisi de bu panelde duruyor,
	# yani oyunun TEK ayar yüzeyi bu panel. Yeni bir ayar ekranı açmak, oyuncuyu
	# iki ayrı yerde ayar aramaya zorlardı.
	#
	# NEDEN GEREKLİ: `main.gd::_haptik()` künyesi "kullanıcı ayarına saygı
	# duyar" diyor ve kaydı okuyor; ama o anahtarı YAZAN hiçbir yer yoktu
	# (`tools/qa/olu_anahtar.py` beş oyunda aynı deseni buldu). Yani titreşim
	# kapatılamıyordu — iOS'ta süre yok sayıldığı için tek tip uzun uğultuya
	# dönen bir geri bildirimi oyuncu kapatamıyordu.
	var titresim_acik := bool(SaveBus.get_value("haptic_on", true))
	var tit := Button.new()
	tit.text = tr("TİTREŞİM: AÇIK") if titresim_acik else tr("TİTREŞİM: KAPALI")
	tit.position = Vector2(256.0, h - 106.0)
	tit.custom_minimum_size = Vector2(220.0, UiKit.TOUCH_MIN)
	tit.size = tit.custom_minimum_size
	tit.focus_mode = Control.FOCUS_NONE
	tit.clip_text = true
	UiKit.apply_button(tit, Color("#F2C230"), "secondary", _font, 22)
	_punto_sigdir(tit, 220.0, 22)
	tit.pressed.connect(func() -> void:
		SaveBus.set_value("haptic_on", not titresim_acik)
		# Panel YENİDEN KURULUR: düğme metni durumu anlatıyor ve tek bir
		# `text` ataması yerine aynı yolu kullanmak, dil değişimiyle aynı
		# davranışı garanti eder (bkz. dil düğmesi notu).
		dim.queue_free()
		_kunye_ac())
	panel.add_child(tit)

	# ── VERİLERİ SIFIRLA — İKİ DOKUNUŞ ONAYI ──────────────────────────────
	#
	# `docs/PRIVACY_POLICY.md` oyuncuya yerel kaydını oyun içinden
	# silebileceğini söylüyor. 2026-11-08'de ölçüldü: night-hunt'ta böyle bir
	# düğme YOKTU. Tutulmayan söz, hiç verilmemiş sözden tehlikelidir —
	# KVKK/GDPR'nin istediği silme mekanizmasını çalışmayan bir vaat
	# karşılamaz. Dört bibo oyunu ve card-royale'de aynı desen zaten vardı.
	#
	# İKİ ADIM ŞART: geri alınamaz ve `confirm()` yok. İlk dokunuş düğmeyi
	# UYARIYA çevirir, ikincisi siler.
	var sil := Button.new()
	sil.text = tr("VERİLERİ SIFIRLA")
	sil.position = Vector2(36.0, h - 106.0)
	sil.custom_minimum_size = Vector2(212.0, UiKit.TOUCH_MIN)
	sil.size = sil.custom_minimum_size
	sil.focus_mode = Control.FOCUS_NONE
	sil.clip_text = true
	# RENK YENİ DEĞİL: bu dosya uyarı için ZATEN `#E5484D` kullanıyor.
	# Yeni bir kırmızı eklemek kabuk palet kümesini büyütür ve dört bibo
	# oyununun aynı altında olmasıyla aynı kusuru üretir — tek fark yönü.
	UiKit.apply_button(sil, Color("#E5484D"), "secondary", _font, 20)
	_punto_sigdir(sil, 212.0, 20)
	var sil_hazir := [false]
	sil.pressed.connect(func() -> void:
		if not sil_hazir[0]:
			sil_hazir[0] = true
			sil.text = tr("EMİN MİSİN? DOKUN")
			_punto_sigdir(sil, 212.0, 20)
			return
		if SaveBus.has_method("wipe"):
			SaveBus.call("wipe")
		# Kayıt gidince oyun varsayılanlarla kurulmalı; ekranda eski en iyi
		# dalganın durması "silinmedi" izlenimi verir.
		get_tree().paused = false
		get_tree().reload_current_scene())
	panel.add_child(sil)

	var kapat := Button.new()
	kapat.text = tr("KAPAT")
	kapat.position = Vector2(w - 236.0, h - 106.0)   # öteki düğmelerle çakışmasın
	kapat.custom_minimum_size = Vector2(200.0, UiKit.TOUCH_MIN)
	kapat.size = kapat.custom_minimum_size
	kapat.focus_mode = Control.FOCUS_NONE
	UiKit.apply_button(kapat, Color("#F2C230"), "primary", _font, 22)
	kapat.pressed.connect(func() -> void: dim.queue_free())
	panel.add_child(kapat)


## ═══════════════════════════════════════════════════════════════════════════
## AV BİTTİ — OYUNCU ÖLDÜĞÜNDE
## ═══════════════════════════════════════════════════════════════════════════
##
## BULUNAN KUSUR (2026-08-31, cihazda oynanarak): `main.gd::_oyuncu_oldu()`
##
##     if _hud and _hud.has_method("oyun_sonu"):
##         _hud.oyun_sonu(wave, score)
##     set_process(false)
##
## yazıyordu ama **bu dosyada `oyun_sonu()` YOKTU.** `has_method()` koruması
## çağrıyı sessizce yutuyor: hata yok, uyarı yok. Sonuç — oyuncu ölünce oyun
## DONUYOR ve ekranda hiçbir şey belirmiyor. Ne skor, ne "yeniden başla", ne
## bir çıkış: oyuncunun tek seçeneği uygulamayı zorla kapatmak.
##
## Bu kusur şimdiye kadar GÖRÜNEMEZDİ, çünkü temas hasarı da bozuktu (40 numara)
## ve oyuncu hiç ölemiyordu. Bir kusur ötekini gizliyordu — kapı ikisinde de
## yeşil yanıyordu.
##
## `has_method()` koruması BİLEREK KALDIRILDI: yöntem bir gün yeniden
## kaybolursa oyun bunu SESSİZCE değil GÜRÜLTÜYLE bildirmeli.
## (Aynı sınıf: `yukselis_ac` — bkz. yukarısı; `tests/grup_cagrisi.gd`.)
var _sonuc_kok: Control = null


func oyun_sonu(dalga: int, puan: int, en_iyi: int = 0) -> void:
	if _sonuc_kok != null and is_instance_valid(_sonuc_kok):
		return
	get_tree().paused = true
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.01, 0.02, 0.90)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dim)
	_sonuc_kok = dim

	# Panel de ÇAPAYLA ortalanır — `_vp` sabitine güvenmek yerine (künye notu).
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -300.0
	panel.offset_right = 300.0
	panel.offset_top = -190.0
	panel.offset_bottom = 190.0
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.07, 0.05, 0.08, 0.98)
	ps.set_corner_radius_all(20)
	ps.border_color = Color("#E5484D")
	ps.set_border_width_all(3)
	ps.set_content_margin_all(24.0)
	panel.add_theme_stylebox_override("panel", ps)
	dim.add_child(panel)

	var kutu := VBoxContainer.new()
	kutu.add_theme_constant_override("separation", 14)
	panel.add_child(kutu)

	kutu.add_child(_sonuc_satir(tr("AV BİTTİ"), 38, Color("#E5484D")))
	kutu.add_child(_sonuc_satir(tr("DALGA %d") % dalga, 28, Color("#F5F7FC")))
	kutu.add_child(_sonuc_satir(tr("PUAN %d") % puan, 28, Color("#F5F7FC")))
	if en_iyi > 0:
		kutu.add_child(_sonuc_satir(tr("EN İYİ DALGA %d") % en_iyi, 22,
			Color(1, 1, 1, 0.62)))

	# ── SONUÇ PANELİNİN TEK DÜĞMESİ MOTORUN VARSAYILAN TEMASINDAYDI ───────
	# Cihazda 3 sn aralıklı oynanış dizisinde görüldü: "YENİDEN BAŞLA" koyu
	# panelin üstünde DÜZ GRİ bir şerit — okunuyor ama panelin en zayıf
	# öğesi, oysa dalga oyununda oturum sayısını belirleyen tek düğme o.
	# Aynı kusur bibo-dash'in ölüm ekranında da vardı (§101b).
	#
	# Renk oyunun kendi kehribarı (#F2C230 — mermi fişekleri ve can çubuğu
	# aynı ton): panelin kırmızı çerçevesiyle çatışmaz, dikkati toplar.
	var b := Button.new()
	b.text = "YENİDEN BAŞLA"          # HAM ANAHTAR: dil değişince Godot çevirir
	# Yükseklik dokunma eşiğinde (88): daha küçüğü `apply_button` içinde
	# büyütülür ve konum kayar — bu tuzak depoda üç kez ısırdı.
	b.custom_minimum_size = Vector2(300.0, UiKit.TOUCH_MIN)
	b.focus_mode = Control.FOCUS_NONE
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	UiKit.apply_button(b, Color("#F2C230"), "primary", _font, 26)
	# Metin kutusuna sığdırılır: "RECOMMENCER" (fr) 300 px'e sığar ama kural
	# dile bağlı taşmayı bir daha yaşamamak için burada da uygulanır.
	# `apply_button` da bir punto yazıyor; dile göre küçültme ONDAN SONRA
	# uygulanmalı, yoksa Fransızca "RECOMMENCER" yine taşar. Döngünün kendisi
	# `_punto_sigdir()`e taşındı — titreşim düğmesi de aynısını istiyor.
	_punto_sigdir(b, 300.0, 26)
	b.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene())
	kutu.add_child(b)


## ── PUNTOYU KUTUYA SIĞDIR ──────────────────────────────────────────────────
##
## `UiKit.apply_button` bir punto yazar; dile göre küçültme ONDAN SONRA
## uygulanmalı, yoksa uzun çeviri taşar. Bu döngü "YENİDEN BAŞLA" düğmesinde
## satır satır yazılmıştı; titreşim düğmesi aynısını isteyince kopyalamak
## yerine tek kaynağa alındı — depo dersi: bir kusuru düzeltince aynı deseni
## tüm dosyada ara, çünkü kusurlar kopyalanmış çıkıyor.
func _punto_sigdir(b: Button, genislik: float, baslangic: int) -> void:
	var f: Font = b.get_theme_font("font")
	if f == null:
		f = ThemeDB.fallback_font
	var p := baslangic
	# `atr()` ŞART: bazı düğmeler HAM ANAHTAR taşıyor ("YENİDEN BAŞLA") ve
	# ölçülmesi gereken şey o anahtarın O DİLDEKİ karşılığının genişliğidir.
	while p > 14 and f.get_string_size(atr(b.text), HORIZONTAL_ALIGNMENT_CENTER,
			-1.0, p).x > genislik - 36.0:
		p -= 1
	b.add_theme_font_size_override("font_size", p)
	b.clip_text = true


func _sonuc_satir(metin: String, punto: int, renk: Color) -> Label:
	var l := Label.new()
	l.text = metin
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", punto)
	l.add_theme_color_override("font_color", renk)
	return l
