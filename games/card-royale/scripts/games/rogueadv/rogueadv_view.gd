extends BattleView
## Kaçak Sefer — deste kurmalı savaş + RELİK. Oyun başı rastgele bir relik seni güçlendirir
## (fazla enerji / güçlü vuruş / başlangıç kalkanı / can). Düşmanı 0'a indir.

const LIBRARY := {
	"strike": {"name": "VURUŞ", "cost": 1, "dmg": 6, "blk": 0, "icon": "sword", "col": "#C0392B", "rare": 0},
	"defend": {"name": "SAVUN", "cost": 1, "dmg": 0, "blk": 5, "icon": "shield", "col": "#2E86C1", "rare": 0},
	"heavy":  {"name": "AĞIR", "cost": 2, "dmg": 10, "blk": 0, "icon": "hammer", "col": "#8E44AD", "rare": 1},
	"cleave": {"name": "YAR", "cost": 1, "dmg": 8, "blk": 0, "icon": "axe", "col": "#CA6F1E", "rare": 1},
}
const RELICS := [
	{"id": "coil", "name": "ENERJİ HALKASI (+1 enerji)"},
	{"id": "fang", "name": "KESKİN DİŞ (+2 vuruş hasarı)"},
	{"id": "shell", "name": "KABUK (+8 başlangıç kalkanı)"},
	{"id": "heart", "name": "YÜREK (+10 can)"},
]

var _draw: Array = []
var _hand: Array = []
var _discard: Array = []
var _hp := 30
var _max_hp := 30
var _energy := 3
var _base_energy := 3
var _dmg_bonus := 0
var _start_block := 0
var _block := 0
var _ehp := 46
var _intent := 10
var _relic := "coil"
var _forced_relic := ""
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _pstat: Label
var _estat: Label

func _ready() -> void:
	_chrome("KAÇAK SEFER")
	battle_bg(Color("#6C3483"), Vector2(0.5, 0.24))
	_rng = Deck.make_rng(0)
	_estat = label(_bar, "", Vector2(0, 150), Vector2(720, 40), 30, Color("#FF8A80"))
	_info = label(_bar, "", Vector2(0, 470), Vector2(720, 40), 24, Color("#FFE07A"))
	_pstat = label(_bar, "", Vector2(0, 700), Vector2(720, 40), 30, Color("#A5D6A7"))
	button("TUR BİTİR", Vector2(230, alt_y(1104)), Vector2(260, 74), func(): end_turn())
	new_game()

var _info: Label
func hand_count() -> int: return _hand.size()
func on_card_tap(i: int) -> void: play_card(i)

## Test/belirli relikle başlat.

func _relic_adi() -> String:
	for r in RELICS:
		if String(r["id"]) == _relic:
			return String(r["name"])
	return _relic.to_upper()
func new_game_relic(id: String) -> void:
	_forced_relic = id
	new_game()

func new_game() -> void:
	_relic = _forced_relic if _forced_relic != "" else RELICS[_rng.randi_range(0, RELICS.size() - 1)]["id"]
	_max_hp = 30; _base_energy = 3; _dmg_bonus = 0; _start_block = 0
	match _relic:
		"coil": _base_energy = 4
		"fang": _dmg_bonus = 2
		"shell": _start_block = 8
		"heart": _max_hp = 40
	_draw = []
	for _i in 5: _draw.append("strike")
	for _i in 4: _draw.append("defend")
	_draw.append("heavy"); _draw.append("cleave")
	Deck.shuffle(_draw, _rng)
	_discard = []; _hand = []
	_hp = _max_hp
	_ehp = 46
	_energy = _base_energy
	_block = _start_block
	_intent = _rng.randi_range(8, 13)
	_over = false
	_draw_hand()
	_relic_banner()
	_render()

func _relic_banner() -> void:
	for r in RELICS:
		if r["id"] == _relic:
			# ARGÜMAN DA ÇEVRİLİR: şablonu çevirip içine ham veri koymak, çevirinin yarısını
			# boşa çıkarır — "RELIC: KABUK (+8 başlangıç kalkanı)" gibi karışık dil üretiyordu.
			_msg = tr("RELİK: %s") % tr(String(r["name"]))

func _draw_hand() -> void:
	for _i in 5:
		if _draw.is_empty():
			_draw = _discard; _discard = []
			Deck.shuffle(_draw, _rng)
		if not _draw.is_empty():
			_hand.append(_draw.pop_back())

func card_dmg(id: String) -> int:
	var d: int = int(LIBRARY[id]["dmg"])
	return d + (_dmg_bonus if d > 0 else 0)

func play_card(i: int) -> bool:
	if _over or i < 0 or i >= _hand.size():
		return false
	var id: String = _hand[i]
	var c: Dictionary = LIBRARY[id]
	if _energy < int(c["cost"]):
		return false
	_energy -= int(c["cost"])
	_ehp -= card_dmg(id)
	_block += int(c["blk"])
	_discard.append(id)
	_hand.remove_at(i)
	_juice.play("place", 1.0, -4.0)
	if _ehp <= 0:
		_ehp = 0
		_over = true
		_msg = tr("DÜŞMAN YENİLDİ!")
		Save.set_value("rogueadv_wins", int(Save.get_value("rogueadv_wins", 0)) + 1)
		celebrate("KAZANDIN!")
	_render()
	return true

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
	_energy = _base_energy
	_intent = _rng.randi_range(8, 13)
	_draw_hand()
	_render()

func _render() -> void:
	clear_cards()
	vtoken(Vector2(276, 200), {"title": "DÜŞMAN", "icon": "skull", "color": "#4A235A",
		"hp": _ehp, "max": 46, "atk": _intent, "sub": "niyet", "threat": true}, 168, 168)
	for i in _hand.size():
		var id: String = _hand[i]
		var c: Dictionary = LIBRARY[id]
		var lines: Array = []
		if card_dmg(id) > 0: lines.append({"icon": "sword", "val": str(card_dmg(id))})
		if int(c["blk"]) > 0: lines.append({"icon": "shield", "val": str(int(c["blk"]))})
		vcard(Vector2(card_x(i, _hand.size()), 800), {"title": c["name"], "icon": c["icon"],
			"cost": int(c["cost"]), "lines": lines, "color": c["col"], "rare": int(c.get("rare", 0)),
			"dim": _energy < int(c["cost"])})
	if _estat:
		# ── RELİK BU SATIRDAN ÇIKARILDI ──────────────────────────────────
		# Eskiden burada `_relic.to_upper()` vardı ve oyuncu "RELİK: COIL"
		# görüyordu — iç kimlik ekrana basılıyordu. Görünen ad (`RELICS`
		# tablosundaki "KABUK (+8 başlangıç kalkanı)") kullanılınca metin
		# 720 px'lik satıra SIĞMADI: "DÜŞMAN" soldan, "(+8" sağdan kırpıldı.
		#
		# Doğru çözüm adı kısaltmak değil, TEKRARI KALDIRMAK: relik zaten
		# `_msg` etiketinde tam adıyla ve ortada duruyor (bkz. `tr("RELİK:
		# %s")`). Aynı bilgiyi iki yere koyup birini kırpmak, bir kusuru
		# ikiye çıkarmaktı.
		_estat.text = tr("DÜŞMAN ♥ %d/46   ·   NİYET ⚔%d") % [_ehp, _intent]
	if _pstat:
		_pstat.text = tr("SEN ♥ %d/%d   🛡 %d   ⚡ %d/%d") % [_hp, _max_hp, _block, _energy, _base_energy]
	if _info:
		_info.text = _msg
