# Chaos Street Arena

## Public Title

- `Chaos Street Arena`

## Concept

Compact sandbox brawler focused on funny chaos, breakable props, reactive NPCs, and replayable mission-based maps.

## Structure Target

- `18` sandbox maps
- `20` missions per map
- `360` total missions

## Vertical Slice Target

- `1` map
- `5` missions
- basic brawling
- simple throw system
- breakable props
- reactive NPCs
- chaos-score mission goals
- zone-style costume rewards
- runtime language toggle: `English` / `Turkish`

## Localization Target

- `English`
- `Turkish`
- Shared localization architecture will reuse `shared/godot/umuty_core/autoload/locale_bus.gd`
- The active Godot project now ships with the same `common.json` + per-game `localization.json` split used by the other Umuty games

## Godot Project

- `godot/project.godot`
- `godot/scenes/main.tscn`
- `godot/scripts/main.gd`
- `godot/data/game_config.json`
- `godot/data/stages.json`
- `godot/data/localization.json`
- `godot/data/content_catalog.json`
- `godot/data/asset_manifest.json`

The current gameplay slice includes:

- top-down sandbox brawling
- punch, kick, grab, and throw interactions
- on-screen mobile controls for the play state:
- left-side touch move pad with live direction nub
- right-side punch, kick, and grab/throw action buttons
- desktop mouse drag can emulate the touch pad during local tuning
- touch action buttons dim during cooldown and switch `GRAB` to `THROW` while carrying a prop
- nearby grabbable props now pulse-highlight in the arena so mobile pickup intent is easier to read
- touch controls, menu controls, and the result card now relayout from the live viewport so different screen sizes stay safer
- touch pad now uses a softer deadzone/smoothing pass and attack buttons show mini cooldown fill bars
- punch and kick now support a short attack buffer window so near-ready taps are less likely to be wasted on mobile
- queued attack taps now keep the matching button visually primed until the buffered strike fires
- the in-game mobile flow now includes a real `pause / resume / exit` overlay with keyboard `Esc/P` support
- the pause overlay now includes `restart` and the mission auto-pauses on focus loss or application pause
- the pause overlay now includes persistent quick toggles for `SFX` and `screen shake`
- each mission now opens with a short `Ready / Go` freeze so touch players get a cleaner start window
- the game now shows runtime briefing notices for mission start, escape unlock, and critical low-HP moments
- boss missions now draw an extra focus ring and guide line so the target stays easier to read in chaos
- the 3D sandbox now draws combat telegraphs for boss slams, throw lanes, guard lunges, referee zones, panic wakes, and close attack arcs
- the result card now reports best-score delta plus prop/NPC performance stats instead of only generic flavor text
- breakable props
- reactive NPC states
- stronger NPC personality splits:
- panickers flee
- runners try to escape and reduce chaos if they leave
- hype NPCs can feed extra chaos score while cheering
- guards strafe and pressure the player when hostile
- six runtime-safe mission types across the generated `360` mission set
- mission-specific hazard layer:
- blast barrel
- security beam
- hype speaker
- alarm pulse
- spill zone
- shockwave pad
- map-specific arena dressing for all `18` maps through code-driven floor theming and fallback palette safety
- stage-side theme metadata now also carries `theme_id`, `setpiece_style`, `lighting_mode`, and `music_cue`
- style score, medal save, and map-completion costume rewards
- combo chain meter with peak-combo tracking
- visible costume palette swaps on the player
- impact-ring feedback for hits and destruction
- bilingual hazard labels in menu preview and in-play detail text
- live hazard threat countdown in the in-play HUD
- warning telegraphs before hazard activations
- lightweight screen-shake for hits, breaks, and hazard spikes
- result card overlay for clear/fail readability
- repo-owned procedural audio cues linked from the shared `audio/` pipeline
- procedural loop music now runs from `audio/rendered/chaos-street-arena/chaos_loop.wav`
- prop silhouettes now differ more strongly by type and NPC silhouettes now read more clearly by archetype
- the real 3D sandbox now includes a persistent arena dressing mesh layer with floor tiles, side bleachers, crowd cards, poster stacks, trusses, drop lights, gates, gate signs, and accent lights
- 3D arena dressing animates with runtime intensity so crowd cards, trusses, lights, gate signs, and poster stacks react to action instead of staying static
- the real 3D sandbox now includes a six-family district skyline/depth mesh layer for neon shopfronts, rooftop billboards, scaffold towers, overpass lanes, fire escape stacks, and crowd balconies
- 3D district skyline meshes derive from map, mission type, hazard type, setpiece intensity, live sandbox pressure, combo count, destroyed props, defeated NPCs, and mission time
- mission-specific 3D setpiece families now reshape the sandbox for destruction, brawl, combo, survive, escape, and boss missions using repo-authored primitive mesh pools
- active 3D props now carry child-detail meshes for trim, badges, handles, and damage slashes; active 3D NPCs now carry head, state-ring, role-badge, and accessory meshes tied to archetype and state
- active 3D NPC/boss attack states now emit reusable combat telegraph meshes tied to archetype, state, cooldown, urgency, range, and player distance
- active 3D NPCs now carry action rig meshes for panic scramble, runner dash, hype cheer, guard block, thrower windup, and boss power poses
- active 3D NPC/boss attack phases now emit a separate trail/VFX mesh layer for boss ground slams, thrower wind trails, guard dash afterimages, referee warning bursts, panic speed wakes, and hype combo pulses
- the real 3D sandbox now includes a mission-linked interactable setpiece pool for traffic vans, stunt ramps, breakaway kiosks, hazard generators, escape bus stops, and boss limos
- the real 3D sandbox now includes a six-family city traffic/playground motion pool for patrol carts, delivery scooters, stunt taxis, crowd buses, drone billboards, and escape copters
- the real 3D sandbox now includes a mission-phase hazard pool for boss shock rings, escape blockades, combo booster lanes, survival alarm grids, destruction crack paths, and crowd pressure walls
- the real 3D sandbox now includes a six-family sandbox encounter director pool for raid van corridors, combo ring parties, hazard pylon fields, escape funnels, boss spotlight cages, and crowd swarm waves
- the real 3D sandbox now includes a six-family traversal/verticality route pool for rooftop ramp chains, alley wallrun lanes, overpass jump routes, zipline escape paths, boss balcony rings, and combo stair spirals
- `chaos_traversal` now adds three internal-original traversal/zipline stingers; `82` generated stages use this cue at stage start, and freeplay prop/preset traversal beats route through it so the 3D sandbox has a distinct movement sound separate from alarms and impacts
- the synced 3D player now carries an 8-part stunt/action rig for dash trails, strike windups, grab anchors, throw followthrough, hurt recovery, and combo victory poses
- boss missions now have low-health phase pressure: attack range, movement pressure, cooldown cadence, shake, and shock feedback intensify as boss health drops
- menu-only and play-only UI state split so touch controls stay hidden outside missions

## Working Status

This project is now in active implementation.
The design package in `docs/game-design/chaos-street-arena.md` has been converted into a working Godot skeleton and an expanding gameplay pass.

## Premium Visual Upgrade Status

- Uses the shared `premium_canvas.gd` helper.
- Arena now has gradient sky, radial lighting, light beams, fine noise, neon arena framing, floor grid texture, slanted floor accents, and vignette.
- Player, NPCs, and props now draw with contact shadows, stronger outlines, and action glows so the sandbox reads closer to a finished brawler instead of a debug scene.
- The 3D layer now has `73` visible repo-authored arena dressing nodes and `4` accent lights verified by Chaos gameplay smoke, making the sandbox read as a staged arena rather than a sparse test floor.
- The 3D sandbox now adds mission identity setpieces from a `30`-node reusable pool; the latest gameplay smoke recorded `20` visible mission setpieces on the freeplay step and a peak of `26` visible mission setpieces during the full run.
- Combat telegraphs are smoke-verified through `chaos3d_combat_telegraphs_visible`; the latest pass recorded `16` visible telegraph meshes in freeplay, `18` peak in stress, and all `6` combat telegraph families in the sample.
- The latest entity-detail gameplay smoke recorded `30` visible prop detail meshes and `40` visible NPC detail meshes in the freeplay step, with peak run metrics of `39` prop detail meshes and `72` NPC detail meshes after action rigs were included.
- NPC action rigs are smoke-verified through `chaos3d_npc_action_rig_visible`; the latest pass recorded `20` visible action rig meshes in freeplay, `36` peak in stress, and all `6` action rig families across the sample.
- Attack phase trails are smoke-verified through `chaos3d_attack_phase_trails_visible`; the latest pass recorded `21` visible trail meshes in freeplay, `24` peak in stress/final metrics, and all `6` attack phase trail families across a `44`-node sample.
- Sandbox interactables are smoke-verified through `chaos3d_sandbox_interactables_visible`; the latest pass recorded `37` visible interactable meshes in freeplay, `46` peak in stress/final metrics, and all `6` interactable families across `120` sampled stages.
- City traffic/playground motion is smoke-verified through `chaos3d_city_traffic_visible`; the latest pass recorded `50` visible moving city/playground meshes in freeplay and all `6` traffic families across `120` sampled stages with `6076` sampled nodes, `40` flight profiles, `120` moving profiles, `20` boss profiles, and `20` escape profiles.
- Arena phase hazards are smoke-verified through `chaos3d_arena_phase_hazards_visible`; the latest pass recorded `46` visible phase hazard meshes in freeplay, `59` peak in stress/final metrics, and all `6` phase families across `120` sampled stages with `5376` sampled nodes.
- Sandbox encounter director is smoke-verified through `chaos3d_sandbox_encounter_visible`; the latest pass recorded `42` visible encounter meshes in freeplay and all `6` encounter families across `120` sampled stages with `4959` sampled nodes, all `6` mission types, `6` maps, `20` boss profiles, `20` escape profiles, `20` combo profiles, `120` hazard profiles, `20` crowd profiles, and `20` raid profiles.
- Player stunt rigs are smoke-verified through `chaos3d_player_stunt_rig_visible`; the latest pass recorded `8` visible player rig meshes in freeplay/stress and all `6` player pose families across a `55`-node sample with dash, strike, grab, throw, hurt, and combo focus coverage.
- Traversal audio-pulse meshes are now smoke-visible through `chaos3d_traversal_audio_pulses_visible`; the latest pass recorded `29` visible 3D pulse meshes alongside the `50` visible traversal route meshes, so `chaos_traversal` has a visual 3D signature instead of only an SFX trigger.
- Mission objective beacons are now smoke-visible through `chaos3d_objective_beacons_visible`; the latest pass recorded `37` visible objective meshes in freeplay and `44` peak in final metrics, with mission families for wreck targets, brawl focus lanes, combo score spires, survival timer rings, escape beams, and boss health crowns.
- Objective momentum is now smoke-visible through `chaos3d_objective_momentum_level`; the latest pass reached level `3` while driving milestone-based beacon height, scale, rotation, color, and emission inside the real 3D sandbox.
- Objective interaction cues are now smoke-visible through `chaos3d_objective_interaction_cues_visible`; the 3D sandbox owns a `36`-node cue pool that locks onto mission-specific props, NPCs, boss weakpoints, escape exits, survival hazards, and combo routes. The focused Chaos follow-up recorded `22` visible cues in freeplay and `25` peak/final cues.
- The latest objective-interaction gameplay smoke passed `8` Chaos steps in `15.163s` as part of the four-game `objective_interaction_runtime` run.
- Prop/NPC state readability now goes beyond basic detail meshes: active props add break shards and repair glints, while NPCs add action-family intent markers and emotion sparks tied to urgency, boss state, archetype, and live state.
- The latest state-readability gameplay smoke passed `8` Chaos steps in `15.205s` as part of the four-game `state_readability_runtime_v2` run; final metrics recorded `chaos3d_npc_detail_visible: 90` and `chaos3d_prop_detail_visible: 39`.
- Pooled 3D prop silhouettes now add rail/disc/beacon attachments for rolling, display, street, signal, soft, and crate families; pooled NPCs now add role tool/trail/core attachments driven by archetype, action family, urgency, state, and boss pressure.
- The focused `action_choreography_runtime` gameplay smoke passed `8` Chaos steps in `15.245s`; final metrics reached `chaos3d_prop_detail_visible: 78` and `chaos3d_npc_detail_visible: 112` while existing objective/action-rig metrics remained stable.
- Contact consequence now adds pooled `PropContactArc`, `PropContactCore`, `PropBreakoffPlate`, `NpcHitPlate`, `NpcHitSpark`, and `NpcRecoveryRing` meshes; live impact/hit timers, thrown state, damage ratio, health, archetype, and boss scale drive their 3D phase transforms.
- Articulated identity now adds pooled player head/shoulder/leg/foot/back-rig meshes, NPC shoulder/leg/foot meshes, and `PropMechanicLeft/Right/Panel` components whose transforms vary across rolling, display, street, signal, soft, and crate prop families.
- The focused `articulated_identity_runtime` smoke passed `8` Chaos steps in `15.225s`; visible prop details rose to `117` and NPC details to `166` while action/objective metrics stayed intact.
- World physicality now adds pooled three-piece 3D shells to every prop family, role/state-driven chest and shoulder armor plus grip hands to NPCs, and held-prop/attack-aware grip hands to the player without per-frame node allocation.
- The focused `world_physicality_runtime_final` smoke passed `8` Chaos steps in `15.214s`; visible prop/NPC detail reached `156`/`193` while action and objective metrics remained stable.
- Expressive follow-through now detaches prop shell panels at heavy damage, opens/offsets NPC armor from real health and hit recovery, and equips pooled player forearm braces for heavy carry, strike, throw, and hurt states.
- The focused `expressive_followthrough_runtime_final` smoke passed `8` Chaos steps in `15.255s`; prop/NPC details remained `156`/`193`, with action/objective pools stable.
- Facial readability now adds pooled player visor/eyes and NPC gaze/mouth pieces driven by carry, hurt, victory, panic, escape, hostile, cheer, urgency, hit recovery, and boss state.
- The focused `weather_population_faces_runtime_final` smoke passed `8` Chaos steps in `15.209s`; NPC detail rose to `220` while prop/action/objective pools stayed stable.

## Mobile Build Status

- Android debug export now succeeds through `godot --export-debug` and produces `godot/build/android/chaos-street-arena-debug.apk`
- Android smoke test now passes on the local `Pixel_3a_API_33_arm64-v8a` emulator when the project uses `gl_compatibility` on Android
- The current Android smoke proof covers:
- install succeeds with `adb install -r`
- launch succeeds through `com.godot.game.GodotAppLauncher`
- menu render succeeds in a headless emulator session
- logcat confirms the game now boots with `renderer: gl_compatibility`
- iOS project export now succeeds and creates `godot/build/ios/chaos-street-arena-ios.xcodeproj`
- Apple Silicon simulator launch is still blocked by the official Godot debug iOS template on this machine because the produced simulator `libgodot.a` is `x86_64`-only while local simulators are `arm64`
- A fallback `x86_64` simulator build can be produced from Xcode, but that binary cannot be installed onto the local `arm64` simulators
- The iOS export preset currently uses placeholder Team ID `ABCDE12XYZ` only to allow project export; replace it with the real Apple Team ID before device or store builds
