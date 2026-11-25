#!/usr/bin/env python3
"""Umuty — HUD kaplama tablosu (11 oyun, tek komut).

NEDEN VAR
─────────
`kontrast.py` renkleri olcuyor ama HUD'in ekrani ne kadar kapladigini olcmuyor.
Rakip olcumunde Sudoku.com tahtasi %43.8, 1010! %33.1 cikti; bizim oyunlarda bu
sayi hic bilinmiyordu. Bu arac her oyunun ana sahnesini headless yukleyip
`tools/qa/hud_olcum.gd` ile Control dikdortgenlerini toplar.

KULLANIM
────────
    python3 tools/qa/hud.py                 # 11 oyun, tablo
    python3 tools/qa/hud.py --oyun bibo-dash
    python3 tools/qa/hud.py --json /tmp/hud.json

CIKTI
─────
    stdout tablo + /Volumes/ZA/Umuty/.qa-work/hud.json
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GODOT = Path.home() / ".local/bin/godot"
SCRIPT = KOK / "tools/qa/hud_olcum.gd"
ISLER = KOK / ".qa-work"
ATLA = {"Eski", "_arsiv", "shared"}


def oyunlar() -> list[str]:
    d = KOK / "games"
    if not d.is_dir():
        return []
    return sorted(p.name for p in d.iterdir() if p.is_dir() and p.name not in ATLA and (p / "project.godot").exists())


def olc(oyun: str, zaman_asimi: int = 180) -> dict:
    cikti = ISLER / f"hud-{oyun}.json"
    cikti.parent.mkdir(parents=True, exist_ok=True)
    if cikti.exists():
        cikti.unlink()
    cmd = [
        str(GODOT), "--headless", "--path", str(KOK / "games" / oyun),
        "-s", str(SCRIPT), "--", f"--cikti={cikti}",
    ]
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=zaman_asimi)
    except subprocess.TimeoutExpired:
        return {"oyun": oyun, "hata": f"zaman asimi ({zaman_asimi} sn)"}
    if not cikti.exists():
        kuyruk = (p.stderr or p.stdout or "").strip().splitlines()[-3:]
        return {"oyun": oyun, "hata": "cikti yok", "kuyruk": kuyruk}
    try:
        veri = json.loads(cikti.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        return {"oyun": oyun, "hata": f"json bozuk: {e}"}
    veri["oyun"] = oyun
    return veri


def tablo(satirlar: list[dict]) -> str:
    basliklar = ["oyun", "kaplama%", "dahil%", "ust%", "alt%", "birincil", "alt40", "kucuk", "hud dugum"]
    genis = [max(len(b), 10) for b in basliklar]
    cizgi = "  ".join("-" * g for g in genis)
    out = ["  ".join(b.ljust(g) for b, g in zip(basliklar, genis)), cizgi]
    for s in satirlar:
        if "hata" in s:
            out.append(f"{s['oyun']:<{genis[0]}}  HATA: {s['hata']}")
            continue
        degerler = [
            s["oyun"],
            f"{s.get('kaplama_yuzde', 0):.2f}",
            f"{s.get('kaplama_dahil_yuzde', 0):.2f}",
            f"{s.get('ust_bant_yuzde', 0):.2f}",
            f"{s.get('alt_bant_yuzde', 0):.2f}",
            str(s.get("birincil_dugum_sayisi", 0)),
            str(s.get("birincil_alt40_sayisi", 0)),
            str(s.get("kucuk_dokunma_sayisi", 0)),
            str(s.get("hud_dugum_sayisi", 0)),
        ]
        out.append("  ".join(v.ljust(g) for v, g in zip(degerler, genis)))
    return "\n".join(out)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--oyun")
    ap.add_argument("--json", default=str(ISLER / "hud.json"))
    ap.add_argument("--zaman-asimi", type=int, default=180)
    a = ap.parse_args()

    hedefler = [a.oyun] if a.oyun else oyunlar()
    if not hedefler:
        print("HATA: oyun bulunamadi", file=sys.stderr)
        return 2

    satirlar = []
    for o in hedefler:
        print(f"[hud] {o} ...", file=sys.stderr, flush=True)
        satirlar.append(olc(o, a.zaman_asimi))

    print(tablo(satirlar))
    hedef = Path(a.json)
    hedef.parent.mkdir(parents=True, exist_ok=True)
    hedef.write_text(json.dumps(satirlar, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"\n[yazildi] {hedef}")

    hatali = [s["oyun"] for s in satirlar if "hata" in s]
    if hatali:
        print(f"[uyari] olculemeyen: {', '.join(hatali)}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
