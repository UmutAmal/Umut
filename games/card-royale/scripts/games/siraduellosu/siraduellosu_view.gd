extends CcgView
## Sıra Düellosu — BÜKÜLEN MANA: kullanılmayan mana sonraki tura 3''e kadar taşınır.

var _spell_mana := 0

const POOL := [
	{"name": "ÇAYLAK", "cost": 1, "atk": 2, "hp": 1, "icon": "sword", "col": "#C0392B", "rare": 0},
	{"name": "NİŞANCI", "cost": 1, "atk": 1, "hp": 2, "icon": "bolt", "col": "#F1C40F", "rare": 0},
	{"name": "BASKINCI", "cost": 2, "atk": 4, "hp": 1, "icon": "flame", "col": "#E67E22", "rare": 0},
	{"name": "VAHŞİ", "cost": 2, "atk": 3, "hp": 3, "icon": "axe", "col": "#B9770E", "rare": 0},
	{"name": "ÖNCÜ", "cost": 3, "atk": 4, "hp": 3, "icon": "sword", "col": "#C0392B", "rare": 1},
	{"name": "USTA", "cost": 4, "atk": 5, "hp": 4, "icon": "crown", "col": "#8E44AD", "rare": 1},
	{"name": "KARANLIK", "cost": 5, "atk": 7, "hp": 5, "icon": "aura", "col": "#16A085", "rare": 1},
	{"name": "EFSANE", "cost": 6, "atk": 8, "hp": 6, "icon": "star", "col": "#5DADE2", "rare": 2},
]

func game_title() -> String: return "SIRA DÜELLOSU"
func pool() -> Array: return POOL
func on_new_game() -> void: _spell_mana = 0

func gain_mana() -> void:
	_spell_mana = mini(_spell_mana + _mana, 3)
	_max_mana = mini(_max_mana + 1, 10)
	_mana = _max_mana + _spell_mana
	_spell_mana = 0

func extra_stat() -> String: return ""
