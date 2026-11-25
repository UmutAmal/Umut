#!/usr/bin/env python3
# ═══════════════════════════════════════════════════════════════════════════
# BU BETİK ÖLÜ — 2026-11-25 denetiminde tespit edildi. YERİNE:
#     python3 tools/qa/magaza.py
# ═══════════════════════════════════════════════════════════════════════════
# Aşağıdaki GAME_SLUGS listesi EMEKLİ dört oyunu taşıyor; bugünkü on bir
# oyunun hiçbiri burada geçmiyor. Ürettiği `store/store_ready_status.json`
# bu yüzden yanıltıcıydı ve depoda onu okuyan hiçbir araç yoktu. Dosya
# "superseded" olarak işaretlendi.
#
# Çalıştırılırsa eski dört oyunun durumunu yeniden yazar ve doğru kaydı
# ezer — bu yüzden `--force` olmadan çalışmayı reddeder.
# ═══════════════════════════════════════════════════════════════════════════
from __future__ import annotations

import json
import shutil
import sys
from datetime import datetime, timezone, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
STORE_ROOT = ROOT / "store"
TZ = timezone(timedelta(hours=3))

if "--force" not in sys.argv:
    print("generate_store_ready_status.py ÖLÜ: emekli dört oyunu yazıyor.")
    print("Bugünkü kayıt için: python3 tools/qa/magaza.py")
    print("Yine de çalıştırmak için: --force")
    raise SystemExit(2)
GAMES = [
    ("meme-dash-arena", "Meme Dash Arena"),
    ("merge-shitpost-market", "Merge Meme Market"),
    ("parkur-fail-simulator", "Parkour Fail Simulator"),
    ("chaos-street-arena", "Chaos Street Arena"),
]
FULL_QA_CANDIDATES = [
    Path("/tmp/umuty_store_live_capture_promotion_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_store_live_capture_all_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_store_live_capture_runtime_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_screenshot_approval_gate_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_progression_map_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_audio_direction_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_mastery_contract_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_setpiece_identity_full_qa_fixed/full_qa_summary.json"),
    Path("/tmp/umuty_story_arc_full_qa_fixed/full_qa_summary.json"),
    Path("/tmp/umuty_tactile_feedback_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_cinematic_pulse_full_qa_fixed/full_qa_summary.json"),
    Path("/tmp/umuty_showcase_sprint_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_session_polish_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_onboarding_milestones_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_retention_sprint_full_qa/full_qa_summary.json"),
    Path("/tmp/umuty_full_qa_after_platform_refresh/full_qa_summary.json"),
    Path("/tmp/umuty_full_qa_after_ios_probe_docs/full_qa_summary.json"),
]
STORE_LIVE_CAPTURE_PLAN_CANDIDATES = [
    Path("/tmp/umuty_store_live_capture_jobs_dry_run/live_capture_summary.json"),
]
STORE_LIVE_CAPTURE_RUNTIME_CANDIDATES = [
    Path("/tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json"),
    Path("/tmp/umuty_store_live_capture_jobs_gui_probe_clean/live_capture_summary.json"),
]
ANDROID_EXPORT_CANDIDATES = [
    Path("/tmp/umuty_mobile_export_smoke_live_promoted_all/mobile_export_smoke_summary.json"),
    Path("/tmp/umuty_mobile_export_smoke_after_android_refresh/mobile_export_smoke_summary.json"),
    Path("/tmp/umuty_mobile_export_smoke_stable_gradle/mobile_export_smoke_summary.json"),
]
IOS_EXPORT_CANDIDATES = [
    Path("/tmp/umuty_mobile_export_smoke_live_promoted_all/mobile_export_smoke_summary.json"),
    Path("/tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/mobile_export_smoke_summary.json"),
    Path("/tmp/umuty_mobile_export_smoke_stable_gradle/mobile_export_smoke_summary.json"),
]
ANDROID_LAUNCH_CANDIDATES = [
    Path("/tmp/umuty_appium_android_launch_smoke_live_promoted/appium_android_launch_smoke_summary.json"),
    Path("/tmp/umuty_appium_android_launch_smoke_after_android_refresh/appium_android_launch_smoke_summary.json"),
    Path("/tmp/umuty_appium_android_launch_smoke_store_ready/appium_android_launch_smoke_summary.json"),
]
ANDROID_PERFORMANCE_CANDIDATES = [
    Path("/tmp/umuty_android_performance_smoke_live_promoted/android_performance_smoke_summary.json"),
    Path("/tmp/umuty_android_performance_smoke_after_android_refresh/android_performance_smoke_summary.json"),
    Path("/tmp/umuty_android_performance_smoke_store_ready_warned/android_performance_smoke_summary.json"),
]
IOS_DEVICE_PROBE_CANDIDATES = [
    Path("/tmp/umuty_ios_xcode_build_smoke_after_runtime_install/ios_xcode_build_smoke_summary.json"),
    Path("/tmp/umuty_ios_xcode_build_smoke_after_runtime_fix/ios_xcode_build_smoke_summary.json"),
    Path("/tmp/umuty_ios_xcode_build_smoke_current/ios_xcode_build_smoke_summary.json"),
]
IOS_SIM_PROBE_CANDIDATES = [
    Path("/tmp/umuty_ios_simulator_build_probe_after_runtime_install_classified/ios_xcode_build_smoke_summary.json"),
    Path("/tmp/umuty_ios_simulator_build_probe_after_runtime_install/ios_xcode_build_smoke_summary.json"),
    Path("/tmp/umuty_ios_simulator_build_probe_current/ios_xcode_build_smoke_summary.json"),
]
ANDROID_APK_DIR_CANDIDATES = [
    Path("/tmp/umuty_mobile_export_smoke_live_promoted_all/android"),
    Path("/tmp/umuty_mobile_export_smoke_after_android_refresh/android"),
    Path("/tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/android"),
    Path("/tmp/umuty_mobile_export_smoke_stable_gradle/android"),
]
IOS_PROJECT_DIR_CANDIDATES = [
    Path("/tmp/umuty_mobile_export_smoke_live_promoted_all/ios"),
    Path("/tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/ios"),
    Path("/tmp/umuty_mobile_export_smoke_stable_gradle/ios"),
]


def load_json(path: Path) -> dict | None:
    if not path.exists():
        return None
    return json.loads(path.read_text(encoding="utf-8"))


def first_existing(paths: list[Path]) -> Path:
    for path in paths:
        if path.exists():
            return path
    return paths[0]


def count_stage_records(slug: str) -> int:
    data_dir = ROOT / "games" / slug / "godot" / "data"
    total = 0
    for path in data_dir.glob("*stages*.json"):
        payload = load_json(path)
        if not payload:
            continue
        stages = payload.get("stages") or payload.get("missions") or payload.get("tasks")
        if isinstance(stages, list):
            total += len(stages)
    return total


def count_manifest_items(path: Path, key: str) -> int:
    payload = load_json(path)
    if not payload:
        return 0
    value = payload.get(key, [])
    return len(value) if isinstance(value, list) else 0


def screenshot_approval_counts(slug: str) -> dict:
    path = STORE_ROOT / slug / "screenshots" / "screenshot_approval_plan.json"
    payload = load_json(path)
    if not payload:
        return {"total": 0, "pending": 0, "pending_upload_preview": 0}
    counts = payload.get("approval_status_counts", {})
    final_statuses = {"approved_candidate", "replaced_with_live_capture"}
    pending_total = sum(int(value) for status, value in counts.items() if status not in final_statuses)
    return {
        "total": int(payload.get("total_candidates", 0)),
        "pending": pending_total,
        "pending_upload_preview": int(counts.get("pending_upload_preview_review", 0)),
    }


def live_capture_job_counts(slug: str) -> dict:
    path = STORE_ROOT / slug / "screenshots" / "live_capture_jobs.json"
    payload = load_json(path)
    if not payload:
        return {"total": 0, "pending": 0, "captured_for_review": 0}
    counts = payload.get("job_status_counts", {})
    return {
        "total": int(payload.get("total_jobs", 0)),
        "pending": int(counts.get("pending_capture", 0)),
        "captured_for_review": int(counts.get("captured_for_review", 0)),
    }


def live_capture_promotion_counts(slug: str) -> dict:
    path = STORE_ROOT / slug / "screenshots" / "screenshot_manifest.json"
    payload = load_json(path)
    if not payload:
        return {"promoted": 0}
    counts = payload.get("live_capture_promotion_counts", {})
    return {
        "promoted": int(counts.get("promoted_to_submission_candidate", 0)),
    }


def apk_size(slug: str) -> int | None:
    for apk_dir in ANDROID_APK_DIR_CANDIDATES:
        path = apk_dir / f"{slug}-debug.apk"
        if path.exists():
            return path.stat().st_size
    return None


def ios_project_exists(slug: str) -> bool:
    return any((project_dir / f"{slug}-ios.xcodeproj").exists() for project_dir in IOS_PROJECT_DIR_CANDIDATES)


def game_status(slug: str, title: str) -> dict:
    approvals = screenshot_approval_counts(slug)
    capture_jobs = live_capture_job_counts(slug)
    promotions = live_capture_promotion_counts(slug)
    return {
        "slug": slug,
        "title": title,
        "stage_records": count_stage_records(slug),
        "screenshots": count_manifest_items(STORE_ROOT / slug / "screenshots" / "screenshot_manifest.json", "screenshots"),
        "screenshot_approval_total": approvals["total"],
        "screenshot_approval_pending": approvals["pending"],
        "screenshot_approval_pending_upload_preview": approvals["pending_upload_preview"],
        "live_capture_job_total": capture_jobs["total"],
        "live_capture_job_pending": capture_jobs["pending"],
        "live_capture_job_captured_for_review": capture_jobs["captured_for_review"],
        "live_capture_promoted_to_submission": promotions["promoted"],
        "listing_assets": count_manifest_items(STORE_ROOT / slug / "listing_asset_manifest.json", "assets"),
        "android_apk_size_bytes": apk_size(slug),
        "ios_xcode_project_exists": ios_project_exists(slug),
        "store_listing_en": (STORE_ROOT / slug / "listing.en.json").exists(),
        "store_listing_tr": (STORE_ROOT / slug / "listing.tr.json").exists(),
        "privacy_declaration": (STORE_ROOT / slug / "privacy.json").exists(),
        "age_rating_notes": (STORE_ROOT / slug / "age_rating_notes.json").exists(),
    }


def command_status(report: dict | None, success_key: str = "failed") -> str:
    if not report:
        return "missing"
    if report.get("blocked", 0):
        return "blocked"
    if report.get(success_key) == 0:
        return "passed"
    return "failed"


def report_summary() -> dict:
    latest_full_qa = first_existing(FULL_QA_CANDIDATES)
    latest_store_capture_plan = first_existing(STORE_LIVE_CAPTURE_PLAN_CANDIDATES)
    latest_store_capture_runtime = first_existing(STORE_LIVE_CAPTURE_RUNTIME_CANDIDATES)
    latest_android_export = first_existing(ANDROID_EXPORT_CANDIDATES)
    latest_ios_export = first_existing(IOS_EXPORT_CANDIDATES)
    latest_android_launch = first_existing(ANDROID_LAUNCH_CANDIDATES)
    latest_android_performance = first_existing(ANDROID_PERFORMANCE_CANDIDATES)
    latest_ios_device = first_existing(IOS_DEVICE_PROBE_CANDIDATES)
    latest_ios_sim = first_existing(IOS_SIM_PROBE_CANDIDATES)
    full_qa = load_json(latest_full_qa)
    store_capture_plan = load_json(latest_store_capture_plan)
    store_capture_runtime = load_json(latest_store_capture_runtime)
    android_export = load_json(latest_android_export)
    ios_export = load_json(latest_ios_export)
    android_launch = load_json(latest_android_launch)
    android_performance = load_json(latest_android_performance)
    ios_device = load_json(latest_ios_device)
    ios_sim = load_json(latest_ios_sim)
    disk = shutil.disk_usage(ROOT)
    return {
        "generated_at": datetime.now(TZ).strftime("%Y-%m-%d %H:%M:%S %z"),
        "overall_status": "not_store_ready",
        "games": [game_status(slug, title) for slug, title in GAMES],
        "automation_evidence": {
            "full_qa": {"status": command_status(full_qa), "report": str(latest_full_qa)},
            "store_live_capture_plan": {"status": command_status(store_capture_plan), "report": str(latest_store_capture_plan)},
            "store_live_capture_runtime": {"status": command_status(store_capture_runtime), "report": str(latest_store_capture_runtime)},
            "android_export": {"status": command_status(android_export), "report": str(latest_android_export)},
            "ios_export": {"status": command_status(ios_export), "report": str(latest_ios_export)},
            "android_launch": {"status": command_status(android_launch), "report": str(latest_android_launch)},
            "android_performance": {"status": command_status(android_performance), "report": str(latest_android_performance)},
            "ios_device_probe": {"status": command_status(ios_device), "report": str(latest_ios_device)},
            "ios_simulator_probe": {"status": command_status(ios_sim), "report": str(latest_ios_sim)},
        },
        "release_blockers": [
            "Publish public privacy policy URL and public support/contact URL.",
            "Replace placeholder Apple Team ID with real Apple Developer Team ID and signing assets.",
            "Run signed iOS real-device install/launch or archive validation after Apple signing is configured.",
            "Do not rely on iOS simulator launch as the main Godot release path; Godot stable docs currently note iOS simulator export is unsupported.",
            "Complete App Store Connect age-rating and privacy forms.",
            "Complete Google Play Data safety, target audience, app content, and IARC/content rating forms.",
            "Complete every screenshot approval plan entry with upload-preview/readability review, reviewer initials/date, and final approval decision.",
            "Run longer Android gameplay performance traces and at least one low-end physical Android device pass.",
        ],
        "local_disk": {
            "path": str(ROOT),
            "free_gib": round(disk.free / (1024**3), 2),
            "used_gib": round(disk.used / (1024**3), 2),
            "total_gib": round(disk.total / (1024**3), 2),
        },
    }


def markdown(report: dict) -> str:
    lines = [
        "# Umuty Store Ready Status",
        "",
        f"Generated: `{report['generated_at']}`",
        "",
        f"Overall status: `{report['overall_status']}`",
        "",
        "## Automated Evidence",
    ]
    for name, item in report["automation_evidence"].items():
        lines.append(f"- `{name}`: `{item['status']}` via `{item['report']}`")
    lines.extend(["", "## Game Matrix"])
    for game in report["games"]:
        lines.append(
            "- `{slug}`: stages `{stages}`, screenshots `{screenshots}`, screenshot approvals `{approvals_pending}/{approvals_total}` pending (`{upload_preview_pending}` upload-preview), listing assets `{assets}`, "
            "live capture jobs `{capture_pending}/{capture_total}` pending and `{capture_captured}/{capture_total}` captured-for-review, submission screenshots `{capture_promoted}/{capture_total}` live-promoted, APK bytes `{apk}`, iOS project `{ios}`, EN/TR listings `{en}/{tr}`".format(
                slug=game["slug"],
                stages=game["stage_records"],
                screenshots=game["screenshots"],
                approvals_pending=game["screenshot_approval_pending"],
                approvals_total=game["screenshot_approval_total"],
                upload_preview_pending=game["screenshot_approval_pending_upload_preview"],
                capture_pending=game["live_capture_job_pending"],
                capture_total=game["live_capture_job_total"],
                capture_captured=game["live_capture_job_captured_for_review"],
                capture_promoted=game["live_capture_promoted_to_submission"],
                assets=game["listing_assets"],
                apk=game["android_apk_size_bytes"],
                ios=game["ios_xcode_project_exists"],
                en=game["store_listing_en"],
                tr=game["store_listing_tr"],
            )
        )
    lines.extend(["", "## Release Blockers"])
    for blocker in report["release_blockers"]:
        lines.append(f"- {blocker}")
    lines.extend(
        [
            "",
            "## Local Machine Note",
            f"- Free disk: `{report['local_disk']['free_gib']} GiB` of `{report['local_disk']['total_gib']} GiB`.",
            "- Low disk can slow Godot/Xcode/Python validation and can block large Xcode simulator/runtime downloads.",
        ]
    )
    return "\n".join(lines) + "\n"


def main() -> int:
    report = report_summary()
    json_path = STORE_ROOT / "store_ready_status.json"
    md_path = STORE_ROOT / "STORE_READY_STATUS.md"
    json_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")
    md_path.write_text(markdown(report), encoding="utf-8")
    print(f"Generated {md_path}")
    print(f"Generated {json_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
