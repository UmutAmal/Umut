extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/RogueAdv.tscn").instantiate(); root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	# relic coil: +1 energy
	_v._relic = "coil"; _v.new_game()
	_v._relic = "coil"; _v._base_energy = 3; _v._dmg_bonus = 0
	# force each relic effect through new_game path
	_v._relic = "fang"; _v.new_game_relic("fang")
	var fang_ok: bool = _v.card_dmg("strike") == 8   # 6 + 2
	_v.new_game_relic("coil")
	var coil_ok: bool = _v._base_energy == 4 and _v._energy == 4
	_v.new_game_relic("shell")
	var shell_ok: bool = _v._block == 8
	_v.new_game_relic("heart")
	var heart_ok: bool = _v._max_hp == 40 and _v._hp == 40
	# strike deals dmg, kills foe
	_v.new_game_relic("coil"); _v._hand = ["strike","defend","heavy","cleave","strike"]; _v._energy = 4; _v._ehp = 6
	_v.play_card(0)
	var kill_ok: bool = _v._over and _v._ehp == 0
	var ok := fang_ok and coil_ok and shell_ok and heart_ok and kill_ok
	print("[rogueadv] fang=%s coil=%s shell=%s heart=%s kill=%s -> %s" % [str(fang_ok),str(coil_ok),str(shell_ok),str(heart_ok),str(kill_ok),("PASS" if ok else "FAIL")])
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
