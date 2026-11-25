extends SceneTree
## OYNAMA TESTİ — 56 oyunun HEPSİNİ gerçek girdiyle oynar ve "canlılık" doğrular.
##
## NEDEN VAR: mantık testleri oyun metotlarını (end_turn/new_game) DOĞRUDAN çağırıyor,
## butona basmıyor, karta dokunmuyor. 2026-07-27'de bu boşluk yüzünden 27 oyunun tüm
## butonlarının ölü olduğu (CardGameBase.button() geri-aramayı bağlamıyordu) ancak elle
## oynayınca fark edildi. Bu araç o boşluğu kalıcı olarak kapatır.
##
## NE YAPAR: her sahne için (a) durum parmak izi alır, (b) aileye uygun GERÇEK etkileşimler
## uygular (buton tıklaması + kart dokunuşu), (c) parmak izinin DEĞİŞTİĞİNİ doğrular.
## Hiçbir etkileşimin durumu değiştirmediği oyun = ÖLÜ oyun (fail).
##
## Çalıştır: godot --headless --path . -s res://tests/playtest_all.gd
## Tek oyun:  PT_ONLY=GoktasiSeferi godot --headless --path . -s res://tests/playtest_all.gd

const SCENES := [
	"Klondike", "FreeCell", "Spider", "Pyramid", "TriPeaks", "Golf", "Yukon",
	"FortyThieves", "Canfield", "Scorpion",
	"AsYukari", "KusatilmisKale", "GuzelLucie",
	"Memory", "Pairs", "Match3", "TripleMatch", "Bosluklar",
	"Hearts", "Spades", "Euchre", "Pisti", "Batak", "King",
	"Yaniv", "Casino", "GinRummy", "Rummy500",
	"Budala", "Scopa", "Krible", "Kanasta",
	"KuleTirmanisi", "CantaZindani", "GolgeHirsizi", "GoktasiSeferi", "RogueAdv", "IndiesLies", "Pirates",
	"Ccg", "SiraDuellosu", "CanavarArenasi", "DiyarBuyuculeri", "EnerjiUstalari",
	"GizemYolu", "DungeonCards", "Guardians",
	"Blackjack", "VideoPoker", "Holdem", "Baccarat", "War",
	"CrazyEights", "RenkKacisi", "SiraYigini", "OnAsama",
]

var _i := 0
var _f := 0
var _node: Node
var _phase := 0
var _before := ""
var _results: Array = []
var _only := ""

## TASARIMI GEREĞİ buton-öncelikli oyunlar: kart dokunuşundan önce bir düğme gerekir
## (Blackjack/VideoPoker DAĞIT, Baccarat bahis, Holdem CALL, War OYNA). Bunlarda
## "yalnız buton" bir HATA DEĞİL — uyarı listesinden çıkarılır ki uyarılar anlam taşısın.
const BUTTON_FIRST := ["Blackjack", "VideoPoker", "Holdem", "Baccarat", "War"]

func _initialize() -> void:
	_wipe_save()
	_only = OS.get_environment("PT_ONLY")

func _process(_dt: float) -> bool:
	_f += 1
	if _f % 2 != 0:
		return false
	match _phase:
		0: return _load_next()
		1: return _settle()
		2: return _interact()
		3: return _judge()
	return false

# ---- 0: sıradaki sahneyi yükle ----
func _load_next() -> bool:
	if _node:
		_node.free()
		_node = null
	while _i < SCENES.size() and _only != "" and SCENES[_i] != _only:
		_i += 1
	if _i >= SCENES.size():
		return _finish()
	var path := "res://scenes/%s.tscn" % SCENES[_i]
	if not ResourceLoader.exists(path):
		_results.append([SCENES[_i], false, "sahne yok"])
		_i += 1
		return false
	_node = load(path).instantiate()
	root.add_child(_node)
	_phase = 1
	return false

# ---- 1: dağıtım/animasyon bitsin (girdiyi bloke ederler) ----
func _settle() -> bool:
	# Solitaire dağıtım animasyonu -s bağlamında zamanlayıcıyla bitmiyor → animasyonsuz dağıt.
	if _node.get("_dealing") == true and _node.has_method("new_game"):
		_node.call("new_game", 7, false)
	_before = _fingerprint(_node)
	_phase = 2
	return false

# ---- 2: aileye uygun GERÇEK etkileşimler ----
var _tap_changed := false
var _btn_changed := false

func _interact() -> bool:
	# ÖNCE kart dokunuşu: asıl oynanış budur. (Butonlar önce basılırsa YENİ yeniden-dağıtım
	# animasyonunu başlatıp sonraki tüm dokunuşları bloke ediyordu.)
	_tap_cards(_node)
	var mid := _fingerprint(_node)
	var tap1 := mid != _before
	_click_buttons(_node)
	var after_btn := _fingerprint(_node)
	_btn_changed = after_btn != mid
	# İKİNCİ DOKUNUŞ TURU: birçok oyunda önce kart ÇEKMEK gerekir (GinRummy, Rummy500,
	# SiraYigini, OnAsama) ya da DAĞIT'a basmak (Blackjack, VideoPoker) — ilk dokunuşun
	# reddedilmesi DOĞRU davranıştır. Butonlardan sonra kartlar oynanabiliyor mu, o ölçülür.
	_tap_cards(_node)
	var tap2 := _fingerprint(_node) != after_btn
	_tap_changed = tap1 or tap2
	_phase = 3
	return false

## _bar içindeki her etkin butona GERÇEK tıklama gönderir ("MENÜ" hariç — sahne değiştirir).
func _click_buttons(n: Node) -> void:
	var btns: Array = []
	_collect_buttons(n, btns)
	for b in btns:
		if b.disabled or String(b.text).contains("MENÜ") or String(b.text) == "⚙":
			continue
		b.emit_signal("pressed")

func _collect_buttons(n: Node, out: Array) -> void:
	if n is Button:
		out.append(n)
	for c in n.get_children():
		_collect_buttons(c, out)

## Aileye göre kart dokunuşları — konumlar TAHMİN EDİLMEZ, üretim API'sinden okunur.
## UYGULANABİLİR TÜM stratejiler denenir (erken return YOK): bir oyun birden fazla desene
## uyabilir ve tek dala kilitlemek "yalnız buton" yanlış-pozitifleri üretiyordu.
func _tap_cards(v: Node) -> void:
	# A) SolitaireView: her yığının üst kartı
	if v.has_method("pile") and v.get("_order") != null:
		var order: Array = v.get("_order")
		var cw: float = float(v.get("CW"))
		var ch: float = float(v.get("CH"))
		for id in order:
			var p = v.call("pile", id)
			if p == null or p.is_empty():
				continue
			var pos: Vector2 = v.call("_card_pos", id, p.size() - 1)
			_send(v, pos + Vector2(cw * 0.5, ch * 0.35))
	# B) BattleView: hand_count + card_x + hand_y
	if v.has_method("hand_count") and v.has_method("card_x"):
		var n: int = int(v.call("hand_count"))
		var hy: float = float(v.call("hand_y")) if v.has_method("hand_y") else 800.0
		for i in n:
			_send(v, Vector2(float(v.call("card_x", i, n)) + 60.0, hy + 60.0))
	# C) TrickGame: YASAL kart (takip kuralı). AI ritimli olduğu için sırayı senkron ilerlet.
	if v.has_method("legal_moves") and v.has_method("_hand_x") and v.get("_hands") is Array:
		var guard := 0
		while int(v.get("_turn")) != 0 and guard < 8 and v.has_method("_ai_play_one"):
			v.call("_ai_play_one")
			guard += 1
		var th: Array = (v.get("_hands") as Array)[0]
		var legal: Array = v.call("legal_moves", 0)
		if not legal.is_empty():
			var idx: int = th.find(legal[0])
			if idx >= 0:
				_send(v, Vector2(float(v.call("_hand_x", idx, th.size())) + 46.0, 800.0))
	# D) CcgView: elden minion çağır
	if v.has_method("summon") and v.has_method("mx"):
		var ch2: Array = v.get("_hand")
		for i in ch2.size():
			_send(v, Vector2(float(v.call("card_x", i, ch2.size(), 108.0)) + 54.0, 840.0))
	# E) KENDİ _hand_x'i olanlar (pisti, crazyeights, ginrummy, unolike, skipbo, phase10…):
	#    vuruş dikdörtgeninin y'si oyundan oyuna değişiyor (760/780/800) → birkaç y denenir.
	if v.has_method("_hand_x") and v.get("_hand") is Array:
		var hand: Array = v.get("_hand")
		for i in hand.size():
			# imza oyundan oyuna değişiyor: _hand_x(i) ya da _hand_x(i, n)
			var x := 0.0
			if _arity(v, "_hand_x") <= 1:
				x = float(v.call("_hand_x", i))
			else:
				x = float(v.call("_hand_x", i, hand.size()))
			for y in [800.0, 820.0, 840.0]:
				_send(v, Vector2(x + 46.0, y))
	# F) CantaZindani: oda kartları
	if v.has_method("_room_x"):
		for i in 4:
			_send(v, Vector2(float(v.call("_room_x", i)) + 46.0, 420.0))
	# H) KENDİ `_card_x`'i olanlar (spire, games/ccg, rummy500, phase10…): el kartları.
	#    Vuruş dikdörtgeninin y'si oyundan oyuna değişiyor (760/780/800/840) → hepsi denenir.
	if v.has_method("_card_x") and v.get("_hand") is Array:
		var hnd: Array = v.get("_hand")
		var ar := _arity(v, "_card_x")
		for i in hnd.size():
			var x := 0.0
			if ar <= 2:
				x = float(v.call("_card_x", i, hnd.size()))
			else:
				x = float(v.call("_card_x", i, hnd.size(), 108.0))
			for y in [790.0, 830.0, 870.0, 750.0]:
				_send(v, Vector2(x + 50.0, y))

	# I) `_hand_pos(i)` kullananlar (phase10)
	if v.has_method("_hand_pos") and v.get("_hand") is Array:
		var hp: Array = v.get("_hand")
		for i in hp.size():
			var pos: Vector2 = v.call("_hand_pos", i)
			_send(v, pos + Vector2(50.0, 60.0))

	# J) TÜRKÇE ALANLI YENİ OYUNLAR (`_el` + `_el_x`): budala, scopa, krible,
	#    kanasta. Bu strateji olmadan dördü de "ölü" ya da "yalnız buton"
	#    görünüyordu — oyunlar çalışıyordu, ARAÇ ellerini bulamıyordu.
	#    Ölçüm aracının kör noktası, oyunun kusuru gibi raporlanır; bu satırlar
	#    o körlüğü kapatıyor. Vuruş y'si oyundan oyuna değişiyor (776-800).
	if v.has_method("_el_x") and v.get("_el") is Array:
		var el: Array = v.get("_el")
		for i in el.size():
			var ex: float = float(v.call("_el_x", i, el.size()))
			for y in [800.0, 792.0, 776.0, 830.0]:
				_send(v, Vector2(ex + 40.0, y + 50.0))

	# G) Memory/Match3 gibi doğrudan tap(i) API'si olanlar
	if v.has_method("tap") and not v.has_method("pile"):
		for i in 4:
			v.call("tap", i)

## Bir metodun argüman sayısı (imzalar oyundan oyuna değişiyor).
func _arity(v: Node, m: String) -> int:
	for d in v.get_method_list():
		if String(d["name"]) == m:
			return (d["args"] as Array).size()
	return 2

## Dokunuşu oyunun kullandığı girdi kancasına gönderir (_input ya da _unhandled_input).
func _send(v: Node, p: Vector2) -> void:
	var d := InputEventMouseButton.new()
	d.button_index = MOUSE_BUTTON_LEFT
	d.pressed = true
	d.position = p
	if v.has_method("_input"):
		v.call("_input", d)
	if v.has_method("_unhandled_input"):
		v.call("_unhandled_input", d)
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT
	u.pressed = false
	u.position = p
	if v.has_method("_input"):
		v.call("_input", u)

# ---- 3: durum değişti mi ----
func _judge() -> bool:
	var changed := _tap_changed or _btn_changed
	var why := ""
	if not changed:
		why = "ne dokunuş ne buton durumu değiştirdi"
	elif not _tap_changed:
		why = "yalnız buton çalıştı (kart dokunuşu etkisiz)"
	_results.append([SCENES[_i], changed, why, _tap_changed, _btn_changed])
	_i += 1
	_phase = 0
	if _only != "":
		return _finish()
	return false

## EVRENSEL parmak izi: sabit anahtar listesi yerine oyunun TÜM script değişkenlerini tarar.
## (Sabit liste kördü: War'ın `_p1/_p2`'si, Match3'ün ızgarası listede olmadığı için bu
## oyunlar oynanıyor olsa bile "değişmedi" görünüyordu.)
func _fingerprint(v: Node) -> String:
	var parts: Array = []
	for pd in v.get_property_list():
		if not (int(pd["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var nm := String(pd["name"])
		var val = v.get(nm)
		match typeof(val):
			TYPE_INT, TYPE_FLOAT, TYPE_BOOL, TYPE_STRING:
				parts.append("%s=%s" % [nm, str(val)])
			TYPE_ARRAY:
				parts.append("%s#%d" % [nm, (val as Array).size()])
				for e in (val as Array):
					if e is PlayingCard:
						parts.append((e as PlayingCard).id())
					elif e is Dictionary:
						var d := e as Dictionary
						parts.append(str(d.get("name", "")) + str(d.get("hp", "")) + str(d.get("tier", "")))
					elif typeof(e) == TYPE_INT or typeof(e) == TYPE_STRING:
						parts.append(str(e))
			TYPE_DICTIONARY:
				parts.append("%s{%d}" % [nm, (val as Dictionary).size()])
	# solitaire yığınları: boyut + üst kart kimliği (Pile nesneleri script değişkeni taramasında
	# görünmez, ayrıca eklenir)
	if v.get("_order") != null and v.has_method("pile"):
		for id in (v.get("_order") as Array):
			var pl = v.call("pile", id)
			if pl != null:
				var top := ""
				if not pl.is_empty():
					var c = pl.at(pl.size() - 1)
					top = "%s%s" % [c.id(), "u" if c.face_up else "d"]
				parts.append("%s:%d:%s" % [id, pl.size(), top])
	return "|".join(PackedStringArray(parts))

func _finish() -> bool:
	var ok := 0
	var bad: Array = []
	for r in _results:
		if bool(r[1]):
			ok += 1
		else:
			bad.append("%s (%s)" % [r[0], r[2]])
	print("[playtest] oyun=%d canlı=%d ÖLÜ=%d -> %s" % [
		_results.size(), ok, bad.size(), ("PASS" if bad.is_empty() else "FAIL")])
	for b in bad:
		print("   ÖLÜ: %s" % b)
	for r in _results:
		if bool(r[1]) and not bool(r[3]) and not BUTTON_FIRST.has(String(r[0])):
			print("   UYARI (yalnız buton): %s" % r[0])
	quit(0 if bad.is_empty() else 1)
	return true

## TESTİ İDEMPOTENT YAP — kendi ön koşulunu kur.
## NEDEN: kayıt kalıcı olduğu için testler ardışık koşularda BİRİKEN durumla karşılaşıyordu.
## Ölçüldü (bibo-market/smoke_boot, aynı sanal-kutuda 6 koşu):
##   coins=135 → 300 → 495 → 820(FAIL) → 1075 → çöküş
## Yani test ilk üç koşuda yeşil, dördüncüde kırmızı. Bir test kendi ön koşulunu
## kurmuyorsa verdiği yeşil bilgi taşımaz.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
