extends SceneTree

var _v: Node
var _f := 0
func _c(r: int, s: int) -> PlayingCard: return PlayingCard.new(r, s)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Yaniv.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	_v.new_game()
	var deal_ok: bool = _v._hand.size() == 5 and _v._ai.size() == 5 and _v._stock.size() == 41
	var group_ok: bool = _v._valid_group([_c(7, 0)]) \
		and _v._valid_group([_c(7, 0), _c(7, 1), _c(7, 2)]) \
		and _v._valid_group([_c(5, 1), _c(6, 1), _c(7, 1)]) \
		and not _v._valid_group([_c(5, 1), _c(6, 2), _c(9, 1)])
	var value_ok: bool = _v.hand_value([_c(1, 0), _c(13, 0)]) == 11
	# call Yaniv on a low hand vs a high AI hand → win
	_v._turn = "p"
	_v._over = false
	_v._hand = [_c(1, 0), _c(2, 1), _c(3, 2)]     # value 6
	_v._ai = [_c(13, 0), _c(13, 1), _c(10, 2)]    # value 30
	_v.call_yaniv()
	var yaniv_ok: bool = _v._over
	var ok: bool = deal_ok and group_ok and value_ok and yaniv_ok
	print("[yaniv] deal=%s group=%s value=%s yaniv=%s -> %s" % [str(deal_ok), str(group_ok), str(value_ok), str(yaniv_ok), ("PASS" if ok else "FAIL")])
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
