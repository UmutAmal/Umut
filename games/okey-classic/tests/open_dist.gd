extends SceneTree
## Botlar 101 barajına ne kadar yaklaşıyor? Açılamayanların en iyi per toplamı kaç?
func _initialize() -> void:
	var buckets := {"0-50": 0, "51-75": 0, "76-100": 0, "101+": 0}
	var toplam := 0
	for s in range(1, 41):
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
			b.hoard_high = not bool(g.opened[p])
			if g.phase == OkeyGame.Phase.DRAW:
				var t: OkeyTile = g.left_discard(p)
				if t != null and b.want_discard(g.hands[p], t, g.indicator):
					g.draw_discard(p)
				elif not g.draw_stock(p):
					g.draw_discard(p)
			else:
				if not bool(g.opened[p]):
					var plan := b.plan_open(g.hands[p], g.indicator,
						func(gr): return g.meld_value(gr))
					if String(plan.get("kind", "")) == "seri":
						g.open_melds(p, plan["groups"])
					elif String(plan.get("kind", "")) == "cift":
						g.open_pairs(p, plan["groups"])
				if g.phase == OkeyGame.Phase.DISCARD:
					g.discard(p, b.choose_discard(g.hands[p], g.indicator))
		# el sonunda açılamayanların en iyi toplamı
		for p2 in 4:
			if bool(g.opened[p2]):
				continue
			toplam += 1
			var runs := (bots[p2] as OkeyBot)._collect_runs(g.hands[p2], g.indicator)
			var v := 0
			for gr in runs:
				v += g.meld_value(gr)
			if v <= 50: buckets["0-50"] += 1
			elif v <= 75: buckets["51-75"] += 1
			elif v <= 100: buckets["76-100"] += 1
			else: buckets["101+"] += 1
	print("açılamayan %d oyuncu-eli — en iyi per toplamları:" % toplam)
	for k in ["0-50", "51-75", "76-100", "101+"]:
		var n: int = buckets[k]
		print("  %-8s %3d  (%%%.0f)" % [k, n, 100.0 * float(n) / float(maxi(toplam, 1))])
	quit(0)
