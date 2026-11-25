extends SceneTree
## Headless boot + data-driven content + behavior/boss smoke test.
## Run: godot --headless --path . -s res://tests/smoke_boot.gd  (exit 0 = PASS)

var _frames := 0
var _main: Node

func _initialize() -> void:
	_wipe_save()
	_main = load("res://scenes/main/Main.tscn").instantiate()
	root.add_child(_main)

func _process(_delta: float) -> bool:
	_frames += 1
	if _frames == 2:
		root.get_tree().paused = false   # kabuk menüsünü geç (OYNA simülasyonu)
	if _frames < 4:
		return false

	var players: Array = get_nodes_in_group("player")
	var npcs: Array = get_nodes_in_group("npc")
	var props: Array = get_nodes_in_group("breakable")
	var hud: Array = get_nodes_in_group("hud")
	var cam: Array = get_nodes_in_group("camera_rig")
	var hype: Node = get_first_node_in_group("hype")
	var mission: Node = get_first_node_in_group("mission")

	# city-scale expectations: hundreds of breakables, a real crowd
	var graph_ok: bool = players.size() == 1 and npcs.size() >= 150 and props.size() >= 500 \
		and hud.size() == 1 and cam.size() == 1 and hype != null and mission != null

	# NPC behaviors must be data-driven & distinct (arena 1 mixes flee + chase).
	var behaviors := {}
	for n in npcs:
		behaviors[n.behavior] = true
	var behavior_ok: bool = behaviors.size() >= 2

	# Break 8 props from the data-driven arena; each break must register Hype.
	var to_break: int = mini(8, props.size())
	for i in to_break:
		var p: Node = props[i]
		for _h in 6:
			if is_instance_valid(p):
				p.take_hit(Vector3.ZERO, 9.0)
	var systems_ok: bool = hype != null and hype.breaks >= to_break and hype.score > 0
	var mission_ok: bool = mission != null and mission.mission_type == "destruction" and mission.target > 0

	# Boss loop: spawn a boss, hit it to death, confirm it reports to the mission.
	var boss: Node = load("res://scenes/npc/Boss.tscn").instantiate()
	boss.max_health = 3
	_main.add_child(boss)
	for _h in 3:
		if is_instance_valid(boss):
			boss.take_hit(Vector3.ZERO, 9.0)
	var boss_ok: bool = mission != null and mission.boss_hits >= 3 and mission.boss_down

	# Player HP: damage to zero must down the player.
	var player: Node = players[0]
	player.take_damage(99)
	var hp_ok: bool = player.is_down() and player.hp() == 0

	# Virtual joystick present and read by the player.
	var joy: Node = get_first_node_in_group("joystick")
	if joy:
		joy.value = Vector2(1.0, 0.0)
	var joy_ok: bool = joy != null and player.call("_joystick_axis") == Vector2(1.0, 0.0)

	# ── CANLI FİGÜRLER — ÖLÇÜT DÜĞÜM DEĞİL, HAREKET (2026-08-20) ────────────
	#
	# Bu ölçüt eskiden `npcs[0].find_child("AnimationPlayer")` arıyordu.
	# NPC'ler insan rig'inden CANSIZ HEDEF rig'ine geçirilince (mağaza riski,
	# bkz. `tests/kurban_check.gd`) o düğüm kalmadı: yeni rig hareketi
	# prosedürel üretiyor, iskelet animasyonu yok.
	#
	# Ölçütün ASIL NİYETİ "NPC donuk bir heykel değil" idi. Düğüm varlığı bunu
	# ölçmenin dolaylı ve kırılgan yoluydu — bir düğüm var olup hiç
	# oynatmayabilir de. Artık DAVRANIŞ ölçülüyor: rig durum değişimine
	# gerçekten tepki veriyor mu. Bu, eskisinden daha güçlü bir güvence.
	var pap: Node = player.get("_rig") as Node
	var nrig: Node = npcs[0].get("_rig") as Node if npcs.size() > 0 else null
	var npc_anim_ok := false
	if nrig != null and nrig is Node3D:
		var once: float = (nrig as Node3D).rotation.x
		nrig.call("set_state", "down")      # yığılma: figür yere yatmalı
		var sonra: float = (nrig as Node3D).rotation.x
		nrig.call("set_state", "idle")      # geri dönmeli
		var geri: float = (nrig as Node3D).rotation.x
		npc_anim_ok = absf(sonra - once) > 0.5 and absf(geri - once) < 0.01
	var anim_ok: bool = pap != null and String(pap.state) != "" and npc_anim_ok

	# Audio director present with loaded banks + music.
	var audio: Node = get_first_node_in_group("audio")
	var audio_ok: bool = audio != null and audio._banks.size() >= 8 \
		and not (audio._banks.get("break_wood", []) as Array).is_empty()

	# District scoping: only events near the mission origin count.
	var before: int = mission._s_breaks
	mission.on_break(mission.origin + Vector3(3.0, 0.0, 3.0))   # inside radius
	mission.on_break(mission.origin + Vector3(200.0, 0.0, 0.0)) # far away
	var scope_ok: bool = mission._s_breaks == before + 1

	var ok: bool = graph_ok and behavior_ok and systems_ok and mission_ok and boss_ok and hp_ok and joy_ok and anim_ok and audio_ok and scope_ok
	print("[smoke] npcs=%d(behaviors=%d) props=%d | mission=%s target=%d | breaks=%d score=%d | boss_hits=%d down=%s | hp_down=%s | joystick=%s | anims=%s | audio=%s | scope=%s -> %s" % [
		npcs.size(), behaviors.size(), props.size(),
		(mission.mission_type if mission else "?"), (mission.target if mission else -1),
		(hype.breaks if hype else -1), (hype.score if hype else -1),
		(mission.boss_hits if mission else -1), str(mission.boss_down if mission else false),
		str(hp_ok), str(joy_ok), str(anim_ok), str(audio_ok), str(scope_ok), ("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

## TESTİ İDEMPOTENT YAP — kendi ön koşulunu kur.
## NEDEN: kayıt kalıcı olduğu için testler ardışık koşularda BİRİKEN durumla karşılaşıyordu.
## Ölçüldü (bibo-market/smoke_boot, aynı sanal-kutuda 6 koşu):
##   coins=135 → 300 → 495 → 820(FAIL) → 1075 → çöküş
## Yani test ilk üç koşuda yeşil, dördüncüde kırmızı. Bir test kendi ön koşulunu
## kurmuyorsa verdiği yeşil bilgi taşımaz.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
