extends CharacterBody3D
## GERÇEK MODELLENMİŞ + ANİMASYONLU KARAKTER.
## `BiboRig` (kod-çizimi küreler) yerine `HumanRig` (44 modüler parça,
## 14.641 kombinasyon, 24 anahtarlanmış animasyon). Arayüz aynı olduğu için
## takas tek satır; `false` yapmak eski Bibo'ya döndürür.
const USE_HUMAN := true
const HUMAN_RIG := preload("res://scripts/systems/human_rig.gd")
const TEMAS_GOLGE := preload("res://addons/umuty_engine/scripts/temas_golge.gd")
const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")
## Bibo — the player character. State machine + game-feel juice.

signal camera_kick(amount: float)
signal hp_changed(hp: int, max_hp: int)
signal downed

enum State { IDLE, RUN, AIR, PUNCH }

@export var move_speed := 6.0
@export var jump_velocity := 7.5
@export var punch_range := 3.0   # 2.2 çok dardı (ölçüldü: 50 sn'de 0 isabet)
@export var punch_power := 9.0
@export var max_hp := 5
## Yumruk menzilinin kaç katına kadar hedef aranır ve en fazla ne kadar süzülünür.
const PUNCH_SNAP := 1.9
const PUNCH_LUNGE := 1.4

## ═══════════════════════════════════════════════════════════════════════════
## HAZIRLIK KARESİ — TEMAS ARTIK 0. KAREDE DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLEN KUSUR: `punch()` hedefe `take_hit()` çağrısını **aynı çağrıda**
## yapıyordu. Yani düğmeye basıldığı KARE temas karesiydi; hazırlık yok,
## bekleyiş yok, darbe yok — yalnız sonuç.
##
## Bu, dövüş hissinin tamamını yiyen bir kusurdur. Vuruşun ağır hissetmesi
## üç parçalı bir zamanlamadan doğar: HAZIRLIK (kol geri gider, oyuncu ne
## olacağını görür) → TEMAS (etki) → TOPARLANMA. Ortadaki olmadan vuruş bir
## "olay" değil, bir anahtar değişimi olur.
##
## 100 ms seçildi (plan §6.5 aralığı 90-120 ms). Alt sınırın altı fark
## edilmez, üstü tepki gecikmesi gibi hissedilir — oyuncu "oyun geç tepki
## veriyor" der ki en kötü suçlamadır.
##
## NEDEN `await` DEĞİL SAYAÇ: `await get_tree().create_timer(...)` düğüm
## sahneden çıksa bile ateşlenir ve geçersiz düğüm üstünde çalışır. Sayaç
## `_physics_process` içinde yaşar; düğüm giderse sayaç da gider.
const PUNCH_HAZIRLIK := 0.10

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 18.0)
var _state: State = State.IDLE
var _punch_lock := 0.0
## Hazırlık geri sayımı ve o anki yön. Yön DONDURULUR: hazırlık sırasında
## oyuncu kamerayı çevirse bile vuruş, bastığı anda baktığı yere gider.
## Yoksa oyuncu "nişan aldım ama başka yere vurdu" der.
var _hazirlik := 0.0
var _hazirlik_yon := Vector3.ZERO
var _body: Node3D
var _was_on_floor := true
var _hp := 0
var _iframe := 0.0
var _is_down := false
var _down_t := 0.0
var _joystick: Node
## TİP KALDIRILDI: `BiboRig` olarak yazılıydı ve `HumanRig` atanamıyordu
## ("Trying to assign value of type 'human_rig.gd' to a variable of type
## 'bibo_rig.gd'"). İki rig aynı ARAYÜZÜ paylaşıyor ama ortak bir taban
## sınıfları yok; tip belirtmeden bırakmak takası mümkün kılıyor.
var _rig
## ANİMASYON ZANAATI — bkz. addons/umuty_engine/scripts/anim_kit.gd
const ANIM_KIT := preload("res://addons/umuty_engine/scripts/anim_kit.gd")
var _anim
## İniş şiddeti için: `move_and_slide()` çarpma anında dikey hızı sıfırlar.
var _son_dusus := 0.0
var _jump_buffer := 0.0   # slightly-early jumps still land (~140ms)
var _coyote := 0.0        # jump grace after leaving a ledge (~100ms)
var _punch_buffer := 0.0  # queue the next punch during the current one

func _ready() -> void:
	add_to_group("player")
	_body = get_node_or_null("Body")
	_hp = max_hp
	if _body:
		# ÖLÇEK 1.30 → 1.55. Kahraman ekranda %13.2 kaplıyordu; kamerayı geri
		# çekme kararı gövde çakışması yüzünden alınmıştı ve o gerekçe hâlâ
		# geçerli, bu yüzden büyütmenin ağırlığı FİGÜRE verildi: oyuncuyu
		# büyütmek kalabalığın ayrışmasını hiç bozmaz. Kalabalıkta "hangisi
		# benim" sorusunu da çözer — dövüş oyunlarında kahramanın NPC'lerden
		# gözle görülür biçimde iri olması yerleşik bir tasarım tercihidir.
		_rig = HUMAN_RIG.attach(_body, "character-a", 1.55) if USE_HUMAN else BiboRig.attach(_body, "character-a", 1.35)
		# ── TEMAS GÖLGESİ ───────────────────────────────────────────
		# GL Compatibility'de `Decal` yok ve yönlü ışığın gölgesi bu
		# sahnelerde pratikte görünmüyor (bibo-market'te ölçüldü:
		# gölge_orani 0,015 — kadranın %1,5'i). Nesne zeminin
		# üstünde YÜZÜYOR görünüyordu. Disk `qa_zemin` grubuna girer:
		# figür–zemin sondası onu ZEMİN sayar, yoksa yüzey kendi
		# gölgesiyle kıyaslanır ve kontrast olduğundan iyi ölçülür.
		TEMAS_GOLGE.ekle(_body)
		_anim = ANIM_KIT.tak(_rig)
		for ad in ["Antenna", "Anten", "ArmL", "ArmR"]:
			var n: Node = _rig.find_child(ad, true, false)
			if n is Node3D:
				_anim.ikincil_ekle(n as Node3D, 0.12, 1.05)
		_rig.position.y = -0.7 # capsule center -> feet on the street
		_kahraman_bandi(_rig)
	_spawn_hero_ring()
	hp_changed.emit(_hp, max_hp)

## Brand-coral ring under the hero so you never lose yourself in the crowd.
func _spawn_hero_ring() -> void:
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.42
	t.outer_radius = 0.56
	ring.mesh = t
	ring.position = Vector3(0.0, -0.62, 0.0)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#FF6B57")
	m.emission_enabled = true
	m.emission = Color("#FF6B57")
	m.emission_energy_multiplier = 0.8
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.set_surface_override_material(0, m)
	add_child(ring)

## Contact damage from hostile NPCs and hazards (with brief i-frames).
func take_damage(amount: int) -> void:
	if _iframe > 0.0 or _is_down:
		return
	_hp = maxi(0, _hp - amount)
	_iframe = 0.6
	_pulse(Vector3(0.7, 1.3, 0.7))
	hp_changed.emit(_hp, max_hp)
	if _hp <= 0:
		_is_down = true
		_down_t = DOWN_SECONDS
		if _rig:
			_rig.set_state("down")
		if _anim:
			_anim.darbe(1.4)
		downed.emit()

## KALKMA — düşen oyuncu KALICI olarak yüzüstü kalıyordu.
## Ölçüldü (60 sn'lik oynanış kaydı): yıkım görevinde can sıfırlanınca `on_player_downed()`
## görevi bitirmiyor ("smash-only missions ignore it" — kasıtlı), ama `_is_down` yalnız
## HASARI engelliyordu; hareket ve yumruk çalışmaya devam ediyordu. Sonuç: oyuncu kaydın
## geri kalanında yerde yatan bir kukla olarak dolaşıyordu ve videoda karakteri molozdan
## AYIRT EDEMEDİM. Rig de kendiliğinden dönmüyor ("face-plants are final until respawn").
## Çözüm: kısa bir nakavt, sonra 2 canla ayağa kalkma. Ölüm görevi bitirmiyorsa oyuncu
## oyuna geri dönebilmelidir; aksi halde tur biçimsiz bir şekilde sürüyor.
const DOWN_SECONDS := 1.6

## ── ÖLÜM SARMALI (2026-08-31, emülatörde ölçüldü) ──────────────────────────
##
## Kalkma 2 canla ve 1.2 sn dokunulmazlıkla yapılıyordu. Sayılar çarpışıyor:
##
##   · düşman teması 1 hasar / 0.6 sn (oyuncunun dokunulmazlık penceresi)
##   · 2 can  =  tam 1.2 sn ömür
##   · kalkma dokunulmazlığı = 1.2 sn
##   · yerde yatma = 1.6 sn
##
## Yani kalabalığın içinde kalan oyuncu **1.2 sn korunur, 1.2 sn yaşar, 1.6 sn
## yerde yatar** ve baştan başlar. Oyunda BAŞKA HİÇBİR İYİLEŞME YOK (ne can
## toplanabiliri ne yenilenme; `apply_perk("hp")` yalnız kostümle bir kez
## çalışır). Bir kez düşen oyuncu görev boyunca bir daha 5 cana ÇIKAMAZ.
##
## Cihazda ölçüldü — HUD kalpleri örneklenerek, hem DURARAK hem KOŞARAK:
##     dolu kalp:  2 · 0 · 1 · 2 · 0 · 1 · 2 …   (sonsuz döngü)
## Oyuncunun bunu kırmak için yapabileceği hiçbir şey yoktu.
##
## DÜZELTME: kalkma TAM canla. Düşmenin cezası zaten 1.6 sn yerde yatmak ve
## süreli görevde kaybedilen zamandır; üstüne bir de "bir daha asla
## toparlanamazsın" eklemek cezayı geri dönülemez kılıyor. Dokunulmazlık da
## 2.0 sn'ye çıktı: kalabalıktan çıkmaya yetecek kadar (koşu hızıyla ~6 m),
## bedava tur atmaya yetmeyecek kadar.
const REVIVE_IFRAME := 2.0

func _tick_down(delta: float) -> void:
	if not _is_down:
		return
	_down_t -= delta
	if _down_t > 0.0:
		return
	_is_down = false
	_hp = max_hp
	_iframe = REVIVE_IFRAME
	if _rig:
		_rig.force_state("idle")        # set_state yüzüstüyken geri dönmüyor
	hp_changed.emit(_hp, max_hp)

## Kostüm pasifi uygula (main kostümü okuyup çağırır).
func apply_perk(kind: String) -> void:
	match kind:
		"punch":
			punch_power *= 1.25
		"speed":
			move_speed *= 1.15
		"range":
			punch_range *= 1.2
		"hp":
			max_hp += 2
			_hp = max_hp
			hp_changed.emit(_hp, max_hp)

func is_down() -> bool:
	return _is_down

func hp() -> int:
	return _hp

func _physics_process(delta: float) -> void:
	_tick_down(delta)
	if not is_on_floor():
		velocity.y -= _gravity * delta
	# HAZIRLIK GERİ SAYIMI — temas anını getirir.
	if _hazirlik > 0.0:
		_hazirlik -= delta
		if _hazirlik <= 0.0:
			_hazirlik = 0.0
			_vurusu_indir()
	if _punch_lock > 0.0:
		_punch_lock -= delta
	if _iframe > 0.0:
		_iframe -= delta

	# input buffering + coyote time (feel spec §4.3)
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	_punch_buffer = maxf(_punch_buffer - delta, 0.0)
	_coyote = 0.1 if is_on_floor() else maxf(_coyote - delta, 0.0)
	if Input.is_action_just_pressed("bb_jump"):
		_jump_buffer = 0.14
	if _jump_buffer > 0.0 and _coyote > 0.0 and _punch_lock <= 0.0:
		_jump_buffer = 0.0
		_coyote = 0.0
		velocity.y = jump_velocity
		if _anim:
			_anim.zipla(1.0)
		_pulse(Vector3(0.8, 1.3, 0.8)) # stretch on jump

	var input_dir := Input.get_vector("bb_left", "bb_right", "bb_forward", "bb_back")
	input_dir += _joystick_axis()
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()
	var dir := Vector3(input_dir.x, 0.0, input_dir.y)
	var moving := dir.length() > 0.05 and _punch_lock <= 0.0
	if moving:
		velocity.x = dir.x * move_speed
		velocity.z = dir.z * move_speed
		look_at(global_position + Vector3(dir.x, 0.0, dir.z), Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	if Input.is_action_just_pressed("bb_punch"):
		if _punch_lock <= 0.0:
			punch()
		else:
			_punch_buffer = 0.2 # queue it — combos chain without frame-perfect taps
	elif _punch_buffer > 0.0 and _punch_lock <= 0.0:
		_punch_buffer = 0.0
		punch()

	# ÇARPMA HIZINI SAKLA: `move_and_slide()` yere değince `velocity.y`yi
	# sıfırlar; iniş şiddetini ondan sonra okumak hep 0 verir.
	_son_dusus = velocity.y
	move_and_slide()

	if is_on_floor() and not _was_on_floor:
		if _anim:
			_anim.in_(clampf(absf(_son_dusus) / 10.0, 0.4, 1.8))
		_pulse(Vector3(1.3, 0.7, 1.3)) # squash on land
		get_tree().call_group("impact", "emit_impact", 2.0, global_position - Vector3.UP * 0.6, [])
	_was_on_floor = is_on_floor()
	_update_anim(moving)
	_update_state(moving)

## Drive the procedural mascot from movement/action state (punch is a one-shot
## fired in punch(); here we only steer the looping states).
	if _anim:
		_anim.guncelle(delta, velocity)

func _update_anim(moving: bool) -> void:
	if _rig == null:
		return
	if _punch_lock > 0.0:
		return # mid-jab: let the punch tween own the pose
	if not is_on_floor():
		_rig.set_state("jump")
		return
	var horiz := Vector2(velocity.x, velocity.z).length()
	if moving and horiz > 0.5:
		_rig.set_state("run")
		_rig.speed_scale = 1.25 if horiz > 4.2 else 0.8
	else:
		_rig.set_state("idle")

func _update_state(moving: bool) -> void:
	if _punch_lock > 0.0:
		_state = State.PUNCH
	elif not is_on_floor():
		_state = State.AIR
	elif moving:
		_state = State.RUN
	else:
		_state = State.IDLE

## Public so systems/tests can trigger a swing.
func punch() -> void:
	_punch_lock = 0.28
	if _rig:
		_rig.punch() # one-shot jab on the mascot
	_pulse(Vector3(1.25, 1.1, 1.25))
	var facing := -global_transform.basis.z
	var hits := 0
	var targets: Array = get_tree().get_nodes_in_group("breakable") \
		+ get_tree().get_nodes_in_group("npc") + get_tree().get_nodes_in_group("boss")
	# HEDEF KİLİDİ — vuramamak eğlenceyi öldürüyordu.
	# ÖLÇÜLDÜ: menzil 2.2 m, karakterler 1.76 m genişliğinde; 50 saniyelik gerçek oynanış
	# oturumunda TEK BİR nesne bile kırılamadı ve stil cüzdanı 0'da kaldı. Oyuncu sürekli
	# yumruk atıyor ama havayı dövüyordu. Dövüş oyununda "isabet ettirebilmek" temel
	# eğlence koşuludur; bu yüzden yumruk, menzilin biraz dışındaki en yakın hedefe
	# doğru KISA BİR HAMLE yapar (klasik brawler kalıbı: lunge + snap).
	# GÖREV TÜRÜNE GÖRE ÖNCELİK — kilit körü körüne "en yakın"ı seçince yıkım görevinde
	# oyuncu hep vatandaşa çarpıyor, sayaç hiç ilerlemiyordu (ölçüldü: 45 sn'de 0/8).
	# Kalabalık 321 NPC'ye karşı çevrede ~11 kırılabilir var; en yakın neredeyse hep NPC.
	# Görev "destruction" ise kırılabilir nesneler öncelikli, "brawl" ise NPC'ler.
	var ms := get_tree().get_first_node_in_group("mission")
	var want := String(ms.get("mission_type")) if ms else ""
	var lock: Node3D = null
	var lock_d := 1e9
	var lock_pri := -1
	for t in targets:
		if not (t is Node3D):
			continue
		var v: Vector3 = (t as Node3D).global_position - global_position
		v.y = 0.0
		var dd := v.length()
		if dd > punch_range * PUNCH_SNAP or facing.dot(v.normalized()) <= -0.2:
			continue
		var pri := 0
		if want == "destruction" and t.is_in_group("breakable"):
			pri = 1
		elif want == "brawl" and t.is_in_group("npc"):
			pri = 1
		# önce öncelik, eşitse mesafe
		if pri > lock_pri or (pri == lock_pri and dd < lock_d):
			lock_pri = pri
			lock_d = dd
			lock = t
	if lock != null and lock_d > punch_range * 0.6:
		# hedefe dön ve menzile girecek kadar süzül
		var dir: Vector3 = lock.global_position - global_position
		dir.y = 0.0
		if dir.length() > 0.01:
			look_at(global_position - dir, Vector3.UP)   # -Z ileri olduğu için ters
			facing = -global_transform.basis.z
			global_position += dir.normalized() * minf(PUNCH_LUNGE, lock_d - punch_range * 0.5)
	# ── TEMAS BURADA DEĞİL: HAZIRLIK KARESİ BAŞLAR ────────────────────────
	# Kilit, hamle, rig ve nabız hazırlıkta kalır; `take_hit` ve etki
	# `_vurusu_indir()`'e taşındı ve 100 ms sonra çalışır.
	_hazirlik = PUNCH_HAZIRLIK
	_hazirlik_yon = facing


## Vuruşun TEMAS anı. `punch()`'tan PUNCH_HAZIRLIK saniye sonra çalışır.
##
## Hedefler BURADA yeniden toplanır, hazırlık başındakiler değil: 100 ms'de
## bir NPC menzilden çıkabilir ve eski listeye vurmak "boşluğa isabet"
## üretirdi — ekranda hiçbir şey yokken kırılma sesi gelirdi.
func _vurusu_indir() -> void:
	var facing := _hazirlik_yon
	var hits := 0
	var targets: Array = get_tree().get_nodes_in_group("breakable") \
		+ get_tree().get_nodes_in_group("npc") + get_tree().get_nodes_in_group("boss")
	for target in targets:
		if not (target is Node3D) or not is_instance_valid(target):
			continue
		var to: Vector3 = target.global_position - global_position
		to.y = 0.0
		if to.length() <= punch_range and facing.dot(to.normalized()) > -0.1:
			if target.has_method("take_hit"):
				target.take_hit(global_position, punch_power)
				hits += 1
	# ── ZİNCİRİ YALNIZ İSABET BESLER ────────────────────────────────────────
	#
	# ÖLÇÜLEN KUSUR (2026-09-30, `tools/qa/denge_bb.py` sıfır-hipotezi):
	# `register_hit()` BURADA KOŞULSUZ çağrılıyordu — ıskalasan da zinciri
	# besliyordu. `award(5)` komboyu 1 artırır ve `score += 5 * combo` yazar;
	# kombo penceresi 2,0 sn, yumruk beklemesi 0,28 sn. Yani düğmeye basmaya
	# devam eden bir oyuncunun zinciri ASLA KOPAMIYOR.
	#
	# Sonuç ölçüldü: 60 saniye boyunca YERİNDE DURUP HAVAYI DÖVEN bot
	# **1.014.333** puan aldı; düzgün oynayan bot 1.050.025. Yani oynamanın
	# katkısı **%3,4**. Skor oyunu değil, düğmeye basmayı ölçüyordu — hedef
	# değerleri (NPC 15–50), kombo çarpanı, görev ilerlemesi, hepsi bunun
	# altında boğuluyordu.
	#
	# Düzeltme asgari ve klasik: ıska zinciri BESLEMEZ. Zinciri kırmıyoruz
	# (ceza tasarım kararı) ama uzatmıyoruz da — 2 saniye isabet gelmezse
	# zincir kendiliğinden sönüyor, ki penceresinin amacı zaten buydu.
	if hits > 0:
		get_tree().call_group("impact", "emit_impact", 4.0, global_position - global_transform.basis.z, ["hit"])
		get_tree().call_group("hype", "register_hit")
	else:
		get_tree().call_group("camera_rig", "fov_kick", 3.0) # whiff has a little pop

func _joystick_axis() -> Vector2:
	if _joystick == null or not is_instance_valid(_joystick):
		_joystick = get_tree().get_first_node_in_group("joystick")
	return _joystick.get_axis() if _joystick and _joystick.has_method("get_axis") else Vector2.ZERO

func _pulse(to: Vector3) -> void:
	if not _body:
		return
	_body.scale = to
	var t := create_tween()
	t.tween_property(_body, "scale", Vector3.ONE, Hareket.sure("ui_acilma")) \
		.set_trans(Hareket.gecis("ui_acilma")).set_ease(Hareket.yumusama("ui_acilma"))


## ── KAHRAMAN DEĞER BANDI — OYUNCUNUN KENDİSİ DE BİR FİGÜRDÜR ───────────────
##
## ÖLÇÜLDÜ (2026-10-01, oyun karesinden piksel örneklemesi):
##   yaya geçidi (zemin mobilyası) 0,580 · market binası 0,611
##   **OYUNCU 0,388** · meydan 0,355 · çim 0,282
##
## Yani değer hiyerarşisi TERSTİ: oyuncu, üstünde durduğu meydandan yalnız
## 1,08:1 ayrılıyor ve zemindeki bir yaya geçidi ondan 1,5 KAT parlak. Kalabalık
## bir dövüş sahnesinde gözün ilk bulması gereken şey kahramandır.
##
## Bu bandı `breakable_prop.gd` zaten uyguluyordu — ama yalnız KIRILABİLİRLERE.
## Okunurluk çalışması görev hedeflerini kapsamış, oyuncuyu atlamıştı. Aynı
## işlevin kopyası değil, aynı KURALI: band TABAN olarak uygulanır (bandın
## üstündeki yüzeye dokunulmaz), çünkü hedef olarak uygulamak bibo-dash'te
## ölçülerek kötüleşme üretti (25/39 → 28/40).
func _kahraman_bandi(kok: Node) -> void:
	if kok is MeshInstance3D:
		var mi := kok as MeshInstance3D
		var n: int = maxi(mi.get_surface_override_material_count(), 1)
		for y in n:
			var m := mi.get_active_material(y) as StandardMaterial3D
			if m == null:
				continue
			var mevcut := m.albedo_color.get_luminance()
			if m.albedo_texture != null:
				mevcut *= VS.doku_ortalamasi(m.albedo_texture)
			if mevcut >= 0.55:
				continue
			var k := m.duplicate() as StandardMaterial3D
			VS.apply(k, VS.Band.KAHRAMAN, 0.95)
			mi.set_surface_override_material(y, k)
	for c in kok.get_children():
		_kahraman_bandi(c)
