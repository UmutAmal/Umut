extends BattleView
## Kule Tırmanışı — deste kurmalı sıra tabanlı savaş. Her tur 5 kart çekilir, 3 enerji
## saldırı/blok kartlarına harcanır, sonra düşman vurur (blok soğurur). Düşmanın canını
## 0'a indir, niyetine karşı ayakta kal.
##
## ── TABAN SINIF `CardGameBase` DEĞİL `BattleView` (2026-11-09) ────────────
## KAREYE BAKILINCA GÖRÜLDÜ (docs/qa/baselines/card-royale__KuleTirmanisi):
## düşman, içi BOŞ 200×200 koyu kırmızı bir dikdörtgendi — ikon yok, ad yok,
## can barı yok. Kardeş deste-kurmalı oyunların hepsi (Korsan Destesi, Kaçak
## Sefer, Göktaşı Seferi, Gölge Hırsızı) `BattleView`'ın `vtoken`/`vcard`
## çizimini kullanıyor; bu oyun tek başına `CardGameBase`de kalmış ve kendi
## düz panelini çiziyordu. Kodun yorumu da bunu söylüyordu: "enemy body
## (a big block up top)". Hiçbir kapı görmedi — 56 masanın hepsi yeşildi.
## `BattleView` zaten `CardGameBase`i genişletiyor, yani eldeki her şey durur;
## kazanılan: prosedürel kart/jeton sanatı, tehdit halkası, vuruş juice'u ve
## el vuruş-testinin tek kaynaktan gelmesi.

const LIBRARY := {
	"strike": {"name": "VURUŞ", "cost": 1, "dmg": 6, "blk": 0, "icon": "sword", "col": "#C0392B", "rare": 0},
	"defend": {"name": "SAVUN", "cost": 1, "dmg": 0, "blk": 5, "icon": "shield", "col": "#2E86C1", "rare": 0},
	"bash": {"name": "EZ", "cost": 2, "dmg": 10, "blk": 0, "icon": "hammer", "col": "#8E44AD", "rare": 1},
	"cleave": {"name": "YAR", "cost": 1, "dmg": 8, "blk": 0, "icon": "axe", "col": "#CA6F1E", "rare": 0},
}

var _draw: Array = []
var _hand: Array = []
var _discard: Array = []
var _hp := 30
var _max_hp := 30
var _energy := 3
var _block := 0
var _ehp := 42
var _emax := 42
var _intent := 9
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _pstat: Label
var _estat: Label
var _info: Label

func _ready() -> void:
	# BAŞLIK HUB ADIYLA AYNI: döşeme "Kule Tırmanışı" diyor.
	_chrome(tr("KULE TIRMANIŞI"))
	# Kule taşı grisi-moru: kardeş oyunlar gibi düz feltin yerine atmosfer.
	battle_bg(Color("#3B2B4A"), Vector2(0.5, 0.24))
	_rng = Deck.make_rng(0)
	_estat = label(_bar, "", Vector2(0, 150), Vector2(720, 40), 30, Color("#FF8A80"))
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 40), 26, Color("#FFE07A"))
	_pstat = label(_bar, "", Vector2(0, 700), Vector2(720, 40), 30, Color("#A5D6A7"))
	button("TUR BİTİR", Vector2(230, alt_y(1104)), Vector2(260, 74), func(): end_turn())
	new_game()

## El vuruş-testi tabandan gelir; alt sınıf yalnız sayıyı ve dokunuşu bildirir.
func hand_count() -> int:
	return _hand.size()

func on_card_tap(i: int) -> void:
	play_card(i)

func new_game() -> void:
	_draw = []
	for _i in 5:
		_draw.append("strike")
	for _i in 4:
		_draw.append("defend")
	_draw.append("bash")
	_draw.append("cleave")
	Deck.shuffle(_draw, _rng)
	_discard = []
	_hand = []
	_hp = _max_hp
	_ehp = _emax
	_energy = 3
	_block = 0
	_intent = _rng.randi_range(7, 12)
	_over = false
	_msg = tr("KART OYNA")
	_draw_hand()
	_render()

func _draw_hand() -> void:
	for _i in 5:
		if _draw.is_empty():
			_draw = _discard
			_discard = []
			Deck.shuffle(_draw, _rng)
		if not _draw.is_empty():
			_hand.append(_draw.pop_back())

func play_card(i: int) -> bool:
	if _over or i < 0 or i >= _hand.size():
		return false
	var c: Dictionary = LIBRARY[_hand[i]]
	if _energy < int(c["cost"]):
		return false
	_energy -= int(c["cost"])
	_ehp -= int(c["dmg"])
	_block += int(c["blk"])
	_discard.append(_hand[i])
	_hand.remove_at(i)
	_juice.play("place", 1.0, -4.0)
	if int(c["dmg"]) > 0:
		_juice.haptic(14)
	if _ehp <= 0:
		_ehp = 0
		_win()
	_render()
	return true

func end_turn() -> void:
	if _over:
		return
	# foe strikes; block soaks it
	var dmg: int = maxi(0, _intent - _block)
	_hp -= dmg
	_block = 0
	if _hp <= 0:
		_hp = 0
		_lose()
		return
	# new turn
	_discard.append_array(_hand)
	_hand = []
	_energy = 3
	_intent = _rng.randi_range(7, 12)
	_draw_hand()
	_msg = tr("KART OYNA")
	_render()

func _win() -> void:
	_over = true
	_msg = tr("DÜŞMAN YENİLDİ!")
	celebrate("KAZANDIN!")

func _lose() -> void:
	_over = true
	_msg = tr("YENİLDİN")
	_render()

func _render() -> void:
	clear_cards()
	# DÜŞMAN: kardeş oyunlarla aynı jeton — gövde + ikon + can barı + tehdit halkası.
	vtoken(Vector2(276, 200), {"title": "DÜŞMAN", "icon": "tower", "color": "#3B2B4A",
		"hp": _ehp, "max": _emax, "atk": _intent, "sub": "niyet", "threat": true}, 168, 168)
	for i in _hand.size():
		var c: Dictionary = LIBRARY[_hand[i]]
		var lines: Array = []
		if int(c["dmg"]) > 0:
			lines.append({"icon": "sword", "val": str(int(c["dmg"]))})
		if int(c["blk"]) > 0:
			lines.append({"icon": "shield", "val": str(int(c["blk"]))})
		vcard(Vector2(card_x(i, _hand.size()), 800), {"title": c["name"], "icon": c["icon"],
			"cost": int(c["cost"]), "lines": lines, "color": c["col"],
			"rare": int(c.get("rare", 0)), "dim": _energy < int(c["cost"])})
	if _estat:
		_estat.text = tr("DÜŞMAN  ♥ %d/%d      NİYET: ⚔ %d") % [_ehp, _emax, _intent]
	if _pstat:
		_pstat.text = tr("SEN  ♥ %d/%d   🛡 %d   ⚡ %d/3") % [_hp, _max_hp, _block, _energy]
	if _info:
		_info.text = _msg
