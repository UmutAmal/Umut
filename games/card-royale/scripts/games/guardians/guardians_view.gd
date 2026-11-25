extends BattleView
## Kalkan Destesi — kule savunması. Tek yol; düşmanlar 6 adım öteden üsse yürür. Mana harcayıp
## KORUYUCU kule diz (kalıcı); her tur tüm kuleler en öndeki düşmana ateş eder. Düşman üsse
## varırsa can götürür. 4 dalgayı üssün düşmeden atlat.

const TOWERS := {
	"arch":  {"name": "OKÇU", "cost": 2, "dmg": 3, "icon": "bolt", "col": "#27AE60", "rare": 0},
	"cannon":{"name": "TOP", "cost": 3, "dmg": 5, "icon": "flame", "col": "#C0392B", "rare": 0},
	"mage":  {"name": "BÜYÜCÜ", "cost": 4, "dmg": 8, "icon": "aura", "col": "#8E44AD", "rare": 1},
	"sniper":{"name": "NİŞANCI", "cost": 5, "dmg": 12, "icon": "bolt", "col": "#2980B9", "rare": 2},
}
const MAX_WAVE := 4

var _mana := 3
var _max_mana := 3
var _base := 20
var _wave := 0
var _hand: Array = []
var _towers: Array = []      # [{dmg}]
var _enemies: Array = []     # [{hp,atk,step}]
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _stat: Label
var _info: Label

func _ready() -> void:
	_chrome("KALKAN DESTESİ")
	battle_bg(Color("#1E5631"), Vector2(0.5, 0.22))
	_rng = Deck.make_rng(0)
	_stat = label(_bar, "", Vector2(0, 150), Vector2(720, 40), 30, Color("#FF8A80"))
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 40), 26, Color("#FFE07A"))
	button("DALGA / TUR BİTİR", Vector2(200, alt_y(1104)), Vector2(320, 74), func(): end_turn())
	new_game()

func hand_count() -> int: return _hand.size()
func on_card_tap(i: int) -> void: place(i)

func new_game() -> void:
	_mana = 3; _max_mana = 3; _base = 20; _wave = 0
	_towers = []; _enemies = []; _over = false
	_hand = ["arch", "arch", "cannon", "mage", "arch"]
	_spawn_wave()
	_msg = tr("KULE DİZ")
	_render()

func _spawn_wave() -> void:
	_wave += 1
	var n := 2 + _wave
	for k in n:
		var hp := 4 + _wave * 2
		_enemies.append({"hp": hp, "max": hp, "atk": 2, "step": 6 + k})

func place(i: int) -> bool:
	if _over or i < 0 or i >= _hand.size():
		return false
	var t: Dictionary = TOWERS[_hand[i]]
	if _mana < int(t["cost"]):
		return false
	_mana -= int(t["cost"])
	_towers.append({"dmg": int(t["dmg"]), "name": t["name"], "icon": t["icon"]})
	_hand.remove_at(i)
	_juice.play("place", 1.0, -4.0)
	_render()
	return true

func _front() -> int:
	# üsse en yakın (step en küçük) canlı düşman indexi
	var idx := -1
	for k in _enemies.size():
		if idx < 0 or int(_enemies[k]["step"]) < int(_enemies[idx]["step"]):
			idx = k
	return idx

func end_turn() -> void:
	if _over:
		return
	# kuleler en öndekine odak ateşi
	var n0 := _enemies.size()
	var fx := clampf(36.0 + float(maxi(0, n0 - 1)) * 92.0 + 42.0, 60.0, 660.0)  # ön (sağdaki) düşman merkezi
	var vol := 0
	for t in _towers:
		var f := _front()
		if f < 0:
			break
		_enemies[f]["hp"] = int(_enemies[f]["hp"]) - int(t["dmg"])
		vol += int(t["dmg"])
		if int(_enemies[f]["hp"]) <= 0:
			_enemies.remove_at(f)
	# kule yaylım-ateşi juice'u — ön hatta tek patlama (hareketli tokenlar, elle)
	if vol > 0:
		var big := vol >= 12
		hit_spark(Vector2(fx, 288.0), Color("#FFD23D"), big)
		pop_number(Vector2(fx, 258.0), "-%d" % vol, Color("#FFE07A"), big)
		shake(9.0 if big else 5.0)
	# düşmanlar ilerler; üsse varan vurur
	var survivors: Array = []
	for e in _enemies:
		e["step"] = int(e["step"]) - 1
		if int(e["step"]) <= 0:
			_base -= int(e["atk"])
		else:
			survivors.append(e)
	_enemies = survivors
	if _base <= 0:
		_base = 0
		_over = true
		_msg = tr("ÜS DÜŞTÜ")
		banner("YENİLDİN", Color("#F2A6A6"))
		_render()
		return
	# dalga temizlendiyse sıradaki (ya da zafer)
	if _enemies.is_empty():
		if _wave >= MAX_WAVE:
			_over = true
			_msg = tr("TÜM DALGALAR PÜSKÜRTÜLDÜ!")
			Save.set_value("guardians_wins", int(Save.get_value("guardians_wins", 0)) + 1)
			celebrate("KAZANDIN!")
			_render()
			return
		_spawn_wave()
	_max_mana = mini(_max_mana + 1, 8)
	_mana = _max_mana
	if _hand.size() < 6:
		_hand.append(TOWERS.keys()[_rng.randi_range(0, TOWERS.size() - 1)])
	_msg = tr("DALGA %d — KULE DİZ") % _wave
	_render()

func _render() -> void:
	clear_cards()
	# düşman sırası (adıma göre soldan sağa)
	var srt := _enemies.duplicate()
	srt.sort_custom(func(a, b): return int(a["step"]) > int(b["step"]))
	for k in srt.size():
		var e: Dictionary = srt[k]
		vtoken(Vector2(36 + k * 92, 240), {"title": "→%d" % int(e["step"]), "icon": "skull",
			"color": "#7B241C", "hp": int(e["hp"]), "max": int(e["max"]), "atk": int(e["atk"]), "sub": ""}, 84, 96)
	# dizili kuleler
	for k in _towers.size():
		var t: Dictionary = _towers[k]
		vtoken(Vector2(36 + k * 84, 560), {"title": String(t.get("name", "KULE")), "icon": String(t.get("icon", "tower")),
			"color": "#1E5631", "hp": 1, "max": 1, "atk": int(t["dmg"]), "sub": ""}, 76, 92)
	# el
	for i in _hand.size():
		var c: Dictionary = TOWERS[_hand[i]]
		vcard(Vector2(card_x(i, _hand.size()), 800), {"title": c["name"], "icon": c["icon"],
			"cost": int(c["cost"]), "lines": [{"icon": "sword", "val": str(int(c["dmg"]))}],
			"color": c["col"], "rare": int(c.get("rare", 0)), "dim": _mana < int(c["cost"])})
	if _stat:
		_stat.text = tr("ÜS ♥ %d   ·   DALGA %d/%d   ·   💧 %d/%d") % [_base, _wave, MAX_WAVE, _mana, _max_mana]
	if _info:
		_info.text = _msg
