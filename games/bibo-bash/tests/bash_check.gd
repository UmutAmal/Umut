extends SceneTree
## Dalga-1 doğrulama: boss 4 pattern (charge dalış hızı + faz makinesi), zincirleme
## çökme (komşu prop 0.15s sonra hasar alır), 10-combo slow-mo, kostüm perki.

var _f := 0
var _p1: Node
var _p2: Node
var _boss: Node
var _chain_ok := false
var _charge_ok := false
var _pattern_ok := false
var _slowmo_seen := false
var _slowmo_back := false
var _perk_ok := false
var _hype: Node

func _initialize() -> void:
	_wipe_save()
	var root3d := Node3D.new()
	root.add_child(root3d)
	# zemin (proplar düşmesin)
	var ground := StaticBody3D.new()
	var gcol := CollisionShape3D.new()
	var gsh := BoxShape3D.new()
	gsh.size = Vector3(60, 1, 60)
	gcol.shape = gsh
	ground.add_child(gcol)
	ground.position = Vector3(0, -0.5, 0)
	root3d.add_child(ground)
	# iki komşu prop (zincir testi)
	var ps: PackedScene = load("res://scenes/props/BreakableProp.tscn")
	_p1 = ps.instantiate()
	_p1.position = Vector3(0, 0.5, 0)
	root3d.add_child(_p1)
	_p2 = ps.instantiate()
	_p2.position = Vector3(1.5, 0.5, 0)
	root3d.add_child(_p2)
	# boss (charge patterni)
	var bs: PackedScene = load("res://scenes/npc/Boss.tscn")
	_boss = bs.instantiate()
	_boss.pattern = "charge"
	_boss.position = Vector3(8, 1.0, 0)
	root3d.add_child(_boss)
	# sahte oyuncu (boss hedefi)
	var dummy := Node3D.new()
	dummy.add_to_group("player")
	dummy.position = Vector3(0, 1, 0)
	root3d.add_child(dummy)
	# hype (slow-mo testi)
	_hype = load("res://scripts/systems/hype_system.gd").new()
	root.add_child(_hype)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		_pattern_ok = String(_boss.pattern) == "charge" and _boss._times().x < 1.0
		# zincir: p1'i kır (health 2 -> iki vuruş)
		_p1.take_hit(Vector3(-1, 0.5, 0), 5.0)
		_p1.take_hit(Vector3(-1, 0.5, 0), 5.0)
		return false
	if _f == 40:
		# 0.15s zincir gecikmesi geçti: p2 hasar almış olmalı
		_chain_ok = is_instance_valid(_p2) and _p2._health < _p2.max_health
		# boss'u ATTACK/charge fazına zorla
		_boss._phase = 2   # Phase.ATTACK
		_boss._phase_t = 0.9
		_boss._charge_dir = Vector3(-1, 0, 0)
		return false
	if _f == 44:
		var spd: float = Vector2(_boss.velocity.x, _boss.velocity.z).length()
		_charge_ok = spd > _boss.move_speed * 2.5
		# slow-mo: 10 combo doldur
		for i in 10:
			_hype.award(5)
		return false
	if _f == 46:
		_slowmo_seen = Engine.time_scale < 0.9
		return false
	if _f == 90:
		_slowmo_back = absf(Engine.time_scale - 1.0) < 0.01
		# perk: oyuncu sahnesi + speed perki
		var pl := (load("res://scenes/player/Player.tscn") as PackedScene).instantiate()
		root.add_child(pl)
		var v0: float = pl.move_speed
		pl.apply_perk("speed")
		var v1: float = pl.move_speed
		pl.apply_perk("hp")
		_perk_ok = v1 > v0 * 1.1 and pl.max_hp == 7
		var ok := _pattern_ok and _chain_ok and _charge_ok and _slowmo_seen and _slowmo_back and _perk_ok
		print("[bash] pattern=%s zincir=%s dalış=%s slowmo=%s/%s perk=%s -> %s" % [
			_pattern_ok, _chain_ok, _charge_ok, _slowmo_seen, _slowmo_back, _perk_ok, "PASS" if ok else "FAIL"])
		quit(0 if ok else 1)
		return true
	return false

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
