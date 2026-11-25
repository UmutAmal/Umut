extends TrickGame
## Euchre — 24 kart (9-A), 2 ortaklık (0&2 vs 1&3), 5'er kart, çevrilen kart kozu belirler.
## BOWER kuralı: koz vale = SAĞ bower (en güçlü), aynı renk vale = SOL bower (2.), sonra A-K-Q-10-9.
## Sol bower oyun içinde KOZ sayılır (renk takibi + koz üstünlüğü). 5 elde çok alan taraf kazanır.

var _trump := 0
var _up: PlayingCard

func title() -> String: return "EUCHRE"
func game_key() -> String: return "euchre"
func trump() -> int: return _trump

## Aynı renk (kırmızı ↔ kırmızı, siyah ↔ siyah) — sol bower tespiti için.
func _same_color(a: int, b: int) -> bool:
	var red_a: bool = a == PlayingCard.Suit.HEARTS or a == PlayingCard.Suit.DIAMONDS
	var red_b: bool = b == PlayingCard.Suit.HEARTS or b == PlayingCard.Suit.DIAMONDS
	return red_a == red_b

func _is_left_bower(c: PlayingCard) -> bool:
	return c.rank == 11 and c.suit != _trump and _same_color(c.suit, _trump)

## Efektif suit: sol bower kozdan sayılır.
func _eff_suit(c: PlayingCard) -> int:
	return _trump if _is_left_bower(c) else c.suit

## Euchre içi kart gücü — sadece karşılaştırma için sıralama değeri.
func _euchre_val(c: PlayingCard) -> int:
	if c.rank == 11 and c.suit == _trump:
		return 100   # sağ bower
	if _is_left_bower(c):
		return 99    # sol bower
	var base: int = 14 if c.rank == 1 else c.rank
	return base + (20 if c.suit == _trump else 0)

## 24 kart destesi + 5'er dağıt + 21. kart çevrilir (koz).
func new_round() -> void:
	var full := Deck.standard(true)
	var d: Array = []
	for c in full:
		if c.rank == 1 or c.rank >= 9:   # A,9,10,J,Q,K
			d.append(c)
	Deck.shuffle(d, _rng)
	_hands = [d.slice(0, 5), d.slice(5, 10), d.slice(10, 15), d.slice(15, 20)]
	_up = d[20]
	_trump = _up.suit
	for s in [1, 2, 3]:
		for c in _hands[s]:
			c.face_up = false
	_tricks = [0, 0, 0, 0]
	_round = [0, 0, 0, 0]
	_trick = []
	_over = false
	_leader = 0
	_turn = 0
	_msg = tr("KOZ: %s") % _suit_name(_trump)
	_render()

func _suit_name(s: int) -> String:
	return ["♠", "♥", "♦", "♣"][s]

## Renk takibi efektif suit'e göre (sol bower koz gibi davranır).
func legal_moves(seat: int) -> Array:
	var hand: Array = _hands[seat]
	if _trick.is_empty():
		return hand
	var led: int = _eff_suit(_trick[0]["card"])
	var follow: Array = []
	for c in hand:
		if _eff_suit(c) == led:
			follow.append(c)
	return follow if not follow.is_empty() else hand

## Koz+bower farkındalıklı el çözümü.
func _resolve_trick() -> void:
	var led: int = _eff_suit(_trick[0]["card"])
	var best: Dictionary = _trick[0]
	for e in _trick:
		var c: PlayingCard = e["card"]
		var bc: PlayingCard = best["card"]
		var c_tr: bool = _eff_suit(c) == _trump
		var b_tr: bool = _eff_suit(bc) == _trump
		if c_tr and not b_tr:
			best = e
		elif c_tr == b_tr and _eff_suit(c) == _eff_suit(bc) and _euchre_val(c) > _euchre_val(bc):
			best = e
		elif not b_tr and not c_tr and _eff_suit(c) == led and _eff_suit(bc) != led:
			best = e
	var winner: int = best["seat"]
	_tricks[winner] += 1
	_trick = []
	_leader = winner
	_turn = winner
	if _hands[0].is_empty():
		_finish_hand()
		return
	_msg = tr("SEN OYNA") if winner == 0 else "..."
	_render()
	if winner != 0:
		_ai_run()

## AI: ucuz kazan, yoksa en zayıfı at.
func _ai_choose(_seat: int, moves: Array) -> PlayingCard:
	if _trick.is_empty():
		var hi: PlayingCard = moves[0]
		for c in moves:
			if _euchre_val(c) > _euchre_val(hi):
				hi = c
		return hi
	var best_now: PlayingCard = _trick[0]["card"]
	for e in _trick:
		if _euchre_val(e["card"]) > _euchre_val(best_now) and _eff_suit(e["card"]) == _eff_suit(best_now):
			best_now = e["card"]
	var beat: PlayingCard = null
	for c in moves:
		if _euchre_val(c) > _euchre_val(best_now):
			if beat == null or _euchre_val(c) < _euchre_val(beat):
				beat = c
	if beat != null:
		return beat
	var low: PlayingCard = moves[0]
	for c in moves:
		if _euchre_val(c) < _euchre_val(low):
			low = c
	return low

func on_hand_end() -> void:
	var us: int = _tricks[0] + _tricks[2]
	var them: int = _tricks[1] + _tricks[3]
	_msg = tr("BİZ %d  ·  RAKİP %d el") % [us, them]
	if us > them:
		celebrate("KAZANDIN!")
		var w := int(Save.get_value("euchre_wins", 0)) + 1
		Save.set_value("euchre_wins", w)
	else:
		banner("KAYBETTİN", Color("#F2A6A6"))
		reklam_kayip()   # sıklık sınırı AdBus içinde

func _render() -> void:
	super._render()
	if _stat:
		_stat.text = tr("BİZ:%d  RAKİP:%d  ·  KOZ %s") % [_tricks[0] + _tricks[2], _tricks[1] + _tricks[3], _suit_name(_trump)]
