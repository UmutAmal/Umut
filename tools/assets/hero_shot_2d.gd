extends SceneTree
## Umuty — 2B OYUNLAR İÇİN İKON KAHRAMANI (aurora-2048, card-royale).
##
## 3B maskotu olmayan iki oyunun ikonu da OYUNUN KENDİ GÖRSELİNDEN gelmeli — soyut
## bir şekilden değil. Bu sürücü oyunun gerçek çizim kodunu (AuroraTile / CardArt)
## çalıştırıp şeffaf arka plan üzerine render eder.
##
## QA_KIND = "tiles" | "cards"

var _f := 0

func _initialize() -> void:
	seed(20260729)
	root.transparent_bg = true
	var kind := OS.get_environment("QA_KIND")
	if kind == "":
		kind = "tiles"
	var host := Node2D.new()
	root.add_child(host)
	if kind == "tiles":
		_tiles(host)
	else:
		_cards(host)

## Aurora: gerçek oyun taşları — hafif dönük, üst üste binen üçlü yığın.
func _tiles(host: Node2D) -> void:
	var vals := [512, 1024, 2048]
	var offs := [Vector2(-210.0, 120.0), Vector2(0.0, -20.0), Vector2(215.0, 105.0)]
	var rots := [-13.0, 0.0, 12.0]
	var scal := [0.86, 1.14, 0.86]
	for i in vals.size():
		# `class_name` kök dizindeki sürücüde çözümlenmiyor; betiği doğrudan yükle
		var t = load("res://scripts/tile.gd").new()
		host.add_child(t)
		# gerçek imza: setup(değer, hücre_boyu, sayı_fontu)
		var fnt: Font = ThemeDB.fallback_font
		var fp := "res://assets/fonts/sora/Sora.ttf"
		if ResourceLoader.exists(fp):
			fnt = load(fp)
		t.setup(vals[i], 300.0, fnt)
		t.position = Vector2(512.0, 512.0) + offs[i] - t.size * 0.5
		t.rotation_degrees = rots[i]
		t.scale = Vector2(scal[i], scal[i])

## Card Royale: gerçek kart çizimi — yelpaze.
func _cards(host: Node2D) -> void:
	var rots := [-17.0, 0.0, 17.0]
	var offs := [Vector2(-190.0, 66.0), Vector2(0.0, 0.0), Vector2(190.0, 66.0)]
	var picks := [[12, 0], [12, 1], [0, 2]]   # K♠ · K♥ · A♦
	for i in picks.size():
		var c = load("res://scripts/core/card_art.gd").new()
		c.custom_minimum_size = Vector2(300.0, 420.0)
		c.size = Vector2(300.0, 420.0)
		c.pivot_offset = c.size * 0.5
		host.add_child(c)
		var pc = load("res://scripts/core/card.gd").new(int(picks[i][0]), int(picks[i][1]), true)
		c.set_card(pc)
		c.position = Vector2(512.0, 512.0) + offs[i] - c.size * 0.5
		c.rotation_degrees = rots[i]

func _process(_dt: float) -> bool:
	_f += 1
	if _f < 20:
		return false
	var out := OS.get_environment("QA_OUT")
	if out == "":
		out = "res://hero2d.png"
	root.get_texture().get_image().save_png(out)
	quit(0)
	return true
