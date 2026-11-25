extends SolitaireView
## AS YUKARI (Aces Up) — dört sütun, tek deste, TEMEL YOK.
##
## NEDEN KATALOĞA GİRDİ: buradaki on solitaire'in HEPSİ temel kurar (A'dan K'ya
## tırmanan dört öbek). As Yukarı tek başına bunu yapmaz — kazanmak için kartları
## ATARSIN. Bu, kataloğa yeni bir sayı değil yeni bir FİİL ekler.
##
## KURAL: her sütunun üst kartı görünür. Bir kartla AYNI TAKIMDAN ve ondan
## BÜYÜK bir kart başka bir sütunun tepesindeyse, küçük olan atılır. Boşalan
## sütuna herhangi bir üst kart taşınabilir. Deste bitip elde yalnız dört as
## kaldığında kazanılır (as en büyüktür, hiçbir zaman atılamaz).

var _atilan := 0

func game_key() -> String: return "asyukari"
func game_title() -> String: return "AS YUKARI"


func _metrics() -> void:
	CW = 96.0
	CH = 134.4
	GAP = 14.0
	MARGIN = 20.0
	TOP_Y = 44.0


func setup_piles() -> void:
	add_pile("stock", Pile.Type.STOCK, Vector2(MARGIN, TOP_Y))
	add_pile("cop", Pile.Type.FOUNDATION, Vector2(720.0 - MARGIN - CW, TOP_Y))
	var ty := TOP_Y + CH + 64.0
	var x0 := (720.0 - (4.0 * CW + 3.0 * GAP)) * 0.5
	for i in 4:
		# YELPAZE ŞART: sütunlar üst üste YIĞILIYORDU. Kural olarak yalnız üst
		# kart oynanır, yani yığmak "doğru"ydu — ama oyuncu bir sütunda üç mü
		# on üç mü kart olduğunu göremiyordu ve ekranın 600 pikseli boş
		# duruyordu. Derinlik, hangi sütuna kart bırakacağının tek ipucudur.
		add_pile("t%d" % i, Pile.Type.TABLEAU,
			Vector2(x0 + i * (CW + GAP), ty), 30.0, 30.0, true)


func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(false)
	Deck.shuffle(d, rng)
	for i in 4:
		var c: PlayingCard = d[i]
		c.face_up = true
		pile("t%d" % i).push(c)
	for i in range(4, d.size()):
		var c: PlayingCard = d[i]
		c.face_up = false
		pile("stock").push(c)


func deal_sequence() -> Array:
	var seq: Array = []
	for i in 4:
		seq.append({"id": "t%d" % i, "index": 0})
	return seq


func deal_source() -> Vector2:
	return origin("stock")


## AS EN BÜYÜKTÜR. Rütbe alanı 1..13 (1 = as) olduğu için as ham hâliyle en
## KÜÇÜK görünür; kural tersini söyler. Bu dönüşüm atlanırsa asların hepsi
## ilk turda atılır ve oyun kazanılamaz hâle gelir.
func _deger(c: PlayingCard) -> int:
	return 14 if c.rank == 1 else c.rank


func _atilabilir(c: PlayingCard, kendi: String) -> bool:
	for i in 4:
		var pid := "t%d" % i
		if pid == kendi:
			continue
		var ust := pile(pid).top()
		if ust != null and ust.suit == c.suit and _deger(ust) > _deger(c):
			return true
	return false


func _bos_var_mi(haric: String) -> bool:
	for i in 4:
		var pid := "t%d" % i
		if pid != haric and pile(pid).is_empty():
			return true
	return false


func pick_group(id: String, index: int) -> Array:
	if not id.begins_with("t"):
		return []
	var p := pile(id)
	if p.is_empty() or index != p.size() - 1:
		return []
	return [p.top().uid]


func can_drop(from_id: String, from_index: int, to_id: String) -> bool:
	if not from_id.begins_with("t"):
		return false
	var p := pile(from_id)
	if from_index != p.size() - 1:
		return false
	var moving := p.at(from_index)
	if moving == null:
		return false
	if to_id == "cop":
		return _atilabilir(moving, from_id)
	if to_id.begins_with("t"):
		return to_id != from_id and pile(to_id).is_empty()
	return false


func post_move(_from_id: String) -> void:
	_atilan = pile("cop").size()


func on_tap(id: String, index: int) -> void:
	if id == "stock":
		do_stock()
		return
	if not id.begins_with("t"):
		return
	var p := pile(id)
	if p.is_empty() or index != p.size() - 1:
		return
	# Dokunuş önce ATMAYI dener; atılamıyorsa boş sütuna taşır. Ters sıra
	# oyuncunun atabileceği kartı boşluğa gömerdi.
	if do_move(id, index, "cop"):
		return
	if _bos_var_mi(id) and p.size() > 1:
		for i in 4:
			var hedef := "t%d" % i
			if hedef != id and pile(hedef).is_empty():
				do_move(id, index, hedef)
				return


## DESTEDEN DAĞITIM: dört sütunun HEPSİNE birer kart — boş sütuna da. Boş
## sütunu atlamak oyuncuya kalıcı bir depo verir ve oyunu bozardı.
func do_stock() -> void:
	if pile("stock").is_empty():
		return
	_snapshot()
	for i in 4:
		if pile("stock").is_empty():
			break
		var c := pile("stock").pop()
		c.face_up = true
		pile("t%d" % i).push(c)
	_juice.play("stock", randf_range(0.98, 1.04), -6.0)
	_moves += 1
	_after_move()


func is_won() -> bool:
	return pile("cop").size() == 48
