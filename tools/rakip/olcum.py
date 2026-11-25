#!/usr/bin/env python3
"""Umuty — RAKIP OLCUMU (adb üzerinden, tek komut).

NEDEN VAR
─────────
`docs/RAKIP_ARASTIRMA_2026-11.md` pazar sayilarini literaturden aliyor; hicbiri
kurulmus bir uygulamada olculmedi. Bu arac rakibin KENDISINI olcer: soguk
acilis, kare hizi, ekran kaydi, kontakt sayfasi, haptik.

KULLANIM
────────
    python3 tools/rakip/olcum.py --paket com.easybrain.sudoku.android --ad sudoku-com --saniye 90
    python3 tools/rakip/olcum.py --liste

CIKTI
─────
    /Volumes/ZA/.umuty-rakip/olcum/<ad>.json
    /Volumes/ZA/.umuty-rakip/kayit/<ad>.mp4
    /Volumes/ZA/.umuty-rakip/kare/<ad>-sayfa.png
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import time
from pathlib import Path

ADB = Path.home() / "Library/Android/sdk/platform-tools/adb"
KOK = Path("/Volumes/ZA/.umuty-rakip")


def adb(*args: str, timeout: int = 60) -> str:
    p = subprocess.run([str(ADB), *args], capture_output=True, text=True, timeout=timeout)
    return p.stdout.strip()


def cihaz_var() -> bool:
    return "\tdevice" in adb("devices") or " device" in adb("devices")


def soguk_acilis(paket: str) -> dict:
    adb("shell", "am", "force-stop", paket)
    time.sleep(1)
    cozum = adb("shell", "cmd", "package", "resolve-activity", "--brief", paket)
    bilesen = ""
    for satir in cozum.splitlines():
        if "/" in satir and " " not in satir.strip():
            bilesen = satir.strip()
    if bilesen:
        cikti = adb("shell", "am", "start", "-W", "-n", bilesen)
    else:
        cikti = adb("shell", "monkey", "-p", paket, "-c", "android.intent.category.LAUNCHER", "1")
    sure = {"bilesen": bilesen}
    for anahtar in ("ThisTime", "TotalTime", "WaitTime"):
        m = re.search(rf"{anahtar}:\s*(\d+)", cikti)
        if m:
            sure[anahtar.lower()] = int(m.group(1))
    return sure


def kare_hizi(paket: str) -> dict:
    adb("shell", "dumpsys", "gfxinfo", paket, "reset")
    time.sleep(8)
    ham = adb("shell", "dumpsys", "gfxinfo", paket, "framestats")
    deger = {}
    for anahtar in ("Total frames rendered", "Janky frames", "50th percentile", "90th percentile", "95th percentile", "99th percentile"):
        m = re.search(rf"{anahtar}:\s*([\d.]+)(%|ms)?", ham)
        if m:
            deger[anahtar] = float(m.group(1))
    return deger


def kaydet(ad: str, saniye: int) -> Path:
    hedef = KOK / "kayit" / f"{ad}.mp4"
    hedef.parent.mkdir(parents=True, exist_ok=True)
    uzak = f"/sdcard/{ad}.mp4"
    adb("shell", "rm", "-f", uzak)
    subprocess.run(
        [str(ADB), "shell", "screenrecord", "--size", "1080x2400", "--bit-rate", "50000000",
         "--time-limit", str(saniye), uzak],
        capture_output=True, text=True, timeout=saniye + 60,
    )
    subprocess.run([str(ADB), "pull", uzak, str(hedef)], capture_output=True, text=True, timeout=180)
    adb("shell", "rm", "-f", uzak)
    return hedef


def kontakt(video: Path, ad: str) -> Path:
    hedef = KOK / "kare" / f"{ad}-sayfa.png"
    hedef.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["ffmpeg", "-y", "-i", str(video), "-vf", "fps=1/3,scale=270:-1,tile=5x6",
         "-frames:v", "1", str(hedef)],
        capture_output=True, text=True, timeout=180,
    )
    return hedef


def haptik() -> str:
    return adb("shell", "dumpsys", "vibrator_manager")[:2000]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--paket")
    ap.add_argument("--ad")
    ap.add_argument("--saniye", type=int, default=90)
    ap.add_argument("--liste", action="store_true")
    a = ap.parse_args()

    if a.liste:
        for p in sorted((KOK / "olcum").glob("*.json")):
            print(p.stem)
        return 0
    if not a.paket or not a.ad:
        ap.error("--paket ve --ad zorunlu")
    if not cihaz_var():
        print("HATA: bagli cihaz yok (adb devices bos)", file=sys.stderr)
        return 2

    kayit = {"paket": a.paket, "ad": a.ad, "tarih": time.strftime("%Y-%m-%dT%H:%M:%S")}
    kayit["soguk_acilis_ms"] = soguk_acilis(a.paket)
    kayit["kare_hizi"] = kare_hizi(a.paket)
    video = kaydet(a.ad, a.saniye)
    kayit["kayit"] = str(video)
    kayit["kayit_bayt"] = video.stat().st_size if video.exists() else 0
    sayfa = kontakt(video, a.ad)
    kayit["kontakt"] = str(sayfa)
    kayit["haptik_ozet"] = haptik()

    hedef = KOK / "olcum" / f"{a.ad}.json"
    hedef.parent.mkdir(parents=True, exist_ok=True)
    hedef.write_text(json.dumps(kayit, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(kayit, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
