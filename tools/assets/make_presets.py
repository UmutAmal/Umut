#!/usr/bin/env python3
"""Umuty — YAYIN PRESET'İ ÜRETİCİSİ (Android AAB + iOS).

NEDEN VAR: altı projenin `export_presets.cfg` dosyasının HEPSİNDE tek bir
"Android Debug" preset'i vardı. Sonuçları ölçüldü:
  · `gradle_build/export_format=0` → çıktı APK. Google Play 2021'den beri yeni
    uygulamalarda **AAB zorunlu** — yani hiçbir oyun bugün Play'e yüklenemez.
  · `gradle_build/use_gradle_build=false` → AAB üretimi zaten mümkün değil.
  · release keystore satırları hiç yazılmamış → imzalı sürüm üretilemez.
  · `launcher_icons/*` anahtarlarının hiçbiri tanımlı değil → kurulu uygulamanın
    ikonu Godot'un STOK ROBOT LOGOSU.
  · iOS preset'i hiç yok.

Bu araç eksik iki preset'i ekler ve ikonları bağlar. **Kimlik bilgisi ÜRETMEZ:**
keystore parolası ve Apple Ekip Kimliği boş bırakılır — onları yalnız sahibi girer.

Kullanım: python3 tools/assets/make_presets.py [--dry-run]
"""
from __future__ import annotations

import argparse
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]

## ⚠ ALFABETİK TUTULUYOR — eksiği gözle yakalamanın tek yolu.
## `tools/qa/kapsam.py` bu sözlüğü kapsam listesi sayıyor: burada olmayan
## oyun hakkında araç HİÇBİR ŞEY demez, "zaten güncel" de demez.
##
## Ad · paket · slug UYDURULMAZ; üçü de oyunun kendi
## `games/<oyun>/export_presets.cfg` dosyasından okunur (`package/name`,
## `package/unique_name`, `export_path`'teki dosya adı).
GAMES = {
    "aurora-2048":  ("Aurora 2048",  "com.umuty.aurora2048",  "aurora2048"),
    "bibo-bash":    ("Bibo Bash",    "com.umuty.bibobash",    "bibobash"),
    "bibo-dash":    ("Bibo Dash",    "com.umuty.bibodash",    "bibodash"),
    "bibo-market":  ("Bibo Market",  "com.umuty.bibomarket",  "bibomarket"),
    "bibo-tumble":  ("Bibo Tumble",  "com.umuty.bibotumble",  "bibotumble"),
    "card-royale":  ("Card Royale",  "com.umuty.cardroyale",  "cardroyale"),
    # ── ONUNCU VE ON BİRİNCİ OYUN + night-hunt (eklendi 2026-11-20) ────────
    # Üçü de bu sözlükte YOKTU. Üçünün de `export_presets.cfg` dosyasında
    # "Android Release" ve "iOS" preset'leri ZATEN VAR, dolayısıyla araç
    # onlar için "zaten güncel" diyor ve HİÇBİR ŞEY YAZMIYOR (ekleme
    # yalnız eksik preset ADI için üretilir; bkz. `main()` → `if not add`).
    # Yani bu üç satır kapsamı kapatıyor, dosyaların üstüne yazmıyor.
    "ilmek":        ("İlmek",        "com.umuty.ilmek",       "ilmek"),
    "night-hunt":   ("Night Hunt",   "com.umuty.nighthunt",   "nighthunt"),
    "okey-classic": ("Okey",         "com.umuty.okey",        "okey"),
    "payanda":      ("Payanda",      "com.umuty.payanda",     "payanda"),
    # DOKUZUNCU OYUN (2026-11-12). Paket adı markanın AYIRT EDİCİ sözcüğünden
    # türüyor: "sudoku" tür adıdır ve tek başına marka değildir (bkz.
    # THIRD_PARTY_LICENSES.txt marka notu).
    "sudoku-mozaik": ("Mozaik Sudoku", "com.umuty.mozaiksudoku", "mozaiksudoku"),
}

ANDROID_RELEASE = '''
[preset.{i}]

name="Android Release"
platform="Android"
runnable=false
advanced_options=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="build/android/{slug}-release.aab"
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.{i}.options]

custom_template/debug=""
custom_template/release=""
gradle_build/use_gradle_build=true
gradle_build/export_format=1
gradle_build/min_sdk="24"
gradle_build/target_sdk="35"
architectures/armeabi-v7a=false
architectures/arm64-v8a=true
architectures/x86=false
architectures/x86_64=false
version/code=1
version/name="1.0.0"
package/unique_name="{pkg}"
package/name="{name}"
package/signed=true
screen/immersive_mode=true
launcher_icons/main_192x192="res://assets/branding/icon_192.png"
launcher_icons/adaptive_foreground_432x432="res://assets/branding/icon_adaptive_fg.png"
launcher_icons/adaptive_background_432x432="res://assets/branding/icon_adaptive_bg.png"
launcher_icons/adaptive_monochrome_432x432="res://assets/branding/icon_adaptive_mono.png"
keystore/release=""
keystore/release_user=""
keystore/release_password=""
'''

IOS = '''
[preset.{i}]

name="iOS"
platform="iOS"
runnable=false
advanced_options=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="build/ios/{slug}.xcodeproj"
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.{i}.options]

application/app_store_team_id=""
application/bundle_identifier="{pkg}"
application/signature=""
application/short_version="1.0.0"
application/version="1"
application/min_ios_version="13.0"
application/targeted_device_family=2
application/icon_interpolation=4
application/launch_screens_interpolation=4
application/export_project_only=true
application/delete_old_export_files_unconditionally=false
capabilities/access_wifi=false
capabilities/push_notifications=false
capabilities/performance_gaming_tier=false
capabilities/performance_a12=false
user_data/accessible_from_files_app=false
user_data/accessible_from_itunes_sharing=false
privacy/camera_usage_description=""
privacy/microphone_usage_description=""
privacy/photolibrary_usage_description=""
icons/app_store_1024x1024="res://assets/branding/icon_1024.png"
storyboard/use_launch_screen_storyboard=true
storyboard/image_scale_mode=0
storyboard/use_custom_bg_color=true
storyboard/custom_bg_color=Color(0.063, 0.078, 0.122, 1)
'''


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()
    for g, (name, pkg, slug) in GAMES.items():
        p = ROOT / "games" / g / "export_presets.cfg"
        s = p.read_text()
        have = set(re.findall(r'^name="([^"]+)"', s, re.M))
        idx = max([int(m) for m in re.findall(r'^\[preset\.(\d+)\]', s, re.M)] or [-1])
        add = ""
        if "Android Release" not in have:
            idx += 1
            add += ANDROID_RELEASE.format(i=idx, name=name, pkg=pkg, slug=slug)
        if "iOS" not in have:
            idx += 1
            add += IOS.format(i=idx, pkg=pkg, slug=slug)
        if not add:
            print(f"{g:<14} zaten güncel")
            continue
        if a.dry_run:
            print(f"{g:<14} eklenecek: {len(add.splitlines())} satır")
            continue
        p.write_text(s.rstrip() + "\n" + add)
        print(f"{g:<14} Android Release (AAB) + iOS preset eklendi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
