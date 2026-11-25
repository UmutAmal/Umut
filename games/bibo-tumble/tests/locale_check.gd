extends SceneTree
## FAZ L: 5 dil yüklü mü, tr() gerçekten çeviriyor mu, kabuk dil değişiminde
## yeniden kuruluyor mu. Exit 0 = PASS.

var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		var results: Array = []
		var expect := {"en": "PLAY ▶", "de": "SPIELEN ▶", "es": "JUGAR ▶", "fr": "JOUER ▶", "tr": "OYNA ▶"}
		var ok := true
		for code in expect:
			TranslationServer.set_locale(code)
			var got: String = _m._shell.tr("SHELL_PLAY")
			var this_ok: bool = got == expect[code]
			ok = ok and this_ok
			results.append("%s=%s" % [code, "✓" if this_ok else ("HATA(%s)" % got)])
		# canlı yeniden kurulum: EN'e geç -> menüdeki OYNA butonu İngilizce olmalı
		TranslationServer.set_locale("en")
		_m._shell._rebuild(false)
		var play_btn: Button = null
		for c in _m._shell._menu.get_children():
			if c is Button and (c as Button).text.contains("PLAY"):
				play_btn = c
		var rebuild_ok := play_btn != null
		# alt başlık anahtarı da çevrildi mi
		var sub_ok := false
		for c in _m._shell._menu.get_children():
			if c is Label and (c as Label).text.contains("live-show parkour"):
				sub_ok = true
		# İÇERİK: kurs adları + replikler + formatlar EN/DE'de çevriliyor mu
		TranslationServer.set_locale("en")
		var c1: bool = _m._shell.tr("ÇATI KLASİĞİ") == "ROOFTOP CLASSIC"
		var c2: bool = _m._shell.tr("OHHH! NE DÜŞÜŞTÜ!") == "OHHH! WHAT A TUMBLE!"
		var c3: bool = _m._shell.tr("TMB_HUD_FMT").contains("TIME")
		TranslationServer.set_locale("de")
		var c4: bool = _m._shell.tr("BÜYÜK GECE FİNALİ") == "DAS GROSSE NACHTFINALE"
		var content_ok := c1 and c2 and c3 and c4
		TranslationServer.set_locale("tr")
		ok = ok and rebuild_ok and sub_ok and content_ok
		print("[locale] %s | rebuild=%s subtitle-en=%s içerik=%s -> %s" % [
			" ".join(PackedStringArray(results)), rebuild_ok, sub_ok, content_ok, "PASS" if ok else "FAIL"])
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
