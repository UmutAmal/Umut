extends Node2D

const StageLibrary = preload("res://addons/umuty_core/scripts/stage_library.gd")
const PremiumCanvas = preload("res://addons/umuty_core/scripts/premium_canvas.gd")

const PLAYER_BASE_Y := 1540.0
const PLAYER_DRAW_SCALE := 4.5
const LANE_LOCK_INDEX := 1
const SLIDE_DURATION := 0.42
const WORLD_STAGE_COUNT := 20
const PRODUCTION_ATLAS_COLUMNS := 12
const PRODUCTION_ATLAS_CELL_SIZE := 96
const RUNNER_POSE_FRAME_SETS := {
	"idle": [0, 1, 2, 3],
	"run": [0, 1, 2, 3, 4, 5],
	"jump": [6, 7, 8],
	"slide": [9, 10, 11],
	"tempo": [3, 5, 7, 10],
}
const ENTITY_ATLAS_RANGES := {
	"reward": [72, 72],
	"slide": [12, 36],
	"jump": [12, 36],
	"block": [48, 24],
	"read": [48, 24],
}
const ROUTE_LANDMARK_FAMILIES := [
	"holo_arcade",
	"coin_carnival",
	"slide_terminal",
	"jump_signal",
	"blockade_stack",
	"royal_finish",
]
const MIN_MEME_LANDMARK_FAMILIES := 4
const MIN_MEME_LANDMARK_GATES := 5
const FINISH_CELEBRATION_FAMILIES := ["confetti_cannon", "coin_parade", "holo_podium", "mutator_fireworks", "perfect_route_carpet", "world_reward_float"]
const MIN_MEME_FINISH_CELEBRATION_FAMILIES := 5
const MIN_MEME_FINISH_REWARD_NODES := 6
const OBSTACLE_PROP_RIG_FAMILIES := ["coin_billboard", "slide_gate_rig", "jump_pad_rig", "blocker_wall_rig", "mutator_warning_rig", "world_billboard_rig"]
const MIN_MEME_OBSTACLE_PROP_RIG_FAMILIES := 5
const MIN_MEME_OBSTACLE_PROP_RIG_NODES := 4
const ROUTE_CROWD_SIDE_PROP_FAMILIES := ["crowd_wave", "streamer_booth", "drone_cam", "side_vendor", "checkpoint_fans", "mutator_warning_crowd"]
const MIN_MEME_ROUTE_CROWD_FAMILIES := 6
const MIN_MEME_ROUTE_CROWD_PROPS := 7
const ROUTE_BEAT_PULSE_FAMILIES := ["bass_lanes", "coin_hi_hat", "slide_snare", "jump_clap", "mutator_alarm", "finish_riser"]
const MIN_MEME_ROUTE_BEAT_FAMILIES := 6
const MIN_MEME_ROUTE_BEAT_NODES := 8
const RIVAL_LANE_SHOWDOWN_FAMILIES := ["ghost_rival", "coin_chaser", "slide_duelist", "jump_showoff", "mutator_glitch_rival", "finish_sprint_pack"]
const MIN_MEME_RIVAL_LANE_FAMILIES := 6
const MIN_MEME_RIVAL_LANE_NODES := 8
const RUNNER_HERO_FEVER_FAMILIES := ["tempo_fever", "near_miss_flare", "mutator_shield", "coin_magnet", "slide_comet", "finish_overdrive"]
const MIN_MEME_RUNNER_HERO_FEVER_FAMILIES := 6
const MIN_MEME_RUNNER_HERO_FEVER_NODES := 9
const WORLD_EVENT_SKYLINE_FAMILIES := ["sticker_storm_front", "glitch_train_surge", "coin_meteor_shower", "mutator_billboard_takeover", "finish_firework_skyline", "royal_drone_parade"]
const MIN_MEME_WORLD_EVENT_FAMILIES := 6
const MIN_MEME_WORLD_EVENT_NODES := 10
const WORLD_REWARD_TRACK := {
	1: {"skin": "glitch_lime", "emote": "wink_loop"},
	2: {"skin": "pixel_heat", "emote": "coin_choir"},
	3: {"skin": "aqua_static", "emote": "crowd_gasp"},
	4: {"skin": "sunset_noise", "emote": "speed_laugh"},
	5: {"skin": "mono_bolt", "emote": "route_hype"},
	6: {"skin": "royal_burst", "emote": "victory_spam"},
}
const WORLD_THEME_PALETTES := {
	"trashwave_boardwalk": {
		"sky": Color("10141f"),
		"haze": Color("17202b"),
		"road": Color("0d1118"),
		"lane": Color("57e3ff"),
		"accent": Color("b8ff65"),
		"trim": Color("ffc857"),
	},
	"glitch_metro": {
		"sky": Color("0d1020"),
		"haze": Color("141b31"),
		"road": Color("101620"),
		"lane": Color("57e3ff"),
		"accent": Color("f5f7fc"),
		"trim": Color("ff5fd2"),
	},
	"sticker_storm": {
		"sky": Color("151122"),
		"haze": Color("261634"),
		"road": Color("12111b"),
		"lane": Color("ff5fd2"),
		"accent": Color("ffc857"),
		"trim": Color("57e3ff"),
	},
	"heat_leak": {
		"sky": Color("1a1013"),
		"haze": Color("33161d"),
		"road": Color("180f10"),
		"lane": Color("ff6b57"),
		"accent": Color("ffc857"),
		"trim": Color("b8ff65"),
	},
	"mono_overdrive": {
		"sky": Color("0f1115"),
		"haze": Color("1b2028"),
		"road": Color("0b0d12"),
		"lane": Color("d0d7e6"),
		"accent": Color("f5f7fc"),
		"trim": Color("57e3ff"),
	},
	"royal_circuit": {
		"sky": Color("150f22"),
		"haze": Color("24153a"),
		"road": Color("120d18"),
		"lane": Color("ffc857"),
		"accent": Color("ff5fd2"),
		"trim": Color("57e3ff"),
	},
}
const SKIN_PALETTES := {
	"starter_runner": {"body": Color("b8ff65"), "helmet": Color("f5f7fc"), "trim": Color("57e3ff")},
	"glitch_lime": {"body": Color("b8ff65"), "helmet": Color("10141f"), "trim": Color("57e3ff")},
	"pixel_heat": {"body": Color("ff6b57"), "helmet": Color("ffc857"), "trim": Color("10141f")},
	"aqua_static": {"body": Color("57e3ff"), "helmet": Color("f5f7fc"), "trim": Color("ff5fd2")},
	"sunset_noise": {"body": Color("ffc857"), "helmet": Color("ff6b57"), "trim": Color("10141f")},
	"mono_bolt": {"body": Color("d0d7e6"), "helmet": Color("10141f"), "trim": Color("57e3ff")},
	"royal_burst": {"body": Color("ff5fd2"), "helmet": Color("ffc857"), "trim": Color("f5f7fc")},
}

var library := StageLibrary.new()
var current_stage_id := 1
var preview_stage_id := 1
var active_stage: Dictionary = {}
var preview_stage: Dictionary = {}
var progress := 0.0
var stage_time := 0.0
var player_lane := 1
var jump_velocity := 0.0
var jump_offset := 0.0
var slide_timer := 0.0
var collected_tokens := 0
var obstacles: Array = []
var preview_entities: Array = []
var mode := "menu"

var title_label: Label
var status_label: Label
var info_label: Label
var detail_label: Label
var stage_selector: OptionButton
var primary_button: Button
var retry_button: Button
var language_button: Button
var haptics_button: Button
var motion_button: Button
var touch_left_button: Button
var touch_right_button: Button
var touch_jump_button: Button
var touch_slide_button: Button
var result_backdrop: ColorRect
var result_panel: PanelContainer
var result_title_label: Label
var result_summary_label: Label
var result_hint_label: Label

var ui_sfx_player: AudioStreamPlayer
var action_sfx_player: AudioStreamPlayer
var pickup_sfx_player: AudioStreamPlayer
var result_sfx_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var audio_streams: Dictionary = {}

var lane_positions := [300.0, 540.0, 780.0]
var menu_notice_key := "meme.menu_info"
var menu_notice_params: Dictionary = {}
var result_state := ""
var result_pulse := 0.0
var cinematic_pulse_timer := 0.0
var cinematic_pulse_kind := ""
var cinematic_pulse_color := Color("f5f7fc")
var cinematic_shake := 0.0
var route_pickup_timer := 0.0
var route_pickup_pos := Vector2.ZERO
var route_pickup_count := 0
var near_miss_timer := 0.0
var near_miss_pos := Vector2.ZERO
var near_miss_kind := "hurdle"
var near_miss_chain := 0
var route_tempo_timer := 0.0
var route_tempo_pos := Vector2.ZERO
var route_tempo_kind := "run"
var route_tempo_points := 0
var route_pressure_peak := 0
var surface_audio_timer := 0.0
var weather_audio_timer := 0.0
var flash_color := Color("f5f7fc")
var flash_alpha := 0.0
var suppress_selector_sfx := true
var ambient_phase := 0.0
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
		"meme_dash_arena",
		{
			"highest_stage": 1,
			"coins": 0,
			"last_stage": 1,
			"best_stars": {},
			"best_times": {},
			"best_tokens": {},
			"unlocked_finish_cards": [],
			"coach_milestones": [],
			"coach_notes": [],
			"unlocked_skins": ["starter_runner"],
			"unlocked_emotes": ["starter_hype"],
			"claimed_world_rewards": [],
			"haptics_enabled": true,
			"motion_fx_enabled": true,
		}
	)
	haptics_enabled = _saved_bool("haptics_enabled", true)
	motion_fx_enabled = _saved_bool("motion_fx_enabled", true)
	library.load_from_files("res://data/game_config.json", "res://data/stages.json")
	_claim_completed_world_rewards()
	_build_ui()
	kenney_platformer_tilemap = PremiumCanvas.load_runtime_texture("res://addons/umuty_core/assets/kenney/platformer/tilemap_packed.png")
	production_atlas = PremiumCanvas.load_runtime_texture("res://assets/generated/meme_dash_production_atlas_v1.png")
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
	if mode != "play" or active_stage.is_empty() or obstacles.is_empty():
		_smoke_mark_failure("stage 1 did not enter playable state")
		_finish_smoke_test()
		return
	var started_entities := obstacles.size()
	stage_time = maxf(1.0, float(active_stage.get("target_duration_seconds", 50)) * 0.72)
	progress = _objective_distance(active_stage)
	collected_tokens = max(1, int(active_stage.get("route_goal_tokens", 1)))
	_win_stage()
	var cleared := _get_best_stars(1) > 0 and _get_best_time(1) > 0.0
	if mode != "menu" or not (result_state in ["win", "world_reward"]) or not cleared:
		_smoke_mark_failure("stage win did not save best stars/time")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"stage_win_save",
		{
			"entities": started_entities,
			"best_stars": _get_best_stars(1),
			"best_time": _get_best_time(1),
			"coins": int(SaveBus.get_value("coins", 0)),
			"locale_changed": locale_before != locale_after,
			"haptics_saved_off": haptics_saved_off,
			"motion_saved_off": motion_saved_off,
		}
	)

	var mutator_checks := {}
	for mutator in ["double_score", "low_gravity", "single_lane_only", "jump_disabled"]:
		var mutator_stage_id := _smoke_find_stage_with_mutator(mutator)
		if mutator_stage_id <= 0:
			_smoke_mark_failure("missing mutator stage for %s" % mutator)
			_finish_smoke_test()
			return
		_start_stage(mutator_stage_id)
		if not _has_mutator(mutator):
			_smoke_mark_failure("mutator %s did not load on stage %s" % [mutator, mutator_stage_id])
			_finish_smoke_test()
			return
		if mutator == "single_lane_only" and player_lane != LANE_LOCK_INDEX:
			_smoke_mark_failure("single lane mutator did not lock the player lane")
			_finish_smoke_test()
			return
		mutator_checks[mutator] = mutator_stage_id
	_smoke_record_success("mutator_samples", {"mutators": mutator_checks})

	_start_stage(1)
	var coin_index := _smoke_find_entity("coin")
	if coin_index < 0:
		_smoke_mark_failure("stage 1 did not create a coin entity")
		_finish_smoke_test()
		return
	var coin: Dictionary = obstacles[coin_index]
	collected_tokens = 0
	player_lane = int(coin.get("lane", LANE_LOCK_INDEX))
	progress = float(coin.get("distance", 0.0))
	_process_entities()
	var claimed_coin: Dictionary = obstacles[coin_index]
	if collected_tokens != 1 or not bool(claimed_coin.get("claimed", false)):
		_smoke_mark_failure("coin entity did not increment tokens and mark claimed")
		_finish_smoke_test()
		return

	_start_stage(1)
	var hurdle_index := _smoke_find_entity("hurdle")
	if hurdle_index < 0:
		_smoke_mark_failure("stage 1 did not create a hurdle entity")
		_finish_smoke_test()
		return
	var hurdle: Dictionary = obstacles[hurdle_index]
	player_lane = int(hurdle.get("lane", LANE_LOCK_INDEX))
	progress = float(hurdle.get("distance", 0.0))
	jump_offset = -120.0
	_process_entities()
	if mode != "play":
		_smoke_mark_failure("jumping over a hurdle incorrectly failed the stage")
		_finish_smoke_test()
		return

	_start_stage(1)
	hurdle_index = _smoke_find_entity("hurdle")
	hurdle = obstacles[hurdle_index]
	player_lane = int(hurdle.get("lane", LANE_LOCK_INDEX))
	progress = float(hurdle.get("distance", 0.0))
	jump_offset = 0.0
	_process_entities()
	if mode != "menu" or result_state != "fail":
		_smoke_mark_failure("standing hit on hurdle did not fail the stage")
		_finish_smoke_test()
		return

	var arch_stage_id := _smoke_find_stage_with_entity("arch")
	if arch_stage_id <= 0:
		_smoke_mark_failure("no generated stage produced an arch entity")
		_finish_smoke_test()
		return
	_start_stage(arch_stage_id)
	var arch_index := _smoke_find_entity("arch")
	if arch_index < 0:
		_smoke_mark_failure("arch sample stage did not create an arch entity")
		_finish_smoke_test()
		return
	var arch: Dictionary = obstacles[arch_index]
	player_lane = int(arch.get("lane", LANE_LOCK_INDEX))
	progress = float(arch.get("distance", 0.0))
	slide_timer = SLIDE_DURATION
	jump_offset = 0.0
	_process_entities()
	if mode != "play":
		_smoke_mark_failure("sliding under an arch incorrectly failed the stage")
		_finish_smoke_test()
		return

	_start_stage(arch_stage_id)
	arch_index = _smoke_find_entity("arch")
	arch = obstacles[arch_index]
	player_lane = int(arch.get("lane", LANE_LOCK_INDEX))
	progress = float(arch.get("distance", 0.0))
	slide_timer = 0.0
	jump_offset = 0.0
	_process_entities()
	if mode != "menu" or result_state != "fail":
		_smoke_mark_failure("standing hit on arch did not fail the stage")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"route_object_samples",
		{
			"coin_stage": 1,
			"hurdle_stage": 1,
			"arch_stage": arch_stage_id,
			"coin_claimed": true,
			"hurdle_jump_passed": true,
			"hurdle_fail_result": result_state,
			"arch_slide_passed": true,
			"arch_fail_result": result_state,
		}
	)

	var animation_sample := _smoke_run_animation_family_sample(arch_stage_id)
	if not bool(animation_sample.get("passed", false)):
		_smoke_mark_failure(str(animation_sample.get("reason", "animation family sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("atlas_animation_family_sample", animation_sample)

	var tempo_sample := _smoke_run_route_tempo_sample(arch_stage_id)
	if not bool(tempo_sample.get("passed", false)):
		_smoke_mark_failure(str(tempo_sample.get("reason", "route tempo sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("route_tempo_near_miss_reward", tempo_sample)

	var landmark_sample := _smoke_run_landmark_profile_sample()
	if not bool(landmark_sample.get("passed", false)):
		_smoke_mark_failure(str(landmark_sample.get("reason", "route landmark sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("world_landmark_runway_sample", landmark_sample)

	var finish_celebration_sample := _smoke_run_finish_celebration_profile_sample()
	if not bool(finish_celebration_sample.get("passed", false)):
		_smoke_mark_failure(str(finish_celebration_sample.get("reason", "finish celebration sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("finish_celebration_profile_sample", finish_celebration_sample)

	var prop_rig_sample := _smoke_run_obstacle_prop_rig_sample()
	if not bool(prop_rig_sample.get("passed", false)):
		_smoke_mark_failure(str(prop_rig_sample.get("reason", "obstacle prop rig sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("obstacle_prop_rig_profile_sample", prop_rig_sample)

	var crowd_side_prop_sample := _smoke_run_route_crowd_side_prop_sample()
	if not bool(crowd_side_prop_sample.get("passed", false)):
		_smoke_mark_failure(str(crowd_side_prop_sample.get("reason", "route crowd side-prop sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("route_crowd_side_prop_sample", crowd_side_prop_sample)

	var route_beat_sample := _smoke_run_route_beat_pulse_sample()
	if not bool(route_beat_sample.get("passed", false)):
		_smoke_mark_failure(str(route_beat_sample.get("reason", "route beat pulse sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("route_beat_pulse_sample", route_beat_sample)

	var rival_lane_sample := _smoke_run_rival_lane_showdown_sample()
	if not bool(rival_lane_sample.get("passed", false)):
		_smoke_mark_failure(str(rival_lane_sample.get("reason", "rival lane showdown sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("rival_lane_showdown_sample", rival_lane_sample)

	var runner_hero_fever_sample := _smoke_run_runner_hero_fever_sample()
	if not bool(runner_hero_fever_sample.get("passed", false)):
		_smoke_mark_failure(str(runner_hero_fever_sample.get("reason", "runner hero fever sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("runner_hero_fever_sample", runner_hero_fever_sample)

	var world_event_sample := _smoke_run_world_event_skyline_sample()
	if not bool(world_event_sample.get("passed", false)):
		_smoke_mark_failure(str(world_event_sample.get("reason", "world event skyline sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("world_event_skyline_sample", world_event_sample)

	_start_stage(1)
	if not touch_jump_button.visible or not touch_slide_button.visible:
		_smoke_mark_failure("touch controls did not show during gameplay")
		_finish_smoke_test()
		return
	player_lane = 1
	jump_offset = 0.0
	jump_velocity = 0.0
	slide_timer = 0.0
	_on_touch_right_pressed()
	var right_lane := player_lane
	_on_touch_left_pressed()
	var left_lane := player_lane
	_on_touch_jump_pressed()
	var touch_jump_velocity := jump_velocity
	jump_offset = 0.0
	jump_velocity = 0.0
	_on_touch_slide_pressed()
	var touch_slide_active := slide_timer > 0.0
	var single_lane_stage_id := _smoke_find_stage_with_mutator("single_lane_only")
	_start_stage(single_lane_stage_id)
	_on_touch_right_pressed()
	var single_lane_stayed_locked := player_lane == LANE_LOCK_INDEX
	if right_lane != 2 or left_lane != 1 or touch_jump_velocity >= 0.0 or not touch_slide_active or not single_lane_stayed_locked:
		_smoke_mark_failure("touch controls did not drive lane/jump/slide rules correctly")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"touch_controls",
		{
			"right_lane": right_lane,
			"left_lane": left_lane,
			"jump_velocity": touch_jump_velocity,
			"slide_timer": slide_timer,
			"single_lane_stage": single_lane_stage_id,
		}
	)

	var traversal_result := _smoke_run_route_sequence(arch_stage_id, 10)
	if not bool(traversal_result.get("passed", false)):
		_smoke_mark_failure(str(traversal_result.get("reason", "route sequence traversal failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("route_sequence_traversal", traversal_result)

	var delta_coin := _smoke_run_delta_entity_motion(1, "coin")
	if not bool(delta_coin.get("passed", false)):
		_smoke_mark_failure(str(delta_coin.get("reason", "delta coin motion failed")))
		_finish_smoke_test()
		return
	var delta_hurdle := _smoke_run_delta_entity_motion(1, "hurdle")
	if not bool(delta_hurdle.get("passed", false)):
		_smoke_mark_failure(str(delta_hurdle.get("reason", "delta hurdle motion failed")))
		_finish_smoke_test()
		return
	var delta_arch := _smoke_run_delta_entity_motion(arch_stage_id, "arch")
	if not bool(delta_arch.get("passed", false)):
		_smoke_mark_failure(str(delta_arch.get("reason", "delta arch motion failed")))
		_finish_smoke_test()
		return
	_smoke_record_success(
		"delta_route_motion",
		{
			"coin": delta_coin,
			"hurdle": delta_hurdle,
			"arch": delta_arch,
		}
	)

	_start_stage(2)
	if mode != "play":
		_smoke_mark_failure("stage 2 did not start for fail flow")
		_finish_smoke_test()
		return
	progress = minf(42.0, _objective_distance(active_stage) * 0.5)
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


func _smoke_find_entity(entity_type: String) -> int:
	for index in range(obstacles.size()):
		var entity: Dictionary = obstacles[index]
		if str(entity.get("type", "")) == entity_type:
			return index
	return -1


func _smoke_find_stage_with_mutator(mutator: String) -> int:
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if _has_mutator_in(stage_dict, mutator):
			return int(stage_dict.get("stage_id", 0))
	return -1


func _smoke_find_stage_with_entity(entity_type: String) -> int:
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		for entity in _build_entities(stage_dict):
			var entity_dict: Dictionary = entity
			if str(entity_dict.get("type", "")) == entity_type:
				return int(stage_dict.get("stage_id", 0))
	return -1


func _smoke_run_route_sequence(stage_id: int, max_checks: int) -> Dictionary:
	_start_stage(stage_id)
	if mode != "play":
		return {"passed": false, "reason": "route sequence stage did not start", "stage": stage_id}
	var checked := 0
	var coins := 0
	var hurdles := 0
	var arches := 0
	for entity in obstacles:
		if checked >= max_checks:
			break
		var entity_dict: Dictionary = entity
		var entity_type := str(entity_dict.get("type", ""))
		if entity_type == "blocker":
			continue
		player_lane = int(entity_dict.get("lane", LANE_LOCK_INDEX))
		progress = float(entity_dict.get("distance", 0.0))
		jump_offset = -120.0 if entity_type == "hurdle" else 0.0
		slide_timer = SLIDE_DURATION if entity_type == "arch" else 0.0
		_process_entities()
		if mode != "play":
			return {
				"passed": false,
				"reason": "route sequence failed on %s" % entity_type,
				"stage": stage_id,
				"checked": checked,
			}
		match entity_type:
			"coin":
				coins += 1
			"hurdle":
				hurdles += 1
			"arch":
				arches += 1
		checked += 1
	if checked < 3 or arches < 1:
		return {
			"passed": false,
			"reason": "route sequence did not sample enough route variety",
			"stage": stage_id,
			"checked": checked,
			"arches": arches,
		}
	return {
		"passed": true,
		"stage": stage_id,
		"checked": checked,
		"coins": coins,
		"hurdles": hurdles,
		"arches": arches,
		"tokens": collected_tokens,
	}


func _smoke_run_delta_entity_motion(stage_id: int, entity_type: String) -> Dictionary:
	_start_stage(stage_id)
	if mode != "play":
		return {"passed": false, "reason": "delta route stage did not start", "stage": stage_id}
	var entity_index := _smoke_find_entity(entity_type)
	if entity_index < 0:
		return {"passed": false, "reason": "delta route entity missing: %s" % entity_type, "stage": stage_id}
	var entity: Dictionary = obstacles[entity_index]
	var entity_distance := float(entity.get("distance", 0.0))
	var start_gap := 14.0
	if entity_type == "hurdle":
		start_gap = 30.0
	elif entity_type == "arch":
		start_gap = 22.0
	progress = maxf(0.0, entity_distance - start_gap)
	player_lane = int(entity.get("lane", LANE_LOCK_INDEX))
	jump_offset = 0.0
	jump_velocity = 0.0
	slide_timer = 0.0
	var tokens_before := collected_tokens
	if entity_type == "hurdle":
		_try_jump_action()
	elif entity_type == "arch":
		_try_slide_action()

	var max_ticks := 96
	for _tick in range(max_ticks):
		_process(1.0 / 60.0)
		if mode != "play":
			return {
				"passed": false,
				"reason": "delta route failed while passing %s" % entity_type,
				"stage": stage_id,
				"progress": progress,
				"target": entity_distance,
			}
		if progress > entity_distance + 8.0:
			break

	if progress <= entity_distance + 8.0:
		return {
			"passed": false,
			"reason": "delta route did not pass %s in time" % entity_type,
			"stage": stage_id,
			"progress": progress,
			"target": entity_distance,
		}
	if entity_type == "coin" and collected_tokens <= tokens_before:
		return {
			"passed": false,
			"reason": "delta route coin did not collect",
			"stage": stage_id,
			"progress": progress,
			"target": entity_distance,
		}
	return {
		"passed": true,
		"stage": stage_id,
		"entity": entity_type,
		"target_distance": entity_distance,
		"final_progress": progress,
		"tokens_delta": collected_tokens - tokens_before,
	}


func _smoke_run_route_tempo_sample(stage_id: int) -> Dictionary:
	_start_stage(stage_id)
	if mode != "play":
		return {"passed": false, "reason": "route tempo stage did not start", "stage": stage_id}
	var sample_index := -1
	for index in range(obstacles.size()):
		var entity: Dictionary = obstacles[index]
		if str(entity.get("type", "")) in ["hurdle", "arch"]:
			sample_index = index
			break
	if sample_index < 0:
		return {"passed": false, "reason": "route tempo sample could not find a near-miss entity", "stage": stage_id}

	var entity: Dictionary = obstacles[sample_index]
	var entity_type := str(entity.get("type", ""))
	var score_before := _run_score()
	var tempo_before := route_tempo_points
	player_lane = int(entity.get("lane", LANE_LOCK_INDEX))
	progress = float(entity.get("distance", 0.0))
	jump_offset = -120.0 if entity_type == "hurdle" else 0.0
	slide_timer = SLIDE_DURATION if entity_type == "arch" else 0.0
	_process_entities()
	if mode != "play":
		return {
			"passed": false,
			"reason": "route tempo sample failed while passing %s" % entity_type,
			"stage": stage_id,
		}
	var claimed_entity: Dictionary = obstacles[sample_index]
	var score_after := _run_score()
	if not bool(claimed_entity.get("claimed", false)):
		return {"passed": false, "reason": "route tempo entity was not claimed", "stage": stage_id, "entity": entity_type}
	if near_miss_chain <= 0 or route_tempo_points <= tempo_before or route_pressure_peak <= 0 or score_after <= score_before:
		return {
			"passed": false,
			"reason": "route tempo metrics did not advance",
			"stage": stage_id,
			"entity": entity_type,
			"tempo_before": tempo_before,
			"tempo_after": route_tempo_points,
			"score_before": score_before,
			"score_after": score_after,
			"pressure_peak": route_pressure_peak,
		}
	return {
		"passed": true,
		"stage": stage_id,
		"entity": entity_type,
		"danger_level": int(claimed_entity.get("danger_level", 0)),
		"near_miss_chain": near_miss_chain,
		"tempo_before": tempo_before,
		"tempo_after": route_tempo_points,
		"score_before": score_before,
		"score_after": score_after,
		"pressure_peak": route_pressure_peak,
	}


func _smoke_run_animation_family_sample(arch_stage_id: int) -> Dictionary:
	_start_stage(1)
	if mode != "play":
		return {"passed": false, "reason": "animation sample stage did not start", "stage": 1}
	var run_cell := _runner_animation_cell()
	jump_offset = -126.0
	var jump_cell := _runner_animation_cell()
	jump_offset = 0.0
	slide_timer = SLIDE_DURATION
	var slide_cell := _runner_animation_cell()
	slide_timer = 0.0
	if run_cell == jump_cell or run_cell == slide_cell:
		return {
			"passed": false,
			"reason": "runner pose cells did not separate run/jump/slide",
			"run_cell": run_cell,
			"jump_cell": jump_cell,
			"slide_cell": slide_cell,
		}

	var sampled := {}
	for entity in obstacles:
		var entity_dict: Dictionary = entity
		var entity_type := str(entity_dict.get("type", ""))
		if entity_type in ["coin", "hurdle", "blocker"]:
			sampled[entity_type] = {
				"family": str(entity_dict.get("animation_family", "")),
				"variant_cell": int(entity_dict.get("variant_cell", -1)),
				"danger": int(entity_dict.get("danger_level", 0)),
			}

	_start_stage(arch_stage_id)
	var arch_index := _smoke_find_entity("arch")
	if arch_index >= 0:
		var arch: Dictionary = obstacles[arch_index]
		sampled["arch"] = {
			"family": str(arch.get("animation_family", "")),
			"variant_cell": int(arch.get("variant_cell", -1)),
			"danger": int(arch.get("danger_level", 0)),
		}

	for required in ["coin", "hurdle", "arch"]:
		if not sampled.has(required):
			return {"passed": false, "reason": "missing sampled animation family: %s" % required, "sampled": sampled}
		var payload: Dictionary = sampled[required]
		if str(payload.get("family", "")).is_empty() or int(payload.get("variant_cell", -1)) < 0:
			return {"passed": false, "reason": "animation family metadata incomplete: %s" % required, "sampled": sampled}

	return {
		"passed": true,
		"run_cell": run_cell,
		"jump_cell": jump_cell,
		"slide_cell": slide_cell,
		"sampled": sampled,
	}


func _smoke_run_landmark_profile_sample() -> Dictionary:
	var families := {}
	var max_tier := 0
	var total_gates := 0
	var max_finish_bias := 0.0
	var sample_count := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 54:
			break
		var profile := _route_landmark_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty():
			families[family] = true
		max_tier = maxi(max_tier, int(profile.get("tier", 0)))
		total_gates += int(profile.get("gate_count", 0))
		max_finish_bias = maxf(max_finish_bias, float(profile.get("finish_bias", 0.0)))
		sample_count += 1
	var family_list := families.keys()
	family_list.sort()
	if families.size() < MIN_MEME_LANDMARK_FAMILIES:
		return {
			"passed": false,
			"reason": "route landmark family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if total_gates < MIN_MEME_LANDMARK_GATES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "route landmark gate density too low",
			"families": family_list,
			"total_gates": total_gates,
			"sample_count": sample_count,
		}
	if max_tier < 4 or max_finish_bias <= 0.0:
		return {
			"passed": false,
			"reason": "route landmark profile did not expose high-tier finish tunnel data",
			"families": family_list,
			"max_tier": max_tier,
			"max_finish_bias": max_finish_bias,
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_gates": total_gates,
		"max_tier": max_tier,
		"max_finish_bias": max_finish_bias,
	}


func _smoke_run_finish_celebration_profile_sample() -> Dictionary:
	var families := {}
	var sample_count := 0
	var total_reward_nodes := 0
	var max_banner_count := 0
	var max_trail_nodes := 0
	var mutator_profiles := 0
	var world_reward_profiles := 0
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if sample_count >= 72:
			break
		var profile := _finish_celebration_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty():
			families[family] = true
		total_reward_nodes += int(profile.get("reward_nodes", 0))
		max_banner_count = maxi(max_banner_count, int(profile.get("banner_count", 0)))
		max_trail_nodes = maxi(max_trail_nodes, int(profile.get("trail_nodes", 0)))
		if int(profile.get("mutator_count", 0)) > 0:
			mutator_profiles += 1
		if bool(profile.get("world_reward_focus", false)):
			world_reward_profiles += 1
		sample_count += 1
	var family_list := families.keys()
	family_list.sort()
	if families.size() < MIN_MEME_FINISH_CELEBRATION_FAMILIES:
		return {
			"passed": false,
			"reason": "finish celebration family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if total_reward_nodes < MIN_MEME_FINISH_REWARD_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "finish celebration reward-node density too low",
			"families": family_list,
			"total_reward_nodes": total_reward_nodes,
			"sample_count": sample_count,
		}
	if max_banner_count < 5 or max_trail_nodes < 9:
		return {
			"passed": false,
			"reason": "finish celebration banner/trail range too low",
			"max_banner_count": max_banner_count,
			"max_trail_nodes": max_trail_nodes,
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_reward_nodes": total_reward_nodes,
		"max_banner_count": max_banner_count,
		"max_trail_nodes": max_trail_nodes,
		"mutator_profiles": mutator_profiles,
		"world_reward_profiles": world_reward_profiles,
	}


func _smoke_run_obstacle_prop_rig_sample() -> Dictionary:
	var families := {}
	var sample_count := 0
	var total_nodes := 0
	var max_badge_count := 0
	var mutator_profiles := 0
	var world_billboard_profiles := 0
	for stage in library.stage_list():
		if sample_count >= 480:
			break
		var stage_dict: Dictionary = stage
		var built := _build_entities(stage_dict)
		for index in range(mini(built.size(), 5)):
			if sample_count >= 480:
				break
			var entity: Dictionary = built[index]
			var profile := _entity_prop_rig_profile(stage_dict, entity, index)
			var family := str(profile.get("family", ""))
			if not family.is_empty():
				families[family] = true
			total_nodes += int(profile.get("node_count", 0))
			max_badge_count = maxi(max_badge_count, int(profile.get("badge_count", 0)))
			if int(profile.get("mutator_count", 0)) > 0:
				mutator_profiles += 1
			if family == "world_billboard_rig":
				world_billboard_profiles += 1
			sample_count += 1
	var family_list := families.keys()
	family_list.sort()
	if families.size() < MIN_MEME_OBSTACLE_PROP_RIG_FAMILIES:
		return {
			"passed": false,
			"reason": "obstacle prop rig family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if total_nodes < MIN_MEME_OBSTACLE_PROP_RIG_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "obstacle prop rig node density too low",
			"total_nodes": total_nodes,
			"sample_count": sample_count,
		}
	if max_badge_count < 3 or mutator_profiles <= 0 or world_billboard_profiles <= 0:
		return {
			"passed": false,
			"reason": "obstacle prop rig badge/mutator/world signals did not populate",
			"max_badge_count": max_badge_count,
			"mutator_profiles": mutator_profiles,
			"world_billboard_profiles": world_billboard_profiles,
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"max_badge_count": max_badge_count,
		"mutator_profiles": mutator_profiles,
		"world_billboard_profiles": world_billboard_profiles,
	}


func _smoke_run_route_crowd_side_prop_sample() -> Dictionary:
	var families := {}
	var worlds := {}
	var sample_count := 0
	var total_props := 0
	var total_spectators := 0
	var max_sign_count := 0
	var mutator_profiles := 0
	for stage in library.stage_list():
		if sample_count >= 120:
			break
		var stage_dict: Dictionary = stage
		var profile := _route_crowd_side_prop_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty():
			families[family] = true
		worlds[str(profile.get("world_id", 1))] = true
		total_props += int(profile.get("prop_count", 0))
		total_spectators += int(profile.get("spectator_count", 0))
		max_sign_count = maxi(max_sign_count, int(profile.get("sign_count", 0)))
		if int(profile.get("mutator_count", 0)) > 0:
			mutator_profiles += 1
		sample_count += 1
	var family_list := families.keys()
	family_list.sort()
	if families.size() < MIN_MEME_ROUTE_CROWD_FAMILIES:
		return {
			"passed": false,
			"reason": "route crowd side-prop family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if total_props < MIN_MEME_ROUTE_CROWD_PROPS * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "route crowd side-prop density too low",
			"total_props": total_props,
			"sample_count": sample_count,
		}
	if total_spectators <= sample_count or max_sign_count < 4 or mutator_profiles <= 0 or worlds.size() < 4:
		return {
			"passed": false,
			"reason": "route crowd spectator/sign/mutator/world coverage missing",
			"total_spectators": total_spectators,
			"max_sign_count": max_sign_count,
			"mutator_profiles": mutator_profiles,
			"world_count": worlds.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_props": total_props,
		"total_spectators": total_spectators,
		"max_sign_count": max_sign_count,
		"mutator_profiles": mutator_profiles,
		"world_count": worlds.size(),
	}


func _smoke_run_route_beat_pulse_sample() -> Dictionary:
	var families := {}
	var worlds := {}
	var cue_tags := {}
	var sample_count := 0
	var total_nodes := 0
	var total_bands := 0
	var max_tick_count := 0
	var mutator_profiles := 0
	var finish_profiles := 0
	for stage in library.stage_list():
		if sample_count >= 120:
			break
		var stage_dict: Dictionary = stage
		var profile := _route_beat_pulse_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty():
			families[family] = true
		worlds[str(profile.get("world_id", 1))] = true
		cue_tags[str(profile.get("cue_tag", ""))] = true
		total_nodes += int(profile.get("node_count", 0))
		total_bands += int(profile.get("band_count", 0))
		max_tick_count = maxi(max_tick_count, int(profile.get("tick_count", 0)))
		if int(profile.get("mutator_count", 0)) > 0:
			mutator_profiles += 1
		if bool(profile.get("finish_focus", false)):
			finish_profiles += 1
		sample_count += 1
	var family_list := families.keys()
	family_list.sort()
	if families.size() < MIN_MEME_ROUTE_BEAT_FAMILIES:
		return {
			"passed": false,
			"reason": "route beat pulse family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if total_nodes < MIN_MEME_ROUTE_BEAT_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "route beat pulse node density too low",
			"families": family_list,
			"total_nodes": total_nodes,
			"sample_count": sample_count,
		}
	if total_bands <= sample_count or max_tick_count < 6 or mutator_profiles <= 0 or finish_profiles <= 0 or worlds.size() < 4 or cue_tags.size() < 1:
		return {
			"passed": false,
			"reason": "route beat pulse band/tick/mutator/finish/world/audio coverage missing",
			"total_bands": total_bands,
			"max_tick_count": max_tick_count,
			"mutator_profiles": mutator_profiles,
			"finish_profiles": finish_profiles,
			"world_count": worlds.size(),
			"cue_count": cue_tags.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_bands": total_bands,
		"max_tick_count": max_tick_count,
		"mutator_profiles": mutator_profiles,
		"finish_profiles": finish_profiles,
		"world_count": worlds.size(),
		"cue_count": cue_tags.size(),
	}


func _smoke_run_rival_lane_showdown_sample() -> Dictionary:
	var families := {}
	var worlds := {}
	var lane_coverage := {}
	var sample_count := 0
	var total_nodes := 0
	var total_gates := 0
	var max_afterimage_count := 0
	var mutator_profiles := 0
	var finish_profiles := 0
	var combo_profiles := 0
	var near_miss_profiles := 0
	for stage in library.stage_list():
		if sample_count >= 120:
			break
		var stage_dict: Dictionary = stage
		var profile := _rival_lane_showdown_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty():
			families[family] = true
		worlds[str(profile.get("world_id", 1))] = true
		var lane_focus: Array = profile.get("lane_focus", [0, 1, 2])
		for lane_value in lane_focus:
			lane_coverage[str(int(lane_value))] = true
		total_nodes += int(profile.get("node_count", 0))
		total_gates += int(profile.get("gate_count", 0))
		max_afterimage_count = maxi(max_afterimage_count, int(profile.get("afterimage_count", 0)))
		if int(profile.get("mutator_count", 0)) > 0:
			mutator_profiles += 1
		if bool(profile.get("finish_focus", false)):
			finish_profiles += 1
		if bool(profile.get("combo_focus", false)):
			combo_profiles += 1
		if bool(profile.get("near_miss_focus", false)):
			near_miss_profiles += 1
		sample_count += 1
	var family_list := families.keys()
	family_list.sort()
	if families.size() < MIN_MEME_RIVAL_LANE_FAMILIES:
		return {
			"passed": false,
			"reason": "rival lane showdown family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if total_nodes < MIN_MEME_RIVAL_LANE_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "rival lane showdown node density too low",
			"families": family_list,
			"total_nodes": total_nodes,
			"sample_count": sample_count,
		}
	if total_gates <= sample_count * 2 or max_afterimage_count < 7 or mutator_profiles <= 0 or finish_profiles <= 0 or combo_profiles <= 0 or near_miss_profiles <= 0 or worlds.size() < 4 or lane_coverage.size() < 3:
		return {
			"passed": false,
			"reason": "rival lane showdown gate/afterimage/combo/mutator/finish/lane coverage missing",
			"total_gates": total_gates,
			"max_afterimage_count": max_afterimage_count,
			"mutator_profiles": mutator_profiles,
			"finish_profiles": finish_profiles,
			"combo_profiles": combo_profiles,
			"near_miss_profiles": near_miss_profiles,
			"world_count": worlds.size(),
			"lane_count": lane_coverage.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_gates": total_gates,
		"max_afterimage_count": max_afterimage_count,
		"mutator_profiles": mutator_profiles,
		"finish_profiles": finish_profiles,
		"combo_profiles": combo_profiles,
		"near_miss_profiles": near_miss_profiles,
		"world_count": worlds.size(),
		"lane_count": lane_coverage.size(),
	}


func _smoke_run_runner_hero_fever_sample() -> Dictionary:
	var families := {}
	var worlds := {}
	var sample_count := 0
	var total_nodes := 0
	var total_rings := 0
	var max_afterimage_count := 0
	var tempo_profiles := 0
	var near_miss_profiles := 0
	var mutator_profiles := 0
	var coin_profiles := 0
	var slide_profiles := 0
	var finish_profiles := 0
	for stage in library.stage_list():
		if sample_count >= 120:
			break
		var stage_dict: Dictionary = stage
		var profile := _runner_hero_fever_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty():
			families[family] = true
		worlds[str(profile.get("world_id", 1))] = true
		total_nodes += int(profile.get("node_count", 0))
		total_rings += int(profile.get("ring_count", 0))
		max_afterimage_count = maxi(max_afterimage_count, int(profile.get("afterimage_count", 0)))
		if bool(profile.get("tempo_focus", false)):
			tempo_profiles += 1
		if bool(profile.get("near_miss_focus", false)):
			near_miss_profiles += 1
		if bool(profile.get("mutator_focus", false)):
			mutator_profiles += 1
		if bool(profile.get("coin_focus", false)):
			coin_profiles += 1
		if bool(profile.get("slide_focus", false)):
			slide_profiles += 1
		if bool(profile.get("finish_focus", false)):
			finish_profiles += 1
		sample_count += 1
	var family_list := families.keys()
	family_list.sort()
	if families.size() < MIN_MEME_RUNNER_HERO_FEVER_FAMILIES:
		return {
			"passed": false,
			"reason": "runner hero fever family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if total_nodes < MIN_MEME_RUNNER_HERO_FEVER_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "runner hero fever node density too low",
			"families": family_list,
			"total_nodes": total_nodes,
			"sample_count": sample_count,
		}
	if total_rings <= sample_count or max_afterimage_count < 7 or tempo_profiles <= 0 or near_miss_profiles <= 0 or mutator_profiles <= 0 or coin_profiles <= 0 or slide_profiles <= 0 or finish_profiles <= 0 or worlds.size() < 4:
		return {
			"passed": false,
			"reason": "runner hero fever focus/ring/world coverage missing",
			"total_rings": total_rings,
			"max_afterimage_count": max_afterimage_count,
			"tempo_profiles": tempo_profiles,
			"near_miss_profiles": near_miss_profiles,
			"mutator_profiles": mutator_profiles,
			"coin_profiles": coin_profiles,
			"slide_profiles": slide_profiles,
			"finish_profiles": finish_profiles,
			"world_count": worlds.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_rings": total_rings,
		"max_afterimage_count": max_afterimage_count,
		"tempo_profiles": tempo_profiles,
		"near_miss_profiles": near_miss_profiles,
		"mutator_profiles": mutator_profiles,
		"coin_profiles": coin_profiles,
		"slide_profiles": slide_profiles,
		"finish_profiles": finish_profiles,
		"world_count": worlds.size(),
	}


func _smoke_run_world_event_skyline_sample() -> Dictionary:
	var families := {}
	var worlds := {}
	var sample_count := 0
	var total_nodes := 0
	var total_skyline := 0
	var total_weather := 0
	var max_billboards := 0
	var max_drones := 0
	var coin_profiles := 0
	var mutator_profiles := 0
	var finish_profiles := 0
	var royal_profiles := 0
	var speed_profiles := 0
	for stage in library.stage_list():
		if sample_count >= 120:
			break
		var stage_dict: Dictionary = stage
		var profile := _world_event_skyline_profile(stage_dict)
		var family := str(profile.get("family", ""))
		if not family.is_empty():
			families[family] = true
		worlds[str(profile.get("world_id", 1))] = true
		total_nodes += int(profile.get("node_count", 0))
		total_skyline += int(profile.get("skyline_count", 0))
		total_weather += int(profile.get("weather_count", 0))
		max_billboards = maxi(max_billboards, int(profile.get("billboard_count", 0)))
		max_drones = maxi(max_drones, int(profile.get("drone_count", 0)))
		if bool(profile.get("coin_focus", false)):
			coin_profiles += 1
		if bool(profile.get("mutator_focus", false)):
			mutator_profiles += 1
		if bool(profile.get("finish_focus", false)):
			finish_profiles += 1
		if bool(profile.get("royal_focus", false)):
			royal_profiles += 1
		if bool(profile.get("speed_focus", false)):
			speed_profiles += 1
		sample_count += 1
	var family_list := families.keys()
	family_list.sort()
	if families.size() < MIN_MEME_WORLD_EVENT_FAMILIES:
		return {
			"passed": false,
			"reason": "world event skyline family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if total_nodes < MIN_MEME_WORLD_EVENT_NODES * maxi(1, sample_count):
		return {
			"passed": false,
			"reason": "world event skyline node density too low",
			"families": family_list,
			"total_nodes": total_nodes,
			"sample_count": sample_count,
		}
	if total_skyline <= sample_count * 3 or total_weather <= sample_count * 5 or max_billboards < 5 or max_drones < 5 or coin_profiles <= 0 or mutator_profiles <= 0 or finish_profiles <= 0 or royal_profiles <= 0 or speed_profiles <= 0 or worlds.size() < 4:
		return {
			"passed": false,
			"reason": "world event skyline coverage missing",
			"total_skyline": total_skyline,
			"total_weather": total_weather,
			"max_billboards": max_billboards,
			"max_drones": max_drones,
			"coin_profiles": coin_profiles,
			"mutator_profiles": mutator_profiles,
			"finish_profiles": finish_profiles,
			"royal_profiles": royal_profiles,
			"speed_profiles": speed_profiles,
			"world_count": worlds.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_skyline": total_skyline,
		"total_weather": total_weather,
		"max_billboards": max_billboards,
		"max_drones": max_drones,
		"coin_profiles": coin_profiles,
		"mutator_profiles": mutator_profiles,
		"finish_profiles": finish_profiles,
		"royal_profiles": royal_profiles,
		"speed_profiles": speed_profiles,
		"world_count": worlds.size(),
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
			"step": "meme_dash_smoke",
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
		"game": "meme-dash-arena",
		"results": smoke_results,
		"failures": smoke_failures,
	}
	_write_smoke_report(report)
	get_tree().quit(0 if smoke_failures.is_empty() else 1)


func _write_smoke_report(report: Dictionary) -> void:
	var target_path := smoke_test_output_path
	if target_path.strip_edges().is_empty():
		target_path = ProjectSettings.globalize_path("user://meme_dash_arena_smoke.json")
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
	if active_stage.is_empty():
		return false
	var objective := _objective_distance(active_stage)
	progress = objective * 0.42
	stage_time = maxf(1.0, float(active_stage.get("target_duration_seconds", 50)) * 0.32)
	collected_tokens = mini(maxi(1, int(active_stage.get("route_goal_tokens", 1))), 3)
	_update_play_labels()
	_apply_store_capture_overlay()
	queue_redraw()
	return true


func _apply_store_capture_overlay() -> void:
	var locale := LocaleBus.get_locale()
	var showcase_key := "store_showcase_title_tr" if locale == "tr" else "store_showcase_title_en"
	var subtitle_key := "store_showcase_subtitle_tr" if locale == "tr" else "store_showcase_subtitle_en"
	status_label.text = "%s | %s | %s" % [active_stage.get("display_name", "W1-01"), active_stage.get(showcase_key, "Lane Read Sprint"), _route_target_text(active_stage)]
	info_label.text = "%s\n%s" % [active_stage.get(showcase_key, "Lane Read Sprint"), active_stage.get(subtitle_key, "Dodge, jump, slide, and route tokens in one clean shot.")]
	info_label.position = Vector2(52, 126)
	info_label.size = Vector2(860, 112)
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
			"game": "meme-dash-arena",
			"stage_id": store_capture_stage_id,
			"locale": store_capture_locale,
			"requested_width": store_capture_width,
			"requested_height": store_capture_height,
			"output_path": store_capture_output_path,
		}
	)
	get_tree().quit(1)


func _finish_store_capture() -> void:
	var output_path := _store_capture_path(store_capture_output_path, "user://meme_dash_arena_store_capture.png")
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
	var raw_image_width := image.get_width()
	var raw_image_height := image.get_height()
	var normalization_mode := "none"
	if store_capture_width > 0 and store_capture_height > 0:
		var target_size := Vector2i(store_capture_width, store_capture_height)
		if image.get_width() >= target_size.x and image.get_height() >= target_size.y and (image.get_width() != target_size.x or image.get_height() != target_size.y):
			image = image.get_region(Rect2i(Vector2i.ZERO, target_size))
			normalization_mode = "top_left_crop_to_design_safe_area"
		if image.get_width() != target_size.x or image.get_height() != target_size.y:
			image.resize(target_size.x, target_size.y, Image.INTERPOLATE_LANCZOS)
			normalization_mode = "resize_to_target" if normalization_mode == "none" else "%s_then_resize_to_target" % normalization_mode
	image.convert(Image.FORMAT_RGB8)
	var directory := output_path.get_base_dir()
	if not directory.is_empty():
		DirAccess.make_dir_recursive_absolute(directory)
	var save_error := image.save_png(output_path)
	_write_store_capture_packet(
		{
			"status": "passed" if save_error == OK else "failed",
			"save_error": save_error,
			"game": "meme-dash-arena",
			"engine": Engine.get_version_info().get("string", ""),
			"stage_id": current_stage_id,
			"stage_display_name": active_stage.get("display_name", ""),
			"locale": LocaleBus.get_locale(),
			"output_path": output_path,
			"review_packet_path": review_packet_path,
			"image_width": image.get_width(),
			"image_height": image.get_height(),
			"raw_image_width": raw_image_width,
			"raw_image_height": raw_image_height,
			"normalization_mode": normalization_mode,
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
		"game": "meme-dash-arena",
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
	title_label.position = Vector2(52, 28)
	title_label.label_settings = _label_settings(52, Color("f5f7fc"))
	layer.add_child(title_label)

	status_label = Label.new()
	status_label.position = Vector2(52, 102)
	status_label.label_settings = _label_settings(24, Color("57e3ff"))
	layer.add_child(status_label)

	info_label = Label.new()
	info_label.position = Vector2(52, 140)
	info_label.size = Vector2(960, 120)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.label_settings = _label_settings(22, Color("f5f7fc"))
	layer.add_child(info_label)

	detail_label = Label.new()
	detail_label.position = Vector2(52, 272)
	detail_label.size = Vector2(960, 194)
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_label.label_settings = _label_settings(20, Color("d0d7e6"))
	layer.add_child(detail_label)

	stage_selector = OptionButton.new()
	stage_selector.position = Vector2(52, 486)
	stage_selector.size = Vector2(410, 58)
	stage_selector.item_selected.connect(_on_stage_selector_changed)
	layer.add_child(stage_selector)

	primary_button = Button.new()
	primary_button.position = Vector2(482, 486)
	primary_button.size = Vector2(250, 58)
	primary_button.pressed.connect(_on_primary_pressed)
	layer.add_child(primary_button)

	retry_button = Button.new()
	retry_button.position = Vector2(752, 486)
	retry_button.size = Vector2(250, 58)
	retry_button.pressed.connect(_on_retry_pressed)
	layer.add_child(retry_button)

	language_button = Button.new()
	language_button.position = Vector2(820, 28)
	language_button.size = Vector2(182, 48)
	language_button.pressed.connect(_on_language_pressed)
	layer.add_child(language_button)

	haptics_button = Button.new()
	haptics_button.position = Vector2(820, 86)
	haptics_button.size = Vector2(182, 42)
	haptics_button.pressed.connect(_on_haptics_pressed)
	layer.add_child(haptics_button)

	motion_button = Button.new()
	motion_button.position = Vector2(820, 136)
	motion_button.size = Vector2(182, 42)
	motion_button.pressed.connect(_on_motion_pressed)
	layer.add_child(motion_button)

	touch_left_button = Button.new()
	touch_left_button.position = Vector2(52, 1668)
	touch_left_button.size = Vector2(150, 72)
	touch_left_button.visible = false
	touch_left_button.pressed.connect(_on_touch_left_pressed)
	layer.add_child(touch_left_button)

	touch_right_button = Button.new()
	touch_right_button.position = Vector2(222, 1668)
	touch_right_button.size = Vector2(150, 72)
	touch_right_button.visible = false
	touch_right_button.pressed.connect(_on_touch_right_pressed)
	layer.add_child(touch_right_button)

	touch_slide_button = Button.new()
	touch_slide_button.position = Vector2(694, 1668)
	touch_slide_button.size = Vector2(150, 72)
	touch_slide_button.visible = false
	touch_slide_button.pressed.connect(_on_touch_slide_pressed)
	layer.add_child(touch_slide_button)

	touch_jump_button = Button.new()
	touch_jump_button.position = Vector2(864, 1668)
	touch_jump_button.size = Vector2(150, 72)
	touch_jump_button.visible = false
	touch_jump_button.pressed.connect(_on_touch_jump_pressed)
	layer.add_child(touch_jump_button)

	result_backdrop = ColorRect.new()
	result_backdrop.position = Vector2.ZERO
	result_backdrop.size = Vector2(1080, 1920)
	result_backdrop.color = Color(0.03, 0.05, 0.08, 0.28)
	result_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_backdrop.visible = false
	layer.add_child(result_backdrop)

	result_panel = PanelContainer.new()
	result_panel.position = Vector2(88, 1482)
	result_panel.size = Vector2(904, 290)
	result_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_panel.visible = false
	result_panel.pivot_offset = result_panel.size * 0.5
	layer.add_child(result_panel)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("17202b")
	panel_style.corner_radius_top_left = 28
	panel_style.corner_radius_top_right = 28
	panel_style.corner_radius_bottom_left = 28
	panel_style.corner_radius_bottom_right = 28
	panel_style.border_width_left = 4
	panel_style.border_width_top = 4
	panel_style.border_width_right = 4
	panel_style.border_width_bottom = 4
	panel_style.border_color = Color("57e3ff")
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	panel_style.shadow_size = 18
	result_panel.add_theme_stylebox_override("panel", panel_style)

	var panel_margin := MarginContainer.new()
	panel_margin.add_theme_constant_override("margin_left", 28)
	panel_margin.add_theme_constant_override("margin_top", 22)
	panel_margin.add_theme_constant_override("margin_right", 28)
	panel_margin.add_theme_constant_override("margin_bottom", 22)
	result_panel.add_child(panel_margin)

	var panel_layout := VBoxContainer.new()
	panel_layout.add_theme_constant_override("separation", 10)
	panel_margin.add_child(panel_layout)

	result_title_label = Label.new()
	result_title_label.label_settings = _label_settings(30, Color("f5f7fc"))
	panel_layout.add_child(result_title_label)

	result_summary_label = Label.new()
	result_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_summary_label.label_settings = _label_settings(22, Color("f5f7fc"))
	panel_layout.add_child(result_summary_label)

	result_hint_label = Label.new()
	result_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_hint_label.label_settings = _label_settings(18, Color("d0d7e6"))
	panel_layout.add_child(result_hint_label)

	_style_button(stage_selector, Color("1d2735"), Color("f5f7fc"), Color("57e3ff"))
	_style_button(primary_button, Color("57e3ff"), Color("10141f"), Color("b8ff65"))
	_style_button(retry_button, Color("ffc857"), Color("10141f"), Color("ff6b57"))
	_style_button(language_button, Color("1d2735"), Color("f5f7fc"), Color("ff5fd2"))
	_style_button(touch_left_button, Color("1d2735"), Color("f5f7fc"), Color("57e3ff"))
	_style_button(touch_right_button, Color("1d2735"), Color("f5f7fc"), Color("57e3ff"))
	_style_button(touch_jump_button, Color("b8ff65"), Color("10141f"), Color("57e3ff"))
	_style_button(touch_slide_button, Color("ffc857"), Color("10141f"), Color("ff5fd2"))
	_refresh_feedback_buttons()


func _setup_audio() -> void:
	ui_sfx_player = AudioStreamPlayer.new()
	action_sfx_player = AudioStreamPlayer.new()
	pickup_sfx_player = AudioStreamPlayer.new()
	result_sfx_player = AudioStreamPlayer.new()
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	music_player.volume_db = -14.0

	add_child(ui_sfx_player)
	add_child(action_sfx_player)
	add_child(pickup_sfx_player)
	add_child(result_sfx_player)
	add_child(music_player)

	_register_audio("ui_select", "res://audio/cc0/kenney/common/ui_select.ogg")
	_register_audio("ui_confirm", "res://audio/cc0/kenney/common/ui_confirm.ogg")
	_register_audio("ui_back", "res://audio/cc0/kenney/common/ui_back.ogg")
	_register_audio("dash_jump", "res://audio/cc0/kenney/meme-dash-arena/dash_jump.ogg")
	_register_audio("dash_coin", "res://audio/cc0/kenney/meme-dash-arena/dash_coin.ogg")
	_register_audio("dash_clear", "res://audio/cc0/kenney/meme-dash-arena/dash_clear.ogg")
	_register_audio("dash_fail", "res://audio/cc0/kenney/meme-dash-arena/dash_fail.ogg")
	_register_audio("meme_loop", "res://audio/meme-dash-arena/meme_loop.wav")
	for cue_name in ["dash_jump", "dash_coin", "dash_near_miss", "dash_world_event", "dash_surface_splash", "dash_weather_whoosh", "dash_contact_deform", "dash_clear", "dash_fail"]:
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


func _style_button(button: BaseButton, fill: Color, text_color: Color, border: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = fill
	normal.border_color = border
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(20)

	var hover := normal.duplicate()
	hover.bg_color = fill.lightened(0.08)

	var pressed := normal.duplicate()
	pressed.bg_color = fill.darkened(0.12)

	var disabled := normal.duplicate()
	disabled.bg_color = Color(fill.r, fill.g, fill.b, 0.38)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_disabled_color", Color(text_color.r, text_color.g, text_color.b, 0.5))
	button.add_theme_font_size_override("font_size", 20)


func _set_touch_controls_visible(is_visible: bool) -> void:
	if touch_left_button == null:
		return
	touch_left_button.visible = is_visible
	touch_right_button.visible = is_visible
	touch_jump_button.visible = is_visible
	touch_slide_button.visible = is_visible
	_refresh_touch_controls()


func _refresh_touch_controls() -> void:
	if touch_left_button == null:
		return
	touch_left_button.text = _t("meme.touch.left")
	touch_right_button.text = _t("meme.touch.right")
	touch_jump_button.text = _t("meme.touch.jump")
	touch_slide_button.text = _t("meme.touch.slide")

	var can_play := mode == "play"
	var lane_locked := can_play and _has_mutator("single_lane_only")
	touch_left_button.disabled = not can_play or lane_locked or player_lane <= 0
	touch_right_button.disabled = not can_play or lane_locked or player_lane >= 2
	touch_jump_button.disabled = not can_play or _has_mutator("jump_disabled") or jump_offset != 0.0 or _is_sliding()
	touch_slide_button.disabled = not can_play or jump_offset != 0.0
	for button in [touch_left_button, touch_right_button, touch_jump_button, touch_slide_button]:
		button.modulate = Color(1.0, 1.0, 1.0, 0.58) if button.disabled else Color.WHITE


func _sync_music() -> void:
	var stream = audio_streams.get("meme_loop", null)
	if stream == null:
		return
	var stage_ref := active_stage if not active_stage.is_empty() else preview_stage
	if music_player.stream != stream:
		music_player.stream = stream
	music_player.volume_db = float(stage_ref.get("music_volume_db", -14.0)) if not stage_ref.is_empty() else -14.0
	music_player.pitch_scale = float(stage_ref.get("music_pitch_scale", 1.0)) if not stage_ref.is_empty() else 1.0
	if not music_player.playing:
		music_player.play()


func _world_palette(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return WORLD_THEME_PALETTES.get("trashwave_boardwalk", {})
	return WORLD_THEME_PALETTES.get(str(stage.get("theme_id", "trashwave_boardwalk")), WORLD_THEME_PALETTES.get("trashwave_boardwalk", {}))


func _draw_backdrop(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	var sky: Color = palette.get("sky", Color("10141f"))
	var haze: Color = palette.get("haze", Color("17202b"))
	var road: Color = palette.get("road", Color("0d1118"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))

	PremiumCanvas.draw_vertical_gradient(self, Rect2(Vector2.ZERO, Vector2(1080, 1920)), sky.darkened(0.22), haze.lightened(0.08), 44)
	PremiumCanvas.draw_radial_glow(self, Vector2(848, 282), 330.0, Color(trim.r, trim.g, trim.b, 0.18), 9)
	PremiumCanvas.draw_radial_glow(self, Vector2(172, 496), 230.0, Color(lane.r, lane.g, lane.b, 0.12), 7)
	PremiumCanvas.draw_light_beams(self, Vector2(540, 0), Color(lane.r, lane.g, lane.b, 0.055), 280.0, 680.0, 5)
	PremiumCanvas.draw_fine_noise(self, Vector2(1080, 1920), Color(1.0, 1.0, 1.0, 0.025), 34.0, 1.0)
	PremiumCanvas.draw_depth_particles(self, Rect2(0, 90, 1080, 500), Color(trim.r, trim.g, trim.b, 0.075), ambient_phase, 36, 2.0)
	PremiumCanvas.draw_halftone_field(self, Rect2(668.0, 108.0, 330.0, 260.0), Color(accent.r, accent.g, accent.b, 0.055), ambient_phase, 11, 7, 7.0)
	PremiumCanvas.draw_confetti_stream(self, Rect2(44.0, 84.0, 992.0, 520.0), [lane, accent, trim], ambient_phase * 0.52, 38)
	PremiumCanvas.draw_neon_rain(self, Rect2(34.0, 78.0, 1012.0, 482.0), Color(lane.r, lane.g, lane.b, 0.085), ambient_phase * 0.92, 30)
	PremiumCanvas.draw_sticker_bomb(self, Rect2(70.0, 126.0, 940.0, 396.0), [lane, accent, trim, Color("ff5fd2")], ambient_phase, 24, 0.82)
	draw_rect(Rect2(0, 0, 1080, 640), Color(haze.r, haze.g, haze.b, 0.58))
	PremiumCanvas.draw_parallax_silhouette(self, Rect2(0.0, 220.0, 1080.0, 340.0), Color(lane.r, lane.g, lane.b, 0.34), ambient_phase * 0.42, 4, 14)
	for index in range(6):
		var band_y := 98.0 + index * 62.0
		draw_rect(
			Rect2(72.0 + index * 20.0, band_y, 936.0 - index * 40.0, 12.0),
			Color(lane.r, lane.g, lane.b, 0.04 + float(index) * 0.014)
		)

	var skyline_bottom := 560.0
	for tower in range(7):
		var width := 74.0 + float((tower * 19) % 60)
		var height := 150.0 + float((tower * 43) % 210)
		var x := 74.0 + tower * 146.0
		var rect := Rect2(x, skyline_bottom - height, width, height)
		draw_rect(Rect2(rect.position + Vector2(10.0, 18.0), rect.size), Color(0.0, 0.0, 0.0, 0.22))
		draw_rect(rect, Color(0.11, 0.15, 0.22, 0.88))
		draw_rect(Rect2(rect.position.x + 12.0, rect.position.y + 18.0, rect.size.x - 24.0, 14.0), Color(trim.r, trim.g, trim.b, 0.18))
		draw_rect(Rect2(rect.position.x + 16.0, rect.position.y + 48.0, rect.size.x - 32.0, 10.0), Color(lane.r, lane.g, lane.b, 0.14))

	for billboard in range(4):
		var billboard_rect := Rect2(118.0 + billboard * 226.0, 408.0 - float(billboard % 2) * 38.0, 158.0, 78.0)
		var fill := Color(haze.r, haze.g, haze.b, 0.86)
		var border := trim if billboard % 2 == 0 else lane
		var glow := accent if billboard % 2 == 0 else trim
		PremiumCanvas.draw_holo_billboard(self, billboard_rect, fill, border, glow, ambient_phase + billboard, 4)
		PremiumCanvas.draw_star_sparkle(self, billboard_rect.position + Vector2(128.0, 18.0), 16.0, Color(glow.r, glow.g, glow.b, 0.18), ambient_phase + billboard, 4)

	draw_rect(Rect2(0, 560, 1080, 1360), road)
	PremiumCanvas.draw_slanted_stripes(self, Rect2(82, 602, 916, 1210), Color(lane.r, lane.g, lane.b, 0.028), 12)
	PremiumCanvas.draw_floor_grid(self, Rect2(72, 610, 936, 1220), Color(1.0, 1.0, 1.0, 0.025), Color(lane.r, lane.g, lane.b, 0.055), 104.0)
	if kenney_platformer_tilemap != null:
		draw_texture_rect(kenney_platformer_tilemap, Rect2(72, 610, 936, 1220), true, Color(1.0, 1.0, 1.0, 0.045))
	_draw_market_runner_perspective_layer(palette, progress_ratio)
	_draw_world_track_material_layer(stage, palette, progress_ratio)
	PremiumCanvas.draw_speed_lines(self, Rect2(118.0, 676.0, 842.0, 1080.0), Color(trim.r, trim.g, trim.b, 0.065), ambient_phase * 1.8, 26, Vector2(0.0, 1.0))
	PremiumCanvas.draw_marquee_lights(self, Rect2(72, 610, 936, 1220), Color(trim.r, trim.g, trim.b, 0.22), ambient_phase, 26, 3.8)
	draw_rect(Rect2(54, 520, 972, 14), Color("1d2735"))
	draw_rect(Rect2(54, 520, 972 * progress_ratio, 14), lane)
	PremiumCanvas.draw_gloss_sweep(self, Rect2(54, 520, 972, 14), Color(1.0, 1.0, 1.0, 0.14), ambient_phase, 220.0)
	draw_rect(Rect2(72, 610, 936, 1220), Color(0.0, 0.0, 0.0, 0.08))
	draw_rect(Rect2(72, 610, 24, 1220), Color(lane.r, lane.g, lane.b, 0.14))
	draw_rect(Rect2(984, 610, 24, 1220), Color(trim.r, trim.g, trim.b, 0.12))
	PremiumCanvas.draw_corner_brackets(self, Rect2(72, 610, 936, 1220), Color(trim.r, trim.g, trim.b, 0.28), 58.0, 5.0)

	for lane_x in lane_positions:
		draw_line(Vector2(lane_x, 640), Vector2(lane_x, 1820), Color("1d2735"), 8.0)
		draw_line(Vector2(lane_x, 640), Vector2(lane_x, 1820), Color(lane.r, lane.g, lane.b, 0.08), 24.0)

	for stripe in range(7):
		var stripe_y := 650.0 + stripe * 170.0 + sin(ambient_phase * 1.5 + stripe) * 10.0
		draw_rect(Rect2(182.0, stripe_y, 716.0, 9.0), Color(trim.r, trim.g, trim.b, 0.12))
		draw_rect(Rect2(262.0 + float(stripe % 2) * 44.0, stripe_y + 28.0, 556.0, 6.0), Color(accent.r, accent.g, accent.b, 0.08))

	for arrow in range(5):
		var center_y := 740.0 + arrow * 210.0
		var drift := sin(ambient_phase * 2.0 + arrow) * 8.0
		var points := PackedVector2Array([
			Vector2(156.0, center_y + drift),
			Vector2(240.0, center_y - 18.0 + drift),
			Vector2(240.0, center_y - 8.0 + drift),
			Vector2(392.0, center_y - 8.0 + drift),
			Vector2(392.0, center_y + 8.0 + drift),
			Vector2(240.0, center_y + 8.0 + drift),
			Vector2(240.0, center_y + 18.0 + drift),
		])
		draw_colored_polygon(points, Color(accent.r, accent.g, accent.b, 0.1))
	PremiumCanvas.draw_letterbox_vignette(self, Vector2(1080, 1920), Color(0.0, 0.0, 0.0, 0.18))


func _draw_market_runner_perspective_layer(palette: Dictionary, progress_ratio: float) -> void:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var horizon := Vector2(540.0, 582.0)
	var bottom_y := 1830.0
	var left_bottom := Vector2(88.0, bottom_y)
	var right_bottom := Vector2(992.0, bottom_y)
	draw_colored_polygon(
		PackedVector2Array([
			horizon + Vector2(-110.0, 0.0),
			horizon + Vector2(110.0, 0.0),
			right_bottom,
			left_bottom,
		]),
		Color(lane.r, lane.g, lane.b, 0.045)
	)
	for boundary in range(4):
		var lane_ratio := float(boundary) / 3.0
		var bottom_x := lerpf(left_bottom.x, right_bottom.x, lane_ratio)
		var top_x := lerpf(horizon.x - 118.0, horizon.x + 118.0, lane_ratio)
		draw_line(Vector2(top_x, horizon.y), Vector2(bottom_x, bottom_y), Color(lane.r, lane.g, lane.b, 0.18), 5.0)
		draw_line(Vector2(top_x, horizon.y), Vector2(bottom_x, bottom_y), Color(1.0, 1.0, 1.0, 0.045), 1.5)
	for segment in range(10):
		var t := fposmod(progress_ratio * 0.42 + float(segment) / 10.0 + ambient_phase * 0.035, 1.0)
		var eased := pow(t, 1.58)
		var y := lerpf(642.0, bottom_y, eased)
		var width := lerpf(220.0, 884.0, eased)
		var strip_height := lerpf(10.0, 24.0, eased)
		var alpha := lerpf(0.05, 0.18, eased)
		var strip_rect := Rect2(540.0 - width * 0.5, y, width, strip_height)
		draw_rect(strip_rect, Color(trim.r, trim.g, trim.b, alpha))
		draw_rect(Rect2(strip_rect.position + Vector2(width * 0.38, strip_height + 12.0), Vector2(width * 0.24, 4.0 + eased * 7.0)), Color(accent.r, accent.g, accent.b, alpha * 0.75))
	for gate in range(5):
		var t := fposmod(ambient_phase * 0.09 + float(gate) * 0.21 + progress_ratio * 0.22, 1.0)
		var eased := pow(t, 1.42)
		var center_y := lerpf(650.0, 1690.0, eased)
		var gate_width := lerpf(170.0, 680.0, eased)
		var gate_height := lerpf(46.0, 128.0, eased)
		var alpha := lerpf(0.05, 0.20, eased)
		var gate_color := lane if gate % 2 == 0 else trim
		var left := Vector2(540.0 - gate_width * 0.5, center_y)
		var right := Vector2(540.0 + gate_width * 0.5, center_y)
		draw_line(left, left + Vector2(0.0, gate_height), Color(gate_color.r, gate_color.g, gate_color.b, alpha), 6.0)
		draw_line(right, right + Vector2(0.0, gate_height), Color(gate_color.r, gate_color.g, gate_color.b, alpha), 6.0)
		draw_line(left, right, Color(gate_color.r, gate_color.g, gate_color.b, alpha * 0.84), 5.0)
		PremiumCanvas.draw_radial_glow(self, Vector2(540.0, center_y + gate_height * 0.28), gate_width * 0.38, Color(gate_color.r, gate_color.g, gate_color.b, alpha * 0.42), 4)


func _draw_world_track_material_layer(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	var theme := str(stage.get("theme_id", "trashwave_boardwalk"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var road: Color = palette.get("road", Color("0d1118"))
	var travel := progress_ratio * 18.0 + ambient_phase * 0.38
	for segment in range(18):
		var t := fposmod(float(segment) / 18.0 + travel * 0.055, 1.0)
		var depth := pow(t, 1.72)
		var y := lerpf(628.0, 1818.0, depth)
		var width := lerpf(236.0, 900.0, depth)
		var center := Vector2(540.0, y)
		var alpha := lerpf(0.035, 0.18, depth)
		match theme:
			"trashwave_boardwalk":
				draw_rect(Rect2(center.x - width * 0.5, y, width, 8.0 + depth * 14.0), Color(trim.r, trim.g, trim.b, alpha * 0.48))
				for bolt in [-0.38, 0.38]:
					draw_circle(center + Vector2(width * bolt, 6.0), 2.0 + depth * 4.0, Color(accent.r, accent.g, accent.b, alpha))
			"glitch_metro":
				var offset := sin(float(segment) * 2.1 + ambient_phase * 5.0) * (5.0 + depth * 18.0)
				draw_rect(Rect2(center.x - width * 0.5 + offset, y, width * 0.42, 5.0 + depth * 9.0), Color(lane.r, lane.g, lane.b, alpha))
				draw_rect(Rect2(center.x + width * 0.08 - offset, y + 12.0, width * 0.34, 4.0 + depth * 7.0), Color(trim.r, trim.g, trim.b, alpha * 0.76))
			"sticker_storm":
				for decal in range(3):
					var decal_x := center.x + (float(decal) - 1.0) * width * 0.26 + sin(float(segment + decal) * 1.7) * 18.0
					draw_circle(Vector2(decal_x, y + float(decal % 2) * 8.0), 5.0 + depth * 12.0, Color((accent if decal % 2 == 0 else lane), alpha * 0.62))
			"heat_leak":
				var crack_color := Color(lane.r, lane.g, lane.b, alpha)
				draw_line(center + Vector2(-width * 0.36, 0.0), center + Vector2(-width * 0.08, 12.0 + depth * 14.0), crack_color, 2.0 + depth * 3.0)
				draw_line(center + Vector2(-width * 0.08, 12.0 + depth * 14.0), center + Vector2(width * 0.28, -2.0), Color(trim.r, trim.g, trim.b, alpha * 0.78), 2.0 + depth * 2.0)
			"mono_overdrive":
				draw_rect(Rect2(center.x - width * 0.5, y, width, 4.0 + depth * 8.0), Color(1.0, 1.0, 1.0, alpha * 0.52))
				draw_rect(Rect2(center.x - width * 0.08, y + 12.0, width * 0.16, 3.0 + depth * 6.0), Color(lane.r, lane.g, lane.b, alpha))
			"royal_circuit":
				draw_arc(center, 20.0 + width * 0.18, 0.0, PI, 24, Color(trim.r, trim.g, trim.b, alpha), 2.0 + depth * 3.0)
				draw_circle(center + Vector2(0.0, 4.0), 4.0 + depth * 7.0, Color(accent.r, accent.g, accent.b, alpha * 0.74))
			_:
				draw_rect(Rect2(center.x - width * 0.5, y, width, 6.0), Color(lane.r, lane.g, lane.b, alpha * 0.5))
	for seam in range(4):
		var seam_x := 96.0 + float(seam) * 296.0
		draw_line(Vector2(540.0 + (seam_x - 540.0) * 0.18, 622.0), Vector2(seam_x, 1826.0), Color(road.lightened(0.26), 0.22), 2.0)


func _draw_foreground_speed_props(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var theme_seed: int = absi(str(stage.get("theme_id", "trashwave_boardwalk")).hash())
	for side_value in [-1, 1]:
		var side := int(side_value)
		for prop in range(5):
			var phase := fposmod(progress_ratio * 7.0 + ambient_phase * 0.22 + float(prop) * 0.19 + float(theme_seed % 17) * 0.013, 1.0)
			var depth := pow(phase, 1.45)
			var y := lerpf(704.0, 1810.0, depth)
			var x := 74.0 + depth * 92.0 if side < 0 else 1006.0 - depth * 92.0
			var scale := 0.45 + depth * 1.35
			var color := lane if (prop + side) % 2 == 0 else trim
			draw_rect(Rect2(x - 6.0 * scale, y - 86.0 * scale, 12.0 * scale, 92.0 * scale), Color(color.r, color.g, color.b, 0.10 + depth * 0.20))
			draw_circle(Vector2(x, y - 90.0 * scale), 11.0 * scale, Color(accent.r, accent.g, accent.b, 0.12 + depth * 0.18))
			var flag_dir := 1.0 if side < 0 else -1.0
			var flag := PackedVector2Array([
				Vector2(x, y - 82.0 * scale),
				Vector2(x + flag_dir * 42.0 * scale, y - 70.0 * scale + sin(ambient_phase * 5.0 + prop) * 5.0),
				Vector2(x, y - 53.0 * scale),
			])
			draw_colored_polygon(flag, Color(color.r, color.g, color.b, 0.12 + depth * 0.24))
			if depth > 0.64:
				draw_arc(Vector2(x + flag_dir * 22.0 * scale, y + 2.0), 18.0 * scale, 0.0, TAU, 18, Color(trim.r, trim.g, trim.b, 0.22), 4.0 * scale)


func _draw_theme_weather_layer(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	var theme := str(stage.get("theme_id", "trashwave_boardwalk"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var phase := ambient_phase + progress_ratio * 8.0
	for particle in range(30):
		var seed := float((particle * 73 + current_stage_id * 29) % 997)
		var x := fposmod(seed + phase * (22.0 + float(particle % 5) * 7.0), 1080.0)
		var y := 620.0 + fposmod(seed * 1.83 + phase * (54.0 + float(particle % 4) * 12.0), 1160.0)
		match theme:
			"trashwave_boardwalk":
				draw_line(Vector2(x, y), Vector2(x - 12.0, y + 34.0), Color(lane.r, lane.g, lane.b, 0.10), 2.0)
			"glitch_metro":
				draw_rect(Rect2(x, y, 18.0 + float(particle % 3) * 9.0, 3.0), Color((lane if particle % 2 == 0 else trim), 0.10))
			"sticker_storm":
				var size := 5.0 + float(particle % 4) * 2.0
				draw_colored_polygon(PackedVector2Array([Vector2(x, y - size), Vector2(x + size, y), Vector2(x, y + size), Vector2(x - size, y)]), Color((accent if particle % 2 == 0 else trim), 0.12))
			"heat_leak":
				draw_circle(Vector2(x, y), 2.0 + float(particle % 3), Color((lane if particle % 2 == 0 else trim), 0.15))
				draw_line(Vector2(x, y + 4.0), Vector2(x + sin(phase + particle) * 8.0, y - 18.0), Color(lane.r, lane.g, lane.b, 0.08), 2.0)
			"mono_overdrive":
				draw_line(Vector2(x, y), Vector2(x + 24.0, y), Color(1.0, 1.0, 1.0, 0.07), 2.0)
			"royal_circuit":
				draw_circle(Vector2(x, y), 4.0 + float(particle % 2) * 2.0, Color((trim if particle % 3 == 0 else accent), 0.13))
			_:
				draw_circle(Vector2(x, y), 3.0, Color(lane.r, lane.g, lane.b, 0.08))


func _draw_track_reflection_and_splash_layer(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var reflective := str(stage.get("theme_id", "trashwave_boardwalk")) in ["trashwave_boardwalk", "glitch_metro", "royal_circuit"]
	for patch_index in range(9):
		var t := fposmod(progress_ratio * 2.4 + ambient_phase * 0.07 + float(patch_index) / 9.0, 1.0)
		var depth := pow(t, 1.55)
		var y := lerpf(680.0, 1780.0, depth)
		var x := float(lane_positions[(patch_index + current_stage_id) % 3])
		var width := 34.0 + depth * 94.0
		var alpha := (0.10 if reflective else 0.045) + depth * 0.05
		draw_arc(Vector2(x, y), width, 0.0, PI, 24, Color((lane if patch_index % 2 == 0 else trim), alpha), 3.0 + depth * 3.0)
		draw_line(Vector2(x - width * 0.62, y + 5.0), Vector2(x + width * 0.62, y + 5.0), Color(accent.r, accent.g, accent.b, alpha * 0.58), 2.0)
	if mode == "play" and absf(jump_offset) < 8.0:
		var foot_center := Vector2(float(lane_positions[player_lane]), PLAYER_BASE_Y + 10.0)
		var speed_strength := clampf(_stage_speed(stage) / 260.0, 0.2, 1.0)
		for splash in range(7):
			var angle := -PI * 0.92 + float(splash) * PI * 0.14
			var length := 18.0 + float(splash % 3) * 10.0 + speed_strength * 20.0
			draw_line(foot_center, foot_center + Vector2(cos(angle), sin(angle)) * length, Color((lane if splash % 2 == 0 else trim), 0.12 + speed_strength * 0.12), 2.0)
		draw_arc(foot_center, 34.0 + speed_strength * 16.0, 0.0, PI, 20, Color(accent.r, accent.g, accent.b, 0.16), 3.0)


func _draw_route_population_layer(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var population_seed: int = absi((str(stage.get("theme_id", "route")) + str(stage.get("stage_id", 1))).hash())
	for side_value in [-1, 1]:
		var side := int(side_value)
		for person in range(5):
			var t := fposmod(progress_ratio * 3.2 + ambient_phase * 0.08 + float(person) * 0.21 + float(population_seed % 19) * 0.011, 1.0)
			var depth := pow(t, 1.42)
			var base := Vector2(112.0 + depth * 48.0 if side < 0 else 968.0 - depth * 48.0, lerpf(720.0, 1720.0, depth))
			var scale := 0.42 + depth * 0.92
			var body_color := accent if (person + side) % 3 == 0 else lane
			draw_circle(base + Vector2(0.0, -52.0 * scale), 10.0 * scale, Color(trim.r, trim.g, trim.b, 0.15 + depth * 0.12))
			draw_rect(Rect2(base.x - 10.0 * scale, base.y - 42.0 * scale, 20.0 * scale, 38.0 * scale), Color(body_color.r, body_color.g, body_color.b, 0.13 + depth * 0.16))
			var cheer := sin(ambient_phase * 4.0 + float(person + side * 2)) * 8.0 * scale
			draw_line(base + Vector2(-8.0 * scale, -30.0 * scale), base + Vector2(-24.0 * scale, -48.0 * scale + cheer), Color(trim.r, trim.g, trim.b, 0.15 + depth * 0.14), 3.0 * scale)
			draw_line(base + Vector2(8.0 * scale, -30.0 * scale), base + Vector2(24.0 * scale, -48.0 * scale - cheer), Color(accent.r, accent.g, accent.b, 0.15 + depth * 0.14), 3.0 * scale)
			if person % 2 == 0:
				draw_rect(Rect2(base.x - 20.0 * scale, base.y - 76.0 * scale, 40.0 * scale, 16.0 * scale), Color(body_color.r, body_color.g, body_color.b, 0.12 + depth * 0.12))


func _draw_entity(origin: Vector2, entity: Dictionary, palette: Dictionary) -> void:
	var entity_type := str(entity.get("type", "hurdle"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	_draw_entity_variant_silhouette(origin, entity, palette)
	_draw_entity_contact_deformation(origin, entity, palette)
	_draw_entity_prop_rig(origin, entity, palette)
	_draw_entity_telegraph(origin, entity_type, palette)
	match entity_type:
		"coin":
			PremiumCanvas.draw_comic_burst(self, Vector2(origin.x + 48.0, origin.y - 18.0), 26.0, 43.0, Color(trim.r, trim.g, trim.b, 0.11), 10, ambient_phase)
			PremiumCanvas.draw_star_sparkle(self, Vector2(origin.x + 74.0, origin.y - 44.0), 12.0, Color(1.0, 1.0, 1.0, 0.36), ambient_phase, 4)
			PremiumCanvas.draw_premium_coin(self, Vector2(origin.x + 48.0, origin.y - 18.0), 23.0, trim, Color("fff7d6"), ambient_phase)
		"arch":
			PremiumCanvas.draw_radial_glow(self, origin + Vector2(48.0, 6.0), 76.0, Color(lane.r, lane.g, lane.b, 0.12), 5)
			PremiumCanvas.draw_holo_billboard(self, Rect2(origin.x - 4.0, origin.y - 54.0, 104.0, 30.0), Color("10141f", 0.72), lane, accent, ambient_phase, 2)
			draw_rect(Rect2(origin.x + 8.0, origin.y - 16.0, 80.0, 18.0), lane)
			draw_rect(Rect2(origin.x + 12.0, origin.y - 16.0, 10.0, 56.0), lane)
			draw_rect(Rect2(origin.x + 74.0, origin.y - 16.0, 10.0, 56.0), lane)
			draw_rect(Rect2(origin.x + 16.0, origin.y - 10.0, 68.0, 8.0), Color(accent.r, accent.g, accent.b, 0.26))
		"blocker":
			draw_rect(Rect2(origin.x + 8.0, origin.y - 106.0, 96.0, 138.0), Color(0.0, 0.0, 0.0, 0.22))
			PremiumCanvas.draw_radial_glow(self, origin + Vector2(48.0, -46.0), 78.0, Color("ff5fd2", 0.13), 5)
			draw_rect(Rect2(origin.x, origin.y - 116.0, 96.0, 138.0), Color("ff5fd2"))
			PremiumCanvas.draw_slanted_stripes(self, Rect2(origin.x + 8.0, origin.y - 108.0, 80.0, 122.0), Color(trim.r, trim.g, trim.b, 0.16), 5)
			draw_rect(Rect2(origin.x, origin.y - 116.0, 96.0, 138.0), Color("10141f"), false, 4.0)
			draw_rect(Rect2(origin.x + 10.0, origin.y - 98.0, 76.0, 18.0), Color("10141f"))
			draw_rect(Rect2(origin.x + 16.0, origin.y - 64.0, 64.0, 10.0), Color(trim.r, trim.g, trim.b, 0.28))
		_:
			draw_rect(Rect2(origin.x + 8.0, origin.y - 64.0, 96.0, 74.0), Color(0.0, 0.0, 0.0, 0.2))
			draw_rect(Rect2(origin.x, origin.y - 74.0, 96.0, 74.0), Color("ff6b57"))
			draw_rect(Rect2(origin.x, origin.y - 74.0, 96.0, 74.0), Color("10141f"), false, 4.0)
			draw_rect(Rect2(origin.x + 12.0, origin.y - 62.0, 72.0, 12.0), Color(accent.r, accent.g, accent.b, 0.24))
	var animated_cell := _entity_animated_cell(entity)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		animated_cell,
		_meme_entity_atlas_rect(origin, entity_type),
		Color(1.0, 1.0, 1.0, 0.58)
	)
	_draw_entity_family_decals(origin, entity, palette, animated_cell)


func _draw_entity_contact_deformation(origin: Vector2, entity: Dictionary, palette: Dictionary) -> void:
	var entity_type := str(entity.get("type", "hurdle"))
	var distance := absf(float(entity.get("distance", 0.0)) - progress) if mode == "play" else absf(float(entity.get("distance", 0.0)))
	var pressure := clampf(1.0 - distance / 94.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(ambient_phase * 7.0 + float(entity.get("distance", 0.0)) * 0.08)
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var base := origin + Vector2(48.0, 12.0)
	var contact_points := PackedVector2Array()
	for point_index in range(18):
		var angle := float(point_index) * TAU / 18.0
		contact_points.append(base + Vector2(cos(angle) * (46.0 + pressure * 22.0), sin(angle) * (8.0 - pressure * 2.0)))
	draw_colored_polygon(contact_points, Color(0.0, 0.0, 0.0, 0.18 + pressure * 0.12))
	match entity_type:
		"coin":
			for ring in range(3):
				draw_arc(origin + Vector2(48.0, -18.0), 27.0 + float(ring) * 9.0 + pulse * 3.0, -PI * 0.18, PI * 1.18, 22, Color(trim.r, trim.g, trim.b, 0.08 + pressure * 0.10), 2.0)
		"arch":
			var flex := (pulse - 0.5) * 8.0 + pressure * 10.0
			draw_line(origin + Vector2(18.0, 34.0), origin + Vector2(10.0 - flex, 48.0), Color(lane.r, lane.g, lane.b, 0.28), 5.0)
			draw_line(origin + Vector2(78.0, 34.0), origin + Vector2(86.0 + flex, 48.0), Color(accent.r, accent.g, accent.b, 0.28), 5.0)
		"blocker":
			var bend := pressure * 14.0 + pulse * 3.0
			draw_line(origin + Vector2(8.0, -106.0), origin + Vector2(48.0 + bend, -44.0), Color(trim.r, trim.g, trim.b, 0.24), 4.0)
			draw_line(origin + Vector2(48.0 + bend, -44.0), origin + Vector2(88.0, 12.0), Color(accent.r, accent.g, accent.b, 0.20), 3.0)
		_:
			var compression := 6.0 + pressure * 18.0
			for spring in [-1, 1]:
				var sx := origin.x + 48.0 + float(spring) * 28.0
				draw_polyline(PackedVector2Array([Vector2(sx - 7.0, origin.y - 3.0), Vector2(sx + 7.0, origin.y + compression * 0.30), Vector2(sx - 7.0, origin.y + compression * 0.64), Vector2(sx + 7.0, origin.y + compression)]), Color(accent.r, accent.g, accent.b, 0.24), 3.0)


func _draw_entity_variant_silhouette(origin: Vector2, entity: Dictionary, palette: Dictionary) -> void:
	var family := str(entity.get("route_family", "read"))
	var animation_family := str(entity.get("animation_family", family))
	var danger := clampi(int(entity.get("danger_level", 1)), 1, 6)
	var tier := clampi(int(entity.get("silhouette_tier", danger)), 1, 6)
	var family_color := _entity_family_color(family, palette)
	var trim: Color = palette.get("trim", Color("ffc857"))
	var center := origin + Vector2(48.0, -34.0)
	var pulse := 0.5 + 0.5 * sin(ambient_phase * 3.3 + float(entity.get("distance", 0.0)) * 0.05)
	PremiumCanvas.draw_shadow(self, origin + Vector2(48.0, 18.0), Vector2(94.0 + float(tier) * 6.0, 18.0), 0.20 + float(danger) * 0.012)
	match animation_family:
		"reward", "reward_snake":
			PremiumCanvas.draw_comic_burst(self, center + Vector2(0.0, 12.0), 18.0 + float(tier) * 3.0, 52.0 + float(tier) * 5.0, Color(trim.r, trim.g, trim.b, 0.08 + pulse * 0.04), 10, ambient_phase)
			for orbit in range(mini(5, tier + 1)):
				var angle := ambient_phase * 1.8 + float(orbit) * TAU / float(mini(5, tier + 1))
				draw_circle(center + Vector2(cos(angle), sin(angle)) * (34.0 + float(tier) * 2.0), 3.5, Color(trim.r, trim.g, trim.b, 0.18 + pulse * 0.06))
		"slide_gate":
			draw_rect(Rect2(origin.x - 16.0, origin.y - 66.0, 128.0, 20.0), Color(family_color.r, family_color.g, family_color.b, 0.10 + pulse * 0.05))
			for strip in range(3):
				draw_line(origin + Vector2(-10.0, -56.0 + float(strip) * 18.0), origin + Vector2(108.0, -70.0 + float(strip) * 18.0), Color(trim.r, trim.g, trim.b, 0.14 + float(strip) * 0.035), 3.0)
		"jump_float", "jump_gate":
			var spike_count := 3 + mini(3, int(floor(float(danger) / 2.0)))
			for spike in range(spike_count):
				var spike_x := origin.x + 10.0 + float(spike) * (76.0 / float(maxi(1, spike_count - 1)))
				draw_line(Vector2(spike_x, origin.y - 88.0), Vector2(spike_x + 10.0, origin.y - 108.0 - pulse * 8.0), Color(family_color.r, family_color.g, family_color.b, 0.18 + float(danger) * 0.018), 3.0)
			if animation_family == "jump_float":
				PremiumCanvas.draw_radial_glow(self, center + Vector2(0.0, -28.0), 54.0 + pulse * 18.0, Color(family_color.r, family_color.g, family_color.b, 0.10), 4)
		"block_wall":
			for slab in range(3):
				var slab_rect := Rect2(origin.x - 8.0 + float(slab) * 34.0, origin.y - 126.0 + float(slab % 2) * 10.0, 28.0, 150.0)
				draw_rect(slab_rect, Color(family_color.r, family_color.g, family_color.b, 0.10 + float(danger) * 0.018))
				draw_rect(slab_rect, Color("10141f", 0.32), false, 2.0)
		_:
			PremiumCanvas.draw_radial_glow(self, center, 54.0 + float(tier) * 8.0, Color(family_color.r, family_color.g, family_color.b, 0.08), 4)


func _draw_entity_prop_rig(origin: Vector2, entity: Dictionary, palette: Dictionary) -> void:
	var family := str(entity.get("prop_rig_family", "jump_pad_rig"))
	var node_count := clampi(int(entity.get("prop_rig_nodes", MIN_MEME_OBSTACLE_PROP_RIG_NODES)), MIN_MEME_OBSTACLE_PROP_RIG_NODES, 18)
	var badge_count := clampi(int(entity.get("prop_rig_badges", 1)), 1, 6)
	var tier := clampi(int(entity.get("prop_rig_tier", 1)), 1, 8)
	var atlas_seed := int(entity.get("prop_rig_atlas_seed", int(entity.get("variant_cell", 0))))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var haze: Color = palette.get("haze", Color("17202b"))
	var family_color := _entity_prop_rig_color(family, palette)
	var pulse := 0.5 + 0.5 * sin(ambient_phase * 2.6 + float(entity.get("distance", 0.0)) * 0.04)
	var rig_center := origin + Vector2(48.0, -42.0)
	PremiumCanvas.draw_radial_glow(self, rig_center, 62.0 + float(tier) * 7.0, Color(family_color.r, family_color.g, family_color.b, 0.055 + pulse * 0.035), 4)
	match family:
		"coin_billboard":
			var board_rect := Rect2(origin.x - 18.0, origin.y - 118.0, 132.0, 54.0)
			draw_rect(Rect2(board_rect.position + Vector2(5.0, 7.0), board_rect.size), Color(0.0, 0.0, 0.0, 0.13))
			draw_rect(board_rect, Color(haze.r, haze.g, haze.b, 0.44))
			draw_rect(board_rect, Color(trim.r, trim.g, trim.b, 0.30), false, 2.4)
			for post in [0, 1]:
				var x := board_rect.position.x + 22.0 + float(post) * 88.0
				draw_rect(Rect2(x, board_rect.end.y - 2.0, 7.0, 48.0), Color(lane.r, lane.g, lane.b, 0.22))
			for coin in range(mini(4, badge_count + 1)):
				PremiumCanvas.draw_premium_coin(self, board_rect.position + Vector2(26.0 + float(coin) * 24.0, 28.0 + sin(ambient_phase * 2.0 + coin) * 2.5), 6.0, Color(trim.r, trim.g, trim.b, 0.44), Color(1.0, 1.0, 1.0, 0.22), ambient_phase + coin)
		"slide_gate_rig":
			for rail in range(3):
				var y := origin.y - 76.0 + float(rail) * 21.0
				draw_line(Vector2(origin.x - 18.0, y), Vector2(origin.x + 116.0, y - 10.0), Color(family_color.r, family_color.g, family_color.b, 0.14 + float(rail) * 0.035), 4.0)
			for hinge in range(4):
				draw_circle(origin + Vector2(2.0 + float(hinge) * 32.0, -36.0 + sin(ambient_phase + hinge) * 3.0), 4.0, Color(trim.r, trim.g, trim.b, 0.26))
		"jump_pad_rig":
			var pad_rect := Rect2(origin.x - 10.0, origin.y - 16.0, 116.0, 24.0)
			draw_rect(pad_rect, Color(family_color.r, family_color.g, family_color.b, 0.20))
			draw_rect(pad_rect, Color("10141f", 0.32), false, 2.4)
			for spring in range(4):
				var x := origin.x + 6.0 + float(spring) * 25.0
				draw_arc(Vector2(x, origin.y - 28.0), 9.0 + pulse * 3.0, -PI * 0.8, PI * 0.8, 14, Color(trim.r, trim.g, trim.b, 0.25), 2.0)
			draw_line(origin + Vector2(-8.0, -96.0), origin + Vector2(104.0, -118.0), Color(family_color.r, family_color.g, family_color.b, 0.14), 3.0)
		"blocker_wall_rig":
			for slab in range(4):
				var slab_rect := Rect2(origin.x - 18.0 + float(slab) * 32.0, origin.y - 132.0 + float(slab % 2) * 8.0, 24.0, 156.0)
				draw_rect(slab_rect, Color(family_color.r, family_color.g, family_color.b, 0.13 + float(slab) * 0.018))
				draw_rect(slab_rect, Color("10141f", 0.34), false, 2.0)
			for bolt in range(mini(node_count, 8)):
				draw_circle(origin + Vector2(-8.0 + float(bolt % 4) * 32.0, -102.0 + float(int(bolt / 4)) * 68.0), 4.0, Color(trim.r, trim.g, trim.b, 0.30))
		"mutator_warning_rig":
			for node in range(node_count):
				var angle := -PI * 0.78 + float(node) * PI * 1.56 / float(maxi(1, node_count - 1))
				var pos := rig_center + Vector2(cos(angle), sin(angle)) * (54.0 + float(node % 3) * 5.0 + pulse * 6.0)
				draw_circle(pos, 4.0 + float(node % 2), Color("ff6b57", 0.26))
				if node % 3 == 0:
					draw_line(rig_center, pos, Color(accent.r, accent.g, accent.b, 0.10), 2.0)
			draw_arc(rig_center, 68.0 + pulse * 8.0, -PI * 0.62, PI * 1.18, 28, Color("ff6b57", 0.24), 3.0)
		"world_billboard_rig":
			var tower_rect := Rect2(origin.x + 76.0, origin.y - 150.0, 42.0, 124.0)
			draw_rect(tower_rect, Color(haze.r, haze.g, haze.b, 0.50))
			draw_rect(tower_rect, Color(family_color.r, family_color.g, family_color.b, 0.36), false, 2.6)
			for flag in range(3):
				var flag_rect := Rect2(tower_rect.position.x - 30.0, tower_rect.position.y + 12.0 + float(flag) * 32.0, 30.0, 14.0)
				draw_rect(flag_rect, Color(trim.r, trim.g, trim.b, 0.20 + float(flag) * 0.045))
				draw_line(flag_rect.position + Vector2(0.0, flag_rect.size.y), flag_rect.end, Color(accent.r, accent.g, accent.b, 0.18), 2.0)
	if production_atlas != null:
		for badge in range(badge_count):
			var badge_rect := Rect2(origin.x - 18.0 + float(badge) * 22.0, origin.y - 154.0 - float(badge % 2) * 7.0, 24.0, 24.0)
			PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(atlas_seed + badge * 13, 120), badge_rect, Color(1.0, 1.0, 1.0, 0.18 + float(tier) * 0.018))


func _entity_prop_rig_color(family: String, palette: Dictionary) -> Color:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	match family:
		"coin_billboard":
			return trim
		"slide_gate_rig":
			return lane
		"jump_pad_rig":
			return accent
		"blocker_wall_rig":
			return Color("ff5fd2")
		"mutator_warning_rig":
			return Color("ff6b57")
		"world_billboard_rig":
			return Color("f5f7fc").lerp(trim, 0.28)
		_:
			return accent


func _draw_entity_family_decals(origin: Vector2, entity: Dictionary, palette: Dictionary, animated_cell: int) -> void:
	var family := str(entity.get("route_family", "read"))
	var animation_family := str(entity.get("animation_family", family))
	var danger := clampi(int(entity.get("danger_level", 1)), 1, 6)
	var family_color := _entity_family_color(family, palette)
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var badge_rect := Rect2(origin.x + 64.0, origin.y - 132.0, 38.0, 38.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		animated_cell,
		badge_rect,
		Color(1.0, 1.0, 1.0, 0.30)
	)
	for pip in range(danger):
		var pip_rect := Rect2(origin.x - 8.0 + float(pip) * 13.0, origin.y + 28.0 + sin(ambient_phase * 2.0 + pip) * 2.0, 9.0, 5.0)
		draw_rect(pip_rect, Color(family_color.r, family_color.g, family_color.b, 0.20 + float(pip) * 0.018))
	match animation_family:
		"reward_snake":
			for tail in range(3):
				PremiumCanvas.draw_premium_coin(self, origin + Vector2(-18.0 - float(tail) * 18.0, -26.0 + float(tail) * 13.0), 5.5, Color(trim.r, trim.g, trim.b, 0.34), Color(1.0, 1.0, 1.0, 0.18), ambient_phase + tail)
		"slide_gate":
			draw_rect(Rect2(origin.x + 18.0, origin.y - 82.0, 60.0, 8.0), Color(accent.r, accent.g, accent.b, 0.24))
			draw_rect(Rect2(origin.x + 28.0, origin.y - 68.0, 40.0, 5.0), Color(1.0, 1.0, 1.0, 0.16))
		"jump_float", "jump_gate":
			for arc in range(2):
				draw_arc(origin + Vector2(48.0, -78.0), 34.0 + float(arc) * 16.0, -PI * 0.08, PI * 1.08, 22, Color(family_color.r, family_color.g, family_color.b, 0.18 - float(arc) * 0.045), 2.2)
		"block_wall":
			for slash in range(3):
				draw_line(origin + Vector2(6.0, -112.0 + float(slash) * 36.0), origin + Vector2(94.0, -92.0 + float(slash) * 36.0), Color(trim.r, trim.g, trim.b, 0.24), 3.0)


func _meme_entity_atlas_cell(entity_type: String, origin: Vector2) -> int:
	var seed := int(absf(origin.x * 0.13 + origin.y * 0.07 + float(current_stage_id)))
	match entity_type:
		"coin":
			return 12 + seed % 12
		"arch":
			return 24 + seed % 12
		"blocker":
			return 36 + seed % 12
		_:
			return 18 + seed % 30


func _meme_entity_atlas_rect(origin: Vector2, entity_type: String) -> Rect2:
	match entity_type:
		"coin":
			return Rect2(origin.x + 8.0, origin.y - 66.0, 82.0, 82.0)
		"arch":
			return Rect2(origin.x - 8.0, origin.y - 72.0, 112.0, 114.0)
		"blocker":
			return Rect2(origin.x - 10.0, origin.y - 124.0, 116.0, 150.0)
		_:
			return Rect2(origin.x - 4.0, origin.y - 88.0, 104.0, 108.0)


func _draw_entity_telegraph(origin: Vector2, entity_type: String, palette: Dictionary) -> void:
	if entity_type == "coin":
		return
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var center := origin + Vector2(48.0, -28.0)
	var pulse := 0.5 + 0.5 * sin(ambient_phase * 5.0 + origin.y * 0.01)
	var telegraph_color := lane if entity_type == "arch" else Color("ff6b57")
	PremiumCanvas.draw_radial_glow(self, center, 76.0 + pulse * 18.0, Color(telegraph_color.r, telegraph_color.g, telegraph_color.b, 0.08 + pulse * 0.05), 4)
	for ring in range(2):
		draw_arc(center, 42.0 + float(ring) * 18.0 + pulse * 8.0, -PI * 0.26, PI * 1.26, 26, Color(telegraph_color.r, telegraph_color.g, telegraph_color.b, 0.22 - float(ring) * 0.06), 2.4)
	if entity_type == "arch":
		draw_line(origin + Vector2(-8.0, 22.0), origin + Vector2(104.0, 22.0), Color(accent.r, accent.g, accent.b, 0.20), 3.0)
		for gate_dot in range(4):
			draw_circle(origin + Vector2(14.0 + float(gate_dot) * 24.0, 22.0), 4.0, Color(trim.r, trim.g, trim.b, 0.32))
	elif entity_type == "blocker":
		for slash in range(3):
			draw_line(origin + Vector2(4.0, -98.0 + float(slash) * 34.0), origin + Vector2(92.0, -70.0 + float(slash) * 34.0), Color(trim.r, trim.g, trim.b, 0.28), 3.0)
	else:
		draw_line(origin + Vector2(10.0, -84.0), origin + Vector2(86.0, -84.0), Color("ff6b57", 0.26), 3.0)
		draw_line(origin + Vector2(10.0, -42.0), origin + Vector2(86.0, -42.0), Color("ff6b57", 0.18), 2.0)


func _draw_mutator_screen_effects(palette: Dictionary) -> void:
	if mode != "play":
		return
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	if _has_mutator("low_gravity"):
		for bubble in range(8):
			var x := 96.0 + float(bubble) * 122.0
			var y := 706.0 + fposmod(ambient_phase * -42.0 + float(bubble) * 83.0, 930.0)
			draw_circle(Vector2(x, y), 7.0 + float(bubble % 3) * 4.0, Color(trim.r, trim.g, trim.b, 0.10))
			draw_arc(Vector2(x, y), 18.0, -PI * 0.3, PI * 1.1, 16, Color(trim.r, trim.g, trim.b, 0.16), 1.8)
	if _has_mutator("jump_disabled"):
		for bar in range(5):
			var y := 720.0 + float(bar) * 198.0 + sin(ambient_phase * 1.7 + bar) * 10.0
			draw_line(Vector2(118.0, y), Vector2(962.0, y - 28.0), Color("ff6b57", 0.085), 6.0)
	if _has_mutator("single_lane_only"):
		var x: float = float(lane_positions[LANE_LOCK_INDEX])
		for node in range(7):
			draw_circle(Vector2(x, 700.0 + float(node) * 152.0), 8.0, Color(accent.r, accent.g, accent.b, 0.18 + 0.05 * sin(ambient_phase * 2.0 + node)))


func _draw_route_sticker_layer(palette: Dictionary, progress_ratio: float) -> void:
	if production_atlas == null:
		return
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	for side in range(2):
		var base_x := 70.0 if side == 0 else 894.0
		for sticker in range(5):
			var y := 720.0 + float(sticker) * 190.0 + sin(ambient_phase * 1.2 + float(sticker + side * 7)) * 10.0
			var cell := 48 + int(float(current_stage_id) * 3.0 + float(sticker * 11 + side * 17) + progress_ratio * 40.0) % 66
			var rect := Rect2(base_x + float(sticker % 2) * 18.0, y, 92.0, 92.0)
			PremiumCanvas.draw_radial_glow(self, rect.get_center(), 58.0, Color(accent.r, accent.g, accent.b, 0.08), 4)
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				cell,
				rect,
				Color(1.0, 1.0, 1.0, 0.18)
			)
			if sticker % 2 == 0:
				PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(78.0, 16.0), 8.0, Color(trim.r, trim.g, trim.b, 0.20), ambient_phase + sticker, 4)


func _draw_route_tempo_meter(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var pressure := _route_pressure_level(stage)
	var meter_rect := Rect2(760.0, 632.0, 248.0, 42.0)
	draw_rect(Rect2(meter_rect.position + Vector2(5.0, 6.0), meter_rect.size), Color(0.0, 0.0, 0.0, 0.13))
	draw_rect(meter_rect, Color(0.05, 0.07, 0.12, 0.50))
	draw_rect(meter_rect, Color(trim.r, trim.g, trim.b, 0.22), false, 2.0)
	for slot in range(6):
		var fill_color := trim if slot < pressure else lane
		var alpha := 0.34 if slot < pressure else 0.09
		draw_rect(Rect2(meter_rect.position.x + 14.0 + float(slot) * 24.0, meter_rect.position.y + 11.0, 16.0, 20.0), Color(fill_color.r, fill_color.g, fill_color.b, alpha))
	var chain_slots := mini(6, maxi(0, near_miss_chain))
	for slot in range(6):
		var pip_center := meter_rect.position + Vector2(174.0 + float(slot) * 10.0, 21.0)
		var pip_color := accent if slot < chain_slots else Color(1.0, 1.0, 1.0, 0.10)
		var pip_radius := 5.2 if slot < chain_slots else 3.8
		draw_circle(pip_center, pip_radius, Color(pip_color.r, pip_color.g, pip_color.b, 0.32 if slot < chain_slots else 0.11))
	var tempo_ratio := clampf(float(route_tempo_points % 60) / 60.0, 0.0, 1.0)
	draw_rect(Rect2(meter_rect.position.x + 14.0, meter_rect.end.y - 8.0, 220.0, 4.0), Color(1.0, 1.0, 1.0, 0.08))
	draw_rect(Rect2(meter_rect.position.x + 14.0, meter_rect.end.y - 8.0, 220.0 * tempo_ratio, 4.0), Color(accent.r, accent.g, accent.b, 0.34))
	PremiumCanvas.draw_gloss_sweep(self, meter_rect, Color(1.0, 1.0, 1.0, 0.10), ambient_phase + progress_ratio, 96.0)
	if route_tempo_timer > 0.0 and mode == "play":
		var t := clampf(route_tempo_timer / 0.72, 0.0, 1.0)
		var pulse_color := trim if route_tempo_kind == "hurdle" else lane
		if route_tempo_kind == "coin":
			pulse_color = Color("ffc857")
		PremiumCanvas.draw_radial_glow(self, route_tempo_pos, 116.0 + (1.0 - t) * 78.0, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.16 * t), 6)
		for ring in range(3):
			draw_arc(route_tempo_pos, 42.0 + float(ring) * 22.0 + (1.0 - t) * 18.0, -PI * 0.78, PI * 1.28, 28, Color(pulse_color.r, pulse_color.g, pulse_color.b, (0.20 - float(ring) * 0.045) * t), 2.4)


func _draw_lane_pressure_overlays(stage: Dictionary, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var entities_to_scan := obstacles if mode == "play" else preview_entities
	if entities_to_scan.is_empty():
		return
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane_pressures := [0.0, 0.0, 0.0]
	var lane_rewards := [0, 0, 0]
	for entity in entities_to_scan:
		var entity_dict: Dictionary = entity
		if bool(entity_dict.get("claimed", false)):
			continue
		var relative_distance := float(entity_dict.get("distance", 0.0)) - progress
		if mode != "play":
			relative_distance = float(entity_dict.get("distance", 0.0))
		if relative_distance < -10.0 or relative_distance > 250.0:
			continue
		var lane_index: int = clampi(int(entity_dict.get("lane", LANE_LOCK_INDEX)), 0, 2)
		var closeness := clampf(1.0 - relative_distance / 250.0, 0.0, 1.0)
		var entity_type := str(entity_dict.get("type", ""))
		if entity_type == "coin":
			lane_rewards[lane_index] += 1
			lane_pressures[lane_index] += 0.25 + closeness * 0.5
		else:
			lane_pressures[lane_index] += float(entity_dict.get("danger_level", _route_pressure_level(stage))) * (0.32 + closeness)
	for lane_index in range(3):
		var pressure_ratio := clampf(float(lane_pressures[lane_index]) / 9.0, 0.0, 1.0)
		var reward_count: int = int(lane_rewards[lane_index])
		if pressure_ratio <= 0.02 and reward_count <= 0:
			continue
		var center_x: float = float(lane_positions[lane_index])
		var lane_signal_color := Color("ff6b57") if pressure_ratio > 0.52 else lane
		if reward_count > 0 and pressure_ratio < 0.34:
			lane_signal_color = trim
		draw_rect(Rect2(center_x - 74.0, 676.0, 148.0, 1086.0), Color(lane_signal_color.r, lane_signal_color.g, lane_signal_color.b, 0.025 + pressure_ratio * 0.07))
		draw_line(Vector2(center_x - 72.0, 694.0), Vector2(center_x - 72.0, 1734.0), Color(lane_signal_color.r, lane_signal_color.g, lane_signal_color.b, 0.06 + pressure_ratio * 0.12), 2.4)
		draw_line(Vector2(center_x + 72.0, 694.0), Vector2(center_x + 72.0, 1734.0), Color(lane_signal_color.r, lane_signal_color.g, lane_signal_color.b, 0.06 + pressure_ratio * 0.12), 2.4)
		var pip_count := mini(5, maxi(1, int(ceil(pressure_ratio * 5.0)) if pressure_ratio > 0.0 else reward_count))
		for pip in range(pip_count):
			var y := 720.0 + float(pip) * 28.0 + sin(ambient_phase * 2.0 + lane_index + pip) * 3.0
			var pip_color := lane_signal_color if pressure_ratio > 0.0 else accent
			draw_rect(Rect2(center_x - 22.0 + float(pip % 2) * 24.0, y, 16.0, 6.0), Color(pip_color.r, pip_color.g, pip_color.b, 0.18 + pressure_ratio * 0.20))
		if reward_count > 0:
			for reward in range(mini(reward_count, 3)):
				PremiumCanvas.draw_premium_coin(self, Vector2(center_x - 24.0 + float(reward) * 24.0, 686.0), 6.0, Color(trim.r, trim.g, trim.b, 0.32), Color(1.0, 1.0, 1.0, 0.20), ambient_phase + reward)


func _draw_entity_runtime_aura(origin: Vector2, entity: Dictionary, palette: Dictionary) -> void:
	var entity_type := str(entity.get("type", "hurdle"))
	var family := str(entity.get("route_family", _entity_route_family(active_stage if mode == "play" else preview_stage, entity)))
	var danger := clampi(int(entity.get("danger_level", 1)), 1, 6)
	var aura_color := _entity_family_color(family, palette)
	var center := origin + Vector2(48.0, -32.0)
	var pulse := 0.5 + 0.5 * sin(ambient_phase * 4.6 + origin.y * 0.015)
	var glow_alpha := 0.05 + float(danger) * 0.012
	if entity_type == "coin":
		glow_alpha = 0.05 + float(int(entity.get("reward_tier", 1))) * 0.014
	PremiumCanvas.draw_radial_glow(self, center, 64.0 + float(danger) * 12.0 + pulse * 12.0, Color(aura_color.r, aura_color.g, aura_color.b, glow_alpha), 5)
	if entity_type != "coin":
		var ring_count := mini(3, maxi(1, int(ceil(float(danger) / 2.0))))
		for ring in range(ring_count):
			draw_arc(center, 34.0 + float(ring) * 16.0 + pulse * 5.0, -PI * 0.68, PI * 1.18, 22, Color(aura_color.r, aura_color.g, aura_color.b, 0.16 + float(danger) * 0.018 - float(ring) * 0.035), 2.2)
		for pip in range(danger):
			var pip_x := origin.x + 12.0 + float(pip) * 14.0
			draw_rect(Rect2(pip_x, origin.y - 132.0 - float(pip % 2) * 5.0, 9.0, 5.0), Color(aura_color.r, aura_color.g, aura_color.b, 0.18 + float(pip) * 0.018))
	else:
		for spark in range(mini(4, int(entity.get("reward_tier", 1)) + 1)):
			PremiumCanvas.draw_star_sparkle(self, center + Vector2(-36.0 + float(spark) * 24.0, -38.0 + sin(ambient_phase + spark) * 4.0), 6.0, Color(aura_color.r, aura_color.g, aura_color.b, 0.20), ambient_phase + spark, 4)


func _draw_player(player_pos: Vector2, player_height: float) -> void:
	var palette := _active_skin_palette()
	var body_color: Color = palette.get("body", Color("b8ff65"))
	var trim_color: Color = palette.get("trim", Color("57e3ff"))
	var helmet_color: Color = palette.get("helmet", Color("f5f7fc"))
	var run_cycle := sin(ambient_phase * (9.0 if mode == "play" else 4.2))
	var stride := 1.0 if mode == "play" else 0.34
	var slide_squash := 1.0 if _is_sliding() else 0.0
	var airborne := clampf(absf(jump_offset) / 170.0, 0.0, 1.0)
	var bob := run_cycle * 7.0 * stride - airborne * 12.0 + slide_squash * 12.0
	var stretch := 1.0 + airborne * 0.10 - slide_squash * 0.18
	var width_scale := 1.0 - airborne * 0.05 + slide_squash * 0.22
	var pose_origin := player_pos + Vector2(0.0, bob)
	var body_rect := Rect2(pose_origin.x + 44.0 - 44.0 * width_scale, pose_origin.y, 88.0 * width_scale, player_height * stretch)
	PremiumCanvas.draw_shadow(self, Vector2(player_pos.x + 44.0, player_pos.y + player_height + 2.0), Vector2(112.0, 22.0), 0.28)
	PremiumCanvas.draw_action_trails(self, Vector2(player_pos.x + 36.0, player_pos.y + player_height * 0.54), Vector2(0.0, 1.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.24), ambient_phase, 5, 96.0)
	PremiumCanvas.draw_radial_glow(self, Vector2(player_pos.x + 44.0, player_pos.y + 38.0), 92.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.12), 5)
	var animation_cell := _runner_animation_cell()
	var pose_profile := _runner_pose_profile(animation_cell)
	_draw_runner_animation_trail(player_pos, pose_profile, trim_color)
	_draw_runner_frame_stack(player_pos, player_height, pose_profile, body_color, trim_color, helmet_color)
	PremiumCanvas.draw_capsule(self, Vector2(body_rect.position.x - 8.0, body_rect.position.y + 44.0 + run_cycle * 8.0), Vector2(30.0, 78.0), trim_color, Color("10141f"), 4.0)
	PremiumCanvas.draw_capsule(self, Vector2(body_rect.end.x + 8.0, body_rect.position.y + 50.0 - run_cycle * 8.0), Vector2(30.0, 82.0), trim_color.darkened(0.05), Color("10141f"), 4.0)
	draw_rect(Rect2(body_rect.position.x - 9.0, body_rect.position.y + 18.0, 24.0, body_rect.size.y * 0.56), Color("10141f", 0.42))
	draw_rect(body_rect, body_color)
	PremiumCanvas.draw_gloss_sweep(self, body_rect, Color(1.0, 1.0, 1.0, 0.13), ambient_phase * 1.5, 54.0)
	draw_rect(body_rect, Color("10141f"), false, 5.0)
	draw_rect(Rect2(body_rect.position.x + 14.0, body_rect.position.y + 18.0, body_rect.size.x - 28.0, 12.0), trim_color)
	draw_rect(Rect2(body_rect.position.x + 20.0, body_rect.position.y + 42.0, body_rect.size.x - 40.0, 10.0), Color(1.0, 1.0, 1.0, 0.18))
	var foot_y := body_rect.position.y + body_rect.size.y - 22.0
	draw_rect(Rect2(body_rect.position.x + 18.0 + run_cycle * 4.0, foot_y, 20.0, 30.0), Color("10141f"))
	draw_rect(Rect2(body_rect.end.x - 36.0 - run_cycle * 4.0, foot_y, 20.0, 30.0), Color("10141f"))
	draw_rect(Rect2(body_rect.position.x + 10.0 + run_cycle * 7.0, body_rect.end.y + 4.0, 34.0, 12.0), trim_color.darkened(0.16))
	draw_rect(Rect2(body_rect.end.x - 38.0 - run_cycle * 7.0, body_rect.end.y + 4.0, 34.0, 12.0), trim_color.darkened(0.10))
	var head_center := Vector2(body_rect.get_center().x, body_rect.position.y - 26.0 - airborne * 6.0)
	draw_circle(head_center, 28.0, helmet_color)
	draw_circle(head_center, 30.0, Color("10141f"), false, 4.0)
	draw_rect(Rect2(head_center.x - 22.0, head_center.y + 4.0, 44.0, 8.0), Color(0.06, 0.08, 0.12, 0.5))
	draw_circle(head_center + Vector2(-10.0, -4.0), 4.0, trim_color)
	draw_circle(head_center + Vector2(10.0, -4.0), 4.0, trim_color)
	_draw_runner_expressive_followthrough(head_center, body_rect, helmet_color, trim_color, body_color)
	_draw_runner_articulated_identity(body_rect, head_center, pose_profile, body_color, trim_color, helmet_color)
	draw_line(head_center + Vector2(-10.0, -16.0), head_center + Vector2(-20.0, -34.0), trim_color, 4.0)
	PremiumCanvas.draw_star_sparkle(self, head_center + Vector2(28.0, -20.0), 14.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.26), ambient_phase * 1.7, 4)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		animation_cell,
		Rect2(player_pos.x + 12.0, player_pos.y + 54.0, 64.0, 64.0),
		Color(1.0, 1.0, 1.0, 0.60)
	)
	_draw_runner_tempo_badges(player_pos, pose_profile, trim_color)


func _draw_runner_expressive_followthrough(head_center: Vector2, body_rect: Rect2, helmet_color: Color, trim_color: Color, body_color: Color) -> void:
	var reward_t := clampf(route_pickup_timer / 0.64, 0.0, 1.0)
	var danger_t := clampf(near_miss_timer / 0.58, 0.0, 1.0)
	var fail_t := clampf(cinematic_pulse_timer, 0.0, 1.0) if cinematic_pulse_kind == "fail" else 0.0
	if reward_t > 0.0:
		var reward_focus := route_pickup_pos if route_pickup_pos != Vector2.ZERO else head_center + Vector2(0.0, -80.0)
		var look_direction := (reward_focus - head_center).normalized()
		for eye_side in [-1, 1]:
			var eye := head_center + Vector2(float(eye_side) * 10.0, -4.0)
			draw_circle(eye + look_direction * 3.0, 3.0 + reward_t, Color("ffc857", 0.82 * reward_t))
		draw_arc(head_center + Vector2(0.0, 4.0), 13.0, PI * 0.18, PI * 0.82, 16, Color(trim_color.r, trim_color.g, trim_color.b, 0.62 * reward_t), 3.0)
		for cheek in [-1, 1]:
			draw_line(head_center + Vector2(float(cheek) * 18.0, 7.0), head_center + Vector2(float(cheek) * 24.0, 10.0), Color(body_color.r, body_color.g, body_color.b, 0.38 * reward_t), 2.0)
	if danger_t > 0.0:
		var lean := -1.0 if player_lane <= 1 else 1.0
		for eye_side in [-1, 1]:
			var eye_center := head_center + Vector2(float(eye_side) * 10.0, -4.0)
			draw_line(eye_center + Vector2(-5.0, lean * 2.0), eye_center + Vector2(5.0, -lean * 2.0), Color("10141f", 0.72 * danger_t), 3.0)
		draw_arc(head_center, 34.0 + danger_t * 5.0, -PI * 0.82, -PI * 0.18, 18, Color(trim_color.r, trim_color.g, trim_color.b, 0.30 * danger_t), 4.0)
		for streak in range(3):
			var y := head_center.y - 18.0 + float(streak) * 14.0
			draw_line(Vector2(body_rect.position.x - 18.0 - float(streak) * 9.0, y), Vector2(body_rect.position.x + 4.0, y + lean * 5.0), Color(helmet_color.r, helmet_color.g, helmet_color.b, 0.20 * danger_t), 3.0)
	if fail_t > 0.0:
		var recovery := 1.0 - fail_t
		draw_line(head_center + Vector2(-18.0, -18.0), head_center + Vector2(-4.0 + recovery * 5.0, -2.0), Color("ff6b57", 0.48 * fail_t), 3.0)
		draw_line(head_center + Vector2(-4.0 + recovery * 5.0, -2.0), head_center + Vector2(12.0, 12.0), Color("ffc857", 0.34 * fail_t), 2.0)
		draw_arc(head_center + Vector2(0.0, 6.0), 11.0, PI * 1.18, PI * 1.82, 14, Color("10141f", 0.72 * fail_t), 3.0)
		for follow in range(3):
			var follow_center := head_center + Vector2(-24.0 - float(follow) * 15.0, 8.0 + float(follow) * 4.0)
			draw_circle(follow_center, 12.0 - float(follow) * 2.0, Color(helmet_color.r, helmet_color.g, helmet_color.b, (0.14 - float(follow) * 0.03) * fail_t))


func _draw_runner_articulated_identity(body_rect: Rect2, head_center: Vector2, pose_profile: Dictionary, body_color: Color, trim_color: Color, helmet_color: Color) -> void:
	var pose := str(pose_profile.get("pose", "run"))
	var tempo_ratio := clampf(float(pose_profile.get("tempo_ratio", 0.0)), 0.0, 1.0)
	var cycle := sin(ambient_phase * (10.0 + tempo_ratio * 4.0))
	var shoulder_left := body_rect.position + Vector2(8.0, 30.0)
	var shoulder_right := body_rect.position + Vector2(body_rect.size.x - 8.0, 30.0)
	var hip_left := body_rect.position + Vector2(body_rect.size.x * 0.34, body_rect.size.y - 20.0)
	var hip_right := body_rect.position + Vector2(body_rect.size.x * 0.66, body_rect.size.y - 20.0)
	var elbow_left := shoulder_left + Vector2(-28.0 - cycle * 12.0, 24.0 + cycle * 10.0)
	var elbow_right := shoulder_right + Vector2(28.0 + cycle * 12.0, 24.0 - cycle * 10.0)
	var hand_left := elbow_left + Vector2(-18.0, 27.0 + cycle * 12.0)
	var hand_right := elbow_right + Vector2(18.0, 27.0 - cycle * 12.0)
	var knee_left := hip_left + Vector2(-11.0 + cycle * 16.0, 35.0)
	var knee_right := hip_right + Vector2(11.0 - cycle * 16.0, 35.0)
	var foot_left := knee_left + Vector2(-10.0 + cycle * 18.0, 32.0)
	var foot_right := knee_right + Vector2(10.0 - cycle * 18.0, 32.0)
	match pose:
		"jump":
			elbow_left = shoulder_left + Vector2(-34.0, -18.0)
			elbow_right = shoulder_right + Vector2(34.0, -20.0)
			hand_left = elbow_left + Vector2(-12.0, -28.0)
			hand_right = elbow_right + Vector2(12.0, -26.0)
			knee_left = hip_left + Vector2(-24.0, 18.0)
			knee_right = hip_right + Vector2(24.0, 18.0)
			foot_left = knee_left + Vector2(18.0, 22.0)
			foot_right = knee_right + Vector2(-18.0, 22.0)
		"slide":
			elbow_left = shoulder_left + Vector2(-38.0, 18.0)
			elbow_right = shoulder_right + Vector2(42.0, 8.0)
			hand_left = elbow_left + Vector2(-26.0, 8.0)
			hand_right = elbow_right + Vector2(30.0, 3.0)
			knee_left = hip_left + Vector2(-30.0, 19.0)
			knee_right = hip_right + Vector2(42.0, 12.0)
			foot_left = knee_left + Vector2(-32.0, 8.0)
			foot_right = knee_right + Vector2(38.0, 4.0)
		"tempo":
			elbow_left += Vector2(-10.0, -12.0)
			elbow_right += Vector2(10.0, -12.0)
			hand_left += Vector2(-8.0, -18.0)
			hand_right += Vector2(8.0, -18.0)
	_draw_runner_jointed_limb(shoulder_left, elbow_left, hand_left, trim_color, helmet_color, 7.0)
	_draw_runner_jointed_limb(shoulder_right, elbow_right, hand_right, trim_color.darkened(0.08), helmet_color, 7.0)
	_draw_runner_jointed_limb(hip_left, knee_left, foot_left, body_color.darkened(0.12), trim_color, 8.0)
	_draw_runner_jointed_limb(hip_right, knee_right, foot_right, body_color.darkened(0.18), trim_color, 8.0)
	for shoe in [foot_left, foot_right]:
		var shoe_pos: Vector2 = shoe
		draw_rect(Rect2(shoe_pos.x - 17.0, shoe_pos.y - 5.0, 34.0, 10.0), Color("10141f", 0.86))
		draw_line(shoe_pos + Vector2(-14.0, 4.0), shoe_pos + Vector2(17.0, 4.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.72), 3.0)
	var skin_id := _active_runner_skin_id()
	match skin_id:
		"glitch_lime":
			for chip in range(4):
				var chip_pos := body_rect.position + Vector2(-12.0 - float(chip % 2) * 8.0, 16.0 + float(chip) * 18.0)
				draw_rect(Rect2(chip_pos, Vector2(14.0 + float(chip % 2) * 8.0, 7.0)), Color(trim_color.r, trim_color.g, trim_color.b, 0.48))
		"pixel_heat":
			for vent in [-1.0, 1.0]:
				var vent_origin := body_rect.get_center() + Vector2(vent * body_rect.size.x * 0.56, -18.0)
				draw_line(vent_origin, vent_origin + Vector2(vent * 30.0, -20.0), Color("ff6b57", 0.58), 7.0)
				PremiumCanvas.draw_star_sparkle(self, vent_origin + Vector2(vent * 34.0, -22.0), 7.0, Color("ffc857", 0.42), ambient_phase + vent, 4)
		"aqua_static":
			var fin_left := PackedVector2Array([body_rect.position + Vector2(4.0, 24.0), body_rect.position + Vector2(-30.0, 46.0), body_rect.position + Vector2(4.0, 58.0)])
			var fin_right := PackedVector2Array([body_rect.position + Vector2(body_rect.size.x - 4.0, 24.0), body_rect.position + Vector2(body_rect.size.x + 30.0, 46.0), body_rect.position + Vector2(body_rect.size.x - 4.0, 58.0)])
			draw_colored_polygon(fin_left, Color(trim_color.r, trim_color.g, trim_color.b, 0.42))
			draw_colored_polygon(fin_right, Color(trim_color.r, trim_color.g, trim_color.b, 0.42))
		"sunset_noise":
			var scarf := PackedVector2Array([head_center + Vector2(-18.0, 14.0), head_center + Vector2(-74.0 - tempo_ratio * 20.0, 24.0 + cycle * 8.0), head_center + Vector2(-48.0, 36.0), head_center + Vector2(-14.0, 24.0)])
			draw_colored_polygon(scarf, Color("ff6b57", 0.48))
		"mono_bolt":
			draw_rect(Rect2(head_center.x - 28.0, head_center.y - 7.0, 56.0, 13.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.52))
			draw_line(head_center + Vector2(18.0, -24.0), head_center + Vector2(30.0, -48.0), helmet_color, 4.0)
		"royal_burst":
			var crown := PackedVector2Array([head_center + Vector2(-22.0, -26.0), head_center + Vector2(-12.0, -48.0), head_center + Vector2(0.0, -30.0), head_center + Vector2(12.0, -48.0), head_center + Vector2(22.0, -26.0)])
			draw_colored_polygon(crown, Color("ffc857", 0.68))
			var cape := PackedVector2Array([body_rect.position + Vector2(8.0, 24.0), body_rect.position + Vector2(-42.0, body_rect.size.y * 0.76 + cycle * 8.0), body_rect.position + Vector2(20.0, body_rect.size.y * 0.90)])
			draw_colored_polygon(cape, Color(body_color.r, body_color.g, body_color.b, 0.38))
		_:
			draw_line(body_rect.position + Vector2(12.0, 16.0), body_rect.position + Vector2(body_rect.size.x - 12.0, body_rect.size.y - 18.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.34), 5.0)
	if pose in ["run", "tempo"] and jump_offset >= -1.0:
		for contact in range(5):
			var contact_pos := Vector2(lerpf(foot_left.x, foot_right.x, float(contact) / 4.0), maxf(foot_left.y, foot_right.y) + 12.0 + float(contact % 2) * 4.0)
			draw_circle(contact_pos, 3.0 + float(contact % 3), Color(trim_color.r, trim_color.g, trim_color.b, 0.16 + tempo_ratio * 0.08))
			draw_line(contact_pos, contact_pos + Vector2(-28.0 - float(contact) * 5.0, 4.0), Color(body_color.r, body_color.g, body_color.b, 0.10 + tempo_ratio * 0.06), 2.0)


func _draw_runner_jointed_limb(start: Vector2, joint: Vector2, end: Vector2, limb_color: Color, joint_color: Color, width: float) -> void:
	draw_line(start, joint, Color("10141f", 0.82), width + 5.0)
	draw_line(joint, end, Color("10141f", 0.82), width + 5.0)
	draw_line(start, joint, limb_color, width)
	draw_line(joint, end, limb_color.darkened(0.08), width)
	draw_circle(joint, width * 0.72, Color("10141f", 0.82))
	draw_circle(joint, width * 0.46, joint_color)
	draw_circle(end, width * 0.58, limb_color.lightened(0.16))


func _draw_runner_contact_consequence_layer(palette: Dictionary, runner_pos: Vector2, player_height: float) -> void:
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var center := runner_pos + Vector2(44.0, player_height * 0.48)
	if near_miss_timer > 0.0:
		var near_t := clampf(near_miss_timer / 0.58, 0.0, 1.0)
		var recovery_color := lane if near_miss_kind == "arch" else trim
		var lean := -1.0 if near_miss_kind == "arch" else 1.0
		var balance_center := center + Vector2(lean * (18.0 + (1.0 - near_t) * 16.0), -8.0)
		draw_line(balance_center + Vector2(-18.0, -22.0), balance_center + Vector2(-68.0, -50.0 + lean * 6.0), Color(recovery_color.r, recovery_color.g, recovery_color.b, 0.34 * near_t), 5.0)
		draw_line(balance_center + Vector2(18.0, -18.0), balance_center + Vector2(66.0, -42.0 - lean * 6.0), Color(accent.r, accent.g, accent.b, 0.28 * near_t), 5.0)
		for foot in range(2):
			var foot_side := -1.0 if foot == 0 else 1.0
			var foot_pos := center + Vector2(foot_side * 25.0 + lean * 10.0, player_height * 0.42 + float(foot) * 7.0)
			draw_rect(Rect2(foot_pos.x - 16.0, foot_pos.y - 5.0, 32.0, 10.0), Color(recovery_color.r, recovery_color.g, recovery_color.b, 0.20 * near_t))
			draw_line(foot_pos, foot_pos + Vector2(-lean * (34.0 + float(foot) * 8.0), 14.0), Color(lane.r, lane.g, lane.b, 0.15 * near_t), 2.6)
		draw_arc(balance_center, 58.0 + (1.0 - near_t) * 24.0, -PI * 0.92, PI * 0.18, 26, Color(recovery_color.r, recovery_color.g, recovery_color.b, 0.22 * near_t), 3.2)
		for beat in range(mini(6, maxi(1, near_miss_chain))):
			var beat_angle := -PI * 0.82 + float(beat) * PI * 0.28
			var beat_pos := balance_center + Vector2(cos(beat_angle), sin(beat_angle)) * 72.0
			draw_circle(beat_pos, 4.0 + float(beat % 2), Color(trim.r, trim.g, trim.b, 0.30 * near_t))
	if route_pickup_timer > 0.0:
		var pickup_t := clampf(route_pickup_timer / 0.64, 0.0, 1.0)
		var pickup_target := route_pickup_pos.lerp(center + Vector2(34.0, -18.0), 1.0 - pickup_t)
		var hand_origin := center + Vector2(22.0, -12.0)
		var elbow := hand_origin.lerp(pickup_target, 0.48) + Vector2(0.0, -24.0)
		draw_line(hand_origin, elbow, Color(accent.r, accent.g, accent.b, 0.26 * pickup_t), 6.0)
		draw_line(elbow, pickup_target, Color(trim.r, trim.g, trim.b, 0.34 * pickup_t), 5.0)
		draw_circle(pickup_target, 8.0 + (1.0 - pickup_t) * 4.0, Color(trim.r, trim.g, trim.b, 0.42 * pickup_t))
		for reward in range(mini(5, maxi(2, route_pickup_count))):
			var reward_ratio := float(reward + 1) / 6.0
			var reward_pos := pickup_target.lerp(center + Vector2(0.0, -72.0), reward_ratio) + Vector2(sin(ambient_phase * 4.0 + reward) * 15.0, 0.0)
			PremiumCanvas.draw_premium_coin(self, reward_pos, 5.0 + reward_ratio * 3.0, Color(trim.r, trim.g, trim.b, 0.52 * pickup_t), Color(1.0, 1.0, 1.0, 0.30 * pickup_t), ambient_phase + reward)
		PremiumCanvas.draw_star_sparkle(self, center + Vector2(42.0, -64.0), 12.0, Color(accent.r, accent.g, accent.b, 0.30 * pickup_t), ambient_phase * 2.4, 4)
	if result_state == "fail" and cinematic_pulse_kind == "fail" and cinematic_pulse_timer > 0.0:
		var fail_t := clampf(cinematic_pulse_timer, 0.0, 1.0)
		var impact_center := center + Vector2(0.0, player_height * 0.44)
		for frame in range(4):
			var frame_ratio := float(frame) / 3.0
			var frame_center := impact_center + Vector2(-frame_ratio * 82.0, -sin(frame_ratio * PI) * 58.0)
			var frame_angle := -frame_ratio * PI * 0.82
			var frame_alpha := (0.22 - frame_ratio * 0.035) * fail_t
			var body_axis := Vector2(cos(frame_angle), sin(frame_angle))
			var body_side := body_axis.orthogonal()
			draw_line(frame_center - body_axis * 26.0, frame_center + body_axis * 26.0, Color("ff6b57", frame_alpha), 13.0)
			draw_circle(frame_center - body_axis * 37.0, 12.0, Color(lane.r, lane.g, lane.b, frame_alpha * 0.92))
			draw_line(frame_center, frame_center + body_side * 31.0, Color(trim.r, trim.g, trim.b, frame_alpha), 4.0)
			draw_line(frame_center, frame_center - body_side * 29.0, Color(trim.r, trim.g, trim.b, frame_alpha), 4.0)
		for crack in range(5):
			var crack_angle := PI * 0.08 + float(crack) * PI * 0.21
			var crack_start := impact_center + Vector2(cos(crack_angle), sin(crack_angle)) * 18.0
			var crack_end := impact_center + Vector2(cos(crack_angle), sin(crack_angle)) * (58.0 + float(crack % 2) * 18.0)
			draw_line(crack_start, crack_end, Color("ff6b57", 0.24 * fail_t), 3.0)
		draw_arc(impact_center, 46.0 + (1.0 - fail_t) * 42.0, PI * 0.04, PI * 0.96, 28, Color(trim.r, trim.g, trim.b, 0.22 * fail_t), 4.0)


func _draw_runner_reaction_forecast_layer(stage: Dictionary, palette: Dictionary, runner_pos: Vector2, player_height: float, progress_ratio: float) -> void:
	var cue := _runner_reaction_forecast_cue(stage)
	if cue.is_empty():
		return
	var entity_type := str(cue.get("type", "coin"))
	var target_lane := clampi(int(cue.get("lane", player_lane)), 0, lane_positions.size() - 1)
	var relative_distance := float(cue.get("relative_distance", 0.0))
	var family := str(cue.get("family", _entity_route_family(stage, cue)))
	var pressure := _route_pressure_level(stage)
	var action_color := _entity_family_color(family, palette)
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var danger := Color("ff6b57")
	var runner_center := runner_pos + Vector2(44.0, player_height * 0.52)
	var target_pos := Vector2(lane_positions[target_lane], PLAYER_BASE_Y - relative_distance * PLAYER_DRAW_SCALE - 42.0)
	if mode != "play":
		target_pos.y = clampf(target_pos.y, 590.0, 930.0)
	var anticipation := clampf(1.0 - relative_distance / 360.0, 0.0, 1.0)
	var phase := ambient_phase * (2.2 + float(pressure) * 0.08) + anticipation * TAU + progress_ratio
	var midpoint := runner_center.lerp(target_pos, 0.48) + Vector2(sin(phase) * 20.0, -54.0 - anticipation * 18.0)
	PremiumCanvas.draw_radial_glow(self, runner_center, 76.0 + anticipation * 34.0, Color(action_color.r, action_color.g, action_color.b, 0.070 + anticipation * 0.050), 5)
	draw_line(runner_center, midpoint, Color(action_color.r, action_color.g, action_color.b, 0.090 + anticipation * 0.055), 3.0)
	draw_line(midpoint, target_pos, Color(action_color.r, action_color.g, action_color.b, 0.110 + anticipation * 0.075), 3.8)
	var direction := (target_pos - midpoint).normalized()
	var side := Vector2(-direction.y, direction.x)
	var arrow_tip := target_pos - direction * (22.0 + anticipation * 10.0)
	draw_line(arrow_tip, arrow_tip - direction * 20.0 + side * 12.0, Color(action_color.r, action_color.g, action_color.b, 0.18 + anticipation * 0.10), 2.6)
	draw_line(arrow_tip, arrow_tip - direction * 20.0 - side * 12.0, Color(action_color.r, action_color.g, action_color.b, 0.18 + anticipation * 0.10), 2.6)
	var ghost_alpha := 0.10 + anticipation * 0.10
	match entity_type:
		"hurdle":
			var jump_apex := runner_center + Vector2(0.0, -96.0 - anticipation * 34.0)
			draw_arc(jump_apex, 54.0 + anticipation * 20.0, PI * 0.12, PI * 0.90, 28, Color(trim.r, trim.g, trim.b, 0.18 + anticipation * 0.10), 3.0)
			draw_rect(Rect2(runner_center.x - 28.0, runner_center.y - 98.0, 56.0, 78.0), Color(action_color.r, action_color.g, action_color.b, ghost_alpha))
			PremiumCanvas.draw_star_sparkle(self, jump_apex + Vector2(28.0, -8.0), 10.0, Color(trim.r, trim.g, trim.b, 0.26), phase, 4)
		"arch":
			var slide_rect := Rect2(runner_center.x - 58.0, runner_center.y + 22.0, 116.0, 28.0)
			draw_rect(slide_rect, Color(lane.r, lane.g, lane.b, ghost_alpha + 0.06))
			draw_line(slide_rect.position + Vector2(4.0, 7.0), slide_rect.end - Vector2(4.0, 7.0), Color(action_color.r, action_color.g, action_color.b, 0.22 + anticipation * 0.10), 3.0)
			for skid in range(4):
				draw_line(runner_center + Vector2(-82.0 - float(skid) * 16.0, 42.0 + float(skid % 2) * 6.0), runner_center + Vector2(-26.0, 34.0), Color(lane.r, lane.g, lane.b, 0.11 + anticipation * 0.05), 2.2)
		"blocker":
			for lane_index in range(lane_positions.size()):
				var lane_x: float = float(lane_positions[lane_index])
				var safe := lane_index != target_lane
				var lane_color := trim if safe else danger
				draw_rect(Rect2(lane_x - 34.0, runner_center.y + 56.0, 68.0, 9.0), Color(lane_color.r, lane_color.g, lane_color.b, 0.08 + (0.12 if safe else 0.06) * anticipation))
				if safe:
					draw_arc(Vector2(lane_x, runner_center.y + 20.0), 26.0, -PI * 0.12, PI * 1.12, 18, Color(lane_color.r, lane_color.g, lane_color.b, 0.12 + anticipation * 0.08), 2.0)
			draw_line(runner_center + Vector2(-46.0, -36.0), runner_center + Vector2(46.0, 36.0), Color(danger.r, danger.g, danger.b, 0.16 + anticipation * 0.12), 3.0)
			draw_line(runner_center + Vector2(-46.0, 36.0), runner_center + Vector2(46.0, -36.0), Color(danger.r, danger.g, danger.b, 0.12 + anticipation * 0.10), 2.4)
		_:
			for magnet in range(5):
				var ratio := float(magnet) / 4.0
				var coin_pos := runner_center.lerp(target_pos, ratio) + Vector2(sin(phase + magnet) * 13.0, -20.0 - ratio * 18.0)
				PremiumCanvas.draw_premium_coin(self, coin_pos, 5.5 + ratio * 3.0, Color(trim.r, trim.g, trim.b, 0.38 + anticipation * 0.12), Color(1.0, 1.0, 1.0, 0.22), phase + magnet)
	if production_atlas != null:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_wrap_index(int(stage.get("stage_id", current_stage_id)) * 17 + target_lane * 11 + int(relative_distance), 120),
			Rect2(runner_center.x - 24.0, runner_center.y - 126.0, 48.0, 48.0),
			Color(1.0, 1.0, 1.0, 0.16 + anticipation * 0.18)
		)


func _runner_reaction_forecast_cue(stage: Dictionary) -> Dictionary:
	var entities_to_scan := obstacles if mode == "play" else preview_entities
	var best: Dictionary = {}
	var best_distance := 999999.0
	for entity in entities_to_scan:
		var entity_dict: Dictionary = entity
		if bool(entity_dict.get("claimed", false)):
			continue
		var relative_distance: float = float(entity_dict.get("distance", 0.0)) - progress
		if mode != "play":
			relative_distance = float(entity_dict.get("distance", 0.0))
		if relative_distance < -12.0 or relative_distance > 380.0:
			continue
		if relative_distance < best_distance:
			best_distance = relative_distance
			best = entity_dict.duplicate(true)
			best["relative_distance"] = relative_distance
			best["family"] = str(entity_dict.get("route_family", _entity_route_family(stage, entity_dict)))
	return best


func _draw_runner_action_commitment_layer(stage: Dictionary, palette: Dictionary, runner_pos: Vector2, player_height: float) -> void:
	var cue := _runner_reaction_forecast_cue(stage)
	if cue.is_empty() or lane_positions.is_empty():
		return
	var entity_type := str(cue.get("type", "coin"))
	var target_lane: int = clampi(int(cue.get("lane", player_lane)), 0, lane_positions.size() - 1)
	var relative_distance := clampf(float(cue.get("relative_distance", 320.0)), 0.0, 320.0)
	var commit_ratio := clampf(1.0 - relative_distance / 300.0, 0.0, 1.0)
	var action := "collect"
	var safe_lane: int = player_lane
	if entity_type == "hurdle":
		action = "jump"
	elif entity_type == "arch":
		action = "slide"
	elif entity_type == "blocker":
		if player_lane == target_lane:
			safe_lane = target_lane - 1 if target_lane > 0 else mini(target_lane + 1, lane_positions.size() - 1)
			action = "dodge"
		else:
			action = "hold"
	elif player_lane != target_lane:
		safe_lane = target_lane
		action = "align"
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane_color: Color = palette.get("lane", Color("57e3ff"))
	var action_color := trim
	match action:
		"jump":
			action_color = Color("b8ff65")
		"slide":
			action_color = lane_color
		"dodge", "align":
			action_color = accent
		"hold":
			action_color = Color("f5f7fc")
	var center := runner_pos + Vector2(44.0, player_height * 0.52)
	var phase := ambient_phase * 5.0 + commit_ratio * TAU
	var ring_radius := 56.0 + commit_ratio * 24.0
	PremiumCanvas.draw_radial_glow(self, center, 82.0 + commit_ratio * 34.0, Color(action_color.r, action_color.g, action_color.b, 0.045 + commit_ratio * 0.055), 5)
	draw_arc(center, ring_radius, -PI * 0.78, PI * 0.28, 30, Color(action_color.r, action_color.g, action_color.b, 0.16 + commit_ratio * 0.16), 3.0 + commit_ratio * 1.8)
	draw_arc(center, ring_radius + 12.0, PI * 0.34, PI * 1.18, 24, Color(lane_color.r, lane_color.g, lane_color.b, 0.08 + commit_ratio * 0.10), 2.0)
	for pip in range(5):
		var pip_ratio := float(pip + 1) / 5.0
		var pip_angle := -PI * 0.78 + pip_ratio * PI * 1.06
		var pip_pos := center + Vector2(cos(pip_angle), sin(pip_angle)) * (ring_radius + 1.0)
		var pip_active := commit_ratio >= pip_ratio - 0.12
		var pip_radius := 5.0 + (2.0 if pip_active else 0.0)
		draw_circle(pip_pos, pip_radius, Color(action_color.r, action_color.g, action_color.b, 0.30 if pip_active else 0.10))
	var ghost_center := center
	match action:
		"jump":
			ghost_center += Vector2(0.0, -86.0 - commit_ratio * 28.0)
		"slide":
			ghost_center += Vector2(58.0 + commit_ratio * 32.0, 44.0)
		"dodge", "align":
			var safe_x: float = float(lane_positions[safe_lane])
			ghost_center = Vector2(lerpf(center.x, safe_x, 0.48 + commit_ratio * 0.28), center.y + 8.0)
		"hold":
			ghost_center += Vector2(0.0, 16.0)
		_:
			ghost_center += Vector2(34.0 + commit_ratio * 24.0, -22.0)
	var ghost_alpha := 0.07 + commit_ratio * 0.10
	var ghost_size := Vector2(52.0, 78.0)
	if action == "slide":
		ghost_size = Vector2(104.0, 34.0)
	draw_rect(Rect2(ghost_center - ghost_size * 0.5, ghost_size), Color(action_color.r, action_color.g, action_color.b, ghost_alpha))
	draw_rect(Rect2(ghost_center - ghost_size * 0.5, ghost_size), Color(action_color.r, action_color.g, action_color.b, ghost_alpha * 1.8), false, 2.0)
	var ghost_head := ghost_center + Vector2(0.0 if action != "slide" else 42.0, -ghost_size.y * 0.62)
	draw_circle(ghost_head, 15.0, Color(lane_color.r, lane_color.g, lane_color.b, ghost_alpha * 1.4))
	if action == "jump":
		draw_line(ghost_center + Vector2(-18.0, -8.0), ghost_center + Vector2(-44.0, 28.0), Color(action_color.r, action_color.g, action_color.b, ghost_alpha * 2.0), 3.0)
		draw_line(ghost_center + Vector2(18.0, -8.0), ghost_center + Vector2(46.0, 18.0), Color(action_color.r, action_color.g, action_color.b, ghost_alpha * 2.0), 3.0)
		PremiumCanvas.draw_star_sparkle(self, ghost_center + Vector2(38.0, -44.0), 9.0, Color(trim.r, trim.g, trim.b, 0.18 + commit_ratio * 0.12), phase, 4)
	elif action == "slide":
		for skid in range(3):
			var skid_y := ghost_center.y + 24.0 + float(skid) * 8.0
			draw_line(Vector2(ghost_center.x - 98.0 - float(skid) * 18.0, skid_y), Vector2(ghost_center.x - 36.0, skid_y - 4.0), Color(lane_color.r, lane_color.g, lane_color.b, 0.08 + commit_ratio * 0.08), 2.2)
	elif action in ["dodge", "align"]:
		var direction := signf(ghost_center.x - center.x)
		for step in range(3):
			var footprint := center.lerp(ghost_center, float(step + 1) / 3.0) + Vector2(0.0, 42.0 + float(step % 2) * 8.0)
			draw_rect(Rect2(footprint.x - 11.0, footprint.y - 4.0, 22.0, 8.0), Color(action_color.r, action_color.g, action_color.b, 0.10 + commit_ratio * 0.10))
		draw_line(center + Vector2(direction * 18.0, 0.0), ghost_center - Vector2(direction * 20.0, 0.0), Color(action_color.r, action_color.g, action_color.b, 0.16 + commit_ratio * 0.12), 4.0)
	else:
		for magnet in range(4):
			var ratio := float(magnet + 1) / 5.0
			var magnet_pos := center.lerp(ghost_center, ratio) + Vector2(0.0, sin(phase + magnet) * 10.0)
			PremiumCanvas.draw_premium_coin(self, magnet_pos, 5.0 + ratio * 3.0, Color(trim.r, trim.g, trim.b, 0.32), Color(1.0, 1.0, 1.0, 0.16), phase + magnet)
	var meter_origin := center + Vector2(-72.0, player_height * 0.78 + 42.0)
	draw_rect(Rect2(meter_origin, Vector2(144.0, 8.0)), Color("10141f", 0.22))
	draw_rect(Rect2(meter_origin, Vector2(144.0 * commit_ratio, 8.0)), Color(action_color.r, action_color.g, action_color.b, 0.24 + commit_ratio * 0.18))
	for gate in range(3):
		var gate_x := meter_origin.x + 48.0 * float(gate + 1)
		draw_line(Vector2(gate_x, meter_origin.y - 4.0), Vector2(gate_x, meter_origin.y + 12.0), Color(trim.r, trim.g, trim.b, 0.18), 1.8)
	if production_atlas != null:
		var action_cell := _wrap_index(int(stage.get("stage_id", current_stage_id)) * 13 + target_lane * 17 + int(commit_ratio * 20.0), 120)
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, action_cell, Rect2(center.x - 22.0, center.y - ring_radius - 54.0, 44.0, 44.0), Color(1.0, 1.0, 1.0, 0.14 + commit_ratio * 0.18))


func _runner_animation_cell() -> int:
	var pose_key := _runner_pose_key()
	var frames: Array = RUNNER_POSE_FRAME_SETS.get(pose_key, RUNNER_POSE_FRAME_SETS.get("run", [0]))
	var speed := 4.0
	match pose_key:
		"run":
			speed = 10.0 + clampf(float(route_tempo_points) / 18.0, 0.0, 4.0)
		"tempo":
			speed = 13.0
		"jump":
			speed = 3.0 + absf(jump_offset) * 0.022
		"slide":
			speed = 8.0
	var frame_index := int(fposmod(ambient_phase * speed + float(near_miss_chain) * 0.33, float(maxi(1, frames.size()))))
	return int(frames[frame_index])


func _runner_pose_key() -> String:
	if _is_sliding():
		return "slide"
	if absf(jump_offset) > 12.0:
		return "jump"
	if mode == "play" and (route_tempo_points >= 28 or near_miss_chain >= 2):
		return "tempo"
	if mode == "play":
		return "run"
	return "idle"


func _runner_pose_profile(animation_cell: int) -> Dictionary:
	var pose_key := _runner_pose_key()
	var frames: Array = RUNNER_POSE_FRAME_SETS.get(pose_key, RUNNER_POSE_FRAME_SETS.get("run", [0]))
	var tempo_ratio := clampf(float(route_tempo_points) / 90.0, 0.0, 1.0)
	return {
		"pose": pose_key,
		"cell": animation_cell,
		"frames": frames,
		"tempo_ratio": tempo_ratio,
		"trail_count": 4 + int(round(tempo_ratio * 3.0)) + mini(2, int(floor(float(near_miss_chain) / 3.0))),
		"tilt": _runner_pose_tilt(pose_key, tempo_ratio),
	}


func _runner_pose_tilt(pose_key: String, tempo_ratio: float) -> float:
	match pose_key:
		"jump":
			return -0.08 - tempo_ratio * 0.03
		"slide":
			return 0.06
		"tempo":
			return sin(ambient_phase * 8.0) * 0.035
		_:
			return sin(ambient_phase * 4.0) * 0.018


func _runner_frame_from_profile(pose_profile: Dictionary, offset: int) -> int:
	var frames: Array = pose_profile.get("frames", RUNNER_POSE_FRAME_SETS.get("run", [0]))
	if frames.is_empty():
		return int(pose_profile.get("cell", 0))
	var current_cell := int(pose_profile.get("cell", frames[0]))
	var current_index := 0
	for index in range(frames.size()):
		if int(frames[index]) == current_cell:
			current_index = index
			break
	return int(frames[_wrap_index(current_index + offset, frames.size())])


func _draw_runner_frame_stack(player_pos: Vector2, player_height: float, pose_profile: Dictionary, body_color: Color, trim_color: Color, helmet_color: Color) -> void:
	var pose_key := str(pose_profile.get("pose", "run"))
	var tempo_ratio := float(pose_profile.get("tempo_ratio", 0.0))
	var tilt := float(pose_profile.get("tilt", 0.0))
	var main_rect := Rect2(player_pos.x - 28.0, player_pos.y - 92.0, 146.0, 184.0)
	if pose_key == "slide":
		main_rect = Rect2(player_pos.x - 44.0, player_pos.y - 72.0, 174.0, 138.0)
	elif pose_key == "jump":
		main_rect = Rect2(player_pos.x - 30.0, player_pos.y - 112.0, 150.0, 194.0)
	for layer in range(3):
		var cell := _runner_frame_from_profile(pose_profile, -layer)
		var layer_offset := Vector2(-18.0 - float(layer) * 14.0 - tempo_ratio * 18.0, 12.0 + float(layer) * 7.0)
		var layer_rect := main_rect
		layer_rect.position += layer_offset
		var layer_alpha := 0.08 + tempo_ratio * 0.06 - float(layer) * 0.018
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			cell,
			layer_rect,
			Color(trim_color.r, trim_color.g, trim_color.b, layer_alpha)
		)
	PremiumCanvas.draw_radial_glow(self, main_rect.get_center() + Vector2(0.0, 12.0), 76.0 + tempo_ratio * 34.0, Color(body_color.r, body_color.g, body_color.b, 0.10 + tempo_ratio * 0.06), 5)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		int(pose_profile.get("cell", 0)),
		main_rect,
		Color(1.0, 1.0, 1.0, 0.26 + tempo_ratio * 0.10)
	)
	var visor_y := main_rect.position.y + (40.0 if pose_key != "slide" else 28.0)
	draw_line(Vector2(main_rect.position.x + 42.0, visor_y), Vector2(main_rect.end.x - 36.0, visor_y + tilt * 80.0), Color(helmet_color.r, helmet_color.g, helmet_color.b, 0.24 + tempo_ratio * 0.10), 4.0)
	for marker in range(3):
		var marker_rect := Rect2(main_rect.position.x + 18.0 + float(marker) * 34.0, main_rect.end.y - 20.0, 22.0, 5.0)
		draw_rect(marker_rect, Color(trim_color.r, trim_color.g, trim_color.b, 0.16 + tempo_ratio * 0.08))


func _draw_runner_animation_trail(player_pos: Vector2, pose_profile: Dictionary, trim_color: Color) -> void:
	if mode != "play":
		return
	var trail_count := clampi(int(pose_profile.get("trail_count", 4)), 3, 8)
	var tempo_ratio := float(pose_profile.get("tempo_ratio", 0.0))
	for frame in range(trail_count):
		var alpha := maxf(0.035, 0.18 - float(frame) * 0.026)
		var offset := Vector2(-30.0 - float(frame) * (24.0 + tempo_ratio * 8.0), 74.0 + sin(ambient_phase * 5.0 + frame) * 3.0)
		var rect := Rect2(player_pos + offset, Vector2(42.0 + tempo_ratio * 8.0, 54.0 + tempo_ratio * 6.0))
		draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, alpha * 0.55))
		draw_rect(rect, Color(trim_color.r, trim_color.g, trim_color.b, alpha * 0.20))
		draw_rect(rect, Color(trim_color.r, trim_color.g, trim_color.b, alpha * 0.62), false, 1.6)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_runner_frame_from_profile(pose_profile, -frame),
			rect.grow(-5.0),
			Color(1.0, 1.0, 1.0, alpha * 1.9)
		)


func _draw_runner_tempo_badges(player_pos: Vector2, pose_profile: Dictionary, trim_color: Color) -> void:
	if mode != "play":
		return
	var tempo_ratio := float(pose_profile.get("tempo_ratio", 0.0))
	if tempo_ratio <= 0.0 and near_miss_chain <= 0:
		return
	var pip_count := mini(6, maxi(1, int(ceil(tempo_ratio * 6.0)) + mini(2, near_miss_chain)))
	for pip in range(pip_count):
		var pip_pos := player_pos + Vector2(-24.0 + float(pip) * 15.0, 134.0 + sin(ambient_phase * 3.2 + pip) * 3.0)
		draw_circle(pip_pos, 4.0 + float(pip % 2), Color(trim_color.r, trim_color.g, trim_color.b, 0.20 + tempo_ratio * 0.14))
	var badge_cell := _runner_frame_from_profile(pose_profile, 1)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		badge_cell,
		Rect2(player_pos.x + 78.0, player_pos.y - 104.0, 42.0, 42.0),
		Color(1.0, 1.0, 1.0, 0.22 + tempo_ratio * 0.12)
	)


func _active_skin_palette() -> Dictionary:
	var active_skin := _active_runner_skin_id()
	return SKIN_PALETTES.get(active_skin, SKIN_PALETTES.get("starter_runner", {}))


func _active_runner_skin_id() -> String:
	return _latest_unlock_id("unlocked_skins", "starter_runner")


func _process(delta: float) -> void:
	_tick_feedback(delta)
	ambient_phase += delta
	if _tick_store_capture_frame():
		return
	if mode != "play":
		queue_redraw()
		return

	stage_time += delta
	progress += delta * _stage_speed(active_stage)
	_tick_physical_audio(delta)
	_update_player_input(delta)
	_update_player_motion(delta)
	_process_entities()
	if progress >= _objective_distance(active_stage):
		_win_stage()
		return
	_update_play_labels()
	queue_redraw()


func _tick_feedback(delta: float) -> void:
	var needs_redraw := false
	if haptic_cooldown > 0.0:
		haptic_cooldown = maxf(haptic_cooldown - delta, 0.0)
	if flash_alpha > 0.0:
		flash_alpha = maxf(flash_alpha - delta * 1.75, 0.0)
		needs_redraw = true
	if cinematic_pulse_timer > 0.0:
		cinematic_pulse_timer = maxf(cinematic_pulse_timer - delta * 0.92, 0.0)
		needs_redraw = true
	if cinematic_shake > 0.0:
		cinematic_shake = maxf(cinematic_shake - delta * 18.0, 0.0)
		needs_redraw = true
	if route_pickup_timer > 0.0:
		route_pickup_timer = maxf(route_pickup_timer - delta * 1.9, 0.0)
		needs_redraw = true
	if near_miss_timer > 0.0:
		near_miss_timer = maxf(near_miss_timer - delta * 2.0, 0.0)
		needs_redraw = true
	if route_tempo_timer > 0.0:
		route_tempo_timer = maxf(route_tempo_timer - delta * 2.4, 0.0)
		needs_redraw = true
	if surface_audio_timer > 0.0:
		surface_audio_timer = maxf(surface_audio_timer - delta, 0.0)
	if weather_audio_timer > 0.0:
		weather_audio_timer = maxf(weather_audio_timer - delta, 0.0)

	if result_panel.visible:
		if result_pulse > 0.0:
			result_pulse = maxf(result_pulse - delta * 2.2, 0.0)
		var scale_value: float = 1.0 + result_pulse * 0.04
		result_panel.scale = Vector2(scale_value, scale_value)
		needs_redraw = true
	else:
		result_panel.scale = Vector2.ONE

	if needs_redraw:
		queue_redraw()


func _tick_physical_audio(_delta: float) -> void:
	if mode != "play" or active_stage.is_empty() or stage_time < 0.32:
		return
	if jump_offset == 0.0 and surface_audio_timer <= 0.0:
		_play_sfx("dash_surface_splash")
		surface_audio_timer = 0.78 if not _is_sliding() else 0.52
	var theme_id := str(active_stage.get("theme_id", "trashwave_boardwalk"))
	var windy_theme := theme_id in ["sticker_storm", "heat_leak", "glitch_metro", "royal_circuit"]
	if weather_audio_timer <= 0.0 and (windy_theme or _route_pressure_level(active_stage) >= 4):
		_play_sfx("dash_weather_whoosh")
		weather_audio_timer = 2.15 + float(current_stage_id % 3) * 0.22


func _draw() -> void:
	var stage_ref := active_stage if mode == "play" else preview_stage
	var objective := _objective_distance(stage_ref)
	var progress_ratio := 0.0
	if objective > 0.0:
		progress_ratio = clampf(progress / objective, 0.0, 1.0)

	var palette := _world_palette(stage_ref)
	draw_set_transform(_cinematic_shake_offset(), 0.0, Vector2.ONE)
	_draw_backdrop(stage_ref, palette, progress_ratio)
	_draw_stage_setpiece(stage_ref, palette, progress_ratio)
	_draw_world_landmark_runway(stage_ref, palette, progress_ratio)
	_draw_world_event_skyline_layer(stage_ref, palette, progress_ratio)
	_draw_theme_weather_layer(stage_ref, palette, progress_ratio)
	_draw_track_reflection_and_splash_layer(stage_ref, palette, progress_ratio)
	_draw_route_population_layer(stage_ref, palette, progress_ratio)
	_draw_route_objective_beacon_layer(stage_ref, palette, progress_ratio)
	_draw_route_crowd_side_props(stage_ref, palette, progress_ratio)
	_draw_finish_celebration_trail(stage_ref, palette, progress_ratio)
	_draw_finish_card_gallery(palette)
	_draw_coach_milestone_ribbon(palette)
	_draw_coach_note_cards(palette)
	_draw_story_arc_card(stage_ref, palette)
	_draw_mastery_contract_card(stage_ref, palette)
	_draw_progression_map_strip(stage_ref, palette)
	_draw_store_showcase_marker(stage_ref, palette)
	_draw_route_tempo_meter(stage_ref, palette, progress_ratio)
	_draw_route_beat_pulse_layer(stage_ref, palette, progress_ratio)
	_draw_rival_lane_showdown_layer(stage_ref, palette, progress_ratio)
	_draw_route_sticker_layer(palette, progress_ratio)
	_draw_cinematic_pulse(stage_ref, palette)
	_draw_mutator_screen_effects(palette)
	_draw_lane_pressure_overlays(stage_ref, palette)
	_draw_foreground_speed_props(stage_ref, palette, progress_ratio)

	if _has_mutator("single_lane_only"):
		draw_rect(
			Rect2(lane_positions[LANE_LOCK_INDEX] - 88.0, 640.0, 176.0, 1180.0),
			Color(palette.get("accent", Color("b8ff65")).r, palette.get("accent", Color("b8ff65")).g, palette.get("accent", Color("b8ff65")).b, 0.13)
		)

	var entities_to_draw := obstacles if mode == "play" else preview_entities
	for entity in entities_to_draw:
		if bool(entity.get("claimed", false)):
			continue
		var relative_distance: float = float(entity.get("distance", 0.0)) - progress
		if mode != "play":
			relative_distance = float(entity.get("distance", 0.0))
		if relative_distance < -24.0 or relative_distance > 300.0:
			continue
		var y: float = PLAYER_BASE_Y - relative_distance * PLAYER_DRAW_SCALE
		var x: float = lane_positions[int(entity.get("lane", 1))] - 48.0
		_draw_entity_runtime_aura(Vector2(x, y), entity, palette)
		_draw_entity(Vector2(x, y), entity, palette)

	var player_height: float = 74.0 if _is_sliding() else 110.0
	var player_top: float = PLAYER_BASE_Y - player_height + jump_offset
	var player_pos := Vector2(lane_positions[player_lane] - 44.0, player_top)
	_draw_route_pickup_feedback(palette)
	_draw_route_near_miss_feedback(palette)
	_draw_runner_hero_fever_layer(stage_ref, palette, player_pos, player_height, progress_ratio)
	_draw_runner_reaction_forecast_layer(stage_ref, palette, player_pos, player_height, progress_ratio)
	_draw_runner_action_commitment_layer(stage_ref, palette, player_pos, player_height)
	_draw_player(player_pos, player_height)
	_draw_runner_contact_consequence_layer(palette, player_pos, player_height)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if flash_alpha > 0.0:
		var overlay_color := flash_color
		overlay_color.a = flash_alpha
		draw_rect(Rect2(Vector2.ZERO, Vector2(1080, 1920)), overlay_color)


func _draw_cinematic_pulse(stage: Dictionary, palette: Dictionary) -> void:
	if cinematic_pulse_timer <= 0.0:
		return
	var t := clampf(cinematic_pulse_timer, 0.0, 1.0)
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var pulse_color := cinematic_pulse_color
	if cinematic_pulse_kind == "coin":
		pulse_color = trim
	elif cinematic_pulse_kind == "fail":
		pulse_color = Color("ff6b57")
	elif cinematic_pulse_kind == "reward":
		pulse_color = Color("ffc857")
	var center := Vector2(lane_positions[player_lane], PLAYER_BASE_Y - 166.0)
	if mode != "play":
		center = Vector2(540.0, 1110.0)
	PremiumCanvas.draw_radial_glow(self, center, 170.0 + (1.0 - t) * 96.0, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.16 * t), 8)
	PremiumCanvas.draw_comic_burst(self, center, 54.0 + (1.0 - t) * 26.0, 164.0 + (1.0 - t) * 90.0, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.20 * t), 18, ambient_phase * 1.6)
	var direction := Vector2.DOWN if cinematic_pulse_kind == "fail" else Vector2.UP
	PremiumCanvas.draw_action_trails(self, center, direction, Color(lane.r, lane.g, lane.b, 0.22 * t), ambient_phase * 1.3, 7, 148.0)
	for ray in range(8):
		var angle := -PI * 0.78 + float(ray) * PI / 7.0
		var base := center + Vector2(cos(angle), sin(angle)) * (64.0 + (1.0 - t) * 16.0)
		var tip := center + Vector2(cos(angle), sin(angle)) * (178.0 + (1.0 - t) * 72.0)
		var ray_color := accent if ray % 2 == 0 else trim
		draw_line(base, tip, Color(ray_color.r, ray_color.g, ray_color.b, 0.18 * t), 5.0)
	var stage_seed: int = int(stage.get("stage_id", current_stage_id)) * 9 + int(stage.get("world_id", 1)) * 17
	for sticker in range(5):
		var offset := Vector2(float(sticker - 2) * 62.0, sin(ambient_phase * 3.0 + sticker) * 16.0 - 54.0 * (1.0 - t))
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(stage_seed + sticker * 23) % 120,
			Rect2(center + offset - Vector2(24.0, 24.0), Vector2(48.0, 48.0)),
			Color(1.0, 1.0, 1.0, 0.30 * t)
		)


func _draw_route_pickup_feedback(palette: Dictionary) -> void:
	if route_pickup_timer <= 0.0:
		return
	var t := clampf(route_pickup_timer / 0.64, 0.0, 1.0)
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var center := route_pickup_pos
	PremiumCanvas.draw_radial_glow(self, center, 86.0 + (1.0 - t) * 44.0, Color(trim.r, trim.g, trim.b, 0.18 * t), 6)
	PremiumCanvas.draw_comic_burst(self, center, 22.0 + (1.0 - t) * 18.0, 72.0 + (1.0 - t) * 38.0, Color(trim.r, trim.g, trim.b, 0.18 * t), 14, ambient_phase * 1.8)
	for ray in range(6):
		var angle := -PI * 0.78 + float(ray) * PI * 0.31 + ambient_phase * 0.04
		var start := center + Vector2(cos(angle), sin(angle)) * (28.0 + (1.0 - t) * 12.0)
		var end := center + Vector2(cos(angle), sin(angle)) * (72.0 + (1.0 - t) * 48.0)
		draw_line(start, end, Color(lane.r, lane.g, lane.b, 0.20 * t), 4.0 * t)
	var pip_count := mini(5, maxi(1, route_pickup_count))
	for pip in range(pip_count):
		var offset := Vector2(-42.0 + float(pip) * 21.0, -56.0 - sin(ambient_phase * 3.0 + pip) * 4.0)
		var fill := trim if pip % 2 == 0 else accent
		PremiumCanvas.draw_premium_coin(self, center + offset, 8.0 + t * 4.0, Color(fill.r, fill.g, fill.b, 0.78 * t), Color(1.0, 1.0, 1.0, 0.52 * t), ambient_phase + pip)


func _draw_route_near_miss_feedback(palette: Dictionary) -> void:
	if near_miss_timer <= 0.0:
		return
	var t := clampf(near_miss_timer / 0.58, 0.0, 1.0)
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var center := near_miss_pos
	var read_color: Color = lane if near_miss_kind == "arch" else trim
	PremiumCanvas.draw_radial_glow(self, center, 120.0 + (1.0 - t) * 74.0, Color(read_color.r, read_color.g, read_color.b, 0.15 * t), 6)
	PremiumCanvas.draw_comic_burst(self, center, 28.0, 102.0 + (1.0 - t) * 48.0, Color(read_color.r, read_color.g, read_color.b, 0.18 * t), 14, ambient_phase * 1.4)
	for streak in range(6):
		var y := center.y - 50.0 + float(streak) * 18.0
		var start := Vector2(center.x - 142.0 - (1.0 - t) * 64.0, y)
		var end := Vector2(center.x - 42.0 + float(streak % 2) * 14.0, y - 12.0)
		draw_line(start, end, Color(accent.r, accent.g, accent.b, 0.18 * t), 4.0)
	var pip_count: int = mini(5, maxi(1, near_miss_chain))
	for pip in range(pip_count):
		var angle := -PI * 0.72 + float(pip) * PI / maxf(float(pip_count - 1), 1.0)
		var pip_pos := center + Vector2(cos(angle), sin(angle)) * (54.0 + (1.0 - t) * 22.0)
		draw_circle(pip_pos, 6.0 + float(pip % 2) * 2.0, Color(trim.r, trim.g, trim.b, 0.34 * t))
	if production_atlas != null:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			84 + near_miss_chain % 24,
			Rect2(center.x - 38.0, center.y - 86.0, 76.0, 76.0),
			Color(1.0, 1.0, 1.0, 0.28 * t)
		)


func _draw_stage_setpiece(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var setpiece_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var visual_hash: int = abs(str(stage.get("visual_hook", "")).hash())
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var icon_seed: int = int(stage.get("setpiece_icon_seed", setpiece_hash))
	var palette_slot: int = int(stage.get("setpiece_palette_slot", 1))
	var pattern: String = str(stage.get("setpiece_pattern_id", "arrow_stack"))
	var signal_colors: Array[Color] = [accent, trim, Color("b8ff65"), Color("ff6b57"), Color("ffc857"), Color("57e3ff")]
	var signal_color: Color = signal_colors[(palette_slot - 1) % signal_colors.size()]
	var base_y := 392.0 + float(setpiece_hash % 5) * 18.0
	for index in range(3):
		var x := 104.0 + float(index) * 318.0 + fposmod(float(visual_hash % 97) - progress_ratio * 240.0, 96.0)
		var rect := Rect2(x, base_y + sin(ambient_phase + index) * 5.0, 230.0, 82.0)
		PremiumCanvas.draw_holo_billboard(self, rect, Color(0.05, 0.07, 0.12, 0.72), signal_color if index % 2 == 0 else accent, trim, ambient_phase + index, 4)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(icon_seed + index * 19) % 120,
			Rect2(rect.position.x + 18.0, rect.position.y + 12.0, 58.0, 58.0),
			Color(1.0, 1.0, 1.0, 0.38)
		)
		draw_rect(Rect2(rect.position.x + 92.0, rect.position.y + 22.0, 94.0 + float(intensity) * 7.0, 8.0), Color(signal_color.r, signal_color.g, signal_color.b, 0.24))
		draw_rect(Rect2(rect.position.x + 92.0, rect.position.y + 44.0, 86.0 + float((icon_seed + index) % 5) * 12.0, 7.0), Color(trim.r, trim.g, trim.b, 0.18))
		if index == 1:
			PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(202.0, 18.0), 12.0, Color(1.0, 1.0, 1.0, 0.20), ambient_phase, 4)
	var rail_rect := Rect2(116.0, base_y + 94.0, 408.0, 28.0)
	draw_rect(rail_rect, Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(rail_rect, Color(signal_color.r, signal_color.g, signal_color.b, 0.12), false, 2.0)
	for pip in range(6):
		var filled := pip < intensity
		var pip_rect := Rect2(rail_rect.position.x + 16.0 + float(pip) * 58.0, rail_rect.position.y + 8.0, 36.0, 10.0)
		draw_rect(pip_rect, Color(signal_color.r, signal_color.g, signal_color.b, 0.34 if filled else 0.10))
		if pattern == "coin_lane" and filled:
			draw_circle(pip_rect.get_center(), 7.0, Color(trim.r, trim.g, trim.b, 0.24))
		elif pattern == "jump_beacon" and filled:
			draw_line(pip_rect.position + Vector2(0.0, 12.0), pip_rect.position + Vector2(18.0, -2.0), Color(trim.r, trim.g, trim.b, 0.30), 2.2)
			draw_line(pip_rect.position + Vector2(18.0, -2.0), pip_rect.position + Vector2(36.0, 12.0), Color(trim.r, trim.g, trim.b, 0.30), 2.2)
		elif pattern == "slide_tape" and filled:
			draw_line(pip_rect.position + Vector2(0.0, 5.0), pip_rect.position + Vector2(36.0, 5.0), Color(trim.r, trim.g, trim.b, 0.34), 3.0)


func _route_landmark_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "holo_arcade",
			"tier": 1,
			"gate_count": MIN_MEME_LANDMARK_GATES,
			"side_modules": 5,
			"atlas_seed": 0,
			"finish_bias": 0.25,
			"color_slot": 0,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var world_id := int(stage.get("world_id", 1))
	var chunk := str(stage.get("chunk_profile", "intro_lane"))
	var pattern := str(stage.get("setpiece_pattern_id", "arrow_stack"))
	var theme := str(stage.get("theme_id", "trashwave_boardwalk"))
	var seed: int = abs(("%s|%s|%s" % [theme, chunk, pattern]).hash()) + stage_id * 37 + world_id * 53
	var pressure := _route_pressure_level(stage)
	var tier := clampi(pressure + int(ceil(float(stage.get("setpiece_intensity", 2)) / 2.0)), 1, 6)
	var family := str(ROUTE_LANDMARK_FAMILIES[_wrap_index(seed + tier, ROUTE_LANDMARK_FAMILIES.size())])
	match chunk:
		"split_coin":
			family = "coin_carnival"
		"low_arch":
			family = "slide_terminal"
		"hurdle_hall":
			family = "jump_signal"
		"double_gate":
			family = "blockade_stack"
		"tight_dash":
			family = "holo_arcade"
	if pattern == "finish_gate" or world_id >= 5:
		family = "royal_finish"
	var gate_count := MIN_MEME_LANDMARK_GATES + clampi(tier, 1, 6)
	if _has_mutator_in(stage, "single_lane_only"):
		gate_count += 1
	if _has_mutator_in(stage, "low_gravity"):
		gate_count += 1
	var finish_bias := clampf(0.22 + float(world_id) * 0.035 + float(tier) * 0.045, 0.24, 0.68)
	return {
		"family": family,
		"tier": tier,
		"gate_count": gate_count,
		"side_modules": 5 + clampi(tier, 1, 5),
		"atlas_seed": seed,
		"finish_bias": finish_bias,
		"color_slot": _wrap_index(seed + world_id + tier, 6),
	}


func _world_event_skyline_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "sticker_storm_front",
			"world_id": 1,
			"skyline_count": 4,
			"weather_count": 6,
			"billboard_count": 2,
			"drone_count": 1,
			"node_count": MIN_MEME_WORLD_EVENT_NODES,
			"coin_focus": false,
			"mutator_focus": false,
			"finish_focus": false,
			"royal_focus": false,
			"speed_focus": false,
			"atlas_seed": 0,
			"intensity": 1,
			"pressure": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var world_id := int(stage.get("world_id", 1))
	var stage_position := _wrap_index(stage_id - 1, WORLD_STAGE_COUNT) + 1
	var chunk := str(stage.get("chunk_profile", "intro_lane"))
	var pattern := str(stage.get("setpiece_pattern_id", "arrow_stack"))
	var theme := str(stage.get("theme_id", "trashwave_boardwalk"))
	var mutator_count := _stage_mutator_count(stage)
	var pressure := _route_pressure_level(stage)
	var intensity := clampi(int(stage.get("setpiece_intensity", 2)), 1, 6)
	var finish_focus := stage_position >= WORLD_STAGE_COUNT - 3 or pattern == "finish_gate"
	var coin_focus := chunk in ["split_coin", "coin_snake"] or pattern == "coin_lane" or int(stage.get("target_tokens", 4)) >= 6
	var speed_focus := chunk in ["speed_lane", "tight_dash"] or pattern in ["near_miss_gate", "arrow_stack"] or pressure >= 4
	var mutator_focus := mutator_count > 0
	var royal_focus := world_id >= 6 or finish_focus
	var family := _world_event_skyline_family(stage_position, chunk, pattern, mutator_count, finish_focus, coin_focus, speed_focus, world_id)
	var skyline_count := clampi(4 + world_id + int(ceil(float(intensity) / 2.0)) + (1 if royal_focus else 0), 4, 14)
	var weather_count := clampi(6 + pressure + mutator_count * 2 + (3 if coin_focus else 0) + (3 if finish_focus else 0), 6, 22)
	var billboard_count := clampi(2 + intensity + (2 if mutator_focus else 0) + (1 if speed_focus else 0), 2, 9)
	var drone_count := clampi(1 + world_id % 3 + (2 if finish_focus else 0) + (2 if royal_focus else 0) + (1 if mutator_focus else 0), 1, 9)
	var seed: int = abs(("%s|%s|%s|world_event" % [theme, chunk, pattern]).hash()) + stage_id * 83 + world_id * 101
	return {
		"family": family,
		"world_id": world_id,
		"stage_position": stage_position,
		"skyline_count": skyline_count,
		"weather_count": weather_count,
		"billboard_count": billboard_count,
		"drone_count": drone_count,
		"node_count": skyline_count + weather_count + billboard_count + drone_count,
		"coin_focus": coin_focus,
		"mutator_focus": mutator_focus,
		"finish_focus": finish_focus,
		"royal_focus": royal_focus,
		"speed_focus": speed_focus,
		"atlas_seed": seed,
		"intensity": intensity,
		"pressure": pressure,
		"chunk": chunk,
		"pattern": pattern,
	}


func _world_event_skyline_family(stage_position: int, chunk: String, pattern: String, mutator_count: int, finish_focus: bool, coin_focus: bool, speed_focus: bool, world_id: int) -> String:
	var showcase_family_by_position := {
		2: "sticker_storm_front",
		5: "glitch_train_surge",
		8: "coin_meteor_shower",
		11: "mutator_billboard_takeover",
		14: "royal_drone_parade",
		17: "finish_firework_skyline",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if finish_focus:
		return "finish_firework_skyline"
	if mutator_count > 0:
		return "mutator_billboard_takeover"
	if coin_focus:
		return "coin_meteor_shower"
	if world_id >= 6:
		return "royal_drone_parade"
	if speed_focus:
		return "glitch_train_surge"
	if chunk in ["low_arch", "hurdle_hall"] or pattern in ["slide_tape", "jump_beacon"]:
		return "sticker_storm_front"
	return str(WORLD_EVENT_SKYLINE_FAMILIES[_wrap_index(abs(chunk.hash()) + abs(pattern.hash()) + world_id, WORLD_EVENT_SKYLINE_FAMILIES.size())])


func _world_event_skyline_color(family: String, palette: Dictionary) -> Color:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	match family:
		"glitch_train_surge":
			return lane.lerp(Color("f5f7fc"), 0.18)
		"coin_meteor_shower":
			return Color("ffc857").lerp(trim, 0.22)
		"mutator_billboard_takeover":
			return Color("ff6b57").lerp(Color("ff5fd2"), 0.24)
		"finish_firework_skyline":
			return trim.lerp(Color("f5f7fc"), 0.30)
		"royal_drone_parade":
			return Color("ff5fd2").lerp(trim, 0.20)
		_:
			return accent.lerp(lane, 0.20)


func _draw_world_event_skyline_layer(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var profile := _world_event_skyline_profile(stage)
	var family := str(profile.get("family", "sticker_storm_front"))
	var skyline_count := clampi(int(profile.get("skyline_count", 4)), 4, 14)
	var weather_count := clampi(int(profile.get("weather_count", 6)), 6, 22)
	var billboard_count := clampi(int(profile.get("billboard_count", 2)), 2, 9)
	var drone_count := clampi(int(profile.get("drone_count", 1)), 1, 9)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var pressure := clampi(int(profile.get("pressure", 1)), 1, 8)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _world_event_skyline_color(family, palette)
	var sky: Color = palette.get("sky", Color("10141f"))
	var haze: Color = palette.get("haze", Color("17202b"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var event_phase := ambient_phase * (0.42 + float(intensity) * 0.05) + progress_ratio * TAU
	PremiumCanvas.draw_radial_glow(self, Vector2(540.0, 438.0), 420.0 + float(pressure) * 18.0, Color(primary.r, primary.g, primary.b, 0.030 + float(intensity) * 0.006), 6)
	draw_rect(Rect2(0.0, 250.0, 1080.0, 390.0), Color(primary.r, primary.g, primary.b, 0.018 + progress_ratio * 0.010))
	for tower in range(skyline_count):
		var ratio := float(tower) / maxf(float(skyline_count - 1), 1.0)
		var x := 54.0 + ratio * 972.0 + sin(float(seed + tower) * 0.19) * 18.0
		var h := 80.0 + float((seed + tower * 31) % 145) + float(intensity) * 9.0
		var w := 38.0 + float((seed + tower * 17) % 54)
		var y := 650.0 - h + sin(event_phase + float(tower)) * 7.0
		var tower_color := sky.lerp(primary, 0.12 + float(tower % 4) * 0.035)
		draw_rect(Rect2(x, y + 8.0, w, h), Color(0.0, 0.0, 0.0, 0.12))
		draw_rect(Rect2(x, y, w, h), Color(tower_color.r, tower_color.g, tower_color.b, 0.42))
		draw_rect(Rect2(x, y, w, h), Color(primary.r, primary.g, primary.b, 0.12), false, 1.4)
		var window_count := clampi(2 + int(h / 54.0), 2, 6)
		for window in range(window_count):
			var wx := x + 8.0 + float((window + tower) % 3) * maxf(w * 0.22, 7.0)
			var wy := y + 16.0 + float(window) * maxf(h / float(window_count + 1), 14.0)
			draw_rect(Rect2(wx, wy, maxf(w * 0.22, 6.0), 4.0), Color(lane.r, lane.g, lane.b, 0.12 + float(window % 2) * 0.05))
		if production_atlas != null and tower % 3 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(seed + tower * 13, 120),
				Rect2(x + w * 0.18, y + 12.0, minf(42.0, w * 0.62), minf(42.0, w * 0.62)),
				Color(1.0, 1.0, 1.0, 0.13)
			)
	for weather in range(weather_count):
		var ratio := float(weather) / maxf(float(weather_count), 1.0)
		var drift := fposmod(ratio + progress_ratio * 0.22 + ambient_phase * (0.018 + float(intensity) * 0.002), 1.0)
		var x := 72.0 + drift * 936.0
		var y := 292.0 + float((seed + weather * 37) % 286) + sin(event_phase * 1.6 + float(weather)) * 18.0
		var size := 8.0 + float((seed + weather * 11) % 18)
		match family:
			"glitch_train_surge":
				var train_rect := Rect2(x - size * 1.5, y, size * 3.2, size * 0.78)
				draw_rect(train_rect, Color(primary.r, primary.g, primary.b, 0.11))
				draw_line(train_rect.position + Vector2(0.0, train_rect.size.y + 4.0), train_rect.end + Vector2(0.0, 4.0), Color(lane.r, lane.g, lane.b, 0.16), 2.0)
				draw_rect(Rect2(train_rect.position.x + size * 0.35, train_rect.position.y + 3.0, size * 0.52, size * 0.25), Color(1.0, 1.0, 1.0, 0.11))
			"coin_meteor_shower":
				draw_line(Vector2(x - size * 1.2, y - size * 1.4), Vector2(x + size * 0.8, y + size * 1.1), Color(trim.r, trim.g, trim.b, 0.15), 2.0)
				PremiumCanvas.draw_premium_coin(self, Vector2(x, y), size * 0.46, Color("ffc857", 0.30), Color(1.0, 1.0, 1.0, 0.18), ambient_phase + weather)
			"mutator_billboard_takeover":
				var glitch_rect := Rect2(x - size, y - size * 0.45, size * 2.2, size * 0.9)
				draw_rect(glitch_rect, Color(primary.r, primary.g, primary.b, 0.13))
				draw_line(glitch_rect.position, glitch_rect.end, Color(trim.r, trim.g, trim.b, 0.16), 1.4)
				draw_line(glitch_rect.position + Vector2(glitch_rect.size.x, 0.0), glitch_rect.position + Vector2(0.0, glitch_rect.size.y), Color(lane.r, lane.g, lane.b, 0.12), 1.4)
			"finish_firework_skyline":
				PremiumCanvas.draw_star_sparkle(self, Vector2(x, y), size * 0.60, Color(trim.r, trim.g, trim.b, 0.22), ambient_phase + weather, 6)
				draw_arc(Vector2(x, y), size * 1.12, -PI * 0.78, PI * 0.78, 18, Color(primary.r, primary.g, primary.b, 0.12), 1.6)
			"royal_drone_parade":
				draw_circle(Vector2(x, y), size * 0.30, Color(primary.r, primary.g, primary.b, 0.18))
				draw_line(Vector2(x - size, y), Vector2(x + size, y), Color(trim.r, trim.g, trim.b, 0.15), 1.6)
				draw_rect(Rect2(x - size * 0.62, y + size * 0.36, size * 1.24, size * 0.30), Color(accent.r, accent.g, accent.b, 0.10))
			_:
				var card := Rect2(x - size * 0.58, y - size * 0.42, size * 1.16, size * 0.84)
				draw_rect(card, Color(1.0, 1.0, 1.0, 0.12))
				draw_rect(card, Color(primary.r, primary.g, primary.b, 0.15), false, 1.2)
	for billboard in range(billboard_count):
		var ratio := float(billboard) / maxf(float(billboard_count - 1), 1.0)
		var x := 92.0 + ratio * 896.0
		var y := 486.0 + sin(event_phase + float(billboard) * 0.8) * 24.0
		var rect := Rect2(x - 46.0, y - 24.0, 92.0, 48.0)
		draw_rect(Rect2(rect.position + Vector2(5.0, 7.0), rect.size), Color(0.0, 0.0, 0.0, 0.12))
		PremiumCanvas.draw_holo_billboard(self, rect, Color(haze.r, haze.g, haze.b, 0.36), primary, trim, ambient_phase + billboard, 4)
		draw_line(rect.position + Vector2(12.0, 15.0), rect.position + Vector2(72.0, 15.0), Color(1.0, 1.0, 1.0, 0.10), 3.0)
		draw_line(rect.position + Vector2(12.0, 30.0), rect.position + Vector2(56.0, 30.0), Color(lane.r, lane.g, lane.b, 0.12), 2.4)
	for drone in range(drone_count):
		var ratio := float(drone) / maxf(float(drone_count), 1.0)
		var angle := ratio * TAU + event_phase * 0.55
		var center := Vector2(540.0 + cos(angle) * (315.0 + float(drone % 3) * 26.0), 420.0 + sin(angle) * (118.0 + float(drone % 2) * 20.0))
		var drone_size := 18.0 + float((seed + drone * 29) % 16)
		draw_circle(center, drone_size * 0.28, Color(primary.r, primary.g, primary.b, 0.16))
		draw_line(center + Vector2(-drone_size, 0.0), center + Vector2(drone_size, 0.0), Color(trim.r, trim.g, trim.b, 0.16), 2.0)
		draw_line(center + Vector2(0.0, -drone_size * 0.62), center + Vector2(0.0, drone_size * 0.62), Color(lane.r, lane.g, lane.b, 0.10), 1.6)
		if family == "royal_drone_parade" or bool(profile.get("finish_focus", false)):
			PremiumCanvas.draw_star_sparkle(self, center + Vector2(drone_size * 0.72, -drone_size * 0.50), 7.0, Color(trim.r, trim.g, trim.b, 0.18), ambient_phase + drone, 4)
	_draw_world_event_audio_signature(stage, profile, primary, trim, lane, event_phase, progress_ratio)


func _draw_world_event_audio_signature(stage: Dictionary, profile: Dictionary, primary: Color, trim: Color, lane: Color, event_phase: float, progress_ratio: float) -> void:
	var cue := str(stage.get("stage_start_stinger", ""))
	var pattern := str(stage.get("audio_pattern_id", ""))
	var is_world_event_cue := cue == "dash_world_event" or pattern == "event_skyline_riser"
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var pulse_count := 3 + intensity + (2 if is_world_event_cue else 0)
	var center := Vector2(540.0, 438.0)
	var alpha_boost := 0.050 if is_world_event_cue else 0.022
	for pulse in range(pulse_count):
		var ratio := float(pulse) / maxf(float(pulse_count), 1.0)
		var radius := 78.0 + ratio * 330.0 + sin(event_phase * 1.4 + float(pulse)) * 12.0 + progress_ratio * 42.0
		var color := trim if pulse % 2 == 0 else lane
		draw_arc(center, radius, -PI * 0.84 + ratio * 0.28, PI * 0.84 - ratio * 0.20, 36, Color(color.r, color.g, color.b, alpha_boost * (1.0 - ratio * 0.58)), 1.6 + float(pulse % 3) * 0.4)
	for tower in range(5 + intensity):
		var ratio := float(tower) / maxf(float(4 + intensity), 1.0)
		var x := lerpf(128.0, 952.0, ratio)
		var base_y := 628.0 + sin(event_phase + float(tower)) * 8.0
		var height := 18.0 + float((int(profile.get("atlas_seed", 0)) + tower * 13) % 42) + (28.0 if is_world_event_cue and tower % 3 == 0 else 0.0)
		var bar_color := primary if tower % 2 == 0 else trim
		var bar_rect := Rect2(x - 4.0, base_y - height, 8.0, height)
		draw_rect(bar_rect, Color(bar_color.r, bar_color.g, bar_color.b, 0.09 + alpha_boost))
		draw_rect(Rect2(x - 14.0, base_y + 4.0, 28.0, 4.0), Color(lane.r, lane.g, lane.b, 0.055 + alpha_boost * 0.45))


func _draw_route_objective_beacon_layer(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var haze: Color = palette.get("haze", Color("17202b"))
	var goal := maxi(_route_goal(stage), int(stage.get("target_tokens", 4)))
	var objective := maxf(_objective_distance(stage), 1.0)
	var pressure := _route_pressure_level(stage)
	var live_tokens := collected_tokens if mode == "play" else int(round(float(goal) * progress_ratio * 0.72))
	var goal_ratio := clampf(float(live_tokens) / float(maxi(goal, 1)), 0.0, 1.0)
	var stage_seed := int(stage.get("stage_id", current_stage_id)) * 37 + int(stage.get("world_id", 1)) * 71
	var center := Vector2(540.0, 666.0)
	var route_alpha := 0.070 + progress_ratio * 0.070 + goal_ratio * 0.060
	PremiumCanvas.draw_radial_glow(self, center + Vector2(0.0, 30.0), 310.0 + float(pressure) * 18.0, Color(lane.r, lane.g, lane.b, 0.052 + goal_ratio * 0.040), 5)
	for gate in range(clampi(5 + pressure, 5, 13)):
		var gate_ratio := fposmod(float(gate) / float(clampi(5 + pressure, 5, 13)) + progress_ratio * 0.22 + ambient_phase * 0.018, 1.0)
		var y := lerpf(926.0, 548.0, pow(gate_ratio, 1.22))
		var width := lerpf(760.0, 232.0, pow(gate_ratio, 0.82))
		var alpha := (0.030 + gate_ratio * 0.060) * (0.78 + goal_ratio * 0.42)
		var color := lane if gate % 2 == 0 else accent
		draw_line(Vector2(540.0 - width * 0.5, y), Vector2(540.0 + width * 0.5, y), Color(color.r, color.g, color.b, alpha), 2.0 + gate_ratio * 2.8)
		for side in [-1.0, 1.0]:
			var beacon_pos := Vector2(540.0 + side * width * 0.5, y - 10.0)
			draw_circle(beacon_pos, 6.0 + gate_ratio * 5.0, Color(trim.r, trim.g, trim.b, alpha * 1.65))
			draw_arc(beacon_pos, 20.0 + gate_ratio * 16.0, -PI * 0.62, PI * 0.62, 18, Color(color.r, color.g, color.b, alpha * 1.30), 1.4)
	var pip_count := clampi(goal, 4, 10)
	for pip in range(pip_count):
		var ratio := float(pip + 1) / float(pip_count + 1)
		var lane_index := _wrap_index(stage_seed + pip * 3, lane_positions.size())
		var pip_pos := Vector2(lane_positions[lane_index], lerpf(906.0, 572.0, ratio))
		var reached := goal_ratio >= ratio or progress_ratio >= ratio * 0.92
		var pip_color := trim if reached else lane
		var radius := 9.0 + float(pip % 3) * 2.0 + (4.0 if reached else 0.0)
		PremiumCanvas.draw_premium_coin(self, pip_pos, radius, Color(pip_color.r, pip_color.g, pip_color.b, 0.36 if reached else 0.16), Color(1.0, 1.0, 1.0, 0.26 if reached else 0.10), ambient_phase + pip)
		if reached:
			PremiumCanvas.draw_star_sparkle(self, pip_pos + Vector2(14.0, -12.0), 6.0, Color(trim.r, trim.g, trim.b, 0.20), ambient_phase + pip, 4)
	_draw_route_objective_momentum_ribbon(stage, palette, progress_ratio, goal_ratio, stage_seed, live_tokens, goal)
	_draw_route_objective_interaction_guides(stage, palette, progress_ratio, goal_ratio, stage_seed)
	var mutators: Array = stage.get("mutators", [])
	for mutator in range(clampi(mutators.size(), 0, 6)):
		var side := -1.0 if mutator % 2 == 0 else 1.0
		var y := 610.0 + float(mutator) * 48.0 + sin(ambient_phase + float(mutator)) * 5.0
		var base := Vector2(540.0 + side * (388.0 + float(mutator % 3) * 28.0), y)
		var spike_color := Color("ff6b57") if pressure >= 4 else accent
		draw_line(base + Vector2(0.0, -24.0), base + Vector2(side * 34.0, 24.0), Color(spike_color.r, spike_color.g, spike_color.b, 0.14 + route_alpha), 3.0)
		draw_line(base + Vector2(side * 34.0, -24.0), base, Color(trim.r, trim.g, trim.b, 0.12 + route_alpha * 0.45), 2.0)
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(stage_seed + mutator * 17, 120), Rect2(base.x - 19.0, base.y - 19.0, 38.0, 38.0), Color(1.0, 1.0, 1.0, 0.18 + progress_ratio * 0.12))
	var finish_y := lerpf(558.0, 520.0, clampf(progress / objective, 0.0, 1.0))
	for ring in range(4):
		var radius := 58.0 + float(ring) * 24.0 + sin(ambient_phase * 1.6 + float(ring)) * 5.0
		var ring_color := trim if ring % 2 == 0 else accent
		draw_arc(Vector2(540.0, finish_y), radius, -PI * 0.86, PI * 0.86, 32, Color(ring_color.r, ring_color.g, ring_color.b, 0.090 + goal_ratio * 0.060 - float(ring) * 0.014), 1.8)
	draw_rect(Rect2(418.0, finish_y + 78.0, 244.0 * clampf(progress_ratio, 0.0, 1.0), 8.0), Color(trim.r, trim.g, trim.b, 0.28 + goal_ratio * 0.18))
	draw_rect(Rect2(418.0, finish_y + 78.0, 244.0, 8.0), Color(haze.r, haze.g, haze.b, 0.42), false, 1.2)


func _draw_route_objective_momentum_ribbon(stage: Dictionary, palette: Dictionary, progress_ratio: float, goal_ratio: float, stage_seed: int, live_tokens: int, goal: int) -> void:
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var next_ratio := clampf(float(mini(live_tokens + 1, maxi(goal, 1))) / float(maxi(goal, 1)), 0.08, 1.0)
	var momentum := clampf(maxf(progress_ratio, goal_ratio), 0.0, 1.0)
	var momentum_phase := ambient_phase * 1.8 + momentum * TAU
	var lane_index := _wrap_index(stage_seed + live_tokens * 5 + int(stage.get("world_id", 1)) * 3, lane_positions.size())
	var target_pos := Vector2(lane_positions[lane_index], lerpf(884.0, 548.0, next_ratio))
	var runner_anchor := Vector2(540.0, 982.0)
	var ribbon_color := trim if goal_ratio >= 0.66 else lane
	var arrow_count := clampi(5 + int(round(momentum * 6.0)), 5, 12)
	for arrow in range(arrow_count):
		var ratio := float(arrow + 1) / float(arrow_count + 1)
		var center := runner_anchor.lerp(target_pos, ratio)
		center.x += sin(momentum_phase + float(arrow)) * (12.0 + momentum * 18.0)
		center.y += cos(momentum_phase * 0.7 + float(arrow) * 0.6) * 4.0
		var size := 11.0 + ratio * 10.0 + momentum * 5.0
		var alpha := 0.050 + ratio * 0.070 + momentum * 0.045
		draw_line(center + Vector2(-size, size * 0.54), center, Color(ribbon_color.r, ribbon_color.g, ribbon_color.b, alpha), 2.0 + ratio * 1.6)
		draw_line(center, center + Vector2(size, size * 0.54), Color(ribbon_color.r, ribbon_color.g, ribbon_color.b, alpha), 2.0 + ratio * 1.6)
		if production_atlas != null and arrow % 3 == 1:
			PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(stage_seed + arrow * 19, 120), Rect2(center.x - 12.0, center.y - 22.0, 24.0, 24.0), Color(1.0, 1.0, 1.0, 0.10 + momentum * 0.12))
	for milestone in range(4):
		var milestone_ratio := float(milestone + 1) * 0.25
		var reached := momentum >= milestone_ratio
		var marker_pos := Vector2(134.0 + float(milestone) * 270.0, 536.0 + sin(momentum_phase + milestone) * 6.0)
		var marker_color := trim if reached else accent
		draw_circle(marker_pos, 12.0 + (5.0 if reached else 0.0), Color(marker_color.r, marker_color.g, marker_color.b, 0.15 + (0.12 if reached else 0.0)))
		draw_arc(marker_pos, 24.0 + float(milestone) * 2.0, -PI * 0.2, PI * (0.2 + milestone_ratio * 1.5), 18, Color(marker_color.r, marker_color.g, marker_color.b, 0.10 + momentum * 0.08), 2.0)
		if reached:
			PremiumCanvas.draw_star_sparkle(self, marker_pos + Vector2(12.0, -10.0), 7.0, Color(trim.r, trim.g, trim.b, 0.22), ambient_phase + milestone, 5)
	draw_line(Vector2(206.0, 1016.0), Vector2(874.0, 1016.0), Color(lane.r, lane.g, lane.b, 0.060), 5.0)
	draw_line(Vector2(206.0, 1016.0), Vector2(206.0 + 668.0 * momentum, 1016.0), Color(trim.r, trim.g, trim.b, 0.16 + momentum * 0.16), 6.5)
	PremiumCanvas.draw_radial_glow(self, target_pos, 74.0 + momentum * 36.0, Color(ribbon_color.r, ribbon_color.g, ribbon_color.b, 0.060 + momentum * 0.060), 4)


func _draw_route_objective_interaction_guides(stage: Dictionary, palette: Dictionary, progress_ratio: float, goal_ratio: float, stage_seed: int) -> void:
	var entities_to_scan := obstacles if mode == "play" else preview_entities
	if entities_to_scan.is_empty():
		return
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var danger := Color("ff6b57")
	var pressure := _route_pressure_level(stage)
	var runner_anchor := Vector2(lane_positions[player_lane], PLAYER_BASE_Y - 118.0)
	if mode != "play":
		runner_anchor = Vector2(540.0, 1004.0 - progress_ratio * 62.0)
	var targets: Array[Dictionary] = []
	for entity in entities_to_scan:
		var entity_dict: Dictionary = entity
		if bool(entity_dict.get("claimed", false)):
			continue
		var relative_distance: float = float(entity_dict.get("distance", 0.0)) - progress
		if mode != "play":
			relative_distance = float(entity_dict.get("distance", 0.0))
		if relative_distance < -18.0 or relative_distance > 340.0:
			continue
		var lane_index := clampi(int(entity_dict.get("lane", 1)), 0, lane_positions.size() - 1)
		var entity_type := str(entity_dict.get("type", "hurdle"))
		var y: float = PLAYER_BASE_Y - relative_distance * PLAYER_DRAW_SCALE
		var focus_offset := Vector2(0.0, -28.0)
		if entity_type == "coin":
			focus_offset = Vector2(0.0, -18.0)
		elif entity_type == "arch":
			focus_offset = Vector2(0.0, -52.0)
		elif entity_type == "blocker":
			focus_offset = Vector2(0.0, -70.0)
		targets.append(
			{
				"pos": Vector2(lane_positions[lane_index], y) + focus_offset,
				"type": entity_type,
				"lane_index": lane_index,
				"relative_distance": relative_distance,
			}
		)
		if targets.size() >= 6:
			break
	if targets.is_empty():
		return
	var guide_count := mini(targets.size(), 5)
	var interaction_phase := ambient_phase * (1.85 + float(pressure) * 0.08) + goal_ratio * TAU
	for guide in range(guide_count):
		var target: Dictionary = targets[guide]
		var target_pos: Vector2 = target.get("pos", runner_anchor)
		var entity_type := str(target.get("type", "hurdle"))
		var lane_index := int(target.get("lane_index", 1))
		var relative_distance := float(target.get("relative_distance", 0.0))
		var guide_ratio := float(guide + 1) / float(guide_count + 1)
		var pulse := 0.5 + 0.5 * sin(interaction_phase + float(guide) * 0.72)
		var guide_color := accent
		if entity_type == "coin":
			guide_color = trim
		elif entity_type == "arch":
			guide_color = lane
		elif entity_type == "blocker":
			guide_color = danger
		var alpha := 0.075 + goal_ratio * 0.055 + guide_ratio * 0.030
		var lane_anchor := Vector2(lane_positions[lane_index], lerpf(1018.0, target_pos.y + 24.0, clampf(relative_distance / 340.0, 0.0, 1.0)))
		var mid := runner_anchor.lerp(target_pos, 0.52) + Vector2(sin(interaction_phase + guide) * 18.0, -28.0 - pulse * 10.0)
		draw_line(runner_anchor, mid, Color(guide_color.r, guide_color.g, guide_color.b, alpha * 0.72), 2.4 + guide_ratio * 1.3)
		draw_line(mid, target_pos, Color(guide_color.r, guide_color.g, guide_color.b, alpha), 3.0 + pulse * 1.8)
		draw_line(lane_anchor, target_pos, Color(lane.r, lane.g, lane.b, 0.050 + guide_ratio * 0.030), 2.0)
		var direction := (target_pos - mid).normalized()
		var side := Vector2(-direction.y, direction.x)
		var arrow_tip := target_pos - direction * (18.0 + pulse * 8.0)
		draw_line(arrow_tip, arrow_tip - direction * 18.0 + side * 10.0, Color(guide_color.r, guide_color.g, guide_color.b, 0.14 + goal_ratio * 0.08), 2.5)
		draw_line(arrow_tip, arrow_tip - direction * 18.0 - side * 10.0, Color(guide_color.r, guide_color.g, guide_color.b, 0.14 + goal_ratio * 0.08), 2.5)
		PremiumCanvas.draw_radial_glow(self, target_pos, 52.0 + pulse * 18.0 + goal_ratio * 16.0, Color(guide_color.r, guide_color.g, guide_color.b, 0.055 + alpha * 0.24), 4)
		draw_arc(target_pos, 30.0 + pulse * 8.0, -PI * 0.22, PI * (1.18 + guide_ratio * 0.26), 24, Color(guide_color.r, guide_color.g, guide_color.b, 0.12 + goal_ratio * 0.08), 2.1)
		if entity_type in ["hurdle", "blocker"]:
			draw_line(target_pos + Vector2(-28.0, 22.0), target_pos + Vector2(28.0, -22.0), Color(danger.r, danger.g, danger.b, 0.12 + alpha), 3.0)
			draw_line(target_pos + Vector2(-28.0, -22.0), target_pos + Vector2(28.0, 22.0), Color(trim.r, trim.g, trim.b, 0.08 + alpha * 0.55), 2.0)
		elif entity_type == "coin":
			PremiumCanvas.draw_premium_coin(self, target_pos + Vector2(28.0, -24.0), 8.0 + pulse * 3.0, Color(trim.r, trim.g, trim.b, 0.42), Color(1.0, 1.0, 1.0, 0.24), interaction_phase + guide)
		if production_atlas != null and guide % 2 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(stage_seed + guide * 29 + lane_index * 7, 120),
				Rect2(target_pos.x - 18.0, target_pos.y - 64.0, 36.0, 36.0),
				Color(1.0, 1.0, 1.0, 0.12 + goal_ratio * 0.14)
			)


func _route_beat_pulse_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "bass_lanes",
			"world_id": 1,
			"band_count": 4,
			"tick_count": 6,
			"pulse_count": 3,
			"node_count": MIN_MEME_ROUTE_BEAT_NODES,
			"mutator_count": 0,
			"finish_focus": false,
			"cue_tag": "meme_loop",
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var world_id := int(stage.get("world_id", 1))
	var stage_position := _wrap_index(stage_id - 1, WORLD_STAGE_COUNT) + 1
	var chunk := str(stage.get("chunk_profile", "intro_lane"))
	var pattern := str(stage.get("setpiece_pattern_id", "arrow_stack"))
	var mutator_count := _stage_mutator_count(stage)
	var pressure := _route_pressure_level(stage)
	var intensity := clampi(int(stage.get("setpiece_intensity", 2)), 1, 6)
	var music_cue := str(stage.get("music_cue", "meme_loop"))
	var audio_layer := str(stage.get("audio_layer_en", ""))
	var event_cue := str(stage.get("audio_event_cue_en", ""))
	var finish_focus := stage_position >= WORLD_STAGE_COUNT - 3 or pattern == "finish_gate"
	var family := _route_beat_pulse_family(stage_position, chunk, pattern, mutator_count, finish_focus)
	var band_count := clampi(3 + pressure + int(ceil(float(intensity) / 2.0)), 4, 12)
	var tick_count := clampi(5 + intensity + mutator_count + (2 if family in ["coin_hi_hat", "slide_snare", "jump_clap"] else 0), 5, 16)
	var pulse_count := clampi(2 + world_id % 3 + (2 if finish_focus else 0) + (1 if mutator_count > 0 else 0), 2, 9)
	var seed: int = abs(("%s|%s|%s|%s|%s" % [music_cue, audio_layer, event_cue, chunk, pattern]).hash()) + stage_id * 73 + world_id * 97
	return {
		"family": family,
		"world_id": world_id,
		"stage_position": stage_position,
		"band_count": band_count,
		"tick_count": tick_count,
		"pulse_count": pulse_count,
		"node_count": band_count + tick_count + pulse_count,
		"mutator_count": mutator_count,
		"finish_focus": finish_focus,
		"cue_tag": music_cue,
		"atlas_seed": seed,
		"intensity": intensity,
		"pressure": pressure,
	}


func _route_beat_pulse_family(stage_position: int, chunk: String, pattern: String, mutator_count: int, finish_focus: bool) -> String:
	var showcase_family_by_position := {
		1: "bass_lanes",
		4: "coin_hi_hat",
		7: "slide_snare",
		10: "jump_clap",
		13: "mutator_alarm",
		16: "finish_riser",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if finish_focus:
		return "finish_riser"
	if mutator_count > 0:
		return "mutator_alarm"
	if chunk in ["split_coin", "coin_snake"] or pattern == "coin_lane":
		return "coin_hi_hat"
	if chunk in ["low_arch", "tight_dash"] or pattern == "slide_tape":
		return "slide_snare"
	if chunk in ["hurdle_hall", "double_gate"] or pattern == "jump_beacon":
		return "jump_clap"
	return "bass_lanes"


func _route_beat_pulse_color(family: String, palette: Dictionary) -> Color:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	match family:
		"coin_hi_hat":
			return Color("ffc857").lerp(trim, 0.24)
		"slide_snare":
			return Color("ff5fd2").lerp(lane, 0.18)
		"jump_clap":
			return Color("b8ff65").lerp(accent, 0.20)
		"mutator_alarm":
			return Color("ff6b57").lerp(trim, 0.12)
		"finish_riser":
			return trim.lerp(Color("f5f7fc"), 0.22)
		_:
			return lane


func _draw_route_beat_pulse_layer(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var profile := _route_beat_pulse_profile(stage)
	var family := str(profile.get("family", "bass_lanes"))
	var band_count := clampi(int(profile.get("band_count", 4)), 4, 12)
	var tick_count := clampi(int(profile.get("tick_count", 6)), 5, 16)
	var pulse_count := clampi(int(profile.get("pulse_count", 3)), 2, 9)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var pressure := clampi(int(profile.get("pressure", 1)), 1, 8)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _route_beat_pulse_color(family, palette)
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var tempo_ratio := clampf(float(route_tempo_points % 90) / 90.0, 0.0, 1.0)
	var chain_boost := clampf(float(near_miss_chain) / 6.0, 0.0, 1.0)
	var beat_phase := ambient_phase * (0.82 + float(intensity) * 0.08) + progress_ratio * TAU * (1.0 + float(pressure) * 0.08)
	var road_rect := Rect2(72.0, 610.0, 936.0, 1220.0)
	PremiumCanvas.draw_radial_glow(self, Vector2(540.0, 884.0), 430.0, Color(primary.r, primary.g, primary.b, 0.026 + tempo_ratio * 0.030 + chain_boost * 0.018), 5)
	for band in range(band_count):
		var ratio := float(band) / maxf(float(band_count - 1), 1.0)
		var y := lerpf(670.0, 1786.0, pow(ratio, 1.18))
		var width := lerpf(190.0, 870.0, pow(ratio, 1.26))
		var amplitude := 6.0 + float(intensity) * 2.4 + tempo_ratio * 18.0
		var offset := sin(beat_phase + float(band) * 0.74) * amplitude
		var alpha := 0.035 + ratio * 0.055 + tempo_ratio * 0.040
		draw_line(Vector2(540.0 - width * 0.5, y + offset), Vector2(540.0 + width * 0.5, y - offset * 0.35), Color(primary.r, primary.g, primary.b, alpha), 1.6 + ratio * 2.8)
		if family == "bass_lanes" or family == "finish_riser":
			draw_line(Vector2(540.0 - width * 0.28, y + 12.0), Vector2(540.0 + width * 0.28, y + 12.0 - offset * 0.18), Color(accent.r, accent.g, accent.b, alpha * 0.62), 1.2 + ratio * 1.4)
	for tick in range(tick_count):
		var side := tick % 2
		var ratio := float(tick) / maxf(float(tick_count - 1), 1.0)
		var y := lerpf(700.0, 1710.0, ratio)
		var tick_width := 24.0 + float((seed + tick * 11) % 28) + tempo_ratio * 24.0
		var x := road_rect.position.x + 18.0 if side == 0 else road_rect.end.x - tick_width - 18.0
		var flash := 0.5 + 0.5 * sin(beat_phase * 2.0 + float(tick) * 0.93)
		var tick_rect := Rect2(x, y, tick_width, 5.0 + flash * 4.0)
		draw_rect(tick_rect, Color(primary.r, primary.g, primary.b, 0.055 + flash * 0.070 + chain_boost * 0.04))
		if family == "mutator_alarm" and tick % 3 == 0:
			draw_line(tick_rect.position + Vector2(0.0, -7.0), tick_rect.end + Vector2(0.0, 7.0), Color("ff6b57", 0.14 + flash * 0.08), 2.0)
		elif family == "coin_hi_hat" and tick % 4 == 0:
			PremiumCanvas.draw_premium_coin(self, tick_rect.get_center(), 4.0 + flash * 4.0, Color(trim.r, trim.g, trim.b, 0.28), Color(1.0, 1.0, 1.0, 0.18), ambient_phase + tick)
	for pulse in range(pulse_count):
		var ratio := float(pulse + 1) / float(pulse_count + 1)
		var center := Vector2(lerpf(184.0, 896.0, fposmod(ratio + progress_ratio * 0.18, 1.0)), lerpf(612.0, 940.0, ratio))
		var radius := 18.0 + float(intensity) * 4.0 + tempo_ratio * 22.0 + sin(beat_phase + float(pulse)) * 5.0
		match family:
			"slide_snare":
				draw_rect(Rect2(center.x - radius * 0.7, center.y - 3.0, radius * 1.4, 6.0), Color(primary.r, primary.g, primary.b, 0.11 + tempo_ratio * 0.06))
			"jump_clap":
				draw_arc(center, radius, -PI * 0.84, -PI * 0.16, 18, Color(primary.r, primary.g, primary.b, 0.13 + tempo_ratio * 0.07), 2.4)
			"finish_riser":
				PremiumCanvas.draw_star_sparkle(self, center, radius * 0.42, Color(trim.r, trim.g, trim.b, 0.14 + tempo_ratio * 0.07), ambient_phase + pulse, 5)
			_:
				draw_arc(center, radius, -PI * 0.2, PI * 1.2, 24, Color(primary.r, primary.g, primary.b, 0.10 + tempo_ratio * 0.06), 2.2)
		if production_atlas != null and pulse % 2 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(seed + pulse * 17, 120),
				Rect2(center.x - 13.0, center.y - 13.0, 26.0, 26.0),
				Color(1.0, 1.0, 1.0, 0.08 + tempo_ratio * 0.12)
			)


func _rival_lane_showdown_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "ghost_rival",
			"world_id": 1,
			"stage_position": 1,
			"node_count": MIN_MEME_RIVAL_LANE_NODES,
			"gate_count": 3,
			"afterimage_count": 4,
			"lane_focus": [0, 1, 2],
			"active_lane_count": 3,
			"mutator_count": 0,
			"finish_focus": false,
			"combo_focus": false,
			"near_miss_focus": false,
			"atlas_seed": 0,
			"intensity": 1,
			"pressure": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var world_id := int(stage.get("world_id", 1))
	var stage_position := _wrap_index(stage_id - 1, WORLD_STAGE_COUNT) + 1
	var chunk := str(stage.get("chunk_profile", "intro_lane"))
	var pattern := str(stage.get("setpiece_pattern_id", "arrow_stack"))
	var theme := str(stage.get("theme_id", "trashwave_boardwalk"))
	var mutator_count := _stage_mutator_count(stage)
	var target_tokens := int(stage.get("target_tokens", 4))
	var target_duration := float(stage.get("target_duration_seconds", 50.0))
	var pressure := _route_pressure_level(stage)
	var intensity := clampi(int(stage.get("setpiece_intensity", 2)), 1, 6)
	var finish_focus := stage_position >= WORLD_STAGE_COUNT - 3 or pattern == "finish_gate" or world_id >= 6
	var combo_focus := chunk in ["split_coin", "coin_snake"] or pattern == "coin_lane" or target_tokens >= 6
	var near_miss_focus := chunk in ["tight_dash", "double_gate", "low_arch", "hurdle_hall"] or pattern in ["slide_tape", "jump_beacon"] or pressure >= 4
	var family := _rival_lane_showdown_family(stage_position, chunk, pattern, mutator_count, finish_focus, combo_focus, near_miss_focus)
	var lane_focus := [0, 1, 2]
	if _has_mutator_in(stage, "single_lane_only"):
		lane_focus = [LANE_LOCK_INDEX]
	elif family == "slide_duelist":
		lane_focus = [0, 2, 1]
	elif family == "jump_showoff":
		lane_focus = [1, 0, 2]
	elif family == "finish_sprint_pack":
		lane_focus = [0, 1, 2]
	var node_count := MIN_MEME_RIVAL_LANE_NODES + clampi(world_id + pressure + mutator_count, 1, 11)
	if combo_focus:
		node_count += 3
	if near_miss_focus:
		node_count += 2
	if finish_focus:
		node_count += 4
	node_count = clampi(node_count, MIN_MEME_RIVAL_LANE_NODES, 28)
	var gate_count := clampi(3 + pressure + intensity / 2 + mutator_count + (2 if combo_focus else 0) + (2 if finish_focus else 0), 3, 14)
	var afterimage_count := clampi(3 + world_id + (2 if near_miss_focus else 0) + (2 if finish_focus else 0), 3, 11)
	var seed: int = abs(("%s|%s|%s|rival|%s" % [theme, chunk, pattern, target_tokens]).hash()) + stage_id * 83 + world_id * 101 + int(round(target_duration)) * 7
	return {
		"family": family,
		"world_id": world_id,
		"stage_position": stage_position,
		"node_count": node_count,
		"gate_count": gate_count,
		"afterimage_count": afterimage_count,
		"lane_focus": lane_focus,
		"active_lane_count": lane_focus.size(),
		"mutator_count": mutator_count,
		"finish_focus": finish_focus,
		"combo_focus": combo_focus,
		"near_miss_focus": near_miss_focus,
		"atlas_seed": seed,
		"intensity": intensity,
		"pressure": pressure,
		"target_tokens": target_tokens,
		"target_duration": target_duration,
	}


func _rival_lane_showdown_family(stage_position: int, chunk: String, pattern: String, mutator_count: int, finish_focus: bool, combo_focus: bool, near_miss_focus: bool) -> String:
	var showcase_family_by_position := {
		1: "ghost_rival",
		4: "coin_chaser",
		7: "slide_duelist",
		10: "jump_showoff",
		13: "mutator_glitch_rival",
		16: "finish_sprint_pack",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if finish_focus:
		return "finish_sprint_pack"
	if mutator_count > 0:
		return "mutator_glitch_rival"
	if combo_focus:
		return "coin_chaser"
	if chunk in ["low_arch", "tight_dash"] or pattern == "slide_tape":
		return "slide_duelist"
	if chunk in ["hurdle_hall", "double_gate"] or pattern == "jump_beacon":
		return "jump_showoff"
	if near_miss_focus:
		return "ghost_rival"
	return "ghost_rival"


func _rival_lane_showdown_color(family: String, palette: Dictionary) -> Color:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	match family:
		"coin_chaser":
			return Color("ffc857").lerp(trim, 0.26)
		"slide_duelist":
			return Color("ff5fd2").lerp(lane, 0.22)
		"jump_showoff":
			return Color("b8ff65").lerp(accent, 0.28)
		"mutator_glitch_rival":
			return Color("ff6b57").lerp(trim, 0.16)
		"finish_sprint_pack":
			return trim.lerp(Color("f5f7fc"), 0.24)
		_:
			return lane.lerp(Color("f5f7fc"), 0.16)


func _draw_rival_lane_showdown_layer(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var profile := _rival_lane_showdown_profile(stage)
	var family := str(profile.get("family", "ghost_rival"))
	var node_count := clampi(int(profile.get("node_count", MIN_MEME_RIVAL_LANE_NODES)), MIN_MEME_RIVAL_LANE_NODES, 28)
	var gate_count := clampi(int(profile.get("gate_count", 3)), 3, 14)
	var afterimage_count := clampi(int(profile.get("afterimage_count", 4)), 3, 11)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var pressure := clampi(int(profile.get("pressure", 1)), 1, 8)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var lane_focus: Array = profile.get("lane_focus", [0, 1, 2])
	var primary := _rival_lane_showdown_color(family, palette)
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var tempo_ratio := clampf(float(route_tempo_points % 120) / 120.0, 0.0, 1.0)
	var chain_ratio := clampf(float(near_miss_chain) / 6.0, 0.0, 1.0)
	var live_boost := 0.055 + tempo_ratio * 0.040 + chain_ratio * 0.035
	var road_rect := Rect2(72.0, 610.0, 936.0, 1220.0)
	var phase := ambient_phase * (0.72 + float(intensity) * 0.06) + progress_ratio * TAU * (0.72 + float(pressure) * 0.04)
	PremiumCanvas.draw_radial_glow(self, Vector2(540.0, 1280.0), 520.0, Color(primary.r, primary.g, primary.b, live_boost * 0.42), 6)

	for gate in range(gate_count):
		var gate_ratio := float(gate + 1) / float(gate_count + 1)
		var depth := fposmod(gate_ratio + progress_ratio * 0.24 + ambient_phase * 0.018, 1.0)
		var y := lerpf(674.0, 1768.0, pow(depth, 1.16))
		var width := lerpf(210.0, 836.0, pow(depth, 1.08))
		var wobble := sin(phase + float(gate) * 0.82) * (5.0 + float(intensity))
		var alpha := 0.045 + depth * 0.060 + live_boost
		var left := Vector2(540.0 - width * 0.5, y + wobble)
		var right := Vector2(540.0 + width * 0.5, y - wobble * 0.45)
		draw_line(left, right, Color(primary.r, primary.g, primary.b, alpha), 1.6 + depth * 3.2)
		draw_line(left + Vector2(36.0, 18.0), right - Vector2(36.0, 16.0), Color(accent.r, accent.g, accent.b, alpha * 0.42), 1.1 + depth * 1.7)
		if family == "mutator_glitch_rival" and gate % 3 == 0:
			var panel_rect := Rect2(left.x + width * 0.18, y - 20.0, width * 0.22, 9.0 + depth * 12.0)
			draw_rect(panel_rect, Color("ff6b57", 0.08 + depth * 0.07 + chain_ratio * 0.03))
			draw_line(panel_rect.position + Vector2(-16.0, -8.0), panel_rect.end + Vector2(18.0, 8.0), Color(trim.r, trim.g, trim.b, 0.12 + depth * 0.08), 2.0)
		elif family == "finish_sprint_pack" and gate % 2 == 0:
			PremiumCanvas.draw_star_sparkle(self, left.lerp(right, 0.5), 8.0 + depth * 14.0, Color(trim.r, trim.g, trim.b, 0.16 + depth * 0.10), ambient_phase + gate, 5)
		elif family == "coin_chaser" and gate % 2 == 0:
			for coin in range(3):
				var coin_ratio := (float(coin) + 1.0) / 4.0
				PremiumCanvas.draw_premium_coin(self, left.lerp(right, coin_ratio) + Vector2(0.0, -10.0 + sin(phase + coin) * 3.0), 4.8 + depth * 4.0, Color(trim.r, trim.g, trim.b, 0.32 + depth * 0.24), Color(1.0, 1.0, 1.0, 0.18 + depth * 0.14), ambient_phase + coin + gate)

	for node in range(node_count):
		var node_ratio := float(node) / maxf(float(node_count), 1.0)
		var depth := fposmod(node_ratio + progress_ratio * (0.42 + float(pressure) * 0.018) + ambient_phase * 0.026, 1.0)
		var lane_index := _wrap_index(seed + node * 5, lane_positions.size())
		if lane_focus.size() > 0:
			lane_index = clampi(int(lane_focus[_wrap_index(seed + node * 7, lane_focus.size())]), 0, lane_positions.size() - 1)
		var y := lerpf(706.0, 1738.0, pow(depth, 1.23))
		var scale := lerpf(0.42, 1.12, pow(depth, 1.08))
		var lane_sway := sin(phase + float(node) * 0.77) * (12.0 + float(intensity) * 1.8 + chain_ratio * 10.0)
		var x := clampf(lane_positions[lane_index] + lane_sway, road_rect.position.x + 96.0, road_rect.end.x - 96.0)
		var center := Vector2(x, y)
		var alpha := clampf(0.045 + depth * 0.115 + live_boost * 0.75, 0.04, 0.28)
		var body_alpha := clampf(alpha + 0.06 + chain_ratio * 0.05, 0.10, 0.42)

		for tail in range(afterimage_count):
			var tail_ratio := float(tail + 1) / float(afterimage_count + 1)
			var tail_shift := Vector2(sin(phase + float(tail) * 0.61) * 6.0 * scale, -tail_ratio * (22.0 + float(pressure) * 4.0) * scale)
			var tail_alpha := alpha * (1.0 - tail_ratio) * 0.52
			PremiumCanvas.draw_capsule(self, center + tail_shift + Vector2(0.0, 18.0 * scale), Vector2(18.0 * scale, 42.0 * scale), Color(primary.r, primary.g, primary.b, tail_alpha), Color("10141f", tail_alpha * 0.72), 1.2)

		var shadow_width := 34.0 * scale + depth * 18.0
		draw_rect(Rect2(center.x - shadow_width * 0.5, center.y + 46.0 * scale, shadow_width, 8.0 + depth * 6.0), Color(0.0, 0.0, 0.0, 0.12 * depth))
		PremiumCanvas.draw_capsule(self, center + Vector2(0.0, 20.0 * scale), Vector2(24.0 * scale, 58.0 * scale), Color(primary.r, primary.g, primary.b, body_alpha), Color("10141f", 0.28 + depth * 0.22), 1.8 + depth * 1.2)
		draw_circle(center + Vector2(0.0, -18.0 * scale), 13.0 * scale, Color(primary.r, primary.g, primary.b, body_alpha + 0.08))
		draw_circle(center + Vector2(5.0 * scale, -21.0 * scale), 4.0 * scale, Color(1.0, 1.0, 1.0, 0.22 + depth * 0.12))
		var stride := sin(phase * 1.8 + float(node))
		draw_line(center + Vector2(-8.0 * scale, 44.0 * scale), center + Vector2((-22.0 - stride * 7.0) * scale, 72.0 * scale), Color(primary.r, primary.g, primary.b, body_alpha * 0.82), 3.0 * scale)
		draw_line(center + Vector2(8.0 * scale, 44.0 * scale), center + Vector2((22.0 + stride * 7.0) * scale, 70.0 * scale), Color(primary.r, primary.g, primary.b, body_alpha * 0.82), 3.0 * scale)

		match family:
			"coin_chaser":
				for pip in range(2):
					PremiumCanvas.draw_premium_coin(self, center + Vector2(-26.0 + float(pip) * 50.0, -34.0 + sin(phase + pip + node) * 5.0), 4.2 + scale * 4.8, Color(trim.r, trim.g, trim.b, 0.42 + depth * 0.22), Color(1.0, 1.0, 1.0, 0.24 + depth * 0.12), ambient_phase + node + pip)
			"slide_duelist":
				draw_rect(Rect2(center.x - 42.0 * scale, center.y + 34.0 * scale, 84.0 * scale, 5.0 * scale), Color(primary.r, primary.g, primary.b, 0.16 + depth * 0.16))
				draw_line(center + Vector2(-46.0 * scale, 22.0 * scale), center + Vector2(46.0 * scale, 16.0 * scale), Color(trim.r, trim.g, trim.b, 0.14 + depth * 0.10), 1.8 * scale)
			"jump_showoff":
				draw_arc(center + Vector2(0.0, -8.0 * scale), 32.0 * scale, -PI * 0.88, -PI * 0.12, 20, Color(primary.r, primary.g, primary.b, 0.14 + depth * 0.13), 2.2 * scale)
				PremiumCanvas.draw_star_sparkle(self, center + Vector2(24.0 * scale, -42.0 * scale), 6.0 + scale * 5.0, Color(accent.r, accent.g, accent.b, 0.18 + depth * 0.12), ambient_phase + node, 4)
			"mutator_glitch_rival":
				draw_rect(Rect2(center.x - 31.0 * scale, center.y - 34.0 * scale, 62.0 * scale, 7.0 * scale), Color("ff6b57", 0.12 + depth * 0.14))
				draw_line(center + Vector2(-42.0 * scale, -18.0 * scale), center + Vector2(44.0 * scale, 14.0 * scale), Color(trim.r, trim.g, trim.b, 0.14 + depth * 0.12), 1.7 * scale)
			"finish_sprint_pack":
				draw_arc(center + Vector2(0.0, 8.0 * scale), 42.0 * scale, -PI * 0.18, PI * 1.08, 26, Color(trim.r, trim.g, trim.b, 0.13 + depth * 0.13), 2.4 * scale)
				if node % 3 == 0:
					PremiumCanvas.draw_star_sparkle(self, center + Vector2(-24.0 * scale, -34.0 * scale), 7.0 + scale * 5.0, Color("f5f7fc", 0.18 + depth * 0.14), ambient_phase + node, 5)
			_:
				draw_arc(center + Vector2(0.0, 2.0 * scale), 30.0 * scale, -PI * 0.18, PI * 1.18, 20, Color(primary.r, primary.g, primary.b, 0.10 + depth * 0.10), 1.8 * scale)

		if production_atlas != null and node % 4 == 0:
			var badge_size := 18.0 + scale * 12.0
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(seed + node * 19, 120),
				Rect2(center.x - badge_size * 0.5, center.y - 54.0 * scale, badge_size, badge_size),
				Color(1.0, 1.0, 1.0, 0.08 + depth * 0.13)
			)


func _runner_hero_fever_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "tempo_fever",
			"world_id": 1,
			"node_count": MIN_MEME_RUNNER_HERO_FEVER_NODES,
			"ring_count": 3,
			"afterimage_count": 4,
			"badge_count": 2,
			"tempo_focus": true,
			"near_miss_focus": false,
			"mutator_focus": false,
			"coin_focus": false,
			"slide_focus": false,
			"finish_focus": false,
			"atlas_seed": 0,
			"pressure": 1,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var world_id := int(stage.get("world_id", 1))
	var stage_position := _wrap_index(stage_id - 1, WORLD_STAGE_COUNT) + 1
	var chunk := str(stage.get("chunk_profile", "intro_lane"))
	var pattern := str(stage.get("setpiece_pattern_id", "arrow_stack"))
	var theme := str(stage.get("theme_id", "trashwave_boardwalk"))
	var mutator_count := _stage_mutator_count(stage)
	var target_tokens := int(stage.get("target_tokens", 4))
	var pressure := _route_pressure_level(stage)
	var intensity := clampi(int(stage.get("setpiece_intensity", 2)), 1, 6)
	var finish_focus := stage_position >= WORLD_STAGE_COUNT - 3 or pattern == "finish_gate" or world_id >= 6
	var coin_focus := chunk in ["split_coin", "coin_snake"] or pattern == "coin_lane" or target_tokens >= 6
	var slide_focus := chunk in ["low_arch", "tight_dash"] or pattern == "slide_tape"
	var near_miss_focus := chunk in ["tight_dash", "double_gate", "low_arch", "hurdle_hall"] or pattern in ["slide_tape", "jump_beacon"] or pressure >= 4
	var tempo_focus := route_tempo_points >= 28 or near_miss_chain >= 2 or chunk in ["speed_lane", "intro_lane"] or pattern in ["arrow_stack", "near_miss_gate"]
	var mutator_focus := mutator_count > 0
	var family := _runner_hero_fever_family(stage_position, chunk, pattern, mutator_count, finish_focus, coin_focus, slide_focus, near_miss_focus, tempo_focus)
	var node_count := MIN_MEME_RUNNER_HERO_FEVER_NODES + clampi(world_id + pressure + mutator_count, 1, 12)
	if tempo_focus:
		node_count += 2
	if near_miss_focus:
		node_count += 3
	if finish_focus:
		node_count += 4
	node_count = clampi(node_count, MIN_MEME_RUNNER_HERO_FEVER_NODES, 30)
	var ring_count := clampi(3 + pressure + (2 if tempo_focus else 0) + (2 if finish_focus else 0), 3, 12)
	var afterimage_count := clampi(4 + world_id + (2 if near_miss_focus else 0) + (2 if finish_focus else 0), 4, 12)
	var badge_count := clampi(2 + mutator_count + int(target_tokens / 2) + (1 if finish_focus else 0), 2, 8)
	var seed: int = abs(("%s|%s|%s|hero|%s" % [theme, chunk, pattern, target_tokens]).hash()) + stage_id * 97 + world_id * 109
	return {
		"family": family,
		"world_id": world_id,
		"stage_position": stage_position,
		"node_count": node_count,
		"ring_count": ring_count,
		"afterimage_count": afterimage_count,
		"badge_count": badge_count,
		"tempo_focus": tempo_focus,
		"near_miss_focus": near_miss_focus,
		"mutator_focus": mutator_focus,
		"coin_focus": coin_focus,
		"slide_focus": slide_focus,
		"finish_focus": finish_focus,
		"atlas_seed": seed,
		"pressure": pressure,
		"intensity": intensity,
		"target_tokens": target_tokens,
	}


func _runner_hero_fever_family(stage_position: int, chunk: String, pattern: String, mutator_count: int, finish_focus: bool, coin_focus: bool, slide_focus: bool, near_miss_focus: bool, tempo_focus: bool) -> String:
	var showcase_family_by_position := {
		1: "tempo_fever",
		4: "coin_magnet",
		7: "slide_comet",
		10: "near_miss_flare",
		13: "mutator_shield",
		16: "finish_overdrive",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if finish_focus:
		return "finish_overdrive"
	if mutator_count > 0:
		return "mutator_shield"
	if near_miss_focus:
		return "near_miss_flare"
	if slide_focus:
		return "slide_comet"
	if coin_focus:
		return "coin_magnet"
	if tempo_focus:
		return "tempo_fever"
	return str(RUNNER_HERO_FEVER_FAMILIES[_wrap_index(abs(chunk.hash()) + abs(pattern.hash()), RUNNER_HERO_FEVER_FAMILIES.size())])


func _runner_hero_fever_color(family: String, palette: Dictionary) -> Color:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	match family:
		"near_miss_flare":
			return Color("ff6b57").lerp(trim, 0.18)
		"mutator_shield":
			return Color("ff5fd2").lerp(lane, 0.20)
		"coin_magnet":
			return Color("ffc857").lerp(trim, 0.22)
		"slide_comet":
			return Color("57e3ff").lerp(accent, 0.20)
		"finish_overdrive":
			return trim.lerp(Color("f5f7fc"), 0.26)
		_:
			return lane.lerp(accent, 0.24)


func _draw_runner_hero_fever_layer(stage: Dictionary, palette: Dictionary, player_pos: Vector2, player_height: float, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var profile := _runner_hero_fever_profile(stage)
	var family := str(profile.get("family", "tempo_fever"))
	var node_count := clampi(int(profile.get("node_count", MIN_MEME_RUNNER_HERO_FEVER_NODES)), MIN_MEME_RUNNER_HERO_FEVER_NODES, 30)
	var ring_count := clampi(int(profile.get("ring_count", 3)), 3, 12)
	var afterimage_count := clampi(int(profile.get("afterimage_count", 4)), 4, 12)
	var badge_count := clampi(int(profile.get("badge_count", 2)), 2, 8)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 6)
	var pressure := clampi(int(profile.get("pressure", 1)), 1, 8)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _runner_hero_fever_color(family, palette)
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var center := Vector2(player_pos.x + 44.0, player_pos.y + player_height * 0.50)
	var tempo_ratio := clampf(float(route_tempo_points % 120) / 120.0, 0.0, 1.0)
	var chain_ratio := clampf(float(near_miss_chain) / 6.0, 0.0, 1.0)
	var finish_ratio := clampf(progress_ratio * 1.18, 0.0, 1.0)
	var visibility := clampf(0.24 + tempo_ratio * 0.28 + chain_ratio * 0.18 + finish_ratio * 0.20 + float(intensity) * 0.025, 0.24, 0.92)
	PremiumCanvas.draw_radial_glow(self, center + Vector2(0.0, -12.0), 130.0 + tempo_ratio * 56.0 + chain_ratio * 44.0, Color(primary.r, primary.g, primary.b, 0.08 * visibility), 6)
	for image in range(afterimage_count):
		var ratio := float(image + 1) / float(afterimage_count + 1)
		var offset := Vector2(-32.0 - ratio * (92.0 + tempo_ratio * 70.0), 24.0 + sin(ambient_phase * 4.2 + float(image)) * 9.0)
		if family == "slide_comet":
			offset.y += 46.0 + ratio * 24.0
		elif family == "finish_overdrive":
			offset.x *= 1.18
			offset.y -= 18.0 * ratio
		var rect := Rect2(center + offset - Vector2(20.0, 28.0), Vector2(40.0 + ratio * 20.0, 58.0 + ratio * 14.0))
		draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.035 * visibility))
		draw_rect(rect, Color(primary.r, primary.g, primary.b, (0.10 - ratio * 0.045) * visibility))
		if production_atlas != null and image % 2 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(seed + image * 11, 120),
				rect.grow(-4.0),
				Color(1.0, 1.0, 1.0, (0.10 - ratio * 0.030) * visibility)
			)
	for ring in range(ring_count):
		var ratio := float(ring) / maxf(float(ring_count - 1), 1.0)
		var radius := 42.0 + ratio * (96.0 + float(pressure) * 9.0) + sin(ambient_phase * 3.0 + float(ring)) * 5.0
		var ring_color := primary if ring % 2 == 0 else trim
		match family:
			"mutator_shield":
				var shield_rect := Rect2(center.x - radius * 0.62, center.y - radius * 0.82, radius * 1.24, radius * 1.64)
				draw_rect(shield_rect, Color(ring_color.r, ring_color.g, ring_color.b, 0.025 * visibility), false, 1.6 + ratio * 1.6)
			"slide_comet":
				draw_arc(center + Vector2(0.0, 42.0), radius, PI * 0.05, PI * 0.95, 24, Color(ring_color.r, ring_color.g, ring_color.b, 0.09 * visibility), 2.2)
			"finish_overdrive":
				draw_arc(center, radius, -PI * 0.92, PI * 1.08, 34, Color(ring_color.r, ring_color.g, ring_color.b, 0.10 * visibility), 2.4)
			_:
				draw_arc(center, radius, -PI * 0.70, PI * 1.30, 30, Color(ring_color.r, ring_color.g, ring_color.b, 0.075 * visibility), 2.0)
	for node in range(node_count):
		var ratio := float(node) / maxf(float(node_count - 1), 1.0)
		var angle := ratio * TAU + ambient_phase * (0.55 + tempo_ratio * 0.32)
		var radius := 72.0 + float((seed + node * 5) % 48) + chain_ratio * 34.0
		var pos := center + Vector2(cos(angle) * radius * 0.75, sin(angle) * radius * 0.46)
		var size := 6.0 + float((seed + node * 7) % 6)
		match family:
			"near_miss_flare":
				draw_line(pos + Vector2(-size * 1.4, -size * 0.5), pos + Vector2(size * 1.4, size * 0.5), Color(primary.r, primary.g, primary.b, 0.16 * visibility), 2.0)
			"coin_magnet":
				PremiumCanvas.draw_premium_coin(self, pos, size, Color("ffc857", 0.28 * visibility), Color(1.0, 1.0, 1.0, 0.18 * visibility), ambient_phase + node)
				draw_line(pos, center + Vector2(0.0, 20.0), Color(trim.r, trim.g, trim.b, 0.045 * visibility), 1.3)
			"mutator_shield":
				draw_rect(Rect2(pos.x - size, pos.y - size * 0.7, size * 2.0, size * 1.4), Color(primary.r, primary.g, primary.b, 0.13 * visibility), false, 1.6)
			"slide_comet":
				draw_rect(Rect2(pos.x - size * 1.6, pos.y + 34.0, size * 3.2, size * 0.58), Color(lane.r, lane.g, lane.b, 0.12 * visibility))
			"finish_overdrive":
				PremiumCanvas.draw_star_sparkle(self, pos, size, Color(trim.r, trim.g, trim.b, 0.20 * visibility), ambient_phase + node, 5)
			_:
				draw_circle(pos, size, Color(primary.r, primary.g, primary.b, 0.12 * visibility))
	for badge in range(badge_count):
		var badge_angle := -PI * 0.82 + float(badge) * PI * 1.64 / maxf(float(badge_count - 1), 1.0)
		var badge_pos := center + Vector2(cos(badge_angle) * 104.0, sin(badge_angle) * 72.0 - 56.0)
		var badge_rect := Rect2(badge_pos.x - 16.0, badge_pos.y - 16.0, 32.0, 32.0)
		draw_rect(Rect2(badge_rect.position + Vector2(3.0, 4.0), badge_rect.size), Color(0.0, 0.0, 0.0, 0.06 * visibility))
		draw_rect(badge_rect, Color(primary.r, primary.g, primary.b, 0.12 * visibility))
		draw_rect(badge_rect, Color(accent.r, accent.g, accent.b, 0.12 * visibility), false, 1.4)
		if production_atlas != null:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(seed + badge * 17 + int(profile.get("world_id", 1)) * 9, 120),
				badge_rect.grow(-4.0),
				Color(1.0, 1.0, 1.0, 0.18 * visibility)
			)


func _route_crowd_side_prop_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "crowd_wave",
			"world_id": 1,
			"prop_count": MIN_MEME_ROUTE_CROWD_PROPS,
			"spectator_count": 10,
			"sign_count": 3,
			"mutator_count": 0,
			"atlas_seed": 0,
			"tier": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var world_id := int(stage.get("world_id", 1))
	var stage_position := _wrap_index(stage_id - 1, WORLD_STAGE_COUNT) + 1
	var chunk := str(stage.get("chunk_profile", "intro_lane"))
	var pattern := str(stage.get("setpiece_pattern_id", "arrow_stack"))
	var theme := str(stage.get("theme_id", "trashwave_boardwalk"))
	var mutator_count := _stage_mutator_count(stage)
	var pressure := _route_pressure_level(stage)
	var intensity := clampi(int(stage.get("setpiece_intensity", 2)), 1, 6)
	var seed: int = abs(("%s|%s|%s|crowd" % [theme, chunk, pattern]).hash()) + stage_id * 41 + world_id * 59
	var family := _route_crowd_side_prop_family(stage, chunk, pattern, mutator_count)
	var tier := clampi(1 + pressure + int(ceil(float(intensity) / 2.0)), 1, 8)
	var prop_count := clampi(MIN_MEME_ROUTE_CROWD_PROPS + tier + stage_position % 4 + mutator_count, MIN_MEME_ROUTE_CROWD_PROPS, 24)
	var spectator_count := clampi(8 + prop_count + world_id % 5 + (3 if family in ["crowd_wave", "checkpoint_fans"] else 0), 8, 36)
	var sign_count := clampi(2 + intensity + (1 if mutator_count > 0 else 0) + (1 if stage_position >= WORLD_STAGE_COUNT - 3 else 0), 2, 8)
	return {
		"family": family,
		"world_id": world_id,
		"stage_position": stage_position,
		"prop_count": prop_count,
		"spectator_count": spectator_count,
		"sign_count": sign_count,
		"mutator_count": mutator_count,
		"atlas_seed": seed,
		"tier": tier,
		"pattern": pattern,
		"chunk": chunk,
	}


func _route_crowd_side_prop_family(stage: Dictionary, chunk: String, pattern: String, mutator_count: int) -> String:
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var world_id := int(stage.get("world_id", 1))
	var stage_position := _wrap_index(stage_id - 1, WORLD_STAGE_COUNT) + 1
	var showcase_family_by_position := {
		1: "crowd_wave",
		4: "streamer_booth",
		9: "side_vendor",
		13: "drone_cam",
		WORLD_STAGE_COUNT - 2: "checkpoint_fans",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if mutator_count == 0 and (chunk == "intro_lane" or stage_position % 5 == 0):
		return "crowd_wave"
	if mutator_count > 0 and pattern in ["slide_tape", "arrow_stack"]:
		return "mutator_warning_crowd"
	if chunk in ["split_coin", "coin_snake"] or pattern == "coin_lane":
		return "side_vendor"
	if chunk in ["low_arch", "tight_dash"] or pattern == "slide_tape":
		return "streamer_booth"
	if chunk in ["hurdle_hall", "double_gate"] or pattern == "jump_beacon":
		return "drone_cam"
	if stage_position >= WORLD_STAGE_COUNT - 3 or world_id >= 6:
		return "checkpoint_fans"
	return str(ROUTE_CROWD_SIDE_PROP_FAMILIES[_wrap_index(stage_id + world_id * 3 + abs(chunk.hash()), ROUTE_CROWD_SIDE_PROP_FAMILIES.size())])


func _route_crowd_side_prop_color(family: String, palette: Dictionary) -> Color:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	match family:
		"streamer_booth":
			return Color("ff5fd2").lerp(lane, 0.25)
		"drone_cam":
			return lane.lightened(0.10)
		"side_vendor":
			return Color("ffc857").lerp(accent, 0.25)
		"checkpoint_fans":
			return trim
		"mutator_warning_crowd":
			return Color("ff6b57").lerp(trim, 0.12)
		_:
			return accent


func _draw_world_landmark_runway(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var profile := _route_landmark_profile(stage)
	var family := str(profile.get("family", "holo_arcade"))
	var tier := clampi(int(profile.get("tier", 1)), 1, 6)
	var gate_count := maxi(MIN_MEME_LANDMARK_GATES, int(profile.get("gate_count", MIN_MEME_LANDMARK_GATES)))
	var side_modules := clampi(int(profile.get("side_modules", 6)), 4, 12)
	var atlas_seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var family_colors: Array[Color] = [lane, accent, trim, Color("ff6b57"), Color("b8ff65"), Color("ffc857")]
	var primary: Color = family_colors[_wrap_index(int(profile.get("color_slot", 0)), family_colors.size())]
	var secondary := accent if family != "coin_carnival" else trim
	var road_rect := Rect2(72.0, 610.0, 936.0, 1220.0)
	PremiumCanvas.draw_radial_glow(self, Vector2(540.0, 738.0), 420.0, Color(primary.r, primary.g, primary.b, 0.035 + float(tier) * 0.008), 6)
	for side in range(2):
		for module in range(side_modules):
			var depth := float(module) / maxf(float(side_modules - 1), 1.0)
			var y := lerpf(716.0, 1708.0, depth) + sin(ambient_phase * 1.1 + float(module + side * 3)) * 8.0
			var size := lerpf(42.0, 96.0, depth)
			var x := road_rect.position.x - size * 0.70 if side == 0 else road_rect.end.x - size * 0.30
			x += sin(ambient_phase * 0.7 + float(module * 5 + side)) * 5.0
			var module_rect := Rect2(x, y, size * 0.92, size * 0.78)
			_draw_route_landmark_side_module(module_rect, family, primary, secondary, trim, atlas_seed + module * 19 + side * 41, side, tier, depth)
	for gate in range(gate_count):
		var depth := fposmod(progress_ratio * (0.42 + float(tier) * 0.035) + ambient_phase * 0.030 + float(gate) / float(gate_count), 1.0)
		var eased := pow(depth, 1.48)
		var center_y := lerpf(648.0, 1742.0, eased)
		var width := lerpf(218.0, 850.0, eased)
		var height := lerpf(42.0, 162.0, eased)
		var alpha := lerpf(0.045, 0.25, eased) + float(tier) * 0.012
		_draw_route_landmark_gate(Vector2(540.0, center_y), width, height, alpha, family, primary, secondary, trim, atlas_seed + gate * 23, gate, tier)
	_draw_finish_tunnel_rings(stage, profile, palette, progress_ratio)


func _draw_route_crowd_side_props(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var profile := _route_crowd_side_prop_profile(stage)
	var family := str(profile.get("family", "crowd_wave"))
	var prop_count := clampi(int(profile.get("prop_count", MIN_MEME_ROUTE_CROWD_PROPS)), MIN_MEME_ROUTE_CROWD_PROPS, 24)
	var spectator_count := clampi(int(profile.get("spectator_count", 10)), 8, 36)
	var sign_count := clampi(int(profile.get("sign_count", 3)), 2, 8)
	var tier := clampi(int(profile.get("tier", 1)), 1, 8)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _route_crowd_side_prop_color(family, palette)
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var road_rect := Rect2(72.0, 610.0, 936.0, 1220.0)
	for prop in range(prop_count):
		var side := prop % 2
		var depth := float(prop / 2) / maxf(float(ceil(float(prop_count) / 2.0) - 1.0), 1.0)
		var motion := fposmod(progress_ratio * 0.24 + ambient_phase * 0.018 + float(prop) * 0.071, 1.0)
		var eased := clampf(pow(fposmod(depth + motion * 0.18, 1.0), 1.22), 0.0, 1.0)
		var y := lerpf(705.0, 1740.0, eased) + sin(ambient_phase * 1.4 + prop) * (4.0 + eased * 7.0)
		var size := lerpf(24.0, 86.0, eased)
		var side_sign := -1.0 if side == 0 else 1.0
		var edge_x := road_rect.position.x - size * 0.84 if side == 0 else road_rect.end.x - size * 0.16
		var x := edge_x + side_sign * sin(ambient_phase * 0.9 + float(seed + prop)) * 6.0
		var rect := Rect2(x, y, size * 0.92, size * 0.74)
		var alpha := 0.08 + eased * 0.20 + float(tier) * 0.006
		draw_rect(Rect2(rect.position + Vector2(4.0 * side_sign, 7.0), rect.size), Color(0.0, 0.0, 0.0, 0.13 + eased * 0.06))
		match family:
			"streamer_booth":
				draw_rect(rect, Color("10141f", 0.32 + eased * 0.18))
				draw_rect(rect, Color(primary.r, primary.g, primary.b, alpha), false, 2.0 + eased * 1.8)
				draw_circle(rect.position + Vector2(rect.size.x * 0.35, rect.size.y * 0.40), 4.0 + eased * 8.0, Color(primary.r, primary.g, primary.b, 0.16 + eased * 0.14))
				draw_rect(Rect2(rect.position.x + rect.size.x * 0.52, rect.position.y + rect.size.y * 0.22, rect.size.x * 0.30, rect.size.y * 0.34), Color(trim.r, trim.g, trim.b, 0.12 + eased * 0.12))
			"drone_cam":
				var drone_center := rect.get_center() + Vector2(0.0, -size * 0.22)
				draw_circle(drone_center, 5.0 + eased * 8.0, Color(primary.r, primary.g, primary.b, 0.18 + eased * 0.16))
				for rotor in range(4):
					var angle := float(rotor) * PI * 0.5 + ambient_phase * 2.0
					var arm := Vector2(cos(angle), sin(angle)) * (8.0 + eased * 18.0)
					draw_line(drone_center, drone_center + arm, Color(lane.r, lane.g, lane.b, 0.15 + eased * 0.12), 2.0 + eased)
				draw_line(drone_center, drone_center + Vector2(side_sign * 22.0, 24.0 + eased * 20.0), Color(primary.r, primary.g, primary.b, 0.12 + eased * 0.10), 2.0)
			"side_vendor":
				draw_rect(rect, Color(primary.r, primary.g, primary.b, alpha))
				draw_rect(Rect2(rect.position.x, rect.position.y - rect.size.y * 0.18, rect.size.x, rect.size.y * 0.22), Color(trim.r, trim.g, trim.b, 0.16 + eased * 0.15))
				for item in range(3):
					PremiumCanvas.draw_premium_coin(self, rect.position + Vector2(rect.size.x * (0.22 + float(item) * 0.22), rect.size.y * 0.48), 3.0 + eased * 6.0, Color(trim.r, trim.g, trim.b, 0.34), Color(1.0, 1.0, 1.0, 0.24), ambient_phase + item)
			"checkpoint_fans":
				draw_rect(rect, Color("10141f", 0.30 + eased * 0.14))
				for fan in range(3):
					var head := rect.position + Vector2(rect.size.x * (0.22 + float(fan) * 0.24), rect.size.y * 0.38 + sin(ambient_phase * 2.0 + fan + prop) * 3.0)
					draw_circle(head, 3.0 + eased * 6.0, Color(primary.r, primary.g, primary.b, 0.24 + eased * 0.14))
					draw_rect(Rect2(head.x - 3.0 - eased * 2.0, head.y + 6.0, 6.0 + eased * 4.0, 8.0 + eased * 8.0), Color(accent.r, accent.g, accent.b, 0.12 + eased * 0.10))
			"mutator_warning_crowd":
				draw_rect(rect, Color("ff6b57", alpha))
				draw_rect(rect, Color("10141f", 0.24), false, 1.8 + eased)
				draw_line(rect.position + Vector2(6.0, 6.0), rect.end - Vector2(6.0, 6.0), Color(trim.r, trim.g, trim.b, 0.18 + eased * 0.14), 2.0 + eased)
				draw_line(Vector2(rect.position.x + 6.0, rect.end.y - 6.0), Vector2(rect.end.x - 6.0, rect.position.y + 6.0), Color(lane.r, lane.g, lane.b, 0.12 + eased * 0.10), 1.8 + eased)
			_:
				draw_rect(rect, Color("10141f", 0.24 + eased * 0.12))
				for fan in range(4):
					var wave_y := rect.position.y + rect.size.y * (0.32 + float(fan % 2) * 0.22) + sin(ambient_phase * 2.2 + fan + prop) * 3.0
					var fan_x := rect.position.x + rect.size.x * (0.18 + float(fan) * 0.18)
					draw_circle(Vector2(fan_x, wave_y), 3.0 + eased * 5.0, Color(primary.r, primary.g, primary.b, 0.20 + eased * 0.12))
		if production_atlas != null and prop % 3 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(seed + prop * 13, 120),
				Rect2(rect.position.x + rect.size.x * 0.24, rect.position.y + rect.size.y * 0.12, rect.size.x * 0.46, rect.size.y * 0.48),
				Color(1.0, 1.0, 1.0, 0.10 + eased * 0.18)
			)
	for sign in range(sign_count):
		var side := sign % 2
		var ratio := float(sign) / maxf(float(sign_count - 1), 1.0)
		var y := lerpf(694.0, 1628.0, ratio) + sin(ambient_phase + sign) * 8.0
		var width := lerpf(72.0, 156.0, ratio)
		var x := road_rect.position.x - width - 18.0 if side == 0 else road_rect.end.x + 18.0
		var sign_rect := Rect2(x, y, width, 34.0 + ratio * 34.0)
		PremiumCanvas.draw_holo_billboard(self, sign_rect, Color("10141f", 0.32 + ratio * 0.18), primary, trim, ambient_phase + seed + sign, 2)
		draw_line(sign_rect.position + Vector2(12.0, sign_rect.size.y * 0.35), sign_rect.position + Vector2(sign_rect.size.x - 14.0, sign_rect.size.y * 0.35), Color(primary.r, primary.g, primary.b, 0.14 + ratio * 0.18), 3.0)
		draw_line(sign_rect.position + Vector2(14.0, sign_rect.size.y * 0.64), sign_rect.position + Vector2(sign_rect.size.x * 0.64, sign_rect.size.y * 0.64), Color(trim.r, trim.g, trim.b, 0.12 + ratio * 0.16), 2.0)
		if family == "checkpoint_fans" or sign == sign_count - 1:
			PremiumCanvas.draw_star_sparkle(self, sign_rect.position + Vector2(sign_rect.size.x * (0.74 if side == 0 else 0.24), 10.0), 6.0 + ratio * 9.0, Color(trim.r, trim.g, trim.b, 0.18 + ratio * 0.16), ambient_phase + sign, 4)
	for spectator in range(spectator_count):
		var side := spectator % 2
		var side_sign := -1.0 if side == 0 else 1.0
		var row := int(spectator / 2)
		var ratio := float(row) / maxf(float(ceil(float(spectator_count) / 2.0) - 1.0), 1.0)
		var y := lerpf(760.0, 1768.0, ratio) + sin(ambient_phase * 2.0 + spectator) * (3.0 + ratio * 4.0)
		var x := (road_rect.position.x - 18.0 - ratio * 38.0) if side == 0 else (road_rect.end.x + 18.0 + ratio * 38.0)
		var radius := 2.4 + ratio * 5.4
		var spectator_color := primary if spectator % 3 != 0 else trim
		draw_circle(Vector2(x, y), radius, Color(spectator_color.r, spectator_color.g, spectator_color.b, 0.13 + ratio * 0.16))
		if spectator % 5 == 0:
			draw_line(Vector2(x, y + radius), Vector2(x + side_sign * (8.0 + ratio * 10.0), y + radius + 10.0 + ratio * 8.0), Color(accent.r, accent.g, accent.b, 0.10 + ratio * 0.10), 2.0)


func _draw_route_landmark_side_module(rect: Rect2, family: String, primary: Color, secondary: Color, trim: Color, seed: int, side: int, tier: int, depth: float) -> void:
	var alpha := 0.08 + depth * 0.18 + float(tier) * 0.008
	draw_rect(Rect2(rect.position + Vector2(4.0, 8.0), rect.size), Color(0.0, 0.0, 0.0, 0.16 + depth * 0.08))
	draw_rect(rect, Color(0.05, 0.07, 0.12, 0.36 + depth * 0.18))
	draw_rect(rect, Color(primary.r, primary.g, primary.b, alpha), false, 2.0 + depth * 2.0)
	match family:
		"coin_carnival":
			for coin in range(3):
				PremiumCanvas.draw_premium_coin(self, rect.position + Vector2(18.0 + float(coin) * rect.size.x * 0.24, rect.size.y * 0.42 + sin(ambient_phase + coin + seed) * 4.0), 5.0 + depth * 7.0, Color(trim.r, trim.g, trim.b, 0.42), Color(1.0, 1.0, 1.0, 0.30), ambient_phase + coin)
		"slide_terminal":
			for rail in range(3):
				draw_line(rect.position + Vector2(8.0, 14.0 + float(rail) * rect.size.y * 0.23), rect.position + Vector2(rect.size.x - 8.0, 8.0 + float(rail) * rect.size.y * 0.23), Color(secondary.r, secondary.g, secondary.b, 0.18 + depth * 0.12), 2.0 + depth * 1.6)
		"jump_signal":
			for arc in range(2):
				draw_arc(rect.get_center(), rect.size.x * (0.24 + float(arc) * 0.14), -PI * 0.92, PI * 0.12, 18, Color(secondary.r, secondary.g, secondary.b, 0.16 + depth * 0.12), 2.0)
		"blockade_stack":
			for slab in range(3):
				var slab_rect := Rect2(rect.position.x + 8.0 + float(slab) * rect.size.x * 0.24, rect.position.y + 10.0 + float(slab % 2) * 8.0, rect.size.x * 0.18, rect.size.y - 18.0)
				draw_rect(slab_rect, Color("ff6b57", 0.14 + depth * 0.12))
				draw_rect(slab_rect, Color("10141f", 0.22), false, 1.6)
		"royal_finish":
			PremiumCanvas.draw_star_sparkle(self, rect.get_center(), 9.0 + depth * 13.0, Color(trim.r, trim.g, trim.b, 0.22 + depth * 0.12), ambient_phase + seed, 5)
			draw_rect(Rect2(rect.position.x + rect.size.x * 0.28, rect.position.y + 8.0, rect.size.x * 0.44, rect.size.y - 16.0), Color(trim.r, trim.g, trim.b, 0.09 + depth * 0.12), false, 2.0)
		_:
			PremiumCanvas.draw_holo_billboard(self, rect.grow(-4.0), Color("10141f", 0.36), primary, trim, ambient_phase + seed, 2)
	if production_atlas != null:
		var atlas_rect := Rect2(rect.position.x + rect.size.x * (0.18 if side == 0 else 0.34), rect.position.y + rect.size.y * 0.16, rect.size.x * 0.40, rect.size.y * 0.52)
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(seed, 120), atlas_rect, Color(1.0, 1.0, 1.0, 0.12 + depth * 0.22))


func _draw_route_landmark_gate(center: Vector2, width: float, height: float, alpha: float, family: String, primary: Color, secondary: Color, trim: Color, seed: int, gate_index: int, tier: int) -> void:
	var left := center + Vector2(-width * 0.5, -height * 0.18)
	var right := center + Vector2(width * 0.5, -height * 0.18)
	var bottom_left := left + Vector2(-width * 0.035, height)
	var bottom_right := right + Vector2(width * 0.035, height)
	var gate_color := primary if gate_index % 2 == 0 else secondary
	PremiumCanvas.draw_radial_glow(self, center + Vector2(0.0, height * 0.36), width * 0.34, Color(gate_color.r, gate_color.g, gate_color.b, alpha * 0.28), 4)
	draw_line(left, bottom_left, Color(gate_color.r, gate_color.g, gate_color.b, alpha), 4.0 + float(tier) * 0.55)
	draw_line(right, bottom_right, Color(gate_color.r, gate_color.g, gate_color.b, alpha), 4.0 + float(tier) * 0.55)
	draw_line(left, right, Color(gate_color.r, gate_color.g, gate_color.b, alpha * 0.86), 3.6 + float(tier) * 0.48)
	draw_line(left + Vector2(0.0, height * 0.34), right + Vector2(0.0, height * 0.16), Color(trim.r, trim.g, trim.b, alpha * 0.44), 2.0 + float(tier) * 0.24)
	match family:
		"coin_carnival":
			for coin in range(4):
				var ratio := float(coin) / 3.0
				PremiumCanvas.draw_premium_coin(self, left.lerp(right, ratio) + Vector2(0.0, -10.0 + sin(ambient_phase * 2.0 + coin + seed) * 5.0), 4.0 + width * 0.014, Color(trim.r, trim.g, trim.b, alpha * 2.1), Color(1.0, 1.0, 1.0, alpha * 1.2), ambient_phase + coin)
		"slide_terminal":
			for stripe in range(3):
				var y_offset := height * (0.28 + float(stripe) * 0.18)
				draw_line(left + Vector2(width * 0.12, y_offset), right + Vector2(-width * 0.12, y_offset - height * 0.08), Color(secondary.r, secondary.g, secondary.b, alpha * 0.46), 2.4)
		"jump_signal":
			for arc in range(2):
				draw_arc(center + Vector2(0.0, height * 0.12), width * (0.16 + float(arc) * 0.08), -PI * 0.86, -PI * 0.14, 22, Color(secondary.r, secondary.g, secondary.b, alpha * (0.48 - float(arc) * 0.10)), 2.2)
		"blockade_stack":
			for block in range(4):
				var block_rect := Rect2(lerpf(left.x, right.x, float(block) / 4.0), center.y + height * 0.22 + float(block % 2) * 6.0, width * 0.10, height * 0.20)
				draw_rect(block_rect, Color("ff6b57", alpha * 0.44))
				draw_rect(block_rect, Color("10141f", alpha * 0.62), false, 1.4)
		"royal_finish":
			for spark in range(3):
				PremiumCanvas.draw_star_sparkle(self, center + Vector2(-width * 0.24 + float(spark) * width * 0.24, -height * 0.30 + sin(ambient_phase + spark) * 5.0), 7.0 + float(tier), Color(trim.r, trim.g, trim.b, alpha * 0.95), ambient_phase + seed + spark, 5)
		_:
			var panel_rect := Rect2(center.x - width * 0.16, center.y - height * 0.45, width * 0.32, height * 0.22)
			PremiumCanvas.draw_holo_billboard(self, panel_rect, Color("10141f", alpha * 0.9), gate_color, trim, ambient_phase + seed, 2)
	if production_atlas != null and gate_index % 2 == 0:
		var badge_size := clampf(width * 0.09, 26.0, 78.0)
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(seed + gate_index * 13, 120), Rect2(center.x - badge_size * 0.5, center.y - height * 0.56, badge_size, badge_size), Color(1.0, 1.0, 1.0, alpha * 1.35))


func _draw_finish_tunnel_rings(stage: Dictionary, profile: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	var family := str(profile.get("family", "holo_arcade"))
	var tier := clampi(int(profile.get("tier", 1)), 1, 6)
	var finish_bias := float(profile.get("finish_bias", 0.3))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var tunnel_color := trim if family == "royal_finish" or progress_ratio > 0.72 else lane
	var tunnel_push := clampf(progress_ratio + finish_bias, 0.0, 1.0)
	for ring in range(6):
		var ratio := clampf(float(ring) / 5.0 * 0.62 + tunnel_push * 0.46, 0.0, 1.0)
		var y := lerpf(700.0, 1566.0, pow(ratio, 1.22))
		var width := lerpf(260.0, 790.0, ratio)
		var height := lerpf(56.0, 186.0, ratio)
		var alpha := (0.045 + ratio * 0.16 + float(tier) * 0.012) * (0.72 + progress_ratio * 0.48)
		var left := Vector2(540.0 - width * 0.5, y)
		var right := Vector2(540.0 + width * 0.5, y)
		draw_line(left, left + Vector2(-width * 0.025, height), Color(tunnel_color.r, tunnel_color.g, tunnel_color.b, alpha), 4.0 + ratio * 4.0)
		draw_line(right, right + Vector2(width * 0.025, height), Color(tunnel_color.r, tunnel_color.g, tunnel_color.b, alpha), 4.0 + ratio * 4.0)
		draw_line(left, right, Color(tunnel_color.r, tunnel_color.g, tunnel_color.b, alpha * 0.88), 3.2 + ratio * 4.0)
		draw_line(left + Vector2(width * 0.18, height * 0.40), right + Vector2(-width * 0.18, height * 0.28), Color(accent.r, accent.g, accent.b, alpha * 0.36), 2.2)
		for pip in range(mini(6, tier + 1)):
			var pip_x := lerpf(left.x + width * 0.18, right.x - width * 0.18, float(pip) / maxf(float(mini(6, tier + 1) - 1), 1.0))
			draw_circle(Vector2(pip_x, y - 10.0 + sin(ambient_phase * 2.0 + pip + ring) * 3.0), 3.5 + ratio * 3.5, Color(trim.r, trim.g, trim.b, alpha * 0.95))
	if production_atlas != null:
		var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
		var badge_rect := Rect2(478.0, 682.0 + sin(ambient_phase * 1.3) * 5.0, 124.0, 78.0)
		PremiumCanvas.draw_holo_billboard(self, badge_rect, Color("10141f", 0.46), tunnel_color, trim, ambient_phase + seed, 3)
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(seed + tier * 17, 120), badge_rect.grow(-18.0), Color(1.0, 1.0, 1.0, 0.30 + progress_ratio * 0.16))


func _finish_celebration_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "confetti_cannon",
			"tier": 1,
			"reward_nodes": MIN_MEME_FINISH_REWARD_NODES,
			"trail_nodes": 7,
			"banner_count": 4,
			"mutator_count": 0,
			"world_reward_focus": false,
			"seed": 0,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var world_id := int(stage.get("world_id", 1))
	var stage_position := _wrap_index(stage_id - 1, WORLD_STAGE_COUNT) + 1
	var mutator_count := 0
	var raw_mutators = stage.get("mutators", [])
	if raw_mutators is Array:
		mutator_count = raw_mutators.size()
	var pressure := _route_pressure_level(stage)
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var family := _finish_celebration_family(stage, stage_position, pressure, mutator_count)
	var tier := clampi(int(ceil(float(world_id) / 1.5)) + int(ceil(float(pressure) / 3.0)), 1, 6)
	var world_reward_focus := stage_position >= WORLD_STAGE_COUNT - 1
	var reward_nodes := MIN_MEME_FINISH_REWARD_NODES + tier + mutator_count
	if str(stage.get("chunk_profile", "")) == "split_coin":
		reward_nodes += 2
	if world_reward_focus:
		reward_nodes += 2
	var trail_nodes := 6 + pressure + mutator_count + int(world_id % 3)
	var banner_count := 3 + intensity + (1 if world_reward_focus else 0)
	var seed: int = abs(("%s|%s|%s" % [stage.get("theme_id", ""), stage.get("chunk_profile", ""), stage.get("setpiece_pattern_id", "")]).hash()) + stage_id * 31 + world_id * 47
	return {
		"family": family,
		"tier": tier,
		"reward_nodes": reward_nodes,
		"trail_nodes": trail_nodes,
		"banner_count": banner_count,
		"mutator_count": mutator_count,
		"world_reward_focus": world_reward_focus,
		"seed": seed,
		"reward_skin": str(_world_reward(world_id).get("skin", "starter_runner")),
	}


func _finish_celebration_family(stage: Dictionary, stage_position: int, pressure: int, mutator_count: int) -> String:
	if stage_position >= WORLD_STAGE_COUNT - 1:
		return "world_reward_float"
	if str(stage.get("chunk_profile", "")) == "split_coin":
		return "coin_parade"
	if pressure >= 5 or str(stage.get("chunk_profile", "")) in ["tight_dash", "double_gate"]:
		return "perfect_route_carpet"
	if mutator_count > 0 or _has_mutator_in(stage, "low_gravity") or _has_mutator_in(stage, "jump_disabled") or _has_mutator_in(stage, "single_lane_only"):
		return "mutator_fireworks"
	if stage_position >= WORLD_STAGE_COUNT - 4 or str(stage.get("setpiece_pattern_id", "")) == "finish_gate":
		return "holo_podium"
	return "confetti_cannon"


func _draw_finish_celebration_trail(stage: Dictionary, palette: Dictionary, progress_ratio: float) -> void:
	if stage.is_empty():
		return
	var profile := _finish_celebration_profile(stage)
	var family := str(profile.get("family", "confetti_cannon"))
	var tier := clampi(int(profile.get("tier", 1)), 1, 6)
	var reward_nodes := maxi(MIN_MEME_FINISH_REWARD_NODES, int(profile.get("reward_nodes", MIN_MEME_FINISH_REWARD_NODES)))
	var trail_nodes := maxi(6, int(profile.get("trail_nodes", 7)))
	var banner_count := maxi(3, int(profile.get("banner_count", 4)))
	var seed := int(profile.get("seed", int(stage.get("stage_id", 1))))
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var celebration_colors: Array[Color] = [trim, accent, lane, Color("ff6b57"), Color("ff5fd2"), Color("b8ff65")]
	var primary: Color = celebration_colors[_wrap_index(seed + tier, celebration_colors.size())]
	var visibility := clampf(0.24 + progress_ratio * 0.72 + float(tier) * 0.035, 0.24, 0.98)
	_draw_finish_celebration_backdrop(family, primary, accent, trim, progress_ratio, tier, visibility)
	for node in range(trail_nodes):
		var depth := fposmod(progress_ratio * 0.52 + ambient_phase * 0.022 + float(node) / float(trail_nodes), 1.0)
		var eased := pow(depth, 1.36)
		var lane_index := _wrap_index(seed + node * 3, lane_positions.size())
		var x: float = float(lane_positions[lane_index]) + sin(ambient_phase * 1.6 + float(seed + node)) * (14.0 + eased * 22.0)
		var y := lerpf(760.0, 1724.0, eased)
		var size := lerpf(18.0, 66.0, eased)
		var alpha := (0.12 + eased * 0.28) * visibility
		var node_color := celebration_colors[_wrap_index(seed + node + int(floor(depth * 10.0)), celebration_colors.size())]
		if family == "coin_parade":
			PremiumCanvas.draw_premium_coin(self, Vector2(x, y), size * 0.24, Color(trim.r, trim.g, trim.b, alpha * 1.7), Color(1.0, 1.0, 1.0, alpha), ambient_phase + node)
		else:
			PremiumCanvas.draw_radial_glow(self, Vector2(x, y), size, Color(node_color.r, node_color.g, node_color.b, alpha * 0.45), 4)
			draw_circle(Vector2(x, y), size * 0.15, Color(node_color.r, node_color.g, node_color.b, alpha))
			draw_circle(Vector2(x, y), size * 0.23, Color(trim.r, trim.g, trim.b, alpha * 0.42), false, 2.0)
		if production_atlas != null and node < reward_nodes:
			var badge_size := clampf(size * 0.66, 18.0, 54.0)
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(seed + node * 17 + tier * 11, 120),
				Rect2(x - badge_size * 0.5, y - badge_size * 0.5, badge_size, badge_size),
				Color(1.0, 1.0, 1.0, alpha * 0.90)
			)
	for banner in range(banner_count):
		var depth := float(banner) / maxf(float(banner_count - 1), 1.0)
		var x := lerpf(138.0, 824.0, fposmod(depth + float(seed % 13) * 0.017, 1.0))
		var y := 586.0 + sin(ambient_phase * 1.1 + float(banner)) * 8.0 + depth * 58.0
		var rect := Rect2(x, y, 118.0 + depth * 60.0, 46.0 + depth * 22.0)
		_draw_finish_celebration_banner(rect, family, primary, accent, trim, seed + banner * 29, banner, tier, visibility)


func _draw_finish_celebration_backdrop(family: String, primary: Color, accent: Color, trim: Color, progress_ratio: float, tier: int, visibility: float) -> void:
	var alpha := visibility * (0.05 + progress_ratio * 0.08)
	match family:
		"perfect_route_carpet":
			var carpet := Rect2(238.0, 694.0, 604.0, 1048.0)
			for stripe in range(7):
				var stripe_x := carpet.position.x + float(stripe) * carpet.size.x / 7.0
				draw_line(Vector2(stripe_x, carpet.position.y), Vector2(stripe_x + 44.0, carpet.end.y), Color(primary.r, primary.g, primary.b, alpha * (0.55 + float(stripe % 2) * 0.25)), 5.0)
		"mutator_fireworks":
			for firework in range(7):
				var center := Vector2(144.0 + float(firework) * 132.0, 610.0 + sin(ambient_phase + firework) * 22.0)
				PremiumCanvas.draw_comic_burst(self, center, 12.0 + float(tier) * 2.0, 48.0 + float(tier) * 6.0, Color(primary.r, primary.g, primary.b, alpha * 2.1), 10, ambient_phase + firework)
		"holo_podium", "world_reward_float":
			for podium in range(3):
				var podium_boost := 24.0 if podium == 1 else 0.0
				var podium_rect := Rect2(374.0 + float(podium) * 94.0, 664.0 - podium_boost, 72.0, 54.0 + podium_boost)
				draw_rect(podium_rect, Color(primary.r, primary.g, primary.b, alpha * 1.4))
				draw_rect(podium_rect, Color(trim.r, trim.g, trim.b, alpha * 1.8), false, 2.0)
		"coin_parade":
			for coin in range(10):
				var center := Vector2(104.0 + float(coin) * 96.0, 640.0 + sin(ambient_phase * 1.4 + coin) * 18.0)
				PremiumCanvas.draw_premium_coin(self, center, 7.0 + float(tier), Color(trim.r, trim.g, trim.b, alpha * 2.6), Color(1.0, 1.0, 1.0, alpha * 1.4), ambient_phase + coin)
		_:
			for confetti in range(22):
				var x := 74.0 + float((confetti * 83 + tier * 31) % 920)
				var y := 596.0 + fposmod(ambient_phase * 42.0 + float(confetti * 37), 440.0)
				draw_rect(Rect2(x, y, 8.0 + float(confetti % 3) * 3.0, 4.0), Color(primary.r, primary.g, primary.b, alpha * 2.2))
				if confetti % 2 == 0:
					draw_rect(Rect2(x + 10.0, y + 8.0, 6.0, 4.0), Color(accent.r, accent.g, accent.b, alpha * 1.7))


func _draw_finish_celebration_banner(rect: Rect2, family: String, primary: Color, accent: Color, trim: Color, seed: int, banner: int, tier: int, visibility: float) -> void:
	draw_rect(Rect2(rect.position + Vector2(4.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.12 * visibility))
	PremiumCanvas.draw_holo_billboard(self, rect, Color("10141f", 0.34 + visibility * 0.22), primary, trim, ambient_phase + seed, 3)
	match family:
		"world_reward_float":
			PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(rect.size.x - 18.0, 14.0), 11.0 + float(tier), Color(trim.r, trim.g, trim.b, 0.22 * visibility), ambient_phase + seed, 5)
			draw_rect(Rect2(rect.position.x + 16.0, rect.position.y + rect.size.y - 13.0, rect.size.x - 32.0, 5.0), Color(accent.r, accent.g, accent.b, 0.22 * visibility))
		"mutator_fireworks":
			for spark in range(3):
				draw_line(rect.get_center(), rect.get_center() + Vector2(cos(float(spark) * TAU / 3.0), sin(float(spark) * TAU / 3.0)) * (22.0 + float(tier) * 3.0), Color(accent.r, accent.g, accent.b, 0.18 * visibility), 2.0)
		"perfect_route_carpet":
			for pip in range(mini(6, tier + 1)):
				draw_rect(Rect2(rect.position.x + 14.0 + float(pip) * 15.0, rect.position.y + 14.0, 10.0, 6.0), Color(trim.r, trim.g, trim.b, 0.22 * visibility))
		"coin_parade":
			for coin in range(3):
				PremiumCanvas.draw_premium_coin(self, rect.position + Vector2(20.0 + float(coin) * 24.0, rect.size.y * 0.52), 5.0 + float(tier) * 0.7, Color(trim.r, trim.g, trim.b, 0.42 * visibility), Color(1.0, 1.0, 1.0, 0.22 * visibility), ambient_phase + coin)
		_:
			PremiumCanvas.draw_star_sparkle(self, rect.get_center(), 8.0 + float(tier), Color(primary.r, primary.g, primary.b, 0.24 * visibility), ambient_phase + banner, 4)
	if production_atlas != null:
		var badge_rect := Rect2(rect.position.x + rect.size.x - 44.0, rect.position.y + 8.0, 32.0, 32.0)
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(seed + banner * 11, 120), badge_rect, Color(1.0, 1.0, 1.0, 0.22 + visibility * 0.16))


func _draw_finish_card_gallery(palette: Dictionary) -> void:
	var cards := _saved_string_array("unlocked_finish_cards")
	if cards.is_empty():
		return
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var card_count: int = mini(cards.size(), 5)
	for index in range(card_count):
		var card_id := str(cards[cards.size() - 1 - index])
		var world_id := _finish_card_world(card_id)
		var rect := Rect2(58.0 + float(index) * 188.0, 260.0 + sin(ambient_phase * 1.1 + index) * 4.0, 132.0, 184.0)
		var tier_color := accent
		if card_id.contains("perfect_route"):
			tier_color = Color("ffc857")
		elif card_id.contains("triple_star"):
			tier_color = Color("b8ff65")
		elif card_id.contains("route_hit"):
			tier_color = trim
		draw_rect(Rect2(rect.position + Vector2(7.0, 9.0), rect.size), Color(0.0, 0.0, 0.0, 0.16))
		draw_rect(rect, Color(0.06, 0.08, 0.12, 0.62))
		draw_rect(rect, Color(tier_color.r, tier_color.g, tier_color.b, 0.44), false, 3.0)
		PremiumCanvas.draw_radial_glow(self, rect.get_center(), 70.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.10), 4)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(world_id * 19 + index * 11) % 120,
			rect.grow(-20.0),
			Color(1.0, 1.0, 1.0, 0.36)
		)
		for star in range(clampi(world_id % 4 + 1, 1, 4)):
			PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(24.0 + float(star) * 24.0, 28.0), 8.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.32), ambient_phase + star, 4)
		draw_rect(Rect2(rect.position.x + 18.0, rect.end.y - 36.0, rect.size.x - 36.0, 7.0), Color(tier_color.r, tier_color.g, tier_color.b, 0.30))
		draw_rect(Rect2(rect.position.x + 28.0, rect.end.y - 20.0, rect.size.x - 56.0, 5.0), Color(1.0, 1.0, 1.0, 0.18))


func _draw_coach_milestone_ribbon(palette: Dictionary) -> void:
	var milestones := _saved_string_array("coach_milestones")
	if milestones.is_empty():
		return
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	for index in range(mini(milestones.size(), 5)):
		var milestone := str(milestones[milestones.size() - 1 - index])
		var seed: int = abs(milestone.hash())
		var rect := Rect2(760.0, 520.0 + float(index) * 68.0, 204.0, 46.0)
		var fill := accent if index % 2 == 0 else trim
		draw_rect(Rect2(rect.position + Vector2(5.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.15))
		draw_rect(rect, Color(0.05, 0.07, 0.12, 0.58))
		draw_rect(rect, Color(fill.r, fill.g, fill.b, 0.32), false, 2.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(seed + index * 17) % 120,
			Rect2(rect.position.x + 10.0, rect.position.y + 5.0, 36.0, 36.0),
			Color(1.0, 1.0, 1.0, 0.36)
		)
		for pip in range(3):
			var pip_x := rect.position.x + 62.0 + float(pip) * 42.0
			draw_circle(Vector2(pip_x, rect.position.y + 23.0), 5.0, Color(fill.r, fill.g, fill.b, 0.22 + float(pip) * 0.08))
		PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(182.0, 14.0), 8.0, Color(1.0, 1.0, 1.0, 0.20), ambient_phase + index, 4)


func _draw_coach_note_cards(palette: Dictionary) -> void:
	var notes := _saved_string_array("coach_notes")
	if notes.is_empty():
		return
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	for index in range(mini(notes.size(), 4)):
		var note_id := str(notes[notes.size() - 1 - index])
		var seed: int = abs(note_id.hash())
		var rect := Rect2(128.0 + float(index) * 198.0, 468.0, 158.0, 54.0)
		var fill := trim if index % 2 == 0 else accent
		draw_rect(Rect2(rect.position + Vector2(5.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.13))
		draw_rect(rect, Color(0.05, 0.07, 0.12, 0.54))
		draw_rect(rect, Color(fill.r, fill.g, fill.b, 0.26), false, 2.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(seed + index * 31) % 120,
			Rect2(rect.position.x + 10.0, rect.position.y + 8.0, 38.0, 38.0),
			Color(1.0, 1.0, 1.0, 0.32)
		)
		draw_line(rect.position + Vector2(62.0, 22.0), rect.position + Vector2(132.0, 22.0), Color(fill.r, fill.g, fill.b, 0.22), 4.0)
		draw_line(rect.position + Vector2(62.0, 36.0), rect.position + Vector2(118.0, 36.0), Color(1.0, 1.0, 1.0, 0.14), 3.0)


func _draw_story_arc_card(stage: Dictionary, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var chapter_index: int = int(stage.get("story_chapter_index", 1))
	var seed: int = int(stage.get("story_card_icon_seed", chapter_index * 97))
	var rect := Rect2(340.0, 548.0, 360.0, 74.0)
	draw_rect(Rect2(rect.position + Vector2(6.0, 8.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rect, Color(0.05, 0.07, 0.12, 0.58))
	draw_rect(rect, Color(accent.r, accent.g, accent.b, 0.26), false, 2.0)
	PremiumCanvas.draw_radial_glow(self, rect.position + Vector2(48.0, 38.0), 58.0, Color(trim.r, trim.g, trim.b, 0.10), 4)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 120,
		Rect2(rect.position.x + 12.0, rect.position.y + 10.0, 54.0, 54.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for pip in range(6):
		var filled := pip < clampi(chapter_index % 7, 1, 6)
		var fill := trim if pip % 2 == 0 else accent
		draw_rect(Rect2(rect.position.x + 86.0 + float(pip) * 38.0, rect.position.y + 22.0, 24.0, 10.0), Color(fill.r, fill.g, fill.b, 0.30 if filled else 0.10))
		draw_rect(Rect2(rect.position.x + 86.0 + float(pip) * 38.0, rect.position.y + 44.0, 30.0, 6.0), Color(1.0, 1.0, 1.0, 0.08 + float(pip % 3) * 0.03))
	PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(330.0, 18.0), 9.0, Color(trim.r, trim.g, trim.b, 0.22), ambient_phase + chapter_index, 4)


func _draw_mastery_contract_card(stage: Dictionary, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var difficulty: int = clampi(int(stage.get("mastery_difficulty", 2)), 1, 6)
	var slots: int = clampi(int(stage.get("mastery_meter_slots", 5)), 4, 6)
	var seed: int = int(stage.get("mastery_icon_seed", int(stage.get("stage_id", 1)) * 31))
	var pattern: String = str(stage.get("mastery_pattern_id", "token_spine"))
	var rect := Rect2(722.0, 548.0, 286.0, 74.0)
	draw_rect(Rect2(rect.position + Vector2(6.0, 8.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rect, Color(0.05, 0.07, 0.12, 0.58))
	draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.30), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 120,
		Rect2(rect.position.x + 12.0, rect.position.y + 10.0, 54.0, 54.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for meter in range(slots):
		var filled := meter < difficulty
		var x := rect.position.x + 86.0 + float(meter) * 30.0
		draw_rect(Rect2(x, rect.position.y + 22.0, 20.0, 12.0), Color(accent.r, accent.g, accent.b, 0.34 if filled else 0.10))
		draw_rect(Rect2(x, rect.position.y + 46.0, 24.0, 6.0), Color(trim.r, trim.g, trim.b, 0.18 + float(meter % 2) * 0.04))
		if pattern == "near_miss_gate" and filled:
			draw_line(Vector2(x + 2.0, rect.position.y + 16.0), Vector2(x + 2.0, rect.position.y + 40.0), Color(trim.r, trim.g, trim.b, 0.25), 2.0)
			draw_line(Vector2(x + 18.0, rect.position.y + 16.0), Vector2(x + 18.0, rect.position.y + 40.0), Color(trim.r, trim.g, trim.b, 0.25), 2.0)
		elif pattern == "star_route" and filled:
			PremiumCanvas.draw_star_sparkle(self, Vector2(x + 10.0, rect.position.y + 17.0), 5.5, Color(trim.r, trim.g, trim.b, 0.22), ambient_phase + meter, 4)
	if pattern == "token_spine":
		for token in range(4):
			draw_circle(rect.position + Vector2(220.0 + float(token) * 12.0, 38.0 + sin(ambient_phase + token) * 2.0), 4.5, Color(trim.r, trim.g, trim.b, 0.22))


func _draw_progression_map_strip(stage: Dictionary, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var lane: Color = palette.get("lane", Color("b8ff65"))
	var progress_value: float = clampf(float(stage.get("progression_arc_progress", 0.0)), 0.0, 1.0)
	var seed: int = int(stage.get("progression_node_seed", int(stage.get("stage_id", 1)) * 47))
	var tier: int = clampi(int(stage.get("progression_node_tier", 1)), 1, 6)
	var pattern: String = str(stage.get("progression_pattern_id", "lane_ladder"))
	var rect := Rect2(72.0, 632.0, 664.0, 42.0)
	draw_rect(Rect2(rect.position + Vector2(5.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.13))
	draw_rect(rect, Color(0.05, 0.07, 0.12, 0.50))
	draw_rect(rect, Color(lane.r, lane.g, lane.b, 0.22), false, 2.0)
	draw_line(rect.position + Vector2(22.0, 21.0), rect.position + Vector2(rect.size.x - 22.0, 21.0), Color(accent.r, accent.g, accent.b, 0.18), 4.0)
	for node in range(8):
		var ratio := float(node) / 7.0
		var node_center := rect.position + Vector2(22.0 + ratio * (rect.size.x - 44.0), 21.0)
		var reached := ratio <= progress_value
		draw_circle(node_center, 5.5 + float((seed + node) % 3), Color(trim.r, trim.g, trim.b, 0.34 if reached else 0.10))
		if pattern == "token_path" and reached:
			draw_circle(node_center + Vector2(0.0, -10.0), 3.5, Color(lane.r, lane.g, lane.b, 0.22))
		elif pattern == "finish_gate" and reached:
			draw_line(node_center + Vector2(-5.0, -10.0), node_center + Vector2(-5.0, 10.0), Color(trim.r, trim.g, trim.b, 0.18), 2.0)
			draw_line(node_center + Vector2(5.0, -10.0), node_center + Vector2(5.0, 10.0), Color(trim.r, trim.g, trim.b, 0.18), 2.0)
	var active_x := rect.position.x + 22.0 + progress_value * (rect.size.x - 44.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 120,
		Rect2(active_x - 16.0, rect.position.y + 5.0, 32.0, 32.0),
		Color(1.0, 1.0, 1.0, 0.28 + float(tier) * 0.02)
	)


func _draw_store_showcase_marker(stage: Dictionary, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var slot: int = int(stage.get("store_showcase_slot", 1))
	var priority: int = int(stage.get("store_showcase_priority", 0))
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	var rect := Rect2(72.0, 548.0, 246.0, 74.0)
	draw_rect(Rect2(rect.position + Vector2(6.0, 8.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rect, Color(0.05, 0.07, 0.12, 0.58))
	var border_alpha := 0.42 if priority > 0 else 0.28
	draw_rect(rect, Color(trim.r, trim.g, trim.b, border_alpha), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		(int(stage.get("stage_id", 1)) * 17 + slot * 29) % 120,
		Rect2(rect.position.x + 14.0, rect.position.y + 12.0, 50.0, 50.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for pip in range(5):
		var filled := pip < slot
		var center := rect.position + Vector2(86.0 + float(pip) * 28.0, 38.0)
		draw_circle(center, 7.0, Color(accent.r, accent.g, accent.b, 0.36 if filled else 0.12))
	if priority > 0:
		PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(222.0, 18.0), 8.0, Color(trim.r, trim.g, trim.b, 0.24), ambient_phase, 4)


func _show_menu() -> void:
	mode = "menu"
	progress = 0.0
	stage_time = 0.0
	slide_timer = 0.0
	jump_offset = 0.0
	jump_velocity = 0.0
	collected_tokens = 0
	near_miss_timer = 0.0
	near_miss_chain = 0
	route_tempo_timer = 0.0
	route_tempo_kind = "run"
	route_tempo_points = 0
	route_pressure_peak = 0
	surface_audio_timer = 0.0
	weather_audio_timer = 0.0
	obstacles.clear()
	stage_selector.visible = true
	primary_button.visible = true
	retry_button.visible = false
	_set_touch_controls_visible(false)
	if stage_selector.get_item_count() == 0:
		preview_stage = {}
		preview_entities = []
	else:
		_update_preview_stage()
	_apply_locale()
	_sync_music()
	queue_redraw()


func _start_stage(stage_id: int) -> void:
	active_stage = library.get_stage(stage_id)
	if active_stage.is_empty():
		return
	current_stage_id = stage_id
	result_state = ""
	SaveBus.set_value("last_stage", stage_id)
	progress = 0.0
	stage_time = 0.0
	player_lane = LANE_LOCK_INDEX
	jump_offset = 0.0
	jump_velocity = 0.0
	slide_timer = 0.0
	collected_tokens = 0
	near_miss_timer = 0.0
	near_miss_chain = 0
	route_tempo_timer = 0.0
	route_tempo_kind = "run"
	route_tempo_points = 0
	route_pressure_peak = 0
	surface_audio_timer = 0.0
	weather_audio_timer = 0.36
	obstacles = _build_entities(active_stage)
	mode = "play"
	stage_selector.visible = false
	primary_button.visible = false
	retry_button.visible = true
	_set_touch_controls_visible(true)
	_apply_locale()
	_sync_music()
	_play_stage_start_stinger(active_stage)
	queue_redraw()


func _play_stage_start_stinger(stage: Dictionary) -> void:
	if stage.is_empty():
		return
	var cue_name := str(stage.get("stage_start_stinger", ""))
	if cue_name.is_empty():
		return
	_play_sfx(cue_name)


func _build_entities(stage: Dictionary) -> Array:
	var built: Array = []
	var distance: float = 52.0
	var spacing: float = 42.0 + (1.0 - float(stage.get("obstacle_density", 0.3))) * 52.0
	var objective: float = _objective_distance(stage)
	var profile := str(stage.get("chunk_profile", "intro_lane"))
	var serial := 0

	while distance < objective - 20.0:
		match profile:
			"hurdle_hall":
				_append_entity(built, "hurdle", distance, (serial + int(stage.get("stage_id", 1))) % 3)
				if serial % 2 == 0:
					_append_entity(built, "coin", distance + 10.0, (serial + 1) % 3)
			"double_gate":
				var safe_lane := (serial + int(stage.get("stage_id", 1))) % 3
				for lane_index in range(3):
					if lane_index == safe_lane:
						_append_entity(built, "coin", distance + 9.0, lane_index)
					else:
						_append_entity(built, "blocker", distance, lane_index)
			"low_arch":
				var arch_lane := LANE_LOCK_INDEX if _has_mutator_in(stage, "single_lane_only") else (serial + 1) % 3
				_append_entity(built, "arch", distance, arch_lane)
				_append_entity(built, "coin", distance + 12.0, arch_lane)
			"split_coin":
				var lead_lane := (serial + int(stage.get("stage_id", 1))) % 3
				_append_coin_trail(built, distance, lead_lane)
				if not _has_mutator_in(stage, "jump_disabled") and serial % 2 == 0:
					_append_entity(built, "hurdle", distance + 16.0, lead_lane)
			"tight_dash":
				var obstacle_lane := (serial + int(stage.get("stage_id", 1))) % 3
				_append_entity(built, "hurdle", distance, obstacle_lane)
				_append_entity(built, "coin", distance + 10.0, (obstacle_lane + 1) % 3)
				_append_entity(built, "arch", distance + spacing * 0.45, (obstacle_lane + 2) % 3)
			_:
				var intro_lane := (serial + int(stage.get("stage_id", 1))) % 3
				_append_entity(built, "hurdle", distance, intro_lane)
				if serial % 2 == 0:
					_append_entity(built, "coin", distance + 12.0, (intro_lane + 1) % 3)

		distance += spacing
		serial += 1

	if _has_mutator_in(stage, "single_lane_only"):
		for index in range(built.size()):
			var entity: Dictionary = built[index]
			entity["lane"] = LANE_LOCK_INDEX
			if str(entity.get("type", "")) == "blocker":
				entity["type"] = "arch"
			built[index] = entity

	if _has_mutator_in(stage, "jump_disabled"):
		for index in range(built.size()):
			var entity: Dictionary = built[index]
			if str(entity.get("type", "")) == "hurdle":
				entity["type"] = "coin"
			built[index] = entity

	_apply_entity_route_metadata(built, stage)
	return built


func _append_coin_trail(target: Array, distance: float, lead_lane: int) -> void:
	_append_entity(target, "coin", distance, lead_lane)
	_append_entity(target, "coin", distance + 8.0, (lead_lane + 1) % 3)
	_append_entity(target, "coin", distance + 16.0, (lead_lane + 2) % 3)


func _append_entity(target: Array, entity_type: String, distance: float, lane: int) -> void:
	target.append(
		{
			"type": entity_type,
			"distance": distance,
			"lane": lane,
			"claimed": false,
		}
	)


func _apply_entity_route_metadata(target: Array, stage: Dictionary) -> void:
	var pressure := _route_pressure_level(stage)
	for index in range(target.size()):
		var entity: Dictionary = target[index]
		entity["route_family"] = _entity_route_family(stage, entity)
		entity["danger_level"] = _entity_danger_level(stage, entity, pressure)
		entity["reward_tier"] = _entity_reward_tier(stage, entity)
		entity["animation_family"] = _entity_animation_family(stage, entity)
		entity["variant_cell"] = _entity_variant_cell(stage, entity, index)
		entity["silhouette_tier"] = _entity_silhouette_tier(stage, entity)
		var prop_rig := _entity_prop_rig_profile(stage, entity, index)
		entity["prop_rig_family"] = str(prop_rig.get("family", "jump_pad_rig"))
		entity["prop_rig_nodes"] = int(prop_rig.get("node_count", MIN_MEME_OBSTACLE_PROP_RIG_NODES))
		entity["prop_rig_badges"] = int(prop_rig.get("badge_count", 1))
		entity["prop_rig_atlas_seed"] = int(prop_rig.get("atlas_seed", 0))
		entity["prop_rig_tier"] = int(prop_rig.get("tier", 1))
		target[index] = entity


func _route_pressure_level(stage: Dictionary) -> int:
	if stage.is_empty():
		return 1
	var pressure := 1 + int(round(float(stage.get("obstacle_density", 0.3)) * 3.0))
	pressure += int(ceil(float(stage.get("setpiece_intensity", 2)) / 3.0))
	match str(stage.get("chunk_profile", "intro_lane")):
		"double_gate", "tight_dash":
			pressure += 2
		"hurdle_hall", "low_arch":
			pressure += 1
		"split_coin":
			pressure += 1
	if _has_mutator_in(stage, "single_lane_only"):
		pressure += 1
	if _has_mutator_in(stage, "jump_disabled"):
		pressure += 1
	if _has_mutator_in(stage, "low_gravity"):
		pressure += 1
	return clampi(pressure, 1, 6)


func _entity_route_family(stage: Dictionary, entity: Dictionary) -> String:
	match str(entity.get("type", "")):
		"coin":
			return "reward"
		"arch":
			return "slide"
		"hurdle":
			return "jump"
		"blocker":
			return "block"
		_:
			return str(stage.get("chunk_profile", "read"))


func _entity_animation_family(stage: Dictionary, entity: Dictionary) -> String:
	var entity_type := str(entity.get("type", ""))
	if entity_type == "coin":
		if str(stage.get("chunk_profile", "")) == "split_coin":
			return "reward_snake"
		return "reward"
	if entity_type == "arch":
		return "slide_gate"
	if entity_type == "hurdle":
		if _has_mutator_in(stage, "low_gravity"):
			return "jump_float"
		return "jump_gate"
	if entity_type == "blocker":
		return "block_wall"
	return "read"


func _entity_danger_level(stage: Dictionary, entity: Dictionary, route_pressure: int = 1) -> int:
	var entity_type := str(entity.get("type", ""))
	var danger := route_pressure
	match entity_type:
		"coin":
			danger = max(1, route_pressure - 2)
		"blocker":
			danger += 2
		"arch", "hurdle":
			danger += 1
	var lane_index: int = clampi(int(entity.get("lane", LANE_LOCK_INDEX)), 0, 2)
	if lane_index == LANE_LOCK_INDEX and entity_type != "coin":
		danger += 1
	if _has_mutator_in(stage, "single_lane_only") and entity_type != "coin":
		danger += 1
	if _has_mutator_in(stage, "jump_disabled") and entity_type == "coin":
		danger = max(1, danger - 1)
	return clampi(danger, 1, 6)


func _entity_reward_tier(stage: Dictionary, entity: Dictionary) -> int:
	if str(entity.get("type", "")) != "coin":
		return 0
	var tier := 1 + int(floor(float(stage.get("world_id", 1)) / 2.0))
	if str(stage.get("chunk_profile", "")) == "split_coin":
		tier += 1
	if _has_mutator_in(stage, "double_score"):
		tier += 1
	return clampi(tier, 1, 6)


func _entity_silhouette_tier(stage: Dictionary, entity: Dictionary) -> int:
	var tier := int(entity.get("danger_level", _route_pressure_level(stage)))
	if str(entity.get("type", "")) == "coin":
		tier = int(entity.get("reward_tier", _entity_reward_tier(stage, entity)))
	return clampi(tier, 1, 6)


func _entity_prop_rig_profile(stage: Dictionary, entity: Dictionary, serial_index: int) -> Dictionary:
	var family := _entity_prop_rig_family(stage, entity)
	var world_id := int(stage.get("world_id", 1))
	var danger := int(entity.get("danger_level", _entity_danger_level(stage, entity, _route_pressure_level(stage))))
	var reward_tier := int(entity.get("reward_tier", _entity_reward_tier(stage, entity)))
	var mutator_count := _stage_mutator_count(stage)
	var tier := clampi(maxi(danger, reward_tier) + int(ceil(float(world_id) / 3.0)), 1, 8)
	var badge_count := clampi(1 + tier / 2 + (1 if mutator_count > 0 else 0), 1, 6)
	var node_count := clampi(MIN_MEME_OBSTACLE_PROP_RIG_NODES + tier + (2 if mutator_count > 0 else 0), MIN_MEME_OBSTACLE_PROP_RIG_NODES, 18)
	var atlas_seed := int(stage.get("stage_id", current_stage_id)) * 31 + world_id * 43 + serial_index * 17 + int(entity.get("lane", LANE_LOCK_INDEX)) * 7
	return {
		"family": family,
		"node_count": node_count,
		"badge_count": badge_count,
		"atlas_seed": _wrap_index(atlas_seed, 120),
		"tier": tier,
		"mutator_count": mutator_count,
		"world_id": world_id,
	}


func _entity_prop_rig_family(stage: Dictionary, entity: Dictionary) -> String:
	var entity_type := str(entity.get("type", "hurdle"))
	var world_id := int(stage.get("world_id", 1))
	var mutator_count := _stage_mutator_count(stage)
	var danger := int(entity.get("danger_level", _entity_danger_level(stage, entity, _route_pressure_level(stage))))
	if world_id >= 5 and entity_type == "coin":
		return "world_billboard_rig"
	if mutator_count > 0 and entity_type == "hurdle" and danger >= 4:
		return "mutator_warning_rig"
	match entity_type:
		"coin":
			return "coin_billboard"
		"arch":
			return "slide_gate_rig"
		"hurdle":
			return "jump_pad_rig"
		"blocker":
			return "blocker_wall_rig"
		_:
			return "world_billboard_rig"


func _entity_variant_cell(stage: Dictionary, entity: Dictionary, serial_index: int) -> int:
	var family := _entity_route_family(stage, entity)
	var atlas_range: Array = ENTITY_ATLAS_RANGES.get(family, ENTITY_ATLAS_RANGES.get("read", [48, 24]))
	var start := int(atlas_range[0])
	var count: int = maxi(1, int(atlas_range[1]))
	var seed := int(stage.get("stage_id", current_stage_id)) * 29
	seed += serial_index * 17
	seed += int(entity.get("lane", LANE_LOCK_INDEX)) * 7
	seed += int(round(float(entity.get("distance", 0.0)))) * 3
	seed += int(stage.get("world_id", 1)) * 11
	return start + _wrap_index(seed, count)


func _entity_animated_cell(entity: Dictionary) -> int:
	var family := str(entity.get("route_family", "read"))
	var atlas_range: Array = ENTITY_ATLAS_RANGES.get(family, ENTITY_ATLAS_RANGES.get("read", [48, 24]))
	var start := int(atlas_range[0])
	var count: int = maxi(1, int(atlas_range[1]))
	var base := int(entity.get("variant_cell", start))
	var danger := clampi(int(entity.get("danger_level", 1)), 1, 6)
	var frame := int(fposmod(ambient_phase * (2.4 + float(danger) * 0.28) + float(entity.get("distance", 0.0)) * 0.037, 3.0))
	return start + _wrap_index(base - start + frame, count)


func _wrap_index(value: int, count: int) -> int:
	if count <= 0:
		return 0
	var wrapped := value % count
	if wrapped < 0:
		wrapped += count
	return wrapped


func _entity_family_color(family: String, palette: Dictionary) -> Color:
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	match family:
		"reward":
			return trim
		"slide":
			return lane
		"jump":
			return Color("ffc857")
		"block":
			return Color("ff5fd2")
		_:
			return accent


func _update_player_input(delta: float) -> void:
	if _has_mutator("single_lane_only"):
		player_lane = LANE_LOCK_INDEX
	else:
		if Input.is_action_just_pressed("ui_left"):
			player_lane = max(player_lane - 1, 0)
		if Input.is_action_just_pressed("ui_right"):
			player_lane = min(player_lane + 1, 2)

	if Input.is_action_just_pressed("ui_accept"):
		_try_jump_action()

	if Input.is_action_just_pressed("ui_down"):
		_try_slide_action()

	if slide_timer > 0.0:
		slide_timer = maxf(slide_timer - delta, 0.0)
	_refresh_touch_controls()


func _try_jump_action() -> bool:
	var can_jump := mode == "play" and not _has_mutator("jump_disabled") and jump_offset == 0.0 and not _is_sliding()
	if not can_jump:
		return false
	jump_velocity = -880.0 if _has_mutator("low_gravity") else -980.0
	_pulse_haptic(16)
	_play_sfx("dash_jump")
	_trigger_flash(Color("57e3ff"), 0.06)
	_refresh_touch_controls()
	return true


func _try_slide_action() -> bool:
	if mode != "play" or jump_offset != 0.0:
		return false
	slide_timer = SLIDE_DURATION
	_pulse_haptic(12)
	_trigger_flash(Color("f5f7fc"), 0.03)
	_refresh_touch_controls()
	return true


func _update_player_motion(delta: float) -> void:
	var gravity: float = 1650.0 if _has_mutator("low_gravity") else 2550.0
	jump_velocity += gravity * delta
	jump_offset += jump_velocity * delta
	if jump_offset > 0.0:
		jump_offset = 0.0
		jump_velocity = 0.0


func _process_entities() -> void:
	for index in range(obstacles.size()):
		var entity: Dictionary = obstacles[index]
		if bool(entity.get("claimed", false)):
			continue
		if int(entity.get("lane", -1)) != player_lane:
			continue
		var relative_distance: float = absf(float(entity.get("distance", 0.0)) - progress)
		if relative_distance >= 6.0:
			continue

		match str(entity.get("type", "hurdle")):
			"coin":
				var lane_index := int(entity.get("lane", player_lane))
				var coin_y := PLAYER_BASE_Y - (float(entity.get("distance", 0.0)) - progress) * PLAYER_DRAW_SCALE
				route_pickup_pos = Vector2(lane_positions[lane_index], coin_y - 42.0)
				route_pickup_timer = 0.64
				route_pickup_count = collected_tokens + 1
				entity["claimed"] = true
				collected_tokens += 1
				obstacles[index] = entity
				_add_route_tempo_points(entity, "coin", max(1, int(entity.get("reward_tier", 1))))
				_pulse_haptic(10)
				_play_sfx("dash_coin")
				_start_cinematic_pulse("coin", Color("ffc857"), 0.48)
				_trigger_flash(Color("ffc857"), 0.08)
			"arch":
				if not _is_sliding():
					_fail_stage()
					return
				entity["claimed"] = true
				obstacles[index] = entity
				_trigger_route_near_miss(entity, "arch")
			"hurdle":
				if jump_offset > -84.0:
					_fail_stage()
					return
				entity["claimed"] = true
				obstacles[index] = entity
				_trigger_route_near_miss(entity, "hurdle")
			_:
				_fail_stage()
				return


func _trigger_route_near_miss(entity: Dictionary, kind: String) -> void:
	var lane_index: int = clampi(int(entity.get("lane", player_lane)), 0, lane_positions.size() - 1)
	var entity_y: float = PLAYER_BASE_Y - (float(entity.get("distance", 0.0)) - progress) * PLAYER_DRAW_SCALE
	near_miss_pos = Vector2(float(lane_positions[lane_index]), entity_y - 76.0)
	near_miss_kind = kind
	near_miss_chain = mini(near_miss_chain + 1, 6)
	near_miss_timer = 0.58
	var danger := clampi(int(entity.get("danger_level", _route_pressure_level(active_stage))), 1, 6)
	_add_route_tempo_points(entity, kind, 5 + danger * 3 + near_miss_chain * 2)
	_pulse_haptic(18 + near_miss_chain * 2)
	_play_sfx("dash_near_miss")
	_play_sfx("dash_contact_deform")
	_trigger_flash(Color("57e3ff") if kind == "arch" else Color("ffc857"), 0.05)


func _add_route_tempo_points(entity: Dictionary, kind: String, points: int) -> void:
	if points <= 0:
		return
	var lane_index: int = clampi(int(entity.get("lane", player_lane)), 0, lane_positions.size() - 1)
	var entity_y: float = PLAYER_BASE_Y - (float(entity.get("distance", 0.0)) - progress) * PLAYER_DRAW_SCALE
	route_tempo_pos = Vector2(float(lane_positions[lane_index]), entity_y - 86.0)
	route_tempo_kind = kind
	route_tempo_points += points * _score_multiplier()
	route_tempo_timer = 0.72 if kind != "coin" else 0.42
	route_pressure_peak = maxi(route_pressure_peak, clampi(int(entity.get("danger_level", _route_pressure_level(active_stage))), 1, 6))


func _win_stage() -> void:
	var stars := _calculate_stars(stage_time, active_stage.get("star_time_goals", []))
	var token_reward := collected_tokens * 4 * _score_multiplier()
	var route_bonus := _route_bonus_awarded(active_stage, collected_tokens)
	var tempo_reward := _route_tempo_reward()
	var reward := int(active_stage.get("coin_reward", 25)) + token_reward + route_bonus + tempo_reward
	SaveBus.set_value("coins", int(SaveBus.get_value("coins", 0)) + reward)
	_store_stage_result(current_stage_id, stars, stage_time)
	var finish_card: String = _unlock_finish_card(active_stage, stars, collected_tokens, route_bonus)
	_unlock_meme_coach_milestones(active_stage, stars, collected_tokens, route_bonus)
	var next_note: String = _record_meme_coach_note(active_stage, true, stars, collected_tokens, route_bonus)
	var unlocked_rewards := _claim_completed_world_rewards()
	SaveBus.bump_to_stage(min(current_stage_id + 1, library.stage_count()))
	if unlocked_rewards.is_empty():
		menu_notice_key = "meme.result.win"
		menu_notice_params = {
			"time": _format_time(stage_time),
			"stars": stars,
			"tokens": collected_tokens,
			"reward": reward,
			"tempo": route_tempo_points,
			"route_result": _route_result_text(active_stage, collected_tokens),
			"score": _run_score(),
			"card": finish_card,
			"next": next_note,
		}
		result_state = "win"
	else:
		var reward_info: Dictionary = unlocked_rewards[0]
		menu_notice_key = "meme.result.world_reward"
		menu_notice_params = {
			"time": _format_time(stage_time),
			"world": int(reward_info.get("world_id", active_stage.get("world_id", 1))),
			"reward": reward,
			"tempo": route_tempo_points,
			"skin": _reward_skin_name(str(reward_info.get("skin", ""))),
			"emote": _reward_emote_name(str(reward_info.get("emote", ""))),
			"next": next_note,
		}
		result_state = "world_reward"
	result_pulse = 1.0
	_start_cinematic_pulse("reward" if result_state == "world_reward" else "win", Color("b8ff65"), 1.0)
	_pulse_haptic(44, true)
	_play_sfx("dash_world_event" if result_state == "world_reward" else "dash_clear")
	_trigger_flash(Color("b8ff65"), 0.18)
	_refresh_stage_selector(min(current_stage_id + 1, library.stage_count()))
	_show_menu()


func _fail_stage() -> void:
	var next_note: String = _record_meme_coach_note(active_stage, false, 0, collected_tokens, 0)
	menu_notice_key = "meme.result.fail"
	menu_notice_params = {
		"progress": int(progress),
		"goal": int(_objective_distance(active_stage)),
		"route_goal": _route_target_text(active_stage),
		"score": _run_score(),
		"tempo": route_tempo_points,
		"next": next_note,
	}
	result_state = "fail"
	result_pulse = 1.0
	_start_cinematic_pulse("fail", Color("ff6b57"), 1.0)
	_pulse_haptic(70, true)
	_play_sfx("dash_contact_deform")
	_play_sfx("dash_fail")
	_trigger_flash(Color("ff6b57"), 0.2)
	_refresh_stage_selector(current_stage_id)
	_show_menu()


func _refresh_stage_selector(preferred_stage_id: int = -1) -> void:
	suppress_selector_sfx = true
	stage_selector.clear()
	var unlocked := int(SaveBus.get_value("highest_stage", 1))
	var progression_key := "progression_node_label_tr" if LocaleBus.get_locale() == "tr" else "progression_node_label_en"
	for stage in library.stage_list():
		var stage_id := int(stage.get("stage_id", 1))
		if stage_id > unlocked:
			break
		var best_stars := _get_best_stars(stage_id)
		stage_selector.add_item(
			"%s | %s | %d/3 | %s | %s"
			% [
				stage.get("display_name", ""),
				_translate_chunk(stage.get("chunk_profile", "intro_lane")),
				best_stars,
				_selector_route_badge(stage),
				stage.get(progression_key, ""),
			],
			stage_id
		)

	var fallback_stage_id := preferred_stage_id
	if fallback_stage_id < 1:
		fallback_stage_id = int(SaveBus.get_value("last_stage", 1))
	_select_stage_selector_id(fallback_stage_id)
	_update_preview_stage()
	suppress_selector_sfx = false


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
		preview_stage = {}
		preview_entities = []
		preview_stage_id = 1
		return
	preview_stage_id = stage_selector.get_selected_id()
	preview_stage = library.get_stage(preview_stage_id)
	preview_entities = _build_entities(preview_stage)


func _on_primary_pressed() -> void:
	if stage_selector.get_item_count() == 0:
		return
	_play_sfx("ui_confirm")
	_start_stage(stage_selector.get_selected_id())


func _on_retry_pressed() -> void:
	_play_sfx("ui_confirm")
	_start_stage(current_stage_id)


func _on_stage_selector_changed(index: int) -> void:
	if index < 0:
		return
	preview_stage_id = stage_selector.get_item_id(index)
	preview_stage = library.get_stage(preview_stage_id)
	preview_entities = _build_entities(preview_stage)
	if not suppress_selector_sfx:
		_play_sfx("ui_select")
	if mode == "menu":
		_apply_locale()
		queue_redraw()


func _on_language_pressed() -> void:
	_play_sfx("ui_select")
	_pulse_haptic(10)
	LocaleBus.toggle_locale()


func _on_haptics_pressed() -> void:
	_set_haptics_enabled(not haptics_enabled)


func _on_motion_pressed() -> void:
	_set_motion_fx_enabled(not motion_fx_enabled)


func _on_touch_left_pressed() -> void:
	if mode != "play" or _has_mutator("single_lane_only"):
		return
	player_lane = max(player_lane - 1, 0)
	_pulse_haptic(10)
	_trigger_flash(Color("57e3ff"), 0.035)
	_refresh_touch_controls()


func _on_touch_right_pressed() -> void:
	if mode != "play" or _has_mutator("single_lane_only"):
		return
	player_lane = min(player_lane + 1, 2)
	_pulse_haptic(10)
	_trigger_flash(Color("57e3ff"), 0.035)
	_refresh_touch_controls()


func _on_touch_jump_pressed() -> void:
	_try_jump_action()


func _on_touch_slide_pressed() -> void:
	_try_slide_action()


func _on_locale_changed(_locale: String) -> void:
	_apply_locale()


func _apply_locale() -> void:
	primary_button.text = _t("common.button.start_stage")
	retry_button.text = _t("common.button.retry")
	language_button.text = _t(
		"common.language_toggle",
		{"locale": _t("common.locale.%s" % LocaleBus.get_locale())}
	)
	title_label.text = _t("meme.title")
	_refresh_stage_selector(preview_stage_id if mode == "menu" else current_stage_id)
	_apply_ui_theme(active_stage if mode == "play" else preview_stage)
	_refresh_feedback_buttons()
	_refresh_touch_controls()
	if mode == "play" and not active_stage.is_empty():
		_update_play_labels()
	else:
		_update_menu_labels()
	queue_redraw()


func _update_play_labels() -> void:
	var stars := _calculate_stars(stage_time, active_stage.get("star_time_goals", []))
	status_label.text = _t(
		"meme.status.play",
		{
			"stage": active_stage.get("display_name", "W1-01"),
			"time": _format_time(stage_time),
			"tokens": collected_tokens,
			"score": _run_score(),
			"tempo": route_tempo_points,
			"progress": int(progress),
			"goal": int(_objective_distance(active_stage)),
		}
	)
	info_label.text = _t(
		"meme.info.play",
		{
			"lesson": _lesson_text(active_stage),
			"mutators": _translate_mutators(active_stage.get("mutators", [])),
			"chunk": _translate_chunk(active_stage.get("chunk_profile", "intro_lane")),
			"route": _route_target_text(active_stage),
			"pressure": _route_pressure_level(active_stage),
			"reward": int(active_stage.get("coin_reward", 25)) + collected_tokens * 4 * _score_multiplier() + _route_bonus_awarded(active_stage, collected_tokens) + _route_tempo_reward(),
			"controls": _t(_current_controls_key()),
		}
	)
	info_label.text += "\n" + _stage_brief_text(active_stage)
	detail_label.text = _t(
		"meme.info.goals",
		{
			"goal_one": int(active_stage.get("star_time_goals", [0, 0, 0])[0]),
			"goal_two": int(active_stage.get("star_time_goals", [0, 0, 0])[1]),
			"goal_three": int(active_stage.get("star_time_goals", [0, 0, 0])[2]),
			"route_goal": _route_target_text(active_stage),
			"stars": stars,
			"best": _best_summary(current_stage_id),
		}
	)
	_update_result_card()


func _update_menu_labels() -> void:
	status_label.text = _t(
		"meme.menu.status",
		{
			"coins": int(SaveBus.get_value("coins", 0)),
			"cleared": _completed_world_count(),
			"total": int(library.config.get("world_count", 6)),
			"skins": _saved_string_array("unlocked_skins").size(),
			"emotes": _saved_string_array("unlocked_emotes").size(),
			"cards": _saved_string_array("unlocked_finish_cards").size(),
			"milestones": _saved_string_array("coach_milestones").size(),
		}
	)
	info_label.text = _t(menu_notice_key, menu_notice_params)
	if preview_stage.is_empty():
		detail_label.text = ""
	else:
		detail_label.text = _t(
			"meme.preview.detail",
			{
				"stage": preview_stage.get("display_name", "W1-01"),
				"slice": _t("meme.slice.%s" % ("vertical" if bool(preview_stage.get("vertical_slice", false)) else "campaign")),
				"lesson": _lesson_text(preview_stage),
				"chunk": _translate_chunk(preview_stage.get("chunk_profile", "intro_lane")),
				"mutators": _translate_mutators(preview_stage.get("mutators", [])),
				"route_goal": _route_target_text(preview_stage),
				"pressure": _route_pressure_level(preview_stage),
				"distance": int(_objective_distance(preview_stage)),
				"goal": int(preview_stage.get("target_duration_seconds", 50)),
				"best": _best_summary(int(preview_stage.get("stage_id", 1))),
			}
		)
		detail_label.text += "\n" + _preview_reward_line(preview_stage)
		detail_label.text += "\n" + _menu_loadout_line()
		detail_label.text += "\n" + _coach_milestone_line()
		detail_label.text += "\n" + _coach_note_line()
		detail_label.text += "\n" + _stage_brief_text(preview_stage)
	_update_result_card()


func _update_result_card() -> void:
	if mode == "play" or result_state == "":
		result_backdrop.visible = false
		result_panel.visible = false
		return

	var accent := Color("57e3ff")
	var title_key := "meme.result.fail_title"
	var hint_key := "meme.result.fail_hint"
	if result_state == "win":
		accent = Color("b8ff65")
		title_key = "meme.result.win_title"
		hint_key = "meme.result.win_hint"
	elif result_state == "world_reward":
		accent = Color("ffc857")
		title_key = "meme.result.world_reward_title"
		hint_key = "meme.result.world_reward_hint"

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
		panel_style.bg_color = Color(0.09, 0.12, 0.17, 0.95)
		result_panel.add_theme_stylebox_override("panel", panel_style)
	result_title_label.label_settings = _label_settings(30, accent)


func _apply_ui_theme(stage: Dictionary) -> void:
	var palette := _world_palette(stage)
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	title_label.label_settings = _label_settings(52, Color("f5f7fc"))
	status_label.label_settings = _label_settings(24, lane)
	info_label.label_settings = _label_settings(22, Color("f5f7fc"))
	detail_label.label_settings = _label_settings(20, Color("d0d7e6"))
	_style_button(stage_selector, Color("1d2735"), Color("f5f7fc"), lane)
	_style_button(primary_button, lane, Color("10141f"), accent)
	_style_button(retry_button, trim, Color("10141f"), Color("ff6b57"))
	_style_button(language_button, Color("1d2735"), Color("f5f7fc"), accent)
	_style_button(touch_left_button, Color("1d2735"), Color("f5f7fc"), lane)
	_style_button(touch_right_button, Color("1d2735"), Color("f5f7fc"), lane)
	_style_button(touch_jump_button, accent, Color("10141f"), lane)
	_style_button(touch_slide_button, trim, Color("10141f"), accent)
	_refresh_feedback_buttons()


func _play_sfx(cue_name: String) -> void:
	var stream = _sfx_stream(cue_name)
	if stream == null:
		return
	match cue_name:
		"ui_select", "ui_confirm", "ui_back":
			ui_sfx_player.stream = stream
			ui_sfx_player.play()
		"dash_jump", "dash_near_miss", "dash_world_event", "dash_surface_splash", "dash_weather_whoosh", "dash_contact_deform":
			action_sfx_player.stream = stream
			action_sfx_player.play()
		"dash_coin":
			pickup_sfx_player.stream = stream
			pickup_sfx_player.play()
		_:
			result_sfx_player.stream = stream
			result_sfx_player.play()


func _trigger_flash(color: Color, alpha: float) -> void:
	flash_color = color
	flash_alpha = maxf(flash_alpha, minf(alpha * _motion_fx_scale(), 0.09 if not motion_fx_enabled else 0.32))
	queue_redraw()


func _start_cinematic_pulse(kind: String, color: Color, strength: float) -> void:
	var scaled_strength := strength * _motion_fx_scale()
	if strength >= cinematic_pulse_timer:
		cinematic_pulse_kind = kind
		cinematic_pulse_color = color
	cinematic_pulse_timer = maxf(cinematic_pulse_timer, scaled_strength)
	match kind:
		"coin":
			_add_cinematic_shake(2.6)
		"fail":
			_add_cinematic_shake(9.0)
		"reward":
			_add_cinematic_shake(7.5)
		_:
			_add_cinematic_shake(6.0)
	queue_redraw()


func _add_cinematic_shake(amount: float) -> void:
	if not motion_fx_enabled:
		return
	cinematic_shake = maxf(cinematic_shake, amount)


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
		cinematic_shake = 0.0
		result_pulse = minf(result_pulse, 0.22)
		near_miss_timer = minf(near_miss_timer, 0.18)
		route_tempo_timer = minf(route_tempo_timer, 0.16)
	_refresh_feedback_buttons()
	queue_redraw()
	if with_feedback:
		_play_sfx("ui_select")
		_pulse_haptic(14)


func _refresh_feedback_buttons() -> void:
	if haptics_button == null or motion_button == null:
		return
	haptics_button.text = _t("meme.settings.haptics_on" if haptics_enabled else "meme.settings.haptics_off")
	motion_button.text = _t("meme.settings.motion_full" if motion_fx_enabled else "meme.settings.motion_reduced")
	var stage_ref := active_stage if mode == "play" else preview_stage
	var palette := _world_palette(stage_ref)
	var lane: Color = palette.get("lane", Color("57e3ff"))
	var accent: Color = palette.get("accent", Color("b8ff65"))
	_style_button(haptics_button, lane if haptics_enabled else Color("2d3544"), Color("10141f") if haptics_enabled else Color("f5f7fc"), accent)
	_style_button(motion_button, accent if motion_fx_enabled else Color("2d3544"), Color("10141f") if motion_fx_enabled else Color("f5f7fc"), lane)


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


func _cinematic_shake_offset() -> Vector2:
	if cinematic_shake <= 0.0:
		return Vector2.ZERO
	return Vector2(sin(ambient_phase * 51.0), cos(ambient_phase * 43.0)) * cinematic_shake


func _translate_mutators(mutators: Array) -> String:
	if mutators.is_empty():
		return _t("common.none")
	var translated: Array[String] = []
	for mutator in mutators:
		translated.append(_t("meme.mutator.%s" % str(mutator)))
	return ", ".join(translated)


func _translate_chunk(chunk_name: String) -> String:
	return _t("meme.chunk.%s" % chunk_name)


func _best_summary(stage_id: int) -> String:
	var best_stars := _get_best_stars(stage_id)
	var best_time := _get_best_time(stage_id)
	var best_tokens := _get_best_tokens(stage_id)
	if best_stars <= 0 or best_time <= 0.0:
		return _t("meme.best.none")
	return _t(
		"meme.best.value",
		{
			"stars": best_stars,
			"time": _format_time(best_time),
			"tokens": _t("meme.route.best", {"tokens": best_tokens}),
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


func _format_time(value: float) -> String:
	return "%.1f" % value


func _current_controls_key() -> String:
	if _has_mutator("jump_disabled"):
		return "meme.controls.jump_locked"
	if _has_mutator("single_lane_only"):
		return "meme.controls.single_lane"
	return "meme.controls.standard"


func _calculate_stars(elapsed: float, star_goals: Array) -> int:
	if star_goals.size() < 3:
		return 1
	var earned := 0
	for goal in star_goals:
		if elapsed <= float(goal):
			earned += 1
	return max(earned, 1)


func _score_multiplier() -> int:
	return 2 if _has_mutator("double_score") else 1


func _run_score() -> int:
	var base_score := int(progress) + collected_tokens * 120 * _score_multiplier()
	base_score += route_tempo_points * 14 + near_miss_chain * 80 + route_pressure_peak * 25
	if not active_stage.is_empty():
		base_score += _calculate_stars(stage_time, active_stage.get("star_time_goals", [])) * 180
	return base_score


func _store_stage_result(stage_id: int, stars: int, elapsed: float) -> void:
	var best_stars: Dictionary = _saved_dict("best_stars")
	var stage_key := str(stage_id)
	var previous_stars := int(best_stars.get(stage_key, 0))
	best_stars[stage_key] = max(previous_stars, stars)
	SaveBus.set_value("best_stars", best_stars)

	var best_times: Dictionary = _saved_dict("best_times")
	var previous_time := float(best_times.get(stage_key, 0.0))
	if previous_time <= 0.0 or elapsed < previous_time:
		best_times[stage_key] = elapsed
		SaveBus.set_value("best_times", best_times)

	var best_tokens: Dictionary = _saved_dict("best_tokens")
	var previous_tokens := int(best_tokens.get(stage_key, 0))
	best_tokens[stage_key] = max(previous_tokens, collected_tokens)
	SaveBus.set_value("best_tokens", best_tokens)


func _get_best_stars(stage_id: int) -> int:
	return int(_saved_dict("best_stars").get(str(stage_id), 0))


func _get_best_time(stage_id: int) -> float:
	return float(_saved_dict("best_times").get(str(stage_id), 0.0))


func _get_best_tokens(stage_id: int) -> int:
	return int(_saved_dict("best_tokens").get(str(stage_id), 0))


func _claim_completed_world_rewards() -> Array:
	var best_stars := _saved_dict("best_stars")
	var claimed_worlds := _saved_string_array("claimed_world_rewards")
	var unlocked_skins := _saved_string_array("unlocked_skins")
	var unlocked_emotes := _saved_string_array("unlocked_emotes")
	var unlocked_rewards: Array = []
	var changed := false

	for world_id in range(1, int(library.config.get("world_count", 6)) + 1):
		var world_key := str(world_id)
		if claimed_worlds.has(world_key):
			continue
		if not _is_world_complete(world_id, best_stars):
			continue
		var reward: Dictionary = _world_reward(world_id)
		claimed_worlds.append(world_key)
		if not unlocked_skins.has(str(reward.get("skin", ""))):
			unlocked_skins.append(str(reward.get("skin", "")))
		if not unlocked_emotes.has(str(reward.get("emote", ""))):
			unlocked_emotes.append(str(reward.get("emote", "")))
		unlocked_rewards.append(
			{
				"world_id": world_id,
				"skin": str(reward.get("skin", "")),
				"emote": str(reward.get("emote", "")),
			}
		)
		changed = true

	if changed:
		SaveBus.set_value("claimed_world_rewards", claimed_worlds)
		SaveBus.set_value("unlocked_skins", unlocked_skins)
		SaveBus.set_value("unlocked_emotes", unlocked_emotes)

	return unlocked_rewards


func _completed_world_count() -> int:
	var best_stars := _saved_dict("best_stars")
	var cleared := 0
	for world_id in range(1, int(library.config.get("world_count", 6)) + 1):
		if _is_world_complete(world_id, best_stars):
			cleared += 1
	return cleared


func _world_clear_count(world_id: int) -> int:
	var best_stars := _saved_dict("best_stars")
	var start_stage := (world_id - 1) * WORLD_STAGE_COUNT + 1
	var cleared := 0
	for stage_id in range(start_stage, start_stage + WORLD_STAGE_COUNT):
		if int(best_stars.get(str(stage_id), 0)) > 0:
			cleared += 1
	return cleared


func _is_world_complete(world_id: int, best_stars: Dictionary = {}) -> bool:
	var resolved_best_stars := best_stars
	if resolved_best_stars.is_empty():
		resolved_best_stars = _saved_dict("best_stars")
	var start_stage := (world_id - 1) * WORLD_STAGE_COUNT + 1
	for stage_id in range(start_stage, start_stage + WORLD_STAGE_COUNT):
		if int(resolved_best_stars.get(str(stage_id), 0)) <= 0:
			return false
	return true


func _preview_reward_line(stage: Dictionary) -> String:
	var world_id := int(stage.get("world_id", 1))
	var reward: Dictionary = _world_reward(world_id)
	if reward.is_empty():
		return ""
	var params := {
		"world": world_id,
		"cleared": _world_clear_count(world_id),
		"total": WORLD_STAGE_COUNT,
		"skin": _reward_skin_name(str(reward.get("skin", ""))),
		"emote": _reward_emote_name(str(reward.get("emote", ""))),
	}
	if _is_world_complete(world_id):
		return _t("meme.preview.reward_done", params)
	return _t("meme.preview.reward_progress", params)


func _menu_loadout_line() -> String:
	var active_skin := _latest_unlock_id("unlocked_skins", "starter_runner")
	var active_emote := _latest_unlock_id("unlocked_emotes", "starter_hype")
	var latest_card := _latest_finish_card_name()
	var next_world := _next_locked_world_id()
	if next_world <= 0:
		return _t(
			"meme.menu.loadout_complete",
			{
				"skin": _reward_skin_name(active_skin),
				"emote": _reward_emote_name(active_emote),
				"card": latest_card,
			}
		)
	var reward: Dictionary = _world_reward(next_world)
	return _t(
		"meme.menu.loadout",
		{
			"skin": _reward_skin_name(active_skin),
			"emote": _reward_emote_name(active_emote),
			"card": latest_card,
			"world": next_world,
			"next_skin": _reward_skin_name(str(reward.get("skin", "starter_runner"))),
			"next_emote": _reward_emote_name(str(reward.get("emote", "starter_hype"))),
		}
	)


func _latest_unlock_id(key: String, fallback: String) -> String:
	var values := _saved_string_array(key)
	if values.is_empty():
		return fallback
	return values[values.size() - 1]


func _unlock_meme_coach_milestones(stage: Dictionary, stars: int, tokens: int, route_bonus: int) -> void:
	_add_string_unlock("coach_milestones", "first_clean_run")
	if route_bonus > 0 or tokens >= int(stage.get("route_goal_tokens", 0)):
		_add_string_unlock("coach_milestones", "route_reader")
	if route_tempo_points >= 32:
		_add_string_unlock("coach_milestones", "tempo_reader")
	if stars >= 3:
		_add_string_unlock("coach_milestones", "triple_star_timing")
	if _saved_string_array("unlocked_finish_cards").size() >= 3:
		_add_string_unlock("coach_milestones", "card_collector")
	if _world_clear_count(int(stage.get("world_id", 1))) >= mini(WORLD_STAGE_COUNT, 5):
		_add_string_unlock("coach_milestones", "world_pace")


func _add_string_unlock(key: String, value: String) -> bool:
	var values := _saved_string_array(key)
	if values.has(value):
		return false
	values.append(value)
	SaveBus.set_value(key, values)
	return true


func _coach_milestone_line() -> String:
	var milestones := _saved_string_array("coach_milestones")
	if milestones.is_empty():
		return _t("meme.coach.none")
	var latest := str(milestones[milestones.size() - 1])
	return _t(
		"meme.coach.status",
		{
			"count": milestones.size(),
			"latest": _meme_coach_name(latest),
			"next": _meme_next_coach_goal(milestones),
		}
	)


func _meme_next_coach_goal(milestones: Array[String]) -> String:
	for id in ["route_reader", "tempo_reader", "triple_star_timing", "card_collector", "world_pace"]:
		if not milestones.has(id):
			return _meme_coach_name(id)
	return _t("meme.coach.next.complete")


func _meme_coach_name(id: String) -> String:
	return _t("meme.coach.%s" % id)


func _record_meme_coach_note(stage: Dictionary, won: bool, stars: int, tokens: int, route_bonus: int) -> String:
	var note_id := "timing_retry"
	if won:
		if stars < 3:
			note_id = "star_replay"
		elif route_tempo_points < 20 and _route_pressure_level(stage) >= 4:
			note_id = "tempo_chain"
		elif int(stage.get("route_goal_tokens", 0)) > 0 and route_bonus <= 0:
			note_id = "route_tokens"
		elif _saved_string_array("unlocked_finish_cards").size() < 5:
			note_id = "card_chase"
		else:
			note_id = "next_stage"
	elif tokens > 0:
		note_id = "token_line_retry"
	_push_limited_string("coach_notes", note_id, 8)
	return _meme_note_name(note_id)


func _push_limited_string(key: String, value: String, limit: int) -> void:
	var values := _saved_string_array(key)
	values.append(value)
	while values.size() > limit:
		values.remove_at(0)
	SaveBus.set_value(key, values)


func _coach_note_line() -> String:
	var notes := _saved_string_array("coach_notes")
	if notes.is_empty():
		return _t("meme.note.none")
	var latest := str(notes[notes.size() - 1])
	return _t("meme.note.status", {"count": notes.size(), "latest": _meme_note_name(latest)})


func _meme_note_name(id: String) -> String:
	return _t("meme.note.%s" % id)


func _unlock_finish_card(stage: Dictionary, stars: int, tokens: int, route_bonus: int) -> String:
	var tier := "clear"
	if stars >= 3 and route_bonus > 0:
		tier = "perfect_route"
	elif stars >= 3:
		tier = "triple_star"
	elif route_bonus > 0:
		tier = "route_hit"
	var world_id: int = int(stage.get("world_id", 1))
	var card_id := "w%s_%s" % [world_id, tier]
	var cards := _saved_string_array("unlocked_finish_cards")
	if not cards.has(card_id):
		cards.append(card_id)
		SaveBus.set_value("unlocked_finish_cards", cards)
	return _finish_card_label(card_id, world_id, stars, tokens)


func _latest_finish_card_name() -> String:
	var cards := _saved_string_array("unlocked_finish_cards")
	if cards.is_empty():
		return _t("meme.collection.card.none")
	var latest := str(cards[cards.size() - 1])
	return _finish_card_label(latest, _finish_card_world(latest), 0, 0)


func _finish_card_world(card_id: String) -> int:
	var parts := card_id.split("_")
	if parts.is_empty():
		return 1
	return max(1, int(str(parts[0]).trim_prefix("w")))


func _finish_card_label(card_id: String, world_id: int, stars: int, tokens: int) -> String:
	var tier := "clear"
	if card_id.contains("perfect_route"):
		tier = "perfect_route"
	elif card_id.contains("triple_star"):
		tier = "triple_star"
	elif card_id.contains("route_hit"):
		tier = "route_hit"
	return _t(
		"meme.collection.card.%s" % tier,
		{
			"world": world_id,
			"stars": stars,
			"tokens": tokens,
		}
	)


func _next_locked_world_id() -> int:
	for world_id in range(1, int(library.config.get("world_count", 6)) + 1):
		if not _is_world_complete(world_id):
			return world_id
	return -1


func _world_reward(world_id: int) -> Dictionary:
	return WORLD_REWARD_TRACK.get(world_id, WORLD_REWARD_TRACK.get(((world_id - 1) % WORLD_REWARD_TRACK.size()) + 1, {}))


func _reward_skin_name(skin_id: String) -> String:
	return _t("meme.unlock.skin.%s" % skin_id)


func _reward_emote_name(emote_id: String) -> String:
	return _t("meme.unlock.emote.%s" % emote_id)


func _saved_dict(key: String) -> Dictionary:
	var payload = SaveBus.get_value(key, {})
	if payload is Dictionary:
		return payload.duplicate(true)
	return {}


func _saved_string_array(key: String) -> Array[String]:
	var payload = SaveBus.get_value(key, [])
	if payload is Array:
		var values: Array[String] = []
		for item in payload:
			values.append(str(item))
		return values
	return []


func _stage_speed(stage: Dictionary) -> float:
	var world_scale := 135.0 + float(stage.get("world_id", 1)) * 18.0
	if _has_mutator_in(stage, "low_gravity"):
		return world_scale * 0.96
	return world_scale


func _objective_distance(stage: Dictionary) -> float:
	if stage.is_empty():
		return 1.0
	return float(stage.get("objective_distance", 220))


func _lesson_text(stage: Dictionary) -> String:
	if stage.is_empty():
		return _t("meme.lesson.campaign_mix")
	return _t("meme.lesson.%s" % str(stage.get("lesson_key", "campaign_mix")))


func _route_goal(stage: Dictionary) -> int:
	if stage.is_empty():
		return 0
	return int(stage.get("route_goal_tokens", 0))


func _route_bonus_awarded(stage: Dictionary, token_count: int) -> int:
	var goal := _route_goal(stage)
	if goal <= 0 or token_count < goal:
		return 0
	return int(stage.get("bonus_coin_reward", 0))


func _route_tempo_reward() -> int:
	if route_tempo_points <= 0:
		return 0
	return int(round(float(route_tempo_points) * 0.34)) + route_pressure_peak * 2


func _route_target_text(stage: Dictionary) -> String:
	var goal := _route_goal(stage)
	if goal <= 0:
		return _t("meme.route.none")
	return _t("meme.route.target", {"goal": goal})


func _route_result_text(stage: Dictionary, token_count: int) -> String:
	var goal := _route_goal(stage)
	if goal <= 0:
		return _t("meme.route.none")
	var params := {
		"tokens": token_count,
		"goal": goal,
		"bonus": int(stage.get("bonus_coin_reward", 0)),
	}
	if token_count >= goal:
		return _t("meme.route.hit", params)
	return _t("meme.route.miss", params)


func _selector_route_badge(stage: Dictionary) -> String:
	var goal := _route_goal(stage)
	if goal <= 0:
		return "--"
	return "%dT" % goal


func _has_mutator(mutator_name: String) -> bool:
	return _has_mutator_in(active_stage, mutator_name)


func _has_mutator_in(stage: Dictionary, mutator_name: String) -> bool:
	if stage.is_empty():
		return false
	var mutators = stage.get("mutators", [])
	return mutators is Array and mutators.has(mutator_name)


func _stage_mutator_count(stage: Dictionary) -> int:
	if stage.is_empty():
		return 0
	var mutators = stage.get("mutators", [])
	if mutators is Array:
		return mutators.size()
	return 0


func _is_sliding() -> bool:
	return slide_timer > 0.0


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
