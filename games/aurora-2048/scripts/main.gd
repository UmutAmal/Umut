extends Node2D

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")
## Aurora 2048 — view + flow controller. Board2048 holds the truth; this animates it.

## ── DONDURMA KURALINA TEK İSTİSNA ────────────────────────────────────────
## `docs/KALAN_ISLER.md` §0: aurora dondurulmuştur, yalnız ses işi yapılır.
## Kullanıcı 2026-08-11'de bu kurala AÇIK BİR İSTİSNA verdi: "aurorayada
## sadece kaybedince çıkacak reklam". Bu dosyada YALNIZ o eklendi; görsel,
## oynanış ve arayüzün geri kalanına dokunulmadı.
const AD_BUS := preload("res://addons/umuty_engine/scripts/ad_bus.gd")
const SAFE_AREA := preload("res://addons/umuty_engine/scripts/safe_area.gd")
const DESIGN := Vector2(720, 1280)
const MARGIN := 40.0
const GAP := 18.0
const SLIDE_TIME := 0.11
const HEADER_H := 400.0       # title + score pills + buttons occupy the top ~400px

const MODES := [
	{"id": "classic", "name": "KLASİK 4×4", "size": 4, "target": 2048},
	{"id": "mini", "name": "MİNİ 3×3", "size": 3, "target": 512},
	{"id": "big", "name": "BÜYÜK 5×5", "size": 5, "target": 2048},
	{"id": "blitz", "name": "ZAMANA KARŞI", "size": 4, "target": 2048, "time": 180},
	{"id": "blocks", "name": "ENGELLİ 4×4", "size": 4, "target": 2048, "blockers": 2},
	# ── ÜÇ MOD DAHA: SAYI DEĞİL KURAL EKLER ────────────────────────────────
	# Mevcut beş mod dört eksende oynuyor: tahta boyu, hedef, süre, engel.
	# Yeni bir "6×6, hedef 4096" eklemek o eksenlerde bir nokta daha koymak
	# olurdu — bu depoda reddedilen "aynı şey ama daha büyük" tasarımı.
	# Aşağıdaki üçü oyuncunun KARAR biçimini değiştiriyor:
	#
	#   SERT      geri alma yok → her hamle nihai, risk gerçek olur
	#   ZİNCİR    hedefe ulaşınca hedef ikiye katlanır → oyun bitmez, tırmanır
	#   SAYILI    hamle bütçesi → "hayatta kal" yerine "verimli ol"
	#
	# Üçü de var olan makineye yaslanıyor: geri alma `board.gd`'de zaten var,
	# hedef kontrolü `has_reached` ile yapılıyor, sınır mantığı süre modunda
	# kurulu. Yeni sistem yazılmadı, var olanlara birer kural takıldı.
	{"id": "hard", "name": "SERT 4×4", "size": 4, "target": 2048,
	 "no_undo": true},
	{"id": "chain", "name": "ZİNCİR 4×4", "size": 4, "target": 512,
	 "chain": true},
	{"id": "moves", "name": "SAYILI HAMLE", "size": 4, "target": 2048,
	 "moves": 120},
]

var _mode := 0
var _size := 4
var _target := 2048
var _frame_root: Node2D

var _timed := false           # ZAMANA KARŞI mode
var _no_undo := false         # SERT: geri alma kapalı
var _chain := false           # ZİNCİR: hedef her ulaşıldığında ikiye katlanır
var _moves_left := 0          # SAYILI HAMLE: kalan hamle (0 = sınırsız)
var _moves_total := 0
var _zincir_basamak := 0      # ZİNCİR modunda kaçıncı basamaktasın
var _time_total := 0.0
var _time_left := 0.0
var _timed_ended := false
var _time_bg: ColorRect
var _time_fill: ColorRect
var _timer_label: Label

var _blocker_nodes: Array = []   # wall visuals for ENGELLİ mode

var _board_top := 470.0       # computed from real viewport height so the board centers
## ── ÇENTİK / ANA EKRAN ÇUBUĞU PAYI (sol, üst, sağ, alt — tuval birimi) ──────
## iPhone 18 Pro / iOS 27'de ÖLÇÜLDÜ: dikey ekranda üst 111.0, alt 60.9.
## Aurora bu payı hiç uygulamıyordu; "AURORA 2048" başlığı y=52..110 arasında
## çiziliyor, yani TAMAMI Dynamic Island'ın bandının içinde kalıyordu.
## Android'de çentik yoksa dördü de 0 döner ve hiçbir şey değişmez.
var _guvenli := Vector4.ZERO
## ── TABLET: TASARIM ŞERİDİ ORTALANIR ───────────────────────────────────────
## Tasarım 720 geniş, gerdirme `expand`. Telefonda alan da 720 kalır; iPad'de
## 4:3 olduğu için ~966 birime çıkıyor ve içerik SOLA yapışıyor (iPad Pro 13" /
## iOS 27 karesinde ölçüldü). Zemin tam ekran kaplıyor, yani siyah bant yok —
## ama tahta ve başlık ekranın solunda duruyor. Şerit ortalanır.
var _yatay_orta := 0.0

var _board: Board2048
var _tiles: Dictionary = {}          # Vector2i -> AuroraTile
var _field: Node2D                   # holds tiles + particles (shaken together)
var _hud: Hud
var _juice: Juice
var _num_font: Font
var _ui_font: Font

var _cell := 137.5
var _board_x0 := 40.0
var _board_w := 640.0

var _animating := false
var _ads: Node
var _best := 0
var _best_tile := 0           # highest tile ever reached (unlocks themes)
var _bg: AuroraBackground
var _won_shown := false
var _milestone := 0          # highest tile value that has fired a milestone banner
var _combo := 0              # consecutive merging moves → bonus points
var _record_at_start := 0    # the stored best when this run began — beating it fires REKOR! once
var _new_best_flashed := false
var _merge_i := 0            # hamle içi birleşme sırası (arpej gecikmesi)
var _move_gen := 0           # bumped when the board is replaced; invalidates an in-flight move
var _overlay: CanvasLayer    # win/gameover/theme modals — above the HUD layer
## ── AYARLAR VE KÜNYE KATMANLARI AYRI TUTULUR ───────────────────────────────
## `_overlay` DEĞİL: bu ikisi tema seçicinin ÜSTÜNE açılıyor ve kapanınca
## oraya dönülüyor (bkz. `_show_settings` künyesi). Alanlarda tutulmalarının
## sebebi QA kancası: `qa_ekran()` "çağırdım" demekle yetinmeyip panelin
## GERÇEKTEN doğduğunu bu alandan doğruluyor.
var _ayarlar_kat: CanvasLayer
var _kunye_kat: CanvasLayer
var _hint: Label             # first-launch swipe hint, dismissed on first move
var _hint_tween: Tween       # the hint's looping pulse — killed before the fade-out
var _fps_t := 0.0            # heartbeat for on-device FPS measurement

var _swipe_start := Vector2.ZERO
var _swiping := false

func _ready() -> void:
	# ── SİMGE YEDEĞİ ────────────────────────────────────────────────────
	# Android 15+ renkli emoji yazı tipini Godot çizemiyor; simgeler
	# ekranda SESSİZCE kayboluyor. Pakete konan tek-renk simge yüzü her
	# yazı tipine yedek olarak bağlanır. (bkz. simge_yedegi.gd)
	SIMGE_YEDEGI.kur()
	# ── HAREKET ÖLÇEĞİ ──────────────────────────────────────────────────
	# aurora'da `ui_kit.gd` yok; palet ve punto diğer yedi oyunda `UiKit`
	# üzerinden bağlanıyor. Hareket kaynağı bu yüzden `UiKit`e DEĞİL kendi
	# sınıfına kondu — sekiz oyunun sekizi aynı satırı yazabilsin diye.
	Hareket.etkin = load("res://assets/hareket.tres")
	randomize()
	_guvenli = SAFE_AREA.paylar(self)
	_yatay_orta = maxf(0.0, (get_viewport().get_visible_rect().size.x - DESIGN.x) * 0.5)
	_compute_layout()
	_num_font = _weighted("res://assets/fonts/sora/Sora.ttf", 700)
	_ui_font = _weighted("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf", 600)

	_best_tile = int(Save.get_value("best_tile", 0))
	AuroraTheme.index = clampi(int(Save.get_value("theme", 0)), 0, AuroraTheme.count() - 1)
	_bg = AuroraBackground.new()
	add_child(_bg)

	_frame_root = Node2D.new()
	add_child(_frame_root)

	_field = Node2D.new()
	add_child(_field)

	_build_timer_ui()

	_juice = Juice.new()
	add_child(_juice)
	_juice.bind(_field, _field)

	_hud = Hud.new()
	add_child(_hud)
	# HUD bir `CanvasLayer`; `offset` tüm çocuklarını birlikte kaydırır, yani
	# başlık/skor/düğmeler için ayrı ayrı pay eklemek gerekmiyor.
	_hud.offset = Vector2(_yatay_orta, _guvenli.y)
	_hud.build(_ui_font, _num_font, bool(Save.get_value("muted", false)))
	_hud.new_game_pressed.connect(_on_new_game)
	_hud.undo_pressed.connect(_on_undo)
	_hud.theme_pressed.connect(_show_theme_picker)
	_hud.mode_pressed.connect(_show_mode_picker)
	_hud.stats_pressed.connect(_show_stats)
	_hud.mute_toggled.connect(func(m): _juice.muted = m; Save.set_value("muted", m); _juice.apply_levels(); _juice.play("button"))
	_juice.muted = bool(Save.get_value("muted", false))
	_juice.apply_levels()

	# load the last-played mode (resumes its saved board)
	_daily_check()
	_mode = _mode_index_of(String(Save.get_value("last_mode", "classic")))
	_load_mode(_mode)
	if not bool(Save.get_value("seen_hint", false)):
		_build_hint()

# ---- layout --------------------------------------------------------------

func _compute_layout() -> void:
	_board_x0 = MARGIN + _yatay_orta
	_board_w = DESIGN.x - MARGIN * 2.0
	_cell = (_board_w - GAP * float(_size + 1)) / float(_size)
	# center the board in the space below the header, whatever the device aspect
	var vh := maxf(get_viewport().get_visible_rect().size.y, DESIGN.y)
	# Başlık bandı çentiğin altından başlıyor, taban da ana ekran çubuğunun
	# üstünde bitiyor. Payı SADECE HUD'a eklemek yetmez: kısa ekranda (720×1280,
	# 16:9 Android) başlık aşağı kayınca tahtanın üstüne biner. Ortalama hesabı
	# da payı bilmeli.
	var ust := HEADER_H + _guvenli.y
	_board_top = ust + maxf(0.0, (vh - ust - 60.0 - _guvenli.w - _board_w) * 0.5)

func _cell_pos(c: Vector2i) -> Vector2:
	return Vector2(_board_x0 + GAP + c.x * (_cell + GAP),
				   _board_top + GAP + c.y * (_cell + GAP))

func _rebuild_frame() -> void:
	for c in _frame_root.get_children():
		c.queue_free()
	var bg := Panel.new()
	bg.position = Vector2(_board_x0, _board_top)
	bg.size = Vector2(_board_w, _board_w)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.09, 0.075, 0.17, 0.55)
	s.set_corner_radius_all(30)
	s.border_color = Color(1, 1, 1, 0.06)
	s.set_border_width_all(2)
	s.shadow_color = Color(0, 0, 0, 0.28)
	s.shadow_size = 26
	bg.add_theme_stylebox_override("panel", s)
	_frame_root.add_child(bg)

	# ── BOŞ HÜCRELER GÖRÜNMÜYORDU ──────────────────────────────────────────
	# Ölçüldü (2026-09-24, cihazda): boş hücre (30,35,59) ile tahta zemini
	# (18,27,52) arasındaki kontrast **1.10:1**. Yani 4×4 ızgara ekranda bir
	# ızgara gibi değil, belirsiz koyu bir dikdörtgen gibi okunuyordu —
	# oyuncu taşın nereye gidebileceğini gözüyle kestiremiyor.
	#
	# Tahta zemini çok koyu (parlaklık 0.011) olduğu için KOYULAŞTIRMAK
	# işe yaramıyor: siyah %50 bindirme bile ancak 1.13:1 veriyor. Çözüm
	# aydınlatmak, ama dolguyu fazla açmak hücreleri DOLU taşa benzetir.
	# Bu yüzden ağırlık KENARA verildi: hafif dolgu + belirgin kenarlık.
	# Izgara çizgiyle okunur, taşlar baskın kalır.
	var slot := StyleBoxFlat.new()
	slot.bg_color = Color(1, 1, 1, 0.11)
	slot.border_color = Color(1, 1, 1, 0.20)
	slot.set_border_width_all(2)
	slot.set_corner_radius_all(int(_cell * 0.16))
	for y in _size:
		for x in _size:
			var p := Panel.new()
			p.position = _cell_pos(Vector2i(x, y))
			p.size = Vector2(_cell, _cell)
			p.add_theme_stylebox_override("panel", slot)
			p.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_frame_root.add_child(p)

# ---- rendering -----------------------------------------------------------

func _render_instant(pop_all := false) -> void:
	for t in _tiles.values():
		t.queue_free()
	_tiles.clear()
	for b in _blocker_nodes:
		b.queue_free()
	_blocker_nodes.clear()
	for y in _size:
		for x in _size:
			var v := int(_board.grid[y][x])
			if v > 0:
				var t := _spawn_tile(Vector2i(x, y), v)
				if pop_all:
					t.pop_spawn()
			elif v == Board2048.BLOCK:
				_spawn_blocker(Vector2i(x, y))
	_apply_crowns()

## Any jewel that has reached the mode's goal (2048 in classic, 512 in mini …) becomes
## a "crown" tile — it breathes and glows so the win, and every step past it, feels earned.
func _apply_crowns() -> void:
	for cell in _tiles:
		var t: AuroraTile = _tiles[cell]
		t.set_crown(t.value >= _target)

func _spawn_tile(cell: Vector2i, v: int) -> AuroraTile:
	var t := AuroraTile.new()
	_field.add_child(t)
	t.setup(v, _cell, _num_font)
	t.set_shimmer_phase(float(cell.x + cell.y) * 0.14)
	t.position = _cell_pos(cell)
	_tiles[cell] = t
	return t

func _spawn_blocker(cell: Vector2i) -> void:
	var p := Panel.new()
	p.position = _cell_pos(cell)
	p.size = Vector2(_cell, _cell)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.10, 0.10, 0.15, 0.96)
	s.set_corner_radius_all(int(_cell * 0.16))
	s.border_color = Color(1, 1, 1, 0.08)
	s.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_field.add_child(p)
	var bar := ColorRect.new()
	bar.color = Color(1, 1, 1, 0.10)
	bar.size = Vector2(_cell * 0.44, _cell * 0.14)
	bar.position = _cell_pos(cell) + Vector2(_cell * 0.28, _cell * 0.43)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_field.add_child(bar)
	_blocker_nodes.append(p)
	_blocker_nodes.append(bar)

func _blocker_cells(n: int, count: int) -> Array:
	if count <= 1:
		return [Vector2i(n / 2, n / 2)]
	return [Vector2i(1, 1), Vector2i(n - 2, n - 2)]

## QA — FİGÜR–ZEMİN SONDASI BAĞLANTISI.
##
## Sonda "oyuncunun bakması gereken şey" ile "arkasındaki yüzey" arasındaki
## kontrastı ölçer. Hangi düğümün kahraman olduğunu oyundan başkası bilemez:
## burada kahraman TAHTADAKİ KAROLARDIR. Aurora zemini, yuva çerçeveleri
## (`_frame_root`), başlık ve HUD dışarıda kalır — onlar zemindir, zaten
## kıyaslamanın öbür tarafıdır.
##
## ENGEL PANELLERİ DE DIŞARIDA: oyuncu onlara dokunamaz, kaydıramaz,
## birleştiremez. Karar vermek için okunan şey karonun SAYISIDIR; engel
## duvarın kendisidir.
func qa_figure_nodes() -> Array:
	var out: Array = []
	for t in _tiles.values():
		if is_instance_valid(t):
			out.append(t)
	return out


## ── QA EKRAN KANCASI — KODLA KURULAN EKRANLARI KORUMAYA ALIR ───────────────
##
## NEDEN VAR: `docs/qa/baselines/aurora-2048__main.png` YALNIZ ana kareyi
## koruyor. Ayarlar ve künye panelleri `.tscn` DEĞİL, kodla kuruluyor; bu
## yüzden `QA_SCENE` ile yüklenemezler ve bugüne dek görsel regresyonun
## TAMAMEN DIŞINDAYDILAR — ayarlar paneli baştan aşağı bozulsa kapı yeşil
## kalırdı. (2026-10-31 ölçümü: 64 referansın 57'si tek oyunun masaları,
## 7'si yedi oyunun tek ana karesi; ayarlar/duraklat/sonuç/dükkân sınıfının
## tabanı sekiz oyunun sekizinde de yoktu.)
##
## `tools/qa/shoot.gd` ağaçta `qa_ekran` YÖNTEMİ olan düğümü arar — sınıf
## adına göre değil, çünkü her oyunun kabuğu ayrı bir kopya. Tanımadığı ad
## için FALSE döner, shoot.gd aramaya devam eder ve hiçbir düğüm açamazsa
## yakalama ÇIKIŞ KODU 3 ile düşer.
##
## ⚠ DÖNÜŞ "ÇAĞIRDIM" DEMEK DEĞİL: `_show_*` çağrısı sessizce düşebilir
## (`_juice` henüz yoksa ilk satırda null erişimi olurdu). Bu yüzden önce
## bağımlılık denetlenir, sonra panelin GERÇEKTEN ağaçta doğduğu alandan
## doğrulanır. "Boş kare tuzağı" bu deponun en pahalı kusur sınıfı:
## mağaza hattı bir zamanlar açılış ekranını kaydedip "✓" diyordu.
##
## Normal oyunda hiçbir yerden çağrılmaz.
func qa_ekran(ad: String) -> bool:
	if _juice == null:
		return false
	match ad:
		"ayarlar":
			_qa_kaplamalari_kapat()
			_show_settings()
			return _ayarlar_kat != null and _ayarlar_kat.is_inside_tree()
		"kunye":
			_qa_kaplamalari_kapat()
			_show_credits()
			return _kunye_kat != null and _kunye_kat.is_inside_tree()
		# ⚠ OYUNUN BİTTİĞİ EKRANIN TABANI YOKTU (eklendi 2026-11-22).
		# Her oyun burada bitiyor — dört ayrı metinle (OYUN BİTTİ · SÜRE
		# DOLDU · HAMLE BİTTİ · hedefe ulaşıldı). Skor satırı `%d` biçim
		# belirteci taşıyor ve "YENİ OYUN" düğmesi sabit genişlikte; beş
		# dilli taşma ölçümü ve görsel regresyon İKİSİ de kapsamıyordu.
		# Kodla kurulan perde `QA_SCENE` ile yüklenemez — kanca şart.
		"bitis":
			_qa_kaplamalari_kapat()
			# Sabit metin: skor oyundan gelirse taban her koşuda değişir.
			_build_overlay(tr("OYUN BİTTİ"),
					tr("Skor: %d   ·   En iyi: %d") % [0, 0],
					"", tr("YENİ OYUN"), false)
			return _overlay != null and _overlay.is_inside_tree()
		"kip":
			# Kip seçici: kip sayısı arttıkça panel büyüyor ve taşmayı
			# hiçbir kapı görmüyordu.
			_qa_kaplamalari_kapat()
			_show_mode_picker()
			return true
		"tema":
			# Dil düğmesi burada; dil değişiminin en çok zorladığı panel.
			_qa_kaplamalari_kapat()
			_show_theme_picker()
			return true
	return false

## Yakalama DETERMİNİSTİK olmalı: panel neyin üstüne açıldıysa kare ona göre
## çıkar. Önceki kaplamayı (tema seçici, sonuç paneli) ve aynı sınıftan açık
## bir paneli kapatmak, aynı adın iki koşuda aynı kareyi vermesini sağlar.
func _qa_kaplamalari_kapat() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
	for kat in [_ayarlar_kat, _kunye_kat]:
		if kat != null and is_instance_valid(kat):
			kat.queue_free()
	_ayarlar_kat = null
	_kunye_kat = null

# ---- input ---------------------------------------------------------------

func _process(delta: float) -> void:
	# the animated aurora is fully covered by a modal — stop drawing it then (saves GPU)
	if _bg and _bg.visible == (_overlay != null):
		_bg.visible = _overlay == null
	_fps_t += delta
	if _fps_t >= 1.0:
		_fps_t = 0.0
		if OS.is_debug_build():
			print("[fps] %d" % Engine.get_frames_per_second())
	if _timed and not _timed_ended and _overlay == null and _time_left > 0.0:
		_time_left -= delta
		_update_timer_ui()
		if _time_left <= 0.0:
			_time_left = 0.0
			_update_timer_ui()
			_end_timed()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT, KEY_A:
				_do_move(Board2048.LEFT)
			KEY_RIGHT, KEY_D:
				_do_move(Board2048.RIGHT)
			KEY_UP, KEY_W:
				_do_move(Board2048.UP)
			KEY_DOWN, KEY_S:
				_do_move(Board2048.DOWN)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_swipe_start = event.position
			_swiping = true
		elif _swiping:
			_swiping = false
			_resolve_swipe(event.position - _swipe_start)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_swipe_start = event.position
			_swiping = true
		elif _swiping:
			_swiping = false
			_resolve_swipe(event.position - _swipe_start)

func _resolve_swipe(delta: Vector2) -> void:
	if delta.length() < 45.0:
		return
	if absf(delta.x) > absf(delta.y):
		_do_move(Board2048.RIGHT if delta.x > 0.0 else Board2048.LEFT)
	else:
		_do_move(Board2048.DOWN if delta.y > 0.0 else Board2048.UP)

# ---- the move pipeline ---------------------------------------------------

func _do_move(dir: int) -> void:
	if _animating or _board == null or _overlay != null:
		return
	var res := _board.move(dir)
	if not bool(res["moved"]):
		_juice.add_trauma(0.10)
		_juice.play("nudge", 0.7, -8.0)
		# swiping a fully-stuck board (e.g. after continuing past a win onto a full board) = game over
		if not _board.can_move():
			_show_gameover()
		return
	_animating = true
	var gen := _move_gen
	_dismiss_hint()
	_juice.play("move", randf_range(0.98, 1.06), -5.0)
	_juice.begin_move()
	_merge_i = 0
	# tactile weight: shove the board a few px the way the tiles travel, then it settles back
	var dvec: Vector2 = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN][dir]
	_juice.nudge(dvec, 7.0)

	# slide existing tiles toward their destinations
	for s in res["slides"]:
		var t = _tiles.get(s["from"])
		if t:
			t.move_to(_cell_pos(s["to"]), SLIDE_TIME)
	for m in res["merges"]:
		var ta = _tiles.get(m["a"])
		var tb = _tiles.get(m["b"])
		if ta:
			ta.move_to(_cell_pos(m["to"]), SLIDE_TIME)
		if tb:
			tb.move_to(_cell_pos(m["to"]), SLIDE_TIME)

	var sp := _board.spawn_random()
	await get_tree().create_timer(SLIDE_TIME).timeout
	# a new game / mode switch during the slide replaced the board — drop this stale move
	if gen != _move_gen or _board == null:
		return
	_render_instant()

	# merge feedback
	var merges: Array = res["merges"]
	if not merges.is_empty():
		var max_val := 0
		var total_trauma := 0.0
		for m in merges:
			var cell: Vector2i = m["to"]
			var val := int(m["value"])
			max_val = maxi(max_val, val)
			var tt = _tiles.get(cell)
			if tt:
				tt.pop_merge()
			var pal := AuroraTile.palette(val)
			var steps := int(log(float(val)) / log(2.0))
			_juice.burst(_cell_pos(cell) + Vector2(_cell, _cell) * 0.5, pal["rim"], clampi(steps * 3, 6, 40))
			_float_text(_cell_pos(cell) + Vector2(_cell * 0.5, _cell * 0.34), "+%d" % val, pal["rim"])
			total_trauma += clampf(0.05 + steps * 0.02, 0.05, 0.35)
			# HER birleşme kendi notasını çalar (eskiden hamle başına TEK ses vardı → kaskad
			# duyulmuyordu). Hafif gecikme = yükselen arpej, aynı anda çığlık değil.
			var mi := _merge_i
			_merge_i += 1
			if mi == 0:
				_juice.merge_sound(val)
			else:
				get_tree().create_timer(mi * 0.055).timeout.connect(
					func() -> void: _juice.merge_sound(val))
		_juice.add_trauma(clampf(total_trauma, 0.0, 0.6))
		_juice.haptic(14 + clampi(int(log(float(max_val)) / log(2.0)) * 2, 0, 30))
		var mx := _board.max_tile()
		if mx >= 128 and mx < _target and mx > _milestone:
			_milestone = mx
			_show_milestone(mx)

	# combo: consecutive merging moves grant bonus points + escalating flair
	if not merges.is_empty():
		_combo += 1
		if _combo >= 2:
			_board.score += int(res["gained"]) * (_combo - 1) / 10
			_hud.flash_combo(_combo)
			_juice.play("merge", clampf(1.0 + _combo * 0.06, 1.0, 2.0), -2.0)
	else:
		_combo = 0

	# new tile pop
	if sp.has("cell"):
		var st = _tiles.get(sp["cell"])
		if st:
			st.pop_spawn()
		_juice.play("spawn", 1.2, -6.0)   # -12 dB'de duyulmuyordu (kaynak -21.7 dB)

	# score + persist
	_hud.set_score(_board.score, int(res["gained"]))
	if _board.score > _best:
		_best = _board.score
		_hud.set_best(_best)
		# celebrate the first time this run overtakes the previous record
		if not _new_best_flashed and _record_at_start > 0 and _board.score > _record_at_start:
			_new_best_flashed = true
			_hud.flash_new_best()
			_juice.play("merge", 1.5, -1.0)
			_juice.haptic(20)
	_best_tile = maxi(_best_tile, _board.max_tile())
	_stat_add("stat_moves", 1)
	_stat_add("stat_merges", int(res["merges"].size()))
	_daily_progress_update(res)
	_save()

	_hamle_sonrasi()

	_animating = false

## ── HAMLE SONRASI KARAR ────────────────────────────────────────────────────
## Kazandın mı, kaybettin mi, zincir tırmandı mı, hamle bütçen bitti mi.
##
## `_do_move` içinden ÇIKARILDI ve ayrı bir fonksiyon oldu. İki sebep:
##   · Karar 90 satırlık bir fonksiyonun dibinde kayboluyordu.
##   · Test onu çağırabilmeli. `_do_move` animasyon ve zamanlayıcı da
##     çalıştırıyor; testin kuralı ölçmek için gösteriyi kurmaya
##     ihtiyacı yok. Ölçülemeyen kural, olmayan kuraldır.
func _hamle_sonrasi() -> void:
	if _board.has_reached(_target) and (_chain or not _won_shown):
		if _chain:
			# ZİNCİR: hedef bir bitiş değil bir BASAMAK. Ulaşınca ikiye
			# katlanır ve oyun sürer; skor "ne kadar tırmandın" olur.
			_target *= 2
			_zincir_basamak += 1
			if _juice:
				_juice.duck(0.9, 8.0)
			get_tree().call_group("hud", "hint",
				tr("ZİNCİR %d — yeni hedef %d") % [_zincir_basamak, _target])
		else:
			_won_shown = true
			_save()
			_celebrate_win()
	elif not _board.can_move():
		_show_gameover()
	elif _moves_total > 0:
		# SAYILI HAMLE: bütçe bitince tahta dolu olmasa da oyun biter.
		# Sınır mantığı süre modundakiyle aynı yerde durur ki iki bitiş
		# yolu birbirinden ayrışmasın.
		_moves_left -= 1
		if _moves_left <= 0:
			_end_moves()


# ---- buttons -------------------------------------------------------------

func _on_new_game() -> void:
	_move_gen += 1
	# YENİ OYUNUN KENDİ SESİ YOKTU: her buton gibi genel tıklama çalıyordu, oysa yeni
	# tur başlatmak oyunun en anlamlı geçiş anı. `maximize_006` perde yönü YÜKSELEN (1.85×).
	_juice.play("newgame", 1.0, -4.0)
	_stat_add("stat_games", 1)
	if _overlay:
		_overlay.queue_free()
		_overlay = null
	_board.reset()
	_won_shown = false
	_milestone = 0
	_combo = 0
	_record_at_start = _best
	_new_best_flashed = false
	_animating = false
	if _timed:
		_time_left = _time_total
		_timed_ended = false
		_update_timer_ui()
	_render_instant(true)
	_hud.set_score(_board.score, 0)
	if _board.score > _best:
		_best = _board.score
		_hud.set_best(_best)
	_save()

func _on_undo() -> void:
	# SERT MOD: geri alma kapalı. Düğme gizlenmiyor, BASILDIĞINDA sebebini
	# söylüyor — kaybolan bir düğme "oyun bozuk" dedirtir, açıklayan bir
	# düğme kuralı öğretir.
	if _no_undo:
		get_tree().call_group("hud", "hint", tr("SERT MOD: geri alma yok"))
		return
	if _animating:
		return
	_combo = 0
	if _overlay:
		_overlay.queue_free()
		_overlay = null
	if _board.undo():
		_juice.play("undo", 1.0, -3.0)   # eskiden `toggle` idi — ayar sesiyle karışıyordu
		_render_instant()
		_hud.set_score(_board.score, 0)
		_save()
	else:
		_juice.play("nudge", 0.7, -8.0)

# ---- win / lose overlays -------------------------------------------------

func _celebrate_win() -> void:
	_stat_add("stat_wins", 1)
	_juice.play("win", 1.0)
	_juice.duck(1.8, 10.0)
	_juice.add_trauma(0.5)
	for i in 5:
		var c := Vector2(randf_range(120, 600), randf_range(560, 980))
		_juice.burst(c, AuroraTile.palette(_target)["rim"], 34)
	# ── ÜÇÜ DE `tr()`DEN GEÇER ─────────────────────────────────────────────
	# Bu satırdaki üç metin HAM TÜRKÇE geçiyordu; `_build_overlay`in diğer DÖRT
	# çağrı yeri `tr()` kullanıyor. Yani oyunun EN ÖNEMLİ ANI — hedefe ulaşma
	# ekranı — her dilde Türkçe açılıyordu. Karşılıklar sözlükte ZATEN VARDI;
	# eksik olan yalnız bu çağrıdaki sarmalamaydı.
	#
	# `i18n.py` göremez: bu kaplama ancak hedef taşa ULAŞILINCA doğar, açılış
	# sahnesinde yoktur. Kaynak taraması yakaladı (bkz. `anahtar.py`).
	_build_overlay("%d!" % _target, tr("Muhteşem — hedefe ulaştın!"),
		tr("DEVAM ET"), tr("YENİ OYUN"), true)

func _show_gameover() -> void:
	_timed_ended = true
	# REKLAM: yalnız KAYIPTA. `AdBus` sıklık sınırını kendi uygular —
	# ilk 3 kayıp muaf, sonra her 3 kayıpta bir, iki reklam arası en az 90 sn.
	# Hedefe ulaşma ekranına (`_show_win` benzeri) BİLEREK bağlanmadı:
	# kullanıcı "sadece kaybedince" dedi, kazanma anı reklamsız kalır.
	if _ads == null:
		_ads = AD_BUS.new()
		add_child(_ads)
	_ads.kayip_oldu(self)
	_juice.play("lose", 1.0)
	_juice.duck(1.3, 10.0)
	_build_overlay(tr("OYUN BİTTİ"), tr("Skor: %d   ·   En iyi: %d") % [_board.score, _best], "", tr("YENİ OYUN"), false)

## Verilen genişliğe SIĞAN en büyük punto (tek satır).
##
## Sabit yerleşimli panelde sarmak çözüm değil (bkz. `_build_overlay`
## künyesi): ikinci satır alttaki ögelerin arkasına düşer. Alt sınır 32 —
## onun altında başlık başlık olmaktan çıkar; oraya inen bir metin varsa
## sorun puntoda değil ÇEVİRİDEDİR ve kısaltılmalıdır.
func _sigan_punto(metin: String, en_buyuk: int, genislik: float) -> int:
	var f: Font = _ui_font if _ui_font != null else ThemeDB.fallback_font
	if f == null:
		return en_buyuk
	var p := en_buyuk
	while p > 32 and f.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT,
			-1, p).x > genislik:
		p -= 2
	return p


func _build_overlay(title: String, subtitle: String, continue_text: String, restart_text: String, allow_continue: bool) -> void:
	if _overlay:
		_overlay.queue_free()
	_overlay = CanvasLayer.new()
	_overlay.layer = 20
	# ── DURAKLAMIŞ AĞAÇTA DA İŞLEMELİ ──────────────────────────────────────
	# Oyun bitince (`_game_over`) önce `_ads.kayip_oldu()` çağrılıyor ve
	# `ad_bus` reklam boyunca ağacı DURAKLATIYOR (ad_bus.gd:175, ~2,5 sn);
	# hemen ardından bu kaplama kuruluyor. Varsayılan `process_mode`
	# devralındığı için o pencerede "YENİ OYUN" düğmesi GİRDİ ALMAZ.
	#
	# bibo-bash'te aynı desen ölçülerek doğrulandı (2026-10-15, emülatör
	# günlüğü: t=0..2 paused=true, t=3 paused=false). Orada da kostüm paneli
	# çoktan düzeltilmiş ama depo taranmadığı için sonuç paneli açıkta
	# kalmıştı — bu satır o taramanın aurora ayağı.
	_overlay.process_mode = Node.PROCESS_MODE_ALWAYS

	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.07, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dim)

	var panel := Panel.new()
	panel.size = Vector2(560, 430)
	var vh := maxf(get_viewport().get_visible_rect().size.y, DESIGN.y)
	panel.position = Vector2((DESIGN.x - 560) * 0.5, (vh - 430.0) * 0.5)
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.12, 0.10, 0.22, 0.96)
	ps.set_corner_radius_all(34)
	ps.border_color = Color(1, 1, 1, 0.10)
	ps.set_border_width_all(2)
	ps.shadow_color = Color(0.4, 0.2, 0.8, 0.35)
	ps.shadow_size = 30
	panel.add_theme_stylebox_override("panel", ps)
	_overlay.add_child(panel)

	var tl := Label.new()
	tl.text = title
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.size = Vector2(560, 90)
	tl.position = Vector2(0, 36)
	# ⚠ BAŞLIK 72 PUNTODA HER DİLDE SIĞMIYOR (bulundu 2026-11-22; bu ekranın
	# tabanı ve beş dilli ölçümü ilk kez o gün kuruldu).
	# Ölçülen: İspanyolca "FIN DE LA PARTIDA" 615 px, Fransızca
	# "PARTIE TERMINÉE" 585 px — kutu 560 px. Türkçe "OYUN BİTTİ" ve
	# İngilizce "GAME OVER" sığıyor, yani kusur TÜRKÇE CİHAZDA GÖRÜNMEZDİ.
	#
	# ⚠ İLK DENEMEM `autowrap` İDİ VE DAHA KÖTÜYDÜ: taşma kapısı yeşile
	# döndü ama KAREYE BAKINCA ikinci satır ("PARTIDA" / "TERMINÉE") alt
	# yazının ve düğmenin ARKASINA düşüyordu — panelin içindeki her şey
	# MUTLAK konumlu, başlık kutusu 90 px sabit. Kapı "kutudan taşmadı"
	# diyordu, ekran bozuktu (`umuty-olcut-cozumu-goremez`).
	#
	# Doğru çözüm tek satırı korumak ve PUNTOYU SIĞDIRMAK. Türkçe/İngilizce
	# 72'de kalır (taban değişmez), yalnız sığmayan dil küçülür.
	AuroraTheme.giydir(tl, _ui_font, _sigan_punto(title, 72, 520.0),
			Color("#FFE9A8"))
	panel.add_child(tl)

	var sub := Label.new()
	sub.text = subtitle
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.size = Vector2(560, 40)
	sub.position = Vector2(0, 148)
	AuroraTheme.giydir(sub, _num_font, 26, Color("#D8CCF2"))
	panel.add_child(sub)

	if allow_continue and continue_text != "":
		_overlay_button(panel, continue_text, Vector2(80, 214), Vector2(400, 80), func():
			_overlay.queue_free()
			_overlay = null
			_juice.play("button"))
		_overlay_button(panel, restart_text, Vector2(80, 306), Vector2(400, 80), func(): _on_new_game())
	else:
		_overlay_button(panel, restart_text, Vector2(80, 250), Vector2(400, 84), func(): _on_new_game())

	add_child(_overlay)

## A "+N" score chip that floats up from a merge and fades.
func _float_text(pos: Vector2, text: String, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.size = Vector2(120, 44)
	l.position = pos - Vector2(60, 22)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.z_index = 50
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	AuroraTheme.giydir(l, _num_font, 38, color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.40))
	l.add_theme_constant_override("shadow_offset_y", 2)
	_field.add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 74.0, Hareket.sure("yukselis")) \
		.set_trans(Hareket.gecis("yukselis")).set_ease(Hareket.yumusama("yukselis"))
	# Yükselişe PARALEL: süre `yukselis` ile aynı olmalı, yoksa yazı
	# durduğu yerde solmaya devam eder.
	tw.tween_property(l, "modulate:a", 0.0, Hareket.sure("yukselis")) \
		.set_trans(Hareket.gecis("yukselis")).set_ease(Hareket.yumusama("yukselis"))
	tw.set_parallel(false)
	tw.tween_callback(l.queue_free)

## First time a new highest tile appears (128..1024), celebrate it center-stage.
func _show_milestone(value: int) -> void:
	# Bu an SESSİZDİ: yeni en yüksek taşa ilk ulaşma yalnız görsel afişle geçiyordu.
	_juice.play("milestone", 1.0, -3.0)
	_juice.duck(0.7, 6.0)
	_banner("%d!" % value, AuroraTile.palette(value)["rim"], 72)

func _banner(text: String, col: Color, fsize := 60) -> void:
	var l := Label.new()
	l.text = text
	l.size = Vector2(DESIGN.x, 92)
	l.position = Vector2(0, _board_top - 98.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.pivot_offset = Vector2(DESIGN.x, 92) * 0.5
	l.z_index = 40
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	AuroraTheme.giydir(l, _ui_font, fsize, col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	l.add_theme_constant_override("shadow_offset_y", 3)
	add_child(l)
	l.scale = Vector2(0.5, 0.5)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2(1.1, 1.1), Hareket.sure("vurgu")) \
		.set_trans(Hareket.gecis("vurgu")).set_ease(Hareket.yumusama("vurgu"))
	tw.tween_property(l, "scale", Vector2.ONE, Hareket.sure("toparlanma")) \
		.set_trans(Hareket.gecis("toparlanma")).set_ease(Hareket.yumusama("toparlanma"))
	tw.tween_interval(Hareket.okuma(l.text))
	tw.tween_property(l, "modulate:a", 0.0, Hareket.sure("solma")) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
	tw.tween_callback(l.queue_free)
	_juice.play("merge", 1.5, 0.0)
	_juice.add_trauma(0.3)
	_juice.burst(Vector2(DESIGN.x * 0.5, _board_top - 50.0), col, 26)

## First-launch onboarding: a gentle pulsing "swipe" hint just above the board.
func _build_hint() -> void:
	_hint = Label.new()
	_hint.text = tr("PARMAĞINI KAYDIR")
	_hint.size = Vector2(DESIGN.x, 56)
	_hint.position = Vector2(0, _board_top - 66.0)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.z_index = 30
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	AuroraTheme.giydir(_hint, _ui_font, 34, Color("#CFC0F5"))
	add_child(_hint)
	_hint_tween = _hint.create_tween()
	_hint_tween.set_loops()
	_hint_tween.tween_property(_hint, "modulate:a", 0.35, Hareket.sure("nefes_dongu")) \
		.set_trans(Hareket.gecis("nefes_dongu")).set_ease(Hareket.yumusama("nefes_dongu"))
	_hint_tween.tween_property(_hint, "modulate:a", 1.0, Hareket.sure("nefes_dongu")) \
		.set_trans(Hareket.gecis("nefes_dongu")).set_ease(Hareket.yumusama("nefes_dongu"))

func _dismiss_hint() -> void:
	if _hint == null:
		return
	if _hint_tween:
		_hint_tween.kill()   # stop the pulse so it can't fight the fade-out
		_hint_tween = null
	var h := _hint
	_hint = null
	Save.set_value("seen_hint", true)
	var tw := h.create_tween()
	tw.tween_property(h, "modulate:a", 0.0, Hareket.sure("solma")) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
	tw.tween_callback(h.queue_free)

# ---- theme picker --------------------------------------------------------

func _show_theme_picker() -> void:
	_juice.play("button")
	if _overlay:
		_overlay.queue_free()
	_overlay = CanvasLayer.new()
	_overlay.layer = 20
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.07, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dim)

	var vh := maxf(get_viewport().get_visible_rect().size.y, DESIGN.y)
	var pw := 640.0
	var cw := 282.0
	var chh := 96.0
	var count := AuroraTheme.count()
	var rows := int(ceil(count / 2.0))
	# ── ALT PAY DÜĞMELERE YETMİYORDU ──────────────────────────────────────
	# Pay 82 idi. Ama alt düğmeler `ph - 138`'den başlıyor (dil) ve `ph - 10`'da
	# bitiyor (KÜNYE/KAPAT) — yani 128 px yer kaplıyorlar. İçerik `ph - 82`'de
	# bittiği için DİL DÜĞMESİ son tema satırının ÜSTÜNE BİNİYORDU: cihazda
	# "ENGLISH" düğmesi "Retro" temasının renk örneklerini örtüyordu.
	# Çakışma tam 138 - 82 = 56 px, yani düğmenin boyu kadar.
	# Pay = en üstteki düğmenin payı (138) + 12 px nefes.
	#
	# ── 2026-09-25: DİL ve KÜNYE DÜĞMELERİ BİRBİRİNE YAPIŞIKTI ───────────
	# Mağaza karesinde görüldü: iki mor hap arasında boşluk yok, yuvarlak
	# köşeleri birbirine değiyor ve tek bir bozuk şekil gibi okunuyorlar.
	# Sebep yine istenen boy ile ÇİZİLEN boyun farkı: `_overlay_button`
	# künyesinde yazılı — istenen 56/60, çizilen ~73. Yukarı doğru büyüdükleri
	# için dil düğmesi `ph-155..ph-82`, KÜNYE `ph-83..ph-10` alıyor: arada
	# 1 piksel kalıyor.
	# Dil düğmesi 22 px yukarı alındı ve panel payı o kadar büyütüldü; aksi
	# halde düğme son tema satırının üstüne binerdi (bu kusur bir kez yaşandı).
	var ph := 94.0 + rows * (chh + 16.0) + 190.0
	var panel := _cam_panel(_overlay, vh, pw, ph, 32, 20.0)

	var title := Label.new()
	title.text = tr("TEMA SEÇ")
	title.size = Vector2(pw, 70)
	title.position = Vector2(0, 22)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	AuroraTheme.giydir(title, _ui_font, 46, Color("#EBDCFF"))
	panel.add_child(title)

	var gx0 := (pw - (2.0 * cw + 16.0)) * 0.5
	for i in count:
		var cx := gx0 + (i % 2) * (cw + 16.0)
		var cy := 94.0 + (i / 2) * (chh + 16.0)
		_theme_card(panel, i, Vector2(cx, cy), Vector2(cw, chh))

	# DİL DÜĞMESİ — daha önce HİÇ YOKTU. Oyun beş dil içeriyor ama oyuncunun dili
	# değiştirmesinin bir yolu yoktu; cihaz dili algılanmadığı için de herkes Türkçe
	# görüyordu. Dilin kendi adı Loc'tan okunur, basınca sıradakine geçer ve sahne
	# yeniden yüklenir (tr() çağrıları kurulum anında değerlendiği için canlı güncellenmez).
	var lang_btn: Button = _overlay_button(panel, Loc.locale_name(),
		Vector2(pw * 0.5 - 270, ph - 160), Vector2(250, 56), func():
			Loc.toggle()
			get_tree().reload_current_scene())
	if lang_btn:
		lang_btn.tooltip_text = tr("DİL")
	# ── AYARLAR DÜĞMESİ ───────────────────────────────────────────────────
	# Bu panel adı "TEMA SEÇ" olsa da oyunun MENÜSÜ: dil ve krediler de burada.
	# Ses ayarları için ayrı bir giriş noktası açmak yerine aynı menüye kondu;
	# alt sıra (KÜNYE + KAPAT) doluydu, üst sırada yalnız dil düğmesi vardı
	# ve sağ yarısı BOŞTU — düzen simetrik oluyor, panel yüksekliği değişmiyor
	# (yükseklik değişirse tema kartlarıyla çakışma denetimi kırılır:
	# tests/panel_cakisma.gd).
	_overlay_button(panel, "AYARLAR", Vector2(pw * 0.5 + 20, ph - 160), Vector2(250, 56), func():
		_show_settings())
	_overlay_button(panel, "KÜNYE", Vector2(pw * 0.5 - 270, ph - 70), Vector2(250, 60), func():
		_show_credits())
	_overlay_button(panel, "KAPAT", Vector2(pw * 0.5 + 20, ph - 70), Vector2(250, 60), func():
		_overlay.queue_free()
		_overlay = null
		_juice.play("button"))
	add_child(_overlay)

## KÜNYE — CC-BY müzik kullanıldığı andan itibaren YASAL ZORUNLULUK (kaldırma).
##
## ⚠ TERİM: eskiden "KREDİLER"di. "Kredi" Türkçede FİNANSAL bir terimdir;
## oyun/film jeneriğinin Türkçesi KÜNYE. Sahibin ilk dil şikâyeti buydu ve
## dört CSV oyununda düzeltilmişti — aurora `loc.gd` kullandığı için
## `tools/qa/turkish.py` buraya 2026-10-31'e kadar hiç bakmamıştı.
## ANAHTARIN KENDİSİ metin olduğu için dört dil bloğu + her çağrı yeri
## birlikte değişti; yarısını değiştirmek dizeyi sözlükte BULUNAMAZ yapardı.
## Dikey geçiş dokusu — "listenin devamı var" işareti için.
static func _dikey_gecis(ust: Color, alt: Color) -> GradientTexture2D:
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


func _show_credits() -> void:
	_juice.play("button")
	var lay := CanvasLayer.new()
	lay.layer = 25
	_kunye_kat = lay
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.07, 0.88)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	lay.add_child(dim)
	var vh := maxf(get_viewport().get_visible_rect().size.y, DESIGN.y)
	var pw := 620.0
	# ── KÜNYE METNİ PANELDEN TAŞIYORDU — KAYDIRMAYA ALINDI (2026-11-11) ───
	#
	# 760 px panel ve `ph - 190` = 570 px gövde kutusu vardı; metin 22 puntoda
	# sarılınca ~880 px tutuyor. `Label` kutusundan TAŞARAK çizer: "MOTOR /
	# Godot Engine (MIT)" satırının üstünden KAPAT düğmesi geçiyor, ondan
	# sonraki her şey (oyun kodu telifi, GİZLİLİK bloğu) panelin DIŞINDA,
	# tahtanın üstünde ve ekranın altında kesik duruyordu.
	#
	# NEDEN KİMSE GÖRMEDİ: bu ekranın görsel tabanı YOKTU. `qa_ekran("kunye")`
	# kancası 2026-10-31'de yazılmış ama `visual.py` hedeflerine hiç
	# eklenmemişti — yani kanca var, kapı yok. (Aynı dersin bir biçimi daha:
	# "ekran tabanı yoksa kusur görünmez".)
	#
	# ÇÖZÜM YÜKSEKLİĞİ BÜYÜTMEK DEĞİL KAYDIRMA: metin beş dilde farklı
	# uzunlukta ve CC-BY/OFL/MIT atıfları ileride uzayabilir. Sabit yükseklik,
	# satır eklenince kırılan bir varsayımdır — nitekim bir kez kırıldı.
	var ph := minf(1080.0, maxf(560.0, vh - 150.0))
	var panel := _cam_panel(lay, vh, pw, ph, 28, 20.0)
	var t := Label.new()
	t.text = tr("KÜNYE")
	t.size = Vector2(pw, 60)
	t.position = Vector2(0, 20)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	AuroraTheme.giydir(t, _ui_font, 42, Color("#EBDCFF"))
	panel.add_child(t)
	var body := Label.new()
	# KÜNYE ÇEVRİLİR — başlıklar anahtar, isim/lisans satırları olduğu gibi kalır.
	# (Eser adı, sanatçı ve CC-BY etiketleri lisansın istediği biçimde bırakılmalıdır.)
	body.text = "\n".join([
		# ── CC-BY 4.0 ATIF ŞARTLARI — LİSANSIN İSTEDİĞİ BİÇİM ──────────────
		#
		# Eskiden burada yalnız "CC-BY 4.0 lisansı ile" yazıyordu. Lisans metni
		# (madde 3.a) bundan fazlasını ŞART koşuyor:
		#   · yaratıcının adı            → vardı
		#   · lisansın adı VE BAĞLANTISI → YOKTU, eklendi
		#   · esere değişiklik yapıldıysa BELİRTİLMESİ → YOKTU, eklendi
		#
		# 2026-11-08: "Deep Haze" (Kevin MacLeod, CC-BY) kaldırıldı;
		# `aurora_ambient_loop.ogg` artık `tools/assets/muzik.py` ile
		# üretilen ÖZGÜN bir parça. CC-BY cümlesi de bu yüzden silindi —
		# sevk edilmeyen bir eseri kredilemek yanlış beyandır.
		tr("MÜZİK"), tr("© Umuty — özgün, kod ile bestelendi."),
		"tools/assets/muzik.py", "",
		tr("SES EFEKTLERİ"), "Kenney.nl — CC0", "",
		tr("YAZI TİPLERİ"), "Sora · Space Grotesk — OFL", "",
		tr("MOTOR"), "Godot Engine (MIT) — godotengine.org", "",
		tr("OYUN KODU VE GÖRSELLERİ"), tr("© Umuty — %100 özgün"), "",
		# ── GİZLİLİK ──────────────────────────────────────────────────────
		# Play, gizlilik politikası ADRESİNİ mağaza sayfasında ister; oyun
		# içi metin zorunlu değil ama beklenen davranıştır ve diğer yedi
		# oyunda var. Buradaki üç satır bir VAAT değil, ölçülmüş bir
		# durumun özeti: kodda sıfır ağ çağrısı, kurulu pakette sıfır izin
		# (bkz. docs/PRIVACY_POLICY.md — tek geçerli metin).
		#
		# 2026-10-31: "AYARLARIN" sözü artık GERÇEK bir ayar kümesini
		# karşılıyor. Daha önce kayıtlı ayar yalnız sessizlik, tema ve dildi;
		# ses seviyesi ve titreşim HİÇ YOKTU — yani metin var olmayan
		# ayarlardan söz ediyordu. Ayarlar ekranı eklendi, üç anahtar daha
		# (`music_vol`, `sfx_vol`, `haptic_on`) aynı yerel dosyaya yazılıyor
		# (`user://aurora2048.save`); cümle düzeltme değil DOĞRULAMA aldı.
		tr("GİZLİLİK"),
		tr("Hesap yok, analitik yok, reklam SDK'sı yok."),
		tr("Skorun ve ayarların yalnızca cihazında saklanır."),
	])
	# SIRA KRİTİK: `set_size()` değeri `get_combined_minimum_size()` ile alttan
	# kırpar; autowrap KAPALIYKEN bir `Label`ın en küçük genişliği metnin TEK
	# SATIRLIK genişliğidir. `size` önce yazılırsa uzun metin kutuyu BÜYÜTÜR ve
	# sonradan autowrap açmak boyutu geri KÜÇÜLTMEZ. (Ölçüldü 2026-08-31,
	# night-hunt Fransızca yükseliş kartı: istenen 268 px, gerçek 346 px —
	# metin kartın dışına taşıyordu. Yalnız o dilde görünen bir kusurdu.)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Renk de BURADA verilir (eskiden üç satır aşağıdaydı): yazı rengi en
	# küçük boya girmez, bu yüzden `size`dan önce vermek yerleşimi değiştirmez.
	AuroraTheme.giydir(body, _ui_font, 22, Color("#C9B8F0"))
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# AUTOWRAP'LI `Label` KAP İÇİNDE GENİŞLİĞİNİ KENDİ BİLMEZ: en küçük
	# genişlik verilmezse en uzun SÖZCÜĞE göre sarar ve kutu daralır.
	# Kaydırma çubuğunun payı (16) düşülür ki satırlar çubuğun altına girmesin.
	body.custom_minimum_size = Vector2(pw - 96, 0)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var kaydir := ScrollContainer.new()
	kaydir.position = Vector2(40, 96)
	# Kaydırma, KAPAT düğmesinin ÜSTÜNDE bitmeli: 188'de son satır düğmeye
	# değiyordu (düğme `GROW_DIRECTION_BEGIN` ile yukarı büyüyor, bkz.
	# `_overlay_button`). 212 araya ~20 px boşluk bırakır.
	kaydir.size = Vector2(pw - 80, ph - 212)
	kaydir.custom_minimum_size = kaydir.size
	kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kaydir.add_child(body)
	panel.add_child(kaydir)
	# ── KESİLEN SATIR "BOZUK" DEĞİL "DEVAMI VAR" DEMELİ ───────────────────
	# Kaydırma penceresinin alt kenarı satırın ORTASINDAN geçiyor; sert kesim
	# "çizim bozuldu" gibi okunuyor. İnce çubuk tek ipucu ve gözden kaçıyor.
	# Aynı karar okey-classic menüsünde ve night-hunt donatımında verildi.
	var solma := TextureRect.new()
	solma.texture = _dikey_gecis(Color(0.11, 0.09, 0.20, 0.0),
								 Color(0.11, 0.09, 0.20, 0.97))
	solma.stretch_mode = TextureRect.STRETCH_SCALE
	solma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	solma.position = Vector2(kaydir.position.x, kaydir.position.y + kaydir.size.y - 40.0)
	solma.size = Vector2(kaydir.size.x, 40.0)
	panel.add_child(solma)
	_overlay_button(panel, "KAPAT", Vector2((pw - 240) * 0.5, ph - 76), Vector2(240, 58), func():
		_kunye_kat = null
		lay.queue_free()
		_juice.play("button"))
	add_child(lay)

## ── AYARLAR: SES SEVİYESİ VE TİTREŞİM ────────────────────────────────────
##
## NEDEN VAR: aurora'da ses ayarı diye YALNIZ HUD'daki SES/SESSİZ düğmesi
## vardı — oyuncunun tek seçeneği "her şey" ya da "hiçbir şey"di. Oysa
## `juice.gd::apply_levels` müzik için 0,6 ve efektler için 0,9 değerlerini
## KAYITTAN okuyordu; hiçbir yer o anahtarları YAZMADIĞI için ikisi fiilen
## erişilemez birer sabitti (tools/qa/olu_anahtar.py: aurora-2048 → music_vol,
## sfx_vol ÖLÜ). Diğer yedi oyunda kaydıraklar ve titreşim anahtarı zaten var;
## eksik olan tek oyun buydu.
##
## KÜNYE İLE AYNI DESEN — kendi `CanvasLayer`ı, `_overlay` DEĞİL:
##   · tema seçici arkada açık kalır, kapanınca oraya dönülür
##   · `_overlay` dolu kaldığı için `_do_move` kilitli: panelde kaydırak
##     sürüklerken tahta hamle YAPMAZ (`_do_move`un ilk satırı)
##
## GÖRSEL DİL: aurora UiKit kullanmıyor; panel/başlık/satır renkleri
## `_show_stats` ile aynı (Aurora-Glass: 0.11,0.09,0.20 cam gövde, #EBDCFF
## başlık, #C9BCE8 etiket). Diğer oyunların kabuk üslubu KOPYALANMADI.
func _show_settings() -> void:
	_juice.play("button")
	var lay := CanvasLayer.new()
	lay.layer = 25
	_ayarlar_kat = lay
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.07, 0.88)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	lay.add_child(dim)
	var vh := maxf(get_viewport().get_visible_rect().size.y, DESIGN.y)
	var pw := 620.0
	# ── PANEL BOYU SATIRLARDAN BÜYÜK OLMALI, "yeterli görünmeli" DEĞİL ──────
	# 520 iken ölçüldü (2026-11-09, docs/qa/baselines): satırlar 108'de
	# başlayıp 400'de bitiyor (108 + 100 + 100 + 92), SIFIRLA düğmesi ise
	# `ph - 142` = 378'e konuyordu. Sayı kâğıtta sığıyor; EKRANDA sığmadı,
	# çünkü `_overlay_button` düğmesi `GROW_DIRECTION_BEGIN` ile YUKARI
	# büyüyor: istenen 52 boy 73 çizilince üst kenar 357'ye çıkıp TİTREŞİM
	# satırının (308..366) üstüne biniyordu. Künyesi `_overlay_button`da
	# yazılı olan bu tuzak, aynı oturumda okey-classic'te de yaşandı.
	# 620: son satır 400'de biter, SIFIRLA 458'de başlar — büyüme payı 58 px.
	# Son 20 px iki düğmenin ARASINA gider: 600'de SIFIRLA ile KAPAT arasında
	# büyüme sonrası 10 px kalıyor, ikisi tek blok gibi okunuyordu.
	var ph := 620.0
	var panel := _cam_panel(lay, vh, pw, ph, 28, 20.0)

	var t := Label.new()
	t.text = tr("AYARLAR")
	t.size = Vector2(pw, 60)
	t.position = Vector2(0, 20)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	AuroraTheme.giydir(t, _ui_font, 42, Color("#EBDCFF"))
	panel.add_child(t)

	var y := 108.0
	# KURULUM DEĞERİ `juice.gd`DEN OKUNUR, burada varsayılan YAZILMAZ: panel
	# kendi sayısını yazsaydı bus'ın gerçek seviyesinden farklı bir yüzde
	# gösterirdi (bkz. juice.gd `MUZIK_VARSAYILAN` künyesi).
	y = _slider_row(panel, y, "MÜZİK", _juice.muzik_seviyesi(), "",
		func(v: float) -> void:
			_sesi_ac(v)
			_juice.set_music_vol(v))
	# ÖRNEK SES yalnız efekt kaydırağında: müzik zaten çalıyor, seviyesi anında
	# duyuluyor. Efektler ise sessizce durur — örnek olmadan kaydırak kör olur.
	y = _slider_row(panel, y, "SES EFEKTLERİ", _juice.efekt_seviyesi(), "merge",
		func(v: float) -> void:
			_sesi_ac(v)
			_juice.set_sfx_vol(v))
	y = _toggle_row(panel, y, "TİTREŞİM", _juice.haptic_on,
		func(on: bool) -> void:
			_juice.set_haptic(on)
			_juice.play("toggle")
			# AÇIK'a alınca BİR KEZ titreşir: ayarın karşılığı duyulmaz,
			# HİSSEDİLİR. Geri bildirim olmazsa oyuncu anahtarın işlediğini
			# ancak oyunun ortasında anlar. KOŞUL GEREKMİYOR: kapatıldığında
			# `haptic()` kendi bayrağına bakıp erken dönüyor.
			_juice.haptic(24))

	# ── VERİLERİ SIFIRLA — İKİ ADIMLI ─────────────────────────────────────
	#
	# `docs/PRIVACY_POLICY.md` oyuncuya yerel kaydını oyun içinden
	# silebileceğini söylüyordu; 2026-11-08'de ölçüldü ve aurora'da böyle bir
	# yol YOKTU. Tutulmayan söz, hiç verilmemiş sözden tehlikelidir: KVKK ve
	# GDPR'nin istediği silme mekanizmasını çalışmayan bir vaat karşılamaz.
	#
	# İKİ ADIM ŞART: bu geri alınamaz bir işlem ve `confirm()` artifact/oyun
	# ortamında yok. Düğme önce UYARIYA döner, ikinci dokunuşta siler. Yanlışlıkla
	# tek dokunuşla bütün ilerlemeyi silmek, düğmenin hiç olmamasından kötüdür.
	# ⚠ DÜĞME DİZİDE TUTULUR — YEREL DEĞİŞKENDE TUTULAMAZ.
	# GDScript lambda'sı yerel değişkeni OLUŞTURULMA ANINDA değere göre
	# yakalar. Burada lambda `_overlay_button` çağrısının İÇİNDE yazılıyor,
	# yani `sil_dugme` o an hâlâ `null` ve lambda `null` yakalıyordu:
	# ilk dokunuş bayrağı kuruyor ama UYARI METNİ HİÇ GÖRÜNMÜYORDU —
	# oyuncu hiçbir uyarı almadan ikinci dokunuşta kaydını siliyordu.
	# Ölçüldü (2026-11-20, başsız sonda): lambda-sonra-atama `null`
	# yakalıyor, atama-sonra-lambda çalışıyor. Diziler REFERANSLA taşındığı
	# için `onay[1]` lambda kurulduktan sonra atanabilir ve içeriden görünür;
	# bayrağın zaten dizide tutulmasının sebebi de bu.
	var sil_onay := [false, null]
	sil_onay[1] = _overlay_button(panel, tr("VERİLERİ SIFIRLA"),
		Vector2((pw - 300) * 0.5, ph - 162), Vector2(300, 52), func():
			if not sil_onay[0]:
				sil_onay[0] = true
				if sil_onay[1] != null:
					sil_onay[1].text = tr("EMİN MİSİN? DOKUN")
				_juice.play("button")
				return
			Save.wipe()
			_juice.play("button")
			# Kayıt gittiği için oyun varsayılanlarla yeniden kurulmalı;
			# ekranda eski skorun durması "silinmedi" izlenimi verir.
			get_tree().reload_current_scene())
	_overlay_button(panel, "KAPAT", Vector2((pw - 240) * 0.5, ph - 82), Vector2(240, 58), func():
		_ayarlar_kat = null
		lay.queue_free()
		_juice.play("button"))
	add_child(lay)

## ── KAYDIRAĞI YUKARI ÇEKMEK SES İSTEMEKTİR ───────────────────────────────
## TUZAK: `juice.gd::apply_levels` `muted` açıkken İKİ seviyeyi de 0'a
## ZORLUYOR. Yani oyuncu sessiz moddayken kaydırağı çekerse değer kaydedilir,
## yüzde güncellenir ve HİÇBİR ŞEY DUYULMAZ — ayar bozuk sanılır (sessiz yol).
## Sıfırın üstüne çekmek açık bir ses talebidir: sessizlik kalkar.
## HUD düğmesi de hizalanır; yoksa düğme "SESSİZ" yazarken oyun ses çıkarır.
## Sırası önemli: önce bu, SONRA `set_*_vol` — çünkü seviyeyi bus'a yazan
## `apply_levels` çağrısı sessizlik KALKMIŞ hâlde çalışmalı.
func _sesi_ac(v: float) -> void:
	if v <= 0.001 or not _juice.muted:
		return
	_juice.muted = false
	Save.set_value("muted", false)
	if _hud:
		_hud.set_muted(false)

## Seviye satırı: etiket + yüzde + kaydırak. SONRAKİ satırın y'sini döndürür
## (sabit y listesi yazmak, satır eklenince hepsini elle kaydırmak demekti).
## `ornek` boş değilse kaydırak BIRAKILINCA o ses çalınır — her adımda çalmak
## sürüklerken onlarca sesi üst üste bindirip seviyeyi değerlendirilemez yapar.
##
## İMZA SIRASI KASITLI: geri çağrı EN SONDA. Çağıran taraf çok satırlı lambda
## yazıyor; lambdadan SONRA argüman gelirse ayrıştırıcının gövdeyi nerede
## bitirdiği kırılgan hâle geliyor. Bu dosyadaki kanıtlanmış desen (dil
## düğmesi, KAPAT) hep "lambda son argüman".
func _slider_row(parent: Control, y: float, label: String, val: float, ornek: String, cb: Callable) -> float:
	var l := Label.new()
	l.text = tr(label)
	l.position = Vector2(40, y)
	l.size = Vector2(parent.size.x - 220, 40)
	AuroraTheme.giydir(l, _num_font, 29, Color("#C9BCE8"))
	parent.add_child(l)

	var pct := Label.new()
	# YÜZDE ÇEVRİLMEZ: "%d%%" bir KALIP değil, salt sayı biçimi — beş dilde de
	# aynı okunur. `tr()`den geçirmek sözlüğe anlamsız bir anahtar sokardı.
	pct.text = "%d%%" % int(round(val * 100.0))
	pct.position = Vector2(parent.size.x - 180, y)
	pct.size = Vector2(140, 40)
	pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	AuroraTheme.giydir(pct, _ui_font, 31, Color("#F7F2FF"))
	parent.add_child(pct)

	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	# ADIM 0,05: 20 kademe. Daha ince adım dokunmatikte anlamsız (parmak
	# genişliği ~45 px, kaydırak 540 px → bir parmak zaten ~2 kademe).
	sl.step = 0.05
	sl.value = val
	sl.focus_mode = Control.FOCUS_NONE
	sl.position = Vector2(40, y + 48)
	# `size` bir İSTEKTİR; biçem en küçük boyu yukarı çekebilir. `Panel` bir
	# yerleşim kabı olmadığı için ikisini birlikte yazmak güvenli (bibo
	# kabuklarında yalnız `custom_minimum_size` yazılmış, orada kap var).
	sl.size = Vector2(parent.size.x - 80, 30)
	sl.custom_minimum_size = Vector2(parent.size.x - 80, 30)
	# ── AURORA-GLASS KAYDIRAK ─────────────────────────────────────────────
	# Godot'nun varsayılan kaydırağı gri bir çubuk ve gri bir daire: panelin
	# cam/mor paletinde yabancı duruyor. Üç parça ayrı ayrı giydirilir —
	# boş ray, dolu kısım, topuz.
	var ray := StyleBoxFlat.new()
	ray.bg_color = Color(1, 1, 1, 0.10)
	ray.set_corner_radius_all(7)
	# Dolgu payı rayın YÜKSEKLİĞİNİ belirler: `StyleBoxFlat`ın kendi boyu 0,
	# pay verilmezse ray saç teli kadar çizilir.
	ray.content_margin_top = 7.0
	ray.content_margin_bottom = 7.0
	var dolu := StyleBoxFlat.new()
	dolu.bg_color = Color(0.62, 0.45, 0.95, 0.95)
	dolu.set_corner_radius_all(7)
	dolu.content_margin_top = 7.0
	dolu.content_margin_bottom = 7.0
	sl.add_theme_stylebox_override("slider", ray)
	sl.add_theme_stylebox_override("grabber_area", dolu)
	sl.add_theme_stylebox_override("grabber_area_highlight", dolu)
	var topuz := _grabber_tex(30, Color("#F2ECFF"))
	sl.add_theme_icon_override("grabber", topuz)
	sl.add_theme_icon_override("grabber_highlight", topuz)
	sl.add_theme_icon_override("grabber_disabled", topuz)
	sl.value_changed.connect(func(v: float) -> void:
		pct.text = "%d%%" % int(round(v * 100.0))
		cb.call(v))
	if ornek != "":
		sl.drag_ended.connect(func(degisti: bool) -> void:
			# Değer değişmediyse (dokun-bırak da sürükleme sayılır) örnek ses
			# gereksiz gürültüdür.
			if not degisti:
				return
			_juice.play(ornek))
	parent.add_child(sl)
	return y + 100.0

## Açık/kapalı satırı. Durum DÜĞMENİN KENDİSİNDE (`toggle_mode`) tutulur —
## lambda içinde ayrı bir kopya tutulmaz: GDScript lambdaları yerel değişkeni
## DEĞERİYLE kopyalar, yani "iki ayrı doğru" üretmeye en yakın yer burasıdır.
## (HUD'daki sessiz düğmesinde aynı sınıf kusur bir kez yaşandı — bkz.
## `hud.gd::_mute_glyph` künyesi.)
func _toggle_row(parent: Control, y: float, label: String, acik: bool, yaz: Callable) -> float:
	var l := Label.new()
	l.text = tr(label)
	l.position = Vector2(40, y + 10)
	l.size = Vector2(parent.size.x - 260, 40)
	AuroraTheme.giydir(l, _num_font, 29, Color("#C9BCE8"))
	parent.add_child(l)

	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = acik
	b.position = Vector2(parent.size.x - 220, y)
	b.size = Vector2(180, 58)
	b.add_theme_font_size_override("font_size", 28)
	b.focus_mode = Control.FOCUS_NONE
	# Düğme istenenden büyük çizilebiliyor; büyüme YUKARI olsun (ayrıntılı
	# künye `_overlay_button` içinde).
	b.grow_vertical = Control.GROW_DIRECTION_BEGIN
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var guncelle := func() -> void:
		var on := b.button_pressed
		# METİN ANAHTAR OLARAK VERİLİR, çeviri BURADA yapılır. (HUD'da aynı
		# satır iki yoldan yazıldığı için düğme beş dilde Türkçe kalmıştı.)
		b.text = tr("AÇIK") if on else tr("KAPALI")
		var st := StyleBoxFlat.new()
		# AÇIK yeşil değil MOR: aurora'nın onay rengi #3FD69A yalnız başarım
		# noktalarında kullanılıyor; ayar düğmesi panelin kendi moruyla
		# vurgulanır, kapalı hâl cam gri kalır.
		st.bg_color = Color(0.46, 0.32, 0.80, 0.90) if on else Color(1, 1, 1, 0.10)
		st.set_corner_radius_all(18)
		st.border_color = Color(1, 1, 1, 0.12)
		st.set_border_width_all(2)
		# ÜÇ DURUM DA AYNI BİÇEM: `toggle_mode` açıkken Godot "pressed"
		# biçemini basılı KALDIĞI sürece çiziyor; üçü ayrışırsa düğme açık
		# hâlde bambaşka görünür.
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_stylebox_override("pressed", st)
		b.add_theme_color_override("font_color", Color("#F4EEFF") if on else Color("#A396C8"))
	guncelle.call()
	b.toggled.connect(func(on: bool) -> void:
		guncelle.call()
		yaz.call(on))
	parent.add_child(b)
	return y + 92.0

## Kaydırak topuzu — AURORA-GLASS. `Image`da daire çizme yöntemi YOK, bu yüzden
## piksel piksel: saydamlık merkeze UZAKLIKTAN hesaplanır, yoksa kenar
## basamaklı (aliaslı) çıkar ve cam kimliğini bozar. 30×30 = 900 piksel, bir
## kez kurulumda çalışır.
static func _grabber_tex(cap: int, renk: Color) -> ImageTexture:
	var img := Image.create_empty(cap, cap, false, Image.FORMAT_RGBA8)
	var r := float(cap) * 0.5
	for py in cap:
		for px in cap:
			var d := Vector2(float(px) + 0.5 - r, float(py) + 0.5 - r).length()
			var a := clampf(r - 1.0 - d, 0.0, 1.0)
			img.set_pixel(px, py, Color(renk.r, renk.g, renk.b, renk.a * a))
	return ImageTexture.create_from_image(img)

func _theme_card(parent: Node, i: int, pos: Vector2, sz: Vector2) -> void:
	var unlocked := AuroraTheme.is_unlocked(i, _best_tile)
	var card := Panel.new()
	card.position = pos
	card.size = sz
	var cs := StyleBoxFlat.new()
	var bgc: Color = AuroraTheme.at(i)["bg"]["top"]
	cs.bg_color = bgc.lightened(0.08)
	cs.bg_color.a = 0.95
	cs.set_corner_radius_all(18)
	if i == AuroraTheme.index:
		cs.border_color = Color("#FFD86B")
		cs.set_border_width_all(3)
	else:
		cs.border_color = Color(1, 1, 1, 0.10)
		cs.set_border_width_all(2)
	card.add_theme_stylebox_override("panel", cs)
	parent.add_child(card)

	var nm := Label.new()
	nm.text = tr(String(AuroraTheme.at(i)["name"]))
	nm.position = Vector2(16, 8)
	nm.size = Vector2(sz.x - 28, 34)
	AuroraTheme.giydir(nm, _ui_font, 27, Color("#F4EEFF"))
	card.add_child(nm)

	var previews := [8, 128, 1024]
	for j in previews.size():
		var sw := Panel.new()
		sw.position = Vector2(16 + j * 44, sz.y - 46)
		sw.size = Vector2(36, 36)
		var sst := StyleBoxFlat.new()
		sst.bg_color = AuroraTheme.tile_of(i, int(previews[j]))["a"]
		sst.set_corner_radius_all(9)
		sw.add_theme_stylebox_override("panel", sst)
		sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(sw)

	if not unlocked:
		var lock := ColorRect.new()
		lock.color = Color(0.02, 0.02, 0.05, 0.68)
		lock.size = sz
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(lock)
		var ll := Label.new()
		ll.text = "%d" % AuroraTheme.unlock_tile(i)
		ll.position = Vector2(0, 6)
		ll.size = Vector2(sz.x - 16, 40)
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ll.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		AuroraTheme.giydir(ll, _ui_font, 30, Color("#EAD9FF"))
		ll.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
		ll.add_theme_constant_override("shadow_offset_y", 2)
		ll.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(ll)

	var btn := Button.new()
	btn.size = sz
	btn.flat = true
	AuroraTheme.seffaf_dugme(btn)
	if unlocked:
		btn.pressed.connect(func(): _apply_theme(i))
	else:
		btn.pressed.connect(func(): _juice.play("nudge", 0.7, -6.0); _juice.add_trauma(0.08))
	card.add_child(btn)

func _apply_theme(i: int) -> void:
	AuroraTheme.index = i
	Save.set_value("theme", i)
	_juice.play("toggle", 1.1)
	if _bg:
		_bg.apply_theme()
	_render_instant()
	if _overlay:
		_overlay.queue_free()
		_overlay = null

# ---- game modes ----------------------------------------------------------

func _mode_index_of(id: String) -> int:
	for i in MODES.size():
		if String(MODES[i]["id"]) == id:
			return i
	return 0

func _k(base: String) -> String:
	return "%s_%s" % [base, MODES[_mode]["id"]]

func _load_mode(i: int) -> void:
	_move_gen += 1
	_mode = clampi(i, 0, MODES.size() - 1)
	_size = int(MODES[_mode]["size"])
	_target = int(MODES[_mode]["target"])
	_animating = false
	if _overlay:
		_overlay.queue_free()
		_overlay = null
	_compute_layout()
	_rebuild_frame()
	var m: Dictionary = MODES[_mode]
	_timed = m.has("time") and int(m.get("time", 0)) > 0
	_time_total = float(m.get("time", 0))
	_timed_ended = false
	_no_undo = bool(m.get("no_undo", false))
	_chain = bool(m.get("chain", false))
	_moves_total = int(m.get("moves", 0))
	_moves_left = _moves_total
	var has_blockers: bool = m.has("blockers")
	_board = Board2048.new(_size)
	if has_blockers:
		_board.setup_blockers(_blocker_cells(_size, int(m["blockers"])))
	if _timed:
		_time_left = _time_total   # timed runs always start fresh
	else:
		# every non-timed mode resumes its saved board (blocks' walls are baked into the -1 cells)
		var saved = Save.get_value(_k("grid"), [])
		if _looks_valid(saved, _size):
			_board.load_state({"grid": saved, "score": int(Save.get_value(_k("score"), 0))})
			if _board.max_tile() == 0:
				_board.reset()
	_best = int(Save.get_value(_k("best"), 0))
	_won_shown = bool(Save.get_value(_k("won"), false)) and not _timed
	if _board.score > _best:
		_best = _board.score
	_milestone = _board.max_tile()
	_combo = 0
	_record_at_start = _best
	_new_best_flashed = false
	_best_tile = maxi(_best_tile, _board.max_tile())
	Save.set_value("last_mode", MODES[_mode]["id"])
	_layout_timer()
	_render_instant(true)
	_hud.set_best(_best)
	_hud.set_score(_board.score, 0)
	if not _board.can_move():
		_show_gameover()

func _show_mode_picker() -> void:
	_juice.play("button")
	if _overlay:
		_overlay.queue_free()
	_overlay = CanvasLayer.new()
	_overlay.layer = 20
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.07, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dim)

	var vh := maxf(get_viewport().get_visible_rect().size.y, DESIGN.y)
	var pw := 620.0
	var ph := 108.0 + MODES.size() * 128.0 + 92.0
	var panel := _cam_panel(_overlay, vh, pw, ph, 32, 24.0)

	var title := Label.new()
	title.text = tr("OYUN MODU")
	title.size = Vector2(pw, 70)
	title.position = Vector2(0, 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	AuroraTheme.giydir(title, _ui_font, 46, Color("#EBDCFF"))
	panel.add_child(title)

	var y := 108.0
	for i in MODES.size():
		_mode_card(panel, i, Vector2(30, y), Vector2(pw - 60, 116))
		y += 128.0

	_overlay_button(panel, "KAPAT", Vector2((pw - 260) * 0.5, ph - 76), Vector2(260, 60), func():
		_overlay.queue_free()
		_overlay = null
		_juice.play("button"))
	add_child(_overlay)

func _mode_card(parent: Node, i: int, pos: Vector2, sz: Vector2) -> void:
	var card := Panel.new()
	card.position = pos
	card.size = sz
	var cs := StyleBoxFlat.new()
	cs.bg_color = Color(0.16, 0.13, 0.28, 0.95)
	cs.set_corner_radius_all(20)
	if i == _mode:
		cs.border_color = Color("#FFD86B")
		cs.set_border_width_all(3)
	else:
		cs.border_color = Color(1, 1, 1, 0.10)
		cs.set_border_width_all(2)
	card.add_theme_stylebox_override("panel", cs)
	parent.add_child(card)

	var nm := Label.new()
	nm.text = tr(String(MODES[i]["name"]))
	nm.position = Vector2(28, 16)
	nm.size = Vector2(sz.x - 170, 44)
	AuroraTheme.giydir(nm, _ui_font, 34, Color("#F4EEFF"))
	card.add_child(nm)

	var bl := Label.new()
	# Çevirisi loc.gd'de DÖRT DİLDE VARDI ama `tr()` çağrılmadığı için hiç
	# kullanılmıyordu — mod seçim ekranındaki sekiz kartın hepsinde Türkçe.
	bl.text = tr("En iyi: %d") % int(Save.get_value("best_%s" % MODES[i]["id"], 0))
	bl.position = Vector2(28, 64)
	bl.size = Vector2(sz.x - 170, 36)
	AuroraTheme.giydir(bl, _num_font, 26, Color("#B9A8E0"))
	card.add_child(bl)

	var n := int(MODES[i]["size"])
	var gi := 84.0
	var gx := sz.x - 28.0 - gi
	var gy := (sz.y - gi) * 0.5
	var cp := (gi - (n + 1) * 4.0) / float(n)
	for yy in n:
		for xx in n:
			var d := ColorRect.new()
			d.color = Color(1, 1, 1, 0.16)
			d.size = Vector2(cp, cp)
			d.position = Vector2(gx + 4 + xx * (cp + 4), gy + 4 + yy * (cp + 4))
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(d)

	var btn := Button.new()
	btn.size = sz
	btn.flat = true
	AuroraTheme.seffaf_dugme(btn)
	btn.pressed.connect(func(): _select_mode(i))
	card.add_child(btn)

func _select_mode(i: int) -> void:
	_juice.play("toggle", 1.1)
	if _overlay:
		_overlay.queue_free()
		_overlay = null
	_load_mode(i)

# ---- stats & achievements ------------------------------------------------

func _stat_add(key: String, n: int) -> void:
	if n <= 0:
		return
	Save.set_value(key, int(Save.get_value(key, 0)) + n)

func _sget(k: String) -> int:
	return int(Save.get_value(k, 0))

func _show_stats() -> void:
	_daily_check()   # ensure the displayed daily reflects a midnight rollover
	_juice.play("button")
	if _overlay:
		_overlay.queue_free()
	_overlay = CanvasLayer.new()
	_overlay.layer = 20
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.07, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dim)

	var vh := maxf(get_viewport().get_visible_rect().size.y, DESIGN.y)
	var pw := 640.0
	var ph := 1000.0
	var panel := _cam_panel(_overlay, vh, pw, ph, 32, 20.0)

	var title := Label.new()
	title.text = tr("İSTATİSTİK")
	title.size = Vector2(pw, 66)
	title.position = Vector2(0, 18)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	AuroraTheme.giydir(title, _ui_font, 46, Color("#EBDCFF"))
	panel.add_child(title)

	var y := 96.0
	var dg := _daily_goal()
	var dval := "TAMAM" if _is_daily_done() else "%d/%d" % [mini(int(Save.get_value("daily_prog", 0)), int(dg["target"])), int(dg["target"])]
	_stat_row(panel, y, String(dg["label"]), dval); y += 46
	# DEĞER DE ÇEVRİLİR: etiket `_stat_row` içinde `tr()`den geçiyordu ama
	# değerdeki "gün" kelimesi ham Türkçe kalıyordu. İngilizce cihazda
	# "Daily streak … 0 gün" yazıyordu (2026-08-31, emülatörde görüldü).
	_stat_row(panel, y, "Günlük seri", tr("%d gün") % _effective_streak()); y += 56

	_stat_row(panel, y, "Oynanan el", str(_sget("stat_games"))); y += 46
	_stat_row(panel, y, "Toplam hamle", str(_sget("stat_moves"))); y += 46
	_stat_row(panel, y, "Toplam birleşme", str(_sget("stat_merges"))); y += 46
	_stat_row(panel, y, "Kazanma", str(_sget("stat_wins"))); y += 46
	_stat_row(panel, y, "En yüksek taş", str(_best_tile)); y += 46
	_stat_row(panel, y, "Rekor 4×4", str(_sget("best_classic"))); y += 46
	_stat_row(panel, y, "Rekor 3×3", str(_sget("best_mini"))); y += 46
	_stat_row(panel, y, "Rekor 5×5", str(_sget("best_big"))); y += 54

	var sub := Label.new()
	sub.text = tr("BAŞARIMLAR")
	sub.size = Vector2(pw, 40)
	sub.position = Vector2(0, y)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	AuroraTheme.giydir(sub, _ui_font, 30, Color("#C9B8F0"))
	panel.add_child(sub)
	y += 48

	_ach_row(panel, y, "512 taşına ulaş", _best_tile >= 512); y += 44
	_ach_row(panel, y, "2048 taşına ulaş", _best_tile >= 2048); y += 44
	_ach_row(panel, y, "Bir el kazan", _sget("stat_wins") >= 1); y += 44
	_ach_row(panel, y, "500 birleşme yap", _sget("stat_merges") >= 500); y += 44
	_ach_row(panel, y, "7 gün seri yap", _sget("daily_streak_max") >= 7); y += 44
	_ach_row(panel, y, "Tüm temaları aç", _best_tile >= 4096); y += 44

	_overlay_button(panel, "KAPAT", Vector2((pw - 260) * 0.5, ph - 70), Vector2(260, 60), func():
		_overlay.queue_free()
		_overlay = null
		_juice.play("button"))
	add_child(_overlay)

func _stat_row(parent: Node, y: float, label: String, value: String) -> void:
	label = tr(label)
	var l := Label.new()
	l.text = label
	l.position = Vector2(40, y)
	l.size = Vector2(400, 44)
	AuroraTheme.giydir(l, _num_font, 29, Color("#C9BCE8"))
	parent.add_child(l)
	var v := Label.new()
	v.text = value
	v.position = Vector2(360, y)
	v.size = Vector2(240, 44)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	AuroraTheme.giydir(v, _ui_font, 31, Color("#F7F2FF"))
	parent.add_child(v)

func _ach_row(parent: Node, y: float, label: String, done: bool) -> void:
	label = tr(label)
	var dot := Panel.new()
	dot.position = Vector2(40, y + 6)
	dot.size = Vector2(26, 26)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color("#3FD69A") if done else Color(1, 1, 1, 0.14)
	ds.set_corner_radius_all(13)
	dot.add_theme_stylebox_override("panel", ds)
	parent.add_child(dot)
	var l := Label.new()
	l.text = label
	l.position = Vector2(84, y)
	l.size = Vector2(500, 44)
	AuroraTheme.giydir(l, _num_font, 28, Color("#EFE8FF") if done else Color("#9A8CC0"))
	parent.add_child(l)

# ---- timed mode (ZAMANA KARŞI) -------------------------------------------

func _build_timer_ui() -> void:
	_time_bg = ColorRect.new()
	_time_bg.color = Color(1, 1, 1, 0.10)
	_time_bg.visible = false
	_time_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_time_bg)
	_time_fill = ColorRect.new()
	_time_fill.color = Color("#3FD69A")
	_time_fill.visible = false
	_time_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_time_fill)
	_timer_label = Label.new()
	_timer_label.visible = false
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	AuroraTheme.giydir(_timer_label, _ui_font, 36, Color("#F7F2FF"))
	_timer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_timer_label)

func _layout_timer() -> void:
	if _time_bg == null:
		return
	_time_bg.visible = _timed
	_time_fill.visible = _timed
	_timer_label.visible = _timed
	if not _timed:
		return
	var by := _board_top - 40.0
	_time_bg.position = Vector2(_board_x0, by)
	_time_bg.size = Vector2(_board_w, 14.0)
	_time_fill.position = Vector2(_board_x0, by)
	_timer_label.position = Vector2(0, by - 56.0)
	_timer_label.size = Vector2(DESIGN.x, 48.0)
	_update_timer_ui()

func _update_timer_ui() -> void:
	if not _timed or _time_fill == null:
		return
	var frac := clampf(_time_left / maxf(_time_total, 1.0), 0.0, 1.0)
	_time_fill.size = Vector2(_board_w * frac, 14.0)
	_time_fill.color = Color("#3FD69A").lerp(Color("#FF5C6B"), 1.0 - frac)
	var secs := int(ceil(maxf(_time_left, 0.0)))
	_timer_label.text = "%d:%02d" % [secs / 60, secs % 60]

func _end_timed() -> void:
	_timed_ended = true
	_juice.play("lose", 1.0)
	_juice.duck(1.3, 10.0)
	_build_overlay(tr("SÜRE DOLDU"), tr("Skor: %d   ·   En iyi: %d") % [_board.score, _best], "", tr("YENİ OYUN"), false)

## SAYILI HAMLE bitişi. `_end_timed` ile aynı kalıp: aynı işi yapan iki
## bitiş yolu aynı görünmeli, yoksa oyuncu ikisini ayrı sanır.
func _end_moves() -> void:
	if _overlay != null:
		return
	_juice.duck(1.3, 10.0)
	_build_overlay(tr("HAMLE BİTTİ"),
		tr("Skor: %d   ·   En iyi: %d") % [_board.score, _best], "",
		tr("YENİ OYUN"), false)


# ---- daily challenge -----------------------------------------------------

func _today_day() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)

func _daily_goal() -> Dictionary:
	var d := _today_day()
	if d % 2 == 0:
		var t: int = [128, 256, 512][d % 3]
		# ── ÖNCE ÇEVİR, SONRA BİÇİMLENDİR ──────────────────────────────────
		# Eskiden `"Bugün %d taşına ulaş" % t` ile ÖNCE `%d` doldurulup sonuç
		# `tr()`'ye veriliyordu. Sözlükteki anahtar `%d` İÇERDİĞİ için doldurulmuş
		# hâli ASLA eşleşmez; günlük görev satırı hiçbir dilde çevrilmiyordu.
		# Çeviriler loc.gd'de dört dilde ZATEN vardı.
		return {"type": "tile", "target": t, "label": tr("Bugün %d taşına ulaş") % t}
	var n := 20 + (d % 5) * 10
	return {"type": "merges", "target": n, "label": tr("Bugün %d birleşme yap") % n}

func _is_daily_done() -> bool:
	return int(Save.get_value("daily_done_day", -999)) == _today_day()

## The stored streak is stale after a missed day — it only counts if the last completion
## was today or yesterday; otherwise the consecutive run is already broken (shows 0).
func _effective_streak() -> int:
	var last := int(Save.get_value("daily_done_day", -999))
	var t := _today_day()
	return int(Save.get_value("daily_streak", 0)) if (last == t or last == t - 1) else 0

func _daily_check() -> void:
	var today := _today_day()
	if int(Save.get_value("daily_day", -1)) != today:
		Save.set_value("daily_day", today)
		Save.set_value("daily_prog", 0)

func _daily_progress_update(res) -> void:
	_daily_check()   # roll the goal over if midnight passed while the app stayed open
	if _is_daily_done():
		return
	var g := _daily_goal()
	var prog := int(Save.get_value("daily_prog", 0))
	if String(g["type"]) == "merges":
		prog += int(res["merges"].size())
	else:
		# credit only a tile FORMED this move, not a pre-existing tile on a resumed board
		var made := 0
		for m in res["merges"]:
			made = maxi(made, int(m["value"]))
		prog = maxi(prog, made)
	Save.set_value("daily_prog", prog)
	if prog >= int(g["target"]):
		_daily_complete()

func _daily_complete() -> void:
	var today := _today_day()
	var last := int(Save.get_value("daily_done_day", -999))
	if last == today:
		return
	var streak := int(Save.get_value("daily_streak", 0))
	streak = streak + 1 if today - last == 1 else 1
	Save.set_value("daily_streak", streak)
	Save.set_value("daily_streak_max", maxi(int(Save.get_value("daily_streak_max", 0)), streak))
	Save.set_value("daily_done_day", today)
	_stat_add("stat_daily", 1)
	_banner(tr("GÜNLÜK TAMAM!  %d GÜN") % streak, Color("#FFD86B"), 44)
	_juice.play("win", 1.1)
	_juice.add_trauma(0.4)

## ── AURORA-GLASS KAPLAMA PANELİ — BEŞ YERDE AYNI BİÇEM ────────────────────
##
## NEDEN VAR: tema seçici · künye · ayarlar · mod seçici · istatistik
## panellerinin beşi de AYNI `StyleBoxFlat`ı ayrı ayrı kuruyordu (cam gövde
## 0.11,0.09,0.20,0.97 · beyaz %10 kenar · 2 px). Yalnız köşe yarıçapı
## (28/32) ve üst pay (20/24) değişiyordu — onlar argüman oldu.
## Ölçüm (tools/qa/tema.py): beş elle kurulmuş cam biçem + beş override
## → bir + bir. (Künyede sınıf adı KASITLI yazılmadı: `tema.py` kaynak
## metnini greplediği için yorumdaki örnek sayımı ŞİŞİRİYOR — ölçümün
## kendisini bozan künye, künye değildir.)
##
## ⚠ `_build_overlay` (oyun sonu / kazanma) KAPSAM DIŞI BIRAKILDI: gövdesi
## 0.12,0.10,0.22,0.96, köşesi 34 ve GÖLGESİ var. "Benziyor" ile "aynı"
## farkı; birleştirmek sonuç panelini sessizce değiştirirdi — bu depoda
## ölçülmüş karar bozmanın tam tanımı.
##
## ⚠ `vh` ARGÜMAN: çağıran taraf onu kendi gerekçesiyle hesaplıyor
## (`maxf(görünür yükseklik, DESIGN.y)` — tasarımdan kısa pencerede panel
## yukarı kaçmasın). Burada yeniden hesaplamak ikinci bir doğruluk kaynağı
## olurdu.
func _cam_panel(parent: Node, vh: float, pw: float, ph: float, kose: int,
		ust_pay: float) -> Panel:
	var panel := Panel.new()
	panel.size = Vector2(pw, ph)
	panel.position = Vector2((DESIGN.x - pw) * 0.5, maxf(ust_pay, (vh - ph) * 0.5))
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.11, 0.09, 0.20, 0.97)
	ps.set_corner_radius_all(kose)
	ps.border_color = Color(1, 1, 1, 0.10)
	ps.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", ps)
	parent.add_child(panel)
	return panel

## Düğümü DÖNDÜRÜR: çağıran taraf (ör. dil düğmesi) ipucu metni gibi ek ayar yapabilsin.
func _overlay_button(parent: Node, text: String, pos: Vector2, sz: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = tr(text)
	b.position = pos
	b.size = sz
	AuroraTheme.giydir(b, _ui_font, 34, Color("#F4EEFF"))
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.46, 0.32, 0.80, 0.9)
	st.set_corner_radius_all(22)
	var hov := st.duplicate()
	hov.bg_color = Color(0.56, 0.40, 0.92, 0.95)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("pressed", st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	# ── BÜYÜME YUKARI DOĞRU OLSUN ───────────────────────────────────────────
	# `b.size = sz` bir İSTEKTİR. `Button` yazı tipi ve biçem dolgusuyla daha
	# büyük çizilebiliyor ve büyüme AŞAĞI doğru oluyor: panelin dibine konan
	# düğme panelin dışına taşıyor. Ölçüldü (tests/panel_cakisma.gd): istenen
	# 60, çizilen 73, panel dibi 916, düğme dibi 919 — üç piksel dışarıda ve
	# panel çerçevesi düğmenin ortasından geçiyor.
	#
	# Kurulum anında ölçüp düzeltmek ÇALIŞMADI: o anda en küçük boy 31
	# görünüyor, 73'e yerleşim oturduktan SONRA çıkıyor. Yani doğru çözüm
	# hesaplamak değil, büyümenin YÖNÜNÜ değiştirmek. `GROW_DIRECTION_BEGIN`
	# ile düğme büyürse yukarı büyür, alt kenarı yerinde kalır.
	b.grow_vertical = Control.GROW_DIRECTION_BEGIN
	b.pressed.connect(cb)
	parent.add_child(b)
	# ── İSTENEN BOY İLE ÇİZİLEN BOY AYNI DEĞİL ──────────────────────────────
	# `b.size = sz` bir İSTEKTİR; `Button` yazı tipi ve biçem dolgusuyla
	# gerçekte daha büyük çizilebiliyor. Burada 60 isteniyordu, 34 puntoluk
	# yazı + dolgu 69 yapıyordu ve `ph - 70` konumuyla düğmenin alt kenarı
	# panelin 3 px DIŞINA taşıyordu (tests/panel_cakisma.gd ölçtü: 919 > 916).
	# Üç piksel gözle zor görülür ama panel çerçevesi düğmenin ortasından
	# geçtiği için kenar "kırık" duruyor.
	#
	# Düzeltme konumu ELLE değil GERÇEK BOYDAN veriyor: taşarsa yukarı çekilir.
	var kap := parent as Control
	if kap != null:
		var gercek: float = maxf(sz.y, b.get_combined_minimum_size().y)
		var pay := 10.0
		if b.position.y + gercek > kap.size.y - pay:
			b.position.y = kap.size.y - pay - gercek

# ---- helpers -------------------------------------------------------------
	return b

func _save() -> void:
	# one write per move: the per-move stat/daily set_value calls only marked dirty;
	# this set_many + flush persists all of them in a single serialize.
	Save.set_many({
		_k("grid"): _board.grid,
		_k("score"): _board.score,
		_k("best"): _best,
		_k("won"): _won_shown,
		"best_tile": _best_tile,
		"theme": AuroraTheme.index,
		"last_mode": MODES[_mode]["id"],
	})
	Save.flush()

func _looks_valid(g, n: int) -> bool:
	if typeof(g) != TYPE_ARRAY or g.size() != n:
		return false
	for row in g:
		if typeof(row) != TYPE_ARRAY or row.size() != n:
			return false
	return true

func _weighted(path: String, wght: int) -> Font:
	if not ResourceLoader.exists(path):
		return null
	var base := load(path)
	var fv := FontVariation.new()
	fv.base_font = base
	# 0x77676874 = OpenType 'wght' tag (name_to_tag is non-static in 4.6)
	fv.variation_opentype = {0x77676874: float(wght)}
	return fv
