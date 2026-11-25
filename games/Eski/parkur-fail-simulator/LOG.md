# Parkur Fail Simulator Development Log

## Logging Standard

Each entry must document:

- Exact time and timezone
- Decision context
- Concrete actions
- Commands and outcome summary
- Files changed
- Risks and assumptions
- Explicit next step

## [2026-06-15 11:01:37 +03] Stunt venue diorama sprint: stage-scale parkour set identity

### Summary
- Added deterministic stunt venue diorama profiles derived from zone, theme, stage position, obstacle pack, checkpoint state, fake-finish state, medal focus, danger level, setpiece pattern, setpiece intensity, and atlas seed.
- Added six internally original venue families: rooftop chase block, billboard canyon, factory air rig, sketch mural towers, metro signal tunnel, and finale skyline stage.
- Added runtime drawing for stage-reactive parallax trusses, landmark blocks, holo billboards, factory ducts/fans, sketch mural strokes, metro signal panels, finale skyline spotlights, crowd decks, checkpoint beacons, fakeout burst tape, perspective rails, and atlas badges behind the active obstacle course.
- Added `stunt_venue_diorama_visual_sample` to gameplay smoke so family variety, diorama node density, landmark/truss/sign density, checkpoint/fakeout/medal/danger coverage, pack coverage, and zone coverage are verified.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_stunt_venue_diorama_scene_smoke.json --timeout 90`
  - Result: Parkour passed in `0.764s`; headless quit reported the existing Godot resource cleanup warning only.
- `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_stunt_venue_diorama_gameplay_smoke.json --timeout 120 --label parkour_stunt_venue_diorama_runtime`
  - Result: Parkour passed `20/20` in `0.937s`.
  - Detail: `stunt_venue_diorama_visual_sample` reported `family_count: 6`, `families: [billboard_canyon, factory_air_rig, finale_skyline_stage, metro_signal_tunnel, rooftop_chase_block, sketch_mural_towers]`, `sample_count: 120`, `total_nodes: 5204`, `total_landmarks: 1134`, `total_trusses: 1062`, `max_sign_count: 11`, `checkpoint_profiles: 46`, `fakeout_profiles: 53`, `medal_profiles: 53`, `danger_profiles: 110`, `pack_count: 6`, and `zone_count: 6`.
- `python3 scripts/validate_repo.py`
  - Result: passed for 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed for all four games in structural mode.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.
- `git diff --check`
  - Result: passed with no whitespace errors.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`

### Risks and assumptions
- All stunt venue diorama visuals are repo-authored Godot runtime drawing with the existing internal Parkour production atlas; no competitor obstacle-course backgrounds, set dressing, 3D models, course layouts, screenshots, UI, sounds, logos, store text, or marketplace assets were imported.
- The pass gives Parkour stronger stage-scale identity and store screenshot density, but final store quality still needs live screenshot readability review through dense venue/machinery/replay/ghost/broadcast scenes plus physical Android FPS/RAM/thermal evidence.
- This is a visual/world-building layer behind the existing playable platforms; it does not add new collision-grade map geometry.

### Next step
- Continue raising the four-game production bar with real content systems: next priority is either Merge board/shop spectacle density or Chaos 3D sandbox play-space depth, followed by stronger audio-reactive hooks and mobile performance evidence.

## [2026-06-15 02:22:32 +03] Course machinery sprint: obstacle-show equipment layer

### Summary
- Added deterministic course machinery profiles derived from stage position, obstacle pack, checkpoint state, fake-finish state, medal focus, danger level, setpiece pattern, setpiece intensity, zone, and theme metadata.
- Added six internally original machinery families: swing crane, rotor bar, safety net, bounce lift, fakeout gate, and medal laser.
- Added runtime drawing for mast rigs, crane arms, swinging hooks, rotor blades, safety net mesh, fakeout gates, bounce lift pistons, medal lasers, route beams, atlas badges, and danger/medal color treatment over the 2.5D course.
- Added `course_machinery_visual_sample` to gameplay smoke so family variety, machinery node density, rotor coverage, crane coverage, safety coverage, lift coverage, fakeout coverage, medal coverage, danger coverage, and zone coverage are verified.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_course_machinery_scene_smoke.json --timeout 90`
  - Result: Parkour passed in `0.694s`; headless quit reported the existing Godot resource cleanup warning only.
- `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_course_machinery_gameplay_smoke.json --timeout 120 --label parkour_course_machinery_runtime`
  - Result: Parkour passed `19/19` in `0.942s`.
  - Detail: `course_machinery_visual_sample` reported `family_count: 6`, `families: [bounce_lift, fakeout_gate, medal_laser, rotor_bar, safety_net, swing_crane]`, `sample_count: 120`, `total_nodes: 4032`, `total_rotors: 464`, `total_cranes: 459`, `safety_profiles: 51`, `lift_profiles: 10`, `fakeout_profiles: 53`, `medal_profiles: 53`, `danger_profiles: 110`, and `zone_count: 6`.
- `python3 scripts/validate_repo.py`
  - Result: passed for 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed for all four games in structural mode.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.
- `git diff --check`
  - Result: passed with no whitespace errors.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`

### Risks and assumptions
- All course machinery visuals are repo-authored Godot runtime drawing with the existing internal Parkour production atlas; no competitor obstacle-course machinery, prop art, course layouts, screenshots, UI, sounds, logos, store text, or marketplace assets were imported.
- Headless smoke verifies profile coverage and runtime linkage, but final store quality still needs live screenshot readability review through dense machinery/replay/ghost/broadcast scenes plus physical Android FPS/RAM/thermal evidence.
- This makes the obstacle course read more like staged equipment, but it does not yet add collision-grade machinery physics beyond the existing platform obstacle mechanics.

### Next step
- Add live course-machinery readability probes through dense stages, then tune fail/near-miss audio cadence and capture physical Android performance evidence.

## [2026-06-14 18:36:06 +03] Stunt camera replay sprint: visible replay drama

### Summary
- Added deterministic stunt camera/replay profiles derived from stage position, obstacle pack, checkpoint state, fake-finish state, medal focus, medal targets, danger level, setpiece pattern, setpiece intensity, zone, and theme metadata.
- Added six internally original replay families: drone follow, slowmo panel, checkpoint lens, fakeout rewind, medal chrono, and danger zoom.
- Added runtime drawing for replay-strip timelines, camera frame cards, drone silhouettes, prop arcs, follow lines, lens arcs, checkpoint bars, fakeout rewind slashes, medal chrono pips, danger zoom boxes, and atlas badges over the live 2.5D course.
- Added `stunt_camera_replay_visual_sample` to gameplay smoke so family variety, replay node density, frame coverage, drone coverage, checkpoint coverage, fakeout coverage, medal coverage, danger coverage, and zone coverage are verified.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_stunt_camera_replay_scene_smoke.json`
  - Result: Parkour passed in `0.686s`; headless quit reported the existing Godot resource cleanup warning only.
- `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_stunt_camera_replay_gameplay_smoke.json`
  - Result: Parkour passed `18/18` in `0.941s`.
  - Detail: `stunt_camera_replay_visual_sample` reported `family_count: 6`, `families: [checkpoint_lens, danger_zoom, drone_follow, fakeout_rewind, medal_chrono, slowmo_panel]`, `sample_count: 120`, `total_nodes: 2545`, `total_frames: 1024`, `max_drone_count: 6`, `checkpoint_profiles: 46`, `fakeout_profiles: 53`, `medal_profiles: 53`, `danger_profiles: 110`, and `zone_count: 6`.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- All stunt camera/replay visuals are repo-authored Godot runtime drawing with the existing internal Parkour production atlas; no competitor replay UI, drone art, racing camera overlays, obstacle art, course layouts, screenshots, sounds, logos, store text, or marketplace assets were imported.
- Headless smoke verifies profile coverage and runtime linkage, but final store quality still needs live screenshot readability review through dense replay/ghost/broadcast scenes and physical Android FPS/RAM/thermal evidence.
- This adds stronger replay drama and route readability, but it does not yet replace the procedural runner with a full authored skeletal/sprite-sheet animation system.

### Next step
- Add live replay-camera readability probes through dense route stages, then tune fail/near-miss audio cadence and capture physical Android performance evidence.

## [2026-06-14 13:06:44 +03] Medal pace/rival ghost sprint: visible medal pressure

### Summary
- Added deterministic medal pace/rival ghost profiles derived from stage position, obstacle pack, checkpoint state, fake-finish state, medal focus, medal targets, danger level, setpiece pattern, setpiece intensity, zone, and theme metadata.
- Added six internally original ghost families: bronze shadow, silver split, gold sprint, checkpoint echo, fakeout decoy, and danger pacer.
- Added runtime drawing for translucent rival runners, pace ribbons, split marker beams, checkpoint echo rings, fakeout decoy slashes, gold medal pips, danger pacer arcs, and atlas badges over the live 2.5D course.
- Added `medal_pace_ghost_visual_sample` to gameplay smoke so family variety, ghost node density, split marker coverage, checkpoint coverage, fakeout coverage, medal coverage, danger coverage, and zone coverage are verified.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_medal_pace_ghost_scene_smoke.json`
  - Result: Parkour passed in `0.691s`; headless quit reported the existing Godot resource cleanup warning only.
- `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_medal_pace_ghost_gameplay_smoke.json`
  - Result: Parkour passed `17/17` in `0.973s`.
  - Detail: `medal_pace_ghost_visual_sample` reported `family_count: 6`, `families: [bronze_shadow, checkpoint_echo, danger_pacer, fakeout_decoy, gold_sprint, silver_split]`, `sample_count: 120`, `total_nodes: 7525`, `max_split_markers: 10`, `checkpoint_profiles: 46`, `fakeout_profiles: 53`, `medal_profiles: 53`, `danger_profiles: 120`, and `zone_count: 6`.
- `python3 scripts/validate_repo.py`
  - Result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- All medal pace/rival ghost visuals are repo-authored Godot runtime drawing with the existing internal Parkour production atlas; no competitor runner ghosts, racing UI, obstacle art, course layouts, screenshots, sounds, logos, store text, or marketplace assets were imported.
- Headless smoke verifies profile coverage and runtime linkage, but final store quality still needs live screenshot readability review through dense ghost/broadcast scenes and physical Android FPS/RAM/thermal evidence.
- This adds stronger medal pressure and route readability, but it does not yet replace the procedural runner with a full authored skeletal/sprite-sheet animation system.

### Next step
- Add live medal-route readability probes through dense ghost/broadcast stages, then tune fail/near-miss audio cadence and capture physical Android performance evidence.

## [2026-06-14 08:02:22 +03] Course broadcast/crowd sprint: staged obstacle-show density

### Summary
- Added deterministic course broadcast/crowd profiles derived from stage position, obstacle pack, checkpoint state, fake-finish state, medal focus, route danger, setpiece pattern, setpiece intensity, zone, and theme metadata.
- Added six internally original broadcast families: crowd wave, camera drone, safety crew, medal jury, fakeout signage, and checkpoint marshals.
- Added runtime course-side drawing for spectator rows, holo boards, drone cameras, safety crew, jury tables, fakeout tape boards, checkpoint flags/marshals, atlas badges, and broadcast props around the 2.5D route.
- Added `course_broadcast_visual_sample` to gameplay smoke so family variety, prop density, spectator/sign coverage, checkpoint coverage, fakeout coverage, medal coverage, and zone coverage are verified.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_course_broadcast_scene_smoke.json --timeout 90`
  - Result: Parkour passed in `0.655s`.
- `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_course_broadcast_gameplay_smoke.json --timeout 230 --label parkour_course_broadcast_runtime`
  - Result: Parkour passed `16/16` in `0.853s`.
  - Detail: `course_broadcast_visual_sample` reported `family_count: 6`, `families: [camera_drone, checkpoint_marshals, crowd_wave, fakeout_signage, medal_jury, safety_crew]`, `sample_count: 120`, `total_props: 2076`, `total_spectators: 3776`, `max_sign_count: 9`, `checkpoint_profiles: 46`, `fakeout_profiles: 53`, `medal_profiles: 46`, and `zone_count: 6`.
- `python3 scripts/validate_repo.py`
  - Result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- All course broadcast/crowd visuals are repo-authored Godot runtime drawing with the existing internal Parkour production atlas; no competitor obstacle-course crowds, drone art, signage, course layouts, UI, screenshots, sounds, logos, store text, or marketplace assets were imported.
- Headless smoke verifies profile coverage and runtime linkage, but final store quality still needs live screenshot readability review, stronger fail/near-miss audio cadence, and physical Android FPS/RAM/thermal evidence.
- This improves course staging and screenshot density, but does not yet replace the code-rig runner with a full authored skeletal or sprite-sheet animation system.

### Next step
- Add longer medal-speed traversal coverage through dense broadcast/crowd scenes, then tune route audio cadence and capture live mobile performance evidence.

## [2026-06-14 01:12:36 +03] Fail impact setpiece sprint: stage-reactive crash identity

### Summary
- Added deterministic fail impact profiles derived from fail style, obstacle pack, checkpoint state, fake-finish state, setpiece pattern, setpiece intensity, zone, near-miss count, and impact position.
- Added six internally original fail impact families: dust plume, sign slap, foam crash, glass ping, checkpoint rewind, and fakeout snap.
- Expanded runtime fail feedback with family-specific debris, skids, rings, foam pads, glass shards, tape snaps, checkpoint rewind arrows, sign boards, atlas decals, and persistent impact pips on fail gallery cards.
- Added `fail_impact_visual_sample` to gameplay smoke so family variety, node density, debris range, checkpoint coverage, fakeout coverage, and all fail-style coverage are verified.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_fail_impact_scene_smoke.json --timeout 90` -> Parkour passed in `0.655s`.
- `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_fail_impact_gameplay_smoke.json --timeout 210 --label parkour_fail_impact_runtime` -> Parkour passed `15/15`; detailed report showed `fail_impact_visual_sample` with `family_count: 6`, `families: [checkpoint_rewind, dust_plume, fakeout_snap, foam_crash, glass_ping, sign_slap]`, `sample_count: 96`, `total_impact_nodes: 2793`, `max_debris: 15`, `checkpoint_profiles: 35`, `fakeout_profiles: 42`, `style_count: 4`, and `styles: [bonk, dust, slide, spin]`.
- `python3 scripts/validate_repo.py` -> passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py` -> regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- All fail impact visuals are repo-authored Godot runtime drawing with the existing internal Parkour production atlas; no competitor obstacle art, fail animations, course layouts, UI, screenshots, sounds, logos, store text, or marketplace assets were imported.
- Headless smoke verifies profile coverage and runtime linkage, but final store quality still needs live screenshot readability review, richer fail/near-miss audio cadence, and physical Android FPS/RAM/thermal evidence.
- This improves fail-result spectacle, but does not yet replace the code-rig runner with a full authored skeletal or sprite-sheet animation system.

### Next step
- Add longer medal-speed traversal coverage with fail/near-miss audio cadence, then capture live mobile screenshot and performance evidence.

## [2026-06-13 19:25:01 +03] Stunt pose flair sprint: runner spectacle and medal/fakeout pose trails

### Summary
- Added deterministic stunt pose profiles derived from obstacle pack, setpiece pattern, setpiece intensity, zone, medal pressure, and fakeout state.
- Added six internally original runner spectacle families: speed run, gap jump, bounce flip, drop scramble, fakeout recovery, and medal sprint.
- Added runtime runner flair that draws trail nodes, spotlights, family color treatment, bounce arcs, drop slashes, fakeout tape, medal pips, and atlas badges around the active character.
- Added `stunt_pose_visual_sample` to gameplay smoke so stunt family variety, trail-node density, spotlight range, medal profile coverage, and fakeout coverage are verified.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_stunt_pose_scene_smoke.json --timeout 90` -> Parkour passed in `0.907s`.
- `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_stunt_pose_gameplay_smoke_v2.json --timeout 190 --label parkour_stunt_pose_runtime_v2` -> Parkour passed `14/14`; detailed report showed `stunt_pose_visual_sample` with `family_count: 6`, `families: [bounce_flip, drop_scramble, fakeout_recovery, gap_jump, medal_sprint, speed_run]`, `sample_count: 72`, `total_trail_nodes: 658`, `max_spotlights: 10`, `medal_profiles: 72`, and `fakeout_profiles: 12`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- All stunt pose flair visuals are repo-authored Godot runtime drawing with the existing internal Parkour production atlas; no competitor runner animation, obstacle art, UI, screenshots, sounds, logos, store text, or marketplace assets were imported.
- Headless smoke verifies profile variety and runtime linkage, but final readability still needs live screenshot review and physical mobile FPS/RAM/thermal evidence.
- This improves character spectacle but does not yet replace the code-rig runner with full authored skeletal/sprite-sheet animation.

### Next step
- Add longer medal-speed and multi-platform traversal coverage, then capture live mobile readability/performance evidence for the stunt pose flair layer.

## [2026-06-13 18:58:29 +03] Finish festival sprint: medal gates and fakeout-aware finish spectacle

### Summary
- Added deterministic finish festival profiles derived from zone, obstacle pack, setpiece pattern, setpiece intensity, checkpoint state, fake-finish state, and medal targets.
- Added six internally original finish families: medal arch, camera flash, checkpoint crowd, fakeout tape, skyline podium, and stunt lights.
- Replaced the simple finish flag with festival banners, medal pips, atlas badges, spotlight/spark effects, fakeout tape treatment, podium blocks, and family-specific gate decoration.
- Added `finish_festival_visual_sample` to gameplay smoke so finish family variety, gate density, medal-tier data, and fakeout profile coverage are verified.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_finish_festival_scene_smoke.json --timeout 90` -> Parkour passed in `1.081s`.
- `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_finish_festival_gameplay_smoke.json --timeout 170 --label parkour_finish_festival_runtime` -> Parkour passed `13/13`; detailed report showed `finish_festival_visual_sample` with `family_count: 6`, `families: [camera_flash, checkpoint_crowd, fakeout_tape, medal_arch, skyline_podium, stunt_lights]`, `sample_count: 60`, `total_gates: 416`, `fakeout_profiles: 15`, and `medal_peak: 3`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- All finish festival visuals are repo-authored Godot runtime drawing with the existing internal Parkour production atlas; no competitor obstacle art, finish-line art, UI, screenshots, sounds, logos, store text, or marketplace assets were imported.
- This improves finish-line spectacle, but final store quality still needs richer fail/near-miss pose sheets, longer medal-speed traversal, and physical mobile performance/feel evidence.

### Next step
- Add richer fail/near-miss pose variation and longer medal-speed traversal coverage.

## [2026-06-13 10:00:21 +03] Parkour platform identity sprint: surface families and rig decals

### Summary
- Added deterministic visual identity metadata to every platform: `surface_family`, `surface_index`, `decal_cell`, and `rig_tier`.
- Added runtime platform surface treatments for safety pads, billboard planks, vent racks, tape bridges, foam crates, glass tiles, metro panels, and stunt mats.
- Added scaffold supports, cross-bracing, rig pips, and atlas-backed decal badges over the existing 2.5D platform depth so obstacle pieces read less like flat rectangles.
- Added `platform_identity_visual_sample` to gameplay smoke so active platforms must carry identity metadata and enough visual-family variety.
- Updated README, competitive audit, roadmap, QA notes, and kept store-ready validation current.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_platform_identity_scene_smoke.json --timeout 90` -> passed in `1.068s`.
- `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_platform_identity_gameplay_smoke.json --timeout 150 --label parkour_platform_identity_runtime` -> passed `12/12`; detailed report showed `platform_identity_visual_sample` with `decorated_platforms: 9`, `family_count: 3`, `families: [safety_pad, tape_bridge, billboard_plank]`, `decal_min: 86`, `decal_max: 135`, and `rig_peak: 4`.
- `python3 scripts/validate_repo.py` -> passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py` -> regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This is repo-owned Godot runtime drawing plus the existing internal Parkour production atlas; no competitor obstacle art, course layouts, screenshots, UI, sounds, logos, store text, or marketplace assets were imported.
- Platform identity makes the route visually denser, but Parkour still needs longer medal-speed traversal playtests and stronger fail/near-miss pose variation before it can be considered store-ready.

### Next step
- Build longer natural route traversal coverage, then add richer near-miss/fail pose sheets and route-specific celebration/audio cadence.

## [2026-06-12 22:05:23 +03] Parkour danger/fail-spectacle sprint: near-miss style and fail ghost

### Summary
- Added gameplay-derived `hazard_family`, `danger_level`, and one-shot near-miss state to Parkour platforms.
- Added near-miss detection for edge-skims and high-risk drop/swing/narrow hazards; near misses now award run-style points, flash/haptic feedback, and visible burst/coin feedback.
- Added route danger meter, per-platform hazard beacons, and a fail ghost replay that briefly shows the last fail position after returning to menu.
- Fail gallery entries now store `near_miss` and `style_points`, so fail-comedy replay context includes risk/style information.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_danger_setpiece_scene_smoke.json --timeout 90` -> passed in `1.212s`.
- `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_danger_setpiece_gameplay_smoke.json --timeout 150 --label parkour_danger_setpiece_runtime` -> passed `11/11`; detailed report included `near_miss_style_sample` with `after_count: 1`, `after_style: 10`, `kind: air_fan`, plus gap jump, obstacle motion, quick retry, and fail-result coverage.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This is repo-owned Godot primitive/runtime drawing plus the existing internal Parkour production atlas; no competitor obstacle art, 3D models, screenshots, UI, sounds, map layouts, logos, or store text were imported.
- The near-miss thresholds are smoke-proven and readable, but longer physical-device playtests are still needed to tune edge forgiveness, haptics, and visual density.

### Next step
- Add authored landing/fail/near-miss pose variation and longer medal-speed route playtests on Android after the next production slice.

## [2026-06-04 17:05:44 +03] Real production sprint: story briefing and route marker runtime pass

### What Was Done
Completed a real production sprint after the "10 meaningful tasks before test" rule was set.

Parkour-specific changes:
- enriched all `360` Parkour Fail Simulator stages with story beat, setpiece hook, visual hook, playtest focus, production slice, and brief audio stinger metadata
- connected stage briefing metadata to active gameplay info and stage preview details
- added runtime route/setpiece markers driven by per-stage `setpiece_hook` and `visual_hook`
- improved the visual read of authored route identity without changing the existing platform solver, medal, checkpoint, fake-finish, or save systems

Shared/content changes from this sprint:
- added `scripts/enrich_stage_briefings.py`
- enriched all four games, `1440` stages total, with `10080` new stage-content fields
- updated `docs/QA_TESTING.md` with the latest clean full-QA run

### Commands Run
- `python3 scripts/enrich_stage_briefings.py`
  - Result: Parkour `2520` stage fields enriched; all four games `10080` fields enriched.
- `python3 -m py_compile scripts/enrich_stage_briefings.py scripts/run_all_qa.py scripts/run_gameplay_smoke.py scripts/run_godot_scene_smoke.py`
  - Result: passed.
- `python3 scripts/validate_repo.py`
  - Result: passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena parkur-fail-simulator chaos-street-arena --output /tmp/umuty_real_production_fix_gameplay/summary.json --timeout 90 --label=real_production_fix`
  - Result: passed for Meme, Parkour, and Chaos after explicit GDScript integer typing fixes.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_real_production_10_full_qa_fixed --scene-timeout 60 --gameplay-timeout 90 --label=real_production_10_fixed`
  - Result: passed. Repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed.

### Files Changed
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/enrich_stage_briefings.py`
- `docs/QA_TESTING.md`
- this `LOG.md`

### Rationale
Parkour needed more authored stage identity and better visual guidance. The new metadata gives every stage a story/setpiece/focus label, and the runtime route markers make those hooks visible in the playfield.

### Risks And Assumptions
- Markers are visual guidance only; deeper ghost replay is still needed.
- Story fields are original and store-safe; they do not reference real memes, brands, people, or copyrighted characters.
- Further work should connect fail gallery cards to saved fail moments and medals.

### Explicit Next Step
Add a fail gallery/ghost card system that records fail style, zone, time, and best medal as a collectible visual panel.

## [2026-06-04 16:39:17 +03] Filtered QA smoke tooling added

### What Was Done
Added optional game filtering to the shared Godot smoke runners so Parkour Fail Simulator can be validated alone or inside a targeted subset without running every game each time.

Changes:
- `scripts/run_gameplay_smoke.py` now accepts `--games` with space-separated or comma-separated game slugs
- `scripts/run_godot_scene_smoke.py` now accepts the same `--games` filter
- `scripts/run_all_qa.py` forwards `--games` to scene and gameplay smoke while keeping global validator/tooling/store checks active
- unknown slugs fail fast with a list of known game slugs
- duplicate slugs are ignored while preserving requested order

### Commands Run
- `python3 -m py_compile scripts/run_all_qa.py scripts/run_gameplay_smoke.py scripts/run_godot_scene_smoke.py`
  - Result: passed after fixing an indentation issue introduced during the first edit.
- `python3 scripts/validate_repo.py`
  - Result: passed.
- `python3 scripts/run_godot_scene_smoke.py --output /tmp/umuty_filtered_tooling_scene_all.json --timeout 30`
  - Result: all four games passed.
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_filtered_tooling_gameplay_all/summary.json --timeout 60 --label=filtered_tooling_all`
  - Result: all four games passed. Meme `7` steps, Merge `7` steps, Parkour `10` steps, Chaos `8` steps.
- `python3 scripts/run_all_qa.py --games merge-shitpost-market --output-dir /tmp/umuty_filtered_full_qa_merge --scene-timeout 30 --gameplay-timeout 60 --label=filtered_full_qa_merge`
  - Result: passed; global checks ran and Godot scene/gameplay smoke was filtered to Merge.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_filtered_full_qa_all --scene-timeout 30 --gameplay-timeout 60 --label=filtered_full_qa_all`
  - Result: passed; default all-game behavior remains intact.

### Files Changed
- `scripts/run_all_qa.py`
- `scripts/run_gameplay_smoke.py`
- `scripts/run_godot_scene_smoke.py`
- this `LOG.md`

### Rationale
Targeted smoke runs make it faster to validate Parkour movement or retry changes while keeping the full all-game gate available for shared or release-sensitive work.

### Risks And Assumptions
- The filter only changes which projects are launched; it does not relax the smoke assertions inside each game.
- Full all-game smoke was rerun to prove the default behavior remains intact.

### Explicit Next Step
Use `--games parkur-fail-simulator` for quick Parkour-only iteration, then run the full all-game smoke before treating shared changes as stable.

## [2026-05-27 01:54:33 +03] GitHub single-source strategy adopted for Parkour Fail Simulator

### What Was Done
Moved the storage strategy away from unreliable external disks and toward one online source under the existing GitHub repository.

Actions:
- kept `/Users/macbook/Documents/New project` as the active verified local workspace
- selected `https://github.com/UmutAmal/Umut` as the single online source of truth
- documented the repo-versus-release split in `docs/SINGLE_SOURCE_OF_TRUTH.md`
- tightened `.gitignore` so Godot cache, Android build output, iOS build output, APK/AAB/IPA packages, and release bundles do not accidentally enter Git history
- added `scripts/check_single_source_ready.py` to fail if GitHub source candidates include generated build/cache paths or files at GitHub's 100 MB hard limit
- verified the current source candidate set with the new checker

### Commands Run
- `git ls-files --cached --others --exclude-standard`
- `git check-ignore -v ...`
- `python3 -m py_compile scripts/check_single_source_ready.py`
- `python3 scripts/check_single_source_ready.py`

### Outcome
The single-source readiness check passed with `805` GitHub source candidates. Large local build products remain local/generated and should be published through GitHub Releases only when needed.

### Files Changed
- `.gitignore`
- `docs/SINGLE_SOURCE_OF_TRUTH.md`
- `scripts/check_single_source_ready.py`
- this `LOG.md`

### Risks And Assumptions
GitHub is the single online source, but generated build caches are intentionally not normal Git source. Build packages must be regenerated or attached to GitHub Releases with checksums.

### Explicit Next Step
Before any push, run `python3 scripts/check_single_source_ready.py`, then commit and push source files to `origin`.

## [2026-05-27 01:24:17 +03] External relocation repair attempt for Parkour Fail Simulator

### What Was Done
Attempted to validate and repair the manual external copy from `/Users/macbook/Documents/New project` to `/Volumes/ZA/Umuty` without deleting the whole destination.

Actions:
- confirmed the old source path exists and remains the authority
- confirmed `/Volumes/ZA/Umuty` initially existed on an APFS external volume
- added `scripts/repair_workspace_copy.py` to preserve matching destination files, replace unreadable or SHA-256 mismatched files, prune extras, and run repeated byte-level verification
- strengthened `scripts/relocate_workspace.py` with parallel digest/copy support for future verified relocations
- ran the repair workflow against `/Volumes/ZA/Umuty`
- detected thousands of destination read failures inside copied Android build artifacts
- removed only target-side corrupted `godot/android/build` trees for replacement attempts
- attempted targeted rebuild-copy with `rsync` and `cp -R`
- stopped before switching the active workspace because `/Volumes/ZA` began returning write and metadata I/O errors even for fresh test paths

### Commands Run
- `python3 -m py_compile scripts/repair_workspace_copy.py`
- `python3 -u scripts/repair_workspace_copy.py --source "/Users/macbook/Documents/New project" --destination "/Volumes/ZA/Umuty" --workers 8 --repair-passes 3 --verify-rounds 10 --prune-extra`
- `rm -rf "/Volumes/ZA/Umuty/games/parkur-fail-simulator/godot/android/build" ...`
- `rsync -a --delete "/Users/macbook/Documents/New project/games/parkur-fail-simulator/godot/android/build/" "/Volumes/ZA/Umuty/games/parkur-fail-simulator/godot/android/build/"`
- `COPYFILE_DISABLE=1 cp -R ...`
- `diskutil verifyVolume "/Volumes/ZA"`

### Outcome
Relocation was not accepted. The new path failed byte-safe verification and repair could not complete because `/Volumes/ZA` returned `Input/output error` and `Invalid argument` during ordinary write/read operations. Work must continue from the old source until a destination passes repeated byte-level verification.

### Files Changed
- `scripts/repair_workspace_copy.py`
- `scripts/relocate_workspace.py`
- this `LOG.md`

### Risks And Assumptions
The existing `/Volumes/ZA/Umuty` copy is not trusted as a source of truth. The old internal workspace remains the only verified working source.

### Explicit Next Step
Do not move active development to `/Volumes/ZA/Umuty` until the volume can create/read fresh files and the repair script completes all verification rounds successfully.

## [2026-05-21 00:54:18 +03] Platform refresh completed for Parkour Fail Simulator

### What Was Done
Refreshed the mobile platform evidence after disk was freed and the Xcode iOS runtime blocker was cleared.

Changes:
- checked `/Applications` for old Xcode copies; only `/Applications/Xcode.app` existed, so no old Xcode app was deleted
- removed the unusable duplicate iOS `26.5` runtime entry with `xcrun simctl runtime delete`
- installed the clean iOS `26.5` simulator runtime with `xcodebuild -downloadPlatform iOS`
- regenerated iOS Xcode projects for all four games
- regenerated Android APKs for all four games
- classified simulator build failures as `ios_simulator_architecture_mismatch` and `ios_simulator_link_failure`
- refreshed the store-ready status board

### Commands Run
- `xcrun simctl runtime delete 5D6CA5A0-3277-4A9C-AAA8-FC812E34152D && xcrun simctl delete unavailable || true`
- `xcodebuild -downloadPlatform iOS`
- `python3 scripts/run_mobile_export_smoke.py --platform ios --output-dir /tmp/umuty_mobile_export_smoke_after_ios_runtime_fix`
- `python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/ios --output-dir /tmp/umuty_ios_xcode_build_smoke_after_runtime_install`
- `python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/ios --output-dir /tmp/umuty_ios_simulator_build_probe_after_runtime_install_classified --destination 'generic/platform=iOS Simulator' --allow-blocked`
- `python3 scripts/run_mobile_export_smoke.py --platform android --output-dir /tmp/umuty_mobile_export_smoke_after_android_refresh`
- `python3 scripts/run_appium_android_launch_smoke.py --serial emulator-5554 --apk-dir /tmp/umuty_mobile_export_smoke_after_android_refresh/android --output-dir /tmp/umuty_appium_android_launch_smoke_after_android_refresh`
- `python3 scripts/run_android_performance_smoke.py --serial emulator-5554 --apk-dir /tmp/umuty_mobile_export_smoke_after_android_refresh/android --output-dir /tmp/umuty_android_performance_smoke_after_android_refresh --sample-seconds 8`
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_after_platform_refresh --label=after_platform_refresh_full_qa --scene-timeout 180 --gameplay-timeout 120`
- `python3 scripts/generate_store_ready_status.py`

### Parkour Result Snapshot
- Android APK: `/tmp/umuty_mobile_export_smoke_after_android_refresh/android/parkur-fail-simulator-debug.apk`, `79,416,516` bytes
- Android launch smoke: passed
- Android performance smoke: passed, launch PSS `98.6 MB`, short-frame warning remains
- iOS Xcode project export: passed, `30` files
- iOS device-destination Xcode build probe: passed
- iOS simulator-destination probe: blocked as expected by simulator architecture/link limitations
- Full QA: passed, `6` steps passed, `0` failures

### Files Changed
- `scripts/run_ios_xcode_build_smoke.py`
- `scripts/generate_store_ready_status.py`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- The previous iOS blocker was environmental, not a game bug; installing the matching iOS runtime proved device-destination Xcode builds now compile.
- Android evidence had to be regenerated because `/tmp` export artifacts were cleared.

### Risks and Assumptions
- iOS signing still uses placeholder Team ID settings; real store release still needs Apple Developer signing and signed real-device/archive validation.
- Android performance smoke is still a short launch sample, not a long gameplay jank/FPS trace.

### Next Step
- Configure real Apple signing or continue with live gameplay screenshot/long-performance capture while keeping the store-ready status board updated.

## [2026-05-20 12:02:18 +03] Store-ready status board generated for Parkour Fail Simulator

### What Was Done
Generated a repo-local store-readiness status board that summarizes Parkour Fail Simulator alongside the other three Umuty games.

Changes:
- added `scripts/generate_store_ready_status.py`
- generated `store/STORE_READY_STATUS.md`
- generated `store/store_ready_status.json`
- fixed the status classifier so iOS reports with `blocked > 0` show as `blocked`, not `passed`
- updated store and setup documentation to point at the status board

### Commands Run
- `python3 scripts/generate_store_ready_status.py`
- Result summary: generated the Markdown and JSON status board; iOS device and simulator probes are correctly marked `blocked`.

### Parkour Status Snapshot
- Stages: `360`
- Store screenshots: `24`
- Store listing assets: `4`
- Android APK bytes: `79,416,492`
- iOS Xcode project exists: `true`
- Store-ready status: `not_store_ready`

### Files Changed
- `scripts/generate_store_ready_status.py`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `store/README.md`
- `docs/REPO_SETUP.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Store-readiness now has enough moving parts that a single status board is safer than relying on scattered logs.
- The board separates passed automation from manual/account/device blockers.

### Risks and Assumptions
- The board reads latest known `/tmp` QA artifacts; regenerate after each new export or platform test.
- Manual store-console work still cannot be completed purely from the repo.

### Next Step
- Use the status board as the next release blocker checklist and clear disk before retrying iOS platform work.

## [2026-05-20 11:39:29 +03] iOS Xcode build probe added for Parkour Fail Simulator

### What Was Done
Added an automated iOS Xcode build probe and ran it against the exported Parkour Fail Simulator Xcode project.

Changes:
- added `scripts/run_ios_xcode_build_smoke.py`
- connected the iOS probe to `scripts/run_all_qa.py` behind `--with-ios-xcode-build`
- classified Xcode/runtime blockers instead of treating them as game-specific failures
- checked XcodeBuildMCP session defaults and simulator availability before falling back to command-line `xcodebuild`
- documented Godot's current iOS simulator export limitation and local Xcode/runtime blockers
- hardened `scripts/validate_store_metadata.py` so normal validation uses fast structural image checks and optional `--deep-images` performs PNG header verification
- reran scene smoke with the normal `120` second timeout after the iOS probe

### Commands Run
- `python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_stable_gradle/ios --output-dir /tmp/umuty_ios_xcode_build_smoke_current`
- Result summary: all four games were classified as `blocked`, not failed; Parkour blockers were `xcode_destination_unavailable` and `xcode_platform_runtime_missing`.
- `python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_stable_gradle/ios --output-dir /tmp/umuty_ios_simulator_build_probe_current --destination 'generic/platform=iOS Simulator' --allow-blocked`
- Result summary: all four games were classified as `blocked`, not failed; Parkour simulator blockers also included `ios_simulator_destination_not_eligible`.
- `python3 scripts/run_godot_scene_smoke.py --output /tmp/umuty_scene_smoke_after_ios_probe_120.json --timeout 120`
- Result summary: all four Godot scenes passed with the normal QA timeout.
- `python3 -m py_compile scripts/validate_store_metadata.py scripts/run_ios_xcode_build_smoke.py scripts/run_all_qa.py && python3 scripts/validate_store_metadata.py`
- Result summary: Python compile checks passed and structural store validation passed for all four games.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_after_ios_probe_docs --label=after_ios_probe_docs_full_qa --scene-timeout 180 --gameplay-timeout 120`
- Result summary: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed with `6` QA steps passed and `0` failures.

### Parkour iOS Probe Result
- Exported project: `/tmp/umuty_mobile_export_smoke_stable_gradle/ios/parkur-fail-simulator-ios.xcodeproj`
- Scheme: `parkur-fail-simulator-ios`
- Device-destination status: `blocked`
- Simulator-destination status: `blocked`
- Reports: `/tmp/umuty_ios_xcode_build_smoke_current/ios_xcode_build_smoke_summary.json`, `/tmp/umuty_ios_simulator_build_probe_current/ios_xcode_build_smoke_summary.json`

### Files Changed
- `scripts/run_ios_xcode_build_smoke.py`
- `scripts/run_all_qa.py`
- `scripts/validate_store_metadata.py`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Store readiness needs iOS build evidence, but current blockers are outside Parkour gameplay code.
- A repeatable blocker report keeps the next iOS step precise: free disk, finish Xcode runtime/platform prerequisites, then retry real-device or supported Apple Silicon validation.

### Risks and Assumptions
- Godot stable documentation currently says iOS simulator export is not supported, so simulator launch should not be treated as the main release path.
- The current Apple Team ID is still a placeholder and cannot prove App Store signing.

### Next Step
- Free disk, install/finish the required Xcode iOS platform runtime if needed, add real Apple Team ID/signing, then rerun the iOS Xcode probe for Parkour Fail Simulator.

## [2026-05-20 11:21:51 +03] Store listing icons and feature graphics generated for Parkour Fail Simulator

### What Was Done
Generated store listing icon and feature graphic candidates for Parkour Fail Simulator and connected them to structural store validation.

Changes:
- added `scripts/generate_store_listing_assets.py`
- expanded `scripts/validate_store_metadata.py` to validate `listing_asset_manifest.json`
- generated App Store icon `1024x1024`
- generated Google Play icon `512x512`
- generated English and Turkish Google Play feature graphics `1024x500`
- updated QA, setup, and store documentation with listing asset commands and caveats

### Commands Run
- `python3 scripts/generate_store_listing_assets.py && python3 scripts/validate_store_metadata.py`
- Result summary: generated store listing icons and feature graphics for `4` games, then passed structural store validation for all four games.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_after_store_listing_asset_logs --label=after_store_listing_asset_logs_full_qa`
- Result summary: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed with `6` QA steps passed and `0` failures.

### Parkour Listing Asset Result
- Manifest: `store/parkur-fail-simulator/listing_asset_manifest.json`
- App Store icon: `store/parkur-fail-simulator/icons/app_store_1024.png`
- Google Play icon: `store/parkur-fail-simulator/icons/google_play_512.png`
- Feature graphics: `store/parkur-fail-simulator/feature_graphic/en.png`, `store/parkur-fail-simulator/feature_graphic/tr.png`
- Provenance: `internal_original`, generated from repo-local Umuty icon and atlas art

### Files Changed
- `scripts/generate_store_listing_assets.py`
- `scripts/validate_store_metadata.py`
- `store/parkur-fail-simulator/icons/`
- `store/parkur-fail-simulator/feature_graphic/`
- `store/parkur-fail-simulator/listing_asset_manifest.json`
- `store/README.md`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour needs upload-ready listing visuals that communicate motion, retry, and slapstick without relying on unsafe meme imagery.
- The listing assets stay generated from original in-repo Umuty art to avoid unsafe third-party brand, meme, or celebrity material.

### Risks and Assumptions
- These are candidate listing assets and still need final human review in real App Store Connect and Google Play Console previews.
- Final live parkour screenshots remain separate from app icons and feature graphics.

### Next Step
- Add live parkour screenshot capture scenes and final manual listing asset approval for Parkour Fail Simulator.

## [2026-05-20 11:14:56 +03] Store screenshot candidates generated for Parkour Fail Simulator

### What Was Done
Generated store screenshot candidates for Parkour Fail Simulator and added screenshot validation to the store metadata gate.

Changes:
- added `scripts/generate_store_screenshots.py`
- expanded `scripts/validate_store_metadata.py` to validate screenshot manifests, image dimensions, RGB mode, file presence, and store font files
- added OFL-licensed Noto Sans font files under `store/fonts/` for correct Turkish text rendering
- generated Parkour screenshots for English and Turkish
- generated Apple iPhone 6.9 inch `1290x2796`, Apple iPad 13 inch `2064x2752`, and Google Play phone `1080x1920` targets
- updated store and QA documentation with screenshot caveats and official size references

### Commands Run
- `python3 scripts/generate_store_metadata.py && python3 scripts/generate_store_screenshots.py && python3 scripts/validate_store_metadata.py`
- Result summary: generated `96` store screenshots across four games and passed structural store validation.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_store_screenshots --label=store_screenshots_full_qa`
- Result summary: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed.

### Parkour Screenshot Result
- Screenshot manifest: `store/parkur-fail-simulator/screenshots/screenshot_manifest.json`
- Generated count for this game: `24` screenshots
- Locales: English and Turkish
- Targets: `apple_iphone_6_9`, `apple_ipad_13`, `google_phone`

### Files Changed
- `scripts/generate_store_screenshots.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_metadata.py`
- `store/fonts/NotoSans-Regular.ttf`
- `store/fonts/NotoSans-Bold.ttf`
- `store/fonts/OFL.txt`
- `store/parkur-fail-simulator/screenshots/`
- `store/README.md`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour's store page needs strong, correctly sized visuals that communicate retry, fail comedy, and long campaign scale.
- Screenshot generation now catches Turkish font regressions and wrong dimensions automatically.

### Risks and Assumptions
- These are generated store screenshot candidates using original in-repo art and layout tooling.
- Final strict release should compare or replace them with live parkour gameplay captures from polished scenes before upload.

### Next Step
- Add live parkour screenshot capture scenes and final manual screenshot approval for Parkour Fail Simulator.

## [2026-05-20 03:28:33 +03] Store metadata and privacy declarations added for Parkour Fail Simulator

### What Was Done
Generated two-language store metadata and privacy/age-rating declarations for Parkour Fail Simulator as part of the four-game store-readiness track.

Changes:
- added `store/parkur-fail-simulator/listing.en.json`
- added `store/parkur-fail-simulator/listing.tr.json`
- added `store/parkur-fail-simulator/privacy.json`
- added `store/parkur-fail-simulator/age_rating_notes.json`
- added shared `store/privacy-policy.en.md` and `store/privacy-policy.tr.md`
- added `scripts/generate_store_metadata.py`
- added `scripts/validate_store_metadata.py`
- connected structural store metadata validation to `scripts/run_all_qa.py`

### Commands Run
- `python3 scripts/generate_store_metadata.py && python3 scripts/validate_store_metadata.py`
- Result summary: structural store metadata validation passed for all four games.
- `python3 scripts/validate_store_metadata.py --strict`
- Result summary: strict mode failed as expected because final public URLs and store questionnaires are still release blockers.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_store_metadata --label=store_metadata_full_qa`
- Result summary: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed.

### Rationale
- Parkour's slapstick/fail concept needs clear age-rating notes before final store submission.
- Store copy and privacy assumptions now live in repo and can be reviewed alongside the build.

### Risks and Assumptions
- Public support URL and public privacy policy URL are still placeholders.
- Apple and Google questionnaire answers must be completed manually in the store consoles before release.

### Next Step
- Replace public URL placeholders and capture final Parkour store screenshots from polished stages.

## [2026-05-20 03:20:46 +03] Android launch performance smoke added for Parkour Fail Simulator

### What Was Done
Added quick Android launch performance evidence collection and verified Parkour Fail Simulator on the booted emulator.

Changes:
- added `scripts/run_android_performance_smoke.py`
- connected the performance gate to `scripts/run_all_qa.py` behind `--with-android-performance`
- collected `dumpsys meminfo`, `dumpsys gfxinfo`, `framestats`, screenshot, and crash log after launching the Parkour APK
- documented that short launch frame samples are not enough for final jank/FPS decisions

### Commands Run
- `python3 scripts/run_android_performance_smoke.py --serial emulator-5554 --apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android --output-dir /tmp/umuty_android_performance_smoke_store_ready_warned --sample-seconds 8`
- Result summary: all four games passed Android performance smoke with frame-sample warnings.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_with_android_launch_perf_warned --label=with_android_launch_perf_warned_full_qa --with-android-launch --with-android-performance --android-apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android`
- Result summary: repo validator, asset tooling, mobile export config, scene smoke, gameplay smoke, Appium launch, and Android performance smoke all passed.

### Parkour Performance Result
- Launch PSS: `193.8 MB`
- Screenshot: `/tmp/umuty_android_performance_smoke_store_ready_warned/parkur-fail-simulator/performance_sample.png`
- Meminfo: `/tmp/umuty_android_performance_smoke_store_ready_warned/parkur-fail-simulator/meminfo.txt`
- Gfxinfo: `/tmp/umuty_android_performance_smoke_store_ready_warned/parkur-fail-simulator/gfxinfo.txt`
- Warning: only `4` rendered frames were captured, so final FPS/jank decisions need a longer gameplay trace.

### Files Changed
- `scripts/run_android_performance_smoke.py`
- `scripts/run_all_qa.py`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour has the most motion-sensitive feel, so memory/crash evidence is only the first performance guardrail.
- This establishes the repeatable launch measurement before longer movement traces.

### Risks and Assumptions
- Emulator performance is not a substitute for low-end physical Android testing.
- The current smoke does not yet run a jump/retry route before measuring frame stability.

### Next Step
- Add longer movement Perfetto/gfxinfo pass and store screenshot capture scenes for Parkour Fail Simulator.

## [2026-05-20 03:14:32 +03] Appium Android launch smoke added for Parkour Fail Simulator

### What Was Done
Added and verified a real Android emulator launch gate for Parkour Fail Simulator using Appium `UiAutomator2`.

Changes:
- added `scripts/run_appium_android_launch_smoke.py`
- connected the launch gate to `scripts/run_all_qa.py` with `--with-android-launch`
- installed and launched the exported Parkour APK on `emulator-5554`
- verified Appium session creation, launcher activity, running process, screenshot capture, and crash-buffer cleanliness
- documented the launch gate in central QA/setup docs

### Commands Run
- `emulator -avd Pixel_3a_API_33_arm64-v8a -no-snapshot -no-audio -no-boot-anim`
- Result summary: Android emulator booted as `emulator-5554`.
- `python3 scripts/run_appium_android_launch_smoke.py --serial emulator-5554 --apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android --output-dir /tmp/umuty_appium_android_launch_smoke_store_ready`
- Result summary: all four games passed Appium Android launch smoke.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_with_android_launch --label=with_android_launch_full_qa --with-android-launch --android-apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android`
- Result summary: repo validator, asset tooling, mobile export config, scene smoke, gameplay smoke, and Appium Android launch smoke all passed.

### Parkour Launch Result
- APK: `/tmp/umuty_mobile_export_smoke_stable_gradle/android/parkur-fail-simulator-debug.apk`
- Package: `com.umuty.parkourfailsimulator`
- Activity: `com.godot.game.GodotAppLauncher`
- Process id during smoke: `6088`
- Screenshot: `/tmp/umuty_appium_android_launch_smoke_store_ready/parkur-fail-simulator/launch.png`
- Screenshot size: `388,372` bytes

### Files Changed
- `scripts/run_appium_android_launch_smoke.py`
- `scripts/run_all_qa.py`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour's physics-heavy loop must be proven to start on Android before deeper device performance testing.
- The Appium gate gives us a reliable first runtime check after APK export.

### Risks and Assumptions
- This is a launch smoke only; it does not yet drive jumps, retries, or medal runs through Appium.
- The test currently uses an emulator, not a low-end physical Android device.

### Next Step
- Add Android FPS/RAM sampling and store screenshot capture scenes for Parkour Fail Simulator.

## [2026-05-20 03:06:52 +03] Mobile export gate stabilized for Parkour Fail Simulator

### What Was Done
Built and verified the real Android/iOS export path for Parkour Fail Simulator as part of the four-game mobile packaging gate.

Changes:
- added the missing mobile rendering compatibility settings to `games/parkur-fail-simulator/godot/project.godot`
- regenerated Parkour Android/iOS export presets and launcher icons
- changed iOS icon generation so App Store icons are opaque `RGB` PNGs instead of transparent PNGs
- added local Android build-template setup automation
- added real mobile export smoke automation for Android APK and iOS Xcode project generation
- added Android Gradle cache cleanup before each export to avoid stale cache timeout failures
- raised full-QA timeouts for post-export/import stability
- updated central QA/setup docs with the final commands and artifact expectations

### Commands Run
- `python3 scripts/ensure_android_build_templates.py`
- Result summary: Android build templates are ready for all four games.
- `python3 scripts/generate_mobile_export_assets.py`
- Result summary: regenerated mobile export presets and icon sets for all four games.
- `python3 scripts/validate_mobile_exports.py`
- Result summary: Android/iOS presets and launcher icon references passed.
- `python3 scripts/run_mobile_export_smoke.py --output-dir /tmp/umuty_mobile_export_smoke_stable_gradle`
- Result summary: all four Android APK exports and all four iOS Xcode project exports passed.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_stable_mobile_export_rerun --label=stable_mobile_export_full_qa_rerun`
- Result summary: repo validator, asset tooling, mobile export config, scene smoke, and gameplay smoke all passed.

### Parkour Export Result
- Android artifact: `/tmp/umuty_mobile_export_smoke_stable_gradle/android/parkur-fail-simulator-debug.apk`
- Android artifact size: `79,416,492` bytes
- iOS artifact: `/tmp/umuty_mobile_export_smoke_stable_gradle/ios/parkur-fail-simulator-ios`
- iOS artifact check: Xcode project directory exists and contains `30` files
- iOS icon check: `games/parkur-fail-simulator/godot/export/icons/ios_app_store_1024.png` is opaque `RGB`

### Files Changed
- `games/parkur-fail-simulator/godot/project.godot`
- `games/parkur-fail-simulator/godot/export_presets.cfg`
- `games/parkur-fail-simulator/godot/export/icons/*.png`
- `scripts/ensure_android_build_templates.py`
- `scripts/run_mobile_export_smoke.py`
- `scripts/generate_mobile_export_assets.py`
- `scripts/validate_mobile_exports.py`
- `scripts/run_all_qa.py`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour is physics-heavy, so proving it packages cleanly for mobile is a required checkpoint before deeper content expansion.
- The project now has store-facing icon generation that avoids the iOS transparent icon warning.

### Risks and Assumptions
- Android build templates are local generated files and are ignored by git.
- iOS export currently proves Xcode project generation only; simulator launch/signing are still pending.
- Android export can be slow because clean Gradle cache exports are more reliable than reusing stale cache state.

### Next Step
- Add Appium launch smoke for the generated Parkour Android APK and then add longer multi-platform traversal smoke.

## [2026-03-26 15:59:33 +03 +0300] Project Track Created

### What Was Done

Created the third game's dedicated documentation and logging structure.
Captured early MVP boundaries and complexity expectations.
Prepared this log for chronological implementation notes.

### Commands Run

- No additional shell commands needed for this documentation step.

### Files Changed

- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step

- Third game is the highest complexity item and needs clean traceability.
- Dedicated logs make later debugging and agent handoff easier.

### Next Step

- Begin only after Games 1 and 2 reach MVP-ready state.


## [2026-03-26 16:01:26 +03 +0300] Brand rename and IP risk mitigation

### What Was Done
Reviewed naming risk for the studio identity after explicit copyright/trademark concern was raised. The initial candidate name (MemeForge Studio) was flagged as high-risk because active public usage was found. Switched to JoltNoodle Studio to reduce collision risk, updated brand docs, and recorded legal screening notes in docs/LEGAL_IP_CHECK.md. Created original SVG logo assets in-repo to avoid third-party asset copyright issues. This entry exists in game log so future agents working only this game still see cross-project legal decisions.

### Commands Run
- `web.search_query`: searched for "MemeForge" usage and conflict signals.
- `web.search_query`: tested new name candidate "JoltNoodle" on web/App Store/Google Play/GitHub query patterns.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`: captured deterministic log timestamps.
- `chmod +x scripts/log-step.sh`: enabled executable logging helper.
- `scripts/log-step.sh parkur-fail-simulator "...": appended standardized log entry for this step.

### Files Changed
- `README.md`
- `docs/BRAND_GUIDE.md`
- `docs/LEGAL_IP_CHECK.md`
- `docs/REPO_SETUP.md`
- `branding/logo-primary.svg`
- `branding/logo-mark.svg`
- `scripts/log-step.sh`
- `games/meme-dash-arena/LOG.md`
- `games/merge-shitpost-market/LOG.md`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- Third game launch would be blocked by brand/legal issues if left unresolved now.
- Shared brand decisions must be mirrored in each isolated game log for future handoffs.

### Next Step
- Keep this game in planning state until Game 1 and Game 2 MVP milestones are completed.

## [2026-03-26 16:05:26 +03 +0300] Initial monorepo commit finalized

### What Was Done
Created the first root commit to freeze the clean starting state of the studio monorepo. Commit hash: d0b1afe. The commit includes branding assets, legal screening notes, per-game README files, and dedicated per-game LOG files. Repository status was verified clean after commit (git status -sb -> ## main). This gives future agents a deterministic baseline before core gameplay implementation starts.

Commands used in this step:
- git add .
- git commit -m "chore: initialize JoltNoodle Studio monorepo scaffolding"
- git rev-parse --short HEAD
- git status -sb

Files included by commit:
- .gitignore, README.md
- branding/logo-primary.svg, branding/logo-mark.svg
- docs/BRAND_GUIDE.md, docs/LEGAL_IP_CHECK.md, docs/REPO_SETUP.md
- games/*/README.md, games/*/LOG.md
- scripts/log-step.sh

### Commands Run
- `git add .`
- `git commit -m "chore: initialize JoltNoodle Studio monorepo scaffolding"`
- Result summary: root commit created with hash `d0b1afe`.
- `git rev-parse --short HEAD`
- Result summary: returned `d0b1afe`.
- `git status -sb`
- Result summary: clean branch state `## main` after first commit.

### Files Changed
- All initial scaffold files staged in first commit:
- `.gitignore`, `README.md`
- `branding/logo-primary.svg`, `branding/logo-mark.svg`
- `docs/BRAND_GUIDE.md`, `docs/LEGAL_IP_CHECK.md`, `docs/REPO_SETUP.md`
- `games/meme-dash-arena/README.md`, `games/meme-dash-arena/LOG.md`
- `games/merge-shitpost-market/README.md`, `games/merge-shitpost-market/LOG.md`
- `games/parkur-fail-simulator/README.md`, `games/parkur-fail-simulator/LOG.md`
- `scripts/log-step.sh`

### Why This Step
- Preserves full context before highest-complexity game enters development.
- Ensures future agents can audit baseline without guessing repository origin state.

### Next Step
- Keep Game 3 in planning mode until Games 1 and 2 prove reusable movement/economy systems.

## [2026-03-26 16:14:19 +03 +0300] Studio name reconsideration after user feedback

### What Was Done
User feedback: JoltNoodle was not liked, requested fresh copyright-safe alternatives before GitHub remote setup. Performed rapid public pre-screening across web and app-store indexed pages for a shortlist of new names. Candidate checks included combinations such as BloopMint, MemeRokit, KopukPixel, RoflMatic, ChaosMisket, Failmatik, and others. Also reconfirmed why the previous name MemeForge had been rejected. Outcome: prepared a safer shortlist for user selection, with explicit note that formal trademark databases are still required before release.

Search notes summary:
- MemeForge conflict signal still present on a live web product.
- App Store / Google Play indexed searches returned no obvious direct hits for several new candidates.
- ClipOrbit showed existing social usage; deprioritized.

Next action planned:
- User selects one final studio name.
- Rename repository brand files and handles to final chosen name.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-05-01 10:53:14 +03 +0300] Premium visual baseline pass applied after prototype-quality concern

### What Was Done
Responded to the user's direct feedback that the games looked too simple and below current mobile-market expectations. For `Parkour Fail Simulator`, the focus was to make the stage feel less like isolated blocks in empty space and more like a stylized 2.5D rooftop challenge.

Implemented:
- shared `PremiumCanvas` helper usage through `res://addons/umuty_core/scripts/premium_canvas.gd`
- gradient sky, horizon glow, light beams, and fine texture
- skyline shadows and brighter parallax stage mood
- ground grid treatment and platform glow
- platform contact shadows, outlines, and stronger trim
- player contact shadow, costume glow, body outline, feet, and head outline
- subtle vignette for screenshot framing

This keeps the existing code-drawn style but moves it away from raw placeholder geometry.

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and localization files stayed consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/parkur-fail-simulator/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.2`; only the known resource-at-exit warning remained.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene started for a short headless runtime check without script/resource errors; only the known resource-at-exit warning remained.

### Files Changed
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `shared/godot/umuty_core/README.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- Parkour games need depth, clear silhouettes, and strong platform readability.
- The previous visual layer worked structurally but still looked too flat for a modern mobile game.
- Shared helper usage lets later polish stay consistent across all four projects.

### Risks and Assumptions
- The player is still code-drawn and will not compete with polished market games until we add sprite animation.
- Glow and background density need manual mobile checks to avoid visual clutter during precision jumps.
- The next jump in quality should include animated fail poses and a real platform tile sheet.

### Next Step
- Produce animated player/fail sprite concepts, platform tile variants, and screenshot-focused camera framing.

## [2026-04-19 15:53:31 +03 +0300] Parkour Fail Simulator received a skyline and result-card visual pass

### What Was Done
Upgraded `Parkour Fail Simulator` so it no longer reads like a flat collision test with labels on top.

This pass added:
- zone-theme metadata generated across all `120` stages
- skyline and horizon-glow dressing behind the course
- stronger platform trim and shadow treatment
- costume-aware player drawing from the unlocked reward track
- a new result card layer for clear/fail readability in menu return states
- styled UI buttons and a stronger finish-flag presentation
- repo-owned loop music plus jump/goal/fail audio routing

### Commands Run
- `python3 scripts/generate_stage_data.py`
- Result summary: regenerated stage data with zone theme markers and a music cue.
- `python3 scripts/generate_audio_placeholders.py`
- Result summary: generated `parkour_loop.wav` and refreshed the audio manifest.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the parkour metadata and localization expansion.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot.app/Contents/MacOS/Godot' --headless --path 'games/parkur-fail-simulator/godot' --import --quit`
- Result summary: imported the shared audio assets into the project and refreshed loop imports.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot.app/Contents/MacOS/Godot' --headless --path 'games/parkur-fail-simulator/godot' --quit`
- Result summary: project loaded successfully after the visual and result-card pass; only the non-blocking resource-at-exit warning remained.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/data/localization.json`
- `games/parkur-fail-simulator/README.md`
- `assets/source/parkour-fail-simulator/zone-kit.svg`
- `audio/rendered/parkour-fail-simulator/parkour_loop.wav`

### Why This Step
- The user explicitly asked for stronger visuals and for the games not to look amateur.
- Parkour games especially benefit from a readable silhouette and a good screenshot shape; skyline, finish flag, and result overlay directly support that.
- This pass also strengthens the reward fantasy by making unlocked costumes visible in actual play, not only in save data.

### Risks and Assumptions
- The result card and skyline are tuned for desktop/headless-safe layout, but still need phone and editor feel checks.
- The skyline pass is intentionally lightweight and 2D; later we can still add parallax or richer effects without changing stage structure.
- Loop music is original and cheap-to-own, but still not final soundtrack quality.

### Next Step
- Manually tune platform contrast, result-card size, and player silhouette readability on real landscape viewport sizes.

## [2026-04-05 04:09:42 +03 +0300] Parkour Fail Simulator first gameplay pass added with medals, checkpoint-lite flow, and zone rewards

### What Was Done
Turned `Parkour Fail Simulator` from a bare run-and-jump scaffold into a more believable stage-based platformer prototype. Before this step, every obstacle pack behaved almost the same and the game had no real medal progression, checkpoint handling, or zone reward loop. After this pass:

- all `120` stages now carry authored parkour metadata from the generator
- obstacle packs now produce different platform behavior and feel:
- `swing_bar` platforms sway sideways
- `timed_drop` platforms collapse after landing
- `bounce_box` platforms launch stronger jumps
- `narrow_step` stages use thinner landing surfaces
- `fake_finish` stages place a decoy finish marker before the real goal
- checkpoint stages now support a checkpoint-lite respawn flow instead of always hard failing immediately
- clear flow now awards medal rank and style-point rewards
- zone completion now unlocks costume rewards stored in save data
- menu preview now shows lesson, pack, checkpoint status, best clear summary, zone reward progress, and current/next costume loadout text

### Commands Run
- `python3 scripts/generate_stage_data.py`
- Result summary: regenerated parkour stage data with authored fields such as `lesson_key`, `checkpoint_index`, `respawn_grace`, `fake_finish_index`, and `style_bonus_reward`.
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and localization consistency remained valid after the parkour rewrite.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/parkur-fail-simulator/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1`; the known macOS certificate-store warning still appeared but did not block parsing or shutdown.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `scripts/generate_stage_data.py`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/data/localization.json`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- The user asked us to keep moving and make the projects feel deeper than throwaway one-session prototypes.
- Parkour needed real stage differentiation before more content or visual polish would matter.
- Medal and costume loops give the game a clearer medium-term reason to replay without adding online systems.

### Risks and Assumptions
- The stage flow now has meaningful structure, but timing, jump feel, and checkpoint generosity still need manual playtesting in the editor and on a device.
- Costume rewards are currently save-and-copy driven; there is no true costume visual swap rendered on the player yet.
- Fake-finish behavior is intentionally lightweight and comedic for now; it can be made harsher or more theatrical later after feel-testing.

### Next Step
- Either deepen `Parkour Fail Simulator` again with visible costume application and stronger fail juice, or move to `Chaos Street Arena` and finally give the fourth project a real Godot skeleton.

## [2026-03-26 19:02:28 +03 +0300] Bilingual runtime localization implemented and Godot-verified

### What Was Done
Implemented the first real bilingual runtime layer for `Parkour Fail Simulator` and aligned it with the shared Umuty localization architecture. Added a common localization bus in the shared Godot core, switched the game UI to pull player-facing text from localization files instead of hardcoded English strings, and verified that the active prototype scene loads correctly under the installed `Godot 4.6.1` runtime.

This step also hardened repo-level validation. The validator already checked that `en` and `tr` buckets exist; it now also checks key parity between both languages so future string additions cannot silently ship in only one language.

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, asset manifests, and localization files were all consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/parkur-fail-simulator/godot --quit`
- Result summary: project loaded successfully after fixing final GDScript indentation/type issues. Godot printed a macOS certificate-store warning, but no project parse/runtime failure remained.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this log entry.

### Files Changed
- `shared/godot/umuty_core/autoload/locale_bus.gd`
- `shared/godot/umuty_core/resources/localization/common.json`
- `games/parkur-fail-simulator/godot/project.godot`
- `games/parkur-fail-simulator/godot/data/localization.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/validate_repo.py`
- `docs/LOCALIZATION.md`
- `README.md`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- Makes the prototype compatible with the requirement that every Umuty game must support both English and Turkish.
- Moves gameplay and menu text into a structured localization source that is easier to grow safely.
- Confirms with the actual installed engine that the project opens cleanly instead of only assuming static correctness from file inspection.

### Risks and Assumptions
- The current prototype uses ASCII Turkish strings for simplicity and file consistency; later polish can introduce diacritics if desired.
- Headless verification confirms the project parses and boots, but it is not a substitute for a full manual gameplay pass in the editor/device.
- The macOS certificate warning appears to come from the engine environment rather than project code and did not block loading.

### Next Step
- Turn the first `5` stages into a more expressive fail-focused vertical slice with stronger camera, timing, and feedback.

## [2026-03-26 18:41:57 +03 +0300] Umuty refresh and three-project Godot skeleton bootstrap

### What Was Done
Converted the repository baseline from the old `JoltNoodle` brand state to the approved `Umuty` brand state without rewriting historical naming logs. Replaced root docs and brand SVG assets, added store-safe public naming rules, created per-game design docs, connected the local git repository to the provided GitHub remote, and scaffolded a shared Godot core plus a dedicated Godot project under `games/meme-dash-arena/godot`, `games/merge-shitpost-market/godot`, and `games/parkur-fail-simulator/godot`.

For Game 3 specifically, a playable platform skeleton now exists. The project includes a `project.godot` file, a root scene, a local parkour runtime script, shared save/debug autoload usage through the `addons/umuty_core` symlink, generated `game_config.json` and `stages.json` files with exactly `120` stage entries, and a simple stage-select plus run/jump prototype loop that reads stage data instead of hardcoding campaign length. The first 5 stages are flagged as vertical-slice stages in data, while the remaining stages are valid generated campaign entries.

This turn also established the repo-wide provenance pipeline: source SVG art was added under `assets/source/`, procedural audio source presets and rendered `.wav` files were generated under `audio/source/` and `audio/rendered/`, and `assets/manifest/visual_assets.json` plus `audio/manifest/audio_assets.json` were added as validation points. A validator script confirms that stage counts are `120` per game and that manifest source/export paths exist.

### Commands Run
- `git remote add origin https://github.com/UmutAmal/Umut`
- Result summary: local repository now points to the provided GitHub remote.
- `mkdir -p assets/... audio/... docs/game-design ... shared/godot/umuty_core ... games/*/godot/...`
- Result summary: created the new monorepo folder contracts for source assets, audio, shared Godot core, and three Godot projects.
- `chmod +x scripts/generate_stage_data.py scripts/generate_audio_placeholders.py scripts/validate_repo.py`
- Result summary: generation and validation scripts made executable.
- `ln -s ../../../../shared/godot/umuty_core games/*/godot/addons/umuty_core`
- Result summary: each Godot project now mounts the same shared core through a symlinked addon path.
- `python3 scripts/generate_stage_data.py`
- Result summary: generated `game_config.json` and `stages.json` for all three games with `120` entries per game.
- `python3 scripts/generate_audio_placeholders.py`
- Result summary: generated source preset JSON files plus rendered `.wav` placeholders and the audio manifest.
- `python3 scripts/validate_repo.py`
- Result summary: validator passed; stage counts and manifest references are consistent.
- `git remote -v`
- Result summary: confirmed `origin` fetch/push URL is the provided Umut repository.

### Files Changed
- Root docs and brand files:
- `README.md`
- `docs/BRAND_GUIDE.md`
- `docs/LEGAL_IP_CHECK.md`
- `docs/REPO_SETUP.md`
- `docs/game-design/meme-dash-arena.md`
- `docs/game-design/merge-meme-market.md`
- `docs/game-design/parkour-fail-simulator.md`
- `branding/logo-primary.svg`
- `branding/logo-mark.svg`
- `branding/logo-app-icon.svg`
- `branding/logo-social-avatar.svg`
- `branding/games/*.svg`
- Shared tooling and manifests:
- `scripts/generate_stage_data.py`
- `scripts/generate_audio_placeholders.py`
- `scripts/validate_repo.py`
- `assets/manifest/visual_assets.json`
- `audio/manifest/audio_assets.json`
- `assets/source/...`
- `audio/source/...`
- `audio/rendered/...`
- Shared Godot core:
- `shared/godot/umuty_core/README.md`
- `shared/godot/umuty_core/autoload/save_bus.gd`
- `shared/godot/umuty_core/autoload/debug_bus.gd`
- `shared/godot/umuty_core/scripts/stage_library.gd`
- `shared/godot/umuty_core/scripts/manifest_registry.gd`
- Game 3 runtime skeleton:
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/godot/project.godot`
- `games/parkur-fail-simulator/godot/icon.svg`
- `games/parkur-fail-simulator/godot/scenes/main.tscn`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/game_config.json`
- `games/parkur-fail-simulator/godot/data/stages.json`
- Mirror skeletons also added for Game 1 and Game 2 in their own `godot/` directories.

### Why This Step
- Locked the final publisher identity and removed ambiguity before more gameplay work piles on top.
- Converted the repo from planning-only state into a real multi-project codebase with reusable shared systems.
- Put stage count, asset provenance, and source-file ownership under explicit repo control, which is critical for the copyright-safe production line the user requested.
- Established a modular parkour campaign base that can be expanded zone by zone without changing the save or stage contracts.

### Next Step
- Expand each prototype from “bootable skeleton” to “strong first vertical slice” by polishing the first `5` hand-tuned stages per game, increasing gameplay-specific feedback, and connecting more source assets into runtime presentation.

## [2026-03-26 18:51:21 +03 +0300] Fourth project reserved: Chaos Street Arena

### What Was Done
Added a fourth Umuty project line to the monorepo: `Chaos Street Arena`. This new project is not a full Godot implementation yet; it was prepared as a concept-ready package so it can sit in the repo in a stable and understandable state while the first three games continue active scaffolding.

The concept chosen is a compact sandbox chaos brawler with breakable props, reactive NPCs, brawling, throw interactions, and mission-based small maps. A store-safe public title was fixed, alternate backup names were documented, and the project was intentionally framed as a `10 map x 12 mission = 120 mission` structure instead of a giant open world. This keeps it funny and expandable without creating an unrealistic production burden.

### Commands Run
- `rg -n "three|3 games|Meme Dash Arena|Merge Meme Market|Parkour Fail Simulator" README.md docs games -S`
- Result summary: identified root docs that still described the repo as a three-game lineup.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this cross-project documentation step.

### Files Changed
- `README.md`
- `docs/LEGAL_IP_CHECK.md`
- `docs/REPO_SETUP.md`
- `docs/game-design/chaos-street-arena.md`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Keeps the future fourth game inside the same product line and documentation system.
- Prevents the idea from being lost or staying vague while the active three projects continue.
- Preserves a legally cleaner, store-safe framing for the sandbox chaos idea.

### Next Step
- Return focus to polishing the first playable vertical slices of the first three games before building the Game 4 runtime skeleton.

## [2026-03-26 16:16:38 +03 +0300] Second naming batch with synthetic candidates

### What Was Done
Ran a second naming batch after user asked for completely new options. Shifted strategy to synthetic and uncommon roots to reduce collision probability. Tested exact phrase queries for studio-form names and app-store-indexed queries where relevant. Working shortlist extracted: Vobrixo Studio, Kliptiva Studio, Mimbloop Studio, Noplico Studio, Roflava Studio, Gobzuu Studio, Zirpanda Studio, Qlopster Studio. Excluded byte-based names due broad collision noise in search results.

Command/search summary:
- web.search_query exact phrase checks for each "<name> Studio" group.
- web.search_query app index checks with site:apps.apple.com and site:play.google.com for select candidates.
- web.search_query broad non-quoted checks identified noise-heavy roots to avoid.

Risk note:
- This remains preliminary availability screening; formal trademark DB checks are still required before store launch.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:17:00 +03 +0300] Naming constraint updated: Studio suffix not required

### What Was Done
User clarified that the brand name does not need to include the "Studio" suffix. Naming strategy updated to prioritize short standalone root names that can be used directly as publisher identity or combined later with optional suffixes (Games, Labs, Interactive) only if needed per store listing style.

Immediate impact:
- Existing candidate pool will be presented in bare-name form.
- Next shortlist response will avoid forcing a suffix.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:20:20 +03 +0300] Naming criteria tightened for future company branding

### What Was Done
User rejected highly synthetic naming style and requested a more universal, company-grade brand name suitable both for app publishing and future sole proprietorship registration. Naming direction was updated: short, globally pronounceable, professional tone, low-meme in legal identity while keeping meme tone in product branding. Follow-up response will provide cleaner alternatives and include legal caution about formal trademark clearance before launch.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:29:38 +03 +0300] Global legal/name conflict screening for user shortlist

### What Was Done
Performed a cross-market preliminary legal/name screening for the user-provided shortlist: Orynta, Orynta Studios, Irohas, Veritas, Lunar, Lunar Studio, Arcor, Karpuz. Reviewed official trademark-search guidance sources (WIPO, USPTO, EUIPO, UKIPO, TÜRKPATENT portal links) and checked high-signal public usage in app stores and company websites.

High-risk findings observed during screening:
- Veritas: heavy existing usage, including game/app naming and Veritas Technologies trademark claims.
- Lunar / Lunar Studio: many active uses in apps and many existing entities using Lunar Studios naming.
- Arcor: established multinational brand with broad international footprint.

Moderate findings:
- Orynta / Orynta Studios: active business usage found (notably UK Companies House listing and orynta.com).
- Irohas: similarity pressure from I LOHAS (Coca-Cola brand usage) and existing IROHAS-form trademark records in public trademark aggregators.
- Karpuz: descriptive/common word usage in Turkish market with many app names; weak distinctiveness and weak enforceability profile.

Method and caveat:
- This is pre-clearance screening, not legal advice and not a final registrability opinion.
- Formal attorney-led clearance is still required before filing.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:36:39 +03 +0300] Universal naming sweep with global pre-screening

### What Was Done
Executed an additional broad naming pre-screening focused on user requirement: universal, company-grade naming suitable for long-term business use (beyond game publishing). Conducted repeated public web checks and app-store-indexed checks for many candidate roots. Key observation: globally, most short and modern names already show active usage in at least one region or sector (often ecommerce, SaaS, consulting, or newly formed entities). This means absolute uniqueness is rare; practical strategy should prioritize avoiding highly famous/confusing marks and selecting a coined name with lower conflict intensity, then perform formal trademark clearance before filing.

High conflict names from this sweep:
- Veritas, Lunar, Lunar Studio, Arcor (already flagged).
- Many newly tested roots also had active usage (e.g., Alviora, Veranto, Clevora, Novyra, Orelvia).

Lower-intensity candidates from this sweep (relative, not guaranteed):
- Trelvia
- Kalyro
- Torvina
- Lenvora (noting some lexical and domain-sale traces, but no high-profile app-store conflicts found in quick checks)

Final legal caveat:
- Pre-screening is directional only.
- Formal clearance in trademark databases + class 9/41 legal review remains mandatory before launch.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:52:34 +03 +0300] Shortlist legal pre-screen for selected names (9,11,3,12,2,6)

### What Was Done
Processed user-selected name indices from latest shortlist: 9, 11, 3, 12, 2, 6, mapping to Torena, Liora, Lumera, Arvela, Navela, Sorela. Conducted rapid global pre-screening via indexed public sources for app-store collisions, active company usage, and trademark signals.

Key findings by candidate:
- Liora: heavy active app-store usage and multiple trademark signals in public databases.
- Lumera: active app-store usage and repeated trademark signals across classes/owners.
- Torena: existing Google Play app + multiple active business usages.
- Navela: long-running active business usage (marine sector) and additional brand usage.
- Arvela: multiple active company/brand usages in different regions.
- Sorela: multiple active brand/business usages; historical trademark traces also found.

Risk outcome:
- None of the six appears low-risk at quick pre-clearance level.
- Relative ordering for practical selection pressure: Sorela < Arvela < Navela < Torena < Lumera < Liora (left = lower but still risky).

Legal caveat retained:
- This is pre-screening only; formal attorney-led clearance across class 9/41 and jurisdictional scope remains mandatory.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:56:05 +03 +0300] User escalation: require strict pre-check before suggestions

### What Was Done
User raised a valid escalation: requested that no candidate should be suggested before meaningful conflict checks. Retrospective assessment: earlier rounds mixed ideation and pre-clearance phases too loosely, which caused low-signal candidates to appear before strict filtering. Corrective rule has now been documented in this step for all future naming iterations: 1) generate longlist, 2) run conflict filters first (app stores + active company web footprint + available trademark signal checks), 3) only then present shortlist.

Current legal truth stated to user:
- No assistant can provide a legally zero-risk name from web checks alone.
- Practical risk minimization requires official database checks + filing + opposition period handling.

Operational change from this point:
- Future recommendations will be tagged as pre-cleared tier only if they pass baseline conflict filters.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 17:07:54 +03 +0300] User request: 100 names with full elimination

### What Was Done
User explicitly requested full elimination (not pre-screen) and 100 candidates. Recorded critical legal constraint: zero-risk guarantee cannot be truthfully provided via web-only checks; definitive risk position requires official filing workflow, office examination, and opposition timeline. Operational response in this step: provide a 100-name universal/brand-grade candidate set without claiming legal certainty, and state mandatory final legal gate clearly.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 17:12:27 +03 +0300] Naming preference updated: Turkish feel + English-compatible

### What Was Done
User clarified naming style preference: names should feel Turkish but remain globally pronounceable in English. This changes generation rules from purely global-coined style to TR-phonetic-compatible structures (clear vowels, easy consonant transitions, no hard Turkish-only characters required in base form).

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-05-01 11:15:21 +03 +0300] Competitive visual audit applied to Parkour Fail Simulator

### What Was Done
Responded to the user's direct concern that the games looked too basic compared with current market examples. For `Parkour Fail Simulator`, the research comparison focused on obstacle-course and precision-runner readability: glossy tracks, clear danger/read markers, fast motion, bright finish objects, and small-screen screenshot clarity.

Market references checked and recorded in `docs/COMPETITIVE_VISUAL_AUDIT.md`:
- `Stumble Guys` Google Play listing: obstacle-course readability, fast action, collectible skins/emotes, and colorful party-course presentation.
- `Going Balls` Google Play listing: short high-speed tracks, obstacle clarity, coins, level replayability, and simple one-finger mobile control fantasy.

Implemented in this game:
- sky depth particles to make the skyline feel more alive
- glossy sweep across the ground/floor band
- per-platform gloss highlights to make platforms feel like tactile game pieces rather than flat rectangles
- checkpoint and decoy comic-burst markers for better screenshot readability
- player action trails and costume gloss to strengthen movement feel

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and localization files remain consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/parkur-fail-simulator/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.2`; only the known resource-at-exit warning remained.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-01 11:15:21 +03 +0300` for this entry.

### Files Changed
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `shared/godot/umuty_core/README.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- Obstacle games can be mechanically simple, but they fail fast if surfaces and movement look placeholder-like.
- This pass keeps the current geometry-based production speed while adding gloss, speed, and readable markers that make screenshots more competitive.
- It prepares the stage for later character animation and obstacle sprite sheets without changing level data.

### Risks and Assumptions
- This still does not equal a full illustrated/3D commercial runner art pass.
- The game needs animated character poses, more obstacle silhouettes, and proper fail VFX before it can look like a finished market title.
- Android performance should be rechecked after future obstacle/VFX expansion.

### Next Step
- Build a repo-owned parkour visual pack: runner pose sheet, obstacle sheet, fail-smoke effects, and screenshot-ready stage dressing.

## [2026-05-11 00:44:12 +03 +0300] Competitive escalation: parkour character detail and premium source sheet

### What Was Done
The user escalated the visual target from "approach competitors" to "surpass them." For `Parkour Fail Simulator`, this step improves the actual in-game hero silhouette and creates a source sheet for the next art pipeline.

Implemented in runtime:
- parkour runner now has arms, shoes, body shine, head detail, eye dots, and stronger costume color separation
- player speed trails were retained but now sit behind a more character-like body instead of a simple block
- platform gloss and checkpoint/decoy bursts from the previous pass now pair with a more readable hero

Created and registered repo-owned source art:
- `assets/source/parkour-fail-simulator/premium-parkour-v2.svg`
- manifest entry `parkour_fail_premium_parkour_v2`

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; manifest, stage counts, and localization files remain consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/parkur-fail-simulator/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.2`; only the known resource-at-exit warning remained.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-11 00:44:12 +03 +0300` for this entry.

### Files Changed
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `assets/source/parkour-fail-simulator/premium-parkour-v2.svg`
- `assets/manifest/visual_assets.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- The game needed a character that reads as a runner, not a placeholder rectangle.
- Stronger silhouette and movement polish make fail/parkour clips more shareable.
- The source sheet documents the intended premium style for future animation poses.

### Risks and Assumptions
- This improves the runtime look but does not yet create a full frame-by-frame animation system.
- Next work should focus on obstacle variety, fail VFX, and screenshot composition.

### Next Step
- Add pose states for jump, fall, landing, bonk, and victory, then attach fail smoke and impact decals.

## [2026-05-11 10:10:49 +03 +0300] CC0 audio/texture import and parkour screenshot-density pass

### What Was Done
The user pushed the visual and sound requirement much higher and approved safe no-copyright sources if they are legally clean. For `Parkour Fail Simulator`, this step uses only explicit CC0 Kenney assets and adds more motion/screenshot density without copying any competitor art.

Implemented in runtime:
- UI/select/confirm/back SFX now use vetted Kenney CC0 `.ogg` files
- jump, fail, and goal cues now use Kenney CC0 `.ogg` files
- `.ogg` loading uses `AudioStreamOggVorbis.load_from_file()` first for fresh-import robustness
- the floor band now uses the Kenney CC0 platformer tilemap as low-opacity material texture
- the skyline gained halftone dots, confetti, and holographic rooftop signs
- the air path gained speed lines so motion feels faster even in static screenshots
- platforms gained halftone material detail where width allows it
- airborne player states now receive sparkle feedback to make jump/fail clips more readable

Shared supporting work:
- imported and registered Kenney CC0 packs with source/export provenance
- added shared `PremiumCanvas` primitives for halftone, holographic billboards, sparkles, confetti, and speed lines
- updated CC0 policy and market visual docs to prevent future unsafe "no copyright" drift
- updated validation to accept only known-safe `internal_original` and `cc0_1_0` license states

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and localization files are consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/parkur-fail-simulator/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.2`; only the known Godot resource-at-exit warning remained.
- `godot --headless --path games/parkur-fail-simulator/godot --import`
- Result summary: refreshed Godot import metadata for the new CC0 `.ogg` and `.png` assets.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-11 10:10:49 +03 +0300` for this entry.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `shared/godot/umuty_core/assets/kenney/`
- `audio/source/third_party/kenney/`
- `audio/rendered/cc0/kenney/`
- `assets/manifest/visual_assets.json`
- `audio/manifest/audio_assets.json`
- `docs/THIRD_PARTY_CC0_ASSETS.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `scripts/validate_repo.py`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- Parkour/fail games depend on clip-readability: the player must instantly see speed, danger, and reward.
- Better SFX makes jump/fail/goal moments feel less like a prototype and more like a responsive mobile toy.
- The richer skyline and platform treatment help the game avoid the flat-block look while keeping the geometry readable.

### Risks and Assumptions
- CC0 support assets are safe for copyright use, but they do not replace original character animation and obstacle art.
- The extra draw calls should be profiled on Android once we run the next device pass.
- This pass improves presentation, but the release-quality ceiling still needs pose animation, fail smoke, and obstacle sprite sheets.

### Next Step
- Add jump/fall/bonk/landing/victory pose states, fail-smoke decals, and a screenshot-ready first-zone visual set.

## [2026-05-18 21:16:06 +03 +0300] Multi-source asset policy and typography upgrade

### What Was Done
The user clarified that one asset source is not enough and asked for more detailed sourcing. For `Parkour Fail Simulator`, this step adds open-font typography and documents a broader art/audio source plan for future parkour props, whooshes, bonks, and sprite references.

Implemented:
- created `docs/ASSET_SOURCE_MATRIX.md` with approved tiers and banned source rules
- imported Google Fonts Bungee and Fredoka into the shared Godot addon with their `OFL.txt` files
- imported OpenGameArt `UI Sounds` by HaelDB as a manifest-registered alternate CC0 UI sound bank, not yet wired into runtime
- wired title labels to Bungee and normal UI labels to Fredoka through `_label_settings()`
- added `PremiumCanvas.load_runtime_font()` so missing font imports gracefully fall back
- registered the fonts in `assets/manifest/visual_assets.json` with `ofl_1_1`
- updated `scripts/validate_repo.py` to treat `ofl_1_1` as an allowed license state

### Commands Run
- `godot --headless --path games/parkur-fail-simulator/godot --import`
- Result summary: Godot imported `Bungee-Regular.ttf` and `Fredoka-wdth-wght.ttf`.
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and localization files remain consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/parkur-fail-simulator/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.2`; only the known resource-at-exit warning remained.

### Files Changed
- `docs/ASSET_SOURCE_MATRIX.md`
- `docs/THIRD_PARTY_CC0_ASSETS.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `audio/source/third_party/opengameart/hael-db-ui-sounds/`
- `audio/rendered/cc0/opengameart/hael-db-ui-sounds/`
- `shared/godot/umuty_core/assets/fonts/`
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `assets/manifest/visual_assets.json`
- `scripts/validate_repo.py`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- Parkour fail clips need punchy UI text as much as motion trails and VFX.
- Quaternius CC0 and Freesound CC0 are now documented as future options, but only with exact per-asset provenance.
- OFL typography gives a visible improvement without large 3D imports or unclear licensing.

### Next Step
- Use the new matrix to select exact CC0 whoosh/bonk/landing candidates, then implement pose states and fail-smoke decals.

## [2026-05-18 21:29:25 +03 +0300] Mega-detail production expansion and cinematic parkour atmosphere

### What Was Done
The user clarified that the games must be grown into large, visually strong products rather than small task closures. For `Parkour Fail Simulator`, this step strengthens the skyline, motion, and stage readability while adding the repo-level mega production plan.

Implemented:
- added shared `PremiumCanvas` helpers for parallax silhouettes, sticker-bomb decals, marquee lights, and neon rain
- wired those helpers into the parkour draw pass as deeper skyline silhouettes, animated neon atmosphere, sticker-like set dressing, and lit ground framing
- created `docs/MEGA_PRODUCTION_ROADMAP.md` with v1/v1.5/v2/v3 scale targets, parkour obstacle expansion, ghost/medal systems, fail gallery, audio budget, and sprite production milestones
- linked the mega roadmap from `README.md`
- updated `docs/VISUAL_POLISH_GUIDE.md` to make the new helpers part of the visual minimum
- changed `scripts/validate_repo.py` so expected stage count comes from this game's `game_config.json` instead of a hardcoded `120`

### Commands Run
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-18 21:29:25 +03 +0300`.
- `python3 scripts/validate_repo.py`
- Result summary: passed; configured stage counts, manifests, and localization files are consistent.
- `godot --version`
- Result summary: local installed Godot is `4.6.2.stable.official.71f334935`; repo target remains documented as `4.6.1`.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene started without script/resource load errors; only the known `1 resources still in use at exit` warning remained.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `scripts/validate_repo.py`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `README.md`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- Parkour needs instant route readability, but screenshots also need skyline depth, motion, and fail-energy spectacle.
- The roadmap keeps future growth focused on real systems: ghost replay, medals, obstacle families, costumes, and fail feedback.
- Reading expected stage count from config prepares the project for larger zone packs without breaking validation.

### Risks and Assumptions
- The player and obstacle art are still code-drawn; sprite sheets and pose animation remain necessary for a market-level look.
- The added lights and motion streaks must be profiled on mobile, especially landscape low-end Android.
- Local Godot `4.6.2` passed the headless scene check, while repo docs still target `4.6.1`.

### Next Step
- Build the parkour production slice: animated runner poses, first obstacle scene family, fail-smoke/bonk feedback, ghost best-run data, and screenshot-ready zone-one polish.

## [2026-05-18 21:34:06 +03 +0300] Machine-readable expansion blueprint

### What Was Done
Added `games/parkur-fail-simulator/godot/data/content_expansion.json` so the parkour game's large-scale growth is tracked as structured data. The blueprint records v1.5/v2/v3 stage targets, runner pose production, obstacle family work, medal/ghost systems, zone visual needs, audio needs, and legal safety rules.

Validation now checks that this blueprint exists, matches the current `primary_stage_count`, has increasing future target counts, and contains non-empty mechanic, visual, audio, production-slice, and legal-safety lists.

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; configured stage counts, manifests, localization files, and expansion blueprints are consistent.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-18 21:34:06 +03 +0300`.

### Files Changed
- `games/parkur-fail-simulator/godot/data/content_expansion.json`
- `scripts/validate_repo.py`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `games/parkur-fail-simulator/LOG.md`

### Next Step
- Convert the blueprint into the first real content slice: animated parkour runner, obstacle scenes, fail-smoke feedback, and ghost/medal persistence.

## [2026-05-18 21:53:48 +03 +0300] Mega-content implementation phase 1: 360-stage parkour spine and per-game manifests

### What Was Done
Implemented the first concrete phase of the mega-growth plan for `Parkour Fail Simulator`.

Changes:
- regenerated the campaign from `120` to `360` stages: `18 zones x 20 stages`
- updated the stage generator so future rebuilds preserve the 360 target
- added `mastery_goals` metadata to generated stages for later retention/deepening work
- replaced the old shared `godot/audio` symlink with a real per-game `godot/audio` folder
- copied only this game's runtime-needed audio into the per-game audio root
- added `godot/data/asset_manifest.json` for per-game runtime asset/audio provenance
- added `godot/data/content_catalog.json` with production targets: 70 obstacle variants, 40 costumes, 80 fail gallery cards, and 48 audio variants
- updated localization text and zone names through zone 18 in English and Turkish
- updated stage-count runtime constants from 15 to 20 per zone
- updated docs to describe the new 360-stage campaign spine

### Commands Run
- `python3 scripts/generate_stage_data.py`
- Result summary: regenerated `game_config.json` and `stages.json` with `360` parkour stages.
- `python3 scripts/bootstrap_mega_content.py`
- Result summary: created per-game manifests, content catalog, localization patches, real audio root, and runtime audio copies.
- `python3 scripts/validate_repo.py`
- Result summary: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully with the new data/audio layout; only the known Godot exit warning remained.

### Files Changed
- `scripts/generate_stage_data.py`
- `scripts/bootstrap_mega_content.py`
- `scripts/validate_repo.py`
- `games/parkur-fail-simulator/godot/data/game_config.json`
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/data/localization.json`
- `games/parkur-fail-simulator/godot/data/content_expansion.json`
- `games/parkur-fail-simulator/godot/data/content_catalog.json`
- `games/parkur-fail-simulator/godot/data/asset_manifest.json`
- `games/parkur-fail-simulator/godot/audio/`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `docs/REPO_SETUP.md`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and Assumptions
- The 360 stages are runtime-safe generated content; they are not yet hand-polished premium parkour routes.
- Zone rewards beyond the old eight entries use safe fallback behavior until unique costume production is implemented.
- The next visual leap still needs actual animated runner sprites, obstacle scenes, ghost replay, and fail-gallery presentation.

### Next Step
- Build the parkour vertical production slice: animated runner scene, first six obstacle scenes, ghost/medal persistence expansion, fail-smoke cards, and three-plus jump/land/bonk SFX variants.

## [2026-05-18 21:53:48 +03 +0300] Asset tooling checker added

### What Was Done
Added the shared free-tooling check needed before producing high-quality parkour sprite atlases, obstacle exports, fail cards, and audio variants.

### Commands Run
- `python3 scripts/check_asset_tooling.py`
- Result summary: Godot is available; Blender, ImageMagick `magick`, `ffmpeg`, `sox`, and the Python asset packages are currently missing.

### Files Changed
- `scripts/check_asset_tooling.py`
- `docs/TOOLING_PIPELINE.md`
- `README.md`
- `games/parkur-fail-simulator/LOG.md`

### Next Step
- Install or provide the missing tooling before the next asset-production slice.

## [2026-05-18 22:05:27 +03] Production atlas v1 generated, imported, and wired into runtime

### What Was Done
Converted the first high-quality visual slice for `Parkour Fail Simulator` from a plan into repo-owned runtime content.

Changes:
- installed/verified the free local asset tooling needed for atlas, image, and audio production
- generated `parkour_fail_production_atlas_v1.png` as an internal-original player/obstacle/costume/fail-card seed atlas
- improved the atlas generator so runtime cells no longer show debug text like group codes or numeric IDs; the sheet now uses in-world player, obstacle, costume, and fail/impact icon silhouettes
- wrote the atlas provenance source JSON under `godot/data/atlas_sources`
- registered the atlas in the per-game `asset_manifest.json` with `license_status = internal_original`
- marked the parkour content catalog entries as `atlas_seeded`
- added `PremiumCanvas.draw_atlas_cell(...)` to the shared renderer so atlas cells can be reused safely
- loaded the parkour atlas in the game runtime
- overlaid atlas cells on the player body so the runner reads less like a flat primitive block
- imported the new atlas through Godot so `.png.import` metadata exists beside the runtime PNG
- updated the tooling pipeline doc to reflect that Blender, ImageMagick, ffmpeg, sox, and Python asset packages are now available locally

### Commands Run
- `brew install imagemagick ffmpeg sox`
- Result summary: installed/confirmed image/audio command-line tooling.
- `brew install --cask blender`
- Result summary: installed/confirmed Blender at `/opt/homebrew/bin/blender`.
- `python3 -m pip install --user --upgrade pillow numpy svgwrite cairosvg soundfile`
- Result summary: installed/confirmed Python asset generation packages.
- `python3 scripts/check_asset_tooling.py`
- Result summary: passed; all required free asset tooling is available.
- `python3 scripts/generate_production_atlases.py`
- Result summary: generated the first internal-original production atlas for all four games, including this parkour atlas.
- `env HOME=/tmp/umuty-godot-parkour godot --headless --path games/parkur-fail-simulator/godot --import --quit-after 2`
- Result summary: Godot imported `parkour_fail_production_atlas_v1.png` successfully.
- `env HOME=/tmp/umuty-godot-parkour godot --headless --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully; only the known Godot exit resource warning remained.
- `python3 scripts/validate_repo.py`
- Result summary: passed after atlas generation/import/runtime wiring.

### Files Changed
- `scripts/generate_production_atlases.py`
- `scripts/check_asset_tooling.py`
- `docs/TOOLING_PIPELINE.md`
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `games/parkur-fail-simulator/godot/assets/generated/parkour_fail_production_atlas_v1.png`
- `games/parkur-fail-simulator/godot/assets/generated/parkour_fail_production_atlas_v1.png.import`
- `games/parkur-fail-simulator/godot/data/atlas_sources/parkour_fail_production_atlas_v1.json`
- `games/parkur-fail-simulator/godot/data/asset_manifest.json`
- `games/parkur-fail-simulator/godot/data/content_catalog.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour games live or die on character readability, fail comedy, and motion style.
- This step adds a manifest-safe sprite layer without disturbing physics, input, medals, or retry logic.
- The atlas structure leaves room for animated player states, 70 obstacle silhouettes, 40 costumes, and fail gallery cards.

### Risks and Assumptions
- The current atlas overlay is still a seed layer, not a finished animation system.
- No internet asset was imported in this step; everything generated here is internal original.
- Godot reports the same known exit resource warning as before; exit code is still `0`.

### Next Step
- Build actual run/jump/fall/bonk animation frames and connect obstacle/fail atlas cells to stage obstacle types.

## [2026-05-18 22:52:34 +03] Visual density pass + internal SFX variant system

### What Was Done
Deepened the first atlas slice so `Parkour Fail Simulator` has clearer obstacle/platform identity and less flat platform art.

Changes:
- added atlas-backed skins to platform surfaces using obstacle atlas cells
- added visual differences for drop, bounce, swing, and narrow platform kinds
- added crack lines to drop platforms, sparkle feedback to bounce platforms, and swing-line dressing to swing platforms
- added atlas-backed checkpoint and fake-finish markers
- kept the physics/platform rectangles intact so collision behavior does not change
- added `scripts/generate_sfx_variants.py` as a reusable internal-original SFX variant generator
- generated 9 new internal-original WAV files for `parkour_jump`, `parkour_fail`, and `parkour_goal`
- added source/provenance JSON files under `godot/data/audio_sources`
- registered every generated WAV in `godot/data/asset_manifest.json`
- imported the new WAV files through Godot so `.wav.import` metadata exists
- updated the runtime audio loader so each cue can choose among three variants before falling back to the original cue

### Commands Run
- `python3 scripts/generate_sfx_variants.py`
- Result summary: generated 9 parkour SFX variant WAV files and updated the per-game manifest.
- `env HOME=/tmp/umuty-godot-parkour godot --headless --path games/parkur-fail-simulator/godot --import --quit-after 2`
- Result summary: Godot imported the 9 new parkour WAV files successfully.
- `env HOME=/tmp/umuty-godot-parkour godot --headless --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully; only the known Godot exit resource warning remained.
- `python3 scripts/validate_repo.py`
- Result summary: passed; manifests, localization, 360-stage data, expansion blueprints, and content catalogs remain consistent.

### Files Changed
- `scripts/generate_sfx_variants.py`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/asset_manifest.json`
- `games/parkur-fail-simulator/godot/data/audio_sources/parkour_jump_variants.json`
- `games/parkur-fail-simulator/godot/data/audio_sources/parkour_fail_variants.json`
- `games/parkur-fail-simulator/godot/data/audio_sources/parkour_goal_variants.json`
- `games/parkur-fail-simulator/godot/audio/internal/variants/`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour readability depends on knowing what kind of platform is coming before the player jumps.
- Atlas skins and per-kind dressing make the same platform rectangles feel more authored without changing collision.
- SFX variants are important because jump/fail/retry loops repeat constantly in this genre.

### Risks and Assumptions
- Platform atlas skins are still overlay art; final art should become platform-specific sprite strips.
- The generated SFX variants are not mastered and may need loudness balancing on real devices.
- Further improvement should add bonk/fall particles and a ghost replay visual layer.

### Next Step
- Add player animation frames and fail-state visual cards tied to medal/ghost persistence.
## [2026-05-19 12:48:50 +03] Cross-game Godot scene smoke runner added

### What Was Done
Added and ran a shared QA runner that opens all four Umuty Godot projects headlessly.

Changes:
- added `scripts/run_godot_scene_smoke.py`
- the runner launches each game with `godot --headless --path <project> --scene res://scenes/main.tscn --quit-after 3`
- each game gets its own temporary `HOME` path under `/tmp` so editor/import state does not collide
- the runner writes a JSON report with status, return code, duration, known Godot exit warning flag, and output tail
- verified `Parkour Fail Simulator` main scene opens cleanly with return code `0`
- verified the full four-game matrix passed with `4` passed and `0` failed

### Commands Run
- `chmod +x scripts/run_godot_scene_smoke.py && python3 scripts/run_godot_scene_smoke.py --output /tmp/umuty_godot_scene_smoke.json --timeout 30`
- Result summary: `meme-dash-arena`, `merge-shitpost-market`, `parkur-fail-simulator`, and `chaos-street-arena` all passed.
- `python3 scripts/validate_repo.py`
- Result summary: passed; manifests, localization, 360-stage data, expansion blueprints, and content catalogs remain consistent.

### Files Changed
- `scripts/run_godot_scene_smoke.py`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Before adding deeper per-game smoke tests, every project needs a fast shared "does the main scene still open?" gate.
- This catches broken scripts, missing autoloads, missing scenes, and many asset import issues early.
- The runner gives us one repeatable command for the whole monorepo.

### Risks and Assumptions
- This is a scene-open smoke, not a gameplay completion test.
- The known Godot exit resource warning remains non-fatal because every scene returned code `0`.
- Deeper Parkour-specific smoke should still be added for jump/fall/retry, checkpoint-lite behavior, medal timing, save, and localization switching.

### Next Step
- Add gameplay-level smoke coverage for Parkour Fail Simulator's quick retry, fail state, checkpoint-lite flow, and medal result.
## [2026-05-19 12:54:33 +03] Gameplay smoke coverage added and unified runner passed

### What Was Done
Added gameplay-level smoke coverage for `Parkour Fail Simulator` and created a unified four-game gameplay smoke runner.

Changes:
- added `--smoke-test`, `--smoke-output`, and `--smoke-label` runtime args to the Parkour Godot project
- added an internal smoke flow that starts stage `1`, verifies playable state and platform generation, forces a clean win, and validates saved clear/time/medal
- added a checkpoint layout smoke step that starts stage `4` and verifies checkpoint marker generation
- added a fail-flow smoke step that starts stage `2`, forces failure, and validates the fail result returns to menu
- added locale toggle verification inside the smoke flow
- wrote a per-game smoke JSON report with results and failures
- added `scripts/run_gameplay_smoke.py`, which runs all four games with their gameplay smoke modes and writes a combined report
- verified Parkour gameplay smoke passed with `3` steps and `0` failures
- verified the full four-game gameplay smoke suite passed with `4` games, `14` total gameplay steps, and `0` failures

### Commands Run
- `rm -f /tmp/parkour_fail_smoke.json && env HOME=/tmp/umuty-godot-parkour-smoke godot --headless --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --smoke-test --smoke-output=/tmp/parkour_fail_smoke.json --smoke-label=gameplay`
- Result summary: Parkour gameplay smoke passed with `stage_win_save`, `checkpoint_layout`, and `stage_fail_result`.
- `chmod +x scripts/run_gameplay_smoke.py && rm -rf /tmp/umuty_gameplay_smoke && python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke/summary.json --timeout 60 --label=all_games_gameplay`
- Result summary: all four games passed; Meme `2` steps, Merge `3` steps, Parkour `3` steps, Chaos `6` steps.
- `python3 scripts/validate_repo.py`
- Result summary: passed; manifests, localization, 360-stage data, expansion blueprints, and content catalogs remain consistent.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/run_gameplay_smoke.py`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour needed proof that generated platforms, win/save, checkpoint layout, fail result, and localization still work after visual expansion.
- The checkpoint check protects a retention-critical feature because fast retry/checkpoint-lite is central to this game.
- The unified runner gives future agents one command to catch broad gameplay regressions.

### Risks and Assumptions
- This smoke force-completes and force-fails stages; it does not physically traverse every obstacle pack.
- Future Parkour QA should add jump/fall/retry simulation for swing bars, timed drops, bounce boxes, narrow steps, and fake finishes.

### Next Step
- Add Parkour obstacle-pack smoke and richer fail gallery polish for replayable comedy moments.
## [2026-05-19 12:57:46 +03] Expanded gameplay smoke samples added

### What Was Done
Expanded Parkour gameplay smoke coverage beyond basic win/fail/checkpoint checks.

Changes:
- added obstacle-pack sample coverage for:
  - `short_gap`
  - `swing_bar`
  - `timed_drop`
  - `bounce_box`
  - `narrow_step`
  - `fake_finish`
- added a helper that finds the first stage containing each obstacle pack from generated stage data
- verified each sampled obstacle-pack stage starts and generates platforms
- verified `timed_drop` stages generate drop platforms
- verified `bounce_box` stages generate bounce platforms
- verified `fake_finish` stages generate a fake finish marker
- reran the unified gameplay smoke runner after expanding all game suites

### Commands Run
- `rm -rf /tmp/umuty_gameplay_smoke_expanded && python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_expanded/summary.json --timeout 60 --label=expanded_gameplay`
- Result summary: all four games passed; Meme `3` steps, Merge `4` steps, Parkour `4` steps, Chaos `6` steps, total `17` gameplay smoke steps.
- `python3 scripts/validate_repo.py`
- Result summary: passed.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour's replay value depends on obstacle-pack variety, so smoke tests should sample each pack family.
- This protects generated stage data and platform construction before we deepen animations, fail gallery, and ghost/retry systems.

### Risks and Assumptions
- The smoke validates platform generation contracts, not full physical traversal.
- Future input simulation should jump across representative stages and intentionally trigger fail/retry moments.

### Next Step
- Add movement simulation smoke for timed drops, bounce platforms, fake finishes, and quick retry.
## [2026-05-19 13:05:39 +03] Platform mechanics smoke and full QA gate added

### What Was Done
Expanded Parkour smoke from obstacle-pack contract checks into direct platform mechanics and added the full local QA gate.

Changes:
- strengthened checkpoint smoke by actually calling `_respawn_from_checkpoint()`
- verified checkpoint respawn decreases `respawn_left`
- verified checkpoint respawn restores player position to the checkpoint
- added `platform_mechanic_samples` smoke step
- directly tested timed-drop platforms by landing on a drop platform, verifying it triggers, advancing its timer, and verifying it deactivates
- directly tested bounce platforms by landing on a bounce platform and verifying bounce velocity is applied
- added `scripts/run_all_qa.py`, a single local QA command that runs validator, tooling check, scene smoke, and gameplay smoke
- verified Parkour gameplay smoke now reports `5` steps
- verified full QA passed with `4` QA stages and `0` failures

### Commands Run
- `rm -rf /tmp/umuty_gameplay_smoke_mechanics && python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_mechanics/summary.json --timeout 60 --label=mechanics`
- Result summary: all four games passed with `20` total gameplay smoke steps.
- `chmod +x scripts/run_all_qa.py && rm -rf /tmp/umuty_full_qa && python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa --label=mechanics_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/run_all_qa.py`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour lives or dies on platform feel; drop, bounce, checkpoint, and fail mechanics need direct regression coverage.
- One full QA command reduces agent handoff mistakes.

### Risks and Assumptions
- This does not yet simulate continuous player movement across the whole stage.

### Next Step
- Add horizontal movement simulation over representative obstacle packs and quick-retry smoke.
## [2026-05-19 13:12:41 +03] Mobile touch movement added and smoke-tested

### What Was Done
Added the first real mobile-control layer for Parkour Fail Simulator.

Changes:
- added three gameplay-only touch buttons: left, right, and jump
- implemented held left/right touch movement through a `touch_move_axis`
- merged touch movement with keyboard movement so desktop controls remain intact
- added a shared jump action helper so keyboard and touch use the same grounded-jump rule
- added touch button visibility management for menu versus gameplay states
- reset touch movement when returning to menu or starting a new stage
- added localized English/Turkish labels for the touch buttons
- added disabled-state feedback for jump when the player is not grounded
- added a new `touch_controls` smoke step
- smoke verifies right-axis hold, neutral release, left-axis hold, and grounded jump velocity

### Commands Run
- `python3 -m json.tool games/parkur-fail-simulator/godot/data/localization.json >/tmp/parkour_loc.json`
- Result summary: localization JSON parsed successfully.
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_touch/summary.json --timeout 60 --label=touch_controls`
- Result summary: all four games passed; Meme `5` steps, Merge `5` steps, Parkour `6` steps, Chaos `6` steps, total `22` gameplay smoke steps.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/localization.json`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour cannot feel like a real mobile game if movement exists only through keyboard axes.
- Held touch movement is closer to actual phone play than one-shot button presses.
- The smoke test protects core movement before we invest more into animation, fail clips, and stage traversal.

### Risks and Assumptions
- This is functional touch support, not final mobile UX art.
- Button placement is tuned for the current 1280x720 landscape layout and may need device-safe-area refinement later.
- Smoke calls the touch handlers directly; later Appium/device tests should tap the actual screen coordinates.

### Next Step
- Add real horizontal traversal smoke across short-gap, timed-drop, bounce, fake-finish, and quick-retry stages.
## [2026-05-19 13:15:43 +03] Continuous touch motion and quick retry smoke added

### What Was Done
Expanded Parkour smoke beyond direct touch-handler checks into actual frame-based movement and retry flow.

Changes:
- added `continuous_touch_motion` smoke step
- smoke starts stage 1, holds the right touch button, runs `_process()` for four 30 FPS ticks, releases the button, and verifies the player moved forward
- added `quick_retry_flow` smoke step
- smoke intentionally fails stage 2, presses the retry button, and verifies the same stage restarts into play mode
- preserved the existing final fail-result smoke so fail menu behavior remains separately covered
- reran the all-game gameplay smoke suite after the movement expansion

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_motion/summary.json --timeout 60 --label=motion_controls`
- Result summary: all four games passed; Meme `5` steps, Merge `5` steps, Parkour `8` steps, Chaos `6` steps, total `24` gameplay smoke steps.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Axis checks prove input state changes, but frame-based movement proves the character actually moves in gameplay.
- Fast retry is critical for Parkour's feel; a fail game without instant retry becomes frustrating quickly.
- These checks protect the mobile-control layer before we deepen obstacle traversal.

### Risks and Assumptions
- Continuous movement smoke currently samples the safe opening platform only.
- Later smoke should traverse representative gaps, timed drops, bounce platforms, and fake finish stages.

### Next Step
- Add movement smoke over timed drops, bounce platforms, fake finish, and short-gap jumps.

## [2026-06-04 16:11:23 +03] AAAAA production handoff contract added

### What Was Done
Created a Turkish AI handoff and production contract for the full Umuty four-game line before the current chat is closed.

Changes:
- documented the user's non-negotiable quality direction: AAA/AAAAA-level aspiration, no cheap placeholder thinking, no "temporary good enough" mindset, no deferred polish for touched sections
- recorded the active single-source workspace as `/Volumes/ZA/Umuty`
- summarized completed work across brand, repo, shared core, localization, 360-stage data, manifests, QA tooling, mobile setup, and external disk relocation
- captured the required future workflow for agents: read the handoff first, validate before claiming stability, log every meaningful mutation, keep Turkish/English localization, and preserve legal provenance
- added game-specific growth targets for Meme Dash Arena, Merge Meme Market, Parkour Fail Simulator, and Chaos Street Arena
- reinforced that Parkour Fail Simulator must grow toward production-grade character motion, fail comedy, obstacle scenes, ghost replay, medal mastery, fail gallery, and polished stages rather than prototype-level closure

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: validation passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.

### Files Changed
- `docs/AI_HANDOFF_AAAAA_PRODUCTION_CONTRACT_TR.md`
- `games/meme-dash-arena/LOG.md`
- `games/merge-shitpost-market/LOG.md`
- `games/parkur-fail-simulator/LOG.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- The current chat is expected to close, so future agents need a single, explicit, Turkish continuation contract that preserves the user's quality bar and prevents the project from being treated as a small prototype.
- Parkour Fail Simulator shares the global Umuty quality standard, so the repo-level handoff must be visible in its game log too.

### Risks and Assumptions
- This step adds documentation and does not change Parkour runtime behavior.
- The handoff is intentionally strict; future agents must treat it as a production standard, not as optional inspiration.

### Next Step
- Continue from `/Volumes/ZA/Umuty`, read `docs/AI_HANDOFF_AAAAA_PRODUCTION_CONTRACT_TR.md` first, then begin the next production-grade visual/audio/gameplay pass without lowering scope.

## [2026-06-04 00:47:45 +03] External workspace accepted after repaired copy and source-ready verification

### What Was Done
Rechecked the external APFS volume after the user reconnected it and accepted `/Volumes/ZA/Umuty` as the active workspace for future work.

Changes and observations:
- confirmed the external physical disk is visible as `/dev/disk18`
- confirmed APFS container `/dev/disk19` mounts volume `ZA` at `/Volumes/ZA`
- confirmed `/Volumes/ZA` has roughly `219GiB` free space
- ran a fresh APFS verification on `/Volumes/ZA`; filesystem check returned exit code `0`
- ran a write/read/delete smoke test directly on `/Volumes/ZA`; it passed
- repaired the existing external copy from `/Users/macbook/Documents/New project` to `/Volumes/ZA/Umuty` with source as authority
- first attempted the project repair helper without pruning; it became too slow because stale/generated build files had to be hashed
- stopped the slow repair/checksum attempts and used `rsync -a --delete` to reconcile the target with the source tree
- confirmed source and target entry sets match at metadata/size level: `source_entries=12807`, `target_entries=12807`, `missing=0`, `extra=0`, `changed_meta_or_size=0`
- ran a source-ready byte hash pass that excludes generated/cache directories: `.godot`, `games/*/godot/android/build`, and `games/*/godot/build`
- confirmed the source-ready byte hash pass completed with `mismatches=0`
- confirmed the external repo remote still points at `https://github.com/UmutAmal/Umut`
- confirmed `python3 scripts/check_single_source_ready.py` passes from `/Volumes/ZA/Umuty`
- confirmed `python3 scripts/validate_repo.py` passes from `/Volumes/ZA/Umuty`

### Commands Run
- `diskutil list`
- `diskutil list external physical`
- `ls -la /Volumes`
- `df -h`
- `diskutil verifyVolume /Volumes/ZA`
- `printf 'umuty-write-test\n' > /Volumes/ZA/.codex_write_test_* && cat ... && rm ...`
- `python3 scripts/repair_workspace_copy.py --source "/Users/macbook/Documents/New project" --destination "/Volumes/ZA/Umuty" --workers 8 --verify-rounds 3 --repair-passes 3`
- `rsync -a --delete --stats "/Users/macbook/Documents/New project/" "/Volumes/ZA/Umuty/"`
- custom Python metadata/size tree comparison for `/Users/macbook/Documents/New project` vs `/Volumes/ZA/Umuty`
- custom Python source-ready SHA-256 comparison excluding generated/cache directories
- `git status --short`
- `git remote -v`
- `python3 scripts/check_single_source_ready.py`
- `python3 scripts/validate_repo.py`

### Files Changed
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- The earlier May 27 external copy was correctly rejected because the disk produced I/O errors.
- On this pass the volume mounted cleanly, APFS verification passed, direct writes worked, and the external repo passed project validators.
- Full byte hashing of generated `.godot` and build intermediate files was not accepted as the source-of-truth gate because those generated files caused OS-level read stalls and can be regenerated.
- The source-ready set is the real project memory: code, scenes, data, assets, audio, docs, store metadata, scripts, and git repository state.

### Risks and Assumptions
- Generated cache/build directories exist on the external copy but were not fully SHA-256 rechecked because they stalled on small generated `.import` and Android intermediate files.
- If generated build artifacts are needed later, regenerate them from the external workspace rather than treating old cache bytes as authoritative.
- Future work should use `/Volumes/ZA/Umuty` as the active workspace, not `/Users/macbook/Documents/New project`.

### Next Step
- Continue all development from `/Volumes/ZA/Umuty` and rerun project validators from that path before any commit, push, export, or store-ready decision.

## [2026-06-04 15:57:12 +03] Internal duplicate workspace removed after external verification

### What Was Done
Prepared to remove the old internal duplicate workspace at `/Users/macbook/Documents/New project` after accepting `/Volumes/ZA/Umuty` as the active workspace.

Verification before deletion:
- confirmed `/Volumes/ZA/Umuty` exists and is the current working directory
- confirmed `/Users/macbook/Documents/New project` still existed before deletion
- confirmed `/Volumes/ZA` is mounted and writable
- confirmed the external project passes `python3 scripts/validate_repo.py`
- confirmed the external project passes `python3 scripts/check_single_source_ready.py`
- confirmed the old internal duplicate was about `76M`
- kept `/Volumes/ZA/Umuty` as the only active project workspace

### Commands Run
- `pwd && test -d "/Volumes/ZA/Umuty" && test -d "/Users/macbook/Documents/New project" && echo paths_ok`
- `df -h / /Volumes/ZA`
- `du -sh "/Users/macbook/Documents/New project" "/Volumes/ZA/Umuty"`
- `python3 scripts/validate_repo.py && python3 scripts/check_single_source_ready.py`

### Files Changed
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- The old internal duplicate was no longer the trusted source after the external workspace passed validation and byte-level project checks.
- Removing the duplicate avoids future confusion about which workspace is active.

### Risks and Assumptions
- This is intentionally destructive for the old duplicate path.
- Future work must use `/Volumes/ZA/Umuty`.

### Next Step
- Delete `/Users/macbook/Documents/New project` and verify it no longer exists.
## [2026-05-20 01:30:50 +03] Real gap-jump motion smoke added

### What Was Done
Added a real frame-based gap-jump smoke test for Parkour Fail Simulator.

Changes:
- added `_smoke_run_gap_jump_motion()`
- smoke starts stage 1
- positions the player near the edge of the opening platform
- holds right touch movement through `_on_touch_right_down()`
- triggers grounded jump through `_try_jump_action()`
- advances real physics with `_process(1.0 / 60.0)` for up to 96 frames
- tracks jump peak height
- passes only if the player lands on the next platform while still in play mode
- releases touch movement after the sample
- added `gap_jump_motion` gameplay smoke step
- Parkour gameplay smoke now reports `9` steps
- all-game gameplay smoke now reports `29` total steps

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_parkour_gap/summary.json --timeout 60 --label=parkour_gap_jump`
- Result summary: all four games passed; Meme `6` steps, Merge `6` steps, Parkour `9` steps, Chaos `8` steps, total `29` gameplay smoke steps.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_parkour_gap --label=parkour_gap_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Previous Parkour smoke proved touch movement and direct platform rules, but not a real jump over a playable gap.
- This test is closer to actual player feel because it uses the real `_process()` loop, gravity, horizontal movement, and landing collision.

### Risks and Assumptions
- The test currently samples the first short-gap stage only.
- Timed-drop, bounce, and fake-finish traversal still need longer motion-specific smoke.

### Next Step
- Add movement smoke over timed drops, bounce platforms, and fake finish.
## [2026-05-20 01:37:42 +03] Timed-drop, bounce, and fake-finish process motion smoke added

### What Was Done
Expanded Parkour Fail Simulator motion smoke so representative obstacle mechanics are now tested through real `_process()` ticks.

Changes:
- added `_smoke_run_obstacle_motion_samples()`
- added `_smoke_run_landing_motion()`
- added `_smoke_run_fake_finish_motion()`
- timed-drop sample starts a timed-drop stage, positions the player above a drop platform, falls through `_process(1.0 / 12.0)`, verifies landing triggers the timer, then advances process ticks until the platform deactivates
- bounce sample starts a bounce stage, positions the player above a bounce platform, falls through `_process(1.0 / 12.0)`, verifies bounce velocity, then advances frames and verifies the player lifts upward
- fake-finish sample starts a fake-finish stage, holds right touch movement, advances real frames until the fake finish triggers, then verifies backward/upward knockback
- added `obstacle_motion_samples` gameplay smoke step
- Parkour gameplay smoke now reports `10` steps
- all-game gameplay smoke now reports `31` total steps

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_parkour_obstacle_motion/summary.json --timeout 60 --label=parkour_obstacle_motion`
- Result summary: all four games passed; Meme `7` steps, Merge `6` steps, Parkour `10` steps, Chaos `8` steps, total `31` gameplay smoke steps.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_parkour_obstacle_motion --label=parkour_obstacle_motion_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Gap-jump coverage proved base traversal, but obstacle-specific traversal needed its own process-level checks.
- These tests protect the feel of timed-drop pressure, bounce recovery, and fake-finish comedy knockback.

### Risks and Assumptions
- These are representative single-obstacle process samples, not full multi-platform speedrun paths.
- Later smoke should test longer chained traversal and medal-speed pacing.

### Next Step
- Add longer multi-platform traversal and medal-speed smoke.
## [2026-05-20 01:41:33 +03] Cross-game Merge solver QA rerun

### What Was Done
Reran Parkour Fail Simulator inside the expanded all-game QA suite after Merge Meme Market gained pair-plan mission solver smoke.

Changes:
- no Parkour runtime code was changed in this step
- confirmed Parkour still reports `10` gameplay smoke steps
- confirmed touch controls, continuous motion, gap jump, obstacle motion, quick retry, platform mechanics, fake-finish knockback, checkpoint, win/save, and fail-result coverage still passes
- confirmed the all-game gameplay total increased to `32` steps without breaking Parkour
- updated the central QA document with the latest clean full-QA run

### Commands Run
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_merge_solver --label=merge_solver_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.
- Gameplay summary: Meme `7` steps, Merge `7` steps, Parkour `10` steps, Chaos `8` steps, total `32` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour was intentionally checked as part of the full four-game QA gate even though this implementation focused on Merge.

### Risks and Assumptions
- Parkour still needs longer multi-platform traversal and medal-speed smoke.

### Next Step
- Add longer multi-platform traversal and medal-speed smoke.
## [2026-05-20 01:34:05 +03] Cross-game Meme delta-route QA rerun

### What Was Done
Reran Parkour Fail Simulator inside the expanded all-game QA suite after Meme Dash Arena gained delta-based route motion smoke.

Changes:
- no Parkour runtime code was changed in this step
- confirmed Parkour still reports `9` gameplay smoke steps
- confirmed touch controls, continuous motion, gap jump, quick retry, platform mechanics, fake-finish knockback, checkpoint, win/save, and fail-result coverage still passes
- confirmed the all-game gameplay total increased to `30` steps without breaking Parkour
- updated the central QA document with the latest clean full-QA run

### Commands Run
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_meme_delta --label=meme_delta_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.
- Gameplay summary: Meme `7` steps, Merge `6` steps, Parkour `9` steps, Chaos `8` steps, total `30` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour was intentionally checked as part of the full four-game QA gate even though this implementation focused on Meme.

### Risks and Assumptions
- Parkour still needs movement smoke over timed drops, bounce platforms, and fake finish.

### Next Step
- Add movement smoke over timed drops, bounce platforms, and fake finish.
## [2026-05-20 01:27:06 +03] Cross-game Chaos impact QA rerun

### What Was Done
Reran Parkour Fail Simulator inside the expanded all-game QA suite after Chaos Street Arena gained impact telemetry and thrown-prop hit smoke.

Changes:
- no Parkour runtime code was changed in this step
- confirmed Parkour still reports `8` gameplay smoke steps
- confirmed touch controls, continuous motion, quick retry, platform mechanics, fake-finish knockback, checkpoint, win/save, and fail-result coverage still passes
- confirmed the all-game gameplay total increased to `28` steps without breaking Parkour
- updated the central QA document with the latest clean full-QA run

### Commands Run
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_chaos_impact --label=chaos_impact_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.
- Gameplay summary: Meme `6` steps, Merge `6` steps, Parkour `8` steps, Chaos `8` steps, total `28` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour was intentionally checked as part of the full four-game QA gate even though this implementation focused on Chaos.

### Risks and Assumptions
- Parkour still needs longer movement smoke over timed drops, bounce platforms, fake finish, and short-gap jumps.

### Next Step
- Add movement smoke over timed drops, bounce platforms, fake finish, and short-gap jumps.
## [2026-05-19 13:21:22 +03] Cross-game Merge natural action smoke rerun

### What Was Done
Reran Parkour Fail Simulator inside the expanded all-game gameplay smoke suite after Merge natural board-action smoke was added.

Changes:
- no Parkour runtime code was changed in this step
- confirmed Parkour still reports `8` gameplay smoke steps
- confirmed touch controls, continuous touch motion, quick retry, platform mechanics, fake-finish knockback, checkpoint, win/save, and fail-result coverage still passes
- confirmed the all-game gameplay total increased to `26` steps without breaking Parkour
- updated the central QA document with the latest clean coverage count

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_merge_natural/summary.json --timeout 60 --label=merge_natural_actions`
- Result summary: all four games passed; Meme `6` steps, Merge `6` steps, Parkour `8` steps, Chaos `6` steps, total `26` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Parkour was intentionally checked as part of the all-game suite even though this change focused on Merge.

### Risks and Assumptions
- Parkour still needs longer movement smoke over timed drops, bounce platforms, fake finish, and short-gap jumps.

### Next Step
- Add movement smoke over timed drops, bounce platforms, fake finish, and short-gap jumps.
## [2026-05-19 13:18:23 +03] Fake-finish knockback smoke added

### What Was Done
Expanded Parkour platform mechanics smoke to verify fake-finish behavior, not only fake-finish generation.

Changes:
- after the bounce-platform check, the smoke starts a generated `fake_finish` stage
- positions the player just past the fake finish trigger
- runs `_process()` for one 60 FPS tick
- verifies `fake_finish_triggered` becomes true
- verifies the player receives backward and upward knockback
- records the fake-finish stage inside the existing `platform_mechanic_samples` smoke payload
- reran the all-game gameplay smoke suite

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_route_sequence/summary.json --timeout 60 --label=route_sequence`
- Result summary: all four games passed; Meme `6` steps, Merge `5` steps, Parkour `8` steps, Chaos `6` steps, total `25` gameplay smoke steps.

### Files Changed
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Rationale
- Fake finish is one of Parkour's main comedy mechanics; it should be protected as behavior, not just data.
- The knockback check makes sure the gag remains visible and mechanical after future physics changes.

### Risks and Assumptions
- The smoke triggers fake finish by direct positioning rather than traversing to it from the stage start.
- Later movement smoke should actually run toward fake finish through the platform layout.

### Next Step
- Add movement smoke over timed drops, bounce platforms, fake finish, and short-gap jumps.
## [2026-06-04 17:18:36 +03] Real production sprint: fail-gallery collection and store tutorial briefing pass

### Summary
- Added a persistent `fail_gallery` collection capped at 24 clips so failed runs become saved learning/postcard moments.
- Wired fail clips into result/menu text, loadout status, and a latest-clip summary line with bilingual EN/TR copy.
- Added a visible fail-gallery postcard layer to the route backdrop so the collection has an in-scene visual identity.
- Added store screenshot role and tutorial tip metadata to every stage and surfaced those fields in the stage briefing line.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/localization.json`
- `games/parkur-fail-simulator/godot/data/stages.json`
- `scripts/enrich_store_tutorial_metadata.py`
## [2026-06-04 18:57:19 +03] Real production sprint: training milestones and timing-ribbon onboarding pass

### Summary
- Added persistent `training_milestones` for clean runs, medal pace, gold timing, checkpoint recovery, fail clip review, and fake-finish reading.
- Wired training milestone count, latest milestone, and next goal into the menu/detail flow with bilingual EN/TR copy.
- Added a visible timing-ribbon layer to the route backdrop so success/failure lessons become a readable in-game coaching surface.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/localization.json`
## [2026-06-04 19:05:03 +03] Real production sprint: next-run notes and retry/medal session polish pass

### Summary
- Added persistent `training_notes` to record the next useful run action after clean runs and fails, including medal replay, checkpoint speed, fake-finish reading, checkpoint recovery, and jump timing.
- Wired next-run notes into clear/fail/zone reward result text and menu detail with bilingual EN/TR copy.
- Added visible training note cards to the route backdrop so retry advice becomes an in-game coaching surface.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/localization.json`
## [2026-06-04 19:12:48 +03] Real production sprint: metadata-backed store showcase shot deck

### Summary
- Added stage-side store showcase metadata for all 360 Parkour Fail Simulator stages, including showcase slot, priority, bilingual title/subtitle, and stage badge fields.
- Wired showcase metadata into stage briefing and a visible route showcase marker so store-shot composition is represented in-game.
- Regenerated store screenshot candidates through the stage metadata deck, increasing output to five screenshots per locale/target.

### Files touched
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/enrich_store_showcase_metadata.py`
- `scripts/generate_store_screenshots.py`
- `store/parkur-fail-simulator/screenshots/screenshot_manifest.json`
## [2026-06-04 19:24:48 +03] Real production sprint: stunt cinematic feedback pulse pass

### Summary
- Added persistent stunt pulse state so Parkour Fail Simulator can carry visual feedback through play, fail, and result/menu states.
- Added a stunt-specific pulse draw layer with radial glow, comic burst, arc trails, sparkles, and speed streaks that stays below platform/player readability.
- Wired fake-finish knockback, checkpoint activation, stage clears, zone rewards, and fails into the pulse system alongside existing SFX/flash/result panel feedback.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
## [2026-06-04 19:33:49 +03] Real production sprint: stunt tactile shake feedback pass

### Summary
- Added stunt shake state and decay so Parkour Fail Simulator reacts physically to fake finishes, checkpoints, clears, and fails.
- Applied the shake as a world draw transform and reset before flash overlay so HUD/result readability remains stable.
- Tuned lighter checkpoint shake and stronger fake-finish/fail shake to match the comedy physics beat.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
## [2026-06-04 19:40:14 +03] Real production sprint: stunt story arc content pass

### Summary
- Added expanded bilingual story arc metadata to all 360 Parkour Fail Simulator stages: chapter, stakes, rival, mood, card title, and deterministic card seed.
- Wired story arc, stakes, rival, and mood fields into the stage briefing text.
- Added a visible route story arc card using existing production atlas art, timing markers, and sparkle treatment.

### Files touched
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/enrich_story_arc_metadata.py`
## [2026-06-04 19:57:19 +03] Real production sprint: stunt setpiece identity pass

### Summary
- Added bilingual setpiece identity metadata to all 360 Parkour Fail Simulator stages: identity, actor, action, ambient detail, challenge callout, reward flavor, intensity, icon seed, palette slot, and pattern id.
- Wired setpiece intensity, pattern, palette slot, and icon seed into route markers, rhythm/recovery/medal/fake-finish visual variants, and a stage identity rail.
- Expanded stage briefing text with setpiece actor/action/ambient/callout/reward details so the fail-comedy route, medal chase, and store-shot composition share the same scene beat.

### Files touched
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/enrich_setpiece_identity_metadata.py`
## [2026-06-04 20:11:48 +03] Real production sprint: stunt mastery contract pass

### Summary
- Added bilingual mastery contract metadata to all 360 Parkour Fail Simulator stages, including primary/secondary goals, reward/pressure copy, difficulty, meter slots, pattern id, and deterministic icon seed.
- Added a visible route mastery contract card that turns gold-time and no-fall goals into medal lanes, no-fall rings, ghost splits, and atlas-backed icons.
- Expanded stage briefing text with mastery contract, primary/secondary target, pressure, and mastery reward details so replay goals are readable before each run.

### Files touched
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/enrich_mastery_contract_metadata.py`
## [2026-06-04 20:18:33 +03] Real production sprint: stunt audio direction pass

### Summary
- Added bilingual audio direction metadata to all 360 Parkour Fail Simulator stages, including audio card title, mood, layer, event cue, music intensity, pitch, volume, stinger, icon seed, and pattern id.
- Wired stage music volume and pitch into `_sync_music()` so menu preview and active runs can carry route-specific medal/fail rhythm without adding copyrighted assets.
- Added stage-start stinger playback from existing safe SFX cues and expanded briefing text with audio mood/layer/cue/stinger details.

### Files touched
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/enrich_audio_direction_metadata.py`
## [2026-06-05 00:11:13 +03] Real production sprint: stunt progression map pass

### Summary
- Added bilingual progression-map metadata to all 360 Parkour Fail Simulator stages, including map title, node label, route hint, unlock hint, node seed, path index, total nodes, arc progress, tier, and pattern id.
- Added stunt progression node labels to the stage selector so unlocked roofs read like a route instead of a flat list.
- Added a visible route progression strip with roof/medal/checkpoint variants and expanded briefing text with map/node/route/unlock details.

### Files touched
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/enrich_progression_map_metadata.py`
## [2026-06-05 00:17:39 +03] Store production sprint: stunt screenshot approval gate pass

### Summary
- Added a machine-readable screenshot approval plan for all 30 Parkour Fail Simulator store screenshot candidates across EN/TR and Apple/Google targets.
- Linked each candidate to runtime project, scene, stage id, locale, target size, acceptance criteria, review evidence requirements, and pending upload-preview/live-capture approval status.
- Wired screenshot approval counts into the shared store-ready status flow so pending screenshot review remains a tracked strict release gate rather than a loose note.

### Files touched
- `store/parkur-fail-simulator/screenshots/screenshot_approval_plan.json`
- `store/parkur-fail-simulator/screenshots/screenshot_manifest.json`
- `scripts/generate_store_screenshot_approval_plan.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_ready_status.py`
## [2026-06-05 00:32:43 +03] Store production sprint: stunt live-capture job manifest pass

### Summary
- Added a machine-readable live-capture job manifest for all 30 Parkour Fail Simulator store screenshot candidates across EN/TR and Apple/Google targets.
- Linked every screenshot approval entry to a capture job id, pending capture status, expected live-capture output path, review packet path, runtime stage, target size, headless readiness command, and store upload-preview contract.
- Wired live-capture job counts into the store metadata validator and shared store-ready status flow so missing capture evidence is a tracked release blocker instead of an informal note.

### Files touched
- `store/parkur-fail-simulator/screenshots/live_capture_jobs.json`
- `store/parkur-fail-simulator/screenshots/screenshot_approval_plan.json`
- `store/parkur-fail-simulator/screenshots/screenshot_manifest.json`
- `store/LIVE_CAPTURE_JOBS.md`
- `scripts/generate_store_live_capture_jobs.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_ready_status.py`
## [2026-06-05 00:56:29 +03] Store production sprint: stunt runtime store-capture mode pass

### Summary
- Added `--store-capture` runtime support to Parkour Fail Simulator with stage, locale, output path, review packet path, and target dimension arguments.
- The capture mode opens the requested stunt stage, positions the runner on a live platform sequence with checkpoint/run feedback, writes an exact-size PNG, and writes a JSON evidence packet with engine, stage, locale, dimensions, output path, and command args.
- Added the shared store live-capture runner script so stunt screenshot jobs can be planned or executed from the generated job manifest instead of relying on manual notes.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `store/parkur-fail-simulator/screenshots/live_capture_jobs.json`
- `scripts/run_store_live_capture_jobs.py`
- `scripts/generate_store_live_capture_jobs.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_ready_status.py`
## [2026-06-05 09:30:21 +03] Store production sprint: stunt all live-capture evidence pass

### Summary
- Produced all 30 Parkour Fail Simulator live runtime store screenshots across EN/TR and Apple/Google targets under `store/parkur-fail-simulator/screenshots/live_captures/`.
- Wrote the matching 30 JSON review packets under `store/parkur-fail-simulator/screenshots/live_capture_evidence/`, with engine, stage, locale, dimensions, output path, and command args.
- Added `scripts/apply_store_live_capture_results.py` so passed runner summaries are verified against the real store paths before manifests can be marked `captured_for_review`.
- Updated the Parkour screenshot approval plan, screenshot manifest, live-capture job manifest, store live-capture status page, and store-ready status report to show `0/30` pending capture jobs and `30/30` captured-for-review jobs.
- Strengthened store metadata validation so captured live evidence must have a real RGB PNG, exact target dimensions, a passed review packet, matching stage id, and matching locale.

### Commands run
- `python3 scripts/run_store_live_capture_jobs.py --timeout 60 --output /tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json` -> passed `120/120` total live-capture jobs, including `30/30` for Parkour Fail Simulator.
- `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json --dry-run` -> verified `120` jobs without mutation.
- `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json` -> applied `120` jobs as `captured_for_review`.
- `python3 scripts/run_store_live_capture_jobs.py --dry-run --output /tmp/umuty_store_live_capture_jobs_dry_run/live_capture_summary.json` -> planned `120/120` jobs for status evidence.
- `python3 -m py_compile scripts/apply_store_live_capture_results.py scripts/run_store_live_capture_jobs.py scripts/validate_store_metadata.py scripts/generate_store_ready_status.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed for all four games.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_store_live_capture_all_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=store_live_capture_all` -> full QA passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store status with full QA and live-capture evidence.

### Files touched
- `store/parkur-fail-simulator/screenshots/live_captures/`
- `store/parkur-fail-simulator/screenshots/live_capture_evidence/`
- `store/parkur-fail-simulator/screenshots/live_capture_jobs.json`
- `store/parkur-fail-simulator/screenshots/screenshot_approval_plan.json`
- `store/parkur-fail-simulator/screenshots/screenshot_manifest.json`
- `store/LIVE_CAPTURE_JOBS.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `docs/QA_TESTING.md`
- `scripts/apply_store_live_capture_results.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_ready_status.py`

### Risks and assumptions
- Captures were produced with the installed desktop Godot renderer `4.6.2.stable`; the project target remains documented as Godot 4.6.1 until engine pinning is refreshed.
- Screenshot approval remains pending because App Store Connect / Google Play upload-preview crop/readability review, reviewer initials/date, and final approval decisions are still required.
- These captures are live runtime evidence, not physical-device performance evidence.

### Next step
- Move Parkour Fail Simulator screenshots through upload-preview/final approval, then continue Android/iOS export, launch, and performance evidence.
## [2026-06-05 09:38:07 +03] Store production sprint: stunt live-capture submission promotion pass

### Summary
- Promoted all 30 Parkour Fail Simulator verified live runtime captures into the actual store screenshot submission paths under `store/parkur-fail-simulator/screenshots/<locale>/<target>/`.
- Added SHA-256 backed promotion metadata so every submission PNG records its live-capture source path, review packet path, candidate/live hash, file size, RGB mode, stage id, locale, engine version, and promotion timestamp.
- Moved screenshot approval status from missing-live-capture review to `pending_upload_preview_review`, because the remaining screenshot blocker is now App Store/Google Play crop/readability review and final approval, not missing runtime evidence.
- Added `store/LIVE_CAPTURE_PROMOTION.md` and updated store-ready status to show `30/30` Parkour submission screenshots live-promoted.

### Commands run
- `python3 scripts/promote_live_captures_to_store_screenshots.py --dry-run` -> verified `120/120` promotion candidates.
- `python3 scripts/promote_live_captures_to_store_screenshots.py` -> promoted `120/120` live captures, including `30/30` Parkour screenshots.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed with promoted screenshot SHA, RGB, dimension, stage, locale, and review-packet checks.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store status with live-promoted submission counts.

### Files touched
- `store/parkur-fail-simulator/screenshots/en/`
- `store/parkur-fail-simulator/screenshots/tr/`
- `store/parkur-fail-simulator/screenshots/screenshot_manifest.json`
- `store/parkur-fail-simulator/screenshots/screenshot_approval_plan.json`
- `store/parkur-fail-simulator/screenshots/live_capture_jobs.json`
- `store/LIVE_CAPTURE_PROMOTION.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `docs/QA_TESTING.md`
- `scripts/promote_live_captures_to_store_screenshots.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_ready_status.py`

### Risks and assumptions
- Promotion uses desktop-rendered Godot `4.6.2.stable` live captures; target engine pin remains a separate release hygiene item.
- Store upload-preview review is still required before final approval because Apple/Google crops and readability must be inspected in their upload surfaces.

### Next step
- Complete upload-preview review/final screenshot approval, then continue platform export, launch, and performance release evidence.
## [2026-06-05 09:52:00 +03] Platform production sprint: stunt Android/iOS export evidence pass

### Summary
- Produced a real Parkour Fail Simulator Android debug APK from the live-promoted store state: `/tmp/umuty_mobile_export_smoke_live_promoted_all/android/parkur-fail-simulator-debug.apk`.
- Produced a real Parkour Fail Simulator iOS Godot export project and `.xcodeproj` under `/tmp/umuty_mobile_export_smoke_live_promoted_all/ios/`.
- Updated store-ready status so Android export and iOS export now show `passed` instead of missing.
- Attempted Android launch/performance evidence with Appium/ADB; the local AVD did not attach to ADB, so launch and performance are now classified as failed due no connected Android device/emulator rather than left missing.

### Commands run
- `python3 scripts/run_mobile_export_smoke.py --output-dir /tmp/umuty_mobile_export_smoke_live_promoted_all --android-timeout 900 --ios-timeout 420` -> passed `10/10`, including Parkour Android APK and iOS project export.
- `python3 scripts/run_appium_android_launch_smoke.py --apk-dir /tmp/umuty_mobile_export_smoke_live_promoted_all/android --output-dir /tmp/umuty_appium_android_launch_smoke_live_promoted` -> failed/classified because no Android device/emulator was connected.
- `python3 scripts/run_android_performance_smoke.py --apk-dir /tmp/umuty_mobile_export_smoke_live_promoted_all/android --output-dir /tmp/umuty_android_performance_smoke_live_promoted --sample-seconds 8` -> failed/classified because no Android device/emulator was connected.
- `python3 scripts/generate_store_ready_status.py` -> regenerated platform evidence status.

### Files touched
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `docs/QA_TESTING.md`
- `scripts/generate_store_ready_status.py`

### Risks and assumptions
- Android APK is a debug export, not a signed release/AAB.
- iOS export is a project export, not a signed archive or device install.
- Android launch/performance still needs a booted emulator or physical Android device.

### Next step
- Fix/replace the Android test device path, then run Appium launch and performance passes against the exported APKs.
## [2026-06-05 10:05:52 +03] Market escalation sprint: parkour benchmark contract

### Summary
- Rechecked current official store benchmarks for Subway Surfers, Subway Surfers City, Travel Town, Merge Mansion, Stumble Guys, and Goat Simulator 3 Mobile.
- Raised Parkour Fail Simulator's immediate production bar from rectangle-platform polish to a modern party-obstacle benchmark: 3D/2.5D depth, expressive runner/fail poses, moving obstacle spectacle, instant retry polish, medal/fail gallery feedback, and toy-city course materials.
- Updated the shared competitive audit so this is a production requirement and not a future wishlist.

### Commands run
- `date '+%Y-%m-%d %H:%M:%S %z'` -> timestamp captured for this production log entry.

### Files touched
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This log records the benchmark contract; the next meaningful parkour runtime pass still needs to add actual 3D/2.5D course depth and richer fail animation presentation.
- No competitor art, screenshots, UI, sounds, item chains, logos, or characters were imported.

### Next step
- Build the next parkour runtime visual slice around 3D/2.5D course depth, animated fail feedback, and obstacle spectacle before running the next QA batch.
## [2026-06-05 10:18:42 +03] Market escalation sprint: 2.5D course depth runtime pass

### Summary
- Added a live 2.5D course-depth layer to Parkour Fail Simulator: perspective guide rails, depth bands, and platform side extrusion behind the existing obstacles and runner.
- Kept the existing jump, platform, medal, fail, store-capture, and smoke systems intact.
- Updated README, competitive audit, and QA docs so this is recorded as a real runtime response to the current official party-obstacle benchmark pass.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator --output /tmp/umuty_market_escalation_scene_smoke.json --timeout 90` -> Parkour passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator --output /tmp/umuty_market_escalation_gameplay_smoke.json --timeout 140 --label market_escalation_visuals` -> Parkour passed `10/10`.
- `godot --path /Volumes/ZA/Umuty/games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1280 --store-capture-height=720 --store-capture-output=/tmp/umuty_parkour_market_escalation_probe.png --store-capture-review-packet=/tmp/umuty_parkour_market_escalation_probe.json` -> passed; produced a live `1280x720` probe for `Z1-01`.
- `python3 scripts/validate_repo.py` -> passed.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This raises course depth but does not replace the next requirement for animated fail poses, richer obstacle spectacle, and mobile performance captures.
- No competitor art, screenshots, UI, sounds, item chains, logos, or characters were imported.

### Next step
- Add animated fail/landing pose feedback and moving obstacle spectacle on top of the 2.5D course layer.
## [2026-06-05 17:24:04 +03] Motion polish sprint: runner velocity/fail pose runtime pass

### Summary
- Added runner pose polish tied to velocity, airborne state, and fail result state: lean, squash/stretch, limb swing, foot swing, and head offset.
- Kept existing jump/platform/medal/fail logic, 2.5D course depth, store capture, and smoke systems intact.
- Updated README, competitive audit, and QA docs with the motion-polish evidence.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_motion_polish_scene_smoke.json --timeout 90` -> Parkour passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_motion_polish_gameplay_smoke.json --timeout 160 --label motion_polish_runtime` -> Parkour passed `10/10`.
- `godot --path /Volumes/ZA/Umuty/games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1280 --store-capture-height=720 --store-capture-output=/tmp/umuty_parkour_motion_polish_probe.png --store-capture-review-packet=/tmp/umuty_parkour_motion_polish_probe.json` -> passed; produced a live probe for `Z1-01`.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This improves code-drawn runner animation but still needs authored fail/landing pose sheets and moving obstacle spectacle.
- No competitor assets were imported.

### Next step
- Add landing dust/fail card animation and stronger moving obstacle setpieces.
## [2026-06-05 17:45:02 +03] Store capture sprint: portrait showcase tail

### Summary
- Added a store-capture-only portrait showcase tail below the landscape gameplay area so tall phone screenshots no longer expose a blank gray lower area.
- The tail uses repo-owned runtime drawing: course-depth rails, platform rows, medal/progression panels, glow layers, production atlas cells, and premium coin marks.
- Regenerated and promoted all Parkour live runtime store screenshots across EN/TR and Apple/Google targets.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator chaos-street-arena --output /tmp/umuty_landscape_portrait_tail_scene_smoke.json --timeout 90` -> Parkour passed.
- `godot --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_parkour_portrait_tail_probe.png --store-capture-review-packet=/tmp/umuty_parkour_portrait_tail_probe.json --store-capture-width=1080 --store-capture-height=1920` -> passed; visual review confirmed the blank lower portrait area is gone.
- `python3 scripts/run_store_live_capture_jobs.py --games parkur-fail-simulator chaos-street-arena --timeout 60 --output /tmp/umuty_landscape_portrait_tail_live_capture/live_capture_summary.json` -> passed `60/60`, including `30/30` Parkour jobs.
- `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_landscape_portrait_tail_live_capture/live_capture_summary.json --games parkur-fail-simulator chaos-street-arena --dry-run` -> verified `60` jobs.
- `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_landscape_portrait_tail_live_capture/live_capture_summary.json --games parkur-fail-simulator chaos-street-arena` -> applied `60` jobs.
- `python3 scripts/promote_live_captures_to_store_screenshots.py --games parkur-fail-simulator chaos-street-arena --dry-run` -> verified `60` promotion candidates.
- `python3 scripts/promote_live_captures_to_store_screenshots.py --games parkur-fail-simulator chaos-street-arena` -> promoted `60` refreshed submission screenshots.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed after restoring Meme/Merge live-capture status consistency.
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator chaos-street-arena --output /tmp/umuty_landscape_portrait_tail_scene_smoke_final.json --timeout 90` -> Parkour passed.
- `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator chaos-street-arena --output /tmp/umuty_landscape_portrait_tail_gameplay_smoke.json --timeout 160 --label landscape_portrait_tail` -> Parkour passed `10/10`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `store/parkur-fail-simulator/screenshots/`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `README.md`
- `docs/QA_TESTING.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This fixes portrait store-capture composition for the landscape game but does not replace the remaining need for authored fail/landing pose sheets and richer moving obstacle setpieces.
- The refreshed captures were produced with local desktop Godot `4.6.2.stable`; final store approval still needs upload-preview crop/readability review.
- No competitor art, screenshots, UI, sounds, item chains, logos, characters, or third-party copyrighted assets were imported.

### Next step
- Add landing dust/fail card animation and stronger moving obstacle setpieces, then repeat live visual review on the refreshed store shots.
## [2026-06-05 17:58:54 +03] Runtime feedback sprint: landing dust and fail impact

### Summary
- Added gameplay-tied landing feedback to Parkour Fail Simulator: platform landings now spawn dust, shock arcs, bounce springs, or drop cracks based on the landed platform kind.
- Added a stronger non-text fail impact layer behind the result flow so fail states read with more authored energy.
- Kept existing platform physics, checkpoint/fake-finish logic, portrait store showcase tail, store capture, and smoke paths intact.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_four_game_feedback_scene_smoke.json --timeout 90` -> Parkour passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_four_game_feedback_gameplay_smoke.json --timeout 180 --label four_game_feedback_runtime` -> Parkour passed `10/10`.
- `godot --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_parkour_feedback_probe.png --store-capture-review-packet=/tmp/umuty_parkour_feedback_probe.json --store-capture-width=1080 --store-capture-height=1920` -> passed; visual review confirmed the portrait composition still fills the target cleanly.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- Store capture probes usually catch the ready/composed frame, so landing/fail feedback visibility is primarily covered by gameplay smoke and event-tied runtime code rather than static screenshot timing.
- This improves landing/fail readability but does not replace authored fail/landing pose sheets or stronger moving obstacle setpieces.
- No competitor art, screenshots, UI, sounds, item chains, logos, characters, or third-party copyrighted assets were imported.

### Next step
- Add stronger moving obstacle setpieces and authored fail/landing pose variation.
## [2026-06-05 18:22:04 +03] Runtime asset sprint: moving obstacle setpiece rigs

### Summary
- Added obstacle-specific platform setpieces: drop-platform bolts/timer arcs, bounce springs/glow, swing gantries/cables, narrow edge rails, and roller details.
- Kept existing parkour physics, landing/fail feedback, costume-aware runner draw, portrait store showcase tail, store capture, and smoke paths intact.
- Stabilized gameplay smoke reporting so stale per-game `/tmp` reports are cleared before each run and timed-out Godot process groups are killed.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_authored_runtime_asset_scene_smoke_v3.json --timeout 90` -> Parkour passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_authored_runtime_asset_gameplay_smoke_v3.json --timeout 90 --label authored_runtime_asset_polish_v3` -> Parkour passed `10/10`.
- `godot --headless --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_authored_asset_parkour_probe.png --store-capture-review-packet=/tmp/umuty_authored_asset_parkour_probe.json --store-capture-width=1080 --store-capture-height=1920` -> wrote the expected failed headless renderer packet; live-capture remains the screenshot evidence path.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `scripts/run_gameplay_smoke.py`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- The setpieces are repo-authored/code-drawn and do not import competitor platform art or obstacle designs.
- This improves obstacle readability but still needs authored fail/landing pose sheets and longer medal-speed playtests.

### Next step
- Add authored pose sheets for landing/fail/near-miss and longer multi-platform traversal coverage.
## [2026-06-06 01:05:15 +03] Runtime success feedback sprint: clean landing reads

### Summary
- Added clean-landing quality feedback tied to platform center-line landings.
- Good landings now draw timing rings, tick marks, radial glow, atlas badge, flash, and a stronger cue for high-quality landings.
- Kept parkour physics, drop/bounce behavior, moving obstacle setpieces, fail feedback, store metadata, and smoke paths intact.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_feedback_scene_smoke.json --timeout 90` -> Parkour passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_feedback_gameplay_smoke.json --timeout 120 --label success_feedback_runtime` -> Parkour passed `10/10`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- The clean-landing layer is repo-authored/runtime drawn and does not import competitor platform art, UI, screenshots, sounds, or obstacle designs.
- The feedback currently uses existing safe audio cues; a later audio sprint should add dedicated perfect-landing variants.

### Next step
- Add authored landing/fail/near-miss pose sheets plus dedicated perfect-landing audio variants.
## [2026-06-06 01:11:52 +03] Runtime audio sprint: clean landing SFX variants

### Summary
- Added `parkour_clean_land` as a dedicated internal-original SFX cue family for high-quality landing feedback.
- Generated three new procedural WAV variants plus source/provenance JSON and per-game manifest entries.
- Routed clean landing feedback to the new cue family so timing rings and landing ticks no longer borrow jump/goal audio.

### Commands run
- `python3 scripts/generate_sfx_variants.py` -> regenerated Parkour SFX variants; total is now `12` WAV files.
- `env HOME=/tmp/umuty-godot-parkour-audio-success godot --headless --path games/parkur-fail-simulator/godot --import --quit-after 2` -> imported the three new `parkour_clean_land` WAV files and created Godot import metadata; the external `adb` daemon warning did not block the command.
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_audio_scene_smoke.json --timeout 90` -> Parkour passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_audio_gameplay_smoke.json --timeout 120 --label success_audio_runtime` -> Parkour passed `10/10`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `scripts/generate_sfx_variants.py`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/asset_manifest.json`
- `games/parkur-fail-simulator/godot/data/audio_sources/parkour_clean_land_variants.json`
- `games/parkur-fail-simulator/godot/audio/internal/variants/parkour_clean_land/`
- `games/parkur-fail-simulator/godot/audio/internal/variants/parkour_clean_land/*.wav.import`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- The cue variants are procedural internal-original audio, not imported competitor or copyrighted platformer sounds.
- Landing cue feel still needs tuning on phone speakers and with longer multi-platform traversal.

### Next step
- Add authored landing/fail/near-miss pose sheets and tune clean-landing SFX against medal-speed routes.
## [2026-06-06 01:28:17 +03] Runtime mobile feedback sprint: haptics and soft FX

### Summary
- Added persistent `haptics_enabled` and `motion_fx_enabled` settings to Parkour Fail Simulator.
- Added compact bilingual landscape header toggles for haptic feedback and softer stunt FX.
- Wired touch movement, jump, clean landings, bounce pads, checkpoint activation, checkpoint respawn, fake finish, clear, and fail into tuned handheld haptic pulses.
- Soft-FX mode now reduces flash/pulse intensity and disables stunt shake while preserving landing/fail readability.

### Commands run
- `python3 -m json.tool games/parkur-fail-simulator/godot/data/localization.json >/tmp/parkour_loc_check.json` -> localization JSON parsed successfully.
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_mobile_feedback_scene_smoke.json --timeout 90` -> Parkour passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_mobile_feedback_gameplay_smoke.json --timeout 140 --label mobile_feedback_runtime` -> Parkour passed `10/10`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/localization.json`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- Desktop smoke proves logic but not actual vibration comfort on low-end Android devices.
- Soft-FX mode is a runtime motion-sensitivity improvement, not a full accessibility certification pass.

### Next step
- Tune haptic duration and soft-FX readability on medal-speed routes while adding authored landing/fail pose sheets.

## [2026-06-15 23:23:05 +03] Production audio pass: stunt venue cue family

### Summary
- Added `parkour_venue` as a dedicated internal-original SFX cue family for the stunt venue diorama layer.
- Generated three procedural WAV variants plus source/provenance JSON and per-game manifest entries.
- Refreshed bilingual audio direction metadata across all generated stages; `68` Parkour stages now start with the venue cue and expose the new EN/TR audio card wording.
- Routed checkpoint activation and fake-finish beats through `parkour_venue` so major course staging moments carry their own camera/crowd accent.

### Commands run
- `python3 scripts/generate_sfx_variants.py` -> regenerated SFX variants; Parkour now has `15` internal WAV variant files including `parkour_venue_v01..v03`.
- `python3 scripts/enrich_audio_direction_metadata.py` -> refreshed `8748` audio direction fields across the four-game stage set.
- `env HOME=/tmp/umuty-godot-parkour-audio-stage-event godot --headless --path games/parkur-fail-simulator/godot --import --quit-after 2` -> imported the new `parkour_venue` WAV files; non-blocking `adb daemon` connection warning appeared after successful import.
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_event_audio_scene_smoke.json --timeout 120` -> Parkour passed in `0.631s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_event_audio_gameplay_smoke.json --timeout 180 --label stage_event_audio_runtime` -> Parkour passed `20/20` steps in `0.927s`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `scripts/generate_sfx_variants.py`
- `scripts/enrich_audio_direction_metadata.py`
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/godot/data/stages.json`
- `games/parkur-fail-simulator/godot/data/asset_manifest.json`
- `games/parkur-fail-simulator/godot/data/audio_sources/parkour_venue_variants.json`
- `games/parkur-fail-simulator/godot/audio/internal/variants/parkour_venue/`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- The cue is procedural internal-original audio; no competitor SFX, copyrighted music, brand audio, or unclear no-copyright packs were imported.
- Venue stinger timing still needs real-device tuning during fast checkpoint/fakeout routes so it feels like staging feedback, not noise.

### Next step
- Run longer medal-speed traversal and tune `parkour_venue` against dense venue, machinery, replay, ghost, and broadcast visual layers.

## [2026-06-15 23:32:01 +03] Audio-visual signature pass: stunt venue broadcast layer

### Summary
- Added visible `parkour_venue` cue signatures inside the stunt venue diorama layer.
- Runtime drawing now adds broadcast rings, camera/signal towers, and cue ticks around checkpoint or fake-finish focus points derived from `stage_start_stinger`, `audio_pattern_id`, and venue intensity.
- This ties the venue/camera stinger to visual staging moments so checkpoints and fakeouts feel like authored show beats.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_audio_visual_signature_scene_smoke.json --timeout 120` -> Parkour passed in `0.632s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_audio_visual_signature_gameplay_smoke_v2.json --timeout 220 --label stage_audio_visual_signature_runtime_v2` -> Parkour passed `20/20` steps in `0.935s`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This is repo-owned runtime drawing only; no competitor course VFX, broadcast UI, SFX pack, screenshot, or marketplace asset was imported.
- Broadcast rings may need opacity tuning on small landscape phone screens when course machinery and replay layers overlap.

### Next step
- Capture dense venue/machinery/replay/ghost/broadcast scenes and tune signal ring density during medal-speed traversal.

## [2026-06-16 08:45:38 +03] Objective readability pass: stunt goal beacon layer

### Summary
- Added a stunt objective beacon layer over the 2.5D route so medal pace, checkpoints, fake finish risk, and finish target are readable directly on the course.
- The layer draws route rails, medal pips, checkpoint rings, fake-finish warning bursts, and finish arcs from live stage/checkpoint/medal state.
- Fixed a GDScript indentation regression in the venue audio signature loop before final gameplay validation.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_beacon_scene_smoke_v2.json --timeout 120` -> Parkour scene smoke passed during focused iteration.
- `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_objective_beacon_parkour_gameplay_smoke_v2.json --timeout 120 --label objective_beacon_parkour_v2` -> Parkour gameplay smoke passed `20` steps in `1.069s`.
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_beacon_scene_smoke_final.json --timeout 120` -> Parkour passed in `0.681s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_beacon_gameplay_smoke_final.json --timeout 230 --label objective_beacon_runtime_final` -> Parkour passed `20` steps in `1.054s`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status files.
- `git diff --check` -> passed with no whitespace errors.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- Desktop smoke proves route logic and parser stability, but fake-finish/medal beacon opacity still needs phone capture review during dense machinery and replay scenes.
- No competitor art, screenshots, obstacle layouts, marketplace assets, or unclear no-copyright packs were imported.

### Next step
- Add authored fail/landing pose sheets and tune beacon density during longer medal-speed traversal.

## [2026-06-18 21:25:42 +03] World physicality pass: foreground rigging and live surface contact

### Summary
- Added progress-parallax foreground trusses, cross braces, lamps, safety pads, and sagging overhead cables without covering the core route.
- Added nearest-surface hand and grip reach for swing, narrow, and drop platforms with contact sparks and swing arcs.
- Added landing-timer-driven bounce platform compression, visible springs, runner leg loading, and expanding rebound rings.

### Commands run
- Four-game scene smoke -> passed; Parkour `0.638s`.
- Four-game gameplay smoke labeled `world_physicality_runtime_final` -> passed `20` steps in `0.919s`.
- Repo validation, deep store metadata validation, store status generation, and `git diff --check` -> passed.
- Fixed one warning-as-error `Variant` inference in the stage seed before the final passing run.

### Copyright and implementation
- Uses only repo-authored Godot runtime drawing and existing live platform/landing state; no external character sheets, obstacle art, brands, or unclear-license assets were imported.

### Next step
- Add wall-run scrape/foot planting and tune foreground depth during medal-speed device captures.

## [2026-06-18 21:44:00 +03] Expressive follow-through pass: friction, foot plant, and swing brace

### Summary
- Added airborne nearest-wall reach, contact core, seven friction sparks, and trailing scrape marks.
- Added staggered two-foot sole placement, tread marks, leg links, and contact arcs for narrow/platform landings.
- Added two-arm swing bracing, hand nodes, anchor cable, tension pips, and brace arc for nearby swing platforms.

### Commands run
- Four-game scene smoke -> passed; Parkour `0.633s`.
- Four-game gameplay smoke labeled `expressive_followthrough_runtime_final` -> passed `20` steps in `0.927s`.
- Repo validation, deep store metadata validation, store status generation, and `git diff --check` -> passed.

### Copyright and implementation
- Runtime-authored drawing only; no external pose sheet, animation, obstacle art, brand, or unclear-license asset was imported.

### Next step
- Add ledge pull-up and low-ceiling shoulder compression states.

## [2026-06-18 21:54:24 +03] Weather and staffed venue pass

- Added zone weather, danger-scaled safety crews, and two player-tracking foreground camera crane rigs.
- Copyright-safe runtime drawing only; no external weather, crowd, broadcast, or machinery asset was imported.
- Scene smoke `0.634s`; gameplay smoke `20` steps in `0.929s`; repo/store validators and diff check passed.

## [2026-06-18 21:14:54 +03] Articulated identity pass: runner anatomy, costume gear, surface motion

### Summary
- Added sprint/jump/fail shoulder/elbow/hand and hip/knee/foot chains with outlined joints and shoes.
- Added distinct geometry silhouettes for all nine costumes, including hood, sign pack, pads, sketch trails, fins, visor, cape, and halo treatments.
- Added grounded skid/dust/landing compression and airborne streaks tied to velocity and live landing feedback.

### Commands run
- Four-game scene smoke -> passed; Parkour `0.629s`.
- Four-game gameplay smoke labeled `articulated_identity_runtime` -> passed `20` steps in `0.926s`.
- Repo validation, deep store metadata validation, store status generation, and `git diff --check` -> passed.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`, `games/parkur-fail-simulator/README.md`, `games/parkur-fail-simulator/LOG.md`
- `README.md`, `CODEX_MASTER_PLAN.md`, `docs/MEGA_PRODUCTION_ROADMAP.md`, `docs/COMPETITIVE_VISUAL_AUDIT.md`, `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`, `store/store_ready_status.json`

### Risks and assumptions
- Runtime-authored drawing only; no external character sheet, animation, model, audio, brand, or unclear-license asset was added.
- Long medal-speed device captures remain necessary to tune limb and costume detail against machinery and broadcast density.

### Next step
- Add wall-brush, swing-grab, and bounce-compression limb variants plus camera-framed stunt closeups.

## [2026-06-18 21:00:56 +03] Contact consequence pass: edge save, tumble, checkpoint rebound

### Summary
- Added near-miss edge-balance body, arm, foot, and counter-motion choreography.
- Expanded fail replay into five tumble frames with contact cracks and impact recovery arc.
- Added a dedicated checkpoint recovery state that distinguishes activation from respawn and drives rebound silhouettes.

### Commands run
- Four-game scene smoke -> passed; Parkour `0.636s`.
- Four-game gameplay smoke labeled `contact_consequence_runtime` -> passed `20` steps in `0.828s`.
- Repo validation, deep store metadata validation, store status generation, and `git diff --check` -> passed.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`
- `README.md`, `CODEX_MASTER_PLAN.md`, `docs/MEGA_PRODUCTION_ROADMAP.md`, `docs/COMPETITIVE_VISUAL_AUDIT.md`, `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`, `store/store_ready_status.json`

### Risks and assumptions
- Uses repo-owned runtime drawing and existing live movement/checkpoint state; no external pose sheet, character art, animation, audio, or unclear-license asset was added.
- Dense machinery and replay scenes still need target-device capture review to ensure tumble/rebound silhouettes remain readable at medal speed.

### Next step
- Add wall-brush and swing-bar contact variants, then capture long medal-speed runs with machinery, replay, and broadcast layers active.

## [2026-06-16 09:38:34 +03] Objective interaction pass: landing forecast route

### Summary
- Added platform-state objective interaction guidance to the stunt objective beacon layer.
- The course now forecasts upcoming landings with arced route lines, risk-colored platform targets, drop/narrow warnings, bounce hints, landing shadows, arrowheads, and atlas decals.
- The guidance uses live player position, active platform rects, platform kind, route progress, danger level, and existing internal production atlas decals.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_interaction_scene_smoke.json --timeout 120` -> Parkour passed in `0.622s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_interaction_gameplay_smoke.json --timeout 230 --label objective_interaction_runtime` -> Parkour passed `20` steps in `0.911s`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status files.
- `git diff --check` -> passed with no whitespace errors.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This is repo-owned runtime drawing and existing internal atlas use only; no competitor obstacle UI, course marker art, screenshots, brands, marketplace assets, or unclear no-copyright packs were imported.
- Desktop smoke verifies runtime stability, but dense phone captures still need review with machinery, replay, ghost, broadcast, objective beacon, and landing forecast layers active together.

### Next step
- Add authored fail/landing pose sheets and tune forecast density during longer medal-speed traversal.

## [2026-06-17 01:40:31 +03] State readability pass: player landing intent layer

### Summary
- Added a player-centric landing intent layer that draws under the runner before the character pass.
- The layer finds the next active platform and draws source/apex/landing guide lines, arrowheads, landing arcs, footfall markers, ghost silhouettes, risk colors, atlas decals, and platform-specific callouts for drop, bounce, swing, and narrow landings.
- The new layer uses live player position, velocity, grounded state, stage danger, platform rects, platform kind, and existing internal production atlas decals.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_state_readability_scene_smoke.json --timeout 120` -> Parkour passed in `0.611s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_state_readability_gameplay_smoke.json --timeout 230 --label state_readability_runtime` -> first attempt had a Meme-only parse timeout; Parkour passed `20` steps in `1.01s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_state_readability_meme_gameplay_smoke_v2.json --timeout 120 --label state_readability_meme_v2` -> Meme follow-up passed after the fix.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_state_readability_gameplay_smoke_v2.json --timeout 230 --label state_readability_runtime_v2` -> Parkour passed `20` steps in `0.913s`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status files.
- `git diff --check` -> passed with no whitespace errors.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `CODEX_MASTER_PLAN.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This is repo-owned runtime drawing and existing internal atlas use only; no competitor obstacle UI, course marker art, screenshots, brands, marketplace assets, or unclear no-copyright packs were imported.
- Desktop/headless smoke verifies runtime stability, but dense phone captures still need review with machinery, replay, ghost, broadcast, objective beacon, and landing intent layers active together.

### Next step
- Add authored fail/landing pose sheets and longer medal-speed traversal review with dense machinery/replay overlap.

## [2026-06-18 20:37:04 +03] Action choreography pass: takeoff windows and landing recovery

### Summary
- Added a current-platform takeoff window layer driven by player position, speed, stage danger, platform kind, and platform edge distance.
- Added ideal launch bands, five timing pips, edge markers, jump ghost silhouettes, and airborne tuck arcs.
- Added landing recovery choreography with type-specific body, arm, leg, foot, spring, crack, and balance reactions for bounce, drop, swing, narrow, and clean landings.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_action_choreography_scene_smoke.json --timeout 120` -> Parkour passed in `0.613s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_action_choreography_gameplay_smoke.json --timeout 240 --label action_choreography_runtime` -> Parkour passed `20` steps in `0.901s`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status files.
- `git diff --check` -> passed with no whitespace errors.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `CODEX_MASTER_PLAN.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This is repo-owned runtime drawing and existing internal atlas use only; no competitor obstacle animation, course UI, screenshots, brands, marketplace assets, or unclear no-copyright packs were imported.
- Dense machinery/replay/ghost scenes still need device-sized review so takeoff bands and recovery poses do not compete with hazards.

### Next step
- Add authored wall-contact and fail-recovery pose families, then run longer medal-speed traversal captures with dense machinery active.

## [2026-06-16 09:25:15 +03] Objective momentum pass: split-gate stunt lane

### Summary
- Extended the stunt objective beacon layer with a progress-reactive route momentum lane.
- Added split gates, speed streaks, checkpoint/fake-finish/finish focus lensing, and a bottom course progress rail driven by player route position, danger, medal state, checkpoint state, and fake-finish state.
- Fixed the new draw-block indentation regression exposed by the first 2D gameplay smoke timeout before final validation.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_momentum_scene_smoke_v2.json --timeout 120` -> Parkour passed in `0.644s`.
- `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_objective_momentum_parkour_gameplay_smoke_v2.json --timeout 120 --label objective_momentum_parkour_v2` -> Parkour passed `20` steps in `1.353s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_momentum_gameplay_smoke_final.json --timeout 230 --label objective_momentum_runtime_final` -> Parkour passed `20` steps in `0.921s`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status files.
- `git diff --check` -> passed with no whitespace errors.

### Files touched
- `games/parkur-fail-simulator/godot/scripts/main.gd`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/parkur-fail-simulator/README.md`
- `games/parkur-fail-simulator/LOG.md`

### Risks and assumptions
- This is repo-owned runtime drawing only; no competitor obstacle UI, course marker art, screenshots, marketplace assets, or unclear no-copyright packs were imported.
- Desktop smoke verifies runtime behavior, but medal/fakeout momentum density still needs live phone capture review with machinery, replay, ghost, and broadcast layers active.

### Next step
- Add authored fail/landing pose sheets and tune beacon density during longer medal-speed traversal.
