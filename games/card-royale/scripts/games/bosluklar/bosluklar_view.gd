extends SolitaireView
## BOŞLUKLAR (Gaps / Montana) — 4×13 ızgara, dört boşluk, üç yeniden dağıtım.
##
## NEDEN KATALOĞA GİRDİ: kataloğun bulmaca köşesinde dört EŞLEŞTİRME oyunu var
## (Hafıza Eşi, Kart Çifti, Triple Match, Match-3) ve dördü de "aynı olanı bul"
## der. Boşluklar tam tersini ister: hiçbir şey eşleşmez, kart YERLEŞTİRİRSİN.
## Tahtada yalnız DÖRT boş göz vardır ve her boşluğu doldurabilecek kart tektir
## — solundaki kartın aynı takımdan bir üstü. Bu, kataloğun tek "tek doğru
## hamle" bulmacası.
##
## KURAL: dört as oyundan çıkar, düştükleri gözler boşluk olur. Bir boşluğa,
## SOLUNDAKİ kartın aynı takımdan bir büyüğü konur. Satır başındaki boşluğa
## herhangi bir 2 girer. Papazın sağındaki boşluk ÖLÜDÜR (papazdan büyük yok).
## Her satır soldan sağa 2→K aynı takım dizildiğinde kazanılır.

const SATIR := 4
const SUTUN := 13
const YENIDEN_HAK := 3

var _kalan_hak := YENIDEN_HAK
var _rng: RandomNumberGenerator


func game_key() -> String: return "bosluklar"
func game_title() -> String: return "BOŞLUKLAR"


func _metrics() -> void:
	CW = 50.0
	CH = 70.0
	GAP = 3.0
	MARGIN = 12.0
	TOP_Y = 150.0


func _kid(r: int, c: int) -> String:
	return "g%d_%d" % [r, c]


func setup_piles() -> void:
	var x0 := (720.0 - (float(SUTUN) * CW + float(SUTUN - 1) * GAP)) * 0.5
	for r in SATIR:
		for c in SUTUN:
			add_pile(_kid(r, c), Pile.Type.TABLEAU,
				Vector2(x0 + c * (CW + GAP), TOP_Y + r * (CH + 8.0)))
	add_pile("yeniden", Pile.Type.STOCK,
		Vector2(360.0 - CW * 0.5, TOP_Y + float(SATIR) * (CH + 8.0) + 40.0))
	_yuva_etiketi("yeniden")


## Yeniden-dağıtım yuvasının ALTINA etiket koyar.
## NEDEN: yuva boş bir çerçeve olarak çiziliyordu ve hiçbir şey söylemiyordu.
## Oyuncu tıkandığında ekranda tek çıkış yolu duruyor ama onun bir düğme
## olduğunu anlamasının yolu yok — deneme yanılmayla bulunması gereken bir
## kural, bulunmayan bir kuraldır. Alt çubuktaki "DAĞITIM n" sayacı kaç hak
## kaldığını söylüyor, bu etiket NEREYE dokunacağını söylüyor.
func _yuva_etiketi(yuva: String) -> void:
	var o := origin(yuva)
	var l := Label.new()
	l.text = tr("YENİDEN DAĞIT")
	l.position = Vector2(o.x - 70.0, o.y + CH + 6.0)
	l.size = Vector2(CW + 140.0, 30.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", UiKit.PUNTO["micro"])
	l.add_theme_color_override("font_color", Color(1, 1, 1, 0.62))
	_slot_layer.add_child(l)


func deal_into(rng: RandomNumberGenerator) -> void:
	_rng = rng
	_kalan_hak = YENIDEN_HAK
	var d := Deck.standard(false)
	Deck.shuffle(d, rng)
	# ASLAR HİÇ DAĞITILMAZ. Dağıtıp sonra silmek yerine atlamak, boşluğun
	# ASIN DÜŞTÜĞÜ GÖZDE oluşmasını sağlar — kâğıt oyunundaki davranış budur.
	for i in d.size():
		var c: PlayingCard = d[i]
		if c.rank == 1:
			continue
		c.face_up = true
		pile(_kid(i / SUTUN, i % SUTUN)).push(c)


func deal_sequence() -> Array:
	var seq: Array = []
	for r in SATIR:
		for c in SUTUN:
			if not pile(_kid(r, c)).is_empty():
				seq.append({"id": _kid(r, c), "index": 0})
	return seq


func deal_source() -> Vector2:
	return origin("yeniden")


func _goz(id: String) -> Vector2i:
	var g := id.substr(1).split("_")
	return Vector2i(int(g[0]), int(g[1]))


func pick_group(id: String, index: int) -> Array:
	if not id.begins_with("g") or index != 0:
		return []
	var p := pile(id)
	if p.is_empty():
		return []
	return [p.top().uid]


func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	if not from_id.begins_with("g") or not to_id.begins_with("g"):
		return false
	if from_index != 0 or from_id == to_id:
		return false
	if not pile(to_id).is_empty():
		return false
	var moving := pile(from_id).at(0)
	if moving == null:
		return false
	var g := _goz(to_id)
	if g.y == 0:
		return moving.rank == 2
	var sol := pile(_kid(g.x, g.y - 1)).top()
	if sol == null:
		return false
	return moving.suit == sol.suit and moving.rank == sol.rank + 1


## Bir satırın SOLDAN kaç kartı doğru dizilmiş? Yeniden dağıtımda bu ön ek
## yerinde kalır; oyuncunun kazandığı düzeni karıştırmak cezalandırma olurdu.
func _onek(r: int) -> int:
	var ilk := pile(_kid(r, 0)).top()
	if ilk == null or ilk.rank != 2:
		return 0
	var n := 1
	for c in range(1, SUTUN):
		var k := pile(_kid(r, c)).top()
		if k == null or k.suit != ilk.suit or k.rank != 2 + c:
			break
		n += 1
	return n


func on_tap(id: String, _index: int) -> void:
	if id == "yeniden":
		yeniden_dagit()


func yeniden_dagit() -> bool:
	if _kalan_hak <= 0 or _won:
		return false
	var onekler: Array[int] = []
	for r in SATIR:
		onekler.append(_onek(r))
	var havuz: Array = []
	for r in SATIR:
		for c in range(onekler[r], SUTUN):
			var p := pile(_kid(r, c))
			while not p.is_empty():
				havuz.append(p.pop())
	if havuz.is_empty():
		return false
	_snapshot()
	if _rng == null:
		_rng = Deck.make_rng(0)
	Deck.shuffle(havuz, _rng)
	# Her satırda ön ekten HEMEN SONRAKİ göz boş bırakılır: dört boşluk yeniden
	# doğar. Boşlukları rastgele serpmek satırın devamını kapatabilirdi.
	var i := 0
	for r in SATIR:
		for c in range(onekler[r] + 1, SUTUN):
			if i >= havuz.size():
				break
			var k: PlayingCard = havuz[i]
			i += 1
			k.face_up = true
			pile(_kid(r, c)).push(k)
	_kalan_hak -= 1
	_juice.play("stock", 0.86, -6.0)
	_moves += 1
	_after_move()
	return true


func _process(delta: float) -> void:
	super._process(delta)
	if _stat_label:
		_stat_label.text += "   %s %d" % [tr("DAĞITIM"), _kalan_hak]


func is_won() -> bool:
	for r in SATIR:
		if _onek(r) != SUTUN - 1:
			return false
	return true
