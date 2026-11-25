extends CardGameBase
## KRİBLE (Cribbage) — 121 puana koşu; sayma turu + gösterme turu.
##
## NEDEN KATALOĞA GİRDİ: kataloğun hiçbir oyununda kartların DEĞERİ ile
## SIRASI ayrı ayrı işlemez. Krible'de tek bir el aynı anda üç şeydir:
## 15 yapan toplamlar, aynı rütbeden çiftler ve ardışık diziler — üçü birden
## ve üst üste sayılır. Aynı dört kart farklı kesme kartıyla 4 puan da eder
## 24 puan da. Kataloğa eklenen şey yeni bir tur yapısı değil, yeni bir
## DEĞERLENDİRME biçimi.
##
## KURAL: altışar kart dağıtılır, ikişer kart KRİBE atılır (krib dağıtanındır).
## Bir kesme kartı açılır. SAYMA TURU: sırayla kart oynanır, toplam 31'i
## geçemez; 15 ve 31 ikişer puan, çift 2, üçlü 6, dörtlü 12, üç ve daha uzun
## dizi uzunluğu kadar puan. GÖSTERME TURU: önce el sahibi, sonra dağıtan,
## sonra krib — her biri kesme kartıyla birlikte beş kart olarak sayılır.
## 121 puana ilk ulaşan kazanır.

const CW := 78.0
const CH := 109.0
const HEDEF := 121


# ══ PUANLAMA — SAF İŞLEVLER ═══════════════════════════════════════════════
# Statik ve durumsuz: testin oyunu kurmadan doğrudan çağırabilmesi için.
# Krible'nin tamamı bu üç işlevde; yanlışları hiçbir derleme hatası vermez,
# yalnız oyuncuya sessizce yanlış puan yazar.

## Sayma değeri: resimliler 10, as 1.
static func deger(r: int) -> int:
	return mini(r, 10)


## Beş kartlık gösterme puanı (4 el + kesme).
## `krib` true ise renk (flush) yalnız BEŞİ BİRDEN aynı takımsa sayılır —
## kâğıt kuralı budur ve atlanırsa krib sürekli fazladan 4 puan üretir.
static func goster_puan(el: Array, kesme: PlayingCard, krib := false) -> int:
	var hepsi: Array = el.duplicate()
	hepsi.append(kesme)
	var p := 0

	# 15'ler: beş karttan her alt küme.
	for maske in range(1, 1 << hepsi.size()):
		var t := 0
		for i in hepsi.size():
			if maske & (1 << i):
				t += deger(hepsi[i].rank)
		if t == 15:
			p += 2

	# Çiftler: her eşit rütbeli ikili 2 puan (üçlü 3 ikili = 6, dörtlü 6 = 12).
	for i in hepsi.size():
		for j in range(i + 1, hepsi.size()):
			if hepsi[i].rank == hepsi[j].rank:
				p += 2

	# Diziler: ardışık RÜTBELER üstünden; her tekrar diziyi çoğaltır.
	# (5-5-6-7 = iki ayrı 5-6-7 dizisi = 6 puan.)
	var say := {}
	for c in hepsi:
		say[c.rank] = int(say.get(c.rank, 0)) + 1
	var rutbeler: Array = say.keys()
	rutbeler.sort()
	var i2 := 0
	while i2 < rutbeler.size():
		var j2 := i2
		while j2 + 1 < rutbeler.size() and int(rutbeler[j2 + 1]) == int(rutbeler[j2]) + 1:
			j2 += 1
		var uzunluk := j2 - i2 + 1
		if uzunluk >= 3:
			var carpan := 1
			for k in range(i2, j2 + 1):
				carpan *= int(say[rutbeler[k]])
			p += uzunluk * carpan
		i2 = j2 + 1

	# Renk: elin dördü aynı takımsa 4; kesme de uyuyorsa 5. Kribde yalnız 5.
	if el.size() == 4:
		var ayni := true
		for c in el:
			if c.suit != el[0].suit:
				ayni = false
				break
		if ayni:
			if kesme.suit == el[0].suit:
				p += 5
			elif not krib:
				p += 4

	# Vale nişanı: elde kesmeyle AYNI TAKIMDAN vale varsa 1.
	for c in el:
		if c.rank == 11 and c.suit == kesme.suit:
			p += 1
			break
	return p


## Sayma turunda bir kart oynandığında kazanılan puan.
## `yigin` kartın EKLENDİĞİ hâliyle gelir.
static func sayma_puan(yigin: Array, toplam: int) -> int:
	var p := 0
	if toplam == 15 or toplam == 31:
		p += 2
	# Sondaki eşit rütbeler.
	var n := yigin.size()
	var esit := 1
	while esit < n and yigin[n - 1 - esit].rank == yigin[n - 1].rank:
		esit += 1
	if esit == 2:
		p += 2
	elif esit == 3:
		p += 6
	elif esit >= 4:
		p += 12
	# Dizi: sondaki k kart ardışık RÜTBE kümesi mi (sıra önemsiz).
	for k in range(mini(n, 7), 2, -1):
		var dilim: Array = []
		for i in range(n - k, n):
			dilim.append(yigin[i].rank)
		var kume := {}
		for r in dilim:
			kume[r] = true
		if kume.size() != k:
			continue
		var sirali: Array = kume.keys()
		sirali.sort()
		if int(sirali[k - 1]) - int(sirali[0]) == k - 1:
			p += k
			break
	return p


# ══ OYUN DURUMU ═══════════════════════════════════════════════════════════

var _stok: Array = []
var _el: Array = []
var _bot: Array = []
var _krib: Array = []
var _el_yedek: Array = []       # gösterme turu için el kopyası
var _bot_yedek: Array = []
var _kesme: PlayingCard
var _yigin: Array = []
var _toplam := 0
var _p_oynanmis: Array = []
var _b_oynanmis: Array = []
var _faz := "at"                # at | say | bitti
var _sira := "p"
var _dagitan := "b"             # ilk kribi bot alır, ilk sayma turunu sen açarsın
var _puan_p := 0
var _puan_b := 0
var _bitti := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _sayac: Label


func _ready() -> void:
	_chrome("KRİBLE")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 350), Vector2(720, 56), 27, Color("#FFE07A"))
	_sayac = label(_bar, "", Vector2(0, alt_y(1032)), Vector2(720, 40), 24, Color("#CDE6C4"))
	button("YENİ", Vector2(270, alt_y(1104)), Vector2(180, 74), func(): new_game())
	new_game()


func new_game() -> void:
	_puan_p = 0
	_puan_b = 0
	_dagitan = "b"
	_bitti = false
	_el_dagit()


func _el_dagit() -> void:
	var d := Deck.standard(false)
	Deck.shuffle(d, _rng)
	_el = d.slice(0, 6)
	_bot = d.slice(6, 12)
	_kesme = d[12]
	_stok = d.slice(13, d.size())
	for c in _el:
		c.face_up = true
	for c in _bot:
		c.face_up = false
	_kesme.face_up = false
	_krib = []
	_yigin = []
	_toplam = 0
	_p_oynanmis = []
	_b_oynanmis = []
	_faz = "at"
	_sira = "p"
	_msg = tr("KRİBE İKİ KART AT")
	_render()


## Bot kribe en DÜŞÜK iki kartını atar: elinde 15 ve dizi yapma ihtimalini
## korur. Rastgele atmak botu gözle görülür biçimde kötü oynatıyordu.
func _bot_krib_at() -> void:
	var s := _bot.duplicate()
	s.sort_custom(func(a, b): return deger(a.rank) < deger(b.rank))
	for i in 2:
		_bot.erase(s[i])
		_krib.append(s[i])


func at(i: int) -> bool:
	if _faz != "at" or i < 0 or i >= _el.size() or _el.size() <= 4:
		return false
	_krib.append(_el[i])
	_el.remove_at(i)
	_juice.play("place", 1.0, -5.0)
	if _el.size() == 4:
		_bot_krib_at()
		_kesme.face_up = true
		_el_yedek = _el.duplicate()
		_bot_yedek = _bot.duplicate()
		# VALE KESME: kesme kartı vale ise DAĞITAN 2 puan alır.
		if _kesme.rank == 11:
			_ekle(_dagitan, 2)
		_faz = "say"
		_sira = "p" if _dagitan == "b" else "b"
		_msg = tr("SAYMA TURU")
		_render()
		if _sira == "b":
			_bot_say()
		return true
	_render()
	return true


func _kalan(kim: String) -> Array:
	var el: Array = _el if kim == "p" else _bot
	var oynanan: Array = _p_oynanmis if kim == "p" else _b_oynanmis
	var out: Array = []
	for c in el:
		if not oynanan.has(c):
			out.append(c)
	return out


func _oynayabilir(kim: String) -> bool:
	for c in _kalan(kim):
		if _toplam + deger(c.rank) <= 31:
			return true
	return false


func oyna(i: int) -> bool:
	if _faz != "say" or _sira != "p" or _bitti:
		return false
	var kalan := _kalan("p")
	if i < 0 or i >= kalan.size():
		return false
	var c: PlayingCard = kalan[i]
	if _toplam + deger(c.rank) > 31:
		return false
	_p_oynanmis.append(c)
	_yigin.append(c)
	_toplam += deger(c.rank)
	_ekle("p", sayma_puan(_yigin, _toplam))
	_juice.play("place", 1.0, -4.0)
	_sira_devret("p")
	return true


func _bot_say() -> void:
	if _faz != "say" or _sira != "b" or _bitti:
		return
	var aday: Array = []
	for c in _kalan("b"):
		if _toplam + deger(c.rank) <= 31:
			aday.append(c)
	if aday.is_empty():
		_sira_devret("b")
		return
	# Bot en çok puan getiren kartı oynar; eşitlikte en büyüğünü atar.
	var en_iyi: PlayingCard = aday[0]
	var en_puan := -1
	for c in aday:
		var deneme: Array = _yigin.duplicate()
		deneme.append(c)
		var s := sayma_puan(deneme, _toplam + deger(c.rank))
		if s > en_puan or (s == en_puan and deger(c.rank) > deger(en_iyi.rank)):
			en_puan = s
			en_iyi = c
	_b_oynanmis.append(en_iyi)
	en_iyi.face_up = true
	_yigin.append(en_iyi)
	_toplam += deger(en_iyi.rank)
	_ekle("b", sayma_puan(_yigin, _toplam))
	_sira_devret("b")


## GO ve YIĞIN SIFIRLAMA. İki taraf da oynayamıyorsa son oynayan 1 puan alır
## (31'de zaten 2 aldığı için tekrar verilmez) ve yığın sıfırlanır.
func _sira_devret(oynayan: String) -> void:
	if _bitti:
		return
	var rakip := "b" if oynayan == "p" else "p"
	if _p_oynanmis.size() + _b_oynanmis.size() == 8:
		if _toplam != 31:
			_ekle(oynayan, 1)
		_goster_turu()
		return
	if _oynayabilir(rakip):
		_sira = rakip
		_msg = tr("SAYMA TURU")
		_render()
		if _sira == "b":
			_bot_say()
		return
	if _oynayabilir(oynayan):
		# Rakip "GO" dedi; aynı oyuncu devam eder.
		_sira = oynayan
		_msg = tr("GO — sen devam")
		_render()
		if _sira == "b":
			_bot_say()
		return
	# İkisi de oynayamıyor: yığın kapanır.
	if _toplam != 31:
		_ekle(oynayan, 1)
	_yigin = []
	_toplam = 0
	_sira = rakip
	_msg = tr("YIĞIN SIFIRLANDI")
	_render()
	if _sira == "b":
		_bot_say()


## GÖSTERME SIRASI ÖNEMLİ: önce el sahibi, sonra dağıtan, sonra krib. 121'e
## önce ulaşan kazandığı için sıra kimin kazandığını değiştirebilir.
func _goster_turu() -> void:
	var once := "p" if _dagitan == "b" else "b"
	var sonra := _dagitan
	var el_once: Array = _el_yedek if once == "p" else _bot_yedek
	var el_sonra: Array = _el_yedek if sonra == "p" else _bot_yedek
	var p1 := goster_puan(el_once, _kesme)
	_ekle(once, p1)
	if _bitti:
		return
	var p2 := goster_puan(el_sonra, _kesme)
	_ekle(sonra, p2)
	if _bitti:
		return
	var p3 := goster_puan(_krib, _kesme, true)
	_ekle(_dagitan, p3)
	if _bitti:
		return
	_msg = "%s %d · %s %d · %s %d" % [tr("EL"), p1, tr("EL"), p2, tr("KRİB"), p3]
	_dagitan = "b" if _dagitan == "p" else "p"
	_render()
	_el_dagit()


func _ekle(kim: String, n: int) -> void:
	if n <= 0 or _bitti:
		return
	if kim == "p":
		_puan_p += n
	else:
		_puan_b += n
	if _puan_p >= HEDEF or _puan_b >= HEDEF:
		_bitti = true
		_faz = "bitti"
		if _puan_p >= HEDEF:
			_msg = tr("KAZANDIN!")
			celebrate("KAZANDIN!")
		else:
			_msg = tr("BOT KAZANDI")
			reklam_kayip()
		_render()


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
	var bot_gorunur := _kalan("b").size() if _faz == "say" else _bot.size()
	for i in bot_gorunur:
		card_node(PlayingCard.new(2, 0, false), Vector2(_el_x(i, bot_gorunur), 110), CW, CH)
	if _kesme != null:
		card_node(_kesme, Vector2(26, 430), CW, CH)
	for i in _yigin.size():
		card_node(_yigin[i], Vector2(180.0 + i * 56.0, 470), CW, CH)
	var alt: Array = _kalan("p") if _faz == "say" else _el
	for i in alt.size():
		card_node(alt[i], Vector2(_el_x(i, alt.size()), 800), CW, CH)
	if _info:
		var ek := "   %s %d" % [tr("TOPLAM"), _toplam] if _faz == "say" else ""
		_info.text = "%s%s" % [_msg, ek]
	if _sayac:
		_sayac.text = "%s %d / %d      %s %d      %s %s" % [
			tr("SEN"), _puan_p, HEDEF, tr("BOT"), _puan_b,
			tr("KRİB"), ("SEN" if _dagitan == "p" else "BOT")]


func _input(event: InputEvent) -> void:
	if _bitti:
		return
	var p: Vector2
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		p = event.position
	else:
		return
	var alt: Array = _kalan("p") if _faz == "say" else _el
	for i in range(alt.size() - 1, -1, -1):
		if Rect2(Vector2(_el_x(i, alt.size()), 800), Vector2(CW, CH)).has_point(p):
			if _faz == "at":
				at(i)
			else:
				oyna(i)
			return
