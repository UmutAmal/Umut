extends SceneTree
## HARİTA KATALOĞU: 8 HARİTA GERÇEKTEN 8 FARKLI YER Mİ? Çıkış 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## "Harita ekledim" en kolay yalan söylenen iddiadır: arazinin rengini
## değiştirip sekiz ad vermek sekiz harita yapmaz. night-hunt'ta harita bir
## TAKTİK ZEMİNDİR — sırtını dayayacak yer, kaçış yolu, görüş mesafesi,
## düşmanın geliş yönü. Sekiz harita aynı taktiği ödüllendiriyorsa o bir
## haritanın sekiz boyasıdır.
##
## Üç soru sorulur ve üçü de KOŞTURULARAK cevaplanır:
##
##   A. GEÇİLEBİLİRLİK — düşman oyuncuya ULAŞABİLİYOR mu? Ulaşamayan düşman
##      ölmez, dalga bitmez, oyun KİLİTLENİR. Bu, sayaçta asla görünmeyen
##      ama oyunu oynanamaz yapan türden bir hatadır.
##   B. ERİŞİLEBİLİRLİK — 8 haritanın hepsi açılabiliyor ve gerçekten
##      kuruluyor mu? Kurulmayan harita, olmayan haritadır.
##   C. KARAKTER — haritalar birbirinden ÖLÇÜLEBİLİR biçimde ayrılıyor mu?
##      Aynı sütun profili, aynı harita demektir; adı farklı olsa bile.

var _f := 0
var _m: Node
var _hatalar: Array[String] = []


func _initialize() -> void:
	var d := DirAccess.open("user://")
	if d:
		for f in d.get_files():
			if f.ends_with(".save"):
				d.remove(f)
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	var kat: Array = Terrain.haritalar()
	if kat.size() < 8:
		_hatalar.append("katalogda %d harita var, 8 bekleniyor" % kat.size())
		return _bitir()

	_a_gecilebilirlik(kat)
	_b_erisilebilirlik(kat)
	_c_karakter(kat)
	return _bitir()


func _bitir() -> bool:
	if _hatalar.is_empty():
		print("[harita] PASS")
		quit(0)
	else:
		for h in _hatalar:
			print("FAIL: " + h)
		quit(1)
	return true


## ── A) DÜŞMAN OYUNCUYA ULAŞABİLİYOR MU ─────────────────────────────────────
## Arazi sütun yükseklikleriyle kuruluyor. Bitişik iki sütun arasındaki fark
## 1 kademeyi aşarsa yürüyen düşman tırmanamaz: doğduğu yerde takılır, ölmez,
## dalga hiç bitmez. Oyuncu bir daha hiçbir şey yapamaz — çökme yok, hata
## mesajı yok, sadece sonsuz bekleyiş. Bu yüzden burada kontrol ediliyor.
func _a_gecilebilirlik(kat: Array) -> void:
	for h in kat:
		var hd: Dictionary = h
		var sut: Array = hd.get("sutunlar", [])
		if sut.is_empty():
			_hatalar.append("%s: sütun profili boş" % hd.get("id", "?"))
			continue
		for i in range(sut.size() - 1):
			var fark: int = absi(int(sut[i + 1]) - int(sut[i]))
			if fark > 1:
				_hatalar.append("%s: %d→%d sütununda %d kademelik sıçrama — düşman tırmanamaz, dalga hiç bitmez"
					% [hd.get("id", "?"), i, i + 1, fark])
				break
		# Doğuş noktası oyuncunun ulaşabileceği bir yerde mi: arazinin
		# genişliği doğuş mesafesini kapsamalı, yoksa düşman haritanın
		# DIŞINDA doğar ve hiç görünmez.
		var genislik_px: float = float(sut.size()) * Terrain.TILE
		var dogus: float = float(hd.get("dogus_mesafe", 620.0))
		if dogus >= genislik_px:
			_hatalar.append("%s: doğuş mesafesi %.0f px, arazi yalnız %.0f px — düşman harita dışında doğar"
				% [hd.get("id", "?"), dogus, genislik_px])


## ── B) HEPSİ AÇILIYOR VE KURULUYOR MU ──────────────────────────────────────
func _b_erisilebilirlik(kat: Array) -> void:
	# Açılış eşikleri ulaşılabilir mi: 24. dalgaya kadar hepsi açılmalı.
	# Açılmayan harita, katalogda görünen ama oyuncunun asla göremeyeceği
	# içeriktir (bu depoda 98 hikâye bölümü tam böyle kaybolmuştu).
	var acik24: Array = Terrain.acik(24)
	if acik24.size() != kat.size():
		_hatalar.append("24. dalgada yalnız %d/%d harita açık — kalanı ölü içerik"
			% [acik24.size(), kat.size()])
	if Terrain.acik(1).is_empty():
		_hatalar.append("1. dalgada hiç harita açık değil — oyun başlayamaz")

	# GERÇEKTEN KURULUYOR MU: veri doğru olsa da `build_harita` onu araziye
	# çevirmiyorsa harita yoktur. Kaynak okumak yetmez, kurup ölçüyoruz.
	for h in kat:
		var hd: Dictionary = h
		var t := Terrain.new()
		_m.add_child(t)
		t.build_harita(hd, 1)
		var sut: Array = hd.get("sutunlar", [])
		var beklenen: float = float(int(sut[0])) * -Terrain.TILE
		var olculen: float = t.ground_y(24.0)
		if not is_equal_approx(olculen, beklenen):
			_hatalar.append("%s: arazi profil verisinden kurulmuyor (x=24'te zemin %.1f, beklenen %.1f)"
				% [hd.get("id", "?"), olculen, beklenen])
		t.queue_free()


## ── C) HARİTALAR BİRBİRİNDEN AYRILIYOR MU ──────────────────────────────────
## Ölçüt sayı değil PROFİL: iki harita aynı sütun dizisini veriyorsa aynı
## haritadır. Ayrıca engebe (bitişik sütunlar arası ortalama fark) dağılımı
## düz olmamalı — hepsi aynı engebedeyse "farklı taktik" iddiası ölçülemez.
func _c_karakter(kat: Array) -> void:
	for i in range(kat.size()):
		for j in range(i + 1, kat.size()):
			if (kat[i] as Dictionary).get("sutunlar", []) == (kat[j] as Dictionary).get("sutunlar", []):
				_hatalar.append("%s ile %s aynı araziyi veriyor — biri gereksiz"
					% [(kat[i] as Dictionary).get("id", "?"),
					   (kat[j] as Dictionary).get("id", "?")])
	var eng: Array = []
	var gor: Array = []
	var dog: Array = []
	for h in kat:
		var sut: Array = (h as Dictionary).get("sutunlar", [])
		var t := 0.0
		for i in range(sut.size() - 1):
			t += float(absi(int(sut[i + 1]) - int(sut[i])))
		eng.append(t / maxf(float(sut.size()), 1.0))
		gor.append(float((h as Dictionary).get("gorus", 1.0)))
		dog.append(float((h as Dictionary).get("dogus_mesafe", 620.0)))
	eng.sort()
	gor.sort()
	dog.sort()
	print("[harita] engebe %.3f-%.3f · görüş %.2f-%.2f · doğuş %.0f-%.0f px"
		% [eng[0], eng[-1], gor[0], gor[-1], dog[0], dog[-1]])
	# Üç eksenin de gerçekten AÇILMASI gerekir. Biri düzse o eksende sekiz
	# harita aynıdır ve "farklı taktik" iddiasının o parçası boştur.
	if eng[-1] - eng[0] < 0.20:
		_hatalar.append("engebe aralığı çok dar (%.3f) — haritalar aynı zemin"
			% (eng[-1] - eng[0]))
	if gor[-1] - gor[0] < 0.30:
		_hatalar.append("görüş aralığı çok dar (%.2f) — gece hepsinde aynı"
			% (gor[-1] - gor[0]))
	if dog[-1] - dog[0] < 120.0:
		_hatalar.append("doğuş mesafesi aralığı çok dar (%.0f px) — düşman hepsinde aynı yerden geliyor"
			% (dog[-1] - dog[0]))
