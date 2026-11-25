extends TrickGame
## Hearts — no trump; avoid taking hearts (1 pt each) and the Q♠ (13). Follow suit; you can't
## LEAD a heart until one has been played. Fewest points after the 13 tricks wins.

func title() -> String: return "HEARTS"
func game_key() -> String: return "hearts"
func trump() -> int: return -1

func card_points(c: PlayingCard) -> int:
	if c.rank == 12 and c.suit == PlayingCard.Suit.SPADES:
		return 13
	return 1 if c.suit == PlayingCard.Suit.HEARTS else 0

func can_lead(_seat: int, card: PlayingCard) -> bool:
	return _hearts_broken or card.suit != PlayingCard.Suit.HEARTS

func first_leader() -> int:
	for s in 4:
		for c in _hands[s]:
			if c.rank == 2 and c.suit == PlayingCard.Suit.CLUBS:
				return s
	return 0

## AI: follow suit low; when it can't follow, dump the Q♠ or a high heart.
func _ai_choose(_seat: int, moves: Array) -> PlayingCard:
	var following: bool = not _trick.is_empty() and moves[0].suit == _trick[0]["card"].suit
	if not following and not _trick.is_empty():
		var worst: PlayingCard = moves[0]
		for c in moves:
			if card_points(c) > card_points(worst) or (card_points(c) == card_points(worst) and _rank_val(c) > _rank_val(worst)):
				worst = c
		return worst
	var best: PlayingCard = moves[0]
	for c in moves:
		if _rank_val(c) < _rank_val(best):
			best = c
	return best

func on_hand_end() -> void:
	var best := 0
	for s in 4:
		if _round[s] < _round[best]:
			best = s
	_msg = tr("SEN %d  ·  R1 %d  ·  R2 %d  ·  R3 %d puan") % [_round[0], _round[1], _round[2], _round[3]]
	if best == 0:
		celebrate("KAZANDIN!")
