extends SceneTree
## 101 OKEY KURAL TESTLERİ — açılma barajı, işleme, ceza, eleme.

var _ok := 0
var _fail := 0

func _t(c := 0, n := 1, cp := 0) -> OkeyTile:
	return OkeyTile.new(c, n, cp, false)

func _j(cp := 0) -> OkeyTile:
	return OkeyTile.new(0, 0, cp, true)

func _c(name_: String, got, want) -> void:
	if got == want:
		_ok += 1
	else:
		_fail += 1
		print("  ✗ %s — beklenen %s, gelen %s" % [name_, want, got])

func _initialize() -> void:
	var g := OkeyGame.new()
	g.setup(1234, OkeyGame.Variant.OKEY_101, 0)
	g.indicator = _t(0, 5)                     # okey = sarı 6

	# ── per puanı ────────────────────────────────────────────────────────────
	_c("küme 11-11-11 = 33", g.meld_value([_t(0,11), _t(1,11), _t(2,11)]), 33)
	_c("seri 10-11-12 = 33", g.meld_value([_t(1,10), _t(1,11), _t(1,12)]), 33)
	# jokerli küme: joker aynı sayıyı alır
	_c("küme 12-12-★ = 36", g.meld_value([_t(0,12), _t(1,12), _j()]), 36)
	# jokerli seri: joker boşluğun değerini alır (10-★-12 → ★=11)
	_c("seri 10-★-12 = 33", g.meld_value([_t(1,10), _j(), _t(1,12)]), 33)

	# ── açılma barajı ────────────────────────────────────────────────────────
	# 101 ALTINDA açılma REDDEDİLMELİ
	var low: Array = [[_t(1,1), _t(1,2), _t(1,3)]]      # 6 puan
	g.hands[0] = low[0].duplicate()
	g.turn = 0
	g.phase = OkeyGame.Phase.DISCARD
	_c("baraj altı açılma reddedilir", g.open_melds(0, low), false)
	_c("reddedilince açılmamış sayılır", g.opened[0], false)
	_c("reddedilince taşlar elde kalır", g.hands[0].size(), 3)

	# 101 ÜSTÜ açılma KABUL
	var hi: Array = [
		[_t(0,11), _t(1,11), _t(2,11)],                 # 33
		[_t(1,10), _t(1,11), _t(1,12), _t(1,13)],       # 46
		[_t(2,9), _t(3,9), _t(0,9)]]                    # 27  → 106
	var hand: Array = []
	for grp in hi:
		hand.append_array(grp)
	g.hands[0] = hand.duplicate()
	_c("baraj üstü açılma kabul", g.open_melds(0, hi), true)
	_c("açıldı işaretlendi", g.opened[0], true)
	_c("taşlar elden düştü", g.hands[0].size(), 0)
	_c("masada 3 per", (g.melds[0] as Array).size(), 3)

	# ── işleme ───────────────────────────────────────────────────────────────
	# açılmamış oyuncu işleyemez
	g.hands[1] = [_t(1,9)]
	g.turn = 1
	g.phase = OkeyGame.Phase.DISCARD
	_c("açılmamış oyuncu işleyemez", g.add_to_meld(1, 0, 0, 0), false)
	# açılmış oyuncu KENDİ perine ekler: sarı 10-11-12-13 serisine sarı 9
	g.turn = 0
	g.hands[0] = [_t(1,9)]
	_c("açılmış oyuncu işler", g.add_to_meld(0, 0, 1, 0), true)
	_c("per 5 taş oldu", (g.melds[0][1] as Array).size(), 5)
	# geçersiz ekleme reddedilir
	g.hands[0] = [_t(3,2)]
	g.phase = OkeyGame.Phase.DISCARD
	g.turn = 0
	_c("geçersiz ekleme reddedilir", g.add_to_meld(0, 0, 0, 0), false)

	# ── ceza puanlama ────────────────────────────────────────────────────────
	var g2 := OkeyGame.new()
	g2.setup(99, OkeyGame.Variant.OKEY_101, 0)
	g2.indicator = _t(0, 5)
	g2.winner = 0
	g2.opened = [true, true, false, true]
	g2.hands[1] = [_t(1,7), _t(2,3)]           # 10 ceza
	g2.hands[2] = [_t(1,7)]                    # açılmamış → 101 ceza
	g2.hands[3] = [_j()]                       # joker → 25 ceza
	g2.scores = [0, 0, 0, 0]
	g2._score()
	# ARAŞTIRMAYLA DÜZELTİLDİ: 101'de kazanan ceza almamakla kalmaz, puanından
	# 101 DÜŞÜLÜR — amaç puanı düşük tutmaktır.
	_c("kazananın puanı 101 düşer", g2.scores[0], -101)
	_c("açık oyuncu taş değeri kadar ceza", g2.scores[1], 10)
	_c("açılmamış oyuncu sabit 202 ceza", g2.scores[2], 202)
	_c("elde kalan joker 25 ceza", g2.scores[3], 25)

	# ── ÇİFTTEN AÇMA (araştırmayla eklendi — bu yol hiç yoktu) ──────────────
	var g3 := OkeyGame.new()
	g3.setup(7, OkeyGame.Variant.OKEY_101, 0)
	g3.indicator = _t(0, 5)
	g3.turn = 0
	g3.phase = OkeyGame.Phase.DISCARD
	var four: Array = []
	var hand3: Array = []
	for i in 4:
		var pr: Array = [_t(i % 4, i + 2, 0), _t(i % 4, i + 2, 1)]
		four.append(pr)
		hand3.append_array(pr)
	g3.hands[0] = hand3.duplicate()
	_c("4 çiftle açılamaz (en az 5)", g3.open_pairs(0, four), false)
	var five: Array = four.duplicate()
	var extra: Array = [_t(2, 9, 0), _t(2, 9, 1)]
	five.append(extra)
	hand3.append_array(extra)
	g3.hands[0] = hand3.duplicate()
	_c("5 çiftle açılır", g3.open_pairs(0, five), true)
	_c("açılış türü çift", String(g3.open_kind[0]), "cift")
	_c("çift açan taşları düştü", g3.hands[0].size(), 0)
	# joker çifti tamamlar
	var g4 := OkeyGame.new()
	g4.setup(8, OkeyGame.Variant.OKEY_101, 0)
	g4.indicator = _t(0, 5)
	g4.turn = 0
	g4.phase = OkeyGame.Phase.DISCARD
	var withJ: Array = []
	var h4: Array = []
	for i in 4:
		var pr2: Array = [_t(i % 4, i + 2, 0), _t(i % 4, i + 2, 1)]
		withJ.append(pr2)
		h4.append_array(pr2)
	var jp: Array = [_t(3, 11), _j()]
	withJ.append(jp)
	h4.append_array(jp)
	g4.hands[0] = h4.duplicate()
	_c("joker çifti tamamlar", g4.open_pairs(0, withJ), true)
	# çiftten açan İKİ KAT ceza alır
	var g5 := OkeyGame.new()
	g5.setup(9, OkeyGame.Variant.OKEY_101, 0)
	g5.indicator = _t(0, 5)
	g5.winner = 1
	g5.opened = [true, true, true, true]
	g5.open_kind = ["cift", "seri", "seri", "seri"]
	g5.hands[0] = [_t(1, 7), _t(2, 3)]      # 10 → çift açan için 20
	g5.hands[2] = [_t(1, 7), _t(2, 3)]      # 10 → seri açan için 10
	g5.hands[3] = []
	g5.scores = [0, 0, 0, 0]
	g5._score()
	_c("çift açan iki kat ceza", g5.scores[0], 20)
	_c("seri açan normal ceza", g5.scores[2], 10)

	# ── eleme ────────────────────────────────────────────────────────────────
	g2.scores = [0, 160, 151, 20]
	_c("eleme sınırına ulaşanlar", g2.eliminated().size(), 2)
	_c("üç kişi elenmeden maç bitmez", g2.match_over(), false)

	print("\n[okey/101] %d geçti · %d kaldı" % [_ok, _fail])
	quit(1 if _fail > 0 else 0)
