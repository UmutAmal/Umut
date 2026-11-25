extends SolitaireView
## GÜZEL LUCIE (La Belle Lucie) — on sekiz üçlü yelpaze, iki yeniden dağıtım.
##
## NEDEN KATALOĞA GİRDİ: kataloğun solitaire'lerinde tahta ya baştan bellidir
## (Kuşatılmış Kale) ya da desteden akar (Klondike). Burada üçüncü bir yol var:
## tıkanan tahtayı TOPLAYIP YENİDEN DAĞITIRSIN — ama yalnız iki kez. Bu, "ne
## zaman pes edip karıştırayım" diye YENİ bir karar üretir; başka hiçbir
## oyunda bu karar yok.
##
## KURAL: 52 kart on yedi üçlü ve bir tekli yelpazeye dağılır. Yelpazede AYNI
## TAKIMDAN azalan diz; tek seferde tek kart. BOŞALAN YELPAZE DOLDURULAMAZ —
## kural burada Klondike'ın tersidir ve oyunun sıkılığı buradan gelir.
## Temeller takımına göre A→K. Tıkanınca alttaki yuvaya dokunup yeniden dağıt.

const YENIDEN_HAK := 2

var _kalan_hak := YENIDEN_HAK
var _rng: RandomNumberGenerator


func game_key() -> String: return "guzellucie"
func game_title() -> String: return "GÜZEL LUCIE"


func _metrics() -> void:
	CW = 76.0
	CH = 106.4
	GAP = 8.0
	MARGIN = 12.0
	TOP_Y = 20.0


func setup_piles() -> void:
	var fx0 := (720.0 - (4.0 * CW + 3.0 * 10.0)) * 0.5
	for i in 4:
		add_pile("f%d" % i, Pile.Type.FOUNDATION, Vector2(fx0 + i * (CW + 10.0), TOP_Y))
	var x0 := (720.0 - (6.0 * CW + 5.0 * GAP)) * 0.5
	var y0 := TOP_Y + CH + 26.0
	for i in 18:
		var satir := i / 6
		var sutun := i % 6
		add_pile("y%d" % i, Pile.Type.TABLEAU,
			Vector2(x0 + sutun * (CW + GAP), y0 + satir * 170.0), 24.0, 24.0, true)
	add_pile("yeniden", Pile.Type.STOCK, Vector2(360.0 - CW * 0.5, y0 + 3.0 * 170.0 + 14.0))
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
	_yelpazelere_dag(d)


## 52 kart → 17 üçlü + 1 tekli. Son yelpaze ARTIĞI alır; sabit üçe bölmek
## 52'yi bölemez ve bir kart sessizce kaybolurdu.
func _yelpazelere_dag(kartlar: Array) -> void:
	for i in 18:
		pile("y%d" % i).cards.clear()
	for i in kartlar.size():
		var c: PlayingCard = kartlar[i]
		c.face_up = true
		pile("y%d" % mini(i / 3, 17)).push(c)


func deal_sequence() -> Array:
	var seq: Array = []
	for i in 18:
		for j in pile("y%d" % i).size():
			seq.append({"id": "y%d" % i, "index": j})
	return seq


func deal_source() -> Vector2:
	return origin("yeniden")


func _can_found(moving: PlayingCard, top: PlayingCard) -> bool:
	if top == null:
		return moving.rank == 1
	return moving.suit == top.suit and moving.rank == top.rank + 1


## BOŞ YELPAZE DOLDURULAMAZ: `top == null` → false. Bu satır oyunun kimliği.
## `true` yazmak Güzel Lucie'yi kolay bir Klondike türevine çevirirdi.
func _can_tab(moving: PlayingCard, top: PlayingCard) -> bool:
	if top == null:
		return false
	return moving.suit == top.suit and moving.rank == top.rank - 1


func pick_group(id: String, index: int) -> Array:
	if not id.begins_with("y"):
		return []
	var p := pile(id)
	if p.is_empty() or index != p.size() - 1:
		return []
	return [p.top().uid]


func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	if not from_id.begins_with("y"):
		return false
	var p := pile(from_id)
	if from_index != p.size() - 1:
		return false
	var moving := p.at(from_index)
	if moving == null:
		return false
	if to_id.begins_with("f"):
		return _can_found(moving, pile(to_id).top())
	if to_id.begins_with("y"):
		return to_id != from_id and _can_tab(moving, pile(to_id).top())
	return false


func on_tap(id: String, index: int) -> void:
	if id == "yeniden":
		yeniden_dagit()
		return
	if not id.begins_with("y"):
		return
	var p := pile(id)
	if p.is_empty() or index != p.size() - 1:
		return
	for i in 4:
		if do_move(id, index, "f%d" % i):
			return


## YENİDEN DAĞITIM: yelpazelerde kalan HER ŞEY toplanır, karıştırılır, yeniden
## üçerli dağıtılır. Temeller DOKUNULMAZ — oraya çıkmış kart oyundan çıkmıştır.
func yeniden_dagit() -> bool:
	if _kalan_hak <= 0 or _won:
		return false
	var havuz: Array = []
	for i in 18:
		var p := pile("y%d" % i)
		while not p.is_empty():
			havuz.append(p.pop())
	if havuz.is_empty():
		for i in 18:
			pile("y%d" % i).cards.clear()
		return false
	_snapshot()
	if _rng == null:
		_rng = Deck.make_rng(0)
	Deck.shuffle(havuz, _rng)
	_yelpazelere_dag(havuz)
	_kalan_hak -= 1
	_juice.play("stock", 0.86, -6.0)
	_moves += 1
	_after_move()
	return true


## Kalan dağıtım hakkı OYUNCUYA GÖRÜNMELİ. Yuvanın boş çerçevesi "kaç hak
## kaldı" demiyor; sayı olmadan oyuncu son hakkını farkında olmadan harcar.
func _process(delta: float) -> void:
	super._process(delta)
	if _stat_label:
		_stat_label.text += "   %s %d" % [tr("DAĞITIM"), _kalan_hak]


func is_won() -> bool:
	for i in 4:
		if pile("f%d" % i).size() != 13:
			return false
	return true
