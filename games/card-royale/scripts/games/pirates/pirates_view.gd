extends BattleView
## Korsan Destesi — menzilli savaş roguelike. Ateşli kartlar MERMİ ister; mermi biterse
## ateş edemezsin. ŞARJÖR aksiyonu mermiyi doldurur (ama tur harcar). Düşmanı indir.

const LIBRARY := {
	"pistol": {"name": "TABANCA", "cost": 1, "dmg": 6, "blk": 0, "ammo": 1, "icon": "gun", "col": "#C0392B", "rare": 0},
	"parry":  {"name": "SAVUŞTUR", "cost": 1, "dmg": 0, "blk": 6, "ammo": 0, "icon": "shield", "col": "#2E86C1", "rare": 0},
	"volley": {"name": "YAYLIM", "cost": 2, "dmg": 11, "blk": 0, "ammo": 2, "icon": "gun", "col": "#8E44AD", "rare": 1},
	"cutlass":{"name": "PALA", "cost": 1, "dmg": 5, "blk": 0, "ammo": 0, "icon": "sword", "col": "#CA6F1E", "rare": 0},
}
const MAG := 6

var _draw: Array = []
var _hand: Array = []
var _discard: Array = []
var _hp := 30
var _energy := 3
var _block := 0
var _ammo := 6
var _ehp := 44
var _intent := 9
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _pstat: Label
var _estat: Label

func _ready() -> void:
	_chrome("KORSAN DESTESİ")
	battle_bg(Color("#4D341A"), Vector2(0.5, 0.24))
	_rng = Deck.make_rng(0)
	_estat = label(_bar, "", Vector2(0, 150), Vector2(720, 40), 30, Color("#FF8A80"))
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 40), 24, Color("#FFE07A"))
	_pstat = label(_bar, "", Vector2(0, 700), Vector2(720, 40), 30, Color("#A5D6A7"))
	button("ŞARJÖR", Vector2(70, alt_y(1104)), Vector2(200, 74), func(): reload())
	button("TUR BİTİR", Vector2(300, alt_y(1104)), Vector2(240, 74), func(): end_turn())
	new_game()

var _info: Label
func hand_count() -> int: return _hand.size()
func on_card_tap(i: int) -> void: play_card(i)

func new_game() -> void:
	_draw = []
	for _i in 4: _draw.append("pistol")
	for _i in 3: _draw.append("parry")
	for _i in 3: _draw.append("cutlass")
	_draw.append("volley"); _draw.append("volley")
	Deck.shuffle(_draw, _rng)
	_discard = []; _hand = []
	_hp = 30; _energy = 3; _block = 0; _ammo = MAG
	_ehp = 44
	_intent = _rng.randi_range(7, 12)
	_over = false
	_msg = tr("ATEŞ ET / PALA / ŞARJÖR")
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
	if _over or i < 0 or i >= _hand.size():
		return false
	var c: Dictionary = LIBRARY[_hand[i]]
	if _energy < int(c["cost"]) or _ammo < int(c["ammo"]):
		return false
	_energy -= int(c["cost"])
	_ammo -= int(c["ammo"])
	_ehp -= int(c["dmg"])
	_block += int(c["blk"])
	_discard.append(_hand[i])
	_hand.remove_at(i)
	_juice.play("place", 1.0, -4.0)
	if _ehp <= 0:
		_ehp = 0
		_over = true
		_msg = tr("DÜŞMAN İNDİRİLDİ!")
		Save.set_value("pirates_wins", int(Save.get_value("pirates_wins", 0)) + 1)
		celebrate("KAZANDIN!")
	_render()
	return true

## ŞARJÖR: mermiyi doldur ama enerjiyi ve turu bitir (düşman vurur).
func reload() -> void:
	if _over:
		return
	_ammo = MAG
	_juice.play("stock", 1.0, -4.0)
	_msg = tr("ŞARJÖR DOLDU")
	end_turn()

func end_turn() -> void:
	if _over:
		return
	_hp -= maxi(0, _intent - _block)
	_block = 0
	if _hp <= 0:
		_over = true
		_msg = tr("YENİLDİN")
		banner("YENİLDİN", Color("#F2A6A6"))
		_render()
		return
	_discard.append_array(_hand); _hand = []
	_energy = 3
	_intent = _rng.randi_range(7, 12)
	_draw_hand()
	_render()

func _render() -> void:
	clear_cards()
	vtoken(Vector2(276, 200), {"title": "DÜŞMAN", "icon": "skull", "color": "#4D341A",
		"hp": _ehp, "max": 44, "atk": _intent, "sub": "niyet", "threat": true}, 168, 168)
	for i in _hand.size():
		var c: Dictionary = LIBRARY[_hand[i]]
		var lines: Array = []
		if int(c["dmg"]) > 0: lines.append({"icon": "sword", "val": str(int(c["dmg"]))})
		if int(c["blk"]) > 0: lines.append({"icon": "shield", "val": str(int(c["blk"]))})
		if int(c["ammo"]) > 0: lines.append({"icon": "gun", "val": tr("%d mermi") % int(c["ammo"])})
		var afford: bool = _energy >= int(c["cost"]) and _ammo >= int(c["ammo"])
		vcard(Vector2(card_x(i, _hand.size()), 800), {"title": c["name"], "icon": c["icon"],
			"cost": int(c["cost"]), "lines": lines, "color": c["col"], "rare": int(c.get("rare", 0)),
			"dim": not afford})
	if _estat:
		_estat.text = tr("DÜŞMAN ♥ %d/44   NİYET ⚔%d") % [_ehp, _intent]
	if _pstat:
		_pstat.text = tr("SEN ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d") % [_hp, _block, _energy, _ammo, MAG]
	if _info:
		_info.text = _msg
