extends SceneTree
## BOT 101 DAVRANIŞI — botlar gerçekten açılıp işliyor mu?
##
## Kod yazmak yetmez: `plan_open` yazdım diye botlar açılıyor sanmak, düğmeleri
## çizip bağlamamakla aynı hata olur. Bu test 60 el oynatır ve ÖLÇER:
##   · kaç el sonunda kaç bot açılmış
##   · açılanların kaç per işlemiş
## Botlar hiç açılmıyorsa 101'de her el 202 ceza yerler ve oyun anlamsızlaşır.

func _initialize() -> void:
	var acilan := 0
	var toplam_bot := 0
	var islenen := 0
	var el := 0
	var seri := 0
	var cift := 0
	for s in range(1, 61):
		var g := OkeyGame.new()
		g.setup(s * 733, OkeyGame.Variant.OKEY_101, 0)
		var bots: Array = []
		for i in 4:
			bots.append(OkeyBot.new(OkeyBot.Level.ZOR, s * 17 + i))
		var guard := 0
		while g.phase != OkeyGame.Phase.FINISHED and guard < 3000:
			guard += 1
			var p: int = g.turn
			var b: OkeyBot = bots[p]
			if g.phase == OkeyGame.Phase.DRAW:
				var t: OkeyTile = g.left_discard(p)
				if t != null and b.want_discard(g.hands[p], t, g.indicator):
					g.draw_discard(p)
				elif not g.draw_stock(p):
					g.draw_discard(p)
			else:
				b.hoard_high = not bool(g.opened[p])
				# açılma
				if not bool(g.opened[p]):
					var plan := b.plan_open(g.hands[p], g.indicator,
						func(gr): return g.meld_value(gr))
					match String(plan.get("kind", "")):
						"seri":
							if g.open_melds(p, plan["groups"]): seri += 1
						"cift":
							if g.open_pairs(p, plan["groups"]): cift += 1
				else:
					# işleme
					for _k in 3:
						var done := false
						for owner in 4:
							var groups: Array = g.melds[owner]
							for gi in groups.size():
								for hi in (g.hands[p] as Array).size():
									if g.add_to_meld(p, owner, gi, hi):
										islenen += 1
										done = true
										break
								if done: break
							if done: break
						if not done: break
				if g.phase == OkeyGame.Phase.DISCARD:
					g.discard(p, b.choose_discard(g.hands[p], g.indicator))
		el += 1
		for p2 in 4:
			toplam_bot += 1
			if bool(g.opened[p2]):
				acilan += 1
	var oran := float(acilan) / float(maxi(toplam_bot, 1))
	print("%d el · %d oyuncu-eli" % [el, toplam_bot])
	print("  açılan            : %d  (%%%.0f)" % [acilan, oran * 100.0])
	print("  seriden / çiftten : %d / %d" % [seri, cift])
	print("  işlenen taş       : %d" % islenen)
	if oran < 0.35:
		print("  ✗ botlar yeterince açılmıyor — 101 oynanamaz durumda")
		quit(1)
		return
	print("  ✓ botlar 101 oynuyor")
	quit(0)
