#!/usr/bin/env python3
"""Umuty — LOOK-DEV KAPISI: bir kare EV GÖRÜNÜŞÜNDE mi?

NEDEN VAR
─────────
Deponun 44 ölçüm aracı "kusur var mı" diye sorar. Hiçbiri "STİLDE Mİ" diye
sormaz. Sonuç: cila işinin kabul ölçütü yoktu, dolayısıyla cila hiç bitmedi
(bkz. `docs/SIRA_VE_SURE.md` Adım 1).

HEDEF İCAT EDİLMEDİ, ÖLÇÜLDÜ. Deponun en güçlü dört karesi (aurora-2048,
card-royale, okey-classic, bibo-dash) şaşırtıcı biçimde aynı değer yapısında
çıktı. Referans bandı o dörtlüden türetildi — yani ev görünüşü zaten vardı,
yazılı değildi.

NE ÖLÇER
────────
· değer dağılımı: koyu (V<0.25) · orta (0.25≤V<0.60) · açık (V≥0.60)
· ortalama doygunluk (HSV S)

NE ÖLÇMEZ — ve bunu söylemek zorundadır
───────────────────────────────────────
Kompozisyon, siluet okunurluğu, tipografi, animasyon. Bu kapı "palet ve
değer yapısı evin mi" sorusuna cevap verir, "güzel mi" sorusuna DEĞİL.
Yeşil olması güzel olduğu anlamına gelmez; kırmızı olması ise görüntünün
ailenin dışına düştüğünü kesin olarak söyler.

GÜNDÜZ/GECE UYARISI: aynı oyunun gündüz ve gece karesi bambaşka çıkar.
Kareyi oyunun TEMSİL EDEN anından al, rastgele bir andan değil.

Kullanım:
    python3 tools/qa/lookdev.py kare.png [kare2.png ...]
    python3 tools/qa/lookdev.py --kendini-sina
"""
from __future__ import annotations

import argparse
import colorsys
import sys
from pathlib import Path

from PIL import Image

## Referans bandı — `docs/lookdev/olcum.json` içindeki güçlü dörtlüden.
## Değiştirmek bir SANAT YÖNÜ KARARIDIR; sayıyı elle oynatmadan önce
## bandı üreten kareleri değiştir.
BAND = {
    "koyu":      (0.508, 0.619),
    "orta":      (0.251, 0.398),
    "acik":      (0.078, 0.236),
    "doygunluk": (0.412, 0.640),
}
## Bant dar olduğu için pay bırakılır: kenarın bu kadar dışı "sınırda".
PAY = 0.05


def olc(yol: Path) -> dict:
    """Karenin değer dağılımı ve ortalama doygunluğu."""
    im = Image.open(yol).convert("RGB")
    g = 160
    im = im.resize((g, max(1, round(g * im.size[1] / im.size[0]))))
    px = list(im.getdata())
    hsv = [colorsys.rgb_to_hsv(r / 255, gg / 255, b / 255) for r, gg, b in px]
    vs = [v for _, _, v in hsv]
    ss = [s for _, s, _ in hsv]
    n = len(vs)
    return {
        "koyu": sum(1 for v in vs if v < 0.25) / n,
        "orta": sum(1 for v in vs if 0.25 <= v < 0.60) / n,
        "acik": sum(1 for v in vs if v >= 0.60) / n,
        "doygunluk": sum(ss) / n,
    }


def yargi(d: dict) -> tuple[str, list[str]]:
    """Üç durumlu hüküm. ORTA DURUM ŞART: bant dar, ikili hüküm
    sınırdaki kareyi haksız yere kırmızı gösterirdi."""
    sapma: list[str] = []
    sinirda = False
    for k, (alt, ust) in BAND.items():
        v = d[k]
        if v < alt - PAY or v > ust + PAY:
            sapma.append("%s=%.2f (bant %.2f-%.2f)" % (k, v, alt, ust))
        elif v < alt or v > ust:
            sinirda = True
    if sapma:
        return "DIŞARIDA", sapma
    return ("SINIRDA", []) if sinirda else ("EVDE", [])


def kendini_sina() -> int:
    gecen = basarisiz = 0

    def s(ad, olan, bek):
        nonlocal gecen, basarisiz
        if olan == bek:
            gecen += 1
        else:
            basarisiz += 1
            print("  ✗ %s\n      olan=%r beklenen=%r" % (ad, olan, bek))

    orta = {k: (a + b) / 2 for k, (a, b) in BAND.items()}
    s("bandın ortası EVDE", yargi(orta)[0], "EVDE")

    # KARŞI SINAMA: ölçülen gerçek kusurlu kare DIŞARIDA çıkmalı.
    bash = {"koyu": 0.23, "orta": 0.59, "acik": 0.19, "doygunluk": 0.26}
    hal, sap = yargi(bash)
    s("bibo-bash meydanı DIŞARIDA", hal, "DIŞARIDA")
    s("  ve üç sapma bildirilir", len(sap), 3)

    nh = {"koyu": 0.04, "orta": 0.37, "acik": 0.59, "doygunluk": 0.46}
    s("night-hunt gündüz karesi DIŞARIDA", yargi(nh)[0], "DIŞARIDA")

    # Güçlü dörtlünün kendisi DIŞARIDA ÇIKMAMALI — bandı onlar üretti.
    for ad, d in {
        "aurora": {"koyu": .53, "orta": .33, "acik": .14, "doygunluk": .56},
        "royale": {"koyu": .52, "orta": .39, "acik": .08, "doygunluk": .58},
        "okey":   {"koyu": .61, "orta": .29, "acik": .10, "doygunluk": .42},
        "dash":   {"koyu": .51, "orta": .26, "acik": .23, "doygunluk": .63},
    }.items():
        s("%s dışarıda DEĞİL" % ad, yargi(d)[0] != "DIŞARIDA", True)

    # Payın içindeki küçük sapma SINIRDA olmalı, DIŞARIDA değil
    hafif = dict(orta); hafif["koyu"] = BAND["koyu"][0] - 0.03
    s("paya düşen sapma SINIRDA", yargi(hafif)[0], "SINIRDA")

    print("\nkendini sınama: %d geçti, %d düştü" % (gecen, basarisiz))
    return 0 if basarisiz == 0 else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("kareler", nargs="*")
    ap.add_argument("--kendini-sina", action="store_true")
    a = ap.parse_args()
    if a.kendini_sina:
        return kendini_sina()
    if not a.kareler:
        print("kare ver ya da --kendini-sina")
        return 1
    kotu = 0
    print("%-34s %5s %5s %5s %7s  %s" % ("kare", "koyu", "orta", "açık", "doygun", "hüküm"))
    for y in a.kareler:
        p = Path(y)
        if not p.exists():
            print("%-34s  (dosya yok)" % y)
            kotu += 1
            continue
        d = olc(p)
        hal, sap = yargi(d)
        print("%-34s %5.2f %5.2f %5.2f %7.2f  %s" % (
            p.name, d["koyu"], d["orta"], d["acik"], d["doygunluk"], hal))
        for sp in sap:
            print("%34s   ! %s" % ("", sp))
        if hal == "DIŞARIDA":
            kotu += 1
    print("\n[lookdev] -> %s" % ("DIKKAT" if kotu else "TAMAM"))
    return 0
if __name__ == "__main__":
    sys.exit(main())
