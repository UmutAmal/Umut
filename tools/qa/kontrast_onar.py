#!/usr/bin/env python3
"""Umuty QA — KONTRAST ONARICISI.

`kontrast.py` kırmızı verdiğinde bu araç palet rollerini DÜZELTİR: her kırık
(yazı, zemin) çifti için yazı rolünün rampasında eşiği geçen EN YAKIN kademeyi
arar ve `roller` eşlemesini ona çevirir.

NEDEN KADEME, NEDEN YENİ RENK
=============================
Palet iki katmanlı: ilkel rampa (ton × 9 kademe) ve anlamsal rol. Rolü yeni
bir RGB'ye bağlamak rampayı anlamsızlaştırır ve `palet.py`nin ΔE kapısını
kırar. Kademe içinde kalmak, hem kontrastı düzeltir hem paletin tek kaynak
olma özelliğini korur.

NE ZAMAN DOKUNMAZ
=================
Zemin rolü yazı rolüyle aynıysa (sudoku-mozaik'te `metin` = `zemin` = k900)
sorun kademede değil EŞLEMEDEDİR; araç bunu ayrı raporlar ve yazı rolünü
zeminin karşıt ucuna taşır.

Kullanım:
    python3 tools/qa/kontrast.py --onar          # önce göster
    python3 tools/qa/kontrast.py --onar --yaz    # uygula
"""

from __future__ import annotations

import argparse
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import kontrast as K  # noqa: E402


def _kademe_ara(rampa: list, zemin, esik: float, mevcut_k: int) -> int | None:
    """Eşiği geçen, mevcut kademeye EN YAKIN kademeyi döner (k100..k900)."""
    en_iyi = None
    en_yakin = 999
    for k in range(100, 1000, 100):
        idx = max(0, min(8, 9 - (k // 100)))
        if K.oran(rampa[idx], zemin) >= esik:
            uzaklik = abs(k - mevcut_k)
            if uzaklik < en_yakin:
                en_yakin = uzaklik
                en_iyi = k
    return en_iyi


def onar(oyun: str, yaz: bool) -> tuple[int, list[str]]:
    yol = K.GAMES / oyun / "assets" / "palet.tres"
    if not yol.exists():
        return 0, []
    rampalar, roller = K.palet_oku(yol)
    if not rampalar or not roller:
        return 0, []
    metin = yol.read_text(encoding="utf-8")
    # Rol başına ADAYLAR toplanır, sonra TEK hedef seçilir: aynı rol iki farklı
    # zeminde kullanılıyorsa (card-royale `metin_soluk` hem `zemin` hem `panel`
    # üstünde) iki ayrı kademe yazmak son yazanın kazanması demek olurdu.
    adaylar: dict[str, list[tuple[float, str, int]]] = {}
    rapor: list[str] = []

    for yazi, zemin, buyuk in K.CIFTLER:
        kullanilan = yazi
        for ek in K.YAZI_VARYANTLARI:
            if yazi + ek in roller:
                kullanilan = yazi + ek
                break
        if kullanilan not in roller or zemin not in roller:
            continue
        a = K.renk(rampalar, roller, kullanilan)
        b = K.renk(rampalar, roller, zemin)
        if a is None or b is None:
            continue
        esik = K.BUYUK_ESIK if buyuk else K.NORMAL_ESIK
        if K.oran(a, b) >= esik:
            continue
        rampa_adi, mevcut_k = roller[kullanilan]
        rampa = rampalar.get(rampa_adi)
        if not rampa:
            continue
        yeni = _kademe_ara(rampa, b, esik, mevcut_k)
        if yeni is None:
            rapor.append(f"  ! {oyun:14} {kullanilan}: rampa içinde eşiği geçen "
                         f"kademe YOK (rampa {rampa_adi})")
            continue
        adaylar.setdefault(kullanilan, []).append((esik, rampa_adi, yeni))

    degisim: dict[str, tuple[str, int]] = {}
    for rol, liste in adaylar.items():
        rampa_adi = liste[0][1]
        # TÜM çiftleri geçen kademe: adayların en uzağı (en yüksek kontrast).
        mevcut_k = roller[rol][1]
        hedef = max(liste, key=lambda t: abs(t[2] - mevcut_k))[2]
        degisim[rol] = (rampa_adi, hedef)
        rapor.append(f"  ~ {oyun:14} {rol}: {rampa_adi}.k{mevcut_k} → "
                     f"{rampa_adi}.k{hedef}")

    if yaz and degisim:
        for rol, (rampa_adi, k) in degisim.items():
            metin = re.sub(
                r'("%s":\s*")[a-z0-9]+\.k\d+(")' % re.escape(rol),
                r"\g<1>%s.k%d\g<2>" % (rampa_adi, k),
                metin)
        yol.write_text(metin, encoding="utf-8")
    return len(degisim), rapor


def main() -> int:
    ap = argparse.ArgumentParser(description="Kontrast onarıcısı")
    ap.add_argument("--oyun", default="")
    ap.add_argument("--yaz", action="store_true")
    a = ap.parse_args()
    oyunlar = [a.oyun] if a.oyun else K._oyunlar()
    toplam = 0
    for o in oyunlar:
        n, rapor = onar(o, a.yaz)
        toplam += n
        for s in rapor:
            print(s)
    print(f"\n[onar] {toplam} rol {'YAZILDI' if a.yaz else 'değişecek (--yaz ile uygula)'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
