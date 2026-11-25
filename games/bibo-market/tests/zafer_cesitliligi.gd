extends SceneTree
## ZİNCİRİN TEPESİNDEKİ ÖDÜL HER ZİNCİRDE BAŞKA MI GÖRÜNÜYOR?
##
## OLAY (2026-09-27): 24 zincirin 18'inde en üst kademenin (9) `model` alanı
## boştu. Boş kalınca `_item_node` `_make_craft(tier)` yedeğine düşüyor; o
## işlev ilkel şekillerden yapılmış ve ZİNCİR 2'nin adlarına göre yazılmış.
## Sonuç: "Meyve Sepeti", "Burger Menü", "Asya Ziyafeti", "Tatlı Şöleni" —
## on sekiz ayrı ödül de ekranda AYNI kutu-silindir nesne olarak çiziliyordu.
## Birleştirme oyununun bütün amacı o tepeye çıkmak; ödül hep aynıysa amaç yok.
##
## Bu test veri düzeyinde bakar: her zincirin tepesi ya KENDİ modeline sahip
## olmalı, ya da `_zafer_kompozisyonu`nun kurabileceği kadar (≥2) kendi alt
## kademe modeli bulunmalı. Ayrıca kompozisyonlar BİRBİRİNDEN farklı olmalı.
##
## Exit 0 = PASS.

const URUN := "res://data/content/urunler.json"
const KADEMELER := [3, 6, 8]          # `main.gd::ZAFER_KADEMELER` ile aynı
const TEPE := 9
## Bu üç zincirin AMACA YAZILMIŞ prosedürel üreticisi var (`_make_feast`,
## `_make_flower`, `_make_craft`) ve onlar kendi zincirlerinin adlarına göre
## şekil üretiyor — kompozisyoncuya ihtiyaçları yok, denetim dışı.
const OZEL_URETICI := [0, 1, 2]

func _process(_d: float) -> bool:
	var f := FileAccess.open(URUN, FileAccess.READ)
	if f == null:
		print("[zafer] urunler.json okunamadı")
		quit(1)
		return true
	var veri = JSON.parse_string(f.get_as_text())
	f.close()
	if not (veri is Array):
		print("[zafer] urunler.json beklenen biçimde değil")
		quit(1)
		return true

	var model := {}                    # "zincir:kademe" -> yol
	var zincirler := {}
	for r in veri:
		var z := int(r.get("zincir", -1))
		var k := int(r.get("kademe", -1))
		zincirler[z] = true
		var m := String(r.get("model", ""))
		if m != "":
			model["%d:%d" % [z, k]] = m

	var kusurlu: Array[String] = []
	var imzalar := {}
	for z in zincirler.keys():
		if OZEL_URETICI.has(int(z)):
			continue
		var tepe_k := "%d:%d" % [z, TEPE]
		if model.has(tepe_k):
			imzalar[str(model[tepe_k])] = z
			continue
		# kompozisyon kurulabiliyor mu
		var parcalar: Array[String] = []
		for kad in KADEMELER:
			var k2 := "%d:%d" % [z, kad]
			if model.has(k2) and not parcalar.has(String(model[k2])):
				parcalar.append(String(model[k2]))
		if parcalar.size() < 2:
			for kad2 in range(TEPE):
				var k3 := "%d:%d" % [z, kad2]
				if model.has(k3) and not parcalar.has(String(model[k3])):
					parcalar.append(String(model[k3]))
				if parcalar.size() >= 3:
					break
		if parcalar.size() < 2:
			kusurlu.append("zincir %d: tepe modeli YOK ve kompozisyon için "
				% z + "yeterli alt model yok (%d)" % parcalar.size())
			continue
		parcalar.sort()
		var imza := "|".join(parcalar)
		if imzalar.has(imza):
			kusurlu.append("zincir %d ile %d AYNI ödülü gösteriyor: %s"
				% [z, imzalar[imza], imza])
		imzalar[imza] = z

	if not kusurlu.is_empty():
		for k in kusurlu:
			print("[zafer] ✗ " + k)
		print("[zafer] zincirin tepesi her zincirde FARKLI görünmeli — "
			+ "bkz. main.gd::_zafer_kompozisyonu")
		quit(1)
		return true
	print("[zafer] %d zincir · %d farklı ödül kompozisyonu · hepsi ayrı"
		% [zincirler.size(), imzalar.size()])
	quit(0)
	return true
