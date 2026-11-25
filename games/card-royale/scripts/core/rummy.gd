class_name Rummy
extends RefCounted
## Melds + deadwood for the rummy family (Gin Rummy, Yaniv, Rummy 500, On Aşama).
## A meld is a SET (3+ same rank) or a RUN (3+ consecutive, same suit). deadwood() greedily
## removes melds and sums the leftover card values (A=1, J/Q/K=10, else face).

static func val(c: PlayingCard) -> int:
	if c.rank == 1:
		return 1
	return 10 if c.rank >= 10 else c.rank

static func is_set(cards: Array) -> bool:
	if cards.size() < 3:
		return false
	var r: int = cards[0].rank
	for c in cards:
		if c.rank != r:
			return false
	return true

static func is_run(cards: Array) -> bool:
	if cards.size() < 3:
		return false
	var sorted := cards.duplicate()
	sorted.sort_custom(func(a, b): return a.rank < b.rank)
	var s: int = sorted[0].suit
	for i in sorted.size():
		if sorted[i].suit != s:
			return false
		if i > 0 and sorted[i].rank != sorted[i - 1].rank + 1:
			return false
	return true

static func is_meld(cards: Array) -> bool:
	return is_set(cards) or is_run(cards)

## Greedy: mark set-melds, then run-melds among the rest; sum the unmelded values.
static func deadwood(hand: Array) -> int:
	var melded := {}
	var byrank := {}
	for i in hand.size():
		var r: int = hand[i].rank
		if not byrank.has(r):
			byrank[r] = []
		byrank[r].append(i)
	for r in byrank:
		if byrank[r].size() >= 3:
			for i in byrank[r]:
				melded[i] = true
	var bysuit := {}
	for i in hand.size():
		if melded.has(i):
			continue
		var s: int = hand[i].suit
		if not bysuit.has(s):
			bysuit[s] = []
		bysuit[s].append(i)
	for s in bysuit:
		var idxs: Array = bysuit[s]
		idxs.sort_custom(func(a, b): return hand[a].rank < hand[b].rank)
		var run: Array = [idxs[0]]
		for k in range(1, idxs.size()):
			if hand[idxs[k]].rank == hand[idxs[k - 1]].rank + 1:
				run.append(idxs[k])
			else:
				if run.size() >= 3:
					for i in run:
						melded[i] = true
				run = [idxs[k]]
		if run.size() >= 3:
			for i in run:
				melded[i] = true
	var dw := 0
	for i in hand.size():
		if not melded.has(i):
			dw += val(hand[i])
	return dw
