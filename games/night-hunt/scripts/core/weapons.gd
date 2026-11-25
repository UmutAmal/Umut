class_name Weapons
extends RefCounted
## SİLAH TANIMLARI — saf veri, düğümsüz.
##
## HER SİLAH FARKLI BİR SORUYA CEVAP OLMALI. Referansta silahlar çoğunlukla
## "aynı şey ama daha çok hasar"dır; o tasarım seçim üretmez. Buradaki üçü
## birbirinden ÜÇ eksende ayrılır ve her biri farklı durumda doğru silahtır:
##
##   TABANCA : tek isabet, kısıtsız mermi, YÜKSEK isabet — uzuv nişanı için.
##             Bacağı vurup topallatmak istiyorsan bu.
##   POMPALI : saçma, yakın mesafede yıkıcı, geri tepme büyük — kalabalık için.
##             Uzuv nişanı imkânsız; toptan güç.
##   TÜFEK   : delici (birden çok düşmandan geçer), yavaş atış — sıralı düşman için.
##
## Bu yüzden "en iyi silah" yoktur; duruma göre doğru silah vardır.
##
## SAYILAR ÖLÇÜMLE DÜZELTİLDİ. İlk sürümde tabanca hasar 24 · saçılma 0.012 ·
## atış 260 · menzil 900 idi; yani hem hızlı, hem isabetli, HEM uzun menzilli.
## `weapon_test` etkin DPS'i üç mesafede ölçtü ve tabanca ÜÇÜNDE DE kazandı
## (74.4 sabit) — pompalı ve tüfek dekordu. Bir silahın her durumda doğru olması,
## silah seçimini karar olmaktan çıkarır; referansın hatası tam olarak budur.
## Düzeltme: tabancanın MENZİLİ kısaldı (520) ve hasarı düştü (18). Artık
##   yakın (120 px)  → pompalı
##   orta  (380 px)  → tabanca
##   uzak  (900 px)  → tüfek
## kazanıyor. Tabancanın asıl değeri DPS değil, uzuv nişanı yapabilmesi.

const YEDEK := [
	{
		"id": "tabanca", "ad": "Tabanca",
		"damage": 18.0, "pellets": 1, "spread": 0.010, "rpm": 260.0,
		"recoil": 80.0, "pierce": 0, "mag": 14, "reload": 1.0,
		"range": 520.0, "impulse": 120.0,
		"ses": "atis_tabanca",
		"not": "İğne gibi isabet, kısa menzil — uzuv nişanı için",
	},
	{
		"id": "pompali", "ad": "Pompalı",
		"damage": 15.0, "pellets": 8, "spread": 0.115, "rpm": 85.0,
		"recoil": 340.0, "pierce": 0, "mag": 6, "reload": 1.9,
		"range": 300.0, "impulse": 260.0,
		"ses": "atis_pompali",
		"not": "Saçma — çok yakında yıkıcı, ötesinde işe yaramaz",
	},
	{
		"id": "tufek", "ad": "Tüfek",
		"damage": 46.0, "pellets": 1, "spread": 0.004, "rpm": 55.0,
		"recoil": 270.0, "pierce": 2, "mag": 5, "reload": 1.8,
		"range": 1600.0, "impulse": 430.0,
		"ses": "atis_tufek",
		"not": "Delici — sıralı düşmanı tek mermiyle biçer",
	},
]


## ── KATALOG ARTIK VERİDE ───────────────────────────────────────────────────
## Üç silah kodda sabitti; 24 silah `data/content/silahlar.json` içinde ve
## üreticisi `tools/content/nh_silahlar.py`. Sabit tablo 24 satırda okunmaz
## hâle gelirdi ve her denge düzeltmesi kod değişikliği isterdi.
##
## `LIST` ARTIK `const` DEĞİL. Bu bilinçli ve dikkat ister: `systems/yetenek.gd`
## notu "Weapons.LIST bir const — üstüne yazmak tüm koşullara sızardı" diyor.
## O uyarı hâlâ geçerli; kural değişmedi, yalnız garantiyi dil değil DİSİPLİN
## veriyor: bu diziye kimse yazmaz, yetenek etkileri her kullanımda KOPYADAN
## hesaplanır (`player.gd` ve `main.gd` böyle yapıyor).
##
## Dosya yoksa kod içindeki üç silah (`YEDEK`) devreye girer: oyun veri
## eksikliğinde çalışmaya devam eder, sessizce boş bir listeyle açılmaz.
static var LIST: Array = []


static func _yukle() -> void:
	if not LIST.is_empty():
		return
	var f := FileAccess.open("res://data/content/silahlar.json", FileAccess.READ)
	if f == null:
		LIST = YEDEK.duplicate(true)
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	var liste: Array = []
	if v is Dictionary:
		liste = (v as Dictionary).get("silahlar", [])
	LIST = liste if not liste.is_empty() else YEDEK.duplicate(true)


## Katalogun tamamı. Çağıran her yer önce buradan geçmeli ki yükleme
## garantilensin — `LIST`e doğrudan dokunmak boş dizi görme riski taşır.
static func hepsi() -> Array:
	_yukle()
	return LIST


## Bu dalgada açılmış silahlar. KAP: oyuncu 24 silahla ilk dalgada
## karşılaşmaz; katalog dalga ilerledikçe genişler.
static func acik(dalga: int) -> Array:
	var o: Array = []
	for w in hepsi():
		if int((w as Dictionary).get("acilis_dalga", 1)) <= dalga:
			o.append(w)
	return o if not o.is_empty() else [hepsi()[0]]

static func by_id(id: String) -> Dictionary:
	for w in hepsi():
		if String(w["id"]) == id:
			return w
	return hepsi()[0]

## Atışlar arası saniye.
static func interval(w: Dictionary) -> float:
	return 60.0 / maxf(float(w["rpm"]), 1.0)


## ── AİLE ADI — EKRANDA GÖRÜNEN AD ──────────────────────────────────────────
##
## NEDEN VAR: katalogdaki `aile` alanı makine adıdır ("sacma", "patlayici").
## Donatım ekranı silahı ailesiyle birlikte gösterir, çünkü seçimin kuralı
## aile üzerinden işliyor (aynı aileden iki silah taşınmaz — bkz. main.gd
## varsayılan ikili notu). Oyuncu kuralı ancak aileyi GÖREBİLİYORSA anlar;
## "sacma" diye bir kelime ekrana yazılamaz.
##
## Sözlük burada duruyor çünkü aile kavramının sahibi katalog: başka bir
## dosyada tutmak, yeni bir aile eklendiğinde unutulacak ikinci bir yer olurdu.
## Değerler çeviri ANAHTARIDIR (loc.gd kaynak-dize-anahtar deseni).
const AILE_AD := {
	"nisan": "NİŞAN", "sacma": "SAÇMA", "delici": "DELİCİ", "hizli": "HIZLI",
	"agir": "AĞIR", "patlayici": "PATLAYICI", "uzun": "UZUN", "hafif": "HAFİF",
}


## Bilinmeyen aile için ham adı BÜYÜK harfle döner: katalog büyüyünce ekran
## boş kalmaz, yalnız çevrilmemiş görünür — sessiz boşluktan iyidir.
static func aile_ad(aile: String) -> String:
	return String(AILE_AD.get(aile, aile.to_upper()))


## Bir silahın atış başına toplam hasarı. Pompalıda `damage` TEK SAÇMANIN
## hasarıdır (8 saçma × 15); kartta yalnız 15 yazmak pompalıyı en zayıf silah
## gibi gösterirdi — oysa yakın mesafede en yıkıcı olanı o.
static func atis_hasari(w: Dictionary) -> float:
	return float(w.get("damage", 0.0)) * float(maxi(int(w.get("pellets", 1)), 1))
