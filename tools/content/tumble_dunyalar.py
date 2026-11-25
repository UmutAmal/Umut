#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-tumble DÜNYA PALETİ ÜRETECİ — 4 → 32.

═══════════════════════════════════════════════════════════════════════════
32 GÖKYÜZÜ TONU AYIRT EDİLEMEZ — ÖLÇÜLDÜ
═══════════════════════════════════════════════════════════════════════════

32 dünyayı yalnız gökyüzü tonuyla ayırmak 360/32 = **11,25°** aralık verir.
`varyant.gd` eşiği 0,04 ton = **14,4°**. Yani oyuncu 32 değil ~25 dünya görür
ve komşu dünyalar birbirinin kopyası gibi durur.

İkinci eksen **GÜN VAKTİ**: gündüz · altın saat · alacakaranlık · gece.
8 ton × 4 vakit = 32, ve aynı vakitteki iki dünya arasında **45°** kalıyor.
Vakit yalnız renk değil DEĞER de değiştirdiği için iki eksen birbirini
güçlendiriyor — gece bir dünya, gündüz aynı tondaki dünyadan bir bakışta
ayrılır.

═══════════════════════════════════════════════════════════════════════════
OKUNURLUK ŞARTI — BU OYUNDA ÖLÇÜLMÜŞ BİR KUSUR VAR
═══════════════════════════════════════════════════════════════════════════

`figureground.py` bu depoda figür–zemin kontrastını ölçüyor ve bibo-market'te
dokuz eşyanın dokuzu da 3:1 eşiğinin altına düşmüştü. Burada aynı risk
platform (`plank_top`) ile zemin (`grass`) arasında: platform zeminden
ayrılmazsa oyuncu nereye basacağını göremez ve bu görsel bir tercih değil
OYNANABİLİRLİK kusurudur.

Üreteç her paletin plank/grass kontrastını hesaplıyor ve eşiğin altındakini
REDDEDİYOR.
"""
import json, os, sys, colorsys, re

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "bibo-tumble"))
ESIK = 2.6      # plank/grass ayrımı için asgari kontrast

# (id, ad, doygunluk/parlaklık ayarları) — dört gün vakti
VAKIT = [
    ("gunduz",  "Gündüz",        {"sky_v": 0.88, "sun_e": 0.90, "amb_e": 0.52, "koyu": 0.00}),
    ("altin",   "Altın Saat",    {"sky_v": 0.78, "sun_e": 1.00, "amb_e": 0.48, "koyu": 0.10}),
    ("alaca",   "Alacakaranlık", {"sky_v": 0.52, "sun_e": 0.70, "amb_e": 0.58, "koyu": 0.28}),
    ("gece",    "Gece",          {"sky_v": 0.26, "sun_e": 0.55, "amb_e": 0.62, "koyu": 0.48}),
]

TON_AD = ["Çatılar", "Şantiye", "Gökyüzü", "Orman",
          "Deniz", "Çöl", "Buzul", "Volkan"]


def isik(c):
    o = []
    for k in c:
        x = k / 255.0
        o.append(x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4)
    return 0.2126 * o[0] + 0.7152 * o[1] + 0.0722 * o[2]


def kontrast(a, b):
    la, lb = isik(a), isik(b)
    if la < lb:
        la, lb = lb, la
    return (la + 0.05) / (lb + 0.05)


def rgb(h, s, v):
    r, g, b = colorsys.hsv_to_rgb(h % 1.0, max(0.0, min(1.0, s)), max(0.0, min(1.0, v)))
    return (int(r * 255), int(g * 255), int(b * 255))


def hx(c):
    return "#%02X%02X%02X" % c


def uret():
    hatalar = []
    TON = 8
    aralik = 360.0 / TON
    esik_ton = 0.04 * 360.0
    if aralik < esik_ton:
        hatalar.append("ton aralığı %.1f° — eşik %.1f°" % (aralik, esik_ton))

    dunyalar = []
    i = 0
    for ti in range(TON):
        h = ti / float(TON)
        for vid, vad, vk in VAKIT:
            koyu = vk["koyu"]
            sky_top = rgb(h + 0.02, 0.62, vk["sky_v"])
            sky_hor = rgb(h + 0.06, 0.28, min(vk["sky_v"] + 0.22, 1.0))
            fog = rgb(h + 0.05, 0.18, min(vk["sky_v"] + 0.18, 1.0))
            # ── PLATFORM ZEMİNDEN AYRILMALI ────────────────────────────────
            # Zemin karanlıksa platform açık, aydınlıksa koyu seçilir; sonra
            # kontrast ölçülüp eşiği geçene kadar açılıp koyultulur.
            grass = rgb(h + 0.33, 0.55, max(0.14, 0.42 - koyu * 0.55))
            plank_top = None
            for pv in [0.72, 0.80, 0.64, 0.88, 0.56, 0.95]:
                aday = rgb(h + 0.10, 0.30, pv)
                if kontrast(aday, grass) >= ESIK:
                    plank_top = aday
                    break
            if plank_top is None:
                plank_top = (255, 255, 255)
            if kontrast(plank_top, grass) < ESIK:
                hatalar.append("%s %s: platform/zemin kontrastı %.2f — eşik %.2f"
                               % (TON_AD[ti], vad, kontrast(plank_top, grass), ESIK))
            plank_body = tuple(int(x * 0.62) for x in plank_top)
            dunyalar.append({
                "id": "d%02d" % i,
                "name": ("%s — %s" % (TON_AD[ti], vad)).upper(),
                "ton_indeks": ti, "vakit": vid,
                "bands": [hx(rgb(h + 0.30, 0.45, 0.24 - koyu * 0.14)),
                          hx(rgb(h + 0.36, 0.38, 0.36 - koyu * 0.18)),
                          hx(rgb(h + 0.42, 0.24, 0.48 - koyu * 0.22))],
                "sky_top": hx(sky_top), "sky_hor": hx(sky_hor), "fog": hx(fog),
                "plank_body": hx(plank_body), "plank_top": hx(plank_top),
                "sun": hx(rgb(h + 0.08, 0.12, min(1.0, 0.98 - koyu * 0.30))),
                "sun_e": vk["sun_e"], "amb": hx(rgb(h + 0.55, 0.14, 0.82 - koyu * 0.38)),
                "amb_e": vk["amb_e"], "grass": hx(grass),
            })
            i += 1

    if len(dunyalar) != 32:
        hatalar.append("%d dünya — 32 olmalı" % len(dunyalar))
    adlar = [d["name"] for d in dunyalar]
    if len(adlar) != len(set(adlar)):
        hatalar.append("dünya adı yineleniyor")
    # AYNI VAKİTTE TON TEKRARI YASAK
    for vid, _v, _k in VAKIT:
        t = [d["ton_indeks"] for d in dunyalar if d["vakit"] == vid]
        if len(t) != len(set(t)):
            hatalar.append("'%s' vaktinde ton tekrarı" % vid)

    if hatalar:
        for h2 in hatalar[:12]:
            print("HATA: %s" % h2)
        return 1

    yol = os.path.join(KOK, "data", "content", "dunyalar.json")
    json.dump({"dunyalar": dunyalar}, open(yol, "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    en_dusuk = min(kontrast(tuple(int(d["plank_top"][k:k+2], 16) for k in (1, 3, 5)),
                            tuple(int(d["grass"][k:k+2], 16) for k in (1, 3, 5)))
                   for d in dunyalar)
    print("[dunya] %d dünya = %d ton × %d vakit · ton aralığı %.1f° (eşik %.1f°)"
          % (len(dunyalar), TON, len(VAKIT), aralik, esik_ton))
    print("[dunya] en düşük platform/zemin kontrastı: %.2f (eşik %.2f)" % (en_dusuk, ESIK))
    return 0


if __name__ == "__main__":
    sys.exit(uret())
