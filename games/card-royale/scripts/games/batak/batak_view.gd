extends TrickGame
## Batak (Koz Batak) — a random suit is the koz (trump) each round, announced up top. Follow
## suit; trump when you can't. Most tricks over the hand wins. Reuses the Spades AI logic.

var _koz := 0

func title() -> String: return "BATAK"
func game_key() -> String: return "batak"
func trump() -> int: return _koz

func on_round_start() -> void:
	_koz = _rng.randi_range(0, 3)

func _ai_choose(_seat: int, moves: Array) -> PlayingCard:
	if _trick.is_empty():
		var low: PlayingCard = moves[0]
		for c in moves:
			if _rank_val(c) < _rank_val(low):
				low = c
		return low
	var led: int = _trick[0]["card"].suit
	var winning := _current_best()
	var beat: PlayingCard = null
	for c in moves:
		if _beats(c, winning, led):
			if beat == null or _rank_val(c) < _rank_val(beat):
				beat = c
	if beat != null:
		return beat
	var dump: PlayingCard = moves[0]
	for c in moves:
		if c.suit != _koz and _rank_val(c) < _rank_val(dump):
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
	var c_tr := c.suit == _koz
	var cur_tr := cur.suit == _koz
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

func _render() -> void:
	super._render()
	if _info and not _over:
		_info.text = tr("%s   KOZ: %s") % [_msg, ["♠", "♥", "♦", "♣"][_koz]]
