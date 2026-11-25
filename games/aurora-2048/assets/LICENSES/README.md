# Aurora 2048 — Third-party asset licenses

All assets are free + legal (OFL / CC0 / CC-BY). Original game code © Umuty.

## Fonts (SIL Open Font License 1.1)
- **Sora** — Google Fonts (ofl/sora). Variable weight. Used for tile numbers.
  Source: https://github.com/google/fonts/tree/main/ofl/sora — license: `assets/fonts/sora/OFL.txt`
- **Space Grotesk** — Google Fonts (ofl/spacegrotesk). Variable weight. Used for title/UI.
  Source: https://github.com/google/fonts/tree/main/ofl/spacegrotesk — license: `assets/fonts/spacegrotesk/OFL.txt`

## Audio (Kenney.nl — CC0 1.0, public domain)
Reused from the Umuty CC0 audio pool (originally Kenney "Interface Sounds" / "Music Jingles").
- `assets/audio/ui/select_001.ogg`, `select_002.ogg` — slide / invalid-move
- `assets/audio/ui/confirmation_001.ogg` — merge (pitch-scaled by tile value)
- `assets/audio/ui/click_001.ogg`, `click_002.ogg` — spawn / button
- `assets/audio/ui/toggle_001.ogg` — undo
- `assets/audio/jingles/jingles_NES00.ogg` — win fanfare
- `assets/audio/jingles/jingles_HIT00.ogg` — game-over thud
  Source: https://kenney.nl/assets — license: CC0 1.0 (no attribution required; logged for provenance)

## Shaders / visuals
- `shaders/aurora.gdshader`, `shaders/tile_glass.gdshader` — original, written for this project.
- `icon.svg` — original.

## Music (CC-BY 4.0 — ATTRIBUTION REQUIRED, shown in-game under KÜNYE)
- `assets/audio/music/aurora_ambient.mp3` — "Deep Haze" by Kevin MacLeod (incompetech.com)
  Licensed under Creative Commons: By Attribution 4.0
  https://creativecommons.org/licenses/by/4.0/
  NOTE: this is the project's first CC-BY asset — the in-app credits screen is now a
  LEGAL REQUIREMENT, not a nicety. Do not remove it.
| ui_audio | assets/audio/ui2/*.ogg | https://kenney.nl/assets/interface-sounds | CC0-1.0 | hayır | arayüz tıklama/onay/iptal sesleri — Aurora'nın 10 ms'lik bozuk buton sesi yerine · 100 dosya · tools/assets/fetch.py ile alındı |
| digital_audio | assets/audio/digital/*.ogg | https://kenney.nl/assets/digital-audio | CC0-1.0 | hayır | yumuşak dijital tonlar — Aurora'nın birleşme/kayıp sesleri için · 63 dosya · tools/assets/fetch.py ile alındı |
| music_jingles | assets/audio/jingles2/*.ogg | https://kenney.nl/assets/music-jingles | CC0-1.0 | hayır | kazanma/kaybetme jingle'ları — Aurora'nın 0.28 sn'lik zayıf kayıp sesi yerine · 86 dosya · tools/assets/fetch.py ile alındı |
