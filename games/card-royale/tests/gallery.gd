extends SceneTree
## Visual proof harness (not shipped): renders the full 52-card deck + court detail + a
## card back on felt, so a single frame shows exactly what the procedural engine produces.
## Run: godot --path . --write-movie f.png --fixed-fps 30 -s res://tests/gallery.gd

var _f := 0

func _initialize() -> void:
	var world := Node2D.new()
	root.add_child(world)

	var felt := ColorRect.new()
	felt.size = Vector2(720, 1280)
	if ResourceLoader.exists("res://shaders/felt.gdshader"):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/felt.gdshader")
		felt.material = m
	world.add_child(felt)

	# --- detail row: A K Q J 10 (mixed suits) at large size ---
	var big := [
		PlayingCard.new(1, PlayingCard.Suit.SPADES, true),
		PlayingCard.new(13, PlayingCard.Suit.HEARTS, true),
		PlayingCard.new(12, PlayingCard.Suit.DIAMONDS, true),
		PlayingCard.new(11, PlayingCard.Suit.CLUBS, true),
		PlayingCard.new(10, PlayingCard.Suit.HEARTS, true),
	]
	for i in big.size():
		var a := CardArt.new()
		a.size = Vector2(122, 171)
		a.position = Vector2(24 + i * 136, 40)
		a.set_card(big[i])
		world.add_child(a)

	# --- full deck grid: 4 suits × 13 ranks ---
	var cw := 48.0
	var ch := cw * 1.4
	for s in 4:
		for r in range(1, 14):
			var a := CardArt.new()
			a.size = Vector2(cw, ch)
			a.position = Vector2(22 + (r - 1) * 52.0, 250 + s * 78.0)
			a.set_card(PlayingCard.new(r, s, true))
			world.add_child(a)

	# --- a couple of card backs ---
	for i in 2:
		var a := CardArt.new()
		a.size = Vector2(122, 171)
		a.position = Vector2(200 + i * 200, 600)
		a.set_card(PlayingCard.new(2, 0, false))
		world.add_child(a)

func _process(_d: float) -> bool:
	_f += 1
	return _f >= 30
