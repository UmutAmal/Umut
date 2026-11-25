class_name OkeyDeck
extends RefCounted
## 106 taşlık Türk okeyi takımı: dağıtım, gösterge ve okey belirleme.

const TILE_COUNT := 106
const PLAYERS := 4

## Tam takımı üretir (karıştırılmamış).
##
## SAHTE OKEY SAYISI VARYANTA BAĞLI: "Jokersiz Okey" desteden ikisini de
## çıkarır (104 taş). Sabit 2 yazmak o varyantı imkânsız kılardı — kuralın
## tanımı desteyi değiştirmekten geçiyor.
static func build(sahte_okey := 2) -> Array:
	var tiles: Array = []
	for c in 4:
		for n in range(1, 14):
			for cp in 2:
				tiles.append(OkeyTile.new(c, n, cp, false))
	for i in maxi(sahte_okey, 0):
		tiles.append(OkeyTile.new(0, 0, i, true))   # sahte okey (yıldızlı taş)
	return tiles

static func shuffled(rng: RandomNumberGenerator, sahte_okey := 2) -> Array:
	var t := build(sahte_okey)
	for i in range(t.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = t[i]
		t[i] = t[j]
		t[j] = tmp
	return t

## Bir el dağıtır.
##
## KURAL: gösterge SAHTE OKEY OLAMAZ. Sahte okeyin rengi/sayısı yoktur, dolayısıyla
## ondan okey türetilemez. Gerçek oyunda gösterge çekilirken sahte okey gelirse
## taş geri konur ve yeniden çekilir. Bu ayrıntı atlanırsa el kilitlenir.
##
## DAĞITIM: başlayan oyuncu 15, diğerleri 14 taş alır. Başlayan ilk hamlede
## taş çekmez, doğrudan atar.
## EL BOYU VARYANTA BAĞLI: "Hızlı Okey" 11, "Sayı Okeyi" 12, klasik 14 taşla
## oynanır. Başlayan her zaman BİR FAZLA alır ve çekmeden atar.
static func deal(rng: RandomNumberGenerator, starter := 0, el_boyu := 14,
		sahte_okey := 2) -> Dictionary:
	var pool := shuffled(rng, sahte_okey)
	var indicator: OkeyTile = null
	for i in pool.size():
		if not (pool[i] as OkeyTile).is_false_joker:
			indicator = pool.pop_at(i)
			break
	var hands: Array = []
	for p in PLAYERS:
		hands.append([])
	for p in PLAYERS:
		var n: int = (el_boyu + 1) if p == starter else el_boyu
		for _i in n:
			hands[p].append(pool.pop_back())
	return {"hands": hands, "stock": pool, "indicator": indicator, "starter": starter}

## Göstergeye karşılık gelen okey taşının yüzü (renk + sayı).
static func okey_face(indicator: OkeyTile) -> Dictionary:
	if indicator == null:
		return {}
	return {"color": indicator.color,
			"number": 1 if indicator.number >= 13 else indicator.number + 1}
