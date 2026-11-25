class_name Deck
extends RefCounted
## Deck helpers: build a standard 52-card deck and shuffle it (seedable for daily deals).

static var _serial := 0

## A fresh 52-card deck in suit/rank order. Each card gets a globally-unique uid so two
## decks (Spider, Forty Thieves) never share a node/key even though suit+rank repeat.
static func standard(face_up := false) -> Array:
	var out: Array = []
	for s in 4:
		for r in range(1, 14):
			var c := PlayingCard.new(r, s, face_up)
			c.uid = str(_serial)
			_serial += 1
			out.append(c)
	return out

## Two decks (104 cards) for Spider / Forty Thieves etc.
static func double(face_up := false) -> Array:
	return standard(face_up) + standard(face_up)

## In-place Fisher–Yates. Pass a seeded RNG for reproducible (daily) deals.
static func shuffle(cards: Array, rng: RandomNumberGenerator) -> void:
	for i in range(cards.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = cards[i]
		cards[i] = cards[j]
		cards[j] = tmp

static func make_rng(seed_val := 0) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	if seed_val != 0:
		rng.seed = seed_val
	else:
		rng.randomize()
	return rng
