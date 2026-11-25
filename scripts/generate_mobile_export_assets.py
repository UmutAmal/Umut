#!/usr/bin/env python3
from __future__ import annotations

import subprocess
from dataclasses import dataclass
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent


@dataclass(frozen=True)
class GameExport:
    slug: str
    display_name: str
    package_id: str
    bg_color: str

    @property
    def godot_root(self) -> Path:
        return ROOT / "games" / self.slug / "godot"


GAMES = [
    GameExport("meme-dash-arena", "Meme Dash Arena", "com.umuty.memedasharena", "#B8FF65"),
    GameExport("merge-shitpost-market", "Merge Meme Market", "com.umuty.mergememarket", "#FFC857"),
    GameExport("parkur-fail-simulator", "Parkour Fail Simulator", "com.umuty.parkourfailsimulator", "#FF5FD2"),
    GameExport("chaos-street-arena", "Chaos Street Arena", "com.umuty.chaosstreetarena", "#57E3FF"),
]

ICON_SIZES = {
    "android_main_192.png": 192,
    "android_adaptive_foreground_432.png": 432,
    "android_adaptive_monochrome_432.png": 432,
    "ios_app_store_1024.png": 1024,
    "ios_ipad_152.png": 152,
    "ios_ipad_167.png": 167,
    "ios_ipad_76.png": 76,
    "ios_iphone_120.png": 120,
    "ios_iphone_180.png": 180,
    "ios_notification_40.png": 40,
    "ios_notification_60.png": 60,
    "ios_settings_58.png": 58,
    "ios_settings_87.png": 87,
    "ios_spotlight_40.png": 40,
    "ios_spotlight_80.png": 80,
}


def run_magick(svg_path: Path, output_path: Path, size: int, background: str | None = None) -> None:
    command = ["magick", "-background", background or "none", str(svg_path), "-resize", f"{size}x{size}"]
    if background:
        command.extend(["-alpha", "remove", "-alpha", "off"])
    command.append(str(output_path))
    subprocess.run(command, cwd=ROOT, check=True)


def write_background_icon(path: Path, size: int, color: str) -> None:
    image = Image.new("RGBA", (size, size), color)
    image.save(path)


def export_icon_assets(game: GameExport) -> None:
    icon_root = game.godot_root / "export" / "icons"
    icon_root.mkdir(parents=True, exist_ok=True)
    svg_path = game.godot_root / "icon.svg"
    if not svg_path.exists():
        raise FileNotFoundError(f"Missing app icon source: {svg_path}")

    for filename, size in ICON_SIZES.items():
        background = game.bg_color if filename.startswith("ios_") or filename == "android_main_192.png" else None
        run_magick(svg_path, icon_root / filename, size, background)
    write_background_icon(icon_root / "android_adaptive_background_432.png", 432, game.bg_color)


def export_preset_text(game: GameExport) -> str:
    debug_keystore = Path.home() / "Library/Application Support/Godot/keystores/debug.keystore"
    android_path = f"build/android/{game.slug}-debug.apk"
    ios_path = f"build/ios/{game.slug}-ios"
    icon_root = "res://export/icons"
    return f"""[preset.0]

name="Android Debug"
platform="Android"
runnable=true
advanced_options=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="{android_path}"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.0.options]

custom_template/debug=""
custom_template/release=""
gradle_build/use_gradle_build=true
gradle_build/gradle_build_directory=""
gradle_build/android_source_template=""
gradle_build/compress_native_libraries=false
gradle_build/export_format=0
gradle_build/min_sdk="24"
gradle_build/target_sdk="35"
gradle_build/custom_theme_attributes={{}}
architectures/armeabi-v7a=false
architectures/arm64-v8a=true
architectures/x86=false
architectures/x86_64=false
version/code=1
version/name="0.1.0"
package/unique_name="{game.package_id}"
package/name="{game.display_name}"
package/signed=true
package/app_category=2
package/retain_data_on_uninstall=false
package/exclude_from_recents=false
package/show_in_android_tv=false
package/show_in_app_library=true
package/show_as_launcher_app=false
launcher_icons/main_192x192="{icon_root}/android_main_192.png"
launcher_icons/adaptive_foreground_432x432="{icon_root}/android_adaptive_foreground_432.png"
launcher_icons/adaptive_background_432x432="{icon_root}/android_adaptive_background_432.png"
launcher_icons/adaptive_monochrome_432x432="{icon_root}/android_adaptive_monochrome_432.png"
graphics/opengl_debug=false
shader_baker/enabled=false
xr_features/xr_mode=0
gesture/swipe_to_dismiss=false
screen/immersive_mode=true
screen/edge_to_edge=false
screen/support_small=true
screen/support_normal=true
screen/support_large=true
screen/support_xlarge=true
screen/background_color=Color(0, 0, 0, 1)
user_data_backup/allow=false
command_line/extra_args=""
keystore/debug="{debug_keystore}"
keystore/debug_user="androiddebugkey"
keystore/debug_password="android"
keystore/release=""
keystore/release_user=""
keystore/release_password=""
apk_expansion/enable=false
apk_expansion/SALT=""
apk_expansion/public_key=""
permissions/custom_permissions=PackedStringArray()
permissions/access_network_state=false
permissions/internet=false

[preset.1]

name="iOS Debug Project"
platform="iOS"
runnable=true
advanced_options=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="{ios_path}"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.1.options]

custom_template/debug=""
custom_template/release=""
architectures/arm64=true
application/app_store_team_id="ABCDE12XYZ"
application/bundle_identifier="{game.package_id}"
application/code_sign_identity_debug=""
application/code_sign_identity_release=""
application/delete_old_export_files_unconditionally=true
application/export_method_debug=1
application/export_method_release=0
application/export_project_only=true
application/icon_interpolation=4
application/min_ios_version="15.0"
application/provisioning_profile_uuid_debug=""
application/provisioning_profile_uuid_release=""
application/short_version="0.1.0"
application/signature=""
application/targeted_device_family=2
application/version="1.0.0"
architectures/x86_64=false
capabilities/access_wifi=false
capabilities/performance_a12=false
capabilities/performance_gaming_tier=false
capabilities/push_notifications=false
icons/app_store_1024x1024="{icon_root}/ios_app_store_1024.png"
icons/ipad_152x152="{icon_root}/ios_ipad_152.png"
icons/ipad_167x167="{icon_root}/ios_ipad_167.png"
icons/ipad_76x76="{icon_root}/ios_ipad_76.png"
icons/iphone_120x120="{icon_root}/ios_iphone_120.png"
icons/iphone_180x180="{icon_root}/ios_iphone_180.png"
icons/notification_40x40="{icon_root}/ios_notification_40.png"
icons/notification_60x60="{icon_root}/ios_notification_60.png"
icons/settings_58x58="{icon_root}/ios_settings_58.png"
icons/settings_87x87="{icon_root}/ios_settings_87.png"
icons/spotlight_40x40="{icon_root}/ios_spotlight_40.png"
icons/spotlight_80x80="{icon_root}/ios_spotlight_80.png"
privacy/camera_usage_description=""
privacy/camera_usage_description_localized={{}}
privacy/microphone_usage_description="{game.display_name} does not use microphone access during gameplay."
privacy/microphone_usage_description_localized={{}}
privacy/photolibrary_usage_description="{game.display_name} does not use photo library access during gameplay."
privacy/photolibrary_usage_description_localized={{}}
storyboard/use_launch_screen_storyboard=false
"""


def main() -> int:
    for game in GAMES:
        export_icon_assets(game)
        preset_path = game.godot_root / "export_presets.cfg"
        preset_path.write_text(export_preset_text(game), encoding="utf-8")
        print(f"Generated mobile export assets and presets for {game.slug}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
