extends Camera3D
class_name CameraRig
## Follow camera with trauma-based shake + FOV kick (game-feel playbook §4.8).

## KAMERA YÜKSELTİLDİ VE GERİ ÇEKİLDİ (8.6/9.8 → 10.4/11.6, açı -37° → -42°).
## GEREKÇE: gerçek oyun videosunda oyuncu ve etrafındaki NPC'ler ekranın alt yarısını
## kaplıyor, gövdeler üst üste biniyordu — kullanıcının "karakterler iç içe geçiyor"
## dediği görüntünün büyük kısmı çarpışma değil KAMERA MESAFESİYDİ. Daha yüksek ve
## dik açı hem kalabalığı ayırır hem de görev alanını gösterir.
## MESAFE 10.4/11.6 → 9.8/10.9 (ölçülen uzaklık 15.58 → 14.66 m).
##
## Karakter ekranda yalnız %13.2 kaplıyordu; rakip dövüş/yıkım oyunlarında bu
## oran %16–18'dir. AMA yukarıdaki gerekçe geçerliliğini KORUYOR: kamerayı
## eskiye (8.6/9.8 → 13.04 m) çekmek gövde çakışmasını geri getirirdi. Bu yüzden
## yaklaşma yalnız %6 ile sınırlı tutuldu — 14.66 m, sorunlu 13.04 m'nin belirgin
## üstünde. Büyütmenin asıl payı figür ölçeğinden alındı
## (bkz. entities/player_controller.gd), çünkü oyuncuyu büyütmek kalabalığın
## birbirine girmesine hiç etki etmez.
@export var offset := Vector3(0.0, 9.8, 10.9)
@export var follow_speed := 6.0
@export var trauma_decay := 1.6

var _target: Node3D
var _trauma := 0.0
var _fov_kick := 0.0
var _base_fov := 75.0

func _ready() -> void:
	add_to_group("camera_rig")
	rotation_degrees = Vector3(-42.0, 0.0, 0.0)
	fov = 68.0
	# (4) mobile: the default 4km far plane rasterizes the WHOLE city every
	# frame — 160m + dense fog draws only the visible block
	far = 160.0 if DeviceProfile.is_mobile() else 400.0
	current = true
	_base_fov = fov

func set_target(t: Node3D) -> void:
	_target = t
	if t:
		global_position = t.global_position + offset

# Back-compat: existing call sites use shake(amount).
func shake(amount: float) -> void:
	add_trauma(amount)

func add_trauma(amount: float) -> void:
	_trauma = minf(_trauma + amount, 1.0)

func fov_kick(deg: float) -> void:
	_fov_kick = maxf(_fov_kick, deg)

func _process(delta: float) -> void:
	if _target:
		var goal: Vector3 = _target.global_position + offset
		global_position = global_position.lerp(goal, clampf(follow_speed * delta, 0.0, 1.0))

	var s := _trauma * _trauma # trauma² (Nystrom)
	if s > 0.0001:
		h_offset = randf_range(-1.0, 1.0) * s * 0.6
		v_offset = randf_range(-1.0, 1.0) * s * 0.6
		rotation.z = randf_range(-1.0, 1.0) * s * 0.06
	else:
		h_offset = 0.0
		v_offset = 0.0
		rotation.z = 0.0
	_trauma = maxf(_trauma - trauma_decay * delta, 0.0)

	fov = _base_fov + _fov_kick
	_fov_kick = lerpf(_fov_kick, 0.0, clampf(delta * 8.0, 0.0, 1.0))
