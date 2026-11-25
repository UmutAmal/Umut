extends RefCounted
class_name ArenaBuilder
## Builds an arena's props + NPCs from data with a DESIGNED layout (not random scatter):
## props on a tidy interior grid with the centre kept clear for the player;
## NPCs spread on an even ring. Deterministic per arena.

const PROP_SCENE: PackedScene = preload("res://scenes/props/BreakableProp.tscn")
const NPC_SCENE: PackedScene = preload("res://scenes/npc/Bystander.tscn")

static func build(parent: Node3D, arena_def: Dictionary, db: ContentDB, density: float = 1.0) -> Dictionary:
	var size: Array = arena_def.get("size", [24.0, 24.0])
	var w: float = float(size[0]) if size.size() > 0 else 24.0
	var d: float = float(size[1]) if size.size() > 1 else 24.0
	var inner_w: float = w * 0.5 - 3.0
	var inner_d: float = d * 0.5 - 3.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(w) * 131 + int(d) * 17
	var spawned := {"props": 0, "npcs": 0}

	# --- gather + place props on a tidy grid, centre kept clear ---
	var prop_defs: Array = []
	for entry in arena_def.get("prop_mix", []):
		var count: int = int(entry.get("count", 0))
		for i in count:
			prop_defs.append(db.resolve_prop(String(entry.get("family", "")), i))

	var n := prop_defs.size()
	var cols: int = maxi(1, int(ceil(sqrt(float(n)))))
	var rows: int = maxi(1, int(ceil(float(n) / float(cols))))
	var placed := 0
	for r in rows:
		for c in cols:
			if placed >= n:
				break
			var fx := (((float(c) + 0.5) / float(cols)) - 0.5) * 2.0 * inner_w
			var fz := (((float(r) + 0.5) / float(rows)) - 0.5) * 2.0 * inner_d
			fx += rng.randf_range(-0.5, 0.5)
			fz += rng.randf_range(-0.5, 0.5)
			if Vector2(fx, fz).length() < 3.4:
				continue # keep the centre clear for the player spawn
			var p := _make_prop(prop_defs[placed])
			p.position = Vector3(fx, 1.0, fz)
			parent.add_child(p)
			spawned.props += 1
			placed += 1

	# --- NPCs on an even ring ---
	var npc_defs: Array = []
	for entry in arena_def.get("npc_mix", []):
		var arch: Dictionary = db.resolve_npc(String(entry.get("archetype", "")))
		var cnt: int = int(round(float(entry.get("count", 0)) * density))
		for i in cnt:
			npc_defs.append(arch)
	var total := npc_defs.size()
	var ring: float = minf(inner_w, inner_d) * 0.6
	for i in total:
		var ang := (float(i) / float(maxi(1, total))) * TAU
		var nn := _make_npc(npc_defs[i])
		nn.position = Vector3(cos(ang) * ring, 1.5, sin(ang) * ring)
		parent.add_child(nn)
		spawned.npcs += 1

	return spawned

static func _make_prop(fam: Dictionary) -> RigidBody3D:
	var p: RigidBody3D = PROP_SCENE.instantiate()
	if not fam.is_empty():
		p.max_health = int(fam.get("health", 2))
		p.hype_value = int(fam.get("hype_value", 50))
		p.tint = Color(fam.get("tint_hex", "#57E3FF"))
		var ps: Array = fam.get("size", [1.0, 1.0, 1.0])
		p.set_meta("box_size", Vector3(ps[0], ps[1], ps[2]))
		p.debris_count = int(fam.get("debris_count", 4))
		# MODEL YOLU AİLENİN KENDİSİNDE. Eskiden ayrı bir `PROP_MODEL` sabitinden
		# okunuyordu ve aileler yenilenince o sabit ayrıştı: 8 kimlikten 7'si
		# artık yok. Kayıt kendi modelini taşırsa ayrışma imkânsız olur.
		p.model_path = String(fam.get("model", ContentDB.PROP_MODEL.get(String(fam.get("id", "")), "")))
		# MALZEME DE TAŞINIR — yoksa kırılma sesi malzemeye göre seçilemez ve
		# 64 ailenin hepsi tahta sesi çıkarır (ölçülen kusur).
		p.malzeme = String(fam.get("malzeme", "tahta"))
	return p

static func _make_npc(arch: Dictionary) -> CharacterBody3D:
	var n: CharacterBody3D = NPC_SCENE.instantiate()
	if not arch.is_empty():
		n.behavior = String(arch.get("behavior", "idle_flee"))
		n.move_speed = float(arch.get("move_speed", 4.5))
		n.hype_value = int(arch.get("hype_value", 20))
		n.knockback = float(arch.get("knockback_resist", 1.0))
		n.tint = Color(arch.get("tint_hex", "#B8FF65"))
		# RİG TÜRÜ ARKETİPTEN GELİR. İki doğum yeri var ve İKİSİ de taşımalı;
		# biri unutulursa o yoldan doğan NPC'ler varsayılana düşer ve
		# arketipin kimliği sessizce kaybolur. (Bu satır bir `git checkout`
		# ile bir kez kayboldu ve `kurban_check.gd` anında yakaladı.)
		n.rig_turu = String(arch.get("rig", "robot"))
	return n
