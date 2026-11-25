#!/usr/bin/env python3
"""HUD ÖRTÜŞME DENETİMİ — panel paneli ya da oyun alanını örtüyor mu.

`visual.py` referans kareyi karşılaştırır: bir yerleşim kusuru REFERANSA DA
girmişse sonsuza kadar "doğru" sayılır. Bu araç kareye değil YERLEŞİME bakar,
yani referans bozuk olsa bile kusuru görür.

Kullanım:
    python3 tools/qa/ortusme.py            # tüm oyunlar
    python3 tools/qa/ortusme.py bibo-market
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402

## ⚠ ALFABETİK VE TAM. ilmek · payanda 2026-11-20'de eklendi; ikisi de
## listede YOKTU, yani HUD örtüşmesi o iki oyunda hiç ölçülmemişti ve
## çıktıda bunu söyleyen bir satır da yoktu (bkz. `tools/qa/kapsam.py`).
## Ölçülemeyen oyun için araç aşağıda "ÖLÇÜLEMEDİ" diyor — muafiyet
## istiyorsa `ORTUSME_MUAF` tablosuna GEREKÇESİYLE yazılır.
OYUNLAR = ["aurora-2048", "bibo-bash", "bibo-dash", "bibo-market",
           "bibo-tumble", "card-royale", "ilmek", "night-hunt",
           "okey-classic", "payanda", "sudoku-mozaik"]


def kosu(oyun: str) -> tuple[int, list[str]]:
    proj = REPO / "games" / oyun
    if not proj.is_dir():
        return 0, ["proje yok"]
    gecici = proj / "_qa_ortusme.gd"
    shutil.copy(Path(__file__).resolve().parent / "ortusme.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-ortusme-home-")
    env = dict(os.environ, HOME=kum, NH_SEED="20260810", DASH_SEED="20260810")
    try:
        r = subprocess.run([str(GODOT), "--path", str(proj), "-s", "res://_qa_ortusme.gd"],
                           capture_output=True, text=True, timeout=300, env=env)
    except subprocess.TimeoutExpired:
        return 1, ["zaman aşımı"]
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    # BÜYÜK/KÜÇÜK HARFE DUYARSIZ. Sonda hata satırlarını `[ORTUSME]` ile
    # basıyor; süzgeç yalnız `[ortusme]` arayınca hata satırı ELENİYOR ve
    # çıktı "(çıktı yok)" görünüyordu — yani sondanın söylediği sebep
    # kullanıcıya hiç ulaşmıyordu.
    satir = [l for l in (r.stdout + r.stderr).splitlines()
             if "[ortusme]" in l.lower()]
    return r.returncode, satir


## ── ÖLÇÜLEMEYEN OYUN, TEMİZ OYUN DEĞİLDİR ────────────────────────────────
##
## night-hunt'ın HUD'u anlık kiple (`_draw`) çiziliyor; stil kutulu hiçbir
## `Control` paneli yok, yani bu aracın modeli o oyuna UYGULANMIYOR. Sıfır
## aday burada bir kusur değil — ama "PASS" da değil. Muafiyet AÇIK ve
## greplenebilir olmalı ki kapsam bir bakışta denetlenebilsin:
##     grep -n "ORTUSME_MUAF" tools/qa/ortusme.py
ORTUSME_MUAF = {
    "night-hunt": "HUD anlık kiple (`_draw`) çiziliyor; stil kutulu Control "
                  "paneli yok. Örtüşme bu oyunda `silhouette.py` ve "
                  "`figureground.py` ile ölçülür.",
}


def main() -> int:
    hedef = sys.argv[1:] or OYUNLAR
    ortusen = 0
    olculemeyen: list[str] = []
    muaf: list[str] = []
    for o in hedef:
        kod, satirlar = kosu(o)
        # HATA SATIRI ÖZET DEĞİLDİR. İlk yazımda süzgeç yalnız "opak panel"
        # arıyordu ve sondanın hata mesajı ("olculecek opak panel
        # bulunamadi") tam o dizgeyi İÇERDİĞİ için özet sanılıyordu —
        # ölçülemeyen oyun, ölçülmüş gibi raporlanıyordu. Kendi uyarı
        # metnimin, uyarıyı yutması.
        hatalar = [s for s in satirlar if "HATA" in s.upper()]
        ozet = next((s for s in satirlar
                     if "opak panel" in s and "HATA" not in s.upper()), "")
        if not ozet:
            # Ölçüm YAPILAMADI. Sebebi sondadan geliyorsa onu yaz; sessiz
            # "(çıktı yok)" kullanıcıya hiçbir şey söylemiyordu.
            sebep = hatalar[0].split("HATA:")[-1].strip() if hatalar \
                else "sonda çıktı üretmedi"
            if o in ORTUSME_MUAF:
                muaf.append(o)
                print(f"\n── {o}\n   ÖLÇÜLMEDİ (muaf) — {sebep}")
                print(f"     gerekçe: {ORTUSME_MUAF[o]}")
            else:
                olculemeyen.append(o)
                print(f"\n── {o}\n   ÖLÇÜLEMEDİ — {sebep}")
            continue
        print(f"\n── {o}\n   {ozet.replace('[ortusme] ', '')}")
        for s in satirlar:
            if "opak panel" not in s:
                print("     " + s.replace("[ortusme] ", "").strip())
        if kod != 0:
            ortusen += 1
    print(f"\n[ortusme] {len(hedef)} oyun · {ortusen} oyunda örtüşme · "
          f"{len(olculemeyen)} ÖLÇÜLEMEDİ · {len(muaf)} muaf (gerekçeli)")
    if olculemeyen:
        print("[ortusme] ölçülemeyen oyun TEMİZ sayılmaz: "
              + " · ".join(olculemeyen))
    return 1 if (ortusen or olculemeyen) else 0


if __name__ == "__main__":
    raise SystemExit(main())
