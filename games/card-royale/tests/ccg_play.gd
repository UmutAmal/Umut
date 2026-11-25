extends SceneTree
## CCG battler: summon (mana-gated), attack hero, minion trade + cleanup, and a lethal hit.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Ccg.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	_v.new_game()
	var deal_ok: bool = _v._php == 30 and _v._ehp == 30 and _v._mana == 1 and _v._hand.size() == 4 and _v._board.is_empty()

	_v._hand = [{"name": "X", "cost": 1, "atk": 2, "hp": 3}]
	_v._mana = 3
	_v.summon(0)
	var summon_ok: bool = _v._board.size() == 1 and _v._mana == 2 and _v._board[0]["ready"] == false

	_v._mana = 0
	_v._hand = [{"name": "Y", "cost": 5, "atk": 1, "hp": 1}]
	var gate_ok: bool = not _v.summon(0)

	_v._board = [{"name": "A", "atk": 4, "hp": 3, "ready": true}]
	_v._eboard = []
	_v._ehp = 30
	_v._over = false
	_v.attack_hero(0)
	var hero_ok: bool = _v._ehp == 26 and _v._board[0]["ready"] == false

	_v._board = [{"name": "A", "atk": 5, "hp": 3, "ready": true}]
	_v._eboard = [{"name": "B", "atk": 2, "hp": 4}]
	_v._over = false
	_v.attack_minion(0, 0)
	var trade_ok: bool = _v._eboard.is_empty() and _v._board.size() == 1 and _v._board[0]["hp"] == 1

	_v._board = [{"name": "A", "atk": 10, "hp": 3, "ready": true}]
	_v._eboard = []
	_v._ehp = 5
	_v._over = false
	_v.attack_hero(0)
	var win_ok: bool = _v._over and _v._ehp == 0

	var ok: bool = deal_ok and summon_ok and gate_ok and hero_ok and trade_ok and win_ok
	print("[ccg] deal=%s summon=%s gate=%s hero=%s trade=%s win=%s -> %s" % [
		str(deal_ok), str(summon_ok), str(gate_ok), str(hero_ok), str(trade_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
