extends RefCounted
class_name ContentDB
## Loads all designed content JSON into memory. Fully data-driven — no hardcoded content.
## The same schema is produced by the content-design workflow, so richer data drops in unchanged.

const DIR := "res://data/content/"

## Arenas reference themed prop SET names and NPC ROLE labels; these resolve
## to concrete catalog ids (mapping from the content workflow's coherence pass).
const PROP_ALIAS := {
	"fruit_signs": ["prop_fruitstand", "prop_sign_stand"],
	"barrier_rows": ["prop_barrel", "prop_crate_wood"],
	"tray_lights": ["prop_table", "prop_bin_metal"],
	"spill_zone_crates": ["prop_crate_wood"],
	"mailbox_grid": ["prop_bin_metal"],
	"party_rig": ["prop_sign_stand", "prop_barrel"],
	"foam_mats": ["prop_chair"],
	"dumpster_lane": ["prop_bin_metal", "prop_barrel"],
	"cabinet_wall": ["prop_table"],
	"cubicle_maze": ["prop_table", "prop_chair"],
	"club_fronts": ["prop_sign_stand"],
}
const NPC_ALIAS := {
	"panicker": "npc_bystander",
	"guard": "npc_tidybot_guard",
	"runner": "npc_sweeperbot",
	"hype": "npc_hypecam_drone",
	"boss": "npc_tidybot_guard",
	"shopkeep": "npc_shopkeep",
	"hurler": "npc_hurler",
}

## Prop family id -> real downloaded Kenney CC0 model (GLB).
const PROP_MODEL := {
	"prop_crate_wood": "res://assets/models/props/cardboardBoxClosed.glb",
	"prop_bin_metal": "res://assets/models/props/cardboardBoxOpen.glb",
	"prop_fruitstand": "res://assets/models/props/plantSmall1.glb",
	"prop_chair": "res://assets/models/props/chairRounded.glb",
	"prop_sign_stand": "res://assets/models/props/lampRoundFloor.glb",
	"prop_planter": "res://assets/models/props/planter.glb",
	"prop_table": "res://assets/models/props/desk.glb",
	"prop_barrel": "res://assets/models/props/loungeChair.glb",
}

var arenas: Array = []
var mission_types: Dictionary = {}    # type -> def
var npc_archetypes: Dictionary = {}   # id -> def
var prop_families: Dictionary = {}    # id -> def
var bosses: Dictionary = {}           # id -> def
var costumes: Array = []
var economy: Dictionary = {}
var arena_missions: Dictionary = {}   # arena_id -> [mission rows]
var scene_blueprints: Dictionary = {} # theme -> set-dressing blueprint

func load_all() -> void:
	arenas = _json(DIR + "arenas.json").get("arenas", [])
	for m in _json(DIR + "missions.json").get("mission_types", []):
		mission_types[m.get("type", "")] = m
	for a in _json(DIR + "npc_archetypes.json").get("archetypes", []):
		npc_archetypes[a.get("id", "")] = a
	for p in _json(DIR + "prop_families.json").get("families", []):
		prop_families[p.get("id", "")] = p
	prop_setleri = _json(DIR + "prop_setleri.json").get("setler", {})
	for b in _json(DIR + "bosses.json").get("bosses", []):
		bosses[b.get("id", "")] = b
	var cos := _json(DIR + "cosmetics.json")
	costumes = cos.get("costumes", [])
	economy = cos.get("economy", {})
	for bp in _json(DIR + "scene_blueprints.json").get("blueprints", []):
		scene_blueprints[String(bp.get("theme", ""))] = bp
	# Full campaign: 20 designed missions per arena (curve-scaled per arena id).
	var camp := _json(DIR + "campaign_missions.json")
	if camp.has("arenas"):
		for aid in camp["arenas"]:
			arena_missions[aid] = camp["arenas"][aid]
	elif arenas.size() > 0:
		# fallback to the arena-1 reference curve if the campaign file is absent
		var a1 := _json(DIR + "arena1_missions.json")
		if a1.has("arena1_missions"):
			arena_missions[String(arenas[0].get("id", ""))] = a1["arena1_missions"]

func arena(i: int) -> Dictionary:
	return arenas[i] if i >= 0 and i < arenas.size() else {}

## Resolve an arena prop-set name (or direct family id) to a concrete family def.
## ── TAKMA AD ARTIK VERİDEN (2026-08-20) ────────────────────────────────────
##
## `PROP_ALIAS` sabiti eski sekiz aile kimliğini tutuyordu. Aileler 64'e
## çıkarılınca yedi takma addan ALTISI var olmayan kimliğe işaret etti ve
## arenaların prop kimliği sessizce kayboldu — smoke testi yine geçiyordu
## çünkü burası boş sözlük döndürüp yedeğe düşüyor. Ekranda hata yok,
## yalnız arenalar birbirine benziyor.
##
## Harita artık ailelerle AYNI ÜREÇTEN çıkan `prop_setleri.json`'dan geliyor;
## ayrışması imkânsız. Sabit yalnız veri okunamazsa yedek olarak duruyor.
var prop_setleri: Dictionary = {}

func resolve_prop(set_name: String, index: int) -> Dictionary:
	if prop_families.has(set_name):
		return prop_families[set_name]
	if prop_setleri.has(set_name):
		var vids: Array = prop_setleri[set_name]
		if not vids.is_empty():
			return prop_families.get(String(vids[index % vids.size()]), {})
	if PROP_ALIAS.has(set_name):
		var ids: Array = PROP_ALIAS[set_name]
		return prop_families.get(ids[index % ids.size()], {})
	return {}

func blueprint_for(theme: String) -> Dictionary:
	return scene_blueprints.get(theme, {})

## Resolve an arena npc role label (or direct archetype id) to a concrete archetype def.
## ── ROL ARTIK DAVRANIŞA EŞLENİR, KİMLİĞE DEĞİL (2026-08-20) ────────────────
##
## `NPC_ALIAS` sabiti eski altı arketip KİMLİĞİNİ tutuyordu (`npc_bystander`…).
## Kadro 48'e çıkarılınca **yedi takma adın yedisi de** var olmayan kimliğe
## işaret etti — prop ailelerinde yaşanan ayrışmanın aynısı. `resolve_npc`
## boş sözlük döndürür, `_npc()` varsayılanlara düşer ve arenaların NPC
## kimliği sessizce kaybolur. Ekranda hata yok, yalnız her arena aynı.
##
## Kimlik yerine DAVRANIŞ eşleniyor: davranış kapalı bir küme
## (`npc_actor.gd` altı tane tanıyor) ve kadro büyüse de değişmez.
## Bölge verilirse o bölgenin kadrosundan seçilir — bölge kabının karşılığı.
const ROL_DAVRANIS := {
	"panicker": "idle_flee",
	"guard": "patrol_chase",
	"runner": "cleanup_racer",
	"hype": "flying_orbit_buff",
	"boss": "patrol_chase",
	"shopkeep": "zone_defender",
	"hurler": "ranged_throw",
}

func resolve_npc(role: String, bolge: int = -1) -> Dictionary:
	if npc_archetypes.has(role):
		return npc_archetypes[role]
	var dav := String(ROL_DAVRANIS.get(role, ""))
	if dav != "":
		var yedek := {}
		for id in npc_archetypes:
			var n: Dictionary = npc_archetypes[id]
			if String(n.get("behavior", "")) != dav:
				continue
			if bolge < 0 or int(n.get("bolge", 0)) == bolge:
				return n
			if yedek.is_empty():
				yedek = n
		if not yedek.is_empty():
			return yedek          # bölge kadrosu yoksa herhangi biri
	if NPC_ALIAS.has(role):
		return npc_archetypes.get(NPC_ALIAS[role], {})
	return {}

func missions_for(arena_id: String) -> Array:
	return arena_missions.get(arena_id, [])

func campaign_mission_count() -> int:
	var total := 0
	for aid in arena_missions:
		total += arena_missions[aid].size()
	return total

func summary() -> String:
	return "arenas=%d missions=%d npcs=%d props=%d bosses=%d costumes=%d campaign=%d" % [
		arenas.size(), mission_types.size(), npc_archetypes.size(),
		prop_families.size(), bosses.size(), costumes.size(), campaign_mission_count()]

func _json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}
