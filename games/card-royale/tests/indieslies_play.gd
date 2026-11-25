extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/IndiesLies.tscn").instantiate(); root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	_v.new_game()
	var deal_ok: bool = _v._foes.size() == 3 and _v._hp == 34
	# target foe 1, jab hits only it
	_v.select_target(1); _v._hand = ["jab","ward","blast","pierce","jab"]; _v._energy = 3
	var before: int = int(_v._foes[1]["hp"])
	_v.play_card(0)  # jab 5 to target 1
	var single_ok: bool = int(_v._foes[1]["hp"]) == before - 5 and int(_v._foes[0]["hp"]) == int(_v._foes[0]["max"])
	# blast hits all
	_v._energy = 3
	_v.play_card(1)  # blast(now idx1 after removal) aoe 4
	var aoe_ok: bool = int(_v._foes[0]["hp"]) < int(_v._foes[0]["max"]) and int(_v._foes[2]["hp"]) < int(_v._foes[2]["max"])
	# kill all -> win
	_v.new_game()
	for k in 3: _v._foes[k]["hp"] = 1
	_v._energy = 3; _v._hand = ["blast"]
	_v.play_card(0)
	var win_ok: bool = _v._over and _v._alive() == 0
	var ok := deal_ok and single_ok and aoe_ok and win_ok
	print("[indieslies] deal=%s single=%s aoe=%s win=%s -> %s" % [str(deal_ok),str(single_ok),str(aoe_ok),str(win_ok),("PASS" if ok else "FAIL")])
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
