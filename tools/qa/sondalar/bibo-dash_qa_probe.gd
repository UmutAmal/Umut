extends SceneTree
## Umuty QA — KATMAN 4 SONDASI: gerçek-zamanlı performans + arayüz geometrisi ölçümü.
##
## NEDEN AYRI BİR SONDA: `capture.py` (movie-maker) performans ÖLÇEMEZ — `--write-movie`
## sabit-fps çalışır, yani kare süresi duvar saatiyle ilgisizdir. Bu sonda movie-maker
## KULLANMAZ, `Engine.max_fps = 0` ve vsync kapalı ile serbest koşar; böylece elde edilen
## kare süresi gerçek işleme maliyetidir.
##
## DÜRÜST SINIR: bu Mac'te ölçülür, telefonda değil. Mutlak FPS telefonu temsil etmez.
## Anlamlı olan KARŞILAŞTIRMA: aynı makinede sahneler arası maliyet farkı ve "60 fps
## bütçesinin (16.7 ms) kaç katı hızlı" başlığı. Bir sahne burada 60'a yakınsa telefonda
## kesin sorunludur.
##
## Toplanan:
##   perf  : ortalama/en kötü kare süresi (ms), serbest fps, çizim çağrısı, nesne sayısı
##   ui    : her etkileşimli Control'ün ekran dikdörtgeni (dokunma hedefi denetimi için)
##   text  : metin taşıyan Control'lerin dikdörtgeni (kontrast denetimi için, Python ölçer)
##
## Çıktı: QA_OUT (JSON) + QA_SHOT (PNG, aynı kare)

var _f := 0
var _t := 0.0
var _node: Node
var _samples: Array[float] = []
var _draw_calls := 0
var _cpu_ms := 0.0
var _phys_ms := 0.0
var _wall_us := 0
var _dimmers: Array = []      # tam ekran karartma katmanları (modal panel arkaplanı)
var _order := 0               # ağaç/çizim sırası — örtülme kararı bunun üstünde verilir
var _fps_sum := 0.0
var _objects := 0
var _warmup := 1.5      # sn — ilk kareler her zaman yavaştır (gölgelendirici derlemesi vb.)
var _measure := 4.0     # sn — ölçüm penceresi

func _initialize() -> void:
	seed(12345)
	var scene := OS.get_environment("QA_SCENE")
	var path := "res://scenes/%s.tscn" % scene if scene != "" else ""
	if path == "" or not ResourceLoader.exists(path):
		path = ProjectSettings.get_setting("application/run/main_scene", "")
	if not ResourceLoader.exists(path):
		push_error("QA: sahne bulunamadı")
		quit(1)
		return
	_node = load(path).instantiate()
	root.add_child(_node)
	# SERBEST KOŞU: vsync ve fps sınırı kalkmazsa her sahne 60 fps ölçülür ve
	# aralarındaki maliyet farkı GÖRÜNMEZ olur — ölçümün tüm anlamı kaybolur.
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	# CPU/GPU DARBOĞAZ DENEYİ: aynı sahne düşük çözünürlükte koşturulur. Kare süresi
	# belirgin düşerse darboğaz doldurma/GPU'dadır; değişmezse CPU'dadır (çizim çağrısı,
	# betik, sahne ağacı). Godot'un `TIME_PROCESS` sayacı bunun için KULLANILAMAZ —
	# ölçüldü ki kare süresinden büyük değerler veriyor, yani kareyle kıyaslanabilir
	# bir büyüklük değil. Deney tartışmasız.
	var res := OS.get_environment("QA_RES")
	if res != "":
		var parts := res.split("x")
		if parts.size() == 2:
			DisplayServer.window_set_size(Vector2i(int(parts[0]), int(parts[1])))

## Menüyü kapatıp OYUNU BAŞLATIR.
## NEDEN GEREKLİ: sonda varsayılan olarak açılış ekranını ölçer, ama asıl önemli olan
## OYNANIŞ karesidir — bibo oyunlarında menü geniş bir şehir manzarası gösteriyor ve
## ölçüm oynanışı temsil etmiyor. `game_shell.gd` dört bibo projesinde ortak: `hide_menu()`
## metodu ve `_cfg["on_play"]` geri-çağrısı var; ikisi de duck-typing ile bulunur
## (SceneTree betiğinde sınıf çözümlemesi güvenilir değil).
func _start_play(n: Node) -> bool:
	if n.has_method("hide_menu"):
		var cfg = n.get("_cfg")
		get_tree_paused_off()
		n.call("hide_menu")
		if cfg is Dictionary and cfg.has("on_play"):
			var cb = cfg["on_play"]
			if cb is Callable and (cb as Callable).is_valid():
				(cb as Callable).call()
		return true
	for c in n.get_children():
		if _start_play(c):
			return true
	return false

func get_tree_paused_off() -> void:
	paused = false

func _determinize(v: Node) -> void:
	seed(12345)
	if OS.get_environment("QA_PLAY") != "":
		if _start_play(v):
			return
	for m in ["new_game", "_on_new_game", "new_round", "_start_fight", "new_hand", "restart"]:
		if not v.has_method(m):
			continue
		var argc := -1
		for d in v.get_method_list():
			if String(d["name"]) == m:
				argc = (d["args"] as Array).size()
				break
		if argc == 0: v.call(m)
		elif argc >= 2: v.call(m, 4242, false)
		elif argc == 1: v.call(m, 4242)
		return

func _process(dt: float) -> bool:
	_f += 1
	if _f == 1:
		_determinize(_node)
		return false
	_t += dt
	if _t < _warmup:
		return false
	if _t < _warmup + _measure:
		# ÇAPRAZ DOĞRULAMA: `dt`'ye tek başına güvenme. Godot'un idle deltası ile gerçek
		# duvar saati ayrışabilir (ölçüldü: CPU sayacı kare süresinden BÜYÜK çıkıyordu,
		# yani en az biri yanlıştı). Duvar saati tartışmasız referanstır.
		if _wall_us == 0:
			_wall_us = Time.get_ticks_usec()
		_samples.append(dt * 1000.0)
		_fps_sum += Engine.get_frames_per_second()
		# HER KAREDE örnekle, sonda tek anlık okuma DEĞİL: bu sayaçlar kare kare
		# dalgalanıyor ve tek örnek kare süresinden büyük çıkıp anlamsız (negatif) fark
		# üretiyordu. Ortalama alınır.
		_cpu_ms += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		_phys_ms += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		_draw_calls = maxi(_draw_calls, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		_objects = maxi(_objects, int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
		return false
	_finish()
	quit(0)
	return true

func _finish() -> void:
	_samples.sort()
	var n := _samples.size()
	var avg := 0.0
	for s in _samples:
		avg += s
	avg = avg / maxf(1.0, float(n))
	# p95: takılmaları (stutter) yakalar — ortalama iyiyken p95 kötüyse oyun "takık" hissedilir
	var p95 := _samples[int(float(n) * 0.95)] if n > 1 else avg
	var wall_avg := float(Time.get_ticks_usec() - _wall_us) / 1000.0 / maxf(1.0, float(n))

	var interactive: Array = []
	var texts: Array = []
	_walk(_node, interactive, texts)
	_mark_occluded(interactive)
	_mark_occluded(texts)

	var out := {
		"scene": OS.get_environment("QA_SCENE"),
		"perf": {
			"samples": n,
			"avg_ms": wall_avg,
			"delta_avg_ms": avg,
			"engine_fps": _fps_sum / maxf(1.0, float(n)),
			"p95_ms": p95,
			"worst_ms": _samples[n - 1] if n > 0 else 0.0,
			"free_fps": 1000.0 / maxf(0.001, avg),
			"draw_calls": _draw_calls,
			"objects": _objects,
			# NEREYE BAKACAĞINI ÖLÇÜMLE BUL: toplam kare süresi tek başına "neyi optimize
			# edeyim" sorusunu cevaplamaz.
			# DİKKAT — Godot'da `TIME_PROCESS` "betik süresi" DEĞİLDİR: bir idle karesinin
			# TOPLAM CPU süresidir (betik + sahne ağacı + çizim komutlarının hazırlanması,
			# GPU hariç). Kare süresine yakınsa oyun CPU-BAĞIMLI demektir; belirgin
			# küçükse darboğaz GPU'dadır. (İlk sürümde "betik" diye etiketlenmişti ve tek
			# anlık okunuyordu — kare süresinden büyük çıkıp anlamsız negatif fark veriyordu.)
			"cpu_ms_UNRELIABLE": _cpu_ms / maxf(1.0, float(n)),
			"physics_ms": _phys_ms / maxf(1.0, float(n)),
			"primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
			"phys_bodies": Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS),
			"node_count": _count(_node),
			"video_mem_mb": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		},
		"interactive": interactive,
		"texts": texts,
	}
	var f := FileAccess.open(OS.get_environment("QA_OUT"), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(out, "  "))
		f.close()
	var shot := OS.get_environment("QA_SHOT")
	if shot != "":
		root.get_texture().get_image().save_png(shot)

## MODAL ÖRTÜ ALTINDAKİLERİ İŞARETLE.
## NEDEN: bibo-market oynanışa bir hikâye diyaloğuyla başlıyor ve o panelin tam ekran
## karartması ARKASINDAKİ HUD'u da soluklaştırıyor. Ölçüm o anı yakalayınca "GÜN 1"
## okuması 2.2:1 çıkıyordu — oysa metin modalin altında, okunması BEKLENMİYOR.
## Bu bir sahte bulgudur: örtülü öğeler ayrı işaretlenir, başarısızlık sayılmaz.
##
## ── ESKİ ÖLÇÜT BÜTÜN DENETİMİ KÖRLEŞTİRİYORDU ─────────────────────────────
##
## Eski kural "sonra çizilen + ekranın ≥%85'i + ColorRect/Panel" idi. `ScreenGlow`
## tam olarak bunu karşılıyor: `CanvasLayer(layer=15)` içinde tam ekran bir
## ColorRect. Ama o dikdörtgen GÖRÜNMEZ — gölgelendiricisi `COLOR.a = edge *
## amount` yazıyor ve `amount` dinlenme hâlinde 0,0. ColorRect'in kendi `color`
## alanı (1,1,1,1) okunduğu için sonda onu "opak modal karartma" sanıyordu.
##
## SONUÇ ÖLÇÜLDÜ (bibo-market menüsü): 8 metnin 8'i, 4 düğmenin 4'ü "örtülü"
## işaretlendi; kontrast denetimi HİÇBİR ŞEY ölçmeden `contrast ✓` bastı.
## Aynı overlay bibo-bash ve bibo-tumble'da da var — üç oyunun erişilebilirlik
## kapısı aylardır boş küme üzerinden yeşil veriyordu.
##
## ── YENİ ÖLÇÜT: KARARTMA HEM ENGELLEMELİ HEM BOYAMALI ─────────────────────
##
## 1. GİRDİYİ ENGELLER (`mouse_filter != IGNORE`). Bir modalin TANIMI arkasıyla
##    etkileşimi kesmesidir; kesmiyorsa modal değil, süstür. Depodaki ayrım
##    zaten tam bu çizgide: gerçek karartmalar (`dim`, `veil`, `yakala`) STOP,
##    süsler (`ScreenGlow`, HUD plakaları, rehber, tabela) IGNORE.
## 2. GERÇEKTEN BOYAR (etkin alfa ≥ 0,35). ColorRect'te `color.a`, Panel'de
##    stylebox'ın `bg_color.a`; ikisi de `modulate`/`self_modulate` ile çarpılır.
##    Gölgelendiricili bir yüzeyde bildirilen renk YALAN olabilir, bu yüzden
##    materyali olan ColorRect'in rengine güvenilmez — ama 1. koşul zaten
##    süsleri eliyor, çünkü süs girdiyi geçirir.
##
## Ölçüt: sonra çizilen (ağaçta daha ilerideki), görüntü alanının ≥ %85'ini
## kaplayan, GİRDİYİ ENGELLEYEN ve GERÇEKTEN BOYAYAN bir ColorRect/Panel varsa,
## altındaki öğe örtülüdür.
func _mark_occluded(items: Array) -> void:
	var vp := Vector2(root.size)
	var area := maxf(1.0, vp.x * vp.y)
	for it in items:
		var r := Rect2(float(it["x"]), float(it["y"]), float(it["w"]), float(it["h"]))
		it["occluded"] = false
		for d in _dimmers:
			if int(d["order"]) <= int(it["order"]):
				continue                        # önce çizilmiş → örtmez
			var dr: Rect2 = d["rect"]
			if dr.get_area() / area < 0.85:
				continue
			if dr.encloses(r) or dr.intersects(r):
				it["occluded"] = true
				break

## Bir yüzeyin GERÇEKTEN boyadığı alfa: bildirilen renk × modulate zinciri.
## Panel'de renk stylebox'tan gelir. Okunamayan bir stylebox (doku vb.) opak
## sayılır — orada tahmin etmektense karartma varsaymak güvenli taraftır.
func _etkin_alfa(c: Control) -> float:
	var a := c.modulate.a * c.self_modulate.a
	if c is ColorRect:
		return a * (c as ColorRect).color.a
	if c is Panel:
		var sb := (c as Panel).get_theme_stylebox("panel")
		if sb is StyleBoxEmpty:
			return 0.0
		if sb is StyleBoxFlat:
			return a * (sb as StyleBoxFlat).bg_color.a
		return a
	return a


func _count(n: Node) -> int:
	var c := 1
	for ch in n.get_children():
		c += _count(ch)
	return c

## Görünür ve etkileşimli Control'leri toplar.
## GÖRÜNÜRLÜK ŞART: gizli menü/panellerdeki düğmeler dokunma hedefi ihlali sayılmaz —
## aksi halde rapor, kullanıcının hiç göremediği düğmelerle dolar ve sinyal boğulur.
func _walk(n: Node, interactive: Array, texts: Array) -> void:
	_order += 1
	if n is Control:
		var c := n as Control
		if c.is_visible_in_tree():
			var r := c.get_global_rect()
			# tam ekran karartıcı adayları: modal panellerin arkaplanı
			# (künye: `_mark_occluded`) — SÜSLER ELENİR, yoksa denetim körleşir
			if (c is ColorRect or c is Panel) and r.size.x > 1.0 and r.size.y > 1.0 \
					and c.mouse_filter != Control.MOUSE_FILTER_IGNORE \
					and _etkin_alfa(c) >= 0.35:
				_dimmers.append({"order": _order, "rect": r})
			if r.size.x > 1.0 and r.size.y > 1.0:
				if c is BaseButton and not (c as BaseButton).disabled:
					interactive.append({
						"name": String(c.name), "type": c.get_class(),
						# YOL ŞART: düğüm adları otomatik üretiliyor (@Label@66) ve tek
						# başına hangi dosyanın ürettiğini SÖYLEMİYOR. Bulguyu düzeltmek
						# için önce yerini aramak gerekiyordu; yol bu adımı ortadan kaldırır.
						"path": String(_node.get_path_to(c)),
						"order": _order,
						"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y,
					})
				var txt := ""
				var col := Color(1, 1, 1)
				var fsize := 0
				if c is Label:
					txt = (c as Label).text
					col = c.get_theme_color("font_color")
					fsize = c.get_theme_font_size("font_size")
				elif c is RichTextLabel:
					txt = (c as RichTextLabel).get_parsed_text()
					col = c.get_theme_color("default_color")
					fsize = c.get_theme_font_size("normal_font_size")
				elif c is Button:
					txt = (c as Button).text
					col = c.get_theme_color("font_color")
					fsize = c.get_theme_font_size("font_size")
				if txt.strip_edges() != "":
					texts.append({
						"name": String(c.name), "type": c.get_class(),
						"path": String(_node.get_path_to(c)),
						"order": _order,
						"text": txt.substr(0, 40),
						# GERÇEK yazı rengi: piksel yüzdeliğinden çıkarım GÜVENİLMEZ.
						# Ölçüldü: 180×74 düğmede yazı piksellerin ~%10'u olduğu için p95
						# bile hâlâ ARKA PLANI okuyor ve kontrast 1.6:1 gibi sahte çıkıyor
						# (gerçek uçlar [6,26,15]–[234,242,230] ≈ 15:1 iken).
						"fr": col.r8, "fg": col.g8, "fb": col.b8, "fa": col.a,
						"font_size": fsize,
						"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y,
					})
	for ch in n.get_children():
		_walk(ch, interactive, texts)
