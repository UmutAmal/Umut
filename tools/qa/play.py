#!/usr/bin/env python3
"""Umuty QA — UZUN OYNAMA OTURUMU: video + ses kaydı ve inceleme kareleri.

Her oyunu GERÇEKTEN oynar (bkz. `play.gd` — girdi `Input.parse_input_event` ile motorun
kendi hattından geçer) ve oturumu tek AVI'ye video+ses olarak kaydeder. Ardından
incelenebilir kareler çıkarır: eşit aralıklı örnekler + bir kontakt sayfası.

NEDEN VİDEO: donmuş tek kare, oyunun AKIŞINI göstermez. Geçiş animasyonları, kart
dağıtımı, kazanma kutlaması, HUD'un dolup boşalması ve ses ancak zaman içinde görülür.

KRİTİK TUZAK: `--headless` ses sürücüsünü Dummy yapar → sessiz kayıt. Pencereli koşulur.

DİSK: kayıtlar `.qa-work/video/` altında (gitignore). 60 sn ≈ 100 MB. Sistem diskine
yazılmaz — depo harici bir bölümde tutulur.

Kullanım:
    python3 tools/qa/play.py                      # tüm hedefler, 60 sn
    python3 tools/qa/play.py --seconds 90
    python3 tools/qa/play.py --only Klondike
"""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402

OUT = REPO / ".qa-work" / "video"
FPS = 30

# card-royale 48 oyun barındırıyor; tür başına temsilci alınır.
TARGETS: list[tuple[str, str]] = [
    ("games/card-royale", "Main"),
    ("games/card-royale", "Klondike"),
    ("games/card-royale", "Spider"),
    ("games/card-royale", "Hearts"),
    ("games/card-royale", "Meteorfall"),
    ("games/card-royale", "Ccg"),
    ("games/card-royale", "Blackjack"),
    ("games/card-royale", "Match3"),
    # ── TEK SAHNELİ OYUNLAR — ALFABETİK VE TAM ───────────────────────────
    # ⚠ ilmek · payanda · sudoku-mozaik 2026-11-20'de EKSİKTİ. Uzun oynama
    # oturumu o üç oyunda hiç kaydedilmemişti ve araç bunu söylemiyordu:
    # listede olmayan oyun hakkında çıktı tek satır bile üretmiyor
    # (bkz. `tools/qa/kapsam.py`).
    ("games/aurora-2048", ""),
    ("games/bibo-bash", ""),
    ("games/bibo-dash", ""),
    ("games/bibo-market", ""),
    ("games/bibo-tumble", ""),
    ("games/ilmek", ""),
    ("games/night-hunt", ""),
    ("games/okey-classic", ""),
    ("games/payanda", ""),
    ("games/sudoku-mozaik", ""),
]


def session(project: str, scene: str, seconds: float) -> dict:
    proj = REPO / project
    key = f"{proj.name}__{scene or 'main'}"
    OUT.mkdir(parents=True, exist_ok=True)
    avi = OUT / f"{key}.avi"
    avi.unlink(missing_ok=True)
    drv = proj / "_qa_play.gd"
    shutil.copy(Path(__file__).resolve().parent / "play.gd", drv)
    sandbox = tempfile.mkdtemp(prefix="umuty-play-")
    env = dict(os.environ, QA_SCENE=scene, QA_SECONDS=str(seconds), HOME=sandbox)
    limit = int(seconds * 14 + 90)
    try:
        r = subprocess.run(
            ["perl", "-e", f"alarm {limit}; exec @ARGV", "--",
             str(GODOT), "--path", str(proj), "-s", "res://_qa_play.gd",
             "--write-movie", str(avi), "--fixed-fps", str(FPS)],
            capture_output=True, text=True, timeout=limit + 30, env=env)
    except subprocess.TimeoutExpired:
        r = None
    finally:
        drv.unlink(missing_ok=True)
        shutil.rmtree(sandbox, ignore_errors=True)

    out = ((r.stdout or "") + (r.stderr or "")) if r else ""
    acts = changed = 0
    for line in out.splitlines():
        if line.startswith("ÖZET"):
            for part in line.split():
                if part.startswith("eylem="):
                    acts = int(part.split("=")[1])
                elif part.startswith("durum_değişimi="):
                    changed = int(part.split("=")[1])
    res = {"key": key, "avi": avi if avi.exists() else None,
           "acts": acts, "changed": changed,
           "log": [l for l in out.splitlines() if l.startswith("f0") or l.startswith("f1")]}
    if avi.exists():
        res.update(_derive(avi, key))
    return res


def _derive(avi: Path, key: str) -> dict:
    """Videodan inceleme kareleri + kontakt sayfası + ses üret."""
    shots = OUT / key
    if shots.exists():
        shutil.rmtree(shots)
    shots.mkdir(parents=True)
    # eşit aralıklı 12 kare — oturumun tamamını temsil eder
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(avi),
                    "-vf", "select='not(mod(n\\,90))',scale=360:-1",
                    "-vsync", "0", str(shots / "f%03d.png")], timeout=300)
    frames = sorted(shots.glob("*.png"))
    contact = OUT / f"{key}__kontakt.png"
    if frames:
        use = frames[:12]
        # -font ŞART: montage varsayılan yazı tipini bulamayıp
        # "unable to read font ''" ile başarısız oluyor (macOS'ta ölçüldü).
        subprocess.run(["montage", "-font", "Helvetica", *[str(f) for f in use],
                        "-tile", "4x3", "-geometry", "+4+4",
                        "-background", "#101014", str(contact)], timeout=300)
    wav = OUT / f"{key}.wav"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(avi),
                    "-vn", "-ar", "22050", "-ac", "1", str(wav)], timeout=300)
    return {"frames": len(frames), "contact": contact if contact.exists() else None,
            "wav": wav if wav.exists() else None,
            "mb": round(avi.stat().st_size / 1048576, 1)}


def main() -> int:
    ap = argparse.ArgumentParser(description="Uzun oynama oturumu kaydı")
    ap.add_argument("--seconds", type=float, default=60.0)
    ap.add_argument("--only", default="")
    a = ap.parse_args()

    rows = []
    for project, scene in TARGETS:
        key = f"{Path(project).name}/{scene or 'main'}"
        if a.only and a.only.lower() not in key.lower():
            continue
        print(f"→ {key} ({a.seconds:.0f} sn) …", flush=True)
        rows.append(session(project, scene, a.seconds))

    print(f"\n{'oturum':28} {'eylem':>6} {'etkili':>7} {'kare':>5} {'MB':>6}")
    bad = 0
    for r in rows:
        if r["avi"] is None:
            print(f"{r['key']:28} KAYIT ALINAMADI")
            bad += 1
            continue
        ratio = (r["changed"] / r["acts"] * 100) if r["acts"] else 0
        mark = "" if ratio >= 40 else "  ⚠ etkisiz oturum"
        print(f"{r['key']:28} {r['acts']:6d} {ratio:6.0f}% {r.get('frames',0):5d} "
              f"{r.get('mb',0):6.1f}{mark}")
        if ratio < 40:
            for l in r["log"][:6]:
                print(f"       {l}")
        if ratio < 40:
            bad += 1
    print(f"\nkayıtlar: {OUT}")
    return 0 if bad == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
