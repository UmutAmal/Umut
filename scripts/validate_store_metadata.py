#!/usr/bin/env python3
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
STORE_ROOT = ROOT / "store"
GAME_SLUGS = [
    "meme-dash-arena",
    "merge-shitpost-market",
    "parkur-fail-simulator",
    "chaos-street-arena",
]
SCREENSHOT_TARGETS = {
    "apple_iphone_6_9": (1290, 2796),
    "apple_ipad_13": (2064, 2752),
    "google_phone": (1080, 1920),
}
SCREENSHOT_LOCALES = {"en", "tr"}
SCREENSHOTS_PER_TARGET = 5
PROMOTED_SUBMISSION_SOURCE = "verified_live_runtime_capture"
PENDING_APPROVAL_STATUSES = {"pending_live_capture_review", "pending_upload_preview_review"}
LISTING_ASSET_EXPECTATIONS = {
    "app_store_icon": (1024, 1024),
    "google_play_icon": (512, 512),
    "google_play_feature_graphic": (1024, 500),
}
PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
PNG_COLOR_MODES = {
    0: "L",
    2: "RGB",
    3: "P",
    4: "LA",
    6: "RGBA",
}


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def contains_todo(value: object) -> bool:
    if isinstance(value, str):
        return "TODO_" in value or value.strip() == ""
    if isinstance(value, list):
        return any(contains_todo(item) for item in value)
    if isinstance(value, dict):
        return any(contains_todo(item) for item in value.values())
    return False


def read_png_metadata(path: Path) -> dict:
    with path.open("rb") as file:
        signature = file.read(8)
        if signature != PNG_SIGNATURE:
            raise ValueError("not a PNG file")
        ihdr_length = struct.unpack(">I", file.read(4))[0]
        chunk_type = file.read(4)
        if chunk_type != b"IHDR":
            raise ValueError("missing PNG IHDR chunk")
        if ihdr_length < 13:
            raise ValueError("invalid PNG IHDR length")
        ihdr = file.read(13)
    width, height, bit_depth, color_type, compression, filter_method, interlace = struct.unpack(">IIBBBBB", ihdr)
    if compression != 0 or filter_method != 0:
        raise ValueError("unsupported PNG compression/filter metadata")
    return {
        "size": (width, height),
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


def validate_listing(slug: str, locale: str, strict: bool) -> list[str]:
    path = STORE_ROOT / slug / f"listing.{locale}.json"
    if not path.exists():
        return [f"{path}: missing store listing"]
    payload = load_json(path)
    errors: list[str] = []
    app_name = payload.get("app_name", "")
    subtitle = payload.get("subtitle", "")
    short_description = payload.get("short_description", "")
    full_description = payload.get("full_description", "")
    keywords = payload.get("ios_keywords", [])
    keyword_text = ",".join(keywords)

    if payload.get("game_slug") != slug:
        errors.append(f"{path}: game_slug must be {slug}")
    if payload.get("locale") != locale:
        errors.append(f"{path}: locale must be {locale}")
    if len(app_name) > 30:
        errors.append(f"{path}: app_name exceeds conservative 30 character store title limit")
    if len(subtitle) > 30:
        errors.append(f"{path}: subtitle exceeds conservative 30 character App Store subtitle limit")
    if len(short_description) > 80:
        errors.append(f"{path}: short_description exceeds Google Play 80 character limit")
    if not full_description or len(full_description) > 4000:
        errors.append(f"{path}: full_description must be non-empty and <= 4000 characters")
    if not isinstance(keywords, list) or not keywords:
        errors.append(f"{path}: ios_keywords must be a non-empty list")
    elif len(keyword_text) > 100:
        errors.append(f"{path}: joined ios_keywords exceed App Store 100 character keyword limit")

    privacy_repo_path = ROOT / payload.get("privacy_policy_repo_path", "")
    if not privacy_repo_path.exists():
        errors.append(f"{path}: privacy_policy_repo_path does not exist: {privacy_repo_path}")
    if strict and contains_todo(payload):
        errors.append(f"{path}: strict mode forbids TODO public URLs or blank store fields")
    return errors


def validate_privacy(slug: str, strict: bool) -> list[str]:
    path = STORE_ROOT / slug / "privacy.json"
    if not path.exists():
        return [f"{path}: missing privacy declaration"]
    payload = load_json(path)
    errors: list[str] = []
    expected_false = [
        "contains_ads",
        "contains_iap",
        "requires_account",
        "user_data_collected",
        "user_data_shared",
        "tracking",
    ]
    if payload.get("game_slug") != slug:
        errors.append(f"{path}: game_slug must be {slug}")
    if payload.get("offline_first") is not True:
        errors.append(f"{path}: offline_first must be true for current v1 assumption")
    for key in expected_false:
        if payload.get(key) is not False:
            errors.append(f"{path}: {key} must be false for current v1 assumption")
    apple = payload.get("apple_app_privacy", {})
    google = payload.get("google_play_data_safety", {})
    if apple.get("data_not_collected") is not True or apple.get("tracking") is not False:
        errors.append(f"{path}: Apple privacy declaration must state no data collection and no tracking")
    if google.get("collects_user_data") is not False or google.get("shares_user_data") is not False:
        errors.append(f"{path}: Google Data safety declaration must state no collection and no sharing")
    blockers = payload.get("release_blockers", [])
    if not isinstance(blockers, list) or not blockers:
        errors.append(f"{path}: release_blockers must document remaining store blockers")
    if strict and blockers:
        errors.append(f"{path}: strict mode forbids unresolved release blockers")
    return errors


def validate_age(slug: str, strict: bool) -> list[str]:
    path = STORE_ROOT / slug / "age_rating_notes.json"
    if not path.exists():
        return [f"{path}: missing age rating notes"]
    payload = load_json(path)
    errors: list[str] = []
    if payload.get("game_slug") != slug:
        errors.append(f"{path}: game_slug must be {slug}")
    for key in ["apple_age_rating_questionnaire_note_en", "apple_age_rating_questionnaire_note_tr"]:
        if not payload.get(key):
            errors.append(f"{path}: {key} must be present")
    flags = payload.get("known_content_flags", {})
    for forbidden in ["gambling", "loot_boxes", "chat", "user_generated_content", "ads", "location"]:
        if flags.get(forbidden) is not False:
            errors.append(f"{path}: {forbidden} must be false for current v1 assumption")
    blockers = payload.get("release_blockers", [])
    if not isinstance(blockers, list) or not blockers:
        errors.append(f"{path}: release_blockers must document questionnaire requirements")
    if strict and blockers:
        errors.append(f"{path}: strict mode forbids unresolved age-rating blockers")
    return errors


def validate_screenshots(slug: str, strict: bool, deep_images: bool) -> list[str]:
    path = STORE_ROOT / slug / "screenshots" / "screenshot_manifest.json"
    if not path.exists():
        return [f"{path}: missing screenshot manifest"]
    payload = load_json(path)
    errors: list[str] = []
    if payload.get("game_slug") != slug:
        errors.append(f"{path}: game_slug must be {slug}")
    if payload.get("license_status") != "internal_original":
        errors.append(f"{path}: screenshots must be marked internal_original")
    screenshots = payload.get("screenshots", [])
    if not isinstance(screenshots, list):
        return [f"{path}: screenshots must be a list"]

    expected_count = len(SCREENSHOT_TARGETS) * len(SCREENSHOT_LOCALES) * SCREENSHOTS_PER_TARGET
    if len(screenshots) != expected_count:
        errors.append(f"{path}: expected {expected_count} screenshots, found {len(screenshots)}")

    seen = set()
    for entry in screenshots:
        locale = entry.get("locale")
        target = entry.get("target")
        index = entry.get("index")
        screenshot_path = ROOT / entry.get("path", "")
        key = (locale, target, index)
        if key in seen:
            errors.append(f"{path}: duplicate screenshot key {key}")
        seen.add(key)
        if locale not in SCREENSHOT_LOCALES:
            errors.append(f"{path}: screenshot {entry.get('path')} has invalid locale {locale}")
        if target not in SCREENSHOT_TARGETS:
            errors.append(f"{path}: screenshot {entry.get('path')} has invalid target {target}")
            continue
        if not isinstance(index, int) or index < 1 or index > SCREENSHOTS_PER_TARGET:
            errors.append(f"{path}: screenshot {entry.get('path')} has invalid index {index}")
        if entry.get("license_status") != "internal_original":
            errors.append(f"{path}: screenshot {entry.get('path')} must be internal_original")
        if not screenshot_path.exists():
            errors.append(f"{path}: screenshot file missing: {screenshot_path}")
            continue
        expected_size = SCREENSHOT_TARGETS[target]
        manifest_size = (entry.get("width"), entry.get("height"))
        if manifest_size != expected_size:
            errors.append(f"{path}: screenshot {entry.get('path')} manifest size must be {expected_size}, found {manifest_size}")
        manifest_mode = entry.get("mode")
        if manifest_mode and manifest_mode != "RGB":
            errors.append(f"{path}: screenshot {entry.get('path')} manifest mode must be RGB, found {manifest_mode}")
        try:
            if screenshot_path.stat().st_size < 100_000:
                errors.append(f"{screenshot_path}: file is suspiciously small for a store screenshot")
            if deep_images:
                metadata = read_png_metadata(screenshot_path)
                if metadata["size"] != expected_size:
                    errors.append(f"{screenshot_path}: expected size {expected_size}, found {metadata['size']}")
                if metadata["mode"] != "RGB":
                    errors.append(f"{screenshot_path}: expected RGB image, found {metadata['mode']}")
        except Exception as exc:
            errors.append(f"{screenshot_path}: could not inspect screenshot: {exc}")
        if entry.get("submission_source") == PROMOTED_SUBMISSION_SOURCE:
            errors.extend(validate_promoted_screenshot_evidence(path, entry, expected_size))

    if strict and payload.get("release_note"):
        errors.append(f"{path}: strict mode requires final screenshot release_note to be cleared after live capture review")
    errors.extend(validate_screenshot_approval_plan(slug, payload, strict, expected_count))
    return errors


def validate_screenshot_approval_plan(slug: str, screenshot_manifest: dict, strict: bool, expected_count: int) -> list[str]:
    plan_path = STORE_ROOT / slug / "screenshots" / "screenshot_approval_plan.json"
    errors: list[str] = []
    if not plan_path.exists():
        return [f"{plan_path}: missing screenshot approval plan"]
    plan = load_json(plan_path)
    if plan.get("game_slug") != slug:
        errors.append(f"{plan_path}: game_slug must be {slug}")
    if screenshot_manifest.get("approval_plan_path") != str(plan_path.relative_to(ROOT)):
        errors.append(f"{STORE_ROOT / slug / 'screenshots' / 'screenshot_manifest.json'}: approval_plan_path must point to {plan_path.relative_to(ROOT)}")
    if int(plan.get("total_candidates", -1)) != expected_count:
        errors.append(f"{plan_path}: expected {expected_count} approval candidates, found {plan.get('total_candidates')}")
    entries = plan.get("entries", [])
    if not isinstance(entries, list):
        return errors + [f"{plan_path}: entries must be a list"]
    if len(entries) != expected_count:
        errors.append(f"{plan_path}: expected {expected_count} entries, found {len(entries)}")
    manifest_keys = {
        (entry.get("locale"), entry.get("target"), entry.get("index"), entry.get("path"))
        for entry in screenshot_manifest.get("screenshots", [])
    }
    plan_keys = set()
    observed_status_counts: Counter[str] = Counter()
    final_statuses = {"approved_candidate", "replaced_with_live_capture"}
    for entry in entries:
        key = (entry.get("locale"), entry.get("target"), entry.get("index"), entry.get("candidate_path"))
        plan_keys.add(key)
        if key not in manifest_keys:
            errors.append(f"{plan_path}: approval entry does not match screenshot manifest: {key}")
        if entry.get("candidate_license_status") != "internal_original":
            errors.append(f"{plan_path}: {entry.get('candidate_path')} must remain internal_original")
        approval_status = str(entry.get("approval_status", ""))
        observed_status_counts[approval_status] += 1
        if approval_status.startswith("pending_") and approval_status not in PENDING_APPROVAL_STATUSES:
            errors.append(f"{plan_path}: unsupported pending approval status {approval_status} for {entry.get('candidate_path')}")
        if strict and entry.get("approval_status") not in final_statuses:
            errors.append(f"{plan_path}: strict mode requires final approval for {entry.get('candidate_path')}")
        required = ["replacement_policy", "acceptance_criteria", "review_evidence_required", "runtime_project_path", "runtime_scene"]
        for key_name in required:
            if not entry.get(key_name):
                errors.append(f"{plan_path}: {entry.get('candidate_path')} missing {key_name}")
        if entry.get("candidate_source") == PROMOTED_SUBMISSION_SOURCE:
            for key_name in ["live_capture_source_path", "live_capture_review_packet_path", "live_capture_sha256", "candidate_sha256", "live_capture_promotion_status"]:
                if not entry.get(key_name):
                    errors.append(f"{plan_path}: {entry.get('candidate_path')} promoted candidate missing {key_name}")
    if manifest_keys != plan_keys:
        errors.append(f"{plan_path}: approval entry set must exactly match screenshot manifest entries")
    expected_counts = dict(sorted(observed_status_counts.items()))
    counts = plan.get("approval_status_counts", {})
    if counts != expected_counts:
        errors.append(f"{plan_path}: approval_status_counts mismatch; expected {expected_counts}, found {counts}")
    errors.extend(validate_live_capture_jobs(slug, screenshot_manifest, plan, strict, expected_count))
    return errors


def validate_promoted_screenshot_evidence(manifest_path: Path, entry: dict, expected_size: tuple[int, int]) -> list[str]:
    errors: list[str] = []
    screenshot_path = ROOT / str(entry.get("path", ""))
    live_path = ROOT / str(entry.get("live_capture_source_path", ""))
    review_path = ROOT / str(entry.get("live_capture_review_packet_path", ""))
    if not live_path.exists():
        errors.append(f"{manifest_path}: promoted screenshot missing live source {live_path}")
        return errors
    if not review_path.exists():
        errors.append(f"{manifest_path}: promoted screenshot missing review packet {review_path}")
        return errors
    try:
        live_metadata = read_png_metadata(live_path)
        if live_metadata["size"] != expected_size:
            errors.append(f"{live_path}: promoted live source size must be {expected_size}, found {live_metadata['size']}")
        if live_metadata["mode"] != "RGB":
            errors.append(f"{live_path}: promoted live source mode must be RGB, found {live_metadata['mode']}")
    except Exception as exc:
        errors.append(f"{live_path}: could not inspect promoted live source: {exc}")
    try:
        candidate_sha = sha256(screenshot_path)
        live_sha = sha256(live_path)
    except Exception as exc:
        errors.append(f"{manifest_path}: could not hash promoted screenshot evidence: {exc}")
        return errors
    if candidate_sha != live_sha:
        errors.append(f"{manifest_path}: promoted screenshot {entry.get('path')} does not match live source SHA")
    if entry.get("candidate_sha256") != candidate_sha:
        errors.append(f"{manifest_path}: promoted screenshot {entry.get('path')} candidate_sha256 mismatch")
    if entry.get("live_capture_sha256") != live_sha:
        errors.append(f"{manifest_path}: promoted screenshot {entry.get('path')} live_capture_sha256 mismatch")
    try:
        packet = load_json(review_path)
    except Exception as exc:
        errors.append(f"{review_path}: could not read promoted screenshot review packet: {exc}")
        return errors
    if packet.get("status") != "passed":
        errors.append(f"{review_path}: promoted screenshot review packet must report passed")
    if packet.get("game") != entry.get("game_slug"):
        errors.append(f"{review_path}: promoted screenshot game must be {entry.get('game_slug')}")
    if packet.get("locale") != entry.get("locale"):
        errors.append(f"{review_path}: promoted screenshot locale must be {entry.get('locale')}")
    if int(packet.get("stage_id", -1)) != int(entry.get("stage_id", entry.get("capture_stage_id", -2))):
        errors.append(f"{review_path}: promoted screenshot stage_id must match manifest stage")
    if (int(packet.get("image_width", 0)), int(packet.get("image_height", 0))) != expected_size:
        errors.append(f"{review_path}: promoted screenshot review dimensions must be {expected_size}")
    return errors


def validate_live_capture_jobs(slug: str, screenshot_manifest: dict, approval_plan: dict, strict: bool, expected_count: int) -> list[str]:
    jobs_path = STORE_ROOT / slug / "screenshots" / "live_capture_jobs.json"
    errors: list[str] = []
    if not jobs_path.exists():
        return [f"{jobs_path}: missing live capture job manifest"]
    payload = load_json(jobs_path)
    relative_jobs_path = str(jobs_path.relative_to(ROOT))
    if payload.get("game_slug") != slug:
        errors.append(f"{jobs_path}: game_slug must be {slug}")
    if payload.get("screenshot_approval_plan_path") != str((STORE_ROOT / slug / "screenshots" / "screenshot_approval_plan.json").relative_to(ROOT)):
        errors.append(f"{jobs_path}: screenshot_approval_plan_path must point to the current approval plan")
    if approval_plan.get("live_capture_jobs_path") != relative_jobs_path:
        errors.append(f"{STORE_ROOT / slug / 'screenshots' / 'screenshot_approval_plan.json'}: live_capture_jobs_path must point to {relative_jobs_path}")
    if screenshot_manifest.get("live_capture_jobs_path") != relative_jobs_path:
        errors.append(f"{STORE_ROOT / slug / 'screenshots' / 'screenshot_manifest.json'}: live_capture_jobs_path must point to {relative_jobs_path}")
    if int(payload.get("total_jobs", -1)) != expected_count:
        errors.append(f"{jobs_path}: expected {expected_count} capture jobs, found {payload.get('total_jobs')}")
    jobs = payload.get("jobs", [])
    if not isinstance(jobs, list):
        return errors + [f"{jobs_path}: jobs must be a list"]
    if len(jobs) != expected_count:
        errors.append(f"{jobs_path}: expected {expected_count} jobs, found {len(jobs)}")

    approval_entries = {
        (
            entry.get("locale"),
            entry.get("target"),
            entry.get("index"),
            entry.get("candidate_path"),
        ): entry
        for entry in approval_plan.get("entries", [])
    }
    job_keys = set()
    job_ids: set[str] = set()
    pending_count = 0
    observed_status_counts: Counter[str] = Counter()
    final_statuses = {"captured_for_review", "approved_upload_preview", "replaced_with_live_capture"}
    for job in jobs:
        job_id = str(job.get("job_id", ""))
        job_status = str(job.get("job_status", ""))
        observed_status_counts[job_status] += 1
        if not job_id:
            errors.append(f"{jobs_path}: job missing job_id")
        elif job_id in job_ids:
            errors.append(f"{jobs_path}: duplicate job_id {job_id}")
        job_ids.add(job_id)
        key = (
            job.get("locale"),
            job.get("target"),
            job.get("index"),
            job.get("candidate_path"),
        )
        job_keys.add(key)
        if key not in approval_entries:
            errors.append(f"{jobs_path}: capture job does not match approval plan entry: {key}")
            approval_entry = {}
        else:
            approval_entry = approval_entries[key]
            if approval_entry.get("capture_job_id") != job_id:
                errors.append(f"{STORE_ROOT / slug / 'screenshots' / 'screenshot_approval_plan.json'}: {key} capture_job_id must be {job_id}")
            if approval_entry.get("capture_job_manifest_path") != relative_jobs_path:
                errors.append(f"{STORE_ROOT / slug / 'screenshots' / 'screenshot_approval_plan.json'}: {key} capture_job_manifest_path must point to {relative_jobs_path}")
            if approval_entry.get("capture_job_status") != job.get("job_status"):
                errors.append(f"{STORE_ROOT / slug / 'screenshots' / 'screenshot_approval_plan.json'}: {key} capture_job_status mismatch")
            if approval_entry.get("live_capture_output_path") != job.get("live_capture_output_path"):
                errors.append(f"{STORE_ROOT / slug / 'screenshots' / 'screenshot_approval_plan.json'}: {key} live_capture_output_path mismatch")
            if approval_entry.get("capture_review_packet_path") != job.get("review_packet_path"):
                errors.append(f"{STORE_ROOT / slug / 'screenshots' / 'screenshot_approval_plan.json'}: {key} capture_review_packet_path mismatch")
            if job.get("capture_result_status") and approval_entry.get("capture_result_status") != job.get("capture_result_status"):
                errors.append(f"{STORE_ROOT / slug / 'screenshots' / 'screenshot_approval_plan.json'}: {key} capture_result_status mismatch")
        if job_status == "pending_capture":
            pending_count += 1
        if strict and job_status not in final_statuses:
            errors.append(f"{jobs_path}: strict mode requires final capture evidence for {job.get('job_id')}")
        if job.get("target") not in SCREENSHOT_TARGETS:
            errors.append(f"{jobs_path}: {job_id} has invalid target {job.get('target')}")
        else:
            expected_size = SCREENSHOT_TARGETS[job.get("target")]
            if (job.get("target_width"), job.get("target_height")) != expected_size:
                errors.append(f"{jobs_path}: {job_id} target size must be {expected_size}")
        required = [
            "approval_status",
            "capture_locale",
            "capture_runner_command",
            "capture_stage_display_name",
            "candidate_path",
            "headless_readiness_command",
            "live_capture_output_path",
            "review_packet_path",
            "runtime_capture_contract",
            "runtime_project_path",
            "runtime_scene",
            "runtime_stage_source",
            "smoke_label",
            "smoke_report_path",
            "store_review_contract",
            "target_device_class",
        ]
        for key_name in required:
            if not job.get(key_name):
                errors.append(f"{jobs_path}: {job_id} missing {key_name}")
        if not isinstance(job.get("acceptance_criteria", []), list) or not job.get("acceptance_criteria"):
            errors.append(f"{jobs_path}: {job_id} must carry approval acceptance criteria")
        if not isinstance(job.get("review_evidence_required", []), list) or not job.get("review_evidence_required"):
            errors.append(f"{jobs_path}: {job_id} must carry review evidence requirements")
        if not isinstance(job.get("headless_readiness_command", []), list):
            errors.append(f"{jobs_path}: {job_id} headless_readiness_command must be a list")
        if not isinstance(job.get("capture_runner_command", []), list):
            errors.append(f"{jobs_path}: {job_id} capture_runner_command must be a list")
        capture_contract = job.get("runtime_capture_contract", {})
        if not isinstance(capture_contract, dict) or not capture_contract.get("godot_command"):
            errors.append(f"{jobs_path}: {job_id} runtime_capture_contract must include godot_command")
        review_contract = job.get("store_review_contract", {})
        if not isinstance(review_contract, dict) or review_contract.get("upload_preview_required") is not True:
            errors.append(f"{jobs_path}: {job_id} must require upload-preview review")
        if job_status in {"captured_for_review", "replaced_with_live_capture"}:
            errors.extend(validate_live_capture_evidence(jobs_path, job))
    if set(approval_entries.keys()) != job_keys:
        errors.append(f"{jobs_path}: capture job set must exactly match screenshot approval entries")
    expected_status_counts = dict(sorted(observed_status_counts.items()))
    counts = payload.get("job_status_counts", {})
    if counts != expected_status_counts:
        errors.append(f"{jobs_path}: job_status_counts mismatch; expected {expected_status_counts}, found {counts}")
    if int(counts.get("pending_capture", 0)) != pending_count:
        errors.append(f"{jobs_path}: pending capture count mismatch")
    expected_result_counts = dict(sorted(Counter(str(job.get("capture_result_status", "not_captured")) for job in jobs).items()))
    if payload.get("capture_result_status_counts") and payload.get("capture_result_status_counts") != expected_result_counts:
        errors.append(f"{jobs_path}: capture_result_status_counts mismatch; expected {expected_result_counts}")
    for container_name, container in [
        ("screenshot_approval_plan", approval_plan),
        ("screenshot_manifest", screenshot_manifest),
    ]:
        container_counts = container.get("capture_job_status_counts", {})
        if container_counts != expected_status_counts:
            errors.append(f"{STORE_ROOT / slug / 'screenshots' / f'{container_name}.json'}: capture job status count mismatch; expected {expected_status_counts}, found {container_counts}")
        result_counts = container.get("capture_result_status_counts")
        if result_counts and result_counts != expected_result_counts:
            errors.append(f"{STORE_ROOT / slug / 'screenshots' / f'{container_name}.json'}: capture result status count mismatch; expected {expected_result_counts}")
    return errors


def validate_live_capture_evidence(jobs_path: Path, job: dict) -> list[str]:
    errors: list[str] = []
    job_id = str(job.get("job_id", ""))
    output_path = ROOT / str(job.get("live_capture_output_path", ""))
    review_path = ROOT / str(job.get("review_packet_path", ""))
    expected_size = (int(job.get("target_width", 0)), int(job.get("target_height", 0)))
    if not output_path.exists():
        errors.append(f"{jobs_path}: {job_id} captured_for_review missing PNG evidence {output_path}")
        return errors
    if not review_path.exists():
        errors.append(f"{jobs_path}: {job_id} captured_for_review missing review packet {review_path}")
        return errors
    try:
        metadata = read_png_metadata(output_path)
        if metadata["size"] != expected_size:
            errors.append(f"{output_path}: live capture size must be {expected_size}, found {metadata['size']}")
        if metadata["mode"] != "RGB":
            errors.append(f"{output_path}: live capture mode must be RGB, found {metadata['mode']}")
    except Exception as exc:
        errors.append(f"{output_path}: could not inspect live capture PNG: {exc}")
        metadata = {}
    try:
        packet = load_json(review_path)
    except Exception as exc:
        errors.append(f"{review_path}: could not read live capture review packet: {exc}")
        return errors
    if packet.get("status") != "passed":
        errors.append(f"{review_path}: live capture review packet must report passed")
    if packet.get("game") != job.get("game_slug"):
        errors.append(f"{review_path}: game must be {job.get('game_slug')}")
    if packet.get("locale") != job.get("capture_locale", job.get("locale")):
        errors.append(f"{review_path}: locale must be {job.get('capture_locale', job.get('locale'))}")
    if int(packet.get("stage_id", -1)) != int(job.get("capture_stage_id", -2)):
        errors.append(f"{review_path}: stage_id must be {job.get('capture_stage_id')}")
    if (int(packet.get("image_width", 0)), int(packet.get("image_height", 0))) != expected_size:
        errors.append(f"{review_path}: image dimensions must be {expected_size}")
    if job.get("capture_result_status") != "passed":
        errors.append(f"{jobs_path}: {job_id} capture_result_status must be passed")
    if job.get("capture_output_verified") is not True:
        errors.append(f"{jobs_path}: {job_id} capture_output_verified must be true")
    if job.get("capture_review_packet_verified") is not True:
        errors.append(f"{jobs_path}: {job_id} capture_review_packet_verified must be true")
    if metadata:
        if (job.get("captured_width"), job.get("captured_height")) != expected_size:
            errors.append(f"{jobs_path}: {job_id} captured dimensions must be {expected_size}")
        if job.get("captured_mode") != metadata["mode"]:
            errors.append(f"{jobs_path}: {job_id} captured_mode must be {metadata['mode']}")
    return errors


def validate_listing_assets(slug: str, deep_images: bool) -> list[str]:
    path = STORE_ROOT / slug / "listing_asset_manifest.json"
    if not path.exists():
        return [f"{path}: missing listing asset manifest"]
    payload = load_json(path)
    errors: list[str] = []
    if payload.get("game_slug") != slug:
        errors.append(f"{path}: game_slug must be {slug}")
    if payload.get("license_status") != "internal_original":
        errors.append(f"{path}: listing assets must be marked internal_original")
    assets = payload.get("assets", [])
    if not isinstance(assets, list):
        return [f"{path}: assets must be a list"]

    seen_types = {}
    for entry in assets:
        asset_type = entry.get("type")
        asset_path = ROOT / entry.get("path", "")
        locale = entry.get("locale")
        if asset_type not in LISTING_ASSET_EXPECTATIONS:
            errors.append(f"{path}: unsupported listing asset type {asset_type}")
            continue
        key = (asset_type, locale)
        seen_types[key] = seen_types.get(key, 0) + 1
        if entry.get("license_status") != "internal_original":
            errors.append(f"{path}: asset {entry.get('path')} must be internal_original")
        if not asset_path.exists():
            errors.append(f"{path}: missing listing asset file {asset_path}")
            continue
        expected_size = LISTING_ASSET_EXPECTATIONS[asset_type]
        manifest_size = (entry.get("width"), entry.get("height"))
        if manifest_size != expected_size:
            errors.append(f"{path}: asset {entry.get('path')} manifest size must be {expected_size}, found {manifest_size}")
        manifest_mode = entry.get("mode")
        if manifest_mode and manifest_mode != "RGB":
            errors.append(f"{path}: asset {entry.get('path')} manifest mode must be RGB, found {manifest_mode}")
        try:
            if asset_path.stat().st_size < 20_000:
                errors.append(f"{asset_path}: file is suspiciously small for a store listing asset")
            if deep_images:
                metadata = read_png_metadata(asset_path)
                if metadata["size"] != expected_size:
                    errors.append(f"{asset_path}: expected size {expected_size}, found {metadata['size']}")
                if metadata["mode"] != "RGB":
                    errors.append(f"{asset_path}: expected RGB image, found {metadata['mode']}")
        except Exception as exc:
            errors.append(f"{asset_path}: could not inspect listing asset: {exc}")

    required_keys = {
        ("app_store_icon", None),
        ("google_play_icon", None),
        ("google_play_feature_graphic", "en"),
        ("google_play_feature_graphic", "tr"),
    }
    missing = sorted(required_keys - set(seen_types.keys()))
    if missing:
        errors.append(f"{path}: missing required listing assets {missing}")
    duplicates = sorted(key for key, count in seen_types.items() if count > 1)
    if duplicates:
        errors.append(f"{path}: duplicate listing asset entries {duplicates}")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Umuty store metadata, privacy declarations, and age-rating notes.")
    parser.add_argument("--strict", action="store_true", help="Fail on TODO public URLs and documented release blockers.")
    parser.add_argument("--deep-images", action="store_true", help="Read PNG headers to verify actual dimensions and RGB mode.")
    args = parser.parse_args()

    errors: list[str] = []
    for required in [
        STORE_ROOT / "README.md",
        STORE_ROOT / "privacy-policy.en.md",
        STORE_ROOT / "privacy-policy.tr.md",
        STORE_ROOT / "fonts/NotoSans-Regular.ttf",
        STORE_ROOT / "fonts/NotoSans-Bold.ttf",
        STORE_ROOT / "fonts/OFL.txt",
    ]:
        if not required.exists():
            errors.append(f"{required}: missing required store document")
    for slug in GAME_SLUGS:
        errors.extend(validate_listing(slug, "en", args.strict))
        errors.extend(validate_listing(slug, "tr", args.strict))
        errors.extend(validate_privacy(slug, args.strict))
        errors.extend(validate_age(slug, args.strict))
        errors.extend(validate_screenshots(slug, args.strict, args.deep_images))
        errors.extend(validate_listing_assets(slug, args.deep_images))

    if errors:
        print("Store metadata validation failed:")
        for error in errors:
            print(f"- {error}")
        return 1
    mode = "strict" if args.strict else "structural"
    print(f"Store metadata validation passed in {mode} mode for all four games.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
