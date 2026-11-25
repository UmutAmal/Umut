extends SceneTree
## KAYIT SİMETRİSİ — kaydedip yüklenen oyun, aslıyla BİREBİR aynı olmalı.
##
## Bu testin sebebi: `to_dict`/`from_dict` çifti elle yazılır ve bir alan unutulursa
## oyun sessizce YANLIŞ durumdan devam eder — çökme yok, hata yok, sadece bozuk masa.
## Test iki yönü de karşılaştırarak bu sessiz bozulmayı yakalar.

var _ok := 0
var _fail := 0

func _c(n: String, got, want) -> void:
	if got == want:
		_ok += 1
	else:
		_fail += 1
		print("  ✗ %s — beklenen %s, gelen %s" % [n, want, got])

func _initialize() -> void:
	var g := OkeyGame.new()
	g.setup(4242, OkeyGame.Variant.OKEY_101, 2)

	# birkaç hamle oyna ki durum "taze dağıtım" olmasın
	var bot := OkeyBot.new(OkeyBot.Level.ZOR, 7)
	var steps := 0
	while g.phase != OkeyGame.Phase.FINISHED and steps < 40:
		steps += 1
		var p: int = g.turn
		if g.phase == OkeyGame.Phase.DRAW:
			if not g.draw_stock(p):
				g.draw_discard(p)
		else:
			g.discard(p, bot.choose_discard(g.hands[p], g.indicator))

	var before := g.to_dict()
	var g2 := OkeyGame.new()
	_c("yükleme başarılı", g2.from_dict(before), true)
	var after := g2.to_dict()

	# alan alan karşılaştır — hangi alanın kaybolduğunu göstersin
	for k in before.keys():
		_c("alan korundu: " + String(k), JSON.stringify(after.get(k)), JSON.stringify(before[k]))

	# yüklenen oyun OYNANABİLİR olmalı (sadece veri değil, davranış da)
	var p2: int = g2.turn
	var before_hand: int = (g2.hands[p2] as Array).size()
	if g2.phase == OkeyGame.Phase.DRAW:
		g2.draw_stock(p2)
		_c("yüklenen oyunda çekilebiliyor", (g2.hands[p2] as Array).size(), before_hand + 1)
	else:
		g2.discard(p2, 0)
		_c("yüklenen oyunda atılabiliyor", (g2.hands[p2] as Array).size(), before_hand - 1)

	# gösterge ve okey ilişkisi korunmuş mu
	_c("gösterge aynı taş", g2.indicator.key(), g.indicator.key())

	print("\n[okey/kayıt] %d geçti · %d kaldı" % [_ok, _fail])
	quit(1 if _fail > 0 else 0)
