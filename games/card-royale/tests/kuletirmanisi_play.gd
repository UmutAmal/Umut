extends SceneTree
## Spire Kaçışı — deck-builder combat: play cards for damage (energy-gated), end-turn foe
## strike with block soak, and a killing blow.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/KuleTirmanisi.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	_v.new_game()
	var deal_ok: bool = _v._hp == 30 and _v._ehp == 42 and _v._energy == 3 \
		and _v._hand.size() == 5 and _v._draw.size() == 6

	# a Strike deals 6 and costs 1 energy
	_v._hand = ["strike", "defend", "bash", "strike", "cleave"]
	_v._energy = 3
	_v._ehp = 42
	_v.play_card(0)
	var play_ok: bool = _v._ehp == 36 and _v._energy == 2 and _v._hand.size() == 4

	# no energy → can't play
	_v._energy = 0
	var gate_ok: bool = not _v.play_card(0)

	# block fully soaks the foe's intent
	_v._over = false
	_v._hp = 30
	_v._block = 10
	_v._intent = 9
	_v.end_turn()
	var block_ok: bool = _v._hp == 30 and _v._energy == 3

	# unblocked intent lands
	_v._over = false
	_v._hp = 30
	_v._block = 0
	_v._intent = 8
	_v.end_turn()
	var dmg_ok: bool = _v._hp == 22

	# killing blow wins
	_v._over = false
	_v._ehp = 3
	_v._energy = 3
	_v._hand = ["strike"]
	_v.play_card(0)
	var win_ok: bool = _v._over and _v._ehp == 0

	var ok: bool = deal_ok and play_ok and gate_ok and block_ok and dmg_ok and win_ok
	print("[kuletirmanisi] deal=%s play=%s gate=%s block=%s dmg=%s win=%s -> %s" % [
		str(deal_ok), str(play_ok), str(gate_ok), str(block_ok), str(dmg_ok), str(win_ok), ("PASS" if ok else "FAIL")])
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
