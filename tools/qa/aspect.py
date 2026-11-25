#!/usr/bin/env python3
"""CİHAZ UYUMLULUĞU — oyunları piyasadaki ekran oranlarında çalıştırır.

    python3 tools/qa/aspect.py                # tüm oyunlar, tüm oranlar
    python3 tools/qa/aspect.py bibo-bash      # tek oyun
    python3 tools/qa/aspect.py --kare         # kareleri de kaydet (.qa-work/aspect/)

NEDEN
─────
Sekiz oyun tek bir tasarım çözünürlüğüne göre yazıldı (720×1280 ya da
1280×720). Piyasadaki cihazlar öyle değil: 16:9'dan 21:9'a telefonlar, 4:3
tabletler, 1.25:1 katlanabilir iç ekranlar. `stretch/aspect="expand"` fazla
alanı AÇAR — çapayla yerleştirilmiş arayüz uyum sağlar, mutlak piksel konumu
kullanan sağlamaz.

Bu araç her oranda sahneyi kurar, görünür her `Control` düğümünün ekran dışına
taşıp taşmadığını ölçer ve isteğe bağlı kare kaydeder.

CİHAZ LİSTESİ NEREDEN
─────────────────────
Tek tek telefon modeli denemek yerine PİYASADA GERÇEKTEN BULUNAN EN-BOY
ORANLARI seçildi; uyumluluğu belirleyen şey model adı değil orandır. Aynı
oranı paylaşan yüzlerce cihaz tek satırla kapsanır.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GODOT = Path("/Users/macbook/.local/bin/godot")
IS_DIZIN = KOK / ".qa-work" / "aspect"

## ⚠ ALFABETİK VE TAM. Listede olmayan oyun için araç "temiz" demez,
## HİÇBİR ŞEY demez — cihaz uyumluluğu hiç denenmemiş olur ve çıktıda bunu
## söyleyen bir satır yoktur (bkz. `tools/qa/kapsam.py`). ilmek · payanda ·
## sudoku-mozaik 2026-11-20'de eklendi; üçü de burada YOKTU.
OYUNLAR = ["aurora-2048", "bibo-bash", "bibo-dash", "bibo-market",
           "bibo-tumble", "card-royale", "ilmek", "night-hunt",
           "okey-classic", "payanda", "sudoku-mozaik"]

# (ad, dikey_genişlik, dikey_yükseklik) — yatay oyunlarda otomatik çevrilir.
# Oranlar 2026 pazarından: 16:9 eski telefonlar · 19.5:9 iPhone X ve sonrası ·
# 20:9 yaygın Android · 21:9 uzun ekran (Sony, bazı Xiaomi) · 4:3 iPad ·
# 1.25:1 katlanabilir iç ekran (Fold serisi).
ORANLAR = [
    ("16:9  eski telefon", 1080, 1920),
    ("19.5:9 iPhone sınıfı", 1080, 2340),
    ("20:9  yaygın Android", 1080, 2400),
    ("21:9  uzun ekran", 1080, 2520),
    ("4:3   tablet", 1536, 2048),
    ("1.25:1 katlanabilir", 1768, 2208),
]


def yatay_mi(oyun: str) -> bool:
    f = KOK / "games" / oyun / "project.godot"
    if not f.is_file():
        return False
    g = h = 0
    for satir in f.read_text(encoding="utf-8").splitlines():
        if satir.startswith("window/size/viewport_width="):
            g = int(satir.split("=")[1])
        elif satir.startswith("window/size/viewport_height="):
            h = int(satir.split("=")[1])
    return g > h


def kosu(oyun: str, ad: str, w: int, h: int, kare: bool) -> dict:
    proj = KOK / "games" / oyun
    gecici = proj / "_qa_aspect.gd"
    shutil.copy(Path(__file__).resolve().parent / "aspect.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-aspect-home-")
    env = dict(os.environ, HOME=kum, NH_SEED="20260810",
               ASPECT_W=str(w), ASPECT_H=str(h), ASPECT_AD=ad)
    if kare:
        IS_DIZIN.mkdir(parents=True, exist_ok=True)
        env["ASPECT_PNG"] = str(IS_DIZIN / f"{oyun}__{w}x{h}.png")
    try:
        r = subprocess.run([str(GODOT), "--path", str(proj), "-s", "res://_qa_aspect.gd"],
                           capture_output=True, text=True, timeout=300, env=env)
        tasanlar: list[str] = []
        ozet = None
        for satir in (r.stdout or "").splitlines():
            if satir.startswith("[ASPECT] "):
                ozet = satir
            elif satir.startswith("[TASAN] "):
                tasanlar.append(satir[len("[TASAN] "):])
        if ozet is None:
            return {"hata": "çıktı yok"}
        # SONDA HATA BİLDİREBİLİR (ör. menüde kalındı). O satır da
        # `[ASPECT] ` ile başlıyor; körü körüne ayrıştırmak IndexError ile
        # ÇÖKER ve gerçek sebep kaybolur. Hatanın kendisi raporlanmalı.
        if "tasan=" not in ozet:
            return {"hata": ozet.replace("[ASPECT] ", "").strip() or "bilinmeyen"}
        n = int(ozet.split("tasan=")[1])
        k = int(ozet.split("kontrol=")[1].split()[0])
        g = ozet.split("gercek=")[1].split()[0]
        return {"tasan": n, "kontrol": k, "liste": tasanlar, "gercek": g}
    except subprocess.TimeoutExpired:
        return {"hata": "zaman aşımı"}
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)


def main() -> int:
    arg = [a for a in sys.argv[1:] if not a.startswith("--")]
    kare = "--kare" in sys.argv
    hedef = arg or OYUNLAR
    kotu = 0
    for oyun in hedef:
        yatay = yatay_mi(oyun)
        print(f"\n── {oyun}  ({'yatay' if yatay else 'dikey'} tasarım) ──")
        for ad, pw, ph in ORANLAR:
            w, h = (ph, pw) if yatay else (pw, ph)
            s = kosu(oyun, ad, w, h, kare)
            if "hata" in s:
                print(f"  {ad:<22} {w}x{h:<5} — {s['hata']}")
                kotu += 1
                continue
            im = "temiz" if s["tasan"] == 0 else f"TAŞAN {s['tasan']}"
            print(f"  {ad:<22} istenen={w}x{h:<5} gerçek={s['gercek']:<10} kontrol={s['kontrol']:<4} {im}")
            for t in s["liste"]:
                print(f"      ! {t}")
            if s["tasan"]:
                kotu += 1
    print(f"\n[aspect] -> {'DIKKAT' if kotu else 'TEMİZ'}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
