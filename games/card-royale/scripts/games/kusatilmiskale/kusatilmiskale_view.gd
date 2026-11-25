extends SolitaireView
## KUŞATILMIŞ KALE (Beleaguered Castle) — DESTE YOK, ŞANS YOK.
##
## NEDEN KATALOĞA GİRDİ: kataloğun on solitaire'inin dokuzunda bir deste ya da
## rezerv vardır; sıkışan oyuncu kart çevirip şansını dener. Burada 48 kartın
## tamamı ilk saniyeden açıktır ve bir daha kart gelmez. Oyun tamamen
## GÖRÜLEBİLİR — kaybetmek şansın değil sıralamanın sonucudur. Kataloğa eklenen
## şey bir tahta değil, bir DÜŞÜNME BİÇİMİ.
##
## KURAL: dört as başlangıçta temellere konur, temeller takımına göre A→K
## tırmanır. Sekiz sütunun her birinde altı kart açık durur. Sütunlarda TAKIM
## GÖZETİLMEZ: yalnız bir küçüğü bir büyüğün üstüne koyarsın. Boş sütuna her
## kart girer. Tek seferde tek kart taşınır.

func game_key() -> String: return "kusatilmiskale"
func game_title() -> String: return "KUŞATILMIŞ KALE"


func _metrics() -> void:
	CW = 80.0
	CH = 112.0
	GAP = 5.0
	MARGIN = 12.0
	TOP_Y = 26.0


func setup_piles() -> void:
	var fx0 := (720.0 - (4.0 * CW + 3.0 * 10.0)) * 0.5
	for i in 4:
		add_pile("f%d" % i, Pile.Type.FOUNDATION, Vector2(fx0 + i * (CW + 10.0), TOP_Y))
	var ty := TOP_Y + CH + 34.0
	var tx0 := (720.0 - (8.0 * CW + 7.0 * GAP)) * 0.5
	for i in 8:
		add_pile("t%d" % i, Pile.Type.TABLEAU,
			Vector2(tx0 + i * (CW + GAP), ty), 26.0, 26.0, true)


func deal_into(rng: RandomNumberGenerator) -> void:
	var d := Deck.standard(false)
	# ASLAR ÖNCE AYRILIR, SONRA KARIŞTIRILIR. Ters sıra (karıştır, sonra asları
	# ara) aynı sonucu verir ama tohumlu dağıtımı bozar: aynı tohum farklı
	# tahta üretirdi ve "aynı dağıtımı tekrar oyna" çalışmazdı.
	var kalan: Array = []
	for c in d:
		var pc: PlayingCard = c
		if pc.rank == 1:
			pc.face_up = true
			pile("f%d" % pc.suit).push(pc)
		else:
			kalan.append(pc)
	Deck.shuffle(kalan, rng)
	for i in kalan.size():
		var c2: PlayingCard = kalan[i]
		c2.face_up = true
		pile("t%d" % (i % 8)).push(c2)


func deal_sequence() -> Array:
	var seq: Array = []
	for c in 8:
		for i in pile("t%d" % c).size():
			seq.append({"id": "t%d" % c, "index": i})
	return seq


func deal_source() -> Vector2:
	return Vector2(360.0 - CW * 0.5, TOP_Y)


func _can_found(moving: PlayingCard, top: PlayingCard) -> bool:
	if top == null:
		return moving.rank == 1
	return moving.suit == top.suit and moving.rank == top.rank + 1


## SÜTUNDA TAKIM GÖZETİLMEZ — Klondike'ın renk kuralı burada YOKTUR. Bu ayrım
## oyunun tamamı: kural renk sorsaydı deste olmadan neredeyse hiç el
## kazanılamazdı.
func _can_tab(moving: PlayingCard, top: PlayingCard) -> bool:
	if top == null:
		return true
	return moving.rank == top.rank - 1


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
	if to_id.begins_with("f"):
		return _can_found(moving, pile(to_id).top())
	if to_id.begins_with("t"):
		return to_id != from_id and _can_tab(moving, pile(to_id).top())
	return false


func on_tap(id: String, index: int) -> void:
	if not id.begins_with("t"):
		return
	var p := pile(id)
	if p.is_empty() or index != p.size() - 1:
		return
	for i in 4:
		if do_move(id, index, "f%d" % i):
			return


func is_won() -> bool:
	for i in 4:
		if pile("f%d" % i).size() != 13:
			return false
	return true
