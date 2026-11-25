extends SceneTree
## Umuty QA — GERÇEK OYNAMA OTURUMU (video + ses kaydı için).
##
## NEDEN VAR: mevcut testler oyun metotlarını DOĞRUDAN çağırıyor (`v.end_turn()`), bazıları
## da `v.call("_input", ev)` ile sahneye olay yolluyor. İkisi de Godot'un GERÇEK girdi
## hattını atlar: `pressed` sinyaline bağlı düğmeler bu yolla ASLA tetiklenmez. Nitekim
## `CardGameBase.button()`'ın geri-aramayı hiç bağlamadığı hata (27 oyunun tüm düğmeleri
## ölüydü) tam da bu yüzden testlerden geçmişti.
## Bu sürücü `Input.parse_input_event()` kullanır — olay motorun kendi hattından geçer,
## yani bir insanın dokunuşuyla aynı yolu izler.
##
## NE YAPAR: sahneyi açar, ekrandaki etkileşimli öğeleri KEŞFEDER ve sırayla dokunur;
## kart oyunlarında kartlara da dokunur/sürükler. Her eylemi ve oyunun durumundaki
## değişimi stdout'a yazar — böylece videonun gerçekten OYNANDIĞI doğrulanabilir.
##
## Çıkıştan ÖNCE menüye dönen düğmelere (MENÜ / MENU / ‹) DOKUNMAZ: oturum ortasında
## sahne değişirse kayıt anlamsızlaşır.
##
## Kullanım (capture ile birlikte):
##   QA_SCENE=Klondike QA_SECONDS=60 godot --path <proje> -s res://_qa_play.gd \
##       --write-movie out.avi --fixed-fps 30

var _f := 0
var _node: Node
var _fps := 30
var _frames := 1800          # 60 sn @30fps
var _act_every := 24         # ~0.8 sn'de bir eylem
var _acts := 0
var _stuck := 0     # üst üste kaç eylem hiçbir şeyi değiştirmedi
var _log: Array[String] = []
var _last_sig := ""
## Oyunun kendi girdi eylemleri (InputMap'ten, motorun yerleşik ui_* eylemleri hariç).
var _actions: Array[String] = []
var _held: Array = []                        # [eylem, bırakma_karesi]
var _pressed: Dictionary = {}                # basılmış düğme metinleri
var _in_play := false                        # OYNA'ya basıldı mı → arayüze dokunma

## ── BUS TRAFİĞİ ÖRNEKLEME (QA_BUS=1) ──────────────────────────────────────
## Düzen altı bus tanımlıyor ama bir bus'ın VAR OLMASI ses TAŞIDIĞI anlamına
## gelmez. Bu örnekleyici her karede çalan oynatıcıları tarar ve hangi bus'ın
## hangi dosyayı taşıdığını sayar; bir bus hiç görünmüyorsa yönlendirme o
## kategoriye ulaşmamış demektir. "Kapı yeşil ama sıfır şey ölçüldü" tuzağına
## karşı rapor ayrıca KAÇ oynatıcı bulunduğunu ve kaçının çaldığını yazar.
var _bus_say: Dictionary = {}        # bus → çalma örneği sayısı
var _bus_dosya: Dictionary = {}      # bus → {dosya: true}
var _bus_yok: Dictionary = {}        # var olmayan bus'a yazan oynatıcılar
var _bus_atanan: Dictionary = {}     # bus → {dosya: true} (çalmasa da atanmış)
var _oynatici_gorulen := 0
var _bus_ornek := 0
## ÖLÇÜLEN ASIL ŞEY: her oynatıcının bus'ı, akışının yolundan TÜREYENLE aynı mı?
## Trafik sayısı oynanışın nereye ulaştığına bağlı (22 sn'lik rastgele oturumda
## birleşme hiç olmayabilir, jingle hiç çalmaz); atama doğruluğu ise akışı olan
## HER oynatıcı için ölçülebilir. İkisi ayrı raporlanır ki "0 örnek" ile
## "yanlış bus" birbirine karışmasın.
var _uyum := 0
## Girdi BAŞLAMADAN önceki bus seviyeleri. Oturumun sonundaki değer yanıltıcı
## olabilir: sonda ekrandaki her düğmeye dokunuyor ve bunlardan biri SES/SESSİZ
## düğmesi olabilir (aurora-2048'de tam olarak bu oldu, bütün bus'lar -80 dB
## göründü). Trim denetimi bu erken anlık görüntüye bakmalı.
var _sev_ilk := ""
var _uyumsuz: Dictionary = {}        # "dosya: olan→olması_gereken" → sayı

## ── IŞIK SÖZLEŞMESİ ÖRNEKLEME (QA_ISIK=1) ─────────────────────────────────
## `Isik` (addons/umuty_engine/scripts/isik.gd) dört 3B oyunun ortak aydınlatma
## sözleşmesidir ve 2026-10-30 ölçümünde HİÇBİR oyun onu çağırmıyordu — dosya
## yazılmış, okunmamıştı. Sözleşmeyi kapıya bağlamak için önce çalışma anındaki
## GERÇEK değerleri görmek gerekiyor; literal taraması YETMEZ çünkü bibo-bash ve
## bibo-tumble güneşi/ambient'i dünya tanımından (`dd["sun_e"]`) okuyor — kaynakta
## sayı YOK.
##
## Sahne 3B DEĞİLSE bu örnekleyici hiçbir şey bulamaz ve raporu `ucb=0` yazar.
## "Bulamadım" ile "sözleşmeye uyuyor" birbirine karışmasın diye ucb sayısı
## kapının kapsam ölçüsüdür: 0 ise kapı o oyun için ÖLÇMEMİŞTİR.
var _isik_gunes := -1.0
var _isik_amb := -1.0
var _isik_tonemap := -1
var _isik_pozlama := -1.0
var _isik_beyaz := -1.0
var _isik_glow := -1.0
var _isik_doygunluk := -1.0
var _isik_glow_acik := false
var _isik_nokta := 0          ## Omni/Spot sayısı
var _isik_nokta_top := 0.0    ## toplam nokta ışık enerjisi
var _isik_nokta_azami := 0.0
var _ucb_dugum := 0           ## görülen Node3D sayısı (kapsam kanıtı)

## ── BAŞSIZ KOŞU REDDEDİLİR ─────────────────────────────────────────────────
##
## `Input.parse_input_event()` ile gönderilen dokunuş, GUI'ye ancak bir görüntü
## sunucusu varsa ulaşır. `--headless` ile sürücü çalışır, günlük yazar, ÖZET
## basar — ama hiçbir düğmeye BASMAZ. Yani "13 eylem, 1 durum değişimi" gibi
## masum görünen bir rapor üretir ve okuyan kişi oyunu sınanmış sanır.
##
## ÖLÇÜLDÜ (2026-08-31, Blackjack): aynı dokunuş aynı koordinata gönderildi.
##   --headless : SONRA → ÇEK(kapalı) · DUR(kapalı) · DAĞIT      (hiçbir şey olmadı)
##   pencereli  : SONRA → ÇEK · DUR · ...(kapalı)                (el dağıtıldı)
## Ayrıca başsızda görüntü alanı 1280×1280 çıkıyor, pencerelide 720×1280 —
## yani koordinatlar da tasarım kutusuyla uyuşmuyor.
##
## 57 sahnelik bir tarama bu yüzden BOŞA GEÇTİ ve 37 oyun "tepki vermiyor" gibi
## göründü. Boşa geçen ölçüm, olmayan ölçümden kötüdür: yeşil yanar.
## Bu yüzden sürücü başsız koşuda çalışmayı REDDEDER.
func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("play.gd BAŞSIZ KOŞULAMAZ: dokunuşlar GUI'ye ulaşmaz, "
			+ "rapor boşa geçer. `--headless` olmadan koş.")
		print("HATA: play.gd --headless ile koşulamaz (dokunuş GUI'ye ulaşmaz).")
		quit(1)
		return
	seed(20260728)
	var scene := OS.get_environment("QA_SCENE")
	var path := "res://scenes/%s.tscn" % scene if scene != "" else ""
	if path == "" or not ResourceLoader.exists(path):
		path = ProjectSettings.get_setting("application/run/main_scene", "")
	_node = load(path).instantiate()
	root.add_child(_node)
	var s := OS.get_environment("QA_SECONDS")
	if s != "":
		_frames = int(float(s) * float(_fps))


func _process(_dt: float) -> bool:
	_f += 1
	if _f < 40:
		if _f == 39 and OS.get_environment("QA_BUS") != "":
			_sev_ilk = _seviye_dizgi()
		return false                       # açılış animasyonları otursun
	if _f >= _frames:
		_finish()
		quit(0)
		return true
	# basılı tutulan eylemleri zamanı gelince bırak
	for i in range(_held.size() - 1, -1, -1):
		if _f >= int(_held[i][1]):
			var h = _held[i][0]
			if h is int:
				_key(int(h), false)
			else:
				Input.action_release(String(h))
			_held.remove_at(i)
	if _f % _act_every == 0:
		_act()
	if OS.get_environment("QA_BUS") != "":
		# `_node`DAN DEĞİL `root`TAN tara. Autoload'lar sahnenin ÇOCUĞU değil
		# KARDEŞİ (/root/AudioBus); sahneden inen tarama onları tamamen
		# kaçırıyordu ve card-royale'in müziği "hiç oynatıcı yok" görünüyordu.
		_bus_ornekle(root)
	# Işık yalnız BİR kez örneklenir ve erken değil: bibo-dash gün/gece geçişini
	# tween ile sürüyor (`_sun.light_energy = lerpf(...)`), ilk karede yakalanan
	# değer geçişin ortasındaki bir ara değer olurdu. 90. kare ≈ 1,5 sn.
	if _f == 90 and OS.get_environment("QA_ISIK") != "":
		_isik_ornekle(root)
	return false


## Ağaçtaki çalan ses oynatıcılarını tarar. Üç sınıfın da `bus` ve `playing`
## alanı var ama ortak bir üst sınıfı YOK (AudioStreamPlayer2D/3D Node2D/3D'den
## türüyor), bu yüzden üçü ayrı kontrol edilir — `is AudioStreamPlayer` tek
## başına 2D/3D oynatıcıları KAÇIRIR ve night-hunt'ın tamamı 2D.
func _bus_ornekle(n: Node) -> void:
	var calar := false
	var bus := ""
	var ak: AudioStream = null
	if n is AudioStreamPlayer:
		calar = (n as AudioStreamPlayer).playing
		bus = (n as AudioStreamPlayer).bus
		ak = (n as AudioStreamPlayer).stream
	elif n is AudioStreamPlayer2D:
		calar = (n as AudioStreamPlayer2D).playing
		bus = (n as AudioStreamPlayer2D).bus
		ak = (n as AudioStreamPlayer2D).stream
	elif n is AudioStreamPlayer3D:
		calar = (n as AudioStreamPlayer3D).playing
		bus = (n as AudioStreamPlayer3D).bus
		ak = (n as AudioStreamPlayer3D).stream
	else:
		for c in n.get_children():
			_bus_ornekle(c)
		return
	_oynatici_gorulen += 1
	if AudioServer.get_bus_index(bus) < 0:
		_bus_yok[bus] = int(_bus_yok.get(bus, 0)) + 1
	if ak != null and not ak.resource_path.is_empty():
		if not _bus_atanan.has(bus):
			_bus_atanan[bus] = {}
		(_bus_atanan[bus] as Dictionary)[ak.resource_path.get_file()] = true
		var gereken := SesBus.bus(ak.resource_path)
		# Düzende olmayan bir bus'a yönlendirmek zarar verir: Godot sesi
		# Master'a düşürür ve ölçülmüş trim atlanır. Oyunda o bus yoksa
		# mevcut atama doğru sayılır (örn. night-hunt'ta UI bus'ı yok).
		if AudioServer.get_bus_index(gereken) < 0:
			gereken = bus
		if gereken == bus:
			_uyum += 1
		else:
			var k := "%s: %s→%s" % [ak.resource_path.get_file(), bus, gereken]
			_uyumsuz[k] = int(_uyumsuz.get(k, 0)) + 1
	if calar:
		_bus_ornek += 1
		_bus_say[bus] = int(_bus_say.get(bus, 0)) + 1
		if ak != null:
			if not _bus_dosya.has(bus):
				_bus_dosya[bus] = {}
			(_bus_dosya[bus] as Dictionary)[ak.resource_path.get_file()] = true
	for c in n.get_children():
		_bus_ornekle(c)

## Bir eylem seç ve GERÇEK girdi olarak gönder.
func _act() -> void:
	var buttons: Array = []
	var cards: Array = []
	_collect(_node, buttons, cards)
	var did := ""
	# SOLITAIRE: gerçek oynayış SÜRÜKLEMEDİR, dokunuş değil. Oyunun KENDİ kural
	# arayüzünden (pick_group + can_drop) YASAL bir hamle bulunur ve gerçek sürükleme
	# olarak uygulanır. Rastgele dokunmak "oynamak" sayılmaz: 12 sn'lik ilk denemede
	# 13 eylemin yalnız 4'ü durumu değiştirmişti.
	if _node.has_method("can_drop") and _node.has_method("_pile_ids"):
		did = _try_solitaire_move()
		if did != "":
			_after(did)
			return
	# OYNANIŞ KİPİNE GEÇTİKTEN SONRA ARAYÜZE DOKUNMA.
	# Ölçüldü: sürücü menüde dolaşıp duraklat/ayarlar/DİL düğmelerine basıyordu — 60
	# saniyelik kaydın büyük kısmı OYUNU değil AYAR PANELİNİ gösteriyordu, hatta oyunun
	# dilini Almancaya çevirmişti. Video oyunu incelemek için çekiliyor; arayüzde gezinmek
	# incelemenin konusu değil.
	if _in_play and _actions.size() > 0:
		buttons.clear()
	# SIKIŞMA KAÇIŞI: üst üste 3 eylem hiçbir şeyi değiştirmediyse büyük olasılıkla
	# önümüzde bir kalıcı panel var. Kapatma düğmesi normalde engellidir (rastgele
	# basılırsa oyunu kapatabilir), ama BURADA bilinçli olarak aranır ve basılır.
	if _stuck >= 3:
		var kapat := _find_close(_node)
		if kapat != null:
			var kr: Rect2 = kapat.get_global_rect()
			_tap(kr.position + kr.size * 0.5)
			_stuck = 0
			_after("KAÇIŞ:panel-kapat")
			return
	# SIRALI DAĞITIM — "önce kart, sonra düğme" sırası jestlere HİÇ sıra bırakmıyordu.
	# Ölçüldü: aurora %5, Match3 %1, market %8 etkili çıkıyordu çünkü sürücü ekranda
	# düğme bulduğu sürece hep düğmeye basıyor, tahtayı hiç kullanmıyordu.
	# Artık üç kanal dönüşümlü: kart → jest → düğme. Böylece her oyun kendi asıl
	# etkileşim biçimine mutlaka maruz kalır.
	var slot := _acts % 3
	if slot == 1:
		var g := _gesture()
		if g != "":
			_after(g)
			return
	if cards.size() > 0 and slot != 2:
		var c: Node = cards[randi() % cards.size()]
		var r: Rect2 = (c as Control).get_global_rect()
		_tap(r.position + r.size * 0.5)
		did = "kart@%d,%d" % [int(r.position.x), int(r.position.y)]
	elif buttons.size() > 0:
		# AYNI DÜĞMEYE İKİ KEZ BASMA: sürücü "II" (duraklat) düğmesine üst üste basıp
		# oyunu dondurup çözüyordu; kayıt boyunca hiçbir şey ilerlemiyordu.
		var pool: Array = []
		for x in buttons:
			if not _pressed.has(String((x as Button).text)):
				pool.append(x)
		if pool.is_empty():
			pool = buttons
		var b: Button = pool[randi() % pool.size()]
		var txt := String(b.text)
		_pressed[txt] = true
		var br := b.get_global_rect()
		_tap(br.position + br.size * 0.5)
		did = "düğme[%s]" % txt.substr(0, 18)
		# OYNA/PLAY basıldıysa artık oynanış kipindeyiz
		var up := txt.to_upper()
		if up.contains("OYNA") or up.contains("PLAY") or up.contains("KOŞ") or up.contains("BAŞLA"):
			_in_play = true
	# JEST DAĞARCIĞI — oyunlarda InputMap eylemi YOK (ölçüldü: altı projede de [input]
	# bölümü boş). Hepsi ham `InputEventScreenTouch` / `ScreenDrag` / `Key` okuyor.
	# "Eylem bas" yaklaşımı bu yüzden hiçbir şey yapmıyordu: 480 karede 1 eylem.
	# Onun yerine gerçek bir oyuncunun yapacağı jestler döngüsel olarak gönderilir.
	if did == "":
		did = _gesture()
	if did == "":
		return
	_after(did)

func _after(did: String) -> void:
	_acts += 1
	var sig := _state_sig()
	var changed := "değişti" if sig != _last_sig else "—"
	_stuck = 0 if sig != _last_sig else _stuck + 1
	_last_sig = sig
	_log.append("f%04d %-28s %s" % [_f, did, changed])

## Oyunun kendi kurallarına göre YASAL bir hamle bul ve gerçek sürüklemeyle uygula.
## Bulunamazsa "" döner (çağıran taraf dokunuşa düşer — ör. stok çevirme).
func _try_solitaire_move() -> String:
	var ids = _node.call("_pile_ids")
	if not (ids is Array):
		return ""
	var order: Array = (ids as Array).duplicate()
	order.shuffle()
	for from_id in order:
		var p = _node.call("_pile_by_id", from_id)
		if p == null:
			continue
		var n: int = int(p.call("size"))
		for i in range(maxi(0, n - 6), n):          # üstteki birkaç kart yeterli
			var grp = _node.call("pick_group", String(from_id), i)
			if not (grp is Array) or (grp as Array).is_empty():
				continue
			for to_id in order:
				if String(to_id) == String(from_id):
					continue
				if not bool(_node.call("can_drop", String(from_id), i, String(to_id))):
					continue
				var a: Vector2 = _node.call("_card_pos", String(from_id), i)
				var b: Vector2 = _node.call("origin", String(to_id))
				var cw: float = float(_node.get("CW"))
				var ch: float = float(_node.get("CH"))
				_drag(a + Vector2(cw, ch) * 0.5, b + Vector2(cw, ch) * 0.5)
				return "sürükle %s[%d]→%s" % [from_id, i, to_id]
	return ""

## Gerçek sürükleme: bas → ara hareketler → bırak (hepsi motorun girdi hattından).
func _drag(a: Vector2, b: Vector2) -> void:
	var d := InputEventMouseButton.new()
	d.button_index = MOUSE_BUTTON_LEFT
	d.pressed = true
	d.position = a
	d.global_position = a
	Input.parse_input_event(d)
	for t in [0.2, 0.45, 0.7, 0.9, 1.0]:
		var m := InputEventMouseMotion.new()
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		m.position = a.lerp(b, t)
		m.global_position = m.position
		Input.parse_input_event(m)
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT
	u.pressed = false
	u.position = b
	u.global_position = b
	Input.parse_input_event(u)

## Sırayla: yukarı/aşağı/sola/sağa kaydır · ekrana dokun · yön tuşu + zıplama.
## Hangisini dinlediğini bilmediğimiz oyunlar için hepsi denenir; dinlemeyen görmezden gelir.
func _gesture() -> String:
	var vw := float(root.size.x)
	var vh := float(root.size.y)
	var c := Vector2(vw * 0.5, vh * 0.55)
	var k := _acts % 7
	match k:
		0: _swipe(c, c + Vector2(0.0, -vh * 0.22)); return "kaydır-yukarı"
		1: _swipe(c, c + Vector2(0.0, vh * 0.22)); return "kaydır-asagi"
		2: _swipe(c, c + Vector2(-vw * 0.24, 0.0)); return "kaydır-sol"
		3: _swipe(c, c + Vector2(vw * 0.24, 0.0)); return "kaydır-sag"
		4: _touch(c); return "dokun-merkez"
		5:
			if _actions.size() > 0:
				var a: String = _actions[randi() % _actions.size()]
				Input.action_press(a)
				_held.append([a, _f + 8])
				return "eylem[%s]" % a
			return "dokun-merkez"
		_:
			var keys := [KEY_W, KEY_A, KEY_D, KEY_SPACE, KEY_J]
			var kc: int = keys[randi() % keys.size()]
			_key(kc, true)
			_held.append([kc, _f + 12])
			return "tus[%d]" % kc

func _touch(p: Vector2) -> void:
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.pressed = true
	t.position = p
	Input.parse_input_event(t)
	var u := InputEventScreenTouch.new()
	u.index = 0
	u.pressed = false
	u.position = p
	Input.parse_input_event(u)
	_tap(p)                                   # fare olayını da yolla (ikisini de dinleyen var)

func _swipe(a: Vector2, b: Vector2) -> void:
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.pressed = true
	t.position = a
	Input.parse_input_event(t)
	var prev := a
	for f in [0.25, 0.5, 0.75, 1.0]:
		var pt := a.lerp(b, f)
		var dg := InputEventScreenDrag.new()
		dg.index = 0
		dg.position = pt
		dg.relative = pt - prev
		prev = pt
		Input.parse_input_event(dg)
		var mm := InputEventMouseMotion.new()
		mm.position = pt
		mm.global_position = pt
		mm.relative = dg.relative
		mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(mm)
	var u := InputEventScreenTouch.new()
	u.index = 0
	u.pressed = false
	u.position = b
	Input.parse_input_event(u)

func _key(code: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)

## Menüden çıkaran düğmeler HARİÇ, görünür ve etkin düğmeler.
## Görünür bir kapatma düğmesi bul (sıkışma kaçışı için).
func _find_close(n: Node) -> Button:
	if n is Button and (n as Button).is_visible_in_tree() and not (n as Button).disabled:
		var u := String((n as Button).text).to_upper()
		if u.contains("KAPAT") or u.contains("CLOSE") or u == "X" or u.contains("GERİ"):
			return n
	for c in n.get_children():
		var r := _find_close(c)
		if r != null:
			return r
	return null

func _collect(n: Node, buttons: Array, cards: Array) -> void:
	if n is Control and (n as Control).is_visible_in_tree():
		if n is BaseButton and not (n as BaseButton).disabled:
			var t := ""
			if n is Button:
				t = (n as Button).text
			var up := t.to_upper()
			# Sahneyi terk eden düğmelere dokunma — oturum ortasında sahne değişirse
			# kaydın geri kalanı başka bir oyunu gösterir ve inceleme anlamını yitirir.
			# ⚙ de HARİÇ: ayarlar panelini açıp ağacı DURAKLATIYOR ve oturumun geri
			# kalanı donmuş bir ekranı kaydediyor (ölçüldü: 12 sn'lik denemede f0312'de
			# panel açıldı ve sonraki eylemler etkisiz kaldı).
			# Duraklat ("II"), ayar/dil/kredi düğmeleri de HARİÇ — hepsi oyunu değil
			# arayüzü gösterir ve kaydın konusu dışındadır.
			var block := (up.contains("MEN") or up.begins_with("‹") or up.contains("ANA")
					or t.contains("⚙") or t.strip_edges() == "II"
					or up.contains("AYAR") or up.contains("KREDİ") or up.contains("SETTING")
					or up.contains("DEUTSCH") or up.contains("ENGLISH") or up.contains("TÜRKÇE")
					or up.contains("ESPAÑOL") or up.contains("FRANÇAIS")
					or up.contains("SIFIRLA")
					# PANEL AÇICILARI: sürücü kostüm/albüm/dükkân panelini açıp içeride
					# KİLİTLENİYORDU — kapatma düğmesi ("KAPAT") engelli listede olduğu
					# için çıkamıyor, 18 saniyelik kaydın TAMAMI aynı paneli gösteriyordu
					# (ölçüldü: bibo-bash oturumu %10 etkili, 3 farklı kare bire bir aynı).
					or up.contains("KOSTÜM") or up.contains("KOSTUM")
					or up.contains("ALBÜM") or up.contains("ALBUM")
					or up.contains("DÜKKAN") or up.contains("DÜKKÂN") or up.contains("MAĞAZA")
					or up.contains("SHOP") or up.contains("STORE"))
			if not block:
				buttons.append(n)
		elif n.get_class() == "Control" or n is Control:
			# CardArt bir Control'dür; sınıf adıyla değil, betik sınıfıyla ayırt et
			var scr = n.get_script()
			if scr != null and String(scr.resource_path).ends_with("card_art.gd"):
				cards.append(n)
	for c in n.get_children():
		_collect(c, buttons, cards)

func _tap(p: Vector2) -> void:
	# GERÇEK girdi hattı: parse_input_event → viewport → Control._gui_input / pressed sinyali.
	var d := InputEventMouseButton.new()
	d.button_index = MOUSE_BUTTON_LEFT
	d.pressed = true
	d.position = p
	d.global_position = p
	Input.parse_input_event(d)
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT
	u.pressed = false
	u.position = p
	u.global_position = p
	Input.parse_input_event(u)

## EVRENSEL DURUM PARMAK İZİ — eylemin bir ETKİSİ oldu mu?
## İlk sürüm `_score`, `_hp` gibi ALAN ADLARI arıyordu ve bu adlar yalnız card-royale'in
## bazı oyunlarında var. Sonuç: hub, aurora ve dört bibo oyununda imza HEP BOŞ çıktı,
## yani "hiçbir eylem etkili olmadı" raporlandı — oyunlar aslında oynanıyorken.
## Ölçüldü: 13 oturumun 11'i bu yüzden sahte "%0 etkili" göründü.
## Artık EKRANIN KENDİSİ parmak izi: görünür etiket metinleri + düğüm sayısı. Bu, oyunun
## iç yapısını bilmeden çalışır ve gerçekten "ekranda bir şey değişti mi" sorusunu ölçer.
func _state_sig() -> String:
	var texts: Array[String] = []
	_texts_of(_node, texts)
	# TAHTA DURUMU DA GİRER: yalnız yazılara bakmak yetmiyordu. Match3'te bir taşı
	# seçmek hiçbir ETİKETİ değiştirmez (yalnız o taşın rengi/konumu değişir), bu yüzden
	# 73 eylemin yalnız 1'i "etkili" görünüyordu — oyun aslında tepki veriyorken.
	# Kart/taş düğümlerinin konum ve modülasyon toplamı, tahtadaki her değişimi yakalar.
	var acc := _board_of(_node, 0.0)
	return "%d|%d|%s|%d" % [_count(_node), texts.size(),
		"¦".join(texts).md5_text(), int(acc)]

func _board_of(n: Node, acc: float) -> float:
	if n is Control:
		var scr = n.get_script()
		if scr != null and String(scr.resource_path).ends_with("card_art.gd"):
			var c := n as Control
			acc += c.position.x + c.position.y * 3.0 + c.modulate.r * 977.0
	for ch in n.get_children():
		acc = _board_of(ch, acc)
	return acc

func _texts_of(n: Node, out: Array[String]) -> void:
	if n is Label and (n as Label).is_visible_in_tree():
		out.append((n as Label).text)
	elif n is Button and (n as Button).is_visible_in_tree():
		out.append((n as Button).text)
	for c in n.get_children():
		_texts_of(c, out)

func _count(n: Node) -> int:
	var c := 1
	for ch in n.get_children():
		c += _count(ch)
	return c

func _finish() -> void:
	print("=== OYNAMA OTURUMU: %s ===" % OS.get_environment("QA_SCENE"))
	for l in _log:
		print(l)
	var changed := 0
	for l in _log:
		if l.ends_with("değişti"):
			changed += 1
	print("ÖZET eylem=%d durum_değişimi=%d kare=%d" % [_acts, changed, _f])
	if OS.get_environment("QA_BUS") != "":
		_bus_rapor()
	if OS.get_environment("QA_ISIK") != "":
		_isik_rapor()


func _seviye_dizgi() -> String:
	var sev: Array[String] = []
	for i in AudioServer.bus_count:
		sev.append("%s=%.1f%s" % [AudioServer.get_bus_name(i),
			AudioServer.get_bus_volume_db(i),
			"(sessiz)" if AudioServer.is_bus_mute(i) else ""])
	return " ".join(sev)


func _bus_rapor() -> void:
	print("=== BUS TRAFİĞİ ===")
	var duzen: Array[String] = []
	for i in AudioServer.bus_count:
		duzen.append(AudioServer.get_bus_name(i))
	print("düzendeki bus: %s" % ", ".join(duzen))
	print("taranan oynatıcı örneği=%d · çalarken yakalanan=%d" % [_oynatici_gorulen, _bus_ornek])
	var bos: Array[String] = []
	for b in duzen:
		if b == "Master":
			continue
		var n := int(_bus_say.get(b, 0))
		var at: Array = (_bus_atanan.get(b, {}) as Dictionary).keys()
		at.sort()
		if at.is_empty():
			bos.append(b)
			# Bu bir kusur DEĞİL zorunlu olarak: çoğu oyun vokal ve zincir
			# oynatıcısını ilk kullanımda kuruyor, 22 sn'lik oturum oraya
			# ulaşmamış olabilir. Kapı buna değil, YANLIŞ atamaya bakar.
			print("  %-10s  atanan 0   — bu oturumda o kategoriden oynatıcı doğmadı" % b)
		else:
			var ds: Array = (_bus_dosya.get(b, {}) as Dictionary).keys()
			ds.sort()
			print("  %-10s  atanan %2d dosya · %4d çalma örneği%s  [%s]" % [b, at.size(), n,
				("  (bu oturumda hiç çalmadı)" if n == 0 else ""),
				", ".join(PackedStringArray(at.slice(0, 4)))])
	for b in _bus_say.keys():
		if not duzen.has(b):
			print("  %-10s  %4d örnek  ⚠ DÜZENDE YOK" % [b, int(_bus_say[b])])
	for b in _bus_yok.keys():
		print("  ⚠ var olmayan bus'a yazan oynatıcı: \"%s\" (%d örnek)" % [b, int(_bus_yok[b])])
	# ÇALIŞMA ANINDAKİ BUS SEVİYELERİ — düzendeki ölçülmüş trim hâlâ duruyor mu?
	# Ses ayarı kaydırıcısı `set_bus_volume_db` ile YAZIYOR; eskiden tabanı
	# siliyordu. Varsayılan kaydırıcı 1.0 → +0 dB, yani bu değerler
	# `default_bus_layout.tres`teki volume_db ile aynı olmalı.
	print("BUS_SEVIYE_ILK " + _sev_ilk)
	print("BUS_SEVIYE_SON " + _seviye_dizgi())
	for k in _uyumsuz.keys():
		print("  ⚠ YANLIŞ BUS  %s  (%d örnek)" % [k, int(_uyumsuz[k])])
	print("atama: %d uyumlu · %d farklı uyumsuz" % [_uyum, _uyumsuz.size()])
	print("BUS_SONUC bos=%d yok=%d ornek=%d uyum=%d uyumsuz=%d" % [
		bos.size(), _bus_yok.size(), _bus_ornek, _uyum, _uyumsuz.size()])


## Sahnedeki aydınlatmayı BİR kez örnekler. Ortam üç yerden gelebilir:
## WorldEnvironment düğümü · Camera3D.environment · World3D.environment
## (varsayılan ortam). Yalnız ilkine bakan bir sonda bibo-market'i kaçırırdı.
func _isik_ornekle(n: Node) -> void:
	if n is Node3D:
		_ucb_dugum += 1
	if n is DirectionalLight3D:
		var d := n as DirectionalLight3D
		# Birden fazla yönlü ışık olabilir (bibo-bash'te `fill` var, 0.16).
		# Sözleşme GÜNEŞ'i ilgilendirir: en güçlü olanı güneş sayıyoruz.
		if d.light_energy > _isik_gunes:
			_isik_gunes = d.light_energy
	elif n is OmniLight3D or n is SpotLight3D:
		var e: float = (n as Light3D).light_energy
		_isik_nokta += 1
		_isik_nokta_top += e
		_isik_nokta_azami = maxf(_isik_nokta_azami, e)
	elif n is WorldEnvironment:
		_isik_ortam_oku((n as WorldEnvironment).environment)
	elif n is Camera3D:
		_isik_ortam_oku((n as Camera3D).environment)
	for c in n.get_children():
		_isik_ornekle(c)


func _isik_ortam_oku(env: Environment) -> void:
	if env == null or _isik_amb >= 0.0:
		return                              # ilk bulunan ortam geçerlidir
	_isik_amb = env.ambient_light_energy
	_isik_tonemap = int(env.tonemap_mode)
	_isik_pozlama = env.tonemap_exposure
	_isik_beyaz = env.tonemap_white
	_isik_glow_acik = env.glow_enabled
	_isik_glow = env.glow_intensity
	_isik_doygunluk = env.adjustment_saturation if env.adjustment_enabled else 1.0


func _isik_rapor() -> void:
	print("=== IŞIK SÖZLEŞMESİ ===")
	if _ucb_dugum == 0:
		# 2B oyun. "Sözleşmeye uyuyor" DEĞİL "ölçülecek bir şey yok".
		print("ISIK_SONUC ucb=0  (2B sahne — ışık kararı yok, ölçüm yapılmadı)")
		return
	var oran := -1.0
	if _isik_amb > 0.0 and _isik_gunes >= 0.0:
		oran = _isik_gunes / _isik_amb
	print("  Node3D düğümü ........ %d" % _ucb_dugum)
	print("  güneş enerjisi ....... %.3f" % _isik_gunes)
	print("  ambient enerjisi ..... %.3f" % _isik_amb)
	print("  güneş/ambient oranı .. %.3f" % oran)
	print("  tonemap .............. %d  (2=FILMIC)" % _isik_tonemap)
	print("  pozlama .............. %.3f" % _isik_pozlama)
	print("  beyaz nokta .......... %.3f" % _isik_beyaz)
	print("  glow ................. %s  şiddet %.3f" % [_isik_glow_acik, _isik_glow])
	print("  doygunluk ............ %.3f" % _isik_doygunluk)
	print("  nokta ışık ........... %d adet · toplam %.2f · en güçlü %.2f"
		% [_isik_nokta, _isik_nokta_top, _isik_nokta_azami])
	print("ISIK_SONUC ucb=%d gunes=%.4f amb=%.4f oran=%.4f tonemap=%d poz=%.4f beyaz=%.4f glow=%d gsid=%.4f doy=%.4f nokta=%d nokta_top=%.3f nokta_azami=%.3f" % [
		_ucb_dugum, _isik_gunes, _isik_amb, oran, _isik_tonemap, _isik_pozlama,
		_isik_beyaz, (1 if _isik_glow_acik else 0), _isik_glow, _isik_doygunluk,
		_isik_nokta, _isik_nokta_top, _isik_nokta_azami])
