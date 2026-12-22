extends RefCounted
class_name SceneComposer
const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")
## Composes a COHERENT, themed scene (real set-dressing with intent) instead of
## scattering random props. Returns {} for themes it doesn't handle yet, so the
## caller falls back to the generic tidy-grid ArenaBuilder.

const PROP_SCENE: PackedScene = preload("res://scenes/props/BreakableProp.tscn")
const NPC_SCENE: PackedScene = preload("res://scenes/npc/Bystander.tscn")
const CRATE := "res://assets/models/props/cardboardBoxClosed.glb"
const BIN := "res://assets/models/props/cardboardBoxOpen.glb"
const SHOP := "res://assets/models/buildings/building-type-m.glb"
const PRODUCE := ["apple", "banana", "orange", "bread", "tomato", "carrot", "pineapple"]

## Model palette: blueprint name -> our downloaded CC0 GLB + its collision box.
const MODEL_INFO := {
	"crate_closed": { "path": "res://assets/models/props/cardboardBoxClosed.glb", "box": Vector3(1.1, 0.9, 1.0) },
	"crate_open": { "path": "res://assets/models/props/cardboardBoxOpen.glb", "box": Vector3(0.9, 1.0, 0.9) },
	"chair": { "path": "res://assets/models/props/chairRounded.glb", "box": Vector3(0.8, 1.0, 0.8) },
	"lounge_chair": { "path": "res://assets/models/props/loungeChair.glb", "box": Vector3(1.0, 1.0, 1.0) },
	"desk": { "path": "res://assets/models/props/desk.glb", "box": Vector3(1.7, 0.9, 1.1) },
	"planter": { "path": "res://assets/models/props/planter.glb", "box": Vector3(1.1, 1.0, 1.1) },
	"plant_small": { "path": "res://assets/models/props/plantSmall1.glb", "box": Vector3(0.9, 1.0, 0.9) },
	"lamp_floor": { "path": "res://assets/models/props/lampRoundFloor.glb", "box": Vector3(0.5, 1.6, 0.5) },
	"apple": { "path": "res://assets/models/market/apple.glb", "box": Vector3(0.8, 0.8, 0.8) },
	"banana": { "path": "res://assets/models/market/banana.glb", "box": Vector3(0.8, 0.8, 0.8) },
	"orange": { "path": "res://assets/models/market/orange.glb", "box": Vector3(0.8, 0.8, 0.8) },
	"bread": { "path": "res://assets/models/market/bread.glb", "box": Vector3(0.8, 0.8, 0.8) },
	"tomato": { "path": "res://assets/models/market/tomato.glb", "box": Vector3(0.8, 0.8, 0.8) },
	"carrot": { "path": "res://assets/models/market/carrot.glb", "box": Vector3(0.8, 0.8, 0.8) },
	"pineapple": { "path": "res://assets/models/market/pineapple.glb", "box": Vector3(0.8, 0.9, 0.8) },
	"burger": { "path": "res://assets/models/market/burger.glb", "box": Vector3(0.8, 0.7, 0.8) },
	"pizza": { "path": "res://assets/models/market/pizza.glb", "box": Vector3(0.9, 0.4, 0.9) },
	"donut": { "path": "res://assets/models/market/donut.glb", "box": Vector3(0.7, 0.5, 0.7) },
	"cupcake": { "path": "res://assets/models/market/cupcake.glb", "box": Vector3(0.6, 0.7, 0.6) },
	"watermelon": { "path": "res://assets/models/market/watermelon.glb", "box": Vector3(0.9, 0.7, 0.9) },
	"sandwich": { "path": "res://assets/models/market/sandwich.glb", "box": Vector3(0.7, 0.6, 0.7) },
	"muffin": { "path": "res://assets/models/market/muffin.glb", "box": Vector3(0.6, 0.6, 0.6) },
	"soda_can": { "path": "res://assets/models/market/soda-can.glb", "box": Vector3(0.5, 0.7, 0.5) },
	"cake": { "path": "res://assets/models/market/cake-birthday.glb", "box": Vector3(0.8, 0.8, 0.8) },
	"bench": { "path": "res://assets/models/props/bench.glb", "box": Vector3(1.8, 0.6, 0.7) },
	"plant_small2": { "path": "res://assets/models/props/plantSmall2.glb", "box": Vector3(0.9, 1.0, 0.9) },
	"plant_small3": { "path": "res://assets/models/props/plantSmall3.glb", "box": Vector3(0.9, 1.1, 0.9) },
}

static func compose(parent: Node3D, arena_def: Dictionary, db: ContentDB) -> Dictionary:
	var theme := String(arena_def.get("theme", ""))
	if theme == "corner_market":
		return _market(parent, arena_def, db) # the handcrafted golden scene
	var bp := db.blueprint_for(theme)
	if not bp.is_empty():
		return _from_blueprint(parent, arena_def, db, bp)
	return {}

## Interpret a zone-grammar blueprint into a composed scene.
static func _from_blueprint(parent: Node3D, arena_def: Dictionary, db: ContentDB, bp: Dictionary) -> Dictionary:
	var size: Array = arena_def.get("size", [24.0, 24.0])
	var w: float = float(size[0]) if size.size() > 0 else 24.0
	var d: float = float(size[1]) if size.size() > 1 else 24.0
	var accent := Color(arena_def.get("accent_hex", "#FFC857"))
	var props := 0
	var npcs := 0

	var fac: Dictionary = bp.get("facade", {})
	if bool(fac.get("present", false)):
		_storefront(parent, Vector3(0.0, 0.0, -d * 0.5 + 2.0),
			Color(String(fac.get("awning_hex", "#FFC857"))),
			String(fac.get("label", "")),
			Color(String(fac.get("sign_hex", "#FF6B57"))))

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(bp.get("theme", "")))

	for e in bp.get("breakables", []):
		var info: Dictionary = MODEL_INFO.get(String(e.get("model", "")), {})
		if info.is_empty():
			continue
		var count := int(e.get("count", 1))
		var stacked := bool(e.get("stacked", false))
		var box: Vector3 = info["box"]
		for i in count:
			if DeviceProfile.is_mobile() and (i % 3 == 2):
				continue # mobile density trim: 1-in-3 props stays on the truck
			var p := _zone_pos(String(e.get("zone", "back")), w, d, i, count, stacked, rng)
			var y := 0.5 + (float(i) * box.y if stacked else 0.0)
			_breakable(parent, String(info["path"]), Vector3(p.x, y, p.y), box,
				int(e.get("health", 2)), int(e.get("hype", 50)),
				Color(String(e.get("tint_hex", "#57E3FF"))))
			props += 1

	for e in bp.get("dressing", []):
		var info: Dictionary = MODEL_INFO.get(String(e.get("model", "")), {})
		if info.is_empty():
			continue
		var count := int(e.get("count", 1))
		for i in count:
			if DeviceProfile.is_mobile() and (i % 4 != 0):
				continue # mobile density trim: 1-in-4 dressing (üçgen bütçesi)
			var p := _zone_pos(String(e.get("zone", "back")), w, d, i, count, false, rng)
			_dressing(parent, String(info["path"]), Vector3(p.x, 0.5, p.y), info["box"], accent)

	var npc_i := 0
	for e in bp.get("npcs", []):
		npc_i += 1
		if DeviceProfile.is_mobile() and (npc_i % 3 != 0):
			continue # mobile density trim: 1-in-3 NPC (üçgen bütçesi)
		var arch := db.resolve_npc(String(e.get("archetype", "panicker")))
		var p := _zone_pos(String(e.get("zone", "back")), w, d, 0, 1, false, rng)
		p.y = minf(p.y, d * 0.2) # keep spawn NPCs out of the camera's near field
		_npc(parent, arch, Vector3(p.x, 1.5, p.y))
		npcs += 1

	return {"props": props, "npcs": npcs}

## Map a named zone + item index to a plaza position (rows along walls, clusters in corners).
static func _zone_pos(zone: String, w: float, d: float, i: int, count: int, stacked: bool, rng: RandomNumberGenerator) -> Vector2:
	var hd := d * 0.5
	var a := Vector2.ZERO
	var axis := Vector2(1, 0)
	match zone:
		"back": a = Vector2(0.0, -hd + 3.2)
		"back_left": a = Vector2(-w * 0.30, -hd + 3.0)
		"back_right": a = Vector2(w * 0.30, -hd + 3.0)
		"left":
			a = Vector2(-w * 0.34, -d * 0.05)
			axis = Vector2(0, 1)
		"right":
			a = Vector2(w * 0.34, -d * 0.05)
			axis = Vector2(0, 1)
		"front_left": a = Vector2(-w * 0.28, d * 0.28)
		"front_right": a = Vector2(w * 0.28, d * 0.28)
		"center_left": a = Vector2(-w * 0.16, d * 0.02)
		"center_right": a = Vector2(w * 0.16, d * 0.02)
	if stacked or count <= 1:
		return a + Vector2(rng.randf_range(-0.1, 0.1), rng.randf_range(-0.1, 0.1))
	var off := (float(i) - float(count - 1) * 0.5) * 1.75
	return a + axis * off + Vector2(rng.randf_range(-0.08, 0.08), rng.randf_range(-0.08, 0.08))

# --- Corner Market: a shopfront with a row of produce stalls the player trashes ---
static func _market(parent: Node3D, arena_def: Dictionary, db: ContentDB) -> Dictionary:
	var size: Array = arena_def.get("size", [24.0, 24.0])
	var d: float = float(size[1]) if size.size() > 1 else 24.0
	var back := -d * 0.5 + 2.0
	var accent := Color(arena_def.get("accent_hex", "#FFC857"))
	var props := 0
	var npcs := 0

	_storefront(parent, Vector3(0.0, 0.0, back), accent, "BIBO MARKET", Color("#FF6B57"))

	# a tidy row of 5 market stalls in front of the shop: crate base + produce on top
	var stall_x := [-8.0, -4.0, 0.0, 4.0, 8.0]
	for i in stall_x.size():
		var x: float = stall_x[i]
		_breakable(parent, CRATE, Vector3(x, 0.5, back + 3.5), Vector3(1.2, 0.9, 1.0), 2, 50, Color("#C89B57"))
		var prod: String = PRODUCE[i % PRODUCE.size()]
		_breakable(parent, "res://assets/models/market/%s.glb" % prod, Vector3(x, 1.4, back + 3.5), Vector3(0.9, 0.9, 0.9), 1, 40, Color("#FF6B57"))
		props += 2

	# two crate stacks flanking the market
	for s in [-1.0, 1.0]:
		var bx: float = s * 9.0
		_breakable(parent, CRATE, Vector3(bx, 0.5, -1.0), Vector3(1.1, 0.9, 1.0), 2, 50, Color("#C89B57"))
		_breakable(parent, CRATE, Vector3(bx, 1.4, -1.0), Vector3(1.0, 0.8, 0.9), 2, 50, Color("#C89B57"))
		props += 2

	# café corner: table + chairs (breakable — furniture flies, comedy)
	_breakable(parent, "res://assets/models/props/desk.glb", Vector3(7.5, 0.5, 5.0), Vector3(1.7, 0.9, 1.1), 3, 90, Color("#FFC857"))
	_breakable(parent, "res://assets/models/props/chairRounded.glb", Vector3(6.2, 0.5, 5.6), Vector3(0.8, 1.0, 0.8), 1, 40, Color("#B8FF65"))
	_breakable(parent, "res://assets/models/props/chairRounded.glb", Vector3(8.8, 0.5, 5.6), Vector3(0.8, 1.0, 0.8), 1, 40, Color("#B8FF65"))
	_breakable(parent, "res://assets/models/props/loungeChair.glb", Vector3(-8.5, 0.5, 6.5), Vector3(1.0, 1.0, 1.0), 2, 60, Color("#FF6B57"))
	props += 4

	# planter greenery breaking up the plaza
	_breakable(parent, "res://assets/models/props/planter.glb", Vector3(-6.5, 0.5, 0.5), Vector3(1.1, 1.0, 1.1), 4, 90, Color("#B8FF65"))
	_breakable(parent, "res://assets/models/props/plantSmall1.glb", Vector3(6.5, 0.5, 0.5), Vector3(0.9, 1.0, 0.9), 1, 45, Color("#B8FF65"))
	props += 2

	# non-breakable dressing: trash bins near the front corner
	for bp in [Vector3(-10.0, 0.4, 6.0), Vector3(-11.0, 0.4, 4.5)]:
		_dressing(parent, BIN, bp, Vector3(0.9, 1.0, 0.9), Color("#57E3FF"))

	# NPCs placed with intent: shopkeeper guards the stalls, shoppers browse, a guard patrols
	var keeper: Dictionary = db.npc_archetypes.get("npc_shopkeep", db.resolve_npc("guard"))
	_npc(parent, keeper, Vector3(3.0, 1.5, back + 2.0)); npcs += 1
	var shopper: Dictionary = db.resolve_npc("panicker")
	for sp in [Vector3(-5.0, 1.5, 4.0), Vector3(2.0, 1.5, 6.5), Vector3(6.0, 1.5, 3.0), Vector3(-2.0, 1.5, 2.0)]:
		_npc(parent, shopper, sp); npcs += 1
	_npc(parent, db.resolve_npc("guard"), Vector3(0.0, 1.5, 8.0)); npcs += 1

	return {"props": props, "npcs": npcs}

static func _storefront(parent: Node3D, pos: Vector3, awning: Color, label_text: String, sign_color: Color) -> void:
	# clean primitive shop facade — reads clearly as a store, fully controlled
	_wall(parent, Vector3(13.0, 5.2, 0.6), pos + Vector3(0.0, 2.6, 0.0), Color("#E8E0CF")) # facade
	_panel(parent, Vector3(2.2, 3.0, 0.7), pos + Vector3(0.0, 1.5, 0.12), Color("#332E24"), 0.0) # doorway
	_panel(parent, Vector3(2.8, 1.9, 0.7), pos + Vector3(-4.2, 3.0, 0.12), Color("#8FD3E8"), 0.15) # window
	_panel(parent, Vector3(2.8, 1.9, 0.7), pos + Vector3(4.2, 3.0, 0.12), Color("#8FD3E8"), 0.15) # window
	# striped awning over the stalls
	_panel(parent, Vector3(13.0, 0.35, 3.0), pos + Vector3(0.0, 3.55, 1.7), awning, 0.15)
	_panel(parent, Vector3(2.6, 0.36, 3.0), pos + Vector3(-4.3, 3.55, 1.7), Color("#F5F7FC"), 0.1)
	_panel(parent, Vector3(2.6, 0.36, 3.0), pos + Vector3(4.3, 3.55, 1.7), Color("#F5F7FC"), 0.1)
	# glowing shop sign with real lettering
	_panel(parent, Vector3(7.0, 1.3, 0.3), pos + Vector3(0.0, 5.3, 0.5), sign_color, 0.7)
	var label := MeshInstance3D.new()
	var tm := TextMesh.new()
	tm.text = label_text
	var f := load("res://assets/fonts/bangers/Bangers-Regular.ttf")
	if f:
		tm.font = f
	tm.font_size = 64
	tm.depth = 0.06
	tm.pixel_size = 0.014
	label.mesh = tm
	label.position = pos + Vector3(0.0, 5.3, 0.7)
	label.set_surface_override_material(0, _mat(Color("#F5F7FC"), 0.4))
	parent.add_child(label)

static func _wall(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.set_surface_override_material(0, _mat(color, 0.0))
	body.add_child(mi)
	body.position = pos
	parent.add_child(body)

static func _panel(parent: Node3D, size: Vector3, pos: Vector3, color: Color, emis: float) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.set_surface_override_material(0, _mat(color, emis))
	parent.add_child(mi)

## ── İKİNCİ DOĞUM YOLU DA MALZEMEYİ TAŞIR ───────────────────────────────────
##
## `arena_builder._make_prop` ve buradaki `_breakable` iki AYRI prop doğum
## yolu. Malzeme yalnız birine eklenirse öbür yoldan doğan proplar sessizce
## varsayılana (tahta) düşer ve cam da metal de tahta sesi çıkarır — kusur
## yarı düzelmiş olur, ki en aldatıcı hâlidir.
##
## Aynı tuzak NPC rig'inde de yaşandı (`scene_composer._npc` +
## `arena_builder._make_npc`). Bu depoda kural: **iki doğum yolu varsa ikisi
## de taşır.**
##
## Model yolundan malzeme çıkarımı: model adı zaten malzemeyi söylüyor
## (cam şişe, metal panel, taş kaya). Elle etiketlemek yerine addan okumak
## hem kısa hem de yeni model eklenince kendiliğinden çalışır.
static func _malzeme_tahmin(model: String) -> String:
	var ad := model.get_file().to_lower()
	for anahtar in [["bottle", "cam"], ["window", "cam"], ["light", "cam"],
			["metal", "metal"], ["bucket", "metal"], ["register", "metal"],
			["machine", "metal"], ["lantern", "metal"], ["tool", "metal"],
			["column", "metal"], ["rock", "tas"], ["stone", "tas"],
			["tent", "kumas"], ["canvas", "kumas"], ["bedroll", "kumas"]]:
		if ad.contains(String(anahtar[0])):
			return String(anahtar[1])
	return "tahta"


static func _breakable(parent: Node3D, model: String, pos: Vector3, box: Vector3, health: int, hype: int, tint: Color) -> void:
	var p: RigidBody3D = PROP_SCENE.instantiate()
	p.max_health = health
	p.hype_value = hype
	p.tint = tint
	p.debris_count = 5
	p.set_meta("box_size", box)
	if model != "" and ResourceLoader.exists(model):
		p.model_path = model
	p.malzeme = _malzeme_tahmin(model)
	p.position = pos
	parent.add_child(p)

static func _dressing(parent: Node3D, model: String, pos: Vector3, box: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box
	col.shape = shape
	body.add_child(col)
	if ResourceLoader.exists(model):
		var m: Node3D = load(model).instantiate()
		var mi := _first_mesh(m)
		if mi and mi.mesh:
			var a: AABB = mi.mesh.get_aabb()
			if a.size.x > 0.001 and a.size.y > 0.001 and a.size.z > 0.001:
				var sc: float = minf(box.x / a.size.x, minf(box.y / a.size.y, box.z / a.size.z))
				m.scale = Vector3(sc, sc, sc)
				var c := a.position + a.size * 0.5
				m.position = Vector3(-c.x * sc, -box.y * 0.5 - a.position.y * sc, -c.z * sc)
		# ── SÜS OYUN BANDINA GİRER — KAYNAĞINDA, ROLÜ BİLİNEREK ─────────
		#
		# ÖLÇÜLEN KUSUR: `_dressing` modeli yükleyip HİÇ banda sokmuyordu;
		# içe aktarılan varlık kendi beyaz albedosuyla kalıyordu. Figürlerin
		# ardındaki yüzeyler tek tek çıkarıldığında hepsi V 0,91–1,00 çıktı
		# — kontrast kuyruğunun kökü buydu (bkz. KALAN_ISLER 0z-cc).
		#
		# KÖR SÜPÜRME DENENDİ VE REDDEDİLDİ (0z-dd): ilçe sonunda "sahipsiz
		# yüzeyleri ZEMİN'e indir" geçişi oyunun hedef dükkânını koyu bir
		# bloğa çevirdi. Bir süpürme yüzeyin ROLÜNÜ bilemez. Bant bu yüzden
		# burada, o geometrinin NE OLDUĞUNUN bilindiği yerde uygulanıyor.
		#
		# NEDEN OYUN, ZEMİN DEĞİL: süs oyuncunun ARASINDA dolaştığı şey,
		# arka duvar değil. ZEMİN bandı (0,06–0,18) doktrinde "arka duvar,
		# uzak zemin, çerçeve dışı" demek. Süsü oraya indirmek onu sahneden
		# siler; OYUN'un üst ucu (t=0,35) hem kahramanın altında kalır hem
		# görünür.
		#
		# DÜRÜST NOT — KONTRAST KAPISINI HAREKETE GEÇİRMEDİ. Ölçüldü: eşik
		# altı 26/60 → 27/61, görsel fark RMSE 0,0061 (eşiğin altında).
		# Sebep: ölçülen figürlerin çoğu süslerin değil BİNA ve YOL'un
		# önünde duruyor. Bu değişiklik bir kapıyı yeşile çevirmiyor,
		# içe aktarılan süsün banda hiç sokulmadığı bir doktrin boşluğunu
		# kapatıyor — gerekçesi budur, "düzeltti" değil.
		_bantla(m, VS.Band.OYUN, 0.35)
		body.add_child(m)
	body.position = pos
	parent.add_child(body)


## Bir alt ağacın TÜM yüzeylerini banda taşır.
## Dokulu yüzeyde `VS.apply` hedefi doku ortalamasına böler (texture-aware),
## bu yüzden ayrı bir dal gerekmiyor.
static func _bantla(kok: Node, band: int, t: float) -> void:
	for mi in kok.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for yi in maxi(1, m.mesh.get_surface_count()):
			var mat = m.get_active_material(yi)
			if not (mat is StandardMaterial3D):
				continue
			var d := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			VS.apply(d, band, t)
			m.set_surface_override_material(yi, d)


static func _npc(parent: Node3D, arch: Dictionary, pos: Vector3) -> void:
	var n: CharacterBody3D = NPC_SCENE.instantiate()
	if not arch.is_empty():
		n.behavior = String(arch.get("behavior", "idle_flee"))
		n.move_speed = float(arch.get("move_speed", 4.5))
		n.hype_value = int(arch.get("hype_value", 20))
		n.knockback = float(arch.get("knockback_resist", 1.0))
		n.tint = Color(arch.get("tint_hex", "#B8FF65"))
		# RİG TÜRÜ ARKETİPTEN GELİR. İki doğum yeri var ve İKİSİ de taşımalı;
		# biri unutulursa o yoldan doğan NPC'ler varsayılana düşer ve
		# arketipin kimliği sessizce kaybolur.
		n.rig_turu = String(arch.get("rig", "robot"))
	n.position = pos
	parent.add_child(n)

static func _mat(c: Color, emis: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if emis > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emis
	return m

static func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var r := _first_mesh(c)
		if r:
			return r
	return null
