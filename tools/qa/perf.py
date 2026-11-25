#!/usr/bin/env python3
"""Oyunların çizim maliyetini ölç ve telefon bütçesiyle karşılaştır.

    python3 tools/qa/perf.py                 # tüm 3B oyunlar, telefon profili
    python3 tools/qa/perf.py bibo-bash       # tek oyun
    python3 tools/qa/perf.py --masaustu      # masaüstü profili

NEDEN ÇİZİM ÇAĞRISI, NEDEN FPS DEĞİL
────────────────────────────────────
FPS bu makinede ölçülemiyor: macOS arkada kalan pencerenin çizimini kısıyor ve
aynı yapılandırma bir koşuda 29,5 bir koşuda 7,5 FPS veriyor. Çizim çağrısı ise
deterministik — koşudan koşuya ±%1. Ayrıntı ve diğer tuzaklar: perf.gd başlığı.

EŞİKLER NEREDEN GELİYOR
───────────────────────
Telefon GPU'sunda kare başına çizim çağrısı pratik bir bütçedir; her çağrı ayrı
bir sürücü işidir. Alt-orta segment cihazlarda 60 FPS hedeflenirken yaygın
tavsiye 100–200 aralığıdır. Buradaki eşikler bu oyunların ölçülmüş hâline göre
değil, HEDEFE göre konuldu: geçmek zorunda olunan çizgi bu.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GODOT = Path.home() / ".local/bin/godot"

# 3B oyunlar: çizim maliyeti kritik. 2B oyunlar da ölçülür ama eşikleri
# aynı bütçeye tabidir — 2B'de çizim çağrısı düşük çıkar, bu beklenen.
OYUNLAR = [
    "bibo-bash", "bibo-dash", "bibo-tumble", "bibo-market", "night-hunt",
    "aurora-2048", "card-royale", "okey-classic", "sudoku-mozaik", "payanda", "ilmek",
]

# Telefon hedefi. 250 "iyi", 600 "kabul edilebilir tavan"; üstü kırmızı.
# ── EŞİKLER `docs/STUDYO_STANDARDI.md` §5'TEN GELİR ───────────────────────
#
# 2026-09-27'de sözleşme sabitlendi ve buradaki eski eşikler (iyi 250 /
# tavan 600) standarttan GEVŞEKTİ. Sektör bütçesi: orta seviye cihazda
# kare başına 100-150 çizim çağrısı, düşük seviyede en çok 200.
#
# Kare süresi ayrıca kapı oldu: 60 Hz'de bir kare 16,67 ms. `perf.gd` bu
# sayıyı zaten ölçüyordu ama RAPORLUYOR, KAPIYA SOKMUYORDU — ölçülen ama
# denetlenmeyen sayı bu depoda tekrar eden bir kusur sınıfı.
CIZIM_IYI = 150           # orta seviye hedefi
CIZIM_TAVAN = 200         # düşük seviye tavanı — üstü başarısız
KARE_MS = 16.67           # 60 Hz bütçesi
UCGEN_TAVAN = 300_000     # modern orta seviye 300-500 bin kaldırıyor


def olc(oyun: str, mobil: bool) -> dict | None:
    proj = KOK / "games" / oyun
    if not proj.is_dir():
        return None
    gecici = proj / "_qa_perf.gd"
    shutil.copy(Path(__file__).resolve().parent / "perf.gd", gecici)
    # Kayıt izolasyonu: `user://` HOME'dan türetiliyor; geçici HOME ile
    # kullanıcının gerçek kaydına dokunulmaz (capture.py ile aynı gerekçe).
    kum = tempfile.mkdtemp(prefix="umuty-perf-home-")
    env = dict(os.environ, HOME=kum, NH_SEED="20260810")
    if mobil:
        env["QA_MOBILE"] = "1"
    try:
        r = subprocess.run(
            [str(GODOT), "--path", str(proj), "-s", "res://_qa_perf.gd"],
            capture_output=True, text=True, timeout=300, env=env)
        for satir in (r.stdout or "").splitlines():
            if satir.startswith("[PERF] GECERSIZ"):
                return {"hata": satir.split(":", 1)[1].strip()}
            if satir.startswith("[PERF] cizim="):
                d = {}
                for p in satir[len("[PERF] "):].split():
                    k, _, v = p.partition("=")
                    d[k] = float(v)
                return d
    except subprocess.TimeoutExpired:
        return {"hata": "zaman asimi"}
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    return {"hata": "cikti okunamadi"}


def main() -> int:
    arg = [a for a in sys.argv[1:] if not a.startswith("--")]
    mobil = "--masaustu" not in sys.argv
    hedef = arg or OYUNLAR
    profil = "TELEFON" if mobil else "MASAUSTU"
    print(f"[perf] profil={profil}  bütçe: çizim ≤{CIZIM_TAVAN} "
          f"(hedef ≤{CIZIM_IYI}) · kare ≤{KARE_MS} ms · üçgen ≤{UCGEN_TAVAN:,}")
    kotu = 0
    for oyun in hedef:
        s = olc(oyun, mobil)
        if s is None:
            print(f"  {oyun:<14} — proje yok")
            continue
        if "hata" in s:
            print(f"  {oyun:<14} GEÇERSİZ: {s['hata']}")
            kotu += 1
            continue
        c = int(s["cizim"])
        u = int(s["ucgen"])
        ms = float(s["cpu_ms"])
        ihlal = []
        if c > CIZIM_TAVAN:
            ihlal.append(f"çizim {c}>{CIZIM_TAVAN}")
        if ms > KARE_MS:
            ihlal.append(f"kare {ms:.1f}>{KARE_MS} ms")
        if u > UCGEN_TAVAN:
            ihlal.append(f"üçgen {u}>{UCGEN_TAVAN}")
        if ihlal:
            kotu += 1
            durum = "✗ " + " · ".join(ihlal)
        elif c > CIZIM_IYI:
            durum = f"sınırda (çizim {c}>{CIZIM_IYI})"
        else:
            durum = "✓"
        print(f"  {oyun:<14} cizim={c:<6} ucgen={u:<9} "
              f"cpu={ms:>5.1f} ms   -> {durum}")
    print(f"[perf] -> {'DIKKAT' if kotu else 'OK'}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
