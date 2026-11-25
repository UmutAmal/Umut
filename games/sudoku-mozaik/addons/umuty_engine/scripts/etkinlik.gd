class_name Etkinlik
extends RefCounted
## HAFTALIK MEYDAN OKUMA — deterministik, sunucusuz, saf mantık.
##
## ── NEDEN HAFTALIK ────────────────────────────────────────────────────────
## Günlük seri (bkz. `seri.gd`) oyuncuyu GERİ GETİRİR; haftalık meydan okuma
## ise geri gelen oyuncuya YENİ bir şey verir. 2026 pazarında casual
## oyunların ana ayrıştırıcısı bu: aynı içerik, değişen kural. Yeni bölüm
## üretmek haftalar alır; kural değiştirmek bir tablo satırıdır.
##
## ── NEDEN SUNUCUSUZ ───────────────────────────────────────────────────────
## Sunucu yok, hesap yok, ağ yok. Meydan okuma HAFTA NUMARASINDAN türetilir:
## aynı haftada bütün cihazlar aynı görevi görür, kimse indirme yapmaz, çevrim
## dışı çalışır. Bu, "herkes aynı" hissini bedava verir.
##
## ⚠ CİHAZ SAATİ: oyuncu saati ileri alıp gelecek haftanın görevini görebilir.
## Bu bir hile DEĞİL, çünkü ödül hafta anahtarına bağlı ve anahtar kayda
## yazılıyor: ileri alınan hafta "alındı" olarak işaretlenir, geri dönüldüğünde
## o haftanın ödülü ikinci kez verilmez. Sunucusuz bir oyunda saatle oynamayı
## tamamen engellemenin yolu yok; yapılabilecek doğru şey ödülü İDEMPOTENT
## yapmaktır.
##
## ── NEDEN HAVUZ KÜÇÜK ────────────────────────────────────────────────────
## Sekiz görev, sekiz haftada bir tekrar eder. Daha büyük havuz ilk bakışta
## daha iyi görünür ama her satır ayrıca sınanmalı ve dengelenmeli; sınanmayan
## görev, oyuncuya ulaşamayan görevdir. Havuz büyütmesi ölçümle yapılır.

## Görev türleri — her oyun yalnız kendi desteklediğini sayar.
##   kosu   : tamamlanan koşu/tur sayısı
##   skor   : tek koşuda ulaşılan skor
##   toplam : hafta boyunca biriken toplam skor
##   seri   : ulaşılan günlük seri
const TURLER := ["kosu", "skor", "toplam", "seri"]

## Havuz. `carpan` o haftanın kural değişikliğidir (1.0 = değişiklik yok).
const HAVUZ := [
	{"id": "isinma", "tur": "kosu", "hedef": 5, "odul": 120, "carpan": 1.0},
	{"id": "kivilcim", "tur": "skor", "hedef": 1500, "odul": 150, "carpan": 1.0},
	{"id": "maraton", "tur": "toplam", "hedef": 12000, "odul": 200, "carpan": 1.0},
	{"id": "istikrar", "tur": "seri", "hedef": 3, "odul": 180, "carpan": 1.0},
	{"id": "hizli", "tur": "skor", "hedef": 2500, "odul": 260, "carpan": 1.15},
	{"id": "sabit", "tur": "kosu", "hedef": 8, "odul": 220, "carpan": 0.9},
	{"id": "zirve", "tur": "toplam", "hedef": 25000, "odul": 320, "carpan": 1.0},
	{"id": "sadik", "tur": "seri", "hedef": 5, "odul": 300, "carpan": 1.0},
]

var anahtar := ""
var tur := ""
var hedef := 0
var odul := 0
var carpan := 1.0
var ilerleme := 0
var alindi := false


## ISO hafta anahtarı: "2026-W48". Takvim aritmetiği `seri.gd` ile aynı
## `days_from_civil` yöntemine dayanır; iki ayrı uygulama tutarsızlaşırsa
## seri ile meydan okuma farklı haftalara düşer.
static func gun_no(tarih: String) -> int:
	var p := tarih.split("-")
	if p.size() != 3:
		return -1
	var y := int(p[0])
	var m := int(p[1])
	var d := int(p[2])
	if m < 1 or m > 12 or d < 1 or d > 31:
		return -1
	y -= 1 if m <= 2 else 0
	var era := int(floor(float(y) / 400.0))
	var yoe := y - era * 400
	var mp := m + (-3 if m > 2 else 9)
	var doy := int((153 * mp + 2) / 5) + d - 1
	var doe := yoe * 365 + int(yoe / 4) - int(yoe / 100) + doy
	return era * 146097 + doe - 719468


## ISO 8601 hafta numarası. 1970-01-01 perşembeydi (ISO günü 4).
##
## ⚠ FORMÜL GÜN SIRASINA (day-of-year) DAYANIR, epoch gününe değil. İlk yazımda
## epoch günü kullanıldı ve altı sınama birden düştü: 2026-11-25 W48 yerine
## W47 çıkıyordu. Hata sessizdi — hafta numarası makul görünüyordu, yalnız
## yanlıştı; bu yüzden bilinen tarihlerle sınanıyor.
static func hafta_no(tarih: String) -> int:
	var g := gun_no(tarih)
	if g < 0:
		return -1
	var yil := int(tarih.substr(0, 4))
	var doy := g - gun_no("%04d-01-01" % yil) + 1
	var iso_gun := ((g + 3) % 7 + 7) % 7 + 1
	var h := int((doy - iso_gun + 10) / 7)
	# Yıl sınırı taşması: 0 → önceki yılın son haftası, 53 → geçerliyse 53.
	if h < 1:
		var onceki := gun_no("%04d-12-31" % (yil - 1))
		var o_iso := ((onceki + 3) % 7 + 7) % 7 + 1
		return 53 if o_iso == 4 else 52
	if h > 52:
		var son := gun_no("%04d-12-31" % yil)
		var son_iso := ((son + 3) % 7 + 7) % 7 + 1
		if son_iso != 4:
			return 1
	return h


static func hafta_anahtari(tarih: String) -> String:
	var h := hafta_no(tarih)
	if h < 0:
		return ""
	return "%s-W%02d" % [tarih.substr(0, 4), h]


## FNV-1a — platformdan bağımsız, `hash()` gibi sürümler arası değişmez.
static func _ozet(s: String) -> int:
	var h := 2166136261
	for i in s.length():
		h = (h ^ s.unicode_at(i)) & 0xFFFFFFFF
		h = (h * 16777619) & 0xFFFFFFFF
	return h


## Haftanın görevini üretir. Aynı anahtar her zaman aynı görevi verir.
static func sec(anahtar_: String) -> Etkinlik:
	var e = load("res://addons/umuty_engine/scripts/etkinlik.gd").new()
	e.yukle_anahtar(anahtar_)
	return e


func yukle_anahtar(anahtar_: String) -> void:
	anahtar = anahtar_
	if anahtar.is_empty():
		return
	var secili: Dictionary = HAVUZ[_ozet(anahtar) % HAVUZ.size()]
	tur = str(secili["tur"])
	hedef = int(secili["hedef"])
	odul = int(secili["odul"])
	carpan = float(secili["carpan"])
	ilerleme = 0
	alindi = false


func kimlik() -> String:
	if anahtar.is_empty():
		return ""
	return str(HAVUZ[_ozet(anahtar) % HAVUZ.size()]["id"])


## İlerleme ekler. `tur` ile uyuşmayan çağrı yok sayılır — yanlış sayacın
## görevi sessizce doldurması, görevin hiç olmamasından kötüdür.
## `skor` türünde ilerleme EN İYİ tek koşudur, birikmez.
func ekle(tur_: String, miktar: int) -> Dictionary:
	var sonuc := {"degisti": false, "tamam": tamam_mi(), "yeni_tamam": false}
	if alindi or tur_.is_empty() or miktar <= 0 or tur_ != tur:
		return sonuc
	var onceki := ilerleme
	# `skor` ve `seri` EN İYİ değeri tutar, birikmez.
	# ÖLÇÜLDÜ: `seri` birikimliydi ve aynı gün beş zafer seri görevini
	# dolduruyordu (1+1+1+1+1 ≥ 3) — oysa seri 1 gündü. Seri bir SAYAÇ değil
	# bir DURUMdur; toplanırsa görev bedavaya gelir.
	if tur == "skor" or tur == "seri":
		ilerleme = maxi(ilerleme, miktar)
	else:
		ilerleme = mini(ilerleme + miktar, hedef)
	if ilerleme != onceki:
		sonuc["degisti"] = true
		sonuc["tamam"] = tamam_mi()
		sonuc["yeni_tamam"] = sonuc["tamam"] and onceki < hedef
	return sonuc


func tamam_mi() -> bool:
	return hedef > 0 and ilerleme >= hedef


## Ödülü verir. İDEMPOTENT: ikinci çağrı 0 döner. Sunucusuz oyunda saatle
## oynama korumasının tamamı bu tek kuraldır.
func odul_al() -> int:
	if alindi or not tamam_mi():
		return 0
	alindi = true
	return odul


func sozluk() -> Dictionary:
	return {"anahtar": anahtar, "ilerleme": ilerleme, "alindi": alindi}


## Kayıttan yükler. Kayıttaki anahtar BUGÜNKÜ haftadan farklıysa ilerleme
## sıfırlanır: geçen haftanın yarısı bu haftaya taşınırsa görev bedavaya gelir.
func yukle(d: Dictionary, bugun_anahtar: String) -> void:
	yukle_anahtar(bugun_anahtar)
	if str(d.get("anahtar", "")) != anahtar:
		return
	ilerleme = clampi(int(d.get("ilerleme", 0)), 0, hedef)
	alindi = bool(d.get("alindi", false))
