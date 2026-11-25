extends SceneTree
## War: 26/26 split, a round conserves all 52 cards and returns a valid result.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/War.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game()
	var split_ok: bool = _v._p1.size() == 26 and _v._p2.size() == 26
	var r: String = _v.play_round()
	var result_ok: bool = r == "p1" or r == "p2" or r == "war" or r == "over"
	var conserve_ok: bool = _v._p1.size() + _v._p2.size() + _v._table.size() == 52

	# play many rounds; totals stay conserved and the game trends toward an end
	var n := 0
	while not _v._over and n < 3000:
		_v.play_round()
		n += 1
	var end_conserve: bool = _v._p1.size() + _v._p2.size() + _v._table.size() == 52

	var ok: bool = split_ok and result_ok and conserve_ok and end_conserve
	print("[war] split=%s result=%s conserve=%s end=%s(rounds=%d over=%s) -> %s" % [
		str(split_ok), str(result_ok), str(conserve_ok), str(end_conserve), n, str(_v._over),
		("PASS" if ok else "FAIL")])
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
