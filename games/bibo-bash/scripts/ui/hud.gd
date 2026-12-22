extends CanvasLayer
class_name Hud
## Minimal but real HUD: Hype/combo readout + on-screen punch/jump buttons.
## Movement is keyboard (WASD) for now; a virtual joystick is the next Faz 1 increment.

const DISPLAY_FONT_PATH := "res://assets/fonts/bangers/Bangers-Regular.ttf" # OFL-1.1

var _hype_label: Label
var _combo_label: Label
var _pickup_label: Label
## Üst üste toplanan jetonlar tek satırda birikir; art arda dört bildirim
## birbirini kesmesin.
var _pickup_sum := 0
var _pickup_tw: Tween
var _mission_label: Label
var _hp_label: Label
## CAN İKON SATIRI — "♥" metni yerine çizilmiş kalp. Yazı tipine bağlı değil,
## dolu/boş ayrımı aynı şeklin soluk hâliyle yapılıyor.
var _hp_box: HBoxContainer
var _hp_max := 0
var _font: Font
var _backdrops: Array = []
## Tek plakayı paylaşan okumalar (bkz. `_backdrop_group`).
var _grup_plaka: Panel
var _grup_ogeler: Array = []

func _ready() -> void:
	add_to_group("hud")
	if ResourceLoader.exists(DISPLAY_FONT_PATH):
		_font = load(DISPLAY_FONT_PATH) as Font
	_build()
	var hype := get_tree().get_first_node_in_group("hype")
	if hype and hype.has_signal("changed"):
		hype.changed.connect(_on_hype_changed)
	var mission := get_tree().get_first_node_in_group("mission")
	if mission:
		mission.updated.connect(_on_mission_updated)
		mission.finished.connect(_on_mission_finished)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_signal("hp_changed"):
		player.hp_changed.connect(_on_hp_changed)
		if player.has_method("hp"):
			_on_hp_changed(player.hp(), player.max_hp) # initial fill (player readied first)

func _build() -> void:
	_hype_label = Label.new()
	_hype_label.position = Vector2(28.0, 20.0)
	_hype_label.add_theme_font_size_override("font_size", UiKit.PUNTO["panel_title"])
	_hype_label.add_theme_color_override("font_color", Color("#F5F7FC"))
	_hype_label.text = "HYPE 0"
	add_child(_hype_label)

	_combo_label = Label.new()
	_combo_label.position = Vector2(28.0, 74.0)
	_combo_label.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	_combo_label.add_theme_color_override("font_color", Color("#FFC857"))
	add_child(_combo_label)

	# TOPLAMA BİLDİRİMİ AYRI ETİKET.
	# Önceki sürümde `flash_pickup()` KOMBO ETİKETİNİN İÇİNE yazıyor, 0.7 s sonra
	# da onu BOŞALTIYORDU. Yani jeton toplayan oyuncunun komboları ekrandan
	# siliniyordu — üstelik kombo devam ederken. Yıkım oyununda kombo, oyuncunun
	# saldırısını sürdürmesinin tek geri bildirimi; onu silen bir bildirim
	# doğrudan oynanışı bozuyordu. İki okuma iki ayrı satırda durmalı.
	_pickup_label = Label.new()
	_pickup_label.position = Vector2(28.0, 162.0)
	_pickup_label.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	_pickup_label.add_theme_color_override("font_color", Color("#9BFFB0"))
	add_child(_pickup_label)

	_mission_label = Label.new()
	_mission_label.position = Vector2(760.0, 22.0)
	_mission_label.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	_mission_label.add_theme_color_override("font_color", Color("#57E3FF"))
	add_child(_mission_label)

	_hp_label = Label.new()
	_hp_label.position = Vector2(28.0, 118.0)
	_hp_label.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	_hp_label.add_theme_color_override("font_color", Color("#FF6B57"))
	add_child(_hp_label)

	# HUD PLAKALARI — okunabilirlik ölçümle gerekli çıktı.
	# Bu etiketler CANLI OYUN DÜNYASININ üstünde duruyor ve arkalarında hiçbir zemin yoktu.
	# Ölçüldü (tools/qa/standards.py): HP göstergesi 2.6:1, kostüm satırı 3.5:1 — WCAG AA
	# eşiği 4.5:1. Parlak bir sahnede (ham zemin sRGB 0.998) kırmızı yazı tamamen kayboluyor.
	# Menüdeki karartma perdesi buraya UYGULANMAZ; HUD ayrı katman. Çözüm, her okumanın
	# arkasına yarı saydam koyu plaka — mobil oyunlarda standart ve okunurluğu garanti eder.
	# ── SOL ÜST BLOK TEK PLAKA, ETİKET BAŞINA DEĞİL ───────────────────────
	# ETİKET BAŞINA PLAKA KAREDE KÖTÜ GÖRÜNÜYOR — ölçülmedi, GÖRÜLDÜ
	# (2026-11-09, docs/qa/baselines/bibo-bash__main): HYPE'ın plakası, CAN'ın
	# plakası ve kalp satırının kendi plakası ÜÇ AYRI koyu kutu çiziyor;
	# üstelik alttaki kutu üsttekinin sol alt köşesinden sarkıyor. Okunurluk
	# ölçütü (WCAG 4.5:1) üçünde de yeşil — ölçüt çözümü görüyor, kusuru
	# GÖRMÜYOR. Aynı sınıf kusur bibo-market ve bibo-tumble'da `attach_group`
	# ile çözülmüştü; bibo-bash kendi plaka kodunu taşıdığı için atlanmıştı.
	#
	# Blok = tur durumu okumaları (hype · kombo · can + kalpler). GÖREV sağ
	# üstte ayrı bir okuma, TOPLAMA bildirimi ise geçici bir tost: ikisi grubun
	# dışında kalır, yoksa tost her göründüğünde plaka aşağı doğru büyür.
	_backdrop_group([_hype_label, _combo_label, _hp_label])
	for l in [_mission_label, _pickup_label]:
		_backdrop(l)

	var joy := BiboVirtualJoystick.new()
	joy.position = Vector2(70.0, 430.0)
	add_child(joy)

	_add_button(tr("ZIPLA"), Vector2(920.0, 500.0), "bb_jump")
	_add_button(tr("YUMRUK"), Vector2(1090.0, 500.0), "bb_punch")

## Bir etikete yarı saydam koyu plaka takar ve boyutunu her karede eşitler.
## NEDEN HER KARE: metin değişince (HYPE 0 → HYPE 1240) etiketin genişliği değişiyor;
## sabit boyutlu plaka ya taşar ya da yazıyı kırpar. Dört etiket için maliyet ihmal edilir.
func _backdrop(l: Label) -> void:
	if l == null:
		return
	var p := Panel.new()
	# a=0.82: ÖLÇÜLDÜ. 0.72'de HP göstergesi 3.6:1'de kalıyordu (gerek 4.5). Zemin sRGB
	# 0.28→0.18 inince kontrast 1.47 kat artıyor → 5.3:1. Kırmızının anlamı korunur;
	# yazı rengini açmak 'hasar' okumasını zayıflatırdı.
	# HUD PLAKASI KİT DİLİNE UYDURULDU: menü kartıyla aynı yuvarlaklık ve gölge, böylece
	# oyun içi ile menü tek bir arayüz gibi okunur. Karartma değeri ölçülmüş haliyle kalır.
	# KİT DİLİ: yarıçap, gölge ve kenar artık `UiKit.panel_style`den geliyor.
	# Elle yazılan değerler (r14, gölge 8@(0,3)) kit "plate" tonuyla zaten
	# birebir aynıydı — tek fark gölge alfası 0,45 → 0,50. DOLGU PARAMETRE
	# KALIR: a=0,82 ÖLÇÜLMÜŞ bir değer (yukarıdaki künye), kit onu ezmemeli.
	p.add_theme_stylebox_override(
		"panel", UiKit.panel_style(Color(0.04, 0.03, 0.09, 0.82), "plate"))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	move_child(p, 0)          # etiketlerin ALTINDA kalsın (çizim sırası = çocuk sırası)
	_backdrops.append([p, l])
	# SİNYALE BAĞLA, `_process`'e DEĞİL.
	# İlk sürüm her karede eşitliyordu ve MENÜDE ÇALIŞMIYORDU: bibo-bash menüde ağacı
	# duraklatıyor (`pause_on_menu`), duraklamada `_process` durur → plakalar hiç
	# boyutlanmadı ve HP göstergesi menüde 3.6:1'de kaldı (oyunda 5.3:1 iken).
	# `item_rect_changed` duraklamadan etkilenmez ve kare-başına iş de bırakmaz.
	l.item_rect_changed.connect(_sync_backdrop.bind(p, l))
	l.visibility_changed.connect(_sync_backdrop.bind(p, l))
	# Label'ın "metin değişti" sinyali yok; sabit boyutlu etikette rect değişmez ve
	# plaka hiç boyutlanmaz. Çizim sinyali metin güncellemesinde her zaman gelir.
	l.draw.connect(_sync_backdrop.bind(p, l))
	_sync_backdrop(p, l)

## ── GRUP PLAKASI ──────────────────────────────────────────────────────────
## Aynı bilgi bloğundaki okumalar TEK dikdörtgen paylaşır: çakışma imkânsız
## olur ve HUD tek bir nesne gibi okunur. Ölçü, öğelerin birleşik sınırı.
func _backdrop_group(ogeler: Array) -> void:
	_grup_ogeler = ogeler.duplicate()
	var p := Panel.new()
	p.add_theme_stylebox_override(
		"panel", UiKit.panel_style(Color(0.04, 0.03, 0.09, 0.82), "plate"))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	move_child(p, 0)
	_grup_plaka = p
	for o in _grup_ogeler:
		_grup_sinyal(o)
	_sync_group()

## Gruba sonradan katılan öğe (ör. can azamisi değişince yeniden kurulan kalp
## satırı). Listeden geçersiz düğümler burada süpürülür.
func _gruba_ekle(o: Control) -> void:
	var temiz: Array = []
	for e in _grup_ogeler:
		if e != null and is_instance_valid(e):
			temiz.append(e)
	if o != null and is_instance_valid(o) and not temiz.has(o):
		temiz.append(o)
		_grup_sinyal(o)
	_grup_ogeler = temiz
	_sync_group()

func _grup_sinyal(o: Variant) -> void:
	if o == null or not is_instance_valid(o) or not (o is Control):
		return
	var c := o as Control
	if not c.item_rect_changed.is_connected(_sync_group):
		c.item_rect_changed.connect(_sync_group)
	if not c.visibility_changed.is_connected(_sync_group):
		c.visibility_changed.connect(_sync_group)
	# Label'ın "metin değişti" sinyali yok; sabit boyutlu etikette rect
	# değişmez. Çizim sinyali metin güncellemesinde her zaman gelir.
	if c is Label and not (c as Label).draw.is_connected(_sync_group):
		(c as Label).draw.connect(_sync_group)

func _sync_group() -> void:
	if not is_instance_valid(_grup_plaka):
		return
	var mn := Vector2(1e9, 1e9)
	var mx := Vector2(-1e9, -1e9)
	var goruntu := false
	for o in _grup_ogeler:
		if o == null or not is_instance_valid(o):
			continue
		var c := o as Control
		if c == null or not c.is_visible_in_tree():
			continue
		# Boş etiket plakayı büyütmemeli; kalp satırında metin kavramı yok.
		if c is Label and (c as Label).text.strip_edges() == "":
			continue
		goruntu = true
		# `size` TEK BAŞINA YETMİYOR: yerleşim oturmamışken 0 kalabiliyor ve
		# plaka metni keser. Yetkili ölçü ikisinin BÜYÜĞÜ.
		var gercek := Vector2(
			maxf(c.size.x, c.get_combined_minimum_size().x),
			maxf(c.size.y, c.get_combined_minimum_size().y))
		mn = mn.min(c.position)
		mx = mx.max(c.position + gercek)
	_grup_plaka.visible = goruntu
	if goruntu:
		_grup_plaka.position = mn - Vector2(16.0, 8.0)
		_grup_plaka.size = (mx - mn) + Vector2(32.0, 16.0)

func _sync_backdrop(p: Panel, l: Label) -> void:
	if not is_instance_valid(p) or not is_instance_valid(l):
		return
	var on := l.is_visible_in_tree() and l.text.strip_edges() != ""
	p.visible = on
	if on:
		p.position = l.position - Vector2(14.0, 6.0)
		p.size = l.size + Vector2(28.0, 12.0)

func _add_button(label: String, pos: Vector2, action: String) -> void:
	var b := Button.new()
	b.text = label
	b.position = pos
	b.custom_minimum_size = Vector2(150.0, 90.0)
	# Godot varsayılan düğme stili parlak sahnede eriyor (ölçüldü: 3.5:1, gerek 4.5).
	# Koyu yarı saydam gövde + açık yazı hem okunur hem dokunulası görünür.
	# EYLEM DÜĞMELERİ (ZIPLA / YUMRUK) KİTE BAĞLANDI.
	# Eskiden düz yarı saydam siyah + 2 px çerçeveydi; menüdeki yeni gövdeli düğmelerin
	# yanında oyun içi düğmeler "eski oyundan kalmış" gibi duruyordu. Kit aynı gövde
	# dokusunu, aynı dudağı ve aynı basılma hissini verir — arayüz tek dil konuşur.
	UiKit.apply_button(b, Color("#FF6B57"), "secondary", _font, 30)
	b.focus_mode = Control.FOCUS_NONE
	add_child(b)
	b.button_down.connect(func() -> void:
		Input.action_press(action)
		get_tree().call_group("audio", "play", "ui_click", 1.0))
	b.button_up.connect(func() -> void: Input.action_release(action))

func _on_hype_changed(score: int, combo: int) -> void:
	_hype_label.text = "HYPE %d" % score
	_combo_label.text = ("COMBO x%d" % combo) if combo > 1 else ""

func _on_hp_changed(hp: int, max_hp: int) -> void:
	# İKON SATIRI: ilk çağrıda kurulur (azami can ancak o an biliniyor).
	if _hp_box == null or _hp_max != max_hp:
		if _hp_box and is_instance_valid(_hp_box):
			_hp_box.queue_free()
		_hp_max = max_hp
		# `plaka := false`: kalpler grup plakasının İÇİNDE duruyor, kendi
		# zeminleri üçüncü bir kutu çiziyordu (künye `_build` içinde).
		_hp_box = UiKit.ikon_satiri(self, "kalp", max_hp, 26, Color("#FF6B57"),
									4, false)
		_hp_box.position = _hp_label.position + Vector2(52.0, 4.0)
		# Kutu can azamisi değişince YENİDEN kuruluyor; grup listesi de
		# yenilenmeli, yoksa plaka serbest bırakılmış düğümü ölçmeye çalışır.
		_gruba_ekle(_hp_box)
	UiKit.ikon_satiri_guncelle(_hp_box, maxi(hp, 0))
	_hp_label.text = tr("CAN")

func _on_mission_updated(progress: int, target: int, time_left: float) -> void:
	var mission := get_tree().get_first_node_in_group("mission")
	var loc := ""
	if mission and mission.location_label != "":
		loc = mission.location_label + " · "
	_mission_label.text = "%s%s  %d/%d   %ds" % [loc, _mission_type_label(), progress, target, int(ceil(time_left))]

func _on_mission_finished(won: bool, medal: String) -> void:
	_mission_label.text = (tr("TAMAM! %s") % tr(_madalya_adi(medal))) if won \
		else tr("SÜRE DOLDU")


## ── İÇ KİMLİK EKRANA BASILMAZ ────────────────────────────────────────────
## Eskiden `String(mission.mission_type).to_upper()` yazıyordu: iç kimlik
## ("destruction") doğrudan büyük harfe çevrilip HUD'a basılıyordu. Sonuç,
## tamamen Türkçe bir arayüzün ortasında "DESTRUCTION" — üstelik çeviri
## sondası bunu YAKALAYAMAZ, çünkü sonda TÜRKÇE harf arıyor, İngilizce
## kelime değil. Aynı satırda "CLEARED!" ve "TIME UP" da sabitti.
##
## İç kimlik ile ekran metni ayrıldı: kimlik kodda kalır, ekrana çevrilebilir
## bir anahtar gider.
const GOREV_ADI := {
	"destruction": "YIKIM", "combo": "COMBO", "brawl": "KAVGA",
	"escape": "KAÇIŞ", "survive": "HAYATTA KAL", "boss": "PATRON",
}
const MADALYA_ADI := {
	"gold": "ALTIN", "silver": "GÜMÜŞ", "bronze": "BRONZ", "none": "MADALYASIZ",
}


func _madalya_adi(m: String) -> String:
	return String(MADALYA_ADI.get(m, "MADALYASIZ"))


func _mission_type_label() -> String:
	var mission := get_tree().get_first_node_in_group("mission")
	if mission == null:
		return tr("GÖREV")
	return tr(String(GOREV_ADI.get(String(mission.mission_type), "GÖREV")))

## Jeton toplandığında kısa bildirim — kazanç ANINDA görünür olmalı.
## KOMBOYA DOKUNMAZ: kendi satırında birikir, art arda toplamalarda tek
## bildirimde toplanır ve sayaç sıfırlanmadan üst üste yazılmaz.
func flash_pickup(amount: int) -> void:
	if _pickup_label == null:
		return
	_pickup_sum += amount
	_pickup_label.text = "+%d ⭐" % _pickup_sum
	if _pickup_tw and _pickup_tw.is_valid():
		_pickup_tw.kill()
	_pickup_tw = create_tween()
	_pickup_tw.tween_interval(Hareket.okuma(_pickup_label.text))
	_pickup_tw.tween_callback(func() -> void:
		if is_instance_valid(_pickup_label):
			_pickup_label.text = ""
			_pickup_sum = 0)
