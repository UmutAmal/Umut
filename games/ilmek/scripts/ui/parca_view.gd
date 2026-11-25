class_name IlmekParcaView
extends Control
## İLMEK — TEKLİF EDİLEN TEK PARÇA. SÜRÜKLENEBİLİR.
##
## ⚠ AYRI DÜĞÜM OLMASI BİR KAPI GEREĞİ. `tools/qa/figureground.py` figürü
## GİZLEYİP arkasını ölçüyor; tek bir `_draw()` içinde çizilen figürler
## gizlenemez ve kapı o oyunu HİÇ ölçemez. Payanda'da tam olarak bu oldu
## (`docs/KALAN_ISLER.md` §0z-az) ve aynı hata burada tekrarlanmıyor:
## tahta tek geçişte çiziliyor (ucuz), ama oyuncunun İZLEDİĞİ nesneler —
## üç teklif parçası — ayrı düğümler.
##
## ⚠ SÜRÜKLEME KÖKTEN SÜRÜLÜYOR. Bu düğüm yalnız dokunuşun BAŞLADIĞINI
## bildiriyor; parmağın tahtadaki izini kök izliyor. Sürüklemeyi burada
## tutmak, parmak parçanın dışına çıkınca olayların kesilmesine yol açardı.

const Kural := preload("res://scripts/core/kural.gd")
const TahtaView := preload("res://scripts/ui/tahta_view.gd")

## ⚠ DOKUNUŞ İNDİSİ DE BİLDİRİLİYOR. Kök, sürüklemeyi başlatan PARMAĞI
## izlemek zorunda: indis süzülmezse ikinci bir parmağın bırakması
## sürüklemeyi o parmağın konumunda bitiriyor (künyesi `main.gd`de).
## Fare olaylarında indis yoktur; −1 "fare" demek.
signal tutuldu(indis: int, yerel: Vector2, parmak_no: int)

var indis := 0
var parca := -1          ## parça indisi · −1 = oynandı, boş yuva
var iplik := 0
## Tepsideki bir hücrenin piksel boyu.
## ⚠ 44 PİKSEL ÇOK KÜÇÜKTÜ VE BUNU ANCAK KAREYE BAKMAK GÖSTERDİ.
## `figureground.py` kaydında tepsi parçaları tahta hücresinin ÜÇTE BİRİ
## kadardı: parçayı sürükleyince birden üç katına çıkıyordu ve tepside
## hangi parçanın ne olduğu zor seçiliyordu. Hiçbir kapı bunu "kusur"
## diye adlandırmaz (taşma yok, örtüşme yok, dokunma hedefi kutunun
## kendisi) — gören tek şey bakmaktı (`umuty-kendim-oynayabiliyorum`).
## Değer artık düğüm genişliğinden türüyor (`_ready`), sabit değil.
var hucre_px := 44.0
var soluk := false       ## tahtada yeri kalmadı — görünür biçimde SÖNÜK

var _yakalandi := false


func _ready() -> void:
	# Dokunuşu YUTMAZ ama başlangıcını bildirir: STOP gerekli, çünkü
	# parçayı tutmak bu düğümün işi. Tahta IGNORE (künyesi orada).
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(hucre_px * 4.0, hucre_px * 4.0)
	resized.connect(_olcuyu_tazele)
	_olcuyu_tazele()


## Hücre boyu kutunun genişliğinden türer: tepside üç parça yan yana
## duruyor ve en geniş parça 4 hücre. Böylece tepsi, ekran ne olursa olsun
## tahtayla KARŞILAŞTIRILABİLİR bir ölçekte kalıyor.
func _olcuyu_tazele() -> void:
	var yeni: float = maxf(size.x, size.y) / 4.0
	if yeni > 1.0 and not is_equal_approx(yeni, hucre_px):
		hucre_px = yeni
		queue_redraw()


func kur(i: int, p: int, ip: int, bos_mu: bool) -> void:
	indis = i
	parca = p
	iplik = ip
	soluk = bos_mu
	_yakalandi = false
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if parca < 0:
		return
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		var basti: bool = e.pressed if e.has_method("is_pressed") else false
		if e is InputEventMouseButton:
			basti = (e as InputEventMouseButton).pressed
		elif e is InputEventScreenTouch:
			basti = (e as InputEventScreenTouch).pressed
		if basti and not _yakalandi:
			_yakalandi = true
			var yerel: Vector2 = e.position if "position" in e else Vector2.ZERO
			tutuldu.emit(indis, yerel)
		elif not basti:
			_yakalandi = false


## Parçanın sınır kutusu (hücre cinsinden).
func olcu() -> Vector2i:
	if parca < 0:
		return Vector2i.ZERO
	var en_s := 0
	var en_t := 0
	for h in Kural.PARCALAR[parca]:
		en_s = maxi(en_s, h.x)
		en_t = maxi(en_t, h.y)
	return Vector2i(en_s + 1, en_t + 1)


func _draw() -> void:
	if parca < 0:
		# Boş yuva: oynanmış parçanın yeri. GÖRÜNÜR kalmalı ki oyuncu
		# "kaç parçam kaldı" sorusunu saymadan cevaplasın.
		var r := Rect2(Vector2.ZERO, size).grow(-size.x * 0.22)
		draw_rect(r, Color(1, 1, 1, 0.035), true)
		return
	var o := olcu()
	var kutu := minf(size.x / float(maxi(o.y, 1)), size.y / float(maxi(o.x, 1)))
	kutu = minf(kutu, hucre_px)
	var gen := kutu * float(o.y)
	var boy := kutu * float(o.x)
	var bas := (size - Vector2(gen, boy)) * 0.5
	var a: float = 0.34 if soluk else 1.0
	for h in Kural.PARCALAR[parca]:
		var rc := Rect2(bas + Vector2(float(h.y) * kutu, float(h.x) * kutu),
				Vector2(kutu, kutu)).grow(-kutu * 0.06)
		_iplik_ciz(rc, kutu, a)


## Tahtadaki hücreyle AYNI dili konuşmak zorunda: aynı renk, aynı örgü.
## ⚠ Tepsideki parça tahtadakinden farklı görünürse oyuncu "bu hangi
## iplikti" diye düşünmek zorunda kalır ve kural bulanıklaşır. Bu yüzden
## doku TAHTANIN kendi dokusundan geliyor — iki ayrı çizim yolu olsaydı
## biri değişip öteki kalabilirdi (deponun klasik sessiz kusuru).
func _iplik_ciz(rc: Rect2, kutu: float, alfa: float) -> void:
	draw_texture_rect(TahtaView.iplik_dokusu(iplik), rc, false,
			Color(1.0, 1.0, 1.0, alfa))
