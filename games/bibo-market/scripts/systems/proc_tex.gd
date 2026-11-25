class_name ProcTex
extends RefCounted
## Procedural surface textures — zero-asset material density. Each texture is built once
## (static cache) from noise + simple shape math, so flat colored boxes become real
## surfaces (asphalt speckle, sidewalk tiles, grass blades) at no download cost.

static var _cache: Dictionary = {}

static func _mk(id: String, w: int, h: int, painter: Callable) -> ImageTexture:
	if _cache.has(id):
		return _cache[id]
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGB8)
	painter.call(img, w, h)
	var tex := ImageTexture.create_from_image(img)
	_cache[id] = tex
	return tex

static func _rng(seed_val: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_val
	return r

## Asphalt: dark base + speckle + faint tire-wear bands where the lanes run.
static func asphalt() -> ImageTexture:
	return _mk("asphalt", 256, 256, func(img: Image, w: int, h: int) -> void:
		var r := _rng(11)
		var base := Color("#3E4351")
		for y in h:
			for x in w:
				var c := base
				var n := r.randf_range(-0.045, 0.045)
				c = Color(c.r + n, c.g + n, c.b + n)
				# tire wear: darker soft bands at the three lane centers
				var u := float(x) / float(w)
				for lane_u in [0.225, 0.5, 0.775]:
					var d: float = absf(u - float(lane_u))
					if d < 0.06:
						c = c.darkened(0.10 * (1.0 - d / 0.06))
				img.set_pixel(x, y, c)
		# sparse cracks: short dark random walks
		for _k in 26:
			var cx := r.randi_range(4, w - 5)
			var cy := r.randi_range(4, h - 5)
			for _s in r.randi_range(6, 18):
				img.set_pixel(cx, cy, Color("#2E323E"))
				cx = clampi(cx + r.randi_range(-1, 1), 1, w - 2)
				cy = clampi(cy + r.randi_range(-1, 2), 1, h - 2))

## Sidewalk paving: warm tiles with per-tile tint jitter + darker gap lines.
static func paving() -> ImageTexture:
	return _mk("paving", 256, 256, func(img: Image, w: int, h: int) -> void:
		var r := _rng(22)
		var base := Color("#B8A98F")
		var tile := 64
		for ty in range(0, h, tile):
			for tx in range(0, w, tile):
				var jit := r.randf_range(-0.05, 0.05)
				var c := Color(base.r + jit, base.g + jit, base.b + jit * 0.8)
				for y in range(ty, mini(ty + tile, h)):
					for x in range(tx, mini(tx + tile, w)):
						var px := c
						var n := r.randf_range(-0.02, 0.02)
						px = Color(px.r + n, px.g + n, px.b + n)
						if x % tile < 2 or y % tile < 2:
							px = base.darkened(0.28)
						img.set_pixel(x, y, px))

## Grass: layered green noise + lighter blade flecks.
static func grass() -> ImageTexture:
	return _mk("grass", 256, 256, func(img: Image, w: int, h: int) -> void:
		var r := _rng(33)
		var base := Color("#4E7C3A")
		for y in h:
			for x in w:
				var n := r.randf_range(-0.05, 0.05)
				img.set_pixel(x, y, Color(base.r + n * 0.6, base.g + n, base.b + n * 0.5))
		for _k in 900:
			var x := r.randi_range(0, w - 1)
			var y := r.randi_range(0, h - 2)
			var lite := base.lightened(r.randf_range(0.10, 0.28))
			img.set_pixel(x, y, lite)
			img.set_pixel(x, y + 1, lite.darkened(0.1)))

## Wood planks: horizontal boards + grain streaks + dark seams (Tumble rooftops).
static func wood(base_hex := "#B4AE9E") -> ImageTexture:
	return _mk("wood_" + base_hex, 256, 256, func(img: Image, w: int, h: int) -> void:
		var r := _rng(44)
		var base := Color(base_hex)
		var plank := 42
		for y in h:
			var row_jit: float = [0.0, 0.03, -0.03, 0.05, -0.04, 0.02][int(float(y) / float(plank)) % 6]
			for x in w:
				var c := Color(base.r + row_jit, base.g + row_jit, base.b + row_jit)
				var g := r.randf_range(-0.03, 0.03)
				c = Color(c.r + g * 0.5, c.g + g * 0.5, c.b + g)
				if y % plank < 2:
					c = base.darkened(0.3)
				img.set_pixel(x, y, c)
		for _k in 120:   # grain streaks
			var x := r.randi_range(0, w - 8)
			var y := r.randi_range(0, h - 1)
			var streak := base.darkened(r.randf_range(0.06, 0.16))
			for s in r.randi_range(3, 8):
				img.set_pixel(mini(x + s, w - 1), y, streak))

## Skyline windows: dark facade + a lit-window grid. Use as BOTH albedo and emission
## texture — emission_energy 0 by day, ramped up as the biome turns to night.
static func windows() -> ImageTexture:
	return _mk("windows", 128, 128, func(img: Image, w: int, h: int) -> void:
		var r := _rng(55)
		img.fill(Color(0.06, 0.05, 0.10))
		var cw := 14
		var ch := 18
		for gy in range(4, h - 8, ch):
			for gx in range(4, w - 8, cw):
				if r.randf() < 0.62:   # some windows stay dark — believable skyline
					var warm := r.randf() < 0.8
					var col := Color("#FFCf7A") if warm else Color("#9AD8FF")
					col = col.darkened(r.randf_range(0.0, 0.25))
					for y in range(gy, gy + 10):
						for x in range(gx, gx + 8):
							img.set_pixel(x, y, col))

## Conveyor stripes: diagonal light bands on dark — uv-scrolled at runtime for flow.
static func stripes() -> ImageTexture:
	return _mk("stripes", 64, 64, func(img: Image, w: int, h: int) -> void:
		for y in h:
			for x in w:
				var band := int(floor(float(x + y) / 16.0)) % 2
				img.set_pixel(x, y, Color("#6B3FA8") if band == 0 else Color("#C9A0FF")))
