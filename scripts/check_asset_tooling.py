#!/usr/bin/env python3
from __future__ import annotations

import importlib.util
import shutil

COMMANDS = {
    "godot": "Godot project import/export and headless smoke checks",
    "blender": "CC0 3D source cleanup and 3D-to-2D sprite renders",
    "magick": "ImageMagick atlas slicing, resizing, and format conversion",
    "ffmpeg": "Audio conversion, preview renders, and lightweight media checks",
    "sox": "Synthetic SFX processing and loudness/trim utilities",
}

PYTHON_PACKAGES = {
    "PIL": "Pillow image generation and atlas helpers",
    "numpy": "procedural image/audio arrays",
    "svgwrite": "repo-owned SVG generation",
    "cairosvg": "SVG-to-PNG conversion fallback",
    "soundfile": "audio render/export helpers",
}


def main() -> int:
    missing = []
    print("Umuty asset tooling check")
    for command, purpose in COMMANDS.items():
        path = shutil.which(command)
        status = path if path else "MISSING"
        print(f"- {command}: {status} | {purpose}")
        if path is None:
            missing.append(command)

    for package, purpose in PYTHON_PACKAGES.items():
        found = importlib.util.find_spec(package) is not None
        status = "available" if found else "MISSING"
        print(f"- python:{package}: {status} | {purpose}")
        if not found:
            missing.append(f"python:{package}")

    if missing:
        print("Missing tooling:", ", ".join(missing))
        return 1
    print("All asset tooling is available.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
