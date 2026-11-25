extends SceneTree
## ANA MENÜDEN AÇILAN PANEL DURAKLAMIŞ AĞAÇTA İŞLİYOR MU?
##
## OLAY: bibo-bash `pause_on_menu: true` ile açılıyor — menü açıkken kabuk
## `get_tree().paused = true` yapıyor. Kabuk kendi düğümlerini
## `PROCESS_MODE_ALWAYS` ile kuruyor, ama `main.gd`den açılan kostüm paneli
## varsayılanı devralıyor (PAUSABLE). Sonuç: panel çiziliyor, KAPAT tıklanmıyor,
## kostüm seçilemiyor. Geri tuşu da Godot varsayılanıyla oyundan çıkıyor —
## yani oyuncu panele girince SIKIŞIYOR.
##
## Cihazda ölçüldü (Android 16): KAPAT'a üç kez dokunuldu, panel kapanmadı.
## Çökme yok, hata yok, log temiz. Panel çizilip ölü duruyor.
##
## Aynı kusur bibo-market'in albüm panelinde de vardı.
##
## ÖLÇÜT: menüden açılan her panelin kökü ya `PROCESS_MODE_ALWAYS` olmalı ya da
## bir üstü öyle olmalı; yoksa duraklamış ağaçta girdi almaz.
##
## Exit 0 = PASS.
var _f := 0
var _m: Node

func _initialize() -> void:
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	var ps: PackedScene = load(yol) if yol != "" else null
	if ps == null:
		print("[panel-işler] ana sahne yüklenemedi")
		quit(1)
		return
	_m = ps.instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	if _m == null:
		print("[panel-işler] sahne yok")
		quit(1)
		return true

	# Menü gerçekten duraklatıyor mu? Duraklatmıyorsa bu testin ölçeceği bir
	# şey yok ve sessizce geçmemeli.
	if not paused:
		print("[panel-işler] menü ağacı DURAKLATMIYOR — testin varsayımı düştü, "
			+ "ya `pause_on_menu` kapandı ya kabuk değişti")
		quit(1)
		return true

	_m.call("_open_costumes")
	var kat = _m.get("_costumes_ui")
	if kat == null:
		print("[panel-işler] kostüm paneli açılmadı")
		quit(1)
		return true

	var hata := 0
	if (kat as Node).process_mode != Node.PROCESS_MODE_ALWAYS:
		print("[panel-işler] kostüm paneli process_mode=%d — duraklamış ağaçta "
			% (kat as Node).process_mode + "girdi ALMAZ (ALWAYS=%d olmalı)"
			% Node.PROCESS_MODE_ALWAYS)
		hata += 1

	# Panel içindeki düğmeler gerçekten işleyebilir durumda mı? `can_process()`
	# ağacın duraklama durumunu da hesaba katar — `process_mode` alanına tek
	# başına bakmak yetmez, araya PAUSABLE bir düğüm girerse yine ölür.
	var dugme_sayisi := 0
	var olu := 0
	for b in _dugmeler(kat):
		dugme_sayisi += 1
		if not b.can_process():
			olu += 1
	if dugme_sayisi == 0:
		print("[panel-işler] panelde düğme yok — test boşa geçemez")
		hata += 1
	elif olu > 0:
		print("[panel-işler] %d/%d düğme duraklamış ağaçta işlemiyor"
			% [olu, dugme_sayisi])
		hata += 1

	if hata > 0:
		quit(1)
		return true
	print("[panel-işler] kostüm paneli duraklamış ağaçta işliyor · %d düğme canlı"
		% dugme_sayisi)
	quit(0)
	return true


func _dugmeler(n: Node) -> Array[Button]:
	var liste: Array[Button] = []
	if n is Button:
		liste.append(n as Button)
	for c in n.get_children():
		liste.append_array(_dugmeler(c))
	return liste
