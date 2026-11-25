#!/usr/bin/env python3
# ═══════════════════════════════════════════════════════════════════════════
# BU BETİK ÖLÜ — 2026-08-13 denetiminde tespit edildi. YERİNE:
#     python3 tools/qa/release_gate.py
# ═══════════════════════════════════════════════════════════════════════════
# Aşağıdaki kod `meme-dash-arena`, `merge-shitpost-market`,
# `parkur-fail-simulator`, `chaos-street-arena` adlı DÖRT oyunu denetliyor.
# Bu oyunlar depoda YOK; yayınlanacak sekiz oyunun hiçbiri burada geçmiyor.
# Yani "yayın öncesi doğrulama var" kaydı vardı ama doğrulama gerçek ürünü
# hiç görmemişti — belgenin varlığı denetimin yerine geçmişti.
#
# Silinmedi çünkü içindeki manifest/lisans şeması ileride işe yarayabilir.
# Ama ÇALIŞTIRILMAMALI: sonucu ne olursa olsun bugünkü ürün hakkında hiçbir
# şey söylemiyor.
# ═══════════════════════════════════════════════════════════════════════════
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

GAMES = {
    "meme-dash-arena": {
        "display_name": "Meme Dash Arena",
        "package_id": "com.umuty.memedasharena",
    },
    "merge-shitpost-market": {
        "display_name": "Merge Meme Market",
        "package_id": "com.umuty.mergememarket",
    },
    "parkur-fail-simulator": {
        "display_name": "Parkour Fail Simulator",
        "package_id": "com.umuty.parkourfailsimulator",
    },
    "chaos-street-arena": {
        "display_name": "Chaos Street Arena",
        "package_id": "com.umuty.chaosstreetarena",
    },
}

REQUIRED_PRESET_SNIPPETS = [
    'name="Android Debug"',
    'platform="Android"',
    'gradle_build/use_gradle_build=true',
    'gradle_build/min_sdk="24"',
    'gradle_build/target_sdk="35"',
    'architectures/arm64-v8a=true',
    'permissions/internet=false',
    'name="iOS Debug Project"',
    'platform="iOS"',
    'architectures/arm64=true',
    'application/min_ios_version="15.0"',
    'application/export_project_only=true',
]

REQUIRED_ICON_PATHS = [
    "export/icons/android_main_192.png",
    "export/icons/android_adaptive_foreground_432.png",
    "export/icons/android_adaptive_background_432.png",
    "export/icons/android_adaptive_monochrome_432.png",
    "export/icons/ios_app_store_1024.png",
    "export/icons/ios_ipad_152.png",
    "export/icons/ios_ipad_167.png",
    "export/icons/ios_ipad_76.png",
    "export/icons/ios_iphone_120.png",
    "export/icons/ios_iphone_180.png",
    "export/icons/ios_notification_40.png",
    "export/icons/ios_notification_60.png",
    "export/icons/ios_settings_58.png",
    "export/icons/ios_settings_87.png",
    "export/icons/ios_spotlight_40.png",
    "export/icons/ios_spotlight_80.png",
]


def quoted_value(text: str, key: str) -> str | None:
    pattern = re.compile(rf"^{re.escape(key)}=\"([^\"]*)\"", re.MULTILINE)
    match = pattern.search(text)
    if match:
        return match.group(1)
    return None


def validate_game(slug: str, config: dict) -> list[str]:
    errors: list[str] = []
    game_root = ROOT / "games" / slug / "godot"
    preset_path = game_root / "export_presets.cfg"
    if not preset_path.exists():
        return [f"{preset_path}: missing export presets"]
    text = preset_path.read_text(encoding="utf-8")

    for snippet in REQUIRED_PRESET_SNIPPETS:
        if snippet not in text:
            errors.append(f"{preset_path}: missing required preset snippet {snippet}")

    package_id = config["package_id"]
    display_name = config["display_name"]
    if f'package/unique_name="{package_id}"' not in text:
        errors.append(f"{preset_path}: Android package id must be {package_id}")
    if f'package/name="{display_name}"' not in text:
        errors.append(f"{preset_path}: Android display name must be {display_name}")
    if f'application/bundle_identifier="{package_id}"' not in text:
        errors.append(f"{preset_path}: iOS bundle id must be {package_id}")

    android_export = quoted_value(text, "export_path")
    if android_export != f"build/android/{slug}-debug.apk":
        errors.append(f"{preset_path}: first export_path must target build/android/{slug}-debug.apk")
    if f'export_path="build/ios/{slug}-ios"' not in text:
        errors.append(f"{preset_path}: iOS export_path must target build/ios/{slug}-ios")

    for relative_path in REQUIRED_ICON_PATHS:
        icon_path = game_root / relative_path
        if not icon_path.exists():
            errors.append(f"{icon_path}: missing mobile export icon")
        resource_path = f"res://{relative_path}"
        if resource_path not in text:
            errors.append(f"{preset_path}: preset does not reference {resource_path}")

    return errors


def main() -> int:
    errors: list[str] = []
    for slug, config in GAMES.items():
        errors.extend(validate_game(slug, config))
    if errors:
        print("Mobile export validation failed:")
        for error in errors:
            print(f"- {error}")
        return 1
    print("Mobile export validation passed: Android/iOS presets and launcher icon assets are present for all four games.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
