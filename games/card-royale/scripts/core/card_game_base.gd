class_name CardGameBase
extends Node2D
## Shared chrome for non-solitaire card games (War, Video Poker, Baccarat, Crazy Eights…):
## felt background, title, Juice bus, a card layer, HUD helpers, a win banner. Subclasses add
## their own rules + buttons. (Solitaire games use SolitaireView instead.)

var _juice: Juice
var _ui_font: Font
var _card_layer: Node2D
var _bar: CanvasLayer
var _particles: Node2D
# card_node giriş animasyonu (content multiset-diff): clear_cards render sınırıdır; bir kart
# içeriği (suit_rank_faceup) önceki render'da yoksa GERÇEKTEN YENİdir → merkezden "pop" eder.
# Trick sırtları hep aynı imzayı taşır → sayıca eşleşir, sahte animasyon olmaz.
var _cn_sig_prev := {}
var _cn_sig_cur := {}
var _cn_new := 0

## ── ALT ŞERİDİ GERÇEK EKRAN DİBİNE TAŞI ────────────────────────────────────
##
## Oyun görünümleri alt şeridi (durum satırı + düğmeler) 1280'lik TASARIM
## KUTUSUNA göre yerleştiriyordu: `Vector2(260, alt_y(1104))` gibi. Gerdirme
## `canvas_items` + `expand` olduğu için 18.5:9 bir telefonda görüntü alanı
## ~1480 TASARIM BİRİMİ olur ve şerit ekranın %84'ünde asılı kalıyordu.
##
## ÖLÇÜLDÜ (blackjack, 1080×2220): düğme şeridinin altı %84,2 → düzeltmeyle
## %97,7; solitaire oyunlarındaki %98,2 ile aynı hizaya geldi. Aynı uygulamanın
## kendi oyunları arasındaki tutarsızlık böylece kapandı.
##
## `36 DOSYADA` aynı sabitler vardı. Tek tek kaydırmak yerine ortak yardımcı:
## sadece ALT öğelere uygulanır — ekranın ortasındaki durum yazıları
## (ör. blackjack `_info`, y=470) YERİNDE KALMALI, onlara dokunulmaz.
##
## Tasarım kutusundan kısa bir ekranda kayma sıfırdır: 16:9'da davranış AYNEN
## korunur.
func alt_y(y: float) -> float:
	return y + maxf(0.0, get_viewport().get_visible_rect().size.y - 1280.0)


func _chrome(title: String) -> void:
	_ui_font = _weighted("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf", 640)
	var r := ColorRect.new()
	# ── ZEMİN TASARIM KUTUSUNA DEĞİL EKRANA GÖRE ───────────────────────────
	# (720, 1280) TASARIM KUTUSUDUR. Gerdirme `canvas_items` + `expand`
	# olduğu için 18.5:9 telefonda görüntü alanı ~1480 tasarım birimi olur ve
	# ALTTAKİ FARK HİÇ BOYANMAZ. Cihazda CCG ekranında koyu bir bant olarak
	# görüldü; `hub.gd::_build_bg` ve `solitaire_view` HUD'uyla aynı kök.
	# Bu taban 40'tan fazla kart oyununun ortak çerçevesi, yani tek düzeltme
	# hepsini kapsar.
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
	var t := Label.new()
	# BAŞLIK ÇEVRİLİR: `game_title()` sabit Türkçe döndürüyor ve buraya doğrudan
	# yazılıyordu. Türkçe karakter içermeyen başlıklarda (SPIDER, HEARTS) fark
	# edilmiyordu; "KLONDİKE" gibi olanlar İngilizce modda sızıyordu.
	t.text = tr(title)
	t.position = Vector2(0, 34)
	t.size = Vector2(720, 56)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", UiKit.PUNTO["panel_title"])
	t.add_theme_color_override("font_color", Color("#F7EFD8"))
	add_child(t)
	_card_layer = Node2D.new()
	add_child(_card_layer)
	_juice = Juice.new()
	add_child(_juice)
	_particles = Node2D.new()                 # konfeti/burst katmanı (kartların üstünde)
	_particles.z_index = 1500
	add_child(_particles)
	_juice.particle_parent = _particles
	_bar = CanvasLayer.new()
	_bar.layer = 5
	add_child(_bar)
	# every game gets a Menu button back to the hub
	button("‹ ANA MENÜ", Vector2(260, alt_y(1196)), Vector2(200, 62), func(): get_tree().change_scene_to_file("res://scenes/Main.tscn"))
	# ORTAK KABUK: ⚙ duraklat + ayarlar + krediler; aile müziğini de başlatır.
	# Anahtar SAHNE ADINDAN gelir (ASCII). Başlıktan türetmek TÜRKÇE TUZAĞInа düşüyordu:
	# "KLONDİKE".to_lower() = "klondi̇ke" (i + birleşen nokta) ≠ "klondike" → aile eşleşmiyor,
	# her oyun varsayılan "casual" müziği alıyordu.
	RoyaleShell.attach(self, scene_file_path.get_file().get_basename().to_lower())

## Draw a card node at pos on the card layer; returns it (caller owns clearing the layer).
## Bu render'da GERÇEKTEN YENİ (önceki render'da olmayan) kartlar merkezden "pop" eder.
func card_node(card: PlayingCard, pos: Vector2, w: float, h: float) -> CardArt:
	var a := CardArt.new()
	a.size = Vector2(w, h)
	a.position = pos
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.set_card(card)
	_card_layer.add_child(a)
	var sig := "%d_%d_%d" % [card.suit, card.rank, int(card.face_up)]
	_cn_sig_cur[sig] = int(_cn_sig_cur.get(sig, 0)) + 1
	if int(_cn_sig_prev.get(sig, 0)) > 0:
		_cn_sig_prev[sig] -= 1        # kalıcı kart → olduğu gibi
	else:
		_pop_in(a)                    # yeni kart → merkezden belir
	return a

## Yeni kartı merkezden belirtir: hafif ölçek + fade, kademeli. pivot_offset ile ortadan ölçeklenir.
## Eşzamanlı pop (stagger YOK): _render çizim sırası sırtları öne/eli sona koyduğu için
## kademeli cascade hissi ters çevirir; birlikte-belirme hem temiz hem oynanan tek kartta doğru.
func _pop_in(a: CardArt) -> void:
	_cn_new += 1
	a.pivot_offset = a.size * 0.5
	a.scale = Vector2(0.82, 0.82)
	a.modulate.a = 0.0
	var tw := a.create_tween()
	tw.set_parallel(true)
	tw.tween_property(a, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
	tw.tween_property(a, "modulate:a", 1.0, Hareket.sure("belirme")) \
		.set_trans(Hareket.gecis("belirme")).set_ease(Hareket.yumusama("belirme"))

func clear_cards() -> void:
	_cn_sig_prev = _cn_sig_cur
	_cn_sig_cur = {}
	_cn_new = 0
	for n in _card_layer.get_children():
		n.queue_free()

## QA — FİGÜR–ZEMİN SONDASI BAĞLANTISI.
##
## Sonda "oyuncunun bakması gereken şey" ile "arkasındaki yüzey" arasındaki
## kontrastı ölçer. Hangi düğümün kahraman olduğunu oyundan başkası bilemez:
## kart oyununda kahraman KARTLARDIR. Çuha, başlık, durum satırı, düğmeler ve
## HUD dışarıda kalır — onlar zemindir, zaten kıyaslamanın öbür tarafıdır.
##
## KANCA TABANDA: bu dosya kırk küsur kart oyununun ortak çerçevesi, yani tek
## kanca hepsini bağlar. Oyun başına kopyalamak bu depodaki en pahalı kusur
## sınıfını (kopyalanmış kod, biri güncellenir öteki unutulur) davet ederdi.
func qa_figure_nodes() -> Array:
	var out: Array = []
	if _card_layer == null:
		return out
	for n in _card_layer.get_children():
		if is_instance_valid(n) and n is CardArt:
			out.append(n)
	return out

func label(parent: Node, text: String, pos: Vector2, sz: Vector2, fsize := 28, col := Color("#EAF2E6")) -> Label:
	var l := Label.new()
	l.text = tr(text)   # YERELLEŞTİRME: taban yardımcıda — 48 oyun tek noktadan çevrilir
	l.position = pos
	l.size = sz
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

## Dokunma hedefi tabanı: Material 48dp / iOS HIG 44pt.
## 720 px taban genişlik ≈ 393 dp cihaz genişliğine eşlenir → 1 dp ≈ 1.832 px,
## yani 48 dp ≈ 88 px. Çağrı yerlerinin çoğu 74 px yükseklik veriyordu = 40 dp (ÖLÇÜLDÜ,
## tools/qa/standards.py) — parmakla ıskalanan düğme demek.
const TOUCH_MIN_PX := 88.0

## Görünümü DEĞİŞTİRMEDEN dokunma alanını büyütür.
## Nasıl: Control dikdörtgeni TOUCH_MIN_PX'e çıkarılır (tıklama alanı = dikdörtgen),
## StyleBox'a NEGATİF expand_margin verilir → çizilen kutu eski boyutunda kalır.
## Neden konumları büyütmek yerine bu: ~45 çağrı yeri elle koordinat veriyor; boyut
## büyütmek tüm düzenleri kaydırır ve 49 sahnenin görsel referansını bozardı.
func _grow_touch(b: Button, st: StyleBoxFlat, sz: Vector2) -> void:
	var pad_y := maxf(0.0, (TOUCH_MIN_PX - sz.y) * 0.5)
	var pad_x := maxf(0.0, (TOUCH_MIN_PX - sz.x) * 0.5)
	if pad_x <= 0.0 and pad_y <= 0.0:
		return
	b.position -= Vector2(pad_x, pad_y)
	b.size = sz + Vector2(pad_x, pad_y) * 2.0
	st.expand_margin_top = -pad_y
	st.expand_margin_bottom = -pad_y
	st.expand_margin_left = -pad_x
	st.expand_margin_right = -pad_x

## ── DÜĞME METNİ SABİT GENİŞLİĞE SIĞDIRILIR ─────────────────────────────────
##
## ÖLÇÜLEN KUSUR (tests/dil_tasma.gd): 63 düğme × 5 dil taranınca **40 taşma**
## çıktı — fr 15, es 12, de 8, en 4, tr 1. Düğmeler SABİT genişlikle kuruluyor
## ama Godot düğmesi metin sığmazsa KENDİLİĞİNDEN genişler; yani `Vector2(180,74)`
## bir garanti değil, yalnız bir dilek. Uzun çeviriler (fr "SE COUCHER",
## de "STAPEL NEHMEN") komşu düğmeye taşıyordu.
##
## Yerleşim sabit kalsın diye METİN küçülür: punto 26'dan 15'e kadar iner.
## Kısaltma ya da "..." YOK — düğmenin ne yaptığı okunmalı.
static func sigdir_punto(f: Font, metin: String, en: float, baslangic := 26) -> int:
	if f == null:
		return baslangic
	var ic: float = maxf(en - 44.0, 24.0)     # iki yandaki biçem dolgusu
	var p := baslangic
	while p > 15:
		if f.get_string_size(metin, HORIZONTAL_ALIGNMENT_CENTER, -1.0, p).x <= ic:
			return p
		p -= 1
	return 15


func button(text: String, pos: Vector2, sz: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = tr(text)
	b.position = pos
	b.size = sz
	var _p := sigdir_punto(_ui_font, b.text, sz.x)
	# ── ÖLÜ OVERRIDE'LAR KALDIRILDI (2026-10-31) ──────────────────────────
	# Burada `font` ve `font_size` override'ları vardı; aşağıdaki
	# `UiKit.apply_button(..., _ui_font, _p)` ÇAĞRISI AYNI iki değeri aynı
	# yuvalara yeniden yazıyor, yani bu iki satır hiçbir şey yapmıyordu
	# (son yazan kazanır). Kaldırmak GÖRSEL OLARAK NÖTRDÜR — çizilen değer
	# iki hâlde de `_ui_font` + `_p`. Ölçüm: `tools/qa/tema.py card-royale`.
	#
	# ⚠ TUZAK — `font_color` DA ÖLÜ AMA KALDIRILMADI.
	# Burada `font_color = #EAF2E6` yazılıydı; `apply_button`ın "secondary"
	# dalı onu `dugme_ikincil_yazi` rolüyle (bu oyunda notr.k100 = BEYAZ)
	# eziyor. Yani bu oyunun 27 kart oyununun ortak düğme yazısı, kodun
	# söylediği kırık-beyaz değil DÜZ BEYAZ çiziliyor. Satırı silmek niyeti
	# de silerdi, `apply_button`dan SONRAYA almak ise görsel değişikliktir
	# (ekranlara bakılarak onaylanmalı) — karar ana döngüye bırakıldı.
	b.add_theme_color_override("font_color", Color("#EAF2E6"))
	# KİTE BAĞLANDI — 27 kart oyununun ortak düğme çubuğu. Üç durum da aynı StyleBox'tı;
	# dokunma hedefi büyütmesi StyleBox marjıyla yapılıyordu, kit dokulu StyleBox
	# kullandığı için büyütme düğmenin kendi minimum boyutundan yapılır.
	var pad := Vector2(maxf(0.0, (UiKit.TOUCH_MIN - sz.x) * 0.5),
					   maxf(0.0, (UiKit.TOUCH_MIN - sz.y) * 0.5))
	if pad.x > 0.0 or pad.y > 0.0:
		b.position -= pad
		b.custom_minimum_size = sz + pad * 2.0
	# VURGU TEMADAN. 2026-10-23'te bu satır bir kez temaya bağlanıp GERİ
	# ALINMIŞTI: `UiKit.apply_button`ın "secondary" dalı o tarihte `accent`
	# parametresini hiç okumuyordu, yani buraya tema rengi geçirmek sessizce
	# hiçbir şey yapıyordu. 2026-10-30'da `ui_kit.gd` düzeltildi (gövdenin
	# TONU aksandan, parlaklığı paletten) ve satır artık işliyor.
	UiKit.apply_button(b, Color(String(ThemeStore.current().get("felt_top",
		"#175030"))).lightened(0.22), "secondary", _ui_font, _p)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.3))
	b.focus_mode = Control.FOCUS_NONE
	# KRİTİK: geri-arama BAĞLANMALI. Bu satır eksikti → `cb` yalnız imzada duran ölü parametreydi
	# ve CardGameBase'i kullanan 27 oyunun TÜM butonları (oyun aksiyonları + ortak "‹ ANA MENÜ")
	# tıklamaya cevap vermiyordu. Oyunlar görsel olarak sağlam, mantık testleri de yeşildi
	# (testler end_turn()'ü DOĞRUDAN çağırıyor) — hata yalnız gerçek tıklamayla ortaya çıktı.
	# Kardeş yardımcı solitaire_view.gd:479 bu satırı zaten içeriyordu (solitaire bu yüzden sağlamdı).
	if cb.is_valid():
		b.pressed.connect(cb)
	_bar.add_child(b)
	return b

## Kutlama: banner + konfeti burst yağmuru. Kazanma/el-sonu gibi olumlu anlar için.
## ── KAYIP REKLAMI — ORTAK YARDIMCI ──────────────────────────────────────────
##
## 48 oyunun yalnız DÖRDÜNDE gerçek kaybetme durumu var: holdem, euchre,
## blackjack, king. Kalan 44'ü solitaire/bulmaca — orada "kaybetmek" yok,
## yalnız bitirememek var ve oyuncu istediği kadar deneyebiliyor. Bitirememeye
## reklam koymak, kullanıcının "kaybedince" kuralına da aykırı olurdu.
##
## Bu yüzden 48 sahneye tek tek dokunulmadı; dört oyun bu tek satırı çağırıyor.
## Sıklık sınırı ve reklamsız-sürüm kontrolü `AdBus` içinde.
func reklam_kayip() -> void:
	var yol := "res://addons/umuty_engine/scripts/ad_bus.gd"
	if not ResourceLoader.exists(yol):
		return
	if _ad_bus == null:
		_ad_bus = load(yol).new()
		add_child(_ad_bus)
	_ad_bus.kayip_oldu(self)

var _ad_bus: Node


func celebrate(text: String, col := Color("#FFE07A")) -> void:
	var cols := [Color("#FFD98A"), CardArt.RED, Color("#57E3D8"), Color("#8CE0A0")]
	for i in 4:
		_juice.burst(Vector2(150 + i * 140, 470), cols[i], 26)
	banner(text, col)

func banner(text: String, col := Color("#FFE07A")) -> void:
	_juice.play("win", 1.0)
	var l := Label.new()
	l.text = tr(text)
	l.size = Vector2(720, 120)
	l.position = Vector2(0, 560)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.pivot_offset = Vector2(360, 60)
	l.add_theme_font_size_override("font_size", 78)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	l.add_theme_constant_override("shadow_offset_y", 4)
	add_child(l)
	l.scale = Vector2(0.4, 0.4)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2(1.1, 1.1), Hareket.sure("vurgu")) \
		.set_trans(Hareket.gecis("vurgu")).set_ease(Hareket.yumusama("vurgu"))
	tw.tween_property(l, "scale", Vector2.ONE, Hareket.sure("toparlanma")) \
		.set_trans(Hareket.gecis("toparlanma")).set_ease(Hareket.yumusama("toparlanma"))

func _weighted(path: String, wght: int) -> Font:
	if not ResourceLoader.exists(path):
		return null
	var fv := FontVariation.new()
	fv.base_font = load(path)
	fv.variation_opentype = {0x77676874: float(wght)}
	return fv
