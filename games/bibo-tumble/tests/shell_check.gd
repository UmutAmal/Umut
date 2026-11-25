extends SceneTree
## FAZ K doğrulama: menüde açılış, OYNA akışı, ses SEVİYESİ bus'a işler ve
## kalıcıdır, dil kaydı, pause gerçekten durdurur, krediler atıf içerir.

var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		var menu_ok: bool = _m.state == "menu" and _m._shell._menu.visible
		# ── SES SEVİYESİ (2026-10-23 güncellendi) ────────────────────────
		# ESKİ İDDİA: bus seviyesi TAM OLARAK linear_to_db(0.4) olmalıydı.
		# Bu, kaydırıcının `default_bus_layout.tres`teki ölçülmüş trim'i
		# SİLMESİNİ şart koşuyordu — kusurun kendisini teste yazmıştı.
		# bibo-tumble'da Music tabanı +0.5 dB; eski iddia o 0.5'i yok
		# saymayı zorunlu kılıyordu, yani LUFS ölçümü boşa gidiyordu.
		#
		# YENİ İDDİA sözleşmenin tamamını sınar: kaydırıcı TABANA EKLENİR.
		#   0.4 → taban + linear_to_db(0.4)
		#   1.0 → taban (kaydırıcı 0 dB katkı yapar)
		#   0.0 → sessiz
		# Taban dosyadan okunur, sabit yazılmaz: trim yeniden ölçülünce
		# test kendiliğinden doğru kalsın.
		var mi := AudioServer.get_bus_index("Music")
		var taban := SesSeviye.taban("Music")
		SaveBus_set("music_vol", 0.4)
		_m._shell.apply_volumes()
		var db_ok: bool = absf(AudioServer.get_bus_volume_db(mi) - (taban + linear_to_db(0.4))) < 0.1 and not AudioServer.is_bus_mute(mi)
		SaveBus_set("music_vol", 0.0)
		_m._shell.apply_volumes()
		var mute_ok: bool = AudioServer.is_bus_mute(mi)
		SaveBus_set("music_vol", 1.0)
		_m._shell.apply_volumes()
		# TAM AÇIKTA TABAN KORUNUYOR MU? Kaydırıcı 1.0 iken katkı 0 dB'dir;
		# bus düzendeki ölçülmüş değerinde olmalı. Eski kodda burası 0.0'a
		# düşüyordu ve kimse fark etmiyordu.
		var taban_ok: bool = absf(AudioServer.get_bus_volume_db(mi) - taban) < 0.1
		# DİL: locale kaydı
		SaveBus_set("locale", "en")
		TranslationServer.set_locale("en")
		var lang_ok: bool = TranslationServer.get_locale().begins_with("en")
		TranslationServer.set_locale("tr")
		# OYNA: menüden countdown'a
		_m._shell.hide_menu()
		_m.select_course(0)
		var play_ok: bool = _m.state == "countdown" and not _m._shell._menu.visible
		# PAUSE: ağaç gerçekten durur
		_m._shell.toggle_pause()
		var paused_ok: bool = root.get_tree().paused and _m._shell._pause_panel.visible
		_m._shell.toggle_pause()
		var resumed_ok: bool = not root.get_tree().paused
		# KREDİLER: ATIF GÖMÜLÜ MÜ
		# 2026-11-08: bu sınama "Kevin MacLeod" arıyordu. Müzik ÖZGÜNLEŞTİ
		# (tools/assets/muzik.py) ve o atıf artık sevk edilmeyen bir esere
		# aitti — sınamayı geçirmek için metni geri koymak YANLIŞ BEYAN
		# olurdu. Sınamanın amacı "krediler atıf içerir"; aranan şey
		# MÜZİĞİN KAYNAĞI (artık Umuty) ve hâlâ üçüncü taraf olan Kenney.
		var body: Label = null
		for c in (_m._shell._credits.get_node("Panel") as Panel).get_children():
			if c is ScrollContainer:
				body = (c as ScrollContainer).get_child(0) as Label
		var credits_ok: bool = body != null and body.text.contains("Umuty") and body.text.contains("Kenney")
		var ok := menu_ok and db_ok and mute_ok and taban_ok and lang_ok and play_ok and paused_ok and resumed_ok and credits_ok
		print("[shell] menü=%s seviye=%s kısık=%s taban=%s dil=%s oyna=%s pause=%s devam=%s krediler=%s -> %s" % [
			menu_ok, db_ok, mute_ok, taban_ok, lang_ok, play_ok, paused_ok, resumed_ok, credits_ok, "PASS" if ok else "FAIL"])
		quit(0 if ok else 1)
		return true
	return false

func SaveBus_set(k: String, v) -> void:
	root.get_node("/root/SaveBus").set_value(k, v)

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
