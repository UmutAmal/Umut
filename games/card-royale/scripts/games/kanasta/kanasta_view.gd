extends CardGameBase
## KANASTA (iki kişilik) — yedili perler kur, 5000 puana koş.
##
## NEDEN KATALOĞA GİRDİ: kataloğun per kuran iki oyunu Gin Rummy ve Rummy 500;
## ikisinde de per KÜÇÜKTÜR (üç-dört kart) ve bitince kapanır. Kanasta'da per
## kapanmaz, BÜYÜR: yediye ulaşan per "kanasta" olur ve tek başına 500 puan
## eder. Bu, oyuncuyu ters yöne iter — Gin'de elini boşaltmak istersin,
## burada elini BESLEMEK istersin. Ayrıca atık yığınının tamamı tek hamlede
## alınabilir; kataloğun hiçbir yerinde bir hamle on beş kart kazandırmaz.
##
## KURAL: iki deste (104 kart). 2'ler JOKERDİR ve her perde en çok üç tane
## bulunabilir, doğal kart sayısı da en az iki olmalıdır. Kırmızı 3'ler elde
## tutulmaz: anında 100 puanla masaya çıkar. Sıra: iki kart çek (ya da atık
## yığınını al), istediğin kadar per kur, bir kart at. Yedi kartlık per
## KANASTA'dır — doğal 500, jokerli 300. Elini bitirmek için İKİ kanasta
## şart; bitirene 100 puan.
##
## KAĞITTAN İKİ SAPMA (bilerek): jokersiz oynanır — 2'ler zaten jokerdir ve
## bu depoda joker kartı yok. Donmuş yığın (siyah 3 / joker ile kapatma)
## uygulanmadı; yığın yalnız üstündeki kart perlenebilirse alınır.

const CW := 78.0
const CH := 109.0
const HEDEF := 5000
const KANASTA_BOY := 7


static func kart_puan(r: int) -> int:
	if r == 1 or r == 2:
		return 20
	if r <= 7:
		return 5
	return 10


static func kirmizi_uc(c: PlayingCard) -> bool:
	return c.rank == 3 and c.is_red()


static func joker(c: PlayingCard) -> bool:
	return c.rank == 2


## Bir kart kümesi geçerli per mi? En az 3 kart, en az 2 DOĞAL, en çok 3 joker,
## doğalların hepsi aynı rütbeden ve rütbe 2 ya da 3 olamaz.
static func per_gecerli(kartlar: Array) -> bool:
	if kartlar.size() < 3:
		return false
	var dogal: Array = []
	var jkr := 0
	for c in kartlar:
		if joker(c):
			jkr += 1
		else:
			dogal.append(c)
	if dogal.size() < 2 or jkr > 3:
		return false
	var r: int = dogal[0].rank
	if r == 3:
		return false
	for c in dogal:
		if c.rank != r:
			return false
	return true


static func per_puan(kartlar: Array) -> int:
	var p := 0
	for c in kartlar:
		p += kart_puan(c.rank)
	if kartlar.size() >= KANASTA_BOY:
		var temiz := true
		for c in kartlar:
			if joker(c):
				temiz = false
				break
		p += 500 if temiz else 300
	return p


var _stok: Array = []
var _atik: Array = []
var _el: Array = []
var _bot: Array = []
var _perler: Dictionary = {}       # rütbe -> Array (senin)
var _bot_perler: Dictionary = {}
var _k3_p := 0
var _k3_b := 0
var _acildi_p := false
var _acildi_b := false
var _puan_p := 0
var _puan_b := 0
var _secili: Array = []
var _cekti := false
var _sira := "p"
var _bitti := false
var _msg := ""
var _rng: RandomNumberGenerator
var _info: Label
var _per_yazi: Label
var _sayac: Label


func _ready() -> void:
	_chrome("KANASTA")
	_rng = Deck.make_rng(0)
	_info = label(_bar, "", Vector2(0, 300), Vector2(720, 52), 26, Color("#FFE07A"))
	_per_yazi = label(_bar, "", Vector2(0, 356), Vector2(720, 96), 22, Color("#BFE8C8"))
	_sayac = label(_bar, "", Vector2(0, alt_y(1032)), Vector2(720, 40), 23, Color("#CDE6C4"))
	button(tr("ÇEK"), Vector2(20, alt_y(1104)), Vector2(150, 74), func(): cek())
	button(tr("YIĞIN AL"), Vector2(186, alt_y(1104)), Vector2(180, 74), func(): yigin_al())
	button(tr("PER"), Vector2(382, alt_y(1104)), Vector2(140, 74), func(): per_kur())
	button(tr("AT"), Vector2(538, alt_y(1104)), Vector2(140, 74), func(): at())
	new_game()


func new_game() -> void:
	_puan_p = 0
	_puan_b = 0
	_bitti = false
	_el_dagit()


func _el_dagit() -> void:
	var d := Deck.double(false)
	Deck.shuffle(d, _rng)
	_el = d.slice(0, 15)
	_bot = d.slice(15, 30)
	_atik = [d[30]]
	_stok = d.slice(31, d.size())
	for c in _el:
		c.face_up = true
	for c in _bot:
		c.face_up = false
	_atik[0].face_up = true
	_perler = {}
	_bot_perler = {}
	_k3_p = 0
	_k3_b = 0
	_acildi_p = false
	_acildi_b = false
	_secili = []
	_cekti = false
	_sira = "p"
	_kirmizi_uclari_ayikla("p")
	_kirmizi_uclari_ayikla("b")
	_msg = tr("ÇEK ile başla")
	_render()


## Kırmızı 3'ler elde DURMAZ: anında masaya çıkar ve yerine kart çekilir.
## Elde bırakmak oyuncuya 100 puanı elde tutmak gibi yanlış bir seçenek verir.
func _kirmizi_uclari_ayikla(kim: String) -> void:
	var el: Array = _el if kim == "p" else _bot
	var degisti := true
	while degisti:
		degisti = false
		for c in el:
			if kirmizi_uc(c):
				el.erase(c)
				if kim == "p":
					_k3_p += 1
				else:
					_k3_b += 1
				if not _stok.is_empty():
					var y: PlayingCard = _stok.pop_back()
					y.face_up = (kim == "p")
					el.append(y)
				degisti = true
				break


## Açılış barajı GENEL PUANA göre yükselir: önde olan oyuncunun açılması
## zorlaşır. Sabit baraj, öndekini daha da öne geçirirdi.
func _baraj(puan: int) -> int:
	if puan < 1500:
		return 50
	if puan < 3000:
		return 90
	return 120


func cek() -> void:
	if _bitti or _sira != "p" or _cekti:
		return
	for i in 2:
		if _stok.is_empty():
			break
		var c: PlayingCard = _stok.pop_back()
		c.face_up = true
		_el.append(c)
	_kirmizi_uclari_ayikla("p")
	_cekti = true
	_juice.play("stock", 1.0, -6.0)
	_msg = tr("PER kur ya da AT")
	_render()


## Yığın yalnız ÜSTTEKİ KART PERLENEBİLİYORSA alınır: ya o rütbeden bir
## perin varsa ya da elinde iki doğal kartı varsa. Serbest bırakmak yığını
## bedava bir depoya çevirirdi.
func _yigin_alinabilir() -> bool:
	if _atik.is_empty() or _cekti:
		return false
	var t: PlayingCard = _atik.back()
	if joker(t) or t.rank == 3:
		return false
	if _perler.has(t.rank):
		return true
	var dogal := 0
	for c in _el:
		if c.rank == t.rank and not joker(c):
			dogal += 1
	return dogal >= 2


func yigin_al() -> void:
	if _bitti or _sira != "p" or not _yigin_alinabilir():
		return
	var t: PlayingCard = _atik.back()
	if _perler.has(t.rank):
		(_perler[t.rank] as Array).append(t)
		_atik.pop_back()
	else:
		var kume: Array = [t]
		var alindi := 0
		for c in _el.duplicate():
			if alindi >= 2:
				break
			if c.rank == t.rank and not joker(c):
				_el.erase(c)
				kume.append(c)
				alindi += 1
		_atik.pop_back()
		if not _acildi_p and per_puan(kume) < _baraj(_puan_p):
			# Baraj geçilemiyorsa hamle geri alınır — yarım açılış oyuncuyu
			# kuralın dışına düşürürdü.
			for c in kume:
				if c != t:
					_el.append(c)
			_atik.append(t)
			_msg = tr("AÇILIŞ BARAJI YETMİYOR")
			_render()
			return
		_perler[t.rank] = kume
		_acildi_p = true
	for c in _atik:
		c.face_up = true
		_el.append(c)
	_atik = []
	_kirmizi_uclari_ayikla("p")
	_cekti = true
	_juice.play("win", 0.9, -6.0)
	_msg = tr("YIĞINI ALDIN")
	_render()


func sec(i: int) -> void:
	if _bitti or _sira != "p" or i < 0 or i >= _el.size():
		return
	if _secili.has(i):
		_secili.erase(i)
	else:
		_secili.append(i)
	_render()


func per_kur() -> bool:
	if _bitti or _sira != "p" or not _cekti or _secili.is_empty():
		return false
	var kartlar: Array = []
	for i in _secili:
		kartlar.append(_el[i])
	# Var olan bir pere EKLEME: tek kart ya da jokerlerle büyütme.
	var hedef := -1
	for c in kartlar:
		if not joker(c):
			if hedef == -1:
				hedef = c.rank
			elif hedef != c.rank:
				return false
	if hedef != -1 and _perler.has(hedef):
		var mevcut: Array = _perler[hedef]
		var birlesik: Array = mevcut + kartlar
		if not per_gecerli(birlesik):
			return false
		_perler[hedef] = birlesik
	else:
		if not per_gecerli(kartlar):
			return false
		if not _acildi_p:
			var toplam := 0
			for c in kartlar:
				toplam += kart_puan(c.rank)
			if toplam < _baraj(_puan_p):
				_msg = tr("AÇILIŞ BARAJI YETMİYOR")
				_render()
				return false
			_acildi_p = true
		_perler[hedef] = kartlar
	# SON KARTI PERLEMEK ELİ KİLİTLER. Tur "çek → perle → AT" ile biter; elin
	# perlerken boşalırsa atacak kart kalmaz, `at()` reddeder ve `ÇEK` de
	# harcanmıştır — tahta donar. Kâğıt oyununda bu hamle ancak BİTİRİYORSAN
	# yapılır, o zaman da atış gerekmez.
	var kalan: int = _el.size() - _secili.size()
	if kalan == 0 and _kanasta_sayisi(_perler) < 2:
		_msg = tr("SON KARTINI PERLEYEMEZSİN — 2 KANASTA GEREK")
		_render()
		return false
	var sirali: Array = _secili.duplicate()
	sirali.sort()
	sirali.reverse()
	for i in sirali:
		_el.remove_at(i)
	_secili = []
	_juice.play("place", 1.08, -4.0)
	if _el.is_empty():
		# İki kanastayla eli perleyerek bitirmek geçerlidir; atış gerekmez.
		_el_bitir("p")
		return true
	_msg = tr("PER KURULDU")
	_render()
	return true


func _kanasta_sayisi(perler: Dictionary) -> int:
	var n := 0
	for r in perler:
		if (perler[r] as Array).size() >= KANASTA_BOY:
			n += 1
	return n


func at() -> bool:
	if _bitti or _sira != "p" or not _cekti or _secili.size() != 1:
		return false
	var i: int = _secili[0]
	var c: PlayingCard = _el[i]
	_el.remove_at(i)
	c.face_up = true
	_atik.append(c)
	_secili = []
	_juice.play("place", 0.94, -5.0)
	if _el.is_empty():
		if _kanasta_sayisi(_perler) >= 2:
			_el_bitir("p")
			return true
		# İki kanasta olmadan bitirilemez: kart geri alınır.
		_atik.pop_back()
		_el.append(c)
		_msg = tr("BİTİRMEK İÇİN 2 KANASTA GEREK")
		_render()
		return false
	_cekti = false
	_sira = "b"
	_render()
	_bot_oyna()
	return true


# ── BOT ────────────────────────────────────────────────────────────────────

func _bot_oyna() -> void:
	if _bitti or _sira != "b":
		return
	if _yigin_bot_alinabilir():
		_bot_yigin_al()
	else:
		for i in 2:
			if _stok.is_empty():
				break
			var c: PlayingCard = _stok.pop_back()
			c.face_up = false
			_bot.append(c)
		_kirmizi_uclari_ayikla("b")
	_bot_perle()
	if _bot.is_empty() and _kanasta_sayisi(_bot_perler) >= 2:
		_el_bitir("b")
		return
	_bot_at()
	if _stok.is_empty():
		_el_bitir("")
		return
	_sira = "p"
	_cekti = false
	_msg = tr("ÇEK ya da YIĞIN AL")
	_render()


func _yigin_bot_alinabilir() -> bool:
	if _atik.is_empty():
		return false
	var t: PlayingCard = _atik.back()
	if joker(t) or t.rank == 3:
		return false
	if _bot_perler.has(t.rank):
		return true
	var d := 0
	for c in _bot:
		if c.rank == t.rank and not joker(c):
			d += 1
	return d >= 2


func _bot_yigin_al() -> void:
	var t: PlayingCard = _atik.back()
	if _bot_perler.has(t.rank):
		(_bot_perler[t.rank] as Array).append(t)
	else:
		var kume: Array = [t]
		var n := 0
		for c in _bot.duplicate():
			if n >= 2:
				break
			if c.rank == t.rank and not joker(c):
				_bot.erase(c)
				kume.append(c)
				n += 1
		if not _acildi_b and per_puan(kume) < _baraj(_puan_b):
			for c in kume:
				if c != t:
					_bot.append(c)
			for i in 2:
				if not _stok.is_empty():
					_bot.append(_stok.pop_back())
			return
		_bot_perler[t.rank] = kume
		_acildi_b = true
	_atik.pop_back()
	for c in _atik:
		c.face_up = false
		_bot.append(c)
	_atik = []
	_kirmizi_uclari_ayikla("b")


func _bot_perle() -> void:
	var degisti := true
	while degisti:
		degisti = false
		var say := {}
		for c in _bot:
			if not joker(c) and c.rank != 3:
				say[c.rank] = int(say.get(c.rank, 0)) + 1
		for r in say:
			var mevcut: Array = _bot_perler.get(r, [])
			var gerek: int = 1 if not mevcut.is_empty() else 3
			if int(say[r]) < gerek:
				continue
			var kume: Array = []
			for c in _bot.duplicate():
				if c.rank == r and not joker(c):
					kume.append(c)
			var birlesik: Array = mevcut + kume
			if not per_gecerli(birlesik):
				continue
			if mevcut.is_empty() and not _acildi_b:
				var toplam := 0
				for c in kume:
					toplam += kart_puan(c.rank)
				if toplam < _baraj(_puan_b):
					continue
				_acildi_b = true
			for c in kume:
				_bot.erase(c)
			_bot_perler[r] = birlesik
			degisti = true
			break


## Bot en az işe yarayan kartı atar: perlerine uymayan ve elinde tek kalan
## en düşük puanlı kart.
func _bot_at() -> void:
	if _bot.is_empty():
		return
	var en_iyi: PlayingCard = _bot[0]
	var en_dusuk := 999
	for c in _bot:
		if joker(c) or kirmizi_uc(c):
			continue
		var esi := 0
		for o in _bot:
			if o != c and o.rank == c.rank:
				esi += 1
		var skor: int = kart_puan(c.rank) + esi * 12 + (30 if _bot_perler.has(c.rank) else 0)
		if skor < en_dusuk:
			en_dusuk = skor
			en_iyi = c
	_bot.erase(en_iyi)
	en_iyi.face_up = true
	_atik.append(en_iyi)


# ── EL SONU ────────────────────────────────────────────────────────────────

func _taraf_puan(perler: Dictionary, el: Array, k3: int, biten: bool) -> int:
	var p := 0
	for r in perler:
		p += per_puan(perler[r])
	p += k3 * 100
	for c in el:
		p -= kart_puan(c.rank)
	if biten:
		p += 100
	return p


func _el_bitir(kim: String) -> void:
	_puan_p += _taraf_puan(_perler, _el, _k3_p, kim == "p")
	_puan_b += _taraf_puan(_bot_perler, _bot, _k3_b, kim == "b")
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
	_el_dagit()


# ── ÇİZİM ──────────────────────────────────────────────────────────────────

func _per_metni(perler: Dictionary) -> String:
	if perler.is_empty():
		return "—"
	var parcalar: Array[String] = []
	var rutbeler: Array = perler.keys()
	rutbeler.sort()
	for r in rutbeler:
		var k: Array = perler[r]
		var yildiz := "★" if k.size() >= KANASTA_BOY else ""
		parcalar.append("%s×%d%s" % [PlayingCard.new(int(r), 0).rank_label(), k.size(), yildiz])
	return " ".join(parcalar)


## Elin GENİŞLİĞİ ekranı aşmamalı. Eski formül adımı `n`'e bölüyordu ama
## sonra bir tam kart genişliği EKLİYORDU; 15 kartlık Kanasta elinde toplam
## 722 px çıkıyor ve el x=-1'den başlıyordu — soldaki kart kırpılıyordu.
## Bölme `n-1` ile yapılır: son kartın SOL kenarı hesaba girer, genişliği
## zaten `+ CW` ile eklenir.
func _el_x(i: int, n: int) -> float:
	var adim := minf(CW + 6.0, (720.0 - 30.0 - CW) / float(maxi(n - 1, 1)))
	var toplam := adim * float(n - 1) + CW
	return (720.0 - toplam) * 0.5 + i * adim


func _render() -> void:
	clear_cards()
	var bn: int = mini(_bot.size(), 15)
	for i in bn:
		card_node(PlayingCard.new(2, 0, false), Vector2(_el_x(i, bn), 110), CW, CH)
	if not _stok.is_empty():
		card_node(PlayingCard.new(2, 0, false), Vector2(120, 480), CW, CH)
	if not _atik.is_empty():
		card_node(_atik.back(), Vector2(520, 480), CW, CH)
	# Seçili kartlar YUKARI KALKAR: per kurmadan önce ne seçtiğin görünmeli.
	for i in _el.size():
		var y := 776.0 if _secili.has(i) else 792.0
		card_node(_el[i], Vector2(_el_x(i, _el.size()), y), CW, CH)
	if _info:
		_info.text = "%s     %s %d" % [_msg, tr("YIĞIN"), _atik.size()]
	if _per_yazi:
		_per_yazi.text = "%s %s\n%s %s" % [
			tr("PERLERİN"), _per_metni(_perler), tr("BOT"), _per_metni(_bot_perler)]
	if _sayac:
		_sayac.text = "%s %d   %s %d   %s %d   %s %d/%d" % [
			tr("SEN"), _puan_p, tr("BOT"), _puan_b, tr("DESTE"), _stok.size(),
			tr("KANASTA"), _kanasta_sayisi(_perler), 2]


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
		var y := 776.0 if _secili.has(i) else 792.0
		if Rect2(Vector2(_el_x(i, _el.size()), y), Vector2(CW, CH)).has_point(p):
			sec(i)
			return
