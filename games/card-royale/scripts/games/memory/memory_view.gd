extends Node2D
## Memory Match — a 4×4 grid of face-down cards (8 pairs). Flip two; if they match they stay,
## otherwise they flip back. Clear all pairs. Reuses CardArt + Juice; not a SolitaireView
## (different paradigm) but shares the felt / HUD look.

const COLS := 4
const ROWS := 4
const CW := 150.0
const CH := 210.0
const GAP := 14.0

var _slots: Array = []     # [{card, node, matched}]
var _first := -1
var _busy := false
var _matched := 0
var _moves := 0
var _elapsed := 0.0
var _running := false
var _won := false
var _juice: Juice
var _ui_font: Font
var _stat_label: Label

func _ready() -> void:
	_ui_font = _weighted("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf", 640)
	_build_felt()
	RoyaleShell.attach(self, "memory")   # ortak kabuk: bu iki oyun kendi chrome'unu kurduğu için atlanmıştı
	_juice = Juice.new()
	add_child(_juice)
	_build_hud()
	new_game(int(Save.get_value("memory_seed", 0)))

func _origin() -> Vector2:
	var bw := COLS * CW + (COLS - 1) * GAP
	return Vector2((720.0 - bw) * 0.5, 210.0)

func _slot_pos(i: int) -> Vector2:
	var o := _origin()
	return o + Vector2((i % COLS) * (CW + GAP), (i / COLS) * (CH + GAP))

func new_game(seed_val := 0) -> void:
	for s in _slots:
		(s["node"] as Node).queue_free()
	_slots.clear()
	_first = -1
	_busy = false
	_matched = 0
	_moves = 0
	_elapsed = 0.0
	_running = true
	_won = false
	var rng := Deck.make_rng(seed_val)
	var pool := Deck.standard()
	Deck.shuffle(pool, rng)
	var cards: Array = []
	for k in (COLS * ROWS) / 2:
		var base: PlayingCard = pool[k]
		var a := PlayingCard.new(base.rank, base.suit, false)
		a.uid = "m%d_a" % k
		var b := PlayingCard.new(base.rank, base.suit, false)
		b.uid = "m%d_b" % k
		cards.append(a)
		cards.append(b)
	Deck.shuffle(cards, rng)
	for i in cards.size():
		var art := CardArt.new()
		art.size = Vector2(CW, CH)
		art.pivot_offset = Vector2(CW, CH) * 0.5
		art.position = _slot_pos(i)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.set_card(cards[i])
		add_child(art)
		_slots.append({"card": cards[i], "node": art, "matched": false})

func _input(event: InputEvent) -> void:
	if _won or _busy:
		return
	if event is InputEventScreenTouch and event.pressed:
		_hit(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_hit(event.position)

func _hit(pos: Vector2) -> void:
	for i in _slots.size():
		if Rect2(_slot_pos(i), Vector2(CW, CH)).has_point(pos):
			tap(i)
			return

## Flip slot i face-up; on the second flip, resolve a match or a mismatch.
func tap(i: int) -> void:
	if _busy or _won or i < 0 or i >= _slots.size():
		return
	var s: Dictionary = _slots[i]
	if s["matched"] or s["card"].face_up or i == _first:
		return
	_set_face(i, true)
	_juice.play("flip", 1.05, -6.0)
	if _first == -1:
		_first = i
		return
	_moves += 1
	var a: PlayingCard = _slots[_first]["card"]
	var b: PlayingCard = s["card"]
	if a.id() == b.id():
		_slots[_first]["matched"] = true
		_slots[i]["matched"] = true
		_matched += 1
		_first = -1
		_juice.play("place", 1.2, -3.0)
		_juice.haptic(14)
		if _matched >= (COLS * ROWS) / 2:
			_win()
	else:
		_busy = true
		var fi := _first
		_first = -1
		get_tree().create_timer(0.75).timeout.connect(func():
			_set_face(fi, false)
			_set_face(i, false)
			_busy = false
			_juice.play("invalid", 0.7, -10.0))

func _set_face(i: int, up: bool) -> void:
	var node: CardArt = _slots[i]["node"]
	var card: PlayingCard = _slots[i]["card"]
	var tw := node.create_tween()
	tw.tween_property(node, "scale:x", 0.0, Hareket.sure("cevirme_kapanis")) \
		.set_trans(Hareket.gecis("cevirme_kapanis")).set_ease(Hareket.yumusama("cevirme_kapanis"))
	tw.tween_callback(func():
		card.face_up = up
		node.set_card(card))
	tw.tween_property(node, "scale:x", 1.0, Hareket.sure("cevirme_acilis")) \
		.set_trans(Hareket.gecis("cevirme_acilis")).set_ease(Hareket.yumusama("cevirme_acilis"))

func _win() -> void:
	_won = true
	_running = false
	_juice.play("win", 1.0)
	Save.set_value("memory_wins", int(Save.get_value("memory_wins", 0)) + 1)
	var bm := int(Save.get_value("memory_best_moves", 0))
	if bm == 0 or _moves < bm:
		Save.set_value("memory_best_moves", _moves)
	var l := Label.new()
	l.text = tr("TAMAM!")
	l.size = Vector2(720, 120)
	l.position = Vector2(0, 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.pivot_offset = Vector2(360, 60)
	l.add_theme_font_size_override("font_size", UiKit.PUNTO["title"])
	l.add_theme_color_override("font_color", Color("#FFE07A"))
	add_child(l)
	l.scale = Vector2(0.4, 0.4)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))

func _process(delta: float) -> void:
	if _running and not _won:
		_elapsed += delta
	if _stat_label:
		var t := int(_elapsed)
		_stat_label.text = tr("EŞ  %d/%d      HAMLE  %d      SÜRE  %d:%02d") % [
			_matched, (COLS * ROWS) / 2, _moves, t / 60, t % 60]

# ---- chrome ----

func _build_felt() -> void:
	var r := ColorRect.new()
	# Zemin TASARIM KUTUSUNA (1280) değil GERÇEK EKRANA göre: gerdirme
	# `canvas_items`+`expand` olduğu için uzun telefonda görüntü alanı ~1480
	# tasarım birimi olur ve fark BOYANMADAN kalırdı (ölçüldü: blackjack
	# ekranında alt %13,6 koyu bant). Bkz. `card_game_base.gd::_chrome`.
	# ── GENİŞLİK DE GERÇEK ALANDAN (2026-09-26) ───────────────────────────
	# Yukarıdaki not "tasarım kutusuna değil GERÇEK EKRANA göre" diyor ama
	# yalnız YÜKSEKLİĞİ düzeltmiş; genişlik 720'de kalmış. Telefonda ikisi
	# eşit olduğu için görünmez. iPad 4:3 olduğu için görüntü alanı ilk kez
	# YATAY büyüyor (~960 birim) ve fark boyanmadan kalıyor: FreeCell tablet
	# oranında ölçüldü, çuha %75'te bitiyor, sağdaki %24 koyu bant ve dişli
	# o bandın içinde yüzüyor. Aynı yarım düzeltme BEŞ dosyada birden vardı
	# ve bu taban 56 kart oyununun ortak çerçevesi.
	var _va := get_viewport().get_visible_rect().size
	r.size = Vector2(maxf(720.0, _va.x), maxf(1280.0, _va.y))
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeStore.style_felt(r)
	add_child(r)
	var title := Label.new()
	title.text = tr("HAFIZA EŞİ")
	title.position = Vector2(0, 96)
	title.size = Vector2(720, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", UiKit.PUNTO["panel_title"])
	title.add_theme_color_override("font_color", Color("#F7EFD8"))
	add_child(title)

func _build_hud() -> void:
	var bar := CanvasLayer.new()
	bar.layer = 5
	add_child(bar)
	# ── HUD GERÇEK EKRAN DİBİNE OTURUR ─────────────────────────────────────
	#
	# Aşağıdaki y değerleri (başlık 1064 · sayaç 1116 · düğmeler 1180) TASARIM
	# KUTUSUNA göre yazılmış: `viewport_height = 1280`. Ama gerdirme kipi
	# `canvas_items` + `expand`: 18.5:9 bir telefonda görüntü alanı 1280 değil
	# ~1480 TASARIM BİRİMİ olur. Fazlalık, HUD'un ALTINDA boş kalıyordu.
	#
	# ÖLÇÜLDÜ (emülatör 1080×2220, Klondike): düğme şeridi ekranın %80'inde
	# duruyor, altında %20 boş yeşil alan kalıyordu.
	#
	# `bar` bir CanvasLayer; `offset` ile içindeki HER ŞEY birlikte iner.
	# Tasarım kutusundan kısa bir ekranda (fazlalık yok) kayma sıfırdır, yani
	# 16:9'da davranış AYNEN korunur.
	var _gercek_h: float = get_viewport().get_visible_rect().size.y
	bar.offset.y = maxf(0.0, _gercek_h - 1280.0)
	_stat_label = Label.new()
	_stat_label.position = Vector2(0, 1116)
	_stat_label.size = Vector2(720, 40)
	_stat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stat_label.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	_stat_label.add_theme_color_override("font_color", Color("#CDE6C4"))
	bar.add_child(_stat_label)
	_hud_button(bar, "‹ ANA MENÜ", Vector2(120, 1180), Vector2(200, 74), func(): get_tree().change_scene_to_file("res://scenes/Main.tscn"))
	_hud_button(bar, "YENİ", Vector2(400, 1180), Vector2(200, 74), func():
		Save.set_value("memory_seed", randi() % 900000 + 1)
		new_game(int(Save.get_value("memory_seed", 0))))

func _hud_button(parent: Node, text: String, pos: Vector2, sz: Vector2, cb: Callable) -> void:
	var b := Button.new()
	# tr() ŞART: bu yardımcı ortak CardGameBase.button()/label()'ın kopyası ama çeviri
	# çağrısı kopyalanmamıştı → bu dosyanın metinleri İngilizce modda bile Türkçe
	# kalıyordu (ölçüldü: Blackjack'te "DUR" ve "‹ ANA MENÜ" sızıyordu).
	b.text = tr(text)
	b.position = pos
	b.size = sz
	b.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	b.add_theme_color_override("font_color", Color("#EAF2E6"))
	# ── RENK TEMADAN, SINIR KENARLIKTAN (2026-10-23) ──────────────────────
	# Bu yardımcı `CardGameBase.button()`ın kopyası; `solitaire_view._hud_button`
	# ile birlikte ÜÇÜNDE de aynı sabit yeşil vardı (#1A5738 ≈ klasik temanın
	# felt_top'u). 48 tema masayı yakut/turkuaz yapıyor, düğmeler yeşil kalıyordu.
	#
	# Gerçek piksel ölçümü (Klondike kareleri, yazıdan uzak şerit): düğme ↔ masa
	# 1,88–2,08:1 — WCAG 1.4.11 eşiği 3:1. `alpha 0.14` kenarlık ölçülebilir bir
	# halka üretmiyordu. Dolguyu açmak çözmez: beyaz yazı ile koyu masa arasında
	# dolgunun sığacağı aralık L ∈ [0,113–0,154], 48 tema için fazla dar.
	# Sınır temanın `border` rengiyle taşınıyor → ölçülen 12,6–15,4:1.
	var _t: Dictionary = ThemeStore.current()
	var _ft := Color(String(_t.get("felt_top", "#175030")))
	var st := StyleBoxFlat.new()
	st.bg_color = Color(_ft.lightened(0.035), 0.92)
	st.set_corner_radius_all(18)
	st.border_color = Color(String(_t.get("border", "#E3DCCC")))
	st.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(cb)
	parent.add_child(b)

func _weighted(path: String, wght: int) -> Font:
	if not ResourceLoader.exists(path):
		return null
	var fv := FontVariation.new()
	fv.base_font = load(path)
	fv.variation_opentype = {0x77676874: float(wght)}
	return fv
