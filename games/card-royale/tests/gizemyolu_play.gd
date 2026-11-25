extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/GizemYolu.tscn").instantiate(); root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	_v.new_game()
	var deal_ok: bool = _v._base == 18 and _v._enemies.size() == 3
	# place unit into lane 1
	_v._sel = 0; _v._mana = 4
	var placed: bool = _v.place(1)
	var place_ok: bool = placed and _v._units[1].size() == 1
	# lane fight: unit vs front foe (mutual damage)
	_v._units = [[], [{"atk": 6, "hp": 5}], []]
	_v._enemies = [[], [{"hp": 4, "atk": 2, "step": 2}], []]
	_v._resolve_lane(1)
	var fight_ok: bool = _v._enemies[1].is_empty()   # 6 dmg kills 4hp foe
	# enemy reaches base when lane empty
	_v._units = [[], [], []]
	_v._enemies = [[{"hp": 3, "atk": 5, "step": 1}], [], []]
	_v._base = 18
	_v._resolve_lane(0)  # step 1->0, no unit -> base -5
	var base_ok: bool = _v._base == 13
	var ok := deal_ok and place_ok and fight_ok and base_ok
	print("[gizemyolu] deal=%s place=%s fight=%s base=%s -> %s" % [str(deal_ok),str(place_ok),str(fight_ok),str(base_ok),("PASS" if ok else "FAIL")])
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
