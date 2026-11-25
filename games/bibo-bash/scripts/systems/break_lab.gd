extends RefCounted
class_name BreakLab
## MALZEME LABORATUVARI — kırılan her nesnenin KENDİ malzemesine göre dağılması.
##
## KAPATTIĞI ŞİKÂYET: "kırmanın bir anlamı yok, eğlence faktörü eksik."
## ÖLÇÜLDÜ (kod okumasıyla, `breakable_prop.gd::_spawn_debris` eski hâli):
##   · TEK enkaz profili vardı: `debris_count` adet 0.30 m KÜP, hepsi propun `tint` rengiyle
##   · saçılma her malzemede aynı: yatay ±3.0, dikey 3.0–6.0, dönüş yok, yerçekimi aynı
##   · ses tek banktan geliyordu (`break_wood`) — cam da ahşap gibi çıtırdıyordu
##   Yani 167 kırılabilir kaydı, 26 model ve 8 farklı renk vardı ama KIRILMA ANI 1 çeşitti.
##   Oyuncunun gözünde bir cam vitrin ile bir beton blok tamamen aynı olayı üretiyordu.
##
## RAKİP ARAŞTIRMASI (ticari yıkım oyunları nasıl çözüyor):
##   · Control: proplar malzemeyle ETİKETLENİR (metal/beton/ahşap) ve çarpmada malzemeye
##     özel efekt oynatılır; kırılma anındaki geçişi bir parçacık patlaması ÖRTER.
##   · Teardown: motorda 7 malzeme (ahşap, metal, cam, plastik, taş, yaprak, toprak) ve
##     her biri için 3 BOYUTTA çarpma/kırılma sesi, her boyutta birden çok varyant.
##   Buradan alınan iki kural: (1) malzeme bir ETİKET olmalı, görsel+ses+fizik onu izlemeli;
##   (2) kırılma anı MUTLAKA bir parçacık patlamasıyla örtülmeli, yoksa nesnenin yok oluşu
##       "silinme" gibi görünür.
##
## MİMARİ — İKİ KANAL:
##   1) İRİ PARÇALAR (`chunks`): okunabilir, fizikli, yere düşüp yuvarlanan gövdeler.
##      Sayısı azdır ama gözün takip ettiği şey budur.
##   2) İNCE SAÇILMA (`fine`): toz/kıvılcım/su zerresi — CPUParticles3D. Ucuzdur, kırılma
##      anındaki model→enkaz geçişini örter (Control'ün kuralı).
## Tek kanal yetmiyor: yalnız parçacık kullanınca kırılma "duman" gibi kalıyor, yalnız
## iri parça kullanınca nesnenin yok oluşu çıplak görünüyor.
##
## FİZİK KATMANI: enkaz `collision_layer = 8`, `collision_mask = 1`.
## NEDEN: eski enkaz varsayılan katmandaydı (1/1) ve her parça HER parçayla çarpışma çifti
## kuruyordu. 12 parçalı bir kırılmada 66 çift, art arda 5 kırılmada 1770 çift olur.
## Enkazın birbirini itmesi görsel olarak hiçbir şey katmaz; yere düşmesi katar. Bu yüzden
## enkaz yalnız DÜNYAYI (katman 1) görür, kimse enkazı görmez → çift sayısı N²'den N'e iner.

const LAYER_DEBRIS := 8
const MASK_WORLD := 1

## Malzeme profilleri. Her alan bir GÖZLE AYIRT EDİLEBİLİR fark üretmek için var;
## "biraz farklı" olan alan buraya konmadı, çünkü oyuncu onu göremez.
##
## Alanlar:
##   chunks      iri parça sayısı        · shape/size  parça geometrisi
##   scatter     saçılma deseni adı      · h_spd/v_spd yatay/dikey hız aralığı
##   spin        açısal hız aralığı      · grav        yerçekimi çarpanı
##   bounce/fric fiziksel karakter       · life        sahnede kalma süresi
##   fine        ince saçılma (parçacık) · palette     parça renk paleti
##   tint_mix    prop renginin parçaya karışma oranı (0 = malzeme rengi baskın)
##   sfx         kırılma ses bankası     · charge      YIKIM GÜCÜ katkısı
##   impulse     ImpactFeedback şiddeti  · label       Türkçe malzeme adı (HUD/pop için)
const PROFILES := {
	# CAM — hızlı, YATAY, çok sayıda ince kıymık. Yerçekimi düşük tutulmadı; asıl
	# imza YATAY YAYILMA: cam kırıldığında parçalar yukarı değil DIŞARI fırlar.
	# Sekme yüksek (0.42) — kıymıklar zeminde çınlayarak kayar.
	"glass": {
		"label": "CAM", "shape": "shard", "size": Vector3(0.30, 0.34, 0.035),
		"chunks": 14, "scatter": "radial_flat", "h_spd": Vector2(5.5, 9.5), "v_spd": Vector2(0.8, 3.0),
		"spin": Vector2(6.0, 16.0), "grav": 1.15, "bounce": 0.42, "fric": 0.15, "life": 2.6,
		"palette": ["#DFF7FF", "#B4E8F7", "#EAFBFF", "#8FD9EE"], "tint_mix": 0.15,
		"fine": {"amount": 26, "life": 0.5, "spd": Vector2(4.0, 9.0), "spread": 88.0,
			"grav": -3.0, "size": 0.05, "mesh": "flat"},
		"sfx": "break_glass", "charge": 6, "impulse": 5.5,
	},
	# AHŞAP — uzun ÇUBUK parçalar, güçlü TAKLA. İmza: dönme. Tahta parçası havada döner,
	# cam kıymığı dönmez. Sayı orta, sekme düşük (tahta zemine "tak" diye yapışır).
	"wood": {
		"label": "AHŞAP", "shape": "plank", "size": Vector3(0.62, 0.11, 0.18),
		"chunks": 9, "scatter": "tumble", "h_spd": Vector2(2.4, 5.2), "v_spd": Vector2(3.4, 6.4),
		"spin": Vector2(9.0, 22.0), "grav": 1.0, "bounce": 0.12, "fric": 0.8, "life": 3.4,
		"palette": ["#A9793F", "#8C6033", "#C4934F", "#6E4A26"], "tint_mix": 0.25,
		"fine": {"amount": 18, "life": 0.55, "spd": Vector2(2.0, 5.0), "spread": 70.0,
			"grav": -8.0, "size": 0.07, "mesh": "round"},
		"sfx": "break_wood", "charge": 8, "impulse": 5.0,
	},
	# METAL — az sayıda EĞİK LEVHA, çok sekme, uzun ömür. İmza: ZIPLAYARAK takırdama.
	# Beş parça bilerek: metal ufalanmaz, EZİLİR ve levhalar ayrılır.
	"metal": {
		"label": "METAL", "shape": "panel", "size": Vector3(0.42, 0.055, 0.34),
		"chunks": 6, "scatter": "clatter", "h_spd": Vector2(3.0, 6.0), "v_spd": Vector2(4.0, 7.5),
		"spin": Vector2(4.0, 12.0), "grav": 1.25, "bounce": 0.55, "fric": 0.35, "life": 4.0,
		"palette": ["#B8C0CC", "#939CA9", "#D6DCE4", "#7A828E"], "tint_mix": 0.2,
		"fine": {"amount": 22, "life": 0.4, "spd": Vector2(5.0, 10.0), "spread": 60.0,
			"grav": -10.0, "size": 0.045, "mesh": "round"},
		"sfx": "break_metal", "charge": 14, "impulse": 7.5,
	},
	# BETON/TAŞ — AZ ama İRİ blok, alçak yay, ağır. İmza: yavaş ve hantal düşüş.
	# Yerçekimi 1.6 — beton parçası "havada asılı kalmaz". Toz bulutu en yoğun burada.
	"stone": {
		"label": "BETON", "shape": "chunk", "size": Vector3(0.40, 0.36, 0.38),
		"chunks": 7, "scatter": "heavy", "h_spd": Vector2(1.6, 3.6), "v_spd": Vector2(2.4, 4.4),
		"spin": Vector2(2.0, 7.0), "grav": 1.6, "bounce": 0.06, "fric": 1.0, "life": 4.5,
		"palette": ["#B7B2A8", "#9C978C", "#CBC6BB", "#837E74"], "tint_mix": 0.18,
		"fine": {"amount": 34, "life": 0.9, "spd": Vector2(1.2, 3.6), "spread": 96.0,
			"grav": -1.5, "size": 0.11, "mesh": "round"},
		"sfx": "break_stone", "charge": 16, "impulse": 8.5,
	},
	# PLASTİK — küçük, ZIPZIP seken, doygun renkli parçalar. İmza: yüksek sekme (0.7)
	# ve dik fırlama. Oyuncak kimliğine en yakın malzeme; renkte prop tonu baskın (0.6).
	"plastic": {
		"label": "PLASTİK", "shape": "bit", "size": Vector3(0.22, 0.20, 0.22),
		"chunks": 11, "scatter": "pop", "h_spd": Vector2(2.6, 5.6), "v_spd": Vector2(5.0, 8.5),
		"spin": Vector2(7.0, 18.0), "grav": 0.95, "bounce": 0.7, "fric": 0.25, "life": 3.0,
		"palette": ["#FF6B57", "#57E3FF", "#FFC857", "#B8FF65"], "tint_mix": 0.6,
		"fine": {"amount": 20, "life": 0.45, "spd": Vector2(3.0, 7.0), "spread": 100.0,
			"grav": -6.0, "size": 0.06, "mesh": "round"},
		"sfx": "break_plastic", "charge": 7, "impulse": 4.5,
	},
	# KARTON — geniş YASSI levha, çok düşük yerçekimi (0.45) ve yavaş hız. İmza: SÜZÜLME.
	# Karton kutu patladığında kapaklar havada asılı kalıp savrularak iner; bu tek başına
	# malzemeyi ayırt ettiren en güçlü ipucu.
	"cardboard": {
		"label": "KARTON", "shape": "flake", "size": Vector3(0.38, 0.03, 0.32),
		"chunks": 10, "scatter": "flutter", "h_spd": Vector2(1.8, 4.2), "v_spd": Vector2(2.6, 5.0),
		"spin": Vector2(5.0, 13.0), "grav": 0.45, "bounce": 0.08, "fric": 0.9, "life": 4.2,
		"palette": ["#C79A5E", "#B0834A", "#DDB47A", "#95693A"], "tint_mix": 0.3,
		"fine": {"amount": 14, "life": 0.7, "spd": Vector2(1.4, 3.4), "spread": 80.0,
			"grav": -2.0, "size": 0.08, "mesh": "flat"},
		"sfx": "break_cardboard", "charge": 5, "impulse": 3.5,
	},
	# YİYECEK — çok sayıda KÜÇÜK YUVARLAK, sekmeyen, yere yapışan posa. İmza: ŞAPIRTI.
	# Renk tamamen propun kendi renginden gelir (tint_mix 0.85): karpuz kırmızı, muz sarı
	# saçılır. Bu, market bölgesinde kırmanın komik tarafını taşıyan tek şey.
	"produce": {
		"label": "YİYECEK", "shape": "pulp", "size": Vector3(0.18, 0.15, 0.18),
		"chunks": 13, "scatter": "splat", "h_spd": Vector2(2.2, 5.0), "v_spd": Vector2(2.6, 5.2),
		"spin": Vector2(3.0, 9.0), "grav": 1.1, "bounce": 0.05, "fric": 1.0, "life": 3.0,
		"palette": ["#FF8A5C", "#FFD166", "#FF6B7A", "#B8FF65"], "tint_mix": 0.85,
		"fine": {"amount": 24, "life": 0.5, "spd": Vector2(2.4, 6.0), "spread": 92.0,
			"grav": -7.0, "size": 0.06, "mesh": "round"},
		"sfx": "break_soft", "charge": 4, "impulse": 4.0,
	},
	# BİTKİ — geniş yassı YAPRAK, en düşük yerçekimi (0.35), en geniş saçılma.
	# İmza: bulut gibi havada kalıp yavaşça inen yeşil dalga.
	"foliage": {
		"label": "BİTKİ", "shape": "leaf", "size": Vector3(0.28, 0.30, 0.02),
		"chunks": 15, "scatter": "flutter", "h_spd": Vector2(2.0, 4.6), "v_spd": Vector2(2.4, 4.6),
		"spin": Vector2(6.0, 15.0), "grav": 0.35, "bounce": 0.05, "fric": 1.0, "life": 4.4,
		"palette": ["#5FBF4A", "#4A9E38", "#8CE05A", "#3D7F2E"], "tint_mix": 0.35,
		"fine": {"amount": 16, "life": 0.8, "spd": Vector2(1.6, 4.0), "spread": 110.0,
			"grav": -1.8, "size": 0.07, "mesh": "flat"},
		"sfx": "break_leaf", "charge": 5, "impulse": 3.5,
	},
}

## Bilinmeyen malzeme adı gelirse hangi profil kullanılır.
const FALLBACK := "wood"

static func materials() -> Array:
	return PROFILES.keys()

## Model dosyasının adından malzemeyi çıkarır.
##
## NEDEN GEREKLİ: sekiz malzemelik bu enkaz sistemi yazılmış ama HİÇBİR YERDEN
## ÇAĞRILMIYORDU (`shatter` çağrısı depoda tek bir yerde bile yoktu).
## `BreakableProp._spawn_debris()` kendi genel yolunu kullanıyor, her prop için
## aynı 0.3³ küpten `debris_count` tane üretiyordu. Kullanıcının "her prop aynı
## enkaz veriyor, kırmanın anlamı yok" şikâyetinin birebir kaynağı buydu:
## çeşitlilik yazılmıştı ama bağlanmamıştı.
##
## Proplar GLB model yoluyla tanımlandığı için malzeme en güvenilir biçimde
## dosya adından okunur; ayrı bir veri tablosu tutmak iki kaynağın birbirinden
## kayması riskini getirir.
const MODEL_MATERIAL := [
	# SIRA KRİTİK. İlk sürümde genel anahtarlar öndeydi ve "car" (araç için
	# konmuştu) "CARdboardBoxClosed" içinde eşleşiyordu: karton kutu METAL
	# sınıflanıyordu. Kısa ve başka sözcüğün içine gömülebilen anahtarlar
	# ("car", "tv") kaldırıldı; malzemeye ÖZGÜ anahtarlar en öne alındı.
	["cardboard", ["cardboard", "carton", "parcel", "package"]],
	# STONE, FOLIAGE'DAN ÖNCE: "planter" içinde "plant" var. Bitki anahtarı önce
	# denenirse SAKSI da bitki sayılır ve beton kırılması yaprak gibi savrulur.
	# Daha uzun/özel anahtar daha genel olanın önünde gelmeli.
	["stone", ["planter", "statue", "pillar", "wall", "rock", "brick", "column",
			   "fountain", "bollard", "curb", "concrete", "monument", "gravestone"]],
	["foliage", ["plant", "tree", "bush", "hedge", "flower", "grass", "leaf",
				 "palm", "shrub", "fern", "cactus"]],
	["produce", ["fruit", "vegetable", "melon", "apple", "banana", "cake",
				 "pizza", "burger", "donut", "bread", "food"]],
	["glass", ["window", "mirror", "screen", "monitor", "television", "bottle",
			   "vending", "arcade", "display", "lamp", "light", "neon", "glass",
			   "jar", "aquarium"]],
	["metal", ["bin", "barrel", "pipe", "fence", "cabinet", "locker", "vehicle",
			   "truck", "machine", "trolley", "sign", "girder", "beam", "tank",
			   "radiator", "grill", "sedan", "van", "scooter", "bike",
			   "hydrant", "toolbox", "safe",
			   # ÇÖP KUTUSU: "trashcan" hiçbir anahtara uymuyordu ve varsayılana
			   # (ahşap) düşüyordu — metal bir kutu tahta gibi parçalanıyordu.
			   # Eşleşmeyen her ad sessizce varsayılana düşer; bu yüzden test
			   # bilinen dosya adlarını sabitliyor.
			   "trash", "dumpster", "waste", "garbage", "recycl"]],
	["wood", ["chair", "desk", "table", "bench", "shelf", "crate", "pallet",
			  "door", "stool", "bookcase", "wardrobe", "bed", "cabinetwood",
			  "barrelwood", "fencewood", "log", "plank"]],
	["plastic", ["toy", "cone", "bucket", "container", "cooler", "crateplastic",
				 "case", "tub", "basket"]],
]


static func guess_material(model_path: String) -> String:
	var f: String = model_path.get_file().to_lower()
	# SIRA ÖNEMLİ: "cardboardBoxClosed" hem "cardboard" hem "box" içeriyor;
	# ama "toolbox" metal olmalı. Bu yüzden malzemeye özgü anahtarlar
	# (cardboard, plant) genel olanlardan (box, case) ÖNCE denenir.
	for pair in MODEL_MATERIAL:
		for key in pair[1]:
			if f.find(String(key)) >= 0:
				return String(pair[0])
	return FALLBACK


static func profile(mat: String) -> Dictionary:
	return PROFILES.get(mat, PROFILES[FALLBACK])

static func label_of(mat: String) -> String:
	return String(profile(mat).get("label", "?"))

## Bir kırılmanın TAM enkazını üretir (iri parçalar + ince saçılma) ve parça sayısını döner.
## `boost`: ANA HEDEF gibi büyük nesnelerde parça sayısını ve hızı çarpar.
static func shatter(parent: Node, origin: Vector3, box: Vector3, mat: String,
		tint: Color, boost := 1.0) -> int:
	if parent == null or not is_instance_valid(parent):
		return 0
	var pr := profile(mat)
	var tree := parent.get_tree()
	if tree == null:
		return 0
	# Nesne ne kadar büyükse parça o kadar iri: 1 m'lik kasa ile 2.5 m'lik oyun makinesi
	# aynı boy enkaz üretirse büyük nesne "içi boşmuş" gibi görünür.
	var bulk: float = clampf(pow(box.x * box.y * box.z, 1.0 / 3.0), 0.55, 2.2)
	var n: int = maxi(3, int(round(float(pr["chunks"]) * boost)))
	var rng := RandomNumberGenerator.new()
	for i in n:
		_chunk(parent, tree, origin, box, pr, tint, bulk, boost, rng)
	_fine(parent, tree, origin, pr, tint, bulk)
	return n

static func _chunk(parent: Node, tree: SceneTree, origin: Vector3, box: Vector3,
		pr: Dictionary, tint: Color, bulk: float, boost: float, rng: RandomNumberGenerator) -> void:
	var d := RigidBody3D.new()
	d.collision_layer = LAYER_DEBRIS
	d.collision_mask = MASK_WORLD
	var pm := PhysicsMaterial.new()
	pm.bounce = float(pr["bounce"])
	pm.friction = float(pr["fric"])
	d.physics_material_override = pm
	d.gravity_scale = float(pr["grav"])
	# Yassı parçalar (cam kıymığı, yaprak, karton) HAFİF olmalı ki hava direnci varmış gibi
	# yavaşlasınlar; iri beton bloğu ağır olmalı ki yere "güm" diye otursun.
	d.mass = clampf(bulk * float(pr["grav"]), 0.2, 4.0)
	d.linear_damp = 0.6 if float(pr["grav"]) < 0.6 else 0.05

	var size: Vector3 = (pr["size"] as Vector3) * bulk * rng.randf_range(0.75, 1.3)
	var shape_kind := String(pr["shape"])
	var mi := MeshInstance3D.new()
	var col := CollisionShape3D.new()
	if shape_kind == "pulp":
		var sm := SphereMesh.new()
		sm.radius = size.x * 0.5
		sm.height = size.y
		sm.radial_segments = 7
		sm.rings = 4
		mi.mesh = sm
		var ss := SphereShape3D.new()
		ss.radius = size.x * 0.5
		col.shape = ss
	elif shape_kind == "shard" or shape_kind == "leaf":
		# PrismMesh: üçgen kesit. Cam kıymığı ve yaprak DÜZ DÖRTGEN DEĞİL — sivri uçlu.
		# Küp enkazdan ayrılmanın en ucuz yolu siluetin kendisini değiştirmek.
		var prm := PrismMesh.new()
		prm.size = size
		mi.mesh = prm
		var bs := BoxShape3D.new()
		bs.size = size
		col.shape = bs
	else:
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		var bs2 := BoxShape3D.new()
		bs2.size = size
		col.shape = bs2

	var pal: Array = pr["palette"]
	var base := Color(String(pal[rng.randi() % pal.size()]))
	var mat := StandardMaterial3D.new()
	mat.albedo_color = base.lerp(tint, float(pr["tint_mix"]))
	mat.roughness = 0.35 if String(pr["sfx"]) == "break_glass" else 0.9
	if shape_kind == "shard":
		# Cam kendi ışığını taşır: kırılan vitrin karanlıkta bile parlar.
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = 0.45
	mi.set_surface_override_material(0, mat)
	d.add_child(col)
	d.add_child(mi)
	parent.add_child(d)

	# --- SAÇILMA DESENİ ---
	var ang := rng.randf() * TAU
	var h: float = rng.randf_range((pr["h_spd"] as Vector2).x, (pr["h_spd"] as Vector2).y) * boost
	var v: float = rng.randf_range((pr["v_spd"] as Vector2).x, (pr["v_spd"] as Vector2).y) * boost
	var start := origin
	match String(pr["scatter"]):
		"radial_flat":
			# Cam: nesnenin YÜZEYİNDEN dışa doğru — merkezden değil, kabuktan çıkar.
			start += Vector3(cos(ang), 0.0, sin(ang)) * box.x * 0.45 + Vector3.UP * rng.randf_range(0.0, box.y * 0.6)
		"heavy":
			# Beton: parçalar nesnenin TABANINDA doğar, yığılarak çöker.
			start += Vector3(cos(ang), 0.0, sin(ang)) * box.x * 0.25 + Vector3.UP * rng.randf_range(0.0, box.y * 0.35)
		"splat":
			start += Vector3(cos(ang), 0.0, sin(ang)) * box.x * 0.3 + Vector3.UP * box.y * 0.5
		_:
			start += Vector3(rng.randf_range(-0.35, 0.35), rng.randf_range(0.1, 0.6), rng.randf_range(-0.35, 0.35)) * bulk
	d.global_position = start
	d.linear_velocity = Vector3(cos(ang) * h, v, sin(ang) * h)
	var sp: Vector2 = pr["spin"]
	d.angular_velocity = Vector3(rng.randf_range(-sp.y, sp.y), rng.randf_range(-sp.x, sp.x),
		rng.randf_range(-sp.y, sp.y))
	d.rotation = Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU)

	# ÖMÜR SONU: ANİDEN YOK OLMAK göze batıyor. Parça önce küçülür, sonra silinir —
	# 0.45 sn'lik küçülme "temizlendi" hissi verir, "kayboldu" hissi vermez.
	var life := float(pr["life"]) * rng.randf_range(0.8, 1.2)
	var t := tree.create_timer(life)
	t.timeout.connect(func() -> void:
		if not is_instance_valid(d):
			return
		var tw := d.create_tween()
		tw.tween_property(mi, "scale", Vector3.ZERO, Hareket.sure("solma")) \
			.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
		tw.tween_callback(func() -> void:
			if is_instance_valid(d):
				d.queue_free()))

## İNCE SAÇILMA — kırılma anındaki model→enkaz geçişini ÖRTEN parçacık patlaması.
## Control'ün kuralı: "kırılınca bir parçacık efekti oynatılır ve geçişi örter."
## Malzemeye göre üç eksende ayrışır: MİKTAR, YÖN (yerçekimi işareti) ve BİÇİM (yassı/yuvarlak).
static func _fine(parent: Node, tree: SceneTree, origin: Vector3, pr: Dictionary,
		tint: Color, bulk: float) -> void:
	var f: Dictionary = pr["fine"]
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = true
	p.explosiveness = 0.95
	p.local_coords = false
	p.amount = int(f["amount"])
	p.lifetime = float(f["life"])
	p.initial_velocity_min = (f["spd"] as Vector2).x
	p.initial_velocity_max = (f["spd"] as Vector2).y
	p.spread = float(f["spread"])
	p.gravity = Vector3(0.0, float(f["grav"]), 0.0)
	p.direction = Vector3.UP
	p.scale_amount_min = 0.7 * bulk
	p.scale_amount_max = 1.5 * bulk
	var pal: Array = pr["palette"]
	var col := Color(String(pal[0])).lerp(tint, float(pr["tint_mix"]))
	p.mesh = _fine_mesh(String(f["mesh"]), float(f["size"]), col)
	parent.add_child(p)
	p.global_position = origin
	var tm := tree.create_timer(float(f["life"]) + 0.8)
	tm.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())

static func _fine_mesh(kind: String, size: float, col: Color) -> Mesh:
	var m: PrimitiveMesh
	if kind == "flat":
		var q := QuadMesh.new()
		q.size = Vector2(size * 2.0, size * 2.0)
		m = q
	else:
		var s := SphereMesh.new()
		s.radius = size
		s.height = size * 2.0
		s.radial_segments = 5
		s.rings = 3
		m = s
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 0.55
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if kind == "flat":
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material = mat
	return m
