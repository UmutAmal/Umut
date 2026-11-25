class_name Terrain
extends Node2D
## ZEMİN — basamaklı blok arazi (referanstaki gibi) + patlayıcı variller.
##
## REFERANSTAN: zemin düz değil BASAMAKLI. Sebebi oynanış: basamak hem siper hem
## yükseklik avantajı verir, ve düşmanlar basamağı tırmanırken savrulur. Düz zemin
## bunların hiçbirini üretmez.
##
## ÜRETİM: elle yerleştirme yerine tohumlu üretim — 20 seviye + sonsuz kip aynı
## koddan çıkar ve her seviye tekrar edilebilir (aynı tohum = aynı arazi).

const TILE := 48.0
const HEIGHTS := [0, 0, 1, 1, 2, 1, 0, 2, 3, 2, 1, 0, 0, 1, 2, 2, 3, 3, 2, 1]

var width_tiles := 60
var seed_value := 1
var _cols: Array = []          # her sütunun yüksekliği (kademe sayısı)

## ── HARİTA KATALOĞU ────────────────────────────────────────────────────────
## `data/content/haritalar.json` içinde 8 harita var ve her biri arazinin
## sütun profilini KURAL olarak tanımlıyor. Arazi artık rastgele bir yürüyüş
## değil, seçilen haritanın biçimi.
##
## Sekiz haritanın hepsi ÜRETİCİDE geçilebilirlik geçişinden geçiyor
## (bitişik sütunlar arası en çok 1 kademe): tırmanamayan düşman oyuncuya
## ulaşamaz, ulaşamayan düşman ölmez, dalga hiç bitmez ve oyun kilitlenir.
static var _katalog: Array = []


static func haritalar() -> Array:
	if not _katalog.is_empty():
		return _katalog
	var f := FileAccess.open("res://data/content/haritalar.json", FileAccess.READ)
	if f == null:
		return []
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Dictionary:
		_katalog = (v as Dictionary).get("haritalar", [])
	return _katalog


## Bu dalgaya kadar açılmış haritalar. KAP: oyuncu ilk koşuda sekiz haritayla
## karşılaşmaz; harita bir ödüldür ve yeni bir taktik öğretir.
static func acik(dalga: int) -> Array:
	var o: Array = []
	for h in haritalar():
		if int((h as Dictionary).get("acilis_dalga", 1)) <= dalga:
			o.append(h)
	return o


## Katalogdan harita kurar. Harita bulunamazsa eski rastgele davranışa döner —
## veri eksikliğinde oyun durmaz.
func build_harita(harita: Dictionary, seed_v: int) -> void:
	var sut: Array = harita.get("sutunlar", [])
	if sut.is_empty():
		build(70, seed_v)
		return
	width_tiles = sut.size()
	seed_value = seed_v
	_cols.clear()
	for c in sut:
		_cols.append(clampi(int(c), 0, 4))
	_make_bodies()


func build(w: int, seed_v: int) -> void:
	width_tiles = w
	seed_value = seed_v
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	_cols.clear()
	var h := 1
	for i in w:
		# ARAZİ PROFİLİ: yumuşak rastgele yürüyüş — ani uçurum yok, ama düzlük de yok
		if rng.randf() < 0.30:
			h += rng.randi_range(-1, 1)
		h = clampi(h, 0, 4)
		_cols.append(h)
	_make_bodies()

## Zemin gece ile birlikte kararır; yoksa mor gökyüzünün altında gri bir
## şerit gibi durur ve sahneden kopar.
var _arts: Array = []

func set_night(n: float) -> void:
	for a in _arts:
		if is_instance_valid(a) and not is_equal_approx(a.night, n):
			a.night = n
			a.queue_redraw()

func _make_bodies() -> void:
	_arts.clear()
	for c in get_children():
		c.queue_free()
	for i in _cols.size():
		var h: int = _cols[i]
		var body := StaticBody2D.new()
		body.collision_layer = 1
		var col := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		var top: float = -float(h) * TILE
		rect.size = Vector2(TILE, TILE * 6.0)
		col.shape = rect
		col.position = Vector2(0.0, top + TILE * 3.0)
		body.add_child(col)
		body.position = Vector2(float(i) * TILE, 0.0)
		var art := TerrainArt.new()
		art.height_steps = h
		art.tile = TILE
		art.vseed = i
		body.add_child(art)
		_arts.append(art)
		add_child(body)

## Bir x konumundaki zemin yüksekliği (dünya koordinatı).
func ground_y(x: float) -> float:
	var i: int = clampi(int(x / TILE), 0, _cols.size() - 1)
	return -float(_cols[i]) * TILE

func width_px() -> float:
	return float(width_tiles) * TILE
