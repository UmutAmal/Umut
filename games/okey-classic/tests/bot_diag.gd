extends SceneTree
## TEŞHİS: botlar neden el kapatamıyor? El sonunda kaç taş perlere giriyor?

func _melded_count(hand: Array, ind: OkeyTile) -> int:
	# en büyük geçerli per bölümlemesini kaba tara: 3'lü/4'lü alt kümeleri say
	var best := 0
	var used := {}
	var pool: Array = hand.duplicate()
	# açgözlü: önce 4'lü sonra 3'lü perler
	for size in [4, 3]:
		var changed := true
		while changed:
			changed = false
			for i in pool.size():
				for j in range(i + 1, pool.size()):
					for k in range(j + 1, pool.size()):
						var g: Array = [pool[i], pool[j], pool[k]]
						if size == 4:
							for l in range(k + 1, pool.size()):
								var g4: Array = g + [pool[l]]
								if OkeyMeld.is_valid_meld(g4, ind):
									best += 4
									for t in g4:
										pool.erase(t)
									changed = true
									break
							if changed: break
						elif OkeyMeld.is_valid_meld(g, ind):
							best += 3
							for t in g:
								pool.erase(t)
							changed = true
							break
					if changed: break
				if changed: break
	return best

func _initialize() -> void:
	var toplam := 0.0
	var el := 0
	var stok_bitti := 0
	for s in range(1, 41):
		var g := OkeyGame.new()
		g.setup(s * 977, OkeyGame.Variant.NORMAL, 0)
		var bots: Array = []
		for i in 4:
			bots.append(OkeyBot.new(OkeyBot.Level.UZMAN, s * 31 + i))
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
				g.discard(p, bot.choose_discard(g.hands[p], g.indicator))
		if g.winner < 0:
			stok_bitti += 1
		el += 1
		for p in 4:
			toplam += float(_melded_count(g.hands[p], g.indicator))
	print("%d el · yığın bitti %d" % [el, stok_bitti])
	print("el sonunda ortalama perlenmiş taş: %.1f / 14" % [toplam / float(el * 4)])
	print("(14 = kazanma. 9-11 arası 'yaklaşıyor' demektir; 6 altı bot per kurmuyor)")
	quit(0)
