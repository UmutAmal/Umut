extends SceneTree
## GEÇİCİ — hangi NH_SEED değeri yeterince UZUN DÜZ arazi veriyor?
func _initialize() -> void:
	for s in range(1, 41):
		var r := RandomNumberGenerator.new()
		r.seed = s
		var t := Terrain.new()
		root.add_child(t)
		t.build(70, r.randi())
		# en uzun düz koşu (aynı yükseklikte ardışık sütun)
		var en := 0
		var bas := 0
		var i := 1
		var sayac := 1
		while i < 70:
			if is_equal_approx(t.ground_y(float(i) * 48.0), t.ground_y(float(i - 1) * 48.0)):
				sayac += 1
			else:
				if sayac > en:
					en = sayac
					bas = i - sayac
				sayac = 1
			i += 1
		if sayac > en:
			en = sayac
			bas = 70 - sayac
		print("seed %2d → en uzun düz %2d sütun (%4.0f px) x=%4.0f..%4.0f  y=%.0f"
			% [s, en, float(en) * 48.0, float(bas) * 48.0, float(bas + en) * 48.0,
			   t.ground_y(float(bas) * 48.0)])
		t.queue_free()
	quit(0)
