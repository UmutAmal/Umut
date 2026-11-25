extends SceneTree
## METİN TAŞMASI — KUTUSUNDAN ÇIKAN YAZIYI BEŞ DİLDE ARAR.
##
## NEDEN DEPO GENELİ: taşma ölçütü sekiz oyunun YALNIZ BİRİNDE vardı
## (`okey-classic/tests/menu_tasma.gd`) ve o da tek bir karta bakıyordu.
## Yani punto değiştiren her değişiklik yedi oyunda KÖR yapılıyordu —
## arayüz kiti etiket merdivenini bağlamanın önkoşulu bu ağın kurulması.
##
## Godot düğme ve etiketleri metin sığmazsa KENDİLİĞİNDEN genişler:
## `size` atansa bile gerçek dikdörtgen büyür. Türkçe/Almanca metinler
## İngilizceden belirgin uzun; tasarım İngilizceye göre yapılmışsa taşma
## yalnız o dillerde görünür ve İngilizce cihazda hiç fark edilmez.
##
## ── YANLIŞ ALARMDAN KAÇINMAK (bu depoda pahalı bir ders) ────────────────
## Her çocuk-ebeveyn çifti denetlenmez; yalnız KUTU olan ebeveynler:
## Panel / PanelContainer / Button. Bir `VBoxContainer`dan taşmak normaldir
## (yerleşim kaydırır), bir PANELDEN taşmak kusurdur.
## `clip_contents` açık ebeveyn atlanır — kırpma BİLİNÇLİ bir karardır.
## Eşik oran: kutunun dışında kalan genişlik, çocuğun genişliğinin %4'ünden
## fazlaysa bildirilir; 1-2 pikselllik kenar yumuşatma payı elenir.
const DILLER := ["tr", "en", "de", "es", "fr"]
const PAY_ORAN := 0.04
var _f := 0
var _m: Node
var _i := 0
var _bulgular: Array = []
var _tasan_kutular: Dictionary = {}
## Kaç yazı GERÇEKTEN ölçüldü. Sıfırsa "taşma yok" bir şey söylemiyordur.
var _olculen := 0
## QA_EKRAN — ölçülecek ekranın adı ("" = ana sahne).
var _ekran := ""

func _initialize() -> void:
	_ekran = OS.get_environment("QA_EKRAN")
	_kur()

func _kur() -> void:
	TranslationServer.set_locale(DILLER[_i])
	var yol := OS.get_environment("QA_SAHNE")
	if yol == "" or not ResourceLoader.exists(yol):
		yol = String(ProjectSettings.get_setting("application/run/main_scene", ""))
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)
	_f = 0

func _ekran_etiket() -> String:
	return _ekran if _ekran != "" else "oynanis"


func _kutu_mu(c: Node) -> bool:
	return c is Panel or c is PanelContainer or c is Button

func _gercek(c: Control) -> Vector2:
	# Gerçek dikdörtgen: yerleşim oturmamışsa `size` 0 kalabilir; yazı
	# tipinden hesaplanan en küçük boy yetkili ölçüdür (bkz. hud_backdrop).
	return Vector2(maxf(c.size.x, c.get_combined_minimum_size().x),
				   maxf(c.size.y, c.get_combined_minimum_size().y))


## ── ÖLÇÜLEN ŞEY KUTU DEĞİL, YAZININ KENDİSİ ────────────────────────────
##
## İlk sürüm `Control`ün dikdörtgenini kullanıyordu ve aurora-2048'de
## YANLIŞ ALARM verdi: SKOR panelindeki "0" etiketi 300×103 bir kutuda ve
## kutu 118 px'lik panelden %30 taşıyor — ama KAREYE BAKILDI, "0" panelin
## tam ortasında, hiçbir kırpılma yok. Etiketin kutusu satır boşluğunu da
## içeriyor; harf onun küçük bir parçası.
##
## Kusur "kutu taştı" değil "YAZI KIRPILDI"dır. Ölçü artık yazı tipinden
## gelen gerçek metin boyu; kutu yalnız konum için kullanılır.
func _yazi_boyu(c: Control) -> Vector2:
	var metin := ""
	var hiza := HORIZONTAL_ALIGNMENT_LEFT
	if c is Button:
		metin = (c as Button).text
	elif c is Label:
		metin = (c as Label).text
		hiza = (c as Label).horizontal_alignment
	if metin.strip_edges() == "":
		return Vector2.ZERO
	var f := c.get_theme_font("font")
	if f == null:
		return _gercek(c)
	var punto := c.get_theme_font_size("font_size")
	if punto <= 0:
		punto = 16
	# ⚠ SARMALI ETİKET TEK SATIR SANILMAZ. `get_string_size` metni TEK
	# SATIR ölçer; `autowrap_mode` açık bir etiket ekranda iki satıra
	# sarılıyorken bu ölçü kutudan taşıyormuş gibi görünür. Ölçüldü
	# (2026-11-20): yerleşim kaplarının içine inilir inilmez payanda
	# künyesinde DOĞRU duran metin 18 sahte bulgu üretti — sarılan her
	# satır bir kez. Sarmalı etikette yetkili ölçü ÇOK SATIRLI boydur.
	if c is Label and (c as Label).autowrap_mode != TextServer.AUTOWRAP_OFF \
			and c.size.x > 1.0:
		return f.get_multiline_string_size(metin, hiza, c.size.x, punto)
	var b := f.get_string_size(metin, hiza, -1.0, punto)
	# Düğmede yazı kutunun içine payla oturur; stylebox payı eklenir.
	if c is Button:
		var sb := c.get_theme_stylebox("normal")
		if sb != null:
			b.x += sb.content_margin_left + sb.content_margin_right
			b.y += sb.content_margin_top + sb.content_margin_bottom
	return b

## ⚠ DOĞRUDAN ÇOCUK YETMEZ — YERLEŞİM KAPLARININ İÇİNE İNİLİR.
##
## İlk sürüm yalnız `p.get_children()` doğrudan çocuklarına bakıyordu ve
## metin olmayan her çocukta `continue` diyordu. Oysa bu depodaki HER
## perde şöyle kuruluyor:
##     PanelContainer → MarginContainer → VBoxContainer → Label
## Yani panelin DOĞRUDAN çocuğu hiçbir zaman yazı değil; araç o ekranda
## HİÇBİR ŞEY ölçmüyordu. Karşıt sınamayla ölçüldü (2026-11-20): payanda
## künyesindeki gizlilik satırları 22 puntodan 72 puntoya çıkarıldı —
## perde tanınmaz hâlde taştı — ve araç "✓ taşma yok (beş dil)" dedi.
##
## Yani perdeleri açmak (QA_EKRAN) TEK BAŞINA yetmiyordu: ekran kuruluyor,
## sonda içine bakmıyordu. Kapının açık olması ölçüldüğü anlamına gelmez.
func _gez(n: Node) -> void:
	var p := n as Control
	if p != null and _kutu_mu(p) and p.is_visible_in_tree() and not p.clip_contents:
		var kutu := _gercek(p)
		# ⚠ İKİNCİ TAŞMA SINIFI: KUTUNUN KENDİSİ EKRANDAN TAŞAR.
		# Perdeler içeriğe göre büyüyor (sabit boy değil). İçerik uzayınca
		# yazı kutusundan taşmaz — KUTU büyür ve ekranın dışına çıkar.
		# Bu perdelerde kaydırma yok, yani dışarıda kalan satır OKUNAMAZ.
		# Ölçüldü: payanda künyesi 72 puntoya çıkarıldığında panel 2423 px
		# oldu (ekran 1920) ve yazı ölçümü bunu GÖRMÜYORDU.
		if not (p is Button):
			var ekran_h := float(ProjectSettings.get_setting(
					"display/window/size/viewport_height", 0))
			var ekran_w := float(ProjectSettings.get_setting(
					"display/window/size/viewport_width", 0))
			if ekran_h > 0.0 and (kutu.y > ekran_h or kutu.x > ekran_w):
				var anahtar := "%s[%s]%s" % [DILLER[_i], _ekran_etiket(),
						String(p.name).substr(0, 18)]
				if not _tasan_kutular.has(anahtar):
					_tasan_kutular[anahtar] = true
					_bulgular.append(("%s[%s] · %s EKRANDAN TAŞIYOR: "
							+ "%.0fx%.0f > %.0fx%.0f (perde kaydırılamaz, "
							+ "dışarıdaki satır okunamaz)") % [
							DILLER[_i], _ekran_etiket(),
							String(p.name).substr(0, 18),
							kutu.x, kutu.y, ekran_w, ekran_h])
		# ⚠ DÜĞMENİN KENDİ YAZISI KENDİ DİKDÖRTGENİNE SIĞMALI (2026-11-22).
		# Araç düğmeyi yalnız KUTU (ebeveyn) olarak tanıyordu; düğmenin
		# kendi yazısı yalnız düğme BAŞKA bir kutunun çocuğuysa ölçülüyordu.
		# Oysa bu depoda düğmeler çoğunlukla düz bir `VBoxContainer` içinde
		# duruyor ve o kabın Panel atası yok. Sonuç ölçüldü: payanda'nın
		# salon · oyun · hedef · günlük · kule ekranlarında SIFIR yazı
		# ölçülüyordu — yani "✓ taşma yok" hiçbir şey söylemiyordu.
		# Düğme yazısının kendi düğmesinden taşması, atasından bağımsız
		# olarak kusurdur: tıklanan şey okunamıyor demektir.
		if p is Button:
			var gb := _yazi_boyu(p)
			if gb != Vector2.ZERO:
				_olculen += 1
				var ox: float = maxf(0.0, gb.x - kutu.x) / maxf(gb.x, 1.0)
				var oy: float = maxf(0.0, gb.y - kutu.y) / maxf(gb.y, 1.0)
				if ox > PAY_ORAN or oy > PAY_ORAN:
					_bulgular.append(("%s[%s] · DÜĞME '%s' kendi kutusuna "
							+ "SIĞMIYOR: x %%%d · y %%%d (yazı %.0fx%.0f, "
							+ "düğme %.0fx%.0f)") % [
							DILLER[_i], _ekran_etiket(),
							(p as Button).text.substr(0, 22),
							int(ox * 100.0), int(oy * 100.0),
							gb.x, gb.y, kutu.x, kutu.y])
		for ch in p.get_children():
			_olc(p, kutu, ch)
	for ch in n.get_children():
		_gez(ch)


## `p` kutusunun içindeki `ch` alt ağacındaki yazıları ölçer.
## Yazı olmayan Control'ler (VBox, Margin, Center…) yerleşim kabıdır:
## onlardan taşmak normaldir, ama İÇLERİNDEKİ yazı kutudan taşarsa kusurdur.
func _olc(p: Control, kutu: Vector2, ch: Node) -> void:
	var c := ch as Control
	if c == null or not c.is_visible_in_tree():
		return
	if not (c is Label or c is Button or c is RichTextLabel):
		# İç içe kap: kendi kırpıyorsa (ScrollContainer) içine girilmez,
		# kırpma BİLİNÇLİ bir karardır. Kutu olan çocuk ayrıca `_gez` ile
		# kendi başına da ölçülür.
		if not c.clip_contents:
			for g in ch.get_children():
				_olc(p, kutu, g)
		return
	var g2 := _yazi_boyu(c)
	if g2 == Vector2.ZERO:
		return                       # boş yazı taşamaz
	_olculen += 1
	# Yazı, kutusunun içinde hizasına göre durur; en kötü durum
	# (sola/üste yaslı) alınır — orta hizada taşma daha azdır.
	var kutu_c := _gercek(c)
	var ofs := Vector2.ZERO
	if c is Label:
		var l := c as Label
		if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
			ofs.x = maxf(0.0, (kutu_c.x - g2.x) * 0.5)
		elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
			ofs.x = maxf(0.0, kutu_c.x - g2.x)
		if l.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
			ofs.y = maxf(0.0, (kutu_c.y - g2.y) * 0.5)
		elif l.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM:
			ofs.y = maxf(0.0, kutu_c.y - g2.y)
	# ⚠ KONUM GENELDEN ALINIR: `c.position` yalnız DOĞRUDAN çocukta kutuya
	# göredir; iki kap aşağıdaki bir etikette anlamsız olur.
	var sol := c.global_position - p.global_position + ofs
	var tasma_x: float = maxf(0.0, (sol.x + g2.x) - kutu.x) + maxf(0.0, -sol.x)
	var tasma_y: float = maxf(0.0, (sol.y + g2.y) - kutu.y) + maxf(0.0, -sol.y)
	var oran_x: float = tasma_x / maxf(g2.x, 1.0)
	var oran_y: float = tasma_y / maxf(g2.y, 1.0)
	if oran_x > PAY_ORAN or oran_y > PAY_ORAN:
		var yazi := ""
		if c is Button:
			yazi = (c as Button).text
		elif c is Label:
			yazi = (c as Label).text
		_bulgular.append("%s[%s] · %s içinde '%s' taşıyor: x %%%d · y %%%d (çocuk %.0fx%.0f, kutu %.0fx%.0f)" % [
			DILLER[_i], _ekran_etiket(), String(p.name).substr(0, 18), yazi.substr(0, 22),
			int(oran_x * 100.0), int(oran_y * 100.0), g2.x, g2.y, kutu.x, kutu.y])

## ── OYUNU BAŞLAT: MENÜYÜ ÖLÇMEK HİÇBİR ŞEY ÖLÇMEMEKTİR ──────────────────
## İlk sürüm yalnız sahneyi yükleyip 8 kare bekliyordu. Karşı sınama bunu
## ANINDA yakaladı: bibo-market'in gün-sonu paneline kasıtlı 96 punto bir
## metin konup taşma üretildi ve araç "✓ taşma yok" dedi — çünkü o panel
## MENÜDEYKEN hiç kurulmamış oluyor. Bu depoda aynı tuzağa `standards.py`,
## `figureground` ve görsel referanslar da düşmüştü; yeni araç ondan muaf
## değil. Oynanış HUD'u kurulmadan taşma ölçülemez.
func _oyna(n: Node) -> bool:
	if n.has_method("hide_menu"):
		paused = false
		n.call("hide_menu")
		var cfg = n.get("_cfg")
		if cfg is Dictionary and cfg.has("on_play"):
			var cb = cfg["on_play"]
			if cb is Callable and (cb as Callable).is_valid():
				(cb as Callable).call()
		return true
	for c in n.get_children():
		if _oyna(c):
			return true
	return false


## ── AYARLAR · KÜNYE · DURAKLAT · BİTİŞ PERDELERİ HİÇ ÖLÇÜLMÜYORDU ───────
##
## Araç yalnız ANA SAHNEYİ açıyordu. Oyunların perdeleri `.tscn` değil,
## KODLA kuruluyor; menüde (ya da oynanışta) o düğümler ağaçta hiç yok.
## Somut kapsama boşluğu: `games/ilmek` künye perdesinde beş dilli 16
## satırlık gizlilik metni var ve "✓ taşma yok (beş dil)" raporu onu
## KAPSAMIYORDU — punto ya da çeviri uzasa hiçbir kapı uyarmazdı.
##
## Çözüm yeni bir kanca uydurmak değil: depo bu sorunu 2026-11-19'da
## `figureground.py` ile çözdü ve `shoot.gd` · `capture.py` de aynı
## `QA_EKRAN` değişkenini kullanıyor. Burada da o desen kuruldu.
##
## ⚠ SIRA: ekran, menü geçildikten SONRA (_f == 6) açılır ve ölçüm yine
## _f == 24'te yapılır — perde düğümleri bir kare geçmeden boyutlanmaz
## (`umuty-basiz-olcum-onkosullari`). QA_EKRAN boşken bu blok hiç
## çalışmaz, yani sözlükte olmayan on oyunun davranışı DEĞİŞMEZ.
func _process(_d: float) -> bool:
	_f += 1
	if _f == 3:
		_oyna(_m)
		return false
	if _f == 6:
		if _ekran != "" and not _ekran_ac(_m, _ekran):
			# SESSİZCE GEÇME: açılmayan ekran "taşma yok" diye okunur ve
			# kapı, kapsamadığı bir ekranı kapsıyormuş gibi görünür.
			_bulgular.append(("ÖLÇÜLEMEDİ — '%s' ekranı açılamadı; "
					+ "qa_ekran() uygulayan düğüm yok") % _ekran)
			_bitir()
			return true
		return false
	if _f < 24:
		return false
	_gez(_m)
	_m.queue_free()
	_i += 1
	if _i < DILLER.size():
		_kur()
		return false
	_bitir()
	return true


## Ağaçta `qa_ekran(ad)` yöntemi olan ilk düğümü bul ve çağır.
## `shoot.gd::_ekran_ac` ile AYNI sözleşme: yöntem varlığına göre arar
## (her oyunun kabuğu ayrı bir kopya, tek bir sınıf kimliği yok) ve
## yöntem false döndürürse arama sürer — bir oyunda birden çok kabuk
## olabilir (card-royale'de hub + masa görünümü).
func _ekran_ac(n: Node, ad: String) -> bool:
	if n.has_method("qa_ekran"):
		if bool(n.call("qa_ekran", ad)):
			return true
	for c in n.get_children():
		if _ekran_ac(c, ad):
			return true
	return false


## Bulguları yaz ve çık. İki çağrı yeri var (normal bitiş ve ekran
## açılamadığında erken çıkış); kopyalanmasın diye ayrıldı.
func _bitir() -> void:
	var cikti := OS.get_environment("QA_TASMA")
	if cikti != "":
		var fp := FileAccess.open(cikti, FileAccess.WRITE)
		fp.store_string(JSON.stringify({"bulgular": _bulgular, "olculen": _olculen}, "  "))
		fp.close()
	for b in _bulgular:
		print("[tasma] %s" % b)
	print("[tasma] %d bulgu" % _bulgular.size())
	quit(1 if _bulgular.size() > 0 else 0)
