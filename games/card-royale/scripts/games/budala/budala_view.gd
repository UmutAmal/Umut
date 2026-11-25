extends CardGameBase
## BUDALA (Durak) — 36 kart, koz, saldır/savun; son elinde kart kalan KAYBEDER.
##
## NEDEN KATALOĞA GİRDİ: buradaki on strateji oyununun tamamı EL ALMA ya da
## PER KURMA üstüne kurulu — kim daha çok götürdü, kim önce dizdi. Budala
## ikisini de yapmaz: burada sıra bir SALDIRI ve bir SAVUNMADIR, kart almak
## CEZADIR ve amaç son kalan olmamaktır. Kazanan diye bir şey yok; yalnız
## kaybeden var. Bu, kataloğun hiçbir yerinde olmayan bir hedef biçimi.
##
## KURAL: 36 kart (6'dan asa). Destenin dibindeki kart KOZU belirler ve herkese
## görünür. Saldıran kart koyar; savunan aynı takımdan BÜYÜĞÜ ya da herhangi
## bir KOZ ile karşılar (koza yalnız daha büyük koz cevap verir). Saldıran,
## masadaki HERHANGİ BİR RÜTBEYE uyan kart ekleyebilir — savunanın elindeki
## kart sayısını aşmamak şartıyla. Savunan karşılayamazsa masayı ALIR ve sıra
## atlar; karşılarsa kartlar yanar ve saldırı el değiştirir. Deste bitip elinde
## kart kalan tek oyuncu BUDALA olur.

const CW := 84.0
const CH := 118.0
const EL_BOYU := 6
const EN_COK_SALDIRI := 6

var _stok: Array = []
var _el: Array = []           # sen
var _bot: Array = []
var _saldiri: Array = []      # masadaki saldırı kartları
var _savunma: Array = []      # aynı indekste karşılık (null = karşılanmadı)
var _koz := 0
var _koz_kart: PlayingCard
var _atak := "p"              # saldıran: p | b
var _bitti := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _sayac: Label
var _al_dugme: Button
var _pas_dugme: Button


func _ready() -> void:
	_chrome("BUDALA")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 366), Vector2(720, 56), 28, Color("#FFE07A"))
	_sayac = label(_bar, "", Vector2(0, alt_y(1032)), Vector2(720, 40), 24, Color("#CDE6C4"))
	_al_dugme = button(tr("AL"), Vector2(40, alt_y(1104)), Vector2(180, 74), func(): al())
	_pas_dugme = button(tr("PAS"), Vector2(250, alt_y(1104)), Vector2(180, 74), func(): pas())
	# YENİ DÜĞMESİ ŞART: Budala'da KAYBEDİLİR ("budala sensin"). Yeniden
	# başlatma yolu olmadan kaybeden oyuncunun tek çıkışı menüye dönmek olur
	# — kaybettiği anda oyundan atılmış gibi hisseder. AL/PAS birbirini
	# dışlar, o yüzden üç düğme aynı satıra sığar.
	button("YENİ", Vector2(460, alt_y(1104)), Vector2(180, 74), func(): new_game())
	new_game()


## 36 KARTLIK DESTE: 2-5 arası kartlar ÇIKARILIR. Bunu atlayıp 52 kartla
## oynamak oyunu bozmaz ama Durak'ı Durak yapan şeyi — her elin altı kartla
## dar bir seçim olması — sulandırır.
func _deste36() -> Array:
	var out: Array = []
	for c in Deck.standard(false):
		var pc: PlayingCard = c
		if pc.rank == 1 or pc.rank >= 6:
			out.append(pc)
	return out


func new_game() -> void:
	var d := _deste36()
	Deck.shuffle(d, _rng)
	_el = d.slice(0, EL_BOYU)
	_bot = d.slice(EL_BOYU, EL_BOYU * 2)
	_stok = d.slice(EL_BOYU * 2, d.size())
	for c in _el:
		c.face_up = true
	for c in _bot:
		c.face_up = false
	# KOZ DESTENİN DİBİNDEDİR ve görünür: iki taraf da hangi takımın üstün
	# olduğunu bilir. Gizlemek oyunu şansa çevirirdi.
	_koz_kart = _stok[0] if not _stok.is_empty() else _el[0]
	_koz_kart.face_up = true
	_koz = _koz_kart.suit
	_saldiri.clear()
	_savunma.clear()
	_atak = "p"
	_bitti = false
	_msg = tr("SEN SALDIR")
	_render()


## As en büyüktür; rütbe alanında 1 olduğu için dönüştürülür.
func _deger(c: PlayingCard) -> int:
	return 14 if c.rank == 1 else c.rank


## Koz kuralı: koz olmayanı her koz yener; koza yalnız BÜYÜK koz cevap verir.
func _yener(savunan: PlayingCard, saldiran: PlayingCard) -> bool:
	if saldiran.suit == _koz:
		return savunan.suit == _koz and _deger(savunan) > _deger(saldiran)
	if savunan.suit == _koz:
		return true
	return savunan.suit == saldiran.suit and _deger(savunan) > _deger(saldiran)


func _masadaki_rutbeler() -> Dictionary:
	var r := {}
	for c in _saldiri:
		r[c.rank] = true
	for c in _savunma:
		if c != null:
			r[c.rank] = true
	return r


func _karsilanmamis() -> int:
	for i in _savunma.size():
		if _savunma[i] == null:
			return i
	return -1


## Saldırı sayısı savunanın ELİNİ AŞAMAZ — aşarsa savunanın karşılaması
## matematiksel olarak imkânsız olur ve saldıran her eli kazanırdı.
func _saldiri_serbest(c: PlayingCard, savunan_el: int) -> bool:
	if _saldiri.size() >= EN_COK_SALDIRI:
		return false
	var acik := 0
	for s in _savunma:
		if s == null:
			acik += 1
	if acik >= savunan_el:
		return false
	if _saldiri.is_empty():
		return true
	return _masadaki_rutbeler().has(c.rank)


# ── OYUNCU FİİLLERİ ────────────────────────────────────────────────────────

func oyna(i: int) -> bool:
	if _bitti or i < 0 or i >= _el.size():
		return false
	var c: PlayingCard = _el[i]
	if _atak == "p":
		if not _saldiri_serbest(c, _bot.size()):
			return false
		_el.remove_at(i)
		_saldiri.append(c)
		_savunma.append(null)
		_juice.play("place", 1.0, -4.0)
		_bot_savun()
		return true
	# savunuyorsun: kart karşılanmamış ilk saldırıyı yenmeli
	var k := _karsilanmamis()
	if k < 0 or not _yener(c, _saldiri[k]):
		return false
	_el.remove_at(i)
	_savunma[k] = c
	_juice.play("place", 1.06, -4.0)
	_bot_ekle()
	return true


## AL — savunan masayı toplar. Ceza budur: eli büyür, sıra da atlar.
func al() -> void:
	if _bitti or _atak != "b":
		return
	for c in _saldiri:
		c.face_up = true
		_el.append(c)
	for c in _savunma:
		if c != null:
			c.face_up = true
			_el.append(c)
	_saldiri.clear()
	_savunma.clear()
	_juice.play("stock", 0.8, -6.0)
	_msg = tr("MASAYI ALDIN")
	_el_sonu(false)


## PAS — saldıran ekleme yapmayı bırakır. Hepsi karşılanmışsa kartlar YANAR.
func pas() -> void:
	if _bitti or _atak != "p":
		return
	if _saldiri.is_empty():
		return
	if _karsilanmamis() >= 0:
		return
	_saldiri.clear()
	_savunma.clear()
	_juice.play("place", 0.9, -6.0)
	_msg = tr("KARTLAR YANDI")
	_el_sonu(true)


# ── BOT ────────────────────────────────────────────────────────────────────

## Bot en UCUZ geçerli kartı oynar ve kozunu saklar: koz erken harcanırsa
## savunacak bir şey kalmaz. Bu, Durak'ın temel el yönetimi sezgisidir.
func _ucuz_sirala(kartlar: Array) -> Array:
	var k := kartlar.duplicate()
	k.sort_custom(func(a, b):
		var ak: int = 1 if a.suit == _koz else 0
		var bk: int = 1 if b.suit == _koz else 0
		if ak != bk:
			return ak < bk
		return _deger(a) < _deger(b))
	return k


func _bot_saldir() -> void:
	if _bitti:
		return
	var aday := _ucuz_sirala(_bot)
	for c in aday:
		if _saldiri_serbest(c, _el.size()):
			_bot.erase(c)
			c.face_up = true
			_saldiri.append(c)
			_savunma.append(null)
			_msg = tr("SAVUN ya da AL")
			_render()
			return
	# ekleyecek kartı yoksa el biter
	if _karsilanmamis() < 0 and not _saldiri.is_empty():
		_saldiri.clear()
		_savunma.clear()
		_msg = tr("KARTLAR YANDI")
		_el_sonu(true)


func _bot_savun() -> void:
	var k := _karsilanmamis()
	if k < 0:
		_render()
		return
	for c in _ucuz_sirala(_bot):
		if _yener(c, _saldiri[k]):
			_bot.erase(c)
			c.face_up = true
			_savunma[k] = c
			_msg = tr("EKLE ya da PAS")
			_render()
			return
	# karşılayamadı: masayı alır, saldırı SENDE kalır
	for c in _saldiri:
		c.face_up = false
		_bot.append(c)
	for c in _savunma:
		if c != null:
			c.face_up = false
			_bot.append(c)
	_saldiri.clear()
	_savunma.clear()
	_msg = tr("BOT MASAYI ALDI")
	_el_sonu(false)


func _bot_ekle() -> void:
	if _bitti:
		return
	for c in _ucuz_sirala(_bot):
		if _saldiri_serbest(c, _el.size()):
			_bot.erase(c)
			c.face_up = true
			_saldiri.append(c)
			_savunma.append(null)
			_msg = tr("SAVUN ya da AL")
			_render()
			return
	_saldiri.clear()
	_savunma.clear()
	_msg = tr("KARTLAR YANDI")
	_el_sonu(true)


# ── EL SONU ────────────────────────────────────────────────────────────────

## `savunan_kazandi` true ise saldırı EL DEĞİŞTİRİR. Kartları alan taraf sırayı
## kaybeder — Durak'ta ceza budur ve atlanırsa oyun kilitlenir.
func _el_sonu(savunan_kazandi: bool) -> void:
	var saldiran_once := _atak
	_doldur(saldiran_once)
	if savunan_kazandi:
		_atak = "b" if saldiran_once == "p" else "p"
	if _bitis_kontrol():
		return
	if _atak == "b":
		_bot_saldir()
	else:
		_msg = tr("SEN SALDIR")
		_render()


## Önce SALDIRAN çeker: deste azken bu sıra kimin kaç kart alacağını belirler.
func _doldur(saldiran: String) -> void:
	var sira := [_el, _bot] if saldiran == "p" else [_bot, _el]
	for h in sira:
		while h.size() < EL_BOYU and not _stok.is_empty():
			var c: PlayingCard = _stok.pop_back()
			c.face_up = (h == _el)
			h.append(c)


func _bitis_kontrol() -> bool:
	if not _stok.is_empty():
		return false
	if _el.is_empty() and _bot.is_empty():
		_bitti = true
		_msg = tr("BERABERE")
	elif _el.is_empty():
		_bitti = true
		_msg = tr("KAZANDIN!")
		celebrate("KAZANDIN!")
	elif _bot.is_empty():
		_bitti = true
		_msg = tr("BUDALA SENSİN")
		reklam_kayip()
	if _bitti:
		_render()
	return _bitti


# ── ÇİZİM ──────────────────────────────────────────────────────────────────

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
		card_node(PlayingCard.new(2, 0, false), Vector2(_el_x(i, _bot.size()), 120), CW, CH)
	# deste + koz: koz kartı destenin ALTINDAN çıkmış gibi kaydırılarak çizilir
	if not _stok.is_empty():
		# KOZ KARTI YAN YANA, ÜST ÜSTE DEĞİL. Önce destenin altından
		# kaydırılmış hâlde çiziliyordu ve sırtı onun neredeyse tamamını
		# örtüyordu — oyuncu kozun hangi KART olduğunu göremiyordu. Takımı
		# yazıdan ("KOZ ♦") okunuyordu ama rütbesi kayıptı; oysa kozun
		# rütbesi son elde kimin kazanacağını belirler.
		card_node(PlayingCard.new(2, 0, false), Vector2(16, 470), CW, CH)
		card_node(_koz_kart, Vector2(112, 470), CW, CH)
	# masa: saldırı kartları, karşılıkları üstlerine kaydırılmış
	var n := _saldiri.size()
	for i in n:
		var x := 150.0 + i * 88.0
		card_node(_saldiri[i], Vector2(x, 440), CW, CH)
		if _savunma[i] != null:
			card_node(_savunma[i], Vector2(x + 22.0, 476), CW, CH)
	for i in _el.size():
		card_node(_el[i], Vector2(_el_x(i, _el.size()), 800), CW, CH)
	if _info:
		_info.text = "%s     %s %s" % [_msg, tr("KOZ"), ["♠", "♥", "♦", "♣"][_koz]]
	if _sayac:
		_sayac.text = "%s %d   %s %d   %s %d" % [
			tr("SEN"), _el.size(), tr("BOT"), _bot.size(), tr("DESTE"), _stok.size()]
	# Düğmeler yalnız işe yaradıkları anda görünür: ölü düğme oyuncuya
	# yapabileceği bir şey varmış gibi gösterir.
	if _al_dugme:
		_al_dugme.visible = (not _bitti) and _atak == "b" and _karsilanmamis() >= 0
	if _pas_dugme:
		_pas_dugme.visible = (not _bitti) and _atak == "p" \
			and not _saldiri.is_empty() and _karsilanmamis() < 0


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
	for i in range(_el.size() - 1, -1, -1):
		if Rect2(Vector2(_el_x(i, _el.size()), 800), Vector2(CW, CH)).has_point(p):
			oyna(i)
			return
