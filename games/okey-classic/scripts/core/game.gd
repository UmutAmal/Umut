class_name OkeyGame
extends RefCounted
## OKEY OYUN DURUMU — saf model (düğümsüz, sahnesiz, çizimsiz).
##
## ── MOTOR ARTIK "KLASİK + 101" DEĞİL, KURAL YÜRÜTÜCÜSÜ ─────────────────────
##
## İki varyant `if variant == OKEY_101` zinciriyle taşınabiliyordu. On altı
## varyantta o zincir okunmaz hâle gelir: her yeni kural motorun dağıtımına,
## bitişine, puanlamasına ve arayüzüne ayrı ayrı dokunmayı gerektirirdi.
## Bu dosya artık `data/content/varyantlar.json` içindeki KURAL SÖZLÜĞÜNÜ okur
## ve TEK YOL izler. Varyant eklemek veri eklemekten ibarettir.
##
## `variant` alanı KATALOG İNDEKSİDİR (0 = Klasik, 1 = 101). Eski kayıtlarda
## `okey_variant` 0/1 yazıyor ve `Variant` sabitleri o iki değere denk gelmeye
## devam ediyor — sırayı bozmak oyuncunun seçimini sessizce başka bir oyuna
## çevirirdi.
##
## ── EL MUTLAKA BİTER ───────────────────────────────────────────────────────
## Yığın biterse el berabere kapanır. Ama yığın BİTMEYEBİLİR: dört oyuncu da
## her turda soldakinin attığını alırsa yığından hiç taş eksilmez ve el sonsuza
## kadar sürer. Gerçek masada olmaz, kodda olur. `TUR_SINIRI` bu deliği kapatır
## ve el bitişini KANITLANABİLİR yapar (bkz. `tests/varyant_test.gd`).
##
## AĞ HAZIRLIĞI (v1.1): tüm durum bu sınıfta ve serileştirilebilir (`to_dict`).
## Görünüm katmanı yalnız okur.

## GERİYE UYUM: eski çağrılar (`OkeyGame.Variant.NORMAL`) katalog indeksidir.
enum Variant { NORMAL, OKEY_101 }
enum Phase { DRAW, DISCARD, FINISHED }

## KLASİK/101 SABİTLERİ — eski çağrılar ve testler bunları okuyor. Motorun
## kendisi ARTIK BUNLARI KULLANMAZ; kural sözlüğünden okur. Sabitleri silmek
## dört dosyayı birden bozardı, tutmanın maliyeti yok.
const OPEN_THRESHOLD := 101       # 101 Okey'de seriden açılma barajı
const PAIR_OPEN := 5              # 101 Okey'de çiftten açılma eşiği
const PAIR_FINISH := 8            # 101 Okey'de çiftten bitirme eşiği
const NOT_OPENED_PENALTY := 202
const WINNER_BONUS := -101
const JOKER_PENALTY := 25
const ELIMINATION := 101
const HAND_SIZE := 14

## SONSUZ EL KORUMASI. 600 tur = oyuncu başına 150 hamle; en uzun gerçek el
## (48 taşlık yığın) 48 turda biter, yani sınır normal oyuna ASLA değmez.
## Boşta kalan ölçüt olmasın diye test bu sayacın gerçekten dolup dolmadığını
## ayrıca raporlar.
const TUR_SINIRI := 600

var variant: int = Variant.NORMAL   # KATALOG İNDEKSİ
var kural: Dictionary = {}          # o varyantın kural seti
var el_no := 0                      # kaçıncı el (sözleşme sırası buradan)
var hands: Array = []             # 4 × Array[OkeyTile]
var stock: Array = []             # kalan taşlar
var discards: Array = []          # 4 × Array[OkeyTile] — her oyuncunun attıkları
var melds: Array = []             # 4 × Array[Array[OkeyTile]] — masaya açılan perler
var opened: Array = [false, false, false, false]
## AÇILIŞ TÜRÜ — "" açılmamış · "seri" barajı puanla · "cift" çiftle.
## Tür önemlidir: çiftten açan oyuncu çiftten bitirmek zorundadır ve cezası
## farklı hesaplanır. Tek bir `opened` bayrağı bu ayrımı taşıyamaz.
var open_kind: Array = ["", "", "", ""]
var indicator: OkeyTile
var turn := 0
var phase: int = Phase.DRAW
var winner := -1
var scores := [0, 0, 0, 0]
## EL NASIL BİTTİ — "per" · "cift" · "vurus" · "tas" (elde taş kalmadı) ·
## "yigin" (yığın tükendi, berabere) · "sinir" (tur sınırı). Test bunu okuyup
## "el gerçekten bitti mi" sorusunu yanıtlıyor; "çökmedi" ile "bitti" aynı şey
## değildir.
var bitis := ""
var tur_sayaci := 0
var _son_atilan: OkeyTile = null
var _rng := RandomNumberGenerator.new()

## Yeni el kur. `var_` KATALOG İNDEKSİDİR; `el_no_` sözleşmeli varyantlarda
## kaçıncı el olduğunu söyler (Kontrat Okeyi her elde başka per ister).
func setup(seed_value: int, var_: int = Variant.NORMAL, starter := 0,
		el_no_ := 0) -> void:
	variant = var_
	kural = OkeyVaryant.kural(var_)
	el_no = el_no_
	_rng.seed = seed_value
	var d := OkeyDeck.deal(_rng, starter, el_boyu(), _i("sahte_okey", 2))
	hands = d["hands"]
	stock = d["stock"]
	indicator = d["indicator"]
	discards = [[], [], [], []]
	melds = [[], [], [], []]
	opened = [false, false, false, false]
	open_kind = ["", "", "", ""]
	turn = starter
	# BAŞLAYAN BİR FAZLA TAŞ ALIR VE ÇEKMEDEN ATAR — ilk hamlede DRAW atlanır.
	phase = Phase.DISCARD
	winner = -1
	bitis = ""
	tur_sayaci = 0
	_son_atilan = null

# ── KURAL OKUMA KAPILARI ─────────────────────────────────────────────────────
#
# TEK KAPI OLMASI ŞART. İki ayrı yerde varsayılan yazılsaydı biri unutulur ve
# kural sessizce başka bir varyantınki olurdu — bu depoda tam bu sınıf hata
# (test tüketiciden gevşek) daha önce arenaları sessizce boş bıraktı.

func _i(alan: String, varsayilan: int) -> int:
	return int(kural.get(alan, varsayilan))

func _b(alan: String, varsayilan: bool) -> bool:
	return bool(kural.get(alan, varsayilan))

func el_boyu() -> int:
	return _i("el_boyu", HAND_SIZE)

## Bu varyantta okey taşı VAR MI? Kör Okey'de gösterge okey türetmez; yalnız
## sahte okeyler jokerdir. `is_joker` göstergeye baktığı için gösterge yerine
## NULL vermek doğru davranışı kendiliğinden verir.
func joker_ref() -> OkeyTile:
	return indicator if _b("okey_var", true) else null

## `meld.gd`'nin beklediği per tanımı. Sözleşme O ELİN sırasına göre çözülür.
func meld_kural() -> Dictionary:
	var k := {
		"el_boyu": el_boyu(),
		"seri_var": _b("seri_var", true),
		"kume_var": _b("kume_var", true),
		"sarma": _b("sarma", true),
		"min_per": _i("min_per", 3),
		"per_bitis": _b("per_bitis", true),
		"cift_bitis": _i("cift_bitis", 0),
		"joker_cezasi": _i("joker_cezasi", JOKER_PENALTY),
	}
	var kont: Array = kural.get("kontrat", []) as Array
	if kont.size() > 0:
		k["kontrat_el"] = (kont[el_no % kont.size()] as Array).duplicate()
	return k

func acilis_baraji() -> int:
	return _i("acilis_baraji", 0)

func cift_acilis() -> int:
	return _i("cift_acilis", 0)

## Bu varyantta masaya açma diye bir şey var mı? (arayüz düğmelerini bu belirler)
func acilis_var() -> bool:
	return acilis_baraji() > 0 or cift_acilis() > 0

func isleme_var() -> bool:
	return _b("isleme", false)

func sonradan_acma_var() -> bool:
	return _b("sonradan_acma", false)

func varyant_ad() -> String:
	return String(kural.get("ad", "Klasik Okey"))

## Sol komşunun attığı taş (o oyuncunun alabileceği taş).
func left_discard(player: int) -> OkeyTile:
	var left := (player + 3) % 4
	var d: Array = discards[left]
	return d[-1] if d.size() > 0 else null

## Yığından çek.
func draw_stock(player: int) -> bool:
	if phase != Phase.DRAW or turn != player or stock.is_empty():
		return false
	hands[player].append(stock.pop_back())
	phase = Phase.DISCARD
	return true

## Soldakinin attığını al.
func draw_discard(player: int) -> bool:
	if phase != Phase.DRAW or turn != player:
		return false
	var left := (player + 3) % 4
	if (discards[left] as Array).is_empty():
		return false
	hands[player].append((discards[left] as Array).pop_back())
	phase = Phase.DISCARD
	return true

## Taş at ve sırayı devret. El biterse `winner` dolar.
func discard(player: int, index: int) -> bool:
	if phase != Phase.DISCARD or turn != player:
		return false
	var h: Array = hands[player]
	if index < 0 or index >= h.size():
		return false
	var t: OkeyTile = h.pop_at(index)
	(discards[player] as Array).append(t)
	_son_atilan = t
	# KAZANMA KONTROLÜ ATIŞTAN SONRA: elde tam `el_boyu` taş kalmalı ve o el
	# varyantın bitiş koşulunu sağlamalı.
	if h.size() == el_boyu() and _may_finish(player, h):
		winner = player
		phase = Phase.FINISHED
		bitis = "vurus" if _i("vurus_esigi", 0) > 0 else (
			"cift" if String(open_kind[player]) == "cift" else "per")
		_score()
		return true
	turn = (player + 1) % 4
	phase = Phase.DRAW
	tur_sayaci += 1
	# YIĞIN BİTTİ: el berabere kapanır (Türk okeyinde standart).
	if stock.is_empty():
		phase = Phase.FINISHED
		bitis = "yigin"
		_score()
		return true
	# SONSUZ EL KORUMASI — bkz. dosya başlığı.
	if tur_sayaci >= TUR_SINIRI:
		phase = Phase.FINISHED
		bitis = "sinir"
		_score()
	return true

## Bu oyuncu bu elle bitirebilir mi?
##
## Üç bitiş yolu var ve varyant hangisinin açık olduğunu söyler:
##   VURUŞ  : perlere girmeyen artık eşiğin altında (tam perlenme şart değil)
##   ÇİFT   : çiftten açan oyuncu N çifte ulaşınca biter
##   PER    : el, varyantın per tanımına göre bölünüyor
func _may_finish(player: int, h: Array) -> bool:
	var esik := _i("vurus_esigi", 0)
	if esik > 0:
		return OkeyMeld.artik_degeri(h, joker_ref(), meld_kural()) <= esik
	# AÇILMADAN BİTİRİLEMEZ (101 ailesi ve Masa Okeyi). Bu kural EKSİK OLSAYDI
	# iki şeyi birden bozardı: 101'in tüm mekaniği masaya açmak üzerine kurulu,
	# ve eller kimse açılamadan biterdi.
	if _b("acilma_sart", false) and not bool(opened[player]):
		return false
	if String(open_kind[player]) == "cift":
		return can_finish_pairs(player)
	return OkeyMeld.can_finish(h, joker_ref(), meld_kural())

## AÇILMA — masaya per serme. Toplam baraj altındaysa reddedilir ve taşlar elde
## kalır (kural: eksik açılış yapılamaz, geri alınamaz).
func open_melds(player: int, groups: Array) -> bool:
	var baraj := acilis_baraji()
	if baraj <= 0 or opened[player]:
		return false
	var mk := meld_kural()
	var total := 0
	for g in groups:
		if not OkeyMeld.is_valid_meld(g, joker_ref(), mk):
			return false
		total += meld_value(g)
	if total < baraj:
		return false
	for g in groups:
		_eli_dus(player, g)
		(melds[player] as Array).append(g)
	opened[player] = true
	open_kind[player] = "seri"
	return true

## SONRADAN AÇMA — açıldıktan sonra yeni per serme (151, Masa, 500 Okey).
##
## Barajdan farkı: tek per yeter, puan aranmaz. Bu yol kapalıyken oyuncu
## açılıştan sonra elini yalnız İŞLEYEREK eritebilir; açıkken masa büyür.
func lay_meld(player: int, group: Array) -> bool:
	if not sonradan_acma_var() or not bool(opened[player]):
		return false
	if not OkeyMeld.is_valid_meld(group, joker_ref(), meld_kural()):
		return false
	_eli_dus(player, group)
	(melds[player] as Array).append(group)
	if (hands[player] as Array).is_empty():
		winner = player
		phase = Phase.FINISHED
		bitis = "tas"
		_score()
	return true

## Verilen taşları oyuncunun elinden düşür (anahtar eşleşmesiyle, birer kez).
func _eli_dus(player: int, group: Array) -> void:
	var h: Array = hands[player]
	for t in group:
		for i in h.size():
			if (h[i] as OkeyTile).key() == (t as OkeyTile).key():
				h.remove_at(i)
				break

## İŞLEME — açılmış bir pere taş ekleme.
##
## KURAL: yalnız KENDİSİ AÇILMIŞ oyuncu işleyebilir. Hedef per kimin olursa olsun
## (kendi ya da rakip) eklenebilir; eklenen taş perin geçerliliğini bozmamalıdır.
## Bu, 101 ailesini Klasik Okey'den ayıran asıl mekaniktir: açıldıktan sonra oyun
## "kendi elini kur" olmaktan çıkıp "masayı kullan" oyununa döner.
func add_to_meld(player: int, owner: int, meld_index: int, hand_index: int) -> bool:
	if not isleme_var() or not opened[player]:
		return false
	if phase != Phase.DISCARD or turn != player:
		return false
	var owner_melds: Array = melds[owner]
	if meld_index < 0 or meld_index >= owner_melds.size():
		return false
	var h: Array = hands[player]
	if hand_index < 0 or hand_index >= h.size():
		return false
	var group: Array = (owner_melds[meld_index] as Array).duplicate()
	group.append(h[hand_index])
	if not OkeyMeld.is_valid_meld(group, joker_ref(), meld_kural()):
		return false
	(owner_melds[meld_index] as Array).append(h.pop_at(hand_index))
	# TAŞLARI BİTİREN KAZANIR: masa oyununda el, taş atmadan da bitebilir.
	if h.is_empty():
		winner = player
		phase = Phase.FINISHED
		bitis = "tas"
		_score()
	return true

## ÇİFTTEN AÇMA — barajın ikinci yolu.
##
## Seriden açmak puan ister; çiftten açmak en az `cift_acilis` ÇİFT ister.
## Çift = birebir aynı iki taş (aynı renk, aynı sayı). Joker bir çifti tamamlar.
func open_pairs(player: int, pairs: Array) -> bool:
	var esik := cift_acilis()
	if esik <= 0 or opened[player]:
		return false
	if pairs.size() < esik:
		return false
	for pr in pairs:
		if not _is_pair(pr):
			return false
	for pr in pairs:
		_eli_dus(player, pr)
		(melds[player] as Array).append(pr)
	opened[player] = true
	open_kind[player] = "cift"
	return true

## İki taş geçerli bir çift mi? Joker eşi tamamlayabilir.
func _is_pair(pr: Array) -> bool:
	if pr.size() != 2:
		return false
	var a := pr[0] as OkeyTile
	var b := pr[1] as OkeyTile
	var jr := joker_ref()
	var ja: bool = a.is_joker(jr)
	var jb: bool = b.is_joker(jr)
	if ja or jb:
		return true                      # joker eşi tamamlar (iki joker de çift)
	return a.color == b.color and a.number == b.number

## ÇİFTTEN BİTİRME — `acan_cift_bitis` çift gerekir.
## Perlerle bitirme yolunu KULLANAMAZ; iki yolu karıştırmak oyunu bozar.
func can_finish_pairs(player: int) -> bool:
	var count := 0
	for g in melds[player]:
		if _is_pair(g):
			count += 1
	count += OkeyMeld.cift_sayisi(hands[player], joker_ref())
	return count >= _i("acan_cift_bitis", PAIR_FINISH)

## Bir perin puanı. JOKER, YERİNE GEÇTİĞİ TAŞIN değerini alır — bu yüzden per
## bütünüyle değerlendirilir, taş taş değil.
func meld_value(group: Array) -> int:
	var jr := joker_ref()
	var normal: Array = []
	var jokers := 0
	for t in group:
		if (t as OkeyTile).is_joker(jr):
			jokers += 1
		else:
			normal.append(t)
	if normal.is_empty():
		return 0
	var total := 0
	for t in normal:
		total += (t as OkeyTile).number
	# küme ise joker aynı sayıyı alır; seri ise eksik halkaların değeri
	var is_group := true
	var first_num: int = (normal[0] as OkeyTile).number
	for t in normal:
		if (t as OkeyTile).number != first_num:
			is_group = false
			break
	if is_group:
		total += jokers * first_num
	else:
		# seride joker, dizideki boşluğun değerini alır
		var nums: Array = []
		for t in normal:
			nums.append((t as OkeyTile).number)
		nums.sort()
		var missing: Array = []
		for n in range(nums[0], nums[-1] + 1):
			if not nums.has(n):
				missing.append(n)
		for i in mini(jokers, missing.size()):
			total += int(missing[i])
		var extra: int = jokers - missing.size()
		# artan joker diziyi yukarı uzatır
		for i in maxi(extra, 0):
			total += mini(nums[-1] + i + 1, 13)
	return total

## Elde kalan taşların ceza değeri (joker ayrı fiyatlanır).
func _el_degeri(player: int) -> int:
	var jr := joker_ref()
	var v := 0
	for t in hands[player]:
		var ot := t as OkeyTile
		v += _i("joker_cezasi", JOKER_PENALTY) if ot.is_joker(jr) else ot.number
	return v

## ── PUANLAMA — DÖRT KİP ────────────────────────────────────────────────────
##
## Puanlama kipini varyant seçer. Kip başına AYRI fonksiyon olması şart: tek
## fonksiyonda dallandırmak "hangi alan hangi kipte anlamlı" sorusunu görünmez
## yapar ve tanımsız duruma düşmeyi kolaylaştırır.
func _score() -> void:
	match String(kural.get("puanlama", "el")):
		"ceza":
			_score_ceza()
		"vurus":
			_score_vurus()
		"acilan":
			_score_acilan()
		_:
			_score_el()

## EL KİPİ (Klasik ailesi): kazanan bir el yazar. OKEYİ ATARAK bitirdiyse
## `okey_carpani` kadar. Okeysiz varyantlarda (Kör, Jokersiz) çarpan 1'dir ve
## zaten okey taşı olmadığı için koşul hiç sağlanmaz — iki taraftan da tutarlı.
func _score_el() -> void:
	if winner < 0:
		return
	var carpan := 1
	if _son_atilan != null and _b("okey_var", true) \
			and _son_atilan.is_okey(indicator):
		carpan = maxi(_i("okey_carpani", 1), 1)
	scores[winner] += carpan

## CEZA KİPİ (101 ailesi + Masa Okeyi): amaç puanı DÜŞÜK tutmaktır.
##   · kazananın puanından `kazanan_bonusu` düşülür (negatif değer)
##   · hiç açmamış oyuncu elindeki taşlara BAKILMAKSIZIN `acmayan_cezasi` alır —
##     açılmayı zorlayan asıl baskı budur
##   · çiftten açan `cift_carpani` kat ceza alır
##   · elde kalan joker `joker_cezasi` sayılır
##
## BERABERE (yığın ya da tur sınırı): kimse puan almaz. Tanımsız değil, SIFIR —
## ceza yazmak kazananı olmayan bir eli cezalandırmak olurdu.
func _score_ceza() -> void:
	if winner < 0:
		return
	scores[winner] += _i("kazanan_bonusu", 0)
	for p in 4:
		if p == winner:
			continue
		if not bool(opened[p]):
			scores[p] += _i("acmayan_cezasi", 0)
			continue
		var v := _el_degeri(p)
		if String(open_kind[p]) == "cift":
			v *= maxi(_i("cift_carpani", 1), 1)
		scores[p] += v

## VURUŞ KİPİ: vuran, rakiplerin artık toplamından kendi artığını düşerek yazar.
## TAM VURUŞ (artık 0) iki katı yazar. Puan negatife düşmez — vurmak asla
## cezalandırmaz, yoksa kural oyuncuyu kendi hakkını kullanmamaya iterdi.
func _score_vurus() -> void:
	if winner < 0:
		return
	var mk := meld_kural()
	var jr := joker_ref()
	var kendi := OkeyMeld.artik_degeri(hands[winner], jr, mk)
	var toplam := 0
	for p in 4:
		if p != winner:
			toplam += OkeyMeld.artik_degeri(hands[p], jr, mk)
	var kazanc := toplam - kendi
	if kendi == 0:
		kazanc *= 2
	scores[winner] += maxi(kazanc, 0)

## AÇILAN KİPİ (500 Okey): masaya koyduğun puandır. El bitince herkesin masası
## yazılır, eli düşülür; bitiren ayrıca `bitiren_bonusu` alır.
##
## BERABEREDE DE ÇALIŞIR: yığın bitse bile masaya konan perler kazanılmıştır.
## Bu kipte beraberenin "hiçbir şey olmadı" demesi masaya oynamayı anlamsız
## kılardı.
func _score_acilan() -> void:
	for p in 4:
		var v := 0
		for g in melds[p]:
			v += meld_value(g)
		v -= _el_degeri(p)
		if p == winner:
			v += _i("bitiren_bonusu", 0)
		scores[p] += v

## Ceza toplamı eleme sınırına ulaşan oyuncular. Eleme kapalıysa boş döner.
func eliminated() -> Array:
	var sinir := _i("eleme", 0)
	var out: Array = []
	if sinir <= 0:
		return out
	for p in 4:
		if int(scores[p]) >= sinir:
			out.append(p)
	return out

func _en_yuksek() -> int:
	var m: int = int(scores[0])
	for p in 4:
		m = maxi(m, int(scores[p]))
	return m

## Maç bitti mi? Bitiş koşulu puanlama kipine göre değişir; HER KİPTE TANIMLI
## olması şart — tanımsız bir bitiş oyunu sonsuz maça sokar.
func match_over() -> bool:
	if _i("eleme", 0) > 0:
		return eliminated().size() >= 3
	match String(kural.get("puanlama", "el")):
		"vurus", "acilan":
			return _en_yuksek() >= _i("hedef_puan", 500)
		"ceza":
			return el_no + 1 >= _i("hedef_el", 5)
		_:
			return _en_yuksek() >= _i("hedef_el", 5)

## Kayıt/ağ için serileştirme.
func to_dict() -> Dictionary:
	return {
		"variant": variant, "el_no": el_no, "turn": turn, "phase": phase,
		"winner": winner, "bitis": bitis, "tur_sayaci": tur_sayaci,
		"scores": scores.duplicate(), "opened": opened.duplicate(),
		"open_kind": open_kind.duplicate(),
		"indicator": _tk(indicator),
		"hands": hands.map(func(h): return h.map(_tk)),
		"stock": stock.map(_tk),
		"discards": discards.map(func(d): return d.map(_tk)),
		"melds": melds.map(func(m): return m.map(func(g): return g.map(_tk))),
	}

static func _tk(t) -> String:
	return "" if t == null else (t as OkeyTile).key()


## Kayıttan / ağdan gelen durumu geri yükler.
##
## SİMETRİ ŞARTI: `to_dict` ile birebir eş olmalı. Bir alan unutulursa oyun sessizce
## yanlış durumdan devam eder — bu yüzden `save_test.gd` iki yönü de karşılaştırır.
## KURAL SETİ KAYDA YAZILMAZ, İNDEKSTEN YENİDEN YÜKLENİR: kuralı kayda gömmek
## sürüm güncellemesinde eski kuralı dondururdu.
func from_dict(d: Dictionary) -> bool:
	if not d.has("hands") or not d.has("stock"):
		return false
	variant = int(d.get("variant", Variant.NORMAL))
	kural = OkeyVaryant.kural(variant)
	el_no = int(d.get("el_no", 0))
	turn = int(d.get("turn", 0))
	phase = int(d.get("phase", Phase.DRAW))
	winner = int(d.get("winner", -1))
	bitis = String(d.get("bitis", ""))
	tur_sayaci = int(d.get("tur_sayaci", 0))
	scores = (d.get("scores", [0, 0, 0, 0]) as Array).duplicate()
	opened = (d.get("opened", [false, false, false, false]) as Array).duplicate()
	open_kind = (d.get("open_kind", ["", "", "", ""]) as Array).duplicate()
	indicator = OkeyTile.from_key(String(d.get("indicator", "")))
	hands = []
	for h in d["hands"]:
		hands.append((h as Array).map(func(k): return OkeyTile.from_key(String(k))))
	stock = (d["stock"] as Array).map(func(k): return OkeyTile.from_key(String(k)))
	discards = []
	for dd in d.get("discards", [[], [], [], []]):
		discards.append((dd as Array).map(func(k): return OkeyTile.from_key(String(k))))
	melds = []
	for m in d.get("melds", [[], [], [], []]):
		melds.append((m as Array).map(func(g): return (g as Array).map(
			func(k): return OkeyTile.from_key(String(k)))))
	return true
