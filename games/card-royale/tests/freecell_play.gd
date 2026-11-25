extends SceneTree
## FreeCell logic: deal shape, rules, run detection, supermove capacity, a legal move, a
## cell park, and a crafted near-win that auto-completes.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/FreeCell.tscn").instantiate()
	root.add_child(_v)

func _clear() -> void:
	for id in _v._pile_ids():
		_v.pile(id).cards.clear()

func _put(pile_id: String, card_id: String) -> void:
	var c = _v.find(card_id)
	c.face_up = true
	_v.pile(pile_id).cards.append(c)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game(999, false)
	# deal: 52 across 8 cols (7,7,7,7,6,6,6,6), all face up, cells + foundations empty
	var tab_total := 0
	var sizes_ok := true
	var all_face := true
	for c in 8:
		var p = _v.pile("t%d" % c)
		tab_total += p.size()
		if (c < 4 and p.size() != 7) or (c >= 4 and p.size() != 6):
			sizes_ok = false
		for card in p.cards:
			if not card.face_up:
				all_face = false
	var slots_empty := true
	for i in 4:
		if not _v.pile("c%d" % i).is_empty() or not _v.pile("f%d" % i).is_empty():
			slots_empty = false
	var deal_ok: bool = tab_total == 52 and sizes_ok and all_face and slots_empty

	# supermove: fresh deal has 4 empty cells, 0 empty cols → 5 cards to a non-empty column
	var super_ok: bool = _v.max_supermove("t0") == 5

	var rules_ok: bool = FreeCell.can_stack_tableau(PlayingCard.new(6, PlayingCard.Suit.HEARTS), PlayingCard.new(7, PlayingCard.Suit.SPADES)) \
		and FreeCell.can_stack_tableau(PlayingCard.new(5, 0), null) \
		and FreeCell.can_stack_foundation(PlayingCard.new(1, PlayingCard.Suit.CLUBS), null) \
		and FreeCell.is_run([PlayingCard.new(7, PlayingCard.Suit.SPADES, true), PlayingCard.new(6, PlayingCard.Suit.HEARTS, true), PlayingCard.new(5, PlayingCard.Suit.SPADES, true)]) \
		and not FreeCell.is_run([PlayingCard.new(7, PlayingCard.Suit.SPADES, true), PlayingCard.new(6, PlayingCard.Suit.SPADES, true)])

	# a legal move + a free-cell park
	_clear()
	_put("t0", "0_7")   # 7♠
	_put("t1", "1_6")   # 6♥
	_v._layout(false)
	var did: bool = _v.do_move("t1", 0, "t0")           # 6♥ onto 7♠
	var move_ok: bool = did and _v.pile("t0").size() == 2
	var didc: bool = _v.do_move("t0", 1, "c0")          # park 6♥ into a free cell
	var cell_ok: bool = didc and _v.pile("c0").size() == 1 and _v.pile("t0").size() == 1

	# crafted near-win → auto-complete
	_clear()
	for suit in 4:
		for r in range(1, 13):
			_put("f%d" % suit, "%d_%d" % [suit, r])
	for suit in 4:
		_put("t%d" % suit, "%d_13" % suit)
	_v._layout(false)
	var kings := 0
	for suit in 4:
		if _v.try_auto_foundation("t%d" % suit):
			kings += 1
	var win_ok: bool = kings == 4 and _v.is_won() and _v._won

	var ok: bool = deal_ok and super_ok and rules_ok and move_ok and cell_ok and win_ok
	print("[fc] deal=%s super5=%s rules=%s move=%s cell=%s win=%s(k=%d) -> %s" % [
		str(deal_ok), str(super_ok), str(rules_ok), str(move_ok), str(cell_ok), str(win_ok), kings,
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
