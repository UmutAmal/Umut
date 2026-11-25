extends SceneTree

var _v: Node
var _f := 0
func _c(r: int, s: int) -> PlayingCard: return PlayingCard.new(r, s)

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Casino.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	_v.new_game()
	var deal_ok: bool = _v._table.size() == 4 and _v._hand.size() == 4 and _v._ai.size() == 4

	# capture: play a 7 while a 7 sits on the table → both go to your pile
	_v._turn = "p"
	_v._over = false
	_v._table = [_c(7, 0), _c(4, 1)]
	_v._hand = [_c(7, 2), _c(9, 0)]
	_v._ai = [_c(2, 0), _c(3, 0)]
	_v._pcap = []
	_v.play(0)
	var capture_ok: bool = _v._pcap.size() >= 2

	# no match trails: play a 9 onto a table without a 9
	_v._turn = "p"
	_v._over = false
	_v._table = [_c(4, 1)]
	_v._hand = [_c(9, 2)]
	_v._ai = [_c(2, 0)]
	_v._pcap = []
	_v.play(0)
	var has9 := false
	for c in _v._table:
		if c.rank == 9:
			has9 = true
	var trail_ok: bool = _v._pcap.is_empty() and has9   # your 9 trailed, captured nothing

	var ok: bool = deal_ok and capture_ok and trail_ok
	print("[casino] deal=%s capture=%s trail=%s -> %s" % [str(deal_ok), str(capture_ok), str(trail_ok), ("PASS" if ok else "FAIL")])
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
