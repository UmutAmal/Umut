extends Node3D
## ── STİLİZE YÜZEY: ÇÖZÜM DEPODA VARDI, BU OYUNA TAŞINMAMIŞTI ────────────
##
## BULUNDU (2026-10-14, görsel kalite araştırması + depo taraması):
## `addons/umuty_engine/shaders/stylized_surface.gdshader` tam da eksik olan
## şey — basamaklı toon ışık düşüşü, AYRI SOĞUK gölge tonu, fresnel rim,
## bantlı specular, gök/zemin hemisferik ambient. `stylize.gd` onu sahnenin
## tamamına uyguluyor.
##
## Ölçüldü: bu altyapı YALNIZ bibo-market ve bibo-tumble'da kuruluydu.
## bibo-bash (881 glb) ve bibo-dash (643 glb) — en büyük iki 3B oyun — ve
## night-hunt'ta tek bir `.gdshader` dosyası bile yoktu; düz
## `StandardMaterial3D` + Lambert ile çiziliyorlardı.
##
## "2007 flash oyunları daha güzel" şikâyetinin birinci teknik karşılığı
## budur: şikâyet edilen oyunlar, çözümün kurulmadığı oyunlar. Haftalarca
## bu sahnede renk ve pozlama ayarı yapıldı — oysa yüzey modeli hiç
## kurulmamıştı. Desen taraması kuralı (bir yerde çözülen kusuru depoda
## ara) tam burada uygulanmamış.
const STYLIZE := preload("res://addons/umuty_engine/scripts/stylize.gd")

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")

# ── QA KANCALARI YALNIZ HATA AYIKLAMA DERLEMESİNDE OKUNUR ───────────────────
#
# Bu dosyadaki `OS.get_environment(...)` çağrıları geliştirme/ölçüm kancasıdır.
# Denetimde bulundu: yayın koduna gömülü duruyorlardı ve bazıları oynanışı
# doğrudan değiştiriyordu — `TUMBLE_COURSE` kayda `course_unlocked` yazıp TÜM
# bölümleri kalıcı açıyor, `NH_QA_AIM` nişanı devralıp otomatik ateş ediyor,
# `DASH_DIST` mesafeyi ileri sarıyor.
#
# GERÇEKÇİ CİDDİYET: normal bir Android/iOS cihazında kullanıcı uygulamaya
# ortam değişkeni geçiremez (kök ya da adb gerekir), yani telefonda pratik bir
# istismar değildi. Ama masaüstü dışa aktarımında tek satırlık bir kabuk
# komutuyla çalışır ve her hâlükârda hata ayıklama kancasının yayın
# derlemesinde durmasının bir gerekçesi yok.
#
# `OS.is_debug_build()` editörden/kaynaktan koşarken true döner, dışa
# aktarılmış YAYIN derlemesinde false. Böylece QA araçları (tools/qa/*)
# çalışmaya devam eder, oyuncunun eline geçen sürümde kanca ölüdür.
#
# ⚠ AMA YALNIZ MASAÜSTÜNDE. Ölçüldü (2026-11-08, emülatöre sonda konarak):
# Android'de uygulamaya ortam değişkeni GEÇİRİLEMİYOR ve `am start --esa
# command_line_args` ekstrası da ulaşmıyor (üç anahtar denendi). Yani
# buradaki kancalar CİHAZDA HİÇ ÇALIŞMAZ — masaüstü Godot koşumlarında
# çalışır. Cihazda bayrak gerekiyorsa yol `user://.qa_bayrak` dosyasıdır;
# örneği `night-hunt/scripts/main.gd:_qa_kanca()`.

## KADRAJ DERECELENDİRMESİ — vinyet + köşe soluklaştırma + ayrık tonlama.
## Ölçüm altı oyunun altısında da histogramın GÖLGE bandının boş olduğunu
## gösterdi; siyah çıpası olmayan görüntü ne kadar renk katılırsa katılsın
## "yıkanmış" görünür. Bkz. addons/umuty_engine/scripts/frame_grade.gd
const FRAME_GRADE := preload("res://addons/umuty_engine/scripts/frame_grade.gd")
## REKLAM YERLEŞİMİ — sıklık sınırı ad_bus.gd içinde.
const AD_BUS := preload("res://addons/umuty_engine/scripts/ad_bus.gd")
## Bibo Bash — world bootstrap. Builds ONE free-roam neighborhood ("Blip Block"):
## central plaza + ring road + 8 themed districts + building ring. Missions pick
## which district the player spawns at (arena_index -> theme), the world is shared.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/Player.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/HUD.tscn")
const BOSS_SCENE: PackedScene = preload("res://scenes/npc/Boss.tscn")
const HAZARD_SCENE: PackedScene = preload("res://scenes/hazards/Hazard.tscn")

@export var arena_index := 0
@export var mission_index := 0
@export var mood := "day" # "day" | "sunset" — cinematic golden-hour grade

var _db: ContentDB
var _sky_clouds: Array = []   # [{node, spd}]
var _blimp: Node3D
var _blimp_t := 0.0
var _glow: ScreenGlow
var _results: CanvasLayer     # mission-end panel (TEKRAR / SIRADAKİ)
var _costumes_ui: CanvasLayer # kostüm seçim paneli
var _last_style_earn := 0     # son görevden kazanılan stil puanı (sonuç panelinde gösterilir)
var _ui_font: Font
var _player: CharacterBody3D
var _camera: CameraRig
var _hype: HypeSystem
var _mission: MissionSystem
var _ads: Node
var _shell: GameShell
var _hud: CanvasLayer
var _pending_banner := ""
## Ölçüm modunda afişler hiç kurulmaz (bkz. `qa_dismiss`).
var _qa_afis_sus := false
## Ekranda duran afiş katmanı — `qa_dismiss` bunu doğrudan siler.
var _afis_kat: CanvasLayer = null

const FX := preload("res://addons/umuty_engine/scripts/fx_library.gd")
const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")

## Bu turun stilize ayarı. SONRADAN DOĞAN her nesne de bununla çevrilir;
## aksi hâlde sahnede iki yüzey modeli olur (bkz. `_stilize_et`).
var _stil_ayar := "sehir"


## Sonradan doğan bir düğümü sahnenin yüzey modeline KATAR.
##
## NEDEN AYRI KAPI (2026-10-15): `STYLIZE.apply_tree` yalnız ÇAĞRILDIĞI AN
## var olan düğümleri çevirir. Oyuncu, boss ve tehlikeler o çağrıdan SONRA
## doğduğu için düz Lambert kalıyordu: dünya toon, sahnenin en göze çarpan
## üç nesnesi düz. `stylize.gd`'nin kendi belgesi tam olarak bunu yasaklıyor
## ("sahnede karışık iki yüzey modeli bulunur — tutarsızlığın en görünür
## hâli"). Her doğum bu kapıdan geçerse bir daha unutulamaz.
##
## SIRA ÖNEMLİ: rig'ler kendi malzemelerini İNŞA SIRASINDA yazıyor
## (`bibo_rig` 111/143/160/178/198, `hedef_rig._robot/_balon`). Bu yüzden
## çevirme doğumdan SONRA yapılır — önce yapılsa o yazmalar stilize
## malzemesini ezerdi.
##
## ÇALIŞMA ZAMANI renk yazan yollar (`set_body_tint`) artık türden bağımsız
## (`STYLIZE.renk_yaz`), yoksa çevirme onları sessizce öldürürdü.

## Madalya anahtarı → rozet. TEK yerde: hem görev afişi (önceki madalya)
## hem sonuç paneli (yeni madalya) buradan okur. İki ayrı sözlük tutmak,
## birinin güncellenip ötekinin unutulması demektir.
const MADALYA_ROZET := {"gold": " 🥇", "silver": " 🥈", "bronze": " 🥉", "none": ""}

func _stilize_et(n: Node, etiket: String) -> void:
	if n == null:
		return
	var k := STYLIZE.apply_tree(n, _stil_ayar)
	print("[BiboBash] stilize %s: %d yüzey" % [etiket, k])


func _ready() -> void:
	# ── SİMGE YEDEĞİ ────────────────────────────────────────────────────
	# Android 15+ renkli emoji yazı tipini Godot çizemiyor; simgeler
	# ekranda SESSİZCE kayboluyor. Pakete konan tek-renk simge yüzü her
	# yazı tipine yedek olarak bağlanır. (bkz. simge_yedegi.gd)
	SIMGE_YEDEGI.kur()
	# ── PALET BAĞLANIR ──────────────────────────────────────────────────
	# `UiKit` renkleri bir palet kaynağına bakar; atanmazsa dosyadaki eski
	# sabitler (240° mor ikincil düğme) kullanılır ve o mor bu oyunun ton
	# ailesiyle hiç kesişmiyor — "tek karede üç ton ailesi" bulgusunun
	# üçüncü ailesi buydu. Bağlanınca düğme oyunun kendi rampasından gelir.
	# Kontrast bağlamadan ÖNCE ölçüldü (bkz. BUTUNLUK_OLCUMU §30): roller
	# birer kademe kaydırıldıktan sonra yazı/gövde 6,39–9,65:1, WCAG AA üstü.
	UiKit.palet = load("res://assets/palet.tres")
	UiKit.tipografi = load("res://assets/tipografi.tres")
	Hareket.etkin = load("res://assets/hareket.tres")
	_setup_input()
	# MOBILE PERF PACK: a dense 3D city on a phone GPU needs all four levers.
	# (1) render 3D at 70% resolution (fill-rate is the wall on gl_compatibility)
	if OS.has_feature("mobile"):
		get_viewport().scaling_3d_scale = 0.7
	_db = ContentDB.new()
	_db.load_all()
	# KAMPANYA AKIŞI: ilerleme kalıcı — sahne yeniden yüklense de kaldığın görevden devam
	SaveBus.configure("bibo_bash", {"bash_arena": 0, "bash_mission": 0})
	arena_index = clampi(int(SaveBus.get_value("bash_arena", arena_index)), 0, 9)
	mission_index = maxi(int(SaveBus.get_value("bash_mission", mission_index)), 0)
	_ui_font = load("res://assets/fonts/bangers/Bangers-Regular.ttf") if ResourceLoader.exists("res://assets/fonts/bangers/Bangers-Regular.ttf") else null

	_glow = ScreenGlow.attach(self)
	# KADRAJ DERECELENDİRMESİ — ölçüm bu sahnede gölge bandını 0.074 gösterdi
	# (sağlıklı ~0.22). Siyah çıpası yok; vinyet onu kurar.
	var _fg := FRAME_GRADE.kur(self, "sicak")
	# ÖLÇÜMLE KISILDI: varsayılan güçle gölge bandı 0.373'e çıktı (hedef ~0.22).
	# Şehir sahnesi zaten koyu zeminli; vinyetin işi çıpa kurmak, sahneyi yutmak değil.
	_fg.guc = 0.40
	_fg.baslangic = 0.50
	_fg.uygula()
	_shell = GameShell.attach(self, {
		"title": "BIBO BASH",
		# Sokak dövüşü: asimetrik afiş düzeni (bkz. game_shell `_build_menu_afis`).
		"menu_layout": "afis",
		"subtitle": "BSH_SUB",
		"accent": Color("#FF6B57"),
		"font": "res://assets/fonts/bangers/Bangers-Regular.ttf",
		"pause_on_menu": true,
		"on_play": func() -> void:
			if _hud:
				_hud.visible = true
			if _pending_banner != "":
				_banner(_pending_banner, 3.0),
		"on_restart": func() -> void:
			_terk_edilen_turu_geri_al()
			get_tree().reload_current_scene(),
		"stats": func() -> String:
			return tr("BSH_LOC") % [arena_index + 1, mission_index + 1],
		"menu_music": "res://assets/audio/music/bash_menu.ogg",
		"extra_buttons": [{"label": "KOSTÜMLER", "cb": func() -> void: _open_costumes()}],
		"credits_extra": tr("SHELL_CR_MUSIC_OWN"),
	})
	_hype = HypeSystem.new()
	add_child(_hype)
	var last_blink := [0]
	_hype.changed.connect(func(_score: int, combo: int) -> void:
		if combo >= last_blink[0] + 5:
			last_blink[0] = combo - (combo % 5)
			_glow.pulse(Color("#FFD166"), clampf(0.16 + combo * 0.01, 0.16, 0.3), 0.5)
			GameShell.haptic(16)
		elif combo == 0:
			last_blink[0] = 0)
	add_child(ImpactFeedback.new())
	add_child(AudioDirector.new())

	var arena_def := _db.arena(arena_index)
	_build_environment()
	_build_world_ground()

	_camera = CameraRig.new()
	add_child(_camera)

	# the whole neighborhood, every district dressed + crowded
	var spawned := WorldComposer.build(self, _db)
	# Dünya kurulduktan SONRA uygulanır: stilize geçişi var olan malzemeyi
	# okuyup dönüştürüyor, yani önce malzemelerin doğmuş olması gerekiyor.
	# Bölge ortamı güneş açısına göre seçiliyor; ayarı da ona bağlıyoruz.
	_stil_ayar = "gun_batimi" if arena_index % 4 == 1 else "sehir"
	var _cevrilen := STYLIZE.apply_tree(self, _stil_ayar)
	print("[BiboBash] stilize yüzey: %d mesh (%s)" % [_cevrilen, _stil_ayar])

	var theme := String(arena_def.get("theme", ""))
	_spawn_player(WorldComposer.spawn_point(theme))
	_stilize_et(_player, "oyuncu")
	_camera.set_target(_player)
	_player.camera_kick.connect(_camera.shake)

	_mission = MissionSystem.new()
	add_child(_mission)
	var rows := _db.missions_for(String(arena_def.get("id", "")))
	if rows.size() > mission_index:
		_mission.start(rows[mission_index])
		var mrow: Dictionary = rows[mission_index]
		if mrow.has("name"):
			# ── KAZANILAN MADALYA GERİ OKUNUYOR ──────────────────────────
			#
			# `:269` her görev bitişinde `bm_<arena>_<görev>` anahtarına
			# madalyayı YAZIYORDU ve depoda bu anahtarı OKUYAN hiçbir satır
			# yoktu (ölçüldü 2026-11-08). Yani oyuncu altın aldıktan sonra
			# onu bir daha asla göremiyordu; kayıt büyüyor, karşılığı yok.
			# Deponun "ölü kayıt anahtarı" kusur sınıfı — night-hunt'ın 24
			# silahıyla aynı aile.
			#
			# Şablon zaten depoda: bibo-tumble `best_medal_%d` anahtarını
			# hem yazıyor hem DÖRT yerde okuyup rozet olarak gösteriyor.
			var _onceki := String(SaveBus.get_value(
				"bm_%d_%d" % [arena_index, mission_index], ""))
			var _rozet: String = MADALYA_ROZET.get(_onceki, "")
			_pending_banner = tr("BSH_MISSION") % [mission_index + 1, tr(String(mrow["name"]))] + _rozet + "\n" + tr(String(mrow.get("brief", "")))
		call_deferred("_apply_costume")
		_mission.origin = WorldComposer.district_pos(theme)
		var bp := _db.blueprint_for(theme)
		# YEDEK DE ÇEVRİLEBİLİR OLMALI. Bugün 19 blueprint'in hepsinde
		# `facade.label` var, yani bu yedek hiç çalışmıyor — ama çalıştığı gün
		# iç tema kimliğini ("game_alley") büyük harfle ekrana basardı ve
		# hiçbir denetim bunu görmezdi. Kimliği ekrana basmak yerine nötr bir
		# çevrilebilir etiket kullanılıyor.
		_mission.location_label = String(bp.get("facade", {}).get("label", tr("BÖLGE")))
		if theme == "corner_market":
			_mission.location_label = "BIBO MARKET"
		_player.downed.connect(_mission.on_player_downed)
		# İMZA AN: görev sonucu tüm ekranda hissedilir
		_mission.finished.connect(func(won: bool, medal: String) -> void:
			# STİL PUANI cüzdanı: hype skoru kalıcı birikime döner (kostüm kilitleri buradan).
			# Kazanınca tam, kaybedince İLERLEME ORANINCA — şov birikir ama
			# bedava değil.
			# ÇİFT SAYIM DÜZELTMESİ: jetonlar toplanır toplanmaz cüzdana yazılıyor
			# (`StylePickup._collect`), ama aynı puan hype skoruna da giriyor ve burada
			# ikinci kez ekleniyordu. `_hype.banked` o kısmı tutar; yalnız kalanı ekle.
			#
			# ── TESELLİ ÖDÜLÜ ARTIK İLERLEMEYLE ÖLÇEKLENİYOR ───────────────
			#
			# ÖLÇÜLEN KUSUR (2026-09-30, `tools/qa/denge_bb.py` sıfır-hipotezi):
			# eski satır `floori(_hype.score / 2.0)` idi — yani görevde SIFIR
			# ilerleme kaydeden bir oyuncu bile skorunun yarısını kozmetik
			# paraya çeviriyordu. Ölçüldü: 60 saniye boyunca yerinde durup
			# yumruk atan bot görevi **0/8** bırakıyor ama düzgün oynayanın
			# **%48'i kadar para** kazanıyordu. Kozmetik kilitleri oynamadan
			# açılabiliyordu; tekrarı da sınırsızdı.
			#
			# Adil ve asgari düzeltme: teselli, GERÇEKTEN YAPILAN İŞLE orantılı.
			# Yarıya kadar ilerleyen yarısının yarısını alır, hiç ilerlemeyen
			# hiçbir şey almaz. Kazanan tam alır — orası değişmedi.
			var oran: float = 0.0
			if _mission.target > 0:
				oran = clampf(float(_mission.progress) / float(_mission.target), 0.0, 1.0)
			var kazanc: int = _hype.score if won else floori(_hype.score * 0.5 * oran)
			_last_style_earn = maxi(0, kazanc - _hype.banked)
			if _last_style_earn > 0:
				SaveBus.set_value("bash_style_total",
					int(SaveBus.get_value("bash_style_total", 0)) + _last_style_earn)
			if won:
				_glow.pulse(Color("#FFD166"), 0.42, 1.6)
				SaveBus.set_value("bm_%d_%d" % [arena_index, mission_index], medal)
			else:
				_glow.pulse(Color("#FF5C6B"), 0.30, 1.0)
			get_tree().create_timer(1.1).timeout.connect(func() -> void:
				_show_results(won, medal)))
		SaveBus.set_value("bash_music_override",
			"res://assets/audio/music/bash_boss.ogg" if _mission.mission_type == "boss" else "")
		if _mission.mission_type == "boss":
			_spawn_boss(arena_def, _mission.target)
			_stilize_et(get_tree().get_first_node_in_group("boss"), "boss")
		if _mission.hazard_on:
			_spawn_hazard()
			for hz in get_tree().get_nodes_in_group("hazard"):
				_stilize_et(hz, "tehlike")

	_build_sky_life()
	_build_vignette()
	# HUD MENÜDE SUSAR — kardeş oyunların (dash, tumble) kuralı burada eksikti.
	# Kabuk menüsü katman 25'te, HUD ise katman 1'de: menü ÜSTÜNE çiziliyor ama
	# perde a=0.72 olduğu için HYPE sayacı, can kalpleri, joystick ve JUMP/PUNCH
	# tuşları menünün ARDINDA soluk soluk görünmeye devam ediyordu. Perde
	# MOUSE_FILTER_STOP olduğu için dokunma geçmiyor — kusur görsel, işlevsel değil.
	_hud = HUD_SCENE.instantiate()
	add_child(_hud)
	_hud.visible = false

	_shell.show_menu()
	_amb_set(["amb_crowd", "amb_city", "amb_shop", "amb_festival"][arena_index % 4], -16.0)
	print("[BiboBash] Blip Block — %d props, %d npcs | spawn '%s' | content: %s | mission '%s' target=%d" % [
		spawned.get("props", 0), spawned.get("npcs", 0), theme,
		_db.summary(), _mission.mission_type, _mission.target])
	# ── EFEKT GÖLGELENDİRİCİLERİNİ MENÜDE DERLET ──────────────────────────
	# Flaş/halka/parçacık malzemeleri ilk kullanımda derleniyor ve her
	# derleme kareyi ~75-130 ms donduruyor. Burada yapılınca oyuncu
	# oynarken görmüyor. (Künye: `FxLibrary.isit`.)
	# EN SONDA: sahne tam kurulmadan çağrılırsa geçici nesneler sahne
	# geçişlerine karışıyor — bibo-market'te ölçüldü ve test düştü.
	FX.isit(self, Vector3(0.0, -2.0, -6.0))

var _fps_t := 0.0

func _process(delta: float) -> void:
	for c in _sky_clouds:
		var cn: Node3D = c["node"]
		cn.position.x += float(c["spd"]) * delta
		if cn.position.x > 170.0:
			cn.position.x = -170.0
	if _blimp:
		_blimp_t += delta * 0.05
		_blimp.position = Vector3(cos(_blimp_t) * 70.0, 34.0, sin(_blimp_t) * 70.0)
		_blimp.rotation.y = -_blimp_t + PI * 0.5
	# device-FPS heartbeat — readable via `adb logcat -s godot` on mobile
	_fps_t += delta
	if _fps_t >= 2.0:
		_fps_t = 0.0
		print("[fps] %.0f" % Performance.get_monitor(Performance.TIME_FPS))

func _setup_input() -> void:
	_add_action("bb_left", KEY_A)
	_add_action("bb_right", KEY_D)
	_add_action("bb_forward", KEY_W)
	_add_action("bb_back", KEY_S)
	_add_action("bb_jump", KEY_SPACE)
	_add_action("bb_punch", KEY_J)

func _add_action(action: String, key: Key) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	InputMap.action_add_event(action, ev)

## BÖLGE KİMLİĞİ: 4 kampanya bölgesi = 4 ışık/gök/sis paleti.
## corner_market öğlen çarşısı · food_court altın-saat neonu ·
## apartment_lobby serin kapalı sabah · rooftop_party gece partisi.
const DISTRICT_ENV := [
	# ÖLÇÜLDÜ (tools/qa/look.py, inceleme kareleri): doygunluk 0.10 / hedef 0.28,
	# ufuk kesiği 0.54 / hedef <0.30. Yani sahne YIKANMIŞ GRİ ve gökyüzü zemine
	# bıçakla kesilmiş gibi oturuyordu. İki sebebi vardı:
	#  1) ORTAM IŞIĞI NÖTR GRİ ve GÜÇLÜ (#CDD2DC @0.50) iken GÜNEŞ ZAYIF (0.75).
	#     Nötr gri dolgu her yüzeyin rengini griye çeker; güneş zayıf olunca form
	#     da oluşmaz. Oyuncak-diorama görünümü tam tersini ister: GÜÇLÜ renkli
	#     güneş + ZAYIF gök mavisi dolgu.
	#  2) MASAÜSTÜNDE SİS NEREDEYSE YOK (0.0004) ve `fog_sky_affect = 0` idi;
	#     hava perspektifi olmayınca uzak binalar keskin durur, ufuk kesilir.
	{ "sun_rot": -55.0, "sun_e": 1.05, "sun": "#FFE9C4", "top": "#2E86D8", "hor": "#A8D6F5",
		"ghor": "#CFE0EC", "gbot": "#9FB2C2", "amb": "#8FB6E0", "amb_e": 0.26,
		"glow": 0.18, "bloom": 0.03, "fog": "#BCDCF5", "fogd_m": 0.0058, "fogd": 0.0026, "sat": 1.42 },
	{ "sun_rot": -13.0, "sun_e": 1.30, "sun": "#FF9C48", "top": "#5C3BC0", "hor": "#FF8C4E",
		"ghor": "#E89A62", "gbot": "#4E3E6E", "amb": "#8A6BB0", "amb_e": 0.24,
		"glow": 0.6, "bloom": 0.25, "fog": "#F09C62", "fogd_m": 0.0075, "fogd": 0.0032, "sat": 1.45 },
	{ "sun_rot": -42.0, "sun_e": 0.95, "sun": "#D6E6FF", "top": "#3C6EB2", "hor": "#B8D2E8",
		"ghor": "#A8BCCC", "gbot": "#7C8C9C", "amb": "#A0BCD8", "amb_e": 0.30,
		"glow": 0.18, "bloom": 0.06, "fog": "#B4CADE", "fogd_m": 0.0085, "fogd": 0.0034, "sat": 1.35 },
	{ "sun_rot": -25.0, "sun_e": 0.78, "sun": "#8E9CF0", "top": "#0E0A2A", "hor": "#4A2A88",
		"ghor": "#32264E", "gbot": "#120E28", "amb": "#4C3E80", "amb_e": 0.34,
		"glow": 0.9, "bloom": 0.3, "fog": "#402E70", "fogd_m": 0.008, "fogd": 0.0034, "sat": 1.50 },
]


func _build_environment() -> void:
	var dd: Dictionary = DISTRICT_ENV[arena_index % 4]
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(float(dd["sun_rot"]), -35.0, 0.0)
	sun.light_energy = float(dd["sun_e"])
	sun.light_color = Color(String(dd["sun"]))
	# GÖLGE MOBİLDE DE AÇIK.
	# Eskiden mobilde gölge tamamen kapalıydı ("çizim sayısı ikiye katlanıyor").
	# Sonuç: SEVKİYAT hedefinde hiçbir nesne zemine oturmuyor, herkes yüzüyordu —
	# oyuncak-diorama görünümünün tek en önemli ipucu eksikti. Kullanıcı kare
	# bütçesini önemsiz ilan ettiği için gölge geri açıldı; maliyeti mesafeyi
	# kısaltarak (55 m) ve tek bölmeli ortogonal kip ile sınırlıyoruz —
	# oyuncunun çevresindeki 55 m zaten kameranın gördüğü alan.
	sun.shadow_enabled = true
	if DeviceProfile.is_mobile():
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = 55.0
	else:
		sun.directional_shadow_max_distance = 130.0
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.4
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-30.0, 140.0, 0.0)
	fill.light_energy = 0.16
	fill.light_color = Color("#CFE6FF")
	add_child(fill)

	# ── KARŞI DOLGU DENENDİ VE GERİ ALINDI — ÖLÇÜLMÜŞ KÖTÜ TAKAS ───────────
	#
	# Gölgedeki DİKEY yüzler neredeyse hiç ışık almıyor (ışık çarpanı 0,07×;
	# yatay meydan aynı gölgede 0,52× alıyor çünkü gök ışığını tam görüyor).
	# Çözüm olarak -40°'den ikinci bir renkli yönlü dolgu (enerji 0,12,
	# gölgesiz) eklendi. ÖLÇÜLDÜ:
	#
	#   okunurluk : 43/65 → 41/64 başarısız · en düşük çarpan 0,07× → 0,10×
	#   ÇİZİM     : 458 → **740 çağrı** (+%62), üçgen 411 bin
	#
	# GL Compatibility'de ilk ışıktan sonraki her ışık NESNE BAŞINA ek geçiş
	# demek; 280 çizim çağrısı karşılığında 2 figür kazanmak kötü bir takas.
	# Bütçe zaten 200'de ve bu oyun 458'le çoktan aşıyordu.
	#
	# Sıradaki denenecek yol ışık EKLEMEK değil: ya prop'ların dikey yüzlerine
	# kenar ışığı (malzeme düzeyinde, çizim bedeli yok) ya da gölge yumuşaklığı.

	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var proc := ProceduralSkyMaterial.new()
	proc.sky_top_color = Color(String(dd["top"]))
	proc.sky_horizon_color = Color(String(dd["hor"]))
	proc.ground_horizon_color = Color(String(dd["ghor"]))
	proc.ground_bottom_color = Color(String(dd["gbot"]))
	sky.sky_material = proc
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(String(dd["amb"]))
	env.ambient_light_energy = float(dd["amb_e"])
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	# POZLAMA KISILDI: palet doygunlaşınca ışığı da yükseltmiştim ve açık yüzeyler
	# beyaza patladı (inceleme karesinde meydan muz sarısı çıktı). Doğru denge:
	# DOYGUN ORTA DEĞERLİ malzeme + ÖLÇÜLÜ pozlama. Yüksek ışık doygunluğu yer.
	# POZLAMA TARAMAYLA KALİBRE EDİLDİ (tools/qa/look.py, 5 kombinasyon ölçüldü):
	#   0.76 → patlama %46 · doygunluk 0.31   (açık yüzeyler beyaza yapışıyor)
	#   0.60 → patlama %4.6 · doygunluk 0.37
	#   0.48 → patlama %0.5 · doygunluk 0.42 · gölge oranı 0.113  ← hedeflerin hepsi ✓
	# 0.50 seçildi: patlama güvenli bölgede, kare fazla kararmıyor.
	# ── POZLAMA 0,50 → 1,00: GÜNDÜZ SAHNESİ GÜNDÜZ GİBİ OKUNSUN ───────────
	# Filmik eğride 0,50 pozlama sahneyi çamura çeviriyordu: çimen gri-yeşil,
	# meydan kahve-gri, dükkân arka plandan ayrılmıyordu. Üç değer yan yana
	# çekilip GÖZLE bakıldı (0,50 / 0,75 / 1,00); 1,00'de çimen yeşil, meydan
	# sıcak, dükkân öne çıkıyor. Ölçüm değil göz karar verdi — bu sahnenin
	# nasıl GÖRÜNDÜĞÜ hakkında doğru hakem o.
	env.tonemap_exposure = 0.75
	# QA kalibrasyon kancası: pozlama/güneş taraması ortam değişkeniyle sürülür.
	# Değişken yoksa yukarıdaki üretim değerleri geçerlidir.
	if (OS.get_environment("QA_EXPO") if OS.is_debug_build() else "") != "":
		env.tonemap_exposure = float((OS.get_environment("QA_EXPO") if OS.is_debug_build() else ""))
	if (OS.get_environment("QA_SUN") if OS.is_debug_build() else "") != "":
		sun.light_energy = float((OS.get_environment("QA_SUN") if OS.is_debug_build() else ""))
	env.glow_enabled = true
	env.glow_intensity = float(dd["glow"])
	env.glow_bloom = float(dd["bloom"])
	env.fog_enabled = true
	env.fog_light_color = Color(String(dd["fog"]))
	# mobile: yoğun sis derinlik satar VE kısa far-plane'i gizler
	env.fog_density = float(dd["fogd_m"]) if DeviceProfile.is_mobile() else float(dd["fogd"])
	# GÖKYÜZÜ SİSTEN ETKİLENİR: 0.0 iken gök ile zemin arasında keskin bir çizgi
	# kalıyordu (ölçülen ufuk sıçraması 0.54). Sis göğe de işleyince ufuk erir.
	env.fog_sky_affect = 0.55
	# HAVA PERSPEKTİFİ 0.35 → 0.72.
	#
	# `derinlik` göstergesi 0.035 ölçüldü (eşik 0.10): uzak düzlem ile yakın
	# düzlem arasında ne parlaklık ne doygunluk farkı vardı — sahne kartondan
	# kesilmiş gibi düz duruyordu. Tepeden bakan kamerada bu daha da zor, çünkü
	# ekranın dikey ekseni derinliğe sıkışmış biçimde karşılık gelir.
	#
	# SİS YOĞUNLUĞUNA DOKUNULMADI, BİLEREK: yoğunluğu artırmak TÜM kareyi
	# yıkar ve daha önce night-hunt'ta tam olarak bu hata yapılmıştı. Bu ayar
	# ise yalnız UZAKTAKİ yüzeyleri sis rengine çeker; yakın plan etkilenmez.
	env.fog_aerial_perspective = 0.72
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.10
	env.adjustment_saturation = float(dd["sat"])
	ArtDirector.grade(env, env.tonemap_exposure)
	we.environment = env
	add_child(we)

func _build_world_ground() -> void:
	var W := WorldComposer.SIZE
	# GRASS base — the pro casual-town ground language (Crossy-Road school):
	# saturated green base, dark asphalt roads, warm paver plazas.
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(W, 1.0, W)
	col.shape = box
	col.position = Vector3(0.0, -0.5, 0.0)
	body.add_child(col)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(W, 1.0, W)
	mi.mesh = bm
	mi.position = Vector3(0.0, -0.5, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # zemin kendine gölge atmasın
	mi.set_surface_override_material(0, _grass_material(W))
	body.add_child(mi)
	add_child(body)

	# central plaza (warm paver checker)
	var plaza := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30.0, 30.0)
	plaza.mesh = pm
	plaza.position = Vector3(0.0, 0.03, 0.0)
	plaza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plaza.set_surface_override_material(0, _plaza_material(30.0, 30.0))
	add_child(plaza)
	_dress_plaza()

## Çim malzemesi — TEK DÜZE ASİT YEŞİLİ yüzeydi.
##
## Kuş bakışı incelemede meydanın dışındaki her yer tek bir düz `#5FA53E` levhaydı:
## 200 m × 200 m boyunca hiçbir ton değişimi yok, ışık da düz olduğu için yüzey
## tamamen ölü görünüyordu. Gerçek çimde ton oynar. Burada Simplex gürültüsüyle üç
## yeşil arasında yumuşak geçiş üretilir — maliyeti tek bir 128 px doku.
func _grass_material(world: float) -> StandardMaterial3D:
	const PX := 128
	var noise := FastNoiseLite.new()
	noise.seed = 20260728          # desen sabit: görsel regresyon testi kararlı kalsın
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.028
	var dark := Color("#4E8C34")
	var mid := Color("#5C9C3E")
	var light := Color("#6BAE4A")
	var img := Image.create_empty(PX, PX, false, Image.FORMAT_RGB8)
	for y in PX:
		for x in PX:
			var n: float = noise.get_noise_2d(float(x), float(y)) * 0.5 + 0.5
			var c: Color = dark.lerp(mid, n * 2.0) if n < 0.5 else mid.lerp(light, (n - 0.5) * 2.0)
			img.set_pixel(x, y, c)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.uv1_scale = Vector3(world / 26.0, world / 26.0, 1.0)   # ~26 m'de bir tekrar
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.roughness = 0.98
	# ── DEĞER BANDI (2026-09-29) ──────────────────────────────────────────
	# Okunurluk ölçümü: bibo-bash'in 64 figürünün 63'ü 3:1 eşiğinin altında.
	# Ölçüm karesinden örneklendi — çim 0,703, meydan 0,776, kahraman kasa
	# 0,865. Zemin kahraman kadar parlak olunca ayrım yalnız renkte kalıyor.
	# ZEMİN bandı (0,06-0,18) çevre yüzeyi içindir; oyun alanı değil, o
	# yüzden üst uca yakın (t=0,8) alınıyor: koyulaşır ama gece olmaz.
	VS.apply(mat, VS.Band.ZEMIN, 0.8)
	return mat

## Meydan dekoru — 30 m × 30 m boş döşeme kareyi domine ediyordu.
##
## Sorun sadece renk değildi: meydan TAMAMEN BOŞTU. İnceleme karesinde ekranın alt
## üçte ikisi tek düze sarı bir zemindi ve göz tutunacak hiçbir şey bulamıyordu.
## Gerçek meydanlar katmanlıdır: merkezde bir odak (çeşme), etrafında halka bandı,
## kenarda çevre bandı, köşelerde ağaç/lamba/oturak. Bu işlev o katmanları kurar.
func _dress_plaza() -> void:
	# ÇEŞME HALKASI — çeşmeye tasarlanmış bir taban verir, odak noktasını çerçeveler
	_plaza_band(6.4, 7.6, Color("#A8834E"))
	# ÇEVRE BANDI — meydanın nerede bitip çimin nerede başladığını gözle belli eder
	_plaza_band(13.4, 14.6, Color("#A8834E"))

	var deco: Array = []
	for path in ["res://assets/models/props/lampRoundFloor.glb",
			"res://assets/models/nature/tree_fat.glb",
			"res://assets/models/props/planter.glb",
			"res://assets/models/props/bench.glb"]:
		if ResourceLoader.exists(path):
			deco.append(path)
	if deco.is_empty():
		return
	var holder := Node3D.new()
	holder.name = "PlazaDeco"
	add_child(holder)
	# sekiz yönde simetrik yerleşim — meydan tasarlanmış görünür, rastgele değil
	var ring := [Vector2(10.5, 10.5), Vector2(-10.5, 10.5), Vector2(10.5, -10.5),
		Vector2(-10.5, -10.5), Vector2(0.0, 12.2), Vector2(0.0, -12.2),
		Vector2(12.2, 0.0), Vector2(-12.2, 0.0)]
	for i in ring.size():
		var path: String = deco[i % deco.size()]
		var n: Node3D = load(path).instantiate()
		n.scale = Vector3(2.2, 2.2, 2.2) if path.contains("tree") else Vector3(1.8, 1.8, 1.8)
		n.position = Vector3(ring[i].x, 0.05, ring[i].y)
		n.rotation.y = atan2(-ring[i].x, -ring[i].y)   # hepsi merkeze baksın
		holder.add_child(n)
		_zemin_bandi(n)
	LodUtil.cull(holder, 90.0)


## ── İÇE AKTARILAN SÜS BANDA SOKULMADAN SAHNEYE GİRİYORDU ─────────────────
##
## ÖLÇÜLEN KUSUR (2026-10-09): bibo-bash'in görünür 5391 yüzeyinin **3019'u
## (%56) bandsız beyazdı** (V>0,85, dokusuz) — `PlazaDeco` lambaları,
## ağaçları, bankları ve ilçe geometrisi. Figürlerin ARDINDA hangi yüzeyin
## durduğu tek tek çıkarıldı ve listenin tamamı V 0,91–1,00 / parlaklık
## 0,50–1,00 çıktı. Yani kontrast kuyruğunun sebebi figürler değil:
## ZEMİN OLARAK OKUNAN YÜZEYLER NEREDEYSE BEYAZDI.
##
## Çevre süsü ZEMİN bandına girer (`world_composer` ilçe yüzeyleriyle aynı
## değer, t=0,9). Ton korunur — `VS.apply` değeri taşır, rengi değil.
func _zemin_bandi(kok: Node) -> void:
	for mi in kok.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for yi in maxi(1, m.get_surface_override_material_count()):
			var mat = m.get_active_material(yi)
			if mat is StandardMaterial3D:
				var d := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				VS.apply(d, VS.Band.ZEMIN, 0.9)
				m.set_surface_override_material(yi, d)

## Meydan zemininde düz bir renk HALKASI.
##
## İLK DENEMEDE SİLİNDİR KULLANDIM VE MEYDANI TAMAMEN KAPATTIM: `CylinderMesh` DOLU
## bir disktir, halka değil. 14.6 m yarıçaplı disk 30 m'lik meydanın ortasındaki her
## şeyi örttü; taş döşeme dokusu ve derzleri kayboldu, ekran tek düze turuncu oldu.
## Halka gerçekten halka olmalı — aşağıda iki yarıçap arasında şerit üretilir.
func _plaza_band(r_in: float, r_out: float, col: Color) -> void:
	const SEG := 56
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in SEG:
		var a0: float = TAU * float(i) / float(SEG)
		var a1: float = TAU * float(i + 1) / float(SEG)
		var i0 := Vector3(cos(a0) * r_in, 0.0, sin(a0) * r_in)
		var i1 := Vector3(cos(a1) * r_in, 0.0, sin(a1) * r_in)
		var o0 := Vector3(cos(a0) * r_out, 0.0, sin(a0) * r_out)
		var o1 := Vector3(cos(a1) * r_out, 0.0, sin(a1) * r_out)
		for v in [i0, o0, o1, i0, o1, i1]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.position = Vector3(0.0, 0.045, 0.0)   # meydan 0.03 → z-kavgası yok
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.95
	mi.set_surface_override_material(0, mat)
	add_child(mi)

## Meydan döşemesi — 2 m'lik taş plakalar, derzli ve hafif ton oynamalı.
##
## ESKİSİ DAMA TAHTASIYDI: iki ton (#B99A66/#A98A56) 1 m'lik karelerde şaşırtmalı
## diziliyordu. İnceleme karesinde 30 m'lik meydan dev bir SARI SATRANÇ TAHTASI gibi
## çıktı ve kareyi domine etti — mutfak zemini görünümü. Gerçek meydanlarda desen
## şaşırtmalı değildir: aynı boy plakalar, aralarında koyu derz, plakalar arasında
## fark edilir edilmez ton oynaması. Aşağıdaki üretim bunu yapar.
func _plaza_material(w: float, d: float) -> StandardMaterial3D:
	const PX := 128
	const TILE := 32          # 4×4 plaka; uv1 8 m'ye ayarlanınca plaka kenarı 2 m
	var img := Image.create_empty(PX, PX, false, Image.FORMAT_RGB8)
	var tones := [Color("#C9A470"), Color("#C49E69"), Color("#CEAA77"), Color("#BE9761")]
	var joint := Color("#9A784A")
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260728        # desen her açılışta aynı olsun (görsel regresyon testi)
	for ty in 4:
		for tx in 4:
			img.fill_rect(Rect2i(tx * TILE, ty * TILE, TILE, TILE),
				tones[rng.randi() % tones.size()])
	for i in PX:
		for k in 4:
			img.set_pixel(i, k * TILE, joint)
			img.set_pixel(k * TILE, i, joint)
	var tex := ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.uv1_scale = Vector3(w / 8.0, d / 8.0, 1.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.roughness = 0.95
	# KABARTMA DENENDİ VE GERİ ALINDI (2026-08-02).
	#
	# Meydana `SURFACE.apply(mat, "granit", 6.0)` + normal 0.30 eklendi; dash'te
	# asfaltta işe yaramıştı. Burada EKRANDA HİÇBİR FARK YARATMADI: kamera 14.7 m
	# uzakta ve −42° tepeden bakıyor, bu mesafede normal haritası okunmuyor.
	# dash'te kamera 7 m ve neredeyse yatay — fark oradan geliyor.
	#
	# ÖNEMLİ DÜZELTME: ilk değerlendirmede kabartmanın `detay_egimi` ve `derinlik`
	# göstergelerini düşürdüğü yazılmıştı. YANLIŞTI. Geri alındıktan SONRA aynı
	# sayılar ölçüldü (derinlik 0.000–0.011, detay_egimi kareye göre 1.03–1.23),
	# yani o dalgalanma KARE DEĞİŞKENLİĞİ. Kabartma yalnızca görünmez olduğu
	# için kaldırıldı — görünmeyen maliyet taşınmaz.
	#
	# DERS: bir çözümün başka bir oyunda işe yaraması onu taşınabilir yapmaz;
	# normal haritasının görünürlüğü KAMERA MESAFESİNE VE AÇISINA bağlıdır.
	# İKİNCİ DERS: tek kareye bakıp "şu değişiklik şu göstergeyi bozdu" demek
	# hatalı nedensellik üretir. Önce/sonra ölçümü AYNI kare kümesinde yapılmalı.
	return mat

## Sky life: drifting clouds + a slow toy blimp — the diorama breathes.
func _build_sky_life() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 10:
		var cl := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0
		sm.height = 2.0
		sm.radial_segments = 10
		sm.rings = 5
		cl.mesh = sm
		cl.scale = Vector3(rng.randf_range(6.0, 12.0), rng.randf_range(1.2, 2.0), rng.randf_range(3.5, 5.0))
		cl.position = Vector3(rng.randf_range(-160.0, 160.0), rng.randf_range(26.0, 40.0), rng.randf_range(-160.0, 160.0))
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color(1.0, 1.0, 1.0, 0.9)
		cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cl.set_surface_override_material(0, cmat)
		cl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cl)
		_sky_clouds.append({"node": cl, "spd": rng.randf_range(0.6, 1.6)})
	# the Blip City blimp: coral envelope + tiny gondola, circling downtown
	_blimp = Node3D.new()
	add_child(_blimp)
	var env2 := MeshInstance3D.new()
	var em := CapsuleMesh.new()
	em.radius = 2.2
	em.height = 11.0
	env2.mesh = em
	env2.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	var emat := StandardMaterial3D.new()
	emat.albedo_color = Color("#FF6B57")
	emat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	env2.set_surface_override_material(0, emat)
	env2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blimp.add_child(env2)
	var fin := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(2.4, 1.6, 0.2)
	fin.mesh = fm
	fin.position = Vector3(-5.2, 0.6, 0.0)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color("#F5F7FC")
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fin.set_surface_override_material(0, fmat)
	fin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blimp.add_child(fin)
	var gon := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(2.0, 0.8, 1.0)
	gon.mesh = gm
	gon.position = Vector3(0.0, -2.6, 0.0)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color("#7A5230")
	gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gon.set_surface_override_material(0, gmat)
	gon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blimp.add_child(gon)
	_blimp.position = Vector3(60.0, 34.0, 0.0)

func _build_vignette() -> void:
	var vig_layer := CanvasLayer.new()
	vig_layer.layer = 0
	add_child(vig_layer)
	var vig := ColorRect.new()
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vsh := Shader.new()
	vsh.code = """
shader_type canvas_item;
void fragment() {
	float d = distance(UV, vec2(0.5, 0.47));
	COLOR = vec4(0.05, 0.05, 0.10, smoothstep(0.55, 0.98, d) * 0.30);
}
"""
	var vmat := ShaderMaterial.new()
	vmat.shader = vsh
	vig.material = vmat
	vig_layer.add_child(vig)

## Kuşanılan kostümün pasifini oyuncuya işle (bash_costume SaveBus'ta).
func _apply_costume() -> void:
	var cid := String(SaveBus.get_value("bash_costume", "bibo_classic"))
	var perk := ""
	var pname := ""
	var tint := ""
	for c in _db.costumes:
		if String(c.get("id", "")) == cid:
			perk = String(c.get("perk", "none"))
			pname = String(c.get("perk_name", ""))
			tint = String(c.get("tint_hex", ""))
			break
	# kostümün görsel yüzü: gövde tint'i rig'e işle (classic = zaten varsayılan turuncu)
	# ⚠ RIG DÜĞÜM ADIYLA ARANMAZ — "BiboRig" DİYE BİR DÜĞÜM YOK.
	#
	# Eski satır `_player.find_child("BiboRig", true, false)` idi. O adı
	# yalnız `BiboRig.attach()` veriyor (`bibo_rig.gd:48`), ama oyuncu
	# `USE_HUMAN := true` yüzünden `HumanRig.attach()` ile kuruluyor ve
	# `HumanRig.attach()` düğüme HİÇ ad yazmıyor. Yani arama HER ZAMAN null
	# dönüyordu ve bir satır altındaki `if prig and ...` koruması bunu
	# sessizce yutuyordu: **104 kostümün 104'ünde de gövde rengi hiç
	# işlenmedi.** Mağaza önizlemesi 104 ayrı renk gösteriyor, karakter her
	# kostümde aynı görünüyordu (`umuty-dizge-rol-yedegi`).
	#
	# Rig'e artık sahibinden erişiliyor; ad uydurmak yerine REFERANS almak.
	if tint != "" and cid != "bibo_classic" and _player:
		var prig = _player.get("_rig")
		if prig != null and prig.has_method("set_body_tint"):
			prig.set_body_tint(Color(tint))
	if perk == "combo":
		var hy := get_tree().get_first_node_in_group("hype")
		if hy:
			hy.combo_window = 3.0
	elif perk != "" and perk != "none" and _player and _player.has_method("apply_perk"):
		_player.apply_perk(perk)
	if pname != "":
		_banner(tr("BSH_COSTUME") % tr(pname), 2.0)

## Görev giriş kartı: başlık + brief, metne göre boyutlanan kompakt kart.
##
## İKİ HATA BURADA DÜZELDİ:
## 1) Sabit 198 px yükseklikli plaka ekranın dörtte birini karartıyor, oyun alanını
##    kapatıyordu (inceleme karesinde görüldü).
## 2) İlk düzeltme denemesinde `lb.reset_size()` + `get_minimum_size()` kullandım;
##    etiket henüz çapa genişliğini almadığı için genişlik SIFIRA çöktü ve `autowrap`
##    metni HARF HARF alt alta sardı ("G / Ö / R / E / V"). Yani düzen turuna bağlı
##    ölçüm bu bağlamda güvenilmez.
## ÇÖZÜM: yükseklik doğrudan FONT METRİĞİNDEN hesaplanır (`get_multiline_string_size`).
## Düzen turuna, çapaya, ağaç durumuna bağlı değil — çağrıldığı anda kesin sonuç verir.
## ── ÖLÇÜM KANCASI: AÇIK AFİŞLERİ KAPAT ─────────────────────────────────────
##
## ÖLÇÜLEN KUSUR (2026-10-01): `docs/qa/baselines/bibo-bash__main.png`, yani bu
## oyunun GÖRSEL REGRESYON REFERANSI, oyunu değil **görev açılış afişini**
## yakalıyordu. `shoot.gd` 90 kare bekliyor, afiş 3 saniye duruyor: referans
## kare ekranın üçte birini kaplayan bir metin kartıydı.
##
## Bedeli iki katlı: (1) görsel kapı oyunu değil afişi gözetliyordu; (2) cila
## ölçümü de bozuluyordu — `polish.py` aynı karede `detay_egimi` 0,684 diyordu,
## afişsiz karede 0,923. Yani "dikkat merkeze gitmiyor" teşhisim afişin
## kendisinden geliyordu.
##
## Beklemeyi uzatmak çözüm DEĞİL: bu sahnede 329 NPC'li fizik koşuyor, uzun
## bekleme belirlenimsizlik getirir ve regresyon eşiği anlamsızlaşır. Doğru
## çözüm depodaki mevcut sözleşme: `shoot.gd` ağaçtaki TÜM `qa_dismiss()`
## yöntemlerini çağırıyor (bibo-tumble bunu zaten uyguluyordu, bu oyun değil).
## ★ İLK SÜRÜM `call_group("afis", "queue_free")` KULLANIYORDU VE `grup_cagrisi.gd`
##   TESTİ ONU DÜŞÜRDÜ — haklı olarak. Afiş GEÇİCİ bir düğüm: kurulur, 3 saniye
##   sonra kendini siler. Testin baktığı anda grup BOŞTU, yani çağrı sessizce
##   hiçbir şey yapmayan bir yoldu — bu depoda avladığım kusur sınıfının ta
##   kendisi. Geçici düğümler için grup yanlış araç; doğrudan referans tutulur.
func qa_dismiss() -> void:
	_qa_afis_sus = true
	if _afis_kat != null and is_instance_valid(_afis_kat):
		_afis_kat.queue_free()
	_afis_kat = null


func _banner(text: String, secs := 2.6) -> void:
	if _qa_afis_sus:
		return
	var lay := CanvasLayer.new()
	lay.layer = 15
	add_child(lay)
	_afis_kat = lay

	var parts := text.split("\n", false)
	var title: String = parts[0] if parts.size() > 0 else text
	var brief := ""
	if parts.size() > 1:
		brief = "\n".join(parts.slice(1))

	# ── YÜZ: UYGULAMA TEMADAN, ÖLÇÜM BURADAN ──────────────────────────
	# `assets/tema.tres` `default_font` olarak aynı Bangers'ı veriyor, bu
	# yüzden her satıra `add_theme_font_override` yazmak gereksizdi ve
	# kaldırıldı (`_banner_line`in `font` parametresi de — iki çağıran da
	# aynı yüzü geçiyordu).
	#
	# ⚠ AMA DEĞİŞKEN SİLİNEMEZ: aşağıda kart yüksekliği
	# `font.get_multiline_string_size(...)` ile ÖLÇÜLÜYOR. İlk denemede
	# değişkeni de kaldırdım ve sekiz oyundan biri açılmaz oldu
	# ("Identifier \"font\" not declared", satır 854/858). Ölçüm, çizimle
	# aynı yüzü kullanmak zorunda; tema hangi yüzü veriyorsa o.
	var font: Font = ThemeDB.fallback_font
	if ResourceLoader.exists("res://assets/fonts/bangers/Bangers-Regular.ttf"):
		font = load("res://assets/fonts/bangers/Bangers-Regular.ttf")
	var vw: float = get_viewport().get_visible_rect().size.x
	const SIDE := 44.0        # kartın ekran kenarından boşluğu
	const PAD := 22.0         # kart içi yatay boşluk
	const T_SIZE := 46
	const B_SIZE := 30
	# SOL SÜTUN KORUNUR: HUD'ın sol kolonunda HYPE (y=22), KOMBO (74), HP (118)
	# ve TOPLAMA (162) okumaları var. Afiş TOP=112'den başlayıp tam genişlikte
	# çizilince HP GÖSTERGESİNİ ÖRTÜYORDU (ekran görüntüsüyle yakalandı: "H♥♥♥"
	# afişin altında kalmış). Afişin sol kenarı sütunun sağına çekilir; dar
	# ekranda sütun oransal olarak daralacağı için ölçü viewport'a bağlanır.
	var left: float = maxf(SIDE, minf(300.0, vw * 0.26))
	var textw: float = vw - left - SIDE - PAD * 2.0
	var t_h: float = font.get_multiline_string_size(
		title, HORIZONTAL_ALIGNMENT_CENTER, textw, T_SIZE).y
	var b_h := 0.0
	if brief != "":
		b_h = font.get_multiline_string_size(
			brief, HORIZONTAL_ALIGNMENT_CENTER, textw, B_SIZE).y + 8.0
	var card_h: float = 18.0 + t_h + b_h + 18.0
	const TOP := 112.0

	# ARKA PLAKA — banner parlak sarı yazıyla AÇIK YEŞİL/BEYAZ dünyanın üstünde duruyor ve
	# ayrışmıyordu. Plaka okunurluğu arkada ne olursa olsun garanti eder; ama artık yalnızca
	# METNİN KAPLADIĞI kadar yer kaplar, sahneyi karartmaz.
	var plate := Panel.new()
	plate.set_anchors_preset(Control.PRESET_TOP_WIDE)
	plate.offset_left = left
	plate.offset_right = -SIDE
	plate.offset_top = TOP
	plate.offset_bottom = TOP + card_h
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# KİT DİLİ — TON "card", "plate" DEĞİL. Adı plaka ama plate tonu
	# `kalinlik = 0` yapar ve #FFD166 çerçeve TAMAMEN KAYBOLUR; o çerçeve
	# afişin kimliği. Kenar 3 → 2 px inceliyor: kit dilbilgisinde 3 px
	# YALNIZ seçili öğenin işaretidir ve afiş seçili bir şey değil.
	plate.add_theme_stylebox_override(
		"panel", UiKit.panel_style(Color(0.05, 0.04, 0.09, 0.80), "card",
								   Color("#FFD166")))
	lay.add_child(plate)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_TOP_WIDE)
	box.offset_left = SIDE + PAD
	box.offset_right = -(SIDE + PAD)
	box.offset_top = TOP + 18.0
	box.offset_bottom = TOP + card_h - 18.0
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lay.add_child(box)

	box.add_child(_banner_line(title, T_SIZE, Color("#FFD166")))
	if brief != "":
		box.add_child(_banner_line(brief, B_SIZE, Color("#EAF0FF")))

	var tw := box.create_tween()
	tw.tween_interval(secs)
	tw.tween_property(box, "modulate:a", 0.0, Hareket.sure("solma")) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
	plate.create_tween().tween_property(plate, "modulate:a", 0.0, Hareket.sure("solma")).set_delay(secs) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
	tw.tween_callback(lay.queue_free)

## Banner satırı. BANGERS SIKIŞIK BİR FIRÇA YAZI TİPİ: kalın kontur harfleri birbirine
## yapıştırıyordu, bu yüzden kontur ince (3 px) tutulur.
func _banner_line(txt: String, size: int, col: Color) -> Label:
	var lb := Label.new()
	lb.text = txt
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb.add_theme_font_size_override("font_size", size)
	lb.add_theme_color_override("font_color", col)
	lb.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.10, 0.95))
	lb.add_theme_constant_override("outline_size", 3)
	return lb

## ── DOĞUM NOKTASI TEMİZ OLMALI ─────────────────────────────────────────
##
## OYNARKEN GÖRÜLDÜ (2026-10-14, sahibi kareyi gösterdi): oyuncu bir prop'un
## İÇİNDE duruyordu — bacakları nesnenin içine giriyor, seçim halkası yarı
## gömülü, arkadan ikinci bir kutu kesiyordu. Bir insanın iki saniyede
## gördüğü, hiçbir kapının göremediği cinsten bir kusur: kapılar tek kare
## ölçüyor ve "iç içe geçme" bir ölçüt değil.
##
## Hangi yerleştirmenin koyduğunu aramak yerine kendiliğinden doğru olan
## çözüm: oyuncu doğduktan SONRA çevresindeki yarıçapı boşalt. Hangi kod
## koyarsa koysun — saçılma halkası, taslak, elle yazılmış sahne — sonuç
## aynı: oyuncunun etrafı açık.
##
## 2,2 m seçildi: yumruk menzili 2,2 m (bkz. saçılma halkası künyesi), yani
## oyuncunun İLK hamlesi hâlâ bir şeye ulaşır; yalnız ÜSTÜNDE duran nesne
## kalkar.
const DOGUM_TEMIZ_YARICAP := 2.2


func _dogum_cevresini_temizle(merkez: Vector3) -> int:
	var silinen := 0
	for n in get_children():
		var g := n as Node3D
		if g == null or g == _player:
			continue
		for c in g.find_children("*", "RigidBody3D", true, false):
			var b := c as RigidBody3D
			if b == null or not is_instance_valid(b):
				continue
			var d := Vector2(b.global_position.x - merkez.x,
							 b.global_position.z - merkez.z).length()
			if d < DOGUM_TEMIZ_YARICAP:
				b.queue_free()
				silinen += 1
	return silinen


func _spawn_player(pos: Vector3) -> void:
	_player = PLAYER_SCENE.instantiate()
	_player.position = pos + Vector3(0.0, 2.0, 0.0)
	add_child(_player)
	var acilan := _dogum_cevresini_temizle(pos)
	if acilan > 0:
		print("[BiboBash] doğum noktası açıldı — %d prop kaldırıldı" % acilan)
	# face the district the mission takes place at
	if pos.length() > 1.0:
		_player.look_at(Vector3(pos.x * 2.0, _player.position.y, pos.z * 2.0), Vector3.UP)

## GÖREV SONU PANELİ — kampanya döngüsünün kalbi: TEKRAR ya da SIRADAKİ.
## ⚠ İKİNCİ QA KANCASI — MADALYA/SONUÇ EKRANININ TABANI YOKTU.
##
## Oyunun öteki kancası `game_shell.gd` içinde (ayarlar · duraklat · künye);
## sonuç paneli BURADA kuruluyor ve kabuk ona erişemiyor. Depoda bu panel
## için elle yazılmış bir taşma testi VAR (`tests/sonuc_panel_tasma.gd`)
## ama GÖRSEL referansı yoktu — yani yükseklik/yerleşim bir gün bozulsa
## hiçbir kapı görmezdi.
##
## `won=true` ve sabit madalya: sonuç oyundan gelirse taban her koşuda
## değişir (`umuty-zamana-bagli-referans`).
func qa_ekran(ad: String) -> bool:
	if ad != "bitis":
		return false
	_qa_afis_sus = true          # afiş kareyi kirletmesin
	_show_results(true, "gold")
	return true


func _show_results(won: bool, medal: String) -> void:
	# REKLAM: YALNIZ KAYIPTA. Kazanma anına bilerek bağlanmadı — kullanıcı
	# "sadece kaybedince" dedi ve zafer anını reklamla kesmek en kötü yerleşimdir.
	if not won:
		if _ads == null:
			_ads = AD_BUS.new()
			add_child(_ads)
		_ads.kayip_oldu(self)
	# ⚠ AYNI KUSUR (bkz. `_apply_costume`): ad aramasıyla null dönüyordu,
	# üstelik `as BiboRig` dönüşümü de yanlış — oyuncunun rig'i `HumanRig`
	# ve ikisinin ortak taban sınıfı YOK. Maç sonu duruşu hiç kurulmuyordu:
	# kazanınca dans, kaybedince üzgün poz verilmesi gerekirken karakter
	# son hâlinde (koş/boşta) kalıyordu — oyunun kazanç/kayıp anı
	# animasyonsuz geçiyordu.
	var prig = _player.get("_rig") if _player else null
	if prig != null and prig.has_method("force_state"):
		prig.force_state("cheer_dance" if won else "sad")
	# ── VOKAL: ÖLÜ YOLDU (2026-10-23) ──────────────────────────────────────
	# `_vox_play()` bu dosyada tanımlıydı, 13 vokal dosyası paketlenmişti ve
	# HİÇBİR YERDEN ÇAĞRILMIYORDU — bibo-bash'in Vox bus'ı kalıcı olarak
	# boştu. Diğer üç bibo oyununun üçü de aynı kancayı taşıyor (dash
	# hit/cheer, tumble sad/cheer, market curious/cheer); yalnız bash'te
	# unutulmuş. Rig zaten burada "cheer_dance"/"sad"a geçiyor, yani sesin
	# yeri tam olarak burası: aynı anın görsel ve işitsel yarısı.
	_vox_play("cheer" if won else "sad")
	if _results:
		return
	_results = CanvasLayer.new()
	_results.layer = 20
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.06, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_results.add_child(dim)
	var vp := get_viewport().get_visible_rect().size
	var panel := Panel.new()
	# YÜKSEKLİK 330 → 360: tur karnesi satırı eklenince düğmeler 28 px aşağı
	# kaydı ve son düğme 326'da bitiyordu — panelin dibine 4 px kalıyordu.
	# Dar pay, farklı yazı tipi ölçeğinde taşma demektir.
	panel.size = Vector2(560, 360)
	panel.position = (vp - panel.size) * 0.5
	# KİT DİLİ. Kenar RENGİ burada sonucun kendisidir (kazandı/kaybetti),
	# bu yüzden koşul aynen korunuyor — taşınan şey yalnız biçim.
	panel.add_theme_stylebox_override(
		"panel", UiKit.panel_style(Color(0.10, 0.08, 0.16, 0.97), "panel",
								   Color("#FFD166") if won else Color("#FF5C6B")))
	_results.add_child(panel)
	var medal_tag: String = MADALYA_ROZET.get(medal, "")
	_res_label(panel, (tr("BSH_DONE") % medal_tag) if won else tr("SÜRE DOLDU"), Vector2(0, 30), 44,
		Color("#FFE07A") if won else Color("#FF8A93"))
	_res_label(panel, tr("BSH_LOC") % [arena_index + 1, mission_index + 1], Vector2(0, 96), 24, Color("#CFC4E8"))
	if _last_style_earn > 0:
		_res_label(panel, tr("BSH_STYLE_EARN") % [_last_style_earn,
			int(SaveBus.get_value("bash_style_total", 0))], Vector2(0, 124), 20, Color("#FFD166"))
	# ── TUR KARNESİ: OYUNCU NE YAPTIĞINI GÖRSÜN ────────────────────────────
	#
	# Sonuç paneli yalnız başlık, konum ve kazanılan stili gösteriyordu —
	# oyuncunun O TURDA NE YAPTIĞINA dair tek satır yoktu. Bir yıkım oyununda
	# karnenin kendisi ödülün parçasıdır.
	#
	# Veriler ZATEN TUTULUYORDU ama kimse okumuyordu: `hype_system.breaks`,
	# `bops` ve `pickups` yazılıyor, artırılıyor ve hiçbir yerde tüketilmiyordu
	# (`tools/qa/olu_deger.py` üçünü de ölü değer olarak işaretledi; `breaks`i
	# yalnız `smoke_boot.gd` testi okuyordu — bir değeri yalnız testin okuması,
	# o değerin oyunda bir işe yaramadığının en net işaretidir).
	if _hype != null:
		# ⚠ YARIM DÜZELTME TAMAMLANDI (2026-11-08): yukarıdaki künye "breaks,
		# bops ve pickups artık okunuyor" diyordu ama satır `pickups` yerine
		# `peak_combo` geçiyordu — yani `pickups` hâlâ ölü değerdi ve künye
		# olmayan bir düzeltmeyi anlatıyordu. Künyesi doğru, kodu eksik bir
		# düzeltme, hiç yapılmamış olandan tehlikelidir: okuyan kapandı sanır.
		# Dördü de gösteriliyor; `peak_combo` da anlamlı olduğu için çıkarılmadı.
		_res_label(panel, tr("BSH_STATS") % [int(_hype.breaks), int(_hype.bops),
			int(_hype.pickups), int(_hype.peak_combo)],
			Vector2(0, 150), 19, Color("#9FE8C8"))
	_res_btn(panel, tr("TEKRAR"), Vector2(40, 182), Vector2(220, 70), func() -> void: _reload())
	if won:
		_res_btn(panel, tr("BSH_NEXT"), Vector2(300, 182), Vector2(220, 70), func() -> void: _next_mission())
	_res_btn(panel, tr("SERBEST DOLAŞ"), Vector2(40, 266), Vector2(480, 60), func() -> void:
		_results.queue_free()
		_results = null)
	# ── DURAKLAMIŞ AĞAÇTA DA İŞLEMELİ ──────────────────────────────────────
	# Bu panel kaybedince açılıyor ve `_show_results` İLK İŞ olarak
	# `_ads.kayip_oldu()` çağırıyor; `ad_bus` reklam boyunca ağacı
	# DURAKLATIYOR (ad_bus.gd:175, ~2,5 sn). Varsayılan `process_mode`
	# devralınır (PAUSABLE), yani o pencerede panelin düğmeleri GİRDİ ALMAZ.
	#
	# ÖLÇÜLDÜ (2026-10-15, Android emülatör, günlüklü derleme):
	#   t=0 paused=true · t=1 paused=true · t=2 paused=true · t=3 paused=false
	# Yani reklam çıkan her kayıpta TEKRAR ve SERBEST DOLAŞ üç saniye ölü.
	#
	# Aynı kusur KOSTÜM PANELİNDE bulunup düzeltilmişti (bkz. `_show_costumes`
	# içindeki not) ama depo TARANMAMIŞTI; bu panel aynı desenle açıkta kaldı.
	_results.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_results)
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.85, 0.85)
	var tw := panel.create_tween()
	# Tween de duraklamış ağaçta çalışmalı: aksi hâlde panel 0.88 ölçekte
	# DONUP KALIYOR (ölçüldü: `scale=(0.88, 0.88)` hiç 1.0 olmuyor).
	# Hem küçük görünüyor hem her çocuğun dokunma alanı kayıyor —
	# göründüğü yere dokunmak düğmeyi ıskalıyor.
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(panel, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))

func _next_mission() -> void:
	var rows := _db.missions_for(String(_db.arena(arena_index).get("id", "")))
	var mi := mission_index + 1
	var ai := arena_index
	if mi >= rows.size():
		mi = 0
		ai = mini(ai + 1, 9)
	SaveBus.set_value("bash_arena", ai)
	SaveBus.set_value("bash_mission", mi)
	_reload()

func _reload() -> void:
	_terk_edilen_turu_geri_al()
	get_tree().reload_current_scene()

## ---- KOSTÜM SEÇİM PANELİ (menüden açılır; stil puanıyla kilit açılır) ----
## Seçim SaveBus'a yazılır + sahne yeniden yüklenir → perk çarpanları temiz uygulanır
## (çalışan oyuncuya reapply çift-çarpma riski taşırdı).
func _open_costumes() -> void:
	if _costumes_ui:
		return
	var total := int(SaveBus.get_value("bash_style_total", 0))
	var current := String(SaveBus.get_value("bash_costume", "bibo_classic"))
	_costumes_ui = CanvasLayer.new()
	_costumes_ui.layer = 30
	# ── DURAKLAMIŞ AĞAÇTA İŞLEMELİ ─────────────────────────────────────────
	# Bu panel ANA MENÜDEN açılıyor ve menü açıkken kabuk ağacı
	# duraklatıyor (`pause_on_menu: true`). Varsayılan `process_mode`
	# devralınır (PAUSABLE), yani panelin düğmeleri duraklamış ağaçta
	# GİRDİ ALMAZ. Cihazda ölçüldü (Android 16): kostüm paneli açılıyor,
	# KAPAT tıklanmıyor, kostüm seçilemiyor — ve geri tuşu Godot
	# varsayılanıyla oyundan çıkıyor. Yani oyuncu panele girince
	# SIKIŞIYOR. Çökme yok, hata yok; panel çizilip ölü duruyor.
	_costumes_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.06, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_costumes_ui.add_child(dim)
	var vp := get_viewport().get_visible_rect().size
	var panel := Panel.new()
	# ── PANEL EKRANA GÖRE ÖLÇÜLÜR, SABİT DEĞİL ─────────────────────────────
	# 1010×700 sabitti. Tasarım görüntü alanı 1280×720 olduğu için panel
	# yukarıdan ve aşağıdan yalnız 10'ar piksel boşluk bırakıyordu; cihazda
	# (1920×1080, 1.5× ölçek) çerçeve y=15'ten y=1064'e kadar uzanıyor, yani
	# ekranın iki ucuna dayanmış görünüyor. Çentikli ya da yuvarlak köşeli bir
	# telefonda kesilirdi. Kenar payı artık ekrandan türetiliyor.
	var pay := 44.0
	panel.size = Vector2(minf(1010.0, vp.x - pay * 2.0),
						 minf(700.0, vp.y - pay * 2.0))
	panel.position = (vp - panel.size) * 0.5
	panel.add_theme_stylebox_override(
		"panel", UiKit.panel_style(Color(0.10, 0.08, 0.16, 0.97), "panel",
								   Color("#FF6B57")))
	_costumes_ui.add_child(panel)
	_res_label(panel, tr("BSH_COSTUMES_HDR") % total, Vector2(225, 16), 32, Color("#FFE07A"))

	# ── 104 KOSTÜM, 700 PİKSELLİK PANEL ────────────────────────────────────
	#
	# Yorum "4 sütun kompakt ızgara (12 kostüm 720p'ye sığar)" diyordu ve o gün
	# doğruydu. Katalog 12'den 104'e çıktı; ızgara 26 SATIR oldu ve son satırın
	# y'si 70 + 25×172 = 4370 — panelin 700 pikselinin çok ötesi.
	#
	# `Panel` varsayılan olarak KIRPMAZ: kartlar panelin dışına, ekranın her
	# yerine çizilmeye devam etti. Cihazda ölçüldü (Android 16): panelin
	# altında ve yanlarında kartlar duruyor, ve KAPAT düğmesi tıklanamıyor —
	# üstünde taşan kartlar var. Yani oyuncu kostüm panelini AÇINCA
	# KAPATAMIYOR; geri tuşu da oyundan çıkıyor (Godot varsayılanı). 104
	# kostümün 88'i zaten hiç görünmüyordu.
	#
	# Bu, dash'te kadro 6'dan 24'e çıkınca yaşanan kusurun aynısı (bkz.
	# `menus_dash.gd` başındaki not): içerik büyüdü, kap büyümedi. Çözüm de
	# aynı: liste KAYAR, birincil eylem sabit alt şeritte durur.
	var alt_serit := 84.0
	var kaydir := ScrollContainer.new()
	kaydir.position = Vector2(12, 62)
	kaydir.size = Vector2(panel.size.x - 24.0, panel.size.y - 62.0 - alt_serit)
	kaydir.custom_minimum_size = kaydir.size
	kaydir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kaydir.clip_contents = true
	panel.add_child(kaydir)

	var icerik := Control.new()
	var satir: int = int(ceil(_db.costumes.size() / 4.0))
	icerik.custom_minimum_size = Vector2(kaydir.size.x, maxf(1.0, satir * 172.0 + 12.0))
	kaydir.add_child(icerik)

	for k in _db.costumes.size():
		var c: Dictionary = _db.costumes[k]
		var need := int(c.get("unlock_style_points", 0))
		icerik.add_child(_costume_card(c, Vector2(12 + (k % 4) * 242, 8 + floori(k / 4.0) * 172),
			total >= need, String(c.get("id", "")) == current, need))

	# KAPAT alt şeritte, kaydırmanın DIŞINDA: liste ne kadar uzarsa uzasın
	# kapatma düğmesi hep aynı yerde ve hep görünür.
	_res_btn(panel, tr("KAPAT"),
		Vector2((panel.size.x - 240.0) * 0.5, panel.size.y - alt_serit + 14.0),
		Vector2(240, 56), func() -> void:
			_costumes_ui.queue_free()
			_costumes_ui = null)
	add_child(_costumes_ui)
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.88, 0.88)
	var tw := panel.create_tween()
	# Tween de duraklamış ağaçta çalışmalı: aksi hâlde panel 0.88 ölçekte
	# DONUP KALIYOR (ölçüldü: `scale=(0.88, 0.88)` hiç 1.0 olmuyor).
	# Hem küçük görünüyor hem her çocuğun dokunma alanı kayıyor —
	# göründüğü yere dokunmak düğmeyi ıskalıyor.
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(panel, "scale", Vector2.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))

## Tek kostüm kartı: renk yuvarlağı + isim + perk + durum; açıksa dokunuşla kuşanılır.
func _costume_card(c: Dictionary, pos: Vector2, unlocked: bool, is_current: bool, need: int) -> Panel:
	var card := Panel.new()
	card.position = pos
	card.size = Vector2(232, 158)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.14, 0.12, 0.22, 0.95) if unlocked else Color(0.09, 0.08, 0.13, 0.95)
	st.set_corner_radius_all(16)
	st.border_color = Color("#FFD166") if is_current else (Color(1, 1, 1, 0.18) if unlocked else Color(1, 1, 1, 0.07))
	st.set_border_width_all(3 if is_current else 2)
	card.add_theme_stylebox_override("panel", st)
	# renk yuvarlağı (tint önizleme)
	var sw := Panel.new()
	sw.position = Vector2(14, 16)
	sw.size = Vector2(46, 46)
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color(String(c.get("tint_hex", "#FF6B57")))
	ss.set_corner_radius_all(23)
	ss.border_color = Color(1, 1, 1, 0.5 if unlocked else 0.15)
	ss.set_border_width_all(2)
	sw.add_theme_stylebox_override("panel", ss)
	if not unlocked:
		sw.modulate = Color(0.45, 0.45, 0.5)
	card.add_child(sw)
	# ── VERİ DOSYASINDAN GELEN METİN DE ÇEVİRİLİR ──────────────────────────
	# Üçü de HAM basılıyordu. Cihazda ölçüldü (Android 16, İngilizce arayüz):
	# kostüm panelinin tamamı Türkçe çıkıyordu — "MAT KIZIL", "DOKUN → KUŞAN",
	# "KİLİT: 250 STİL P." — yalnız başlık ve KAPAT düğmesi İngilizceydi.
	# Perk sütunu daha da kötüydü: "BALANCED" (sözlükte vardı) ile "HIZ",
	# "KOMBO", "MENZİL" (sözlükte yoktu) YAN YANA duruyordu.
	#
	# `i18n.py` ve `anahtar.py` bunu göremez: ikisi de koddaki `tr("...")`
	# çağrılarını tarar; buradaki dizeler `data/content/cosmetics.json`den
	# geliyor. 104 kostüm adı + 6 perk + 3 durum metni sözlüğe eklendi.
	_card_label(card, tr(String(c.get("name", ""))), Vector2(70, 14), 17,
		Color("#FFF6DC") if unlocked else Color("#8A8598"))
	_card_label(card, tr(String(c.get("perk_name", ""))), Vector2(70, 42), 12,
		Color("#B8E0C8") if unlocked else Color("#6A6578"))
	var status := tr("KUŞANILDI") if is_current else (tr("DOKUN → KUŞAN") if unlocked else tr("KİLİT: %d STİL P.") % need)
	_card_label(card, status, Vector2(14, 122), 14,
		Color("#FFD166") if is_current else (Color("#8CE0A0") if unlocked else Color("#7A7588")))
	if unlocked and not is_current:
		var b := Button.new()
		b.flat = true
		b.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.pressed.connect(func() -> void:
			SaveBus.set_value("bash_costume", String(c.get("id", "")))
			_reload())
		card.add_child(b)
	return card

func _card_label(parent: Node, text: String, pos: Vector2, fs: int, col: Color) -> void:
	var l := Label.new()
	# SIRA KRİTİK: `set_size()` değeri `get_combined_minimum_size()` ile alttan
	# kırpar; autowrap KAPALIYKEN bir `Label`ın en küçük genişliği metnin TEK
	# SATIRLIK genişliğidir. `size` önce yazılırsa uzun metin kutuyu BÜYÜTÜR ve
	# sonradan autowrap açmak boyutu geri KÜÇÜLTMEZ. (Ölçüldü 2026-08-31,
	# night-hunt Fransızca yükseliş kartı: istenen 268 px, gerçek 346 px —
	# metin kartın dışına taşıyordu. Yalnız o dilde görünen bir kusurdu.)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", fs)
	l.text = text
	l.position = pos
	l.size = Vector2(150, 72)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)

func _res_label(parent: Node, text: String, pos: Vector2, fs: int, col: Color) -> void:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = Vector2(560, 56)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)

func _res_btn(parent: Node, text: String, pos: Vector2, sz: Vector2, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = sz
	# ── KİT DÜĞMESİ + YEREL BASIŞ İŞLEYİCİSİ KALDIRILDI ─────────────────
	#
	# Burada üç durum da AYNI düz StyleBox'tı: basınca hiçbir şey olmuyordu.
	# Üstüne yerel bir ölçek animasyonu bağlıydı. `UiKit.apply_button` zaten
	# gövde dudağını yutarak, elastik dönüşle ve parlamayla basış hissi
	# veriyor (`_press_down`/`_press_up`); ikisi üst üste binince düğme hem
	# küçülüyor hem kayıyordu. Aynı çakışma bibo-tumble'da da bulunup
	# kaldırıldı — desen taraması (§0.4).
	UiKit.apply_button(b, Color("#FFC857"), "primary", _ui_font, 28)
	b.pressed.connect(cb)
	parent.add_child(b)

func _spawn_boss(arena_def: Dictionary, hp: int) -> void:
	var boss := BOSS_SCENE.instantiate()
	boss.max_health = maxi(hp, 1)
	var chosen := {}
	for id in _db.bosses:
		var b: Dictionary = _db.bosses[id]
		if String(b.get("arena_affinity", "")) == String(arena_def.get("id", "")):
			chosen = b
			break
	# ── YEDEK YOL KENDİ BÖLGESİNDEN SEÇER (denetimde bulundu) ──────────────
	# Burada `_db.bosses.keys()[0]` vardı: eşleşme bulunamayan HER arena
	# **aynı patronu** çıkarıyordu. Ölçüldü: altı patronun ikisi hiç var
	# olmayan arenalara bağlıydı ve 80 arenanın 74'ü bu yedek yola düşüyordu.
	# İçerik sayacı "patron var" der, oyuncu tek patron görür.
	#
	# 48 patron 80 arenaya birebir yetmiyor (32 arena eşsiz kalıyor) — bu
	# tasarım gereği. Ama yedek en azından AYNI BÖLGEDEN seçmeli, yoksa
	# Kış Şenliği arenasında Liman patronu çıkar ve bölge kimliği bozulur.
	if chosen.is_empty() and _db.bosses.size() > 0:
		var ab := int(arena_def.get("bolge", 0))
		for id2 in _db.bosses:
			var b2: Dictionary = _db.bosses[id2]
			if int(b2.get("bolge", -1)) == ab:
				chosen = b2
				break
		if chosen.is_empty():
			chosen = _db.bosses[_db.bosses.keys()[0]]
	if not chosen.is_empty():
		boss.tint = Color(chosen.get("tint_hex", "#57E3FF"))
		boss.boss_name = String(chosen.get("name", "Tidy Boss"))
		boss.pattern = String(chosen.get("pattern", "slam"))
	boss.position = _player.position + Vector3(3.0, 1.0, -6.0)
	add_child(boss)
	# ⚠ `boss_name` YAZILIYOR AMA HİÇ OKUNMUYORDU (bulundu 2026-11-22).
	# `bosses.json` 48 patronu ADIYLA tanımlıyor, bu satır adı aktöre
	# yazıyor ve `boss_actor.gd:16` onu `@export` olarak tutuyordu —
	# ama depoda tek bir OKUMA yoktu. Yani 48 patronun 48'i oyuncuya
	# isimsiz çıkıyordu: dövüşün kim olduğu hiç söylenmiyordu
	# (`umuty-uretilen-ama-ulasilmayan-icerik`).
	# Afiş zaten var ve görev adında kullanılıyor; patron da aynı kanaldan
	# tanıtılır.
	if not chosen.is_empty():
		_banner(tr("BSH_BOSS") % tr(String(chosen.get("name", "Tidy Boss"))), 2.2)

func _spawn_hazard() -> void:
	var hz := HAZARD_SCENE.instantiate()
	hz.span = 7.0
	hz.tint = Color("#FF6B57")
	hz.position = _player.position + Vector3(0.0, -0.9, 4.0)
	add_child(hz)
## ---- FAZ S: Bibo vokalleri + ambiyans katmanı (prosedürel, özgün) ----
var _vox: AudioStreamPlayer
var _amb: AudioStreamPlayer
const _VOX_N := {"jump": 3, "hit": 3, "cheer": 3, "sad": 2, "curious": 2}

func _vox_play(kind: String, vol_db := -6.0) -> void:
	if _vox == null:
		_vox = AudioStreamPlayer.new()
		# Vokal kendi bus'ında: ölçülen trim ve Music kısması oraya göre.
		_vox.bus = "Vox"
		add_child(_vox)
	var path := "res://assets/audio/proc/vox_%s_%d.ogg" % [kind, randi() % int(_VOX_N.get(kind, 1))]
	if ResourceLoader.exists(path):
		_vox.stream = load(path)
		_vox.volume_db = vol_db
		_vox.pitch_scale = randf_range(0.97, 1.05)
		SesBus.yonlendir(_vox)
		_vox.play()

func _amb_set(amb_name: String, vol_db := -14.0) -> void:
	if _amb == null:
		_amb = AudioStreamPlayer.new()
		_amb.bus = "Ambiyans"
		add_child(_amb)
	var path := "res://assets/audio/proc/%s.ogg" % amb_name
	if not ResourceLoader.exists(path):
		return
	if _amb.stream and _amb.stream.resource_path == path and _amb.playing:
		return
	var st: AudioStream = load(path)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	_amb.stream = st
	_amb.volume_db = vol_db
	SesBus.yonlendir(_amb)
	_amb.play()


## Terk edilen turun cüzdana yazdığını geri al.
##
## ── BULUNAN İSTİSMAR: KIR–TOPLA–YENİDEN BAŞLAT ─────────────────────────────
##
## Stil jetonları toplanır toplanmaz KALICI cüzdana yazılıyor
## (`entities/style_pickup.gd:_collect`). Bu bilinçli bir karardı: oyuncu
## kazandığını hemen görsün ve çökmede kaybolmasın. Ama görev BİTMEDEN
## yeniden başlatılınca yazılan puan geri alınmıyordu — proplar yeniden
## doğuyor, aynı jetonlar tekrar toplanıyor ve `bash_style_total` sınırsız
## büyüyordu. Kostüm kilitleri bu sayaca bağlı olduğu için tüm kostümler
## dakikalar içinde açılabiliyordu.
##
## ÇÖZÜM: turu terk ederken o turda bankaya yazılmış miktar (`_hype.banked`)
## cüzdandan düşülür. Görev BİTTİĞİNDE bu çağrılmaz — orada zaten çift sayım
## düzeltmesi var (bkz. `_show_results` yakınındaki `_last_style_earn`).
##
## Çökme koruması BOZULMAZ: çökmede bu kod hiç çalışmaz, yani gerçekten
## çöken oyuncu jetonlarını korur. Kapatılan şey oyun içindeki kolay döngü.
func _terk_edilen_turu_geri_al() -> void:
	# Görev BİTTİYSE geri alma yapılmaz: sonuç paneli (`_results`) o anda
	# oluşturuluyor ve kazanç zaten orada çift sayım düzeltmesiyle işleniyor.
	if _hype == null or _results != null:
		return
	var b := int(_hype.banked)
	if b <= 0:
		return
	var toplam := int(SaveBus.get_value("bash_style_total", 0))
	SaveBus.set_value("bash_style_total", maxi(0, toplam - b))

## QA — FİGÜR–ZEMİN SONDASI BAĞLANTISI.
##
## Sonda "oyuncunun bakması gereken şey" ile "arkasındaki yüzey" arasındaki
## kontrastı ölçer. Hangi düğümün kahraman olduğunu oyundan başkası bilemez:
## bash'te kahraman OYUNCU ve OYUNCUNUN ÜSTÜNE GİTTİĞİ ŞEYLERDİR — kırılacak
## nesneler, NPC'ler, tehlikeler, boss ve yerden toplanan stil jetonları.
## Zemin, gökyüzü, bulutlar, zeplin, binalar ve HUD dışarıda kalır; onlar
## zemindir, zaten kıyaslamanın öbür tarafıdır.
##
## ── GÖREV YARIÇAPI: KAHRAMANI TANIMLAYAN SINIR, ÖLÇÜLEREK BULUNDU ─────────
##
## İlk sürüm `breakable`/`npc` gruplarını olduğu gibi döndürüyordu ve **2603
## aday** çıktı. Sebep: bu oyunun dünyası TEK ve PAYLAŞIMLI — merkez meydan,
## çevre yolu, sekiz ilçe ve bina halkası, hepsi baştan kurulu ve dolu. Yani
## grup, oyuncunun dövüştüğü şeyleri değil BÜTÜN ŞEHRİ veriyordu. Ölçüm de
## buna göre çıktı: kadraja giren 81 nesnenin çoğu uzaktaki çatılarda,
## birkaç piksellik ve kendi zemininden ayırt edilemez — "81/81 eşiğin
## altında" tablosu okunurluk kusuru değil, YANLIŞ KAHRAMAN TANIMIYDI.
##
## Sınır uydurulmadı: `MissionSystem.radius` oyunun KENDİ tanımıdır — o
## yarıçapın dışında kırılan nesne görev ilerlemesine zaten SAYILMAZ. Sayılmayan
## nesne kahraman da değildir.
func qa_figure_nodes() -> Array:
	var out: Array = []
	if _player != null and is_instance_valid(_player):
		out.append(_player)
	if _mission == null:
		return out
	var merkez: Vector3 = _mission.origin
	var yari: float = _mission.radius
	for grup in ["pickup", "breakable", "npc", "hazard", "boss"]:
		for n in get_tree().get_nodes_in_group(grup):
			if not is_instance_valid(n) or not (n is Node3D):
				continue
			var p: Vector3 = (n as Node3D).global_position
			if Vector2(p.x - merkez.x, p.z - merkez.z).length() <= yari:
				out.append(n)
	return out
