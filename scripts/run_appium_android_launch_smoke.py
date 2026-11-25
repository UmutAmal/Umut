#!/usr/bin/env python3
from __future__ import annotations

import argparse
import base64
import json
import os
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request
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
        booted = adb(serial, "shell", "getprop", "sys.boot_completed", timeout=15)["output"].strip()
        if booted == "1":
            adb(serial, "shell", "wm", "dismiss-keyguard", timeout=15)
            adb(serial, "shell", "input", "keyevent", "82", timeout=15)
            return
        time.sleep(3)
    raise TimeoutError(f"Android device {serial} did not finish booting within {timeout}s")


def appium_request(port: int, method: str, path: str, payload: dict | None = None, timeout: int = 30) -> dict:
    data = None
    headers = {"Content-Type": "application/json"}
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")
    request = urllib.request.Request(
        f"http://127.0.0.1:{port}{path}",
        data=data,
        headers=headers,
        method=method,
    )
    with urllib.request.urlopen(request, timeout=timeout) as response:
        body = response.read().decode("utf-8")
    return json.loads(body) if body else {}


def appium_status(port: int) -> bool:
    try:
        appium_request(port, "GET", "/status", timeout=3)
        return True
    except Exception:
        return False


def start_appium(port: int, output_dir: Path) -> subprocess.Popen | None:
    if appium_status(port):
        return None
    appium_bin = shutil.which("appium")
    if not appium_bin:
        raise FileNotFoundError("Appium executable not found on PATH")
    log_path = output_dir / "appium-server.log"
    log_file = log_path.open("w", encoding="utf-8")
    process = subprocess.Popen(
        [appium_bin, "--address", "127.0.0.1", "--port", str(port), "--base-path", "/", "--log-level", "info"],
        cwd=ROOT,
        stdout=log_file,
        stderr=subprocess.STDOUT,
        text=True,
    )
    deadline = time.time() + 45
    while time.time() < deadline:
        if appium_status(port):
            return process
        if process.poll() is not None:
            raise RuntimeError(f"Appium server exited early with code {process.returncode}; see {log_path}")
        time.sleep(1)
    process.terminate()
    raise TimeoutError(f"Appium server did not become ready on port {port}; see {log_path}")


def resolve_launch_activity(serial: str, package_id: str) -> str:
    result = adb(serial, "shell", "cmd", "package", "resolve-activity", "--brief", package_id, timeout=30)
    lines = [line.strip() for line in result["output"].splitlines() if line.strip()]
    for line in reversed(lines):
        if "/" in line and "No activity found" not in line:
            return line.split("/", 1)[1]
    return "com.godot.game.GodotAppLauncher"


def create_session(port: int, serial: str, game: AndroidGame, app_activity: str) -> str:
    payload = {
        "capabilities": {
            "alwaysMatch": {
                "platformName": "Android",
                "appium:automationName": "UiAutomator2",
                "appium:udid": serial,
                "appium:appPackage": game.package_id,
                "appium:appActivity": app_activity,
                "appium:autoGrantPermissions": True,
                "appium:noReset": False,
                "appium:newCommandTimeout": 60,
            }
        }
    }
    response = appium_request(port, "POST", "/session", payload=payload, timeout=90)
    value = response.get("value", {})
    session_id = response.get("sessionId") or value.get("sessionId")
    if not session_id:
        raise RuntimeError(f"Appium did not return a session id: {response}")
    return session_id


def delete_session(port: int, session_id: str) -> None:
    try:
        appium_request(port, "DELETE", f"/session/{session_id}", timeout=30)
    except Exception:
        pass


def save_appium_screenshot(port: int, session_id: str, target: Path) -> None:
    response = appium_request(port, "GET", f"/session/{session_id}/screenshot", timeout=60)
    encoded = response.get("value")
    if not encoded:
        raise RuntimeError("Appium screenshot response did not contain image data")
    target.write_bytes(base64.b64decode(encoded))


def smoke_game(port: int, serial: str, game: AndroidGame, apk_dir: Path, output_dir: Path, launch_wait: float) -> dict:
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
        "steps": [],
    }
    if not apk_path.exists():
        result["failure"] = f"Missing APK: {apk_path}"
        return result

    adb(serial, "logcat", "-c", timeout=30)
    adb(serial, "uninstall", game.package_id, timeout=60)
    install = adb(serial, "install", "-r", "-d", str(apk_path), timeout=240)
    result["steps"].append({"name": "adb_install", "returncode": install["returncode"], "output_tail": install["output"].splitlines()[-20:]})
    if install["returncode"] != 0:
        result["failure"] = "adb install failed"
        return result

    activity = resolve_launch_activity(serial, game.package_id)
    result["launch_activity"] = activity
    session_id = ""
    try:
        session_id = create_session(port, serial, game, activity)
        result["session_id"] = session_id
        time.sleep(launch_wait)
        pid = adb(serial, "shell", "pidof", "-s", game.package_id, timeout=30)["output"].strip()
        result["pid"] = pid
        screenshot_path = game_dir / "launch.png"
        save_appium_screenshot(port, session_id, screenshot_path)
        result["screenshot"] = str(screenshot_path)
        result["screenshot_size_bytes"] = screenshot_path.stat().st_size
        focus = adb(serial, "shell", "dumpsys", "window", "windows", timeout=30)["output"]
        result["window_focus_tail"] = [line.strip() for line in focus.splitlines() if "mCurrentFocus" in line or "mFocusedApp" in line][-8:]
        crash = adb(serial, "logcat", "-d", "-b", "crash", timeout=30)["output"]
        crash_path = game_dir / "crash.log"
        crash_path.write_text(crash, encoding="utf-8")
        result["crash_log"] = str(crash_path)
        package_crash = game.package_id in crash or "FATAL EXCEPTION" in crash
        if not pid:
            result["failure"] = "App process was not running after Appium launch"
        elif screenshot_path.stat().st_size <= 0:
            result["failure"] = "Appium screenshot was empty"
        elif package_crash:
            result["failure"] = "Crash log contains app package or fatal exception"
        else:
            result["status"] = "passed"
    except Exception as exc:
        result["failure"] = str(exc)
    finally:
        if session_id:
            delete_session(port, session_id)
        adb(serial, "shell", "am", "force-stop", game.package_id, timeout=30)
        adb(serial, "uninstall", game.package_id, timeout=60)
    result["duration_seconds"] = round(time.time() - started_at, 3)
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description="Install and launch all Umuty Android APKs through Appium UiAutomator2.")
    parser.add_argument("--apk-dir", default="/tmp/umuty_mobile_export_smoke_stable_gradle/android", help="Directory containing debug APKs.")
    parser.add_argument("--output-dir", default="/tmp/umuty_appium_android_launch_smoke", help="Directory for screenshots/logs/report.")
    parser.add_argument("--serial", default=None, help="ADB serial. Defaults to the first connected device.")
    parser.add_argument("--port", type=int, default=4723, help="Appium server port.")
    parser.add_argument("--boot-timeout", type=int, default=240, help="Seconds to wait for Android boot.")
    parser.add_argument("--launch-wait", type=float, default=5.0, help="Seconds to wait after session launch before checks.")
    args = parser.parse_args()

    output_dir = Path(args.output_dir).expanduser().resolve()
    output_dir.mkdir(parents=True, exist_ok=True)
    apk_dir = Path(args.apk_dir).expanduser().resolve()

    devices = list_adb_devices()
    serial = args.serial or (devices[0] if devices else "")
    if not serial:
        report = {
            "schema_version": 1,
            "runner": "scripts/run_appium_android_launch_smoke.py",
            "status": "failed",
            "failure": "No connected Android device/emulator found. Start an emulator and rerun this script.",
            "output_dir": str(output_dir),
        }
        report_path = output_dir / "appium_android_launch_smoke_summary.json"
        report_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")
        print(f"No connected Android device/emulator found. Summary: {report_path}")
        return 1

    appium_process: subprocess.Popen | None = None
    try:
        wait_for_boot(serial, args.boot_timeout)
        appium_process = start_appium(args.port, output_dir)
        results = [smoke_game(args.port, serial, game, apk_dir, output_dir, args.launch_wait) for game in GAMES]
    finally:
        if appium_process is not None:
            appium_process.terminate()
            try:
                appium_process.wait(timeout=10)
            except subprocess.TimeoutExpired:
                appium_process.kill()

    report = {
        "schema_version": 1,
        "runner": "scripts/run_appium_android_launch_smoke.py",
        "serial": serial,
        "apk_dir": str(apk_dir),
        "output_dir": str(output_dir),
        "passed": sum(1 for result in results if result["status"] == "passed"),
        "failed": sum(1 for result in results if result["status"] != "passed"),
        "results": results,
    }
    report_path = output_dir / "appium_android_launch_smoke_summary.json"
    report_path.write_text(json.dumps(report, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")
    for result in results:
        print(f"{result['slug']}: {result['status']} ({result.get('duration_seconds', 0)}s)")
        if result["status"] != "passed":
            print(f"  failure: {result.get('failure')}")
    print(f"Appium Android launch smoke summary: {report_path}")
    return 0 if report["failed"] == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
