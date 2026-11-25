#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""card-royale KART ARKASI KATALOĞU — 1'den 120'ye.

## NEDEN BU EKSEN

Kart arkası bu oyunda tamamen PROSEDÜREL çiziliyor (`scripts/core/card_art.gd`,
`_draw_back`), indirilen görsel yok. Yani "120 kart arkası" demek 120 dosya
demek değil, 120 AYIRT EDİLEBİLİR DESEN demek.

Bu depoda ölçülmüş bir kural var ve tam buraya uyuyor: **ton farkı 0,04'ün
(14,4°) altındaysa insan gözü ayırt edemez.** 104 kozmetik ilk üretimde bu
yüzden birbirine benzemişti. Dolayısıyla 120 arkayı renkten türetmek —
"aynı desen, 120 renk" — içerik değil, sayı şişirmedir.

## ÜÇ EKSEN, RENK EN ZAYIFI

    geometri   8   madalyon · dokuma · yıldız · altıgen ·
                   dalga · baklava · güneş · labirent
    yoğunluk   5   desenin sıklığı: seyrek → yoğun
    renk ailesi 3  ton çemberinde birbirinden UZAK üç aile

8 × 5 × 3 = 120. Renk çıkarılsa bile 40 farklı BİÇİM kalır; yani ayrım
renge yaslanmıyor, renk yalnız üçüncü eksen. Aynı ailedeki 40 varyant tonu
paylaşır ama geometrisi ve yoğunluğu farklıdır — bir bakışta ayrılırlar.

## ÖLÇÜLEREK DOĞRULANIR, İDDİA EDİLMEZ

Üretici üç aileyi `gorunur_mesafe()` ile ölçüyor
(`addons/umuty_engine/scripts/varyant.gd` — bu modül depoda uzun süre hiçbir
oyun tarafından çağrılmıyordu, ilk çağıran bu iş oldu). Fonksiyon doygunluğu
da hesaba katıyor: iki gri arasındaki "ton farkı" ekranda yoktur ve
sayılmaz.

DİKKAT — bu depoda daha önce yaşandı: ölçüm HSV→hex YUVARLAMASINDAN SONRA
yapılmalı. Yuvarlamadan önce ayrı görünen iki ton, hex'e döndükten sonra
çakışabiliyor; üretici 26 sonra 25 tonu tam bu yüzden reddetmişti.

## KAP

120 arka katalogda, oyuncu bir seferde birini kuşanır. Açılış mastery
rozetlerine bağlı (`scripts/systems/mastery.gd`, 240 rozet): ilk arka baştan
açık, kalanı rozet biriktikçe geliyor. Böylece arka bir ödül; menüde 120
seçenekle başlayan bir oyuncu yok.
"""

import colorsys
import json
import os

CIKTI = os.path.join(os.path.dirname(__file__), "..", "..",
                     "games", "card-royale", "data", "content",
                     "kart_arkalari.json")

MOTIFLER = [
    ("madalyon", "Madalyon"), ("dokuma", "Dokuma"), ("yildiz", "Yıldız"),
    ("altigen", "Altıgen"), ("dalga", "Dalga"), ("baklava", "Baklava"),
    ("gunes", "Güneş"), ("labirent", "Labirent"),
]

# Yoğunluk: desenin sıklığı. Çizimde ağ adımını ve motif tekrarını ölçekler.
YOGUNLUKLAR = [
    ("seyrek", "Seyrek", 0.55), ("acik", "Açık", 0.78),
    ("dengeli", "Dengeli", 1.00), ("sik", "Sık", 1.32),
    ("yogun", "Yoğun", 1.70),
]

# Üç renk ailesi. Tonlar çemberde birbirinden UZAK seçildi; doygunluk
# `gorunur_mesafe`'nin ölçebileceği bandın üstünde tutuldu.
AILELER = [
    ("gece",  "Gece",  0.58, 0.62, 0.30, 0.55),    # ton, doygunluk, gövde v, vurgu v
    ("kor",   "Kor",   0.03, 0.66, 0.32, 0.62),
    ("orman", "Orman", 0.36, 0.55, 0.28, 0.58),
]

ROZET_ADIM = 2      # her 2 rozette bir yeni arka açılır


def _hex(h, s, v):
    r, g, b = colorsys.hsv_to_rgb(h % 1.0, s, v)
    return "#%02X%02X%02X" % (round(r * 255), round(g * 255), round(b * 255))


def _hs_from_hex(hx):
    """YUVARLAMADAN SONRA ölç. HSV→hex dönüşümü tonu kaydırır; ölçümü
    dönüşümden önce yapmak, ekranda çakışan iki rengi 'ayrı' saydırır."""
    r = int(hx[1:3], 16) / 255.0
    g = int(hx[3:5], 16) / 255.0
    b = int(hx[5:7], 16) / 255.0
    h, s, _v = colorsys.rgb_to_hsv(r, g, b)
    return (h, s)


DOYGUNLUK_TABANI = 0.35     # varyant.gd ile aynı


def gorunur_mesafe(a, b):
    """`addons/umuty_engine/scripts/varyant.gd::gorunur_mesafe` ile aynı
    hesap — üretici ile oyun aynı ölçüyü kullansın diye birebir taşındı."""
    en_dusuk = min(a[1], b[1])
    if en_dusuk < 0.08:
        return 0.0
    d = abs(a[0] - b[0])
    ton = min(d, 1.0 - d)
    return ton * min(en_dusuk / DOYGUNLUK_TABANI, 1.0)


def uret():
    out = []
    i = 0
    for ai, (aid, aad, ton, doy, gov_v, vur_v) in enumerate(AILELER):
        for mi, (mid, mad) in enumerate(MOTIFLER):
            for yi, (yid, yad, ols) in enumerate(YOGUNLUKLAR):
                # Yoğunluk değeri de parlaklığı hafifçe oynatıyor: yoğun
                # desen daha koyu bir gövde ister, yoksa desen gövdeyi yer.
                gv = gov_v * (1.12 - 0.10 * yi)
                back = _hex(ton, doy, gv)
                accent = _hex(ton + 0.045, doy * 0.78, vur_v)
                out.append({
                    "id": "arka_%03d" % i,
                    "ad": "%s %s %s" % (aad, mad, yad),
                    "aile": aid,
                    "motif": mi,
                    "motif_ad": mid,
                    "yogunluk": yi,
                    "yogunluk_ad": yid,
                    "yogunluk_olcek": ols,
                    "back": back,
                    "accent": accent,
                    "rozet": i * ROZET_ADIM,
                })
                i += 1
    return out


def dogrula(arkalar):
    hata = []
    if len(arkalar) != 120:
        hata.append("arka sayısı %d, 120 bekleniyor" % len(arkalar))

    # ── AYIRT EDİLEBİLİRLİK ────────────────────────────────────────────────
    # İki arka ancak (geometri, yoğunluk, ton) üçlüsünün EN AZ BİRİNDE
    # ayrılıyorsa ayrıdır. Aynı motif + aynı yoğunlukta kalan çiftin tonu
    # ölçülebilir uzaklıkta olmalı.
    en_yakin = 9.0
    en_yakin_cift = ""
    for i in range(len(arkalar)):
        for j in range(i + 1, len(arkalar)):
            a, b = arkalar[i], arkalar[j]
            if a["motif"] != b["motif"] or a["yogunluk"] != b["yogunluk"]:
                continue          # biçim zaten ayırıyor
            d = gorunur_mesafe(_hs_from_hex(a["back"]), _hs_from_hex(b["back"]))
            if d < en_yakin:
                en_yakin = d
                en_yakin_cift = "%s ↔ %s" % (a["ad"], b["ad"])
            if d < 0.04:
                hata.append("%s ile %s aynı biçimde ve tonları ayırt edilemiyor (%.4f)"
                            % (a["ad"], b["ad"], d))

    # Biçim ekseni tek başına kaç varyant veriyor: renk çıkarılsa geriye ne
    # kalır? Bu sayı düşükse ayrım aslında renge yaslanıyordur.
    bicimler = set((a["motif"], a["yogunluk"]) for a in arkalar)
    if len(bicimler) < 40:
        hata.append("renk çıkarılınca yalnız %d biçim kalıyor — ayrım renge yaslı"
                    % len(bicimler))

    # Kimlikler tekil
    ids = [a["id"] for a in arkalar]
    if len(ids) != len(set(ids)):
        hata.append("tekrarlayan kimlik var")

    # Açılış ulaşılabilir mi: 240 rozet var, en pahalı arka onun altında olmalı.
    en_pahali = max(a["rozet"] for a in arkalar)
    if en_pahali > 240:
        hata.append("en pahalı arka %d rozet istiyor, oyunda 240 rozet var — ulaşılamaz"
                    % en_pahali)
    if min(a["rozet"] for a in arkalar) != 0:
        hata.append("hiçbir arka baştan açık değil")
    return hata, en_yakin, en_yakin_cift


def main():
    arkalar = uret()
    hata, en_yakin, cift = dogrula(arkalar)
    if hata:
        for h in hata[:12]:
            print("HATA: " + h)
        raise SystemExit(1)
    yol = os.path.normpath(CIKTI)
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with open(yol, "w", encoding="utf-8") as f:
        json.dump({"arkalar": arkalar}, f, ensure_ascii=False, indent=1)
    print("[arka] %d kart arkası = %d geometri × %d yoğunluk × %d renk ailesi"
          % (len(arkalar), len(MOTIFLER), len(YOGUNLUKLAR), len(AILELER)))
    print("[arka] renk çıkarılsa geriye kalan biçim sayısı: %d"
          % len(set((a["motif"], a["yogunluk"]) for a in arkalar)))
    print("[arka] aynı biçimdeki en yakın ton çifti: %s (%.4f · eşik 0,04)"
          % (cift, en_yakin))
    print("[arka] kap: 120 katalogda · biri kuşanılır · açılış 0-%d rozet (oyunda 240)"
          % max(a["rozet"] for a in arkalar))


if __name__ == "__main__":
    main()
