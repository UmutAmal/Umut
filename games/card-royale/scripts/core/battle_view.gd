class_name BattleView
extends CardGameBase

## YÜZ TEMADAN: `assets/tema.tres` `default_font` olarak
## SpaceGrotesk@640 FontVariation taşıyor — `_ui_font`/`_font` ile
## BİREBİR aynı. Her etikette tek tek uygulamak gereksizdi.
## DOKUNULMADI: `paylasim.gd`in `yazi_tipi` PARAMETRESİ (çağıran
## seçiyor) ve `card_art.gd`in Sora yüzü (kart yüzü, arayüz değil).
## Deck-builder / kart-savaşı oyunları için ortak taban. Alt sınıf `_hand`'i (string
## anahtar ya da dict) tutar, `play_card(i)`/`_over`'ı sağlar; taban panel-kart çizimini,
## el vuruş-testini ve etiket yardımcılarını verir. (deste kurmalı savaş ve CCG ailesinin ortak chrome'u.)

const BW := 128.0
const BH := 176.0
const _HitSpark := preload("res://scripts/core/hit_spark.gd")
const _ThreatGlow := preload("res://scripts/core/threat_glow.gd")

# Otomatik savaş-juice'u için token HP takibi: anahtar (başlık+konum) -> son görülen HP.
var _hp_seen := {}
var _shaking := false
# Kart giriş animasyonu (multiset diff): clear_cards render sınırıdır; bir render'da bir
# imza önceki render'da yoksa o kart GERÇEKTEN YENİdir → içeri süzülür (aksi halde yerinde).
var _hand_sig_prev := {}
var _hand_sig_cur := {}
var _new_this_render := 0

## Elde kaç kart var (girdi vuruş-testi için). Alt sınıf override eder.
func hand_count() -> int:
	return 0

## i'nci karta dokunuldu — alt sınıf oynatır.
func on_card_tap(_i: int) -> void:
	pass

func card_x(i: int, n: int, w := BW) -> float:
	# Aynı hata (bkz. trick_game._hand_x): bölen `n` yerine `n-1` olmalı ve
	# kalan genişlikten BİR tam kart düşülmeli. Burada gerçekçi el
	# büyüklüklerinde (6-10) taşma OLUŞMUYOR ama kenar payı n=10'da 6 px'e
	# iniyordu; düzeltmeyle her boyutta 20 px sabit kalıyor.
	var step := minf(w + 12.0, (720.0 - 40.0 - w) / float(maxi(n - 1, 1)))
	return (720.0 - (step * (n - 1) + w)) * 0.5 + i * step

func _input(event: InputEvent) -> void:
	if _over_flag():
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	var n := hand_count()
	for i in range(n - 1, -1, -1):
		if Rect2(Vector2(card_x(i, n), hand_y()), Vector2(BW, BH)).has_point(p):
			on_card_tap(i)
			return

## Alt sınıf _over'ı farklı adlandırabilir; varsayılan "_over".
func _over_flag() -> bool:
	return get("_over") == true

func hand_y() -> float:
	return 800.0

## SAHNE ATMOSFERİ — düz feltin üstüne: arka radyal ışıltı + sürüklenen parçacıklar +
## sinematik vignette. Her savaş oyunu _chrome'dan sonra bir kez çağırır.
func battle_bg(accent := Color("#1E5631"), focus := Vector2(0.5, 0.34)) -> void:
	# _chrome'un düz yeşil feltini kaldır (backdrop'umuz onun yerini alır)
	for c in get_children():
		if c is ColorRect:
			c.queue_free()
	# ---- SAVAŞ SAHNESİ: tam kaplayan zengin backdrop (gök→zemin gradyanı, ışık havuzu,
	# zemin çizgisi, arka silüetler, vignette) ----
	var stage := ColorRect.new()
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
	stage.size = Vector2(maxf(720.0, _va.x), maxf(1280.0, _va.y))
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ssh := Shader.new()
	ssh.code = "shader_type canvas_item;\n" \
		+ "uniform vec4 accent : source_color;\n" \
		+ "uniform vec2 foc;\n" \
		+ "float h21(vec2 p){ return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }\n" \
		+ "void fragment(){\n" \
		+ "  vec2 uv = UV;\n" \
		+ "  vec3 top = accent.rgb * 0.14 + vec3(0.03, 0.04, 0.06);\n" \
		+ "  vec3 bot = accent.rgb * 0.55 + vec3(0.02, 0.025, 0.035);\n" \
		+ "  vec3 col = mix(top, bot, smoothstep(-0.1, 1.05, uv.y));\n" \
		+ "  float d = distance(uv, foc);\n" \
		+ "  col += accent.rgb * (1.0 - smoothstep(0.0, 0.5, d)) * 0.55;\n" \
		+ "  vec2 pd = (uv - vec2(foc.x, foc.y + 0.02)) * vec2(1.0, 2.4);\n" \
		+ "  col += accent.rgb * 0.5 * (1.0 - smoothstep(0.0, 0.17, length(pd)));\n" \
		+ "  float px = uv.x * 6.0;\n" \
		+ "  float pillar = smoothstep(0.42, 0.5, abs(fract(px) - 0.5)) * step(uv.y, 0.55) * step(0.14, uv.y);\n" \
		+ "  col -= vec3(0.02, 0.025, 0.03) * pillar;\n" \
		+ "  float fl = smoothstep(0.58, 0.61, uv.y) * (1.0 - smoothstep(0.61, 0.66, uv.y));\n" \
		+ "  col += accent.rgb * 0.9 * fl;\n" \
		+ "  col *= mix(1.0, 0.72, smoothstep(0.61, 1.0, uv.y));\n" \
		+ "  col += (h21(floor(uv * vec2(360.0, 640.0))) - 0.5) * 0.02;\n" \
		+ "  float vig = smoothstep(0.5, 1.1, distance(uv, vec2(0.5, 0.5)));\n" \
		+ "  col *= 1.0 - vig * 0.6;\n" \
		+ "  COLOR = vec4(col, 1.0);\n" \
		+ "}"
	var sm := ShaderMaterial.new()
	sm.shader = ssh
	sm.set_shader_parameter("accent", accent)
	sm.set_shader_parameter("foc", focus)
	stage.material = sm
	add_child(stage)
	move_child(stage, 1)
	# ---- korlar/toz: iki katman (küçük hızlı + büyük yavaş) ----
	var embers := CPUParticles2D.new()
	embers.amount = 30
	embers.lifetime = 6.0
	embers.position = Vector2(360, 760)
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(400, 620)
	embers.gravity = Vector2(0, -14)
	embers.initial_velocity_min = 4.0
	embers.initial_velocity_max = 16.0
	embers.scale_amount_min = 1.5
	embers.scale_amount_max = 4.5
	embers.color = Color(accent.lightened(0.5).r, accent.lightened(0.5).g, accent.lightened(0.4).b, 0.22)
	var eg := Gradient.new()
	eg.set_color(0, Color(1, 1, 1, 0.0))
	eg.set_color(1, Color(1, 0.95, 0.8, 0.0))
	eg.add_point(0.4, Color(1.0, 0.92, 0.75, 0.30))
	embers.color_ramp = eg   # CPUParticles2D.color_ramp bir Gradient bekler
	add_child(embers)
	move_child(embers, 2)
	# ---- üst cam parlaması (sahne tavanı ışığı) ----
	var motes := CPUParticles2D.new()
	motes.amount = 14
	motes.lifetime = 9.0
	motes.position = Vector2(360, 400)
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(380, 360)
	motes.gravity = Vector2(6, 4)
	motes.initial_velocity_min = 2.0
	motes.initial_velocity_max = 6.0
	motes.scale_amount_min = 2.0
	motes.scale_amount_max = 6.0
	motes.color = Color(1.0, 0.96, 0.85, 0.10)
	add_child(motes)
	move_child(motes, 3)

## Dünya-içi hasar/iyileşme popup'ı — yukarı süzülür + söner (juice).
func pop_number(pos: Vector2, text: String, col: Color, big := false) -> void:
	var l := Label.new()
	l.text = text
	l.position = pos - Vector2(40, 0)
	l.size = Vector2(80, 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.z_index = 50
	l.add_theme_font_size_override("font_size", 46 if big else 34)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", pos.y - 70, Hareket.sure("yukselis")) \
		.set_trans(Hareket.gecis("yukselis")).set_ease(Hareket.yumusama("yukselis"))
	tw.tween_property(l, "scale", Vector2(1.3, 1.3) if big else Vector2(1.1, 1.1), Hareket.sure("vurgu")) \
		.set_trans(Hareket.gecis("vurgu")).set_ease(Hareket.yumusama("vurgu"))
	tw.chain().tween_property(l, "modulate:a", 0.0, Hareket.sure("solma")) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
	tw.chain().tween_callback(l.queue_free)

## Darbe patlaması (genişleyen halka + kıvılcım) verilen dünya konumunda.
func hit_spark(pos: Vector2, col := Color("#FF5A4D"), big := false) -> void:
	var s := _HitSpark.new()
	s.position = pos
	s.color = col
	s.radius = 88.0 if big else 54.0
	add_child(s)

## Kısa ekran sarsıntısı — dünyayı (bg + kartlar) sarsar; HUD (CanvasLayer) sabit kalır.
func shake(amp := 6.0) -> void:
	if _shaking:
		return
	_shaking = true
	var base := position
	var tw := create_tween()
	for i in 5:
		var damp := 1.0 - float(i) / 5.0
		var off := Vector2(randf_range(-amp, amp), randf_range(-amp, amp)) * damp
		tw.tween_property(self, "position", base + off, Hareket.sure("sarsinti")) \
			.set_trans(Hareket.gecis("sarsinti")).set_ease(Hareket.yumusama("sarsinti"))
	tw.tween_property(self, "position", base, Hareket.sure("sarsinti_son")) \
		.set_trans(Hareket.gecis("sarsinti_son")).set_ease(Hareket.yumusama("sarsinti_son"))
	tw.tween_callback(func(): _shaking = false)

## Bir token'ın önceki render'a göre HP değişimini kontrol eder; düştüyse hasar juice'u
## (token flaşı + kıvılcım + hasar sayısı + shake), yükseldiyse heal juice'u üretir.
## vtoken tarafından otomatik çağrılır — oyunların ekstra kod yazması gerekmez.
func _auto_juice(a: BattleCardArt, def: Dictionary, center: Vector2) -> void:
	if not def.has("hp"):
		return
	var hp := int(def["hp"])
	var mx := int(def.get("max", hp))
	var key := "%s@%d,%d" % [str(def.get("title", "")), int(round(center.x / 8.0)), int(round(center.y / 8.0))]
	if _hp_seen.has(key):
		var prev := int(_hp_seen[key])
		var delta := hp - prev
		if delta < 0:                                   # HASAR
			var big := -delta >= maxi(8, mx / 4)
			a.modulate = Color(1.7, 1.55, 1.5)          # token beyaz flaş
			var ft := a.create_tween()
			ft.tween_property(a, "modulate", Color.WHITE, Hareket.sure("solma")) \
				.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
			hit_spark(center, Color("#FF6A54"), big)
			pop_number(center - Vector2(0, 18), "-%d" % (-delta), Color("#FF6E5A"), big)
			shake(9.0 if big else 5.0)
		elif delta > 0 and hp < mx:                     # İYİLEŞME (tam-reset/yeni düşman değil)
			a.modulate = Color(1.2, 1.6, 1.25)
			var ht := a.create_tween()
			ht.tween_property(a, "modulate", Color.WHITE, Hareket.sure("solma")) \
				.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
			pop_number(center - Vector2(0, 18), "+%d" % delta, Color("#8CE0A0"))
	_hp_seen[key] = hp

## clear_cards render sınırıdır: önceki render'ın imzalarını "prev"e devret, yeni turu sıfırla.
func clear_cards() -> void:
	_hand_sig_prev = _hand_sig_cur
	_hand_sig_cur = {}
	_new_this_render = 0
	super.clear_cards()

## Kartın kimlik imzası (görsel-uçucu sel/dim HARİÇ — seçim/afford değişimi yeniden-animasyon tetiklemesin).
func _card_sig(def: Dictionary) -> String:
	return "%s|%s|%s" % [str(def.get("title", "")), str(def.get("cost", -1)), str(def.get("lines", []))]

## Yeni kartı içeri süzer: aşağıdan + soluk + hafif ölçek, kademeli gecikmeyle yaslanır.
## Stagger için tween_interval DEĞİL, her tweener'a set_delay (interval+set_parallel gecikmeyi iptal eder).
func _deal_in(a: BattleCardArt, rest: Vector2) -> void:
	var delay := float(_new_this_render) * 0.05
	_new_this_render += 1
	a.position = rest + Vector2(0, 48)
	a.modulate.a = 0.0
	a.scale = Vector2(0.92, 0.92)
	var tw := a.create_tween()
	tw.set_parallel(true)
	tw.tween_property(a, "position", rest, Hareket.sure("tasima")).set_delay(delay) \
		.set_trans(Hareket.gecis("tasima")).set_ease(Hareket.yumusama("tasima"))
	tw.tween_property(a, "modulate:a", 1.0, Hareket.sure("belirme")).set_delay(delay) \
		.set_trans(Hareket.gecis("belirme")).set_ease(Hareket.yumusama("belirme"))
	tw.tween_property(a, "scale", Vector2.ONE, Hareket.sure("ui_acilma")).set_delay(delay) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))

## Zengin (prosedürel) savaş kartı. def: {title, icon, cost, lines, color, rare, sel, dim}
## Seçili kart (sel) hafifçe yukarı kalkar; yalnız GERÇEKTEN YENİ kartlar içeri süzülür.
func vcard(pos: Vector2, def: Dictionary, w := BW, h := BH) -> BattleCardArt:
	var a := BattleCardArt.new()
	var rest: Vector2 = pos - Vector2(0, 16) if bool(def.get("sel", false)) else pos
	a.setup(def, "card", Vector2(w, h))
	_card_layer.add_child(a)
	var sig := _card_sig(def)
	_hand_sig_cur[sig] = int(_hand_sig_cur.get(sig, 0)) + 1
	if int(_hand_sig_prev.get(sig, 0)) > 0:
		_hand_sig_prev[sig] -= 1        # kalıcı kart → yerinde belir
		a.position = rest
	else:
		_deal_in(a, rest)               # yeni kart → içeri süzül
	return a

## Zengin jeton (düşman/minion/kule): gövde + can barı. def: {title,icon,color,hp,max,atk,sub,sel,dead}
func vtoken(pos: Vector2, def: Dictionary, w := 84.0, h := 96.0) -> BattleCardArt:
	var center := pos + Vector2(w, h) * 0.5
	# saldırı telegrafı: def "threat":true olan (tek-boss düşman) tokenın ardında nabız atan
	# nişan reticle'ı. Opt-in bayrak → CCG board'unda 6 minion'a reticle basıp kalabalık yapmaz.
	if bool(def.get("threat", false)) and not bool(def.get("dead", false)):
		var g := _ThreatGlow.new()
		g.position = center
		g.color = Color("#FF4436")            # sabit canlı tehlike kırmızısı (sahne renginden bağımsız okunur)
		g.radius = maxf(w, h) * 0.64
		_card_layer.add_child(g)      # tokendan ÖNCE eklenir → ağaç-sırası onu arkaya koyar
	var a := BattleCardArt.new()
	a.position = pos
	a.setup(def, "token", Vector2(w, h))
	_card_layer.add_child(a)
	_auto_juice(a, def, center)
	return a

## Renkli savaş-kartı paneli: başlık + efekt satırı + maliyet rozeti.
func panel_card(pos: Vector2, title: String, effect: String, cost: String, col: Color, affordable := true, w := BW, h := BH) -> Panel:
	var panel := Panel.new()
	panel.position = pos
	panel.size = Vector2(w, h)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ps := StyleBoxFlat.new()
	ps.bg_color = col
	ps.set_corner_radius_all(16)
	ps.border_color = Color("#F7EFD8") if affordable else Color(1, 1, 1, 0.15)
	ps.set_border_width_all(3)
	panel.add_theme_stylebox_override("panel", ps)
	_card_layer.add_child(panel)
	plabel(panel, title, 18, 27, Color("#FFFFFF"), w)
	plabel(panel, effect, h * 0.5 - 20, 25, Color("#FFF2D8"), w)
	if cost != "":
		plabel(panel, cost, h - 42, 24, Color("#FFE07A"), w)
	return panel

func plabel(parent: Control, text: String, y: float, fs: int, col: Color, w := BW) -> Label:
	var l := Label.new()
	# tr() ŞART: bu yardımcı ortak CardGameBase.button()/label()'ın kopyası ama çeviri
	# çağrısı kopyalanmamıştı → bu dosyanın metinleri İngilizce modda bile Türkçe
	# kalıyordu (ölçüldü: Blackjack'te "DUR" ve "‹ ANA MENÜ" sızıyordu).
	l.text = tr(text)
	l.position = Vector2(0, y)
	l.size = Vector2(w, 42)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

## Basit bir gövde bloğu (düşman/kahraman) — üst orta.
func body_block(pos: Vector2, size: Vector2, fill: Color, border: Color) -> Panel:
	var b := Panel.new()
	b.position = pos
	b.size = size
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = fill
	st.set_corner_radius_all(24)
	st.border_color = border
	st.set_border_width_all(3)
	b.add_theme_stylebox_override("panel", st)
	_card_layer.add_child(b)
	return b
