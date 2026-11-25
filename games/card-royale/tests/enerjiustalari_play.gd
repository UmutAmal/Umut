extends SceneTree
var _v: Node
var _f := 0
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/EnerjiUstalari.tscn").instantiate(); root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	_v.new_game()
	var deal_ok: bool = _v._php == 30 and _v._ehp == 30 and _v._hand.size() == 4
	# summon: mana gate + board grows (deterministik el)
	_v._hand = [{"name":"T","cost":2,"atk":2,"hp":2}]
	_v._mana = 3
	var before: int = _v._board.size()
	var summoned: bool = _v.summon(0)
	var summon_ok: bool = summoned and _v._board.size() == before + 1
	# mana gate: cost>mana reddedilir
	_v._mana = 0
	var gate_ok: bool = not _v.summon(0)
	# attack hero when enemy board empty
	_v._eboard = []
	_v._board = [{"name":"X","atk":5,"hp":3,"ready":true,"energy":1}]
	_v._ehp = 30
	var atk_ok: bool = _v.attack_hero(0) and _v._ehp == 25
	# win
	_v._board = [{"name":"X","atk":30,"hp":3,"ready":true,"energy":1}]; _v._ehp = 5; _v._eboard = []; _v._over = false
	_v.attack_hero(0)
	var win_ok: bool = _v._over and _v._ehp == 0
	# enerji: enerjisiz saldıramaz; takınca saldırabilir
	_v.new_game(); _v._mana = 6
	var pi: int = _v._board.size()
	_v.summon(0)
	_v._sel = pi; _v._attached = false
	var before_e: bool = _v.can_attack(_v._board[pi])  # ready=false + energy0 -> false
	_v._board[pi]["ready"] = true
	var no_energy: bool = not _v.can_attack(_v._board[pi])
	_v.attach_energy()
	var extra_ok: bool = (not before_e) and no_energy and _v.can_attack(_v._board[pi])
	var ok := deal_ok and summon_ok and gate_ok and atk_ok and win_ok and extra_ok
	print("[enerjiustalari] deal=%s summon=%s gate=%s atk=%s win=%s extra=%s -> %s" % [str(deal_ok),str(summon_ok),str(gate_ok),str(atk_ok),str(win_ok),str(extra_ok),("PASS" if ok else "FAIL")])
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
