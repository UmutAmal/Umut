extends SceneTree
## GÖRÜNÜRLÜK SONDASI — bir varlık ekranda GERÇEKTEN ne kadar yer kaplıyor.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — AABB KUTUSU YANILTIYOR
## ═══════════════════════════════════════════════════════════════════════════
##
## bibo-market'in müşterileri "kadrajın en karanlık yeri" sanıldı ve saatler
## aydınlatma denemesiyle geçti: önden omni, sonra spot, nişan düzeltmesi,
## enerji 12'den 70'e, motorun nesne başına ışık sınırı. **Beş hipotez, beşi
## de düz.** Sebep ölçümün kendisiydi: parlaklık, karakterin EKRAN
## DİKDÖRTGENİ (AABB izdüşümü) üzerinden ölçülüyordu ve o kutunun %82'si
## arka plandı. Kutu 0,192 okuyordu; karakterin kendisi 0,495.
##
## Doğru ölçüm iki geçişlidir (`figureground.gd` ile aynı fikir):
##   A) varlık görünürken kare
##   B) varlık gizliyken kare
## Belirgin değişen pikseller varlığın GERÇEKTEN görünen kısmıdır. Örtülü
## pikseller maskeye hiç girmez — "karanlık mı, örtülü mü" sorusu böylece
## ikiye ayrılır ve ayrı ayrı cevaplanır.
##
## `QA_GRUP` ortam değişkeni hangi grubun ölçüleceğini söyler; verilmezse
## oyunun `qa_gorunurluk_nodes()` kancası sorulur.

var _f := 0
var _m: Node
var _a: Image
var _hedef: Array = []

## ── MENÜYÜ ÖLÇME TUZAĞI — DESEN TARAMASIYLA BURAYA DA TAŞINDI ──────────
##
## `figureground.gd`'de ölçüldü (2026-10-10): `qa_play()` bir kez çağrılıp
## doğrulanmadığında koşuların bir kısmı ANA MENÜYÜ ölçüyor. 3B sahne
## menünün arkasından sızdığı için araç "sahne boş" demiyor, MAKUL bir
## tablo üretiyor — kusur sessiz.
##
## Bu araç aynı iki geçişli piksel farkı yöntemini kullanıyor ve ölçümü
## `qa_play()`ten yalnız 30 kare sonra yapıyor, yani risk daha büyük.
## Kusur burada henüz GÖRÜLMEDİ; desen taramasıyla kapatılıyor
## (depo kuralı: bir kusuru düzeltince aynı deseni her yerde ara).
var _kabuk: Node = null
var _gecikme := 0
var _menu_hata := false
const ESIK_FARK := 0.06


func _initialize() -> void:
	seed(12345)
	_m = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(_m)


func _topla() -> void:
	var grup := OS.get_environment("QA_GRUP")
	_hedef.clear()
	if grup != "":
		for n in root.get_tree().get_nodes_in_group(grup):
			# `CanvasLayer` da gizlenebilir ama ne Node3D ne CanvasItem'dır;
			# ilk sürüm onu eliyordu ve HUD grubu "varlık yok" diyordu.
			if n is Node3D or n is CanvasItem or n is CanvasLayer:
				_hedef.append(n)
		return
	# `qa_figure_nodes` depoda ZATEN VAR (`figureground.gd` onu kullanıyor).
	# Aynı kavram için ikinci bir ad uydurmak, bu depoda en sık kusur olan
	# kopyalama tuzağının ta kendisi olurdu: biri güncellenir, öteki unutulur.
	for n in root.find_children("*", "Node", true, false):
		for kanca in ["qa_gorunurluk_nodes", "qa_figure_nodes"]:
			if n.has_method(kanca):
				_hedef = n.call(kanca)
				return


func _gizle(g: bool) -> void:
	for n in _hedef:
		if is_instance_valid(n):
			n.set("visible", not g)


## Menü görünür mü? `GameShell._menu` bir `Control`; `qa_play()` onu gizler.
func _menude_mi() -> bool:
	if _kabuk == null or not is_instance_valid(_kabuk):
		return false
	var m = _kabuk.get("_menu")
	if m is Control:
		return (m as Control).is_visible_in_tree()
	return false


func _process(_d: float) -> bool:
	_f += 1
	if _f == 10:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				_kabuk = n
				# QA_NO_PLAY: menüyü BİLEREK açık bırakır — aşağıdaki
				# nöbetçinin KARŞI SINAMASI. Kanca olmadan sınama hiçbir
				# şeyi sınamaz (bir kez öyle yapıldı ve "geçti" sandım).
				if OS.get_environment("QA_NO_PLAY") == "":
					n.call("qa_play")
				break
		return false
	# OYNANIŞTA MIYIZ? Menü açıksa yeniden dene ve ölçümü ertele.
	# Altı denemede de açılmazsa ÖLÇME — sessiz sıfır yerine adıyla hata.
	if _f == 30 + _gecikme and _menude_mi():
		if _gecikme < 180:
			if _kabuk != null and is_instance_valid(_kabuk) \
					and OS.get_environment("QA_NO_PLAY") == "":
				_kabuk.call("qa_play")
			_gecikme += 30
			return false
		_menu_hata = true
		print("[GOR] HATA: menude kalindi — oynanis baslamadi")
		quit(1)
		return true
	if _f == 36 + _gecikme:
		# `QA_GIZLE`: ölçümden ÖNCE gizlenecek grup. "HUD müşterilerin ne
		# kadarını yiyor" gibi ÖRTÜLME sorularının tek dürüst cevabı,
		# örtenin olduğu ve olmadığı iki ölçümü karşılaştırmaktır.
		var giz := OS.get_environment("QA_GIZLE")
		if giz != "":
			for n in root.get_tree().get_nodes_in_group(giz):
				n.set("visible", false)
		return false
	if _f == 40 + _gecikme:
		_topla()
		if _hedef.is_empty():
			print("[GOR] HATA: olculecek varlik yok (QA_GRUP bos ve kanca yok)")
			quit(1)
			return true
		_a = root.get_texture().get_image()
		_gizle(true)
		return false
	if _f == 46 + _gecikme:
		var b := root.get_texture().get_image()
		_gizle(false)
		var w := _a.get_width()
		var h := _a.get_height()
		var n := 0
		var top := 0.0
		var parlak := 0
		var y0 := h
		var y1 := -1
		var x0 := w
		var x1 := -1
		for y in h:
			for x in w:
				var ca := _a.get_pixel(x, y)
				var cb := b.get_pixel(x, y)
				if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) < ESIK_FARK:
					continue
				var L := 0.2126 * ca.r + 0.7152 * ca.g + 0.0722 * ca.b
				n += 1
				top += L
				if L >= 0.65:
					parlak += 1
				y0 = mini(y0, y); y1 = maxi(y1, y)
				x0 = mini(x0, x); x1 = maxi(x1, x)
		# Kutu ile maske arasındaki fark ÖRTÜLME oranıdır — asıl teşhis bu.
		var kutu := maxi(x1 - x0, 0) * maxi(y1 - y0, 0)
		print("[GOR] adet=%d gorunur_px=%d kadraj=%%%.2f ort_L=%.3f parlak=%%%.1f kutu_px=%d ortulme=%%%.0f satir=%d-%d"
			% [_hedef.size(), n, float(n) / float(w * h) * 100.0,
			   top / maxf(n, 1), float(parlak) / maxf(n, 1) * 100.0, kutu,
			   (1.0 - float(n) / maxf(float(kutu), 1.0)) * 100.0, y0, y1])
		quit(0)
		return true
	return false
