extends CcgView
## Diyar Büyücüleri — ARAZI: mana kendiliginden artmaz; her tur bir arazi koyup tavani +1 yukselt.

var _land_played := false

const POOL := [
	{"name": "GOBLİN", "cost": 1, "atk": 2, "hp": 1, "icon": "sword", "col": "#C0392B", "rare": 0},
	{"name": "ELF", "cost": 1, "atk": 1, "hp": 2, "icon": "aura", "col": "#16A085", "rare": 0},
	{"name": "AYI", "cost": 2, "atk": 3, "hp": 3, "icon": "axe", "col": "#B9770E", "rare": 0},
	{"name": "GRİFON", "cost": 3, "atk": 3, "hp": 4, "icon": "bolt", "col": "#F1C40F", "rare": 0},
	{"name": "MELEK", "cost": 5, "atk": 5, "hp": 6, "icon": "shield", "col": "#2E86C1", "rare": 1},
	{"name": "HİDRA", "cost": 6, "atk": 7, "hp": 7, "icon": "flame", "col": "#E67E22", "rare": 1},
	{"name": "EJDER", "cost": 7, "atk": 8, "hp": 8, "icon": "crown", "col": "#8E44AD", "rare": 1},
	{"name": "TİTAN", "cost": 9, "atk": 11, "hp": 11, "icon": "star", "col": "#5DADE2", "rare": 2},
]

func game_title() -> String: return "DİYAR BÜYÜCÜLERİ"
func pool() -> Array: return POOL
func start_mana() -> int: return 1
func on_new_game() -> void: _land_played = false
func on_turn_start() -> void: _land_played = false

func gain_mana() -> void:
	_mana = _max_mana

func _ready() -> void:
	super._ready()
	button("ARAZI KOY (+1)", Vector2(70, alt_y(1024)), Vector2(280, 60), func(): play_land())

func play_land() -> void:
	if _over or _land_played or _max_mana >= 10:
		return
	_land_played = true
	_max_mana += 1
	_mana += 1
	_msg = tr("ARAZI — mana tavani %d") % _max_mana
	_juice.play("stock", 1.0, -5.0)
	_render()

func extra_stat() -> String:
	return "  " + tr("arazi:%s") % tr("kondu" if _land_played else "bos")
