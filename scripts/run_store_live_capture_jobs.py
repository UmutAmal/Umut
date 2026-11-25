#!/usr/bin/env python3
"""Run or plan store live-capture jobs generated from screenshot approval plans."""

from __future__ import annotations

import argparse
import json
import os
import struct
import subprocess
import sys
import time
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
STORE_ROOT = ROOT / "store"
GAME_SLUGS = [
    "meme-dash-arena",
    "merge-shitpost-market",
    "parkur-fail-simulator",
    "chaos-street-arena",
]
PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


def read_png_size(path: Path) -> tuple[int, int]:
    with path.open("rb") as file:
        if file.read(8) != PNG_SIGNATURE:
            raise ValueError("not a PNG file")
        ihdr_length = struct.unpack(">I", file.read(4))[0]
        chunk_type = file.read(4)
        if chunk_type != b"IHDR" or ihdr_length < 13:
            raise ValueError("missing PNG IHDR chunk")
        ihdr = file.read(13)
    width, height = struct.unpack(">II", ihdr[:8])
    return width, height


def load_jobs() -> list[dict]:
    jobs: list[dict] = []
    for slug in GAME_SLUGS:
        path = STORE_ROOT / slug / "screenshots" / "live_capture_jobs.json"
        if not path.exists():
            continue
        payload = load_json(path)
        for job in payload.get("jobs", []):
            job = dict(job)
            job["_manifest_path"] = str(path.relative_to(ROOT))
            jobs.append(job)
    return jobs


def expand_requested(values: list[str] | None) -> list[str]:
    requested: list[str] = []
    for value in values or []:
        requested.extend(part.strip() for part in value.split(",") if part.strip())
    return requested


def select_jobs(all_jobs: list[dict], games: list[str] | None, job_ids: list[str] | None, limit: int | None) -> list[dict]:
    requested_games = set(expand_requested(games))
    requested_ids = set(expand_requested(job_ids))
    selected: list[dict] = []
    for job in all_jobs:
        if requested_games and job.get("game_slug") not in requested_games:
            continue
        if requested_ids and job.get("job_id") not in requested_ids:
            continue
        selected.append(job)
    if limit is not None:
        selected = selected[: max(0, limit)]
    return selected


def repo_path(path_value: str) -> Path:
    path = Path(path_value)
    if path.is_absolute():
        return path
    return (ROOT / path).resolve()


def command_for_job(job: dict, godot_bin: str, headless: bool, artifact_root: Path | None) -> tuple[list[str], Path, Path]:
    contract = job.get("runtime_capture_contract", {})
    command = [str(part) for part in contract.get("godot_command", [])]
    if not command:
        raise ValueError(f"{job.get('job_id')}: missing runtime_capture_contract.godot_command")
    command[0] = godot_bin
    if headless and "--headless" not in command:
        command.insert(1, "--headless")
    if artifact_root is None:
        output_path = repo_path(str(job.get("live_capture_output_path", "")))
        review_path = repo_path(str(job.get("review_packet_path", "")))
    else:
        slug = str(job.get("game_slug", "game"))
        locale = str(job.get("locale", "en"))
        target = str(job.get("target", "google_phone"))
        index = int(job.get("index", 1))
        output_path = artifact_root / slug / locale / target / f"{index:02d}.png"
        review_path = artifact_root / slug / locale / target / f"{index:02d}.json"
    for index, part in enumerate(command):
        if part == "--path" and index + 1 < len(command):
            command[index + 1] = str(repo_path(command[index + 1]))
        elif part.startswith("--store-capture-output="):
            command[index] = f"--store-capture-output={output_path}"
        elif part.startswith("--store-capture-review-packet="):
            command[index] = f"--store-capture-review-packet={review_path}"
    if not any(part.startswith("--store-capture-review-packet=") for part in command):
        command.append(f"--store-capture-review-packet={review_path}")
    return command, output_path, review_path


def run_job(job: dict, godot_bin: str, timeout: int, headless: bool, dry_run: bool, artifact_root: Path | None) -> dict:
    started_at = time.time()
    command, output_path, review_path = command_for_job(job, godot_bin, headless, artifact_root)
    result = {
        "job_id": job.get("job_id"),
        "game_slug": job.get("game_slug"),
        "target": job.get("target"),
        "locale": job.get("locale"),
        "index": job.get("index"),
        "command": " ".join(command),
        "output_path": str(output_path),
        "review_packet_path": str(review_path),
        "status": "planned" if dry_run else "failed",
    }
    if dry_run:
        result["duration_seconds"] = round(time.time() - started_at, 3)
        return result

    output_path.parent.mkdir(parents=True, exist_ok=True)
    review_path.parent.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env["HOME"] = f"/tmp/umuty-store-live-capture-{job.get('game_slug', 'game')}"
    try:
        completed = subprocess.run(
            command,
            cwd=ROOT,
            env=env,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout,
            check=False,
        )
        result["returncode"] = completed.returncode
        result["output_tail"] = completed.stdout.strip().splitlines()[-24:]
    except subprocess.TimeoutExpired as exc:
        output = exc.stdout if isinstance(exc.stdout, str) else ""
        result["returncode"] = None
        result["failure"] = f"timed out after {timeout}s"
        result["output_tail"] = output.strip().splitlines()[-24:]

    png_ok = False
    review_ok = False
    if output_path.exists():
        try:
            width, height = read_png_size(output_path)
            result["image_width"] = width
            result["image_height"] = height
            png_ok = (width, height) == (int(job.get("target_width", 0)), int(job.get("target_height", 0)))
            if not png_ok:
                result["failure"] = "captured PNG dimensions do not match target"
        except Exception as exc:
            result["failure"] = f"could not inspect captured PNG: {exc}"
    else:
        result["failure"] = "capture output PNG was not created"
    if review_path.exists():
        try:
            review = load_json(review_path)
            result["review_status"] = review.get("status")
            review_ok = review.get("status") == "passed"
            if not review_ok:
                result["failure"] = "review packet did not report passed"
        except Exception as exc:
            result["failure"] = f"could not read review packet: {exc}"
    else:
        result["failure"] = "capture review packet was not created"
    if result.get("returncode") == 0 and png_ok and review_ok:
        result["status"] = "passed"
        result.pop("failure", None)
    result["duration_seconds"] = round(time.time() - started_at, 3)
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description="Run store live-capture jobs for Umuty screenshot approval plans.")
    parser.add_argument("--games", nargs="+", help="Optional game slug filter. Accepts space-separated or comma-separated slugs.")
    parser.add_argument("--job-id", nargs="+", help="Optional capture job id filter. Accepts space-separated or comma-separated ids.")
    parser.add_argument("--limit", type=int, default=None, help="Limit selected jobs after filters.")
    parser.add_argument("--output", default="/tmp/umuty_store_live_capture_jobs/live_capture_summary.json", help="Summary JSON path.")
    parser.add_argument("--godot-bin", default="godot", help="Godot executable.")
    parser.add_argument("--timeout", type=int, default=90, help="Per-job timeout in seconds.")
    parser.add_argument("--headless", action="store_true", help="Insert --headless after the Godot binary.")
    parser.add_argument("--dry-run", action="store_true", help="Plan jobs without launching Godot.")
    parser.add_argument("--artifact-root", default=None, help="Override capture PNG/review packet root, useful for probes.")
    args = parser.parse_args()

    all_jobs = load_jobs()
    selected = select_jobs(all_jobs, args.games, args.job_id, args.limit)
    if not selected:
        raise SystemExit("No store live-capture jobs selected.")
    artifact_root = Path(args.artifact_root).expanduser().resolve() if args.artifact_root else None
    results = [run_job(job, args.godot_bin, args.timeout, args.headless, args.dry_run, artifact_root) for job in selected]
    report = {
        "schema_version": 1,
        "runner": "scripts/run_store_live_capture_jobs.py",
        "dry_run": args.dry_run,
        "total": len(results),
        "planned": sum(1 for result in results if result["status"] == "planned"),
        "passed": sum(1 for result in results if result["status"] == "passed"),
        "failed": sum(1 for result in results if result["status"] == "failed"),
        "results": results,
    }
    output_path = Path(args.output).expanduser().resolve()
    write_json(output_path, report)
    for result in results:
        print(f"{result['job_id']}: {result['status']}")
        if result.get("failure"):
            print(f"  failure: {result['failure']}")
    print(f"Store live-capture summary: {output_path}")
    return 0 if report["failed"] == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
