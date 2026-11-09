extends SceneTree
## STİLİZE GÖLGELENDİRİCİLERİ — yazılan her uniform GERÇEKTEN TANIMLI MI?
##
## NEDEN VAR (2026-11-08): card-royale'de aynı boşluk kapatılırken yapılan
## desen taramasında `umuty_engine` eklentisinin İKİ gölgelendiricisini de
## koşan hiçbir testin yüklemediği çıktı. Eklenti dört bibo oyununun her
## birine ayrı kopyalanmış, yani oradaki tek bozuk satır DÖRT OYUNU BİRDEN
## açılmaz yapar ve süit yemyeşil kalır. Bu dosyanın dört kopyası var
## (depodaki yerleşik düzen: `smoke_boot` · `grup_cagrisi` · `ikon_dolgu`
## da dört oyunda ayrı ayrı duruyor) ve her biri KENDİ oyununun eklenti
## kopyasını okur — kopyalar ayrışırsa ayrışan oyun kırmızı verir.
##
## KORUDUĞU KUSUR: `set_shader_parameter` olmayan bir uniform'a yazınca
## SESSİZCE hiçbir şey yapmaz — ne hata, ne uyarı.
##
## ⚠ EN ÖNEMLİ KISIM `PRESETS`. `_stilize()` ön ayar sözlüğünün ANAHTARLARINI
## doğrudan uniform adı olarak yazıyor (`sh.set_shader_parameter(String(k),
## p[k])`). Yani ön ayar elle düzenlenen bir VERİ dosyası gibi davranıyor:
## bir anahtar yanlış yazılırsa ya da gölgelendiriciden bir uniform
## kaldırılırsa o ayar sessizce ölür. Bu yüzden ön ayarlar düzenli ifadeyle
## değil, betiğin SABİT HARİTASINDAN okunup gerçek veriyle denetleniyor.
##
## Çalıştır: godot --headless --path . -s res://tests/shader_uniform.gd

const STYLIZE := "res://addons/umuty_engine/scripts/stylize.gd"
## Hangi sabit hangi gölgelendiriciyi tutuyor — adlar betikten okunur.
const ANA := "SHADER_PATH"
const KONTUR := "KONTUR_SHADER"

func _initialize() -> void:
	var kotu: Array[String] = []
	var bakilan := 0

	var kaynak := FileAccess.get_file_as_string(STYLIZE)
	var betik: Script = load(STYLIZE)
	if kaynak.is_empty() or betik == null:
		print("[shader-uniform] %s okunamadı — bu bir sonuç değil, taramanın "
			% STYLIZE + "hiçbir şeye bakmadığının itirafıdır.")
		quit(1)
		return
	var sabit: Dictionary = betik.get_script_constant_map()

	# ── Gölgelendirici yolları SABİTLERDEN okunur, elle yazılmaz ──────────
	var yollar := {}
	for ad in [ANA, KONTUR]:
		if not sabit.has(ad) or not (sabit[ad] is String):
			kotu.append("`%s` sabiti `%s` içinde yok — eşleştirme bayatladı"
				% [ad, STYLIZE])
			continue
		yollar[ad] = String(sabit[ad])

	# Betik başka bir gölgelendiriciyi DÜZ METİNLE yüklüyorsa eşleştirme
	# eksik kalmış demektir; sessizce denetim dışı kalmasın.
	var duz := RegEx.new()
	duz.compile('(?:pre)?load\\("(res://[^"]+\\.gdshader)"\\)')
	for m in duz.search_all(kaynak):
		bakilan += 1
		if not yollar.values().has(m.get_string(1)):
			kotu.append("%s `%s`i düz metinle yüklüyor ama eşleştirmede yok"
				% [STYLIZE.get_file(), m.get_string(1)])

	# ── Gölgelendiriciler ayrıştırılıyor mu? ─────────────────────────────
	var tanimli := {}
	for ad in yollar.keys():
		var yol: String = yollar[ad]
		if not ResourceLoader.exists(yol):
			kotu.append("%s yok" % yol)
			continue
		var sh: Shader = load(yol)
		if sh == null:
			kotu.append("%s yüklenemedi" % yol)
			continue
		var liste: Array[String] = []
		for d in sh.get_shader_uniform_list():
			liste.append(String(d["name"]))
		bakilan += 1
		if liste.is_empty():
			kotu.append("%s hiç uniform vermiyor — ayrıştırılamadı" % yol)
			continue
		tanimli[ad] = liste

	# ── 1) Düz yazılan adlar: iki gölgelendiriciden BİRİ tanımlamalı ──────
	var hepsi: Array[String] = []
	for ad in tanimli.keys():
		for u in tanimli[ad]:
			if not hepsi.has(u):
				hepsi.append(u)
	var yazma := RegEx.new()
	yazma.compile('set_shader_parameter\\("([a-zA-Z_0-9]+)"')
	var yazilan: Array[String] = []
	for m in yazma.search_all(kaynak):
		var ad := m.get_string(1)
		if not yazilan.has(ad):
			yazilan.append(ad)
	if yazilan.is_empty():
		kotu.append("%s hiç düz adla `set_shader_parameter` çağırmıyor — ya "
			% STYLIZE.get_file() + "dosya değişti ya da bu test boşa bakıyor")
	for ad in yazilan:
		bakilan += 1
		if not hepsi.has(ad):
			kotu.append("%s `%s` yazıyor ama iki gölgelendirici de o uniform'u"
				% [STYLIZE.get_file(), ad]
				+ " TANIMLAMIYOR — yazma sessizce yutulur")

	# ── 2) PRESETS anahtarları: ANA gölgelendirici tanımlamalı ───────────
	if not sabit.has("PRESETS") or not (sabit["PRESETS"] is Dictionary):
		kotu.append("`PRESETS` sabiti yok — ön ayar denetimi yapılamadı")
	elif tanimli.has(ANA):
		var on: Dictionary = sabit["PRESETS"]
		if on.is_empty():
			kotu.append("`PRESETS` boş — ön ayar denetimi hiçbir şeye bakmadı")
		for ad in on.keys():
			var d: Dictionary = on[ad]
			for anahtar in d.keys():
				bakilan += 1
				if not tanimli[ANA].has(String(anahtar)):
					kotu.append("PRESETS[\"%s\"] `%s` ayarını yazıyor ama %s "
						% [ad, anahtar, String(yollar[ANA]).get_file()]
						+ "o uniform'u TANIMLAMIYOR — ayar sessizce ölür")

	# Karar ÖZETTEN ÖNCE: "-> PASS" yazıp 1 ile çıkmak yanlış bilgidir.
	if bakilan == 0:
		kotu.append("sıfır şey denetlendi — bu bir sonuç değil, taramanın "
			+ "hiçbir şeye bakmadığının itirafıdır")
	var ok := kotu.is_empty()
	print("[shader-uniform] gölgelendirici=%d denetlenen=%d kusur=%d -> %s"
		% [tanimli.size(), bakilan, kotu.size(), ("PASS" if ok else "FAIL")])
	for k in kotu:
		print("   ✗ %s" % k)
	quit(0 if ok else 1)
