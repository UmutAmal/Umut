extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Guardians.tscn").instantiate(); root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	_v.new_game()
	var deal_ok: bool = _v._base == 20 and _v._wave == 1 and _v._enemies.size() >= 3
	# place tower: mana gate + tower grows
	_v._mana = 4
	var placed: bool = _v.place(0)
	var place_ok: bool = placed and _v._towers.size() == 1
	# tower fires on end_turn: front enemy takes dmg
	_v._towers = [{"dmg": 5}]; _v._enemies = [{"hp": 3, "atk": 2, "step": 3}]; _v._base = 20; _v._wave = 1
	_v.end_turn()  # 5 dmg kills 3hp enemy -> wave clear -> wave 2 spawns
	var fire_ok: bool = _v._wave == 2
	# enemy reaches base
	_v._towers = []; _v._enemies = [{"hp": 5, "atk": 4, "step": 1}]; _v._base = 20; _v._wave = 1
	_v.end_turn()  # step 1->0 -> base -4
	var base_ok: bool = _v._base == 16
	# base death
	_v._towers = []; _v._enemies = [{"hp": 5, "atk": 4, "step": 1}]; _v._base = 3; _v._over = false
	_v.end_turn()
	var lose_ok: bool = _v._over and _v._base == 0
	var ok := deal_ok and place_ok and fire_ok and base_ok and lose_ok
	print("[guardians] deal=%s place=%s fire=%s base=%s lose=%s -> %s" % [str(deal_ok),str(place_ok),str(fire_ok),str(base_ok),str(lose_ok),("PASS" if ok else "FAIL")])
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
