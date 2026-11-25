extends SceneTree
## Dünya müziği: çalan parça oyunun KENDİ kararıyla aynı olmalı; aynı
## dünyada kurs değişimi parçayı KESMEMELİ; farklı biyom farklı parça
## vermeli. Exit 0 = PASS.
##
## ⚠ BEKLENTİLER GÜNCELLENDİ (2026-11-22) — ÖNCEKİ HÂLİ KUSURU DOĞRULUYORDU.
## Test "kurs 22 → tumble_sky, kurs 12 → tumble_site, kurs 2 → tumble_theme"
## diye SABİT parça adı arıyordu. O eşleme oyun DÖRT dünyalıyken yazılmıştı
## (dünya indisi = parça indisi). Oyun 32 dünyaya çıkınca `apply_world()`
## `clampi(w, 0, 3)` ile 28 dünyayı dördüncüye sıkıştırdı — yani testin
## doğru saydığı eşleme, kusurun ta kendisiydi. Test ilk dört dünyaya
## baktığı için yeşil kaldı.
##
## Artık sabit ad yok: çalan dosya `dunya_muzigi(w)` ile karşılaştırılıyor,
## ve iki FARKLI biyomun farklı parça verdiği ayrıca denetleniyor. Dağılımın
## tamamı `tests/dunya_ses_check.gd` kapısında.

var _f := 0
var _m: Node
var _sky := false
var _back := false
var _keep := false
var _site := false
var _farkli := false
var _ilk_yol := ""

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 10:
		root.get_node("/root/SaveBus").set_value("course_unlocked", 299)
		# ⚠ MENÜ KAPATILMADAN OYUN MÜZİĞİ ÇALMAZ. `game_shell.hide_menu()`
		# `call_group("game_music", "play")` çağırıyor; `select_course()` tek
		# başına bunu yapmaz. Menüyü kapatmayan bir test "müzik çalmıyor"
		# diye RAPOR EDER ve bu, oyunun değil TESTİN kusurudur.
		_m._shell.hide_menu()
		_m.select_course(22)        # dünya 2 — biyom 0 (ÇATILAR)
		return false
	if _f == 20:
		_sky = String(_m._music_path).ends_with(
				String(_m.call("dunya_muzigi", 2)) + ".ogg")
		_ilk_yol = String(_m._music_path)
		_m.select_course(24)   # AYNI dünya: parça değişmemeli, çalmaya devam
		return false
	if _f == 30:
		_keep = String(_m._music_path) == _ilk_yol and _m._music.playing
		_m.select_course(40)        # dünya 4 — BAŞKA biyom (ŞANTIYE)
		return false
	if _f == 35:
		_site = String(_m._music_path).ends_with(
				String(_m.call("dunya_muzigi", 4)) + ".ogg")
		# ⚠ ÇÖKME DENETİMİ: başka biyom AYNI parçayı veriyorsa "dünyayla
		# değişir" iddiası boştur — eski kusurun imzası buydu.
		_farkli = String(_m._music_path) != _ilk_yol
		_m.select_course(2)         # dünya 0
		return false
	if _f == 40:
		_back = String(_m._music_path).ends_with(
				String(_m.call("dunya_muzigi", 0)) + ".ogg")
		var ok := _sky and _keep and _site and _back and _farkli
		print("[music] d2=%s aynı-dünya-kesintisiz=%s d4=%s d0=%s farklı-biyom=%s -> %s"
				% [_sky, _keep, _site, _back, _farkli, "PASS" if ok else "FAIL"])
		quit(0 if ok else 1)
		return true
	return false

## TESTİ İDEMPOTENT YAP — kendi ön koşulunu kur.
## NEDEN: kayıt kalıcı olduğu için testler ardışık koşularda BİRİKEN durumla karşılaşıyordu.
## Ölçüldü (bibo-market/smoke_boot, aynı sanal-kutuda 6 koşu):
##   coins=135 → 300 → 495 → 820(FAIL) → 1075 → çöküş
## Yani test ilk üç koşuda yeşil, dördüncüde kırmızı. Bir test kendi ön koşulunu
## kurmuyorsa verdiği yeşil bilgi taşımaz.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
