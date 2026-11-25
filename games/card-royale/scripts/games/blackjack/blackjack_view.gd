extends Node2D

## Kayıp reklamı için AdBus örneği (bkz. aşağıdaki not).
var _ad_bus: Node
## Blackjack vs an AI dealer. Hit/Stand; dealer draws to 17; naturals pay 3:2. A running
## bankroll (persisted) with a fixed 100 bet. Reuses CardArt + Juice.

const CW := 128.0
const CH := 179.0
const BET := 100

var _shoe: Array = []
var _player: Array = []
var _dealer: Array = []
var _state := "bet"        # bet | player | result
var _reveal := false       # dealer hole card shown
var _bankroll := 1000
var _msg := ""
var _rng: RandomNumberGenerator
var _card_layer: Node2D
var _juice: Juice
var _ui_font: Font
var _info: Label
var _bank_label: Label
var _hit_btn: Button
var _stand_btn: Button
var _deal_btn: Button

func _ready() -> void:
	_ui_font = _weighted("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf", 640)
	_rng = Deck.make_rng(0)
	_bankroll = int(Save.get_value("blackjack_bank", 1000))
	if _bankroll < BET:
		_bankroll = 1000
	_build_felt()
	RoyaleShell.attach(self, "blackjack")   # ortak kabuk: bu iki oyun kendi chrome'unu kurduğu için atlanmıştı
	_card_layer = Node2D.new()
	add_child(_card_layer)
	_juice = Juice.new()
	add_child(_juice)
	_build_hud()
	_render()

# ---- hand value (aces flex 11→1) ----

func _value(cards: Array) -> int:
	var total := 0
	var aces := 0
	for c in cards:
		if c.rank == 1:
			total += 11
			aces += 1
		elif c.rank >= 10:
			total += 10
		else:
			total += c.rank
	while total > 21 and aces > 0:
		total -= 10
		aces -= 1
	return total

func _draw_card() -> PlayingCard:
	if _shoe.size() < 15:
		_shoe = Deck.standard(true)
		Deck.shuffle(_shoe, _rng)
	var c: PlayingCard = _shoe.pop_back()
	c.face_up = true
	return c

# ---- flow ----

func deal() -> void:
	if _state == "player":
		return
	if _bankroll < BET:
		_bankroll = 1000
	_player = [_draw_card(), _draw_card()]
	_dealer = [_draw_card(), _draw_card()]
	_dealer[1].face_up = false
	_reveal = false
	_msg = tr("")
	_state = "player"
	_juice.play("deal", 1.0, -8.0)
	if _value(_player) == 21 or _value(_dealer) == 21:
		_reveal = true
		if _value(_player) == 21 and _value(_dealer) == 21:
			_finish("push")
		elif _value(_player) == 21:
			_finish("blackjack")
		else:
			_finish("lose")
	_render()

func hit() -> void:
	if _state != "player":
		return
	_player.append(_draw_card())
	_juice.play("place", 1.0, -5.0)
	if _value(_player) > 21:
		_reveal = true
		_finish("lose")
	_render()

func stand() -> void:
	if _state != "player":
		return
	_reveal = true
	while _value(_dealer) < 17:
		_dealer.append(_draw_card())
	_finish(_outcome())
	_render()

func _outcome() -> String:
	var pv := _value(_player)
	var dv := _value(_dealer)
	if pv > 21:
		return "lose"
	if dv > 21:
		return "win"
	if pv > dv:
		return "win"
	if pv < dv:
		return "lose"
	return "push"

func _finish(result: String) -> void:
	_state = "result"
	match result:
		"blackjack":
			var g := int(BET * 1.5)
			_bankroll += g
			_msg = tr("BLACKJACK!  +%d") % g
			_juice.play("win", 1.1)
		"win":
			_bankroll += BET
			_msg = tr("KAZANDIN  +%d") % BET
			_juice.play("win", 1.0)
		"lose":
			_bankroll -= BET
			_msg = tr("KAYBETTİN  -%d") % BET
			# BLACKJACK `CardGameBase`DEN TÜREMİYOR (extends Node2D), bu yüzden
			# ortak `reklam_kayip()` yardımcısı burada YOK — AdBus doğrudan çağrılır.
			# Diğer üç oyun (holdem/euchre/king) tabandan miras alıyor.
			if _ad_bus == null:
				var _yol := "res://addons/umuty_engine/scripts/ad_bus.gd"
				if ResourceLoader.exists(_yol):
					_ad_bus = load(_yol).new()
					add_child(_ad_bus)
			if _ad_bus:
				_ad_bus.kayip_oldu(self)
			_juice.play("invalid", 0.7, -6.0)
		"push":
			_msg = tr("BERABERE")
			_juice.play("stock", 1.0, -6.0)
	Save.set_value("blackjack_bank", _bankroll)

# ---- render ----

func _render() -> void:
	for n in _card_layer.get_children():
		n.queue_free()
	_lay(_dealer, 250.0, true)
	_lay(_player, 720.0, false)
	if _info:
		var dv := str(_value(_dealer)) if _reveal else "?"
		_info.text = tr("%s\nKRUPİYE: %s      SEN: %d") % [_msg, dv, _value(_player)]
	if _bank_label:
		_bank_label.text = tr("BANKA: %d      BAHİS: %d") % [_bankroll, BET]
	var playing := _state == "player"
	if _hit_btn:
		_hit_btn.disabled = not playing
	if _stand_btn:
		_stand_btn.disabled = not playing
	if _deal_btn:
		_deal_btn.disabled = playing
		_deal_btn.text = tr("DAĞIT") if _state != "player" else "..."

func _lay(hand: Array, y: float, is_dealer: bool) -> void:
	var n := hand.size()
	var total_w := CW + (n - 1) * 46.0
	var x0 := (720.0 - total_w) * 0.5
	for i in n:
		var art := CardArt.new()
		art.size = Vector2(CW, CH)
		art.position = Vector2(x0 + i * 46.0, y)
		var c: PlayingCard = hand[i]
		# Krupiyenin kapalı kartı: yüzü HER İKİ YÖNE de yazılmalı. Eskiden yalnız
		# `not _reveal` dalında `face_up = false` yapılıyor, açılma anında true'ya
		# GERİ ALINMIYORDU → kart nesnesi kalıcı kapalı kalıyor, "DUR"dan sonra bile
		# krupiyenin kartı hiç görünmüyordu (puan yazısı açılıyor ama kart kapalı).
		if is_dealer and i == 1:
			c.face_up = _reveal
		art.set_card(c)
		_card_layer.add_child(art)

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
	title.text = tr("BLACKJACK")
	title.position = Vector2(0, 34)
	title.size = Vector2(720, 54)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", UiKit.PUNTO["panel_title"])
	title.add_theme_color_override("font_color", Color("#F7EFD8"))
	add_child(title)

func _build_hud() -> void:
	var bar := CanvasLayer.new()
	bar.layer = 5
	add_child(bar)
	_info = Label.new()
	_info.position = Vector2(0, 470)
	_info.size = Vector2(720, 90)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	_info.add_theme_color_override("font_color", Color("#FFE07A"))
	bar.add_child(_info)
	_bank_label = Label.new()
	# ── ALT ŞERİT GERÇEK EKRAN DİBİNE ─────────────────────────────────────
	# Aşağıdaki y değerleri 1280'lik TASARIM KUTUSUNA göre. Gerdirme
	# `canvas_items`+`expand` olduğu için uzun telefonda görüntü alanı ~1480
	# birim olur ve şerit ekranın %82'sinde kalıyordu — solitaire oyunları
	# (`solitaire_view`) düzeltmeden sonra %98'de. Aynı uygulamanın kendi
	# oyunları arasında tutarsızlık.
	#
	# TÜM KATMANI kaydırmak OLMAZ: `_info` (y=470) ekranın ORTASINDA duran
	# durum yazısı, o yerinde kalmalı. Bu yüzden yalnız ALT öğelere eklenir.
	var _kayma: float = maxf(0.0, get_viewport().get_visible_rect().size.y - 1280.0)
	_bank_label.position = Vector2(0, 1030 + _kayma)
	_bank_label.size = Vector2(720, 40)
	_bank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bank_label.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	_bank_label.add_theme_color_override("font_color", Color("#CDE6C4"))
	bar.add_child(_bank_label)
	_hit_btn = _btn(bar, tr("ÇEK"), Vector2(40, 1096 + _kayma), Vector2(200, 74), func(): hit())
	_stand_btn = _btn(bar, "DUR", Vector2(260, 1096 + _kayma), Vector2(200, 74), func(): stand())
	_deal_btn = _btn(bar, tr("DAĞIT"), Vector2(480, 1096 + _kayma), Vector2(200, 74), func(): deal())
	_btn(bar, "‹ ANA MENÜ", Vector2(260, 1184 + _kayma), Vector2(200, 64), func(): get_tree().change_scene_to_file("res://scenes/Main.tscn"))

func _btn(parent: Node, text: String, pos: Vector2, sz: Vector2, cb: Callable) -> Button:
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
	# DOKUNMA HEDEFİ — bu yardımcı CardGameBase.button()'ın KOPYASI ve oradaki 48 dp
	# büyütmesini içermiyordu; ölçümde 200×74 = 40 dp ve "‹ ANA MENÜ" 200×64 = 35 dp çıktı.
	# (Kopyalanan kod, düzeltmeyi kaçıran yerdir — aynı hata daha önce `pressed.connect`
	# satırında da yaşanmıştı.) Görünüm sabit: kutu negatif marjla eski boyutunda çizilir.
	var pad := Vector2(maxf(0.0, (88.0 - sz.x) * 0.5), maxf(0.0, (88.0 - sz.y) * 0.5))
	if pad.x > 0.0 or pad.y > 0.0:
		b.position = pos - pad
		b.size = sz + pad * 2.0
		st.expand_margin_left = -pad.x
		st.expand_margin_right = -pad.x
		st.expand_margin_top = -pad.y
		st.expand_margin_bottom = -pad.y
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	# ── ⚠ TUZAK: `disabled` YUVASI BOŞ BIRAKILAMAZ (2026-10-31) ────────────
	# NEDEN VAR: `project.godot`'a `gui/theme/custom="res://assets/tema.tres"`
	# eklendi ve ÜRETİLEN tema AÇIK bir tema — `Button/styles/disabled`
	# BEMBEYAZ bir kutu (palet `zemin_alt` → notr.k100). Bu üç düğme GERÇEKTEN
	# devre dışı kalıyor: `_refresh()` el başlamadan ÇEK ve DUR'u kapatıyor,
	# yani `card-royale__Blackjack.png` referansındaki durgun hâlde İKİ düğme
	# zaten kapalı. Yuva boş kalsaydı tema kaydedildiği an o iki düğme koyu
	# çuhanın üstünde beyaz dikdörtgen olurdu.
	# Devre dışı stil KENDİ `normal`inden türetilir: ton aynı kalır, yalnız
	# değer düşer — "aynı düğme, şu an basılamaz" okunur. Sabit bir gri
	# yazılmadı çünkü gövde rengi 48 temadan geliyor (ThemeStore.felt_top).
	var dis := st.duplicate() as StyleBoxFlat
	dis.bg_color = Color(st.bg_color.darkened(0.45), st.bg_color.a * 0.7)
	dis.border_color = Color(st.border_color, st.border_color.a * 0.4)
	b.add_theme_stylebox_override("disabled", dis)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.3))
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _weighted(path: String, wght: int) -> Font:
	if not ResourceLoader.exists(path):
		return null
	var fv := FontVariation.new()
	fv.base_font = load(path)
	fv.variation_opentype = {0x77676874: float(wght)}
	return fv
