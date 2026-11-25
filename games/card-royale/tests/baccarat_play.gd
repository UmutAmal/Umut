extends SceneTree
## Baccarat: hand value (mod 10, tens=0), the banker third-card rule table, and a settled coup.

var _v: Node
var _f := 0

func _c(r: int, s: int) -> PlayingCard:
	return PlayingCard.new(r, s)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Baccarat.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	# value: K(0)+7 = 7 ; 9+8 = 17 → 7 ; 5+5 = 10 → 0
	var value_ok: bool = _v._val([_c(13, 0), _c(7, 0)]) == 7 \
		and _v._val([_c(9, 0), _c(8, 0)]) == 7 \
		and _v._val([_c(5, 0), _c(5, 1)]) == 0

	# banker rule table samples
	var rule_ok: bool = _v._banker_draws(2, 5) == true \
		and _v._banker_draws(3, 8) == false \
		and _v._banker_draws(7, 5) == false \
		and _v._banker_draws(6, 6) == true \
		and _v._banker_draws(5, 3) == false

	# a full coup settles to a valid winner with both hands dealt (2 or 3 cards)
	var w: String = _v.deal_round()
	var coup_ok: bool = (w == "P" or w == "B" or w == "T") \
		and _v._player.size() >= 2 and _v._player.size() <= 3 \
		and _v._banker.size() >= 2 and _v._banker.size() <= 3

	var ok: bool = value_ok and rule_ok and coup_ok
	print("[baccarat] value=%s rule=%s coup=%s(w=%s) -> %s" % [
		str(value_ok), str(rule_ok), str(coup_ok), w, ("PASS" if ok else "FAIL")])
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
