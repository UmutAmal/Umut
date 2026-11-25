# Umuty Asset Tooling Pipeline

Date: 2026-05-18 22:05 +03

This document defines the free local tooling expected for the next production phase: sprite atlases, 3D-to-2D prop renders, icon exports, audio variants, and mobile-ready runtime assets.

## Required Free Tools

- `Godot`: import/export, scene smoke tests, mobile project checks.
- `Blender`: CC0 3D source cleanup and controlled 3D-to-2D sprite renders.
- `ImageMagick` command `magick`: atlas resizing, format conversion, and quick contact sheets.
- `ffmpeg`: audio conversion and preview media checks.
- `sox`: procedural SFX trimming, gain, and simple synthesis support.
- Python packages: `Pillow`, `numpy`, `svgwrite`, `cairosvg`, `soundfile`.

## Check Command

```bash
python3 scripts/check_asset_tooling.py
```

The checker is intentionally strict. Missing tools do not block the current Godot games from opening, but they block the next high-quality asset production pass.

## Current Local Status

As of `2026-05-18 22:05 +03`, the local Mac has the required free tooling available:

- Godot `4.6.2.stable.official.71f334935`
- Blender via `/opt/homebrew/bin/blender`
- ImageMagick via `/opt/homebrew/bin/magick`
- `ffmpeg`
- `sox`
- Python packages: `Pillow`, `numpy`, `svgwrite`, `cairosvg`, `soundfile`

The command `python3 scripts/check_asset_tooling.py` passes on this machine.

## Install Direction

Use official package sources where possible. Do not install random asset tools from unclear download pages.

Suggested macOS package route:

```bash
brew install imagemagick ffmpeg sox
brew install --cask blender
python3 -m pip install --user pillow numpy svgwrite cairosvg soundfile
```

## Production Rule

Generated exports must still go through the per-game manifest flow:

- source or external package is recorded
- license is `internal_original`, `cc0_1_0`, `public_domain`, or `ofl_1_1`
- optimized runtime copy lives under the relevant `games/<slug>/godot/assets` or `games/<slug>/godot/audio`
- `python3 scripts/validate_repo.py` passes before the asset is considered usable
