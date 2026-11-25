class_name Klondike
extends RefCounted
## Klondike (classic Solitaire) rules + state — pure model, no nodes (fully testable).
## 7 tableau columns dealt 1..7 (top card up), 4 foundations (A→K by suit), a stock you
## flip to a waste. The reference game whose Pile/deal/rule systems the variants reuse.

var tableau: Array = []      # 7 Pile (TABLEAU)
var foundations: Array = []  # 4 Pile (FOUNDATION)
var stock: Pile
var waste: Pile

func deal(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(false)
	Deck.shuffle(d, rng)
	tableau = []
	for _i in 7:
		tableau.append(Pile.new(Pile.Type.TABLEAU))
	foundations = []
	for _i in 4:
		foundations.append(Pile.new(Pile.Type.FOUNDATION))
	stock = Pile.new(Pile.Type.STOCK)
	waste = Pile.new(Pile.Type.WASTE)

	var idx := 0
	for col in 7:
		for row in range(col + 1):
			var c: PlayingCard = d[idx]
			idx += 1
			c.face_up = (row == col)   # only the last card of each column starts face-up
			tableau[col].push(c)
	while idx < d.size():
		var c: PlayingCard = d[idx]
		idx += 1
		c.face_up = false
		stock.push(c)

## Tableau rule: build DOWN in rank, ALTERNATING colour; an empty column only takes a King.
static func can_stack_tableau(moving: PlayingCard, onto: PlayingCard) -> bool:
	if moving == null:
		return false
	if onto == null:
		return moving.rank == 13
	return moving.is_red() != onto.is_red() and moving.rank == onto.rank - 1

## Foundation rule: build UP by suit from the Ace.
static func can_stack_foundation(moving: PlayingCard, onto: PlayingCard) -> bool:
	if moving == null:
		return false
	if onto == null:
		return moving.rank == 1
	return moving.suit == onto.suit and moving.rank == onto.rank + 1

func is_won() -> bool:
	for f in foundations:
		if f.size() != 13:
			return false
	return true
