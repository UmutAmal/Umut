class_name SudokuDurum
extends RefCounted
## OYUN DURUMU — oyuncunun tahtadaki tüm eylemleri burada yaşar.
##
## Çizimden ve arayüzden tamamen ayrı: test edilebilir, kaydedilebilir,
## geri alınabilir. Görünüm bu nesneyi OKUR, asla kendi durumunu tutmaz.
## (Depo dersi: durum iki yerde tutulursa bir gün ayrışır.)

const KALEM_YOK := 0

var kural: SudokuKural
var varyant := "klasik"
var zorluk := "kolay"
var tohum := 0

## Oyuncunun yazdığı tahta (ipuçları dâhil).
var tahta := PackedInt32Array()
## İlk verilen ipuçları — DEĞİŞTİRİLEMEZ hücreler.
var baslangic := PackedInt32Array()
## Tam çözüm (ipucu ve "katı denetim" için).
var cozum := PackedInt32Array()
## Hücre başına kalem (aday) işaretleri — bit maskesi.
var kalem := PackedInt32Array()

var hata_sayisi := 0
var ipucu_sayisi := 0
var sure := 0.0
var bitti := false

## Geri alma yığını. Her kayıt: {"h": hücre, "d": eski değer, "k": eski kalem}
var _gecmis: Array = []
var _ileri: Array = []


func kur(r: Dictionary) -> bool:
	if not r.get("tamam", false):
		return false
	kural = r["kural"]
	varyant = String(r.get("varyant", "klasik"))
	zorluk = String(r.get("zorluk", "kolay"))
	tohum = int(r.get("tohum", 0))
	baslangic = (r["tahta"] as PackedInt32Array).duplicate()
	tahta = baslangic.duplicate()
	cozum = (r["cozum"] as PackedInt32Array).duplicate()
	kalem = PackedInt32Array()
	kalem.resize(kural.hucre_sayisi)
	hata_sayisi = 0
	ipucu_sayisi = 0
	sure = 0.0
	bitti = false
	_gecmis.clear()
	_ileri.clear()
	return true


func verilmis(h: int) -> bool:
	return baslangic[h] != 0


func bos_sayisi() -> int:
	var n := 0
	for i in kural.hucre_sayisi:
		if tahta[i] == 0:
			n += 1
	return n


# ── EYLEMLER ─────────────────────────────────────────────────────────────

## Rakam yaz. Döndürür: {"oldu": bool, "hata": bool, "tamamlanan": Array}
## `tamamlanan` = bu hamleyle tamamlanan grup indeksleri (kutlama için).
func koy(h: int, d: int) -> Dictionary:
	if bitti or verilmis(h) or d < 1 or d > kural.n:
		return {"oldu": false, "hata": false, "tamamlanan": []}
	if tahta[h] == d:
		return sil(h)
	_kaydet(h)
	tahta[h] = d
	# ⚠ Kalem işareti yazılan hücrede TEMİZLENİR, ama komşulardan silinmez:
	# oyuncunun not aldığı adayları onun yerine silmek, onun düşüncesini
	# silmektir. "Otomatik kalem temizliği" ayar ekranında seçime bağlı.
	kalem[h] = KALEM_YOK
	var yanlis := not cozum.is_empty() and cozum[h] != d
	if yanlis:
		hata_sayisi += 1
	var tam := _tamamlanan_gruplar(h)
	_bitis_denetimi()
	return {"oldu": true, "hata": yanlis, "tamamlanan": tam}


func sil(h: int) -> Dictionary:
	if bitti or verilmis(h) or tahta[h] == 0:
		return {"oldu": false, "hata": false, "tamamlanan": []}
	_kaydet(h)
	tahta[h] = 0
	return {"oldu": true, "hata": false, "tamamlanan": []}


## Kalem işaretini çevir (varsa sil, yoksa ekle).
func kalem_cevir(h: int, d: int) -> bool:
	if bitti or verilmis(h) or tahta[h] != 0 or d < 1 or d > kural.n:
		return false
	_kaydet(h)
	kalem[h] ^= 1 << (d - 1)
	return true


func kalem_var(h: int, d: int) -> bool:
	return (kalem[h] & (1 << (d - 1))) != 0


## OTOMATİK KALEM — boş her hücreye grup kuralından çıkan adayları yazar.
## ⚠ Oyuncunun ELLE koyduğu işaretleri EZMEZ, EKLER: oyuncu bilerek sildiği
## bir adayı geri gelmiş bulursa aracı bir daha kullanmaz.
func otomatik_kalem() -> int:
	if bitti:
		return 0
	var c := SudokuCozucu.new(kural)
	var ad := c.adaylar(tahta)
	var degisen := 0
	for i in kural.hucre_sayisi:
		if tahta[i] != 0 or ad[i] == 0:
			continue
		var yeni: int = kalem[i] | ad[i]
		if yeni != kalem[i]:
			_kaydet(i)
			kalem[i] = yeni
			degisen += 1
	return degisen


## İPUCU — çözücüden sıradaki mantıklı adımı alır ve UYGULAR.
## Döndürür: `SudokuCozucu.ipucu_adimi` sözlüğü + {"uygulandi": bool}
func ipucu() -> Dictionary:
	if bitti:
		return {"tur": "yok", "uygulandi": false}
	var c := SudokuCozucu.new(kural)
	var a := c.ipucu_adimi(tahta, cozum)
	a["uygulandi"] = false
	var h := int(a.get("hucre", -1))
	if h < 0:
		return a
	if String(a.get("tur", "")) == "cakisma":
		# Hatalı rakamı SİLMEKLE yetinir, doğrusunu yazmaz: oyuncu kendi
		# hatasını düzeltsin, ipucu onu yalnız göstersin.
		_kaydet(h)
		tahta[h] = 0
		ipucu_sayisi += 1
		a["uygulandi"] = true
		return a
	_kaydet(h)
	tahta[h] = int(a.get("deger", 0))
	kalem[h] = KALEM_YOK
	ipucu_sayisi += 1
	a["uygulandi"] = true
	_bitis_denetimi()
	return a


func geri_al() -> bool:
	if _gecmis.is_empty():
		return false
	var k: Dictionary = _gecmis.pop_back()
	var h := int(k["h"])
	_ileri.append({"h": h, "d": tahta[h], "k": kalem[h]})
	tahta[h] = int(k["d"])
	kalem[h] = int(k["k"])
	bitti = false
	return true


func yinele() -> bool:
	if _ileri.is_empty():
		return false
	var k: Dictionary = _ileri.pop_back()
	var h := int(k["h"])
	_gecmis.append({"h": h, "d": tahta[h], "k": kalem[h]})
	tahta[h] = int(k["d"])
	kalem[h] = int(k["k"])
	_bitis_denetimi()
	return true


func geri_alinabilir() -> bool:
	return not _gecmis.is_empty()


func yinelenebilir() -> bool:
	return not _ileri.is_empty()


## Kural ihlali yapan hücreler (çözümden sapma DEĞİL — künyesi cozucu.gd'de).
func cakismalar() -> PackedInt32Array:
	var c := SudokuCozucu.new(kural)
	return c.cakismalar(tahta)


## Bir rakam tahtada kaç kez yazıldı — tuş takımı tükenen rakamı soluklaştırır.
func sayac(d: int) -> int:
	var n := 0
	for i in kural.hucre_sayisi:
		if tahta[i] == d:
			n += 1
	return n


# ── KAYIT ────────────────────────────────────────────────────────────────

func kaydet_sozluk() -> Dictionary:
	return {
		"varyant": varyant, "zorluk": zorluk, "tohum": tohum,
		"tahta": Array(tahta), "kalem": Array(kalem),
		"hata": hata_sayisi, "ipucu": ipucu_sayisi,
		"sure": sure, "bitti": bitti,
	}


## Kayıttan sürdür. `r` paketten gelen kurulum (tahta = İPUÇLARI).
## ⚠ Tahta boyu uyuşmazsa SESSİZCE yüklenmez: bozuk kayıt yüzünden
## dizin hatasıyla çökmek yerine oyun yeni bulmaca açar.
func surdur(r: Dictionary, kayit: Dictionary) -> bool:
	if not kur(r):
		return false
	var t = kayit.get("tahta", [])
	var k = kayit.get("kalem", [])
	if not (t is Array) or (t as Array).size() != kural.hucre_sayisi:
		return false
	for i in kural.hucre_sayisi:
		var v := int((t as Array)[i])
		tahta[i] = v if v >= 0 and v <= kural.n else 0
	if k is Array and (k as Array).size() == kural.hucre_sayisi:
		for i2 in kural.hucre_sayisi:
			kalem[i2] = int((k as Array)[i2]) & kural.tam_maske()
	# İpuçları HER ZAMAN paketten gelir, kayıttan değil: kayıt bozulsa bile
	# verilmiş hücreler değişmez.
	for i3 in kural.hucre_sayisi:
		if baslangic[i3] != 0:
			tahta[i3] = baslangic[i3]
	hata_sayisi = int(kayit.get("hata", 0))
	ipucu_sayisi = int(kayit.get("ipucu", 0))
	sure = float(kayit.get("sure", 0.0))
	_bitis_denetimi()
	return true


# ── İÇ ───────────────────────────────────────────────────────────────────

func _kaydet(h: int) -> void:
	_gecmis.append({"h": h, "d": tahta[h], "k": kalem[h]})
	_ileri.clear()


## `h`ye yazıldıktan sonra TAMAMLANAN gruplar. Grup "tamam" sayılmak için
## hem dolu hem ÇAKIŞMASIZ olmalı — hatalı doldurulan grup kutlanmaz.
func _tamamlanan_gruplar(h: int) -> Array:
	var out: Array = []
	for gi in kural.hucre_gruplari[h]:
		var g: PackedInt32Array = kural.gruplar[gi]
		var gorulen: int = 0
		var tam := true
		for c in g:
			var v: int = tahta[c]
			if v == 0:
				tam = false
				break
			var bit: int = 1 << (v - 1)
			if gorulen & bit:
				tam = false
				break
			gorulen |= bit
		if tam:
			out.append(gi)
	return out


func _bitis_denetimi() -> void:
	for i in kural.hucre_sayisi:
		if tahta[i] == 0:
			bitti = false
			return
	bitti = kural.gecerli_mi(tahta)
