class_name Poker
extends RefCounted
## Five-card hand evaluation for Video Poker (Jacks-or-Better payout table).

## Returns {"name": String, "pay": int} for a 5-card hand (pay = credits per 1 bet).
static func evaluate(cards: Array) -> Dictionary:
	var ranks: Array = []
	var suits: Dictionary = {}
	var counts: Dictionary = {}
	for c in cards:
		ranks.append(c.rank)
		suits[c.suit] = int(suits.get(c.suit, 0)) + 1
		counts[c.rank] = int(counts.get(c.rank, 0)) + 1
	ranks.sort()
	var flush: bool = suits.size() == 1
	var straight := _is_straight(ranks)
	var by_count: Array = counts.values()
	by_count.sort()
	var max_of: int = by_count[by_count.size() - 1]
	var pairs := 0
	for v in by_count:
		if int(v) == 2:
			pairs += 1

	if straight and flush and ranks[0] == 1 and ranks[4] == 13 and ranks[3] == 12:
		return {"name": "ROYAL FLUSH", "pay": 250}
	if straight and flush:
		return {"name": "STRAIGHT FLUSH", "pay": 50}
	if max_of == 4:
		return {"name": "DÖRTLÜ", "pay": 25}
	if max_of == 3 and pairs == 1:
		return {"name": "FULL HOUSE", "pay": 9}
	if flush:
		return {"name": "FLUSH", "pay": 6}
	if straight:
		return {"name": "KENT", "pay": 4}
	if max_of == 3:
		return {"name": "ÜÇLÜ", "pay": 3}
	if pairs == 2:
		return {"name": "İKİ ÇİFT", "pay": 2}
	if max_of == 2 and _high_pair(counts):
		return {"name": "VALE+", "pay": 1}
	return {"name": "—", "pay": 0}

static func _is_straight(sorted_ranks: Array) -> bool:
	# distinct + consecutive
	for i in range(sorted_ranks.size() - 1):
		if int(sorted_ranks[i + 1]) == int(sorted_ranks[i]):
			return false
	if int(sorted_ranks[4]) - int(sorted_ranks[0]) == 4:
		return true
	# A-high straight: 1,10,11,12,13
	return sorted_ranks == [1, 10, 11, 12, 13]

## A pair only pays if it's Jacks (11) or better — or Aces (1).
static func _high_pair(counts: Dictionary) -> bool:
	for r in counts:
		if int(counts[r]) == 2 and (int(r) == 1 or int(r) >= 11):
			return true
	return false
