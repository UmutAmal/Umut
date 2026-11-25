#!/usr/bin/env python3
"""Generate executable live-capture job manifests for store screenshots."""

from __future__ import annotations

import json
from collections import Counter
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
STORE_ROOT = ROOT / "store"
GAME_SLUGS = [
    "meme-dash-arena",
    "merge-shitpost-market",
    "parkur-fail-simulator",
    "chaos-street-arena",
]
TARGET_DEVICE_CLASS = {
    "apple_iphone_6_9": "ios_phone_upload_preview",
    "apple_ipad_13": "ios_tablet_upload_preview",
    "google_phone": "android_phone_upload_preview",
}


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


def job_id_for(slug: str, entry: dict) -> str:
    return "%s_%s_%s_%02d" % (
        slug,
        str(entry.get("locale", "en")),
        str(entry.get("target", "google_phone")),
        int(entry.get("index", 1)),
    )


def capture_job(slug: str, plan_path: Path, entry: dict) -> dict:
    locale = str(entry.get("locale", "en"))
    target = str(entry.get("target", "google_phone"))
    index = int(entry.get("index", 1))
    job_id = job_id_for(slug, entry)
    output_path = Path("store") / slug / "screenshots" / "live_captures" / locale / target / f"{index:02d}.png"
    review_packet_path = Path("store") / slug / "screenshots" / "live_capture_evidence" / locale / target / f"{index:02d}.json"
    smoke_report_path = Path("/tmp/umuty_store_live_capture_jobs") / slug / locale / target / f"{index:02d}_smoke.json"
    smoke_label = "store_live_capture_%s_%s_%02d" % (locale, target, index)
    return {
        "job_id": job_id,
        "game_slug": slug,
        "locale": locale,
        "target": target,
        "index": index,
        "job_status": "pending_capture",
        "approval_status": str(entry.get("approval_status", "pending_live_capture_review")),
        "candidate_path": str(entry.get("candidate_path", "")),
        "target_width": int(entry.get("target_width", 0)),
        "target_height": int(entry.get("target_height", 0)),
        "target_device_class": TARGET_DEVICE_CLASS.get(target, "store_upload_preview"),
        "runtime_project_path": str(entry.get("runtime_project_path", f"games/{slug}/godot")),
        "runtime_scene": str(entry.get("runtime_scene", "res://scenes/main.tscn")),
        "runtime_stage_source": str(entry.get("runtime_stage_source", f"games/{slug}/godot/data/stages.json")),
        "capture_stage_id": int(entry.get("capture_stage_id", 1)),
        "capture_stage_display_name": str(entry.get("capture_stage_display_name", "")),
        "capture_locale": str(entry.get("capture_locale", locale)),
        "live_capture_output_path": str(output_path),
        "review_packet_path": str(review_packet_path),
        "smoke_report_path": str(smoke_report_path),
        "smoke_label": smoke_label,
        "headless_readiness_command": [
            "python3",
            "scripts/run_gameplay_smoke.py",
            "--games",
            slug,
            "--output",
            str(smoke_report_path),
            "--timeout",
            "90",
            "--label",
            smoke_label,
        ],
        "runtime_capture_contract": {
            "godot_command": [
                "godot",
                "--path",
                str(entry.get("runtime_project_path", f"games/{slug}/godot")),
                "--scene",
                str(entry.get("runtime_scene", "res://scenes/main.tscn")),
                "--",
                "--store-capture",
                f"--store-capture-stage={int(entry.get('capture_stage_id', 1))}",
                f"--store-capture-locale={locale}",
                f"--store-capture-output={output_path}",
                f"--store-capture-review-packet={review_packet_path}",
                f"--store-capture-width={int(entry.get('target_width', 0))}",
                f"--store-capture-height={int(entry.get('target_height', 0))}",
            ],
            "required_behavior": [
                "load the listed runtime stage",
                "set the listed locale before drawing user-facing text",
                "render polished gameplay or an in-game preview composition",
                "save a PNG at the exact target dimensions",
                "write the review packet with capture date, command, dimensions, and source stage",
            ],
        },
        "capture_runner_command": [
            "python3",
            "scripts/run_store_live_capture_jobs.py",
            "--job-id",
            job_id,
            "--output",
            "/tmp/umuty_store_live_capture_jobs/live_capture_summary.json",
        ],
        "store_review_contract": {
            "upload_preview_required": True,
            "replacement_policy": str(entry.get("replacement_policy", "")),
            "approval_plan_path": str(plan_path.relative_to(ROOT)),
            "approval_entry_key": {
                "locale": locale,
                "target": target,
                "index": index,
                "candidate_path": str(entry.get("candidate_path", "")),
            },
        },
        "must_show": entry.get("must_show", []),
        "acceptance_criteria": entry.get("acceptance_criteria", []),
        "review_evidence_required": entry.get("review_evidence_required", []),
        "manual_review_blockers": [
            "pending real device or real upload-preview crop check",
            "pending reviewer initials/date",
            "pending final approval decision in screenshot_approval_plan.json",
        ],
    }


def generate_for_game(slug: str) -> dict:
    plan_path = STORE_ROOT / slug / "screenshots" / "screenshot_approval_plan.json"
    manifest_path = STORE_ROOT / slug / "screenshots" / "screenshot_manifest.json"
    jobs_path = STORE_ROOT / slug / "screenshots" / "live_capture_jobs.json"
    plan = load_json(plan_path)
    manifest = load_json(manifest_path)
    entries = plan.get("entries", [])
    jobs = [capture_job(slug, plan_path, entry) for entry in entries]
    status_counts = Counter(job["job_status"] for job in jobs)
    target_counts = Counter(job["target"] for job in jobs)
    locale_counts = Counter(job["locale"] for job in jobs)

    payload = {
        "schema_version": 1,
        "game_slug": slug,
        "source": "scripts/generate_store_live_capture_jobs.py",
        "screenshot_approval_plan_path": str(plan_path.relative_to(ROOT)),
        "screenshot_manifest_path": str(manifest_path.relative_to(ROOT)),
        "total_jobs": len(jobs),
        "job_status_counts": dict(sorted(status_counts.items())),
        "target_counts": dict(sorted(target_counts.items())),
        "locale_counts": dict(sorted(locale_counts.items())),
        "strict_release_gate": "all jobs need live capture or upload-preview evidence before screenshot approval can be final",
        "jobs": jobs,
    }
    write_json(jobs_path, payload)

    plan["live_capture_jobs_path"] = str(jobs_path.relative_to(ROOT))
    plan["capture_job_status_counts"] = payload["job_status_counts"]
    plan["capture_job_strict_release_gate"] = payload["strict_release_gate"]
    for entry in plan.get("entries", []):
        job_id = job_id_for(slug, entry)
        locale = str(entry.get("locale", "en"))
        target = str(entry.get("target", "google_phone"))
        index = int(entry.get("index", 1))
        entry["capture_job_id"] = job_id
        entry["capture_job_status"] = "pending_capture"
        entry["capture_job_manifest_path"] = str(jobs_path.relative_to(ROOT))
        entry["live_capture_output_path"] = str(Path("store") / slug / "screenshots" / "live_captures" / locale / target / f"{index:02d}.png")
        entry["capture_review_packet_path"] = str(Path("store") / slug / "screenshots" / "live_capture_evidence" / locale / target / f"{index:02d}.json")
    write_json(plan_path, plan)

    manifest["live_capture_jobs_path"] = str(jobs_path.relative_to(ROOT))
    manifest["capture_job_status_counts"] = payload["job_status_counts"]
    manifest["capture_job_strict_release_gate"] = payload["strict_release_gate"]
    write_json(manifest_path, manifest)
    return payload


def write_status(manifests: list[dict]) -> None:
    lines = [
        "# Store Live Capture Jobs",
        "",
        "Generated by `scripts/generate_store_live_capture_jobs.py`.",
        "",
        "These manifests make screenshot review executable. They do not mark any live capture as complete.",
        "",
        "| Game | Jobs | Pending Capture | Manifest |",
        "| --- | ---: | ---: | --- |",
    ]
    total_jobs = 0
    total_pending = 0
    for manifest in manifests:
        slug = manifest["game_slug"]
        jobs = int(manifest.get("total_jobs", 0))
        pending = int(manifest.get("job_status_counts", {}).get("pending_capture", 0))
        total_jobs += jobs
        total_pending += pending
        path = f"store/{slug}/screenshots/live_capture_jobs.json"
        lines.append(f"| `{slug}` | {jobs} | {pending} | `{path}` |")
    lines.extend(
        [
            "",
            f"Total pending capture jobs: `{total_pending}` of `{total_jobs}`.",
            "",
            "Each job points back to a screenshot approval entry, the runtime stage, target dimensions, a headless readiness command, and the expected live-capture/review evidence paths.",
            "",
            "Strict release requirement: every screenshot candidate must have real upload-preview or live-capture evidence before approval is final.",
        ]
    )
    (STORE_ROOT / "LIVE_CAPTURE_JOBS.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> int:
    manifests = [generate_for_game(slug) for slug in GAME_SLUGS]
    write_status(manifests)
    print(f"Generated live-capture job manifests for {len(manifests)} games.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
