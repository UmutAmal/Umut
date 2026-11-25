extends SceneTree
## EL YERLEŞİMİ — kartlar EKRANA SIĞIYOR MU?
##
## Bir eli yatayda dizen formül `n-1` ADIM + BİR TAM KART kadar yer kaplar ama
## bölen `n` idi; son kartın genişliği hesaba katılmıyordu. ÖLÇÜLDÜ: 13 kartlık
## standart el (Hearts/Spades) **-4.5 .. 724.5** aralığına düşüyordu — tasarım
## eni 720, yani ilk ve son kart iki yandan da KIRPILIYORDU. Cihazda ekranın
## iki kenarında kart beyazı ölçüldü. Az kartlı ellerde sığdığı için
## görülmemişti.
##
## Formülün **13 KOPYASI** vardı (2 çekirdek + 11 oyun görünümü). Bu test
## kopyaları KAYNAKTAN OKUR — yeni bir kopya eklenirse ya da biri eski hâline
## dönerse yakalar. Exit 0 = PASS.
const EN := 720.0
const DESEN := "/ float(maxi(n, 1))"

func _initialize() -> void:
	var hata := 0
	var bakilan := 0
	for yol in _gd_dosyalari("res://scripts"):
		var metin := FileAccess.get_file_as_string(yol)
		if metin == "":
			continue
		var satirlar := metin.split("\n")
		for i in satirlar.size():
			var s: String = satirlar[i]
			if not s.contains("var step := minf("):
				continue
			bakilan += 1
			# ESKİ BÖLEN: `maxi(n, 1)` — son kartın genişliği düşülmemiş demektir.
			if s.contains(DESEN):
				print("[el] %s:%d  eski bölen (maxi(n, 1)) — son kart genişliği düşülmemiş" % [
					yol.get_file(), i + 1])
				print("     %s" % s.strip_edges())
				hata += 1
	if bakilan == 0:
		print("[el] hiç `var step := minf(` bulunamadı — test hedefini kaybetmiş olabilir")
		quit(1)
		return
	if hata > 0:
		print("[el] %d kopyada eski formül (%d yerleşim satırı tarandı)" % [hata, bakilan])
		quit(1)
		return
	# Düzeltilmiş formülü sayısal olarak da sına.
	var kumeler := [
		["trick_game (CW=92)", 92.0, 30.0, 100.0, [1, 2, 5, 8, 10, 13]],
		["battle_view (BW=96)", 96.0, 40.0, 108.0, [1, 2, 4, 6, 8, 10]],
		["ginrummy (CW=88)", 88.0, 24.0, 94.0, [1, 7, 10, 11]],
	]
	for k in kumeler:
		var w: float = float(k[1])
		var kenar: float = float(k[2])
		var azami: float = float(k[3])
		for n in (k[4] as Array):
			var adet: int = int(n)
			var step: float = minf(azami, (EN - kenar - w) / float(maxi(adet - 1, 1)))
			var x0: float = (EN - (step * float(adet - 1) + w)) * 0.5
			var x1: float = x0 + step * float(adet - 1) + w
			if x0 < 0.0 or x1 > EN:
				print("[el] %s n=%d → %.1f .. %.1f EKRAN DIŞI" % [String(k[0]), adet, x0, x1])
				hata += 1
	if hata > 0:
		print("[el] %d sorun" % hata)
		quit(1)
		return
	print("[el] %d yerleşim satırı · eski bölen yok · sayısal sınama temiz" % bakilan)
	quit(0)

func _gd_dosyalari(kok: String) -> Array:
	var cikti: Array = []
	var d := DirAccess.open(kok)
	if d == null:
		return cikti
	d.list_dir_begin()
	var ad := d.get_next()
	while ad != "":
		var tam := kok + "/" + ad
		if d.current_is_dir():
			cikti.append_array(_gd_dosyalari(tam))
		elif ad.ends_with(".gd"):
			cikti.append(tam)
		ad = d.get_next()
	d.list_dir_end()
	return cikti
