extends SceneTree
## MENÜ DİKEY ERİŞİLEBİLİRLİK — her satıra gerçekten DOKUNULABİLİYOR MU?
##
## Kart içeriğe göre büyüyor ama `size.y * 0.96` tavanı var. İçerik tavanı
## aşınca taşan satırlar EKRANIN DIŞINA çıkıyordu; ÖLÇÜLDÜ: "YENİ OYUN"
## düğmesinin mutlak altı 776.4, ekran 720 — oyunun BİRİNCİL EYLEMİ kısmen
## dokunulamaz hâldeydi. Menü satır sayısı duruma göre değiştiği için bu
## istisna değil normal bir durum.
##
## KURAL: kartın içindeki her Control ya karta sığar, ya da kaydırılabilir bir
## kabın (`ScrollContainer`) içindedir. İkisi de değilse ERİŞİLEMEZ demektir.
##
## GÖRÜNTÜ ALANI TUZAĞI: headless kök pencere KARE açılır (1280×1280) ve sahne
## yüklenince Godot boyutu GERİ ALIR. Bu yüzden boyut ÖNCE zorlanır, sahne
## SONRA kurulur — tersi sessizce yanlış ölçer.
var _f := 0
var _m: Node
var _gw := 0
var _gh := 0

func _initialize() -> void:
	_gw = int(ProjectSettings.get_setting("display/window/size/viewport_width", 1280))
	_gh = int(ProjectSettings.get_setting("display/window/size/viewport_height", 720))

func _process(_d: float) -> bool:
	_f += 1
	if _f <= 2:
		root.size = Vector2i(_gw, _gh)
		if _f == 2:
			_m = load("res://scenes/Main.tscn").instantiate()
			root.add_child(_m)
		return false
	if _f < 8:
		return false
	var ekran: float = root.get_visible_rect().size.y
	var card := _kart(_m)
	if card == null:
		print("[dikey] menü kartı bulunamadı")
		quit(1)
		return true
	var hata := 0
	var kaydirilabilir: ScrollContainer = null
	for ch in card.get_children():
		if ch is ScrollContainer:
			kaydirilabilir = ch as ScrollContainer
	if kaydirilabilir != null:
		# Kaydırılabilir: kabın kartı — SABİT ALT ŞERİT DIŞINDA — doldurduğunu
		# ve içeriğin en derin satırını kapsadığını doğrula; yoksa alt satırlara
		# ulaşılamaz.
		#
		# SABİT ALT ŞERİT (2026-08-31): "YENİ OYUN" artık kaydırmanın İÇİNDE
		# değil, kartın altına çapalı sabit bir şeritte duruyor — çünkü
		# listenin en altındayken kaydırma penceresinin dışında kalıyor ve
		# oyunu ilk açan oyuncu onu HİÇ GÖRMÜYORDU (bkz.
		# `menu_birincil_gorunur.gd`). Bu yüzden kabın kartı TAM doldurması
		# artık yanlış bir beklenti; doğru beklenti şeridin bıraktığı yeri
		# doldurmasıdır. Şerit yüksekliği kartın doğrudan çocuğu olan
		# düğmelerden ÖLÇÜLÜR — sabit yazmak, düğme sayısı değişince
		# (kayıt varsa "KALDIĞIN YERDEN DEVAM" da eklenir) sessizce yanlış olur.
		var serit_ust := card.size.y          # şerit yoksa kart tabanı
		for ch3 in card.get_children():
			var b3 := ch3 as Button
			if b3 != null and b3.visible:
				serit_ust = minf(serit_ust, b3.position.y)
		# Kaydırma alanı şeridin ÜSTÜNDE bitmeli (altına girerse düğmeyi örter)
		# ve ona YAKIN bitmeli (erken biterse boşuna yer harcar).
		if kaydirilabilir.size.y > serit_ust + 1.0:
			print("[dikey] kaydırma şeridin ALTINA giriyor: %.1f > %.1f" % [
				kaydirilabilir.size.y, serit_ust])
			hata += 1
		elif kaydirilabilir.size.y < serit_ust - 24.0:
			print("[dikey] kaydırma erken bitiyor: %.1f, şerit %.1f'de başlıyor" % [
				kaydirilabilir.size.y, serit_ust])
			hata += 1
		for ic in kaydirilabilir.get_children():
			var icc := ic as Control
			if icc == null:
				continue
			var derin: float = 0.0
			for c2 in icc.get_children():
				var cc := c2 as Control
				if cc == null or not cc.visible:
					continue
				derin = maxf(derin, cc.position.y + maxf(cc.size.y, cc.get_combined_minimum_size().y))
			if icc.custom_minimum_size.y + 0.5 < derin:
				print("[dikey] kaydırma içeriği eksik: en derin satır %.1f > içerik %.1f" % [
					derin, icc.custom_minimum_size.y])
				hata += 1
			else:
				print("[dikey] kaydırılabilir · içerik %.0f px · kart %.0f px · en derin %.1f" % [
					icc.custom_minimum_size.y, card.size.y, derin])
	else:
		for ch2 in card.get_children():
			var c := ch2 as Control
			if c == null or not c.visible:
				continue
			var alt: float = c.position.y + maxf(c.size.y, c.get_combined_minimum_size().y)
			var ad: String = (c as Button).text if c is Button else String(c.name)
			if card.position.y + alt > ekran + 0.5:
				print("[dikey] EKRAN DIŞI: '%s' mutlak alt=%.1f > ekran=%.0f" % [
					ad, card.position.y + alt, ekran])
				hata += 1
			elif alt > card.size.y + 0.5:
				print("[dikey] KART TAŞMASI: '%s' alt=%.1f > kart=%.1f" % [ad, alt, card.size.y])
				hata += 1
	if hata > 0:
		print("[dikey] %d sorun" % hata)
		quit(1)
		return true
	print("[dikey] menünün her satırı erişilebilir (ekran %.0f px)" % ekran)
	quit(0)
	return true

func _kart(n: Node) -> Panel:
	for c in n.get_children():
		if c is Panel and (c as Panel).size.x > 300.0:
			return c as Panel
		var a := _kart(c)
		if a != null:
			return a
	return null
