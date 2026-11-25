extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/GolgeHirsizi.tscn").instantiate(); root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	_v.new_game()
	var deal_ok: bool = _v._shadow == 3 and _v._hand.size() == 5 and _v._gold == 0
	_v._hand = ["steal","sneak","douse","grab","steal"]; _v._shadow = 3; _v._gold = 0; _v._alarm = 5; _v._guard = 3
	_v.play_card(0)  # steal: +4 gold, +1 alarm
	var steal_ok: bool = _v._gold == 4 and _v._alarm == 6 and _v._shadow == 2
	_v.play_card(0)  # sneak: guard 3->0
	var sneak_ok: bool = _v._guard == 0
	# no shadow gate
	_v._shadow = 0
	var gate_ok: bool = not _v.play_card(0)
	# win at goal
	_v._over = false; _v._gold = 22; _v._shadow = 3; _v._hand = ["grab"]
	_v.play_card(0)  # +7 -> 29 >= 24
	var win_ok: bool = _v._over and _v._gold >= 24
	# lose at alarm 10
	_v.new_game(); _v._alarm = 8; _v._guard = 4; _v._hand = []
	_v.end_turn()
	var lose_ok: bool = _v._over and _v._alarm >= 10
	var ok := deal_ok and steal_ok and sneak_ok and gate_ok and win_ok and lose_ok
	print("[golgehirsizi] deal=%s steal=%s sneak=%s gate=%s win=%s lose=%s -> %s" % [str(deal_ok),str(steal_ok),str(sneak_ok),str(gate_ok),str(win_ok),str(lose_ok),("PASS" if ok else "FAIL")])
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
