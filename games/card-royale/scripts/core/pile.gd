class_name Pile
extends RefCounted
## A stack of cards with a role. The shared building block of every solitaire game:
## stock/waste/foundation/tableau are all just Piles with different stacking rules.
## Index 0 = bottom of the pile, back() = the top (playable) card.

enum Type { STOCK, WASTE, FOUNDATION, TABLEAU, FREE }

var type := Type.TABLEAU
var cards: Array = []   # PlayingCard

func _init(t := Type.TABLEAU) -> void:
	type = t

func size() -> int:
	return cards.size()

func is_empty() -> bool:
	return cards.is_empty()

func top() -> PlayingCard:
	return cards.back() if not cards.is_empty() else null

func at(i: int) -> PlayingCard:
	return cards[i] if i >= 0 and i < cards.size() else null

func push(c: PlayingCard) -> void:
	cards.append(c)

func push_many(arr: Array) -> void:
	for c in arr:
		cards.append(c)

func pop() -> PlayingCard:
	return cards.pop_back() if not cards.is_empty() else null

## Take the top `n` cards off (bottom-to-top order preserved) — a tableau run move.
func take_from(index: int) -> Array:
	var out: Array = []
	while cards.size() > index:
		out.insert(0, cards.pop_back())
	return out

func face_up_count() -> int:
	var n := 0
	for c in cards:
		if c.face_up:
			n += 1
	return n
