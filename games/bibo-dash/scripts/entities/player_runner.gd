extends Node3D
class_name PlayerRunner
## Auto-running Bibo: 3 lanes, swipe/keys to steer, jump to clear obstacles.
## Pure kinematic math — no physics bodies, mobile-cheap by construction.

signal hp_changed(hp: int, max_hp: int)
signal downed

const LANES := [-2.2, 0.0, 2.2]

@export var max_hp := 3

var speed := 8.0
var speed_cap := 17.0   # Turbo perki yükseltir

## ── BİNEK ÇARPANLARI ───────────────────────────────────────────────────────
## Binek sistemi yeni mekanik icat etmiyor; var olan iki değeri ölçekliyor.
## Varsayılan 1.0: binek yoksa davranış birebir eskisi gibi kalır.
var binek_hiz := 1.0
var binek_ziplama := 1.0
var _fly_t := 0.0       # ROKET: sokağın üstünde süzülme süresi
var lane := 1
## Zıplama yüksekliği çarpanı — "yay" gücü ve "zipla" pasifi buradan geçer.
## Tek yerden geçmesi şart: iki ayrı çarpan noktası, ikisinin sessizce
## ayrışmasına davetiyedir.
var zipla_carpan := 1.0
## Kayma süresi çarpanı — "kay_sure" pasifi buradan geçer.
var kay_carpan := 1.0
var distance := 0.0
var fever := false          # FEVER: faster, invincible, magnetic — the Dash hook
var _y_vel := 0.0
var _hp := 3
var _iframe := 0.0
var _down := false
var _slide_t := 0.0
## RIG TAKASI — tek satır.
##
## `BiboRig` (kod-çizimi küreler, animasyon yok) yerine `HumanRig` (gerçek
## modellenmiş, 65 kemikli, 43 anahtarlanmış animasyon). İki sınıf AYNI
## arayüzü paylaşıyor, bu yüzden geçiş tek satır ve geri dönüş de tek satır.
## Beğenilmezse `USE_HUMAN` false yapılır, hiçbir şey bozulmaz.
## GERÇEK MODELLENMİŞ + ANİMASYONLU KARAKTER AÇIK.
##
## Görünmezlik sorunu çözüldü — üç ayrı kusur üst üste binmişti:
##   1. Yanlış paket seçilmişti (çıplak taban mesh yerine giyimli modüler set)
##   2. Blender dönüşümünde `export_apply=True` deri değiştiricisini uygulayıp
##      mesh'i düzleştiriyordu (AABB derinliği sıfır çıkıyordu)
##   3. ASIL SEBEP: FBX içe aktarımı malzemeleri `ALPHA_SCISSOR` moduna
##      koyuyordu; alfa eşiğin altında kalan piksel atılır ve mesh'in TAMAMI
##      yok olur. Hata yok, uyarı yok — sadece görünmez.
##
## Beğenilmezse `false` yapılır, `BiboRig` yerinde duruyor.
const USE_HUMAN := true
const HUMAN_RIG := preload("res://scripts/systems/human_rig.gd")
const TEMAS_GOLGE := preload("res://addons/umuty_engine/scripts/temas_golge.gd")
var _rig
## ANİMASYON ZANAATI — ezilme/gerilme, hazırlık, aşma, ikincil hareket.
##
## Rig şimdiye kadar yalnız POZ DEĞİŞTİRİYORDU ("koş" → "zıpla"). Canlı hissi
## pozlarda değil pozlar ARASINDA doğar; klasik animasyonun dört ilkesi burada
## eksikti. `AnimKit` bunları yay tabanlı olarak ekler: şiddet olayın gücünden
## gelir, elle yazılmış eğri tablosundan değil.
const ANIM_KIT := preload("res://addons/umuty_engine/scripts/anim_kit.gd")
var _anim
var _skin_id := ""

func _ready() -> void:
	add_to_group("player")
	_hp = max_hp
	apply_skin()
	_rig.set_state("run")
	_anim = ANIM_KIT.tak(_rig)
	if USE_HUMAN and _anim:
		# İNSAN FİGÜRÜ: ezilme/gerilme çok kısık. Anahtarlanmış animasyon
		# zaten hareketin çoğunu taşıyor; prosedürel katman yalnız VURGU olmalı.
		_anim.tavan = 0.11
	# İKİNCİL HAREKET: Bibo'nun anteni ve kolları gövdeyi GECİKMELİ takip eder.
	# Tek başına bu, hareketsiz dururken bile modeli canlı gösterir.
	for ad in ["Antenna", "Anten", "ArmL", "ArmR", "Ear", "Kulak"]:
		var n: Node = _rig.find_child(ad, true, false)
		if n is Node3D:
			_anim.ikincil_ekle(n as Node3D, 0.10 if ad.begins_with("A") else 0.15, 1.1)
	hp_changed.emit(_hp, max_hp)

func _process(delta: float) -> void:
	if _down:
		return
	var eff := speed * (1.4 if fever else 1.0)
	distance += eff * delta
	position.z -= eff * delta
	# slide: low profile under hurdles, comedic squash
	if _slide_t > 0.0:
		_slide_t -= delta
		# KAYMA ezilmesi artık yay üzerinden: sabit `lerp` hedefe yaklaşıp
		# orada kilitleniyordu, yani aşma ve geri yaylanma yoktu.
		if _anim:
			_anim.durt(-2.4 * delta * 60.0)
	# lane steering (eased)
	var onceki_x := position.x
	position.x = lerpf(position.x, LANES[lane], clampf(delta * 10.0, 0.0, 1.0))
	# YASLANMA VE İKİNCİL HAREKET: şerit değiştirirken gövde yana yaslanır,
	# anten gecikmeli takip eder. Hız vektörü buradan türetiliyor.
	if _anim:
		_anim.guncelle(delta, Vector3((position.x - onceki_x) / maxf(delta, 0.0001),
									  _y_vel, 0.0))
	# ROKET uçuşu: yüksekte süzül, bitince yumuşak düş
	if _fly_t > 0.0:
		_fly_t -= delta
		position.y = lerpf(position.y, 2.8, clampf(delta * 5.0, 0.0, 1.0))
		_y_vel = 0.0
		if _iframe > 0.0:
			_iframe -= delta
		# HIZ BİNEĞİ: tavanı da çarpanla yükseltir, yoksa binek tavana
		# çarpar ve etkisi görünmez olur.
		speed = minf(speed + delta * 0.25 * binek_hiz, speed_cap * binek_hiz)
		return
	# jump arc
	if position.y > 0.0 or _y_vel > 0.0:
		_y_vel -= 22.0 * delta
		# İNİŞ ŞİDDETİ İÇİN DÜŞÜŞ HIZI: `_y_vel` yere değdiği anda sıfırlandığı
		# için çarpma anındaki hız KAYBOLUYOR. Önceki kareyi saklamak şart.
		var carpma_hizi: float = _y_vel
		position.y = maxf(position.y + _y_vel * delta, 0.0)
		if position.y == 0.0:
			_y_vel = 0.0
			if _rig:
				_rig.set_state("run_fast" if fever else "run") # touch down: back to the bounce
			if _anim:
				# İNİŞ ŞİDDETİ DÜŞÜŞ HIZIYLA ORANTILI: küçük hoplama ile yüksek
				# düşüş aynı ezilmeyi verirse ivme okunmaz.
				_anim.in_(clampf(absf(carpma_hizi) / 12.0, 0.35, 1.8))
			Vfx.burst(get_parent(), global_position, Color("#F5F7FC"), "dust")
	if _iframe > 0.0:
		_iframe -= delta
	speed = minf(speed + delta * 0.25, speed_cap) # gentle ramp

func steer(dir: int) -> void:
	if _down:
		return
	lane = clampi(lane + dir, 0, 2)

func start_flight(secs: float) -> void:
	_fly_t = secs
	if _rig:
		_rig.set_state("jump")
	if _anim:
		_anim.zipla(1.0)
	Vfx.burst(get_parent(), global_position, Color("#FF6B57"), "spark")

func flying() -> bool:
	return _fly_t > 0.0

## Kalkan darbeyi yuttu: hasar yok, kısa dokunulmazlık + sarsıntı yarımı.
func shield_block() -> void:
	if OS.has_feature("mobile") and bool(SaveBus.get_value("haptic_on", true)):
		Input.vibrate_handheld(18)
	_iframe = 1.0
	get_tree().call_group("camera_rig", "add_trauma", 0.25)
	Vfx.burst(get_parent(), global_position + Vector3.UP, Color("#57E3FF"), "spark")

func jump() -> void:
	if _down or position.y > 0.0 or _fly_t > 0.0:
		return
	# ZIPLAMA BİNEĞİ: yay yüksekliği çarpanla ölçeklenir. Sabit 8.8 kalsaydı
	# "ziplama" etkisi veride var ama davranışta yok olurdu — testin
	# "ölü etki" diye yakaladığı durum.
	_y_vel = 8.8 * binek_ziplama * zipla_carpan
	if _rig:
		_rig.set_state("jump")
	if _anim:
		_anim.zipla(1.0)
	get_tree().call_group("world", "sfx_jump")

func airborne() -> bool:
	return position.y > 0.35

func slide() -> void:
	if _down or position.y > 0.0 or _fly_t > 0.0:
		return
	_slide_t = 0.55 * kay_carpan
	get_tree().call_group("world", "sfx_slide")

func sliding() -> bool:
	return _slide_t > 0.0

func take_hit() -> void:
	if OS.has_feature("mobile") and bool(SaveBus.get_value("haptic_on", true)):
		Input.vibrate_handheld(26)
	if _iframe > 0.0 or _down or fever: # fever = untouchable
		return
	_hp -= 1
	_iframe = 1.0
	hp_changed.emit(_hp, max_hp)
	get_tree().call_group("camera_rig", "add_trauma", 0.6)
	Vfx.burst(get_parent(), global_position + Vector3.UP, Color("#FF6B57"), "spark")
	if _hp <= 0:
		_down = true
		if _rig:
			_rig.set_state("down")
		downed.emit()

func is_down() -> bool:
	return _down

## Can ekle — "can" gücü ve "can" pasifi kullanır. Üst sınır da yükselir,
## yoksa güç hiçbir şey yapmaz (can zaten doluysa).
func can_ekle(adet: int) -> void:
	if adet <= 0:
		return
	max_hp += adet
	_hp = mini(_hp + adet, max_hp)
	hp_changed.emit(_hp, max_hp)


func hp() -> int:
	return _hp

## SEÇİLİ SKİN'İ UYGULA — her koşunun başında çağrılır.
## HATA: rig yalnız `_ready()`'de bir kez takılıyordu ve `PlayerRunner` sahne ömrü boyunca
## TEK KEZ yaratılıyor (`main.gd` _ready). Dükkândan skin değiştirmek hiçbir şey yapmıyor,
## değişiklik ancak oyuncu ÖLÜP sahne yeniden yüklendiğinde görünüyordu.
## Artık kayıttaki seçim her koşu başında yeniden okunur ve rig anında değiştirilir.
func apply_skin() -> void:
	var equipped := String(SaveBus.get_value("equipped", "character-a"))
	if _rig != null and _skin_id == equipped:
		return                        # zaten doğru skin — gereksiz yeniden kurma yok
	if _rig != null and is_instance_valid(_rig):
		_rig.queue_free()
	_skin_id = equipped
	# ÖLÇEK EKRANDAN AYARLANDI: Bibo 1.15'te doğruydu ama insan modeli farklı
	# boyda. 0.5 denendi — karakter yolda kaybolacak kadar küçük kaldı.
	#
	# 0.85 → 1.10: ölçüm, 0.85'in yeterli olmadığını gösterdi. Karakter ekran
	# yüksekliğinin yalnız %12.4'ünü kaplıyordu; Subway Surfers ve benzeri
	# koşu oyunlarında bu oran %18–22'dir. Kahraman ekranda küçükse oyuncu
	# ona bağlanmaz — bakış yola gider, karaktere değil.
	#
	# Büyütmenin İKİ kolu var ve ikisi de gerekliydi: kamerayı yaklaştırmak
	# (main.gd) ve figürü büyütmek. Yalnız kamerayla yapılamazdı — 6.6 m'nin
	# altına inince ±2.2'deki dış şeritler kadraj dışında kalıyor.
	#
	# ÇARPIŞMAYA ETKİSİ YOK: dash'te vuruş analitik ("aynı şerit + |Δz| < 0.8"),
	# görsel gövdeden okunmuyor. Ölçek burada tamamen kadraj meselesidir.
	_rig = HUMAN_RIG.attach(self, equipped, 1.10) if USE_HUMAN else BiboRig.attach(self, equipped, 1.15)
	# ── TEMAS GÖLGESİ ───────────────────────────────────────────
	# GL Compatibility'de `Decal` yok ve yönlü ışığın gölgesi bu
	# sahnelerde pratikte görünmüyor (bibo-market'te ölçüldü:
	# gölge_orani 0,015 — kadranın %1,5'i). Nesne zeminin
	# üstünde YÜZÜYOR görünüyordu. Disk `qa_zemin` grubuna girer:
	# figür–zemin sondası onu ZEMİN sayar, yoksa yüzey kendi
	# gölgesiyle kıyaslanır ve kontrast olduğundan iyi ölçülür.
	TEMAS_GOLGE.ekle(self)
	_rig.set_state("run")
	_anim = ANIM_KIT.tak(_rig)
	if USE_HUMAN and _anim:
		# İNSAN FİGÜRÜ: ezilme/gerilme çok kısık. Anahtarlanmış animasyon
		# zaten hareketin çoğunu taşıyor; prosedürel katman yalnız VURGU olmalı.
		_anim.tavan = 0.11
	# İKİNCİL HAREKET: Bibo'nun anteni ve kolları gövdeyi GECİKMELİ takip eder.
	# Tek başına bu, hareketsiz dururken bile modeli canlı gösterir.
	for ad in ["Antenna", "Anten", "ArmL", "ArmR", "Ear", "Kulak"]:
		var n: Node = _rig.find_child(ad, true, false)
		if n is Node3D:
			_anim.ikincil_ekle(n as Node3D, 0.10 if ad.begins_with("A") else 0.15, 1.1)
