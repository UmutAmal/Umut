extends SceneTree
## MAĞAZA ÖNİZLEMELERİ OYNANIŞ SIRASINDA ÇİZMEMELİ.
##
## ── ÖLÇÜLEN KUSUR ────────────────────────────────────────────────────────
## `_build_shop()` her mağaza kartına bir `SubViewport` kuruyor; içinde DERİLİ
## bir karakter + ortam + kamera var. Kurulumda `render_target_update_mode`
## elle `UPDATE_ALWAYS` yapılıyordu — yani oyuncu koşarken, mağaza kapalıyken,
## altı karakter her kare yeniden deri dönüşümünden geçip çiziliyordu.
## Oynanış karesi: **30,3 ms → 9,5 ms** (düzeltmeden sonra, üç koşu ±%0,4).
## Suçlu üçgen değildi: 48.628 üçgenlik 25 küre ~0 ms, 37.000 üçgenlik 28
## derili mesh 21 ms. Çizim çağrısı da değildi: 200 çağrı silmek 0,6 ms.
##
## ── NEDEN BU TEST BÖYLE YAZILDI (iki başarısız denemeden sonra) ──────────
## `SubViewportContainer` çocuğunun modunu KENDİ YÖNETİYOR — ölçüldü:
##   kurulumdan sonra 2 (WHEN_VISIBLE) · mağaza AÇIK 4 (ALWAYS) · KAPALI 0
## Yani kap her görünürlük değişiminde modu EZİYOR. Orijinal `UPDATE_ALWAYS`
## kalıcı olabiliyordu çünkü kap O OTURUMDA HİÇ GÖRÜNÜR OLMAMIŞTI: mağazayı
## bir kez açıp kapatan oyuncuda kusur kendiliğinden düzeliyor, hiç açmayan
## oyuncuda kare süresi üçe katlanıyordu.
##
## Bunun iki sonucu var ve ikisi de teste yansıdı:
##   1. "Mağaza açıkken önizleme çiziliyor mu" diye bakan bir test KUSURU
##      GÖREMEZ — kap zaten ALWAYS'e çeviriyor. İlk iki sürüm tam bu yüzden
##      karşı sınamada düşmedi ve atıldı.
##   2. Doğru soru tersidir: MAĞAZA HİÇ AÇILMAMIŞKEN hiçbir görünüm
##      ALWAYS'te olmamalı.
##
## Exit 0 = PASS.
var _f := 0
var _m: Node

func _initialize() -> void:
	var yol: String = ProjectSettings.get_setting("application/run/main_scene", "")
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)

func _vps(n: Node, a: Array) -> void:
	if n is SubViewport:
		a.append(n)
	for c in n.get_children():
		_vps(c, a)

## Menüyü kapatıp oyunu başlatır — MAĞAZAYA HİÇ DOKUNMADAN.
func _oyna(n: Node) -> bool:
	if n.has_method("hide_menu"):
		n.call("hide_menu")
		var cfg = n.get("_cfg")
		if cfg is Dictionary and cfg.has("on_play"):
			var cb = cfg["on_play"]
			if cb is Callable and (cb as Callable).is_valid():
				(cb as Callable).call()
		return true
	for c in n.get_children():
		if _oyna(c):
			return true
	return false

func _process(_d: float) -> bool:
	_f += 1
	if _f == 4:
		_oyna(_m)
		return false
	if _f < 30:
		return false
	var a: Array = []
	_vps(_m, a)
	if a.is_empty():
		# Önizleme kurulumu kaybolduysa bu testin konusu da kalmaz; sessizce
		# geçmek yerine söylenir (sıfır aday = sonuç değil).
		print("[magaza] hiç SubViewport yok — önizleme kurulumu değişmiş, "
			+ "bu denetim artık bir şey ölçmüyor")
		quit(1)
		return true
	var hep := 0
	var gorunur_kap := 0
	for v in a:
		var vp := v as SubViewport
		if vp.render_target_update_mode == SubViewport.UPDATE_ALWAYS:
			hep += 1
		var par := (v as Node).get_parent()
		if par is SubViewportContainer and (par as Control).is_visible_in_tree():
			gorunur_kap += 1
	if hep > gorunur_kap:
		print("[magaza] oynanışta %d/%d görünüm UPDATE_ALWAYS ama yalnız %d "
			% [hep, a.size(), gorunur_kap] + "tanesinin kabı görünür — "
			+ "gizli görünümler her kare derili karakter çiziyor "
			+ "(ölçüldü: kare 9,5 → 30,3 ms)")
		quit(1)
		return true
	print("[magaza] oynanışta %d görünümün hiçbiri boşuna çizmiyor "
		% a.size() + "(görünür kap: %d) -> PASS" % gorunur_kap)
	quit(0)
	return true
