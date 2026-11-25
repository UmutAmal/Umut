extends TrickGame
## King (Kral) — Türk ceza-alma oyunu. 4 kontrat sırayla oynanır; her birinde belirli
## kartlardan/ellerden KAÇINILIR. 4 kontrat sonunda en AZ ceza puanı olan kazanır.
##   El Almaz  : her alınan el −50
##   Kupa Almaz: her kupa −30
##   Kız Almaz : her kız (Q) −100
##   Rıfkı     : kupa papazı (K♥) −320
## Renk takibi zorunlu (koz yok). İnsan koltuk 0.

const CONTRACTS := ["EL ALMAZ", "KUPA ALMAZ", "KIZ ALMAZ", "RIFKI"]
var _ci := 0
var _total := [0, 0, 0, 0]

func title() -> String: return "KING"
func game_key() -> String: return "king"
func trump() -> int: return -1

## YENİ (base) → tam 4-kontrat maçı yeniden başlar.
func new_round() -> void:
	if _ci >= CONTRACTS.size():
		_ci = 0
		_total = [0, 0, 0, 0]
	super.new_round()

func on_round_start() -> void:
	_msg = tr("KONTRAT: %s") % tr(String(CONTRACTS[_ci]))

## Aktif kontratın kart cezası (el sahibine yazılır).
func card_points(c: PlayingCard) -> int:
	match _ci:
		1:   # Kupa Almaz
			return 30 if c.suit == PlayingCard.Suit.HEARTS else 0
		2:   # Kız Almaz
			return 100 if c.rank == 12 else 0
		3:   # Rıfkı
			return 320 if c.rank == 13 and c.suit == PlayingCard.Suit.HEARTS else 0
		_:   # El Almaz → puan on_hand_end'te _tricks'ten
			return 0

## AI: bu kontratta ceza yemekten kaçın (mümkünse takip edip düşük bırak; alamıyorsa yüksek at).
func _ai_choose(seat: int, moves: Array) -> PlayingCard:
	# lider: en düşük tehlike + en düşük kartı ver
	if _trick.is_empty():
		var safe: PlayingCard = moves[0]
		for c in moves:
			if _risk(c) < _risk(safe) or (_risk(c) == _risk(safe) and _rank_val(c) < _rank_val(safe)):
				safe = c
		return safe
	var led: int = _trick[0]["card"].suit
	var following: bool = moves[0].suit == led
	if following:
		# eli almamaya çalış: mevcut en yüksekten düşük kal, olmuyorsa en düşük
		var cur_hi := _current_led_high(led)
		var under: PlayingCard = null
		for c in moves:
			if _rank_val(c) < cur_hi and (under == null or _rank_val(c) > _rank_val(under)):
				under = c
		return under if under != null else _lowest(moves)
	# takip edemiyor: en tehlikeli kartı boşalt (ceza kartını at)
	var dump: PlayingCard = moves[0]
	for c in moves:
		if _risk(c) > _risk(dump) or (_risk(c) == _risk(dump) and _rank_val(c) > _rank_val(dump)):
			dump = c
	return dump

func _risk(c: PlayingCard) -> int:
	match _ci:
		1: return 30 if c.suit == PlayingCard.Suit.HEARTS else 0
		2: return 100 if c.rank == 12 else 0
		3: return 320 if c.rank == 13 and c.suit == PlayingCard.Suit.HEARTS else 0
		_: return 0

func _current_led_high(led: int) -> int:
	var hi := 0
	for e in _trick:
		if e["card"].suit == led:
			hi = maxi(hi, _rank_val(e["card"]))
	return hi

func _lowest(moves: Array) -> PlayingCard:
	var low: PlayingCard = moves[0]
	for c in moves:
		if _rank_val(c) < _rank_val(low):
			low = c
	return low

func on_hand_end() -> void:
	# El Almaz'da her el −50; diğerlerinde _round zaten kart cezasını tutuyor
	for s in 4:
		var pen: int = _round[s]
		if _ci == 0:
			pen = _tricks[s] * 50
		_total[s] += pen
	_ci += 1
	if _ci < CONTRACTS.size():
		# sıradaki kontrata geç (kısa gecikme yerine anında)
		_msg = tr("%s bitti — sıradaki: %s") % [tr(String(CONTRACTS[_ci - 1])), tr(String(CONTRACTS[_ci]))]
		_render()
		call_deferred("new_round")
		return
	# 4 kontrat bitti: en az ceza kazanır
	var best := 0
	for s in 4:
		if _total[s] < _total[best]:
			best = s
	_msg = tr("CEZA — SEN:%d  R1:%d  R2:%d  R3:%d") % [_total[0], _total[1], _total[2], _total[3]]
	if best == 0:
		celebrate("KAZANDIN!")
		Save.set_value("king_wins", int(Save.get_value("king_wins", 0)) + 1)
	else:
		banner("KAYBETTİN", Color("#F2A6A6"))
		reklam_kayip()   # sıklık sınırı AdBus içinde

func _render() -> void:
	super._render()
	if _stat:
		_stat.text = tr("%s  ·  CEZA SEN:%d") % [tr(String(CONTRACTS[mini(_ci, 3)])), _total[0] + (_tricks[0] * 50 if _ci == 0 else _round[0])]
