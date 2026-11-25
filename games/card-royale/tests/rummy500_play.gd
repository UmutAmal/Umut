extends SceneTree

var _v: Node
var _f := 0
func _c(r: int, s: int) -> PlayingCard: return PlayingCard.new(r, s)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Rummy500.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	_v.new_game()
	var deal_ok: bool = _v._hand.size() == 7 and _v._ai.size() == 7 and _v._stock.size() == 37

	_v.draw_stock()
	var draw_ok: bool = _v._hand.size() == 8 and _v._phase == "play"

	# meld a set of three 7s → scores 21, hand shrinks by 3
	_v._phase = "play"
	_v._hand = [_c(7, 0), _c(7, 1), _c(7, 2), _c(2, 0)]
	_v._sel = [0, 1, 2]
	_v._pscore = 0
	_v.meld()
	var meld_ok: bool = _v._pscore == 21 and _v._hand.size() == 1

	var ok: bool = deal_ok and draw_ok and meld_ok
	print("[rummy500] deal=%s draw=%s meld=%s -> %s" % [str(deal_ok), str(draw_ok), str(meld_ok), ("PASS" if ok else "FAIL")])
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
