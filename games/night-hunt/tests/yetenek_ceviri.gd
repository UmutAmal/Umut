extends SceneTree
## YETENEK KATALOĞU BEŞ DİLDE Mİ?
##
## Yetenek adı, açıklaması ve DURUM etiketi `yetenekler.json`dan geliyor ve
## ekranda `tr()` ile çevriliyor. `anahtar.py` bunları GÖREMEZ: `tr()`ye
## çalışma-anı değeri gidiyor, düz metin değil. `i18n.py` de göremez: yükseliş
## paneli ancak dalga bitince doğuyor.
##
## CİHAZDA GÖRÜLDÜ (2026-08-31): paneli beş dilde çizdirince kartların
## altındaki durum etiketleri — Kuşatma, Mesafe, Ayakta — Almanca ve
## Fransızca kartlarda da TÜRKÇE kalıyordu. Ad ve açıklama çevriliyken.
##
## Ölçüt: kataloğun HER yeteneğinin üç alanı da, dört hedef dilin her birinde
## Türkçesinden FARKLI bir karşılığa çevrilmeli. Exit 0 = PASS.
const DILLER := ["en", "de", "es", "fr"]
const ALANLAR := ["ad", "aciklama", "durum_ad"]

var _m: Node
var _f := 0

func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	if _m == null:
		_m = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
		root.add_child(_m)
		return false
	var yet = _m.get("yetenek")
	if yet == null:
		print("[yetenek] yetenek düğümü yok"); quit(1); return true
	var katalog: Array = yet.get("katalog")
	if katalog.size() < 10:
		print("[yetenek] katalog küçük (%d) — test boşa geçiyor" % katalog.size())
		quit(1)
		return true

	TranslationServer.set_locale("tr")
	var taban: Array = []
	for y in katalog:
		var d: Dictionary = y
		var satir: Array = []
		for alan in ALANLAR:
			satir.append(tr(String(d.get(alan, ""))))
		taban.append(satir)

	var hata := 0
	var olcum := 0
	var eksik: Dictionary = {}
	for dil in DILLER:
		TranslationServer.set_locale(dil)
		for i in katalog.size():
			var d2: Dictionary = katalog[i]
			for k in ALANLAR.size():
				var ham := String(d2.get(ALANLAR[k], ""))
				if ham == "":
					continue
				olcum += 1
				if tr(ham) == String(taban[i][k]):
					eksik["%s|%s|%s" % [dil, ALANLAR[k], ham]] = true
					hata += 1
	if olcum < 100:
		print("[yetenek] yalnız %d ölçüm — test boşa geçiyor" % olcum)
		quit(1)
		return true
	if hata > 0:
		print("[yetenek] %d eksik çeviri:" % hata)
		var n := 0
		for k in eksik:
			print("   %s" % String(k).substr(0, 76))
			n += 1
			if n >= 10:
				break
		quit(1)
		return true
	print("[yetenek] %d yetenek × %d alan × %d dil = %d ölçüm · hepsi çevrili"
		% [katalog.size(), ALANLAR.size(), DILLER.size(), olcum])
	quit(0)
	return true
