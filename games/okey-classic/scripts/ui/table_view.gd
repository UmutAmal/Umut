class_name OkeyTableView
extends Control

## YÜZ PROJE AYARINDAN: `project.godot` → `gui/theme/custom_font`
## zaten `Bitter-SemiBold.ttf` veriyor ve bu dosyalar AYNI yüzü
## elle yeniden uyguluyordu (15 çağrı). Depoda 85 böyle çağrı vardı;
## night-hunt proje yüzünü tanımladığı için sayısı SIFIR — kanıt oydu.
## Kaldırma piksel-nötr olmalı; `visual.py --only okey` ile doğrulanır.
## MASA GÖRÜNÜMÜ — 4 oyunculu okey masası.
##
## YERLEŞİM KARARI (yatay 1280×720):
##   alt    : oyuncunun ISTAKASI — iki sıra, gerçek okey ıstakası gibi
##   sol/üst/sağ : rakipler — yalnız taş SAYISI ve sırt; elleri görünmez
##   orta   : yığın + GÖSTERGE + her oyuncunun attıkları (kendi tarafında)
##
## NEDEN İKİ SIRA: gerçek okey ıstakası iki katlıdır ve oyuncu perlerini üst sıraya,
## adayları alt sıraya dizer. Tek sıra yapmak 15 taşı ekrana sığdırır ama oyuncunun
## en çok yaptığı şeyi — taşları GRUPLAYARAK düşünmeyi — imkânsızlaştırır.

signal tile_clicked(index: int)
signal discard_clicked()
signal tiles_reordered(from_index: int, to_index: int)
## 101 EYLEMLERİ — düğmeler ÇİZİLİ AMA BAĞLI DEĞİLDİ; basınca hiçbir şey olmuyordu.
## Çizilmiş ama işlemeyen düğme, eksik düğmeden kötüdür: oyuncu bozuk sanır.
signal action(kind: String)

const RACK_COLS := 8          # üst sıra 8, alt sıra 7 → 15 taş

var game: OkeyGame
var table_skin: Dictionary = {}
var tile_skin: Dictionary = {}
var seat := 0                 # insan oyuncunun koltuğu
## RAKİP ADLARI — koltuk indeksiyle. Boşsa "Bot %d"ye düşülür.
## `data/content/botlar.json` 24 bot ADIYLA ve KİŞİLİK ETİKETİYLE doluydu ama
## masada koltuk numarası yazıyordu: içerik vardı, ekrana ulaşmıyordu.
var rakip_adlari: Array = []
var _font: Font
var _rack: Control
var _views: Array = []
var _selected := -1
## SÜRÜKLEME DURUMU — okeyde oyuncu taşlarını SÜREKLİ yeniden dizer; per adaylarını
## yan yana getirmek oyunun düşünme biçimidir. Sürükleme olmadan ıstaka donuk kalır.
var _drag_from := -1
var _drag_pos := Vector2.ZERO
var _drag_view: TileView
var _slot_rects: Array = []
var _bale_spots: Array = []
## Sıradaki oyuncunun kalan süresi (0..1) — levhadaki yeşil çubuk bunu gösterir.
var turn_progress := 1.0

func setup(g: OkeyGame, tbl: Dictionary, tls: Dictionary, font: Font = null) -> void:
	game = g
	table_skin = tbl
	tile_skin = tls
	_font = font
	# BOYUT AÇIKÇA VERİLİR: çapa (`PRESET_FULL_RECT`) bir sonraki düzen turunda
	# uygulanır, ama `refresh()` HEMEN çalışıp `size`ı okuyor. İlk sürümde size
	# (0,0) olduğu için tüm masa köşeye çöktü. Görünüm katmanı düzen turuna
	# güvenmemeli — kendi ölçüsünü viewport'tan alır.
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	custom_minimum_size = size
	if _rack == null:
		_rack = Control.new()
		_rack.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_rack)
	refresh()

## Masa lambasının radyal dokusu — bir kez kurulur (künyesi `_draw`de).
var _lamba: GradientTexture2D = null
## Soğuk kenar dolgusu — masanın kendi vurgu renginden (künyesi `_draw`de).
var _kenar_isik: GradientTexture2D = null

func _draw() -> void:
	# İLK SÜRÜM DÜZ RENKTİ ve kullanıcı reddetti. Gerçek okey masasının inandırıcılığı
	# üç katmandan gelir: cilalı AHŞAP kenar, dokuma ÇUHA ve aradaki ALTIN bant.
	var felt := Color(String(table_skin.get("felt", "#1E6B45")))
	var rail := Color(String(table_skin.get("rail", "#0E3A26")))
	var accent := Color(String(table_skin.get("accent", "#FFD166")))

	# 1) AHŞAP KENAR — damarlı, cilalı
	draw_texture_rect(OkeyTex.wood(rail.lightened(0.22)),
					  Rect2(Vector2.ZERO, size), true)
	# kenarda hafif vinyet: ahşap köşelerde koyulaşır
	for i in 5:
		var t := float(i) / 5.0
		draw_rect(Rect2(Vector2(t * 5.0, t * 5.0), size - Vector2(t * 10.0, t * 10.0)),
				  Color(0, 0, 0, 0.05), false, 6.0)

	# 2) ALTIN BANT — ahşapla çuhayı ayıran ince şerit
	var inner := Rect2(Vector2(30, 30), size - Vector2(60, 60))
	draw_rect(inner.grow(4.0), accent.darkened(0.35), true)
	draw_rect(inner.grow(2.0), accent, false, 2.0)

	# 3) ÇUHA — dokuma dokusu
	# DAMASK DESEN: referans uygulamalarda çuha düz değil, tekrar eden eşkenar
	# dörtgen desenli. Düz yeşil ile aralarındaki en belirgin görsel fark buydu.
	draw_texture_rect(OkeyTex.damask(felt), inner, true)
	# ── MASANIN ÜSTÜNDEKİ LAMBA — ÖLÇÜMLE GÜÇLENDİRİLDİ (2026-11-11) ──────
	#
	# Eski hâl: 10 daire × alfa 0,010 (toplam ≈ %9,6 merkezde). Koyu kiraz
	# çuhanın parlaklığı 0,085; %9,6 beyaz onu ancak 0,17'ye taşıyor, yani
	# GÖLGE bandında bırakıyor.
	#
	# ÖLÇÜLDÜ (tools/qa/polish.py · docs/qa/baselines/okey-classic__main):
	# `ton_araligi` 0,258 ve zayıf bant ORTA tonlar — pay 0,090, hedef 0,35.
	# Karede ya koyu çuha var ya parlak taş, arası YOK. Ticari masa oyunu
	# karelerini "ucuz" olandan ayıran şey tam bu ara banttır.
	#
	# Daire yığını yerine TEK radyal gradyan: hem yumuşak (10 kademe yerine
	# sürekli geçiş) hem ELİPTİK (masa geniş, ışık havuzu da geniş olmalı).
	# Alfa 0,26 merkezde; çuha 0,085 → ~0,31, yani orta bandın içinde.
	#
	# ⚠ BU KONTRASTA KARŞI ÇALIŞIR: çuha açıldıkça üstündeki BEYAZ taşların
	# figür-zemin farkı azalır. `figureground.py` okey'i ölçüyor; değeri
	# değiştirmeden önce onu koştur.
	if _lamba == null:
		var lg := Gradient.new()
		lg.set_color(0, Color(1.0, 0.96, 0.90, 0.26))
		lg.set_color(1, Color(1.0, 0.96, 0.90, 0.0))
		_lamba = GradientTexture2D.new()
		_lamba.gradient = lg
		_lamba.fill = GradientTexture2D.FILL_RADIAL
		_lamba.fill_from = Vector2(0.5, 0.5)
		_lamba.fill_to = Vector2(1.0, 0.5)
		_lamba.width = 192
		_lamba.height = 192
	draw_texture_rect(_lamba, inner, false)

	# ── SICAK ANAHTAR IŞIK + SOĞUK KENAR DOLGUSU ──────────────────────────
	#
	# Lamba tek başına koyulduğunda `polish.py` `renk_odagi` 2 → 1'e düştü:
	# aydınlanan çuha tek bir sıcak aile hâline geliyor ve ölçüt "tek ton →
	# sahne cansız" diyor. Fotoğrafçılığın standart cevabı iki ışıktır:
	# SICAK anahtar (yukarıdaki lamba) + SOĞUK dolgu (kenarlardan gelen oda
	# ışığı). Soğuk ton uydurulmuyor — masanın KENDİ vurgu rengi kullanılıyor
	# (`table_skin.accent`), yani her masa derisinde kendi ikinci tonu olur.
	#
	# Alfa düşük (0,07) ve YALNIZ kenarda: çuhanın ortasını soğutursa
	# lambanın etkisini yer. Kenar zaten koyu; hafif bir renk eğilimi
	# ekleniyor, parlaklık neredeyse değişmiyor.
	if _kenar_isik == null:
		var kg := Gradient.new()
		kg.set_color(0, Color(accent.r, accent.g, accent.b, 0.0))
		kg.set_color(1, Color(accent.r, accent.g, accent.b, 0.07))
		_kenar_isik = GradientTexture2D.new()
		_kenar_isik.gradient = kg
		_kenar_isik.fill = GradientTexture2D.FILL_RADIAL
		_kenar_isik.fill_from = Vector2(0.5, 0.5)
		_kenar_isik.fill_to = Vector2(1.0, 0.5)
		_kenar_isik.width = 192
		_kenar_isik.height = 192
	draw_texture_rect(_kenar_isik, inner, false)

	# çuhanın kenarında iç gölge — çuha ahşabın İÇİNE gömülü görünsün
	for i in 6:
		var g := float(i)
		draw_rect(Rect2(inner.position + Vector2(g, g), inner.size - Vector2(g * 2.0, g * 2.0)),
				  Color(0, 0, 0, 0.055), false, 1.5)


func refresh() -> void:
	if game == null:
		return
	for v in _views:
		(v as Node).queue_free()
	_views.clear()
	_slot_rects.clear()
	_plates.clear()
	var hand: Array = game.hands[seat]
	# ISTAKA KONUMU: alt kenardan 56 px boşluk. İlk sürümde 34 px verdim ve alt sıra
	# ekran kenarına yapışıyordu — telefonlarda gezinme çubuğu orayı yiyor.
	var start := Vector2(size.x * 0.5 - float(RACK_COLS) * (TileView.W + 6.0) * 0.5,
						 size.y - TileView.H * 2.0 - 66.0)
	_draw_rack_frame(start)
	for i in hand.size():
		var tv := TileView.new()
		tv.setup(hand[i], tile_skin, game.indicator, _font)
		var row: int = 0 if i < RACK_COLS else 1
		var col: int = i if row == 0 else i - RACK_COLS
		tv.position = start + Vector2(float(col) * (TileView.W + 6.0),
									  float(row) * (TileView.H + 8.0))
		if i == _selected:
			tv.selected = true
			tv.position.y -= 10.0          # SEÇİLİ TAŞ YUKARI KALKAR — dokunma geri bildirimi
		tv.mouse_filter = Control.MOUSE_FILTER_STOP
		var idx := i
		_slot_rects.append(Rect2(tv.position, Vector2(TileView.W, TileView.H)))
		tv.gui_input.connect(func(e: InputEvent) -> void: _on_tile_input(e, idx, tv))
		add_child(tv)
		_views.append(tv)
	# MASA ALANI açılışı olan HER varyantta çizilir (101 · 51 · 151 · Çift 101 ·
	# Masa · 500). Sabit "yalnız 101" koşulu altı varyantın masasını görünmez
	# yapardı: perler açılır ama oyuncu göremezdi.
	if game.acilis_var():
		_draw_meld_area()
	_draw_center()
	_draw_seats()
	_draw_actions()
	_draw_self_timer()
	queue_redraw()

## Orta alan: yığın destesi, gösterge kaidesi, atılan taş yığınları.
##
## İLK SÜRÜM ÇOK ÇIPLAKTI: ortada tek bir gösterge taşı ve bir yazı vardı. Gerçek
## okey masasının ortası CANLIDIR — kapalı taş destesi durur, her oyuncunun attıkları
## kendi tarafında birikir, gösterge destenin üstünde durur. Bu üçü olmadan masa
## "oyun oynanan bir yer" gibi görünmez.
func _draw_center() -> void:
	var c := size * 0.5
	_draw_stock(c)
	_draw_indicator(c)
	_draw_discards(c)

## YIĞIN — kompakt kapalı deste.
##
## ARA SÜRÜMDE 5'ERLİ BALYALAR ÇİZDİM (fiziksel okeyde taşlar öyle dizilir). Ama
## kullanıcının gönderdiği GERÇEK UYGULAMA ekranlarında masanın ortası balyalarla
## dolu değil: küçük bir kapalı deste ve atılan taşlar var. Dijital masada balya
## sırası yeri boşuna yiyor ve oyuncuya hiçbir karar bilgisi vermiyor.
func _draw_stock(c: Vector2) -> void:
	var n: int = game.stock.size()
	if n <= 0:
		return
	var at := c + Vector2(-140.0, -30.0)
	var layers: int = clampi(int(ceil(float(n) / 8.0)), 1, 7)
	for i in layers:
		var tv := TileView.new()
		tv.setup(null, tile_skin, game.indicator, _font)
		tv.face_up = false
		tv.scale = Vector2(0.86, 0.86)
		tv.position = at + Vector2(float(i) * 1.1, float(-i) * 2.8)
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tv)
		_views.append(tv)
	var l := Label.new()
	l.text = "%d" % n
	l.size = Vector2(TileView.W * 0.86, 22.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = at + Vector2(0.0, TileView.H * 0.86 + 6.0)
	l.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
	l.add_theme_color_override("font_color", Color(1, 1, 1, 0.86))
	add_child(l)
	_views.append(l)

## GÖSTERGE — destenin yanında, açık.
func _draw_indicator(c: Vector2) -> void:
	if game.indicator == null:
		return
	var at := c + Vector2(-56.0, -30.0)
	# ── KAİDE BAĞLANDI (2026-10-23) ───────────────────────────────────────
	# `_draw_center`'ın künyesi orta alanı "yığın destesi, GÖSTERGE KAİDESİ,
	# atılan taş yığınları" diye tarif ediyor ve `IndicatorStand` (altın
	# çerçeveli sehpa) tam bunun için yazılmış — ama hiçbir yerden
	# çağrılmıyordu. Gösterge taşı destenin yanında, sıradan bir taş gibi
	# duruyordu; oysa okeyi BELİRLEYEN bilgi odur ve vurgulu durması gerekir.
	# Kaide taşın ALTINA (z-sırasında önce) eklenir ve her kenardan 7 px
	# taşar, böylece taşın kendi çerçevesiyle yarışmaz.
	var pad := 7.0
	var stand := IndicatorStand.new()
	stand.accent = String(table_skin.get("accent", "#FFD166"))
	stand.size = Vector2(TileView.W, TileView.H) * 0.86 + Vector2(pad, pad) * 2.0
	stand.position = at - Vector2(pad, pad)
	stand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stand)
	_views.append(stand)
	var iv := TileView.new()
	iv.setup(game.indicator, tile_skin, game.indicator, _font)
	iv.scale = Vector2(0.86, 0.86)
	iv.position = at
	iv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(iv)
	_views.append(iv)
	var lab := Label.new()
	lab.text = tr("GÖSTERGE")
	# Etiket KAİDENİN ÜSTÜNDE durmalı: kaide `at`ten `pad` kadar yukarı taşıyor
	# ve eski -24 konumu çerçevenin üst kenarını yazının ortasından geçiriyordu
	# (kareye bakınca görüldü). Kaide yüksekliği kadar daha yukarı alınır.
	lab.position = at + Vector2(-8.0, -24.0 - pad - 6.0)
	lab.add_theme_font_size_override("font_size", 14)
	lab.add_theme_color_override("font_color", Color(String(table_skin.get("accent", "#FFD166"))))
	add_child(lab)
	_views.append(lab)

## ATILAN TAŞLAR — her oyuncunun KENDİ YANINDA.
##
## REFERANSTAN: gerçek uygulamalarda atılan taş, atan oyuncunun levhasının hemen
## yanında durur — sol rakibinki solda, karşıdakininki üstte. Ortada toplamak
## "kim attı" bilgisini yok eder; oysa okeyde YALNIZ SOLDAKİNİN attığı alınabilir,
## yani kimin attığı kuralın kendisidir.
func _draw_discards(c: Vector2) -> void:
	var spots := [
		Vector2(size.x * 0.5 + 320.0, size.y - 190.0),   # sen — ıstakanın sağı
		Vector2(178.0, size.y * 0.46),                   # sol rakip — levhasının sağı
		Vector2(size.x * 0.5 + 190.0, 92.0),             # karşı — levhasının sağı
		Vector2(size.x - 178.0, size.y * 0.46)]          # sağ rakip — levhasının solu
	for p in 4:
		var d: Array = game.discards[p]
		if d.is_empty():
			continue
		var rel: int = (p - seat + 4) % 4
		var at: Vector2 = spots[rel] - Vector2(TileView.W, TileView.H) * 0.5
		# ── YIĞIN DERİNLİĞİ OKUNUR OLMALI ───────────────────────────────
		#
		# ÖLÇÜLEN KUSUR (2026-10-01): yığın ZATEN çiziliyordu ama katman
		# başına kayma 2,0 px idi. Taş 56 px genişken 4 katman toplam 8 px
		# kayıyor — ekranda ince bir kenar, yığın olarak okunmuyor. Oyun
		# ortasındaki kareye bakıp "atık yığını çizilmiyor" sandım; çiziliyordu,
		# GÖRÜNMÜYORDU.
		#
		# Derinlik bu oyunda BİLGİDİR: atık yığını `bot.gd`in kendi deyimiyle
		# "okeyin gerçek kanıt tahtası". Kimin kaç taş attığı, yığının ne kadar
		# ilerlediği oyuncunun okuması gereken şey. 4'lük tavan da bunu
		# köreltiyordu: 6 atık ile 20 atık aynı görünüyordu.
		var depth: int = mini(d.size() - 1, 8)
		for i in depth:
			var bg := TileView.new()
			bg.setup(null, tile_skin, game.indicator, _font)
			bg.face_up = false
			bg.position = at + Vector2(float(i) * 5.0, float(i) * -3.0)
			bg.modulate = Color(1, 1, 1, 0.7)
			bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(bg)
			_views.append(bg)
		var dv := TileView.new()
		dv.setup(d[-1], tile_skin, game.indicator, _font)
		dv.position = at + Vector2(float(depth) * 5.0, float(depth) * -3.0)
		dv.mouse_filter = Control.MOUSE_FILTER_STOP
		if rel == 1:
			var ring := PickRing.new()
			ring.position = dv.position - Vector2(7.0, 7.0)
			ring.size = Vector2(TileView.W + 14.0, TileView.H + 14.0)
			ring.accent = String(table_skin.get("accent", "#FFD166"))
			ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(ring)
			_views.append(ring)
			dv.gui_input.connect(func(e: InputEvent) -> void:
				if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
					discard_clicked.emit())
		add_child(dv)
		_views.append(dv)

## ISTAKA GÖVDESİ — taşların üstünde durduğu ahşap çıta.
##
## NEDEN: taşlar boşlukta duruyordu; gerçek okeyde taşlar bir ıstakanın üstündedir
## ve o çıta hem görsel bir çapa hem de "burası SENİN alanın" sınırıdır.
func _draw_rack_frame(start: Vector2) -> void:
	var w: float = float(RACK_COLS) * (TileView.W + 6.0) + 18.0
	var h: float = TileView.H * 2.0 + 26.0
	# ISTAKA AHŞAP: düz renk çıta plastik gibi duruyordu. Damarlı doku + üstte
	# ışık alan pah + altta gölge → taşların üstünde durduğu gerçek bir çıta.
	var f := RackFrame.new()
	f.position = start - Vector2(11.0, 12.0)
	f.size = Vector2(w + 4.0, h + 4.0)
	f.tone = String(table_skin.get("rail", "#0E3A26"))
	f.accent = String(table_skin.get("accent", "#FFD166"))
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(f)
	move_child(f, 0)
	_views.append(f)

## RAKİP KOLTUKLARI — el sayısı, sıra göstergesi ve ad.
##
## Rakiplerin TAŞLARI gösterilmez (hile olur) ama KAÇ TAŞI olduğu gösterilir:
## okeyde rakibin taş sayısı en önemli bilgidir — azalıyorsa bitirmek üzeredir.
## OYUNCU LEVHALARI — referanstaki yapı.
##
## İLK SÜRÜMDE RAKİPLERE ISTAKA ÇİZDİM. Kullanıcı gerçek uygulama ekran görüntüleri
## gönderince yapı ortaya çıktı: rakipler ıstaka değil, FOTOĞRAFLI İSİM LEVHASI
## olarak durur (avatar + ad + süre çubuğu + puan) ve sırası gelen yeşil parlar.
## Istaka çizmek masayı doldurdu ama taş sayısı dışında bilgi vermiyordu; levha
## dört bilgi birden taşır ve referansa uyar.
func _draw_seats() -> void:
	var tones := ["#C0392E", "#2E6BC0", "#7A4FB0"]
	var places := [
		[Vector2(64.0, size.y * 0.46), PlayerPlate.Side.LEFT],
		[Vector2(size.x * 0.5, 74.0), PlayerPlate.Side.TOP],
		[Vector2(size.x - 64.0, size.y * 0.46), PlayerPlate.Side.RIGHT]]
	for i in 3:
		var p: int = (seat + i + 1) % 4
		var aktif: bool = (game.turn == p and game.phase != OkeyGame.Phase.FINISHED)
		var pl := PlayerPlate.new()
		var rad: String = String(rakip_adlari[p]) if p < rakip_adlari.size() \
			and String(rakip_adlari[p]) != "" else tr("Bot %d") % p
		pl.setup(places[i][0] as Vector2, int(places[i][1]), rad,
				 String(tones[i]), int(game.scores[p]),
				 (game.hands[p] as Array).size(), aktif, turn_progress, _font)
		add_child(pl)
		_views.append(pl)
		_plates.append(pl)

## Taş girdisi: basılı tutup sürükle → yeniden sırala; kısa dokun → seç/at.
##
## AYRIM: sürükleme mi dokunuş mu? Eşik 12 px. Altında kalırsa DOKUNUŞ sayılır ve
## `tile_clicked` yayılır (taş atma). Üstüne çıkarsa sürükleme başlar ve bırakınca
## `tiles_reordered` yayılır. Eşiksiz yapılırsa parmağın doğal titremesi her dokunuşu
## sürüklemeye çevirir ve oyuncu taş atamaz.
const DRAG_THRESHOLD := 12.0

func _on_tile_input(e: InputEvent, idx: int, tv: TileView) -> void:
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_drag_from = idx
			_drag_pos = mb.global_position
			_selected = idx
			refresh()
		else:
			var moved: float = mb.global_position.distance_to(_drag_pos)
			if _drag_from >= 0 and moved > DRAG_THRESHOLD:
				var to := _slot_at(mb.global_position)
				if to >= 0 and to != _drag_from:
					tiles_reordered.emit(_drag_from, to)
			elif _drag_from == idx:
				tile_clicked.emit(idx)
			_end_drag()
	elif e is InputEventMouseMotion and _drag_from == idx:
		var mm := e as InputEventMouseMotion
		if mm.global_position.distance_to(_drag_pos) > DRAG_THRESHOLD:
			_show_ghost(tv, mm.global_position)

## Sürüklenen taşın parmağı takip eden kopyası — hangi taşı taşıdığı belli olsun.
func _show_ghost(src: TileView, at: Vector2) -> void:
	if _drag_view == null:
		_drag_view = TileView.new()
		_drag_view.setup(src.tile, tile_skin, game.indicator, _font)
		_drag_view.modulate = Color(1, 1, 1, 0.88)
		_drag_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_drag_view.z_index = 100
		add_child(_drag_view)
	_drag_view.position = at - get_global_position() - Vector2(TileView.W, TileView.H) * 0.5

func _end_drag() -> void:
	_drag_from = -1
	if _drag_view:
		_drag_view.queue_free()
		_drag_view = null

## Ekran noktası hangi ıstaka yuvasına düşüyor?
func _slot_at(global_pos: Vector2) -> int:
	var local: Vector2 = global_pos - get_global_position()
	var best := -1
	var best_d := 1e9
	for i in _slot_rects.size():
		var r: Rect2 = _slot_rects[i]
		var d: float = local.distance_to(r.get_center())
		if d < best_d:
			best_d = d
			best = i
	# çok uzaktaysa bırakma geçersiz — ıstaka dışına atmak taş atmak DEĞİLDİR
	return best if best_d < TileView.H * 1.4 else -1

## EYLEM DÜĞMELERİ — referanstaki köşe daireleri.
## 101'de dört eylem var (SERİ AÇ · ÇİFT AÇ · İŞLE · GERİ AL); Normal Okey'de
## açma/işleme yoktur, o yüzden yalnız yardım düğmeleri gösterilir.
## 101 PER ALANI — açılan serilerin dizildiği kafes.
##
## REFERANSTAN: 101 ekranında masanın ortasında ızgara desenli geniş bir alan var.
## Orası açılan perlerin masaya serildiği yer; Normal Okey'de açma olmadığı için
## o alan da yoktur. Kafes boşken bile durur çünkü oyuncuya "buraya açacaksın"
## der — 101'in tüm stratejisi orayı doldurmaktır.
func _draw_meld_area() -> void:
	var area := MeldArea.new()
	area.position = Vector2(size.x * 0.5 - 300.0, 148.0)
	area.size = Vector2(600.0, 250.0)
	area.accent = String(table_skin.get("accent", "#FFD166"))
	area.melds = game.melds
	area.seat = seat
	area.tile_skin = tile_skin
	area.indicator = game.indicator
	area.font = _font
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(area)
	_views.append(area)

func _draw_actions() -> void:
	var y: float = size.y - 74.0
	if game.acilis_var():
		# DÜĞME ALT YAZISI KURALDAN: baraj 30 iken "101" yazmak yalan olurdu.
		var baraj_txt := str(game.acilis_baraji()) if game.acilis_baraji() > 0 else "—"
		var cift_txt := (tr("%d çift") % game.cift_acilis()) \
			if game.cift_acilis() > 0 else tr("kapalı")
		var defs := [[tr("SERİ AÇ"), baraj_txt, "seri_ac"], [tr("ÇİFT AÇ"), cift_txt, "cift_ac"],
					 # "GERİ AL" ham kalmıştı — üç kardeşi tr()'li ve çevirisi
					 # loc.gd'de ZATEN VAR (UNDO / ZURÜCK / DESHACER / ANNULER).
					 [tr("İŞLE"), "", "isle"], [tr("GERİ AL"), "", "geri_al"]]
		var xs := [78.0, 172.0, size.x - 172.0, size.x - 78.0]
		var my_turn: bool = (game.turn == seat and game.phase == OkeyGame.Phase.DISCARD)
		for i in 4:
			var b := OkeyRoundButton.new()
			b.setup(Vector2(xs[i], y), 40.0, String(defs[i][0]), String(defs[i][1]), _font)
			# AÇMA yalnız açılmamışken, İŞLEME yalnız açılmışken anlamlı
			var k := String(defs[i][2])
			if k == "isle":
				b.enabled = my_turn and bool(game.opened[seat]) and game.isleme_var()
			elif k == "geri_al":
				b.enabled = my_turn
			elif k == "cift_ac":
				b.enabled = my_turn and not bool(game.opened[seat]) \
					and game.cift_acilis() > 0
			else:
				# SONRADAN AÇMA varsa açıldıktan sonra da basılabilir (yeni per serer)
				b.enabled = my_turn and game.acilis_baraji() > 0 \
					and (not bool(game.opened[seat]) or game.sonradan_acma_var())
			b.pressed.connect(func() -> void: action.emit(k))
			add_child(b)
			_views.append(b)
	else:
		# Normal Okey: açma yok. Kalan iki düğme oyuncunun en çok kullandığı işler.
		var b1 := OkeyRoundButton.new()
		b1.setup(Vector2(78.0, y), 38.0, tr("DİZ"), tr("otomatik"), _font)
		b1.enabled = (game.turn == seat)
		b1.pressed.connect(func() -> void: action.emit("diz"))
		add_child(b1)
		_views.append(b1)
		var b2 := OkeyRoundButton.new()
		b2.setup(Vector2(size.x - 78.0, y), 38.0, tr("GERİ AL"), "", _font)
		b2.enabled = (game.turn == seat)
		b2.pressed.connect(func() -> void: action.emit("geri_al"))
		add_child(b2)
		_views.append(b2)
	# DİZ her iki varyantta da var — 101'de dört düğmenin yanına beşinci olarak
	# ıstakanın üstüne konur, çünkü elini dizmek açma kararının ön adımıdır.
	if game.acilis_var():
		var bd := OkeyRoundButton.new()
		bd.setup(Vector2(size.x * 0.5 - 330.0, size.y - 236.0), 32.0, tr("DİZ"), "", _font)
		bd.enabled = (game.turn == seat)
		bd.pressed.connect(func() -> void: action.emit("diz"))
		add_child(bd)
		_views.append(bd)

## Istakadaki bir yuvanın ekran konumu (animasyon başlangıcı için).
func rack_slot_pos(i: int) -> Vector2:
	if i < 0 or i >= _slot_rects.size():
		return size * Vector2(0.5, 0.82)
	return (_slot_rects[i] as Rect2).position

## Yalnız levhaları yeniden çiz — zamanlayıcı her karede tüm masayı kurmamalı.
## Tam `refresh()` 60 taş nesnesi yaratır; saniyede 60 kez yapmak kareyi öldürür.
var _plates: Array = []

## OYUNCUNUN KENDİ SÜRE ÇUBUĞU — ıstakanın üstünde ince şerit.
## Rakiplerin levhasında çubuk var ama oyuncunun kendi süresi görünmüyordu;
## süre baskısını hisseden asıl kişi odur.
func _draw_self_timer() -> void:
	if game.turn != seat or game.phase == OkeyGame.Phase.FINISHED:
		return
	var bar := SelfTimer.new()
	# ŞERİT ISTAKANIN ÜSTÜNDE: ilk konumda (size.y-214) ıstaka çerçevesinin ARKASINDA
	# kalıyordu ve hiç görünmüyordu. Istaka üst kenarı size.y-190 civarı.
	bar.position = Vector2(size.x * 0.5 - 260.0, size.y - 262.0)
	bar.size = Vector2(520.0, 8.0)
	bar.accent = String(table_skin.get("accent", "#FFD166"))
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	_views.append(bar)
	_self_bar = bar

var _self_bar: Control

func refresh_timer() -> void:
	if is_instance_valid(_self_bar):
		(_self_bar as SelfTimer).progress = turn_progress
		_self_bar.queue_redraw()
	for pl in _plates:
		if is_instance_valid(pl):
			(pl as PlayerPlate).progress = turn_progress
			(pl as PlayerPlate).queue_redraw()

func selected_index() -> int:
	return _selected

## ── SEÇİM TEMİZLENİYORDU, EKRAN TAZELENMİYORDU ──────────────────────────
##
## OYNARKEN GÖRÜLDÜ (2026-10-14, emülatörde elle oynanan el): bir taşı
## seçip attıktan sonra sıra bota geçti ("Bot 1 oynuyor") ama **seçili taş
## hâlâ sarı çerçeveliydi ve yukarı kalkmış duruyordu.** Oyuncu bunu
## "bende bekleyen bir hamle var" diye okur ve bota ait sırada ıstakaya
## dokunmaya çalışır.
##
## Sebep: bu fonksiyon yalnız `_selected`i sıfırlıyordu. Vurgu `refresh()`
## içinde (satır ~120) `tv.selected = true` ile KURULUYOR, yani ıstaka
## yeniden kurulana kadar ekranda kalıyor. Durum temizleniyor, görüntü
## kalıyor — bu depoda tekrar eden "sessiz yol" biçimi.
##
## Ölçümle değil OYNAYARAK bulundu; hiçbir kapı bunu göremezdi çünkü
## kapılar tek kare bakıyor, bu kusur ancak SIRA GEÇİNCE ortaya çıkıyor.
func clear_selection() -> void:
	if _selected == -1:
		return
	_selected = -1
	refresh()

# ── HAREKET ANİMASYONU ───────────────────────────────────────────────────────
##
## TAŞLAR IŞINLANIYORDU: çekilen taş bir karede yığında, sonraki karede ıstakada
## beliriyordu. Gerçek masada taş bir yerden bir yere GİDER ve gözle takip edilir.
## Işınlanma iki şeyi bozar: (1) hangi taşın nereden geldiği anlaşılmaz, (2) hamle
## "olmuş" gibi değil "olmuş bitmiş" gibi hissettirir — oyunun ritmi kaybolur.
##
## Yaklaşım: gerçek taş zaten yeni yerinde çizilir; üstüne KAYAN BİR KOPYA konur ve
## varış anında silinir. Böylece oyun durumu ile animasyon birbirine karışmaz —
## animasyon yarıda kesilse bile masa doğru kalır.

## Kaynak noktadan hedefe kayan geçici taş.
func fly(tile: OkeyTile, from_pos: Vector2, to_pos: Vector2, secs := 0.28,
		face := true) -> void:
	var tv := TileView.new()
	tv.setup(tile, tile_skin, game.indicator if game else null, _font)
	tv.face_up = face
	tv.position = from_pos
	tv.z_index = 90
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tv)
	var tw := tv.create_tween()
	tw.set_parallel(true)
	tw.tween_property(tv, "position", to_pos, secs) \
		.set_trans(Hareket.gecis("tasima")).set_ease(Hareket.yumusama("tasima"))
	# hafif yay: taş havalanıp iner — düz kayma robotik durur
	tw.tween_property(tv, "scale", Vector2(1.10, 1.10), secs * 0.45) \
		.set_trans(Hareket.gecis("salinim")).set_ease(Hareket.yumusama("salinim"))
	tw.chain().tween_property(tv, "scale", Vector2.ONE, secs * 0.55) \
		.set_trans(Hareket.gecis("salinim")).set_ease(Hareket.yumusama("salinim"))
	tw.chain().tween_callback(tv.queue_free)

## Yığının ekrandaki yeri (çekme animasyonunun başlangıcı).
func stock_pos() -> Vector2:
	return size * 0.5 + Vector2(-140.0, -30.0)

## Bir oyuncunun atış yığınının yeri.
func discard_pos(player: int) -> Vector2:
	var rel: int = (player - seat + 4) % 4
	var spots := [
		Vector2(size.x * 0.5 + 320.0, size.y - 190.0),
		Vector2(178.0, size.y * 0.46),
		Vector2(size.x * 0.5 + 190.0, 92.0),
		Vector2(size.x - 178.0, size.y * 0.46)]
	return spots[rel] - Vector2(TileView.W, TileView.H) * 0.5

## Oyuncunun ıstakasındaki son yuvanın yeri (çekilen taş oraya gider).
func rack_end_pos() -> Vector2:
	if _slot_rects.is_empty():
		return Vector2(size.x * 0.5, size.y - 180.0)
	return (_slot_rects[-1] as Rect2).position

## Rakip levhasının yeri (bot hamleleri oradan çıkar/oraya gider).
func seat_pos(player: int) -> Vector2:
	var rel: int = (player - seat + 4) % 4
	match rel:
		1: return Vector2(64.0, size.y * 0.46)
		2: return Vector2(size.x * 0.5, 74.0)
		3: return Vector2(size.x - 64.0, size.y * 0.46)
	return Vector2(size.x * 0.5, size.y - 120.0)

## QA — FİGÜR–ZEMİN SONDASI BAĞLANTISI.
##
## Sonda "oyuncunun bakması gereken şey" ile "arkasındaki yüzey" arasındaki
## kontrastı ölçer. Hangi düğümün kahraman olduğunu oyundan başkası bilemez:
## okeyde kahraman TAŞLARDIR — ıstakadaki on beşi, göstergedeki, yığındaki ve
## herkesin attığı son taş. Çuha, ıstaka çıtası, levhalar ve HUD dışarıda
## kalır; onlar zemindir, zaten kıyaslamanın öbür tarafıdır.
##
## KANCA MASADA, ANA DÜĞÜMDE DEĞİL: taşlar `_views`te yaşıyor ve orası bu
## görünümün içi. Kancayı `main.gd`'ye koymak `_views`i dışarı açmayı
## gerektirirdi — ölçüm uğruna kapsülleme delmek, ölçülenden pahalıya gelir.
##
## `_views` KARIŞIK BİR DİZİDİR: taşların yanında sayaç etiketleri ve alınacak
## taşın halkası da orada. Süzgeç ŞART — etiket bir figür değil, HUD'dur ve
## metin kontrastını zaten `standards.py` ölçüyor.
func qa_figure_nodes() -> Array:
	var out: Array = []
	for v in _views:
		# SIRA ÖNEMLİ: serbest bırakılmış örnekte `is` kontrolü hata verir,
		# geçerlilik önce sorulur.
		if is_instance_valid(v) and v is TileView:
			out.append(v)
	return out
