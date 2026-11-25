extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/DungeonCards.tscn").instantiate(); root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	_v.new_game()
	var deal_ok: bool = _v._base == 15 and _v._enemies.size() >= 3
	# arm trap on tile 2
	_v._sel = 0; _v._mana = 3
	var armed: bool = _v.arm(2)
	var arm_ok: bool = armed and int(_v._tiles[2]) > 0
	# trap fires: enemy stepping onto trapped tile takes dmg + trap consumed
	_v._tiles = [0, 0, 10, 0, 0]
	_v._enemies = [{"hp": 6, "atk": 2, "pos": 3}]   # pos 3->2 (trapped, 10 dmg kills)
	_v._base = 15; _v._wave = 4   # son dalga: temizlenince zafer (respawn yok)
	_v.end_turn()
	var fire_ok: bool = int(_v._tiles[2]) == 0 and _v._over
	# enemy reaches base
	_v._over = false; _v._wave = 1
	_v._tiles = [0, 0, 0, 0, 0]
	_v._enemies = [{"hp": 6, "atk": 3, "pos": 1}]   # pos 1->0 -> base
	_v._base = 15
	_v.end_turn()
	var base_ok: bool = _v._base == 12
	var ok := deal_ok and arm_ok and fire_ok and base_ok
	print("[dungeoncards] deal=%s arm=%s fire=%s base=%s -> %s" % [str(deal_ok),str(arm_ok),str(fire_ok),str(base_ok),("PASS" if ok else "FAIL")])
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
