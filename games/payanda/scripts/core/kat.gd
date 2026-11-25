class_name PayandaKat
extends RefCounted
## KAT TİPLERİ — görsel ve davranış çeşitliliği.
##
## ⚠ İŞLEV ≠ KAT TİPİ. İkisini karıştırmak kapıyı geçersiz kılar.
##
##   İŞLEV  (konut · asansör · su) — ÜÇ tanedir, puan çarpanına girer ve
##          `tools/qa/denge_kule.py` tam olarak bu üçünü ölçtü.
##   TİP    (beton · ahşap · cam · çelik · bahçe · pano · çatı · depo) —
##          SEKİZ tanedir, yalnız GÖRÜNÜŞ ve DOKUNUŞ farkıdır; puana
##          girmez.
##
## Tipi işleve bağlamak (ör. "cam kat her zaman asansördür") modeli
## değiştirir ve kapının yargısını geçersiz kılar. Bağ KURULMAZ: her tip
## her işlevi taşıyabilir, oyuncu işlevi ayrıca seçer.
##
## Tipin işi tek kelimeyle: kulenin TEKRARLI görünmemesi. Altmış katlık
## bir kule tek tip blokla çizilirse ekran ölü bir yığın olur.

enum Tip { BETON, AHSAP, CAM, CELIK, BAHCE, PANO, CATI, DEPO }

const AD := ["beton", "ahsap", "cam", "celik", "bahce", "pano", "cati", "depo"]

## Çeviri anahtarı — ekranda İNGİLİZCE ya da Türkçe sabit yazı YOK.
const ANAHTAR := ["KAT_BETON", "KAT_AHSAP", "KAT_CAM", "KAT_CELIK",
				  "KAT_BAHCE", "KAT_PANO", "KAT_CATI", "KAT_DEPO"]

## Yükseklik oranı (blok genişliği birimi). Çeşitlilik SİLUETTE başlar:
## hepsi aynı yükseklikteyse kule bir tarak gibi görünür.
const YUKSEKLIK := [0.30, 0.26, 0.34, 0.28, 0.22, 0.18, 0.40, 0.32]

## Temas sertliği — his katmanı (ses tonu, titreşim süresi, toz miktarı)
## bu sayıdan türetilir. 0 = yumuşak (bahçe), 1 = sert (çelik).
const SERTLIK := [0.70, 0.35, 0.55, 1.00, 0.10, 0.25, 0.60, 0.80]

## Katın pencereleri var mı — işlev dengesi sağlandıkça YANAN şey budur.
## ⚠ Puan ekranda SAYI olarak değil IŞIK olarak okunmalı (GDD §8).
const PENCERE := [true, true, true, false, false, false, true, false]


## Tohumdan türeyen tip: aynı tohum aynı kuleyi verir (Günlük kip).
## ⚠ Ardışık iki katın tipi AYNI OLMAZ — tekrar, çeşitliliği yok eder.
static func tip_sec(rng: RandomNumberGenerator, onceki: int) -> int:
	var t := rng.randi_range(0, Tip.size() - 1)
	if t == onceki:
		t = (t + 1 + rng.randi_range(0, Tip.size() - 2)) % Tip.size()
	return t
