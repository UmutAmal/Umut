extends SceneTree
## Okey per çözümleyici testleri — GERÇEK ELLERLE.
##
## Bu dosya oyunun en kritik kodunu sınar: bir el kazanıyor mu? Yanlış "evet" oyunu
## bozar (oyuncu kazanmadan kazanır), yanlış "hayır" ise oyunu KİLİTLER.

var _ok := 0
var _fail := 0

func _t(c := 0, n := 1, cp := 0) -> OkeyTile:
	return OkeyTile.new(c, n, cp, false)

func _j(cp := 0) -> OkeyTile:
	return OkeyTile.new(0, 0, cp, true)

func _check(name_: String, got: bool, want: bool) -> void:
	if got == want:
		_ok += 1
	else:
		_fail += 1
		print("  ✗ %s — beklenen %s, gelen %s" % [name_, want, got])

func _initialize() -> void:
	# gösterge: sarı 5 → OKEY = sarı 6
	var ind := _t(0, 5)

	# ── okey belirleme ───────────────────────────────────────────────────────
	_check("sarı 6 okeydir", _t(0, 6).is_okey(ind), true)
	_check("sarı 5 okey değildir", _t(0, 5).is_okey(ind), false)
	_check("mavi 6 okey değildir", _t(1, 6).is_okey(ind), false)
	_check("sahte okey, okey taşı DEĞİLDİR", _j().is_okey(ind), false)
	_check("sahte okey joker gibi davranır", _j().is_joker(ind), true)
	_check("okey taşı joker gibi davranır", _t(0, 6).is_joker(ind), true)
	# gösterge 13 → okey 1 (sarma)
	var ind13 := _t(2, 13)
	_check("gösterge 13 iken 1 okeydir", _t(2, 1).is_okey(ind13), true)

	# ── tek per geçerliliği ──────────────────────────────────────────────────
	_check("seri 1-2-3", OkeyMeld.is_valid_meld([_t(1,1), _t(1,2), _t(1,3)], ind), true)
	_check("seri 11-12-13", OkeyMeld.is_valid_meld([_t(1,11), _t(1,12), _t(1,13)], ind), true)
	_check("SARMA 12-13-1 geçerli", OkeyMeld.is_valid_meld([_t(1,12), _t(1,13), _t(1,1)], ind), true)
	_check("13-1-2 GEÇERSİZ", OkeyMeld.is_valid_meld([_t(1,13), _t(1,1), _t(1,2)], ind), false)
	_check("farklı renk seri geçersiz", OkeyMeld.is_valid_meld([_t(1,1), _t(2,2), _t(1,3)], ind), false)
	_check("küme 7-7-7 farklı renk", OkeyMeld.is_valid_meld([_t(0,7), _t(1,7), _t(2,7)], ind), true)
	_check("küme dört renk", OkeyMeld.is_valid_meld([_t(0,7), _t(1,7), _t(2,7), _t(3,7)], ind), true)
	_check("AYNI RENK kümede iki kez geçersiz",
		OkeyMeld.is_valid_meld([_t(0,7), _t(0,7,1), _t(1,7)], ind), false)
	_check("iki taş per değildir", OkeyMeld.is_valid_meld([_t(1,1), _t(1,2)], ind), false)
	_check("jokerle seri 1-★-3", OkeyMeld.is_valid_meld([_t(1,1), _j(), _t(1,3)], ind), true)
	_check("jokerle küme 7-7-★", OkeyMeld.is_valid_meld([_t(0,7), _t(1,7), _j()], ind), true)

	# ── tam el: 14 taş ───────────────────────────────────────────────────────
	# kazanan: (m1-2-3)(m4-5-6)(s7-7-7)(k9-10-11-12) = 3+3+3+4 = 13 … +1 = 14
	var win: Array = [
		_t(1,1), _t(1,2), _t(1,3),
		_t(1,4), _t(1,5), _t(1,6),
		_t(0,7), _t(2,7), _t(3,7),
		_t(2,9), _t(2,10), _t(2,11), _t(2,12), _t(2,13)]
	_check("tam el kazanır (3+3+3+5)", OkeyMeld.can_finish(win, ind), true)

	# kaybeden: son per iki taş kalıyor
	var lose: Array = [
		_t(1,1), _t(1,2), _t(1,3),
		_t(1,5), _t(1,6), _t(1,7),
		_t(0,9), _t(2,9), _t(3,9),
		_t(2,11), _t(2,12), _t(3,4), _t(0,13), _t(1,10)]
	_check("dağınık el kazanmaz", OkeyMeld.can_finish(lose, ind), false)

	# jokerli kazanan: bir eksik taşı sahte okey tamamlar
	var winj: Array = [
		_t(1,1), _t(1,2), _t(1,3),
		_t(1,4), _j(), _t(1,6),
		_t(0,7), _t(2,7), _t(3,7),
		_t(2,9), _t(2,10), _t(2,11), _t(2,12), _t(2,13)]
	_check("jokerli el kazanır", OkeyMeld.can_finish(winj, ind), true)

	# ── 7 çift ───────────────────────────────────────────────────────────────
	var pairs: Array = []
	for i in 7:
		pairs.append(_t(i % 4, i + 1, 0))
		pairs.append(_t(i % 4, i + 1, 1))
	_check("7 çift kazanır", OkeyMeld.can_finish(pairs, ind), true)
	# altı çift + iki tek → kazanmaz (perlerle de bölünemiyor)
	var p6: Array = []
	for i in 6:
		p6.append(_t(i % 4, i + 1, 0))
		p6.append(_t(i % 4, i + 1, 1))
	p6.append(_t(3, 12))
	p6.append(_t(0, 9))
	_check("6 çift + 2 tek kazanmaz", OkeyMeld.can_finish(p6, ind), false)

	# ── taş sayısı ───────────────────────────────────────────────────────────
	_check("13 taş kazanamaz", OkeyMeld.can_finish(win.slice(0, 13), ind), false)
	var deck := OkeyDeck.build()
	_check("takım 106 taş", deck.size() == 106, true)
	var fake := 0
	for t in deck:
		if (t as OkeyTile).is_false_joker:
			fake += 1
	_check("2 sahte okey", fake == 2, true)

	print("\n[okey/per] %d geçti · %d kaldı" % [_ok, _fail])
	quit(1 if _fail > 0 else 0)
