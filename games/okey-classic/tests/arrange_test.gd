extends SceneTree
## OTOMATİK DİZME TESTİ — dizme eli BOZMAMALI ve gerçekten gruplamalı.
##
## İki tehlike var: (1) dizme taş kaybedebilir/çoğaltabilir — o zaman oyun çöker,
## (2) dizme hiçbir şey değiştirmeyebilir — o zaman düğme yalan söyler.
## Test ikisini de ölçer.

var _ok := 0
var _fail := 0

func _c(n: String, got, want) -> void:
	if got == want:
		_ok += 1
	else:
		_fail += 1
		print("  ✗ %s — beklenen %s, gelen %s" % [n, want, got])

func _initialize() -> void:
	var iyilesme := 0
	var denendi := 0
	for s in range(1, 41):
		var g := OkeyGame.new()
		g.setup(s * 313, OkeyGame.Variant.NORMAL, 0)
		var before: Array = (g.hands[0] as Array).duplicate()
		# main.gd'deki dizme mantığının çekirdeği: tam perler öne
		var hand: Array = before.duplicate()
		var out: Array = []
		var changed := true
		while changed:
			changed = false
			for i in hand.size():
				for j in range(i + 1, hand.size()):
					for k in range(j + 1, hand.size()):
						var gr: Array = [hand[i], hand[j], hand[k]]
						if OkeyMeld.is_valid_meld(gr, g.indicator):
							out.append_array(gr)
							for t in gr:
								hand.erase(t)
							changed = true
							break
					if changed: break
				if changed: break
		out.append_array(hand)
		denendi += 1
		# 1) TAŞ SAYISI KORUNMALI
		if out.size() != before.size():
			_fail += 1
			print("  ✗ taş sayısı değişti: %d → %d" % [before.size(), out.size()])
			continue
		# 2) HİÇBİR TAŞ KAYBOLMAMALI
		var kb := {}
		for t in before:
			kb[(t as OkeyTile).key()] = int(kb.get((t as OkeyTile).key(), 0)) + 1
		var ka := {}
		for t in out:
			ka[(t as OkeyTile).key()] = int(ka.get((t as OkeyTile).key(), 0)) + 1
		if JSON.stringify(kb) != JSON.stringify(ka):
			_fail += 1
			print("  ✗ taş kimlikleri değişti")
			continue
		_ok += 1
		# 3) KOMŞULUK İYİLEŞMELİ — dizilmiş elde yan yana uyumlu taş daha çok olmalı
		if _adj(out, g.indicator) > _adj(before, g.indicator):
			iyilesme += 1
	print("%d el · taş bütünlüğü %d geçti · %d kaldı" % [denendi, _ok, _fail])
	print("  komşuluk iyileşen el: %d/%d (%%%.0f)"
		% [iyilesme, denendi, 100.0 * float(iyilesme) / float(maxi(denendi, 1))])
	if _fail > 0:
		print("  ✗ dizme eli BOZUYOR")
		quit(1)
		return
	if float(iyilesme) / float(denendi) < 0.6:
		print("  ✗ dizme çoğu elde hiçbir şey iyileştirmiyor")
		quit(1)
		return
	print("  ✓ dizme güvenli ve işe yarıyor")
	quit(0)

## Yan yana duran uyumlu taş çifti sayısı.
func _adj(hand: Array, ind: OkeyTile) -> int:
	var n := 0
	for i in range(1, hand.size()):
		var a := hand[i - 1] as OkeyTile
		var b := hand[i] as OkeyTile
		if a.is_joker(ind) or b.is_joker(ind):
			continue
		if (a.color == b.color and absi(a.number - b.number) == 1) \
			or (a.number == b.number and a.color != b.color):
			n += 1
	return n
