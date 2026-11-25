class_name FreeCell
extends RefCounted
## FreeCell rules + state — pure model. 8 tableau columns dealt face-up (7,7,7,7,6,6,6,6),
## 4 free cells (hold one card each), 4 foundations (A→K by suit). Tableau builds DOWN in
## alternating colour; an empty column takes any card. Moving a run of N needs enough free
## cells + empty columns: max = (1+freeEmpty) * 2^(emptyColumns).

var tableau: Array = []      # 8 Pile
var cells: Array = []        # 4 Pile (FREE)
var foundations: Array = []  # 4 Pile

func deal(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(true)   # everything face-up
	Deck.shuffle(d, rng)
	tableau = []
	for _i in 8:
		tableau.append(Pile.new(Pile.Type.TABLEAU))
	cells = []
	for _i in 4:
		cells.append(Pile.new(Pile.Type.FREE))
	foundations = []
	for _i in 4:
		foundations.append(Pile.new(Pile.Type.FOUNDATION))
	for i in d.size():
		tableau[i % 8].push(d[i])   # row-by-row → cols 0-3 get 7, 4-7 get 6

## Tableau: build DOWN, alternating colour; an empty column accepts any card.
static func can_stack_tableau(moving: PlayingCard, onto: PlayingCard) -> bool:
	if moving == null:
		return false
	if onto == null:
		return true
	return moving.is_red() != onto.is_red() and moving.rank == onto.rank - 1

## Foundation: build UP by suit from the Ace.
static func can_stack_foundation(moving: PlayingCard, onto: PlayingCard) -> bool:
	if moving == null:
		return false
	if onto == null:
		return moving.rank == 1
	return moving.suit == onto.suit and moving.rank == onto.rank + 1

## Is `cards` (bottom→top) a valid movable tableau run?
static func is_run(cards: Array) -> bool:
	for i in range(cards.size() - 1):
		if not can_stack_tableau(cards[i + 1], cards[i]):
			return false
	return true

func is_won() -> bool:
	for f in foundations:
		if f.size() != 13:
			return false
	return true
