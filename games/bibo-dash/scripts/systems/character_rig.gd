extends RefCounted
class_name CharacterRig
## Attaches a real animated CC0 character (Kenney Blocky Characters — 27 clips:
## idle/walk/sprint/attack-melee/attack-kick/die/pick-up/emotes...) to an actor.
## One cohesive artist style across player, NPCs and bosses.

const DIR := "res://assets/models/characters/"
const VARIANTS := ["character-a", "character-b", "character-c", "character-d",
	"character-e", "character-f", "character-g", "character-h", "character-i",
	"character-j", "character-k", "character-l", "character-m", "character-n",
	"character-o", "character-p", "character-q", "character-r"]

static func attach(host: Node3D, char_name: String, feet_y: float = -0.7, char_scale: float = 1.3) -> AnimationPlayer:
	var ps: PackedScene = load(DIR + char_name + ".glb")
	if ps == null:
		return null
	var inst: Node3D = ps.instantiate()
	inst.name = "CharRig"
	inst.position = Vector3(0.0, feet_y, 0.0)
	inst.rotation.y = PI # model faces +Z; Godot forward is -Z
	inst.scale = Vector3(char_scale, char_scale, char_scale)
	host.add_child(inst)
	var ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap:
		play(ap, "idle")
	return ap


static func variant_for(index: int) -> String:
	return VARIANTS[index % VARIANTS.size()]

## Safe clip switch; loops locomotion clips (glTF imports don't loop by default).
static func play(ap: AnimationPlayer, anim: String, speed: float = 1.0) -> void:
	if ap == null or not is_instance_valid(ap) or not ap.has_animation(anim):
		return
	ap.speed_scale = speed
	var a := ap.get_animation(anim)
	if a and (anim == "idle" or anim == "walk" or anim == "sprint"):
		a.loop_mode = Animation.LOOP_LINEAR
	if ap.current_animation != anim:
		ap.play(anim)

