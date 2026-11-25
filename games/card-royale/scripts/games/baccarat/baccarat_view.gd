extends CardGameBase
## Baccarat — bet Player / Banker / Tie, then deal. Standard third-card rules; last digit of
## the pip sum wins. Player pays 1:1, Banker 1:1 (−5% shown as 0.95), Tie 8:1. Persisted bank.

const CW := 108.0
const CH := 151.0
const BET := 10

var _shoe: Array = []
var _player: Array = []
var _banker: Array = []
var _pick := "P"        # P | B | T
var _bank := 500
# Üye başlatıcısında tr() ÇAĞIRMA: düğüm ağaca girmeden, Loc henüz dili ayarlamadan
# çalışır ve Türkçe metni kalıcı olarak yakalar. Ham metin tutulur; `label()` yardımcısı
# (satır 26) ve _render gösterim anında çevirir.
var _msg := "BAHİS SEÇ + DAĞIT"
var _rng: RandomNumberGenerator
var _info: Label
var _bank_label: Label
var _pick_label: Label

func _ready() -> void:
	_chrome("BACCARAT")
	_rng = Deck.make_rng(0)
	_bank = int(Save.get_value("baccarat_bank", 500))
	if _bank < BET:
		_bank = 500
	_info = label(_bar, _msg, Vector2(0, 520), Vector2(720, 90), 30, Color("#FFE07A"))
	_pick_label = label(_bar, "", Vector2(0, 640), Vector2(720, 40), 26, Color("#CDE6C4"))
	_bank_label = label(_bar, "", Vector2(0, alt_y(1030)), Vector2(720, 40), 28, Color("#CDE6C4"))
	button("OYUNCU", Vector2(24, alt_y(1100)), Vector2(150, 66), func(): _bet_on("P"))
	button("BANKO", Vector2(190, alt_y(1100)), Vector2(150, 66), func(): _bet_on("B"))
	button("BERABERE", Vector2(356, alt_y(1100)), Vector2(160, 66), func(): _bet_on("T"))
	button(tr("DAĞIT"), Vector2(532, alt_y(1100)), Vector2(164, 66), func(): deal_round())
	_render()

func _bet_on(p: String) -> void:
	_pick = p
	_render()

func _val(cards: Array) -> int:
	var t := 0
	for c in cards:
		t += 0 if c.rank >= 10 else c.rank
	return t % 10

func _draw_card() -> PlayingCard:
	if _shoe.size() < 12:
		_shoe = Deck.standard(true)
		Deck.shuffle(_shoe, _rng)
	var c: PlayingCard = _shoe.pop_back()
	c.face_up = true
	return c

func _pip(c: PlayingCard) -> int:
	return 0 if c.rank >= 10 else c.rank

func _banker_draws(bv: int, p3: int) -> bool:
	match bv:
		0, 1, 2: return true
		3: return p3 != 8
		4: return p3 >= 2 and p3 <= 7
		5: return p3 >= 4 and p3 <= 7
		6: return p3 == 6 or p3 == 7
		_: return false

## Deal + resolve one coup. Returns the winner "P"/"B"/"T".
func deal_round() -> String:
	if _bank < BET:
		_bank = 500
	_bank -= BET
	_player = [_draw_card(), _draw_card()]
	_banker = [_draw_card(), _draw_card()]
	var pv := _val(_player)
	var bv := _val(_banker)
	if pv < 8 and bv < 8:           # no natural
		var p3 := -1
		if pv <= 5:
			var c := _draw_card()
			_player.append(c)
			p3 = _pip(c)
		if p3 == -1:
			if bv <= 5:
				_banker.append(_draw_card())
		elif _banker_draws(bv, p3):
			_banker.append(_draw_card())
	var winner := _settle()
	Save.set_value("baccarat_bank", _bank)
	_render()
	return winner

func _settle() -> String:
	var pv := _val(_player)
	var bv := _val(_banker)
	var winner := "T"
	if pv > bv:
		winner = "P"
	elif bv > pv:
		winner = "B"
	var won := 0
	if _pick == winner:
		match winner:
			"P": won = BET * 2
			"B": won = BET + int(BET * 0.95)
			"T": won = BET * 9
	elif winner == "T":
		won = BET   # bets on P/B push on a tie
	_bank += won
	var names := {"P": "OYUNCU", "B": "BANKO", "T": "BERABERE"}
	_msg = tr("%s KAZANDI  (%d-%d)%s") % [names[winner], pv, bv, ("   +%d" % won) if won > 0 else ""]
	if _pick == winner:
		_juice.play("win", 1.0)
	else:
		_juice.play("invalid", 0.7, -6.0)
	return winner

func _render() -> void:
	clear_cards()
	_lay(_banker, 210.0)
	_lay(_player, 730.0)
	if _info:
		_info.text = tr(_msg)
	if _pick_label:
	# ARGÜMAN DA ÇEVRİLİR: şablon `tr()`den geçiyordu ama içine konan
	# değer HAM TÜRKÇE kalıyordu — deponun kendi künyesindeki 3. sızıntı
	# sınıfı ("şablon çevrilir, argüman çevrilmez").
		var names := {"P": "OYUNCU", "B": "BANKO", "T": "BERABERE"}
		_pick_label.text = tr("BAHİS: %s") % tr(String(names[_pick]))
	if _bank_label:
		_bank_label.text = tr("BANKA: %d      BAHİS: %d") % [_bank, BET]

func _lay(hand: Array, y: float) -> void:
	var n := hand.size()
	var x0 := (720.0 - (n * CW + (n - 1) * 12.0)) * 0.5
	for i in n:
		card_node(hand[i], Vector2(x0 + i * (CW + 12.0), y), CW, CH)
