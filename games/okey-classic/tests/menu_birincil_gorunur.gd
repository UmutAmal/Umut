extends SceneTree
## MENÜNÜN BİRİNCİL EYLEMİ İLK BAKIŞTA GÖRÜNÜYOR MU?
##
## CİHAZDA BULUNDU (2026-08-31, temiz kurulum, 2220×1080): menü kartı içeriğe
## göre büyüyor ama ekran tavanına takılınca KAYDIRMAYA dönüyor — ve
## "YENİ OYUN" listenin EN ALTINDA olduğu için kaydırma penceresinin ALTINDA
## kalıyordu. Oyunu ilk açan oyuncu GAME/BOT/TABLE/LANGUAGE/TILES satırlarını
## ve günlük bonusu görüyor, **oyunu başlatan düğmeyi görmüyordu.** İnce
## kaydırma çubuğu tek ipucuydu ve kolayca gözden kaçıyor.
##
## Kaydırma taşmayı çözmüştü; bu kusuru ise kaydırmanın KENDİSİ yaratmıştı.
## Düzeltme: liste kayar, birincil eylem sabit bir alt şeritte durur.
##
## ÖLÇÜT: "YENİ OYUN" düğmesi (a) kaydırmanın İÇİNDE olmamalı, (b) kartın
## görünür dikdörtgeni içinde TAM durmalı.
##
## TUZAK — `_build()` çocukları `queue_free()` ile siliyor ve silinme KARE
## SONUNDA gerçekleşiyor. Kurup aynı karede ölçmek ESKİ kartı bulur (ilk
## yazımda üç ekran oranı da aynı sayıyı verdi: 617..1453). Bu yüzden kurulum
## ve ölçüm AYRI karelerde yapılır, ayrıca silinmeye kuyruklanmış düğümler
## atlanır.
const EKRANLAR := [Vector2(1280, 720), Vector2(1480, 720), Vector2(1600, 720)]

var _view: Control
var _f := 0
var _i := 0
var _asama := 0
var _hata := 0
var _olcum := 0

func _initialize() -> void:
	var betik = load("res://scripts/ui/menu_view.gd")
	if betik == null:
		# Betik AYRIŞTIRILAMIYORSA `load()` null döner ve `new()` çağrısı
		# sessizce hiçbir şey yapmaz. İlk yazımda test bu durumda SONSUZA
		# KADAR dönüyordu ve süit onu ancak SIGALRM ile kesebiliyordu.
		# Asılan test, düşen testten kötüdür: sebebini söylemez ve süiti
		# zaman aşımı süresi kadar bekletir.
		print("[menü] menu_view.gd YÜKLENEMİYOR (ayrıştırma hatası olabilir)")
		quit(1)
		return
	_view = betik.new()
	root.add_child(_view)


func _process(_d: float) -> bool:
	_f += 1
	# KARE TAVANI: hangi sebeple olursa olsun test ASILMAZ, düşer.
	if _f > 400:
		print("[menü] %d karede bitmedi — test asıldı, düşürülüyor" % _f)
		quit(1)
		return true
	if _view == null:
		print("[menü] görünüm kurulamadı")
		quit(1)
		return true
	if _f < 4:
		return false
	if _i >= EKRANLAR.size():
		if _olcum < EKRANLAR.size():
			print("[menü] yalnız %d/%d ölçüm yapıldı — test boşa geçiyor"
				% [_olcum, EKRANLAR.size()])
			quit(1)
			return true
		if _hata > 0:
			print("[menü] %d kusur" % _hata)
			quit(1)
			return true
		print("[menü] %d ekran oranı · birincil düğme her birinde tam görünür" % _olcum)
		quit(0)
		return true

	if _asama == 0:
		_view.size = EKRANLAR[_i]
		_view.call("_build")
		_asama = 1
		return false                     # silinmeler bu karenin sonunda olsun

	_asama = 0
	var boy: Vector2 = EKRANLAR[_i]
	_i += 1

	var dugme := _dugme_bul(_view, tr("YENİ OYUN"))
	if dugme == null:
		print("[menü] %dx%d: 'YENİ OYUN' düğmesi bulunamadı" % [int(boy.x), int(boy.y)])
		_hata += 1
		return false
	var kart := _kart_bul(dugme)
	if kart == null:
		print("[menü] %dx%d: düğmenin kartı bulunamadı" % [int(boy.x), int(boy.y)])
		_hata += 1
		return false
	_olcum += 1

	var p: Node = dugme.get_parent()
	while p != null and p != kart:
		if p is ScrollContainer:
			print("[menü] %dx%d: 'YENİ OYUN' KAYDIRMANIN İÇİNDE — ilk bakışta görünmez"
				% [int(boy.x), int(boy.y)])
			_hata += 1
			break
		p = p.get_parent()

	var yerel: float = dugme.global_position.y - kart.global_position.y
	if yerel < -0.5 or yerel + dugme.size.y > kart.size.y + 0.5:
		print("[menü] %dx%d: 'YENİ OYUN' kartın dışında — [%.0f .. %.0f], kart yüksekliği %.0f"
			% [int(boy.x), int(boy.y), yerel, yerel + dugme.size.y, kart.size.y])
		_hata += 1
	return false


## Düğmeden yukarı doğru ilk `Panel` — kartın kendisi.
func _kart_bul(n: Node) -> Control:
	var p: Node = n.get_parent()
	while p != null:
		if p is Panel:
			return p as Control
		p = p.get_parent()
	return null


func _dugme_bul(n: Node, metin: String) -> Button:
	if n is Button and not n.is_queued_for_deletion() and (n as Button).text == metin:
		return n as Button
	for c in n.get_children():
		if c.is_queued_for_deletion():
			continue
		var b := _dugme_bul(c, metin)
		if b != null:
			return b
	return null
