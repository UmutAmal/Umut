extends SceneTree
func _initialize() -> void:
	var f: Font = load("res://assets/fonts/bangers/Bangers-Regular.ttf")
	var satirlar := ["OHHH! NE DÜŞÜŞTÜ!", "REKLAMLARA GİDİYORUZ!", "JÜRİ BUNU KONUŞACAK!",
		"TEKRAR İZLEYELİM Mİ?", "SEYİRCİLER ÇILDIRDI!", "DAS PUBLIKUM RASTET AUS!",
		"SHALL WE WATCH THAT AGAIN?", "THE JURY WILL TALK ABOUT THIS!",
		"KIRK KARAKTERLİK BİR REPLİK BÖYLE GÖRÜNÜR!!"]
	for s in satirlar:
		var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x
		print("%3d ch  %7.1f px  %s" % [s.length(), w, s])
	print("viewport 1280 · _big.x=430 · kalan=850")
	quit(0)
