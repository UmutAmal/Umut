extends TrickGame
## Spades — spades are always trump. Follow suit; if you can't, you may trump. Win the most
## tricks over the 13-trick hand.

func title() -> String: return "SPADES"
func game_key() -> String: return "spades"
func trump() -> int: return PlayingCard.Suit.SPADES

## AI: win the trick cheaply if it can, else throw the lowest non-trump.
func _ai_choose(seat: int, moves: Array) -> PlayingCard:
	if _trick.is_empty():
		var low: PlayingCard = moves[0]
		for c in moves:
			if _rank_val(c) < _rank_val(low):
				low = c
		return low
	var led: int = _trick[0]["card"].suit
	# does a follow/trump card beat the current best?
	var winning := _current_best()
	var best_beat: PlayingCard = null
	for c in moves:
		if _beats(c, winning, led):
			if best_beat == null or _rank_val(c) < _rank_val(best_beat):
				best_beat = c
	if best_beat != null:
		return best_beat
	var dump: PlayingCard = moves[0]
	for c in moves:
		if c.suit != PlayingCard.Suit.SPADES and _rank_val(c) < _rank_val(dump):
			dump = c
	return dump

func _current_best() -> PlayingCard:
	var b: PlayingCard = _trick[0]["card"]
	var led: int = b.suit
	for e in _trick:
		if _beats(e["card"], b, led):
			b = e["card"]
	return b

func _beats(c: PlayingCard, cur: PlayingCard, led: int) -> bool:
	var c_tr := c.suit == PlayingCard.Suit.SPADES
	var cur_tr := cur.suit == PlayingCard.Suit.SPADES
	if c_tr and not cur_tr:
		return true
	if c_tr == cur_tr and c.suit == cur.suit:
		return _rank_val(c) > _rank_val(cur)
	if not c_tr and c.suit == led and cur.suit != led:
		return true
	return false

func on_hand_end() -> void:
	var best := 0
	for s in 4:
		if _tricks[s] > _tricks[best]:
			best = s
	_msg = tr("EL — SEN %d  R1 %d  R2 %d  R3 %d") % [_tricks[0], _tricks[1], _tricks[2], _tricks[3]]
	if best == 0:
		celebrate("KAZANDIN!")
