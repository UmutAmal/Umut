extends SceneTree
## Yeni engel davranışları: top tepedeyken ÇARPMAZ / alçaktayken ÇARPAR;
## tezgah iki şeritte kayıt açar; kaykaycı şerit değiştirir; bisiklet hızlı yaklaşır.

var _f := 0
var _m: Node
var _ball_safe := false
var _ball_hit := false
var _stand_ok := false
var _weave_ok := false
var _bike_ok := false
var _bike_z0 := 0.0
var _wref: Dictionary
var _bref: Dictionary

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _spawn(kind: String, lane: int, dz: float) -> Dictionary:
	return _m.spawn_one(kind, lane, _m.player.position.z + dz)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		_m.begin_run()
		return false
	if _f == 10:
		# TOP: tepedeyken çarpmamalı
		var o: Dictionary = _spawn("ball", 1, 0.0)
		o["z"] = _m.player.position.z
		o["t"] = PI / 6.4   # sin(3.2t)=sin(pi/2)=1 -> y=2.1 tepe
		o["ph"] = 0.0
		var hp0: int = _m.player.hp()
		_m._tick_obstacles(0.0001)
		print("[diag] ball y=%.2f z=%.2f pz=%.2f lane=%d plane=%d hp=%d" % [
			(o["node"] as Node3D).position.y, float(o["z"]), _m.player.position.z, int(o["lane"]), _m.player.lane, hp0])
		_m._check_collisions()
		print("[diag] sonra: hit=%s hp=%d" % [o["hit"], _m.player.hp()])
		_ball_safe = _m.player.hp() == hp0 and not o["hit"]
		# alçağa indir -> çarpmalı
		o["t"] = 0.0
		_m._tick_obstacles(0.0001)
		_m._check_collisions()
		_ball_hit = bool(o["hit"])
		return false
	if _f == 15:
		# TEZGAH: tek desen iki çarpışma kaydı (0 ve 1. şerit)
		var before: int = _m._obstacles.size()
		_spawn("stand", 0, -6.0)
		var lanes: Array = []
		for i in range(before, _m._obstacles.size()):
			lanes.append(int(_m._obstacles[i]["lane"]))
		_stand_ok = _m._obstacles.size() == before + 2 and lanes.has(0) and lanes.has(1)
		# KAYKAYCI + BİSİKLET kur
		_wref = _spawn("weaver", 1, -8.0)
		_wref["ph"] = 0.0
		_bref = _spawn("bike", 2, -10.0)
		_bike_z0 = float(_bref["z"])
		return false
	if _f == 130:
		var lane_now: int = int(_wref["lane"])
		_weave_ok = String(_wref.get("anim", "")) == "weave" and (_wref["node"] as Node3D).position.x != 0.0
		_bike_ok = float(_bref["z"]) > _bike_z0 + 1.5   # ~0.7s'de en az 1.5m yaklaştı
		var ok := _ball_safe and _ball_hit and _stand_ok and _weave_ok and _bike_ok
		print("[obstacle] top-tepede-geç=%s top-alçakta-çarp=%s tezgah2şerit=%s kaykaycı=%s(şerit %d) bisiklet=%s -> %s" % [
			_ball_safe, _ball_hit, _stand_ok, _weave_ok, lane_now, _bike_ok, "PASS" if ok else "FAIL"])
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
