#!/usr/bin/env python3
"""Umuty QA — BLOCK PUZZLE: "DOLU AMA TEMİZLENMEYEN HAT" ÖLÇERİ.

    python3 tools/qa/bp_tikali.py                  # taban · E · E3
    python3 tools/qa/bp_tikali.py --en 9 --oturum 60 --kisit mekik_secim

NEDEN VAR
─────────
`denge_bp.py` adayın KARAR ÜRETİP üretmediğini ölçüyor; OYNANABİLİRLİĞİ
ölçmüyor. E · MEKİK ailesinin kuralı "hat her renkten bir hücre içermeli"
ve bu kuralın doğrudan bir yan etkisi var: **bir hat dolabilir ama
temizlenmeyebilir.** Oyuncu için bu ya gerilimdir ya işkence — farkı
SÜREDE.

Bu araç üç sayı veriyor:

  hamle başına tıkalı hat   ekranda aynı anda kaç hat "dolu ama
                            temizlenmiyor" durumunda duruyor
  ortalama bekleme          bir hat tıkalı kaldıktan sonra kaç hamlede
                            çözülüyor
  en uzun bekleme           en kötü durum

⚠ TABANDA ÜÇÜ DE SIFIRDIR. Taban kuralında dolu hat her zaman temizlenir;
sıfır olmayan her değer adayın GETİRDİĞİ gerilimdir. Yani bu araç "ne kadar
kötü" demiyor, "yeni mekaniğin yükü ne kadar" diyor.

ÖLÇÜLDÜ (2026-11-19, 8×8, 40 oturum, `pol_goren`):

    TABAN                       0,00  ·   0,0 hamle  ·  en uzun  0
    E3 · MEKİK + RENK SEÇİMİ    0,15  ·   4,1 hamle  ·  en uzun 18
    E  · MEKİK                  0,48  ·   4,2 hamle  ·  en uzun 27

E3'ün üç teklifi üç FARKLI renk yapması tıkalı hat yükünü **üçte bire**
indiriyor (0,48 → 0,15) ve en kötü durumu 27'den 18 hamleye çekiyor —
bekleme süresi aynı kalıyor. Yani renk seçimi kuralı yumuşatmıyor
(kazanç +%55,8'de duruyor, bkz. `denge_bp.py`), yalnız oyuncunun
çaresiz kaldığı anları seyreltiyor.
"""
from __future__ import annotations

import argparse
import random
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import denge_bp as D  # noqa: E402


def olc(kisit: str, oturum: int) -> tuple[float, float, int]:
    """(hamle başına tıkalı hat, ortalama bekleme, en uzun bekleme)"""
    sureler: list[int] = []
    oranlar: list[float] = []
    for i in range(oturum):
        rng = random.Random(97_003 * i + 17)
        o = D.Oyun(kisit, rng)
        # hat → kaç hamledir tıkalı
        sayac: dict[tuple, int] = {}
        kare: list[int] = []
        while True:
            h = o.hamleler()
            if not h:
                break
            sec = D.pol_goren(o, h)
            if sec is None:
                break
            o.oyna(sec[0], sec[1], sec[2])
            tikali = [tuple(hat) for hat in D.SATIRLAR + D.SUTUNLAR
                      if all(o.tahta[c] != D.BOS for c in hat)]
            kare.append(len(tikali))
            simdi = set(tikali)
            for k in list(sayac):
                if k not in simdi:
                    sureler.append(sayac.pop(k))
            for k in simdi:
                sayac[k] = sayac.get(k, 0) + 1
            if o.hamle >= D.GUVENLIK_SINIRI:
                break
        sureler.extend(sayac.values())
        oranlar.append(statistics.fmean(kare) if kare else 0.0)
    return (statistics.fmean(oranlar) if oranlar else 0.0,
            statistics.fmean(sureler) if sureler else 0.0,
            max(sureler) if sureler else 0)


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--en", type=int, default=8)
    ap.add_argument("--oturum", type=int, default=40)
    ap.add_argument("--kisit", default="",
                    help="tek kısıt (boş = taban · mekik_secim · mekik)")
    a = ap.parse_args()

    D.tablolari_kur(a.en)
    hedefler = ([a.kisit] if a.kisit
                else ["taban", "mekik_secim", "mekik"])
    print("IZGARA %d×%d · %d oturum · politika `gören`\n" % (a.en, a.en, a.oturum))
    print("  %-28s %7s %10s %8s" %
          ("kısıt", "tıkalı", "bekleme", "en uzun"))
    for k in hedefler:
        oran, ort, uzun = olc(k, a.oturum)
        print("  %-28s %7.2f %9.1f %8d"
              % (D.KISIT_AD.get(k, k), oran, ort, uzun))
    print("\n⚠ Tabanda üçü de SIFIR olmalı: taban kuralında dolu hat her")
    print("   zaman temizlenir. Sıfır değilse ölçüm değil MODEL bozuktur.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
