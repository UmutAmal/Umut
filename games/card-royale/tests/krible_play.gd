extends SceneTree
## KRİBLE PUANLAMASI — bilinen ellerle sınanır. Çıkış 0 = PASS.
##
## NEDEN BÖYLE SINANIYOR: Krible'nin tamamı iki saf işlevde (`goster_puan`,
## `sayma_puan`). Bu işlevler yanlış olursa hiçbir derleme hatası çıkmaz,
## oyun sorunsuz oynanır ve oyuncuya sessizce YANLIŞ PUAN yazılır — fark
## edilmesi en zor kusur türü. Bu yüzden kaynağa bakılmıyor; kâğıt oyununda
## değeri KESİN OLARAK BİLİNEN eller hesaplatılıyor.
##
## Çapa el: Krible'nin mümkün en yüksek eli 29'dur (üç beşli + vale, kesme
## kartı valenin takımından dördüncü beşli). Bu sayı oyunun folklorudur ve
## tek bir kural hatası onu bozar.

var K: Node                     # sahne örneği — statikler bunun üstünden çağrılır
var _f := 0
var _hata: Array[String] = []


func _initialize() -> void:
	K = load("res://scenes/Krible.tscn").instantiate()
	root.add_child(K)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	_esit("as 1", K.deger(1), 1)
	_esit("vale 10", K.deger(11), 10)
	_esit("papaz 10", K.deger(13), 10)

	# ── 29: üç beşli + ♦vale, kesme ♦5 ──────────────────────────────────
	# 15'ler 16 (dört üçlü-beşli + dört vale-beşli) · çiftler 12 · nişan 1
	_esit("mükemmel el 29", K.goster_puan(
		[_k(5, 0), _k(5, 1), _k(5, 3), _k(11, 2)], _k(5, 2)), 29)

	# ── tek 15, başka hiçbir şey yok ─────────────────────────────────────
	_esit("yalın el 2", K.goster_puan(
		[_k(1, 0), _k(2, 1), _k(6, 3), _k(9, 2)], _k(13, 0)), 2)

	# ── renk: dört kupa + farklı takım kesme = 4 renk + 1 onbeş ──────────
	_esit("renk 6", K.goster_puan(
		[_k(2, 1), _k(4, 1), _k(7, 1), _k(9, 1)], _k(13, 0)), 6)

	# ── KRİBDE renk yalnız BEŞİ BİRDEN aynıysa sayılır ───────────────────
	_esit("kribde renk sayılmaz 2", K.goster_puan(
		[_k(2, 1), _k(4, 1), _k(7, 1), _k(9, 1)], _k(13, 0), true), 2)
	# beşi birden kupa olursa kribde de 5 renk yazılır
	_esit("kribde beşli renk 7", K.goster_puan(
		[_k(2, 1), _k(4, 1), _k(7, 1), _k(9, 1)], _k(13, 1), true), 7)

	# ── çift dizi: 3-4-5-5-6 → dizi 8, onbeş 4, çift 2 ───────────────────
	_esit("çift dizi 14", K.goster_puan(
		[_k(3, 0), _k(4, 1), _k(5, 3), _k(5, 2)], _k(6, 0)), 14)

	# ── SAYMA TURU ───────────────────────────────────────────────────────
	_esit("onbeş 2", K.sayma_puan([_k(5, 0), _k(13, 1)], 15), 2)
	_esit("çift 2", K.sayma_puan([_k(7, 0), _k(7, 1)], 14), 2)
	_esit("üçlü 6", K.sayma_puan([_k(7, 0), _k(7, 1), _k(7, 2)], 21), 6)
	_esit("dörtlü 12", K.sayma_puan([_k(7, 0), _k(7, 1), _k(7, 2), _k(7, 3)], 28), 12)
	_esit("dizi 3", K.sayma_puan([_k(3, 0), _k(4, 1), _k(5, 2)], 12), 3)
	# Sıra ÖNEMSİZ: 5-3-4 de dizidir. Sıralı arayan bir sürüm bunu kaçırır.
	_esit("karışık dizi 3", K.sayma_puan([_k(5, 0), _k(3, 1), _k(4, 2)], 12), 3)
	_esit("otuzbir 2", K.sayma_puan([_k(13, 0), _k(13, 1), _k(13, 2), _k(1, 3)], 31), 2)
	# KARŞI SINAMA: dizi olmayan üçlü 0 vermeli.
	_esit("dizi değil 0", K.sayma_puan([_k(3, 0), _k(4, 1), _k(9, 2)], 16), 0)

	if _hata.is_empty():
		print("[krible] PASS · 17 ölçüm")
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
