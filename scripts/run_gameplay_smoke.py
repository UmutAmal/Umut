#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import os
import signal
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT_BIN = os.environ.get("GODOT", str(Path.home() / ".local/bin/godot"))

# 2026-11-25: emekli dört oyun ve `games/<slug>/godot` kökü kaldırıldı.
GAMES = [
	("aurora-2048", "aurora_2048_smoke.json"),
	("bibo-bash", "bibo_bash_smoke.json"),
	("bibo-dash", "bibo_dash_smoke.json"),
	("bibo-market", "bibo_market_smoke.json"),
	("bibo-tumble", "bibo_tumble_smoke.json"),
	("card-royale", "card_royale_smoke.json"),
	("ilmek", "ilmek_smoke.json"),
	("night-hunt", "night_hunt_smoke.json"),
	("okey-classic", "okey_classic_smoke.json"),
	("payanda", "payanda_smoke.json"),
	("sudoku-mozaik", "sudoku_mozaik_smoke.json"),
]


def select_games(requested: list[str] | None) -> list[tuple[str, str]]:
    if not requested:
        return GAMES
    expanded: list[str] = []
    for value in requested:
        expanded.extend(part.strip() for part in value.split(",") if part.strip())
    known = {slug: payload for slug, payload in GAMES}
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


def run_gameplay_smoke(slug: str, output_dir: Path, timeout_seconds: int, label: str) -> dict:
    project_path = ROOT / "games" / slug
    game_output = output_dir / f"{slug}_gameplay_smoke.json"
    if game_output.exists():
        game_output.unlink()
    command = [
        GODOT_BIN,
        "--headless",
        "--path",
        str(project_path),
        "--scene",
        "res://scenes/main.tscn",
        "--",
        "--smoke-test",
        f"--smoke-output={game_output}",
        f"--smoke-label={label}",
    ]
    env = os.environ.copy()
    env["HOME"] = f"/tmp/umuty-godot-gameplay-smoke-{slug}"
    started_at = time.time()
    process = subprocess.Popen(
        command,
        cwd=ROOT,
        env=env,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        start_new_session=True,
    )
    try:
        output, _stderr = process.communicate(timeout=timeout_seconds)
        report = {}
        report_exists = game_output.exists()
        if game_output.exists():
            report = json.loads(game_output.read_text(encoding="utf-8"))
        report_failures = report.get("failures", []) if isinstance(report, dict) else []
        if not report_exists:
            report_failures.append("smoke report was not written")
        status = "passed" if process.returncode == 0 and not report_failures else "failed"
        return {
            "slug": slug,
            "project_path": str(project_path.relative_to(ROOT)),
            "command": " ".join(command),
            "status": status,
            "returncode": process.returncode,
            "duration_seconds": round(time.time() - started_at, 3),
            "report_path": str(game_output),
            "report_failures": report_failures,
            "result_count": len(report.get("results", [])) if isinstance(report, dict) else 0,
            "known_exit_warning": "resources still in use at exit" in output,
            "output_tail": output.strip().splitlines()[-16:],
        }
    except subprocess.TimeoutExpired as exc:
        output = exc.stdout if isinstance(exc.stdout, str) else ""
        try:
            os.killpg(process.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        process.communicate()
        return {
            "slug": slug,
            "project_path": str(project_path.relative_to(ROOT)),
            "command": " ".join(command),
            "status": "failed",
            "returncode": None,
            "duration_seconds": round(time.time() - started_at, 3),
            "report_path": str(game_output),
            "report_failures": [f"timed out after {timeout_seconds}s"],
            "result_count": 0,
            "known_exit_warning": False,
            "output_tail": output.strip().splitlines()[-16:],
        }


def main() -> int:
    parser = argparse.ArgumentParser(description="Run gameplay smoke checks for all Umuty Godot games.")
    parser.add_argument("--output", default="/tmp/umuty_gameplay_smoke/summary.json", help="Combined JSON report path.")
    parser.add_argument("--timeout", type=int, default=60, help="Per-game timeout in seconds.")
    parser.add_argument("--label", default="gameplay", help="Smoke label forwarded to each Godot project.")
    parser.add_argument(
        "--games",
        nargs="+",
        help="Optional game slug filter. Accepts space-separated or comma-separated slugs.",
    )
    args = parser.parse_args()

    output_path = Path(args.output)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    games = select_games(args.games)
    results = [run_gameplay_smoke(slug, output_path.parent, args.timeout, args.label) for slug, _name in games]
    report = {
        "schema_version": 1,
        "runner": "scripts/run_gameplay_smoke.py",
        "engine_command": "godot",
        "total": len(results),
        "passed": sum(1 for result in results if result["status"] == "passed"),
        "failed": sum(1 for result in results if result["status"] != "passed"),
        "results": results,
    }
    output_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")

    for result in results:
        print(f"{result['slug']}: {result['status']} ({result['result_count']} steps, {result['duration_seconds']}s)")
    print(f"Summary: {output_path}")
    return 0 if report["failed"] == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
