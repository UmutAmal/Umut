#!/usr/bin/env python3
"""Umuty QA — GÖZLE TUR: her ekranı tek bir eksende baştan sona görmek.

NEDEN VAR: aynı ekrana defalarca bakmanın değeri, her turda BAŞKA bir eksende
bakmaktan gelir. Aynı dilde aynı orana 27 kez bakmak, 27 kez aynı şeyi
görmektir. Almanca en uzun kelimeleri, dar ekran kırpılmayı, geniş ekran
boyanmamış bandı gösterir — üçü de aynı koda bakar, üçü de başka şey bulur.

NE YAPAR: bütün oyun ekranlarını verilen dil/çözünürlükte çizdirir ve
gözle taranabilir KONTAKT SAYFALARI üretir (her hücrenin altında sahne adı).
Şüpheli bir hücre görülünce o sahne tek başına tam boyutta çizdirilir.

ESKİ SINIR — 2026-09-25'TE KALKTI:
Bu başlık yıllarca "dört bibo oyununda dil ekseni bu araçla ölçülemez" diyordu:
`Loc` autoload'ı kullanmıyorlar, kabuk kayıtta tercih yoksa işletim sisteminin
dilini okuyor, bu Mac de Türkçe. Doğruydu ama ARACIN kusuruydu, oyunun değil —
ve kapatılabilirmiş. `capture.py` artık kum havuzundaki kayıt dosyasına dil
tercihini önceden yazıyor (`_kayit_tohumla`), yani oyuncu dili seçmiş gibi
açılıyor. Dört oyunun dil turu artık masaüstünde yapılabiliyor.

Bu sınır dururken İSPANYOLCA TURUN KARELERİ ÇEKİLMİŞ AMA HİÇ BAKILMAMIŞTI;
bakıldığında dört oyun Türkçe görünüyordu ve bir an gerçek kusur sanıldı.
Ölçüm aracının sınırı, kusur gibi görünür — bu depoda kaçıncı kez.

TABLET EKSENİ — SİMÜLATÖRE GEREK YOK:
`--res 1032x1376` (iPad Pro 13" noktası) tam olarak iPad'in ortaya çıkardığı
durumu üretir. Tasarım 720×1280 ve gerdirme `expand` olduğu için telefonda
görüntü alanı hep 720 birim GENİŞ kalır, yalnız yükseklik büyür; iPad 4:3
olduğu için alan ilk kez YATAY büyür (~960 birim) ve `DESIGN.x`e bağlı her
yerleşim orada kırılır. §107'de card-royale'in sağ çeyreği simsiyah çıktı.
Bu bayrak o kusuru masaüstünde, saniyeler içinde gösterir — iOS simülatöründe
aynı kareyi almak oyun başına 2–6 dakika sürüyor.

Kullanım:
    python3 tools/qa/tur.py --lang de --etiket t03-almanca
    python3 tools/qa/tur.py --res 1080x2400 --etiket t07-uzun-ekran
    python3 tools/qa/tur.py --res 1032x1376 --etiket t10-tablet
"""
from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import REPO, shoot  # noqa: E402

from PIL import Image, ImageDraw  # noqa: E402

# Kart oyunları kendi sahnelerinde; kalan yedi oyun tek sahneli.
TEK_SAHNE = ["aurora-2048", "okey-classic", "night-hunt",
             "bibo-dash", "bibo-tumble", "bibo-market", "bibo-bash"]
SUTUN, SATIR = 4, 3          # sayfa başına 12 hücre
HUCRE = (360, 640)           # 720x1280'in yarısı


def hedefler() -> list[tuple[str, str]]:
    """[(proje, sahne)] — kart sahneleri + yedi oyunun ana sahnesi."""
    out: list[tuple[str, str]] = []
    kok = REPO / "games/card-royale/scenes"
    for p in sorted(kok.glob("*.tscn")):
        if p.stem != "Main":
            out.append(("games/card-royale", p.stem))
    out.append(("games/card-royale", "Main"))
    for g in TEK_SAHNE:
        out.append((f"games/{g}", ""))
    return out


def sayfala(kareler: list[tuple[str, Path]], cikti: Path, etiket: str) -> list[Path]:
    cikti.mkdir(parents=True, exist_ok=True)
    sayfalar: list[Path] = []
    per = SUTUN * SATIR
    for s in range(0, len(kareler), per):
        grup = kareler[s:s + per]
        w = SUTUN * HUCRE[0]
        h = SATIR * (HUCRE[1] + 22)
        sayfa = Image.new("RGB", (w, h), (16, 16, 20))
        ciz = ImageDraw.Draw(sayfa)
        for i, (ad, yol) in enumerate(grup):
            cx = (i % SUTUN) * HUCRE[0]
            cy = (i // SUTUN) * (HUCRE[1] + 22)
            try:
                im = Image.open(yol).convert("RGB")
                # EN-BOY KORUNUR: sıkıştırmak taşmayı gizler, kusuru saklar.
                im.thumbnail(HUCRE)
                sayfa.paste(im, (cx + (HUCRE[0] - im.width) // 2, cy))
            except Exception:
                ciz.rectangle([cx + 4, cy + 4, cx + HUCRE[0] - 4, cy + HUCRE[1] - 4],
                              outline=(200, 60, 60), width=3)
                ciz.text((cx + 12, cy + 12), "YAKALANAMADI", fill=(240, 120, 120))
            ciz.text((cx + 6, cy + HUCRE[1] + 4), ad, fill=(210, 210, 220))
        yol = cikti / f"{etiket}__s{s // per + 1:02d}.png"
        sayfa.save(yol)
        sayfalar.append(yol)
    return sayfalar


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--lang", default="")
    ap.add_argument("--res", default="")
    ap.add_argument("--etiket", required=True)
    ap.add_argument("--only", default="")
    a = ap.parse_args()

    if a.lang:
        os.environ["QA_LANG"] = a.lang
    else:
        os.environ.pop("QA_LANG", None)
    if a.res:
        os.environ["QA_RES"] = a.res
    else:
        os.environ.pop("QA_RES", None)

    ham = Path(os.environ.get("TUR_DIZIN", "/tmp")) / a.etiket
    ham.mkdir(parents=True, exist_ok=True)
    kareler: list[tuple[str, Path]] = []
    for proje, sahne in hedefler():
        ad = f"{Path(proje).name}:{sahne or 'main'}"
        if a.only and a.only.lower() not in ad.lower():
            continue
        hedef = ham / f"{Path(proje).name}__{sahne or 'main'}.png"
        p = shoot(proje, sahne, hedef)
        kareler.append((ad, hedef if (p and hedef.exists()) else hedef))
        print("  %-42s %s" % (ad, "ok" if hedef.exists() else "YAKALANAMADI"))
    sayfalar = sayfala(kareler, ham / "sayfalar", a.etiket)
    print("\n[tur] %d ekran · %d kontakt sayfası" % (len(kareler), len(sayfalar)))
    for s in sayfalar:
        print("   %s" % s)
    return 0


if __name__ == "__main__":
    sys.exit(main())
