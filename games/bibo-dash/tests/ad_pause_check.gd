extends SceneTree
## REKLAM AÇIKKEN OYUN DURUR, SES SUSAR, KAPANINCA ESKİ HÂLİNE DÖNER. Exit 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## Reklam perdesi açılıyordu ama oyun ARKADA ÇALIŞMAYA DEVAM EDİYORDU. Gerçek
## bir tam ekran reklamda bunun iki somut sonucu var:
##   1) Oyuncu ekranı göremezken simülasyon sürüyor — reklam yüzünden ölüyor
##      ya da ilerleme kaybediyor.
##   2) Oyun müziği reklamın sesiyle üst üste biniyor.
##
## ── VE NEDEN "GERİ DÖNDÜRME" AYRICA SINANIYOR ──────────────────────────────
##
## Reklam kapanınca körü körüne `paused = false` yapmak DAHA KÖTÜ olurdu: oyun
## zaten duraklatılmış olabilir (sonuç paneli, duraklatma menüsü) ve reklam o
## menüleri kendiliğinden kapatırdı. Aynısı ses için geçerli — sesi kapatmış
## oyuncunun sesini açmamalıyız. Bu yüzden ÖNCEKİ DURUM saklanıp aynen geri
## konuyor; test iki senaryoyu da ölçer:
##   A) oyun açıkken   → reklamda dur/sus → sonra yine açık
##   B) oyun ZATEN duraklatılmışken → reklam sonrası YİNE duraklatılmış kalmalı

var _f := 0
var _t := 0.0
var _ad: Node
var _asama := 0
var _hatalar: Array[String] = []
var _a_once := {}


func _process(d: float) -> bool:
	_f += 1
	_t += d

	# ── A) OYUN AÇIKKEN ─────────────────────────────────────────────────────
	if _f == 3:
		_ad = load("res://addons/umuty_engine/scripts/ad_bus.gd").new()
		root.add_child(_ad)
		paused = false
		AudioServer.set_bus_mute(0, false)
		_ad.call("_goster", root)
		if not paused:
			_hatalar.append("A: reklam açıkken oyun DURMADI")
		if not AudioServer.is_bus_mute(0):
			_hatalar.append("A: reklam açıkken ses SUSMADI")
		_asama = 1

	if _asama == 1 and _t > 3.5:
		if paused:
			_hatalar.append("A: reklam kapandı ama oyun duraklatılmış kaldı")
		if AudioServer.is_bus_mute(0):
			_hatalar.append("A: reklam kapandı ama ses kapalı kaldı")
		# ── B) OYUN ZATEN DURAKLATILMIŞKEN ──────────────────────────────────
		paused = true
		AudioServer.set_bus_mute(0, true)
		_ad.call("_goster", root)
		_t = 0.0
		_asama = 2
		return false

	if _asama == 2 and _t > 3.5:
		if not paused:
			_hatalar.append("B: oyun zaten duraklatılmıştı, reklam onu AÇTI")
		if not AudioServer.is_bus_mute(0):
			_hatalar.append("B: ses zaten kapalıydı, reklam onu AÇTI")
		# ortamı temiz bırak
		paused = false
		AudioServer.set_bus_mute(0, false)
		if _hatalar.is_empty():
			print("[ad_pause] PASS — reklamda durdu/sustu, kapanınca önceki durum korundu")
			quit(0)
		else:
			for h in _hatalar:
				print("[ad_pause] HATA: %s" % h)
			quit(1)
		return true

	if _f > 2000:
		print("[ad_pause] HATA: zaman aşımı — reklam hiç kapanmadı")
		quit(1)
		return true
	return false
