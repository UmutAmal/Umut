extends SceneTree
## EKRANDA GEÇEN HER SİMGE PAKETTEN ÇİZİLEBİLİYOR MU?
##
## OLAY: Android 16 cihazında bibo-dash'in sayacı "RECORD 0 ·  0" diye
## çıkıyordu — 🍩 yerine BOŞLUK. okey'de kilit satırının 🔒'ü hiç yoktu.
## Cihazda `NotoColorEmoji.ttf` DURUYOR; Android 15'ten beri COLRv1 biçiminde
## ve Godot 4.6.2 onu çizemiyor. Sistem yedeğine düşen her emoji sessizce
## kayboluyor: ne hata, ne uyarı, sadece boşluk.
##
## Masaüstünde bu hiç görünmez (macOS'un emoji yazı tipi çalışıyor). Bu yüzden
## test SİSTEM YEDEĞİNİ KAPATIR ve yalnız oyunun KENDİ paketindeki yazı
## tiplerine bakar. Aksi hâlde burada hep geçer, cihazda hep bozuk kalırdı.
##
## ── KÖR NOKTA KAPANDI (2026-11-11) ────────────────────────────────────────
## `_metinler()` `.gd` dosyalarındaki TÜM `"..."` dizelerini topluyordu ve
## yorum satırlarını AYIKLAMIYORDU. Bir açıklama yorumuna üçgen ok yazmak
## bu testi DÖRT oyunda birden düşürdü — iki kez, on bir gün arayla (ikincisi
## tam bu künyeyi okuduktan sonra). Yanlış pozitif yanlış negatiften iyidir,
## ama iki kez ısıran bir kör nokta artık "dikkat et" notuyla geçiştirilemez.
## Künye zaten doğru çözümü yazıyordu: `olu_anahtar.yorumsuz()` dengi bir
## ayıklayıcı. `_yorumsuz()` eklendi ve KARŞI SINAMASI var
## (`_ayiklayici_saglam`): yorumdaki simge elenir, dizedeki `#` kalır.
##
## Exit 0 = PASS.
const SY := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")

## Metin yazı tiplerinin standart olarak taşıdığı tipografik işaretler.
const SAYILMAZ := [0x2018, 0x2019, 0x201C, 0x201D, 0x2013, 0x2014, 0x2026,
	0x2022, 0x00B7, 0x00A0, 0x202F, 0x2009]

var _f := 0

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false
	_olc()
	return true


func _olc() -> void:
	SY.kur()

	if not _ayiklayici_saglam():
		print("[simge] yorum ayıklayıcı BOZUK — tarama güvenilmez")
		quit(1)
		return

	var metinler := _metinler()
	if metinler.size() < 20:
		print("[simge] yalnız %d metin tarandı — bu test boşa geçemez" % metinler.size())
		quit(1)
		return

	var simgeler := {}
	for m in metinler:
		for i in m.length():
			var k := m.unicode_at(i)
			if k > 0x2000 and not SAYILMAZ.has(k):
				simgeler[k] = true

	var yuzler := _yuzler()
	if yuzler.is_empty():
		print("[simge] oyunun kendi yazı tipi yok — test boşa geçemez")
		quit(1)
		return

	var eksik: Array[int] = []
	for k in simgeler.keys():
		var bulundu := false
		for f in yuzler:
			if _cizebilir(f, k):
				bulundu = true
				break
		if not bulundu:
			eksik.append(k)
	eksik.sort()

	if not eksik.is_empty():
		var s := ""
		for k in eksik:
			s += "%s(U+%04X) " % [String.chr(k), k]
		print("[simge] %d simge PAKETTE YOK, sistem yedeğine düşüyor: %s" % [eksik.size(), s])
		print("[simge] Android 15+ renkli emojiyi Godot çizemiyor — cihazda BOŞLUK görünür.")
		print("[simge] Çözüm: assets/fonts/umutysymbols/KAYNAK.md yönergesiyle fontu yenile.")
		quit(1)
		return
	# ── MOTORUN VARSAYILAN YAZI TİPİ DE ÇİZEBİLMELİ ──────────────────────
	# Yukarıdaki denetim "paket İÇİNDE bir yerde çizilebiliyor mu" diye sorar.
	# Kör noktası şu: simge, ÇİZİLDİĞİ yazı tipiyle değil başka bir yazı
	# tipiyle eşleşirse test yine geçer. night-hunt'ın HUD'u
	# `ThemeDB.fallback_font` kullanıyor ve `kur()` yedeği ona bağlamıyordu;
	# cihazda dil düğmesindeki 🌐 hiç çizilmedi, test ise PASS diyordu.
	# (2026-09-26, §109.)
	var vsy = ThemeDB.fallback_font
	if vsy is FontFile:
		var vsy_eksik: Array[int] = []
		for k in simgeler.keys():
			if not _cizebilir(vsy as FontFile, k):
				vsy_eksik.append(k)
		vsy_eksik.sort()
		if not vsy_eksik.is_empty():
			var vs := ""
			for k in vsy_eksik:
				vs += "%s(U+%04X) " % [String.chr(k), k]
			print("[simge] MOTOR VARSAYILAN yazı tipi %d simgeyi çizemiyor: %s"
				% [vsy_eksik.size(), vs])
			print("[simge] `simge_yedegi.kur()` yedeği ThemeDB.fallback_font'a da bağlamalı.")
			quit(1)
			return

	print("[simge] %d metin · %d simge · %d yazı tipi · hepsi pakette çizilebiliyor"
		% [metinler.size(), simgeler.size(), yuzler.size()])
	quit(0)


func _cizebilir(f: FontFile, k: int) -> bool:
	if f.has_char(k):
		return true
	for y in f.fallbacks:
		if y is FontFile and (y as FontFile).has_char(k):
			return true
	return false


func _yuzler() -> Array[FontFile]:
	var liste: Array[FontFile] = []
	for yol in SY._yazi_tipleri():
		var f = load(yol)
		if f is FontFile:
			# Sistem yedeğini KAPAT: açık kalırsa `has_char` masaüstünün emoji
			# yazı tipine bakar, test hiçbir şey ölçmeden geçer.
			(f as FontFile).allow_system_fallback = false
			liste.append(f as FontFile)
	return liste


## Ekrana gidebilecek her metin: sözlük CSV'si + tüm betiklerdeki dizeler.
##
## İLK SÜRÜM YALNIZ SÖZLÜĞE BAKIYORDU ve aurora ile night-hunt "0 simge" deyip
## geçiyordu — oysa night-hunt'ın dil düğmesi 🌐, aurora'nın görev zinciri →
## kullanıyor; ikisi de sözlükte değil, doğrudan kodda.
func _metinler() -> Array[String]:
	var cikti: Array[String] = []
	var csv := "res://locale/ui.csv"
	if FileAccess.file_exists(csv):
		var fa := FileAccess.open(csv, FileAccess.READ)
		while not fa.eof_reached():
			var satir := fa.get_csv_line()
			for i in range(1, satir.size()):
				cikti.append(satir[i])
	var re := RegEx.new()
	re.compile("\"([^\"\\n]*)\"")
	for kok in ["res://scripts", "res://addons"]:
		for yol in _gd_dosyalari(kok):
			# YORUMLAR AYIKLANIR (bkz. başlıktaki künye). Yorumdaki bir simge
			# ekrana gitmez; taramak dört oyunu birden yanlışlıkla düşürür.
			var t := _yorumsuz(FileAccess.get_file_as_string(yol))
			for m in re.search_all(t):
				cikti.append(m.get_string(1))
	return cikti


## `#` YORUMLARINI AT — ama DİZE İÇİNDEKİ `#` yorum DEĞİLDİR.
##
## Naif bir "satırda # varsa kes" çözümü `"#FFD166"` gibi renk sabitlerini
## ve `tr("# %d")` kalıplarını yok ederdi; o zaman test taranan metinlerin
## bir kısmını kaybeder ve SESSİZCE zayıflar. Bu yüzden tırnak durumu
## izleniyor. (Aynı ayrım `tools/qa/olu_anahtar.py::yorumsuz` içinde de var.)
func _yorumsuz(t: String) -> String:
	var cikti := ""
	var dizede := false
	var kacis := false
	var yorumda := false
	for i in t.length():
		var c := t[i]
		if yorumda:
			if c == "\n":
				yorumda = false
				cikti += c
			continue
		if dizede:
			cikti += c
			if kacis:
				kacis = false
			elif c == "\\":
				kacis = true
			elif c == "\"":
				dizede = false
			continue
		if c == "\"":
			dizede = true
			cikti += c
			continue
		if c == "#":
			yorumda = true
			continue
		cikti += c
	return cikti


## Ayıklayıcının KARŞI SINAMASI. Sessizce bozulursa test zayıflar ve kimse
## görmez: yorumdaki simge elenmeli, dizedeki `#` KALMALI.
func _ayiklayici_saglam() -> bool:
	var a := _yorumsuz("# yorumda \"XX\"\nvar c := \"#FFD166\"\n")
	return not a.contains("XX") and a.contains("#FFD166")


## `tests/` hariç — test çıktısındaki ✓/✗ işaretleri ekrana gitmez.
func _gd_dosyalari(kok: String) -> Array[String]:
	var cikti: Array[String] = []
	var d := DirAccess.open(kok)
	if d == null:
		return cikti
	d.list_dir_begin()
	var ad := d.get_next()
	while ad != "":
		var tam := kok + "/" + ad
		if d.current_is_dir():
			if not ad.begins_with(".") and ad != "tests":
				cikti.append_array(_gd_dosyalari(tam))
		elif ad.ends_with(".gd"):
			cikti.append(tam)
		ad = d.get_next()
	d.list_dir_end()
	return cikti
