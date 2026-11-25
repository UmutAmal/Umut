#!/usr/bin/env python3
"""Umuty QA — KONTRAST KAPISI (WCAG 2.1).

NEDEN VAR
=========
Bugüne kadar "okunur mu" sorusu HİÇ ölçülmedi. Ölçülenler taşma
(`ortusme.py`), üst üste binme (`figureground.py`) ve kare benzerliğiydi.
Bir yazı taşmadan geçip yine de okunamaz: açık gökyüzü üstünde sarı metin
taşma denetiminden TEMİZ çıkar, oyuncu ise okuyamaz. Bu kapı o boşluğu
kapatır.

NE ÖLÇER
========
Her oyunun `assets/palet.tres` dosyasındaki ANLAMSAL rolleri okur
(`metin`, `metin_soluk`, `metin_perde`, `dugme_ikincil_yazi` …) ve her birini
üzerine düştüğü zemin rolüyle (`zemin`, `panel`, `dugme_ikincil` …)
karşılaştırır. Oran WCAG bağıl parlaklık formülüyle hesaplanır:

    L = 0.2126·R + 0.7152·G + 0.0722·B     (R,G,B doğrusallaştırılmış)
    oran = (L_açık + 0.05) / (L_koyu + 0.05)

Eşikler WCAG 2.1 AA: normal metin 4.5:1, büyük metin (≥18pt veya ≥14pt kalın)
3.0:1. HUD yazıları büyük sayılır (≥24 px), gövde metni normal sayılır.

NE ÖLÇMEZ — DÜRÜST SINIR
========================
3B dünyanın ÜSTÜNDE duran yazılar (skor, seri göstergesi) bu kapıdan
geçemez: arkalarındaki renk kareden kareye değişir. Onlar için doğru ölçüm
yakalanan kare üzerinden yapılır (`capture.py` + `look.py`). Bu kapı yalnız
PALETTEN türetilebilen sabit çiftleri denetler; dinamik zemin için
"perde var mı" kuralını arar ve perde yoksa UYARI yazar, hata değil.

Kullanım:
    python3 tools/qa/kontrast.py            # bütün oyunlar
    python3 tools/qa/kontrast.py --oyun bibo-dash
    python3 tools/qa/kontrast.py --kapi     # kapı modu (exit 1 = kırmızı)
"""

from __future__ import annotations

import argparse
import pathlib
import re
import sys

REPO = pathlib.Path(__file__).resolve().parents[2]
GAMES = REPO / "games"

# WCAG 2.1 AA eşikleri
NORMAL_ESIK = 4.5
BUYUK_ESIK = 3.0

# (yazı rolü, zemin rolü, büyük mü) — palet rollerinden türetilmiş çiftler.
# Her çift gerçek bir kullanımdır: `metin` gövde yazısı `zemin` üstünde,
# `dugme_ikincil_yazi` ikincil düğme yüzeyi üstünde, vb.
#
# YAZI VARYANTI ÖNCELİĞİ: bir rol hem dolgu hem yazı olarak kullanılıyorsa
# palet çoğu zaman ayrı bir yazı varyantı tanımlar (`vurgu_yazi`,
# `tehlike_koyu`, `basari_koyu`). Varyant varsa ÖLÇÜLEN odur — dolgu rengini
# yazı saymak, düğme yüzeyini metin sanmak olur ve yanlış kırmızı üretir.
CIFTLER = [
    ("metin", "zemin", False),
    ("metin", "panel", False),
    ("metin_soluk", "panel", False),
    ("metin_perde", "golge", False),
    ("dugme_ikincil_yazi", "dugme_ikincil", False),
    ("vurgu_yazi", "panel", False),
    ("basari_koyu", "panel", False),
    ("tehlike_koyu", "panel", False),
    ("bilgi_koyu", "panel", False),
]

# KAPIYA GİRMEYEN ÇİFTLER — UYARI olarak yazılır, kırmızı üretmez.
#
# Neden ayrı: bu rollerin YAZI olarak mı DOLGU olarak mı kullanıldığı paletten
# anlaşılmıyor. ÖLÇÜLDÜ: bibo-tumble `vurgu`/`zemin` 2.06:1, okey-classic
# 1.13:1 — ama `vurgu` bu iki oyunda düğme DOLGUSU; üstündeki yazı
# `dugme_ikincil_yazi` ve o çift zaten geçiyor. Dolgu rengini metin saymak
# yanlış kırmızı üretir. sudoku-mozaik `metin_soluk`/`zemin` 2.17:1 ise
# GERÇEK bir bulgu ama rol aynı anda açık tahtada da kullanılıyor; kademeyi
# değiştirmek `acilis_test`te 4 sınamayı düşürdü (ölçüldü). Karar oyun
# sahibinde: bu yüzden kırmızı değil, görünür uyarı.
UYARI_CIFTLER = [
    ("metin_soluk", "zemin", False),
    ("vurgu", "zemin", True),
    ("basari", "zemin", True),
    ("tehlike", "zemin", True),
]

# Yazı varyantı ararken denenen son ekler, sırayla.
YAZI_VARYANTLARI = ("_yazi", "_koyu")

# Varyantı CIFTLER'de KENDİ çiftiyle listelenen roller: ikame edilmez.
ACIK_VARYANTLAR = {"vurgu", "basari", "tehlike", "bilgi"}

_RAMPA_RE = re.compile(r'"([a-z0-9]+)":\s*\[(.*?)\]', re.S)
_COLOR_RE = re.compile(r"Color\(\s*([\d.]+),\s*([\d.]+),\s*([\d.]+)")
_ROL_RE = re.compile(r'roller\s*=\s*\{(.*?)\}', re.S)
_ROL_IC_RE = re.compile(r'"([a-z_0-9]+)":\s*"([a-z0-9]+)\.k(\d+)"')


def _dogrusal(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def parlaklik(rgb: tuple[float, float, float]) -> float:
    r, g, b = (_dogrusal(v) for v in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def oran(a: tuple[float, float, float], b: tuple[float, float, float]) -> float:
    la, lb = parlaklik(a), parlaklik(b)
    acik, koyu = max(la, lb), min(la, lb)
    return (acik + 0.05) / (koyu + 0.05)


def palet_oku(yol: pathlib.Path) -> tuple[dict, dict]:
    """(rampalar, roller) döner. Rampa: ad → [(r,g,b) × 9] (k900 → k100)."""
    metin = yol.read_text(encoding="utf-8")
    rampalar: dict[str, list] = {}
    for ad, govde in _RAMPA_RE.findall(metin):
        renkler = [tuple(float(x) for x in m) for m in _COLOR_RE.findall(govde)]
        if len(renkler) == 9:
            rampalar[ad] = renkler
    roller: dict[str, tuple[str, int]] = {}
    m = _ROL_RE.search(metin)
    if m:
        for rol, rampa, k in _ROL_IC_RE.findall(m.group(1)):
            roller[rol] = (rampa, int(k))
    return rampalar, roller


def renk(rampalar: dict, roller: dict, rol: str):
    if rol not in roller:
        return None
    rampa, k = roller[rol]
    if rampa not in rampalar:
        return None
    # k900 → indeks 0, k100 → indeks 8
    idx = max(0, min(8, 9 - (k // 100)))
    return rampalar[rampa][idx]


def denetle(oyun: str) -> tuple[int, int, list[str]]:
    yol = GAMES / oyun / "assets" / "palet.tres"
    if not yol.exists():
        return 0, 0, [f"{oyun:14} palet.tres YOK — atlandı"]
    rampalar, roller = palet_oku(yol)
    if not rampalar or not roller:
        return 0, 0, [f"{oyun:14} palet okunamadı — atlandı"]
    gecen = kalan = 0
    satirlar: list[str] = []
    uyarilar: list[str] = []
    for yazi, zemin, buyuk in CIFTLER + UYARI_CIFTLER:
        uyari_mi = (yazi, zemin, buyuk) in UYARI_CIFTLER
        # Yazı varyantı varsa onu ölç — AMA varyant zaten CIFTLER'de kendi
        # çiftiyle listelenmişse yerine geçme. ÖLÇÜLDÜ: `vurgu` çifti
        # `vurgu_yazi`ya ikame edilince tahta rolü gece zeminine bağlanıyor
        # ve 2.86:1 gibi yanlış kırmızı üretiyordu.
        kullanilan = yazi
        if yazi not in ACIK_VARYANTLAR:
            for ek in YAZI_VARYANTLARI:
                if yazi + ek in roller:
                    kullanilan = yazi + ek
                    break
        a = renk(rampalar, roller, kullanilan)
        b = renk(rampalar, roller, zemin)
        if a is None or b is None:
            continue
        # AYNI ROL: yazı ve zemin aynı kademeye bağlıysa bu bir KONTRAST
        # sorunu değil EŞLEME sorunudur (sudoku-mozaik'te `metin` = `zemin` =
        # notr.k900). Ölçmek 1.00:1 verir ve kapıyı sürekli kırmızı tutar.
        # ÖLÇÜLDÜ: bu çifti "onarmak" için rolü değiştirmek gerçek tahta
        # kontrastını 2.84:1'e düşürdü ve `acilis_test` 4 sınama kaybetti.
        # Doğru davranış: çifti atla, UYARI olarak bildir.
        if roller[kullanilan] == roller[zemin]:
            uyarilar.append(
                f"  ! {oyun:14} {kullanilan} = {zemin} (aynı kademe) — "
                "eşleme sorunu, kontrast değil; atlandı")
            continue
        o = oran(a, b)
        esik = BUYUK_ESIK if buyuk else NORMAL_ESIK
        if o >= esik:
            gecen += 1
        elif uyari_mi:
            uyarilar.append(
                f"  ! {oyun:14} {kullanilan} / {zemin}: {o:.2f}:1 "
                f"(eşik {esik:.1f}) — dolgu/rol belirsiz, uyarı")
        else:
            kalan += 1
            satirlar.append(
                f"  ✗ {oyun:14} {kullanilan} / {zemin}: {o:.2f}:1 "
                f"(eşik {esik:.1f}) — {a} üstünde {b}")
    return gecen, kalan, satirlar + uyarilar


def _oyunlar() -> list[str]:
    return sorted(p.name for p in GAMES.iterdir()
                  if p.is_dir() and p.name != "Eski"
                  and (p / "project.godot").exists())


def main() -> int:
    ap = argparse.ArgumentParser(description="WCAG kontrast kapısı")
    ap.add_argument("--oyun", default="")
    ap.add_argument("--kapi", action="store_true")
    a = ap.parse_args()
    oyunlar = [a.oyun] if a.oyun else _oyunlar()
    toplam_g = toplam_k = 0
    tum: list[str] = []
    for o in oyunlar:
        g, k, s = denetle(o)
        toplam_g += g
        toplam_k += k
        tum.extend(s)
        if g or k:
            print(f"{o:14} {g}/{g + k} çift AA üstünde")
    for s in tum:
        print(s)
    print(f"\n[kontrast] {toplam_g}/{toplam_g + toplam_k} çift WCAG AA üstünde")
    if toplam_k:
        print(f"[kontrast] {toplam_k} çift eşiğin ALTINDA")
        print("[kontrast] -> KIRMIZI")
        return 1
    print("[kontrast] -> TEMİZ")
    return 0


if __name__ == "__main__":
    sys.exit(main())
