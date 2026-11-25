#!/usr/bin/env python3
"""Umuty QA — SİLUET ÖLÇERİ.

NEDEN VAR: "akılda kalıcı bir siluet değil" bir histir; düzeldiğini ancak
sayıyla kanıtlayabiliriz. Karakter tasarımının en sert testi ŞUDUR: figürü
tamamen siyaha boyayıp küçültün. Tanınabiliyorsa siluet iyidir; tanınmıyorsa
renk, doku ve yüz ayrıntısı onu kurtaramaz.

Subway Surfers'ın Jake'i, Mario, Kirby, Among Us mürettebatı — hepsi
gölgesinden tanınır. Bir küre ise hiçbir şeyden ayırt edilemez.

ÖLÇÜLEN DÖRT ŞEY

  daire_farki   Siluetin mükemmel bir daireden ne kadar uzak olduğu.
                Küre gövdeli bir figür burada 0'a yaklaşır ve bu, akılda
                kalıcılığın matematiksel yokluğudur. 0.18+ hedef.

  centinti      Dış hatta kaç belirgin çıkıntı/girinti var (konveks örtüden
                sapma). Tek parça yuvarlak gövdede 0; kulak, anten, saç,
                pelerin gibi imza öğeleri bunu yükseltir. 0.06+ hedef.

  oran          Yükseklik/genişlik. 1.0 tam yuvarlak — en unutulur oran.
                Ticari karakterler ya uzun (0.55) ya bodur (1.7) tarafta
                durur; 0.85–1.15 arası "kararsız" bölgedir.

  denge         Sol-yarı ile sağ-yarının farkı. Tam simetri (0) sterildir;
                küçük asimetri (tek taraflı aksesuar, eğik duruş) figürü
                akılda kalıcı yapar. 0.04+ hedef, 0.25 üstü ise dengesiz.

Kullanım: python3 tools/qa/silhouette.py kare.png [kare2.png ...]
Girdi kareleri DÜZ ZEMİN üstünde tek figür içermeli (bkz. tools/qa/char_shot.gd).
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image

ESIKLER = [("daire_farki", 0.18, None), ("centinti", 0.06, None),
           ("oran", None, None), ("denge", 0.04, 0.25)]


def _maske(path: str, esik: int = 40) -> tuple[list[list[bool]], int, int]:
    """Figürü zeminden ayır. Zemin rengi köşelerden okunur."""
    im = Image.open(path).convert("RGB")
    im.thumbnail((160, 160))
    w, h = im.size
    px = im.load()
    zemin = px[0, 0]
    m = [[False] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            d = abs(r - zemin[0]) + abs(g - zemin[1]) + abs(b - zemin[2])
            m[y][x] = d > esik
    return m, w, h


def _kutu(m, w, h):
    xs = [x for y in range(h) for x in range(w) if m[y][x]]
    ys = [y for y in range(h) for x in range(w) if m[y][x]]
    if not xs:
        return None
    return min(xs), min(ys), max(xs), max(ys)


def analiz(path: str) -> dict:
    m, w, h = _maske(path)
    kutu = _kutu(m, w, h)
    if kutu is None:
        return {"daire_farki": 0.0, "centinti": 0.0, "oran": 0.0, "denge": 0.0}
    x0, y0, x1, y1 = kutu
    gw = max(x1 - x0 + 1, 1)
    gh = max(y1 - y0 + 1, 1)
    alan = sum(1 for y in range(y0, y1 + 1) for x in range(x0, x1 + 1) if m[y][x])

    # ── DAİRE FARKI: aynı alana sahip dairenin maskesiyle örtüşmeme oranı ───
    cx = (x0 + x1) / 2.0
    cy = (y0 + y1) / 2.0
    r = (alan / 3.14159) ** 0.5
    fark = 0
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            daire = ((x - cx) ** 2 + (y - cy) ** 2) <= r * r
            if daire != m[y][x]:
                fark += 1
    daire_farki = fark / max(alan, 1)

    # ── ÇENTİNTİ: satır bazlı genişlik profilinin ikinci farkı ──────────────
    # Düzgün yuvarlak bir gövdede profil pürüzsüzdür; kulak/anten/pelerin gibi
    # imza öğeleri profilde ani sıçrama yapar.
    prof = []
    for y in range(y0, y1 + 1):
        satir = [x for x in range(x0, x1 + 1) if m[y][x]]
        prof.append((max(satir) - min(satir) + 1) if satir else 0)
    cent = 0.0
    for i in range(1, len(prof) - 1):
        ikinci = abs(prof[i - 1] - 2 * prof[i] + prof[i + 1])
        if ikinci > gw * 0.10:
            cent += ikinci / float(gw)
    centinti = cent / max(len(prof), 1)

    # ── DENGE: sol/sağ yarı farkı ──────────────────────────────────────────
    sol = sum(1 for y in range(y0, y1 + 1) for x in range(x0, int(cx)) if m[y][x])
    sag = sum(1 for y in range(y0, y1 + 1) for x in range(int(cx), x1 + 1) if m[y][x])
    denge = abs(sol - sag) / max(sol + sag, 1)

    return {"daire_farki": daire_farki, "centinti": centinti,
            "oran": gh / float(gw), "denge": denge}


def _isaret(ad: str, v: float) -> str:
    for nm, alt, ust in ESIKLER:
        if nm != ad:
            continue
        if ad == "oran":
            # 0.85–1.15 "kararsız bölge": ne uzun ne bodur, yani karaktersiz.
            return "✗" if 0.85 <= v <= 1.15 else "✓"
        if alt is not None and v < alt:
            return "✗"
        if ust is not None and v > ust:
            return "✗"
        return "✓"
    return " "


def main(argv: list[str]) -> int:
    if not argv:
        print(__doc__)
        return 2
    basliklar = [e[0] for e in ESIKLER]
    print("%-26s %s" % ("kare", "  ".join("%12s" % b for b in basliklar)))
    kotu = 0
    for p in argv:
        if not Path(p).exists():
            print("%-26s (dosya yok)" % Path(p).name)
            kotu += 1
            continue
        a = analiz(p)
        satir = "%-26s" % Path(p).name
        for b in basliklar:
            satir += "  %9.3f %s" % (a[b], _isaret(b, a[b]))
        print(satir)
        kotu += sum(1 for b in basliklar if _isaret(b, a[b]) == "✗")
    print("\ntoplam başarısız gösterge: %d" % kotu)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
