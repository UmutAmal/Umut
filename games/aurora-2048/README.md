# Aurora 2048

Premium **aurora-glass** take on the classic 2048 sliding-merge puzzle. The mechanics are
deliberately simple; **every gram of effort goes into visuals and game-feel.**

> **Ownership:** this is the 5th Umuty game, built solo by **Opus**. The four `bibo-*` games
> belong to Fable 5; Fable 5 must not touch `aurora-2048` without explicit user permission,
> and Opus must not touch the `bibo-*` games. (See the repo memory rule.)

![hero](docs/screenshots/hero-board.png)

## Identity — "Aurora Glass"
Deep indigo→violet **animated aurora** background (shader), tiles as **frosted-glass jewels**
with per-value gemstone gradients + neon rim glow + glossy top highlight, premium geometric
fonts (Sora / Space Grotesk, OFL), buttery slide/pop/merge animations, particle sparkle +
trauma screen-shake + rising-pitch chimes + haptics. Distinct from Bibo's bright cartoon look.

## Stack & constraints (inherited program rules)
- Godot 4.6 · **mobile portrait** 720×1280 · `orientation=1` (INT!) · gl_compatibility.
- Zero budget → only **CC0/OFL/PD** assets, logged in `assets/LICENSES/README.md`.
- **Self-contained** save autoload (`addons/aurora_core`) — no dependency on Fable's engine.
- TR UI · verify every change with the headless smoke · credit thrift (emulator only ~80%).

## Architecture
| File | Role |
|---|---|
| `scripts/board.gd` | **Pure** 2048 model (RefCounted). `move()` returns an animation plan (slides + merges), plus undo stack + serialize. Fully unit-tested, no nodes. |
| `scripts/main.gd` | View + flow controller: layout, swipe/arrow input, the animated move pipeline, save/resume, win/lose overlays. |
| `scripts/tile.gd` | `AuroraTile` — shader jewel body + number; spawn/merge pops; per-value palette. |
| `scripts/systems/juice.gd` | Audio bus, trauma shake, particle bursts, haptics. |
| `scripts/systems/hud.gd` | Title, animated score/best pills, YENİ/GERİ/SES buttons. |
| `scripts/systems/background.gd` | Full-screen aurora shader layer. |
| `shaders/aurora.gdshader`, `shaders/tile_glass.gdshader` | Original shaders. |

## Commands
```bash
GODOT=/Users/macbook/.local/bin/godot
$GODOT --path games/aurora-2048                                   # play (arrows or swipe)
$GODOT --headless --path games/aurora-2048 --import               # after new class_name files
$GODOT --headless --path games/aurora-2048 -s res://tests/smoke_boot.gd   # exit 0 = PASS
# screenshot: Movie Maker (--write-movie f.png --fixed-fps 30 -s <choreography>)
```

## Status — STORE READY ✅ (2026-07-04)
Complete, polished, and **verified on a real device** (Pixel 3a API 33, 60 FPS, portrait, touch OK).
See `store/STORE_READY.md` for the full checklist.

Playable end-to-end: swipe/merge with animation + juice, score/best, undo, win (continue) &
game-over overlays, new game, save/resume, mute, first-launch onboarding hint. Depth/feel:
floating **"+N"** chips, first-time **milestone banners** (128→1024) + burst, **pop-in entrance**,
continuous **glass glint** sweep, pill pulses, and a **vertically-centered board** that adapts to
any device aspect. `board.move()` guards invalid directions. Smoke PASS.

**Content:**
- **5 game modes** (`MODES` in `main.gd`, board.gd is size-parameterized): **KLASİK 4×4**,
  **MİNİ 3×3** (target 512), **BÜYÜK 5×5**, **ZAMANA KARŞI** (time-attack: 180s, depleting
  time bar + countdown, results on timeout), and **ENGELLİ 4×4** (immovable wall tiles that
  split each line — board.gd move() is segment-based around `BLOCK` cells). Each has its own
  saved board + best score; layout and tile font scale to the grid. In-game **MOD** picker.
- **12 themes** (`theme.gd`): Aurora / Günbatımı / Oniks / Neon / Şeker / Okyanus / Orman / Prizma /
  Lav / Buz / Retro / Altın — each swaps the aurora-background colors *and* the full per-value
  jewel palette live. Themes **unlock by progression** (reach the 32→8192 tile), chosen from the
  **TEMA** picker (a 2-column grid with color-swatch previews); persists.
- **Combo streak**: consecutive merging moves build a combo that grants bonus points and a
  "COMBO ×N" flash with rising pitch (resets on a non-merging move / undo / new game).
- **Daily challenge + streak**: a deterministic per-day goal (reach a tile / make N merges),
  tracked across any mode; completing it fires a gold banner and increments a consecutive-day
  **streak** (resets if a day is missed). Shown in the stats panel.
- **Stats & achievements** panel (tap the score/best pills): daily goal + streak, games, moves,
  merges, wins, best tile, per-mode records + a derived achievement checklist (incl. 7-day streak).
- Overlays (win/gameover/theme/mode/stats) render on their own CanvasLayer (layer 20) above the HUD.

**Store assets** (`store/`): `icon-512.png`, `feature-graphic.png` (titled, real font via
SubViewport render), `screenshots/` (device + hero/milestone/win), `LISTING_TR/EN.md`, `PRIVACY.md`.
Signed APK: `build/android/aurora-2048-debug.apk`.

## Remaining
- **Release build for Play:** switch preset to release keystore + export AAB, bump version (see `store/STORE_READY.md`).
- **Deferred (shared, program-wide LAST phase):** ads/IAP + KVKK/Data-Safety finalization + hosting the privacy policy URL — done together across all Umuty games.
- **Optional polish:** combo-streak flourish, theme/palette variants, stats.
