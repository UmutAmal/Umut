#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import time
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


@dataclass(frozen=True)
class AndroidGame:
    slug: str
    display_name: str
    package_id: str
    apk_name: str


GAMES = [
    AndroidGame("meme-dash-arena", "Meme Dash Arena", "com.umuty.memedasharena", "meme-dash-arena-debug.apk"),
    AndroidGame("merge-shitpost-market", "Merge Meme Market", "com.umuty.mergememarket", "merge-shitpost-market-debug.apk"),
    AndroidGame("parkur-fail-simulator", "Parkour Fail Simulator", "com.umuty.parkourfailsimulator", "parkur-fail-simulator-debug.apk"),
    AndroidGame("chaos-street-arena", "Chaos Street Arena", "com.umuty.chaosstreetarena", "chaos-street-arena-debug.apk"),
]


def run(command: list[str], timeout: int = 120) -> dict:
    started_at = time.time()
    try:
        completed = subprocess.run(
            command,
            cwd=ROOT,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout,
            check=False,
        )
        return {
            "command": " ".join(command),
            "returncode": completed.returncode,
            "duration_seconds": round(time.time() - started_at, 3),
            "output": completed.stdout.strip(),
        }
    except subprocess.TimeoutExpired as exc:
        output = exc.stdout if isinstance(exc.stdout, str) else ""
        return {
            "command": " ".join(command),
            "returncode": None,
            "duration_seconds": round(time.time() - started_at, 3),
            "output": output.strip(),
            "failure": f"timed out after {timeout}s",
        }


def adb(serial: str, *args: str, timeout: int = 120) -> dict:
    return run(["adb", "-s", serial, *args], timeout=timeout)


def adb_bytes(serial: str, *args: str, timeout: int = 120) -> dict:
    started_at = time.time()
    try:
        completed = subprocess.run(
            ["adb", "-s", serial, *args],
            cwd=ROOT,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=timeout,
            check=False,
        )
        return {
            "returncode": completed.returncode,
            "duration_seconds": round(time.time() - started_at, 3),
            "stdout": completed.stdout,
            "stderr": completed.stderr.decode("utf-8", errors="replace").strip(),
        }
    except subprocess.TimeoutExpired as exc:
        return {
            "returncode": None,
            "duration_seconds": round(time.time() - started_at, 3),
            "stdout": exc.stdout or b"",
            "stderr": (exc.stderr or b"").decode("utf-8", errors="replace").strip(),
            "failure": f"timed out after {timeout}s",
        }


def list_adb_devices() -> list[str]:
    result = run(["adb", "devices"], timeout=30)
    devices: list[str] = []
    for line in result["output"].splitlines()[1:]:
        parts = line.split()
        if len(parts) >= 2 and parts[1] == "device":
            devices.append(parts[0])
    return devices


def wait_for_boot(serial: str, timeout: int) -> None:
    adb(serial, "wait-for-device", timeout=timeout)
    deadline = time.time() + timeout
    while time.time() < deadline:
        if adb(serial, "shell", "getprop", "sys.boot_completed", timeout=15)["output"].strip() == "1":
            adb(serial, "shell", "wm", "dismiss-keyguard", timeout=15)
            adb(serial, "shell", "input", "keyevent", "82", timeout=15)
            return
        time.sleep(3)
    raise TimeoutError(f"Android device {serial} did not finish booting within {timeout}s")


def parse_total_pss_kb(meminfo: str) -> int | None:
    for line in meminfo.splitlines():
        match = re.match(r"^\s*TOTAL\s+(\d+)", line)
        if match:
            return int(match.group(1))
    match = re.search(r"TOTAL PSS:\s*(\d+)", meminfo)
    return int(match.group(1)) if match else None


def parse_gfxinfo(gfxinfo: str) -> dict:
    metrics: dict = {}
    total = re.search(r"Total frames rendered:\s*(\d+)", gfxinfo)
    janky = re.search(r"Janky frames:\s*(\d+)\s*\(([\d.]+)%\)", gfxinfo)
    p50 = re.search(r"50th percentile:\s*(\d+)ms", gfxinfo)
    p95 = re.search(r"95th percentile:\s*(\d+)ms", gfxinfo)
    p99 = re.search(r"99th percentile:\s*(\d+)ms", gfxinfo)
    if total:
        metrics["total_frames"] = int(total.group(1))
    if janky:
        metrics["janky_frames"] = int(janky.group(1))
        metrics["janky_percent"] = float(janky.group(2))
    if p50:
        metrics["frame_p50_ms"] = int(p50.group(1))
    if p95:
        metrics["frame_p95_ms"] = int(p95.group(1))
    if p99:
        metrics["frame_p99_ms"] = int(p99.group(1))
    return metrics


def smoke_game(serial: str, game: AndroidGame, apk_dir: Path, output_dir: Path, sample_seconds: float, max_pss_mb: int) -> dict:
    started_at = time.time()
    game_dir = output_dir / game.slug
    game_dir.mkdir(parents=True, exist_ok=True)
    apk_path = apk_dir / game.apk_name
    result: dict = {
        "slug": game.slug,
        "display_name": game.display_name,
        "package_id": game.package_id,
        "apk": str(apk_path),
        "status": "failed",
        "warnings": [],
    }
    if not apk_path.exists():
        result["failure"] = f"Missing APK: {apk_path}"
        return result

    adb(serial, "logcat", "-c", timeout=30)
    adb(serial, "uninstall", game.package_id, timeout=60)
    install = adb(serial, "install", "-r", "-d", str(apk_path), timeout=240)
    if install["returncode"] != 0:
        result["failure"] = "adb install failed"
        result["install_output_tail"] = install["output"].splitlines()[-20:]
        return result

    try:
        launch = adb(serial, "shell", "monkey", "-p", game.package_id, "-c", "android.intent.category.LAUNCHER", "1", timeout=30)
        result["launch_output_tail"] = launch["output"].splitlines()[-20:]
        time.sleep(sample_seconds)
        pid = adb(serial, "shell", "pidof", "-s", game.package_id, timeout=30)["output"].strip()
        result["pid"] = pid
        if not pid:
            result["failure"] = "App process was not running after launch"
            return result

        screenshot_path = game_dir / "performance_sample.png"
        screencap = adb_bytes(serial, "exec-out", "screencap", "-p", timeout=30)
        screenshot_path.write_bytes(screencap["stdout"])
        result["screenshot"] = str(screenshot_path)
        result["screenshot_size_bytes"] = screenshot_path.stat().st_size

        meminfo = adb(serial, "shell", "dumpsys", "meminfo", game.package_id, timeout=30)["output"]
        meminfo_path = game_dir / "meminfo.txt"
        meminfo_path.write_text(meminfo, encoding="utf-8")
        result["meminfo"] = str(meminfo_path)
        total_pss_kb = parse_total_pss_kb(meminfo)
        result["total_pss_kb"] = total_pss_kb
        if total_pss_kb is None:
            result["warnings"].append("Could not parse TOTAL PSS from meminfo")
        elif total_pss_kb > max_pss_mb * 1024:
            result["warnings"].append(f"TOTAL PSS {round(total_pss_kb / 1024, 1)} MB exceeds soft limit {max_pss_mb} MB")

        gfxinfo = adb(serial, "shell", "dumpsys", "gfxinfo", game.package_id, timeout=30)["output"]
        gfxinfo_path = game_dir / "gfxinfo.txt"
        gfxinfo_path.write_text(gfxinfo, encoding="utf-8")
        result["gfxinfo"] = str(gfxinfo_path)
        result["gfxinfo_metrics"] = parse_gfxinfo(gfxinfo)
        total_frames = result["gfxinfo_metrics"].get("total_frames")
        if isinstance(total_frames, int) and total_frames < 30:
            result["warnings"].append(
                f"Only {total_frames} rendered frames captured; use a longer gameplay Perfetto/gfxinfo pass for jank decisions"
            )

        framestats = adb(serial, "shell", "dumpsys", "gfxinfo", game.package_id, "framestats", timeout=30)["output"]
        framestats_path = game_dir / "gfxinfo-framestats.txt"
        framestats_path.write_text(framestats, encoding="utf-8")
        result["framestats"] = str(framestats_path)

        crash = adb(serial, "logcat", "-d", "-b", "crash", timeout=30)["output"]
        crash_path = game_dir / "crash.log"
        crash_path.write_text(crash, encoding="utf-8")
        result["crash_log"] = str(crash_path)
        if game.package_id in crash or "FATAL EXCEPTION" in crash:
            result["failure"] = "Crash log contains app package or fatal exception"
        elif screenshot_path.stat().st_size <= 0:
            result["failure"] = "Screenshot capture was empty"
        else:
            result["status"] = "passed"
    finally:
        adb(serial, "shell", "am", "force-stop", game.package_id, timeout=30)
        adb(serial, "uninstall", game.package_id, timeout=60)
    result["duration_seconds"] = round(time.time() - started_at, 3)
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description="Collect quick Android launch performance evidence for all Umuty APKs.")
    parser.add_argument("--apk-dir", default="/tmp/umuty_mobile_export_smoke_stable_gradle/android", help="Directory containing debug APKs.")
    parser.add_argument("--output-dir", default="/tmp/umuty_android_performance_smoke", help="Directory for performance artifacts.")
    parser.add_argument("--serial", default=None, help="ADB serial. Defaults to the first connected device.")
    parser.add_argument("--boot-timeout", type=int, default=240, help="Seconds to wait for Android boot.")
    parser.add_argument("--sample-seconds", type=float, default=8.0, help="Seconds to wait after launch before collecting metrics.")
    parser.add_argument("--max-pss-mb", type=int, default=700, help="Soft warning threshold for TOTAL PSS.")
    args = parser.parse_args()

    output_dir = Path(args.output_dir).expanduser().resolve()
    output_dir.mkdir(parents=True, exist_ok=True)
    apk_dir = Path(args.apk_dir).expanduser().resolve()
    devices = list_adb_devices()
    serial = args.serial or (devices[0] if devices else "")
    if not serial:
        report = {
            "schema_version": 1,
            "runner": "scripts/run_android_performance_smoke.py",
            "status": "failed",
            "failure": "No connected Android device/emulator found.",
            "output_dir": str(output_dir),
        }
        report_path = output_dir / "android_performance_smoke_summary.json"
        report_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")
        print(f"No connected Android device/emulator found. Summary: {report_path}")
        return 1

    wait_for_boot(serial, args.boot_timeout)
    results = [smoke_game(serial, game, apk_dir, output_dir, args.sample_seconds, args.max_pss_mb) for game in GAMES]
    report = {
        "schema_version": 1,
        "runner": "scripts/run_android_performance_smoke.py",
        "serial": serial,
        "apk_dir": str(apk_dir),
        "output_dir": str(output_dir),
        "sample_seconds": args.sample_seconds,
        "max_pss_mb": args.max_pss_mb,
        "passed": sum(1 for result in results if result["status"] == "passed"),
        "failed": sum(1 for result in results if result["status"] != "passed"),
        "warning_count": sum(len(result.get("warnings", [])) for result in results),
        "results": results,
    }
    report_path = output_dir / "android_performance_smoke_summary.json"
    report_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")
    for result in results:
        pss = result.get("total_pss_kb")
        pss_text = f", pss={round(pss / 1024, 1)}MB" if isinstance(pss, int) else ""
        print(f"{result['slug']}: {result['status']} ({result.get('duration_seconds', 0)}s{pss_text})")
        for warning in result.get("warnings", []):
            print(f"  warning: {warning}")
        if result["status"] != "passed":
            print(f"  failure: {result.get('failure')}")
    print(f"Android performance smoke summary: {report_path}")
    return 0 if report["failed"] == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
