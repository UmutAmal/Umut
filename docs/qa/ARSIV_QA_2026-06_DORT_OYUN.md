# ARŞİV — dört oyunluk QA hattının belgesi (2026-06)

> ⛔ **BU BELGE TARİHSEL KAYITTIR. İÇİNDEKİ HİÇBİR KOMUT KOŞULMAMALI.**
>
> Bu metin `docs/QA_TESTING.md`'nin 2026-11-20'ye kadar taşıdığı gövdesidir ve
> baştan sona şu dört oyunu anlatır: `meme-dash-arena` ·
> `merge-shitpost-market` · `parkur-fail-simulator` · `chaos-street-arena`.
> Dördü de bugün `games/Eski/` altında, yayın hattının dışındadır.
>
> Çağırdığı doğrulayıcılar da ölüdür: `scripts/validate_repo.py`,
> `scripts/validate_mobile_exports.py`, `scripts/validate_store_metadata.py`
> emekli dört oyunun slug'larıyla çalışır; `scripts/run_all_qa.py` onları
> çağırdığı için o da güvenilmez. Bugünün kapıları `tools/qa/` altındadır —
> girişi `docs/qa/README.md` ve `python3 tools/qa/batarya.py`.
>
> Silinmedi, TAŞINDI: içindeki ölçüm biçimleri, eşik gerekçeleri ve kusur
> künyeleri ileride işe yarayabilir. Ama bugünkü ürün hakkında hiçbir şey
> söylemiyor.

---

## Purpose
This document is the central QA entry point for the Umuty four-game monorepo.

The current goal is not only "Godot opens" but also "core gameplay flows can start, complete, fail, save, and produce deterministic reports."

## Required Fast Checks
Run these after any gameplay, data, asset, localization, or shared-core change.

```bash
python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa --label=local_full_qa
```

This is the preferred full local gate. It runs:
- `python3 scripts/validate_repo.py`
- `python3 scripts/check_asset_tooling.py`
- `python3 scripts/validate_mobile_exports.py`
- `python3 scripts/validate_store_metadata.py`
- `python3 scripts/run_godot_scene_smoke.py`
- `python3 scripts/run_gameplay_smoke.py`

Optional platform gates can be added when the matching runtime is ready:
- Android launch/performance: add `--with-android-launch --with-android-performance --android-apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android`
- iOS Xcode probe: add `--with-ios-xcode-build --allow-ios-blocked --ios-project-dir /tmp/umuty_mobile_export_smoke_stable_gradle/ios`

The default per-game timeouts are intentionally conservative after mobile export/import work:
- scene smoke: `120` seconds
- gameplay smoke: `120` seconds

The detailed individual commands are listed below for targeted debugging.

For focused iteration, scene and gameplay smoke can be filtered by game slug. `run_all_qa.py` still runs global repository, asset, mobile export config, and store metadata checks, but forwards the filter to Godot scene/gameplay smoke:

```bash
python3 scripts/run_all_qa.py --games merge-shitpost-market --output-dir /tmp/umuty_filtered_full_qa_merge --scene-timeout 30 --gameplay-timeout 60 --label=filtered_full_qa_merge
python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena,merge-shitpost-market --output /tmp/umuty_filtered_scene_two.json --timeout 30
python3 scripts/run_gameplay_smoke.py --games merge-shitpost-market --output /tmp/umuty_filtered_gameplay_merge/summary.json --timeout 60 --label=filtered_merge
```

Accepted slugs:
- `meme-dash-arena`
- `merge-shitpost-market`
- `parkur-fail-simulator`
- `chaos-street-arena`

```bash
python3 scripts/validate_repo.py
```

This validates:
- all four games still have `360` generated stages
- per-game manifests reference existing runtime assets
- runtime files under `assets/` and `audio/` are manifest-registered
- localization files contain matching English and Turkish keys
- expansion blueprints and content catalogs meet minimum targets

```bash
python3 scripts/run_godot_scene_smoke.py --output /tmp/umuty_godot_scene_smoke.json --timeout 30
```

This validates:
- all four Godot projects open their `res://scenes/main.tscn`
- project autoloads and main scripts load
- missing-scene, missing-script, and major import failures are caught early

```bash
python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_gameplay_smoke/summary.json --timeout 60 --label=local
```

This validates:
- `Meme Dash Arena`: win/save, fail result, localization toggle, core mutator samples, route-object samples including arch/slide behavior, route-sequence traversal, delta-based coin/hurdle/arch motion, and touch lane/jump/slide controls
- `Merge Meme Market`: board creation, adjacent merge, win/save, fail result, localization toggle, goal-type samples, receipt combo bonus economy, natural board-action samples, and pair-plan mission solver samples for locked slots, rush orders, and economy cash
- `Parkour Fail Simulator`: platform generation, win/save, checkpoint layout, fail result, localization toggle, obstacle-pack samples, platform mechanics including fake-finish knockback, touch move/jump controls, continuous touch motion, real gap-jump landing, timed-drop process landing, bounce process lift, fake-finish process traversal, and quick retry
- `Chaos Street Arena`: freeplay panel, spawn/preset/clear, prop-break impact/debris/combo telemetry, thrown-prop NPC hit, pause/restart/save, escape/boss/fail/stress flows

Latest four-game objective momentum focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_momentum_scene_smoke_v2.json --timeout 120`
- scene result: Meme Dash Arena passed in `0.765s`, Merge Meme Market passed in `0.735s`, Parkour Fail Simulator passed in `0.644s`, and Chaos Street Arena passed in `0.866s`
- individual gameplay commands passed after the draw-block indentation fix: Meme `17` steps in `1.544s`, Merge `18` steps in `1.538s`, Parkour `20` steps in `1.353s`, and Chaos `8` steps in `15.52s`
- final gameplay command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_momentum_gameplay_smoke_final.json --timeout 230 --label objective_momentum_runtime_final`
- final gameplay result: Meme Dash Arena passed `17` smoke steps in `1.068s`, Merge Meme Market passed `18` smoke steps in `1.059s`, Parkour Fail Simulator passed `20` smoke steps in `0.921s`, and Chaos Street Arena passed `8` smoke steps in `15.194s`
- detail: added objective momentum layers for Meme next-token arrow ribbons/milestone rail, Merge board-cell route arrows/target ghost item/progress stamps, Parkour split gates/speed streaks/focus lensing, and Chaos 3D milestone-driven beacon scale/color/emission.
- Chaos detail: final Godot report recorded `chaos3d_objective_beacons_visible: 44` and `chaos3d_objective_momentum_level: 3`, with freeplay objective momentum level `2`.
- fix note: the first all-game gameplay command was interrupted after holding output too long; first individual 2D gameplay attempts timed out at `0` steps because new draw calls had GDScript indentation regressions. Direct Godot probing on Meme exposed `Parse Error: Expected statement, found "Indent"`; Meme, Merge, and Parkour draw blocks were re-aligned before the final passing runs.

Latest four-game objective readability focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_beacon_scene_smoke_final.json --timeout 120`
- scene result: Meme Dash Arena passed in `0.9s`, Merge Meme Market passed in `0.84s`, Parkour Fail Simulator passed in `0.681s`, and Chaos Street Arena passed in `0.867s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_beacon_gameplay_smoke_final.json --timeout 230 --label objective_beacon_runtime_final`
- gameplay result: Meme Dash Arena passed `17` smoke steps in `1.206s`, Merge Meme Market passed `18` smoke steps in `1.213s`, Parkour Fail Simulator passed `20` smoke steps in `1.054s`, and Chaos Street Arena passed `8` smoke steps in `15.286s`
- detail: added repo-owned objective/readability layers for Meme route target rails and token pips, Merge board goal rings and objective cell badges, Parkour medal/checkpoint/fake-finish route beacons, and a real Chaos `44`-node 3D mission objective beacon pool.
- Chaos detail: final Godot report recorded `chaos3d_objective_beacons_visible: 37` during the freeplay success step and `44` in final metrics.
- fix note: the first Chaos gameplay attempts exposed GDScript indentation/scope regressions around the new smoke checks; direct Godot probes and focused scene smoke were used to correct the parser/scope issues before the final all-game smoke.

Latest four-game production event audio focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_event_audio_scene_smoke.json --timeout 120`
- scene result: Meme Dash Arena passed in `0.764s`, Merge Meme Market passed in `0.720s`, Parkour Fail Simulator passed in `0.631s`, and Chaos Street Arena passed in `0.713s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_event_audio_gameplay_smoke.json --timeout 180 --label stage_event_audio_runtime`
- gameplay result: Meme Dash Arena passed `17` smoke steps in `1.108s`, Merge Meme Market passed `18` smoke steps in `1.036s`, Parkour Fail Simulator passed `20` smoke steps in `0.927s`, and Chaos Street Arena passed `8` smoke steps in `15.152s`
- detail: generated `12` new internal-original WAV variants for `dash_world_event`, `merge_event_booth`, `parkour_venue`, and `chaos_traversal`; refreshed bilingual audio direction metadata across all `1440` stages; new cue starts now cover Meme `86`, Merge `91`, Parkour `68`, and Chaos `82` stages.

Latest four-game production audio-visual signature focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_audio_visual_signature_scene_smoke.json --timeout 120`
- scene result: Meme Dash Arena passed in `0.789s`, Merge Meme Market passed in `0.635s`, Parkour Fail Simulator passed in `0.632s`, and Chaos Street Arena passed in `0.735s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_stage_audio_visual_signature_gameplay_smoke_v2.json --timeout 220 --label stage_audio_visual_signature_runtime_v2`
- gameplay result: Meme Dash Arena passed `17` smoke steps in `0.954s`, Merge Meme Market passed `18` smoke steps in `1.024s`, Parkour Fail Simulator passed `20` smoke steps in `0.935s`, and Chaos Street Arena passed `8` smoke steps in `15.215s`
- detail: added visible cue-signature drawing for Meme skyline, Merge megabooth, and Parkour venue layers; added a Chaos 3D traversal audio-pulse mesh pool with final metrics `chaos3d_traversal_audio_pulses_visible: 29` and `chaos3d_sandbox_traversal_visible: 50`.
- fix note: the first four-game gameplay attempt passed Meme/Merge/Parkour but failed Chaos after one step because the new pulse ring mesh used unsupported `TorusMesh.sides`; replacing the ring with thin `CylinderMesh` pulse disks restored Chaos to `8/8`.

Latest Meme route crowd/side-prop focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_route_crowd_side_props_scene_smoke_v4.json --timeout 90`
- scene result: Meme Dash Arena passed in `0.699s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_route_crowd_side_props_gameplay_smoke_v4.json --timeout 210 --label meme_route_crowd_side_props_runtime_v4`
- gameplay result: Meme Dash Arena passed `13` smoke steps in `0.948s`
- detail: `route_crowd_side_prop_sample` covered `120` stage profiles, all `6` crowd/side-prop families, `2086` props, `3314` spectators, `max_sign_count: 8`, `105` mutator profiles, and all `6` current world groups.

Latest Meme route beat/pulse focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_route_beat_pulse_scene_smoke.json --timeout 90`
- scene result: Meme Dash Arena passed in `1.132s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_route_beat_pulse_gameplay_smoke.json --timeout 230 --label meme_route_beat_pulse_runtime`
- gameplay result: Meme Dash Arena passed `14` smoke steps in `0.924s`
- detail: `route_beat_pulse_sample` covered `120` stage profiles, all `6` beat families, `3069` rhythm nodes, `1255` bands, `max_tick_count: 15`, `105` mutator profiles, `24` finish profiles, all `6` current world groups, and the active `meme_loop` cue.

Latest Meme rival lane showdown focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game meme-dash-arena --output /tmp/umuty_meme_rival_lane_showdown_scene_smoke.json`
- scene result: Meme Dash Arena passed in `0.683s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game meme-dash-arena --output /tmp/umuty_meme_rival_lane_showdown_gameplay_smoke.json`
- gameplay result: Meme Dash Arena passed `15` smoke steps in `0.955s`
- detail: `rival_lane_showdown_sample` covered `120` stage profiles, all `6` rival families, `2646` rival nodes, `1496` route gates, `max_afterimage_count: 11`, `52` combo profiles, `105` mutator profiles, `40` finish profiles, `119` near-miss profiles, all `3` lanes, and all `6` current world groups.

Latest Meme runner hero fever focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game meme-dash-arena --output /tmp/umuty_meme_runner_hero_fever_scene_smoke.json`
- scene result: Meme Dash Arena passed in `0.655s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game meme-dash-arena --output /tmp/umuty_meme_runner_hero_fever_gameplay_smoke.json`
- gameplay result: Meme Dash Arena passed `16` smoke steps in `0.942s`
- detail: `runner_hero_fever_sample` covered `120` stage profiles, all `6` hero fever families, `2840` total fever nodes, `1133` fever rings, `max_afterimage_count: 12`, `52` coin profiles, `40` finish profiles, `105` mutator profiles, `119` near-miss profiles, `40` slide profiles, `40` tempo profiles, and all `6` current world groups.

Latest Meme world event skyline focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game meme-dash-arena --output /tmp/umuty_meme_world_event_skyline_scene_smoke.json --timeout 90`
- scene result: Meme Dash Arena passed in `0.769s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game meme-dash-arena --output /tmp/umuty_meme_world_event_skyline_gameplay_smoke.json --timeout 120 --label meme_world_event_skyline_runtime`
- gameplay result: Meme Dash Arena passed `17` smoke steps in `1.067s`
- detail: `world_event_skyline_sample` covered `120` stage profiles, all `6` world-event skyline families, `4551` total skyline/event nodes, `1215` skyline pieces, `1868` weather/event pieces, `max_billboards: 9`, `max_drones: 8`, `52` coin profiles, `105` mutator profiles, `24` finish profiles, `40` royal profiles, `118` speed profiles, and all `6` current world groups.

Latest Chaos 3D attack phase trail focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_attack_phase_trails_scene_smoke.json --timeout 90`
- scene result: Chaos Street Arena passed in `1.135s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_attack_phase_trails_gameplay_smoke.json --timeout 230 --label chaos_3d_attack_phase_trails_runtime`
- gameplay result: Chaos Street Arena passed `8` smoke steps in `15.181s`
- detail: `chaos3d_attack_phase_trails_visible` recorded `21` visible trail meshes in freeplay and `24` peak in stress/final metrics; the sample covered all `6` attack phase families with `44` total sampled nodes, `4` attack profiles, and `1` boss profile.

Latest Chaos 3D sandbox interactable focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_sandbox_interactables_scene_smoke_v2.json --timeout 90`
- scene result: Chaos Street Arena passed in `0.764s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_sandbox_interactables_gameplay_smoke_v2.json --timeout 240 --label chaos_3d_sandbox_interactables_runtime_v2`
- gameplay result: Chaos Street Arena passed `8` smoke steps in `15.154s`
- detail: `chaos3d_sandbox_interactables_visible` recorded `37` visible interactable meshes in freeplay and `46` peak in stress/final metrics; the sample covered all `6` interactable families, all `6` mission types, `120` sampled stages, `4467` total sampled nodes, `120` hazard profiles, and `20` boss profiles.

Latest Chaos 3D district skyline focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_district_skyline_scene_smoke.json`
- scene result: Chaos Street Arena passed in `1.139s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_district_skyline_gameplay_smoke.json`
- gameplay result: Chaos Street Arena passed `8` smoke steps in `15.199s`
- detail: `chaos3d_district_skyline_visible` recorded `60` visible skyline meshes in freeplay and `70` peak in stress/final metrics; the sample covered all `6` skyline families, all `6` mission types, `6` maps, `120` sampled stages, `7005` total sampled nodes, `120` hazard profiles, and `20` boss profiles.

Latest Chaos 3D arena phase hazard focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_arena_phase_hazards_scene_smoke.json`
- scene result: Chaos Street Arena passed in `0.742s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_arena_phase_hazards_gameplay_smoke.json`
- gameplay result: Chaos Street Arena passed `8` smoke steps in `15.240s`
- detail: `chaos3d_arena_phase_hazards_visible` recorded `46` visible phase hazard meshes in freeplay and `59` peak in stress/final metrics; the sample covered all `6` phase hazard families, all `6` mission types, `6` maps, `120` sampled stages, `5376` total sampled nodes, `120` hazard profiles, `20` boss profiles, `20` escape profiles, and `20` combo profiles.

Latest Chaos 3D player stunt/action rig focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_player_stunt_rig_scene_smoke_v2.json`
- scene result: Chaos Street Arena passed in `0.860s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_3d_player_stunt_rig_gameplay_smoke_v2.json`
- gameplay result: Chaos Street Arena passed `8` smoke steps in `15.208s`
- detail: `chaos3d_player_stunt_rig_visible` recorded `8` visible player rig meshes in freeplay and stress; the sample covered all `6` player pose families with `55` total sampled nodes, `max_urgency: 0.88`, `3` dash profiles, `1` strike profile, `1` grab profile, `2` throw profiles, `1` hurt profile, and `1` combo profile.

Latest Chaos 3D city traffic/playground focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_city_traffic_scene_smoke_v2.json --timeout 90`
- scene result: Chaos Street Arena passed in `0.755s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_city_traffic_gameplay_smoke_v2.json --timeout 230 --label chaos_city_traffic_runtime_v2`
- gameplay result: Chaos Street Arena passed `8` smoke steps in `15.247s`
- detail: `chaos3d_city_traffic_visible` recorded `50` visible city traffic/playground meshes in freeplay; the sample covered all `6` traffic families, all `6` mission types, `6` maps, `120` sampled stages, `6076` total sampled nodes, `40` flight profiles, `120` moving profiles, `120` hazard profiles, `20` boss profiles, and `20` escape profiles.

Latest Chaos 3D sandbox encounter director focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_encounter_scene_smoke_v2.json --timeout 90`
- scene result: Chaos Street Arena passed in `0.546s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_encounter_gameplay_smoke_v3.json --timeout 230 --label chaos_sandbox_encounter_runtime_v3`
- gameplay result: Chaos Street Arena passed `8` smoke steps in `15.242s`
- detail: `chaos3d_sandbox_encounter_visible` recorded `42` visible encounter meshes in freeplay; the sample covered all `6` encounter families, all `6` mission types, `6` maps, `120` sampled stages, `4959` total sampled nodes, `20` boss profiles, `20` escape profiles, `20` combo profiles, `120` hazard profiles, `20` crowd profiles, and `20` raid profiles.
- fix note: two earlier gameplay attempts timed out at `0` steps because the new Chaos code referenced a missing `_wrap_index` helper; a direct Godot probe exposed the parse error, and the final run passed after replacing it with local modulo family selection.

Latest Chaos 3D sandbox traversal/verticality focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_traversal_scene_smoke.json --timeout 90`
- scene result: Chaos Street Arena passed in `0.867s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game chaos-street-arena --output /tmp/umuty_chaos_sandbox_traversal_gameplay_smoke.json --timeout 230 --label chaos_sandbox_traversal_runtime`
- gameplay result: Chaos Street Arena passed `8` smoke steps in `15.213s`
- detail: `chaos3d_sandbox_traversal_visible` recorded `46` visible traversal meshes in freeplay and `50` peak in final metrics; the sample covered all `6` traversal families, all `6` mission types, `6` maps, `120` sampled stages, `5420` total sampled nodes, `20` boss profiles, `20` escape profiles, `20` combo profiles, `120` hazard profiles, `20` wallrun profiles, and `20` ramp profiles.

Latest Parkour course broadcast/crowd focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_course_broadcast_scene_smoke.json --timeout 90`
- scene result: Parkour Fail Simulator passed in `0.655s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_course_broadcast_gameplay_smoke.json --timeout 230 --label parkour_course_broadcast_runtime`
- gameplay result: Parkour Fail Simulator passed `16` smoke steps in `0.853s`
- detail: `course_broadcast_visual_sample` covered `120` stage profiles, all `6` broadcast families, `2076` props, `3776` spectators, `max_sign_count: 9`, `46` checkpoint profiles, `53` fakeout profiles, `46` medal profiles, and all `6` current zone groups.

Latest Parkour medal pace/rival ghost focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_medal_pace_ghost_scene_smoke.json`
- scene result: Parkour Fail Simulator passed in `0.691s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_medal_pace_ghost_gameplay_smoke.json`
- gameplay result: Parkour Fail Simulator passed `17` smoke steps in `0.973s`
- detail: `medal_pace_ghost_visual_sample` covered `120` stage profiles, all `6` ghost families, `7525` total ghost nodes, `max_split_markers: 10`, `46` checkpoint profiles, `53` fakeout profiles, `53` medal profiles, `120` danger profiles, and all `6` current zone groups.

Latest Parkour stunt camera/replay focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_stunt_camera_replay_scene_smoke.json`
- scene result: Parkour Fail Simulator passed in `0.686s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_stunt_camera_replay_gameplay_smoke.json`
- gameplay result: Parkour Fail Simulator passed `18` smoke steps in `0.941s`
- detail: `stunt_camera_replay_visual_sample` covered `120` stage profiles, all `6` replay families, `2545` total camera/replay nodes, `1024` replay frames, `max_drone_count: 6`, `46` checkpoint profiles, `53` fakeout profiles, `53` medal profiles, `110` danger profiles, and all `6` current zone groups.

Latest Parkour course machinery focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_course_machinery_scene_smoke.json --timeout 90`
- scene result: Parkour Fail Simulator passed in `0.694s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_course_machinery_gameplay_smoke.json --timeout 120 --label parkour_course_machinery_runtime`
- gameplay result: Parkour Fail Simulator passed `19` smoke steps in `0.942s`
- detail: `course_machinery_visual_sample` covered `120` stage profiles, all `6` machinery families, `4032` total machinery nodes, `464` rotors, `459` crane hooks, `51` safety profiles, `10` bounce lift profiles, `53` fakeout profiles, `53` medal profiles, `110` danger profiles, and all `6` current zone groups.

Latest Parkour stunt venue diorama focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_stunt_venue_diorama_scene_smoke.json --timeout 90`
- scene result: Parkour Fail Simulator passed in `0.764s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game parkur-fail-simulator --output /tmp/umuty_parkour_stunt_venue_diorama_gameplay_smoke.json --timeout 120 --label parkour_stunt_venue_diorama_runtime`
- gameplay result: Parkour Fail Simulator passed `20` smoke steps in `0.937s`
- detail: `stunt_venue_diorama_visual_sample` covered `120` stage profiles, all `6` venue families, `5204` total diorama nodes, `1134` landmarks, `1062` trusses, `max_sign_count: 11`, `46` checkpoint profiles, `53` fakeout profiles, `53` medal profiles, `110` danger profiles, all `6` sampled obstacle packs, and all `6` current zone groups.

Latest Merge order fulfillment counter focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_order_fulfillment_scene_smoke.json --timeout 90`
- scene result: Merge Meme Market passed in `0.762s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_order_fulfillment_gameplay_smoke.json --timeout 230 --label merge_order_fulfillment_counter_runtime`
- gameplay result: Merge Meme Market passed `13` smoke steps in `0.975s`
- detail: `order_fulfillment_counter_sample` covered `144` stage profiles, all `6` fulfillment families, `2084` props, `634` tickets, `max_badges: 7`, `144` rush profiles, `7` reward profiles, `95` recipe profiles, all `5` goal types, and all `8` districts.

Latest Merge item-chain showcase focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_item_chain_showcase_scene_smoke.json --timeout 90`
- scene result: Merge Meme Market passed in `1.151s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_item_chain_showcase_gameplay_smoke.json --timeout 240 --label merge_item_chain_showcase_runtime`
- gameplay result: Merge Meme Market passed `14` smoke steps in `1.026s`
- detail: `item_chain_showcase_sample` covered `144` stage profiles, all `6` item-chain families, `2369` chain nodes, `2225` links, `max_badges: 8`, `97` premium profiles, `29` rush profiles, `29` unlock profiles, all `5` goal types, and all `8` districts.

Latest Merge customer reaction vignette focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game merge-shitpost-market --output /tmp/umuty_merge_customer_reaction_vignette_scene_smoke.json`
- scene result: Merge Meme Market passed in `0.695s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game merge-shitpost-market --output /tmp/umuty_merge_customer_reaction_vignette_gameplay_smoke.json`
- gameplay result: Merge Meme Market passed `15` smoke steps in `1.075s`
- detail: `customer_reaction_vignette_sample` covered `144` stage profiles, all `6` reaction families, `5228` reaction nodes, `1322` bubbles, `max_spotlights: 10`, `144` rush profiles, `85` premium profiles, `57` combo profiles, `29` restock profiles, `75` district profiles, all `5` goal types, and all `8` districts.

Latest Merge district delivery parade focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game merge-shitpost-market --output /tmp/umuty_merge_district_delivery_parade_scene_smoke.json`
- scene result: Merge Meme Market passed in `0.656s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game merge-shitpost-market --output /tmp/umuty_merge_district_delivery_parade_gameplay_smoke.json`
- gameplay result: Merge Meme Market passed `16` smoke steps in `1.071s`
- detail: `district_delivery_parade_sample` covered `144` stage profiles, all `6` delivery parade families, `10236` parade nodes, `2399` packages, `2439` route nodes, `max_couriers: 9`, `144` rush profiles, `85` premium profiles, `29` restock profiles, `30` reward profiles, `29` checkout profiles, all `5` goal types, and all `8` districts.

Latest Merge item evolution showroom focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game merge-shitpost-market --output /tmp/umuty_merge_item_evolution_showroom_scene_smoke.json --timeout 90`
- scene result: Merge Meme Market passed in `0.636s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game merge-shitpost-market --output /tmp/umuty_merge_item_evolution_showroom_gameplay_smoke.json --timeout 120 --label merge_item_evolution_showroom_runtime`
- gameplay result: Merge Meme Market passed `17` smoke steps in `1.045s`
- detail: `item_evolution_showroom_sample` covered `144` stage profiles, all `6` showroom families, `6495` showroom nodes, `1193` badges, `max_spotlights: 8`, `115` premium profiles, `144` rush profiles, `42` reward profiles, `87` vault profiles, `36` crate profiles, `36` coupon profiles, all `5` goal types, and all `8` districts.

Latest Merge district event megabooth focused run:
- scene command: `python3 scripts/run_godot_scene_smoke.py --game merge-shitpost-market --output /tmp/umuty_merge_district_event_megabooth_scene_smoke.json --timeout 90`
- scene result: Merge Meme Market passed in `0.759s`
- gameplay command: `python3 scripts/run_gameplay_smoke.py --game merge-shitpost-market --output /tmp/umuty_merge_district_event_megabooth_gameplay_smoke.json --timeout 120 --label merge_district_event_megabooth_runtime`
- gameplay result: Merge Meme Market passed `18` smoke steps in `1.036s`
- detail: `district_event_megabooth_sample` covered `144` stage profiles, all `6` event families, `7181` event nodes, `951` booths, `3059` shoppers, `max_sign_count: 11`, `max_spotlights: 9`, `144` rush profiles, `85` premium profiles, `57` restock profiles, `36` combo profiles, `54` coupon profiles, `42` district profiles, all `5` goal types, and all `8` districts.

## Current Gameplay Smoke Coverage
- Meme: `17` steps
- Merge: `18` steps
- Parkour: `20` steps
- Chaos: `8` steps
- Total: `63` gameplay smoke steps

Latest known clean run:
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_real_production_10_full_qa_fixed --scene-timeout 60 --gameplay-timeout 90 --label=real_production_10_fixed`
- result: `6` QA steps passed, `0` failures
- gameplay result: `4` games passed, `0` failures, `33` gameplay smoke steps
- scene result: `4` games passed, `0` failures
- mobile export config result: Android/iOS presets and generated icon references passed
- store metadata structural result: English/Turkish listings, privacy declarations, age-rating notes, screenshot manifests, screenshot image specs, store listing icon assets, and Google Play feature graphics passed
- duration note: scene smoke took `1.7s`, gameplay smoke took `16.302s`
- summary report: `/tmp/umuty_real_production_10_full_qa_fixed/full_qa_summary.json`

Latest known clean filtered run:
- command: `python3 scripts/run_all_qa.py --games merge-shitpost-market --output-dir /tmp/umuty_filtered_full_qa_merge --scene-timeout 30 --gameplay-timeout 60 --label=filtered_full_qa_merge`
- result: `6` QA steps passed, `0` failures
- filtered Godot result: Merge scene smoke passed and Merge gameplay smoke passed with `7` gameplay steps
- summary report: `/tmp/umuty_filtered_full_qa_merge/full_qa_summary.json`

Latest known clean expanded Android gate:
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_full_qa_with_android_launch_perf_warned --label=with_android_launch_perf_warned_full_qa --with-android-launch --with-android-performance --android-apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android`
- result: `7` QA steps passed, `0` failures
- Appium Android launch result: `4` games passed, `0` failures on `emulator-5554`
- Android performance smoke result: `4` games passed, `0` failures, frame-sample warning recorded for longer gameplay trace follow-up

## Known Non-Fatal Godot Warning
Headless runs currently print a Godot exit warning similar to:

```text
WARNING: ObjectDB instances leaked at exit
ERROR: resources still in use at exit
```

Current handling:
- this is treated as non-fatal if the process return code is `0`
- smoke JSON `failures` must still be empty
- this should be revisited later, but it is not blocking current gameplay/data validation

Mobile export commands may also print an `adb` daemon connection warning if no Android device/emulator is running. Current handling:
- this is non-fatal only when Godot returns `0` and the expected APK/Xcode artifact exists
- actual device launch remains a separate Appium/emulator gate

## Current Mobile Export Coverage Added
Real package export smoke is now available:

```bash
python3 scripts/run_mobile_export_smoke.py --output-dir /tmp/umuty_mobile_export_smoke
```

This validates:
- mobile export preset integrity through `scripts/validate_mobile_exports.py`
- local Android Gradle template readiness through `scripts/ensure_android_build_templates.py`
- Android debug APK export for all four games
- iOS Xcode project export for all four games

Latest known clean mobile export smoke:
- Android command: `python3 scripts/run_mobile_export_smoke.py --platform android --output-dir /tmp/umuty_mobile_export_smoke_after_android_refresh`
- Android APKs passed: Meme Dash Arena `79,404,145` bytes, Merge Meme Market `79,362,146` bytes, Parkour Fail Simulator `79,416,516` bytes, Chaos Street Arena `79,786,247` bytes
- iOS command: `python3 scripts/run_mobile_export_smoke.py --platform ios --output-dir /tmp/umuty_mobile_export_smoke_after_ios_runtime_fix`
- iOS Xcode project folders passed: all four games produced valid project directories with `30` files each
- iOS App Store icons are generated as opaque `RGB` PNGs; the previous `icons/app_store_1024x1024 must be opaque` warning is cleared
- Android export smoke now clears per-project Gradle cache folders before each APK build and uses local Gradle stability settings from `scripts/ensure_android_build_templates.py`
- Android summary report: `/tmp/umuty_mobile_export_smoke_after_android_refresh/mobile_export_smoke_summary.json`
- iOS summary report: `/tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/mobile_export_smoke_summary.json`

Android build templates are intentionally generated locally under each `games/<slug>/godot/android/build/` directory. Those folders contain large Godot `.aar` files and are ignored by git; rerun `python3 scripts/ensure_android_build_templates.py` after a clean clone or Godot template update.

## Current Appium Android Launch Coverage Added
Real emulator/device launch smoke is now available:

```bash
python3 scripts/run_appium_android_launch_smoke.py --apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android --output-dir /tmp/umuty_appium_android_launch_smoke
```

This validates:
- a connected Android emulator/device is booted and unlocked
- each debug APK installs cleanly
- Appium `UiAutomator2` can create a session for the app
- the Godot launcher activity starts and leaves a running process
- a screenshot can be captured for each launched app
- Android crash buffer does not contain a package crash during launch

Latest known clean Appium Android launch smoke:
- command: `python3 scripts/run_appium_android_launch_smoke.py --serial emulator-5554 --apk-dir /tmp/umuty_mobile_export_smoke_after_android_refresh/android --output-dir /tmp/umuty_appium_android_launch_smoke_after_android_refresh`
- result: `4` games passed, `0` failures
- Meme Dash Arena: passed
- Merge Meme Market: passed
- Parkour Fail Simulator: passed
- Chaos Street Arena: passed
- summary report: `/tmp/umuty_appium_android_launch_smoke_after_android_refresh/appium_android_launch_smoke_summary.json`

## Current Android Performance Coverage Added
Quick Android launch performance evidence is now available:

```bash
python3 scripts/run_android_performance_smoke.py --apk-dir /tmp/umuty_mobile_export_smoke_stable_gradle/android --output-dir /tmp/umuty_android_performance_smoke
```

This validates:
- each APK installs and launches on a connected Android emulator/device
- process remains alive after launch
- screenshot capture works
- `dumpsys meminfo` is captured and parsed for `TOTAL PSS`
- `dumpsys gfxinfo` and `framestats` are captured for later inspection
- crash buffer is saved and checked for launch-time fatal errors

Latest known clean Android performance smoke:
- command: `python3 scripts/run_android_performance_smoke.py --serial emulator-5554 --apk-dir /tmp/umuty_mobile_export_smoke_after_android_refresh/android --output-dir /tmp/umuty_android_performance_smoke_after_android_refresh --sample-seconds 8`
- Meme Dash Arena: passed, launch PSS `94.2 MB`
- Merge Meme Market: passed, launch PSS `108.5 MB`
- Parkour Fail Simulator: passed, launch PSS `98.6 MB`
- Chaos Street Arena: passed, launch PSS `132.7 MB`
- summary report: `/tmp/umuty_android_performance_smoke_after_android_refresh/android_performance_smoke_summary.json`
- warning: each app captured only `3-4` rendered frames during the short launch sample; use a longer gameplay `gfxinfo` or Perfetto pass before making final jank/FPS claims

## Current iOS Xcode Build Probe Added
Exported iOS Xcode project build probing is now available:

```bash
python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_stable_gradle/ios --output-dir /tmp/umuty_ios_xcode_build_smoke_current
python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_stable_gradle/ios --output-dir /tmp/umuty_ios_simulator_build_probe_current --destination 'generic/platform=iOS Simulator' --allow-blocked
```

This validates:
- each exported `.xcodeproj` exists
- each Xcode scheme can be listed
- `xcodebuild` is attempted for all four games
- environment evidence is captured: Xcode version, selected developer dir, SDKs, simulator runtimes, available simulators, and free disk
- known external blockers are classified instead of being mistaken for game-specific failures

Latest iOS device-destination probe:
- command: `python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/ios --output-dir /tmp/umuty_ios_xcode_build_smoke_after_runtime_install`
- result: `4` passed, `0` blocked, `0` failed
- summary report: `/tmp/umuty_ios_xcode_build_smoke_after_runtime_install/ios_xcode_build_smoke_summary.json`

Latest iOS simulator-destination probe:
- command: `python3 scripts/run_ios_xcode_build_smoke.py --ios-project-dir /tmp/umuty_mobile_export_smoke_after_ios_runtime_fix/ios --output-dir /tmp/umuty_ios_simulator_build_probe_after_runtime_install_classified --destination 'generic/platform=iOS Simulator' --allow-blocked`
- result: `0` passed, `4` blocked, `0` failed
- blockers for all four games: `ios_simulator_architecture_mismatch`, `ios_simulator_link_failure`
- summary report: `/tmp/umuty_ios_simulator_build_probe_after_runtime_install_classified/ios_xcode_build_smoke_summary.json`

Important release caveats:
- Godot stable iOS export documentation checked on `2026-05-20` states that exporting for the iOS simulator is currently not supported: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html
- Xcode iOS `26.5` simulator runtime was installed successfully on `2026-05-21`; a duplicate unusable runtime entry was removed first with `xcrun simctl runtime delete`
- final iOS release still requires a real Apple Team ID, signing assets, and signed real-device install/launch or archive validation

Latest post-probe scene smoke:
- command: `python3 scripts/run_godot_scene_smoke.py --output /tmp/umuty_scene_smoke_after_ios_probe_120.json --timeout 120`
- result: `4` games passed, `0` failures
- note: the short `30` second scene timeout was not enough immediately after Xcode platform probing, but the normal `120` second QA timeout passed

## Current Store Metadata Coverage Added
Store-facing metadata is now tracked under `store/`:

```bash
python3 scripts/generate_store_metadata.py
python3 scripts/validate_store_metadata.py
python3 scripts/validate_store_metadata.py --deep-images
python3 scripts/validate_store_metadata.py --strict
```

This validates:
- English and Turkish store listing JSON exists for all four games
- conservative store text limits are respected: app name `<= 30`, subtitle `<= 30`, short description `<= 80`, full description `<= 4000`
- iOS keyword text stays within `100` characters
- repo privacy policy files exist in English and Turkish
- current privacy declarations state offline-first, no ads, no IAP, no account, no user data collection/sharing, and no tracking
- age-rating notes document questionnaire assumptions and manual review blockers
- generated store screenshots exist for all four games
- generated App Store icon, Google Play icon, and Google Play feature graphic assets exist for all four games
- default image validation is intentionally structural and fast: manifest width/height, file presence, file size, and provenance
- `--deep-images` additionally reads PNG headers to verify actual dimensions and RGB mode

Latest structural run:
- command: `python3 scripts/generate_store_metadata.py && python3 scripts/generate_store_screenshots.py && python3 scripts/generate_store_listing_assets.py && python3 scripts/validate_store_metadata.py`
- result: passed for all four games

Latest validator hardening run:
- command: `python3 -m py_compile scripts/validate_store_metadata.py scripts/run_ios_xcode_build_smoke.py scripts/run_all_qa.py && python3 scripts/validate_store_metadata.py`
- result: structural store validation passed for all four games

Latest strict run:
- command: `python3 scripts/validate_store_metadata.py --strict`
- expected result today: failed because public support/privacy URLs, App Store Connect age questionnaire, Google Play Data safety, target audience, and IARC/content rating forms are not completed yet
- this is intentional; strict mode is the final release gate, not the current development gate

## Current Store Screenshot Coverage Added
Store screenshot candidates are now generated under each `store/<slug>/screenshots/` folder:

```bash
python3 scripts/generate_store_screenshots.py
python3 scripts/validate_store_metadata.py
python3 scripts/validate_store_metadata.py --deep-images
```

This validates:
- `96` generated screenshot PNGs total
- per game: `2` locales x `3` store targets x `4` screenshots = `24` screenshots
- targets: Apple iPhone 6.9 inch `1290x2796`, Apple iPad 13 inch `2064x2752`, Google Play phone `1080x1920`
- structural validation checks all screenshot files are present, non-empty, correctly sized in the manifest, and listed in `screenshot_manifest.json`
- deep image validation checks actual PNG header dimensions and `RGB` mode
- Noto Sans OFL font files are present under `store/fonts/` so Turkish text renders correctly

Important release caveat:
- these are generated store screenshot candidates using original in-repo Umuty art and layouts
- strict final release should compare/replace them with live gameplay captures from polished scenes before upload
- Apple screenshot sizes are based on App Store Connect screenshot specifications checked on `2026-05-20`
- Google Play phone screenshot target uses a common `1080x1920` 9:16 phone format within Google Play preview asset requirements checked on `2026-05-20`

## Current Store Listing Asset Coverage Added
Store listing icon and feature graphic candidates are now generated under each `store/<slug>/` folder:

```bash
python3 scripts/generate_store_listing_assets.py
python3 scripts/validate_store_metadata.py
python3 scripts/validate_store_metadata.py --deep-images
```

This validates:
- per game: App Store icon `1024x1024`, Google Play icon `512x512`, English Google Play feature graphic `1024x500`, and Turkish Google Play feature graphic `1024x500`
- structural validation checks all listing assets are present, non-empty, correctly sized in the manifest, and listed in `listing_asset_manifest.json`
- deep image validation checks actual PNG header dimensions and `RGB` mode
- all generated listing assets are marked `internal_original`
- feature graphic text uses the repo-local Noto Sans OFL files under `store/fonts/`
- icon sources come from the generated per-game Godot export icon set, not third-party brand or meme imagery

Latest listing asset run:
- command: `python3 scripts/generate_store_listing_assets.py && python3 scripts/validate_store_metadata.py`
- result: generated store listing icons and feature graphics for `4` games, then passed structural store validation for all four games

Important release caveat:
- these are generated store listing asset candidates using original in-repo Umuty art and layouts
- strict final release still needs manual human review in the real App Store Connect and Google Play Console upload previews

## Current Important Finding Fixed
The expanded Merge smoke caught a real generated content bug:
- `locked_slots` goal stages existed with `locked_slots = 0`
- this made the mission type meaningless
- `scripts/generate_stage_data.py` was fixed so locked-slot goal stages now generate actual locked slots
- stage data was regenerated
- validator and gameplay smoke passed afterward

## Current Mobile-Control Coverage Added
The latest gameplay smoke now protects the first layer of real mobile control support:
- `Meme Dash Arena` shows touch controls only during gameplay and verifies lane-left, lane-right, jump, slide, and single-lane lock behavior.
- `Parkour Fail Simulator` shows touch controls only during gameplay and verifies held left/right movement axis, grounded jump behavior, continuous rightward movement through `_process()`, and fail-to-retry restart behavior.
- `Merge Meme Market` remains board-first and touch-native by design.
- `Chaos Street Arena` already has freeplay touch/simulator panel coverage for spawn, preset, and clear actions.

## Current Merge Board Coverage Added
Merge smoke now includes natural board-action samples:
- locked-slot stages perform real adjacent merges until the unlock threshold is reached, then verify a locked slot opens
- rush-order stages perform a real high-tier adjacent merge, then verify order progress increments
- economy-push stages perform a real adjacent merge, then verify run cash increases
- solver samples now repeat deterministic adjacent merges until locked-slot, rush-order, and economy-push missions produce saved clear results

## Current Chaos Feedback Coverage Added
Chaos smoke now includes sandbox feedback telemetry:
- prop-break samples verify destroyed props, score gain, impact rings, debris bursts, and combo progress
- thrown-prop samples verify grab/throw setup, NPC damage, prop deactivation, score gain, impact rings, and debris bursts
- final Chaos smoke metrics now report peak impact, debris, prop, NPC, destruction, defeat, and combo values

## Current Parkour Motion Coverage Added
Parkour smoke now includes a real gap-jump landing sample:
- stage 1 starts from the opening platform edge
- touch-right movement is held
- the jump action is triggered
- `_process()` advances real physics frames
- the test passes only if the player lands on the next platform without failing
- timed-drop samples now land via `_process()`, trigger the drop timer, and verify the platform deactivates through process ticks
- bounce samples now land via `_process()`, verify bounce velocity, and verify the player lifts upward afterward
- fake-finish samples now move right through `_process()` until the fake finish triggers and knockback is applied

## Current Meme Runner Motion Coverage Added
Meme smoke now includes delta-based route samples:
- coin sample advances `progress` through `_process()` and verifies token collection
- hurdle sample triggers jump, advances real runner ticks, and verifies the stage stays playable
- arch sample triggers slide, advances real runner ticks, and verifies the stage stays playable

## Latest Production QA Pass
Retention/content sprint QA passed after 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_retention_sprint_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=retention_sprint`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_retention_sprint_full_qa/full_qa_summary.json`

Covered production additions:
- Meme Dash Arena finish-card collection and gallery
- Merge Meme Market collection album and shelf art
- Parkour Fail Simulator fail-gallery clips and postcards
- Chaos Street Arena saved freeplay presets and blueprint cards
- all 1440 stages received store screenshot role and tutorial tip metadata

Onboarding/milestone sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_onboarding_milestones_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=onboarding_milestones`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_onboarding_milestones_full_qa/full_qa_summary.json`

Covered production additions:
- Meme Dash Arena coach milestones and runner ribbon
- Merge Meme Market order coach milestones and ticket board
- Parkour Fail Simulator training milestones and timing ribbon
- Chaos Street Arena director milestones and arena slate

Session-polish sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_session_polish_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=session_polish`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_session_polish_full_qa/full_qa_summary.json`

Covered production additions:
- Meme Dash Arena next-action coach notes and result guidance cards
- Merge Meme Market next-order notes and storefront guidance cards
- Parkour Fail Simulator next-run notes and route guidance cards
- Chaos Street Arena director next-action notes and result-card guidance

Store-showcase sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed for all four games
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_showcase_sprint_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=showcase_sprint`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_showcase_sprint_full_qa/full_qa_summary.json`

Covered production additions:
- 11,520 store-showcase metadata fields across all 1,440 stages/missions
- runtime store showcase markers and briefing links in all four games
- stage-metadata-backed screenshot generation, now five shots per locale/target
- 120 generated store screenshot candidates with internal-original/OFL provenance

Cinematic-pulse sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- first full QA attempt: `/tmp/umuty_cinematic_pulse_full_qa/full_qa_summary.json`
- first result: repo validator, asset tooling, mobile export config, store metadata, and scene smoke passed; gameplay smoke exposed a Merge GDScript indentation parse error/timeout
- fix: corrected the Merge combo receipt draw indentation and reran Merge gameplay smoke
- command: `python3 scripts/run_gameplay_smoke.py --output /tmp/umuty_cinematic_pulse_merge_rerun.json --timeout 90 --label cinematic_pulse_fix --games merge-shitpost-market`
- result: Merge gameplay smoke passed, 8 steps
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_cinematic_pulse_full_qa_fixed --scene-timeout 60 --gameplay-timeout 90 --label=cinematic_pulse_fixed`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_cinematic_pulse_full_qa_fixed/full_qa_summary.json`

Covered production additions:
- Meme Dash Arena coin, clear, world reward, and fail cinematic pulse feedback
- Merge Meme Market merge, combo, shop upgrade, clear, and fail cinematic pulse feedback
- Parkour Fail Simulator fake-finish, checkpoint, clear, zone reward, and fail cinematic pulse feedback
- Chaos Street Arena impact-ring, freeplay preset, clear, and fail director pulse feedback with added clear/fail shake
- all four games now bind existing original/OFL audio feedback to richer runtime visual feedback without adding external assets

Tactile-feedback sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_tactile_feedback_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=tactile_feedback`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_tactile_feedback_full_qa/full_qa_summary.json`

Covered production additions:
- Meme Dash Arena runner shake/rumble draw transform for coin, clear, reward, and fail beats
- Merge Meme Market selected-cell, merged-cell, combo-wave, shop, and fail/retry Button scale feedback
- Parkour Fail Simulator world shake/rumble draw transform for fake finish, checkpoint, clear, and fail beats
- Chaos Street Arena director pulse scaling for punch, kick, grab, spawn, and freeplay touch controls
- feedback transforms reset before overlays/results where needed so readability remains stable

Story-arc sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- first full QA attempt: `/tmp/umuty_story_arc_full_qa/full_qa_summary.json`
- first result: repo validator, asset tooling, mobile export config, store metadata, and scene smoke completed, while gameplay smoke exposed GDScript indentation parse errors in the new card draw paths
- fix: corrected the affected note-card draw indent blocks in all four games and reran full QA
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_story_arc_full_qa_fixed --scene-timeout 60 --gameplay-timeout 90 --label=story_arc_fixed`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_story_arc_full_qa_fixed/full_qa_summary.json`

Covered production additions:
- 17,280 bilingual story arc metadata fields across all 1,440 stages/missions
- Meme Dash Arena runner chapter/rival/stakes/mood briefing and stage story card
- Merge Meme Market market chapter/rival/stakes/mood briefing and storefront story card
- Parkour Fail Simulator stunt chapter/rival/stakes/mood briefing and route story card
- Chaos Street Arena director chapter/rival/stakes/mood briefing and arena story card
- all story content is internal-original metadata with no third-party brand, character, or copyrighted source dependency

Setpiece-identity sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- first full QA attempt: `/tmp/umuty_setpiece_identity_full_qa/full_qa_summary.json`
- first result: repo validator, asset tooling, mobile export config, store metadata, and scene smoke completed, while gameplay smoke timed out because the new GDScript variable name `signal` collided with Godot's `signal` keyword
- fix: renamed the affected runtime color variable to `signal_color` in all four game scripts and confirmed scene output tails were parse-clean
- command: `python3 scripts/run_godot_scene_smoke.py --output /tmp/umuty_setpiece_identity_scene_fix.json --timeout 60`
- result: all four scenes passed with only known Godot headless exit warnings
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_setpiece_identity_full_qa_fixed --scene-timeout 60 --gameplay-timeout 90 --label=setpiece_identity_fixed`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_setpiece_identity_full_qa_fixed/full_qa_summary.json`

Covered production additions:
- 23,040 bilingual setpiece identity metadata fields across all 1,440 stages/missions
- Meme Dash Arena stage billboards, route pips, icon seeds, palette slots, and coin/jump/slide setpiece variants
- Merge Meme Market visible setpiece identity band with receipt tags, shelf/coupon/queue variants, and atlas-backed market icons
- Parkour Fail Simulator route markers, identity rail, and rhythm/recovery/medal/fake-finish setpiece variants
- Chaos Street Arena arena dressing, prop/crowd/hazard/boss-frame variants, and director beat pips
- all setpiece content is internal-original, brand-free, and uses existing repo-owned/OFL-safe runtime art

Mastery-contract sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_mastery_contract_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=mastery_contract`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_mastery_contract_full_qa/full_qa_summary.json`

Covered production additions:
- 20,160 bilingual mastery contract metadata fields across all 1,440 stages/missions
- Meme Dash Arena runner mastery contract card for token-route and near-miss replay goals
- Merge Meme Market storefront mastery contract card for spare-move and max-tier goals
- Parkour Fail Simulator route mastery contract card for gold-time and no-fall goals
- Chaos Street Arena director mastery contract card for combo-peak and prop-break goals
- all mastery contract content is internal-original, goal-driven, bilingual, and tied to existing stage `mastery_goals`

Audio-direction sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_audio_direction_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=audio_direction`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_audio_direction_full_qa/full_qa_summary.json`

Covered production additions:
- 20,160 bilingual audio direction metadata fields across all 1,440 stages/missions
- stage-specific music volume and pitch modulation wired into all four games
- stage-start stingers selected from existing safe SFX cues, avoiding misleading clear/win/fail cues at mission start
- audio mood, layer, event cue, and stinger details added to all stage/mission briefing text
- all audio work uses existing repo-owned/CC0-safe runtime audio and adds no new copyrighted external assets

Progression-map sprint QA passed after the next 10 production changes:
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_progression_map_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=progression_map`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_progression_map_full_qa/full_qa_summary.json`

Covered production additions:
- 20,160 bilingual progression-map metadata fields across all 1,440 stages/missions
- localized map/node/route/unlock briefing fields for every stage and mission
- stage/mission selector rows now include localized progression node labels in all four games
- visible in-game progression strips for runner, market, stunt, and director routes
- all progression content is internal-original, brand-free, and tied to current chapter/world/district/zone/map structure

Screenshot-approval-gate sprint QA passed after the next 10 production changes:
- command: `python3 -m py_compile scripts/generate_store_screenshot_approval_plan.py scripts/validate_store_metadata.py scripts/generate_store_ready_status.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: structural store validation passed for all four games, including screenshot approval plans
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_screenshot_approval_gate_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=screenshot_approval_gate`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_screenshot_approval_gate_full_qa/full_qa_summary.json`

Covered production additions:
- machine-readable screenshot approval plans for all four games, `30` candidates per game and `120` candidates total
- each screenshot plan entry tracks candidate path, locale, target, runtime project/scene/stage, acceptance criteria, replacement policy, and review evidence requirements
- screenshot manifests now link to their approval plans and expose pending approval counts
- store-ready status now reports pending screenshot approvals per game
- strict store release still requires upload-preview or live-capture evidence before clearing screenshot blockers

Store-live-capture runtime sprint QA passed after the next production block:
- command: `python3 scripts/generate_store_live_capture_jobs.py`
- result: generated live-capture job manifests for all four games
- command: `python3 scripts/run_store_live_capture_jobs.py --dry-run --output /tmp/umuty_store_live_capture_jobs_dry_run/live_capture_summary.json`
- result: all `120` live-capture jobs planned without launch
- command: `python3 scripts/run_store_live_capture_jobs.py --artifact-root /tmp/umuty_store_live_capture_jobs_gui_probe_artifacts_clean --job-id meme-dash-arena_en_google_phone_01 merge-shitpost-market_en_google_phone_01 parkur-fail-simulator_en_google_phone_01 chaos-street-arena_en_google_phone_01 --timeout 25 --output /tmp/umuty_store_live_capture_jobs_gui_probe_clean/live_capture_summary.json`
- result: passed `4/4`; each game produced a real `1080x1920` PNG plus JSON evidence packet through Godot's normal desktop renderer
- command: `python3 scripts/run_store_live_capture_jobs.py --headless --artifact-root /tmp/umuty_store_live_capture_jobs_runtime_probe_artifacts --job-id meme-dash-arena_en_google_phone_01 merge-shitpost-market_en_google_phone_01 parkur-fail-simulator_en_google_phone_01 chaos-street-arena_en_google_phone_01 --timeout 20 --output /tmp/umuty_store_live_capture_jobs_runtime_probe_classified/live_capture_summary.json`
- result: classified the expected Godot headless renderer limitation; each game exits quickly with a failed review packet explaining that headless rendering cannot provide store screenshot pixels
- command: `python3 -m py_compile scripts/generate_store_live_capture_jobs.py scripts/run_store_live_capture_jobs.py scripts/validate_store_metadata.py scripts/generate_store_ready_status.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: structural store validation passed for all four games, including live-capture job manifests
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_store_live_capture_runtime_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=store_live_capture_runtime`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_store_live_capture_runtime_full_qa/full_qa_summary.json`

Covered production additions:
- all four Godot games now accept `--store-capture` runtime args for stage/mission id, locale, output PNG path, review packet path, and target dimensions
- capture mode opens a representative gameplay state instead of a static menu and writes a JSON evidence packet with engine, stage/mission, locale, dimensions, output path, and command args
- the shared runner `scripts/run_store_live_capture_jobs.py` can dry-run all jobs, execute individual jobs, redirect probe artifacts to `/tmp`, and verify PNG dimensions/review status
- generated live-capture job manifests now carry per-job runner commands and review-packet arguments
- store-ready status now shows full QA, live-capture planning, and runtime capture probe evidence
- strict store release still requires running the remaining screenshot jobs or upload previews and marking approval entries final

Store-live-capture all-jobs sprint QA passed after the next production block:
- command: `python3 scripts/run_store_live_capture_jobs.py --timeout 60 --output /tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json`
- result: passed `120/120`; every store screenshot target produced a live runtime PNG plus JSON evidence packet under `store/<slug>/screenshots/live_captures/` and `store/<slug>/screenshots/live_capture_evidence/`
- command: `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json --dry-run`
- result: verified `120` jobs without mutating manifests
- command: `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json`
- result: applied `120` jobs as `captured_for_review`
- command: `python3 -m py_compile scripts/apply_store_live_capture_results.py scripts/run_store_live_capture_jobs.py scripts/validate_store_metadata.py scripts/generate_store_ready_status.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: structural store validation passed for all four games, including live-capture PNG/review-packet evidence
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/run_all_qa.py --output-dir /tmp/umuty_store_live_capture_all_full_qa --scene-timeout 60 --gameplay-timeout 90 --label=store_live_capture_all`
- result: repo validator, asset tooling, mobile export config, store metadata, scene smoke, and gameplay smoke all passed
- summary: `/tmp/umuty_store_live_capture_all_full_qa/full_qa_summary.json`

Covered production additions:
- `120` live runtime screenshots are now stored in the repo across four games, two locales, and Apple/Google target sizes
- every live-capture job manifest now records `captured_for_review`, `capture_result_status: passed`, verified RGB dimensions, engine version, evidence paths, and review packet status
- screenshot approval plans now link to real capture evidence while keeping final approval pending until upload-preview/readability review and reviewer/date are completed
- store-ready status now reports `0/30` pending and `30/30` captured-for-review live-capture jobs per game
- validator now rejects `captured_for_review` live-capture jobs if the PNG or review packet is missing, wrong-size, non-RGB, wrong stage, wrong locale, or not marked `passed`

Store-live-capture promotion sprint QA passed after the next production block:
- command: `python3 scripts/promote_live_captures_to_store_screenshots.py --dry-run`
- result: verified `120/120` live-capture screenshots as promotion-ready without mutating submission paths
- command: `python3 scripts/promote_live_captures_to_store_screenshots.py`
- result: promoted `120/120` verified live runtime screenshots into the actual store submission screenshot paths
- command: `python3 -m py_compile scripts/promote_live_captures_to_store_screenshots.py scripts/validate_store_metadata.py scripts/generate_store_ready_status.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: structural store validation passed for all four games, including live-promoted candidate SHA, RGB, dimension, stage, locale, and review-packet checks
- command: `python3 scripts/validate_repo.py`
- result: passed

Covered production additions:
- actual store screenshot submission PNGs under `store/<slug>/screenshots/<locale>/<target>/` are now exact SHA-256 matches of verified live runtime captures
- screenshot manifests now record `submission_source: verified_live_runtime_capture`, live source path, review packet path, candidate/live SHA-256, file size, RGB mode, engine version, stage id, locale, and promotion time
- screenshot approval plans now move from `pending_live_capture_review` to `pending_upload_preview_review`, reflecting that the remaining blocker is store upload-preview crop/readability review rather than missing live capture evidence
- `store/LIVE_CAPTURE_PROMOTION.md` summarizes `120/120` promoted submission screenshots and `120/120` pending upload-preview approvals
- store-ready status now reports each game as `30/30` live-promoted submission screenshots while keeping screenshot approval pending until reviewer/date/final decision are completed

Mobile export evidence sprint QA passed after the next production block:
- command: `python3 scripts/run_mobile_export_smoke.py --platform android --output-dir /tmp/umuty_mobile_export_smoke_live_promoted --android-timeout 900`
- result: passed; produced 4 Android debug APKs
- command: `python3 scripts/run_mobile_export_smoke.py --platform ios --output-dir /tmp/umuty_mobile_export_smoke_live_promoted --ios-timeout 420 --skip-template-install`
- result: passed; produced 4 iOS exported project folders
- command: `python3 scripts/run_mobile_export_smoke.py --output-dir /tmp/umuty_mobile_export_smoke_live_promoted_all --android-timeout 900 --ios-timeout 420`
- result: passed `10/10`; produced 4 Android APKs and 4 iOS Xcode project exports in one report
- summary: `/tmp/umuty_mobile_export_smoke_live_promoted_all/mobile_export_smoke_summary.json`
- command: `python3 scripts/run_appium_android_launch_smoke.py --apk-dir /tmp/umuty_mobile_export_smoke_live_promoted_all/android --output-dir /tmp/umuty_appium_android_launch_smoke_live_promoted`
- result: failed/classified; no connected Android device/emulator was available after the local AVD failed to attach to ADB
- command: `python3 scripts/run_android_performance_smoke.py --apk-dir /tmp/umuty_mobile_export_smoke_live_promoted_all/android --output-dir /tmp/umuty_android_performance_smoke_live_promoted --sample-seconds 8`
- result: failed/classified; no connected Android device/emulator was available

Covered production additions:
- Android export blocker now has real APK evidence for all four games: `meme-dash-arena-debug.apk`, `merge-shitpost-market-debug.apk`, `parkur-fail-simulator-debug.apk`, and `chaos-street-arena-debug.apk`
- iOS export blocker now has real Godot iOS project export evidence and `.xcodeproj` folders for all four games
- store-ready status now reports Android export and iOS export as `passed` through the live-promoted all-platform export report
- Android launch and Android performance are no longer missing; they are classified as failed because no booted Android device/emulator was available
- signed iOS archive/device validation remains blocked by placeholder Apple Team ID/signing assets

Chaos 3D sandbox escalation targeted QA passed after the next production block:
- command: `python3 scripts/validate_repo.py`
- result: passed after the official market benchmark documentation and Chaos 3D runtime changes
- command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_scene_smoke.json --timeout 90`
- result: passed
- command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_gameplay_smoke.json --timeout 140 --label chaos_3d_sandbox`
- result: passed `8/8` gameplay smoke steps in `15.047s`
- command: `godot --path /Volumes/ZA/Umuty/games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1280 --store-capture-height=720 --store-capture-output=/tmp/umuty_chaos_3d_visual_probe.png --store-capture-review-packet=/tmp/umuty_chaos_3d_visual_probe.json`
- result: passed; produced a live `1280x720` visual probe with status `passed`, stage `C1-01`, `9` props, and `4` NPCs

Covered production additions:
- Chaos Street Arena now creates a real Godot 3D `SubViewport` sandbox layer from the existing 2D runtime, with 3D camera, lighting, arena floor/walls, synced player, synced props, synced NPCs, synced hazard meshes, and a larger visible 3D sandbox frame
- the old 2D arena remains as a readability/UI overlay instead of the only sandbox presentation
- docs now state that Chaos must ship with an immediate 3D sandbox baseline, while Meme, Merge, and Parkour have explicit market-escalated production requirements
- no third-party competitor art/audio/UI was imported

Market escalation runtime visual targeted QA passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator --output /tmp/umuty_market_escalation_scene_smoke.json --timeout 90`
- result: passed for Meme, Merge, and Parkour
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator --output /tmp/umuty_market_escalation_gameplay_smoke.json --timeout 140 --label market_escalation_visuals`
- result: Meme passed `7/7`, Merge passed `8/8`, Parkour passed `10/10`
- command: `godot --path /Volumes/ZA/Umuty/games/meme-dash-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1080 --store-capture-height=1920 --store-capture-output=/tmp/umuty_meme_market_escalation_probe.png --store-capture-review-packet=/tmp/umuty_meme_market_escalation_probe.json`
- result: passed; produced a live `1080x1920` Meme visual probe for stage `W1-01`
- command: `godot --path /Volumes/ZA/Umuty/games/merge-shitpost-market/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1080 --store-capture-height=1920 --store-capture-output=/tmp/umuty_merge_market_escalation_probe.png --store-capture-review-packet=/tmp/umuty_merge_market_escalation_probe.json`
- result: passed; produced a live `1080x1920` Merge visual probe for stage `D1-01`
- command: `godot --path /Volumes/ZA/Umuty/games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1280 --store-capture-height=720 --store-capture-output=/tmp/umuty_parkour_market_escalation_probe.png --store-capture-review-packet=/tmp/umuty_parkour_market_escalation_probe.json`
- result: passed; produced a live `1280x720` Parkour visual probe for stage `Z1-01`
- command: `python3 scripts/validate_repo.py`
- result: passed

Covered production additions:
- Meme Dash Arena now has a 2.5D perspective route layer with vanishing-point lane rails, moving road panels, and gate hoops.
- Merge Meme Market now has tactile board depth with cell bevels, board extrusion, selection glow, and shelf-like shadows.
- Parkour Fail Simulator now has course perspective rails, depth bands, and side extrusion behind active platforms.
- These additions use repo-owned code-drawn visuals only and do not import competitor assets.

Motion polish runtime targeted QA passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_motion_polish_scene_smoke.json --timeout 90`
- result: passed for all four games
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_motion_polish_gameplay_smoke.json --timeout 160 --label motion_polish_runtime`
- result: Meme passed `7/7`, Merge passed `8/8`, Parkour passed `10/10`, Chaos passed `8/8`
- command: `godot --path /Volumes/ZA/Umuty/games/meme-dash-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1080 --store-capture-height=1920 --store-capture-output=/tmp/umuty_meme_motion_polish_probe.png --store-capture-review-packet=/tmp/umuty_meme_motion_polish_probe.json`
- result: passed; produced a live `1080x1920` Meme visual probe for stage `W1-01`
- command: `godot --path /Volumes/ZA/Umuty/games/merge-shitpost-market/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1080 --store-capture-height=1920 --store-capture-output=/tmp/umuty_merge_motion_polish_probe.png --store-capture-review-packet=/tmp/umuty_merge_motion_polish_probe.json`
- result: passed; produced a live `1080x1920` Merge visual probe for stage `D1-01`
- command: `godot --path /Volumes/ZA/Umuty/games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1280 --store-capture-height=720 --store-capture-output=/tmp/umuty_parkour_motion_polish_probe.png --store-capture-review-packet=/tmp/umuty_parkour_motion_polish_probe.json`
- result: passed; produced a live `1280x720` Parkour visual probe for stage `Z1-01`
- command: `godot --path /Volumes/ZA/Umuty/games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1280 --store-capture-height=720 --store-capture-output=/tmp/umuty_chaos_motion_polish_probe.png --store-capture-review-packet=/tmp/umuty_chaos_motion_polish_probe.json`
- result: passed; produced a live `1280x720` Chaos visual probe for stage `C1-01`, with `9` props and `4` NPCs

Covered production additions:
- Meme runner draw now has run-cycle bob, limb/foot swing, jump stretch, and slide squash tied to gameplay state.
- Merge item icons now lift, squash, and cast stronger shadows when selected or in merge feedback.
- Parkour runner draw now leans and changes pose for velocity, airborne state, and fail results.
- Chaos 3D sandbox now has player/action camera follow, 3D prop carried/thrown bounce, NPC breathing/state scale, and 3D player attack pulse.
- Visual probe review noted that Meme still needs a later store-shot composition cleanup for its right-side viewport/capture margin.

Meme store screenshot composition refresh passed after the next production block:
- command: `godot --path /Volumes/ZA/Umuty/games/meme-dash-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-width=1080 --store-capture-height=1920 --store-capture-output=/tmp/umuty_meme_capture_margin_fix_probe.png --store-capture-review-packet=/tmp/umuty_meme_capture_margin_fix_probe.json`
- result: passed; visual review confirmed the previous right-side blank/capture-margin issue is not present in the refreshed `1080x1920` output
- command: `python3 scripts/run_store_live_capture_jobs.py --games meme-dash-arena --timeout 60 --output /tmp/umuty_meme_capture_margin_fix_live_capture/live_capture_summary.json`
- result: passed `30/30` Meme live-capture jobs
- command: `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_meme_capture_margin_fix_live_capture/live_capture_summary.json --games meme-dash-arena --dry-run`
- result: verified `30` Meme jobs without mutation
- command: `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_meme_capture_margin_fix_live_capture/live_capture_summary.json --games meme-dash-arena`
- result: applied `30` Meme live-capture jobs to the screenshot manifests
- command: `python3 scripts/promote_live_captures_to_store_screenshots.py --games meme-dash-arena --dry-run`
- result: verified `30` Meme promotion candidates
- command: `python3 scripts/promote_live_captures_to_store_screenshots.py --games meme-dash-arena`
- result: promoted `30` refreshed Meme live captures into actual store submission screenshot paths
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_capture_margin_fix_scene_smoke.json --timeout 90`
- result: Meme scene smoke passed
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_capture_margin_fix_gameplay_smoke.json --timeout 140 --label meme_capture_margin_fix`
- result: Meme gameplay smoke passed `7/7`
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Meme store-capture saving now records raw image dimensions and a normalization mode, and can crop a larger captured viewport to the requested top-left design-safe store area before resizing fallback.
- All `30` Meme store submission screenshots were regenerated from live runtime captures and re-promoted to the actual submission paths.
- Visual review of `store/meme-dash-arena/screenshots/en/google_phone/01.png` confirmed the previously observed right-side capture margin is gone.

Landscape store screenshot portrait composition refresh passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator chaos-street-arena --output /tmp/umuty_landscape_portrait_tail_scene_smoke.json --timeout 90`
- result: Parkour and Chaos scene smoke passed after adding the portrait showcase-tail drawing functions
- command: `godot --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_parkour_portrait_tail_probe.png --store-capture-review-packet=/tmp/umuty_parkour_portrait_tail_probe.json --store-capture-width=1080 --store-capture-height=1920`
- result: passed; visual review confirmed the previous blank lower portrait area is now filled by live runtime course/showcase art
- command: `godot --path games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_chaos_portrait_tail_probe.png --store-capture-review-packet=/tmp/umuty_chaos_portrait_tail_probe.json --store-capture-width=1080 --store-capture-height=1920`
- result: passed after renaming a temporary `signal` variable that conflicted with GDScript; visual review confirmed the previous blank lower portrait area is now filled by live runtime sandbox/showcase art
- command: `python3 scripts/run_store_live_capture_jobs.py --games parkur-fail-simulator chaos-street-arena --timeout 60 --output /tmp/umuty_landscape_portrait_tail_live_capture/live_capture_summary.json`
- result: passed `60/60` Parkour and Chaos live-capture jobs
- command: `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_landscape_portrait_tail_live_capture/live_capture_summary.json --games parkur-fail-simulator chaos-street-arena --dry-run`
- result: verified `60` jobs without mutation
- command: `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_landscape_portrait_tail_live_capture/live_capture_summary.json --games parkur-fail-simulator chaos-street-arena`
- result: applied `60` live-capture jobs to the screenshot manifests
- command: `python3 scripts/promote_live_captures_to_store_screenshots.py --games parkur-fail-simulator chaos-street-arena --dry-run`
- result: verified `60` promotion candidates after applying live-capture evidence
- command: `python3 scripts/promote_live_captures_to_store_screenshots.py --games parkur-fail-simulator chaos-street-arena`
- result: promoted `60` refreshed Parkour/Chaos live captures into actual store submission screenshot paths
- command: `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_meme_capture_margin_fix_live_capture/live_capture_summary.json --games meme-dash-arena`
- result: restored Meme live-capture job status after a manifest regeneration reset
- command: `python3 scripts/apply_store_live_capture_results.py --summary /private/tmp/umuty_store_live_capture_jobs_all_gui/live_capture_summary.json --games merge-shitpost-market`
- result: restored Merge live-capture job status after a manifest regeneration reset
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed after the Meme/Merge status restoration
- command: `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator chaos-street-arena --output /tmp/umuty_landscape_portrait_tail_scene_smoke_final.json --timeout 90`
- result: Parkour and Chaos scene smoke passed
- command: `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator chaos-street-arena --output /tmp/umuty_landscape_portrait_tail_gameplay_smoke.json --timeout 160 --label landscape_portrait_tail`
- result: Parkour passed `10/10`; Chaos passed `8/8`
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Parkour store-capture mode now fills tall portrait targets below the landscape gameplay area with repo-owned course-depth rails, platform rows, medal panels, glow layers, and stage-progression art.
- Chaos store-capture mode now fills tall portrait targets below the 3D sandbox arena with repo-owned prop/NPC/hazard rows, neon rain, control-panel art, and runtime atlas icons.
- All `60` Parkour/Chaos store submission screenshots were regenerated from live runtime captures and re-promoted to the actual submission paths.
- Visual review of `store/parkur-fail-simulator/screenshots/en/google_phone/01.png` and `store/chaos-street-arena/screenshots/en/google_phone/01.png` confirmed the previous gray blank lower portrait area is gone.
- No competitor art, screenshots, UI, sounds, item chains, logos, characters, or third-party copyrighted assets were imported.

Four-game runtime feedback polish passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_four_game_feedback_scene_smoke.json --timeout 90`
- result: passed for all four games
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_four_game_feedback_gameplay_smoke.json --timeout 180 --label four_game_feedback_runtime`
- result: Meme passed `7/7`; Merge passed `8/8`; Parkour passed `10/10`; Chaos passed `8/8`
- command: `godot --path games/meme-dash-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_meme_feedback_probe.png --store-capture-review-packet=/tmp/umuty_meme_feedback_probe.json --store-capture-width=1080 --store-capture-height=1920`
- result: passed; produced a live `1080x1920` Meme feedback probe
- command: `godot --path games/merge-shitpost-market/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_merge_feedback_probe.png --store-capture-review-packet=/tmp/umuty_merge_feedback_probe.json --store-capture-width=1080 --store-capture-height=1920`
- result: passed; produced a live `1080x1920` Merge feedback probe
- command: `godot --path games/parkur-fail-simulator/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_parkour_feedback_probe.png --store-capture-review-packet=/tmp/umuty_parkour_feedback_probe.json --store-capture-width=1080 --store-capture-height=1920`
- result: passed; visual review confirmed the refreshed Parkour composition still fills the portrait target cleanly
- command: `godot --path games/chaos-street-arena/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_chaos_feedback_probe.png --store-capture-review-packet=/tmp/umuty_chaos_feedback_probe.json --store-capture-width=1080 --store-capture-height=1920`
- result: passed; visual review confirmed the refreshed Chaos composition still fills the portrait target cleanly
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Meme coin collection now triggers a route pickup feedback layer with radial glow, comic burst rays, and collected-token coin pips tied to the actual pickup position.
- Merge rush-order completions now trigger an order ticket/coin burst above the completed board cell, alongside the existing merge/combo feedback.
- Parkour platform landings now trigger landing dust, shock arcs, bounce springs, and drop-platform crack feedback, while fail results get a stronger non-text impact card layer.
- Chaos prop destruction now records the broken prop material and draws a material-aware break overlay for glass, metal, wood, rubber, and generic props.
- No competitor art, screenshots, UI, sounds, item chains, logos, characters, or third-party copyrighted assets were imported.

Four-game authored runtime asset polish passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena chaos-street-arena --output /tmp/umuty_authored_runtime_asset_scene_smoke_meme_chaos_fix.json --timeout 60`
- result: Meme and Chaos scene smoke passed after fixing new GDScript parse issues in the authored runtime-asset pass
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_authored_runtime_asset_scene_smoke_v3.json --timeout 90`
- result: passed for all four games after the authored runtime-asset parse fixes
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_authored_runtime_asset_gameplay_smoke_v3.json --timeout 90 --label authored_runtime_asset_polish_v3`
- result: Meme passed `7/7`; Merge passed `8/8`; Parkour passed `10/10`; Chaos passed `8/8`
- command: `godot --headless --path games/<slug>/godot --scene res://scenes/main.tscn -- --store-capture --store-capture-stage=1 --store-capture-locale=en --store-capture-output=/tmp/umuty_authored_asset_<slug>_probe.png --store-capture-review-packet=/tmp/umuty_authored_asset_<slug>_probe.json --store-capture-width=1080 --store-capture-height=1920`
- result: expected headless renderer limitation packets were written for all four probe attempts; this local headless path cannot provide screenshot pixels, while the separate live-capture pipeline remains the store screenshot evidence path
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Meme now uses state-based runner atlas frames, a four-frame runner motion trail, per-entity obstacle telegraphs, and mutator screen effects for low gravity, jump-disabled, and single-lane stages.
- Merge now draws authored family-specific silhouettes over active and preview board items so item tiers no longer read as only generic numbered/colored cells.
- Parkour moving platforms now receive obstacle-specific setpiece rigs: drop bolts/timer arcs, bounce springs, swing gantries/cables, narrow rails, and roller details.
- Chaos 3D sandbox entities now use cached mesh families for props, NPC archetypes, bosses, and hazards; mesh assignment is guarded by type metadata to avoid needless per-frame churn.
- `scripts/run_gameplay_smoke.py` now clears stale per-game reports before each run and kills timed-out Godot process groups, preventing stale JSON from being mistaken for a fresh pass.
- No competitor art, screenshots, UI, sounds, item chains, logos, characters, or third-party copyrighted assets were imported.

Four-game success feedback polish passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_feedback_scene_smoke.json --timeout 90`
- result: passed for all four games
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_feedback_gameplay_smoke.json --timeout 120 --label success_feedback_runtime`
- result: Meme passed `7/7`; Merge passed `8/8`; Parkour passed `10/10`; Chaos passed `8/8`
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Meme successful arch slides and hurdle jumps now mark the obstacle as passed and trigger a near-miss success burst with lane-colored speed streaks, radial glow, atlas badge, chain pips, flash, and action audio.
- Merge active combo streaks now draw a combo ladder meter under the board, with filled pips, receipt stamps, gloss, and bonus coins when the existing receipt combo reward fires.
- Parkour platform landings now compute center-line landing quality and trigger clean-landing rings, timing ticks, atlas badge, flash, and a stronger cue for high-quality landings.
- Chaos combo chains now trigger a style-rank flare above the player with rank pips, burst rays, atlas badge, and periodic alarm cue on higher chains.
- No competitor art, screenshots, UI, sounds, item chains, logos, characters, or third-party copyrighted assets were imported.

Four-game dedicated success SFX variants passed after the next production block:
- command: `python3 scripts/generate_sfx_variants.py`
- result: regenerated internal-original SFX variants; totals are Meme `15` WAVs, Merge `12` WAVs, Parkour `12` WAVs, and Chaos `33` WAVs after adding the new cue families
- command: `env HOME=/tmp/umuty-godot-meme-audio-success godot --headless --path games/meme-dash-arena/godot --import --quit-after 2`
- result: imported the three new `dash_near_miss` WAV files and created Godot import metadata
- command: `env HOME=/tmp/umuty-godot-merge-audio-success godot --headless --path games/merge-shitpost-market/godot --import --quit-after 2`
- result: imported the three new `merge_combo` WAV files and created Godot import metadata; the external `adb` daemon warning was non-blocking
- command: `env HOME=/tmp/umuty-godot-parkour-audio-success godot --headless --path games/parkur-fail-simulator/godot --import --quit-after 2`
- result: imported the three new `parkour_clean_land` WAV files and created Godot import metadata; the external `adb` daemon warning was non-blocking
- command: `env HOME=/tmp/umuty-godot-chaos-audio-success godot --headless --path games/chaos-street-arena/godot --import --quit-after 2`
- result: imported the three new `chaos_style_rank` WAV files and created Godot import metadata; the external `adb` daemon warning was non-blocking
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_audio_scene_smoke.json --timeout 90`
- result: passed for all four games
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_success_audio_gameplay_smoke.json --timeout 120 --label success_audio_runtime`
- result: Meme passed `7/7`; Merge passed `8/8`; Parkour passed `10/10`; Chaos passed `8/8`
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Meme now has `dash_near_miss` as a dedicated internal-original cue family with three generated WAV variants, source/provenance JSON, manifest entries, and runtime routing for successful arch/hurdle near-miss reads.
- Merge now has `merge_combo` as a dedicated internal-original cue family with three generated WAV variants, source/provenance JSON, manifest entries, and runtime playback when combo bonus rewards fire.
- Parkour now has `parkour_clean_land` as a dedicated internal-original cue family with three generated WAV variants, source/provenance JSON, manifest entries, and runtime playback for clean landing quality feedback.
- Chaos now has `chaos_style_rank` as a dedicated internal-original cue family with three generated WAV variants, source/provenance JSON, manifest entries, and runtime playback for style-rank flares while alarm cues remain reserved for higher chains.
- Godot `.wav.import` metadata was refreshed for all twelve new cue variants before closing the block.
- No external audio was imported; all new WAVs are generated from repo-owned procedural seeds and recorded as internal-original assets.

Four-game mobile feedback/accessibility polish passed after the next production block:
- command: `python3 -m json.tool games/meme-dash-arena/godot/data/localization.json >/tmp/meme_loc_check.json && python3 -m json.tool games/merge-shitpost-market/godot/data/localization.json >/tmp/merge_loc_check.json && python3 -m json.tool games/parkur-fail-simulator/godot/data/localization.json >/tmp/parkour_loc_check.json && python3 -m json.tool games/chaos-street-arena/godot/data/localization.json >/tmp/chaos_loc_check.json`
- result: all four localization JSON files parsed successfully after adding new EN/TR feedback settings labels
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_mobile_feedback_scene_smoke.json --timeout 90`
- result: passed for all four games
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_mobile_feedback_gameplay_smoke.json --timeout 140 --label mobile_feedback_runtime`
- result: Meme passed `7/7`; Merge passed `8/8`; Parkour passed `10/10`; Chaos passed `8/8`
- command: `python3 scripts/validate_repo.py`
- result: passed
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Meme, Merge, and Parkour now expose compact bilingual haptic and soft-FX toggles in the live header UI, backed by `SaveBus` persistence.
- Chaos now exposes a third pause-menu quick toggle for haptics alongside SFX and shake, and gameplay smoke verifies all three pause toggles persist.
- Runtime events now trigger tuned haptic pulses: runner jump/slide/coin/near-miss/win/fail, merge select/merge/combo/order/shop/win/fail, parkour jump/clean-land/bounce/checkpoint/respawn/fake-finish/win/fail, and Chaos style-rank/impact/throw/break/clear/fail.
- Soft-FX mode reduces flash, pulse, and shake intensity in the 2D games while keeping gameplay feedback readable; Chaos keeps haptics independent from the shake toggle so players can reduce camera motion without losing touch feedback.
- No new third-party assets were imported; this is a repo-owned runtime mobile-feel and accessibility pass.

Chaos 3D sandbox freeplay escalation passed after the next production block:
- command: `python3 -m json.tool games/chaos-street-arena/godot/data/localization.json`
- result: Chaos localization JSON parsed successfully after adding new EN/TR freeplay hazard, prop, and NPC labels
- command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_freeplay_hazard_scene_smoke.json --timeout 90`
- result: Chaos scene smoke passed in `1.213s`
- command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_freeplay_hazard_gameplay_smoke_final.json --timeout 150 --label chaos_freeplay_hazard_sandbox_final`
- result: Chaos gameplay smoke passed `8/8`; detailed Godot report showed `direct_spawn_extras: 3`, `peak_extras: 18`, `props_peak: 18`, `npcs_peak: 10`, `hazards_peak: 4`, `impact_peak: 18`, and `debris_peak: 115`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Chaos freeplay panel now supports selectable prop, NPC, and hazard spawning, so sandbox play can actively build a 3D chaos scene rather than relying only on mission-authored props.
- Runtime limits were expanded to `24` active props, `16` active NPCs, and `6` active hazards, with reusable inactive freeplay slots to keep long sandbox sessions inside the 3D node pool.
- New repo-owned prop families were added to 2D/3D runtime handling: arcade cabinet, office chair, gym bag, food tray, laundry cart, neon totem, toy block, and camera tripod.
- New repo-owned NPC archetypes were added to 2D/3D runtime handling: foam thrower, tray vendor, referee, and camera fan.
- Throwers launch hostile foam props at the player, vendors drop usable tray props, camera/hype archetypes feed style-score rhythm, and freeplay presets now include hazard blueprints.
- No new third-party assets were imported; this is an internally original Godot primitive/runtime sandbox content pass.

Chaos 3D break-state debris escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_break_debris_scene_smoke.json --timeout 90`
- result: Chaos scene smoke passed in `0.768s`
- command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_break_debris_gameplay_smoke.json --timeout 150 --label chaos_3d_break_debris_runtime`
- result: Chaos gameplay smoke passed `8/8`; detailed Godot report showed `chaos3d_debris_visible: 14` on the impact telemetry step and `chaos3d_debris_peak: 14`, `props_peak: 18`, `npcs_peak: 10`, `hazards_peak: 4`, `impact_peak: 18`, and `debris_peak: 115`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Chaos 3D sandbox now syncs material-aware break debris into the real `SubViewport` layer through a reusable `72`-node debris pool.
- Glass, metal, wood, rubber, and generic shard families now use distinct primitive mesh proportions, lift, rotation, scale, color, and emission treatment.
- Damaged active props now deform and glow in 3D using damage-ratio scaling, rotation, bounce, darkening, and emission so cracked/dented states read before final break.
- The impact telemetry smoke step now explicitly fails if a prop break does not produce visible 3D debris.
- No new third-party assets were imported; all break-state visuals are internal Godot primitive/runtime work.

Chaos 3D arena dressing escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_arena_dressing_scene_smoke.json --timeout 90`
- result: Chaos scene smoke passed in `1.163s`
- command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_arena_dressing_gameplay_smoke.json --timeout 170 --label chaos_3d_arena_dressing_runtime`
- result: Chaos gameplay smoke passed `8/8`; detailed Godot report showed `chaos3d_dressing_visible: 73`, `chaos3d_accent_lights: 4`, `chaos3d_debris_peak: 16`, `props_peak: 18`, `npcs_peak: 10`, `hazards_peak: 4`, `impact_peak: 18`, and `debris_peak: 115`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Chaos now builds a persistent 3D arena dressing layer from repo-authored primitive meshes: floor tiles, side bleachers, crowd cards, poster stacks, trusses, drop lights, gates, and gate signs.
- The dressing layer syncs with live Chaos intensity and palette state so crowd cards, trusses, lights, poster stacks, gate signs, and accent lights animate inside the real 3D sandbox.
- Smoke now fails if the 3D sandbox lacks the minimum dressing density or accent-light coverage.
- No new third-party assets were imported; all visuals use repo-owned Godot primitive meshes and existing runtime state.

Merge storefront/order diorama escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_storefront_scene_smoke.json --timeout 90`
- result: Merge scene smoke passed in `1.22s`
- command: `python3 scripts/run_gameplay_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_storefront_gameplay_smoke.json --timeout 150 --label merge_storefront_order_diorama_runtime`
- result: Merge gameplay smoke passed `8/8`; detailed Godot report covered adjacent merge, win/save, all five goal-type samples, locked/rush/economy mechanics, combo bonus, natural board action samples, mission solver samples, and fail return
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Merge now has a live visual recipe ticket tied to active/best tier progress.
- Merge now has a five-customer order queue whose cards react to rush orders, economy goals, locked-slot progress, move pressure, combo state, and max-tier progress.
- Merge now has a district storefront restoration diorama driven by district clear progress, shop level, and stage progression.
- No new third-party assets were imported; all visuals use repo-owned runtime drawing and the existing internal production atlas.

Parkour danger/fail-spectacle escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_danger_setpiece_scene_smoke.json --timeout 90`
- result: Parkour scene smoke passed in `1.212s`
- command: `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_danger_setpiece_gameplay_smoke.json --timeout 150 --label parkour_danger_setpiece_runtime`
- result: Parkour gameplay smoke passed `11/11`; detailed Godot report included `near_miss_style_sample` with `after_count: 1`, `after_style: 10`, `kind: air_fan`, plus the existing gap jump, obstacle motion, quick retry, and fail-result coverage

Covered production additions:
- Parkour platforms now carry gameplay-derived hazard family, danger level, and near-miss state.
- Near-miss edge passes now award run-style points and trigger visual/haptic feedback.
- Route danger meter, per-platform hazard beacons, near-miss burst, and fail ghost replay were added to the runtime scene.
- Fail gallery entries now store near-miss count and style points for richer replay/fail-comedy context.
- No new third-party assets were imported; all visuals use repo-owned runtime drawing and the existing internal Parkour production atlas.

Parkour platform identity escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_platform_identity_scene_smoke.json --timeout 90`
- result: Parkour scene smoke passed in `1.068s`
- command: `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_platform_identity_gameplay_smoke.json --timeout 150 --label parkour_platform_identity_runtime`
- result: Parkour gameplay smoke passed `12/12`; detailed Godot report included `platform_identity_visual_sample` with `decorated_platforms: 9`, `family_count: 3`, `families: [safety_pad, tape_bridge, billboard_plank]`, `decal_min: 86`, `decal_max: 135`, and `rig_peak: 4`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Parkour platforms now carry deterministic `surface_family`, `surface_index`, `decal_cell`, and `rig_tier` metadata.
- Runtime platform drawing now adds surface-specific treatments for safety pads, billboard planks, vent racks, tape bridges, foam crates, glass tiles, metro panels, and stunt mats.
- Each active platform now draws scaffold supports, cross-bracing, rig pips, and atlas-backed decal badges on top of the existing 2.5D course depth.
- Smoke now fails if active platforms do not include platform identity metadata or enough visual-family variety.
- No new third-party assets were imported; all visuals use repo-owned runtime drawing and the existing internal Parkour production atlas.

Parkour finish festival/medal gate escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_finish_festival_scene_smoke.json --timeout 90`
- result: Parkour scene smoke passed in `1.081s`
- command: `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_finish_festival_gameplay_smoke.json --timeout 170 --label parkour_finish_festival_runtime`
- result: Parkour gameplay smoke passed `13/13`; detailed Godot report included `finish_festival_visual_sample` with `family_count: 6`, `families: [camera_flash, checkpoint_crowd, fakeout_tape, medal_arch, skyline_podium, stunt_lights]`, `sample_count: 60`, `total_gates: 416`, `fakeout_profiles: 15`, and `medal_peak: 3`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Parkour finish lines now derive deterministic finish festival profiles from zone, obstacle pack, setpiece pattern, intensity, checkpoint, fake-finish, and medal target data.
- Runtime drawing replaces the simple finish flag with six internally original finish families, festival banners, medal pips, atlas badges, spotlight/spark effects, fakeout tape treatment, podium blocks, and family-specific gate decoration.
- Smoke now fails if finish family variety, gate density, medal-tier data, or fakeout profile coverage is missing.
- No new third-party assets were imported; all visuals use repo-owned Godot runtime drawing and the existing internal Parkour production atlas.

Parkour stunt pose flair escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_stunt_pose_scene_smoke.json --timeout 90`
- result: Parkour scene smoke passed in `0.907s`
- command: `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_stunt_pose_gameplay_smoke_v2.json --timeout 190 --label parkour_stunt_pose_runtime_v2`
- result: Parkour gameplay smoke passed `14/14`; detailed Godot report included `stunt_pose_visual_sample` with `family_count: 6`, `families: [bounce_flip, drop_scramble, fakeout_recovery, gap_jump, medal_sprint, speed_run]`, `sample_count: 72`, `total_trail_nodes: 658`, `max_spotlights: 10`, `medal_profiles: 72`, and `fakeout_profiles: 12`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Parkour runner spectacle now derives deterministic stunt pose profiles from obstacle pack, setpiece pattern, setpiece intensity, zone, medal pressure, and fakeout state.
- Runtime drawing adds speed-run, gap-jump, bounce-flip, drop-scramble, fakeout-recovery, and medal-sprint flair around the active runner.
- The flair layer draws trail nodes, spotlights, family color treatment, bounce arcs, drop slashes, fakeout tape, medal pips, and atlas badges tied to live speed, airborne state, fail pose, and stage profile.
- Smoke now fails if stunt pose family variety, trail-node density, spotlight range, medal profile coverage, or fakeout profile coverage regress.
- No new third-party assets were imported; all visuals use repo-owned Godot runtime drawing and the existing internal Parkour production atlas.

Parkour fail impact setpiece escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_fail_impact_scene_smoke.json --timeout 90`
- result: Parkour scene smoke passed in `0.655s`
- command: `python3 scripts/run_gameplay_smoke.py --games parkur-fail-simulator --output /tmp/umuty_parkour_fail_impact_gameplay_smoke.json --timeout 210 --label parkour_fail_impact_runtime`
- result: Parkour gameplay smoke passed `15/15`; detailed Godot report included `fail_impact_visual_sample` with `family_count: 6`, `families: [checkpoint_rewind, dust_plume, fakeout_snap, foam_crash, glass_ping, sign_slap]`, `sample_count: 96`, `total_impact_nodes: 2793`, `max_debris: 15`, `checkpoint_profiles: 35`, `fakeout_profiles: 42`, `style_count: 4`, and `styles: [bonk, dust, slide, spin]`

Covered production additions:
- Parkour fail impact profiles now derive from fail style, obstacle pack, checkpoint state, fake-finish state, setpiece pattern, setpiece intensity, zone, near-miss count, and impact position.
- Runtime fail feedback draws six internally original impact families: dust plume, sign slap, foam crash, glass ping, checkpoint rewind, and fakeout snap.
- The fail scene now adds family-specific debris, skids, rings, foam pads, glass shards, tape snaps, checkpoint rewind arrows, sign boards, atlas decals, and persistent impact pips on fail gallery cards.
- Smoke now fails if fail impact family variety, node density, debris range, checkpoint coverage, fakeout coverage, or fail-style coverage regress.
- No new third-party assets were imported; all visuals use repo-owned Godot runtime drawing and the existing internal Parkour production atlas.

Meme route tempo/pressure escalation passed after the next production block:
- debug note: the first gameplay wrapper attempt timed out because a new local variable used the reserved GDScript name `signal`; direct Godot smoke exposed the parse error and the variable was renamed to `lane_signal_color` before final validation
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_route_tempo_scene_smoke.json --timeout 90`
- result: Meme scene smoke passed in `2.231s`
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_route_tempo_gameplay_smoke.json --timeout 150 --label meme_route_tempo_runtime`
- result: Meme gameplay smoke passed `8/8`; detailed Godot report included `route_tempo_near_miss_reward` with `entity: arch`, `danger_level: 6`, `near_miss_chain: 1`, `tempo_after: 25`, `pressure_peak: 6`, and score movement from `540` to `1172`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Meme route entities now carry route family, danger level, and reward tier metadata derived from stage pressure, chunk profile, mutators, lane position, and world tier.
- Runtime now draws a route tempo meter, lane-pressure overlays, danger-tiered obstacle auras, and reward sparkles from gameplay state.
- Coin pickup and jump/slide near-miss events now add tempo points; near-miss scoring scales with danger and chain length, then contributes to score and controlled coin rewards.
- Coach milestones/notes and EN/TR runtime text now surface the new tempo/pressure layer.
- No new third-party assets were imported; all visuals use repo-owned runtime drawing and the existing internal Meme production atlas/SFX variants.

Meme atlas animation family escalation passed after the next production block:
- debug note: the first gameplay wrapper attempt timed out because direct Godot smoke exposed warning-as-error type inference in atlas range counts; both counts were changed to explicit `int` via `maxi`
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_atlas_animation_scene_smoke.json --timeout 90`
- result: Meme scene smoke passed in `1.203s`
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_atlas_animation_gameplay_smoke.json --timeout 150 --label meme_atlas_animation_family_runtime`
- result: Meme gameplay smoke passed `9/9`; detailed Godot report included `atlas_animation_family_sample` with `run_cell: 0`, `jump_cell: 6`, `slide_cell: 9`, `coin` family `reward` at variant cell `119`, `hurdle` family `jump_gate` at variant cell `34`, and `arch` family `slide_gate` at variant cell `14`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Runner draw now uses atlas-backed idle/run/jump/slide/tempo frame sets, larger pose frame stacks, afterimages, tempo pips, and tempo-reactive trail length.
- Route entities now carry animation family, variant cell, and silhouette tier metadata in addition to route family, danger level, and reward tier.
- Coins, jump gates, slide gates, and blockers now render family-specific silhouette underlays, animated atlas cells, badge cells, pips, and decals.
- No new third-party assets were imported; the pass uses the existing internal Meme production atlas and repo-owned Godot runtime drawing.

Meme world landmark/finish-tunnel escalation passed after the next production block:
- debug note: the first gameplay wrapper attempt timed out with `0` steps because direct Godot smoke exposed warning-as-error type inference on the new `seed` variable; `seed` was changed to explicit `int` before final validation
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_landmark_runway_scene_smoke_v2.json --timeout 90`
- result: Meme scene smoke passed in `0.84s`
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_landmark_runway_gameplay_smoke_v2.json --timeout 160 --label meme_landmark_runway_runtime_v2`
- result: Meme gameplay smoke passed `10/10`; detailed Godot report included `world_landmark_runway_sample` with `family_count: 6`, `families: [blockade_stack, coin_carnival, holo_arcade, jump_signal, royal_finish, slide_terminal]`, `sample_count: 54`, `total_gates: 619`, `max_tier: 6`, and `max_finish_bias: 0.595`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Meme route backgrounds now derive deterministic landmark profiles from stage/world/theme/chunk/mutator/setpiece metadata.
- Runtime drawing adds six internally original route landmark families with perspective runway gates, side modules, atlas badges, motion, glow, and finish-tunnel rings.
- Smoke now fails if the route landmark profile lacks family variety, gate density, or high-tier finish tunnel data.
- No new third-party assets were imported; all visuals use repo-owned Godot runtime drawing and the existing internal Meme production atlas.

Meme finish celebration/reward-trail escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_finish_celebration_scene_smoke.json --timeout 90`
- result: Meme scene smoke passed in `0.762s`
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_finish_celebration_gameplay_smoke_v2.json --timeout 180 --label meme_finish_celebration_runtime_v2`
- result: Meme gameplay smoke passed `11/11`; detailed Godot report included `finish_celebration_profile_sample` with `family_count: 6`, `families: [coin_parade, confetti_cannon, holo_podium, mutator_fireworks, perfect_route_carpet, world_reward_float]`, `sample_count: 72`, `total_reward_nodes: 824`, `max_banner_count: 10`, `max_trail_nodes: 16`, `mutator_profiles: 63`, and `world_reward_profiles: 6`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Meme finish celebration profiles now derive from world position, route pressure, mutators, chunk profile, setpiece pattern, and setpiece intensity.
- Runtime drawing adds six internally original finish families with reward trails, atlas badges, podium blocks, coin parades, confetti, fireworks, family banners, and world-reward sparkle treatment.
- Smoke now fails if finish celebration family variety, reward-node density, banner count, or trail range regress.
- No new third-party assets were imported; all visuals use repo-owned Godot runtime drawing and the existing internal Meme production atlas.

Meme obstacle prop rig escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_obstacle_prop_rig_scene_smoke_v2.json --timeout 90`
- result: Meme scene smoke passed in `0.656s`
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_meme_obstacle_prop_rig_gameplay_smoke_v3.json --timeout 190 --label meme_obstacle_prop_rig_runtime_v3`
- result: Meme gameplay smoke passed `12/12`; detailed Godot report included `obstacle_prop_rig_profile_sample` with `family_count: 6`, `families: [blocker_wall_rig, coin_billboard, jump_pad_rig, mutator_warning_rig, slide_gate_rig, world_billboard_rig]`, `sample_count: 480`, `total_nodes: 5510`, `max_badge_count: 6`, `mutator_profiles: 418`, and `world_billboard_profiles: 44`

Covered production additions:
- Meme route entities now derive deterministic obstacle prop rig profiles from world, mutators, entity type, danger, reward tier, lane, stage id, and serial index.
- Runtime drawing adds rig boards, rails, hinges, springs, warning nodes, side slabs, bolts, world flags, atlas badges, and badge pips for live and preview entities.
- Smoke now fails if obstacle prop rig family variety, node density, badge coverage, mutator coverage, or world billboard coverage regress.
- No new third-party assets were imported; all visuals use repo-owned Godot runtime drawing and the existing internal Meme production atlas.

Merge item discovery/album escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_item_album_scene_smoke.json --timeout 90`
- result: Merge scene smoke passed in `1.095s`
- command: `python3 scripts/run_gameplay_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_item_album_gameplay_smoke.json --timeout 150 --label merge_item_album_runtime`
- result: Merge gameplay smoke passed `9/9`; detailed Godot report included `item_album_discovery` with `album_stamps: 1`, `last_album_family: gem`, `last_album_tier: 2`, and `stamp_keys: [gem_t2]`; `stage_win_save` persisted `album_pages: 4` and `album_stamps: 1`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Merge board items now derive family, rarity, atlas cell, and stamp-key metadata from active stage/district/slot state.
- Receipt, snack, coupon, cart, coin, gem, spark, and crate families now draw distinct runtime silhouettes and discovery frames over live and preview board items.
- Successful merges now register live album stamps, show a stamp-burst animation from the merged cell, and feed the existing market pulse.
- The collection album shelf now renders saved pages plus live run discoveries, and stage-clear persistence stores stamp lists/counts inside `collection_album`.
- Store-capture setup now seeds an album discovery effect for denser screenshot frames.
- No new third-party assets were imported; all visuals use repo-owned runtime drawing and the existing internal Merge production atlas.

Merge customer avatar/order mood escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_customer_profile_scene_smoke.json --timeout 90`
- result: Merge scene smoke passed in `1.098s`
- command: `python3 scripts/run_gameplay_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_customer_profile_gameplay_smoke.json --timeout 170 --label merge_customer_profile_runtime`
- result: Merge gameplay smoke passed `10/10`; detailed Godot report included `customer_order_profile_sample` with `profile_count: 5`, `archetypes: [cart_critic, coupon_clip, crate_runner, snack_scout, spark_planner]`, `moods: [combo, curious, premium, rushed]`, `avatar_cells: [19, 41, 35, 83, 84]`, `fulfilled_slots: 1`, `progress_peak: 0.55`, and `tier_peak: 4`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Merge customer order cards now derive deterministic avatar/order mood profiles from stage, district, goal type, slot, tier, progress, and fulfilled state.
- Runtime drawing adds six internally original customer archetypes with portrait panels, accessories, mood mouths, target item badges, progress pips, urgency rings, and fulfilled sparkle.
- Smoke now fails if customer profile variety, mood variety, avatar cells, or target/progress data do not populate.
- No new third-party assets were imported; all visuals use repo-owned Godot runtime drawing and the existing internal Merge production atlas.

Merge celebration chain escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_celebration_scene_smoke_v2.json --timeout 90`
- result: Merge scene smoke passed in `0.671s`
- command: `python3 scripts/run_gameplay_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_celebration_gameplay_smoke_v2.json --timeout 180 --label merge_celebration_runtime_v2`
- result: Merge gameplay smoke passed `11/11`; detailed Godot report included `merge_celebration_profile_sample` with `family_count: 6`, `families: [cart_surge, coupon_chain, crate_firework, gem_spark, receipt_rain, snack_pop]`, `sample_count: 144`, `total_particles: 2511`, `total_ribbons: 789`, `combo_profiles: 96`, `premium_profiles: 129`, and `max_spotlights: 6`

Covered production additions:
- Merge success moments now draw a stage-aware six-family celebration layer for receipt rain, snack pop, coupon chain, cart surge, gem spark, and crate firework results.
- Runtime drawing adds cell-origin radial glow, comic bursts, board-chain ribbon links, spotlights, atlas badges, family-specific particles, and tier pips over live merge/combo moments.
- Smoke now fails if celebration family variety, particle density, ribbon/spotlight coverage, combo focus, or premium focus regress.
- No new third-party assets were imported; all visuals use repo-owned Godot runtime drawing and the existing internal Merge production atlas.

Merge market shelf ambience escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_market_shelf_ambience_scene_smoke.json --timeout 90`
- result: Merge scene smoke passed in `0.802s`
- command: `python3 scripts/run_gameplay_smoke.py --games merge-shitpost-market --output /tmp/umuty_merge_market_shelf_ambience_gameplay_smoke.json --timeout 210 --label merge_market_shelf_ambience_runtime`
- result: Merge gameplay smoke passed `12/12`; detailed Godot report included `market_shelf_ambience_sample` with `family_count: 6`, `families: [cart_lane, coupon_carousel, crate_loading, gem_case, receipt_wall, snack_stack]`, `sample_count: 144`, `total_props: 2641`, `total_signs: 513`, `premium_cases: 429`, `max_shelf_rows: 6`, `district_count: 8`, `goal_types: [economy_push, locked_slots, move_limit, rush_order, target_item]`, and `shelf_style_count: 6`

Covered production additions:
- Merge storefront ambience now derives deterministic shelf profiles from goal type, shelf style, poster motif, counter prop, district, target tier, stage position, and storefront restoration progress.
- Runtime drawing adds receipt wall, snack stack, coupon carousel, cart lane, gem case, and crate loading families inside the district storefront diorama.
- The layer draws shelf rows, product props, signage, premium glass cases, cart lanes, coupon carousel cards, crate pallets, gem sparkles, receipt strips, and atlas-backed shelf badges.
- Smoke now fails if shelf family variety, prop density, sign coverage, premium case coverage, goal coverage, or shelf-style coverage regress.
- No new third-party assets were imported; all visuals use repo-owned Godot runtime drawing and the existing internal Merge production atlas.

Chaos 3D mission setpiece escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_mission_setpieces_scene_smoke.json --timeout 90`
- result: Chaos scene smoke passed in `1.251s`
- command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_mission_setpieces_gameplay_smoke_v2.json --timeout 170 --label chaos_3d_mission_setpieces_runtime_v2`
- result: Chaos gameplay smoke passed `8/8`; detailed Godot report recorded `chaos3d_mission_setpieces_visible: 20` on the freeplay step, `26` peak in final metrics, `6` mission setpiece families, `6` mission types, `120` sampled stages, and `2298` total profile nodes across the sample
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Chaos now owns a reusable `30`-node 3D mission setpiece pool inside the real sandbox `SubViewport`.
- Destruction, brawl, combo, survive, escape, and boss missions now produce distinct 3D setpiece families: wreck stacks, brawl rings, combo relays, survival alarms, escape gates, and boss-throne frames.
- The setpiece profile is derived from existing stage metadata and syncs position, scale, color, emission, and rotation with live Chaos state.
- Smoke now fails if mission setpiece density or mission-family variety regresses.
- No new third-party assets were imported; all visuals use repo-owned Godot primitive meshes, runtime materials, and existing stage metadata.

Chaos 3D entity-detail escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_entity_detail_scene_smoke.json --timeout 90`
- result: Chaos scene smoke passed in `0.784s`
- command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_entity_detail_gameplay_smoke.json --timeout 180 --label chaos_3d_entity_detail_runtime`
- result: Chaos gameplay smoke passed `8/8`; detailed Godot report recorded `chaos3d_prop_detail_visible: 30` and `chaos3d_npc_detail_visible: 20` on the freeplay step, with final peak metrics of `39` prop detail meshes and `36` NPC detail meshes
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`

Covered production additions:
- Pooled 3D props now own child-detail meshes for trim, item badge, handle, and damage slash.
- Pooled 3D NPCs now own child-detail meshes for head, state ring, role badge, and archetype accessory.
- Runtime sync animates and colors detail children from live prop state, damage ratio, carry/throw state, NPC archetype, NPC state, and boss state.
- Smoke now fails if active prop or NPC detail mesh coverage regresses.
- No new third-party assets were imported; all visuals use repo-owned Godot primitive meshes, runtime materials, and existing gameplay metadata.

Chaos 3D combat telegraph escalation passed after the next production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_combat_telegraph_scene_smoke.json --timeout 90`
- result: Chaos scene smoke passed in `0.762s`
- command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_combat_telegraph_gameplay_smoke.json --timeout 190 --label chaos_3d_combat_telegraph_runtime`
- result: Chaos gameplay smoke passed `8/8`; detailed report recorded `chaos3d_combat_telegraphs_visible: 16` on the freeplay step, `18` peak in stress/final metrics, and `chaos3d_combat_telegraph_sample` with `family_count: 6`, `families: [boss_slam, guard_lunge, panic_wake, punch_arc, referee_zone, throw_lane]`, `sample_count: 7`, and `total_nodes: 37`

Covered production additions:
- Chaos now owns a reusable `40`-node 3D combat telegraph pool inside the real sandbox `SubViewport`.
- Boss, thrower, guard, referee, panic/escape, and close attack states now produce distinct 3D telegraph families with live range, width, urgency, color, rotation, scale, and height.
- Smoke now fails if visible combat telegraph coverage or telegraph-family variety regresses.
- No new third-party assets were imported; all visuals use repo-owned Godot primitive meshes and runtime materials.

Chaos 3D NPC action rig escalation passed after the next production block:
- debug note: the first gameplay wrapper attempt timed out with `0` steps because direct Godot smoke exposed warning-as-error type inference on the new `family_index` variable; it was changed to explicit `int` before final validation
- command: `python3 scripts/run_godot_scene_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_npc_action_rig_scene_smoke_v2.json --timeout 90`
- result: Chaos scene smoke passed in `0.842s`
- command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_chaos_3d_npc_action_rig_gameplay_smoke_v2.json --timeout 210 --label chaos_3d_npc_action_rig_runtime_v2`
- result: Chaos gameplay smoke passed `8/8`; detailed report recorded `chaos3d_npc_action_rig_visible: 20` on the freeplay step, `36` peak in stress/final metrics, and `chaos3d_npc_action_rig_sample` with `family_count: 6`, `families: [boss_power, guard_block, hype_cheer, panic_scramble, runner_dash, thrower_windup]`, `sample_count: 8`, `total_nodes: 40`, `attack_profiles: 4`, and `boss_profiles: 1`

Covered production additions:
- Chaos pooled 3D NPCs now own action rig child meshes for left arm, right arm, action cue, and action ring inside the real sandbox `SubViewport`.
- Panic, runner, hype/vendor/camera, guard/referee, thrower, and boss states now produce distinct 3D body-pose families.
- Runtime sync animates action rig position, rotation, scale, cue color, ring pulse, and urgency from live NPC archetype, state, boss flag, attack cooldown, health, mission time, and pooled node index.
- Smoke now fails if visible NPC action rig coverage or action-rig family variety regresses.
- No new third-party assets were imported; all visuals use repo-owned Godot primitive child meshes and runtime materials.

## Objective Interaction Guidance Smoke

Latest focused production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_interaction_scene_smoke.json --timeout 120`
- result: passed; Meme `0.763s`, Merge `0.713s`, Parkour `0.622s`, Chaos `0.814s`
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_objective_interaction_gameplay_smoke.json --timeout 230 --label objective_interaction_runtime`
- result: passed; Meme `17` steps in `1.035s`, Merge `18` steps in `1.011s`, Parkour `20` steps in `0.911s`, Chaos `8` steps in `15.163s`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`
- command: `git diff --check`
- result: passed with no whitespace errors
- Chaos follow-up command: `python3 scripts/run_gameplay_smoke.py --games chaos-street-arena --output /tmp/umuty_objective_interaction_chaos_gameplay_smoke_v2.json --timeout 230 --label objective_interaction_chaos_v2`
- Chaos follow-up result: passed `8` steps in `15.305s`; detailed report recorded `chaos3d_objective_interaction_cues_visible: 22` in freeplay and `25` in stress/final metrics

Covered production additions:
- Meme route objective beacons now scan upcoming live entities and draw next-interaction magnet traces, lane anchors, reward cues, hazard crosses, target rings, and atlas chips.
- Merge board objective beacons now scan real adjacent merge pairs and draw pair arcs, target-cell glows, arrowheads, and projected outcome item ghosts.
- Parkour stunt objective beacons now draw multi-platform landing forecasts with risk colors, drop/narrow warnings, bounce hints, landing shadows, and atlas decals.
- Chaos 3D now builds and syncs a `36`-node objective interaction cue pool tied to mission-specific prop, NPC, boss, exit, survival, and combo targets; smoke now records `chaos3d_objective_interaction_cues_visible`.
- No new third-party assets were imported; all visuals use repo-owned runtime drawing, primitive meshes, internal atlas references, and existing gameplay/stage metadata.

## State Readability And Reaction Forecast Smoke

Latest focused production block:
- first attempt note: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_state_readability_gameplay_smoke.json --timeout 230 --label state_readability_runtime` exposed a Meme parse-time type inference issue (`lane_x`) and timed out at `0` Meme steps; Merge, Parkour, and Chaos passed in that same attempt
- fix: `games/meme-dash-arena/godot/scripts/main.gd` now casts the blocker-lane guide x value to explicit `float`
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_state_readability_scene_smoke.json --timeout 120`
- result: passed; Meme `0.712s`, Merge `0.713s`, Parkour `0.611s`, Chaos `0.808s`
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena --output /tmp/umuty_state_readability_meme_gameplay_smoke_v2.json --timeout 120 --label state_readability_meme_v2`
- result: Meme passed `17` steps in `1.248s`
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_state_readability_gameplay_smoke_v2.json --timeout 230 --label state_readability_runtime_v2`
- result: passed; Meme `17` steps in `1.046s`, Merge `18` steps in `1.028s`, Parkour `20` steps in `0.913s`, Chaos `8` steps in `15.205s`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`
- command: `git diff --check`
- result: passed with no whitespace errors

Covered production additions:
- Meme now draws runner reaction forecasts from the closest route entity, including jump/slide/blocker/reward-specific visual language.
- Merge now draws item state badges for adjacent merge readiness, target-tier proximity, selection, recent merge feedback, board peak status, and tier pips.
- Parkour now draws a player-centric landing intent layer with guide arcs, arrowheads, footfall markers, risk colors, and platform-type callouts.
- Chaos 3D prop/NPC detail density increased with break shards, repair glints, NPC intent markers, and emotion sparks; final metrics recorded `chaos3d_npc_detail_visible: 90` and `chaos3d_prop_detail_visible: 39`.
- No new third-party assets were imported; all visuals use repo-owned runtime drawing, primitive meshes, internal atlas references, and existing gameplay/stage metadata.

## Action Choreography Smoke

Latest `12`-piece production block:
- command: `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_action_choreography_scene_smoke.json --timeout 120`
- result: passed; Meme `0.896s`, Merge `0.710s`, Parkour `0.613s`, Chaos `0.798s`
- command: `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_action_choreography_gameplay_smoke.json --timeout 240 --label action_choreography_runtime`
- result: passed; Meme `17` steps in `1.031s`, Merge `18` steps in `1.015s`, Parkour `20` steps in `0.901s`, Chaos `8` steps in `15.245s`
- command: `python3 scripts/validate_repo.py`
- result: passed; 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent
- command: `python3 scripts/validate_store_metadata.py --deep-images`
- result: passed in structural mode for all four games
- command: `python3 scripts/generate_store_ready_status.py`
- result: regenerated `store/STORE_READY_STATUS.md` and `store/store_ready_status.json`
- command: `git diff --check`
- result: passed with no whitespace errors

Covered production additions:
- Meme runner commitment adds distance timing, five commit pips, action ghost poses, lane footprints, magnet trails, and an action rail.
- Merge live cascade profiles scan orthogonal board topology and render kinetic orbits, second-merge links, depth pips, goal-ready marks, and outcome chips.
- Parkour takeoff windows combine speed/danger edge timing with jump ghosts; landing events add bounce/drop/swing/narrow/clean recovery body and foot choreography.
- Chaos pooled 3D props add three silhouette attachments across six prop families; pooled NPCs add role tool/trail/core attachments driven by archetype, action family, urgency, state, and boss pressure.
- Chaos final metrics increased from the previous state-readability baseline to `chaos3d_prop_detail_visible: 78` and `chaos3d_npc_detail_visible: 112`; `chaos3d_npc_action_rig_visible: 36`, objective beacons `44`, and objective interaction cues `25` remained intact.
- No new third-party assets were imported; all visuals use repo-owned runtime drawing, primitive meshes, internal atlas references, and existing gameplay/stage metadata.

## 2026-06-18 Contact And Consequence Runtime Proof

Latest `15`-piece production block was validated only after implementation and documentation:

- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_contact_consequence_scene_smoke.json --timeout 120` -> passed; Meme `0.770s`, Merge `0.721s`, Parkour `0.636s`, Chaos `0.817s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_contact_consequence_gameplay_smoke.json --timeout 240 --label contact_consequence_runtime` -> passed; Meme `17` steps in `1.052s`, Merge `18` in `1.049s`, Parkour `20` in `0.828s`, Chaos `8` in `15.181s`.
- `python3 scripts/validate_repo.py` -> passed for stage data, manifests, localization, expansion blueprints, and catalogs.
- `python3 scripts/validate_store_metadata.py --deep-images` -> passed in structural mode for all four games.
- `python3 scripts/generate_store_ready_status.py` -> regenerated both store-ready status artifacts.
- `git diff --check` -> passed with no whitespace errors.

Covered production behavior:

- Meme near-miss, pickup, and fail consequence silhouettes are driven by the existing live feedback timers.
- Merge input/transform/outcome stages, cascade routes, and customer links are driven by the real merged cell, board topology, tier, combo, and order state.
- Parkour edge saves, fail tumbles, and checkpoint rebounds are driven by near-miss/fail state plus a new checkpoint activation/respawn timer.
- Chaos pooled prop/NPC contact attachments are driven by impact timers, hit timers, thrown/carried state, damage, health, archetype, and boss scale.
- Chaos retained `78` visible prop details, `112` visible NPC details, `36` NPC action-rig meshes, `44` objective beacon meshes, and `25` objective interaction cues in final metrics.
- Headless Chaos still reports the known Godot exit-only `ObjectDB`/resource-use warning after a passing report; no smoke failure was recorded.

## 2026-06-18 Articulated Identity Runtime Proof

Latest `15`-piece production block was validated after implementation and documentation:

- `python3 scripts/run_godot_scene_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_articulated_identity_scene_smoke.json --timeout 120` -> passed; Meme `0.762s`, Merge `0.733s`, Parkour `0.629s`, Chaos `0.819s`.
- `python3 scripts/run_gameplay_smoke.py --games meme-dash-arena merge-shitpost-market parkur-fail-simulator chaos-street-arena --output /tmp/umuty_articulated_identity_gameplay_smoke.json --timeout 240 --label articulated_identity_runtime` -> passed; Meme `17` steps in `0.946s`, Merge `18` in `1.033s`, Parkour `20` in `0.926s`, Chaos `8` in `15.225s`.
- `python3 scripts/validate_repo.py` and `python3 scripts/validate_store_metadata.py --deep-images` -> passed.
- `python3 scripts/generate_store_ready_status.py` regenerated both status artifacts; `git diff --check` passed.

Runtime evidence:

- Meme articulated runner, skin geometry, and foot-contact drawing parse and execute across the existing 17-step route smoke.
- Merge material families, merge fragments, and customer arm/hand poses execute across the existing 18-step board smoke.
- Parkour articulated runner, nine costume geometry branches, and surface-contact motion execute across the existing 20-step traversal smoke.
- Chaos visible prop details increased from `78` to `117`; visible NPC details increased from `112` to `166`.
- Chaos retained `36` NPC action-rig meshes, `44` objective beacon meshes, and `25` objective interaction cues.
- No new third-party assets were introduced.

## 2026-06-18 World Physicality Runtime Proof

- Production-first rule honored: `15` substantive runtime content additions were completed before this QA pass.
- Scene smoke passed all four projects: Meme `0.827s`, Merge `0.725s`, Parkour `0.638s`, Chaos `0.932s`.
- Gameplay smoke `world_physicality_runtime_final` passed all four projects: Meme `17` steps in `1.045s`, Merge `18` in `1.026s`, Parkour `20` in `0.919s`, Chaos `8` in `15.214s`.
- Chaos final 3D metrics reached `chaos3d_prop_detail_visible: 156` and `chaos3d_npc_detail_visible: 193`; existing `36` NPC action rigs, `44` objective beacons, and `25` objective interaction cues stayed intact.
- The first three focused 2D runs exposed warning-as-error `Variant` inference on new integer seeds; all were changed to explicit `int`/`absi` and passed in the final combined run.
- `validate_repo.py`, `validate_store_metadata.py --deep-images`, `generate_store_ready_status.py`, and `git diff --check` passed.
- Reports: `/tmp/umuty_world_physicality_scene_smoke_final.json` and `/tmp/umuty_world_physicality_gameplay_smoke_final.json`.

## 2026-06-18 Expressive Follow-Through Runtime Proof

- Production-first rule honored again: `12` substantive event/state-driven additions were completed before QA.
- Scene smoke passed all four projects: Meme `0.721s`, Merge `0.727s`, Parkour `0.633s`, Chaos `0.918s`.
- Gameplay smoke `expressive_followthrough_runtime_final` passed all four projects: Meme `17` steps in `1.032s`, Merge `18` in `1.018s`, Parkour `20` in `0.927s`, Chaos `8` in `15.255s`.
- Chaos retained `156` visible prop details, `193` NPC details, `36` NPC action rigs, `44` objective beacons, and `25` objective interaction cues after shell break, armor damage, and brace additions.
- The first focused Meme run exposed a function-boundary and indentation regression; both were fixed and the final combined run passed.
- `validate_repo.py`, `validate_store_metadata.py --deep-images`, `generate_store_ready_status.py`, and `git diff --check` passed.
- Reports: `/tmp/umuty_expressive_followthrough_scene_final.json` and `/tmp/umuty_expressive_followthrough_gameplay_final.json`.

## 2026-06-18 Weather, Population, and Facial Readability Runtime Proof

- Production-first rule honored: `12` content additions completed before QA.
- Scene smoke passed: Meme `0.825s`, Merge `0.724s`, Parkour `0.634s`, Chaos `0.852s`.
- Gameplay smoke `weather_population_faces_runtime_final` passed: Meme `17` steps/`1.049s`, Merge `18`/`1.047s`, Parkour `20`/`0.929s`, Chaos `8`/`15.209s`.
- Chaos NPC detail rose from `193` to `220`; prop `156`, action rig `36`, objective beacons `44`, and interaction cues `25` stayed stable.
- The focused Meme run exposed one invalid generic speed reference; it now uses `_stage_speed(stage)` and passed.
- Repo validation, deep store metadata validation, store status generation, and `git diff --check` passed.
- Reports: `/tmp/umuty_weather_population_scene_final.json`, `/tmp/umuty_weather_population_gameplay_final.json`.

## Next QA Expansion
Planned next layers:
- Meme: add longer mutator-specific route traversal across low gravity, jump-disabled, and single-lane stages plus live screenshot/performance review for dense route crowds, beat pulses, obstacle rigs, rival showdowns, and runner hero fever readability
- Merge: extend natural board-search solver playtests and capture dense shelf/counter/reaction/delivery parade screenshots for mobile readability
- Parkour: add longer multi-platform traversal, medal-speed smoke, stunt-camera replay and course-machinery readability probes, and live mobile review for dense machinery/replay/ghost/broadcast scenes
- Chaos: add longer NPC/prop/player-rig/city-traffic collision stress coverage, mission-type-specific sandbox traversal, richer boss/player animation-state phases, moving traffic readability review, and physical 3D sandbox performance evidence
- Android/iOS: add longer gameplay FPS/RAM sampling, live store screenshot capture scenes, iOS simulator/device launch, and final signing/archive checks
- Store metadata: replace public URL placeholders, complete Apple/Google questionnaire fields, and manually approve or replace generated screenshot candidates

## Report Locations
Default temporary reports:
- `/tmp/umuty_full_qa/full_qa_summary.json`
- `/tmp/umuty_full_qa/scene_smoke.json`
- `/tmp/umuty_full_qa/gameplay_smoke_summary.json`
- `/tmp/umuty_mobile_export_smoke/mobile_export_smoke_summary.json`
- `/tmp/umuty_appium_android_launch_smoke/appium_android_launch_smoke_summary.json`
- `/tmp/umuty_android_performance_smoke/android_performance_smoke_summary.json`
- `/tmp/umuty_godot_scene_smoke.json`
- `/tmp/umuty_gameplay_smoke/summary.json`
- per-game gameplay reports under the gameplay smoke output directory

Do not commit temporary `/tmp` reports. If CI is added later, configure the output directory as an ignored QA artifact folder.

---

