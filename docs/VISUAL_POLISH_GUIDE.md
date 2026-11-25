# Umuty Visual Polish Guide

This document captures the current art-direction rules for the four Umuty games so future work stays intentional rather than drifting into generic placeholder visuals.

## Shared Rules

- Prefer bold silhouette over micro-detail.
- Avoid flat fills as the dominant look; every screen should have background depth, lighting, surface texture, and readable foreground contrast.
- Use shared premium canvas helpers for code-drawn scenes:
- `draw_vertical_gradient`
- `draw_radial_glow`
- `draw_fine_noise`
- `draw_neon_panel`
- `draw_floor_grid`
- `draw_light_beams`
- `draw_letterbox_vignette`
- `draw_depth_particles`
- `draw_gloss_sweep`
- `draw_corner_brackets`
- `draw_comic_burst`
- `draw_premium_coin`
- `draw_action_trails`
- `draw_halftone_field`
- `draw_star_sparkle`
- `draw_holo_billboard`
- `draw_confetti_stream`
- `draw_speed_lines`
- `draw_parallax_silhouette`
- `draw_sticker_bomb`
- `draw_marquee_lights`
- `draw_neon_rain`
- Keep UI, arena dressing, props, and rewards inside a single color family per game theme.
- Use motion and feedback economically but visibly:
- hit-stop feeling
- brief flashes
- panel pulse
- light trail or glow bands
- Keep all source materials repo-owned:
- SVG source sheets in `assets/source/`
- procedural audio source JSON in `audio/source/`
- rendered loops/SFX in `audio/rendered/`

## Current Visual Upgrade Baseline

⚠ **2026-10-31: bu satır bayattı.** `premium_canvas.gd` canlı sekiz oyunda
sıfır referanslı ölçüldü ve `/Volumes/ZA/.umuty-olu/kod/olu_moduller_2026-10-31/`
altına taşındı; tek kullanıcısı arşivdeki `games/Eski/merge-shitpost-market`'ti.
Bugünkü ortak görsel hattı `shared/godot/umuty_engine/scripts/` altındadır
(`ui_kit.gd` · `palet.gd` · `stylize.gd` · `temas_golge.gd` · `value_scale.gd`).
Aşağıdaki asgari ölçüt listesi geçerliliğini koruyor; yalnız yardımcının adresi
değişti.

This is not the final art ceiling. It is the new minimum baseline for avoiding a raw prototype look:
- no full-screen flat color backgrounds
- no completely flat gameplay floor without texture or lighting
- foreground objects should have shadow, outline, or glow
- player characters should read with body, head, trim, and contact shadow
- screen edges should use subtle vignette or lighting falloff
- UI and world should feel like the same game, not separate debug panels

The second May 2026 market-reference pass added a more competitive screenshot layer:
- ambient particles for depth and movement
- glossy sweep passes on panels, roads, boards, platforms, props, and bodies
- premium coin/badge bursts for reward objects
- corner brackets around key play spaces
- speed/action trails for parkour and brawler motion

The 2026-05-11 CC0/audio escalation adds the current "no more flat prototype" baseline:
- vetted Kenney CC0 SFX are wired into the four games for UI, action, win/fail, impact, throw, coin, and merge feedback
- CC0 surface textures are available inside the shared Godot addon and used as low-opacity texture support
- halftone fields, holographic signs, animated confetti, sparkles, and speed lines are now shared primitives
- every game needs a visible foreground/midground/background split before it can be considered screenshot-ready

The 2026-05-18 typography pass adds a second external source family:
- Bungee is bundled for large display/title labels so the games stop reading like default-engine UI
- Fredoka is bundled for bilingual body/status/result labels because Turkish and English text need friendly readability
- both fonts are Google Fonts under SIL Open Font License 1.1 and are tracked in the visual asset manifest as `ofl_1_1`

The next visual leap should be repo-owned bitmap or sprite-sheet production for characters, props, tiles, and store screenshots.

The 2026-05-18 mega-detail pass adds the current cinematic atmosphere baseline:
- parallax silhouettes behind runner, parkour, and chaos stages
- sticker-bomb decal layers so screens feel dressed rather than empty
- neon rain and motion streaks for stronger screenshot energy
- marquee perimeter lights around key play spaces, boards, and arenas
- config-driven stage-count validation now enforces the 360-stage mega-content target and keeps later expansion targets data-driven

## Meme Dash Arena

- Visual sentence: `neon internet junkyard runner`
- Core palette anchors: cyan, acid lime, warning gold, hot pink, charcoal
- World themes:
- `trashwave_boardwalk`
- `glitch_metro`
- `sticker_storm`
- `heat_leak`
- `mono_overdrive`
- `royal_circuit`
- Runtime look goals:
- skyline silhouettes behind the run lane
- lane glow and decal arrows
- stronger runner body/helmet contrast
- obstacle silhouettes readable from a distance

## Merge Meme Market

- Visual sentence: `absurd collectible market shelf with playful merchandising`
- Core palette anchors: paper white, coral orange, cyan, candy pink, lime, ink
- District themes:
- `sticker_strip`
- `reaction_row`
- `chaos_corner`
- `loop_plaza`
- `lag_market`
- `trend_alley`
- `pixel_harbor`
- `late_night_bazaar`
- Runtime look goals:
- board framed like a storefront display
- merge cells feel like products, not plain buttons
- posters, shelf bars, and soft merchandising decals above the board

## Parkour Fail Simulator

- Visual sentence: `stylized rooftop toy-city challenge with heroic fail energy`
- Core palette anchors: deep dusk blue, cyan, pink, gold, lime
- Zone themes:
- `warmup_roofs`
- `billboard_blocks`
- `factory_air`
- `sketch_towers`
- `neon_shafts`
- `metro_frames`
- `storm_rails`
- `final_skyline`
- Runtime look goals:
- strong skyline and horizon glow
- platform tops with readable trim and shadows
- costume-based player palette swaps
- finish flag and fail moments readable in screenshots

## Chaos Street Arena

- Visual sentence: `dirty cartoon brawl box full of readable chaos`
- Core palette anchors: asphalt charcoal, cyan, warning gold, hot pink, orange-red, slime green
- Map themes:
- `corner_market`
- `food_court`
- `apartment_lobby`
- `rooftop_party`
- `tiny_gym`
- `parking_lot`
- `arcade_hall`
- `back_alley_block`
- `office_floor`
- `night_strip`
- Runtime look goals:
- arena floor carries setpiece identity before props even spawn
- props differ by silhouette, not only color
- NPC archetypes read differently at a glance
- lighting and glow bands push mood without hiding gameplay
