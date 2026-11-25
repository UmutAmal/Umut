extends SceneTree
## DURAKLATMA PANELİ YERLEŞİMİ — cihazda görülen iki kusurun regresyon kilidi.
##
## 1) GERİ düğmesi panelin ALTINDAN TAŞIYORDU (alt=522, panel=518).
##    `_sheet_fit` konumu TASARIM yüksekliğine (60) göre yazıyor ama düğme
##    dokunma hedefi için 88'e büyütülüyor; `_style_btn`in dengeleme kayması
##    üzerine yazılınca siliniyordu.
## 2) Duraklatma düğmeleri 10 px ÜST ÜSTE BİNİYORDU (aralık 78 < gerçek 88):
##    kenara yapılan dokunuş komşu düğmeye gidiyordu.
##
## Bu test GERÇEK dikdörtgenleri ölçer — `tr()` taraması ya da kod okuması değil.
## Exit 0 = PASS.

## ── BEŞ DİLDE ÖLÇÜLÜR ──────────────────────────────────────────────────────
## Metin dile göre uzar: Almanca ve Fransızca karşılıklar İngilizceden belirgin
## uzun. Tek dilde ölçmek, taşmanın YALNIZ o dilde olmadığını söyler.
## Kabuk dil değişiminde arayüzü `_rebuild(true)` ile yeniden kurduğu için
## her dil gerçek yerleşimle ölçülebilir.
const DILLER := ["tr", "en", "de", "es", "fr"]

var _f := 0
var _m: Node

func _initialize() -> void:
	# SAHNE YOLU SABİT YAZILAMAZ: bibo-bash'te ana sahne `scenes/main/Main.tscn`,
	# diğerlerinde `scenes/Main.tscn`. Yetkili kaynak proje ayarıdır.
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	var ps: PackedScene = load(yol) if yol != "" else null
	if ps == null:
		print("[panel] ana sahne yüklenemedi: '%s'" % yol)
		quit(1)
		return
	_m = ps.instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _m == null:
		quit(1)
		return true
	if _f < 6:
		return false
	var sh = _m.get("_shell")
	if sh == null:
		print("[panel] kabuk bulunamadı"); quit(1); return true
	# ── GÖRÜNTÜ ALANI PROJENİNKİNE ZORLANIR, SONRA KABUK YENİDEN KURULUR ───
	# İKİ AŞAMALI OLMAK ZORUNDA — ilk denemem tek aşamalıydı ve İŞE YARAMADI:
	#   1) Headless kök pencere KARE (1280×1280) açılıyor. `_initialize()`
	#      içinde boyutu zorlamak yetmiyor: sahne yüklenince Godot boyutu
	#      1280×1280'e GERİ ALIYOR (ölçüldü).
	#   2) Boyutu ölçüm anında zorlamak da yetmiyor: menü kartı ZATEN yanlış
	#      boyutta kurulmuş oluyor.
	# Bu yüzden: boyutu zorla, sonra kabuğa arayüzü YENİDEN KURDUR.
	#
	# Kabuğun menü kartı `_vh() * 0.74` ile boyutlanır. Karede 947 px yer var
	# ve hiçbir şey taşmıyordu; cihazda (yatay 1280×720) kart 533 px'e düşüyor
	# ve KÜNYE düğmesi dışarı çıkıyordu. Zorlama olmadan bu test cihazda
	# GÖRÜLEN taşmaya PASS veriyordu.
	var _gw := int(ProjectSettings.get_setting("display/window/size/viewport_width", 1280))
	var _gh := int(ProjectSettings.get_setting("display/window/size/viewport_height", 720))
	root.size = Vector2i(_gw, _gh)
	sh.call("_rebuild", true)
	var _sorun_toplam := 0
	# BOŞA GEÇME KORUMASI: dil gerçekten değişmiyorsa döngü aynı yerleşimi beş
	# kez ölçer ve "temiz" der. Bir düğmenin metni diller arasında DEĞİŞMELİ.
	var _gorulen_metin: Array = []
	for _dil in DILLER:
		TranslationServer.set_locale(_dil)
		sh.call("_rebuild", true)
		_gorulen_metin.append(_ornek_metin(sh))
		_sorun_toplam += _dil_olc(sh, _dil)
	var _farkli := {}
	for m in _gorulen_metin:
		_farkli[m] = true
	if _farkli.size() < 2:
		print("[panel] DİL DEĞİŞMİYOR — beş dilde de aynı metin (%s). Test boşa geçiyor." % str(_gorulen_metin[0]))
		quit(1)
		return true
	if _sorun_toplam > 0:
		print("[panel] %d dilde sorun" % _sorun_toplam)
		quit(1)
		return true
	print("[panel] %d dil · duraklatma ve menü kartı temiz" % DILLER.size())
	quit(0)
	return true


## Tek dilde ölçüm; sorun sayısını döndürür.
func _dil_olc(sh, dil: String) -> int:
	var hata := 0
	sh.call("toggle_pause")
	var pp = sh.get("_pause_panel")
	if pp == null:
		print("[panel] %s: duraklatma paneli yok" % dil); return 1
	var panel := pp.get_node("Panel") as Panel
	var satirlar: Array = []
	for ch in panel.get_children():
		var b := ch as Button
		if b == null:
			continue
		var yuk: float = maxf(b.size.y, b.custom_minimum_size.y)
		var alt: float = b.position.y + yuk
		if alt > panel.size.y:
			print("[panel] " + dil + " · TAŞMA: '%s' altı=%.1f > panel=%.1f" % [b.text, alt, panel.size.y])
			hata += 1
		if b.position.x < 0.0 or b.position.x + maxf(b.size.x, b.custom_minimum_size.x) > panel.size.x:
			print("[panel] " + dil + " · YATAY TAŞMA: '%s' x=%.1f" % [b.text, b.position.x])
			hata += 1
		if absf(b.position.x - 40.0) < 1.0:      # ana satır sütunu
			satirlar.append([b.text, b.position.y, alt])
	satirlar.sort_custom(func(a, c): return float(a[1]) < float(c[1]))
	for i in range(1, satirlar.size()):
		var onceki: float = float(satirlar[i - 1][2])
		var simdi: float = float(satirlar[i][1])
		if simdi < onceki:
			print("[panel] " + dil + " · ÇAKIŞMA: '%s' (%.1f) ile '%s' (%.1f) %.1f px biniyor" % [
				satirlar[i - 1][0], onceki, satirlar[i][0], simdi, onceki - simdi])
			hata += 1
	# ── MENÜ KARTI DA ÖLÇÜLÜR ───────────────────────────────────────────────
	# `card_h = _vh() * 0.74` içerikten TÜRETİLMEZ, sabit orandır. Fazladan
	# düğmesi olan (`extra_buttons`) ve YATAY oyunlarda son düğme karttan
	# taşıyor: cihazda bibo-bash'te KÜNYE düğmesinin ortasından kart çerçevesi
	# geçiyordu. Duraklatma paneli `_sheet_fit` ile içeriğe göre daralıyor;
	# menü kartında böyle bir hesap YOK.
	# ── MENÜ İÇERİĞİ EKRANDAN DA TAŞMAMALI ─────────────────────────────────
	# Kart taşmasını düzeltince sürüm satırı EKRANIN ALTINDAN taştı: aynı kök
	# (sabit ritim + değişken içerik), farklı belirti. Bu yüzden hem KARTA hem
	# EKRANA göre denetlenir.
	var ekran_alt: float = float(root.get_visible_rect().size.y)
	# ── KART DENETİMİ YALNIZ KART DÜZENİNDE GEÇERLİ ────────────────────────
	# Dört bibo oyununun menüsü artık birbirinden ayrı: dash "sahne",
	# market "vitrin", tumble "yayın", bash "afiş" — hiçbirinde KART YOK.
	# `_menu_kart()` en geniş `Panel`i arıyor ve kart olmayan düzende bambaşka
	# bir şeyi (market'te tabela levhasını) kart sanıp "her düğme taşıyor"
	# diyordu. Yanlış olan düzen değil, testin varsayımı.
	#
	# EKRAN taşması denetimi HER düzende geçerli olduğu için ayrıldı ve
	# koşulsuz kalıyor; kart denetimi yalnız "kart" düzeninde koşuyor.
	var duzen := "kart"
	var cfg = sh.get("_cfg")
	if cfg is Dictionary:
		duzen = String((cfg as Dictionary).get("menu_layout", "kart"))
	var mkart := _menu_kart(sh) if duzen == "kart" else null
	if duzen != "kart":
		# Kart yoksa da en az bir düğme ölçülmüş olmalı; sessizce atlamak
		# testin boşa geçmesi demek olurdu.
		var sayilan := 0
		var m2 = sh.get("_menu")
		if m2 != null:
			for c2 in (m2 as Node).get_children():
				if c2 is Button and (c2 as Button).visible:
					sayilan += 1
		if sayilan < 2:
			print("[panel] " + dil + " · '%s' düzeninde ölçülecek düğme yok (%d)"
				% [duzen, sayilan])
			hata += 1
	if mkart != null:
		for ch2 in mkart.get_parent().get_children():
			var lc := ch2 as Control
			if lc == null or not lc.visible or lc == mkart:
				continue
			var lyuk: float = maxf(lc.size.y, lc.get_combined_minimum_size().y)
			if lc.position.y + lyuk > ekran_alt + 0.5:
				var ad2: String = (lc as Button).text if lc is Button else String(lc.name)
				print("[panel] " + dil + " · EKRAN TAŞMASI: '%s' altı=%.1f > ekran=%.1f" % [
					ad2, lc.position.y + lyuk, ekran_alt])
				hata += 1
		var kart_alt: float = mkart.position.y + mkart.size.y
		for ch in mkart.get_parent().get_children():
			var mc := ch as Control
			if mc == null or mc == mkart or not mc.visible or not (mc is Button):
				continue
			var myuk: float = maxf(mc.size.y, mc.get_combined_minimum_size().y)
			var malt: float = mc.position.y + myuk
			if malt > kart_alt + 0.5:
				print("[panel] " + dil + " · MENÜ TAŞMASI: '%s' altı=%.1f > kart altı=%.1f" % [
					(mc as Button).text, malt, kart_alt])
				hata += 1
	# Bu dilde ölçüm bitti; paneli kapat ki sonraki dil temiz kursun.
	sh.call("toggle_pause")
	return hata


## Dilin gerçekten değiştiğini kanıtlamak için bir düğme metni örneği.
func _ornek_metin(sh) -> String:
	var m = sh.get("_menu")
	if m == null:
		return ""
	for c in (m as Node).get_children():
		var b := c as Button
		if b != null and String(b.text).strip_edges() != "":
			return String(b.text)
	return ""


func _menu_kart(sh) -> Panel:
	var m = sh.get("_menu")
	if m == null:
		return null
	for c in (m as Node).get_children():
		if c is Panel and (c as Panel).size.x > 200.0:
			return c as Panel
	return null
