extends SceneTree
## CİHAZ UYUMLULUĞU — arayüz farklı ekran oranlarında taşıyor mu?
##
## ═══════════════════════════════════════════════════════════════════════════
## NE ÖLÇÜYOR VE NEDEN
## ═══════════════════════════════════════════════════════════════════════════
##
## Oyunlar tek bir tasarım çözünürlüğüne göre yazıldı (720×1280 ya da 1280×720)
## ama piyasadaki telefonlar 16:9'dan 21:9'a, tabletler 4:3'e kadar değişiyor.
## `stretch/aspect="expand"` ayarı fazla alanı GİZLEMEZ, AÇAR: yani geniş bir
## telefonda oyun daha fazla alan görür. Çapayla (anchor) yerleştirilmiş arayüz
## buna uyum sağlar; MUTLAK PİKSEL konumuyla yerleştirilmiş olan sağlamaz —
## kimi öge ekran dışına taşar, kimi ortada asılı kalır.
##
## Bu koşum her ekran oranı için sahneyi kurar ve GÖRÜNÜR her `Control`
## düğümünün dikdörtgenini görünür alanla karşılaştırır. Taşan varsa adıyla
## bildirir. Ayrıca kare kaydeder ki göz de bakabilsin — bu depoda "ölçüt
## ekranın yerine geçmez" defalarca kanıtlandı.
##
## SINIRI: yalnız TAŞMAYI görür. "Çirkin duruyor", "çok küçük", "güvenli alana
## (çentik) giriyor" gibi şeyleri göremez; onlar için kayıtlı kareye bakmak
## gerekir. Çentik/safe-area ölçümü ayrıca yapılamıyor çünkü masaüstünde
## `DisplayServer.get_display_safe_area()` tüm ekranı döndürüyor.

var _f := 0
var _hedef := Vector2i(1080, 1920)
var _etiket := ""
var _cikti := ""

## ── MENÜYÜ ÖLÇME TUZAĞI — DESEN TARAMASI (2026-10-10) ──────────────────
## `qa_play()` çağrılıp doğrulanmazsa bu araç OYNANIŞ HUD'u yerine MENÜNÜN
## denetimlerini tarar ve "taşma yok" der. Bkz. KALAN_ISLER 0z-hh.
var _kabuk: Node = null
var _gecikme := 0


## Menü görünür mü? `GameShell._menu` bir `Control`; `qa_play()` onu gizler.
func _menude_mi() -> bool:
	if _kabuk == null or not is_instance_valid(_kabuk):
		return false
	var m = _kabuk.get("_menu")
	if m is Control:
		return (m as Control).is_visible_in_tree()
	return false


func _initialize() -> void:
	seed(12345)
	var e := OS.get_environment("ASPECT_W")
	if e != "":
		_hedef.x = int(e)
	e = OS.get_environment("ASPECT_H")
	if e != "":
		_hedef.y = int(e)
	_etiket = OS.get_environment("ASPECT_AD")
	_cikti = OS.get_environment("ASPECT_PNG")
	# Pencere boyutu sahne kurulmadan ÖNCE verilir; `_ready()` içinde ekran
	# ölçüsüne bakan kodlar (HUD kurulumu gibi) doğru değeri görsün.
	DisplayServer.window_set_size(_hedef)
	root.content_scale_size = Vector2i(
		int(ProjectSettings.get_setting("display/window/size/viewport_width")),
		int(ProjectSettings.get_setting("display/window/size/viewport_height")))
	root.add_child(load(ProjectSettings.get_setting("application/run/main_scene")).instantiate())


func _process(_d: float) -> bool:
	_f += 1
	if _f == 10:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				_kabuk = n
				# QA_NO_PLAY: nöbetçinin karşı sınaması (bkz. figureground.gd).
				if OS.get_environment("QA_NO_PLAY") == "":
					n.call("qa_play")
				break
	# OYNANIŞTA MIYIZ? Menü açıksa yeniden dene ve taramayı ertele.
	if _f == 100 + _gecikme and _menude_mi():
		if _gecikme < 180:
			if _kabuk != null and is_instance_valid(_kabuk) \
					and OS.get_environment("QA_NO_PLAY") == "":
				_kabuk.call("qa_play")
			_gecikme += 30
			return false
		print("[ASPECT] HATA: menude kalindi — oynanis baslamadi")
		quit(1)
		return true
	if _f == 120 + _gecikme:
		var gorunur := root.get_viewport().get_visible_rect()
		var tasan: Array[String] = []
		var sayilan := 0
		for n in root.find_children("*", "Control", true, false):
			var c := n as Control
			if not c.is_visible_in_tree():
				continue
			if c.size.x <= 0.0 or c.size.y <= 0.0:
				continue
			# Tam ekran kaplayan katmanlar (karartma, arka plan) taşma sayılmaz;
			# onların işi zaten ekranı doldurmak.
			if c.size.x >= gorunur.size.x and c.size.y >= gorunur.size.y:
				continue
			sayilan += 1
			var r := Rect2(c.global_position, c.size)
			var d_sol := gorunur.position.x - r.position.x
			var d_ust := gorunur.position.y - r.position.y
			var d_sag := r.end.x - gorunur.end.x
			var d_alt := r.end.y - gorunur.end.y
			var en := maxf(maxf(d_sol, d_ust), maxf(d_sag, d_alt))
			# 2 piksel tolerans: yuvarlama farkları taşma sayılmasın.
			if en > 2.0:
				# Adsız düğümlerde ad işe yaramaz (@Button@41 gibi); metin,
				# konum ve EBEVEYN zinciri gerçek kimliği verir.
				var yol := c.name
				var ust := c.get_parent()
				var derinlik := 0
				while ust != null and derinlik < 3:
					yol = "%s/%s" % [ust.name, yol]
					ust = ust.get_parent()
					derinlik += 1
				var yazi := ""
				if c is Button:
					yazi = (c as Button).text
				elif c is Label:
					yazi = (c as Label).text.substr(0, 20)
				tasan.append("%s '%s' konum=%s boyut=%s tasma=%dpx" % [
					yol, yazi, c.global_position, c.size, int(en)])
		# GERÇEK görünür alan da basılır: "istenen boyut" ile "olan boyut" aynı
		# olmayabilir ve öyleyse bu koşum hiçbir şey ölçmüyor demektir.
		print("[ASPECT] %s istenen=%dx%d gercek=%dx%d kontrol=%d tasan=%d" % [
			_etiket, _hedef.x, _hedef.y,
			int(gorunur.size.x), int(gorunur.size.y), sayilan, tasan.size()])
		for t in tasan.slice(0, 6):
			print("[TASAN] %s" % t)
		if _cikti != "":
			root.get_viewport().get_texture().get_image().save_png(_cikti)
		quit()
		return true
	return false
