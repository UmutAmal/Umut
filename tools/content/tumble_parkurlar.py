#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-tumble PARKUR ÜRETECİ — 40 → 320 (32 dünya × 10).

═══════════════════════════════════════════════════════════════════════════
ELLE YAZILMIŞ 40 PARKUR DOKUNULMADAN KORUNUR
═══════════════════════════════════════════════════════════════════════════

`elle: true` işaretli kayıtlar hiç değiştirilmez. Onlar oyunun ilk dört
dünyasını kuran ve zorluk eğrisini tanımlayan asıl tasarımdır; üretilmiş
parkurla değiştirmek kaliteyi düşürürdü.

═══════════════════════════════════════════════════════════════════════════
YAPI ELLE YAZILMIŞ PARKURLARDAN ÖĞRENİLDİ — UYDURULMADI
═══════════════════════════════════════════════════════════════════════════

40 parkur çözümlendi ve şu kurallar çıkarıldı:
  · platform sayısı 6-12, aralık 6-11 m
  · yükseklik 0,0-2,0 arası; ardışık iki platform arası fark ≤1,4
    (daha fazlası zıplama menzilini aşar)
  · genişlik 4,5-10,0
  · `crates` platform aralarına konur, platformun ÜSTÜNE değil
  · finish = son platform x + ~7
  · gold ≈ finish/5, silver ≈ finish/3,7

═══════════════════════════════════════════════════════════════════════════
BOŞLUK KURALLARI ZORUNLU — AŞILAN BOŞLUK PARKURU OYNANAMAZ YAPAR
═══════════════════════════════════════════════════════════════════════════

`player_tumble.gd` ölçülmüş menzilleri kaydediyor:
    normal ≤2,85 · buz ≤4,0 · konveyör+ ≤4,6 · konveyör− ≤1,0 · trambolin ≤7,0

Üreteç her ardışık platform çiftinin boşluğunu ZEMİN TÜRÜNE göre denetler ve
aşan parkuru reddeder. Bu, bibo-bash'te 6 görevin matematiksel olarak
kazanılamaz çıkmasının bibo-tumble karşılığıdır — orada test sonradan
yazılmıştı, burada üretim anında yakalanıyor.

═══════════════════════════════════════════════════════════════════════════
HER PARKUR BİR ŞAKA KURULUMU (plan §5.2 madde 7)
═══════════════════════════════════════════════════════════════════════════

Her üretilmiş parkur `beklenen_tur` alanı taşır: tasarımcı "bu parkur şu
düşüşü üretiyor" der. Zemin karışımı o türü GERÇEKTEN olası kılacak biçimde
seçilir; test dağılımı ölçer.
"""
import json, os, sys, collections

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "bibo-tumble"))
YOL = os.path.join(KOK, "data", "content", "parkurlar.json")

## ── TAVANLAR BELGEDEN DEĞİL, ELLE YAZILMIŞ PARKURLARDAN ÖĞRENİLDİ ─────────
##
## İlk sürüm `player_tumble.gd`'de belgelenen menzilleri kullandı
## (normal 2,85 · buz 4,0 · trambolin **7,0** …). Üretilen parkurlar kuralı
## geçti ama `course_bot` 40. kursta **13 kez düşüp takıldı**.
##
## Sebep: belgelenen menzil "MÜMKÜN OLAN"ı söylüyor, elle yazılmış parkurlar
## ise "TASARLANAN"ı. İkisi çok farklı çıktı — 40 parkurun 251 boşluğu ölçüldü:
##
##     normal  maks 4,75 · medyan 2,75      (belge 2,85 diyordu — daha CÖMERT)
##     b       maks 3,25 · medyan 2,00      (belge 7,00 diyordu — çok CÖMERT!)
##     c       maks 2,50 · medyan 1,25
##     cv      maks 5,25 · medyan 4,25
##     i       maks 4,50 · medyan 3,50
##     w       maks 5,50 · medyan 5,00
##
## Trambolin farkı çarpıcı: pad YUKARI fırlatır, YATAY menzil kazandırmaz.
## Belgedeki 7,0 "bir trambolinden ne kadar uzağa uçabilirsin" sorusunun
## cevabı; tasarımcı ise ondan sonra 2 m'lik boşluk koymuş.
##
## Ders: ölçülebilir bir gerçek varken belgeye güvenme — belge niyeti,
## veri uygulamayı anlatır.
# ── KOORDİNAT KONVANSİYONU (bu dosyanın en pahalı dersi) ───────────────────
# Platform satırı [x, y, w] biçiminde ve **x SOL KENARDIR**, merkez değil.
# Oyun tarafında kanıtı tek satır — main.gd `_platform()`:
#     body.position = Vector3(x + w * 0.5, y - 0.4, 0.0)
# Kutu gövdenin merkezinde durduğu için platform [x, x+w] aralığını kaplar.
# `_ground_y_at()` ve `course_bot`'un `_ground_at()` fonksiyonları da aynı
# aralığı kullanıyor: oyun kendi içinde TUTARLI.
#
# İlk üretici sürümü x'i MERKEZ sandı. Sonuç sessiz bir kaymaydı:
#     üreticinin doğruladığı boşluk = b0 - b2/2 - a0 - a2/2
#     oyunun kurduğu gerçek boşluk  = b0 - a0 - a2
#     fark                          = (b2 - a2) / 2
# Yani sonraki platform genişledikçe gerçek boşluk, doğrulanan boşluktan
# BÜYÜK oluyordu — 4,5-10,0 m genişlik bandında 2,75 m'ye kadar. Üretici
# "hepsi menzil içinde" diye rapor ederken bot atlanamayan boşluğa düşüyordu.
#
# Ders: bir üretici tükettiği motorun konvansiyonunu VARSAYAMAZ. Üretilen
# veriyi okuyan kodu aç ve koordinatın nereye oturduğunu gözünle gör.

# ── MENZIL: elle yazılmış 40 parkurdan ÖLÇÜLDÜ ─────────────────────────────
# Bu tablonun ilk sürümü de merkez konvansiyonuyla öğrenilmişti, yani yanlış
# bir ölçekten türemişti. Doğru konvansiyonla yeniden ölçülen tavanlar
# (n = 271 boşluk, elle yazılıp oynanmış parkurlar):
#
#   tür       n     medyan   maks     eski (yanlış) tavan
#   normal    122    2,50     4,00     4,00
#   b         19     2,50     3,50     2,75   ← fazla dardı
#   c         35     1,50     2,50     2,25
#   cv+       17     4,30     4,50     4,75
#   cv-       8      0,95     1,00     1,00
#   i         29     4,00     4,00     4,00
#   w         21     2,50     2,50     5,00   ← İKİ KATI fazla genişti
#
# `w` (çark) satırı en tehlikelisiydi: üretici 5,00 m'lik boşluğa izin
# veriyordu, oysa tasarımcının elinden 2,50 m'nin üstü hiç çıkmamış.
# Çark üstünde oyuncu zaten savruluyor; menzili tavandan almak orada
# atlayışı kumara çeviriyor.
MENZIL = {"": 4.00, "i": 4.00, "cv+": 4.50, "cv-": 1.00, "b": 3.50,
          "c": 2.50, "w": 2.50, "m": 3.00}

# ── BOŞLUK ARTIK TABLODAN DEĞİL, ZIPLAMA YAYINDAN ÇIKIYOR ─────────────────
# Yukarıdaki MENZIL tablosu tür başına TEK bir tavan veriyordu ve bu yanlıştı:
# atlanabilir boşluk yalnız zemin türüne değil, YÜKSEKLİK FARKINA da bağlı.
# Yukarı atlayış yayın inişini erkene çeker, aşağı atlayış geciktirir.
#
# 320 üretilmiş parkurun 164'ü botla tarandı ve hata deseni tek tipti:
#   157/157 düşüş, indiği platformun sol kenarından 0,0-0,4 m içeride.
# Yani boşluklar "biraz geniş" değildi; yay tam dudağa yetişiyor, oyuncu
# platformun üstüne değil YAN YÜZÜNE çarpıp kayıyordu. Bir boşluk kuralı
# "atlanabilir mi" diye sormalı değil, "NEREYE iner" diye sormalıdır.
#
# Gerçek sabitler (varsayım değil, dosyadan okundu):
#   player_tumble.gd  run_speed = 6.0 · jump_velocity = 9.5
#   project.godot     physics/3d/default_gravity = 24.0
#   course_bot.gd     kenar penceresi px+1.6 → kalkış sağ kenardan 1,6 m önce
#
# Model elle yazılmış 271 boşluğa karşı sınandı: 258'ini doğru açıklıyor.
# Aşan 13 vaka 0,1-0,9 m'lik küçük sapmalar — oyuncunun çarpışma gövdesi
# nokta değil, ayak teması inişi modelden biraz erken tetikliyor. Yani model
# GÜVENLİ TARAFTA yanılıyor; üretilmiş içerik için istediğimiz tam bu.
VX_TABAN = 6.0
VY0 = 9.5
YERCEKIMI = 24.0
KALKIS_ONCE = 1.6

# Zemin hız çarpanları — player_tumble.gd `_speed_mult` hedefleri.
# DİKKAT: `_speed_mult` havada DONAR ve yerde yumuşak geçer, yani hız
# TAŞINAN bir durumdur. Buzdan sonraki normal platformda oyuncu hâlâ hızlıdır.
# Üretici bunu SAYMAZ: her boşluğu kendi zemininin hızıyla hesaplar, yani
# taşınan hızın getirdiği fazla menzili bir armağan sayar, bir bütçe değil.
HIZ_CARPANI = {"": 1.0, "i": 1.25, "c": 1.0, "b": 1.0, "w": 1.0,
               "cv+": 1.0 + 2.5 / 6.0, "cv-": 1.0 - 2.5 / 6.0}

# İniş marjı: yay platformun sol dudağına değil, İÇİNE inmeli.
# Ölçülen hata dağılımı 0,0-0,4 m olduğu için 0,4 zaten yetmez; 1,0 m
# hem dudağı hem de kare örneklemesini (6,0 m/s × 0,05 s = 0,30 m) aşar.
INIS_MARJI = 1.0


def _ucus(dy: float) -> float:
    """y(t) = vy0·t − ½g·t² = dy denkleminin İNİŞ kökü."""
    disk = VY0 * VY0 - 2.0 * YERCEKIMI * dy
    if disk <= 0.0:
        return 0.0                       # o yüksekliğe hiç çıkılamıyor
    return (VY0 + disk ** 0.5) / YERCEKIMI


def izinli_bosluk(kind: str, param: float, dy: float) -> float:
    """Bu zeminden, bu yükseklik farkına, güvenle atlanabilen en geniş boşluk."""
    k = kind
    if kind == "cv":
        k = "cv+" if param >= 0 else "cv-"
    vx = VX_TABAN * HIZ_CARPANI.get(k, 1.0)
    tavan = vx * _ucus(dy) - KALKIS_ONCE - INIS_MARJI
    # ── ÖLÇÜLEN İSTİSNALAR ────────────────────────────────────────────────
    # Modelin göremediği üç zemin var; üçünde de fizik yayın dışında bir
    # şey oluyor ve üçü de bot taramasında kırıldı:
    if k == "b":
        # TRAMBOLİNDE OYUNCU ZIPLAMAZ — pad onu fırlatır (`_on_pad` zıplamayı
        # bastırır, insan da trambolinde tuşa basmaz). Fırlatma pad'e İNDİĞİN
        # anda olur, pad'in sağ ucunda değil. Yani pad'in sonundaki boşluğu
        # neyin geçeceği, oyuncunun pad'e nerede indiğine bağlı — üretici bunu
        # bilemez. Bot taramasında 2,60 m'lik pad sonrası boşluklar kırıldı.
        # Üretilmiş içerik bu belirsizliğe oynamaz: pad sonrası boşluk dar.
        tavan = min(tavan, 1.6)
    elif k == "c":
        # UFALANAN ZEMİN ayağının altından kaçıyor: efektif sağ kenar,
        # çizilen sağ kenardan önce. Bot taramasında 1,90 m kırıldı.
        tavan = min(tavan, 1.2)
    elif k == "w":
        # ÇARK oyuncuyu sersemletir (`_stun` → hız ×0,25). Sersemken kalkış
        # hızı çeyreğe düşer; yay dörtte birine iner.
        tavan = min(tavan, 1.6)
    return max(0.9, round(tavan, 2))

# ── GENİŞLİK BANDI: her zemin türünün kendi ölçüsü var ─────────────────────
# İlk üretici sürümü genişliği TEK formülle veriyordu (4,5-10,0, türden
# bağımsız). Elle yazılmış 40 parkur ölçülünce bunun bir tasarım dilini
# düzleştirdiği görüldü — genişlik türün ne İŞE YARADIĞINI anlatıyor:
#
#   tür        n     min   medyan  maks    üretilende (yanlış)
#   normal     162   3,5    6,0    12,0     4,5-10,0
#   b          19    3,5    4,0     4,5     4,5-10,0   ← iki katı genişti
#   c          35    3,5    4,0     4,5     4,5-10,0   ← iki katı genişti
#   cv         25    5,0    5,0     6,0     4,5-10,0
#   i          29    3,5    5,0     6,0     4,5-10,0
#   w          21   10,0   10,0    11,0     4,5-10,0   ← çoğu fazla küçüktü
#
# Trambolin en pahalı olanıydı ve `course_bot` tam oradan düştü. Trambolin
# bir ZEMİN değil, bir FIRLATICIDIR; genişliği fırlatma penceresidir. 7 m
# genişliğinde bir trambolinde oyuncu ortada fırlar, geri iner ve kalan yolu
# YÜRÜR — kenara vardığında elinde hız kalmaz ve boşluğa düşer. Tasarımcının
# 4,5 m tavanı bunu engelliyor: fırlatma bitmeden kenar geliyor.
#
# Çark ise tersi: 10 m'nin altında çark çark olmuyor, üstünde durulacak yay
# kalmıyor.
GENISLIK = {"":   (3.5, 12.0),
            "b":  (3.5,  4.5),
            "c":  (3.5,  4.5),
            "cv": (5.0,  6.0),
            "i":  (3.5,  6.0),
            "w": (10.0, 11.0)}


def genislik(kind: str, tohum: int) -> float:
    """Türün bandında deterministik genişlik. 0,5 m'lik kademelere oturur —
    elle yazılan verinin tamamı yarım metre kademesinde."""
    alt, ust = GENISLIK.get(kind, GENISLIK[""])
    kademe = int((ust - alt) / 0.5)
    if kademe <= 0:
        return alt
    return round(alt + (tohum % (kademe + 1)) * 0.5, 1)

# Dünya kimlikleri: her dünyanın baskın zemini ve beklediği düşme türü.
DUNYALAR = [
 ("cati",      "Çatılar",        "",   "kafa_ustu"),
 ("vinc",      "Vinç Bahçesi",   "c",  "yuvarlanma"),
 ("buzhane",   "Buzhane",        "i",  "kayma"),
 ("fabrika",   "Fabrika",        "cv", "savrulma"),
 ("lunapark",  "Lunapark",       "b",  "ucma"),
 ("carkhane",  "Çarkhane",       "w",  "carpma"),
 ("iskele",    "İskele",         "c",  "yuvarlanma"),
 ("sera",      "Sera",           "i",  "kayma"),
 ("depo",      "Depo",           "cv", "savrulma"),
 ("kule",      "Kule",           "b",  "ucma"),
 ("tersane",   "Tersane",        "w",  "carpma"),
 ("maden",     "Maden",          "c",  "yuvarlanma"),
 ("kutup",     "Kutup",          "i",  "kayma"),
 ("liman",     "Liman",          "cv", "savrulma"),
 ("festival",  "Festival",       "b",  "ucma"),
 ("hurdalik",  "Hurdalık",       "w",  "carpma"),
 ("catlak",    "Çatlak Sokak",   "c",  "yuvarlanma"),
 ("aynali",    "Aynalı Salon",   "i",  "kayma"),
 ("bant",      "Bant Hattı",     "cv", "savrulma"),
 ("zipzip",    "Zıp Zıp",        "b",  "ucma"),
 ("degirmen",  "Değirmen",       "w",  "carpma"),
 ("kum",       "Kum Ocağı",      "c",  "yuvarlanma"),
 ("kar",       "Kar Tepesi",     "i",  "kayma"),
 ("rampali",   "Rampalı Ambar",  "cv", "savrulma"),
 ("gokdelen",  "Gökdelen",       "b",  "ucma"),
 ("carkli",    "Çarklı Geçit",   "w",  "carpma"),
 ("harabe",    "Harabe",         "c",  "yuvarlanma"),
 ("buzul",     "Buzul",          "i",  "kayma"),
 ("makine",    "Makine Dairesi", "cv", "savrulma"),
 ("bulut",     "Bulut Yolu",     "b",  "ucma"),
 ("son_cark",  "Son Çark",       "w",  "carpma"),
 ("final",     "Final Kulesi",   "",   "takilma"),
]

EK_ADLAR = ["Giriş","Isınma","Dar Geçit","Uzun Atlayış","Basamak","Sallantı",
            "Kısa Yol","Zikzak","Sarkaç","Zirve"]


def menzil(kind: str, param: float) -> float:
    if kind == "cv":
        return MENZIL["cv+"] if param >= 0 else MENZIL["cv-"]
    return MENZIL.get(kind, 2.85)


def parkur_uret(dw: int, si: int, zemin: str, rng_i: int):
    """Deterministik parkur. Rastgelelik yok: indeksten türetilir ki
    yeniden üretim aynı sonucu versin (görsel regresyon ve bot tekrarı)."""
    n = 7 + (si % 5)                       # 7-11 platform
    plats = []
    x = 0.0
    y = 0.0
    for i in range(n):
        # SIRA ÖNEMLİ: önce tür, sonra o türün bandından genişlik.
        # Eskiden genişlik türden ÖNCE ve türden bağımsız seçiliyordu; bu
        # yüzden 7 metrelik trambolinler ve 4,5 metrelik çarklar üretiliyordu.
        kind = ""
        param = 0.0
        if zemin and i > 0 and i % 3 == 1:
            kind = zemin
            if zemin == "cv":
                param = 1.0 if (i + si) % 2 == 0 else -1.0
            elif zemin == "w":
                param = 2.2 + float((i + si) % 4) * 0.3
        w = genislik(kind, rng_i * 7 + i * 13)
        row = [round(x, 1), round(y, 1), round(w, 1)]
        if kind:
            row.append(kind)
            if param:
                row.append(round(param, 1))
        plats.append(row)
        if i == n - 1:
            break
        # ── SIRA ÖNEMLİ: ÖNCE YÜKSEKLİK, SONRA BOŞLUK ─────────────────────
        # Eski kod boşluğu önce seçip yüksekliği sonra değiştiriyordu, yani
        # doğruladığı boşluk gerçekte atlanacak boşluk DEĞİLDİ. Yukarı bir
        # atlayış aynı boşluğu bambaşka bir sınav yapar.
        # YÜKSEKLİK: elle yazılanlarda maks 1,60 ölçüldü; üretilende 1,10
        # ile sınırlı tutuluyor — üretilmiş parkur uçlarda oynamamalı.
        y_yeni = max(0.0, min(2.0, y + [0.6, -0.4, 1.1, -0.8, 0.3][(i + si) % 5]))
        dy = y_yeni - y
        # AŞAĞI yuvarla: platform x'leri bir ondalığa yuvarlandığı için
        # hesaplanan boşluk yerleşimde 0,05-0,09 m BÜYÜYOR. Yukarı yuvarlamak
        # her boşluğu tavanın hemen üstüne çıkarır — tavan zaten dudağa
        # inildiği nokta olduğu için bu, "kıl payı yetmez"in tanımı.
        # ── KENAR PAYI ────────────────────────────────────────────────────
        # 320 parkurluk tarama 164 hatadan 1'e indi ve kalan tek vaka
        # (parkur 138) tam hesaplanan tavanda duruyordu: boşluk 2,60, model
        # tavanı 2,61. Model elle yazılmış veriye karşı ±0,4 m hata bandıyla
        # doğrulanmıştı; hata bandı olan bir modelin TAM TAVANINDA durmak,
        # tanımı gereği yazı-tura atmaktır.
        # 0,2 m kenar payı bu bandı yutuyor.
        bosluk = int((izinli_bosluk(kind, param, dy) - 0.2) * 10.0) / 10.0
        bosluk = max(0.9, bosluk)
        # SOL KENAR konvansiyonu: platform [x, x+w] aralığını kaplar, dolayısıyla
        # bir sonraki platformun sol kenarı = bu platformun sağ kenarı + boşluk.
        # Eski satır merkez varsayıp `w*0.5 + bosluk + 4.5*0.5` ilerliyordu ve
        # gerçek boşluğu genişlik farkı kadar kaydırıyordu.
        x += w + bosluk
        y = y_yeni
    son_sag = plats[-1][0] + plats[-1][2]      # sol kenar + genişlik
    # ── BİTİŞ ÇİZGİSİ SON PLATFORMUN ÜSTÜNDE ──────────────────────────────
    # Bu değer iki kez yanlış kondu ve ikisi de aynı kökten geliyordu:
    # bitişi son platformun ÖTESİNE koymak.
    #
    #   1. sürüm: son_x + 7,0  → bot son platformun ucunda düştü
    #   2. sürüm: son_x + 1,5  → hâlâ ötede; son_x zaten MERKEZ sanılmıştı
    #
    # Sol kenar konvansiyonuyla elle yazılmış 40 parkur yeniden ölçüldü:
    #   bitiş − son platformun sağ kenarı: medyan **−1,90** · min −4,00 · maks +5,00
    #
    # Yani tasarımcı bitiş çizgisini son platformun sağ kenarından ~1,9 m
    # ÖNCEYE, platformun üstüne koyuyor. Mantığı da açık: bitiş bir ödüldür,
    # son bir sınav değil. Oyuncu son atlayışı yaptıktan sonra bitişi görmeli,
    # bitiş için bir atlayış daha yapmamalı.
    #
    # +5,00'lik uç örnek var ama o parkurlarda bitiş bir sonraki platforma
    # oturuyor. Üretilmiş içerik uçta durmamalı — medyan alınıyor.
    finish = round(son_sag - 1.9, 1)

    # ── KONTROL NOKTASI PİST BIRAKMALI ────────────────────────────────────
    # İlk sürüm `finish * 0.54` diyordu. Oran doğruydu (elle yazılanlarda
    # medyan 0,55) ama noktanın platformun NERESİNE düştüğüne hiç bakmıyordu.
    #
    # Parkur 40'ta tam bu yüzden kırıldı: kontrol noktası x=33,9'a düştü,
    # platformun sağ kenarı 35,1'deydi — yani oyuncu 3 metrelik uçurumun
    # 1,2 metre önünde, DURARAK doğuyordu. O mesafede hız toplanmaz.
    # Bot ilk denemede parkurun 52. metresine ulaşıyor, kontrol noktasından
    # sonra 13 kez üst üste aynı boşluğa düşüyordu.
    #
    # Bu bir bot kusuru değil, oynanış hatasıdır: kontrol noktası oyuncuyu
    # kurtarmak içindir, aynı ölüme sıfır hızla geri sokmak için değil.
    #
    # Elle yazılmış 40 parkurda ölçüldü:
    #   · 40'ının 40'ında kontrol noktası bir platformun ÜSTÜNDE (dışarıda 0)
    #   · sağ kenara kalan pist: min 1,50 · **medyan 5,00** · maks 10,00
    hedef_x = finish * 0.55
    aday = min(range(1, len(plats) - 1),
               key=lambda j: abs(plats[j][0] + plats[j][2] * 0.5 - hedef_x))
    kr = plats[aday]
    # Pist: 5 m hedef, ama dar platformda genişliğin %60'ını geçmesin ki
    # nokta platformun sol ucundan taşmasın (3,5 m'lik platformda 2,1 m).
    pist = min(5.0, kr[2] * 0.6)
    check = round(kr[0] + kr[2] - pist, 1)
    # ── SANDIK PLATFORMUN BAŞINA KONUR ────────────────────────────────────
    # Bu değer üç kez yanlış kondu; üçü de sandığın ne olduğunu yanlış
    # anlamaktan geliyordu.
    #
    #   1. sürüm: platformun 2 m ÖTESİNE → boşlukta havada duran kasa
    #   2. sürüm: platformun sol kenarına → oyuncu inince burnunun dibinde
    #   3. sürüm: platformun tam ORTASINA → parkur 40 burada kırıldı
    #
    # Üçüncüsünün neden kırdığını bot izlemesi gösterdi. Sandık x=47,7'deydi,
    # platform 50,2'de bitiyordu. Bot sandığı 1,4 m kala görüp zıplıyor,
    # zıplama yayı 4,75 m taşıyor (vy=9,5 · g=24 m/s² · vx=6,0 sabit) ve
    # oyuncu 51,4'e, yani BOŞLUĞA iniyor.
    #
    # Not: oyuncunun yatay hızı SABİT 6,0 m/s — hızlanma yok. Yani "pist
    # bırak da hızlansın" diye bir çözüm yok; tek değişken, zıplamanın
    # nereye ineceği.
    #
    # Elle yazılmış 48 sandık ölçüldü ve tasarımcının kuralı tek satırda:
    #   sandık → SAĞ kenar: min **4,00** · medyan 5,00 · maks 8,00
    #   sandık → SOL kenar: min 0,60 · medyan **2,00** · maks 2,50
    # Yani sandık platformun BAŞINA konur ve arkasında zıplama yayının
    # ineceği yer bırakılır. 48'in hiçbiri sağ kenara 4 m'den yakın değil.
    SANDIK_SOL = 2.0        # sol kenardan içeri (elle yazılanların medyanı)
    SANDIK_PIST = 4.0       # sandıktan sağ kenara en az (elle yazılanların minimumu)
    crates = []
    for i in range(1, len(plats) - 1, 2):
        r = plats[i]
        # Dar platform sandık taşıyamaz: 2,0 + 4,0 = 6,0 m'den ince olan
        # platformda sandık ya kenara ya uçuruma bakar. Sandıksız kalsın.
        if r[2] < SANDIK_SOL + SANDIK_PIST:
            continue
        crates.append(round(r[0] + SANDIK_SOL, 1))
    return {
        "ad": "%s %s" % (DUNYALAR[dw][1].upper(), EK_ADLAR[si].upper()),
        "dunya": dw, "sira": si,
        "finish": finish,
        "check": check,
        "gold": round(finish / 5.0, 1),
        "silver": round(finish / 3.7, 1),
        "plats": plats, "crates": crates,
        "beklenen_tur": DUNYALAR[dw][3],
        "elle": False,
    }


def uret():
    mevcut = json.load(open(YOL, encoding="utf-8"))["parkurlar"]
    elle = [p for p in mevcut if p.get("elle")]
    if len(elle) != 40:
        print("HATA: elle yazılmış parkur %d — 40 bekleniyordu" % len(elle))
        return 1

    cikti = []
    for p in elle:
        p = dict(p)
        p.setdefault("beklenen_tur", DUNYALAR[p["dunya"]][3])
        cikti.append(p)

    i = 40
    for dw in range(4, len(DUNYALAR)):
        for si in range(10):
            k = parkur_uret(dw, si, DUNYALAR[dw][2], i)
            k["id"] = "k%03d" % i
            cikti.append(k)
            i += 1

    # ── DENETİM ────────────────────────────────────────────────────────────
    hatalar = []
    if len(cikti) != 320:
        hatalar.append("%d parkur — 320 olmalı" % len(cikti))
    idler = [p["id"] for p in cikti]
    if len(idler) != len(set(idler)):
        hatalar.append("kimlik yineleniyor")
    adlar = [p["ad"] for p in cikti]
    if len(adlar) != len(set(adlar)):
        yin = [a for a in set(adlar) if adlar.count(a) > 1]
        hatalar.append("parkur adı yineleniyor: %s" % yin[:3])
    dsay = collections.Counter(p["dunya"] for p in cikti)
    for d in range(len(DUNYALAR)):
        if dsay[d] != 10:
            hatalar.append("dünya %d: %d parkur — 10 olmalı" % (d, dsay[d]))

    # ── BOŞLUK KURALI — aşılan boşluk parkuru OYNANAMAZ yapar ──────────────
    for p in cikti:
        if p.get("elle"):
            continue                       # elle yazılanlar zaten oynanmış
        pl = p["plats"]
        for j in range(len(pl) - 1):
            a, b = pl[j], pl[j + 1]
            kind = str(a[3]) if len(a) > 3 and isinstance(a[3], str) else ""
            param = float(a[4]) if len(a) > 4 else 0.0
            bosluk = b[0] - (a[0] + a[2])          # sol kenar konvansiyonu
            # Üretici ile doğrulayıcı AYNI modeli kullanır. Ayrı formüller
            # tutmak, ikisinin sessizce ayrışmasına davetiyedir.
            izin = izinli_bosluk(kind, param, b[1] - a[1])
            if bosluk > izin + 0.01:
                hatalar.append("%s: %d→%d boşluğu %.2f m, izin %.2f (%s, Δy %+.2f) "
                               "— yay dudağa yetişmez"
                               % (p["id"], j, j + 1, bosluk, izin,
                                  kind or "normal", b[1] - a[1]))
            if abs(b[1] - a[1]) > 1.15:
                hatalar.append("%s: %d→%d yükseklik farkı %.2f — üretilende 1,15 tavan"
                               % (p["id"], j, j + 1, abs(b[1] - a[1])))
        # ── BİTİŞ SON PLATFORMUN ÜSTÜNDE OLMALI ───────────────────────────
        # Eski kontrol yalnız alt sınıra bakıyordu ("sol kenardan sonra mı").
        # Boşta kalan üst sınır tam da hatanın geçtiği delikti: bitiş
        # platformun 1,5 m ötesinde olduğu hâlde bu kontrol yeşil veriyordu.
        if not (pl[-1][0] < p["finish"] <= pl[-1][0] + pl[-1][2]):
            hatalar.append("%s: bitiş %.1f son platformun [%.1f, %.1f] dışında"
                           % (p["id"], p["finish"], pl[-1][0], pl[-1][0] + pl[-1][2]))
        # ── KONTROL NOKTASI: PLATFORM ÜSTÜNDE VE PİSTLİ ───────────────────
        c = p["check"]
        ust = [r for r in pl if r[0] <= c <= r[0] + r[2]]
        if not ust:
            hatalar.append("%s: kontrol noktası %.1f boşlukta" % (p["id"], c))
        else:
            pist = ust[0][0] + ust[0][2] - c
            # Elle yazılanların en dar pisti 1,50 m. Bunun altı, oyuncuyu
            # durarak uçurumun kenarına doğurmak demektir.
            if pist < 1.5:
                hatalar.append("%s: kontrol noktası %.1f, kenara yalnız %.2f m "
                               "pist var (en az 1,50) — durarak uçuruma doğuyor"
                               % (p["id"], c, pist))
        if not (pl[0][0] < c < p["finish"]):
            hatalar.append("%s: kontrol noktası %.1f parkur dışında" % (p["id"], c))
        if p["gold"] >= p["silver"]:
            hatalar.append("%s: altın süresi gümüşten büyük" % p["id"])
        # ── SANDIK BOŞLUKTA OLAMAZ ────────────────────────────────────────
        for c in p["crates"]:
            tasiyan = [r for r in pl if r[0] <= c <= r[0] + r[2]]
            if tasiyan:
                # Sandığı aşan zıplama yayı platformun ÜSTÜNE inmeli.
                pist = tasiyan[0][0] + tasiyan[0][2] - c
                if pist < 4.0 - 1e-6:      # kayan nokta payı
                    hatalar.append("%s: sandık x=%.1f, sağ kenara yalnız %.2f m "
                                   "(en az 4,00) — üstünden atlayan boşluğa iner"
                                   % (p["id"], c, pist))
            ust = bool(tasiyan)
            if not ust:
                hatalar.append("%s: sandık x=%.1f BOŞLUKTA — havada duran kasa"
                               % (p["id"], c))

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    json.dump({"parkurlar": cikti}, open(YOL, "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    tur = collections.Counter(p.get("beklenen_tur", "?") for p in cikti)
    print("[parkur] %d parkur · %d dünya × 10 · korunan(elle): %d"
          % (len(cikti), len(DUNYALAR), len(elle)))
    print("[parkur] beklenen düşme türü dağılımı: %s" % dict(tur))
    print("[parkur] boşluk kuralı: tüm üretilmiş parkurlarda geçerli")
    return 0


if __name__ == "__main__":
    sys.exit(uret())
