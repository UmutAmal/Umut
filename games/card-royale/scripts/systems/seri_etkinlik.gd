extends RefCounted
## SERİ + MEYDAN OKUMA KÖPRÜSÜ — card-royale'in tek çağrı noktası.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN KÖPRÜ
## ═══════════════════════════════════════════════════════════════════════════
##
## `seri.gd` ve `etkinlik.gd` saf mantık sınıfları: kayıt nesnesini tanımazlar,
## yalnız sözlük alıp sözlük dönerler. card-royale'de zafer yolu TEK bir yerde
## (`solitaire_view.gd::_win`) ama CCG tarafında ikinci bir yol var
## (`ccg_view.gd`). İki yerde aynı üç satırı yazmak, bu depoda defalarca
## yakalanan "iki kopya er geç ayrışır" kalıbıdır. Köprü tek yerde durur.
##
## ═══════════════════════════════════════════════════════════════════════════
## "SKOR" BURADA HAMLE SAYISIDIR — VE TERS YÖNDE
## ═══════════════════════════════════════════════════════════════════════════
##
## `etkinlik.gd::ekle("skor", n)` EN BÜYÜK değeri tutar. Solitaire'de başarı
## AZ hamledir, yani hamle sayısını doğrudan vermek meydan okumayı ters
## çevirir: kötü oyun "daha iyi" sayılırdı. Bu yüzden burada ters çevrilir:
## `SKOR_TAVANI - hamle`. Tavan 500; 500 hamleden uzun bir el zaten
## kaybedilmiş sayılır ve negatif değer üretmemesi için kırpılır.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN `Save` DOĞRUDAN
## ═══════════════════════════════════════════════════════════════════════════
##
## card-royale `SaveBus` autoload'u yerine kendi `Save` tekil nesnesini
## kullanıyor (`solitaire_view.gd` de öyle). Köprü de aynı nesneyi kullanır;
## iki kayıt yolu açmak, anahtarların yarısının bir yerde yarısının diğerinde
## durması demek olurdu.

const SERI := preload("res://addons/umuty_engine/scripts/seri.gd")
const ETKINLIK := preload("res://addons/umuty_engine/scripts/etkinlik.gd")

const SKOR_TAVANI := 500


## Hamle sayısını meydan okuma puanına çevirir (ters yön, bkz. künye).
## Ayrı fonksiyon: köprünün içine gömülünce sınanması için zafer yolu
## gerekiyordu ve bu haftanın görevi `skor` türünde değilse ölçülemiyordu.
static func puan(hamle: int) -> int:
	return maxi(0, SKOR_TAVANI - maxi(hamle, 0))


## Kayıttan sözlük okur; bozuk/eksik değer boş sözlüğe düşer.
## `sozlukten()` bir String alınca çöküyordu — bozuk kayıt oyunu düşürmemeli.
static func _sozluk(kayit: Object, anahtar: String) -> Dictionary:
	var v = kayit.call("get_value", anahtar, {})
	return v if v is Dictionary else {}


## Zafer anında çağrılır. Dönen sözlük HUD'a gösterilecek mesajı taşır:
##   {"mesaj": String, "seri": int, "odul": int}
static func isle_zafer(kayit: Object, hamle: int) -> Dictionary:
	var sonuc := {"mesaj": "", "seri": 0, "odul": 0}
	if kayit == null:
		return sonuc
	var bugun := Time.get_date_string_from_system()

	# ── SERİ ─────────────────────────────────────────────────────────────
	var s = SERI.sozlukten(_sozluk(kayit, "seri"))
	var sr: Dictionary = s.isle(bugun)
	if sr["degisti"]:
		kayit.call("set_value", "seri", s.sozluk())
		sonuc["seri"] = int(sr["seri"])
		if sr["dondurma_kullanildi"]:
			sonuc["mesaj"] = "SERİ KORUNDU: %d ★" % int(sr["seri"])
		elif sr["dondurma_kazanildi"]:
			sonuc["mesaj"] = "DONDURMA KAZANDIN ★"
		elif int(sr["odul"]) > 0:
			sonuc["mesaj"] = "%d GÜNLÜK SERİ! 🎉" % int(sr["odul"])

	# ── MEYDAN OKUMA ─────────────────────────────────────────────────────
	var e = ETKINLIK.sec(ETKINLIK.hafta_anahtari(bugun))
	e.yukle(_sozluk(kayit, "etkinlik"), e.anahtar)
	e.ekle("kosu", 1)
	var puan_ := puan(hamle)
	var er: Dictionary = e.ekle("skor", puan_)
	# ── TÜRÜ NE OLURSA OLSUN İLERLEME ────────────────────────────────────
	# ÖLÇÜLDÜ: köprü yalnız `kosu` ve `skor` besliyordu. Bu haftanın görevi
	# `seri` (2026-W48 = istikrar) çıkınca hiçbir sayaç ilerlemedi ve görev
	# ulaşılamaz kaldı — oyuncu ekranında "0/3" görüp hiç ilerleyemezdi.
	# Dört türün dördü de beslenir; `ekle` yanlış türü zaten yok sayar.
	e.ekle("toplam", puan_)
	e.ekle("seri", int(sr["seri"]))
	var odul: int = e.odul_al()
	kayit.call("set_value", "etkinlik", e.sozluk())
	sonuc["odul"] = odul
	if odul > 0:
		sonuc["mesaj"] = "HAFTALIK ÖDÜL: +%d" % odul
	elif er["yeni_tamam"]:
		sonuc["mesaj"] = "HAFTANIN GÖREVİ TAMAM! ★"
	return sonuc
