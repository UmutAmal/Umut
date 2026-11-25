# Chaos Street Arena Development Log

## Logging Standard

Each entry must document:

- Exact time and timezone
- Decision context
- Concrete actions
- Commands and outcome summary
- Files changed
- Risks and assumptions
- Explicit next step

## [2026-06-16 09:25:15 +03] 3D objective momentum sprint: milestone-reactive beacon sync

### Summary
- Extended the 3D mission objective beacon pool with milestone-reactive momentum behavior.
- Beacon height, scale, rotation, color, and emission now react to objective progress, next milestone ratio, live pressure, and boss phase.
- Added `chaos3d_objective_momentum_level` to smoke metrics and success payloads so the runtime report proves the momentum layer is active, not only that beacon meshes are visible.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_momentum_scene_smoke_v2.json --timeout 120`
  - Result: Chaos passed in `0.866s`.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_objective_momentum_chaos_gameplay_smoke_v2.json --timeout 230 --label objective_momentum_chaos_v2`
  - Result: Chaos passed `8/8` gameplay smoke steps in `15.52s`.
  - Detail: final metrics recorded `chaos3d_objective_beacons_visible: 44` and `chaos3d_objective_momentum_level: 3`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_momentum_gameplay_smoke_final.json --timeout 230 --label objective_momentum_runtime_final`
  - Result: Chaos passed `8/8` gameplay smoke steps in `15.194s`.
  - Detail: the final four-game report recorded `chaos3d_objective_beacons_visible: 44`, `chaos3d_objective_momentum_level: 3`, and freeplay momentum level `2`.
- `python3 scripts/validate_repo.py`
  - Result: passed for 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed for all four games in structural mode.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.
- `git diff --check`
  - Result: passed with no whitespace errors.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All objective momentum visuals are repo-authored Godot primitive mesh behavior and runtime material changes; no competitor markers, 3D models, screenshots, UI, audio, brands, logos, map layouts, or marketplace assets were imported.
- Headless smoke verifies runtime linkage and metrics, but final store quality still needs mobile-sized capture review where objective momentum overlaps traffic, traversal, encounter, phase hazard, player rig, and combat telegraph layers.

### Next step
- Add mission-specific interaction/animation polish around objective beacons, then capture boss/escape/combo/destruction scenes on mobile-sized viewports and profile physical Android performance.

## [2026-06-16 08:45:38 +03] 3D objective readability sprint: mission beacon mesh pool

### Summary
- Added a reusable `44`-node 3D mission objective beacon pool inside the real Chaos sandbox `SubViewport`.
- Added six internally original mission beacon families: wreck target lock, brawl focus lane, combo score spire, survival timer ring, escape exit beam, and boss health crown.
- Synced beacon family, objective progress, anchor, position, scale, rotation, color, emission, boss phase, and live pressure from mission type, destruction/brawl/combo/survival/escape/boss progress, player position, boss position, active props/NPCs/hazards, and mission time.
- Expanded smoke metrics and freeplay smoke records so the run fails if visible objective beacon coverage regresses below the required 3D mesh budget.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_objective_beacon_chaos_scene_smoke_v6.json --timeout 120`
  - Result: Chaos passed in `0.963s` after the smoke-check indentation cleanup.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_objective_beacon_chaos_gameplay_smoke_v5.json --timeout 230 --label objective_beacon_chaos_v5`
  - Result: Chaos passed `8/8` gameplay smoke steps in `15.294s`.
  - Detail: the Godot report recorded `chaos3d_objective_beacons_visible: 37` during the freeplay success step and `44` in final metrics.
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_beacon_scene_smoke_final.json --timeout 120`
  - Result: Chaos passed in `0.867s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_beacon_gameplay_smoke_final.json --timeout 230 --label objective_beacon_runtime_final`
  - Result: Chaos passed `8/8` gameplay smoke steps in `15.286s`.
  - Detail: final metrics again recorded `chaos3d_objective_beacons_visible: 44`.
- `python3 scripts/validate_repo.py`
  - Result: passed for 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed for all four games in structural mode.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.
- `git diff --check`
  - Result: passed with no whitespace errors.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All mission objective visuals are repo-authored Godot primitive meshes and runtime materials; no competitor objective markers, 3D models, city props, screenshots, UI, audio, brands, logos, map layouts, or marketplace assets were imported.
- Headless smoke verifies runtime linkage and visible mesh budget, but final store quality still needs direct mobile-sized capture review where objective beacons overlap city traffic, traversal, encounters, phase hazards, and combat telegraphs.
- The layer stages objective readability visually; it does not yet add new physical collision or navigation mechanics for every beacon marker.

### Next step
- Add mission-specific interaction/animation polish around objective beacons, then capture boss/escape/combo/destruction scenes on mobile-sized viewports and profile physical Android performance.

## [2026-06-15 11:16:23 +03] 3D sandbox traversal sprint: vertical route readability

### Summary
- Added a reusable `50`-node 3D sandbox traversal/verticality route pool inside the real Chaos sandbox `SubViewport`.
- Added six internally original traversal families: rooftop ramp chain, alley wallrun lane, overpass jump route, zipline escape path, boss balcony ring, and combo stair spiral.
- Synced traversal family, node count, anchor, elevated route position, rotation, scale, color, emission, boss phase, and live pressure from mission type, hazard type, map, setpiece intensity, active props/NPCs/hazards, destroyed props, defeated NPCs, combo count, player position, boss position, exit pressure, and mission time.
- Expanded smoke metrics and freeplay smoke records so the run fails if visible sandbox traversal coverage or six-family variety regresses.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_traversal_scene_smoke.json --timeout 90`
  - Result: Chaos passed in `0.867s`; headless quit reported the existing Godot resource cleanup warning only.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_traversal_gameplay_smoke.json --timeout 230 --label chaos_sandbox_traversal_runtime`
  - Result: Chaos passed `8/8` gameplay smoke steps in `15.213s`.
  - Detail: `chaos3d_sandbox_traversal_visible` reported `46` visible traversal meshes in freeplay and `50` peak in final metrics; `chaos3d_sandbox_traversal_sample` reported all `6` traversal families, all `6` mission types, `6` maps, `120` sampled stages, `5420` total sampled nodes, `max_intensity: 6`, `max_pressure: 17`, `20` boss profiles, `20` escape profiles, `20` combo profiles, `120` hazard profiles, `20` wallrun profiles, and `20` ramp profiles.
- `python3 scripts/validate_repo.py`
  - Result: passed for 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed for all four games in structural mode.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.
- `git diff --check`
  - Result: passed with no whitespace errors.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All traversal visuals are repo-authored Godot primitive meshes and runtime materials; no competitor traversal layouts, parkour assets, city props, 3D models, screenshots, UI, audio, brands, logos, map layouts, or marketplace assets were imported.
- Headless smoke verifies runtime linkage, family coverage, and performance staying near the prior Chaos smoke duration, but final store quality still needs direct viewport screenshot review where traversal routes, encounter director, city traffic, phase hazards, player rig, and combat telegraphs overlap.
- The layer stages elevated route readability visually; it does not yet add collision-grade climbing, wallrun, or zipline mechanics for every traversal marker.

### Next step
- Add traversal-specific audio cue families and longer 3D traversal/combat stress coverage, then capture direct visual review frames for overlapping boss/escape/combo/hazard scenes on mobile-sized viewports.

## [2026-06-15 02:50:14 +03] 3D sandbox encounter director sprint: mission-staged playground beats

### Summary
- Added a reusable `42`-node 3D sandbox encounter director pool inside the real Chaos sandbox `SubViewport`.
- Added six internally original encounter families: raid van corridor, combo ring party, hazard pylon field, escape funnel, boss spotlight cage, and crowd swarm wave.
- Synced encounter family, node count, anchor, position, rotation, scale, color, emission, boss phase, and live pressure from mission type, hazard type, map, setpiece intensity, active props/NPCs/hazards, destroyed props, defeated NPCs, combo count, player position, boss position, exit pressure, and mission time.
- Expanded smoke metrics and freeplay smoke records so the run fails if visible sandbox encounter coverage or six-family variety regresses.
- Fixed a GDScript parse regression introduced during the sprint: Chaos does not define `_wrap_index`, so the fallback encounter family selection now uses local modulo arithmetic.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_encounter_scene_smoke.json --timeout 90`
  - Result: Chaos passed in `0.552s`; gameplay smoke had not yet passed because of a later parse regression.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_encounter_gameplay_smoke.json --timeout 230 --label chaos_sandbox_encounter_runtime`
  - Result: failed at `0` steps after `230.01s`.
- `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_encounter_scene_smoke_v2.json --timeout 90`
  - Result: Chaos passed in `0.546s`.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_encounter_gameplay_smoke_v2.json --timeout 170 --label chaos_sandbox_encounter_runtime_v2`
  - Result: failed at `0` steps after `169.98s`.
- Direct Godot smoke probe via Python subprocess
  - Result before fix: exposed `SCRIPT ERROR: Parse Error: Function "_wrap_index()" not found in base self` at `res://scripts/main.gd`.
  - Result after fix: returned `0` and produced `/tmp/chaos_direct_smoke_probe.json` in `15.1388s`.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_encounter_gameplay_smoke_v3.json --timeout 230 --label chaos_sandbox_encounter_runtime_v3`
  - Result: Chaos passed `8/8` gameplay smoke steps in `15.242s`.
  - Detail: `chaos3d_sandbox_encounter_visible` reported `42` visible encounter meshes in freeplay; `chaos3d_sandbox_encounter_sample` reported all `6` encounter families, all `6` mission types, `6` maps, `120` sampled stages, `4959` total sampled nodes, `max_intensity: 6`, `max_pressure: 17`, `20` boss profiles, `20` escape profiles, `20` combo profiles, `120` hazard profiles, `20` crowd profiles, and `20` raid profiles.
- `python3 scripts/validate_repo.py`
  - Result: passed for 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed for all four games in structural mode.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.
- `git diff --check`
  - Result: passed with no whitespace errors.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All sandbox encounter visuals are repo-authored Godot primitive meshes and runtime materials; no competitor encounter layouts, vehicle art, ragdoll assets, city props, screenshots, UI, audio, brands, logos, map layouts, or marketplace packs were imported.
- Headless smoke verifies runtime linkage, family coverage, and performance staying near the prior Chaos smoke duration, but final store quality still needs real viewport screenshot review where encounter director, city traffic, arena phase hazards, player rig, and combat telegraphs overlap.
- The layer stages encounters visually; it does not yet add new physical collision rules for every encounter marker, nor encounter-specific audio cues.

### Next step
- Add encounter-specific audio cue families and longer 3D traversal/combat stress coverage, then capture direct visual review frames for overlapping boss/escape/combo/hazard scenes on mobile-sized viewports.

## [2026-06-14 19:10:27 +03] 3D city traffic/playground sprint: moving sandbox world toys

### Summary
- Added a reusable `66`-node 3D city traffic/playground motion pool inside the real Chaos sandbox `SubViewport`.
- Added six internally original moving city/playground families: patrol cart, delivery scooter, stunt taxi, crowd bus, drone billboard, and escape copter.
- Synced traffic family, route side, speed, flight mode, jump/hover motion, position, rotation, scale, color, and emission from mission type, hazard type, map, setpiece intensity, live sandbox pressure, combo count, boss/escape context, player position, and mission time.
- Expanded smoke metrics and freeplay smoke records so the run fails if visible city-traffic coverage or six-family variety regresses.
- Market research was used only as a quality bar: official Google Play references emphasized HD runner readability, moving vehicles, open-world/sandbox toys, ragdoll/physics comedy, and dense interactive object language.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_city_traffic_scene_smoke_v2.json --timeout 90`
  - Result: Chaos passed in `0.755s`; headless quit reported the existing Godot resource cleanup warning only.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_city_traffic_gameplay_smoke_v2.json --timeout 230 --label chaos_city_traffic_runtime_v2`
  - Result: Chaos passed `8/8` gameplay smoke steps in `15.247s`.
  - Detail: `chaos3d_city_traffic_visible` reported `50` visible moving city/playground meshes in freeplay; `chaos3d_city_traffic_sample` reported all `6` traffic families, all `6` mission types, `6` maps, `120` sampled stages, `6076` total sampled nodes, `40` flight profiles, `120` moving profiles, `120` hazard profiles, `20` boss profiles, and `20` escape profiles.
- `python3 scripts/validate_repo.py`
  - Result: passed for 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed for all four games in structural mode.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.
- `git diff --check`
  - Result: passed with no whitespace errors.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`

### Risks and assumptions
- All new city traffic/playground visuals are internally original Godot primitive meshes and runtime materials. No competitor vehicles, city props, ragdoll assets, screenshots, UI, audio, brands, logos, map layouts, or marketplace assets were imported.
- Headless smoke validates visible mesh coverage, movement-family variety, mission spread, flight profiles, and boss/escape sampling, but final store quality still needs live screenshot/video review, collision-grade traffic interactions, and physical Android FPS/RAM/thermal evidence.

### Next step
- Add collision-grade effects between moving traffic/playground meshes and live props/NPC/player states, then deepen mission-specific sandbox traversal and capture Android performance evidence.

## [2026-06-14 18:54:49 +03] 3D player stunt rig sprint: responsive sandbox avatar

### Summary
- Added an 8-part 3D player stunt/action rig attached to the synced player mesh inside the real Chaos sandbox `SubViewport`.
- Added six internally original player pose families: dash trail, strike windup, grab anchor, throw followthrough, hurt recover, and combo victory.
- Synced rig position, rotation, scale, color, emission, and urgency from live player health, hit recovery, attack cooldown, held prop state, combo count, chaos score, mission type, movement, destroyed props, defeated NPCs, and mission time.
- Expanded smoke metrics and the freeplay/stress smoke records so the run fails if visible 3D player stunt rig coverage or family variety regresses.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_player_stunt_rig_scene_smoke_v2.json`
  - Result: Chaos passed in `0.860s`; headless quit reported the existing Godot resource cleanup warning only.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_player_stunt_rig_gameplay_smoke_v2.json`
  - Result: Chaos passed `8/8` in `15.208s`.
  - Detail: `chaos3d_player_stunt_rig_visible` reported `8` visible player rig meshes in freeplay and stress; `chaos3d_player_stunt_rig_sample` reported `family_count: 6`, `families: [combo_victory, dash_trail, grab_anchor, hurt_recover, strike_windup, throw_followthrough]`, `sample_count: 6`, `total_nodes: 55`, `max_urgency: 0.88`, `dash_profiles: 3`, `attack_profiles: 1`, `grab_profiles: 1`, `throw_profiles: 2`, `hurt_profiles: 1`, and `combo_profiles: 1`.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new player rig visuals are internally original Godot primitive meshes and runtime materials. No competitor character rigs, animation packs, brawler avatars, screenshots, UI, audio, brands, logos, map layouts, or marketplace assets were imported.
- Headless smoke validates visible mesh coverage and pose-family variety, but final store quality still needs live screenshot/video review, collision-grade player feedback tuning, and physical Android FPS/RAM/thermal evidence.
- This makes the player read more like a 3D avatar, but it is still a procedural mesh rig rather than a full authored skeletal animation set.

### Next step
- Add collision-grade feedback to player rig states and deepen boss/player traversal stress coverage, then capture Android launch/performance evidence when a device path is available.

## [2026-06-14 18:29:12 +03] 3D arena phase hazard sprint: boss and mission pressure mesh layer

### Summary
- Added a reusable `60`-node 3D arena phase hazard pool inside the real Chaos sandbox `SubViewport`.
- Added six internally original phase hazard families: boss shock ring, escape blockade, combo booster lane, survival alarm grid, destruction crack path, and crowd pressure wall.
- Synced phase hazard family, node count, anchor, position, rotation, scale, color, emission, and pulse from mission type, hazard type, map, setpiece intensity, active prop/NPC/hazard pressure, combo count, boss health phase, destroyed props, defeated NPCs, and mission time.
- Added boss low-health phase pressure so boss attack range, movement pressure, cooldown cadence, shake, and shock feedback intensify as health drops.
- Expanded smoke metrics and the freeplay/stress smoke records so the run fails if visible 3D arena phase hazard coverage or family variety regresses.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_arena_phase_hazards_scene_smoke.json`
  - Result: Chaos passed in `0.742s`; headless quit reported the existing Godot resource cleanup warning only.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_arena_phase_hazards_gameplay_smoke.json`
  - Result: Chaos passed `8/8` in `15.240s`.
  - Detail: `chaos3d_arena_phase_hazards_visible` reported `46` visible phase hazard meshes in freeplay and `59` peak in stress/final metrics; `chaos3d_arena_phase_hazard_sample` reported `family_count: 6`, `families: [boss_shock_ring, combo_booster_lane, crowd_pressure_wall, destruction_crack_path, escape_blockade, survival_alarm_grid]`, `mission_count: 6`, `map_count: 6`, `sample_count: 120`, `total_nodes: 5376`, `hazard_profiles: 120`, `boss_profiles: 20`, `escape_profiles: 20`, and `combo_profiles: 20`.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new phase hazard visuals are internally original Godot primitive meshes and runtime materials. No competitor hazard models, boss VFX, arena kits, screenshots, UI, audio, brands, logos, map layouts, or marketplace assets were imported.
- Headless smoke validates visible mesh coverage, mission-family variety, and boss/combo/escape sampling, but final store quality still needs live screenshot/video review, stronger collision-grade feedback, and physical Android FPS/RAM/thermal evidence.
- The boss phase behavior raises pressure but remains conservative; full boss encounter design still needs longer combat playtest tuning.

### Next step
- Add collision-grade feedback to arena phase hazards and deepen boss traversal/combat stress coverage, then capture Android launch/performance evidence when a device path is available.

## [2026-06-14 13:14:59 +03] 3D district skyline sprint: vertical sandbox depth

### Summary
- Added a reusable `72`-node 3D district skyline/depth pool inside the real Chaos sandbox `SubViewport`.
- Added six internally original skyline families: neon shopfront, rooftop billboard, scaffold tower, overpass lane, fire escape stack, and crowd balcony.
- Synced skyline family, node count, position, scale, rotation, color, emission, and animation pulse from map, mission type, hazard type, setpiece intensity, live prop/NPC/hazard pressure, destroyed props, defeated NPCs, combo count, and mission time.
- Expanded smoke metrics and the freeplay/stress smoke records so the run fails if visible 3D district skyline coverage or family variety regresses.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_district_skyline_scene_smoke.json`
  - Result: Chaos passed in `1.139s`; headless quit reported the existing Godot resource cleanup warning only.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_district_skyline_gameplay_smoke.json`
  - Result: Chaos passed `8/8` in `15.199s`.
  - Detail: `chaos3d_district_skyline_visible` reported `60` visible skyline meshes in freeplay and `70` peak in stress/final metrics; `chaos3d_district_skyline_sample` reported `family_count: 6`, `families: [crowd_balcony, fire_escape_stack, neon_shopfront, overpass_lane, rooftop_billboard, scaffold_tower]`, `mission_count: 6`, `map_count: 6`, `sample_count: 120`, `total_nodes: 7005`, `hazard_profiles: 120`, and `boss_profiles: 20`.
- `python3 scripts/validate_repo.py`
  - Result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new district skyline visuals are internally original Godot primitive meshes and runtime materials. No competitor city models, skyline packs, building art, screenshots, UI, audio, brands, logos, or marketplace assets were imported.
- Headless smoke validates visible mesh coverage and family/stage linkage, but final store quality still needs live screenshot/video review, denser collision-grade setpiece feedback, and physical Android FPS/RAM/thermal evidence.
- This improves vertical 3D sandbox depth and screenshot richness, but it does not replace full open-world streaming, vehicle physics, or authored building interiors.

### Next step
- Add heavier sandbox interaction feedback around skyline/interactable setpieces, then expand mission traversal/combat stress and capture Android launch/performance evidence when a device path is available.

## [2026-06-14 12:46:02 +03] 3D sandbox interactable sprint: traffic, ramps, kiosks, hazards, escapes, boss vehicles

### Summary
- Added a reusable `48`-node 3D sandbox interactable pool inside the real Chaos sandbox `SubViewport`.
- Added six internally original interactable families: traffic van, stunt ramp, breakaway kiosk, hazard generator, escape bus stop, and boss limo.
- Synced interactable family, node count, position, rotation, scale, color, emission, and animation pulse from mission type, hazard type, map, setpiece intensity, live prop/NPC/hazard pressure, destroyed props, defeated NPCs, combo count, and mission time.
- Expanded smoke metrics and the freeplay smoke step so the run fails if visible 3D sandbox interactable coverage or family variety regresses.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_sandbox_interactables_scene_smoke.json --timeout 90`
  - Result: Chaos passed in `1.11s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_sandbox_interactables_gameplay_smoke.json --timeout 240 --label chaos_3d_sandbox_interactables_runtime`
  - Result: failed after `1` step because destruction missions with hazards were mapped to `hazard_generator`, so the smoke sample did not expose all `6` interactable families even though `37` interactable meshes were visible.
  - Fix: changed the interactable family mapping so destruction stages deterministically produce the `traffic_van` family before hazard fallback logic runs.
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_sandbox_interactables_scene_smoke_v2.json --timeout 90`
  - Result: Chaos passed in `0.764s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_sandbox_interactables_gameplay_smoke_v2.json --timeout 240 --label chaos_3d_sandbox_interactables_runtime_v2`
  - Result: Chaos passed `8/8` in `15.154s`.
  - Detail: `chaos3d_sandbox_interactables_visible` reported `37` visible interactable meshes in freeplay and `46` peak in stress/final metrics; `chaos3d_sandbox_interactable_sample` reported `family_count: 6`, `families: [boss_limo, breakaway_kiosk, escape_bus_stop, hazard_generator, stunt_ramp, traffic_van]`, `mission_count: 6`, `sample_count: 120`, `total_nodes: 4467`, `hazard_profiles: 120`, and `boss_profiles: 20`.
- `python3 scripts/validate_repo.py`
  - Result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new sandbox interactable visuals are internally original Godot primitive meshes and runtime materials. No competitor vehicle models, traffic props, sandbox setpieces, screenshots, UI, audio, brands, or marketplace packs were imported.
- Headless smoke validates visible mesh coverage and family/stage linkage, but final store quality still needs live screenshot/video review, richer collision-grade setpiece feedback, and physical Android FPS/RAM/thermal evidence.
- This improves large 3D sandbox silhouettes but does not replace full vehicle physics, ragdoll physics, or long-form combat balance tuning.

### Next step
- Add deeper mission-type-specific traversal/combat stress coverage and heavier setpiece interaction feedback, then capture Android launch/performance evidence when a device path is available.

## [2026-06-14 07:56:18 +03] 3D attack phase trail sprint: boss/NPC motion VFX readability

### Summary
- Added a separate reusable `54`-node 3D attack phase trail pool inside the real Chaos sandbox `SubViewport`.
- Added six internally original attack phase families: boss ground slam, thrower wind trail, guard dash afterimage, referee warning burst, panic speed wake, and hype combo pulse.
- Synced trail family, node count, range, width, urgency, position, rotation, scale, color, and emission from active NPC archetype, state, boss flag, attack cooldown, distance to player, mission time, and live player position.
- Expanded smoke metrics and the freeplay smoke step so the run fails if visible 3D attack phase trail coverage or family variety regresses.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_attack_phase_trails_scene_smoke.json --timeout 90`
  - Result: Chaos passed in `1.135s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_attack_phase_trails_gameplay_smoke.json --timeout 230 --label chaos_3d_attack_phase_trails_runtime`
  - Result: Chaos passed `8/8` in `15.181s`.
  - Detail: `chaos3d_attack_phase_trails_visible` reported `21` visible trail meshes in freeplay and `24` peak in stress/final metrics; `chaos3d_attack_phase_trail_sample` reported `family_count: 6`, `families: [boss_ground_slam, guard_dash_afterimage, hype_combo_pulse, panic_speed_wake, referee_warning_burst, thrower_wind_trail]`, `sample_count: 7`, `total_nodes: 44`, `attack_profiles: 4`, and `boss_profiles: 1`.
- `python3 scripts/validate_repo.py`
  - Result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `python3 scripts/validate_store_metadata.py --deep-images`
  - Result: passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py`
  - Result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new attack phase trail visuals are internally original Godot primitive meshes and runtime materials. No competitor boss VFX, attack animations, models, screenshots, UI, audio, brands, or marketplace packs were imported.
- Headless smoke validates visible mesh coverage and state linkage, but final animation quality still needs live screenshot/video review and physical Android FPS/RAM/thermal evidence.
- This improves 3D motion/impact readability but still does not replace full skeletal animation, ragdoll physics, or long-form sandbox combat balancing.

### Next step
- Add deeper sandbox traversal/combat stress coverage, boss phase behavior, and larger world-scale interactables, then capture Android launch/performance evidence when a device path is available.

## [2026-06-14 07:38:56 +03] 3D NPC action rig sprint: body-pose combat readability

### Summary
- Added four reusable action-rig child meshes to every pooled 3D NPC: left arm, right arm, action cue, and action ring.
- Added six internally original 3D NPC action pose families: panic scramble, runner dash, hype cheer, guard block, thrower windup, and boss power.
- Synced action rig family, color, position, rotation, scale, cue emphasis, ring pulse, urgency, and boss scale from live NPC archetype, state, boss flag, attack cooldown, health, mission time, and pooled node index.
- Expanded smoke metrics and the freeplay smoke step so the run fails if visible 3D NPC action rig coverage or family variety regresses.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_npc_action_rig_scene_smoke.json --timeout 90` -> Chaos passed in `0.951s` before the gameplay wrapper exposed a script warning.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_npc_action_rig_gameplay_smoke.json --timeout 210 --label chaos_3d_npc_action_rig_runtime` -> failed with `0` steps after `210.011s`.
  - Debug: direct Godot smoke exposed warning-as-error type inference on the new `family_index` variable; fixed by declaring it as explicit `int`.
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_npc_action_rig_scene_smoke_v2.json --timeout 90` -> Chaos passed in `0.842s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_npc_action_rig_gameplay_smoke_v2.json --timeout 210 --label chaos_3d_npc_action_rig_runtime_v2` -> Chaos passed `8/8`; report showed `chaos3d_npc_action_rig_visible: 20` on the freeplay step, `36` peak in stress/final metrics, and `chaos3d_npc_action_rig_sample` with `family_count: 6`, `families: [boss_power, guard_block, hype_cheer, panic_scramble, runner_dash, thrower_windup]`, `sample_count: 8`, `total_nodes: 40`, `attack_profiles: 4`, and `boss_profiles: 1`.
- `python3 scripts/validate_repo.py` -> passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py` -> regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new NPC action rig visuals are internally original Godot primitive child meshes and runtime materials. No competitor character rigs, attack animations, models, screenshots, UI, audio, brands, or marketplace packs were imported.
- Headless smoke validates visible mesh coverage and state linkage, but final animation quality still needs live screenshot/video review and physical Android FPS/RAM/thermal evidence.
- This improves 3D body-pose readability but still does not replace full skeletal animation, ragdoll physics, or long-form manual sandbox combat balancing.

### Next step
- Add longer mission-type-specific sandbox traversal/combat stress coverage and richer boss/NPC attack animation phases, then capture Android launch/performance evidence when a device path is available.

## [2026-06-14 00:56:32 +03] 3D combat telegraph sprint: readable attack-state sandbox layer

### Summary
- Added a reusable `40`-node 3D combat telegraph pool inside the real Chaos sandbox `SubViewport`.
- Added six internally original combat telegraph families: boss slam, throw lane, guard lunge, referee zone, panic wake, and close attack arc.
- Synced telegraph family, range, width, urgency, color, rotation, scale, and height from active NPC archetype, state, boss flag, attack cooldown, distance to player, and live player position.
- Expanded smoke metrics and the freeplay smoke step so the run fails if visible 3D combat telegraph coverage or family variety regresses.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_combat_telegraph_scene_smoke.json --timeout 90` -> Chaos passed in `0.762s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_combat_telegraph_gameplay_smoke.json --timeout 190 --label chaos_3d_combat_telegraph_runtime` -> Chaos passed `8/8`; report showed `chaos3d_combat_telegraphs_visible: 16` on the freeplay step, `18` peak in stress/final metrics, and `chaos3d_combat_telegraph_sample` with `family_count: 6`, `families: [boss_slam, guard_lunge, panic_wake, punch_arc, referee_zone, throw_lane]`, `sample_count: 7`, and `total_nodes: 37`.
- `python3 scripts/validate_repo.py` -> passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py` -> regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new combat telegraph visuals are internally original Godot primitive/runtime work. No competitor attack VFX, models, screenshots, UI, audio, brands, or marketplace packs were imported.
- Headless smoke validates node coverage and state linkage, but final attack readability still needs live screenshot/video review and physical Android FPS/RAM/thermal evidence.
- This pass improves 3D combat readability but still does not replace full skeletal animation, ragdoll physics, or long-form manual sandbox combat balancing.

### Next step
- Add richer boss/NPC attack animation phases and longer combat traversal stress coverage, then capture Android launch/performance evidence when a device path is available.

## [2026-06-13 19:13:44 +03] 3D entity-detail sprint: readable prop and NPC child meshes

### Summary
- Added child-detail mesh layers to pooled 3D props so active objects now carry trim, item badge, handle, and damage-slash detail.
- Added child-detail mesh layers to pooled 3D NPCs so active characters now carry head, state ring, role badge, and archetype accessory detail.
- Synced detail visibility, color, scale, rotation, and pulse with live prop state, carry/throw state, damage ratio, NPC archetype, NPC state, and boss state.
- Expanded Chaos smoke metrics and the freeplay smoke step so the run fails if active prop or NPC detail mesh coverage regresses.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_entity_detail_scene_smoke.json --timeout 90` -> Chaos passed in `0.784s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_entity_detail_gameplay_smoke.json --timeout 180 --label chaos_3d_entity_detail_runtime` -> Chaos passed `8/8`; report showed `chaos3d_prop_detail_visible: 30` and `chaos3d_npc_detail_visible: 20` on the freeplay step, with final peak metrics of `39` prop detail meshes and `36` NPC detail meshes.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new entity detail is internally original Godot primitive/runtime work. No competitor characters, props, models, screenshots, UI, audio, brands, or marketplace packs were imported.
- Headless smoke validates detail-node presence and state linkage, but final character readability still needs visual review on real mobile screenshots and physical Android FPS/RAM/thermal evidence.
- This pass improves entity readability but does not yet add full skeletal animation, ragdoll physics, or long traversal/combat stress coverage.

### Next step
- Add longer mission-type-specific sandbox traversal/combat stress and richer boss/NPC attack animation states, then capture Android launch/performance evidence when a device path is available.

## [2026-06-13 19:07:09 +03] 3D mission setpiece sprint: mission-specific sandbox identity

### Summary
- Added a reusable `30`-node 3D mission setpiece pool to the real Chaos Street Arena sandbox `SubViewport`.
- Derived mission-specific 3D profiles from existing stage metadata so destruction, brawl, combo, survive, escape, and boss missions now read differently in 3D.
- Added internally original primitive-mesh families for wreck stacks, brawl rings, combo relays, survival alarms, escape gates, and boss-throne frames.
- Synced setpiece position, scale, color, emission, and rotation with the live Chaos palette, mission intensity, combo/destruction state, and gameplay pulse.
- Expanded smoke metrics and the freeplay smoke step so the run fails if visible mission setpieces or mission-family variety regress.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_mission_setpieces_scene_smoke.json --timeout 90` -> Chaos passed in `1.251s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_mission_setpieces_gameplay_smoke_v2.json --timeout 170 --label chaos_3d_mission_setpieces_runtime_v2` -> Chaos passed `8/8`; report showed `chaos3d_mission_setpieces_visible: 20` on the freeplay step, `26` peak in final metrics, `6` mission families across `120` sampled stages, and `2298` total profile nodes in the sample.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new mission setpieces are internally original Godot primitive/runtime work. No competitor models, screenshots, map layouts, characters, UI, audio, brands, or marketplace packs were imported.
- Headless smoke validates node creation, profile variety, and runtime linkage, but final visual density still needs physical Android FPS/RAM/thermal evidence.
- This adds mission identity, not full physics-grade sandbox simulation; deeper prop/NPC animation and collision stress remain necessary for store-ready confidence.

### Next step
- Add richer 3D prop/NPC animation states and longer mission-type-specific sandbox traversal/combat stress coverage, then capture Android launch/performance evidence when a device path is available.

## [2026-06-13 10:36:42 +03] 3D arena dressing sprint: staged sandbox density pass

### Summary
- Added a persistent 3D arena dressing mesh layer to the real Chaos Street Arena sandbox so the arena reads as a staged brawler space rather than a sparse primitive floor.
- Built repo-authored Godot primitive dressing families for floor tiles, side bleachers, crowd cards, poster stacks, trusses, drop lights, gates, and gate signs.
- Added four 3D accent lights and runtime sync so dressing color, emission, bounce, sway, pulse, and scale react to the existing Chaos palette and intensity state.
- Expanded Chaos smoke metrics and the freeplay spawn smoke step so the run fails if the 3D sandbox does not expose enough dressing nodes or accent lights.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_arena_dressing_scene_smoke.json --timeout 90` -> Chaos passed in `1.163s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_arena_dressing_gameplay_smoke.json --timeout 170 --label chaos_3d_arena_dressing_runtime` -> Chaos passed `8/8`; report showed `chaos3d_dressing_visible: 73`, `chaos3d_accent_lights: 4`, `chaos3d_debris_peak: 16`, `props_peak: 18`, `npcs_peak: 10`, `hazards_peak: 4`, `impact_peak: 18`, and `debris_peak: 115`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `games/chaos-street-arena/README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new arena dressing is internally original Godot primitive/runtime work. No competitor models, crowd art, signage, UI, screenshots, audio, brands, or marketplace packs were imported.
- Headless smoke validates node creation and gameplay linkage, but final density and lighting still need physical Android FPS/RAM/thermal evidence because Chaos is the heaviest runtime.
- The dressing budget is now guarded by smoke at `34` minimum visible nodes; the current run records `73`, leaving room for mobile tuning if a device pass requires trimming.

### Next step
- Add mission-specific 3D setpiece identity and richer prop/NPC animation states, then capture Android launch/performance evidence when a device path is available.

## [2026-06-04 17:05:44 +03] Real production sprint: story briefing and arena setpiece runtime pass

### What Was Done
Completed a real production sprint after the "10 meaningful tasks before test" rule was set.

Chaos-specific changes:
- enriched all `360` Chaos Street Arena missions with story beat, setpiece hook, visual hook, playtest focus, production slice, and brief audio stinger metadata
- connected stage briefing metadata to active mission info and mission preview details
- added arena setpiece dressing driven by per-mission `setpiece_hook` and `visual_hook`
- improved sandbox/mission visual identity while preserving existing props, NPCs, hazards, combo, boss, freeplay, and save systems

Shared/content changes from this sprint:
- added `scripts/enrich_stage_briefings.py`
- enriched all four games, `1440` stages total, with `10080` new stage-content fields
- updated `docs/QA_TESTING.md` with the latest clean full-QA run

### Commands Run
- `python3 scripts/enrich_stage_briefings.py`
  - Result: Chaos `2520` stage fields enriched; all four games `10080` fields enriched.
- `python3 -m py_compile scripts/enrich_stage_briefings.py scripts/run_all_qa.py scripts/run_gameplay_smoke.py scripts/run_godot_scene_smoke.py`
  - Result: passed.
- `python3 scripts/validate_repo.py`
  - Result: passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena parkur-fail-simulator chaos-street-arena --output /tmp/umuty_real_production_fix_gameplay/summary.json --timeout 90 --label=real_production_fix`
  - Result: passed for Meme, Parkour, and Chaos after explicit GDScript integer typing fixes.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_real_production_10_full_qa_fixed --scene-timeout 60 --gameplay-timeout 90 --label=real_production_10_fixed`
  - Result: passed. Repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed.

### Files Changed
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `scripts/enrich_stage_briefings.py`
- `docs/QA_TESTING.md`
- this `LOG.md`

### Rationale
Chaos needed stronger mission identity and sandbox dressing. The new metadata gives every mission a readable production intent, and the runtime setpiece markers make arenas feel less generic while staying original and store-safe.

### Risks And Assumptions
- Setpiece dressing is still code-drawn; future work should add richer prop families and break states.
- Story fields are original and store-safe; they do not reference real memes, brands, people, or copyrighted characters.
- Further work should expand sandbox spawn content beyond the current prop/NPC foundation.

### Explicit Next Step
Add a deeper sandbox spawn palette with material families, saved freeplay presets, and more visible prop break states.

## [2026-06-04 16:39:17 +03] Filtered QA smoke tooling added

### What Was Done
Added optional game filtering to the shared Godot smoke runners so Chaos Street Arena can be validated alone or inside a targeted subset without running every game each time.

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
Targeted smoke runs make it faster to validate Chaos sandbox, NPC, and prop changes while keeping the full all-game gate available for shared or release-sensitive work.

### Risks And Assumptions
- The filter only changes which projects are launched; it does not relax the smoke assertions inside each game.
- Full all-game smoke was rerun to prove the default behavior remains intact.

### Explicit Next Step
Use `--games chaos-street-arena` for quick Chaos-only iteration, then run the full all-game smoke before treating shared changes as stable.

## [2026-05-27 01:54:33 +03] GitHub single-source strategy adopted for Chaos Street Arena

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

## [2026-05-27 01:24:17 +03] External relocation repair attempt for Chaos Street Arena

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
- `rm -rf "/Volumes/ZA/Umuty/games/chaos-street-arena/godot/android/build" ...`
- `rsync -a --delete "/Users/macbook/Documents/New project/games/chaos-street-arena/godot/android/build/" "/Volumes/ZA/Umuty/games/chaos-street-arena/godot/android/build/"`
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

## [2026-05-21 00:54:18 +03] Platform refresh completed for Chaos Street Arena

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

### Chaos Result Snapshot
- Android APK: `/tmp/umuty_mobile_export_smoke_after_android_refresh/android/chaos-street-arena-debug.apk`, `79,786,247` bytes
- Android launch smoke: passed
- Android performance smoke: passed, launch PSS `132.7 MB`, short-frame warning remains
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
- `games/chaos-street-arena/LOG.md`

### Rationale
- The previous iOS blocker was environmental, not a game bug; installing the matching iOS runtime proved device-destination Xcode builds now compile.
- Android evidence had to be regenerated because `/tmp` export artifacts were cleared.

### Risks and Assumptions
- iOS signing still uses placeholder Team ID settings; real store release still needs Apple Developer signing and signed real-device/archive validation.
- Android performance smoke is still a short launch sample, not a long gameplay jank/FPS trace.

### Next Step
- Configure real Apple signing or continue with live gameplay screenshot/long-performance capture while keeping the store-ready status board updated.

## [2026-05-20 12:02:18 +03] Store-ready status board generated for Chaos Street Arena

### What Was Done
Generated a repo-local store-readiness status board that summarizes Chaos Street Arena alongside the other three Umuty games.

Changes:
- added `scripts/generate_store_ready_status.py`
- generated `store/STORE_READY_STATUS.md`
- generated `store/store_ready_status.json`
- fixed the status classifier so iOS reports with `blocked > 0` show as `blocked`, not `passed`
- updated store and setup documentation to point at the status board

### Commands Run
- `python3 scripts/generate_store_ready_status.py`
- Result summary: generated the Markdown and JSON status board; iOS device and simulator probes are correctly marked `blocked`.

### Chaos Status Snapshot
- Stages: `360`
- Store screenshots: `24`
- Store listing assets: `4`
- Android APK bytes: `79,786,247`
- iOS Xcode project exists: `true`
- Store-ready status: `not_store_ready`

### Files Changed
- `scripts/generate_store_ready_status.py`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `store/README.md`
- `docs/REPO_SETUP.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Store-readiness now has enough moving parts that a single status board is safer than relying on scattered logs.
- The board separates passed automation from manual/account/device blockers.

### Risks and Assumptions
- The board reads latest known `/tmp` QA artifacts; regenerate after each new export or platform test.
- Manual store-console work still cannot be completed purely from the repo.

### Next Step
- Use the status board as the next release blocker checklist and clear disk before retrying iOS platform work.

## [2026-05-20 11:39:29 +03] iOS Xcode build probe added for Chaos Street Arena

### What Was Done
Added an automated iOS Xcode build probe and ran it against the exported Chaos Street Arena Xcode project.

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
- Result summary: all four games were classified as `blocked`, not failed; Chaos blockers were `xcode_destination_unavailable` and `xcode_platform_runtime_missing`.
- `python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_stable_gradle/ios --output-dir /tmp/umuty_ios_simulator_build_probe_current --destination 'generic/platform=iOS Simulator' --allow-blocked`
- Result summary: all four games were classified as `blocked`, not failed; Chaos simulator blockers also included `ios_simulator_destination_not_eligible`.
- `python3 scripts/run_godot_scene_smoke.py --output /tmp/umuty_scene_smoke_after_ios_probe_120.json --timeout 120`
- Result summary: all four Godot scenes passed with the normal QA timeout.
- `python3 -m py_compile scripts/validate_store_metadata.py scripts/run_ios_xcode_build_smoke.py scripts/run_all_qa.py && python3 scripts/validate_store_metadata.py`
- Result summary: Python compile checks passed and structural store validation passed for all four games.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_after_ios_probe_docs --label=after_ios_probe_docs_full_qa --scene-timeout 180 --gameplay-timeout 120`
- Result summary: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed with `6` QA steps passed and `0` failures.

### Chaos iOS Probe Result
- Exported project: `/tmp/umuty_mobile_export_smoke_stable_gradle/ios/chaos-street-arena-ios.xcodeproj`
- Scheme: `chaos-street-arena-ios`
- Device-destination status: `blocked`
- Simulator-destination status: `blocked`
- Reports: `/tmp/umuty_ios_xcode_build_smoke_current/ios_xcode_build_smoke_summary.json`, `/tmp/umuty_ios_simulator_build_probe_current/ios_xcode_build_smoke_summary.json`

### Files Changed
- `scripts/run_ios_xcode_build_smoke.py`
- `scripts/run_all_qa.py`
- `scripts/validate_store_metadata.py`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Store readiness needs iOS build evidence, but current blockers are outside Chaos gameplay code.
- A repeatable blocker report keeps the next iOS step precise: free disk, finish Xcode runtime/platform prerequisites, then retry real-device or supported Apple Silicon validation.

### Risks and Assumptions
- Godot stable documentation currently says iOS simulator export is not supported, so simulator launch should not be treated as the main release path.
- The current Apple Team ID is still a placeholder and cannot prove App Store signing.

### Next Step
- Free disk, install/finish the required Xcode iOS platform runtime if needed, add real Apple Team ID/signing, then rerun the iOS Xcode probe for Chaos Street Arena.

## [2026-05-20 11:21:51 +03] Store listing icons and feature graphics generated for Chaos Street Arena

### What Was Done
Generated store listing icon and feature graphic candidates for Chaos Street Arena and connected them to structural store validation.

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

### Chaos Listing Asset Result
- Manifest: `store/chaos-street-arena/listing_asset_manifest.json`
- App Store icon: `store/chaos-street-arena/icons/app_store_1024.png`
- Google Play icon: `store/chaos-street-arena/icons/google_play_512.png`
- Feature graphics: `store/chaos-street-arena/feature_graphic/en.png`, `store/chaos-street-arena/feature_graphic/tr.png`
- Provenance: `internal_original`, generated from repo-local Umuty icon and atlas art

### Files Changed
- `scripts/generate_store_listing_assets.py`
- `scripts/validate_store_metadata.py`
- `store/chaos-street-arena/icons/`
- `store/chaos-street-arena/feature_graphic/`
- `store/chaos-street-arena/listing_asset_manifest.json`
- `store/README.md`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos needs upload-ready listing visuals that sell sandbox comedy while staying clearly stylized and store-safe.
- The listing assets stay generated from original in-repo Umuty art to avoid unsafe third-party brand, meme, or celebrity material.

### Risks and Assumptions
- These are candidate listing assets and still need final human review in real App Store Connect and Google Play Console previews.
- Final live arena screenshots remain separate from app icons and feature graphics.

### Next Step
- Add live arena screenshot capture scenes and final manual listing asset approval for Chaos Street Arena.

## [2026-05-20 11:14:56 +03] Store screenshot candidates generated for Chaos Street Arena

### What Was Done
Generated store screenshot candidates for Chaos Street Arena and added screenshot validation to the store metadata gate.

Changes:
- added `scripts/generate_store_screenshots.py`
- expanded `scripts/validate_store_metadata.py` to validate screenshot manifests, image dimensions, RGB mode, file presence, and store font files
- added OFL-licensed Noto Sans font files under `store/fonts/` for correct Turkish text rendering
- generated Chaos screenshots for English and Turkish
- generated Apple iPhone 6.9 inch `1290x2796`, Apple iPad 13 inch `2064x2752`, and Google Play phone `1080x1920` targets
- updated store and QA documentation with screenshot caveats and official size references

### Commands Run
- `python3 scripts/generate_store_metadata.py && python3 scripts/generate_store_screenshots.py && python3 scripts/validate_store_metadata.py`
- Result summary: generated `96` store screenshots across four games and passed structural store validation.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_store_screenshots --label=store_screenshots_full_qa`
- Result summary: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed.

### Chaos Screenshot Result
- Screenshot manifest: `store/chaos-street-arena/screenshots/screenshot_manifest.json`
- Generated count for this game: `24` screenshots
- Locales: English and Turkish
- Targets: `apple_iphone_6_9`, `apple_ipad_13`, `google_phone`
- Example inspected manually: `store/chaos-street-arena/screenshots/tr/google_phone/02.png`

### Files Changed
- `scripts/generate_store_screenshots.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_metadata.py`
- `store/fonts/NotoSans-Regular.ttf`
- `store/fonts/NotoSans-Bold.ttf`
- `store/fonts/OFL.txt`
- `store/chaos-street-arena/screenshots/`
- `store/README.md`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos needs carefully controlled store visuals because its slapstick brawler pitch must avoid looking like realistic violence.
- The generated candidates emphasize stylized props, offline play, and campaign scale without real brands or meme likenesses.

### Risks and Assumptions
- These are generated store screenshot candidates using original in-repo art and layout tooling.
- Final strict release should compare or replace them with live arena gameplay captures from polished scenes before upload.

### Next Step
- Add live arena screenshot capture scenes and final manual screenshot approval for Chaos Street Arena.

## [2026-05-20 03:28:33 +03] Store metadata and privacy declarations added for Chaos Street Arena

### What Was Done
Generated two-language store metadata and privacy/age-rating declarations for Chaos Street Arena as part of the four-game store-readiness track.

Changes:
- added `store/chaos-street-arena/listing.en.json`
- added `store/chaos-street-arena/listing.tr.json`
- added `store/chaos-street-arena/privacy.json`
- added `store/chaos-street-arena/age_rating_notes.json`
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
- Chaos has the most sensitive rating surface because of slapstick brawling and breakable props; age-rating notes must be explicit before store submission.
- Store copy and privacy assumptions now live in repo and can be validated.

### Risks and Assumptions
- Public support URL and public privacy policy URL are still placeholders.
- Apple and Google questionnaire answers must be completed manually in the store consoles before release.
- Chaos needs careful manual review for cartoon/slapstick violence frequency.

### Next Step
- Replace public URL placeholders and capture final Chaos store screenshots from polished arena scenes.

## [2026-05-20 03:20:46 +03] Android launch performance smoke added for Chaos Street Arena

### What Was Done
Added quick Android launch performance evidence collection and verified Chaos Street Arena on the booted emulator.

Changes:
- added `scripts/run_android_performance_smoke.py`
- connected the performance gate to `scripts/run_all_qa.py` behind `--with-android-performance`
- collected `dumpsys meminfo`, `dumpsys gfxinfo`, `framestats`, screenshot, and crash log after launching the Chaos APK
- documented that short launch frame samples are not enough for final jank/FPS decisions

### Commands Run
- `python3 scripts/run_android_performance_smoke.py --serial emulator-5554 --apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android --output-dir /tmp/umuty_android_performance_smoke_store_ready_warned --sample-seconds 8`
- Result summary: all four games passed Android performance smoke with frame-sample warnings.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_with_android_launch_perf_warned --label=with_android_launch_perf_warned_full_qa --with-android-launch --with-android-performance --android-apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android`
- Result summary: repo validator, asset tooling, mobile export config, scene smoke, gameplay smoke, Appium launch, and Android performance smoke all passed.

### Chaos Performance Result
- Launch PSS: `191.0 MB`
- Screenshot: `/tmp/umuty_android_performance_smoke_store_ready_warned/chaos-street-arena/performance_sample.png`
- Meminfo: `/tmp/umuty_android_performance_smoke_store_ready_warned/chaos-street-arena/meminfo.txt`
- Gfxinfo: `/tmp/umuty_android_performance_smoke_store_ready_warned/chaos-street-arena/gfxinfo.txt`
- Warning: only `4` rendered frames were captured, so final FPS/jank decisions need a longer gameplay trace.

### Files Changed
- `scripts/run_android_performance_smoke.py`
- `scripts/run_all_qa.py`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos is the heaviest sandbox slice, so launch memory and crash checks must be automated before deeper stress/performance passes.
- This establishes a repeatable Android performance artifact folder for future comparisons.

### Risks and Assumptions
- Emulator performance is not a substitute for low-end physical Android testing.
- The current smoke does not yet spawn NPCs/props before measuring frame stability.

### Next Step
- Add longer sandbox stress Perfetto/gfxinfo pass and store screenshot capture scenes for Chaos Street Arena.

## [2026-05-20 03:14:32 +03] Appium Android launch smoke added for Chaos Street Arena

### What Was Done
Added and verified a real Android emulator launch gate for Chaos Street Arena using Appium `UiAutomator2`.

Changes:
- added `scripts/run_appium_android_launch_smoke.py`
- connected Appium launch smoke to `scripts/run_all_qa.py` behind `--with-android-launch`
- installed and launched the exported Chaos APK on `emulator-5554`
- verified Appium session creation, launcher activity, running process, screenshot capture, and crash-buffer cleanliness
- documented the launch workflow in central QA/setup docs

### Commands Run
- `emulator -avd Pixel_3a_API_33_arm64-v8a -no-snapshot -no-audio -no-boot-anim`
- Result summary: Android emulator booted as `emulator-5554`.
- `python3 scripts/run_appium_android_launch_smoke.py --serial emulator-5554 --apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android --output-dir /tmp/umuty_appium_android_launch_smoke_store_ready`
- Result summary: all four games passed Appium Android launch smoke.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_with_android_launch --label=with_android_launch_full_qa --with-android-launch --android-apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android`
- Result summary: repo validator, asset tooling, mobile export config, scene smoke, gameplay smoke, and Appium Android launch smoke all passed.

### Chaos Launch Result
- APK: `/tmp/umuty_mobile_export_smoke_stable_gradle/android/chaos-street-arena-debug.apk`
- Package: `com.umuty.chaosstreetarena`
- Activity: `com.godot.game.GodotAppLauncher`
- Process id during smoke: `6422`
- Screenshot: `/tmp/umuty_appium_android_launch_smoke_store_ready/chaos-street-arena/launch.png`
- Screenshot size: `430,755` bytes

### Files Changed
- `scripts/run_appium_android_launch_smoke.py`
- `scripts/run_all_qa.py`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos has the busiest sandbox presentation, so Android runtime launch proof is required before heavier performance and stress QA.
- This keeps Chaos inside the same automated store-readiness gate as the other three games.

### Risks and Assumptions
- This is a launch smoke only; it does not yet drive sandbox combat/freeplay actions through Appium.
- The test currently uses an emulator, not a low-end physical Android device.

### Next Step
- Add Android FPS/RAM sampling and store screenshot capture scenes for Chaos Street Arena.

## [2026-05-20 03:06:52 +03] Mobile export gate stabilized for Chaos Street Arena

### What Was Done
Used Chaos Street Arena as the already-working mobile-rendering baseline, then folded it into the stabilized four-game Android/iOS export gate.

Changes:
- confirmed Chaos already had the required mobile rendering compatibility settings
- regenerated Chaos Android/iOS export presets and launcher icons
- changed iOS icon generation so App Store icons are opaque `RGB` PNGs instead of transparent PNGs
- added reusable Android build-template setup automation for all games
- added real mobile export smoke automation for Android APK and iOS Xcode project generation
- added Android Gradle cache cleanup before each export to avoid stale cache timeout failures
- updated full-QA timeouts for post-export/import stability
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

### Chaos Export Result
- Android artifact: `/tmp/umuty_mobile_export_smoke_stable_gradle/android/chaos-street-arena-debug.apk`
- Android artifact size: `79,786,247` bytes
- iOS artifact: `/tmp/umuty_mobile_export_smoke_stable_gradle/ios/chaos-street-arena-ios`
- iOS artifact check: Xcode project directory exists and contains `30` files
- iOS icon check: `games/chaos-street-arena/godot/export/icons/ios_app_store_1024.png` is opaque `RGB`

### Files Changed
- `games/chaos-street-arena/godot/export_presets.cfg`
- `games/chaos-street-arena/godot/export/icons/*.png`
- `scripts/ensure_android_build_templates.py`
- `scripts/run_mobile_export_smoke.py`
- `scripts/generate_mobile_export_assets.py`
- `scripts/validate_mobile_exports.py`
- `scripts/run_all_qa.py`
- `docs/QA_TESTING.md`
- `docs/REPO_SETUP.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos proved the target mobile renderer settings were viable, then all four games were normalized around that export path.
- The sandbox game is the heaviest-feeling project, so keeping it inside the same export smoke gate prevents it from drifting away from mobile readiness.

### Risks and Assumptions
- Android build templates are local generated files and are ignored by git.
- iOS export currently proves Xcode project generation only; simulator launch/signing are still pending.
- Android export can be slow because clean Gradle cache exports are more reliable than reusing stale cache state.

### Next Step
- Add Appium launch smoke for the generated Chaos Android APK and then expand longer NPC/prop collision stress coverage.

## [2026-03-26 18:51:21 +03 +0300] Project 4 reserved with concept package

### What Was Done
Reserved `Chaos Street Arena` as the fourth Umuty game line and documented the first complete concept package for it. The package includes the approved store-safe main name, alternate backup names, the sandbox-brawler pitch, the map and mission structure, a feasible MVP slice, and a long-term growth plan designed to preserve the chaotic humor without relying on copyrighted meme characters or real-world brands.

The project was intentionally framed as a compact map-based sandbox game rather than a full open world. This keeps the production target realistic while still allowing breakable props, funny NPC reactions, brawling, throw interactions, mission replayability, and expandable content packs later.

### Commands Run
- `rg -n "three|3 games|Meme Dash Arena|Merge Meme Market|Parkour Fail Simulator" README.md docs games -S`
- Result summary: identified root docs that still described the lineup as three games and needed a fourth-game update.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `README.md`
- `docs/LEGAL_IP_CHECK.md`
- `docs/REPO_SETUP.md`
- `docs/game-design/chaos-street-arena.md`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Keeps the fourth project formally inside the repo instead of leaving it as a chat-only idea.
- Preserves the high-level creative direction so future work can start without rethinking the whole concept.
- Gives the chaos sandbox idea a store-safe, legally cleaner framing from day one.

### Next Step
- Add a lightweight Godot skeleton for `Chaos Street Arena` after the first three active game lines reach a stronger vertical-slice state.

## [2026-03-26 19:02:28 +03 +0300] Bilingual architecture reserved for Project 4

### What Was Done
Aligned `Chaos Street Arena` with the new Umuty bilingual standard at the documentation layer. Even though this fourth project is still in concept-prep mode and does not yet have a Godot runtime skeleton, its README and production direction now explicitly reserve the same shared localization architecture used by the first three active games: shared common strings plus a per-game localization file, with English and Turkish as required launch languages.

This keeps Project 4 from drifting into a separate structure later and makes future implementation easier when the gameplay scaffold is added.

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed for the active runtime projects and their localization resources.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this log entry.

### Files Changed
- `README.md`
- `docs/LOCALIZATION.md`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Keeps the fourth game aligned with the same bilingual publishing rule as the other games.
- Prevents documentation drift before the Godot skeleton exists.
- Preserves a single shared localization pattern across the monorepo.

### Risks and Assumptions
- No runtime verification exists yet for Project 4 because its Godot scaffold has not been created.
- The actual key set for Project 4 will still need to be authored once menus and missions exist.

### Next Step
- Add the `Chaos Street Arena` Godot project skeleton with the same shared localization autoload pattern when Project 4 moves from concept-prep into active implementation.

## [2026-04-05 04:20:42 +03 +0300] Chaos Street Arena Godot skeleton and first gameplay pass added

### What Was Done
Moved `Chaos Street Arena` from documentation-only concept status into a real Godot project with a first playable gameplay pass. This step created the fourth active runtime line in the Umuty monorepo and aligned it with the same shared `Godot 4.6.1` + `umuty_core` + bilingual localization structure used by the first three games.

Implemented the first runtime slice with these systems:
- top-down sandbox arena movement
- punch, kick, grab, and throw interactions
- breakable prop objects
- reactive NPC behavior states
- six mission types across the generated campaign:
- destruction
- brawl
- combo chaos
- survive
- escape
- boss
- style score and medal tracking
- map-completion costume rewards
- menu preview and loadout text in both English and Turkish

Also extended the repo generators and validation rules so Project 4 now participates in the same data pipeline as the other games:
- stage generator now produces `120` missions for `Chaos Street Arena`
- validator now checks Game 4 stage counts and localization parity
- root docs and Chaos README now reflect that Project 4 has an active Godot implementation rather than only a future placeholder

### Commands Run
- `mkdir -p 'games/chaos-street-arena/godot/addons' 'games/chaos-street-arena/godot/autoload' 'games/chaos-street-arena/godot/data' 'games/chaos-street-arena/godot/scenes' 'games/chaos-street-arena/godot/scripts' 'games/chaos-street-arena/godot/ui' && ln -s '../../../../shared/godot/umuty_core' 'games/chaos-street-arena/godot/addons/umuty_core'`
- Result summary: created the fourth game's Godot folder structure and linked shared runtime helpers through `addons/umuty_core`.
- `python3 scripts/generate_stage_data.py`
- Result summary: generated `game_config.json` and `stages.json` for `Chaos Street Arena` with `120` missions and authored mission metadata.
- `python3 scripts/validate_repo.py`
- Result summary: passed after adding Project 4 to the validator; stage counts, manifests, and localization files are consistent across all four games.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1`; the same macOS certificate-store warning appeared, but it did not block project loading.
- `rg -n "future Godot|concept-prep|future Godot project|Game 4 docs \\+ future" README.md docs games/chaos-street-arena -S`
- Result summary: found the remaining placeholder text that still described Project 4 as future-only so the affected docs could be updated.
- `find games/chaos-street-arena/godot -maxdepth 2 -type f | sort`
- Result summary: confirmed the expected project files now exist under the new runtime folder.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `scripts/generate_stage_data.py`
- `scripts/validate_repo.py`
- `README.md`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/godot/project.godot`
- `games/chaos-street-arena/godot/icon.svg`
- `games/chaos-street-arena/godot/scenes/main.tscn`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/game_config.json`
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The user explicitly asked us to keep continuing instead of stopping after the first three games.
- Project 4 needed to stop being only a concept package if the monorepo was going to feel like a real multi-game production line.
- Adding Game 4 to the same generator and validator flow reduces future drift and keeps all four games aligned technically.

### Risks and Assumptions
- The current chaos sandbox is a lightweight first slice, not a final polished combat sandbox. NPC AI, player feedback, and throw feel still need real playtesting and tuning.
- Costume rewards are implemented in save state and menu text, but visible costume swapping is not yet drawn onto the player.
- The arena is currently one compact sandbox room with mission remixing through data; future map identity can be made more distinct with themed art and hazard layers.

### Next Step
- Deepen `Chaos Street Arena` by making costumes visibly apply to the player and by adding stronger fail/impact juice so the sandbox moments feel more clip-worthy.

## [2026-04-05 04:22:26 +03 +0300] Chaos Street Arena second pass added visible costume swap and impact feedback

### What Was Done
Applied a second gameplay-feedback pass to the new `Chaos Street Arena` runtime so the sandbox slice does not feel too dry. The player character now visibly reflects the latest unlocked costume through palette swaps, and arena interactions now generate expanding impact-ring feedback for hits, prop destruction, throws, and player damage.

This is still lightweight, but it immediately makes the chaos loop more legible:
- different unlocked costumes now affect the player draw colors
- punches, kicks, thrown props, prop breaks, NPC knockouts, and player hits now emit visible impact pulses
- menu/runtime logic did not need new save fields because the effect reuses the existing costume unlock path

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; localization, manifests, and stage counts remained valid after the visual feedback pass.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project still loads successfully in Godot `4.6.1`; the known macOS certificate-store warning continues to appear but does not block loading.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The first chaos runtime pass established structure, but sandbox games depend heavily on immediate readable feedback.
- Costume unlocks were already stored in save state, so making them visible on the player was a high-value follow-up.
- Impact pulses improve readability of hits and destruction without needing a full VFX asset pipeline yet.

### Risks and Assumptions
- Costume application is currently color-palette based, not a full silhouette or sprite swap.
- Impact rings are lightweight draw effects; richer sound, particles, and screen shake can still improve the feel later.

### Next Step
- Add stronger NPC personality differences and mission-specific hazard behavior so each chaos mission type feels less like the same arena with a different target number.

## [2026-04-05 04:34:13 +03 +0300] Chaos Street Arena hazard layer and NPC personality pass completed

### What Was Done
Expanded the `Chaos Street Arena` gameplay slice so missions now differ by more than just target numbers. This pass introduced a mission-specific hazard layer driven directly from generated stage data and deepened NPC behavior so each archetype now has a clearer role inside the sandbox loop.

Implemented hazard runtime behavior in `main.gd` for:
- `blast_barrel`
- `security_beam`
- `hype_speaker`
- `alarm_pulse`
- `spill_zone`
- `shockwave_pad`

The hazard system now has its own update loop, draw layer, trigger logic, movement modifier support, and state-push helpers. This means hazards can now:
- damage or push the player
- damage props and NPCs
- slow movement in spill zones
- change NPC state pressure around active danger zones
- create stronger mission identity across the same compact arena layout

NPC behavior was also made more distinct:
- `runner` NPCs now try to escape through the exit and can lower chaos score if they get out
- `hype` NPCs now enter cheer mode and periodically feed extra chaos score
- `guard` NPCs now strafe while hostile instead of only walking straight at the player
- `boss` anchor logic is now reused so guard behavior and arena pressure read more coherently

Finally, hazard information is now surfaced in both supported languages through the menu preview and the in-play detail line, so the player can read what kind of stage pressure is active before and during a mission.

### Commands Run
- `python3 scripts/generate_stage_data.py`
- Result summary: regenerated `Chaos Street Arena` mission data so the new authored hazard fields remained synchronized with the runtime pass.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the hazard/localization updates; stage counts, manifests, and bilingual key parity remained valid.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: first run exposed a parse error at `res://scripts/main.gd:465`, which confirmed the partially inserted hazard patch still had an indentation break.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '448,485p'`
- Result summary: isolated the bad indentation in the thrown-prop collision branch so the syntax issue could be corrected safely.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: second run loaded successfully in Godot `4.6.1`; the known macOS certificate-store warning still appears, but it does not block loading.
- `python3 scripts/validate_repo.py`
- Result summary: re-ran validation after the syntax fix and final localization/README updates; the repository remained consistent.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `scripts/generate_stage_data.py`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The previous chaos pass still felt structurally correct but behaviorally flat.
- A sandbox brawler benefits a lot from readable mission pressure and NPC personality differences because those two systems generate the funny emergent moments.
- Adding hazard identity through generated stage data keeps future scaling practical across all `120` missions instead of hand-authoring every map variation.

### Risks and Assumptions
- Hazards are still lightweight code-driven effects, not final authored VFX/audio set pieces.
- NPC archetypes are now more differentiated, but their balance still needs manual playtesting and tuning inside the editor.
- The same compact arena is still being remixed through behavior, data, and rewards; stronger map-specific art identity can be added later without replacing this runtime structure.

### Next Step
- Add a broader juice pass to `Chaos Street Arena` with sound hooks, better fail-state readability, and more authored map dressing so the sandbox becomes more clip-worthy without exploding scope.

## [2026-04-05 04:42:10 +03 +0300] Chaos Street Arena juice pass added audio, result cards, and map dressing

### What Was Done
Applied the next readability and juice pass to `Chaos Street Arena` so the sandbox slice feels more like a real game loop and less like a raw systems prototype.

This pass added three major layers:
- repo-owned procedural audio cues for combat, throws, breaks, hazards, clear, and fail states
- a bilingual clear/fail result card overlay to make mission outcomes easier to read
- map-specific code-driven arena dressing so the ten map themes look less interchangeable even before full art production

The runtime now loads a shared in-repo audio path through a local Godot symlink and registers these original internal cues:
- `chaos_hit`
- `chaos_throw`
- `chaos_break`
- `chaos_alarm`
- `chaos_clear`
- `chaos_fail`

The result card layer now persists outcome context after a mission returns to the menu and exposes:
- a win/fail title
- a short result summary
- a follow-up hint line with hazard and NPC context

The draw pass was also expanded with map dressing logic keyed by `map_id`, which adds floor accents and themed shapes for each of the ten sandbox locations without introducing any external assets or new licensing risk.

### Commands Run
- `ln -s ../../../audio/rendered games/chaos-street-arena/godot/audio`
- Result summary: linked the central rendered-audio folder into the Chaos Godot project so the scene can load internal original cues through `res://audio/...`.
- `python3 scripts/generate_audio_placeholders.py`
- Result summary: regenerated the shared procedural audio catalog and added the new `chaos-street-arena` cue files plus updated manifest records.
- `python3 scripts/validate_repo.py`
- Result summary: passed after localization and audio-manifest updates; stage counts, manifests, and bilingual key parity remained consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: first run exposed a parse error at `res://scripts/main.gd:850`, which identified an indentation break inside the shockwave hazard branch.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '836,866p'`
- Result summary: isolated the malformed indentation in the shockwave NPC push block and guided the repair.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: second run exposed another indentation break at `res://scripts/main.gd:1149`, this time inside the prop-destruction branch introduced during audio-hook wiring.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1138,1160p'`
- Result summary: isolated the malformed indentation in `_damage_prop` so the function could be normalized safely.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: third run exposed one final indentation issue at `res://scripts/main.gd:1420`, inside menu label refresh code after the result-card additions.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1408,1436p'`
- Result summary: isolated the menu-label indentation issue and also verified the nearby preview-detail block formatting.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: final run loaded successfully in Godot `4.6.1`; the known macOS certificate-store warning still appears, but it does not block loading.
- `python3 scripts/validate_repo.py`
- Result summary: re-ran repository validation after the final syntax fixes; consistency checks still passed.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/audio` (symlink)
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`
- `scripts/generate_audio_placeholders.py`
- `audio/manifest/audio_assets.json`
- `audio/source/chaos-street-arena/...`
- `audio/rendered/chaos-street-arena/...`

### Why This Step
- The previous hazard/NPC pass improved behavior variety, but the game still lacked the kind of immediate feedback and readability a chaos sandbox needs.
- Audio hooks and a result card make clears and failures easier to understand without needing a full content-heavy UI layer.
- Code-driven map dressing improves identity across the `10` map themes while staying inside the low-cost, repo-owned asset strategy.

### Risks and Assumptions
- The new sound effects are still procedural placeholders; they are original and in-repo, but not final polish.
- The result card improves readability, but it still needs a human play session to tune pacing, wording density, and audio balance.
- Map dressing is intentionally lightweight and does not replace future hand-authored environmental art.

### Next Step
- Playtest `Chaos Street Arena` manually in the editor and tune combat timing, hazard cadence, and sound levels now that the sandbox has a fuller feedback loop.

## [2026-04-05 04:47:00 +03 +0300] Chaos Street Arena combo chain and threat HUD pass completed

### What Was Done
Added a gameplay-readability pass focused on momentum and threat clarity inside `Chaos Street Arena`.

This pass introduced:
- a combo chain system with decay timer and peak-combo tracking
- a live hazard threat readout in the in-play HUD
- result-card summaries updated with peak combo information
- a cleanup fix for the grab selection flow so nearest-prop pickup no longer depends on loop indentation side effects

Combo handling is now part of the runtime loop. Player-caused hits and breaks can extend the chain, while incoming damage breaks the current combo. The combo system also adds small incremental chaos bonuses so chaining actions feels mechanically meaningful instead of being only cosmetic.

Hazard pressure is now more readable in play:
- the HUD exposes the current threat state
- active hazards now read differently from hazards still on cooldown
- the player can read when the next mission-specific pressure spike is coming instead of only reacting after it triggers

The pass also cleaned up a few code paths that had become structurally messy during the previous juice work:
- nearest prop grab flow was moved fully outside the search loop
- hazard-triggered damage calls were marked as non-combo sources
- win/fail result payloads now carry combo information consistently

### Commands Run
- `rg -n "_damage_prop\\(|_damage_npc\\(|combo_|hazard_runtime" games/chaos-street-arena/godot/scripts/main.gd games/chaos-street-arena/godot/data/localization.json`
- Result summary: verified the new combo and hazard-runtime references landed in both runtime code and localization resources.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1` after the combo/threat pass; the known macOS certificate-store warning still appears, but it does not block loading.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the HUD/localization updates; stage counts, manifests, and bilingual key parity remained consistent.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The sandbox already had stronger hazards and better audiovisual feedback, but it still lacked a clear sense of action momentum.
- Combo chains give the player a reason to keep actions flowing instead of playing the arena like disconnected micro-skirmishes.
- A visible threat timer makes mission hazards feel learnable and gameable, not random.

### Risks and Assumptions
- Combo balance has not yet been tuned in a real manual play session, so the bonus curve may need adjustment after actual feel testing.
- Threat text improves readability, but it does not replace real warning VFX or stronger telegraph animation later.
- The current combo system is still code-driven and minimalist; future content can add mission hooks or medals tied to combo performance.

### Next Step
- Add a manual editor playtest pass for `Chaos Street Arena` and tune combo decay, hazard cooldown readability, and audio mix against real gameplay feel.

## [2026-04-05 04:53:41 +03 +0300] Chaos Street Arena telegraph and impact pass added warning cues and screen shake

### What Was Done
Extended the previous combo/threat work with stronger moment-to-moment readability and impact feedback.

This pass added:
- warning telegraphs before hazard activation
- lightweight screen shake tied to hits, breaks, throws, and hazard spikes
- small runtime gauge bars for combo flow and hazard pressure
- a more explicit `incoming` threat state for hazards that are about to fire

The playfield now communicates danger in a more layered way:
- hazard cooldowns still appear in text
- hazards close to firing now switch to an `incoming` state in the HUD
- the arena itself now shows pre-fire warning shapes around the affected hazard zone
- impacts carry more weight because combat and hazard beats can shake the playfield briefly

This turn also finished normalizing the hazard trigger block after multiple iterative edits had left the `match` section partially malformed. The safest fix was to rewrite the full `_trigger_hazard()` `match` body into a clean, consistently indented version.

### Commands Run
- `rg -n "hazard.runtime.incoming|screen_shake|_draw_runtime_gauges|_add_shake|COMBO_WINDOW|HAZARD_WARNING_WINDOW" games/chaos-street-arena/godot/scripts/main.gd games/chaos-street-arena/godot/data/localization.json`
- Result summary: confirmed the new telegraph, shake, and runtime-state references landed in code and localization resources.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: initial verification exposed a sequence of indentation and `match`-label parse issues while integrating the new telegraph/shake layer.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '456,476p'`
- Result summary: isolated the first draw-layer indentation break after adding runtime gauges and flash handling.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '904,928p'`
- Result summary: isolated malformed indentation inside the `shockwave_pad` branch.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '892,908p'`
- Result summary: confirmed case-label drift in the lower half of the hazard `match` block.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '832,932p'`
- Result summary: inspected the entire `_trigger_hazard()` function and then replaced the whole `match` body with a clean version instead of continuing one-line patching.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: final run loaded successfully in Godot `4.6.1`; the known macOS certificate-store warning still appears, but it does not block loading.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the telegraph/shake/HUD updates; stage counts, manifests, and bilingual key parity remained consistent.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Combo and threat text helped, but the arena still needed more pre-impact communication and heavier contact feel.
- Telegraphs make hazards feel fairer and more learnable.
- Lightweight screen shake improves the feel of chaos moments without needing a full camera system or expensive asset work.

### Risks and Assumptions
- Screen shake intensity still needs manual tuning against real editor play sessions.
- The warning telegraphs are code-drawn and intentionally lightweight; they are not a replacement for future handcrafted VFX.
- The gauge bars improve readability, but their exact placement and prominence may still need iteration after playtesting.

### Next Step
- Run a real manual play session in the Godot editor and tune telegraph lead time, shake strength, combo decay, and hazard pressure against actual feel.

## [2026-04-05 05:01:31 +03 +0300] Chaos Street Arena mobile touch controls wired into the gameplay slice

### What Was Done
Added an in-game touch-control layer to `Chaos Street Arena` so the sandbox now has a real mobile-facing input surface instead of relying only on keyboard keys.

This pass introduced:
- a visible left-side movement pad that appears only during missions
- a live touch nub that tracks current directional input
- three right-side action buttons for punch, kick, and grab/throw
- touch handling for `InputEventScreenTouch` and `InputEventScreenDrag`
- desktop mouse-drag emulation for the movement pad so the touch flow can be tuned locally without a phone in hand
- localized button labels in both `English` and `Turkish`

The new controls are intentionally lightweight and code-driven:
- they reuse the existing HUD layer instead of adding a heavier Control-scene dependency
- they stay hidden in menu state so the mission select screen remains clean
- they feed the same combat and movement functions as keyboard input, which reduces branching risk and keeps balance behavior unified across control schemes

### Commands Run
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1,260p'`
- Result summary: inspected the new touch-control declarations and UI-build section to verify the mobile pad and action buttons were created in the expected HUD layer.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '261,620p'`
- Result summary: inspected the touch helper methods, `_process()` movement merge, and `_unhandled_input()` event handling to confirm the new inputs were wired into gameplay flow.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '620,1180p'`
- Result summary: inspected menu/start-stage transitions and downstream runtime code to ensure touch visibility toggles did not collide with the existing sandbox systems.
- `rg -n "_show_menu|_start_stage|_apply_locale|_on_touch_|touch_" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: verified the new touch-control references landed in all expected call sites without orphaned handlers.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1480,1715p'`
- Result summary: inspected locale application, button handlers, and menu/play label refresh to confirm the touch UI participates in the bilingual HUD flow.
- `nl -ba games/chaos-street-arena/godot/data/localization.json | sed -n '1,240p'`
- Result summary: verified that the touch labels and updated control-help copy exist in both locales.
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and bilingual localization parity stayed valid after the mobile-input additions.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1` after the touch-control pass; the known macOS certificate-store warning still appears, but it does not block loading.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- All four projects are meant to ship on mobile, so `Chaos Street Arena` needed a real touch-facing input surface instead of postponing mobile usability until the end.
- Wiring the touch layer now lets us tune arena pacing, threat readability, and combat feel against the actual control style the eventual Android and iOS builds will use.
- Keeping the touch UI inside the existing runtime makes future iteration cheaper and safer than bolting it on after balance work.

### Risks and Assumptions
- The touch controls are functionally wired, but they still need a real manual play session to tune button placement, move-pad radius, and thumb comfort on an actual phone-sized screen.
- Desktop mouse emulation helps local iteration, but it is not a substitute for real device feel testing.
- The new buttons currently use clean code-driven styling rather than final art-driven UI treatment.

### Next Step
- Open `Chaos Street Arena` in the Godot editor, run a manual playtest with the new touch controls, and tune pad size, action-button spacing, and combat timing against real mission flow.

## [2026-04-05 05:04:09 +03 +0300] Chaos Street Arena touch buttons now reflect cooldown and carry state

### What Was Done
Extended the new mobile-control layer with stateful action-button feedback so the touch HUD now tells the player whether actions are actually ready.

This pass introduced:
- disabled styling for touch buttons
- punch and kick buttons dimming while attack cooldown is active
- automatic `GRAB` to `THROW` label switching when the player is carrying a prop
- grab-button disabling when no prop is close enough to pick up and nothing is currently held
- a shared nearest-prop helper so UI readiness and gameplay grab rules stay in sync

The touch controls now behave more like a proper mobile action layer:
- action readiness is readable without trial taps
- throw state is explicit during fast chaos moments
- the UI no longer guesses at grab availability using separate logic

### Commands Run
- `rg -n "func _try_attack|func _try_grab_or_throw|attack_cd|held_prop_index|_update_play_labels|_apply_locale" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: mapped the combat, cooldown, and carry-state paths before extending touch-button behavior.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1180,1495p'`
- Result summary: inspected attack, grab, throw, and damage flow to place the new shared helpers where they would not drift from gameplay logic.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1700,1785p'`
- Result summary: inspected localized HUD refresh flow so the touch labels and state updates could piggyback on the existing bilingual UI path.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the touch-state pass; stage counts, manifests, and localization parity stayed consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1` after the touch-button state update; the known macOS certificate-store warning still appears, but it does not block loading.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '330,470p'`
- Result summary: spot-checked the new style and helper block after validation to confirm the cooldown and carry-state UI logic landed in the expected region.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Visible buttons were a strong first step, but mobile controls still needed to communicate readiness clearly.
- A static `GRAB` label becomes misleading once the player is already holding an object.
- Reusing the same nearest-prop rule in both UI and gameplay reduces future tuning drift.

### Risks and Assumptions
- The dimmed disabled state is functionally clear in code and validation, but still needs a real editor or device play session for feel tuning.
- This is readability feedback, not yet a full cooldown meter or radial timer.
- The grab/throw label assumes the current simple two-state interaction model remains in place.

### Next Step
- Manually playtest `Chaos Street Arena` in the Godot editor and tune touch-button spacing, cooldown readability, and grab-range feel against real sandbox pacing.

## [2026-04-05 05:06:08 +03 +0300] Chaos Street Arena grab flow now highlights nearby props in the arena

### What Was Done
Added a small visual-guidance pass for the mobile grab flow so the player can more easily read which prop is currently available for pickup.

This pass introduced:
- a pulsing highlight on the nearest grabbable prop while the player is empty-handed
- a carried-prop outline and linking line so held-object state reads faster in motion
- a slight scale emphasis on the touch `grab/throw` button when the action is available or currently holding a prop

The goal of this pass was not more mechanics, but better readability:
- the arena now points at the pickup target instead of asking the player to infer it
- the carried state is easier to parse during dense sandbox moments
- touch-button emphasis and world-space prop emphasis now reinforce each other

### Commands Run
- `rg -n "func _prop_rect|draw_rect\\(_prop_rect|_has_held_prop|_nearest_grabbable_prop_index" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: mapped the prop-draw and grab-helper regions before adding world-space pickup guidance.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '560,660p'`
- Result summary: inspected the main draw loop to place the new grabbable-prop highlight pass directly beside the existing prop rendering.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1800,1875p'`
- Result summary: verified surrounding HUD and mission-text code so the new visual pass stayed isolated from unrelated localization and goal logic.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the grab-highlight pass; stage counts, manifests, and localization parity remained consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1` after the prop-highlight pass; the known macOS certificate-store warning still appears, but it does not block loading.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '468,660p'`
- Result summary: spot-checked the new touch-button emphasis and prop-highlight drawing block after validation.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Mobile grab flows are much clearer when the world itself indicates the current pickup target.
- The new stateful touch button helped, but players still needed a quick in-arena hint for what the button would affect.
- World highlight plus button emphasis gives the sandbox a more readable action loop without adding cost-heavy art assets.

### Risks and Assumptions
- The pulsing highlight is intentionally lightweight and may still need tuning for brightness and thickness after manual playtesting.
- The carried-prop line is a usability cue, not final visual polish.
- This pass improves readability but does not replace real device testing for thumb-speed pickup behavior.

### Next Step
- Run a real editor playtest for `Chaos Street Arena` and tune the pulse intensity, carry-line visibility, and touch-button spacing against actual sandbox motion.

## [2026-04-05 05:08:36 +03 +0300] Chaos Street Arena HUD and touch layout now adapt to viewport size

### What Was Done
Added a responsive layout pass so the mobile controls and HUD are no longer locked to the original fixed desktop coordinates.

This pass introduced:
- a `_layout_ui()` pass that recomputes key HUD positions from the current viewport size
- a lightweight `_ensure_ui_layout()` guard that reapplies layout when the viewport changes
- viewport-aware placement for:
- title, status, info, and detail labels
- stage selector, start, retry, and language buttons
- touch move pad and touch action buttons
- result backdrop and result card panel

The practical goal here was mobile safety and future device flexibility:
- the touch pad and action buttons now hug screen edges with dynamic margins instead of fixed magic numbers
- the result card recenters itself from the current viewport instead of assuming a single desktop resolution
- menu and gameplay HUD elements now have a better chance of staying readable on different landscape sizes

### Commands Run
- `rg -n "_notification|get_viewport_rect|position = Vector2\\(|size = Vector2\\(" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: mapped the fixed-position UI regions before refactoring them into a viewport-driven layout pass.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '140,320p'`
- Result summary: inspected the original UI-build section to identify every control that needed responsive placement.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1660,1765p'`
- Result summary: inspected locale and label refresh flow so the responsive layout work would not collide with existing menu/play state updates.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the responsive-layout pass; stage counts, manifests, and localization parity remained consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1` after the viewport-layout update; the known macOS certificate-store warning still appears, but it does not block loading.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '300,430p'`
- Result summary: spot-checked the new `_layout_ui()` and `_ensure_ui_layout()` helpers after validation.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The touch layer was already getting stronger, but it was still positioned with fixed coordinates that assume a single screen shape.
- Mobile release quality depends heavily on UI staying readable and reachable across different device sizes.
- Moving layout logic into a viewport-driven helper is much cheaper than retrofitting responsive behavior later across multiple HUD elements.

### Risks and Assumptions
- This pass improves structural responsiveness, but it still needs real editor and device playtests to verify thumb comfort and label density.
- The current layout assumes a landscape-forward experience; portrait behavior has not been tuned.
- Dynamic placement helps safety, but it is not a substitute for platform-specific safe-area testing on real notched devices.

### Next Step
- Open `Chaos Street Arena` in the Godot editor and check the new layout at a few different window sizes, then tune margins and button sizing against actual mobile feel.

## [2026-04-05 05:11:34 +03 +0300] Chaos Street Arena touch pad now has smoothing and button cooldown fill

### What Was Done
Added a control-feel polish pass for the mobile input layer so movement and action readiness read more smoothly during play.

This pass introduced:
- a dynamic touch-pad motion radius derived from the live pad size instead of a fixed hardcoded value
- a small deadzone and remapped input curve so tiny thumb jitter does not create accidental drift
- a smoothed `touch_move_target` flow so movement transitions feel less abrupt
- mini fill bars inside the action buttons to show readiness at a glance
- a tracked attack cooldown cap so the fill bar can reflect punch and kick timing more honestly

The practical result is a more readable and less twitchy touch layer:
- the move pad should feel less noisy near center
- button readiness is no longer communicated only by dimming
- the visual timing of the attack buttons now tracks the current cooldown window instead of staying static

### Commands Run
- `rg -n "attack_cd =|attack_cd :=|_start_stage|_show_menu|_try_attack\\(" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: mapped the current attack cooldown flow before adding a shared cooldown-cap value for the mobile UI.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '48,120p'`
- Result summary: inspected the variable block to place the new touch-target and cooldown-tracking state cleanly.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '850,910p'`
- Result summary: inspected menu and stage-start reset paths so the new cooldown state would reinitialize correctly.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1420,1465p'`
- Result summary: inspected the attack flow so punch and kick could report their own cooldown window to the new touch meter logic.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the touch smoothing and fill-meter pass; stage counts, manifests, and localization parity remained consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1` after the control-feel pass; the known macOS certificate-store warning still appears, but it does not block loading.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '390,620p'`
- Result summary: spot-checked the new touch meter helpers, pad radius helpers, and smoothed input flow after validation.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Responsive placement made the controls safer on different screens, but the pad and buttons still needed a better feel layer.
- Small center jitter is especially annoying on touch movement pads.
- Cooldown dimming helped, but a fill bar gives the player a faster read on readiness during rapid sandbox combat.

### Risks and Assumptions
- The deadzone and smoothing values are sensible defaults, but still need real playtesting for final feel.
- The new button fill bars improve readability, but they are still minimalist and not final visual polish.
- Real-device thumb behavior may still push these values in either direction after testing.

### Next Step
- Run a real editor playtest for `Chaos Street Arena` and tune touch deadzone, smoothing speed, and cooldown readability against actual combat pacing.

## [2026-04-05 05:11:34 +03 +0300] Chaos Street Arena mobile attacks now support a short input buffer

### What Was Done
Added a small attack-buffer layer for punch and kick so near-ready taps are not lost as easily on touch controls.

This pass introduced:
- a short `ATTACK_BUFFER_WINDOW` for punch and kick requests
- tracked buffered attack kind and timer state
- queued execution in the main play loop as soon as attack cooldown reaches zero
- button-state feedback that keeps the queued attack button visually emphasized while the buffer is active
- touch and keyboard attack routes both pointing at the same buffered request path

The goal here was control forgiveness, not new combat mechanics:
- rapid touch taps near the end of cooldown should feel less wasteful
- the player gets a small amount of timing grace without turning the game into auto-combat
- keyboard and touch now share the same attack-request behavior instead of diverging

### Commands Run
- `rg -n "_on_touch_punch_pressed|_on_touch_kick_pressed|_try_attack|attack_cd|_process\\(|_refresh_touch_action_buttons" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: mapped the current touch-button, cooldown, and attack flow before inserting the new buffer path.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '96,180p'`
- Result summary: inspected the state variable region to place the buffer timer and queued-attack fields cleanly.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '600,760p'`
- Result summary: inspected button-refresh, runtime loop, and input handling so the buffer could integrate without fighting the new touch feedback layer.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1768,1815p'`
- Result summary: inspected the later input/control region before reconnecting touch handlers to the buffered request route.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the attack-buffer pass; stage counts, manifests, and localization parity remained consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1` after the buffer update; the known macOS certificate-store warning still appears, but it does not block loading.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '580,730p'`
- Result summary: spot-checked the queued-button feedback and buffered execution path after validation.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1486,1545p'`
- Result summary: confirmed the attack function still owns the actual cooldown assignment while the new request path only handles buffering.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1836,1860p'`
- Result summary: confirmed the touch attack handlers now call the buffered request flow.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: deterministic timestamp for this entry reused from the same implementation pass.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Mobile combat often feels harsher than keyboard input when taps land just before cooldown finishes.
- The touch layer already had better visual readability, but still needed a little execution forgiveness.
- Sharing the same request path for touch and keyboard reduces future drift in combat behavior.

### Risks and Assumptions
- The buffer window is intentionally short and may still need tuning after real playtesting.
- Too much buffer would make combat feel mushy, so this remains conservative for now.
- This improves forgiveness, but it is still not a replacement for real mobile feel testing.

### Next Step
- Manually playtest `Chaos Street Arena` in the Godot editor and tune the attack buffer window, cooldown readability, and touch combat pacing against actual missions.

## [2026-04-05 05:14:55 +03 +0300] Chaos Street Arena queued touch attacks now preserve near-ready taps

### What Was Done
Added a short buffered-attack layer for `punch` and `kick` so taps made just before cooldown ends are not lost.

This pass introduced:
- a shared `ATTACK_BUFFER_WINDOW`
- queued attack kind + timer state
- a `_request_attack()` path used by both touch and keyboard attack inputs
- buffered execution inside the main play loop as soon as `attack_cd` reaches zero
- button emphasis so the queued attack remains visibly primed while waiting to fire

This is a feel-and-forgiveness improvement, not a combat overhaul:
- rapid mobile taps are less likely to be wasted by tiny timing misses
- touch and keyboard now use the same request path for attacks
- the button feedback layer stays in sync with the new buffered state

### Commands Run
- `rg -n "_on_touch_punch_pressed|_on_touch_kick_pressed|_try_attack|attack_cd|_process\\(|_refresh_touch_action_buttons" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: mapped the current touch-button, cooldown, and attack-flow paths before inserting the new request/buffer layer.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '96,180p'`
- Result summary: inspected the state-variable block to place the queued-attack timer and related fields cleanly.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '600,760p'`
- Result summary: inspected the runtime loop and touch-button refresh flow so the queued attack could integrate with the existing mobile feedback systems.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1768,1815p'`
- Result summary: inspected the input/control region before reconnecting touch attacks to the new buffered request path.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the buffered-attack pass; stage counts, manifests, and localization parity remained consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1` after the queue/buffer update; the known macOS certificate-store warning still appears, but it does not block loading.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '580,730p'`
- Result summary: spot-checked the queued-button feedback and buffered execution path after validation.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1486,1545p'`
- Result summary: confirmed the actual cooldown assignment still lives in `_try_attack()` while `_request_attack()` only manages buffering.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1836,1915p'`
- Result summary: confirmed the touch attack handlers now route through the buffered request flow and the locale refresh still runs cleanly.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Mobile combat often feels harsher than keyboard combat when taps land a fraction too early.
- The touch layer already had stronger readability, but still needed a little timing forgiveness.
- Sharing one request path for touch and keyboard reduces long-term drift in combat behavior.

### Risks and Assumptions
- The buffer window is intentionally short and still needs manual tuning.
- Too large a buffer would make combat feel mushy, so this implementation stays conservative.
- This improves forgiveness, but it is still not a replacement for real editor/device feel testing.

### Next Step
- Open `Chaos Street Arena` in the Godot editor and tune the attack buffer window, cooldown readability, and touch combat pacing against actual mission flow.

## [2026-04-05 05:14:55 +03 +0300] Chaos Street Arena now has an in-game pause overlay for mobile-friendly session flow

### What Was Done
Added a real in-game pause system so `Chaos Street Arena` can be safely interrupted mid-mission without dropping straight back to the main menu.

This pass introduced:
- a dedicated top-bar pause button during active missions
- a centered pause panel with `resume` and `exit` actions
- localized pause strings in both `English` and `Turkish`
- paused-mode handling in the main runtime loop so mission simulation actually freezes
- keyboard pause/resume support on `Esc` and `P`

The pause layer is especially important for the mobile target:
- players need a quick way to stop and continue without losing mission flow
- exiting from the pause panel is cleaner than forcing a fail or abrupt menu jump
- the pause card now provides a quick snapshot of mission state with stage, chaos, time, and HP

### Commands Run
- `rg -n "pause|resume|mode == \\\"play\\\"|_show_menu|retry_button|language_button|start_button|Button.new\\(" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: mapped the current HUD button and mode-flow structure before inserting a new pause branch.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '150,280p'`
- Result summary: inspected the UI-build region to place the pause button and pause panel safely alongside the existing mobile controls and result card.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '900,980p'`
- Result summary: inspected menu/start-stage transitions so pause visibility and overlay cleanup would reset cleanly.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1836,1915p'`
- Result summary: inspected late-file handlers and locale logic before wiring the new pause controls into the existing input and localization flow.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the pause-overlay pass; stage counts, manifests, and localization parity remained consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot_mono.app/Contents/MacOS/Godot' --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.1` after the pause work; the known macOS certificate-store warning still appears, but it does not block loading.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '180,360p'`
- Result summary: spot-checked the injected pause button and pause panel build block after validation.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '780,880p'`
- Result summary: spot-checked the new paused runtime branch and `Esc/P` handling path.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '2064,2092p'`
- Result summary: confirmed locale refresh no longer forces paused state back into menu-style labels.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: deterministic timestamp reused for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- A mobile-friendly game loop needs a safe interruption flow, not just retry and fail states.
- The touch layer was getting stronger, but active mission control still lacked a clean session-management affordance.
- Adding pause now makes future playtesting and eventual mobile shipping much more realistic.

### Risks and Assumptions
- The pause overlay is structurally in place, but still needs real manual testing to judge spacing and interruption feel.
- The current pause flow favors a simple `resume / exit` model and does not yet include settings inside the overlay.
- This improves session safety, but not platform-specific background/foreground lifecycle handling yet.

### Next Step
- Open `Chaos Street Arena` in the Godot editor and manually test `pause`, `resume`, and `exit` behavior together with touch controls and combat flow.

## [2026-04-12 15:35:23 +03 +0300] Chaos Street Arena pause flow now supports restart and lifecycle-aware auto-pause

### What Was Done
Finished the next pause-system pass for `Chaos Street Arena` so the in-mission interruption flow is more practical on mobile and desktop.

This pass completed two related pieces:
- the pause overlay now exposes a dedicated `restart` action that relaunches the current mission immediately without first returning to menu flow
- the runtime now listens for application focus-loss and pause lifecycle notifications and automatically opens the pause state when the player leaves the app mid-mission

This keeps the mission safer during real mobile usage:
- accidental app switches are less likely to leave the game simulation running unseen
- testing loops are faster because the player can restart the current mission directly from the pause card
- the pause panel now better matches the expected shipping UX for a touch-first chaos brawler

The pause copy was also updated in both supported locales so the overlay now clearly communicates all three paths: `resume`, `restart`, and `exit`.

### Commands Run
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '150,280p'`
- Result summary: verified the focus-loss notification hook and the pause-button build region before finishing the restart flow.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '580,650p'`
- Result summary: verified the pause overlay refresh path and confirmed the new restart label needed a matching localization key.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '2038,2064p'`
- Result summary: confirmed the pause handler block still lacked a restart callback and identified the clean insertion point.
- `nl -ba games/chaos-street-arena/godot/data/localization.json | sed -n '1,220p'`
- Result summary: confirmed the existing pause strings were present in both locales and the new restart key still needed to be added.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the restart and lifecycle pause pass; stage counts, manifests, and localization parity remained consistent.
- `find /Applications -maxdepth 2 \( -name 'Godot*' -o -name '*.app' \) | rg 'Godot|godot'`
- Result summary: resolved the installed Godot app path after the older `Godot_mono` binary path no longer existed on this machine.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot.app/Contents/MacOS/Godot' --headless --path 'games/chaos-street-arena/godot' --quit`
- Result summary: project loaded successfully in Godot `4.6.2` after the pause update.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Touch-first games need a clean restart path during rapid retry loops, especially while balancing short chaos missions.
- Mobile lifecycle interruptions are common, so auto-pausing on focus loss reduces the risk of invisible state drift during real use.
- Completing this now makes later manual feel testing more representative of real device behavior.

### Risks and Assumptions
- The lifecycle hook pauses on focus loss and application pause, but it still needs manual device/editor testing to confirm the feel is not too aggressive on every platform.
- Restart currently reuses the existing `_start_stage(current_stage_id)` path; that is clean for now, but future stage bootstrap changes should keep that path idempotent.
- The pause card is more complete, yet still does not expose settings or audio sliders.

### Next Step
- Open `Chaos Street Arena` in the Godot editor and manually test `restart`, background/foreground interruption, and touch-combat continuity together on actual mission flow.

## [2026-04-12 15:42:41 +03 +0300] Chaos Street Arena pause overlay now includes persistent quick toggles for SFX and screen shake

### What Was Done
Expanded the `Chaos Street Arena` pause panel so it now acts as a lightweight in-mission control surface instead of only a stop/resume card.

This pass added:
- a localized `Quick Toggles` row inside the pause overlay
- a persistent `SFX` toggle that immediately affects all cue playback
- a persistent `screen shake` toggle that immediately disables or re-enables camera-like hit feedback
- save-backed defaults so the player keeps these preferences between sessions

The implementation keeps the interaction practical for mobile iteration:
- players can mute feedback without leaving the mission loop
- players who prefer calmer visuals can disable shake mid-run
- the toggles live in the same place as `resume`, `restart`, and `exit`, so session control is starting to feel more complete

The pause overlay also now visually reflects the active state of those toggles through localized button text and state-aware styling.

### Commands Run
- `rg -n "_play_sfx|audio|shake|settings|SaveBus.get_value|SaveBus.set_value|pause_panel|pause_actions" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: mapped the clean insertion points for save-backed settings, pause panel controls, and the two runtime feedback systems that needed to respect those toggles.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1,140p'`
- Result summary: inspected top-level state and save configuration so the new toggle values could be persisted with the existing profile.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '280,380p'`
- Result summary: inspected the pause panel build block and identified where a dedicated quick-toggle row could be inserted without fighting the existing pause actions.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '430,500p'`
- Result summary: inspected responsive layout sizing and adjusted pause panel height so the extra controls fit more safely on different viewport sizes.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '2440,2505p'`
- Result summary: inspected the existing save helpers and extended them with a dedicated boolean reader instead of ad hoc casting.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the quick-toggle pass; stage counts, manifests, and localization parity remained consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot.app/Contents/MacOS/Godot' --headless --path 'games/chaos-street-arena/godot' --quit`
- Result summary: project loaded successfully in Godot `4.6.2` after the new pause settings were added.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The pause flow was getting strong, but it still lacked any player-facing control over feedback intensity.
- A compact mobile-first brawler benefits from letting players reduce noise and visual aggression without leaving the loop.
- This also removes one of the explicit gaps called out in the previous pause-system notes.

### Risks and Assumptions
- The quick toggles now persist, but they still need real manual feel testing to decide whether the current button wording and styling read clearly enough on small screens.
- `SFX` is now globally gated at the local `_play_sfx` entry point, which is clean for now as long as future audio additions also route through that function.
- `Screen shake` is now globally gated at `_add_shake`, which is also clean for the current runtime but should remain the single source of shake effects going forward.

### Next Step
- Open `Chaos Street Arena` in the Godot editor and manually test pause-panel readability, toggle persistence, and the difference in touch-combat feel with `SFX` and `screen shake` both on and off.

## [2026-04-12 16:01:44 +03 +0300] Chaos Street Arena received a six-part readability and session-flow pass

### What Was Done
Pushed a broader gameplay-readability pass across `Chaos Street Arena` to improve how a mission starts, how critical runtime events are communicated, and how results are explained back to the player.

This pass covered six concrete improvements:
- added a short `Ready / Go` intro countdown that freezes simulation briefly at mission start
- added a reusable runtime notice panel for short live callouts during missions
- used that notice system for mission briefings right after stage load
- added an `exit open` notice for escape missions once the chaos threshold is reached
- added a critical low-HP warning plus a pulsing danger border around the screen
- improved boss readability with a focus ring and direction guide, and upgraded result cards with best-delta and performance stats

Together these make the game feel less abrupt and more readable:
- touch players get a fairer opening beat before immediate combat pressure
- mission objectives are reinforced without forcing the player to reread dense HUD text
- sudden state changes like low HP or escape unlocks now land more clearly
- the result card now explains how the run compared to the previous best instead of ending on vague summary copy

### Commands Run
- `rg -n "result_card|_win_stage|_fail_stage|_start_stage|_process\\(|mission_time|combo_peak|escape|boss|goal|info_label|detail_label|result_" games/chaos-street-arena/godot/scripts/main.gd`
- Result summary: mapped the mission-flow, HUD, and result-card regions that needed to cooperate for a multi-part readability pass.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '760,980p'`
- Result summary: inspected live touch, combo, process-loop, and draw logic before inserting intro freeze handling, runtime alerts, and critical-state visuals.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1888,2015p'`
- Result summary: inspected mission-complete/fail paths so the new result-card details could be added without breaking save progression.
- `nl -ba games/chaos-street-arena/godot/scripts/main.gd | sed -n '1720,1815p'`
- Result summary: checked attack/grab handlers and then gated them during the intro countdown so early taps do not leak into the frozen start window.
- `nl -ba games/chaos-street-arena/godot/data/localization.json | sed -n '1,220p'`
- Result summary: mapped all existing result, boss, intro, and pause strings before adding the new bilingual notice/callout text.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the six-part readability pass; stage counts, manifests, and localization parity remained consistent.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot.app/Contents/MacOS/Godot' --headless --path 'games/chaos-street-arena/godot' --quit`
- Result summary: project loaded successfully in Godot `4.6.2` after the new countdown, notice, boss-focus, and result-card logic was added.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured deterministic timestamp for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The core sandbox systems were growing, but the player-facing read of those systems still lagged behind.
- Fast mobile-focused games benefit a lot from short, well-placed callouts instead of relying only on static HUD text.
- The result card needed to become more actionable if we want repeated runs and better long-term retention.

### Risks and Assumptions
- The countdown and notice timings are tuned conservatively for now and still need real manual feel testing.
- The boss focus line is intentionally lightweight; if it feels too busy in-editor, it may need shorter distance gating or lower alpha.
- The result-card copy is denser than before, so small-screen readability still needs to be judged manually.

### Next Step
- Open `Chaos Street Arena` in the Godot editor and tune the intro timing, notice durations, boss-focus intensity, and result-card readability against real touch-driven mission flow.

## [2026-04-19 15:53:31 +03 +0300] Chaos Street Arena received an arena-detail and silhouette polish pass

### What Was Done
Applied a broader art-direction polish pass on top of the already system-rich `Chaos Street Arena` slice.

This pass added:
- generated stage metadata for `theme_id`, `setpiece_style`, `lighting_mode`, and `music_cue`
- a repo-owned loop music track wired into the active project
- stronger sky-band and arena-lighting presentation in the main draw pass
- richer floor decals and setpiece-specific dressing tied to the generated map metadata
- more distinct prop silhouettes per prop type instead of mostly color-only differentiation
- more distinct NPC silhouettes per archetype so guards, hype NPCs, runners, and the boss read faster at a glance
- original SVG arena direction sheet under the repo asset source tree

### Commands Run
- `python3 scripts/generate_stage_data.py`
- Result summary: regenerated the full 120-mission campaign with richer environment metadata.
- `python3 scripts/generate_audio_placeholders.py`
- Result summary: generated `chaos_loop.wav` and refreshed audio manifest records.
- `python3 scripts/validate_repo.py`
- Result summary: passed after the metadata expansion and manifest updates.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot.app/Contents/MacOS/Godot' --headless --path 'games/chaos-street-arena/godot' --import --quit`
- Result summary: imported the new loop track into the project after the earlier parse fix.
- `HOME=/tmp/umuty-godot-home '/Applications/Godot.app/Contents/MacOS/Godot' --headless --path 'games/chaos-street-arena/godot' --quit`
- Result summary: project loaded successfully after the visual pass; headless Godot still ends with the known non-blocking resource-at-exit warning.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/README.md`
- `assets/source/chaos-street-arena/arena-kit.svg`
- `audio/rendered/chaos-street-arena/chaos_loop.wav`

### Why This Step
- `Chaos Street Arena` already had more systems than the other games, so the next leverage point was faster visual readability and stronger mood.
- The user explicitly asked us not to shy away from better-looking presentation.
- Stronger silhouettes and arena identity improve both gameplay readability and store-facing screenshot quality.

### Risks and Assumptions
- The new music loop and richer dressing improve feel, but proper manual balancing against combat intensity still needs real playtesting.
- The new prop/NPC shapes are still cheap vector-like forms rather than final bespoke illustration.
- Headless verification proved the project loads, but cannot tell us if the new visual density is perfect on a handheld screen.

### Next Step
- Run a manual playtest pass in-editor to tune visual density, music loudness, and prop/NPC readability during peak-chaos fights.

## [2026-04-24 21:36:31 +03 +0300] Chaos Street Arena received first real Android smoke proof and an iOS export/build investigation pass

### What Was Done
Closed the long-open mobile setup loop for `Chaos Street Arena` by moving from environment prep into actual build and test execution.

On Android:
- repaired and stabilized the local Godot Android export pipeline
- added a real Android export preset inside the game project
- fixed the Android template folder so Godot no longer polluted `android/build` with imported `.import` files
- forced Android runtime rendering to `gl_compatibility`, which removed the earlier black-screen-on-emulator problem caused by the previous Vulkan path
- exported a fresh debug APK
- launched a persistent PTY shell session so the Android emulator could stay alive across multiple adb commands
- installed the APK to the local `Pixel_3a_API_33_arm64-v8a` emulator
- launched the app, captured a screenshot, dumped the UI tree, and collected logcat
- confirmed that the app now reaches the main menu and renders correctly on the emulator instead of failing at presentation

On iOS:
- added an iOS Godot export preset so the project can generate an Xcode project directly from the monorepo
- exported `Chaos Street Arena` into a real Xcode project under `godot/build/ios`
- verified the generated Xcode scheme and attached it to XcodeBuildMCP defaults
- investigated the earlier Xcode simulator linker failure in depth
- identified the root cause: the generated simulator `libgodot.a` is `x86_64`-only on this machine, while local iOS simulators are `arm64`
- proved that an `x86_64` workaround build can succeed in Xcode, but also proved that this binary cannot be installed onto the local Apple Silicon `arm64` simulators
- proved that the project can also produce an unsigned local Apple-Silicon-targeted build output for `Designed for iPad/iPhone on My Mac`, but it is not directly runnable as a clean end-user smoke path yet

This means the honest platform state is now much better defined:
- Android: real build + install + launch + visible render confirmed
- iOS: project export and Xcode build path confirmed, but simulator execution still blocked by official template architecture mismatch and missing real Apple signing configuration

### Commands Run
- `godot --headless --path '/Users/macbook/Documents/New project/games/chaos-street-arena/godot' --import --quit`
- Result summary: refreshed imports before mobile exports and confirmed the project still loads.
- `godot --headless --path '/Users/macbook/Documents/New project/games/chaos-street-arena/godot' --export-debug 'Android Debug' '/Users/macbook/Documents/New project/games/chaos-street-arena/godot/build/android/chaos-street-arena-debug.apk'`
- Result summary: produced a fresh Android debug APK successfully after cleaning `android/build` and adding `.gdignore`.
- `adb start-server`
- Result summary: Android platform tools are available and daemon starts cleanly.
- `emulator -avd 'Pixel_3a_API_33_arm64-v8a' -no-window -gpu swiftshader_indirect -no-snapshot-save -no-boot-anim`
- Result summary: emulator can boot successfully when kept alive inside a persistent PTY shell session.
- `adb -s emulator-5554 install -r '/Users/macbook/Documents/New project/games/chaos-street-arena/godot/build/android/chaos-street-arena-debug.apk'`
- Result summary: APK install succeeded.
- `adb -s emulator-5554 shell am start -n 'com.umuty.chaosstreetarena/com.godot.game.GodotAppLauncher'`
- Result summary: app launch succeeded.
- `adb -s emulator-5554 exec-out screencap -p > /tmp/chaos-android-pty-1.png`
- Result summary: captured a visible Android smoke screenshot showing the Chaos Street Arena menu rendered on-device.
- `adb -s emulator-5554 exec-out uiautomator dump /dev/tty > /tmp/chaos-android-pty-1.xml`
- Result summary: confirmed the app surface is live in the Godot fragment container.
- `adb -s emulator-5554 logcat -d > /tmp/chaos-android-pty-1.log`
- Result summary: logcat shows `usesVulkan(): false`, `renderer: gl_compatibility`, and successful OpenGL ES initialization on the emulator.
- `godot --headless --path '/Users/macbook/Documents/New project/games/chaos-street-arena/godot' --export-debug 'iOS Debug Project' '/Users/macbook/Documents/New project/games/chaos-street-arena/godot/build/ios/chaos-street-arena-ios.zip'`
- Result summary: exported a working Xcode project, `.xcframework`, `.pck`, and related iOS files.
- `xcodebuild -project '/Users/macbook/Documents/New project/games/chaos-street-arena/godot/build/ios/chaos-street-arena-ios.xcodeproj' -scheme 'chaos-street-arena-ios' -showdestinations`
- Result summary: confirmed both local arm64 simulators and `Designed for [iPad,iPhone]` Mac destination exist.
- `xcodebuild ... -destination 'platform=iOS Simulator,id=22D68270-9111-408B-802C-153F9A0C3F0C' build`
- Result summary: failed with `_main` missing because the extracted simulator `libgodot.a` on this machine is `x86_64` while the simulator build target is `arm64`.
- `lipo -info '/Users/macbook/Documents/New project/games/chaos-street-arena/godot/build/ios/chaos-street-arena-ios.xcframework/ios-arm64_x86_64-simulator/libgodot.a'`
- Result summary: proved the so-called dual-arch simulator archive is actually `x86_64` only here.
- `xcodebuild ... ARCHS=x86_64 EXCLUDED_ARCHS=arm64 ONLY_ACTIVE_ARCH=YES build`
- Result summary: Xcode can produce a successful x86_64 simulator app bundle as a workaround.
- `install_app_sim({ appPath: '/tmp/chaos-ios-derived-x86/Build/Products/Debug-iphonesimulator/chaos-street-arena-ios.app' })`
- Result summary: simulator install failed because local simulators require arm64.
- `xcodebuild ... -destination 'id=00008112-001E08C0222BC01E' CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build`
- Result summary: generated an unsigned local `Debug-iphoneos` app bundle for the `Designed for iPad/iPhone on My Mac` destination.

### Files Changed
- `games/chaos-street-arena/godot/export_presets.cfg`
- `games/chaos-street-arena/godot/project.godot`
- `games/chaos-street-arena/godot/android/.build_version`
- `games/chaos-street-arena/README.md`
- `docs/REPO_SETUP.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The user confirmed Xcode installation, so we finally had the missing prerequisite to validate real mobile flows instead of only preparing the environment.
- Android needed an end-to-end proof that the exported game does more than build; it now has one.
- iOS needed a truthful technical diagnosis instead of vague “not ready” language; the architecture mismatch is now explicitly identified and reproducible.

### Risks and Assumptions
- Android canvas input automation remains only partially proven because the visible menu renders, but the custom-drawn `Start Stage` button is not exposed through the Android accessibility tree. Full gameplay progression still needs a manual tap/playtest pass in-editor or on-device.
- The iOS export preset uses placeholder Team ID `ABCDE12XYZ` only so Godot can generate the Xcode project. Real iPhone deployment or App Store work will require the real Apple Team ID and signing assets.
- iOS simulator execution is currently blocked by the official Godot template architecture produced on this machine, not by game code.

### Next Step
- Keep Android momentum by doing a short manual gameplay pass on the emulator or a real device so we can verify canvas input, mission start, pause flow, and result-card readability.
- For iOS, either provide the real Apple Team ID and signing assets for device testing or replace the current Godot iOS template with one that contains a true `arm64` simulator slice before trying simulator automation again.

## [2026-05-01 10:53:14 +03 +0300] Premium visual baseline pass applied after prototype-quality concern

### What Was Done
Responded to the user's direct feedback that the games looked too simple and below current mobile-market expectations. For `Chaos Street Arena`, the main goal was to make the brawler arena look less like a debug box and more like a compact polished chaos stage.

Implemented:
- shared `PremiumCanvas` helper usage through `res://addons/umuty_core/scripts/premium_canvas.gd`
- gradient sky, radial lighting, light beams, fine screen texture, and vignette
- neon arena framing with glow and stronger presentation depth
- arena floor grid, slanted floor accents, and stronger per-map dressing foundation
- player contact shadow, glow, outline, head border, and direction readability
- prop contact shadows, outline treatment, and glow while carried or thrown
- NPC contact shadows, outlines, and state-based glow for hostile, panic, and cheer behavior

This pass improves the already system-heavy game so its visuals better match its feature density.

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and localization files stayed consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.2`; only the known resource-at-exit warning remained.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene started for a short headless runtime check without script/resource errors; only the known resource-at-exit warning remained.

### Files Changed
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `shared/godot/umuty_core/README.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- `Chaos Street Arena` had the richest mechanics but still looked too simple at first glance.
- A brawler needs strong contact shadows, readable props/NPCs, and a more convincing arena floor to feel satisfying.
- This keeps the current repo-owned asset rule while giving us a stronger visual base for later sprite art.

### Risks and Assumptions
- This is still a code-drawn upgrade; it will not fully match commercial games that use custom illustration, 3D models, or polished sprite sheets.
- The Android smoke test should be repeated after this visual pass because extra drawing can affect low-end performance.
- The next visual pass should use real repo-owned sprite assets for props, NPC archetypes, and player animation.

### Next Step
- Re-run Android smoke/performance checks and then produce a first sprite-art pack for props, NPCs, and the player.

## [2026-05-01 11:15:21 +03 +0300] Competitive visual audit applied to Chaos Street Arena

### What Was Done
Responded to the user's concern that the four games still looked too simple compared with current mobile-market examples. For `Chaos Street Arena`, the research comparison focused on sandbox comedy and destruction-game readability: chaotic but readable arenas, prop personality, NPC state clarity, exaggerated action trails, and impact-heavy feedback.

Market references checked and recorded in `docs/COMPETITIVE_VISUAL_AUDIT.md`:
- `Dude Theft Wars FPS Open world` Google Play listing: open-world/sandbox comedy, ragdoll/action positioning, offline fun, and high-volume mobile reach.
- `Kick the Buddy` Google Play listing: stylized funny destruction, ragdoll dummy language, and toy-like stress-relief presentation.
- `Stumble Guys` Google Play listing: chaotic obstacle/action readability and collectible customization language.

Implemented in this game:
- ambient particles across the arena and upper scene
- glossy arena-frame sweep and premium corner brackets
- player action trails and body gloss
- thrown/carried prop action trails
- prop gloss treatment and stronger object polish
- NPC body gloss so enemies/civilians feel less like plain rectangles

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and localization files remain consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.2`; only the known resource-at-exit warning remained.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-01 11:15:21 +03 +0300` for this entry.

### Files Changed
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `shared/godot/umuty_core/README.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The brawler already has more systems than the other games, but it needed the screen to communicate chaos and polish immediately.
- Competitor learning was kept at the genre level only: readable props, motion trails, comic impact, and stylized sandbox energy.
- This pass stays within the no-paid-assets/no-third-party-art rule while improving visual density.

### Risks and Assumptions
- This is still a code-drawn brawler look, not final illustrated sandbox art.
- Props and NPCs need dedicated repo-owned sprite sheets before the game can visually compete with stronger commercial sandbox titles.
- Android performance should be rechecked because this is the densest game and now has more draw calls.

### Next Step
- Build the first Chaos sprite-art pack: player pose sheet, NPC archetypes, breakable prop variants, impact decals, and a screenshot arena layout.

## [2026-05-11 00:44:12 +03 +0300] Competitive escalation: brawler actors, props, and source sheet

### What Was Done
The user escalated the quality goal and rejected settling for a near-market look. For `Chaos Street Arena`, this step pushes the actual brawler actors and props away from plain rectangles toward a more readable cartoon sandbox look.

Implemented in runtime:
- player now has arms, shoes, face dots, body shine, and stronger outfit separation
- NPCs now have arms and face dots in addition to state colors/glow
- props gained extra detail: barrel highlight, bench shine, screen sweep, cone base, crate diagonal marking
- thrown/carried prop trails and arena gloss from the previous pass now sit on more recognizable objects

Created and registered repo-owned source art:
- `assets/source/chaos-street-arena/premium-chaos-v2.svg`
- manifest entry `chaos_street_premium_chaos_v2`

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; manifest, stage counts, and localization files remain consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.2`; only the known resource-at-exit warning remained.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-11 00:44:12 +03 +0300` for this entry.

### Files Changed
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `assets/source/chaos-street-arena/premium-chaos-v2.svg`
- `assets/manifest/visual_assets.json`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Sandbox/brawler games need recognizable props and characters before chaos feels satisfying.
- This step raises the on-screen object quality while preserving the safe internal-original asset rule.
- The new source sheet gives the brawler a concrete sprite-art direction for the next export pass.

### Risks and Assumptions
- This is not yet full ragdoll animation or destructible sprite debris.
- Android performance should be rechecked with gameplay capture because this is the most draw-call-heavy project.

### Next Step
- Add break-piece/debris visuals, hit-pose actor variants, and a stronger result-screen screenshot composition.

## [2026-05-11 10:10:49 +03 +0300] CC0 audio/texture import and sandbox screenshot-density pass

### What Was Done
The user made it clear that sound and visual impact need to be much stronger, and approved safe no-copyright internet assets only if they are clean. For `Chaos Street Arena`, this pass imports vetted CC0 Kenney support assets and pushes the sandbox screen toward denser, funnier, more readable chaos.

Implemented in runtime:
- UI/select/confirm/back SFX now use vetted Kenney CC0 `.ogg` files
- hit, throw, break, alarm, clear, and fail cues now use game-specific Kenney CC0 `.ogg` files
- `.ogg` loading uses `AudioStreamOggVorbis.load_from_file()` first so action SFX work reliably in fresh Godot clones
- arena floor now uses the Kenney CC0 platformer tilemap as low-opacity surface texture
- background gained crowd silhouettes, halftone energy, confetti, and stronger ambience
- arena floor gained speed-line texture so the brawler space feels more active
- map dressing gained holographic wall signs and sparkle details
- thrown/carried props gained sparkle highlights on top of existing trails
- player attack direction gained a sparkle burst to make punches/kicks read better in clips

Shared supporting work:
- imported Kenney CC0 UI/audio/interface/impact/digital/platformer packs into repo-controlled source and rendered folders
- registered all CC0 audio and visual files in manifests with source URLs and `cc0_1_0`
- updated `scripts/validate_repo.py` so unknown/unrecorded license states still fail validation
- added shared drawing primitives for halftone, sparkle, hologram panels, confetti, and speed lines
- documented the CC0 import policy and current visual baseline in the docs

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and localization files are consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/chaos-street-arena/godot --quit`
- Result summary: project loaded successfully in Godot `4.6.2`; only the known Godot resource-at-exit warning remained.
- `godot --headless --path games/chaos-street-arena/godot --import`
- Result summary: refreshed Godot import metadata for the new CC0 `.ogg` and `.png` assets.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-11 10:10:49 +03 +0300` for this entry.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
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
- `games/chaos-street-arena/LOG.md`

### Why This Step
- Sandbox/brawler games need impact, sound, crowd energy, and prop feedback before the comedy lands.
- The CC0 SFX immediately improves punch/throw/break/fail feel without using copyrighted songs, meme clips, or brand references.
- The new visual density makes the arena feel more like a chaotic scene rather than a flat test box.

### Risks and Assumptions
- This still is not a full destructible-ragdoll art pipeline.
- CC0 permission does not cover trademark/publicity risks in unrelated assets, so no recognizable meme faces, real brands, or competitor-like UI were imported.
- This is the draw-call heaviest game, so Android FPS profiling is especially important after this pass.

### Next Step
- Add debris shards, break-piece sprites, hit-pose actor variants, NPC panic animations, and a stronger result-screen composition.

## [2026-05-18 21:16:06 +03 +0300] Multi-source asset policy and typography upgrade

### What Was Done
The user clarified that the games should not depend on a single source and asked for richer detail. For `Chaos Street Arena`, this step strengthens runtime typography and documents a broader legal-safe asset pipeline for future brawler props, crowd sounds, break SFX, and source renders.

Implemented:
- created `docs/ASSET_SOURCE_MATRIX.md` with detailed source tiers, future candidate providers, and banned source categories
- imported Google Fonts Bungee and Fredoka into the shared Godot addon with `OFL.txt` license files
- imported OpenGameArt `UI Sounds` by HaelDB as a manifest-registered alternate CC0 UI sound bank, not yet wired into runtime
- wired title/display labels to Bungee and body/status/result labels to Fredoka via `_label_settings()`
- added `PremiumCanvas.load_runtime_font()` with fallback behavior
- registered fonts in the visual manifest with `ofl_1_1`
- updated validation so `internal_original`, `cc0_1_0`, and `ofl_1_1` are accepted, while unknown states are rejected

### Commands Run
- `godot --headless --path games/chaos-street-arena/godot --import`
- Result summary: Godot imported `Bungee-Regular.ttf` and `Fredoka-wdth-wght.ttf`; the editor also printed an Android daemon connection line, unrelated to script/import correctness.
- `python3 scripts/validate_repo.py`
- Result summary: passed; stage counts, manifests, and localization files remain consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/chaos-street-arena/godot --quit`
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
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The sandbox game will need the widest source mix: internal character identity, CC0 prop/reference sources, and CC0 Foley/crowd variations.
- Stronger typography improves pause/result/runtime notice screens immediately.
- The matrix gives future agents a clear path to use Quaternius, Freesound, and OpenGameArt without accidentally importing unsafe fan art, meme faces, or attribution-heavy assets.

### Next Step
- Select exact CC0 break/crowd/impact candidates and then build debris shards, break-piece sprites, and NPC panic animation variants.

## [2026-05-18 21:29:25 +03 +0300] Mega-detail production expansion and cinematic chaos atmosphere

### What Was Done
The user clarified that the four games must be grown aggressively and carefully, not treated as small prototypes. For `Chaos Street Arena`, this step adds denser arena atmosphere and locks a bigger sandbox/brawler production direction into repo documentation.

Implemented:
- added shared `PremiumCanvas` helpers for parallax silhouettes, sticker-bomb decals, marquee lights, and neon rain
- wired those helpers into the chaos scene so the arena has a deeper crowd/city layer, louder sticker-set dressing, neon motion, perimeter bulbs, and extra floor detail
- added sticker and marquee dressing inside `_draw_map_dressing()` so every map style has richer local texture before props/NPCs even move
- created `docs/MEGA_PRODUCTION_ROADMAP.md` with the large sandbox roadmap: freeplay, break states, 80+ props, 16 NPC archetypes, boss phases, map dressing, audio Foley budget, and 240+ mission expansion targets
- linked the mega roadmap from `README.md`
- updated `docs/VISUAL_POLISH_GUIDE.md` with the new cinematic helpers and no-flat-prototype baseline
- changed `scripts/validate_repo.py` so expected mission count comes from this game's `game_config.json` instead of hardcoded `120`

### Commands Run
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-18 21:29:25 +03 +0300`.
- `python3 scripts/validate_repo.py`
- Result summary: passed; configured stage counts, manifests, and localization files are consistent.
- `godot --version`
- Result summary: local installed Godot is `4.6.2.stable.official.71f334935`; repo target remains documented as `4.6.1`.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene started without script/resource load errors; only the known `1 resources still in use at exit` warning remained.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `scripts/validate_repo.py`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `README.md`
- `games/chaos-street-arena/LOG.md`

### Why This Step
- The sandbox brawler has the biggest visual/audio ambition; empty arena space kills the fantasy before the first prop breaks.
- The roadmap converts "make it huge" into concrete production systems: freeplay, prop states, NPC archetypes, bosses, map identity, and Foley depth.
- Config-driven stage validation is required before increasing mission counts safely.

### Risks and Assumptions
- This is a richer draw baseline, not a final destructible prop pipeline.
- Chaos is the draw-call heaviest project; Android FPS profiling and object pooling are especially important before scaling props/NPCs.
- Local Godot `4.6.2` passed headless loading, while the repo still documents `4.6.1` as the pinned production target.

### Next Step
- Build the sandbox production slice: freeplay spawn menu, prop break states with debris, NPC archetype expansion, boss warning VFX, and deeper CC0 Foley/crowd sourcing.

## [2026-05-18 21:34:06 +03 +0300] Machine-readable expansion blueprint

### What Was Done
Added `games/chaos-street-arena/godot/data/content_expansion.json` so the sandbox brawler's large-scale growth is tracked as structured data. The blueprint records v1.5/v2/v3 mission targets, breakable prop systems, NPC archetype work, freeplay sandbox mode, boss phase work, visual backlogs, audio/Foley needs, and legal safety rules.

Validation now checks that this blueprint exists, matches the current `primary_stage_count`, has increasing future target counts, and contains non-empty mechanic, visual, audio, production-slice, and legal-safety lists.

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; configured stage counts, manifests, localization files, and expansion blueprints are consistent.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`
- Result summary: captured timestamp `2026-05-18 21:34:06 +03 +0300`.

### Files Changed
- `games/chaos-street-arena/godot/data/content_expansion.json`
- `scripts/validate_repo.py`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `games/chaos-street-arena/LOG.md`

### Next Step
- Convert the blueprint into the first real sandbox content slice: freeplay menu, breakable prop state machine, debris visuals, and NPC archetype expansion.

## [2026-05-18 21:53:48 +03 +0300] Mega-content implementation phase 1: 360-mission chaos spine and per-game manifests

### What Was Done
Implemented the first concrete phase of the mega-growth plan for `Chaos Street Arena`.

Changes:
- regenerated the campaign from `120` to `360` missions: `18 maps x 20 missions`
- updated the stage generator so future rebuilds preserve the 360 target while staying runtime-safe with the currently implemented mission and hazard types
- added `mastery_goals` metadata to generated missions for later retention/deepening work
- replaced the old shared `godot/audio` symlink with a real per-game `godot/audio` folder
- copied only this game's runtime-needed audio into the per-game audio root
- added `godot/data/asset_manifest.json` for per-game runtime asset/audio provenance
- added `godot/data/content_catalog.json` with production targets: 120 breakable props, 24 NPC archetypes, 36 boss phase cards, and 72 audio variants
- updated localization text and map names through map 18 in English and Turkish
- updated mission-count runtime constants from 12 to 20 per map
- updated docs to describe the new 360-mission campaign spine

### Commands Run
- `python3 scripts/generate_stage_data.py`
- Result summary: regenerated `game_config.json` and `stages.json` with `360` chaos missions.
- `python3 scripts/bootstrap_mega_content.py`
- Result summary: created per-game manifests, content catalog, localization patches, real audio root, and runtime audio copies.
- `python3 scripts/validate_repo.py`
- Result summary: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.
- `HOME=/tmp/umuty-godot-home godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully with the new data/audio layout; only the known Godot exit warning remained.

### Files Changed
- `scripts/generate_stage_data.py`
- `scripts/bootstrap_mega_content.py`
- `scripts/validate_repo.py`
- `games/chaos-street-arena/godot/data/game_config.json`
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/godot/data/content_expansion.json`
- `games/chaos-street-arena/godot/data/content_catalog.json`
- `games/chaos-street-arena/godot/data/asset_manifest.json`
- `games/chaos-street-arena/godot/audio/`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/VISUAL_POLISH_GUIDE.md`
- `docs/REPO_SETUP.md`
- `docs/game-design/chaos-street-arena.md`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Risks and Assumptions
- The 360 missions intentionally use currently implemented mission and hazard primitives; the 24-NPC/120-prop target is now in the production catalog, not yet fully runtime-authored.
- Map rewards beyond the old ten entries use safe fallback behavior until unique costume/freeplay unlock production is implemented.
- This game will need the strictest mobile performance pass because the planned prop/NPC/debris volume is much larger than the current runtime.

### Next Step
- Build the chaos vertical production slice: freeplay spawn menu, breakable prop state machine, debris visuals, first 24 NPC archetype definitions, boss phase cards, and deeper Foley/crowd SFX variants.

## [2026-05-18 21:53:48 +03 +0300] Asset tooling checker added

### What Was Done
Added the shared free-tooling check needed before producing high-quality chaos prop/NPC atlases, 3D-to-2D CC0 prop renders, and Foley variants.

### Commands Run
- `python3 scripts/check_asset_tooling.py`
- Result summary: Godot is available; Blender, ImageMagick `magick`, `ffmpeg`, `sox`, and the Python asset packages are currently missing.

### Files Changed
- `scripts/check_asset_tooling.py`
- `docs/TOOLING_PIPELINE.md`
- `README.md`
- `games/chaos-street-arena/LOG.md`

### Next Step
- Install or provide the missing tooling before the next asset-production slice.

## [2026-05-18 22:05:27 +03] Production atlas v1 generated, imported, and wired into runtime

### What Was Done
Converted the first high-quality visual slice for `Chaos Street Arena` from a plan into repo-owned runtime content.

Changes:
- installed/verified the free local asset tooling needed for atlas, image, and audio production
- generated `chaos_street_production_atlas_v1.png` as an internal-original prop/NPC/boss/FX seed atlas
- improved the atlas generator so runtime cells no longer show debug text like group codes or numeric IDs; the sheet now uses in-world prop, NPC, boss, and impact icon silhouettes
- wrote the atlas provenance source JSON under `godot/data/atlas_sources`
- registered the atlas in the per-game `asset_manifest.json` with `license_status = internal_original`
- marked the chaos content catalog entries as `atlas_seeded`
- added `PremiumCanvas.draw_atlas_cell(...)` to the shared renderer so atlas cells can be reused safely
- loaded the chaos atlas in the game runtime
- overlaid atlas cells on breakable props and NPCs so the sandbox scene no longer depends only on primitive rectangles/capsules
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
- Result summary: generated the first internal-original production atlas for all four games, including this sandbox atlas.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --import --quit-after 2`
- Result summary: Godot imported `chaos_street_production_atlas_v1.png` successfully; an external adb daemon warning appeared but the command exited with code `0`.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully; only the known Godot exit resource warning remained.
- `python3 scripts/validate_repo.py`
- Result summary: passed after atlas generation/import/runtime wiring.

### Files Changed
- `scripts/generate_production_atlases.py`
- `scripts/check_asset_tooling.py`
- `docs/TOOLING_PIPELINE.md`
- `shared/godot/umuty_core/scripts/premium_canvas.gd`
- `games/chaos-street-arena/godot/assets/generated/chaos_street_production_atlas_v1.png`
- `games/chaos-street-arena/godot/assets/generated/chaos_street_production_atlas_v1.png.import`
- `games/chaos-street-arena/godot/data/atlas_sources/chaos_street_production_atlas_v1.json`
- `games/chaos-street-arena/godot/data/asset_manifest.json`
- `games/chaos-street-arena/godot/data/content_catalog.json`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos sandbox needs the biggest visual density jump because props, NPCs, impacts, and breakage are the core fantasy.
- This step makes the prop/NPC visual layer manifest-safe and runtime-visible while preserving the current combat/sandbox mechanics.
- The atlas group layout already reserves space for 120 props, 24 NPC archetypes, 36 boss cards, and 36 FX cells.

### Risks and Assumptions
- The current atlas overlay is still a seed art pass; final market-grade chaos visuals need prop-specific silhouettes, debris sprites, hit reactions, and Foley sync.
- No internet asset was imported in this step; everything generated here is internal original.
- Godot reports the same known exit resource warning as before; exit code is still `0`.

### Next Step
- Build the real breakable-prop state machine visuals: intact, cracked, shattered debris, pickup silhouette, throw trail, and impact FX variants.

## [2026-05-18 22:52:34 +03] Visual density pass + internal SFX variant system

### What Was Done
Deepened the first atlas slice so `Chaos Street Arena` feels more like a physical sandbox and less like static rectangles.

Changes:
- added a debris shard system with position, velocity, gravity, rotation, spin, lifetime, color, and atlas seed data
- added prop damage overlays with procedural crack lines based on remaining HP
- added heavy atlas/FX overlays for badly damaged props
- spawned debris bursts when props are damaged, props break, NPCs are hit, and NPCs are defeated
- tracked debris peak in smoke metrics so later performance checks can see particle volume pressure
- kept prop/NPC gameplay logic unchanged: HP, carry, throw, hit, combo, and mission completion behavior are preserved
- added `scripts/generate_sfx_variants.py` as a reusable internal-original SFX variant generator
- generated 18 new internal-original WAV files for `chaos_hit`, `chaos_throw`, `chaos_break`, `chaos_alarm`, `chaos_clear`, and `chaos_fail`
- added source/provenance JSON files under `godot/data/audio_sources`
- registered every generated WAV in `godot/data/asset_manifest.json`
- imported the new WAV files through Godot so `.wav.import` metadata exists
- updated the runtime audio loader so each cue can choose among three variants before falling back to the original cue

### Commands Run
- `python3 scripts/generate_sfx_variants.py`
- Result summary: generated 18 chaos SFX variant WAV files and updated the per-game manifest.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --import --quit-after 2`
- Result summary: Godot imported the 18 new chaos WAV files successfully; an external adb daemon warning appeared but the command exited with code `0`.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully; only the known Godot exit resource warning remained.
- `python3 scripts/validate_repo.py`
- Result summary: passed; manifests, localization, 360-stage data, expansion blueprints, and content catalogs remain consistent.

### Files Changed
- `scripts/generate_sfx_variants.py`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/asset_manifest.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_hit_variants.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_throw_variants.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_break_variants.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_alarm_variants.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_clear_variants.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_fail_variants.json`
- `games/chaos-street-arena/godot/audio/internal/variants/`
- `games/chaos-street-arena/LOG.md`

### Rationale
- A sandbox/fighting game needs visible consequence: props should look damaged before they disappear, and impacts should throw particles.
- Debris makes the game feel more physical while keeping the current lightweight 2D architecture.
- SFX variants are crucial for fights because hit/break/throw cues repeat rapidly.

### Risks and Assumptions
- The debris system has a cap of `120` shards to reduce mobile performance risk.
- The new variants are synthetic seed audio and still need device loudness testing.
- The attempted smoke-test CLI output file did not appear, so current verification is scene-open/import/validator based rather than a completed gameplay smoke artifact.

### Next Step
- Add freeplay spawn menu, prop-specific shattered sprites, and impact-type Foley mapping for wood, metal, screen, cone, and NPC hits.

## [2026-05-18 22:56:08 +03] First freeplay spawn controls added

### What Was Done
Started turning `Chaos Street Arena` from mission-only combat into a more sandbox-like toy box.

Changes:
- added two runtime spawn buttons to the touch/action UI: prop spawn and NPC spawn
- added responsive layout for the spawn buttons above the punch/kick/grab controls
- added English and Turkish localization keys for the new spawn buttons
- added spawn availability limits: max `18` active props and max `12` active NPCs
- added helper counters for active props and active NPCs
- added `_spawn_freeplay_prop()` to create a new breakable prop near the player
- added `_spawn_freeplay_npc()` to create a new NPC near the player
- spawned freeplay props with normal HP, `max_hp`, carry/throw state, velocity, atlas/debris compatibility, and manifest-safe visuals
- spawned freeplay NPCs with archetype, state, health, movement fields, panic seed, and boss flag compatibility
- triggered impact rings, debris bursts, flash, and SFX when spawning sandbox objects
- kept existing mission goals intact; this is additive sandbox control, not a replacement for campaign missions

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed after localization and runtime UI changes.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully; only the known Godot exit resource warning remained.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/LOG.md`

### Rationale
- The user's sandbox request specifically asked for props, NPCs, fighting, breakage, and chaotic comedy.
- Spawn buttons make the sandbox feel interactive even before a full freeplay menu and item catalog are implemented.
- Limits were added immediately so mobile performance does not explode from unlimited spawning.

### Risks and Assumptions
- Spawn controls are currently simple buttons, not a full radial menu or categorized spawn browser.
- Newly spawned NPCs and props participate in existing systems, but mission balancing has not yet been tuned around extra spawned entities.
- Next QA should include manual mobile/touch play because headless tests only verify scene startup and scripts.

### Next Step
- Replace the two simple spawn buttons with a proper freeplay spawn panel containing prop type, NPC type, clear arena, and chaos preset controls.

## [2026-05-19 12:37:07 +03] Freeplay spawn panel completed

### What Was Done
Turned the first simple sandbox spawn buttons into a proper in-game freeplay control panel.

Changes:
- added a dedicated `FREE` / `SERBEST` panel button near the runtime header
- added a styled freeplay panel with title, live hint text, prop selector, NPC selector, spawn buttons, clear button, and chaos preset button
- added responsive panel layout so the sandbox controls sit above the arena/action area without covering the core fight buttons
- populated the prop selector from the safe internal prop list: crate, barrel, bench, screen, cone
- populated the NPC selector from the safe internal archetype list: panicker, runner, hype, guard
- localized all new freeplay panel labels, hints, and runtime notices in English and Turkish
- added selected-type spawn support to `_spawn_freeplay_prop()` and `_spawn_freeplay_npc()`
- marked sandbox-spawned props and NPCs with `freeplay_spawned` so they can be managed separately from mission-authored objects
- added `Clear Extras`, which removes only active freeplay-spawned props/NPCs and keeps the stage's original mission objects intact
- added `Chaos Preset`, which drops a small curated bundle of props and NPCs into the arena when there is enough capacity
- added live panel counts for active props, active NPCs, and active sandbox extras
- added button disabled states for capacity limits and missing freeplay extras
- reset the freeplay panel safely when entering menu, starting a stage, or pausing
- kept the existing quick spawn buttons as fast-access controls while the fuller panel gives more deliberate sandbox control

### Commands Run
- `python3 -m json.tool games/chaos-street-arena/godot/data/localization.json >/tmp/chaos_locale_check.json && echo locale-json-ok`
- Result summary: localization JSON parsed successfully.
- `python3 scripts/validate_repo.py`
- Result summary: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs remain consistent.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully; only the known Godot exit resource warning remained.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/LOG.md`

### Rationale
- The fourth project needs to feel like a real sandbox, not only a mission brawler.
- Type selectors make the toy-box fantasy clearer: the player can deliberately choose what kind of absurd chaos to add.
- Clearing only sandbox extras protects mission balance while still letting the player experiment freely.
- Presets create instant comedy/action spikes without requiring the player to tap nine separate controls.

### Risks and Assumptions
- Headless Godot verifies script startup, but a manual touch test is still needed to judge panel comfort on a real phone screen.
- The panel currently uses existing prop/NPC types; later content packs should add more strange, original archetypes and prop families.
- Capacity limits are intentionally conservative for mobile performance.

### Next Step
- Add material-specific break/Foley mapping and prop-specific shattered sprite treatment so crate, barrel, bench, screen, and cone destruction feels visibly and audibly distinct.

## [2026-05-19 12:41:06 +03] Material-specific prop break feedback added

### What Was Done
Improved breakable props so the sandbox no longer treats every destroyed object as the same generic burst.

Changes:
- extended debris shards with `material` and `secondary_color` fields
- added material classes for internal prop kinds:
  - crate and bench use `wood`
  - barrel uses `metal`
  - screen uses `glass`
  - cone uses `rubber`
- changed debris geometry per material:
  - wood draws longer splinter-like shards
  - metal draws heavier plate-like fragments with highlight dents
  - glass draws sharper triangular shards with bright glints
  - rubber draws softer squashed fragments with stripe detail
- added material-specific debris counts so glass throws more fragments, metal feels heavier, and rubber stays lighter
- added material-specific ring colors for prop destruction feedback
- added material-specific screen shake weights so barrel/metal hits feel heavier than cones
- added material-aware break SFX routing:
  - glass uses alarm/select style accents
  - metal leans into alarm/break impact
  - rubber uses lighter UI-style impact
  - wood keeps the heavier break family
- replaced generic prop debris in freeplay spawn, clear-extra cleanup, thrown prop collision, and normal prop damage with the new material-aware burst helper
- expanded damaged prop overlays:
  - screens get glitch scanlines
  - barrels get dent arcs
  - crates/benches get vertical splinter lines
  - cones get a squashed rubber stress arc

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs remain consistent.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully; only the known Godot exit resource warning remained.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Breakable sandbox games feel much better when object classes have different visual and audio identities.
- The user specifically asked for funny, chaotic fighting with breakable objects and strong presentation, so prop feedback needs to carry a lot of the fun.
- This keeps all assets internal-original and procedural while making the result less placeholder-like.

### Risks and Assumptions
- SFX is still routed through existing internal/CC0-safe cue families; a future pass should generate dedicated material WAV variants for wood, metal, glass, and rubber.
- Headless testing cannot judge the subjective feel of the particles; this needs a live play pass in the Godot editor or mobile build.
- Debris is still capped globally at `120` shards for mobile performance.

### Next Step
- Generate dedicated material Foley variants and add prop-family expansion packs so Chaos can have many more weird sandbox toys without losing provenance safety.

## [2026-05-19 12:42:59 +03] Dedicated material Foley variants generated and wired

### What Was Done
Added internal-original material Foley so prop break sounds are no longer only remapped generic cues.

Changes:
- expanded `scripts/generate_sfx_variants.py` with deterministic synthesis profiles:
  - `wood`
  - `metal`
  - `glass`
  - `rubber`
- added four new Chaos cue families:
  - `chaos_wood_break`
  - `chaos_metal_break`
  - `chaos_glass_break`
  - `chaos_rubber_break`
- generated three WAV variants for each new material cue, for `12` new material Foley WAV files total
- wrote source/provenance JSON files for each new cue family under `games/chaos-street-arena/godot/data/audio_sources/`
- updated the per-game audio manifest through the generator so each material Foley file is recorded as `internal_original`
- imported the new WAV files through Godot so `.wav.import` metadata exists
- updated Chaos runtime audio registration so all four material Foley cue families can load their variants
- updated prop break routing so destroyed glass/metal/rubber/wood props play their dedicated material cue family

### Commands Run
- `python3 scripts/generate_sfx_variants.py`
- Result summary: regenerated all game SFX variants and generated `30` Chaos WAV files, including `12` dedicated material Foley files.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --import --quit-after 2`
- Result summary: Godot imported the new material WAV files and created import metadata; the external adb daemon warning appeared again but the command exited with code `0`.
- `python3 scripts/validate_repo.py`
- Result summary: passed; manifests, localization, 360-stage data, expansion blueprints, and content catalogs remain consistent.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully; only the known Godot exit resource warning remained.

### Files Changed
- `scripts/generate_sfx_variants.py`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/asset_manifest.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_wood_break_variants.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_metal_break_variants.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_glass_break_variants.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_rubber_break_variants.json`
- `games/chaos-street-arena/godot/audio/internal/variants/chaos_wood_break/`
- `games/chaos-street-arena/godot/audio/internal/variants/chaos_metal_break/`
- `games/chaos-street-arena/godot/audio/internal/variants/chaos_glass_break/`
- `games/chaos-street-arena/godot/audio/internal/variants/chaos_rubber_break/`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Sound is a major part of perceived quality; distinct material Foley makes breakable props feel less cheap and more physical.
- The files are generated in-repo, deterministic, and marked `internal_original`, so the legal/provenance policy remains clean.
- Three variants per material reduce repetition during rapid sandbox chaos.

### Risks and Assumptions
- These are synthetic seed sounds, not mastered commercial Foley; final mobile QA should include loudness, clipping, and speaker fatigue checks.
- The generator now updates all game SFX variant metadata, so diffs may include regenerated source JSON for the other three games as well.
- More material families should be added as new sandbox props arrive.

### Next Step
- Add a Chaos prop expansion pack with more original toy-box props and connect them to the existing material/debris/Foley system.

## [2026-05-19 12:45:19 +03] Chaos prop expansion pack v1 added

### What Was Done
Expanded the sandbox toy-box prop set so Chaos has more variety in both campaign generation and freeplay spawning.

Changes:
- expanded `PROP_TYPES` from `5` prop kinds to `13` prop kinds
- kept the original props:
  - crate
  - barrel
  - bench
  - screen
  - cone
- added new original runtime-drawn props:
  - trashcan
  - vending machine
  - speaker box
  - street sign
  - shopping cart
  - street lamp
  - chaos plant
  - foam cube
- added unique draw treatments for each new prop so they do not appear as plain rectangles
- added custom prop sizes through `_prop_rect()`
- added `_prop_max_hp()` so heavy props like vending/cart can take more damage while softer props like plant/foam cube break faster
- connected new props to existing material classes:
  - trashcan, vending, speaker box, street sign, and cart use metal Foley/debris
  - lamp uses glass Foley/debris
  - foam cube uses rubber Foley/debris
  - plant uses wood/leaf-like debris treatment
- updated the freeplay chaos preset to use the new toy-box props
- added English and Turkish localization keys for all new prop names
- because campaign props are generated from `PROP_TYPES`, the new set also increases visual variety across the 360-stage campaign

### Commands Run
- `python3 -m json.tool games/chaos-street-arena/godot/data/localization.json >/tmp/chaos_locale_check.json && python3 scripts/validate_repo.py`
- Result summary: localization JSON parsed successfully and validator passed.
- `env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn --quit-after 3`
- Result summary: main scene opened successfully; only the known Godot exit resource warning remained.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/LOG.md`

### Rationale
- A sandbox game needs a broad object vocabulary; five props were too thin for long-term comedy and replay.
- The new props reuse the material/debris/Foley architecture instead of adding isolated one-off logic.
- The freeplay panel automatically benefits because it is populated from `PROP_TYPES`.

### Risks and Assumptions
- These are still runtime vector/procedural props, not hand-painted sprite assets; later art passes can replace or augment them with atlas sprites.
- Campaign balance may shift slightly because generated props now include more HP variety.
- Manual playtesting should confirm larger props do not feel awkward to grab/throw on small screens.

### Next Step
- Add a freeplay/manual QA smoke path that opens the panel, spawns prop types, uses the preset, clears extras, and writes a JSON report.

## [2026-05-19 12:47:17 +03] Freeplay smoke test coverage added and passed

### What Was Done
Extended the Chaos automated smoke suite so the new sandbox controls are not just manually assumed to work.

Changes:
- added a new smoke step named `freeplay_spawn_panel`
- the new step starts stage `1`, waits past the intro, opens the freeplay panel, and verifies it becomes visible
- the smoke step selects `vending` as the prop and `runner` as the NPC through the same selector helpers used by the UI
- the smoke step triggers direct prop/NPC spawn and verifies at least two freeplay extras exist
- the smoke step triggers the chaos preset and records the peak number of freeplay extras
- the smoke step verifies active prop/NPC counts increased after spawn actions
- the smoke step triggers `Clear Extras` and verifies freeplay extras return to zero
- fixed the existing pause/restart smoke assertion so a valid clear with `No Medal` is accepted if the mission clear is saved; this matters because smoke force-clears may not always reach medal thresholds
- ran the full Chaos smoke suite successfully with `6` passed steps and `0` failures

### Commands Run
- `python3 scripts/validate_repo.py`
- Result summary: passed before smoke execution.
- `rm -f /tmp/chaos_freeplay_smoke.json && env HOME=/tmp/umuty-godot-chaos godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --smoke-test --smoke-output=/tmp/chaos_freeplay_smoke.json --smoke-label=freeplay_panel`
- Result summary: exited with code `0`; smoke report contained `6` passed steps and `0` failures.
- `cat /tmp/chaos_freeplay_smoke.json`
- Result summary: confirmed `freeplay_spawn_panel`, `pause_restart_persistence`, `escape_notice_clear`, `boss_focus_clear`, `low_hp_fail`, and `stress_stage_120` all passed.
- `python3 scripts/validate_repo.py`
- Result summary: passed again after smoke-test code changes.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/LOG.md`

### Smoke Report Highlights
- `freeplay_spawn_panel`: passed
- `direct_spawn_extras`: `2`
- `peak_extras`: `13`
- `npcs_peak`: `9`
- `props_peak`: `13`
- `failures`: `[]`

### Rationale
- The project is growing quickly, so new systems need automated checks before more layers are added.
- Freeplay is central to the fourth game's identity, so it should be covered by smoke tests early.
- Accepting a saved clear without requiring a medal makes the smoke test measure flow correctness instead of score tuning.

### Risks and Assumptions
- This is still headless gameplay automation; it verifies logic, not touch ergonomics or final visual feel.
- The smoke report currently lives in `/tmp/chaos_freeplay_smoke.json`; later CI should write reports under a tracked or ignored QA output folder.
- `impact_peak` remained `0` in the report, so visual impact ring telemetry may need separate instrumentation.

### Next Step
- Move the same level of smoke coverage to the other three games and add per-game visual feature checks before Android/iOS export QA.
## [2026-05-19 12:48:50 +03] Cross-game Godot scene smoke runner added

### What Was Done
Added and ran a shared QA runner that opens all four Umuty Godot projects headlessly.

Changes:
- added `scripts/run_godot_scene_smoke.py`
- the runner launches each game with `godot --headless --path <project> --scene res://scenes/main.tscn --quit-after 3`
- each game gets its own temporary `HOME` path under `/tmp` so editor/import state does not collide
- the runner writes a JSON report with status, return code, duration, known Godot exit warning flag, and output tail
- verified `Chaos Street Arena` main scene opens cleanly with return code `0`
- verified the full four-game matrix passed with `4` passed and `0` failed

### Commands Run
- `chmod +x scripts/run_godot_scene_smoke.py && python3 scripts/run_godot_scene_smoke.py --output /tmp/umuty_godot_scene_smoke.json --timeout 30`
- Result summary: `meme-dash-arena`, `merge-shitpost-market`, `parkur-fail-simulator`, and `chaos-street-arena` all passed.
- `python3 scripts/validate_repo.py`
- Result summary: passed; manifests, localization, 360-stage data, expansion blueprints, and content catalogs remain consistent.

### Files Changed
- `scripts/run_godot_scene_smoke.py`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Before adding deeper per-game smoke tests, every project needs a fast shared "does the main scene still open?" gate.
- This catches broken scripts, missing autoloads, missing scenes, and many asset import issues early.
- The runner gives us one repeatable command for the whole monorepo.

### Risks and Assumptions
- This is a scene-open smoke, not a full gameplay completion test.
- The known Godot exit resource warning remains non-fatal because every scene returned code `0`.
- Chaos also has deeper gameplay smoke coverage now, but the other three games still need equivalent gameplay-level checks.

### Next Step
- Add gameplay-level smoke coverage to Meme, Merge, and Parkour, then fold the Chaos gameplay smoke command into a unified QA runner.
## [2026-05-19 12:54:33 +03] Unified four-game gameplay smoke runner added

### What Was Done
Added a shared gameplay smoke runner that executes all four Umuty games' gameplay smoke modes from one command.

Changes:
- added `scripts/run_gameplay_smoke.py`
- the runner starts each Godot project with `--smoke-test`, writes a per-game smoke report, and combines results into one summary JSON
- included `Chaos Street Arena` in the unified gameplay smoke suite using its existing deeper smoke coverage
- verified Chaos gameplay smoke passed with `6` steps and `0` failures
- verified the full four-game gameplay smoke suite passed with `4` games, `14` total gameplay steps, and `0` failures

### Commands Run
- `chmod +x scripts/run_gameplay_smoke.py && rm -rf /tmp/umuty_gameplay_smoke && python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke/summary.json --timeout 60 --label=all_games_gameplay`
- Result summary: all four games passed; Meme `2` steps, Merge `3` steps, Parkour `3` steps, Chaos `6` steps.
- `python3 scripts/validate_repo.py`
- Result summary: passed; manifests, localization, 360-stage data, expansion blueprints, and content catalogs remain consistent.

### Files Changed
- `scripts/run_gameplay_smoke.py`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos already had deeper gameplay smoke, but it needed to be part of one monorepo-level QA command.
- The shared runner lets future agents validate all games before and after large visual/content changes.

### Risks and Assumptions
- The runner stores reports under `/tmp` by default; future CI can point `--output` to a structured QA artifact directory.
- The known Godot exit resource warning remains non-fatal as long as return codes and smoke reports are clean.

### Next Step
- Add CI-ready report storage and expand all game smoke suites from force-complete checks into more realistic input simulation.
## [2026-05-19 12:57:46 +03] Expanded all-game gameplay smoke suite passed

### What Was Done
Reran the unified gameplay smoke suite after Meme, Merge, and Parkour received expanded game-specific sample coverage.

Changes:
- confirmed Chaos remains green inside the larger gameplay QA suite
- confirmed the full monorepo gameplay smoke runner now covers `17` gameplay smoke steps across four games
- confirmed `Chaos Street Arena` still contributes `6` gameplay smoke steps with `0` failures

### Commands Run
- `rm -rf /tmp/umuty_gameplay_smoke_expanded && python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_expanded/summary.json --timeout 60 --label=expanded_gameplay`
- Result summary: all four games passed; Meme `3` steps, Merge `4` steps, Parkour `4` steps, Chaos `6` steps, total `17` gameplay smoke steps.
- `python3 scripts/validate_repo.py`
- Result summary: passed.

### Files Changed
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos is currently the deepest gameplay smoke suite, so it should stay stable while other games catch up.
- The all-game runner is now strong enough to catch generated content contract problems, as shown by the Merge locked-slot fix.

### Risks and Assumptions
- Chaos smoke is still headless and logic-oriented; visual/touch feel needs simulator and device testing.

### Next Step
- Add a unified QA document that lists validator, scene smoke, gameplay smoke, and future Android/iOS commands.
## [2026-05-19 13:05:39 +03] Full local QA gate added

### What Was Done
Added the full local QA gate and verified Chaos still passes inside the expanded all-game suite.

Changes:
- added `scripts/run_all_qa.py`
- the runner executes:
  - repo validator
  - local asset tooling check
  - four-game scene smoke
  - four-game gameplay smoke
- verified Chaos gameplay smoke still reports `6` steps
- verified total gameplay smoke coverage is now `20` steps across all four games
- updated `docs/QA_TESTING.md` with the preferred one-command QA flow

### Commands Run
- `chmod +x scripts/run_all_qa.py && rm -rf /tmp/umuty_full_qa && python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa --label=mechanics_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.

### Files Changed
- `scripts/run_all_qa.py`
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos is currently the deepest game, so every cross-game QA expansion must prove Chaos stayed stable.
- A single QA command makes the project easier for future agents and for CI setup.

### Risks and Assumptions
- Appium/mobile device testing is still separate and should be added after export presets are stable.

### Next Step
- Fold Android/iOS export and Appium smoke into a later mobile QA runner.
## [2026-05-19 13:12:41 +03] Cross-game mobile input QA rerun

### What Was Done
Reran Chaos Street Arena inside the expanded all-game gameplay smoke suite after adding new touch controls to Meme Dash Arena and Parkour Fail Simulator.

Changes:
- no Chaos runtime code was changed in this step
- confirmed Chaos still reports `6` gameplay smoke steps
- confirmed existing freeplay touch/simulator panel coverage still passes
- confirmed spawn, preset, clear, pause, restart, save, escape, boss, fail, and stress flows remained stable
- updated the central QA document to reflect the new cross-game total of `22` gameplay smoke steps

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_touch/summary.json --timeout 60 --label=touch_controls`
- Result summary: all four games passed; Meme `5` steps, Merge `5` steps, Parkour `6` steps, Chaos `6` steps, total `22` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos is the largest current sandbox slice, so it must be checked whenever project-wide QA coverage changes.
- This keeps the handoff trail clear: Chaos was not edited here, but it was verified against the expanded runner.

### Risks and Assumptions
- This step did not expand Chaos impact telemetry or NPC/prop collision stress.
- Device-level Appium taps and FPS/RAM checks are still future mobile QA work.

### Next Step
- Add impact-ring telemetry and deeper NPC/prop collision stress coverage.

## [2026-06-04 16:11:23 +03] AAAAA production handoff contract added

### What Was Done
Created a Turkish AI handoff and production contract for the full Umuty four-game line before the current chat is closed.

Changes:
- documented the user's non-negotiable quality direction: AAA/AAAAA-level aspiration, no cheap placeholder thinking, no "temporary good enough" mindset, no deferred polish for touched sections
- recorded the active single-source workspace as `/Volumes/ZA/Umuty`
- summarized completed work across brand, repo, shared core, localization, 360-stage data, manifests, QA tooling, mobile setup, and external disk relocation
- captured the required future workflow for agents: read the handoff first, validate before claiming stability, log every meaningful mutation, keep Turkish/English localization, and preserve legal provenance
- added game-specific growth targets for Meme Dash Arena, Merge Meme Market, Parkour Fail Simulator, and Chaos Street Arena
- reinforced that Chaos Street Arena must grow toward production-grade sandbox chaos, breakable props, NPC archetypes, boss phases, spawn menu polish, Foley, debris, and polished missions rather than prototype-level closure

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
- Chaos Street Arena shares the global Umuty quality standard, so the repo-level handoff must be visible in its game log too.

### Risks and Assumptions
- This step adds documentation and does not change Chaos runtime behavior.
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
- `games/chaos-street-arena/LOG.md`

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
- `games/chaos-street-arena/LOG.md`

### Rationale
- The old internal duplicate was no longer the trusted source after the external workspace passed validation and byte-level project checks.
- Removing the duplicate avoids future confusion about which workspace is active.

### Risks and Assumptions
- This is intentionally destructive for the old duplicate path.
- Future work must use `/Volumes/ZA/Umuty`.

### Next Step
- Delete `/Users/macbook/Documents/New project` and verify it no longer exists.
## [2026-05-20 01:27:06 +03] Impact telemetry and thrown-prop hit smoke added

### What Was Done
Expanded Chaos Street Arena gameplay smoke with direct sandbox feedback telemetry.

Changes:
- added `impact_break_telemetry` smoke step
- smoke finds an active prop and breaks it through `_damage_prop()`
- verifies the prop becomes inactive
- verifies `destroyed_props` increases
- verifies `chaos_score` increases
- verifies at least one impact ring is created
- verifies debris shards are created
- verifies combo progress increases
- added `thrown_prop_hit` smoke step
- smoke spawns a deterministic freeplay prop and NPC
- positions the prop as held by the player
- positions the NPC in the throw path
- calls `_throw_held_prop()`
- advances thrown-prop physics through `_update_props(0.12)`
- verifies the thrown prop deactivates after collision
- verifies the NPC takes damage
- verifies the hit creates score, impact, and debris feedback
- expanded final smoke metrics with `debris_peak`, `destroyed_peak`, `defeated_peak`, and `combo_peak`
- Chaos gameplay smoke now reports `8` steps
- all-game gameplay smoke now reports `28` total steps

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_chaos_impact/summary.json --timeout 60 --label=chaos_impact_telemetry`
- Result summary: all four games passed; Meme `6` steps, Merge `6` steps, Parkour `8` steps, Chaos `8` steps, total `28` gameplay smoke steps.
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_chaos_metrics/summary.json --timeout 60 --label=chaos_metrics_peaks`
- Result summary: all four games passed; Chaos metrics included impact/debris/destruction/defeat/combo peaks.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_chaos_impact --label=chaos_impact_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.

### Files Changed
- `games/chaos-street-arena/godot/scripts/main.gd`
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos is supposed to feel like a comedy sandbox, so impact feedback and thrown-object collisions are core gameplay, not decoration.
- The new smoke checks prove that breaking and throwing produce gameplay score plus visual feedback objects.
- Peak metrics make future regressions easier to spot even after later stages reset local counters.

### Risks and Assumptions
- The thrown-prop smoke uses deterministic positioning to keep the test stable.
- It does not yet run a long freeform brawl path with multiple NPCs and props moving simultaneously.

### Next Step
- Add longer NPC/prop collision stress coverage and mission-type-specific sandbox traversal.
## [2026-05-20 01:41:33 +03] Cross-game Merge solver QA rerun

### What Was Done
Reran Chaos Street Arena inside the expanded all-game QA suite after Merge Meme Market gained pair-plan mission solver smoke.

Changes:
- no Chaos runtime code was changed in this step
- confirmed Chaos still reports `8` gameplay smoke steps
- confirmed freeplay, impact telemetry, thrown-prop hit, pause/restart, escape, boss, fail, and stress coverage still passes
- confirmed the all-game gameplay total increased to `32` steps without breaking Chaos
- updated the central QA document with the latest clean full-QA run

### Commands Run
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_merge_solver --label=merge_solver_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.
- Gameplay summary: Meme `7` steps, Merge `7` steps, Parkour `10` steps, Chaos `8` steps, total `32` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos was intentionally checked as part of the full four-game QA gate even though this implementation focused on Merge.

### Risks and Assumptions
- Chaos still needs longer NPC/prop collision stress coverage and mission-type-specific sandbox traversal.

### Next Step
- Add longer NPC/prop collision stress coverage and mission-type-specific sandbox traversal.
## [2026-05-20 01:37:42 +03] Cross-game Parkour obstacle-motion QA rerun

### What Was Done
Reran Chaos Street Arena inside the expanded all-game QA suite after Parkour Fail Simulator gained timed-drop, bounce, and fake-finish process-motion smoke.

Changes:
- no Chaos runtime code was changed in this step
- confirmed Chaos still reports `8` gameplay smoke steps
- confirmed freeplay, impact telemetry, thrown-prop hit, pause/restart, escape, boss, fail, and stress coverage still passes
- confirmed the all-game gameplay total increased to `31` steps without breaking Chaos
- updated the central QA document with the latest clean full-QA run

### Commands Run
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_parkour_obstacle_motion --label=parkour_obstacle_motion_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.
- Gameplay summary: Meme `7` steps, Merge `6` steps, Parkour `10` steps, Chaos `8` steps, total `31` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos was intentionally checked as part of the full four-game QA gate even though this implementation focused on Parkour.

### Risks and Assumptions
- Chaos still needs longer NPC/prop collision stress coverage and mission-type-specific sandbox traversal.

### Next Step
- Add longer NPC/prop collision stress coverage and mission-type-specific sandbox traversal.
## [2026-05-20 01:34:05 +03] Cross-game Meme delta-route QA rerun

### What Was Done
Reran Chaos Street Arena inside the expanded all-game QA suite after Meme Dash Arena gained delta-based route motion smoke.

Changes:
- no Chaos runtime code was changed in this step
- confirmed Chaos still reports `8` gameplay smoke steps
- confirmed freeplay, impact telemetry, thrown-prop hit, pause/restart, escape, boss, fail, and stress coverage still passes
- confirmed the all-game gameplay total increased to `30` steps without breaking Chaos
- updated the central QA document with the latest clean full-QA run

### Commands Run
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_meme_delta --label=meme_delta_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.
- Gameplay summary: Meme `7` steps, Merge `6` steps, Parkour `9` steps, Chaos `8` steps, total `30` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos was intentionally checked as part of the full four-game QA gate even though this implementation focused on Meme.

### Risks and Assumptions
- Chaos still needs longer NPC/prop collision stress coverage and mission-type-specific sandbox traversal.

### Next Step
- Add longer NPC/prop collision stress coverage and mission-type-specific sandbox traversal.
## [2026-05-20 01:30:50 +03] Cross-game Parkour gap-jump QA rerun

### What Was Done
Reran Chaos Street Arena inside the expanded all-game QA suite after Parkour Fail Simulator gained real gap-jump motion smoke.

Changes:
- no Chaos runtime code was changed in this step
- confirmed Chaos still reports `8` gameplay smoke steps
- confirmed freeplay, impact telemetry, thrown-prop hit, pause/restart, escape, boss, fail, and stress coverage still passes
- confirmed the all-game gameplay total increased to `29` steps without breaking Chaos
- updated the central QA document with the latest clean full-QA run

### Commands Run
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_parkour_gap --label=parkour_gap_full_qa`
- Result summary: validator, asset tooling, scene smoke, and gameplay smoke all passed.
- Gameplay summary: Meme `6` steps, Merge `6` steps, Parkour `9` steps, Chaos `8` steps, total `29` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos was intentionally checked as part of the full four-game QA gate even though this implementation focused on Parkour.

### Risks and Assumptions
- Chaos still needs longer NPC/prop collision stress coverage and mission-type-specific sandbox traversal.

### Next Step
- Add longer NPC/prop collision stress coverage and mission-type-specific sandbox traversal.
## [2026-05-19 13:21:22 +03] Cross-game Merge natural action smoke rerun

### What Was Done
Reran Chaos Street Arena inside the expanded all-game gameplay smoke suite after Merge natural board-action smoke was added.

Changes:
- no Chaos runtime code was changed in this step
- confirmed Chaos still reports `6` gameplay smoke steps
- confirmed existing sandbox/freeplay coverage still passes
- confirmed the all-game gameplay total increased to `26` steps without breaking Chaos
- updated the central QA document with the latest clean coverage count

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_merge_natural/summary.json --timeout 60 --label=merge_natural_actions`
- Result summary: all four games passed; Meme `6` steps, Merge `6` steps, Parkour `8` steps, Chaos `6` steps, total `26` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos was intentionally checked as part of the all-game suite even though this change focused on Merge.

### Risks and Assumptions
- Chaos still needs deeper NPC/prop telemetry and longer sandbox stress passes.

### Next Step
- Add impact-ring telemetry and deeper NPC/prop collision stress coverage.
## [2026-05-19 13:18:23 +03] Cross-game route sequence smoke rerun

### What Was Done
Reran Chaos Street Arena inside the expanded all-game gameplay smoke suite after Meme route-sequence traversal and Parkour fake-finish knockback smoke were added.

Changes:
- no Chaos runtime code was changed in this step
- confirmed Chaos still reports `6` gameplay smoke steps
- confirmed existing sandbox/freeplay coverage still passes
- confirmed the all-game gameplay total increased to `25` steps without breaking Chaos
- updated the central QA document with the latest clean coverage count

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_route_sequence/summary.json --timeout 60 --label=route_sequence`
- Result summary: all four games passed; Meme `6` steps, Merge `5` steps, Parkour `8` steps, Chaos `6` steps, total `25` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos was intentionally verified in the all-game suite even though no Chaos runtime code changed.

### Risks and Assumptions
- Chaos still needs deeper NPC/prop telemetry and longer sandbox stress passes.

### Next Step
- Add impact-ring telemetry and deeper NPC/prop collision stress coverage.
## [2026-05-19 13:15:43 +03] Cross-game motion smoke rerun

### What Was Done
Reran Chaos Street Arena inside the expanded all-game gameplay smoke suite after Meme route-object smoke and Parkour motion/retry smoke were deepened.

Changes:
- no Chaos runtime code was changed in this step
- confirmed Chaos still reports `6` gameplay smoke steps
- confirmed freeplay panel, spawn, preset, clear, pause, restart, save, escape, boss, fail, and stress flows still pass
- confirmed the all-game gameplay total increased to `24` steps without breaking Chaos
- updated the central QA document to reflect the new motion smoke coverage

### Commands Run
- `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke_motion/summary.json --timeout 60 --label=motion_controls`
- Result summary: all four games passed; Meme `5` steps, Merge `5` steps, Parkour `8` steps, Chaos `6` steps, total `24` gameplay smoke steps.

### Files Changed
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Rationale
- Chaos is currently the broadest sandbox slice, so it should remain part of every all-game verification checkpoint.
- This records that Chaos was intentionally checked even though this step focused on Meme and Parkour.

### Risks and Assumptions
- Chaos still needs deeper NPC/prop impact telemetry and longer sandbox stress passes.

### Next Step
- Add impact-ring telemetry and deeper NPC/prop collision stress coverage.
## [2026-06-04 17:18:36 +03] Real production sprint: saved freeplay presets and store tutorial briefing pass

### Summary
- Added persistent `saved_freeplay_presets` support so Chaos Preset sandbox spawns now save their map, mission type, prop/NPC plan, and spawn count.
- Surfaced saved preset count in menu/freeplay text and added a latest blueprint summary to mission select.
- Added arena blueprint cards for recent saved presets so sandbox creativity is visible in the playfield.
- Added store screenshot role and tutorial tip metadata to every mission and surfaced those fields in the mission briefing line.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `games/chaos-street-arena/godot/data/stages.json`
- `scripts/enrich_store_tutorial_metadata.py`
## [2026-06-04 18:57:19 +03] Real production sprint: director milestones and slate onboarding pass

### Summary
- Added persistent `director_milestones` for first clear, sandbox blueprint, prop direction, combo editing, crowd control, gold scene, and boss scene progression.
- Wired director milestone count, latest milestone, and next goal into mission select/freeplay progression with bilingual EN/TR copy.
- Added an arena director slate layer so sandbox and combat mastery becomes visible inside the playfield.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
## [2026-06-04 19:05:03 +03] Real production sprint: director next-action notes and result-card polish pass

### Summary
- Added persistent `director_notes` to record next useful actions after mission wins, fails, and freeplay preset use, including sandbox blueprint reuse, prop weapons, combo chains, score replay, escape timing, crowd spacing, and boss pressure control.
- Wired director notes into mission clear/fail/map reward text and result-card hints with bilingual EN/TR copy.
- Added visible director note cards to the arena surface so post-run guidance remains visible in the playfield.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
## [2026-06-04 19:12:48 +03] Real production sprint: metadata-backed store showcase shot deck

### Summary
- Added mission-side store showcase metadata for all 360 Chaos Street Arena missions, including showcase slot, priority, bilingual title/subtitle, and mission badge fields.
- Wired showcase metadata into mission briefing and a visible arena showcase marker so store-shot composition is represented in-game.
- Regenerated store screenshot candidates through the mission metadata deck, increasing output to five screenshots per locale/target.

### Files touched
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `scripts/enrich_store_showcase_metadata.py`
- `scripts/generate_store_screenshots.py`
- `store/chaos-street-arena/screenshots/screenshot_manifest.json`
## [2026-06-04 19:24:48 +03] Real production sprint: director impact cinematic pulse pass

### Summary
- Added persistent director pulse state so Chaos Street Arena can amplify combat, freeplay, and result moments with a shared cinematic layer.
- Added an arena pulse draw layer with radial glow, comic burst, expanding rings, slash rays, and production-atlas cards.
- Wired impact rings, freeplay preset saves, mission clears, and mission fails into the pulse system, with extra shake on clear/fail moments.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
## [2026-06-04 19:33:49 +03] Real production sprint: director touch tactile feedback pass

### Summary
- Added director pulse scaling to punch, kick, grab, spawn, and freeplay buttons so touch controls now react to impacts and freeplay presets.
- Added pivot setup for action buttons before scale changes to keep the tactile feedback centered and readable.
- Wired impact, freeplay, clear, and fail pulse kinds into contextual touch scaling without adding new copyrighted assets.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
## [2026-06-04 19:40:14 +03] Real production sprint: director story arc content pass

### Summary
- Added expanded bilingual story arc metadata to all 360 Chaos Street Arena missions: chapter, stakes, rival, mood, card title, and deterministic card seed.
- Wired story arc, stakes, rival, and mood fields into the mission briefing text.
- Added a visible arena story arc card using existing production atlas art, beat pips, and sparkle treatment.

### Files touched
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `scripts/enrich_story_arc_metadata.py`
## [2026-06-04 19:57:19 +03] Real production sprint: director setpiece identity pass

### Summary
- Added bilingual setpiece identity metadata to all 360 Chaos Street Arena missions: identity, actor, action, ambient detail, challenge callout, reward flavor, intensity, icon seed, palette slot, and pattern id.
- Wired setpiece intensity, pattern, palette slot, and icon seed into arena dressing, prop/crowd/hazard/boss-frame variants, production atlas icons, and director beat pips.
- Expanded mission briefing text with setpiece actor/action/ambient/callout/reward details so sandbox composition, arena readability, and store-shot identity point to the same scene beat.

### Files touched
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `scripts/enrich_setpiece_identity_metadata.py`
## [2026-06-04 20:11:48 +03] Real production sprint: director mastery contract pass

### Summary
- Added bilingual mastery contract metadata to all 360 Chaos Street Arena missions, including primary/secondary goals, reward/pressure copy, difficulty, meter slots, pattern id, and deterministic icon seed.
- Added a visible arena mastery contract card that turns combo-peak and prop-break goals into director meters, prop chains, combo risers, stamps, and atlas-backed icons.
- Expanded mission briefing text with mastery contract, primary/secondary target, pressure, and mastery reward details so sandbox replay goals are readable before the fight starts.

### Files touched
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `scripts/enrich_mastery_contract_metadata.py`
## [2026-06-04 20:18:33 +03] Real production sprint: director audio direction pass

### Summary
- Added bilingual audio direction metadata to all 360 Chaos Street Arena missions, including audio card title, mood, layer, event cue, music intensity, pitch, volume, stinger, icon seed, and pattern id.
- Wired stage music volume and pitch into `_sync_music()` so menu preview and active arenas can carry mission-specific impact/prop/hazard rhythm without adding copyrighted assets.
- Added stage-start stinger playback from existing safe SFX cues and expanded briefing text with audio mood/layer/cue/stinger details.

### Files touched
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `scripts/enrich_audio_direction_metadata.py`
## [2026-06-05 00:11:13 +03] Real production sprint: director progression map pass

### Summary
- Added bilingual progression-map metadata to all 360 Chaos Street Arena missions, including map title, node label, route hint, unlock hint, node seed, path index, total nodes, arc progress, tier, and pattern id.
- Added director progression node labels to the mission selector so unlocked scenes read like a map route rather than a flat list.
- Added a visible arena progression strip with scene/prop/hazard variants and expanded briefing text with map/node/route/unlock details.

### Files touched
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `scripts/enrich_progression_map_metadata.py`
## [2026-06-05 00:17:39 +03] Store production sprint: director screenshot approval gate pass

### Summary
- Added a machine-readable screenshot approval plan for all 30 Chaos Street Arena store screenshot candidates across EN/TR and Apple/Google targets.
- Linked each candidate to runtime project, scene, mission id, locale, target size, acceptance criteria, review evidence requirements, and pending upload-preview/live-capture approval status.
- Wired screenshot approval counts into the shared store-ready status flow so pending screenshot review remains a tracked strict release gate rather than a loose note.

### Files touched
- `store/chaos-street-arena/screenshots/screenshot_approval_plan.json`
- `store/chaos-street-arena/screenshots/screenshot_manifest.json`
- `scripts/generate_store_screenshot_approval_plan.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_ready_status.py`
## [2026-06-05 00:32:43 +03] Store production sprint: director live-capture job manifest pass

### Summary
- Added a machine-readable live-capture job manifest for all 30 Chaos Street Arena store screenshot candidates across EN/TR and Apple/Google targets.
- Linked every screenshot approval entry to a capture job id, pending capture status, expected live-capture output path, review packet path, runtime mission, target size, headless readiness command, and store upload-preview contract.
- Wired live-capture job counts into the store metadata validator and shared store-ready status flow so missing capture evidence is a tracked release blocker instead of an informal note.

### Files touched
- `store/chaos-street-arena/screenshots/live_capture_jobs.json`
- `store/chaos-street-arena/screenshots/screenshot_approval_plan.json`
- `store/chaos-street-arena/screenshots/screenshot_manifest.json`
- `store/LIVE_CAPTURE_JOBS.md`
- `scripts/generate_store_live_capture_jobs.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_ready_status.py`
## [2026-06-05 00:56:29 +03] Store production sprint: director runtime store-capture mode pass

### Summary
- Added `--store-capture` runtime support to Chaos Street Arena with mission, locale, output path, review packet path, and target dimension arguments.
- The capture mode opens the requested arena mission, skips the intro, stages player/prop/NPC action feedback, writes an exact-size PNG, and writes a JSON evidence packet with engine, mission, locale, dimensions, output path, and command args.
- Added the shared store live-capture runner script so director screenshot jobs can be planned or executed from the generated job manifest instead of relying on manual notes.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `store/chaos-street-arena/screenshots/live_capture_jobs.json`
- `scripts/run_store_live_capture_jobs.py`
- `scripts/generate_store_live_capture_jobs.py`
- `scripts/validate_store_metadata.py`
- `scripts/generate_store_ready_status.py`
## [2026-06-05 09:30:21 +03] Store production sprint: director all live-capture evidence pass

### Summary
- Produced all 30 Chaos Street Arena live runtime store screenshots across EN/TR and Apple/Google targets under `store/chaos-street-arena/screenshots/live_captures/`.
- Wrote the matching 30 JSON review packets under `store/chaos-street-arena/screenshots/live_capture_evidence/`, with engine, mission, locale, dimensions, output path, and command args.
- Added `scripts/apply_store_live_capture_results.py` so passed runner summaries are verified against the real store paths before manifests can be marked `captured_for_review`.
- Updated the Chaos screenshot approval plan, screenshot manifest, live-capture job manifest, store live-capture status page, and store-ready status report to show `0/30` pending capture jobs and `30/30` captured-for-review jobs.
- Strengthened store metadata validation so captured live evidence must have a real RGB PNG, exact target dimensions, a passed review packet, matching mission id, and matching locale.

### Commands run
- `python3 scripts/run_store_live_capture_jobs.py --timeout 60 --output /tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json` -> passed `120/120` total live-capture jobs, including `30/30` for Chaos Street Arena.
- `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json --dry-run` -> verified `120` jobs without mutation.
- `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json` -> applied `120` jobs as `captured_for_review`.
- `python3 scripts/run_store_live_capture_jobs.py --dry-run --output /tmp/umuty_store_live_capture_jobs_dry_run/live_capture_summary.json` -> planned `120/120` jobs for status evidence.
- `python3 -m py_compile scripts/apply_store_live_capture_results.py scripts/run_store_live_capture_jobs.py scripts/validate_store_metadata.py scripts/generate_store_ready_status.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed for all four games.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_store_live_capture_all_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=store_live_capture_all` -> full QA passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store status with full QA and live-capture evidence.

### Files touched
- `store/chaos-street-arena/screenshots/live_captures/`
- `store/chaos-street-arena/screenshots/live_capture_evidence/`
- `store/chaos-street-arena/screenshots/live_capture_jobs.json`
- `store/chaos-street-arena/screenshots/screenshot_approval_plan.json`
- `store/chaos-street-arena/screenshots/screenshot_manifest.json`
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
- Move Chaos Street Arena screenshots through upload-preview/final approval, then continue Android/iOS export, launch, and performance evidence.
## [2026-06-05 09:38:07 +03] Store production sprint: director live-capture submission promotion pass

### Summary
- Promoted all 30 Chaos Street Arena verified live runtime captures into the actual store screenshot submission paths under `store/chaos-street-arena/screenshots/<locale>/<target>/`.
- Added SHA-256 backed promotion metadata so every submission PNG records its live-capture source path, review packet path, candidate/live hash, file size, RGB mode, mission id, locale, engine version, and promotion timestamp.
- Moved screenshot approval status from missing-live-capture review to `pending_upload_preview_review`, because the remaining screenshot blocker is now App Store/Google Play crop/readability review and final approval, not missing runtime evidence.
- Added `store/LIVE_CAPTURE_PROMOTION.md` and updated store-ready status to show `30/30` Chaos submission screenshots live-promoted.

### Commands run
- `python3 scripts/promote_live_captures_to_store_screenshots.py --dry-run` -> verified `120/120` promotion candidates.
- `python3 scripts/promote_live_captures_to_store_screenshots.py` -> promoted `120/120` live captures, including `30/30` Chaos screenshots.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed with promoted screenshot SHA, RGB, dimension, mission, locale, and review-packet checks.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store status with live-promoted submission counts.

### Files touched
- `store/chaos-street-arena/screenshots/en/`
- `store/chaos-street-arena/screenshots/tr/`
- `store/chaos-street-arena/screenshots/screenshot_manifest.json`
- `store/chaos-street-arena/screenshots/screenshot_approval_plan.json`
- `store/chaos-street-arena/screenshots/live_capture_jobs.json`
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
## [2026-06-05 09:52:00 +03] Platform production sprint: director Android/iOS export evidence pass

### Summary
- Produced a real Chaos Street Arena Android debug APK from the live-promoted store state: `/tmp/umuty_mobile_export_smoke_live_promoted_all/android/chaos-street-arena-debug.apk`.
- Produced a real Chaos Street Arena iOS Godot export project and `.xcodeproj` under `/tmp/umuty_mobile_export_smoke_live_promoted_all/ios/`.
- Updated store-ready status so Android export and iOS export now show `passed` instead of missing.
- Attempted Android launch/performance evidence with Appium/ADB; the local AVD did not attach to ADB, so launch and performance are now classified as failed due no connected Android device/emulator rather than left missing.

### Commands run
- `python3 scripts/run_mobile_export_smoke.py --output-dir /tmp/umuty_mobile_export_smoke_live_promoted_all --android-timeout 900 --ios-timeout 420` -> passed `10/10`, including Chaos Android APK and iOS project export.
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
## [2026-06-05 10:05:52 +03] Market escalation sprint: immediate 3D sandbox baseline

### Summary
- Rechecked current official store benchmarks for runner, merge, parkour/party obstacle, and sandbox comedy competitors, with Goat Simulator 3 Mobile setting the sandbox requirement at real 3D open-world/sandbox presentation rather than a 2D-only brawler.
- Converted Chaos Street Arena from a purely 2D arena presentation to a real Godot 3D `SubViewport` sandbox layer while preserving the existing mobile input, save, freeplay, mission, store-capture, and smoke-test paths.
- Added 3D arena floor/walls/neon dressing, camera, lights, player capsule, dynamic prop meshes, dynamic NPC capsules, and hazard glow meshes synced from the live gameplay dictionaries.
- Updated docs so the 3D sandbox layer is documented as an immediate store-ready requirement, not a long-term expansion.

### Commands run
- `date '+%Y-%m-%d %H:%M:%S %z'` -> timestamp captured for this production log entry.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_scene_smoke.json --timeout 90` -> passed.
- `godot --headless --path /Volumes/ZA/Umuty/games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --smoke-test --smoke-output=/tmp/chaos_manual_smoke.json --smoke-label=manual_chaos_3d` -> exposed a parse error from a new helper call.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_gameplay_smoke.json --timeout 140 --label chaos_3d_sandbox` -> passed `8/8` steps in `15.047s` after the parse fix and 3D visibility adjustment.
- `godot --path /Volumes/ZA/Umuty/games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1280 --store-capture-height=720 --store-capture-output=/tmp/umuty_chaos_3d_visual_probe.png --store-capture-review-packet=/tmp/umuty_chaos_3d_visual_probe.json` -> passed; produced a live visual probe with stage `C1-01`, `9` props, `4` NPCs, and `1280x720` output.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `README.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- The first 3D pass keeps the existing 2D draw layer as a readability/UI overlay so the proven mission/freeplay systems remain intact.
- A missing `_current_costume_id()` call was caught by manual Godot smoke and fixed by using the existing `_active_player_palette()` helper.
- The first live visual probe showed the 3D layer too hidden under older 2D arena dressing, so the 3D frame was enlarged and older in-arena dressing cards are suppressed while 3D mode is active.
- This is now a true 3D render baseline, but it still needs richer 3D assets, physics-grade prop breakup, camera polish, and mobile FPS capture before it can be called final store quality.
- No competitor art, screenshots, UI, sounds, item chains, logos, or characters were imported.

### Next step
- Run Godot scene/gameplay smoke for the new 3D layer, fix any syntax/render issues, then push the same market-level production escalation into Meme, Merge, and Parkour runtime visuals.
## [2026-06-05 10:18:42 +03] Market escalation sprint: four-game runtime visual closure

### Summary
- Closed the first four-game market escalation pass after adding concrete runtime visual upgrades to Meme, Merge, Parkour, and the immediate Chaos 3D sandbox layer.
- Updated README, competitive audit, and QA docs so Chaos remains the 3D sandbox baseline while the other three games have visible 2.5D/tactile runtime improvements instead of only benchmark notes.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator --output /tmp/umuty_market_escalation_scene_smoke.json --timeout 90` -> passed for Meme, Merge, and Parkour.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator --output /tmp/umuty_market_escalation_gameplay_smoke.json --timeout 140 --label market_escalation_visuals` -> passed for Meme `7/7`, Merge `8/8`, Parkour `10/10`.
- `python3 scripts/validate_repo.py` -> passed.

### Files touched
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `README.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- The non-Chaos games received 2.5D/tactile visual upgrades in this pass, not final full 3D/sprite production.
- Chaos remains the game with the required real 3D sandbox layer.
- No competitor art, screenshots, UI, sounds, item chains, logos, or characters were imported.

### Next step
- Continue with actual asset/animation/audio production slices, starting with character/obstacle animation for Meme, authored item icons for Merge, and fail/landing animation for Parkour.
## [2026-06-05 17:24:04 +03] Motion polish sprint: 3D sandbox camera and entity motion pass

### Summary
- Added Chaos 3D sandbox motion polish: player/action camera follow, 3D player attack pulse, carried/thrown prop bounce and rotation, and NPC breathing/state scale.
- Kept existing 3D sandbox render layer, 2D readability overlay, mobile input, freeplay, mission logic, store capture, and smoke systems intact.
- Updated README, competitive audit, and QA docs with the motion-polish evidence.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_motion_polish_scene_smoke.json --timeout 90` -> Chaos passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_motion_polish_gameplay_smoke.json --timeout 160 --label motion_polish_runtime` -> Chaos passed `8/8`.
- `godot --path /Volumes/ZA/Umuty/games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1280 --store-capture-height=720 --store-capture-output=/tmp/umuty_chaos_motion_polish_probe.png --store-capture-review-packet=/tmp/umuty_chaos_motion_polish_probe.json` -> passed; produced a live probe for `C1-01` with `9` props and `4` NPCs.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `README.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- This makes the current 3D sandbox more alive but still needs richer mesh families, physics-grade break states, and mobile FPS capture.
- No competitor assets were imported.

### Next step
- Add richer 3D prop/NPC mesh variety and break-state visuals, then run Android launch/performance once a device path is available.

## [2026-06-18 21:25:42 +03] World physicality pass: multi-part shells, armor, and grips

### Summary
- Added reusable `PropShellLeft`, `PropShellRight`, and `PropShellTop` meshes with rolling/display/street/signal/soft/crate family transforms, carried/thrown motion, and damage separation.
- Added pooled NPC chest/shoulder armor driven by archetype, action family, urgency, state, and boss pressure.
- Added pooled NPC and player grip hands; player grips close around real held-prop families and shift for strike, throw, hurt, and victory poses.
- Preserved the no-per-frame-allocation 3D pool model by constructing every new component once during scene setup.

### Commands run
- Four-game scene smoke -> passed; Chaos `0.932s`.
- Four-game gameplay smoke labeled `world_physicality_runtime_final` -> passed `8` steps in `15.214s`.
- Final visible detail metrics reached `156` prop meshes and `193` NPC meshes while action rigs (`36`), objective beacons (`44`), and interaction cues (`25`) remained stable.
- Repo validation, deep store metadata validation, store status generation, and `git diff --check` -> passed.

### Copyright and implementation
- All meshes are repo-authored Godot primitives and game-owned material colors; no external 3D model, marketplace pack, competitor design, brand, or unclear-license asset was imported.

### Next step
- Add family-specific break-state shell detachment and physical Android performance evidence when a device is available.

## [2026-06-18 21:44:00 +03] Expressive follow-through pass: shell break, armor damage, and forearm brace

### Summary
- Extended three-part prop shells with a heavy-damage break state that separates, lifts, rotates, and shrinks side/top plates.
- Connected pooled NPC chest/shoulder armor to real health ratio and hit-recovery timers for visible opening, offset, rotation, scale, color, and emission changes.
- Added pooled left/right player forearm brace meshes that align with held-prop weight and strike/throw/hurt hand poses.

### Commands run
- Four-game scene smoke -> passed; Chaos `0.918s`.
- Four-game gameplay smoke labeled `expressive_followthrough_runtime_final` -> passed `8` steps in `15.255s`.
- Final metrics retained `156` prop details, `193` NPC details, `36` NPC action rigs, `44` objective beacons, and `25` interaction cues.
- Repo validation, deep store metadata validation, store status generation, and `git diff --check` -> passed.

### Copyright and implementation
- All additions are repository-authored Godot primitives and runtime transforms; no external model, armor design, animation pack, brand, or unclear-license asset was imported.

### Next step
- Add material-specific detached shell debris and boss armor phase silhouettes.

## [2026-06-18 21:54:24 +03] Pooled 3D facial readability pass

- Added pooled player visor/eye meshes and NPC eye/mouth meshes with state-driven gaze, blink/squint, expression scale, color, and emission.
- Uses repository-authored Godot primitives only; no external face, character, animation, or model asset was imported.
- Scene smoke `0.852s`; gameplay smoke `8` steps in `15.209s`; NPC detail reached `220` while prop `156`, action rig `36`, objective beacons `44`, and interaction cues `25` remained stable.
- Repo/store validators, status generation, and diff check passed.

## [2026-06-18 21:14:54 +03] 3D articulated identity pass: anatomy and prop mechanics

### Summary
- Added pooled player head, shoulders, legs, feet, and back-rig meshes driven by action family and urgency.
- Added pooled NPC shoulders, legs, and feet driven by archetype, state, action family, urgency, and boss scale.
- Added pooled prop mechanic left/right/panel components with rolling, display, street, signal, soft, and crate transforms responsive to damage, carry, and throw state.

### Commands run
- Four-game scene smoke -> passed; Chaos `0.819s`.
- Four-game gameplay smoke labeled `articulated_identity_runtime` -> passed `8` steps in `15.225s`.
- Repo validation, deep store metadata validation, store status generation, and `git diff --check` -> passed.
- Final metrics: prop details `117`, NPC details `166`, NPC action rig `36`, objective beacons `44`, interaction cues `25`.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`, `games/chaos-street-arena/README.md`, `games/chaos-street-arena/LOG.md`
- `README.md`, `CODEX_MASTER_PLAN.md`, `docs/MEGA_PRODUCTION_ROADMAP.md`, `docs/COMPETITIVE_VISUAL_AUDIT.md`, `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`, `store/store_ready_status.json`

### Risks and assumptions
- Uses pooled Godot primitive meshes and runtime materials only; no external model, rig, animation, texture, audio, brand, or unclear-license asset was added.
- Headless proof passes with the known exit-only Godot resource warning; physical Android combat performance remains release work.

### Next step
- Add role-specific torso armor, hand/tool grip meshes, and destructible multi-part prop shells before physical-device profiling.

## [2026-06-18 21:00:56 +03] 3D contact consequence pass: pooled prop and NPC hit phases

### Summary
- Added pooled `PropContactArc`, `PropContactCore`, and `PropBreakoffPlate` child meshes to every 3D prop node.
- Added pooled `NpcHitPlate`, `NpcHitSpark`, and `NpcRecoveryRing` child meshes to every 3D NPC node.
- Added simulation-owned `impact_timer` and `hit_recovery_timer` states; damage, thrown/carried state, health, archetype, and boss scale now drive contact and recovery transforms/materials.

### Commands run
- Four-game scene smoke -> passed; Chaos `0.817s`.
- Four-game gameplay smoke labeled `contact_consequence_runtime` -> passed `8` steps in `15.181s`.
- Repo validation, deep store metadata validation, store status generation, and `git diff --check` -> passed.
- Final Chaos metrics retained `78` prop details, `112` NPC details, `36` NPC action-rig meshes, `44` objective beacon meshes, and `25` objective interaction cues.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`
- `README.md`, `CODEX_MASTER_PLAN.md`, `docs/MEGA_PRODUCTION_ROADMAP.md`, `docs/COMPETITIVE_VISUAL_AUDIT.md`, `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`, `store/store_ready_status.json`

### Risks and assumptions
- Uses only Godot primitive meshes, runtime materials, and live combat data; no external models, rigs, effects, animation packs, audio, brands, or unclear-license assets were added.
- The passing headless run still emits the known Godot exit-only `ObjectDB` resource warning; physical Android FPS/RAM and touch combat review remain release work.

### Next step
- Add phase-specific break fragments and boss stagger attachment variants, then profile pooled 3D contact effects on a physical Android device.

## [2026-06-16 09:38:34 +03] Objective interaction pass: 3D mission cue pool

### Summary
- Added a reusable `36`-node 3D objective interaction cue pool inside the real sandbox `SubViewport`.
- The cue system targets live mission-specific anchors: breakable props for destruction, active NPCs for brawl, boss position for boss stages, exit route for escape, hazard centers for survival, and forward combo targets for combo missions.
- Runtime sync now animates cue position, rotation, scale, material color, and emission from mission type, progress, live pressure, combo count, boss phase, and active arena state.
- Smoke metrics now record `chaos3d_objective_interaction_cues_visible`, including freeplay, stress, and final report metrics; the freeplay smoke step fails if cue coverage drops below the minimum.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_interaction_scene_smoke.json --timeout 120` -> Chaos passed in `0.814s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_interaction_gameplay_smoke.json --timeout 230 --label objective_interaction_runtime` -> Chaos passed `8` steps in `15.163s`.
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_objective_interaction_chaos_scene_smoke_v2.json --timeout 90` -> Chaos passed in `0.866s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_objective_interaction_chaos_gameplay_smoke_v2.json --timeout 230 --label objective_interaction_chaos_v2` -> Chaos passed `8` steps in `15.305s`; detailed report recorded `chaos3d_objective_interaction_cues_visible: 22` in freeplay and `25` in stress/final metrics.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status files.
- `git diff --check` -> passed with no whitespace errors.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- This is repo-owned Godot primitive mesh/runtime material work only; no competitor 3D assets, UI, screenshots, sounds, brands, marketplace packs, or unclear no-copyright downloads were imported.
- Desktop smoke verifies runtime stability, but the 3D cue density still needs real device FPS/RAM review alongside traversal, city traffic, combat telegraph, player rig, objective beacon, and sandbox encounter layers.

### Next step
- Add richer 3D prop/NPC mesh variety and break-state visuals, then run Android launch/performance once a device path is available.

## [2026-06-15 23:23:05 +03] Production audio pass: 3D sandbox traversal cue family

### Summary
- Added `chaos_traversal` as a dedicated internal-original SFX cue family for the 3D sandbox traversal/verticality route layer.
- Generated three procedural WAV variants plus source/provenance JSON and per-game manifest entries.
- Refreshed bilingual audio direction metadata across all generated stages; `82` Chaos stages now start with the traversal cue and expose the new EN/TR audio card wording.
- Routed freeplay prop spawns, non-hostile NPC spawn accents, and freeplay preset beats through `chaos_traversal` so sandbox movement/setup moments are distinct from alarms, impacts, throws, and clears.

### Commands run
- `python3 scripts/generate_sfx_variants.py` -> regenerated SFX variants; Chaos now has `36` internal WAV variant files including `chaos_traversal_v01..v03`.
- `python3 scripts/enrich_audio_direction_metadata.py` -> refreshed `8748` audio direction fields across the four-game stage set.
- `env HOME=/tmp/umuty-godot-chaos-audio-stage-event godot --headless --path games/chaos-street-arena/godot --import --quit-after 2` -> imported the new `chaos_traversal` WAV files; non-blocking `adb daemon` connection warning appeared after successful import.
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_event_audio_scene_smoke.json --timeout 120` -> Chaos passed in `0.713s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_event_audio_gameplay_smoke.json --timeout 180 --label stage_event_audio_runtime` -> Chaos passed `8/8` steps in `15.152s`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `scripts/generate_sfx_variants.py`
- `scripts/enrich_audio_direction_metadata.py`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/stages.json`
- `games/chaos-street-arena/godot/data/asset_manifest.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_traversal_variants.json`
- `games/chaos-street-arena/godot/audio/internal/variants/chaos_traversal/`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- The cue is procedural internal-original audio; no competitor SFX, copyrighted music, brand audio, or unclear no-copyright packs were imported.
- Chaos freeplay can create many events quickly, so traversal cue loudness and repetition spacing still need long sandbox sessions on physical Android/iOS hardware.

### Next step
- Add longer 3D traversal/combat stress runs and tune `chaos_traversal` against traffic, encounter director, phase hazard, and boss-pressure layers on device.

## [2026-06-15 23:32:01 +03] Audio-visual signature pass: 3D traversal pulse mesh pool

### Summary
- Added a reusable `36`-node 3D traversal audio-pulse mesh pool inside the real Chaos sandbox `SubViewport`.
- Runtime sync now derives pulse count, position, scale, rotation, color, and emission from the sandbox traversal profile, `stage_start_stinger`, `audio_pattern_id`, live pressure, combo count, and mission time.
- Freeplay smoke now fails if visible traversal audio-pulse coverage drops below `8` meshes.
- The first four-game gameplay smoke caught an unsupported `TorusMesh.sides` property on the new pulse ring mesh; the mesh was replaced with thin `CylinderMesh` pulse disks and the final focused run passed.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_audio_visual_signature_scene_smoke.json --timeout 120` -> Chaos passed in `0.735s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_audio_visual_signature_gameplay_smoke.json --timeout 220 --label stage_audio_visual_signature_runtime` -> first attempt: Meme/Merge/Parkour passed, Chaos failed after `1` step with `TorusMesh.sides` error and `3d traversal audio pulse coverage regressed`.
- `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_traversal_audio_pulse_scene_smoke.json --timeout 120` -> Chaos passed in `0.749s` after the mesh fix.
- `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_traversal_audio_pulse_gameplay_smoke.json --timeout 220 --label chaos_traversal_audio_pulse_runtime` -> Chaos passed `8/8` steps in `15.141s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_audio_visual_signature_gameplay_smoke_v2.json --timeout 220 --label stage_audio_visual_signature_runtime_v2` -> Chaos passed `8/8` steps in `15.215s`; final metrics recorded `chaos3d_traversal_audio_pulses_visible: 29` and `chaos3d_sandbox_traversal_visible: 50`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- This is repo-owned Godot primitive mesh work only; no competitor visualizer, 3D VFX pack, waveform UI, SFX pack, screenshot, or marketplace asset was imported.
- The pulse mesh count is now smoke-covered, but actual mobile GPU cost and readability still need Android FPS/RAM capture.

### Next step
- Run longer 3D traversal/combat stress with traffic, encounter director, phase hazards, and boss pressure active together, then capture physical Android performance.

## [2026-06-12 16:59:47 +03] 3D sandbox freeplay escalation: selectable hazards and richer actors

### Summary
- Expanded Chaos Street Arena freeplay from prop/NPC spawning into a fuller 3D sandbox control layer with selectable prop, NPC, and hazard spawning.
- Added runtime support for new internally original prop families: arcade cabinet, office chair, gym bag, food tray, laundry cart, neon totem, toy block, and camera tripod.
- Added runtime support for new internally original NPC archetypes: foam thrower, tray vendor, referee, and camera fan.
- Added new sandbox behavior: throwers launch hostile foam props at the player, vendors drop usable tray props, and camera/hype archetypes create style-score rhythm.
- Expanded freeplay limits to `24` active props, `16` active NPCs, and `6` active hazards, with inactive freeplay slot reuse so long sandbox sessions stay inside the 3D node pool.
- Updated the freeplay smoke path to verify direct prop+NPC+hazard spawning, richer presets, clear behavior, and sandbox stress metrics.

### Commands run
- `python3 -m json.tool games/chaos-street-arena/godot/data/localization.json` -> passed after adding EN/TR labels for the new sandbox freeplay controls, props, NPCs, and hazard notice.
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_freeplay_hazard_scene_smoke.json --timeout 90` -> Chaos passed in `1.213s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_freeplay_hazard_gameplay_smoke_final.json --timeout 150 --label chaos_freeplay_hazard_sandbox_final` -> Chaos passed `8/8`; Godot report showed `direct_spawn_extras: 3`, `peak_extras: 18`, `props_peak: 18`, `npcs_peak: 10`, `hazards_peak: 4`, `impact_peak: 18`, and `debris_peak: 115`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated the store-ready status board.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- The new sandbox content is built from repo-authored Godot primitive/runtime drawing and bilingual text; no competitor models, screenshots, sounds, UI, characters, brands, marketplace assets, or unclear "no copyright" sources were imported.
- Headless smoke confirms logic, 3D node sync, and spawn/clear behavior, but physical Android FPS/RAM/thermal capture is still needed because Chaos is the heaviest runtime.
- Freeplay hazards intentionally share the mission hazard behavior stack; final balancing still needs hands-on mobile play feel, especially with multiple simultaneous hazards.

### Next step
- Add visible 3D break-state/debris mesh variants for the expanded prop families and then run Android launch/performance evidence when a device path is available.

## [2026-06-12 17:06:05 +03] 3D sandbox break-state sprint: material-aware debris meshes

### Summary
- Added a dedicated 3D debris node pool to the Chaos Street Arena `SubViewport` sandbox so prop breaks and thrown-object impacts produce visible 3D fragments, not only 2D overlay debris.
- Added material-aware primitive mesh variants for glass, metal, wood, rubber, and generic debris with distinct proportions, lift, rotation, scale, color, and emission.
- Made damaged-but-active props read more clearly in 3D through damage-ratio scaling, rotation wobble, bounce, darkening, and emission before the final break.
- Expanded smoke metrics and the impact telemetry smoke step so a broken prop must create visible 3D debris; the latest run recorded `chaos3d_debris_visible: 14`.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_break_debris_scene_smoke.json --timeout 90` -> Chaos passed in `0.768s`.
- `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_break_debris_gameplay_smoke.json --timeout 150 --label chaos_3d_break_debris_runtime` -> Chaos passed `8/8`; Godot report showed `chaos3d_debris_visible: 14`, `chaos3d_debris_peak: 14`, `props_peak: 18`, `npcs_peak: 10`, `hazards_peak: 4`, `impact_peak: 18`, and `debris_peak: 115`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated the store-ready status board.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- The new break-state visuals are built entirely from repo-authored Godot primitives and live runtime data; no marketplace destruction particles, competitor models, screenshots, sounds, brands, or unclear "no copyright" assets were imported.
- Headless smoke verifies 3D node creation and gameplay linkage, but mobile GPU/FPS/thermal behavior still needs physical Android evidence.
- The debris pool is capped at `72` visible 3D nodes so intense break chains stay bounded; final density may need device tuning after Android stress capture.

### Next step
- Run a longer Chaos prop/NPC/hazard stress pass and then capture Android launch/performance evidence when a device path is available.
## [2026-06-06 01:28:17 +03] Runtime mobile feedback sprint: pause haptics

### Summary
- Added persistent `haptics_enabled` to Chaos Street Arena and exposed it as a third quick toggle in the existing pause menu.
- Kept haptics independent from the shake toggle, so players can reduce camera motion without losing impact feedback.
- Wired pause/resume/restart, style-rank flares, thrown-prop hits, impacts, prop breaks, clears, and fails into cooldown-protected handheld haptic pulses.
- Expanded gameplay smoke's pause persistence step so SFX, shake, and haptics toggles all prove saved-state behavior.

### Commands run
- `python3 -m json.tool games/chaos-street-arena/godot/data/localization.json >/tmp/chaos_loc_check.json` -> localization JSON parsed successfully.
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_mobile_feedback_scene_smoke.json --timeout 90` -> Chaos passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_mobile_feedback_gameplay_smoke.json --timeout 140 --label mobile_feedback_runtime` -> Chaos passed `8/8`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/localization.json`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- Desktop smoke cannot judge whether intense sandbox chains feel too strong on actual phone vibration motors.
- Chaos remains the heaviest runtime and still needs physical Android performance/FPS/RAM evidence.

### Next step
- Add break-state mesh variants and tune haptic cadence on real Android hardware during prop/NPC stress play.
## [2026-06-06 01:05:15 +03] Runtime success feedback sprint: style-rank combo flare

### Summary
- Added style-rank combo flare feedback for longer Chaos combo chains.
- Combo chains now spawn a player-relative burst with rank pips, radial glow, atlas badge, link lines, and periodic alarm cue on higher chains.
- Kept 3D sandbox mesh families, material-aware prop breaks, freeplay spawns, boss logic, store metadata, and smoke paths intact.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_feedback_scene_smoke.json --timeout 90` -> Chaos passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_feedback_gameplay_smoke.json --timeout 120 --label success_feedback_runtime` -> Chaos passed `8/8`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- The rank flare is repo-authored/runtime drawn with Godot primitives and existing safe atlas usage; no competitor models, UI, sounds, screenshots, brands, or marketplace assets were imported.
- Physical Android FPS/RAM capture is still needed because local headless smoke cannot prove device thermal/performance behavior.

### Next step
- Add break-state mesh variants, richer sandbox props, and dedicated combo-rank audio variants before the next Android performance pass.
## [2026-06-06 01:11:52 +03] Runtime audio sprint: style-rank SFX variants

### Summary
- Added `chaos_style_rank` as a dedicated internal-original SFX cue family for style-rank combo flares.
- Generated three new procedural WAV variants plus source/provenance JSON and per-game manifest entries.
- Routed style-rank flares to the new cue family and reserved alarm playback for higher chains, making combo audio less repetitive while preserving intensity spikes.

### Commands run
- `python3 scripts/generate_sfx_variants.py` -> regenerated Chaos SFX variants; total is now `33` WAV files.
- `env HOME=/tmp/umuty-godot-chaos-audio-success godot --headless --path games/chaos-street-arena/godot --import --quit-after 2` -> imported the three new `chaos_style_rank` WAV files and created Godot import metadata; the external `adb` daemon warning did not block the command.
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_audio_scene_smoke.json --timeout 90` -> Chaos passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_audio_gameplay_smoke.json --timeout 120 --label success_audio_runtime` -> Chaos passed `8/8`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `scripts/generate_sfx_variants.py`
- `games/chaos-street-arena/godot/scripts/main.gd`
- `games/chaos-street-arena/godot/data/asset_manifest.json`
- `games/chaos-street-arena/godot/data/audio_sources/chaos_style_rank_variants.json`
- `games/chaos-street-arena/godot/audio/internal/variants/chaos_style_rank/`
- `games/chaos-street-arena/godot/audio/internal/variants/chaos_style_rank/*.wav.import`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- The cue variants are procedural internal-original audio and do not import external sandbox, impact, siren, or competitor sounds.
- Final intensity and repetition still need physical Android performance/speaker review because Chaos has the densest runtime audio stack.

### Next step
- Add break-state mesh variants, richer sandbox props, and Android device launch/performance evidence when a device path is available.

## [2026-06-17 01:40:31 +03] State readability pass: 3D break shards and NPC intent markers

### Summary
- Extended the real 3D sandbox prop/NPC detail layer.
- Active props now add break shard child meshes and repair glints on top of trim, badge, damage, and handle children; visibility, color, position, rotation, scale, and emission are driven by prop material, damage ratio, carry state, throw state, kind, and mission time.
- Active NPCs now add intent marker and emotion spark child meshes driven by action family, urgency, boss state, archetype color, state color, and live NPC state.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_state_readability_scene_smoke.json --timeout 120` -> Chaos passed in `0.808s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_state_readability_gameplay_smoke.json --timeout 230 --label state_readability_runtime` -> first attempt had a Meme-only parse timeout; Chaos passed `8` steps in `15.317s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_state_readability_meme_gameplay_smoke_v2.json --timeout 120 --label state_readability_meme_v2` -> Meme follow-up passed after the fix.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_state_readability_gameplay_smoke_v2.json --timeout 230 --label state_readability_runtime_v2` -> Chaos passed `8` steps in `15.205s`; final metrics recorded `chaos3d_npc_detail_visible: 90`, `chaos3d_prop_detail_visible: 39`, `chaos3d_objective_interaction_cues_visible: 25`, and `chaos3d_objective_beacons_visible: 44`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status files.
- `git diff --check` -> passed with no whitespace errors.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `CODEX_MASTER_PLAN.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new 3D state visuals are repo-authored Godot primitive child meshes and runtime materials; no competitor models, props, screenshots, brands, marketplace packs, or unclear no-copyright assets were imported.
- Desktop/headless smoke proves runtime stability and visible node counts, but Android device FPS/RAM capture is still needed for final mobile performance confidence in dense 3D scenes.

### Next step
- Add richer 3D prop silhouette families, longer collision stress coverage, and Android performance evidence when a device/emulator path is available.

## [2026-06-18 20:37:04 +03] Action choreography pass: pooled 3D silhouette attachments

### Summary
- Added three pooled prop silhouette children (`rail`, `disc`, `beacon`) and three pooled NPC role children (`tool`, `trail`, `core`).
- Prop transforms now differentiate rolling, display, street, signal, soft, and crate families while reacting to damage, carry, throw, material color, and mission time.
- NPC role attachments now react to archetype, action family, urgency, live state, boss state, and mission time for thrower/vendor/camera/guard/referee/runner/hype/boss readability.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_action_choreography_scene_smoke.json --timeout 120` -> Chaos passed in `0.798s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_action_choreography_gameplay_smoke.json --timeout 240 --label action_choreography_runtime` -> Chaos passed `8` steps in `15.245s`; final metrics recorded `chaos3d_prop_detail_visible: 78`, `chaos3d_npc_detail_visible: 112`, `chaos3d_npc_action_rig_visible: 36`, objective beacons `44`, and objective interaction cues `25`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status files.
- `git diff --check` -> passed with no whitespace errors.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `CODEX_MASTER_PLAN.md`
- `docs/MEGA_PRODUCTION_ROADMAP.md`
- `docs/QA_TESTING.md`
- `docs/COMPETITIVE_VISUAL_AUDIT.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/README.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new 3D attachments are repo-authored Godot primitive meshes and runtime materials; no competitor models, animation packs, screenshots, brands, marketplace assets, or unclear no-copyright downloads were imported.
- Visible detail counts increased substantially, so physical Android FPS/RAM and thermal evidence remains necessary for final mobile performance confidence.

### Next step
- Add collision-reactive attachment breakoff/recovery phases and capture Android performance evidence for dense prop/NPC stress scenes.
## [2026-06-05 18:22:04 +03] Runtime asset sprint: 3D mesh variety for sandbox entities

### Summary
- Added cached 3D mesh families for sandbox props, NPC archetypes, bosses, and hazards so the 3D layer reads as a real entity mix instead of repeated placeholder boxes/capsules.
- Guarded prop/NPC/hazard mesh assignment with metadata keys so mesh changes only happen when the runtime type changes, reducing avoidable per-frame churn.
- Fixed the new fallback-height GDScript indentation error and stabilized gameplay smoke reporting so stale `/tmp` JSON cannot mask a failed run.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena chaos-street-arena --output /tmp/umuty_authored_runtime_asset_scene_smoke_meme_chaos_fix.json --timeout 60` -> Chaos passed after the parse fix.
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_authored_runtime_asset_scene_smoke_v3.json --timeout 90` -> Chaos passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_authored_runtime_asset_gameplay_smoke_v3.json --timeout 90 --label authored_runtime_asset_polish_v3` -> Chaos passed `8/8`.
- `godot --headless --path games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_authored_asset_chaos_probe.png --store-capture-review-packet=/tmp/umuty_authored_asset_chaos_probe.json --store-capture-width=1080 --store-capture-height=1920` -> wrote the expected failed headless renderer packet; live-capture remains the screenshot evidence path.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `scripts/run_gameplay_smoke.py`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- All new 3D shapes are repo-authored Godot primitive meshes, not copied competitor models, brands, screenshots, or marketplace assets.
- Physical Android FPS/RAM capture is still needed because the local headless smoke confirms logic but not mobile thermal/performance behavior.

### Next step
- Add break-state mesh variants, richer sandbox props, and Android device launch/performance evidence when a device path is available.
## [2026-06-05 17:58:54 +03] Runtime feedback sprint: material-aware prop breaks

### Summary
- Added gameplay-tied material break feedback to Chaos Street Arena: destroyed props now store their material and draw glass/metal/wood/rubber/generic break overlays at the actual break position.
- Kept existing 3D sandbox layer, prop/NPC logic, debris shards, portrait store showcase tail, store capture, and smoke paths intact.
- Updated shared QA and README records for the four-game runtime feedback polish block.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_four_game_feedback_scene_smoke.json --timeout 90` -> Chaos passed.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_four_game_feedback_gameplay_smoke.json --timeout 180 --label four_game_feedback_runtime` -> Chaos passed `8/8`.
- `godot --path games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_chaos_feedback_probe.png --store-capture-review-packet=/tmp/umuty_chaos_feedback_probe.json --store-capture-width=1080 --store-capture-height=1920` -> passed; visual review confirmed the portrait composition still fills the target cleanly.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `README.md`
- `docs/QA_TESTING.md`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- Store capture probes usually catch the ready/composed frame, so material break feedback visibility is primarily covered by gameplay smoke and event-tied runtime code rather than static screenshot timing.
- This improves destruction readability but still needs richer 3D mesh families, break-state mesh variants, and physical Android FPS/RAM capture.
- No competitor art, screenshots, UI, sounds, item chains, logos, characters, or third-party copyrighted assets were imported.

### Next step
- Add richer 3D prop/NPC mesh variety and break-state visuals, then run Android launch/performance once a device path is available.
## [2026-06-05 17:45:02 +03] Store capture sprint: 3D sandbox portrait showcase tail

### Summary
- Added a store-capture-only portrait sandbox showcase tail below the landscape 3D arena so tall phone screenshots no longer expose a blank gray lower area.
- The tail uses repo-owned runtime drawing: prop/NPC/hazard rows, neon rain, control-panel art, live production atlas icons, glow layers, and meter/joystick-style sandbox controls.
- Regenerated and promoted all Chaos live runtime store screenshots across EN/TR and Apple/Google targets.

### Commands run
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator chaos-street-arena --output /tmp/umuty_landscape_portrait_tail_scene_smoke.json --timeout 90` -> Chaos passed after the GDScript keyword fix.
- `godot --path games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_chaos_portrait_tail_probe.png --store-capture-review-packet=/tmp/umuty_chaos_portrait_tail_probe.json --store-capture-width=1080 --store-capture-height=1920` -> passed; visual review confirmed the blank lower portrait area is gone.
- `python3 scripts/run_store_live_capture_jobs.py --games parkur-fail-simulator chaos-street-arena --timeout 60 --output /tmp/umuty_landscape_portrait_tail_live_capture/live_capture_summary.json` -> passed `60/60`, including `30/30` Chaos jobs.
- `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_landscape_portrait_tail_live_capture/live_capture_summary.json --games parkur-fail-simulator chaos-street-arena --dry-run` -> verified `60` jobs.
- `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_landscape_portrait_tail_live_capture/live_capture_summary.json --games parkur-fail-simulator chaos-street-arena` -> applied `60` jobs.
- `python3 scripts/promote_live_captures_to_store_screenshots.py --games parkur-fail-simulator chaos-street-arena --dry-run` -> verified `60` promotion candidates.
- `python3 scripts/promote_live_captures_to_store_screenshots.py --games parkur-fail-simulator chaos-street-arena` -> promoted `60` refreshed submission screenshots.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed after restoring Meme/Merge live-capture status consistency.
- `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator chaos-street-arena --output /tmp/umuty_landscape_portrait_tail_scene_smoke_final.json --timeout 90` -> Chaos passed.
- `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator chaos-street-arena --output /tmp/umuty_landscape_portrait_tail_gameplay_smoke.json --timeout 160 --label landscape_portrait_tail` -> Chaos passed `8/8`.
- `python3 scripts/validate_repo.py` -> passed.
- `python3 scripts/generate_store_ready_status.py` -> regenerated store-ready status.

### Files touched
- `games/chaos-street-arena/godot/scripts/main.gd`
- `store/chaos-street-arena/screenshots/`
- `store/STORE_READY_STATUS.md`
- `store/store_ready_status.json`
- `README.md`
- `docs/QA_TESTING.md`
- `games/chaos-street-arena/LOG.md`

### Risks and assumptions
- This fixes portrait store-capture composition for the 3D sandbox game but still needs richer mesh families, physics-grade break states, and Android device FPS/RAM capture.
- The refreshed captures were produced with local desktop Godot `4.6.2.stable`; final store approval still needs upload-preview crop/readability review.
- No competitor art, screenshots, UI, sounds, item chains, logos, characters, or third-party copyrighted assets were imported.

### Next step
- Add richer 3D prop/NPC mesh variety and break-state visuals, then run Android launch/performance once a device path is available.
