# Umuty Mega Production Roadmap

> **KÜNYE (2026-11-20) — BU BELGE TARİHSEL KAYITTIR (2026-05-18).**
> "Dört Umuty projesi" ifadesi emekli dört oyun içindir (meme-dash-arena, merge-shitpost-market,
> parkur-fail-simulator, chaos-street-arena; bugün `games/Eski/` altında). Bugün depoda ON BİR oyun var, hepsi
> `games/<slug>/` altında ayrı bir Godot projesi: aurora-2048 · bibo-bash · bibo-dash · bibo-market · bibo-tumble ·
> card-royale · ilmek · night-hunt · okey-classic · payanda · sudoku-mozaik (sayım: `ls games`, `Eski` hariç).
> Aşağıdaki "oyun başına 360 aşama", `LOG.md` ve `games/<slug>/godot/...` iddiaları yalnız o dört oyun için
> geçerliydi. Bugünkü giriş noktaları: `README.md` + `docs/KALAN_ISLER.md` (yalnız SON bölüm) + `docs/QA_TESTING.md`;
> kapılar `tools/qa/release_gate.py` ve `tools/qa/batarya.py`.

Date: 2026-05-18 21:29 +03

This document is the repo-level production contract for turning the four Umuty projects from playable skeletons into long-form, visually rich, mobile-ready games. It exists so a future agent does not treat the project as a small prototype or "close the open tasks" checklist.

## North Star

Umuty should ship four offline-first mobile games that feel like real products:

- `Meme Dash Arena`: a fast neon runner with campaign stages, mutators, collectible skins, and an optional endless mastery mode.
- `Merge Meme Market`: a tactile merge puzzle with district progression, item chains, shop upgrades, collection goals, and expressive feedback.
- `Parkour Fail Simulator`: a short-stage platform challenge with fail comedy, medals, ghosts, retry flow, and readable toy-city spectacle.
- `Chaos Street Arena`: a controlled 3D sandbox brawler with breakable props, NPC archetypes, mission variants, arena dressing, bosses, and freeplay chaos. The 3D sandbox layer is an immediate store-ready requirement, not a later expansion.

The current implemented campaign target is now `360` stages or missions per game, for `1440` total primary playable entries across the four games. That number is a content spine, not a quality guarantee by itself: every generated entry still needs art, audio, reward, difficulty, and playtest passes before it can be treated as release-ready.

## Production Principles

- No cheap growth: adding stage count without new mechanics, visuals, rewards, audio, and playtest notes does not count as progress.
- No unsafe identity shortcuts: do not import real meme faces, brand logos, celebrity likenesses, copyrighted characters, song clips, social media screenshots, or unclear "no copyright" packs.
- Every asset must have provenance: repo path, source page if third-party, license status, generation/import date, and runtime use.
- Every major mutation must be logged in all affected `LOG.md` files with commands, files changed, reasoning, risks, and next step.
- Every game must remain bilingual in English and Turkish. New UI text needs `en` and `tr` keys in the same change.
- Every screen must have foreground, midground, background, light, texture, and motion before being considered screenshot-ready.
- Every content milestone must pass `python3 scripts/validate_repo.py` before being treated as stable.

## Current Production Deltas

2026-06-16 four-game objective momentum update:

- Extended the objective beacon work into a live momentum/readability pass so goals now react to progress and point the player toward the next useful action.
- Meme Dash Arena now draws a next-token arrow ribbon, milestone badges, atlas cue chips, and a bottom progress rail derived from `collected_tokens`, route goal count, world id, and route progress.
- Merge Meme Market now draws board-cell route arrows, a target ghost item, progress stamps, and a board-bottom progress rail derived from the active objective cells, goal type, target tier, and live goal progress.
- Parkour Fail Simulator now draws split gates, speed streaks, checkpoint/fake-finish/finish focus lensing, and a course progress rail derived from player route position, danger, medal state, checkpoint state, and fake-finish state.
- Chaos Street Arena now drives 3D objective beacon height, scale, rotation, color, and emission from mission progress milestones, live pressure, boss phase, and next milestone ratio.
- Chaos smoke now records `chaos3d_objective_momentum_level`; the final focused run reached level `3` while preserving `44` visible 3D objective beacon meshes.
- The first 2D gameplay wrapper attempts timed out at `0` steps because new draw calls had GDScript indentation regressions; direct Godot probing exposed the parse issue, the affected draw blocks were re-aligned, and the final all-game run passed.
- Focused all-game validation for this block passed: scene smoke passed all four games, and gameplay smoke passed Meme `17`, Merge `18`, Parkour `20`, and Chaos `8` steps under `objective_momentum_runtime_final`.
- This pass remains repo-authored and copyright safe: no competitor screenshots, UI, marker packs, 3D models, marketplace assets, branded material, or unclear no-copyright packs were imported.
- Next production leap is authored animation/icon/sprite density around these objective systems, live capture review of dense overlaps, and physical device performance evidence.

2026-06-16 four-game objective readability update:

- Added a new objective/readability beacon pass across all four games so active goals are visible inside the play space, not only in HUD cards or result text.
- Meme Dash Arena now draws route objective gate rails, target-token pips, mutator warning spires, and finish arcs from live route goal/progress data.
- Merge Meme Market now draws board objective rings, target tier pips, objective cell badges, and ticket strips for target-item, rush-order, move-limit, economy, and locked-slot goals.
- Parkour Fail Simulator now draws medal pace pips, checkpoint rings, fake-finish warning bursts, and finish arcs directly over the 2.5D stunt course.
- Chaos Street Arena now owns a reusable `44`-node 3D mission objective beacon mesh pool inside the real sandbox `SubViewport`, covering wreck target locks, brawl focus lanes, combo score spires, survival timer rings, escape exit beams, and boss health crowns.
- Chaos runtime metrics now record `chaos3d_objective_beacons_visible`; the final gameplay smoke showed `37` visible objective meshes during freeplay and `44` peak in final metrics.
- Focused all-game validation for this production block passed: scene smoke passed all four games, and gameplay smoke passed Meme `17`, Merge `18`, Parkour `20`, and Chaos `8` steps under `objective_beacon_runtime_final`.
- This pass uses repo-authored runtime drawing and Godot primitive meshes only; no competitor screenshots, marketplace models, branded assets, copyrighted characters, or unclear no-copyright packs were imported.
- Next production leap is not another test sweep: add authored pose/icon/sprite density for the same objective systems, capture dense live screenshots, and tune mobile readability/performance on device.

2026-06-15 four-game production audio update:

- Added four new internal-original SFX cue families aligned with the newest production layers: Meme `dash_world_event`, Merge `merge_event_booth`, Parkour `parkour_venue`, and Chaos `chaos_traversal`.
- Extended `scripts/generate_sfx_variants.py` with event, booth, venue, and traversal synthesis profiles, then generated `12` new WAV variants plus source/provenance JSON and per-game manifest entries.
- Rebalanced stage audio direction metadata through `scripts/enrich_audio_direction_metadata.py`; all `1440` generated stages now have refreshed bilingual EN/TR audio cards, with the new cue families assigned to Meme `86`, Merge `91`, Parkour `68`, and Chaos `82` stage starts.
- Runtime routing now connects the new cues to world-event reward beats, megabooth/shop/rush-order moments, checkpoint/fake-finish venue beats, and Chaos sandbox traversal/freeplay spawns.
- Added audio-visual signature layers for those cues: Meme skyline pulse arcs/meter bars, Merge megabooth chime waves/speaker panels, Parkour venue broadcast rings/signal towers, and a real Chaos 3D traversal audio-pulse mesh pool.
- Chaos gameplay smoke now records `chaos3d_traversal_audio_pulses_visible: 29` alongside `chaos3d_sandbox_traversal_visible: 50`; the first Chaos gameplay attempt caught a `TorusMesh.sides` property error and the pulse mesh was stabilized by switching to mobile-safe thin `CylinderMesh` disks before the final pass.
- Focused scene and gameplay smoke passed after the audio pass: Meme `17/17`, Merge `18/18`, Parkour `20/20`, and Chaos `8/8` gameplay steps.
- This strengthens action/reward readability without importing competitor sounds, copyrighted music, marketplace SFX, or unclear no-copyright packs.
- Next audio leap is physical phone speaker loudness tuning, longer repetition/cadence playtests, and adding richer adaptive loop layers once the current cue identities survive mobile review.

2026-06-15 Merge Meme Market update:

- Added six-family item evolution showroom profiles for receipt upgrade wall, snack taste tower, coupon prism path, cart showroom lane, gem vault display, and crate reveal stage collectible displays.
- Runtime drawing now adds showroom frame lanes, spotlight beams, tier podiums, upgrade receipts, snack stacks, coupon prisms, cart bodies, vault rings, crate reveal curtains, atlas cells, badges, and premium coins around the live merge board.
- Showroom profiles derive from goal type, rush orders, target tier, district id, stage position, storefront restoration, live goal progress, and atlas seed.
- Gameplay smoke now verifies `item_evolution_showroom_sample`; the latest detailed report covered `144` stage profiles, all `6` showroom families, `6495` total showroom nodes, `1193` badges, `max_spotlights: 8`, `115` premium profiles, `144` rush profiles, `42` reward profiles, `87` vault profiles, `36` crate profiles, `36` coupon profiles, all `5` goal types, and all `8` current district groups.
- Added six-family district event megabooth profiles for coupon popup stage, rush flash queue, premium case auction, restock crate fair, combo tasting table, and district billboard festival shop events.
- Runtime drawing now adds board-frame event booths, shoppers, spotlights, signs, product badges, coupon cards, rush stripes, premium auction cases, restock crates, combo tasting samples, festival billboards, atlas cells, and coin beats around the live merge board.
- Event megabooth profiles derive from goal type, rush orders, target tier, district id, stage position, storefront restoration, live goal progress, combo state, and atlas seed.
- Gameplay smoke now verifies `district_event_megabooth_sample`; the latest detailed report covered `144` stage profiles, all `6` event families, `7181` event nodes, `951` booths, `3059` shoppers, `max_sign_count: 11`, `max_spotlights: 9`, `144` rush profiles, `85` premium profiles, `57` restock profiles, `36` combo profiles, `54` coupon profiles, `42` district profiles, all `5` goal types, and all `8` current district groups.
- This pushes Merge away from flat board-grid presentation toward collectible product-showroom readability while staying repo-owned and copyright safe.
- Next Merge production leap is district-specific item naming and album pages, richer merge/order/showroom/event audio cadence, long natural-pair solver runs, dense screenshot review for showroom/megabooth/parade/customer/counter overlap, and physical Android FPS/RAM evidence.

2026-06-15 Chaos Street Arena update:

- Added a reusable `42`-node 3D sandbox encounter director layer for raid van corridor, combo ring party, hazard pylon field, escape funnel, boss spotlight cage, and crowd swarm wave mission staging.
- Runtime sync now derives encounter family, node count, anchor, position, rotation, scale, color, emission, boss phase, and live pressure from mission type, hazard type, map, setpiece intensity, active props/NPCs/hazards, destroyed props, defeated NPCs, combo count, player position, boss position, exit pressure, and mission time.
- Gameplay smoke now verifies `chaos3d_sandbox_encounter_visible`; the latest detailed report showed `42` visible encounter meshes in freeplay and all `6` encounter families across `120` sampled stages with `4959` total sampled nodes, all `6` mission types, `6` maps, `20` boss profiles, `20` escape profiles, `20` combo profiles, `120` hazard profiles, `20` crowd profiles, and `20` raid profiles.
- Stabilized a new GDScript parse regression caused by using a missing `_wrap_index` helper in Chaos; replaced it with local modulo family selection and confirmed the official Chaos gameplay smoke returned to `8/8`.
- Added a reusable `50`-node 3D sandbox traversal/verticality route layer for rooftop ramp chain, alley wallrun lane, overpass jump route, zipline escape path, boss balcony ring, and combo stair spiral path readability.
- Runtime sync now derives traversal family, node count, anchor, elevated route position, rotation, scale, color, emission, boss phase, and live pressure from mission type, hazard type, map, setpiece intensity, active props/NPCs/hazards, destroyed props, defeated NPCs, combo count, player position, boss position, exit pressure, and mission time.
- Gameplay smoke now verifies `chaos3d_sandbox_traversal_visible`; the latest detailed report showed `46` visible traversal meshes in freeplay and all `6` traversal families across `120` sampled stages with `5420` total sampled nodes, all `6` mission types, `6` maps, `20` boss profiles, `20` escape profiles, `20` combo profiles, `120` hazard profiles, `20` wallrun profiles, and `20` ramp profiles.
- This makes the 3D sandbox read more like a staged playable encounter instead of isolated moving props while staying repo-owned and copyright safe.
- Next Chaos production leap is longer 3D traversal/combat stress coverage, direct visual capture review of overlapping encounter/traversal/traffic/phase hazards, richer boss-phase physical interactions, stronger encounter/traversal-specific audio cues, and physical Android FPS/RAM evidence.

2026-06-15 Meme Dash Arena update:

- Added six-family world event skyline profiles for sticker storm front, glitch train surge, coin meteor shower, mutator billboard takeover, finish firework skyline, and royal drone parade route atmosphere.
- Runtime drawing now adds stage-reactive skyline towers, drifting sticker/event cards, glitch train cars, coin meteor streaks, mutator takeover panels, finish fireworks, holographic billboards, drones, atlas cells, and skyline glow behind the 2.5D runner route.
- World event profiles derive from world id, stage position, chunk profile, setpiece pattern, theme, target tokens, mutator count, route pressure, setpiece intensity, finish pressure, speed focus, and atlas seed.
- Gameplay smoke now verifies `world_event_skyline_sample`; the latest detailed report covered `120` stage profiles, all `6` world-event families, `4551` total nodes, `1215` skyline pieces, `1868` weather/event pieces, `max_billboards: 9`, `max_drones: 8`, `52` coin profiles, `105` mutator profiles, `24` finish profiles, `40` royal profiles, `118` speed profiles, and all `6` current world groups.
- This gives Meme a more active modern runner backdrop while staying repo-owned and copyright safe.
- Next Meme production leap is longer mutator-specific traversal coverage, direct screenshot review of dense skyline/crowd/beat/rival/hero layers, stronger world-event audio cue variants, and physical Android FPS/RAM evidence.

2026-06-15 Parkour Fail Simulator update:

- Added six-family course machinery profiles for swing crane, rotor bar, safety net, bounce lift, fakeout gate, and medal laser obstacle-course equipment.
- Runtime drawing now adds mast rigs, crane arms, swinging hooks, rotor blades, safety nets, fakeout gates, bounce lift pistons, medal lasers, route beams, atlas badges, and danger/medal color treatment over the 2.5D course.
- Machinery profiles derive from stage position, obstacle pack, checkpoint state, fake-finish state, medal focus, danger level, setpiece pattern, setpiece intensity, zone, and theme metadata.
- Gameplay smoke now verifies `course_machinery_visual_sample`; the latest detailed report covered `120` stage profiles, all `6` machinery families, `4032` total machinery nodes, `464` rotors, `459` crane hooks, `51` safety profiles, `10` bounce lift profiles, `53` fakeout profiles, `53` medal profiles, `110` danger profiles, and all `6` current zone groups.
- Added six-family stunt venue diorama profiles for rooftop chase blocks, billboard canyons, factory air rigs, sketch mural towers, metro signal tunnels, and finale skyline stages.
- Runtime drawing now adds stage-reactive parallax trusses, course landmark blocks, holo billboards, factory ducts/fans, mural strokes, metro signals, finale spotlights, crowd decks, checkpoint beacons, fakeout burst tape, atlas badges, and perspective rails behind the active obstacle course.
- Stunt venue profiles derive from zone, theme, stage position, obstacle pack, checkpoint state, fake-finish state, medal focus, danger level, setpiece pattern, setpiece intensity, and atlas seed.
- Gameplay smoke now verifies `stunt_venue_diorama_visual_sample`; the latest detailed report covered `120` stage profiles, all `6` venue families, `5204` total diorama nodes, `1134` landmarks, `1062` trusses, `max_sign_count: 11`, `46` checkpoint profiles, `53` fakeout profiles, `53` medal profiles, `110` danger profiles, all `6` sampled obstacle packs, and all `6` current zone groups.
- Next Parkour production leap is live readability review for dense venue/machinery/replay/ghost/broadcast scenes, stronger fail/near-miss audio cadence, longer medal-speed traversal, and physical Android FPS/RAM evidence.

2026-06-14 Parkour Fail Simulator previous update:

- Added deterministic finish festival profiles derived from zone, obstacle pack, setpiece pattern, setpiece intensity, checkpoint state, fake-finish state, and medal targets.
- Runtime drawing now adds six finish families: medal arch, camera flash, checkpoint crowd, fakeout tape, skyline podium, and stunt lights.
- The finish area now includes festival banners, medal pips, atlas badges, spotlight/spark effects, fakeout tape treatment, podium blocks, and family-specific gate decoration.
- Gameplay smoke now verifies `finish_festival_visual_sample`; the latest detailed report covered `60` stage profiles, `6` families, `416` total gates, `15` fakeout profiles, and `medal_peak: 3`.
- Added deterministic fail impact profiles for dust plume, sign slap, foam crash, glass ping, checkpoint rewind, and fakeout snap families.
- Runtime fail feedback now draws family-specific debris, skids, rings, foam pads, glass shards, tape snaps, checkpoint rewind arrows, sign boards, atlas decals, and persistent impact pips on fail gallery cards.
- Gameplay smoke now verifies `fail_impact_visual_sample`; the latest detailed report covered `96` stage profiles, all `6` fail impact families, `2793` total impact nodes, `max_debris: 15`, `35` checkpoint profiles, `42` fakeout profiles, and all `4` fail styles.
- Added six-family course broadcast/crowd profiles for crowd wave, camera drone, safety crew, medal jury, fakeout signage, and checkpoint marshals.
- Runtime drawing now adds spectator rows, holo boards, drone cameras, safety crew, jury tables, fakeout tape boards, checkpoint flags/marshals, atlas badges, and course-side broadcast props around the 2.5D route.
- Gameplay smoke now verifies `course_broadcast_visual_sample`; the latest detailed report covered `120` stage profiles, all `6` broadcast families, `2076` props, `3776` spectators, `max_sign_count: 9`, `46` checkpoint profiles, `53` fakeout profiles, `46` medal profiles, and all `6` current zone groups.
- Added six-family medal pace/rival ghost profiles for bronze shadow, silver split, gold sprint, checkpoint echo, fakeout decoy, and danger pacer route guidance.
- Runtime drawing now adds translucent rival runners, pace ribbons, split marker beams, checkpoint echo rings, fakeout decoy slashes, gold medal pips, danger pacer arcs, and atlas badges over the 2.5D obstacle route.
- Gameplay smoke now verifies `medal_pace_ghost_visual_sample`; the latest detailed report covered `120` stage profiles, all `6` ghost families, `7525` total ghost nodes, `max_split_markers: 10`, `46` checkpoint profiles, `53` fakeout profiles, `53` medal profiles, `120` danger profiles, and all `6` current zone groups.
- Added six-family stunt camera/replay profiles for drone follow, slowmo panel, checkpoint lens, fakeout rewind, medal chrono, and danger zoom route framing.
- Runtime drawing now adds replay-strip timelines, camera frame cards, drone silhouettes, prop arcs, follow lines, lens arcs, checkpoint bars, fakeout rewind slashes, medal chrono pips, danger zoom boxes, and atlas badges over the 2.5D obstacle route.
- Gameplay smoke now verifies `stunt_camera_replay_visual_sample`; the latest detailed report covered `120` stage profiles, all `6` replay families, `2545` total camera/replay nodes, `1024` replay frames, `max_drone_count: 6`, `46` checkpoint profiles, `53` fakeout profiles, `53` medal profiles, `110` danger profiles, and all `6` current zone groups.
- This gives Parkour stronger finish-line, medal, fail-result, course-side show, rival-pace, and replay-camera readability while staying repo-owned and copyright safe.
- Next Parkour production leap is live stunt-camera replay readability, stronger fail/near-miss audio cadence, screenshot review of dense replay/ghost/broadcast scenes, and physical Android FPS/RAM evidence.

2026-06-14 Meme Dash Arena update:

- Added metadata-driven route landmark profiles derived from world, theme, chunk profile, mutators, setpiece pattern, and setpiece intensity.
- Runtime drawing now adds six route landmark families: holo arcade, coin carnival, slide terminal, jump signal, blockade stack, and royal finish.
- The active runner route now includes perspective runway gates, side landmark modules, atlas badges, glow/motion treatment, and finish-tunnel rings tied to stage progress and world tier.
- Gameplay smoke now verifies `world_landmark_runway_sample`; the latest detailed report covered `54` stage profiles, `6` families, `619` total gates, `max_tier: 6`, and `max_finish_bias: 0.595`.
- This moves Meme closer to modern runner screenshots by giving the route an authored destination and world silhouette while staying repo-owned and copyright safe.
- Added six-family finish celebration profiles and reward-trail drawing for confetti cannon, coin parade, holo podium, mutator fireworks, perfect-route carpet, and world-reward float scenes.
- Gameplay smoke now verifies `finish_celebration_profile_sample`; the latest detailed report covered `72` stage profiles, all `6` finish families, `824` total reward nodes, `max_banner_count: 10`, and `max_trail_nodes: 16`.
- Added six-family obstacle prop rig profiles for coin billboard, slide gate rig, jump pad rig, blocker wall rig, mutator warning rig, and world billboard rig route equipment.
- Runtime drawing now adds rig boards, rails, hinges, springs, warning nodes, side slabs, bolts, world flags, atlas badges, and badge pips around live and preview route entities.
- Gameplay smoke now verifies `obstacle_prop_rig_profile_sample`; the latest detailed report covered `480` entity profiles, all `6` rig families, `5510` total rig nodes, `max_badge_count: 6`, `418` mutator profiles, and `44` world billboard profiles.
- Added six-family route crowd side-prop profiles for crowd wave, streamer booth, drone cam, side vendor, checkpoint fans, and mutator warning crowd route dressing.
- Runtime drawing now adds spectator rows, holo billboards, side vendors, drone cameras, streamer booths, warning crowd panels, checkpoint fan groups, atlas badges, and motion-synced signage around the 2.5D road.
- Gameplay smoke now verifies `route_crowd_side_prop_sample`; the latest detailed report covered `120` stage profiles, all `6` crowd/side-prop families, `2086` total props, `3314` spectators, `max_sign_count: 8`, `105` mutator profiles, and all `6` current world groups.
- Added six-family route beat/pulse profiles for bass lanes, coin hi-hat, slide snare, jump clap, mutator alarm, and finish riser rhythm dressing.
- Runtime drawing now adds beat bands, side ticks, pulse rings, coin ticks, slide bars, jump arcs, mutator alarm slashes, finish riser sparkles, and atlas cue badges around the 2.5D road.
- Gameplay smoke now verifies `route_beat_pulse_sample`; the latest detailed report covered `120` stage profiles, all `6` beat families, `3069` total rhythm nodes, `1255` bands, `max_tick_count: 15`, `105` mutator profiles, `24` finish profiles, all `6` current world groups, and the active `meme_loop` cue.
- Added six-family rival lane showdown profiles for ghost rival, coin chaser, slide duelist, jump showoff, mutator glitch rival, and finish sprint pack route drama.
- Runtime drawing now adds translucent rival runners, afterimage trails, route gates, combo coin pips, slide duel bars, jump arcs, mutator glitch panels, finish sprint sparkles, shadows, and atlas badges along the active and preview 2.5D lanes.
- Gameplay smoke now verifies `rival_lane_showdown_sample`; the latest detailed report covered `120` stage profiles, all `6` rival families, `2646` rival nodes, `1496` route gates, `max_afterimage_count: 11`, `52` combo profiles, `105` mutator profiles, `40` finish profiles, `119` near-miss profiles, all `3` lanes, and all `6` current world groups.
- Added six-family runner hero fever profiles for tempo fever, near-miss flare, mutator shield, coin magnet, slide comet, and finish overdrive around the live player silhouette.
- Runtime drawing now adds runner-centered fever auras, afterimages, pulse rings, mutator shield panels, coin pull lines, slide comet bars, finish overdrive sparkles, and atlas badges tied to active player position and route pressure.
- Gameplay smoke now verifies `runner_hero_fever_sample`; the latest detailed report covered `120` stage profiles, all `6` hero fever families, `2840` total fever nodes, `1133` fever rings, `max_afterimage_count: 12`, `52` coin profiles, `40` finish profiles, `105` mutator profiles, `119` near-miss profiles, `40` slide profiles, `40` tempo profiles, and all `6` current world groups.
- Next Meme production leap is longer mutator-specific traversal coverage, live screenshot review of dense route crowds/beat pulses/obstacle rigs/rival showdowns/hero fever, stronger route audio layering, and physical Android FPS/RAM evidence.

2026-06-14 Merge Meme Market update:

- Added deterministic customer avatar/order mood profiles derived from stage, district, goal type, order slot, target tier, progress, and fulfillment state.
- Runtime drawing now adds six internally original customer archetypes with richer portrait panels, archetype accessories, mood mouth states, target item badges, progress pips, urgency rings, and fulfilled-state sparkle.
- Gameplay smoke now verifies `customer_order_profile_sample`; the latest detailed report showed `profile_count: 5`, `5` archetypes, `4` moods, `avatar_cells: [19, 41, 35, 83, 84]`, `progress_peak: 0.55`, and `tier_peak: 4`.
- Added a six-family merge celebration layer for receipt rain, snack pop, coupon chain, cart surge, gem spark, and crate firework moments.
- Runtime drawing now ties merge/combo spectacle to the actual board cell with radial glow, comic burst, board-chain ribbons, spotlights, atlas badges, family-specific particles, and tier pips.
- Gameplay smoke now verifies `merge_celebration_profile_sample`; the latest detailed report covered `144` profiles, all `6` families, `2511` particles, `789` ribbons, `96` combo profiles, `129` premium profiles, and `max_spotlights: 6`.
- Added a six-family district market shelf ambience layer for receipt wall, snack stack, coupon carousel, cart lane, gem case, and crate loading storefront scenes.
- Runtime drawing now adds shelf rows, product props, signage, premium glass cases, cart lanes, coupon carousel cards, crate pallets, gem sparkles, receipt strips, and atlas-backed shelf badges inside the district storefront diorama.
- Gameplay smoke now verifies `market_shelf_ambience_sample`; the latest detailed report covered `144` stage profiles, all `6` shelf ambience families, `2641` props, `513` signs, `429` premium cases, all `5` goal types, all `6` shelf styles, and `8` districts.
- Added a six-family order fulfillment counter layer for checkout scan, rush bag lane, delivery scooter, VIP counter, recipe spotlight, and district reward counter service lanes.
- Runtime drawing now adds checkout belts, order props, ticket strips, badges, rush bags, scooter wheels, VIP sparkles, recipe arcs, and reward-counter frames in the counter band below the board.
- Gameplay smoke now verifies `order_fulfillment_counter_sample`; the latest detailed report covered `144` stage profiles, all `6` fulfillment families, `2084` props, `634` tickets, `max_badges: 7`, `144` rush profiles, `7` reward profiles, `95` recipe profiles, all `5` goal types, and all `8` districts.
- Added a six-family item-chain showcase layer for receipt starter chain, snack upgrade path, coupon combo ladder, cart delivery route, premium gem track, and crate unlock stack board routes.
- Runtime drawing now adds chain paths, route nodes, family-specific receipts/snacks/coupons/carts/gems/crates, badge pips, atlas cells, tier sparkles, and goal-pressure links behind the board items.
- Gameplay smoke now verifies `item_chain_showcase_sample`; the latest detailed report covered `144` stage profiles, all `6` item-chain families, `2369` chain nodes, `2225` links, `max_badges: 8`, `97` premium profiles, `29` rush profiles, `29` unlock profiles, all `5` goal types, and all `8` districts.
- Added a six-family customer reaction vignette layer for patient picker, rush stack, combo cheer, premium inspector, restock wave, and district fanfare header scenes.
- Runtime drawing now adds stage-reactive customer silhouettes, speech-bubble item badges, progress pips, spotlight beams, rush slashes, premium coin/magnifier beats, restock crates, district flags, atlas badges, and goal-pressure color treatment.
- Gameplay smoke now verifies `customer_reaction_vignette_sample`; the latest detailed report covered `144` stage profiles, all `6` reaction families, `5228` reaction nodes, `1322` bubbles, `max_spotlights: 10`, `144` rush profiles, `85` premium profiles, `57` combo profiles, `29` restock profiles, `75` district profiles, all `5` goal types, and all `8` districts.
- Added a six-family district delivery parade layer for checkout runner, scooter drop, coupon baton, gem guard, restock loader, and district float board-frame motion.
- Runtime drawing now adds perimeter route lanes, moving courier silhouettes, scooter trails, coupon cards, gem shields, restock carts, district float flags, package props, route nodes, sign cards, sparkles, and atlas badges around the live board.
- Gameplay smoke now verifies `district_delivery_parade_sample`; the latest detailed report covered `144` stage profiles, all `6` delivery parade families, `10236` parade nodes, `2399` packages, `2439` route nodes, `max_couriers: 9`, `144` rush profiles, `85` premium profiles, `29` restock profiles, `30` reward profiles, `29` checkout profiles, all `5` goal types, and all `8` districts.
- This makes the Merge order queue, storefront, item-chain, customer story beats, and board-frame delivery motion read more like a service/product market screen while staying repo-owned and copyright safe.
- Next Merge production leap is district-specific authored item-chain naming/album depth, longer natural-pair solver playtests, merge/order audio cadence tied to celebration/fulfillment/item-chain/reaction/delivery families, screenshot review of dense customer/counter/storefront/delivery scenes, and physical Android FPS/RAM evidence.

2026-06-14 Chaos Street Arena update:

- Added a persistent 3D arena dressing mesh layer to the real Chaos sandbox `SubViewport`, covering floor tiles, side bleachers, crowd cards, poster stacks, trusses, drop lights, gates, gate signs, and accent lights.
- Runtime sync now animates the dressing with live Chaos intensity: crowd cards bounce, trusses and drop lights pulse, poster stacks sway, gate signs scale, and accent lights react to the current arena palette.
- Gameplay smoke now verifies the arena dressing budget directly; the latest detailed report showed `chaos3d_dressing_visible: 73` and `chaos3d_accent_lights: 4`.
- This pushes Chaos closer to its immediate 3D sandbox store-ready requirement by making the arena read as a staged playable space instead of a sparse primitive floor while staying repo-owned and copyright safe.
- Added a reusable `72`-node 3D district skyline/depth layer for neon shopfront, rooftop billboard, scaffold tower, overpass lane, fire escape stack, and crowd balcony families.
- Runtime sync now derives skyline family, node count, position, scale, rotation, color, emission, and pulse from map, mission type, hazard type, setpiece intensity, live prop/NPC/hazard pressure, destroyed props, defeated NPCs, combo count, and mission time.
- Gameplay smoke now verifies `chaos3d_district_skyline_visible`; the latest detailed report showed `60` visible skyline meshes in freeplay, `70` peak in stress/final metrics, and all `6` skyline families across `120` sampled stages with `7005` total sampled nodes.
- Added a mission-specific 3D setpiece identity layer: destruction wreck stacks, brawl rings, combo relays, survival alarms, escape gates, and boss-throne frames now derive from existing stage metadata and sync inside the real 3D sandbox.
- Gameplay smoke now verifies mission setpiece density and family variety; the latest detailed report showed `chaos3d_mission_setpieces_visible: 20` on the freeplay step, `26` peak in final metrics, and all `6` mission families across `120` sampled stages.
- Added child-detail mesh layers to active 3D props and NPCs so objects and characters carry runtime trim, badge, handle, head, state-ring, role-badge, accessory, and damage-scratch detail instead of reading as single primitive bodies.
- Gameplay smoke now verifies prop/NPC detail coverage directly; the latest detailed report showed `chaos3d_prop_detail_visible: 30` and `chaos3d_npc_detail_visible: 20` on the freeplay step, with peak metrics of `39` and `36`.
- Added a reusable `40`-node 3D combat telegraph pool for boss slams, throw lanes, guard lunges, referee zones, panic wakes, and close attack arcs.
- Runtime sync now derives combat telegraph family, range, width, urgency, color, rotation, scale, and height from active NPC archetype/state/boss/cooldown plus distance to the player.
- Gameplay smoke now verifies `chaos3d_combat_telegraphs_visible`; the latest detailed report showed `16` visible combat telegraph meshes in freeplay, `18` peak in stress/final metrics, and all `6` telegraph families across the sample.
- Added a six-family 3D NPC action rig layer for panic scramble, runner dash, hype cheer, guard block, thrower windup, and boss power poses.
- Runtime sync now derives action rig pose, color, scale, rotation, cue, and urgency from NPC archetype, state, boss flag, attack cooldown, health, mission time, and pooled node index.
- Gameplay smoke now verifies `chaos3d_npc_action_rig_visible`; the latest detailed report showed `20` visible action rig meshes in freeplay, `36` peak in stress, and all `6` action rig families across the sample.
- Added a reusable `54`-node 3D attack phase trail layer for boss ground slams, thrower wind trails, guard dash afterimages, referee warning bursts, panic speed wakes, and hype combo pulses.
- Runtime sync now derives attack phase trail family, node count, range, width, urgency, color, emission, position, rotation, and scale from active NPC archetype/state/boss/cooldown plus distance to the player.
- Gameplay smoke now verifies `chaos3d_attack_phase_trails_visible`; the latest detailed report showed `21` visible trail meshes in freeplay, `24` peak in stress/final metrics, and all `6` attack phase trail families across a `44`-node sample.
- Added a reusable `48`-node 3D sandbox interactable setpiece layer for traffic vans, stunt ramps, breakaway kiosks, hazard generators, escape bus stops, and boss limos.
- Runtime sync now derives interactable family, node count, position, rotation, scale, color, emission, and animation pulse from mission type, hazard type, map, setpiece intensity, live prop/NPC/hazard pressure, destroyed props, defeated NPCs, combo count, and mission time.
- Gameplay smoke now verifies `chaos3d_sandbox_interactables_visible`; the latest detailed report showed `37` visible interactable meshes in freeplay, `46` peak in stress/final metrics, and all `6` interactable families across `120` sampled stages with `4467` total sampled nodes.
- Added a reusable `66`-node 3D city traffic/playground motion layer for patrol carts, delivery scooters, stunt taxis, crowd buses, drone billboards, and escape copters.
- Runtime sync now derives moving city traffic family, node count, travel path, vertical jump/flight, rotation, scale, color, emission, and speed from mission type, hazard type, map, setpiece intensity, live prop/NPC/hazard pressure, destroyed props, defeated NPCs, combo count, boss/escape context, player position, and mission time.
- Gameplay smoke now verifies `chaos3d_city_traffic_visible`; the latest detailed report showed `50` visible city traffic/playground meshes in freeplay and all `6` traffic families across `120` sampled stages with `6076` total sampled nodes, `40` flight profiles, `120` moving profiles, `20` boss profiles, `20` escape profiles, all `6` mission types, and `6` maps.
- Added a reusable `60`-node 3D arena phase hazard layer for boss shock rings, escape blockades, combo booster lanes, survival alarm grids, destruction crack paths, and crowd pressure walls.
- Runtime sync now derives phase hazard family, node count, anchor, position, rotation, scale, color, emission, and pulse from mission type, hazard type, map, setpiece intensity, active prop/NPC/hazard pressure, combo count, boss health phase, destroyed props, defeated NPCs, and mission time.
- Boss missions now escalate low-health pressure through wider attack range, faster attack cadence, stronger movement pressure, shake, and shock ring feedback as boss health drops.
- Gameplay smoke now verifies `chaos3d_arena_phase_hazards_visible`; the latest detailed report showed `46` visible phase hazard meshes in freeplay, `59` peak in stress/final metrics, and all `6` arena phase families across `120` sampled stages with `5376` total sampled nodes, `120` hazard profiles, `20` boss profiles, `20` escape profiles, and `20` combo profiles.
- Added an 8-part 3D player stunt/action rig attached to the synced player mesh for arm poses, dash trails, impact halo, grab anchor, health core, and combo crown feedback.
- Runtime sync now derives player pose family, urgency, position, rotation, scale, color, and emission from health, hit recovery, attack cooldown, held prop, combo count, score, mission type, movement, destroyed props, and defeated NPCs.
- Gameplay smoke now verifies `chaos3d_player_stunt_rig_visible`; the latest detailed report showed `8` visible player rig meshes in freeplay and stress, plus all `6` player pose families across a `55`-node sample with dash, strike, grab, throw, hurt, and combo focus coverage.
- Next Chaos production leap is deeper sandbox traversal/combat stress coverage, richer boss phase behavior, break-state mesh variants, heavier skyline/interactable/city-traffic/phase-hazard/player-rig collision feedback, and physical Android FPS/RAM evidence.

2026-06-13 Merge Meme Market previous update:

- Added deterministic atlas-backed item profiles for receipt, snack, coupon, cart, coin, gem, spark, and crate families, including rarity and stamp-key metadata.
- Live board items and preview items now draw discovery frames, family treatments, rarity pips, saved/live stamp indicators, and atlas badge cells.
- Successful merges now register collection stamps, trigger a cell-origin album stamp burst, and persist stamp lists/counts into saved album pages on stage clear.
- The collection album shelf now shows saved pages plus current-run discoveries, and store-capture setup seeds a live discovery effect for screenshot density.
- Gameplay smoke now verifies `item_album_discovery` plus persisted album stamps; this moves Merge closer to the item-discovery and collection-loop expectations of current merge-market competitors while staying repo-owned and copyright safe.
- Next Merge production leap is deeper authored district item chains, longer natural-pair solver playtests, and stronger merge-chain celebration/audio layering.

2026-06-13 Parkour Fail Simulator previous update:

- Added deterministic platform identity metadata: surface family, surface index, atlas decal cell, and rig tier.
- Platform rendering now layers safety pads, billboard planks, vent racks, tape bridges, foam crates, glass tiles, metro panels, stunt mats, scaffold supports, cross-bracing, rig pips, and atlas decal badges over the existing 2.5D course.
- Gameplay smoke now verifies `platform_identity_visual_sample` with decorated platform counts, family variety, decal ranges, and rig peak telemetry.
- This pushes Parkour away from simple rectangle platforms toward readable obstacle-course equipment while staying repo-owned and copyright safe.
- Added deterministic finish festival profiles and six finish families for medal arch, camera flash, checkpoint crowd, fakeout tape, skyline podium, and stunt lights.
- Added six-family stunt pose flair around the active runner: speed run, gap jump, bounce flip, drop scramble, fakeout recovery, and medal sprint now derive from obstacle pack, medal pressure, fakeout state, and setpiece metadata.
- Gameplay smoke now verifies `stunt_pose_visual_sample`; the latest detailed report covered `72` stage profiles, all `6` stunt families, `658` total trail nodes, `max_spotlights: 10`, `72` medal profiles, and `12` fakeout profiles.
- Next Parkour production leap is longer medal-speed route traversal, richer fail/near-miss pose persistence, stronger mobile feel tuning, and physical Android FPS/RAM evidence.

2026-06-12 Meme Dash Arena previous update:

- Added route pressure/tempo gameplay metadata for live runner entities, plus a pressure meter, lane-risk overlays, danger-tiered obstacle auras, and reward sparkles.
- Coin pickups and jump/slide near-miss reads now generate route tempo points that feed score, controlled coin rewards, coach milestones, and post-run notes.
- Added atlas-backed runner pose frame stacks and obstacle animation families for reward, jump, slide, and block reads, using the internal production atlas.
- This moves Meme closer to the runner-market requirement for fast readability, collectible rhythm, vivid route pressure, and 2.5D depth while staying fully repo-owned and copyright safe.
- Next Meme production leap is longer mutator-specific route traversal coverage plus stronger world-specific live screenshot review.

## Shared Technical Spine

The shared Godot addon under `shared/godot/umuty_core` should keep growing as the common production spine. The four games can have different mechanics, but they should not duplicate infrastructure.

Required shared systems:

- Save/load with migration versions, safe defaults, progress recovery, and future cloud-save compatibility.
- Locale runtime with English/Turkish catalogs, parameter interpolation, and a visible language toggle.
- Stage library that reads `game_config.json` and `stages.json`, never hardcoded counts.
- Reward/unlock resolver that can validate cosmetics, currencies, medals, collections, and item gates.
- Audio bus helper with SFX categories, music cues, mute controls, and per-game mix presets.
- Asset manifest validator that refuses untracked runtime assets.
- Debug overlay for stage id, FPS, seed/modifier, active audio cue, current locale, and save slot status.
- Visual helper library for gradients, glows, parallax, screen texture, UI panels, sticker layers, particle-like primitives, and responsive safe-area overlays.

## Visual Scale Plan

### Pass A: Current Code-Drawn Premium Baseline

This pass keeps the games lightweight and fully repo-owned while making screenshots look less like engine placeholders.

- Add gradient skies, radial glow, texture noise, halftone fields, confetti, speed lines, glossy panels, corner brackets, parallax silhouettes, neon rain, sticker-bomb decals, and marquee lights.
- Use Bungee for display labels and Fredoka for bilingual body/status labels.
- Use CC0 support textures and repo-owned vector sheets as low-opacity detail, not as copied identity.
- Keep foreground interactables outlined, shadowed, and color-coded.

### Pass B: Sprite And Tile Production

This is the next large visual leap.

- Build sprite-sheet scenes for every player avatar, NPC, prop family, obstacle family, item icon, and UI reward badge.
- Convert the strongest SVG concepts into atlas-friendly PNG/WebP exports with consistent pivots and naming.
- Add per-game texture atlases:
- `meme_runner_characters.atlas`
- `meme_runner_obstacles.atlas`
- `merge_items_core.atlas`
- `merge_shop_ui.atlas`
- `parkour_runner_costumes.atlas`
- `parkour_obstacles.atlas`
- `chaos_props_breakables.atlas`
- `chaos_npcs.atlas`
- Create store screenshot composition scenes so marketing visuals use the same assets as runtime.

### Pass C: Animation And Effects

- Add squash/stretch for runner, parkour, merge item pop, and chaos hits.
- Add particles or code-drawn bursts for coin pickup, merge upgrades, medal unlocks, prop breaks, NPC stun, boss phase, stage clear, and fail comedy.
- Add camera shake rules with cooldowns so action feels strong without becoming unreadable.
- Add per-game transition scenes instead of instant panel swaps.
- Add polish metrics: "hit read", "reward read", "stage identity read", and "touch feedback read".

### Pass D: Audio Identity

- Create a per-game mix bible with music loop tempo, SFX palette, ducking rules, and silence rules.
- Add at least 8 UI variants, 8 reward variants, 8 fail variants, and 8 action variants per game.
- Chaos needs the deepest Foley set: glass, wood, metal, plastic, soft impact, NPC bark-like synthetic stingers, crowd pulses, alarm chirps, boss warning, pickup throw, wall hit, prop shatter.
- Merge needs satisfying short sounds: paper tick, bubble pop, cash register, sticker peel, order complete, item unlock, district reveal.
- Runner and parkour need whoosh/land/jump/slide/fail/win/near-miss variants.

## Content Expansion Targets

Every game now owns a machine-readable expansion blueprint at `games/<slug>/godot/data/content_expansion.json` and a production catalog at `games/<slug>/godot/data/content_catalog.json`. `stages.json` is the current playable campaign spine; `content_catalog.json` is the production inventory target; `content_expansion.json` controls what must happen before expanding beyond 360.

The repo validator checks that each blueprint exists, matches the current configured 360-stage target, has increasing post-360 targets, and includes mechanic, visual, audio, production-slice, and legal-safety lists.

### Implemented 360 Spine

- `Meme Dash Arena`: 18 worlds x 20 stages.
- `Merge Meme Market`: 18 districts x 20 missions.
- `Parkour Fail Simulator`: 18 zones x 20 stages.
- `Chaos Street Arena`: 18 maps x 20 missions.
- All four games have generated mastery-goal metadata and validated bilingual group names where UI references group labels.

### Production Catalog Targets

- `Meme Dash Arena`: 36 obstacle variants, 30 mutator cards, 100 cosmetics, 48 audio variants.
- `Merge Meme Market`: 180 item icons, 40 board skins, 80 order cards, 48 audio variants.
- `Parkour Fail Simulator`: 70 obstacle variants, 40 costumes, 80 fail gallery cards, 48 audio variants.
- `Chaos Street Arena`: 120 breakable props, 24 NPC archetypes, 36 boss phase cards, 72 audio variants.

### Post-360 Expansion

- 540, 720, and 1080 per-game targets exist only as future gates.
- No post-360 expansion should start until the 360 spine has art, audio, reward, difficulty, performance, and legal/provenance passes.
- Seasonal packs must remain non-infringing and cannot use real meme faces, brands, fan art, social media screenshots, or copyrighted audio.

## Game-Specific Growth Backlogs

## Meme Dash Arena

Core upgrades:

- Replace code-drawn runner with animated sprite scene: idle, run, jump, slide, hit, win, unlock preview.
- Create obstacle family scenes: blocker, low hurdle, jump gate, slide gate, moving lane hazard, magnet coin line, fake coin, warning sign, tunnel mouth, speed pad.
- Add mutator families: low gravity, narrow lanes, reverse coin score, no jump, no slide, double speed, fog, elastic camera, coin fever, ghost obstacles.
- Add route chunk composer that mixes authored chunks by stage tags and validates impossible layouts.
- Add stage-end missions: collect coins, near-miss count, no-hit clear, jump cap, slide cap, route perfect, emote pickup.
- Add cosmetic album: skins, trails, emotes, lane themes, finish cards.

Visual upgrades:

- 18 world background kits with parallax layers and billboards.
- Unique finish tunnel for each world.
- Runner trail colors tied to unlocked skin.
- Obstacle silhouettes readable in less than 0.25 seconds.

Audio upgrades:

- Layered speed loop that adds intensity by progress.
- Near-miss stinger, mutator announce, coin fever loop, fail thump, stage clear sting.

## Merge Meme Market

Core upgrades:

- Expand production from generated merge-item placeholders into 180 authored item icons with district-specific item chains.
- Add order cards with rarity, timers, and optional premium-looking but offline rewards.
- Add locked slots, cracked slots, sticky slots, conveyor slot, surprise crate, frozen item, duplicate joker, receipt bonus.
- Add shop upgrade tree: board size variants, extra queue slot, bonus preview, district shelf skin, item album.
- Add collection album that rewards completing item chains without using real meme IP.

Visual upgrades:

- Each district gets a storefront, shelf props, board frame, item color language, poster motif, and result card.
- Items need distinct silhouettes before detail.
- Merge VFX should make the board feel tactile: pop, pulse, glow, sticker peel, receipt stamp.

Audio upgrades:

- Pop variants by tier, cash register family, paper/receipt ticks, item unlock fanfare, order rush warning.

## Parkour Fail Simulator

Core upgrades:

- Add obstacle scenes: moving platform, crumbling platform, spring pad, wall kick, fan boost, spinning beam, conveyor, sticky wall, disappearing tile, zipline, swinging hook.
- Add medals, ghost best run, stage preview, instant retry, checkpoint-lite mode, fail camera card.
- Add optional objectives: no checkpoint, under time, collect tokens, no fall, trick jump, risky route.
- Add costume progression and fail pose gallery.

Visual upgrades:

- 18 zone skyline kits with parallax, signs, silhouettes, color-coded danger, and finish banners.
- Player animation with squash/stretch and expressive fail pose.
- Platforms should feel like constructed toy-city parts, not rectangles.

Audio upgrades:

- Jump, land, spring, whoosh, slip, bonk, medal, fail laugh-like synthetic stinger, crowd gasp.

## Chaos Street Arena

Core upgrades:

- Keep the runtime on a real 3D sandbox baseline now: player, props, NPCs, hazards, freeplay spawns, and the arena camera must be visible in a 3D render layer.
- Treat any 2D-only arena view as debug/readability support, not the final sandbox presentation.
- Add true sandbox freeplay mode with spawn menu and no timer.
- Add mission variants: destroy score, escort chaos, escape, boss, survival, prop combo, crowd impress, protect object, moving hazard, arena control.
- Add prop families: glass, wood, metal, plastic, food, arcade, office, gym, street, neon sign, vending, chair, cone, speaker, plant, bench, screen.
- Add break states for props: intact, cracked, damaged, broken shards, debris fade.
- Add NPC archetypes: runner, chaser, heavy, thrower, scared civilian, guard, boss minion, healer, hype dancer, camera fan, thief, vendor, referee, hazard worker, miniboss, boss.
- Add boss phases with readable attacks and stage dressing changes.
- Add combo system and style rank text that is original, silly, and safe.

Visual upgrades:

- Each map gets floor texture, wall decor, light pattern, prop palette, crowd layer, and special setpiece.
- Every prop must be identifiable by shape before color.
- Hits need impact rings, debris, screen shake, and audio sync.

Audio upgrades:

- Deepest sound budget in the repo: prop material families, body impacts, wall hits, NPC reactions, crowd layers, boss warnings, sandbox spawn sounds.

## Latest Production Slice: Objective Interaction Guidance

This pass moves all four games beyond static objective markers by drawing the next practical interaction directly in the playfield.

- `Meme Dash Arena`: upcoming route entities now generate magnet traces, lane anchors, target rings, hazard crosses, reward coin cues, and atlas chips from live obstacle/preview entity data.
- `Merge Meme Market`: the board now scans real adjacent merge pairs, prioritizes high-value pairs near the target tier, draws pair arcs, target glows, arrowheads, and a projected outcome item ghost.
- `Parkour Fail Simulator`: the course now forecasts the next landing sequence with arced route lines, platform-risk color, drop/narrow warnings, bounce hints, landing shadows, and platform atlas decals.
- `Chaos Street Arena`: the 3D sandbox now owns a `36`-node objective interaction cue pool; it locks onto live props, NPCs, boss weakpoints, escape exits, survival hazards, or combo chains depending on mission type.
- This is repo-owned runtime drawing/primitive mesh work only; no competitor art, screenshots, sounds, brands, marketplace assets, or unclear no-copyright downloads were imported.
- Latest focused proof: scene smoke passed for all four games; gameplay smoke passed Meme `17`, Merge `18`, Parkour `20`, and Chaos `8` steps under `objective_interaction_runtime`.

## Latest Production Slice: State Readability And Reaction Forecasts

This pass adds a readable "what is about to happen next" layer to all four games instead of adding more decorative density without gameplay meaning.

- `Meme Dash Arena`: the runner now scans the nearest live/preview route entity and draws reaction forecasts: jump arcs for hurdles, slide strips for arches, safe-lane bars for blockers, magnet trails for rewards, target arrows, and atlas chips.
- `Merge Meme Market`: each live/preview item now carries state badges for adjacent merge readiness, target-tier proximity, selected grips, just-merged shards, board-peak status, and compact tier pips.
- `Parkour Fail Simulator`: the course now draws a player-centric landing intent layer over the active runner, including source/apex/landing guide lines, arrowheads, footfall markers, risk color, ghost silhouettes, and bounce/drop/swing/narrow-specific callouts.
- `Chaos Street Arena`: active 3D props now add break shards and repair glints on top of trim/badge/handle/damage details; active 3D NPCs now add intent markers and emotion sparks driven by action family, urgency, boss state, and live NPC state.
- First all-game gameplay smoke attempt exposed a Meme GDScript type inference parse issue on `lane_x`; it was corrected to explicit `float` and revalidated.
- Final focused proof: scene smoke passed for all four games; gameplay smoke passed Meme `17`, Merge `18`, Parkour `20`, and Chaos `8` steps under `state_readability_runtime_v2`. Repo validation, store metadata validation, store-ready status generation, and `git diff --check` also passed.
- No external assets were imported; this pass uses internal atlas cells, runtime drawing, Godot primitive child meshes, and existing stage/gameplay metadata.

## Latest Production Slice: Action Choreography

This pass turns the newest readability systems into animated commitment and recovery language rather than leaving them as static markers.

- `Meme Dash Arena`: nearest-route targeting now drives a timing ring, five-stage commit pips, action-specific ghost body poses, lane-change footprints, reward magnet trails, and a bottom commitment rail.
- `Merge Meme Market`: each board item now derives a live cascade profile from orthogonal neighbors, predicts second-merge targets, and draws kinetic orbit nodes, target links, cascade depth pips, goal-ready completion marks, and outcome atlas chips.
- `Parkour Fail Simulator`: current-platform analysis now produces speed/danger-aware takeoff windows and ideal launch bands; landing events now produce type-specific recovery body, arm, leg, foot, spring, crack, and balance choreography.
- `Chaos Street Arena`: pooled props receive three silhouette attachments across six prop families, while pooled NPCs receive role tool/trail/core attachments with live archetype, action-family, urgency, state, and boss transforms.
- The block contains `12` production-facing additions before validation; no competitor art, animation, UI, model, SFX, marketplace asset, or unclear no-copyright download was imported.
- Focused proof passed under `action_choreography_runtime`: Meme `17`, Merge `18`, Parkour `20`, and Chaos `8` gameplay steps; all four scene smokes and both validators passed. Chaos final detail metrics reached `78` visible prop children and `112` visible NPC children.

## Milestones

### Milestone 1: Screenshot Baseline

- All four games open cleanly on desktop.
- Main menu, stage select, gameplay, result panel, and language toggle look intentional.
- Four games pass validation.
- Four games have current LOG updates.

### Milestone 2: First Production Slice

- 10 high-quality stages per game are polished manually after generation.
- Every game has one complete character/prop/obstacle sprite-sheet family.
- Audio has at least 16 runtime-used SFX per game.
- Mobile smoke tests run on Android and iOS simulator/device where available.

### Milestone 3: Content Beta

- 40 stages per game are playtested.
- Stage difficulty curve is adjusted with measured fail/retry notes.
- Save migration test passes.
- Asset manifest has no missing or unknown license entries.

### Milestone 4: Full V1

- 360 stages per game are playable, validated, and not dead-end locked.
- Each game has enough cosmetics/rewards to keep players returning beyond day one.
- Store icon, screenshots, privacy text, age rating notes, and legal/IP final check are complete.

### Milestone 5: Expansion-Ready V2

- Validation and generation can target post-360 stage counts through config and expansion blueprints.
- New content packs can be added without breaking existing saves.
- At least one game proves its expansion loop before any post-360 expansion target is activated.

## Definition Of Done For Any New Feature

- It is playable in the relevant Godot project.
- It has English and Turkish UI text if user-facing.
- It has visual treatment: shadow, highlight, motion, or feedback.
- It has audio if it is an action, reward, fail, or menu event.
- It is represented in stage/config data if content-driven.
- It does not reference unmanifested assets.
- It is logged with date/time, changed files, commands, reasoning, and next step.
- It passes repo validation before being called stable.

## 2026-06-18 Contact And Consequence Production Block

- Completed `15` runtime content additions before entering QA, satisfying the production-first batch rule.
- Meme now communicates successful evasion, collection contact, and collision failure through distinct runner body choreography.
- Merge now turns a merge into a staged causal sequence and carries high-value chain feedback from the board to customer reaction space.
- Parkour now preserves contact history through edge saves, tumble frames, and checkpoint activation/respawn rebound states.
- Chaos now exposes prop and NPC contact through pooled 3D child meshes rather than relying only on screen flash, particles, or HUD feedback.
- All additions remain bilingual-neutral visual systems and use only repository-owned runtime construction.

## 2026-06-18 Articulated Identity Production Block

- Completed another `15` implementation additions before QA.
- Replaced flat body motion with readable joint chains in Meme and Parkour, including pose-specific arm/leg silhouettes and real foot-contact response.
- Added costume/skin identity as geometry and motion rather than palette-only swaps.
- Added material-specific construction and transformation debris to Merge items, plus articulated customer handling/reaction poses.
- Expanded Chaos 3D pools with reusable player/NPC anatomy and prop mechanical components without allocating transient nodes during gameplay.
- All visual identity remains bilingual-neutral, mobile-oriented, and generated from owned code, internal atlas data, and Godot primitives.

## 2026-06-18 World Physicality Production Block

- Completed `15` implementation additions before QA.
- Added six-theme moving route surfaces, obstacle deformation, and foreground speed props to Meme.
- Added board conveyor machinery, district packaging, and item fulfillment transfer to Merge.
- Added foreground course depth, live surface grabs, and bounce compression to Parkour.
- Added pooled multi-part prop shells, role armor, and grip anatomy to the real Chaos 3D runtime.
- All additions are bilingual-neutral and use only repository-owned drawing, metadata, and Godot primitives.

## 2026-06-18 Expressive Follow-Through Production Block

- Completed another `12` implementation additions before QA.
- Extended Meme event response into reward, danger, and fail facial/head follow-through.
- Extended Merge item consequences into package opening, shelf stock, and receipt delivery.
- Extended Parkour contact into wall friction, planted soles, and two-hand swing tension.
- Extended Chaos physical damage into detached shells, damaged armor, and player carry/combat bracing.
- No external or unclear-license visual assets were introduced.

## 2026-06-18 Weather, Population, and Facial Readability Block

- Completed `12` additions before QA: Meme weather/reflection/spectators, Merge vendors/staff/carts, Parkour weather/safety crews/camera cranes, and Chaos pooled player/NPC face rigs.
- All systems use live state and repository-owned runtime construction.
