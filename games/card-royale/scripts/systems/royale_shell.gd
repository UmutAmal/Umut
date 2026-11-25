class_name RoyaleShell
extends CanvasLayer

const SAFE_AREA := preload("res://addons/umuty_engine/scripts/safe_area.gd")
## Card Royale — HER OYUNDA ortak kabuk: ⚙ düğmesi → DURAKLAT + AYARLAR + KÜNYE.
## Önceden hiçbiri yoktu (ses seviyesi ayarlanamıyor, oyun duraklatılamıyor, CC-BY müzik
## atfı gösterilemiyordu). Panel açıkken ağaç DURAKLAR; kabuk PROCESS_MODE_ALWAYS ile yaşar.
##
## Kullanım (taban sınıflardan tek satır):  RoyaleShell.attach(self, "klondike")

## ── CC-BY 4.0 ATIF ŞARTLARI ────────────────────────────────────────────────
## Eskiden yalnız "CC-BY 4.0" yazıyordu. Lisans (madde 3.a) yaratıcının adının
## YANINDA lisansın resmî adını, BAĞLANTISINI ve esere değişiklik yapıldıysa
## bunun belirtilmesini şart koşar. Üçünden ikisi eksikti; eklendi.
## Ayrıca Godot Engine (MIT) telif bildirimi hiç yoktu — MIT lisansı telif
## bildiriminin dağıtılan kopyalarda yer almasını ister.
## 2026-11-08: dört MacLeod parçası ÖZGÜN parçalarla değiştirildi
## (`tools/assets/muzik.py`, card-royale ailesi: solitaire · casual ·
## strategy · battle). CC-BY cümlesi ve parça adları silindi — sevk
## edilmeyen bir eseri kredilemek, eksik atıf kadar kusurludur.
## ⚠ TEK DEV DİZE DEĞİL, SATIR SATIR ÇEVRİLİR (2026-11-21).
## Blok önce tek bir çok satırlı `const` idi ve `tr(CREDITS)` ile
## çevriliyordu. Sözlükte o dev dizenin karşılığı YOKTU, dolayısıyla künye
## dört dilde de TÜRKÇE çıkıyordu — gizlilik ve veri sorumlusu satırları
## dahil. Kusur `i18n.py` perdeleri de açmaya başlayınca görüldü; o güne
## kadar kapı künyeye hiç bakmıyordu.
##
## Tek dev anahtar ayrıca kırılgandı: Türkçe metinde tek bir virgül
## değişince anahtar tutmaz ve çeviri SESSİZCE düşerdi. Satır satır
## anahtarlarda bir satır bozulsa yalnız o satır düşer.
##
## Gizlilik satırları sudoku-mozaik · ilmek · payanda ile BİREBİR aynı
## anahtarlar; karşılıkları da oradan geldi, yeniden çevrilmedi.
const CREDITS_SATIRLARI := [
	"MÜZİK — © Umuty, özgün",
	"Kod ile bestelendi (tools/assets/muzik.py)",
	"",
	"SES EFEKTLERİ — Kenney.nl (CC0)",
	"YAZI TİPLERİ — Sora, Space Grotesk (OFL)",
	"MOTOR — Godot Engine (MIT) · godotengine.org",
	"",
	"KART GÖRSELLERİ — %100 özgün, kod-çizimli",
	"",
	"— GİZLİLİK —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.",
	# KVKK md. 10 veri sorumlusunun KİMLİĞİNİ bildirmeyi ister; "veri
	# toplamıyoruz" demek bunu karşılamaz, oyuncunun bir muhatabı olmalı.
	"Veri sorumlusu: Umut Amal · Türkiye",
	"umutamalusa@gmail.com",
	"İnternet bağlantısı kullanılmaz; reklam ve analiz yoktur.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.",
]

var _font: Font
var _panel: Panel
var _open := false
var _game_key := ""

## Host sahneye kabuğu takar ve aile müziğini başlatır.
static func attach(host: Node, game_key := "") -> RoyaleShell:
	var s := RoyaleShell.new()
	s._game_key = game_key
	s.layer = 40
	s.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(s)
	return s


## Autoload'lara DÜĞÜM YOLUYLA eriş: global ad (`AudioBus.x`) `-s` sürücü/test bağlamında
## derlenmiyor ("Identifier not found") ve bu sınıfı test edilemez yapıyordu. Bu tuzak
## bu projede üç kez ısırdı — kalıcı çözüm burada.
func _ab() -> Node:
	return get_node_or_null("/root/AudioBus")

func _loc() -> Node:
	return get_node_or_null("/root/Loc")

func _ts() -> Node:
	return get_node_or_null("/root/ThemeStore")

## Düğme vurgusu — seçili temanın masa renginden türer.
##
## ERİŞİM DÜĞÜM YOLUYLA: yukarıdaki kurala göre global autoload adı (`ThemeStore.x`)
## `-s` sürücü/test bağlamında derlenmiyor. Autoload yoksa klasik yeşile düşer;
## düğme yine çizilir, yalnız tema takip edilmez.
func _vurgu() -> Color:
	var ts := _ts()
	if ts == null:
		return Color("#2F8F5B")
	var t: Dictionary = ts.call("current")
	return Color(String(t.get("felt_top", "#175030"))).lightened(0.22)

func _ready() -> void:
	if ResourceLoader.exists("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf"):
		var fv := FontVariation.new()
		fv.base_font = load("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf")
		fv.variation_opentype = {0x77676874: 640.0}
		_font = fv
	if _game_key != "":
		var ab := _ab()
		if ab:
			ab.call("play_for", _game_key)
	_build_gear()

## Sağ ALTTA küçük ⚙ — her oyunda aynı yerde (kas hafızası).
## Üst-sağ DENENDİ ve GERİ ALINDI: solitaire'de oranın temel (foundation) yuvası var,
## kart bırakma alanına dokunma çakışması yaratıyordu. Alt-sağ iki düzende de boş.
func _build_gear() -> void:
	var b := Button.new()
	b.text = "⚙"
	# GÖRÜNEN kutu 650,1002 – 54×54 kalır; DOKUNMA alanı 88×88'e (48 dp) genişletilir.
	# Ölçüldü (tools/qa/standards.py): 54 px = 29 dp — parmakla en çok ıskalanan hedefti.
	# Dikdörtgen 17 px dışa taşırılır, StyleBox negatif expand_margin ile aynı boyutta çizilir.
	const PAD := 17.0
	# ── MUTLAK KONUM UZUN TELEFONDA ORTAYA KAÇIYORDU ───────────────────────
	# Eski satır: `b.position = Vector2(650 - PAD, 1002 - PAD)`. 720×1280
	# tasarım kutusunda sağ-alt köşe demek; ama gerdirme `expand` olduğu için
	# görüntü alanı uzun telefonda 720×1565'e çıkıyor ve dişli ekranın
	# **%64'ünde**, kategori listesinin ORTASINDA kalıyor.
	# iOS 27 / iPhone 18 Pro karesinde görüldü: dişli "KART SAVAŞI (CCG)"
	# döşemesinin üstünde duruyordu. Android 1080×2400'de de aynı (720×1600).
	#
	# Çözüm ÇAPA: köşeye göre konumlanır, tasarım kutusuna göre değil. Tasarım
	# yüksekliğindeki mesafeler korunuyor (alt kenara 190/278 birim), yani
	# 16:9'da davranış birebir aynı. Çentik payı da düşülüyor.
	var _pay := SAFE_AREA.paylar(self)
	var _kutu := 54.0 + PAD * 2.0
	b.custom_minimum_size = Vector2(_kutu, _kutu)
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	if _game_key == "":
		# ── HUB'DA DİŞLİ ÜSTTE ─────────────────────────────────────────────
		# Hub'ın içeriği kategori listesi ve liste ekranın DİBİNE kadar
		# uzanıyor — alt-sağdaki dişli her zaman bir döşemenin üstüne biniyor
		# (cihazda görüldü: "KULE SAVUNMA + KART" döşemesinin sağ kenarında
		# asılı duruyordu). Liste yüksekliğini kısaltmak çözmez: döşeme boyu
		# alandan türetildiği için liste yine dibe kadar dolar.
		#
		# Hub'ın SAĞ ÜST köşesi boş: başlık ortalanmış, üstte başka şey yok.
		# Oyun sahnelerinde üst-sağ KULLANILIYOR (solitaire'in temel yuvaları)
		# ve orası alt-sağda kalmaya devam ediyor.
		b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		b.grow_vertical = Control.GROW_DIRECTION_END
		b.offset_right = -16.0 - _pay.z
		b.offset_left = b.offset_right - _kutu
		b.offset_top = 16.0 + _pay.y
		b.offset_bottom = b.offset_top + _kutu
	else:
		b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		b.grow_vertical = Control.GROW_DIRECTION_BEGIN
		b.offset_right = 1.0 - _pay.z
		b.offset_left = b.offset_right - _kutu
		# 207 = 1280 - (1002 + 54 + PAD). Eski kod `position.y = 1002 - PAD`
		# yazıyordu; yani GÖRÜNEN 54 px'lik kare 1002'de başlıyor, dokunma için
		# şişirilmiş 88 px'lik kutu 17 px YUKARIDAN. Çapaya geçerken şişirilmiş
		# kutuyu 1002'ye koymak dişliyi 17 px aşağı kaydırıyordu (görsel
		# regresyon 40 kart sahnesinde birden 0.0104 fark verdi ve sebebi tam
		# buydu). Sayı görünen kutunun eski yerinden geri hesaplandı.
		b.offset_bottom = -(207.0 + _pay.w)
		b.offset_top = b.offset_bottom - _kutu
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0, 0, 0, 0.32)
	st.set_corner_radius_all(14)
	st.border_color = Color(1, 1, 1, 0.14)
	st.set_border_width_all(1)
	st.expand_margin_top = -PAD
	st.expand_margin_bottom = -PAD
	st.expand_margin_left = -PAD
	st.expand_margin_right = -PAD
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(toggle)
	add_child(b)

func toggle() -> void:
	if _open:
		_close()
	else:
		_open_panel()

func _close() -> void:
	_open = false
	get_tree().paused = false
	if _panel:
		_panel.get_parent().queue_free()
		_panel = null

## QA: KODLA KURULAN EKRANI AÇ — görsel regresyon kapsamı için.
##
## NEDEN VAR (2026-10-31): `docs/qa/baselines/` altındaki 64 referansın 57'si
## card-royale'in MASALARIYDI, 7'si yedi oyunun tek ana karesi. Yani 56 kart
## oyununun masası korunuyordu ama **hepsinin paylaştığı bu kabuk —
## duraklat + ayarlar + künye — hiç korunmuyordu.** Panel baştan aşağı
## bozulsa kapı yeşil kalırdı.
##
## Panel `.tscn` değil: `_open_panel()` onu her açılışta kodla kuruyor, bu
## yüzden `QA_SCENE` ile yüklenemez. `tools/qa/shoot.gd` ağaçta `qa_ekran`
## YÖNTEMİ olan düğümü arar (`qa_play`/`qa_dismiss` ile aynı desen).
##
## Normal oyunda hiçbir yerden çağrılmaz.
func qa_ekran(ad: String) -> bool:
	if ad == "kunye":
		# KÜNYE EKRANI DA KAPSAMA ALINDI (2026-11-11). Burada MIT/OFL/CC0
		# atıfları ve KVKK veri sorumlusu bilgisi duruyor; metin panelden
		# taşarsa yasal yükümlülük EKRANDA karşılanmamış olur. Aynı sınıf
		# kusur aurora-2048'in künyesinde bulundu (metin panelin dışına
		# taşıyor, KAPAT düğmesi Godot MIT satırını örtüyordu).
		if not _open:
			_open_panel()
		_show_credits()
		return true
	if ad != "ayarlar":
		return false
	if not _open:
		_open_panel()
	return _panel != null


func _open_panel() -> void:
	_open = true
	get_tree().paused = true      # GERÇEK duraklat — mobilde gelen çağrı turu yakmaz
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.02, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	add_child(root)

	# ⚠ PANEL YÜKSEKLİĞİ SATIR SAYISINDAN TÜRÜYOR, ELLE SAYILMIYOR.
	#
	# 840 sabitti. "KART YÜZÜ" satırı eklenince (84 px) son düğme
	# ("DEVAM ET") panelin ALT KENARINDAN taşmaya başladı — ve bunu hiçbir
	# kapı görmedi: `tasma.py` yazının KENDİ kutusundan taşmasına bakıyor,
	# düğme kendi kutusuna sığıyor, PANELDEN taşıyordu. Kareye bakılarak
	# bulundu (`umuty-olcut-cozumu-goremez`).
	#
	# Yükseklik artık içerik bittikten SONRA yazılıyor (aşağıda, `y` son
	# satırın altını gösterdiğinde). Buradaki değer yalnız başlangıç.
	_panel = Panel.new()
	_panel.size = Vector2(600, 840)
	_panel.position = Vector2(60, 210)
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.09, 0.13, 0.10, 0.98)
	ps.set_corner_radius_all(26)
	ps.border_color = Color("#FFD98A")
	ps.set_border_width_all(2)
	_panel.add_theme_stylebox_override("panel", ps)
	root.add_child(_panel)

	_label(_panel, "AYARLAR", Vector2(0, 24), 38, Color("#FFE07A"))
	var y := 96.0
	var ab := _ab()
	y = _slider(_panel, y, "MÜZİK", (ab.get("music_vol") if ab else 0.7), func(v: float) -> void:
		if ab: ab.call("set_music_vol", v))
	y = _slider(_panel, y, "SES EFEKTLERİ", (ab.get("sfx_vol") if ab else 0.9), func(v: float) -> void:
		if ab: ab.call("set_sfx_vol", v))
	y += 8.0
	_toggle_row(_panel, y, "TİTREŞİM", (bool(ab.get("haptic_on")) if ab else true), func(on: bool) -> void:
		if ab: ab.call("set_haptic", on))
	y += 84.0
	_kart_yuzu_row(_panel, y)
	y += 84.0
	_lang_row(_panel, y)
	y += 84.0
	_btn(_panel, "KÜNYE", Vector2(60, y), Vector2(480, 62), func() -> void: _show_credits())
	y += 78.0
	_btn(_panel, "VERİYİ SIFIRLA", Vector2(60, y), Vector2(480, 62), func() -> void: _confirm_wipe(), Color("#FF8A80"))
	y += 78.0
	_btn(_panel, "‹ ANA MENÜ", Vector2(60, y), Vector2(480, 62), func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/Main.tscn"))
	y += 78.0
	_btn(_panel, "DEVAM ET", Vector2(60, y), Vector2(480, 66), func() -> void: _close(), Color("#8CE0A0"))
	# ── YÜKSEKLİK İÇERİKTEN ───────────────────────────────────────────────
	# `y` son düğmenin ÜSTÜ; düğme 66 px, altına 28 px pay.
	# Ekranı aşmasın diye üst sınır da var: panel görünür alanın dışına
	# taşarsa "DEVAM ET" yine ulaşılamaz olur, yalnız sebebi değişir.
	var gerekli := y + 66.0 + 28.0
	var en_cok := get_viewport().get_visible_rect().size.y - _panel.position.y - 40.0
	_panel.size.y = clampf(gerekli, 840.0, maxf(en_cok, 840.0))
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.9, 0.9)
	var tw := _panel.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_panel, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))

## Seviye satırı: etiket + yüzde + slider (bırakınca kalıcı, anında duyulur).
func _slider(parent: Control, y: float, caption: String, val: float, cb: Callable) -> float:
	var lb := _label(parent, caption, Vector2(0, y), 22, Color("#DCEBD6"))
	lb.position = Vector2(46, y)
	lb.size = Vector2(340, 30)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var pct := _label(parent, "%d%%" % int(round(val * 100.0)), Vector2(0, y), 22, Color("#FFD98A"))
	pct.position = Vector2(440, y)
	pct.size = Vector2(110, 30)
	pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var sl := HSlider.new()
	sl.position = Vector2(46, y + 34)
	sl.size = Vector2(504, 34)
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = val
	sl.focus_mode = Control.FOCUS_NONE
	sl.value_changed.connect(func(v: float) -> void:
		pct.text = "%d%%" % int(round(v * 100.0))
		cb.call(v))
	parent.add_child(sl)
	return y + 86.0

func _toggle_row(parent: Control, y: float, caption: String, on: bool, cb: Callable) -> void:
	var lb := _label(parent, caption, Vector2(0, y), 22, Color("#DCEBD6"))
	lb.position = Vector2(46, y + 14)
	lb.size = Vector2(300, 30)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var b := Button.new()
	b.text = tr("AÇIK") if on else tr("KAPALI")
	b.position = Vector2(390, y + 6)
	b.size = Vector2(160, 50)
	b.focus_mode = Control.FOCUS_NONE
	_style(b, Color("#8CE0A0") if on else Color(1, 1, 1, 0.5))
	# Durum DEĞİŞKENDE tutulur, buton METNİNDEN okunmaz: metin çevrildiğinde ("KAPALI"→"OFF")
	# metin karşılaştırması sessizce bozulurdu.
	var state := [on]
	b.pressed.connect(func() -> void:
		var nv: bool = not bool(state[0])
		state[0] = nv
		b.text = tr("AÇIK") if nv else tr("KAPALI")
		_style(b, Color("#8CE0A0") if nv else Color(1, 1, 1, 0.5))
		cb.call(nv))
	parent.add_child(b)

## DİL satırı: TÜRKÇE / ENGLISH. Değişince sahne yeniden yüklenir (tüm etiketler yeni dilde
## kurulur — Godot tr() çağrıları kurulum anında değerlendiği için canlı güncelleme olmaz).
func _lang_row(parent: Control, y: float) -> void:
	var lb := _label(parent, "DİL", Vector2(0, y), 22, Color("#DCEBD6"))
	lb.position = Vector2(46, y + 14)
	lb.size = Vector2(300, 30)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var b := Button.new()
	var lc := _loc()
	# BEŞ DİL: eskiden yalnız TÜRKÇE/ENGLISH ikilisi vardı ve düğme metni koşulla
	# üretiliyordu; de/es/fr eklenince o mantık sessizce yanlış etiket gösterirdi.
	# Artık dilin kendi adı Loc'tan okunur (LOCALE_NAMES) — dil eklemek arayüzü bozmaz.
	b.text = String(lc.call("locale_name")) if lc else "TÜRKÇE"
	b.position = Vector2(390, y + 6)
	b.size = Vector2(200, 50)   # "FRANÇAIS"/"ESPAÑOL" 160 px'e sığmıyor
	b.position = Vector2(350, y + 6)
	b.focus_mode = Control.FOCUS_NONE
	_style(b, Color("#FFD98A"))
	b.pressed.connect(func() -> void:
		if lc: lc.call("toggle")
		get_tree().paused = false
		get_tree().reload_current_scene())
	parent.add_child(b)

## KART YÜZÜ SATIRI — SEKİZ BİÇİMİN YEDİSİ ERİŞİLEMEZDİ.
##
## ⚠ `ThemeStore.YUZLER` sekiz kart yüzü tanımlıyor ve `yuz_sec(i)` onu
## kaydediyor — ama `yuz_sec()`/`yuzler()` **hiçbir yerden çağrılmıyordu**
## (ölçüldü 2026-11-22: theme_store.gd dışında sıfır çağrı). `kart_yuzu`
## anahtarı yalnız `apply()` tarafından OKUNUYORDU, hiç YAZILMIYORDU; yani
## oyuncuya her zaman 0 numaralı "Klasik" ulaşıyordu.
##
## Bu kozmetik bir eksik değil: sekizin ÜÇÜ açıkça ERİŞİLEBİLİRLİK kararı
## (`YUZLER` künyesi) — `iri` az gören oyuncu için büyük köşe rakamı,
## `dort_kose` yelpaze hangi yöne açılırsa açılsın okunur indeks,
## `dort_renk` kupa ile karoyu aynı kırmızıda bırakmaz (renk körlüğü).
## Yani yapılmış bir erişilebilirlik özelliği oyuncuya hiç ulaşmıyordu
## (`umuty-uretilen-ama-ulasilmayan-icerik`).
##
## Satır dil satırının desenini izliyor: etiket + döngüsel düğme. Sahne
## yeniden yüklenmiyor; `apply()` kart sanatını anında tazeliyor.
func _kart_yuzu_row(parent: Control, y: float) -> void:
	var ts := get_node_or_null("/root/ThemeStore")
	if ts == null or not ts.has_method("yuzler"):
		return
	var yuzler: Array = ts.call("yuzler")
	if yuzler.is_empty():
		return
	var lb := _label(parent, "KART YÜZÜ", Vector2(0, y), 22, Color("#DCEBD6"))
	lb.position = Vector2(46, y + 14)
	lb.size = Vector2(300, 30)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var b := Button.new()
	var sb := get_node_or_null("/root/SaveBus")
	var i := 0
	if sb != null:
		i = clampi(int(sb.call("get_value", "kart_yuzu", 0)), 0, yuzler.size() - 1)
	b.text = tr(String((yuzler[i] as Dictionary).get("ad", "Klasik")))
	b.position = Vector2(350, y + 6)
	b.size = Vector2(240, 50)
	b.focus_mode = Control.FOCUS_NONE
	_style(b, Color("#FFD98A"))
	b.pressed.connect(func() -> void:
		var j := 0
		if sb != null:
			j = (int(sb.call("get_value", "kart_yuzu", 0)) + 1) % yuzler.size()
		ts.call("yuz_sec", j)
		b.text = tr(String((yuzler[j] as Dictionary).get("ad", "Klasik"))))
	parent.add_child(b)


## Dikey geçiş dokusu — "listenin devamı var" işareti için.
func _dikey_gecis(ust: Color, alt: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, ust)
	g.set_color(1, alt)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0.0, 0.0)
	t.fill_to = Vector2(0.0, 1.0)
	t.width = 8
	t.height = 64
	return t


## Künye metnini satır satır çevirip birleştirir. Boş satır ayraçtır,
## `tr("")` çağrılmaz — boş anahtar sözlükte aranacak bir şey değildir.
func _credits_metni() -> String:
	var out := PackedStringArray()
	for satir in CREDITS_SATIRLARI:
		var t := String(satir)
		out.append("" if t == "" else tr(t))
	return "\n".join(out)


func _show_credits() -> void:
	var lay := Control.new()
	lay.set_anchors_preset(Control.PRESET_FULL_RECT)
	lay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.02, 0.88)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	lay.add_child(dim)
	# ── KÜNYE METNİ PANELDEN TAŞIYORDU — KAYDIRMAYA ALINDI (2026-11-11) ───
	#
	# 620 px panel ve 440 px gövde kutusu vardı; metin 20 puntoda sarılınca
	# ~700 px tutuyor. `Label` kutusundan TAŞARAK çizer: "Bu oyun HİÇBİR
	# kişisel veri toplamaz." satırının üstünden KAPAT düğmesi geçiyor, veri
	# sorumlusu kimliği · e-posta · son iki satır panelin DIŞINDA kalıyordu.
	# Yani MIT atfı ile KVKK aydınlatma metni ekranda eksik gösteriliyordu.
	#
	# Aynı kusur aurora-2048'in künyesinde de bulundu; okey-classic'te ise
	# ekran ZATEN kaydırmalıydı ve künyesinde aynı ders yazılıydı. Bir oyunda
	# öğrenilen şey komşusuna geçmemiş.
	var ph := 900.0
	var p := Panel.new()
	p.size = Vector2(600, ph)
	p.position = Vector2(60, 190)
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.09, 0.13, 0.10, 0.98)
	ps.set_corner_radius_all(24)
	ps.border_color = Color("#FFD98A")
	ps.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", ps)
	lay.add_child(p)
	_label(p, "KÜNYE", Vector2(0, 22), 32, Color("#FFE07A"))
	var body := Label.new()
	# SIRA KRİTİK: autowrap ve punto BOYUTTAN ÖNCE. Autowrap kapalıyken bir
	# `Label`ın en küçük genişliği metnin TEK SATIRLIK genişliğidir ve sonradan
	# autowrap açmak boyutu geri KÜÇÜLTMEZ. (Ölçüldü 2026-08-31, night-hunt
	# Fransızca yükseliş kartı: istenen 268 px, gerçek 346 px.)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.text = _credits_metni()
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# PUNTO ROLDEN GELİR, SAYIDAN DEĞİL: elle yazılan `20`, `kaynak_baglilik`
	# ölçümünde "bağlanmamış tipografi" sayılıyor ve card-royale'in oranını
	# %16,7'den %14,3'e düşürmüştü. `apply_label` yazı tipini, puntoyu ve
	# rengi tek çağrıda role bağlar.
	UiKit.apply_label(body, "caption", Color("#DCEBD6"), _font)
	# Kaydırma çubuğunun payı düşülür ki satırlar çubuğun altına girmesin.
	body.custom_minimum_size = Vector2(516, 0)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var kaydir := ScrollContainer.new()
	kaydir.position = Vector2(30, 86)
	kaydir.size = Vector2(540, ph - 216.0)
	kaydir.custom_minimum_size = kaydir.size
	kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kaydir.add_child(body)
	p.add_child(kaydir)
	# "Devamı var" solması — sert kesim "çizim bozuldu" gibi okunuyor.
	var solma := TextureRect.new()
	solma.texture = _dikey_gecis(Color(0.09, 0.13, 0.10, 0.0),
								 Color(0.09, 0.13, 0.10, 0.98))
	solma.stretch_mode = TextureRect.STRETCH_SCALE
	solma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	solma.position = Vector2(kaydir.position.x, kaydir.position.y + kaydir.size.y - 36.0)
	solma.size = Vector2(kaydir.size.x, 36.0)
	p.add_child(solma)
	_btn(p, "KAPAT", Vector2(180, ph - 96.0), Vector2(240, 58), func() -> void: lay.queue_free())
	add_child(lay)

func _confirm_wipe() -> void:
	var lay := Control.new()
	lay.set_anchors_preset(Control.PRESET_FULL_RECT)
	lay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.02, 0.9)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	lay.add_child(dim)
	var p := Panel.new()
	p.size = Vector2(580, 300)
	p.position = Vector2(70, 480)
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.13, 0.08, 0.08, 0.98)
	ps.set_corner_radius_all(22)
	ps.border_color = Color("#FF8A80")
	ps.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", ps)
	lay.add_child(p)
	_label(p, "TÜM İLERLEME SİLİNSİN Mİ?", Vector2(0, 34), 26, Color("#FF8A80"))
	_label(p, "Rekorlar, kazanımlar ve tema seçimi sıfırlanır.", Vector2(0, 82), 18, Color("#DCEBD6"))
	_btn(p, "VAZGEÇ", Vector2(40, 168), Vector2(230, 62), func() -> void: lay.queue_free())
	_btn(p, "SİL", Vector2(310, 168), Vector2(230, 62), func() -> void:
		Save.wipe()
		lay.queue_free()
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/Main.tscn"), Color("#FF8A80"))
	add_child(lay)

# ---- ortak parçalar ----
func _label(parent: Control, text: String, pos: Vector2, fs: int, col: Color) -> Label:
	var l := Label.new()
	l.text = tr(text)
	l.position = pos
	l.size = Vector2(600, fs + 18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _btn(parent: Control, text: String, pos: Vector2, sz: Vector2, cb: Callable, col := Color("#EAF2E6")) -> void:
	var b := Button.new()
	b.text = tr(text)
	b.position = pos
	b.size = sz
	b.focus_mode = Control.FOCUS_NONE
	_style(b, col)
	b.pressed.connect(cb)
	parent.add_child(b)

func _style(b: Button, col: Color) -> void:
	# ── ÖLÜ OVERRIDE'LAR KALDIRILDI (2026-10-31) ──────────────────────────
	# Burada `font` (= `_font`) ve `font_size` (= `UiKit.PUNTO["label"]` = 26)
	# override'ları vardı. Altta duran `UiKit.apply_button(b, …, _font, 24)`
	# ikisini de yeniden yazıyor, yani `font` aynı değerle geçersizdi ve
	# punto zaten 26 DEĞİL 24 çiziliyordu. İki satır da hiçbir şey
	# yapmıyordu; kaldırmak görsel olarak NÖTRDÜR.
	#
	# ⚠ TUZAK — `font_color` DA ÖLÜ AMA KALDIRILMADI, ÇÜNKÜ GÖRÜNÜR BİR
	# KUSURU İŞARET EDİYOR. `apply_button`ın "secondary" dalı font_color'ı
	# `dugme_ikincil_yazi` (bu oyunda BEYAZ) ile eziyor, yani `col` HİÇ
	# görünmüyor. Bunun bedeli ayarlar panelinde ölçülebilir:
	# `_toggle_row` AÇIK için #8CE0A0 (yeşil), KAPALI için beyaz@0.5
	# geçiriyor — yani SES/TİTREŞİM düğmesinin açık/kapalı renk ayrımı
	# ekranda YOK, ikisi de aynı beyaz. `_lang_row`un #FFD98A altını da öyle.
	# Satırı `apply_button`dan SONRAYA almak kusuru kapatır ama
	# `card-royale__Main__ayarlar.png` referansını değiştirir; görsel karar
	# olduğu için ana döngüye bırakıldı.
	b.add_theme_color_override("font_color", col)
	# KİTE BAĞLANDI — Card Royale beş oyun arasında AYRI BİR DİL konuşuyordu:
	# düz kart-masası yeşili, 1 px çerçeve ve üç durumun tamamı aynı StyleBox
	# (yani basılma karşılığı yok). Kit aynı gövde dokusunu ve dudağı verir.
	#
	# `_vurgu()` seçili temanın masa renginden türer. 2026-10-23'te bu çağrı
	# ETKİSİZDİ ("secondary" dalı `accent`i okumuyordu) ve öyle olduğu buraya
	# yazılmıştı; 2026-10-30'da `ui_kit.gd` düzeltilince işler hâle geldi.
	UiKit.apply_button(b, _vurgu(), "secondary", _font, 24)
