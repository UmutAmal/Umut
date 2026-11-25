class_name SudokuUstalik
extends RefCounted
## USTALIK VE İLERLEME — varyant × zorluk başına ne yapıldı.
##
## ═══════════════════════════════════════════════════════════════════════════
## OKUNAN HER ANAHTAR YAZILIR
## ═══════════════════════════════════════════════════════════════════════════
## Depoda ölçülmüş bir kusur sınıfı var: OKUNAN AMA HİÇ YAZILMAYAN kayıt
## anahtarı. night-hunt'ın 24 silahından 22'si bu yüzden oyuncuya hiç
## ulaşmamıştı ve bütün testler yeşildi (`tools/qa/olu_anahtar.py` bunu
## denetler). Bu dosyada her anahtar TEK yerden okunur ve TEK yerden yazılır:
## `_oku`/`_yaz`. Yeni bir ilerleme alanı eklerken ikisine de dokunmak
## zorunludur; birini atlamak derhal görünür.
##
## Anahtar düzeni (SaveBus):
##   u_<varyant>_<zorluk>_bitti    : kaç bulmaca bitirildi
##   u_<varyant>_<zorluk>_yildiz   : en iyi yıldız (0-3)
##   u_<varyant>_<zorluk>_sure     : en iyi süre (sn, 0 = yok)
##   u_<varyant>_<zorluk>_sira     : paketteki sıradaki bulmaca
##   gunluk_seri · gunluk_son · gunluk_en_iyi_seri
##   surdur_<...>                  : yarım kalan tahta

const YILDIZ_EN_COK := 3

var _sb: Node


func _init(save_bus: Node) -> void:
	_sb = save_bus


# ── TEK OKUMA / TEK YAZMA NOKTASI ────────────────────────────────────────
func _oku(anahtar: String, yedek):
	if _sb == null or not _sb.has_method("get_value"):
		return yedek
	return _sb.call("get_value", anahtar, yedek)


func _yaz(anahtar: String, deger) -> void:
	if _sb == null or not _sb.has_method("set_value"):
		return
	_sb.call("set_value", anahtar, deger)


static func _k(varyant: String, zorluk: String, alan: String) -> String:
	return "u_%s_%s_%s" % [varyant, zorluk, alan]


# ── BULMACA SONUCU ───────────────────────────────────────────────────────

## Yıldız kuralı — üçü de ÖLÇÜLEBİLİR, hiçbiri "iyi oynadın" hissi değil:
##   1 ★ bitirdi · 2 ★ ipucu kullanmadı · 3 ★ hata da yapmadı
static func yildiz(hata: int, ipucu: int) -> int:
	var y := 1
	if ipucu == 0:
		y += 1
		if hata == 0:
			y += 1
	return y


## Bitirilen bulmacayı kaydeder. Döndürür: {"yildiz": int, "rekor": bool,
## "ilk": bool} — arayüz kutlamayı buna göre ölçekler.
func bitirdi(varyant: String, zorluk: String, sure: float,
			 hata: int, ipucu: int) -> Dictionary:
	var y := yildiz(hata, ipucu)
	var bitti_n := int(_oku(_k(varyant, zorluk, "bitti"), 0))
	var eski_y := int(_oku(_k(varyant, zorluk, "yildiz"), 0))
	var eski_s := float(_oku(_k(varyant, zorluk, "sure"), 0.0))
	var ilk := bitti_n == 0
	_yaz(_k(varyant, zorluk, "bitti"), bitti_n + 1)
	if y > eski_y:
		_yaz(_k(varyant, zorluk, "yildiz"), y)
	var rekor := sure > 0.0 and (eski_s <= 0.0 or sure < eski_s)
	if rekor:
		_yaz(_k(varyant, zorluk, "sure"), sure)
	# Sıradaki bulmacaya geç — aynı tahtayı iki kez vermemek için.
	_yaz(_k(varyant, zorluk, "sira"), sira(varyant, zorluk) + 1)
	return {"yildiz": y, "rekor": rekor, "ilk": ilk}


func bitti_sayisi(varyant: String, zorluk: String) -> int:
	return int(_oku(_k(varyant, zorluk, "bitti"), 0))


func en_iyi_yildiz(varyant: String, zorluk: String) -> int:
	return int(_oku(_k(varyant, zorluk, "yildiz"), 0))


func en_iyi_sure(varyant: String, zorluk: String) -> float:
	return float(_oku(_k(varyant, zorluk, "sure"), 0.0))


func sira(varyant: String, zorluk: String) -> int:
	return int(_oku(_k(varyant, zorluk, "sira"), 0))


## Varyantın toplam ustalığı: 0.0–1.0. Salon karosundaki halka bunu gösterir.
## Payda PAKETTE OLAN zorluklar — olmayan bir zorluk yüzünden halka asla
## dolmazsa oyuncu kendini eksik sanır.
func varyant_ustaligi(varyant: String, zorluklar: Array) -> float:
	if zorluklar.is_empty():
		return 0.0
	var toplam := 0
	for z in zorluklar:
		toplam += en_iyi_yildiz(varyant, String(z))
	return float(toplam) / float(zorluklar.size() * YILDIZ_EN_COK)


# ── GÜNLÜK SERİ ──────────────────────────────────────────────────────────

## Günün Mozaiği bitirildi. Seri kuralı: dün oynanmışsa +1, bugün zaten
## oynanmışsa değişmez, aradan bir günden fazla geçmişse 1'e döner.
##
## ⚠ BİR GÜN AFFI YOK ve bu bilinçli. "Affetme" mekaniği seriyi anlamsızlaştırır
## ve oyuncuyu gelmeye değil kaçırmaya alıştırır. Bunun yerine seri kırılınca
## EN İYİ SERİ saklanır: kaybedilen şey tamamen kaybolmaz.
func gunluk_bitti(bugun: int) -> Dictionary:
	var son := int(_oku("gunluk_son", -1))
	var seri := int(_oku("gunluk_seri", 0))
	if son == bugun:
		return {"seri": seri, "yeni": false, "rekor": false}
	if son == bugun - 1:
		seri += 1
	else:
		seri = 1
	var en_iyi := int(_oku("gunluk_en_iyi_seri", 0))
	var rekor := seri > en_iyi
	if rekor:
		_yaz("gunluk_en_iyi_seri", seri)
	_yaz("gunluk_seri", seri)
	_yaz("gunluk_son", bugun)
	return {"seri": seri, "yeni": true, "rekor": rekor}


func gunluk_seri() -> int:
	return int(_oku("gunluk_seri", 0))


func gunluk_en_iyi_seri() -> int:
	return int(_oku("gunluk_en_iyi_seri", 0))


func gunluk_oynandi(bugun: int) -> bool:
	return int(_oku("gunluk_son", -1)) == bugun


## Bugünün gün numarası — Unix gününe çevirir (yerel saat).
##
## ⚠ ÖLÇÜM İÇİN SABİTLENEBİLİR OLMAK ZORUNDA (2026-11-19'da bulundu).
## Salon ekranı "GÜNÜN MOZAİĞİ — <varyant>" yazıyor ve varyant takvimle
## dönüyor. Görsel taban o yazıyı da kaydettiği için `sudoku-mozaik__main`
## referansı GÜN DEĞİŞİNCE kendiliğinden kırmızıya dönüyordu: 2026-11-12'de
## kaydedildi, 2026-11-19'da "SANDVİÇ" yazdığı için regresyon raporlandı.
## Gerçek bir gerileme değil, ZAMANA BAĞLI bir referanstı — ve böyle bir
## referans her hafta yalancı bir alarm üretir, bir süre sonra da kimse
## bakmaz olur.
##
## `QA_GUN` verildiğinde o gün numarası kullanılır. Oyun bu değişkeni
## hiçbir zaman görmez; yalnız `capture.py`/`shoot.gd` kurar.
static func bugun() -> int:
	var sabit := OS.get_environment("QA_GUN")
	if sabit != "":
		return int(sabit)
	var t := Time.get_unix_time_from_system()
	var ofs := float(Time.get_time_zone_from_system().get("bias", 0)) * 60.0
	return int(floor((t + ofs) / 86400.0))


# ── YARIM KALAN TAHTA ────────────────────────────────────────────────────

func surdur_yaz(kayit: Dictionary) -> void:
	_yaz("surdur", kayit)


func surdur_oku() -> Dictionary:
	var d = _oku("surdur", {})
	return d if d is Dictionary else {}


func surdur_temizle() -> void:
	_yaz("surdur", {})


## Kayıtta sürdürülebilir bir tahta var mı (ve bitmemiş mi).
func surdur_var() -> bool:
	var d := surdur_oku()
	return d.has("varyant") and not bool(d.get("bitti", false))
