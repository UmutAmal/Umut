extends SceneTree
## DOKUNUŞ → HÜCRE EŞLEMESİ ÇİZİMLE AYNI MI?
##
## NEDEN BU TEST VAR (2026-10-14): oyun emülatörde ELLE OYNANDIĞINDA
## oynanamıyordu — hiçbir ürün sürüklenemiyor, dokunuşlar bir hücre
## şaşıyordu. O sırada 31 testin 31'i, on yedi kapının tamamı YEŞİLDİ.
##
## Kök sebep: tahta GDD §M3 ile SIZE 5 → 7 büyütüldü. Çizim tarafı
## (`_cell_pos`) ortalamayı `(SIZE-1)*0.5` ile hesaplıyordu, vuruş tarafı
## (`_duzlemden_hucre`) ise sabit `2.0` kullanıyordu. İkisi bir hücre
## ayrışınca GÖRÜLEN YER DOKUNULAN YER OLMAKTAN ÇIKTI.
##
## 31 testin hiçbiri bu iki işlevi BİRLİKTE koşmuyordu; her biri tek
## başına "doğru" görünüyordu. Bu test ikisini birbirine BAĞLAR: çizimin
## koyduğu yere dokunulunca aynı hücre dönmeli. Ayrışma ne zaman olursa
## olsun burada düşer.
##
## KARŞI SINAMA: `_duzlemden_hucre` içindeki `YARI_HUCRE` yerine `2.0`
## yazıldığında bu test SIZE 7'de 49 hücrenin 49'unda da düşer — kusurlu
## sabit tüm tahtayı sınırların dışına ittiği için hepsi -1 döner
## (ÖLÇÜLDÜ 2026-10-14, tahmin değil).

var _f := 0
var _m: Node


func _initialize() -> void:
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false

	var size: int = _m.get("SIZE")
	var cell: float = _m.get("CELL")
	var hata := 0
	var toplam := 0

	# 1) GİDİŞ-DÖNÜŞ: çizimin koyduğu her hücre merkezi kendi indeksini vermeli.
	for i in size * size:
		var p: Vector3 = _m.call("_cell_pos", i)
		var geri: int = _m.call("_duzlemden_hucre", p)
		toplam += 1
		if geri != i:
			hata += 1
			if hata <= 5:
				print("  ✗ hücre %d → konum %s → geri %d" % [i, p, geri])

	# 2) KENAR: tahtanın dışına düşen nokta -1 dönmeli (içeri kıvrılmamalı).
	var disari := Vector3(float(size) * cell, 0.0, 0.0)
	var d_sonuc: int = _m.call("_duzlemden_hucre", disari)
	if d_sonuc != -1:
		hata += 1
		print("  ✗ tahta dışı nokta %s → %d (−1 bekleniyordu)" % [disari, d_sonuc])

	# 3) SERVİS BÖLGESİ tahtayla ÇAKIŞMAMALI. Üst sıranın merkezi servis
	#    eşiğinin içinde kalırsa o sıra asla dokunulamaz — kusurun ikinci
	#    yüzü tam olarak buydu.
	var ust_sira_z: float = _m.call("_cell_pos", 0).z
	var kenar: float = _m.get("TAHTA_KENAR")
	if ust_sira_z <= -kenar:
		hata += 1
		print("  ✗ üst sıra z=%.2f servis bölgesinin (z < %.2f) İÇİNDE — dokunulamaz"
			% [ust_sira_z, -kenar])

	print("[vurus_esleme] %d hücre sınandı, %d hata" % [toplam, hata])
	if hata == 0:
		print("[vurus_esleme] -> PASS")
		quit(0)
	else:
		print("[vurus_esleme] -> FAIL")
		quit(1)
	return true
