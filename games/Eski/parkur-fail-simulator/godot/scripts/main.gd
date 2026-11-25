extends Node2D

const StageLibrary = preload("res://addons/umuty_core/scripts/stage_library.gd")
const PremiumCanvas = preload("res://addons/umuty_core/scripts/premium_canvas.gd")

const PLAYER_HALF_WIDTH := 20.0
const PLAYER_HEIGHT := 56.0
const MOVE_SPEED := 320.0
const BASE_JUMP_SPEED := -560.0
const BOUNCE_JUMP_SPEED := -760.0
const GRAVITY := 1500.0
const GROUND_Y := 576.0
const FALL_LIMIT_Y := 820.0
const ZONE_STAGE_COUNT := 20
const PRODUCTION_ATLAS_COLUMNS := 14
const PRODUCTION_ATLAS_CELL_SIZE := 80
const PLATFORM_SURFACE_FAMILIES := [
	"safety_pad",
	"billboard_plank",
	"vent_rack",
	"tape_bridge",
	"foam_crate",
	"glass_tile",
	"metro_panel",
	"stunt_mat",
]
const FINISH_FESTIVAL_FAMILIES := [
	"medal_arch",
	"camera_flash",
	"checkpoint_crowd",
	"fakeout_tape",
	"skyline_podium",
	"stunt_lights",
]
const MIN_PARKOUR_FINISH_GATES := 4
const MIN_PARKOUR_FINISH_FAMILIES := 4
const STUNT_POSE_FAMILIES := ["speed_run", "gap_jump", "bounce_flip", "drop_scramble", "fakeout_recovery", "medal_sprint"]
const MIN_PARKOUR_STUNT_POSE_FAMILIES := 5
const MIN_PARKOUR_STUNT_TRAIL_NODES := 4
const FAIL_IMPACT_FAMILIES := ["dust_plume", "sign_slap", "foam_crash", "glass_ping", "checkpoint_rewind", "fakeout_snap"]
const MIN_PARKOUR_FAIL_IMPACT_FAMILIES := 5
const MIN_PARKOUR_FAIL_IMPACT_NODES := 6
const COURSE_BROADCAST_FAMILIES := ["crowd_wave", "camera_drone", "safety_crew", "medal_jury", "fakeout_signage", "checkpoint_marshals"]
const MIN_PARKOUR_COURSE_BROADCAST_FAMILIES := 6
const MIN_PARKOUR_COURSE_BROADCAST_PROPS := 7
const MEDAL_PACE_GHOST_FAMILIES := ["bronze_shadow", "silver_split", "gold_sprint", "checkpoint_echo", "fakeout_decoy", "danger_pacer"]
const MIN_PARKOUR_MEDAL_PACE_GHOST_FAMILIES := 6
const MIN_PARKOUR_MEDAL_PACE_GHOST_NODES := 6
const STUNT_CAMERA_REPLAY_FAMILIES := ["drone_follow", "slowmo_panel", "checkpoint_lens", "fakeout_rewind", "medal_chrono", "danger_zoom"]
const MIN_PARKOUR_STUNT_CAMERA_FAMILIES := 6
const MIN_PARKOUR_STUNT_CAMERA_NODES := 7
const COURSE_MACHINERY_FAMILIES := ["swing_crane", "rotor_bar", "safety_net", "bounce_lift", "fakeout_gate", "medal_laser"]
const MIN_PARKOUR_COURSE_MACHINERY_FAMILIES := 6
const MIN_PARKOUR_COURSE_MACHINERY_NODES := 8
const STUNT_VENUE_DIORAMA_FAMILIES := ["rooftop_chase_block", "billboard_canyon", "factory_air_rig", "sketch_mural_towers", "metro_signal_tunnel", "finale_skyline_stage"]
const MIN_PARKOUR_STUNT_VENUE_FAMILIES := 6
const MIN_PARKOUR_STUNT_VENUE_NODES := 10
const ZONE_REWARD_TRACK := {
	1: {"costume": "warmup_jacket"},
	2: {"costume": "billboard_bonk"},
	3: {"costume": "factory_flip"},
	4: {"costume": "sketch_runner"},
	5: {"costume": "neon_zip"},
	6: {"costume": "metro_mischief"},
	7: {"costume": "storm_dash"},
	8: {"costume": "skyline_glow"},
}
const ZONE_THEME_PALETTES := {
	"warmup_roofs": {"sky": Color("171c2d"), "horizon": Color("ffb36b"), "ground": Color("161d2a"), "accent": Color("57e3ff"), "trim": Color("ffc857")},
	"billboard_blocks": {"sky": Color("1a1530"), "horizon": Color("b8ff65"), "ground": Color("141c2b"), "accent": Color("ff5fd2"), "trim": Color("57e3ff")},
	"factory_air": {"sky": Color("23181b"), "horizon": Color("ff8f57"), "ground": Color("1c1b24"), "accent": Color("ffc857"), "trim": Color("57e3ff")},
	"sketch_towers": {"sky": Color("1b2036"), "horizon": Color("f5f7fc"), "ground": Color("171d2f"), "accent": Color("57e3ff"), "trim": Color("ff5fd2")},
	"neon_shafts": {"sky": Color("130f25"), "horizon": Color("ff5fd2"), "ground": Color("111723"), "accent": Color("57e3ff"), "trim": Color("b8ff65")},
	"metro_frames": {"sky": Color("132232"), "horizon": Color("57e3ff"), "ground": Color("17202d"), "accent": Color("ffc857"), "trim": Color("f5f7fc")},
	"storm_rails": {"sky": Color("121827"), "horizon": Color("8cb6ff"), "ground": Color("131a24"), "accent": Color("b8ff65"), "trim": Color("57e3ff")},
	"final_skyline": {"sky": Color("171025"), "horizon": Color("ffc857"), "ground": Color("141825"), "accent": Color("ff5fd2"), "trim": Color("57e3ff")},
}
const COSTUME_PALETTES := {
	"starter_tracksuit": {"body": Color("57e3ff"), "head": Color("ff5fd2"), "trim": Color("f5f7fc")},
	"warmup_jacket": {"body": Color("ffc857"), "head": Color("57e3ff"), "trim": Color("10141f")},
	"billboard_bonk": {"body": Color("ff5fd2"), "head": Color("f5f7fc"), "trim": Color("57e3ff")},
	"factory_flip": {"body": Color("ff8f57"), "head": Color("ffc857"), "trim": Color("10141f")},
	"sketch_runner": {"body": Color("f5f7fc"), "head": Color("57e3ff"), "trim": Color("ff5fd2")},
	"neon_zip": {"body": Color("57e3ff"), "head": Color("b8ff65"), "trim": Color("ff5fd2")},
	"metro_mischief": {"body": Color("ffc857"), "head": Color("f5f7fc"), "trim": Color("57e3ff")},
	"storm_dash": {"body": Color("8cb6ff"), "head": Color("f5f7fc"), "trim": Color("b8ff65")},
	"skyline_glow": {"body": Color("ff5fd2"), "head": Color("ffc857"), "trim": Color("f5f7fc")},
}

var library := StageLibrary.new()
var current_stage_id := 1
var preview_stage_id := 1
var active_stage: Dictionary = {}
var preview_stage: Dictionary = {}
var mode := "menu"

var player_pos := Vector2(120.0, GROUND_Y)
var player_velocity := Vector2.ZERO
var elapsed_time := 0.0
var platforms: Array[Dictionary] = []
var finish_x := 1020.0
var fake_finish_x := -1.0
var fake_finish_triggered := false
var checkpoint_marker_x := -1.0
var checkpoint_pos := Vector2(120.0, GROUND_Y)
var checkpoint_active := false
var checkpoint_recovery_timer := 0.0
var checkpoint_recovery_pos := Vector2.ZERO
var checkpoint_recovery_kind := "activate"
var respawn_left := 0
var menu_notice_key := "parkour.menu_info"
var menu_notice_params: Dictionary = {}
var flash_color := Color("f5f7fc")
var flash_alpha := 0.0
var landing_feedback_timer := 0.0
var landing_feedback_pos := Vector2.ZERO
var landing_feedback_kind := "platform"
var clean_landing_timer := 0.0
var clean_landing_pos := Vector2.ZERO
var clean_landing_quality := 0.0
var fail_feedback_timer := 0.0
var near_miss_timer := 0.0
var near_miss_pos := Vector2.ZERO
var near_miss_kind := "platform"
var near_miss_count := 0
var run_style_points := 0
var fail_ghost_timer := 0.0
var fail_ghost_pos := Vector2.ZERO
var fail_ghost_stage_id := -1

var title_label: Label
var status_label: Label
var info_label: Label
var detail_label: Label
var stage_selector: OptionButton
var start_button: Button
var retry_button: Button
var language_button: Button
var haptics_button: Button
var motion_button: Button
var touch_left_button: Button
var touch_right_button: Button
var touch_jump_button: Button
var result_backdrop: ColorRect
var result_panel: PanelContainer
var result_title_label: Label
var result_summary_label: Label
var result_hint_label: Label
var ui_sfx_player: AudioStreamPlayer
var action_sfx_player: AudioStreamPlayer
var result_sfx_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var audio_streams: Dictionary = {}
var result_state := ""
var result_pulse := 0.0
var stunt_pulse_timer := 0.0
var stunt_pulse_kind := ""
var stunt_pulse_color := Color("57e3ff")
var stunt_shake := 0.0
var ambient_phase := 0.0
var touch_move_axis := 0.0
var haptics_enabled := true
var motion_fx_enabled := true
var haptic_cooldown := 0.0
var kenney_platformer_tilemap: Texture2D
var production_atlas: Texture2D
var smoke_test_enabled := false
var smoke_test_output_path := ""
var smoke_test_label := "default"
var smoke_results: Array[Dictionary] = []
var smoke_failures: Array[String] = []
var store_capture_enabled := false
var store_capture_output_path := ""
var store_capture_review_packet_path := ""
var store_capture_stage_id := 1
var store_capture_locale := "en"
var store_capture_width := 0
var store_capture_height := 0
var store_capture_started := false
var store_capture_frame_count := 0


func _ready() -> void:
	_configure_runtime_args()
	SaveBus.configure(
		"parkour_fail_simulator",
		{
			"highest_stage": 1,
			"style_points": 0,
			"last_stage": 1,
			"best_medals": {},
			"best_times": {},
			"cleared_stages": {},
			"fail_gallery": [],
			"training_milestones": [],
			"training_notes": [],
			"unlocked_costumes": ["starter_tracksuit"],
			"claimed_zone_rewards": [],
			"haptics_enabled": true,
			"motion_fx_enabled": true,
		}
	)
	haptics_enabled = _saved_bool("haptics_enabled", true)
	motion_fx_enabled = _saved_bool("motion_fx_enabled", true)
	library.load_from_files("res://data/game_config.json", "res://data/stages.json")
	_claim_completed_zone_rewards()
	_build_ui()
	kenney_platformer_tilemap = PremiumCanvas.load_runtime_texture("res://addons/umuty_core/assets/kenney/platformer/tilemap_packed.png")
	production_atlas = PremiumCanvas.load_runtime_texture("res://assets/generated/parkour_fail_production_atlas_v1.png")
	_setup_audio()
	if not LocaleBus.locale_changed.is_connected(_on_locale_changed):
		LocaleBus.locale_changed.connect(_on_locale_changed)
	LocaleBus.configure_catalogs(
		[
			"res://addons/umuty_core/resources/localization/common.json",
			"res://data/localization.json",
		]
	)
	_refresh_stage_selector(int(SaveBus.get_value("last_stage", 1)))
	_show_menu()
	if store_capture_enabled:
		call_deferred("_start_store_capture")
	elif smoke_test_enabled:
		call_deferred("_run_smoke_test")
	queue_redraw()


func _configure_runtime_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--smoke-test":
			smoke_test_enabled = true
		elif arg.begins_with("--smoke-output="):
			smoke_test_output_path = arg.trim_prefix("--smoke-output=")
		elif arg.begins_with("--smoke-label="):
			smoke_test_label = arg.trim_prefix("--smoke-label=")
		elif arg == "--store-capture":
			store_capture_enabled = true
		elif arg.begins_with("--store-capture-output="):
			store_capture_output_path = arg.trim_prefix("--store-capture-output=")
		elif arg.begins_with("--store-capture-review-packet="):
			store_capture_review_packet_path = arg.trim_prefix("--store-capture-review-packet=")
		elif arg.begins_with("--store-capture-stage="):
			store_capture_stage_id = max(1, int(arg.trim_prefix("--store-capture-stage=")))
		elif arg.begins_with("--store-capture-locale="):
			store_capture_locale = arg.trim_prefix("--store-capture-locale=")
		elif arg.begins_with("--store-capture-width="):
			store_capture_width = max(1, int(arg.trim_prefix("--store-capture-width=")))
		elif arg.begins_with("--store-capture-height="):
			store_capture_height = max(1, int(arg.trim_prefix("--store-capture-height=")))
	if store_capture_enabled:
		smoke_test_enabled = false


func _run_smoke_test() -> void:
	smoke_results.clear()
	smoke_failures.clear()
	var locale_before := LocaleBus.get_locale()
	LocaleBus.toggle_locale()
	var locale_after := LocaleBus.get_locale()
	LocaleBus.toggle_locale()
	_set_haptics_enabled(false, false)
	_set_motion_fx_enabled(false, false)
	var haptics_saved_off := not _saved_bool("haptics_enabled", true)
	var motion_saved_off := not _saved_bool("motion_fx_enabled", true)
	_set_haptics_enabled(true, false)
	_set_motion_fx_enabled(true, false)

	_start_stage(1)
	if mode != "play" or active_stage.is_empty() or platforms.is_empty():
		_smoke_mark_failure("stage 1 did not enter playable state")
		_finish_smoke_test()
		return
	var platform_count := platforms.size()
	elapsed_time = maxf(1.0, float(active_stage.get("target_duration_seconds", 20)) * 0.72)
	player_pos = Vector2(finish_x + 4.0, GROUND_Y)
	_win_stage()
	var cleared := bool(_saved_dict("cleared_stages").get("1", false))
	if mode != "menu" or not (result_state in ["win", "zone_reward"]) or not cleared:
		_smoke_mark_failure("stage win did not save clear result")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"stage_win_save",
		{
			"platforms": platform_count,
			"best_medal": _get_best_medal(1),
			"best_time": _get_best_time(1),
			"locale_changed": locale_before != locale_after,
			"haptics_saved_off": haptics_saved_off,
			"motion_saved_off": motion_saved_off,
		}
	)

	_start_stage(4)
	if mode != "play":
		_smoke_mark_failure("checkpoint stage did not start")
		_finish_smoke_test()
		return
	var checkpoint_ready := checkpoint_marker_x > 0.0 and checkpoint_pos.x > 120.0
	if not checkpoint_ready:
		_smoke_mark_failure("checkpoint stage did not build checkpoint marker")
		_finish_smoke_test()
		return
	var respawn_before := respawn_left
	player_pos = Vector2(checkpoint_pos.x + 80.0, FALL_LIMIT_Y + 20.0)
	_respawn_from_checkpoint()
	if respawn_before <= 0 or respawn_left != respawn_before - 1 or player_pos.distance_to(checkpoint_pos) > 0.01:
		_smoke_mark_failure("checkpoint respawn did not restore player to checkpoint")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"checkpoint_layout",
		{
			"checkpoint_x": checkpoint_marker_x,
			"respawns_before": respawn_before,
			"respawns_after": respawn_left,
		}
	)

	var pack_checks := {}
	for pack in ["short_gap", "swing_bar", "timed_drop", "bounce_box", "narrow_step", "fake_finish"]:
		var pack_stage_id := _smoke_find_stage_with_pack(pack)
		if pack_stage_id <= 0:
			_smoke_mark_failure("missing obstacle pack stage for %s" % pack)
			_finish_smoke_test()
			return
		_start_stage(pack_stage_id)
		if str(active_stage.get("obstacle_pack", "")) != pack or platforms.is_empty():
			_smoke_mark_failure("obstacle pack %s did not load on stage %s" % [pack, pack_stage_id])
			_finish_smoke_test()
			return
		if pack == "timed_drop" and not _smoke_has_platform_kind("drop"):
			_smoke_mark_failure("timed_drop pack did not create drop platforms")
			_finish_smoke_test()
			return
		if pack == "bounce_box" and not _smoke_has_platform_kind("bounce"):
			_smoke_mark_failure("bounce_box pack did not create bounce platforms")
			_finish_smoke_test()
			return
		if pack == "fake_finish" and fake_finish_x <= 0.0:
			_smoke_mark_failure("fake_finish pack did not create fake finish marker")
			_finish_smoke_test()
			return
		pack_checks[pack] = pack_stage_id
	_smoke_record_success("obstacle_pack_samples", {"packs": pack_checks})

	var identity_sample: Dictionary = _smoke_platform_identity_sample()
	if not bool(identity_sample.get("passed", false)):
		_smoke_mark_failure(str(identity_sample.get("reason", "platform identity visuals missing")))
		_finish_smoke_test()
		return
	_smoke_record_success("platform_identity_visual_sample", identity_sample)

	var finish_sample: Dictionary = _smoke_finish_festival_sample()
	if not bool(finish_sample.get("passed", false)):
		_smoke_mark_failure(str(finish_sample.get("reason", "finish festival visuals missing")))
		_finish_smoke_test()
		return
	_smoke_record_success("finish_festival_visual_sample", finish_sample)

	var stunt_pose_sample: Dictionary = _smoke_stunt_pose_profile_sample()
	if not bool(stunt_pose_sample.get("passed", false)):
		_smoke_mark_failure(str(stunt_pose_sample.get("reason", "stunt pose visuals missing")))
		_finish_smoke_test()
		return
	_smoke_record_success("stunt_pose_visual_sample", stunt_pose_sample)

	var fail_impact_sample: Dictionary = _smoke_fail_impact_profile_sample()
	if not bool(fail_impact_sample.get("passed", false)):
		_smoke_mark_failure(str(fail_impact_sample.get("reason", "fail impact visuals missing")))
		_finish_smoke_test()
		return
	_smoke_record_success("fail_impact_visual_sample", fail_impact_sample)

	var course_broadcast_sample: Dictionary = _smoke_course_broadcast_profile_sample()
	if not bool(course_broadcast_sample.get("passed", false)):
		_smoke_mark_failure(str(course_broadcast_sample.get("reason", "course broadcast visuals missing")))
		_finish_smoke_test()
		return
	_smoke_record_success("course_broadcast_visual_sample", course_broadcast_sample)

	var medal_pace_ghost_sample: Dictionary = _smoke_medal_pace_ghost_profile_sample()
	if not bool(medal_pace_ghost_sample.get("passed", false)):
		_smoke_mark_failure(str(medal_pace_ghost_sample.get("reason", "medal pace ghost visuals missing")))
		_finish_smoke_test()
		return
	_smoke_record_success("medal_pace_ghost_visual_sample", medal_pace_ghost_sample)

	var stunt_camera_sample: Dictionary = _smoke_stunt_camera_replay_profile_sample()
	if not bool(stunt_camera_sample.get("passed", false)):
		_smoke_mark_failure(str(stunt_camera_sample.get("reason", "stunt camera replay visuals missing")))
		_finish_smoke_test()
		return
	_smoke_record_success("stunt_camera_replay_visual_sample", stunt_camera_sample)

	var course_machinery_sample: Dictionary = _smoke_course_machinery_profile_sample()
	if not bool(course_machinery_sample.get("passed", false)):
		_smoke_mark_failure(str(course_machinery_sample.get("reason", "course machinery visuals missing")))
		_finish_smoke_test()
		return
	_smoke_record_success("course_machinery_visual_sample", course_machinery_sample)

	var stunt_venue_sample: Dictionary = _smoke_stunt_venue_diorama_profile_sample()
	if not bool(stunt_venue_sample.get("passed", false)):
		_smoke_mark_failure(str(stunt_venue_sample.get("reason", "stunt venue diorama visuals missing")))
		_finish_smoke_test()
		return
	_smoke_record_success("stunt_venue_diorama_visual_sample", stunt_venue_sample)

	_start_stage(int(pack_checks.get("timed_drop", -1)))
	var drop_index := _smoke_find_platform_kind("drop")
	if drop_index < 0:
		_smoke_mark_failure("timed_drop mechanics sample could not find drop platform")
		_finish_smoke_test()
		return
	_handle_platform_landing(drop_index)
	var drop_platform: Dictionary = platforms[drop_index]
	if not bool(drop_platform.get("triggered", false)):
		_smoke_mark_failure("drop platform did not trigger on landing")
		_finish_smoke_test()
		return
	_update_drop_platforms(0.5)
	drop_platform = platforms[drop_index]
	if bool(drop_platform.get("active", true)):
		_smoke_mark_failure("drop platform did not deactivate after timer")
		_finish_smoke_test()
		return

	_start_stage(int(pack_checks.get("bounce_box", -1)))
	var bounce_index := _smoke_find_platform_kind("bounce")
	if bounce_index < 0:
		_smoke_mark_failure("bounce mechanics sample could not find bounce platform")
		_finish_smoke_test()
		return
	player_velocity = Vector2.ZERO
	_handle_platform_landing(bounce_index)
	if player_velocity.y != BOUNCE_JUMP_SPEED:
		_smoke_mark_failure("bounce platform did not apply bounce velocity")
		_finish_smoke_test()
		return
	var bounce_velocity := player_velocity.y

	_start_stage(int(pack_checks.get("fake_finish", -1)))
	if fake_finish_x <= 0.0:
		_smoke_mark_failure("fake finish mechanics sample could not find fake finish marker")
		_finish_smoke_test()
		return
	player_pos = Vector2(fake_finish_x + 2.0, GROUND_Y)
	player_velocity = Vector2.ZERO
	_process(1.0 / 60.0)
	if not fake_finish_triggered or player_velocity.x >= 0.0 or player_velocity.y >= 0.0:
		_smoke_mark_failure("fake finish trigger did not kick the player backward")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"platform_mechanic_samples",
		{
			"drop_stage": int(pack_checks.get("timed_drop", -1)),
			"drop_deactivated": true,
			"bounce_stage": int(pack_checks.get("bounce_box", -1)),
			"bounce_velocity": bounce_velocity,
			"fake_finish_stage": int(pack_checks.get("fake_finish", -1)),
			"fake_finish_triggered": fake_finish_triggered,
		}
	)

	_start_stage(1)
	if not touch_left_button.visible or not touch_jump_button.visible:
		_smoke_mark_failure("touch controls did not show during gameplay")
		_finish_smoke_test()
		return
	_on_touch_right_down()
	var right_axis := touch_move_axis
	_on_touch_move_released()
	var neutral_axis := touch_move_axis
	_on_touch_left_down()
	var left_axis := touch_move_axis
	_on_touch_move_released()
	player_pos = Vector2(120.0, GROUND_Y)
	player_velocity = Vector2.ZERO
	_on_touch_jump_pressed()
	var jumped_velocity := player_velocity.y
	if right_axis <= 0.0 or left_axis >= 0.0 or neutral_axis != 0.0 or jumped_velocity != BASE_JUMP_SPEED:
		_smoke_mark_failure("touch controls did not drive movement and jump correctly")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"touch_controls",
		{
			"right_axis": right_axis,
			"left_axis": left_axis,
			"neutral_axis": neutral_axis,
			"jump_velocity": jumped_velocity,
		}
	)

	_start_stage(1)
	var motion_start_x := player_pos.x
	_on_touch_right_down()
	for _tick in range(4):
		_process(1.0 / 30.0)
	_on_touch_move_released()
	var motion_delta := player_pos.x - motion_start_x
	if mode != "play" or motion_delta <= 24.0:
		_smoke_mark_failure("continuous touch movement did not advance the player")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"continuous_touch_motion",
		{
			"start_x": motion_start_x,
			"end_x": player_pos.x,
			"delta_x": motion_delta,
		}
	)

	var gap_motion := _smoke_run_gap_jump_motion(1)
	if not bool(gap_motion.get("passed", false)):
		_smoke_mark_failure(str(gap_motion.get("reason", "gap jump motion failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("gap_jump_motion", gap_motion)

	var obstacle_motion := _smoke_run_obstacle_motion_samples(pack_checks)
	if not bool(obstacle_motion.get("passed", false)):
		_smoke_mark_failure(str(obstacle_motion.get("reason", "obstacle motion samples failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("obstacle_motion_samples", obstacle_motion)

	var near_miss_sample := _smoke_run_near_miss_sample(1)
	if not bool(near_miss_sample.get("passed", false)):
		_smoke_mark_failure(str(near_miss_sample.get("reason", "near miss sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("near_miss_style_sample", near_miss_sample)

	_start_stage(2)
	elapsed_time = 1.2
	player_pos.y = FALL_LIMIT_Y + 40.0
	_fail_stage()
	if mode != "menu" or result_state != "fail":
		_smoke_mark_failure("quick retry setup did not produce a fail result")
		_finish_smoke_test()
		return
	_on_retry_pressed()
	if mode != "play" or current_stage_id != 2 or result_state != "":
		_smoke_mark_failure("retry button did not restart the failed stage")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"quick_retry_flow",
		{
			"stage_id": current_stage_id,
			"player_x": player_pos.x,
			"player_y": player_pos.y,
		}
	)

	_start_stage(2)
	if mode != "play":
		_smoke_mark_failure("stage 2 did not start for fail flow")
		_finish_smoke_test()
		return
	elapsed_time = 1.2
	player_pos.y = FALL_LIMIT_Y + 40.0
	_fail_stage()
	if mode != "menu" or result_state != "fail":
		_smoke_mark_failure("fail flow did not return to menu with fail result")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"stage_fail_result",
		{
			"result_state": result_state,
			"notice_key": menu_notice_key,
			"selected_stage": stage_selector.get_selected_id() if stage_selector.get_item_count() > 0 else -1,
		}
	)

	_finish_smoke_test()


func _smoke_find_stage_with_pack(pack: String) -> int:
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if str(stage_dict.get("obstacle_pack", "short_gap")) == pack:
			return int(stage_dict.get("stage_id", 0))
	return -1


func _smoke_has_platform_kind(kind: String) -> bool:
	return _smoke_find_platform_kind(kind) >= 0


func _smoke_find_platform_kind(kind: String) -> int:
	for index in range(platforms.size()):
		var platform: Dictionary = platforms[index]
		if str(platform.get("kind", "")) == kind:
			return index
	return -1


func _smoke_platform_identity_sample() -> Dictionary:
	if platforms.is_empty():
		return {"passed": false, "reason": "platform identity sample had no platforms"}
	var families: Array[String] = []
	var decorated := 0
	var rig_peak := 0
	var decal_min := 999
	var decal_max := -1
	for platform in platforms:
		if not bool(platform.get("active", true)):
			continue
		var family := str(platform.get("surface_family", ""))
		var decal_cell: int = int(platform.get("decal_cell", -1))
		var rig_tier: int = int(platform.get("rig_tier", 0))
		if family.is_empty() or decal_cell < 0 or rig_tier <= 0:
			return {
				"passed": false,
				"reason": "platform missing surface family/decal/rig metadata",
				"family": family,
				"decal_cell": decal_cell,
				"rig_tier": rig_tier,
			}
		decorated += 1
		rig_peak = maxi(rig_peak, rig_tier)
		decal_min = mini(decal_min, decal_cell)
		decal_max = maxi(decal_max, decal_cell)
		if not families.has(family):
			families.append(family)
	if decorated < 2 or families.size() < 2:
		return {
			"passed": false,
			"reason": "platform identity sample lacked visual variety",
			"decorated_platforms": decorated,
			"families": families,
		}
	return {
		"passed": true,
		"decorated_platforms": decorated,
		"families": families,
		"family_count": families.size(),
		"rig_peak": rig_peak,
		"decal_min": decal_min,
		"decal_max": decal_max,
	}


func _smoke_finish_festival_sample() -> Dictionary:
	var families: Array[String] = []
	var total_gates := 0
	var medal_peak := 0
	var fakeout_profiles := 0
	var sample_count := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 60:
			break
		var profile := _finish_festival_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty() and not families.has(family):
			families.append(family)
		total_gates += int(profile.get("gate_count", 0))
		medal_peak = maxi(medal_peak, int(profile.get("medal_tier", 0)))
		if bool(profile.get("fakeout", false)):
			fakeout_profiles += 1
		sample_count += 1
	families.sort()
	if families.size() < MIN_PARKOUR_FINISH_FAMILIES:
		return {
			"passed": false,
			"reason": "finish festival family variety too low",
			"families": families,
			"sample_count": sample_count,
		}
	if total_gates < MIN_PARKOUR_FINISH_GATES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "finish festival gate density too low",
			"families": families,
			"total_gates": total_gates,
			"sample_count": sample_count,
		}
	if medal_peak < 3 or fakeout_profiles <= 0:
		return {
			"passed": false,
			"reason": "finish festival medal/fakeout profile data missing",
			"medal_peak": medal_peak,
			"fakeout_profiles": fakeout_profiles,
		}
	return {
		"passed": true,
		"families": families,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_gates": total_gates,
		"medal_peak": medal_peak,
		"fakeout_profiles": fakeout_profiles,
	}


func _smoke_stunt_pose_profile_sample() -> Dictionary:
	var families: Array[String] = []
	var sample_count := 0
	var total_trail_nodes := 0
	var max_spotlights := 0
	var medal_profiles := 0
	var fakeout_profiles := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 72:
			break
		var profile := _stunt_pose_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty() and not families.has(family):
			families.append(family)
		total_trail_nodes += int(profile.get("trail_nodes", 0))
		max_spotlights = maxi(max_spotlights, int(profile.get("spotlight_count", 0)))
		if bool(profile.get("medal_focus", false)):
			medal_profiles += 1
		if bool(profile.get("fakeout_recovery", false)):
			fakeout_profiles += 1
		sample_count += 1
	families.sort()
	if families.size() < MIN_PARKOUR_STUNT_POSE_FAMILIES:
		return {
			"passed": false,
			"reason": "stunt pose family variety too low",
			"families": families,
			"sample_count": sample_count,
		}
	if total_trail_nodes < MIN_PARKOUR_STUNT_TRAIL_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "stunt pose trail-node density too low",
			"families": families,
			"total_trail_nodes": total_trail_nodes,
			"sample_count": sample_count,
		}
	if max_spotlights < 5 or medal_profiles <= 0 or fakeout_profiles <= 0:
		return {
			"passed": false,
			"reason": "stunt pose spotlight/medal/fakeout profile data missing",
			"max_spotlights": max_spotlights,
			"medal_profiles": medal_profiles,
			"fakeout_profiles": fakeout_profiles,
		}
	return {
		"passed": true,
		"families": families,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_trail_nodes": total_trail_nodes,
		"max_spotlights": max_spotlights,
		"medal_profiles": medal_profiles,
		"fakeout_profiles": fakeout_profiles,
	}


func _smoke_fail_impact_profile_sample() -> Dictionary:
	var families: Array[String] = []
	var styles: Array[String] = []
	var sample_count := 0
	var total_impact_nodes := 0
	var max_debris := 0
	var checkpoint_profiles := 0
	var fakeout_profiles := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 96:
			break
		var profile := _fail_impact_profile(stage_dict, Vector2(640.0, 402.0), 0)
		var family := str(profile.get("family", ""))
		var style := str(profile.get("style", ""))
		if not family.is_empty() and not families.has(family):
			families.append(family)
		if not style.is_empty() and not styles.has(style):
			styles.append(style)
		total_impact_nodes += int(profile.get("impact_nodes", 0))
		max_debris = maxi(max_debris, int(profile.get("debris_count", 0)))
		if bool(profile.get("checkpoint", false)):
			checkpoint_profiles += 1
		if bool(profile.get("fakeout", false)):
			fakeout_profiles += 1
		sample_count += 1
	families.sort()
	styles.sort()
	if families.size() < MIN_PARKOUR_FAIL_IMPACT_FAMILIES:
		return {
			"passed": false,
			"reason": "fail impact family variety too low",
			"families": families,
			"sample_count": sample_count,
		}
	if total_impact_nodes < MIN_PARKOUR_FAIL_IMPACT_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "fail impact node density too low",
			"families": families,
			"total_impact_nodes": total_impact_nodes,
			"sample_count": sample_count,
		}
	if max_debris < 8 or checkpoint_profiles <= 0 or fakeout_profiles <= 0 or styles.size() < 4:
		return {
			"passed": false,
			"reason": "fail impact checkpoint/fakeout/style coverage missing",
			"max_debris": max_debris,
			"checkpoint_profiles": checkpoint_profiles,
			"fakeout_profiles": fakeout_profiles,
			"styles": styles,
		}
	return {
		"passed": true,
		"families": families,
		"family_count": families.size(),
		"styles": styles,
		"style_count": styles.size(),
		"sample_count": sample_count,
		"total_impact_nodes": total_impact_nodes,
		"max_debris": max_debris,
		"checkpoint_profiles": checkpoint_profiles,
		"fakeout_profiles": fakeout_profiles,
	}


func _smoke_course_broadcast_profile_sample() -> Dictionary:
	var families: Array[String] = []
	var zones := {}
	var sample_count := 0
	var total_props := 0
	var total_spectators := 0
	var max_sign_count := 0
	var checkpoint_profiles := 0
	var fakeout_profiles := 0
	var medal_profiles := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 120:
			break
		var profile := _course_broadcast_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty() and not families.has(family):
			families.append(family)
		zones[str(profile.get("zone_id", 1))] = true
		total_props += int(profile.get("prop_count", 0))
		total_spectators += int(profile.get("spectator_count", 0))
		max_sign_count = maxi(max_sign_count, int(profile.get("sign_count", 0)))
		if bool(profile.get("checkpoint", false)):
			checkpoint_profiles += 1
		if bool(profile.get("fakeout", false)):
			fakeout_profiles += 1
		if bool(profile.get("medal_focus", false)):
			medal_profiles += 1
		sample_count += 1
	families.sort()
	if families.size() < MIN_PARKOUR_COURSE_BROADCAST_FAMILIES:
		return {
			"passed": false,
			"reason": "course broadcast family variety too low",
			"families": families,
			"sample_count": sample_count,
		}
	if total_props < MIN_PARKOUR_COURSE_BROADCAST_PROPS * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "course broadcast prop density too low",
			"families": families,
			"total_props": total_props,
			"sample_count": sample_count,
		}
	if total_spectators <= sample_count or max_sign_count < 5 or checkpoint_profiles <= 0 or fakeout_profiles <= 0 or medal_profiles <= 0 or zones.size() < 4:
		return {
			"passed": false,
			"reason": "course broadcast spectator/sign/checkpoint/fakeout/medal/zone coverage missing",
			"total_spectators": total_spectators,
			"max_sign_count": max_sign_count,
			"checkpoint_profiles": checkpoint_profiles,
			"fakeout_profiles": fakeout_profiles,
			"medal_profiles": medal_profiles,
			"zone_count": zones.size(),
		}
	return {
		"passed": true,
		"families": families,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_props": total_props,
		"total_spectators": total_spectators,
		"max_sign_count": max_sign_count,
		"checkpoint_profiles": checkpoint_profiles,
		"fakeout_profiles": fakeout_profiles,
		"medal_profiles": medal_profiles,
		"zone_count": zones.size(),
	}


func _smoke_medal_pace_ghost_profile_sample() -> Dictionary:
	var families: Array[String] = []
	var zones := {}
	var sample_count := 0
	var total_nodes := 0
	var max_split_markers := 0
	var checkpoint_profiles := 0
	var fakeout_profiles := 0
	var medal_profiles := 0
	var danger_profiles := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 120:
			break
		var profile := _medal_pace_ghost_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty() and not families.has(family):
			families.append(family)
		zones[str(profile.get("zone_id", 1))] = true
		total_nodes += int(profile.get("ghost_nodes", 0))
		max_split_markers = maxi(max_split_markers, int(profile.get("split_markers", 0)))
		if bool(profile.get("checkpoint", false)):
			checkpoint_profiles += 1
		if bool(profile.get("fakeout", false)):
			fakeout_profiles += 1
		if bool(profile.get("medal_focus", false)):
			medal_profiles += 1
		if int(profile.get("danger", 0)) >= 3 or family == "danger_pacer":
			danger_profiles += 1
		sample_count += 1
	families.sort()
	if families.size() < MIN_PARKOUR_MEDAL_PACE_GHOST_FAMILIES:
		return {
			"passed": false,
			"reason": "medal pace ghost family variety too low",
			"families": families,
			"sample_count": sample_count,
		}
	if total_nodes < MIN_PARKOUR_MEDAL_PACE_GHOST_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "medal pace ghost node density too low",
			"families": families,
			"total_nodes": total_nodes,
			"sample_count": sample_count,
		}
	if max_split_markers < 6 or checkpoint_profiles <= 0 or fakeout_profiles <= 0 or medal_profiles <= 0 or danger_profiles <= 0 or zones.size() < 4:
		return {
			"passed": false,
			"reason": "medal pace ghost split/checkpoint/fakeout/medal/danger/zone coverage missing",
			"max_split_markers": max_split_markers,
			"checkpoint_profiles": checkpoint_profiles,
			"fakeout_profiles": fakeout_profiles,
			"medal_profiles": medal_profiles,
			"danger_profiles": danger_profiles,
			"zone_count": zones.size(),
		}
	return {
		"passed": true,
		"families": families,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"max_split_markers": max_split_markers,
		"checkpoint_profiles": checkpoint_profiles,
		"fakeout_profiles": fakeout_profiles,
		"medal_profiles": medal_profiles,
		"danger_profiles": danger_profiles,
		"zone_count": zones.size(),
	}


func _smoke_stunt_camera_replay_profile_sample() -> Dictionary:
	var families: Array[String] = []
	var zones := {}
	var sample_count := 0
	var total_nodes := 0
	var total_frames := 0
	var max_drone_count := 0
	var checkpoint_profiles := 0
	var fakeout_profiles := 0
	var medal_profiles := 0
	var danger_profiles := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 120:
			break
		var profile := _stunt_camera_replay_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty() and not families.has(family):
			families.append(family)
		zones[str(profile.get("zone_id", 1))] = true
		total_nodes += int(profile.get("camera_nodes", 0))
		total_frames += int(profile.get("replay_frames", 0))
		max_drone_count = maxi(max_drone_count, int(profile.get("drone_count", 0)))
		if bool(profile.get("checkpoint", false)):
			checkpoint_profiles += 1
		if bool(profile.get("fakeout", false)):
			fakeout_profiles += 1
		if bool(profile.get("medal_focus", false)):
			medal_profiles += 1
		if int(profile.get("danger", 0)) >= 4:
			danger_profiles += 1
		sample_count += 1
	families.sort()
	if families.size() < MIN_PARKOUR_STUNT_CAMERA_FAMILIES:
		return {
			"passed": false,
			"reason": "stunt camera replay family variety too low",
			"families": families,
			"sample_count": sample_count,
		}
	if total_nodes < MIN_PARKOUR_STUNT_CAMERA_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "stunt camera replay node density too low",
			"families": families,
			"total_nodes": total_nodes,
			"sample_count": sample_count,
		}
	if total_frames <= sample_count * 2 or max_drone_count < 4 or checkpoint_profiles <= 0 or fakeout_profiles <= 0 or medal_profiles <= 0 or danger_profiles <= 0 or zones.size() < 4:
		return {
			"passed": false,
			"reason": "stunt camera replay frame/drone/checkpoint/fakeout/medal/danger/zone coverage missing",
			"total_frames": total_frames,
			"max_drone_count": max_drone_count,
			"checkpoint_profiles": checkpoint_profiles,
			"fakeout_profiles": fakeout_profiles,
			"medal_profiles": medal_profiles,
			"danger_profiles": danger_profiles,
			"zone_count": zones.size(),
		}
	return {
		"passed": true,
		"families": families,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_frames": total_frames,
		"max_drone_count": max_drone_count,
		"checkpoint_profiles": checkpoint_profiles,
		"fakeout_profiles": fakeout_profiles,
		"medal_profiles": medal_profiles,
		"danger_profiles": danger_profiles,
		"zone_count": zones.size(),
	}


func _smoke_course_machinery_profile_sample() -> Dictionary:
	var families: Array[String] = []
	var zones := {}
	var sample_count := 0
	var total_nodes := 0
	var total_rotors := 0
	var total_cranes := 0
	var safety_profiles := 0
	var lift_profiles := 0
	var fakeout_profiles := 0
	var medal_profiles := 0
	var danger_profiles := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 120:
			break
		var profile := _course_machinery_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty() and not families.has(family):
			families.append(family)
		zones[str(profile.get("zone_id", 1))] = true
		total_nodes += int(profile.get("machinery_nodes", 0))
		total_rotors += int(profile.get("rotor_count", 0))
		total_cranes += int(profile.get("crane_count", 0))
		if family == "safety_net" or bool(profile.get("checkpoint", false)):
			safety_profiles += 1
		if family == "bounce_lift":
			lift_profiles += 1
		if bool(profile.get("fakeout", false)):
			fakeout_profiles += 1
		if bool(profile.get("medal_focus", false)):
			medal_profiles += 1
		if int(profile.get("danger", 0)) >= 4:
			danger_profiles += 1
		sample_count += 1
	families.sort()
	if families.size() < MIN_PARKOUR_COURSE_MACHINERY_FAMILIES:
		return {
			"passed": false,
			"reason": "course machinery family variety too low",
			"families": families,
			"sample_count": sample_count,
		}
	if total_nodes < MIN_PARKOUR_COURSE_MACHINERY_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "course machinery node density too low",
			"families": families,
			"total_nodes": total_nodes,
			"sample_count": sample_count,
		}
	if total_rotors <= 0 or total_cranes <= 0 or safety_profiles <= 0 or lift_profiles <= 0 or fakeout_profiles <= 0 or medal_profiles <= 0 or danger_profiles <= 0 or zones.size() < 4:
		return {
			"passed": false,
			"reason": "course machinery rotor/crane/safety/lift/fakeout/medal/danger/zone coverage missing",
			"total_rotors": total_rotors,
			"total_cranes": total_cranes,
			"safety_profiles": safety_profiles,
			"lift_profiles": lift_profiles,
			"fakeout_profiles": fakeout_profiles,
			"medal_profiles": medal_profiles,
			"danger_profiles": danger_profiles,
			"zone_count": zones.size(),
		}
	return {
		"passed": true,
		"families": families,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_rotors": total_rotors,
		"total_cranes": total_cranes,
		"safety_profiles": safety_profiles,
		"lift_profiles": lift_profiles,
		"fakeout_profiles": fakeout_profiles,
		"medal_profiles": medal_profiles,
		"danger_profiles": danger_profiles,
		"zone_count": zones.size(),
	}


func _smoke_stunt_venue_diorama_profile_sample() -> Dictionary:
	var families: Array[String] = []
	var zones := {}
	var packs := {}
	var sample_count := 0
	var total_nodes := 0
	var total_landmarks := 0
	var total_trusses := 0
	var max_sign_count := 0
	var checkpoint_profiles := 0
	var fakeout_profiles := 0
	var medal_profiles := 0
	var danger_profiles := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 120:
			break
		var profile := _stunt_venue_diorama_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty() and not families.has(family):
			families.append(family)
		zones[str(profile.get("zone_id", 1))] = true
		packs[str(profile.get("pack", ""))] = true
		total_nodes += int(profile.get("diorama_nodes", 0))
		total_landmarks += int(profile.get("landmark_count", 0))
		total_trusses += int(profile.get("truss_count", 0))
		max_sign_count = maxi(max_sign_count, int(profile.get("sign_count", 0)))
		if bool(profile.get("checkpoint", false)):
			checkpoint_profiles += 1
		if bool(profile.get("fakeout", false)):
			fakeout_profiles += 1
		if bool(profile.get("medal_focus", false)):
			medal_profiles += 1
		if int(profile.get("danger", 0)) >= 4:
			danger_profiles += 1
		sample_count += 1
	families.sort()
	if families.size() < MIN_PARKOUR_STUNT_VENUE_FAMILIES:
		return {
			"passed": false,
			"reason": "stunt venue diorama family variety too low",
			"families": families,
			"sample_count": sample_count,
		}
	if total_nodes < MIN_PARKOUR_STUNT_VENUE_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "stunt venue diorama node density too low",
			"families": families,
			"total_nodes": total_nodes,
			"sample_count": sample_count,
		}
	if total_landmarks <= sample_count * 2 or total_trusses <= sample_count or max_sign_count < 6 or checkpoint_profiles <= 0 or fakeout_profiles <= 0 or medal_profiles <= 0 or danger_profiles <= 0 or zones.size() < 4 or packs.size() < 4:
		return {
			"passed": false,
			"reason": "stunt venue diorama landmark/truss/sign/checkpoint/fakeout/medal/danger/zone/pack coverage missing",
			"total_landmarks": total_landmarks,
			"total_trusses": total_trusses,
			"max_sign_count": max_sign_count,
			"checkpoint_profiles": checkpoint_profiles,
			"fakeout_profiles": fakeout_profiles,
			"medal_profiles": medal_profiles,
			"danger_profiles": danger_profiles,
			"zone_count": zones.size(),
			"pack_count": packs.size(),
		}
	return {
		"passed": true,
		"families": families,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_landmarks": total_landmarks,
		"total_trusses": total_trusses,
		"max_sign_count": max_sign_count,
		"checkpoint_profiles": checkpoint_profiles,
		"fakeout_profiles": fakeout_profiles,
		"medal_profiles": medal_profiles,
		"danger_profiles": danger_profiles,
		"zone_count": zones.size(),
		"pack_count": packs.size(),
	}


func _smoke_run_gap_jump_motion(stage_id: int) -> Dictionary:
	_start_stage(stage_id)
	if mode != "play" or platforms.size() < 2:
		return {"passed": false, "reason": "gap jump stage did not start with enough platforms"}
	var target_rect := _platform_rect(platforms[1])
	player_pos = Vector2(162.0, GROUND_Y)
	player_velocity = Vector2.ZERO
	touch_move_axis = 0.0
	_on_touch_right_down()
	_try_jump_action()
	var peak_y := player_pos.y
	var landed_on_target := false
	for _tick in range(96):
		_process(1.0 / 60.0)
		peak_y = minf(peak_y, player_pos.y)
		if mode != "play":
			_on_touch_move_released()
			return {
				"passed": false,
				"reason": "gap jump motion left play mode",
				"x": player_pos.x,
				"y": player_pos.y,
			}
		if player_pos.x >= target_rect.position.x + 6.0 and player_pos.x <= target_rect.end.x + PLAYER_HALF_WIDTH and absf(player_pos.y - target_rect.position.y) <= 3.0:
			landed_on_target = true
			break
	_on_touch_move_released()
	if not landed_on_target:
		return {
			"passed": false,
			"reason": "gap jump did not land on target platform",
			"x": player_pos.x,
			"y": player_pos.y,
			"target_x": target_rect.position.x,
			"target_y": target_rect.position.y,
			"peak_y": peak_y,
		}
	return {
		"passed": true,
		"target_x": target_rect.position.x,
		"target_y": target_rect.position.y,
		"landed_x": player_pos.x,
		"landed_y": player_pos.y,
		"peak_y": peak_y,
	}


func _smoke_run_obstacle_motion_samples(pack_checks: Dictionary) -> Dictionary:
	var drop_motion := _smoke_run_landing_motion(int(pack_checks.get("timed_drop", -1)), "drop")
	if not bool(drop_motion.get("passed", false)):
		return drop_motion
	var bounce_motion := _smoke_run_landing_motion(int(pack_checks.get("bounce_box", -1)), "bounce")
	if not bool(bounce_motion.get("passed", false)):
		return bounce_motion
	var fake_motion := _smoke_run_fake_finish_motion(int(pack_checks.get("fake_finish", -1)))
	if not bool(fake_motion.get("passed", false)):
		return fake_motion
	return {
		"passed": true,
		"drop": drop_motion,
		"bounce": bounce_motion,
		"fake_finish": fake_motion,
	}


func _smoke_run_landing_motion(stage_id: int, platform_kind: String) -> Dictionary:
	_start_stage(stage_id)
	if mode != "play":
		return {"passed": false, "reason": "%s landing stage did not start" % platform_kind, "stage": stage_id}
	var platform_index := _smoke_find_platform_kind(platform_kind)
	if platform_index < 0:
		return {"passed": false, "reason": "%s platform missing for landing motion" % platform_kind, "stage": stage_id}
	var rect := _platform_rect(platforms[platform_index])
	player_pos = Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y - 10.0)
	player_velocity = Vector2(0.0, 220.0)
	touch_move_axis = 0.0
	_process(1.0 / 12.0)
	if mode != "play":
		return {"passed": false, "reason": "%s landing motion failed the stage" % platform_kind, "stage": stage_id}
	if absf(player_pos.y - rect.position.y) > 3.0:
		return {
			"passed": false,
			"reason": "%s landing motion did not land on platform" % platform_kind,
			"stage": stage_id,
			"player_y": player_pos.y,
			"platform_y": rect.position.y,
		}
	var platform_after: Dictionary = platforms[platform_index]
	if platform_kind == "drop":
		if not bool(platform_after.get("triggered", false)):
			return {"passed": false, "reason": "drop landing did not trigger drop timer", "stage": stage_id}
		for _tick in range(30):
			_process(1.0 / 60.0)
			if mode != "play":
				return {"passed": false, "reason": "drop platform motion failed before deactivation", "stage": stage_id}
		platform_after = platforms[platform_index]
		if bool(platform_after.get("active", true)):
			return {"passed": false, "reason": "drop platform did not deactivate through process ticks", "stage": stage_id}
		return {
			"passed": true,
			"stage": stage_id,
			"kind": platform_kind,
			"triggered": true,
			"deactivated": true,
			"player_y": player_pos.y,
		}
	if platform_kind == "bounce":
		var bounce_velocity := player_velocity.y
		if bounce_velocity != BOUNCE_JUMP_SPEED:
			return {
				"passed": false,
				"reason": "bounce landing did not apply bounce velocity",
				"stage": stage_id,
				"velocity_y": bounce_velocity,
			}
		var landing_y := player_pos.y
		for _tick in range(6):
			_process(1.0 / 60.0)
			if mode != "play":
				return {"passed": false, "reason": "bounce upward motion failed the stage", "stage": stage_id}
		if player_pos.y >= landing_y:
			return {
				"passed": false,
				"reason": "bounce motion did not lift player after landing",
				"stage": stage_id,
				"landing_y": landing_y,
				"player_y": player_pos.y,
			}
		return {
			"passed": true,
			"stage": stage_id,
			"kind": platform_kind,
			"bounce_velocity": bounce_velocity,
			"landing_y": landing_y,
			"lifted_y": player_pos.y,
		}
	return {"passed": false, "reason": "unsupported landing motion kind %s" % platform_kind, "stage": stage_id}


func _smoke_run_fake_finish_motion(stage_id: int) -> Dictionary:
	_start_stage(stage_id)
	if mode != "play" or fake_finish_x <= 0.0:
		return {"passed": false, "reason": "fake finish motion stage did not start with fake finish", "stage": stage_id}
	player_pos = Vector2(maxf(122.0, fake_finish_x - 52.0), GROUND_Y)
	player_velocity = Vector2.ZERO
	touch_move_axis = 0.0
	_on_touch_right_down()
	var triggered_at_x := -1.0
	for _tick in range(60):
		_process(1.0 / 60.0)
		if mode != "play":
			_on_touch_move_released()
			return {"passed": false, "reason": "fake finish motion failed before trigger", "stage": stage_id}
		if fake_finish_triggered:
			triggered_at_x = player_pos.x
			break
	_on_touch_move_released()
	if not fake_finish_triggered:
		return {
			"passed": false,
			"reason": "fake finish motion did not trigger",
			"stage": stage_id,
			"player_x": player_pos.x,
			"fake_finish_x": fake_finish_x,
		}
	if player_velocity.x >= 0.0 or player_velocity.y >= 0.0:
		return {
			"passed": false,
			"reason": "fake finish motion did not apply knockback",
			"stage": stage_id,
			"velocity_x": player_velocity.x,
			"velocity_y": player_velocity.y,
		}
	return {
		"passed": true,
		"stage": stage_id,
		"fake_finish_x": fake_finish_x,
		"triggered_at_x": triggered_at_x,
		"velocity_x": player_velocity.x,
		"velocity_y": player_velocity.y,
	}


func _smoke_run_near_miss_sample(stage_id: int) -> Dictionary:
	_start_stage(stage_id)
	if mode != "play" or platforms.size() < 2:
		return {"passed": false, "reason": "near miss stage did not start", "stage": stage_id}
	var target_index := 1
	var rect := _platform_rect(platforms[target_index])
	var before_count := near_miss_count
	var before_style := run_style_points
	player_pos = Vector2(rect.position.x - 12.0, rect.position.y - 42.0)
	player_velocity = Vector2(MOVE_SPEED, -80.0)
	_update_near_miss_tracking(1.0 / 60.0)
	if near_miss_count <= before_count or run_style_points <= before_style:
		return {
			"passed": false,
			"reason": "near miss did not award style",
			"stage": stage_id,
			"before_count": before_count,
			"after_count": near_miss_count,
			"before_style": before_style,
			"after_style": run_style_points,
		}
	return {
		"passed": true,
		"stage": stage_id,
		"before_count": before_count,
		"after_count": near_miss_count,
		"before_style": before_style,
		"after_style": run_style_points,
		"kind": near_miss_kind,
	}


func _smoke_record_success(step: String, extra: Dictionary = {}) -> void:
	var payload := {
		"step": step,
		"status": "passed",
		"stage_id": current_stage_id,
		"mode": mode,
	}
	for key in extra.keys():
		payload[key] = extra[key]
	smoke_results.append(payload)


func _smoke_mark_failure(reason: String) -> void:
	smoke_failures.append(reason)
	smoke_results.append(
		{
			"step": "parkour_fail_smoke",
			"status": "failed",
			"stage_id": current_stage_id,
			"mode": mode,
			"reason": reason,
		}
	)


func _finish_smoke_test() -> void:
	var report := {
		"label": smoke_test_label,
		"engine": Engine.get_version_info().get("string", ""),
		"game": "parkur-fail-simulator",
		"results": smoke_results,
		"failures": smoke_failures,
	}
	_write_smoke_report(report)
	get_tree().quit(0 if smoke_failures.is_empty() else 1)


func _write_smoke_report(report: Dictionary) -> void:
	var target_path := smoke_test_output_path
	if target_path.strip_edges().is_empty():
		target_path = ProjectSettings.globalize_path("user://parkour_fail_simulator_smoke.json")
	var directory := target_path.get_base_dir()
	if not directory.is_empty():
		DirAccess.make_dir_recursive_absolute(directory)
	var file := FileAccess.open(target_path, FileAccess.WRITE)
	if file == null:
		push_error("Unable to write smoke report to %s" % target_path)
		return
	file.store_string(JSON.stringify(report, "  "))
	file.store_string("\n")
	file.close()


func _start_store_capture() -> void:
	if store_capture_width > 0 and store_capture_height > 0 and not DisplayServer.get_name().to_lower().contains("headless"):
		get_window().size = Vector2i(store_capture_width, store_capture_height)
	if not _prepare_store_capture_scene():
		_finish_store_capture_failure("capture stage did not load")
		return
	store_capture_frame_count = 0
	store_capture_started = true


func _prepare_store_capture_scene() -> bool:
	LocaleBus.set_locale(store_capture_locale)
	var stage_id: int = clampi(store_capture_stage_id, 1, library.stage_count())
	_start_stage(stage_id)
	if active_stage.is_empty() or platforms.is_empty():
		return false
	elapsed_time = maxf(1.0, float(active_stage.get("target_duration_seconds", 25)) * 0.38)
	var platform_index := mini(2, platforms.size() - 1)
	var rect := _platform_rect(platforms[platform_index])
	player_pos = Vector2(rect.position.x + rect.size.x * 0.58, rect.position.y)
	player_velocity = Vector2(110.0, -120.0)
	if checkpoint_marker_x > 0.0:
		checkpoint_active = true
		checkpoint_pos = Vector2(checkpoint_marker_x, GROUND_Y)
	stunt_pulse_timer = 0.9
	stunt_pulse_kind = "checkpoint" if checkpoint_active else "run"
	stunt_pulse_color = Color("ffc857") if checkpoint_active else Color("57e3ff")
	_update_play_labels()
	_apply_store_capture_overlay()
	queue_redraw()
	return true


func _apply_store_capture_overlay() -> void:
	var locale := LocaleBus.get_locale()
	var showcase_key := "store_showcase_title_tr" if locale == "tr" else "store_showcase_title_en"
	var subtitle_key := "store_showcase_subtitle_tr" if locale == "tr" else "store_showcase_subtitle_en"
	status_label.text = "%s | %s" % [active_stage.get("display_name", "Z1-01"), active_stage.get(showcase_key, "Medal Line")]
	info_label.text = "%s\n%s" % [active_stage.get(showcase_key, "Medal Line"), active_stage.get(subtitle_key, "Jump timing and clean landings drive every replay.")]
	info_label.size = Vector2(1040, 98)
	detail_label.visible = false
	stage_selector.visible = false
	language_button.visible = false
	retry_button.visible = false


func _tick_store_capture_frame() -> bool:
	if not store_capture_enabled or not store_capture_started:
		return false
	store_capture_frame_count += 1
	if store_capture_frame_count >= 2:
		store_capture_started = false
		_finish_store_capture()
	return true


func _finish_store_capture_failure(reason: String) -> void:
	_write_store_capture_packet(
		{
			"status": "failed",
			"reason": reason,
			"game": "parkur-fail-simulator",
			"stage_id": store_capture_stage_id,
			"locale": store_capture_locale,
			"requested_width": store_capture_width,
			"requested_height": store_capture_height,
			"output_path": store_capture_output_path,
		}
	)
	get_tree().quit(1)


func _finish_store_capture() -> void:
	var output_path := _store_capture_path(store_capture_output_path, "user://parkour_fail_simulator_store_capture.png")
	var review_packet_path := _store_capture_path(store_capture_review_packet_path, output_path + ".json")
	if DisplayServer.get_name().to_lower().contains("headless"):
		_write_store_capture_packet(_store_capture_failure_packet("headless renderer cannot provide store screenshot pixels", output_path, review_packet_path), review_packet_path)
		get_tree().quit(1)
		return
	var viewport_texture := get_viewport().get_texture()
	if viewport_texture == null:
		_write_store_capture_packet(_store_capture_failure_packet("headless renderer did not provide a viewport texture", output_path, review_packet_path), review_packet_path)
		get_tree().quit(1)
		return
	var image := viewport_texture.get_image()
	if image == null:
		_write_store_capture_packet(_store_capture_failure_packet("headless renderer did not provide a viewport image", output_path, review_packet_path), review_packet_path)
		get_tree().quit(1)
		return
	if store_capture_width > 0 and store_capture_height > 0 and (image.get_width() != store_capture_width or image.get_height() != store_capture_height):
		image.resize(store_capture_width, store_capture_height, Image.INTERPOLATE_LANCZOS)
	image.convert(Image.FORMAT_RGB8)
	var directory := output_path.get_base_dir()
	if not directory.is_empty():
		DirAccess.make_dir_recursive_absolute(directory)
	var save_error := image.save_png(output_path)
	_write_store_capture_packet(
		{
			"status": "passed" if save_error == OK else "failed",
			"save_error": save_error,
			"game": "parkur-fail-simulator",
			"engine": Engine.get_version_info().get("string", ""),
			"stage_id": current_stage_id,
			"stage_display_name": active_stage.get("display_name", ""),
			"locale": LocaleBus.get_locale(),
			"output_path": output_path,
			"review_packet_path": review_packet_path,
			"image_width": image.get_width(),
			"image_height": image.get_height(),
			"mode": mode,
			"cmdline_user_args": OS.get_cmdline_user_args(),
			"captured_at_unix": Time.get_unix_time_from_system(),
		},
		review_packet_path
	)
	get_tree().quit(0 if save_error == OK else 1)


func _store_capture_failure_packet(reason: String, output_path: String, review_packet_path: String) -> Dictionary:
	return {
		"status": "failed",
		"reason": reason,
		"game": "parkur-fail-simulator",
		"engine": Engine.get_version_info().get("string", ""),
		"stage_id": current_stage_id,
		"stage_display_name": active_stage.get("display_name", ""),
		"locale": LocaleBus.get_locale(),
		"output_path": output_path,
		"review_packet_path": review_packet_path,
		"requested_width": store_capture_width,
		"requested_height": store_capture_height,
		"mode": mode,
		"cmdline_user_args": OS.get_cmdline_user_args(),
		"captured_at_unix": Time.get_unix_time_from_system(),
	}


func _write_store_capture_packet(packet: Dictionary, explicit_path: String = "") -> void:
	var target_path := explicit_path
	if target_path.strip_edges().is_empty():
		target_path = _store_capture_path(store_capture_review_packet_path, store_capture_output_path + ".json")
	var directory := target_path.get_base_dir()
	if not directory.is_empty():
		DirAccess.make_dir_recursive_absolute(directory)
	var file := FileAccess.open(target_path, FileAccess.WRITE)
	if file == null:
		push_error("Unable to write store capture packet to %s" % target_path)
		return
	file.store_string(JSON.stringify(packet, "  "))
	file.store_string("\n")
	file.close()


func _store_capture_path(path_value: String, fallback: String) -> String:
	var resolved := path_value if not path_value.strip_edges().is_empty() else fallback
	if resolved.begins_with("user://") or resolved.begins_with("res://"):
		return ProjectSettings.globalize_path(resolved)
	if resolved.is_absolute_path():
		return resolved
	var cwd := OS.get_environment("PWD")
	if not cwd.is_empty():
		return cwd.path_join(resolved)
	return ProjectSettings.globalize_path("res://").get_base_dir().path_join(resolved)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	title_label = Label.new()
	title_label.position = Vector2(34, 20)
	title_label.label_settings = _label_settings(42, Color("f5f7fc"))
	layer.add_child(title_label)

	status_label = Label.new()
	status_label.position = Vector2(34, 72)
	status_label.label_settings = _label_settings(22, Color("57e3ff"))
	layer.add_child(status_label)

	info_label = Label.new()
	info_label.position = Vector2(34, 106)
	info_label.size = Vector2(1180, 88)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.label_settings = _label_settings(20, Color("f5f7fc"))
	layer.add_child(info_label)

	detail_label = Label.new()
	detail_label.position = Vector2(34, 196)
	detail_label.size = Vector2(1180, 118)
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_label.label_settings = _label_settings(18, Color("d0d7e6"))
	layer.add_child(detail_label)

	stage_selector = OptionButton.new()
	stage_selector.position = Vector2(34, 322)
	stage_selector.size = Vector2(360, 48)
	stage_selector.item_selected.connect(_on_stage_selector_changed)
	layer.add_child(stage_selector)

	start_button = Button.new()
	start_button.position = Vector2(412, 322)
	start_button.size = Vector2(200, 48)
	start_button.pressed.connect(_on_start_pressed)
	layer.add_child(start_button)

	retry_button = Button.new()
	retry_button.position = Vector2(630, 322)
	retry_button.size = Vector2(180, 48)
	retry_button.pressed.connect(_on_retry_pressed)
	layer.add_child(retry_button)

	language_button = Button.new()
	language_button.position = Vector2(1040, 20)
	language_button.size = Vector2(190, 46)
	language_button.pressed.connect(_on_language_pressed)
	layer.add_child(language_button)

	haptics_button = Button.new()
	haptics_button.position = Vector2(1040, 74)
	haptics_button.size = Vector2(90, 40)
	haptics_button.pressed.connect(_on_haptics_pressed)
	layer.add_child(haptics_button)

	motion_button = Button.new()
	motion_button.position = Vector2(1140, 74)
	motion_button.size = Vector2(90, 40)
	motion_button.pressed.connect(_on_motion_pressed)
	layer.add_child(motion_button)

	touch_left_button = Button.new()
	touch_left_button.position = Vector2(34, 608)
	touch_left_button.size = Vector2(132, 58)
	touch_left_button.visible = false
	touch_left_button.button_down.connect(_on_touch_left_down)
	touch_left_button.button_up.connect(_on_touch_move_released)
	layer.add_child(touch_left_button)

	touch_right_button = Button.new()
	touch_right_button.position = Vector2(182, 608)
	touch_right_button.size = Vector2(132, 58)
	touch_right_button.visible = false
	touch_right_button.button_down.connect(_on_touch_right_down)
	touch_right_button.button_up.connect(_on_touch_move_released)
	layer.add_child(touch_right_button)

	touch_jump_button = Button.new()
	touch_jump_button.position = Vector2(1060, 596)
	touch_jump_button.size = Vector2(170, 64)
	touch_jump_button.visible = false
	touch_jump_button.pressed.connect(_on_touch_jump_pressed)
	layer.add_child(touch_jump_button)

	result_backdrop = ColorRect.new()
	result_backdrop.position = Vector2.ZERO
	result_backdrop.size = Vector2(1280, 720)
	result_backdrop.color = Color(0.03, 0.05, 0.08, 0.24)
	result_backdrop.visible = false
	result_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(result_backdrop)

	result_panel = PanelContainer.new()
	result_panel.position = Vector2(248, 490)
	result_panel.size = Vector2(784, 168)
	result_panel.visible = false
	result_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_panel.pivot_offset = result_panel.size * 0.5
	layer.add_child(result_panel)

	var result_style := StyleBoxFlat.new()
	result_style.bg_color = Color("17202b")
	result_style.border_color = Color("57e3ff")
	result_style.set_border_width_all(4)
	result_style.set_corner_radius_all(26)
	result_style.shadow_color = Color(0.0, 0.0, 0.0, 0.34)
	result_style.shadow_size = 16
	result_panel.add_theme_stylebox_override("panel", result_style)

	var result_margin := MarginContainer.new()
	result_margin.add_theme_constant_override("margin_left", 24)
	result_margin.add_theme_constant_override("margin_top", 18)
	result_margin.add_theme_constant_override("margin_right", 24)
	result_margin.add_theme_constant_override("margin_bottom", 18)
	result_panel.add_child(result_margin)

	var result_layout := VBoxContainer.new()
	result_layout.add_theme_constant_override("separation", 8)
	result_margin.add_child(result_layout)

	result_title_label = Label.new()
	result_title_label.label_settings = _label_settings(28, Color("57e3ff"))
	result_layout.add_child(result_title_label)

	result_summary_label = Label.new()
	result_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_summary_label.label_settings = _label_settings(20, Color("f5f7fc"))
	result_layout.add_child(result_summary_label)

	result_hint_label = Label.new()
	result_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_hint_label.label_settings = _label_settings(18, Color("d0d7e6"))
	result_layout.add_child(result_hint_label)

	_style_button(stage_selector, Color("1d2735"), Color("f5f7fc"), Color("57e3ff"))
	_style_button(start_button, Color("57e3ff"), Color("10141f"), Color("b8ff65"))
	_style_button(retry_button, Color("ffc857"), Color("10141f"), Color("ff6b57"))
	_style_button(language_button, Color("1d2735"), Color("f5f7fc"), Color("ff5fd2"))
	_style_button(touch_left_button, Color("1d2735"), Color("f5f7fc"), Color("57e3ff"))
	_style_button(touch_right_button, Color("1d2735"), Color("f5f7fc"), Color("57e3ff"))
	_style_button(touch_jump_button, Color("b8ff65"), Color("10141f"), Color("57e3ff"))
	_refresh_feedback_buttons()


func _setup_audio() -> void:
	ui_sfx_player = AudioStreamPlayer.new()
	action_sfx_player = AudioStreamPlayer.new()
	result_sfx_player = AudioStreamPlayer.new()
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -15.0

	add_child(ui_sfx_player)
	add_child(action_sfx_player)
	add_child(result_sfx_player)
	add_child(music_player)

	_register_audio("ui_select", "res://audio/cc0/kenney/common/ui_select.ogg")
	_register_audio("ui_confirm", "res://audio/cc0/kenney/common/ui_confirm.ogg")
	_register_audio("ui_back", "res://audio/cc0/kenney/common/ui_back.ogg")
	_register_audio("parkour_jump", "res://audio/cc0/kenney/parkour-fail-simulator/parkour_jump.ogg")
	_register_audio("parkour_fail", "res://audio/cc0/kenney/parkour-fail-simulator/parkour_fail.ogg")
	_register_audio("parkour_goal", "res://audio/cc0/kenney/parkour-fail-simulator/parkour_goal.ogg")
	_register_audio("parkour_loop", "res://audio/parkour-fail-simulator/parkour_loop.wav")
	for cue_name in ["parkour_jump", "parkour_clean_land", "parkour_venue", "parkour_wall_scrape", "parkour_foot_plant", "parkour_cable_tension", "parkour_fail", "parkour_goal"]:
		_register_audio_variants(cue_name, "res://audio/internal/variants/%s" % cue_name)
	_sync_music()


func _register_audio(cue_name: String, path: String) -> void:
	if path.ends_with(".ogg"):
		var stream := AudioStreamOggVorbis.load_from_file(path)
		if stream != null:
			audio_streams[cue_name] = stream
	elif ResourceLoader.exists(path):
		audio_streams[cue_name] = load(path)


func _register_audio_variants(cue_name: String, folder: String) -> void:
	for variant in range(1, 4):
		var variant_name := "%s_v%02d" % [cue_name, variant]
		_register_audio(variant_name, "%s/%s.wav" % [folder, variant_name])


func _sfx_stream(cue_name: String):
	var variants: Array = []
	for variant in range(1, 4):
		var variant_name := "%s_v%02d" % [cue_name, variant]
		if audio_streams.has(variant_name):
			variants.append(audio_streams[variant_name])
	if not variants.is_empty():
		return variants[int(Time.get_ticks_msec()) % variants.size()]
	return audio_streams.get(cue_name, null)


func _process(delta: float) -> void:
	ambient_phase += delta
	_tick_feedback(delta)
	if _tick_store_capture_frame():
		return
	if mode != "play":
		queue_redraw()
		return

	elapsed_time += delta
	var move_axis := Input.get_axis("ui_left", "ui_right")
	if absf(touch_move_axis) > absf(move_axis):
		move_axis = touch_move_axis
	player_velocity.x = move_axis * MOVE_SPEED
	if Input.is_action_just_pressed("ui_accept"):
		_try_jump_action()
	player_velocity.y += GRAVITY * delta

	_update_drop_platforms(delta)

	var next_pos := player_pos + player_velocity * delta
	var landed := false
	for index in range(platforms.size()):
		var platform: Dictionary = platforms[index]
		if not bool(platform.get("active", true)):
			continue
		var rect := _platform_rect(platform)
		if player_velocity.y >= 0.0 and player_pos.y <= rect.position.y + 6.0:
			var feet_will_cross := next_pos.y >= rect.position.y
			var inside_x := next_pos.x >= rect.position.x - PLAYER_HALF_WIDTH and next_pos.x <= rect.position.x + rect.size.x + PLAYER_HALF_WIDTH
			if feet_will_cross and inside_x:
				next_pos.y = rect.position.y
				player_velocity.y = 0.0
				landed = true
				_handle_platform_landing(index)
				break

	if not landed and next_pos.y > FALL_LIMIT_Y:
		if checkpoint_active and respawn_left > 0:
			_respawn_from_checkpoint()
			return
		_fail_stage()
		return

	player_pos = next_pos
	_update_near_miss_tracking(delta)

	if fake_finish_x > 0.0 and not fake_finish_triggered and player_pos.x >= fake_finish_x:
		fake_finish_triggered = true
		player_velocity = Vector2(-180.0, -240.0)
		_start_stunt_pulse("fake_finish", Color("ff5fd2"), 0.72)
		_play_sfx("parkour_venue")
		_pulse_haptic(58, true)
		_trigger_flash(Color("ff5fd2"), 0.12)

	if checkpoint_marker_x > 0.0 and not checkpoint_active and player_pos.x >= checkpoint_marker_x:
		checkpoint_active = true
		checkpoint_recovery_timer = 0.82
		checkpoint_recovery_pos = player_pos
		checkpoint_recovery_kind = "activate"
		_start_stunt_pulse("checkpoint", Color("ffc857"), 0.58)
		_play_sfx("parkour_venue")
		_pulse_haptic(28)
		_trigger_flash(Color("ffc857"), 0.1)

	if player_pos.x >= finish_x:
		_win_stage()
		return

	_update_play_labels()
	_refresh_touch_controls()
	queue_redraw()


func _tick_feedback(delta: float) -> void:
	var needs_redraw := false
	if haptic_cooldown > 0.0:
		haptic_cooldown = maxf(haptic_cooldown - delta, 0.0)
	if flash_alpha > 0.0:
		flash_alpha = maxf(flash_alpha - delta * 1.6, 0.0)
		needs_redraw = true
	if stunt_pulse_timer > 0.0:
		stunt_pulse_timer = maxf(stunt_pulse_timer - delta * 0.94, 0.0)
		needs_redraw = true
	if stunt_shake > 0.0:
		stunt_shake = maxf(stunt_shake - delta * 20.0, 0.0)
		needs_redraw = true
	if landing_feedback_timer > 0.0:
		landing_feedback_timer = maxf(landing_feedback_timer - delta * 1.75, 0.0)
		needs_redraw = true
	if clean_landing_timer > 0.0:
		clean_landing_timer = maxf(clean_landing_timer - delta * 1.85, 0.0)
		needs_redraw = true
	if fail_feedback_timer > 0.0:
		fail_feedback_timer = maxf(fail_feedback_timer - delta * 1.28, 0.0)
		needs_redraw = true
	if near_miss_timer > 0.0:
		near_miss_timer = maxf(near_miss_timer - delta * 1.65, 0.0)
		needs_redraw = true
	if checkpoint_recovery_timer > 0.0:
		checkpoint_recovery_timer = maxf(checkpoint_recovery_timer - delta * 1.32, 0.0)
		needs_redraw = true
	if fail_ghost_timer > 0.0:
		fail_ghost_timer = maxf(fail_ghost_timer - delta * 0.92, 0.0)
		needs_redraw = true
	if result_panel.visible:
		if result_pulse > 0.0:
			result_pulse = maxf(result_pulse - delta * 2.0, 0.0)
		var scale_value := 1.0 + result_pulse * 0.04
		result_panel.scale = Vector2(scale_value, scale_value)
		needs_redraw = true
	else:
		result_panel.scale = Vector2.ONE
	if needs_redraw:
		queue_redraw()


func _draw() -> void:
	var stage_ref := active_stage if mode == "play" else preview_stage
	var palette := _zone_palette(stage_ref)
	var sky: Color = palette.get("sky", Color("10141f"))
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	var ground: Color = palette.get("ground", Color("161d2a"))
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ff5fd2"))

	draw_set_transform(_stunt_shake_offset(), 0.0, Vector2.ONE)
	PremiumCanvas.draw_vertical_gradient(self, Rect2(Vector2.ZERO, Vector2(1280, 720)), sky.darkened(0.20), sky.lightened(0.08), 28)
	PremiumCanvas.draw_radial_glow(self, Vector2(988, 136), 250.0, Color(horizon.r, horizon.g, horizon.b, 0.20), 8)
	PremiumCanvas.draw_radial_glow(self, Vector2(230, 520), 220.0, Color(accent.r, accent.g, accent.b, 0.12), 7)
	PremiumCanvas.draw_light_beams(self, Vector2(720, 0), Color(horizon.r, horizon.g, horizon.b, 0.055), 340.0, 620.0, 5)
	PremiumCanvas.draw_fine_noise(self, Vector2(1280, 720), Color(1.0, 1.0, 1.0, 0.026), 30.0, 1.0)
	PremiumCanvas.draw_depth_particles(self, Rect2(0.0, 70.0, 1280.0, 470.0), Color(horizon.r, horizon.g, horizon.b, 0.07), ambient_phase, 34, 2.0)
	PremiumCanvas.draw_halftone_field(self, Rect2(820.0, 72.0, 360.0, 220.0), Color(trim.r, trim.g, trim.b, 0.070), ambient_phase, 12, 6, 6.0)
	PremiumCanvas.draw_confetti_stream(self, Rect2(44.0, 72.0, 1180.0, 500.0), [accent, trim, horizon], ambient_phase * 0.36, 34)
	PremiumCanvas.draw_neon_rain(self, Rect2(30.0, 70.0, 1220.0, 500.0), Color(accent.r, accent.g, accent.b, 0.060), ambient_phase * 0.68, 24)
	PremiumCanvas.draw_sticker_bomb(self, Rect2(68.0, 78.0, 1120.0, 440.0), [accent, trim, horizon, Color("b8ff65")], ambient_phase * 0.72, 24, 0.70)
	for stripe in range(5):
		var stripe_y := 128.0 + stripe * 44.0
		draw_rect(Rect2(88.0 + stripe * 18.0, stripe_y, 964.0 - stripe * 36.0, 10.0), Color(accent.r, accent.g, accent.b, 0.05 + stripe * 0.012))
	PremiumCanvas.draw_parallax_silhouette(self, Rect2(0.0, 224.0, 1280.0, 326.0), Color(horizon.r, horizon.g, horizon.b, 0.30), ambient_phase * 0.32, 4, 16)
	for building in range(7):
		var width := 68.0 + float((building * 17) % 52)
		var height := 142.0 + float((building * 41) % 188)
		var x := 42.0 + building * 170.0
		var rect := Rect2(x, 530.0 - height, width, height)
		draw_rect(Rect2(rect.position + Vector2(10.0, 12.0), rect.size), Color(0.0, 0.0, 0.0, 0.18))
		draw_rect(rect, Color(0.11, 0.15, 0.22, 0.9))
		draw_rect(Rect2(rect.position.x + 10.0, rect.position.y + 18.0, rect.size.x - 20.0, 10.0), Color(trim.r, trim.g, trim.b, 0.16))
		draw_rect(Rect2(rect.position.x + 14.0, rect.position.y + 48.0, rect.size.x - 28.0, 8.0), Color(accent.r, accent.g, accent.b, 0.10))

	for sign in range(4):
		var sign_rect := Rect2(118.0 + sign * 282.0, 268.0 - float(sign % 2) * 26.0, 178.0, 62.0)
		PremiumCanvas.draw_holo_billboard(self, sign_rect, Color(sky.r, sky.g, sky.b, 0.76), trim if sign % 2 == 0 else accent, horizon, ambient_phase + sign, 3)
		PremiumCanvas.draw_star_sparkle(self, sign_rect.position + Vector2(146.0, 16.0), 11.0, Color(1.0, 1.0, 1.0, 0.20), ambient_phase + sign, 4)

	draw_rect(Rect2(0, 612, 1280, 108), ground)
	PremiumCanvas.draw_floor_grid(self, Rect2(0, 576, 1280, 144), Color(1.0, 1.0, 1.0, 0.025), Color(accent.r, accent.g, accent.b, 0.06), 96.0)
	if kenney_platformer_tilemap != null:
		draw_texture_rect(kenney_platformer_tilemap, Rect2(0, 576, 1280, 144), true, Color(1.0, 1.0, 1.0, 0.045))
	PremiumCanvas.draw_speed_lines(self, Rect2(0.0, 92.0, 1280.0, 486.0), Color(accent.r, accent.g, accent.b, 0.045), ambient_phase * 1.2, 20, Vector2.LEFT)
	PremiumCanvas.draw_marquee_lights(self, Rect2(0, 576, 1280, 144), Color(trim.r, trim.g, trim.b, 0.18), ambient_phase, 30, 3.5)
	draw_rect(Rect2(0, 576, 1280, 18), Color("1d2735"))
	PremiumCanvas.draw_gloss_sweep(self, Rect2(0, 576, 1280, 144), Color(1.0, 1.0, 1.0, 0.05), ambient_phase * 0.82, 320.0)
	_draw_parkour_perspective_course(accent, trim, horizon, ground)
	_draw_zone_weather_layer(stage_ref, accent, trim, horizon, ground)
	_draw_stunt_venue_diorama_layer(stage_ref, accent, trim, horizon, ground)
	_draw_safety_crew_population(stage_ref, accent, trim, horizon, ground)
	_draw_moving_foreground_rig(stage_ref, accent, trim, horizon, ground)
	_draw_course_machinery_layer(stage_ref, accent, trim, horizon, ground)
	_draw_course_broadcast_layer(stage_ref, accent, trim, horizon, ground)
	_draw_stunt_camera_replay_layer(stage_ref, accent, trim, horizon)
	_draw_medal_pace_ghost_layer(stage_ref, accent, trim, horizon)
	_draw_stunt_objective_beacon_layer(stage_ref, accent, trim, horizon)
	_draw_route_setpiece_markers(stage_ref, accent, trim, horizon)
	_draw_fail_gallery_postcards(accent, trim, horizon)
	_draw_training_milestone_ribbon(accent, trim, horizon)
	_draw_training_note_cards(accent, trim, horizon)
	_draw_store_showcase_marker(stage_ref, accent, trim, horizon)
	_draw_story_arc_card(stage_ref, accent, trim, horizon)
	_draw_mastery_contract_card(stage_ref, accent, trim, horizon)
	_draw_progression_map_strip(stage_ref, accent, trim, horizon)
	_draw_route_danger_meter(stage_ref, accent, trim, horizon)
	_draw_stunt_cinematic_pulse(accent, trim, horizon)
	_draw_fail_impact_feedback(accent, trim, horizon)
	_draw_course_foreground_depth_layer(stage_ref, accent, trim, horizon, ground)

	for platform in platforms:
		if not bool(platform.get("active", true)):
			continue
		var rect := _platform_rect(platform)
		var kind := str(platform.get("kind", "platform"))
		var color := Color("f5f7fc")
		if kind == "drop":
			color = Color("ff6b57")
		elif kind == "bounce":
			color = Color("b8ff65")
		elif kind == "swing":
			color = accent
		elif kind == "narrow":
			color = Color("ffc857")
		PremiumCanvas.draw_shadow(self, rect.get_center() + Vector2(10.0, 18.0), Vector2(rect.size.x + 32.0, rect.size.y + 18.0), 0.24)
		PremiumCanvas.draw_radial_glow(self, rect.get_center(), maxf(rect.size.x, 80.0) * 0.55, Color(color.r, color.g, color.b, 0.10), 4)
		draw_rect(rect, color)
		PremiumCanvas.draw_gloss_sweep(self, rect, Color(1.0, 1.0, 1.0, 0.16), ambient_phase + rect.position.x * 0.01, maxf(52.0, rect.size.x * 0.48))
		draw_rect(rect, Color("10141f"), false, 3.0)
		draw_rect(Rect2(rect.position.x + 6.0, rect.position.y + 4.0, rect.size.x - 12.0, 6.0), Color(trim.r, trim.g, trim.b, 0.22))
		if rect.size.x > 92.0:
			PremiumCanvas.draw_halftone_field(self, rect.grow(-8.0), Color("10141f", 0.09), ambient_phase + rect.position.x * 0.01, 6, 2, 3.0)
		_draw_platform_surface_identity(platform, rect, color, accent, trim, horizon)
		_draw_platform_atlas_skin(platform, rect, color)
		_draw_moving_obstacle_setpiece(platform, rect, kind, color, accent, trim, horizon)
		if bool(platform.get("checkpoint_marker", false)):
			draw_rect(Rect2(rect.position.x + rect.size.x * 0.5 - 4.0, rect.position.y - 86.0, 8.0, 86.0), Color("ffc857"))
			PremiumCanvas.draw_comic_burst(self, Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y - 92.0), 16.0, 31.0, Color("ffc857", 0.16), 9, ambient_phase)
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				126 + int(rect.position.x) % 70,
				Rect2(rect.position.x + rect.size.x * 0.5 - 26.0, rect.position.y - 118.0, 52.0, 52.0),
				Color(1.0, 1.0, 1.0, 0.58)
			)
		if bool(platform.get("decoy_marker", false)):
			draw_rect(Rect2(rect.position.x + rect.size.x * 0.5 - 4.0, rect.position.y - 74.0, 8.0, 74.0), Color("ff5fd2"))
			draw_rect(Rect2(rect.position.x + rect.size.x * 0.5 + 4.0, rect.position.y - 74.0, 34.0, 18.0), Color("ff5fd2"))
			PremiumCanvas.draw_comic_burst(self, Vector2(rect.position.x + rect.size.x * 0.5 + 20.0, rect.position.y - 76.0), 14.0, 28.0, Color("ff5fd2", 0.14), 9, -ambient_phase)
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				126 + (int(rect.position.x) + 11) % 70,
				Rect2(rect.position.x + rect.size.x * 0.5 - 20.0, rect.position.y - 103.0, 46.0, 46.0),
				Color(1.0, 1.0, 1.0, 0.48)
			)

	_draw_landing_feedback(accent, trim, horizon)
	_draw_clean_landing_feedback(accent, trim, horizon)
	_draw_near_miss_feedback(accent, trim, horizon)
	_draw_fail_ghost_replay(accent, trim, horizon)
	_draw_finish_festival_gate(stage_ref, accent, trim, horizon)
	_draw_player_takeoff_window_layer(stage_ref, accent, trim, horizon)
	_draw_player_landing_intent_layer(stage_ref, accent, trim, horizon)
	_draw_player()
	_draw_player_contact_grab_layer(accent, trim, horizon)
	_draw_bounce_surface_compression_layer(accent, trim, horizon)
	_draw_wall_scrape_followthrough(accent, trim, horizon)
	_draw_foot_plant_followthrough(accent, trim, horizon)
	_draw_swing_brace_followthrough(accent, trim, horizon)
	_draw_player_landing_recovery_choreography(accent, trim, horizon)
	_draw_player_contact_consequence_layer(accent, trim, horizon)
	PremiumCanvas.draw_letterbox_vignette(self, Vector2(1280, 720), Color(0.0, 0.0, 0.0, 0.16))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_store_portrait_showcase_tail(stage_ref, accent, trim, horizon, ground)

	if flash_alpha > 0.0:
		var overlay := flash_color
		overlay.a = flash_alpha
		draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), overlay)


func _draw_store_portrait_showcase_tail(stage: Dictionary, accent: Color, trim: Color, horizon: Color, ground: Color) -> void:
	if not store_capture_enabled:
		return
	var viewport_size := get_viewport_rect().size
	if viewport_size.y <= 760.0:
		return
	var tail_rect := Rect2(0.0, 720.0, 1280.0, viewport_size.y - 720.0)
	var dark_ground := ground.darkened(0.12)
	PremiumCanvas.draw_vertical_gradient(self, tail_rect, dark_ground, ground.lightened(0.05), 26)
	PremiumCanvas.draw_floor_grid(self, tail_rect, Color(1.0, 1.0, 1.0, 0.018), Color(accent.r, accent.g, accent.b, 0.05), 112.0)
	PremiumCanvas.draw_radial_glow(self, Vector2(210.0, tail_rect.position.y + 260.0), 320.0, Color(accent.r, accent.g, accent.b, 0.12), 7)
	PremiumCanvas.draw_radial_glow(self, Vector2(1018.0, tail_rect.position.y + 520.0), 360.0, Color(horizon.r, horizon.g, horizon.b, 0.12), 7)
	PremiumCanvas.draw_depth_particles(self, tail_rect.grow(-28.0), Color(trim.r, trim.g, trim.b, 0.055), ambient_phase * 0.72, 46, 2.0)
	for rail in range(5):
		var x := 150.0 + float(rail) * 245.0
		draw_line(Vector2(640.0, 724.0), Vector2(x, viewport_size.y - 54.0), Color(accent.r, accent.g, accent.b, 0.07), 2.5)
	for row in range(5):
		var row_y := tail_rect.position.y + 92.0 + float(row) * 230.0
		var width := 880.0 - float(row % 2) * 120.0
		var rect := Rect2(640.0 - width * 0.5, row_y, width, 86.0)
		draw_rect(Rect2(rect.position + Vector2(9.0, 12.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
		draw_rect(rect, Color(0.98, 0.98, 0.92, 0.14))
		draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.22), false, 3.0)
		PremiumCanvas.draw_gloss_sweep(self, rect, Color(1.0, 1.0, 1.0, 0.06), ambient_phase + float(row), 220.0)
		for node in range(6):
			var node_center := rect.position + Vector2(62.0 + float(node) * (rect.size.x - 124.0) / 5.0, 43.0)
			var filled := node <= row
			draw_circle(node_center, 12.0, Color(accent.r, accent.g, accent.b, 0.45 if filled else 0.12))
			draw_circle(node_center, 18.0, Color(horizon.r, horizon.g, horizon.b, 0.18 if filled else 0.06), false, 3.0)
		var platform_rect := Rect2(rect.position.x + rect.size.x - 196.0, rect.position.y + 24.0, 132.0, 28.0)
		draw_rect(platform_rect, Color("f5f7fc", 0.70))
		draw_rect(platform_rect, Color("10141f", 0.72), false, 2.0)
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, 126 + (row * 13) % 70, Rect2(rect.position.x + 24.0, rect.position.y + 12.0, 60.0, 60.0), Color(1.0, 1.0, 1.0, 0.42))
	var bottom_panel := Rect2(82.0, viewport_size.y - 278.0, 1116.0, 178.0)
	draw_rect(Rect2(bottom_panel.position + Vector2(8.0, 10.0), bottom_panel.size), Color(0.0, 0.0, 0.0, 0.18))
	draw_rect(bottom_panel, Color(0.05, 0.07, 0.12, 0.58))
	draw_rect(bottom_panel, Color(accent.r, accent.g, accent.b, 0.26), false, 3.0)
	var medal_colors: Array[Color] = [accent, trim, horizon]
	for medal in range(8):
		var center := bottom_panel.position + Vector2(76.0 + float(medal) * 132.0, 88.0)
		PremiumCanvas.draw_premium_coin(self, center, 24.0, medal_colors[medal % medal_colors.size()], Color(1.0, 1.0, 1.0, 0.48), ambient_phase + medal)


func _draw_parkour_perspective_course(accent: Color, trim: Color, horizon: Color, ground: Color) -> void:
	var vanishing := Vector2(650.0, 260.0)
	var rail_color := Color(accent.r, accent.g, accent.b, 0.12)
	for rail in range(6):
		var bottom_x := 80.0 + float(rail) * 224.0
		draw_line(vanishing + Vector2((float(rail) - 2.5) * 18.0, 0.0), Vector2(bottom_x, 606.0), rail_color, 3.0)
	for band in range(7):
		var t := float(band) / 6.0
		var y := lerpf(330.0, 608.0, pow(t, 1.45))
		var width := lerpf(180.0, 1220.0, pow(t, 1.2))
		draw_line(Vector2(640.0 - width * 0.5, y), Vector2(640.0 + width * 0.5, y), Color(horizon.r, horizon.g, horizon.b, 0.06 + t * 0.06), 2.0 + t * 4.0)
	for platform in platforms:
		if not bool(platform.get("active", true)):
			continue
		var rect := _platform_rect(platform)
		var kind := str(platform.get("kind", "platform"))
		var depth := clampf((rect.position.y - 250.0) / 360.0, 0.28, 1.0)
		var side_depth := 14.0 + depth * 18.0
		var side_color := ground.darkened(0.12)
		if kind == "drop":
			side_color = Color("6d2430")
		elif kind == "bounce":
			side_color = Color("2f5f34")
		elif kind == "swing":
			side_color = accent.darkened(0.22)
		elif kind == "narrow":
			side_color = Color("8c6425")
		draw_colored_polygon(
			PackedVector2Array([
				rect.position + Vector2(0.0, rect.size.y),
				rect.end,
				rect.end + Vector2(side_depth, side_depth),
				rect.position + Vector2(side_depth, rect.size.y + side_depth),
			]),
			Color(side_color.r, side_color.g, side_color.b, 0.68)
		)
		draw_line(vanishing, rect.position + Vector2(rect.size.x * 0.5, 0.0), Color(trim.r, trim.g, trim.b, 0.035 + depth * 0.045), 1.5)
		PremiumCanvas.draw_radial_glow(self, rect.get_center() + Vector2(side_depth * 0.4, side_depth), maxf(rect.size.x, 90.0) * 0.46, Color(accent.r, accent.g, accent.b, 0.06), 4)


func _draw_course_foreground_depth_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color, ground: Color) -> void:
	var stage_seed: int = absi((str(stage.get("zone_id", stage.get("theme_id", "rooftop"))) + str(stage.get("stage_id", 1))).hash())
	var travel := player_pos.x * 0.006 if mode == "play" else ambient_phase * 0.18
	for side_value in [-1, 1]:
		var side := int(side_value)
		var edge_x := 26.0 if side < 0 else 1254.0
		for truss in range(4):
			var phase := fposmod(float(truss) * 0.27 + travel + float(stage_seed % 13) * 0.017, 1.0)
			var depth := pow(phase, 1.34)
			var x := edge_x + float(side) * -depth * 118.0
			var y := lerpf(292.0, 652.0, depth)
			var scale := 0.46 + depth * 1.18
			var truss_color := accent if (truss + side) % 2 == 0 else trim
			draw_rect(Rect2(x - 8.0 * scale, y - 168.0 * scale, 16.0 * scale, 176.0 * scale), Color(ground.lightened(0.24), 0.54))
			draw_line(Vector2(x - 8.0 * scale, y - 148.0 * scale), Vector2(x + 8.0 * scale, y - 108.0 * scale), Color(truss_color.r, truss_color.g, truss_color.b, 0.16 + depth * 0.14), 3.0 * scale)
			draw_line(Vector2(x + 8.0 * scale, y - 108.0 * scale), Vector2(x - 8.0 * scale, y - 68.0 * scale), Color(horizon.r, horizon.g, horizon.b, 0.12 + depth * 0.12), 3.0 * scale)
			var lamp_center := Vector2(x - float(side) * 18.0 * scale, y - 154.0 * scale)
			draw_circle(lamp_center, 9.0 * scale, Color(truss_color.r, truss_color.g, truss_color.b, 0.22 + depth * 0.18))
			PremiumCanvas.draw_radial_glow(self, lamp_center, 24.0 * scale, Color(truss_color.r, truss_color.g, truss_color.b, 0.08 + depth * 0.06), 4)
			if depth > 0.58:
				var pad_rect := Rect2(x - 24.0 * scale, y - 28.0 * scale, 48.0 * scale, 34.0 * scale)
				draw_rect(pad_rect, Color(horizon.r, horizon.g, horizon.b, 0.16 + depth * 0.14))
				draw_rect(pad_rect, Color("10141f", 0.42), false, 3.0 * scale)
	for cable in range(3):
		var cable_y := 346.0 + float(cable) * 82.0
		var sag := 24.0 + float(cable) * 10.0
		var cable_points := PackedVector2Array()
		for point_index in range(17):
			var t := float(point_index) / 16.0
			cable_points.append(Vector2(0.0, cable_y).lerp(Vector2(1280.0, cable_y - 18.0), t) + Vector2(0.0, sin(t * PI) * sag))
		draw_polyline(cable_points, Color(trim.r, trim.g, trim.b, 0.045 + float(cable) * 0.012), 2.0)


func _draw_zone_weather_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color, ground: Color) -> void:
	if stage.is_empty():
		return
	var zone := str(stage.get("zone_id", stage.get("theme_id", "rooftop")))
	var wind := player_velocity.x * 0.018 if mode == "play" else 8.0
	for particle in range(34):
		var seed := float((particle * 83 + int(stage.get("stage_id", 1)) * 31) % 1280)
		var x := fposmod(seed + ambient_phase * (16.0 + float(particle % 4) * 6.0) + wind, 1280.0)
		var y := 110.0 + fposmod(seed * 0.73 + ambient_phase * (22.0 + float(particle % 5) * 8.0), 470.0)
		if "storm" in zone or "metro" in zone:
			draw_line(Vector2(x, y), Vector2(x - 18.0 - wind * 0.12, y + 32.0), Color(accent.r, accent.g, accent.b, 0.10), 2.0)
		elif "factory" in zone or "sketch" in zone:
			draw_circle(Vector2(x, y), 3.0 + float(particle % 3), Color(ground.lightened(0.34), 0.10))
			draw_line(Vector2(x, y), Vector2(x + sin(ambient_phase + particle) * 10.0, y - 16.0), Color(trim.r, trim.g, trim.b, 0.06), 2.0)
		elif "final" in zone or "skyline" in zone:
			draw_circle(Vector2(x, y), 4.0 + float(particle % 2) * 2.0, Color((horizon if particle % 2 == 0 else trim), 0.12))
		else:
			draw_line(Vector2(x, y), Vector2(x + 14.0 + wind * 0.08, y + 4.0), Color(horizon.r, horizon.g, horizon.b, 0.07), 2.0)


func _draw_safety_crew_population(stage: Dictionary, accent: Color, trim: Color, horizon: Color, ground: Color) -> void:
	if stage.is_empty():
		return
	var danger := clampi(int(stage.get("danger_level", 1)), 1, 6)
	var crew_count := clampi(3 + int(ceil(float(danger) / 2.0)), 3, 7)
	for crew in range(crew_count):
		var side := -1 if crew % 2 == 0 else 1
		var depth := float(crew + 1) / float(crew_count + 1)
		var base := Vector2(42.0 + depth * 110.0 if side < 0 else 1238.0 - depth * 110.0, 530.0 + depth * 72.0)
		var scale := 0.56 + depth * 0.54
		var vest := horizon if crew % 3 == 0 else accent
		draw_circle(base + Vector2(0.0, -48.0 * scale), 10.0 * scale, Color(trim.r, trim.g, trim.b, 0.32))
		draw_rect(Rect2(base.x - 11.0 * scale, base.y - 38.0 * scale, 22.0 * scale, 38.0 * scale), Color(vest.r, vest.g, vest.b, 0.26))
		draw_line(base + Vector2(-7.0 * scale, 0.0), base + Vector2(-15.0 * scale, 28.0 * scale), Color(ground.lightened(0.26), 0.40), 4.0 * scale)
		draw_line(base + Vector2(7.0 * scale, 0.0), base + Vector2(15.0 * scale, 28.0 * scale), Color(ground.lightened(0.26), 0.40), 4.0 * scale)
		var signal_dir := -1.0 if side < 0 else 1.0
		draw_line(base + Vector2(signal_dir * 8.0 * scale, -28.0 * scale), base + Vector2(signal_dir * 34.0 * scale, -54.0 * scale + sin(ambient_phase * 3.0 + crew) * 7.0), Color(trim.r, trim.g, trim.b, 0.28), 4.0 * scale)
		if bool(stage.get("checkpoint", false)) or danger >= 4:
			draw_rect(Rect2(base.x - 24.0 * scale, base.y + 20.0 * scale, 48.0 * scale, 14.0 * scale), Color((accent if crew % 2 == 0 else horizon), 0.18))


func _draw_moving_foreground_rig(stage: Dictionary, accent: Color, trim: Color, horizon: Color, ground: Color) -> void:
	if stage.is_empty():
		return
	var focus_x := player_pos.x if mode == "play" else 640.0
	var tracking := clampf(focus_x / 1280.0, 0.0, 1.0)
	for rig in range(2):
		var side := -1 if rig == 0 else 1
		var mast_x := 26.0 if side < 0 else 1254.0
		var pivot := Vector2(mast_x, 184.0 + float(rig) * 92.0)
		var arm_length := 220.0 + tracking * 90.0 if side < 0 else 310.0 - tracking * 90.0
		var tip := pivot + Vector2(float(-side) * arm_length, 76.0 + sin(ambient_phase * 0.8 + rig) * 18.0)
		draw_line(Vector2(mast_x, 590.0), pivot, Color(ground.lightened(0.24), 0.54), 13.0)
		draw_line(pivot, tip, Color((accent if rig == 0 else trim), 0.22), 10.0)
		draw_line(pivot + Vector2(0.0, 16.0), tip, Color(horizon.r, horizon.g, horizon.b, 0.14), 3.0)
		draw_circle(pivot, 18.0, Color(trim.r, trim.g, trim.b, 0.24))
		var camera_rect := Rect2(tip - Vector2(22.0, 15.0), Vector2(44.0, 30.0))
		draw_rect(camera_rect, Color(ground.darkened(0.12), 0.72))
		draw_rect(camera_rect, Color(accent.r, accent.g, accent.b, 0.26), false, 3.0)
		draw_circle(tip + Vector2(float(-side) * 20.0, 0.0), 8.0, Color(horizon.r, horizon.g, horizon.b, 0.34))
		PremiumCanvas.draw_radial_glow(self, tip, 38.0, Color((accent if rig == 0 else trim), 0.07), 4)


func _draw_player_contact_grab_layer(accent: Color, trim: Color, horizon: Color) -> void:
	if mode != "play":
		return
	var nearest_rect := Rect2()
	var nearest_kind := ""
	var nearest_distance := 9999.0
	for platform in platforms:
		if not bool(platform.get("active", true)):
			continue
		var kind := str(platform.get("kind", "platform"))
		if kind not in ["swing", "narrow", "drop"]:
			continue
		var rect := _platform_rect(platform)
		var distance := player_pos.distance_to(rect.get_center())
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_rect = rect
			nearest_kind = kind
	if nearest_kind.is_empty() or nearest_distance > 132.0:
		return
	var contact_strength := clampf(1.0 - nearest_distance / 132.0, 0.0, 1.0)
	var target := nearest_rect.get_center()
	if nearest_kind == "swing":
		target.y = nearest_rect.position.y + 4.0
	elif nearest_kind == "narrow":
		target.x = clampf(player_pos.x, nearest_rect.position.x, nearest_rect.end.x)
		target.y = nearest_rect.position.y
	else:
		target = nearest_rect.position + Vector2(8.0, nearest_rect.size.y * 0.5)
	var shoulder := player_pos + Vector2(0.0, -48.0)
	var hand_side := -1.0 if target.x < player_pos.x else 1.0
	var elbow := shoulder + Vector2(hand_side * 28.0, -8.0 - contact_strength * 10.0)
	var hand := elbow.lerp(target, 0.72)
	draw_line(shoulder, elbow, Color(trim.r, trim.g, trim.b, 0.34 * contact_strength), 8.0)
	draw_line(elbow, hand, Color(accent.r, accent.g, accent.b, 0.42 * contact_strength), 7.0)
	draw_circle(hand, 8.0 + contact_strength * 3.0, Color(horizon.r, horizon.g, horizon.b, 0.42 * contact_strength))
	draw_line(hand, target, Color(horizon.r, horizon.g, horizon.b, 0.28 * contact_strength), 3.0)
	for spark in range(4):
		var angle := -PI * 0.72 + float(spark) * PI * 0.48
		draw_line(target, target + Vector2(cos(angle), sin(angle)) * (12.0 + float(spark) * 4.0), Color((accent if spark % 2 == 0 else trim), 0.24 * contact_strength), 2.0)
	if nearest_kind == "swing":
		draw_arc(target, 24.0 + contact_strength * 12.0, -PI * 0.12, PI * 1.12, 20, Color(accent.r, accent.g, accent.b, 0.24 * contact_strength), 3.0)


func _draw_bounce_surface_compression_layer(accent: Color, trim: Color, horizon: Color) -> void:
	if landing_feedback_timer <= 0.0 or landing_feedback_kind != "bounce":
		return
	var t := clampf(landing_feedback_timer / 0.42, 0.0, 1.0)
	var compression := sin(t * PI) * 18.0
	var center := landing_feedback_pos
	var pad_rect := Rect2(center.x - 52.0 - compression * 0.4, center.y - 7.0 + compression * 0.42, 104.0 + compression * 0.8, 15.0 - compression * 0.22)
	draw_rect(Rect2(pad_rect.position + Vector2(0.0, 8.0), Vector2(pad_rect.size.x, 18.0)), Color("10141f", 0.34 * t))
	draw_rect(pad_rect, Color("b8ff65", 0.48 * t))
	draw_rect(pad_rect, Color(trim.r, trim.g, trim.b, 0.42 * t), false, 3.0)
	for spring in range(5):
		var spring_x := pad_rect.position.x + 14.0 + float(spring) * (pad_rect.size.x - 28.0) / 4.0
		var spring_bottom := center.y + 30.0
		draw_polyline(PackedVector2Array([Vector2(spring_x - 5.0, pad_rect.end.y), Vector2(spring_x + 5.0, lerpf(pad_rect.end.y, spring_bottom, 0.35)), Vector2(spring_x - 5.0, lerpf(pad_rect.end.y, spring_bottom, 0.68)), Vector2(spring_x + 5.0, spring_bottom)]), Color(accent.r, accent.g, accent.b, 0.34 * t), 2.5)
	for ring in range(3):
		draw_arc(center + Vector2(0.0, 4.0), 36.0 + float(ring) * 20.0 + (1.0 - t) * 24.0, -PI * 0.92, -PI * 0.08, 22, Color(horizon.r, horizon.g, horizon.b, (0.30 - float(ring) * 0.06) * t), 3.0)
	draw_line(player_pos + Vector2(-12.0, -10.0), center + Vector2(-24.0, compression * 0.32), Color(trim.r, trim.g, trim.b, 0.20 * t), 4.0)
	draw_line(player_pos + Vector2(12.0, -10.0), center + Vector2(24.0, compression * 0.32), Color(accent.r, accent.g, accent.b, 0.20 * t), 4.0)


func _draw_wall_scrape_followthrough(accent: Color, trim: Color, horizon: Color) -> void:
	if mode != "play" or absf(player_velocity.y) < 18.0:
		return
	var best_contact := Vector2.ZERO
	var best_distance := 9999.0
	for platform in platforms:
		if not bool(platform.get("active", true)):
			continue
		var rect := _platform_rect(platform)
		if player_pos.y < rect.position.y - 118.0 or player_pos.y > rect.end.y + 24.0:
			continue
		for edge_x in [rect.position.x, rect.end.x]:
			var distance := absf(player_pos.x - float(edge_x))
			if distance < best_distance:
				best_distance = distance
				best_contact = Vector2(float(edge_x), clampf(player_pos.y - 30.0, rect.position.y - 90.0, rect.end.y))
	if best_distance > 44.0:
		return
	var strength := clampf(1.0 - best_distance / 44.0, 0.0, 1.0)
	var side := -1.0 if best_contact.x < player_pos.x else 1.0
	draw_line(player_pos + Vector2(side * 12.0, -36.0), best_contact, Color(trim.r, trim.g, trim.b, 0.34 * strength), 6.0)
	draw_circle(best_contact, 7.0 + strength * 4.0, Color(horizon.r, horizon.g, horizon.b, 0.30 * strength))
	for spark in range(7):
		var angle := -PI * 0.42 + float(spark) * PI * 0.14
		var length := 12.0 + float(spark % 3) * 8.0 + absf(player_velocity.y) * 0.018
		draw_line(best_contact, best_contact + Vector2(-side * cos(angle), sin(angle)) * length, Color((horizon if spark % 2 == 0 else accent), 0.26 * strength), 2.0)
	for scrape in range(3):
		var scrape_y := best_contact.y + 10.0 + float(scrape) * 14.0
		draw_line(Vector2(best_contact.x, scrape_y), Vector2(best_contact.x - side * (18.0 + float(scrape) * 6.0), scrape_y + 8.0), Color("ff6b57", 0.18 * strength), 2.0)


func _draw_foot_plant_followthrough(accent: Color, trim: Color, horizon: Color) -> void:
	if landing_feedback_timer <= 0.0 or landing_feedback_kind not in ["narrow", "platform"]:
		return
	var t := clampf(landing_feedback_timer / 0.42, 0.0, 1.0)
	var center := landing_feedback_pos
	var balance := sin(ambient_phase * 5.0) * (1.0 - t) * 9.0
	for foot in range(2):
		var side := -1.0 if foot == 0 else 1.0
		var delay := clampf(t - float(foot) * 0.12, 0.0, 1.0)
		var foot_center := center + Vector2(side * (18.0 + balance), -2.0 - (1.0 - delay) * 16.0)
		var sole_rect := Rect2(foot_center.x - 17.0, foot_center.y - 4.0, 34.0, 9.0)
		draw_rect(sole_rect, Color((trim if foot == 0 else accent), 0.42 * delay))
		draw_line(player_pos + Vector2(side * 10.0, -14.0), foot_center, Color(horizon.r, horizon.g, horizon.b, 0.28 * delay), 5.0)
		for tread in range(3):
			var tread_x := sole_rect.position.x + 7.0 + float(tread) * 10.0
			draw_line(Vector2(tread_x, sole_rect.end.y), Vector2(tread_x + side * 3.0, sole_rect.end.y + 5.0), Color("10141f", 0.36 * delay), 2.0)
		draw_arc(foot_center + Vector2(0.0, 5.0), 18.0 + (1.0 - delay) * 12.0, 0.0, PI, 18, Color(horizon.r, horizon.g, horizon.b, 0.18 * delay), 2.0)


func _draw_swing_brace_followthrough(accent: Color, trim: Color, horizon: Color) -> void:
	if mode != "play":
		return
	var swing_rect := Rect2()
	var nearest := 9999.0
	for platform in platforms:
		if not bool(platform.get("active", true)) or str(platform.get("kind", "platform")) != "swing":
			continue
		var rect := _platform_rect(platform)
		var distance := player_pos.distance_to(rect.get_center())
		if distance < nearest:
			nearest = distance
			swing_rect = rect
	if nearest > 142.0:
		return
	var strength := clampf(1.0 - nearest / 142.0, 0.0, 1.0)
	var anchor := swing_rect.get_center() + Vector2(0.0, -74.0)
	var shoulder := player_pos + Vector2(0.0, -48.0)
	for arm in range(2):
		var side := -1.0 if arm == 0 else 1.0
		var hand := swing_rect.get_center() + Vector2(side * minf(28.0, swing_rect.size.x * 0.28), -4.0)
		var elbow := shoulder + Vector2(side * 28.0, -14.0 - strength * 12.0)
		draw_line(shoulder + Vector2(side * 7.0, 0.0), elbow, Color((trim if arm == 0 else accent), 0.30 * strength), 7.0)
		draw_line(elbow, hand, Color(horizon.r, horizon.g, horizon.b, 0.38 * strength), 6.0)
		draw_circle(hand, 8.0, Color((accent if arm == 0 else trim), 0.40 * strength))
	draw_line(anchor, swing_rect.get_center(), Color(trim.r, trim.g, trim.b, 0.22 * strength), 4.0)
	draw_arc(anchor, 26.0 + strength * 18.0, PI * 0.08, PI * 0.92, 22, Color(accent.r, accent.g, accent.b, 0.20 * strength), 3.0)
	for tension in range(4):
		var ratio := float(tension + 1) / 5.0
		var point := anchor.lerp(swing_rect.get_center(), ratio)
		draw_circle(point, 3.0 + strength * 2.0, Color(horizon.r, horizon.g, horizon.b, 0.20 * strength))


func _draw_stunt_venue_diorama_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color, ground: Color) -> void:
	if stage.is_empty():
		return
	var profile := _stunt_venue_diorama_profile(stage)
	var family := str(profile.get("family", "rooftop_chase_block"))
	var landmark_count := clampi(int(profile.get("landmark_count", 4)), 4, 12)
	var truss_count := clampi(int(profile.get("truss_count", 3)), 3, 12)
	var sign_count := clampi(int(profile.get("sign_count", 4)), 4, 11)
	var rail_count := clampi(int(profile.get("rail_count", 5)), 5, 14)
	var crowd_deck_count := clampi(int(profile.get("crowd_deck_count", 2)), 2, 7)
	var danger := clampi(int(profile.get("danger", 1)), 1, 6)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _stunt_venue_diorama_color(family, accent, trim, horizon)
	var phase := ambient_phase * (0.62 + float(intensity) * 0.07)
	var focus_x := player_pos.x if mode == "play" else 160.0 + float(int(profile.get("stage_position", 1))) * 42.0
	var focus_ratio := clampf((focus_x - 80.0) / 1120.0, 0.0, 1.0)
	var vanishing := Vector2(640.0, 250.0)
	PremiumCanvas.draw_radial_glow(self, Vector2(640.0, 410.0), 500.0, Color(primary.r, primary.g, primary.b, 0.035 + float(intensity) * 0.005), 5)
	for band in range(4):
		var t := float(band) / 3.0
		var y := lerpf(282.0, 552.0, pow(t, 1.28))
		var width := lerpf(220.0, 1180.0, t)
		draw_line(Vector2(640.0 - width * 0.5, y), Vector2(640.0 + width * 0.5, y + 6.0), Color(primary.r, primary.g, primary.b, 0.035 + t * 0.045), 2.0 + t * 2.0)
		draw_line(vanishing, Vector2(640.0 - width * 0.5, y), Color(trim.r, trim.g, trim.b, 0.026 + t * 0.024), 1.2)
		draw_line(vanishing, Vector2(640.0 + width * 0.5, y + 6.0), Color(trim.r, trim.g, trim.b, 0.026 + t * 0.024), 1.2)

	for truss in range(truss_count):
		var ratio := float(truss + 1) / float(truss_count + 1)
		var x := lerpf(74.0, 1206.0, fposmod(ratio + focus_ratio * 0.06, 1.0))
		var top_y := 206.0 + sin(phase + float(truss) * 0.71) * 18.0 + float(truss % 3) * 18.0
		var bottom_y := 570.0 - float(truss % 2) * 18.0
		var alpha := 0.070 + float(danger) * 0.010
		draw_line(Vector2(x, top_y), Vector2(x, bottom_y), Color(primary.r, primary.g, primary.b, alpha), 3.0)
		draw_line(Vector2(x + 18.0, top_y + 14.0), Vector2(x - 18.0, bottom_y), Color(trim.r, trim.g, trim.b, alpha * 0.58), 1.5)
		draw_line(Vector2(x - 20.0, top_y + 30.0), Vector2(x + 22.0, top_y + 98.0), Color(primary.r, primary.g, primary.b, alpha * 0.45), 1.2)
		if family == "factory_air_rig":
			var duct_rect := Rect2(x - 44.0, top_y + 56.0, 88.0, 18.0)
			draw_rect(duct_rect, Color("ff8f57", alpha * 0.70))
			draw_rect(duct_rect, Color(trim.r, trim.g, trim.b, alpha), false, 1.5)
			for fan in range(3):
				var fan_center := duct_rect.position + Vector2(18.0 + float(fan) * 26.0, 9.0)
				draw_arc(fan_center, 7.0, phase + float(fan), phase + float(fan) + TAU * 0.78, 12, Color("f5f7fc", alpha * 0.72), 1.2)
		elif family == "metro_signal_tunnel":
			var signal_color := Color("b8ff65") if truss % 3 != 0 else Color("ff6b57")
			draw_circle(Vector2(x, top_y + 72.0), 5.5, Color(signal_color.r, signal_color.g, signal_color.b, alpha * 1.4))
			draw_line(Vector2(x - 20.0, top_y + 90.0), Vector2(x + 20.0, top_y + 90.0), Color(signal_color.r, signal_color.g, signal_color.b, alpha), 1.8)
		elif family == "finale_skyline_stage":
			draw_line(Vector2(x, top_y), Vector2(x + sin(phase + truss) * 82.0, 338.0), Color("ffc857", alpha * 0.62), 2.0)
			PremiumCanvas.draw_star_sparkle(self, Vector2(x, top_y - 8.0), 8.0 + float(intensity), Color("ffc857", alpha * 1.3), phase + truss, 5)

	for landmark in range(landmark_count):
		var ratio := float(landmark) / maxf(float(landmark_count - 1), 1.0)
		var wobble := sin(phase + float(landmark) * 0.83) * 8.0
		var x := lerpf(66.0, 1214.0, ratio) + wobble
		var depth := 0.48 + ratio * 0.38
		var width := 78.0 + float((seed + landmark * 17) % 74)
		var height := 78.0 + float((seed + landmark * 23) % 104) + float(intensity) * 8.0
		var base_y := 548.0 - float(landmark % 3) * 16.0
		var rect := Rect2(x - width * 0.5, base_y - height, width, height)
		draw_rect(Rect2(rect.position + Vector2(8.0, 10.0), rect.size), Color(0.0, 0.0, 0.0, 0.085))
		match family:
			"billboard_canyon":
				PremiumCanvas.draw_holo_billboard(self, rect, Color("10141f", 0.28 + depth * 0.05), primary, trim, phase + landmark, 3)
				draw_line(rect.position + Vector2(12.0, rect.size.y * 0.38), rect.position + Vector2(rect.size.x - 12.0, rect.size.y * 0.38), Color(primary.r, primary.g, primary.b, 0.12 + depth * 0.07), 2.4)
				if bool(profile.get("fakeout", false)) or landmark % 4 == 0:
					draw_line(rect.position + Vector2(12.0, rect.size.y - 14.0), rect.end - Vector2(12.0, rect.size.y - 14.0), Color("ff6b57", 0.14 + depth * 0.07), 2.2)
					draw_line(rect.position + Vector2(12.0, rect.size.y - 10.0), rect.end - Vector2(12.0, 10.0), Color("ff6b57", 0.11), 1.8)
			"factory_air_rig":
				draw_rect(rect, Color("3a2a28", 0.24 + depth * 0.05))
				draw_rect(rect, Color(primary.r, primary.g, primary.b, 0.14), false, 2.0)
				for pipe in range(4):
					var pipe_y := rect.position.y + 18.0 + float(pipe) * rect.size.y / 5.0
					draw_line(Vector2(rect.position.x + 8.0, pipe_y), Vector2(rect.end.x - 8.0, pipe_y + sin(phase + pipe) * 4.0), Color("ff8f57", 0.12 + depth * 0.04), 3.0)
				draw_arc(rect.get_center(), minf(rect.size.x, rect.size.y) * 0.22, phase, phase + TAU * 0.82, 24, Color(trim.r, trim.g, trim.b, 0.14), 2.0)
			"sketch_mural_towers":
				draw_rect(rect, Color("f5f7fc", 0.075 + depth * 0.035))
				draw_rect(rect, Color(primary.r, primary.g, primary.b, 0.18), false, 2.0)
				for stroke in range(5):
					var y := rect.position.y + 16.0 + float(stroke) * rect.size.y / 6.0
					draw_line(Vector2(rect.position.x + 10.0, y), Vector2(rect.end.x - 14.0, y + sin(phase + stroke + landmark) * 9.0), Color("10141f", 0.08 + depth * 0.035), 1.5)
				PremiumCanvas.draw_halftone_field(self, rect.grow(-6.0), Color(primary.r, primary.g, primary.b, 0.050), phase + landmark, 5, 2, 2.0)
			"metro_signal_tunnel":
				draw_rect(rect, Color("132232", 0.24 + depth * 0.06))
				draw_rect(rect, Color(primary.r, primary.g, primary.b, 0.14), false, 2.0)
				for window in range(4):
					var win_rect := Rect2(rect.position.x + 10.0 + float(window) * maxf((rect.size.x - 28.0) / 4.0, 10.0), rect.position.y + 18.0, 14.0, 14.0)
					draw_rect(win_rect, Color("57e3ff", 0.10 + depth * 0.08))
				draw_line(rect.position + Vector2(0.0, rect.size.y * 0.78), rect.end - Vector2(0.0, rect.size.y * 0.22), Color(trim.r, trim.g, trim.b, 0.12), 2.4)
			"finale_skyline_stage":
				draw_rect(rect, Color("171025", 0.28 + depth * 0.05))
				draw_rect(rect, Color("ffc857", 0.18), false, 2.0)
				draw_line(rect.position + Vector2(rect.size.x * 0.5, 0.0), rect.position + Vector2(rect.size.x * 0.5 + sin(phase + landmark) * 72.0, -68.0), Color("ffc857", 0.12), 2.6)
				for medal in range(2):
					PremiumCanvas.draw_premium_coin(self, rect.position + Vector2(20.0 + float(medal) * 34.0, 24.0), 6.0, Color("ffc857", 0.40), Color(1.0, 1.0, 1.0, 0.25), phase + landmark + medal)
			_:
				draw_rect(rect, Color("162233", 0.24 + depth * 0.05))
				draw_rect(rect, Color(primary.r, primary.g, primary.b, 0.14), false, 2.0)
				var ramp_start := rect.position + Vector2(8.0, rect.size.y - 20.0)
				var ramp_end := rect.end - Vector2(8.0, rect.size.y * 0.38)
				draw_line(ramp_start, ramp_end, Color(trim.r, trim.g, trim.b, 0.12 + depth * 0.05), 3.0)
				draw_line(rect.position + Vector2(rect.size.x * 0.5, 0.0), rect.position + Vector2(rect.size.x * 0.5 + 30.0, -34.0), Color(primary.r, primary.g, primary.b, 0.10), 2.0)
		if production_atlas != null and landmark % 2 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_positive_index(seed + landmark * 19, 140),
				Rect2(rect.position.x + rect.size.x * 0.5 - 17.0, rect.position.y + 12.0, 34.0, 34.0),
				Color(1.0, 1.0, 1.0, 0.09 + depth * 0.07)
			)

	for rail in range(rail_count):
		var ratio := float(rail) / maxf(float(rail_count - 1), 1.0)
		var x := lerpf(94.0, 1186.0, ratio)
		var y := 312.0 + float(rail % 4) * 48.0 + sin(phase + float(rail) * 0.57) * 8.0
		var rail_color := primary if rail % 2 == 0 else horizon
		draw_line(Vector2(x - 42.0, y), Vector2(x + 42.0, y + sin(phase + rail) * 12.0), Color(rail_color.r, rail_color.g, rail_color.b, 0.045 + float(danger) * 0.007), 2.0)
		if family == "metro_signal_tunnel" and rail % 3 == 0:
			draw_circle(Vector2(x, y - 12.0), 4.5, Color("b8ff65", 0.16))
		elif family == "factory_air_rig" and rail % 3 == 1:
			draw_arc(Vector2(x, y - 12.0), 13.0, phase, phase + TAU * 0.7, 16, Color("ff8f57", 0.12), 1.5)

	for sign in range(sign_count):
		var ratio := float(sign + 1) / float(sign_count + 1)
		var sign_rect := Rect2(lerpf(92.0, 1060.0, ratio), 214.0 + float(sign % 3) * 38.0 + sin(phase + sign) * 6.0, 82.0 + float((seed + sign) % 42), 24.0 + float(sign % 2) * 10.0)
		var sign_color := primary
		if bool(profile.get("fakeout", false)) and sign % 3 == 0:
			sign_color = Color("ff6b57")
		elif bool(profile.get("medal_focus", false)) and sign % 4 == 0:
			sign_color = Color("ffc857")
		PremiumCanvas.draw_holo_billboard(self, sign_rect, Color("10141f", 0.22), sign_color, trim, phase + sign, 2)
		draw_line(sign_rect.position + Vector2(8.0, sign_rect.size.y * 0.5), sign_rect.end - Vector2(10.0, sign_rect.size.y * 0.5), Color(sign_color.r, sign_color.g, sign_color.b, 0.13), 1.8)

	for deck in range(crowd_deck_count):
		var deck_ratio := float(deck) / maxf(float(crowd_deck_count - 1), 1.0)
		var deck_rect := Rect2(104.0 + deck_ratio * 938.0, 462.0 + float(deck % 2) * 28.0, 140.0, 34.0)
		draw_rect(deck_rect, Color(ground.r, ground.g, ground.b, 0.35))
		draw_rect(deck_rect, Color(primary.r, primary.g, primary.b, 0.08), false, 1.8)
		for pip in range(8):
			var pip_x := deck_rect.position.x + 14.0 + float(pip) * 16.0
			var pip_y := deck_rect.position.y + 13.0 + sin(phase * 2.0 + float(pip) + deck) * 3.0
			draw_circle(Vector2(pip_x, pip_y), 2.4, Color(trim.r, trim.g, trim.b, 0.11 + deck_ratio * 0.05))

	if bool(profile.get("checkpoint", false)):
		var checkpoint_x := clampf(checkpoint_marker_x if checkpoint_marker_x > 0.0 else 640.0, 160.0, 1120.0)
		draw_line(Vector2(checkpoint_x, 246.0), Vector2(checkpoint_x, 574.0), Color("57e3ff", 0.080 + float(intensity) * 0.010), 3.0)
		for ring in range(3):
			draw_arc(Vector2(checkpoint_x, 392.0), 42.0 + float(ring) * 22.0 + sin(phase + ring) * 3.0, -PI * 0.25, PI * 1.12, 28, Color("57e3ff", 0.10 - float(ring) * 0.020), 2.0)
	if bool(profile.get("fakeout", false)):
		var fake_x := clampf(fake_finish_x if fake_finish_x > 0.0 else 910.0, 220.0, 1120.0)
		PremiumCanvas.draw_comic_burst(self, Vector2(fake_x, 326.0), 24.0, 70.0, Color("ff6b57", 0.095), 12, -phase)
		draw_line(Vector2(fake_x - 58.0, 282.0), Vector2(fake_x + 66.0, 382.0), Color("ff6b57", 0.13), 3.0)
		draw_line(Vector2(fake_x + 58.0, 284.0), Vector2(fake_x - 56.0, 382.0), Color(trim.r, trim.g, trim.b, 0.10), 2.2)
	_draw_stunt_venue_audio_signature(stage, profile, primary, trim, horizon, phase)


func _draw_stunt_venue_audio_signature(stage: Dictionary, profile: Dictionary, primary: Color, trim: Color, horizon: Color, phase: float) -> void:
	var cue := str(stage.get("stage_start_stinger", ""))
	var pattern := str(stage.get("audio_pattern_id", ""))
	var is_venue_cue := cue == "parkour_venue" or pattern == "venue_camera_tick"
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var signal_count := 4 + intensity + (2 if is_venue_cue else 0)
	var focus := Vector2(640.0, 348.0)
	if bool(profile.get("checkpoint", false)):
		focus.x = clampf(checkpoint_marker_x if checkpoint_marker_x > 0.0 else 640.0, 160.0, 1120.0)
	elif bool(profile.get("fakeout", false)):
		focus.x = clampf(fake_finish_x if fake_finish_x > 0.0 else 910.0, 220.0, 1120.0)
	var alpha := 0.030 + float(intensity) * 0.006 + (0.045 if is_venue_cue else 0.0)
	for ring in range(signal_count):
		var radius := 36.0 + float(ring) * 18.0 + sin(phase * 1.2 + float(ring)) * 4.0
		var color := trim if ring % 2 == 0 else horizon
		draw_arc(focus, radius, -PI * 0.92, PI * 0.92, 24, Color(color.r, color.g, color.b, alpha * (1.0 - float(ring) / maxf(float(signal_count + 2), 1.0))), 1.5)
	for tower in range(5):
		var x := lerpf(180.0, 1100.0, float(tower) / 4.0)
		var y := 228.0 + sin(phase + float(tower)) * 14.0
		var height := 34.0 + float((int(profile.get("atlas_seed", 0)) + tower * 17) % 48)
		draw_line(Vector2(x, y), Vector2(x, y + height), Color(primary.r, primary.g, primary.b, 0.060 + alpha), 2.0)
		draw_circle(Vector2(x, y), 5.0, Color(trim.r, trim.g, trim.b, 0.12 + alpha))
		for tick in range(3):
			draw_arc(Vector2(x, y), 12.0 + float(tick) * 8.0, -PI * 0.28, PI * 0.28, 12, Color(primary.r, primary.g, primary.b, 0.075 + alpha * 0.35), 1.1)


func _draw_stunt_objective_beacon_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var route_start := 116.0
	var route_end := clampf(finish_x if finish_x > 260.0 else 1034.0, 720.0, 1184.0)
	var progress_ratio := 0.0
	if route_end > route_start:
		progress_ratio = clampf((player_pos.x - route_start) / (route_end - route_start), 0.0, 1.0)
	if mode != "play":
		progress_ratio = clampf(float(_positive_index(int(stage.get("stage_id", current_stage_id)) - 1, ZONE_STAGE_COUNT)) / float(ZONE_STAGE_COUNT), 0.08, 0.86)
	var medal_targets: Array = stage.get("medal_targets", [18, 24, 30])
	var current_medal := _calculate_medal(elapsed_time, medal_targets)
	var danger := _route_danger_level(stage)
	var primary := horizon if current_medal >= 2 else accent
	if bool(stage.get("checkpoint", false)) and not checkpoint_active:
		primary = Color("57e3ff")
	elif int(stage.get("fake_finish_index", 0)) > 0 and not fake_finish_triggered:
		primary = Color("ff5fd2")
	var focus_x := lerpf(route_start, route_end, progress_ratio)
	var ribbon_y := 500.0 - float(danger) * 8.0
	PremiumCanvas.draw_radial_glow(self, Vector2(focus_x, ribbon_y - 36.0), 230.0 + float(danger) * 18.0, Color(primary.r, primary.g, primary.b, 0.060 + progress_ratio * 0.050), 5)
	for rail in range(4):
		var rail_y := ribbon_y + float(rail) * 18.0
		draw_line(Vector2(route_start, rail_y), Vector2(route_end, rail_y - 36.0), Color(primary.r, primary.g, primary.b, 0.034 + float(rail) * 0.010 + progress_ratio * 0.020), 2.0)
	for chevron in range(clampi(7 + danger, 7, 14)):
		var ratio := fposmod(float(chevron) / float(clampi(7 + danger, 7, 14)) + ambient_phase * 0.035 + progress_ratio * 0.20, 1.0)
		var x := lerpf(route_start + 28.0, route_end - 24.0, ratio)
		var y := lerpf(ribbon_y + 74.0, ribbon_y - 30.0, ratio)
		var width := 18.0 + ratio * 14.0
		var color := primary if chevron % 2 == 0 else trim
		draw_line(Vector2(x - width, y + 10.0), Vector2(x, y), Color(color.r, color.g, color.b, 0.12 + progress_ratio * 0.06), 3.0)
		draw_line(Vector2(x, y), Vector2(x + width, y + 10.0), Color(color.r, color.g, color.b, 0.12 + progress_ratio * 0.06), 3.0)
	_draw_stunt_objective_momentum_lane(route_start, route_end, progress_ratio, primary, trim, horizon, danger, current_medal)
	_draw_stunt_landing_forecast_guides(route_start, route_end, progress_ratio, primary, trim, horizon, danger)
	var slowest_target := 1.0
	for target in medal_targets:
		slowest_target = maxf(slowest_target, float(target))
	for medal in range(mini(medal_targets.size(), 3)):
		var target_time := float(medal_targets[medal])
		var target_ratio := clampf(1.0 - target_time / maxf(slowest_target * 1.16, 1.0), 0.10, 0.82)
		var x := lerpf(route_start + 42.0, route_end - 72.0, target_ratio)
		var y := 376.0 + float(medal) * 24.0
		var earned := current_medal >= medal + 1
		var medal_color := Color("ffc857") if medal == 2 else (trim if medal == 1 else accent)
		draw_line(Vector2(x, y + 28.0), Vector2(x, 574.0), Color(medal_color.r, medal_color.g, medal_color.b, 0.060 + (0.060 if earned else 0.0)), 2.0)
		PremiumCanvas.draw_premium_coin(self, Vector2(x, y), 9.0 + float(medal) * 2.0 + (3.0 if earned else 0.0), Color(medal_color.r, medal_color.g, medal_color.b, 0.34 if earned else 0.16), Color(1.0, 1.0, 1.0, 0.28 if earned else 0.10), ambient_phase + medal)
	if checkpoint_marker_x > 0.0:
		var checkpoint_x := clampf(checkpoint_marker_x, route_start + 80.0, route_end - 70.0)
		var checkpoint_color := Color("b8ff65") if checkpoint_active else Color("57e3ff")
		for ring in range(4):
			draw_arc(Vector2(checkpoint_x, 432.0), 34.0 + float(ring) * 18.0 + sin(ambient_phase * 1.6 + float(ring)) * 3.0, -PI * 0.42, PI * 1.22, 24, Color(checkpoint_color.r, checkpoint_color.g, checkpoint_color.b, 0.110 - float(ring) * 0.014), 2.0)
		draw_line(Vector2(checkpoint_x, 360.0), Vector2(checkpoint_x, 588.0), Color(checkpoint_color.r, checkpoint_color.g, checkpoint_color.b, 0.12), 3.0)
	if fake_finish_x > 0.0:
		var fake_x := clampf(fake_finish_x, route_start + 160.0, route_end - 36.0)
		var fake_alpha := 0.050 if fake_finish_triggered else 0.150
		draw_line(Vector2(fake_x - 62.0, 356.0), Vector2(fake_x + 74.0, 532.0), Color("ff5fd2", fake_alpha), 4.0)
		draw_line(Vector2(fake_x + 66.0, 358.0), Vector2(fake_x - 56.0, 532.0), Color("ff6b57", fake_alpha * 0.82), 3.0)
		PremiumCanvas.draw_comic_burst(self, Vector2(fake_x + 10.0, 438.0), 18.0, 58.0, Color("ff5fd2", fake_alpha * 0.66), 12, -ambient_phase)
		for ring in range(4):
			var radius := 46.0 + float(ring) * 18.0 + sin(ambient_phase * 1.4 + float(ring)) * 4.0
			var alpha := 0.100 + progress_ratio * 0.080 - float(ring) * 0.016
			draw_arc(Vector2(route_end, 454.0), radius, -PI * 0.72, PI * 0.92, 28, Color(horizon.r, horizon.g, horizon.b, alpha), 2.0)


func _draw_stunt_objective_momentum_lane(route_start: float, route_end: float, progress_ratio: float, primary: Color, trim: Color, horizon: Color, danger: int, current_medal: int) -> void:
	var momentum := clampf(progress_ratio + float(current_medal) * 0.08, 0.0, 1.0)
	var phase := ambient_phase * (1.5 + float(danger) * 0.05) + momentum * TAU
	var runner_x := clampf(player_pos.x, route_start, route_end)
	var runner_screen := Vector2(runner_x, 612.0 - momentum * 42.0)
	var finish_focus := Vector2(route_end, 454.0)
	var focus_color := horizon if momentum >= 0.70 else primary
	for split in range(4):
		var ratio := float(split + 1) * 0.20
		var x := lerpf(route_start + 60.0, route_end - 84.0, ratio)
		var reached := momentum >= ratio
		var gate_color := trim if reached else primary
		var y_top := 420.0 - float(split % 2) * 22.0
		var y_bottom := 638.0 + float(split % 2) * 14.0
		draw_line(Vector2(x, y_top), Vector2(x, y_bottom), Color(gate_color.r, gate_color.g, gate_color.b, 0.060 + (0.080 if reached else 0.0)), 2.0 + (1.5 if reached else 0.0))
		draw_arc(Vector2(x, y_top + 18.0), 24.0 + float(split) * 4.0, -PI * 0.1, PI * 1.1, 20, Color(gate_color.r, gate_color.g, gate_color.b, 0.10 + momentum * 0.08), 1.8)
		if reached:
			PremiumCanvas.draw_star_sparkle(self, Vector2(x + 20.0, y_top + 8.0), 7.0, Color(trim.r, trim.g, trim.b, 0.22), phase + split, 5)
	for streak in range(clampi(5 + danger + current_medal, 5, 13)):
		var ratio := float(streak) / maxf(float(clampi(5 + danger + current_medal, 5, 13) - 1), 1.0)
		var start := runner_screen.lerp(finish_focus, ratio * 0.72)
		start.y += sin(phase + float(streak) * 0.7) * (8.0 + momentum * 10.0)
		var end := start.lerp(finish_focus, 0.22 + momentum * 0.18)
		var streak_color := focus_color if streak % 2 == 0 else trim
		draw_line(start, end, Color(streak_color.r, streak_color.g, streak_color.b, 0.070 + momentum * 0.060), 2.2 + momentum * 2.0)
	var focus_x := route_end
	var focus_y := 454.0
	if checkpoint_marker_x > 0.0 and not checkpoint_active:
		focus_x = clampf(checkpoint_marker_x, route_start + 70.0, route_end - 60.0)
		focus_y = 430.0
	elif fake_finish_x > 0.0 and not fake_finish_triggered:
		focus_x = clampf(fake_finish_x, route_start + 90.0, route_end - 42.0)
		focus_y = 438.0
	var focus := Vector2(focus_x, focus_y)
	PremiumCanvas.draw_radial_glow(self, focus, 82.0 + momentum * 34.0, Color(focus_color.r, focus_color.g, focus_color.b, 0.065 + momentum * 0.060), 4)
	for orbit in range(3):
		var radius := 32.0 + float(orbit) * 18.0 + sin(phase + orbit) * 4.0
		draw_arc(focus, radius, -PI * 0.45, PI * (0.55 + momentum), 24, Color(focus_color.r, focus_color.g, focus_color.b, 0.11 + momentum * 0.08 - float(orbit) * 0.018), 2.0)
	draw_line(Vector2(route_start + 44.0, 692.0), Vector2(route_end - 54.0, 692.0), Color(primary.r, primary.g, primary.b, 0.055), 5.0)
	draw_line(Vector2(route_start + 44.0, 692.0), Vector2(route_start + 44.0 + (route_end - route_start - 98.0) * momentum, 692.0), Color(trim.r, trim.g, trim.b, 0.16 + momentum * 0.14), 6.0)


func _draw_stunt_landing_forecast_guides(route_start: float, route_end: float, progress_ratio: float, primary: Color, trim: Color, horizon: Color, danger: int) -> void:
	var live_x := player_pos.x if mode == "play" else lerpf(route_start, route_end, progress_ratio)
	var source := Vector2(clampf(live_x, route_start, route_end), 616.0 - progress_ratio * 38.0)
	var candidates: Array[Dictionary] = []
	for platform in platforms:
		var platform_dict: Dictionary = platform
		if not bool(platform_dict.get("active", true)):
			continue
		var rect := _platform_rect(platform_dict)
		if rect.end.x < live_x + 18.0:
			continue
		if rect.position.x > live_x + 640.0:
			continue
		candidates.append({"rect": rect, "kind": str(platform_dict.get("kind", "platform")), "platform": platform_dict})
		if candidates.size() >= 5:
			break
	if candidates.is_empty():
		return
	var phase := ambient_phase * (1.55 + float(danger) * 0.07) + progress_ratio * TAU
	var previous := source
	for guide in range(candidates.size()):
		var candidate: Dictionary = candidates[guide]
		var rect: Rect2 = candidate.get("rect", Rect2())
		var kind := str(candidate.get("kind", "platform"))
		var landing := Vector2(clampf(rect.get_center().x, route_start + 18.0, route_end - 18.0), rect.position.y - 14.0)
		var guide_ratio := float(guide + 1) / float(candidates.size() + 1)
		var guide_color := primary
		if kind == "drop":
			guide_color = Color("ff6b57")
		elif kind == "bounce":
			guide_color = Color("b8ff65")
		elif kind == "swing":
			guide_color = trim
		elif kind == "narrow":
			guide_color = horizon
		var arc_peak := previous.lerp(landing, 0.52) + Vector2(0.0, -92.0 - float(guide) * 14.0 - sin(phase + guide) * 9.0)
		var alpha := 0.072 + progress_ratio * 0.052 + guide_ratio * 0.045
		draw_line(previous, arc_peak, Color(guide_color.r, guide_color.g, guide_color.b, alpha * 0.70), 2.4 + guide_ratio * 1.6)
		draw_line(arc_peak, landing, Color(guide_color.r, guide_color.g, guide_color.b, alpha), 3.0 + guide_ratio * 1.4)
		var direction := (landing - arc_peak).normalized()
		var side := Vector2(-direction.y, direction.x)
		var arrow_tip := landing - direction * (18.0 + guide_ratio * 10.0)
		draw_line(arrow_tip, arrow_tip - direction * 20.0 + side * 12.0, Color(guide_color.r, guide_color.g, guide_color.b, 0.16 + progress_ratio * 0.08), 2.4)
		draw_line(arrow_tip, arrow_tip - direction * 20.0 - side * 12.0, Color(guide_color.r, guide_color.g, guide_color.b, 0.16 + progress_ratio * 0.08), 2.4)
		PremiumCanvas.draw_radial_glow(self, landing, 60.0 + guide_ratio * 24.0, Color(guide_color.r, guide_color.g, guide_color.b, 0.060 + alpha * 0.32), 4)
		draw_arc(landing, 34.0 + sin(phase + guide) * 5.0, -PI * 0.32, PI * 1.18, 24, Color(guide_color.r, guide_color.g, guide_color.b, 0.12 + progress_ratio * 0.07), 2.2)
		var shadow_rect := Rect2(landing.x - rect.size.x * 0.22, rect.position.y + rect.size.y + 9.0, maxf(44.0, rect.size.x * 0.44), 8.0)
		draw_rect(shadow_rect, Color(guide_color.r, guide_color.g, guide_color.b, 0.080 + guide_ratio * 0.040))
		if kind in ["drop", "narrow"]:
			draw_line(landing + Vector2(-24.0, -26.0), landing + Vector2(24.0, 18.0), Color("ff6b57", 0.13 + alpha), 2.6)
			draw_line(landing + Vector2(-24.0, 18.0), landing + Vector2(24.0, -26.0), Color(trim.r, trim.g, trim.b, 0.08 + alpha * 0.45), 2.0)
		elif kind == "bounce":
			draw_arc(landing + Vector2(0.0, 16.0), 26.0, -PI * 0.86, -PI * 0.14, 16, Color("b8ff65", 0.18 + alpha), 2.5)
		if production_atlas != null and guide % 2 == 0:
			var platform_dict: Dictionary = candidate.get("platform", {})
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				int(platform_dict.get("decal_cell", 126 + guide)),
				Rect2(landing.x - 17.0, landing.y - 58.0, 34.0, 34.0),
				Color(1.0, 1.0, 1.0, 0.14 + progress_ratio * 0.14)
			)
		previous = landing


func _draw_route_setpiece_markers(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var visual_hash: int = abs(str(stage.get("visual_hook", "")).hash())
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var icon_seed: int = int(stage.get("setpiece_icon_seed", hook_hash))
	var palette_slot: int = int(stage.get("setpiece_palette_slot", 1))
	var pattern: String = str(stage.get("setpiece_pattern_id", "rhythm_flag"))
	var signal_colors: Array[Color] = [accent, trim, horizon, Color("b8ff65"), Color("ff6b57"), Color("ffc857")]
	var signal_color: Color = signal_colors[(palette_slot - 1) % signal_colors.size()]
	var marker_count: int = 4 + (1 if intensity >= 5 else 0)
	for marker in range(marker_count):
		var x := 180.0 + float(marker) * 270.0 + float(hook_hash % 37)
		var y := 520.0 - float((visual_hash + marker * 29) % 90)
		var center := Vector2(x, y + sin(ambient_phase * 1.7 + marker) * 4.0)
		PremiumCanvas.draw_radial_glow(self, center, 44.0 + float(intensity) * 4.0, Color(horizon.r, horizon.g, horizon.b, 0.10), 4)
		draw_arc(center, 25.0, -PI * 0.18, PI * 1.12, 22, Color(signal_color.r, signal_color.g, signal_color.b, 0.28), 3.0)
		draw_line(center + Vector2(-24.0, 18.0), center + Vector2(24.0, 18.0), Color(trim.r, trim.g, trim.b, 0.22), 3.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(icon_seed + marker * 17) % 140,
			Rect2(center.x - 18.0, center.y - 18.0, 36.0, 36.0),
			Color(1.0, 1.0, 1.0, 0.34)
		)
		if pattern == "recovery_arrow":
			draw_line(center + Vector2(-30.0, -22.0), center + Vector2(26.0, -22.0), Color(signal_color.r, signal_color.g, signal_color.b, 0.26), 2.6)
			draw_line(center + Vector2(26.0, -22.0), center + Vector2(12.0, -34.0), Color(signal_color.r, signal_color.g, signal_color.b, 0.26), 2.6)
		elif pattern == "medal_clock":
			draw_arc(center, 34.0, -PI * 0.5, -PI * 0.5 + TAU * float(intensity) / 6.0, 24, Color(trim.r, trim.g, trim.b, 0.28), 2.4)
		elif pattern == "fake_finish_tape":
			draw_line(center + Vector2(-28.0, -26.0), center + Vector2(28.0, -14.0), Color("ff6b57", 0.24), 3.0)
			draw_line(center + Vector2(-28.0, -14.0), center + Vector2(28.0, -26.0), Color("ff6b57", 0.18), 2.0)
	var rail_rect := Rect2(864.0, 92.0, 276.0, 34.0)
	draw_rect(Rect2(rail_rect.position + Vector2(4.0, 5.0), rail_rect.size), Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(rail_rect, Color(0.04, 0.06, 0.10, 0.48))
	draw_rect(rail_rect, Color(signal_color.r, signal_color.g, signal_color.b, 0.26), false, 2.0)
	for pip in range(6):
		var filled := pip < intensity
		draw_arc(rail_rect.position + Vector2(26.0 + float(pip) * 38.0, 17.0), 7.0, 0.0, TAU, 14, Color(signal_color.r, signal_color.g, signal_color.b, 0.34 if filled else 0.10), 2.2)


func _draw_course_broadcast_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color, ground: Color) -> void:
	if stage.is_empty():
		return
	var profile := _course_broadcast_profile(stage)
	var family := str(profile.get("family", "crowd_wave"))
	var prop_count := clampi(int(profile.get("prop_count", MIN_PARKOUR_COURSE_BROADCAST_PROPS)), MIN_PARKOUR_COURSE_BROADCAST_PROPS, 24)
	var spectator_count := clampi(int(profile.get("spectator_count", 12)), 10, 42)
	var sign_count := clampi(int(profile.get("sign_count", 4)), 3, 9)
	var drone_count := clampi(int(profile.get("drone_count", 1)), 1, 5)
	var crew_count := clampi(int(profile.get("crew_count", 3)), 2, 10)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _course_broadcast_color(family, accent, trim, horizon)
	var stand_base := Rect2(54.0, 338.0, 1172.0, 170.0)
	PremiumCanvas.draw_radial_glow(self, Vector2(642.0, 434.0), 520.0, Color(primary.r, primary.g, primary.b, 0.035 + float(intensity) * 0.006), 5)
	for row in range(3):
		var row_y := stand_base.position.y + 18.0 + float(row) * 42.0
		var alpha := 0.055 + float(row) * 0.022
		draw_rect(Rect2(stand_base.position.x + float(row) * 18.0, row_y + 18.0, stand_base.size.x - float(row) * 36.0, 12.0), Color(ground.r, ground.g, ground.b, 0.38))
		draw_line(Vector2(stand_base.position.x + 24.0, row_y), Vector2(stand_base.end.x - 24.0, row_y + 6.0), Color(primary.r, primary.g, primary.b, alpha), 2.0)
	for spectator in range(spectator_count):
		var ratio := float(spectator) / maxf(float(spectator_count - 1), 1.0)
		var wave := sin(ambient_phase * 2.3 + float(spectator) * 0.7)
		var x := lerpf(92.0, 1188.0, ratio)
		var y := 372.0 + float(spectator % 3) * 34.0 + wave * 4.0
		var radius := 2.8 + float((spectator + seed) % 4) * 0.8
		var spectator_color := primary if spectator % 4 != 0 else horizon
		draw_circle(Vector2(x, y), radius, Color(spectator_color.r, spectator_color.g, spectator_color.b, 0.16 + ratio * 0.06))
		if family == "crowd_wave" and spectator % 5 == 0:
			draw_line(Vector2(x, y + radius), Vector2(x + wave * 10.0, y - 10.0 - absf(wave) * 5.0), Color(trim.r, trim.g, trim.b, 0.11), 1.6)
	for sign in range(sign_count):
		var ratio := float(sign) / maxf(float(sign_count - 1), 1.0)
		var sign_rect := Rect2(94.0 + ratio * 990.0, 246.0 + sin(ambient_phase + float(sign)) * 7.0, 118.0 + ratio * 58.0, 36.0 + float(sign % 2) * 18.0)
		PremiumCanvas.draw_holo_billboard(self, sign_rect, Color("10141f", 0.42), primary, trim, ambient_phase + seed + sign, 2)
		draw_line(sign_rect.position + Vector2(12.0, sign_rect.size.y * 0.42), sign_rect.position + Vector2(sign_rect.size.x - 14.0, sign_rect.size.y * 0.42), Color(primary.r, primary.g, primary.b, 0.14 + ratio * 0.12), 2.6)
		if family == "fakeout_signage" or sign == sign_count - 1:
			draw_line(sign_rect.position + Vector2(12.0, sign_rect.size.y - 9.0), sign_rect.position + Vector2(sign_rect.size.x - 14.0, 10.0), Color("ff6b57", 0.18), 2.2)
	for drone in range(drone_count):
		var ratio := float(drone + 1) / float(drone_count + 1)
		var center := Vector2(lerpf(180.0, 1100.0, ratio), 198.0 + sin(ambient_phase * 1.5 + float(drone)) * 18.0)
		var drone_color := accent if family == "camera_drone" else primary
		draw_circle(center, 6.0 + float(intensity) * 0.7, Color(drone_color.r, drone_color.g, drone_color.b, 0.18))
		for rotor in range(4):
			var angle := float(rotor) * PI * 0.5 + ambient_phase * 2.4
			var arm := Vector2(cos(angle), sin(angle)) * (12.0 + float(intensity) * 2.4)
			draw_line(center, center + arm, Color(drone_color.r, drone_color.g, drone_color.b, 0.14), 1.8)
		draw_line(center, center + Vector2(0.0, 52.0 + float(drone % 2) * 18.0), Color(drone_color.r, drone_color.g, drone_color.b, 0.08), 1.4)
	for prop in range(prop_count):
		var ratio := float(prop) / maxf(float(prop_count - 1), 1.0)
		var x := lerpf(92.0, 1188.0, ratio)
		var side := -1.0 if prop % 2 == 0 else 1.0
		var y := 514.0 + side * 22.0 + sin(ambient_phase * 1.6 + float(prop)) * 5.0
		var size := 18.0 + float((seed + prop * 7) % 9)
		var rect := Rect2(x - size * 0.5, y - size * 0.5, size, size * 0.72)
		match family:
			"camera_drone":
				draw_rect(rect, Color(primary.r, primary.g, primary.b, 0.12 + ratio * 0.08))
				draw_circle(rect.get_center() + Vector2(0.0, -size * 0.30), size * 0.16, Color(horizon.r, horizon.g, horizon.b, 0.18))
			"safety_crew":
				draw_rect(rect, Color("b8ff65", 0.13 + ratio * 0.08))
				draw_line(rect.position + Vector2(0.0, rect.size.y), rect.end - Vector2(0.0, rect.size.y), Color(trim.r, trim.g, trim.b, 0.16), 2.0)
			"medal_jury":
				draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y * 0.38, rect.size.x * 1.35, rect.size.y * 0.30), Color("ffc857", 0.12 + ratio * 0.10))
				PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(rect.size.x * 0.68, -4.0), 5.0 + ratio * 6.0, Color("ffc857", 0.18), ambient_phase + prop, 4)
			"fakeout_signage":
				draw_rect(rect, Color("ff6b57", 0.12 + ratio * 0.08))
				draw_line(rect.position, rect.end, Color(trim.r, trim.g, trim.b, 0.16), 1.8)
				draw_line(Vector2(rect.position.x, rect.end.y), Vector2(rect.end.x, rect.position.y), Color(trim.r, trim.g, trim.b, 0.13), 1.6)
			"checkpoint_marshals":
				draw_rect(rect, Color(primary.r, primary.g, primary.b, 0.13 + ratio * 0.08))
				draw_line(rect.position + Vector2(rect.size.x * 0.5, -18.0), rect.position + Vector2(rect.size.x * 0.5, rect.size.y), Color("ffc857", 0.20), 2.0)
				draw_rect(Rect2(rect.position.x + rect.size.x * 0.5, rect.position.y - 18.0, 18.0, 10.0), Color("ffc857", 0.15))
			_:
				draw_rect(rect, Color("10141f", 0.18))
				draw_circle(rect.get_center(), size * 0.18, Color(primary.r, primary.g, primary.b, 0.18))
		if production_atlas != null and prop % 4 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_positive_index(seed + prop * 11, 140),
				rect.grow(4.0),
				Color(1.0, 1.0, 1.0, 0.10 + ratio * 0.12)
			)
	for crew in range(crew_count):
		var x := 132.0 + float(crew) * (1016.0 / maxf(float(crew_count - 1), 1.0))
		var y := 556.0 + sin(ambient_phase * 2.0 + float(crew)) * 4.0
		var crew_color := Color("b8ff65") if family == "safety_crew" else primary
		draw_circle(Vector2(x, y - 10.0), 4.2, Color(crew_color.r, crew_color.g, crew_color.b, 0.18))
		draw_rect(Rect2(x - 3.5, y - 6.0, 7.0, 16.0), Color(crew_color.r, crew_color.g, crew_color.b, 0.12))


func _draw_medal_pace_ghost_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var profile := _medal_pace_ghost_profile(stage)
	var family := str(profile.get("family", "bronze_shadow"))
	var pace_node_count := clampi(int(profile.get("pace_node_count", MIN_PARKOUR_MEDAL_PACE_GHOST_NODES)), MIN_PARKOUR_MEDAL_PACE_GHOST_NODES, 16)
	var ghost_count := clampi(int(profile.get("ghost_count", 3)), 2, 7)
	var split_markers := clampi(int(profile.get("split_markers", 3)), 2, 10)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var danger := clampi(int(profile.get("danger", 1)), 1, 6)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _medal_pace_ghost_color(family, accent, trim, horizon)
	var route_start := 116.0
	var route_end := clampf(finish_x if finish_x > 260.0 else 1034.0, 720.0, 1184.0)
	if family == "fakeout_decoy" and fake_finish_x > 0.0:
		route_end = clampf(fake_finish_x + 150.0, 650.0, 1160.0)
	var ribbon_y := 534.0 - float(danger) * 6.0
	PremiumCanvas.draw_radial_glow(self, Vector2((route_start + route_end) * 0.5, ribbon_y - 24.0), 300.0 + float(intensity) * 26.0, Color(primary.r, primary.g, primary.b, 0.060), 5)
	for lane in range(ghost_count):
		var lane_ratio := float(lane) / maxf(float(ghost_count - 1), 1.0)
		var lane_y := ribbon_y + (lane_ratio - 0.5) * 38.0
		draw_line(Vector2(route_start + 12.0, lane_y), Vector2(route_end - 16.0, lane_y - 28.0), Color(primary.r, primary.g, primary.b, 0.040 + lane_ratio * 0.020), 2.0)
	for split in range(split_markers):
		var ratio := float(split + 1) / float(split_markers + 1)
		var x := lerpf(route_start + 24.0, route_end - 18.0, ratio)
		var phase := ambient_phase * 1.7 + float(split) * 0.52 + float(seed % 19) * 0.05
		var split_color := primary if split % 2 == 0 else horizon
		var y_top := 390.0 + sin(phase) * 6.0
		var y_bottom := 570.0 - cos(phase * 0.8) * 5.0
		draw_line(Vector2(x, y_top), Vector2(x + 18.0, y_bottom), Color(split_color.r, split_color.g, split_color.b, 0.080 + ratio * 0.055), 2.0 + ratio * 1.4)
		draw_circle(Vector2(x + 9.0, y_top + 22.0), 5.0 + float((split + seed) % 3), Color(split_color.r, split_color.g, split_color.b, 0.14))
		if family == "silver_split" or split == split_markers - 1:
			draw_arc(Vector2(x + 9.0, y_top + 22.0), 17.0 + float(intensity), -PI * 0.45, PI * 0.92, 18, Color(trim.r, trim.g, trim.b, 0.16), 2.1)
		if bool(profile.get("medal_focus", false)) and split % 3 == 0:
			PremiumCanvas.draw_premium_coin(self, Vector2(x + 9.0, y_top - 2.0), 7.0, Color("ffc857", 0.48), Color(1.0, 1.0, 1.0, 0.34), ambient_phase + split)
	if bool(profile.get("checkpoint", false)) and checkpoint_marker_x > 0.0:
		var marker_x := clampf(checkpoint_marker_x, route_start + 90.0, route_end - 70.0)
		draw_line(Vector2(marker_x, 354.0), Vector2(marker_x, 574.0), Color("57e3ff", 0.12), 3.0)
		for echo in range(4):
			draw_arc(Vector2(marker_x, 456.0), 28.0 + float(echo) * 18.0 + sin(ambient_phase + echo) * 2.0, -PI * 0.28, PI * 1.18, 24, Color("57e3ff", 0.10 - float(echo) * 0.014), 2.0)
	if bool(profile.get("fakeout", false)):
		var decoy_x := clampf(fake_finish_x if fake_finish_x > 0.0 else route_end - 210.0, route_start + 180.0, route_end - 42.0)
		draw_line(Vector2(decoy_x - 42.0, 386.0), Vector2(decoy_x + 66.0, 556.0), Color("ff6b57", 0.13), 3.0)
		draw_line(Vector2(decoy_x + 64.0, 390.0), Vector2(decoy_x - 36.0, 552.0), Color(trim.r, trim.g, trim.b, 0.11), 2.4)
		PremiumCanvas.draw_comic_burst(self, Vector2(decoy_x + 14.0, 414.0), 20.0, 52.0, Color("ff6b57", 0.11), 12, -ambient_phase)
	for ghost in range(ghost_count):
		var previous := Vector2.ZERO
		for node in range(pace_node_count):
			var pos := _medal_pace_ghost_node_position(profile, node, ghost)
			if node > 0:
				var trail_alpha := 0.035 + float(node) / maxf(float(pace_node_count - 1), 1.0) * 0.060
				draw_line(previous, pos, Color(primary.r, primary.g, primary.b, trail_alpha), 2.0 + float(ghost_count - ghost) * 0.22)
			_draw_medal_pace_ghost_node(pos, family, ghost, node, profile, primary, accent, trim, horizon)
			previous = pos
	if production_atlas != null:
		for badge in range(clampi(int(profile.get("medal_tier", 1)) + 1, 2, 5)):
			var badge_ratio := float(badge + 1) / float(clampi(int(profile.get("medal_tier", 1)) + 2, 3, 6))
			var badge_pos := Vector2(lerpf(route_start + 44.0, route_end - 72.0, badge_ratio), 366.0 + sin(ambient_phase + badge) * 9.0)
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_positive_index(seed + badge * 23, 140),
				Rect2(badge_pos.x - 17.0, badge_pos.y - 17.0, 34.0, 34.0),
				Color(1.0, 1.0, 1.0, 0.18)
			)


func _medal_pace_ghost_node_position(profile: Dictionary, node_index: int, ghost_index: int) -> Vector2:
	var pace_node_count := clampi(int(profile.get("pace_node_count", MIN_PARKOUR_MEDAL_PACE_GHOST_NODES)), MIN_PARKOUR_MEDAL_PACE_GHOST_NODES, 16)
	var ghost_count := clampi(int(profile.get("ghost_count", 3)), 2, 7)
	var family := str(profile.get("family", "bronze_shadow"))
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var danger := clampi(int(profile.get("danger", 1)), 1, 6)
	var seed := int(profile.get("atlas_seed", 0))
	var ratio := float(node_index) / maxf(float(pace_node_count - 1), 1.0)
	var route_start := 116.0 + float(ghost_index) * 7.0
	var route_end := clampf(finish_x if finish_x > 260.0 else 1034.0, 720.0, 1184.0) - float(ghost_index) * 15.0
	if family == "fakeout_decoy" and fake_finish_x > 0.0:
		route_end = clampf(fake_finish_x + 150.0, 650.0, 1160.0) - float(ghost_index) * 9.0
	var sprint_push := 0.0
	if family == "gold_sprint":
		sprint_push = pow(ratio, 1.7) * 52.0
	elif family == "danger_pacer":
		sprint_push = sin(ratio * TAU * 2.0 + ambient_phase) * 15.0
	elif family == "fakeout_decoy" and ratio > 0.62:
		sprint_push = -sin((ratio - 0.62) * PI * 2.0) * 42.0
	var x := lerpf(route_start, route_end, ratio) + sprint_push
	if family == "checkpoint_echo" and checkpoint_marker_x > 0.0:
		var checkpoint_ratio := clampf((checkpoint_marker_x - route_start) / maxf(route_end - route_start, 1.0), 0.10, 0.90)
		x += sin((ratio - checkpoint_ratio) * PI) * 18.0
	var lane_offset := (float(ghost_index) - float(ghost_count - 1) * 0.5) * 13.0
	var arc_height := 44.0 + float(intensity) * 7.0 + float(danger) * 4.0
	if family == "gold_sprint":
		arc_height += 18.0
	elif family == "bronze_shadow":
		arc_height -= 10.0
	elif family == "danger_pacer":
		arc_height += 10.0 * sin(ambient_phase + ratio * TAU)
	var phase := ambient_phase * (1.12 + float(ghost_index) * 0.08) + float(seed % 31) * 0.04
	var y := 546.0 - sin(ratio * PI) * arc_height + lane_offset + sin(phase + ratio * TAU * 2.0) * 6.0
	if family == "silver_split":
		y += cos(ratio * TAU * 3.0 + phase) * 6.0
	elif family == "fakeout_decoy":
		y += (1.0 - ratio) * 18.0 + sin(ratio * TAU + phase) * 9.0
	return Vector2(clampf(x, 84.0, 1210.0), clampf(y, 318.0, 570.0))


func _draw_medal_pace_ghost_node(pos: Vector2, family: String, ghost_index: int, node_index: int, profile: Dictionary, primary: Color, accent: Color, trim: Color, horizon: Color) -> void:
	var pace_node_count := clampi(int(profile.get("pace_node_count", MIN_PARKOUR_MEDAL_PACE_GHOST_NODES)), MIN_PARKOUR_MEDAL_PACE_GHOST_NODES, 16)
	var ratio := float(node_index) / maxf(float(pace_node_count - 1), 1.0)
	var ghost_alpha := clampf(0.060 + ratio * 0.115 - float(ghost_index) * 0.006, 0.045, 0.20)
	var size := lerpf(9.0, 20.0, ratio) * (1.0 - float(ghost_index) * 0.035)
	var bob := sin(ambient_phase * 3.0 + float(node_index) * 0.65 + float(ghost_index)) * 3.0
	var body_center := pos + Vector2(0.0, -20.0 - ratio * 10.0 + bob)
	var runner_color := Color(primary.r, primary.g, primary.b, ghost_alpha)
	var outline := Color("10141f", clampf(ghost_alpha * 1.9, 0.08, 0.26))
	PremiumCanvas.draw_radial_glow(self, body_center, 24.0 + size * 1.4, Color(primary.r, primary.g, primary.b, ghost_alpha * 0.46), 4)
	PremiumCanvas.draw_capsule(self, body_center, Vector2(size * 0.82, size * 1.72), runner_color, outline, 1.4)
	draw_circle(body_center + Vector2(0.0, -size * 1.08), size * 0.35, Color(primary.r, primary.g, primary.b, ghost_alpha * 1.18))
	var stride := sin(ambient_phase * 5.0 + float(node_index) * 0.8 + float(ghost_index))
	draw_line(body_center + Vector2(-size * 0.38, size * 0.15), body_center + Vector2(-size * 0.95, size * 0.68 + stride * 3.0), Color(trim.r, trim.g, trim.b, ghost_alpha * 0.82), 1.4)
	draw_line(body_center + Vector2(size * 0.38, size * 0.18), body_center + Vector2(size * 0.98, size * 0.64 - stride * 3.0), Color(trim.r, trim.g, trim.b, ghost_alpha * 0.70), 1.4)
	draw_line(body_center + Vector2(-size * 0.25, size * 0.72), body_center + Vector2(-size * 0.84, size * 1.26 - stride * 3.0), Color(primary.r, primary.g, primary.b, ghost_alpha * 0.85), 1.5)
	draw_line(body_center + Vector2(size * 0.25, size * 0.72), body_center + Vector2(size * 0.88, size * 1.24 + stride * 3.0), Color(primary.r, primary.g, primary.b, ghost_alpha * 0.76), 1.5)
	match family:
		"gold_sprint":
			if node_index % 3 == 0:
				PremiumCanvas.draw_premium_coin(self, body_center + Vector2(size * 1.1, -size * 0.7), 4.4 + ratio * 2.0, Color("ffc857", ghost_alpha * 2.3), Color(1.0, 1.0, 1.0, ghost_alpha * 1.3), ambient_phase + node_index)
		"checkpoint_echo":
			draw_arc(body_center, size * 1.35, -PI * 0.42, PI * 1.15, 18, Color("57e3ff", ghost_alpha * 0.86), 1.6)
		"fakeout_decoy":
			draw_line(body_center + Vector2(-size, -size), body_center + Vector2(size, size), Color("ff6b57", ghost_alpha * 0.82), 1.5)
			draw_line(body_center + Vector2(size, -size), body_center + Vector2(-size, size), Color("ff6b57", ghost_alpha * 0.58), 1.3)
		"danger_pacer":
			draw_arc(body_center + Vector2(0.0, -2.0), size * 1.48, -PI * 0.08, PI * 1.08, 20, Color("ff6b57", ghost_alpha * 0.92), 1.7)
		"silver_split":
			draw_line(body_center + Vector2(-size * 1.2, -size * 0.45), body_center + Vector2(size * 1.25, -size * 0.45), Color(horizon.r, horizon.g, horizon.b, ghost_alpha * 0.70), 1.5)
		_:
			draw_circle(body_center + Vector2(0.0, size * 1.0), size * 0.20, Color(accent.r, accent.g, accent.b, ghost_alpha * 0.70))
	if production_atlas != null and node_index % 5 == 0:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_positive_index(int(profile.get("atlas_seed", 0)) + node_index * 13 + ghost_index * 7, 140),
			Rect2(body_center.x - size * 0.72, body_center.y - size * 1.72, size * 1.44, size * 1.44),
			Color(1.0, 1.0, 1.0, ghost_alpha * 0.46)
		)


func _positive_index(value: int, count: int) -> int:
	if count <= 0:
		return 0
	var result := value % count
	if result < 0:
		result += count
	return result


func _finish_festival_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "medal_arch",
			"gate_count": MIN_PARKOUR_FINISH_GATES,
			"medal_tier": 1,
			"fakeout": false,
			"atlas_seed": 0,
			"banner_count": 4,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var zone_id := int(stage.get("zone_id", 1))
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var pattern := str(stage.get("setpiece_pattern_id", "rhythm_flag"))
	var intensity := clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var seed: int = abs(("%s|%s|%s" % [pack, pattern, str(stage.get("theme_id", ""))]).hash()) + stage_id * 29 + zone_id * 43
	var family := str(FINISH_FESTIVAL_FAMILIES[_positive_index(seed + intensity, FINISH_FESTIVAL_FAMILIES.size())])
	if pack == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0:
		family = "fakeout_tape"
	elif bool(stage.get("checkpoint", false)):
		family = "checkpoint_crowd"
	elif pattern == "medal_clock":
		family = "medal_arch"
	elif pack == "bounce_box":
		family = "stunt_lights"
	elif pack == "swing_bar":
		family = "camera_flash"
	elif zone_id >= 6:
		family = "skyline_podium"
	var medal_targets: Array = stage.get("medal_targets", [0, 0, 0])
	var medal_tier := clampi(medal_targets.size(), 1, 3)
	var gate_count := MIN_PARKOUR_FINISH_GATES + int(ceil(float(intensity) / 2.0))
	if bool(stage.get("checkpoint", false)):
		gate_count += 1
	if family == "fakeout_tape" or family == "stunt_lights":
		gate_count += 1
	return {
		"family": family,
		"gate_count": gate_count,
		"medal_tier": medal_tier,
		"fakeout": family == "fakeout_tape",
		"atlas_seed": seed,
		"banner_count": 4 + intensity,
		"intensity": intensity,
		"zone_id": zone_id,
	}


func _stunt_pose_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "speed_run",
			"trail_nodes": MIN_PARKOUR_STUNT_TRAIL_NODES,
			"spotlight_count": 4,
			"medal_focus": false,
			"fakeout_recovery": false,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var zone_id := int(stage.get("zone_id", 1))
	var stage_position := _positive_index(stage_id - 1, ZONE_STAGE_COUNT) + 1
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var pattern := str(stage.get("setpiece_pattern_id", "rhythm_flag"))
	var intensity := clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var medal_targets: Array = stage.get("medal_targets", [0, 0, 0])
	var medal_stage_focus := stage_position >= ZONE_STAGE_COUNT - 3 or pattern == "medal_clock"
	var medal_meter_ready := medal_targets.size() >= 3
	var fakeout_recovery := pack == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0
	var family := "speed_run"
	if fakeout_recovery:
		family = "fakeout_recovery"
	elif pack == "bounce_box":
		family = "bounce_flip"
	elif pack == "timed_drop":
		family = "drop_scramble"
	elif pack in ["swing_bar", "narrow_step", "air_fan"]:
		family = "gap_jump"
	elif medal_stage_focus:
		family = "medal_sprint"
	var trail_nodes := MIN_PARKOUR_STUNT_TRAIL_NODES + intensity
	if pack in ["bounce_box", "swing_bar", "air_fan"]:
		trail_nodes += 2
	if fakeout_recovery or medal_stage_focus:
		trail_nodes += 1
	var spotlight_count := 3 + intensity + (1 if medal_stage_focus or medal_meter_ready else 0)
	var atlas_seed: int = abs(("%s|%s|%s" % [pack, pattern, str(stage.get("theme_id", ""))]).hash()) + stage_id * 37 + zone_id * 51
	return {
		"family": family,
		"trail_nodes": trail_nodes,
		"spotlight_count": spotlight_count,
		"medal_focus": medal_stage_focus or medal_meter_ready,
		"fakeout_recovery": fakeout_recovery,
		"atlas_seed": atlas_seed,
		"intensity": intensity,
		"zone_id": zone_id,
	}


func _fail_impact_profile(stage: Dictionary, failed_pos: Vector2 = Vector2.ZERO, near_miss_value: int = 0) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "dust_plume",
			"style": "dust",
			"pack": "short_gap",
			"debris_count": 8,
			"ring_count": 3,
			"skid_count": 5,
			"decal_count": 3,
			"impact_nodes": 19,
			"checkpoint": false,
			"fakeout": false,
			"atlas_seed": 0,
			"intensity": 1,
			"near_miss": near_miss_value,
			"center_x": failed_pos.x,
			"center_y": failed_pos.y,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var zone_id := int(stage.get("zone_id", 1))
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var style := str(stage.get("fail_style", "dust"))
	var pattern := str(stage.get("setpiece_pattern_id", "rhythm_flag"))
	var intensity := clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var fakeout := pack == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0 or pattern == "fake_finish_tape"
	var checkpoint := bool(stage.get("checkpoint", false)) or pattern == "recovery_arrow"
	var seed: int = abs(("%s|%s|%s|%s" % [pack, style, pattern, str(stage.get("theme_id", ""))]).hash()) + stage_id * 61 + zone_id * 83
	var family := str(FAIL_IMPACT_FAMILIES[_positive_index(seed + intensity, FAIL_IMPACT_FAMILIES.size())])
	if fakeout:
		family = "fakeout_snap"
	elif checkpoint:
		family = "checkpoint_rewind"
	elif pack == "bounce_box" or style == "spin":
		family = "foam_crash"
	elif pack == "swing_bar" or style == "bonk":
		family = "sign_slap"
	elif pack == "narrow_step" or zone_id >= 6:
		family = "glass_ping"
	elif pack == "timed_drop" or style == "slide":
		family = "dust_plume"
	var debris_count := MIN_PARKOUR_FAIL_IMPACT_NODES + intensity + clampi(near_miss_value, 0, 5)
	if family in ["glass_ping", "sign_slap", "fakeout_snap"]:
		debris_count += 3
	if family == "foam_crash" or family == "checkpoint_rewind":
		debris_count += 2
	var ring_count := 2 + int(ceil(float(intensity) / 2.0))
	if checkpoint or fakeout:
		ring_count += 1
	var skid_count := 4 + intensity
	if style == "slide" or pack == "timed_drop":
		skid_count += 3
	var decal_count := 2 + clampi(int(zone_id / 2), 0, 5)
	if near_miss_value > 0:
		decal_count += 1
	return {
		"family": family,
		"style": style,
		"pack": pack,
		"debris_count": debris_count,
		"ring_count": ring_count,
		"skid_count": skid_count,
		"decal_count": decal_count,
		"impact_nodes": debris_count + ring_count + skid_count + decal_count,
		"checkpoint": checkpoint,
		"fakeout": fakeout,
		"atlas_seed": seed,
		"intensity": intensity,
		"near_miss": near_miss_value,
		"zone_id": zone_id,
		"center_x": failed_pos.x,
		"center_y": failed_pos.y,
	}


func _stunt_venue_diorama_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "rooftop_chase_block",
			"zone_id": 1,
			"stage_position": 1,
			"pack": "short_gap",
			"pattern": "rhythm_flag",
			"landmark_count": 4,
			"truss_count": 3,
			"sign_count": 4,
			"rail_count": 5,
			"crowd_deck_count": 2,
			"diorama_nodes": MIN_PARKOUR_STUNT_VENUE_NODES,
			"checkpoint": false,
			"fakeout": false,
			"medal_focus": false,
			"danger": 1,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var zone_id := int(stage.get("zone_id", 1))
	var stage_position := _positive_index(stage_id - 1, ZONE_STAGE_COUNT) + 1
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var pattern := str(stage.get("setpiece_pattern_id", "rhythm_flag"))
	var theme := str(stage.get("theme_id", "warmup_roofs"))
	var intensity := clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var checkpoint := bool(stage.get("checkpoint", false)) or pattern == "recovery_arrow"
	var fakeout := pack == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0 or pattern == "fake_finish_tape"
	var medal_focus := stage_position >= ZONE_STAGE_COUNT - 3 or pattern == "medal_clock" or stage_id % 9 == 0
	var danger := _route_danger_level(stage)
	var seed: int = abs(("%s|%s|%s|venue_diorama" % [pack, pattern, theme]).hash()) + stage_id * 79 + zone_id * 101
	var family := _stunt_venue_diorama_family(stage_position, pack, pattern, theme, checkpoint, fakeout, medal_focus, danger, seed)
	var landmark_count := clampi(4 + intensity + (zone_id % 3) + (1 if family in ["billboard_canyon", "finale_skyline_stage"] else 0), 4, 12)
	var truss_count := clampi(3 + danger + (2 if pack in ["swing_bar", "timed_drop"] else 0) + (1 if family == "factory_air_rig" else 0), 3, 12)
	var sign_count := clampi(4 + intensity + (2 if fakeout else 0) + (2 if medal_focus else 0) + (1 if family == "billboard_canyon" else 0), 4, 11)
	var rail_count := clampi(5 + danger + (2 if checkpoint else 0) + (1 if family == "metro_signal_tunnel" else 0), 5, 14)
	var crowd_deck_count := clampi(2 + int(ceil(float(intensity) / 2.0)) + (1 if medal_focus else 0), 2, 7)
	return {
		"family": family,
		"zone_id": zone_id,
		"stage_position": stage_position,
		"pack": pack,
		"pattern": pattern,
		"theme": theme,
		"landmark_count": landmark_count,
		"truss_count": truss_count,
		"sign_count": sign_count,
		"rail_count": rail_count,
		"crowd_deck_count": crowd_deck_count,
		"diorama_nodes": landmark_count + truss_count + sign_count + rail_count + crowd_deck_count,
		"checkpoint": checkpoint,
		"fakeout": fakeout,
		"medal_focus": medal_focus,
		"danger": danger,
		"atlas_seed": seed,
		"intensity": intensity,
	}


func _stunt_venue_diorama_family(stage_position: int, pack: String, pattern: String, theme: String, checkpoint: bool, fakeout: bool, medal_focus: bool, danger: int, seed: int) -> String:
	var showcase_family_by_position := {
		1: "rooftop_chase_block",
		4: "billboard_canyon",
		7: "factory_air_rig",
		10: "sketch_mural_towers",
		13: "metro_signal_tunnel",
		16: "finale_skyline_stage",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if fakeout:
		return "billboard_canyon"
	if medal_focus or pattern == "medal_clock":
		return "finale_skyline_stage"
	if checkpoint or theme == "metro_frames":
		return "metro_signal_tunnel"
	if theme == "sketch_towers":
		return "sketch_mural_towers"
	if pack in ["swing_bar", "timed_drop"] or pattern == "prop_chain" or danger >= 5:
		return "factory_air_rig"
	if theme in ["billboard_blocks", "neon_shafts"] or pattern == "camera_sweep":
		return "billboard_canyon"
	return str(STUNT_VENUE_DIORAMA_FAMILIES[_positive_index(seed + stage_position + danger, STUNT_VENUE_DIORAMA_FAMILIES.size())])


func _stunt_venue_diorama_color(family: String, accent: Color, trim: Color, horizon: Color) -> Color:
	match family:
		"billboard_canyon":
			return Color("ff5fd2").lerp(accent, 0.18)
		"factory_air_rig":
			return Color("ff8f57").lerp(trim, 0.16)
		"sketch_mural_towers":
			return Color("f5f7fc").lerp(horizon, 0.20)
		"metro_signal_tunnel":
			return Color("57e3ff").lerp(Color("8cb6ff"), 0.18)
		"finale_skyline_stage":
			return Color("ffc857").lerp(horizon, 0.14)
		_:
			return accent.lerp(trim, 0.18)


func _course_broadcast_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "crowd_wave",
			"zone_id": 1,
			"stage_position": 1,
			"prop_count": MIN_PARKOUR_COURSE_BROADCAST_PROPS,
			"spectator_count": 12,
			"sign_count": 4,
			"drone_count": 1,
			"crew_count": 3,
			"checkpoint": false,
			"fakeout": false,
			"medal_focus": false,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var zone_id := int(stage.get("zone_id", 1))
	var stage_position := _positive_index(stage_id - 1, ZONE_STAGE_COUNT) + 1
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var pattern := str(stage.get("setpiece_pattern_id", "rhythm_flag"))
	var intensity := clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var checkpoint := bool(stage.get("checkpoint", false)) or pattern == "recovery_arrow"
	var fakeout := pack == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0 or pattern == "fake_finish_tape"
	var medal_focus := stage_position >= ZONE_STAGE_COUNT - 3 or pattern == "medal_clock"
	var seed: int = abs(("%s|%s|%s|broadcast" % [pack, pattern, str(stage.get("theme_id", ""))]).hash()) + stage_id * 43 + zone_id * 67
	var family := _course_broadcast_family(stage_position, pack, pattern, checkpoint, fakeout, medal_focus, seed)
	var danger := _route_danger_level(stage)
	var prop_count := clampi(MIN_PARKOUR_COURSE_BROADCAST_PROPS + intensity + danger + (2 if fakeout or checkpoint else 0), MIN_PARKOUR_COURSE_BROADCAST_PROPS, 24)
	var spectator_count := clampi(10 + prop_count + zone_id % 5 + (5 if family in ["crowd_wave", "medal_jury", "checkpoint_marshals"] else 0), 10, 42)
	var sign_count := clampi(3 + intensity + (2 if family in ["fakeout_signage", "medal_jury"] else 0), 3, 9)
	var drone_count := clampi(1 + (2 if family == "camera_drone" else 0) + int(ceil(float(intensity) / 4.0)), 1, 5)
	var crew_count := clampi(2 + danger + (2 if family in ["safety_crew", "checkpoint_marshals"] else 0), 2, 10)
	return {
		"family": family,
		"zone_id": zone_id,
		"stage_position": stage_position,
		"pack": pack,
		"pattern": pattern,
		"prop_count": prop_count,
		"spectator_count": spectator_count,
		"sign_count": sign_count,
		"drone_count": drone_count,
		"crew_count": crew_count,
		"checkpoint": checkpoint,
		"fakeout": fakeout,
		"medal_focus": medal_focus,
		"atlas_seed": seed,
		"intensity": intensity,
		"danger": danger,
	}


func _course_broadcast_family(stage_position: int, pack: String, pattern: String, checkpoint: bool, fakeout: bool, medal_focus: bool, seed: int) -> String:
	var showcase_family_by_position := {
		1: "crowd_wave",
		4: "camera_drone",
		7: "safety_crew",
		10: "medal_jury",
		13: "checkpoint_marshals",
		16: "fakeout_signage",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if fakeout:
		return "fakeout_signage"
	if checkpoint:
		return "checkpoint_marshals"
	if medal_focus:
		return "medal_jury"
	if pack in ["swing_bar", "timed_drop"] or pattern == "camera_sweep":
		return "camera_drone"
	if pack in ["bounce_box", "narrow_step"]:
		return "safety_crew"
	return str(COURSE_BROADCAST_FAMILIES[_positive_index(seed + stage_position, COURSE_BROADCAST_FAMILIES.size())])


func _medal_pace_ghost_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "bronze_shadow",
			"zone_id": 1,
			"stage_position": 1,
			"pace_node_count": MIN_PARKOUR_MEDAL_PACE_GHOST_NODES,
			"ghost_count": 2,
			"ghost_nodes": MIN_PARKOUR_MEDAL_PACE_GHOST_NODES * 2,
			"split_markers": 3,
			"checkpoint": false,
			"fakeout": false,
			"medal_focus": false,
			"medal_tier": 1,
			"danger": 1,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var zone_id := int(stage.get("zone_id", 1))
	var stage_position := _positive_index(stage_id - 1, ZONE_STAGE_COUNT) + 1
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var pattern := str(stage.get("setpiece_pattern_id", "rhythm_flag"))
	var intensity := clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var checkpoint := bool(stage.get("checkpoint", false)) or pattern == "recovery_arrow"
	var fakeout := pack == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0 or pattern == "fake_finish_tape"
	var medal_targets: Array = stage.get("medal_targets", [0, 0, 0])
	var medal_tier := clampi(medal_targets.size(), 1, 3)
	var medal_focus := stage_position >= ZONE_STAGE_COUNT - 3 or pattern == "medal_clock" or stage_id % 9 == 0
	var danger := _route_danger_level(stage)
	var seed: int = abs(("%s|%s|%s|medal_pace" % [pack, pattern, str(stage.get("theme_id", ""))]).hash()) + stage_id * 59 + zone_id * 71
	var family := _medal_pace_ghost_family(stage_position, pack, pattern, checkpoint, fakeout, medal_focus, danger, seed)
	var pace_node_count := clampi(MIN_PARKOUR_MEDAL_PACE_GHOST_NODES + int(ceil(float(intensity) / 2.0)) + (1 if danger >= 4 else 0), MIN_PARKOUR_MEDAL_PACE_GHOST_NODES, 16)
	if family in ["gold_sprint", "danger_pacer", "fakeout_decoy"]:
		pace_node_count += 2
	if family == "checkpoint_echo":
		pace_node_count += 1
	pace_node_count = clampi(pace_node_count, MIN_PARKOUR_MEDAL_PACE_GHOST_NODES, 16)
	var ghost_count := clampi(2 + medal_tier + (1 if family in ["silver_split", "gold_sprint"] else 0) + (1 if fakeout or checkpoint else 0), 2, 7)
	var split_markers := clampi(3 + intensity + medal_tier + (2 if family == "silver_split" else 0) + (1 if medal_focus else 0), 3, 10)
	return {
		"family": family,
		"zone_id": zone_id,
		"stage_position": stage_position,
		"pack": pack,
		"pattern": pattern,
		"pace_node_count": pace_node_count,
		"ghost_count": ghost_count,
		"ghost_nodes": pace_node_count * ghost_count,
		"split_markers": split_markers,
		"checkpoint": checkpoint,
		"fakeout": fakeout,
		"medal_focus": medal_focus,
		"medal_tier": medal_tier,
		"danger": danger,
		"atlas_seed": seed,
		"intensity": intensity,
	}


func _medal_pace_ghost_family(stage_position: int, pack: String, pattern: String, checkpoint: bool, fakeout: bool, medal_focus: bool, danger: int, seed: int) -> String:
	var showcase_family_by_position := {
		1: "bronze_shadow",
		4: "silver_split",
		7: "gold_sprint",
		10: "checkpoint_echo",
		13: "fakeout_decoy",
		16: "danger_pacer",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if fakeout:
		return "fakeout_decoy"
	if checkpoint:
		return "checkpoint_echo"
	if medal_focus or pattern == "medal_clock":
		return "gold_sprint"
	if danger >= 5 or pack in ["timed_drop", "swing_bar"]:
		return "danger_pacer"
	if pattern == "camera_sweep" or pack == "narrow_step":
		return "silver_split"
	return str(MEDAL_PACE_GHOST_FAMILIES[_positive_index(seed + stage_position + danger, MEDAL_PACE_GHOST_FAMILIES.size())])


func _medal_pace_ghost_color(family: String, accent: Color, trim: Color, horizon: Color) -> Color:
	match family:
		"silver_split":
			return Color("d7e6ff").lerp(accent, 0.22)
		"gold_sprint":
			return Color("ffc857").lerp(horizon, 0.18)
		"checkpoint_echo":
			return Color("57e3ff").lerp(accent, 0.12)
		"fakeout_decoy":
			return Color("ff6b57").lerp(trim, 0.20)
		"danger_pacer":
			return Color("b8ff65").lerp(Color("ff6b57"), 0.18)
		_:
			return Color("b58255").lerp(trim, 0.12)


func _stunt_camera_replay_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "drone_follow",
			"zone_id": 1,
			"stage_position": 1,
			"camera_nodes": MIN_PARKOUR_STUNT_CAMERA_NODES,
			"replay_frames": 3,
			"drone_count": 2,
			"lens_count": 3,
			"checkpoint": false,
			"fakeout": false,
			"medal_focus": false,
			"danger": 1,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var zone_id := int(stage.get("zone_id", 1))
	var stage_position := _positive_index(stage_id - 1, ZONE_STAGE_COUNT) + 1
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var pattern := str(stage.get("setpiece_pattern_id", "rhythm_flag"))
	var intensity := clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var checkpoint := bool(stage.get("checkpoint", false)) or pattern == "recovery_arrow"
	var fakeout := pack == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0 or pattern == "fake_finish_tape"
	var medal_focus := stage_position >= ZONE_STAGE_COUNT - 3 or pattern == "medal_clock" or stage_id % 9 == 0
	var danger := _route_danger_level(stage)
	var seed: int = abs(("%s|%s|%s|camera_replay" % [pack, pattern, str(stage.get("theme_id", ""))]).hash()) + stage_id * 67 + zone_id * 83
	var family := _stunt_camera_replay_family(stage_position, pack, pattern, checkpoint, fakeout, medal_focus, danger, seed)
	var replay_frames := clampi(3 + intensity + (1 if checkpoint else 0) + (2 if fakeout else 0) + (1 if medal_focus else 0), 3, 14)
	var drone_count := clampi(2 + int(ceil(float(intensity) / 3.0)) + (2 if family == "drone_follow" else 0) + (1 if family == "danger_zoom" else 0), 2, 6)
	var lens_count := clampi(3 + danger + (2 if family in ["checkpoint_lens", "medal_chrono"] else 0), 3, 11)
	return {
		"family": family,
		"zone_id": zone_id,
		"stage_position": stage_position,
		"pack": pack,
		"pattern": pattern,
		"camera_nodes": replay_frames + drone_count + lens_count,
		"replay_frames": replay_frames,
		"drone_count": drone_count,
		"lens_count": lens_count,
		"checkpoint": checkpoint,
		"fakeout": fakeout,
		"medal_focus": medal_focus,
		"danger": danger,
		"atlas_seed": seed,
		"intensity": intensity,
	}


func _stunt_camera_replay_family(stage_position: int, pack: String, pattern: String, checkpoint: bool, fakeout: bool, medal_focus: bool, danger: int, seed: int) -> String:
	var showcase_family_by_position := {
		1: "drone_follow",
		4: "slowmo_panel",
		7: "checkpoint_lens",
		10: "fakeout_rewind",
		13: "medal_chrono",
		16: "danger_zoom",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if fakeout:
		return "fakeout_rewind"
	if checkpoint:
		return "checkpoint_lens"
	if medal_focus or pattern == "medal_clock":
		return "medal_chrono"
	if danger >= 5 or pack in ["timed_drop", "swing_bar"]:
		return "danger_zoom"
	if pattern == "camera_sweep" or pack in ["bounce_box", "narrow_step"]:
		return "drone_follow"
	return str(STUNT_CAMERA_REPLAY_FAMILIES[_positive_index(seed + stage_position + danger, STUNT_CAMERA_REPLAY_FAMILIES.size())])


func _stunt_camera_replay_color(family: String, accent: Color, trim: Color, horizon: Color) -> Color:
	match family:
		"slowmo_panel":
			return Color("57e3ff").lerp(accent, 0.18)
		"checkpoint_lens":
			return Color("ffc857").lerp(horizon, 0.18)
		"fakeout_rewind":
			return Color("ff5fd2").lerp(Color("ff6b57"), 0.20)
		"medal_chrono":
			return Color("ffc857").lerp(Color("f5f7fc"), 0.18)
		"danger_zoom":
			return Color("ff6b57").lerp(trim, 0.16)
		_:
			return accent.lerp(Color("f5f7fc"), 0.14)


func _course_machinery_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "swing_crane",
			"zone_id": 1,
			"stage_position": 1,
			"machinery_nodes": MIN_PARKOUR_COURSE_MACHINERY_NODES,
			"rig_count": 3,
			"rotor_count": 2,
			"crane_count": 2,
			"beam_count": 4,
			"checkpoint": false,
			"fakeout": false,
			"medal_focus": false,
			"danger": 1,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var zone_id := int(stage.get("zone_id", 1))
	var stage_position := _positive_index(stage_id - 1, ZONE_STAGE_COUNT) + 1
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var pattern := str(stage.get("setpiece_pattern_id", "rhythm_flag"))
	var intensity := clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var checkpoint := bool(stage.get("checkpoint", false)) or pattern == "recovery_arrow"
	var fakeout := pack == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0 or pattern == "fake_finish_tape"
	var medal_focus := stage_position >= ZONE_STAGE_COUNT - 3 or pattern == "medal_clock" or stage_id % 9 == 0
	var danger := _route_danger_level(stage)
	var seed: int = abs(("%s|%s|%s|course_machinery" % [pack, pattern, str(stage.get("theme_id", ""))]).hash()) + stage_id * 73 + zone_id * 97
	var family := _course_machinery_family(stage_position, pack, pattern, checkpoint, fakeout, medal_focus, danger, seed)
	var rig_count := clampi(3 + intensity + (1 if danger >= 4 else 0) + (1 if fakeout or medal_focus else 0), 3, 12)
	var rotor_count := clampi(1 + int(ceil(float(intensity) / 2.0)) + (2 if family in ["rotor_bar", "medal_laser"] else 0), 1, 8)
	var crane_count := clampi(1 + int(ceil(float(danger) / 2.0)) + (2 if family == "swing_crane" else 0), 1, 7)
	var beam_count := clampi(3 + danger + (2 if family in ["fakeout_gate", "medal_laser"] else 0), 3, 12)
	var node_count := clampi(MIN_PARKOUR_COURSE_MACHINERY_NODES + rig_count + rotor_count + crane_count + beam_count, MIN_PARKOUR_COURSE_MACHINERY_NODES, 42)
	return {
		"family": family,
		"zone_id": zone_id,
		"stage_position": stage_position,
		"pack": pack,
		"pattern": pattern,
		"machinery_nodes": node_count,
		"rig_count": rig_count,
		"rotor_count": rotor_count,
		"crane_count": crane_count,
		"beam_count": beam_count,
		"checkpoint": checkpoint,
		"fakeout": fakeout,
		"medal_focus": medal_focus,
		"danger": danger,
		"atlas_seed": seed,
		"intensity": intensity,
	}


func _course_machinery_family(stage_position: int, pack: String, pattern: String, checkpoint: bool, fakeout: bool, medal_focus: bool, danger: int, seed: int) -> String:
	var showcase_family_by_position := {
		1: "swing_crane",
		4: "rotor_bar",
		7: "safety_net",
		10: "bounce_lift",
		13: "fakeout_gate",
		16: "medal_laser",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if fakeout:
		return "fakeout_gate"
	if medal_focus or pattern == "medal_clock":
		return "medal_laser"
	if checkpoint:
		return "safety_net"
	if pack == "bounce_box":
		return "bounce_lift"
	if pack in ["swing_bar", "timed_drop"] or danger >= 5:
		return "rotor_bar"
	if pattern in ["camera_sweep", "prop_chain"]:
		return "swing_crane"
	return str(COURSE_MACHINERY_FAMILIES[_positive_index(seed + stage_position + danger, COURSE_MACHINERY_FAMILIES.size())])


func _course_machinery_color(family: String, accent: Color, trim: Color, horizon: Color) -> Color:
	match family:
		"rotor_bar":
			return Color("ff6b57").lerp(accent, 0.16)
		"safety_net":
			return Color("57e3ff").lerp(horizon, 0.12)
		"bounce_lift":
			return Color("b8ff65").lerp(trim, 0.18)
		"fakeout_gate":
			return Color("ff5fd2").lerp(Color("ff6b57"), 0.20)
		"medal_laser":
			return Color("ffc857").lerp(Color("f5f7fc"), 0.14)
		_:
			return trim.lerp(accent, 0.24)


func _draw_course_machinery_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color, ground: Color) -> void:
	if stage.is_empty():
		return
	var profile := _course_machinery_profile(stage)
	var family := str(profile.get("family", "swing_crane"))
	var rig_count := clampi(int(profile.get("rig_count", 3)), 3, 12)
	var rotor_count := clampi(int(profile.get("rotor_count", 1)), 1, 8)
	var crane_count := clampi(int(profile.get("crane_count", 1)), 1, 7)
	var beam_count := clampi(int(profile.get("beam_count", 3)), 3, 12)
	var danger := clampi(int(profile.get("danger", 1)), 1, 6)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _course_machinery_color(family, accent, trim, horizon)
	var phase := ambient_phase * (0.90 + float(intensity) * 0.07)
	var focus_x := player_pos.x if mode == "play" else 180.0 + float(int(profile.get("stage_position", 1))) * 35.0
	var focus_ratio := clampf((focus_x - 80.0) / 1120.0, 0.0, 1.0)
	for rig in range(rig_count):
		var ratio := float(rig + 1) / float(rig_count + 1)
		var x := lerpf(96.0, 1184.0, fposmod(ratio + focus_ratio * 0.08, 1.0))
		var y := 360.0 + sin(phase + float(rig) * 0.77) * 24.0 + float(rig % 3) * 26.0
		var mast_top := Vector2(x, y - 124.0 - float(intensity) * 5.0)
		var mast_bottom := Vector2(x, 588.0)
		var machine_alpha := 0.13 + float(danger) * 0.014
		draw_line(mast_top + Vector2(7.0, 7.0), mast_bottom + Vector2(7.0, 7.0), Color("10141f", 0.16), 7.0)
		draw_line(mast_top, mast_bottom, Color(primary.r, primary.g, primary.b, machine_alpha), 4.2)
		draw_rect(Rect2(x - 18.0, 574.0, 36.0, 18.0), Color(ground.r, ground.g, ground.b, 0.80))
		draw_rect(Rect2(x - 18.0, 574.0, 36.0, 18.0), Color(primary.r, primary.g, primary.b, machine_alpha), false, 2.0)
		var arm_angle := sin(phase * 1.35 + float(rig)) * (0.34 + float(danger) * 0.018)
		var arm_len := 74.0 + float((seed + rig * 13) % 48)
		var arm_end := mast_top + Vector2(cos(arm_angle), sin(arm_angle)) * arm_len
		draw_line(mast_top, arm_end, Color(primary.r, primary.g, primary.b, machine_alpha * 1.35), 4.0)
		draw_line(mast_top + Vector2(0.0, 13.0), arm_end + Vector2(0.0, 13.0), Color(trim.r, trim.g, trim.b, machine_alpha * 0.72), 2.0)
		draw_circle(mast_top, 9.0, Color(primary.r, primary.g, primary.b, machine_alpha * 1.4))
		if rig < crane_count or family == "swing_crane":
			var hook := arm_end + Vector2(0.0, 42.0 + sin(phase * 1.7 + float(rig)) * 8.0)
			draw_line(arm_end, hook, Color(primary.r, primary.g, primary.b, machine_alpha * 0.72), 2.0)
			draw_arc(hook + Vector2(0.0, 5.0), 11.0, -PI * 0.12, PI * 1.12, 16, Color(trim.r, trim.g, trim.b, machine_alpha * 1.2), 2.0)
		if family == "safety_net" or bool(profile.get("checkpoint", false)):
			var net_rect := Rect2(x - 52.0, y + 58.0, 104.0, 38.0)
			draw_rect(net_rect, Color("57e3ff", 0.040 + machine_alpha * 0.18))
			for net_line in range(5):
				var nx := net_rect.position.x + float(net_line) * net_rect.size.x / 4.0
				draw_line(Vector2(nx, net_rect.position.y), Vector2(nx - 16.0, net_rect.end.y), Color("f5f7fc", 0.055 + machine_alpha * 0.32), 1.1)
			for net_row in range(3):
				var ny := net_rect.position.y + float(net_row + 1) * net_rect.size.y / 4.0
				draw_line(Vector2(net_rect.position.x, ny), Vector2(net_rect.end.x, ny + sin(phase + rig) * 3.0), Color(primary.r, primary.g, primary.b, machine_alpha * 0.46), 1.1)
		if family == "fakeout_gate" or bool(profile.get("fakeout", false)):
			var gate_rect := Rect2(x - 34.0, y + 6.0, 68.0, 52.0)
			draw_rect(gate_rect, Color("ff5fd2", 0.050 + machine_alpha * 0.20))
			draw_rect(gate_rect, Color("ff6b57", machine_alpha * 0.88), false, 2.2)
			draw_line(gate_rect.position + Vector2(6.0, 6.0), gate_rect.end - Vector2(6.0, 6.0), Color("ff5fd2", machine_alpha), 2.0)
			draw_line(Vector2(gate_rect.position.x + 6.0, gate_rect.end.y - 6.0), Vector2(gate_rect.end.x - 6.0, gate_rect.position.y + 6.0), Color("ff6b57", machine_alpha), 2.0)
		if production_atlas != null and rig % 3 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_positive_index(seed + rig * 17, 140),
				Rect2(mast_top.x - 19.0, mast_top.y - 44.0, 38.0, 38.0),
				Color(1.0, 1.0, 1.0, 0.12 + machine_alpha * 0.40)
			)

	for rotor in range(rotor_count):
		var ratio := float(rotor + 1) / float(rotor_count + 1)
		var center := Vector2(lerpf(130.0, 1150.0, ratio), 260.0 + sin(phase * 1.6 + float(rotor)) * 40.0)
		var radius := 28.0 + float((seed + rotor * 11) % 20) + float(danger) * 2.0
		var rotor_alpha := 0.09 + float(intensity) * 0.014
		for blade in range(4):
			var angle := phase * (2.8 + float(danger) * 0.12) + float(blade) * PI * 0.5 + float(rotor) * 0.2
			var tip := center + Vector2(cos(angle), sin(angle)) * radius
			draw_line(center, tip, Color(primary.r, primary.g, primary.b, rotor_alpha * 1.6), 3.0)
			draw_circle(tip, 3.5, Color(trim.r, trim.g, trim.b, rotor_alpha * 1.8))
		draw_circle(center, 8.0, Color(primary.r, primary.g, primary.b, rotor_alpha * 2.0))
		if family == "rotor_bar" or family == "medal_laser":
			draw_arc(center, radius + 9.0, 0.0, TAU, 28, Color(primary.r, primary.g, primary.b, rotor_alpha), 2.0)

	for beam in range(beam_count):
		var ratio := float(beam) / maxf(float(beam_count - 1), 1.0)
		var x := lerpf(100.0, 1180.0, ratio)
		var y := 302.0 + float(beam % 4) * 48.0 + sin(phase + float(beam) * 0.61) * 10.0
		var beam_alpha := 0.045 + float(danger) * 0.010
		if family == "medal_laser" or bool(profile.get("medal_focus", false)):
			draw_line(Vector2(x - 46.0, y), Vector2(x + 46.0, y + sin(phase + beam) * 14.0), Color("ffc857", beam_alpha * 2.2), 2.6)
			PremiumCanvas.draw_premium_coin(self, Vector2(x, y - 18.0), 5.5, Color("ffc857", beam_alpha * 6.0), Color(1.0, 1.0, 1.0, beam_alpha * 3.0), ambient_phase + beam)
		elif family == "bounce_lift":
			var lift_rect := Rect2(x - 32.0, y + 22.0, 64.0, 14.0)
			draw_rect(lift_rect, Color("b8ff65", beam_alpha * 2.0))
			draw_line(lift_rect.position + Vector2(8.0, 0.0), lift_rect.position + Vector2(18.0, -34.0 - sin(phase + beam) * 12.0), Color("b8ff65", beam_alpha * 1.8), 2.0)
			draw_line(lift_rect.end - Vector2(8.0, lift_rect.size.y), lift_rect.end - Vector2(18.0, 34.0 + sin(phase + beam) * 12.0), Color(trim.r, trim.g, trim.b, beam_alpha * 1.4), 1.8)
		else:
			draw_line(Vector2(x - 36.0, y), Vector2(x + 36.0, y + sin(phase + beam) * 8.0), Color(primary.r, primary.g, primary.b, beam_alpha), 2.0)


func _draw_stunt_camera_replay_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var profile := _stunt_camera_replay_profile(stage)
	var family := str(profile.get("family", "drone_follow"))
	var replay_frames := clampi(int(profile.get("replay_frames", 3)), 3, 14)
	var drone_count := clampi(int(profile.get("drone_count", 2)), 2, 6)
	var lens_count := clampi(int(profile.get("lens_count", 3)), 3, 11)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var danger := clampi(int(profile.get("danger", 1)), 1, 6)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _stunt_camera_replay_color(family, accent, trim, horizon)
	var live_focus := player_pos.x if mode == "play" else 240.0 + float(int(profile.get("stage_position", 1))) * 28.0
	var focus_ratio := clampf((live_focus - 80.0) / 1120.0, 0.0, 1.0)
	var phase := ambient_phase * (0.84 + float(intensity) * 0.06)
	var strip_rect := Rect2(82.0, 94.0, 1116.0, 54.0)
	draw_rect(strip_rect, Color("10141f", 0.14))
	draw_rect(strip_rect, Color(primary.r, primary.g, primary.b, 0.12), false, 2.0)
	draw_line(strip_rect.position + Vector2(0.0, strip_rect.size.y * 0.5), strip_rect.end - Vector2(0.0, strip_rect.size.y * 0.5), Color(primary.r, primary.g, primary.b, 0.16), 2.0)
	draw_rect(Rect2(strip_rect.position.x, strip_rect.end.y - 4.0, strip_rect.size.x * focus_ratio, 4.0), Color(horizon.r, horizon.g, horizon.b, 0.24))

	for frame in range(replay_frames):
		var ratio := float(frame + 1) / float(replay_frames + 1)
		var x := lerpf(118.0, 1156.0, ratio)
		var y := 106.0 + sin(phase + float(frame) * 0.72) * 5.0
		var frame_rect := Rect2(x - 24.0, y, 48.0, 30.0)
		var frame_alpha := 0.070 + ratio * 0.030 + float(danger) * 0.006
		draw_rect(frame_rect, Color(primary.r, primary.g, primary.b, frame_alpha))
		draw_rect(frame_rect, Color(trim.r, trim.g, trim.b, frame_alpha * 1.5), false, 1.5)
		if family == "slowmo_panel" or (family == "danger_zoom" and frame % 2 == 0):
			draw_line(frame_rect.position + Vector2(6.0, frame_rect.size.y * 0.5), frame_rect.end - Vector2(6.0, frame_rect.size.y * 0.5), Color("f5f7fc", frame_alpha * 1.35), 1.4)
		if production_atlas != null and frame % 3 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_positive_index(seed + frame * 11, 140),
				frame_rect.grow(-8.0),
				Color(1.0, 1.0, 1.0, 0.10 + frame_alpha)
			)

	for drone in range(drone_count):
		var ratio := float(drone + 1) / float(drone_count + 1)
		var x := lerpf(130.0, 1130.0, fposmod(ratio + focus_ratio * 0.14, 1.0))
		var y := 178.0 + sin(phase * 1.4 + float(drone)) * 22.0 + float(drone % 2) * 16.0
		var drone_center := Vector2(x, y)
		var drone_alpha := 0.16 + float(intensity) * 0.018
		draw_line(drone_center + Vector2(-32.0, -8.0), drone_center + Vector2(32.0, -8.0), Color(primary.r, primary.g, primary.b, drone_alpha), 2.2)
		draw_line(drone_center + Vector2(-24.0, 8.0), drone_center + Vector2(24.0, 8.0), Color(trim.r, trim.g, trim.b, drone_alpha * 0.78), 1.8)
		draw_circle(drone_center, 8.0, Color(primary.r, primary.g, primary.b, drone_alpha * 1.2))
		for prop in [-1, 1]:
			draw_arc(drone_center + Vector2(float(prop) * 38.0, -8.0), 10.0 + sin(phase + drone) * 2.0, 0.0, TAU, 16, Color(primary.r, primary.g, primary.b, drone_alpha * 0.62), 1.6)
		if family == "drone_follow" or family == "danger_zoom":
			draw_line(drone_center + Vector2(0.0, 10.0), Vector2(clampf(live_focus, 120.0, 1160.0), 524.0), Color(primary.r, primary.g, primary.b, 0.045 + float(danger) * 0.006), 1.2)

	for lens in range(lens_count):
		var ratio := float(lens) / maxf(float(lens_count - 1), 1.0)
		var x := lerpf(106.0, 1174.0, ratio)
		var y := 252.0 + sin(phase + float(lens) * 0.55) * 18.0
		var radius := 18.0 + float((seed + lens * 7) % 18) + float(danger) * 2.0
		var lens_color := primary
		var alpha := 0.060 + float(intensity) * 0.010
		match family:
			"checkpoint_lens":
				lens_color = horizon
				if lens % 2 == 0:
					draw_rect(Rect2(x - radius * 0.72, y - 4.0, radius * 1.44, 8.0), Color(lens_color.r, lens_color.g, lens_color.b, alpha * 1.5))
			"fakeout_rewind":
				lens_color = Color("ff5fd2")
				draw_line(Vector2(x - radius, y - radius * 0.45), Vector2(x + radius, y + radius * 0.45), Color("ff6b57", alpha * 1.8), 2.0)
				draw_line(Vector2(x + radius, y - radius * 0.45), Vector2(x - radius, y + radius * 0.45), Color("ff5fd2", alpha * 1.5), 1.7)
			"medal_chrono":
				lens_color = Color("ffc857")
				if lens % 3 == 0:
					PremiumCanvas.draw_premium_coin(self, Vector2(x, y - radius * 0.42), 5.5, Color("ffc857", alpha * 4.2), Color(1.0, 1.0, 1.0, alpha * 2.3), ambient_phase + lens)
			"danger_zoom":
				lens_color = Color("ff6b57")
				draw_rect(Rect2(x - radius * 0.50, y - radius * 0.50, radius, radius), Color(lens_color.r, lens_color.g, lens_color.b, alpha * 0.56), false, 2.2)
		draw_arc(Vector2(x, y), radius, -PI * 0.22, PI * 1.22, 24, Color(lens_color.r, lens_color.g, lens_color.b, alpha * 1.8), 2.0)
		draw_arc(Vector2(x, y), radius + 8.0, PI * 0.26, PI * 1.74, 18, Color(trim.r, trim.g, trim.b, alpha), 1.5)


func _course_broadcast_color(family: String, accent: Color, trim: Color, horizon: Color) -> Color:
	match family:
		"camera_drone":
			return accent.lightened(0.08)
		"safety_crew":
			return Color("b8ff65").lerp(trim, 0.18)
		"medal_jury":
			return Color("ffc857").lerp(horizon, 0.16)
		"fakeout_signage":
			return Color("ff6b57").lerp(trim, 0.12)
		"checkpoint_marshals":
			return Color("57e3ff").lerp(horizon, 0.16)
		_:
			return trim


func _fail_impact_family_color(family: String, accent: Color, trim: Color, horizon: Color) -> Color:
	match family:
		"sign_slap":
			return trim
		"foam_crash":
			return Color("b8ff65")
		"glass_ping":
			return Color("57e3ff")
		"checkpoint_rewind":
			return Color("ffc857")
		"fakeout_snap":
			return Color("ff5fd2")
		_:
			return Color("ff6b57") if family == "dust_plume" else accent


func _draw_finish_festival_gate(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var profile := _finish_festival_profile(stage)
	var family := str(profile.get("family", "medal_arch"))
	var gate_count := maxi(MIN_PARKOUR_FINISH_GATES, int(profile.get("gate_count", MIN_PARKOUR_FINISH_GATES)))
	var medal_tier := clampi(int(profile.get("medal_tier", 1)), 1, 3)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var finish_color := accent
	if family == "fakeout_tape":
		finish_color = Color("ff5fd2")
	elif family == "checkpoint_crowd":
		finish_color = Color("ffc857")
	elif family == "skyline_podium":
		finish_color = horizon
	var pole_top := Vector2(finish_x, 330.0)
	var pole_bottom := Vector2(finish_x, 604.0)
	PremiumCanvas.draw_radial_glow(self, Vector2(finish_x + 38.0, 462.0), 126.0, Color(finish_color.r, finish_color.g, finish_color.b, 0.14), 6)
	draw_line(pole_top + Vector2(7.0, 8.0), pole_bottom + Vector2(7.0, 8.0), Color(0.0, 0.0, 0.0, 0.24), 13.0)
	draw_line(pole_top, pole_bottom, Color(finish_color.r, finish_color.g, finish_color.b, 0.92), 10.0)
	for gate in range(gate_count):
		var ratio := float(gate) / maxf(float(gate_count - 1), 1.0)
		var x := finish_x - 370.0 + ratio * 330.0
		var y := 364.0 + sin(ambient_phase * 1.5 + gate) * 8.0 + ratio * 56.0
		var width := 54.0 + ratio * 64.0
		var height := 34.0 + ratio * 34.0
		_draw_finish_festival_banner(Vector2(x, y), width, height, family, finish_color, trim, horizon, seed + gate * 17, gate, medal_tier)
	var flag_rect := Rect2(finish_x + 12.0, 336.0, 92.0, 118.0)
	draw_rect(Rect2(flag_rect.position + Vector2(6.0, 8.0), flag_rect.size), Color(0.0, 0.0, 0.0, 0.16))
	draw_rect(flag_rect, Color(0.05, 0.07, 0.12, 0.60))
	draw_rect(flag_rect, Color(finish_color.r, finish_color.g, finish_color.b, 0.42), false, 3.0)
	for stripe in range(5):
		var stripe_color := trim if stripe % 2 == 0 else Color("f5f7fc")
		if family == "fakeout_tape" and stripe % 2 == 1:
			stripe_color = Color("ff6b57")
		draw_rect(Rect2(flag_rect.position.x + 10.0, flag_rect.position.y + 10.0 + stripe * 20.0, flag_rect.size.x - 20.0, 10.0), Color(stripe_color.r, stripe_color.g, stripe_color.b, 0.58))
	for medal in range(medal_tier):
		var medal_center := flag_rect.position + Vector2(24.0 + float(medal) * 22.0, 96.0)
		PremiumCanvas.draw_premium_coin(self, medal_center, 8.0, Color("ffc857", 0.68), Color(1.0, 1.0, 1.0, 0.42), ambient_phase + medal)
	if production_atlas != null:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_positive_index(seed + medal_tier * 11, 140),
			Rect2(flag_rect.position.x + 22.0, flag_rect.position.y + 34.0, 48.0, 48.0),
			Color(1.0, 1.0, 1.0, 0.36)
		)
	if family == "camera_flash" or family == "stunt_lights":
		for flash in range(4):
			var flash_pos := Vector2(finish_x - 250.0 + float(flash) * 82.0, 320.0 + sin(ambient_phase + flash) * 12.0)
			PremiumCanvas.draw_star_sparkle(self, flash_pos, 10.0 + float(flash % 2) * 5.0, Color("f5f7fc", 0.22), ambient_phase + flash, 5)
	if family == "skyline_podium":
		for step in range(3):
			var step_rect := Rect2(finish_x - 98.0 + float(step) * 48.0, 604.0 - float(step) * 10.0, 46.0, 24.0 + float(step) * 8.0)
			draw_rect(step_rect, Color(horizon.r, horizon.g, horizon.b, 0.24 + float(step) * 0.06))
			draw_rect(step_rect, Color("10141f", 0.28), false, 1.6)


func _draw_finish_festival_banner(center: Vector2, width: float, height: float, family: String, finish_color: Color, trim: Color, horizon: Color, seed: int, index: int, medal_tier: int) -> void:
	var alpha := 0.12 + float(index % 4) * 0.035
	var rect := Rect2(center.x - width * 0.5, center.y - height * 0.5, width, height)
	draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rect, Color(0.05, 0.07, 0.12, 0.42 + alpha))
	draw_rect(rect, Color(finish_color.r, finish_color.g, finish_color.b, 0.24 + alpha), false, 2.0)
	match family:
		"medal_arch":
			for medal in range(medal_tier):
				PremiumCanvas.draw_premium_coin(self, rect.position + Vector2(16.0 + float(medal) * 16.0, rect.size.y * 0.52), 5.8, Color("ffc857", 0.55), Color(1.0, 1.0, 1.0, 0.35), ambient_phase + medal)
		"camera_flash":
			PremiumCanvas.draw_star_sparkle(self, rect.get_center(), 9.0 + float(index % 3) * 3.0, Color("f5f7fc", 0.28), ambient_phase + seed, 5)
		"checkpoint_crowd":
			for head in range(3):
				draw_circle(rect.position + Vector2(14.0 + float(head) * 17.0, rect.size.y * 0.46), 4.5, Color(horizon.r, horizon.g, horizon.b, 0.32))
				draw_rect(Rect2(rect.position.x + 10.0 + float(head) * 17.0, rect.position.y + rect.size.y * 0.54, 8.0, 10.0), Color(trim.r, trim.g, trim.b, 0.20))
		"fakeout_tape":
			draw_line(rect.position + Vector2(8.0, 8.0), rect.end - Vector2(8.0, 8.0), Color("ff6b57", 0.40), 3.0)
			draw_line(rect.position + Vector2(8.0, rect.size.y - 8.0), rect.position + Vector2(rect.size.x - 8.0, 8.0), Color("ff6b57", 0.30), 2.2)
		"skyline_podium":
			for bar in range(3):
				draw_rect(Rect2(rect.position.x + 12.0 + float(bar) * 16.0, rect.end.y - 10.0 - float(bar) * 8.0, 10.0, 10.0 + float(bar) * 8.0), Color(horizon.r, horizon.g, horizon.b, 0.26))
		"stunt_lights":
			for light in range(3):
				draw_circle(rect.position + Vector2(14.0 + float(light) * 17.0, rect.size.y * 0.46), 4.0 + float(light % 2), Color(trim.r, trim.g, trim.b, 0.32 + 0.08 * sin(ambient_phase + light)))
	if production_atlas != null and index % 2 == 0:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_positive_index(seed, 140),
			rect.grow(-12.0),
			Color(1.0, 1.0, 1.0, 0.18)
		)


func _draw_fail_gallery_postcards(accent: Color, trim: Color, horizon: Color) -> void:
	var gallery := _saved_array("fail_gallery")
	if gallery.is_empty():
		return
	for index in range(mini(gallery.size(), 4)):
		var clip: Dictionary = gallery[gallery.size() - 1 - index]
		var zone_id: int = int(clip.get("zone", 1))
		var style_hash: int = abs(str(clip.get("style", "dust")).hash())
		var impact_family := str(clip.get("impact_family", "dust_plume"))
		var impact_color := _fail_impact_family_color(impact_family, accent, trim, horizon)
		var impact_nodes := int(clip.get("impact_nodes", 0))
		var rect := Rect2(88.0 + float(index) * 278.0, 104.0 + float(index % 2) * 20.0 + sin(ambient_phase + index) * 3.0, 168.0, 96.0)
		var card_color := accent if index % 2 == 0 else trim
		draw_rect(Rect2(rect.position + Vector2(7.0, 8.0), rect.size), Color(0.0, 0.0, 0.0, 0.15))
		draw_rect(rect, Color(0.05, 0.07, 0.11, 0.62))
		draw_rect(rect, Color(card_color.r, card_color.g, card_color.b, 0.34), false, 2.0)
		PremiumCanvas.draw_radial_glow(self, rect.get_center(), 54.0, Color(horizon.r, horizon.g, horizon.b, 0.09), 4)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(zone_id * 23 + style_hash + index * 9) % 140,
			Rect2(rect.position.x + 14.0, rect.position.y + 14.0, 58.0, 58.0),
			Color(1.0, 1.0, 1.0, 0.34)
		)
		draw_line(rect.position + Vector2(84.0, 26.0), rect.position + Vector2(144.0, 26.0), Color(card_color.r, card_color.g, card_color.b, 0.22), 4.0)
		draw_line(rect.position + Vector2(84.0, 48.0), rect.position + Vector2(132.0, 48.0), Color(1.0, 1.0, 1.0, 0.16), 3.0)
		draw_rect(Rect2(rect.position.x + 84.0, rect.position.y + 63.0, 62.0, 9.0), Color(impact_color.r, impact_color.g, impact_color.b, 0.18))
		var pip_count := mini(6, int(ceil(float(maxi(impact_nodes, 1)) / 6.0)))
		for pip in range(pip_count):
			draw_circle(rect.position + Vector2(88.0 + float(pip) * 10.0, 84.0), 3.0, Color(impact_color.r, impact_color.g, impact_color.b, 0.28))


func _draw_training_milestone_ribbon(accent: Color, trim: Color, horizon: Color) -> void:
	var milestones := _saved_string_array("training_milestones")
	if milestones.is_empty():
		return
	for index in range(mini(milestones.size(), 5)):
		var milestone := str(milestones[milestones.size() - 1 - index])
		var seed: int = abs(milestone.hash())
		var rect := Rect2(930.0, 112.0 + float(index) * 58.0, 184.0, 38.0)
		var fill := Color("b8ff65") if index % 2 == 0 else accent
		draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
		draw_rect(rect, Color(0.04, 0.06, 0.10, 0.56))
		draw_rect(rect, Color(fill.r, fill.g, fill.b, 0.32), false, 2.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(seed + index * 23) % 140,
			Rect2(rect.position.x + 8.0, rect.position.y + 4.0, 30.0, 30.0),
			Color(1.0, 1.0, 1.0, 0.34)
		)
		var pulse := 0.5 + 0.5 * sin(ambient_phase * 1.8 + index)
		draw_line(rect.position + Vector2(52.0, 19.0), rect.position + Vector2(156.0, 19.0), Color(trim.r, trim.g, trim.b, 0.12 + pulse * 0.15), 4.0)
		PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(164.0, 10.0), 7.0, Color(horizon.r, horizon.g, horizon.b, 0.22), ambient_phase + index, 4)


func _draw_training_note_cards(accent: Color, trim: Color, horizon: Color) -> void:
	var notes := _saved_string_array("training_notes")
	if notes.is_empty():
		return
	for index in range(mini(notes.size(), 4)):
		var note_id := str(notes[notes.size() - 1 - index])
		var seed: int = abs(note_id.hash())
		var rect := Rect2(140.0 + float(index) * 238.0, 214.0, 174.0, 46.0)
		var fill := trim if index % 2 == 0 else accent
		draw_rect(Rect2(rect.position + Vector2(5.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
		draw_rect(rect, Color(0.04, 0.06, 0.10, 0.56))
		draw_rect(rect, Color(fill.r, fill.g, fill.b, 0.26), false, 2.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(seed + index * 41) % 140,
			Rect2(rect.position.x + 8.0, rect.position.y + 6.0, 34.0, 34.0),
			Color(1.0, 1.0, 1.0, 0.32)
		)
		draw_line(rect.position + Vector2(58.0, 19.0), rect.position + Vector2(144.0, 19.0), Color(horizon.r, horizon.g, horizon.b, 0.20), 4.0)
		draw_line(rect.position + Vector2(58.0, 32.0), rect.position + Vector2(124.0, 32.0), Color(1.0, 1.0, 1.0, 0.12), 3.0)


func _draw_story_arc_card(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var chapter_index: int = int(stage.get("story_chapter_index", 1))
	var seed: int = int(stage.get("story_card_icon_seed", chapter_index * 149))
	var rect := Rect2(42.0, 532.0, 300.0, 40.0)
	draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rect, Color(0.04, 0.06, 0.10, 0.58))
	draw_rect(rect, Color(horizon.r, horizon.g, horizon.b, 0.28), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 140,
		Rect2(rect.position.x + 7.0, rect.position.y + 5.0, 30.0, 30.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for marker in range(6):
		var filled := marker < clampi(chapter_index % 7, 1, 6)
		var x := rect.position.x + 54.0 + float(marker) * 34.0
		draw_arc(Vector2(x, rect.position.y + 20.0), 8.0, 0.0, TAU, 16, Color(accent.r, accent.g, accent.b, 0.36 if filled else 0.10), 2.4)
		draw_line(Vector2(x + 14.0, rect.position.y + 20.0), Vector2(x + 28.0, rect.position.y + 20.0), Color(trim.r, trim.g, trim.b, 0.18), 2.0)
	PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(278.0, 11.0), 7.0, Color(trim.r, trim.g, trim.b, 0.22), ambient_phase + chapter_index, 4)


func _draw_mastery_contract_card(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var difficulty: int = clampi(int(stage.get("mastery_difficulty", 2)), 1, 6)
	var slots: int = clampi(int(stage.get("mastery_meter_slots", 5)), 4, 6)
	var seed: int = int(stage.get("mastery_icon_seed", int(stage.get("stage_id", 1)) * 41))
	var pattern: String = str(stage.get("mastery_pattern_id", "medal_lane"))
	var rect := Rect2(360.0, 532.0, 300.0, 40.0)
	draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rect, Color(0.04, 0.06, 0.10, 0.58))
	draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.28), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 140,
		Rect2(rect.position.x + 7.0, rect.position.y + 5.0, 30.0, 30.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for beat in range(slots):
		var filled := beat < difficulty
		var center := rect.position + Vector2(56.0 + float(beat) * 36.0, 20.0)
		draw_arc(center, 8.0, 0.0, TAU, 16, Color(horizon.r, horizon.g, horizon.b, 0.36 if filled else 0.10), 2.4)
		draw_line(center + Vector2(12.0, 0.0), center + Vector2(24.0, 0.0), Color(accent.r, accent.g, accent.b, 0.18), 2.0)
		if pattern == "no_fall_ring" and filled:
			draw_arc(center, 13.0, -PI * 0.4, PI * 1.2, 18, Color(trim.r, trim.g, trim.b, 0.20), 1.8)
		elif pattern == "ghost_split" and filled:
			draw_line(center + Vector2(-4.0, -12.0), center + Vector2(4.0, 12.0), Color(trim.r, trim.g, trim.b, 0.24), 2.0)
	if pattern == "medal_lane":
		PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(278.0, 11.0), 7.0, Color(trim.r, trim.g, trim.b, 0.22), ambient_phase + difficulty, 4)


func _draw_progression_map_strip(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var progress_value: float = clampf(float(stage.get("progression_arc_progress", 0.0)), 0.0, 1.0)
	var seed: int = int(stage.get("progression_node_seed", int(stage.get("stage_id", 1)) * 59))
	var tier: int = clampi(int(stage.get("progression_node_tier", 1)), 1, 6)
	var pattern: String = str(stage.get("progression_pattern_id", "roof_steps"))
	var rect := Rect2(690.0, 532.0, 370.0, 40.0)
	draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rect, Color(0.04, 0.06, 0.10, 0.56))
	draw_rect(rect, Color(horizon.r, horizon.g, horizon.b, 0.26), false, 2.0)
	draw_line(rect.position + Vector2(22.0, 20.0), rect.position + Vector2(rect.size.x - 22.0, 20.0), Color(accent.r, accent.g, accent.b, 0.18), 4.0)
	for node in range(7):
		var ratio := float(node) / 6.0
		var center := rect.position + Vector2(22.0 + ratio * (rect.size.x - 44.0), 20.0)
		var reached := ratio <= progress_value
		draw_arc(center, 7.0, 0.0, TAU, 16, Color(trim.r, trim.g, trim.b, 0.34 if reached else 0.10), 2.2)
		if pattern == "medal_path" and reached:
			PremiumCanvas.draw_star_sparkle(self, center + Vector2(0.0, -11.0), 4.8, Color(trim.r, trim.g, trim.b, 0.20), ambient_phase + node, 4)
		elif pattern == "checkpoint_chain" and reached:
			draw_line(center + Vector2(-5.0, -10.0), center + Vector2(5.0, 10.0), Color(horizon.r, horizon.g, horizon.b, 0.20), 2.0)
	var active_x := rect.position.x + 22.0 + progress_value * (rect.size.x - 44.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 140,
		Rect2(active_x - 14.0, rect.position.y + 6.0, 28.0, 28.0),
		Color(1.0, 1.0, 1.0, 0.26 + float(tier) * 0.02)
	)


func _draw_route_danger_meter(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var danger := _route_danger_level(stage)
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var rect := Rect2(920.0, 332.0, 260.0, 42.0)
	var base_color := _hazard_family_color(pack, accent, trim, horizon)
	draw_rect(Rect2(rect.position + Vector2(5.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.13))
	draw_rect(rect, Color(0.04, 0.06, 0.10, 0.56))
	draw_rect(rect, Color(base_color.r, base_color.g, base_color.b, 0.30), false, 2.0)
	PremiumCanvas.draw_gloss_sweep(self, rect, Color(1.0, 1.0, 1.0, 0.055), ambient_phase, 116.0)
	for pip in range(6):
		var center := rect.position + Vector2(26.0 + float(pip) * 38.0, 21.0)
		var filled := pip < danger
		var pulse := 0.5 + 0.5 * sin(ambient_phase * 2.8 + float(pip))
		draw_circle(center, 8.0 if filled else 5.0, Color(base_color.r, base_color.g, base_color.b, (0.36 + pulse * 0.10) if filled else 0.12))
		if filled and pip >= 3:
			draw_arc(center, 14.0 + pulse * 3.0, -PI * 0.25, PI * 1.25, 20, Color(trim.r, trim.g, trim.b, 0.20), 2.0)
	if mode == "play" and near_miss_count > 0:
		for tick in range(mini(near_miss_count, 5)):
			var tick_x := rect.end.x - 28.0 - float(tick) * 13.0
			PremiumCanvas.draw_premium_coin(self, Vector2(tick_x, rect.position.y - 8.0), 5.0, Color("ffc857", 0.44), Color(1.0, 1.0, 1.0, 0.32), ambient_phase + tick)


func _draw_near_miss_feedback(accent: Color, trim: Color, horizon: Color) -> void:
	if near_miss_timer <= 0.0:
		return
	var t := clampf(near_miss_timer / 0.58, 0.0, 1.0)
	var color := _hazard_family_color(near_miss_kind, accent, trim, horizon)
	var center := near_miss_pos + Vector2(0.0, -12.0 - (1.0 - t) * 18.0)
	PremiumCanvas.draw_radial_glow(self, center, 86.0 + (1.0 - t) * 48.0, Color(color.r, color.g, color.b, 0.16 * t), 5)
	PremiumCanvas.draw_comic_burst(self, center, 28.0, 82.0 + (1.0 - t) * 42.0, Color("ffc857", 0.18 * t), 14, ambient_phase * 1.3)
	for shard in range(5):
		var angle := -PI * 0.78 + float(shard) * PI * 0.38
		var p0 := center + Vector2(cos(angle), sin(angle)) * 24.0
		var p1 := center + Vector2(cos(angle), sin(angle)) * (58.0 + (1.0 - t) * 34.0)
		draw_line(p0, p1, Color(color.r, color.g, color.b, 0.22 * t), 3.0)
	for pip in range(mini(near_miss_count, 4)):
		PremiumCanvas.draw_premium_coin(self, center + Vector2(-28.0 + float(pip) * 18.0, 26.0), 6.0, Color("ffc857", 0.58 * t), Color(1.0, 1.0, 1.0, 0.40 * t), ambient_phase + pip)


func _draw_player_contact_consequence_layer(accent: Color, trim: Color, horizon: Color) -> void:
	if near_miss_timer > 0.0:
		var near_t := clampf(near_miss_timer / 0.58, 0.0, 1.0)
		var lean := -1.0 if player_velocity.x >= 0.0 else 1.0
		var edge_center := near_miss_pos + Vector2(lean * (12.0 + (1.0 - near_t) * 14.0), -58.0)
		var hazard_color := _hazard_family_color(near_miss_kind, accent, trim, horizon)
		var body_top := edge_center + Vector2(lean * 8.0, -26.0)
		var body_bottom := edge_center - Vector2(lean * 8.0, -24.0)
		draw_line(body_top, body_bottom, Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.32 * near_t), 12.0)
		draw_circle(body_top + Vector2(lean * 5.0, -17.0), 12.0, Color(horizon.r, horizon.g, horizon.b, 0.34 * near_t))
		draw_line(edge_center + Vector2(-8.0, -14.0), edge_center + Vector2(-66.0, -34.0 - lean * 8.0), Color(trim.r, trim.g, trim.b, 0.30 * near_t), 5.0)
		draw_line(edge_center + Vector2(8.0, -12.0), edge_center + Vector2(64.0, -30.0 + lean * 8.0), Color(accent.r, accent.g, accent.b, 0.30 * near_t), 5.0)
		for foot in range(2):
			var foot_side := -1.0 if foot == 0 else 1.0
			var foot_pos := edge_center + Vector2(foot_side * 18.0 + lean * 6.0, 31.0 + float(foot) * 5.0)
			draw_rect(Rect2(foot_pos.x - 15.0, foot_pos.y - 4.0, 30.0, 8.0), Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.26 * near_t))
			draw_line(foot_pos, foot_pos + Vector2(-lean * (34.0 + float(foot) * 8.0), 12.0), Color(horizon.r, horizon.g, horizon.b, 0.15 * near_t), 2.4)
		draw_arc(edge_center, 66.0 + (1.0 - near_t) * 24.0, -PI * 0.88, PI * 0.12, 26, Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.24 * near_t), 3.2)
		for balance_tick in range(mini(5, maxi(1, near_miss_count))):
			var tick_pos := edge_center + Vector2(-40.0 + float(balance_tick) * 20.0, 54.0 + sin(ambient_phase * 4.0 + balance_tick) * 4.0)
			draw_rect(Rect2(tick_pos.x - 5.0, tick_pos.y - 3.0, 10.0, 6.0), Color(trim.r, trim.g, trim.b, 0.28 * near_t))
	if fail_ghost_timer > 0.0 and fail_ghost_stage_id == current_stage_id:
		var fail_t := clampf(fail_ghost_timer, 0.0, 1.0)
		var impact := fail_ghost_pos + Vector2(0.0, -4.0)
		for tumble in range(5):
			var tumble_ratio := float(tumble) / 4.0
			var tumble_center := impact + Vector2(-92.0 + tumble_ratio * 106.0, -sin(tumble_ratio * PI) * 72.0)
			var tumble_angle := tumble_ratio * PI * 1.26
			var tumble_alpha := (0.18 + tumble_ratio * 0.035) * fail_t
			var axis := Vector2(cos(tumble_angle), sin(tumble_angle))
			var side := axis.orthogonal()
			draw_line(tumble_center - axis * 25.0, tumble_center + axis * 25.0, Color("ff6b57", tumble_alpha), 11.0)
			draw_circle(tumble_center - axis * 36.0, 11.0, Color(horizon.r, horizon.g, horizon.b, tumble_alpha))
			draw_line(tumble_center, tumble_center + side * 29.0, Color(trim.r, trim.g, trim.b, tumble_alpha), 4.0)
			draw_line(tumble_center, tumble_center - side * 27.0, Color(accent.r, accent.g, accent.b, tumble_alpha), 4.0)
		for crack in range(6):
			var crack_angle := PI * 0.04 + float(crack) * PI * 0.18
			var crack_start := impact + Vector2(cos(crack_angle), sin(crack_angle)) * 14.0
			var crack_end := impact + Vector2(cos(crack_angle), sin(crack_angle)) * (48.0 + float(crack % 3) * 16.0)
			draw_line(crack_start, crack_end, Color("ff6b57", 0.22 * fail_t), 2.8)
		draw_arc(impact, 52.0 + (1.0 - fail_t) * 38.0, PI * 0.04, PI * 0.96, 26, Color(horizon.r, horizon.g, horizon.b, 0.22 * fail_t), 4.0)
	if checkpoint_recovery_timer > 0.0:
		var recovery_t := clampf(checkpoint_recovery_timer / 0.82, 0.0, 1.0)
		var checkpoint_color := Color("ffc857") if checkpoint_recovery_kind == "activate" else Color("b8ff65")
		var source := checkpoint_recovery_pos + Vector2(0.0, -8.0)
		var apex := source + Vector2(76.0, -96.0 - (1.0 - recovery_t) * 22.0)
		draw_line(source, apex, Color(checkpoint_color.r, checkpoint_color.g, checkpoint_color.b, 0.20 * recovery_t), 4.0)
		draw_arc(source + Vector2(30.0, -16.0), 70.0 + (1.0 - recovery_t) * 24.0, -PI * 0.86, PI * 0.18, 28, Color(accent.r, accent.g, accent.b, 0.22 * recovery_t), 3.0)
		for rebound in range(3):
			var rebound_ratio := float(rebound + 1) / 3.0
			var rebound_center := source.lerp(apex, rebound_ratio) + Vector2(0.0, -sin(rebound_ratio * PI) * 24.0)
			var rebound_alpha := (0.12 + rebound_ratio * 0.08) * recovery_t
			draw_rect(Rect2(rebound_center.x - 14.0, rebound_center.y - 24.0, 28.0, 44.0), Color(checkpoint_color.r, checkpoint_color.g, checkpoint_color.b, rebound_alpha))
			draw_circle(rebound_center + Vector2(0.0, -33.0), 11.0, Color(horizon.r, horizon.g, horizon.b, rebound_alpha * 1.2))
			draw_line(rebound_center + Vector2(-10.0, -4.0), rebound_center + Vector2(-28.0, 20.0), Color(accent.r, accent.g, accent.b, rebound_alpha * 1.5), 3.0)
			draw_line(rebound_center + Vector2(10.0, -4.0), rebound_center + Vector2(30.0, 14.0), Color(trim.r, trim.g, trim.b, rebound_alpha * 1.5), 3.0)
		for checkpoint_tick in range(5):
			var tick_pos := source + Vector2(-36.0 + float(checkpoint_tick) * 18.0, 18.0)
			draw_rect(Rect2(tick_pos.x - 5.0, tick_pos.y - 3.0, 10.0, 6.0), Color(checkpoint_color.r, checkpoint_color.g, checkpoint_color.b, 0.30 * recovery_t))
		PremiumCanvas.draw_star_sparkle(self, apex + Vector2(28.0, -20.0), 11.0, Color(checkpoint_color.r, checkpoint_color.g, checkpoint_color.b, 0.34 * recovery_t), ambient_phase * 2.2, 4)


func _draw_fail_ghost_replay(accent: Color, trim: Color, horizon: Color) -> void:
	if fail_ghost_timer <= 0.0 or fail_ghost_stage_id != current_stage_id:
		return
	var t := clampf(fail_ghost_timer, 0.0, 1.0)
	var center := fail_ghost_pos
	var ghost_color := Color("ff6b57")
	PremiumCanvas.draw_radial_glow(self, center + Vector2(0.0, -28.0), 86.0 + (1.0 - t) * 44.0, Color(ghost_color.r, ghost_color.g, ghost_color.b, 0.12 * t), 5)
	for frame in range(4):
		var offset := Vector2(-float(frame) * 18.0, -float(frame) * 7.0)
		var alpha := (0.20 - float(frame) * 0.035) * t
		var body := Rect2(center.x - 18.0 + offset.x, center.y - 58.0 + offset.y, 36.0, 54.0)
		draw_rect(body, Color(ghost_color.r, ghost_color.g, ghost_color.b, alpha))
		draw_circle(Vector2(body.get_center().x + 10.0, body.position.y - 13.0), 15.0, Color(horizon.r, horizon.g, horizon.b, alpha * 0.86))
		draw_line(body.position + Vector2(-18.0, 14.0), body.position + Vector2(54.0, 45.0), Color(trim.r, trim.g, trim.b, alpha), 4.0)
	PremiumCanvas.draw_comic_burst(self, center + Vector2(0.0, -30.0), 34.0, 94.0, Color("ff6b57", 0.12 * t), 14, -ambient_phase)


func _draw_stunt_pose_flair(body_rect: Rect2, profile: Dictionary, body_color: Color, trim_color: Color, head_color: Color, speed_ratio: float, airborne: float, fail_pose: float) -> void:
	var family := str(profile.get("family", "speed_run"))
	var trail_nodes := clampi(int(profile.get("trail_nodes", MIN_PARKOUR_STUNT_TRAIL_NODES)), MIN_PARKOUR_STUNT_TRAIL_NODES, 12)
	var spotlight_count := clampi(int(profile.get("spotlight_count", 4)), 3, 10)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var seed := int(profile.get("atlas_seed", current_stage_id))
	var center := body_rect.get_center()
	var family_color := trim_color
	match family:
		"bounce_flip":
			family_color = Color("b8ff65")
		"drop_scramble":
			family_color = Color("ff6b57")
		"fakeout_recovery":
			family_color = Color("ff5fd2")
		"medal_sprint":
			family_color = Color("ffc857")
		"gap_jump":
			family_color = Color("57e3ff")
	PremiumCanvas.draw_radial_glow(self, center + Vector2(0.0, -8.0), 58.0 + float(intensity) * 10.0 + airborne * 24.0, Color(family_color.r, family_color.g, family_color.b, 0.075 + speed_ratio * 0.05), 5)
	for trail in range(trail_nodes):
		var t := float(trail) / float(maxi(1, trail_nodes - 1))
		var direction := -1.0 if player_velocity.x >= 0.0 else 1.0
		var offset := Vector2(direction * (26.0 + t * (82.0 + speed_ratio * 44.0)), 10.0 + sin(ambient_phase * 3.0 + float(trail)) * 8.0 - airborne * 18.0 * t)
		if family == "bounce_flip":
			offset.y -= sin(t * PI) * (42.0 + airborne * 18.0)
		elif family == "drop_scramble":
			offset.y += t * 24.0
		elif family == "gap_jump":
			offset.y -= sin(t * PI) * 30.0
		elif family == "fakeout_recovery":
			offset.x *= 0.72
			offset.y += sin(t * TAU + ambient_phase) * 12.0
		var pos := center + offset
		var alpha := 0.18 * (1.0 - t) + speed_ratio * 0.05
		draw_line(center + offset * 0.28, pos, Color(family_color.r, family_color.g, family_color.b, alpha), 2.2 + float(intensity) * 0.25)
		draw_circle(pos, 3.5 + (1.0 - t) * 3.0, Color(family_color.r, family_color.g, family_color.b, alpha * 0.92))
		if family == "medal_sprint" and trail % 3 == 0:
			PremiumCanvas.draw_premium_coin(self, pos + Vector2(0.0, -14.0), 5.0, Color("ffc857", alpha * 2.0), Color(1.0, 1.0, 1.0, alpha), ambient_phase + trail)
	for light in range(spotlight_count):
		var angle := -PI * 0.82 + float(light) * PI / maxf(float(spotlight_count - 1), 1.0)
		var radius := 42.0 + float(intensity) * 5.0 + sin(ambient_phase * 1.6 + float(light)) * 5.0
		var p0 := center + Vector2(cos(angle), sin(angle)) * radius
		var p1 := center + Vector2(cos(angle), sin(angle)) * (radius + 34.0 + speed_ratio * 28.0)
		draw_line(p0, p1, Color(family_color.r, family_color.g, family_color.b, 0.10 + speed_ratio * 0.06), 2.0)
	if family == "fakeout_recovery" or fail_pose > 0.0:
		var tape_rect := body_rect.grow(18.0)
		draw_line(tape_rect.position, tape_rect.end, Color("ff5fd2", 0.24 + fail_pose * 0.12), 4.0)
		draw_line(Vector2(tape_rect.position.x, tape_rect.end.y), Vector2(tape_rect.end.x, tape_rect.position.y), Color("ff6b57", 0.18 + fail_pose * 0.10), 3.0)
	elif family == "bounce_flip":
		for arc in range(2):
			draw_arc(center + Vector2(0.0, -18.0), 38.0 + float(arc) * 18.0, -PI * 0.92, PI * 0.28, 24, Color(family_color.r, family_color.g, family_color.b, 0.18 - float(arc) * 0.05), 2.4)
	elif family == "drop_scramble":
		for slash in range(3):
			draw_line(body_rect.position + Vector2(-18.0, 8.0 + float(slash) * 18.0), body_rect.end + Vector2(16.0, -22.0 + float(slash) * 14.0), Color("ff6b57", 0.14), 3.0)
	if production_atlas != null:
		var badge_size := 34.0 + float(intensity) * 2.0
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_positive_index(seed + trail_nodes * 11, 140),
			Rect2(body_rect.end.x + 8.0, body_rect.position.y - 28.0, badge_size, badge_size),
			Color(1.0, 1.0, 1.0, 0.20 + speed_ratio * 0.10 + airborne * 0.08)
		)
		if bool(profile.get("medal_focus", false)):
			for medal in range(3):
				PremiumCanvas.draw_premium_coin(self, body_rect.position + Vector2(-24.0 + float(medal) * 16.0, -14.0), 4.8, Color("ffc857", 0.46), Color(1.0, 1.0, 1.0, 0.26), ambient_phase + medal)


func _hazard_family_color(family: String, accent: Color, trim: Color, horizon: Color) -> Color:
	match family:
		"timed_crumble", "timed_drop":
			return Color("ff6b57")
		"spring_launch", "bounce_box":
			return Color("b8ff65")
		"pendulum_rig", "swing_bar":
			return accent
		"rail_balance", "narrow_step":
			return Color("ffc857")
		"decoy_tape", "fake_finish":
			return Color("ff5fd2")
		"camera_flash":
			return horizon
		"air_fan":
			return Color("57e3ff")
		"foam_popper":
			return Color("f5f7fc")
		_:
			return trim


func _draw_store_showcase_marker(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if stage.is_empty():
		return
	var slot: int = int(stage.get("store_showcase_slot", 1))
	var priority: int = int(stage.get("store_showcase_priority", 0))
	var rect := Rect2(470.0, 82.0, 318.0, 44.0)
	draw_rect(Rect2(rect.position + Vector2(5.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rect, Color(0.04, 0.06, 0.10, 0.56))
	draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.42 if priority > 0 else 0.24), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		(int(stage.get("stage_id", 1)) * 13 + slot * 31) % 140,
		Rect2(rect.position.x + 8.0, rect.position.y + 5.0, 34.0, 34.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for pip in range(5):
		var filled := pip < slot
		var center := rect.position + Vector2(66.0 + float(pip) * 42.0, 22.0)
		draw_arc(center, 9.0, 0.0, TAU, 16, Color(accent.r, accent.g, accent.b, 0.36 if filled else 0.10), 3.0)
	if priority > 0:
		PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(296.0, 12.0), 8.0, Color(horizon.r, horizon.g, horizon.b, 0.24), ambient_phase, 4)


func _draw_stunt_cinematic_pulse(accent: Color, trim: Color, horizon: Color) -> void:
	if stunt_pulse_timer <= 0.0:
		return
	var t := clampf(stunt_pulse_timer, 0.0, 1.0)
	var pulse_color := stunt_pulse_color
	var center := player_pos + Vector2(0.0, -56.0)
	if mode != "play":
		center = Vector2(640.0, 394.0)
	if stunt_pulse_kind == "fail":
		pulse_color = Color("ff6b57")
	elif stunt_pulse_kind == "checkpoint":
		pulse_color = Color("ffc857")
	elif stunt_pulse_kind == "fake_finish":
		pulse_color = Color("ff5fd2")
	PremiumCanvas.draw_radial_glow(self, center, 128.0 + (1.0 - t) * 88.0, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.18 * t), 8)
	PremiumCanvas.draw_comic_burst(self, center, 42.0, 128.0 + (1.0 - t) * 72.0, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.18 * t), 16, ambient_phase * 1.8)
	var arc_radius := 92.0 + (1.0 - t) * 66.0
	draw_arc(center, arc_radius, -PI * 0.92, PI * 0.12, 28, Color(horizon.r, horizon.g, horizon.b, 0.38 * t), 5.0)
	draw_arc(center + Vector2(10.0, 6.0), arc_radius * 0.72, -PI * 0.76, PI * 0.20, 24, Color(trim.r, trim.g, trim.b, 0.28 * t), 4.0)
	for spark in range(7):
		var angle := -PI * 0.78 + float(spark) * PI / 6.0
		var spark_center := center + Vector2(cos(angle), sin(angle)) * (62.0 + (1.0 - t) * 76.0)
		var spark_color := accent if spark % 2 == 0 else trim
		PremiumCanvas.draw_star_sparkle(self, spark_center, 9.0 + float(spark % 2) * 3.0, Color(spark_color.r, spark_color.g, spark_color.b, 0.26 * t), ambient_phase + spark, 4)
	for trail in range(5):
		var y := center.y + float(trail - 2) * 18.0
		draw_line(Vector2(center.x - 188.0 - (1.0 - t) * 84.0, y), Vector2(center.x - 54.0, y - 16.0), Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.16 * t), 4.0)


func _draw_landing_feedback(accent: Color, trim: Color, horizon: Color) -> void:
	if landing_feedback_timer <= 0.0:
		return
	var t := clampf(landing_feedback_timer / 0.78, 0.0, 1.0)
	var center := landing_feedback_pos
	var effect_color := Color("f5f7fc")
	if landing_feedback_kind == "drop":
		effect_color = Color("ff6b57")
	elif landing_feedback_kind == "bounce":
		effect_color = Color("b8ff65")
	elif landing_feedback_kind == "swing":
		effect_color = accent
	elif landing_feedback_kind == "narrow":
		effect_color = Color("ffc857")
	PremiumCanvas.draw_radial_glow(self, center + Vector2(0.0, 8.0), 96.0 + (1.0 - t) * 44.0, Color(effect_color.r, effect_color.g, effect_color.b, 0.16 * t), 5)
	draw_arc(center + Vector2(0.0, 4.0), 30.0 + (1.0 - t) * 72.0, PI * 0.06, PI * 0.94, 28, Color(effect_color.r, effect_color.g, effect_color.b, 0.34 * t), 4.0)
	for dust in range(8):
		var side := -1.0 if dust % 2 == 0 else 1.0
		var spread := 22.0 + float(dust) * 8.0 + (1.0 - t) * 44.0
		var dust_pos := center + Vector2(side * spread, 10.0 + sin(ambient_phase * 3.0 + dust) * 3.0)
		draw_circle(dust_pos, 4.0 + float(dust % 3) * 2.0, Color(trim.r, trim.g, trim.b, 0.18 * t))
		draw_line(center + Vector2(side * 12.0, 8.0), dust_pos, Color(effect_color.r, effect_color.g, effect_color.b, 0.11 * t), 2.0)
	if landing_feedback_kind == "bounce":
		for spring in range(3):
			var x := center.x - 32.0 + float(spring) * 32.0
			draw_line(Vector2(x - 10.0, center.y + 16.0), Vector2(x + 10.0, center.y + 4.0 - (1.0 - t) * 18.0), Color("b8ff65", 0.30 * t), 4.0)
	elif landing_feedback_kind == "drop":
		for crack in range(4):
			var angle := PI * 0.12 + float(crack) * PI * 0.22
			draw_line(center, center + Vector2(cos(angle), sin(angle)) * (34.0 + (1.0 - t) * 30.0), Color("10141f", 0.22 * t), 2.4)


func _draw_clean_landing_feedback(accent: Color, trim: Color, horizon: Color) -> void:
	if clean_landing_timer <= 0.0:
		return
	var t := clampf(clean_landing_timer / 0.62, 0.0, 1.0)
	var center := clean_landing_pos
	var quality := clampf(clean_landing_quality, 0.0, 1.0)
	var ring_color: Color = trim.lerp(Color("b8ff65"), quality)
	PremiumCanvas.draw_radial_glow(self, center + Vector2(0.0, -16.0), 82.0 + (1.0 - t) * 42.0, Color(ring_color.r, ring_color.g, ring_color.b, 0.16 * t), 5)
	for ring in range(2):
		draw_arc(center, 28.0 + float(ring) * 18.0 + (1.0 - t) * 36.0, PI * 0.04, PI * 0.96, 26, Color(ring_color.r, ring_color.g, ring_color.b, (0.34 - float(ring) * 0.10) * t), 3.0)
	for tick in range(5):
		var x := center.x - 58.0 + float(tick) * 29.0
		var tick_height := 10.0 + float(tick % 3) * 5.0 + quality * 10.0
		draw_line(Vector2(x, center.y + 20.0), Vector2(x + 10.0, center.y + 20.0 - tick_height), Color(accent.r, accent.g, accent.b, 0.22 * t), 3.0)
	if production_atlas != null:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			96 + int(quality * 24.0) % 36,
			Rect2(center.x - 24.0, center.y - 76.0, 48.0, 48.0),
			Color(1.0, 1.0, 1.0, 0.30 * t)
		)


func _draw_player_takeoff_window_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if platforms.is_empty():
		return
	var platform := _current_takeoff_window_platform()
	if platform.is_empty():
		return
	var rect: Rect2 = platform.get("rect", Rect2())
	var kind := str(platform.get("kind", "platform"))
	var live_x := player_pos.x
	if mode != "play":
		live_x = rect.position.x + rect.size.x * 0.42
	var edge_x := rect.end.x
	var distance_to_edge := edge_x - live_x
	if mode == "play" and (distance_to_edge < -44.0 or distance_to_edge > 240.0):
		return
	var danger := clampi(int(stage.get("danger", 1)), 1, 6)
	var speed_ratio := clampf(absf(player_velocity.x) / 360.0, 0.0, 1.0)
	var airborne := not _is_grounded()
	var window_length := 132.0 + speed_ratio * 28.0 + float(danger) * 4.0
	var ideal_length := 54.0 + speed_ratio * 18.0
	var window_start := edge_x - window_length
	var ideal_start := edge_x - ideal_length
	var commit_ratio := clampf(1.0 - distance_to_edge / maxf(window_length, 1.0), 0.0, 1.0)
	var window_color := Color("b8ff65")
	if kind == "drop":
		window_color = Color("ff6b57")
	elif kind == "swing":
		window_color = accent
	elif kind == "narrow":
		window_color = Color("ffc857")
	elif kind == "bounce":
		window_color = Color("b8ff65")
	var band_y := rect.position.y - 8.0
	PremiumCanvas.draw_radial_glow(self, Vector2(ideal_start + ideal_length * 0.5, band_y), ideal_length * 0.74, Color(window_color.r, window_color.g, window_color.b, 0.045 + commit_ratio * 0.055), 4)
	draw_rect(Rect2(window_start, band_y - 5.0, window_length, 10.0), Color("10141f", 0.20))
	draw_rect(Rect2(window_start, band_y - 4.0, maxf(ideal_start - window_start, 1.0), 8.0), Color(trim.r, trim.g, trim.b, 0.10 + commit_ratio * 0.06))
	draw_rect(Rect2(ideal_start, band_y - 5.0, ideal_length, 10.0), Color(window_color.r, window_color.g, window_color.b, 0.20 + commit_ratio * 0.18))
	draw_line(Vector2(edge_x, band_y - 24.0), Vector2(edge_x, band_y + 28.0), Color(window_color.r, window_color.g, window_color.b, 0.28 + commit_ratio * 0.18), 4.0)
	var marker_x := clampf(live_x, window_start, edge_x)
	var marker_color := window_color if marker_x >= ideal_start else horizon
	draw_circle(Vector2(marker_x, band_y), 7.0 + commit_ratio * 3.0, Color(marker_color.r, marker_color.g, marker_color.b, 0.34 + commit_ratio * 0.18))
	draw_line(Vector2(marker_x, band_y - 28.0), Vector2(marker_x, band_y + 22.0), Color(marker_color.r, marker_color.g, marker_color.b, 0.18 + commit_ratio * 0.14), 2.4)
	for pip in range(5):
		var pip_ratio := float(pip + 1) / 5.0
		var pip_x := window_start + window_length * pip_ratio
		var active := commit_ratio >= pip_ratio - 0.10
		draw_rect(Rect2(pip_x - 4.0, band_y + 18.0, 8.0, 5.0 + (4.0 if active else 0.0)), Color(window_color.r, window_color.g, window_color.b, 0.24 if active else 0.07))
	var takeoff_origin := Vector2(marker_x, rect.position.y - PLAYER_HEIGHT * 0.54)
	var takeoff_apex := Vector2(edge_x + 48.0 + speed_ratio * 44.0, rect.position.y - 104.0 - float(danger) * 8.0)
	draw_line(takeoff_origin, takeoff_apex, Color(window_color.r, window_color.g, window_color.b, 0.09 + commit_ratio * 0.11), 2.4)
	var ghost_alpha := 0.06 + commit_ratio * 0.09
	draw_rect(Rect2(takeoff_apex.x - 15.0, takeoff_apex.y - 26.0, 30.0, 44.0), Color(window_color.r, window_color.g, window_color.b, ghost_alpha))
	draw_circle(takeoff_apex + Vector2(0.0, -34.0), 12.0, Color(horizon.r, horizon.g, horizon.b, ghost_alpha * 1.3))
	draw_line(takeoff_apex + Vector2(-10.0, -4.0), takeoff_apex + Vector2(-30.0, 20.0), Color(window_color.r, window_color.g, window_color.b, ghost_alpha * 1.8), 2.4)
	draw_line(takeoff_apex + Vector2(10.0, -4.0), takeoff_apex + Vector2(30.0, 14.0), Color(window_color.r, window_color.g, window_color.b, ghost_alpha * 1.8), 2.4)
	if airborne:
		draw_arc(Vector2(live_x, player_pos.y - PLAYER_HEIGHT * 0.5), 36.0, -PI * 0.86, PI * 0.18, 22, Color(accent.r, accent.g, accent.b, 0.12 + speed_ratio * 0.10), 2.2)
	if production_atlas != null:
		var atlas_cell := int(platform.get("atlas_id", 86 + _positive_index(int(edge_x), 30)))
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, atlas_cell, Rect2(ideal_start + ideal_length * 0.5 - 19.0, band_y - 54.0, 38.0, 38.0), Color(1.0, 1.0, 1.0, 0.12 + commit_ratio * 0.16))


func _current_takeoff_window_platform() -> Dictionary:
	var best: Dictionary = {}
	var best_score := 999999.0
	for platform in platforms:
		var platform_dict: Dictionary = platform
		if not bool(platform_dict.get("active", true)):
			continue
		var rect := _platform_rect(platform_dict)
		var contains_x := player_pos.x >= rect.position.x - 18.0 and player_pos.x <= rect.end.x + 18.0
		var vertical_gap := absf(player_pos.y - rect.position.y)
		if contains_x and vertical_gap <= 80.0:
			return {
				"rect": rect,
				"kind": str(platform_dict.get("kind", "platform")),
				"atlas_id": int(platform_dict.get("decal_cell", _parkour_platform_atlas_cell(str(platform_dict.get("kind", "platform")), platform_dict))),
			}
		var score := absf(rect.end.x - player_pos.x) + vertical_gap * 0.35
		if score < best_score:
			best_score = score
			best = {
				"rect": rect,
				"kind": str(platform_dict.get("kind", "platform")),
				"atlas_id": int(platform_dict.get("decal_cell", _parkour_platform_atlas_cell(str(platform_dict.get("kind", "platform")), platform_dict))),
			}
	return best


func _draw_player_landing_intent_layer(stage: Dictionary, accent: Color, trim: Color, horizon: Color) -> void:
	if platforms.is_empty():
		return
	var next_platform := _next_landing_intent_platform()
	if next_platform.is_empty():
		return
	var rect: Rect2 = next_platform.get("rect", Rect2())
	var kind := str(next_platform.get("kind", "platform"))
	var platform_dict: Dictionary = next_platform.get("platform", {})
	var source := Vector2(player_pos.x, player_pos.y - PLAYER_HEIGHT * 0.62)
	if mode != "play":
		source = Vector2(rect.position.x - 128.0, minf(rect.position.y - 72.0, GROUND_Y - 72.0))
	var landing := Vector2(rect.get_center().x, rect.position.y - 10.0)
	var distance_factor := clampf((landing.x - source.x) / 520.0, 0.0, 1.0)
	var velocity_factor := clampf(absf(player_velocity.x) / 380.0, 0.0, 1.0)
	var air_factor := 0.32 if _is_grounded() else 0.92
	var guide_color := trim
	if kind == "drop":
		guide_color = Color("ff6b57")
	elif kind == "bounce":
		guide_color = Color("b8ff65")
	elif kind == "swing":
		guide_color = accent
	elif kind == "narrow":
		guide_color = Color("ffc857")
	var stage_push := clampf(float(stage.get("danger", 1)) / 10.0, 0.0, 0.55)
	var alpha := clampf(0.16 + distance_factor * 0.20 + velocity_factor * 0.10 + stage_push * 0.16, 0.14, 0.52)
	var lift := 72.0 + distance_factor * 96.0 + air_factor * 42.0 + velocity_factor * 28.0
	var apex := Vector2((source.x + landing.x) * 0.5, minf(source.y, landing.y) - lift)
	PremiumCanvas.draw_radial_glow(self, landing + Vector2(0.0, 10.0), 88.0 + distance_factor * 42.0, Color(guide_color.r, guide_color.g, guide_color.b, alpha * 0.20), 5)
	PremiumCanvas.draw_radial_glow(self, source, 54.0 + velocity_factor * 36.0, Color(horizon.r, horizon.g, horizon.b, alpha * 0.18), 4)
	draw_line(source, apex, Color(guide_color.r, guide_color.g, guide_color.b, alpha * 0.58), 2.4 + velocity_factor * 2.0)
	draw_line(apex, landing, Color(guide_color.r, guide_color.g, guide_color.b, alpha), 3.0 + distance_factor * 2.0)
	var direction := (landing - apex).normalized()
	var side := direction.orthogonal()
	var arrow_tip := landing.lerp(apex, 0.18)
	draw_line(arrow_tip, arrow_tip - direction * 24.0 + side * 13.0, Color(guide_color.r, guide_color.g, guide_color.b, alpha * 0.88), 2.6)
	draw_line(arrow_tip, arrow_tip - direction * 24.0 - side * 13.0, Color(guide_color.r, guide_color.g, guide_color.b, alpha * 0.88), 2.6)
	draw_arc(landing + Vector2(0.0, 11.0), rect.size.x * 0.30, PI * 0.08, PI * 0.92, 24, Color(guide_color.r, guide_color.g, guide_color.b, alpha * 0.62), 4.0)
	draw_arc(landing + Vector2(0.0, 11.0), rect.size.x * 0.20, PI * 0.06, PI * 0.94, 20, Color(horizon.r, horizon.g, horizon.b, alpha * 0.34), 2.2)
	for foot in range(2):
		var foot_offset := -20.0 if foot == 0 else 20.0
		var foot_rect := Rect2(landing + Vector2(foot_offset - 12.0, 2.0), Vector2(24.0, 6.0))
		draw_rect(foot_rect, Color("10141f", alpha * 0.30))
		draw_rect(foot_rect.grow(-1.5), Color(guide_color.r, guide_color.g, guide_color.b, alpha * 0.62))
	if kind == "drop":
		draw_line(landing + Vector2(-30.0, -30.0), landing + Vector2(32.0, 24.0), Color("ff6b57", alpha * 0.72), 3.0)
		draw_line(landing + Vector2(30.0, -30.0), landing + Vector2(-32.0, 24.0), Color("ff5fd2", alpha * 0.48), 2.2)
	elif kind == "bounce":
		for spring in range(4):
			var x := landing.x - 38.0 + float(spring) * 25.0
			draw_line(Vector2(x - 8.0, rect.position.y - 2.0), Vector2(x + 8.0, rect.position.y - 20.0 - sin(ambient_phase + spring) * 8.0), Color("b8ff65", alpha * 0.75), 3.2)
			draw_line(Vector2(x + 8.0, rect.position.y - 20.0), Vector2(x - 6.0, rect.position.y - 34.0), Color(horizon.r, horizon.g, horizon.b, alpha * 0.38), 2.2)
	elif kind == "swing":
		var anchor := Vector2(landing.x + sin(ambient_phase * 1.6) * 48.0, maxf(120.0, rect.position.y - 166.0))
		draw_line(anchor, landing + Vector2(0.0, -18.0), Color(accent.r, accent.g, accent.b, alpha * 0.62), 3.0)
		draw_circle(anchor, 8.0, Color(accent.r, accent.g, accent.b, alpha * 0.75))
	elif kind == "narrow":
		for guard in range(2):
			var side_offset := -rect.size.x * 0.5 if guard == 0 else rect.size.x * 0.5
			draw_line(landing + Vector2(side_offset, -20.0), landing + Vector2(side_offset, 24.0), Color("ffc857", alpha * 0.76), 3.0)
	for ghost in range(2):
		var ghost_t := 0.38 + float(ghost) * 0.26
		var a := source.lerp(apex, ghost_t * 1.20) if ghost_t < 0.55 else apex.lerp(landing, (ghost_t - 0.55) / 0.45)
		var ghost_alpha := alpha * (0.24 - float(ghost) * 0.06)
		draw_rect(Rect2(a.x - 13.0, a.y - 29.0, 26.0, 44.0), Color(guide_color.r, guide_color.g, guide_color.b, ghost_alpha))
		draw_circle(a + Vector2(0.0, -36.0), 12.0, Color(horizon.r, horizon.g, horizon.b, ghost_alpha * 0.82))
	if production_atlas != null:
		var atlas_id := int(platform_dict.get("atlas_id", 86 + _positive_index(int(rect.position.x), 30)))
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			atlas_id,
			Rect2(landing.x - 23.0, rect.position.y - 78.0, 46.0, 46.0),
			Color(1.0, 1.0, 1.0, alpha * 0.82)
		)


func _next_landing_intent_platform() -> Dictionary:
	var best: Dictionary = {}
	var best_forward := 999999.0
	for platform in platforms:
		var platform_dict: Dictionary = platform
		if not bool(platform_dict.get("active", true)):
			continue
		var rect := _platform_rect(platform_dict)
		if rect.end.x < player_pos.x + 20.0:
			continue
		var forward := rect.get_center().x - player_pos.x
		if forward < best_forward:
			best_forward = forward
			best = {
				"rect": rect,
				"kind": str(platform_dict.get("kind", "platform")),
				"platform": platform_dict,
			}
	return best


func _draw_player_landing_recovery_choreography(accent: Color, trim: Color, horizon: Color) -> void:
	var landing_strength := clampf(landing_feedback_timer / 0.78, 0.0, 1.0)
	var clean_strength := clampf(clean_landing_timer / 0.62, 0.0, 1.0)
	var strength := maxf(landing_strength, clean_strength)
	if strength <= 0.0:
		return
	var kind := landing_feedback_kind
	var center := landing_feedback_pos
	if clean_strength > landing_strength:
		center = clean_landing_pos
	var recovery_color := trim.lerp(Color("b8ff65"), clean_landing_quality * clean_strength)
	if kind == "drop":
		recovery_color = Color("ff6b57")
	elif kind == "swing":
		recovery_color = accent
	elif kind == "narrow":
		recovery_color = Color("ffc857")
	elif kind == "bounce":
		recovery_color = Color("b8ff65")
	var phase := ambient_phase * 7.0
	var pose_center := center + Vector2(0.0, -PLAYER_HEIGHT * 0.52)
	var pose_height := 48.0
	var pose_width := 30.0
	if kind == "drop":
		pose_center += Vector2(0.0, 18.0)
		pose_height = 30.0
		pose_width = 46.0
	elif kind == "bounce":
		pose_center += Vector2(0.0, -44.0 * strength)
		pose_height = 54.0
	elif kind == "swing":
		pose_center += Vector2(sin(phase) * 18.0, -14.0)
	elif kind == "narrow":
		pose_width = 22.0
	var ghost_alpha := 0.08 + strength * 0.12
	PremiumCanvas.draw_radial_glow(self, center + Vector2(0.0, -12.0), 72.0 + strength * 38.0, Color(recovery_color.r, recovery_color.g, recovery_color.b, 0.05 + strength * 0.07), 5)
	draw_rect(Rect2(pose_center.x - pose_width * 0.5, pose_center.y - pose_height * 0.5, pose_width, pose_height), Color(recovery_color.r, recovery_color.g, recovery_color.b, ghost_alpha))
	draw_circle(pose_center + Vector2(0.0, -pose_height * 0.68), 12.0, Color(horizon.r, horizon.g, horizon.b, ghost_alpha * 1.25))
	var arm_span := 42.0 if kind in ["narrow", "swing"] else 28.0
	var arm_y := -6.0 if kind != "drop" else 8.0
	draw_line(pose_center + Vector2(-8.0, arm_y), pose_center + Vector2(-arm_span, arm_y - sin(phase) * 7.0), Color(recovery_color.r, recovery_color.g, recovery_color.b, ghost_alpha * 1.8), 3.0)
	draw_line(pose_center + Vector2(8.0, arm_y), pose_center + Vector2(arm_span, arm_y + sin(phase) * 7.0), Color(recovery_color.r, recovery_color.g, recovery_color.b, ghost_alpha * 1.8), 3.0)
	var leg_spread := 26.0 if kind == "drop" else 18.0
	draw_line(pose_center + Vector2(-7.0, pose_height * 0.36), center + Vector2(-leg_spread, -4.0), Color(recovery_color.r, recovery_color.g, recovery_color.b, ghost_alpha * 1.9), 3.2)
	draw_line(pose_center + Vector2(7.0, pose_height * 0.36), center + Vector2(leg_spread, -4.0), Color(recovery_color.r, recovery_color.g, recovery_color.b, ghost_alpha * 1.9), 3.2)
	for foot in range(2):
		var side := -1.0 if foot == 0 else 1.0
		var foot_center := center + Vector2(side * leg_spread, 2.0)
		draw_rect(Rect2(foot_center.x - 13.0, foot_center.y - 3.0, 26.0, 6.0), Color(recovery_color.r, recovery_color.g, recovery_color.b, 0.18 + strength * 0.16))
		draw_line(foot_center + Vector2(0.0, 4.0), foot_center + Vector2(side * (20.0 + clean_strength * 12.0), 9.0), Color(trim.r, trim.g, trim.b, 0.10 + strength * 0.10), 2.0)
	if kind == "bounce":
		for spring in range(3):
			var spring_x := center.x - 26.0 + float(spring) * 26.0
			draw_line(Vector2(spring_x - 7.0, center.y + 8.0), Vector2(spring_x + 7.0, center.y - 10.0 - strength * 18.0), Color("b8ff65", 0.18 + strength * 0.16), 3.0)
	elif kind == "drop":
		for crack in range(4):
			var angle := PI * 0.12 + float(crack) * PI * 0.22
			draw_line(center, center + Vector2(cos(angle), sin(angle)) * (24.0 + strength * 32.0), Color("ff6b57", 0.12 + strength * 0.14), 2.2)
	elif kind in ["narrow", "swing"]:
		draw_arc(center + Vector2(0.0, -18.0), 44.0 + strength * 18.0, -PI * 0.84, PI * 0.16, 24, Color(recovery_color.r, recovery_color.g, recovery_color.b, 0.12 + strength * 0.14), 2.4)
	if clean_strength > 0.0:
		for tick in range(3):
			var tick_pos := center + Vector2(-32.0 + float(tick) * 32.0, 18.0)
			draw_circle(tick_pos, 4.0 + clean_landing_quality * 2.0, Color("b8ff65", 0.16 + clean_strength * 0.18))


func _draw_fail_impact_feedback(accent: Color, trim: Color, horizon: Color) -> void:
	if fail_feedback_timer <= 0.0 and result_state != "fail":
		return
	var t := clampf(maxf(fail_feedback_timer, 0.36), 0.0, 1.0)
	var stage_ref := active_stage if not active_stage.is_empty() else preview_stage
	var profile := _fail_impact_profile(stage_ref, fail_ghost_pos, near_miss_count)
	var family := str(profile.get("family", "dust_plume"))
	var family_color := _fail_impact_family_color(family, accent, trim, horizon)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var debris_count := clampi(int(profile.get("debris_count", 8)), 6, 18)
	var ring_count := clampi(int(profile.get("ring_count", 3)), 2, 7)
	var skid_count := clampi(int(profile.get("skid_count", 5)), 4, 12)
	var decal_count := clampi(int(profile.get("decal_count", 3)), 2, 8)
	var seed := int(profile.get("atlas_seed", current_stage_id))
	var center := Vector2(float(profile.get("center_x", 640.0)), float(profile.get("center_y", 402.0)))
	if center == Vector2.ZERO or center.x < 96.0 or center.x > 1184.0 or center.y < 120.0 or center.y > 720.0:
		center = Vector2(640.0, 402.0)
	center = Vector2(clampf(center.x, 260.0, 1020.0), clampf(center.y - 44.0, 318.0, 530.0))
	PremiumCanvas.draw_radial_glow(self, center, 210.0 + float(intensity) * 12.0 + (1.0 - t) * 86.0, Color(family_color.r, family_color.g, family_color.b, 0.13 * t), 8)
	PremiumCanvas.draw_comic_burst(self, center, 56.0, 172.0 + float(intensity) * 10.0 + (1.0 - t) * 74.0, Color(family_color.r, family_color.g, family_color.b, 0.14 * t), 18, ambient_phase * 1.4)
	for ring in range(ring_count):
		var radius := 74.0 + float(ring) * (18.0 + float(intensity)) + (1.0 - t) * 24.0
		draw_arc(center, radius, -PI * 0.85 + float(ring) * 0.16, PI * 0.25 + float(ring) * 0.22, 28, Color(family_color.r, family_color.g, family_color.b, (0.18 - float(ring) * 0.018) * t), 2.0 + float(ring % 2))
	var slab := Rect2(center.x - 132.0 - float(intensity) * 8.0, center.y - 42.0, 264.0 + float(intensity) * 16.0, 84.0)
	draw_rect(Rect2(slab.position + Vector2(9.0, 11.0), slab.size), Color(0.0, 0.0, 0.0, 0.16 * t))
	draw_rect(slab, Color(0.05, 0.07, 0.12, 0.48 * t))
	draw_rect(slab, Color(family_color.r, family_color.g, family_color.b, 0.25 * t), false, 3.0)
	for skid in range(skid_count):
		var ratio := float(skid) / maxf(float(skid_count - 1), 1.0)
		var x0 := slab.position.x + 22.0 + ratio * (slab.size.x - 46.0)
		var skid_alpha := (0.10 + ratio * 0.10) * t
		draw_line(Vector2(x0, slab.position.y + 18.0 + sin(ambient_phase + skid) * 4.0), Vector2(x0 + 28.0 + (1.0 - t) * 20.0, slab.position.y + 62.0), Color(horizon.r, horizon.g, horizon.b, skid_alpha), 3.0)
		if skid % 3 == 0:
			draw_circle(Vector2(x0 + 8.0, slab.position.y + 54.0), 3.0 + float(intensity) * 0.35, Color(family_color.r, family_color.g, family_color.b, 0.14 * t))
	match family:
		"dust_plume":
			for puff in range(7):
				var offset := Vector2(-78.0 + float(puff) * 26.0, 24.0 + sin(ambient_phase + puff) * 5.0)
				draw_circle(center + offset, 14.0 + float(puff % 3) * 4.0 + (1.0 - t) * 8.0, Color("f5f7fc", (0.06 + float(puff % 2) * 0.025) * t))
		"sign_slap":
			var sign_rect := Rect2(center.x - 96.0, center.y - 108.0, 192.0, 48.0)
			draw_line(sign_rect.position + Vector2(30.0, 48.0), sign_rect.position + Vector2(8.0, 108.0), Color("10141f", 0.50 * t), 5.0)
			draw_line(sign_rect.position + Vector2(162.0, 48.0), sign_rect.position + Vector2(184.0, 108.0), Color("10141f", 0.50 * t), 5.0)
			draw_rect(Rect2(sign_rect.position + Vector2(6.0, 7.0), sign_rect.size), Color(0.0, 0.0, 0.0, 0.14 * t))
			draw_rect(sign_rect, Color(0.04, 0.06, 0.10, 0.68 * t))
			draw_rect(sign_rect, Color(family_color.r, family_color.g, family_color.b, 0.34 * t), false, 2.6)
			for spark in range(4):
				PremiumCanvas.draw_star_sparkle(self, sign_rect.position + Vector2(24.0 + float(spark) * 46.0, 12.0 + float(spark % 2) * 18.0), 7.0, Color("ffc857", 0.22 * t), ambient_phase + spark, 4)
		"foam_crash":
			for pad in range(6):
				var pad_rect := Rect2(center.x - 118.0 + float(pad) * 42.0, center.y + 34.0 + sin(ambient_phase + pad) * 5.0, 34.0, 20.0)
				draw_rect(pad_rect, Color(family_color.r, family_color.g, family_color.b, 0.20 * t))
				draw_rect(pad_rect, Color("10141f", 0.20 * t), false, 1.6)
				draw_circle(pad_rect.get_center() + Vector2(0.0, -17.0), 6.0 + float(pad % 3), Color("f5f7fc", 0.10 * t))
		"glass_ping":
			for shard in range(6):
				var angle := -PI * 0.92 + float(shard) * PI * 0.33
				var shard_center := center + Vector2(cos(angle), sin(angle)) * (58.0 + float(shard % 3) * 18.0)
				var points := PackedVector2Array([
					shard_center + Vector2(-8.0, 6.0),
					shard_center + Vector2(7.0, -10.0),
					shard_center + Vector2(14.0, 10.0),
				])
				draw_colored_polygon(points, Color(family_color.r, family_color.g, family_color.b, 0.18 * t))
				draw_line(points[0], points[1], Color("f5f7fc", 0.13 * t), 1.5)
		"checkpoint_rewind":
			for arrow in range(4):
				var arrow_center := center + Vector2(-86.0 + float(arrow) * 56.0, -72.0 + sin(ambient_phase + arrow) * 7.0)
				draw_arc(arrow_center, 18.0 + float(arrow % 2) * 6.0, PI * 0.15, PI * 1.55, 22, Color(family_color.r, family_color.g, family_color.b, 0.24 * t), 2.6)
				draw_line(arrow_center + Vector2(-14.0, -2.0), arrow_center + Vector2(-24.0, -12.0), Color(family_color.r, family_color.g, family_color.b, 0.24 * t), 2.6)
				draw_line(arrow_center + Vector2(-14.0, -2.0), arrow_center + Vector2(-23.0, 8.0), Color(family_color.r, family_color.g, family_color.b, 0.24 * t), 2.6)
		"fakeout_snap":
			var tape_rect := slab.grow(18.0)
			draw_line(tape_rect.position, tape_rect.end, Color("ff5fd2", 0.34 * t), 5.0)
			draw_line(Vector2(tape_rect.position.x, tape_rect.end.y), Vector2(tape_rect.end.x, tape_rect.position.y), Color("ff6b57", 0.28 * t), 4.0)
			for tag in range(5):
				var tag_rect := Rect2(center.x - 100.0 + float(tag) * 50.0, center.y - 112.0 + sin(ambient_phase + tag) * 8.0, 32.0, 20.0)
				draw_rect(tag_rect, Color("ff5fd2", 0.18 * t))
				draw_rect(tag_rect, Color("10141f", 0.24 * t), false, 1.4)
	for debris in range(debris_count):
		var angle := -PI * 0.95 + float(debris) * PI * 1.9 / maxf(float(debris_count - 1), 1.0)
		var distance := 48.0 + float((seed + debris * 17) % 58) + (1.0 - t) * 36.0
		var pos := center + Vector2(cos(angle), sin(angle)) * distance + Vector2(0.0, sin(ambient_phase * 2.0 + debris) * 6.0)
		var alpha := (0.11 + float(debris % 4) * 0.018) * t
		if family == "glass_ping" and debris % 2 == 0:
			var shard_points := PackedVector2Array([
				pos + Vector2(-5.0, 4.0),
				pos + Vector2(4.0, -8.0),
				pos + Vector2(8.0, 6.0),
			])
			draw_colored_polygon(shard_points, Color(family_color.r, family_color.g, family_color.b, alpha))
		elif family == "foam_crash":
			draw_circle(pos, 4.0 + float(debris % 3), Color(family_color.r, family_color.g, family_color.b, alpha))
		else:
			draw_rect(Rect2(pos.x - 4.0, pos.y - 3.0, 8.0 + float(debris % 3) * 3.0, 6.0), Color(family_color.r, family_color.g, family_color.b, alpha))
	for decal in range(decal_count):
		if production_atlas == null:
			continue
		var ratio := float(decal) / maxf(float(decal_count - 1), 1.0)
		var decal_pos := center + Vector2(-118.0 + ratio * 236.0, -30.0 + sin(ambient_phase + decal) * 12.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_positive_index(seed + decal * 19, 140),
			Rect2(decal_pos.x - 20.0, decal_pos.y - 20.0, 40.0, 40.0),
			Color(1.0, 1.0, 1.0, (0.16 + float(intensity) * 0.018) * t)
		)


func _show_menu() -> void:
	mode = "menu"
	player_velocity = Vector2.ZERO
	touch_move_axis = 0.0
	landing_feedback_timer = 0.0
	clean_landing_timer = 0.0
	if result_state != "fail":
		fail_feedback_timer = 0.0
	stage_selector.visible = true
	start_button.visible = true
	retry_button.visible = false
	_set_touch_controls_visible(false)
	_sync_music()
	_update_preview_stage()
	_apply_locale()
	queue_redraw()


func _start_stage(stage_id: int) -> void:
	active_stage = library.get_stage(stage_id)
	if active_stage.is_empty():
		return
	current_stage_id = stage_id
	preview_stage_id = stage_id
	preview_stage = active_stage.duplicate(true)
	SaveBus.set_value("last_stage", stage_id)
	player_pos = Vector2(120.0, GROUND_Y)
	player_velocity = Vector2.ZERO
	elapsed_time = 0.0
	fake_finish_triggered = false
	respawn_left = int(active_stage.get("respawn_grace", 0))
	checkpoint_active = false
	checkpoint_marker_x = -1.0
	checkpoint_pos = Vector2(120.0, GROUND_Y)
	checkpoint_recovery_timer = 0.0
	checkpoint_recovery_pos = Vector2.ZERO
	checkpoint_recovery_kind = "activate"
	fake_finish_x = -1.0
	platforms = _build_platforms(active_stage)
	near_miss_timer = 0.0
	near_miss_count = 0
	run_style_points = 0
	fail_ghost_timer = 0.0
	mode = "play"
	stage_selector.visible = false
	start_button.visible = false
	retry_button.visible = true
	touch_move_axis = 0.0
	_set_touch_controls_visible(true)
	result_state = ""
	landing_feedback_timer = 0.0
	clean_landing_timer = 0.0
	fail_feedback_timer = 0.0
	_sync_music()
	_play_stage_start_stinger(active_stage)
	_apply_locale()
	queue_redraw()


func _build_platforms(stage: Dictionary) -> Array[Dictionary]:
	var built: Array[Dictionary] = []
	built.append(
		{
			"base_rect": Rect2(0.0, GROUND_Y, 180.0, 22.0),
			"kind": "platform",
			"active": true,
			"checkpoint_marker": false,
			"decoy_marker": false,
			"phase": 0.0,
			"drop_timer": 0.0,
			"triggered": false,
			"hazard_family": "warmup",
			"danger_level": 1,
			"near_miss_claimed": false,
			"surface_family": "safety_pad",
			"surface_index": 0,
			"decal_cell": 88,
			"rig_tier": 1,
		}
	)

	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var count := int(stage.get("platform_count", 6))
	var checkpoint_index := int(stage.get("checkpoint_index", 0))
	var fake_finish_index := int(stage.get("fake_finish_index", 0))
	var base_seed := int(stage.get("layout_seed", 0))
	var x := 208.0
	var y := 520.0
	var last_width := 96.0

	for index in range(1, count + 1):
		var width := 96.0
		var gap := 116.0
		var kind := "platform"
		var phase := float((base_seed + index * 19) % 314) / 50.0
		match pack:
			"swing_bar":
				width = 84.0
				gap = 108.0
				y = 516.0 - float((index + base_seed) % 2) * 88.0
				kind = "swing"
			"timed_drop":
				width = 88.0
				gap = 114.0
				y = 528.0 - float((index + base_seed) % 3) * 58.0
				kind = "drop" if index % 2 == 0 else "platform"
			"bounce_box":
				width = 86.0
				gap = 118.0
				y = 534.0 - float((index + base_seed) % 2) * 72.0
				kind = "bounce" if index % 2 == 1 else "platform"
			"narrow_step":
				width = 62.0
				gap = 128.0
				y = 540.0 - float((index + base_seed) % 2) * 54.0
				kind = "narrow"
			"fake_finish":
				width = 90.0
				gap = 112.0
				y = 526.0 - float((index + base_seed) % 3) * 60.0
			_:
				width = 98.0
				gap = 104.0 + float(index % 2) * 14.0
				y = 536.0 - float((index + base_seed) % 3) * 52.0
		x += gap
		last_width = width
		var is_checkpoint := checkpoint_index == index
		var is_decoy := fake_finish_index == index
		var platform := {
			"base_rect": Rect2(x, y, width, 18.0),
			"kind": kind,
			"active": true,
			"checkpoint_marker": is_checkpoint,
			"decoy_marker": is_decoy,
			"phase": phase,
			"drop_timer": 0.0,
			"triggered": false,
			"hazard_family": _platform_hazard_family(pack, kind, index, base_seed),
			"danger_level": _platform_danger_level(stage, pack, kind, index),
			"near_miss_claimed": false,
			"surface_family": _platform_surface_family(stage, pack, kind, index, base_seed),
			"surface_index": _platform_surface_index(stage, pack, kind, index, base_seed),
			"decal_cell": _parkour_platform_decal_cell(kind, index, base_seed),
			"rig_tier": _platform_rig_tier(stage, kind, index),
		}
		built.append(platform)
		if is_checkpoint:
			checkpoint_marker_x = x + width * 0.5
			checkpoint_pos = Vector2(x + width * 0.5, y)
		if is_decoy:
			fake_finish_x = x + width * 0.5

	finish_x = x + last_width + 82.0
	return built


func _platform_hazard_family(pack: String, kind: String, index: int, seed: int) -> String:
	if kind == "drop":
		return "timed_crumble"
	if kind == "bounce":
		return "spring_launch"
	if kind == "swing":
		return "pendulum_rig"
	if kind == "narrow":
		return "rail_balance"
	if pack == "fake_finish":
		return "decoy_tape" if index % 2 == 0 else "camera_flash"
	var families := ["air_fan", "billboard_sweep", "foam_popper", "timing_gate"]
	return families[abs(seed + index * 7) % families.size()]


func _platform_danger_level(stage: Dictionary, pack: String, kind: String, index: int) -> int:
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var level := 1 + int(index % 3)
	if pack in ["timed_drop", "swing_bar", "fake_finish"]:
		level += 1
	if kind in ["drop", "swing", "narrow"]:
		level += 1
	if bool(stage.get("checkpoint", false)):
		level += 1
	return clampi(level + int(floor(float(intensity) / 3.0)), 1, 6)


func _platform_surface_index(stage: Dictionary, pack: String, kind: String, index: int, seed: int) -> int:
	var district_seed: int = int(stage.get("zone_id", 1)) * 11 + int(stage.get("setpiece_icon_seed", seed)) * 3
	var kind_seed: int = abs(str("%s:%s" % [pack, kind]).hash())
	return int(abs(seed + district_seed + kind_seed + index * 13)) % PLATFORM_SURFACE_FAMILIES.size()


func _platform_surface_family(stage: Dictionary, pack: String, kind: String, index: int, seed: int) -> String:
	if kind == "drop":
		return "glass_tile" if index % 2 == 0 else "tape_bridge"
	if kind == "bounce":
		return "stunt_mat"
	if kind == "swing":
		return "metro_panel"
	if kind == "narrow":
		return "vent_rack"
	if pack == "fake_finish":
		return "billboard_plank" if index % 2 == 0 else "tape_bridge"
	return str(PLATFORM_SURFACE_FAMILIES[_platform_surface_index(stage, pack, kind, index, seed)])


func _parkour_platform_decal_cell(kind: String, index: int, seed: int) -> int:
	var kind_seed: int = abs(kind.hash())
	return 84 + int(abs(seed * 5 + kind_seed + index * 17 + current_stage_id * 3)) % 56


func _platform_rig_tier(stage: Dictionary, kind: String, index: int) -> int:
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var tier := 1 + int(index % 3)
	if kind in ["drop", "swing", "narrow"]:
		tier += 1
	return clampi(tier + int(floor(float(intensity) / 4.0)), 1, 5)


func _route_danger_level(stage: Dictionary) -> int:
	if stage.is_empty():
		return 1
	var pack := str(stage.get("obstacle_pack", "short_gap"))
	var level := 1
	match pack:
		"timed_drop", "swing_bar", "fake_finish":
			level = 4
		"bounce_box", "narrow_step":
			level = 3
		_:
			level = 2
	level += int(floor(float(int(stage.get("setpiece_intensity", 3))) / 2.0))
	if bool(stage.get("checkpoint", false)):
		level += 1
	return clampi(level, 1, 6)


func _update_near_miss_tracking(_delta: float) -> void:
	if mode != "play" or platforms.is_empty():
		return
	if absf(player_velocity.x) < 80.0 and player_velocity.y >= 0.0:
		return
	for index in range(platforms.size()):
		var platform: Dictionary = platforms[index]
		if bool(platform.get("near_miss_claimed", false)) or not bool(platform.get("active", true)):
			continue
		var rect := _platform_rect(platform)
		if player_pos.y >= rect.position.y - 5.0 or player_pos.y < rect.position.y - 118.0:
			continue
		if player_pos.x < rect.position.x - 42.0 or player_pos.x > rect.end.x + 42.0:
			continue
		var edge_distance: float = minf(absf(player_pos.x - rect.position.x), absf(player_pos.x - rect.end.x))
		var vertical_gap: float = rect.position.y - player_pos.y
		var kind := str(platform.get("kind", "platform"))
		var danger: int = int(platform.get("danger_level", 1))
		var qualified := edge_distance <= 34.0
		if kind in ["drop", "swing", "narrow"] and vertical_gap <= 72.0:
			qualified = true
		if not qualified:
			continue
		platform["near_miss_claimed"] = true
		platforms[index] = platform
		near_miss_count += 1
		run_style_points += 4 + danger * 2
		near_miss_pos = Vector2(clampf(player_pos.x, rect.position.x, rect.end.x), rect.position.y - 32.0)
		near_miss_kind = str(platform.get("hazard_family", kind))
		near_miss_timer = 0.58
		_start_stunt_pulse("near_miss", Color("ffc857"), 0.42)
		_play_sfx("parkour_wall_scrape")
		if kind == "swing":
			_play_sfx("parkour_cable_tension")
		_pulse_haptic(18)
		_trigger_flash(Color("ffc857"), 0.055)
		return


func _update_drop_platforms(delta: float) -> void:
	for index in range(platforms.size()):
		var platform: Dictionary = platforms[index]
		if str(platform.get("kind", "")) != "drop":
			continue
		if not bool(platform.get("triggered", false)):
			continue
		var drop_timer: float = float(platform.get("drop_timer", 0.0)) - delta
		platform["drop_timer"] = drop_timer
		if drop_timer <= 0.0:
			platform["active"] = false
		platforms[index] = platform


func _handle_platform_landing(index: int) -> void:
	var platform: Dictionary = platforms[index]
	var kind := str(platform.get("kind", "platform"))
	var rect := _platform_rect(platform)
	landing_feedback_pos = Vector2(player_pos.x, rect.position.y)
	landing_feedback_kind = kind
	landing_feedback_timer = 0.78 if kind == "bounce" else 0.62
	_play_sfx("parkour_foot_plant")
	if kind == "swing":
		_play_sfx("parkour_cable_tension")
	var center_distance: float = absf(player_pos.x - rect.get_center().x)
	var safe_half_width: float = maxf(rect.size.x * 0.5, 1.0)
	var quality: float = 1.0 - clampf(center_distance / safe_half_width, 0.0, 1.0)
	if quality >= 0.58:
		clean_landing_quality = quality
		clean_landing_pos = Vector2(player_pos.x, rect.position.y - 2.0)
		clean_landing_timer = 0.62
		_play_sfx("parkour_clean_land")
		_pulse_haptic(34 if quality >= 0.86 else 18)
		_trigger_flash(Color("b8ff65") if quality >= 0.86 else Color("ffc857"), 0.05 + quality * 0.04)
	if kind == "drop" and not bool(platform.get("triggered", false)):
		platform["triggered"] = true
		platform["drop_timer"] = 0.34
		platforms[index] = platform
	elif kind == "bounce":
		player_velocity.y = BOUNCE_JUMP_SPEED
		_pulse_haptic(26)
		_trigger_flash(Color("b8ff65"), 0.08)


func _respawn_from_checkpoint() -> void:
	respawn_left -= 1
	player_pos = checkpoint_pos
	player_velocity = Vector2.ZERO
	checkpoint_recovery_timer = 0.82
	checkpoint_recovery_pos = checkpoint_pos
	checkpoint_recovery_kind = "respawn"
	elapsed_time += 0.7
	_pulse_haptic(36, true)
	_trigger_flash(Color("ffc857"), 0.1)
	_reactivate_drop_platforms()
	_update_play_labels()
	queue_redraw()


func _reactivate_drop_platforms() -> void:
	for index in range(platforms.size()):
		var platform: Dictionary = platforms[index]
		if str(platform.get("kind", "")) != "drop":
			continue
		platform["active"] = true
		platform["triggered"] = false
		platform["drop_timer"] = 0.0
		platforms[index] = platform


func _platform_rect(platform: Dictionary) -> Rect2:
	var rect: Rect2 = platform.get("base_rect", Rect2())
	if str(platform.get("kind", "")) == "swing":
		rect.position.x += sin(elapsed_time * 2.3 + float(platform.get("phase", 0.0))) * 22.0
	return rect


func _is_grounded() -> bool:
	for platform in platforms:
		if not bool(platform.get("active", true)):
			continue
		var rect := _platform_rect(platform)
		if player_pos.x >= rect.position.x - 18.0 and player_pos.x <= rect.position.x + rect.size.x + 18.0:
			if absf(player_pos.y - rect.position.y) < 3.0:
				return true
	return false


func _try_jump_action() -> bool:
	if mode != "play" or not _is_grounded():
		return false
	player_velocity.y = BASE_JUMP_SPEED
	_pulse_haptic(16)
	_play_sfx("parkour_jump")
	_trigger_flash(Color("57e3ff"), 0.08)
	_refresh_touch_controls()
	return true


func _win_stage() -> void:
	var medal := _calculate_medal(elapsed_time, active_stage.get("medal_targets", []))
	var base_reward := int(active_stage.get("reward", 40))
	var bonus_reward := int(active_stage.get("style_bonus_reward", 0)) + medal * 6 + run_style_points
	SaveBus.set_value("style_points", int(SaveBus.get_value("style_points", 0)) + base_reward + bonus_reward)
	_store_stage_result(current_stage_id, medal, elapsed_time)
	_unlock_parkour_training_milestones(active_stage, medal, false)
	var next_note: String = _record_parkour_training_note(active_stage, true, medal)
	var unlocked_rewards := _claim_completed_zone_rewards()
	SaveBus.bump_to_stage(min(current_stage_id + 1, library.stage_count()))
	result_state = "win"

	if unlocked_rewards.is_empty():
		menu_notice_key = "parkour.info.cleared"
		menu_notice_params = {
			"time": _format_time(elapsed_time),
			"medal": _medal_name(medal),
			"reward": base_reward,
			"bonus": bonus_reward,
			"next": next_note,
		}
	else:
		var reward_info: Dictionary = unlocked_rewards[0]
		menu_notice_key = "parkour.info.zone_reward"
		menu_notice_params = {
			"time": _format_time(elapsed_time),
			"zone": _zone_text(int(reward_info.get("zone_id", active_stage.get("zone_id", 1)))),
			"reward": base_reward,
			"bonus": bonus_reward,
			"costume": _costume_name(str(reward_info.get("costume", ""))),
			"next": next_note,
		}
	result_state = "zone_reward"
	result_pulse = 1.0
	_play_sfx("parkour_goal")
	_pulse_haptic(48, true)
	_start_stunt_pulse("win", Color("b8ff65"), 1.0)
	_trigger_flash(Color("b8ff65"), 0.16)

	_refresh_stage_selector(min(current_stage_id + 1, library.stage_count()))
	_show_menu()


func _fail_stage() -> void:
	var failed_pos := player_pos
	var failed_stage_id := current_stage_id
	var clip_label: String = _record_fail_clip(active_stage, elapsed_time, failed_pos)
	_unlock_parkour_training_milestones(active_stage, 0, true)
	var next_note: String = _record_parkour_training_note(active_stage, false, 0)
	menu_notice_key = "parkour.info.failed"
	menu_notice_params = {
		"style": _translate_fail_style(str(active_stage.get("fail_style", "dust"))),
		"time": _format_time(elapsed_time),
		"checkpoint": _checkpoint_status_text(),
		"clip": clip_label,
		"next": next_note,
	}
	result_state = "fail"
	result_pulse = 1.0
	fail_feedback_timer = 1.0
	_play_sfx("parkour_fail")
	_pulse_haptic(70, true)
	_start_stunt_pulse("fail", Color("ff6b57"), 1.0)
	_trigger_flash(Color("ff6b57"), 0.14)
	_refresh_stage_selector(current_stage_id)
	_show_menu()
	fail_ghost_pos = failed_pos
	fail_ghost_stage_id = failed_stage_id
	fail_ghost_timer = 1.0 * _motion_fx_scale()
	fail_feedback_timer = maxf(fail_feedback_timer, 0.72 * _motion_fx_scale())
	queue_redraw()


func _refresh_stage_selector(preferred_stage_id: int = -1) -> void:
	stage_selector.clear()
	var unlocked := int(SaveBus.get_value("highest_stage", 1))
	var progression_key := "progression_node_label_tr" if LocaleBus.get_locale() == "tr" else "progression_node_label_en"
	for stage in library.stage_list():
		var stage_id := int(stage.get("stage_id", 1))
		if stage_id > unlocked:
			break
		stage_selector.add_item(
			"%s | %s | %s | %s"
			% [
				stage.get("display_name", ""),
				_translate_pack(str(stage.get("obstacle_pack", "short_gap"))),
				_medal_badge(_get_best_medal(stage_id)),
				stage.get(progression_key, ""),
			],
			stage_id
		)

	var fallback_stage_id := preferred_stage_id
	if fallback_stage_id < 1:
		fallback_stage_id = int(SaveBus.get_value("last_stage", 1))
	_select_stage_selector_id(fallback_stage_id)
	_update_preview_stage()


func _select_stage_selector_id(stage_id: int) -> void:
	if stage_selector.get_item_count() == 0:
		return
	for index in range(stage_selector.get_item_count()):
		if stage_selector.get_item_id(index) == stage_id:
			stage_selector.select(index)
			return
	stage_selector.select(max(stage_selector.get_item_count() - 1, 0))


func _update_preview_stage() -> void:
	if stage_selector.get_item_count() == 0:
		preview_stage_id = 1
		preview_stage = {}
		return
	preview_stage_id = stage_selector.get_selected_id()
	preview_stage = library.get_stage(preview_stage_id)


func _on_stage_selector_changed(index: int) -> void:
	if index < 0:
		return
	preview_stage_id = stage_selector.get_item_id(index)
	preview_stage = library.get_stage(preview_stage_id)
	_play_sfx("ui_select")
	_pulse_haptic(8)
	if mode == "menu":
		_apply_locale()
		queue_redraw()


func _on_start_pressed() -> void:
	if stage_selector.get_item_count() == 0:
		return
	_play_sfx("ui_confirm")
	_pulse_haptic(12)
	_start_stage(stage_selector.get_selected_id())


func _on_retry_pressed() -> void:
	_play_sfx("ui_confirm")
	_pulse_haptic(12)
	_start_stage(current_stage_id)


func _on_language_pressed() -> void:
	_play_sfx("ui_select")
	_pulse_haptic(10)
	LocaleBus.toggle_locale()


func _on_haptics_pressed() -> void:
	_set_haptics_enabled(not haptics_enabled)


func _on_motion_pressed() -> void:
	_set_motion_fx_enabled(not motion_fx_enabled)


func _on_touch_left_down() -> void:
	if mode != "play":
		return
	touch_move_axis = -1.0
	_pulse_haptic(8)
	_refresh_touch_controls()


func _on_touch_right_down() -> void:
	if mode != "play":
		return
	touch_move_axis = 1.0
	_pulse_haptic(8)
	_refresh_touch_controls()


func _on_touch_move_released() -> void:
	touch_move_axis = 0.0
	_refresh_touch_controls()


func _on_touch_jump_pressed() -> void:
	_try_jump_action()


func _on_locale_changed(_locale: String) -> void:
	_apply_locale()


func _apply_locale() -> void:
	start_button.text = _t("common.button.start_stage")
	retry_button.text = _t("common.button.retry")
	language_button.text = _t(
		"common.language_toggle",
		{"locale": _t("common.locale.%s" % LocaleBus.get_locale())}
	)
	title_label.text = _t("parkour.title")
	_refresh_stage_selector(preview_stage_id if mode == "menu" else current_stage_id)
	_apply_ui_theme(active_stage if mode == "play" else preview_stage)
	_refresh_feedback_buttons()
	_refresh_touch_controls()

	if mode == "play" and not active_stage.is_empty():
		_update_play_labels()
	else:
		status_label.text = _t(
			"parkour.menu.status",
			{
				"style_points": int(SaveBus.get_value("style_points", 0)),
				"zones": _completed_zone_count(),
				"total": int(library.config.get("zone_count", 8)),
				"costumes": _saved_string_array("unlocked_costumes").size(),
				"clips": _saved_array("fail_gallery").size(),
				"milestones": _saved_string_array("training_milestones").size(),
			}
		)
		info_label.text = _t(menu_notice_key, menu_notice_params)
		detail_label.text = _build_menu_detail()
	_update_result_card()


func _update_play_labels() -> void:
	var medal := _calculate_medal(elapsed_time, active_stage.get("medal_targets", []))
	status_label.text = _t(
		"parkour.status.play",
		{
			"stage": active_stage.get("display_name", "Z1-01"),
			"time": _format_time(elapsed_time),
			"medal": _medal_name(medal),
			"respawns": respawn_left,
		}
	)
	info_label.text = _t(
		"parkour.info.play",
		{
			"lesson": _lesson_text(active_stage),
			"pack": _translate_pack(str(active_stage.get("obstacle_pack", "short_gap"))),
			"style": _translate_fail_style(str(active_stage.get("fail_style", "dust"))),
			"checkpoint": _checkpoint_status_text(),
			"fake_finish": _fake_finish_status_text(),
		}
	)
	info_label.text += "\n" + _stage_brief_text(active_stage)
	var medals: Array = active_stage.get("medal_targets", [0, 0, 0])
	detail_label.text = _t(
		"parkour.info.goals",
		{
			"bronze": int(medals[0]),
			"silver": int(medals[1]),
			"gold": int(medals[2]),
			"best": _best_summary(current_stage_id),
			"reward": int(active_stage.get("reward", 0)) + int(active_stage.get("style_bonus_reward", 0)) + run_style_points,
		}
	)
	if near_miss_count > 0 or run_style_points > 0:
		detail_label.text += " | " + _risk_style_status_text(active_stage)


func _build_menu_detail() -> String:
	if preview_stage.is_empty():
		return ""
	var lines: Array[String] = []
	lines.append(
		_t(
			"parkour.preview.detail",
			{
				"stage": preview_stage.get("display_name", "Z1-01"),
				"zone": _zone_text(int(preview_stage.get("zone_id", 1))),
				"lesson": _lesson_text(preview_stage),
				"pack": _translate_pack(str(preview_stage.get("obstacle_pack", "short_gap"))),
				"style": _translate_fail_style(str(preview_stage.get("fail_style", "dust"))),
				"goal": int(preview_stage.get("target_duration_seconds", 25)),
				"checkpoint": _preview_checkpoint_text(preview_stage),
				"best": _best_summary(int(preview_stage.get("stage_id", 1))),
			}
		)
	)
	lines.append(_preview_reward_line(preview_stage))
	lines.append(_menu_loadout_line())
	lines.append(_fail_gallery_line())
	lines.append(_training_milestone_line())
	lines.append(_training_note_line())
	lines.append(_stage_brief_text(preview_stage))
	return "\n".join(lines)


func _risk_style_status_text(stage: Dictionary) -> String:
	if LocaleBus.get_locale() == "tr":
		return "Risk %s/6 | Stil +%s | Kenar %s" % [_route_danger_level(stage), run_style_points, near_miss_count]
	return "Risk %s/6 | Style +%s | Edge %s" % [_route_danger_level(stage), run_style_points, near_miss_count]


func _preview_reward_line(stage: Dictionary) -> String:
	var zone_id := int(stage.get("zone_id", 1))
	var reward: Dictionary = _zone_reward(zone_id)
	if reward.is_empty():
		return ""
	var params := {
		"zone": _zone_text(zone_id),
		"cleared": _zone_clear_count(zone_id),
		"total": ZONE_STAGE_COUNT,
		"costume": _costume_name(str(reward.get("costume", ""))),
	}
	if _is_zone_complete(zone_id):
		return _t("parkour.preview.reward_done", params)
	return _t("parkour.preview.reward_progress", params)


func _menu_loadout_line() -> String:
	var active_costume := _latest_unlock_id("unlocked_costumes", "starter_tracksuit")
	var next_zone := _next_locked_zone_id()
	if next_zone <= 0:
		return _t("parkour.menu.loadout_complete", {"costume": _costume_name(active_costume), "clips": _saved_array("fail_gallery").size()})
	var reward: Dictionary = _zone_reward(next_zone)
	return _t(
		"parkour.menu.loadout",
		{
			"costume": _costume_name(active_costume),
			"clips": _saved_array("fail_gallery").size(),
			"zone": _zone_text(next_zone),
			"next_costume": _costume_name(str(reward.get("costume", "starter_tracksuit"))),
		}
	)


func _calculate_medal(elapsed: float, medal_targets: Array) -> int:
	if medal_targets.size() < 3:
		return 0
	var earned := 0
	for target in medal_targets:
		if elapsed <= float(target):
			earned += 1
	return earned


func _medal_name(medal: int) -> String:
	match medal:
		3:
			return _t("parkour.medal.gold")
		2:
			return _t("parkour.medal.silver")
		1:
			return _t("parkour.medal.bronze")
		_:
			return _t("parkour.medal.none")


func _medal_badge(medal: int) -> String:
	match medal:
		3:
			return "G"
		2:
			return "S"
		1:
			return "B"
		_:
			return "--"


func _store_stage_result(stage_id: int, medal: int, elapsed: float) -> void:
	var best_medals := _saved_dict("best_medals")
	var stage_key := str(stage_id)
	best_medals[stage_key] = max(int(best_medals.get(stage_key, 0)), medal)
	SaveBus.set_value("best_medals", best_medals)

	var best_times := _saved_dict("best_times")
	var current_best := float(best_times.get(stage_key, 0.0))
	if current_best <= 0.0 or elapsed < current_best:
		best_times[stage_key] = elapsed
		SaveBus.set_value("best_times", best_times)

	var cleared_stages := _saved_dict("cleared_stages")
	cleared_stages[stage_key] = true
	SaveBus.set_value("cleared_stages", cleared_stages)


func _get_best_medal(stage_id: int) -> int:
	return int(_saved_dict("best_medals").get(str(stage_id), 0))


func _get_best_time(stage_id: int) -> float:
	return float(_saved_dict("best_times").get(str(stage_id), 0.0))


func _record_fail_clip(stage: Dictionary, elapsed: float, failed_pos: Vector2 = Vector2.ZERO) -> String:
	if stage.is_empty():
		return _t("parkour.gallery.none")
	var gallery := _saved_array("fail_gallery")
	var impact_profile := _fail_impact_profile(stage, failed_pos, near_miss_count)
	var clip := {
		"stage": int(stage.get("stage_id", current_stage_id)),
		"display": str(stage.get("display_name", "Z1-01")),
		"zone": int(stage.get("zone_id", 1)),
		"style": str(stage.get("fail_style", "dust")),
		"pack": str(stage.get("obstacle_pack", "short_gap")),
		"time": elapsed,
		"near_miss": near_miss_count,
		"style_points": run_style_points,
		"impact_family": str(impact_profile.get("family", "dust_plume")),
		"impact_nodes": int(impact_profile.get("impact_nodes", 0)),
		"impact_debris": int(impact_profile.get("debris_count", 0)),
	}
	gallery.append(clip)
	while gallery.size() > 24:
		gallery.remove_at(0)
	SaveBus.set_value("fail_gallery", gallery)
	return _fail_clip_label(clip)


func _unlock_parkour_training_milestones(stage: Dictionary, medal: int, failed: bool) -> void:
	if failed:
		_add_string_unlock("training_milestones", "fail_clip_review")
		if str(stage.get("obstacle_pack", "")) == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0:
			_add_string_unlock("training_milestones", "fake_finish_read")
		return
	_add_string_unlock("training_milestones", "first_clean_run")
	if medal >= 1:
		_add_string_unlock("training_milestones", "medal_pace")
	if medal >= 3:
		_add_string_unlock("training_milestones", "gold_timing")
	if bool(stage.get("checkpoint", false)):
		_add_string_unlock("training_milestones", "checkpoint_recovery")


func _add_string_unlock(key: String, value: String) -> bool:
	var values := _saved_string_array(key)
	if values.has(value):
		return false
	values.append(value)
	SaveBus.set_value(key, values)
	return true


func _training_milestone_line() -> String:
	var milestones := _saved_string_array("training_milestones")
	if milestones.is_empty():
		return _t("parkour.training.none")
	var latest := str(milestones[milestones.size() - 1])
	return _t(
		"parkour.training.status",
		{
			"count": milestones.size(),
			"latest": _parkour_training_name(latest),
			"next": _parkour_next_training_goal(milestones),
		}
	)


func _parkour_next_training_goal(milestones: Array[String]) -> String:
	for id in ["medal_pace", "gold_timing", "checkpoint_recovery", "fail_clip_review", "fake_finish_read"]:
		if not milestones.has(id):
			return _parkour_training_name(id)
	return _t("parkour.training.next.complete")


func _parkour_training_name(id: String) -> String:
	return _t("parkour.training.%s" % id)


func _record_parkour_training_note(stage: Dictionary, won: bool, medal: int) -> String:
	var note_id := "jump_timing"
	if won:
		if medal < 3:
			note_id = "medal_replay"
		elif bool(stage.get("checkpoint", false)):
			note_id = "checkpoint_speed"
		else:
			note_id = "next_zone"
	else:
		if str(stage.get("obstacle_pack", "")) == "fake_finish" or int(stage.get("fake_finish_index", 0)) > 0:
			note_id = "read_decoy"
		elif bool(stage.get("checkpoint", false)):
			note_id = "use_checkpoint"
	_push_limited_string("training_notes", note_id, 8)
	return _parkour_note_name(note_id)


func _push_limited_string(key: String, value: String, limit: int) -> void:
	var values := _saved_string_array(key)
	values.append(value)
	while values.size() > limit:
		values.remove_at(0)
	SaveBus.set_value(key, values)


func _training_note_line() -> String:
	var notes := _saved_string_array("training_notes")
	if notes.is_empty():
		return _t("parkour.note.none")
	var latest := str(notes[notes.size() - 1])
	return _t("parkour.note.status", {"count": notes.size(), "latest": _parkour_note_name(latest)})


func _parkour_note_name(id: String) -> String:
	return _t("parkour.note.%s" % id)


func _fail_gallery_line() -> String:
	var gallery := _saved_array("fail_gallery")
	if gallery.is_empty():
		return _t("parkour.gallery.none")
	var latest: Dictionary = gallery[gallery.size() - 1]
	return _t(
		"parkour.gallery.status",
		{
			"clips": gallery.size(),
			"latest": _fail_clip_label(latest),
		}
	)


func _fail_clip_label(clip: Dictionary) -> String:
	return _t(
		"parkour.gallery.clip",
		{
			"stage": str(clip.get("display", "Z1-01")),
			"style": _translate_fail_style(str(clip.get("style", "dust"))),
			"time": _format_time(float(clip.get("time", 0.0))),
		}
	)


func _best_summary(stage_id: int) -> String:
	var medal := _get_best_medal(stage_id)
	var time := _get_best_time(stage_id)
	if medal <= 0 or time <= 0.0:
		return _t("parkour.best.none")
	return _t(
		"parkour.best.value",
		{
			"medal": _medal_name(medal),
			"time": _format_time(time),
		}
	)


func _stage_brief_text(stage: Dictionary) -> String:
	if stage.is_empty():
		return ""
	var beat_key := "story_beat_tr" if LocaleBus.get_locale() == "tr" else "story_beat_en"
	var role_key := "store_screenshot_role_tr" if LocaleBus.get_locale() == "tr" else "store_screenshot_role_en"
	var tip_key := "tutorial_tip_tr" if LocaleBus.get_locale() == "tr" else "tutorial_tip_en"
	var showcase_key := "store_showcase_title_tr" if LocaleBus.get_locale() == "tr" else "store_showcase_title_en"
	var chapter_key := "story_chapter_tr" if LocaleBus.get_locale() == "tr" else "story_chapter_en"
	var rival_key := "story_rival_tr" if LocaleBus.get_locale() == "tr" else "story_rival_en"
	var mood_key := "story_mood_tr" if LocaleBus.get_locale() == "tr" else "story_mood_en"
	var stakes_key := "story_stakes_tr" if LocaleBus.get_locale() == "tr" else "story_stakes_en"
	var identity_key := "setpiece_identity_tr" if LocaleBus.get_locale() == "tr" else "setpiece_identity_en"
	var actor_key := "setpiece_actor_tr" if LocaleBus.get_locale() == "tr" else "setpiece_actor_en"
	var action_key := "setpiece_action_tr" if LocaleBus.get_locale() == "tr" else "setpiece_action_en"
	var ambient_key := "ambient_detail_tr" if LocaleBus.get_locale() == "tr" else "ambient_detail_en"
	var callout_key := "challenge_callout_tr" if LocaleBus.get_locale() == "tr" else "challenge_callout_en"
	var reward_key := "reward_flavor_tr" if LocaleBus.get_locale() == "tr" else "reward_flavor_en"
	var mastery_title_key := "mastery_contract_title_tr" if LocaleBus.get_locale() == "tr" else "mastery_contract_title_en"
	var mastery_primary_key := "mastery_primary_tr" if LocaleBus.get_locale() == "tr" else "mastery_primary_en"
	var mastery_secondary_key := "mastery_secondary_tr" if LocaleBus.get_locale() == "tr" else "mastery_secondary_en"
	var mastery_reward_key := "mastery_reward_tr" if LocaleBus.get_locale() == "tr" else "mastery_reward_en"
	var mastery_pressure_key := "mastery_pressure_tr" if LocaleBus.get_locale() == "tr" else "mastery_pressure_en"
	var audio_title_key := "audio_card_title_tr" if LocaleBus.get_locale() == "tr" else "audio_card_title_en"
	var audio_mood_key := "audio_mood_tr" if LocaleBus.get_locale() == "tr" else "audio_mood_en"
	var audio_layer_key := "audio_layer_tr" if LocaleBus.get_locale() == "tr" else "audio_layer_en"
	var audio_event_key := "audio_event_cue_tr" if LocaleBus.get_locale() == "tr" else "audio_event_cue_en"
	var progression_title_key := "progression_map_title_tr" if LocaleBus.get_locale() == "tr" else "progression_map_title_en"
	var progression_node_key := "progression_node_label_tr" if LocaleBus.get_locale() == "tr" else "progression_node_label_en"
	var progression_route_key := "progression_route_hint_tr" if LocaleBus.get_locale() == "tr" else "progression_route_hint_en"
	var progression_unlock_key := "progression_unlock_hint_tr" if LocaleBus.get_locale() == "tr" else "progression_unlock_hint_en"
	var beat := str(stage.get(beat_key, ""))
	if beat.is_empty():
		return ""
	return "%s | Arc: %s | Stakes: %s | Rival: %s | Mood: %s | Setpiece: %s | Actor: %s | Action: %s | Ambient: %s | Callout: %s | Reward: %s | Mastery: %s | Primary: %s | Secondary: %s | Pressure: %s | Mastery Reward: %s | Audio: %s | Audio Mood: %s | Audio Layer: %s | Audio Cue: %s | Stinger: %s | Map: %s | Node: %s | Route: %s | Unlock: %s | Visual: %s | Focus: %s | Shot: %s | Showcase: %s | Tip: %s" % [
		beat,
		stage.get(chapter_key, ""),
		stage.get(stakes_key, ""),
		stage.get(rival_key, ""),
		stage.get(mood_key, ""),
		stage.get(identity_key, stage.get("setpiece_hook", "")),
		stage.get(actor_key, ""),
		stage.get(action_key, ""),
		stage.get(ambient_key, ""),
		stage.get(callout_key, ""),
		stage.get(reward_key, ""),
		stage.get(mastery_title_key, ""),
		stage.get(mastery_primary_key, ""),
		stage.get(mastery_secondary_key, ""),
		stage.get(mastery_pressure_key, ""),
		stage.get(mastery_reward_key, ""),
		stage.get(audio_title_key, ""),
		stage.get(audio_mood_key, ""),
		stage.get(audio_layer_key, ""),
		stage.get(audio_event_key, ""),
		stage.get("stage_start_stinger", ""),
		stage.get(progression_title_key, ""),
		stage.get(progression_node_key, ""),
		stage.get(progression_route_key, ""),
		stage.get(progression_unlock_key, ""),
		stage.get("visual_hook", ""),
		stage.get("playtest_focus", ""),
		stage.get(role_key, ""),
		stage.get(showcase_key, ""),
		stage.get(tip_key, ""),
	]


func _claim_completed_zone_rewards() -> Array:
	var claimed_zones := _saved_string_array("claimed_zone_rewards")
	var unlocked_costumes := _saved_string_array("unlocked_costumes")
	var unlocked_rewards: Array = []
	var changed := false
	for zone_id in range(1, int(library.config.get("zone_count", 8)) + 1):
		var zone_key := str(zone_id)
		if claimed_zones.has(zone_key):
			continue
		if not _is_zone_complete(zone_id):
			continue
		var reward: Dictionary = _zone_reward(zone_id)
		claimed_zones.append(zone_key)
		if not unlocked_costumes.has(str(reward.get("costume", ""))):
			unlocked_costumes.append(str(reward.get("costume", "")))
		unlocked_rewards.append(
			{
				"zone_id": zone_id,
				"costume": str(reward.get("costume", "")),
			}
		)
		changed = true
	if changed:
		SaveBus.set_value("claimed_zone_rewards", claimed_zones)
		SaveBus.set_value("unlocked_costumes", unlocked_costumes)
	return unlocked_rewards


func _completed_zone_count() -> int:
	var cleared := 0
	for zone_id in range(1, int(library.config.get("zone_count", 8)) + 1):
		if _is_zone_complete(zone_id):
			cleared += 1
	return cleared


func _is_zone_complete(zone_id: int) -> bool:
	var cleared_stages := _saved_dict("cleared_stages")
	var start_stage := (zone_id - 1) * ZONE_STAGE_COUNT + 1
	for stage_id in range(start_stage, start_stage + ZONE_STAGE_COUNT):
		if not bool(cleared_stages.get(str(stage_id), false)):
			return false
	return true


func _zone_clear_count(zone_id: int) -> int:
	var cleared_stages := _saved_dict("cleared_stages")
	var start_stage := (zone_id - 1) * ZONE_STAGE_COUNT + 1
	var cleared := 0
	for stage_id in range(start_stage, start_stage + ZONE_STAGE_COUNT):
		if bool(cleared_stages.get(str(stage_id), false)):
			cleared += 1
	return cleared


func _next_locked_zone_id() -> int:
	for zone_id in range(1, int(library.config.get("zone_count", 8)) + 1):
		if not _is_zone_complete(zone_id):
			return zone_id
	return -1


func _zone_reward(zone_id: int) -> Dictionary:
	return ZONE_REWARD_TRACK.get(zone_id, ZONE_REWARD_TRACK.get(((zone_id - 1) % ZONE_REWARD_TRACK.size()) + 1, {}))


func _latest_unlock_id(key: String, fallback: String) -> String:
	var values := _saved_string_array(key)
	if values.is_empty():
		return fallback
	return values[values.size() - 1]


func _saved_dict(key: String) -> Dictionary:
	var payload = SaveBus.get_value(key, {})
	if payload is Dictionary:
		return payload.duplicate(true)
	return {}


func _saved_array(key: String) -> Array:
	var payload = SaveBus.get_value(key, [])
	if payload is Array:
		return payload.duplicate(true)
	return []


func _saved_string_array(key: String) -> Array[String]:
	var payload = SaveBus.get_value(key, [])
	if payload is Array:
		var values: Array[String] = []
		for item in payload:
			values.append(str(item))
		return values
	return []


func _lesson_text(stage: Dictionary) -> String:
	return _t("parkour.lesson.%s" % str(stage.get("lesson_key", "steady_stride")))


func _zone_text(zone_id: int) -> String:
	return _t("parkour.zone.%s" % zone_id)


func _costume_name(costume_id: String) -> String:
	return _t("parkour.costume.%s" % costume_id)


func _translate_pack(pack_name: String) -> String:
	return _t("parkour.obstacle_pack.%s" % pack_name)


func _translate_fail_style(style_name: String) -> String:
	return _t("parkour.fail_style.%s" % style_name)


func _checkpoint_status_text() -> String:
	if not bool(active_stage.get("checkpoint", false)):
		return _t("parkour.checkpoint.none")
	if checkpoint_active:
		return _t("parkour.checkpoint.live", {"respawns": respawn_left})
	return _t("parkour.checkpoint.ahead")


func _preview_checkpoint_text(stage: Dictionary) -> String:
	if not bool(stage.get("checkpoint", false)):
		return _t("parkour.checkpoint.none")
	return _t("parkour.checkpoint.preview")


func _fake_finish_status_text() -> String:
	if int(active_stage.get("fake_finish_index", 0)) <= 0:
		return _t("parkour.fake_finish.none")
	if fake_finish_triggered:
		return _t("parkour.fake_finish.triggered")
	return _t("parkour.fake_finish.ahead")


func _format_time(value: float) -> String:
	return "%.1f" % value


func _trigger_flash(color: Color, alpha: float) -> void:
	flash_color = color
	flash_alpha = maxf(flash_alpha, minf(alpha * _motion_fx_scale(), 0.08 if not motion_fx_enabled else 0.28))
	queue_redraw()


func _start_stunt_pulse(kind: String, color: Color, strength: float) -> void:
	var scaled_strength := strength * _motion_fx_scale()
	if strength >= stunt_pulse_timer:
		stunt_pulse_kind = kind
		stunt_pulse_color = color
	stunt_pulse_timer = maxf(stunt_pulse_timer, scaled_strength)
	match kind:
		"checkpoint":
			_add_stunt_shake(2.4)
		"fake_finish":
			_add_stunt_shake(5.8)
		"fail":
			_add_stunt_shake(8.5)
		_:
			_add_stunt_shake(5.6)
	queue_redraw()


func _add_stunt_shake(amount: float) -> void:
	if not motion_fx_enabled:
		return
	stunt_shake = maxf(stunt_shake, amount)


func _motion_fx_scale() -> float:
	return 1.0 if motion_fx_enabled else 0.35


func _pulse_haptic(duration_ms: int, force: bool = false) -> void:
	if not haptics_enabled or duration_ms <= 0:
		return
	if haptic_cooldown > 0.0 and not force:
		return
	haptic_cooldown = 0.08 if not force else 0.14
	Input.vibrate_handheld(duration_ms)


func _set_haptics_enabled(enabled: bool, with_feedback: bool = true) -> void:
	if haptics_enabled == enabled:
		return
	haptics_enabled = enabled
	SaveBus.set_value("haptics_enabled", haptics_enabled)
	_refresh_feedback_buttons()
	if with_feedback:
		_play_sfx("ui_select")
		_pulse_haptic(18, true)


func _set_motion_fx_enabled(enabled: bool, with_feedback: bool = true) -> void:
	if motion_fx_enabled == enabled:
		return
	motion_fx_enabled = enabled
	SaveBus.set_value("motion_fx_enabled", motion_fx_enabled)
	if not motion_fx_enabled:
		stunt_shake = 0.0
		result_pulse = minf(result_pulse, 0.22)
		fail_feedback_timer = minf(fail_feedback_timer, 0.22)
		near_miss_timer = minf(near_miss_timer, 0.18)
		fail_ghost_timer = minf(fail_ghost_timer, 0.22)
	_refresh_feedback_buttons()
	queue_redraw()
	if with_feedback:
		_play_sfx("ui_select")
		_pulse_haptic(14)


func _refresh_feedback_buttons() -> void:
	if haptics_button == null or motion_button == null:
		return
	haptics_button.text = _t("parkour.settings.haptics_on" if haptics_enabled else "parkour.settings.haptics_off")
	motion_button.text = _t("parkour.settings.motion_full" if motion_fx_enabled else "parkour.settings.motion_reduced")
	var stage_ref := active_stage if mode == "play" else preview_stage
	var palette := _zone_palette(stage_ref)
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ff5fd2"))
	_style_button(haptics_button, accent if haptics_enabled else Color("2d3544"), Color("10141f") if haptics_enabled else Color("f5f7fc"), trim)
	_style_button(motion_button, trim if motion_fx_enabled else Color("2d3544"), Color("10141f") if motion_fx_enabled else Color("f5f7fc"), accent)


func _saved_bool(key: String, fallback: bool) -> bool:
	var payload = SaveBus.get_value(key, fallback)
	if payload is bool:
		return bool(payload)
	if payload is int:
		return int(payload) != 0
	if payload is float:
		return not is_zero_approx(float(payload))
	if payload is String:
		var lowered := str(payload).to_lower()
		return lowered in ["true", "1", "yes", "on"]
	return fallback


func _stunt_shake_offset() -> Vector2:
	if stunt_shake <= 0.0:
		return Vector2.ZERO
	return Vector2(sin(ambient_phase * 55.0), cos(ambient_phase * 49.0)) * stunt_shake


func _update_result_card() -> void:
	if mode == "play" or result_state == "":
		result_backdrop.visible = false
		result_panel.visible = false
		return
	var accent := Color("57e3ff")
	var title_key := "parkour.result.fail_title"
	var hint_key := "parkour.result.fail_hint"
	if result_state == "win":
		accent = Color("b8ff65")
		title_key = "parkour.result.win_title"
		hint_key = "parkour.result.win_hint"
	elif result_state == "zone_reward":
		accent = Color("ffc857")
		title_key = "parkour.result.zone_reward_title"
		hint_key = "parkour.result.zone_reward_hint"
	result_backdrop.visible = true
	result_panel.visible = true
	_apply_result_panel_theme(accent)
	result_title_label.text = _t(title_key)
	result_summary_label.text = _t(menu_notice_key, menu_notice_params)
	result_hint_label.text = _t(hint_key)


func _apply_result_panel_theme(accent: Color) -> void:
	var style_box = result_panel.get_theme_stylebox("panel")
	if style_box is StyleBoxFlat:
		var panel_style: StyleBoxFlat = style_box.duplicate()
		panel_style.border_color = accent
		result_panel.add_theme_stylebox_override("panel", panel_style)
	result_title_label.label_settings = _label_settings(28, accent)


func _zone_palette(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return ZONE_THEME_PALETTES.get("warmup_roofs", {})
	return ZONE_THEME_PALETTES.get(str(stage.get("theme_id", "warmup_roofs")), ZONE_THEME_PALETTES.get("warmup_roofs", {}))


func _active_costume_palette() -> Dictionary:
	var costume := _active_costume_id()
	return COSTUME_PALETTES.get(costume, COSTUME_PALETTES.get("starter_tracksuit", {}))


func _active_costume_id() -> String:
	return _latest_unlock_id("unlocked_costumes", "starter_tracksuit")


func _draw_player() -> void:
	var costume_id := _active_costume_id()
	var costume := _active_costume_palette()
	var body_color: Color = costume.get("body", Color("57e3ff"))
	var head_color: Color = costume.get("head", Color("ff5fd2"))
	var trim_color: Color = costume.get("trim", Color("f5f7fc"))
	var speed_ratio := clampf(absf(player_velocity.x) / 320.0, 0.0, 1.0)
	var airborne := 0.0 if _is_grounded() else 1.0
	var fail_pose := 1.0 if mode != "play" and result_state == "fail" else 0.0
	var lean := clampf(player_velocity.x / 520.0, -0.42, 0.42) + fail_pose * 0.55
	var run_cycle := sin(ambient_phase * (8.0 + speed_ratio * 5.0))
	var squash_y := 1.0 + airborne * 0.12 - fail_pose * 0.22
	var squash_x := 1.0 - airborne * 0.06 + fail_pose * 0.36
	var body_center := Vector2(player_pos.x + lean * 14.0, player_pos.y - PLAYER_HEIGHT * 0.5 + run_cycle * 2.0 * speed_ratio)
	var body_size := Vector2(PLAYER_HALF_WIDTH * 2.0 * squash_x, PLAYER_HEIGHT * squash_y)
	var body_rect := Rect2(body_center - body_size * 0.5, body_size)
	var stage_ref := active_stage if mode == "play" else preview_stage
	_draw_stunt_pose_flair(body_rect, _stunt_pose_profile(stage_ref), body_color, trim_color, head_color, speed_ratio, airborne, fail_pose)
	PremiumCanvas.draw_shadow(self, Vector2(player_pos.x, player_pos.y + 5.0), Vector2(70.0, 14.0), 0.26)
	if absf(player_velocity.x) > 120.0:
		PremiumCanvas.draw_action_trails(self, body_rect.get_center(), Vector2(player_velocity.x, 0.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.28), ambient_phase, 4, 78.0)
		for trail in range(2):
			var alpha := 0.16 - trail * 0.05
			draw_rect(Rect2(body_rect.position.x - float(trail + 1) * player_velocity.x * 0.03, body_rect.position.y, body_rect.size.x, body_rect.size.y), Color(body_color.r, body_color.g, body_color.b, alpha))
	PremiumCanvas.draw_radial_glow(self, body_rect.get_center(), 58.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.10), 4)
	if not _is_grounded():
		PremiumCanvas.draw_star_sparkle(self, body_rect.position + Vector2(body_rect.size.x + 18.0, 6.0), 12.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.24), ambient_phase * 2.0, 4)
	PremiumCanvas.draw_capsule(self, body_rect.get_center() + Vector2(-30.0 - run_cycle * 6.0, 2.0 + fail_pose * 10.0), Vector2(14.0, 48.0), trim_color, Color("10141f"), 2.5)
	PremiumCanvas.draw_capsule(self, body_rect.get_center() + Vector2(30.0 + run_cycle * 6.0, -2.0 - fail_pose * 8.0), Vector2(14.0, 48.0), trim_color.darkened(0.08), Color("10141f"), 2.5)
	draw_rect(body_rect, body_color)
	PremiumCanvas.draw_gloss_sweep(self, body_rect, Color(1.0, 1.0, 1.0, 0.13), ambient_phase * 1.6, 38.0)
	draw_rect(body_rect, Color("10141f"), false, 3.0)
	draw_rect(Rect2(body_rect.position.x + 6.0, body_rect.position.y + 18.0, body_rect.size.x - 12.0, 10.0), trim_color)
	draw_rect(Rect2(body_rect.position.x + 8.0, body_rect.position.y + 34.0, body_rect.size.x - 16.0, 6.0), Color(1.0, 1.0, 1.0, 0.16))
	draw_rect(Rect2(body_rect.position.x - 4.0 + run_cycle * 4.0, body_rect.end.y - 10.0, 14.0, 13.0), Color("10141f"))
	draw_rect(Rect2(body_rect.end.x - 10.0 - run_cycle * 4.0, body_rect.end.y - 10.0, 14.0, 13.0), Color("10141f"))
	draw_rect(Rect2(body_rect.position.x - 12.0 + run_cycle * 8.0, body_rect.end.y + 3.0, 24.0, 7.0), trim_color.darkened(0.18))
	draw_rect(Rect2(body_rect.end.x - 12.0 - run_cycle * 8.0, body_rect.end.y + 3.0, 24.0, 7.0), trim_color.darkened(0.12))
	var head_center := Vector2(body_rect.get_center().x + lean * 18.0, body_rect.position.y - 18.0 - airborne * 6.0 + fail_pose * 18.0)
	draw_circle(head_center, 18.0, head_color)
	draw_circle(head_center, 20.0, Color("10141f"), false, 3.0)
	draw_rect(Rect2(head_center.x - 12.0, head_center.y + 4.0, 24.0, 6.0), Color(0.05, 0.07, 0.12, 0.45))
	draw_circle(head_center + Vector2(-6.0, -2.0), 2.8, trim_color)
	draw_circle(head_center + Vector2(6.0, -2.0), 2.8, trim_color)
	_draw_parkour_articulated_identity(body_rect, head_center, costume_id, body_color, head_color, trim_color, speed_ratio, airborne, fail_pose, run_cycle)
	_draw_parkour_surface_contact_motion(body_rect, body_color, trim_color, speed_ratio, airborne, run_cycle)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		current_stage_id % 16,
		Rect2(body_rect.position.x - 16.0, body_rect.position.y - 20.0, body_rect.size.x + 32.0, body_rect.size.y + 48.0),
		Color(1.0, 1.0, 1.0, 0.40)
	)


func _draw_parkour_articulated_identity(body_rect: Rect2, head_center: Vector2, costume_id: String, body_color: Color, head_color: Color, trim_color: Color, speed_ratio: float, airborne: float, fail_pose: float, run_cycle: float) -> void:
	var direction := 1.0 if player_velocity.x >= 0.0 else -1.0
	var shoulder_left := body_rect.position + Vector2(4.0, 18.0)
	var shoulder_right := body_rect.position + Vector2(body_rect.size.x - 4.0, 18.0)
	var hip_left := body_rect.position + Vector2(body_rect.size.x * 0.34, body_rect.size.y - 12.0)
	var hip_right := body_rect.position + Vector2(body_rect.size.x * 0.66, body_rect.size.y - 12.0)
	var elbow_left := shoulder_left + Vector2(-21.0 - run_cycle * 8.0, 18.0 + run_cycle * 9.0)
	var elbow_right := shoulder_right + Vector2(21.0 + run_cycle * 8.0, 18.0 - run_cycle * 9.0)
	var hand_left := elbow_left + Vector2(-14.0, 19.0 + run_cycle * 8.0)
	var hand_right := elbow_right + Vector2(14.0, 19.0 - run_cycle * 8.0)
	var knee_left := hip_left + Vector2(-8.0 + run_cycle * 18.0, 28.0)
	var knee_right := hip_right + Vector2(8.0 - run_cycle * 18.0, 28.0)
	var foot_left := knee_left + Vector2(-7.0 + run_cycle * 20.0, 24.0)
	var foot_right := knee_right + Vector2(7.0 - run_cycle * 20.0, 24.0)
	if airborne > 0.5:
		elbow_left = shoulder_left + Vector2(-28.0, -12.0)
		elbow_right = shoulder_right + Vector2(30.0, -10.0)
		hand_left = elbow_left + Vector2(-12.0, -22.0)
		hand_right = elbow_right + Vector2(12.0, -20.0)
		knee_left = hip_left + Vector2(-22.0, 14.0)
		knee_right = hip_right + Vector2(24.0, 16.0)
		foot_left = knee_left + Vector2(16.0, 17.0)
		foot_right = knee_right + Vector2(-15.0, 18.0)
	if fail_pose > 0.5:
		elbow_left = shoulder_left + Vector2(-30.0, 12.0)
		elbow_right = shoulder_right + Vector2(35.0, -8.0)
		hand_left = elbow_left + Vector2(-24.0, 10.0)
		hand_right = elbow_right + Vector2(25.0, -12.0)
		knee_left = hip_left + Vector2(-26.0, 20.0)
		knee_right = hip_right + Vector2(28.0, 10.0)
		foot_left = knee_left + Vector2(-18.0, 10.0)
		foot_right = knee_right + Vector2(20.0, -4.0)
	_draw_parkour_jointed_limb(shoulder_left, elbow_left, hand_left, trim_color, head_color, 5.5)
	_draw_parkour_jointed_limb(shoulder_right, elbow_right, hand_right, trim_color.darkened(0.08), head_color, 5.5)
	_draw_parkour_jointed_limb(hip_left, knee_left, foot_left, body_color.darkened(0.12), trim_color, 6.4)
	_draw_parkour_jointed_limb(hip_right, knee_right, foot_right, body_color.darkened(0.18), trim_color, 6.4)
	for shoe in [foot_left, foot_right]:
		var shoe_pos: Vector2 = shoe
		draw_line(shoe_pos + Vector2(-direction * 12.0, 2.0), shoe_pos + Vector2(direction * 17.0, 2.0), Color("10141f", 0.86), 8.0)
		draw_line(shoe_pos + Vector2(-direction * 11.0, 0.0), shoe_pos + Vector2(direction * 16.0, 0.0), trim_color, 4.0)
	match costume_id:
		"warmup_jacket":
			draw_arc(head_center + Vector2(0.0, 3.0), 25.0, -PI * 0.92, PI * 0.08, 22, Color(body_color.r, body_color.g, body_color.b, 0.48), 7.0)
			draw_line(body_rect.position + Vector2(body_rect.size.x * 0.5, 5.0), body_rect.position + Vector2(body_rect.size.x * 0.5, body_rect.size.y - 8.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.48), 3.0)
		"billboard_bonk":
			var sign_rect := Rect2(body_rect.position.x - 22.0, body_rect.position.y + 4.0, 22.0, 48.0)
			draw_rect(sign_rect, Color(head_color.r, head_color.g, head_color.b, 0.44))
			draw_rect(sign_rect, Color(trim_color.r, trim_color.g, trim_color.b, 0.52), false, 2.0)
			for sign_tick in range(3):
				draw_line(sign_rect.position + Vector2(5.0, 10.0 + float(sign_tick) * 11.0), sign_rect.position + Vector2(17.0, 10.0 + float(sign_tick) * 11.0), Color("10141f", 0.34), 2.0)
		"factory_flip":
			for pad_side in [-1.0, 1.0]:
				var pad_center := body_rect.position + Vector2(body_rect.size.x * 0.5 + pad_side * body_rect.size.x * 0.62, 18.0)
				draw_circle(pad_center, 9.0, Color("ffc857", 0.52))
				draw_arc(pad_center, 11.0, 0.0, TAU, 18, Color("10141f", 0.34), 2.0)
		"sketch_runner":
			for sketch in range(4):
				var offset := Vector2(-8.0 - float(sketch) * 5.0, float(sketch) * 10.0)
				draw_line(body_rect.position + offset, body_rect.end + offset * 0.22, Color(trim_color.r, trim_color.g, trim_color.b, 0.18), 1.6)
		"neon_zip":
			for fin in range(3):
				var fin_y := body_rect.position.y + 12.0 + float(fin) * 18.0
				draw_line(Vector2(body_rect.position.x, fin_y), Vector2(body_rect.position.x - direction * (24.0 + speed_ratio * 18.0), fin_y + run_cycle * 3.0), Color(head_color.r, head_color.g, head_color.b, 0.46), 5.0)
		"metro_mischief":
			draw_rect(Rect2(head_center.x - 22.0, head_center.y - 5.0, 44.0, 9.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.58))
			draw_circle(body_rect.position + Vector2(body_rect.size.x + 7.0, body_rect.size.y * 0.46), 10.0, Color(body_color.r, body_color.g, body_color.b, 0.44))
		"storm_dash":
			var storm_cape := PackedVector2Array([body_rect.position + Vector2(4.0, 16.0), body_rect.position + Vector2(-direction * (52.0 + speed_ratio * 26.0), body_rect.size.y * 0.52 + run_cycle * 8.0), body_rect.position + Vector2(8.0, body_rect.size.y * 0.86)])
			draw_colored_polygon(storm_cape, Color(head_color.r, head_color.g, head_color.b, 0.38))
		"skyline_glow":
			draw_arc(head_center + Vector2(0.0, -10.0), 28.0 + speed_ratio * 4.0, -PI * 0.82, PI * 0.22, 24, Color("ffc857", 0.48), 5.0)
			PremiumCanvas.draw_star_sparkle(self, head_center + Vector2(24.0, -24.0), 8.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.36), ambient_phase, 4)
		_:
			draw_line(body_rect.position + Vector2(7.0, 12.0), body_rect.position + Vector2(body_rect.size.x - 7.0, body_rect.size.y - 12.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.34), 4.0)


func _draw_parkour_jointed_limb(start: Vector2, joint: Vector2, end: Vector2, limb_color: Color, joint_color: Color, width: float) -> void:
	draw_line(start, joint, Color("10141f", 0.84), width + 4.0)
	draw_line(joint, end, Color("10141f", 0.84), width + 4.0)
	draw_line(start, joint, limb_color, width)
	draw_line(joint, end, limb_color.darkened(0.10), width)
	draw_circle(joint, width * 0.68, Color("10141f", 0.86))
	draw_circle(joint, width * 0.42, joint_color)
	draw_circle(end, width * 0.52, limb_color.lightened(0.12))


func _draw_parkour_surface_contact_motion(body_rect: Rect2, body_color: Color, trim_color: Color, speed_ratio: float, airborne: float, run_cycle: float) -> void:
	if airborne > 0.5:
		for air_streak in range(4):
			var streak_pos := body_rect.get_center() + Vector2(-48.0 - float(air_streak) * 18.0, 16.0 + float(air_streak % 2) * 11.0)
			draw_line(streak_pos, streak_pos + Vector2(-24.0 - speed_ratio * 28.0, run_cycle * 4.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.10 + speed_ratio * 0.08), 2.0)
		return
	var contact_center := Vector2(player_pos.x, player_pos.y + 6.0)
	var landing_t := clampf(maxf(landing_feedback_timer / 0.78, clean_landing_timer / 0.62), 0.0, 1.0)
	draw_arc(contact_center, 24.0 + speed_ratio * 18.0 + (1.0 - landing_t) * 12.0, PI * 0.05, PI * 0.95, 24, Color(trim_color.r, trim_color.g, trim_color.b, 0.14 + landing_t * 0.18), 3.0)
	for contact in range(7):
		var side := -1.0 if contact % 2 == 0 else 1.0
		var spread := 18.0 + float(contact) * 7.0 + speed_ratio * 22.0
		var dust_pos := contact_center + Vector2(side * spread, 5.0 + sin(ambient_phase * 5.0 + contact) * 3.0)
		draw_circle(dust_pos, 2.8 + float(contact % 3) + landing_t * 2.0, Color(body_color.r, body_color.g, body_color.b, 0.10 + landing_t * 0.12))
		draw_line(contact_center + Vector2(side * 8.0, 0.0), dust_pos, Color(trim_color.r, trim_color.g, trim_color.b, 0.08 + speed_ratio * 0.07), 1.8)
	if absf(player_velocity.x) > 80.0:
		for skid in range(3):
			var skid_y := contact_center.y + 8.0 + float(skid) * 4.0
			draw_line(Vector2(contact_center.x - signf(player_velocity.x) * (28.0 + float(skid) * 12.0), skid_y), Vector2(contact_center.x - signf(player_velocity.x) * 6.0, skid_y), Color(trim_color.r, trim_color.g, trim_color.b, 0.12 + speed_ratio * 0.10), 2.2)


func _draw_platform_surface_identity(platform: Dictionary, rect: Rect2, color: Color, accent: Color, trim: Color, horizon: Color) -> void:
	var surface := str(platform.get("surface_family", "safety_pad"))
	var surface_index: int = int(platform.get("surface_index", 0))
	var decal_cell: int = int(platform.get("decal_cell", _parkour_platform_atlas_cell(str(platform.get("kind", "platform")), platform)))
	var rig_tier: int = clampi(int(platform.get("rig_tier", 1)), 1, 5)
	var hazard := str(platform.get("hazard_family", "warmup"))
	var hazard_color := _hazard_family_color(hazard, accent, trim, horizon)
	var phase := ambient_phase + float(platform.get("phase", 0.0))
	var support_count: int = clampi(2 + rig_tier, 3, 7)
	draw_line(rect.position + Vector2(5.0, rect.size.y - 2.0), rect.position + Vector2(rect.size.x - 5.0, rect.size.y - 2.0), Color(color.r, color.g, color.b, 0.20), 2.0)
	for support in range(support_count):
		var ratio := float(support) / float(maxi(1, support_count - 1))
		var x := rect.position.x + 10.0 + ratio * maxf(rect.size.x - 20.0, 8.0)
		var foot := Vector2(x + sin(phase + float(support)) * 4.0, minf(GROUND_Y + 24.0, rect.end.y + 64.0 + float(rig_tier) * 7.0))
		var top := Vector2(x, rect.end.y)
		draw_line(top, foot, Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.10 + float(rig_tier) * 0.018), 2.0)
		if support < support_count - 1:
			var next_x := rect.position.x + 10.0 + float(support + 1) / float(maxi(1, support_count - 1)) * maxf(rect.size.x - 20.0, 8.0)
			draw_line(Vector2(x, rect.end.y + 10.0), Vector2(next_x, rect.end.y + 25.0), Color("f5f7fc", 0.055 + float(rig_tier) * 0.012), 1.5)
	match surface:
		"safety_pad":
			for stripe in range(5):
				var stripe_x := rect.position.x + float(stripe) * rect.size.x / 5.0
				draw_colored_polygon(
					PackedVector2Array([
						Vector2(stripe_x, rect.position.y + 1.0),
						Vector2(stripe_x + rect.size.x * 0.18, rect.position.y + 1.0),
						Vector2(stripe_x + rect.size.x * 0.08, rect.end.y - 2.0),
						Vector2(stripe_x - rect.size.x * 0.10, rect.end.y - 2.0),
					]),
					Color(accent.r, accent.g, accent.b, 0.13 + float(stripe % 2) * 0.05)
				)
		"billboard_plank":
			for panel in range(3):
				var panel_rect := Rect2(rect.position.x + 10.0 + float(panel) * maxf(rect.size.x - 28.0, 18.0) / 3.0, rect.position.y + 3.0, maxf(rect.size.x / 4.0, 18.0), rect.size.y - 6.0)
				draw_rect(panel_rect, Color(horizon.r, horizon.g, horizon.b, 0.12 + float(panel) * 0.035))
				draw_rect(panel_rect, Color("10141f", 0.18), false, 1.0)
		"vent_rack":
			for slot in range(6):
				var x := rect.position.x + 9.0 + float(slot) * maxf(rect.size.x - 18.0, 12.0) / 5.0
				draw_line(Vector2(x, rect.position.y + 4.0), Vector2(x + sin(phase + slot) * 3.0, rect.end.y - 3.0), Color("10141f", 0.24), 2.0)
			draw_arc(rect.get_center(), minf(rect.size.x, 54.0) * 0.24, 0.0, TAU, 20, Color(trim.r, trim.g, trim.b, 0.20), 2.0)
		"tape_bridge":
			for tape in range(4):
				var y := rect.position.y + 4.0 + float(tape) * maxf(rect.size.y - 8.0, 4.0) / 3.0
				draw_line(Vector2(rect.position.x + 6.0, y), Vector2(rect.end.x - 6.0, y + sin(phase + tape) * 2.0), Color("ffc857", 0.18 + float(tape % 2) * 0.06), 2.2)
		"foam_crate":
			for crate in range(4):
				var crate_rect := Rect2(rect.position.x + 8.0 + float(crate) * maxf(rect.size.x - 16.0, 18.0) / 4.0, rect.position.y + 3.0 + float(crate % 2) * 4.0, maxf(rect.size.x / 5.4, 15.0), rect.size.y - 8.0)
				draw_rect(crate_rect, Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.12))
				draw_rect(crate_rect, Color("10141f", 0.16), false, 1.0)
		"glass_tile":
			for shard in range(4):
				var x0 := rect.position.x + 14.0 + float(shard) * maxf(rect.size.x - 28.0, 12.0) / 3.0
				draw_line(Vector2(x0, rect.position.y + 2.0), Vector2(x0 + 12.0, rect.end.y - 3.0), Color("f5f7fc", 0.18))
				PremiumCanvas.draw_star_sparkle(self, Vector2(x0 + 8.0, rect.position.y - 3.0), 5.0, Color("f5f7fc", 0.18), phase + shard, 4)
		"metro_panel":
			draw_line(rect.position + Vector2(8.0, rect.size.y * 0.35), rect.position + Vector2(rect.size.x - 8.0, rect.size.y * 0.35), Color(trim.r, trim.g, trim.b, 0.22), 2.0)
			draw_line(rect.position + Vector2(8.0, rect.size.y * 0.70), rect.position + Vector2(rect.size.x - 8.0, rect.size.y * 0.70), Color(horizon.r, horizon.g, horizon.b, 0.18), 2.0)
			for rivet in range(4):
				draw_circle(rect.position + Vector2(14.0 + float(rivet) * maxf(rect.size.x - 28.0, 12.0) / 3.0, 5.0), 2.6, Color("f5f7fc", 0.18))
		_:
			for chevron in range(3):
				var x := rect.position.x + 16.0 + float(chevron) * maxf(rect.size.x - 32.0, 14.0) / 2.0
				draw_line(Vector2(x - 9.0, rect.position.y + 5.0), Vector2(x, rect.position.y + rect.size.y * 0.5), Color("b8ff65", 0.22), 2.6)
				draw_line(Vector2(x, rect.position.y + rect.size.y * 0.5), Vector2(x - 9.0, rect.end.y - 5.0), Color("b8ff65", 0.18), 2.6)
	var badge_rect := Rect2(rect.end.x - 30.0, rect.position.y - 20.0, 28.0, 28.0)
	draw_rect(Rect2(badge_rect.position + Vector2(2.0, 3.0), badge_rect.size), Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(badge_rect, Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.22 + float(surface_index % 3) * 0.035))
	draw_rect(badge_rect, Color("10141f", 0.24), false, 1.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		decal_cell,
		badge_rect.grow(-4.0),
		Color(1.0, 1.0, 1.0, 0.36)
	)
	for pip in range(rig_tier):
		draw_circle(rect.position + Vector2(10.0 + float(pip) * 8.0, rect.size.y + 8.0), 2.2, Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.40))


func _draw_platform_atlas_skin(platform: Dictionary, rect: Rect2, color: Color) -> void:
	var kind := str(platform.get("kind", "platform"))
	var cell := _parkour_platform_atlas_cell(kind, platform)
	var overlay_rect := Rect2(rect.position.x + 6.0, rect.position.y - 20.0, minf(rect.size.x - 12.0, 94.0), rect.size.y + 36.0)
	if rect.size.x > 110.0:
		overlay_rect.size.x = 104.0
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		cell,
		overlay_rect,
		Color(1.0, 1.0, 1.0, 0.32)
	)
	if kind == "drop":
		for crack in range(3):
			var x := rect.position.x + 18.0 + float(crack) * rect.size.x * 0.24
			draw_line(Vector2(x, rect.position.y + 3.0), Vector2(x + 12.0, rect.end.y - 2.0), Color("10141f", 0.22), 2.5)
	elif kind == "bounce":
		PremiumCanvas.draw_star_sparkle(self, rect.get_center() + Vector2(rect.size.x * 0.28, -18.0), 10.0, Color(color.r, color.g, color.b, 0.26), ambient_phase, 4)
	elif kind == "swing":
		draw_line(rect.get_center() + Vector2(0.0, -18.0), rect.get_center() + Vector2(sin(ambient_phase + float(platform.get("phase", 0.0))) * 28.0, -72.0), Color("f5f7fc", 0.18), 3.0)


func _draw_moving_obstacle_setpiece(platform: Dictionary, rect: Rect2, kind: String, color: Color, accent: Color, trim: Color, horizon: Color) -> void:
	var phase := ambient_phase + float(platform.get("phase", 0.0))
	var hazard := str(platform.get("hazard_family", kind))
	var danger: int = int(platform.get("danger_level", 1))
	var hazard_color := _hazard_family_color(hazard, accent, trim, horizon)
	var danger_alpha := 0.05 + float(danger) * 0.025
	if danger >= 4:
		PremiumCanvas.draw_radial_glow(self, rect.get_center() + Vector2(0.0, -18.0), maxf(rect.size.x, 72.0) * 0.78, Color(hazard_color.r, hazard_color.g, hazard_color.b, danger_alpha), 5)
	for marker in range(clampi(danger, 1, 4)):
		var marker_x := rect.position.x + 16.0 + float(marker) * maxf(rect.size.x - 32.0, 12.0) / float(max(1, clampi(danger, 1, 4) - 1))
		draw_line(Vector2(marker_x, rect.position.y - 12.0), Vector2(marker_x + sin(phase * 2.0 + marker) * 8.0, rect.position.y - 38.0), Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.16 + float(danger) * 0.025), 2.0)
		draw_circle(Vector2(marker_x + sin(phase * 2.0 + marker) * 8.0, rect.position.y - 42.0), 3.5 + float(danger) * 0.45, Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.22))
	match kind:
		"drop":
			var timer_ratio := clampf(float(platform.get("drop_timer", 0.0)) / 0.34, 0.0, 1.0)
			var warning_alpha := 0.18 + (1.0 - timer_ratio) * 0.22 if bool(platform.get("triggered", false)) else 0.12
			for bolt in range(3):
				var bolt_center := rect.position + Vector2(18.0 + float(bolt) * maxf(rect.size.x - 36.0, 16.0) / 2.0, -10.0)
				draw_circle(bolt_center, 5.0, Color("ff6b57", warning_alpha))
				draw_line(bolt_center + Vector2(0.0, 5.0), bolt_center + Vector2(0.0, 22.0), Color("10141f", 0.22), 2.0)
			draw_arc(rect.get_center(), maxf(rect.size.x * 0.42, 34.0), -PI * 0.15, PI * 1.15, 28, Color("ff6b57", warning_alpha), 3.0)
		"bounce":
			for spring in range(4):
				var x := rect.position.x + 18.0 + float(spring) * maxf(rect.size.x - 36.0, 12.0) / 3.0
				var top := rect.position.y - 24.0 - sin(phase * 3.0 + spring) * 4.0
				draw_line(Vector2(x - 8.0, rect.position.y + 4.0), Vector2(x + 8.0, top), Color("b8ff65", 0.32), 4.0)
				draw_line(Vector2(x + 8.0, top), Vector2(x - 8.0, top - 10.0), Color(horizon.r, horizon.g, horizon.b, 0.22), 3.0)
			PremiumCanvas.draw_radial_glow(self, rect.get_center() + Vector2(0.0, -18.0), maxf(rect.size.x, 82.0) * 0.48, Color("b8ff65", 0.08), 4)
		"swing":
			var anchor := rect.get_center() + Vector2(sin(phase) * 28.0, -96.0)
			var left_anchor := anchor + Vector2(-34.0, 0.0)
			var right_anchor := anchor + Vector2(34.0, 0.0)
			draw_line(left_anchor, rect.position + Vector2(12.0, 0.0), Color("f5f7fc", 0.22), 3.0)
			draw_line(right_anchor, rect.position + Vector2(rect.size.x - 12.0, 0.0), Color("f5f7fc", 0.22), 3.0)
			draw_rect(Rect2(anchor.x - 46.0, anchor.y - 8.0, 92.0, 16.0), Color(accent.r, accent.g, accent.b, 0.20))
			draw_rect(Rect2(anchor.x - 46.0, anchor.y - 8.0, 92.0, 16.0), Color(trim.r, trim.g, trim.b, 0.34), false, 2.0)
			draw_circle(anchor + Vector2(sin(phase * 2.0) * 18.0, 22.0), 9.0, Color(horizon.r, horizon.g, horizon.b, 0.34))
		"narrow":
			for side in [-1, 1]:
				var rail_x := rect.position.x if side < 0 else rect.end.x
				draw_line(Vector2(rail_x, rect.position.y - 24.0), Vector2(rail_x, rect.end.y + 16.0), Color("ffc857", 0.28), 3.0)
				for bead in range(3):
					draw_circle(Vector2(rail_x, rect.position.y - 18.0 + float(bead) * 18.0), 4.0, Color(trim.r, trim.g, trim.b, 0.26 + 0.06 * sin(phase + bead)))
			draw_line(rect.position + Vector2(8.0, -14.0), rect.end + Vector2(-8.0, -14.0), Color("ffc857", 0.20), 2.0)
		_:
			for roller in range(3):
				var center := rect.position + Vector2(22.0 + float(roller) * maxf(rect.size.x - 44.0, 16.0) / 2.0, rect.size.y + 8.0)
				draw_arc(center, 8.0, phase + float(roller), phase + float(roller) + PI * 1.4, 14, Color(color.r, color.g, color.b, 0.22), 2.0)


func _parkour_platform_atlas_cell(kind: String, platform: Dictionary) -> int:
	var base := 16
	match kind:
		"drop":
			base = 16 + 14
		"bounce":
			base = 16 + 28
		"swing":
			base = 16 + 42
		"narrow":
			base = 16 + 56
		_:
			base = 16
	var rect: Rect2 = platform.get("base_rect", Rect2())
	return base + int(absf(rect.position.x * 0.11 + rect.position.y * 0.07 + float(current_stage_id))) % 14


func _apply_ui_theme(stage: Dictionary) -> void:
	var palette := _zone_palette(stage)
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ff5fd2"))
	title_label.label_settings = _label_settings(42, Color("f5f7fc"))
	status_label.label_settings = _label_settings(22, accent)
	info_label.label_settings = _label_settings(20, Color("f5f7fc"))
	detail_label.label_settings = _label_settings(18, Color("d0d7e6"))
	_style_button(stage_selector, Color("1d2735"), Color("f5f7fc"), accent)
	_style_button(start_button, accent, Color("10141f"), trim)
	_style_button(retry_button, trim, Color("f5f7fc"), accent)
	_style_button(language_button, Color("1d2735"), Color("f5f7fc"), trim)
	_style_button(touch_left_button, Color("1d2735"), Color("f5f7fc"), accent)
	_style_button(touch_right_button, Color("1d2735"), Color("f5f7fc"), accent)
	_style_button(touch_jump_button, trim, Color("10141f"), accent)
	_refresh_feedback_buttons()


func _style_button(button: BaseButton, fill: Color, text_color: Color, border: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = fill
	normal.border_color = border
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(18)
	var hover := normal.duplicate()
	hover.bg_color = fill.lightened(0.08)
	var pressed := normal.duplicate()
	pressed.bg_color = fill.darkened(0.12)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_font_size_override("font_size", 18)


func _set_touch_controls_visible(is_visible: bool) -> void:
	if touch_left_button == null:
		return
	touch_left_button.visible = is_visible
	touch_right_button.visible = is_visible
	touch_jump_button.visible = is_visible
	if not is_visible:
		touch_move_axis = 0.0
	_refresh_touch_controls()


func _refresh_touch_controls() -> void:
	if touch_left_button == null:
		return
	touch_left_button.text = _t("parkour.touch.left")
	touch_right_button.text = _t("parkour.touch.right")
	touch_jump_button.text = _t("parkour.touch.jump")
	var can_play := mode == "play"
	touch_left_button.disabled = not can_play
	touch_right_button.disabled = not can_play
	touch_jump_button.disabled = not can_play or not _is_grounded()
	for button in [touch_left_button, touch_right_button, touch_jump_button]:
		button.modulate = Color(1.0, 1.0, 1.0, 0.58) if button.disabled else Color.WHITE


func _play_sfx(cue_name: String) -> void:
	var stream = _sfx_stream(cue_name)
	if stream == null:
		return
	match cue_name:
		"ui_select", "ui_confirm", "ui_back":
			ui_sfx_player.stream = stream
			ui_sfx_player.play()
		"parkour_jump", "parkour_clean_land", "parkour_venue", "parkour_wall_scrape", "parkour_foot_plant", "parkour_cable_tension":
			action_sfx_player.stream = stream
			action_sfx_player.play()
		_:
			result_sfx_player.stream = stream
			result_sfx_player.play()


func _sync_music() -> void:
	var stream = audio_streams.get("parkour_loop", null)
	if stream == null:
		return
	var stage_ref := active_stage if not active_stage.is_empty() else preview_stage
	if music_player.stream != stream:
		music_player.stream = stream
	music_player.volume_db = float(stage_ref.get("music_volume_db", -15.0)) if not stage_ref.is_empty() else -15.0
	music_player.pitch_scale = float(stage_ref.get("music_pitch_scale", 1.0)) if not stage_ref.is_empty() else 1.0
	if not music_player.playing:
		music_player.play()


func _play_stage_start_stinger(stage: Dictionary) -> void:
	if stage.is_empty():
		return
	var cue_name := str(stage.get("stage_start_stinger", ""))
	if cue_name.is_empty():
		return
	_play_sfx(cue_name)


func _t(key: String, params: Dictionary = {}) -> String:
	return LocaleBus.translate_text(key, params)


func _label_settings(size: int, color: Color) -> LabelSettings:
	var settings := LabelSettings.new()
	var font_path := "res://addons/umuty_core/assets/fonts/fredoka/Fredoka-wdth-wght.ttf"
	if size >= 40:
		font_path = "res://addons/umuty_core/assets/fonts/bungee/Bungee-Regular.ttf"
	var font := PremiumCanvas.load_runtime_font(font_path)
	if font != null:
		settings.font = font
	settings.font_size = size
	settings.font_color = color
	return settings
