#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT_BIN = os.environ.get("GODOT", str(Path.home() / ".local/bin/godot"))

# 2026-11-25: bu liste emekli DÖRT oyunu taşıyordu ve proje kökünü
# `games/<slug>/godot` sayıyordu. Bugünkü on bir oyunun kökü doğrudan
# `games/<slug>/`; yani araç hiçbir gerçek oyunu açamıyordu.
GAMES = [
	("aurora-2048", "Aurora 2048"),
	("bibo-bash", "Bibo Bash"),
	("bibo-dash", "Bibo Dash"),
	("bibo-market", "Bibo Market"),
	("bibo-tumble", "Bibo Tumble"),
	("card-royale", "Card Royale"),
	("ilmek", "Ilmek"),
	("night-hunt", "Night Hunt"),
	("okey-classic", "Okey Classic"),
	("payanda", "Payanda"),
	("sudoku-mozaik", "Sudoku Mozaik"),
]


def select_games(requested: list[str] | None) -> list[tuple[str, str]]:
    if not requested:
        return GAMES
    expanded: list[str] = []
    for value in requested:
        expanded.extend(part.strip() for part in value.split(",") if part.strip())
    known = {slug: title for slug, title in GAMES}
    unknown = [slug for slug in expanded if slug not in known]
    if unknown:
        raise SystemExit("Unknown game slug(s): %s. Known slugs: %s" % [", ".join(unknown), ", ".join(known.keys())])
    selected: list[tuple[str, str]] = []
    seen: set[str] = set()
    for slug in expanded:
        if slug in seen:
            continue
        selected.append((slug, known[slug]))
        seen.add(slug)
    return selected


def run_scene_smoke(slug: str, timeout_seconds: int) -> dict:
    project_path = ROOT / "games" / slug
    command = [
        GODOT_BIN,
        "--headless",
        "--path",
        str(project_path),
        "--scene",
        "res://scenes/main.tscn",
        "--quit-after",
        "3",
    ]
    env = os.environ.copy()
    env["HOME"] = f"/tmp/umuty-godot-scene-smoke-{slug}"
    started_at = time.time()
    try:
        completed = subprocess.run(
            command,
            cwd=ROOT,
            env=env,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout_seconds,
            check=False,
        )
        output = completed.stdout
        return {
            "slug": slug,
            "project_path": str(project_path.relative_to(ROOT)),
            "command": " ".join(command),
            "status": "passed" if completed.returncode == 0 else "failed",
            "returncode": completed.returncode,
            "duration_seconds": round(time.time() - started_at, 3),
            "known_exit_warning": "resources still in use at exit" in output,
            "output_tail": output.strip().splitlines()[-16:],
        }
    except subprocess.TimeoutExpired as exc:
        output = exc.stdout if isinstance(exc.stdout, str) else ""
        return {
            "slug": slug,
            "project_path": str(project_path.relative_to(ROOT)),
            "command": " ".join(command),
            "status": "failed",
            "returncode": None,
            "duration_seconds": round(time.time() - started_at, 3),
            "known_exit_warning": False,
            "failure": f"timed out after {timeout_seconds}s",
            "output_tail": output.strip().splitlines()[-16:],
        }


def main() -> int:
    parser = argparse.ArgumentParser(description="Run headless Godot main-scene smoke checks for all Umuty games.")
    parser.add_argument("--output", default="/tmp/umuty_godot_scene_smoke.json", help="JSON report path.")
    parser.add_argument("--timeout", type=int, default=30, help="Per-game timeout in seconds.")
    parser.add_argument(
        "--games",
        nargs="+",
        help="Optional game slug filter. Accepts space-separated or comma-separated slugs.",
    )
    args = parser.parse_args()

    games = select_games(args.games)
    results = [run_scene_smoke(slug, args.timeout) for slug, _title in games]
    report = {
        "schema_version": 1,
        "runner": "scripts/run_godot_scene_smoke.py",
        "engine_command": "godot",
        "total": len(results),
        "passed": sum(1 for result in results if result["status"] == "passed"),
        "failed": sum(1 for result in results if result["status"] != "passed"),
        "results": results,
    }

    output_path = Path(args.output)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")

    for result in results:
        print(f"{result['slug']}: {result['status']} ({result['duration_seconds']}s)")
    print(f"Report: {output_path}")
    return 0 if report["failed"] == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
