extends SceneTree
func _init() -> void:
	var kutular := {}
	for by in [0, 3, 6]:
		for bx in [0, 3, 6]:
			var g := []
			for dy in 3:
				for dx in 3:
					g.append((by + dy) * 9 + (bx + dx))
			g.sort()
			kutular[str(g)] = true
	var kutu_say := 0
	var bolge_top := 0
	var tam_kutu := 0
	var sure := 0
	var N := 60
	for tohum in range(1, N + 1):
		var t0 := Time.get_ticks_usec()
		var k := SudokuVaryant.kural("jigsaw", tohum)
		sure += Time.get_ticks_usec() - t0
		var hepsi := true
		for gi in range(k.bolge_bas, k.bolge_son):
			bolge_top += 1
			var g2: Array = Array(k.gruplar[gi])
			g2.sort()
			if kutular.has(str(g2)):
				kutu_say += 1
			else:
				hepsi = false
		if hepsi:
			tam_kutu += 1
	print("kutu bölge %.1f%% · tamamen kutu tohum %d/%d · kural kurma %.1fms"
		% [float(kutu_say) / float(bolge_top) * 100.0, tam_kutu, N, float(sure) / float(N) / 1000.0])
	# uçtan uca verim
	var tamam := 0
	var t1 := Time.get_ticks_msec()
	for i in 20:
		var r: Dictionary = SudokuUretici.uret("jigsaw", 1, 2000 + i)
		if bool(r.get("tamam", false)):
			tamam += 1
	print("uret() verimi: %d/20 · ort %dms" % [tamam, (Time.get_ticks_msec() - t1) / 20])
	quit(0)
