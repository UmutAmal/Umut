class_name StylePickup
extends Area3D
## Kırılan nesneden düşen TOPLANABİLİR stil jetonu.
##
## NEDEN VAR: kırmanın anlamı yoktu. Bir nesneyi parçalamak yalnız hype puanı veriyordu;
## hype ise görev BİTİNCE stil puanına dönüyordu. Yani oyuncu kırdığı anda hiçbir somut
## karşılık görmüyor, ekranda toplanacak bir şey belirmiyordu. Kırmak "boşa vurmak" gibi
## hissettiriyordu.
##
## Şimdi: her kırılan nesne bir jeton düşürür. Jeton mıknatıs gibi oyuncuya doğru süzülür,
## üstünden geçince KALICI cüzdana (`bash_style_total`) yazılır ve HUD'da anında görünür.
## Kırma → düşen ödül → toplama → kalıcı ilerleme zinciri böylece kapanır.

const LIFE := 12.0            # sonsuza dek durup sahneyi kirletmesin
const MAGNET_RADIUS := 3.2    # bu mesafeden sonra oyuncuya süzülür
const MAGNET_SPEED := 7.0

var value := 5
var _t := 0.0
var _mesh: MeshInstance3D
var _taken := false

static func drop(parent: Node, pos: Vector3, amount: int) -> void:
	var p := StylePickup.new()
	p.value = amount
	parent.add_child(p)
	# ÖNCE AĞACA EKLE, SONRA GLOBAL KONUM VER.
	# `pos` kırılan nesnenin GLOBAL konumu; bunu doğrudan `position`a (YEREL) yazmak
	# jetonu bölge ofseti kadar uzağa fırlatıyordu. Ölçüldü: jeton düşüyor ama oyuncunun
	# mıknatıs yarıçapına hiç girmiyor, 3.6 sn sonra hâlâ toplanmamış duruyordu.
	p.global_position = pos + Vector3(0.0, 0.6, 0.0)

func _ready() -> void:
	add_to_group("pickup")
	monitoring = true
	var col := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = 0.55
	col.shape = sh
	add_child(col)

	_mesh = MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 0.24
	m.height = 0.48
	m.radial_segments = 10
	m.rings = 6
	_mesh.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#FFC857")
	mat.emission_enabled = true
	mat.emission = Color("#FFC857")
	mat.emission_energy_multiplier = 1.6
	_mesh.set_surface_override_material(0, mat)
	add_child(_mesh)
	body_entered.connect(_on_body)

func _process(delta: float) -> void:
	_t += delta
	if _t > LIFE:
		queue_free()
		return
	# görünürlük: hafif süzülme + dönüş, gözü çeksin
	if _mesh:
		_mesh.rotation.y += delta * 3.0
		_mesh.position.y = sin(_t * 4.0) * 0.09
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl == null:
		return
	var to: Vector3 = pl.global_position - global_position
	# MIKNATIS: yakına gelince kendisi gider. Küçük jetonların tam üstünden geçmeyi
	# beklemek 3B'de sinir bozucu; toplama hissi net olmalı.
	if to.length() < MAGNET_RADIUS:
		global_position += to.normalized() * MAGNET_SPEED * delta
		if to.length() < 0.7:
			_collect()

func _on_body(b: Node) -> void:
	if b.is_in_group("player"):
		_collect()

func _collect() -> void:
	if _taken:
		return
	_taken = true
	# KALICI cüzdan: görev bitmesini beklemeden yazılır — oyuncu kazandığını hemen görür.
	var sb := get_node_or_null("/root/SaveBus")
	if sb:
		sb.call("set_value", "bash_style_total",
			int(sb.call("get_value", "bash_style_total", 0)) + value)
		sb.call("save_state")
	get_tree().call_group("hype", "register_pickup", value)
	get_tree().call_group("hud", "flash_pickup", value)
	get_tree().call_group("audio", "play", "ui_click", 1.6)
	queue_free()
