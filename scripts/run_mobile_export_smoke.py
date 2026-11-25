#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import time
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


@dataclass(frozen=True)
class GameProject:
    slug: str
    android_preset: str = "Android Debug"
    # 2026-11-25: preset adı "iOS Debug Project" idi; hiçbir oyunda böyle bir
    # preset yok (gerçek ad: "iOS"). Araç var olmayan bir preset arıyordu.
    ios_preset: str = "iOS"

    @property
    def godot_root(self) -> Path:
        return ROOT / "games" / self.slug


GAMES = [
    GameProject("aurora-2048"),
    GameProject("bibo-bash"),
    GameProject("bibo-dash"),
    GameProject("bibo-market"),
    GameProject("bibo-tumble"),
    GameProject("card-royale"),
    GameProject("ilmek"),
    GameProject("night-hunt"),
    GameProject("okey-classic"),
    GameProject("payanda"),
    GameProject("sudoku-mozaik"),
]


def run_command(name: str, command: list[str], timeout_seconds: int) -> dict:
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
            "output_tail": completed.stdout.strip().splitlines()[-80:],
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
            "output_tail": output.strip().splitlines()[-80:],
        }


def check_export_artifact(path: Path) -> dict:
    if not path.exists():
        return {"exists": False, "size_bytes": 0, "valid": False}
    if path.is_dir():
        file_count = sum(1 for child in path.rglob("*") if child.is_file())
        return {"exists": True, "kind": "directory", "file_count": file_count, "valid": file_count > 0}
    size = path.stat().st_size
    return {"exists": True, "kind": "file", "size_bytes": size, "valid": size > 0}


def export_game(godot_bin: str, game: GameProject, platform: str, output_dir: Path, timeout_seconds: int) -> dict:
    if platform == "android":
        output_path = output_dir / "android" / f"{game.slug}-debug.apk"
        preset = game.android_preset
    elif platform == "ios":
        output_path = output_dir / "ios" / f"{game.slug}-ios"
        preset = game.ios_preset
    else:
        raise ValueError(f"Unsupported export platform: {platform}")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    if platform == "android":
        clean_android_gradle_state(game)
    command = [
        godot_bin,
        "--headless",
        "--path",
        str(game.godot_root),
        "--export-debug",
        preset,
        str(output_path),
    ]
    result = run_command(f"{platform}_{game.slug}", command, timeout_seconds)
    artifact = check_export_artifact(output_path)
    result["artifact"] = str(output_path)
    result["artifact_check"] = artifact
    if result["status"] == "passed" and not artifact["valid"]:
        result["status"] = "failed"
        result["failure"] = "Godot returned success but no export artifact was produced."
    return result


def clean_android_gradle_state(game: GameProject) -> None:
    build_root = game.godot_root / "android" / "build"
    for relative_path in [".gradle", ".kotlin", "build", "assetPackInstallTime/build"]:
        target = build_root / relative_path
        if target.exists():
            shutil.rmtree(target)


def main() -> int:
    parser = argparse.ArgumentParser(description="Run real Android/iOS export smoke tests for all Umuty Godot games.")
    parser.add_argument("--godot-bin", default=os.environ.get("GODOT_BIN", "godot"), help="Godot executable.")
    parser.add_argument("--output-dir", default="/tmp/umuty_mobile_export_smoke", help="Directory for APK/iOS project outputs and JSON.")
    parser.add_argument(
        "--platform",
        action="append",
        choices=["android", "ios"],
        help="Platform to export. Repeat for multiple platforms. Defaults to android and ios.",
    )
    parser.add_argument("--android-timeout", type=int, default=900, help="Timeout per Android export.")
    parser.add_argument("--ios-timeout", type=int, default=420, help="Timeout per iOS export.")
    parser.add_argument("--skip-template-install", action="store_true", help="Do not run Android template setup first.")
    args = parser.parse_args()

    platforms = args.platform or ["android", "ios"]
    output_dir = Path(args.output_dir).expanduser().resolve()
    output_dir.mkdir(parents=True, exist_ok=True)

    steps: list[dict] = []
    steps.append(run_command("mobile_export_config", ["python3", "scripts/validate_mobile_exports.py"], 120))
    if "android" in platforms and not args.skip_template_install:
        steps.append(
            run_command(
                "android_template_setup",
                ["python3", "scripts/ensure_android_build_templates.py", "--godot-bin", args.godot_bin],
                900,
            )
        )

    if any(step["status"] != "passed" for step in steps):
        report = {
            "schema_version": 1,
            "runner": "scripts/run_mobile_export_smoke.py",
            "platforms": platforms,
            "output_dir": str(output_dir),
            "passed": sum(1 for step in steps if step["status"] == "passed"),
            "failed": sum(1 for step in steps if step["status"] != "passed"),
            "steps": steps,
        }
        report_path = output_dir / "mobile_export_smoke_summary.json"
        report_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")
        print(f"Mobile export smoke summary: {report_path}")
        return 1

    for platform in platforms:
        timeout = args.android_timeout if platform == "android" else args.ios_timeout
        for game in GAMES:
            steps.append(export_game(args.godot_bin, game, platform, output_dir, timeout))

    report = {
        "schema_version": 1,
        "runner": "scripts/run_mobile_export_smoke.py",
        "platforms": platforms,
        "output_dir": str(output_dir),
        "passed": sum(1 for step in steps if step["status"] == "passed"),
        "failed": sum(1 for step in steps if step["status"] != "passed"),
        "steps": steps,
    }
    report_path = output_dir / "mobile_export_smoke_summary.json"
    report_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")

    for step in steps:
        print(f"{step['name']}: {step['status']} ({step['duration_seconds']}s)")
        if step.get("artifact_check"):
            print(f"  artifact: {step['artifact']} -> {step['artifact_check']}")
    print(f"Mobile export smoke summary: {report_path}")
    return 0 if report["failed"] == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
