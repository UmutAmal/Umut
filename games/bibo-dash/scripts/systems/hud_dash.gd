extends CanvasLayer
class_name HudDash
## Portrait runner HUD + one-thumb input: swipe left/right = lane, swipe up = jump.
## Keyboard (A/D/Space) works too. Game-over panel with restart.

const FONT_PATH := "res://assets/fonts/bangers/Bangers-Regular.ttf" # Dash's own face
const SAFE_AREA := preload("res://addons/umuty_engine/scripts/safe_area.gd")

## Çentik / ana ekran çubuğu payı (sol, üst, sağ, alt — tuval birimi).
## OYUN İÇİ HUD da kabuk kadar tehlikede: skor sol ÜST köşede, ölçer ve
## yetenek düğmeleri DİPTE. iPhone dikeyde üst 111.0, alt 60.9 birim
## kullanılamaz — skor Dynamic Island'ın, ölçer ana ekran çubuğunun altında
## kalıyordu. (Kabuk §100'de düzeltilmişti; HUD ayrı bir `CanvasLayer`.)
var _pay := Vector4.ZERO

var _score: Label
var _coins: Label
var _hp: Label
var _hp_box: HBoxContainer
var _hp_max := 0
var _panel: Panel
var _font: Font
var _touch_start := Vector2.ZERO
var _swiped := false
## ── BUZZ ÖLÇERİ KİT DİLİNE BAĞLANDI (2026-10-09) ──────────────────────────
## İki çıplak `ColorRect` idi: köşeli, kit dışı. Kit'e bağlanmamasının sebebi
## ölçülmüştü — `R_PLATE` 14, ölçer yüksekliğinin (26) yarısından büyük ve
## Godot köşeyi kırpıyordu. Kit'e `ince_style()` eklendi: yuvarlaklık
## YÜKSEKLİKTEN türetiliyor (hap biçimi), pay ve gölge kapalı.
## Renk artık kutudan geliyor, bu yüzden dolgu kutusu elde tutulur.
var _buzz_bg: Panel
var _buzz_fill: Panel
var _buzz_fill_sb: StyleBoxFlat
var _fever_label: Label
var _fever_flash_t := 0.0
var _missions: Label
var _toast: Label
var _toast_t := 0.0
var _fever_veil: ColorRect
var _pulse := 0.0
var _dash_btn: Button
var _feast_btn: Button
var _kat_label: Label
var _seri: Label

func _ready() -> void:
	add_to_group("hud")
	if ResourceLoader.exists(FONT_PATH):
		_font = load(FONT_PATH)
	_pay = SAFE_AREA.paylar(self)
	_score = _label(Vector2(24.0 + _pay.x, 18.0 + _pay.y), 42, Color("#FFD166"))
	_coins = _label(Vector2(24.0 + _pay.x, 66.0 + _pay.y), 30, Color("#FF9E6B"))
	_hp = _label(Vector2(24.0 + _pay.x, 104.0 + _pay.y), 30, Color("#FF6B57"))
	# SERİ: skorun ALTINDA değil ÜSTÜNDE değil — sağ üstte, skorun karşısında.
	# Sol sütun skor/çörek/can ile dolu; dördüncü satır ölçeri aşağı itiyordu.
	_seri = _label(Vector2(720.0 - 24.0 - _pay.z - 320.0, 18.0 + _pay.y), 30, Color("#FFD166"))
	_seri.size = Vector2(320.0, 40.0)
	_seri.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_seri.text = ""
	_kur_yetenek_dugmeleri()

	# FEVER veil: warm pulse over the whole screen while it burns
	_fever_veil = ColorRect.new()
	_fever_veil.color = Color(1.0, 0.42, 0.34, 0.0)
	_fever_veil.size = Vector2(720.0, 1280.0)
	_fever_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fever_veil)

	# BUZZ meter — fill it with near-misses, unleash FEVER
	_buzz_bg = Panel.new()
	_buzz_bg.add_theme_stylebox_override(
		"panel", UiKit.ince_style(Color(0.06, 0.05, 0.12, 0.55), 26.0))
	_buzz_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_buzz_bg.position = Vector2(60.0 + _pay.x, 1210.0 - _pay.w)
	_buzz_bg.size = Vector2(600.0, 26.0)
	add_child(_buzz_bg)
	_buzz_fill = Panel.new()
	_buzz_fill_sb = UiKit.ince_style(Color("#FFD166"), 20.0)
	_buzz_fill.add_theme_stylebox_override("panel", _buzz_fill_sb)
	_buzz_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_buzz_fill.position = Vector2(3.0, 3.0)
	_buzz_fill.size = Vector2(0.0, 20.0)
	_buzz_bg.add_child(_buzz_fill)
	_fever_label = _label(Vector2(250.0, 1160.0 - _pay.w), 40, Color("#FF6B57"))
	_fever_label.text = ""

	# mission list (right column) + completion toast
	# ── GÖREV PANELİ DURAKLAT DÜĞMESİNİN ALTINDA KALIYORDU ───────────────
	# Etiket x=400'den başlıyor ve genişlik sınırı yok; en uzun satır
	# ("6 KASANIN ÜSTÜNDEN ATLA (0/6)") ~320 px sürüyor ve 720 px'lik ekranda
	# sağ kenara dayanıyordu. Duraklat düğmesi sağa yaslı (x 642-706) ve DAHA
	# ÜST katmanda çiziliyor — yani görev satırının sonu düğmenin ALTINDA
	# kalıyor, oyuncu "(0/5" görüp kapanış parantezini göremiyordu.
	# Sola alındı ve genişlik verildi: 270 + 360 = 630 < 642.
	_missions = _label(Vector2(270.0 + _pay.x, 18.0 + _pay.y), 19, Color("#F5F7FC"))
	_missions.size = Vector2(360.0, 140.0)
	_missions.clip_text = true
	_toast = _label(Vector2(20.0, 340.0), 30, Color("#FFD166"))
	# SIRA KRİTİK: `set_size()` değeri `get_combined_minimum_size()` ile alttan
	# kırpar; autowrap KAPALIYKEN bir `Label`ın en küçük genişliği metnin TEK
	# SATIRLIK genişliğidir. `size` önce yazılırsa uzun metin kutuyu BÜYÜTÜR ve
	# sonradan autowrap açmak boyutu geri KÜÇÜLTMEZ. (Ölçüldü 2026-08-31,
	# night-hunt Fransızca yükseliş kartı: istenen 268 px, gerçek 346 px —
	# metin kartın dışına taşıyordu. Yalnız o dilde görünen bir kusurdu.)
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast.text = ""
	_toast.size = Vector2(680.0, 84.0)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	call_deferred("_wire_tracker")
	# HUD okumaları dünyanın üstünde zeminsiz duruyordu (ölçüldü: 1.0–1.9:1).
	#
	# ── AMA ETİKET BAŞINA PLAKA ÜÇ ÇAKIŞAN DİKDÖRTGEN ÜRETİYORDU ───────────
	# Cihazda 2 sn aralıklı kare dizisinde görüldü (Android 16, 1080×2400):
	# sol üst köşede SKOR, ÇÖREK/REKOR ve CAN'ın plakaları AYRI AYRI çiziliyor,
	# üçü farklı genişlikte ve birbirinin yuvarlak köşesini kesiyor; üstelik
	# kalp satırının kendi mavimsi plakası dördüncü bir dikdörtgen ekliyor.
	# Okunaklıydı ama "bitmemiş" duruyordu — tek bir bilgi bloğu dört parçaya
	# bölünmüştü.
	#
	# Aynı bloktaki okumalar TEK dikdörtgen paylaşır (bkz. `attach_group`);
	# kalpler de o dikdörtgenin içinde kaldığı için kendi plakaları kapatıldı.
	HudBackdrop.attach_group(self, [_score, _coins, _hp])
	for tek in [_fever_label, _missions, _toast, _kat_label]:
		HudBackdrop.attach(self, tek)

## HAZIR DÜĞMELERİ — ölçer dolmadan görünmezler.
##
## Neden iki ayrı düğme: tek düğme "gücü kullan" demek olurdu ve seçim ortadan
## kalkardı. İkisi yan yana durunca oyuncu her seferinde ATILIM (güvenlik) ile
## ZİYAFET (skor) arasında bilinçli tercih yapar.
func _kur_yetenek_dugmeleri() -> void:
	# `CanvasLayer` bir `Control` değil; `get_viewport_rect()` yok. Bu HUD zaten
	# dikey 720x1280 tasarım kadranına göre yerleştiriliyor (bkz. `_fever_veil`).
	var vp := Vector2(720.0, 1280.0)
	_dash_btn = _yetenek_btn(tr("ATILIM"), Color("#FF6B57"),
		Vector2(vp.x * 0.5 - 190.0, vp.y - 190.0 - _pay.w), "bd_dash")
	_feast_btn = _yetenek_btn(tr("ZİYAFET"), Color("#FFC857"),
		Vector2(vp.x * 0.5 + 20.0, vp.y - 190.0 - _pay.w), "bd_feast")
	_kat_label = _label(Vector2(vp.x * 0.5 - 60.0, vp.y - 226.0 - _pay.w), 26, Color("#FFD166"))
	_kat_label.visible = false

func _yetenek_btn(txt: String, col: Color, pos: Vector2, action: String) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = pos
	b.size = Vector2(170.0, 62.0)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col.r, col.g, col.b, 0.92)
	sb.set_corner_radius_all(16)
	sb.set_border_width_all(3)
	sb.border_color = Color(1, 1, 1, 0.85)
	b.add_theme_stylebox_override("normal", sb)
	var sp := sb.duplicate() as StyleBoxFlat
	sp.bg_color = Color(col.r * 0.8, col.g * 0.8, col.b * 0.8, 1.0)
	b.add_theme_stylebox_override("pressed", sp)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_color_override("font_color", Color("#1A1220"))
	b.visible = false
	b.pressed.connect(func() -> void:
		var m := _world()
		if m:
			m.call("harca", "atilim" if action == "bd_dash" else "ziyafet"))
	add_child(b)
	return b

func _wire_tracker() -> void:
	var main := _world()
	if main and main.tracker:
		main.tracker.mission_done.connect(func(text: String) -> void:
			_toast.text = tr("DSH_MISSION_DONE") % text
			_toast_t = 2.2
			get_tree().call_group("audio", "play", "ui_click", 1.4))
		main.tracker.set_level_up.connect(func(level: int) -> void:
			_toast.text = tr("DSH_LEVEL_UP") % [level, main.tracker.score_multiplier()]
			_toast_t = 3.0)

	_panel = Panel.new()
	_panel.visible = false
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.custom_minimum_size = Vector2(420.0, 240.0)
	_panel.position = Vector2(150.0, 480.0)
	add_child(_panel)
	var over := _label(Vector2(40.0, 30.0), 44, Color("#FF6B57"), _panel)
	over.text = tr("WIPEOUT!")
	var btn := Button.new()
	btn.text = tr("TEKRAR KOŞ")
	btn.position = Vector2(110.0, 130.0)
	btn.custom_minimum_size = Vector2(200.0, 70.0)
	_panel.add_child(btn)
	btn.pressed.connect(func() -> void: get_tree().reload_current_scene())

func _label(pos: Vector2, size: int, color: Color, parent: Node = null) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	(parent if parent else self).add_child(l)
	return l

func _world() -> Node:
	return get_tree().get_first_node_in_group("world")

func _process(delta: float) -> void:
	# YETENEK DÜĞMELERİ: yalnız ölçer doluyken görünür. Sürekli durup pasif
	# görünen bir düğme, oyuncuya "kullanılamıyor" bilgisini her karede tekrar
	# ettirir ve ekranı kalabalıklaştırır; görünüp kaybolması ise HAZIR anını
	# kendiliğinden duyurur.
	var w := _world()
	if w and _dash_btn:
		var hazir: bool = bool(w.call("hazir_mi"))
		_dash_btn.visible = hazir
		_feast_btn.visible = hazir
		var kat: int = int(w.get("_kat"))
		if _kat_label:
			_kat_label.visible = hazir and kat > 0
			if kat > 0:
				_kat_label.text = tr("KAT %d  ×%.1f") % [kat + 1, 1.0 + float(kat) * 0.5]
	var main := _world()
	if main == null or not main.has_method("score"):
		return
	_score.text = tr("DSH_HUD_SCORE") % main.score()
	_coins.text = tr("DSH_HUD_COINS") % [main.coins, main.best]
	# SERİ GÖSTERGESİ: dondurma varsa yanında sayısı yazar. Oyuncu dondurmayı
	# ancak GÖRÜRSE harcar; görünmez koruma, olmayan korumadır.
	if _seri and main.seri != null:
		var g: int = int(main.seri.gun)
		if g >= 2:
			var d: int = int(main.seri.dondurma)
			_seri.text = tr("DSH_HUD_SERI") % g + ("  ★%d" % d if d > 0 else "")
		else:
			_seri.text = ""
	# buzz bar + fever state
	if main.fever_t > 0.0:
		_buzz_fill.size.x = 594.0 * (main.fever_t / 6.0)
		_buzz_fill_sb.bg_color = Color("#FF6B57")
		_pulse += delta * 9.0
		_fever_veil.color.a = 0.06 + absf(sin(_pulse)) * 0.07
	else:
		_buzz_fill.size.x = 594.0 * (main.buzz / 100.0)
		_buzz_fill_sb.bg_color = Color("#FFD166")
		_fever_veil.color.a = lerpf(_fever_veil.color.a, 0.0, delta * 6.0)
	if _fever_flash_t > 0.0:
		_fever_flash_t -= delta
		_fever_label.visible = int(_fever_flash_t * 8.0) % 2 == 0
		if _fever_flash_t <= 0.0:
			_fever_label.text = ""
			_fever_label.visible = true
	# mission list + toast
	if main.tracker:
		var lines := tr("DSH_HUD_MISSIONS") % main.tracker.level
		for m in main.tracker.active:
			var check := "✓" if m["progress"] >= m["target"] else " "
			lines += "\n%s %s (%d/%d)" % [check, MissionTracker.metin(m),
				m["progress"], m["target"]]
		_missions.text = lines
	if _toast_t > 0.0:
		_toast_t -= delta
		if _toast_t <= 0.0:
			_toast.text = ""

func flash_fever() -> void:
	_fever_label.text = tr("COŞKU!!")
	_fever_flash_t = 2.0

func hint(text: String) -> void:
	text = tr(text)   # tüm ipuçları tek kapıdan çevrilir
	_toast.text = text
	_toast_t = 3.2

func set_hp(hp: int, max_hp: int) -> void:
	if _hp_box == null or _hp_max != max_hp:
		if _hp_box and is_instance_valid(_hp_box):
			_hp_box.queue_free()
		_hp_max = max_hp
		# `plaka=false`: blok plakası (bkz. `_ready`) kalpleri zaten kapsıyor.
		_hp_box = UiKit.ikon_satiri(self, "kalp", max_hp, 26, Color("#FF6B57"), 4, false)
		_hp_box.position = _hp.position + Vector2(56.0, 4.0)
	UiKit.ikon_satiri_guncelle(_hp_box, maxi(hp, 0))
	_hp.text = tr("CAN")

## ÖLÜ KOD — HİÇBİR YERDEN ÇAĞRILMIYOR.
## Gerçek sonuç paneli `menus_dash.show_results()` içinde; bu panel ise
## kurulup hiç gösterilmiyor. Düzeltmeyi ilk denediğimde buraya bağlamıştım
## ve cihazda hiçbir şey değişmedi — çünkü burası çalışmıyor. Silinmedi
## çünkü silmek başka bir şeyi bozabilir; ama okuyan bilsin diye yazıldı.
func show_game_over() -> void:
	_panel.visible = true

func _unhandled_input(event: InputEvent) -> void:
	var main := _world()
	if main == null or main.player == null:
		return
	var p: PlayerRunner = main.player
	# ATILIM / ZİYAFET: ölçer doluyken görünen iki düğme. Mobilde dokunma,
	# masaüstünde Q/E. Aynı kaynağı harcadıkları için hangisinin basılacağı
	# oyuncunun o anki durumuna göre verdiği karardır.
	if event.is_action_pressed("bd_dash"):
		main.call("harca", "atilim")
		return
	elif event.is_action_pressed("bd_feast"):
		main.call("harca", "ziyafet")
		return
	if event.is_action_pressed("bd_left"):
		p.steer(-1)
	elif event.is_action_pressed("bd_right"):
		p.steer(1)
	elif event.is_action_pressed("bd_jump"):
		p.jump()
	elif event.is_action_pressed("bd_slide"):
		p.slide()
	# touch swipes
	elif event is InputEventScreenTouch:
		if event.pressed:
			_touch_start = event.position
			_swiped = false
		elif not _swiped and event.position.distance_to(_touch_start) < 30.0:
			p.jump() # tap = jump
	elif event is InputEventScreenDrag and not _swiped:
		var d: Vector2 = event.position - _touch_start
		if absf(d.x) > 60.0:
			p.steer(1 if d.x > 0.0 else -1)
			_swiped = true
		elif d.y < -60.0:
			p.jump()
			_swiped = true
		elif d.y > 60.0:
			p.slide()
			_swiped = true

## ── DİL DEĞİŞİNCE SABİT ETİKETLER DE YENİLENMELİ ─────────────────────────
##
## CİHAZDA GÖRÜLDÜ: oyuncu ayarlardan Türkçeyi seçtikten sonra HUD'un çoğu
## Türkçeleşiyordu (SKOR · ÇÖREK · REKOR her kare yeniden yazılıyor) ama
## "CAN" etiketi İngilizce "HP" olarak kalıyordu. Sebep: o etiket YALNIZ can
## değiştiğinde yazılıyor ve dil düğmesi KABUĞU yeniden kuruyor, oyunun
## HUD'unu değil. HUD uygulama açılışında bir kez kuruluyor ve runlar
## arasında yaşıyor.
##
## Bu, tek bir etiketin değil bir SINIFIN kusuru: olay anında yazılan her
## sabit metin dil değişiminden sonra eski dilde kalır. Godot bunun için
## `NOTIFICATION_TRANSLATION_CHANGED` gönderiyor; tek yerden yakalamak
## gelecekte eklenecek etiketleri de kapsar.
func _notification(ne: int) -> void:
	if ne == NOTIFICATION_TRANSLATION_CHANGED:
		_sabit_etiketleri_yaz()


func _sabit_etiketleri_yaz() -> void:
	if _hp and is_instance_valid(_hp):
		_hp.text = tr("CAN")
