#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-dash BİNEK ÜRETECİ — 24 binek.

═══════════════════════════════════════════════════════════════════════════
BİNEK SİSTEMİ HİÇ YOKTU — DOLDURMA DEĞİL, SİSTEM YAZMA
═══════════════════════════════════════════════════════════════════════════

`tools/qa/icerik.py` "binek 0/24" diyordu ve bu sıfır GERÇEKTİ: depoda
`binek`/`mount`/`board` diye bir kavram hiç yok. night-hunt'ın yetenekleri
gibi, doldurulacak bir tablo değil kurulacak bir sistem.

═══════════════════════════════════════════════════════════════════════════
KAPALI FİİL KÜMESİ — 6 ETKİ, 24 KAYIT
═══════════════════════════════════════════════════════════════════════════

Bu depoda öğrenilen kural: 24 kod dalı test edilemez, 24 JSON satırı
sayılabilir. Binekler YENİ bir mekanik icat etmiyor; oyunda ZATEN olan güç
sistemini süreye ve kimliğe bağlıyor:

    miknatis · kalkan · x2 · roket   → `_apply_powerup` zaten tanıyor
    hiz · ziplama                    → mevcut değerlere çarpan

Altı etki, 24 binek: her etki dört bineğe düşüyor ve binekler süre/fiyat/
görünüm ile ayrılıyor.

═══════════════════════════════════════════════════════════════════════════
GÖRÜNÜR AYRIM — RENK TEK BAŞINA YETMEZ
═══════════════════════════════════════════════════════════════════════════

`varyant.gd` eşiği 0,04 ton = 14,4°. 24 bineği tek çembere dağıtmak 15,0°
verir — eşiğin hemen üstünde ama yuvarlama payı yok (bibo-bash kozmetiğinde
tam bu yüzden 25 tondan 24'e inilmişti).

Bu yüzden ikinci eksen: **biçim**. Kaykay · uçan tahta · paten · tekerlek.
Altı ton × dört biçim = 24, ve aynı biçimdeki iki binek arasında 60° var.
"""
import json, os, sys, colorsys, collections

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "bibo-dash"))
DATA = os.path.join(KOK, "data", "content")

# `main.gd::_apply_powerup` bunların ilk dördünü zaten tanıyor.
ETKILER = ["miknatis", "kalkan", "x2", "roket", "hiz", "ziplama"]
ETKI_AD = {"miknatis": "MIKNATIS", "kalkan": "KALKAN", "x2": "×2 SKOR",
           "roket": "ROKET", "hiz": "HIZ", "ziplama": "ZIPLAMA"}

BICIMLER = [("kaykay", "Kaykay"), ("ucan", "Uçan Tahta"),
            ("paten", "Paten"), ("teker", "Tek Teker")]

ADLAR = [
 "Şimşek","Kıvılcım","Kuyruklu","Bulut","Fırtına","Gölge",
 "Mercan","Zümrüt","Safir","Kehribar","Lav","Buzul",
 "Pusula","Kanat","Yıldız","Rüzgâr","Alev","Kar",
 "Nane","Karamel","Vişne","Limon","Gece","Şafak",
]


def uret():
    hatalar = []
    tonlar = 6
    aralik = 360.0 / tonlar
    esik = 0.04 * 360.0
    if aralik < esik:
        hatalar.append("ton aralığı %.1f° — eşik %.1f°" % (aralik, esik))

    binekler = []
    i = 0
    for ti in range(tonlar):
        for bi, (bid, bad) in enumerate(BICIMLER):
            etki = ETKILER[ti]
            h = ti / float(tonlar)
            s, v = {"kaykay": (0.70, 0.80), "ucan": (0.55, 0.95),
                    "paten": (0.85, 0.70), "teker": (0.45, 0.88)}[bid]
            r, g, b = colorsys.hsv_to_rgb(h, s, v)
            binekler.append({
                "id": "binek_%02d" % i,
                "ad": "%s %s" % (ADLAR[i], bad),
                "bicim": bid,
                "etki": etki,
                "etki_ad": ETKI_AD[etki],
                # Süre biçime göre: uçan tahta uzun ama pahalı, paten kısa ucuz.
                "sure": [5.0, 8.0, 4.0, 6.5][bi],
                "fiyat": 150 + i * 120,
                "ton_hex": "#%02X%02X%02X" % (int(r*255), int(g*255), int(b*255)),
                "ton_indeks": ti, "ton_toplam": tonlar,
            })
            i += 1

    # ── DENETİM ────────────────────────────────────────────────────────────
    if len(binekler) != 24:
        hatalar.append("%d binek — 24 olmalı" % len(binekler))
    idler = [x["id"] for x in binekler]
    if len(idler) != len(set(idler)):
        hatalar.append("kimlik yineleniyor")
    adlar = [x["ad"] for x in binekler]
    if len(adlar) != len(set(adlar)):
        hatalar.append("ad yineleniyor")
    say = collections.Counter(x["etki"] for x in binekler)
    for e in ETKILER:
        if say[e] != 4:
            hatalar.append("'%s' etkisi %d bineğe düşmüş — 4 olmalı" % (e, say[e]))
    # AYNI BİÇİMDE TON TEKRARI YASAK: ayırt edilemezler.
    for bid, _ in BICIMLER:
        t = [x["ton_indeks"] for x in binekler if x["bicim"] == bid]
        if len(t) != len(set(t)):
            hatalar.append("'%s' biçiminde ton tekrarı — ayırt edilemezler" % bid)
    # FİYAT ARTIYOR MU: aynı fiyata iki binek "hangisini alayım" sorusunu siler.
    f = [x["fiyat"] for x in binekler]
    if len(f) != len(set(f)):
        hatalar.append("aynı fiyata iki binek var")
    if f != sorted(f):
        hatalar.append("fiyat eğrisi artmıyor")

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    os.makedirs(DATA, exist_ok=True)
    json.dump({"binekler": binekler}, open(os.path.join(DATA, "binekler.json"), "w",
              encoding="utf-8"), ensure_ascii=False, indent=1)
    print("[binek] %d binek = %d ton × %d biçim · ton aralığı %.1f° (eşik %.1f°) ✓"
          % (len(binekler), tonlar, len(BICIMLER), aralik, esik))
    print("[binek] etki dağılımı: %s" % dict(say))
    return 0


if __name__ == "__main__":
    sys.exit(uret())
