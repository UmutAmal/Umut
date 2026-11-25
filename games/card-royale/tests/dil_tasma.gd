extends SceneTree
## HUB VE OYUN DÜĞMELERİ BEŞ DİLDE SIĞIYOR MU?
##
## Metin dile göre uzar (Almanca/Fransızca en uzun). card-royale'de düğmeler
## SABİT genişlikle kuruluyor (`button(metin, konum, Vector2(g, y), ...)`) ama
## Godot düğmesi metin sığmazsa KENDİLİĞİNDEN genişler — yani sabit genişlik
## bir garanti DEĞİL, yalnız bir dilek.
##
## Bu test her düğme metnini beş dilde ölçüp istenen genişliğe sığıp
## sığmadığına bakar. Kaynaktaki `button(...)`/`_hud_button(...)` çağrılarını
## tarar; ekran kurmaya gerek yok. Exit 0 = PASS.
const DILLER := ["tr", "en", "de", "es", "fr"]
var _f := 0

func _process(_d: float) -> bool:
	_f += 1
	if _f < 4:
		return false          # `Loc` autoload'ının _ready'i çalışsın (tr() tuzağı)
	var f: Font = null
	for yol in ["res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf"]:
		if ResourceLoader.exists(yol):
			f = load(yol)
			break
	if f == null:
		f = ThemeDB.fallback_font
	# İki aşamalı ayrıştırma: `Vector2(260, alt_y(1104))` gibi İÇ İÇE parantezler
	# tek bir desenle güvenle aşılamıyor. Önce metin, sonra satırdaki İKİNCİ
	# `Vector2(`'nin ilk sayısı (konum önce, BOYUT sonra gelir).
	var re_metin := RegEx.new()
	re_metin.compile('\\b_?(?:hud_)?button\\(\\s*(?:\\w+\\s*,\\s*)?(?:tr\\(\\s*)?"([^"]+)"')
	var re_v2 := RegEx.new()
	re_v2.compile('Vector2\\(\\s*([0-9.]+)')
	var bakilan := 0
	var hata := 0
	for yol in _gd("res://scripts"):
		var metin := FileAccess.get_file_as_string(yol)
		for satir in metin.split("\n"):
			if satir.strip_edges().begins_with("#"):
				continue
			var mm := re_metin.search(satir)
			if mm == null:
				continue
			var v2 := re_v2.search_all(satir)
			if v2.size() < 2:
				continue                       # boyut verilmemiş
			var ham := mm.get_string(1)
			var g := float(v2[1].get_string(1))
			if g < 40.0:
				continue                       # boyut değil, başka bir Vector2
			bakilan += 1
			for dil in DILLER:
				TranslationServer.set_locale(dil)
				var s := tr(ham)
				# `CardGameBase.sigdir_punto` ile AYNI kural: punto 26'dan 15'e
				# iner. Test çizimin gerçek davranışını ölçmeli.
				var p := 26
				var ic: float = maxf(g - 44.0, 24.0)
				while p > 15 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_CENTER, -1.0, p).x > ic:
					p -= 1
				var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_CENTER, -1.0, p).x + 44.0
				if w > g + 0.5:
					print("[dil] %s:%s  '%s' → %d puntoda bile %.0f px > düğme %.0f px" % [
						yol.get_file(), dil, s, p, w, g])
					hata += 1
	if bakilan == 0:
		print("[dil] hiç düğme çağrısı bulunamadı — test hedefini kaybetmiş")
		quit(1)
		return true
	if hata > 0:
		print("[dil] %d taşma (%d düğme × %d dil tarandı)" % [hata, bakilan, DILLER.size()])
		quit(1)
		return true
	print("[dil] %d düğme × %d dil · hepsi sığıyor" % [bakilan, DILLER.size()])
	quit(0)
	return true

func _gd(kok: String) -> Array:
	var cikti: Array = []
	var d := DirAccess.open(kok)
	if d == null:
		return cikti
	d.list_dir_begin()
	var ad := d.get_next()
	while ad != "":
		var tam := kok + "/" + ad
		if d.current_is_dir():
			cikti.append_array(_gd(tam))
		elif ad.ends_with(".gd"):
			cikti.append(tam)
		ad = d.get_next()
	d.list_dir_end()
	return cikti
