class_name ExplosiveBarrel
extends RigidBody2D
## PATLAYICI VARİL — mermi kısıtlı olduğu için çevreyi kullanmak strateji.
##
## Referansta TNT sandıkları var. Bizde varil FİZİK gövdesi: itilebilir, yuvarlanır,
## düşmanın ayağına yuvarlanıp orada patlatılabilir. Sabit dekor değil, ARAÇ.

signal exploded(at: Vector2, radius: float, damage: float)

const RADIUS := 150.0
const DAMAGE := 90.0

var health := 22.0
var _boom := false

func _ready() -> void:
	mass = 2.2
	collision_layer = 8
	collision_mask = 1 | 8
	var col := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 13.0
	cap.height = 38.0
	col.shape = cap
	add_child(col)
	var art := BarrelArt.new()
	add_child(art)

func hit(damage: float, impulse: Vector2) -> void:
	if _boom:
		return
	health -= damage
	apply_central_impulse(impulse * 0.5)
	if health <= 0.0:
		explode()

func explode() -> void:
	if _boom:
		return
	_boom = true
	exploded.emit(global_position, RADIUS, DAMAGE)
	queue_free()
