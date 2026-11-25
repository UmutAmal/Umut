class_name SolitaireView
extends Node2D
## Shared engine for every solitaire game. Owns card nodes, felt, pile registry, layout,
## drag/hit-testing, undo, juice, cascade-deal animation, win + stats, and the HUD. A game
## subclass only declares its piles and rules — see KlondikeView / FreeCellView. Each new
## solitaire becomes ~120 lines instead of ~380.

# metrics (a subclass may override in _metrics)
const SeriEtkinlik := preload("res://scripts/systems/seri_etkinlik.gd")

var CW := 88.0
var CH := 123.2
var GAP := 12.0
var MARGIN := 16.0
var TOP_Y := 34.0

# pile registry (filled by the subclass via add_pile in setup_piles)
var _piles: Dictionary = {}     # id -> Pile
var _porigin: Dictionary = {}   # id -> Vector2
var _fan_up: Dictionary = {}    # id -> float (y step for a face-up card below)
var _fan_down: Dictionary = {}  # id -> float
var _tall: Dictionary = {}      # id -> bool (fanned column vs stacked slot)
var _frame: Dictionary = {}     # id -> bool (draw an empty-slot outline for this pile?)
var _order: Array = []          # pile ids, in z + iteration order

var _all: Dictionary = {}
var _nodes: Dictionary = {}
var _face_shown: Dictionary = {}   # uid -> son gösterilen face_up (çevirme reveal'ı için)
var _undo: Array = []
var _card_layer: Node2D
var _slot_layer: Node2D
var _particles: Node2D
var _juice: Juice
var _ui_font: Font

var _press_pos := Vector2.ZERO
var _cand = null
var _dragging := false
var _drag_ids: Array = []
var _drag_offset := Vector2.ZERO
var _drag_step := 30.0
var _won := false
var _dealing := false
var _moves := 0
var _elapsed := 0.0
var _running := false
var _stat_label: Label

# ---- subclass hooks ----
func game_key() -> String: return "solitaire"
func game_title() -> String: return "SOLITAIRE"
func _metrics() -> void: pass
func setup_piles() -> void: pass
func deal_into(_rng: RandomNumberGenerator) -> void: pass
func deal_sequence() -> Array: return []
func deal_source() -> Vector2: return Vector2(360, TOP_Y)
func pick_group(_id: String, _index: int) -> Array: return []
func can_drop(_from_id: String, _from_index: int, _to_id: String) -> bool: return false
func post_move(_from_id: String) -> void: pass
func on_tap(_id: String, _index: int) -> void: pass
func is_won() -> bool: return false

# ---- lifecycle ----

func _ready() -> void:
	_ui_font = _weighted("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf", 640)
	_metrics()
	_build_felt()
	_slot_layer = Node2D.new()
	add_child(_slot_layer)
	_card_layer = Node2D.new()
	add_child(_card_layer)
	_particles = Node2D.new()
	_particles.z_index = 2000
	add_child(_particles)
	_juice = Juice.new()
	_juice.particle_parent = _particles
	add_child(_juice)
	setup_piles()
	_build_slots()
	_build_hud()
	RoyaleShell.attach(self, game_key())    # ORTAK KABUK + aile müziği
	new_game(int(Save.get_value(game_key() + "_seed", 0)))

func add_pile(id: String, type: int, o: Vector2, fan_up := 0.0, fan_down := 0.0, tall := false, frame := true) -> void:
	_piles[id] = Pile.new(type)
	_porigin[id] = o
	# MİNİMUM FAN GARANTİSİ: açık kartların üst üste bindiği yığınlarda görünen şerit, köşe
	# indeksinin (rütbe + takım nişanı) sığacağı kadar geniş OLMAK ZORUNDA. Ölçülen hata:
	# 32px şeritte 38.6px'lik indeks → nişan üstteki kartın altında kalıyordu. İndeks
	# sıkıştırıldı (~30px) ve burada da taban 0.26*CH ile korunuyor.
	_fan_up[id] = maxf(fan_up, CH * 0.26) if fan_up > 0.0 else fan_up
	_fan_down[id] = fan_down
	_tall[id] = tall
	_frame[id] = frame
	_order.append(id)

func pile(id: String) -> Pile:
	return _piles[id]

func _pile_by_id(id: String) -> Pile:   # test-compat alias
	return _piles[id]

func _pile_ids() -> Array:
	return _order

func origin(id: String) -> Vector2:
	return _porigin[id]

func _card_y(id: String, index: int) -> float:
	var p: Pile = _piles[id]
	var y: float = _porigin[id].y
	for i in index:
		y += (_fan_up[id] if p.at(i).face_up else _fan_down[id])
	return y

func _card_pos(id: String, index: int) -> Vector2:
	return Vector2(_porigin[id].x, _card_y(id, index))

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

func _build_slots() -> void:
	for id in _order:
		if not _frame.get(id, true):
			continue
		var gold: bool = _piles[id].type == Pile.Type.FOUNDATION
		var p := Panel.new()
		p.position = _porigin[id]
		p.size = Vector2(CW, CH)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := StyleBoxFlat.new()
		s.bg_color = Color(1, 1, 1, 0.04)
		s.set_corner_radius_all(int(CW * 0.11))
		s.border_color = Color("#FFD98A") if gold else Color(1, 1, 1, 0.13)
		s.border_color.a = 0.5 if gold else 0.13
		s.set_border_width_all(2)
		p.add_theme_stylebox_override("panel", s)
		_slot_layer.add_child(p)

func new_game(seed_val := 0, animate := true) -> void:
	for id in _order:
		_piles[id].cards.clear()
	_undo.clear()
	_won = false
	_dealing = false
	_moves = 0
	_elapsed = 0.0
	_running = true
	deal_into(Deck.make_rng(seed_val))
	for n in _card_layer.get_children():
		n.queue_free()
	_all.clear()
	_nodes.clear()
	_face_shown.clear()
	for id in _order:
		for c in _piles[id].cards:
			_register(c)
	if animate:
		_deal_anim()
	else:
		_layout(false)

func _deal_anim() -> void:
	var seq := deal_sequence()
	if seq.is_empty():
		_layout(false)
		return
	_dealing = true
	_layout(false)
	var src := deal_source()
	var k := 0
	for step in seq:
		var card: PlayingCard = _piles[step["id"]].at(step["index"])
		var node: CardArt = _nodes[card.uid]
		var target := _card_pos(step["id"], step["index"])
		node.position = src
		node.z_index = 400 + k
		var tw := node.create_tween()
		tw.tween_interval(k * 0.02)
		if k % 3 == 0:
			tw.tween_callback(func(): _juice.play("deal", randf_range(0.94, 1.08), -12.0))
		tw.tween_property(node, "position", target, Hareket.sure("tasima")) \
			.set_trans(Hareket.gecis("tasima")).set_ease(Hareket.yumusama("tasima"))
		k += 1
	get_tree().create_timer(k * 0.02 + 0.22).timeout.connect(func():
		_dealing = false
		_layout(false))

## Kart çevirme reveal'ı: dikey eksende kenar-on'a in, yüzü değiştir, geri aç.
func _flip_reveal(node: CardArt, card: PlayingCard) -> void:
	# Çevirme dokunsal bir andır: kartın "tık" diye dönmesi parmakta da
	# hissedilmeli. Kısa titreşim — küçük olay, küçük tepki (hiyerarşi).
	# 6 ms elle yazılmıştı; ölçeğin en hafif kademesi (10 ms) bunu karşılıyor.
	_juice.haptik("hafif")
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	tw.tween_property(node, "scale:x", 0.02, Hareket.sure("cevirme_kapanis")) \
		.set_trans(Hareket.gecis("cevirme_kapanis")).set_ease(Hareket.yumusama("cevirme_kapanis"))
	tw.tween_callback(func():
		node.set_card(card)
		_juice.play("flip", randf_range(0.95, 1.08), -6.0))
	tw.tween_property(node, "scale:x", 1.0, Hareket.sure("cevirme_acilis")) \
		.set_trans(Hareket.gecis("cevirme_acilis")).set_ease(Hareket.yumusama("cevirme_acilis"))

func _register(c: PlayingCard) -> void:
	_all[c.uid] = c
	var a := CardArt.new()
	a.size = Vector2(CW, CH)
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.set_card(c)
	_card_layer.add_child(a)
	_nodes[c.uid] = a

## First card with the given "suit_rank" id (test helper; unique in single-deck games).
func find(id_str: String) -> PlayingCard:
	for k in _all:
		if _all[k].id() == id_str:
			return _all[k]
	return null

func _layout(animate := true) -> void:
	var z := 0
	for id in _order:
		var p: Pile = _piles[id]
		for i in p.size():
			var c: PlayingCard = p.at(i)
			var node: CardArt = _nodes[c.uid]
			# çevirme reveal'ı: yüz durumu önceki layout'a göre değiştiyse dikey eksende çevir
			var prev = _face_shown.get(c.uid)
			if animate and prev != null and bool(prev) != c.face_up:
				_flip_reveal(node, c)
			else:
				node.set_card(c)
			_face_shown[c.uid] = c.face_up
			node.z_index = z
			z += 1
			if _drag_ids.has(c.uid):
				continue
			var target := _card_pos(id, i)
			if animate and node.position.distance_to(target) > 0.5:
				var tw := node.create_tween()
				tw.tween_property(node, "position", target, Hareket.sure("tasima")) \
					.set_trans(Hareket.gecis("tasima")).set_ease(Hareket.yumusama("tasima"))
			else:
				node.position = target

# ---- input ----

func _input(event: InputEvent) -> void:
	if _won or _dealing:
		return
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if event.pressed:
			_press_pos = event.position
			_cand = _pick(event.position)
			_dragging = false
			_drag_ids = []
		else:
			if _dragging:
				_drop(event.position)
			elif _cand != null:
				on_tap(_cand["id"], _cand["index"])
			_cand = null
			_dragging = false
			_drag_ids = []
			_layout(true)
	elif event is InputEventScreenDrag or (event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT)):
		if _cand != null and not (_cand["group"] as Array).is_empty():
			if not _dragging and event.position.distance_to(_press_pos) > 8.0:
				_begin_drag()
			if _dragging:
				_move_drag(event.position)

func _pick(pos: Vector2):
	var h = _hit(pos)
	if h == null:
		return null
	return {"id": h["id"], "index": h["index"], "group": pick_group(h["id"], h["index"])}

func _begin_drag() -> void:
	_dragging = true
	_drag_ids = (_cand["group"] as Array).duplicate()
	var from_id: String = _cand["id"]
	_drag_step = maxf(_fan_up[from_id], 24.0)
	var lead: CardArt = _nodes[_drag_ids[0]]
	_drag_offset = _press_pos - lead.position
	# ── KALDIRMA SIFIR KANALDI ────────────────────────────────────────────
	# Kart parmağa yapışırken hiçbir kanal çalışmıyordu: oyuncu tuttuğunu
	# ancak kartın hareket etmesinden anlıyordu. Tutma, hamlenin ilk yarısıdır.
	_juice.play("lift", 1.06, -10.0)
	_juice.haptik("hafif")      # elle yazılmış 6 ms → ölçek kademesi
	lead.scale = Vector2(1.06, 1.06)
	lead.z_index = 100

func _move_drag(pos: Vector2) -> void:
	var lead := pos - _drag_offset
	for i in _drag_ids.size():
		var node: CardArt = _nodes[_drag_ids[i]]
		node.position = lead + Vector2(0, i * _drag_step)
		node.z_index = 1000 + i

func _hit(pos: Vector2):
	for id in _order:
		if not _tall[id]:
			continue
		var o: Vector2 = _porigin[id]
		if pos.x < o.x or pos.x > o.x + CW:
			continue
		var p: Pile = _piles[id]
		if p.is_empty():
			if Rect2(o, Vector2(CW, CH)).has_point(pos):
				return {"id": id, "index": -1}
			continue
		for i in range(p.size() - 1, -1, -1):
			var cy := _card_y(id, i)
			var hgt: float = CH if i == p.size() - 1 else (_fan_up[id] if p.at(i).face_up else _fan_down[id])
			if pos.y >= cy and pos.y <= cy + hgt:
				return {"id": id, "index": i}
	# Slot yığınları: noktayı içeren EN ÖNDEKİ (z-sırasında son) kart seçilir.
	# ANCAK Pyramid/TriPeaks gibi kartların üst üste bindiği tahtalarda en öndeki kart
	# ÖRTÜLÜ/oynanamaz olabilir; o zaman dokunuş sessizce ölüyordu ("kartın alt yarısına
	# basınca hiçbir şey olmuyor"). Bu yüzden önce OYNANABİLİR (pick_group boş olmayan)
	# en öndeki kart aranır; yoksa eski davranışa (düz en öndeki) düşülür.
	var slot_hit = null
	var playable_hit = null
	for id in _order:
		if _tall[id]:
			continue
		if Rect2(_porigin[id], Vector2(CW, CH)).has_point(pos):
			var p: Pile = _piles[id]
			var idx: int = -1 if p.is_empty() else p.size() - 1
			var h := {"id": id, "index": idx}
			slot_hit = h
			if idx >= 0 and not (pick_group(id, idx) as Array).is_empty():
				playable_hit = h
	return playable_hit if playable_hit != null else slot_hit

func _drop(pos: Vector2) -> void:
	var tid := _target_pile_at(pos)
	var ok := false
	if tid != "" and _cand != null:
		ok = do_move(_cand["id"], _cand["index"], tid)
	# Kaldırmada büyütülen kart her durumda eski hâline döner — başarılı
	# hamlede `do_move` kendi oturma animasyonunu veriyor.
	if _cand != null and _drag_ids.size() > 0 and _nodes.has(_drag_ids[0]):
		var l2: CardArt = _nodes[_drag_ids[0]]
		l2.scale = Vector2.ONE
		l2.z_index = 0
	if not ok:
		# ── GEÇERSİZ BIRAKMA: SES + SARSINTI + HAPTİK ─────────────────────
		# Tek kanaldı. Reddedilme oyuncunun en çok kafası karışan anı;
		# "olmadı" mesajı net gelmezse oyuncu kuralı yanlış öğrenir.
		_juice.play("invalid", 0.7, -8.0)
		# Reddedilme, kabul edilmekten DAHA SERT hissedilmeli: elle yazılmış
		# 22 ms ölçekte `haptik_orta` (20 ms), kabulün `haptik_hafif`i değil.
		_juice.haptik("orta")
		if _cand != null and _drag_ids.size() > 0 and _nodes.has(_drag_ids[0]):
			var l3: CardArt = _nodes[_drag_ids[0]]
			var p0 := l3.position
			var tw2 := l3.create_tween()
			tw2.tween_property(l3, "position", p0 + Vector2(9.0, 0.0), Hareket.sure("sarsinti")) \
				.set_trans(Hareket.gecis("sarsinti")).set_ease(Hareket.yumusama("sarsinti"))
			tw2.tween_property(l3, "position", p0 - Vector2(9.0, 0.0), Hareket.sure("sarsinti")) \
				.set_trans(Hareket.gecis("sarsinti")).set_ease(Hareket.yumusama("sarsinti"))
			tw2.tween_property(l3, "position", p0, Hareket.sure("sarsinti_son")) \
				.set_trans(Hareket.gecis("sarsinti_son")).set_ease(Hareket.yumusama("sarsinti_son"))

func _target_pile_at(pos: Vector2) -> String:
	for id in _order:
		if _tall[id]:
			continue
		if Rect2(_porigin[id] - Vector2(8, 8), Vector2(CW + 16, CH + 16)).has_point(pos):
			return id
	for id in _order:
		if not _tall[id]:
			continue
		var o: Vector2 = _porigin[id]
		if pos.y > o.y - 24.0 and pos.x >= o.x - 6.0 and pos.x <= o.x + CW + 6.0:
			return id
	return ""

# ---- moves ----

func do_move(from_id: String, from_index: int, to_id: String) -> bool:
	if not can_drop(from_id, from_index, to_id):
		return false
	_snapshot()
	var from: Pile = _piles[from_id]
	var to: Pile = _piles[to_id]
	to.push_many(from.take_from(from_index))
	_moves += 1
	# ── İMZA FİİLİ — DÖRT KANAL (2026-08-20) ──────────────────────────────
	#
	# ÖLÇÜLDÜ (`tools/qa/his.py`): burası **tek kanaldı** (yalnız ses) ve
	# hiyerarşi TERSTİ — küçük olay `_flip_reveal` iki kanal alıyordu.
	# Oyuncu binlerce kez yaptığı fiilden oyunun en zayıf tepkisini alıyordu.
	# 48 oyunun tamamı bu tabandan besleniyor, yani tek dosya en geniş etki.
	#
	# Perde YIĞIN DERİNLİĞİNE bağlı: aynı hamleyi arka arkaya yapmak tekdüze
	# duymasın diye. Yükselen perde ayrıca "ilerliyorum" der.
	var derinlik: int = mini(to.cards.size(), 13)
	_juice.play("place", clampf(0.94 + float(derinlik) * 0.012, 0.94, 1.12), -4.0)
	_juice.haptik("hafif")      # elle yazılmış 10 ms = ölçeğin hafif kademesi
	# OTURMA: kart hedefe varınca hafif ezilir. Hareket kanalı, `_layout`'un
	# kendi tweeninden ayrı — oturmanın ağırlığını o veriyor.
	# NOT: kart düğümleri `uid` ile anahtarlanıyor (`_nodes[c.uid]`), `id` ile
	# değil. İlk yazımda `id` kullanıp `String()` ile çevirmiştim; `String()`
	# yapıcısı o değerde çalışmadı ve iki test çöktü. Doğru anahtar `uid`
	# ve dönüşüme hiç gerek yok.
	if to.cards.size() > 0:
		var ust = to.cards[to.cards.size() - 1].uid
		if _nodes.has(ust):
			var n: CardArt = _nodes[ust]
			n.scale = Vector2(1.12, 0.90)
			var tw := n.create_tween()
			tw.tween_property(n, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
				.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))
	post_move(from_id)
	_after_move()
	return true

func _after_move() -> void:
	_layout(true)
	# ── DENETİMSİZ YOL KAPATILDI (2026-10-31) ───────────────────────────────
	# ESKİ HÂLİ: `if OS.has_feature("mobile"): Input.vibrate_handheld(12)`.
	# Burası 56 kart oyununun HER KART HAREKETİ — depodaki en sık haptik olayı.
	# Oyunun kendi DOĞRU nöbetçisi (`systems/audio_bus.gd:88-90`, `haptic_on`
	# okuyor) vardı ve bu satır onu baypas ediyordu: "TİTREŞİM: KAPALI" seçen
	# oyuncu her kartta titreşim almaya devam ediyordu.
	# Aynı dosyanın geri kalanı `_juice.haptik(...)` üstünden gidiyor; burada
	# `_juice` yerine doğrudan geçit çağrılıyor çünkü bu, oyun hissi değil
	# dokunma onayı — ses havuzuyla hiçbir ilgisi yok.
	Hareket.dokun("hafif")
	if is_won():
		_win()

func undo() -> void:
	if _undo.is_empty() or _won:
		return
	var snap: Dictionary = _undo.pop_back()
	for id in _order:
		var p: Pile = _piles[id]
		p.cards.clear()
		for pair in snap[id]:
			var c: PlayingCard = _all[pair[0]]
			c.face_up = pair[1]
			p.cards.append(c)
	# ── GERİ AL SIFIR KANALDI ─────────────────────────────────────────────
	# Hiçbir ses, hiçbir titreşim yoktu: oyuncu geri almanın işe yarayıp
	# yaramadığını ancak tahtaya bakarak anlıyordu. Perde DÜŞÜK — geri almak
	# ilerlemenin tersidir, sesi de öyle olmalı.
	_juice.play("place", 0.78, -6.0)
	_juice.haptik("hafif")      # elle yazılmış 8 ms → ölçek kademesi
	_layout(true)

func _snapshot() -> void:
	var snap := {}
	for id in _order:
		var arr: Array = []
		for c in _piles[id].cards:
			arr.append([c.uid, c.face_up])
		snap[id] = arr
	_undo.append(snap)
	if _undo.size() > 300:
		_undo.pop_front()

# ---- win + celebration ----

func _win() -> void:
	_won = true
	_running = false
	_juice.play("win", 1.0)
	Save.set_value(game_key() + "_wins", int(Save.get_value(game_key() + "_wins", 0)) + 1)
	var bm := int(Save.get_value(game_key() + "_best_moves", 0))
	if bm == 0 or _moves < bm:
		Save.set_value(game_key() + "_best_moves", _moves)
	var bt := int(Save.get_value(game_key() + "_best_time", 0))
	var secs := int(_elapsed)
	if bt == 0 or secs < bt:
		Save.set_value(game_key() + "_best_time", secs)
	# ── GÜNLÜK SERİ + HAFTALIK MEYDAN OKUMA ─────────────────────────────
	# Zafer anı işlenir. `skor` türüne HAMLE sayısı verilir: burada düşük
	# hamle başarıdır, bu yüzden meydan okuma hedefi "en iyi tek el" olarak
	# hamle sayısıyla karşılaştırılır (bkz. etkinlik.gd `skor` künyesi).
	SeriEtkinlik.isle_zafer(Save, _moves)
	var cols := [Color("#FFD98A"), CardArt.RED, Color("#57E3D8"), CardArt.BLACK.lightened(0.4)]
	for i in 4:
		_juice.burst(Vector2(160 + i * 130, 600), cols[i], 30)
	var l := Label.new()
	l.text = tr("KAZANDIN!")
	l.size = Vector2(720, 120)
	l.position = Vector2(0, 540)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.pivot_offset = Vector2(360, 60)
	l.add_theme_font_size_override("font_size", 84)
	l.add_theme_color_override("font_color", Color("#FFE07A"))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	l.add_theme_constant_override("shadow_offset_y", 4)
	add_child(l)
	l.scale = Vector2(0.4, 0.4)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2(1.1, 1.1), Hareket.sure("vurgu")) \
		.set_trans(Hareket.gecis("vurgu")).set_ease(Hareket.yumusama("vurgu"))
	tw.tween_property(l, "scale", Vector2.ONE, Hareket.sure("toparlanma")) \
		.set_trans(Hareket.gecis("toparlanma")).set_ease(Hareket.yumusama("toparlanma"))
	_paylas_dugmesi()


## ── PAYLAŞ — KAZANMA ANI TEK PAYLAŞILASI AN ──────────────────────────────
## Sahibinin "organik büyüme" kararının karşılığı: reklam bütçesi olmayan bir
## yayıncı için oyuncunun kendi ekran görüntüsü tek dağıtım kanalıdır.
## Düğme YALNIZ kazanınca çıkar — kaybedilen tahtayı kimse paylaşmaz.
func _paylas_dugmesi() -> void:
	var b := Button.new()
	b.text = tr("PAYLAŞ")
	b.position = Vector2(260, 680)
	b.size = Vector2(200, 76)
	b.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	b.add_theme_color_override("font_color", Color("#0E2A1E"))
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#7FE0A8")
	st.set_corner_radius_all(18)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", st)
	# ── ⚠ TUZAK: `disabled` YUVASI BOŞ BIRAKILAMAZ (2026-10-31) ────────────
	# NEDEN VAR: `gui/theme/custom` kaydedildi ve üretilen tema AÇIK —
	# `Button/styles/disabled` bembeyaz bir kutu. Bu düğme paylaşımdan sonra
	# `b.disabled = true` ile kapanıyor ve kare alındıktan sonra TEKRAR
	# görünür oluyor, yani kapalı hâli oyuncuya gösteriliyor. Yuva boş
	# kalsaydı o an beyaz bir dikdörtgen çıkardı.
	# Stil kendi `normal`inden türetilir; yazı rengi de ayrıca verilir çünkü
	# temanın `font_disabled_color`ı (0.351 gri) açık yeşil gövdede okunmaz.
	var dis := st.duplicate() as StyleBoxFlat
	dis.bg_color = st.bg_color.darkened(0.35)
	b.add_theme_stylebox_override("disabled", dis)
	b.add_theme_color_override("font_disabled_color", Color("#0E2A1E"))
	add_child(b)
	var bilgi := Label.new()
	bilgi.size = Vector2(720, 40)
	bilgi.position = Vector2(0, 764)
	bilgi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bilgi.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
	bilgi.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	add_child(bilgi)
	b.pressed.connect(func() -> void:
		b.disabled = true
		# Düğmeyi ve bilgi satırını KARENİN DIŞINDA tut: paylaşılan görselde
		# "PAYLAŞ" düğmesi görünmemeli.
		b.visible = false
		bilgi.visible = false
		await RenderingServer.frame_post_draw
		var kare := get_viewport().get_texture().get_image()
		b.visible = true
		bilgi.visible = true
		var sure := int(_elapsed)
		var yol: String = await Paylasim.yaz(
			kare, tr(game_title()),
			tr("%d hamle · %d:%02d") % [_moves, sure / 60, sure % 60], _ui_font)
		if yol == "":
			bilgi.text = tr("KAYDEDİLEMEDİ")
		else:
			# Yolu DEĞİL klasörü söyle: oyuncu tam yolu okumaz, nereye
			# bakacağını bilmek ister.
			bilgi.text = tr("İNDİRİLENLER klasörüne kaydedildi"))

# ---- process + HUD ----

func _process(delta: float) -> void:
	if _running and not _dealing and not _won:
		_elapsed += delta
	if _stat_label:
		var t := int(_elapsed)
		_stat_label.text = "%s  %d          %s  %d:%02d" % [tr("HAMLE"), _moves, tr("SÜRE"), t / 60, t % 60]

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
	var titl := Label.new()
	# BAŞLIK ÇEVRİLİR — CardGameBase._chrome ile aynı gerekçe (bkz. oradaki not).
	titl.text = tr(game_title())
	titl.position = Vector2(0, 1064)
	titl.size = Vector2(720, 40)
	titl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titl.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	titl.add_theme_color_override("font_color", Color("#FFD98A"))
	bar.add_child(titl)
	_stat_label = Label.new()
	_stat_label.position = Vector2(0, 1116)
	_stat_label.size = Vector2(720, 40)
	_stat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stat_label.add_theme_font_size_override("font_size", UiKit.PUNTO["label"])
	_stat_label.add_theme_color_override("font_color", Color("#CDE6C4"))
	bar.add_child(_stat_label)
	_hud_button(bar, "‹ ANA MENÜ", Vector2(24, 1180), Vector2(180, 74), func(): get_tree().change_scene_to_file("res://scenes/Main.tscn"))
	_hud_button(bar, "YENİ", Vector2(270, 1180), Vector2(180, 74), func():
		Save.set_value(game_key() + "_seed", randi() % 900000 + 1)
		new_game(int(Save.get_value(game_key() + "_seed", 0))))
	_hud_button(bar, "GERİ AL", Vector2(516, 1180), Vector2(180, 74), func(): undo())

func _hud_button(parent: Node, text: String, pos: Vector2, sz: Vector2, cb: Callable) -> void:
	var b := Button.new()
	b.text = tr(text)
	b.position = pos
	b.size = sz
	# Metin sabit genişliğe sığdırılır — gerekçe `CardGameBase.sigdir_punto`.
	b.add_theme_font_size_override("font_size", CardGameBase.sigdir_punto(_ui_font, b.text, sz.x))
	b.add_theme_color_override("font_color", Color("#EAF2E6"))
	# ── RENK TEMADAN GELİR, SABİT DEĞİL (2026-10-23) ──────────────────────
	# Eskiden `bg_color = Color(0.10, 0.34, 0.22)` yazıyordu — elle klasik
	# yeşil temanın `felt_top`una (#175030) yakınsanmış bir değer. 48 tema
	# masayı yakut, turkuaz, kobalt yapıyor, düğmeler YEŞİL kalıyordu.
	# Programın çekirdek şikâyetinin ("her biri bağımsız") birebir örneği.
	#
	# ÖLÇÜLEN İKİNCİ KUSUR: düğme, ÜSTÜNDE DURDUĞU MASADAN ayırt edilmiyordu.
	# Yakalanan karelerden gerçek piksel ölçümü (yazıdan uzak şeritte):
	#   klasik 1,88:1 · kadife 2,06:1 · neon 2,08:1  — WCAG 1.4.11 eşiği 3:1.
	# Kenarlık `Color(1,1,1,0.14)` ölçülebilir bir halka üretmiyordu: kenar
	# kesitinde masadan dolguya TEK BASAMAK var, ara parlaklık yok.
	#
	# NEDEN YALNIZ DOLGUYU AÇMAK YETMEZ: beyaz yazı (#EAF2E6, L=0,867) ile
	# koyu masa (L=0,0044) arasında dolgunun sığması gereken aralık
	# L ∈ [0,113 – 0,154] — 48 tema için fazla dar, bir tema dışına taşar.
	# Bu yüzden SINIR kenarlıkla taşınıyor: temanın kendi `border` rengi,
	# tam alfa, 2 px → masa üstünde 10,8–15,5:1 (48/48 ölçüldü).
	# Dolgu `felt_top`tan türeyince yazı kontrastı en kötü 6,71:1 (48/48).
	var _t := ThemeStore.current()
	var _ft := Color(String(_t.get("felt_top", "#175030")))
	var st := StyleBoxFlat.new()
	st.bg_color = Color(_ft.lightened(0.035), 0.92)
	st.set_corner_radius_all(18)
	st.border_color = Color(String(_t.get("border", "#E3DCCC")))
	st.set_border_width_all(2)
	# Dokunma hedefi tabanı — CardGameBase.TOUCH_MIN_PX ile aynı gerekçe (48 dp ≈ 88 px).
	# Görünüm sabit kalır: dikdörtgen büyür, StyleBox negatif expand_margin ile küçük çizilir.
	# SIRA ÖNEMLİ: `hov` bunun kopyası, marjlar kopyalamadan ÖNCE verilmeli.
	var pad_y := maxf(0.0, (88.0 - sz.y) * 0.5)
	var pad_x := maxf(0.0, (88.0 - sz.x) * 0.5)
	if pad_x > 0.0 or pad_y > 0.0:
		b.position = pos - Vector2(pad_x, pad_y)
		b.size = sz + Vector2(pad_x, pad_y) * 2.0
		st.expand_margin_top = -pad_y
		st.expand_margin_bottom = -pad_y
		st.expand_margin_left = -pad_x
		st.expand_margin_right = -pad_x
	var hov := st.duplicate()
	hov.bg_color = Color(_ft.lightened(0.14), 0.95)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", hov)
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

## QA — FİGÜR–ZEMİN SONDASI BAĞLANTISI.
##
## Sonda "oyuncunun bakması gereken şey" ile "arkasındaki yüzey" arasındaki
## kontrastı ölçer. Hangi düğümün kahraman olduğunu oyundan başkası bilemez:
## pasyansta kahraman KARTLARDIR. Çuha, boş yuva çerçeveleri (`_slot_layer`),
## başlık ve HUD dışarıda kalır — onlar zemindir, zaten kıyaslamanın öbür
## tarafıdır.
##
## `CardGameBase`de İKİZİ VAR ve olması gerekiyor: iki taban birbirinden
## türemiyor (biri `SolitaireView`, öteki `CardGameBase`, ikisi de doğrudan
## `Node2D`). Ortak bir ata uydurmak elli oyunun kalıtımını ölçüm uğruna
## değiştirmek olurdu; kancanın kendisi altı satır.
func qa_figure_nodes() -> Array:
	## ── YALNIZ AÇIK KARTLAR ÖLÇÜLÜR ──────────────────────────────────────
	## İlk sürüm bütün `CardArt` düğümlerini döndürüyordu ve okunurluk
	## kapısı 28 figürün 21'ini "eşik altı" bildiriyordu. Ölçüm karesine
	## bakınca sebebi göründü: o figürlerin doluluğu %14-15, yani üst üste
	## binmiş KAPALI kart sırtlarının görünen ince dilimleri. Kapalı kart
	## tasarım gereği tek tek okunmaz — bir yığındır; onu "okunmuyor" diye
	## raporlamak kapıyı yanlış yerde çalar ve bir süre sonra kimse bakmaz.
	## Açık kartlar zaten geçiyordu (en yüksek kontrast 8,52).
	var out: Array = []
	if _card_layer == null:
		return out
	for n in _card_layer.get_children():
		if not (is_instance_valid(n) and n is CardArt):
			continue
		var c = (n as CardArt).card
		if c != null and not c.face_up:
			continue
		out.append(n)
	return out
