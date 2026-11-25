extends SceneTree
## YUVARLAK DÜĞME TAŞMA ÖLÇÜMÜ — `round_button.gd` metni `draw_string(..., -1, fs)`
## ile çiziyor: ne sarma ne kırpma var. Genişliği kendisi ölçüp ORTALIYOR, yani
## uzun metin dairenin İKİ YANINDAN birden taşar. Etiketler çevrildiği için
## taşma DİLE BAĞLI — Türkçede sığan "SERİ AÇ" İngilizcede sığmayabilir.
##
## Burada `round_button.gd`'nin çizim hesabı BİREBİR tekrarlanır. Exit 0 = PASS.
const DILLER := ["tr", "en", "de", "es", "fr"]
## [etiket, alt_yazı_var_mı, yarıçap] — table_view.gd'deki gerçek çağrılar.
const DUGMELER := [
	["SERİ AÇ", true, 40.0], ["ÇİFT AÇ", true, 40.0],
	["İŞLE", false, 40.0], ["GERİ AL", false, 40.0],
	["DİZ", true, 38.0], ["DİZ", false, 32.0],
]

## TUZAK: `_initialize()` içinde `tr()` HENÜZ ÇEVİRMEZ — `Loc` autoload'ı
## düğüm olarak var ama `_ready()`i çalışmadığı için TranslationServer boş.
## İlk sürümde bu yüzden test beş dilde de TÜRKÇE dizeyi ölçüp "taşma yok"
## diyordu. Ölçüm birkaç kare BEKLEDİKTEN sonra yapılır.
var _f := 0

func _process(_d: float) -> bool:
	_f += 1
	if _f < 4:
		return false
	_olc()
	return true

func _olc() -> void:
	var f: Font = null
	var yol := "res://assets/fonts/baloo2/Baloo2[wght].ttf"
	if ResourceLoader.exists(yol):
		f = load(yol)
	if f == null:
		f = ThemeDB.fallback_font
	var hata := 0
	for dil in DILLER:
		TranslationServer.set_locale(dil)
		for d in DUGMELER:
			var ham: String = String(d[0])
			var altvar: bool = bool(d[1])
			var r: float = float(d[2])
			var metin := tr(ham)
			var fs := 17 if not altvar else 16
			# daire içi kullanılabilir genişlik: çap eksi kenar payı
			var ic: float = r * 2.0 - 10.0
			# `round_button.gd`in sığdırma kuralını BİREBİR uygula: en çok iki
			# satır, punto fs'ten 11'e iner. Test çizimin kendisini ölçmeli.
			var s := _sigdir_kopya(f, metin, fs, ic)
			var lfs: int = int(s[0])
			var en: float = 0.0
			for parca in [String(s[1]), String(s[2])]:
				if parca == "":
					continue
				en = maxf(en, f.get_string_size(parca, HORIZONTAL_ALIGNMENT_CENTER, -1.0, lfs).x)
			if en > ic:
				print("[yuvarlak] %s: '%s' → %d punto, en geniş satır=%.1f > iç=%.1f (çap=%.0f)" % [
					dil, metin, lfs, en, ic, r * 2.0])
				hata += 1
	if hata > 0:
		print("[yuvarlak] %d taşma" % hata)
		quit(1)
		return
	print("[yuvarlak] %d dil × %d düğme · taşma yok" % [DILLER.size(), DUGMELER.size()])
	quit(0)


## `round_button.gd::_sigdir` ile AYNI kural. İkiz kod bilerek: test çizimin
## davranışını bağımsız olarak yeniden üretmeli ki kural değişirse ikisi ayrışsın.
func _sigdir_kopya(f: Font, metin: String, fs: int, ic: float) -> Array:
	if f.get_string_size(metin, HORIZONTAL_ALIGNMENT_CENTER, -1.0, fs).x <= ic:
		return [fs, metin, ""]
	var kelimeler := metin.split(" ", false)
	var punto := fs
	while punto >= 11:
		if f.get_string_size(metin, HORIZONTAL_ALIGNMENT_CENTER, -1.0, punto).x <= ic:
			return [punto, metin, ""]
		if kelimeler.size() >= 2:
			var en_iyi := -1
			var en_dar := 1.0e9
			for b in range(1, kelimeler.size()):
				var a := " ".join(kelimeler.slice(0, b))
				var c2 := " ".join(kelimeler.slice(b))
				var g: float = maxf(
					f.get_string_size(a, HORIZONTAL_ALIGNMENT_CENTER, -1.0, punto).x,
					f.get_string_size(c2, HORIZONTAL_ALIGNMENT_CENTER, -1.0, punto).x)
				if g < en_dar:
					en_dar = g
					en_iyi = b
			if en_iyi > 0 and en_dar <= ic:
				return [punto, " ".join(kelimeler.slice(0, en_iyi)),
						" ".join(kelimeler.slice(en_iyi))]
		punto -= 1
	if kelimeler.size() >= 2:
		var orta: int = int(kelimeler.size() / 2)
		return [11, " ".join(kelimeler.slice(0, orta)), " ".join(kelimeler.slice(orta))]
	return [11, metin, ""]
