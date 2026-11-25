#!/usr/bin/env python3
"""SUDOKU İÇERİK KANITI — "bot-kanıtlı olmadan VAR sayılmaz" kuralının
bulmaca karşılığı.

NEDEN VAR
=========
Bu depoda bir kusur sınıfı diğerlerinin hepsinden pahalı: ÜRETİLEN AMA
ULAŞILMAYAN ya da BOZUK içerik. night-hunt'ın 24 silahından 22'si oyuncuya
hiç ulaşmamıştı ve bütün testler yeşildi (`umuty-uretilen-ama-ulasilmayan-icerik`).
Sudoku'da aynı kusurun biçimi şudur:

  · iki çözümü olan bir bulmaca  → oyuncu "doğru" çözer, oyun "yanlış" der
  · hiç çözümü olmayan bir bulmaca → oyuncu yirmi dakika boşa uğraşır
  · yanlış etiketli zorluk       → "kolay" diye girilen tahta uzman çıkar

Üçü de ekran görüntüsünde görünmez, elle oynamakla da bulunmaz (bir bulmaca
doğru, ötekisi bozuk olabilir). Yalnız MAKİNEYLE kanıtlanabilir.

NE YAPAR
========
  1. `tests/uretim_kaniti.gd` — çekirdek kanıt: karşı testler + 12 varyant ×
     4 zorluk üretim matrisi. KARŞI TESTLER ÖNCE koşar; düşerlerse üretim
     hiç ölçülmez (bozuk bir ölçüm aracı her şeyi onaylar).
  2. `--paket` ile: `assets/content/bulmacalar.json` paketini DOĞRULAR —
     paketteki her bulmaca yeniden kurulur, tek çözümü ve etiketi sınanır.
     Paketi üretmek ayrı iştir (`tools/paket.gd`); bu araç ÜRETMEZ, DENETLER.

KULLANIM
========
    python3 tools/qa/sudoku_kanit.py              # çekirdek kanıt
    python3 tools/qa/sudoku_kanit.py --paket       # paketi de doğrula
"""
from __future__ import annotations

import argparse
import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402
from lock import KosuCakismasi, tek_kosu  # noqa: E402

OYUN = "sudoku-mozaik"
# Kanıt uzun sürer: 12 varyant × 4 zorluk, her biri hedefe ulaşmak için
# birden çok tohum deniyor. Ölçülen süre ~3 dk; sınır ölçülenin iki katı.
ZAMAN = 900
PAKET_ZAMAN = 1800

ISARET = ("✗", "BAŞARISIZ", "SCRIPT ERROR", "Parse Error", "Nonexistent function")


def _kos(betik: str, zaman: int) -> tuple[bool, str]:
    kok = REPO / "games" / OYUN
    with tempfile.TemporaryDirectory(prefix="sudoku-kanit-") as kum:
        env = dict(os.environ, HOME=kum)
        try:
            r = subprocess.run(
                ["perl", "-e", f"alarm {zaman}; exec @ARGV", "--",
                 str(GODOT), "--headless", "--path", str(kok),
                 "-s", f"res://{betik}"],
                capture_output=True, text=True, timeout=zaman + 30, env=env)
        except subprocess.TimeoutExpired:
            return False, "ZAMAN AŞIMI (%d sn)" % zaman
    cikti = (r.stdout or "") + (r.stderr or "")
    print(cikti.rstrip())
    if r.returncode != 0:
        # Negatif çıkış = sinyal. SIGALRM "asıldı" demektir, "çöktü" demez;
        # ayrımı yazmak teşhisi kod yerine ortama yönlendirir.
        if r.returncode < 0:
            sig = -r.returncode
            ad = {14: "SIGALRM — asıldı, çökmedi", 9: "SIGKILL (bellek?)",
                  11: "SIGSEGV — motor çöktü"}.get(sig, "sinyal %d" % sig)
            return False, ad
        return False, "çıkış kodu %d" % r.returncode
    for m in ISARET:
        if m in cikti:
            return False, "çıktıda '%s' var" % m
    return True, ""


def main() -> int:
    ap = argparse.ArgumentParser(description="Sudoku içerik kanıtı")
    ap.add_argument("--paket", action="store_true",
                    help="paketi de doğrula (uzun)")
    a = ap.parse_args()

    adimlar = [("çekirdek kanıt", "tests/uretim_kaniti.gd", ZAMAN)]
    if a.paket:
        adimlar.append(("paket doğrulaması", "tests/paket_kaniti.gd", PAKET_ZAMAN))

    try:
        with tek_kosu("sudoku_kanit"):
            hata = []
            for ad, betik, z in adimlar:
                yol = REPO / "games" / OYUN / betik
                if not yol.exists():
                    hata.append("%s: %s YOK" % (ad, betik))
                    print("[kanıt] %-22s DOSYA YOK (%s)" % (ad, betik))
                    continue
                print("[kanıt] %s — %s" % (ad, betik))
                ok, neden = _kos(betik, z)
                print("[kanıt] %-22s %s" % (ad, "GEÇTİ" if ok else "DÜŞTÜ: " + neden))
                if not ok:
                    hata.append("%s: %s" % (ad, neden))
    except KosuCakismasi as e:
        print("[kanıt] başka bir QA koşusu sürüyor: %s" % e)
        return 2

    if hata:
        print("[kanıt] -> KAPALI")
        return 1
    print("[kanıt] -> AÇIK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
