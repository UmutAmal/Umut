extends CcgView
## Canavar Arenası — KONUM: SALDIRI/SAVUNMA. Savunma saldıramaz ama canı yüksek (atk+hp).

var _def_mode := false

const POOL := [
	{"name": "KURIBOH", "cost": 1, "atk": 1, "hp": 3, "icon": "shield", "col": "#2E86C1", "rare": 0},
	{"name": "HARPİ", "cost": 2, "atk": 3, "hp": 2, "icon": "bolt", "col": "#F1C40F", "rare": 0},
	{"name": "ZOMBİ", "cost": 2, "atk": 2, "hp": 4, "icon": "skull", "col": "#7B241C", "rare": 0},
	{"name": "SÖVALYE", "cost": 3, "atk": 4, "hp": 4, "icon": "sword", "col": "#C0392B", "rare": 0},
	{"name": "MAKİNE", "cost": 4, "atk": 4, "hp": 6, "icon": "shield", "col": "#2E86C1", "rare": 1},
	{"name": "BÜYÜCÜ", "cost": 4, "atk": 6, "hp": 3, "icon": "flame", "col": "#E67E22", "rare": 1},
	{"name": "KARA EJDER", "cost": 6, "atk": 7, "hp": 7, "icon": "crown", "col": "#8E44AD", "rare": 1},
	{"name": "OBELİSK", "cost": 7, "atk": 10, "hp": 10, "icon": "star", "col": "#5DADE2", "rare": 2},
]

func game_title() -> String: return "CANAVAR ARENASI"
func pool() -> Array: return POOL

func _ready() -> void:
	super._ready()
	button("KONUM DEGISTIR", Vector2(70, alt_y(1024)), Vector2(280, 60), func(): _toggle())

func _toggle() -> void:
	_def_mode = not _def_mode
	_msg = tr("KONUM: %s") % ("SAVUNMA" if _def_mode else "SALDIRI")
	_render()

func on_summon(c: Dictionary, placed: Dictionary) -> void:
	if _def_mode:
		placed["def"] = true
		placed["hp"] = int(c["hp"]) + int(c["atk"])
		placed["atk"] = 0
		placed["tag"] = "DEF"
	else:
		placed["tag"] = "ATK"

func can_attack(m: Dictionary) -> bool:
	return bool(m.get("ready", false)) and not bool(m.get("def", false))

func extra_stat() -> String:
	return "  " + tr("konum:%s") % tr("DEF" if _def_mode else "ATK")
