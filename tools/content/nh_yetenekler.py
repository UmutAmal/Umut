#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""night-hunt YETENEK ÜRETECİ — 0 → 24.

═══════════════════════════════════════════════════════════════════════════
SİSTEM HİÇ YOKTU
═══════════════════════════════════════════════════════════════════════════

`icerik.py` yetenek 0/24 basıyordu ve bu kez gerçekten sıfırdı: depoda
`yetenek`, `perk`, `yukselis` diye bir kavram YOKTU. Ne veri, ne kod, ne
arayüz. Oyun dalga temizlendiğinde doğrudan bir sonraki dalgayı doğuruyordu —
oyuncunun koşu boyunca verdiği tek karar "hangi silah" idi.

═══════════════════════════════════════════════════════════════════════════
KAP — 24 KATALOGDA, 4 TAŞINIR
═══════════════════════════════════════════════════════════════════════════

24 yeteneği aynı anda oyuncuya vermek içerik değil gürültüdür (depo kuralı 1).
  · katalog          : 24
  · aynı anda taşınan : 4
  · her yükselişte teklif: 3
  · yükseliş anı      : her dalga temizlendiğinde
Aktif küme KOŞUNUN GİDİŞATINA göre değişir: teklif havuzu ağırlıklıdır ve
ağırlık, o dalgada ölçülen SIKINTIYA bakar (kalabalık mı, dayanıklı mı,
karanlık mı, mermi mi bitiyor, yara mı alıyorsun, düşman üstüne mi geliyor).
Ağırlık [1,3] aralığında — hiçbir yetenek asla 0 ağırlık almaz, yoksa
"ulaşılamaz içerik" kusuru (bkz. 6 dalga tipi olayı) tekrarlanırdı.

═══════════════════════════════════════════════════════════════════════════
YETENEK "+%10 HASAR" OLAMAZ — HER BİRİ BİR DURUMU ÇÖZER
═══════════════════════════════════════════════════════════════════════════

Sayı çarpanı içerik değil TABLODUR. Bu yüzden katalog altı DURUM ekseninde
kuruldu ve her durumun dört FARKLI mekanizmalı cevabı var:

  KUŞATMA   : kalabalık dibine geldiğinde ne yapacaksın
  DAYANIKLI : canı yüksek düşmanı nasıl eriteceksin
  MESAFE    : hat hâlinde yaklaşan sırayı uzaktan nasıl keseceksin
  KARANLIK  : gece görmediğin hedefe nasıl vuracaksın
  MÜHİMMAT  : şarjör boşluğunu nasıl kapatacaksın
  AYAKTA    : temas hasarından nasıl sağ çıkacaksın

═══════════════════════════════════════════════════════════════════════════
BU OYUNDA OLMAYAN DURUMLARI TASARLAMADIM
═══════════════════════════════════════════════════════════════════════════

Görev metni "menzilli düşman" ve "kaçan düşman" durumlarını örnek veriyordu.
ÖLÇTÜM: night-hunt'ta ikisi de YOK. `ragdoll.gd` düşmanı yalnız `walk_dir`
yönünde yürütür; hiçbir düşman ateş etmez, hiçbiri kaçmaz. Ayrıca
`dusmanlar.json`daki `davranis` ve `dalga_tipleri.json`daki `kural` alanları
kodun hiçbir yerinde OKUNMUYOR (grep ile doğrulandı) — yani "kalkanlı",
"zırhlı", "tek dev" gibi ayrımlar bugün yalnız veride var.

Olmayan bir duruma yetenek yazmak, ölçülemeyen yetenek yazmaktır; ölçülemeyen
yetenek olmayan yetenektir. Bu yüzden altı durum da oyunun BUGÜN gerçekten
ürettiği baskılardan seçildi ve her biri `etki_test`te ölçülüyor.

═══════════════════════════════════════════════════════════════════════════
AYIRT EDİLEBİLİRLİK — TON TEK EKSEN DEĞİL
═══════════════════════════════════════════════════════════════════════════

6 durum × 60°'lik ton adımı: en yakın iki durum tonu 30° (0,083) — insan
eşiği 14,4°'nin iki katı. Aynı durumun dört yeteneği AYNI tonu paylaşır
(durum bir bakışta okunsun) ve ikinci eksende ayrılır: SİMGE + mekanizma.
Bu, bibo-dash bineklerinde işe yarayan "6 ton × 4 biçim" kalıbının aynısı.

Değerler `ValueScale.Band.KAHRAMAN` (v 0,55–0,85 · s 0,45–0,95) içine
taşınır — arayüz öğesi kahraman bandındadır, seçim ekranında göze çarpmalı.

═══════════════════════════════════════════════════════════════════════════
ÖLÇÜM SÖZLEŞMESİ — HER KAYIT KENDİ TESTİNİ TARİF EDER
═══════════════════════════════════════════════════════════════════════════

Her yetenek `senaryo` (etki testinin kuracağı düzen) ve `olcut` (ölçülecek
büyüklük) taşır. `tests/yetenek_etki.gd` bu iki alanı okuyup aynı senaryoyu
yetenekli ve yeteneksiz botla koşar. Kayıt kendi ölçütünü tarif etmezse
"yetenek eklendi" cümlesi doğrulanamaz — bibo-dash'te `ziplama` bineği tam
bu yüzden veride var kodda yok hâlde kalmıştı.
"""
import collections
import colorsys
import json
import os
import sys

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "night-hunt"))
DATA = os.path.join(KOK, "data", "content")

# ── DEĞER BANDI — ValueScale.Band.KAHRAMAN ile birebir aynı sayılar ─────────
# addons/umuty_engine/scripts/value_scale.gd:BANDS[Band.KAHRAMAN]
BAND_V = (0.55, 0.85)
BAND_S = (0.45, 0.95)

# ── ALTI DURUM · 60° ton adımı ──────────────────────────────────────────────
DURUM = [
    ("kusatma",   "Kuşatma",   0.000),
    ("dayanikli", "Dayanıklı", 0.135),
    ("mesafe",    "Mesafe",    0.320),
    ("karanlik",  "Karanlık",  0.580),
    ("muhimmat",  "Mühimmat",  0.760),
    ("ayakta",    "Ayakta",    0.905),
]
# Aynı durumun dört yeteneği simgeyle ayrılır (ikinci algısal eksen).
SIMGE = ["◆", "▲", "●", "■"]


def _renk(h, t):
    """Tonu koru, değeri ve doygunluğu KAHRAMAN bandına taşı."""
    v = BAND_V[0] + (BAND_V[1] - BAND_V[0]) * t
    s = min(max(0.72, BAND_S[0]), BAND_S[1])
    r, g, b = colorsys.hsv_to_rgb(h, s, v)
    return "#%02X%02X%02X" % (int(r * 255), int(g * 255), int(b * 255))


# ═══════════════════════════════════════════════════════════════════════════
# KATALOG
# ═══════════════════════════════════════════════════════════════════════════
#
# `senaryo` alanları `tests/yetenek_etki.gd`in GENEL koşucusuna verilir:
#   dusman   kaç düşman            mesafe  oyuncuya uzaklık (px)
#   aralik   düşmanlar arası (px)  can     düşman canı
#   gece     0..1                  nisan   govde|kafa|bacak|varil
#   ates     bot tetiğe basar mı   zipla   bot sürekli zıplar mı
#   kare     kaç fizik karesi      oyuncu_can  başlangıç canı
#   silah    0 tabanca 1 pompalı 2 tüfek
#   varil    düşman kümesinin ortasına varil konur mu
#   olumcul  oyuncuya tek seferde uygulanacak hasar
#
# SENARYO SÜRELERİ DUVAR SAATİDİR: başsız Godot fiziği gerçek zamanla akar
# (ölçüldü: 600 fizik karesi 9,9 sn). Her kare bütçeye yazılır; ölçüt penceresi
# etkiyi göstermeye YETECEK kadar uzun, testi 2 dakikaya sığdıracak kadar kısa
# tutuldu. Boşta kalan pencere de, gereksiz uzun pencere de kusurdur.
#
# `olcut`: dusman_hasar · dusman_ilerleme · oyuncu_can · oyuncu_hasar ·
#          atis_sayisi · dolum_sayisi · fener_enerji · ortam_parlaklik ·
#          goz_parlak
# `yon`  : +1 ölçüt ARTMALI · −1 ölçüt AZALMALI
# `esik` : en az bu ORANDA fark (0,25 = %25)
KATALOG = [
    # ── KUŞATMA ────────────────────────────────────────────────────────────
    dict(anahtar="savurma", ad="Savurma Dalgası",
         aciklama="Kuşatılınca şok dalgası",
         durum="kusatma",
         guc={"yaricap": 190.0, "hasar": 30.0, "itki": 640.0,
              "esik_dusman": 3.0, "esik_mesafe": 150.0, "bekleme": 4.0},
         senaryo={"dusman": 8, "mesafe": 110.0, "aralik": 26.0, "can": 200.0,
                  "ates": False, "kare": 200},
         olcut="dusman_hasar", yon=1, esik=0.60),
    dict(anahtar="bacak_kiran", ad="Bacak Kıran",
         aciklama="Bacak isabeti topallatır",
         durum="kusatma",
         guc={"uzuv_carpan": 3.4},
         senaryo={"dusman": 3, "mesafe": 300.0, "aralik": 70.0, "can": 400.0,
                  "nisan": "bacak", "ates": True, "kare": 260},
         olcut="dusman_ilerleme", yon=-1, esik=0.15),
    dict(anahtar="zincir_fitili", ad="Zincir Fitili",
         aciklama="Variller daha geniş patlar",
         durum="kusatma",
         guc={"yaricap_carpan": 1.85, "hasar_carpan": 1.4},
         senaryo={"dusman": 6, "mesafe": 300.0, "aralik": 46.0, "can": 400.0,
                  "varil": True, "nisan": "varil", "ates": True, "kare": 150},
         olcut="dusman_hasar", yon=1, esik=0.30),
    dict(anahtar="sicrayis", ad="Sıçrayış",
         aciklama="Havadayken temas hasarı yok",
         durum="kusatma",
         guc={"zipla_carpan": 1.3},
         senaryo={"dusman": 4, "mesafe": 26.0, "aralik": 14.0, "can": 400.0,
                  "zipla": True, "ates": False, "kare": 260},
         olcut="oyuncu_can", yon=1, esik=0.25),

    # ── DAYANIKLI ──────────────────────────────────────────────────────────
    dict(anahtar="infaz", ad="İnfaz",
         aciklama="Kafa vuruşu kalan canı yer",
         durum="dayanikli",
         guc={"oran": 0.22},
         senaryo={"dusman": 1, "mesafe": 320.0, "aralik": 0.0, "can": 900.0,
                  "nisan": "kafa", "ates": True, "kare": 260},
         olcut="dusman_hasar", yon=1, esik=0.30),
    dict(anahtar="kanama", ad="Kanama",
         aciklama="İsabet süren hasar bırakır",
         durum="dayanikli",
         guc={"sure": 3.0, "saniyede": 9.0},
         senaryo={"dusman": 1, "mesafe": 320.0, "aralik": 0.0, "can": 900.0,
                  "nisan": "govde", "ates": True, "kare": 260},
         olcut="dusman_hasar", yon=1, esik=0.20),
    dict(anahtar="agir_darbe", ad="Ağır Darbe",
         aciklama="Vuruş düşmanı geri iter",
         durum="dayanikli",
         guc={"itki_carpan": 3.2, "geri_px": 15.0},
         senaryo={"dusman": 2, "mesafe": 330.0, "aralik": 60.0, "can": 900.0,
                  "nisan": "govde", "ates": True, "kare": 260},
         olcut="dusman_ilerleme", yon=-1, esik=0.25),
    dict(anahtar="son_mermi", ad="Son Mermi",
         aciklama="Şarjörün son mermisi üç kat vurur",
         durum="dayanikli",
         guc={"carpan": 3.0},
         senaryo={"dusman": 2, "mesafe": 320.0, "aralik": 60.0, "can": 900.0,
                  "nisan": "govde", "ates": True, "kare": 300},
         olcut="dusman_hasar", yon=1, esik=0.08),

    # ── MESAFE ─────────────────────────────────────────────────────────────
    dict(anahtar="delici_cekirdek", ad="Delici Çekirdek",
         aciklama="Mermi iki düşman daha deler",
         durum="mesafe",
         guc={"delme": 2},
         senaryo={"dusman": 5, "mesafe": 300.0, "aralik": 34.0, "can": 900.0,
                  "nisan": "govde", "ates": True, "kare": 240},
         olcut="dusman_hasar", yon=1, esik=0.25),
    dict(anahtar="patlayici_mermi", ad="Patlayıcı Mermi",
         aciklama="İsabet noktası patlar",
         durum="mesafe",
         guc={"yaricap": 110.0, "hasar": 20.0},
         senaryo={"dusman": 5, "mesafe": 300.0, "aralik": 34.0, "can": 900.0,
                  "nisan": "govde", "ates": True, "kare": 240},
         olcut="dusman_hasar", yon=1, esik=0.25),
    dict(anahtar="uzun_namlu", ad="Uzun Namlu",
         aciklama="Menzil uzar, saçılma daralır",
         durum="mesafe",
         guc={"menzil_carpan": 1.9, "sacilma_carpan": 0.45},
         senaryo={"dusman": 3, "mesafe": 760.0, "aralik": 40.0, "can": 900.0,
                  "nisan": "govde", "ates": True, "kare": 240},
         olcut="dusman_hasar", yon=1, esik=0.50),
    dict(anahtar="acilis_atesi", ad="Açılış Ateşi",
         aciklama="Dalga başında ateş hızlanır",
         durum="mesafe",
         guc={"sure": 6.0, "aralik_carpan": 0.5},
         senaryo={"dusman": 3, "mesafe": 340.0, "aralik": 60.0, "can": 900.0,
                  "nisan": "govde", "ates": True, "kare": 200},
         olcut="atis_sayisi", yon=1, esik=0.25),

    # ── KARANLIK ───────────────────────────────────────────────────────────
    dict(anahtar="fener_gucu", ad="Güçlü Fener",
         aciklama="Fener çok daha güçlü yanar",
         durum="karanlik",
         guc={"enerji_carpan": 2.3, "yaricap_carpan": 1.5},
         senaryo={"dusman": 2, "mesafe": 300.0, "aralik": 60.0, "can": 900.0,
                  "gece": 1.0, "ates": False, "kare": 90},
         olcut="fener_enerji", yon=1, esik=0.60),
    dict(anahtar="gece_gorusu", ad="Gece Görüşü",
         aciklama="Karanlık daha az bastırır",
         durum="karanlik",
         guc={"aydinlik": 0.55},
         senaryo={"dusman": 2, "mesafe": 300.0, "aralik": 60.0, "can": 900.0,
                  "gece": 1.0, "ates": False, "kare": 90},
         olcut="ortam_parlaklik", yon=1, esik=0.25),
    dict(anahtar="goz_izi", ad="Göz İzi",
         aciklama="Düşman gözleri ele verir",
         durum="karanlik",
         guc={"carpan": 3.2, "taban": 1.1},
         senaryo={"dusman": 2, "mesafe": 300.0, "aralik": 60.0, "can": 900.0,
                  "gece": 1.0, "ates": False, "kare": 90},
         olcut="goz_parlak", yon=1, esik=0.60),
    dict(anahtar="ay_bereketi", ad="Ay Bereketi",
         aciklama="Gece vuruşun sertleşir",
         durum="karanlik",
         guc={"gece_carpan": 0.55},
         senaryo={"dusman": 2, "mesafe": 320.0, "aralik": 60.0, "can": 900.0,
                  "gece": 1.0, "nisan": "govde", "ates": True, "kare": 240},
         olcut="dusman_hasar", yon=1, esik=0.30),

    # ── MÜHİMMAT ───────────────────────────────────────────────────────────
    dict(anahtar="hizli_el", ad="Hızlı El",
         aciklama="Şarjör çok çabuk değişir",
         durum="muhimmat",
         guc={"carpan": 0.4},
         senaryo={"dusman": 3, "mesafe": 320.0, "aralik": 60.0, "can": 900.0,
                  "nisan": "govde", "ates": True, "kare": 300},
         olcut="atis_sayisi", yon=1, esik=0.15),
    dict(anahtar="genis_sarjor", ad="Geniş Şarjör",
         aciklama="Şarjör yarıdan fazla büyür",
         durum="muhimmat",
         guc={"carpan": 1.7},
         senaryo={"dusman": 3, "mesafe": 320.0, "aralik": 60.0, "can": 900.0,
                  "nisan": "govde", "ates": True, "kare": 300},
         olcut="dolum_sayisi", yon=-1, esik=0.25),
    dict(anahtar="geri_kazanim", ad="Geri Kazanım",
         aciklama="Öldürmek şarjöre mermi koyar",
         durum="muhimmat",
         guc={"her_kac": 2, "mermi": 3},
         senaryo={"dusman": 9, "mesafe": 300.0, "aralik": 40.0, "can": 42.0,
                  "nisan": "govde", "ates": True, "kare": 300},
         olcut="atis_sayisi", yon=1, esik=0.10),
    dict(anahtar="dolum_siperi", ad="Dolum Siperi",
         aciklama="Doldururken darbe az acıtır",
         durum="muhimmat",
         guc={"carpan": 0.25},
         senaryo={"dusman": 3, "mesafe": 26.0, "aralik": 16.0, "can": 900.0,
                  "bos_sarjor": True, "ates": False, "kare": 260},
         olcut="oyuncu_can", yon=1, esik=0.25),

    # ── AYAKTA ─────────────────────────────────────────────────────────────
    dict(anahtar="kan_bedeli", ad="Kan Bedeli",
         aciklama="Öldürmek can getirir",
         durum="ayakta",
         guc={"her_kac": 3, "can": 11.0},
         senaryo={"dusman": 9, "mesafe": 300.0, "aralik": 40.0, "can": 42.0,
                  "nisan": "govde", "ates": True, "kare": 300,
                  "oyuncu_can": 40.0},
         olcut="oyuncu_can", yon=1, esik=0.20),
    dict(anahtar="ikinci_nefes", ad="İkinci Nefes",
         aciklama="Ölümcül darbeden bir kez dönersin",
         durum="ayakta",
         guc={"can_orani": 0.35},
         senaryo={"dusman": 1, "mesafe": 600.0, "aralik": 0.0, "can": 900.0,
                  "ates": False, "kare": 60, "olumcul": 260.0},
         olcut="oyuncu_can", yon=1, esik=0.30),
    dict(anahtar="cevik_ayak", ad="Çevik Ayak",
         aciklama="Hızlısın, darbeden geç kalkarsın",
         durum="ayakta",
         guc={"hiz_carpan": 1.35, "dokunulmazlik": 1.5},
         senaryo={"dusman": 3, "mesafe": 26.0, "aralik": 16.0, "can": 900.0,
                  "ates": False, "kare": 260},
         olcut="oyuncu_can", yon=1, esik=0.25),
    dict(anahtar="ters_tepki", ad="Ters Tepki",
         aciklama="Sana değen bedelini öder",
         durum="ayakta",
         guc={"yaricap": 170.0, "hasar": 34.0, "itki": 420.0},
         senaryo={"dusman": 3, "mesafe": 26.0, "aralik": 16.0, "can": 900.0,
                  "ates": False, "kare": 260},
         olcut="dusman_hasar", yon=1, esik=0.60),
]


def uret():
    hatalar = []
    durum_ad = {d[0]: d[1] for d in DURUM}
    durum_ton = {d[0]: d[2] for d in DURUM}
    say = collections.Counter(k["durum"] for k in KATALOG)

    kayitlar = []
    icinde = collections.Counter()
    for i, k in enumerate(KATALOG):
        d = k["durum"]
        j = icinde[d]
        icinde[d] += 1
        kayitlar.append({
            "id": "yet_%02d" % i,
            "anahtar": k["anahtar"],
            "ad": k["ad"],
            "aciklama": k["aciklama"],
            "durum": d,
            "durum_ad": durum_ad[d],
            "guc": k["guc"],
            "senaryo": k["senaryo"],
            "olcut": k["olcut"],
            "yon": k["yon"],
            "esik": k["esik"],
            # Ton DURUMU taşır (bir bakışta hangi sorunu çözdüğü okunsun),
            # simge yeteneği ayırır — iki eksen.
            "ton_hex": _renk(durum_ton[d], 0.30 + 0.20 * j),
            "ton_indeks": DURUM.index((d, durum_ad[d], durum_ton[d])),
            "ton_toplam": len(DURUM),
            "simge": SIMGE[j % len(SIMGE)],
            "simge_indeks": j,
        })

    # ── DENETİM ────────────────────────────────────────────────────────────
    if len(kayitlar) != 24:
        hatalar.append("%d yetenek — 24 olmalı" % len(kayitlar))
    for d, _ad, _h in DURUM:
        if say[d] != 4:
            hatalar.append("'%s' durumunda %d yetenek — 4 olmalı" % (d, say[d]))
    for alan in ("id", "anahtar", "ad"):
        v = [x[alan] for x in kayitlar]
        if len(v) != len(set(v)):
            hatalar.append("'%s' alanı yineleniyor" % alan)
    # AYIRT EDİLEBİLİRLİK: en yakın iki DURUM tonu 14,4°'nin üstünde olmalı.
    tonlar = sorted(t for _a, _b, t in DURUM)
    en_yakin = 1.0
    for a in range(len(tonlar)):
        for b in range(a + 1, len(tonlar)):
            dd = abs(tonlar[a] - tonlar[b])
            en_yakin = min(en_yakin, min(dd, 1.0 - dd))
    if en_yakin < 0.04:
        hatalar.append("en yakın iki durum tonu %.1f° — ayırt edilemez"
                       % (en_yakin * 360.0))
    # Aynı durumdaki dört yetenek FARKLI simge almalı (ikinci eksen).
    for d, _ad, _h in DURUM:
        s = [x["simge"] for x in kayitlar if x["durum"] == d]
        if len(set(s)) != len(s):
            hatalar.append("'%s' içinde simge yineleniyor — ikinci eksen çöktü" % d)
    # Her kayıt kendi ölçütünü tarif etmeli.
    OLCUT = {"dusman_hasar", "dusman_ilerleme", "oyuncu_can", "oyuncu_hasar",
             "atis_sayisi", "dolum_sayisi", "fener_enerji", "ortam_parlaklik",
             "goz_parlak"}
    for x in kayitlar:
        if x["olcut"] not in OLCUT:
            hatalar.append("'%s' tanınmayan ölçüt: %s" % (x["anahtar"], x["olcut"]))
        if x["yon"] not in (1, -1):
            hatalar.append("'%s' yön ±1 olmalı" % x["anahtar"])
        if not x["guc"]:
            hatalar.append("'%s' güç parametresi boş — ayarlanamaz yetenek"
                           % x["anahtar"])
    # ÖLÇÜT ÇEŞİTLİLİĞİ: hepsi tek ölçüte yaslanırsa test tek şeyi ölçüyor demektir.
    if len(set(x["olcut"] for x in kayitlar)) < 5:
        hatalar.append("ölçüt çeşitliliği düşük — etki testi tek eksene bakıyor")
    # DEĞER BANDI: tonlar KAHRAMAN bandında mı (ValueScale ile aynı sayılar).
    for x in kayitlar:
        h = x["ton_hex"]
        r, g, b = (int(h[1:3], 16) / 255.0, int(h[3:5], 16) / 255.0,
                   int(h[5:7], 16) / 255.0)
        v = max(r, g, b)
        if not (BAND_V[0] - 0.01 <= v <= BAND_V[1] + 0.01):
            hatalar.append("'%s' değeri %.2f — KAHRAMAN bandı dışı" % (x["anahtar"], v))

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    os.makedirs(DATA, exist_ok=True)
    with open(os.path.join(DATA, "yetenekler.json"), "w", encoding="utf-8") as f:
        json.dump({"yetenekler": kayitlar}, f, ensure_ascii=False, indent=1)
    print("[nh] %d yetenek = %d durum × 4 · en yakın durum tonu %.1f°"
          % (len(kayitlar), len(DURUM), en_yakin * 360.0))
    print("[nh] kap: katalog 24 · taşınan 4 · teklif 3 · yükseliş her dalgada")
    print("[nh] ölçüt dağılımı: %s"
          % dict(collections.Counter(x["olcut"] for x in kayitlar)))
    return 0


if __name__ == "__main__":
    sys.exit(uret())
