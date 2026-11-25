extends BattleView
## Üç Yalan — çoklu-hedef roguelike. Aynı anda 3 düşman. Bir düşmana dokunup HEDEF seç,
## sonra saldırı kartı oyna → seçili hedefe vurur. Üçünü de indir; her tur hepsi birden vurur.

const LIBRARY := {
	"jab":   {"name": "DÜRT", "cost": 1, "dmg": 5, "blk": 0, "aoe": false, "icon": "sword", "col": "#C0392B", "rare": 0},
	"ward":  {"name": "SET", "cost": 1, "dmg": 0, "blk": 6, "aoe": false, "icon": "shield", "col": "#2E86C1", "rare": 0},
	"blast": {"name": "PATLAMA", "cost": 2, "dmg": 4, "blk": 0, "aoe": true, "icon": "flame", "col": "#8E44AD", "rare": 1},
	"pierce":{"name": "DELİK", "cost": 2, "dmg": 9, "blk": 0, "aoe": false, "icon": "bolt", "col": "#CA6F1E", "rare": 1},
}

var _draw: Array = []
var _hand: Array = []
var _discard: Array = []
var _hp := 34
var _energy := 3
var _block := 0
var _foes: Array = []        # {hp, max, intent}
var _target := 0
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _pstat: Label

func _ready() -> void:
	_chrome("ÜÇ YALAN")
	battle_bg(Color("#922B21"), Vector2(0.5, 0.24))
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 40), 26, Color("#FFE07A"))
	_pstat = label(_bar, "", Vector2(0, 700), Vector2(720, 40), 30, Color("#A5D6A7"))
	button("TUR BİTİR", Vector2(230, alt_y(1104)), Vector2(260, 74), func(): end_turn())
	new_game()

var _info: Label
func hand_count() -> int: return _hand.size()
func on_card_tap(i: int) -> void: play_card(i)

func new_game() -> void:
	_draw = []
	for _i in 5: _draw.append("jab")
	for _i in 3: _draw.append("ward")
	_draw.append("blast"); _draw.append("blast"); _draw.append("pierce")
	Deck.shuffle(_draw, _rng)
	_discard = []; _hand = []
	_hp = 34; _energy = 3; _block = 0
	_foes = []
	for k in 3:
		_foes.append({"hp": 14 + k * 2, "max": 14 + k * 2, "intent": 4 + k})
	_target = 0
	_over = false
	_msg = tr("HEDEF SEÇ + KART OYNA")
	_draw_hand()
	_render()

func _draw_hand() -> void:
	for _i in 5:
		if _draw.is_empty():
			_draw = _discard; _discard = []
			Deck.shuffle(_draw, _rng)
		if not _draw.is_empty():
			_hand.append(_draw.pop_back())

func _alive() -> int:
	var n := 0
	for f in _foes:
		if int(f["hp"]) > 0: n += 1
	return n

func play_card(i: int) -> bool:
	if _over or i < 0 or i >= _hand.size():
		return false
	var c: Dictionary = LIBRARY[_hand[i]]
	if _energy < int(c["cost"]):
		return false
	_energy -= int(c["cost"])
	_block += int(c["blk"])
	if int(c["dmg"]) > 0:
		if bool(c["aoe"]):
			for f in _foes:
				if int(f["hp"]) > 0:
					f["hp"] = int(f["hp"]) - int(c["dmg"])
		elif int(_foes[_target]["hp"]) > 0:
			_foes[_target]["hp"] = int(_foes[_target]["hp"]) - int(c["dmg"])
	_discard.append(_hand[i])
	_hand.remove_at(i)
	_juice.play("place", 1.0, -4.0)
	if _alive() == 0:
		_over = true
		_msg = tr("HEPSİ YENİLDİ!")
		Save.set_value("indieslies_wins", int(Save.get_value("indieslies_wins", 0)) + 1)
		celebrate("KAZANDIN!")
	elif int(_foes[_target]["hp"]) <= 0:
		_pick_next_target()
	_render()
	return true

func _pick_next_target() -> void:
	for k in _foes.size():
		if int(_foes[k]["hp"]) > 0:
			_target = k
			return

func select_target(k: int) -> void:
	if k >= 0 and k < _foes.size() and int(_foes[k]["hp"]) > 0:
		_target = k
		_render()

func end_turn() -> void:
	if _over:
		return
	var total := 0
	for f in _foes:
		if int(f["hp"]) > 0:
			total += int(f["intent"])
	_hp -= maxi(0, total - _block)
	_block = 0
	if _hp <= 0:
		_over = true
		_msg = tr("YENİLDİN")
		banner("YENİLDİN", Color("#F2A6A6"))
		_render()
		return
	_discard.append_array(_hand); _hand = []
	_energy = 3
	_draw_hand()
	_msg = tr("HEDEF SEÇ + KART OYNA")
	_render()

## Düşman gövdelerine dokunma → hedef seçimi (el kartlarının üstünde değil).
func _unhandled_input(event: InputEvent) -> void:
	if _over:
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for k in 3:
		if Rect2(Vector2(70 + k * 210, 210), Vector2(180, 180)).has_point(p):
			select_target(k)
			return

func _render() -> void:
	clear_cards()
	for k in _foes.size():
		var f: Dictionary = _foes[k]
		var dead: bool = int(f["hp"]) <= 0
		vtoken(Vector2(70 + k * 210, 200), {"title": tr("DÜŞMAN %d") % (k + 1), "icon": "skull",
			"color": "#7B241C", "hp": maxi(0, int(f["hp"])), "max": int(f["max"]),
			"atk": int(f["intent"]), "sub": "niyet", "sel": k == _target and not dead, "dead": dead, "threat": true}, 176, 176)
	for i in _hand.size():
		var c: Dictionary = LIBRARY[_hand[i]]
		var lines: Array = []
		if int(c["dmg"]) > 0: lines.append({"icon": ("flame" if bool(c["aoe"]) else "sword"), "val": (tr("TÜM %d") % int(c["dmg"]) if bool(c["aoe"]) else str(int(c["dmg"])))})
		if int(c["blk"]) > 0: lines.append({"icon": "shield", "val": str(int(c["blk"]))})
		vcard(Vector2(card_x(i, _hand.size()), 800), {"title": c["name"], "icon": c["icon"],
			"cost": int(c["cost"]), "lines": lines, "color": c["col"], "rare": int(c.get("rare", 0)),
			"dim": _energy < int(c["cost"])})
	if _pstat:
		_pstat.text = tr("SEN ♥ %d/34   🛡 %d   ⚡ %d/3   ·   hedef #%d") % [_hp, _block, _energy, _target + 1]
	if _info:
		_info.text = _msg
