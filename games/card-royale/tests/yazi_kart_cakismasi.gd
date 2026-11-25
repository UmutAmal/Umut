extends SceneTree
## DURUM YAZISI KARTLARIN ÜSTÜNE BİNİYOR MU?
##
## GÖZLE BULUNDU (2026-08-31, 1. ve 2. tur): üç oyunda durum yazısı tam olarak
## kartların/karelerin bulunduğu satıra çiziliyordu ve okunmuyordu:
##
##   TEN PHASES    yazı y=452 · stok ve atık kartları 440–549
##   CASINO        yazı y=470 · masa kartları     470–593
##   DUNGEON GRID  yazı y=470 · tuzak kareleri    380–500
##
## Üçü de İngilizcede gözden kaçmaya yakındı; Türkçe metin daha uzun olduğu
## için çarpışma orada bariz görüldü. Yani bu kusur DİLE BAĞLI olarak görünür
## hâle geliyor — tek dilde bakan göz kaçırabilir.
##
## Bu yüzden ölçüm KUTUYA değil ÇİZİLEN METNE bakar: `Label`ın kutusu 720 px
## geniş olabilir ama metin ortalanmış ve dar olabilir. Kutuyu ölçmek 57
## sahnenin yarısında yanlış alarm verirdi.
##
## Exit 0 = PASS.
const DILLER := ["tr", "en", "de"]     ## en uzun metinleri üreten üç dil
const PAY := 3.0                        ## küçük dokunuşlar kusur sayılmasın

var _sahneler: Array[String] = []
var _i := -1
var _f := 0
var _n: Node = null
var _hata := 0
var _olcum := 0
var _dil := 0

func _initialize() -> void:
	var d := DirAccess.open("res://scenes")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".tscn") and f != "Main.tscn":
			_sahneler.append(f.get_basename())
	_sahneler.sort()


func _process(_dt: float) -> bool:
	_f += 1
	if _n == null:
		if _f < 3:
			return false
		_i += 1
		if _i >= _sahneler.size():
			_dil += 1
			if _dil >= DILLER.size():
				return _bitir()
			_i = 0
		TranslationServer.set_locale(DILLER[_dil])
		var yol := "res://scenes/%s.tscn" % _sahneler[_i]
		if not ResourceLoader.exists(yol):
			return false
		_n = load(yol).instantiate()
		root.add_child(_n)
		_f = 0
		return false
	if _f < 6:                     # `_ready` + ilk çizim otursun
		return false
	_olc(_sahneler[_i], DILLER[_dil])
	_n.queue_free()
	_n = null
	_f = 0
	return false


func _bitir() -> bool:
	if _olcum < 100:
		print("[çakışma] yalnız %d ölçüm — test boşa geçiyor" % _olcum)
		quit(1)
		return true
	if _hata > 0:
		print("[çakışma] %d çakışma" % _hata)
		quit(1)
		return true
	print("[çakışma] %d ölçüm (%d sahne × %d dil) · yazı-kart çakışması yok"
		% [_olcum, _sahneler.size(), DILLER.size()])
	quit(0)
	return true


func _olc(ad: String, dil: String) -> void:
	var yazilar: Array = []
	var kartlar: Array = []
	_topla(_n, yazilar, kartlar)
	if kartlar.is_empty():
		return
	_olcum += 1
	for y in yazilar:
		var lr: Rect2 = y[0]
		for k in kartlar:
			var kr: Rect2 = k
			var kesisim := lr.intersection(kr)
			if kesisim.size.x > PAY and kesisim.size.y > PAY:
				print("[çakışma] %s/%s: '%s' kartla çakışıyor — yazı %s · kart %s" % [
					dil, ad, String(y[1]).substr(0, 24), str(lr), str(kr)])
				_hata += 1
				break


## Görünür etiketin ÇİZİLEN metin dikdörtgeni ve kart düğümlerinin dikdörtgenleri.
func _topla(n: Node, yazilar: Array, kartlar: Array) -> void:
	if n is Label:
		var l := n as Label
		if l.is_visible_in_tree() and l.text.strip_edges() != "":
			var f: Font = l.get_theme_font("font")
			if f == null:
				f = ThemeDB.fallback_font
			var fs: int = l.get_theme_font_size("font_size")
			var mw: float = minf(f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_CENTER,
				-1.0, fs).x, l.size.x)
			var mh: float = minf(float(f.get_height(fs)), l.size.y)
			var g := l.get_global_rect()
			# ORTALANMIŞ metin: kutunun ortasında, kutu kadar geniş DEĞİL.
			var x := g.position.x + (g.size.x - mw) * 0.5 \
				if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else g.position.x
			yazilar.append([Rect2(Vector2(x, g.position.y), Vector2(mw, mh)), l.text])
	elif n is Control:
		var scr = n.get_script()
		if scr != null and String(scr.resource_path).ends_with("card_art.gd"):
			if (n as Control).is_visible_in_tree():
				kartlar.append((n as Control).get_global_rect())
	for c in n.get_children():
		_topla(c, yazilar, kartlar)
