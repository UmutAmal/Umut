extends CharacterBody3D
class_name NpcActor
## One data-driven NPC that switches AI by its archetype's `behavior` string.
## Behaviors: idle_flee, patrol_chase, ranged_throw, cleanup_racer,
## flying_orbit_buff, zone_defender. Hostile behaviours (patrol_chase,
## zone_defender) DO deal contact damage — 1 per 0.8 s per NPC, capped by the
## player's own 0.6 s i-frames. (Yorum eskiydi: "no damage dealt yet" yazıyordu.)
## (contact pressure comes later); everything here is movement + knockback reaction.

@export var behavior := "idle_flee"
@export var move_speed := 4.5
@export var hype_value := 20
@export var knockback := 1.0   # 1.0 = flies far, 0.4 = barely staggers
@export var tint := Color("#B8FF65")
## ── HANGİ RİG — MAĞAZA GÜVENLİĞİNİN TAŞIYICI ALANI ────────────────────────
## Arketip verisinden gelir ("robot" · "balon" · "sisme" · "kukla").
## Varsayılan bilerek "robot": alan unutulursa oyun İNSAN'a değil bir NESNEYE
## düşsün. Güvenli varsayılan, güvenli olmayan varsayılandan daha iyidir —
## eskiden varsayılan insandı ve tam da bu yüzden herkes insandı.
@export var rig_turu := "robot"

enum State { ACT, KNOCKED }

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 18.0)
var _state: State = State.ACT
var _knock_time := 0.0
var _player: Node3D
var _home := Vector3.ZERO
## (kaldırıldı: yörünge açısı — uçan/daire çizen davranış yere indirildi)
var _touch_cd := 0.0
var _wander_t := 0.0
var _wander_target := Vector3.ZERO
var _lod_t := 0.0
var _far := false

const HEDEF_RIG := preload("res://scripts/systems/hedef_rig.gd")
## Bu mesafeden uzaktaki yayanın animasyonu tümüyle kapatılır (bkz. _physics_process).
const ANIM_MESAFE := 30.0

var _rig: Node3D
## Yalnız uzaklık duraklatması için tutuluyor; animasyon SEÇİMİ `_rig` üzerinden.
var _anim: AnimationPlayer

func _ready() -> void:
	# KAMERAYA ÇOK YAKLAŞAN NPC KAYBOLUR.
	# Takip kamerası ile oyuncu arasına giren bir yaya tüm ekranı kaplıyor ve sahne
	# "iç içe geçmiş gövdeler" gibi okunuyordu (gerçek oyun videosunda görüldü).
	# `visibility_range_begin` nesneyi kameraya BU MESAFEDEN YAKINSA çizmez; böylece
	# önü kapatan yaya erir, uzaktaki kalabalık aynen kalır.
	for m in _meshes(self):
		m.visibility_range_begin = 4.2
		m.visibility_range_begin_margin = 1.4
		m.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_to_group("npc")
	_home = global_position
	# ── KALABALIK DA İNSAN ───────────────────────────────────────────────────
	#
	# Kalabalık `CharacterRig` (Kenney kutu figürleri) ile çiziliyordu, oyuncu
	# ise `HumanRig`. Ekranda yan yana durduklarında iki ayrı oyundan gelmiş
	# gibi görünüyorlardı — kameranın yakınlaştırılmasıyla bu, karedeki en göze
	# batan kusur hâline geldi.
	#
	# ÖLÇEK 1.1 → 1.05: kutu figürler insan modelinden kısaydı, ölçeği birebir
	# taşımak kalabalığı oyuncudan iri yapardı. Oyuncu 1.55'te; kalabalık
	# bilinçli olarak daha küçük, böylece kahraman kalabalıkta kaybolmaz.
	# ── KALABALIK NEDEN İNSAN RİG'İ KULLANIYOR — ÖLÇÜMLE ─────────────────────
	#
	# Bir ara bu kalabalığı ucuz blok figüre çevirip "insan rig'i kare hızını
	# 7 kat düşürüyor" sonucuna vardım. O SONUÇ YANLIŞTI ve nasıl yanlış
	# olduğu buraya yazılmayı hak ediyor:
	#
	# Ölçüm pencereli koşuda yapılmıştı. macOS arkada kalan pencerenin çizimini
	# kısıyor, bu yüzden AYNI yapılandırma bir koşuda 29,5 bir koşuda 7,5 FPS
	# veriyordu. Üstelik koşuların çoğu menüde takılıyordu: menüde ağaç
	# duraklatılıyor, hiçbir şey simüle edilmiyor ve ölçülen süre "oyun çok
	# hızlı" değil "oyun hiç çalışmıyor" demek oluyordu.
	#
	# Deterministik ölçüm (penceresiz CPU + çizim çağrısı sayımı) şunu verdi:
	#     CPU, blok kalabalık   →  6,9 ms/kare
	#     CPU, insan kalabalık  →  6,9 ms/kare      (FARK YOK)
	#     çizim, telefon, blok  →  1881
	#     çizim, telefon, insan →  2217             (+%18)
	# Ayrıca 40 insan 2145, 329 insan 2217: mesafe kırpma uzaktakileri zaten
	# eliyor, bu yüzden sayıyı sınırlamanın kazancı yok (+72 çağrı).
	#
	# Sonuç: kalabalık insan rig'inde KALIYOR. Görsel tutarlılık %18 çizim
	# maliyetine değer; sınırlama karmaşıklığı ise ölçülebilir kazanç vermiyor.
	# ── İNSAN RİG'İ KALDIRILDI — MAĞAZA RİSKİ VE MİZAH ────────────────────
	#
	# Burada her NPC'ye 11 gerçekçi insan modelinden biri takılıyordu:
	#     var kim := "character-%s" % char(97 + (randi() % 11))
	#     var rig := HUMAN_RIG.attach(self, kim, 1.05)
	#
	# Robot ve drone arketipleri DAHİL — yani "Sweeper Bot" da insan
	# görünüyordu. Üstelik `npc_bystander` savunmasız bir yayaydı ve ona
	# vurmak `cosmetics.json`'da `per_bop: 20` ile ÖDÜLLENDİRİLİYORDU.
	#
	# İki ayrı sorun: (a) McGraw & Warren iyicil-ihlal kuramı — gerçekçi bir
	# insanın acı çekmesi ihlali "iyicil" olmaktan çıkarır, oyuncu gülmez
	# rahatsız olur; (b) mağaza kurulları gerçekçi insana yönelik
	# ödüllendirilmiş şiddeti yaş sınırı yükselten etken sayar.
	#
	# Artık rig arketip verisinden geliyor ve hepsi açıkça CANSIZ:
	# robot manken · balon adam · şişme reklam figürü · kâğıt kukla.
	var rig := HEDEF_RIG.attach(self, rig_turu, 1.05)
	rig.position.y = -0.6      # kapsül merkezi → ayaklar zeminde
	_rig = rig
	# Prosedürel rig'in AnimationPlayer'ı yok; null denetimi zaten var.
	_anim = rig.player()

func take_hit(from: Vector3, power: float) -> void:
	var dir: Vector3 = global_position - from
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.FORWARD
	velocity = dir * power * 1.4 * knockback + Vector3.UP * 4.5 * knockback
	_state = State.KNOCKED
	_knock_time = 0.6
	# JETON DÜŞÜR — "bash" oyununun ana eylemi vatandaşa çarpmak; karşılığı olmalı.
	# ÖLÇÜLDÜ: hedef kilidi eklendikten sonra 40 sn'lik oturumda 15 yumruğun 15'i isabet
	# ediyordu ama stil cüzdanı 0'da kalıyordu — çünkü isabetlerin çoğu NPC'ye gidiyor ve
	# yalnız kırılabilir nesneler ödül düşürüyordu. Kalabalık 321 NPC'ye karşı çevrede
	# ~11 kırılabilir olduğu için oyuncu pratikte hiç ödül görmüyordu.
	StylePickup.drop(get_parent(), global_position, maxi(2, hype_value / 10))
	get_tree().call_group("hype", "register_bop", hype_value)
	get_tree().call_group("mission", "on_bop", global_position)

func _physics_process(delta: float) -> void:
	# distance activation: far NPCs cost ~nothing (big-city crowd stays cheap)
	_lod_t -= delta
	if _lod_t <= 0.0:
		_lod_t = 0.5
		if _player == null:
			_player = get_tree().get_first_node_in_group("player")
		var dist_p := global_position.distance_to(_player.global_position) if _player else 0.0
		_far = dist_p > 45.0
		if _anim:
			# ── `pause()` DEĞİL `active` — ÖLÇÜLMÜŞ FARK ────────────────────
			#
			# Burada `pause()`/`play()` vardı ve İŞE YARAMIYORDU. `pause()`
			# klibin ilerlemesini durdurur ama `AnimationPlayer` düğümü her
			# karede işlenmeye DEVAM EDER; iskelet pozu yine hesaplanır.
			# `active = false` düğümü tümüyle işlem dışı bırakır.
			#
			# Ölçüm (329 yaya, oyun içi):
			#     330 oynatıcı açık   → kare başına 315 ms, 2 FPS
			#     330 oynatıcı kapalı → kare başına  37 ms, 8 FPS
			# Yani animasyon tek başına kare süresinin %88'iydi.
			#
			# Eşik de 80 m'den 30 m'ye çekildi. 80 m, 480 m'lik şehirde
			# kalabalığın neredeyse tamamını "yakın" sayıyordu — iyileştirme
			# adı vardı, etkisi yoktu. 30 m'de figür ekranda avuç içi
			# kadar; donmuş poz ile hareketli poz ayırt edilmiyor.
			var yakin := dist_p <= ANIM_MESAFE
			if _anim.active != yakin:
				_anim.active = yakin
				if yakin and not _anim.is_playing():
					_anim.play()
	if _far:
		# ── UZAK NPC UCUZDUR AMA YERÇEKİMİNDEN MUAF DEĞİLDİR ────────────────
		#
		# Burada koşulsuz `return` vardı ve görünür bir hata üretiyordu:
		# yumrukla havalanan bir yaya, oyuncu 45 m uzaklaşır uzaklaşmaz
		# HAVADA DONUP KALIYORDU. Sonra oyuncu geri döndüğünde birden düşüyordu.
		# Şehirde asılı duran insanlar oyunun en göze batan saçmalığıydı.
		#
		# Ucuzluk PAHALI işi atlamaktan gelir: davranış seçimi, komşu taraması,
		# ayrışma, animasyon durumu. Düşmek pahalı değildir — bir çarpma testi.
		# Zaten yerdeki NPC hiç `move_and_slide` çağırmaz, yani kalabalığın
		# neredeyse tamamı için maliyet değişmez.
		if not is_on_floor():
			velocity.y -= _gravity * delta
			velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * delta)
			move_and_slide()
		return

	if not is_on_floor():
		velocity.y -= _gravity * delta

	match _state:
		State.KNOCKED:
			_knock_time -= delta
			velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 4.0)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 4.0)
			if _knock_time <= 0.0 and is_on_floor():
				_state = State.ACT
		_:
			_behave(delta)

	_apply_contact_damage(delta)
	_separate(delta)
	move_and_slide()
	_update_anim()

func _update_anim() -> void:
	# DURUM ARAYÜZÜ: `HumanRig.set_state` aynı durum tekrar verilirse erken
	# döner, bu yüzden her karede çağrılması sorun değil — klip baştan başlamaz.
	if _rig == null:
		return
	if _state == State.KNOCKED:
		_rig.set_state("down")     # komik yığılma
		return
	var h := Vector2(velocity.x, velocity.z).length()
	if h > 3.5:
		_rig.set_state("run_fast")
	elif h > 0.5:
		_rig.set_state("walk")
	else:
		_rig.set_state("idle")

func _is_hostile() -> bool:
	return behavior == "patrol_chase" or behavior == "zone_defender"

func _apply_contact_damage(delta: float) -> void:
	if _touch_cd > 0.0:
		_touch_cd -= delta
	if not _is_hostile() or _player == null or _state == State.KNOCKED:
		return
	if global_position.distance_to(_player.global_position) < 1.1 and _touch_cd <= 0.0:
		if _player.has_method("take_damage"):
			_player.take_damage(1)
			_touch_cd = 0.8

func _behave(delta: float) -> void:
	if not _player:
		_player = get_tree().get_first_node_in_group("player")
	var to_player := Vector3.ZERO
	var dist := 999.0
	if _player:
		to_player = _player.global_position - global_position
		to_player.y = 0.0
		dist = to_player.length()
	var flat := to_player.normalized() if dist > 0.01 else Vector3.ZERO

	match behavior:
		"idle_flee":
			if dist < 5.0:
				_move(-flat)
			else:
				# stroll around home so the town feels alive
				_wander_t -= delta
				if _wander_t <= 0.0:
					_wander_t = randf_range(2.5, 5.5)
					_wander_target = _home + Vector3(randf_range(-6.0, 6.0), 0.0, randf_range(-6.0, 6.0))
				var to_t := _wander_target - global_position
				to_t.y = 0.0
				if to_t.length() > 0.7:
					_move(to_t.normalized(), 0.45)
				else:
					_stop()
		"patrol_chase":
			if dist < 10.0:
				_move(flat)
			else:
				_stop()
		"ranged_throw":
			if dist < 4.0:
				_move(-flat)      # too close, back off
			elif dist > 9.0:
				_move(flat)       # too far, close in
			else:
				_stop()           # ideal spacing, would lob props
		"cleanup_racer":
			var mess := _nearest("breakable")
			if mess:
				var d := mess.global_position - global_position
				d.y = 0.0
				_move(d.normalized(), 1.4)
			else:
				_stop()
		"flying_orbit_buff":
			# ── ESKİDEN: HAVADA UÇAN VE DAİRE ÇİZEN VATANDAŞ ────────────────
			#
			# Bu davranış oyuncunun 7 m çevresinde 3 m YÜKSEKTE sürekli daire
			# çizdiriyordu — `velocity.y` doğrudan yazıldığı için yerçekimi de
			# hiç uygulanmıyordu. Kutu figürken "garip bir drone" gibi geçiştirilebilirdi;
			# insan modeline geçince ekranda HAVADA UÇAN İNSANLAR oldu. Şehir
			# meydanında geçen bir oyunda bu, oyunu ciddiyetsiz gösteren türden
			# bir kusur.
			#
			# YERİNE: MEYDAN KAMERAMANI. Aynı arketip (veri dosyaları bu adı
			# kullanıyor, kırmamak için ad korundu) artık YERDE duruyor ve
			# oyuncuyu belirli bir mesafeden çekiyor. Daire çizmiyor: konumunu
			# ARALIKLI olarak değiştiriyor. Sürekli teğetsel hız vermek yörünge
			# üretir ve göz bunu "dönüp duran adam" diye okur; ara ara yer
			# değiştirmek ise "iyi açı arayan kameraman" diye okunur.
			if _player:
				_wander_t -= delta
				if _wander_t <= 0.0:
					_wander_t = randf_range(1.6, 3.2)
					# oyuncunun etrafında rastgele bir açıda, 6–9 m uzakta yeni nokta
					var aci := randf() * TAU
					var uzak := randf_range(6.0, 9.0)
					_wander_target = _player.global_position \
						+ Vector3(cos(aci) * uzak, 0.0, sin(aci) * uzak)
				var d := _wander_target - global_position
				d.y = 0.0
				if d.length() > 1.0:
					_move(d.normalized(), 0.8)
				else:
					_stop()
			else:
				_stop()
		"zone_defender":
			var from_home := global_position - _home
			from_home.y = 0.0
			if dist < 4.5 and from_home.length() < 7.0:
				_move(flat)       # aggro within leash
			else:
				var back := _home - global_position
				back.y = 0.0
				if back.length() > 0.5:
					_move(back.normalized(), 0.8)
				else:
					_stop()
		_:
			_stop()

func _move(dir: Vector3, speed_mult: float = 1.0) -> void:
	velocity.x = dir.x * move_speed * speed_mult
	velocity.z = dir.z * move_speed * speed_mult
	if dir.length() > 0.1:
		look_at(global_position + Vector3(dir.x, 0.0, dir.z), Vector3.UP)

func _stop() -> void:
	velocity.x = move_toward(velocity.x, 0.0, move_speed)
	velocity.z = move_toward(velocity.z, 0.0, move_speed)

func _nearest(group: String) -> Node3D:
	var best: Node3D = null
	var best_d := 1.0e9
	for n in get_tree().get_nodes_in_group(group):
		if n is Node3D:
			var d: float = global_position.distance_to(n.global_position)
			if d < best_d:
				best_d = d
				best = n
	return best


## Alt ağaçtaki tüm çizilebilir düğümler.
func _meshes(n: Node) -> Array:
	var o := []
	if n is GeometryInstance3D:
		o.append(n)
	for c in n.get_children():
		o += _meshes(c)
	return o


## AYRIŞMA — kalabalık tek bir kaynaşmış yığın gibi görünüyordu.
##
## ÖLÇÜLDÜ: NPC görselinin genişliği 1.76 m (kollar dahil), çarpışma kapsülü ise
## 0.88 m'ydi. Kapsüller birbirine DEĞDİĞİNDE bile gövdeler ~0.9 m İÇ İÇE GİRİYORDU.
## 321 NPC üzerinde 1.4 m'den yakın çift sayısı:
##    başlangıç                          7 çift · en yakın 0.90 m
##    ayrışma (ivme olarak)              7 çift · en yakın 0.90 m   ← etkisiz
##    ayrışma (yönlendirme hızı)         3 çift · en yakın 1.00 m
##    + kapsül 0.44 → 0.58               0 çift · en yakın 1.68 m   ← çözüldü
##
## İLK SÜRÜM İVMEYDİ VE İŞE YARAMADI: `_behave()` her karede `velocity`yi sıfırdan
## yazdığı için küçük ivme katkısı bir sonraki karede siliniyordu. Ayrışma bir
## YÖNLENDİRME HIZI olmalı ve yürüme hızıyla aynı büyüklükte eklenmelidir.
##
## PERFORMANS: ilk sürüm her NPC için `get_nodes_in_group("npc")` çağırıyordu —
## 321 NPC × 321 karşılaştırma ≈ 100 bin mesafe hesabı + 321 dizi ayırma, kare
## 6.76 → 8.91 ms. Aşağıdaki UZAMSAL IZGARA kare başına BİR kez kurulur ve her NPC
## yalnız kendi hücresi + 8 komşusuna bakar.
## AYRIŞMA YARIÇAPI 2.5 → 1.5.
##
## 2.5 değeri KUTU FİGÜRÜN gövde genişliğine (1.76 m) göre seçilmişti. Kalabalık
## insan modeline geçtiğinde (bkz. `_ready`) gövde genişliği ~0.50 m'ye düştü;
## eski yarıçapı bırakmak yayaları birbirinden 2.5 m uzakta tutar ve kalabalık
## "aynı anda birbirinden kaçan yabancılar" gibi seyrek görünürdü. 1.5, yeni
## gövde genişliğinin üç katı — omuz omuza değil ama insan mesafesinde.
const SEP_RADIUS := 1.5
const SEP_FORCE := 3.0       # yürüme hızının katı olarak
const CELL := 2.0            # ızgara hücresi — SEP_RADIUS'tan büyük olmalı

static var _grid: Dictionary = {}
static var _grid_frame: int = -1

static func _key(p: Vector3) -> Vector2i:
	return Vector2i(int(floor(p.x / CELL)), int(floor(p.z / CELL)))

## Kare başına bir kez: tüm NPC'leri hücrelere dağıt.
static func _rebuild_grid(tree: SceneTree) -> void:
	var f := Engine.get_physics_frames()
	if _grid_frame == f:
		return
	_grid_frame = f
	_grid = {}
	for n in tree.get_nodes_in_group("npc"):
		var nd := n as Node3D
		if nd == null:
			continue
		var k := _key(nd.global_position)
		if not _grid.has(k):
			_grid[k] = []
		(_grid[k] as Array).append(nd)

func _separate(_delta: float) -> void:
	_rebuild_grid(get_tree())
	var push := Vector3.ZERO
	var hits := 0
	var base := _key(global_position)
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			var cell: Array = _grid.get(Vector2i(base.x + dx, base.y + dz), [])
			for other in cell:
				if other == self:
					continue
				var o := other as Node3D
				var d: Vector3 = global_position - o.global_position
				d.y = 0.0
				var dist: float = d.length()
				if dist < 0.001 or dist > SEP_RADIUS:
					continue
				push += d.normalized() * (1.0 - dist / SEP_RADIUS)
				hits += 1
				if hits >= 8:
					break
			if hits >= 8:
				break
		if hits >= 8:
			break
	if hits == 0:
		return
	push /= float(hits)
	velocity.x += push.x * move_speed * SEP_FORCE
	velocity.z += push.z * move_speed * SEP_FORCE
