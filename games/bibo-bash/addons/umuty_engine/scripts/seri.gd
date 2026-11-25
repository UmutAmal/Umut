class_name Seri
extends RefCounted
## GÜNLÜK SERİ (STREAK) — dondurma korumalı, saf mantık.
##
## ── NEDEN AYRI SINIF ──────────────────────────────────────────────────────
## Seri, oyunun geri kalanından bağımsız bir TAKVİM kuralıdır: "dün oynadın mı,
## bugün oynadın mı, arada gün kaçtı mı". Bir düğüme (autoload) gömülürse
## sınanması için sahne kurmak gerekir; burada `RefCounted` olduğu için başsız
## Godot'ta tek satırla kurulup sınanabiliyor (bkz. tests/seri_test.gd).
##
## ── NEDEN DONDURMA ────────────────────────────────────────────────────────
## Düz seri, tek gün kaçırınca sıfırlanır ve oyuncuyu TAM O NOKTADA kaybeder:
## "70 günlük seriyi bozdum, artık anlamı yok" duygusu bırakma kararının en
## sık sebebidir. Dondurma, kaçırılan TEK günü affeder; seriyi korur ama
## sınırsız değildir (en fazla 2), yoksa seri anlamını yitirir.
##
## ── TARİH NEDEN METİN ─────────────────────────────────────────────────────
## `Time.get_unix_time_from_system()` cihaz saatine bağlıdır ve saat dilimi
## değişince gün sınırı kayar (uçakta, yurt dışında seri bozulur). Burada gün
## "YYYY-MM-DD" yerel takvim günüdür; karşılaştırma tam sayı gün numarasıyla
## yapılır, böylece ay/yıl geçişi ve artık yıl ayrıca ele alınmaz.

const EN_FAZLA_DONDURMA := 2
const DONDURMA_ARALIGI := 7
const ESIKLER := [3, 7, 14, 30, 60, 100]

var gun := 0
var en_iyi := 0
var son_gun := ""
var dondurma := 0


## Howard Hinnant'ın `days_from_civil` algoritması: 1970-01-01 = 0.
## Takvim aritmetiğini elle yapmak (30/31 gün, artık yıl) hata üretir;
## bu algoritma tek geçişte doğru tam sayıyı verir.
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


## Bir günü işler ve NE OLDUĞUNU söyler. Aynı gün ikinci kez çağrılırsa
## hiçbir şey değişmez (`degisti=false`) — kayıt her açılışta yazılmaz.
func isle(bugun: String) -> Dictionary:
	var sonuc := {
		"seri": gun, "degisti": false, "kirildi": false,
		"dondurma_kullanildi": false, "dondurma_kazanildi": false,
		"odul": 0, "onceki_seri": gun,
	}
	var bugun_no := gun_no(bugun)
	if bugun_no < 0:
		return sonuc
	if bugun == son_gun:
		return sonuc
	var fark := 999
	if son_gun != "":
		var son_no := gun_no(son_gun)
		if son_no < 0:
			fark = 999
		else:
			fark = bugun_no - son_no
		# SAAT GERİ ALINMIŞ / GEÇMİŞ TARİH: seri bozulmaz, kayıt yazılmaz.
		# Cihaz saatiyle oynayarak seri korumak da burada işe yaramaz:
		# ileri tarih yazıldıysa sonraki gerçek gün "geçmiş" görünür ve
		# seri ilerlemez — kural sessizce kilitlenir, ödül vermez.
		if fark <= 0:
			return sonuc
	if son_gun == "":
		gun = 1
	elif fark == 1:
		gun += 1
	elif fark == 2 and dondurma > 0:
		dondurma -= 1
		gun += 1
		sonuc["dondurma_kullanildi"] = true
	else:
		sonuc["kirildi"] = gun > 1
		gun = 1
	son_gun = bugun
	if gun > en_iyi:
		en_iyi = gun
	if gun % DONDURMA_ARALIGI == 0 and dondurma < EN_FAZLA_DONDURMA:
		dondurma += 1
		sonuc["dondurma_kazanildi"] = true
	if ESIKLER.has(gun):
		sonuc["odul"] = gun
	sonuc["seri"] = gun
	sonuc["degisti"] = true
	return sonuc


## Bir sonraki ödül eşiği; hepsi geçildiyse 0.
func sonraki_esik() -> int:
	for e in ESIKLER:
		if gun < e:
			return e
	return 0


func sozluk() -> Dictionary:
	return {"gun": gun, "en_iyi": en_iyi, "son_gun": son_gun, "dondurma": dondurma}


static func sozlukten(d: Dictionary) -> RefCounted:
	var s = load("res://addons/umuty_engine/scripts/seri.gd").new()
	s.yukle(d)
	return s


## Kayıttan gelen sözlüğü bu nesneye uygular. `sozlukten` içinde `Seri`
## yazılamıyor: sınıf adı önbelleği (global_script_class_cache) yeni dosyada
## henüz yokken kendi adına başvurmak derlemeyi kırıyordu.
func yukle(d: Dictionary) -> void:
	gun = int(d.get("gun", 0))
	en_iyi = int(d.get("en_iyi", 0))
	son_gun = str(d.get("son_gun", ""))
	dondurma = int(d.get("dondurma", 0))
