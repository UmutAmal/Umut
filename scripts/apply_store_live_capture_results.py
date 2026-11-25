#!/usr/bin/env python3
"""Apply verified store live-capture runner results to screenshot manifests."""

from __future__ import annotations

import argparse
import json
import struct
import sys
from collections import Counter
from datetime import datetime, timedelta, timezone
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
PNG_COLOR_MODES = {
    0: "L",
    2: "RGB",
    3: "P",
    4: "LA",
    6: "RGBA",
}
TZ = timezone(timedelta(hours=3))


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, payload: dict) -> None:
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


def repo_path(path_value: str) -> Path:
    path = Path(path_value)
    if path.is_absolute():
        return path.resolve()
    return (ROOT / path).resolve()


def same_path(left: Path, right: Path) -> bool:
    return left.resolve() == right.resolve()


def read_png_metadata(path: Path) -> dict:
    with path.open("rb") as file:
        signature = file.read(8)
        if signature != PNG_SIGNATURE:
            raise ValueError("not a PNG file")
        ihdr_length = struct.unpack(">I", file.read(4))[0]
        chunk_type = file.read(4)
        if chunk_type != b"IHDR" or ihdr_length < 13:
            raise ValueError("missing PNG IHDR chunk")
        ihdr = file.read(13)
    width, height, bit_depth, color_type, compression, filter_method, interlace = struct.unpack(">IIBBBBB", ihdr)
    if compression != 0 or filter_method != 0:
        raise ValueError("unsupported PNG compression/filter metadata")
    return {
        "width": width,
        "height": height,
        "mode": PNG_COLOR_MODES.get(color_type, f"PNG_COLOR_{color_type}"),
        "bit_depth": bit_depth,
        "interlace": interlace,
    }


def expand_requested(values: list[str] | None) -> set[str]:
    requested: set[str] = set()
    for value in values or []:
        requested.update(part.strip() for part in value.split(",") if part.strip())
    return requested


def status_counts(items: list[dict], key: str, default: str = "") -> dict:
    return dict(sorted(Counter(str(item.get(key, default)) for item in items if str(item.get(key, default))).items()))


def evidence_payload(result: dict, packet: dict, png_metadata: dict, summary_path: Path, applied_at: str) -> dict:
    return {
        "capture_result_status": "passed",
        "capture_result_summary_path": str(summary_path),
        "capture_result_applied_at": applied_at,
        "capture_evidence_kind": "desktop_gui_live_runtime",
        "capture_output_verified": True,
        "capture_review_packet_verified": True,
        "capture_review_status": str(packet.get("status", "")),
        "capture_engine": str(packet.get("engine", "")),
        "captured_width": int(png_metadata["width"]),
        "captured_height": int(png_metadata["height"]),
        "captured_mode": str(png_metadata["mode"]),
        "captured_bit_depth": int(png_metadata["bit_depth"]),
        "captured_at_unix": packet.get("captured_at_unix"),
        "runner_output_path": str(result.get("output_path", "")),
        "runner_review_packet_path": str(result.get("review_packet_path", "")),
    }


def validate_result_against_job(result: dict, job: dict, summary_path: Path) -> tuple[dict | None, dict | None, list[str]]:
    errors: list[str] = []
    job_id = str(job.get("job_id", ""))
    expected_output = repo_path(str(job.get("live_capture_output_path", "")))
    expected_review = repo_path(str(job.get("review_packet_path", "")))
    result_output = repo_path(str(result.get("output_path", "")))
    result_review = repo_path(str(result.get("review_packet_path", "")))
    expected_size = (int(job.get("target_width", 0)), int(job.get("target_height", 0)))

    if str(result.get("status")) != "passed":
        errors.append(f"{job_id}: runner status must be passed, found {result.get('status')}")
    if not same_path(result_output, expected_output):
        errors.append(f"{job_id}: result output must be the store target path {expected_output}, found {result_output}")
    if not same_path(result_review, expected_review):
        errors.append(f"{job_id}: result review packet must be the store target path {expected_review}, found {result_review}")
    if not expected_output.exists():
        errors.append(f"{job_id}: captured PNG missing at {expected_output}")
    if not expected_review.exists():
        errors.append(f"{job_id}: review packet missing at {expected_review}")
    if errors:
        return None, None, errors

    try:
        png_metadata = read_png_metadata(expected_output)
    except Exception as exc:
        return None, None, [f"{job_id}: could not inspect captured PNG: {exc}"]
    try:
        packet = load_json(expected_review)
    except Exception as exc:
        return None, None, [f"{job_id}: could not read review packet: {exc}"]

    if (png_metadata["width"], png_metadata["height"]) != expected_size:
        errors.append(f"{job_id}: PNG size must be {expected_size}, found {(png_metadata['width'], png_metadata['height'])}")
    if png_metadata["mode"] != "RGB":
        errors.append(f"{job_id}: PNG mode must be RGB, found {png_metadata['mode']}")
    if str(packet.get("status")) != "passed":
        errors.append(f"{job_id}: review packet status must be passed, found {packet.get('status')}")
    if str(packet.get("game")) != str(job.get("game_slug")):
        errors.append(f"{job_id}: review packet game mismatch")
    if str(packet.get("locale")) != str(job.get("capture_locale", job.get("locale"))):
        errors.append(f"{job_id}: review packet locale mismatch")
    if int(packet.get("stage_id", -1)) != int(job.get("capture_stage_id", -2)):
        errors.append(f"{job_id}: review packet stage_id mismatch")
    if (int(packet.get("image_width", 0)), int(packet.get("image_height", 0))) != expected_size:
        errors.append(f"{job_id}: review packet image size mismatch")
    if result.get("image_width") and result.get("image_height"):
        if (int(result.get("image_width")), int(result.get("image_height"))) != expected_size:
            errors.append(f"{job_id}: runner summary image size mismatch")
    if not summary_path.exists():
        errors.append(f"{job_id}: summary path disappeared while applying results")
    return png_metadata, packet, errors


def apply_for_game(slug: str, results_by_id: dict[str, dict], summary_path: Path, applied_at: str, dry_run: bool) -> tuple[int, list[str]]:
    jobs_path = STORE_ROOT / slug / "screenshots" / "live_capture_jobs.json"
    plan_path = STORE_ROOT / slug / "screenshots" / "screenshot_approval_plan.json"
    manifest_path = STORE_ROOT / slug / "screenshots" / "screenshot_manifest.json"
    jobs_payload = load_json(jobs_path)
    plan = load_json(plan_path)
    manifest = load_json(manifest_path)
    jobs = jobs_payload.get("jobs", [])
    entries = plan.get("entries", [])
    job_index = {str(job.get("job_id")): job for job in jobs}
    entry_index = {str(entry.get("capture_job_id")): entry for entry in entries}
    errors: list[str] = []
    touched = 0

    for job_id, result in results_by_id.items():
        job = job_index.get(job_id)
        if not job:
            continue
        entry = entry_index.get(job_id)
        if not entry:
            errors.append(f"{job_id}: approval entry missing for capture job")
            continue
        png_metadata, packet, result_errors = validate_result_against_job(result, job, summary_path)
        errors.extend(result_errors)
        if result_errors or png_metadata is None or packet is None:
            continue
        evidence = evidence_payload(result, packet, png_metadata, summary_path, applied_at)
        job.update(evidence)
        job["job_status"] = "captured_for_review"
        job["approval_status"] = str(entry.get("approval_status", "pending_live_capture_review"))
        job["manual_review_blockers"] = [
            "pending App Store Connect or Google Play upload-preview crop/readability check",
            "pending reviewer initials/date",
            "pending final approval decision in screenshot_approval_plan.json",
        ]
        entry.update(evidence)
        entry["capture_job_status"] = "captured_for_review"
        entry["live_capture_review_status"] = str(packet.get("status", ""))
        entry["live_capture_output_verified"] = True
        entry["capture_review_packet_verified"] = True
        touched += 1

    if errors:
        return touched, errors

    job_status_counts = status_counts(jobs, "job_status")
    result_status_counts = status_counts(jobs, "capture_result_status", "not_captured")
    for container in (jobs_payload, plan, manifest):
        container["capture_job_status_counts"] = job_status_counts
        container["capture_result_status_counts"] = result_status_counts
        container["last_live_capture_result_summary_path"] = str(summary_path)
        container["last_live_capture_result_applied_at"] = applied_at
    jobs_payload["job_status_counts"] = job_status_counts

    if not dry_run and touched:
        write_json(jobs_path, jobs_payload)
        write_json(plan_path, plan)
        write_json(manifest_path, manifest)
    return touched, []


def write_live_capture_status() -> None:
    lines = [
        "# Store Live Capture Jobs",
        "",
        "Generated by `scripts/apply_store_live_capture_results.py` after verified runtime captures.",
        "",
        "These manifests track store screenshot capture evidence. They do not replace the required upload-preview or final human approval decision.",
        "",
        "| Game | Jobs | Pending Capture | Captured For Review | Manifest |",
        "| --- | ---: | ---: | ---: | --- |",
    ]
    total_jobs = 0
    total_pending = 0
    total_captured = 0
    for slug in GAME_SLUGS:
        path = STORE_ROOT / slug / "screenshots" / "live_capture_jobs.json"
        payload = load_json(path)
        counts = payload.get("job_status_counts", {})
        jobs = int(payload.get("total_jobs", 0))
        pending = int(counts.get("pending_capture", 0))
        captured = int(counts.get("captured_for_review", 0))
        total_jobs += jobs
        total_pending += pending
        total_captured += captured
        lines.append(f"| `{slug}` | {jobs} | {pending} | {captured} | `{path.relative_to(ROOT)}` |")
    lines.extend(
        [
            "",
            f"Total pending capture jobs: `{total_pending}` of `{total_jobs}`.",
            f"Total captured-for-review jobs: `{total_captured}` of `{total_jobs}`.",
            "",
            "Strict release requirement: every screenshot candidate still needs upload-preview/readability review and a final approval decision before store submission.",
        ]
    )
    (STORE_ROOT / "LIVE_CAPTURE_JOBS.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description="Apply verified store live-capture runner results to store screenshot manifests.")
    parser.add_argument("--summary", required=True, help="Path to scripts/run_store_live_capture_jobs.py summary JSON.")
    parser.add_argument("--games", nargs="+", help="Optional game slug filter. Accepts space-separated or comma-separated slugs.")
    parser.add_argument("--job-id", nargs="+", help="Optional capture job id filter. Accepts space-separated or comma-separated ids.")
    parser.add_argument("--dry-run", action="store_true", help="Verify and report without mutating manifests.")
    args = parser.parse_args()

    summary_path = Path(args.summary).expanduser().resolve()
    summary = load_json(summary_path)
    if summary.get("dry_run"):
        print(f"{summary_path}: dry-run summaries cannot be applied as live capture evidence.")
        return 1

    requested_games = expand_requested(args.games)
    requested_ids = expand_requested(args.job_id)
    selected_results = []
    for result in summary.get("results", []):
        if requested_games and str(result.get("game_slug")) not in requested_games:
            continue
        if requested_ids and str(result.get("job_id")) not in requested_ids:
            continue
        selected_results.append(result)
    if not selected_results:
        print("No matching live-capture results selected.")
        return 1
    failed = [result for result in selected_results if str(result.get("status")) != "passed"]
    if failed:
        print("Live-capture results contain failures; not applying partial evidence:")
        for result in failed:
            print(f"- {result.get('job_id')}: {result.get('status')} {result.get('failure', '')}")
        return 1

    results_by_id = {str(result.get("job_id")): result for result in selected_results}
    applied_at = datetime.now(TZ).strftime("%Y-%m-%d %H:%M:%S %z")
    total_touched = 0
    all_errors: list[str] = []
    for slug in GAME_SLUGS:
        if requested_games and slug not in requested_games:
            continue
        touched, errors = apply_for_game(slug, results_by_id, summary_path, applied_at, args.dry_run)
        total_touched += touched
        all_errors.extend(errors)

    unknown_ids = sorted(set(results_by_id) - {
        str(job.get("job_id"))
        for slug in GAME_SLUGS
        for job in load_json(STORE_ROOT / slug / "screenshots" / "live_capture_jobs.json").get("jobs", [])
    })
    if unknown_ids:
        all_errors.extend(f"{job_id}: result does not match any live-capture job manifest" for job_id in unknown_ids)
    if all_errors:
        print("Store live-capture result apply failed:")
        for error in all_errors:
            print(f"- {error}")
        return 1
    if not args.dry_run and total_touched:
        write_live_capture_status()
    mode = "verified dry run" if args.dry_run else "applied"
    print(f"Store live-capture results {mode}: {total_touched} jobs from {summary_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
