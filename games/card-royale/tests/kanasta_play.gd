extends SceneTree
## KANASTA PER KURALLARI VE PUANI. Çıkış 0 = PASS.
##
## NEDEN BÖYLE SINANIYOR: Kanasta'da bir peri geçersiz kılan üç ayrı sınır
## var (en az 3 kart, en az 2 DOĞAL, en çok 3 joker) ve üçü de sessizce
## gevşeyebilir. Joker sınırı kalkarsa oyuncu üç 2 ile per kurar; doğal
## sınırı kalkarsa jokerler tek başına kanasta yapar. İkisi de oyunu
## bitirir ama hiçbir hata mesajı vermez. Her sınırın KARŞI SINAMASI var.

var KN: Node                     # sahne örneği — statikler bunun üstünden çağrılır
var _f := 0
var _hata: Array[String] = []


func _initialize() -> void:
	KN = load("res://scenes/Kanasta.tscn").instantiate()
	root.add_child(KN)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	# ── kart değerleri ───────────────────────────────────────────────────
	_esit("as 20", KN.kart_puan(1), 20)
	_esit("iki 20", KN.kart_puan(2), 20)
	_esit("üç 5", KN.kart_puan(3), 5)
	_esit("yedi 5", KN.kart_puan(7), 5)
	_esit("sekiz 10", KN.kart_puan(8), 10)
	_esit("papaz 10", KN.kart_puan(13), 10)

	# ── kırmızı üç ───────────────────────────────────────────────────────
	_dogru("kupa 3 kırmızı", KN.kirmizi_uc(_k(3, 1)))
	_dogru("karo 3 kırmızı", KN.kirmizi_uc(_k(3, 2)))
	_yanlis("maça 3 kırmızı DEĞİL", KN.kirmizi_uc(_k(3, 0)))
	_yanlis("kupa 4 kırmızı üç DEĞİL", KN.kirmizi_uc(_k(4, 1)))

	# ── per geçerliliği ──────────────────────────────────────────────────
	_dogru("üç doğal", KN.per_gecerli([_k(13, 0), _k(13, 1), _k(13, 2)]))
	_dogru("iki doğal + joker", KN.per_gecerli([_k(13, 0), _k(13, 1), _k(2, 3)]))
	_yanlis("iki kart yetmez", KN.per_gecerli([_k(13, 0), _k(13, 1)]))
	_yanlis("tek doğal + iki joker", KN.per_gecerli([_k(13, 0), _k(2, 1), _k(2, 2)]))
	_yanlis("dört joker fazla", KN.per_gecerli(
		[_k(13, 0), _k(13, 1), _k(13, 2), _k(13, 3), _k(2, 0), _k(2, 1), _k(2, 2), _k(2, 3)]))
	_dogru("üç joker sınırda geçerli", KN.per_gecerli(
		[_k(13, 0), _k(13, 1), _k(13, 2), _k(13, 3), _k(2, 0), _k(2, 1), _k(2, 2)]))
	_yanlis("üçlerden per olmaz", KN.per_gecerli([_k(3, 0), _k(3, 1), _k(3, 3)]))
	_yanlis("karışık rütbe", KN.per_gecerli([_k(13, 0), _k(12, 1), _k(13, 2)]))

	# ── per puanı ────────────────────────────────────────────────────────
	_esit("üçlü papaz peri 30", KN.per_puan([_k(13, 0), _k(13, 1), _k(13, 2)]), 30)
	# yedi doğal papaz = 70 kart + 500 temiz kanasta
	var temiz: Array = []
	for i in 7:
		temiz.append(_k(13, i % 4))
	_esit("temiz kanasta 570", KN.per_puan(temiz), 570)
	# beş papaz + iki joker = 50 + 40 kart + 300 karışık kanasta
	var karisik: Array = [_k(13, 0), _k(13, 1), _k(13, 2), _k(13, 3), _k(13, 0),
		_k(2, 0), _k(2, 1)]
	_esit("karışık kanasta 390", KN.per_puan(karisik), 390)
	# KARŞI SINAMA: altı kart kanasta DEĞİLDİR, ikramiye almamalı.
	var alti: Array = []
	for i in 6:
		alti.append(_k(13, i % 4))
	_esit("altı kart ikramiyesiz 60", KN.per_puan(alti), 60)

	# ── SON KARTI PERLEMEK ELİ KİLİTLERDİ ────────────────────────────────
	# Tur "çek → perle → AT" ile biter. Elin perlerken boşalırsa atacak kart
	# kalmaz, `at()` reddeder, `ÇEK` de harcanmıştır — tahta donar. Kural
	# gereği bu hamle ancak İKİ KANASTAYLA (bitirirken) yapılabilir.
	KN.new_game()
	KN._acildi_p = true
	KN._cekti = true
	KN._perler = {}
	KN._el = [_k(13, 0), _k(13, 1), _k(13, 2)]
	KN._secili = [0, 1, 2]
	_yanlis("kanastasız son kart perlenemez", KN.per_kur())
	_esit("el bozulmadan duruyor", KN._el.size(), 3)

	# KARŞI SINAMA: iki kanasta varken AYNI hamle geçerli olmalı.
	var kn1: Array = []
	var kn2: Array = []
	for i in 7:
		kn1.append(_k(12, i % 4))
		kn2.append(_k(11, i % 4))
	KN._perler = {12: kn1, 11: kn2}
	KN._el = [_k(13, 0), _k(13, 1), _k(13, 2)]
	KN._secili = [0, 1, 2]
	_dogru("iki kanastayla son kart perlenir", KN.per_kur())

	if _hata.is_empty():
		print("[kanasta] PASS · 27 ölçüm")
		quit(0)
	else:
		for h in _hata:
			print("FAIL: " + h)
		quit(1)
	return true


func _k(r: int, s: int) -> PlayingCard:
	return PlayingCard.new(r, s, true)


func _esit(ad: String, gercek: int, beklenen: int) -> void:
	if gercek != beklenen:
		_hata.append("%s → %d, beklenen %d" % [ad, gercek, beklenen])


func _dogru(ad: String, v: bool) -> void:
	if not v:
		_hata.append("%s → false, beklenen true" % ad)


func _yanlis(ad: String, v: bool) -> void:
	if v:
		_hata.append("%s → true, beklenen false" % ad)
