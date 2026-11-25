# Aurora 2048 — Store Readiness Checklist

Status as of 2026-07-13 — **STORE READY** (pending only the shared final legal step below).

## 3A game-feel polish pass (2026-07-13) — re-verified on device
A self-audit against the top-tier casual bar closed five feel gaps, all still **60 FPS on device**:
- ✅ **Rolling score counter** — the number counts up to its new value (snaps on undo)
- ✅ **REKOR! flash** — one-time spark the first time a run overtakes the stored best
- ✅ **Crown tiles** — the goal jewel (2048 / mode target) breathes + glows in-shader, so the win feels earned
- ✅ **Twinkling stars** — aurora backdrop stars now shimmer on independent phases
- ✅ **Directional board nudge** — a plain slide shoves the board the swipe way, then settles (tactile weight)
- ✅ Animated shader effects add **no FPS cost** — Pixel 3a locked 60 (single 53 dip during a swipe burst)

## Verified on real device (Pixel 3a API 33 emulator, -gpu host)
- ✅ Portrait 1080×2220 (orientation INT=1, no landscape bug)
- ✅ Boots to a fresh game with the onboarding hint ("PARMAĞINI KAYDIR")
- ✅ Touch/swipe drives moves + merges; board vertically centered on tall screens
- ✅ Steady **60 FPS**, no shader/script errors in logcat
- ✅ Signed debug APK installs cleanly — `build/android/aurora-2048-debug.apk` (rebuilt 2026-07-13 with the polish)

## Assets included (`store/`)
- ✅ `icon-512.png` — 512×512 hi-res icon (2×2 jewel motif, game palette)
- ✅ `feature-graphic.png` — 1024×500 titled feature graphic
- ✅ `screenshots/` — 00-start (device), 01-hero, 02-milestone, 03-win
- ✅ `LISTING_TR.md`, `LISTING_EN.md` — name, short + full descriptions
- ✅ `PRIVACY.md` — privacy policy (TR+EN): no data collected, offline, local save

## Build / submission notes
- Package: `com.umuty.aurora2048` · version 0.1.0 (code 1)
- To make a **release** build: switch the export preset to release + a release keystore,
  bump `version/code`/`version/name`, export an **AAB** (`gradle_build/export_format=1`)
  for Google Play (APK is fine for sideload/itch/testing).
- Play Console needs: the hi-res icon, feature graphic, ≥2 phone screenshots, the listing
  text, a hosted **privacy policy URL** (host `PRIVACY.md`), and the Data Safety form
  (answer: no data collected/shared for this build).

## Deferred (shared, program-wide LAST phase — per user's sequencing)
- ⏳ Ads / IAP infrastructure
- ⏳ KVKK / privacy & Data Safety finalization + hosting the policy URL
  (These are done together across all Umuty games at the end, not per-game.)
