extends SceneTree
## Döner çark doğrulaması (ÇARK OKULU, kurs 12): 2 çark kurulur, pivot döner,
## kol yoluna giren oyuncu bonk yer (hit_cooldown>0). Exit 0 = PASS.

var _f := 0
var _m: Node
var _rot0 := 0.0
var _built := false
var _spin := false
var _bonk := false
var _cx := 0.0

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		root.get_node("/root/SaveBus").set_value("course_unlocked", 19)
		_m.select_course(12)
		return false
	if _f == 30:
		var wheels: Array = _m._wheels
		_built = wheels.size() == 2
		if not _built:
			print("[wheel] kuruldu=false -> FAIL")
			quit(1)
			return true
		_rot0 = (wheels[0]["pivot"] as Node3D).rotation.z
		_cx = wheels[0]["cx"]
		_m.state = "run"
		_m.player.running = true
		return false
	if _f == 55:
		_spin = absf((_m._wheels[0]["pivot"] as Node3D).rotation.z - _rot0) > 0.1
		return false
	if _f > 55 and _f < 400 and not _bonk:
		# koşucuyu kol bandında tut, kolun süpürmesini bekle
		_m.player.global_position = Vector3(_cx + 1.4, 0.75, 0.0)
		_m.player.velocity = Vector3.ZERO
		if _m.player.hit_cooldown > 0.0:
			_bonk = true
		return false
	if _f >= 400 or _bonk:
		var ok := _built and _spin and _bonk
		print("[wheel] kuruldu=%s dönüyor=%s bonk=%s -> %s" % [_built, _spin, _bonk, "PASS" if ok else "FAIL"])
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
