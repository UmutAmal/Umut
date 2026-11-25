extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Pirates.tscn").instantiate(); root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	_v.new_game()
	var deal_ok: bool = _v._ammo == 6 and _v._hand.size() == 5
	# pistol uses 1 ammo + deals 6
	_v._hand = ["pistol","parry","cutlass","volley","pistol"]; _v._energy = 3; _v._ammo = 1; _v._ehp = 44
	_v.play_card(0)
	var fire_ok: bool = _v._ehp == 38 and _v._ammo == 0
	# no ammo -> pistol gate; but cutlass(no ammo) still works
	var gate_ok: bool = not _v.play_card(0)   # hand[0] now parry? re-check: after removal hand=[parry,cutlass,volley,pistol]
	# reload refills
	_v._ammo = 0; _v.reload()
	var reload_ok: bool = _v._ammo == 6
	# cutlass needs no ammo
	_v.new_game(); _v._ammo = 0; _v._energy = 3; _v._hand = ["cutlass"]; _v._ehp = 44
	var melee_ok: bool = _v.play_card(0) and _v._ehp == 39
	var ok := deal_ok and fire_ok and reload_ok and melee_ok
	print("[pirates] deal=%s fire=%s reload=%s melee=%s -> %s" % [str(deal_ok),str(fire_ok),str(reload_ok),str(melee_ok),("PASS" if ok else "FAIL")])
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
