extends SceneTree
## BOT ZORLUK DOĞRULAMASI — seviyeler GERÇEKTEN farklı mı oynuyor?
##
## Zorluk seviyesi "rastgele hata payı" ile yapılırsa oyuncu bunu hisseder ve ucuz
## bulur. Burada seviyeler davranış eksenleriyle (görüş/hafıza/risk) ayrıldı; bu test
## farkın ÖLÇÜLEBİLİR olduğunu doğrular: uzman botlar acemilere karşı anlamlı biçimde
## daha çok kazanmalı. Kazanmıyorsa seviye ayrımı sahtedir.

func _play_match(levels: Array, seed_value: int) -> int:
	var g := OkeyGame.new()
	g.setup(seed_value, OkeyGame.Variant.NORMAL, 0)
	var bots: Array = []
	for i in 4:
		bots.append(OkeyBot.new(levels[i], seed_value * 31 + i))
	var guard := 0
	while g.phase != OkeyGame.Phase.FINISHED and guard < 4000:
		guard += 1
		var p: int = g.turn
		var bot: OkeyBot = bots[p]
		if g.phase == OkeyGame.Phase.DRAW:
			var t: OkeyTile = g.left_discard(p)
			if t != null and bot.want_discard(g.hands[p], t, g.indicator):
				g.draw_discard(p)
			elif not g.draw_stock(p):
				g.draw_discard(p)
		else:
			for b in bots:
				(b as OkeyBot).note_seen(g.left_discard(p))
			g.discard(p, bot.choose_discard(g.hands[p], g.indicator))
	return g.winner

func _initialize() -> void:
	var N := 240
	# masa: 0-1 UZMAN, 2-3 ACEMİ
	var lv := [OkeyBot.Level.UZMAN, OkeyBot.Level.ACEMI,
			   OkeyBot.Level.UZMAN, OkeyBot.Level.ACEMI]
	var win := [0, 0, 0, 0]
	var berabere := 0
	for s in range(1, N + 1):
		var w := _play_match(lv, s * 977)
		if w < 0:
			berabere += 1
		else:
			win[w] += 1
	var uzman: int = win[0] + win[2]
	var acemi: int = win[1] + win[3]
	print("%d el · UZMAN %d galibiyet · ACEMİ %d galibiyet · berabere %d"
		% [N, uzman, acemi, berabere])
	var toplam: int = uzman + acemi
	if toplam == 0:
		print("  ✗ hiç el bitmedi — oyun akışı kilitli")
		quit(1)
		return
	var oran: float = float(uzman) / float(toplam)
	print("  uzman kazanma oranı = %.1f%% (şans %% 50)" % [oran * 100.0])
	# ZORLUK GERÇEKSE uzman anlamlı biçimde önde olmalı
	if oran > 0.56:
		print("  ✓ seviye ayrımı ÖLÇÜLEBİLİR")
		quit(0)
	else:
		print("  ✗ seviye ayrımı ölçülemedi — zorluk sahte")
		quit(1)
