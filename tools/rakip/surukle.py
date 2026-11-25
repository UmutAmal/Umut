#!/usr/bin/env python3
"""Umuty — emulator konsolu uzerinden gercek multitouch surukleme.

NEDEN VAR
─────────
`adb shell input swipe` Unity oyunlarinda birakma (ACTION_UP) olayini
kaybettiriyor: hayalet onizleme dogru hucreye geliyor ama tas birakilmiyor.
`adb shell sendevent` ise SELinux (u:r:shell:s0) tarafindan engelleniyor.
Emulator konsolunun `event send` komutu cekirdek seviyesinde enjeksiyon yapar
ve birakma olayi Unity tarafindan kabul edilir.

KULLANIM
────────
    python3 tools/rakip/surukle.py --seri emulator-5556 --x1 546 --y1 1836 --x2 540 --y2 966
    python3 tools/rakip/surukle.py --seri emulator-5556 --dokun 540 1200
"""
from __future__ import annotations

import argparse
import subprocess
import sys
import time
from pathlib import Path

ADB = Path.home() / "Library/Android/sdk/platform-tools/adb"
W, H, MAX = 1080, 2400, 32767

ABS_MT_SLOT = 47
ABS_MT_TRACKING_ID = 57
ABS_MT_POSITION_X = 53
ABS_MT_POSITION_Y = 54
BTN_TOUCH = 330


def rx(x: int) -> int:
    return x * MAX // W


def ry(y: int) -> int:
    return y * MAX // H


def gonder(seri: str, *olaylar: str) -> bool:
    p = subprocess.run(
        [str(ADB), "-s", seri, "emu", "event", "send", *olaylar],
        capture_output=True, text=True, timeout=30,
    )
    return p.stdout.strip().startswith("OK")


def bas(seri: str, x: int, y: int) -> bool:
    return gonder(
        seri,
        f"3:{ABS_MT_SLOT}:0",
        f"3:{ABS_MT_TRACKING_ID}:1001",
        f"3:{ABS_MT_POSITION_X}:{rx(x)}",
        f"3:{ABS_MT_POSITION_Y}:{ry(y)}",
        f"1:{BTN_TOUCH}:1",
        "0:0:0",
    )


def tasi(seri: str, x: int, y: int) -> bool:
    return gonder(
        seri,
        f"3:{ABS_MT_POSITION_X}:{rx(x)}",
        f"3:{ABS_MT_POSITION_Y}:{ry(y)}",
        "0:0:0",
    )


def birak(seri: str, x: int, y: int) -> bool:
    # Iki ayri cagri: tek cagrida birlestirildiginde Unity birakmayi kaciriyor.
    a = gonder(seri, f"3:{ABS_MT_TRACKING_ID}:-1")
    b = gonder(seri, f"1:{BTN_TOUCH}:0", "0:0:0")
    return a and b


def surukle(seri: str, x1: int, y1: int, x2: int, y2: int, adim: int, bekle_ms: int) -> int:
    if not bas(seri, x1, y1):
        print("HATA: bas olayi gonderilemedi", file=sys.stderr)
        return 2
    time.sleep(0.25)
    for i in range(1, adim + 1):
        x = x1 + (x2 - x1) * i // adim
        y = y1 + (y2 - y1) * i // adim
        if not tasi(seri, x, y):
            print(f"HATA: tasi olayi gonderilemedi (adim {i})", file=sys.stderr)
            return 2
        time.sleep(bekle_ms / 1000.0)
    time.sleep(0.25)
    if not birak(seri, x2, y2):
        print("HATA: birak olayi gonderilemedi", file=sys.stderr)
        return 2
    print(f"surukle tamam: {x1},{y1} -> {x2},{y2} ({adim} adim, {bekle_ms} ms)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--seri", default="emulator-5556")
    ap.add_argument("--x1", type=int)
    ap.add_argument("--y1", type=int)
    ap.add_argument("--x2", type=int)
    ap.add_argument("--y2", type=int)
    ap.add_argument("--adim", type=int, default=14)
    ap.add_argument("--bekle", type=int, default=45)
    ap.add_argument("--dokun", nargs=2, type=int, metavar=("X", "Y"))
    a = ap.parse_args()

    if a.dokun:
        x, y = a.dokun
        bas(a.seri, x, y)
        time.sleep(0.12)
        birak(a.seri, x, y)
        print(f"dokunma tamam: {x},{y}")
        return 0
    if None in (a.x1, a.y1, a.x2, a.y2):
        ap.error("--x1 --y1 --x2 --y2 ya da --dokun gerekli")
    return surukle(a.seri, a.x1, a.y1, a.x2, a.y2, a.adim, a.bekle)


if __name__ == "__main__":
    raise SystemExit(main())
