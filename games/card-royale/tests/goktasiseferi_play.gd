extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/GoktasiSeferi.tscn").instantiate(); root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	_v.new_game()
	var deal_ok: bool = _v._hp == 40 and _v._kills == 0 and _v._hand.size() == 5 and _v._deck.size() >= 12
	# kill foe -> reward phase; deck grows on pick; next foe stronger
	_v._hand = ["execute","slash","slash","slash","slash"]; _v._energy = 3; _v._ehp = 8
	_v.play_card(0)  # 18 dmg kills
	var reward_ok: bool = _v._phase == "reward" and _v._kills == 1
	var dsz: int = _v._deck.size()
	_v.pick_reward(0)
	var grow_ok: bool = _v._deck.size() == dsz + 1 and _v._phase == "fight" and _v._emax > 20
	# win at 6 kills
	_v._kills = 5; _v._ehp = 3; _v._energy = 3; _v._hand = ["execute"]
	_v.play_card(0)
	var win_ok: bool = _v._over and _v._kills == 6
	# soak
	_v.new_game(); _v._hp = 40; _v._block = 5; _v._intent = 8; _v._hand = []
	_v.end_turn()
	var soak_ok: bool = _v._hp == 37
	var ok := deal_ok and reward_ok and grow_ok and win_ok and soak_ok
	print("[goktasiseferi] deal=%s reward=%s grow=%s win=%s soak=%s -> %s" % [str(deal_ok),str(reward_ok),str(grow_ok),str(win_ok),str(soak_ok),("PASS" if ok else "FAIL")])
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
