extends BattleView
## Zindan Izgarası — tuzak savunması. 5 kareli koridor; canavarlar üsse doğru ilerler. Mana
## harcayıp bir kareye TUZAK kur (tek-atım). Canavar tuzaklı kareye basınca tuzak patlar ve
## tükenir. Üsse varan can götürür. 4 dalgayı atlat. (Kart seç → koridor karesine dokun.)

const TRAPS := {
	"spike": {"name": "DİKEN", "cost": 1, "dmg": 4, "icon": "trap", "col": "#7F8C8D", "rare": 0},
	"fire":  {"name": "ATEŞ", "cost": 2, "dmg": 7, "icon": "flame", "col": "#C0392B", "rare": 0},
	"arcane":{"name": "BÜYÜ", "cost": 3, "dmg": 12, "icon": "aura", "col": "#8E44AD", "rare": 1},
	"bolt":  {"name": "ŞİMŞEK", "cost": 2, "dmg": 8, "icon": "bolt", "col": "#F1C40F", "rare": 1},
	"pit":   {"name": "ÇUKUR", "cost": 4, "dmg": 20, "icon": "skull", "col": "#5D2E0C", "rare": 2},
}
const TILES := 5
const MAX_WAVE := 4

var _mana := 3
var _max_mana := 3
var _base := 15
var _wave := 0
var _hand: Array = []
var _tiles: Array = [0, 0, 0, 0, 0]     # her kare: tuzak hasarı (0 = boş)
var _enemies: Array = []                # {hp,atk,pos}
var _sel := -1
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _stat: Label
var _info: Label

func _ready() -> void:
	_chrome("ZİNDAN IZGARASI")
	battle_bg(Color("#7D3C0A"), Vector2(0.5, 0.28))
	_rng = Deck.make_rng(0)
	_stat = label(_bar, "", Vector2(0, 150), Vector2(720, 40), 30, Color("#FF8A80"))
	# ── DURUM YAZISI TUZAK KARELERİNİN ÜSTÜNE BİNİYORDU ────────────────────
	# Yazı y=470'te, tuzak kareleri y=380'de ve 120 px yüksekliğinde, yani
	# 380–500 bandını kaplıyor. "KART SEÇ → KAREYE TUZAK KUR" karelerin alt
	# kenarından geçip okunmaz hâle geliyordu (2026-08-31, 2. gözle tur).
	# Düşman rozetleri 244'te; 530 karelerin ALTINDA ve el 800'de başlıyor.
	_info = label(_bar, "", Vector2(0, 530), Vector2(720, 40), 26, Color("#FFE07A"))
	button("TUR BİTİR", Vector2(230, alt_y(1104)), Vector2(260, 74), func(): end_turn())
	new_game()

func hand_count() -> int: return _hand.size()
func on_card_tap(i: int) -> void:
	_sel = i
	_render()

func new_game() -> void:
	_mana = 3; _max_mana = 3; _base = 15; _wave = 0
	_tiles = [0, 0, 0, 0, 0]
	_enemies = []; _sel = -1; _over = false
	_hand = ["spike", "spike", "fire", "arcane", "fire"]
	_spawn_wave()
	_msg = tr("KART SEÇ → KAREYE TUZAK KUR")
	_render()

func _spawn_wave() -> void:
	_wave += 1
	var n := 2 + _wave
	for k in n:
		var hp := 5 + _wave * 2
		_enemies.append({"hp": hp, "max": hp, "atk": 2, "pos": TILES + k})

func arm(tile: int) -> bool:
	if _over or _sel < 0 or _sel >= _hand.size():
		return false
	if tile < 0 or tile >= TILES or int(_tiles[tile]) > 0:
		return false
	var t: Dictionary = TRAPS[_hand[_sel]]
	if _mana < int(t["cost"]):
		return false
	_mana -= int(t["cost"])
	_tiles[tile] = int(t["dmg"])
	_hand.remove_at(_sel)
	_sel = -1
	_juice.play("place", 1.0, -4.0)
	_render()
	return true

func end_turn() -> void:
	if _over:
		return
	var survivors: Array = []
	for e in _enemies:
		e["pos"] = int(e["pos"]) - 1
		var pos: int = int(e["pos"])
		if pos >= 0 and pos < TILES and int(_tiles[pos]) > 0:
			var tdmg := int(_tiles[pos])
			e["hp"] = int(e["hp"]) - tdmg
			_tiles[pos] = 0            # tuzak tükenir
			_juice.play("invalid", 1.0, -4.0)
			# tuzak patlaması juice'u — canavarın koridor konumunda (hareketli token, elle)
			var cx := _tile_x(mini(pos, TILES - 1)) + 60.0
			var big := tdmg >= 12
			hit_spark(Vector2(cx, 292.0), Color("#FF8A3D"), big)
			pop_number(Vector2(cx, 262.0), "-%d" % tdmg, Color("#FFB25A"), big)
			shake(9.0 if big else 5.0)
		if int(e["hp"]) <= 0:
			continue
		if pos <= 0:
			_base -= int(e["atk"])     # üsse vardı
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
	if _enemies.is_empty():
		if _wave >= MAX_WAVE:
			_over = true
			_msg = tr("ZİNDAN SAVUNULDU!")
			Save.set_value("dungeoncards_wins", int(Save.get_value("dungeoncards_wins", 0)) + 1)
			celebrate("KAZANDIN!")
			_render()
			return
		_spawn_wave()
	_max_mana = mini(_max_mana + 1, 8)
	_mana = _max_mana
	if _hand.size() < 6:
		_hand.append(TRAPS.keys()[_rng.randi_range(0, TRAPS.size() - 1)])
	_msg = tr("DALGA %d") % _wave
	_render()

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
	for tile in TILES:
		if Rect2(Vector2(_tile_x(tile), 380), Vector2(120, 120)).has_point(p):
			arm(tile)
			return

func _tile_x(tile: int) -> float:
	return 40 + tile * 130

func _render() -> void:
	clear_cards()
	# koridor kareleri (0 = üs yanı solda, TILES-1 sağda)
	for tile in TILES:
		var trapped: bool = int(_tiles[tile]) > 0
		var col := Color("#4A2C2C") if not trapped else Color("#6E3B10")
		var b := body_block(Vector2(_tile_x(tile), 380), Vector2(120, 120), col, Color("#8A6D3B"))
		if trapped:
			plabel(b, "⚠%d" % int(_tiles[tile]), 46, 26, Color("#FFD166"), 120)
	# üs işareti (sol) — kare 0'ın hedefi
	# canavarlar pozisyonuna göre (pos 0..TILES koridor üstünde; büyük pos sağda spawn)
	for e in _enemies:
		var pos: int = clampi(int(e["pos"]), 0, TILES)
		var x := _tile_x(mini(pos, TILES - 1)) + 18
		vtoken(Vector2(x, 244), {"title": "@%d" % pos, "icon": "skull", "color": "#7B241C",
			"hp": int(e["hp"]), "max": int(e["max"]), "atk": int(e["atk"]), "sub": ""}, 84, 96)
	for i in _hand.size():
		var c: Dictionary = TRAPS[_hand[i]]
		vcard(Vector2(card_x(i, _hand.size()), 800), {"title": c["name"], "icon": c["icon"],
			"cost": int(c["cost"]), "lines": [{"icon": "trap", "val": str(int(c["dmg"]))}],
			"color": c["col"], "rare": int(c.get("rare", 0)), "dim": _mana < int(c["cost"]), "sel": i == _sel})
	if _stat:
		_stat.text = tr("ÜS ♥ %d   ·   DALGA %d/%d   ·   💧 %d/%d") % [_base, _wave, MAX_WAVE, _mana, _max_mana]
	if _info:
		_info.text = _msg
