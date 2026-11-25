class_name CcgView
extends BattleView
## CCG battler ortak tabanı (Hearthstone-tarzı çekirdek). Mana harca → minion çağır;
## minionlar rakip minionlara ya da (board boşsa) kahramana saldırır; kahraman 30→0.
## Varyantlar hook'larla ayrışır: mana kazanımı, çağırma/saldırı kısıtı, ek kart türü.

const MASTERY := preload("res://scripts/systems/mastery.gd")
const MW := 108.0
const MH := 132.0

var _php := 30
var _ehp := 30
var _mana := 1
var _max_mana := 1
var _hand: Array = []       # {name,cost,atk,hp,...}
var _board: Array = []      # {name,atk,hp,ready,...}
var _eboard: Array = []
var _sel := -1
var _over := false
var _msg := ""
var _rng: RandomNumberGenerator
var _pstat: Label
var _estat: Label
var _ehint: Label
var _info: Label

# ---- varyant hook'ları ----
func game_title() -> String: return "CCG"
func pool() -> Array: return []
func start_mana() -> int: return 1
func gain_mana() -> void:        # tur başı mana artışı (varsayılan +1, tavan 10)
	_max_mana = mini(_max_mana + 1, 10)
	_mana = _max_mana
func can_summon(_c: Dictionary) -> bool: return true
func can_attack(m: Dictionary) -> bool: return bool(m.get("ready", false))
func on_summon(_c: Dictionary, _placed: Dictionary) -> void: pass
func extra_stat() -> String: return ""

func _ready() -> void:
	_chrome(game_title())
	battle_bg(Color("#2C3E50"), Vector2(0.5, 0.4))
	_rng = Deck.make_rng(0)
	# ── HP BİR SATIR, İPUCU AYRI SATIR ──────────────────────────────────────
	#
	# BULUNAN KUSUR: tek etiket hem "RAKİP ♥ 30" hem de "(minion seç → hedef;
	# board boşsa üstte kahraman)" ipucunu taşıyordu — 720 birim genişlikte,
	# 30 punto. Metin kutuya sığmıyor, iki yandan da EKRAN DIŞINA taşıyordu
	# (kareye bakılınca görüldü: "RAKİP" solda, cümlenin sonu sağda kesik).
	#
	# İki iş tek etikete yüklenmişti: DURUM (sürekli değişen sayı) ve ÖĞRETİ
	# (sabit açıklama). Ayrılınca ikisi de doğru boyutta okunuyor; ipucu
	# küçültülüp altına alındı ve satır kaydırma açıldı, böylece uzun çeviriler
	# (Almanca) de taşmaz.
	_estat = label(_bar, "", Vector2(0, 108), Vector2(720, 40), 30, Color("#FF8A80"))
	_ehint = label(_bar, "", Vector2(30, 146), Vector2(660, 46), 17, Color(1, 1, 1, 0.6))
	_ehint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info = label(_bar, "", Vector2(0, 430), Vector2(720, 40), 26, Color("#FFE07A"))
	_pstat = label(_bar, "", Vector2(0, 686), Vector2(720, 40), 30, Color("#A5D6A7"))
	button("TUR BİTİR", Vector2(230, alt_y(1104)), Vector2(260, 74), func(): end_turn())
	new_game()

func _rand_card() -> Dictionary:
	var p := pool()
	return (p[_rng.randi_range(0, p.size() - 1)] as Dictionary).duplicate()

func new_game() -> void:
	_php = 30; _ehp = 30
	_max_mana = start_mana(); _mana = _max_mana
	_hand = []
	for _i in 4:
		_hand.append(_rand_card())
	_board = []; _eboard = []
	_sel = -1; _over = false
	_msg = tr("MANA %d — MİNYON OYNA") % _mana
	on_new_game()
	_render()

func on_new_game() -> void: pass

func summon(i: int) -> bool:
	if _over or i < 0 or i >= _hand.size():
		return false
	var c: Dictionary = _hand[i]
	if _mana < int(c["cost"]) or _board.size() >= 6 or not can_summon(c):
		return false
	_mana -= int(c["cost"])
	var placed := {"name": c["name"], "atk": int(c["atk"]), "hp": int(c["hp"]), "ready": false,
		"icon": c.get("icon", "sword"), "col": c.get("col", "#1E5631")}
	on_summon(c, placed)
	placed["max"] = int(placed["hp"])
	_board.append(placed)
	_hand.remove_at(i)
	_juice.play("place", 1.0, -4.0)
	_render()
	return true

func attack_hero(a: int) -> bool:
	if _over or a < 0 or a >= _board.size() or not can_attack(_board[a]):
		return false
	if not _eboard.is_empty():
		return false
	var dmg := int(_board[a]["atk"])
	_ehp -= dmg
	_board[a]["ready"] = false
	_juice.play("place", 1.2, -3.0)
	# yüz hasarı juice — rakip kahraman üst-orta (token değil, elle tetiklenir)
	var big := dmg >= 6
	hit_spark(Vector2(360, 138), Color("#FF6A54"), big)
	pop_number(Vector2(360, 120), "-%d" % dmg, Color("#FF6E5A"), big)
	shake(9.0 if big else 4.0)
	if _ehp <= 0:
		_ehp = 0
		_finish(true)
	_render()
	return true

func attack_minion(a: int, t: int) -> bool:
	if _over or a < 0 or a >= _board.size() or not can_attack(_board[a]):
		return false
	if t < 0 or t >= _eboard.size():
		return false
	_eboard[t]["hp"] = int(_eboard[t]["hp"]) - int(_board[a]["atk"])
	_board[a]["hp"] = int(_board[a]["hp"]) - int(_eboard[t]["atk"])
	_board[a]["ready"] = false
	_juice.play("place", 1.1, -4.0)
	_cleanup()
	_render()
	return true

func _cleanup() -> void:
	var nb: Array = []
	for m in _board:
		if int(m["hp"]) > 0: nb.append(m)
	_board = nb
	var ne: Array = []
	for m in _eboard:
		if int(m["hp"]) > 0: ne.append(m)
	_eboard = ne

func end_turn() -> void:
	if _over:
		return
	# rakip: mana ile çağır + saldır
	var php0 := _php
	var emana: int = mini(_max_mana, 10)
	var tries := 0
	while tries < 6:
		tries += 1
		var p := pool()
		var c: Dictionary = p[_rng.randi_range(0, p.size() - 1)]
		if int(c["cost"]) <= emana and _eboard.size() < 6:
			emana -= int(c["cost"])
			_eboard.append({"name": c["name"], "atk": int(c["atk"]), "hp": int(c["hp"]), "max": int(c["hp"]),
				"ready": true, "icon": c.get("icon", "skull"), "col": "#5B2C2C"})
		else:
			break
	for em in _eboard:
		if not bool(em.get("ready", false)):
			continue
		# HEDEF YALNIZ CANLI MİNYONLAR. Eskiden `_cleanup()` döngünün SONUNDA çalıştığı için
		# bir saldırıda ölen minyon tahtada kalıyor, sonraki düşman ona vurabiliyor ve ÖLÜ
		# minyon hem blok yapıp hem TAM HASARLA KARŞILIK VERİYORDU.
		var alive: Array = []
		for m in _board:
			if int(m["hp"]) > 0:
				alive.append(m)
		if not alive.is_empty():
			var t: Dictionary = alive[_rng.randi_range(0, alive.size() - 1)]
			t["hp"] = int(t["hp"]) - int(em["atk"])
			em["hp"] = int(em["hp"]) - int(t["atk"])
		else:
			_php -= int(em["atk"])       # tahta gerçekten boşsa yüze vurur
		em["ready"] = false
	_cleanup()
	# oyuncu yüz hasarı juice — alt-orta (kendi kahramanın)
	if _php < php0:
		var pd := php0 - _php
		hit_spark(Vector2(360, 700), Color("#FF6A54"), pd >= 6)
		pop_number(Vector2(360, 682), "-%d" % pd, Color("#FF6E5A"), pd >= 6)
		shake(9.0 if pd >= 6 else 4.0)
	if _php <= 0:
		_php = 0
		_finish(false)
		return
	# yeni tur
	for m in _board:
		m["ready"] = true
	gain_mana()
	if _hand.size() < 8:
		_hand.append(_rand_card())
	on_turn_start()
	_sel = -1
	_msg = tr("MANA %d/%d") % [_mana, _max_mana]
	_render()

func on_turn_start() -> void: pass

func _finish(won: bool) -> void:
	_over = true
	if won:
		_msg = tr("RAKİP KAHRAMAN DÜŞTÜ!")
		# ANAHTAR HUB'IN OKUDUĞUYLA AYNI OLMALI: `game_title().to_lower()`
		# "mana arenasi" veriyordu (boşluklu), hub "manaarenasi" okuyor.
		# Beş CCG oyununun ustalık satırı bu yüzden hiç görünmedi.
		var _ak: String = MASTERY.anahtar(game_title()) + "_wins"
		Save.set_value(_ak, int(Save.get_value(_ak, 0)) + 1)
		celebrate("KAZANDIN!")
	else:
		_msg = tr("KAHRAMANIN DÜŞTÜ")
		banner("YENİLDİN", Color("#F2A6A6"))
	_render()   # HUD yenilenmeliydi: end_turn() _finish()'ten sonra return ettiği için
	            # can/durum yazısı ölüm öncesi değerlerde donuyordu.

# ---- girdi: kendi board'undaki minion seç → hedef (rakip minion / boşsa kahraman) ----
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
	# el (çağır)
	for i in range(_hand.size() - 1, -1, -1):
		if Rect2(Vector2(card_x(i, _hand.size(), MW), 780), Vector2(MW, MH)).has_point(p):
			summon(i)
			return
	# kendi board (saldıran seç)
	for i in _board.size():
		if Rect2(Vector2(mx(i, _board.size()), 560), Vector2(MW, MH)).has_point(p):
			_sel = i
			_render()
			return
	# rakip board (hedef)
	if _sel >= 0:
		for t in _eboard.size():
			if Rect2(Vector2(mx(t, _eboard.size()), 250), Vector2(MW, MH)).has_point(p):
				attack_minion(_sel, t)
				_sel = -1
				return
		# rakip kahraman (üst şerit)
		if p.y < 200:
			attack_hero(_sel)
			_sel = -1

func mx(i: int, n: int) -> float:
	return card_x(i, n, MW)

func _minion(m: Dictionary, pos: Vector2, mine: bool, sel := false) -> void:
	var ready: bool = mine and bool(m.get("ready", false)) and can_attack(m)
	vtoken(pos, {"title": String(m["name"]), "icon": String(m.get("icon", "sword")),
		"color": "#1E5631" if mine else "#5B2C2C", "hp": int(m["hp"]), "max": int(m.get("max", m["hp"])),
		"atk": int(m["atk"]), "sub": String(m.get("tag", "")), "sel": sel or ready}, MW, MH)

func _render() -> void:
	clear_cards()
	for i in _eboard.size():
		_minion(_eboard[i], Vector2(mx(i, _eboard.size()), 250), false)
	for i in _board.size():
		_minion(_board[i], Vector2(mx(i, _board.size()), 560), true, i == _sel)
	for i in _hand.size():
		_minion_hand(_hand[i], Vector2(card_x(i, _hand.size(), MW), 780))
	if _estat:
		_estat.text = tr("RAKİP ♥ %d") % _ehp
	if _ehint:
		_ehint.text = tr("minyon seç → hedef; alan boşsa üstte kahraman")
	if _pstat:
		# "SEN" HAM TÜRKÇEYDİ — karşısındaki "RAKİP ♥ %d" satırı tr()'liydi.
		# Anahtar loc.gd'de zaten var ("SEN" -> YOU / DU / TÚ / TOI).
		_pstat.text = tr("SEN") + " ♥ %d   💧 %d/%d%s" % [_php, _mana, _max_mana, extra_stat()]
	if _info:
		_info.text = _msg

func _minion_hand(c: Dictionary, pos: Vector2) -> void:
	var afford: bool = _mana >= int(c["cost"]) and can_summon(c)
	vcard(pos, {"title": String(c["name"]), "icon": String(c.get("icon", "sword")),
		"cost": int(c["cost"]), "lines": [{"icon": "sword", "val": str(int(c["atk"]))},
		{"icon": "potion", "val": str(int(c["hp"]))}], "color": String(c.get("col", "#2C3E50")),
		"rare": int(c.get("rare", 0)), "dim": not afford}, MW, MH)
