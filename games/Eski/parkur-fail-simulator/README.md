# Parkour Fail Simulator

## Public Title

- `Parkour Fail Simulator`

## Concept

Fast-retry platform challenge built around funny but controlled failure states.
The campaign is a modular `360`-stage ladder, not a tiny prototype course.

## V1 Structure

- `18` zones
- `20` stages per zone
- `360` total stages
- Simple run/jump core
- Medal time targets
- Checkpoint-lite stage flow
- Fail camera and retry punch

## First Vertical Slice

- Main menu
- Stage select
- First `5` playable stages
- Instant retry
- Zone/stage progress save
- Medal tracking with best-time save data
- Pack-aware platform generation across the full 360-stage ladder
- Checkpoint-lite respawn flow, fake-finish gags, and zone costume rewards
- Menu-side progress summary, preview detail, and next reward target
- Runtime language toggle: `English` / `Turkish`

## Data Model

- `godot/data/game_config.json`
- `godot/data/stages.json`
- `godot/data/localization.json`
- `godot/data/content_catalog.json`
- `godot/data/asset_manifest.json`
- `godot/scripts/main.gd`

Stage metadata is now generated through repo scripts and includes authored fields such as:
- `lesson_key`
- `checkpoint_index`
- `respawn_grace`
- `fake_finish_index`
- `style_bonus_reward`
- `theme_id`
- `skyline_style`
- `deco_pattern`
- `horizon_glow`
- `music_cue`

## Localization

- Runtime languages: `English`, `Turkish`
- Shared strings: `godot/addons/umuty_core/resources/localization/common.json`
- Game strings: `godot/data/localization.json`

## Current Visual and Audio Pass

- Zone-aware skyline colors and rooftop silhouettes now frame each run
- Platforms now carry stronger trim, shadow, and marker treatment
- Platforms now carry deterministic surface family, atlas decal, and rig tier metadata so each route reads more like an authored obstacle-course setpiece
- Runtime platform surfaces now draw safety pads, billboard planks, vent racks, tape bridges, foam crates, glass tiles, metro panels, stunt mats, rig supports, and decal badges
- Finish gates now use deterministic festival profiles with medal arches, camera flashes, checkpoint crowds, fakeout tape, skyline podiums, and stunt lights
- Runner stunt pose flair now adds speed-run, gap-jump, bounce-flip, drop-scramble, fakeout-recovery, and medal-sprint trail/spotlight families around the active character
- Fail impact setpieces now add dust plumes, sign slaps, foam crashes, glass pings, checkpoint rewinds, and fakeout snaps derived from stage fail style, obstacle pack, checkpoint state, fake-finish state, and setpiece metadata
- Course broadcast/crowd profiles now add camera drones, crowd waves, safety crew, medal jury, fakeout signage, and checkpoint marshals derived from stage position, obstacle pack, checkpoint/fakeout/medal state, danger, and setpiece intensity
- Medal pace/rival ghost profiles now add bronze shadows, silver splits, gold sprints, checkpoint echoes, fakeout decoys, and danger pacers derived from stage position, obstacle pack, medal pressure, checkpoint/fakeout state, danger, zone, and setpiece intensity
- Stunt camera/replay profiles now add drone follow rigs, slowmo panels, checkpoint lenses, fakeout rewind frames, medal chrono pips, and danger zoom boxes derived from stage position, obstacle pack, medal pressure, checkpoint/fakeout state, danger, zone, and setpiece intensity
- Course machinery profiles now add swing cranes, rotor bars, safety nets, bounce lifts, fakeout gates, and medal lasers derived from stage position, obstacle pack, checkpoint/fakeout/medal state, danger, zone, and setpiece intensity
- Stunt venue diorama profiles now add rooftop chase blocks, billboard canyons, factory air rigs, sketch mural towers, metro signal tunnels, and finale skyline stages derived from zone, theme, obstacle pack, checkpoint/fakeout/medal state, danger, and setpiece intensity
- The player now reflects unlocked costume palettes during gameplay
- A dedicated result card and procedural loop music were added to strengthen win/fail readability
- `parkour_venue` now adds three internal-original venue/camera stingers; `68` generated stages use this cue at stage start, and live checkpoint or fake-finish beats route through it to make the diorama feel staged rather than silent background art

## Premium Visual Upgrade Status

- Uses the shared `premium_canvas.gd` helper.
- Parkour stage now has gradient sky, horizon glow, light beams, fine noise, skyline shadows, floor grid texture, platform glow, and stronger vignette.
- Platform identity now layers surface-specific patterning, scaffold supports, rig pips, and atlas-backed decal badges on top of the existing 2.5D course depth.
- Finish festival visuals now replace the simple finish flag with stage-derived banners, medal pips, atlas badges, spotlight/spark effects, and fakeout-aware tape treatment; gameplay smoke verifies `finish_festival_visual_sample` across `60` stage profiles.
- Player rendering now includes contact shadow, body outline, feet, head outline, and costume glow so the character reads better in motion.
- Stunt pose flair now derives six runner spectacle families from obstacle pack, medal pressure, fakeout state, and setpiece metadata; gameplay smoke verifies `stunt_pose_visual_sample` across `72` stage profiles with `658` trail nodes and `max_spotlights: 10`.
- Fail impact profiles now derive six stage-reactive setpiece families from fail style, obstacle pack, checkpoint/fakeout state, setpiece pattern, intensity, zone, near-miss count, and impact position; gameplay smoke verifies `fail_impact_visual_sample` across `96` stage profiles with all `6` families, `2793` total impact nodes, `max_debris: 15`, `35` checkpoint profiles, `42` fakeout profiles, and all `4` fail styles.
- Course broadcast/crowd profiles are smoke-verified through `course_broadcast_visual_sample`; the latest run covered `120` stage profiles, all `6` broadcast families, `2076` props, `3776` spectators, `max_sign_count: 9`, `46` checkpoint profiles, `53` fakeout profiles, `46` medal profiles, and all `6` current zone groups.
- Medal pace/rival ghost profiles are smoke-verified through `medal_pace_ghost_visual_sample`; the latest run covered `120` stage profiles, all `6` ghost families, `7525` total ghost nodes, `max_split_markers: 10`, `46` checkpoint profiles, `53` fakeout profiles, `53` medal profiles, `120` danger profiles, and all `6` current zone groups.
- Stunt camera/replay profiles are smoke-verified through `stunt_camera_replay_visual_sample`; the latest run covered `120` stage profiles, all `6` replay families, `2545` total camera/replay nodes, `1024` replay frames, `max_drone_count: 6`, `46` checkpoint profiles, `53` fakeout profiles, `53` medal profiles, `110` danger profiles, and all `6` current zone groups.
- Course machinery profiles are smoke-verified through `course_machinery_visual_sample`; the latest run covered `120` stage profiles, all `6` machinery families, `4032` total machinery nodes, `464` rotors, `459` crane hooks, `51` safety profiles, `10` bounce lift profiles, `53` fakeout profiles, `53` medal profiles, `110` danger profiles, and all `6` current zone groups.
- Stunt venue diorama profiles are smoke-verified through `stunt_venue_diorama_visual_sample`; the latest run covered `120` stage profiles, all `6` venue families, `5204` total diorama nodes, `1134` landmarks, `1062` trusses, `max_sign_count: 11`, `46` checkpoint profiles, `53` fakeout profiles, `53` medal profiles, `110` danger profiles, all `6` sampled obstacle packs, and all `6` current zone groups.
- The stunt venue diorama now also draws `parkour_venue` audio-visual signatures: broadcast rings, camera/signal towers, and venue cue ticks around checkpoint or fake-finish focus points.
- Stunt objective beacons now draw medal pace pips, checkpoint rings, fake-finish warning bursts, and finish arcs directly over the course so speed/medal/fakeout goals are readable in motion and screenshots.
- Objective momentum now adds split gates, route speed streaks, checkpoint/fake-finish/finish focus lensing, and a course progress rail from live route progress.
- The latest objective-momentum gameplay smoke passed `20` Parkour steps in `0.921s` as part of the four-game `objective_momentum_runtime_final` run.
- Objective interaction guidance now forecasts the next landing sequence with arced route lines, platform-risk colors, drop/narrow warnings, bounce hints, landing shadows, and platform atlas decals.
- The latest objective-interaction gameplay smoke passed `20` Parkour steps in `0.911s` as part of the four-game `objective_interaction_runtime` run.
- Player landing intent now adds a second readability layer focused on the active runner: source/apex/landing guide lines, arrowheads, footfall markers, ghost silhouettes, risk colors, and bounce/drop/swing/narrow platform callouts.
- The latest state-readability gameplay smoke passed `20` Parkour steps in `0.913s` as part of the four-game `state_readability_runtime_v2` run.
- Takeoff and landing choreography now adds speed/danger-aware platform-edge windows, ideal launch bands, timing pips, jump ghosts, airborne tuck arcs, and bounce/drop/swing/narrow/clean recovery body and foot poses.
- The focused `action_choreography_runtime` gameplay smoke passed `20` Parkour steps in `0.901s`.
- Contact consequence now adds edge-balance recovery after near misses, a five-frame fail tumble with impact cracks, and a dedicated checkpoint activation/respawn rebound state tied to live checkpoint events.
- Articulated identity now adds sprint/jump/fail limb chains, outlined joints and shoes, distinct gear silhouettes for all nine costumes, and grounded skid/dust/landing response plus airborne streaks.
- The focused `articulated_identity_runtime` smoke passed `20` Parkour gameplay steps in `0.926s`.
- World physicality now adds progress-parallax foreground trusses, lamps, pads and cables, live hand/grip contact for swing/narrow/drop surfaces, and landing-timer-driven bounce-pad compression.
- The focused `world_physicality_runtime_final` smoke passed `20` Parkour gameplay steps in `0.919s`.
- Expressive follow-through now adds airborne wall scrapes/sparks, two-stage narrow-platform foot planting, and two-hand swing bracing with visible cable tension.
- The focused `expressive_followthrough_runtime_final` smoke passed `20` Parkour steps in `0.927s`.
- Venue population now adds zone weather, danger-scaled safety crews, and two foreground camera cranes that track player route position.
- The focused `weather_population_faces_runtime_final` smoke passed `20` Parkour steps in `0.929s`.
