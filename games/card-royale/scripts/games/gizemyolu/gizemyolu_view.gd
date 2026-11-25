extends BattleView
## Gizem Yolu — 3 ŞERİTLİ kule savunması. Düşmanlar üç yoldan üsse yürür. Mana harcayıp bir
## ŞERİDE savaşçı diz; savaşçı o şeritteki en öndeki düşmanla dövüşür (karşılıklı hasar).
## Bir düşman üsse varırsa can götürür. 4 dalgayı atlat. (Kart seç → şeride dokun.)

const UNITS := {
	"pike":  {"name": "MIZRAK", "cost": 2, "atk": 3, "hp": 5, "icon": "sword", "col": "#27AE60", "rare": 0},
	"golem": {"name": "GOLEM", "cost": 3, "atk": 2, "hp": 10, "icon": "shield", "col": "#7F8C8D", "rare": 0},
	"flame": {"name": "ALEV", "cost": 4, "atk": 6, "hp": 4, "icon": "flame", "col": "#C0392B", "rare": 1},
	"archer":{"name": "OKÇU", "cost": 3, "atk": 4, "hp": 3, "icon": "bolt", "col": "#2980B9", "rare": 0},
	"brute": {"name": "DEV", "cost": 5, "atk": 8, "hp": 8, "icon": "axe", "col": "#8E44AD", "rare": 2},
}
const MAX_WAVE := 4
const LANES := 3

var _mana := 3
var _max_mana := 3
var _base := 18
var _wave := 0
var _hand: Array = []
var _units: Array = [[], [], []]     # şerit başına savaşçılar {atk,hp}
var _enemies: Array = [[], [], []]   # şerit başına düşmanlar {hp,atk,step}
var _sel := -1
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _stat: Label
var _info: Label

func _ready() -> void:
	_chrome("GİZEM YOLU")
	battle_bg(Color("#117A65"), Vector2(0.5, 0.42))
	_rng = Deck.make_rng(0)
	_stat = label(_bar, "", Vector2(0, 150), Vector2(720, 40), 30, Color("#FF8A80"))
	_info = label(_bar, "", Vector2(0, 690), Vector2(720, 40), 26, Color("#FFE07A"))
	button("TUR BİTİR", Vector2(230, alt_y(1104)), Vector2(260, 74), func(): end_turn())
	new_game()

func hand_count() -> int: return _hand.size()
func on_card_tap(i: int) -> void:
	_sel = i
	_render()

func new_game() -> void:
	_mana = 3; _max_mana = 3; _base = 18; _wave = 0
	_units = [[], [], []]; _enemies = [[], [], []]
	_sel = -1; _over = false
	_hand = ["pike", "golem", "flame", "pike", "golem"]
	_spawn_wave()
	_msg = tr("KART SEÇ → ŞERİDE KUR")
	_render()

func _spawn_wave() -> void:
	_wave += 1
	for lane in LANES:
		var n := 1 + _wave / 2
		for k in n:
			var hp := 4 + _wave * 2
			_enemies[lane].append({"hp": hp, "max": hp, "atk": 2, "step": 5 + k})

func place(lane: int) -> bool:
	if _over or _sel < 0 or _sel >= _hand.size() or lane < 0 or lane >= LANES:
		return false
	var u: Dictionary = UNITS[_hand[_sel]]
	if _mana < int(u["cost"]):
		return false
	_mana -= int(u["cost"])
	_units[lane].append({"atk": int(u["atk"]), "hp": int(u["hp"]), "max": int(u["hp"]), "name": u["name"], "icon": u["icon"]})
	_hand.remove_at(_sel)
	_sel = -1
	_juice.play("place", 1.0, -4.0)
	_render()
	return true

func end_turn() -> void:
	if _over:
		return
	for lane in LANES:
		_resolve_lane(lane)
	if _base <= 0:
		_base = 0
		_over = true
		_msg = tr("ÜS DÜŞTÜ")
		banner("YENİLDİN", Color("#F2A6A6"))
		_render()
		return
	if _all_clear():
		if _wave >= MAX_WAVE:
			_over = true
			_msg = tr("TÜM DALGALAR PÜSKÜRTÜLDÜ!")
			Save.set_value("gizemyolu_wins", int(Save.get_value("gizemyolu_wins", 0)) + 1)
			celebrate("KAZANDIN!")
			_render()
			return
		_spawn_wave()
	_max_mana = mini(_max_mana + 1, 8)
	_mana = _max_mana
	if _hand.size() < 6:
		_hand.append(UNITS.keys()[_rng.randi_range(0, UNITS.size() - 1)])
	_msg = tr("DALGA %d") % _wave
	_render()

func _resolve_lane(lane: int) -> void:
	# önce savaşçı vs en öndeki düşman dövüşü
	var units: Array = _units[lane]
	var foes: Array = _enemies[lane]
	if not units.is_empty() and not foes.is_empty():
		var fi := _front(foes)
		var u: Dictionary = units[0]
		u["hp"] = int(u["hp"]) - int(foes[fi]["atk"])
		foes[fi]["hp"] = int(foes[fi]["hp"]) - int(u["atk"])
		if int(foes[fi]["hp"]) <= 0:
			foes.remove_at(fi)
		if int(u["hp"]) <= 0:
			units.remove_at(0)
	# kalan düşmanlar ilerler; savaşçı yoksa üsse varır
	var survivors: Array = []
	for e in foes:
		e["step"] = int(e["step"]) - 1
		if int(e["step"]) <= 0 and units.is_empty():
			_base -= int(e["atk"])
		else:
			e["step"] = maxi(int(e["step"]), 0 if not units.is_empty() else int(e["step"]))
			survivors.append(e)
	_enemies[lane] = survivors

func _front(foes: Array) -> int:
	var idx := 0
	for k in foes.size():
		if int(foes[k]["step"]) < int(foes[idx]["step"]):
			idx = k
	return idx

func _all_clear() -> bool:
	for lane in LANES:
		if not _enemies[lane].is_empty():
			return false
	return true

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
	for lane in LANES:
		if Rect2(Vector2(20, 220 + lane * 150), Vector2(680, 140)).has_point(p):
			place(lane)
			return

func _render() -> void:
	clear_cards()
	for lane in LANES:
		var y := 224 + lane * 150
		var strip := body_block(Vector2(20, y), Vector2(680, 138), Color(0.12, 0.18, 0.12, 0.5), Color("#3B5A3B"))
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# üs duvarı (sol kenar) — düşmanların yürüdüğü savunma hattı
		var wall := ColorRect.new()
		wall.position = Vector2(20, y + 6)
		wall.size = Vector2(8, 126)
		wall.color = Color("#43D9C0")
		wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_card_layer.add_child(wall)
		# savaşçılar (sol)
		for k in _units[lane].size():
			var u: Dictionary = _units[lane][k]
			vtoken(Vector2(30 + k * 72, y + 22), {"title": String(u.get("name", "")), "icon": String(u.get("icon", "sword")),
				"color": "#1E5631", "hp": int(u["hp"]), "max": int(u.get("max", u["hp"])), "atk": int(u["atk"]), "sub": ""}, 64, 100)
		# düşmanlar (sağ, adıma göre)
		var foes: Array = _enemies[lane].duplicate()
		foes.sort_custom(func(a, b): return int(a["step"]) > int(b["step"]))
		for k in foes.size():
			var e: Dictionary = foes[k]
			vtoken(Vector2(632 - k * 72, y + 22), {"title": "→%d" % int(e["step"]), "icon": "skull",
				"color": "#7B241C", "hp": int(e["hp"]), "max": int(e["max"]), "atk": int(e["atk"]), "sub": ""}, 64, 100)
	for i in _hand.size():
		var c: Dictionary = UNITS[_hand[i]]
		vcard(Vector2(card_x(i, _hand.size()), 800), {"title": c["name"], "icon": c["icon"],
			"cost": int(c["cost"]), "lines": [{"icon": "sword", "val": str(int(c["atk"]))},
			{"icon": "potion", "val": str(int(c["hp"]))}], "color": c["col"],
			"rare": int(c.get("rare", 0)), "dim": _mana < int(c["cost"]), "sel": i == _sel})
	if _stat:
		_stat.text = tr("ÜS ♥ %d   ·   DALGA %d/%d   ·   💧 %d/%d") % [_base, _wave, MAX_WAVE, _mana, _max_mana]
	if _info:
		_info.text = _msg
