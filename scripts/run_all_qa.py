#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def run_step(name: str, command: list[str], timeout_seconds: int) -> dict:
    started_at = time.time()
    try:
        completed = subprocess.run(
            command,
            cwd=ROOT,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout_seconds,
            check=False,
        )
        return {
            "name": name,
            "command": " ".join(command),
            "status": "passed" if completed.returncode == 0 else "failed",
            "returncode": completed.returncode,
            "duration_seconds": round(time.time() - started_at, 3),
            "output_tail": completed.stdout.strip().splitlines()[-24:],
        }
    except subprocess.TimeoutExpired as exc:
        output = exc.stdout if isinstance(exc.stdout, str) else ""
        return {
            "name": name,
            "command": " ".join(command),
            "status": "failed",
            "returncode": None,
            "duration_seconds": round(time.time() - started_at, 3),
            "failure": f"timed out after {timeout_seconds}s",
            "output_tail": output.strip().splitlines()[-24:],
        }


def main() -> int:
    parser = argparse.ArgumentParser(description="Run the full local Umuty QA gate.")
    parser.add_argument("--output-dir", default="/tmp/umuty_full_qa", help="Directory for all QA JSON reports.")
    parser.add_argument("--scene-timeout", type=int, default=120, help="Per-game scene smoke timeout.")
    parser.add_argument("--gameplay-timeout", type=int, default=120, help="Per-game gameplay smoke timeout.")
    parser.add_argument("--label", default="full_qa", help="Label forwarded to gameplay smoke reports.")
    parser.add_argument(
        "--games",
        nargs="+",
        help="Optional game slug filter passed to scene and gameplay smoke. Accepts space-separated or comma-separated slugs.",
    )
    parser.add_argument("--skip-tooling", action="store_true", help="Skip local asset tooling check.")
    parser.add_argument(
        "--legacy-validators",
        action="store_true",
        help="Also run the retired four-game validators (reference only; they do not describe today's product).",
    )
    parser.add_argument("--with-android-launch", action="store_true", help="Also run Appium Android launch smoke. Requires a booted emulator/device.")
    parser.add_argument("--with-android-performance", action="store_true", help="Also collect Android launch meminfo/gfxinfo smoke. Requires a booted emulator/device.")
    parser.add_argument("--with-ios-xcode-build", action="store_true", help="Also run exported iOS Xcode project build smoke.")
    parser.add_argument("--allow-ios-blocked", action="store_true", help="Let the iOS Xcode build smoke return success for classified external blockers.")
    parser.add_argument(
        "--android-apk-dir",
        default="/tmp/umuty_mobile_export_smoke_stable_gradle/android",
        help="APK directory used by Android launch/performance gates.",
    )
    parser.add_argument(
        "--ios-project-dir",
        default="/tmp/umuty_mobile_export_smoke_stable_gradle/ios",
        help="Godot-exported iOS Xcode project directory used by iOS build smoke.",
    )
    args = parser.parse_args()

    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    scene_report = output_dir / "scene_smoke.json"
    gameplay_report = output_dir / "gameplay_smoke_summary.json"
    android_launch_dir = output_dir / "appium_android_launch_smoke"
    android_performance_dir = output_dir / "android_performance_smoke"
    ios_xcode_build_dir = output_dir / "ios_xcode_build_smoke"
    full_report = output_dir / "full_qa_summary.json"

    steps: list[dict] = []
    # 2026-11-25: burada üç ÖLÜ doğrulayıcı koşuyordu (validate_repo,
    # validate_mobile_exports, validate_store_metadata). Üçü de emekli dört
    # oyunu denetliyordu ve ilk adım `FileNotFoundError` ile çöküyordu; yani
    # "tam yerel QA" komutu hiçbir zaman sonuca varamıyordu. Yerlerine bugünkü
    # ürünü gören iki canlı kapı kondu; ölüler `--legacy-validators` ile
    # yalnız bilgi amaçlı koşturulabilir.
    steps.append(run_step("static_gates", ["python3", "tools/qa/batarya.py"], 600))
    steps.append(run_step("release_gate", ["python3", "tools/qa/release_gate.py"], 900))
    if not args.skip_tooling:
        steps.append(run_step("asset_tooling", ["python3", "scripts/check_asset_tooling.py"], 120))
    if args.legacy_validators:
        steps.append(run_step("legacy_repo_validator", ["python3", "scripts/validate_repo.py"], 120))
        steps.append(run_step("legacy_mobile_export_config", ["python3", "scripts/validate_mobile_exports.py"], 120))
        steps.append(run_step("legacy_store_metadata", ["python3", "scripts/validate_store_metadata.py"], 120))
    steps.append(
        run_step(
            "scene_smoke",
            [
                "python3",
                "scripts/run_godot_scene_smoke.py",
                "--output",
                str(scene_report),
                "--timeout",
                str(args.scene_timeout),
            ]
            + (["--games"] + args.games if args.games else []),
            args.scene_timeout * 5,
        )
    )
    steps.append(
        run_step(
            "gameplay_smoke",
            [
                "python3",
                "scripts/run_gameplay_smoke.py",
                "--output",
                str(gameplay_report),
                "--timeout",
                str(args.gameplay_timeout),
                "--label",
                args.label,
            ]
            + (["--games"] + args.games if args.games else []),
            args.gameplay_timeout * 5,
        )
    )
    if args.with_android_launch:
        steps.append(
            run_step(
                "appium_android_launch_smoke",
                [
                    "python3",
                    "scripts/run_appium_android_launch_smoke.py",
                    "--apk-dir",
                    args.android_apk_dir,
                    "--output-dir",
                    str(android_launch_dir),
                ],
                900,
            )
        )
    if args.with_android_performance:
        steps.append(
            run_step(
                "android_performance_smoke",
                [
                    "python3",
                    "scripts/run_android_performance_smoke.py",
                    "--apk-dir",
                    args.android_apk_dir,
                    "--output-dir",
                    str(android_performance_dir),
                ],
                900,
            )
        )
    if args.with_ios_xcode_build:
        ios_command = [
            "python3",
            "scripts/run_ios_xcode_build_smoke.py",
            "--ios-project-dir",
            args.ios_project_dir,
            "--output-dir",
            str(ios_xcode_build_dir),
        ]
        if args.allow_ios_blocked:
            ios_command.append("--allow-blocked")
        steps.append(run_step("ios_xcode_build_smoke", ios_command, 1200))

    report = {
        "schema_version": 1,
        "runner": "scripts/run_all_qa.py",
        "output_dir": str(output_dir),
        "games_filter": args.games or [],
        "passed": sum(1 for step in steps if step["status"] == "passed"),
        "failed": sum(1 for step in steps if step["status"] != "passed"),
        "steps": steps,
        "reports": {
            "scene_smoke": str(scene_report),
            "gameplay_smoke": str(gameplay_report),
            "appium_android_launch_smoke": str(android_launch_dir / "appium_android_launch_smoke_summary.json"),
            "android_performance_smoke": str(android_performance_dir / "android_performance_smoke_summary.json"),
            "ios_xcode_build_smoke": str(ios_xcode_build_dir / "ios_xcode_build_smoke_summary.json"),
        },
    }
    full_report.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")

    for step in steps:
        print(f"{step['name']}: {step['status']} ({step['duration_seconds']}s)")
    print(f"Full QA summary: {full_report}")
    return 0 if report["failed"] == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
