#!/usr/bin/env python3
"""Umuty — MAĞAZA EKRAN GÖRÜNTÜSÜ ÜRETİCİSİ (Play uyumlu ölçüde, gerçek cihazda).

NEDEN VAR
─────────
Mağaza kareleri elle alınıyordu ve iki kusur birden üretiyordu:

1. **Ölçü.** Emülatör 1080×2220 (20:9). Play telefon karesinde uzun kenarın
   kısa kenarın iki katını aşmasına izin vermiyor (16:9 – 9:16). 2220/1080 =
   2.06 → RED. bibo-dash'in beş karesinin beşi de böyleydi: yüklenebilir tek
   bir görseli yoktu, yani oyun yayımlanamazdı. bibo-bash'te dörtte üçü.

2. **Bayatlama.** Kareler bir kez alınıp unutuluyor. Menü yeniden tasarlandığı
   gün mağazadaki resim eski menüyü göstermeye devam ediyor ve kimse fark
   etmiyor — depoda tam olarak bu oldu.

Bu araç ikisini de kapatıyor: ekranı Play'in kabul ettiği orana AYARLAYIP
karesini alıyor, ve bir komut olduğu için arayüz değişince yeniden
koşturulabiliyor.

KULLANIM
────────
    python3 tools/qa/magaza_kare.py                 # tarifi olan tüm oyunlar
    python3 tools/qa/magaza_kare.py --oyun bibo-dash
    python3 tools/qa/magaza_kare.py --oyun bibo-dash --kuru   # yalnız planı yaz

Çıkış 0 = üretilen her kare Play ölçütlerini geçti.

TARİF
─────
Her oyun için bir adım listesi. Adımlar:
    {"bekle": 6.0}                  saniye bekle
    {"dokun": [x, y]}               ekrana dokun (cihaz pikselinde)
    {"kaydir": [x1, y1, x2, y2]}        parmakla kaydır (140 ms, biter beklenir)
    {"kaydir": [x1, y1, x2, y2, ms]}    aynısı, süresi verilmiş. Sürükle-bırak
                                    (birleştirme oyunları) 140 ms'de genellikle
                                    "savurma" sayılır; 450-700 ms gerekir.
    {"surukle": [x1, y1, x2, y2, ms]}  BASILI TUTULAN sürükleme — ARKA PLANDA
                                    başlatılır, beklenmez. Sonraki `bekle` ve
                                    `kare` adımları parmak EKRANDAYKEN çalışır.
    {"birlestir": n}                BİRLEŞTİRME OYUNU: ekranı okur, dolu
                                    hücreleri bulur, en çok benzeyen çifti
                                    üst üste sürükler; n kez yineler.
    {"bayrak": "--x-ekran=kule"}    QA bayrağını DEĞİŞTİR ve uygulamayı
                                    yeniden başlat (liste de verilebilir).
                                    Dokunarak ulaşılamayan ölçüm ekranları
                                    için; sonrasında bir `bekle` koyun.
    {"geri": true}                  geri tuşu
    {"kare": "01-menu"}             o anki ekranı bu adla kaydet

Koordinatlar YATAY oyunlarda döndürülmüş ekrana göredir (1920×1080).

## ── NEDEN `surukle` VAR: PARMAK BASILIYKEN OYNANAN OYUNLAR ────────────────
##
## night-hunt'ın otomatik ateşi `nisan_var` şartına bağlı — yani silah YALNIZ
## oyuncu sağ yarıda parmak TUTARKEN ateş eder (touch_controls.gd künyesi,
## 2026-09-24 ölçümü: dokunulmazsa 28. saniyede ölüm). `input tap` parmağı
## anında kaldırdığı için oyun hiç ateş etmiyordu; mağaza karelerinin üçü
## "AV BİTTİ · DALGA 1 · PUAN 0" ölüm paneliydi ve kapı buna "TAMAM" dedi.
##
## `surukle` parmağı basılı tutar: `input motionevent` ile BAS → n×HAREKET →
## BIRAK, aralarında beklemeyle. (`input swipe` DEĞİL — bu depoda ölçüldü ki
## `swipe` sürükleme olarak tanınmıyor, bkz. `gercek_surukle` künyesi.) Komut
## bloklayıcı olduğu için arka planda başlatılır; kare parmak hâlâ
## ekrandayken alınır.
##
## NOT: night-hunt sonunda bu yolu KULLANMIYOR. Düşmanlar sol (hareket)
## bölgesinde doğduğu için kör sürükleme nişanı hedefe getirmiyor; oyunun
## kendi ölçüm kancası (`--nh-qa-aim`, bkz. `EK_BAYRAK`) kullanılıyor.
## `surukle` adımı başka oyunlar için duruyor.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import subprocess
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parent))
## ⚠ HEDEF CİHAZ AÇIKÇA VERİLİR — künyesi `tools/qa/cihaz.py` içinde.
from cihaz import onek as _hedef  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

## Play telefon karesi: 16:9 ile 9:16 arası. 1080×1920 tam 9:16 — sınırın
## ortasında değil ucunda ama İÇİNDE, ve Godot'un 720×1280 taban çözünürlüğünün
## tam 1.5 katı olduğu için ölçekleme tam sayı kalıyor.
DIKEY = (1080, 1920)
YOGUNLUK = 420

PAKET = {
    "aurora-2048": "com.umuty.aurora2048",
    "card-royale": "com.umuty.cardroyale",
    "okey-classic": "com.umuty.okey",
    "night-hunt": "com.umuty.nighthunt",
    "bibo-dash": "com.umuty.bibodash",
    "bibo-market": "com.umuty.bibomarket",
    "bibo-tumble": "com.umuty.bibotumble",
    "bibo-bash": "com.umuty.bibobash",
    "payanda": "com.umuty.payanda",
    "sudoku-mozaik": "com.umuty.mozaiksudoku",
    "ilmek": "com.umuty.ilmek",
}

## ── OYUNA ÖZEL KOMUT SATIRI BAYRAKLARI ────────────────────────────────────
##
## Godot Android `command_line_args` ekstrasını komut satırı olarak okur.
## `--magaza-kare` her oyuna geçer (reklam yer tutucusunu susturur); buradaki
## ek bayraklar yalnız adı geçen oyuna geçer ve HEPSİ `OS.is_debug_build()`
## kapısının arkasındadır — yayın derlemesinde ölüdürler.
EK_BAYRAK: dict[str, list[str]] = {
    # night-hunt'ta nişan parmakla verilemiyor: düşmanlar SOL (hareket)
    # bölgesinde doğuyor, nişan ise yalnız sağ bölgeden sürülüyor. Kör
    # sürükleme hiç isabet etmiyor, oyuncu 28. saniyede ölüyor ve mağaza
    # karesi ölüm paneli oluyordu. `--nh-qa-aim` oyunun KENDİ ölçüm kancası:
    # nişanı en yakın canlı düşmana kilitler ve tetiği çeker. Hile yok —
    # atış hızını, şarjörü ve şarjör değişimini oyun denetlemeye devam eder;
    # yalnız insan parmağının yerine geçer.
    "night-hunt": ["--nh-qa-aim"],
}

## ── KAYIT TOHUMU: VİTRİN BOŞ BAŞLAMAZ ────────────────────────────────────
##
## Temiz kurulumda bibo-market'in KOLEKSİYON ALBÜMÜ neredeyse tamamen "???"
## gösteriyor (keşif 4/30 → bugün 4/240). Mağaza karesi olarak bu, oyunun
## içeriğini yanlış anlatıyor: 240 ürünlük katalog varken ekranda boş kutular
## duruyor.
##
## Çözüm oyunu DEĞİŞTİRMEK değil, kareyi gerçek bir oyuncunun gördüğü yerden
## çekmek: çekimden önce kayda, ELLE OYNANARAK ULAŞILABİLİR bir ilerleme
## yazılıyor. Uydurma değil — `seen_<zincir>` bir bit maskesi, bit t = kademe
## t keşfedildi; aşağıdaki değerler ilk beş zincirde kademe 0-5 arası doğal
## bir orta-oyun durumudur.
##
## ⚠ SINIR: `pm clear` kaydı siler, bu yüzden sıra TEMİZLE → TOHUMLA →
## BAŞLAT olmalı (QA bayrağıyla aynı yol, `run-as`).
KAYIT_TOHUMU: dict[str, dict] = {
    "bibo-market": {
        # ilk beş zincir, kademe 0..5 keşfedilmiş (maske 0b111111 = 63)
        "seen_0": 63, "seen_1": 63, "seen_2": 31, "seen_3": 15, "seen_4": 7,
        "day": 6, "total_coins": 820,
    },
}

## Tarifler yalnız YENİDEN ÇEKİLMESİ GEREKEN kareler için yazıldı. Ölçüsü
## zaten geçerli olan kareler ellenmiyor — çalışan bir şeyi yeniden üretmek
## yeni kusur üretme fırsatıdır.
TARIFLER: dict[str, list[dict]] = {
    # ── sudoku-mozaik ── kareleri VARDI ama başsız yakalamadan geliyordu
    # (1080×1652, ekran durumuna bağlı boy). Gerçek cihazdan, Play'in
    # kabul ettiği 1080×1920'de yeniden çekiliyor.
    #
    # ⚠ KOORDİNATSIZ: beş adımın beşi `bayrak` ile geçiliyor, yani tarif
    # DİLDEN BAĞIMSIZ. Varyant adları ekranda yazılı olduğu için tr/en
    # kareleri gerçekten farklı çıkar ama TARİF aynıdır.
    "sudoku-mozaik": [
        # 1 · KLASİK: türün tanıdık yüzü — dolu tahta, seçili hücre, kalem
        {"bayrak": "--sudoku-ekran=tahta_klasik"}, {"bekle": 24},
        {"kare": "01-klasik"},
        # 2 · JIGSAW: kutular DÜZENSİZ — oyunun "çok modlu" iddiası burada
        {"bayrak": "--sudoku-ekran=tahta_jigsaw"}, {"bekle": 20},
        {"kare": "02-jigsaw"},
        # 3 · SANDVİÇ: kenar ipuçlu varyant, görsel olarak en ayırt edici
        {"bayrak": "--sudoku-ekran=tahta_sandvic"}, {"bekle": 20},
        {"kare": "03-sandvic"},
        # 4 · DEV: 16×16 — ızgara ölçeğinin değiştiği tek kare
        {"bayrak": "--sudoku-ekran=tahta_dev"}, {"bekle": 20},
        {"kare": "04-dev"},
        # 5 · BİTİŞ: üç yıldız, rekor ve seri — ilerleme vaadi
        {"bayrak": "--sudoku-ekran=bitis"}, {"bekle": 20},
        {"kare": "05-bitis"},
    ],
    # ── payanda ── hiç mağaza karesi YOKTU (onuncu oyun, 2026-11-19).
    #
    # ⚠ OYNAYARAK İYİ BİR KARE ALINAMIYOR. Vinç ~1,9 sn'de bir tam salınım
    # yapıyor ve her bırakıştan sonra faz BİLEREK sıçrıyor (ritim
    # ezberlenemesin diye, GDD §3). adb dokunuş gecikmesiyle kör ritim
    # KAT 2'de devriliyor; ölçüldü, kare "DEVRİLDİ" paneli oluyordu.
    # Bu yüzden ekranlar oyunun kendi ölçüm kancasıyla kuruluyor
    # (`--payanda-ekran=`) ve aralarda `bayrak` adımıyla geçiliyor.
    # Kurulan durumların hepsi elle oynayarak ULAŞILABİLİR durumlardır.
    #
    # ⚠ BU TARİF TAMAMEN KOORDİNATSIZDIR ve bu bir yan etki değil,
    # istenen özelliktir: beş adımın beşi de `bayrak` ile geçildiği için
    # tarif DİLDEN BAĞIMSIZDIR. `TARIFLER_DIL` altında payanda için ayrı
    # bir tr/en/de/es/fr tarifi YAZILMASI GEREKMEZ — düğme metni
    # uzadığında kayan koordinat sorunu da hiç doğmaz. (Aynı sorun bu
    # dosyada daha önce başka oyunlarda ödendi; künyesi §TARIFLER_DIL.)
    "payanda": [
        # 1 · KAHRAMAN KARE: on üç katlı kule, vinçte asılı blok, gece şehri
        {"bayrak": "--payanda-ekran=kule"}, {"bekle": 26},
        {"kare": "01-kule"},
        # 2 · GÜNLÜK: işin başı — temel, şehir ve ay görünürken
        {"bayrak": "--payanda-ekran=gunluk"}, {"bekle": 20},
        {"kare": "02-gunluk"},
        # 3 · HEDEFLİ: hedef şeridi ve dokuz katlı kule
        {"bayrak": "--payanda-ekran=hedef"}, {"bekle": 20},
        {"kare": "03-hedefli"},
        # 4 · MENÜ: adı, sloganı ve üç kipi gösteren salon
        {"bayrak": "--payanda-ekran=salon"}, {"bekle": 20},
        {"kare": "04-menu"},
        # 5 · AYARLAR: reklamsız/veri toplamaz vaadi burada görünüyor
        # ⚠ DOKUNUŞLA DEĞİL BAYRAKLA. İlk yazımda görsel tabandan (810×1440)
        # ×4/3 ile türetilen (417, 1349) kullanıldı ve ARACIN KOPYA
        # DENETİMİ YAKALADI: 04 ile 05 aynı kare çıktı (fark 0,0001).
        # Cihazdaki düzen tabandan 55 px kaymış (AYARLAR gerçekte y≈1404);
        # türetilmiş koordinat sessizce boşluğa dokunuyordu. Bayrak yolu
        # koordinattan bağımsız olduğu için bu sınıf kusuru hiç üretmez.
        {"bayrak": "--payanda-ekran=ayarlar"}, {"bekle": 20},
        {"kare": "05-ayarlar"},
    ],
    # ── ilmek (2026-11-19) ────────────────────────────────────────────────
    # ⚠ TAMAMEN BAYRAK YOLU, HİÇ KOORDİNAT YOK. Payanda'nın künyesi
    # (yukarıda) türetilmiş koordinatın cihazda 55 px şaştığını ve aracın
    # kopya denetimine yakalandığını anlatıyor. Bu tarif o dersi baştan
    # uyguluyor: her kare bir QA bayrağıyla açılıyor, dolayısıyla DİLDEN
    # ve çözünürlükten bağımsız.
    #
    # Kare sırası mağazada okunacak sıraya göre: önce KURAL (oyunun tek
    # cümlesinin görünür olduğu an), sonra oynanış, sonra kipler.
    "ilmek": [
        # 1 · KURAL: dolu ama GİTMEYEN sıra, eksik ipliğin renginde nabız
        #     ve altında "SARI İPLİK eksik" yazısı. Oyunun tek cümlesi.
        {"bayrak": "--ilmek-ekran=tikali"}, {"bekle": 20},
        {"kare": "01-kural"},
        # 2 · BÖLÜM: kurulmuş tahta + hedef/hamle künyesi üst şeritte
        {"bayrak": "--ilmek-ekran=bolum"}, {"bekle": 20},
        {"kare": "02-bolum"},
        # 3 · SALON: ad, tek cümle, dokuma örneği ve üç kip
        {"bayrak": "--ilmek-ekran=salon"}, {"bekle": 20},
        {"kare": "03-salon"},
        # 4 · BÖLÜM SEÇİMİ: sekiz bölüm, açık/kilitli, hedef ve bütçe
        {"bayrak": "--ilmek-ekran=secim"}, {"bekle": 20},
        {"kare": "04-secim"},
        # 5 · AYARLAR: reklamsız/veri toplamaz vaadi ve ızgara seçeneği
        {"bayrak": "--ilmek-ekran=ayarlar"}, {"bekle": 20},
        {"kare": "05-ayarlar"},
    ],
    # ── bibo-dash ── beş karesinin BEŞİ de 2.06:1 idi, yani sıfır geçerli
    # görseli vardı. Hepsi yeniden çekiliyor; üstelik eskiler yeniden
    # tasarlanmadan önceki KART menüsünü gösteriyordu.
    "bibo-dash": [
        {"bekle": 30}, {"kare": "01-menu"},
        {"dokun": [435, 1412]}, {"bekle": 3}, {"kare": "02-karakterler"},
        # "GÜNLÜK KOŞU" bir PANEL AÇMIYOR, doğrudan koşu BAŞLATIYOR
        # (`main.gd` → `DSH_DAILY` geri çağrısı `start_run()` çağırıyor).
        # Bu yüzden eski `03-gunluk-kosu` karesi sıradan bir koşu karesiydi;
        # beş karenin üçü birbirinin benzeri çıkıyordu. Adım kaldırıldı,
        # takım dört AYRI kareye indi.
        {"dokun": [750, 1490]}, {"bekle": 2},
        {"dokun": [540, 1680]}, {"bekle": 12}, {"kare": "04-kosu"},
        # Türkçe tarifte ölçüldü: dokunuşsuz 14-16 saniye bekleme koşucunun
        # ömrünü (~25 sn) aşıyor ve kare "YERE ÇAKILDIN!" ölüm paneli
        # oluyor. Şerit değişimi koşuyu sürdürür.
        {"kaydir": [540, 1200, 820, 1200]}, {"bekle": 2},
        {"kaydir": [820, 1200, 300, 1200]}, {"bekle": 3},
        {"kare": "05-kosu-ilerisi"},
    ],
    # ── bibo-bash ── dört karesinin üçü geçersizdi, biri kalıyordu: Play en az
    # iki tane istiyor, yani oyun yayımlanamıyordu.
    "bibo-bash": [
        {"bekle": 32}, {"kare": "01-menu"},
        {"dokun": [320, 640]}, {"bekle": 4}, {"kare": "02-kostumler"},
        # KAPAT'ın yeri GÖZLE DEĞİL ÖLÇÜLEREK bulundu: panel açılış tween'i
        # duraklamış ağaçta donuyordu ve %88 ölçekte kalıyordu; çizildiği yer
        # ile dokunma alanı 56 px kayıyordu. Tween düzeltildi, konum yeniden
        # ölçüldü (sarı düğmenin piksel dikdörtgeni: x 780..1138, y 960..1048).
        {"dokun": [959, 954]}, {"bekle": 3},
        {"dokun": [1553, 913]}, {"bekle": 14}, {"kare": "03-arena"},
        # İki kare arasında ALTI SANİYE geçiyor ve hiçbir şey olmuyordu:
        # ikisinde de "YIKIM 0/8 · HYPE 0". Yani mağazada oyuncunun hiçbir
        # şey kırmadığı bir arena vardı. Oyun oynanmalı.
        # Ölçüldü: sol çubuk (288,822) · ZIPLA (1493,826) · YUMRUK (1749,826).
        {"kaydir": [288, 822, 288, 640, 1400]},
        {"dokun": [1749, 826]}, {"dokun": [1749, 826]}, {"dokun": [1749, 826]},
        {"kaydir": [288, 822, 430, 700, 1400]},
        {"dokun": [1749, 826]}, {"dokun": [1749, 826]}, {"dokun": [1749, 826]},
        {"dokun": [1493, 826]},
        {"dokun": [1749, 826]}, {"dokun": [1749, 826]},
        {"bekle": 3}, {"kare": "04-kaos"},
    ],
    # ── tek karesi geçersiz olan üç oyun ── eskisi siliniyor, yerine menü
    # karesi geliyor (00-device-* adları emülatörden alınmış 20:9 karelerdi).
    # ── DİL BAŞINA TAM TAKIM ───────────────────────────────────────────────
    # Depodaki karelerin neredeyse tamamı TÜRKÇEYDİ (card-royale'in sekizi de,
    # okey'in dördü de, aurora'nın onu da) ve hepsi tek klasörde duruyordu.
    # Varsayılan listeleme dili İngilizce olduğu için İngilizce mağazada
    # Türkçe arayüz görünüyordu. Bu tarifler İngilizce takımı üretiyor;
    # Türkçe olanlar `screenshots/tr/` altına taşındı ve duruyor.
    "aurora-2048": [
        # 26 sn yetmedi: 00-tahta.png SIÇRAMA EKRANINI yakaladı. Süre oyunun
        # açılış hızına göre değil, EN YAVAŞ açılışa göre verilmeli.
        {"bekle": 36}, {"kare": "00-tahta"},
        {"kaydir": [540, 1200, 540, 700]}, {"kaydir": [200, 1000, 880, 1000]},
        {"kaydir": [540, 1200, 540, 700]}, {"kaydir": [880, 1000, 200, 1000]},
        {"bekle": 1}, {"kare": "01-birlesme"},
        # TEMA düğmesi çentik payından sonra 513'ten 616'ya indi (ölçüldü:
        # 1080×1920 karesinde düğme satırı y=616'da). Eski koordinat boşluğa
        # dokunuyor ve "02-temalar" bir öncekinin neredeyse kopyası çıkıyordu.
        {"dokun": [731, 616]}, {"bekle": 2}, {"kare": "02-temalar"},
        # 2048 tahtası KENDİLİĞİNDEN ilerlemez: eski tarif tema panelini
        # açıp 10 saniye bekliyordu ve üçüncü kare ikincisinin aynısı
        # çıkıyordu (fark 0,0001). Panel kapatılır, tahta gerçekten oynanır.
        # ⚠ GERİ TUŞU DEĞİL: `{"geri": True}` paneli kapatmıyor, UYGULAMADAN
        # ÇIKIYOR — araç "ön planda değil, kare alınmadı" dedi ve dördüncü
        # kare hiç üretilemedi. Panelin kendi KAPAT düğmesi (754,1606).
        {"dokun": [754, 1606]}, {"bekle": 1},
        {"kaydir": [540, 1200, 540, 700]}, {"kaydir": [200, 1000, 880, 1000]},
        {"kaydir": [540, 700, 540, 1200]}, {"kaydir": [880, 1000, 200, 1000]},
        {"kaydir": [540, 1200, 540, 700]}, {"kaydir": [200, 1000, 880, 1000]},
        {"kaydir": [540, 700, 540, 1200]}, {"kaydir": [880, 1000, 200, 1000]},
        {"bekle": 2},
        {"kare": "03-ilerlemis-tahta"},
    ],
    # ── bibo-market ── DÖRT KARENİN ÜÇÜ AYNI, EL DEĞMEMİŞ TAHTAYDI ───────
    #
    # Eski tarif OYNA'ya basıp üç kez bekliyordu. Birleştirme oyununda tahta
    # kendiliğinden değişmez: üç kare de "GÜN 1 — MÜŞTERİ 0/5 · HAMLE 0"
    # gösteriyordu. Mağazada oyuncunun hiçbir şey yapmadığı bir tahta vardı.
    #
    # Tahta HER KOŞUDA RASTGELE kuruluyor (ölçüldü: en ile tr koşumunun
    # tahtaları 0,1116 farklı), bu yüzden "şu iki eşleşen ürünü üst üste
    # sürükle" diye SABİT koordinat yazılamaz. Çözüm düzen bağımsız:
    #   · "+ SANDIK" sabit bir düğme — yeni ürün döker, tahtayı değiştirir;
    #   · komşu hücre sürüklemeleri — eşleşenler birleşir, eşleşmeyen
    #     hiçbir şey yapmaz ve zarar vermez.
    # Izgara gerçek kareden ölçüldü: tahta x 70..1010, y 580..1400;
    # 7 sütun × 6 satır, hücre 134×137.
    "bibo-market": [
        {"bekle": 34}, {"kare": "00-dukkan"},
        {"dokun": [540, 1700]}, {"bekle": 10}, {"kare": "01-tezgah"},
        # "+ SANDIK" tarife KONULDU VE ÇIKARILDI: dokunuş doğru yere gidiyor
        # (merkez x=540; ilk yazımda 270 yazmıştım, o düğmenin sol kenarıydı)
        # ama hiçbir şey olmuyor — elmas 0 olduğu için düğme işlevsiz. Hiçbir
        # şey yapmayan adım tarifte durursa sonraki okuyan onu "çalışıyor"
        # sanır.
        {"birlestir": 6},
        {"bekle": 2}, {"kare": "02-gun"},
        # ÜÇÜNCÜ KARE AYNI TAHTA OLAMAZ: altı birleştirmeden sonra tahtada
        # eşleşen çift kalmıyor ve sonraki sürüklemeler hiçbir şey yapmıyor
        # (ölçüldü: 10 birleştirme daha, fark 0,0002). Yeni ürün üretmenin
        # yolu "+ SANDIK" ama o elmas istiyor ve elmas 0.
        # Bunun yerine ALBÜM açılıyor: menüde reklam edilen "24 zincir,
        # 240 ürün" koleksiyonu — hem bambaşka bir ekran hem de oyunun
        # derinliğini gösteren vitrin.
        {"dokun": [883, 1766]}, {"bekle": 4}, {"kare": "03-album"},
    ],
    "bibo-tumble": [
        {"bekle": 30}, {"kare": "00-sahne"},
        {"dokun": [345, 905]}, {"bekle": 12}, {"kare": "01-parkur"},
        {"bekle": 12}, {"kare": "02-parkur-ilerisi"},
        {"bekle": 12},
        {"kare": "03-parkur-sonu"},
    ],
    "okey-classic": [
        {"bekle": 32}, {"kare": "00-menu"},
        {"dokun": [960, 990]}, {"bekle": 14},
        # Temiz kurulumda 5 adımlık öğretici masayı KARARTIYOR; iki kare de
        # aynı kaplamayı gösteriyordu. Önce geçilir, sonra masa çekilir.
        {"dokun": [960, 540]}, {"dokun": [960, 540]}, {"dokun": [960, 540]},
        {"dokun": [960, 540]}, {"dokun": [960, 540]}, {"bekle": 3},
        {"kare": "01-masa"},
        # OYUNCU TAŞ ATMAZSA MASA DONAR. Durum çubuğu "SENİN SIRAN — taş at"
        # diyor ve oyun sırayı bekliyor; eski tarif yalnız bekliyordu, üç
        # kare de aynı masaydı. Istakadaki taşa TEK DOKUNUŞ onu atar
        # (`table_view._on_tile_input` → `main._on_tile`), sonra botlar
        # oynar ve masa değişir.
        # Istaka gerçek kareden ölçüldü: üst sıra y=760, alt sıra y=904;
        # taş merkezleri x = 600 · 700 · 800 · 900 · 1004 · 1104 · 1206.
        {"dokun": [600, 760]}, {"bekle": 7},
        {"dokun": [1013, 540]}, {"bekle": 2},   # yığından çek (masa ortası)
        {"dokun": [700, 760]}, {"bekle": 7},
        {"kare": "02-el"},
        {"dokun": [1013, 540]}, {"bekle": 2},
        {"dokun": [800, 904]}, {"bekle": 7},
        {"dokun": [1013, 540]}, {"bekle": 2},
        {"dokun": [900, 760]}, {"bekle": 8},
        {"kare": "03-tur"},
    ],
    # ── night-hunt ── DÖRT KARENİN ÜÇÜ AYNI ÖLÜM PANELİYDİ ───────────────
    #
    # Eski tarif yalnız bekliyordu: 30 sn → kare, +24 → kare, +20 → kare,
    # +20 → kare. Oyunun kendi künyesi bunun neden işe yaramadığını zaten
    # yazıyor (`touch_controls.gd`, 2026-09-24 ölçümü): dokunulmayan oyunda
    # 28. saniyede "AV BİTTİ". Son üç kare o ölüm panelinin aynısıydı ve
    # mağazada "DALGA 1 · PUAN 0" yazıyordu — oyuncunun anında öldüğünü
    # REKLAM EDEN bir set. Araç ölçüyü ve kenar yoğunluğunu geçirdi.
    #
    # Otomatik ateş `nisan_var`a bağlı: silah YALNIZ sağ yarıda parmak
    # TUTULURKEN ateş eder. `input tap` parmağı anında kaldırdığı için hiç
    # ateş edilmiyordu. `surukle` parmağı basılı tutar ve kare parmak
    # ekrandayken alınır — yani gerçekten OYNANAN bir an.
    #
    # Sağ bölge x > 1920 × 0,38 = 730. Sürüklemeler 1100..1750 arasında
    # kalıyor: hem sağ bölgenin içinde hem de ekran kenarından uzakta.
    # Oyun artık DONATIM ekranıyla açılıyor ve "AVA ÇIK"a basılana kadar
    # BEKLİYOR. Eski tarif bu ekranı bilmiyordu çünkü cihazdaki APK onu
    # bilmiyordu. Donatım ekranı iyi bir vitrin karesi: altı silahı, hasar/
    # menzil/atış-hızı sayılarını ve kilitli haritaları bir arada gösteriyor.
    "night-hunt": [
        {"bekle": 34}, {"kare": "00-donatim"},
        {"dokun": [1010, 990]}, {"bekle": 12}, {"kare": "01-av"},
        # Dalga arasında "YÜKSELİŞ — BİRİNİ SEÇ" ekranı oyunu DURDURUR. Kart
        # seçilmezse sonraki kareler aynı donmuş sahneyi gösterir — 01 ile 02
        # arasında puan değişmemesinin sebebi buydu (ölçüldü: fark 0,0086).
        # Orta kart seçilir, av sürer. Ekran yoksa dokunuş sağ (nişan)
        # bölgesine düşer ve zararsızdır.
        {"dokun": [960, 500]}, {"bekle": 22}, {"kare": "02-dalga"},
        {"dokun": [960, 500]}, {"bekle": 22}, {"kare": "03-gece"},
    ],
    "card-royale": [
        {"bekle": 30}, {"kare": "00-katalog"},
        # ── KOORDİNATLAR ÇENTİK PAYINDAN SONRA YENİDEN ÖLÇÜLDÜ ────────────
        # Eski değerler (540,460) ve (540,1470) idi. Hub içeriği çentik payı
        # kadar (bu cihazda 128 px) aşağı kayınca 460 artık kategori döşemesi
        # DEĞİL tema pili şeridine düşüyordu: araç "TAMAM" dedi ama kare
        # kategori yerine bir tema ipucunu, üçüncü kare de yanlış kategorinin
        # karuselini gösteriyordu. Ölçü doğruydu, İÇERİK yanlıştı — bu aracın
        # bilinen körlüğü (bkz. §88, §91).
        {"dokun": [540, 662]}, {"bekle": 3}, {"kare": "01-solitaire"},
        # PLAY kartın ALTINDA; kartın gövdesine dokunmak oyunu başlatmıyor.
        {"dokun": [540, 1580]}, {"bekle": 10}, {"kare": "02-klondike"},
        # Solitaire'de bekleme hamle üretmez: eski 02 ile 03 aynı dağıtımdı,
        # yalnız SÜRE 0:08 → 0:23 değişmişti (HAMLE 0). Destenin kendisi
        # (sol üst, 90,140) her dokunuşta kart açar — her dağıtımda geçerli,
        # rastgele dağıtıma bağlı değil. Sütun üstlerine dokunmak
        # oynanabilir kartları temele taşır.
        # Ölçüldü: deste (90,140); sütun x = 90 · 236 · 380 · 524 · 670 ·
        # 816 · 960, açık kartların y'si 380..530.
        {"dokun": [90, 140]}, {"bekle": 1},
        {"dokun": [90, 140]}, {"bekle": 1},
        {"dokun": [670, 424]}, {"bekle": 1},
        {"dokun": [90, 140]}, {"bekle": 1},
        {"dokun": [524, 460]}, {"bekle": 1},
        {"dokun": [960, 530]}, {"bekle": 1},
        {"dokun": [90, 140]}, {"bekle": 2},
        {"kare": "03-oynanis"},
    ],
}



## ── DİLE ÖZEL TARİF ────────────────────────────────────────────────────────
##
## Dokunma koordinatları DİLE BAĞLIDIR ve bunu ölçerek öğrendim: bibo-dash'in
## İngilizce tarifi Türkçe cihazda çalışmadı. Menü karesi alındı, sonraki dört
## dokunuş boşa gitti ve uygulama ön plandan düştü ("ön planda değil, kare
## alınmadı" ×4). Sebep basit: ikincil haplar metin genişliğinden ölçülüyor,
## "CHARACTERS" ile "KARAKTERLER" aynı yerde değil.
##
## Ders: mağaza tarifleri mümkün olduğunca DİLDEN BAĞIMSIZ ögelere dokunmalı
## (tam genişlikte OYNA barı gibi). Panel gezinmesi gerekiyorsa o dil için
## ayrı tarif yazılır — buradaki sözlük onun içindir.
TARIFLER_DIL: dict[str, dict[str, list[dict]]] = {
    "tr": {
        # Yalnız dilden bağımsız dokunuş: OYNA tam genişlikte dip barı.
        "bibo-dash": [
            {"bekle": 32}, {"kare": "01-menu"},
            {"dokun": [540, 1680]}, {"bekle": 12}, {"kare": "02-kosu"},
            # ÖLÇÜLDÜ: 01-menu ile 03-kosu-ilerisi BİREBİR AYNIYDI (0,0000).
            # Sebep bekleme değil ÖLÜM: koşucu yönlendirilmezse çarpıyor ve
            # oyun menüye dönüyor; üçüncü kare menünün kopyasıydı. Şerit
            # değiştirme kaydırmaları koşuyu sürdürür.
            {"kaydir": [540, 1200, 260, 1200]}, {"bekle": 3},
            {"kaydir": [260, 1200, 820, 1200]}, {"bekle": 3},
            {"kaydir": [820, 1200, 540, 1200]}, {"bekle": 2},
            {"kare": "03-kosu-ilerisi"},
            # ── DÖRDÜNCÜ KARE 16 SANİYE SONRA DEĞİL ───────────────────
            # 2026-10-15'te "koşu zaten ilerliyor" diye dokunuşsuz 16 saniye
            # bekleniyordu. 2026-11-08'de bakıldı: o kare **"YERE ÇAKILDIN!"**
            # ölüm paneliydi. Koşucu ~25 saniye yaşıyor (ölçüldü: SKOR 31 →
            # 123 → çarpma, SKOR 136). 16 saniye bu pencerenin dışına
            # düşüyor. Mağazada oyuncunun çakıldığını gösteren bir kare,
            # night-hunt'ın ölüm paneliyle aynı sınıf kusur.
            # Şerit değişimi + kısa bekleme: hâlâ farklı bölge, ama CANLI.
            {"kaydir": [540, 1200, 820, 1200]}, {"bekle": 2},
            {"kaydir": [820, 1200, 300, 1200]}, {"bekle": 3},
            {"kare": "04-bolge"},
        ],
    },
}


## ── BİRLEŞTİRME TAHTASI IZGARASI ──────────────────────────────────────────
##
## Birleştirme oyununun tahtası HER KOŞUDA RASTGELE kuruluyor, bu yüzden
## "şu iki hücreyi üst üste sürükle" diye sabit koordinat yazılamaz — yazılan
## tarif ilk koşumda çalışır, ikincisinde boş hücreyi boş hücreye sürükler ve
## kareler yine aynı çıkar. `birlestir` adımı bunun yerine O ANKİ EKRANI
## OKUR: dolu hücreleri renkten bulur, aralarında en çok benzeyen çifti
## seçer ve sürükler.
##
## Değerler gerçek 1080×1920 karesinden ölçüldü (2026-11-08).
IZGARA: dict[str, tuple[float, float, float, float, int]] = {
    #            sol    üst   hücre_en  hücre_boy  n×n
    "bibo-market": (62.0, 571.0, 134.4, 122.7, 7),
}


def gercek_surukle(x1: int, y1: int, x2: int, y2: int, adim: int = 12,
                   bekle_ms: int = 0) -> None:
    """BAS → n×HAREKET → BIRAK. `input swipe` DEĞİL.

    ── NEDEN swipe YETMİYOR ──────────────────────────────────────────────
    Depo bunu 2026-10-14'te bibo-market canlı oturumunda ölçmüş ve
    `oyna.py:surukle_yolu` künyesine yazmış: "`swipe` ile çekilen hiçbir ürün
    yerinden oynamadı — boş hücreye bile. Dokunuş aynı oyunda sorunsuz
    çalışıyordu." Yani olay oyuna ULAŞIYOR, sürükleme TANINMIYOR.

    Bu araç o dersi bilmiyordu ve `swipe` ile üç tur boyunca sıfır değişiklik
    üretti; tahtanın ızgarası doğru, eşleşen çiftler ekranda apaçık olduğu
    hâlde. Aynı ders iki araçta ayrı ayrı öğrenilmesin diye buraya da
    yazılıyor.
    """
    yol = [(round(x1 + (x2 - x1) * i / (adim - 1)),
            round(y1 + (y2 - y1) * i / (adim - 1))) for i in range(adim)]
    kom = [f"input motionevent DOWN {yol[0][0]} {yol[0][1]}"]
    kom += [f"input motionevent MOVE {x} {y}" for x, y in yol[1:-1]]
    if bekle_ms:
        kom.append(f"sleep {bekle_ms / 1000.0}")
    kom.append(f"input motionevent UP {yol[-1][0]} {yol[-1][1]}")
    kabuk("shell", "; ".join(kom))


def _hucre_merkez(oyun: str, c: int, r: int) -> tuple[int, int]:
    x0, y0, w, h, _ = IZGARA[oyun]
    return int(x0 + w * (c + 0.5)), int(y0 + h * (r + 0.5))


def _tahtayi_oku(oyun: str):
    """Ekranı çeker, hücre yamalarını ve doluluk oranlarını döndürür."""
    import colorsys
    from PIL import Image
    import io
    r = subprocess.run(["adb", *_hedef(), "exec-out", "screencap", "-p"], capture_output=True)
    im = Image.open(io.BytesIO(r.stdout)).convert("RGB")
    _, _, w, h, n = IZGARA[oyun]
    kenar = int(min(w, h) * 0.26)
    yama, dolu = {}, {}
    for c in range(n):
        for rr in range(n):
            x, y = _hucre_merkez(oyun, c, rr)
            y_ = im.crop((x - kenar, y - kenar, x + kenar, y + kenar)).resize((20, 20))
            yama[(c, rr)] = y_
            # Boş hücre koyu MAVİ; ürünler sarı/kırmızı/yeşil/beyaz.
            say = 0
            for pr, pg, pb in y_.getdata():
                hh, ss, vv = colorsys.rgb_to_hsv(pr / 255, pg / 255, pb / 255)
                if vv > 0.35 and (not (0.5 < hh < 0.7) or ss < 0.25):
                    say += 1
            dolu[(c, rr)] = say / 400.0
    return yama, dolu


def _yama_farki(a, b) -> float:
    A, B = list(a.getdata()), list(b.getdata())
    return sum(abs(x[i] - y[i]) for x, y in zip(A, B) for i in range(3)) / (len(A) * 3 * 255.0)


def birlestir_adimi(oyun: str, kere: int) -> None:
    import itertools
    if oyun not in IZGARA:
        print(f"    · {oyun} için ızgara tanımlı değil, `birlestir` atlandı")
        return
    for _ in range(max(1, kere)):
        yama, dolu = _tahtayi_oku(oyun)
        aday = [k for k, v in dolu.items() if v > 0.25]
        if len(aday) < 2:
            print("    · dolu hücre bulunamadı, birleştirme atlandı")
            return
        cift = min(itertools.combinations(aday, 2),
                   key=lambda k: _yama_farki(yama[k[0]], yama[k[1]]))
        a, b = _hucre_merkez(oyun, *cift[0]), _hucre_merkez(oyun, *cift[1])
        gercek_surukle(a[0], a[1], b[0], b[1], adim=14)
        time.sleep(1.4)


def kabuk(*args: str, sessiz: bool = True) -> str:
    r = subprocess.run(["adb", *_hedef(), *args], capture_output=True, text=True)
    if r.returncode != 0 and not sessiz:
        print("  adb hata:", r.stderr.strip()[:200])
    return r.stdout


def ekran_ayarla(en: int, boy: int) -> None:
    kabuk("shell", "wm", "size", f"{en}x{boy}")
    kabuk("shell", "wm", "density", str(YOGUNLUK))


def ekran_sifirla() -> None:
    kabuk("shell", "wm", "size", "reset")
    kabuk("shell", "wm", "density", "reset")


def ayrinti_orani(yol: pathlib.Path) -> float:
    """Karede NE KADAR İÇERİK var — kenar yoğunluğu, 0..1.

    Açılış (splash) ekranı tek renkli bir zemin üstünde küçük bir simgedir:
    kenar yoğunluğu ~%1,3. Gerçek oynanış karesi %10-20 arasında çıkar.
    """
    from PIL import Image, ImageFilter
    im = Image.open(yol).convert("L").resize((200, 200))
    h = im.filter(ImageFilter.FIND_EDGES).crop((2, 2, 198, 198)).histogram()
    return sum(h[18:]) / sum(h)


## Bu eşiğin ALTI "içerik yok" sayılır. Ölçüldü (2026-10-15, 32 kare):
## açılış ekranları %1,27-1,44 · gerçek oynanış %10,79-20,11. Eşik ikisinin
## ortasında değil, AÇILIŞ TARAFINA yakın konuldu — amaç gerçek kareyi
## yanlışlıkla reddetmek değil, boş kareyi yakalamak.
ASGARI_AYRINTI = 0.04


def kare_al(hedef: pathlib.Path, bekle_sn: float = 10.0, deneme: int = 6) -> bool:
    """Kare alır ve İÇERİK DENETİMİNDEN geçirir.

    ── NEDEN İÇERİK DENETİMİ VAR ─────────────────────────────────────────
    2026-10-15'te bu araçla 32 Türkçe kare çekildi ve **14'ü açılış
    ekranıydı** — üç oyunun (bash, market, tumble) karelerinin TAMAMI.
    Soğuk açılmış emülatörde ağır 3B oyunlar tarifteki 30 saniyede
    yüklenmiyordu; araç yüklenme ekranını kaydetti, "✓ 1080×1920" yazdı
    ve `tools/qa/magaza.py` kapısı "0 eksik · 0 uyarı" dedi.
    
    Kapı ölçüyü ve SAYIYI denetliyordu, karenin bir şey GÖSTERİP
    göstermediğini değil. Bu deponun en pahalı kusur sınıfı: ölçülen şey
    ile önemsenen şeyin ayrışması.
    
    Üstelik eski (iyi) kareler `_eski/` altına alınmıştı — yani araç
    çalışan bir seti bozup yerine boş kare koyabiliyordu.
    
    Artık boş kare GEÇMEZ: beklenir, yeniden denenir, hâlâ boşsa
    `False` döner ve çağıran bunu hata olarak bildirir.
    """
    import time as _t
    for d in range(deneme):
        r = subprocess.run(["adb", *_hedef(), "exec-out", "screencap", "-p"], capture_output=True)
        if r.returncode != 0 or len(r.stdout) < 1000:
            return False
        hedef.parent.mkdir(parents=True, exist_ok=True)
        hedef.write_bytes(r.stdout)
        a = ayrinti_orani(hedef)
        if a >= ASGARI_AYRINTI:
            return True
        if d < deneme - 1:
            print("    · içerik yok (ayrıntı %%%.2f) — %.0f sn daha beklenip yeniden denenecek"
                  % (a * 100, bekle_sn))
            _t.sleep(bekle_sn)
    hedef.unlink(missing_ok=True)   # boş kareyi BIRAKMA
    print("    ✗ %s — oyun yüklenmedi, kare içeriksiz (ayrıntı <%%%.0f)"
          % (hedef.name, ASGARI_AYRINTI * 100))
    return False


def olcu_gecerli(yol: pathlib.Path) -> tuple[bool, str]:
    """Kapının kullandığı ölçütün AYNISI (`release_gate._resim_bilgi`).

    Aynı kuralı iki yere yazmak, birinin gevşemesi demek. Burada yalnız
    üretilen karenin hemen doğrulanması için tekrarlanıyor; yetkili denetim
    kapıdaki.
    """
    ham = yol.read_bytes()
    if ham[:8] != b"\x89PNG\r\n\x1a\n":
        return False, "PNG değil"
    en = int.from_bytes(ham[16:20], "big")
    boy = int.from_bytes(ham[20:24], "big")
    uzun, kisa = max(en, boy), min(en, boy)
    if kisa < 320 or uzun > 3840:
        return False, f"{en}×{boy} — kenar 320–3840 dışında"
    if uzun > kisa * 2:
        return False, f"{en}×{boy} — en/boy {uzun / kisa:.2f}:1 > 2.00:1"
    return True, f"{en}×{boy}"


def apk_kur(oyun: str) -> bool:
    """Oyunu dışa aktarıp cihaza kurar.

    ── NEDEN ARAÇ BUNU KENDİ YAPIYOR ─────────────────────────────────────
    2026-11-08'de bulundu: emülatördeki APK'ler HAFTALARCA eskiydi. night-hunt
    kaynakta artık "DONATIM — İKİ SİLAH SEÇ" ekranıyla açılıyor; cihazdaki
    derleme o ekranı hiç bilmiyordu ve doğrudan ava başlayıp 28. saniyede
    ölüyordu. Yani bu araç günlerce **oyunun eski bir sürümünün** karesini
    çekip mağaza klasörüne yazdı, kapı da "TAMAM" dedi.

    Bu, aracın künyesindeki "BAYATLAMA" kusurunun bir katman AŞAĞISI: kare
    tazeydi, APK bayattı. Kareyi tazelemek APK bayatken hiçbir şey çözmez.
    Bu yüzden kurulum artık çekimin parçası; atlanması `--kurma` ile AÇIKÇA
    istenmeli.
    """
    apk = pathlib.Path("/Volumes/ZA/.umuty-qa/apk") / f"{oyun}.apk"
    apk.parent.mkdir(parents=True, exist_ok=True)
    godot = pathlib.Path.home() / ".local/bin/godot"
    print(f"  · dışa aktarılıyor ({oyun})…")
    r = subprocess.run([str(godot), "--headless", "--path", str(KOK / "games" / oyun),
                        "--export-debug", "Android Debug", str(apk)],
                       capture_output=True, text=True, timeout=900)
    if not apk.is_file() or apk.stat().st_size < 1_000_000:
        print(f"  ✗ {oyun} — dışa aktarma başarısız:\n{r.stdout[-600:]}{r.stderr[-600:]}")
        return False
    # ⚠ DIŞA AKTARMA DAKİKALAR SÜRÜYOR VE O SIRADA adb SUNUCUSU ÖLEBİLİR.
    # Ölçüldü (2026-11-19, payanda): export bitince `adb install` "daemon
    # not running; starting now" + "device offline" verdi, araç "kurulum
    # başarısız" deyip çıktı — oysa emülatör ayaktaydı, yalnız yeni
    # başlayan adb sunucusu cihazı henüz ÇEVRİMİÇİ görmemişti. Kurulumdan
    # önce cihazın hazır olması BEKLENİYOR; beklemeden verilen karar,
    # ortada olmayan bir kusuru rapor ediyordu.
    subprocess.run(["adb", "wait-for-device"], capture_output=True,
                   text=True, timeout=180)
    for _ in range(30):
        h = subprocess.run(["adb", "shell", "getprop", "sys.boot_completed"],
                           capture_output=True, text=True, timeout=30)
        if h.stdout.strip() == "1":
            break
        time.sleep(2)
    r2 = subprocess.run(["adb", "install", "-r", "-d", str(apk)],
                        capture_output=True, text=True, timeout=600)
    # ── İMZA ÇAKIŞMASI: ÖNCE KALDIR ──────────────────────────────────────
    # Cihazda YAYIN derlemesi duruyorsa (başka anahtarla imzalı) hata ayıklama
    # APK'si `INSTALL_FAILED_UPDATE_INCOMPATIBLE` ile reddedilir. 2026-11-08'de
    # yayın denemesi yapıldıktan sonra mağaza çekimi tam bu yüzden düştü.
    # Kaldırmak oyuncu verisini de siler — burada zararsız, çünkü tarif zaten
    # `pm clear` yapıyor.
    if "INSTALL_FAILED_UPDATE_INCOMPATIBLE" in (r2.stdout + r2.stderr):
        print("  · imza çakışması — eski paket kaldırılıyor")
        subprocess.run(["adb", "uninstall", PAKET[oyun]],
                       capture_output=True, text=True, timeout=300)
        r2 = subprocess.run(["adb", "install", "-r", "-d", str(apk)],
                            capture_output=True, text=True, timeout=600)
    if "Success" not in r2.stdout:
        print(f"  ✗ {oyun} — kurulum başarısız: {r2.stdout.strip()[:200]}{r2.stderr.strip()[:200]}")
        return False
    print(f"  · kuruldu ({apk.stat().st_size // 1_000_000} MB)")
    return True


def oyunu_kos(oyun: str, adimlar: list[dict], kuru: bool, dil: str) -> int:
    paket = PAKET[oyun]
    hedef_dizin = KOK / "games" / oyun / "store" / "screenshots" / dil
    if kuru:
        for a in adimlar:
            print("   ", json.dumps(a, ensure_ascii=False))
        return 0

    # ── `monkey` İLE BAŞLATMA GÜVENİLİR DEĞİL ─────────────────────────────
    # Android 16 imajında `monkey` çıkış kodu -5 ile ölüyor ve hiçbir şey
    # başlatmıyor. İlk koşumda bunu fark etmedim: araç kare aldı, ölçüyü
    # doğruladı ve "TAMAM" dedi — ama karelerin İÇİNDE ekranda ne varsa o
    # vardı. bibo-dash'in "01-menu.png" dosyasına bibo-bash'in kostüm paneli
    # yazılmıştı. Ölçüsü geçerliydi, içeriği tamamen yanlıştı.
    #
    # Doğru yol `am start` + etkinliği sistemden SORMAK: etkinlik adı
    # `GodotAppLauncher` (sabit yazılan `GodotApp` dışa aktarılmamış, izin
    # hatası veriyor).
    # ── KLASÖRÜ ARAÇ SAHİPLENİR: ESKİ KARELER KENARA ALINIR ───────────────
    #
    # BULUNDU (2026-09-25): `store/screenshots/tr/` altında taze ve BAYAT
    # kareler yan yana duruyordu. aurora'da 4 Temmuz tarihli sekiz dosya —
    # yani 1 Ağustos'taki insan-karakter geçişinden ÖNCE çekilmiş, artık var
    # olmayan bir oyunu gösteren kareler. Altı oyunda aynı durum.
    #
    # Kapı yalnız "en az iki geçerli ÖLÇÜ var mı" diye bakıyor; içeriğin
    # güncel olup olmadığını göremiyor. Karışık klasör, mağazaya eski oyunun
    # resmini göndermenin en kolay yolu.
    #
    # Silmek yerine `_eski/<dil>/` altına taşınır: geri dönülebilir kalsın,
    # ama yayına giden klasörde yalnız BU KOŞUMUN ürettiği kareler olsun.
    if hedef_dizin.is_dir():
        arsiv = hedef_dizin.parent / "_eski" / dil
        arsiv.mkdir(parents=True, exist_ok=True)
        tasinan = 0
        for eski_kare in sorted(hedef_dizin.glob("*.png")):
            hedef_yol = arsiv / eski_kare.name
            if hedef_yol.exists():
                hedef_yol.unlink()
            eski_kare.rename(hedef_yol)
            tasinan += 1
        if tasinan:
            print(f"  · {tasinan} eski kare `_eski/{dil}/` altına alındı")

    kabuk("shell", "am", "force-stop", paket)
    kabuk("shell", "pm", "clear", paket)
    etkinlik = kabuk("shell", "cmd", "package", "resolve-activity", "--brief",
                     "-c", "android.intent.category.LAUNCHER",
                     paket).strip().splitlines()
    hedef = etkinlik[-1].strip() if etkinlik else ""
    if "/" not in hedef:
        print(f"  ✗ {oyun} — başlatılacak etkinlik bulunamadı")
        return 1
    # ── `--magaza-kare`: YER TUTUCULARI SUSTUR ────────────────────────────
    #
    # Mağaza kareleri hata ayıklama derlemesinden alınıyor ve reklam yer
    # tutucusu TAM DA orada çiziliyor (`ad_bus.gd`). okey'in dört karesinin
    # üçünde masanın üstünde "REKLAM" yazan gri bir kutu vardı — yayın
    # sürümünde var olmayan bir şey. Godot Android bu ekstrayı komut satırı
    # olarak okur; bayrak yalnız hata ayıklama derlemesinde etkilidir.
    # ── QA BAYRAKLARI: İŞARET DOSYASI ────────────────────────────────────
    #
    # ÖLÇÜLDÜ (2026-11-08): `am start --esa command_line_args` ekstrası Godot
    # Android'e HİÇ ULAŞMIYOR. Oyuna sonda konup logcat okundu — üç anahtar da
    # (command_line_args / command_line_params / command_line) denendi ve
    # `OS.get_cmdline_args()` her seferinde yalnız dışa aktarma ön ayarının
    # gömülü argümanını verdi. Ortam değişkeni de geçmiyor. Yani depodaki
    # bütün QA kancaları cihazda ölüydü.
    #
    # Hata ayıklama derlemesi `run-as` ile yazılabildiği için bayraklar
    # `user://.qa_bayrak` dosyasına konuyor. `pm clear` dosyayı sildiği için
    # SIRA ÖNEMLİ: temizle → yaz → başlat.
    #
    # `adb shell` AYRI argümanları tırnaklarını kaybederek birleştirir: komut
    # tek dize olarak geçmezse `sh -c` yalnız ilk kelimeyi görür ve
    # "mkdir: Needs 1 argument" ile sessizce başarısız olur (ölçüldü).
    bayraklar = ",".join(["--magaza-kare"] + EK_BAYRAK.get(oyun, []))
    kabuk("shell", f"run-as {paket} sh -c "
                   f"'mkdir -p files && printf %s \"{bayraklar}\" > files/.qa_bayrak'")
    # ── KAYIT TOHUMU (varsa) ─────────────────────────────────────────────
    tohum = KAYIT_TOHUMU.get(oyun)
    if tohum:
        import json as _json
        kayit_ad = {"bibo-market": "bibo_market.save"}.get(oyun, "")
        if kayit_ad:
            icerik = _json.dumps(tohum).replace("'", "'\\''")
            kabuk("shell", f"run-as {paket} sh -c "
                           f"'mkdir -p files && printf %s '\\''{icerik}'\\'' "
                           f"> files/{kayit_ad}'")
            okunan = kabuk("shell", f"run-as {paket} cat files/{kayit_ad}").strip()
            if not okunan.startswith("{"):
                print(f"  ✗ {oyun} — kayıt tohumu yazılamadı (okunan: {okunan[:60]!r})")
                return 1
            print(f"  · kayıt tohumlandı ({len(tohum)} anahtar)")

    yazildi = kabuk("shell", f"run-as {paket} cat files/.qa_bayrak").strip()
    if yazildi != bayraklar:
        # Sessizce başarısız olursa kareler yine eski kusurlu hâlini gösterir
        # ve kimse fark etmez — bu yüzden doğrulanıyor.
        print(f"  ✗ {oyun} — QA bayrağı yazılamadı (okunan: {yazildi!r})")
        return 1
    kabuk("shell", "am", "start", "-n", hedef)

    def _bayrak_yaz(ekler: list[str]) -> bool:
        """QA bayrağını yaz ve YAZILDIĞINI DOĞRULA."""
        b = ",".join(["--magaza-kare"] + ekler)
        kabuk("shell", f"run-as {paket} sh -c "
                       f"'mkdir -p files && printf %s \"{b}\" > files/.qa_bayrak'")
        return kabuk("shell", f"run-as {paket} cat files/.qa_bayrak").strip() == b

    hata = 0
    suren: list[subprocess.Popen] = []   # arka planda süren sürüklemeler
    for a in adimlar:
        if "bekle" in a:
            time.sleep(float(a["bekle"]))
        elif "bayrak" in a:
            # ── TEK KOŞUDA BİRDEN ÇOK ÖLÇÜM EKRANI ───────────────────────
            # ⚠ NEDEN GEREKLİ: bazı oyunlarda iyi görünen bir kareye
            # DOKUNARAK ulaşmak mümkün değil. Payanda'da mağaza karesinin
            # göstermesi gereken şey ON ÜÇ KATLIK bir kule; oraya varmanın
            # tek yolu on üç kez DOĞRU ZAMANDA dokunmak ve adb gecikmesiyle
            # bu yapılamıyor (ölçüldü: kör ritimle KAT 2'de devriliyor,
            # kare "DEVRİLDİ" paneli oluyor).
            #
            # Oyunun kendi ölçüm kancası (`qa_ekran`) o durumu zaten
            # kurabiliyor; eksik olan, bayrağı KOŞU ORTASINDA değiştirip
            # uygulamayı yeniden başlatabilmekti. Hile değil: kurulan
            # durum, elle oynayarak ulaşılabilir bir durumdur.
            ekler = a["bayrak"]
            if isinstance(ekler, str):
                ekler = [ekler]
            if not _bayrak_yaz(list(ekler)):
                print(f"  ✗ {oyun} — koşu ortasında QA bayrağı yazılamadı")
                hata += 1
                break
            kabuk("shell", "am", "force-stop", paket)
            time.sleep(1.0)
            kabuk("shell", "am", "start", "-n", hedef)
        elif "surukle" in a:
            x1, y1, x2, y2, ms = a["surukle"]
            # BAS/HAREKET/BIRAK (bkz. `gercek_surukle`); arka planda koşar ki
            # kare parmak EKRANDAYKEN alınabilsin.
            yol = [(round(x1 + (x2 - x1) * i / 13), round(y1 + (y2 - y1) * i / 13))
                   for i in range(14)]
            kom = [f"input motionevent DOWN {yol[0][0]} {yol[0][1]}"]
            for x, y in yol[1:-1]:
                kom.append(f"input motionevent MOVE {x} {y}")
                kom.append(f"sleep {ms / 1000.0 / 14.0:.3f}")
            kom.append(f"input motionevent UP {yol[-1][0]} {yol[-1][1]}")
            suren.append(subprocess.Popen(["adb", "shell", "; ".join(kom)],
                                          stdout=subprocess.DEVNULL,
                                          stderr=subprocess.DEVNULL))
            time.sleep(0.35)   # parmağın inmesi ve oyunun tepki vermesi için
        elif "dokun" in a:
            x, y = a["dokun"]
            kabuk("shell", "input", "tap", str(x), str(y))
            time.sleep(0.8)
        elif "geri" in a:
            kabuk("shell", "input", "keyevent", "4")
            time.sleep(0.8)
        elif "birlestir" in a:
            birlestir_adimi(oyun, int(a["birlestir"]))
        elif "kaydir" in a:
            k = a["kaydir"]
            x1, y1, x2, y2 = k[:4]
            sure = k[4] if len(k) > 4 else 140
            kabuk("shell", "input", "swipe", str(x1), str(y1), str(x2), str(y2), str(sure))
            time.sleep(0.7)
        elif "kare" in a:
            # İlk açılışta sistemin "Viewing full screen" onayı oyunun üstüne
            # biniyor; kapatılmazsa her kare o pencereyi gösterir.
            if "ImmersiveModeConfirmation" in kabuk("shell", "dumpsys", "window"):
                kabuk("shell", "input", "tap", "925", "600")
                time.sleep(3)
            # OYUN GERÇEKTEN ÖNDE Mİ? Değilse kare ekranda ne varsa onu alır
            # ve araç "geçerli ölçü" diye onaylar. Bir kez başıma geldi.
            odak = kabuk("shell", "dumpsys", "window")
            if paket not in odak.split("mCurrentFocus")[-1][:200]:
                print(f"  ✗ {a['kare']} — {paket} ön planda değil, kare alınmadı")
                hata += 1
                continue
            yol = hedef_dizin / f"{a['kare']}.png"
            if not kare_al(yol):
                print(f"  ✗ {a['kare']} — kare alınamadı")
                hata += 1
                continue
            ok, not_ = olcu_gecerli(yol)
            print(f"  {'✓' if ok else '✗'} {a['kare']}.png  {not_}")
            if not ok:
                hata += 1
    for pr in suren:
        try:
            pr.wait(timeout=20)
        except subprocess.TimeoutExpired:
            pr.kill()
    kabuk("shell", "am", "force-stop", paket)

    # ── ÜÇÜNCÜ ÖLÇÜT: SETTE AYNI KARE OLMAMALI ────────────────────────────
    #
    # Ölçü ve "içerik var mı" denetimleri yeşilken 14 setin 8'i kullanılamaz
    # kare içeriyordu (2026-11-08 taraması): night-hunt'ın dördünün ÜÇÜ aynı
    # ölüm paneli, bibo-market'in dördünün ÜÇÜ aynı tezgâh. Kenar yoğunluğu
    # ölüm panelini de "içerik" sayar — ölçüt karenin DOLU olmasına bakıyordu,
    # FARKLI olmasına değil. Denetim burada, üretimin hemen yanında duruyor ki
    # kusurlu set diske yazılıp unutulmasın.
    from kare_benzerlik import set_denetle          # noqa: E402
    for benzer in set_denetle(hedef_dizin):
        print(f"  ✗ {benzer}")
        hata += 1
    return hata


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--oyun", default="")
    ap.add_argument("--dil", default="en",
                    help="kareler `store/screenshots/<dil>/` altına yazılır. "
                         "Play kareleri DİL BAŞINA alır ve varsayılan listeleme "
                         "dili İngilizce; cihazın dili de bu olmalı.")
    ap.add_argument("--kuru", action="store_true", help="çekme, yalnız planı yaz")
    ap.add_argument("--kurma", action="store_true",
                    help="APK'yi yeniden dışa aktarıp kurma (BAYAT DERLEMEDEN "
                         "kare çekme riskini kabul ediyorsun demektir)")
    a = ap.parse_args()

    if not TARIFLER:
        print("[mağaza-kare] tarif yok — TARIFLER sözlüğü boş.")
        print("[mağaza-kare] Bu bir başarı değil: çekilecek bir şey tanımlanmamış.")
        return 1

    tarif_kaynagi = dict(TARIFLER)
    tarif_kaynagi.update(TARIFLER_DIL.get(a.dil, {}))
    secili = {k: v for k, v in tarif_kaynagi.items()
              if not a.oyun or a.oyun.lower() in k.lower()}
    if not secili:
        print(f"[mağaza-kare] `--oyun {a.oyun}` hiçbir tarifle eşleşmedi.")
        return 1

    if not a.kuru:
        cihaz = kabuk("devices").strip().splitlines()[1:]
        if not any("\tdevice" in c for c in cihaz):
            print("[mağaza-kare] bağlı cihaz yok (adb devices).")
            return 1
        # ── CİHAZ DİLİ `--dil` İLE UYUŞUYOR MU ───────────────────────────
        #
        # Oyunların hepsi kayıtlı tercih yoksa `OS.get_locale_language()`
        # okuyor ve tarif `pm clear` yaptığı için kayıt hep boş — yani
        # arayüzün dilini CİHAZ belirliyor. `--dil en` verip cihazı Türkçe
        # bırakmak, Türkçe kareleri `en/` klasörüne yazar. Bu sessiz ve
        # pahalı bir hatadır: Play'in VARSAYILAN listeleme dili İngilizce,
        # yani mağazada yanlış dil görünür ve ölçü denetimi bunu göremez.
        cihaz_dil = kabuk("shell", "getprop", "persist.sys.locale").strip() \
            or kabuk("shell", "getprop", "ro.product.locale").strip()
        if cihaz_dil and not cihaz_dil.lower().startswith(a.dil.lower()):
            print(f"[mağaza-kare] ✗ CİHAZ DİLİ {cihaz_dil!r}, istenen `--dil "
                  f"{a.dil}`. Kareler yanlış dilde çıkardı; çekim yapılmadı.")
            print("[mağaza-kare]   Emülatörde değiştirmek için:")
            print(f"[mağaza-kare]     adb root && adb shell setprop "
                  f"persist.sys.locale {a.dil}-US && adb shell "
                  f"'setprop ctl.restart zygote'")
            return 1
        ekran_ayarla(*DIKEY)
        print(f"[mağaza-kare] ekran {DIKEY[0]}×{DIKEY[1]} (9:16) yapıldı")

    toplam = 0
    try:
        for oyun, adimlar in secili.items():
            print(f"[mağaza-kare] {oyun}")
            if not a.kuru and not a.kurma and not apk_kur(oyun):
                toplam += 1
                continue
            toplam += oyunu_kos(oyun, adimlar, a.kuru, a.dil)
    finally:
        if not a.kuru:
            ekran_sifirla()
            print("[mağaza-kare] ekran ölçüsü sıfırlandı")

    if toplam:
        print(f"[mağaza-kare] {toplam} kare geçersiz -> HATA")
        return 1
    print("[mağaza-kare] tüm kareler Play ölçütlerini geçti -> TAMAM")
    return 0


if __name__ == "__main__":
    sys.exit(main())
