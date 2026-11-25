#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import time
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


@dataclass(frozen=True)
class IOSGame:
    slug: str
    scheme: str

    @property
    def project_name(self) -> str:
        return f"{self.slug}-ios.xcodeproj"


GAMES = [
    IOSGame("meme-dash-arena", "meme-dash-arena-ios"),
    IOSGame("merge-shitpost-market", "merge-shitpost-market-ios"),
    IOSGame("parkur-fail-simulator", "parkur-fail-simulator-ios"),
    IOSGame("chaos-street-arena", "chaos-street-arena-ios"),
]


def run_command(command: list[str], timeout_seconds: int, cwd: Path = ROOT) -> dict:
    started_at = time.time()
    try:
        completed = subprocess.run(
            command,
            cwd=cwd,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout_seconds,
            check=False,
        )
        return {
            "command": " ".join(command),
            "returncode": completed.returncode,
            "duration_seconds": round(time.time() - started_at, 3),
            "output_tail": completed.stdout.strip().splitlines()[-80:],
        }
    except subprocess.TimeoutExpired as exc:
        output = exc.stdout if isinstance(exc.stdout, str) else ""
        return {
            "command": " ".join(command),
            "returncode": None,
            "duration_seconds": round(time.time() - started_at, 3),
            "failure": f"timed out after {timeout_seconds}s",
            "output_tail": output.strip().splitlines()[-80:],
        }


def command_text(result: dict) -> str:
    return "\n".join(result.get("output_tail", []))


def classify_xcode_result(result: dict) -> tuple[str, list[str]]:
    if result.get("returncode") == 0:
        return "passed", []

    output = command_text(result)
    blockers: list[str] = []
    if "Unable to find a destination matching the provided destination specifier" in output:
        blockers.append("xcode_destination_unavailable")
    if "is not installed. Please download and install the platform" in output:
        blockers.append("xcode_platform_runtime_missing")
    if "requires a development team" in output or "No signing certificate" in output:
        blockers.append("apple_signing_missing")
    if "iOS Simulator" in output and "Ineligible destinations" in output:
        blockers.append("ios_simulator_destination_not_eligible")
    if "required architecture 'arm64'" in output and "found architecture 'x86_64'" in output:
        blockers.append("ios_simulator_architecture_mismatch")
    if "Undefined symbols for architecture arm64" in output and "iPhoneSimulator" in output:
        blockers.append("ios_simulator_link_failure")

    if blockers:
        return "blocked", blockers
    return "failed", ["unclassified_xcode_failure"]


def disk_snapshot(path: Path) -> dict:
    usage = shutil.disk_usage(path)
    return {
        "path": str(path),
        "total_gib": round(usage.total / (1024**3), 2),
        "used_gib": round(usage.used / (1024**3), 2),
        "free_gib": round(usage.free / (1024**3), 2),
    }


def environment_snapshot() -> dict:
    return {
        "xcode_version": run_command(["xcodebuild", "-version"], 30),
        "selected_developer_dir": run_command(["xcode-select", "-p"], 30),
        "sdks": run_command(["xcodebuild", "-showsdks"], 60),
        "available_simulators": run_command(["xcrun", "simctl", "list", "devices", "available"], 60),
        "simulator_runtimes": run_command(["xcrun", "simctl", "runtime", "list"], 60),
        "disk_root": disk_snapshot(Path("/")),
        "disk_workspace": disk_snapshot(ROOT),
        "godot_ios_simulator_note": {
            "source": "https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html",
            "summary": "Godot stable documentation currently notes that exporting for the iOS simulator is not supported; Apple Silicon Macs can run exported iOS projects natively instead.",
        },
    }


def list_scheme(project_path: Path, timeout_seconds: int) -> dict:
    result = run_command(["xcodebuild", "-list", "-project", str(project_path)], timeout_seconds)
    result["status"] = "passed" if result.get("returncode") == 0 else "failed"
    return result


def build_game(game: IOSGame, ios_project_dir: Path, output_dir: Path, destination: str, timeout_seconds: int) -> dict:
    project_path = ios_project_dir / game.project_name
    result: dict = {
        "game_slug": game.slug,
        "scheme": game.scheme,
        "project_path": str(project_path),
        "destination": destination,
    }
    if not project_path.exists():
        result.update(
            {
                "status": "blocked",
                "blockers": ["missing_exported_xcode_project"],
                "message": "Run scripts/run_mobile_export_smoke.py --platform ios before this smoke.",
            }
        )
        return result

    scheme_result = list_scheme(project_path, 60)
    result["scheme_list"] = scheme_result
    if scheme_result["status"] != "passed":
        result.update({"status": "failed", "blockers": ["xcode_scheme_list_failed"]})
        return result

    derived_data = output_dir / "derived_data" / game.slug
    build_result = run_command(
        [
            "xcodebuild",
            "-project",
            str(project_path),
            "-scheme",
            game.scheme,
            "-configuration",
            "Debug",
            "-destination",
            destination,
            "-derivedDataPath",
            str(derived_data),
            "CODE_SIGNING_ALLOWED=NO",
            "CODE_SIGNING_REQUIRED=NO",
            "CODE_SIGN_IDENTITY=",
            "build",
        ],
        timeout_seconds,
    )
    status, blockers = classify_xcode_result(build_result)
    result.update(
        {
            "status": status,
            "blockers": blockers,
            "build": build_result,
            "derived_data": str(derived_data),
        }
    )
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description="Build exported Umuty iOS Xcode projects or produce a clear blocker report.")
    parser.add_argument(
        "--ios-project-dir",
        default="/tmp/umuty_mobile_export_smoke_stable_gradle/ios",
        help="Directory containing Godot-exported .xcodeproj folders.",
    )
    parser.add_argument("--output-dir", default="/tmp/umuty_ios_xcode_build_smoke", help="Directory for JSON report and derived data.")
    parser.add_argument("--destination", default="generic/platform=iOS", help="xcodebuild destination specifier.")
    parser.add_argument("--timeout", type=int, default=240, help="Per-game xcodebuild timeout in seconds.")
    parser.add_argument("--allow-blocked", action="store_true", help="Return success when all non-passing entries are classified blockers.")
    args = parser.parse_args()

    ios_project_dir = Path(args.ios_project_dir).expanduser().resolve()
    output_dir = Path(args.output_dir).expanduser().resolve()
    output_dir.mkdir(parents=True, exist_ok=True)

    games = [build_game(game, ios_project_dir, output_dir, args.destination, args.timeout) for game in GAMES]
    passed = sum(1 for game in games if game["status"] == "passed")
    blocked = sum(1 for game in games if game["status"] == "blocked")
    failed = sum(1 for game in games if game["status"] == "failed")
    report = {
        "schema_version": 1,
        "runner": "scripts/run_ios_xcode_build_smoke.py",
        "ios_project_dir": str(ios_project_dir),
        "output_dir": str(output_dir),
        "destination": args.destination,
        "passed": passed,
        "blocked": blocked,
        "failed": failed,
        "environment": environment_snapshot(),
        "games": games,
    }
    report_path = output_dir / "ios_xcode_build_smoke_summary.json"
    report_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")

    for game in games:
        blockers = ",".join(game.get("blockers", [])) or "-"
        print(f"{game['game_slug']}: {game['status']} blockers={blockers}")
    print(f"iOS Xcode build smoke summary: {report_path}")

    if failed:
        return 1
    if blocked and not args.allow_blocked:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
