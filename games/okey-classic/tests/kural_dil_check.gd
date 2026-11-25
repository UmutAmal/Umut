extends SceneTree
## VARYANT KURAL METİNLERİ DÖRT DİLDE OKUNUYOR MU? Çıkış 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## 16 varyantın kural metni oyunun ÖĞRETİCİSİDİR: oyuncu 101 ile Çift Okey'in
## farkını yalnız buradan öğrenir. Türkçe dışında bir dil seçen oyuncu için bu
## metin çevrilmezse oyun 16 varyant sunar ama 15'ini açıklayamaz.
##
## Bu depoda tam olarak bu kusurun İKİ ayrı biçimi yaşandı:
##
##   1. SÖZLÜK VAR, ÇİZİM YOK. Varyant özetleri loc.gd'ye eklenmişti ama menü
##      dizgeyi ham basıyordu — `tr()` yoktu. Sözlükte 4 dil duruyordu,
##      ekranda Türkçe çıkıyordu. Onun için burada panel GERÇEKTEN çizdirilip
##      etiketlerin metni okunuyor, kaynakta "tr(" aranmıyor.
##   2. SAYI BOZULMASI. Kural metninin çevirisinde eşiği kaydırmak (101 → 100,
##      "7 çift" → "6 çift") oyuncuya YANLIŞ KURAL öğretir ve hiçbir derleme
##      ya da sızıntı denetimi bunu görmez. Bu yüzden Türkçe satırdaki her
##      sayı, çevirisinde de aranıyor.

const DILLER := ["en", "de", "es", "fr"]

var _f := 0
var _hatalar: Array[String] = []
var _loc: Node


func _process(_d: float) -> bool:
	_f += 1
	if _f < 4:                       # autoload `Loc._ready()` çevirileri kursun
		return false

	_loc = root.get_node_or_null("/root/Loc")
	if _loc == null:
		print("FAIL: Loc autoload yok")
		quit(1)
		return true

	var satirlar := _satirlari_topla()
	if satirlar.is_empty():
		print("FAIL: varyant kataloğunda kural metni bulunamadı")
		quit(1)
		return true

	_a_hepsi_cevrildi(satirlar)
	_b_sayilar_korundu(satirlar)
	_c_turkce_kimlik(satirlar)
	_d_panel_cizince_cevriliyor()

	_loc.set_locale("tr")
	if _hatalar.is_empty():
		print("[kural-dil] PASS · %d satır × %d dil = %d çeviri"
			% [satirlar.size(), DILLER.size(), satirlar.size() * DILLER.size()])
		quit(0)
	else:
		for h in _hatalar:
			print("FAIL: " + h)
		quit(1)
	return true


func _satirlari_topla() -> Array:
	var gorulen := {}
	var liste: Array = []
	for k in OkeyVaryant.hepsi():
		for s in ((k as Dictionary).get("metin", []) as Array):
			var t := String(s)
			if not gorulen.has(t):
				gorulen[t] = true
				liste.append(t)
	return liste


## ── A) HER SATIRIN HER DİLDE KARŞILIĞI VAR MI ──────────────────────────────
## `tr()` karşılığı olmayan anahtarı OLDUĞU GİBİ döndürür. Yani "çevrilmedi"
## ile "çevirisi Türkçesiyle aynı" ayırt edilemez — kural metinleri cümle
## olduğu için bu ayrım pratikte gerçek: hiçbir kural cümlesi dört dilde de
## aynı yazılmaz.
func _a_hepsi_cevrildi(satirlar: Array) -> void:
	for dil in DILLER:
		_loc.set_locale(dil)
		var eksik := 0
		var ilk := ""
		for s in satirlar:
			if tr(String(s)) == String(s):
				eksik += 1
				if ilk == "":
					ilk = String(s)
		if eksik > 0:
			_hatalar.append("%s: %d satır çevrilmemiş — ilki: %s"
				% [dil, eksik, ilk.substr(0, 60)])


## ── B) SAYISAL EŞİKLER KORUNDU MU ──────────────────────────────────────────
## Türkçe satırdaki her ayrı sayı çevirisinde de geçmeli. Çokluk aranmıyor:
## "EL BOYU 12: 12 taş" satırında İngilizce ikinci 12'yi "twelve" diye yazıyor
## ve bu doğru bir çeviri. Aranan şey, bir EŞİĞİN kaybolmaması ya da
## değişmemesi.
func _b_sayilar_korundu(satirlar: Array) -> void:
	var re := RegEx.new()
	re.compile("\\d+")
	for dil in DILLER:
		_loc.set_locale(dil)
		for s in satirlar:
			var kaynak := String(s)
			var cev := tr(kaynak)
			var bekle := {}
			for m in re.search_all(kaynak):
				bekle[m.get_string()] = true
			var var_olan := {}
			for m in re.search_all(cev):
				var_olan[m.get_string()] = true
			for sayi in bekle:
				if not var_olan.has(sayi):
					_hatalar.append("%s: '%s' sayısı çeviride yok — %s"
						% [dil, sayi, kaynak.substr(0, 46)])


## ── C) TÜRKÇE KİMLİK ÇEVİRİSİ ──────────────────────────────────────────────
## Karşı sınama. Yalnız yabancı diller kayıtlıyken Godot locale "tr" olsa bile
## geri-düşüşle başka bir dili uygular; o zaman Türkçe modda kural metni
## İngilizce çıkar. (Bu tuzak Card Royale'de yaşandı, loc.gd başında yazılı.)
func _c_turkce_kimlik(satirlar: Array) -> void:
	_loc.set_locale("tr")
	for s in satirlar:
		if tr(String(s)) != String(s):
			_hatalar.append("tr: kural metni Türkçe modda değişiyor — %s"
				% String(s).substr(0, 46))
			return


## ── D) PANEL ÇİZİLDİĞİNDE ÇEVİRİ EKRANA GİDİYOR MU ─────────────────────────
## Asıl denetim bu. Sözlük dolu olsa bile menü dizgeyi `tr()`den geçirmezse
## oyuncu Türkçe okur. Burada panel gerçekten kuruluyor ve ETİKETLERİN metni
## okunuyor.
func _d_panel_cizince_cevriliyor() -> void:
	_loc.set_locale("en")
	var menu := OkeyMenu.new()
	root.add_child(menu)
	menu.setup(null)
	menu._kural_goster(0)

	var etiketler: Array[String] = []
	_etiketleri_topla(menu, etiketler)
	root.remove_child(menu)
	menu.queue_free()

	var kural: Dictionary = OkeyVaryant.kural(0)
	var metin: Array = kural.get("metin", []) as Array
	if metin.is_empty():
		_hatalar.append("panel: 0. varyantın kural metni boş")
		return

	var bulunan := 0
	for s in metin:
		var tr_hali := "· " + String(s)
		var en_hali := "· " + tr(String(s))
		if etiketler.has(tr_hali):
			_hatalar.append("panel: satır İngilizce modda TÜRKÇE çizildi — %s"
				% String(s).substr(0, 46))
		elif etiketler.has(en_hali):
			bulunan += 1
	if bulunan < metin.size():
		_hatalar.append("panel: %d/%d kural satırı ekrana çizilmedi"
			% [bulunan, metin.size()])
	else:
		print("[kural-dil] panel: %d satırın hepsi çevrilmiş hâlde çizildi" % bulunan)


func _etiketleri_topla(n: Node, cikti: Array[String]) -> void:
	if n is Label:
		cikti.append((n as Label).text)
	for c in n.get_children():
		_etiketleri_topla(c, cikti)
