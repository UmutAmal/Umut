extends SceneTree
## ÖĞRETİCİ BEŞ DİLDE Mİ?
##
## CİHAZDA GÖRÜLDÜ (2026-08-31, İngilizce okey, ilk el): öğretici kutusunun
## BAŞLIĞI "INDICATOR" yazarken GÖVDESİ ham Türkçe kalıyordu —
## "Bu taşın BİR ÜSTÜ o elin okeyidir." Alt satır da "1 / 5 · devam için
## dokun" diyordu. Yarı çevrilmiş bir öğretici, hiç çevrilmemiş olandan daha
## kötü görünür; üstelik bu, oyunu ilk açan oyuncunun GÖRDÜĞÜ İLK metin.
##
## İki ayrı sebep vardı:
##   1. `_draw()` yalnız `st["t"]`yi `tr()`den geçiriyordu, `st["d"]`yi değil.
##   2. Beş başlığın DÖRDÜ ve beş açıklamanın HEPSİ sözlükte yoktu.
##
## `anahtar.py` göremez: metin `STEPS` dizisinden geliyor, `tr("düz metin")`
## çağrısı yok. `i18n.py` de göremez: öğretici yalnız ilk elde ve `Label`
## olarak değil `draw_string` ile çiziliyor.
##
## Ölçüt: her adımın başlığı ve açıklaması, BEŞ dilin her birinde Türkçeden
## FARKLI bir karşılığa çevrilmeli. Exit 0 = PASS.
const DILLER := ["en", "de", "es", "fr"]

var _f := 0

func _process(_d: float) -> bool:
	_f += 1
	if _f < 4:
		return false
	var ogr = load("res://scripts/ui/tutorial.gd").new()
	root.add_child(ogr)
	var adimlar: Array = ogr.get("STEPS")
	if adimlar.size() < 3:
		print("[öğretici] adım yok (%d) — test boşa geçiyor" % adimlar.size())
		quit(1)
		return true

	# Türkçe karşılıklar taban: çeviri bunlardan FARKLI olmalı.
	TranslationServer.set_locale("tr")
	var taban: Array = []
	for a in adimlar:
		taban.append([tr(String((a as Dictionary).get("t", ""))),
					  tr(String((a as Dictionary).get("d", "")))])
	var sayac_tr := tr("%d / %d  ·  devam için dokun")

	var hata := 0
	var olcum := 0
	for dil in DILLER:
		TranslationServer.set_locale(dil)
		for i in adimlar.size():
			var a: Dictionary = adimlar[i]
			for k in ["t", "d"]:
				var ham := String(a.get(k, ""))
				if ham == "":
					continue
				olcum += 1
				var cev := tr(ham)
				if cev == String(taban[i][0 if k == "t" else 1]):
					print("[öğretici] %s: %s ÇEVRİLMEMİŞ — '%s'" % [dil, k, ham.substr(0, 46)])
					hata += 1
		olcum += 1
		if tr("%d / %d  ·  devam için dokun") == sayac_tr:
			print("[öğretici] %s: adım sayacı ÇEVRİLMEMİŞ" % dil)
			hata += 1
	if olcum < 20:
		print("[öğretici] yalnız %d ölçüm — test boşa geçiyor" % olcum)
		quit(1)
		return true
	if hata > 0:
		print("[öğretici] %d eksik çeviri" % hata)
		quit(1)
		return true
	print("[öğretici] %d adım × %d dil · başlık, açıklama ve sayaç çevrili"
		% [adimlar.size(), DILLER.size()])
	quit(0)
	return true
