extends SceneTree
## Video Poker: hand evaluation across categories + the deal/draw flow.

var _v: Node
var _f := 0

func _c(r: int, s: int) -> PlayingCard:
	return PlayingCard.new(r, s)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/VideoPoker.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	var eval_ok: bool = Poker.evaluate([_c(1, 0), _c(10, 0), _c(11, 0), _c(12, 0), _c(13, 0)])["name"] == "ROYAL FLUSH" \
		and Poker.evaluate([_c(7, 0), _c(7, 1), _c(7, 2), _c(7, 3), _c(2, 0)])["name"] == "DÖRTLÜ" \
		and Poker.evaluate([_c(7, 0), _c(7, 1), _c(7, 2), _c(2, 0), _c(2, 1)])["name"] == "FULL HOUSE" \
		and Poker.evaluate([_c(2, 0), _c(5, 0), _c(7, 0), _c(9, 0), _c(13, 0)])["name"] == "FLUSH" \
		and Poker.evaluate([_c(5, 0), _c(6, 1), _c(7, 0), _c(8, 1), _c(9, 0)])["name"] == "KENT" \
		and Poker.evaluate([_c(11, 0), _c(11, 1), _c(3, 0), _c(5, 1), _c(8, 0)])["name"] == "VALE+" \
		and int(Poker.evaluate([_c(3, 0), _c(3, 1), _c(5, 0), _c(8, 1), _c(9, 0)])["pay"]) == 0

	_v.deal()
	var deal_ok: bool = _v._hand.size() == 5 and _v._state == "draw"
	_v._held = [true, true, true, true, true]   # hold all → hand unchanged, evaluate
	_v.draw()
	var draw_ok: bool = _v._state == "deal"

	var ok: bool = eval_ok and deal_ok and draw_ok
	print("[vpoker] eval=%s deal=%s draw=%s -> %s" % [str(eval_ok), str(deal_ok), str(draw_ok), ("PASS" if ok else "FAIL")])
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
