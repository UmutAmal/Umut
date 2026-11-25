#!/usr/bin/env python3
"""BLOCK PUZZLE ÖZGÜNLÜK KAPISI — yerleştirmenin ötesinde bir karar var mı?

NEDEN VAR
─────────
Block Blast / Woody soyu **çözülmüş** bir tür: 8×8 ızgara, aynı anda üç
parça, parçalar DÖNMEZ, dolan satır/sütun temizlenir. Yüzlerce klon bu
çekirdeği paylaşıyor. Stüdyo standardı §2.3b tek eksenli bir mekaniği kapıya
sokmaz: özgünlük tema değil **kısıt**tır.

`docs/YENI_PROJELER_ARGE.md` §3'te üç aday kısıt yazıldı. Bu araç onları
kâğıt prototip olarak koşturur. **Üçü de ölebilir.**

════════════════════════════════════════════════════════════════════════
⚠ BU ARAÇ BİR KEZ YANLIŞ YARGI ÜRETTİ — 2026-11-12. OKUMADAN DEĞİŞTİRME.
════════════════════════════════════════════════════════════════════════
İlk sürüm "HİÇBİR ADAY GEÇMEDİ · mekanik ÖLDÜRÜLÜR" dedi. Yargı yanlıştı;
ölçülen model dejenereydi. Belirtiler sayılarda duruyordu:

  · üç düşünen politikanın puanı 0,3 puan içinde (355,1 · 355,4 · 355,2)
  · puan hamle bütçesiyle neredeyse DOĞRUSAL (100→355 · 150→531 · 220→785)
  · düşünen politikaların HİÇBİRİ tıkanmıyordu (0/60 oturum)

Sonda (`bp_sonda`) sebebi gösterdi: **ortalama doluluk 64 hücrede 3,9.**
Tahta hiç dolmuyordu. Sebep `RENK_ESIK = 5` ile `RENK = 3`: üç renkle
bitişik beş aynı renk sürekli oluşuyor, renk grubu temizliği tahtayı
parçalardan HIZLI boşaltıyordu. Türün bütün gerilimi paketlemededir;
paketleme baskısı yoksa hiçbir kısıt karar üretemez — kapı adayları değil
kendi modelini ölçüyordu.

Düzeltme: **renk grubu temizliği TABANDAN ÇIKARILDI.** Tür standardı zaten
yalnız satır/sütun temizliğidir; renk bir ÖZELLİKTİR (A ve C onu kullanır),
bir temizlik kuralı değil. Doğrulama: renk temizliği kapalıyken ortalama
doluluk 22/64'e çıkıyor, oturumların %100'ü TIKANARAK bitiyor ve
politikalar birbirinden %39 ayrışıyor — yani ortada gerçekten bir oyun var.

⚠ Sonucu beğenmediğim için modeli değiştirmedim; model **türün tanımlayıcı
kayıp durumundan yoksundu** ve bu, yargıdan bağımsız olarak ölçülebilir bir
kusurdur. Aynı kusur bir daha sessizce geçmesin diye kapı artık yargı
vermeden önce TABANIN DEJENERE OLMADIĞINI denetliyor (`_dejenere_mi`).

ORTAK TABAN (DÜZELTİLMİŞ)
────────────────────────
EN×EN ızgara · aynı anda `TEKLIF` parça · parçalar dönmez · dolan satır ve
sütun temizlenir · başka temizlik YOKTUR. Her parçanın bir rengi vardır ama
tabanda rengin mekanik etkisi yoktur. Oturum **tıkanana kadar** sürer;
puan = temizlenen hücre. Bu türde "ne kadar dayandın" ile "ne kadar verim"
aynı şeydir, çünkü tıkanma oyunun kayıp durumudur.

BEŞ ADAY — ÜÇÜ ARGE'DEN, İKİSİ ONLARIN ÖLÜMÜNDEN
────────────────────────────────────────────────
  A DİKİŞ     — yeni hücre, DOLU komşularının HEPSİYLE aynı renkte olmalı
  B TAŞLAŞMA  — konan blok `TAS_OMRU` hamle sonra taşlaşır; taşlı bir hattın
                temizlenmesi taşı KIRAR, kaldırmaz — taş iki temizlik ister
  C ÖRGÜ      — dolan hat ancak deseni geçerliyse temizlenir (yan yana iki
                hücre aynı renk olamaz)
  D KİLİM     — hat normal temizlenir; deseni geçerliyse ×`KILIM_CARPANI`
  E MEKİK     — dolan hat ancak İÇİNDE HER RENKTEN EN AZ BİR HÜCRE varsa
                temizlenir
  F YAMA      — parçanın dolu komşusu varsa EN AZ BİRİ aynı renk olmalı
  G TEMEL     — her `TEMEL_PERIYOT` hamlede tahta BİR SATIR yükselir;
                üstten taşan satır KAYBEDİLİR ve alta yarı dolu yeni bir
                satır girer. Zaman baskısı: geç temizleyen malzeme kaybeder
  H ÇEKİÇ     — temizlenen her hat bir çekiç verir (en çok `CEKIC_AZAMI`);
                tıkanan oyuncu çekiç harcayıp 2×2 alan siler, yani
                "tıkandım" artık oyunun sonu DEĞİL

★ POZİTİF KONTROL (`--kontrol`, aday DEĞİL): `kisa_oturum` — oturum
  tıkanınca değil SABİT `KONTROL_HAMLE` hamlede biter. Kapının ateş
  edebildiğini kanıtlamak için var ve kanıtlaması YAPISALDIR, umut değil:
  bu modelde kazanan politikayı belirleyen şey HAYATTA KALMAdır (puan
  oturum boyunca birikir); oturum sabitlenince hayatta kalma ortadan
  kalkar ve kazanan, hamle başına verimi en yüksek politika olmak
  ZORUNDADIR. Kontrol kazananı değiştiremiyorsa ölçüt bozuktur.

  ⚠ İKİNCİ KONTROL DE ELENDİ ve bu da kayda geçiyor: `delik_cezasi`
  (her hamle sonunda zor boşluk başına −2 puan) denendi, çünkü cezası
  doğrudan `sabirli` politikasının amaç fonksiyonuydu. Kazananı
  DEĞİŞTİRMEDİ (7×7 −4,5 · 8×8 +2,3 · 9×9 +2,6 puan, üçünde de `desen`).
  Sebebi öğretici: ceza BÜTÜN politikalara aynı anda uygulanıyor, bu
  yüzden sıralamayı değil yalnız mutlak puanı düşürüyor. Bir kontrolün
  "ağır" olması yetmez, SIRALAMAYI değiştirmesi gerekir.

  ⚠⚠ KARŞIT TEST DÜŞTÜ (600 oturum × 3 ızgara) VE BU HER ŞEYİ DEĞİŞTİRDİ.
  Cezası doğrudan `sabirli` politikasının amaç fonksiyonu olan kontrol
  bile ne (1)'i ne (2)'yi geçti: 7×7 −4,5 · 8×8 +2,3 · 9×9 +2,6 puan,
  üçünde de kazanan yine `desen`. Yani **kapı, bu modelde hiçbir şeye
  GEÇTİ diyemiyor** ve "hiçbir aday geçmedi" cümlesi adaylar hakkında
  bir şey SÖYLEMİYOR.

  YAPISAL SEBEP (ölçümden çıktı): bu bir HAYATTA KALMA oyunudur ve puan
  oturum boyunca birikir. En çok puanı, en iyi oynayan değil EN UZUN
  DAYANAN politika alır; `desen` (seçenek sayısını büyüt) tabanda ötekileri
  %41,6 farkla geçiyor. Hamle başına verilen bir ceza ya da ödül herkese
  aynı anda uygulandığı için bu sıralamayı DEĞİŞTİREMEZ. Sıralamayı ancak
  KAYIP KOŞULUNU değiştiren bir kısıt değiştirebilir.

  Bu yüzden kapı artık kontrol düşünce YARGI VERMİYOR (çıkış kodu 3) ve
  aday kümesine kayıp koşulunu değiştiren iki kısıt eklendi (G, H). Eski
  altı aday SİLİNMEDİ: ölçümleri raporda kalıyor.

  ⚠ İLK POZİTİF KONTROL ZAYIF ÇIKTI ve bu da bir bulgudur: "temizlik puanı
  tahtanın boşluk oranıyla çarpılsın" denendi, kazanan yine `desen` oldu.
  Sebep: `desen` zaten tahtayı boş tutar (seçenek sayısını büyütmek
  doluluğu küçültmekle aynı yöne gider). Kontrolün ayırt edebilmesi için
  hedefinin bir politikanın amaç fonksiyonuna ÖZGÜ olması gerekiyor.

⚠ B YENİDEN YAZILDI. Eski tanımı "taş hücre RENK temizliğine katılmaz"dı;
renk temizliği tabandan çıkınca bu tanım bir işlem yapmıyordu — kısıt
sessizce TABANA eşitlenmişti. Yeni tanım aynı fikri (çürüme baskısı) satır
temizliği üzerinden kurar.

⚠ ADAY KÜMESİ KOŞUDAN ÖNCE KAPATILDI. A–F birlikte, tek koşuda, aynı
politikalara ve aynı tabana karşı ölçülür. "Bu da olmadı, bir tık yumuşat"
TURU YOKTUR: geçene kadar eşik aramak, kapıyı ölçüm olmaktan çıkarıp
onay makinesine çevirir. Bir sonraki tur ancak YENİ bir fikir için açılır,
eski bir adayın yeniden ayarlanması için değil.

⚠ D, E VE F NEDEN VAR — VE NEDEN "AYARLANMIŞ A/C" DEĞİL. Düzeltilmiş modelde
A ve C **oynanamaz** çıktı, "kararsız" değil: A tabanın %1,5'i, C tam %0'ı
(hiçbir hat hiç temizlenmedi). Oynanamayan bir kural aday değil, adayın
ifadesindeki kusurdur. §2.3b bu durumda dördüncü adayı yazmayı emreder.
D, E ve F o emrin karşılığı: C'nin kilim fikrini KAPI yerine ÖDÜL (D) ve
YUMUŞAK KAPI (E) olarak kurarlar; F ise A'nın "komşu kenar rengiyle
uyuşmalı" cümlesinin ÖTEKİ okumasıdır (hepsi değil, EN AZ BİRİ). A'nın
ölçümü bunu gerektirdi: A kapının (2) ölçütünü GEÇİYOR (en iyi politikayı
`desen`den `acgozlu`ya çeviriyor, yayılım +28,7) ve yalnız oynanabilirlikte
düşüyor. Yani fikir çalışıyor, ifadesi fazla sert.

BEŞ POLİTİKA — biri KONTROL
───────────────────────────
  acgozlu  : en çok PUAN getiren hamle
  sabirli  : puan − doluluk − zor boşluk
  desen    : hamleden sonra en çok yasal seçenek bırakan
  iplik    : sabirli + yarı dolu hatların RENK ÇEŞİTLİLİĞİ
  rastgele : ★ KONTROL — yasal hamlelerden rastgele

⚠ `iplik` RENK FARKINDA OLAN TEK POLİTİKADIR ve D/E için yazıldı. Bu bir
kayırma değil, ölçümün ön koşulu: bir adayın karar ürettiğini görebilmek
için o kararı verebilen bir politika gerekir (kule kapısındaki `plan` da
böyleydi). `iplik` BÜTÜN kısıtlarda koşar; tabanda ve A/B/C'de renk terimi
hiçbir şey kazandırmadığı için `sabirli`ye yakınsar — yani kendi başına
yapay bir üstünlük üretmez.

★ `rastgele` SIFIR HİPOTEZİDİR. Düşünmeyen politika yaklaşıyorsa oyun
  düşünmeyi ödüllendirmiyordur (bkz. `denge_bb.py`, yerinde duran botun
  %96,6 puan alması).

GEÇME ÖLÇÜTÜ (§2.3c + TABANDAN KAZANÇ)
──────────────────────────────────────
Aday ancak (1) politika yayılımını TABANINKİNDEN en az `KAZANC_ESIGI` puan
yukarı taşırsa VE (2) EN İYİ POLİTİKAYI DEĞİŞTİRİRSE geçer — "iyi oynamak"
başka bir şey hâline gelmeli; yoksa aday var olan ekseni ölçeklemiştir.
Ayrıca sağlamlık: yayılım gürültünün üstünde · baskınlık <2,5× · kontrol
<%85 · tıkanma oranı tabana göre çökmemiş.

⚠ IZGARA KENARI SÜPÜRÜLÜR. Kule kapısında (`denge_kule.py`) tek bir
varsayılan sabitle verilen yargının o sabitle BİRLİKTE değiştiği ölçüldü.
Buradaki karşılığı ızgara kenarıdır: 7×7 bir oyun 9×9'dan bambaşka bir
paketleme oyunudur. Kapı üçünü de koşar, yargı ÇOĞUNLUKTAN gelir.

⚠ SINIR — DÜRÜST BEYAN: bu bir OYUNCU MODELİDİR, oyuncu değil. Araç
eğlenceyi ölçmez; eğlencenin ön koşulu olan KARAR ALANINI ölçer.

Kullanım:
    python3 tools/qa/denge_bp.py                  # 4 varyant × 4 politika
    python3 tools/qa/denge_bp.py --oturum 400
    python3 tools/qa/denge_bp.py --sadece taslasma
    python3 tools/qa/denge_bp.py --en 8           # tek kenar (teşhis)
"""
from __future__ import annotations

import argparse
import math
import random
import statistics
import sys

EN = 8                      # ızgara kenarı — koşu sırasında süpürme yazar
EN_SUPURME = (7, 8, 9)
DESEN_ADAY = 14             # `desen` politikasının ileri baktığı aday sayısı
## Oturum tıkanana kadar sürer. Bu sınır bir TASARIM PARAMETRESİ DEĞİL,
## sonsuz döngü koruyucusudur: sınıra dayanan bir taban DEJENERE sayılır ve
## kapı yargı vermez.
GUVENLIK_SINIRI = 1500
## Adayın TABANDAN kazanması gereken en az yayılım farkı (puan).
KAZANC_ESIGI = 8.0
RENK = 3                    # renk sayısı — tabanda yalnız GÖRSEL, A/C/D/E kullanır
TEKLIF = 3                  # aynı anda teklif edilen parça
TAS_OMRU = 6                # B: kaç hamle sonra taşlaşır
KILIM_CARPANI = 3.0         # D: desenli hattın puan çarpanı
TEMEL_PERIYOT = 9           # G: kaç hamlede bir tahta bir satır yükselir
CEKIC_AZAMI = 3             # H: aynı anda taşınabilen en çok çekiç
KONTROL_HAMLE = 35          # ★ eski kontrol: oturumun sabit uzunluğu

## ── ÖLÇÜT (3): GÖREN ile KÖR ─────────────────────────────────────────────
## ⚠ BU ÖLÇÜT, (2)'NİN YERİNE 2026-11-19'DA YAZILDI. (2) "aday EN İYİ
## POLİTİKAYI değiştirsin" diyordu ve bu modelde YAPISAL OLARAK imkânsızdı:
## `desen` ötekileri %41,6 geçiyor, hamle başına verilen her ceza/ödül
## bütün politikalara aynı anda uygulanıyor, yani sıralama değil yalnız
## mutlak puan değişiyordu. Kapı o yüzden hiçbir şeye GEÇTİ diyemiyor ve
## verdiği ret adaylar hakkında bir şey söylemiyordu (kayıt: §"KAPI YARGI
## VEREMEDİ").
##
## Yeni soru şu: ADAYIN KURALINI GÖREN bir oyuncu, GÖRMEYENDEN daha iyi
## oynuyor mu? İki politika aynı gövdedir (`desen`); tek fark, geleceği
## tartarken birinin adayın kuralını hesaba katması, ötekinin taban
## kurallarıyla hesaplamasıdır. İkisi de YALNIZ gerçekten yasal hamleler
## arasından seçer (oyuncu yasadışı hamle yapamaz) ve ikisinin de sonucu
## GERÇEK kurallarla puanlanır.
##
##   gören ≫ kör  →  kural oyuncunun önündeki KARARI DEĞİŞTİRİYOR
##   gören ≈ kör  →  kural dekordur; oyuncunun düşünmesine gerek yok
##
## Bu ölçüt `desen` baskınlığından etkilenmez, çünkü karşılaştırılan iki
## politika AYNI gövdedir — baskınlık ikisinde de eşit.
OLCUT3_ESIGI = 6.0          # gören, körü en az bu kadar % geçmeli
## Normalleştirilmiş gövdede "seçenek açık tut" teriminin ağırlığı.
## 1,0 = temizlikle eşit. Ham gövdedeki 1,2/0,08 oranı tipik değerlerde
## (temiz 0-16 · kalan 50-150) kabaca eşit ağırlığa denk geliyordu.
AGIRLIK_SECENEK = 0.6
OLCUT3_NEGATIF = 1.5        # negatif kontrolde fark bunu AŞMAMALI (%)
## ⚠ YÜZDE, PAYDA SIFIRA YAKINKEN ANLAMSIZDIR. C · ÖRGÜ'de kör politika
## 0,0 puan alıyor (hat hiç temizlenmiyor) ve gören 0,1 alınca kapı
## "+%9.333.333.333" basıyordu. Sayı yanlış değil, SORU yanlış: oynanamayan
## bir kuralda "gören daha mı iyi" diye sormanın anlamı yok. Bu eşiğin
## altında kapı oranı hiç hesaplamıyor, "oynanamaz" diyor.
## ⚠ MUTLAK EŞİK YETMEDİ VE BİR ADAYI YANLIŞLIKLA GEÇİRDİ.
## İlk yazımda `ASGARI_OYNANABILIR = 2.0` mutlak bir puan eşiğiydi.
## L · ÇÖZGÜ ölçüldü: gören 8,4 · kör 0,0 — yani oyun pratikte YOK
## (taban 183,2, oranı %4,6). Mutlak eşiği geçtiği için kapı oranı
## hesapladı, 8,4/0,0 bölmesi astronomik bir yüzde verdi ve aday
## "GEÇTİ" damgası aldı. Oynanamayan bir kurala geçti demek, kapının
## bir kez "mekanik ÖLDÜRÜLÜR" dediği hatanın ters yönlüsüdür.
##
## Eşik artık TABANA GÖRE: adayın gören puanı tabanın bu oranının
## altındaysa ortada oyun yoktur ve "kuralı görmek kazandırıyor mu"
## sorusu sorulamaz.
ORAN_OYNANABILIR = 0.10     # adayın puanı tabanın en az %10'u olmalı
ASGARI_OYNANABILIR = 2.0    # ek mutlak taban (taban kendisi çökerse)

## ★ POZİTİF KONTROL — "KÖŞE". Dolu bir SÜTUN ancak kenar sütunlardan
## biriyse (0 ya da EN−1) temizlenir; satırlar her zaman temizlenir.
##
## ⚠ ÜÇ KEZ YAZILDI; ilk ikisi DÜŞTÜ ve ikisi de ölçütün sınırını
## öğretti. Künye aşağıda — silinmedi, çünkü nasıl yanlış olduğunu
## bilmeyen aynı yanlışı tekrar yazar.
##
## ⚠ BU KONTROL İKİ KEZ YAZILDI. İlki renk tabanlıydı (temizlenen hattaki
## altın renk hücre başına puan katlanır) ve ÜÇ SÜPÜRME NOKTASININ ÜÇÜNDE
## DE zayıf çıktı (+%1,0 · +%1,8 · +%2,5). Sebep ölçüldü: parçaların
## RENGİ oyuncuya rastgele dağıtılıyor, yani "hattı altın yapmak" tek
## hamlede büyük ölçüde oyuncunun ELİNDE DEĞİL. Zayıf bir karar, zayıf
## bir pozitif kontrol demektir — ve ateş edemeyen kontrol kapıyı yine
## yargı veremez hâle getirir.
##
## İkincisi KONUMA bağlı ÇARPAN idi (en alt satır ×6) ve O DA DÜŞTÜ
## (+%6,0 · −%2,6 · +%0,3). Sebep daha derin ve ölçütün SINIRINI gösteriyor:
## bir ödülü KOVALAMAK çok hamleli bir plandır, oysa iki politika da TEK
## ADIM ileri bakıyor. Tek adımda "şu hattı altın yapayım" diye bir seçenek
## nadiren vardır; çoğu hamle hiçbir şey temizlemez.
##
## ⚠ BURADAN ÇIKAN KURAL: bu ölçüt yalnız DEĞERİ TEK HAMLEDE GERÇEKLEŞEN
## kuralları görebilir. E · MEKİK'in +%67..87 vermesinin sebebi tam olarak
## budur — MEKİK bir hattın TEMİZLENİP TEMİZLENMEYECEĞİNİ değiştiriyor,
## yani her değerlendirmede anında görünüyor.
##
## Üçüncüsü bu yüzden MEKİK'le AYNI YAPIDA kuruldu: temizliğin OLUP
## OLMAYACAĞINI değiştiren bir kapı. "★ KÖŞE" — dolu bir SÜTUN ancak
## kenar sütunlardan biriyse temizlenir; satırlar her zaman temizlenir.
## Kuralı gören oyuncu iç sütunları kovalamaz, görmeyen kovalar ve
## tahtasını boşuna doldurur. Karar tek hamlede görünür ve oyuncunun
## elindedir.
KONTROL_POZITIF = "kose"

## ── DOKUZUNCU–ON BİRİNCİ ADAYLAR (2026-11-19) ────────────────────────────
## ⚠ BUNLAR YENİ ÖLÇÜTE GÖRE TASARLANDI. Önceki sekizi, kapının YALNIZ
## TEK HAMLEDE GERÇEKLEŞEN kuralları görebildiği bilinmeden yazılmıştı;
## üçü (G, H) bu yüzden hiç ölçülemedi, üçü (D, F) çarpanı herkese aynı
## anda uyguladığı için sıralamayı değiştiremedi. Bu üçü kasten
## HETEROJEN: çarpan hattan hatta DEĞİŞİYOR, yani "hangi hattı
## tamamlayayım" sorusunun cevabı kurala bağlı.
DAMAR_KATKI = 0.35          # I · DAMAR: en uzun aynı-renk dizi başına
TORTU_YAS = 5               # J · TORTU: bu kadar hamle duran hücre "yaşlı"
TORTU_KATKI = 0.5           # J · TORTU: yaşlı hücre başına
HASIR_UYAN = 0.30           # K · HASIR: hattın yönüne uyan renk başına
HASIR_YARIM = 0.15          # K · HASIR: her iki yönde yarım ödeyen renk

## ── L · ÇÖZGÜ ve M · TEL ─────────────────────────────────────────────────
## ⚠ BU İKİSİ E3'LE AYNI YAPIDA: temizliğin OLUP OLMAYACAĞINI değiştiriyorlar.
## Ölçüm gösterdi ki bu kapının görebildiği TEK yapı bu (çarpan ekleyen beş
## adayın beşi de gürültüde kaldı). İkisinin E3'ten farkı, taşıyıcının RENK
## değil PARÇA BİÇİMİ olması — yani renk körlüğünde ek bir yük yok.
##
## L · ÇÖZGÜ: her hücre onu koyan parçanın DOKUSUNU taşır (sınır kutusu
##   enliyse YATAY, boyluysa DİKEY, kareyse DÜĞÜM). Dolu bir hat ancak
##   içinde en az bir YATAY VE en az bir DİKEY hücre varsa temizlenir.
## M · TEL: her hücre parçanın KALINLIĞINI taşır (≤3 hücre = TEL, ≥4 = KABA).
##   Dolu bir hat ancak içinde en az bir TEL hücre varsa temizlenir.
DOKU_DUGUM = 0
DOKU_YATAY = 1
DOKU_DIKEY = 2
TEL_SINIR = 3               # bu kadar ve altı hücreli parça TEL bırakır

## ── E · MEKİK'İN YUMUŞAK HÂLİ ────────────────────────────────────────────
## ⚠ MEKİK ÖLÇÜMDE TEK AÇIK ARA FARKLA ÖNDE (+%42..87, üç ızgarada da
## gürültüsüz) ama MUTLAK PUANI TABANIN ÜÇTE BİRİ (70 · taban 183). Yani
## kuralı öğrenmek çok kazandırıyor, öğrenmeden oynamak çok cezalandırıyor
## — ikincisi bir oyun için fazla sert. Sorun FİKİRDE değil AYARDA:
## 8 hücrelik bir hatta ÜÇ rengin üçünü birden bulundurmak zor.
## `mekik2` aynı kuralın eşiği düşürülmüş hâli: hat EN AZ İKİ farklı renk
## istesin. Karar ekseni (hangi rengi nereye) duruyor, ceza hafifliyor.
MEKIK_ESIK = {"mekik": 0, "mekik2": 2, "mekik_secim": 0}   # 0 = RENK (hepsi)

## ── E3 · MEKİK + RENK SEÇİMİ ─────────────────────────────────────────────
## ⚠ E2 (eşiği 2'ye indirmek) ÖLÇÜLDÜ VE DÜŞTÜ: puan tabana yaklaştı
## (165 · taban 183) ama kazanç −%1,5'e indi. Yani kısıtın SERTLİĞİ
## kararın kendisiydi; yumuşatmak kuralı dekora çeviriyor.
##
## E3 başka bir yerden çekiyor: kuralı değil, OYUNCUNUN ELİNİ büyütüyor.
## Tabanda üç teklifin rengi bağımsız rastgele; oyuncu çoğu turda
## ihtiyacı olan rengi HİÇ görmüyor ve ceza beceriye değil ŞANSA
## bağlanıyor. E3'te üç teklif her zaman ÜÇ FARKLI renk taşır (RENK=3,
## TEKLIF=3 — tam bir permütasyon). Kural aynı sertlikte kalıyor ama
## "hangi rengi nereye" artık her turda GERÇEK bir seçim.
MEKIK_SECIM = "mekik_secim"

## ★ NEGATİF KONTROL — "TABAN"ın kendisi. Tabanda adaya ait hiçbir kural
## yok; `kor` bayrağı hiçbir dalı değiştirmiyor, dolayısıyla gören ile kör
## AYNI oyunu oynamalı ve fark ~0 çıkmalı. Sıfırdan uzak bir fark, ölçtüğümüz
## şeyin kural değil GÜRÜLTÜ olduğunu söyler.
BOS = -1
TAS = -2                    # B: taşlaşmış hücre
CATLAK = -3                 # B: bir kez temizlenmiş taş — ikinci temizlikte gider

## ── TABANIN DEJENERE SAYILDIĞI EŞİKLER ──────────────────────────────────
## İkisi birden sağlanmazsa kapı YARGI VERMEZ. 2026-11-12'de ölçülen
## dejenere model bu iki eşiğin ikisini de patlatıyordu (doluluk %6,
## tıkanma %0).
ASGARI_DOLULUK = 0.18       # ortalama doluluk / hücre sayısı
ASGARI_TIKANMA = 0.80       # tıkanarak biten oturum oranı

# ── PARÇA KÜMESİ ───────────────────────────────────────────────────────────
# Tür standardı: Block Blast ailesi parçaları DÖNDÜRMEZ, bu yüzden her dönme
# ayrı bir parça olarak listelenir. Küme, yayınlanmış oyunlardaki dağılımı
# taklit eder: tekli ve ikili çok, 3×3 az.
PARCALAR: list[tuple[tuple[int, int], ...]] = [
    ((0, 0),),                                              # tekli
    ((0, 0), (0, 1)), ((0, 0), (1, 0)),                     # ikili
    ((0, 0), (0, 1), (0, 2)), ((0, 0), (1, 0), (2, 0)),     # üçlü
    ((0, 0), (0, 1), (0, 2), (0, 3)),                       # dörtlü
    ((0, 0), (1, 0), (2, 0), (3, 0)),
    ((0, 0), (0, 1), (1, 0), (1, 1)),                       # kare
    ((0, 0), (1, 0), (1, 1)), ((0, 1), (1, 0), (1, 1)),     # küçük L
    ((0, 0), (0, 1), (1, 0)), ((0, 0), (0, 1), (1, 1)),
    ((0, 0), (1, 0), (2, 0), (2, 1)),                       # L
    ((0, 1), (1, 1), (2, 0), (2, 1)),
    ((0, 0), (0, 1), (0, 2), (1, 1)),                       # T
    ((0, 1), (1, 0), (1, 1), (1, 2)),
    ((0, 0), (0, 1), (1, 1), (1, 2)),                       # S/Z
    ((0, 1), (0, 2), (1, 0), (1, 1)),
    ((0, 0), (0, 1), (0, 2), (1, 0), (1, 1), (1, 2),        # 3×3
     (2, 0), (2, 1), (2, 2)),
]

## ── YERLEŞİM ÖNBELLEĞİ: BİT MASKESİ ──────────────────────────────────────
## İlk yazım her yasallık denetiminde parçanın hücrelerini yeniden
## hesaplıyordu ve `desen` politikası her aday hamle için TÜM hamle
## listesini yeniden kuruyordu. Ölçüldü: 10 oturum iki dakikada bitmedi,
## yani 1200 oturumluk dürüst bir örneklem imkânsızdı.
##
## 9×9 tahta 81 bitlik bir tamsayıya sığar (Python tamsayısı sınırsız):
## yasallık `maske & dolu == 0`, tek komut. Yerleşimler (parça, satır,
## sütun) → (maske, hücreler) olarak BİR KEZ hesaplanıp saklanıyor.
##
## ⚠ TABLOLAR IZGARA KENARINA BAĞLIDIR. Kenar süpürüldüğü için modül
## yüklenirken bir kez değil, her süpürme noktasında yeniden kuruluyor.
YERLESIM: list[list[tuple[int, tuple[int, ...]]]] = []
KOMSU: list[tuple[int, ...]] = []
KOMSU_MASKE: list[int] = []
SATIRLAR: list[tuple[int, ...]] = []
SUTUNLAR: list[tuple[int, ...]] = []


def tablolari_kur(en: int) -> None:
    """Izgara kenarına bağlı bütün önbellekleri yeniden kurar."""
    global EN, YERLESIM, KOMSU, KOMSU_MASKE, SATIRLAR, SUTUNLAR
    EN = en
    YERLESIM = []
    for p in PARCALAR:
        liste = []
        for s0 in range(en):
            for t0 in range(en):
                if any(s0 + ds >= en or t0 + dt >= en for ds, dt in p):
                    continue
                hc = tuple((s0 + ds) * en + (t0 + dt) for ds, dt in p)
                m = 0
                for h in hc:
                    m |= 1 << h
                liste.append((m, hc))
        YERLESIM.append(liste)

    KOMSU = []
    for i in range(en * en):
        s, t = divmod(i, en)
        k = []
        if s > 0:
            k.append(i - en)
        if s < en - 1:
            k.append(i + en)
        if t > 0:
            k.append(i - 1)
        if t < en - 1:
            k.append(i + 1)
        KOMSU.append(tuple(k))

    ## Hücrenin komşularının bit maskesi — kenar hücrelerinde eksik komşu
    ## "dolu" sayılır, çünkü kenara yaslanmış boşluk da doldurulması zor
    ## boşluktur. `_delik_say_maske` bununla tek `&` işlemine iner.
    KOMSU_MASKE = []
    for i in range(en * en):
        m = 0
        for k2 in KOMSU[i]:
            m |= 1 << k2
        KOMSU_MASKE.append(m)

    SATIRLAR = [tuple(s * en + t for t in range(en)) for s in range(en)]
    SUTUNLAR = [tuple(s * en + t for s in range(en)) for t in range(en)]


tablolari_kur(EN)


class Oyun:
    """Ortak taban + seçilen kısıt. Tahta düz liste: hücre → renk ya da BOS."""

    def __init__(self, kisit: str, rng: random.Random):
        self.kisit = kisit
        self.rng = rng
        self.tahta = [BOS] * (EN * EN)
        self.dolu = 0                       # doluluk maskesi
        self.yas = [0] * (EN * EN)          # B için
        self.doku = [0] * (EN * EN)         # L · ÇÖZGÜ / M · TEL için
        self.cekic = 0                      # H için
        self.cekic_kullanildi = 0
        self.tasti = False                  # G için: üst satır taştı
        self.hamle = 0
        self.temizlenen = 0
        self.teklif: list = []
        self.renkler: list[int] = []
        self._yenile()

    @staticmethod
    def _parca_doku(pi: int) -> int:
        """L · ÇÖZGÜ: parçanın sınır kutusundan doku."""
        hc = PARCALAR[pi]
        boy = max(a for a, b in hc) - min(a for a, b in hc) + 1
        en_ = max(b for a, b in hc) - min(b for a, b in hc) + 1
        if en_ > boy:
            return DOKU_YATAY
        if boy > en_:
            return DOKU_DIKEY
        return DOKU_DUGUM

    @staticmethod
    def _parca_tel(pi: int) -> int:
        """M · TEL: küçük parça TEL, büyük parça KABA bırakır."""
        return 1 if len(PARCALAR[pi]) <= TEL_SINIR else 0

    # ── TEKLİF ────────────────────────────────────────────────────────────
    def _yenile(self) -> None:
        self.teklif = [self.rng.randrange(len(PARCALAR)) for _ in range(TEKLIF)]
        if self.kisit == MEKIK_SECIM:
            # E3 — üç teklif ÜÇ FARKLI renk. Künyesi dosya başında:
            # cezayı şanstan alıp beceriye vermek için.
            #
            # ⚠ SESSİZCE TABANA DÜŞMEK YASAK. İlk yazımda koşul
            # `kisit == MEKIK_SECIM and TEKLIF == RENK` idi; biri TEKLIF ya
            # da RENK sabitini değiştirseydi E3 sessizce E'ye dönüşür,
            # ölçüm "renk seçimi işe yaramıyor" derdi ve sebebi kimse
            # bulamazdı. Deponun en pahalı kusur sınıfı tam bu
            # (`umuty-sessiz-yol-kusurlari`). Artık gürültülü patlıyor.
            if TEKLIF != RENK:
                raise AssertionError(
                    "E3 permütasyon istiyor ama TEKLIF=%d, RENK=%d. "
                    "Eşit olmadan bu aday ÖLÇÜLEMEZ." % (TEKLIF, RENK))
            self.renkler = list(range(RENK))
            self.rng.shuffle(self.renkler)
        else:
            self.renkler = [self.rng.randrange(RENK) for _ in range(TEKLIF)]

    # ── YASALLIK ──────────────────────────────────────────────────────────
    def hamleler(self, kor: bool = False):
        """(teklif indeksi, maske, hücreler) — bütün yasal hamleler.

        ⚠ `kor=True` KURALI YOK SAYAR, OYUNU DEĞİŞTİRMEZ. Yalnız politika
        İLERİ BAKARKEN kullanır: "bu kısıtı hiç bilmeyen bir oyuncu kaç
        seçenek görürdü?" Gerçek oyun her zaman `kor=False` ile yürür;
        kör politika da yalnız GERÇEKTEN yasal hamleler arasından seçer
        (bir oyuncu yasadışı hamle yapamaz), ama geleceği taban
        kurallarına göre tartar.
        """
        out = []
        dolu = self.dolu
        tahta = self.tahta
        dikis = self.kisit == "dikis" and not kor
        yama = self.kisit == "yama" and not kor
        for i, pi in enumerate(self.teklif):
            if pi is None:
                continue
            renk = self.renkler[i]
            for m, hc in YERLESIM[pi]:
                if m & dolu:
                    continue
                if dikis:
                    # ⚠ A'NIN TEK KURALI: yeni hücre, DOLU komşularının
                    # HEPSİYLE aynı renkte olmalı. Boş komşu kısıt getirmez —
                    # getirseydi ilk hamle bile imkânsız olurdu. Taş/çatlak
                    # hücre de kısıt getirmez: rengini kaybetmiştir.
                    uyar = True
                    for h in hc:
                        for k in KOMSU[h]:
                            if (1 << k) & m:
                                continue
                            v = tahta[k]
                            if v >= 0 and v != renk:
                                uyar = False
                                break
                        if not uyar:
                            break
                    if not uyar:
                        continue
                elif yama:
                    # ⚠ F'NİN TEK KURALI: parçanın DOLU komşusu varsa, EN AZ
                    # BİRİ aynı renk olmalı. Hiç dolu komşusu yoksa serbest.
                    dolu_komsu = False
                    eslesen = False
                    for h in hc:
                        for k in KOMSU[h]:
                            if (1 << k) & m:
                                continue
                            v = tahta[k]
                            if v >= 0:
                                dolu_komsu = True
                                if v == renk:
                                    eslesen = True
                                    break
                        if eslesen:
                            break
                    if dolu_komsu and not eslesen:
                        continue
                out.append((i, m, hc))
        return out

    # ── TEMİZLİK ──────────────────────────────────────────────────────────
    ## ⚠ TEK TEMİZLİK KURALI: DOLAN SATIR/SÜTUN. Renk grubu temizliği
    ## 2026-11-12'de ÇIKARILDI; dosya başındaki künyeye bak.
    def _hatlar(self, tahta, kor: bool = False) -> list:
        """Temizlenecek hatlar — (hücreler, puan çarpanı).

        Tabanda kural tek: hat dolu. Kısıtlar bunu ya KAPIYLA daraltır
        (C · ÖRGÜ, E · MEKİK) ya da ÖDÜLLE genişletir (D · KİLİM).
        """
        orgu = self.kisit == "orgu" and not kor
        mekik = self.kisit in MEKIK_ESIK and not kor
        kilim = self.kisit == "kilim" and not kor
        kose = self.kisit == KONTROL_POZITIF and not kor
        damar = self.kisit == "damar" and not kor
        tortu = self.kisit == "tortu" and not kor
        hasir = self.kisit == "hasir" and not kor
        cozgu = self.kisit == "cozgu" and not kor
        tel = self.kisit == "tel" and not kor
        out = []
        for hat in SATIRLAR + SUTUNLAR:
            dolu_mu = True
            for h in hat:
                if tahta[h] == BOS:
                    dolu_mu = False
                    break
            if not dolu_mu:
                continue
            if kose and hat[1] - hat[0] == EN and hat[0] not in (0, EN - 1):
                # ★ POZİTİF KONTROL — iç sütun temizlenmez. (Sütun
                # hatlarının hücreleri EN aralıklı; satırlarınki bitişik.)
                continue
            if orgu and not self._desen_gecerli(tahta, hat):
                continue
            if mekik and not self._renk_tam(tahta, hat,
                                            MEKIK_ESIK.get(self.kisit, 0)):
                continue
            if cozgu:
                y = d_ = False
                for h in hat:
                    v = self.doku[h]
                    if v == DOKU_YATAY:
                        y = True
                    elif v == DOKU_DIKEY:
                        d_ = True
                if not (y and d_):
                    continue
            if tel:
                if not any(self.doku[h] == 1 for h in hat):
                    continue
            carpan = 1.0
            if kilim and self._desen_gecerli(tahta, hat):
                carpan = KILIM_CARPANI
            if damar:
                # I · DAMAR — hattaki EN UZUN kesintisiz aynı-renk dizi.
                # ⚠ D · KİLİM'den farkı: KİLİM'in çarpanı ya tetikleniyor
                # ya tetiklenmiyordu (ikili) ve pratikte hiç tetiklenmedi
                # (+0,1). DAMAR SÜREKLİ: her hat bir değer alıyor ve
                # hatlar BİRBİRİNDEN farklı — "hangi hattı bitireyim"
                # sorusunun cevabı kurala bağlı hâle geliyor.
                uz = 1
                simdi = 1
                for a_, b_ in zip(hat, hat[1:]):
                    va, vb = tahta[a_], tahta[b_]
                    if va >= 0 and va == vb:
                        simdi += 1
                        if simdi > uz:
                            uz = simdi
                    else:
                        simdi = 1
                carpan = 1.0 + DAMAR_KATKI * float(uz - 1)
            if tortu:
                # J · TORTU — hatta kaç hücre YAŞLANMIŞ.
                # ⚠ Yeni konan hücrenin yaşı 0; yani "hemen temizle" ile
                # "bırak olgunlaşsın" arasında bir ZAMAN kararı doğuyor.
                yasli = sum(1 for h_ in hat
                            if tahta[h_] >= 0 and self.yas[h_] >= TORTU_YAS)
                carpan = 1.0 + TORTU_KATKI * float(yasli)
            if hasir:
                # K · HASIR — her rengin bir DOKUMA YÖNÜ var.
                # renk 0 satırda, renk 1 sütunda öder; renk 2 ikisinde de
                # yarım. Türde satır ile sütun hep simetriktir; bu kural
                # simetriyi kırıyor.
                satir_mi = len(hat) > 1 and (hat[1] - hat[0] == 1)
                uyan_renk = 0 if satir_mi else 1
                uyan = 0
                yarim = 0
                for h_ in hat:
                    v = tahta[h_]
                    if v == uyan_renk:
                        uyan += 1
                    elif v == 2:
                        yarim += 1
                carpan = (1.0 + HASIR_UYAN * float(uyan)
                          + HASIR_YARIM * float(yarim))
            out.append((hat, carpan))
        return out

    @staticmethod
    def _desen_gecerli(tahta, hat) -> bool:
        """C/D: yan yana iki hücre aynı renk olamaz. Taş/çatlak deseni bozmaz."""
        for a, b in zip(hat, hat[1:]):
            va, vb = tahta[a], tahta[b]
            if va < 0 or vb < 0:
                continue
            if va == vb:
                return False
        return True

    @staticmethod
    def _renk_tam(tahta, hat, esik: int = 0) -> bool:
        """E: hatta her renkten en az bir hücre bulunmalı — 'kilim her ipliği
        ister'. C'nin SERT kapısının yumuşak hâli: 8 hücrede 3 rengin hepsini
        bulundurmak ulaşılabilir, 'yan yana ikisi aynı olamaz' değildi."""
        gorulen = set()
        for h in hat:
            v = tahta[h]
            if v >= 0:
                gorulen.add(v)
        return len(gorulen) >= (esik if esik > 0 else RENK)

    def _dene(self, hc, renk, kor: bool = False):
        """Hamleyi SANAL uygula; (yeni tahta, PUAN, yeni doluluk).

        ⚠ PUAN ≠ TEMİZLENEN HÜCRE. D · KİLİM bir hattı üç katına sayar;
        puan hücre sayısıyla ölçülseydi D'nin tek kuralı puanda GÖRÜNMEZDİ
        ve politikalar onu kovalayamazdı — aday ölçülemeden ölürdü. Formül
        bütün kısıtlarda aynı: Σ hat uzunluğu × çarpan (çarpan yalnız D'de
        1'den büyük). Kesişen satır ve sütun ayrı ayrı sayılır; tür
        standardı da böyle (kombo).
        """
        t = list(self.tahta)
        dolu = self.dolu
        for h in hc:
            t[h] = renk
            dolu |= 1 << h
        puan = 0.0
        tasli = self.kisit == "taslasma" and not kor
        while True:
            hatlar = self._hatlar(t, kor)
            if not hatlar:
                break
            gider = set()
            kirilan = set()
            kazanc = 0.0
            for hat, carpan in hatlar:
                hat_gider = []
                for h in hat:
                    if tasli and t[h] == TAS:
                        # ⚠ B'NİN TEK KURALI: taş hücre bir temizlikle
                        # GİTMEZ, çatlar. İkinci temizlik onu kaldırır.
                        kirilan.add(h)
                    else:
                        hat_gider.append(h)
                gider.update(hat_gider)
                kazanc += len(hat_gider) * carpan
            gider -= kirilan
            if not gider:
                # Yalnız çatlama olduysa hat hâlâ dolu; döngü sonsuza gitmesin.
                for h in kirilan:
                    t[h] = CATLAK
                break
            for h in kirilan:
                t[h] = CATLAK
            for h in gider:
                t[h] = BOS
                dolu &= ~(1 << h)
                # ⚠ Boşalan hücre dokusunu KAYBETMELİ. Kalsaydı boş bir
                # hücre hâlâ "yatay" sayılır ve hat kapısı kendiliğinden
                # açılırdı — kural sessizce etkisizleşirdi.
                if self.kisit in ("cozgu", "tel"):
                    self.doku[h] = 0
            puan += kazanc
        return t, puan, dolu

    # ── G · TEMEL: tahtayı bir satır yukarı it ────────────────────────────
    def _yukselt(self) -> None:
        """Alta yeni bir yarı dolu satır girer, her şey bir satır yukarı
        kayar. En üst satırda dolu hücre varsa oyun BİTER.

        ⚠ BU, KAYIP KOŞULUNU DEĞİŞTİREN TEK ADAYLARDAN BİRİDİR. Öteki
        altı aday yalnız puanı ya da yasallığı değiştiriyordu; ölçüm
        gösterdi ki bu modelde sıralamayı yalnız kayıp koşulu değiştirir.
        """
        # ⚠ İLK YAZIMDA "EN ÜST SATIR DOLUYSA OYUN BİTER" DENMİŞTİ VE BU
        # BİR KURAL DEĞİL, BİR HATAYDI. Tetris'te parçalar yukarıdan düşer,
        # bu yüzden üst satır bir ölüm çizgisidir. Block puzzle'da oyuncu
        # parçayı İSTEDİĞİ yere koyar; üst satırı kullanmak normal ve
        # doğru oyundur. Sonuç ölçüldü: oyun birkaç hamlede bitiyordu
        # (puan 16, tabanda 176) — yani aday oynanamaz bir kural
        # yüzünden düşüyordu, fikri yüzünden değil.
        #
        # Doğru kural: yükselirken en üstteki satır TAŞAR ve KAYBEDİLİR.
        # Baskı buradan gelir — geç temizleyen oyuncu malzeme kaybeder —
        # ve kayıp koşulu yine "tıkanmak"tır.
        yeni = [BOS] * (EN * EN)
        for s in range(1, EN):
            for t in range(EN):
                yeni[(s - 1) * EN + t] = self.tahta[s * EN + t]
        # Yeni alt satır: delikli, yoksa anında temizlenir ve baskı olmaz.
        for t in range(EN):
            if self.rng.random() < 0.62:
                yeni[(EN - 1) * EN + t] = self.rng.randrange(RENK)
        self.tahta = yeni
        self.dolu = 0
        for h in range(EN * EN):
            if yeni[h] != BOS:
                self.dolu |= 1 << h

    # ── H · ÇEKİÇ: tıkanınca 2×2 sil ──────────────────────────────────────
    def cekic_hamleleri(self):
        """Çekiç harcayarak silinebilecek 2×2 alanlar. Yalnız DOLU hücre
        içeren alanlar; boş alanı silmek çekici çöpe atmaktır."""
        if self.kisit != "cekic" or self.cekic <= 0:
            return []
        out = []
        for s in range(EN - 1):
            for t in range(EN - 1):
                hc = (s * EN + t, s * EN + t + 1,
                      (s + 1) * EN + t, (s + 1) * EN + t + 1)
                if any(self.tahta[h] != BOS for h in hc):
                    out.append(hc)
        return out

    def cekic_vur(self, hc) -> None:
        self.cekic -= 1
        self.cekic_kullanildi += 1
        for h in hc:
            if self.tahta[h] != BOS:
                self.tahta[h] = BOS
                self.dolu &= ~(1 << h)
        self.hamle += 1

    def oyna(self, i: int, m: int, hc) -> float:
        # ⚠ DOKU YERLEŞTİRMEDEN ÖNCE YAZILIR. `_dene()` sanal tahtayı
        # değerlendirirken `self.doku`yu okuyor; sonra yazılsaydı o hamlenin
        # kendi dokusu görünmez olur ve L/M adayları SESSİZCE tabana
        # eşitlenirdi (B'nin bir kez düştüğü tuzak).
        if self.kisit == "cozgu":
            dk = self._parca_doku(self.teklif[i])
            for h in hc:
                self.doku[h] = dk
        elif self.kisit == "tel":
            dk = self._parca_tel(self.teklif[i])
            for h in hc:
                self.doku[h] = dk
        yeni, puan, dolu = self._dene(hc, self.renkler[i])
        # taşlaşma: yaş ilerler, eskiyen hücre taşa döner
        if self.kisit in ("taslasma", "tortu"):
            for h in range(EN * EN):
                if yeni[h] == BOS:
                    self.yas[h] = 0
                elif self.tahta[h] != BOS and yeni[h] != BOS:
                    self.yas[h] += 1
                    # ⚠ TAŞA DÖNÜŞÜM YALNIZ B'NİN KURALI. J · TORTU aynı
                    # sayacı kullanır ama hücreyi DEĞİŞTİRMEZ; yalnız
                    # çarpana girer. İki aday aynı sayacı paylaşır, aynı
                    # kuralı değil.
                    if (self.kisit == "taslasma" and self.yas[h] >= TAS_OMRU
                            and yeni[h] >= 0):
                        yeni[h] = TAS
            for h in hc:
                if yeni[h] != BOS:
                    self.yas[h] = 0
        self.tahta = yeni
        self.dolu = dolu
        self.teklif[i] = None
        self.temizlenen += puan
        self.hamle += 1
        if self.kisit == "cekic" and puan > 0.0:
            self.cekic = min(CEKIC_AZAMI, self.cekic + 1)
        if self.kisit == "temel" and self.hamle % TEMEL_PERIYOT == 0:
            self._yukselt()
        if all(p is None for p in self.teklif):
            self._yenile()
        return puan


# ── POLİTİKALAR ────────────────────────────────────────────────────────────
def _delik_say_maske(dolu: int) -> int:
    """Hiçbir komşusu boş olmayan boş hücre — doldurulması zor boşluk.

    ⚠ LİSTE DEĞİL MASKE. İlk yazım 64 hücreyi gezip her birinin dört
    komşusunu liste üzerinden okuyordu ve `sabirli` politikasını oturum
    başına 0,44 saniyeye çıkarıyordu (öteki üçünün toplamı 0,26). Aynı iş
    tek bir `&` ile yapılıyor.
    """
    n = 0
    bos = ~dolu
    for i in range(EN * EN):
        if (bos >> i) & 1 and (KOMSU_MASKE[i] & dolu) == KOMSU_MASKE[i]:
            n += 1
    return n


def pol_acgozlu(o: Oyun, hamleler):
    en_iyi = None
    en_puan = -1.0
    for h in hamleler:
        _, temiz, _d = o._dene(h[2], o.renkler[h[0]])
        if temiz > en_puan:
            en_puan = temiz
            en_iyi = h
    return en_iyi


def pol_sabirli(o: Oyun, hamleler):
    en_iyi = None
    en_puan = -1e9
    for h in hamleler:
        t, temiz, d = o._dene(h[2], o.renkler[h[0]])
        puan = temiz * 1.0 - bin(d).count("1") * 0.35 - _delik_say_maske(d) * 1.6
        if puan > en_puan:
            en_puan = puan
            en_iyi = h
    return en_iyi


def pol_desen(o: Oyun, hamleler):
    """Hamleden SONRA en çok yasal seçenek bırakanı seç — karar alanını korur.

    ⚠ ÖN ELEME VAR VE BU BİR TAKAS. İleri bakış her aday için tüm hamle
    listesini yeniden kuruyor; 190 adayın 190'ına bakmak oturumu kırk kat
    yavaşlatıyor ve dürüst bir örneklemi imkânsız kılıyordu. Adaylar önce
    ANINDA TEMİZLEDİĞİ hücreye göre sıralanıp ilk `DESEN_ADAY` tanesi
    inceleniyor. Bu, politikayı biraz körleştirir; körlük RAPOR EDİLİR ve
    dört politikanın dördünde de aynı taban koşulları geçerli olduğu için
    KARŞILAŞTIRMAYI bozmaz.
    """
    on_eleme = []
    for h in hamleler:
        t, temiz, d = o._dene(h[2], o.renkler[h[0]])
        on_eleme.append((temiz, h, t, d))
    on_eleme.sort(key=lambda x: -x[0])
    eski_tahta = o.tahta
    eski_dolu = o.dolu
    eski_teklif = list(o.teklif)
    en_iyi = None
    en_puan = -1e9
    for temiz, h, t, d in on_eleme[:DESEN_ADAY]:
        o.tahta = t
        o.dolu = d
        o.teklif = list(eski_teklif)
        o.teklif[h[0]] = None
        kalan = len(o.hamleler()) if any(p is not None for p in o.teklif) else 24
        puan = temiz * 1.2 + kalan * 0.08
        if puan > en_puan:
            en_puan = puan
            en_iyi = h
    o.tahta = eski_tahta
    o.dolu = eski_dolu
    o.teklif = eski_teklif
    return en_iyi


## ── ÖLÇÜT (3)'ÜN İKİ POLİTİKASI: GÖREN ve KÖR ────────────────────────────
def _desen_govde(o: Oyun, hamleler, kor: bool):
    """`pol_desen` ile aynı FİKİR; tek fark değerlendirmenin körlüğü.

    ⚠ İKİSİ AYNI GÖVDE OLMAK ZORUNDA. Farklı gövdeler karşılaştırılsaydı
    ölçülen şey "kuralı görmek" değil "hangi gövde daha iyi" olurdu —
    (2) ölçütünün düştüğü tuzağın ta kendisi.

    ⚠ SEÇİM HER ZAMAN GERÇEKTEN YASAL HAMLELER ARASINDAN. Kör oyuncu
    kuralı bilmiyor olabilir ama oyun ona yasadışı hamle YAPTIRMAZ.
    Körlük yalnız DEĞERLENDİRMEDE.

    ═══════════════════════════════════════════════════════════════════
    ⚠ İKİ TERİM DE NORMALLEŞTİRİLİR — VE BU BİR SÜS DEĞİL, ÖLÇÜMÜN
    GEÇERLİLİK KOŞULUDUR.
    ═══════════════════════════════════════════════════════════════════
    İlk yazımda terimler ham toplanıyordu (`temiz * 1.2 + kalan * 0.08`,
    `pol_desen`den devralındı) ve POZİTİF KONTROL ÜÇ SÜPÜRME NOKTASININ
    İKİSİNDE DÜŞTÜ: 7×7'de gören 425,0 · kör 424,8 (+%0,1), 8×8'de
    613,0 · 543,8 (+%12,7).

    Sebep ölçüldü ve mekanikti: o günkü kontrol temizlik puanını ~3,5 kat
    büyütüyor. Ham toplamda `temiz` terimi büyüyünce `kalan` terimi
    SİLİNİYOR — yani gören politika farkında olmadan SAF AÇGÖZLÜYE
    dönüşüyor, kör politika ise açgözlülük/seçenek dengesini koruyor.
    İkisi artık aynı gövde DEĞİL; ölçülen şey "kuralı görmek" değil
    "ödül ölçeği politikanın iç dengesini nasıl bozuyor" oluyordu.

    Normalleştirme bunu kapatır: her iki terim de aday kümesi içinde
    [0,1]'e çekilir, böylece ÖDÜLÜN MUTLAK ÖLÇEĞİ politikayı
    değiştiremez. Geriye yalnız SIRALAMA farkı kalır — ölçmek
    istediğimiz tam olarak budur.
    """
    aday = []
    for h in hamleler:
        t, temiz, d = o._dene(h[2], o.renkler[h[0]], kor)
        aday.append((temiz, h, t, d))
    aday.sort(key=lambda x: -x[0])
    aday = aday[:DESEN_ADAY]
    eski_tahta = o.tahta
    eski_dolu = o.dolu
    eski_teklif = list(o.teklif)

    kalanlar = []
    for temiz, h, t, d in aday:
        o.tahta = t
        o.dolu = d
        o.teklif = list(eski_teklif)
        o.teklif[h[0]] = None
        kalanlar.append(len(o.hamleler(kor))
                        if any(p is not None for p in o.teklif) else 24)
    o.tahta = eski_tahta
    o.dolu = eski_dolu
    o.teklif = eski_teklif

    t_azami = max((x[0] for x in aday), default=0.0) or 1.0
    k_azami = float(max(kalanlar, default=1) or 1)
    en_iyi = None
    en_puan = -1e9
    for (temiz, h, _t, _d), kalan in zip(aday, kalanlar):
        puan = (temiz / t_azami) * 1.0 + (kalan / k_azami) * AGIRLIK_SECENEK
        if puan > en_puan:
            en_puan = puan
            en_iyi = h
    return en_iyi


def pol_goren(o: Oyun, hamleler):
    """Adayın kuralını GÖREN oyuncu."""
    return _desen_govde(o, hamleler, kor=False)


def pol_kor(o: Oyun, hamleler):
    """Adayın kuralını GÖRMEYEN oyuncu — taban kurallarıyla düşünür."""
    return _desen_govde(o, hamleler, kor=True)


def pol_iplik(o: Oyun, hamleler):
    """RENK FARKINDA politika — D ve E'yi görebilen tek politika.

    `sabirli`nin tabanı üstüne bir terim koyar: neredeyse dolu hatlardaki
    RENK ÇEŞİTLİLİĞİ. D'de çeşitlilik çarpan, E'de temizliğin ön koşulu;
    ikisinde de "hangi rengi nereye koyduğun" bir karardır. Tabanda ve
    A/B/C'de bu terim hiçbir şey kazandırmaz ve politika `sabirli`ye
    yakınsar — ölçüm kayırılmış olmaz.

    ⚠ ÖN ELEME `desen` politikasındakiyle AYNI gerekçeyle var: renk terimi
    her aday için iki kez EN hat geziyor; bütün adaylara bakmak örneklemi
    imkânsız kılardı. İlk `DESEN_ADAY` aday puana göre seçiliyor.
    """
    on_eleme = []
    for h in hamleler:
        t, puan, d = o._dene(h[2], o.renkler[h[0]])
        on_eleme.append((puan, h, t, d))
    on_eleme.sort(key=lambda x: -x[0])
    eski_tahta = o.tahta
    eski_dolu = o.dolu
    eski_teklif = list(o.teklif)
    en_iyi = None
    en_puan = -1e9
    for puan, h, t, d in on_eleme[:DESEN_ADAY]:
        renk_terimi = 0.0
        for hat in SATIRLAR + SUTUNLAR:
            bos = 0
            gorulen = set()
            for c in hat:
                v = t[c]
                if v == BOS:
                    bos += 1
                elif v >= 0:
                    gorulen.add(v)
            # Yalnız BİTMEK ÜZERE olan hatlar sayılır; boş bir hattın renk
            # çeşitliliği bir şey ifade etmez.
            if 0 < bos <= 2:
                renk_terimi += len(gorulen) * 0.35
        # ⚠ TABANI `desen`DİR, `sabirli` DEĞİL. İlk yazımda `sabirli`
        # üstüne kurulmuştu ve ölçüldü: her kısıtta en KÖTÜ politika çıktı
        # (D'de 99,2 · `desen` 150,8). `sabirli` bu modelde zaten zayıf
        # oynuyor; onun üstüne renk terimi koymak renk farkındalığını değil
        # kötü oyunu ölçüyordu. Renk terimi, iyi oynayan bir tabana EK
        # olmalı — yoksa adayın kararını görebilen politika yok demektir.
        o.tahta = t
        o.dolu = d
        o.teklif = list(eski_teklif)
        o.teklif[h[0]] = None
        kalan = len(o.hamleler()) if any(p is not None for p in o.teklif) else 24
        skor = puan * 1.2 + kalan * 0.08 + renk_terimi
        if skor > en_puan:
            en_puan = skor
            en_iyi = h
    o.tahta = eski_tahta
    o.dolu = eski_dolu
    o.teklif = eski_teklif
    return en_iyi


def pol_rastgele(o: Oyun, hamleler):
    return o.rng.choice(hamleler)


POLITIKALAR = {"acgozlu": pol_acgozlu, "sabirli": pol_sabirli,
               "desen": pol_desen, "iplik": pol_iplik,
               "rastgele": pol_rastgele}
KISITLAR = ["taban", "dikis", "taslasma", "orgu", "kilim", "mekik", "yama",
            "temel", "cekic", "damar", "tortu", "hasir", "mekik2",
            "mekik_secim", "cozgu", "tel"]
KONTROL_KISIT = "kisa_oturum"
KISIT_AD = {"taban": "TABAN (kısıtsız)", "dikis": "A · DİKİŞ",
            "taslasma": "B · TAŞLAŞMA", "orgu": "C · ÖRGÜ",
            "kilim": "D · KİLİM", "mekik": "E · MEKİK",
            "yama": "F · YAMA",
            "temel": "G · TEMEL", "cekic": "H · ÇEKİÇ",
            "kisa_oturum": "★ ESKİ KONTROL",
            "damar": "I · DAMAR", "tortu": "J · TORTU",
            "hasir": "K · HASIR", "mekik2": "E2 · MEKİK (yumuşak)",
            "mekik_secim": "E3 · MEKİK + RENK SEÇİMİ",
            "cozgu": "L · ÇÖZGÜ", "tel": "M · TEL",
            "kose": "★ POZİTİF KONTROL (KÖŞE)"}


def cekic_sec(o: Oyun, adaylar):
    """Çekici nereye vurmalı — EN ÇOK DOLU hücre içeren 2×2.

    ⚠ Bu bir POLİTİKA DEĞİL, ortak bir kurtarma davranışıdır: dört
    politikanın dördü de aynı biçimde vurur. Çekici politikaya bağlamak,
    H adayını ölçmek yerine "çekiç politikası" diye yeni bir eksen
    uydurmak olurdu. H'nin ölçtüğü şey kayıp koşulunun değişmesi.
    """
    return max(adaylar,
               key=lambda hc: sum(1 for h in hc if o.tahta[h] != BOS))


def oturum(kisit: str, politika, tohum: int) -> tuple[int, int, float, float, bool]:
    """(temizlenen, hamle, ort seçenek, ort doluluk, tıkanarak mı bitti)"""
    rng = random.Random(tohum)
    o = Oyun(kisit, rng)
    genislik: list[int] = []
    doluluk: list[int] = []
    tikandi = False
    while True:
        if o.tasti:
            tikandi = True
            break
        h = o.hamleler()
        if not h:
            # ── H · ÇEKİÇ: tıkanmak artık oyunun sonu DEĞİL ───────────────
            ch = o.cekic_hamleleri()
            if ch:
                o.cekic_vur(cekic_sec(o, ch))
                doluluk.append(bin(o.dolu).count("1"))
                if o.hamle >= GUVENLIK_SINIRI:
                    break
                continue
            tikandi = True
            break
        genislik.append(len(h))
        sec = politika(o, h)
        if sec is None:
            tikandi = True
            break
        o.oyna(sec[0], sec[1], sec[2])
        doluluk.append(bin(o.dolu).count("1"))
        if kisit == KONTROL_KISIT and o.hamle >= KONTROL_HAMLE:
            # ★ POZİTİF KONTROL: oturum SABİT uzunlukta biter.
            break
        if o.hamle >= GUVENLIK_SINIRI:
            break
    return (o.temizlenen, o.hamle,
            statistics.fmean(genislik) if genislik else 0.0,
            statistics.fmean(doluluk) if doluluk else 0.0,
            tikandi)


def _matris(kisitlar, oturum_sayisi: int) -> dict:
    out: dict[str, dict[str, dict]] = {}
    for kisit in kisitlar:
        out[kisit] = {}
        for pad, pol in POLITIKALAR.items():
            puanlar, hamleler, genislikler, doluluklar = [], [], [], []
            tikanan = 0
            for i in range(oturum_sayisi):
                p, h, g, d, t = oturum(kisit, pol, tohum=97_003 * i + 17)
                puanlar.append(p)
                hamleler.append(h)
                genislikler.append(g)
                doluluklar.append(d)
                tikanan += 1 if t else 0
            ort = statistics.fmean(puanlar)
            sh = (statistics.stdev(puanlar) / math.sqrt(len(puanlar))
                  if len(puanlar) > 1 else 0.0)
            out[kisit][pad] = {"puan": ort, "sh": sh,
                               "hamle": statistics.fmean(hamleler),
                               "genislik": statistics.fmean(genislikler),
                               "doluluk": statistics.fmean(doluluklar),
                               "tikanma": tikanan / max(oturum_sayisi, 1)}
    return out


def _goz_testi(kisit: str, oturum_sayisi: int,
               taban_puan: float = 0.0) -> dict:
    """ÖLÇÜT (3): adayın kuralını gören politika, görmeyeni geçiyor mu?

    Aynı tohumlar iki politikaya da verilir — fark politikadan gelsin,
    tohumdan değil (eşleştirilmiş örneklem). Dönen `kazanc`, körün puanına
    göre YÜZDE farktır; mutlak puan kısıttan kısıta değiştiği için mutlak
    fark karşılaştırılamaz.
    """
    g, k = [], []
    for i in range(oturum_sayisi):
        tohum = 97_003 * i + 17
        g.append(oturum(kisit, pol_goren, tohum)[0])
        k.append(oturum(kisit, pol_kor, tohum)[0])
    # Eşleştirilmiş fark: gürültü denetimi de eşleştirilmiş olmalı, yoksa
    # iki bağımsız ortalamanın hatası farkın hatasından büyük çıkar ve
    # gerçek bir etki "gürültü" damgası yer.
    fark = [a - b for a, b in zip(g, k)]
    og = statistics.fmean(g)
    ok = statistics.fmean(k)
    of = statistics.fmean(fark)
    sh = (statistics.stdev(fark) / math.sqrt(len(fark))
          if len(fark) > 1 else 0.0)
    oynanamaz = (max(og, ok) < ASGARI_OYNANABILIR
                 or (taban_puan > 0.0
                     and max(og, ok) < taban_puan * ORAN_OYNANABILIR))
    return {"goren": og, "kor": ok, "fark": of, "sh": sh,
            "oynanamaz": oynanamaz,
            "kazanc": 0.0 if oynanamaz else of / max(ok, 1e-9) * 100.0,
            "gurultu": oynanamaz or abs(of) < 2.0 * max(sh, 1e-9)}


def _ozet(d: dict) -> dict:
    dusunen = {k: v for k, v in d.items() if k != "rastgele"}
    ei_ad = max(dusunen, key=lambda k: dusunen[k]["puan"])
    ek_ad = min(dusunen, key=lambda k: dusunen[k]["puan"])
    ei = dusunen[ei_ad]["puan"]
    ek = dusunen[ek_ad]["puan"]
    sh = max(dusunen[ei_ad]["sh"], dusunen[ek_ad]["sh"], 1e-9)
    return {"yayilim": (ei - ek) / max(ei, 1e-9) * 100.0,
            "gurultu": (ei - ek) < 2.0 * sh,
            "baskinlik": ei / max(ek, 1e-9),
            "kontrol": d["rastgele"]["puan"] / max(ei, 1e-9) * 100.0,
            "hamle": statistics.fmean([v["hamle"] for v in d.values()]),
            "en_iyi_ad": ei_ad, "en_iyi": ei, "en_kotu_ad": ek_ad, "en_kotu": ek}


def _dejenere_mi(taban: dict, en: int) -> list[str]:
    """TABAN modeli bir paketleme oyunu mu? Değilse kapı yargı VERMEZ.

    2026-11-12'de bu denetim yoktu ve kapı dejenere bir modelden
    "mekanik ÖLDÜRÜLÜR" yargısı üretti. Künye dosya başında.
    """
    sorun = []
    hucre = en * en
    dusunen = [v for k, v in taban.items() if k != "rastgele"]
    dol = statistics.fmean([v["doluluk"] for v in dusunen]) / hucre
    tik = statistics.fmean([v["tikanma"] for v in dusunen])
    uzun = statistics.fmean([v["hamle"] for v in dusunen])
    if dol < ASGARI_DOLULUK:
        sorun.append("ortalama doluluk %%%.1f (asgari %%%.0f) — tahta dolmuyor"
                     % (dol * 100.0, ASGARI_DOLULUK * 100.0))
    if tik < ASGARI_TIKANMA:
        sorun.append("oturumların yalnız %%%.0f'i tıkanıyor (asgari %%%.0f) — "
                     "kayıp durumu yok" % (tik * 100.0, ASGARI_TIKANMA * 100.0))
    if uzun >= GUVENLIK_SINIRI * 0.95:
        sorun.append("ortalama oturum güvenlik sınırına dayanıyor (%.0f hamle)"
                     % uzun)
    return sorun


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--oturum", type=int, default=200)
    ap.add_argument("--goz-oturum", type=int, default=0,
                    help="ÖLÇÜT (3) için oturum sayısı (0 = --oturum ile aynı)")
    ap.add_argument("--yalniz-goz", action="store_true",
                    help="yalnız ÖLÇÜT (3)'ü koş — politika matrisini atla")
    ap.add_argument("--sadece", default="")
    ap.add_argument("--en", type=int, default=0,
                    help="tek ızgara kenarıyla koş (süpürmeyi KAPATIR — teşhis)")
    ap.add_argument("--kontrol", action="store_true",
                    help="POZİTİF KONTROL kısıtını da koş: kapının GEÇTİ "
                         "diyebildiğini kanıtlar (karşıt test)")
    a = ap.parse_args()

    hedefler = [k for k in KISITLAR if not a.sadece or a.sadece in k]
    if "taban" not in hedefler:
        hedefler = ["taban"] + hedefler
    if a.kontrol:
        hedefler = hedefler + [KONTROL_KISIT]
    # ★ POZİTİF KONTROL HER ZAMAN KOŞAR. Kapı GEÇTİ diyebildiğini
    # kanıtlamadan RET veremez — bu kural bir kez pahalıya öğrenildi.
    if KONTROL_POZITIF not in hedefler:
        hedefler = hedefler + [KONTROL_POZITIF]
    if not a.kontrol and not a.sadece:
        # ⚠ KARŞIT TEST VARSAYILAN OLARAK KOŞAR. Bir kez kapı, kendi
        # ölçütünün ateşleyemediği bir modelde "mekanik ÖLDÜRÜLÜR" dedi.
        # Kontrolü isteğe bağlı bırakmak o hatayı tekrar davet ederdi.
        hedefler = hedefler + [KONTROL_KISIT]
    supurme = (a.en,) if a.en > 0 else EN_SUPURME

    goz_n = a.goz_oturum or a.oturum
    tum: dict[int, dict] = {}
    goz: dict[int, dict] = {}
    dejenere: dict[int, list[str]] = {}
    for en in supurme:
        tablolari_kur(en)
        print("\n" + "=" * 72)
        print("IZGARA %d×%d   (%d oturum/politika)" % (en, en, a.oturum))
        print("=" * 72)

        # ── ÖLÇÜT (3): GÖREN ile KÖR ─────────────────────────────────────
        # ⚠ ÖNCE TABAN. Oynanabilirlik eşiği tabanın puanına göre
        # hesaplanıyor; taban ölçülmeden ötekiler ölçülemez.
        goz[en] = {"taban": _goz_testi("taban", goz_n)}
        _tp: float = goz[en]["taban"]["goren"]
        for k in hedefler:
            if k != "taban":
                goz[en][k] = _goz_testi(k, goz_n, _tp)
        print("  ÖLÇÜT (3) — kuralı GÖREN politika ile GÖRMEYEN "
              "(%d oturum, eşleştirilmiş)" % goz_n)
        print("  %-26s %8s %8s %9s %s" %
              ("kısıt", "gören", "kör", "kazanç%", "not"))
        for kisit in hedefler:
            gz = goz[en][kisit]
            not_ = ("OYNANAMAZ" if gz["oynanamaz"]
                    else ("gürültü" if gz["gurultu"] else ""))
            print("  %-26s %8.1f %8.1f %+8.1f%%  %s" %
                  (KISIT_AD[kisit], gz["goren"], gz["kor"], gz["kazanc"], not_))
        print("")

        if a.yalniz_goz:
            # ⚠ TEŞHİS KİPİ YARGIYI KAYBETMEMELİ. İlk yazımda bu dal
            # `dejenere[en] = []` deyip geçiyordu ve kapı yargı veremiyordu
            # — oysa dejenere denetimi YALNIZ TABAN satırını okuyor.
            # Politika matrisinin pahalı kısmı adayların satırları;
            # tabanınki ucuz. Sonuç: `--yalniz-goz` artık tam yargı
            # verebiliyor, yalnız İKİNCİL yayılım tablosu basılmıyor.
            m = _matris(["taban"], a.oturum)
            tum[en] = m
            dejenere[en] = _dejenere_mi(m["taban"], en)
            if dejenere[en]:
                print("\n  ⚠ TABAN DEJENERE:")
                for satir in dejenere[en]:
                    print("    · " + satir)
            continue
        m = _matris(hedefler, a.oturum)
        tum[en] = m
        print("  %-15s %8s %8s %8s %8s %9s %6s %6s" %
              ("kısıt", "acgozlu", "sabirli", "desen", "iplik", "rastgele★",
               "dolu%", "tıkan%"))
        for kisit in hedefler:
            d = m[kisit]
            dus = [v for k2, v in d.items() if k2 != "rastgele"]
            print("  %-15s %8.1f %8.1f %8.1f %8.1f %9.1f %5.0f%% %5.0f%%" %
                  (KISIT_AD[kisit], d["acgozlu"]["puan"], d["sabirli"]["puan"],
                   d["desen"]["puan"], d["iplik"]["puan"], d["rastgele"]["puan"],
                   statistics.fmean([v["doluluk"] for v in dus]) / (en * en) * 100.0,
                   statistics.fmean([v["tikanma"] for v in dus]) * 100.0))
        dejenere[en] = _dejenere_mi(m["taban"], en)
        if dejenere[en]:
            print("\n  ⚠ TABAN DEJENERE:")
            for satir in dejenere[en]:
                print("    · " + satir)

    print("\n" + "=" * 72)
    print("KAPI — ÖLÇÜT (3): KURALI GÖREN, GÖRMEYENİ GEÇİYOR MU?")
    print("=" * 72)

    saglam_noktalar = [en for en in supurme if not dejenere[en]]
    if not saglam_noktalar:
        print("KAPI YARGI VERMEDİ — her süpürme noktasında TABAN DEJENERE.")
        print("Ölçülen şey adaylar değil, modelin kendisi olurdu. Önce modeli")
        print("düzelt (dosya başındaki 2026-11-12 künyesi bu hatanın kaydıdır).")
        return 2
    if len(saglam_noktalar) < len(supurme):
        print("⚠ %d süpürme noktası DEJENERE sayıldı ve yargıya KATILMADI: %s\n"
              % (len(supurme) - len(saglam_noktalar),
                 ", ".join("%d×%d" % (e, e) for e in supurme
                           if e not in saglam_noktalar)))

    # ── İKİ YANLI KARŞIT TEST ────────────────────────────────────────────
    # ⚠ KAPI, HEM "GEÇTİ" HEM "KALDI" DİYEBİLDİĞİNİ KANITLAMADAN YARGI
    # VERMEZ. Tek yanlı bir kontrol yeterli değil: yalnız pozitif kontrol
    # olsaydı, her şeye GEÇTİ diyen bozuk bir ölçüt de "kanıtlanmış"
    # sayılırdı. Negatif kontrol (taban) bu yüzden var ve bedava:
    # tabanda adaya ait hiçbir kural yok, dolayısıyla `kor` bayrağı hiçbir
    # dalı değiştirmiyor ve iki politika AYNI oyunu oynamak ZORUNDA.
    poz_oy = sum(1 for en in saglam_noktalar
                 if goz[en][KONTROL_POZITIF]["kazanc"] >= OLCUT3_ESIGI
                 and not goz[en][KONTROL_POZITIF]["gurultu"])
    neg_kotu = [en for en in saglam_noktalar
                if abs(goz[en]["taban"]["kazanc"]) > OLCUT3_NEGATIF]
    poz_ok = poz_oy > len(saglam_noktalar) / 2.0
    neg_ok = not neg_kotu

    print("  ★ POZİTİF KONTROL: %d/%d süpürme noktasında gören,"
          % (poz_oy, len(saglam_noktalar)))
    print("    körü ≥%%%.0f geçti  →  %s" % (OLCUT3_ESIGI,
                                             "TAMAM" if poz_ok else "DÜŞTÜ"))
    print("  ★ NEGATİF KONTROL (TABAN): fark %s  →  %s"
          % (", ".join("%d×%d %+.1f%%" % (en, en, goz[en]["taban"]["kazanc"])
                       for en in saglam_noktalar),
             "TAMAM" if neg_ok else "DÜŞTÜ"))
    print("")

    if not poz_ok or not neg_ok:
        print("YARGI VERİLMEDİ — KARŞIT TEST DÜŞTÜ.")
        if not poz_ok:
            print("  Kapı, kuralı görmenin TANIMI GEREĞİ kazandırdığı bir")
            print("  kısıtta bile farkı göremedi. Ölçüt ateş edemiyor;")
            print("  bu durumda bir ret adaylar hakkında bir şey SÖYLEMEZ.")
        if not neg_ok:
            print("  Tabanda gören ile kör AYNI oyunu oynamak zorundaydı")
            print("  ama fark çıktı. Demek ki ölçtüğümüz şey kural değil")
            print("  GÜRÜLTÜ; aday sonuçlarının hiçbiri güvenilir değil.")
        print("\n⚠ MEKANİK ÖLDÜRÜLMEZ, ÖLÇÜT ONARILIR. Bu cümle bir kez")
        print("   ters yazıldı; künyesi `docs/YENI_PROJELER_ARGE.md`de.")
        return 3

    print("  Aday ancak kuralını GÖREN politika, görmeyeni ≥%%%.0f geçerse"
          % OLCUT3_ESIGI)
    print("  geçer. Soru 'karar var mı' DEĞİL — block puzzle'da cevabı zaten")
    print("  evet; soru 'oyuncunun önündeki karar DEĞİŞTİ mi'.\n")

    gecen = []
    olculemeyen = []
    for kisit in hedefler:
        if kisit in ("taban", KONTROL_POZITIF):
            continue
        oy = 0
        satir = []
        for en in saglam_noktalar:
            gz = goz[en][kisit]
            ok = gz["kazanc"] >= OLCUT3_ESIGI and not gz["gurultu"]
            oy += 1 if ok else 0
            satir.append("   %d×%d  gören %6.1f · kör %6.1f · kazanç %+6.1f%%"
                         " %s%s"
                         % (en, en, gz["goren"], gz["kor"], gz["kazanc"],
                            "(gürültü) " if gz["gurultu"] else "",
                            "✓" if ok else "✗"))
        # ── KAPI BU ADAYI GÖREBİLDİ Mİ? ──────────────────────────────────
        # ⚠ "KALDI" İLE "ÖLÇÜLEMEDİ" AYNI ŞEY DEĞİL. Gören ile kör HER
        # süpürme noktasında BİREBİR aynı oynadıysa, iki politika da
        # kuralı hiç görmemiş demektir — ölçüt o kurala hiç DOKUNMUYOR.
        # Böyle bir adaya "kaldı" demek, kapının bir kez "mekanik
        # ÖLDÜRÜLÜR" dediği hatanın küçük hâlidir: ölçemediğin şey
        # hakkında yargı veremezsin.
        #
        # Bu kapı YALNIZ TEK HAMLELİK DEĞERLENDİRMEYİ değiştiren kuralları
        # görebilir (puanlama ve yasallık). KAYIP KOŞULUNU ya da daha uzun
        # ufuklu planı değiştiren kurallar (G · TEMEL, H · ÇEKİÇ) bu
        # ölçütün kör noktasıdır ve öyle RAPOR EDİLİR.
        oynanamaz = all(goz[en][kisit]["oynanamaz"]
                        for en in saglam_noktalar)
        if oynanamaz:
            olculemeyen.append(kisit)
            print("%s  →  OYNANAMAZ   (her ızgarada puan ≈ 0)"
                  % KISIT_AD[kisit])
            for r in satir:
                print(r)
            print("   ⚠ Bu bir RET DEĞİLDİR: kuralın altında oyun yok,")
            print("   dolayısıyla 'kuralı görmek kazandırıyor mu' sorusu")
            print("   sorulamaz. Önce kural oynanabilir hâle gelmeli.")
            print("")
            continue
        olculemedi = all(abs(goz[en][kisit]["fark"]) < 1e-9
                         for en in saglam_noktalar)
        if olculemedi:
            olculemeyen.append(kisit)
            print("%s  →  ÖLÇÜLEMEDİ   (gören ile kör birebir aynı oynadı)"
                  % KISIT_AD[kisit])
            for r in satir:
                print(r)
            print("   ⚠ Bu bir RET DEĞİLDİR: ölçüt bu kuralı hiç görmüyor.")
            print("")
            continue
        tum_ok = oy > len(saglam_noktalar) / 2.0
        if tum_ok:
            gecen.append(kisit)
        print("%s  →  %s   (%d/%d süpürme noktası)"
              % (KISIT_AD[kisit], "GEÇTİ" if tum_ok else "KALDI",
                 oy, len(saglam_noktalar)))
        for r in satir:
            print(r)
        print("")

    # ── İKİNCİL BİLGİ: eski (1) yayılım ölçütü ───────────────────────────
    if not a.yalniz_goz:
        print("—" * 72)
        print("İKİNCİL (bilgi — YARGI BUNA DAYANMAZ): politika yayılımı")
        print("  Tabanın yayılımı zaten büyük; bu sütun yalnız adayın karar")
        print("  alanını DARALTIP daraltmadığını gösterir.")
        for kisit in hedefler:
            kz = []
            for en in saglam_noktalar:
                t = _ozet(tum[en]["taban"])
                k = _ozet(tum[en][kisit])
                kz.append(k["yayilim"] - t["yayilim"])
            print("  %-26s yayılım farkı %s"
                  % (KISIT_AD[kisit],
                     " · ".join("%+.1f" % x for x in kz)))
        print("")

    print("=" * 72)
    if gecen:
        print("KAZANAN ADAY(LAR): %s" % ", ".join(KISIT_AD[k] for k in gecen))
        print("Birden çok aday geçerse SEÇİM hâlâ bir tasarım kararıdır;")
        print("kapı yalnız hangilerinin KARARI DEĞİŞTİRDİĞİNİ söyler.")
    else:
        print("ÖLÇÜLEBİLEN ADAYLARIN HİÇBİRİ GEÇMEDİ — ve bu kadarı için")
        print("yargı GEÇERLİ: kapı aynı koşuda pozitif kontrole GEÇTİ,")
        print("negatif kontrole KALDI dedi.")
    if olculemeyen:
        print("\n⚠ ÖLÇÜLEMEYEN ADAY(LAR): %s"
              % ", ".join(KISIT_AD[k] for k in olculemeyen))
        print("   Bunlar hakkında bu kapı YARGI VERMEZ. Kayıp koşulunu ya da")
        print("   uzun ufuklu planı değiştiren kurallar tek hamlelik")
        print("   değerlendirmeye yansımıyor; ölçmek için politikaya ufuk")
        print("   terimi eklemek gerekir (ayrı bir araç turu).")
    print("\n⚠ SINIR: bu bir oyuncu modelidir, oyuncu değil. Araç eğlenceyi")
    print("   ölçmez; eğlencenin ön koşulu olan karar alanını ölçer. Ayrıca")
    print("   'kör' politika kuralı GÖRMEZ ama oyun ona yasadışı hamle")
    print("   yaptırmaz; yani yasallığı değiştiren adaylarda ölçülen şey")
    print("   'kuralı ÖNCEDEN hesaba katmanın' değeridir, kuralın tamamı")
    print("   değil. Izgara kenarı bir VARSAYIMDIR; yargı süpürmeden gelir.")
    return 0 if gecen else 1


if __name__ == "__main__":
    sys.exit(main())
