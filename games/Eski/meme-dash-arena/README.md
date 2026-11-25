# Meme Dash Arena

## Public Title

- `Meme Dash Arena`

## Concept

Hybrid runner built for short sessions but long retention.
The core structure is not endless-first anymore; it is a stage map with `360` primary levels built from reusable obstacle chunks and mutator rules.

## V1 Structure

- `18` worlds
- `20` stages per world
- `360` total stages
- Lane runner core with jump and slide
- Stage stars, coins, skins, and emote unlocks
- Endless mode reserved as a post-360 bonus mode

## First Vertical Slice

- Main menu
- Stage select
- First `5` playable stages with distinct mutator lessons
- Save/load progress
- Star rating + best-run save data
- Coin route pickups with score/reward impact
- Lesson-specific route goals with bonus coin payouts
- Jump, slide, and lane-lock gameplay checks
- Stage preview + localized clear/fail summary
- World-completion reward loop with skin + emote unlocks
- Menu-side campaign progress summary with coins, cleared worlds, and unlock counts
- Active loadout summary plus next-world reward preview in the stage-select menu
- Repo-owned SFX for jump, token pickup, clear, and fail moments
- Flash feedback + stage result card
- Runtime language toggle: `English` / `Turkish`

## Data Model

- `godot/data/game_config.json`
- `godot/data/stages.json`
- `godot/data/localization.json`
- `godot/scripts/main.gd`
- Stage metadata now includes explicit lesson/route fields for stages `1-360`, generated from the repo script instead of hand-patched JSON

Stages are generated and maintained through repo scripts so worlds can be expanded later without rewriting the whole game by hand.

## Localization

- Runtime languages: `English`, `Turkish`
- Shared strings: `godot/addons/umuty_core/resources/localization/common.json`
- Game strings: `godot/data/localization.json`

## Audio and Feedback

- Game audio is now copied into the per-game `godot/audio` root and tracked through `godot/data/asset_manifest.json`
- Current runner cues use per-game runtime copies of vetted CC0 and internal original assets
- Procedural loop music now runs from `godot/audio/meme-dash-arena/meme_loop.wav`
- `dash_world_event` now adds three internal-original event skyline stingers; `86` generated stages use this cue at stage start, and world reward clears route through it instead of sharing the generic clear sting
- All `360` stages expose lesson text and route-goal copy through the same localization pipeline as the HUD and result card
- Stage selector labels now also expose route-goal badges across the full authored campaign
- Menu preview now also shows per-world reward progress and locked/unlocked skin-emote prizes
- Menu detail block also surfaces the currently active cosmetic pair and the next world reward target
- The current visual pass now adds world-based skyline themes, lane glow, road decals, themed progress bars, costume-based runner palettes, metadata-driven landmark runway gates, a route objective beacon layer, a six-family world event skyline layer, a finish-tunnel ring layer, a six-family finish celebration reward trail, six-family obstacle prop rigs, six-family route crowd side props, six-family route beat/pulse rhythm dressing, a six-family rival lane showdown layer, and a six-family runner hero fever layer
- Result feedback currently combines:
- screen flash
- localized result card
- contextual SFX triggers

## Premium Visual Upgrade Status

- Uses the shared `premium_canvas.gd` helper.
- Runner backdrop now has gradient sky, radial glow, light beams, fine noise, skyline depth, road grid texture, neon side rails, and vignette.
- Coins, blockers, arches, and the player now draw with stronger shadows, outlines, and glow so screenshots no longer read as plain rectangles.
- Runner draw now uses the internal production atlas as state-driven run/jump/slide/tempo frame stacks with afterimages, boost pips, and skin-tinted glow.
- Coins, hurdles, arches, and blockers now carry atlas-backed animation family metadata, danger/reward tiers, variant cells, silhouette underlays, and family decals.
- Route tempo and lane-pressure systems are tied to score/reward feedback rather than being only decorative.
- Route backgrounds now derive landmark profiles from world, chunk, mutator, and setpiece metadata, drawing six possible runway families plus finish-tunnel rings; gameplay smoke verifies `world_landmark_runway_sample` across `54` stage profiles.
- Finish celebration profiles now derive six reward-trail families from world position, mutators, chunk pressure, and setpiece metadata: confetti cannon, coin parade, holo podium, mutator fireworks, perfect-route carpet, and world-reward float.
- Gameplay smoke now verifies `finish_celebration_profile_sample`; the latest run covered `72` stage profiles, `6` families, `824` reward nodes, `max_banner_count: 10`, and `max_trail_nodes: 16`.
- Obstacle prop rig profiles derive six route-equipment families from world, mutators, entity type, danger, reward tier, lane, and stage metadata: coin billboard, slide gate rig, jump pad rig, blocker wall rig, mutator warning rig, and world billboard rig.
- Gameplay smoke now verifies `obstacle_prop_rig_profile_sample`; the latest run covered `480` entity profiles, all `6` rig families, `5510` total rig nodes, `max_badge_count: 6`, `418` mutator profiles, and `44` world billboard profiles.
- Route crowd side-prop profiles derive six spectator/signage families from world, theme, chunk, setpiece, mutator, route pressure, and stage-position metadata: crowd wave, streamer booth, drone cam, side vendor, checkpoint fans, and mutator warning crowd.
- Gameplay smoke now verifies `route_crowd_side_prop_sample`; the latest run covered `120` stage profiles, all `6` crowd/side-prop families, `2086` total props, `3314` spectators, `max_sign_count: 8`, `105` mutator profiles, and all `6` current world groups.
- Route beat/pulse profiles derive six rhythm families from world, music cue, audio layer/event metadata, chunk, setpiece, mutator count, route pressure, tempo points, near-miss chain, and finish focus: bass lanes, coin hi-hat, slide snare, jump clap, mutator alarm, and finish riser.
- Gameplay smoke now verifies `route_beat_pulse_sample`; the latest run covered `120` stage profiles, all `6` beat families, `3069` total rhythm nodes, `1255` bands, `max_tick_count: 15`, `105` mutator profiles, `24` finish profiles, all `6` current world groups, and the active `meme_loop` cue.
- Rival lane showdown profiles derive six competitive route families from world, chunk, setpiece, target tokens, target duration, mutator count, route pressure, combo focus, near-miss focus, and finish focus: ghost rival, coin chaser, slide duelist, jump showoff, mutator glitch rival, and finish sprint pack.
- Gameplay smoke now verifies `rival_lane_showdown_sample`; the latest run covered `120` stage profiles, all `6` rival families, `2646` rival nodes, `1496` route gates, `max_afterimage_count: 11`, `52` combo profiles, `105` mutator profiles, `40` finish profiles, `119` near-miss profiles, all `3` lanes, and all `6` current world groups.
- Runner hero fever profiles derive six player-centered intensity families from world, chunk, setpiece, target tokens, mutators, route pressure, tempo points, near-miss chain, slide focus, coin focus, and finish focus: tempo fever, near-miss flare, mutator shield, coin magnet, slide comet, and finish overdrive.
- Gameplay smoke now verifies `runner_hero_fever_sample`; the latest run covered `120` stage profiles, all `6` hero fever families, `2840` total fever nodes, `1133` fever rings, `max_afterimage_count: 12`, `52` coin profiles, `40` finish profiles, `105` mutator profiles, `119` near-miss profiles, `40` slide profiles, `40` tempo profiles, and all `6` current world groups.
- World event skyline profiles derive six stage-atmosphere families from world, chunk, setpiece, target tokens, mutators, route pressure, finish pressure, and speed focus: sticker storm front, glitch train surge, coin meteor shower, mutator billboard takeover, finish firework skyline, and royal drone parade.
- Gameplay smoke now verifies `world_event_skyline_sample`; the latest run covered `120` stage profiles, all `6` world-event families, `4551` total nodes, `1215` skyline pieces, `1868` weather/event pieces, `max_billboards: 9`, `max_drones: 8`, `52` coin profiles, `105` mutator profiles, `24` finish profiles, `40` royal profiles, `118` speed profiles, and all `6` current world groups.
- The world-event skyline now also draws `dash_world_event` audio-visual signatures: skyline pulse arcs, cue meter bars, and event-synced glow intensity tied to stage audio metadata.
- Route objective beacons now draw goal rails, token pips, mutator warning spires, and finish arcs from live route target/progress data so store captures and gameplay reads have an obvious destination beyond HUD text.
- Objective momentum now adds next-token arrow ribbons, milestone badges, atlas cue chips, and a bottom progress rail from live token/progress data.
- The latest objective-momentum gameplay smoke passed `17` Meme steps in `1.068s` as part of the four-game `objective_momentum_runtime_final` run.
- Objective interaction guidance now scans upcoming live/preview route entities and draws next-target magnet traces, lane anchors, target rings, reward coin cues, hazard crosses, and atlas chips around the practical next action.
- The latest objective-interaction gameplay smoke passed `17` Meme steps in `1.035s` as part of the four-game `objective_interaction_runtime` run.
- Runner reaction forecasts now add a second decision-readability layer: the nearest live/preview entity drives jump arcs for hurdles, slide strips for arches, safe-lane blocker cues, magnet reward trails, target arrows, and atlas chips around the runner.
- The latest state-readability gameplay smoke passed `17` Meme steps in `1.046s` as part of the four-game `state_readability_runtime_v2` run after an explicit `float` type fix for blocker lane guide positions.
- Runner action commitment now turns the nearest route cue into distance-driven timing pips, a commit meter, jump/slide/dodge/align/hold/reward ghost poses, lane footprints, magnet trails, and action atlas chips.
- The focused `action_choreography_runtime` gameplay smoke passed `17` Meme steps in `1.031s`.
- Contact consequence now extends the runner silhouette after real events: near misses add counterbalance limbs and recovering feet, pickups add a hand-to-reward transfer, and fail pulses add a multi-frame tumble plus impact cracks.
- Articulated identity now adds shoulder/elbow/hand and hip/knee/foot chains, outlined joints, shoe soles, grounded contact streaks, and distinct geometry for all seven current runner skins.
- The focused `articulated_identity_runtime` smoke passed `17` Meme gameplay steps in `0.946s` after all anatomy branches were added.
- World physicality now gives all six route themes distinct moving track materials, live obstacle pressure/deformation silhouettes, and near-camera rail, flag, beacon, and wheel props tied to route progress.
- The focused `world_physicality_runtime_final` smoke passed `17` Meme gameplay steps in `1.045s`.
- Expressive follow-through now gives pickups a reward-focused gaze/smile, near misses a squint/helmet recoil, and fail recovery a damaged-visor/head-trail response tied to live event timers.
- The focused `expressive_followthrough_runtime_final` smoke passed `17` Meme steps in `1.032s` after correcting the player-draw function boundary and fail-trail indentation.
- Weather/population now adds six theme-specific particle behaviors, live track reflections and foot splash, plus parallax route spectators with animated cheering.
- The focused `weather_population_faces_runtime_final` smoke passed `17` Meme steps in `1.049s`.
