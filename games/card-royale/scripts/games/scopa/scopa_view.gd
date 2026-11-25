extends CardGameBase
## SCOPA — 40 kart, masadan TOPLAMA ile yakalama; 11 puana ilk ulaşan kazanır.
##
## NEDEN KATALOĞA GİRDİ: kataloğun yakalama oyunu Pişti'dir ve orada kural
## tektir — üstteki kartın AYNISINI at, al. Scopa'da yakalama bir ARİTMETİK
## işidir: attığın kartın değeri masadaki BİRDEN ÇOK kartın toplamına eşitse
## hepsini birden alırsın. Aynı elden farklı toplamlar çıkar ve hangisini
## alacağın gerçek bir karardır. Kataloğa eklenen şey yeni bir deste değil,
## yeni bir SORU.
##
## KURAL: 8/9/10'suz 40 kart. Değerler A=1…7=7, J=8, K=9, As=10 sırasıyla
## resimlerde 8-9-10. Elde 3 kart, masada 4 kart. Attığın kart masadaki bir
## kartın DEĞERİNE eşitse onu alırsın — bu durumda toplam alınamaz. Değilse
## ve birkaç kartın TOPLAMINA eşitse hepsini alırsın. Hiçbiri değilse kart
## masada kalır. Masayı boşaltmak SCOPA'dır, anında 1 puan.
##
## EL SONU PUANI: en çok kart 1 · en çok karo 1 · karo 7'si 1 · primiera 1 ·
## her scopa 1. Kalan masa kartları SON ALANA yazılır.

const CW := 84.0
const CH := 118.0
const HEDEF := 11

## Primiera değerleri — kâğıt oyunundaki sabit çizelge. Sezgisel değildir
## (7 en yüksek, as ikinci) ve "rütbeye göre" hesaplamak yanlış puan verir.
const PRIMIERA := {7: 21, 6: 18, 1: 16, 5: 15, 4: 14, 3: 13, 2: 12,
	8: 10, 9: 10, 10: 10}

var _stok: Array = []
var _el: Array = []
var _bot: Array = []
var _masa: Array = []
var _aldigim: Array = []
var _bot_aldi: Array = []
var _secili: Array = []       # masa indeksleri
var _scopa_p := 0
var _scopa_b := 0
var _puan_p := 0
var _puan_b := 0
var _son_alan := "p"
var _sira := "p"
var _bitti := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _sayac: Label


func _ready() -> void:
	_chrome("SCOPA")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 336), Vector2(720, 56), 28, Color("#FFE07A"))
	_sayac = label(_bar, "", Vector2(0, alt_y(1032)), Vector2(720, 40), 24, Color("#CDE6C4"))
	button("YENİ", Vector2(270, alt_y(1104)), Vector2(180, 74), func(): new_game())
	new_game()


## 8-9-10 ÇIKARILIR: 40 kartlık İtalyan destesi böyle kurulur. 52 kartla
## oynamak toplamları bozar — 10'lu bir kart hem "10" hem "K" olurdu.
func _deste40() -> Array:
	var out: Array = []
	for c in Deck.standard(false):
		var pc: PlayingCard = c
		if pc.rank < 8 or pc.rank > 10:
			out.append(pc)
	return out


## Resimli kartlar 8-9-10 sayılır; rütbe alanı 11-12-13 olduğu için üç düşer.
func _deger(c: PlayingCard) -> int:
	return c.rank if c.rank <= 7 else c.rank - 3


func new_game() -> void:
	var d := _deste40()
	Deck.shuffle(d, _rng)
	_masa = d.slice(0, 4)
	_stok = d.slice(4, d.size())
	for c in _masa:
		c.face_up = true
	_aldigim = []
	_bot_aldi = []
	_secili = []
	_scopa_p = 0
	_scopa_b = 0
	_puan_p = 0
	_puan_b = 0
	_son_alan = "p"
	_sira = "p"
	_bitti = false
	_el_dagit()
	_msg = tr("SEN OYNA")
	_render()


func _el_dagit() -> void:
	_el = []
	_bot = []
	for i in 3:
		if not _stok.is_empty():
			var a: PlayingCard = _stok.pop_back()
			a.face_up = true
			_el.append(a)
		if not _stok.is_empty():
			var b: PlayingCard = _stok.pop_back()
			b.face_up = false
			_bot.append(b)


## Masadan verilen değere eşit TOPLAMI olan kart kümelerini bulur.
## Kombinasyon sayısı masadaki kart sayısıyla üstel büyür ama masa pratikte
## 10 kartı geçmez (2^10 = 1024) — sıralamayı yavaşlatmaz.
func _toplamlar(hedef: int) -> Array:
	var n := _masa.size()
	var cozumler: Array = []
	for maske in range(1, 1 << n):
		var t := 0
		var kume: Array = []
		for i in n:
			if maske & (1 << i):
				t += _deger(_masa[i])
				kume.append(i)
		if t == hedef:
			cozumler.append(kume)
	return cozumler


## TEK KART EŞLEŞMESİ TOPLAMI EZER — kuralın en çok atlanan yeri. Eşit değerde
## tek kart varken toplam almak, oyuncuya masayı istediği gibi süpürme imkânı
## verir ve Scopa'yı bozar.
func _tek_esler(hedef: int) -> Array:
	var out: Array = []
	for i in _masa.size():
		if _deger(_masa[i]) == hedef:
			out.append(i)
	return out


func _yakala(kart: PlayingCard, indeksler: Array, kim: String) -> void:
	indeksler = indeksler.duplicate()
	indeksler.sort()
	indeksler.reverse()
	var kova: Array = _aldigim if kim == "p" else _bot_aldi
	for i in indeksler:
		kova.append(_masa[i])
		_masa.remove_at(i)
	kart.face_up = true
	kova.append(kart)
	_son_alan = kim
	if _masa.is_empty() and not (_el.is_empty() and _bot.is_empty() and _stok.is_empty()):
		# SCOPA: masayı boşaltmak anında puandır — ama son elin son kartı
		# masayı boşaltırsa scopa SAYILMAZ (kâğıt kuralı).
		if kim == "p":
			_scopa_p += 1
		else:
			_scopa_b += 1
		_juice.play("win", 1.1, -4.0)


func oyna(i: int) -> bool:
	if _bitti or _sira != "p" or i < 0 or i >= _el.size():
		return false
	var c: PlayingCard = _el[i]
	var d := _deger(c)
	var tekler := _tek_esler(d)
	var alinan: Array = []
	if not tekler.is_empty():
		# Oyuncu bir tek kart seçtiyse onu, seçmediyse ilkini al.
		alinan = [tekler[0]]
		for s in _secili:
			if tekler.has(s):
				alinan = [s]
				break
	else:
		var cozumler := _toplamlar(d)
		if not cozumler.is_empty():
			alinan = cozumler[0]
			# Seçim yapıldıysa ve geçerliyse ona saygı duy: hangi toplamın
			# alınacağı oyuncunun kararıdır, oyunun asıl sorusu budur.
			for z in cozumler:
				var ayni: bool = z.size() == _secili.size()
				if ayni:
					for k in z:
						if not _secili.has(k):
							ayni = false
							break
				if ayni:
					alinan = z
					break
			for z in cozumler:
				if z.size() < alinan.size() and _secili.is_empty():
					alinan = z
	_el.remove_at(i)
	if alinan.is_empty():
		c.face_up = true
		_masa.append(c)
		_juice.play("place", 0.96, -5.0)
	else:
		_yakala(c, alinan, "p")
		_juice.play("place", 1.08, -4.0)
	_secili = []
	_sira = "b"
	_render()
	_bot_oyna()
	return true


## Bot önce YAKALAYAN kartı arar, en çoğunu alanı seçer; hiçbiri yoksa en
## düşük değerli kartı bırakır — rakibe büyük toplam vermemek için.
func _bot_oyna() -> void:
	if _bitti or _sira != "b":
		return
	if _bot.is_empty():
		# SIRAYI GERİ VER. Erken çıkışta `_sira` "b" kalıyordu: botun eli
		# senden önce bitebiliyor (deste tek sayı kaldığında `_el_dagit`
		# önce SANA veriyor) ve o durumda tahta kilitleniyordu — dokunuş
		# `_sira != "p"` diye reddediliyor, botu sürecek kimse yok.
		_sira = "p"
		_tur_sonu()
		return
	var en_iyi := -1
	var en_iyi_kume: Array = []
	for i in _bot.size():
		var d := _deger(_bot[i])
		var tekler := _tek_esler(d)
		var kume: Array = []
		if not tekler.is_empty():
			kume = [tekler[0]]
		else:
			var cz := _toplamlar(d)
			if not cz.is_empty():
				kume = cz[0]
				for z in cz:
					if z.size() > kume.size():
						kume = z
		if not kume.is_empty() and kume.size() > en_iyi_kume.size():
			en_iyi = i
			en_iyi_kume = kume
	if en_iyi >= 0:
		var c: PlayingCard = _bot[en_iyi]
		_bot.remove_at(en_iyi)
		_yakala(c, en_iyi_kume, "b")
	else:
		var dusuk := 0
		for i in _bot.size():
			if _deger(_bot[i]) < _deger(_bot[dusuk]):
				dusuk = i
		var c2: PlayingCard = _bot[dusuk]
		_bot.remove_at(dusuk)
		c2.face_up = true
		_masa.append(c2)
	_sira = "p"
	_tur_sonu()


func _tur_sonu() -> void:
	if _el.is_empty() and _bot.is_empty():
		if not _stok.is_empty():
			_el_dagit()
		else:
			_el_bitti()
			return
	_msg = tr("SEN OYNA")
	_render()


## Kalan masa kartları SON ALANA yazılır — kâğıt kuralı. Atlanırsa bir tur
## boyunca toplanan kartlar hiçbir yere gitmez ve puanlar hep eksik çıkar.
func _el_bitti() -> void:
	var kova: Array = _aldigim if _son_alan == "p" else _bot_aldi
	for c in _masa:
		kova.append(c)
	_masa = []
	_puan_p += _puanla(_aldigim, _bot_aldi) + _scopa_p
	_puan_b += _puanla(_bot_aldi, _aldigim) + _scopa_b
	if _puan_p >= HEDEF or _puan_b >= HEDEF:
		_bitti = true
		if _puan_p > _puan_b:
			_msg = tr("KAZANDIN!")
			celebrate("KAZANDIN!")
		elif _puan_b > _puan_p:
			_msg = tr("BOT KAZANDI")
			reklam_kayip()
		else:
			_msg = tr("BERABERE")
		_render()
		return
	_msg = tr("YENİ EL")
	var d := _deste40()
	Deck.shuffle(d, _rng)
	_masa = d.slice(0, 4)
	_stok = d.slice(4, d.size())
	for c in _masa:
		c.face_up = true
	_aldigim = []
	_bot_aldi = []
	_scopa_p = 0
	_scopa_b = 0
	_el_dagit()
	_render()


func _karo(kartlar: Array) -> int:
	var n := 0
	for c in kartlar:
		if c.suit == PlayingCard.Suit.DIAMONDS:
			n += 1
	return n


## Primiera: her takımdan EN İYİ kartın çizelge değeri toplanır. Takımı
## eksik olan taraf o takımdan 0 alır.
func _primiera(kartlar: Array) -> int:
	var en := [0, 0, 0, 0]
	for c in kartlar:
		var v: int = PRIMIERA.get(_deger(c), 0)
		if v > en[c.suit]:
			en[c.suit] = v
	return en[0] + en[1] + en[2] + en[3]


func _puanla(benim: Array, rakip: Array) -> int:
	var p := 0
	if benim.size() > rakip.size():
		p += 1
	if _karo(benim) > _karo(rakip):
		p += 1
	for c in benim:
		if c.rank == 7 and c.suit == PlayingCard.Suit.DIAMONDS:
			p += 1
			break
	if _primiera(benim) > _primiera(rakip):
		p += 1
	return p


## Elin GENİŞLİĞİ ekranı aşmamalı. Eski formül adımı `n`'e bölüyordu ama
## sonra bir tam kart genişliği EKLİYORDU; 15 kartlık Kanasta elinde toplam
## 722 px çıkıyor ve el x=-1'den başlıyordu — soldaki kart kırpılıyordu.
## Bölme `n-1` ile yapılır: son kartın SOL kenarı hesaba girer, genişliği
## zaten `+ CW` ile eklenir.
func _el_x(i: int, n: int) -> float:
	var adim := minf(CW + 8.0, (720.0 - 40.0 - CW) / float(maxi(n - 1, 1)))
	var toplam := adim * float(n - 1) + CW
	return (720.0 - toplam) * 0.5 + i * adim


func _render() -> void:
	clear_cards()
	for i in _bot.size():
		card_node(PlayingCard.new(2, 0, false), Vector2(_el_x(i, _bot.size()), 110), CW, CH)
	# Masa: seçili kartlar YUKARI KALKAR — oyuncu hangi toplamı aldığını
	# görmeden seçemez.
	for i in _masa.size():
		var y := 424.0 if _secili.has(i) else 440.0
		card_node(_masa[i], Vector2(_el_x(i, _masa.size()), y), CW, CH)
	for i in _el.size():
		card_node(_el[i], Vector2(_el_x(i, _el.size()), 800), CW, CH)
	if _info:
		_info.text = "%s     %s %d - %d" % [_msg, tr("PUAN"), _puan_p, _puan_b]
	if _sayac:
		_sayac.text = "%s %d   %s %d   %s %d   %s %d/%d" % [
			tr("KART"), _aldigim.size(), tr("BOT"), _bot_aldi.size(),
			tr("DESTE"), _stok.size(), tr("SCOPA"), _scopa_p, _scopa_b]


func _input(event: InputEvent) -> void:
	if _bitti or _sira != "p":
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	for i in range(_el.size() - 1, -1, -1):
		if Rect2(Vector2(_el_x(i, _el.size()), 800), Vector2(CW, CH)).has_point(p):
			oyna(i)
			return
	for i in range(_masa.size() - 1, -1, -1):
		var y := 424.0 if _secili.has(i) else 440.0
		if Rect2(Vector2(_el_x(i, _masa.size()), y), Vector2(CW, CH)).has_point(p):
			if _secili.has(i):
				_secili.erase(i)
			else:
				_secili.append(i)
			_render()
			return
