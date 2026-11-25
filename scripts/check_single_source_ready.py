#!/usr/bin/env python3
"""Validate that the Umuty workspace is safe to use GitHub as one source.

The script checks the Git source-control candidate set, not ignored build cache.
It intentionally allows generated files to exist locally as long as Git ignores
them and they can be regenerated or published separately as release artifacts.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path


HARD_LIMIT_BYTES = 100 * 1024 * 1024
WARN_LIMIT_BYTES = 50 * 1024 * 1024

DANGEROUS_PATTERNS = (
    "/.godot/",
    "/godot/android/build/",
    "/godot/build/",
    "/build/",
    "/dist/",
    "/tmp/",
)


def run_git(args: list[str]) -> str:
    return subprocess.check_output(["git", *args], text=True)


def git_candidates() -> list[Path]:
    output = subprocess.check_output(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"]
    )
    return [Path(item.decode()) for item in output.split(b"\0") if item]


def is_ignored(path: str) -> bool:
    result = subprocess.run(["git", "check-ignore", "-q", "--", path])
    return result.returncode == 0


def main() -> int:
    root = Path(run_git(["rev-parse", "--show-toplevel"]).strip())
    candidates = git_candidates()
    failures: list[str] = []
    warnings: list[str] = []

    for relative in candidates:
        absolute = root / relative
        if not absolute.is_file():
            continue
        size = absolute.stat().st_size
        rel_text = relative.as_posix()
        normalized = f"/{rel_text}"

        if size >= HARD_LIMIT_BYTES:
            failures.append(f"{rel_text} is {size} bytes, at/above GitHub's 100 MB hard limit")
        elif size >= WARN_LIMIT_BYTES:
            warnings.append(f"{rel_text} is {size} bytes, above the 50 MB warning threshold")

        for pattern in DANGEROUS_PATTERNS:
            if pattern in normalized:
                failures.append(f"{rel_text} is a generated/cache path but is not ignored")
                break

    expected_ignored = [
        "games/meme-dash-arena/godot/.godot/editor/project_metadata.cfg",
        "games/meme-dash-arena/godot/android/build/build.gradle",
        "games/chaos-street-arena/godot/build/android/chaos-street-arena-debug.apk",
    ]
    for path in expected_ignored:
        if not is_ignored(path):
            failures.append(f"expected generated path is not ignored: {path}")

    print(f"GitHub source candidates: {len(candidates)}")
    if warnings:
        print("Warnings:")
        for warning in warnings:
            print(f"  - {warning}")
    if failures:
        print("Failures:")
        for failure in failures:
            print(f"  - {failure}")
        return 1

    print("Single-source GitHub readiness check passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
