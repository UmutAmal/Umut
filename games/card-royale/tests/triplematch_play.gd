extends SceneTree
## Triple Match: three same-rank taps clear + refill; a non-triple clears the selection.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/TripleMatch.tscn").instantiate()
	root.add_child(_v)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game(202)
	var deal_ok: bool = _v._board.size() == 9 and _v._stock.size() == 43

	# force three of a kind into slots 0,1,2 and clear them
	_v._board[0] = PlayingCard.new(7, 0, true)
	_v._board[1] = PlayingCard.new(7, 1, true)
	_v._board[2] = PlayingCard.new(7, 2, true)
	var m0: int = _v._matches
	var stock0: int = _v._stock.size()
	_v.tap(0)
	_v.tap(1)
	_v.tap(2)
	var triple_ok: bool = _v._matches == m0 + 1 and _v._stock.size() == stock0 - 3 and _v._sel.is_empty()

	# a non-triple just clears the selection (no match)
	_v._board[0] = PlayingCard.new(3, 0, true)
	_v._board[1] = PlayingCard.new(4, 1, true)
	_v._board[2] = PlayingCard.new(5, 2, true)
	var m1: int = _v._matches
	_v.tap(0)
	_v.tap(1)
	_v.tap(2)
	var nontriple_ok: bool = _v._matches == m1 and _v._sel.is_empty()

	var ok: bool = deal_ok and triple_ok and nontriple_ok
	print("[triple] deal=%s triple=%s nontriple=%s -> %s" % [
		str(deal_ok), str(triple_ok), str(nontriple_ok), ("PASS" if ok else "FAIL")])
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
