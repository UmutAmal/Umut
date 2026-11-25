extends SceneTree
## Günlük determinizm: ilk 12 engelin tür dizisini basar (iki boot aynı olmalı).
var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		root.get_node("/root/SaveBus").set_value("daily_next", true)
		_m.begin_run()
		return false
	if _f == 30:
		_m.player.distance = 100.0   # havuz sabit kalsın diye ileri sar
		for i in 30:
			_m._spawn_segment()
		var kinds: Array = []
		for o in _m._obstacles:
			kinds.append(String(o["kind"]))
			if kinds.size() >= 12:
				break
		print("[dump] %s" % ",".join(PackedStringArray(kinds)))
		quit(0)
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
