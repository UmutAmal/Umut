extends SceneTree
## KAPLAMA PANELLERİNDE ÇAKIŞMA — düğmeler içeriğin ÜSTÜNE biniyor mu?
##
## ÖLÇÜLEN KUSUR (tema seçici): panel yüksekliği
## `ph = 94 + satır*(kart+16) + 82` idi; alt pay 82. Ama düğmeler `ph-138`'den
## başlayıp `ph-10`'da bitiyor — 128 px yer kaplıyorlar. İçerik `ph-82`'de
## bittiği için DİL DÜĞMESİ son tema satırının üstüne biniyordu: cihazda
## "ENGLISH" düğmesi "Retro" temasının renk örneklerini örtüyordu.
##
## Tema sayısı arttıkça satır sayısı artıyor; bu yüzden sabit pay kırılgan.
## Test panelin TÜM çocuklarını gerçek dikdörtgenleriyle karşılaştırır.
## Exit 0 = PASS.
var _f := 0
var _m: Node

func _initialize() -> void:
	root.size = Vector2i(
		int(ProjectSettings.get_setting("display/window/size/viewport_width", 720)),
		int(ProjectSettings.get_setting("display/window/size/viewport_height", 1280)))
	_m = (load(String(ProjectSettings.get_setting("application/run/main_scene", ""))) as PackedScene).instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	if _f == 6:
		# TUZAK: `await` kullanıp hemen `return true` dönmek ana döngüyü
		# beklemeden kapatır ve test HİÇ ÇIKTI VERMEDEN biter. Kare sayacı.
		if not _m.has_method("_show_theme_picker"):
			print("[çakışma] tema seçiciyi açacak yöntem bulunamadı")
			quit(1)
			return true
		_m.call("_show_theme_picker")
		return false
	if _f < 10:
		return false
	# Seçici `_overlay` (CanvasLayer, katman 20) İÇİNDE kurulur. `_m`'den
	# aramak OYUN TAHTASINI buluyordu (640×640 Panel) ve test BOŞA GEÇİYORDU:
	# "0 düğme · 0 içerik öğesi · çakışma yok". Boşa geçen test, olmayandan
	# kötüdür — doğru kökten aranır.
	var kaplama = _m.get("_overlay")
	if kaplama == null:
		print("[çakışma] kaplama açılmadı")
		quit(1)
		return true
	var panel := _panel(kaplama as Node)
	if panel == null:
		print("[çakışma] tema paneli bulunamadı")
		quit(1)
		return true
	var dugmeler: Array = []
	var digerleri: Array = []
	for c in panel.get_children():
		var ct := c as Control
		if ct == null or not ct.visible:
			continue
		if ct is Button:
			dugmeler.append(ct)
		else:
			digerleri.append(ct)
	var hata := 0
	for b in dugmeler:
		var br: Rect2 = (b as Control).get_rect()
		for o in digerleri:
			var orr: Rect2 = (o as Control).get_rect()
			if not br.intersects(orr):
				continue
			var kesisim := br.intersection(orr)
			if kesisim.size.x > 2.0 and kesisim.size.y > 2.0:
				print("[çakışma] '%s' düğmesi '%s' ile %.0f×%.0f px çakışıyor" % [
					(b as Button).text, o.name, kesisim.size.x, kesisim.size.y])
				hata += 1
		if br.end.y > panel.size.y + 0.5:
			print("[çakışma] '%s' panelden taşıyor: alt=%.1f > %.1f" % [
				(b as Button).text, br.end.y, panel.size.y])
			hata += 1
	if hata > 0:
		print("[çakışma] %d sorun" % hata)
		quit(1)
		return true
	print("[çakışma] tema paneli: %d düğme · %d içerik öğesi · çakışma yok" % [
		dugmeler.size(), digerleri.size()])
	quit(0)
	return true


func _panel(n: Node) -> Panel:
	for c in n.get_children():
		if c is Panel and (c as Panel).size.y > 300.0:
			return c as Panel
		var a := _panel(c)
		if a != null:
			return a
	return null
