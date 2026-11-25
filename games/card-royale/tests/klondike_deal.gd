extends SceneTree
## Visual proof: renders a freshly-dealt Klondike board (stock, waste, 4 foundations,
## 7 fanned tableau columns) on felt. No interactivity yet — proves the Pile + deal +
## layout. Run: godot --path . --write-movie f.png --fixed-fps 30 -s res://tests/klondike_deal.gd

const CW := 88.0
const CH := CW * 1.4
const GAP := 12.0
const MARGIN := 16.0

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

	var game := Klondike.new()
	game.deal(Deck.make_rng(777))

	# --- top row: stock, waste (left) + 4 foundations (right) ---
	var top_y := 40.0
	_slot(world, Vector2(MARGIN, top_y))                       # stock frame
	if not game.stock.is_empty():
		_card(world, game.stock.top(), Vector2(MARGIN, top_y)) # stock shows a back
	_slot(world, Vector2(MARGIN + CW + GAP, top_y))            # waste frame (empty at deal)

	var found_x := 720.0 - MARGIN - (4.0 * CW + 3.0 * GAP)
	for i in 4:
		_slot(world, Vector2(found_x + i * (CW + GAP), top_y))

	# --- 7 fanned tableau columns ---
	var tab_y := top_y + CH + 40.0
	for col in 7:
		var x := MARGIN + col * (CW + GAP)
		var y := tab_y
		var pile: Pile = game.tableau[col]
		for i in pile.size():
			var c: PlayingCard = pile.at(i)
			_card(world, c, Vector2(x, y))
			y += (34.0 if c.face_up else 20.0)   # face-up cards fan looser

func _slot(world: Node, pos: Vector2) -> void:
	var p := Panel.new()
	p.position = pos
	p.size = Vector2(CW, CH)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(1, 1, 1, 0.04)
	s.set_corner_radius_all(int(CW * 0.11))
	s.border_color = Color(1, 1, 1, 0.14)
	s.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", s)
	world.add_child(p)

func _card(world: Node, c: PlayingCard, pos: Vector2) -> void:
	var a := CardArt.new()
	a.size = Vector2(CW, CH)
	a.position = pos
	a.set_card(c)
	world.add_child(a)

func _process(_d: float) -> bool:
	_f += 1
	return _f >= 30
