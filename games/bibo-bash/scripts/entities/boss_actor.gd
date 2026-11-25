extends CharacterBody3D

class_name BossActor
## Patternli boss: 4 saldırı deseni — hepsi TELEGRAPH ile okunur, farklı kaçışı öğretir.
##   slam   — yakında büyür, yere vurur (şok dalgası): UZAKLAŞ
##   sweep  — önünde geniş süpürge yayı: YANA KAÇ
##   charge — geri çekilir, son gördüğü yere dalar: YOLDAN ÇIK (uzun toparlanma = ceza penceresi)
##   spin   — dönerek yavaşça üstüne gelir: MESAFENİ KORU
## Boss ölümü slow-mo finisher tetikler (yıkım hissi).

const ZAMAN := preload("res://addons/umuty_engine/scripts/zaman_kapisi.gd")

@export var max_health := 8
@export var move_speed := 2.5
@export var tint := Color("#57E3FF")
@export var boss_name := "Tidy Boss"
@export var slam_radius := 4.0
@export var slam_damage := 1
@export var pattern := "slam"   # slam | sweep | charge | spin

enum Phase { CHASE, TELEGRAPH, ATTACK, RECOVER }

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 18.0)
var _health := 0
var _player: Node3D
var _phase: Phase = Phase.CHASE
var _phase_t := 0.0
var _attack_cd := 2.5
var _char: Node3D
var _anim: AnimationPlayer
var _hit_flash := 0.0
var _charge_dir := Vector3.ZERO
var _swept := false          # sweep: hasar tek kez
var _spin_tick := 0.0        # spin: hasar ritmi

func _ready() -> void:
	add_to_group("boss")
	_health = max_health
	scale = Vector3(1.8, 1.8, 1.8) # bosses read big
	_anim = CharacterRig.attach(self, "character-h", -0.9, 1.0)
	_char = find_child("CharRig", false, false)

func take_hit(_from: Vector3, _power: float) -> void:
	_health -= 1
	_hit_flash = 0.12
	if _char:
		_char.scale = Vector3(1.15, 0.85, 1.15)
	get_tree().call_group("mission", "register_boss_hit")
	get_tree().call_group("camera_rig", "add_trauma", 0.3)
	if _health <= 0:
		_die()

func _die() -> void:
	get_tree().call_group("mission", "register_boss_down")
	get_tree().call_group("impact", "emit_impact", 11.0, global_position, ["kill"])
	# SLOW-MO FINISHER: boss düşüşü anın tadını çıkartır.
	# ARTIK KOŞULSUZ GERİ YÜKLEME YOK: eski kod 0.45 sn sonra `time_scale = 1.0`
	# yazıyordu ve araya giren küçük bir hit-stop bu yavaşlamayı KESİYORDU
	# (ölçüldü). Zaman kapısı en güçlü etkiyi korur, hiçbir etki başkasının
	# işini bitirmez.
	ZAMAN.al(self).yavas(450.0, 0.30)
	# ── PATRON ÖLÜMÜ OYUNUN İMZA ANIDIR ─────────────────────────────────────
	# Yayın kapısı bunu yakaladı: `_die` yeniden yazılırken TEK KANALA
	# (zaman) düşmüştü. Oyunun en büyük olayı, en sıradan olaydan sessizdi.
	#
	# Ölçek + parçacık + kamera: patron BÜYÜYEREK patlar, kamera sarsılır.
	# Küçülerek yok olmak "iptal edildi" hissi verir; büyüyerek patlamak
	# "yendin" der. Aynı süre, farklı anlam.
	var patlama := create_tween()
	patlama.set_parallel(true)
	patlama.tween_property(self, "scale", scale * 1.45, Hareket.sure("vurgu")) \
		.set_trans(Hareket.gecis("vurgu")).set_ease(Hareket.yumusama("vurgu"))
	Vfx.burst(get_parent(), global_position + Vector3.UP * 1.4,
		Color("#FFC857"), "star")
	get_tree().call_group("camera_rig", "add_trauma", 0.85)
	# ── ÖLÜ ANAHTAR DÜZELTİLDİ (2026-10-31) ─────────────────────────────────
	# ESKİ HÂLİ `SaveBus.get_value("titresim", true)` okuyordu. `titresim`
	# depoda hiçbir yerde YAZILMAYAN bir anahtardı (`olu_anahtar.py` beş oyunda
	# ölü gösteriyordu), yani bu koşul HER ZAMAN `true` dönüyordu: nöbetçi var
	# GİBİ duruyordu, yoktu. Ayarın gerçek anahtarı `haptic_on` —
	# `scripts/systems/game_shell.gd:374` onu YAZIYOR.
	# 52 ms de ölçeğe bağlandı: patron ölümü oyunun imza anı, yani ölçeğin en
	# üst kademesi (`haptik_agir` = 45 ms; 52'nin kademeye yuvarlanmış hâli).
	Hareket.dokun("agir")
	# Yok etme, patlama animasyonu bittikten sonra (gerçek zamanda).
	get_tree().create_timer(0.24, true, false, true).timeout.connect(queue_free)

## Pattern parametreleri: (telegraph, atak, toparlanma) süreleri.
func _times() -> Vector3:
	match pattern:
		"sweep":
			return Vector3(1.2, 0.5, 0.8)
		"charge":
			return Vector3(0.9, 0.9, 1.3)
		"spin":
			return Vector3(1.0, 2.2, 1.0)
		_:
			return Vector3(1.1, 0.0, 0.7)   # slam: atak anlık

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	if _hit_flash > 0.0:
		_hit_flash -= delta
		if _hit_flash <= 0.0 and _char and _phase != Phase.TELEGRAPH:
			_char.scale = Vector3.ONE
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")

	var t3 := _times()
	match _phase:
		Phase.CHASE:
			_attack_cd -= delta
			_chase()
			var h := Vector2(velocity.x, velocity.z).length()
			CharacterRig.play(_anim, "walk" if h > 0.3 else "idle", 1.1)
			var trigger_d := 9.0 if pattern == "charge" else 6.0
			if _attack_cd <= 0.0 and _player and _dist() < trigger_d:
				_phase = Phase.TELEGRAPH
				_phase_t = t3.x
				_swept = false
				CharacterRig.play(_anim, "attack-melee-right", 0.55) # slow readable windup
		Phase.TELEGRAPH:
			_phase_t -= delta
			if pattern == "charge":
				# geri çekilme: dalışın tersine yavaşça — niyet okunur
				if _player:
					var away := (global_position - _player.global_position).normalized()
					velocity.x = away.x * move_speed * 0.6
					velocity.z = away.z * move_speed * 0.6
			else:
				_brake()
			if _char:
				var g := 1.0 + (t3.x - _phase_t) / t3.x * 0.3 # wind-up grow = warning
				_char.scale = Vector3(g, g, g)
			if _phase_t <= 0.0:
				if _char:
					_char.scale = Vector3.ONE
				if pattern == "slam":
					_slam()
					_phase = Phase.RECOVER
					_phase_t = t3.z
					_attack_cd = 3.0
				else:
					if pattern == "charge" and _player:
						_charge_dir = _player.global_position - global_position
						_charge_dir.y = 0.0
						_charge_dir = _charge_dir.normalized()
					_spin_tick = 0.0
					_phase = Phase.ATTACK
					_phase_t = t3.y
		Phase.ATTACK:
			_phase_t -= delta
			match pattern:
				"sweep":
					_brake()
					if not _swept and _player:
						var to := _player.global_position - global_position
						to.y = 0.0
						var facing := -global_transform.basis.z
						if to.length() < 3.6 and facing.dot(to.normalized()) > 0.35:
							_swept = true
							if _player.has_method("take_damage"):
								_player.take_damage(slam_damage)
							get_tree().call_group("impact", "emit_impact", 6.0, global_position, ["slam"])
				"charge":
					velocity.x = _charge_dir.x * move_speed * 3.2
					velocity.z = _charge_dir.z * move_speed * 3.2
					if _player and _dist() < 1.6 and _player.has_method("take_damage"):
						_player.take_damage(slam_damage)
						_phase_t = 0.0   # temasta dalış biter
				"spin":
					if _char:
						_char.rotation.y += delta * 14.0   # görünür fırıldak
					if _player:
						var dirp := _player.global_position - global_position
						dirp.y = 0.0
						if dirp.length() > 0.5:
							dirp = dirp.normalized()
							velocity.x = dirp.x * move_speed * 0.6
							velocity.z = dirp.z * move_speed * 0.6
						_spin_tick -= delta
						if _dist() < 2.4 and _spin_tick <= 0.0:
							_spin_tick = 0.5
							if _player.has_method("take_damage"):
								_player.take_damage(slam_damage)
			if _phase_t <= 0.0:
				if _char:
					_char.rotation.y = 0.0
				_phase = Phase.RECOVER
				_phase_t = t3.z
				_attack_cd = 3.0
		Phase.RECOVER:
			_brake()
			_phase_t -= delta
			if _char:
				_char.scale = Vector3.ONE
			CharacterRig.play(_anim, "idle")
			if _phase_t <= 0.0:
				_phase = Phase.CHASE

	move_and_slide()

func _dist() -> float:
	return global_position.distance_to(_player.global_position) if _player else 999.0

func _chase() -> void:
	if _player == null:
		return
	var to := _player.global_position - global_position
	to.y = 0.0
	if to.length() > 1.5:
		var dir := to.normalized()
		velocity.x = dir.x * move_speed
		velocity.z = dir.z * move_speed
		look_at(global_position + Vector3(dir.x, 0.0, dir.z), Vector3.UP)
	else:
		_brake()

func _brake() -> void:
	velocity.x = move_toward(velocity.x, 0.0, move_speed)
	velocity.z = move_toward(velocity.z, 0.0, move_speed)

func _slam() -> void:
	get_tree().call_group("impact", "emit_impact", 10.0, global_position, ["slam"])
	if _player and _dist() < slam_radius and _player.has_method("take_damage"):
		_player.take_damage(slam_damage)

func health() -> int:
	return _health
