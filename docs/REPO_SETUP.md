# GitHub Setup and Repository Rules

> **CURRENT STATE NOTE (2026-11-20):** the repo now holds ELEVEN games, each a separate Godot project at `games/<slug>/`
> (aurora-2048, bibo-bash, bibo-dash, bibo-market, bibo-tumble, card-royale, ilmek, night-hunt, okey-classic, payanda,
> sudoku-mozaik; count measured with `ls games`, excluding `Eski`). The four original games (meme-dash-arena,
> merge-shitpost-market, parkur-fail-simulator, chaos-street-arena) are retired and live under `games/Eski/`; the
> `games/<slug>/godot/...` paths, `scripts/validate_*.py`, `scripts/run_all_qa.py`, `scripts/run_mobile_export_smoke.py`
> and the Appium smoke below belong to that retired four-game pipeline and are DEAD. The sections "Required Validation",
> "Mobile Tooling Status" and the command blocks are a historical record of that pipeline, not a claim about today.
> Today's gates are `tools/qa/release_gate.py` and `tools/qa/batarya.py`; entry points are `README.md`,
> `docs/KALAN_ISLER.md` (last section only) and `docs/QA_TESTING.md`.

## Current State

- Local git repository exists.
- `origin` target is `https://github.com/UmutAmal/Umut`
- Monorepo branch is `main`
- Godot project folders live under each game directory

## Recommended Working Structure

- Keep all eleven games in this monorepo.
- Keep root docs and manifests shared.
- Keep runtime code shared through `shared/godot/umuty_core`.
- Keep source art/audio outside the project runtime folders so provenance is easier to audit.

## Git Commands

```bash
git remote -v
git branch -M main
git add .
git commit -m "feat: bootstrap Umuty monorepo skeletons"
git push -u origin main
```

## Branch Strategy

- `main`: stable baseline
- `codex/brand-refresh`: branding and docs
- `codex/shared-core`: shared Godot systems
- `codex/game1-runner`: Meme Dash Arena gameplay work
- `codex/game2-merge`: Merge Meme Market gameplay work
- `codex/game3-parkour`: Parkour Fail Simulator gameplay work
- `codex/game4-chaos`: Chaos Street Arena gameplay work

## Commit Convention

- `feat:` gameplay, systems, content pipeline
- `docs:` logs, planning, design docs
- `chore:` repo plumbing and structure
- `fix:` regressions and content/data repairs

## Required Validation Before Commit

- Stage data count remains `360` for each game.
- Asset manifests contain every referenced asset.
- Per-game `godot/data/asset_manifest.json` files own runtime asset/audio provenance for each game.
- Per-game `godot/data/content_catalog.json` files preserve the production inventory targets.
- Mobile export presets pass `python3 scripts/validate_mobile_exports.py`.
- Store metadata passes `python3 scripts/validate_store_metadata.py`; final release must pass `python3 scripts/validate_store_metadata.py --strict`.
- Generated store screenshot candidates pass `python3 scripts/generate_store_screenshots.py && python3 scripts/validate_store_metadata.py`.
- Generated store listing icons and feature graphics pass `python3 scripts/generate_store_listing_assets.py && python3 scripts/validate_store_metadata.py`.
- Full local QA passes `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa --label=local_full_qa`.
- Optional iOS Xcode probe is available through `python3 scripts/run_ios_xcode_build_smoke.py`; current blocked results are external Xcode/runtime blockers, not game-specific runtime failures.
- Work is logged in `docs/KALAN_ISLER.md` with exact time, actions, files, and next step (the per-game `LOG.md` files no longer exist).

## Mobile Tooling Status

- Android command-line export stack is installed and working on this machine:
- `Godot 4.6.2` export templates
- `OpenJDK 17`
- Android SDK build tools and platform packages
- `adb`, `emulator`, `apkanalyzer`, `bundletool`
- `Appium 3` with `uiautomator2`
- (historical, retired four-game pipeline) all four original games had generated Android/iOS export presets and launcher icon sets
- (historical, retired pipeline) all four original games passed Android debug APK export smoke through `scripts/run_mobile_export_smoke.py`
- (historical, retired pipeline) all four original games passed Appium Android launch smoke on `Pixel_3a_API_33_arm64-v8a`
- (historical, retired pipeline) all four original games passed quick Android launch performance smoke with meminfo/gfxinfo artifacts
- local Android build templates are generated under `games/<slug>/godot/android/build/`
- the local Android build template folders contain large Godot `.aar` files, so they are ignored by git and should be regenerated with `python3 scripts/ensure_android_build_templates.py`
- Android export smoke clears generated Gradle cache folders before each APK export to avoid stale `last-build.bin` and checksum cache timeouts
- `scripts/ensure_android_build_templates.py` applies local Gradle stability settings: daemon off, file-system watch off, parallel off, and build cache off
- iOS command-line export stack is working for Xcode project generation:
- `Xcode 26.5` is installed and selected
- (historical) Godot could export the four original games to Xcode project folders
- iOS App Store icons are generated as opaque PNGs by `scripts/generate_mobile_export_assets.py`
- local Apple Silicon simulators are `arm64`
- exported iOS Xcode project build probing is automated by `scripts/run_ios_xcode_build_smoke.py`
- (historical) the iOS device-destination Xcode build probe passed for all four exported original projects after installing iOS `26.5` simulator runtime
- current simulator-destination probe is classified as blocked on `ios_simulator_architecture_mismatch` and `ios_simulator_link_failure`
- Godot stable iOS documentation currently states that iOS simulator export is not supported; Apple Silicon native or real-device Xcode validation is the correct next route
- current iOS export preset uses a placeholder Team ID only for project generation; real device testing and App Store packaging require the real Apple Team ID and signing assets
- old Xcode cleanup was checked on `2026-05-21`; only `/Applications/Xcode.app` existed, so no older Xcode app copy was deleted
- duplicate/unusable iOS `26.5` runtime image was removed before reinstalling the clean runtime

## Mobile Export Commands

Regenerate icons and export presets:

```bash
python3 scripts/generate_mobile_export_assets.py
python3 scripts/validate_mobile_exports.py
```

Prepare local Android Gradle templates:

```bash
python3 scripts/ensure_android_build_templates.py
```

Run real Android APK and iOS Xcode project export smoke:

```bash
python3 scripts/run_mobile_export_smoke.py --output-dir /tmp/umuty_mobile_export_smoke
```

Run Android emulator launch smoke after APK export:

```bash
emulator -avd Pixel_3a_API_33_arm64-v8a -no-snapshot -no-audio -no-boot-anim
python3 scripts/run_appium_android_launch_smoke.py --apk-dir /tmp/umuty_mobile_export_smoke/android --output-dir /tmp/umuty_appium_android_launch_smoke
```

Run the full local QA gate plus Android launch smoke:

```bash
python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_with_android_launch --label=with_android_launch_full_qa --with-android-launch --android-apk-dir /tmp/umuty_mobile_export_smoke/android
```

Run quick Android performance evidence after APK export:

```bash
python3 scripts/run_android_performance_smoke.py --apk-dir /tmp/umuty_mobile_export_smoke/android --output-dir /tmp/umuty_android_performance_smoke
```

Run the full local QA gate plus Android launch and performance smoke:

```bash
python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_store_ready_android --label=store_ready_android --with-android-launch --with-android-performance --android-apk-dir /tmp/umuty_mobile_export_smoke/android
```

Run exported iOS Xcode project build probes:

```bash
python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/ios --output-dir /tmp/umuty_ios_xcode_build_smoke_after_runtime_install
python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/ios --output-dir /tmp/umuty_ios_simulator_build_probe_after_runtime_install_classified --destination 'generic/platform=iOS Simulator' --allow-blocked
python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_after_platform_refresh --label=after_platform_refresh_full_qa --scene-timeout 180 --gameplay-timeout 120
```

Current iOS probe interpretation:
- `blocked` means the exported project and scheme were found, but Xcode/runtime/signing/destination prerequisites prevented a build.
- `failed` means an unclassified build failure occurred and needs code/project investigation.
- `passed` means Xcode compiled the exported project for the requested destination.

## Store Metadata Commands

Generate and validate store-facing copy, privacy declarations, and age-rating notes:

```bash
python3 scripts/generate_store_metadata.py
python3 scripts/generate_store_screenshots.py
python3 scripts/generate_store_listing_assets.py
python3 scripts/validate_store_metadata.py
python3 scripts/validate_store_metadata.py --deep-images
```

Generated store listing assets currently include:
- App Store icon: `store/<slug>/icons/app_store_1024.png`
- Google Play icon: `store/<slug>/icons/google_play_512.png`
- Google Play feature graphics: `store/<slug>/feature_graphic/en.png` and `store/<slug>/feature_graphic/tr.png`
- Manifest: `store/<slug>/listing_asset_manifest.json`

Use `python3 scripts/validate_store_metadata.py --deep-images` when disk/IO is healthy and you want actual PNG header dimension/RGB verification instead of the faster structural manifest check.

Run the final strict release-blocker gate:

```bash
python3 scripts/validate_store_metadata.py --strict
```

Strict mode is expected to fail until final public URLs, privacy-policy hosting, Apple age rating, Google Play Data safety, target audience, and IARC/content rating forms are completed.

Regenerate the single-page store-readiness board:

```bash
python3 scripts/generate_store_ready_status.py
```

Outputs:
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
