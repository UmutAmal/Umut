# Card Royale — Asset License Log

Zero-budget rule: only CC0 / OFL / Public-Domain / CC-BY assets, each logged here with source + license.

## Fonts
- `assets/fonts/sora/Sora.ttf` — UI + card rank indices.
  Source: Google Fonts (https://fonts.google.com/specimen/Sora) — license: OFL-1.1 (see sora/OFL.txt).
- `assets/fonts/spacegrotesk/SpaceGrotesk.ttf` — display / titles.
  Source: Google Fonts (https://fonts.google.com/specimen/Space+Grotesk) — license: OFL-1.1 (see spacegrotesk/OFL.txt).

## Card art / visuals — 100% ORIGINAL, procedural (no third-party images)
- `scripts/core/card_art.gd` — every playing card (faces, pips, court monograms, backs) and
  the four suit symbols are drawn in code (`_draw`). No card image assets ship in this app.
- `shaders/felt.gdshader` — original.

## Audio
- (none yet — will reuse the repo's logged Kenney CC0 UI/SFX set when games are wired for sound.)

## Audio (added 2026-07-13, Klondike juice)
- `assets/audio/ui/*.ogg` (click_001/002, confirmation_001, select_001/002, toggle_001)
  and `assets/audio/jingles/jingles_NES00.ogg` — Kenney UI/Casino audio packs.
  Source: https://kenney.nl/assets — license: CC0 1.0 (no attribution required; logged for provenance).
  Used as: deal/flip/place/stock/invalid/button/win cues via scripts/systems/juice.gd.

## Music (CC-BY 4.0 — ATTRIBUTION REQUIRED, shown in-game under ⚙ → KREDİLER)
All four by **Kevin MacLeod** (incompetech.com), licensed under
Creative Commons: By Attribution 4.0 — https://creativecommons.org/licenses/by/4.0/
- `assets/audio/music/cr_solitaire.mp3` — "Fireflies and Stardust" (solitaire/eşleştirme ailesi)
- `assets/audio/music/cr_strategy.mp3` — "Thinking Music" (strateji/trick ailesi)
- `assets/audio/music/cr_battle.mp3` — "Marty Gots a Plan" (roguelike/CCG/kule savunma)
- `assets/audio/music/cr_casual.mp3` — "Casa Bossa Nova" (casual + ana menü lounge)
NOTE: these are the project's first CC-BY assets — the in-app credits screen
(`RoyaleShell.CREDITS`) is now a LEGAL REQUIREMENT, not a nicety. Do not remove it.
| ui_audio | assets/audio/ui2/*.ogg | https://kenney.nl/assets/interface-sounds | CC0-1.0 | hayır | arayüz tıklama/onay/iptal sesleri — Aurora'nın 10 ms'lik bozuk buton sesi yerine · 100 dosya · tools/assets/fetch.py ile alındı |
| casual_audio | assets/audio/casino/*.ogg | https://kenney.nl/assets/casino-audio | CC0-1.0 | hayır | kart/jeton/çevirme sesleri — kart oyunları ve genel ödül sesleri · 55 dosya · tools/assets/fetch.py ile alındı |
