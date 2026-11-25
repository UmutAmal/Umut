extends SceneTree
## HARİTANIN KENARI — duvar mı, dipsiz boşluk mu?
##
## ÖLÇÜLDÜ (2026-08-31): oyuncu x = 140'ta doğuyor, arazi 0'da bitiyor ve
## **orada duvar yoktu.** Sola yürüyen oyuncu x = −238'e kadar gidip düşüyor,
## düşerken de kamera `limit_left = 0`'da durduğu için EKRAN DIŞINDA kalıyordu:
## oyuncu iki saniye sola yürüyor ve neden öldüğünü göremiyordu.
##
## Haritanın ORTASINDAKİ uçurumlar bilerek ölümcül (bkz. `ucurum.gd`) — onlar
## tasarım. Haritanın KENARI ise tasarım değil, eksik sınırdı.
##
## Test oyuncuyu iki uca da sonuna kadar yürütür ve iki şey ölçer:
##   A. arazi dışına ÇIKMIYOR
##   B. yürümekten ÖLMÜYOR (yani kenar bir duvar, uçurum değil)
## Exit 0 = PASS.
const SOL_KARE := 1200      ## 210 px/s ile ~3.3 s — 140 px'lik payı fazlasıyla aşar
const SAG_KARE := 5000      ## 3360 px'lik haritayı baştan sona geçmeye yeter

var _m: Node
var _f := 0
var _minx := 1.0e9
var _maxx := -1.0e9
var _olcum := 0

func _initialize() -> void:
	_m = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	var p = _m.get("player")
	var tc = _m.get("_touch")
	if p == null or tc == null:
		return false
	if _f == 5:
		# Ölçülen şey KENAR, temas hasarı değil: düşmanlar öldürmesin.
		p.set("health", 1.0e9)
	if _f < 5:
		return false
	_minx = minf(_minx, p.global_position.x)
	_maxx = maxf(_maxx, p.global_position.x)
	_olcum += 1
	if _f < SOL_KARE:
		tc.set("yatay", -1.0)
		return false
	if _f < SAG_KARE:
		tc.set("yatay", 1.0)
		return false

	var terrain = _m.get("terrain")
	var en: float = float(terrain.call("width_px"))
	var hata := 0
	if _olcum < 100:
		print("[kenar] ölçüm alınamadı — test boşa geçiyor"); quit(1); return true
	# SIRA ÖNEMLİ: "yürümedi" koruması SINIR denetimlerinden SONRA gelir.
	# Karşı-denetimde ölçüldü: duvar kaldırılınca oyuncu 378 px yürüyüp
	# uçuruma düşüyor ve ölüyor — yani bir daha yürüyemiyor. Koruma önce
	# gelseydi test "boşa geçiyor" der ve ASIL kusuru (kenarda duvar yok)
	# hiç bildirmezdi. Yanlış teşhis, teşhissizlikten kötüdür.
	if _minx < 0.0:
		print("[kenar] SOL KENARDA DUVAR YOK: oyuncu x=%.1f'e çıktı (arazi 0'da başlıyor)" % _minx)
		hata += 1
	if _maxx > en:
		print("[kenar] SAĞ KENARDA DUVAR YOK: oyuncu x=%.1f'e çıktı (arazi %.0f'de bitiyor)" % [_maxx, en])
		hata += 1
	if bool(p.get("down")):
		print("[kenar] OYUNCU YÜRÜMEKTEN ÖLDÜ — kenar duvar değil uçurum")
		hata += 1
	# Yürüme gerçekten oldu mu? Sınırlar temizse ve oyuncu hiç yürümediyse
	# test hiçbir şey ölçmemiştir — sessizce yeşil yanmasın.
	if hata == 0 and _maxx - _minx < 500.0:
		print("[kenar] oyuncu yürümedi (%.0f px) — test boşa geçiyor" % (_maxx - _minx))
		quit(1)
		return true
	if hata > 0:
		print("[kenar] %d kusur" % hata); quit(1); return true
	print("[kenar] gezilen [%.0f .. %.0f] · arazi [0 .. %.0f] · oyuncu hayatta" % [
		_minx, _maxx, en])
	quit(0)
	return true
