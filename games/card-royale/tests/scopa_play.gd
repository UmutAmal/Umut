extends SceneTree
## SCOPA: 40 kartlık deste, resim değerleri, TEK EŞLEŞMENİN TOPLAMI EZMESİ,
## toplamla yakalama, scopa puanı ve primiera.
##
## KRİTİK NOKTA — TEK KART TOPLAMI EZER. Masada attığın kartın değerine eşit
## TEK bir kart varsa onu almak ZORUNDASIN; toplam alınamaz. Bu kural
## atlanırsa oyuncu masayı istediği gibi süpürür ve Scopa'nın asıl sorusu
## (hangi toplamı alayım) ortadan kalkar. Test bunu iki yönlü ölçer:
## tek eşleşme varken toplam ALINMAMALI, yokken toplam ALINMALI.

var _v: Node
var _f := 0
var _hata: Array[String] = []


func _initialize() -> void:
	_v = load("res://scenes/Scopa.tscn").instantiate()
	root.add_child(_v)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game()
	var toplam: int = _v._masa.size() + _v._stok.size() + _v._el.size() + _v._bot.size()
	_esit("deste 40", toplam, 40)
	var resim_hatasi := 0
	for h in [_v._masa, _v._stok, _v._el, _v._bot]:
		for c in h:
			if c.rank >= 8 and c.rank <= 10:
				resim_hatasi += 1
	_esit("8-9-10 çıkarılmış", resim_hatasi, 0)
	_esit("masada 4 kart", _v._masa.size(), 4)
	_esit("elde 3 kart", _v._el.size(), 3)

	# ── değerler: resimliler 8-9-10 ──────────────────────────────────────
	_esit("as 1", _v._deger(_k(1, 0)), 1)
	_esit("yedi 7", _v._deger(_k(7, 0)), 7)
	_esit("vale 8", _v._deger(_k(11, 0)), 8)
	_esit("kız 9", _v._deger(_k(12, 0)), 9)
	_esit("papaz 10", _v._deger(_k(13, 0)), 10)

	# ── TEK EŞLEŞME TOPLAMI EZER ─────────────────────────────────────────
	# Masa: ♦3 · ♠2 · ♥A  → ♣3 atılınca YALNIZ ♦3 alınmalı (2+1=3 alınmamalı).
	_kur([_k(3, 2), _k(2, 0), _k(1, 1)], [_k(3, 3), _k(6, 0), _k(7, 0)])
	_v.oyna(0)
	_esit("tek eşleşme: 2 kart alındı", _v._aldigim.size(), 2)
	_esit("tek eşleşme: masada 2 kart kaldı", _v._masa.size(), 2)

	# ── TOPLAMLA YAKALAMA + SCOPA ────────────────────────────────────────
	# Masa: ♠2 · ♥A  → ♣3 atılınca ikisi birden alınır, masa boşalır = scopa.
	_kur([_k(2, 0), _k(1, 1)], [_k(3, 3), _k(6, 0), _k(7, 0)])
	_v.oyna(0)
	_esit("toplam: 3 kart alındı", _v._aldigim.size(), 3)
	_esit("toplam: masa boşaldı", _v._masa.size(), 0)
	_esit("scopa yazıldı", _v._scopa_p, 1)

	# ── YAKALAMA YOKSA KART MASADA KALIR ─────────────────────────────────
	_kur([_k(13, 0), _k(12, 1)], [_k(1, 3), _k(6, 0), _k(7, 0)])
	_v.oyna(0)
	_esit("yakalama yok: hiç kart alınmadı", _v._aldigim.size(), 0)
	_esit("yakalama yok: masa 3 kart", _v._masa.size(), 3)

	# ── BOT ELİ BİTİNCE SIRA SANA DÖNMELİ ────────────────────────────────
	# Bu denetim bir KİLİTLENMEYİ kapatıyor: bot eli senden önce bitebiliyor
	# (deste tek sayı kaldığında dağıtım önce sana veriyor) ve erken çıkışta
	# `_sira` "b" kalırsa dokunuşların reddedilir, botu sürecek kimse de
	# yoktur. Testin `_kur()` yardımcısı her seferinde `_sira`yı sıfırladığı
	# için bu kusur diğer ölçümlerin ARDINDA GİZLENİYORDU — bu yüzden burada
	# sıfırlamadan, oynadıktan HEMEN SONRA bakılıyor.
	_kur([_k(13, 0), _k(12, 1)], [_k(1, 3), _k(6, 0), _k(7, 0)])
	_v.oyna(0)
	if String(_v._sira) != "p":
		_hata.append("bot eli boşken sıra '%s' kaldı, 'p' olmalıydı" % String(_v._sira))

	# ── PRİMİERA: 7=21 · 6=18 · A=16 · 5=15 → 70 ─────────────────────────
	_esit("primiera 70", _v._primiera([_k(7, 2), _k(6, 0), _k(1, 1), _k(5, 3)]), 70)
	# KARŞI SINAMA: rütbeye göre saymak (7>6>5>A) 70 vermez.
	_esit("primiera tek takım", _v._primiera([_k(7, 2), _k(6, 2), _k(1, 2), _k(5, 2)]), 21)

	# ── EL PUANI: dört ölçütü de kazanan taraf 4 puan ────────────────────
	var benim: Array = [_k(7, 2), _k(6, 2), _k(5, 2), _k(1, 1), _k(4, 0)]
	var rakip: Array = [_k(2, 0), _k(3, 3)]
	_esit("dört ölçüt 4 puan", _v._puanla(benim, rakip), 4)
	_esit("kaybeden 0 puan", _v._puanla(rakip, benim), 0)

	if _hata.is_empty():
		print("[scopa] PASS · 22 ölçüm")
		quit(0)
	else:
		for h in _hata:
			print("FAIL: " + h)
		quit(1)
	return true


## Tahtayı kurar: bot elini boşaltır ki `oyna()` sonrası bot turu durumu
## bozmasın; deste dolu bırakılır ki el sonu tetiklenmesin.
func _kur(masa: Array, el: Array) -> void:
	_v._masa = masa
	_v._el = el
	_v._bot = []
	_v._aldigim = []
	_v._bot_aldi = []
	_v._secili = []
	_v._scopa_p = 0
	_v._sira = "p"
	_v._bitti = false


func _k(r: int, s: int) -> PlayingCard:
	return PlayingCard.new(r, s, true)


func _esit(ad: String, gercek: int, beklenen: int) -> void:
	if gercek != beklenen:
		_hata.append("%s → %d, beklenen %d" % [ad, gercek, beklenen])
