extends SceneTree
## BUDALA: 36 kart dağıtımı, KOZ hiyerarşisi, as üstünlüğü ve saldırı sınırı.
##
## KRİTİK NOKTA — KOZ KURALI TEK YÖNLÜDÜR. "Koz her şeyi yener" diye yazmak
## kolaydır ve YANLIŞTIR: koza yalnız daha BÜYÜK koz cevap verir. Tek yönü
## kaçırmak savunanı yenilmez yapar. Ayrıca as burada 14'tür; rütbe alanında
## 1 olduğu için ham karşılaştırma asları en zayıf kart sanır.
##
## İkinci kritik nokta: saldırı sayısı savunanın ELİNİ AŞAMAZ. Aşarsa
## savunanın karşılaması matematiksel olarak imkânsız olur.

var _v: Node
var _f := 0
var _hata: Array[String] = []


func _initialize() -> void:
	_v = load("res://scenes/Budala.tscn").instantiate()
	root.add_child(_v)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game()
	var toplam: int = _v._el.size() + _v._bot.size() + _v._stok.size()
	_esit("deste 36", toplam, 36)
	_esit("senin elin 6", _v._el.size(), 6)
	_esit("bot eli 6", _v._bot.size(), 6)
	# 2-5 arası kart HİÇ olmamalı.
	var kucuk := 0
	for h in [_v._el, _v._bot, _v._stok]:
		for c in h:
			if c.rank >= 2 and c.rank <= 5:
				kucuk += 1
	_esit("2-5 arası kart yok", kucuk, 0)

	_esit("as 14", _v._deger(PlayingCard.new(1, 0)), 14)
	_esit("papaz 13", _v._deger(PlayingCard.new(13, 0)), 13)

	# KOZ = kupa (1). Maça (0) ve karo (2) kozsuz.
	_v._koz = 1
	_dogru("aynı takım büyük yener", _v._yener(_k(9, 0), _k(7, 0)))
	_yanlis("aynı takım küçük yenmez", _v._yener(_k(7, 0), _k(9, 0)))
	_yanlis("farklı kozsuz takım yenmez", _v._yener(_k(9, 2), _k(7, 0)))
	_dogru("koz kozsuzu yener", _v._yener(_k(6, 1), _k(13, 0)))
	_yanlis("kozsuz kozu YENMEZ", _v._yener(_k(13, 0), _k(6, 1)))
	_dogru("büyük koz kozu yener", _v._yener(_k(9, 1), _k(7, 1)))
	_yanlis("küçük koz kozu yenmez", _v._yener(_k(7, 1), _k(9, 1)))
	_dogru("as papazı yener", _v._yener(_k(1, 0), _k(13, 0)))
	_yanlis("papaz ası yenmez", _v._yener(_k(13, 0), _k(1, 0)))

	# ── SALDIRI SINIRI ───────────────────────────────────────────────────
	_v._saldiri = []
	_v._savunma = []
	_dogru("ilk saldırı serbest", _v._saldiri_serbest(_k(9, 0), 6))
	_v._saldiri = [_k(9, 0)]
	_v._savunma = [null]
	_dogru("masadaki rütbe eklenebilir", _v._saldiri_serbest(_k(9, 2), 6))
	_yanlis("masada olmayan rütbe eklenemez", _v._saldiri_serbest(_k(6, 2), 6))
	# Savunanın elinde 1 kart varsa ve 1 karşılanmamış saldırı varsa DUR.
	_yanlis("savunanın elini aşamaz", _v._saldiri_serbest(_k(9, 2), 1))

	if _hata.is_empty():
		print("[budala] PASS · 19 ölçüm")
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
