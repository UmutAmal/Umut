extends BattleView
## Gölge Hırsızı — gizlilik roguelike. GÖLGE harcayıp SIN/ÇAL/SÖNDÜR/VUR-KAP oyna.
## Tur sonunda tetikteki nöbetçi alarmı yükseltir. Alarm 10'a varmadan HEDEF altını topla.

const LIBRARY := {
	"sneak":  {"name": "SIN", "cost": 1, "quiet": 3, "gold": 0, "alarm": 0, "icon": "eye", "col": "#34495E", "rare": 0},
	"steal":  {"name": "ÇAL", "cost": 1, "quiet": 0, "gold": 4, "alarm": 1, "icon": "coin", "col": "#B8860B", "rare": 0},
	"douse":  {"name": "SÖNDÜR", "cost": 2, "quiet": 1, "gold": 0, "alarm": -3, "icon": "potion", "col": "#2E86C1", "rare": 1},
	"grab":   {"name": "VUR-KAP", "cost": 2, "quiet": 0, "gold": 7, "alarm": 2, "icon": "coin", "col": "#8E44AD", "rare": 1},
	"smoke":  {"name": "DUMAN", "cost": 2, "quiet": 6, "gold": 0, "alarm": -1, "icon": "aura", "col": "#566573", "rare": 1},
	"pick":   {"name": "YANKESİCİ", "cost": 1, "quiet": 0, "gold": 3, "alarm": 0, "icon": "coin", "col": "#B7950B", "rare": 1},
	"heist":  {"name": "SOYGUN", "cost": 3, "quiet": 0, "gold": 12, "alarm": 3, "icon": "crown", "col": "#7D3C98", "rare": 2},
}
const GOAL := 24

var _draw: Array = []
var _hand: Array = []
var _discard: Array = []
var _shadow := 3
var _gold := 0
var _alarm := 0
var _guard := 3
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _stat: Label
var _info: Label

func _ready() -> void:
	_chrome("GÖLGE HIRSIZI")
	battle_bg(Color("#2C3E50"), Vector2(0.5, 0.26))
	_rng = Deck.make_rng(0)
	_stat = label(_bar, "", Vector2(0, 150), Vector2(720, 40), 30, Color("#FF8A80"))
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 40), 26, Color("#FFE07A"))
	button("TUR BİTİR", Vector2(230, alt_y(1104)), Vector2(260, 74), func(): end_turn())
	new_game()

func hand_count() -> int: return _hand.size()
func on_card_tap(i: int) -> void: play_card(i)

func new_game() -> void:
	_draw = []
	for _i in 4: _draw.append("sneak")
	for _i in 4: _draw.append("steal")
	_draw.append("douse"); _draw.append("smoke")
	_draw.append("grab"); _draw.append("pick"); _draw.append("heist")
	Deck.shuffle(_draw, _rng)
	_discard = []; _hand = []
	_gold = 0; _alarm = 0; _shadow = 3
	_guard = _rng.randi_range(2, 4)
	_over = false
	_msg = tr("KART OYNA")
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
	if _shadow < int(c["cost"]):
		return false
	_shadow -= int(c["cost"])
	_gold += int(c["gold"])
	_guard = maxi(0, _guard - int(c["quiet"]))
	_alarm = clampi(_alarm + int(c["alarm"]), 0, 10)
	_discard.append(_hand[i])
	_hand.remove_at(i)
	_juice.play("place", 1.0, -4.0)
	if _gold >= GOAL:
		_win()
	_render()
	return true

func end_turn() -> void:
	if _over:
		return
	_alarm = clampi(_alarm + _guard, 0, 10)
	if _alarm >= 10:
		_lose()
		return
	_discard.append_array(_hand)
	_hand = []
	_shadow = 3
	_guard = _rng.randi_range(2, 4)
	_draw_hand()
	_msg = tr("KART OYNA")
	_render()

func _win() -> void:
	_over = true
	_msg = tr("SOYGUN TAMAM! %d altın") % _gold
	Save.set_value("golgehirsizi_wins", int(Save.get_value("golgehirsizi_wins", 0)) + 1)
	celebrate("KAZANDIN!")

func _lose() -> void:
	_over = true
	_msg = tr("ALARM! Yakalandın")
	banner("YAKALANDIN", Color("#F2A6A6"))

func _render() -> void:
	clear_cards()
	# nöbetçi/alarm jetonu (kalan güvenlik = 10-alarm)
	vtoken(Vector2(276, 210), {"title": "NÖBETÇİ", "icon": "eye", "color": "#5D6D7E",
		"hp": 10 - _alarm, "max": 10, "atk": _guard, "sub": "tetikte", "threat": true}, 168, 168)
	for i in _hand.size():
		var c: Dictionary = LIBRARY[_hand[i]]
		var lines: Array = []
		if int(c["gold"]) > 0: lines.append({"icon": "coin", "val": "+%d" % int(c["gold"])})
		if int(c["quiet"]) > 0: lines.append({"icon": "eye", "val": "-%d" % int(c["quiet"])})
		if int(c["alarm"]) != 0: lines.append({"icon": "aura", "val": "%+d" % int(c["alarm"])})
		vcard(Vector2(card_x(i, _hand.size()), 800), {"title": c["name"], "icon": c["icon"],
			"cost": int(c["cost"]), "lines": lines, "color": c["col"], "rare": int(c.get("rare", 0)),
			"dim": _shadow < int(c["cost"])})
	if _stat:
		_stat.text = tr("ALARM: %d/10   ·   nöbetçi tetikte: %d") % [_alarm, _guard]
	if _info:
		_info.text = "%s   ·   💰 %d/%d   🌑 %d" % [_msg, _gold, GOAL, _shadow]
