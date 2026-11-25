extends SceneTree
## Card Royale smoke: core deck/card model + procedural CardArt + hub boot. Exit 0 = PASS.

var _f := 0
var _main: Node

func _initialize() -> void:
	_wipe_save()
	_main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_main)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 4:
		return false

	# ---- deck: exactly 52 unique cards ----
	var deck: Array = Deck.standard()
	var ids := {}
	for c in deck:
		ids[c.id()] = true
	var deck_ok: bool = deck.size() == 52 and ids.size() == 52

	# ---- card model: labels + colour ----
	var ace := PlayingCard.new(1, PlayingCard.Suit.SPADES, true)
	var king := PlayingCard.new(13, PlayingCard.Suit.HEARTS, true)
	var ten := PlayingCard.new(10, PlayingCard.Suit.DIAMONDS, true)
	var model_ok: bool = ace.rank_label() == "A" and king.rank_label() == "K" \
		and ten.rank_label() == "10" and PlayingCard.new(11, 0).rank_label() == "J" \
		and PlayingCard.new(12, 0).rank_label() == "Q" \
		and king.is_red() and ten.is_red() and not ace.is_red()

	# ---- deterministic shuffle: same seed → same order ----
	var a: Array = Deck.standard()
	var b: Array = Deck.standard()
	Deck.shuffle(a, Deck.make_rng(1234))
	Deck.shuffle(b, Deck.make_rng(1234))
	var same := true
	for i in a.size():
		if a[i].id() != b[i].id():
			same = false
	var seed_ok: bool = same and a.size() == 52

	# ---- CardArt: instantiates + draws a face and a back without error ----
	var art_ok := true
	var probe := CardArt.new()
	probe.size = Vector2(120, 168)
	probe.set_card(ace)
	_main.add_child(probe)
	var back := CardArt.new()
	back.size = Vector2(120, 168)
	back.set_card(PlayingCard.new(7, PlayingCard.Suit.CLUBS, false))
	_main.add_child(back)
	# pip layouts defined for every number rank
	for r in range(2, 11):
		if CardArt._pips(r).size() != r:
			art_ok = false

	# ---- hub booted with the title + full catalog ----
	var title_ok := false
	for n in _main.get_children():
		if n is Label and String(n.text) == "CARD ROYALE":
			title_ok = true
	var catalog_ok: bool = _main.total_games() >= 45

	# ---- Klondike deal + rules ----
	var g := Klondike.new()
	g.deal(Deck.make_rng(777))
	var tab_total := 0
	var tops_up := true
	var buried_down := true
	for col in 7:
		var pile: Pile = g.tableau[col]
		tab_total += pile.size()
		if pile.size() != col + 1:
			tops_up = false
		for i in pile.size():
			var up: bool = pile.at(i).face_up
			if i == pile.size() - 1 and not up:
				tops_up = false
			if i < pile.size() - 1 and up:
				buried_down = false
	var deal_ok: bool = tab_total == 28 and g.stock.size() == 24 and g.waste.is_empty() \
		and g.foundations.size() == 4 and tops_up and buried_down
	# rules: red 6 on black 7 = ok; empty foundation takes only an Ace; up-by-suit
	var rules_ok: bool = Klondike.can_stack_tableau(PlayingCard.new(6, PlayingCard.Suit.HEARTS), PlayingCard.new(7, PlayingCard.Suit.SPADES)) \
		and not Klondike.can_stack_tableau(PlayingCard.new(6, PlayingCard.Suit.HEARTS), PlayingCard.new(7, PlayingCard.Suit.DIAMONDS)) \
		and Klondike.can_stack_tableau(PlayingCard.new(13, 0), null) \
		and not Klondike.can_stack_tableau(PlayingCard.new(12, 0), null) \
		and Klondike.can_stack_foundation(PlayingCard.new(1, PlayingCard.Suit.CLUBS), null) \
		and Klondike.can_stack_foundation(PlayingCard.new(2, PlayingCard.Suit.CLUBS), PlayingCard.new(1, PlayingCard.Suit.CLUBS)) \
		and not Klondike.can_stack_foundation(PlayingCard.new(2, PlayingCard.Suit.HEARTS), PlayingCard.new(1, PlayingCard.Suit.CLUBS))

	var ok: bool = deck_ok and model_ok and seed_ok and art_ok and title_ok and catalog_ok and deal_ok and rules_ok
	print("[smoke] deck=%s model=%s seed=%s art=%s hub=%s catalog=%s(%d) | klondike deal=%s rules=%s -> %s" % [
		str(deck_ok), str(model_ok), str(seed_ok), str(art_ok), str(title_ok),
		str(catalog_ok), _main.total_games(), str(deal_ok), str(rules_ok), ("PASS" if ok else "FAIL")])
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
