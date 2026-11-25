extends SceneTree
## İÇERİK VERİSİ GERÇEKTEN KULLANILIYOR MU. Exit 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## Ürün tablosu koddan `data/content/urunler.json`'a taşındı. Genişleme planı
## bunu 30 satırdan **240 satıra** çıkarmayı öngörüyor.
##
## Taşımanın sinsi bir başarısızlık biçimi var: kod, veri okunamadığında
## YEDEK tabloya düşüyor (oyun çökmesin diye — doğru karar). Ama o yedek
## sessizce devreye girerse, JSON'a eklenen 210 ürün oyunda HİÇ GÖRÜNMEZ ve
## kimse fark etmez. "Ekledim ama çıkmıyor" diye saatler harcanır.
##
## Bu test veri yolunun ÇALIŞTIĞINI kanıtlar: JSON'daki ad ile oyunun
## döndürdüğü ad aynı olmalı ve veri tabanı hatasız yüklenmeli.
##
## Ayrıca PAKETLEME tuzağı ayrı bir yerde denetleniyor: Godot içe aktarıcısı
## olmayan dosyaları yalnız `include_filter` eşleşirse pakete koyar; sekiz
## oyunun hepsinde filtre `"*.txt"` idi, yani veri yayınlanmış derlemede
## HİÇ YOKTU. Onu `release_gate.py::denetim_icerik_verisi` yakalar.

var _f := 0
var _m: Node
var _hatalar: Array[String] = []


func _initialize() -> void:
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false

	# ── 1) VERİ TABANI YÜKLENDİ Mİ ─────────────────────────────────────────
	var db = _m.get("_icerik")
	if db == null:
		print("[icerik_verisi] HATA: veri tabanı hiç kurulmamış")
		quit(1)
		return true
	if not db.hatalar.is_empty():
		for h in db.hatalar:
			_hatalar.append("veri hatası: %s" % String(h))

	# ── 2) ÜRÜN SAYISI ─────────────────────────────────────────────────────
	var sayi: int = int(db.say("urunler"))
	if sayi < 30:
		_hatalar.append("urunler.json %d satır — en az 30 bekleniyordu" % sayi)

	# ── 3) VERİ GERÇEKTEN KULLANILIYOR MU (yedeğe düşmüyor mu) ─────────────
	# JSON'daki ilk satırın adı ile oyunun döndürdüğü ad aynı olmalı.
	var ilk = db.bul("urunler", "gida_0")
	if ilk.is_empty():
		_hatalar.append("'gida_0' kimliği bulunamadı")
	else:
		var oyun_adi: String = String(_m.call("_item_name", 0, 0))
		var veri_adi: String = tr(String(ilk.get("ad", "")))
		if oyun_adi != veri_adi:
			_hatalar.append("oyun '%s' diyor, veri '%s' diyor — YEDEK TABLOYA DÜŞMÜŞ"
				% [oyun_adi, veri_adi])

	# ── 4) KİMLİK TEKRARI YOK MU ───────────────────────────────────────────
	# `dogrula()` tekrarları hata olarak yazar; yukarıda zaten okundu.
	# Burada ayrıca zincir/kademe ikilisinin tekrarsız olduğunu doğrularız:
	# aynı hücreye iki ürün tanımlanırsa biri sessizce gölgelenir.
	var gorulen := {}
	for satir in db.veri.get("urunler", []):
		if not (satir is Dictionary):
			continue
		var k := "%d:%d" % [int(satir.get("zincir", -1)), int(satir.get("kademe", -1))]
		if gorulen.has(k):
			_hatalar.append("zincir/kademe %s iki kez tanımlı" % k)
		gorulen[k] = true

	if _hatalar.is_empty():
		print("[icerik_verisi] PASS — %d ürün JSON'dan okundu, yedeğe düşülmedi" % sayi)
		quit(0)
	else:
		for h in _hatalar:
			print("[icerik_verisi] HATA: %s" % h)
		quit(1)
	return true
