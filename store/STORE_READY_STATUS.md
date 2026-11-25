# Umuty Store Ready Status

Generated: `2026-06-18 21:56:57 +0300`

Overall status: `not_store_ready`

## Automated Evidence
- `full_qa`: `missing` via `/tmp/umuty_store_live_capture_promotion_full_qa/full_qa_summary.json`
- `store_live_capture_plan`: `missing` via `/tmp/umuty_store_live_capture_jobs_dry_run/live_capture_summary.json`
- `store_live_capture_runtime`: `missing` via `/tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json`
- `android_export`: `missing` via `/tmp/umuty_mobile_export_smoke_live_promoted_all/mobile_export_smoke_summary.json`
- `ios_export`: `missing` via `/tmp/umuty_mobile_export_smoke_live_promoted_all/mobile_export_smoke_summary.json`
- `android_launch`: `missing` via `/tmp/umuty_appium_android_launch_smoke_live_promoted/appium_android_launch_smoke_summary.json`
- `android_performance`: `missing` via `/tmp/umuty_android_performance_smoke_live_promoted/android_performance_smoke_summary.json`
- `ios_device_probe`: `missing` via `/tmp/umuty_ios_xcode_build_smoke_after_runtime_install/ios_xcode_build_smoke_summary.json`
- `ios_simulator_probe`: `missing` via `/tmp/umuty_ios_simulator_build_probe_after_runtime_install_classified/ios_xcode_build_smoke_summary.json`

## Game Matrix
- `meme-dash-arena`: stages `360`, screenshots `30`, screenshot approvals `30/30` pending (`30` upload-preview), listing assets `4`, live capture jobs `0/30` pending and `30/30` captured-for-review, submission screenshots `30/30` live-promoted, APK bytes `None`, iOS project `False`, EN/TR listings `True/True`
- `merge-shitpost-market`: stages `360`, screenshots `30`, screenshot approvals `30/30` pending (`30` upload-preview), listing assets `4`, live capture jobs `0/30` pending and `30/30` captured-for-review, submission screenshots `30/30` live-promoted, APK bytes `None`, iOS project `False`, EN/TR listings `True/True`
- `parkur-fail-simulator`: stages `360`, screenshots `30`, screenshot approvals `30/30` pending (`30` upload-preview), listing assets `4`, live capture jobs `0/30` pending and `30/30` captured-for-review, submission screenshots `30/30` live-promoted, APK bytes `None`, iOS project `False`, EN/TR listings `True/True`
- `chaos-street-arena`: stages `360`, screenshots `30`, screenshot approvals `30/30` pending (`30` upload-preview), listing assets `4`, live capture jobs `0/30` pending and `30/30` captured-for-review, submission screenshots `30/30` live-promoted, APK bytes `None`, iOS project `False`, EN/TR listings `True/True`

## Release Blockers
- Publish public privacy policy URL and public support/contact URL.
- Replace placeholder Apple Team ID with real Apple Developer Team ID and signing assets.
- Run signed iOS real-device install/launch or archive validation after Apple signing is configured.
- Do not rely on iOS simulator launch as the main Godot release path; Godot stable docs currently note iOS simulator export is unsupported.
- Complete App Store Connect age-rating and privacy forms.
- Complete Google Play Data safety, target audience, app content, and IARC/content rating forms.
- Complete every screenshot approval plan entry with upload-preview/readability review, reviewer initials/date, and final approval decision.
- Run longer Android gameplay performance traces and at least one low-end physical Android device pass.

## Local Machine Note
- Free disk: `218.19 GiB` of `223.57 GiB`.
- Low disk can slow Godot/Xcode/Python validation and can block large Xcode simulator/runtime downloads.
