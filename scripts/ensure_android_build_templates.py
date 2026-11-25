#!/usr/bin/env python3
from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
import zipfile
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_TEMPLATE_ROOT = Path.home() / "Library/Application Support/Godot/export_templates"


@dataclass(frozen=True)
class GameProject:
    slug: str

    @property
    def godot_root(self) -> Path:
        return ROOT / "games" / self.slug / "godot"

    @property
    def android_root(self) -> Path:
        return self.godot_root / "android"

    @property
    def build_root(self) -> Path:
        return self.android_root / "build"


GAMES = [
    GameProject("meme-dash-arena"),
    GameProject("merge-shitpost-market"),
    GameProject("parkur-fail-simulator"),
    GameProject("chaos-street-arena"),
]

REQUIRED_TEMPLATE_FILES = [
    "build.gradle",
    "config.gradle",
    "gradlew",
    "settings.gradle",
    "gradle/wrapper/gradle-wrapper.jar",
    "gradle/wrapper/gradle-wrapper.properties",
    "libs/debug/godot-lib.template_debug.aar",
    "libs/release/godot-lib.template_release.aar",
]

LOCAL_GRADLE_SETTINGS = {
    "org.gradle.daemon": "false",
    "org.gradle.parallel": "false",
    "org.gradle.configureondemand": "false",
    "org.gradle.vfs.watch": "false",
    "org.gradle.caching": "false",
}


def run_godot_version(godot_bin: str) -> str:
    completed = subprocess.run(
        [godot_bin, "--version"],
        cwd=ROOT,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        check=False,
        timeout=30,
    )
    if completed.returncode != 0:
        raise RuntimeError(f"Could not read Godot version with {godot_bin!r}: {completed.stdout.strip()}")
    return completed.stdout.strip().splitlines()[-1].strip()


def normalize_template_version(version_text: str) -> str:
    match = re.search(r"(\d+\.\d+(?:\.\d+)?\.(?:stable|rc\d+|beta\d+|dev\d*))", version_text)
    if not match:
        raise ValueError(f"Could not normalize Godot export template version from: {version_text}")
    return match.group(1)


def find_android_source_zip(template_version: str, explicit_path: str | None) -> Path:
    if explicit_path:
        template_zip = Path(explicit_path).expanduser().resolve()
        if not template_zip.exists():
            raise FileNotFoundError(f"Android source template zip does not exist: {template_zip}")
        return template_zip

    expected = DEFAULT_TEMPLATE_ROOT / template_version / "android_source.zip"
    if expected.exists():
        return expected

    candidates = sorted(DEFAULT_TEMPLATE_ROOT.glob("*/android_source.zip"), key=lambda path: path.stat().st_mtime, reverse=True)
    if candidates:
        return candidates[0]
    raise FileNotFoundError(
        "Could not find android_source.zip in Godot export templates. "
        "Install Android export templates from Godot first, then rerun this script."
    )


def missing_template_files(project: GameProject) -> list[str]:
    missing = []
    for relative_path in REQUIRED_TEMPLATE_FILES:
        if not (project.build_root / relative_path).exists():
            missing.append(relative_path)
    return missing


def apply_local_gradle_settings(build_root: Path) -> None:
    properties_path = build_root / "gradle.properties"
    if not properties_path.exists():
        return
    lines = properties_path.read_text(encoding="utf-8").splitlines()
    existing_keys = {line.split("=", 1)[0].strip() for line in lines if "=" in line and not line.strip().startswith("#")}
    additions = []
    for key, value in LOCAL_GRADLE_SETTINGS.items():
        if key not in existing_keys:
            additions.append(f"{key}={value}")
    if additions:
        lines.extend(["", "# Umuty local export smoke stability settings."])
        lines.extend(additions)
        properties_path.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")


def install_template(project: GameProject, template_zip: Path, template_version: str, force: bool) -> dict:
    project.android_root.mkdir(parents=True, exist_ok=True)
    build_root = project.build_root
    missing_before = missing_template_files(project)
    version_file = project.android_root / ".build_version"
    existing_version = version_file.read_text(encoding="utf-8").strip() if version_file.exists() else ""
    version_matches = existing_version == template_version

    if not force and not missing_before and version_matches:
        apply_local_gradle_settings(build_root)
        return {
            "slug": project.slug,
            "status": "skipped",
            "reason": "android build template already present",
            "version": template_version,
        }

    build_root.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(template_zip, "r") as archive:
        archive.extractall(build_root)

    gradlew = build_root / "gradlew"
    if gradlew.exists():
        gradlew.chmod(gradlew.stat().st_mode | 0o111)
    apply_local_gradle_settings(build_root)
    (build_root / ".gdignore").write_text("# Generated Godot Android build template.\n", encoding="utf-8")
    version_file.write_text(template_version + "\n", encoding="utf-8")

    missing_after = missing_template_files(project)
    if missing_after:
        return {
            "slug": project.slug,
            "status": "failed",
            "missing_after_install": missing_after,
            "version": template_version,
        }
    return {
        "slug": project.slug,
        "status": "installed" if missing_before or not version_matches else "refreshed",
        "missing_before_install": missing_before,
        "version": template_version,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Install Godot Android build templates into all Umuty game projects.")
    parser.add_argument("--godot-bin", default=os.environ.get("GODOT_BIN", "godot"), help="Godot executable to inspect.")
    parser.add_argument("--template-zip", default=None, help="Explicit path to android_source.zip.")
    parser.add_argument("--force", action="store_true", help="Re-extract templates even when they look current.")
    args = parser.parse_args()

    try:
        godot_version = run_godot_version(args.godot_bin)
        template_version = normalize_template_version(godot_version)
        template_zip = find_android_source_zip(template_version, args.template_zip)
    except Exception as exc:
        print(f"Android template setup failed: {exc}")
        return 1

    print(f"Godot version: {godot_version}")
    print(f"Android template zip: {template_zip}")
    failures = 0
    for project in GAMES:
        result = install_template(project, template_zip, template_version, args.force)
        print(f"{project.slug}: {result['status']} ({result.get('reason', 'ready')})")
        if result["status"] == "failed":
            failures += 1

    if failures:
        print(f"Android template setup failed for {failures} project(s).")
        return 1
    print("Android build templates are ready for all four Godot projects.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
