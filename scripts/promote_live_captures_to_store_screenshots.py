#!/usr/bin/env python3
"""Promote verified live runtime captures into store submission screenshot paths."""

from __future__ import annotations

import argparse
import hashlib
import json
import shutil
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
PROMOTION_STATUS = "promoted_to_submission_candidate"
SUBMISSION_SOURCE = "verified_live_runtime_capture"
PENDING_APPROVAL_STATUS = "pending_upload_preview_review"


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, payload: dict) -> None:
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


def repo_path(path_value: str) -> Path:
    path = Path(path_value)
    if path.is_absolute():
        return path.resolve()
    return (ROOT / path).resolve()


def read_png_metadata(path: Path) -> dict:
    with path.open("rb") as file:
        if file.read(8) != PNG_SIGNATURE:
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


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as file:
        for chunk in iter(lambda: file.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def expand_requested(values: list[str] | None) -> set[str]:
    requested: set[str] = set()
    for value in values or []:
        requested.update(part.strip() for part in value.split(",") if part.strip())
    return requested


def count_values(items: list[dict], key: str) -> dict:
    return dict(sorted(Counter(str(item.get(key, "")) for item in items if str(item.get(key, ""))).items()))


def entry_key(entry: dict) -> tuple:
    return (
        entry.get("locale"),
        entry.get("target"),
        entry.get("index"),
        entry.get("path") or entry.get("candidate_path"),
    )


def promotion_payload(job: dict, review_packet: dict, png_meta: dict, live_sha: str, candidate_sha: str, promoted_at: str) -> dict:
    return {
        "submission_source": SUBMISSION_SOURCE,
        "candidate_source": SUBMISSION_SOURCE,
        "live_capture_promotion_status": PROMOTION_STATUS,
        "live_capture_promoted_to_candidate": True,
        "live_capture_promoted_at": promoted_at,
        "live_capture_source_path": str(job.get("live_capture_output_path", "")),
        "live_capture_review_packet_path": str(job.get("review_packet_path", "")),
        "live_capture_sha256": live_sha,
        "candidate_sha256": candidate_sha,
        "candidate_file_size_bytes": repo_path(str(job.get("candidate_path", ""))).stat().st_size,
        "mode": str(png_meta["mode"]),
        "capture_engine": str(review_packet.get("engine", "")),
        "capture_review_status": str(review_packet.get("status", "")),
        "capture_stage_id": int(job.get("capture_stage_id", 0)),
        "capture_locale": str(job.get("capture_locale", job.get("locale", ""))),
        "capture_result_summary_path": str(job.get("capture_result_summary_path", "")),
    }


def verify_job(job: dict) -> tuple[Path, Path, dict, dict, str, list[str]]:
    errors: list[str] = []
    job_id = str(job.get("job_id", ""))
    live_path = repo_path(str(job.get("live_capture_output_path", "")))
    review_path = repo_path(str(job.get("review_packet_path", "")))
    candidate_path = repo_path(str(job.get("candidate_path", "")))
    expected_size = (int(job.get("target_width", 0)), int(job.get("target_height", 0)))
    if job.get("job_status") != "captured_for_review":
        errors.append(f"{job_id}: job_status must be captured_for_review")
    if job.get("capture_result_status") != "passed":
        errors.append(f"{job_id}: capture_result_status must be passed")
    if not live_path.exists():
        errors.append(f"{job_id}: live capture PNG missing at {live_path}")
    if not review_path.exists():
        errors.append(f"{job_id}: review packet missing at {review_path}")
    if errors:
        return live_path, candidate_path, {}, {}, "", errors
    try:
        png_meta = read_png_metadata(live_path)
    except Exception as exc:
        return live_path, candidate_path, {}, {}, "", [f"{job_id}: could not inspect live PNG: {exc}"]
    try:
        review_packet = load_json(review_path)
    except Exception as exc:
        return live_path, candidate_path, {}, {}, "", [f"{job_id}: could not read review packet: {exc}"]
    if (png_meta["width"], png_meta["height"]) != expected_size:
        errors.append(f"{job_id}: live PNG size must be {expected_size}, found {(png_meta['width'], png_meta['height'])}")
    if png_meta["mode"] != "RGB":
        errors.append(f"{job_id}: live PNG mode must be RGB, found {png_meta['mode']}")
    if review_packet.get("status") != "passed":
        errors.append(f"{job_id}: review packet status must be passed")
    if review_packet.get("game") != job.get("game_slug"):
        errors.append(f"{job_id}: review packet game mismatch")
    if review_packet.get("locale") != job.get("capture_locale", job.get("locale")):
        errors.append(f"{job_id}: review packet locale mismatch")
    if int(review_packet.get("stage_id", -1)) != int(job.get("capture_stage_id", -2)):
        errors.append(f"{job_id}: review packet stage_id mismatch")
    if (int(review_packet.get("image_width", 0)), int(review_packet.get("image_height", 0))) != expected_size:
        errors.append(f"{job_id}: review packet image size mismatch")
    live_sha = sha256(live_path) if not errors else ""
    return live_path, candidate_path, png_meta, review_packet, live_sha, errors


def promote_game(slug: str, requested_ids: set[str], dry_run: bool, promoted_at: str) -> tuple[int, list[str]]:
    manifest_path = STORE_ROOT / slug / "screenshots" / "screenshot_manifest.json"
    plan_path = STORE_ROOT / slug / "screenshots" / "screenshot_approval_plan.json"
    jobs_path = STORE_ROOT / slug / "screenshots" / "live_capture_jobs.json"
    manifest = load_json(manifest_path)
    plan = load_json(plan_path)
    jobs_payload = load_json(jobs_path)
    screenshots = manifest.get("screenshots", [])
    entries = plan.get("entries", [])
    jobs = jobs_payload.get("jobs", [])
    screenshot_by_key = {entry_key(entry): entry for entry in screenshots}
    approval_by_key = {entry_key(entry): entry for entry in entries}
    errors: list[str] = []
    promoted = 0

    for job in jobs:
        job_id = str(job.get("job_id", ""))
        if requested_ids and job_id not in requested_ids:
            continue
        key = (job.get("locale"), job.get("target"), job.get("index"), job.get("candidate_path"))
        screenshot = screenshot_by_key.get(key)
        approval_entry = approval_by_key.get(key)
        if screenshot is None:
            errors.append(f"{job_id}: screenshot manifest entry missing for {key}")
            continue
        if approval_entry is None:
            errors.append(f"{job_id}: approval plan entry missing for {key}")
            continue
        live_path, candidate_path, png_meta, review_packet, live_sha, job_errors = verify_job(job)
        errors.extend(job_errors)
        if job_errors:
            continue
        if not dry_run:
            candidate_path.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(live_path, candidate_path)
        candidate_sha = live_sha if dry_run else sha256(candidate_path)
        if candidate_sha != live_sha:
            errors.append(f"{job_id}: promoted candidate SHA mismatch")
            continue
        payload = promotion_payload(job, review_packet, png_meta, live_sha, candidate_sha, promoted_at)
        screenshot.update(payload)
        screenshot["width"] = int(png_meta["width"])
        screenshot["height"] = int(png_meta["height"])
        screenshot["license_status"] = "internal_original"
        approval_entry.update(payload)
        approval_entry["approval_status"] = PENDING_APPROVAL_STATUS
        approval_entry["upload_preview_status"] = "pending_upload_preview_review"
        approval_entry["replacement_policy"] = "live runtime capture is promoted as the submission candidate; approve only after upload-preview crop/readability review, otherwise recapture or replace"
        job.update(payload)
        job["submission_candidate_path"] = str(job.get("candidate_path", ""))
        job["upload_preview_status"] = "pending_upload_preview_review"
        promoted += 1

    if errors:
        return promoted, errors

    if promoted:
        plan["approval_status_counts"] = count_values(entries, "approval_status")
        plan["candidate_source_counts"] = count_values(entries, "candidate_source")
        plan["live_capture_promotion_counts"] = count_values(entries, "live_capture_promotion_status")
        plan["latest_live_capture_promotion_at"] = promoted_at
        plan["latest_live_capture_promotion_source"] = "scripts/promote_live_captures_to_store_screenshots.py"
        manifest["submission_source_counts"] = count_values(screenshots, "submission_source")
        manifest["candidate_source_counts"] = count_values(screenshots, "candidate_source")
        manifest["live_capture_promotion_counts"] = count_values(screenshots, "live_capture_promotion_status")
        manifest["current_submission_source"] = SUBMISSION_SOURCE
        manifest["latest_live_capture_promotion_at"] = promoted_at
        manifest["latest_live_capture_promotion_source"] = "scripts/promote_live_captures_to_store_screenshots.py"
        manifest["release_note"] = "Store submission screenshots are promoted from verified live runtime captures; strict release still requires upload-preview crop/readability review and final approval decisions."
        jobs_payload["submission_source_counts"] = count_values(jobs, "submission_source")
        jobs_payload["live_capture_promotion_counts"] = count_values(jobs, "live_capture_promotion_status")
        jobs_payload["latest_live_capture_promotion_at"] = promoted_at
        jobs_payload["latest_live_capture_promotion_source"] = "scripts/promote_live_captures_to_store_screenshots.py"
        if not dry_run:
            write_json(manifest_path, manifest)
            write_json(plan_path, plan)
            write_json(jobs_path, jobs_payload)
    return promoted, []


def write_promotion_status() -> None:
    lines = [
        "# Store Live Capture Promotion",
        "",
        "Generated by `scripts/promote_live_captures_to_store_screenshots.py`.",
        "",
        "This tracks live runtime captures promoted into the actual store screenshot submission paths. Final store approval still requires upload-preview crop/readability review.",
        "",
        "| Game | Screenshots | Promoted | Pending Upload Preview | Manifest |",
        "| --- | ---: | ---: | ---: | --- |",
    ]
    total_screenshots = 0
    total_promoted = 0
    total_pending = 0
    for slug in GAME_SLUGS:
        plan_path = STORE_ROOT / slug / "screenshots" / "screenshot_approval_plan.json"
        manifest_path = STORE_ROOT / slug / "screenshots" / "screenshot_manifest.json"
        plan = load_json(plan_path)
        promoted = int(plan.get("live_capture_promotion_counts", {}).get(PROMOTION_STATUS, 0))
        pending = int(plan.get("approval_status_counts", {}).get(PENDING_APPROVAL_STATUS, 0))
        screenshots = int(plan.get("total_candidates", 0))
        total_screenshots += screenshots
        total_promoted += promoted
        total_pending += pending
        lines.append(f"| `{slug}` | {screenshots} | {promoted} | {pending} | `{manifest_path.relative_to(ROOT)}` |")
    lines.extend(
        [
            "",
            f"Total promoted live-capture screenshots: `{total_promoted}` of `{total_screenshots}`.",
            f"Total pending upload-preview approvals: `{total_pending}` of `{total_screenshots}`.",
            "",
            "Strict release requirement: upload-preview/readability review, reviewer initials/date, and a final approval decision are still required before submission.",
        ]
    )
    (STORE_ROOT / "LIVE_CAPTURE_PROMOTION.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description="Promote verified live runtime captures into the store screenshot submission paths.")
    parser.add_argument("--games", nargs="+", help="Optional game slug filter. Accepts space-separated or comma-separated slugs.")
    parser.add_argument("--job-id", nargs="+", help="Optional live-capture job id filter. Accepts space-separated or comma-separated ids.")
    parser.add_argument("--dry-run", action="store_true", help="Verify promotion inputs without copying PNGs or mutating manifests.")
    args = parser.parse_args()

    requested_games = expand_requested(args.games)
    requested_ids = expand_requested(args.job_id)
    promoted_at = datetime.now(TZ).strftime("%Y-%m-%d %H:%M:%S %z")
    total_promoted = 0
    all_errors: list[str] = []
    for slug in GAME_SLUGS:
        if requested_games and slug not in requested_games:
            continue
        promoted, errors = promote_game(slug, requested_ids, args.dry_run, promoted_at)
        total_promoted += promoted
        all_errors.extend(errors)
    if all_errors:
        print("Live capture promotion failed:")
        for error in all_errors:
            print(f"- {error}")
        return 1
    if not args.dry_run and total_promoted:
        write_promotion_status()
    mode = "verified dry run" if args.dry_run else "promoted"
    print(f"Live captures {mode}: {total_promoted} screenshot candidates")
    return 0


if __name__ == "__main__":
    sys.exit(main())
