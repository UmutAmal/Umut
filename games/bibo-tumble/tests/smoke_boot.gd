extends SceneTree
## Bibo Tumble smoke: countdown gates the run, auto-run advances, checkpoint
## respawn, medals compute + persist per course, finishing unlocks the next
## course, course switching rebuilds the stage, movers actually move.
## Exit 0 = PASS. Run after --import (and delete the save file first).

var _f := 0
var _m: Node
var _x0 := 0.0
var _pre: Dictionary = {}   # stage-1 results carried to the final frame

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 4:
		# KABUK: boot menüde açılır; OYNA countdown'u başlatır
		if _m.state != "menu":
			print("[smoke] menu gate FAIL state=%s" % _m.state)
			quit(1)
			return true
		_m.select_course(int(_m.course_idx))
		return false
	if _f == 5:
		# countdown state: player must be frozen until GO
		if _m.state != "countdown" or _m.player.running:
			print("[smoke] countdown gate FAIL")
			quit(1)
			return true
		# skip the countdown for the test
		_m.state = "run"
		_m.player.running = true
		_x0 = _m.player.position.x
		return false
	if _f < 40:
		return false
	if _f >= 45:
		return _final()
	if _f > 40:
		return false

	var p = _m.player
	var boot_ok: bool = _m.COURSES.size() >= 3 and _m.plats.size() >= 8 and p != null
	var run_ok: bool = p.position.x > _x0 + 0.3

	# checkpoint: pass the flag -> flag set; fall -> respawn AT the checkpoint
	p.global_position = Vector3(_m.checkpoint_x + 1.0, _m._ground_y_at(_m.checkpoint_x) + 1.0, 0.0)
	_m._process(0.016) # detects checkpoint
	var cp_ok: bool = _m.checkpoint_reached
	# DÜŞÜŞ GÖSTERİSİ KAPATILIR: bu test oyunun MANTIĞINI sınıyor ve
	# `_physics_process`i doğrudan çağırıyor, yani ağaç zamanlayıcısı hiç
	# çalışmıyor. 650 ms'lik komedi duraklaması açıkken respawn asla olmaz ve
	# test asılır (yaşandı). Duraklamanın KENDİSİ `fall_show_check.gd` ile
	# ayrıca sınanır.
	p.dusus_gosteri_ms = 0.0
	p.global_position = Vector3(45.0, -7.0, 0.0)
	p._physics_process(0.016) # falls -> failed
	var cp_respawn_ok: bool = _m.fails >= 1 and absf(p.position.x - _m.checkpoint_x) < 2.0

	# announcer fired a line on fail
	var ann_ok: bool = _m._big != null and _m._big.text != ""

	# medal: force a gold-time finish on course 0 -> per-course save + unlock
	_m.time_run = 12.0
	_m._on_finish()
	var bus = root.get_node("/root/SaveBus")
	var medal_ok: bool = _m.medal_for(12.0) == "ALTIN" and _m.best_medal == "ALTIN"
	var save_ok: bool = float(bus.get_value("best_time_0", 0.0)) > 0.0
	var unlock_ok: bool = int(bus.get_value("course_unlocked", 0)) >= 1
	var panel_ok: bool = _m._panel.visible and _m._next_btn.visible and not _m._next_btn.disabled

	# course switch: load course 1 -> new stage, movers, per-course record isolation
	_m._load_course(1)
	var c1 := true
	c1 = c1 and _m.plats.size() == 9 and absf(_m.finish_x - 78.0) < 0.1
	c1 = c1 and _m._movers.size() == 2 and _m.state == "countdown" and not _m.player.running
	c1 = c1 and _m.best_time == 0.0 and _m.best_medal == "" # fresh record slot
	# arm the mover at a quarter period; the ENGINE's physics ticks (which run in
	# physics context — direct sets from here are silently ignored by
	# sync_to_physics) will hold it near peak amplitude by the check frame.
	var mv: Dictionary = _m._movers[0]
	mv["t"] = PI / (2.0 * float(mv["spd"]))
	# locked: course 2 must refuse while only 1 is unlocked
	_m.select_course(2)
	_pre = {
		"boot": boot_ok, "run": run_ok, "cp": cp_ok, "cp_respawn": cp_respawn_ok,
		"ann": ann_ok, "medal": medal_ok, "save": save_ok, "unlock": unlock_ok,
		"panel": panel_ok, "c1": c1,
		"lock": _m.course_idx == 1,
		"anim": (p.get("_rig") as Node) != null,
	}
	return false

func _final() -> bool:
	var mv: Dictionary = _m._movers[0]
	var mb = mv["body"]
	var base_y: float = float(mv["base"].y)
	var mover_ok: bool = absf(mb.position.y - base_y) > float(mv["amp"]) * 0.5

	var ok: bool = mover_ok
	for k in _pre:
		ok = ok and bool(_pre[k])
	print("[smoke] boot=%s run=%s cp=%s cp_respawn=%s ann=%s medal=%s save=%s unlock=%s panel=%s course2=%s mover=%s lock=%s anim=%s -> %s" % [
		str(_pre["boot"]), str(_pre["run"]), str(_pre["cp"]), str(_pre["cp_respawn"]),
		str(_pre["ann"]), str(_pre["medal"]), str(_pre["save"]), str(_pre["unlock"]),
		str(_pre["panel"]), str(_pre["c1"]), str(mover_ok), str(_pre["lock"]),
		str(_pre["anim"]), ("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

## TESTİ İDEMPOTENT YAP — kaydı sıfırla.
## NEDEN: bu test "ilk kez" davranışını doğruluyor (hikâye bölümü açılır / günlük tablo
## bir satır olur / seçili parkur varsayılan). Kayıt kalıcı olduğu için İKİNCİ koşuda
## varsayım bozuluyordu ve test ÇÖKÜYORDU — yani taze kurulumda yeşil, oynanmış cihazda
## kırmızı: en kötü türden sahte güven. (Ölçüldü: tools/qa/run_tests.py --twice)
## Oyun DOĞRU çalışıyordu; yanlış olan testin varsayımıydı.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
