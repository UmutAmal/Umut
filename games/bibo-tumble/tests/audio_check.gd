extends SceneTree
## FAZ S: ambiyans dünyayla değişir + loop'lu; vokal çalar; menü müziği kabukta.
##
## ⚠ BEKLENTİLER GÜNCELLENDİ (2026-11-22) — ÖNCEKİ HÂLİ KUSURU DOĞRULUYORDU.
## Test "d1 → amb_crowd, d4 → amb_crickets" diye SABİT dosya adı arıyordu.
## O liste oyun DÖRT dünyalıyken yazılmıştı; oyun 32 dünyaya çıkınca
## `apply_world()` `clampi(w, 0, 3)` ile 28 dünyayı dördüncüye sıkıştırdı ve
## **"ÇÖL — GÜNDÜZ" parkurunda gece müziği + cırcır böceği** çalmaya başladı.
## Test ilk dört dünyaya baktığı için YEŞİL kaldı: kapı kusurun üstünde
## duruyordu ama onu göremiyordu (`umuty-kapsam-sozlugu`).
##
## Sabit ad yerine artık İLİŞKİ ölçülüyor:
##   · çalan dosya, oyunun KENDİ `dunya_ambiyansi(w)` kararıyla aynı mı,
##   · FARKLI BİYOMLAR farklı ambiyans veriyor mu (çökme bu şekilde yakalanır).
## Dağılımın tamamı ayrı bir kapıda: `tests/dunya_ses_check.gd`.
var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 6:
		var menu_music_ok: bool = _m._shell._menu_music != null and _m._shell._menu_music.playing
		root.get_node("/root/SaveBus").set_value("course_unlocked", 39)
		_m.select_course(0)
		# Kurs 0 → dünya 0; oyunun kendi kararıyla karşılaştır.
		var bek1 := String(_m.call("dunya_ambiyansi", 0))
		var amb1: bool = _m._amb != null and _m._amb.playing \
				and String(_m._amb.stream.resource_path).contains(bek1)
		var loop_ok: bool = (_m._amb.stream as AudioStreamOggVorbis).loop
		var yol1 := String(_m._amb.stream.resource_path)
		_m.select_course(35)                     # dünya 3 — BAŞKA vakit
		var bek2 := String(_m.call("dunya_ambiyansi", 3))
		var amb2: bool = String(_m._amb.stream.resource_path).contains(bek2)
		# ⚠ ÇÖKME DENETİMİ: iki farklı dünya AYNI dosyayı veriyorsa
		# "dünyayla değişir" iddiası boştur — eski kusurun imzası tam buydu.
		var amb_farkli: bool = yol1 != String(_m._amb.stream.resource_path)
		_m._vox_play("cheer")
		var vox_ok: bool = _m._vox != null and _m._vox.playing
		var game_music_stopped_in_menu := true   # menüde host müziği durur
		_m._shell.show_menu()
		game_music_stopped_in_menu = not _m._music.playing and _m._shell._menu_music.playing
		var ok := menu_music_ok and amb1 and loop_ok and amb2 and amb_farkli \
				and vox_ok and game_music_stopped_in_menu
		print("[audio] menü-müzik=%s amb-d0=%s loop=%s amb-d3=%s farklı=%s vokal=%s menüde-sus=%s -> %s" % [
			menu_music_ok, amb1, loop_ok, amb2, amb_farkli, vox_ok,
			game_music_stopped_in_menu, "PASS" if ok else "FAIL"])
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
