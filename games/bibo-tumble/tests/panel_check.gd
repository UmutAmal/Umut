extends SceneTree
## D1'in 10 kursuna madalya yaz -> D1 sekmesinde 🏆 çıkmalı; D2'de çıkmamalı.
var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 10:
		var bus: Node = root.get_node("/root/SaveBus")
		bus.set_value("course_unlocked", 39)
		for i in 10:
			bus.set_value("best_medal_%d" % i, "ALTIN")
		_m._refresh_panel_buttons()
		return false
	if _f == 15:
		# ── ŞERİT ARTIK PENCERELİ (2026-08-21) ─────────────────────────────
		# Dünya 4'ten 32'ye çıktı. Ölçüldü: sekme `x = 28 + t*78`, genişlik 70,
		# panel 480 px → 32 sekme **2516 px** eder, panelin 5,2 katı. Şerit
		# pencereli oldu: [‹, D?, D?, D?, D?, ›]. Yani indeks 0 artık OK,
		# dünya sekmeleri 1..DUNYA_PENCERE arasında.
		var hatalar: Array[String] = []
		var tabs: Array = _m._world_tabs
		var pencere: int = int(_m.DUNYA_PENCERE)
		if tabs.size() != pencere + 2:
			hatalar.append("şeritte %d düğme — %d olmalı (ok + %d sekme + ok)"
				% [tabs.size(), pencere + 2, pencere])
		var t0: String = (tabs[1] as Button).text
		var t1: String = (tabs[2] as Button).text
		if not t0.contains("🏆"):
			hatalar.append("D1'in on kursu ALTIN ama kupa yok: '%s'" % t0)
		if t1.contains("🏆"):
			hatalar.append("D2 madalyasız ama kupa var: '%s'" % t1)

		# ── PENCERE GERÇEKTEN KAYIYOR MU ───────────────────────────────────
		# Seçili dünya pencerenin dışına çıkarsa pencere ona kaymalı; kaymazsa
		# oyuncu "20. dünyadayım" der ama sekmesini göremez — panel yalan söyler.
		_m._panel_world = 20
		_m._refresh_panel_buttons()
		var gorunur := false
		for i in range(1, tabs.size() - 1):
			if (tabs[i] as Button).text.contains("D21"):
				gorunur = true
		if not gorunur:
			hatalar.append("20. dünya seçiliyken sekmesi pencerede görünmüyor — panel yalan söyler")

		# ── OKLAR SINIRDA KAPANIYOR MU ─────────────────────────────────────
		_m._panel_world = 0
		_m._refresh_panel_buttons()
		if not (tabs[0] as Button).disabled:
			hatalar.append("ilk dünyadayken ‹ oku açık — basınca hiçbir şey olmaz")
		_m._panel_world = int(_m.WORLDS.size()) - 1
		_m._refresh_panel_buttons()
		if not (tabs[tabs.size() - 1] as Button).disabled:
			hatalar.append("son dünyadayken › oku açık")

		if hatalar.is_empty():
			print("[panel] PASS — %d düğmeli pencere · kupa doğru · pencere kayıyor · oklar sınırda kapanıyor"
				% tabs.size())
			quit(0)
		else:
			for h in hatalar:
				print("[panel] HATA: %s" % h)
			quit(1)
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
