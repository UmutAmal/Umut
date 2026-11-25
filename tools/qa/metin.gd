extends SceneTree
## EKRANDAKİ YAZININ KENDİSİ — piksel değil, METİN.
##
## NEDEN VAR — ÖLÇÜLMÜŞ BOŞLUK (2026-11-21)
## ═══════════════════════════════════════════════════════════════════════
## payanda HUD'unda "DENGE 74%" → "DENGE —" değişimi yapıldı. Bu, oyuncuya
## YANLIŞ BİLGİ veren bir göstergenin düzeltilmesiydi. Görsel regresyon
## kapısının ölçtüğü fark: **RMSE 0,0075**, sahne eşiği 0,0100.
## Yani kapı değişikliği GÜRÜLTÜ saydı ve "PASS" dedi.
##
## Eşiği düşürmek yanlış çözüm: 73 taban oynak hâle gelir ve kapı okunmaz.
## Doğru çözüm metni AYRI ölçmek — yazı, piksel gürültüsü taşımaz.
##
## İKİ ŞEY ÖLÇÜLÜR
## ═══════════════
## 1. METİN LİSTESİ (Türkçe) — ekrandaki tüm görünür yazılar, ağaç
##    sırasıyla. Taban ile karşılaştırılır.
## 2. HAM BİÇİM BELİRTECİ (beş dil) — ekranda `%d` / `%s` / `%.1f`
##    görünüyorsa biçimlendirme ÇÖKMÜŞTÜR. GDScript argüman sayısı
##    uyuşmazsa dizeyi HAM basar ve hiçbir hata vermez; bu depo o kusuru
##    bir kez görsel referansa KAYDETTİ (`umuty-ceviri-belirteci`).
##    Bu denetim kaynakta değil EKRANDA bakar — tek fark budur ve önemlidir:
##    `bicim.py` dizeleri, bu araç SONUCU ölçer.
##
## ⚠ DÜĞÜM ADI TABANA YAZILMAZ. Godot otomatik adları (`@Label@17`) koşular
## arasında DEĞİŞİYOR — tasma.py karşıt sınavında aynı düğüm bir koşuda
## `@PanelContainer@19`, başkasında `@22` göründü. Ada dayalı taban
## kendiliğinden kırmızıya döner.
##
## ⚠ RAKAMLAR NORMALLENİR. "KAT 5" ile "KAT 7" aynı sayılır (`KAT #`);
## skor/süre/tarih her koşuda değişir ve onları karşılaştırmak kapıyı
## oynak yapar. Yapıyı bozan değişiklik yine görünür: "DENGE 74%" → "#%",
## "DENGE —" → "—". İkisi FARKLI, yani asıl yakalamak istediğimiz
## değişiklik normalleştirmeden SAĞ çıkıyor.
const DILLER := ["tr", "en", "de", "es", "fr"]
const BELIRTEC := ["%d", "%s", "%f", "%.1f", "%.2f", "%02d", "%x"]

var _f := 0
var _m: Node
var _i := 0
var _ekran := ""
var _tr_metin: Array = []
var _ham: Array = []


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


func _ekrani_ac() -> bool:
	## `QA_EKRAN` boşsa ana sahne ölçülür. Doluysa oyunun kendi kancası
	## aranır; BULUNAMAZSA sessiz geçilmez — ölçülemedi denir.
	if _ekran == "":
		return true
	var kuyruk: Array = [_m]
	while not kuyruk.is_empty():
		var d: Node = kuyruk.pop_front()
		if d.has_method("qa_ekran"):
			return bool(d.call("qa_ekran", _ekran))
		for c in d.get_children():
			kuyruk.append(c)
	return false


func _gorunur(c: Control) -> bool:
	return c.is_visible_in_tree() and c.get_combined_minimum_size().x > 0.0


func _metni(d: Node) -> String:
	if d is Label:
		return (d as Label).text
	if d is Button:
		return (d as Button).text
	if d is RichTextLabel:
		return (d as RichTextLabel).get_parsed_text()
	if d is LineEdit:
		return (d as LineEdit).text
	return ""


func _topla(kok: Node, out: Array) -> void:
	if kok is Control and _gorunur(kok as Control):
		var t := _metni(kok).strip_edges()
		if t != "":
			out.append(t)
	for c in kok.get_children():
		_topla(c, out)


func _process(_dt: float) -> bool:
	_f += 1
	if _f == 2:
		if not _ekrani_ac():
			_yaz({"hata": "EKRAN AÇILAMADI: qa_ekran('%s') yok ya da false döndü"
					% _ekran})
			return true
	if _f < 30:
		return false

	var metinler: Array = []
	_topla(_m, metinler)

	# ── HAM BELİRTEÇ: EKRANDA GÖRÜNÜYORSA BİÇİMLENDİRME ÇÖKMÜŞTÜR ───────
	for t in metinler:
		for b in BELIRTEC:
			if String(t).find(b) >= 0:
				_ham.append("%s[%s] · HAM BELİRTEÇ ekranda: %s"
						% [DILLER[_i], _ekran if _ekran != "" else "ana",
						   String(t).substr(0, 70)])
				break

	if DILLER[_i] == "tr":
		_tr_metin = metinler.duplicate()

	_i += 1
	if _i < DILLER.size():
		_m.queue_free()
		root.remove_child(_m)
		_kur()
		return false

	_yaz({"metinler": _tr_metin, "ham": _ham})
	return true


func _yaz(veri: Dictionary) -> void:
	var yol := OS.get_environment("QA_METIN")
	if yol != "":
		var f := FileAccess.open(yol, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(veri))
			f.close()
	quit()
