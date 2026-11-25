extends SceneTree
## Power-up davranış testi: mıknatıs çörek çeker, kalkan darbe yutar,
## roket uçurur+engel es geçer, ×2 bonus biriktirir. Exit 0 = PASS.

var _f := 0
var _m: Node
var _magnet_ok := false
var _shield_ok := false
var _rocket_ok := false
var _x2_ok := false
var _coin: Node3D

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		_m.begin_run()
		return false
	if _f == 10:
		# MIKNATIS: farklı şeritte 5m öndeki çörek oyuncuya uçmalı
		_m._apply_powerup("magnet")
		_coin = _m._fit_model("res://assets/models/props/donut.glb", Vector3(0.8, 0.8, 0.8))
		_coin.position = Vector3(2.2, 1.0, _m.player.position.z - 5.0)
		_m.add_child(_coin)
		_m._coins.append({"node": _coin, "lane": 2, "z": _coin.position.z, "got": false})
		return false
	if _f == 40:
		var d: float = _coin.global_position.distance_to(_m.player.global_position)
		_magnet_ok = d < 2.5 and _m._pu_magnet > 0.0
		# KALKAN: engel çarpması canı DÜŞÜRMEMELİ
		_m._apply_powerup("shield")
		var hp0: int = _m.player.hp()
		var ob: Node3D = _m._hurdle()
		ob.position = Vector3(0.0, 0.0, _m.player.position.z)
		_m.add_child(ob)
		_m._obstacles.append({"node": ob, "lane": _m.player.lane, "z": _m.player.position.z,
			"hit": false, "kind": "hurdle", "dodge": "slide", "passed": false})
		_m._check_collisions()
		_shield_ok = _m.player.hp() == hp0 and not _m._shield
		return false
	if _f == 45:
		# ROKET: yükseğe süzül + altındaki engel vurmasın
		_m._apply_powerup("rocket")
		return false
	if _f == 350:
		var high: bool = _m.player.position.y > 2.0
		var hp0: int = _m.player.hp()
		var ob2: Node3D = _m._barrier()
		ob2.position = Vector3(_m.player.position.x, 0.0, _m.player.position.z)
		_m.add_child(ob2)
		_m._obstacles.append({"node": ob2, "lane": _m.player.lane, "z": _m.player.position.z,
			"hit": false, "kind": "barrier", "dodge": "jump", "passed": false})
		_m._check_collisions()
		_rocket_ok = high and _m.player.hp() == hp0 and _m.player.flying()
		# ×2: bonus birikmeye başlamalı
		_m._apply_powerup("x2")
		return false
	if _f == 700:
		print("[diag] y=%.2f flying=%s hp=%d bonus=%.1f pu_x2=%.1f fps_delta_hint=%d" % [
			_m.player.position.y, _m.player.flying(), _m.player.hp(), _m._bonus, _m._pu_x2, _f])
		_x2_ok = _m._bonus > 3.0 and _m._pu_x2 > 0.0 and _m._pu_x2 < 10.0
		var ok := _magnet_ok and _shield_ok and _rocket_ok and _x2_ok
		print("[powerup] mıknatıs=%s kalkan=%s roket=%s x2=%s -> %s" % [
			_magnet_ok, _shield_ok, _rocket_ok, _x2_ok, "PASS" if ok else "FAIL"])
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
