extends CcgView
## Enerji Ustaları — ENERJI: minion saldirmak icin enerji ister. Tur basina bir enerji tak.

var _attached := false

const POOL := [
	{"name": "PIÇU", "cost": 1, "atk": 1, "hp": 3, "icon": "bolt", "col": "#F1C40F", "rare": 0},
	{"name": "BÖCEK", "cost": 1, "atk": 2, "hp": 2, "icon": "aura", "col": "#16A085", "rare": 0},
	{"name": "SU", "cost": 2, "atk": 2, "hp": 5, "icon": "shield", "col": "#2E86C1", "rare": 0},
	{"name": "ATEŞ", "cost": 2, "atk": 4, "hp": 3, "icon": "flame", "col": "#E67E22", "rare": 0},
	{"name": "UÇAN", "cost": 3, "atk": 3, "hp": 5, "icon": "bolt", "col": "#F1C40F", "rare": 0},
	{"name": "PSİŞİK", "cost": 4, "atk": 5, "hp": 5, "icon": "aura", "col": "#16A085", "rare": 1},
	{"name": "EJDER", "cost": 5, "atk": 6, "hp": 7, "icon": "crown", "col": "#8E44AD", "rare": 1},
	{"name": "EFSANE", "cost": 6, "atk": 7, "hp": 9, "icon": "star", "col": "#5DADE2", "rare": 2},
]

func game_title() -> String: return "ENERJİ USTALARI"
func pool() -> Array: return POOL
func on_new_game() -> void: _attached = false
func on_turn_start() -> void: _attached = false

func on_summon(_c: Dictionary, placed: Dictionary) -> void:
	placed["energy"] = 0
	placed["tag"] = "E0"

func can_attack(m: Dictionary) -> bool:
	return bool(m.get("ready", false)) and int(m.get("energy", 0)) > 0

func _ready() -> void:
	super._ready()
	button("ENERJI TAK", Vector2(70, alt_y(1024)), Vector2(280, 60), func(): attach_energy())

func attach_energy() -> void:
	if _over or _attached or _sel < 0 or _sel >= _board.size():
		return
	_attached = true
	_board[_sel]["energy"] = int(_board[_sel].get("energy", 0)) + 1
	_board[_sel]["tag"] = "E%d" % int(_board[_sel]["energy"])
	_msg = tr("ENERJI takildi")
	_juice.play("stock", 1.0, -5.0)
	_render()

func extra_stat() -> String:
	return "  " + tr("enerji:%s") % tr("hazir" if not _attached else "kullanildi")
