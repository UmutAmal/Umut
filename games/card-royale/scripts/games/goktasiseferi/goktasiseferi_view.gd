extends BattleView
## Göktaşı Seferi — gauntlet roguelike. 6 düşmanlık bir KOŞU; her düşman daha güçlü. Bir düşmanı
## indirince İYİLEŞ + 3 karttan birini destene EKLE (ödül). 12 kartlık havuz, ikonlu görsel.

const LIBRARY := {
	"slash": {"name": "KESİK", "cost": 1, "dmg": 6, "blk": 0, "icon": "sword", "col": "#C0392B", "rare": 0},
	"guard": {"name": "KALKAN", "cost": 1, "dmg": 0, "blk": 6, "icon": "shield", "col": "#2E86C1", "rare": 0},
	"smash": {"name": "BALYOZ", "cost": 2, "dmg": 11, "blk": 0, "icon": "hammer", "col": "#8E44AD", "rare": 1},
	"whirl": {"name": "SAVUR", "cost": 1, "dmg": 5, "blk": 3, "icon": "axe", "col": "#CA6F1E", "rare": 0},
	"pierce":{"name": "DELİK", "cost": 1, "dmg": 8, "blk": 0, "icon": "sword", "col": "#922B21", "rare": 1},
	"bulwark":{"name": "SUR", "cost": 2, "dmg": 0, "blk": 12, "icon": "shield", "col": "#1F6391", "rare": 1},
	"rage":  {"name": "ÖFKE", "cost": 0, "dmg": 4, "blk": 0, "icon": "flame", "col": "#E67E22", "rare": 0},
	"heal":  {"name": "SOLUK", "cost": 1, "dmg": 0, "blk": 0, "heal": 5, "icon": "potion", "col": "#27AE60", "rare": 1},
	"cleave":{"name": "YAR", "cost": 2, "dmg": 9, "blk": 4, "icon": "axe", "col": "#B9770E", "rare": 1},
	"execute":{"name": "İNFAZ", "cost": 3, "dmg": 18, "blk": 0, "icon": "hammer", "col": "#6C3483", "rare": 2},
	"parrycut":{"name": "SEK-KES", "cost": 1, "dmg": 6, "blk": 6, "icon": "sword", "col": "#148F77", "rare": 2},
	"bolt":  {"name": "ŞİMŞEK", "cost": 1, "dmg": 7, "blk": 0, "icon": "bolt", "col": "#F1C40F", "rare": 1},
}
const REWARDS := ["pierce", "bulwark", "cleave", "bolt", "heal", "rage", "parrycut", "smash"]
const GOAL := 6

var _draw: Array = []
var _hand: Array = []
var _discard: Array = []
var _deck: Array = []
var _hp := 40
var _energy := 3
var _block := 0
var _ehp := 20
var _emax := 20
var _intent := 8
var _kills := 0
var _phase := "fight"       # fight | reward
var _reward: Array = []
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _pstat: Label
var _estat: Label
var _info: Label

func _ready() -> void:
	_chrome("GÖKTAŞI SEFERİ")
	battle_bg(Color("#B9770E"), Vector2(0.5, 0.26))
	_rng = Deck.make_rng(0)
	_estat = label(_bar, "", Vector2(0, 118), Vector2(720, 40), 28, Color("#FF8A80"))
	_info = label(_bar, "", Vector2(0, 452), Vector2(720, 40), 26, Color("#FFE07A"))
	_pstat = label(_bar, "", Vector2(0, 686), Vector2(720, 40), 28, Color("#A5D6A7"))
	button("TUR BİTİR", Vector2(230, alt_y(1104)), Vector2(260, 74), func(): end_turn())
	new_game()

func hand_count() -> int: return _hand.size() if _phase == "fight" else 0
func on_card_tap(i: int) -> void:
	if _phase == "fight": play_card(i)

func new_game() -> void:
	_deck = []
	for _i in 5: _deck.append("slash")
	for _i in 4: _deck.append("guard")
	_deck.append("smash"); _deck.append("whirl"); _deck.append("rage")
	_hp = 40; _kills = 0; _over = false; _phase = "fight"
	_start_fight()

func _start_fight() -> void:
	_draw = _deck.duplicate()
	Deck.shuffle(_draw, _rng)
	_discard = []; _hand = []
	_energy = 3; _block = 0
	_emax = 20 + _kills * 7
	_ehp = _emax
	_intent = 7 + _kills * 2
	_phase = "fight"
	_msg = tr("DÜŞMAN %d/%d") % [mini(_kills + 1, GOAL), GOAL]
	_draw_hand()
	_render()

func _draw_hand() -> void:
	for _i in 5:
		if _draw.is_empty():
			_draw = _discard; _discard = []
			Deck.shuffle(_draw, _rng)
		if not _draw.is_empty():
			_hand.append(_draw.pop_back())

func play_card(i: int) -> bool:
	if _over or _phase != "fight" or i < 0 or i >= _hand.size():
		return false
	var c: Dictionary = LIBRARY[_hand[i]]
	if _energy < int(c["cost"]):
		return false
	_energy -= int(c["cost"])
	_ehp -= int(c.get("dmg", 0))
	_block += int(c.get("blk", 0))
	_hp = mini(40, _hp + int(c.get("heal", 0)))
	_discard.append(_hand[i])
	_hand.remove_at(i)
	_juice.play("place", 1.0, -4.0)
	if _ehp <= 0:
		_kills += 1
		if _kills >= GOAL:
			_win()
		else:
			_offer_reward()
	_render()
	return true

func _offer_reward() -> void:
	_phase = "reward"
	_hp = mini(40, _hp + 7)
	var pool := REWARDS.duplicate()
	Deck.shuffle(pool, _rng)
	_reward = [pool[0], pool[1], pool[2]]
	_msg = tr("ZAFER! 1 kart seç — deste büyür")
	_render()

func pick_reward(k: int) -> void:
	if _phase != "reward" or k < 0 or k >= _reward.size():
		return
	_deck.append(_reward[k])
	_juice.play("deal", 1.0, -3.0)
	_start_fight()

func end_turn() -> void:
	if _over or _phase != "fight":
		return
	_hp -= maxi(0, _intent - _block)
	_block = 0
	if _hp <= 0:
		_over = true
		_msg = tr("DÜŞTÜN")
		banner("YENİLDİN", Color("#F2A6A6"))
		_render()
		return
	_discard.append_array(_hand); _hand = []
	_energy = 3
	_intent += 1
	_draw_hand()
	_render()

func _win() -> void:
	_over = true
	_phase = "fight"
	_msg = tr("GAUNTLET TAMAM!")
	Save.set_value("goktasiseferi_wins", int(Save.get_value("goktasiseferi_wins", 0)) + 1)
	celebrate("KAZANDIN!")

## Ödül kartlarına dokunma (üst orta).
func _unhandled_input(event: InputEvent) -> void:
	if _phase != "reward":
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for k in _reward.size():
		if Rect2(Vector2(60 + k * 210, 470), Vector2(BW, BH)).has_point(p):
			pick_reward(k)
			return

func _render() -> void:
	clear_cards()
	if _phase == "reward":
		for k in _reward.size():
			var d: Dictionary = LIBRARY[_reward[k]].duplicate()
			vcard(Vector2(60 + k * 210, 470), _card_def(d, true, false))
		if _estat: _estat.text = tr("ZAFER — ÖDÜL SEÇ")
		if _pstat: _pstat.text = tr("SEN ♥ %d/40   ·   deste %d kart") % [_hp, _deck.size()]
		if _info: _info.text = _msg
		return
	vtoken(Vector2(276, 220), {"title": "DÜŞMAN", "icon": "skull", "color": "#7B241C",
		"hp": _ehp, "max": _emax, "atk": _intent, "sub": "niyet", "threat": true}, 168, 168)
	for i in _hand.size():
		var c: Dictionary = LIBRARY[_hand[i]]
		vcard(Vector2(card_x(i, _hand.size()), 800), _card_def(c, _energy >= int(c["cost"]), false))
	if _estat:
		# sayaç GOAL'u aşmaz (zaferde "DÜŞMAN 7/6" yazıyordu)
		_estat.text = tr("DÜŞMAN %d/%d   niyet ⚔%d") % [mini(_kills + 1, GOAL), GOAL, _intent]
	if _pstat:
		# can HUD'da 0'ın altına DÜŞMEZ (yenilgide "-6/40" gösteriyordu)
		_pstat.text = tr("SEN ♥ %d/40   🛡 %d   ⚡ %d/3   ·   deste %d") % [maxi(_hp, 0), _block, _energy, _deck.size()]
	if _info:
		_info.text = _msg

func _card_def(c: Dictionary, afford: bool, sel: bool) -> Dictionary:
	var lines: Array = []
	if int(c.get("dmg", 0)) > 0: lines.append({"icon": "sword", "val": str(int(c["dmg"]))})
	if int(c.get("blk", 0)) > 0: lines.append({"icon": "shield", "val": str(int(c["blk"]))})
	if int(c.get("heal", 0)) > 0: lines.append({"icon": "potion", "val": "+%d" % int(c["heal"])})
	return {"title": c["name"], "icon": c["icon"], "cost": int(c["cost"]), "lines": lines,
		"color": c["col"], "rare": int(c.get("rare", 0)), "dim": not afford, "sel": sel}
