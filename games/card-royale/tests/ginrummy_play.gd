extends SceneTree
## Gin Rummy + the Rummy meld helper: is_set/is_run, deadwood, and the draw/discard flow.

var _v: Node
var _f := 0

func _c(r: int, s: int) -> PlayingCard:
	return PlayingCard.new(r, s)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/GinRummy.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	var meld_ok: bool = Rummy.is_set([_c(7, 0), _c(7, 1), _c(7, 2)]) \
		and Rummy.is_run([_c(5, 1), _c(6, 1), _c(7, 1)]) \
		and not Rummy.is_run([_c(5, 1), _c(6, 2), _c(7, 1)]) \
		and not Rummy.is_set([_c(7, 0), _c(8, 1), _c(7, 2)])

	# hand: run 5-6-7♥ + set 9♠9♥9♦ (melded) + leftover K♣(10) + 2♠(2) → deadwood 12
	var hand := [_c(5, 1), _c(6, 1), _c(7, 1), _c(9, 0), _c(9, 1), _c(9, 2), _c(13, 3), _c(2, 0)]
	var dw_ok: bool = Rummy.deadwood(hand) == 12
	# an all-melded hand has 0 deadwood (gin)
	var gin_ok: bool = Rummy.deadwood([_c(5, 1), _c(6, 1), _c(7, 1), _c(9, 0), _c(9, 1), _c(9, 2)]) == 0

	# flow: draw grows the hand to 11, discard returns it to 10
	_v.new_game()
	var deal_ok: bool = _v._hand.size() == 10 and _v._ai.size() == 10 and _v._discard.size() == 1
	_v.draw_stock()
	var drew_ok: bool = _v._hand.size() == 11 and _v._phase == "discard"
	_v.discard(0)
	var disc_ok: bool = _v._hand.size() == 10

	var ok: bool = meld_ok and dw_ok and gin_ok and deal_ok and drew_ok and disc_ok
	print("[gin] meld=%s deadwood=%s gin=%s deal=%s draw=%s discard=%s -> %s" % [
		str(meld_ok), str(dw_ok), str(gin_ok), str(deal_ok), str(drew_ok), str(disc_ok), ("PASS" if ok else "FAIL")])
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
