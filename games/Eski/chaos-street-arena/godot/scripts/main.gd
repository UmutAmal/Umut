extends Node2D

const StageLibrary = preload("res://addons/umuty_core/scripts/stage_library.gd")
const PremiumCanvas = preload("res://addons/umuty_core/scripts/premium_canvas.gd")

const ARENA_RECT := Rect2(120.0, 408.0, 1040.0, 248.0)
const EXIT_RECT := Rect2(1108.0, 462.0, 46.0, 112.0)
const PLAYER_SPEED := 300.0
const PLAYER_RADIUS := 20.0
const PLAYER_MAX_HEALTH := 5
const NPC_SPEED := 92.0
const ATTACK_PUSH := 180.0
const THROW_SPEED := 520.0
const PROP_HOLD_OFFSET := 38.0
const DEFAULT_COMBO_WINDOW := 2.35
const DEFAULT_HAZARD_WARNING_WINDOW := 0.75
const DEFAULT_ATTACK_BUFFER_WINDOW := 0.14
const DEFAULT_STAGE_INTRO_DURATION := 1.35
const DEFAULT_TOUCH_DEADZONE := 0.18
const DEFAULT_TOUCH_SMOOTH_ACTIVE := 18.0
const DEFAULT_TOUCH_SMOOTH_RELEASE := 24.0
const DEFAULT_MAX_IMPACT_RINGS := 18
const MAX_DEBRIS_SHARDS := 120
const MAX_CHAOS3D_DEBRIS_NODES := 72
const MIN_CHAOS3D_DRESSING_NODES := 34
const MAX_CHAOS3D_DISTRICT_SKYLINE_NODES := 72
const MIN_CHAOS3D_DISTRICT_SKYLINE_NODES := 24
const MAX_CHAOS3D_MISSION_SETPIECES := 30
const MIN_CHAOS3D_MISSION_SETPIECES := 8
const MIN_CHAOS3D_PROP_DETAIL_NODES := 18
const MIN_CHAOS3D_NPC_DETAIL_NODES := 12
const MAX_CHAOS3D_COMBAT_TELEGRAPHS := 40
const MIN_CHAOS3D_COMBAT_TELEGRAPHS := 8
const MIN_CHAOS3D_NPC_ACTION_RIG_NODES := 10
const MAX_CHAOS3D_ATTACK_PHASE_TRAILS := 54
const MIN_CHAOS3D_ATTACK_PHASE_TRAILS := 12
const MAX_CHAOS3D_SANDBOX_INTERACTABLES := 48
const MIN_CHAOS3D_SANDBOX_INTERACTABLES := 14
const MAX_CHAOS3D_ARENA_PHASE_HAZARDS := 60
const MIN_CHAOS3D_ARENA_PHASE_HAZARDS := 16
const MAX_CHAOS3D_CITY_TRAFFIC_NODES := 66
const MIN_CHAOS3D_CITY_TRAFFIC_NODES := 18
const MAX_CHAOS3D_SANDBOX_ENCOUNTER_NODES := 42
const MIN_CHAOS3D_SANDBOX_ENCOUNTER_NODES := 16
const MAX_CHAOS3D_SANDBOX_TRAVERSAL_NODES := 50
const MIN_CHAOS3D_SANDBOX_TRAVERSAL_NODES := 16
const MAX_CHAOS3D_TRAVERSAL_AUDIO_PULSES := 36
const MIN_CHAOS3D_TRAVERSAL_AUDIO_PULSES := 8
const MAX_CHAOS3D_OBJECTIVE_BEACONS := 44
const MIN_CHAOS3D_OBJECTIVE_BEACONS := 12
const MAX_CHAOS3D_OBJECTIVE_INTERACTION_CUES := 36
const MIN_CHAOS3D_OBJECTIVE_INTERACTION_CUES := 10
const MIN_CHAOS3D_PLAYER_STUNT_RIG_NODES := 8
const CHAOS3D_MISSION_SETPIECE_FAMILIES := ["wreck_stack", "brawl_ring", "combo_relay", "survival_alarm", "escape_gate", "boss_throne"]
const CHAOS3D_COMBAT_TELEGRAPH_FAMILIES := ["punch_arc", "throw_lane", "guard_lunge", "referee_zone", "boss_slam", "panic_wake"]
const CHAOS3D_NPC_ACTION_RIG_FAMILIES := ["panic_scramble", "runner_dash", "hype_cheer", "guard_block", "thrower_windup", "boss_power"]
const CHAOS3D_ATTACK_PHASE_FAMILIES := ["boss_ground_slam", "thrower_wind_trail", "guard_dash_afterimage", "referee_warning_burst", "panic_speed_wake", "hype_combo_pulse"]
const CHAOS3D_SANDBOX_INTERACTABLE_FAMILIES := ["traffic_van", "stunt_ramp", "breakaway_kiosk", "hazard_generator", "escape_bus_stop", "boss_limo"]
const CHAOS3D_ARENA_PHASE_FAMILIES := ["boss_shock_ring", "escape_blockade", "combo_booster_lane", "survival_alarm_grid", "destruction_crack_path", "crowd_pressure_wall"]
const CHAOS3D_PLAYER_STUNT_FAMILIES := ["dash_trail", "strike_windup", "grab_anchor", "throw_followthrough", "hurt_recover", "combo_victory"]
const CHAOS3D_CITY_TRAFFIC_FAMILIES := ["patrol_cart", "delivery_scooter", "stunt_taxi", "crowd_bus", "drone_billboard", "escape_copter"]
const CHAOS3D_DISTRICT_SKYLINE_FAMILIES := ["neon_shopfront", "rooftop_billboard", "scaffold_tower", "overpass_lane", "fire_escape_stack", "crowd_balcony"]
const CHAOS3D_SANDBOX_ENCOUNTER_FAMILIES := ["raid_van_corridor", "combo_ring_party", "hazard_pylon_field", "escape_funnel", "boss_spotlight_cage", "crowd_swarm_wave"]
const CHAOS3D_SANDBOX_TRAVERSAL_FAMILIES := ["rooftop_ramp_chain", "alley_wallrun_lane", "overpass_jump_route", "zipline_escape_path", "boss_balcony_ring", "combo_stair_spiral"]
const CHAOS3D_OBJECTIVE_BEACON_FAMILIES := ["wreck_target_lock", "brawl_focus_lane", "combo_score_spire", "survival_timer_ring", "escape_exit_beam", "boss_health_crown"]
const CHAOS3D_OBJECTIVE_INTERACTION_FAMILIES := ["prop_break_route", "npc_brawl_lock", "combo_chain_pickup", "escape_path_pin", "boss_weakpoint_arc", "survival_safe_pulse"]

const PROP_TYPES := ["crate", "barrel", "bench", "screen", "cone", "trashcan", "vending", "speaker_box", "street_sign", "cart", "lamp", "plant", "foam_cube", "arcade_cabinet", "office_chair", "gym_bag", "food_tray", "laundry_cart", "neon_totem", "toy_block", "camera_tripod"]
const NPC_ARCHETYPES := ["panicker", "runner", "hype", "guard", "thrower", "vendor", "referee", "camera_fan"]
const NPC_ATLAS_KEYS := ["panicker", "guard", "hype", "runner", "thrower", "vendor", "referee", "camera_fan", "boss"]
const FREEPLAY_HAZARD_TYPES := ["blast_barrel", "security_beam", "hype_speaker", "alarm_pulse", "spill_zone", "shockwave_pad"]
const MAX_FREEPLAY_PROPS := 24
const MAX_FREEPLAY_NPCS := 16
const MAX_FREEPLAY_HAZARDS := 6
const MAP_MISSION_COUNT := 20
const PRODUCTION_ATLAS_COLUMNS := 18
const PRODUCTION_ATLAS_CELL_SIZE := 72
const COSTUME_PALETTES := {
	"starter_streetwear": {"body": Color("57e3ff"), "accent": Color("ff5fd2")},
	"corner_jacket": {"body": Color("ffc857"), "accent": Color("ff6b57")},
	"food_tray": {"body": Color("b8ff65"), "accent": Color("57e3ff")},
	"lobby_robe": {"body": Color("f5f7fc"), "accent": Color("ff5fd2")},
	"rooftop_shades": {"body": Color("ff5fd2"), "accent": Color("f5f7fc")},
	"gym_wrap": {"body": Color("ff6b57"), "accent": Color("b8ff65")},
	"parking_vest": {"body": Color("ffc857"), "accent": Color("10141f")},
	"arcade_glow": {"body": Color("57e3ff"), "accent": Color("b8ff65")},
	"alley_mask": {"body": Color("1d2735"), "accent": Color("ffc857")},
	"office_tie": {"body": Color("f5f7fc"), "accent": Color("57e3ff")},
	"night_neon": {"body": Color("b8ff65"), "accent": Color("ff5fd2")},
}
const MAP_REWARD_TRACK := {
	1: {"costume": "corner_jacket"},
	2: {"costume": "food_tray"},
	3: {"costume": "lobby_robe"},
	4: {"costume": "rooftop_shades"},
	5: {"costume": "gym_wrap"},
	6: {"costume": "parking_vest"},
	7: {"costume": "arcade_glow"},
	8: {"costume": "alley_mask"},
	9: {"costume": "office_tie"},
	10: {"costume": "night_neon"},
}

var library := StageLibrary.new()
var current_stage_id := 1
var preview_stage_id := 1
var active_stage: Dictionary = {}
var preview_stage: Dictionary = {}
var mode := "menu"

var player_pos := Vector2(240.0, 520.0)
var player_facing := Vector2.RIGHT
var player_health := PLAYER_MAX_HEALTH
var player_hit_cd := 0.0
var attack_cd := 0.0
var mission_time := 0.0
var chaos_score := 0
var destroyed_props := 0
var defeated_npcs := 0
var held_prop_index := -1
var flash_color := Color("f5f7fc")
var flash_alpha := 0.0
var menu_notice_key := "chaos.menu_info"
var menu_notice_params: Dictionary = {}

var props: Array[Dictionary] = []
var npcs: Array[Dictionary] = []
var hazards: Array[Dictionary] = []
var impact_rings: Array[Dictionary] = []
var debris_shards: Array[Dictionary] = []
var break_feedback_timer := 0.0
var break_feedback_pos := Vector2.ZERO
var break_feedback_material := "generic"
var break_feedback_color := Color("f5f7fc")

var title_label: Label
var status_label: Label
var info_label: Label
var detail_label: Label
var stage_selector: OptionButton
var start_button: Button
var retry_button: Button
var language_button: Button
var pause_button: Button
var touch_move_pad: ColorRect
var touch_move_nub: ColorRect
var touch_move_label: Label
var touch_punch_button: Button
var touch_kick_button: Button
var touch_grab_button: Button
var spawn_prop_button: Button
var spawn_npc_button: Button
var freeplay_button: Button
var freeplay_panel: PanelContainer
var freeplay_title_label: Label
var freeplay_hint_label: Label
var freeplay_prop_selector: OptionButton
var freeplay_npc_selector: OptionButton
var freeplay_hazard_selector: OptionButton
var freeplay_spawn_prop_button: Button
var freeplay_spawn_npc_button: Button
var freeplay_spawn_hazard_button: Button
var freeplay_clear_button: Button
var freeplay_preset_button: Button
var touch_punch_meter: ColorRect
var touch_kick_meter: ColorRect
var touch_grab_meter: ColorRect
var pause_backdrop: ColorRect
var pause_panel: PanelContainer
var pause_title_label: Label
var pause_summary_label: Label
var pause_hint_label: Label
var pause_settings_label: Label
var pause_resume_button: Button
var pause_restart_button: Button
var pause_sfx_button: Button
var pause_shake_button: Button
var pause_haptics_button: Button
var pause_exit_button: Button
var runtime_notice_panel: PanelContainer
var runtime_notice_title_label: Label
var runtime_notice_body_label: Label
var countdown_label: Label
var countdown_subtitle_label: Label
var result_backdrop: ColorRect
var result_panel: PanelContainer
var result_title_label: Label
var result_summary_label: Label
var result_hint_label: Label

var ui_sfx_player: AudioStreamPlayer
var action_sfx_player: AudioStreamPlayer
var hazard_sfx_player: AudioStreamPlayer
var result_sfx_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var audio_streams: Dictionary = {}

var result_title_key := ""
var result_summary_key := ""
var result_hint_key := ""
var result_params: Dictionary = {}
var result_pulse := 0.0
var director_pulse_timer := 0.0
var director_pulse_kind := ""
var director_pulse_color := Color("ffc857")
var suppress_selector_sfx := true
var combo_count := 0
var combo_timer := 0.0
var combo_peak := 0
var style_rank_timer := 0.0
var style_rank_level := 0
var style_rank_pos := Vector2.ZERO
var screen_shake := 0.0
var touch_move_vector := Vector2.ZERO
var touch_move_target := Vector2.ZERO
var touch_pointer_id := -1
var touch_mouse_drag := false
var freeplay_panel_open := false
var last_viewport_size := Vector2.ZERO
var attack_cd_cap := 0.45
var buffered_attack_kind := ""
var buffered_attack_timer := 0.0
var sfx_enabled := true
var shake_enabled := true
var haptics_enabled := true
var haptic_cooldown := 0.0
var runtime_notice_title_key := ""
var runtime_notice_body_key := ""
var runtime_notice_params: Dictionary = {}
var runtime_notice_timer := 0.0
var stage_intro_timer := 0.0
var escape_exit_notice_shown := false
var critical_notice_shown := false
var combo_window_value := DEFAULT_COMBO_WINDOW
var hazard_warning_window_value := DEFAULT_HAZARD_WARNING_WINDOW
var attack_buffer_window_value := DEFAULT_ATTACK_BUFFER_WINDOW
var stage_intro_duration_value := DEFAULT_STAGE_INTRO_DURATION
var touch_deadzone_value := DEFAULT_TOUCH_DEADZONE
var touch_smooth_active_value := DEFAULT_TOUCH_SMOOTH_ACTIVE
var touch_smooth_release_value := DEFAULT_TOUCH_SMOOTH_RELEASE
var max_impact_rings_value := DEFAULT_MAX_IMPACT_RINGS
var smoke_test_enabled := false
var smoke_test_output_path := ""
var smoke_test_label := "default"
var smoke_results: Array[Dictionary] = []
var smoke_step_index := -1
var smoke_phase := ""
var smoke_phase_timer := 0.0
var smoke_timeout_timer := 0.0
var smoke_failures: Array[String] = []
var smoke_metrics := {
	"frames": 0,
	"delta_total": 0.0,
	"delta_max": 0.0,
	"impact_peak": 0,
	"debris_peak": 0,
	"props_peak": 0,
	"npcs_peak": 0,
	"hazards_peak": 0,
	"chaos3d_debris_peak": 0,
	"chaos3d_dressing_visible": 0,
	"chaos3d_district_skyline_visible": 0,
	"chaos3d_mission_setpieces_visible": 0,
	"chaos3d_prop_detail_visible": 0,
	"chaos3d_npc_detail_visible": 0,
	"chaos3d_combat_telegraphs_visible": 0,
	"chaos3d_npc_action_rig_visible": 0,
	"chaos3d_attack_phase_trails_visible": 0,
	"chaos3d_sandbox_interactables_visible": 0,
	"chaos3d_arena_phase_hazards_visible": 0,
	"chaos3d_city_traffic_visible": 0,
	"chaos3d_sandbox_encounter_visible": 0,
		"chaos3d_sandbox_traversal_visible": 0,
		"chaos3d_traversal_audio_pulses_visible": 0,
		"chaos3d_objective_beacons_visible": 0,
		"chaos3d_objective_momentum_level": 0,
		"chaos3d_objective_interaction_cues_visible": 0,
		"chaos3d_player_stunt_rig_visible": 0,
	"destroyed_peak": 0,
	"defeated_peak": 0,
	"combo_peak": 0,
}
var kenney_platformer_tilemap: Texture2D
var production_atlas: Texture2D
var store_capture_enabled := false
var store_capture_output_path := ""
var store_capture_review_packet_path := ""
var store_capture_stage_id := 1
var store_capture_locale := "en"
var store_capture_width := 0
var store_capture_height := 0
var store_capture_started := false
var store_capture_frame_count := 0
var chaos3d_viewport: SubViewport
var chaos3d_root: Node3D
var chaos3d_camera: Camera3D
var chaos3d_player: MeshInstance3D
var chaos3d_player_material: StandardMaterial3D
var chaos3d_prop_nodes: Array[MeshInstance3D] = []
var chaos3d_npc_nodes: Array[MeshInstance3D] = []
var chaos3d_hazard_nodes: Array[MeshInstance3D] = []
var chaos3d_debris_nodes: Array[MeshInstance3D] = []
var chaos3d_dressing_nodes: Array[MeshInstance3D] = []
var chaos3d_district_skyline_nodes: Array[MeshInstance3D] = []
var chaos3d_mission_setpiece_nodes: Array[MeshInstance3D] = []
var chaos3d_combat_telegraph_nodes: Array[MeshInstance3D] = []
var chaos3d_attack_phase_trail_nodes: Array[MeshInstance3D] = []
var chaos3d_sandbox_interactable_nodes: Array[MeshInstance3D] = []
var chaos3d_arena_phase_hazard_nodes: Array[MeshInstance3D] = []
var chaos3d_city_traffic_nodes: Array[MeshInstance3D] = []
var chaos3d_sandbox_encounter_nodes: Array[MeshInstance3D] = []
var chaos3d_sandbox_traversal_nodes: Array[MeshInstance3D] = []
var chaos3d_traversal_audio_pulse_nodes: Array[MeshInstance3D] = []
var chaos3d_objective_beacon_nodes: Array[MeshInstance3D] = []
var chaos3d_objective_interaction_nodes: Array[MeshInstance3D] = []
var chaos3d_accent_lights: Array[OmniLight3D] = []
var chaos3d_materials: Dictionary = {}
var chaos3d_prop_meshes: Dictionary = {}
var chaos3d_npc_meshes: Dictionary = {}
var chaos3d_hazard_meshes: Dictionary = {}
var chaos3d_debris_meshes: Dictionary = {}
var chaos3d_ready := false


func _ready() -> void:
	_configure_runtime_args()
	SaveBus.configure(
		"chaos_street_arena",
		{
			"highest_stage": 1,
			"style_points": 0,
			"last_stage": 1,
			"best_scores": {},
			"best_medals": {},
			"cleared_missions": {},
			"unlocked_costumes": ["starter_streetwear"],
			"claimed_map_rewards": [],
			"saved_freeplay_presets": [],
			"director_milestones": [],
			"director_notes": [],
			"sfx_enabled": true,
			"shake_enabled": true,
			"haptics_enabled": true,
		}
	)
	sfx_enabled = _saved_bool("sfx_enabled", true)
	shake_enabled = _saved_bool("shake_enabled", true)
	haptics_enabled = _saved_bool("haptics_enabled", true)
	library.load_from_files("res://data/game_config.json", "res://data/stages.json")
	_load_runtime_tuning()
	_claim_completed_map_rewards()
	_build_ui()
	kenney_platformer_tilemap = PremiumCanvas.load_runtime_texture("res://addons/umuty_core/assets/kenney/platformer/tilemap_packed.png")
	production_atlas = PremiumCanvas.load_runtime_texture("res://assets/generated/chaos_street_production_atlas_v1.png")
	_build_chaos_3d_scene()
	_layout_ui()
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
		call_deferred("_start_smoke_test")
	queue_redraw()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		if mode == "play":
			_pause_game(false)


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


func _runtime_float_setting(key: String, fallback: float) -> float:
	var tuning: Dictionary = library.config.get("runtime_tuning", {})
	if not tuning.has(key):
		return fallback
	return float(tuning.get(key, fallback))


func _runtime_int_setting(key: String, fallback: int) -> int:
	var tuning: Dictionary = library.config.get("runtime_tuning", {})
	if not tuning.has(key):
		return fallback
	return int(tuning.get(key, fallback))


func _load_runtime_tuning() -> void:
	combo_window_value = _runtime_float_setting("combo_window", DEFAULT_COMBO_WINDOW)
	hazard_warning_window_value = _runtime_float_setting("hazard_warning_window", DEFAULT_HAZARD_WARNING_WINDOW)
	attack_buffer_window_value = _runtime_float_setting("attack_buffer_window", DEFAULT_ATTACK_BUFFER_WINDOW)
	stage_intro_duration_value = _runtime_float_setting("stage_intro_seconds", DEFAULT_STAGE_INTRO_DURATION)
	touch_deadzone_value = _runtime_float_setting("touch_deadzone", DEFAULT_TOUCH_DEADZONE)
	touch_smooth_active_value = _runtime_float_setting("touch_smooth_active", DEFAULT_TOUCH_SMOOTH_ACTIVE)
	touch_smooth_release_value = _runtime_float_setting("touch_smooth_release", DEFAULT_TOUCH_SMOOTH_RELEASE)
	max_impact_rings_value = _runtime_int_setting("max_impact_rings", DEFAULT_MAX_IMPACT_RINGS)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	title_label = Label.new()
	title_label.position = Vector2(36, 20)
	title_label.label_settings = _label_settings(42, Color("f5f7fc"))
	layer.add_child(title_label)

	status_label = Label.new()
	status_label.position = Vector2(36, 74)
	status_label.label_settings = _label_settings(22, Color("57e3ff"))
	layer.add_child(status_label)

	info_label = Label.new()
	info_label.position = Vector2(36, 108)
	info_label.size = Vector2(1200, 94)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.label_settings = _label_settings(20, Color("f5f7fc"))
	layer.add_child(info_label)

	detail_label = Label.new()
	detail_label.position = Vector2(36, 206)
	detail_label.size = Vector2(1200, 116)
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_label.label_settings = _label_settings(18, Color("d0d7e6"))
	layer.add_child(detail_label)

	stage_selector = OptionButton.new()
	stage_selector.position = Vector2(36, 328)
	stage_selector.size = Vector2(370, 48)
	stage_selector.item_selected.connect(_on_stage_selector_changed)
	layer.add_child(stage_selector)

	start_button = Button.new()
	start_button.position = Vector2(424, 328)
	start_button.size = Vector2(200, 48)
	start_button.pressed.connect(_on_start_pressed)
	layer.add_child(start_button)

	retry_button = Button.new()
	retry_button.position = Vector2(642, 328)
	retry_button.size = Vector2(180, 48)
	retry_button.pressed.connect(_on_retry_pressed)
	layer.add_child(retry_button)

	language_button = Button.new()
	language_button.position = Vector2(1034, 20)
	language_button.size = Vector2(196, 44)
	language_button.pressed.connect(_on_language_pressed)
	layer.add_child(language_button)

	pause_button = Button.new()
	pause_button.position = Vector2(902, 20)
	pause_button.size = Vector2(120, 44)
	pause_button.visible = false
	pause_button.pressed.connect(_on_pause_pressed)
	layer.add_child(pause_button)

	touch_move_pad = ColorRect.new()
	touch_move_pad.position = Vector2(36, 484)
	touch_move_pad.size = Vector2(198, 198)
	touch_move_pad.color = Color(0.08, 0.12, 0.18, 0.24)
	touch_move_pad.visible = false
	touch_move_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(touch_move_pad)

	touch_move_nub = ColorRect.new()
	touch_move_nub.position = touch_move_pad.position + touch_move_pad.size * 0.5 - Vector2(34, 34)
	touch_move_nub.size = Vector2(68, 68)
	touch_move_nub.color = Color(0.34, 0.89, 1.0, 0.42)
	touch_move_nub.visible = false
	touch_move_nub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(touch_move_nub)

	touch_move_label = Label.new()
	touch_move_label.position = touch_move_pad.position + Vector2(24, 78)
	touch_move_label.size = Vector2(150, 40)
	touch_move_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	touch_move_label.label_settings = _label_settings(18, Color("f5f7fc"))
	touch_move_label.visible = false
	touch_move_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(touch_move_label)

	touch_punch_button = Button.new()
	touch_punch_button.position = Vector2(1044, 554)
	touch_punch_button.size = Vector2(190, 48)
	touch_punch_button.pressed.connect(_on_touch_punch_pressed)
	touch_punch_button.visible = false
	layer.add_child(touch_punch_button)

	touch_kick_button = Button.new()
	touch_kick_button.position = Vector2(958, 612)
	touch_kick_button.size = Vector2(128, 48)
	touch_kick_button.pressed.connect(_on_touch_kick_pressed)
	touch_kick_button.visible = false
	layer.add_child(touch_kick_button)

	touch_grab_button = Button.new()
	touch_grab_button.position = Vector2(1102, 612)
	touch_grab_button.size = Vector2(128, 48)
	touch_grab_button.pressed.connect(_on_touch_grab_pressed)
	touch_grab_button.visible = false
	layer.add_child(touch_grab_button)

	spawn_prop_button = Button.new()
	spawn_prop_button.position = Vector2(958, 500)
	spawn_prop_button.size = Vector2(128, 44)
	spawn_prop_button.pressed.connect(_on_spawn_prop_pressed)
	spawn_prop_button.visible = false
	layer.add_child(spawn_prop_button)

	spawn_npc_button = Button.new()
	spawn_npc_button.position = Vector2(1102, 500)
	spawn_npc_button.size = Vector2(128, 44)
	spawn_npc_button.pressed.connect(_on_spawn_npc_pressed)
	spawn_npc_button.visible = false
	layer.add_child(spawn_npc_button)

	freeplay_button = Button.new()
	freeplay_button.position = Vector2(902, 72)
	freeplay_button.size = Vector2(120, 42)
	freeplay_button.visible = false
	freeplay_button.pressed.connect(_on_freeplay_button_pressed)
	layer.add_child(freeplay_button)

	freeplay_panel = PanelContainer.new()
	freeplay_panel.position = Vector2(812, 124)
	freeplay_panel.size = Vector2(402, 326)
	freeplay_panel.visible = false
	layer.add_child(freeplay_panel)

	var freeplay_style := StyleBoxFlat.new()
	freeplay_style.bg_color = Color("17202b", 0.96)
	freeplay_style.corner_radius_top_left = 18
	freeplay_style.corner_radius_top_right = 18
	freeplay_style.corner_radius_bottom_left = 18
	freeplay_style.corner_radius_bottom_right = 18
	freeplay_style.border_width_left = 3
	freeplay_style.border_width_top = 3
	freeplay_style.border_width_right = 3
	freeplay_style.border_width_bottom = 3
	freeplay_style.border_color = Color("b8ff65")
	freeplay_style.shadow_color = Color(0.0, 0.0, 0.0, 0.32)
	freeplay_style.shadow_size = 14
	freeplay_panel.add_theme_stylebox_override("panel", freeplay_style)

	var freeplay_margin := MarginContainer.new()
	freeplay_margin.add_theme_constant_override("margin_left", 16)
	freeplay_margin.add_theme_constant_override("margin_top", 14)
	freeplay_margin.add_theme_constant_override("margin_right", 16)
	freeplay_margin.add_theme_constant_override("margin_bottom", 14)
	freeplay_panel.add_child(freeplay_margin)

	var freeplay_layout := VBoxContainer.new()
	freeplay_layout.add_theme_constant_override("separation", 8)
	freeplay_margin.add_child(freeplay_layout)

	freeplay_title_label = Label.new()
	freeplay_title_label.label_settings = _label_settings(22, Color("f5f7fc"))
	freeplay_layout.add_child(freeplay_title_label)

	freeplay_hint_label = Label.new()
	freeplay_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	freeplay_hint_label.label_settings = _label_settings(15, Color("d0d7e6"))
	freeplay_layout.add_child(freeplay_hint_label)

	freeplay_prop_selector = OptionButton.new()
	freeplay_layout.add_child(freeplay_prop_selector)

	freeplay_npc_selector = OptionButton.new()
	freeplay_layout.add_child(freeplay_npc_selector)

	freeplay_hazard_selector = OptionButton.new()
	freeplay_layout.add_child(freeplay_hazard_selector)

	var freeplay_spawn_row := HBoxContainer.new()
	freeplay_spawn_row.add_theme_constant_override("separation", 8)
	freeplay_layout.add_child(freeplay_spawn_row)

	freeplay_spawn_prop_button = Button.new()
	freeplay_spawn_prop_button.custom_minimum_size = Vector2(164, 42)
	freeplay_spawn_prop_button.pressed.connect(_on_freeplay_spawn_prop_pressed)
	freeplay_spawn_row.add_child(freeplay_spawn_prop_button)

	freeplay_spawn_npc_button = Button.new()
	freeplay_spawn_npc_button.custom_minimum_size = Vector2(164, 42)
	freeplay_spawn_npc_button.pressed.connect(_on_freeplay_spawn_npc_pressed)
	freeplay_spawn_row.add_child(freeplay_spawn_npc_button)

	var freeplay_control_row := HBoxContainer.new()
	freeplay_control_row.add_theme_constant_override("separation", 8)
	freeplay_layout.add_child(freeplay_control_row)

	freeplay_spawn_hazard_button = Button.new()
	freeplay_spawn_hazard_button.custom_minimum_size = Vector2(106, 42)
	freeplay_spawn_hazard_button.pressed.connect(_on_freeplay_spawn_hazard_pressed)
	freeplay_control_row.add_child(freeplay_spawn_hazard_button)

	freeplay_clear_button = Button.new()
	freeplay_clear_button.custom_minimum_size = Vector2(106, 42)
	freeplay_clear_button.pressed.connect(_on_freeplay_clear_pressed)
	freeplay_control_row.add_child(freeplay_clear_button)

	freeplay_preset_button = Button.new()
	freeplay_preset_button.custom_minimum_size = Vector2(106, 42)
	freeplay_preset_button.pressed.connect(_on_freeplay_preset_pressed)
	freeplay_control_row.add_child(freeplay_preset_button)

	touch_punch_meter = _build_touch_meter(touch_punch_button, Color("f5f7fc"))
	touch_kick_meter = _build_touch_meter(touch_kick_button, Color("f5f7fc"))
	touch_grab_meter = _build_touch_meter(touch_grab_button, Color("10141f"))

	_apply_touch_button_style(touch_punch_button, Color("57e3ff"), Color("f5f7fc"))
	_apply_touch_button_style(touch_kick_button, Color("ff5fd2"), Color("f5f7fc"))
	_apply_touch_button_style(touch_grab_button, Color("b8ff65"), Color("10141f"))
	_apply_touch_button_style(spawn_prop_button, Color("ffc857"), Color("10141f"))
	_apply_touch_button_style(spawn_npc_button, Color("ff6b57"), Color("f5f7fc"))
	_apply_touch_button_style(freeplay_button, Color("b8ff65"), Color("10141f"))
	_apply_touch_button_style(freeplay_spawn_prop_button, Color("ffc857"), Color("10141f"))
	_apply_touch_button_style(freeplay_spawn_npc_button, Color("ff6b57"), Color("f5f7fc"))
	_apply_touch_button_style(freeplay_spawn_hazard_button, Color("ff5fd2"), Color("f5f7fc"))
	_apply_touch_button_style(freeplay_clear_button, Color("f5f7fc"), Color("10141f"))
	_apply_touch_button_style(freeplay_preset_button, Color("57e3ff"), Color("10141f"))
	_apply_touch_button_style(pause_button, Color("1d2735"), Color("f5f7fc"))
	_populate_freeplay_selectors()

	pause_backdrop = ColorRect.new()
	pause_backdrop.position = Vector2.ZERO
	pause_backdrop.size = Vector2(1280, 720)
	pause_backdrop.color = Color(0.02, 0.04, 0.08, 0.5)
	pause_backdrop.visible = false
	layer.add_child(pause_backdrop)

	pause_panel = PanelContainer.new()
	pause_panel.position = Vector2(344, 190)
	pause_panel.size = Vector2(592, 244)
	pause_panel.visible = false
	layer.add_child(pause_panel)

	var pause_style := StyleBoxFlat.new()
	pause_style.bg_color = Color("17202b")
	pause_style.corner_radius_top_left = 24
	pause_style.corner_radius_top_right = 24
	pause_style.corner_radius_bottom_left = 24
	pause_style.corner_radius_bottom_right = 24
	pause_style.border_width_left = 4
	pause_style.border_width_top = 4
	pause_style.border_width_right = 4
	pause_style.border_width_bottom = 4
	pause_style.border_color = Color("ffc857")
	pause_style.shadow_color = Color(0.0, 0.0, 0.0, 0.36)
	pause_style.shadow_size = 18
	pause_panel.add_theme_stylebox_override("panel", pause_style)

	var pause_margin := MarginContainer.new()
	pause_margin.add_theme_constant_override("margin_left", 24)
	pause_margin.add_theme_constant_override("margin_top", 20)
	pause_margin.add_theme_constant_override("margin_right", 24)
	pause_margin.add_theme_constant_override("margin_bottom", 20)
	pause_panel.add_child(pause_margin)

	var pause_layout := VBoxContainer.new()
	pause_layout.add_theme_constant_override("separation", 10)
	pause_margin.add_child(pause_layout)

	pause_title_label = Label.new()
	pause_title_label.label_settings = _label_settings(30, Color("f5f7fc"))
	pause_layout.add_child(pause_title_label)

	pause_summary_label = Label.new()
	pause_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_summary_label.label_settings = _label_settings(20, Color("f5f7fc"))
	pause_layout.add_child(pause_summary_label)

	pause_hint_label = Label.new()
	pause_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_hint_label.label_settings = _label_settings(18, Color("d0d7e6"))
	pause_layout.add_child(pause_hint_label)

	pause_settings_label = Label.new()
	pause_settings_label.label_settings = _label_settings(16, Color("ffc857"))
	pause_layout.add_child(pause_settings_label)

	var pause_settings := HBoxContainer.new()
	pause_settings.add_theme_constant_override("separation", 14)
	pause_layout.add_child(pause_settings)

	pause_sfx_button = Button.new()
	pause_sfx_button.custom_minimum_size = Vector2(160, 46)
	pause_sfx_button.pressed.connect(_on_pause_sfx_pressed)
	pause_settings.add_child(pause_sfx_button)

	pause_shake_button = Button.new()
	pause_shake_button.custom_minimum_size = Vector2(160, 46)
	pause_shake_button.pressed.connect(_on_pause_shake_pressed)
	pause_settings.add_child(pause_shake_button)

	pause_haptics_button = Button.new()
	pause_haptics_button.custom_minimum_size = Vector2(160, 46)
	pause_haptics_button.pressed.connect(_on_pause_haptics_pressed)
	pause_settings.add_child(pause_haptics_button)

	var pause_actions := HBoxContainer.new()
	pause_actions.add_theme_constant_override("separation", 14)
	pause_layout.add_child(pause_actions)

	pause_resume_button = Button.new()
	pause_resume_button.custom_minimum_size = Vector2(180, 50)
	pause_resume_button.pressed.connect(_on_pause_resume_pressed)
	pause_actions.add_child(pause_resume_button)

	pause_restart_button = Button.new()
	pause_restart_button.custom_minimum_size = Vector2(180, 50)
	pause_restart_button.pressed.connect(_on_pause_restart_pressed)
	pause_actions.add_child(pause_restart_button)

	pause_exit_button = Button.new()
	pause_exit_button.custom_minimum_size = Vector2(180, 50)
	pause_exit_button.pressed.connect(_on_pause_exit_pressed)
	pause_actions.add_child(pause_exit_button)

	_apply_touch_button_style(pause_resume_button, Color("57e3ff"), Color("f5f7fc"))
	_apply_touch_button_style(pause_restart_button, Color("ffc857"), Color("10141f"))
	_apply_touch_button_style(pause_sfx_button, Color("57e3ff"), Color("f5f7fc"))
	_apply_touch_button_style(pause_shake_button, Color("ff5fd2"), Color("f5f7fc"))
	_apply_touch_button_style(pause_haptics_button, Color("b8ff65"), Color("10141f"))
	_apply_touch_button_style(pause_exit_button, Color("ff6b57"), Color("f5f7fc"))

	runtime_notice_panel = PanelContainer.new()
	runtime_notice_panel.visible = false
	runtime_notice_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(runtime_notice_panel)

	var runtime_notice_style := StyleBoxFlat.new()
	runtime_notice_style.bg_color = Color("17202b")
	runtime_notice_style.corner_radius_top_left = 18
	runtime_notice_style.corner_radius_top_right = 18
	runtime_notice_style.corner_radius_bottom_left = 18
	runtime_notice_style.corner_radius_bottom_right = 18
	runtime_notice_style.border_width_left = 3
	runtime_notice_style.border_width_top = 3
	runtime_notice_style.border_width_right = 3
	runtime_notice_style.border_width_bottom = 3
	runtime_notice_style.border_color = Color("57e3ff")
	runtime_notice_style.shadow_color = Color(0.0, 0.0, 0.0, 0.32)
	runtime_notice_style.shadow_size = 14
	runtime_notice_panel.add_theme_stylebox_override("panel", runtime_notice_style)

	var runtime_notice_margin := MarginContainer.new()
	runtime_notice_margin.add_theme_constant_override("margin_left", 20)
	runtime_notice_margin.add_theme_constant_override("margin_top", 14)
	runtime_notice_margin.add_theme_constant_override("margin_right", 20)
	runtime_notice_margin.add_theme_constant_override("margin_bottom", 14)
	runtime_notice_panel.add_child(runtime_notice_margin)

	var runtime_notice_layout := VBoxContainer.new()
	runtime_notice_layout.add_theme_constant_override("separation", 4)
	runtime_notice_margin.add_child(runtime_notice_layout)

	runtime_notice_title_label = Label.new()
	runtime_notice_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	runtime_notice_title_label.label_settings = _label_settings(22, Color("f5f7fc"))
	runtime_notice_layout.add_child(runtime_notice_title_label)

	runtime_notice_body_label = Label.new()
	runtime_notice_body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	runtime_notice_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	runtime_notice_body_label.label_settings = _label_settings(18, Color("d0d7e6"))
	runtime_notice_layout.add_child(runtime_notice_body_label)

	countdown_label = Label.new()
	countdown_label.visible = false
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.label_settings = _label_settings(74, Color("f5f7fc"))
	countdown_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(countdown_label)

	countdown_subtitle_label = Label.new()
	countdown_subtitle_label.visible = false
	countdown_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_subtitle_label.label_settings = _label_settings(20, Color("ffc857"))
	countdown_subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(countdown_subtitle_label)

	result_backdrop = ColorRect.new()
	result_backdrop.position = Vector2.ZERO
	result_backdrop.size = Vector2(1280, 720)
	result_backdrop.color = Color(0.03, 0.05, 0.08, 0.34)
	result_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_backdrop.visible = false
	layer.add_child(result_backdrop)

	result_panel = PanelContainer.new()
	result_panel.position = Vector2(188, 452)
	result_panel.size = Vector2(904, 196)
	result_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_panel.visible = false
	result_panel.pivot_offset = result_panel.size * 0.5
	layer.add_child(result_panel)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("17202b")
	panel_style.corner_radius_top_left = 24
	panel_style.corner_radius_top_right = 24
	panel_style.corner_radius_bottom_left = 24
	panel_style.corner_radius_bottom_right = 24
	panel_style.border_width_left = 4
	panel_style.border_width_top = 4
	panel_style.border_width_right = 4
	panel_style.border_width_bottom = 4
	panel_style.border_color = Color("57e3ff")
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.36)
	panel_style.shadow_size = 18
	result_panel.add_theme_stylebox_override("panel", panel_style)

	var panel_margin := MarginContainer.new()
	panel_margin.add_theme_constant_override("margin_left", 24)
	panel_margin.add_theme_constant_override("margin_top", 20)
	panel_margin.add_theme_constant_override("margin_right", 24)
	panel_margin.add_theme_constant_override("margin_bottom", 20)
	result_panel.add_child(panel_margin)

	var panel_layout := VBoxContainer.new()
	panel_layout.add_theme_constant_override("separation", 8)
	panel_margin.add_child(panel_layout)

	result_title_label = Label.new()
	result_title_label.label_settings = _label_settings(28, Color("f5f7fc"))
	panel_layout.add_child(result_title_label)

	result_summary_label = Label.new()
	result_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_summary_label.label_settings = _label_settings(20, Color("f5f7fc"))
	panel_layout.add_child(result_summary_label)

	result_hint_label = Label.new()
	result_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_hint_label.label_settings = _label_settings(18, Color("d0d7e6"))
	panel_layout.add_child(result_hint_label)


func _layout_ui() -> void:
	var viewport_size := get_viewport_rect().size
	if viewport_size == Vector2.ZERO:
		return
	last_viewport_size = viewport_size

	var safe_x := clampf(viewport_size.x * 0.028, 18.0, 42.0)
	var safe_y := clampf(viewport_size.y * 0.028, 18.0, 30.0)
	var top_width := maxf(viewport_size.x - safe_x * 2.0, 320.0)
	var language_width := clampf(viewport_size.x * 0.16, 156.0, 220.0)
	var header_button_height := clampf(viewport_size.y * 0.066, 42.0, 52.0)
	var pause_button_width := clampf(viewport_size.x * 0.11, 104.0, 132.0)

	title_label.position = Vector2(safe_x, safe_y)
	status_label.position = Vector2(safe_x, safe_y + 54.0)
	info_label.position = Vector2(safe_x, safe_y + 88.0)
	info_label.size = Vector2(top_width, clampf(viewport_size.y * 0.13, 84.0, 104.0))
	detail_label.position = Vector2(safe_x, info_label.position.y + info_label.size.y + 8.0)
	detail_label.size = Vector2(top_width, clampf(viewport_size.y * 0.15, 98.0, 132.0))

	stage_selector.position = Vector2(safe_x, detail_label.position.y + detail_label.size.y + 10.0)
	stage_selector.size = Vector2(clampf(viewport_size.x * 0.29, 280.0, 370.0), header_button_height)
	start_button.position = Vector2(stage_selector.position.x + stage_selector.size.x + 16.0, stage_selector.position.y)
	start_button.size = Vector2(clampf(viewport_size.x * 0.16, 168.0, 216.0), header_button_height)
	retry_button.position = Vector2(start_button.position.x + start_button.size.x + 16.0, stage_selector.position.y)
	retry_button.size = Vector2(clampf(viewport_size.x * 0.14, 148.0, 188.0), header_button_height)
	language_button.size = Vector2(language_width, header_button_height - 4.0)
	language_button.position = Vector2(viewport_size.x - safe_x - language_button.size.x, safe_y)
	pause_button.size = Vector2(pause_button_width, header_button_height - 4.0)
	pause_button.position = Vector2(language_button.position.x - pause_button.size.x - 12.0, safe_y)
	freeplay_button.size = Vector2(pause_button_width, header_button_height - 4.0)
	freeplay_button.position = Vector2(pause_button.position.x, pause_button.position.y + pause_button.size.y + 8.0)
	freeplay_panel.size = Vector2(clampf(viewport_size.x * 0.31, 344.0, 424.0), clampf(viewport_size.y * 0.46, 320.0, 382.0))
	freeplay_panel.position = Vector2(viewport_size.x - safe_x - freeplay_panel.size.x, freeplay_button.position.y + freeplay_button.size.y + 10.0)

	var pad_size := clampf(minf(viewport_size.x, viewport_size.y) * 0.24, 160.0, 220.0)
	var pad_margin_bottom := safe_y + 14.0
	touch_move_pad.size = Vector2.ONE * pad_size
	touch_move_pad.position = Vector2(safe_x, viewport_size.y - pad_margin_bottom - pad_size)
	touch_move_nub.size = Vector2.ONE * clampf(pad_size * 0.34, 54.0, 74.0)
	touch_move_label.size = Vector2(pad_size - 24.0, 40.0)
	touch_move_label.position = touch_move_pad.position + Vector2(12.0, pad_size * 0.5 - 20.0)

	var action_button_height := clampf(pad_size * 0.28, 46.0, 58.0)
	var action_button_small_width := clampf(viewport_size.x * 0.11, 118.0, 146.0)
	var action_button_gap := clampf(viewport_size.x * 0.012, 10.0, 16.0)
	var bottom_row_width := action_button_small_width * 2.0 + action_button_gap
	var action_column_right := viewport_size.x - safe_x
	touch_kick_button.size = Vector2(action_button_small_width, action_button_height)
	touch_grab_button.size = Vector2(action_button_small_width, action_button_height)
	touch_punch_button.size = Vector2(maxf(bottom_row_width, clampf(viewport_size.x * 0.18, 184.0, 224.0)), action_button_height)
	touch_kick_button.position = Vector2(action_column_right - bottom_row_width, viewport_size.y - pad_margin_bottom - action_button_height)
	touch_grab_button.position = Vector2(touch_kick_button.position.x + action_button_small_width + action_button_gap, touch_kick_button.position.y)
	touch_punch_button.position = Vector2(action_column_right - touch_punch_button.size.x, touch_kick_button.position.y - action_button_height - action_button_gap)
	spawn_prop_button.size = Vector2(action_button_small_width, action_button_height * 0.88)
	spawn_npc_button.size = Vector2(action_button_small_width, action_button_height * 0.88)
	spawn_prop_button.position = Vector2(touch_kick_button.position.x, touch_punch_button.position.y - spawn_prop_button.size.y - action_button_gap)
	spawn_npc_button.position = Vector2(touch_grab_button.position.x, spawn_prop_button.position.y)
	_layout_touch_meter(touch_punch_button, touch_punch_meter, 1.0)
	_layout_touch_meter(touch_kick_button, touch_kick_meter, 1.0)
	_layout_touch_meter(touch_grab_button, touch_grab_meter, 1.0)

	result_backdrop.position = Vector2.ZERO
	result_backdrop.size = viewport_size
	pause_backdrop.position = Vector2.ZERO
	pause_backdrop.size = viewport_size
	pause_panel.size = Vector2(clampf(viewport_size.x - safe_x * 2.0, 340.0, 592.0), clampf(viewport_size.y * 0.42, 270.0, 334.0))
	pause_panel.position = Vector2((viewport_size.x - pause_panel.size.x) * 0.5, (viewport_size.y - pause_panel.size.y) * 0.5)
	runtime_notice_panel.size = Vector2(clampf(viewport_size.x * 0.44, 320.0, 540.0), clampf(viewport_size.y * 0.12, 92.0, 118.0))
	runtime_notice_panel.position = Vector2((viewport_size.x - runtime_notice_panel.size.x) * 0.5, safe_y + header_button_height + 18.0)
	countdown_label.size = Vector2(viewport_size.x - safe_x * 2.0, 86.0)
	countdown_label.position = Vector2(safe_x, viewport_size.y * 0.36 - countdown_label.size.y * 0.5)
	countdown_subtitle_label.size = Vector2(viewport_size.x - safe_x * 2.0, 38.0)
	countdown_subtitle_label.position = Vector2(safe_x, countdown_label.position.y + countdown_label.size.y + 8.0)
	result_panel.size = Vector2(clampf(viewport_size.x - safe_x * 2.0, 340.0, 904.0), clampf(viewport_size.y * 0.27, 180.0, 216.0))
	result_panel.position = Vector2((viewport_size.x - result_panel.size.x) * 0.5, viewport_size.y - safe_y - result_panel.size.y - 24.0)
	result_panel.pivot_offset = result_panel.size * 0.5
	_refresh_touch_pad_visual()


func _ensure_ui_layout() -> void:
	var viewport_size := get_viewport_rect().size
	if viewport_size == Vector2.ZERO:
		return
	if viewport_size != last_viewport_size:
		_layout_ui()


func _setup_audio() -> void:
	ui_sfx_player = AudioStreamPlayer.new()
	action_sfx_player = AudioStreamPlayer.new()
	hazard_sfx_player = AudioStreamPlayer.new()
	result_sfx_player = AudioStreamPlayer.new()
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -15.0

	add_child(ui_sfx_player)
	add_child(action_sfx_player)
	add_child(hazard_sfx_player)
	add_child(result_sfx_player)
	add_child(music_player)

	_register_audio("ui_select", "res://audio/cc0/kenney/common/ui_select.ogg")
	_register_audio("ui_confirm", "res://audio/cc0/kenney/common/ui_confirm.ogg")
	_register_audio("ui_back", "res://audio/cc0/kenney/common/ui_back.ogg")
	_register_audio("chaos_hit", "res://audio/cc0/kenney/chaos-street-arena/chaos_hit.ogg")
	_register_audio("chaos_throw", "res://audio/cc0/kenney/chaos-street-arena/chaos_throw.ogg")
	_register_audio("chaos_break", "res://audio/cc0/kenney/chaos-street-arena/chaos_break.ogg")
	_register_audio("chaos_alarm", "res://audio/cc0/kenney/chaos-street-arena/chaos_alarm.ogg")
	_register_audio("chaos_clear", "res://audio/cc0/kenney/chaos-street-arena/chaos_clear.ogg")
	_register_audio("chaos_fail", "res://audio/cc0/kenney/chaos-street-arena/chaos_fail.ogg")
	_register_audio("chaos_loop", "res://audio/chaos-street-arena/chaos_loop.wav")
	for cue_name in ["chaos_hit", "chaos_throw", "chaos_break", "chaos_alarm", "chaos_style_rank", "chaos_traversal", "chaos_clear", "chaos_fail", "chaos_wood_break", "chaos_metal_break", "chaos_glass_break", "chaos_rubber_break"]:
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


func _sync_music() -> void:
	var stream = audio_streams.get("chaos_loop", null)
	if stream == null:
		return
	var stage_ref := active_stage if not active_stage.is_empty() else preview_stage
	if music_player.stream != stream:
		music_player.stream = stream
	music_player.volume_db = float(stage_ref.get("music_volume_db", -15.0)) if not stage_ref.is_empty() else -15.0
	music_player.pitch_scale = float(stage_ref.get("music_pitch_scale", 1.0)) if not stage_ref.is_empty() else 1.0
	if not music_player.playing:
		music_player.play()


func _apply_touch_button_style(button: Button, fill: Color, font_color: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(fill.r, fill.g, fill.b, 0.78)
	normal.corner_radius_top_left = 18
	normal.corner_radius_top_right = 18
	normal.corner_radius_bottom_left = 18
	normal.corner_radius_bottom_right = 18
	normal.border_width_left = 2
	normal.border_width_top = 2
	normal.border_width_right = 2
	normal.border_width_bottom = 2
	normal.border_color = Color(1.0, 1.0, 1.0, 0.28)
	var hover := normal.duplicate()
	hover.bg_color = Color(fill.r, fill.g, fill.b, 0.86)
	var pressed := normal.duplicate()
	pressed.bg_color = Color(fill.r, fill.g, fill.b, 0.94)
	var disabled := normal.duplicate()
	disabled.bg_color = Color(fill.r, fill.g, fill.b, 0.22)
	disabled.border_color = Color(1.0, 1.0, 1.0, 0.12)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", font_color)
	button.add_theme_color_override("font_hover_color", font_color)
	button.add_theme_color_override("font_pressed_color", font_color)
	button.add_theme_color_override("font_disabled_color", Color(font_color.r, font_color.g, font_color.b, 0.56))
	button.add_theme_font_size_override("font_size", 18)


func _build_touch_meter(button: Button, fill: Color) -> ColorRect:
	var meter := ColorRect.new()
	meter.color = Color(fill.r, fill.g, fill.b, 0.84)
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meter.visible = false
	button.add_child(meter)
	return meter


func _layout_touch_meter(button: Button, meter: ColorRect, ratio: float) -> void:
	if button == null or meter == null:
		return
	var clamped_ratio := clampf(ratio, 0.0, 1.0)
	meter.visible = button.visible and clamped_ratio > 0.0
	meter.position = Vector2(4.0, maxf(button.size.y - 7.0, 0.0))
	meter.size = Vector2(maxf((button.size.x - 8.0) * clamped_ratio, 0.0), 3.0)


func _populate_freeplay_selectors() -> void:
	if freeplay_prop_selector == null or freeplay_npc_selector == null or freeplay_hazard_selector == null:
		return
	var selected_prop := _selected_option_metadata(freeplay_prop_selector, "crate")
	var selected_npc := _selected_option_metadata(freeplay_npc_selector, "panicker")
	var selected_hazard := _selected_option_metadata(freeplay_hazard_selector, "blast_barrel")
	freeplay_prop_selector.clear()
	for index in range(PROP_TYPES.size()):
		var kind: String = PROP_TYPES[index]
		freeplay_prop_selector.add_item(_t("chaos.prop.%s" % kind), index)
		freeplay_prop_selector.set_item_metadata(index, kind)
	_select_option_metadata(freeplay_prop_selector, selected_prop)

	freeplay_npc_selector.clear()
	for index in range(NPC_ARCHETYPES.size()):
		var archetype: String = NPC_ARCHETYPES[index]
		freeplay_npc_selector.add_item(_t("chaos.npc.%s" % archetype), index)
		freeplay_npc_selector.set_item_metadata(index, archetype)
	_select_option_metadata(freeplay_npc_selector, selected_npc)

	freeplay_hazard_selector.clear()
	for index in range(FREEPLAY_HAZARD_TYPES.size()):
		var hazard_type: String = FREEPLAY_HAZARD_TYPES[index]
		freeplay_hazard_selector.add_item(_hazard_name_by_type(hazard_type), index)
		freeplay_hazard_selector.set_item_metadata(index, hazard_type)
	_select_option_metadata(freeplay_hazard_selector, selected_hazard)


func _selected_option_metadata(selector: OptionButton, fallback: String) -> String:
	if selector == null or selector.get_item_count() == 0:
		return fallback
	var selected_index := selector.selected
	if selected_index < 0 or selected_index >= selector.get_item_count():
		selected_index = 0
	var metadata = selector.get_item_metadata(selected_index)
	if metadata == null:
		return fallback
	return str(metadata)


func _select_option_metadata(selector: OptionButton, value: String) -> void:
	if selector == null:
		return
	for index in range(selector.get_item_count()):
		if str(selector.get_item_metadata(index)) == value:
			selector.select(index)
			return
	if selector.get_item_count() > 0:
		selector.select(0)


func _refresh_freeplay_panel() -> void:
	if freeplay_panel == null:
		return
	freeplay_panel.visible = mode == "play" and freeplay_panel_open
	freeplay_button.text = _t("chaos.freeplay.button")
	freeplay_title_label.text = _t("chaos.freeplay.title")
	freeplay_hint_label.text = _t(
		"chaos.freeplay.hint",
		{
			"props": _active_prop_count(),
			"npcs": _active_npc_count(),
			"hazards": _active_hazard_count(),
			"extras": _freeplay_spawn_count(),
			"presets": _saved_array("saved_freeplay_presets").size(),
		}
	)
	freeplay_spawn_prop_button.text = _t("chaos.freeplay.spawn_prop")
	freeplay_spawn_npc_button.text = _t("chaos.freeplay.spawn_npc")
	freeplay_spawn_hazard_button.text = _t("chaos.freeplay.spawn_hazard")
	freeplay_clear_button.text = _t("chaos.freeplay.clear")
	freeplay_preset_button.text = _t("chaos.freeplay.preset")


func _freeplay_spawn_count() -> int:
	var count := 0
	for prop in props:
		var prop_dict: Dictionary = prop
		if bool(prop_dict.get("freeplay_spawned", false)) and bool(prop_dict.get("active", false)):
			count += 1
	for npc in npcs:
		var npc_dict: Dictionary = npc
		if bool(npc_dict.get("freeplay_spawned", false)) and bool(npc_dict.get("active", false)):
			count += 1
	for hazard in hazards:
		var hazard_dict: Dictionary = hazard
		if bool(hazard_dict.get("freeplay_spawned", false)) and bool(hazard_dict.get("active", false)):
			count += 1
	return count


func _play_sfx(cue_name: String) -> void:
	if not sfx_enabled:
		return
	var stream = _sfx_stream(cue_name)
	if stream == null:
		return
	var player := action_sfx_player
	match cue_name:
		"ui_select", "ui_confirm", "ui_back":
			player = ui_sfx_player
		"chaos_alarm":
			player = hazard_sfx_player
		"chaos_style_rank", "chaos_traversal":
			player = action_sfx_player
		"chaos_clear", "chaos_fail":
			player = result_sfx_player
	player.stream = stream
	player.play()


func _play_stage_start_stinger(stage: Dictionary) -> void:
	if stage.is_empty():
		return
	var cue_name := str(stage.get("stage_start_stinger", ""))
	if cue_name.is_empty():
		return
	_play_sfx(cue_name)


func _hide_result_card() -> void:
	result_title_key = ""
	result_summary_key = ""
	result_hint_key = ""
	result_params = {}
	result_pulse = 0.0
	result_backdrop.visible = false
	result_panel.visible = false


func _clear_runtime_notice() -> void:
	runtime_notice_title_key = ""
	runtime_notice_body_key = ""
	runtime_notice_params = {}
	runtime_notice_timer = 0.0
	if runtime_notice_panel != null:
		runtime_notice_panel.visible = false


func _show_runtime_notice(title_key: String, body_key: String, params: Dictionary = {}, duration: float = 2.0) -> void:
	runtime_notice_title_key = title_key
	runtime_notice_body_key = body_key
	runtime_notice_params = params.duplicate(true)
	runtime_notice_timer = maxf(duration, 0.1)
	_refresh_runtime_notice()


func _refresh_runtime_notice() -> void:
	if runtime_notice_panel == null:
		return
	var visible := mode == "play" and runtime_notice_timer > 0.0 and runtime_notice_title_key != ""
	runtime_notice_panel.visible = visible
	if not visible:
		return
	runtime_notice_title_label.text = _t(runtime_notice_title_key, runtime_notice_params)
	runtime_notice_body_label.text = _t(runtime_notice_body_key, runtime_notice_params)


func _refresh_intro_overlay() -> void:
	if countdown_label == null or countdown_subtitle_label == null:
		return
	var visible := mode == "play" and stage_intro_timer > 0.0
	countdown_label.visible = visible
	countdown_subtitle_label.visible = visible
	if not visible:
		return
	countdown_label.text = _t("chaos.intro.ready") if stage_intro_timer > 0.45 else _t("chaos.intro.go")
	countdown_subtitle_label.text = _t(
		"chaos.intro.subtitle",
		{
			"stage": active_stage.get("display_name", "C1-01"),
			"mission_type": _translate_mission_type(_mission_type()),
		}
	)
	var pulse := 0.9 + 0.1 * (0.5 + 0.5 * sin((stage_intro_duration_value - stage_intro_timer) * 9.0))
	countdown_label.modulate = Color(1.0, 1.0, 1.0, pulse)
	countdown_subtitle_label.modulate = Color(1.0, 1.0, 1.0, 0.84 + 0.12 * pulse)


func _hide_pause_overlay() -> void:
	pause_backdrop.visible = false
	pause_panel.visible = false


func _refresh_pause_overlay() -> void:
	if pause_panel == null:
		return
	pause_title_label.text = _t("chaos.pause.title")
	pause_summary_label.text = _t(
		"chaos.pause.summary",
		{
			"stage": active_stage.get("display_name", "C1-01"),
			"score": chaos_score,
			"time": _format_time(mission_time),
			"health": player_health,
		}
	)
	pause_hint_label.text = _t("chaos.pause.hint")
	pause_settings_label.text = _t("chaos.pause.settings")
	pause_resume_button.text = _t("chaos.pause.resume")
	pause_restart_button.text = _t("chaos.pause.restart")
	pause_sfx_button.text = _t("chaos.pause.sfx_on" if sfx_enabled else "chaos.pause.sfx_off")
	pause_shake_button.text = _t("chaos.pause.shake_on" if shake_enabled else "chaos.pause.shake_off")
	pause_haptics_button.text = _t("chaos.pause.haptics_on" if haptics_enabled else "chaos.pause.haptics_off")
	pause_exit_button.text = _t("chaos.pause.exit")
	_apply_touch_button_style(pause_sfx_button, Color("57e3ff") if sfx_enabled else Color("2d3544"), Color("f5f7fc"))
	_apply_touch_button_style(pause_shake_button, Color("ff5fd2") if shake_enabled else Color("f5f7fc"), Color("f5f7fc" if shake_enabled else "10141f"))
	_apply_touch_button_style(pause_haptics_button, Color("b8ff65") if haptics_enabled else Color("2d3544"), Color("10141f") if haptics_enabled else Color("f5f7fc"))


func _pause_game(with_sound: bool = true) -> void:
	if mode != "play":
		return
	mode = "pause"
	_pulse_haptic(16)
	_set_touch_controls_visible(false)
	retry_button.visible = false
	pause_button.visible = false
	pause_backdrop.visible = true
	pause_panel.visible = true
	_refresh_pause_overlay()
	if with_sound:
		_play_sfx("ui_back")
	queue_redraw()


func _resume_game() -> void:
	if mode != "pause":
		return
	mode = "play"
	_hide_pause_overlay()
	_set_touch_controls_visible(true)
	retry_button.visible = true
	pause_button.visible = true
	_play_sfx("ui_confirm")
	_pulse_haptic(14)
	_refresh_touch_action_buttons()
	queue_redraw()


func _present_result_card(title_key: String, summary_key: String, hint_key: String, params: Dictionary) -> void:
	result_title_key = title_key
	result_summary_key = summary_key
	result_hint_key = hint_key
	result_params = params.duplicate(true)
	result_backdrop.visible = true
	result_panel.visible = true
	result_pulse = 1.0
	_refresh_result_card()


func _refresh_result_card() -> void:
	if not result_panel.visible:
		return
	result_title_label.text = _t(result_title_key, result_params)
	result_summary_label.text = _t(result_summary_key, result_params)
	result_hint_label.text = _t(result_hint_key, result_params)


func _move_pad_rect() -> Rect2:
	return Rect2(touch_move_pad.position, touch_move_pad.size)


func _touch_pad_motion_radius() -> float:
	return maxf(touch_move_pad.size.x * 0.315, 52.0)


func _touch_pad_visual_radius() -> float:
	return _touch_pad_motion_radius() * 0.72


func _refresh_touch_pad_visual() -> void:
	if touch_move_nub == null:
		return
	var center := touch_move_pad.position + touch_move_pad.size * 0.5
	touch_move_nub.position = center - touch_move_nub.size * 0.5 + touch_move_vector * _touch_pad_visual_radius()


func _update_touch_move_from_position(position: Vector2) -> void:
	var center := touch_move_pad.position + touch_move_pad.size * 0.5
	var offset := position - center
	var radius := _touch_pad_motion_radius()
	if offset.length() > radius:
		offset = offset.normalized() * radius
	var normalized := offset / radius
	var normalized_length := normalized.length()
	if normalized_length <= touch_deadzone_value:
		touch_move_target = Vector2.ZERO
	else:
		var remapped_length := minf((normalized_length - touch_deadzone_value) / maxf(1.0 - touch_deadzone_value, 0.001), 1.0)
		touch_move_target = normalized.normalized() * remapped_length
	if touch_move_vector == Vector2.ZERO:
		touch_move_vector = touch_move_target
	_refresh_touch_pad_visual()


func _reset_touch_move() -> void:
	touch_move_vector = Vector2.ZERO
	touch_move_target = Vector2.ZERO
	touch_pointer_id = -1
	touch_mouse_drag = false
	_refresh_touch_pad_visual()


func _set_touch_controls_visible(visible: bool) -> void:
	touch_move_pad.visible = visible
	touch_move_nub.visible = visible
	touch_move_label.visible = visible
	touch_punch_button.visible = visible
	touch_kick_button.visible = visible
	touch_grab_button.visible = visible
	spawn_prop_button.visible = visible
	spawn_npc_button.visible = visible
	freeplay_button.visible = visible
	freeplay_panel.visible = visible and freeplay_panel_open
	if not visible:
		freeplay_panel_open = false
		freeplay_panel.visible = false
		_reset_touch_move()
	_refresh_touch_action_buttons()


func _has_held_prop() -> bool:
	if held_prop_index < 0 or held_prop_index >= props.size():
		held_prop_index = -1
		return false
	var held_prop: Dictionary = props[held_prop_index]
	if not bool(held_prop.get("active", false)) or not bool(held_prop.get("carried", false)):
		held_prop_index = -1
		return false
	return true


func _nearest_grabbable_prop_index() -> int:
	var nearest_index := -1
	var nearest_distance := 72.0
	for index in range(props.size()):
		var prop: Dictionary = props[index]
		if not bool(prop.get("active", false)) or bool(prop.get("thrown", false)) or bool(prop.get("carried", false)):
			continue
		var distance_to_player: float = Vector2(prop.get("pos", Vector2.ZERO)).distance_to(player_pos)
		if distance_to_player < nearest_distance:
			nearest_distance = distance_to_player
			nearest_index = index
	return nearest_index


func _active_prop_count() -> int:
	var count := 0
	for prop in props:
		var prop_dict: Dictionary = prop
		if bool(prop_dict.get("active", false)):
			count += 1
	return count


func _active_npc_count() -> int:
	var count := 0
	for npc in npcs:
		var npc_dict: Dictionary = npc
		if bool(npc_dict.get("active", false)):
			count += 1
	return count


func _active_hazard_count() -> int:
	var count := 0
	for hazard in hazards:
		var hazard_dict: Dictionary = hazard
		if bool(hazard_dict.get("active", false)):
			count += 1
	return count


func _refresh_touch_action_buttons() -> void:
	if touch_punch_button == null or touch_kick_button == null or touch_grab_button == null or spawn_prop_button == null or spawn_npc_button == null or freeplay_button == null or freeplay_spawn_hazard_button == null:
		return
	var in_play := mode == "play"
	var can_attack := in_play and attack_cd <= 0.0
	var has_held_prop := in_play and _has_held_prop()
	var can_grab := in_play and (has_held_prop or _nearest_grabbable_prop_index() >= 0)
	var can_spawn_prop := in_play and _active_prop_count() < MAX_FREEPLAY_PROPS
	var can_spawn_npc := in_play and _active_npc_count() < MAX_FREEPLAY_NPCS
	var can_spawn_hazard := in_play and _active_hazard_count() < MAX_FREEPLAY_HAZARDS
	var has_freeplay_extras := in_play and _freeplay_spawn_count() > 0
	var attack_ratio := 1.0 if can_attack else clampf(1.0 - attack_cd / maxf(attack_cd_cap, 0.01), 0.0, 1.0)
	var grab_ratio := 1.0 if has_held_prop else (0.72 if can_grab else 0.0)
	var queued_punch := buffered_attack_timer > 0.0 and buffered_attack_kind == "punch"
	var queued_kick := buffered_attack_timer > 0.0 and buffered_attack_kind == "kick"

	touch_punch_button.disabled = not can_attack
	touch_kick_button.disabled = not can_attack
	touch_grab_button.disabled = not can_grab
	spawn_prop_button.disabled = not can_spawn_prop
	spawn_npc_button.disabled = not can_spawn_npc
	freeplay_button.disabled = not in_play
	freeplay_spawn_prop_button.disabled = not can_spawn_prop
	freeplay_spawn_npc_button.disabled = not can_spawn_npc
	freeplay_spawn_hazard_button.disabled = not can_spawn_hazard
	freeplay_clear_button.disabled = not has_freeplay_extras
	freeplay_preset_button.disabled = not in_play or _active_prop_count() > 14 or _active_npc_count() > 10 or _active_hazard_count() > 3

	touch_punch_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if can_attack or queued_punch else 0.78)
	touch_kick_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if can_attack or queued_kick else 0.78)
	touch_grab_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if can_grab else 0.78)
	spawn_prop_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if can_spawn_prop else 0.70)
	spawn_npc_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if can_spawn_npc else 0.70)
	freeplay_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if in_play else 0.70)
	freeplay_spawn_prop_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if can_spawn_prop else 0.70)
	freeplay_spawn_npc_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if can_spawn_npc else 0.70)
	freeplay_spawn_hazard_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if can_spawn_hazard else 0.70)
	freeplay_clear_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if has_freeplay_extras else 0.70)
	freeplay_preset_button.modulate = Color(1.0, 1.0, 1.0, 1.0 if not freeplay_preset_button.disabled else 0.70)
	for action_button in [touch_punch_button, touch_kick_button, touch_grab_button, spawn_prop_button, spawn_npc_button, freeplay_button]:
		var button: Button = action_button
		button.pivot_offset = button.size * 0.5
	var punch_scale := _director_touch_scale("punch", 1.04 if queued_punch else 1.0)
	var kick_scale := _director_touch_scale("kick", 1.04 if queued_kick else 1.0)
	var grab_base := 1.06 if has_held_prop else (1.0 if can_grab else 0.96)
	var freeplay_base := 1.05 if freeplay_panel_open else 1.0
	touch_punch_button.scale = Vector2.ONE * punch_scale
	touch_kick_button.scale = Vector2.ONE * kick_scale
	touch_grab_button.scale = Vector2.ONE * _director_touch_scale("grab", grab_base)
	spawn_prop_button.scale = Vector2.ONE * _director_touch_scale("freeplay", 1.0)
	spawn_npc_button.scale = Vector2.ONE * _director_touch_scale("freeplay", 1.0)
	freeplay_button.scale = Vector2.ONE * _director_touch_scale("freeplay", freeplay_base)

	touch_punch_button.text = _t("chaos.touch.punch")
	touch_kick_button.text = _t("chaos.touch.kick")
	touch_grab_button.text = _t("chaos.touch.throw") if has_held_prop else _t("chaos.touch.grab")
	spawn_prop_button.text = _t("chaos.touch.spawn_prop")
	spawn_npc_button.text = _t("chaos.touch.spawn_npc")
	_refresh_freeplay_panel()
	_layout_touch_meter(touch_punch_button, touch_punch_meter, attack_ratio)
	_layout_touch_meter(touch_kick_button, touch_kick_meter, attack_ratio)
	_layout_touch_meter(touch_grab_button, touch_grab_meter, grab_ratio)


func _director_touch_scale(kind: String, base_scale: float) -> float:
	if director_pulse_timer <= 0.0:
		return base_scale
	var t := clampf(director_pulse_timer, 0.0, 1.0)
	match director_pulse_kind:
		"impact":
			if kind in ["punch", "kick", "grab"]:
				return maxf(base_scale, 1.0 + 0.07 * t)
		"freeplay":
			if kind == "freeplay":
				return maxf(base_scale, 1.0 + 0.08 * t)
		"clear":
			return maxf(base_scale, 1.0 + 0.05 * t)
		"fail":
			return maxf(base_scale, 1.0 + 0.045 * t)
	return base_scale


func _tick_combo(delta: float) -> void:
	if combo_timer <= 0.0:
		return
	combo_timer = maxf(combo_timer - delta, 0.0)
	if combo_timer <= 0.0:
		combo_count = 0


func _register_combo(base_bonus: int = 2) -> void:
	combo_count = combo_count + 1 if combo_timer > 0.0 else 1
	combo_timer = combo_window_value
	combo_peak = max(combo_peak, combo_count)
	if combo_count >= 2:
		var combo_bonus: int = min((combo_count - 1) * base_bonus, 18)
		chaos_score += combo_bonus
		_spawn_impact_ring(player_pos + player_facing * 18.0, Color("b8ff65"))
	if combo_count >= 3:
		style_rank_level = clampi(int(ceil(float(combo_count) / 2.0)), 2, 7)
		style_rank_pos = player_pos + player_facing * 42.0 + Vector2(0.0, -34.0)
		style_rank_timer = 0.72
		_pulse_haptic(22)
		_play_sfx("chaos_style_rank")
		if combo_count % 6 == 0:
			_play_sfx("chaos_alarm")


func _break_combo() -> void:
	combo_timer = 0.0
	combo_count = 0


func _add_shake(amount: float) -> void:
	if amount >= 8.0:
		_pulse_haptic(58, true)
	elif amount >= 4.0:
		_pulse_haptic(28)
	elif amount >= 2.0:
		_pulse_haptic(14)
	if not shake_enabled:
		return
	screen_shake = maxf(screen_shake, amount)


func _process(delta: float) -> void:
	_ensure_ui_layout()
	_sync_chaos_3d_scene()
	if smoke_test_enabled:
		_tick_smoke_metrics(delta)
	if _tick_store_capture_frame():
		return
	var touch_blend := minf(delta * (touch_smooth_active_value if touch_move_target != Vector2.ZERO else touch_smooth_release_value), 1.0)
	touch_move_vector = touch_move_vector.lerp(touch_move_target, touch_blend)
	if touch_move_target == Vector2.ZERO and touch_move_vector.length() <= 0.02:
		touch_move_vector = Vector2.ZERO
	_refresh_touch_pad_visual()
	_tick_feedback(delta)
	if smoke_test_enabled:
		_tick_smoke_test(delta)
	if mode == "pause":
		_refresh_pause_overlay()
		_refresh_runtime_notice()
		_refresh_intro_overlay()
		return
	if mode != "play":
		_refresh_touch_action_buttons()
		_refresh_runtime_notice()
		_refresh_intro_overlay()
		return
	if stage_intro_timer > 0.0:
		stage_intro_timer = maxf(stage_intro_timer - delta, 0.0)
		_refresh_touch_action_buttons()
		_update_play_labels()
		_refresh_runtime_notice()
		_refresh_intro_overlay()
		queue_redraw()
		return

	mission_time += delta
	attack_cd = maxf(attack_cd - delta, 0.0)
	buffered_attack_timer = maxf(buffered_attack_timer - delta, 0.0)
	if buffered_attack_timer <= 0.0:
		buffered_attack_kind = ""
	player_hit_cd = maxf(player_hit_cd - delta, 0.0)
	_tick_combo(delta)

	var input_vector: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") + touch_move_vector
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()
	if input_vector.length() > 0.0:
		player_facing = input_vector.normalized()
	player_pos += input_vector * PLAYER_SPEED * _movement_multiplier_at(player_pos, false) * delta
	player_pos.x = clampf(player_pos.x, ARENA_RECT.position.x, ARENA_RECT.position.x + ARENA_RECT.size.x)
	player_pos.y = clampf(player_pos.y, ARENA_RECT.position.y, ARENA_RECT.position.y + ARENA_RECT.size.y)
	if attack_cd <= 0.0 and buffered_attack_timer > 0.0 and buffered_attack_kind != "":
		var queued_attack_kind := buffered_attack_kind
		buffered_attack_kind = ""
		buffered_attack_timer = 0.0
		_try_attack(queued_attack_kind)

	_update_hazards(delta)
	_update_props(delta)
	_update_npcs(delta)
	_tick_runtime_events()

	if _mission_complete():
		_win_stage()
		return
	if player_health <= 0:
		_fail_stage()
		return

	_refresh_touch_action_buttons()
	_update_play_labels()
	_refresh_runtime_notice()
	_refresh_intro_overlay()
	queue_redraw()


func _tick_smoke_metrics(delta: float) -> void:
	smoke_metrics["frames"] = int(smoke_metrics.get("frames", 0)) + 1
	smoke_metrics["delta_total"] = float(smoke_metrics.get("delta_total", 0.0)) + delta
	smoke_metrics["delta_max"] = maxf(float(smoke_metrics.get("delta_max", 0.0)), delta)
	smoke_metrics["impact_peak"] = maxi(int(smoke_metrics.get("impact_peak", 0)), impact_rings.size())
	smoke_metrics["debris_peak"] = maxi(int(smoke_metrics.get("debris_peak", 0)), debris_shards.size())
	smoke_metrics["props_peak"] = maxi(int(smoke_metrics.get("props_peak", 0)), props.size())
	smoke_metrics["npcs_peak"] = maxi(int(smoke_metrics.get("npcs_peak", 0)), npcs.size())
	smoke_metrics["hazards_peak"] = maxi(int(smoke_metrics.get("hazards_peak", 0)), hazards.size())
	smoke_metrics["chaos3d_debris_peak"] = maxi(int(smoke_metrics.get("chaos3d_debris_peak", 0)), _visible_chaos3d_debris_count())
	smoke_metrics["chaos3d_dressing_visible"] = maxi(int(smoke_metrics.get("chaos3d_dressing_visible", 0)), _visible_chaos3d_dressing_count())
	smoke_metrics["chaos3d_district_skyline_visible"] = maxi(int(smoke_metrics.get("chaos3d_district_skyline_visible", 0)), _visible_chaos3d_district_skyline_count())
	smoke_metrics["chaos3d_mission_setpieces_visible"] = maxi(int(smoke_metrics.get("chaos3d_mission_setpieces_visible", 0)), _visible_chaos3d_mission_setpiece_count())
	smoke_metrics["chaos3d_prop_detail_visible"] = maxi(int(smoke_metrics.get("chaos3d_prop_detail_visible", 0)), _visible_chaos3d_prop_detail_count())
	smoke_metrics["chaos3d_npc_detail_visible"] = maxi(int(smoke_metrics.get("chaos3d_npc_detail_visible", 0)), _visible_chaos3d_npc_detail_count())
	smoke_metrics["chaos3d_combat_telegraphs_visible"] = maxi(int(smoke_metrics.get("chaos3d_combat_telegraphs_visible", 0)), _visible_chaos3d_combat_telegraph_count())
	smoke_metrics["chaos3d_npc_action_rig_visible"] = maxi(int(smoke_metrics.get("chaos3d_npc_action_rig_visible", 0)), _visible_chaos3d_npc_action_rig_count())
	smoke_metrics["chaos3d_attack_phase_trails_visible"] = maxi(int(smoke_metrics.get("chaos3d_attack_phase_trails_visible", 0)), _visible_chaos3d_attack_phase_trail_count())
	smoke_metrics["chaos3d_sandbox_interactables_visible"] = maxi(int(smoke_metrics.get("chaos3d_sandbox_interactables_visible", 0)), _visible_chaos3d_sandbox_interactable_count())
	smoke_metrics["chaos3d_arena_phase_hazards_visible"] = maxi(int(smoke_metrics.get("chaos3d_arena_phase_hazards_visible", 0)), _visible_chaos3d_arena_phase_hazard_count())
	smoke_metrics["chaos3d_city_traffic_visible"] = maxi(int(smoke_metrics.get("chaos3d_city_traffic_visible", 0)), _visible_chaos3d_city_traffic_count())
	smoke_metrics["chaos3d_sandbox_encounter_visible"] = maxi(int(smoke_metrics.get("chaos3d_sandbox_encounter_visible", 0)), _visible_chaos3d_sandbox_encounter_count())
	smoke_metrics["chaos3d_sandbox_traversal_visible"] = maxi(int(smoke_metrics.get("chaos3d_sandbox_traversal_visible", 0)), _visible_chaos3d_sandbox_traversal_count())
	smoke_metrics["chaos3d_traversal_audio_pulses_visible"] = maxi(int(smoke_metrics.get("chaos3d_traversal_audio_pulses_visible", 0)), _visible_chaos3d_traversal_audio_pulse_count())
	smoke_metrics["chaos3d_objective_beacons_visible"] = maxi(int(smoke_metrics.get("chaos3d_objective_beacons_visible", 0)), _visible_chaos3d_objective_beacon_count())
	smoke_metrics["chaos3d_objective_momentum_level"] = maxi(int(smoke_metrics.get("chaos3d_objective_momentum_level", 0)), _chaos3d_current_objective_momentum_level())
	smoke_metrics["chaos3d_objective_interaction_cues_visible"] = maxi(int(smoke_metrics.get("chaos3d_objective_interaction_cues_visible", 0)), _visible_chaos3d_objective_interaction_count())
	smoke_metrics["chaos3d_player_stunt_rig_visible"] = maxi(int(smoke_metrics.get("chaos3d_player_stunt_rig_visible", 0)), _visible_chaos3d_player_stunt_rig_count())
	smoke_metrics["destroyed_peak"] = maxi(int(smoke_metrics.get("destroyed_peak", 0)), destroyed_props)
	smoke_metrics["defeated_peak"] = maxi(int(smoke_metrics.get("defeated_peak", 0)), defeated_npcs)
	smoke_metrics["combo_peak"] = maxi(int(smoke_metrics.get("combo_peak", 0)), combo_peak)


func _smoke_steps() -> Array[Dictionary]:
	return [
		{"name": "freeplay_spawn_panel", "stage_id": 1},
		{"name": "impact_break_telemetry", "stage_id": 1},
		{"name": "thrown_prop_hit", "stage_id": 1},
		{"name": "pause_restart_persistence", "stage_id": 1},
		{"name": "escape_notice_clear", "stage_id": 5},
		{"name": "boss_focus_clear", "stage_id": 6},
		{"name": "low_hp_fail", "stage_id": 4},
		{"name": "stress_stage_120", "stage_id": 120},
	]


func _start_smoke_test() -> void:
	smoke_results.clear()
	smoke_failures.clear()
	smoke_step_index = -1
	_advance_smoke_step()


func _advance_smoke_step() -> void:
	smoke_step_index += 1
	smoke_phase = ""
	smoke_phase_timer = 0.0
	smoke_timeout_timer = 0.0
	if smoke_step_index >= _smoke_steps().size():
		_finish_smoke_test()
		return
	var step: Dictionary = _smoke_steps()[smoke_step_index]
	_start_stage(int(step.get("stage_id", 1)))
	smoke_phase = "intro"


func _tick_smoke_test(delta: float) -> void:
	if not smoke_test_enabled or smoke_step_index < 0 or smoke_step_index >= _smoke_steps().size():
		return
	smoke_phase_timer = maxf(smoke_phase_timer - delta, 0.0)
	smoke_timeout_timer += delta
	if smoke_timeout_timer > 14.0:
		_smoke_mark_failure("timeout in %s" % _smoke_steps()[smoke_step_index].get("name", "unknown"))
		return

	var step: Dictionary = _smoke_steps()[smoke_step_index]
	var step_name: String = str(step.get("name", ""))
	match step_name:
		"freeplay_spawn_panel":
			_run_smoke_freeplay_spawn_step()
		"impact_break_telemetry":
			_run_smoke_impact_break_step()
		"thrown_prop_hit":
			_run_smoke_thrown_prop_hit_step()
		"pause_restart_persistence":
			_run_smoke_pause_restart_step()
		"escape_notice_clear":
			_run_smoke_escape_step()
		"boss_focus_clear":
			_run_smoke_boss_step()
		"low_hp_fail":
			_run_smoke_fail_step()
		"stress_stage_120":
			_run_smoke_stress_step()


func _run_smoke_freeplay_spawn_step() -> void:
	if smoke_phase == "intro" and mode == "play" and stage_intro_timer <= 0.0:
		var initial_props := _active_prop_count()
		var initial_npcs := _active_npc_count()
		_on_freeplay_button_pressed()
		if not freeplay_panel_open or not freeplay_panel.visible:
			_smoke_mark_failure("freeplay panel did not open")
			return
		var initial_hazards := _active_hazard_count()
		_select_option_metadata(freeplay_prop_selector, "arcade_cabinet")
		_select_option_metadata(freeplay_npc_selector, "thrower")
		_select_option_metadata(freeplay_hazard_selector, "shockwave_pad")
		_on_freeplay_spawn_prop_pressed()
		_on_freeplay_spawn_npc_pressed()
		_on_freeplay_spawn_hazard_pressed()
		_sync_chaos_3d_scene(true)
		_tick_smoke_metrics(0.0)
		var dressing_visible := _visible_chaos3d_dressing_count()
		if dressing_visible < MIN_CHAOS3D_DRESSING_NODES or chaos3d_accent_lights.size() < 4:
			_smoke_mark_failure("3d arena dressing did not build enough visible setpiece nodes")
			return
		var district_skyline_visible := _visible_chaos3d_district_skyline_count()
		var district_skyline_sample := _smoke_chaos3d_district_skyline_sample()
		if district_skyline_visible < MIN_CHAOS3D_DISTRICT_SKYLINE_NODES or int(district_skyline_sample.get("family_count", 0)) < CHAOS3D_DISTRICT_SKYLINE_FAMILIES.size():
			_smoke_mark_failure("3d district skyline coverage or family variety regressed")
			return
		var mission_setpieces_visible := _visible_chaos3d_mission_setpiece_count()
		var mission_setpiece_sample := _smoke_chaos3d_mission_setpiece_sample()
		if mission_setpieces_visible < MIN_CHAOS3D_MISSION_SETPIECES or int(mission_setpiece_sample.get("family_count", 0)) < 4:
			_smoke_mark_failure("3d mission setpieces did not build enough visible or varied mission identity nodes")
			return
		var prop_detail_visible := _visible_chaos3d_prop_detail_count()
		var npc_detail_visible := _visible_chaos3d_npc_detail_count()
		if prop_detail_visible < MIN_CHAOS3D_PROP_DETAIL_NODES or npc_detail_visible < MIN_CHAOS3D_NPC_DETAIL_NODES:
			_smoke_mark_failure("3d prop or npc detail mesh coverage regressed")
			return
		var combat_telegraph_visible := _visible_chaos3d_combat_telegraph_count()
		var combat_telegraph_sample := _smoke_chaos3d_combat_telegraph_sample()
		if combat_telegraph_visible < MIN_CHAOS3D_COMBAT_TELEGRAPHS or int(combat_telegraph_sample.get("family_count", 0)) < 5:
			_smoke_mark_failure("3d combat telegraph coverage or family variety regressed")
			return
		var npc_action_rig_visible := _visible_chaos3d_npc_action_rig_count()
		var npc_action_rig_sample := _smoke_chaos3d_npc_action_rig_sample()
		if npc_action_rig_visible < MIN_CHAOS3D_NPC_ACTION_RIG_NODES or int(npc_action_rig_sample.get("family_count", 0)) < 5:
			_smoke_mark_failure("3d npc action rig coverage or family variety regressed")
			return
		var attack_phase_trails_visible := _visible_chaos3d_attack_phase_trail_count()
		var attack_phase_trail_sample := _smoke_chaos3d_attack_phase_trail_sample()
		if attack_phase_trails_visible < MIN_CHAOS3D_ATTACK_PHASE_TRAILS or int(attack_phase_trail_sample.get("family_count", 0)) < 5:
			_smoke_mark_failure("3d attack phase trail coverage or family variety regressed")
			return
		var sandbox_interactables_visible := _visible_chaos3d_sandbox_interactable_count()
		var sandbox_interactable_sample := _smoke_chaos3d_sandbox_interactable_sample()
		if sandbox_interactables_visible < MIN_CHAOS3D_SANDBOX_INTERACTABLES or int(sandbox_interactable_sample.get("family_count", 0)) < CHAOS3D_SANDBOX_INTERACTABLE_FAMILIES.size():
			_smoke_mark_failure("3d sandbox interactable coverage or family variety regressed")
			return
		var city_traffic_visible := _visible_chaos3d_city_traffic_count()
		var city_traffic_sample := _smoke_chaos3d_city_traffic_sample()
		if city_traffic_visible < MIN_CHAOS3D_CITY_TRAFFIC_NODES or int(city_traffic_sample.get("family_count", 0)) < CHAOS3D_CITY_TRAFFIC_FAMILIES.size():
			_smoke_mark_failure("3d city traffic/playground motion coverage or family variety regressed")
			return
		var arena_phase_hazards_visible := _visible_chaos3d_arena_phase_hazard_count()
		var arena_phase_hazard_sample := _smoke_chaos3d_arena_phase_hazard_sample()
		if arena_phase_hazards_visible < MIN_CHAOS3D_ARENA_PHASE_HAZARDS or int(arena_phase_hazard_sample.get("family_count", 0)) < CHAOS3D_ARENA_PHASE_FAMILIES.size():
			_smoke_mark_failure("3d arena phase hazard coverage or family variety regressed")
			return
		var sandbox_encounter_visible := _visible_chaos3d_sandbox_encounter_count()
		var sandbox_encounter_sample := _smoke_chaos3d_sandbox_encounter_sample()
		if sandbox_encounter_visible < MIN_CHAOS3D_SANDBOX_ENCOUNTER_NODES or int(sandbox_encounter_sample.get("family_count", 0)) < CHAOS3D_SANDBOX_ENCOUNTER_FAMILIES.size():
			_smoke_mark_failure("3d sandbox encounter director coverage or family variety regressed")
			return
		var sandbox_traversal_visible := _visible_chaos3d_sandbox_traversal_count()
		var sandbox_traversal_sample := _smoke_chaos3d_sandbox_traversal_sample()
		if sandbox_traversal_visible < MIN_CHAOS3D_SANDBOX_TRAVERSAL_NODES or int(sandbox_traversal_sample.get("family_count", 0)) < CHAOS3D_SANDBOX_TRAVERSAL_FAMILIES.size():
			_smoke_mark_failure("3d sandbox traversal/verticality coverage or family variety regressed")
			return
		var traversal_audio_pulses_visible := _visible_chaos3d_traversal_audio_pulse_count()
		if traversal_audio_pulses_visible < MIN_CHAOS3D_TRAVERSAL_AUDIO_PULSES:
			_smoke_mark_failure("3d traversal audio pulse coverage regressed")
			return
		var objective_beacons_visible := _visible_chaos3d_objective_beacon_count()
		if objective_beacons_visible < MIN_CHAOS3D_OBJECTIVE_BEACONS:
			_smoke_mark_failure("3d mission objective beacon coverage regressed")
			return
		var objective_momentum_level := _chaos3d_current_objective_momentum_level()
		var objective_interaction_cues_visible := _visible_chaos3d_objective_interaction_count()
		if objective_interaction_cues_visible < MIN_CHAOS3D_OBJECTIVE_INTERACTION_CUES:
			_smoke_mark_failure("3d objective interaction cue coverage regressed")
			return
		var player_stunt_rig_visible := _visible_chaos3d_player_stunt_rig_count()
		var player_stunt_rig_sample := _smoke_chaos3d_player_stunt_rig_sample()
		if player_stunt_rig_visible < MIN_CHAOS3D_PLAYER_STUNT_RIG_NODES or int(player_stunt_rig_sample.get("family_count", 0)) < CHAOS3D_PLAYER_STUNT_FAMILIES.size():
			_smoke_mark_failure("3d player stunt rig coverage or family variety regressed")
			return
		var after_direct_spawn := _freeplay_spawn_count()
		if after_direct_spawn < 3:
			_smoke_mark_failure("freeplay direct spawn did not create prop, npc, and hazard")
			return
		if _active_hazard_count() <= initial_hazards:
			_smoke_mark_failure("freeplay hazard spawn did not increase active hazard count")
			return
		_on_freeplay_preset_pressed()
		_tick_smoke_metrics(0.0)
		var peak_extras := _freeplay_spawn_count()
		if _active_prop_count() <= initial_props or _active_npc_count() <= initial_npcs:
			_smoke_mark_failure("freeplay spawn did not increase active entity counts")
			return
		_on_freeplay_clear_pressed()
		if _freeplay_spawn_count() != 0:
			_smoke_mark_failure("freeplay clear did not remove spawned extras")
			return
		_smoke_record_success(
			{
				"initial_props": initial_props,
				"initial_npcs": initial_npcs,
				"initial_hazards": initial_hazards,
				"direct_spawn_extras": after_direct_spawn,
				"peak_extras": peak_extras,
				"panel_open": freeplay_panel_open,
				"chaos3d_dressing_visible": dressing_visible,
				"chaos3d_accent_lights": chaos3d_accent_lights.size(),
				"chaos3d_district_skyline_visible": district_skyline_visible,
				"chaos3d_district_skyline_sample": district_skyline_sample,
				"chaos3d_mission_setpieces_visible": mission_setpieces_visible,
				"chaos3d_mission_setpiece_sample": mission_setpiece_sample,
				"chaos3d_prop_detail_visible": prop_detail_visible,
				"chaos3d_npc_detail_visible": npc_detail_visible,
				"chaos3d_combat_telegraphs_visible": combat_telegraph_visible,
				"chaos3d_combat_telegraph_sample": combat_telegraph_sample,
				"chaos3d_npc_action_rig_visible": npc_action_rig_visible,
				"chaos3d_npc_action_rig_sample": npc_action_rig_sample,
				"chaos3d_attack_phase_trails_visible": attack_phase_trails_visible,
				"chaos3d_attack_phase_trail_sample": attack_phase_trail_sample,
				"chaos3d_sandbox_interactables_visible": sandbox_interactables_visible,
				"chaos3d_sandbox_interactable_sample": sandbox_interactable_sample,
				"chaos3d_city_traffic_visible": city_traffic_visible,
				"chaos3d_city_traffic_sample": city_traffic_sample,
				"chaos3d_arena_phase_hazards_visible": arena_phase_hazards_visible,
				"chaos3d_arena_phase_hazard_sample": arena_phase_hazard_sample,
				"chaos3d_sandbox_encounter_visible": sandbox_encounter_visible,
				"chaos3d_sandbox_encounter_sample": sandbox_encounter_sample,
				"chaos3d_sandbox_traversal_visible": sandbox_traversal_visible,
				"chaos3d_sandbox_traversal_sample": sandbox_traversal_sample,
				"chaos3d_traversal_audio_pulses_visible": traversal_audio_pulses_visible,
				"chaos3d_objective_beacons_visible": objective_beacons_visible,
				"chaos3d_objective_momentum_level": objective_momentum_level,
				"chaos3d_objective_interaction_cues_visible": objective_interaction_cues_visible,
				"chaos3d_player_stunt_rig_visible": player_stunt_rig_visible,
				"chaos3d_player_stunt_rig_sample": player_stunt_rig_sample,
			}
		)


func _run_smoke_impact_break_step() -> void:
	if smoke_phase == "intro" and mode == "play" and stage_intro_timer <= 0.0:
		var prop_index := _smoke_first_active_prop_index()
		if prop_index < 0:
			_smoke_mark_failure("impact telemetry stage did not spawn an active prop")
			return
		var destroyed_before := destroyed_props
		var score_before := chaos_score
		var impact_before := impact_rings.size()
		var debris_before := debris_shards.size()
		var combo_before := combo_count
		var prop_kind := str(props[prop_index].get("kind", "crate"))
		_damage_prop(prop_index, 99, true)
		_sync_chaos_3d_scene(true)
		_tick_smoke_metrics(0.0)
		var prop_after: Dictionary = props[prop_index]
		if bool(prop_after.get("active", true)):
			_smoke_mark_failure("impact telemetry prop did not break")
			return
		if destroyed_props <= destroyed_before or chaos_score <= score_before:
			_smoke_mark_failure("impact telemetry did not increase destruction score")
			return
		if impact_rings.size() <= impact_before or debris_shards.size() <= debris_before:
			_smoke_mark_failure("impact telemetry did not create impact and debris feedback")
			return
		if _visible_chaos3d_debris_count() <= 0:
			_smoke_mark_failure("impact telemetry did not create visible 3d debris")
			return
		if combo_count <= combo_before:
			_smoke_mark_failure("impact telemetry did not register combo progress")
			return
		_smoke_record_success(
			{
				"prop_kind": prop_kind,
				"destroyed_before": destroyed_before,
				"destroyed_after": destroyed_props,
				"score_delta": chaos_score - score_before,
				"impact_delta": impact_rings.size() - impact_before,
				"debris_delta": debris_shards.size() - debris_before,
				"chaos3d_debris_visible": _visible_chaos3d_debris_count(),
				"combo_before": combo_before,
				"combo_after": combo_count,
			}
		)


func _run_smoke_thrown_prop_hit_step() -> void:
	if smoke_phase == "intro" and mode == "play" and stage_intro_timer <= 0.0:
		player_pos = Vector2(300.0, 520.0)
		player_facing = Vector2.RIGHT
		if not _spawn_freeplay_prop("crate", false):
			_smoke_mark_failure("throw smoke could not spawn a prop")
			return
		var prop_index := props.size() - 1
		if not _spawn_freeplay_npc("runner", false):
			_smoke_mark_failure("throw smoke could not spawn an npc")
			return
		var npc_index := npcs.size() - 1

		var prop: Dictionary = props[prop_index]
		prop["pos"] = player_pos + player_facing * 22.0
		prop["carried"] = true
		prop["thrown"] = false
		prop["active"] = true
		prop["vel"] = Vector2.ZERO
		props[prop_index] = prop
		held_prop_index = prop_index

		var npc: Dictionary = npcs[npc_index]
		npc["pos"] = player_pos + player_facing * 94.0
		npc["health"] = 3
		npc["active"] = true
		npc["boss"] = false
		npc["state"] = "panic"
		npcs[npc_index] = npc

		var npc_health_before := int(npc.get("health", 0))
		var score_before := chaos_score
		var impact_before := impact_rings.size()
		var debris_before := debris_shards.size()
		_throw_held_prop()
		_update_props(0.12)
		_tick_smoke_metrics(0.0)

		var prop_after: Dictionary = props[prop_index]
		var npc_after: Dictionary = npcs[npc_index]
		var npc_health_after := int(npc_after.get("health", 0))
		if bool(prop_after.get("active", true)) or bool(prop_after.get("thrown", false)):
			_smoke_mark_failure("thrown prop did not deactivate after npc hit")
			return
		if npc_health_after >= npc_health_before:
			_smoke_mark_failure("thrown prop did not damage npc")
			return
		if chaos_score <= score_before or impact_rings.size() <= impact_before or debris_shards.size() <= debris_before:
			_smoke_mark_failure("thrown prop hit did not create score and feedback")
			return
		_smoke_record_success(
			{
				"npc_health_before": npc_health_before,
				"npc_health_after": npc_health_after,
				"score_delta": chaos_score - score_before,
				"impact_delta": impact_rings.size() - impact_before,
				"debris_delta": debris_shards.size() - debris_before,
			}
		)


func _run_smoke_pause_restart_step() -> void:
	if smoke_phase == "intro" and mode == "play" and stage_intro_timer <= 0.0:
		_pause_game(false)
		smoke_phase = "toggle_pause"
		smoke_phase_timer = 0.05
	elif smoke_phase == "toggle_pause" and mode == "pause" and smoke_phase_timer <= 0.0:
		var previous_sfx := sfx_enabled
		var previous_shake := shake_enabled
		var previous_haptics := haptics_enabled
		_on_pause_sfx_pressed()
		_on_pause_shake_pressed()
		_on_pause_haptics_pressed()
		var sfx_saved := _saved_bool("sfx_enabled", previous_sfx)
		var shake_saved := _saved_bool("shake_enabled", previous_shake)
		var haptics_saved := _saved_bool("haptics_enabled", previous_haptics)
		if sfx_saved == previous_sfx or shake_saved == previous_shake or haptics_saved == previous_haptics:
			_smoke_mark_failure("pause toggles did not persist")
			return
		_on_pause_sfx_pressed()
		_on_pause_shake_pressed()
		_on_pause_haptics_pressed()
		_resume_game()
		smoke_phase = "focus_pause"
		smoke_phase_timer = 0.05
	elif smoke_phase == "focus_pause" and mode == "play" and smoke_phase_timer <= 0.0:
		_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		if mode != "pause":
			_smoke_mark_failure("focus loss did not pause the mission")
			return
		smoke_phase = "restart"
		smoke_phase_timer = 0.05
	elif smoke_phase == "restart" and mode == "pause" and smoke_phase_timer <= 0.0:
		_on_pause_restart_pressed()
		smoke_phase = "clear"
	elif smoke_phase == "clear" and mode == "play" and stage_intro_timer <= 0.0:
		_smoke_force_complete_current_stage()
		smoke_phase = "await_result"
	elif smoke_phase == "await_result" and mode == "menu" and result_panel.visible:
		var best_medal := _get_best_medal(1)
		var best_score := _get_best_score(1)
		var cleared := bool(_saved_dict("cleared_missions").get("1", false))
		if not cleared and best_score <= 0:
			_smoke_mark_failure("restart flow did not record a clear result")
			return
		_smoke_record_success(
			{
				"best_medal": best_medal,
				"best_score": best_score,
				"cleared": cleared,
			}
		)


func _run_smoke_escape_step() -> void:
	if smoke_phase == "intro" and mode == "play" and stage_intro_timer <= 0.0:
		chaos_score = int(active_stage.get("escape_threshold", 0))
		_tick_runtime_events()
		if not escape_exit_notice_shown:
			_smoke_mark_failure("escape threshold did not open the exit notice")
			return
		player_pos = EXIT_RECT.get_center()
		smoke_phase = "await_result"
	elif smoke_phase == "await_result" and mode == "menu" and result_panel.visible:
		_smoke_record_success({"escape_notice": escape_exit_notice_shown})


func _run_smoke_boss_step() -> void:
	if smoke_phase == "intro" and mode == "play" and stage_intro_timer <= 0.0:
		var boss_found := false
		for npc_index in range(npcs.size()):
			var npc: Dictionary = npcs[npc_index]
			if bool(npc.get("active", false)) and bool(npc.get("boss", false)):
				_damage_npc(npc_index, 99, Vector2.RIGHT, false)
				boss_found = true
				break
		if not boss_found:
			_smoke_mark_failure("boss mission did not spawn a boss")
			return
		smoke_phase = "await_result"
	elif smoke_phase == "await_result" and mode == "menu" and result_panel.visible:
		_smoke_record_success({"boss_alive_after": _boss_alive()})


func _run_smoke_fail_step() -> void:
	if smoke_phase == "intro" and mode == "play" and stage_intro_timer <= 0.0:
		player_health = 0
		smoke_phase = "await_result"
	elif smoke_phase == "await_result" and mode == "menu" and result_panel.visible:
		_smoke_record_success({"fail_reason": _fail_reason_text()})


func _run_smoke_stress_step() -> void:
	if smoke_phase == "intro" and mode == "play" and stage_intro_timer <= 0.0:
		smoke_phase = "soak"
		smoke_phase_timer = 2.2
	elif smoke_phase == "soak" and mode == "play":
		player_pos = Vector2(
			ARENA_RECT.position.x + ARENA_RECT.size.x * (0.35 + 0.22 * sin(mission_time * 1.8)),
			ARENA_RECT.position.y + ARENA_RECT.size.y * (0.46 + 0.18 * cos(mission_time * 2.3))
		)
		player_facing = Vector2.RIGHT.rotated(mission_time * 1.7)
		if smoke_phase_timer <= 0.0:
			_smoke_force_complete_current_stage()
			smoke_phase = "await_result"
	elif smoke_phase == "await_result" and mode == "menu" and result_panel.visible:
		_smoke_record_success(
			{
				"impact_peak": int(smoke_metrics.get("impact_peak", 0)),
				"props_peak": int(smoke_metrics.get("props_peak", 0)),
				"npcs_peak": int(smoke_metrics.get("npcs_peak", 0)),
				"hazards_peak": int(smoke_metrics.get("hazards_peak", 0)),
				"chaos3d_debris_peak": int(smoke_metrics.get("chaos3d_debris_peak", 0)),
				"chaos3d_dressing_visible": int(smoke_metrics.get("chaos3d_dressing_visible", 0)),
				"chaos3d_district_skyline_visible": int(smoke_metrics.get("chaos3d_district_skyline_visible", 0)),
				"chaos3d_mission_setpieces_visible": int(smoke_metrics.get("chaos3d_mission_setpieces_visible", 0)),
				"chaos3d_prop_detail_visible": int(smoke_metrics.get("chaos3d_prop_detail_visible", 0)),
				"chaos3d_npc_detail_visible": int(smoke_metrics.get("chaos3d_npc_detail_visible", 0)),
				"chaos3d_combat_telegraphs_visible": int(smoke_metrics.get("chaos3d_combat_telegraphs_visible", 0)),
				"chaos3d_npc_action_rig_visible": int(smoke_metrics.get("chaos3d_npc_action_rig_visible", 0)),
				"chaos3d_attack_phase_trails_visible": int(smoke_metrics.get("chaos3d_attack_phase_trails_visible", 0)),
					"chaos3d_sandbox_interactables_visible": int(smoke_metrics.get("chaos3d_sandbox_interactables_visible", 0)),
					"chaos3d_arena_phase_hazards_visible": int(smoke_metrics.get("chaos3d_arena_phase_hazards_visible", 0)),
					"chaos3d_city_traffic_visible": int(smoke_metrics.get("chaos3d_city_traffic_visible", 0)),
					"chaos3d_sandbox_encounter_visible": int(smoke_metrics.get("chaos3d_sandbox_encounter_visible", 0)),
					"chaos3d_sandbox_traversal_visible": int(smoke_metrics.get("chaos3d_sandbox_traversal_visible", 0)),
					"chaos3d_traversal_audio_pulses_visible": int(smoke_metrics.get("chaos3d_traversal_audio_pulses_visible", 0)),
					"chaos3d_objective_beacons_visible": int(smoke_metrics.get("chaos3d_objective_beacons_visible", 0)),
					"chaos3d_objective_momentum_level": int(smoke_metrics.get("chaos3d_objective_momentum_level", 0)),
					"chaos3d_objective_interaction_cues_visible": int(smoke_metrics.get("chaos3d_objective_interaction_cues_visible", 0)),
					"chaos3d_player_stunt_rig_visible": int(smoke_metrics.get("chaos3d_player_stunt_rig_visible", 0)),
			}
		)


func _smoke_force_complete_current_stage() -> void:
	match _mission_type():
		"destruction":
			for prop_index in range(props.size()):
				if _mission_complete():
					break
				if bool(props[prop_index].get("active", false)):
					_damage_prop(prop_index, 99, false)
		"brawl":
			for npc_index in range(npcs.size()):
				if _mission_complete():
					break
				if bool(npcs[npc_index].get("active", false)):
					_damage_npc(npc_index, 99, Vector2.RIGHT, false)
		"combo":
			chaos_score = max(chaos_score, int(active_stage.get("chaos_target", 0)))
		"survive":
			mission_time = max(mission_time, float(active_stage.get("survive_seconds", 0)))
		"escape":
			chaos_score = max(chaos_score, int(active_stage.get("escape_threshold", 0)))
			player_pos = EXIT_RECT.get_center()
		"boss":
			for npc_index in range(npcs.size()):
				if bool(npcs[npc_index].get("active", false)) and bool(npcs[npc_index].get("boss", false)):
					_damage_npc(npc_index, 99, Vector2.RIGHT, false)
					break
	_tick_runtime_events()


func _smoke_first_active_prop_index() -> int:
	for prop_index in range(props.size()):
		if bool(props[prop_index].get("active", false)):
			return prop_index
	return -1


func _smoke_record_success(extra: Dictionary = {}) -> void:
	var step: Dictionary = _smoke_steps()[smoke_step_index]
	var payload := {
		"step": step.get("name", "unknown"),
		"stage_id": current_stage_id,
		"status": "passed",
		"mode": mode,
	}
	for key in extra.keys():
		payload[key] = extra[key]
	smoke_results.append(payload)
	_advance_smoke_step()


func _smoke_mark_failure(reason: String) -> void:
	var step_name := "unknown"
	if smoke_step_index >= 0 and smoke_step_index < _smoke_steps().size():
		step_name = str(_smoke_steps()[smoke_step_index].get("name", "unknown"))
	smoke_failures.append("%s: %s" % [step_name, reason])
	smoke_results.append(
		{
			"step": step_name,
			"stage_id": current_stage_id,
			"status": "failed",
			"reason": reason,
			"mode": mode,
		}
	)
	_finish_smoke_test()


func _finish_smoke_test() -> void:
	var frames := int(smoke_metrics.get("frames", 0))
	var delta_total := float(smoke_metrics.get("delta_total", 0.0))
	var report := {
		"label": smoke_test_label,
		"engine": Engine.get_version_info().get("string", ""),
		"results": smoke_results,
		"failures": smoke_failures,
		"metrics": {
			"frames": frames,
			"average_delta": delta_total / max(frames, 1),
			"max_delta": float(smoke_metrics.get("delta_max", 0.0)),
			"impact_peak": int(smoke_metrics.get("impact_peak", 0)),
			"debris_peak": int(smoke_metrics.get("debris_peak", 0)),
			"props_peak": int(smoke_metrics.get("props_peak", 0)),
			"npcs_peak": int(smoke_metrics.get("npcs_peak", 0)),
			"hazards_peak": int(smoke_metrics.get("hazards_peak", 0)),
			"chaos3d_debris_peak": int(smoke_metrics.get("chaos3d_debris_peak", 0)),
			"chaos3d_dressing_visible": int(smoke_metrics.get("chaos3d_dressing_visible", 0)),
			"chaos3d_district_skyline_visible": int(smoke_metrics.get("chaos3d_district_skyline_visible", 0)),
			"chaos3d_mission_setpieces_visible": int(smoke_metrics.get("chaos3d_mission_setpieces_visible", 0)),
			"chaos3d_prop_detail_visible": int(smoke_metrics.get("chaos3d_prop_detail_visible", 0)),
			"chaos3d_npc_detail_visible": int(smoke_metrics.get("chaos3d_npc_detail_visible", 0)),
			"chaos3d_combat_telegraphs_visible": int(smoke_metrics.get("chaos3d_combat_telegraphs_visible", 0)),
			"chaos3d_npc_action_rig_visible": int(smoke_metrics.get("chaos3d_npc_action_rig_visible", 0)),
			"chaos3d_attack_phase_trails_visible": int(smoke_metrics.get("chaos3d_attack_phase_trails_visible", 0)),
			"chaos3d_sandbox_interactables_visible": int(smoke_metrics.get("chaos3d_sandbox_interactables_visible", 0)),
			"chaos3d_arena_phase_hazards_visible": int(smoke_metrics.get("chaos3d_arena_phase_hazards_visible", 0)),
			"chaos3d_city_traffic_visible": int(smoke_metrics.get("chaos3d_city_traffic_visible", 0)),
			"chaos3d_sandbox_encounter_visible": int(smoke_metrics.get("chaos3d_sandbox_encounter_visible", 0)),
			"chaos3d_sandbox_traversal_visible": int(smoke_metrics.get("chaos3d_sandbox_traversal_visible", 0)),
			"chaos3d_traversal_audio_pulses_visible": int(smoke_metrics.get("chaos3d_traversal_audio_pulses_visible", 0)),
			"chaos3d_objective_beacons_visible": int(smoke_metrics.get("chaos3d_objective_beacons_visible", 0)),
			"chaos3d_objective_momentum_level": int(smoke_metrics.get("chaos3d_objective_momentum_level", 0)),
			"chaos3d_objective_interaction_cues_visible": int(smoke_metrics.get("chaos3d_objective_interaction_cues_visible", 0)),
			"destroyed_peak": int(smoke_metrics.get("destroyed_peak", 0)),
			"defeated_peak": int(smoke_metrics.get("defeated_peak", 0)),
			"combo_peak": int(smoke_metrics.get("combo_peak", 0)),
		},
	}
	_write_smoke_report(report)
	get_tree().quit(0 if smoke_failures.is_empty() else 1)


func _write_smoke_report(report: Dictionary) -> void:
	var target_path := smoke_test_output_path
	if target_path.strip_edges().is_empty():
		target_path = ProjectSettings.globalize_path("user://chaos_street_arena_smoke.json")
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
		_finish_store_capture_failure("capture mission did not load")
		return
	store_capture_frame_count = 0
	store_capture_started = true


func _prepare_store_capture_scene() -> bool:
	LocaleBus.set_locale(store_capture_locale)
	var stage_id: int = clampi(store_capture_stage_id, 1, library.stage_count())
	_start_stage(stage_id)
	if active_stage.is_empty():
		return false
	stage_intro_timer = 0.0
	mission_time = 3.2
	chaos_score = maxi(18, int(float(active_stage.get("chaos_target", 0)) * 0.5))
	destroyed_props = mini(2, props.size())
	defeated_npcs = mini(1, npcs.size())
	combo_count = 3
	combo_peak = 3
	player_pos = ARENA_RECT.get_center() + Vector2(-170.0, 24.0)
	player_facing = Vector2.RIGHT
	_spawn_impact_ring(player_pos + Vector2(120.0, -12.0), Color("ffc857"))
	_spawn_debris_burst(player_pos + Vector2(124.0, -10.0), Color("ff6b57"), current_stage_id, 10, "capture")
	_start_director_pulse("impact", Color("ffc857"), 0.8)
	_trigger_flash(Color("ffc857"), 0.12)
	_refresh_touch_action_buttons()
	_update_play_labels()
	_apply_store_capture_overlay()
	queue_redraw()
	return true


func _apply_store_capture_overlay() -> void:
	var locale := LocaleBus.get_locale()
	var showcase_key := "store_showcase_title_tr" if locale == "tr" else "store_showcase_title_en"
	var subtitle_key := "store_showcase_subtitle_tr" if locale == "tr" else "store_showcase_subtitle_en"
	status_label.text = "%s | %s" % [active_stage.get("display_name", "C1-01"), active_stage.get(showcase_key, "Breakable Prop Scene")]
	info_label.text = "%s\n%s" % [active_stage.get(showcase_key, "Breakable Prop Scene"), active_stage.get(subtitle_key, "Props, debris, impacts, and combos fill the arena.")]
	info_label.size = Vector2(960, 96)
	detail_label.visible = false
	stage_selector.visible = false
	start_button.visible = false
	retry_button.visible = false
	pause_button.visible = false
	language_button.visible = false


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
			"game": "chaos-street-arena",
			"stage_id": store_capture_stage_id,
			"locale": store_capture_locale,
			"requested_width": store_capture_width,
			"requested_height": store_capture_height,
			"output_path": store_capture_output_path,
		}
	)
	get_tree().quit(1)


func _finish_store_capture() -> void:
	var output_path := _store_capture_path(store_capture_output_path, "user://chaos_street_arena_store_capture.png")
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
			"game": "chaos-street-arena",
			"engine": Engine.get_version_info().get("string", ""),
			"stage_id": current_stage_id,
			"stage_display_name": active_stage.get("display_name", ""),
			"locale": LocaleBus.get_locale(),
			"output_path": output_path,
			"review_packet_path": review_packet_path,
			"image_width": image.get_width(),
			"image_height": image.get_height(),
			"mode": mode,
			"props": props.size(),
			"npcs": npcs.size(),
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
		"game": "chaos-street-arena",
		"engine": Engine.get_version_info().get("string", ""),
		"stage_id": current_stage_id,
		"stage_display_name": active_stage.get("display_name", ""),
		"locale": LocaleBus.get_locale(),
		"output_path": output_path,
		"review_packet_path": review_packet_path,
		"requested_width": store_capture_width,
		"requested_height": store_capture_height,
		"mode": mode,
		"props": props.size(),
		"npcs": npcs.size(),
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


func _unhandled_input(event: InputEvent) -> void:
	if mode == "pause":
		if event is InputEventKey and event.pressed and not event.echo:
			var pause_key_event: InputEventKey = event
			if pause_key_event.physical_keycode in [KEY_ESCAPE, KEY_P]:
				_resume_game()
		return
	if mode != "play":
		return
	if event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event
		if touch_event.pressed and _move_pad_rect().has_point(touch_event.position):
			touch_pointer_id = touch_event.index
			_update_touch_move_from_position(touch_event.position)
			return
		if not touch_event.pressed and touch_event.index == touch_pointer_id:
			_reset_touch_move()
			return
	elif event is InputEventScreenDrag:
		var drag_event: InputEventScreenDrag = event
		if drag_event.index == touch_pointer_id:
			_update_touch_move_from_position(drag_event.position)
			return
	elif event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event
		if mouse_button.button_index == MOUSE_BUTTON_LEFT:
			if mouse_button.pressed and _move_pad_rect().has_point(mouse_button.position):
				touch_mouse_drag = true
				_update_touch_move_from_position(mouse_button.position)
				return
			if not mouse_button.pressed and touch_mouse_drag:
				_reset_touch_move()
				return
	elif event is InputEventMouseMotion and touch_mouse_drag:
		var mouse_motion: InputEventMouseMotion = event
		_update_touch_move_from_position(mouse_motion.position)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key_event: InputEventKey = event
		if key_event.physical_keycode in [KEY_ESCAPE, KEY_P]:
			_pause_game()
		elif key_event.is_action_pressed("ui_accept"):
			_request_attack("punch")
		elif key_event.physical_keycode == KEY_K:
			_request_attack("kick")
		elif key_event.physical_keycode == KEY_G:
			_try_grab_or_throw()


func _tick_feedback(delta: float) -> void:
	if haptic_cooldown > 0.0:
		haptic_cooldown = maxf(haptic_cooldown - delta, 0.0)
	if mode == "play" and runtime_notice_timer > 0.0:
		runtime_notice_timer = maxf(runtime_notice_timer - delta, 0.0)
	if flash_alpha <= 0.0:
		pass
	else:
		flash_alpha = maxf(flash_alpha - delta * 1.7, 0.0)
	if director_pulse_timer > 0.0:
		director_pulse_timer = maxf(director_pulse_timer - delta * 0.98, 0.0)
	if break_feedback_timer > 0.0:
		break_feedback_timer = maxf(break_feedback_timer - delta * 1.32, 0.0)
	if style_rank_timer > 0.0:
		style_rank_timer = maxf(style_rank_timer - delta * 1.45, 0.0)
	screen_shake = maxf(screen_shake - delta * 18.0, 0.0)

	for index in range(impact_rings.size() - 1, -1, -1):
		var ring: Dictionary = impact_rings[index]
		var life: float = float(ring.get("life", 0.0)) - delta
		ring["life"] = life
		ring["radius"] = float(ring.get("radius", 0.0)) + delta * 90.0
		if life <= 0.0:
			impact_rings.remove_at(index)
		else:
			impact_rings[index] = ring
	for index in range(debris_shards.size() - 1, -1, -1):
		var shard: Dictionary = debris_shards[index]
		var shard_life: float = float(shard.get("life", 0.0)) - delta
		var velocity: Vector2 = shard.get("vel", Vector2.ZERO)
		velocity.y += delta * 260.0
		var position: Vector2 = shard.get("pos", Vector2.ZERO)
		position += velocity * delta
		shard["life"] = shard_life
		shard["vel"] = velocity
		shard["pos"] = position
		shard["rotation"] = float(shard.get("rotation", 0.0)) + float(shard.get("spin", 0.0)) * delta
		if shard_life <= 0.0 or not ARENA_RECT.grow(120.0).has_point(position):
			debris_shards.remove_at(index)
		else:
			debris_shards[index] = shard
	if result_panel.visible:
		if result_pulse > 0.0:
			result_pulse = maxf(result_pulse - delta * 2.0, 0.0)
		var scale_value: float = 1.0 + result_pulse * 0.04
		result_panel.scale = Vector2(scale_value, scale_value)
	queue_redraw()


func _build_chaos_3d_scene() -> void:
	if chaos3d_ready:
		return
	chaos3d_viewport = SubViewport.new()
	chaos3d_viewport.name = "Chaos3DViewport"
	chaos3d_viewport.size = Vector2i(1280, 720)
	chaos3d_viewport.disable_3d = false
	chaos3d_viewport.own_world_3d = true
	chaos3d_viewport.transparent_bg = false
	chaos3d_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(chaos3d_viewport)

	chaos3d_root = Node3D.new()
	chaos3d_root.name = "Chaos3DSandboxRoot"
	chaos3d_viewport.add_child(chaos3d_root)

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("10141f")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("b7d7ff")
	environment.ambient_light_energy = 0.55
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	chaos3d_root.add_child(world_environment)

	var key_light := DirectionalLight3D.new()
	key_light.name = "Chaos3DKeyLight"
	key_light.light_color = Color("f5f7fc")
	key_light.light_energy = 2.15
	key_light.rotation_degrees = Vector3(-54.0, -36.0, 0.0)
	chaos3d_root.add_child(key_light)

	var rim_light := OmniLight3D.new()
	rim_light.name = "Chaos3DRimLight"
	rim_light.light_color = Color("57e3ff")
	rim_light.light_energy = 2.1
	rim_light.omni_range = 14.0
	rim_light.position = Vector3(4.6, 4.2, -3.2)
	chaos3d_root.add_child(rim_light)

	chaos3d_camera = Camera3D.new()
	chaos3d_camera.name = "Chaos3DCamera"
	chaos3d_camera.position = Vector3(0.0, 7.4, 8.7)
	chaos3d_camera.fov = 46.0
	chaos3d_camera.current = true
	chaos3d_root.add_child(chaos3d_camera)
	chaos3d_camera.look_at(Vector3(0.0, 0.15, 0.0), Vector3.UP)

	_chaos3d_add_box("ArenaFloor", Vector3(0.0, -0.08, 0.0), Vector3(16.4, 0.16, 7.6), _chaos3d_material("floor_asphalt", Color("202734"), 0.86, 0.0))
	_chaos3d_add_box("BackWall", Vector3(0.0, 1.12, -3.92), Vector3(16.6, 2.35, 0.24), _chaos3d_material("back_wall", Color("111927"), 0.78, 0.02))
	_chaos3d_add_box("FrontRail", Vector3(0.0, 0.42, 3.88), Vector3(16.6, 0.84, 0.22), _chaos3d_material("front_rail", Color("1d2735"), 0.7, 0.0))
	_chaos3d_add_box("LeftWall", Vector3(-8.22, 0.86, 0.0), Vector3(0.22, 1.72, 7.7), _chaos3d_material("side_wall_left", Color("18202d"), 0.76, 0.0))
	_chaos3d_add_box("RightWall", Vector3(8.22, 0.86, 0.0), Vector3(0.22, 1.72, 7.7), _chaos3d_material("side_wall_right", Color("18202d"), 0.76, 0.0))
	for index in range(9):
		var stripe_x := -7.1 + float(index) * 1.78
		_chaos3d_add_box("FloorStripe%s" % index, Vector3(stripe_x, 0.025, 0.0), Vector3(0.052, 0.04, 6.35), _chaos3d_material("floor_lane_glow", Color("57e3ff"), 0.4, 0.36))
	for index in range(8):
		var sign_x := -6.8 + float(index) * 1.95
		var sign_color := Color("ffc857") if index % 2 == 0 else Color("ff5fd2")
		_chaos3d_add_box("BackNeonSign%s" % index, Vector3(sign_x, 1.68 + sin(float(index)) * 0.16, -4.06), Vector3(0.78, 0.28, 0.08), _chaos3d_material("back_sign_%s" % index, sign_color, 0.35, 0.7))
	for index in range(6):
		var column_x := -7.7 + float(index) * 3.08
		_chaos3d_add_box("ArenaColumn%s" % index, Vector3(column_x, 0.96, -3.12), Vector3(0.28, 1.92, 0.34), _chaos3d_material("arena_column", Color("273448"), 0.72, 0.0))
	_build_chaos3d_arena_dressing()
	_build_chaos3d_district_skyline()
	_build_chaos3d_mission_setpieces()
	_build_chaos3d_sandbox_interactables()
	_build_chaos3d_city_traffic()
	_build_chaos3d_arena_phase_hazards()
	_build_chaos3d_sandbox_encounters()
	_build_chaos3d_sandbox_traversal_routes()
	_build_chaos3d_traversal_audio_pulses()
	_build_chaos3d_objective_beacons()
	_build_chaos3d_objective_interaction_cues()

	chaos3d_player_material = _chaos3d_material("player_body", Color("57e3ff"), 0.48, 0.35)
	var player_mesh := CapsuleMesh.new()
	player_mesh.radius = 0.34
	player_mesh.height = 1.22
	chaos3d_player = MeshInstance3D.new()
	chaos3d_player.name = "Chaos3DPlayer"
	chaos3d_player.mesh = player_mesh
	chaos3d_player.material_override = chaos3d_player_material
	chaos3d_root.add_child(chaos3d_player)
	_chaos3d_add_box("PlayerDirectionTrim", Vector3(0.0, 0.78, 0.0), Vector3(0.18, 0.14, 0.88), _chaos3d_material("player_trim", Color("ff5fd2"), 0.36, 0.48)).reparent(chaos3d_player, false)
	_build_chaos3d_player_stunt_rig_nodes()

	for index in range(32):
		var prop_node := _chaos3d_add_box("Chaos3DProp%s" % index, Vector3.ZERO, Vector3(0.58, 0.58, 0.58), _chaos3d_material("prop_default", Color("ffc857"), 0.72, 0.05))
		_build_chaos3d_prop_detail_nodes(prop_node, index)
		prop_node.visible = false
		chaos3d_prop_nodes.append(prop_node)
	for index in range(22):
		var npc_mesh := CapsuleMesh.new()
		npc_mesh.radius = 0.26
		npc_mesh.height = 1.04
		var npc_node := MeshInstance3D.new()
		npc_node.name = "Chaos3DNpc%s" % index
		npc_node.mesh = npc_mesh
		npc_node.material_override = _chaos3d_material("npc_default", Color("b8ff65"), 0.56, 0.12)
		_build_chaos3d_npc_detail_nodes(npc_node, index)
		npc_node.visible = false
		chaos3d_root.add_child(npc_node)
		chaos3d_npc_nodes.append(npc_node)
	_build_chaos3d_combat_telegraphs()
	_build_chaos3d_attack_phase_trails()
	for index in range(12):
		var hazard_mesh := SphereMesh.new()
		hazard_mesh.radius = 0.8
		hazard_mesh.height = 1.6
		var hazard_node := MeshInstance3D.new()
		hazard_node.name = "Chaos3DHazard%s" % index
		hazard_node.mesh = hazard_mesh
		hazard_node.material_override = _chaos3d_material("hazard_default", Color("ff6b57"), 0.42, 0.58)
		hazard_node.visible = false
		chaos3d_root.add_child(hazard_node)
		chaos3d_hazard_nodes.append(hazard_node)
	for index in range(MAX_CHAOS3D_DEBRIS_NODES):
		var debris_node := MeshInstance3D.new()
		debris_node.name = "Chaos3DDebris%s" % index
		debris_node.mesh = _chaos3d_debris_mesh("generic")
		debris_node.material_override = _chaos3d_material("debris_generic", Color("f5f7fc"), 0.72, 0.0)
		debris_node.visible = false
		chaos3d_root.add_child(debris_node)
		chaos3d_debris_nodes.append(debris_node)
	chaos3d_ready = true
	_sync_chaos_3d_scene(true)


func _build_chaos3d_arena_dressing() -> void:
	for row in range(3):
		for column in range(7):
			var x := -6.3 + float(column) * 2.1
			var z := -2.42 + float(row) * 2.34
			var tile := _chaos3d_add_dressing_box(
				"FloorTile_%s_%s" % [row, column],
				"floor_tile",
				Vector3(x, 0.035, z),
				Vector3(1.34, 0.035, 0.72),
				(row + column) % 2
			)
			tile.rotation_degrees.y = float((row - 1) * 3 + column % 2)
	for side in [-1, 1]:
		for index in range(6):
			var z_pos := -2.75 + float(index) * 1.08
			var side_name := "left" if side < 0 else "right"
			_chaos3d_add_dressing_box(
				"Bleacher_%s_%s" % [side_name, index],
				"bleacher",
				Vector3(float(side) * 7.36, 0.42 + float(index % 3) * 0.08, z_pos),
				Vector3(0.72, 0.38, 0.74),
				index + (0 if side < 0 else 9)
			)
			_chaos3d_add_dressing_box(
				"CrowdCard_%s_%s" % [side_name, index],
				"crowd_card",
				Vector3(float(side) * 7.58, 1.04 + float(index % 2) * 0.14, z_pos + 0.04),
				Vector3(0.11, 0.38, 0.50),
				index + (12 if side < 0 else 21)
			)
	for index in range(8):
		var x_pos := -6.8 + float(index) * 1.94
		_chaos3d_add_dressing_box(
			"BackPosterStack%s" % index,
			"poster_stack",
			Vector3(x_pos, 0.78 + float(index % 3) * 0.25, -4.12),
			Vector3(0.54, 0.42 + float(index % 2) * 0.14, 0.075),
			index
		)
	for index in range(6):
		var x_pos := -7.0 + float(index) * 2.8
		_chaos3d_add_dressing_box(
			"CeilingTruss%s" % index,
			"truss",
			Vector3(x_pos, 2.62, -2.0 + float(index % 2) * 1.18),
			Vector3(1.58, 0.08, 0.16),
			index
		)
		_chaos3d_add_dressing_box(
			"TrussDropLight%s" % index,
			"drop_light",
			Vector3(x_pos + 0.54, 2.24, -1.72 + float(index % 2) * 1.12),
			Vector3(0.18, 0.36, 0.18),
			index
		)
	for index in range(4):
		var x_pos := -5.8 + float(index) * 3.86
		_chaos3d_add_dressing_box(
			"ArenaGatePillar%s" % index,
			"gate",
			Vector3(x_pos, 0.88, 3.55),
			Vector3(0.28, 1.32, 0.26),
			index
		)
		_chaos3d_add_dressing_box(
			"ArenaGateSign%s" % index,
			"gate_sign",
			Vector3(x_pos + 0.74, 1.58, 3.62),
			Vector3(0.86, 0.24, 0.08),
			index
		)
	for light_index in range(4):
		var light := OmniLight3D.new()
		light.name = "Chaos3DAccentLight%s" % light_index
		light.light_color = Color("57e3ff") if light_index % 2 == 0 else Color("ff5fd2")
		light.light_energy = 1.25
		light.omni_range = 5.2
		light.position = Vector3(-5.9 + float(light_index) * 3.94, 2.1, -2.5 + float(light_index % 2) * 4.8)
		chaos3d_root.add_child(light)
		chaos3d_accent_lights.append(light)


func _build_chaos3d_district_skyline() -> void:
	var components: Array[String] = ["tower", "window", "sign", "balcony", "cable", "spotlight"]
	for index in range(MAX_CHAOS3D_DISTRICT_SKYLINE_NODES):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DDistrictSkyline%s" % index
		match component:
			"cable":
				var cable := CylinderMesh.new()
				cable.top_radius = 0.035
				cable.bottom_radius = 0.035
				cable.height = 1.0
				cable.radial_segments = 8
				node.mesh = cable
			"spotlight":
				var spotlight := SphereMesh.new()
				spotlight.radius = 0.16
				spotlight.height = 0.32
				spotlight.radial_segments = 10
				spotlight.rings = 5
				node.mesh = spotlight
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("district_skyline_idle_%s" % component, Color("1d2735"), 0.62, 0.05)
		node.visible = false
		node.set_meta("skyline_component", component)
		node.set_meta("skyline_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_district_skyline_nodes.append(node)


func _chaos3d_add_dressing_box(node_name: String, family: String, position: Vector3, size: Vector3, seed: int) -> MeshInstance3D:
	var material_key := "dressing_%s_%s" % [family, seed % 5]
	var node := _chaos3d_add_box(node_name, position, size, _chaos3d_material(material_key, Color("273448"), 0.62, 0.05))
	node.set_meta("dressing_family", family)
	node.set_meta("dressing_seed", seed)
	chaos3d_dressing_nodes.append(node)
	return node


func _build_chaos3d_mission_setpieces() -> void:
	var components: Array[String] = ["base", "pillar", "marker", "halo", "badge", "beam"]
	for index in range(MAX_CHAOS3D_MISSION_SETPIECES):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DMissionSetpiece%s" % index
		match component:
			"pillar", "beam":
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 0.18
				cylinder.bottom_radius = 0.24
				cylinder.height = 1.0
				cylinder.radial_segments = 14
				node.mesh = cylinder
			"halo":
				var halo := SphereMesh.new()
				halo.radius = 0.32
				halo.height = 0.64
				node.mesh = halo
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("mission_setpiece_idle_%s" % component, Color("273448"), 0.58, 0.05)
		node.visible = false
		node.set_meta("mission_component", component)
		node.set_meta("mission_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_mission_setpiece_nodes.append(node)


func _build_chaos3d_sandbox_interactables() -> void:
	var components: Array[String] = ["body", "wheel", "cab", "ramp", "sign", "spark", "rail", "antenna"]
	for index in range(MAX_CHAOS3D_SANDBOX_INTERACTABLES):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DSandboxInteractable%s" % index
		match component:
			"wheel":
				var wheel := CylinderMesh.new()
				wheel.top_radius = 0.22
				wheel.bottom_radius = 0.22
				wheel.height = 0.12
				wheel.radial_segments = 16
				node.mesh = wheel
			"spark", "antenna":
				var sphere := SphereMesh.new()
				sphere.radius = 0.16
				sphere.height = 0.32
				sphere.radial_segments = 10
				sphere.rings = 5
				node.mesh = sphere
			"rail":
				var rail := CylinderMesh.new()
				rail.top_radius = 0.06
				rail.bottom_radius = 0.06
				rail.height = 1.0
				rail.radial_segments = 10
				node.mesh = rail
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("sandbox_interactable_idle_%s" % component, Color("273448"), 0.54, 0.06)
		node.visible = false
		node.set_meta("interactable_component", component)
		node.set_meta("interactable_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_sandbox_interactable_nodes.append(node)


func _build_chaos3d_city_traffic() -> void:
	var components: Array[String] = ["chassis", "wheel", "light", "cargo", "route_beam", "signal", "rotor", "passenger"]
	for index in range(MAX_CHAOS3D_CITY_TRAFFIC_NODES):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DCityTraffic%s" % index
		match component:
			"wheel":
				var wheel := CylinderMesh.new()
				wheel.top_radius = 0.18
				wheel.bottom_radius = 0.18
				wheel.height = 0.10
				wheel.radial_segments = 14
				node.mesh = wheel
			"light", "signal", "passenger":
				var sphere := SphereMesh.new()
				sphere.radius = 0.16
				sphere.height = 0.32
				sphere.radial_segments = 10
				sphere.rings = 5
				node.mesh = sphere
			"rotor":
				var rotor := BoxMesh.new()
				rotor.size = Vector3(1.0, 0.06, 0.12)
				node.mesh = rotor
			"route_beam":
				var beam := BoxMesh.new()
				beam.size = Vector3(1.0, 0.08, 1.0)
				node.mesh = beam
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("city_traffic_idle_%s" % component, Color("273448"), 0.50, 0.08)
		node.visible = false
		node.set_meta("city_traffic_component", component)
		node.set_meta("city_traffic_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_city_traffic_nodes.append(node)


func _build_chaos3d_arena_phase_hazards() -> void:
	var components: Array[String] = ["ring", "beam", "pillar", "arrow", "spark", "wall", "marker", "core"]
	for index in range(MAX_CHAOS3D_ARENA_PHASE_HAZARDS):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DArenaPhaseHazard%s" % index
		match component:
			"ring":
				var ring := CylinderMesh.new()
				ring.top_radius = 1.0
				ring.bottom_radius = 1.0
				ring.height = 0.035
				ring.radial_segments = 36
				node.mesh = ring
			"pillar", "marker":
				var pillar := CylinderMesh.new()
				pillar.top_radius = 0.16
				pillar.bottom_radius = 0.22
				pillar.height = 1.0
				pillar.radial_segments = 14
				node.mesh = pillar
			"spark", "core":
				var sphere := SphereMesh.new()
				sphere.radius = 0.22
				sphere.height = 0.44
				sphere.radial_segments = 12
				sphere.rings = 6
				node.mesh = sphere
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("arena_phase_idle_%s" % component, Color("ff5fd2"), 0.36, 0.28)
		node.visible = false
		node.set_meta("arena_phase_component", component)
		node.set_meta("arena_phase_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_arena_phase_hazard_nodes.append(node)


func _build_chaos3d_sandbox_encounters() -> void:
	var components: Array[String] = ["anchor", "rail", "marker", "arrow", "crowd", "spotlight", "shield", "spark", "banner"]
	for index in range(MAX_CHAOS3D_SANDBOX_ENCOUNTER_NODES):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DSandboxEncounter%s" % index
		match component:
			"rail", "spotlight":
				var rail := CylinderMesh.new()
				rail.top_radius = 0.055
				rail.bottom_radius = 0.055
				rail.height = 1.0
				rail.radial_segments = 10
				node.mesh = rail
			"marker", "spark":
				var sphere := SphereMesh.new()
				sphere.radius = 0.20
				sphere.height = 0.40
				sphere.radial_segments = 12
				sphere.rings = 6
				node.mesh = sphere
			"shield":
				var shield := CylinderMesh.new()
				shield.top_radius = 0.62
				shield.bottom_radius = 0.62
				shield.height = 0.045
				shield.radial_segments = 28
				node.mesh = shield
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("sandbox_encounter_idle_%s" % component, Color("273448"), 0.42, 0.16)
		node.visible = false
		node.set_meta("encounter_component", component)
		node.set_meta("encounter_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_sandbox_encounter_nodes.append(node)


func _build_chaos3d_sandbox_traversal_routes() -> void:
	var components: Array[String] = ["platform", "rail", "arrow", "ladder", "zipline", "checkpoint", "flag", "spark", "landing_pad", "wall_panel"]
	for index in range(MAX_CHAOS3D_SANDBOX_TRAVERSAL_NODES):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DSandboxTraversal%s" % index
		match component:
			"rail", "zipline", "ladder":
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 0.055
				cylinder.bottom_radius = 0.055
				cylinder.height = 1.0
				cylinder.radial_segments = 10
				node.mesh = cylinder
			"spark", "checkpoint":
				var sphere := SphereMesh.new()
				sphere.radius = 0.18
				sphere.height = 0.36
				sphere.radial_segments = 12
				sphere.rings = 6
				node.mesh = sphere
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("sandbox_traversal_idle_%s" % component, Color("273448"), 0.44, 0.14)
		node.visible = false
		node.set_meta("traversal_component", component)
		node.set_meta("traversal_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_sandbox_traversal_nodes.append(node)


func _build_chaos3d_traversal_audio_pulses() -> void:
	var components: Array[String] = ["wave", "speaker", "meter", "spark", "beacon", "trail"]
	for index in range(MAX_CHAOS3D_TRAVERSAL_AUDIO_PULSES):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DTraversalAudioPulse%s" % index
		match component:
			"wave", "beacon":
				var disk := CylinderMesh.new()
				disk.top_radius = 0.28
				disk.bottom_radius = 0.28
				disk.height = 0.026
				disk.radial_segments = 24
				node.mesh = disk
			"spark":
				var sphere := SphereMesh.new()
				sphere.radius = 0.13
				sphere.height = 0.26
				sphere.radial_segments = 10
				sphere.rings = 5
				node.mesh = sphere
			"trail":
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 0.035
				cylinder.bottom_radius = 0.035
				cylinder.height = 1.0
				cylinder.radial_segments = 8
				node.mesh = cylinder
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("traversal_audio_idle_%s" % component, Color("57e3ff"), 0.34, 0.32)
		node.visible = false
		node.set_meta("audio_component", component)
		node.set_meta("audio_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_traversal_audio_pulse_nodes.append(node)


func _build_chaos3d_objective_beacons() -> void:
	var components: Array[String] = ["base", "ring", "arrow", "meter", "spark", "crown", "deadline", "path"]
	for index in range(MAX_CHAOS3D_OBJECTIVE_BEACONS):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DObjectiveBeacon%s" % index
		match component:
			"ring", "deadline":
				var disk := CylinderMesh.new()
				disk.top_radius = 0.42
				disk.bottom_radius = 0.42
				disk.height = 0.032
				disk.radial_segments = 28
				node.mesh = disk
			"spark":
				var sphere := SphereMesh.new()
				sphere.radius = 0.15
				sphere.height = 0.30
				sphere.radial_segments = 12
				sphere.rings = 6
				node.mesh = sphere
			"arrow", "crown":
				var cone := CylinderMesh.new()
				cone.top_radius = 0.04
				cone.bottom_radius = 0.24
				cone.height = 0.46
				cone.radial_segments = 4 if component == "arrow" else 6
				node.mesh = cone
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("objective_beacon_idle_%s" % component, Color("ffc857"), 0.42, 0.22)
		node.visible = false
		node.set_meta("objective_component", component)
		node.set_meta("objective_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_objective_beacon_nodes.append(node)


func _build_chaos3d_objective_interaction_cues() -> void:
	var components: Array[String] = ["anchor", "trail", "spark", "ring", "arrow", "halo"]
	for index in range(MAX_CHAOS3D_OBJECTIVE_INTERACTION_CUES):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DObjectiveInteractionCue%s" % index
		match component:
			"ring", "halo":
				var disk := CylinderMesh.new()
				disk.top_radius = 0.36
				disk.bottom_radius = 0.36
				disk.height = 0.028
				disk.radial_segments = 26
				node.mesh = disk
			"spark":
				var sphere := SphereMesh.new()
				sphere.radius = 0.13
				sphere.height = 0.26
				sphere.radial_segments = 12
				sphere.rings = 6
				node.mesh = sphere
			"arrow":
				var cone := CylinderMesh.new()
				cone.top_radius = 0.035
				cone.bottom_radius = 0.22
				cone.height = 0.42
				cone.radial_segments = 4
				node.mesh = cone
			"trail":
				var box := BoxMesh.new()
				box.size = Vector3(0.22, 0.08, 0.92)
				node.mesh = box
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("objective_interaction_idle_%s" % component, Color("57e3ff"), 0.42, 0.24)
		node.visible = false
		node.set_meta("interaction_component", component)
		node.set_meta("interaction_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_objective_interaction_nodes.append(node)


func _build_chaos3d_combat_telegraphs() -> void:
	var components: Array[String] = ["ring", "arc", "beam", "target", "warning", "boss_marker"]
	for index in range(MAX_CHAOS3D_COMBAT_TELEGRAPHS):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DCombatTelegraph%s" % index
		match component:
			"ring", "target":
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 1.0
				cylinder.bottom_radius = 1.0
				cylinder.height = 0.035
				cylinder.radial_segments = 32
				node.mesh = cylinder
			"warning", "boss_marker":
				var sphere := SphereMesh.new()
				sphere.radius = 0.24
				sphere.height = 0.48
				sphere.radial_segments = 12
				sphere.rings = 6
				node.mesh = sphere
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("combat_telegraph_idle_%s" % component, Color("ff6b57"), 0.34, 0.36)
		node.visible = false
		node.set_meta("telegraph_component", component)
		node.set_meta("telegraph_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_combat_telegraph_nodes.append(node)


func _build_chaos3d_attack_phase_trails() -> void:
	var components: Array[String] = ["trail", "spark", "impact", "afterimage", "shock", "cue"]
	for index in range(MAX_CHAOS3D_ATTACK_PHASE_TRAILS):
		var component: String = components[index % components.size()]
		var node := MeshInstance3D.new()
		node.name = "Chaos3DAttackPhaseTrail%s" % index
		match component:
			"spark", "cue":
				var sphere := SphereMesh.new()
				sphere.radius = 0.18
				sphere.height = 0.36
				sphere.radial_segments = 12
				sphere.rings = 6
				node.mesh = sphere
			"impact", "shock":
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 1.0
				cylinder.bottom_radius = 1.0
				cylinder.height = 0.04
				cylinder.radial_segments = 28
				node.mesh = cylinder
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				node.mesh = box
		node.material_override = _chaos3d_material("attack_phase_idle_%s" % component, Color("ff5fd2"), 0.38, 0.34)
		node.visible = false
		node.set_meta("attack_phase_component", component)
		node.set_meta("attack_phase_seed", index)
		chaos3d_root.add_child(node)
		chaos3d_attack_phase_trail_nodes.append(node)


func _chaos3d_material(key: String, color: Color, roughness: float = 0.7, emission: float = 0.0) -> StandardMaterial3D:
	if chaos3d_materials.has(key):
		var existing: StandardMaterial3D = chaos3d_materials[key]
		existing.albedo_color = color
		if emission > 0.0:
			existing.emission_enabled = true
			existing.emission = color
			existing.emission_energy_multiplier = emission
		return existing
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = 0.04
	if emission > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission
	chaos3d_materials[key] = material
	return material


func _chaos3d_add_box(node_name: String, position: Vector3, size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = material
	node.position = position
	chaos3d_root.add_child(node)
	return node


func _build_chaos3d_prop_detail_nodes(prop_node: MeshInstance3D, index: int) -> void:
	var trim := _chaos3d_add_child_box(prop_node, "PropDetailTrim", Vector3(0.0, 0.08, -0.36), Vector3(0.50, 0.08, 0.08), _chaos3d_material("prop_detail_trim_idle", Color("57e3ff"), 0.48, 0.18))
	var badge := _chaos3d_add_child_box(prop_node, "PropDetailBadge", Vector3(-0.22, 0.22, -0.38), Vector3(0.16, 0.16, 0.06), _chaos3d_material("prop_detail_badge_idle", Color("ffc857"), 0.48, 0.24))
	var damage := _chaos3d_add_child_box(prop_node, "PropDetailDamage", Vector3(0.22, 0.26, -0.39), Vector3(0.28, 0.04, 0.07), _chaos3d_material("prop_detail_damage_idle", Color("ff6b57"), 0.44, 0.30))
	var handle := _chaos3d_add_child_box(prop_node, "PropDetailHandle", Vector3(0.0, 0.38, 0.0), Vector3(0.38, 0.06, 0.12), _chaos3d_material("prop_detail_handle_idle", Color("f5f7fc"), 0.62, 0.04))
	var shard_a := _chaos3d_add_child_box(prop_node, "PropBreakShardA", Vector3(-0.30, 0.22, -0.44), Vector3(0.20, 0.05, 0.14), _chaos3d_material("prop_break_shard_a_idle", Color("ff6b57"), 0.42, 0.32))
	var shard_b := _chaos3d_add_child_box(prop_node, "PropBreakShardB", Vector3(0.30, 0.14, -0.43), Vector3(0.16, 0.05, 0.18), _chaos3d_material("prop_break_shard_b_idle", Color("ffc857"), 0.42, 0.26))
	var repair_glint := _chaos3d_add_child_sphere(prop_node, "PropRepairGlint", Vector3(0.0, 0.44, -0.44), 0.075, _chaos3d_material("prop_repair_glint_idle", Color("b8ff65"), 0.36, 0.36))
	var silhouette_rail := _chaos3d_add_child_box(prop_node, "PropSilhouetteRail", Vector3(0.0, 0.36, -0.42), Vector3(0.54, 0.08, 0.10), _chaos3d_material("prop_silhouette_rail_idle", Color("57e3ff"), 0.44, 0.24))
	var silhouette_disc := _chaos3d_add_child_cylinder(prop_node, "PropSilhouetteDisc", Vector3(0.30, 0.02, -0.32), 0.18, 0.05, _chaos3d_material("prop_silhouette_disc_idle", Color("ffc857"), 0.40, 0.20))
	var silhouette_beacon := _chaos3d_add_child_sphere(prop_node, "PropSilhouetteBeacon", Vector3(0.0, 0.58, -0.22), 0.10, _chaos3d_material("prop_silhouette_beacon_idle", Color("ff5fd2"), 0.34, 0.38))
	var contact_arc := _chaos3d_add_child_cylinder(prop_node, "PropContactArc", Vector3(0.0, -0.40, 0.0), 0.42, 0.035, _chaos3d_material("prop_contact_arc_idle", Color("ffc857"), 0.30, 0.42))
	var contact_core := _chaos3d_add_child_sphere(prop_node, "PropContactCore", Vector3(0.0, 0.18, -0.46), 0.12, _chaos3d_material("prop_contact_core_idle", Color("f5f7fc"), 0.28, 0.48))
	var breakoff_plate := _chaos3d_add_child_box(prop_node, "PropBreakoffPlate", Vector3(0.0, 0.28, -0.48), Vector3(0.34, 0.06, 0.24), _chaos3d_material("prop_breakoff_plate_idle", Color("ff6b57"), 0.38, 0.34))
	var mechanic_left := _chaos3d_add_child_cylinder(prop_node, "PropMechanicLeft", Vector3(-0.34, -0.24, 0.0), 0.16, 0.08, _chaos3d_material("prop_mechanic_left_idle", Color("10141f"), 0.38, 0.12))
	var mechanic_right := _chaos3d_add_child_cylinder(prop_node, "PropMechanicRight", Vector3(0.34, -0.24, 0.0), 0.16, 0.08, _chaos3d_material("prop_mechanic_right_idle", Color("10141f"), 0.38, 0.12))
	var mechanic_panel := _chaos3d_add_child_box(prop_node, "PropMechanicPanel", Vector3(0.0, 0.12, -0.48), Vector3(0.42, 0.24, 0.06), _chaos3d_material("prop_mechanic_panel_idle", Color("57e3ff"), 0.32, 0.28))
	var shell_left := _chaos3d_add_child_box(prop_node, "PropShellLeft", Vector3(-0.38, 0.04, 0.0), Vector3(0.10, 0.62, 0.58), _chaos3d_material("prop_shell_left_idle", Color("57e3ff"), 0.48, 0.12))
	var shell_right := _chaos3d_add_child_box(prop_node, "PropShellRight", Vector3(0.38, 0.04, 0.0), Vector3(0.10, 0.62, 0.58), _chaos3d_material("prop_shell_right_idle", Color("ffc857"), 0.48, 0.12))
	var shell_top := _chaos3d_add_child_box(prop_node, "PropShellTop", Vector3(0.0, 0.40, 0.0), Vector3(0.62, 0.10, 0.58), _chaos3d_material("prop_shell_top_idle", Color("f5f7fc"), 0.42, 0.18))
	for child in [trim, badge, damage, handle, shard_a, shard_b, repair_glint, silhouette_rail, silhouette_disc, silhouette_beacon, contact_arc, contact_core, breakoff_plate, mechanic_left, mechanic_right, mechanic_panel, shell_left, shell_right, shell_top]:
		var child_mesh: MeshInstance3D = child
		child_mesh.visible = false
		child_mesh.set_meta("detail_seed", index)


func _build_chaos3d_npc_detail_nodes(npc_node: MeshInstance3D, index: int) -> void:
	var head := _chaos3d_add_child_sphere(npc_node, "NpcDetailHead", Vector3(0.0, 0.47, -0.02), 0.22, _chaos3d_material("npc_detail_head_idle", Color("f5f7fc"), 0.52, 0.05))
	var state_ring := _chaos3d_add_child_cylinder(npc_node, "NpcDetailStateRing", Vector3(0.0, -0.52, 0.0), 0.42, 0.035, _chaos3d_material("npc_detail_ring_idle", Color("57e3ff"), 0.46, 0.24))
	var role_badge := _chaos3d_add_child_box(npc_node, "NpcDetailRoleBadge", Vector3(0.0, 0.22, -0.30), Vector3(0.30, 0.18, 0.06), _chaos3d_material("npc_detail_badge_idle", Color("ffc857"), 0.48, 0.20))
	var accessory := _chaos3d_add_child_box(npc_node, "NpcDetailAccessory", Vector3(0.0, 0.67, -0.02), Vector3(0.42, 0.08, 0.12), _chaos3d_material("npc_detail_accessory_idle", Color("ff5fd2"), 0.50, 0.18))
	var action_left := _chaos3d_add_child_box(npc_node, "NpcActionArmLeft", Vector3(-0.34, 0.18, -0.04), Vector3(0.12, 0.12, 0.54), _chaos3d_material("npc_action_left_idle", Color("57e3ff"), 0.42, 0.22))
	var action_right := _chaos3d_add_child_box(npc_node, "NpcActionArmRight", Vector3(0.34, 0.18, -0.04), Vector3(0.12, 0.12, 0.54), _chaos3d_material("npc_action_right_idle", Color("ffc857"), 0.42, 0.22))
	var action_cue := _chaos3d_add_child_box(npc_node, "NpcActionCue", Vector3(0.0, 0.06, -0.44), Vector3(0.46, 0.08, 0.08), _chaos3d_material("npc_action_cue_idle", Color("ff5fd2"), 0.36, 0.34))
	var action_ring := _chaos3d_add_child_cylinder(npc_node, "NpcActionRing", Vector3(0.0, 0.05, 0.0), 0.50, 0.028, _chaos3d_material("npc_action_ring_idle", Color("b8ff65"), 0.40, 0.26))
	var intent_marker := _chaos3d_add_child_box(npc_node, "NpcIntentMarker", Vector3(0.0, 0.86, -0.30), Vector3(0.22, 0.22, 0.07), _chaos3d_material("npc_intent_marker_idle", Color("f5f7fc"), 0.38, 0.34))
	var emotion_spark := _chaos3d_add_child_sphere(npc_node, "NpcEmotionSpark", Vector3(0.28, 0.68, -0.28), 0.075, _chaos3d_material("npc_emotion_spark_idle", Color("ff5fd2"), 0.36, 0.42))
	var role_tool := _chaos3d_add_child_box(npc_node, "NpcRoleTool", Vector3(0.34, 0.32, -0.24), Vector3(0.12, 0.12, 0.52), _chaos3d_material("npc_role_tool_idle", Color("ffc857"), 0.42, 0.28))
	var role_trail := _chaos3d_add_child_box(npc_node, "NpcRoleTrail", Vector3(0.0, 0.04, 0.46), Vector3(0.22, 0.08, 0.72), _chaos3d_material("npc_role_trail_idle", Color("57e3ff"), 0.34, 0.34))
	var role_core := _chaos3d_add_child_sphere(npc_node, "NpcRoleCore", Vector3(0.0, 0.34, -0.34), 0.11, _chaos3d_material("npc_role_core_idle", Color("f5f7fc"), 0.34, 0.40))
	var hit_plate := _chaos3d_add_child_box(npc_node, "NpcHitPlate", Vector3(0.0, 0.22, -0.40), Vector3(0.42, 0.08, 0.30), _chaos3d_material("npc_hit_plate_idle", Color("ff6b57"), 0.34, 0.42))
	var hit_spark := _chaos3d_add_child_sphere(npc_node, "NpcHitSpark", Vector3(0.28, 0.42, -0.36), 0.11, _chaos3d_material("npc_hit_spark_idle", Color("ffc857"), 0.26, 0.52))
	var recovery_ring := _chaos3d_add_child_cylinder(npc_node, "NpcRecoveryRing", Vector3(0.0, -0.46, 0.0), 0.48, 0.032, _chaos3d_material("npc_recovery_ring_idle", Color("57e3ff"), 0.30, 0.40))
	var anatomy_shoulder_left := _chaos3d_add_child_sphere(npc_node, "NpcAnatomyShoulderLeft", Vector3(-0.31, 0.25, 0.0), 0.11, _chaos3d_material("npc_anatomy_shoulder_left_idle", Color("ffc857"), 0.42, 0.18))
	var anatomy_shoulder_right := _chaos3d_add_child_sphere(npc_node, "NpcAnatomyShoulderRight", Vector3(0.31, 0.25, 0.0), 0.11, _chaos3d_material("npc_anatomy_shoulder_right_idle", Color("57e3ff"), 0.42, 0.18))
	var anatomy_leg_left := _chaos3d_add_child_box(npc_node, "NpcAnatomyLegLeft", Vector3(-0.16, -0.52, 0.0), Vector3(0.14, 0.46, 0.16), _chaos3d_material("npc_anatomy_leg_left_idle", Color("b8ff65"), 0.48, 0.10))
	var anatomy_leg_right := _chaos3d_add_child_box(npc_node, "NpcAnatomyLegRight", Vector3(0.16, -0.52, 0.0), Vector3(0.14, 0.46, 0.16), _chaos3d_material("npc_anatomy_leg_right_idle", Color("b8ff65"), 0.48, 0.10))
	var anatomy_foot_left := _chaos3d_add_child_box(npc_node, "NpcAnatomyFootLeft", Vector3(-0.16, -0.78, -0.08), Vector3(0.18, 0.10, 0.34), _chaos3d_material("npc_anatomy_foot_left_idle", Color("10141f"), 0.56, 0.06))
	var anatomy_foot_right := _chaos3d_add_child_box(npc_node, "NpcAnatomyFootRight", Vector3(0.16, -0.78, -0.08), Vector3(0.18, 0.10, 0.34), _chaos3d_material("npc_anatomy_foot_right_idle", Color("10141f"), 0.56, 0.06))
	var armor_chest := _chaos3d_add_child_box(npc_node, "NpcArmorChest", Vector3(0.0, 0.12, -0.34), Vector3(0.48, 0.42, 0.10), _chaos3d_material("npc_armor_chest_idle", Color("ffc857"), 0.38, 0.20))
	var armor_left := _chaos3d_add_child_box(npc_node, "NpcArmorLeft", Vector3(-0.34, 0.28, -0.08), Vector3(0.22, 0.14, 0.22), _chaos3d_material("npc_armor_left_idle", Color("57e3ff"), 0.40, 0.18))
	var armor_right := _chaos3d_add_child_box(npc_node, "NpcArmorRight", Vector3(0.34, 0.28, -0.08), Vector3(0.22, 0.14, 0.22), _chaos3d_material("npc_armor_right_idle", Color("ff5fd2"), 0.40, 0.18))
	var grip_left := _chaos3d_add_child_sphere(npc_node, "NpcGripLeft", Vector3(-0.40, 0.08, -0.36), 0.10, _chaos3d_material("npc_grip_left_idle", Color("f5f7fc"), 0.42, 0.16))
	var grip_right := _chaos3d_add_child_sphere(npc_node, "NpcGripRight", Vector3(0.40, 0.08, -0.36), 0.10, _chaos3d_material("npc_grip_right_idle", Color("f5f7fc"), 0.42, 0.16))
	var face_eye_left := _chaos3d_add_child_sphere(npc_node, "NpcFaceEyeLeft", Vector3(-0.08, 0.50, -0.20), 0.045, _chaos3d_material("npc_face_eye_left_idle", Color("f5f7fc"), 0.28, 0.42))
	var face_eye_right := _chaos3d_add_child_sphere(npc_node, "NpcFaceEyeRight", Vector3(0.08, 0.50, -0.20), 0.045, _chaos3d_material("npc_face_eye_right_idle", Color("f5f7fc"), 0.28, 0.42))
	var face_mouth := _chaos3d_add_child_box(npc_node, "NpcFaceMouth", Vector3(0.0, 0.40, -0.22), Vector3(0.14, 0.035, 0.035), _chaos3d_material("npc_face_mouth_idle", Color("10141f"), 0.36, 0.14))
	for child in [head, state_ring, role_badge, accessory, action_left, action_right, action_cue, action_ring, intent_marker, emotion_spark, role_tool, role_trail, role_core, hit_plate, hit_spark, recovery_ring, anatomy_shoulder_left, anatomy_shoulder_right, anatomy_leg_left, anatomy_leg_right, anatomy_foot_left, anatomy_foot_right, armor_chest, armor_left, armor_right, grip_left, grip_right, face_eye_left, face_eye_right, face_mouth]:
		var child_mesh: MeshInstance3D = child
		child_mesh.visible = false
		child_mesh.set_meta("detail_seed", index)


func _build_chaos3d_player_stunt_rig_nodes() -> void:
	var arm_left := _chaos3d_add_child_box(chaos3d_player, "PlayerStuntArmLeft", Vector3(-0.36, 0.20, -0.04), Vector3(0.12, 0.12, 0.54), _chaos3d_material("player_stunt_arm_left_idle", Color("57e3ff"), 0.38, 0.28))
	var arm_right := _chaos3d_add_child_box(chaos3d_player, "PlayerStuntArmRight", Vector3(0.36, 0.20, -0.04), Vector3(0.12, 0.12, 0.54), _chaos3d_material("player_stunt_arm_right_idle", Color("ffc857"), 0.38, 0.28))
	var trail_left := _chaos3d_add_child_box(chaos3d_player, "PlayerStuntTrailLeft", Vector3(-0.24, 0.02, 0.48), Vector3(0.10, 0.08, 0.72), _chaos3d_material("player_stunt_trail_left_idle", Color("57e3ff"), 0.32, 0.42))
	var trail_right := _chaos3d_add_child_box(chaos3d_player, "PlayerStuntTrailRight", Vector3(0.24, 0.02, 0.48), Vector3(0.10, 0.08, 0.72), _chaos3d_material("player_stunt_trail_right_idle", Color("ff5fd2"), 0.32, 0.42))
	var halo := _chaos3d_add_child_cylinder(chaos3d_player, "PlayerStuntImpactHalo", Vector3(0.0, -0.58, 0.0), 0.52, 0.035, _chaos3d_material("player_stunt_halo_idle", Color("b8ff65"), 0.32, 0.36))
	var grab_anchor := _chaos3d_add_child_box(chaos3d_player, "PlayerStuntGrabAnchor", Vector3(0.0, 0.28, -0.52), Vector3(0.58, 0.10, 0.10), _chaos3d_material("player_stunt_grab_idle", Color("ffc857"), 0.36, 0.34))
	var health_core := _chaos3d_add_child_sphere(chaos3d_player, "PlayerStuntHealthCore", Vector3(0.0, 0.48, -0.38), 0.16, _chaos3d_material("player_stunt_core_idle", Color("f5f7fc"), 0.40, 0.42))
	var combo_crown := _chaos3d_add_child_box(chaos3d_player, "PlayerStuntComboCrown", Vector3(0.0, 0.96, -0.02), Vector3(0.50, 0.10, 0.18), _chaos3d_material("player_stunt_crown_idle", Color("ff5fd2"), 0.34, 0.44))
	var anatomy_head := _chaos3d_add_child_sphere(chaos3d_player, "PlayerAnatomyHead", Vector3(0.0, 0.72, -0.02), 0.24, _chaos3d_material("player_anatomy_head_idle", Color("f5f7fc"), 0.42, 0.18))
	var anatomy_shoulder_left := _chaos3d_add_child_sphere(chaos3d_player, "PlayerAnatomyShoulderLeft", Vector3(-0.34, 0.28, 0.0), 0.12, _chaos3d_material("player_anatomy_shoulder_left_idle", Color("57e3ff"), 0.40, 0.20))
	var anatomy_shoulder_right := _chaos3d_add_child_sphere(chaos3d_player, "PlayerAnatomyShoulderRight", Vector3(0.34, 0.28, 0.0), 0.12, _chaos3d_material("player_anatomy_shoulder_right_idle", Color("ffc857"), 0.40, 0.20))
	var anatomy_leg_left := _chaos3d_add_child_box(chaos3d_player, "PlayerAnatomyLegLeft", Vector3(-0.17, -0.56, 0.0), Vector3(0.15, 0.52, 0.18), _chaos3d_material("player_anatomy_leg_left_idle", Color("57e3ff"), 0.46, 0.14))
	var anatomy_leg_right := _chaos3d_add_child_box(chaos3d_player, "PlayerAnatomyLegRight", Vector3(0.17, -0.56, 0.0), Vector3(0.15, 0.52, 0.18), _chaos3d_material("player_anatomy_leg_right_idle", Color("57e3ff"), 0.46, 0.14))
	var anatomy_foot_left := _chaos3d_add_child_box(chaos3d_player, "PlayerAnatomyFootLeft", Vector3(-0.17, -0.86, -0.10), Vector3(0.20, 0.11, 0.38), _chaos3d_material("player_anatomy_foot_left_idle", Color("10141f"), 0.54, 0.08))
	var anatomy_foot_right := _chaos3d_add_child_box(chaos3d_player, "PlayerAnatomyFootRight", Vector3(0.17, -0.86, -0.10), Vector3(0.20, 0.11, 0.38), _chaos3d_material("player_anatomy_foot_right_idle", Color("10141f"), 0.54, 0.08))
	var anatomy_back_rig := _chaos3d_add_child_box(chaos3d_player, "PlayerAnatomyBackRig", Vector3(0.0, 0.18, 0.32), Vector3(0.42, 0.48, 0.16), _chaos3d_material("player_anatomy_back_rig_idle", Color("ff5fd2"), 0.36, 0.26))
	var grip_left := _chaos3d_add_child_sphere(chaos3d_player, "PlayerGripLeft", Vector3(-0.40, 0.18, -0.42), 0.11, _chaos3d_material("player_grip_left_idle", Color("f5f7fc"), 0.38, 0.24))
	var grip_right := _chaos3d_add_child_sphere(chaos3d_player, "PlayerGripRight", Vector3(0.40, 0.18, -0.42), 0.11, _chaos3d_material("player_grip_right_idle", Color("f5f7fc"), 0.38, 0.24))
	var brace_left := _chaos3d_add_child_box(chaos3d_player, "PlayerBraceLeft", Vector3(-0.34, 0.20, -0.28), Vector3(0.16, 0.14, 0.42), _chaos3d_material("player_brace_left_idle", Color("57e3ff"), 0.34, 0.28))
	var brace_right := _chaos3d_add_child_box(chaos3d_player, "PlayerBraceRight", Vector3(0.34, 0.20, -0.28), Vector3(0.16, 0.14, 0.42), _chaos3d_material("player_brace_right_idle", Color("ffc857"), 0.34, 0.28))
	var face_visor := _chaos3d_add_child_box(chaos3d_player, "PlayerFaceVisor", Vector3(0.0, 0.74, -0.22), Vector3(0.34, 0.12, 0.045), _chaos3d_material("player_face_visor_idle", Color("57e3ff"), 0.24, 0.46))
	var face_eye_left := _chaos3d_add_child_sphere(chaos3d_player, "PlayerFaceEyeLeft", Vector3(-0.09, 0.75, -0.25), 0.04, _chaos3d_material("player_face_eye_left_idle", Color("f5f7fc"), 0.22, 0.54))
	var face_eye_right := _chaos3d_add_child_sphere(chaos3d_player, "PlayerFaceEyeRight", Vector3(0.09, 0.75, -0.25), 0.04, _chaos3d_material("player_face_eye_right_idle", Color("f5f7fc"), 0.22, 0.54))
	for child in [arm_left, arm_right, trail_left, trail_right, halo, grab_anchor, health_core, combo_crown, anatomy_head, anatomy_shoulder_left, anatomy_shoulder_right, anatomy_leg_left, anatomy_leg_right, anatomy_foot_left, anatomy_foot_right, anatomy_back_rig, grip_left, grip_right, brace_left, brace_right, face_visor, face_eye_left, face_eye_right]:
		var child_mesh: MeshInstance3D = child
		child_mesh.visible = false


func _chaos3d_add_child_box(parent: Node3D, node_name: String, position: Vector3, size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = material
	node.position = position
	parent.add_child(node)
	return node


func _chaos3d_add_child_sphere(parent: Node3D, node_name: String, position: Vector3, radius: float, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = material
	node.position = position
	parent.add_child(node)
	return node


func _chaos3d_add_child_cylinder(parent: Node3D, node_name: String, position: Vector3, radius: float, height: float, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 18
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = material
	node.position = position
	parent.add_child(node)
	return node


func _chaos3d_child_mesh(parent: Node, child_name: String) -> MeshInstance3D:
	var child := parent.get_node_or_null(child_name)
	if child is MeshInstance3D:
		return child
	return null


func _set_chaos3d_child_meshes_visible(parent: Node, visible: bool) -> void:
	for child in parent.get_children():
		if child is MeshInstance3D:
			var child_mesh: MeshInstance3D = child
			child_mesh.visible = visible


func _sync_chaos_3d_scene(force: bool = false) -> void:
	if not chaos3d_ready:
		return
	var stage_ref := _display_stage()
	var palette := _map_palette(int(stage_ref.get("map_id", 1)))
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	_chaos3d_material("floor_lane_glow", accent, 0.4, 0.36)
	_chaos3d_material("player_trim", trim, 0.36, 0.48)
	_sync_chaos3d_arena_dressing(accent, trim, palette)
	_sync_chaos3d_district_skyline(stage_ref, accent, trim, palette)
	_sync_chaos3d_mission_setpieces(stage_ref, accent, trim, palette)
	_sync_chaos3d_sandbox_interactables(stage_ref, accent, trim, palette)
	_sync_chaos3d_city_traffic(stage_ref, accent, trim, palette)
	_sync_chaos3d_arena_phase_hazards(stage_ref, accent, trim, palette)
	_sync_chaos3d_sandbox_encounters(stage_ref, accent, trim, palette)
	_sync_chaos3d_sandbox_traversal_routes(stage_ref, accent, trim, palette)
	_sync_chaos3d_traversal_audio_pulses(stage_ref, accent, trim, palette)
	_sync_chaos3d_objective_beacons(stage_ref, accent, trim, palette)
	_sync_chaos3d_objective_interaction_cues(stage_ref, accent, trim, palette)
	var player_palette: Dictionary = _active_player_palette()
	chaos3d_player_material.albedo_color = player_palette.get("body", Color("57e3ff"))
	chaos3d_player_material.emission = player_palette.get("accent", Color("ff5fd2"))
	chaos3d_player.position = _arena_to_3d(player_pos, 0.68)
	chaos3d_player.rotation.y = atan2(player_facing.x, player_facing.y)
	var player_boost := 1.0 + minf(float(combo_count), 12.0) * 0.012
	var attack_pulse := 1.0 + (attack_cd / maxf(attack_cd_cap, 0.01)) * 0.08 if attack_cd > 0.0 else 1.0
	chaos3d_player.scale = Vector3(attack_pulse, player_boost, attack_pulse)
	_sync_chaos3d_player_stunt_rig(player_palette, accent, trim)
	var camera_focus := _arena_to_3d(player_pos + player_facing * 92.0, 0.0)
	chaos3d_camera.position = chaos3d_camera.position.lerp(camera_focus + Vector3(0.0, 7.0 + minf(float(combo_count), 12.0) * 0.035, 8.15), 0.16)
	chaos3d_camera.look_at(camera_focus + Vector3(0.0, 0.38, 0.0), Vector3.UP)
	for index in range(chaos3d_prop_nodes.size()):
		var prop_node := chaos3d_prop_nodes[index]
		if index >= props.size():
			prop_node.visible = false
			_set_chaos3d_child_meshes_visible(prop_node, false)
			continue
		var prop: Dictionary = props[index]
		if not bool(prop.get("active", false)):
			prop_node.visible = false
			_set_chaos3d_child_meshes_visible(prop_node, false)
			continue
		var kind := str(prop.get("kind", "crate"))
		prop_node.visible = true
		if force or str(prop_node.get_meta("mesh_kind", "")) != kind:
			prop_node.mesh = _chaos3d_prop_mesh(kind)
			prop_node.set_meta("mesh_kind", kind)
		var prop_bounce := 0.0
		if bool(prop.get("carried", false)):
			prop_bounce = 0.32 + sin(mission_time * 8.0 + float(index)) * 0.06
		elif bool(prop.get("thrown", false)):
			prop_bounce = 0.18 + absf(sin(mission_time * 12.0 + float(index))) * 0.10
		var damage_ratio := _prop_damage_ratio(prop)
		if damage_ratio > 0.01:
			prop_bounce += damage_ratio * (0.06 + 0.03 * sin(mission_time * 9.0 + float(index)))
		prop_node.position = _arena_to_3d(prop.get("pos", Vector2.ZERO), _chaos3d_prop_height(kind) + prop_bounce)
		prop_node.rotation = Vector3(
			sin(mission_time * 2.2 + float(index)) * (0.08 + damage_ratio * 0.16),
			mission_time * (2.9 if bool(prop.get("thrown", false)) else 0.28) + float(index),
			float(prop.get("hp", 1)) * 0.08 + damage_ratio * 0.18
		)
		prop_node.scale = _chaos3d_prop_scale(kind, prop) * (1.0 + prop_bounce * 0.06) * _chaos3d_damage_scale(prop)
		prop_node.material_override = _chaos3d_material("prop_%s" % kind, _chaos3d_prop_color(kind, prop), 0.68, maxf(0.06 if bool(prop.get("carried", false)) else 0.0, damage_ratio * 0.18))
		_sync_chaos3d_prop_details(prop_node, prop, kind, damage_ratio, index)
	for index in range(chaos3d_npc_nodes.size()):
		var npc_node := chaos3d_npc_nodes[index]
		if index >= npcs.size():
			npc_node.visible = false
			_set_chaos3d_child_meshes_visible(npc_node, false)
			continue
		var npc: Dictionary = npcs[index]
		if not bool(npc.get("active", false)):
			npc_node.visible = false
			_set_chaos3d_child_meshes_visible(npc_node, false)
			continue
		var archetype := str(npc.get("archetype", "panicker"))
		var state := str(npc.get("state", "idle"))
		var npc_is_boss := bool(npc.get("boss", false))
		var npc_mesh_key := "boss" if npc_is_boss else archetype
		npc_node.visible = true
		if force or str(npc_node.get_meta("mesh_key", "")) != npc_mesh_key:
			npc_node.mesh = _chaos3d_npc_mesh(archetype, npc_is_boss)
			npc_node.set_meta("mesh_key", npc_mesh_key)
		npc_node.position = _arena_to_3d(npc.get("pos", Vector2.ZERO), 0.54 if not npc_is_boss else 0.92)
		npc_node.rotation.y = mission_time * (2.0 if state in ["panic", "escape"] else 1.0) + float(index) * 0.31
		var npc_breath := 1.0 + sin(mission_time * 4.0 + float(index)) * 0.035
		var state_scale := 1.10 if state in ["panic", "escape"] else 1.0
		npc_node.scale = (Vector3(1.45, 1.65, 1.45) if npc_is_boss else Vector3.ONE * state_scale) * npc_breath
		npc_node.material_override = _chaos3d_material("npc_%s_%s" % [archetype, state], _npc_color(state, archetype), 0.55, 0.12)
		_sync_chaos3d_npc_details(npc_node, npc, archetype, state, npc_is_boss, index)
	_sync_chaos3d_combat_telegraphs(accent, trim)
	_sync_chaos3d_attack_phase_trails(accent, trim)
	for index in range(chaos3d_hazard_nodes.size()):
		var hazard_node := chaos3d_hazard_nodes[index]
		if index >= hazards.size():
			hazard_node.visible = false
			continue
		var hazard: Dictionary = hazards[index]
		if not bool(hazard.get("active", true)):
			hazard_node.visible = false
			continue
		var hazard_type := str(hazard.get("type", "none"))
		hazard_node.visible = true
		var hazard_center := _hazard_center_2d(hazard)
		var hazard_radius := maxf(float(hazard.get("radius", 96.0)), 44.0)
		if hazard_type == "security_beam":
			hazard_radius = 300.0
		if force or str(hazard_node.get_meta("mesh_type", "")) != hazard_type:
			hazard_node.mesh = _chaos3d_hazard_mesh(hazard_type)
			hazard_node.set_meta("mesh_type", hazard_type)
		hazard_node.position = _arena_to_3d(hazard_center, 0.08)
		var pulse := 1.0 + (0.12 * sin(mission_time * 7.0 + float(index)) if bool(hazard.get("live", false)) else 0.0)
		hazard_node.scale = Vector3(hazard_radius / 96.0, 0.08, hazard_radius / 96.0) * pulse
		hazard_node.material_override = _chaos3d_material("hazard_%s" % hazard_type, _hazard_color_3d(hazard_type), 0.38, 0.55 if bool(hazard.get("live", false)) else 0.24)
	_sync_chaos3d_debris(force)


func _sync_chaos3d_prop_details(prop_node: MeshInstance3D, prop: Dictionary, kind: String, damage_ratio: float, index: int) -> void:
	var prop_color := _chaos3d_prop_color(kind, prop)
	var material := _prop_material(kind)
	var carried := bool(prop.get("carried", false))
	var thrown := bool(prop.get("thrown", false))
	var pulse := 1.0 + sin(mission_time * 4.0 + float(index)) * 0.035
	var trim := _chaos3d_child_mesh(prop_node, "PropDetailTrim")
	if trim != null:
		trim.visible = true
		trim.position = _chaos3d_prop_detail_position(kind, "trim", damage_ratio)
		trim.scale = Vector3(1.0 + damage_ratio * 0.24, 1.0, 1.0 + (0.10 if thrown else 0.0)) * pulse
		trim.material_override = _chaos3d_material("prop_detail_trim_%s" % material, _chaos3d_prop_detail_color(kind, "trim", prop_color, damage_ratio), 0.44, 0.20 + damage_ratio * 0.18)
	var badge := _chaos3d_child_mesh(prop_node, "PropDetailBadge")
	if badge != null:
		badge.visible = true
		badge.position = _chaos3d_prop_detail_position(kind, "badge", damage_ratio)
		badge.scale = Vector3.ONE * (1.0 + (0.16 if carried else 0.0) + damage_ratio * 0.10)
		badge.material_override = _chaos3d_material("prop_detail_badge_%s" % kind, _chaos3d_prop_detail_color(kind, "badge", prop_color, damage_ratio), 0.46, 0.26 + (0.18 if carried else 0.0))
	var damage := _chaos3d_child_mesh(prop_node, "PropDetailDamage")
	if damage != null:
		damage.visible = damage_ratio > 0.01 or thrown
		damage.position = _chaos3d_prop_detail_position(kind, "damage", damage_ratio)
		damage.rotation_degrees = Vector3(0.0, 0.0, 18.0 + sin(mission_time * 6.0 + float(index)) * 8.0)
		damage.scale = Vector3(1.0 + damage_ratio * 1.15, 1.0, 1.0)
		damage.material_override = _chaos3d_material("prop_detail_damage_%s" % material, _chaos3d_prop_detail_color(kind, "damage", prop_color, damage_ratio), 0.34, 0.28 + damage_ratio * 0.34 + (0.12 if thrown else 0.0))
	var handle := _chaos3d_child_mesh(prop_node, "PropDetailHandle")
	if handle != null:
		handle.visible = true
		handle.position = _chaos3d_prop_detail_position(kind, "handle", damage_ratio)
		handle.rotation_degrees = Vector3(0.0, sin(mission_time * 3.2 + float(index)) * (7.0 if carried or thrown else 2.0), 0.0)
		handle.scale = Vector3(1.0 + (0.20 if carried else 0.0), 1.0 + damage_ratio * 0.18, 1.0)
		handle.material_override = _chaos3d_material("prop_detail_handle_%s" % kind, _chaos3d_prop_detail_color(kind, "handle", prop_color, damage_ratio), 0.58, 0.10 + (0.20 if carried else 0.0))
	var shard_a := _chaos3d_child_mesh(prop_node, "PropBreakShardA")
	if shard_a != null:
		shard_a.visible = damage_ratio > 0.18 or thrown
		shard_a.position = _chaos3d_prop_detail_position(kind, "shard_a", damage_ratio)
		shard_a.rotation_degrees = Vector3(0.0, 0.0, -18.0 - damage_ratio * 34.0 + sin(mission_time * 8.0 + float(index)) * 7.0)
		shard_a.scale = Vector3.ONE * (0.72 + damage_ratio * 0.78 + (0.18 if thrown else 0.0))
		shard_a.material_override = _chaos3d_material("prop_break_shard_a_%s" % material, _chaos3d_prop_detail_color(kind, "shard", prop_color, damage_ratio), 0.40, 0.26 + damage_ratio * 0.34 + (0.16 if thrown else 0.0))
	var shard_b := _chaos3d_child_mesh(prop_node, "PropBreakShardB")
	if shard_b != null:
		shard_b.visible = damage_ratio > 0.34 or thrown
		shard_b.position = _chaos3d_prop_detail_position(kind, "shard_b", damage_ratio)
		shard_b.rotation_degrees = Vector3(0.0, 0.0, 22.0 + damage_ratio * 28.0 - sin(mission_time * 7.4 + float(index)) * 6.0)
		shard_b.scale = Vector3.ONE * (0.66 + damage_ratio * 0.64 + (0.24 if thrown else 0.0))
		shard_b.material_override = _chaos3d_material("prop_break_shard_b_%s" % material, _chaos3d_prop_detail_color(kind, "shard", prop_color.lightened(0.08), damage_ratio), 0.42, 0.22 + damage_ratio * 0.30 + (0.14 if thrown else 0.0))
	var repair_glint := _chaos3d_child_mesh(prop_node, "PropRepairGlint")
	if repair_glint != null:
		repair_glint.visible = carried or damage_ratio > 0.04
		repair_glint.position = _chaos3d_prop_detail_position(kind, "glint", damage_ratio)
		repair_glint.rotation_degrees = Vector3(0.0, mission_time * 92.0 + float(index * 13), 0.0)
		repair_glint.scale = Vector3.ONE * (0.82 + sin(mission_time * 6.0 + float(index)) * 0.18 + damage_ratio * 0.42)
		repair_glint.material_override = _chaos3d_material("prop_repair_glint_%s" % kind, _chaos3d_prop_detail_color(kind, "glint", prop_color, damage_ratio), 0.30, 0.24 + damage_ratio * 0.22 + (0.20 if carried else 0.0))
	var silhouette_family := _chaos3d_prop_silhouette_family(kind)
	var silhouette_phase := mission_time * (3.2 + damage_ratio * 2.4) + float(index) * 0.47
	for component_value in ["rail", "disc", "beacon"]:
		var component := str(component_value)
		var child_name := "PropSilhouette%s" % component.capitalize()
		var silhouette := _chaos3d_child_mesh(prop_node, child_name)
		if silhouette == null:
			continue
		silhouette.visible = true
		silhouette.position = _chaos3d_prop_silhouette_position(silhouette_family, component, damage_ratio, carried, thrown, silhouette_phase)
		silhouette.rotation_degrees = _chaos3d_prop_silhouette_rotation(silhouette_family, component, damage_ratio, carried, thrown, silhouette_phase)
		silhouette.scale = _chaos3d_prop_silhouette_scale(silhouette_family, component, damage_ratio, carried, thrown, silhouette_phase)
		var silhouette_color := _chaos3d_prop_silhouette_color(silhouette_family, component, prop_color, damage_ratio)
		silhouette.material_override = _chaos3d_material("prop_silhouette_%s_%s_%s" % [silhouette_family, component, index % 5], silhouette_color, 0.38, 0.20 + damage_ratio * 0.18 + (0.18 if carried or thrown else 0.0))
	_sync_chaos3d_prop_mechanics(prop_node, kind, prop_color, damage_ratio, carried, thrown, index)
	_sync_chaos3d_prop_shells(prop_node, kind, prop_color, damage_ratio, carried, thrown, index)
	_sync_chaos3d_prop_contact_phase(prop_node, prop, kind, prop_color, damage_ratio, index)


func _sync_chaos3d_prop_mechanics(prop_node: MeshInstance3D, kind: String, prop_color: Color, damage_ratio: float, carried: bool, thrown: bool, index: int) -> void:
	var family := _chaos3d_prop_silhouette_family(kind)
	var phase := mission_time * (3.8 if thrown else 1.8) + float(index) * 0.43
	var left := _chaos3d_child_mesh(prop_node, "PropMechanicLeft")
	var right := _chaos3d_child_mesh(prop_node, "PropMechanicRight")
	var panel := _chaos3d_child_mesh(prop_node, "PropMechanicPanel")
	var side_position := Vector3(0.34, -0.24, 0.0)
	var side_rotation := Vector3(0.0, 0.0, 90.0)
	var side_scale := Vector3.ONE
	var panel_position := Vector3(0.0, 0.12, -0.48)
	var panel_rotation := Vector3.ZERO
	var panel_scale := Vector3.ONE
	match family:
		"rolling":
			side_position = Vector3(0.42, -0.26, 0.0)
			side_rotation = Vector3(0.0, phase * 96.0, 90.0)
			side_scale = Vector3(1.18, 1.18, 1.18)
			panel_position = Vector3(0.0, 0.18, -0.50)
			panel_scale = Vector3(1.18, 0.72, 1.0)
		"display":
			side_position = Vector3(0.38, 0.12, -0.18)
			side_rotation = Vector3(90.0, 0.0, 0.0)
			side_scale = Vector3(0.62, 0.62, 0.62)
			panel_position = Vector3(0.0, 0.30, -0.52)
			panel_scale = Vector3(1.46, 1.52, 1.0)
		"street":
			side_position = Vector3(0.24, -0.42, 0.0)
			side_rotation = Vector3(0.0, phase * 34.0, 0.0)
			side_scale = Vector3(0.74, 1.42, 0.74)
			panel_position = Vector3(0.0, 0.48, -0.36)
			panel_scale = Vector3(0.92, 0.62, 1.0)
		"signal":
			side_position = Vector3(0.27, 0.32, -0.18)
			side_rotation = Vector3(90.0, phase * 72.0, 0.0)
			side_scale = Vector3(0.76, 0.76, 0.76)
			panel_position = Vector3(0.0, 0.58, -0.34)
			panel_rotation = Vector3(0.0, sin(phase) * 18.0, 0.0)
			panel_scale = Vector3(0.86, 0.86, 1.0)
		"soft":
			side_position = Vector3(0.28, -0.04, -0.28)
			side_rotation = Vector3(90.0, 0.0, sin(phase) * 18.0)
			side_scale = Vector3(0.56, 0.56, 0.56)
			panel_position = Vector3(0.0, 0.10, -0.44)
			panel_scale = Vector3(1.10, 0.48, 1.0)
		_:
			side_position = Vector3(0.35, -0.20, -0.18)
			side_rotation = Vector3(90.0, 0.0, 0.0)
			side_scale = Vector3(0.66, 0.66, 0.66)
			panel_position = Vector3(0.0, 0.08, -0.50)
			panel_scale = Vector3(1.12, 0.80, 1.0)
	var mechanic_color := Color("10141f").lerp(prop_color.darkened(0.18), 0.42)
	if left != null:
		left.visible = true
		left.position = Vector3(-side_position.x, side_position.y, side_position.z)
		left.rotation_degrees = side_rotation
		left.scale = side_scale * (1.0 + damage_ratio * 0.10)
		left.material_override = _chaos3d_material("prop_mechanic_left_%s_%s" % [family, index % 5], mechanic_color, 0.44, 0.08 + (0.16 if carried or thrown else 0.0))
	if right != null:
		right.visible = true
		right.position = side_position
		right.rotation_degrees = Vector3(side_rotation.x, -side_rotation.y, -side_rotation.z)
		right.scale = side_scale * (1.0 + damage_ratio * 0.10)
		right.material_override = _chaos3d_material("prop_mechanic_right_%s_%s" % [family, index % 5], mechanic_color.lightened(0.08), 0.44, 0.08 + (0.16 if carried or thrown else 0.0))
	if panel != null:
		panel.visible = true
		panel.position = panel_position + Vector3(0.0, damage_ratio * 0.08, -damage_ratio * 0.05)
		panel.rotation_degrees = panel_rotation + Vector3(damage_ratio * 12.0, sin(phase) * damage_ratio * 14.0, damage_ratio * 18.0)
		panel.scale = panel_scale * (1.0 + (0.10 if carried else 0.0))
		var panel_color := prop_color.lightened(0.16) if family in ["display", "signal"] else prop_color.lerp(Color("ffc857"), 0.20)
		panel.material_override = _chaos3d_material("prop_mechanic_panel_%s_%s" % [family, index % 5], panel_color, 0.30, 0.22 + (0.24 if family in ["display", "signal"] else 0.08) + damage_ratio * 0.16)


func _sync_chaos3d_prop_shells(prop_node: MeshInstance3D, kind: String, prop_color: Color, damage_ratio: float, carried: bool, thrown: bool, index: int) -> void:
	var family := _chaos3d_prop_silhouette_family(kind)
	var phase := mission_time * (7.2 if thrown else (3.6 if carried else 1.8)) + float(index) * 0.49
	var break_state := clampf((damage_ratio - 0.48) / 0.52, 0.0, 1.0)
	var separation := damage_ratio * 0.16 + break_state * 0.24 + (0.10 if thrown else 0.0)
	var side_position := Vector3(0.38 + separation, 0.04, 0.0)
	var side_scale := Vector3.ONE
	var top_position := Vector3(0.0, 0.40 + separation * 0.72, 0.0)
	var top_scale := Vector3.ONE
	match family:
		"rolling":
			side_position = Vector3(0.46 + separation, -0.02, 0.0)
			side_scale = Vector3(0.72, 0.72, 1.18)
			top_position = Vector3(0.0, 0.36 + separation, 0.0)
			top_scale = Vector3(1.28, 0.76, 1.08)
		"display":
			side_position = Vector3(0.34 + separation, 0.22, 0.02)
			side_scale = Vector3(0.82, 1.48, 0.86)
			top_position = Vector3(0.0, 0.62 + separation, 0.02)
			top_scale = Vector3(1.10, 0.74, 0.86)
		"street":
			side_position = Vector3(0.28 + separation, 0.18, 0.0)
			side_scale = Vector3(0.64, 1.72, 0.68)
			top_position = Vector3(0.0, 0.72 + separation, 0.0)
			top_scale = Vector3(0.82, 0.68, 0.72)
		"signal":
			side_position = Vector3(0.30 + separation, 0.26, -0.02)
			side_scale = Vector3(0.72, 1.24, 0.76)
			top_position = Vector3(0.0, 0.66 + separation, -0.02)
			top_scale = Vector3(0.86, 0.74, 0.80)
		"soft":
			side_position = Vector3(0.34 + separation, 0.02, 0.0)
			side_scale = Vector3(0.74, 0.62, 1.02)
			top_position = Vector3(0.0, 0.30 + separation * 0.6, 0.0)
			top_scale = Vector3(1.04, 0.56, 1.06)
	var shell_color := prop_color.lightened(0.12)
	for side_value in [-1, 1]:
		var side := int(side_value)
		var side_name := "Left" if side < 0 else "Right"
		var shell := _chaos3d_child_mesh(prop_node, "PropShell%s" % side_name)
		if shell == null:
			continue
		shell.visible = true
		shell.position = Vector3(float(side) * (side_position.x + break_state * 0.18), side_position.y + sin(phase + float(side)) * (damage_ratio * 0.05 + break_state * 0.10) + break_state * 0.12, side_position.z + break_state * 0.10)
		shell.rotation_degrees = Vector3(damage_ratio * 12.0 + break_state * 28.0, float(side) * (damage_ratio * 18.0 + break_state * 42.0 + (phase * 28.0 if thrown else sin(phase) * 3.0)), float(side) * (damage_ratio * 22.0 + break_state * 48.0 + (14.0 if thrown else 0.0)))
		shell.scale = side_scale * (1.0 + (0.08 if carried else 0.0) - break_state * 0.12)
		var side_color := shell_color.lerp(Color("ffc857") if side < 0 else Color("57e3ff"), 0.12 + damage_ratio * 0.16)
		shell.material_override = _chaos3d_material("prop_shell_%s_%s_%s" % [family, side_name, index % 5], side_color, 0.36, 0.14 + damage_ratio * 0.24 + (0.16 if carried or thrown else 0.0))
	var top := _chaos3d_child_mesh(prop_node, "PropShellTop")
	if top != null:
		top.visible = true
		top.position = top_position + Vector3(break_state * 0.16, sin(phase * 0.72) * damage_ratio * 0.06 + break_state * 0.28, break_state * 0.12)
		top.rotation_degrees = Vector3(-damage_ratio * 14.0 - break_state * 36.0, phase * (34.0 if thrown else 3.0) + break_state * 24.0, damage_ratio * 20.0 + break_state * 44.0)
		top.scale = top_scale * (1.0 + (0.12 if carried else 0.0) - break_state * 0.16)
		top.material_override = _chaos3d_material("prop_shell_%s_top_%s" % [family, index % 5], shell_color.lerp(Color("f5f7fc"), 0.18), 0.32, 0.18 + damage_ratio * 0.28 + (0.18 if thrown else 0.0))


func _sync_chaos3d_prop_contact_phase(prop_node: MeshInstance3D, prop: Dictionary, kind: String, prop_color: Color, damage_ratio: float, index: int) -> void:
	var impact_t := clampf(float(prop.get("impact_timer", 0.0)) / 0.48, 0.0, 1.0)
	var carried := bool(prop.get("carried", false))
	var thrown := bool(prop.get("thrown", false))
	var contact_strength := maxf(impact_t, 0.56 if thrown else 0.0)
	var phase := mission_time * (8.0 + contact_strength * 4.0) + float(index) * 0.61
	var contact_color := Color("ffc857").lerp(prop_color.lightened(0.18), 0.34)
	var arc := _chaos3d_child_mesh(prop_node, "PropContactArc")
	if arc != null:
		arc.visible = contact_strength > 0.01
		arc.position = Vector3(0.0, -0.40 + sin(phase) * 0.025, 0.0)
		arc.rotation_degrees = Vector3(0.0, mission_time * (118.0 if thrown else 62.0) + float(index * 17), sin(phase * 0.72) * 12.0)
		arc.scale = Vector3.ONE * (0.72 + contact_strength * 0.92 + damage_ratio * 0.22)
		arc.material_override = _chaos3d_material("prop_contact_arc_%s_%s" % [kind, index % 5], contact_color, 0.24, 0.30 + contact_strength * 0.52)
	var core := _chaos3d_child_mesh(prop_node, "PropContactCore")
	if core != null:
		core.visible = contact_strength > 0.01 or carried and damage_ratio > 0.20
		core.position = Vector3(sin(phase * 0.83) * 0.18, 0.18 + cos(phase) * 0.12 + contact_strength * 0.10, -0.46)
		core.rotation_degrees = Vector3(phase * 21.0, phase * 34.0, phase * 13.0)
		core.scale = Vector3.ONE * (0.68 + contact_strength * 0.92 + sin(phase * 1.7) * 0.10)
		core.material_override = _chaos3d_material("prop_contact_core_%s_%s" % [kind, index % 5], contact_color.lightened(0.18), 0.22, 0.42 + contact_strength * 0.46)
	var plate := _chaos3d_child_mesh(prop_node, "PropBreakoffPlate")
	if plate != null:
		plate.visible = damage_ratio > 0.22 or contact_strength > 0.01
		var breakoff := clampf(damage_ratio * 0.72 + contact_strength * 0.46, 0.0, 1.0)
		plate.position = Vector3(0.0, 0.28 + breakoff * 0.28 + sin(phase) * 0.05, -0.48 - breakoff * 0.18)
		plate.rotation_degrees = Vector3(-12.0 - breakoff * 34.0, sin(phase * 0.68) * (18.0 + breakoff * 42.0), 18.0 + breakoff * 52.0)
		plate.scale = Vector3(1.0 + breakoff * 0.36, 1.0, 1.0 - breakoff * 0.20)
		plate.material_override = _chaos3d_material("prop_breakoff_plate_%s_%s" % [_prop_material(kind), index % 5], prop_color.lerp(Color("ff6b57"), 0.44 + damage_ratio * 0.22), 0.32, 0.24 + breakoff * 0.42)


func _chaos3d_prop_detail_position(kind: String, detail: String, damage_ratio: float) -> Vector3:
	var tall := kind in ["vending", "speaker_box", "screen", "arcade_cabinet", "neon_totem", "camera_tripod", "street_sign", "lamp"]
	var low := kind in ["bench", "cart", "food_tray", "laundry_cart", "office_chair", "gym_bag", "toy_block"]
	match detail:
		"trim":
			return Vector3(0.0, 0.18 if low else (0.36 if tall else 0.24), -0.37)
		"badge":
			return Vector3(-0.22, 0.32 if tall else 0.22, -0.39)
		"damage":
			return Vector3(0.22, 0.40 if tall else 0.28 + damage_ratio * 0.06, -0.40)
		"handle":
			return Vector3(0.0, 0.52 if tall else (0.24 if low else 0.38), 0.0)
		"shard_a":
			return Vector3(-0.30 - damage_ratio * 0.10, (0.40 if tall else 0.24) + damage_ratio * 0.10, -0.44)
		"shard_b":
			return Vector3(0.30 + damage_ratio * 0.10, (0.32 if tall else 0.16) + damage_ratio * 0.08, -0.43)
		"glint":
			return Vector3(0.0, 0.58 if tall else (0.34 if low else 0.46), -0.45)
		_:
			return Vector3.ZERO


func _chaos3d_prop_detail_color(kind: String, detail: String, prop_color: Color, damage_ratio: float) -> Color:
	match detail:
		"trim":
			return prop_color.lightened(0.12).lerp(Color("57e3ff"), 0.24)
		"badge":
			return Color("ffc857").lerp(prop_color, 0.18 + damage_ratio * 0.18)
		"damage":
			return Color("ff6b57").lerp(Color("10141f"), damage_ratio * 0.28)
		"shard":
			return Color("ff6b57").lerp(prop_color, 0.20 + damage_ratio * 0.20)
		"glint":
			return Color("b8ff65").lerp(prop_color.lightened(0.22), 0.24 + damage_ratio * 0.16)
		"handle":
			if kind in ["screen", "arcade_cabinet", "neon_totem"]:
				return Color("ff5fd2").lerp(Color("57e3ff"), 0.34)
			return Color("f5f7fc").lerp(prop_color, 0.24)
		_:
			return prop_color


func _chaos3d_prop_silhouette_family(kind: String) -> String:
	if kind in ["cart", "office_chair", "laundry_cart"]:
		return "rolling"
	if kind in ["vending", "speaker_box", "screen", "arcade_cabinet"]:
		return "display"
	if kind in ["barrel", "trashcan", "cone", "street_sign", "lamp"]:
		return "street"
	if kind in ["neon_totem", "camera_tripod"]:
		return "signal"
	if kind in ["gym_bag", "plant", "food_tray"]:
		return "soft"
	return "crate"


func _chaos3d_prop_silhouette_position(family: String, component: String, damage_ratio: float, carried: bool, thrown: bool, phase: float) -> Vector3:
	var lift := (0.12 if carried else 0.0) + (absf(sin(phase)) * 0.08 if thrown else 0.0)
	var damage_shift := damage_ratio * 0.08
	match family:
		"rolling":
			if component == "rail":
				return Vector3(0.0, 0.48 + lift, 0.06)
			if component == "disc":
				return Vector3(0.46 + damage_shift, -0.16 + lift, -0.10)
			return Vector3(0.0, 0.44 + lift, -0.38)
		"display":
			if component == "rail":
				return Vector3(0.0, 0.48 + lift, -0.30)
			if component == "disc":
				return Vector3(0.26 + damage_shift, 0.12 + lift, -0.34)
			return Vector3(0.0, 0.70 + lift, -0.34)
		"street":
			if component == "rail":
				return Vector3(0.0, 0.20 + lift, -0.36)
			if component == "disc":
				return Vector3(0.0, -0.34 + lift, 0.0)
			return Vector3(0.0, 0.62 + lift, -0.18)
		"signal":
			if component == "rail":
				return Vector3(0.0, 0.74 + lift, -0.04)
			if component == "disc":
				return Vector3(0.0, -0.50 + lift, 0.0)
			return Vector3(0.0, 1.02 + lift, -0.02)
		"soft":
			if component == "rail":
				return Vector3(0.0, 0.24 + lift, -0.30)
			if component == "disc":
				return Vector3(0.28 + damage_shift, 0.05 + lift, -0.24)
			return Vector3(0.0, 0.48 + lift, -0.18)
		_:
			if component == "rail":
				return Vector3(0.0, 0.30 + lift, -0.36)
			if component == "disc":
				return Vector3(0.30 + damage_shift, 0.02 + lift, -0.32)
			return Vector3(0.0, 0.52 + lift, -0.22)


func _chaos3d_prop_silhouette_rotation(family: String, component: String, damage_ratio: float, carried: bool, thrown: bool, phase: float) -> Vector3:
	var wobble := sin(phase) * (4.0 + damage_ratio * 14.0)
	if component == "disc":
		if family == "rolling":
			return Vector3(0.0, phase * (38.0 if thrown else 12.0), 90.0 + wobble)
		if family in ["display", "soft", "crate"]:
			return Vector3(90.0, 0.0, wobble)
		return Vector3(0.0, phase * 18.0, wobble)
	if component == "rail":
		return Vector3(0.0, wobble * (0.8 if carried else 0.3), damage_ratio * 18.0 + (wobble if thrown else 0.0))
	return Vector3(phase * 16.0, phase * 28.0, wobble)


func _chaos3d_prop_silhouette_scale(family: String, component: String, damage_ratio: float, carried: bool, thrown: bool, phase: float) -> Vector3:
	var pulse := 1.0 + sin(phase * 1.4) * 0.06 + (0.14 if carried else 0.0) + (0.18 if thrown else 0.0)
	var damage_scale := 1.0 + damage_ratio * 0.18
	if component == "rail":
		match family:
			"rolling":
				return Vector3(1.55, 1.0, 1.0) * pulse * damage_scale
			"display":
				return Vector3(1.18, 1.60, 1.0) * pulse * damage_scale
			"signal":
				return Vector3(1.72, 0.72, 1.0) * pulse * damage_scale
			"soft":
				return Vector3(1.30, 0.72, 1.0) * pulse * damage_scale
			_:
				return Vector3(1.18, 1.0, 1.0) * pulse * damage_scale
	if component == "disc":
		var disc_scale := 1.0 + damage_ratio * 0.28
		if family in ["street", "signal"]:
			return Vector3(1.38, 0.72, 1.38) * disc_scale * pulse
		return Vector3.ONE * disc_scale * pulse
	var beacon_scale := 0.86 + damage_ratio * 0.34 + absf(sin(phase * 1.7)) * 0.22
	if family == "signal":
		beacon_scale += 0.34
	return Vector3.ONE * beacon_scale


func _chaos3d_prop_silhouette_color(family: String, component: String, prop_color: Color, damage_ratio: float) -> Color:
	if component == "rail":
		if family == "street":
			return Color("ffc857").lerp(Color("ff6b57"), damage_ratio * 0.42)
		if family == "signal":
			return Color("57e3ff").lerp(Color("ff5fd2"), 0.38)
		return prop_color.lightened(0.18).lerp(Color("f5f7fc"), 0.16)
	if component == "disc":
		return Color("10141f").lerp(prop_color, 0.34 + damage_ratio * 0.18)
	if family == "signal":
		return Color("ff5fd2").lerp(Color("57e3ff"), absf(sin(mission_time * 2.8)) * 0.46)
	return Color("b8ff65").lerp(prop_color.lightened(0.20), 0.22 + damage_ratio * 0.16)


func _sync_chaos3d_player_stunt_rig(player_palette: Dictionary, accent: Color, trim: Color) -> void:
	if chaos3d_player == null:
		return
	var profile := _chaos3d_player_stunt_profile(
		{
			"health": player_health,
			"attack_cd": attack_cd,
			"held_prop": held_prop_index >= 0,
			"combo": combo_count,
			"score": chaos_score,
			"mission": _mission_type(),
			"moving": mode == "play" and player_facing.length() > 0.01,
			"hit_cd": player_hit_cd,
			"destroyed": destroyed_props,
			"defeated": defeated_npcs,
		}
	)
	var family := str(profile.get("family", "dash_trail"))
	var urgency := clampf(float(profile.get("urgency", 0.35)), 0.0, 1.0)
	var body_color: Color = player_palette.get("body", Color("57e3ff"))
	var accent_color: Color = player_palette.get("accent", Color("ff5fd2"))
	var action_color := _chaos3d_player_stunt_color(family, body_color, accent_color, accent, trim)
	var phase := mission_time * (3.6 + urgency * 3.2) + float(combo_count) * 0.14
	var components := {
		"PlayerStuntArmLeft": "left_arm",
		"PlayerStuntArmRight": "right_arm",
		"PlayerStuntTrailLeft": "left_trail",
		"PlayerStuntTrailRight": "right_trail",
		"PlayerStuntImpactHalo": "halo",
		"PlayerStuntGrabAnchor": "grab",
		"PlayerStuntHealthCore": "core",
		"PlayerStuntComboCrown": "crown",
	}
	for child_name in components.keys():
		var child := _chaos3d_child_mesh(chaos3d_player, str(child_name))
		if child == null:
			continue
		var component := str(components[child_name])
		child.visible = true
		child.position = _chaos3d_player_stunt_position(family, component, urgency, phase)
		child.rotation_degrees = _chaos3d_player_stunt_rotation(family, component, urgency, phase)
		child.scale = _chaos3d_player_stunt_scale(family, component, urgency, phase)
		var component_color := _chaos3d_player_stunt_component_color(family, component, action_color, accent_color, trim)
		child.material_override = _chaos3d_material(
			"player_stunt_%s_%s" % [family, component],
			component_color,
			0.30,
			0.20 + urgency * 0.46 + (0.20 if component in ["core", "crown"] else 0.0)
		)
	_sync_chaos3d_player_anatomy(player_palette, family, urgency, phase, action_color, accent_color, trim)
	_sync_chaos3d_player_grips(family, urgency, phase, action_color, accent_color, trim)
	_sync_chaos3d_player_face(family, urgency, phase, action_color, accent_color, trim)


func _sync_chaos3d_player_anatomy(player_palette: Dictionary, family: String, urgency: float, phase: float, action_color: Color, accent_color: Color, trim: Color) -> void:
	var body_color: Color = player_palette.get("body", Color("57e3ff"))
	var stride_strength := urgency * (0.26 if family in ["dash_trail", "throw_followthrough"] else 0.14)
	var stride := sin(phase * 1.18) * stride_strength
	var crouch := 0.12 if family in ["strike_windup", "hurt_recover"] else 0.0
	var head := _chaos3d_child_mesh(chaos3d_player, "PlayerAnatomyHead")
	if head != null:
		head.visible = true
		head.position = Vector3(0.0, 0.72 - crouch + sin(phase * 0.72) * 0.025, -0.02)
		head.rotation_degrees = Vector3(-urgency * 8.0, sin(phase * 0.48) * 12.0, sin(phase * 0.82) * 5.0)
		head.scale = Vector3.ONE * (1.0 + (0.12 if family == "combo_victory" else 0.0))
		head.material_override = _chaos3d_material("player_anatomy_head_%s" % family, trim.lerp(body_color.lightened(0.22), 0.28), 0.36, 0.16 + urgency * 0.18)
	for side_value in [-1, 1]:
		var side := int(side_value)
		var side_name := "Left" if side < 0 else "Right"
		var shoulder := _chaos3d_child_mesh(chaos3d_player, "PlayerAnatomyShoulder%s" % side_name)
		if shoulder != null:
			shoulder.visible = true
			shoulder.position = Vector3(float(side) * (0.34 + urgency * 0.03), 0.28 - crouch * 0.45, -0.02 + float(side) * stride * 0.16)
			shoulder.rotation_degrees = Vector3(phase * 11.0 * float(side), urgency * 18.0 * float(side), stride * 72.0)
			shoulder.scale = Vector3.ONE * (1.0 + urgency * 0.18)
			shoulder.material_override = _chaos3d_material("player_anatomy_shoulder_%s_%s" % [family, side_name], action_color.lerp(accent_color, 0.24 if side < 0 else 0.42), 0.32, 0.20 + urgency * 0.28)
		var leg := _chaos3d_child_mesh(chaos3d_player, "PlayerAnatomyLeg%s" % side_name)
		if leg != null:
			leg.visible = true
			leg.position = Vector3(float(side) * 0.17, -0.56 + crouch * 0.24, float(side) * stride)
			leg.rotation_degrees = Vector3(float(side) * stride * 92.0 + (18.0 if family == "hurt_recover" else 0.0), 0.0, float(side) * urgency * 5.0)
			leg.scale = Vector3(1.0 + urgency * 0.08, 1.0 - crouch * 0.24, 1.0)
			leg.material_override = _chaos3d_material("player_anatomy_leg_%s_%s" % [family, side_name], body_color.darkened(0.08 if side < 0 else 0.14), 0.42, 0.12 + urgency * 0.20)
		var foot := _chaos3d_child_mesh(chaos3d_player, "PlayerAnatomyFoot%s" % side_name)
		if foot != null:
			foot.visible = true
			foot.position = Vector3(float(side) * 0.17, -0.86 + crouch * 0.30, -0.10 + float(side) * stride * 1.38)
			foot.rotation_degrees = Vector3(float(side) * stride * 74.0 - urgency * 5.0, 0.0, float(side) * 3.0)
			foot.scale = Vector3(1.0 + urgency * 0.18, 1.0, 1.0 + urgency * 0.28)
			foot.material_override = _chaos3d_material("player_anatomy_foot_%s_%s" % [family, side_name], Color("10141f").lerp(action_color, 0.28), 0.48, 0.10 + urgency * 0.16)
	var back_rig := _chaos3d_child_mesh(chaos3d_player, "PlayerAnatomyBackRig")
	if back_rig != null:
		back_rig.visible = true
		back_rig.position = Vector3(0.0, 0.18 - crouch * 0.42, 0.32 + urgency * 0.04)
		back_rig.rotation_degrees = Vector3(-8.0 - urgency * 8.0, sin(phase * 0.52) * 5.0, 0.0)
		back_rig.scale = Vector3(1.0 + urgency * 0.18, 1.0 + (0.24 if family == "grab_anchor" else 0.0), 1.0)
		back_rig.material_override = _chaos3d_material("player_anatomy_back_rig_%s" % family, accent_color.lerp(action_color, 0.42), 0.30, 0.24 + urgency * 0.34)


func _sync_chaos3d_player_grips(family: String, urgency: float, phase: float, action_color: Color, accent_color: Color, trim: Color) -> void:
	var holding := held_prop_index >= 0 and held_prop_index < props.size()
	var held_kind := "none"
	if holding:
		var held: Dictionary = props[held_prop_index]
		held_kind = str(held.get("kind", "crate"))
	var two_hand := holding and held_kind in ["bench", "cart", "vending", "speaker_box", "arcade_cabinet", "laundry_cart", "office_chair"]
	var attack_focus := family in ["strike_windup", "throw_followthrough"] or attack_cd > 0.0
	for side_value in [-1, 1]:
		var side := int(side_value)
		var side_name := "Left" if side < 0 else "Right"
		var grip := _chaos3d_child_mesh(chaos3d_player, "PlayerGrip%s" % side_name)
		if grip == null:
			continue
		var spread := 0.20 if two_hand else (0.34 if holding else 0.42)
		var reach := 0.58 if holding else (0.46 if attack_focus else 0.32)
		var hand_phase := sin(phase + float(side) * 0.72)
		grip.visible = true
		grip.position = Vector3(float(side) * spread, 0.18 + hand_phase * (0.035 + urgency * 0.025), -reach)
		if family == "hurt_recover":
			grip.position += Vector3(float(side) * 0.10, -0.16, 0.24)
		elif family == "combo_victory":
			grip.position += Vector3(float(side) * 0.14, 0.46, 0.36)
		grip.rotation_degrees = Vector3(-18.0 - urgency * 18.0, float(side) * (22.0 + urgency * 26.0), float(side) * (hand_phase * 34.0 + (24.0 if holding else 0.0)))
		grip.scale = Vector3(1.18 + urgency * 0.18, 0.82 if holding else 1.0, 1.28 + (0.24 if holding else urgency * 0.12))
		var grip_color := trim.lerp(action_color, 0.28 if side < 0 else 0.46).lerp(accent_color, 0.14 if holding else 0.04)
		grip.material_override = _chaos3d_material("player_grip_%s_%s_%s" % [family, held_kind, side_name], grip_color, 0.30, 0.22 + urgency * 0.24 + (0.26 if holding else 0.0))
		var brace := _chaos3d_child_mesh(chaos3d_player, "PlayerBrace%s" % side_name)
		if brace != null:
			brace.visible = holding or attack_focus or family == "hurt_recover"
			brace.position = Vector3(float(side) * (spread + 0.08), 0.20 + hand_phase * 0.04, -reach * 0.58)
			brace.rotation_degrees = Vector3(-22.0 - urgency * 12.0, float(side) * (18.0 + urgency * 24.0), float(side) * (hand_phase * 22.0 + (18.0 if two_hand else 0.0)))
			brace.scale = Vector3(1.0 + urgency * 0.16, 1.0 + (0.22 if two_hand else 0.0), 1.0 + (0.26 if holding else 0.08))
			var brace_color := action_color.lerp(Color("ffc857") if side < 0 else Color("57e3ff"), 0.24).lerp(accent_color, 0.16 if holding else 0.04)
			brace.material_override = _chaos3d_material("player_brace_%s_%s_%s" % [family, held_kind, side_name], brace_color, 0.26, 0.30 + urgency * 0.24 + (0.22 if holding else 0.0))


func _sync_chaos3d_player_face(family: String, urgency: float, phase: float, action_color: Color, accent_color: Color, trim: Color) -> void:
	var hurt := family == "hurt_recover" or player_hit_cd > 0.0
	var victory := family == "combo_victory"
	var holding := held_prop_index >= 0
	var visor := _chaos3d_child_mesh(chaos3d_player, "PlayerFaceVisor")
	if visor != null:
		visor.visible = true
		visor.position = Vector3(0.0, 0.74 - (0.05 if hurt else 0.0), -0.23)
		visor.rotation_degrees = Vector3(-4.0 - urgency * 4.0, sin(phase * 0.38) * 6.0, (18.0 if hurt else sin(phase * 0.62) * 3.0))
		visor.scale = Vector3(1.12 if victory else 1.0, 0.72 if hurt else 1.0, 1.0)
		var visor_color := action_color.lerp(Color("ff6b57"), 0.48 if hurt else 0.0).lerp(Color("ffc857"), 0.28 if victory else 0.0)
		visor.material_override = _chaos3d_material("player_face_visor_%s" % family, visor_color, 0.22, 0.34 + urgency * 0.28)
	var gaze_x := sin(phase * 0.46) * 0.018
	var gaze_y := -0.025 if holding else (0.025 if victory else 0.0)
	for side_value in [-1, 1]:
		var side := int(side_value)
		var side_name := "Left" if side < 0 else "Right"
		var eye := _chaos3d_child_mesh(chaos3d_player, "PlayerFaceEye%s" % side_name)
		if eye == null:
			continue
		eye.visible = not hurt or side > 0
		eye.position = Vector3(float(side) * 0.09 + gaze_x, 0.75 + gaze_y, -0.255)
		eye.scale = Vector3(1.30 if victory else 1.0, 0.42 if hurt else (1.18 if victory else 1.0), 1.0)
		var eye_color := trim.lerp(accent_color, 0.32).lerp(Color("ffc857"), 0.42 if victory else 0.0)
		eye.material_override = _chaos3d_material("player_face_eye_%s_%s" % [family, side_name], eye_color, 0.18, 0.48 + urgency * 0.34)


func _chaos3d_player_stunt_profile(payload: Dictionary) -> Dictionary:
	var health_value := int(payload.get("health", PLAYER_MAX_HEALTH))
	var attack_cd_value := float(payload.get("attack_cd", 0.0))
	var held_prop := bool(payload.get("held_prop", false))
	var combo_value := int(payload.get("combo", 0))
	var score_value := int(payload.get("score", 0))
	var mission_type := str(payload.get("mission", "destruction"))
	var moving := bool(payload.get("moving", false))
	var hit_cd_value := float(payload.get("hit_cd", 0.0))
	var destroyed_value := int(payload.get("destroyed", 0))
	var defeated_value := int(payload.get("defeated", 0))
	var family := _chaos3d_player_stunt_family(health_value, attack_cd_value, held_prop, combo_value, score_value, mission_type, moving, hit_cd_value, destroyed_value, defeated_value)
	var hurt_focus := health_value <= 1 or hit_cd_value > 0.0 or family == "hurt_recover"
	var attack_focus := attack_cd_value > 0.0 or family == "strike_windup"
	var grab_focus := held_prop or family == "grab_anchor"
	var combo_focus := combo_value >= 4 or family == "combo_victory"
	var dash_focus := moving or mission_type in ["escape", "survive"] or family == "dash_trail"
	var throw_focus := destroyed_value + defeated_value > 0 or family == "throw_followthrough"
	var urgency := clampf(
		0.18
		+ (0.24 if dash_focus else 0.0)
		+ (0.28 if attack_focus else 0.0)
		+ (0.26 if grab_focus else 0.0)
		+ (0.30 if hurt_focus else 0.0)
		+ minf(float(combo_value) / 14.0, 0.28)
		+ minf(float(score_value) / 180.0, 0.18),
		0.18,
		1.0
	)
	var node_count := MIN_CHAOS3D_PLAYER_STUNT_RIG_NODES
	if family in ["combo_victory", "strike_windup", "throw_followthrough"]:
		node_count += 2
	if hurt_focus:
		node_count += 1
	return {
		"family": family,
		"health": health_value,
		"attack_cd": attack_cd_value,
		"held_prop": held_prop,
		"combo": combo_value,
		"score": score_value,
		"mission": mission_type,
		"moving": moving,
		"hit_cd": hit_cd_value,
		"destroyed": destroyed_value,
		"defeated": defeated_value,
		"urgency": urgency,
		"node_count": node_count,
		"hurt_focus": hurt_focus,
		"attack_focus": attack_focus,
		"grab_focus": grab_focus,
		"combo_focus": combo_focus,
		"dash_focus": dash_focus,
		"throw_focus": throw_focus,
	}


func _chaos3d_player_stunt_family(health_value: int, attack_cd_value: float, held_prop: bool, combo_value: int, score_value: int, mission_type: String, moving: bool, hit_cd_value: float, destroyed_value: int, defeated_value: int) -> String:
	if health_value <= 1 or hit_cd_value > 0.0:
		return "hurt_recover"
	if held_prop:
		return "grab_anchor"
	if attack_cd_value > 0.0:
		return "strike_windup"
	if combo_value >= 6 or score_value >= 90:
		return "combo_victory"
	if destroyed_value + defeated_value > 0:
		return "throw_followthrough"
	if moving or mission_type in ["escape", "survive"]:
		return "dash_trail"
	var family_index: int = (abs(mission_type.hash()) + combo_value + score_value) % CHAOS3D_PLAYER_STUNT_FAMILIES.size()
	return str(CHAOS3D_PLAYER_STUNT_FAMILIES[family_index])


func _chaos3d_player_stunt_color(family: String, body_color: Color, accent_color: Color, accent: Color, trim: Color) -> Color:
	match family:
		"strike_windup":
			return Color("ff6b57").lerp(accent_color, 0.22)
		"grab_anchor":
			return Color("ffc857").lerp(trim, 0.20)
		"throw_followthrough":
			return Color("57e3ff").lerp(accent, 0.20)
		"hurt_recover":
			return Color("ff5fd2").lerp(Color("f5f7fc"), 0.18)
		"combo_victory":
			return Color("b8ff65").lerp(Color("ffc857"), 0.20)
		_:
			return body_color.lerp(accent_color, 0.34)


func _chaos3d_player_stunt_component_color(family: String, component: String, action_color: Color, accent_color: Color, trim: Color) -> Color:
	match component:
		"left_trail", "right_trail":
			return action_color.lerp(Color("57e3ff"), 0.30)
		"halo":
			return action_color.lerp(Color("b8ff65"), 0.24)
		"grab":
			return Color("ffc857").lerp(action_color, 0.18)
		"core":
			return Color("f5f7fc").lerp(action_color, 0.24)
		"crown":
			return (Color("ffc857") if family == "combo_victory" else trim).lerp(accent_color, 0.18)
		_:
			return action_color


func _chaos3d_player_stunt_position(family: String, component: String, urgency: float, phase: float) -> Vector3:
	var swing := sin(phase) * (0.06 + urgency * 0.08)
	match family:
		"strike_windup":
			match component:
				"left_arm":
					return Vector3(-0.42, 0.28 + swing, -0.18)
				"right_arm":
					return Vector3(0.44, 0.48 + swing, -0.34)
				"left_trail":
					return Vector3(-0.20, 0.08, 0.42)
				"right_trail":
					return Vector3(0.36, 0.16, -0.48)
				"halo":
					return Vector3(0.0, -0.60, 0.0)
				"grab":
					return Vector3(0.18, 0.44 + swing, -0.62)
				"core":
					return Vector3(0.0, 0.48, -0.38)
				_:
					return Vector3(0.0, 0.98 + swing, -0.08)
		"grab_anchor":
			match component:
				"left_arm":
					return Vector3(-0.46, 0.24, -0.40)
				"right_arm":
					return Vector3(0.46, 0.24, -0.40)
				"grab":
					return Vector3(0.0, 0.34, -0.76)
				"halo":
					return Vector3(0.0, -0.58, 0.0)
				_:
					return Vector3(0.0, 0.10 + swing, 0.42) if component in ["left_trail", "right_trail"] else Vector3(0.0, 0.55 + swing, -0.24)
		"hurt_recover":
			match component:
				"left_arm":
					return Vector3(-0.52, 0.14 + swing, 0.02)
				"right_arm":
					return Vector3(0.24, 0.08 - swing, -0.30)
				"halo":
					return Vector3(0.0, -0.62, 0.0)
				"core":
					return Vector3(0.0, 0.34 + swing, -0.45)
				_:
					return Vector3(0.0, 0.02, 0.50)
		"combo_victory":
			match component:
				"left_arm":
					return Vector3(-0.42, 0.62 + swing, -0.06)
				"right_arm":
					return Vector3(0.42, 0.62 - swing, -0.06)
				"crown":
					return Vector3(0.0, 1.08 + swing, -0.04)
				"halo":
					return Vector3(0.0, -0.58, 0.0)
				_:
					return Vector3(0.0, 0.08 + swing, 0.52)
		"throw_followthrough":
			match component:
				"left_arm":
					return Vector3(-0.24, 0.24 - swing, 0.10)
				"right_arm":
					return Vector3(0.56, 0.34 + swing, -0.46)
				"right_trail":
					return Vector3(0.48, 0.20, -0.58)
				"grab":
					return Vector3(0.26, 0.42, -0.70)
				_:
					return Vector3(0.0, 0.06 + swing, 0.44)
		_:
			match component:
				"left_arm":
					return Vector3(-0.42, 0.18 + swing, 0.04)
				"right_arm":
					return Vector3(0.42, 0.18 - swing, -0.16)
				"left_trail":
					return Vector3(-0.24, 0.02, 0.58)
				"right_trail":
					return Vector3(0.24, 0.02, 0.58)
				"halo":
					return Vector3(0.0, -0.58, 0.0)
				"grab":
					return Vector3(0.0, 0.28, -0.52)
				"core":
					return Vector3(0.0, 0.48, -0.38)
				_:
					return Vector3(0.0, 0.96 + swing, -0.02)


func _chaos3d_player_stunt_rotation(family: String, component: String, urgency: float, phase: float) -> Vector3:
	var wave := sin(phase) * (18.0 + urgency * 24.0)
	match family:
		"strike_windup":
			return Vector3(-22.0, 12.0, (-44.0 + wave) if component == "left_arm" else (54.0 + wave if component == "right_arm" else wave * 0.30))
		"grab_anchor":
			return Vector3(-12.0, 0.0, (-62.0 if component == "left_arm" else (62.0 if component == "right_arm" else wave * 0.22)))
		"hurt_recover":
			return Vector3(18.0, wave * 0.10, (-38.0 + wave) if component == "left_arm" else (24.0 - wave if component == "right_arm" else wave * 0.22))
		"combo_victory":
			return Vector3(0.0, wave * 0.18, (-32.0 + wave) if component == "left_arm" else (32.0 - wave if component == "right_arm" else wave * 0.20))
		"throw_followthrough":
			return Vector3(-20.0, 22.0, (-22.0 + wave) if component == "left_arm" else (72.0 + wave if component == "right_arm" else wave * 0.32))
		_:
			return Vector3(0.0, wave * 0.10, (42.0 + wave) if component == "left_arm" else (-42.0 - wave if component == "right_arm" else wave * 0.18))


func _chaos3d_player_stunt_scale(family: String, component: String, urgency: float, phase: float) -> Vector3:
	var pulse := 1.0 + sin(phase * 1.35) * 0.05 + urgency * 0.10
	match component:
		"left_trail", "right_trail":
			var trail_long := 1.0 + urgency * (0.90 if family in ["dash_trail", "throw_followthrough"] else 0.35)
			return Vector3(0.82, 0.82, trail_long) * pulse
		"halo":
			return Vector3.ONE * (1.0 + urgency * 0.55 + (0.24 if family in ["hurt_recover", "combo_victory"] else 0.0))
		"grab":
			return Vector3(1.0 + urgency * (0.80 if family == "grab_anchor" else 0.28), 1.0, 1.0 + urgency * 0.20)
		"core":
			return Vector3.ONE * (0.88 + urgency * (0.34 if family == "hurt_recover" else 0.18)) * pulse
		"crown":
			return Vector3(1.0 + urgency * 0.42, 1.0, 1.0 + urgency * 0.12) * (1.20 if family == "combo_victory" else 0.82)
		_:
			return Vector3(0.92, 1.0 + urgency * 0.32, 0.92) * pulse


func _sync_chaos3d_npc_details(npc_node: MeshInstance3D, npc: Dictionary, archetype: String, state: String, is_boss: bool, index: int) -> void:
	var body_color := _npc_color(state, archetype)
	var state_color := _chaos3d_npc_state_color(state, archetype, is_boss)
	var archetype_color := _chaos3d_npc_archetype_color(archetype, is_boss)
	var breath := 1.0 + sin(mission_time * (3.8 if state in ["panic", "escape"] else 2.4) + float(index)) * 0.045
	var head := _chaos3d_child_mesh(npc_node, "NpcDetailHead")
	if head != null:
		head.visible = true
		head.position = Vector3(0.0, 0.56 if is_boss else 0.47, -0.02)
		head.scale = Vector3.ONE * ((1.18 if is_boss else 1.0) * breath)
		head.material_override = _chaos3d_material("npc_detail_head_%s_%s" % [archetype, state], body_color.lightened(0.24), 0.50, 0.08 + (0.16 if is_boss else 0.0))
	var state_ring := _chaos3d_child_mesh(npc_node, "NpcDetailStateRing")
	if state_ring != null:
		state_ring.visible = true
		state_ring.position = Vector3(0.0, -0.52 if not is_boss else -0.58, 0.0)
		state_ring.scale = Vector3.ONE * (1.0 + (0.24 if state in ["hostile", "panic", "escape"] else 0.08) + (0.22 if is_boss else 0.0))
		state_ring.rotation_degrees.y = mission_time * (34.0 if state in ["hostile", "panic"] else 18.0) + float(index * 11)
		state_ring.material_override = _chaos3d_material("npc_detail_ring_%s_%s" % [archetype, state], state_color, 0.42, 0.30 + (0.22 if state in ["hostile", "panic", "escape"] else 0.08))
	var role_badge := _chaos3d_child_mesh(npc_node, "NpcDetailRoleBadge")
	if role_badge != null:
		role_badge.visible = true
		role_badge.position = Vector3(0.0, 0.28 if is_boss else 0.22, -0.32)
		role_badge.scale = Vector3(1.20 if is_boss else 1.0, 1.0 + (0.16 if state == "cheer" else 0.0), 1.0)
		role_badge.material_override = _chaos3d_material("npc_detail_badge_%s" % archetype, archetype_color, 0.46, 0.24 + (0.20 if state == "cheer" else 0.0))
	var accessory := _chaos3d_child_mesh(npc_node, "NpcDetailAccessory")
	if accessory != null:
		accessory.visible = true
		accessory.position = _chaos3d_npc_accessory_position(archetype, is_boss)
		accessory.scale = _chaos3d_npc_accessory_scale(archetype, is_boss, breath)
		accessory.rotation_degrees = Vector3(0.0, sin(mission_time * 2.6 + float(index)) * (12.0 if archetype in ["thrower", "camera_fan", "referee"] else 4.0), 0.0)
		accessory.material_override = _chaos3d_material("npc_detail_accessory_%s" % archetype, archetype_color.lightened(0.10), 0.48, 0.22 + (0.22 if is_boss else 0.0))
	var action_profile := _chaos3d_npc_action_rig_profile(npc, archetype, state, is_boss, index)
	var family := str(action_profile.get("family", "panic_scramble"))
	var urgency := clampf(float(action_profile.get("urgency", 0.4)), 0.0, 1.0)
	var intent_phase := mission_time * (4.0 + urgency * 2.0) + float(index) * 0.53
	var intent_color := _chaos3d_npc_intent_color(family, state_color, archetype_color, is_boss)
	for component_value in ["tool", "trail", "core"]:
		var component := str(component_value)
		var role_node := _chaos3d_child_mesh(npc_node, "NpcRole%s" % component.capitalize())
		if role_node == null:
			continue
		role_node.visible = _chaos3d_npc_role_component_visible(archetype, family, state, component, is_boss)
		role_node.position = _chaos3d_npc_role_component_position(archetype, family, component, urgency, is_boss, intent_phase)
		role_node.rotation_degrees = _chaos3d_npc_role_component_rotation(archetype, family, component, urgency, intent_phase)
		role_node.scale = _chaos3d_npc_role_component_scale(archetype, family, component, urgency, is_boss, intent_phase)
		var role_color := _chaos3d_npc_role_component_color(archetype, family, component, state_color, archetype_color, is_boss)
		role_node.material_override = _chaos3d_material("npc_role_%s_%s_%s" % [archetype, component, index % 7], role_color, 0.34, 0.24 + urgency * 0.32 + (0.20 if is_boss else 0.0))
	var intent_marker := _chaos3d_child_mesh(npc_node, "NpcIntentMarker")
	if intent_marker != null:
		intent_marker.visible = true
		intent_marker.position = _chaos3d_npc_intent_marker_position(family, urgency, is_boss, intent_phase)
		intent_marker.rotation_degrees = Vector3(0.0, mission_time * (42.0 + urgency * 28.0) + float(index * 9), sin(intent_phase) * 18.0)
		intent_marker.scale = _chaos3d_npc_intent_marker_scale(family, urgency, is_boss, intent_phase)
		intent_marker.material_override = _chaos3d_material("npc_intent_marker_%s_%s" % [family, index % 7], intent_color, 0.34, 0.30 + urgency * 0.34)
	var emotion_spark := _chaos3d_child_mesh(npc_node, "NpcEmotionSpark")
	if emotion_spark != null:
		emotion_spark.visible = true
		emotion_spark.position = _chaos3d_npc_intent_marker_position(family, urgency, is_boss, intent_phase) + Vector3(0.28 + sin(intent_phase * 0.9) * 0.08, -0.14 + cos(intent_phase * 1.2) * 0.06, 0.06)
		emotion_spark.scale = Vector3.ONE * (0.70 + urgency * 0.55 + sin(intent_phase * 1.8) * 0.12 + (0.18 if is_boss else 0.0))
		emotion_spark.material_override = _chaos3d_material("npc_emotion_spark_%s_%s" % [family, index % 7], intent_color.lightened(0.18), 0.28, 0.38 + urgency * 0.28)
	_sync_chaos3d_npc_anatomy(npc_node, archetype, state, is_boss, state_color, archetype_color, action_profile, index)
	_sync_chaos3d_npc_armor_grips(npc_node, npc, archetype, state, is_boss, state_color, archetype_color, action_profile, index)
	_sync_chaos3d_npc_face(npc_node, npc, archetype, state, is_boss, state_color, archetype_color, action_profile, index)
	_sync_chaos3d_npc_action_rig(npc_node, action_profile, state_color, archetype_color, index)
	_sync_chaos3d_npc_contact_phase(npc_node, npc, archetype, state_color, archetype_color, is_boss, index)


func _sync_chaos3d_npc_anatomy(npc_node: MeshInstance3D, archetype: String, state: String, is_boss: bool, state_color: Color, archetype_color: Color, profile: Dictionary, index: int) -> void:
	var family := str(profile.get("family", "panic_scramble"))
	var urgency := clampf(float(profile.get("urgency", 0.4)), 0.0, 1.0)
	var phase := mission_time * (3.4 + urgency * 2.8) + float(index) * 0.59
	var locomotion := 0.12 + urgency * 0.22
	if family in ["runner_dash", "panic_scramble"]:
		locomotion += 0.18
	elif family in ["guard_block", "thrower_windup", "boss_power"]:
		locomotion *= 0.46
	var stride := sin(phase) * locomotion
	var boss_scale := 1.26 if is_boss else 1.0
	for side_value in [-1, 1]:
		var side := int(side_value)
		var side_name := "Left" if side < 0 else "Right"
		var shoulder := _chaos3d_child_mesh(npc_node, "NpcAnatomyShoulder%s" % side_name)
		if shoulder != null:
			shoulder.visible = true
			shoulder.position = Vector3(float(side) * (0.31 + (0.08 if is_boss else 0.0)), 0.25 + (0.10 if is_boss else 0.0), float(side) * stride * 0.12)
			shoulder.rotation_degrees = Vector3(float(side) * phase * 9.0, float(side) * urgency * 18.0, stride * 64.0)
			shoulder.scale = Vector3.ONE * boss_scale * (1.0 + urgency * 0.14)
			shoulder.material_override = _chaos3d_material("npc_anatomy_shoulder_%s_%s_%s" % [archetype, family, side_name], archetype_color.lerp(state_color, 0.30 if side < 0 else 0.52), 0.36, 0.16 + urgency * 0.26 + (0.18 if is_boss else 0.0))
		var leg := _chaos3d_child_mesh(npc_node, "NpcAnatomyLeg%s" % side_name)
		if leg != null:
			leg.visible = true
			leg.position = Vector3(float(side) * (0.16 + (0.03 if is_boss else 0.0)), -0.52 - (0.08 if is_boss else 0.0), float(side) * stride)
			leg.rotation_degrees = Vector3(float(side) * stride * 88.0 + (12.0 if state == "panic" else 0.0), 0.0, float(side) * urgency * 4.0)
			leg.scale = Vector3(1.12 if is_boss else 1.0, 1.18 if is_boss else 1.0, 1.12 if is_boss else 1.0)
			leg.material_override = _chaos3d_material("npc_anatomy_leg_%s_%s_%s" % [archetype, state, side_name], state_color.darkened(0.08 if side < 0 else 0.14), 0.44, 0.10 + urgency * 0.18)
		var foot := _chaos3d_child_mesh(npc_node, "NpcAnatomyFoot%s" % side_name)
		if foot != null:
			foot.visible = true
			foot.position = Vector3(float(side) * (0.16 + (0.03 if is_boss else 0.0)), -0.78 - (0.16 if is_boss else 0.0), -0.08 + float(side) * stride * 1.34)
			foot.rotation_degrees = Vector3(float(side) * stride * 68.0 - urgency * 4.0, 0.0, float(side) * 2.5)
			foot.scale = Vector3((1.18 if is_boss else 1.0) + urgency * 0.12, 1.0, (1.24 if is_boss else 1.0) + urgency * 0.24)
			foot.material_override = _chaos3d_material("npc_anatomy_foot_%s_%s_%s" % [archetype, family, side_name], Color("10141f").lerp(archetype_color, 0.26), 0.50, 0.08 + urgency * 0.14)


func _sync_chaos3d_npc_armor_grips(npc_node: MeshInstance3D, npc: Dictionary, archetype: String, state: String, is_boss: bool, state_color: Color, archetype_color: Color, profile: Dictionary, index: int) -> void:
	var family := str(profile.get("family", "panic_scramble"))
	var urgency := clampf(float(profile.get("urgency", 0.4)), 0.0, 1.0)
	var phase := mission_time * (4.2 + urgency * 2.8) + float(index) * 0.67
	var max_health := maxi(_npc_max_health(archetype), 1)
	if is_boss:
		max_health = maxi(max_health, int(active_stage.get("boss_health", max_health)))
	var armor_damage := 1.0 - clampf(float(npc.get("health", max_health)) / float(max_health), 0.0, 1.0)
	var hit_t := clampf(float(npc.get("hit_recovery_timer", 0.0)) / 0.48, 0.0, 1.0)
	var armored_role := archetype in ["guard", "referee", "thrower", "rival", "boss"] or family in ["guard_block", "thrower_windup", "boss_power"] or is_boss
	var chest := _chaos3d_child_mesh(npc_node, "NpcArmorChest")
	if chest != null:
		chest.visible = armored_role
		chest.position = Vector3(0.0, 0.14 + (0.08 if is_boss else 0.0) + armor_damage * 0.10, -0.35 - armor_damage * 0.12)
		chest.rotation_degrees = Vector3(-6.0 - urgency * 8.0 - armor_damage * 18.0, sin(phase * 0.44) * (5.0 + hit_t * 16.0), sin(phase) * urgency * 4.0 + armor_damage * 24.0)
		chest.scale = Vector3(1.18 if is_boss else 1.0, 1.14 if family == "guard_block" else 1.0, 1.0) * (1.0 - armor_damage * 0.10)
		chest.material_override = _chaos3d_material("npc_armor_chest_%s_%s_%s" % [archetype, family, index % 7], archetype_color.lerp(Color("ff6b57"), armor_damage * 0.54).lerp(state_color, 0.18), 0.28, 0.20 + urgency * 0.30 + armor_damage * 0.24 + (0.22 if is_boss else 0.0))
	for side_value in [-1, 1]:
		var side := int(side_value)
		var side_name := "Left" if side < 0 else "Right"
		var shoulder_plate := _chaos3d_child_mesh(npc_node, "NpcArmor%s" % side_name)
		if shoulder_plate != null:
			shoulder_plate.visible = armored_role
			shoulder_plate.position = Vector3(float(side) * (0.35 + (0.07 if is_boss else 0.0) + armor_damage * 0.12), 0.29 + (0.08 if is_boss else 0.0) + armor_damage * 0.08, -0.08 + armor_damage * 0.06)
			shoulder_plate.rotation_degrees = Vector3(-8.0 - armor_damage * 16.0, float(side) * (16.0 + urgency * 12.0 + armor_damage * 32.0), float(side) * (10.0 + sin(phase) * 8.0 + armor_damage * 34.0))
			shoulder_plate.scale = Vector3.ONE * (1.16 if is_boss else 1.0) * (1.0 + urgency * 0.10 - armor_damage * 0.12)
			shoulder_plate.material_override = _chaos3d_material("npc_armor_%s_%s_%s_%s" % [archetype, family, side_name, index % 7], archetype_color.lerp(Color("ff6b57"), armor_damage * 0.48).lerp(Color("ffc857") if side < 0 else Color("57e3ff"), 0.14), 0.32, 0.18 + urgency * 0.26 + armor_damage * 0.20)
		var grip := _chaos3d_child_mesh(npc_node, "NpcGrip%s" % side_name)
		if grip == null:
			continue
		var tool_focus := family in ["thrower_windup", "guard_block", "boss_power"] or archetype in ["thrower", "camera_fan", "referee"]
		var reach := 0.12 + urgency * (0.16 if tool_focus else 0.08)
		grip.visible = true
		grip.position = Vector3(float(side) * (0.38 - (reach if tool_focus else 0.0)), 0.06 + cos(phase + float(side)) * 0.06, -0.34 - (reach if tool_focus else 0.0))
		grip.rotation_degrees = Vector3(phase * 18.0, float(side) * urgency * 28.0, float(side) * sin(phase) * 24.0)
		grip.scale = Vector3(1.0 + urgency * 0.22, 0.82 if tool_focus else 1.0, 1.12 + urgency * 0.18) * (1.16 if is_boss else 1.0)
		grip.material_override = _chaos3d_material("npc_grip_%s_%s_%s" % [archetype, family, side_name], state_color.lightened(0.20).lerp(archetype_color, 0.30), 0.38, 0.14 + urgency * 0.24)


func _sync_chaos3d_npc_face(npc_node: MeshInstance3D, npc: Dictionary, archetype: String, state: String, is_boss: bool, state_color: Color, archetype_color: Color, profile: Dictionary, index: int) -> void:
	var family := str(profile.get("family", "panic_scramble"))
	var urgency := clampf(float(profile.get("urgency", 0.4)), 0.0, 1.0)
	var hit_t := clampf(float(npc.get("hit_recovery_timer", 0.0)) / 0.48, 0.0, 1.0)
	var phase := mission_time * (3.6 + urgency * 2.2) + float(index) * 0.41
	var gaze_x := sin(phase * 0.54) * (0.018 + urgency * 0.025)
	var gaze_y := -0.025 if state in ["panic", "escape"] else (0.018 if state == "cheer" else 0.0)
	for side_value in [-1, 1]:
		var side := int(side_value)
		var side_name := "Left" if side < 0 else "Right"
		var eye := _chaos3d_child_mesh(npc_node, "NpcFaceEye%s" % side_name)
		if eye == null:
			continue
		eye.visible = hit_t <= 0.01 or side > 0
		eye.position = Vector3(float(side) * (0.08 + (0.015 if is_boss else 0.0)) + gaze_x, (0.58 if is_boss else 0.50) + gaze_y, -0.215 - (0.025 if is_boss else 0.0))
		eye.scale = Vector3(1.24 if state in ["panic", "hostile"] else 1.0, 0.42 if hit_t > 0.01 else (1.18 if state == "cheer" else 1.0), 1.0) * (1.12 if is_boss else 1.0)
		var eye_color := state_color.lightened(0.28).lerp(archetype_color, 0.28)
		eye.material_override = _chaos3d_material("npc_face_eye_%s_%s_%s" % [archetype, state, side_name], eye_color, 0.20, 0.38 + urgency * 0.30 + (0.18 if is_boss else 0.0))
	var mouth := _chaos3d_child_mesh(npc_node, "NpcFaceMouth")
	if mouth != null:
		mouth.visible = true
		mouth.position = Vector3(0.0, 0.40 + (0.08 if is_boss else 0.0), -0.225)
		mouth.rotation_degrees = Vector3(0.0, sin(phase * 0.44) * 4.0, (18.0 if state == "cheer" else (-18.0 if state in ["panic", "escape"] else hit_t * 28.0)))
		var mouth_open := 1.0 + (0.90 if state in ["panic", "cheer", "hostile"] else 0.0) + urgency * 0.18
		mouth.scale = Vector3(1.22 if is_boss else 1.0, mouth_open, 1.0)
		var mouth_color := Color("ff6b57") if state in ["panic", "hostile"] else (Color("b8ff65") if state == "cheer" else state_color.darkened(0.34))
		mouth.material_override = _chaos3d_material("npc_face_mouth_%s_%s_%s" % [archetype, state, family], mouth_color, 0.30, 0.18 + urgency * 0.24 + hit_t * 0.24)


func _sync_chaos3d_npc_contact_phase(npc_node: MeshInstance3D, npc: Dictionary, archetype: String, state_color: Color, archetype_color: Color, is_boss: bool, index: int) -> void:
	var hit_t := clampf(float(npc.get("hit_recovery_timer", 0.0)) / 0.48, 0.0, 1.0)
	var max_health := maxi(_npc_max_health(archetype), int(npc.get("health", 1)))
	if is_boss:
		max_health = maxi(max_health, int(active_stage.get("boss_health", max_health)))
	var health_ratio := clampf(float(npc.get("health", max_health)) / float(maxi(max_health, 1)), 0.0, 1.0)
	var wound_ratio := 1.0 - health_ratio
	var phase := mission_time * (9.0 + hit_t * 4.0) + float(index) * 0.73
	var hit_color := Color("ffc857").lerp(Color("ff6b57"), wound_ratio * 0.72)
	var plate := _chaos3d_child_mesh(npc_node, "NpcHitPlate")
	if plate != null:
		plate.visible = hit_t > 0.01 or wound_ratio > 0.34
		plate.position = Vector3(0.0, (0.34 if is_boss else 0.22) + hit_t * 0.16, -0.40 - hit_t * 0.14)
		plate.rotation_degrees = Vector3(-10.0 - hit_t * 28.0, sin(phase) * (14.0 + hit_t * 28.0), 18.0 + wound_ratio * 42.0)
		plate.scale = Vector3(1.0 + hit_t * 0.48 + (0.22 if is_boss else 0.0), 1.0, 1.0 - wound_ratio * 0.18)
		plate.material_override = _chaos3d_material("npc_hit_plate_%s_%s" % [archetype, index % 7], hit_color, 0.28, 0.30 + hit_t * 0.48 + wound_ratio * 0.18)
	var spark := _chaos3d_child_mesh(npc_node, "NpcHitSpark")
	if spark != null:
		spark.visible = hit_t > 0.01
		spark.position = Vector3(0.28 + sin(phase) * 0.22, 0.42 + cos(phase * 1.3) * 0.18, -0.38 - hit_t * 0.12)
		spark.rotation_degrees = Vector3(phase * 34.0, phase * 58.0, phase * 21.0)
		spark.scale = Vector3.ONE * (0.62 + hit_t * 1.14 + sin(phase * 1.8) * 0.14 + (0.24 if is_boss else 0.0))
		spark.material_override = _chaos3d_material("npc_hit_spark_%s_%s" % [archetype, index % 7], hit_color.lightened(0.22), 0.20, 0.48 + hit_t * 0.58)
	var ring := _chaos3d_child_mesh(npc_node, "NpcRecoveryRing")
	if ring != null:
		ring.visible = hit_t > 0.01
		ring.position = Vector3(0.0, -0.46 + (1.0 - hit_t) * 0.08, 0.0)
		ring.rotation_degrees = Vector3(0.0, mission_time * 124.0 + float(index * 19), sin(phase * 0.72) * 10.0)
		ring.scale = Vector3.ONE * (0.72 + (1.0 - hit_t) * 0.68 + wound_ratio * 0.20 + (0.18 if is_boss else 0.0))
		ring.material_override = _chaos3d_material("npc_recovery_ring_%s_%s" % [archetype, index % 7], state_color.lerp(archetype_color, 0.38), 0.24, 0.32 + hit_t * 0.46)


func _chaos3d_npc_action_rig_profile(npc: Dictionary, archetype: String, state: String, is_boss: bool, index: int) -> Dictionary:
	var family := _chaos3d_npc_action_rig_family(archetype, state, is_boss)
	var attack_cd_value := float(npc.get("attack_cd", 0.0))
	var health_value := int(npc.get("health", 1))
	var urgency := clampf((0.34 if state in ["hostile", "panic", "escape"] else 0.18) + (0.28 if attack_cd_value > 0.0 else 0.0) + (0.24 if is_boss else 0.0), 0.18, 1.0)
	var action_nodes := 4
	if family in ["boss_power", "thrower_windup", "guard_block"]:
		action_nodes += 1
	if family in ["runner_dash", "panic_scramble"]:
		action_nodes += 2
	return {
		"family": family,
		"archetype": archetype,
		"state": state,
		"is_boss": is_boss,
		"attack_cd": attack_cd_value,
		"health": health_value,
		"urgency": urgency,
		"action_nodes": action_nodes,
		"index": index,
	}


func _chaos3d_npc_action_rig_family(archetype: String, state: String, is_boss: bool) -> String:
	if is_boss or archetype == "boss":
		return "boss_power"
	if archetype == "thrower":
		return "thrower_windup"
	if archetype in ["guard", "referee"] and state == "hostile":
		return "guard_block"
	if archetype == "runner" or state == "escape":
		return "runner_dash"
	if archetype in ["hype", "vendor", "camera_fan"] or state == "cheer":
		return "hype_cheer"
	if state == "panic" or archetype == "panicker":
		return "panic_scramble"
	var family_index: int = (abs(archetype.hash()) + abs(state.hash())) % CHAOS3D_NPC_ACTION_RIG_FAMILIES.size()
	return str(CHAOS3D_NPC_ACTION_RIG_FAMILIES[family_index])


func _sync_chaos3d_npc_action_rig(npc_node: MeshInstance3D, profile: Dictionary, state_color: Color, archetype_color: Color, index: int) -> void:
	var family := str(profile.get("family", "panic_scramble"))
	var urgency := clampf(float(profile.get("urgency", 0.4)), 0.0, 1.0)
	var is_boss := bool(profile.get("is_boss", false))
	var phase := mission_time * (4.4 + urgency * 2.2) + float(index) * 0.67
	var action_color := _chaos3d_npc_action_rig_color(family, state_color, archetype_color)
	var left := _chaos3d_child_mesh(npc_node, "NpcActionArmLeft")
	var right := _chaos3d_child_mesh(npc_node, "NpcActionArmRight")
	var cue := _chaos3d_child_mesh(npc_node, "NpcActionCue")
	var ring := _chaos3d_child_mesh(npc_node, "NpcActionRing")
	if left != null:
		left.visible = true
		left.position = _chaos3d_npc_action_rig_position(family, "left", urgency, is_boss, phase)
		left.rotation_degrees = _chaos3d_npc_action_rig_rotation(family, "left", urgency, phase)
		left.scale = _chaos3d_npc_action_rig_scale(family, "left", urgency, is_boss, phase)
		left.material_override = _chaos3d_material("npc_action_left_%s_%s" % [family, index % 5], action_color, 0.36, 0.26 + urgency * 0.28)
	if right != null:
		right.visible = true
		right.position = _chaos3d_npc_action_rig_position(family, "right", urgency, is_boss, phase)
		right.rotation_degrees = _chaos3d_npc_action_rig_rotation(family, "right", urgency, phase)
		right.scale = _chaos3d_npc_action_rig_scale(family, "right", urgency, is_boss, phase)
		right.material_override = _chaos3d_material("npc_action_right_%s_%s" % [family, index % 5], action_color.lightened(0.08), 0.36, 0.26 + urgency * 0.28)
	if cue != null:
		cue.visible = true
		cue.position = _chaos3d_npc_action_rig_position(family, "cue", urgency, is_boss, phase)
		cue.rotation_degrees = _chaos3d_npc_action_rig_rotation(family, "cue", urgency, phase)
		cue.scale = _chaos3d_npc_action_rig_scale(family, "cue", urgency, is_boss, phase)
		cue.material_override = _chaos3d_material("npc_action_cue_%s_%s" % [family, index % 5], action_color.lerp(Color("f5f7fc"), 0.18), 0.32, 0.34 + urgency * 0.34)
	if ring != null:
		ring.visible = true
		ring.position = _chaos3d_npc_action_rig_position(family, "ring", urgency, is_boss, phase)
		ring.rotation_degrees = _chaos3d_npc_action_rig_rotation(family, "ring", urgency, phase)
		ring.scale = _chaos3d_npc_action_rig_scale(family, "ring", urgency, is_boss, phase)
		ring.material_override = _chaos3d_material("npc_action_ring_%s_%s" % [family, index % 5], action_color, 0.30, 0.24 + urgency * 0.30)


func _chaos3d_npc_action_rig_color(family: String, state_color: Color, archetype_color: Color) -> Color:
	match family:
		"runner_dash":
			return Color("f5f7fc").lerp(Color("57e3ff"), 0.42)
		"hype_cheer":
			return Color("b8ff65").lerp(archetype_color, 0.20)
		"guard_block":
			return Color("ff6b57").lerp(Color("ffc857"), 0.24)
		"thrower_windup":
			return Color("ffc857").lerp(archetype_color, 0.22)
		"boss_power":
			return Color("ff5fd2").lerp(Color("ffc857"), 0.16)
		_:
			return state_color.lerp(archetype_color, 0.35)


func _chaos3d_npc_intent_color(family: String, state_color: Color, archetype_color: Color, is_boss: bool) -> Color:
	if is_boss:
		return Color("ff5fd2").lerp(Color("ffc857"), 0.20)
	match family:
		"runner_dash":
			return Color("57e3ff").lerp(Color("f5f7fc"), 0.36)
		"guard_block":
			return Color("ff6b57").lerp(Color("ffc857"), 0.18)
		"thrower_windup":
			return Color("ffc857").lerp(archetype_color, 0.20)
		"hype_cheer":
			return Color("b8ff65").lerp(Color("57e3ff"), 0.18)
		"panic_scramble":
			return Color("ff5fd2").lerp(Color("ff6b57"), 0.18)
		_:
			return state_color.lerp(archetype_color, 0.28)


func _chaos3d_npc_intent_marker_position(family: String, urgency: float, is_boss: bool, phase: float) -> Vector3:
	var boss_y := 0.14 if is_boss else 0.0
	var bob := sin(phase) * (0.035 + urgency * 0.060)
	match family:
		"guard_block":
			return Vector3(0.0, 0.82 + boss_y + bob, -0.46)
		"thrower_windup":
			return Vector3(0.24, 0.94 + boss_y + bob, -0.42)
		"runner_dash":
			return Vector3(0.0, 0.68 + boss_y + bob, -0.58)
		"hype_cheer":
			return Vector3(0.0, 1.02 + boss_y + bob, -0.22)
		"boss_power":
			return Vector3(0.0, 1.10 + boss_y + bob, -0.36)
		_:
			return Vector3(0.0, 0.86 + boss_y + bob, -0.34)


func _chaos3d_npc_intent_marker_scale(family: String, urgency: float, is_boss: bool, phase: float) -> Vector3:
	var boss_scale := 1.20 if is_boss else 1.0
	var pulse := 1.0 + sin(phase * 1.35) * 0.08 + urgency * 0.12
	match family:
		"guard_block":
			return Vector3(1.45, 0.72, 1.0) * boss_scale * pulse
		"thrower_windup":
			return Vector3(0.82, 1.42, 1.0) * boss_scale * pulse
		"runner_dash":
			return Vector3(1.70, 0.62, 0.86) * boss_scale * pulse
		"hype_cheer":
			return Vector3(1.12, 1.12, 1.0) * boss_scale * pulse
		"boss_power":
			return Vector3(1.55, 1.08, 1.10) * boss_scale * pulse
		_:
			return Vector3.ONE * boss_scale * pulse


func _chaos3d_npc_role_component_visible(archetype: String, family: String, state: String, component: String, is_boss: bool) -> bool:
	if component == "core":
		return true
	if component == "trail":
		return is_boss or family in ["runner_dash", "panic_scramble", "thrower_windup", "boss_power"] or state in ["hostile", "panic", "escape"]
	return is_boss or archetype in ["thrower", "vendor", "camera_fan", "referee", "guard", "runner", "hype"]


func _chaos3d_npc_role_component_position(archetype: String, family: String, component: String, urgency: float, is_boss: bool, phase: float) -> Vector3:
	var boss_y := 0.12 if is_boss else 0.0
	var bob := sin(phase) * (0.03 + urgency * 0.05)
	if component == "core":
		return Vector3(0.0, 0.44 + boss_y + bob, -0.36)
	if component == "trail":
		var trail_side := sin(phase * 0.72) * (0.10 if family == "panic_scramble" else 0.03)
		return Vector3(trail_side, 0.04 + boss_y, 0.48 + urgency * 0.12)
	if is_boss or archetype == "boss":
		return Vector3(0.54, 0.52 + boss_y + bob, -0.24)
	match archetype:
		"thrower":
			return Vector3(0.42, 0.44 + bob, -0.18)
		"camera_fan":
			return Vector3(0.36, 0.50 + bob, -0.34)
		"vendor":
			return Vector3(-0.38, 0.30 + bob, -0.20)
		"guard", "referee":
			return Vector3(0.0, 0.54 + bob, -0.34)
		"runner":
			return Vector3(0.34, 0.18 + bob, -0.10)
		"hype":
			return Vector3(-0.34, 0.56 + bob, -0.18)
		_:
			return Vector3(0.30, 0.26 + bob, -0.22)


func _chaos3d_npc_role_component_rotation(archetype: String, family: String, component: String, urgency: float, phase: float) -> Vector3:
	var wave := sin(phase) * (10.0 + urgency * 18.0)
	if component == "core":
		return Vector3(phase * 18.0, phase * 34.0, wave)
	if component == "trail":
		return Vector3(0.0, wave * 0.40, 0.0)
	match archetype:
		"thrower":
			return Vector3(-28.0 - urgency * 16.0, 12.0, 42.0 + wave)
		"camera_fan":
			return Vector3(-8.0, -18.0 + wave * 0.30, 12.0)
		"vendor":
			return Vector3(0.0, 0.0, -22.0 + wave * 0.35)
		"guard", "referee":
			return Vector3(0.0, wave * 0.25, 90.0)
		"runner":
			return Vector3(0.0, 0.0, 52.0 + wave)
		_:
			return Vector3(0.0, wave * 0.40, -36.0 + wave)


func _chaos3d_npc_role_component_scale(archetype: String, family: String, component: String, urgency: float, is_boss: bool, phase: float) -> Vector3:
	var boss_scale := 1.24 if is_boss else 1.0
	var pulse := 1.0 + sin(phase * 1.3) * 0.06 + urgency * 0.12
	if component == "core":
		return Vector3.ONE * (0.82 + urgency * 0.42) * pulse * boss_scale
	if component == "trail":
		var trail_length := 1.0 + urgency * (1.20 if family in ["runner_dash", "panic_scramble"] else 0.72)
		return Vector3(0.82 + urgency * 0.18, 0.84, trail_length) * pulse * boss_scale
	match archetype:
		"thrower":
			return Vector3(0.82, 0.82, 1.48 + urgency * 0.44) * pulse * boss_scale
		"camera_fan":
			return Vector3(1.24, 0.92, 0.88) * pulse * boss_scale
		"vendor":
			return Vector3(1.42, 0.84, 1.10) * pulse * boss_scale
		"guard", "referee":
			return Vector3(1.60, 0.76, 0.88) * pulse * boss_scale
		"runner":
			return Vector3(0.76, 0.88, 1.36 + urgency * 0.36) * pulse * boss_scale
		_:
			return Vector3(1.0, 0.92, 1.16) * pulse * boss_scale


func _chaos3d_npc_role_component_color(archetype: String, family: String, component: String, state_color: Color, archetype_color: Color, is_boss: bool) -> Color:
	if is_boss:
		return Color("ff5fd2").lerp(Color("ffc857"), 0.24 if component == "core" else 0.12)
	if component == "trail":
		if family == "runner_dash":
			return Color("57e3ff").lerp(Color("f5f7fc"), 0.30)
		if family == "panic_scramble":
			return Color("ff6b57").lerp(Color("ffc857"), 0.24)
		return state_color.lerp(archetype_color, 0.34)
	if component == "core":
		return archetype_color.lightened(0.22).lerp(state_color, 0.28)
	match archetype:
		"guard", "referee":
			return Color("ff6b57").lerp(Color("ffc857"), 0.20)
		"thrower":
			return Color("ffc857").lerp(archetype_color, 0.18)
		"vendor":
			return Color("b8ff65").lerp(Color("ffc857"), 0.14)
		"camera_fan":
			return Color("57e3ff").lerp(Color("f5f7fc"), 0.20)
		_:
			return archetype_color.lightened(0.12)


func _chaos3d_npc_action_rig_position(family: String, component: String, urgency: float, is_boss: bool, phase: float) -> Vector3:
	var boss_y := 0.12 if is_boss else 0.0
	var swing := sin(phase) * (0.08 + urgency * 0.08)
	match family:
		"guard_block":
			match component:
				"left":
					return Vector3(-0.34, 0.22 + boss_y, -0.34)
				"right":
					return Vector3(0.34, 0.22 + boss_y, -0.34)
				"cue":
					return Vector3(0.0, 0.28 + boss_y, -0.48)
				_:
					return Vector3(0.0, -0.34, 0.0)
		"thrower_windup":
			match component:
				"left":
					return Vector3(-0.22, 0.34 + boss_y, -0.22)
				"right":
					return Vector3(0.42, 0.48 + boss_y + swing, -0.18)
				"cue":
					return Vector3(0.30, 0.56 + boss_y + swing, -0.28)
				_:
					return Vector3(0.0, -0.38, 0.0)
		"runner_dash":
			match component:
				"left":
					return Vector3(-0.42, 0.14 + boss_y + swing, 0.08)
				"right":
					return Vector3(0.42, 0.14 + boss_y - swing, -0.20)
				"cue":
					return Vector3(0.0, 0.12 + boss_y, -0.54)
				_:
					return Vector3(0.0, -0.42, 0.0)
		"hype_cheer":
			match component:
				"left":
					return Vector3(-0.36, 0.62 + boss_y + swing, -0.08)
				"right":
					return Vector3(0.36, 0.62 + boss_y - swing, -0.08)
				"cue":
					return Vector3(0.0, 0.76 + boss_y, -0.18)
				_:
					return Vector3(0.0, -0.36, 0.0)
		"boss_power":
			match component:
				"left":
					return Vector3(-0.50, 0.34 + boss_y, -0.18)
				"right":
					return Vector3(0.50, 0.34 + boss_y, -0.18)
				"cue":
					return Vector3(0.0, 0.68 + boss_y + swing, -0.40)
				_:
					return Vector3(0.0, -0.48, 0.0)
		_:
			match component:
				"left":
					return Vector3(-0.36, 0.20 + boss_y + swing, -0.05)
				"right":
					return Vector3(0.36, 0.20 + boss_y - swing, -0.05)
				"cue":
					return Vector3(0.0, 0.20 + boss_y, -0.46)
				_:
					return Vector3(0.0, -0.38, 0.0)


func _chaos3d_npc_action_rig_rotation(family: String, component: String, urgency: float, phase: float) -> Vector3:
	var wave := sin(phase) * (16.0 + urgency * 18.0)
	match family:
		"guard_block":
			return Vector3(0.0, 0.0, 76.0 if component == "left" else (-76.0 if component == "right" else wave))
		"thrower_windup":
			return Vector3(-24.0 - urgency * 18.0, 20.0 if component == "right" else -8.0, wave)
		"runner_dash":
			return Vector3(0.0, 0.0, (42.0 + wave) if component == "left" else (-42.0 - wave))
		"hype_cheer":
			return Vector3(0.0, 0.0, (-34.0 + wave) if component == "left" else (34.0 - wave))
		"boss_power":
			return Vector3(0.0, wave * 0.35, (58.0 if component == "left" else -58.0) + wave * 0.22)
		_:
			return Vector3(0.0, wave * 0.18, (26.0 + wave) if component == "left" else (-26.0 - wave))


func _chaos3d_npc_action_rig_scale(family: String, component: String, urgency: float, is_boss: bool, phase: float) -> Vector3:
	var boss_scale := 1.22 if is_boss else 1.0
	var pulse := 1.0 + sin(phase * 1.4) * 0.05 + urgency * 0.10
	match component:
		"ring":
			var ring_scale := (1.0 + urgency * 0.42) * boss_scale
			if family == "runner_dash":
				return Vector3(1.35 + urgency * 0.50, 1.0, 0.82) * boss_scale
			if family == "boss_power":
				return Vector3.ONE * (1.58 + urgency * 0.52)
			return Vector3.ONE * ring_scale
		"cue":
			if family == "thrower_windup":
				return Vector3(0.78, 1.35 + urgency * 0.45, 0.78) * boss_scale
			if family == "guard_block":
				return Vector3(1.45 + urgency * 0.30, 1.0, 1.0) * boss_scale
			if family == "runner_dash":
				return Vector3(1.82 + urgency * 0.72, 0.82, 0.82) * boss_scale
			return Vector3.ONE * (0.92 + urgency * 0.24) * boss_scale
		_:
			if family == "hype_cheer":
				return Vector3(0.85, 1.38 + urgency * 0.22, 0.85) * pulse * boss_scale
			if family == "guard_block":
				return Vector3(0.94, 1.08, 1.34 + urgency * 0.30) * boss_scale
			return Vector3(0.88, 1.0 + urgency * 0.30, 0.88) * pulse * boss_scale


func _chaos3d_npc_state_color(state: String, archetype: String, is_boss: bool) -> Color:
	if is_boss:
		return Color("ff5fd2")
	match state:
		"hostile":
			return Color("ff6b57")
		"panic", "escape":
			return Color("ffc857")
		"cheer":
			return Color("b8ff65")
		_:
			return _chaos3d_npc_archetype_color(archetype, false)


func _chaos3d_npc_archetype_color(archetype: String, is_boss: bool) -> Color:
	if is_boss or archetype == "boss":
		return Color("ff5fd2")
	match archetype:
		"guard", "referee":
			return Color("ff6b57")
		"thrower":
			return Color("ffc857")
		"vendor":
			return Color("b8ff65")
		"camera_fan":
			return Color("57e3ff")
		"hype":
			return Color("ff5fd2")
		"runner":
			return Color("f5f7fc")
		_:
			return Color("d0d7e6")


func _chaos3d_npc_accessory_position(archetype: String, is_boss: bool) -> Vector3:
	if is_boss or archetype == "boss":
		return Vector3(0.0, 0.82, -0.02)
	match archetype:
		"thrower":
			return Vector3(0.24, 0.42, -0.18)
		"vendor":
			return Vector3(-0.22, 0.26, -0.20)
		"camera_fan":
			return Vector3(0.22, 0.50, -0.28)
		"referee":
			return Vector3(0.0, 0.64, -0.02)
		"guard":
			return Vector3(0.0, 0.66, -0.02)
		_:
			return Vector3(0.0, 0.64, -0.02)


func _chaos3d_npc_accessory_scale(archetype: String, is_boss: bool, breath: float) -> Vector3:
	if is_boss or archetype == "boss":
		return Vector3(1.10, 0.70, 1.0) * breath
	match archetype:
		"thrower", "camera_fan":
			return Vector3(0.72, 1.20, 0.72) * breath
		"vendor":
			return Vector3(1.25, 0.80, 0.86) * breath
		"referee", "guard":
			return Vector3(1.10, 0.70, 0.90) * breath
		_:
			return Vector3(0.92, 0.66, 0.82) * breath


func _sync_chaos3d_combat_telegraphs(accent: Color, trim: Color) -> void:
	var cursor := 0
	for npc_index in range(npcs.size()):
		if cursor >= chaos3d_combat_telegraph_nodes.size():
			break
		var npc: Dictionary = npcs[npc_index]
		if not bool(npc.get("active", false)):
			continue
		if not _chaos3d_combat_telegraph_should_show(npc):
			continue
		var profile := _chaos3d_combat_telegraph_profile(npc, npc_index)
		var node_count: int = clampi(int(profile.get("node_count", 0)), 0, chaos3d_combat_telegraph_nodes.size() - cursor)
		for local_index in range(node_count):
			var node := chaos3d_combat_telegraph_nodes[cursor]
			var component := str(node.get_meta("telegraph_component", "ring"))
			var seed: int = int(node.get_meta("telegraph_seed", cursor))
			node.visible = true
			node.position = _chaos3d_combat_telegraph_position(profile, component, local_index)
			node.rotation_degrees = _chaos3d_combat_telegraph_rotation(profile, component, seed)
			node.scale = _chaos3d_combat_telegraph_scale(profile, component, local_index)
			var color := _chaos3d_combat_telegraph_color(profile, component, accent, trim)
			var urgency: float = float(profile.get("urgency", 0.5))
			node.material_override = _chaos3d_material(
				"combat_telegraph_%s_%s_%s" % [str(profile.get("family", "punch_arc")), component, cursor % 7],
				color,
				0.30,
				0.28 + urgency * 0.42
			)
			cursor += 1
			if cursor >= chaos3d_combat_telegraph_nodes.size():
				break
	for hide_index in range(cursor, chaos3d_combat_telegraph_nodes.size()):
		chaos3d_combat_telegraph_nodes[hide_index].visible = false


func _chaos3d_combat_telegraph_should_show(npc: Dictionary) -> bool:
	var archetype := str(npc.get("archetype", "panicker"))
	var state := str(npc.get("state", "idle"))
	if bool(npc.get("boss", false)):
		return true
	if float(npc.get("attack_cd", 0.0)) > 0.0:
		return true
	if state == "hostile":
		return true
	if archetype in ["thrower", "guard", "referee"] and state != "escape":
		return true
	if state in ["panic", "escape"] and archetype in ["panicker", "runner"]:
		return true
	return false


func _chaos3d_combat_telegraph_profile(npc: Dictionary, npc_index: int) -> Dictionary:
	var archetype := str(npc.get("archetype", "panicker"))
	var state := str(npc.get("state", "idle"))
	var is_boss := bool(npc.get("boss", false))
	var origin: Vector2 = npc.get("pos", player_pos)
	var to_player := player_pos - origin
	var direction := to_player.normalized() if to_player.length() > 0.01 else Vector2.RIGHT
	var family := _chaos3d_combat_telegraph_family(archetype, state, is_boss)
	var attack_cd_value := float(npc.get("attack_cd", 0.0))
	var distance_to_player := origin.distance_to(player_pos)
	var urgency := clampf(1.0 - distance_to_player / 260.0 + (0.28 if attack_cd_value > 0.0 else 0.0) + (0.20 if is_boss else 0.0), 0.18, 1.0)
	var node_count := 4
	var range_value := 72.0
	var width := 32.0
	match family:
		"boss_slam":
			node_count = 8
			range_value = 118.0
			width = 92.0
		"throw_lane":
			node_count = 6
			range_value = clampf(distance_to_player, 92.0, 230.0)
			width = 44.0
		"guard_lunge":
			node_count = 5
			range_value = 82.0
			width = 54.0
		"referee_zone":
			node_count = 6
			range_value = 98.0
			width = 72.0
		"panic_wake":
			node_count = 4
			range_value = 66.0
			width = 48.0
		_:
			node_count = 4
			range_value = 70.0
			width = 42.0
	return {
		"family": family,
		"archetype": archetype,
		"state": state,
		"is_boss": is_boss,
		"origin": origin,
		"direction": direction,
		"range": range_value,
		"width": width,
		"node_count": node_count,
		"urgency": urgency,
		"npc_index": npc_index,
	}


func _chaos3d_combat_telegraph_family(archetype: String, state: String, is_boss: bool) -> String:
	if is_boss or archetype == "boss":
		return "boss_slam"
	if archetype == "thrower":
		return "throw_lane"
	if archetype == "guard":
		return "guard_lunge"
	if archetype == "referee":
		return "referee_zone"
	if state in ["panic", "escape"]:
		return "panic_wake"
	return "punch_arc"


func _chaos3d_combat_telegraph_position(profile: Dictionary, component: String, local_index: int) -> Vector3:
	var origin: Vector2 = profile.get("origin", player_pos)
	var direction: Vector2 = profile.get("direction", Vector2.RIGHT)
	var side := Vector2(-direction.y, direction.x)
	var range_value: float = float(profile.get("range", 72.0))
	var family := str(profile.get("family", "punch_arc"))
	match component:
		"ring":
			return _arena_to_3d(origin, 0.065)
		"arc":
			return _arena_to_3d(origin + direction * (range_value * 0.42) + side * sin(mission_time * 2.0 + float(local_index)) * 10.0, 0.12)
		"beam":
			return _arena_to_3d(origin + direction * (range_value * 0.54), 0.16)
		"target":
			return _arena_to_3d(origin + direction * range_value, 0.09)
		"warning":
			return _arena_to_3d(origin + side * (float(local_index % 3) - 1.0) * 12.0, 1.18 + sin(mission_time * 4.0 + float(local_index)) * 0.08)
		"boss_marker":
			var boss_offset := side * sin(mission_time * 2.2 + float(local_index)) * (18.0 if family == "boss_slam" else 8.0)
			return _arena_to_3d(origin + boss_offset, 1.48 if family == "boss_slam" else 0.92)
		_:
			return _arena_to_3d(origin, 0.1)


func _chaos3d_combat_telegraph_rotation(profile: Dictionary, component: String, seed: int) -> Vector3:
	var direction: Vector2 = profile.get("direction", Vector2.RIGHT)
	var yaw := rad_to_deg(atan2(direction.x, direction.y))
	match component:
		"ring", "target":
			return Vector3(0.0, mission_time * 18.0 + float(seed * 9), 0.0)
		"warning", "boss_marker":
			return Vector3(mission_time * 24.0 + float(seed), yaw, sin(mission_time * 2.5 + float(seed)) * 12.0)
		_:
			return Vector3(0.0, yaw, 0.0)


func _chaos3d_combat_telegraph_scale(profile: Dictionary, component: String, local_index: int) -> Vector3:
	var range_value: float = float(profile.get("range", 72.0))
	var width: float = float(profile.get("width", 42.0))
	var urgency: float = float(profile.get("urgency", 0.5))
	var family := str(profile.get("family", "punch_arc"))
	var pulse := 1.0 + sin(mission_time * (4.2 + urgency * 1.6) + float(local_index)) * 0.08
	match component:
		"ring":
			var radius := (width / 68.0) * (1.0 + urgency * 0.32)
			return Vector3(radius, 1.0, radius) * pulse
		"arc":
			return Vector3(width / 74.0, 0.045, range_value / 92.0) * (0.88 + urgency * 0.20)
		"beam":
			return Vector3(width / 96.0, 0.055, range_value / 58.0) * (0.90 + urgency * 0.16)
		"target":
			var target_radius := 0.36 + urgency * 0.28
			return Vector3(target_radius, 1.0, target_radius) * pulse
		"warning":
			return Vector3.ONE * (0.42 + urgency * 0.22 + float(local_index % 2) * 0.08)
		"boss_marker":
			return Vector3.ONE * ((0.72 if family == "boss_slam" else 0.44) + urgency * 0.18)
		_:
			return Vector3.ONE


func _chaos3d_combat_telegraph_color(profile: Dictionary, component: String, accent: Color, trim: Color) -> Color:
	var urgency: float = float(profile.get("urgency", 0.5))
	match str(profile.get("family", "punch_arc")):
		"boss_slam":
			return Color("ff5fd2").lerp(Color("ffc857"), urgency * 0.24)
		"throw_lane":
			return Color("ffc857").lerp(Color("ff6b57"), urgency * 0.30)
		"guard_lunge":
			return Color("ff6b57").lerp(trim, 0.18)
		"referee_zone":
			return Color("57e3ff").lerp(Color("f5f7fc"), 0.18 + urgency * 0.10)
		"panic_wake":
			return Color("b8ff65").lerp(accent, 0.22)
		_:
			return accent.lerp(trim, 0.24)


func _sync_chaos3d_attack_phase_trails(accent: Color, trim: Color) -> void:
	var cursor := 0
	for npc_index in range(npcs.size()):
		if cursor >= chaos3d_attack_phase_trail_nodes.size():
			break
		var npc: Dictionary = npcs[npc_index]
		if not bool(npc.get("active", false)):
			continue
		if not _chaos3d_attack_phase_should_show(npc):
			continue
		var profile := _chaos3d_attack_phase_profile(npc, npc_index)
		var node_count: int = clampi(int(profile.get("node_count", 0)), 0, chaos3d_attack_phase_trail_nodes.size() - cursor)
		for local_index in range(node_count):
			var node := chaos3d_attack_phase_trail_nodes[cursor]
			var component := str(node.get_meta("attack_phase_component", "trail"))
			var seed: int = int(node.get_meta("attack_phase_seed", cursor))
			node.visible = true
			node.position = _chaos3d_attack_phase_position(profile, component, local_index)
			node.rotation_degrees = _chaos3d_attack_phase_rotation(profile, component, seed, local_index)
			node.scale = _chaos3d_attack_phase_scale(profile, component, local_index)
			var color := _chaos3d_attack_phase_color(profile, component, accent, trim)
			var urgency: float = float(profile.get("urgency", 0.45))
			node.material_override = _chaos3d_material(
				"attack_phase_%s_%s_%s" % [str(profile.get("family", "hype_combo_pulse")), component, cursor % 9],
				color,
				0.32,
				0.32 + urgency * 0.48
			)
			cursor += 1
			if cursor >= chaos3d_attack_phase_trail_nodes.size():
				break
	for hide_index in range(cursor, chaos3d_attack_phase_trail_nodes.size()):
		chaos3d_attack_phase_trail_nodes[hide_index].visible = false


func _chaos3d_attack_phase_should_show(npc: Dictionary) -> bool:
	var archetype := str(npc.get("archetype", "panicker"))
	var state := str(npc.get("state", "idle"))
	if bool(npc.get("boss", false)):
		return true
	if float(npc.get("attack_cd", 0.0)) > 0.0:
		return true
	if archetype in ["thrower", "guard", "referee"]:
		return true
	if state in ["panic", "escape", "hostile", "cheer"]:
		return true
	if archetype in ["hype", "camera_fan", "vendor"]:
		return true
	return false


func _chaos3d_attack_phase_profile(npc: Dictionary, npc_index: int) -> Dictionary:
	var archetype := str(npc.get("archetype", "panicker"))
	var state := str(npc.get("state", "idle"))
	var is_boss := bool(npc.get("boss", false))
	var origin: Vector2 = npc.get("pos", player_pos)
	var to_player := player_pos - origin
	var direction := to_player.normalized() if to_player.length() > 0.01 else Vector2.RIGHT
	var distance_to_player := origin.distance_to(player_pos)
	var attack_cd_value := float(npc.get("attack_cd", 0.0))
	var family := _chaos3d_attack_phase_family(archetype, state, is_boss)
	var urgency := clampf(0.26 + (1.0 - distance_to_player / 300.0) + (0.24 if attack_cd_value > 0.0 else 0.0) + (0.26 if is_boss else 0.0), 0.22, 1.0)
	var node_count := 5
	var range_value := 78.0
	var width := 44.0
	match family:
		"boss_ground_slam":
			node_count = 9
			range_value = 132.0
			width = 112.0
		"thrower_wind_trail":
			node_count = 7
			range_value = clampf(distance_to_player, 108.0, 260.0)
			width = 42.0
		"guard_dash_afterimage":
			node_count = 7
			range_value = 96.0
			width = 58.0
		"referee_warning_burst":
			node_count = 6
			range_value = 104.0
			width = 76.0
		"panic_speed_wake":
			node_count = 5
			range_value = 72.0
			width = 52.0
		_:
			node_count = 5
			range_value = 70.0
			width = 58.0
	return {
		"family": family,
		"archetype": archetype,
		"state": state,
		"is_boss": is_boss,
		"origin": origin,
		"direction": direction,
		"distance": distance_to_player,
		"range": range_value,
		"width": width,
		"node_count": node_count,
		"urgency": urgency,
		"attack_cd": attack_cd_value,
		"npc_index": npc_index,
	}


func _chaos3d_attack_phase_family(archetype: String, state: String, is_boss: bool) -> String:
	if is_boss or archetype == "boss":
		return "boss_ground_slam"
	if archetype == "thrower":
		return "thrower_wind_trail"
	if archetype == "guard":
		return "guard_dash_afterimage"
	if archetype == "referee":
		return "referee_warning_burst"
	if state in ["panic", "escape"]:
		return "panic_speed_wake"
	return "hype_combo_pulse"


func _chaos3d_attack_phase_position(profile: Dictionary, component: String, local_index: int) -> Vector3:
	var origin: Vector2 = profile.get("origin", player_pos)
	var direction: Vector2 = profile.get("direction", Vector2.RIGHT)
	var side := Vector2(-direction.y, direction.x)
	var range_value: float = float(profile.get("range", 78.0))
	var width: float = float(profile.get("width", 44.0))
	var family := str(profile.get("family", "hype_combo_pulse"))
	var travel_ratio := float(local_index + 1) / maxf(float(int(profile.get("node_count", 5))), 1.0)
	var phase_wave := sin(mission_time * 5.0 + float(local_index) * 0.82)
	match component:
		"trail":
			return _arena_to_3d(origin - direction * (18.0 + travel_ratio * range_value * 0.34) + side * phase_wave * 8.0, 0.42 + travel_ratio * 0.16)
		"afterimage":
			var afterimage_bias := -0.44 if family == "guard_dash_afterimage" else -0.25
			return _arena_to_3d(origin + direction * range_value * afterimage_bias + side * (float(local_index % 3) - 1.0) * width * 0.20, 0.56)
		"spark":
			return _arena_to_3d(origin + direction * range_value * travel_ratio + side * phase_wave * width * 0.16, 0.64 + absf(phase_wave) * 0.22)
		"impact":
			return _arena_to_3d(origin + direction * range_value * (0.70 if family != "boss_ground_slam" else 0.38), 0.08)
		"shock":
			return _arena_to_3d(origin + direction * range_value * 0.48 + side * phase_wave * width * 0.10, 0.055)
		"cue":
			var cue_lift := 1.72 if family == "boss_ground_slam" else 1.10
			return _arena_to_3d(origin + direction * range_value * 0.18, cue_lift + sin(mission_time * 4.2 + float(local_index)) * 0.10)
		_:
			return _arena_to_3d(origin, 0.4)


func _chaos3d_attack_phase_rotation(profile: Dictionary, component: String, seed: int, local_index: int) -> Vector3:
	var direction: Vector2 = profile.get("direction", Vector2.RIGHT)
	var yaw := rad_to_deg(atan2(direction.x, direction.y))
	match component:
		"impact", "shock":
			return Vector3(0.0, mission_time * 20.0 + float(seed * 7), 0.0)
		"spark", "cue":
			return Vector3(mission_time * 36.0 + float(seed), yaw, sin(mission_time * 3.0 + float(local_index)) * 16.0)
		_:
			return Vector3(0.0, yaw + sin(mission_time * 2.0 + float(seed)) * 8.0, 0.0)


func _chaos3d_attack_phase_scale(profile: Dictionary, component: String, local_index: int) -> Vector3:
	var range_value: float = float(profile.get("range", 78.0))
	var width: float = float(profile.get("width", 44.0))
	var urgency: float = float(profile.get("urgency", 0.45))
	var family := str(profile.get("family", "hype_combo_pulse"))
	var pulse := 1.0 + sin(mission_time * (5.0 + urgency * 2.0) + float(local_index)) * 0.10
	match component:
		"trail":
			return Vector3(width / 86.0, 0.08, range_value / 122.0) * (0.70 + urgency * 0.28) * pulse
		"afterimage":
			var after_size := 0.48 + urgency * 0.22
			return Vector3(after_size, 0.72 + urgency * 0.24, after_size * 0.46) * pulse
		"spark":
			return Vector3.ONE * (0.32 + urgency * 0.28 + float(local_index % 2) * 0.06)
		"impact":
			var impact_radius := (width / 62.0) * (0.70 + urgency * 0.35)
			if family == "boss_ground_slam":
				impact_radius *= 1.35
			return Vector3(impact_radius, 1.0, impact_radius) * pulse
		"shock":
			return Vector3(width / 54.0, 1.0, width / 54.0) * (0.38 + urgency * 0.36) * pulse
		"cue":
			return Vector3.ONE * ((0.54 if family == "boss_ground_slam" else 0.38) + urgency * 0.24)
		_:
			return Vector3.ONE


func _chaos3d_attack_phase_color(profile: Dictionary, component: String, accent: Color, trim: Color) -> Color:
	var urgency: float = float(profile.get("urgency", 0.45))
	match str(profile.get("family", "hype_combo_pulse")):
		"boss_ground_slam":
			return Color("ff5fd2").lerp(Color("ff6b57"), urgency * 0.30)
		"thrower_wind_trail":
			return Color("ffc857").lerp(Color("ff6b57"), 0.22 + urgency * 0.16)
		"guard_dash_afterimage":
			return Color("ff6b57").lerp(trim, 0.24)
		"referee_warning_burst":
			return Color("57e3ff").lerp(Color("f5f7fc"), 0.16 + urgency * 0.14)
		"panic_speed_wake":
			return Color("b8ff65").lerp(accent, 0.24)
		_:
			return trim.lerp(accent, 0.20 + urgency * 0.10)


func _draw_chaos_3d_layer(target_rect: Rect2, accent: Color, trim: Color) -> void:
	if not chaos3d_ready or chaos3d_viewport == null:
		return
	var texture := chaos3d_viewport.get_texture()
	if texture == null:
		return
	draw_texture_rect(texture, target_rect, false)
	draw_rect(target_rect, Color("10141f", 0.12))
	PremiumCanvas.draw_corner_brackets(self, target_rect, Color(trim.r, trim.g, trim.b, 0.52), 72.0, 5.0)
	PremiumCanvas.draw_marquee_lights(self, target_rect, Color(accent.r, accent.g, accent.b, 0.24), mission_time, 34, 3.8)


func _sync_chaos3d_arena_dressing(accent: Color, trim: Color, palette: Dictionary) -> void:
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	var floor_base: Color = palette.get("floor", Color("18202d"))
	var pulse := 0.5 + 0.5 * sin(mission_time * 1.8 + float(combo_count) * 0.16)
	var intensity_boost := clampf(float(combo_count) / 12.0 + float(destroyed_props + defeated_npcs) / 18.0, 0.0, 1.0)
	for index in range(chaos3d_dressing_nodes.size()):
		var node := chaos3d_dressing_nodes[index]
		var family := str(node.get_meta("dressing_family", "floor_tile"))
		var seed: int = int(node.get_meta("dressing_seed", index))
		node.visible = true
		var color := _chaos3d_dressing_color(family, seed, accent, trim, horizon, floor_base)
		var emission := _chaos3d_dressing_emission(family, seed, pulse, intensity_boost)
		node.material_override = _chaos3d_material("dressing_live_%s_%s" % [family, seed % 7], color, 0.58, emission)
		match family:
			"crowd_card":
				node.scale = Vector3(1.0, 1.0 + sin(mission_time * 3.0 + float(seed)) * 0.05 + intensity_boost * 0.08, 1.0)
			"drop_light":
				node.rotation_degrees.y = mission_time * 18.0 + float(seed) * 23.0
				node.scale = Vector3.ONE * (1.0 + pulse * 0.08 + intensity_boost * 0.06)
			"truss":
				node.rotation_degrees.z = sin(mission_time * 0.8 + float(seed)) * 1.4
			"gate_sign", "poster_stack":
				node.scale = Vector3(1.0 + intensity_boost * 0.05, 1.0 + pulse * 0.035, 1.0)
			_:
				node.scale = Vector3.ONE
	for light_index in range(chaos3d_accent_lights.size()):
		var light := chaos3d_accent_lights[light_index]
		light.light_color = accent if light_index % 2 == 0 else trim
		light.light_energy = 1.08 + pulse * 0.46 + intensity_boost * 0.72
		light.omni_range = 4.8 + intensity_boost * 1.6


func _chaos3d_district_skyline_profile(stage: Dictionary) -> Dictionary:
	var mission_type: String = _mission_type_from(stage)
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var map_id: int = int(stage.get("map_id", 1))
	var family := _chaos3d_district_skyline_family_for_stage(stage)
	var live_pressure := clampi(_active_prop_count() + _active_npc_count() + _active_hazard_count() + destroyed_props + defeated_npcs, 0, 22)
	var mission_bonus := 2
	match mission_type:
		"boss":
			mission_bonus = 8
		"escape":
			mission_bonus = 6
		"survive", "combo":
			mission_bonus = 5
		"brawl":
			mission_bonus = 4
	var hazard_bonus := 5 if hazard_type != "none" else 0
	var node_count: int = clampi(
		MIN_CHAOS3D_DISTRICT_SKYLINE_NODES + intensity * 5 + mission_bonus + hazard_bonus + int(live_pressure / 4),
		MIN_CHAOS3D_DISTRICT_SKYLINE_NODES,
		MAX_CHAOS3D_DISTRICT_SKYLINE_NODES
	)
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var visual_hash: int = abs(str(stage.get("visual_hook", "")).hash())
	return {
		"family": family,
		"mission_type": mission_type,
		"hazard_type": hazard_type,
		"intensity": intensity,
		"map_id": map_id,
		"node_count": node_count,
		"seed": hook_hash + visual_hash + map_id * 89 + int(stage.get("stage_id", 1)) * 23,
		"side_bias": -1 if hook_hash % 2 == 0 else 1,
	}


func _chaos3d_district_skyline_family_for_stage(stage: Dictionary) -> String:
	var map_id := int(stage.get("map_id", 1))
	var family_index := ((map_id - 1) % CHAOS3D_DISTRICT_SKYLINE_FAMILIES.size() + CHAOS3D_DISTRICT_SKYLINE_FAMILIES.size()) % CHAOS3D_DISTRICT_SKYLINE_FAMILIES.size()
	return str(CHAOS3D_DISTRICT_SKYLINE_FAMILIES[family_index])


func _sync_chaos3d_district_skyline(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var profile := _chaos3d_district_skyline_profile(stage)
	var family := str(profile.get("family", "neon_shopfront"))
	var node_count: int = clampi(int(profile.get("node_count", MIN_CHAOS3D_DISTRICT_SKYLINE_NODES)), 0, chaos3d_district_skyline_nodes.size())
	var intensity: int = int(profile.get("intensity", 3))
	var live_boost := clampf((float(destroyed_props + defeated_npcs) + float(combo_count) * 0.40 + float(_active_hazard_count()) * 0.85) / 20.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(mission_time * (1.18 + float(intensity) * 0.04) + float(int(profile.get("seed", 0)) % 17) * 0.12)
	for index in range(chaos3d_district_skyline_nodes.size()):
		var node := chaos3d_district_skyline_nodes[index]
		if index >= node_count:
			node.visible = false
			continue
		var component := str(node.get_meta("skyline_component", "tower"))
		var seed: int = int(node.get_meta("skyline_seed", index))
		node.visible = true
		node.position = _chaos3d_district_skyline_position(profile, component, index)
		node.scale = _chaos3d_district_skyline_scale(family, component, index, intensity, pulse, live_boost)
		node.rotation_degrees = _chaos3d_district_skyline_rotation(profile, component, seed, pulse, live_boost)
		var color := _chaos3d_district_skyline_color(profile, component, index, accent, trim, palette)
		node.material_override = _chaos3d_material(
			"district_skyline_%s_%s_%s" % [family, component, index % 10],
			color,
			0.56,
			_chaos3d_district_skyline_emission(family, component, pulse, live_boost)
		)


func _chaos3d_district_skyline_position(profile: Dictionary, component: String, index: int) -> Vector3:
	var family := str(profile.get("family", "neon_shopfront"))
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_CHAOS3D_DISTRICT_SKYLINE_NODES)))
	var seed: int = int(profile.get("seed", 0))
	var side_bias := float(int(profile.get("side_bias", 1)))
	var slot := index % 6
	var cluster: int = int(index / 6)
	var cluster_count: int = maxi(1, int((node_count + 5) / 6))
	var lane_ratio := float(cluster) / maxf(float(maxi(cluster_count - 1, 1)), 1.0)
	var wobble := sin(float(seed + index * 29)) * 0.18
	var back_x := -7.35 + lane_ratio * 14.70 + wobble
	match family:
		"rooftop_billboard":
			var roof_y := 2.12 + float(slot % 3) * 0.25 + float(cluster % 2) * 0.10
			return _chaos3d_skyline_component_position(Vector3(back_x, roof_y, -4.22), component, slot, side_bias)
		"scaffold_tower":
			var side_x := (7.48 if cluster % 2 == 0 else -7.48) + wobble * 0.25
			var side_z := -3.20 + lane_ratio * 6.30
			return _chaos3d_skyline_component_position(Vector3(side_x, 1.20 + float(slot % 3) * 0.42, side_z), component, slot, -signf(side_x))
		"overpass_lane":
			var pass_x := -7.15 + lane_ratio * 14.30
			var pass_z := 3.26 - float(slot % 2) * 0.18
			return _chaos3d_skyline_component_position(Vector3(pass_x, 2.18 + float(slot % 3) * 0.18, pass_z), component, slot, side_bias)
		"fire_escape_stack":
			var escape_x := (-6.95 if slot % 2 == 0 else 6.95) + wobble * 0.35
			var escape_z := -3.92 + lane_ratio * 1.12
			return _chaos3d_skyline_component_position(Vector3(escape_x, 1.36 + float(cluster % 4) * 0.34, escape_z), component, slot, -signf(escape_x))
		"crowd_balcony":
			var balcony_x := (7.54 if cluster % 2 == 0 else -7.54)
			var balcony_z := -2.96 + lane_ratio * 5.92 + float(slot % 2) * 0.10
			return _chaos3d_skyline_component_position(Vector3(balcony_x, 1.18 + float(slot % 3) * 0.24, balcony_z), component, slot, -signf(balcony_x))
		_:
			var shop_y := 0.76 + float(slot % 3) * 0.30
			return _chaos3d_skyline_component_position(Vector3(back_x, shop_y, -4.18), component, slot, side_bias)


func _chaos3d_skyline_component_position(base: Vector3, component: String, slot: int, facing_bias: float) -> Vector3:
	match component:
		"window":
			return base + Vector3((float(slot % 3) - 1.0) * 0.20, 0.16, -0.05)
		"sign":
			return base + Vector3(0.10 * facing_bias, 0.42, -0.08)
		"balcony":
			return base + Vector3(0.0, -0.10, 0.20 * facing_bias)
		"cable":
			return base + Vector3(0.0, 0.64 + float(slot % 2) * 0.18, 0.02)
		"spotlight":
			return base + Vector3(sin(mission_time * 2.4 + float(slot)) * 0.14, 0.82, cos(mission_time * 1.7 + float(slot)) * 0.08)
		_:
			return base


func _chaos3d_district_skyline_scale(family: String, component: String, index: int, intensity: int, pulse: float, live_boost: float) -> Vector3:
	var family_boost := 1.0 + float(intensity) * 0.035 + live_boost * 0.12
	var beat := 1.0 + pulse * 0.06 + live_boost * 0.08
	match component:
		"tower":
			if family == "scaffold_tower":
				return Vector3(0.24, 1.42 + float(index % 4) * 0.22, 0.22) * family_boost
			if family == "overpass_lane":
				return Vector3(1.28, 0.16, 0.22) * family_boost
			return Vector3(0.78, 1.02 + float(index % 3) * 0.20, 0.16) * family_boost
		"window":
			return Vector3(0.28 + float(index % 2) * 0.10, 0.20, 0.055) * beat
		"sign":
			var sign_width := 0.96 if family in ["rooftop_billboard", "neon_shopfront"] else 0.58
			return Vector3(sign_width, 0.24 + pulse * 0.04, 0.070) * family_boost
		"balcony":
			if family == "crowd_balcony":
				return Vector3(0.20, 0.14, 0.82) * beat
			return Vector3(0.66, 0.12, 0.18) * beat
		"cable":
			return Vector3(0.62, 1.18 + float(index % 3) * 0.18, 0.62) * (1.0 + live_boost * 0.06)
		"spotlight":
			return Vector3.ONE * (0.34 + pulse * 0.10 + live_boost * 0.18)
		_:
			return Vector3.ONE


func _chaos3d_district_skyline_rotation(profile: Dictionary, component: String, seed: int, pulse: float, live_boost: float) -> Vector3:
	var family := str(profile.get("family", "neon_shopfront"))
	var side_bias := float(int(profile.get("side_bias", 1)))
	var yaw := 0.0
	if family in ["scaffold_tower", "fire_escape_stack", "crowd_balcony"]:
		yaw = 90.0 * side_bias
	elif family == "overpass_lane":
		yaw = 0.0
	match component:
		"cable":
			return Vector3(0.0, yaw + sin(mission_time * 0.8 + float(seed)) * 2.0, 90.0)
		"spotlight":
			return Vector3(mission_time * (22.0 + live_boost * 30.0) + float(seed), yaw, sin(mission_time * 2.2 + float(seed)) * 12.0)
		"sign", "balcony":
			return Vector3(sin(mission_time * 1.0 + float(seed)) * (1.5 + pulse), yaw, sin(mission_time * 1.7 + float(seed)) * (2.0 + live_boost * 4.0))
		_:
			return Vector3(0.0, yaw, 0.0)


func _chaos3d_district_skyline_color(profile: Dictionary, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var family := str(profile.get("family", "neon_shopfront"))
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	var floor_base: Color = palette.get("floor", Color("18202d"))
	match family:
		"rooftop_billboard":
			return trim.lerp(Color("ffc857"), 0.22 + float(index % 3) * 0.08) if component in ["sign", "spotlight"] else floor_base.lerp(trim, 0.26)
		"scaffold_tower":
			return Color("d0d7e6").darkened(0.28).lerp(accent, 0.18) if component in ["tower", "cable"] else Color("57e3ff").lerp(trim, 0.22)
		"overpass_lane":
			return Color("273448").lerp(Color("b8ff65"), 0.20 + float(index % 2) * 0.08) if component in ["tower", "balcony"] else accent
		"fire_escape_stack":
			return Color("ff6b57").lerp(horizon, 0.18 + float(index % 4) * 0.06) if component in ["balcony", "cable"] else floor_base.lerp(Color("ff6b57"), 0.32)
		"crowd_balcony":
			var crowd_colors: Array[Color] = [accent, trim, horizon, Color("b8ff65"), Color("ff6b57")]
			return crowd_colors[index % crowd_colors.size()].darkened(0.08) if component in ["window", "spotlight"] else floor_base.lerp(accent, 0.24)
		_:
			return Color("57e3ff").lerp(Color("ff5fd2"), 0.18 + float(index % 4) * 0.07) if component in ["window", "sign", "spotlight"] else floor_base.lerp(accent, 0.30)


func _chaos3d_district_skyline_emission(family: String, component: String, pulse: float, live_boost: float) -> float:
	var base := 0.04 + live_boost * 0.08
	if component in ["window", "sign", "spotlight"]:
		base += 0.24 + pulse * 0.24 + live_boost * 0.18
	if component == "cable" and family in ["scaffold_tower", "fire_escape_stack", "overpass_lane"]:
		base += 0.10 + pulse * 0.08
	if family in ["neon_shopfront", "rooftop_billboard", "crowd_balcony"]:
		base += 0.08 + live_boost * 0.10
	return base


func _chaos3d_mission_setpiece_profile(stage: Dictionary) -> Dictionary:
	var mission_type: String = _mission_type_from(stage)
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var visual_hash: int = abs(str(stage.get("visual_hook", "")).hash())
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var map_id: int = int(stage.get("map_id", 1))
	var family := _chaos3d_mission_family_for_stage(stage)
	var hazard_bonus := 2 if hazard_type != "none" else 0
	var boss_bonus := 4 if mission_type == "boss" else 0
	var escape_bonus := 2 if mission_type == "escape" else 0
	var node_count: int = clampi(MIN_CHAOS3D_MISSION_SETPIECES + intensity * 2 + hazard_bonus + boss_bonus + escape_bonus, MIN_CHAOS3D_MISSION_SETPIECES, MAX_CHAOS3D_MISSION_SETPIECES)
	return {
		"family": family,
		"mission_type": mission_type,
		"hazard_type": hazard_type,
		"pattern": str(stage.get("setpiece_pattern_id", "prop_lane")),
		"intensity": intensity,
		"map_id": map_id,
		"node_count": node_count,
		"seed": hook_hash + visual_hash + map_id * 37 + int(stage.get("stage_id", 1)) * 11,
		"side_bias": -1 if hook_hash % 2 == 0 else 1,
		"atlas_seed": int(stage.get("setpiece_icon_seed", hook_hash)),
	}


func _chaos3d_mission_family_for_stage(stage: Dictionary) -> String:
	match _mission_type_from(stage):
		"brawl":
			return "brawl_ring"
		"combo":
			return "combo_relay"
		"survive":
			return "survival_alarm"
		"escape":
			return "escape_gate"
		"boss":
			return "boss_throne"
		_:
			return "wreck_stack"


func _sync_chaos3d_mission_setpieces(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var profile := _chaos3d_mission_setpiece_profile(stage)
	var family: String = str(profile.get("family", "wreck_stack"))
	var node_count: int = clampi(int(profile.get("node_count", MIN_CHAOS3D_MISSION_SETPIECES)), 0, chaos3d_mission_setpiece_nodes.size())
	var intensity: int = int(profile.get("intensity", 3))
	var pulse := 0.5 + 0.5 * sin(mission_time * (1.35 + float(intensity) * 0.04) + float(combo_count) * 0.12)
	var action_boost := clampf((float(destroyed_props) + float(defeated_npcs) + float(combo_count) * 0.35) / 18.0, 0.0, 1.0)
	for index in range(chaos3d_mission_setpiece_nodes.size()):
		var node := chaos3d_mission_setpiece_nodes[index]
		if index >= node_count:
			node.visible = false
			continue
		var component := str(node.get_meta("mission_component", "base"))
		var seed: int = int(node.get_meta("mission_seed", index))
		node.visible = true
		node.position = _chaos3d_mission_setpiece_position(profile, component, index)
		node.scale = _chaos3d_mission_setpiece_scale(family, component, index, intensity, pulse, action_boost)
		match component:
			"halo":
				node.rotation_degrees = Vector3(0.0, mission_time * 42.0 + float(seed * 19), 0.0)
			"beam":
				node.rotation_degrees = Vector3(0.0, mission_time * 18.0 + float(seed * 7), sin(mission_time * 1.8 + float(seed)) * (5.0 + action_boost * 4.0))
			"marker", "badge":
				node.rotation_degrees = Vector3(sin(mission_time * 1.2 + float(seed)) * 2.5, float(seed * 23) + pulse * 8.0, 0.0)
			_:
				node.rotation_degrees = Vector3(0.0, float(seed * 17) + sin(mission_time * 0.8 + float(seed)) * 3.0, 0.0)
		var color := _chaos3d_mission_setpiece_color(family, component, index, accent, trim, palette)
		var emission := _chaos3d_mission_setpiece_emission(family, component, pulse, action_boost)
		node.material_override = _chaos3d_material("mission_live_%s_%s_%s" % [family, component, index % 6], color, 0.52, emission)


func _chaos3d_mission_setpiece_position(profile: Dictionary, component: String, index: int) -> Vector3:
	var family: String = str(profile.get("family", "wreck_stack"))
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_CHAOS3D_MISSION_SETPIECES)))
	var seed: int = int(profile.get("seed", 0))
	var intensity: int = int(profile.get("intensity", 3))
	var side_bias := float(int(profile.get("side_bias", 1)))
	var slot := index % 6
	var cluster: int = int(index / 6)
	var cluster_count: int = maxi(1, int((node_count + 5) / 6))
	var lane_ratio := float(cluster) / maxf(float(maxi(cluster_count - 1, 1)), 1.0)
	var wobble := sin(float(seed + index * 17)) * 0.18
	match family:
		"brawl_ring":
			var ring_angle := TAU * float(index) / float(node_count) + float(seed % 13) * 0.035
			var ring_x := 3.15 + float(intensity) * 0.20
			var ring_z := 1.34 + float(slot % 3) * 0.18
			return Vector3(cos(ring_angle) * ring_x, 0.40 + float(slot % 2) * 0.22, sin(ring_angle) * ring_z + wobble)
		"combo_relay":
			var relay_x := -6.0 + lane_ratio * 12.0
			var relay_z := -2.45 + float(slot) * 0.86
			return Vector3(relay_x + wobble, 0.35 + float(slot % 3) * 0.28, relay_z)
		"survival_alarm":
			var corner_x := (-6.25 if slot in [0, 2, 4] else 6.25) + side_bias * float(cluster % 2) * 0.36
			var corner_z := (-2.75 if slot < 3 else 2.75) + wobble
			return Vector3(corner_x, 0.46 + float(slot % 3) * 0.36, corner_z)
		"escape_gate":
			var gate_x := 6.85 - float(cluster % 2) * 0.44
			var gate_z := -2.82 + float(slot) * 1.12
			return Vector3(gate_x + wobble * 0.3, 0.54 + float(slot % 2) * 0.42, gate_z)
		"boss_throne":
			var throne_x := -2.7 + float(slot) * 1.08 + wobble
			var throne_z := -3.12 + float(cluster) * 0.58
			var throne_y := 0.56 + float(slot % 3) * 0.42 + float(cluster % 2) * 0.12
			return Vector3(throne_x, throne_y, throne_z)
		_:
			var wreck_x := -5.9 + lane_ratio * 11.8 + wobble
			var wreck_z := -2.24 + float(slot) * 0.88
			return Vector3(wreck_x, 0.32 + float(slot % 3) * 0.20, wreck_z)


func _chaos3d_mission_setpiece_scale(family: String, component: String, index: int, intensity: int, pulse: float, action_boost: float) -> Vector3:
	var family_boost := 1.0 + float(intensity) * 0.045 + action_boost * 0.10
	var pulse_boost := 1.0 + pulse * 0.08 + action_boost * 0.08
	var scale := Vector3.ONE
	match component:
		"base":
			scale = Vector3(0.92, 0.18, 0.64) * family_boost
		"pillar":
			scale = Vector3(1.0, 1.08 + float(index % 3) * 0.16, 1.0) * family_boost
		"marker":
			scale = Vector3(0.58, 0.46, 0.16) * pulse_boost
		"halo":
			scale = Vector3(0.68 + pulse * 0.10, 0.16, 0.68 + pulse * 0.10) * family_boost
		"badge":
			scale = Vector3(0.42, 0.54, 0.12) * pulse_boost
		"beam":
			scale = Vector3(0.52, 1.35 + pulse * 0.28, 0.52) * family_boost
	if family == "boss_throne":
		scale *= 1.18
	elif family == "escape_gate" and component in ["pillar", "beam"]:
		scale.y *= 1.34
	elif family == "brawl_ring" and component == "halo":
		scale *= 1.26
	elif family == "survival_alarm" and component in ["marker", "badge"]:
		scale *= 1.16
	return scale


func _chaos3d_mission_setpiece_color(family: String, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	var floor_base: Color = palette.get("floor", Color("18202d"))
	var alert := Color("ff6b57")
	var fresh := Color("b8ff65")
	match family:
		"brawl_ring":
			return trim.lerp(alert, 0.24 + float(index % 3) * 0.08) if component in ["pillar", "beam"] else accent.lerp(trim, 0.36)
		"combo_relay":
			return fresh.lerp(accent, 0.22 + float(index % 4) * 0.08) if component in ["halo", "badge"] else trim
		"survival_alarm":
			return alert.lerp(horizon, 0.18 + float(index % 2) * 0.12) if component in ["marker", "beam"] else floor_base.lerp(alert, 0.30)
		"escape_gate":
			return fresh.lerp(trim, 0.24 + float(index % 3) * 0.08) if component in ["pillar", "beam"] else accent.lightened(0.05)
		"boss_throne":
			return Color("ff5fd2").lerp(horizon, 0.20 + float(index % 4) * 0.07) if component in ["halo", "badge", "beam"] else Color("273448").lerp(trim, 0.32)
		_:
			return horizon.lerp(alert, 0.16 + float(index % 4) * 0.08) if component in ["base", "marker"] else floor_base.lerp(accent, 0.34)


func _chaos3d_mission_setpiece_emission(family: String, component: String, pulse: float, action_boost: float) -> float:
	var base := 0.08 + action_boost * 0.14
	if component in ["halo", "beam", "badge"]:
		base += 0.24 + pulse * 0.22
	if family in ["escape_gate", "boss_throne", "combo_relay"]:
		base += 0.12 + action_boost * 0.10
	if family == "survival_alarm":
		base += pulse * 0.18
	return base


func _chaos3d_sandbox_interactable_profile(stage: Dictionary) -> Dictionary:
	var mission_type: String = _mission_type_from(stage)
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var map_id: int = int(stage.get("map_id", 1))
	var family := _chaos3d_sandbox_interactable_family_for_stage(stage)
	var hazard_bonus := 4 if hazard_type != "none" else 0
	var mission_bonus := 1
	match mission_type:
		"boss":
			mission_bonus = 7
		"escape":
			mission_bonus = 5
		"combo", "survive":
			mission_bonus = 4
		"brawl":
			mission_bonus = 3
	var live_pressure := clampi(_active_prop_count() + _active_npc_count() + _active_hazard_count(), 0, 14)
	var node_count: int = clampi(
		MIN_CHAOS3D_SANDBOX_INTERACTABLES + intensity * 3 + hazard_bonus + mission_bonus + int(live_pressure / 4),
		MIN_CHAOS3D_SANDBOX_INTERACTABLES,
		MAX_CHAOS3D_SANDBOX_INTERACTABLES
	)
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var style_hash: int = abs(str(stage.get("setpiece_style", "")).hash())
	return {
		"family": family,
		"mission_type": mission_type,
		"hazard_type": hazard_type,
		"intensity": intensity,
		"map_id": map_id,
		"node_count": node_count,
		"seed": hook_hash + style_hash + map_id * 53 + int(stage.get("stage_id", 1)) * 17,
		"traffic_bias": -1 if hook_hash % 2 == 0 else 1,
	}


func _chaos3d_sandbox_interactable_family_for_stage(stage: Dictionary) -> String:
	var mission_type: String = _mission_type_from(stage)
	if mission_type == "boss":
		return "boss_limo"
	if mission_type == "escape":
		return "escape_bus_stop"
	if mission_type == "combo":
		return "stunt_ramp"
	if mission_type == "brawl":
		return "breakaway_kiosk"
	if mission_type == "destruction":
		return "traffic_van"
	if mission_type == "survive" or str(stage.get("hazard_type", "none")) != "none":
		return "hazard_generator"
	return "traffic_van"


func _sync_chaos3d_sandbox_interactables(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var profile := _chaos3d_sandbox_interactable_profile(stage)
	var node_count: int = clampi(int(profile.get("node_count", MIN_CHAOS3D_SANDBOX_INTERACTABLES)), 0, chaos3d_sandbox_interactable_nodes.size())
	var family := str(profile.get("family", "traffic_van"))
	var intensity: int = int(profile.get("intensity", 3))
	var live_boost := clampf((float(destroyed_props + defeated_npcs) + float(combo_count) * 0.45 + float(_active_hazard_count()) * 0.8) / 18.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(mission_time * (1.55 + float(intensity) * 0.05) + float(combo_count) * 0.18)
	for index in range(chaos3d_sandbox_interactable_nodes.size()):
		var node := chaos3d_sandbox_interactable_nodes[index]
		if index >= node_count:
			node.visible = false
			continue
		var component := str(node.get_meta("interactable_component", "body"))
		var seed: int = int(node.get_meta("interactable_seed", index))
		node.visible = true
		node.position = _chaos3d_sandbox_interactable_position(profile, component, index)
		node.scale = _chaos3d_sandbox_interactable_scale(family, component, index, intensity, pulse, live_boost)
		node.rotation_degrees = _chaos3d_sandbox_interactable_rotation(profile, component, seed, pulse, live_boost)
		var color := _chaos3d_sandbox_interactable_color(profile, component, index, accent, trim, palette)
		node.material_override = _chaos3d_material(
			"sandbox_interactable_%s_%s_%s" % [family, component, index % 8],
			color,
			0.48,
			_chaos3d_sandbox_interactable_emission(family, component, pulse, live_boost)
		)


func _chaos3d_sandbox_interactable_position(profile: Dictionary, component: String, index: int) -> Vector3:
	var family := str(profile.get("family", "traffic_van"))
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_CHAOS3D_SANDBOX_INTERACTABLES)))
	var seed: int = int(profile.get("seed", 0))
	var traffic_bias := float(int(profile.get("traffic_bias", 1)))
	var slot := index % 8
	var cluster: int = int(index / 8)
	var cluster_count: int = maxi(1, int((node_count + 7) / 8))
	var lane_ratio := float(cluster) / maxf(float(maxi(cluster_count - 1, 1)), 1.0)
	var wobble := sin(float(seed + index * 19)) * 0.16
	match family:
		"traffic_van":
			var van_x := -6.5 + lane_ratio * 13.0 + wobble
			var van_z := (-3.10 if cluster % 2 == 0 else 3.05) + float(slot % 2) * 0.12 * traffic_bias
			return _chaos3d_interactable_component_position(Vector3(van_x, 0.40, van_z), component, slot, traffic_bias)
		"stunt_ramp":
			var ramp_angle := TAU * float(index) / maxf(float(node_count), 1.0) + float(seed % 17) * 0.025
			var ramp_radius_x := 4.9 + float(cluster % 3) * 0.22
			var ramp_radius_z := 2.0 + float(slot % 4) * 0.10
			var ramp_base := Vector3(cos(ramp_angle) * ramp_radius_x, 0.24, sin(ramp_angle) * ramp_radius_z)
			return _chaos3d_interactable_component_position(ramp_base, component, slot, traffic_bias)
		"breakaway_kiosk":
			var side_x := (6.9 if slot % 2 == 0 else -6.9) + wobble * 0.4
			var side_z := -2.85 + lane_ratio * 5.7 + float(slot % 3) * 0.12
			return _chaos3d_interactable_component_position(Vector3(side_x, 0.42, side_z), component, slot, -signf(side_x))
		"hazard_generator":
			var hazard_center := ARENA_RECT.get_center()
			if not hazards.is_empty():
				var hazard: Dictionary = hazards[index % hazards.size()]
				hazard_center = _hazard_center_2d(hazard)
			var hazard_base := _arena_to_3d(hazard_center, 0.28)
			var ring_angle := TAU * float(index) / maxf(float(node_count), 1.0) + mission_time * 0.12
			var ring_radius := 0.55 + float(slot % 4) * 0.18
			return _chaos3d_interactable_component_position(hazard_base + Vector3(cos(ring_angle) * ring_radius, 0.0, sin(ring_angle) * ring_radius), component, slot, traffic_bias)
		"escape_bus_stop":
			var gate_z := -3.0 + float(slot) * 0.86
			var gate_x := 6.55 - float(cluster % 2) * 0.46 + wobble * 0.4
			return _chaos3d_interactable_component_position(Vector3(gate_x, 0.44, gate_z), component, slot, -1.0)
		"boss_limo":
			var limo_x := -4.2 + lane_ratio * 8.4 + wobble
			var limo_z := -2.95 + float(slot % 3) * 0.34
			return _chaos3d_interactable_component_position(Vector3(limo_x, 0.46, limo_z), component, slot, traffic_bias)
		_:
			return Vector3.ZERO


func _chaos3d_interactable_component_position(base: Vector3, component: String, slot: int, facing_bias: float) -> Vector3:
	match component:
		"wheel":
			return base + Vector3((-0.44 if slot % 2 == 0 else 0.44) * facing_bias, -0.16, -0.34 + float(slot % 4) * 0.22)
		"cab":
			return base + Vector3(0.26 * facing_bias, 0.34, -0.12)
		"ramp":
			return base + Vector3(0.0, -0.12, 0.18)
		"sign":
			return base + Vector3(0.0, 0.58, -0.36)
		"spark":
			return base + Vector3(sin(mission_time * 3.4 + float(slot)) * 0.18, 0.88 + float(slot % 2) * 0.14, cos(mission_time * 2.6 + float(slot)) * 0.14)
		"rail":
			return base + Vector3(0.0, 0.26, 0.42)
		"antenna":
			return base + Vector3(-0.30 * facing_bias, 0.88, 0.08)
		_:
			return base


func _chaos3d_sandbox_interactable_scale(family: String, component: String, index: int, intensity: int, pulse: float, live_boost: float) -> Vector3:
	var family_boost := 1.0 + float(intensity) * 0.035 + live_boost * 0.10
	var beat := 1.0 + pulse * 0.05 + live_boost * 0.08
	match component:
		"body":
			if family == "boss_limo":
				return Vector3(1.85, 0.56, 0.72) * family_boost
			if family == "traffic_van" or family == "escape_bus_stop":
				return Vector3(1.46, 0.58, 0.70) * family_boost
			if family == "breakaway_kiosk":
				return Vector3(0.88, 0.92, 0.46) * family_boost
			return Vector3(0.72, 0.46, 0.62) * family_boost
		"wheel":
			return Vector3.ONE * (0.72 + live_boost * 0.12)
		"cab":
			return Vector3(0.62, 0.56, 0.54) * family_boost
		"ramp":
			if family == "stunt_ramp":
				return Vector3(1.28, 0.16, 1.05) * (1.0 + live_boost * 0.14)
			return Vector3(0.78, 0.12, 0.52) * beat
		"sign":
			return Vector3(0.76, 0.48, 0.10) * beat
		"spark":
			return Vector3.ONE * (0.34 + pulse * 0.12 + live_boost * 0.16 + float(index % 2) * 0.04)
		"rail":
			return Vector3(0.80, 0.18, 0.80) * (1.0 + live_boost * 0.12)
		"antenna":
			return Vector3.ONE * (0.44 + pulse * 0.10)
		_:
			return Vector3.ONE


func _chaos3d_sandbox_interactable_rotation(profile: Dictionary, component: String, seed: int, pulse: float, live_boost: float) -> Vector3:
	var family := str(profile.get("family", "traffic_van"))
	var traffic_bias := float(int(profile.get("traffic_bias", 1)))
	var yaw := 90.0 * traffic_bias
	match family:
		"breakaway_kiosk", "escape_bus_stop":
			yaw = -90.0 * traffic_bias
		"stunt_ramp", "hazard_generator":
			yaw = float(seed * 23) + mission_time * (8.0 + live_boost * 12.0)
		"boss_limo":
			yaw = 90.0 * traffic_bias + sin(mission_time * 0.7 + float(seed)) * 2.0
	match component:
		"wheel":
			return Vector3(90.0, yaw, mission_time * (80.0 + live_boost * 120.0) + float(seed * 11))
		"ramp":
			return Vector3(-10.0 - pulse * 5.0, yaw, 0.0)
		"sign":
			return Vector3(sin(mission_time * 1.5 + float(seed)) * 3.0, yaw, sin(mission_time * 2.1 + float(seed)) * (5.0 + live_boost * 4.0))
		"rail":
			return Vector3(0.0, yaw, 90.0)
		"spark", "antenna":
			return Vector3(mission_time * 28.0 + float(seed), yaw, sin(mission_time * 2.4 + float(seed)) * 14.0)
		_:
			return Vector3(0.0, yaw, sin(mission_time * 0.9 + float(seed)) * (1.5 + live_boost * 2.5))


func _chaos3d_sandbox_interactable_color(profile: Dictionary, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var family := str(profile.get("family", "traffic_van"))
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	var floor_base: Color = palette.get("floor", Color("18202d"))
	match family:
		"traffic_van":
			return Color("273448").lerp(accent, 0.26 + float(index % 3) * 0.08) if component in ["body", "cab"] else trim
		"stunt_ramp":
			return Color("b8ff65").lerp(accent, 0.24 + float(index % 4) * 0.06) if component in ["ramp", "rail"] else trim
		"breakaway_kiosk":
			return horizon.lerp(Color("ff6b57"), 0.20 + float(index % 3) * 0.08) if component in ["body", "sign"] else accent
		"hazard_generator":
			var hazard_color := _hazard_color_3d(str(profile.get("hazard_type", "none")))
			return hazard_color.lerp(trim, 0.18 + float(index % 4) * 0.07)
		"escape_bus_stop":
			return Color("57e3ff").lerp(Color("b8ff65"), 0.24 + float(index % 3) * 0.08) if component in ["sign", "antenna"] else floor_base.lerp(accent, 0.42)
		"boss_limo":
			return Color("ff5fd2").lerp(Color("ffc857"), 0.16 + float(index % 4) * 0.07) if component in ["spark", "sign", "antenna"] else Color("10141f").lerp(trim, 0.34)
		_:
			return accent


func _chaos3d_sandbox_interactable_emission(family: String, component: String, pulse: float, live_boost: float) -> float:
	var base := 0.08 + live_boost * 0.14
	if component in ["sign", "spark", "antenna"]:
		base += 0.24 + pulse * 0.22
	if component in ["wheel", "rail"]:
		base += live_boost * 0.12
	if family in ["hazard_generator", "boss_limo", "escape_bus_stop"]:
		base += 0.12 + live_boost * 0.16
	return base


func _chaos3d_city_traffic_profile(stage: Dictionary) -> Dictionary:
	var mission_type: String = _mission_type_from(stage)
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var map_id: int = int(stage.get("map_id", 1))
	var family := _chaos3d_city_traffic_family_for_stage(stage)
	var live_pressure := clampi(_active_prop_count() + _active_npc_count() + _active_hazard_count() + destroyed_props + defeated_npcs + combo_count, 0, 30)
	var mission_bonus := 2
	match mission_type:
		"boss":
			mission_bonus = 10
		"escape":
			mission_bonus = 8
		"combo":
			mission_bonus = 7
		"survive":
			mission_bonus = 6
		"brawl":
			mission_bonus = 5
	var hazard_bonus := 5 if hazard_type != "none" else 0
	var node_count: int = clampi(
		MIN_CHAOS3D_CITY_TRAFFIC_NODES + intensity * 4 + mission_bonus + hazard_bonus + int(live_pressure / 3),
		MIN_CHAOS3D_CITY_TRAFFIC_NODES,
		MAX_CHAOS3D_CITY_TRAFFIC_NODES
	)
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var style_hash: int = abs(str(stage.get("setpiece_style", "")).hash())
	return {
		"family": family,
		"mission_type": mission_type,
		"hazard_type": hazard_type,
		"intensity": intensity,
		"map_id": map_id,
		"node_count": node_count,
		"seed": hook_hash + style_hash + int(stage.get("stage_id", 1)) * 41 + map_id * 61,
		"route_side": -1 if hook_hash % 2 == 0 else 1,
		"speed": 0.08 + float(intensity) * 0.012 + float(live_pressure) * 0.0025,
		"live_pressure": live_pressure,
		"flight": family in ["drone_billboard", "escape_copter"],
	}


func _chaos3d_city_traffic_family_for_stage(stage: Dictionary) -> String:
	match _mission_type_from(stage):
		"boss":
			return "escape_copter"
		"escape":
			return "delivery_scooter"
		"combo":
			return "stunt_taxi"
		"survive":
			return "drone_billboard"
		"brawl":
			return "crowd_bus"
		_:
			return "patrol_cart"


func _sync_chaos3d_city_traffic(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var profile := _chaos3d_city_traffic_profile(stage)
	var node_count: int = clampi(int(profile.get("node_count", MIN_CHAOS3D_CITY_TRAFFIC_NODES)), 0, chaos3d_city_traffic_nodes.size())
	var family := str(profile.get("family", "patrol_cart"))
	var intensity: int = int(profile.get("intensity", 3))
	var live_pressure := float(int(profile.get("live_pressure", 0)))
	var live_boost := clampf((live_pressure + float(destroyed_props + defeated_npcs) * 0.35 + float(combo_count) * 0.55) / 28.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(mission_time * (1.7 + float(intensity) * 0.06) + float(combo_count) * 0.22)
	for index in range(chaos3d_city_traffic_nodes.size()):
		var node := chaos3d_city_traffic_nodes[index]
		if index >= node_count:
			node.visible = false
			continue
		var component := str(node.get_meta("city_traffic_component", "chassis"))
		var seed: int = int(node.get_meta("city_traffic_seed", index))
		node.visible = true
		node.position = _chaos3d_city_traffic_position(profile, component, index)
		node.scale = _chaos3d_city_traffic_scale(family, component, index, intensity, pulse, live_boost)
		node.rotation_degrees = _chaos3d_city_traffic_rotation(profile, component, seed, index, pulse, live_boost)
		var color := _chaos3d_city_traffic_color(profile, component, index, accent, trim, palette)
		node.material_override = _chaos3d_material(
			"city_traffic_%s_%s_%s" % [family, component, index % 9],
			color,
			0.44,
			_chaos3d_city_traffic_emission(family, component, pulse, live_boost)
		)


func _chaos3d_city_traffic_position(profile: Dictionary, component: String, index: int) -> Vector3:
	var family := str(profile.get("family", "patrol_cart"))
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_CHAOS3D_CITY_TRAFFIC_NODES)))
	var seed: int = int(profile.get("seed", 0))
	var route_side := float(int(profile.get("route_side", 1)))
	var speed := float(profile.get("speed", 0.10))
	var slot := index % 8
	var cluster: int = int(index / 8)
	var cluster_count: int = maxi(1, int((node_count + 7) / 8))
	var base_ratio := float(cluster) / maxf(float(maxi(cluster_count - 1, 1)), 1.0)
	var travel := fposmod(base_ratio + mission_time * speed + float(seed % 37) * 0.017, 1.0)
	var wobble := sin(float(seed + index * 23) + mission_time * 1.2) * 0.18
	var base := Vector3.ZERO
	match family:
		"delivery_scooter":
			var scooter_x := lerpf(-7.0, 7.0, travel)
			var scooter_z := sin(travel * TAU * 1.5 + float(slot)) * (1.55 + float(slot % 3) * 0.10)
			base = Vector3(scooter_x, 0.38 + absf(sin(mission_time * 4.0 + float(slot))) * 0.07, scooter_z + wobble)
		"stunt_taxi":
			var arc := travel * TAU + float(slot) * 0.16
			var jump := maxf(0.0, sin(arc * 2.0 + mission_time * 1.4)) * (0.38 + float(slot % 2) * 0.12)
			base = Vector3(cos(arc) * (4.5 + float(cluster % 3) * 0.18), 0.42 + jump, sin(arc) * (2.05 + float(slot % 4) * 0.10))
		"crowd_bus":
			var bus_z := lerpf(-3.15, 3.10, travel)
			var bus_x := (7.05 if cluster % 2 == 0 else -7.05) + wobble * 0.25
			base = Vector3(bus_x, 0.48, bus_z)
		"drone_billboard":
			var drone_x := lerpf(-6.4, 6.4, travel)
			var drone_z := -2.85 + float(slot % 4) * 1.42 + wobble
			base = Vector3(drone_x, 1.72 + sin(mission_time * 2.1 + float(index)) * 0.22, drone_z)
		"escape_copter":
			var anchor := EXIT_RECT.get_center()
			if _boss_position() != Vector2.ZERO:
				anchor = _boss_position().lerp(EXIT_RECT.get_center(), 0.42)
			var anchor3 := _arena_to_3d(anchor, 1.58 + float(cluster % 2) * 0.12)
			var angle := travel * TAU + float(slot) * 0.25
			base = anchor3 + Vector3(cos(angle) * (1.75 + float(cluster % 3) * 0.20), sin(angle * 1.7) * 0.18, sin(angle) * (0.96 + float(slot % 3) * 0.12))
		_:
			var cart_x := lerpf(-7.2, 7.2, travel)
			var cart_z := (-3.22 if cluster % 2 == 0 else 3.14) + route_side * float(slot % 2) * 0.12 + wobble * 0.25
			base = Vector3(cart_x, 0.40, cart_z)
	return _chaos3d_city_traffic_component_position(base, component, slot, route_side, bool(profile.get("flight", false)))


func _chaos3d_city_traffic_component_position(base: Vector3, component: String, slot: int, route_side: float, flight: bool) -> Vector3:
	match component:
		"wheel":
			return base + Vector3((-0.48 if slot % 2 == 0 else 0.48) * route_side, -0.20 if not flight else -0.42, -0.34 + float(slot % 4) * 0.22)
		"light":
			return base + Vector3(0.44 * route_side, 0.30 if not flight else -0.06, -0.36)
		"cargo":
			return base + Vector3(-0.22 * route_side, 0.32 if not flight else -0.18, 0.18)
		"route_beam":
			return base + Vector3(0.0, -0.24 if not flight else -0.62, 0.0)
		"signal":
			return base + Vector3(0.0, 0.62 if not flight else -0.22, -0.42)
		"rotor":
			return base + Vector3(0.0, 0.88 if flight else 0.52, 0.0)
		"passenger":
			return base + Vector3((float(slot % 3) - 1.0) * 0.20, 0.40 if not flight else -0.08, 0.02)
		_:
			return base


func _chaos3d_city_traffic_scale(family: String, component: String, index: int, intensity: int, pulse: float, live_boost: float) -> Vector3:
	var family_boost := 1.0 + float(intensity) * 0.035 + live_boost * 0.12
	var beat := 1.0 + pulse * 0.06 + live_boost * 0.08
	match component:
		"chassis":
			if family == "crowd_bus":
				return Vector3(1.95, 0.70, 0.76) * family_boost
			if family == "stunt_taxi":
				return Vector3(1.36, 0.50, 0.68) * family_boost
			if family == "delivery_scooter":
				return Vector3(0.78, 0.36, 0.42) * family_boost
			if family == "drone_billboard":
				return Vector3(1.18, 0.36, 0.18) * family_boost
			if family == "escape_copter":
				return Vector3(1.28, 0.48, 0.48) * family_boost
			return Vector3(1.24, 0.50, 0.64) * family_boost
		"wheel":
			return Vector3.ONE * ((0.70 if family != "delivery_scooter" else 0.52) + live_boost * 0.14)
		"light", "signal":
			return Vector3.ONE * (0.36 + pulse * 0.10 + live_boost * 0.16)
		"cargo":
			return Vector3(0.56, 0.42, 0.52) * beat
		"route_beam":
			if family in ["drone_billboard", "escape_copter"]:
				return Vector3(0.64 + live_boost * 0.18, 0.08, 1.55 + pulse * 0.24)
			return Vector3(1.42 + live_boost * 0.34, 0.08, 0.34 + pulse * 0.12)
		"rotor":
			if family == "escape_copter":
				return Vector3(1.85 + live_boost * 0.34, 1.0, 1.0)
			if family == "drone_billboard":
				return Vector3(1.18 + live_boost * 0.18, 1.0, 1.0)
			return Vector3(0.52, 1.0, 0.62) * beat
		"passenger":
			return Vector3.ONE * (0.34 + float(index % 2) * 0.05 + live_boost * 0.08)
		_:
			return Vector3.ONE


func _chaos3d_city_traffic_rotation(profile: Dictionary, component: String, seed: int, index: int, pulse: float, live_boost: float) -> Vector3:
	var family := str(profile.get("family", "patrol_cart"))
	var route_side := float(int(profile.get("route_side", 1)))
	var yaw := 90.0 * route_side
	match family:
		"delivery_scooter":
			yaw = 88.0 + sin(mission_time * 1.8 + float(index)) * (8.0 + live_boost * 8.0)
		"stunt_taxi":
			yaw = mission_time * (36.0 + live_boost * 28.0) + float(seed * 11)
		"crowd_bus":
			yaw = 0.0 if index % 2 == 0 else 180.0
		"drone_billboard", "escape_copter":
			yaw = mission_time * (18.0 + live_boost * 20.0) + float(seed * 9)
	match component:
		"wheel":
			return Vector3(90.0, yaw, mission_time * (130.0 + live_boost * 180.0) + float(seed * 13))
		"rotor":
			return Vector3(0.0, yaw + mission_time * (280.0 + live_boost * 260.0), sin(mission_time * 2.4 + float(seed)) * 4.0)
		"route_beam":
			return Vector3(0.0, yaw, sin(mission_time * 2.2 + float(index)) * (2.0 + live_boost * 5.0))
		"light", "signal", "passenger":
			return Vector3(mission_time * 22.0 + float(seed), yaw, sin(mission_time * 3.0 + float(index)) * 12.0)
		_:
			return Vector3(0.0, yaw, sin(mission_time * 1.4 + float(seed)) * (2.5 + live_boost * 4.0))


func _chaos3d_city_traffic_color(profile: Dictionary, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var family := str(profile.get("family", "patrol_cart"))
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	var floor_base: Color = palette.get("floor", Color("18202d"))
	match family:
		"delivery_scooter":
			return Color("ffc857").lerp(accent, 0.24 + float(index % 3) * 0.08) if component in ["chassis", "cargo"] else Color("f5f7fc").lerp(trim, 0.28)
		"stunt_taxi":
			return Color("b8ff65").lerp(trim, 0.20 + float(index % 4) * 0.06) if component in ["chassis", "route_beam"] else accent
		"crowd_bus":
			return horizon.lerp(Color("57e3ff"), 0.18 + float(index % 4) * 0.07) if component in ["chassis", "passenger"] else trim
		"drone_billboard":
			return Color("ff5fd2").lerp(Color("57e3ff"), 0.22 + float(index % 4) * 0.06) if component in ["chassis", "signal", "route_beam"] else Color("f5f7fc").lerp(accent, 0.20)
		"escape_copter":
			return Color("ff6b57").lerp(Color("ffc857"), 0.18 + float(index % 4) * 0.07) if component in ["light", "rotor", "signal"] else floor_base.lerp(trim, 0.38)
		_:
			return Color("273448").lerp(accent, 0.26 + float(index % 3) * 0.08) if component in ["chassis", "cargo"] else trim


func _chaos3d_city_traffic_emission(family: String, component: String, pulse: float, live_boost: float) -> float:
	var base := 0.08 + live_boost * 0.14
	if component in ["light", "signal", "route_beam"]:
		base += 0.24 + pulse * 0.24
	if component == "rotor" and family in ["drone_billboard", "escape_copter"]:
		base += 0.18 + live_boost * 0.22
	if family in ["stunt_taxi", "escape_copter"]:
		base += 0.10 + live_boost * 0.12
	return base


func _chaos3d_arena_phase_hazard_profile(stage: Dictionary) -> Dictionary:
	var mission_type: String = _mission_type_from(stage)
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var map_id: int = int(stage.get("map_id", 1))
	var family := _chaos3d_arena_phase_family_for_stage(stage)
	var live_pressure := clampi(_active_prop_count() + _active_npc_count() + _active_hazard_count() + combo_count, 0, 24)
	var boss_phase := _current_boss_phase_level()
	var hazard_bonus := 5 if hazard_type != "none" else 0
	var boss_bonus := 9 if mission_type == "boss" else 0
	var escape_bonus := 6 if mission_type == "escape" else 0
	var combo_bonus := mini(combo_count, 10)
	var node_count: int = clampi(
		MIN_CHAOS3D_ARENA_PHASE_HAZARDS + intensity * 4 + hazard_bonus + boss_bonus + escape_bonus + int(live_pressure / 3) + boss_phase * 3 + int(combo_bonus / 2),
		MIN_CHAOS3D_ARENA_PHASE_HAZARDS,
		MAX_CHAOS3D_ARENA_PHASE_HAZARDS
	)
	var anchor := ARENA_RECT.get_center()
	if family == "boss_shock_ring" and _boss_position() != Vector2.ZERO:
		anchor = _boss_position()
	elif family == "escape_blockade":
		anchor = EXIT_RECT.get_center()
	elif family == "survival_alarm_grid" and not hazards.is_empty():
		var hazard: Dictionary = hazards[0]
		anchor = _hazard_center_2d(hazard)
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var style_hash: int = abs(str(stage.get("setpiece_style", "")).hash())
	return {
		"family": family,
		"mission_type": mission_type,
		"hazard_type": hazard_type,
		"intensity": intensity,
		"map_id": map_id,
		"node_count": node_count,
		"seed": hook_hash + style_hash + int(stage.get("stage_id", 1)) * 29 + map_id * 47,
		"anchor": anchor,
		"live_pressure": live_pressure,
		"boss_phase": boss_phase,
	}


func _chaos3d_arena_phase_family_for_stage(stage: Dictionary) -> String:
	var mission_type: String = _mission_type_from(stage)
	match mission_type:
		"boss":
			return "boss_shock_ring"
		"escape":
			return "escape_blockade"
		"combo":
			return "combo_booster_lane"
		"survive":
			return "survival_alarm_grid"
		"brawl":
			return "crowd_pressure_wall"
		"destruction":
			return "destruction_crack_path"
		_:
			if str(stage.get("hazard_type", "none")) != "none":
				return "survival_alarm_grid"
			return "destruction_crack_path"


func _sync_chaos3d_arena_phase_hazards(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var profile := _chaos3d_arena_phase_hazard_profile(stage)
	var node_count: int = clampi(int(profile.get("node_count", MIN_CHAOS3D_ARENA_PHASE_HAZARDS)), 0, chaos3d_arena_phase_hazard_nodes.size())
	var family := str(profile.get("family", "destruction_crack_path"))
	var intensity: int = int(profile.get("intensity", 3))
	var live_pressure := float(int(profile.get("live_pressure", 0)))
	var boss_phase := float(int(profile.get("boss_phase", 0)))
	var live_boost := clampf((live_pressure + float(destroyed_props + defeated_npcs) * 0.5 + boss_phase * 2.0) / 24.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(mission_time * (1.8 + float(intensity) * 0.08) + float(combo_count) * 0.20 + boss_phase * 0.36)
	for index in range(chaos3d_arena_phase_hazard_nodes.size()):
		var node := chaos3d_arena_phase_hazard_nodes[index]
		if index >= node_count:
			node.visible = false
			continue
		var component := str(node.get_meta("arena_phase_component", "ring"))
		var seed: int = int(node.get_meta("arena_phase_seed", index))
		node.visible = true
		node.position = _chaos3d_arena_phase_hazard_position(profile, component, index)
		node.scale = _chaos3d_arena_phase_hazard_scale(family, component, index, intensity, pulse, live_boost, boss_phase)
		node.rotation_degrees = _chaos3d_arena_phase_hazard_rotation(profile, component, seed, index, pulse, live_boost)
		var color := _chaos3d_arena_phase_hazard_color(profile, component, index, accent, trim, palette)
		node.material_override = _chaos3d_material(
			"arena_phase_%s_%s_%s" % [family, component, index % 10],
			color,
			0.34,
			_chaos3d_arena_phase_hazard_emission(family, component, pulse, live_boost, boss_phase)
		)


func _chaos3d_arena_phase_hazard_position(profile: Dictionary, component: String, index: int) -> Vector3:
	var family := str(profile.get("family", "destruction_crack_path"))
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_CHAOS3D_ARENA_PHASE_HAZARDS)))
	var seed: int = int(profile.get("seed", 0))
	var anchor: Vector2 = profile.get("anchor", ARENA_RECT.get_center())
	var slot := index % 8
	var cluster: int = int(index / 8)
	var cluster_count: int = maxi(1, int((node_count + 7) / 8))
	var lane_ratio := float(cluster) / maxf(float(maxi(cluster_count - 1, 1)), 1.0)
	var jitter := sin(float(seed + index * 17)) * 0.16
	var base := Vector3.ZERO
	match family:
		"boss_shock_ring":
			var angle := TAU * float(index) / maxf(float(node_count), 1.0) + mission_time * 0.42
			var radius := 0.82 + float(slot % 5) * 0.25 + float(int(profile.get("boss_phase", 0))) * 0.16
			base = _arena_to_3d(anchor, 0.10) + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		"escape_blockade":
			var y_ratio := float(slot) / 7.0
			var gate_2d := Vector2(EXIT_RECT.position.x - 28.0 - float(cluster % 3) * 34.0, ARENA_RECT.position.y + 24.0 + y_ratio * (ARENA_RECT.size.y - 48.0))
			base = _arena_to_3d(gate_2d, 0.28 + float(cluster % 2) * 0.04)
		"combo_booster_lane":
			var lane_angle := -0.34 + lane_ratio * 0.68
			var x := lerpf(ARENA_RECT.position.x + 88.0, ARENA_RECT.end.x - 88.0, fposmod(lane_ratio + float(slot % 3) * 0.06, 1.0))
			var y := ARENA_RECT.get_center().y + sin(float(seed + slot) * 0.33) * 74.0 + lane_angle * 80.0
			base = _arena_to_3d(Vector2(x, clampf(y, ARENA_RECT.position.y + 30.0, ARENA_RECT.end.y - 30.0)), 0.16)
		"survival_alarm_grid":
			var col := slot % 4
			var row := (int(slot / 4) + cluster) % 2
			var grid_x := lerpf(ARENA_RECT.position.x + 120.0, ARENA_RECT.end.x - 120.0, float(col) / 3.0)
			var grid_y := lerpf(ARENA_RECT.position.y + 36.0, ARENA_RECT.end.y - 36.0, float(row) / 1.0) + sin(mission_time * 1.2 + float(index)) * 8.0
			base = _arena_to_3d(Vector2(grid_x, grid_y), 0.12)
		"crowd_pressure_wall":
			var side := -1.0 if slot % 2 == 0 else 1.0
			var wall_x := ARENA_RECT.get_center().x + side * (ARENA_RECT.size.x * 0.44 - float(cluster % 3) * 18.0)
			var wall_y := lerpf(ARENA_RECT.position.y + 20.0, ARENA_RECT.end.y - 20.0, fposmod(lane_ratio + float(slot % 4) * 0.10, 1.0))
			base = _arena_to_3d(Vector2(wall_x, wall_y), 0.38)
		_:
			var crack_x := lerpf(ARENA_RECT.position.x + 80.0, ARENA_RECT.end.x - 80.0, lane_ratio)
			var crack_y := ARENA_RECT.get_center().y + sin(float(seed + index) * 0.24) * 88.0 + jitter * 120.0
			base = _arena_to_3d(Vector2(crack_x, clampf(crack_y, ARENA_RECT.position.y + 28.0, ARENA_RECT.end.y - 28.0)), 0.08)
	return _chaos3d_arena_phase_component_position(base, component, slot, profile)


func _chaos3d_arena_phase_component_position(base: Vector3, component: String, slot: int, profile: Dictionary) -> Vector3:
	var live_pressure := float(int(profile.get("live_pressure", 0)))
	match component:
		"beam":
			return base + Vector3(0.0, 0.08, 0.0)
		"pillar":
			return base + Vector3(0.0, 0.46 + live_pressure * 0.006, 0.0)
		"arrow":
			return base + Vector3(0.0, 0.18, 0.0)
		"spark":
			return base + Vector3(sin(mission_time * 3.1 + float(slot)) * 0.16, 0.86 + float(slot % 2) * 0.16, cos(mission_time * 2.7 + float(slot)) * 0.12)
		"wall":
			return base + Vector3(0.0, 0.34, 0.0)
		"marker":
			return base + Vector3(0.0, 1.04 + sin(mission_time * 2.6 + float(slot)) * 0.08, 0.0)
		"core":
			return base + Vector3(0.0, 0.62 + sin(mission_time * 3.6 + float(slot)) * 0.08, 0.0)
		_:
			return base


func _chaos3d_arena_phase_hazard_scale(family: String, component: String, index: int, intensity: int, pulse: float, live_boost: float, boss_phase: float) -> Vector3:
	var energy := 1.0 + float(intensity) * 0.04 + live_boost * 0.18 + boss_phase * 0.06
	match component:
		"ring":
			var ring_radius := 0.58 + float(index % 5) * 0.09 + live_boost * 0.22
			if family == "boss_shock_ring":
				ring_radius += 0.32 + boss_phase * 0.12
			return Vector3(ring_radius, 1.0, ring_radius) * (1.0 + pulse * 0.08)
		"beam":
			return Vector3(0.16 + live_boost * 0.08, 0.08, 1.15 + float(index % 4) * 0.28) * energy
		"pillar":
			var pillar_width := 0.72 + live_boost * 0.16 + float(index % 3) * 0.05
			return Vector3(pillar_width, pillar_width * (1.35 + pulse * 0.18), pillar_width)
		"arrow":
			return Vector3(0.42 + pulse * 0.08, 0.12, 0.82 + live_boost * 0.22) * energy
		"spark", "core":
			return Vector3.ONE * (0.36 + pulse * 0.14 + live_boost * 0.18 + boss_phase * 0.07)
		"wall":
			return Vector3(0.24 + live_boost * 0.08, 0.78 + pulse * 0.16, 1.10 + float(index % 3) * 0.22) * energy
		"marker":
			return Vector3.ONE * (0.42 + live_boost * 0.16 + boss_phase * 0.08)
		_:
			return Vector3.ONE


func _chaos3d_arena_phase_hazard_rotation(profile: Dictionary, component: String, seed: int, index: int, pulse: float, live_boost: float) -> Vector3:
	var family := str(profile.get("family", "destruction_crack_path"))
	var yaw := float((seed + index * 19) % 360)
	match family:
		"escape_blockade":
			yaw = 90.0
		"combo_booster_lane":
			yaw = 72.0 + sin(mission_time * 1.4 + float(index)) * 10.0
		"crowd_pressure_wall":
			yaw = 0.0 if index % 2 == 0 else 180.0
		"boss_shock_ring", "survival_alarm_grid":
			yaw += mission_time * (16.0 + live_boost * 22.0)
		_:
			yaw += sin(mission_time * 1.8 + float(index)) * 12.0
	match component:
		"ring":
			return Vector3(0.0, yaw, 0.0)
		"beam", "arrow", "wall":
			return Vector3(0.0, yaw, sin(mission_time * 2.0 + float(seed)) * (2.0 + live_boost * 6.0))
		"spark", "marker", "core":
			return Vector3(mission_time * 28.0 + float(seed), yaw, sin(mission_time * 3.0 + float(index)) * 18.0)
		_:
			return Vector3(0.0, yaw, 0.0)


func _chaos3d_arena_phase_hazard_color(profile: Dictionary, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var family := str(profile.get("family", "destruction_crack_path"))
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	match family:
		"boss_shock_ring":
			return Color("ff5fd2").lerp(Color("ff6b57"), 0.18 + float(index % 4) * 0.06)
		"escape_blockade":
			return Color("57e3ff").lerp(Color("b8ff65"), 0.20 + float(index % 3) * 0.08)
		"combo_booster_lane":
			return Color("ffc857").lerp(accent, 0.22 + float(index % 4) * 0.06)
		"survival_alarm_grid":
			return _hazard_color_3d(str(profile.get("hazard_type", "none"))).lerp(trim, 0.20 + float(index % 4) * 0.05)
		"crowd_pressure_wall":
			return horizon.lerp(Color("f5f7fc"), 0.18 + float(index % 3) * 0.08)
		_:
			return Color("ff6b57").lerp(trim, 0.18 + float(index % 4) * 0.06)


func _chaos3d_arena_phase_hazard_emission(family: String, component: String, pulse: float, live_boost: float, boss_phase: float) -> float:
	var base := 0.18 + live_boost * 0.22 + pulse * 0.12
	if component in ["spark", "marker", "core"]:
		base += 0.26
	if component in ["ring", "beam"]:
		base += 0.12
	if family == "boss_shock_ring":
		base += 0.16 + boss_phase * 0.08
	elif family in ["escape_blockade", "survival_alarm_grid"]:
		base += 0.12
	return base


func _chaos3d_sandbox_encounter_profile(stage: Dictionary) -> Dictionary:
	var mission_type: String = _mission_type_from(stage)
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var map_id: int = int(stage.get("map_id", 1))
	var family := _chaos3d_sandbox_encounter_family_for_stage(stage)
	var live_pressure := clampi(_active_prop_count() + _active_npc_count() + _active_hazard_count() + destroyed_props + defeated_npcs + combo_count, 0, 34)
	var boss_phase := _current_boss_phase_level()
	var mission_bonus := 3
	match mission_type:
		"boss":
			mission_bonus = 12
		"escape":
			mission_bonus = 10
		"combo":
			mission_bonus = 9
		"survive":
			mission_bonus = 8
		"brawl":
			mission_bonus = 7
		"destruction":
			mission_bonus = 6
	var hazard_bonus := 6 if hazard_type != "none" else 0
	var node_count: int = clampi(
		MIN_CHAOS3D_SANDBOX_ENCOUNTER_NODES + intensity * 3 + mission_bonus + hazard_bonus + boss_phase * 2 + int(live_pressure / 5),
		MIN_CHAOS3D_SANDBOX_ENCOUNTER_NODES,
		MAX_CHAOS3D_SANDBOX_ENCOUNTER_NODES
	)
	var anchor := ARENA_RECT.get_center()
	match family:
		"boss_spotlight_cage":
			if _boss_position() != Vector2.ZERO:
				anchor = _boss_position()
		"escape_funnel":
			anchor = EXIT_RECT.get_center()
		"hazard_pylon_field":
			if not hazards.is_empty():
				var hazard: Dictionary = hazards[0]
				anchor = _hazard_center_2d(hazard)
		"combo_ring_party":
			anchor = player_pos.lerp(ARENA_RECT.get_center(), 0.35)
		_:
			anchor = ARENA_RECT.get_center()
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var style_hash: int = abs(str(stage.get("setpiece_style", "")).hash())
	return {
		"family": family,
		"mission_type": mission_type,
		"hazard_type": hazard_type,
		"intensity": intensity,
		"map_id": map_id,
		"node_count": node_count,
		"seed": hook_hash + style_hash + int(stage.get("stage_id", 1)) * 37 + map_id * 71,
		"anchor": anchor,
		"live_pressure": live_pressure,
		"boss_phase": boss_phase,
		"boss_focus": family == "boss_spotlight_cage",
		"escape_focus": family == "escape_funnel",
		"combo_focus": family == "combo_ring_party",
		"hazard_focus": family == "hazard_pylon_field" or hazard_type != "none",
		"crowd_focus": family == "crowd_swarm_wave",
		"raid_focus": family == "raid_van_corridor",
	}


func _chaos3d_sandbox_encounter_family_for_stage(stage: Dictionary) -> String:
	var mission_type: String = _mission_type_from(stage)
	match mission_type:
		"boss":
			return "boss_spotlight_cage"
		"escape":
			return "escape_funnel"
		"combo":
			return "combo_ring_party"
		"survive":
			return "hazard_pylon_field"
		"brawl":
			return "crowd_swarm_wave"
		"destruction":
			return "raid_van_corridor"
		_:
			if str(stage.get("hazard_type", "none")) != "none":
				return "hazard_pylon_field"
			var map_id: int = int(stage.get("map_id", 1))
			var family_index := ((map_id - 1) % CHAOS3D_SANDBOX_ENCOUNTER_FAMILIES.size() + CHAOS3D_SANDBOX_ENCOUNTER_FAMILIES.size()) % CHAOS3D_SANDBOX_ENCOUNTER_FAMILIES.size()
			return str(CHAOS3D_SANDBOX_ENCOUNTER_FAMILIES[family_index])


func _sync_chaos3d_sandbox_encounters(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var profile := _chaos3d_sandbox_encounter_profile(stage)
	var node_count: int = clampi(int(profile.get("node_count", MIN_CHAOS3D_SANDBOX_ENCOUNTER_NODES)), 0, chaos3d_sandbox_encounter_nodes.size())
	var family := str(profile.get("family", "raid_van_corridor"))
	var intensity: int = int(profile.get("intensity", 3))
	var live_pressure := float(int(profile.get("live_pressure", 0)))
	var boss_phase := float(int(profile.get("boss_phase", 0)))
	var live_boost := clampf((live_pressure + float(combo_count) * 0.7 + float(destroyed_props + defeated_npcs) * 0.45 + boss_phase * 2.4) / 34.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(mission_time * (1.75 + float(intensity) * 0.07) + float(combo_count) * 0.24 + boss_phase * 0.40)
	for index in range(chaos3d_sandbox_encounter_nodes.size()):
		var node := chaos3d_sandbox_encounter_nodes[index]
		if index >= node_count:
			node.visible = false
			continue
		var component := str(node.get_meta("encounter_component", "anchor"))
		var seed: int = int(node.get_meta("encounter_seed", index))
		node.visible = true
		node.position = _chaos3d_sandbox_encounter_position(profile, component, index)
		node.scale = _chaos3d_sandbox_encounter_scale(family, component, index, intensity, pulse, live_boost, boss_phase)
		node.rotation_degrees = _chaos3d_sandbox_encounter_rotation(profile, component, seed, index, pulse, live_boost)
		var color := _chaos3d_sandbox_encounter_color(profile, component, index, accent, trim, palette)
		node.material_override = _chaos3d_material(
			"sandbox_encounter_%s_%s_%s" % [family, component, index % 10],
			color,
			0.36,
			_chaos3d_sandbox_encounter_emission(family, component, pulse, live_boost, boss_phase)
		)


func _chaos3d_sandbox_encounter_position(profile: Dictionary, component: String, index: int) -> Vector3:
	var family := str(profile.get("family", "raid_van_corridor"))
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_CHAOS3D_SANDBOX_ENCOUNTER_NODES)))
	var seed: int = int(profile.get("seed", 0))
	var anchor: Vector2 = profile.get("anchor", ARENA_RECT.get_center())
	var slot := index % 9
	var cluster: int = int(index / 9)
	var cluster_count: int = maxi(1, int((node_count + 8) / 9))
	var lane_ratio := float(cluster) / maxf(float(maxi(cluster_count - 1, 1)), 1.0)
	var base := Vector3.ZERO
	match family:
		"combo_ring_party":
			var combo_angle := TAU * float(index) / maxf(float(node_count), 1.0) + mission_time * 0.26
			var combo_radius := 0.96 + float(slot % 5) * 0.26 + float(combo_count % 5) * 0.04
			base = _arena_to_3d(anchor, 0.18) + Vector3(cos(combo_angle) * combo_radius, 0.0, sin(combo_angle) * combo_radius)
		"hazard_pylon_field":
			var col := slot % 3
			var row := int(slot / 3)
			var pylon_x := anchor.x + (float(col) - 1.0) * (118.0 + float(cluster % 3) * 16.0)
			var pylon_y := anchor.y + (float(row) - 1.0) * (42.0 + float(cluster % 2) * 12.0)
			base = _arena_to_3d(Vector2(clampf(pylon_x, ARENA_RECT.position.x + 38.0, ARENA_RECT.end.x - 38.0), clampf(pylon_y, ARENA_RECT.position.y + 20.0, ARENA_RECT.end.y - 20.0)), 0.18)
		"escape_funnel":
			var y_ratio := float(slot) / 8.0
			var funnel_x := lerpf(ARENA_RECT.position.x + 160.0, EXIT_RECT.position.x - 36.0, lane_ratio)
			var spread := (1.0 - lane_ratio) * 112.0
			var funnel_y := anchor.y + (y_ratio - 0.5) * spread + sin(mission_time * 1.1 + float(seed + index)) * 5.0
			base = _arena_to_3d(Vector2(funnel_x, clampf(funnel_y, ARENA_RECT.position.y + 18.0, ARENA_RECT.end.y - 18.0)), 0.22)
		"boss_spotlight_cage":
			var boss_angle := TAU * float(index) / maxf(float(node_count), 1.0) + mission_time * 0.18
			var cage_radius := 1.18 + float(slot % 4) * 0.22 + float(int(profile.get("boss_phase", 0))) * 0.10
			base = _arena_to_3d(anchor, 0.28) + Vector3(cos(boss_angle) * cage_radius, 0.0, sin(boss_angle) * cage_radius)
		"crowd_swarm_wave":
			var side := -1.0 if slot % 2 == 0 else 1.0
			var wave_y := lerpf(ARENA_RECT.position.y + 18.0, ARENA_RECT.end.y - 18.0, fposmod(lane_ratio + float(slot % 4) * 0.09 + mission_time * 0.025, 1.0))
			var wave_x := ARENA_RECT.get_center().x + side * (ARENA_RECT.size.x * 0.45 - float(cluster % 4) * 18.0)
			base = _arena_to_3d(Vector2(wave_x, wave_y), 0.34)
		_:
			var corridor_x := lerpf(ARENA_RECT.position.x + 74.0, ARENA_RECT.end.x - 74.0, lane_ratio)
			var corridor_y := ARENA_RECT.get_center().y + (float(slot % 3) - 1.0) * 78.0 + sin(float(seed + index) * 0.21 + mission_time) * 9.0
			base = _arena_to_3d(Vector2(corridor_x, clampf(corridor_y, ARENA_RECT.position.y + 26.0, ARENA_RECT.end.y - 26.0)), 0.20)
	return _chaos3d_sandbox_encounter_component_position(base, component, slot, profile)


func _chaos3d_sandbox_encounter_component_position(base: Vector3, component: String, slot: int, profile: Dictionary) -> Vector3:
	var live_pressure := float(int(profile.get("live_pressure", 0)))
	match component:
		"rail":
			return base + Vector3(0.0, 0.18 + live_pressure * 0.003, 0.0)
		"marker":
			return base + Vector3(0.0, 0.58 + sin(mission_time * 2.3 + float(slot)) * 0.07, 0.0)
		"arrow":
			return base + Vector3(0.0, 0.24, 0.0)
		"crowd":
			return base + Vector3(0.0, 0.56 + float(slot % 3) * 0.06, 0.0)
		"spotlight":
			return base + Vector3(0.0, 1.34 + sin(mission_time * 1.8 + float(slot)) * 0.10, 0.0)
		"shield":
			return base + Vector3(0.0, 0.08, 0.0)
		"spark":
			return base + Vector3(sin(mission_time * 3.4 + float(slot)) * 0.18, 0.92 + float(slot % 2) * 0.14, cos(mission_time * 2.5 + float(slot)) * 0.16)
		"banner":
			return base + Vector3(0.0, 1.02 + float(slot % 2) * 0.10, 0.0)
		_:
			return base


func _chaos3d_sandbox_encounter_scale(family: String, component: String, index: int, intensity: int, pulse: float, live_boost: float, boss_phase: float) -> Vector3:
	var energy := 1.0 + float(intensity) * 0.04 + live_boost * 0.16 + boss_phase * 0.06
	match component:
		"anchor":
			return Vector3(0.52 + live_boost * 0.10, 0.12, 0.52 + pulse * 0.10) * energy
		"rail":
			return Vector3(0.72 + live_boost * 0.14, 1.22 + float(index % 4) * 0.18, 0.72 + live_boost * 0.14)
		"marker":
			return Vector3.ONE * (0.40 + pulse * 0.12 + live_boost * 0.16)
		"arrow":
			return Vector3(0.48 + pulse * 0.10, 0.14, 0.92 + live_boost * 0.22) * energy
		"crowd":
			return Vector3(0.42 + live_boost * 0.08, 0.74 + pulse * 0.12, 0.26 + float(index % 3) * 0.05)
		"spotlight":
			return Vector3(0.34 + live_boost * 0.08, 1.32 + pulse * 0.30 + boss_phase * 0.22, 0.34 + live_boost * 0.08)
		"shield":
			return Vector3(0.64 + pulse * 0.10 + live_boost * 0.20, 1.0, 0.64 + pulse * 0.10 + live_boost * 0.20)
		"spark":
			return Vector3.ONE * (0.34 + pulse * 0.14 + live_boost * 0.18)
		"banner":
			return Vector3(0.86 + live_boost * 0.18, 0.34 + pulse * 0.08, 0.10)
		_:
			return Vector3.ONE


func _chaos3d_sandbox_encounter_rotation(profile: Dictionary, component: String, seed: int, index: int, pulse: float, live_boost: float) -> Vector3:
	var family := str(profile.get("family", "raid_van_corridor"))
	var yaw := float((seed + index * 23) % 360)
	match family:
		"escape_funnel":
			yaw = 86.0 + sin(mission_time * 1.2 + float(index)) * 8.0
		"combo_ring_party", "boss_spotlight_cage":
			yaw += mission_time * (12.0 + live_boost * 18.0)
		"crowd_swarm_wave":
			yaw = 0.0 if index % 2 == 0 else 180.0
		"hazard_pylon_field":
			yaw += mission_time * (18.0 + live_boost * 22.0)
		_:
			yaw = 90.0 + sin(mission_time * 1.0 + float(seed)) * 5.0
	match component:
		"rail":
			return Vector3(90.0, yaw, sin(mission_time * 1.4 + float(seed)) * 6.0)
		"spotlight":
			return Vector3(18.0 + pulse * 14.0, yaw, sin(mission_time * 1.8 + float(index)) * 12.0)
		"shield":
			return Vector3(0.0, yaw + mission_time * (18.0 + live_boost * 28.0), 0.0)
		"marker", "spark":
			return Vector3(mission_time * 30.0 + float(seed), yaw, sin(mission_time * 3.0 + float(index)) * 16.0)
		"arrow", "banner":
			return Vector3(0.0, yaw, sin(mission_time * 2.0 + float(seed)) * (4.0 + live_boost * 6.0))
		_:
			return Vector3(0.0, yaw, 0.0)


func _chaos3d_sandbox_encounter_color(profile: Dictionary, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var family := str(profile.get("family", "raid_van_corridor"))
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	var floor_base: Color = palette.get("floor", Color("18202d"))
	match family:
		"combo_ring_party":
			return Color("ffc857").lerp(accent, 0.24 + float(index % 4) * 0.06)
		"hazard_pylon_field":
			return _hazard_color_3d(str(profile.get("hazard_type", "none"))).lerp(trim, 0.20 + float(index % 4) * 0.06)
		"escape_funnel":
			return Color("57e3ff").lerp(Color("b8ff65"), 0.22 + float(index % 3) * 0.08)
		"boss_spotlight_cage":
			return Color("ff5fd2").lerp(Color("ff6b57"), 0.18 + float(index % 4) * 0.07)
		"crowd_swarm_wave":
			return horizon.lerp(Color("f5f7fc"), 0.16 + float(index % 4) * 0.06) if component in ["crowd", "banner"] else trim
		_:
			return floor_base.lerp(accent, 0.32 + float(index % 4) * 0.06) if component in ["anchor", "rail"] else trim


func _chaos3d_sandbox_encounter_emission(family: String, component: String, pulse: float, live_boost: float, boss_phase: float) -> float:
	var base := 0.16 + live_boost * 0.20 + pulse * 0.10
	if component in ["marker", "spark", "spotlight", "banner"]:
		base += 0.26
	if component in ["shield", "rail"]:
		base += 0.10 + live_boost * 0.12
	if family in ["boss_spotlight_cage", "escape_funnel", "hazard_pylon_field"]:
		base += 0.14 + boss_phase * 0.07
	return base


func _chaos3d_sandbox_traversal_profile(stage: Dictionary) -> Dictionary:
	var mission_type: String = _mission_type_from(stage)
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var map_id: int = int(stage.get("map_id", 1))
	var family := _chaos3d_sandbox_traversal_family_for_stage(stage)
	var live_pressure := clampi(_active_prop_count() + _active_npc_count() + _active_hazard_count() + combo_count + destroyed_props + defeated_npcs, 0, 34)
	var boss_phase := _current_boss_phase_level()
	var mission_bonus := 4
	match mission_type:
		"escape":
			mission_bonus = 12
		"boss":
			mission_bonus = 11
		"combo":
			mission_bonus = 10
		"survive":
			mission_bonus = 9
		"brawl":
			mission_bonus = 8
		"destruction":
			mission_bonus = 7
	var hazard_bonus := 5 if hazard_type != "none" else 0
	var node_count: int = clampi(
		MIN_CHAOS3D_SANDBOX_TRAVERSAL_NODES + intensity * 3 + mission_bonus + hazard_bonus + boss_phase * 2 + int(live_pressure / 5),
		MIN_CHAOS3D_SANDBOX_TRAVERSAL_NODES,
		MAX_CHAOS3D_SANDBOX_TRAVERSAL_NODES
	)
	var anchor := ARENA_RECT.get_center()
	match family:
		"zipline_escape_path":
			anchor = EXIT_RECT.get_center()
		"boss_balcony_ring":
			if _boss_position() != Vector2.ZERO:
				anchor = _boss_position()
		"combo_stair_spiral":
			anchor = player_pos.lerp(ARENA_RECT.get_center(), 0.22)
		"overpass_jump_route":
			anchor = ARENA_RECT.get_center()
		"alley_wallrun_lane":
			anchor = Vector2(ARENA_RECT.position.x + 70.0, ARENA_RECT.get_center().y)
		_:
			anchor = ARENA_RECT.get_center()
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var style_hash: int = abs(str(stage.get("setpiece_style", "")).hash())
	return {
		"family": family,
		"mission_type": mission_type,
		"hazard_type": hazard_type,
		"intensity": intensity,
		"map_id": map_id,
		"node_count": node_count,
		"seed": hook_hash + style_hash + int(stage.get("stage_id", 1)) * 43 + map_id * 89,
		"anchor": anchor,
		"live_pressure": live_pressure,
		"boss_phase": boss_phase,
		"escape_focus": family == "zipline_escape_path",
		"boss_focus": family == "boss_balcony_ring",
		"combo_focus": family == "combo_stair_spiral",
		"hazard_focus": family == "overpass_jump_route" or hazard_type != "none",
		"wallrun_focus": family == "alley_wallrun_lane",
		"ramp_focus": family == "rooftop_ramp_chain",
	}


func _chaos3d_sandbox_traversal_family_for_stage(stage: Dictionary) -> String:
	var mission_type: String = _mission_type_from(stage)
	match mission_type:
		"escape":
			return "zipline_escape_path"
		"boss":
			return "boss_balcony_ring"
		"combo":
			return "combo_stair_spiral"
		"survive":
			return "overpass_jump_route"
		"brawl":
			return "alley_wallrun_lane"
		"destruction":
			return "rooftop_ramp_chain"
		_:
			if str(stage.get("hazard_type", "none")) != "none":
				return "overpass_jump_route"
			var map_id: int = int(stage.get("map_id", 1))
			var family_index := ((map_id - 1) % CHAOS3D_SANDBOX_TRAVERSAL_FAMILIES.size() + CHAOS3D_SANDBOX_TRAVERSAL_FAMILIES.size()) % CHAOS3D_SANDBOX_TRAVERSAL_FAMILIES.size()
			return str(CHAOS3D_SANDBOX_TRAVERSAL_FAMILIES[family_index])


func _sync_chaos3d_sandbox_traversal_routes(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		return
	var profile := _chaos3d_sandbox_traversal_profile(stage)
	var node_count: int = clampi(int(profile.get("node_count", MIN_CHAOS3D_SANDBOX_TRAVERSAL_NODES)), 0, chaos3d_sandbox_traversal_nodes.size())
	var family := str(profile.get("family", "rooftop_ramp_chain"))
	var intensity: int = int(profile.get("intensity", 3))
	var live_pressure := float(int(profile.get("live_pressure", 0)))
	var boss_phase := float(int(profile.get("boss_phase", 0)))
	var live_boost := clampf((live_pressure + float(combo_count) * 0.8 + float(destroyed_props + defeated_npcs) * 0.5 + boss_phase * 2.2) / 34.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(mission_time * (1.55 + float(intensity) * 0.08) + float(combo_count) * 0.28 + boss_phase * 0.33)
	for index in range(chaos3d_sandbox_traversal_nodes.size()):
		var node := chaos3d_sandbox_traversal_nodes[index]
		if index >= node_count:
			node.visible = false
			continue
		var component := str(node.get_meta("traversal_component", "platform"))
		var seed: int = int(node.get_meta("traversal_seed", index))
		node.visible = true
		node.position = _chaos3d_sandbox_traversal_position(profile, component, index)
		node.scale = _chaos3d_sandbox_traversal_scale(family, component, index, intensity, pulse, live_boost, boss_phase)
		node.rotation_degrees = _chaos3d_sandbox_traversal_rotation(profile, component, seed, index, pulse, live_boost)
		var color := _chaos3d_sandbox_traversal_color(profile, component, index, accent, trim, palette)
		node.material_override = _chaos3d_material(
			"sandbox_traversal_%s_%s_%s" % [family, component, index % 10],
			color,
			0.38,
			_chaos3d_sandbox_traversal_emission(family, component, pulse, live_boost, boss_phase)
		)


func _sync_chaos3d_traversal_audio_pulses(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		for node in chaos3d_traversal_audio_pulse_nodes:
			node.visible = false
		return
	var profile: Dictionary = _chaos3d_sandbox_traversal_profile(stage)
	var pulse_count: int = _chaos3d_traversal_audio_pulse_count(stage, profile)
	var family := str(profile.get("family", "rooftop_ramp_chain"))
	var intensity: int = clampi(int(profile.get("intensity", 3)), 1, 8)
	var cue := str(stage.get("stage_start_stinger", ""))
	var pattern := str(stage.get("audio_pattern_id", ""))
	var cue_boost: float = 1.0 if cue == "chaos_traversal" or pattern == "traversal_swoosh" else 0.42
	var live_pressure: float = float(int(profile.get("live_pressure", 0)))
	var pulse_phase: float = mission_time * (2.1 + float(intensity) * 0.08) + float(combo_count) * 0.19
	for index in range(chaos3d_traversal_audio_pulse_nodes.size()):
		var node := chaos3d_traversal_audio_pulse_nodes[index]
		if index >= pulse_count:
			node.visible = false
			continue
		var component := str(node.get_meta("audio_component", "wave"))
		var seed: int = int(node.get_meta("audio_seed", index))
		var route_component: String = "spark" if component in ["spark", "beacon"] else "checkpoint"
		var base: Vector3 = _chaos3d_sandbox_traversal_position(profile, route_component, index)
		var drift := Vector3(sin(pulse_phase + float(seed)) * 0.16, 0.18 + float(index % 5) * 0.045, cos(pulse_phase * 0.74 + float(seed)) * 0.12)
		node.visible = true
		node.position = base + drift
		node.scale = _chaos3d_traversal_audio_pulse_scale(component, index, intensity, cue_boost, live_pressure)
		node.rotation_degrees = _chaos3d_traversal_audio_pulse_rotation(family, component, seed, pulse_phase)
		var color := _chaos3d_traversal_audio_pulse_color(family, component, index, accent, trim, palette)
		node.material_override = _chaos3d_material(
			"traversal_audio_%s_%s_%s" % [family, component, index % 8],
			color,
			0.26,
			0.28 + cue_boost * 0.34 + float(intensity) * 0.025 + clampf(live_pressure / 32.0, 0.0, 0.22)
		)


func _chaos3d_traversal_audio_pulse_count(stage: Dictionary, profile: Dictionary) -> int:
	var cue := str(stage.get("stage_start_stinger", ""))
	var pattern := str(stage.get("audio_pattern_id", ""))
	var cue_bonus := 8 if cue == "chaos_traversal" or pattern == "traversal_swoosh" else 2
	var intensity := clampi(int(profile.get("intensity", 3)), 1, 8)
	var live_pressure := int(profile.get("live_pressure", 0))
	var traversal_nodes := int(profile.get("node_count", MIN_CHAOS3D_SANDBOX_TRAVERSAL_NODES))
	return clampi(MIN_CHAOS3D_TRAVERSAL_AUDIO_PULSES + cue_bonus + intensity + int(traversal_nodes / 9) + int(live_pressure / 7), MIN_CHAOS3D_TRAVERSAL_AUDIO_PULSES, MAX_CHAOS3D_TRAVERSAL_AUDIO_PULSES)


func _chaos3d_traversal_audio_pulse_scale(component: String, index: int, intensity: int, cue_boost: float, live_pressure: float) -> Vector3:
	var pulse := 0.5 + 0.5 * sin(mission_time * (2.4 + float(index % 3) * 0.16) + float(index))
	var energy := 1.0 + cue_boost * 0.18 + float(intensity) * 0.025 + clampf(live_pressure / 40.0, 0.0, 0.18)
	match component:
		"wave", "beacon":
			return Vector3.ONE * (0.40 + pulse * 0.18 + cue_boost * 0.08) * energy
		"speaker":
			return Vector3(0.22, 0.42 + pulse * 0.10, 0.18) * energy
		"meter":
			return Vector3(0.16, 0.22 + float(index % 5) * 0.06 + pulse * 0.10, 0.10) * energy
		"spark":
			return Vector3.ONE * (0.20 + pulse * 0.10 + cue_boost * 0.05) * energy
		"trail":
			return Vector3(0.20, 0.86 + pulse * 0.34 + cue_boost * 0.22, 0.20) * energy
		_:
			return Vector3.ONE * 0.26 * energy


func _chaos3d_traversal_audio_pulse_rotation(family: String, component: String, seed: int, pulse_phase: float) -> Vector3:
	var yaw := float((seed * 23) % 360) + mission_time * (10.0 if family in ["zipline_escape_path", "combo_stair_spiral"] else 4.0)
	match component:
		"wave", "beacon":
			return Vector3(90.0, yaw, pulse_phase * 8.0 + float(seed))
		"trail":
			return Vector3(90.0, yaw + 24.0 * sin(pulse_phase + float(seed)), 0.0)
		"speaker", "meter":
			return Vector3(0.0, yaw, sin(pulse_phase + float(seed)) * 8.0)
		_:
			return Vector3(pulse_phase * 18.0 + float(seed), yaw, 0.0)


func _chaos3d_traversal_audio_pulse_color(family: String, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	match family:
		"zipline_escape_path":
			return Color("57e3ff").lerp(Color("b8ff65"), 0.28 + float(index % 3) * 0.08)
		"boss_balcony_ring":
			return Color("ff5fd2").lerp(Color("ff6b57"), 0.22 + float(index % 4) * 0.06)
		"combo_stair_spiral":
			return Color("ffc857").lerp(trim, 0.22 + float(index % 4) * 0.05)
		"alley_wallrun_lane":
			return horizon.lerp(Color("f5f7fc"), 0.18 + float(index % 4) * 0.05)
		_:
			return accent if component in ["wave", "speaker", "beacon"] else trim


func _chaos3d_sandbox_traversal_position(profile: Dictionary, component: String, index: int) -> Vector3:
	var family := str(profile.get("family", "rooftop_ramp_chain"))
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_CHAOS3D_SANDBOX_TRAVERSAL_NODES)))
	var seed: int = int(profile.get("seed", 0))
	var anchor: Vector2 = profile.get("anchor", ARENA_RECT.get_center())
	var slot := index % 10
	var cluster: int = int(index / 10)
	var cluster_count: int = maxi(1, int((node_count + 9) / 10))
	var route_ratio := float(cluster) / maxf(float(maxi(cluster_count - 1, 1)), 1.0)
	var base := Vector3.ZERO
	match family:
		"zipline_escape_path":
			var zip_x := lerpf(player_pos.x, EXIT_RECT.get_center().x, route_ratio)
			var zip_y := lerpf(player_pos.y, anchor.y, route_ratio) + (float(slot % 3) - 1.0) * 18.0
			base = _arena_to_3d(Vector2(clampf(zip_x, ARENA_RECT.position.x + 40.0, ARENA_RECT.end.x - 20.0), clampf(zip_y, ARENA_RECT.position.y + 20.0, ARENA_RECT.end.y - 20.0)), 1.30 + route_ratio * 0.70)
		"boss_balcony_ring":
			var angle := TAU * float(index) / maxf(float(node_count), 1.0) + mission_time * 0.16
			var radius := 1.55 + float(slot % 4) * 0.18 + float(int(profile.get("boss_phase", 0))) * 0.10
			base = _arena_to_3d(anchor, 1.18 + float(slot % 3) * 0.18) + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		"combo_stair_spiral":
			var spiral_angle := route_ratio * TAU * 1.65 + float(slot) * 0.42 + mission_time * 0.18
			var spiral_radius := 0.82 + float(slot % 4) * 0.18
			base = _arena_to_3d(anchor, 0.42 + route_ratio * 1.62) + Vector3(cos(spiral_angle) * spiral_radius, 0.0, sin(spiral_angle) * spiral_radius)
		"overpass_jump_route":
			var jump_x := lerpf(ARENA_RECT.position.x + 96.0, ARENA_RECT.end.x - 96.0, route_ratio)
			var jump_y := ARENA_RECT.get_center().y + (float(slot % 4) - 1.5) * 42.0 + sin(float(seed + index) * 0.18 + mission_time) * 8.0
			base = _arena_to_3d(Vector2(jump_x, clampf(jump_y, ARENA_RECT.position.y + 22.0, ARENA_RECT.end.y - 22.0)), 0.72 + float(slot % 4) * 0.22)
		"alley_wallrun_lane":
			var side := -1.0 if slot % 2 == 0 else 1.0
			var wall_y := lerpf(ARENA_RECT.position.y + 24.0, ARENA_RECT.end.y - 24.0, fposmod(route_ratio + float(slot % 5) * 0.05, 1.0))
			var wall_x := ARENA_RECT.get_center().x + side * (ARENA_RECT.size.x * 0.45 - float(cluster % 3) * 14.0)
			base = _arena_to_3d(Vector2(wall_x, wall_y), 0.76 + float(slot % 3) * 0.24)
		_:
			var ramp_x := lerpf(ARENA_RECT.position.x + 80.0, ARENA_RECT.end.x - 80.0, route_ratio)
			var ramp_y := ARENA_RECT.get_center().y + (float(slot % 3) - 1.0) * 72.0 + sin(float(seed + index) * 0.22 + mission_time) * 9.0
			base = _arena_to_3d(Vector2(ramp_x, clampf(ramp_y, ARENA_RECT.position.y + 28.0, ARENA_RECT.end.y - 28.0)), 0.38 + float(slot % 5) * 0.18)
	return _chaos3d_sandbox_traversal_component_position(base, component, slot, profile)


func _chaos3d_sandbox_traversal_component_position(base: Vector3, component: String, slot: int, profile: Dictionary) -> Vector3:
	match component:
		"platform":
			return base
		"rail":
			return base + Vector3(0.0, 0.18, 0.0)
		"arrow":
			return base + Vector3(0.0, 0.24, 0.0)
		"ladder":
			return base + Vector3(0.0, 0.52 + float(slot % 3) * 0.10, 0.0)
		"zipline":
			return base + Vector3(0.0, 0.74 + sin(mission_time * 1.8 + float(slot)) * 0.05, 0.0)
		"checkpoint":
			return base + Vector3(0.0, 0.62 + sin(mission_time * 2.2 + float(slot)) * 0.07, 0.0)
		"flag":
			return base + Vector3(0.0, 0.86 + float(slot % 2) * 0.12, 0.0)
		"spark":
			return base + Vector3(sin(mission_time * 3.0 + float(slot)) * 0.14, 0.90, cos(mission_time * 2.4 + float(slot)) * 0.12)
		"wall_panel":
			return base + Vector3(0.0, 0.36, 0.0)
		_:
			return base + Vector3(0.0, 0.08, 0.0)


func _chaos3d_sandbox_traversal_scale(family: String, component: String, index: int, intensity: int, pulse: float, live_boost: float, boss_phase: float) -> Vector3:
	var energy := 1.0 + float(intensity) * 0.035 + live_boost * 0.14 + boss_phase * 0.04
	match component:
		"platform":
			return Vector3(0.92 + live_boost * 0.16, 0.12, 0.48 + float(index % 3) * 0.08) * energy
		"rail":
			return Vector3(0.46, 1.14 + float(index % 4) * 0.18, 0.46)
		"arrow":
			return Vector3(0.42 + pulse * 0.08, 0.12, 0.86 + live_boost * 0.18) * energy
		"ladder":
			return Vector3(0.34, 1.08 + float(index % 5) * 0.16, 0.34)
		"zipline":
			return Vector3(0.32, 1.65 + live_boost * 0.40, 0.32)
		"checkpoint":
			return Vector3.ONE * (0.34 + pulse * 0.10 + live_boost * 0.12)
		"flag":
			return Vector3(0.66 + live_boost * 0.12, 0.32 + pulse * 0.08, 0.10)
		"spark":
			return Vector3.ONE * (0.30 + pulse * 0.14 + live_boost * 0.16)
		"wall_panel":
			return Vector3(0.12, 0.74 + live_boost * 0.22, 0.86 + pulse * 0.12)
		_:
			return Vector3(0.72, 0.08, 0.72)


func _chaos3d_sandbox_traversal_rotation(profile: Dictionary, component: String, seed: int, index: int, pulse: float, live_boost: float) -> Vector3:
	var family := str(profile.get("family", "rooftop_ramp_chain"))
	var yaw := float((seed + index * 19) % 360)
	match family:
		"zipline_escape_path":
			yaw = 78.0 + sin(mission_time * 1.2 + float(index)) * 7.0
		"boss_balcony_ring", "combo_stair_spiral":
			yaw += mission_time * (10.0 + live_boost * 20.0)
		"alley_wallrun_lane":
			yaw = 0.0 if index % 2 == 0 else 180.0
		"overpass_jump_route":
			yaw = 92.0 + sin(mission_time + float(seed)) * 6.0
		_:
			yaw = 64.0 + sin(mission_time * 1.1 + float(seed)) * 8.0
	match component:
		"rail", "zipline", "ladder":
			return Vector3(90.0, yaw, sin(mission_time * 1.3 + float(seed)) * 5.0)
		"arrow", "flag", "wall_panel":
			return Vector3(0.0, yaw, sin(mission_time * 1.8 + float(seed)) * (4.0 + live_boost * 5.0))
		"checkpoint", "spark":
			return Vector3(mission_time * 26.0 + float(seed), yaw, sin(mission_time * 2.6 + float(index)) * 14.0)
		"platform":
			return Vector3(0.0, yaw, 5.0 if family == "rooftop_ramp_chain" else 0.0)
		_:
			return Vector3(0.0, yaw, 0.0)


func _chaos3d_sandbox_traversal_color(profile: Dictionary, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var family := str(profile.get("family", "rooftop_ramp_chain"))
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	var floor_base: Color = palette.get("floor", Color("18202d"))
	match family:
		"zipline_escape_path":
			return Color("57e3ff").lerp(Color("b8ff65"), 0.20 + float(index % 4) * 0.06)
		"boss_balcony_ring":
			return Color("ff5fd2").lerp(Color("ff6b57"), 0.18 + float(index % 4) * 0.07)
		"combo_stair_spiral":
			return Color("ffc857").lerp(accent, 0.18 + float(index % 4) * 0.06)
		"overpass_jump_route":
			return _hazard_color_3d(str(profile.get("hazard_type", "none"))).lerp(trim, 0.18 + float(index % 3) * 0.06)
		"alley_wallrun_lane":
			return horizon.lerp(Color("f5f7fc"), 0.12 + float(index % 4) * 0.06) if component in ["flag", "wall_panel"] else trim
		_:
			return floor_base.lerp(accent, 0.30 + float(index % 4) * 0.06) if component in ["platform", "rail"] else trim


func _chaos3d_sandbox_traversal_emission(family: String, component: String, pulse: float, live_boost: float, boss_phase: float) -> float:
	var base := 0.14 + live_boost * 0.18 + pulse * 0.09
	if component in ["arrow", "checkpoint", "spark", "flag"]:
		base += 0.24
	if component in ["zipline", "rail", "ladder"]:
		base += 0.12 + live_boost * 0.10
	if family in ["zipline_escape_path", "boss_balcony_ring", "combo_stair_spiral"]:
		base += 0.12 + boss_phase * 0.06
	return base


func _visible_chaos3d_sandbox_traversal_count() -> int:
	var count := 0
	for node in chaos3d_sandbox_traversal_nodes:
		var traversal_node: MeshInstance3D = node
		if traversal_node.visible:
			count += 1
	return count


func _visible_chaos3d_traversal_audio_pulse_count() -> int:
	var count := 0
	for node in chaos3d_traversal_audio_pulse_nodes:
		var pulse_node: MeshInstance3D = node
		if pulse_node.visible:
			count += 1
	return count


func _chaos3d_objective_beacon_profile(stage: Dictionary) -> Dictionary:
	var mission_type: String = _mission_type_from(stage)
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var map_id: int = int(stage.get("map_id", 1))
	var family := _chaos3d_objective_beacon_family_for_stage(stage)
	var progress_ratio := _chaos3d_objective_progress_ratio(stage)
	var live_pressure := clampi(_active_prop_count() + _active_npc_count() + _active_hazard_count() + destroyed_props + defeated_npcs + combo_count, 0, 42)
	var boss_phase := _current_boss_phase_level()
	var momentum_level := _chaos3d_objective_momentum_level(progress_ratio, live_pressure, boss_phase)
	var next_milestone := _chaos3d_objective_next_milestone(progress_ratio)
	var mission_bonus := 3
	match mission_type:
		"boss":
			mission_bonus = 12
		"escape":
			mission_bonus = 11
		"combo":
			mission_bonus = 10
		"survive":
			mission_bonus = 9
		"brawl":
			mission_bonus = 8
		"destruction":
			mission_bonus = 7
	var node_count: int = clampi(
		MIN_CHAOS3D_OBJECTIVE_BEACONS + intensity * 3 + mission_bonus + int(live_pressure / 5) + int(round(progress_ratio * 7.0)) + boss_phase * 2,
		MIN_CHAOS3D_OBJECTIVE_BEACONS,
		MAX_CHAOS3D_OBJECTIVE_BEACONS
	)
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var objective_anchor := _chaos3d_objective_anchor(stage, family)
	return {
		"family": family,
		"mission_type": mission_type,
		"hazard_type": hazard_type,
		"intensity": intensity,
		"map_id": map_id,
			"node_count": node_count,
			"seed": hook_hash + int(stage.get("stage_id", 1)) * 47 + map_id * 113,
			"anchor": objective_anchor,
			"progress": progress_ratio,
			"momentum_level": momentum_level,
			"next_milestone": next_milestone,
			"live_pressure": live_pressure,
			"boss_phase": boss_phase,
		}


func _chaos3d_objective_beacon_family_for_stage(stage: Dictionary) -> String:
	match _mission_type_from(stage):
		"brawl":
			return "brawl_focus_lane"
		"combo":
			return "combo_score_spire"
		"survive":
			return "survival_timer_ring"
		"escape":
			return "escape_exit_beam"
		"boss":
			return "boss_health_crown"
		_:
			return "wreck_target_lock"


func _chaos3d_objective_progress_ratio(stage: Dictionary) -> float:
	if mode != "play" and mode != "pause":
		var preview_step: int = ((int(stage.get("stage_id", 1)) % MAP_MISSION_COUNT) + MAP_MISSION_COUNT) % MAP_MISSION_COUNT
		return clampf(0.18 + float(preview_step) / float(MAP_MISSION_COUNT) * 0.64, 0.18, 0.82)
	match _mission_type_from(stage):
		"destruction":
			return clampf(float(destroyed_props) / float(max(1, int(stage.get("destruction_target", 1)))), 0.0, 1.0)
		"brawl":
			return clampf(float(defeated_npcs) / float(max(1, int(stage.get("brawl_target", 1)))), 0.0, 1.0)
		"combo":
			return clampf(float(chaos_score) / float(max(1, int(stage.get("chaos_target", 1)))), 0.0, 1.0)
		"survive":
			return clampf(mission_time / maxf(float(stage.get("survive_seconds", 20)), 1.0), 0.0, 1.0)
		"escape":
			return clampf(float(chaos_score) / float(max(1, int(stage.get("escape_threshold", 1)))), 0.0, 1.0)
		"boss":
			var max_health: int = max(1, int(stage.get("boss_health", 1)))
			return clampf(1.0 - float(_boss_health()) / float(max_health), 0.0, 1.0)
		_:
			return 0.0


func _chaos3d_objective_momentum_level(progress_ratio: float, live_pressure: int, boss_phase: int) -> int:
	return clampi(1 + int(floor(clampf(progress_ratio, 0.0, 1.0) * 4.0)) + int(live_pressure / 14) + boss_phase, 1, 8)


func _chaos3d_objective_next_milestone(progress_ratio: float) -> float:
	var clamped := clampf(progress_ratio, 0.0, 1.0)
	if clamped >= 0.75:
		return 1.0
	if clamped >= 0.50:
		return 0.75
	if clamped >= 0.25:
		return 0.50
	return 0.25


func _chaos3d_current_objective_momentum_level() -> int:
	if active_stage.is_empty():
		return 0
	var progress_ratio := _chaos3d_objective_progress_ratio(active_stage)
	var live_pressure := clampi(_active_prop_count() + _active_npc_count() + _active_hazard_count() + destroyed_props + defeated_npcs + combo_count, 0, 42)
	return _chaos3d_objective_momentum_level(progress_ratio, live_pressure, _current_boss_phase_level())


func _chaos3d_objective_anchor(stage: Dictionary, family: String) -> Vector2:
	match family:
		"escape_exit_beam":
			return EXIT_RECT.get_center()
		"boss_health_crown":
			return _boss_position()
		"combo_score_spire":
			return player_pos.lerp(ARENA_RECT.get_center(), 0.24)
		"brawl_focus_lane":
			for npc in npcs:
				var npc_dict: Dictionary = npc
				if bool(npc_dict.get("active", false)):
					return npc_dict.get("pos", ARENA_RECT.get_center())
			return ARENA_RECT.get_center()
		"survival_timer_ring":
			if not hazards.is_empty():
				var hazard: Dictionary = hazards[0]
				if bool(hazard.get("active", true)):
					return _hazard_center_2d(hazard)
			return ARENA_RECT.get_center()
		_:
			for prop in props:
				var prop_dict: Dictionary = prop
				if bool(prop_dict.get("active", false)) and not bool(prop_dict.get("carried", false)):
					return prop_dict.get("pos", ARENA_RECT.get_center())
			return ARENA_RECT.get_center()


func _sync_chaos3d_objective_beacons(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		for node in chaos3d_objective_beacon_nodes:
			node.visible = false
		return
	var profile := _chaos3d_objective_beacon_profile(stage)
	var node_count: int = clampi(int(profile.get("node_count", MIN_CHAOS3D_OBJECTIVE_BEACONS)), 0, chaos3d_objective_beacon_nodes.size())
	var family := str(profile.get("family", "wreck_target_lock"))
	var intensity: int = int(profile.get("intensity", 3))
	var progress_ratio := clampf(float(profile.get("progress", 0.0)), 0.0, 1.0)
	var momentum_level: int = int(profile.get("momentum_level", 1))
	var next_milestone := clampf(float(profile.get("next_milestone", 0.25)), 0.25, 1.0)
	var live_pressure := float(int(profile.get("live_pressure", 0)))
	var boss_phase := float(int(profile.get("boss_phase", 0)))
	var live_boost := clampf((live_pressure + float(combo_count) * 0.8 + progress_ratio * 12.0 + boss_phase * 3.0 + float(momentum_level) * 1.4) / 42.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(mission_time * (1.95 + float(intensity) * 0.08 + float(momentum_level) * 0.03) + progress_ratio * TAU + boss_phase * 0.45 + next_milestone)
	for index in range(chaos3d_objective_beacon_nodes.size()):
		var node := chaos3d_objective_beacon_nodes[index]
		if index >= node_count:
			node.visible = false
			continue
		var component := str(node.get_meta("objective_component", "base"))
		var seed: int = int(node.get_meta("objective_seed", index))
		node.visible = true
		node.position = _chaos3d_objective_beacon_position(profile, component, index)
		node.scale = _chaos3d_objective_beacon_scale(family, component, index, intensity, progress_ratio, pulse, live_boost, boss_phase, momentum_level, next_milestone)
		node.rotation_degrees = _chaos3d_objective_beacon_rotation(family, component, seed, index, pulse, live_boost, momentum_level)
		var color := _chaos3d_objective_beacon_color(profile, component, index, accent, trim, palette)
		node.material_override = _chaos3d_material(
			"objective_beacon_%s_%s_%s" % [family, component, index % 10],
			color,
			0.34,
			_chaos3d_objective_beacon_emission(family, component, progress_ratio, pulse, live_boost, boss_phase, momentum_level, next_milestone)
		)


func _chaos3d_objective_beacon_position(profile: Dictionary, component: String, index: int) -> Vector3:
	var family := str(profile.get("family", "wreck_target_lock"))
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_CHAOS3D_OBJECTIVE_BEACONS)))
	var seed: int = int(profile.get("seed", 0))
	var anchor: Vector2 = profile.get("anchor", ARENA_RECT.get_center())
	var progress_ratio := clampf(float(profile.get("progress", 0.0)), 0.0, 1.0)
	var momentum_level: int = int(profile.get("momentum_level", 1))
	var next_milestone := clampf(float(profile.get("next_milestone", 0.25)), 0.25, 1.0)
	var slot := index % 8
	var cluster: int = int(index / 8)
	var cluster_count: int = maxi(1, int((node_count + 7) / 8))
	var route_ratio := float(cluster) / maxf(float(maxi(cluster_count - 1, 1)), 1.0)
	var base := Vector3.ZERO
	match family:
		"escape_exit_beam":
			var path_point := player_pos.lerp(EXIT_RECT.get_center(), clampf(route_ratio + next_milestone * 0.08, 0.0, 1.0))
			path_point.y += (float(slot % 3) - 1.0) * 18.0
			base = _arena_to_3d(path_point, 0.26 + route_ratio * 1.18 + float(momentum_level) * 0.06)
		"boss_health_crown":
			var angle := TAU * float(index) / maxf(float(node_count), 1.0) + mission_time * (0.28 + float(momentum_level) * 0.018)
			var radius := 1.02 + float(slot % 4) * 0.20 + float(int(profile.get("boss_phase", 0))) * 0.10 + next_milestone * 0.18
			base = _arena_to_3d(anchor, 1.36 + float(slot % 3) * 0.18 + float(momentum_level) * 0.05) + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		"combo_score_spire":
			var spiral := route_ratio * TAU * 1.55 + float(slot) * 0.48 + mission_time * (0.32 + float(momentum_level) * 0.015)
			base = _arena_to_3d(anchor, 0.30 + progress_ratio * 1.36 + route_ratio * 0.78 + next_milestone * 0.36) + Vector3(cos(spiral) * (0.70 + float(slot % 3) * 0.16), 0.0, sin(spiral) * (0.70 + float(slot % 3) * 0.16))
		"survival_timer_ring":
			var ring_angle := TAU * float(index) / maxf(float(node_count), 1.0) - mission_time * (0.18 + float(momentum_level) * 0.012)
			var ring_radius := 2.05 + float(slot % 3) * 0.18 + next_milestone * 0.22
			base = _arena_to_3d(anchor, 0.20 + float(cluster % 3) * 0.18 + float(momentum_level) * 0.035) + Vector3(cos(ring_angle) * ring_radius, 0.0, sin(ring_angle) * ring_radius)
		"brawl_focus_lane":
			var lane_point := anchor.lerp(player_pos, clampf(route_ratio * (0.78 + next_milestone * 0.10), 0.0, 1.0))
			lane_point += Vector2(sin(float(seed + index) * 0.23) * 28.0, cos(float(seed + slot) * 0.31) * 18.0)
			base = _arena_to_3d(lane_point, 0.36 + float(slot % 3) * 0.18 + float(momentum_level) * 0.04)
		_:
			var target_point := anchor.lerp(ARENA_RECT.get_center(), route_ratio * 0.28)
			target_point += Vector2(cos(float(seed + index) * 0.21) * 42.0, sin(float(seed + slot) * 0.27) * 36.0)
			base = _arena_to_3d(target_point, 0.28 + progress_ratio * 0.52 + float(slot % 3) * 0.16 + next_milestone * 0.18)
	return _chaos3d_objective_component_position(base, component, slot, progress_ratio, momentum_level, next_milestone)


func _chaos3d_objective_component_position(base: Vector3, component: String, slot: int, progress_ratio: float, momentum_level: int, next_milestone: float) -> Vector3:
	var momentum_lift := float(momentum_level) * 0.035 + next_milestone * 0.08
	match component:
		"ring":
			return base + Vector3(0.0, 0.08, 0.0)
		"arrow":
			return base + Vector3(0.0, 0.28 + progress_ratio * 0.12 + momentum_lift, 0.0)
		"meter":
			return base + Vector3(0.0, 0.42 + float(slot % 4) * 0.04 + momentum_lift, 0.0)
		"spark":
			return base + Vector3(sin(mission_time * 3.2 + float(slot)) * (0.14 + next_milestone * 0.08), 0.76 + progress_ratio * 0.28 + momentum_lift, cos(mission_time * 2.4 + float(slot)) * 0.12)
		"crown":
			return base + Vector3(0.0, 0.96 + progress_ratio * 0.30 + momentum_lift, 0.0)
		"deadline":
			return base + Vector3(0.0, 0.18, 0.0)
		"path":
			return base + Vector3(0.0, 0.12 + momentum_lift * 0.45, 0.0)
		_:
			return base


func _chaos3d_objective_beacon_scale(family: String, component: String, index: int, intensity: int, progress_ratio: float, pulse: float, live_boost: float, boss_phase: float, momentum_level: int, next_milestone: float) -> Vector3:
	var energy := 1.0 + float(intensity) * 0.035 + progress_ratio * 0.18 + live_boost * 0.18 + boss_phase * 0.05 + float(momentum_level) * 0.028 + next_milestone * 0.055
	match component:
		"base":
			return Vector3(0.52 + progress_ratio * 0.12 + next_milestone * 0.04, 0.12, 0.52 + float(index % 3) * 0.08) * energy
		"ring", "deadline":
			var radius := 0.46 + pulse * 0.12 + progress_ratio * 0.16 + float(index % 4) * 0.035 + next_milestone * 0.06
			return Vector3(radius, 1.0, radius) * (1.0 + live_boost * 0.16)
		"arrow":
			return Vector3(0.62 + pulse * 0.12, 0.42 + progress_ratio * 0.22 + float(momentum_level) * 0.035, 0.62 + pulse * 0.12) * energy
		"meter":
			return Vector3(0.15, 0.42 + progress_ratio * 0.76 + float(index % 5) * 0.06 + next_milestone * 0.22, 0.15) * energy
		"spark":
			return Vector3.ONE * (0.28 + pulse * 0.14 + progress_ratio * 0.12 + live_boost * 0.08 + float(momentum_level) * 0.018)
		"crown":
			return Vector3.ONE * (0.32 + progress_ratio * 0.18 + boss_phase * 0.05 + pulse * 0.06 + next_milestone * 0.08)
		"path":
			return Vector3(0.28, 0.08, 0.96 + progress_ratio * 0.28 + live_boost * 0.20 + next_milestone * 0.20) * energy
		_:
			return Vector3.ONE * 0.34


func _chaos3d_objective_beacon_rotation(family: String, component: String, seed: int, index: int, pulse: float, live_boost: float, momentum_level: int) -> Vector3:
	var yaw := float((seed * 31 + index * 17) % 360)
	if family in ["boss_health_crown", "combo_score_spire", "survival_timer_ring"]:
		yaw += mission_time * (18.0 + live_boost * 28.0 + float(momentum_level) * 2.4)
	elif family == "escape_exit_beam":
		yaw = 88.0 + sin(mission_time * 1.3 + float(seed)) * (8.0 + float(momentum_level))
	match component:
		"ring", "deadline":
			return Vector3(90.0, yaw, pulse * 18.0 + float(seed))
		"arrow", "crown":
			return Vector3(0.0, yaw, sin(mission_time * 2.0 + float(seed)) * (6.0 + live_boost * 8.0))
		"meter", "path":
			return Vector3(0.0, yaw, sin(mission_time * 1.7 + float(seed)) * 4.0)
		"spark":
			return Vector3(mission_time * 34.0 + float(seed), yaw, sin(mission_time * 2.5 + float(index)) * 16.0)
		_:
			return Vector3(0.0, yaw, 0.0)


func _chaos3d_objective_beacon_color(profile: Dictionary, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var family := str(profile.get("family", "wreck_target_lock"))
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	var momentum_level: int = int(profile.get("momentum_level", 1))
	var momentum_tint := clampf(float(momentum_level) / 9.0, 0.08, 0.86)
	var milestone_tint := clampf(float(profile.get("next_milestone", 0.25)), 0.25, 1.0)
	match family:
		"escape_exit_beam":
			return Color("57e3ff").lerp(Color("b8ff65"), 0.18 + float(index % 4) * 0.07 + momentum_tint * 0.18)
		"boss_health_crown":
			return Color("ff5fd2").lerp(Color("ff6b57"), 0.18 + float(index % 4) * 0.06 + momentum_tint * 0.16)
		"combo_score_spire":
			return Color("ffc857").lerp(trim, 0.20 + float(index % 3) * 0.08 + momentum_tint * 0.12)
		"survival_timer_ring":
			return _hazard_color_3d(str(profile.get("hazard_type", "none"))).lerp(horizon, 0.20 + momentum_tint * 0.18) if component == "deadline" else horizon.lerp(accent, 0.18 + milestone_tint * 0.12)
		"brawl_focus_lane":
			return trim.lerp(Color("ff6b57"), 0.22 + float(index % 4) * 0.06 + momentum_tint * 0.12)
		_:
			return accent.lerp(Color("b8ff65"), 0.16 + float(index % 4) * 0.06 + momentum_tint * 0.14) if component in ["ring", "meter", "spark"] else trim.lerp(Color("ffc857"), milestone_tint * 0.12)


func _chaos3d_objective_beacon_emission(family: String, component: String, progress_ratio: float, pulse: float, live_boost: float, boss_phase: float, momentum_level: int, next_milestone: float) -> float:
	var base := 0.18 + progress_ratio * 0.24 + pulse * 0.10 + live_boost * 0.22 + float(momentum_level) * 0.026 + next_milestone * 0.070
	if component in ["spark", "crown", "arrow"]:
		base += 0.22
	if component in ["ring", "deadline", "path"]:
		base += 0.12
	if family in ["escape_exit_beam", "boss_health_crown", "combo_score_spire"]:
		base += 0.14 + boss_phase * 0.06
	return base


func _visible_chaos3d_objective_beacon_count() -> int:
	var count := 0
	for node in chaos3d_objective_beacon_nodes:
		var beacon_node: MeshInstance3D = node
		if beacon_node.visible:
			count += 1
	return count


func _chaos3d_objective_interaction_profile(stage: Dictionary) -> Dictionary:
	var mission_type := _mission_type_from(stage)
	var progress_ratio := _chaos3d_objective_progress_ratio(stage)
	var intensity := clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var family := _chaos3d_objective_interaction_family(mission_type)
	var target := _chaos3d_interaction_target_anchor(stage, mission_type)
	var source := player_pos
	if mode != "play" and mode != "pause":
		source = ARENA_RECT.get_center().lerp(target, 0.18)
	var live_pressure := clampi(_active_prop_count() + _active_npc_count() + _active_hazard_count() + destroyed_props + defeated_npcs + combo_count, 0, 42)
	var boss_phase := _current_boss_phase_level()
	var node_count := clampi(
		MIN_CHAOS3D_OBJECTIVE_INTERACTION_CUES + intensity * 2 + int(live_pressure / 6) + int(round(progress_ratio * 8.0)) + boss_phase * 2,
		MIN_CHAOS3D_OBJECTIVE_INTERACTION_CUES,
		MAX_CHAOS3D_OBJECTIVE_INTERACTION_CUES
	)
	return {
		"family": family,
		"mission_type": mission_type,
		"target": target,
		"source": source,
		"progress": progress_ratio,
		"intensity": intensity,
		"live_pressure": live_pressure,
		"boss_phase": boss_phase,
		"node_count": node_count,
		"seed": int(stage.get("stage_id", current_stage_id)) * 61 + int(stage.get("map_id", 1)) * 127 + abs(str(stage.get("setpiece_hook", "")).hash()),
	}


func _chaos3d_objective_interaction_family(mission_type: String) -> String:
	match mission_type:
		"brawl":
			return "npc_brawl_lock"
		"combo":
			return "combo_chain_pickup"
		"survive":
			return "survival_safe_pulse"
		"escape":
			return "escape_path_pin"
		"boss":
			return "boss_weakpoint_arc"
		_:
			return "prop_break_route"


func _chaos3d_interaction_target_anchor(stage: Dictionary, mission_type: String) -> Vector2:
	match mission_type:
		"brawl":
			for npc in npcs:
				var npc_dict: Dictionary = npc
				if bool(npc_dict.get("active", false)):
					return npc_dict.get("pos", ARENA_RECT.get_center())
			return ARENA_RECT.get_center()
		"boss":
			return _boss_position()
		"combo":
			if held_prop_index >= 0 and held_prop_index < props.size():
				var held_prop: Dictionary = props[held_prop_index]
				return held_prop.get("pos", player_pos + player_facing * 120.0)
			var combo_target := player_pos + player_facing * (110.0 + float(combo_count % 4) * 18.0)
			return Vector2(clampf(combo_target.x, ARENA_RECT.position.x, ARENA_RECT.end.x), clampf(combo_target.y, ARENA_RECT.position.y, ARENA_RECT.end.y))
		"survive":
			for hazard in hazards:
				var hazard_dict: Dictionary = hazard
				if bool(hazard_dict.get("active", true)):
					return _hazard_center_2d(hazard_dict)
			return ARENA_RECT.get_center()
		"escape":
			return EXIT_RECT.get_center()
		_:
			for prop in props:
				var prop_dict: Dictionary = prop
				if bool(prop_dict.get("active", false)) and not bool(prop_dict.get("carried", false)):
					return prop_dict.get("pos", ARENA_RECT.get_center())
			return ARENA_RECT.get_center()


func _sync_chaos3d_objective_interaction_cues(stage: Dictionary, accent: Color, trim: Color, palette: Dictionary) -> void:
	if stage.is_empty():
		for node in chaos3d_objective_interaction_nodes:
			node.visible = false
		return
	var profile := _chaos3d_objective_interaction_profile(stage)
	var node_count := clampi(int(profile.get("node_count", MIN_CHAOS3D_OBJECTIVE_INTERACTION_CUES)), 0, chaos3d_objective_interaction_nodes.size())
	var family := str(profile.get("family", "prop_break_route"))
	var progress_ratio := clampf(float(profile.get("progress", 0.0)), 0.0, 1.0)
	var live_boost := clampf(float(int(profile.get("live_pressure", 0))) / 42.0 + progress_ratio * 0.28 + float(combo_count) * 0.012, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(mission_time * (1.85 + live_boost * 0.40) + progress_ratio * TAU)
	for index in range(chaos3d_objective_interaction_nodes.size()):
		var node := chaos3d_objective_interaction_nodes[index]
		if index >= node_count:
			node.visible = false
			continue
		var component := str(node.get_meta("interaction_component", "anchor"))
		var seed := int(node.get_meta("interaction_seed", index))
		node.visible = true
		node.position = _chaos3d_objective_interaction_position(profile, component, index)
		node.scale = _chaos3d_objective_interaction_scale(family, component, index, progress_ratio, pulse, live_boost)
		node.rotation_degrees = _chaos3d_objective_interaction_rotation(profile, component, seed, index, pulse)
		var color := _chaos3d_objective_interaction_color(family, component, index, accent, trim, palette)
		node.material_override = _chaos3d_material(
			"objective_interaction_%s_%s_%s" % [family, component, index % 8],
			color,
			0.36,
			_chaos3d_objective_interaction_emission(family, component, progress_ratio, pulse, live_boost)
		)


func _chaos3d_objective_interaction_position(profile: Dictionary, component: String, index: int) -> Vector3:
	var source: Vector2 = profile.get("source", player_pos)
	var target: Vector2 = profile.get("target", ARENA_RECT.get_center())
	var node_count := maxi(1, int(profile.get("node_count", MIN_CHAOS3D_OBJECTIVE_INTERACTION_CUES)))
	var progress_ratio := clampf(float(profile.get("progress", 0.0)), 0.0, 1.0)
	var seed := int(profile.get("seed", 0))
	var slot := index % 6
	var route_ratio := float(index) / maxf(float(node_count - 1), 1.0)
	var drift := Vector2(
		sin(float(seed + index * 17) * 0.19 + mission_time * 1.3) * (18.0 + float(slot) * 2.2),
		cos(float(seed + index * 11) * 0.23 + mission_time * 1.1) * (12.0 + float(slot) * 1.5)
	)
	var route_point := source.lerp(target, clampf(route_ratio, 0.0, 1.0)) + drift * (0.30 + progress_ratio * 0.26)
	var base_height := 0.24 + route_ratio * 0.58 + progress_ratio * 0.34
	var base := _arena_to_3d(route_point, base_height)
	match component:
		"anchor":
			return _arena_to_3d(target, 0.44 + progress_ratio * 0.30) + Vector3(sin(mission_time + index) * 0.08, 0.0, cos(mission_time * 0.8 + index) * 0.08)
		"trail":
			return base + Vector3(0.0, 0.10, 0.0)
		"spark":
			return base + Vector3(0.0, 0.42 + sin(mission_time * 2.7 + index) * 0.10, 0.0)
		"ring":
			return _arena_to_3d(target.lerp(source, 0.18 + float(slot) * 0.018), 0.18 + progress_ratio * 0.16)
		"arrow":
			return base + Vector3(0.0, 0.32 + float(slot) * 0.025, 0.0)
		"halo":
			return _arena_to_3d(target, 0.96 + float(slot % 3) * 0.12 + progress_ratio * 0.28)
		_:
			return base


func _chaos3d_objective_interaction_scale(family: String, component: String, index: int, progress_ratio: float, pulse: float, live_boost: float) -> Vector3:
	var family_boost := 1.0
	if family in ["boss_weakpoint_arc", "escape_path_pin"]:
		family_boost = 1.14
	elif family == "combo_chain_pickup":
		family_boost = 1.08 + float(combo_count % 5) * 0.018
	var energy := family_boost * (1.0 + progress_ratio * 0.22 + live_boost * 0.18)
	match component:
		"anchor":
			return Vector3(0.50 + pulse * 0.10, 0.16 + progress_ratio * 0.08, 0.50 + pulse * 0.10) * energy
		"trail":
			return Vector3(0.26 + live_boost * 0.10, 0.08, 0.82 + progress_ratio * 0.42 + float(index % 4) * 0.06) * energy
		"spark":
			return Vector3.ONE * (0.22 + pulse * 0.11 + progress_ratio * 0.08 + live_boost * 0.08)
		"ring":
			var radius := 0.46 + pulse * 0.10 + progress_ratio * 0.18 + float(index % 3) * 0.04
			return Vector3(radius, 1.0, radius) * energy
		"arrow":
			return Vector3(0.42 + pulse * 0.08, 0.34 + progress_ratio * 0.18, 0.42 + pulse * 0.08) * energy
		"halo":
			var halo_radius := 0.38 + progress_ratio * 0.20 + live_boost * 0.12
			return Vector3(halo_radius, 1.0, halo_radius) * energy
		_:
			return Vector3.ONE * 0.34


func _chaos3d_objective_interaction_rotation(profile: Dictionary, component: String, seed: int, index: int, pulse: float) -> Vector3:
	var source: Vector2 = profile.get("source", player_pos)
	var target: Vector2 = profile.get("target", ARENA_RECT.get_center())
	var direction := target - source
	var yaw := float((seed * 17 + index * 31) % 360)
	if direction.length() > 0.1:
		yaw = rad_to_deg(atan2(direction.x, direction.y))
	match component:
		"ring", "halo":
			return Vector3(90.0, yaw + mission_time * (10.0 + pulse * 8.0), 0.0)
		"arrow":
			return Vector3(0.0, yaw, sin(mission_time * 2.0 + float(seed)) * 8.0)
		"spark":
			return Vector3(mission_time * 34.0 + float(seed), yaw, mission_time * 21.0 + float(index))
		"trail":
			return Vector3(0.0, yaw, sin(mission_time * 1.7 + float(index)) * 3.0)
		_:
			return Vector3(0.0, yaw, 0.0)


func _chaos3d_objective_interaction_color(family: String, component: String, index: int, accent: Color, trim: Color, palette: Dictionary) -> Color:
	var horizon: Color = palette.get("horizon", Color("ffc857"))
	match family:
		"npc_brawl_lock":
			return Color("ff6b57").lerp(trim, 0.22 + float(index % 4) * 0.06)
		"combo_chain_pickup":
			return Color("ffc857").lerp(Color("b8ff65"), 0.18 + float(index % 3) * 0.08)
		"escape_path_pin":
			return Color("57e3ff").lerp(Color("b8ff65"), 0.24 + float(index % 4) * 0.05)
		"boss_weakpoint_arc":
			return Color("ff5fd2").lerp(Color("ff6b57"), 0.22 + float(index % 4) * 0.06)
		"survival_safe_pulse":
			return horizon.lerp(accent, 0.18 + float(index % 4) * 0.05) if component != "ring" else Color("b8ff65").lerp(horizon, 0.22)
		_:
			return accent.lerp(trim, 0.18 + float(index % 4) * 0.06)


func _chaos3d_objective_interaction_emission(family: String, component: String, progress_ratio: float, pulse: float, live_boost: float) -> float:
	var base := 0.18 + progress_ratio * 0.24 + pulse * 0.10 + live_boost * 0.20
	if component in ["spark", "arrow", "halo"]:
		base += 0.22
	if component in ["anchor", "ring"]:
		base += 0.12
	if family in ["boss_weakpoint_arc", "escape_path_pin", "combo_chain_pickup"]:
		base += 0.12
	return base


func _visible_chaos3d_objective_interaction_count() -> int:
	var count := 0
	for node in chaos3d_objective_interaction_nodes:
		var interaction_node: MeshInstance3D = node
		if interaction_node.visible:
			count += 1
	return count


func _smoke_chaos3d_sandbox_traversal_sample() -> Dictionary:
	var family_seen := {}
	var mission_seen := {}
	var map_seen := {}
	var sample_count := 0
	var total_nodes := 0
	var max_intensity := 0
	var max_pressure := 0
	var boss_profiles := 0
	var escape_profiles := 0
	var combo_profiles := 0
	var hazard_profiles := 0
	var wallrun_profiles := 0
	var ramp_profiles := 0
	for stage_id in range(1, 121):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _chaos3d_sandbox_traversal_profile(stage)
		var family: String = str(profile.get("family", "rooftop_ramp_chain"))
		var mission_type: String = str(profile.get("mission_type", "destruction"))
		var map_id: int = int(profile.get("map_id", 1))
		family_seen[family] = true
		mission_seen[mission_type] = true
		map_seen[str(map_id)] = true
		sample_count += 1
		total_nodes += int(profile.get("node_count", 0))
		max_intensity = maxi(max_intensity, int(profile.get("intensity", 0)))
		max_pressure = maxi(max_pressure, int(profile.get("live_pressure", 0)))
		if bool(profile.get("boss_focus", false)):
			boss_profiles += 1
		if bool(profile.get("escape_focus", false)):
			escape_profiles += 1
		if bool(profile.get("combo_focus", false)):
			combo_profiles += 1
		if bool(profile.get("hazard_focus", false)):
			hazard_profiles += 1
		if bool(profile.get("wallrun_focus", false)):
			wallrun_profiles += 1
		if bool(profile.get("ramp_focus", false)):
			ramp_profiles += 1
	var families: Array[String] = []
	for family_key in family_seen.keys():
		families.append(str(family_key))
	families.sort()
	var missions: Array[String] = []
	for mission_key in mission_seen.keys():
		missions.append(str(mission_key))
	missions.sort()
	return {
		"passed": families.size() >= CHAOS3D_SANDBOX_TRAVERSAL_FAMILIES.size() and total_nodes >= MIN_CHAOS3D_SANDBOX_TRAVERSAL_NODES * 70 and mission_seen.size() >= 6 and map_seen.size() >= 6 and boss_profiles > 0 and escape_profiles > 0 and combo_profiles > 0 and hazard_profiles > 0 and wallrun_profiles > 0 and ramp_profiles > 0,
		"families": families,
		"family_count": families.size(),
		"missions": missions,
		"mission_count": missions.size(),
		"map_count": map_seen.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"max_intensity": max_intensity,
		"max_pressure": max_pressure,
		"boss_profiles": boss_profiles,
		"escape_profiles": escape_profiles,
		"combo_profiles": combo_profiles,
		"hazard_profiles": hazard_profiles,
		"wallrun_profiles": wallrun_profiles,
		"ramp_profiles": ramp_profiles,
	}


func _visible_chaos3d_arena_phase_hazard_count() -> int:
	var count := 0
	for node in chaos3d_arena_phase_hazard_nodes:
		var phase_node: MeshInstance3D = node
		if phase_node.visible:
			count += 1
	return count


func _smoke_chaos3d_arena_phase_hazard_sample() -> Dictionary:
	var family_seen := {}
	var mission_seen := {}
	var map_seen := {}
	var sample_count := 0
	var total_nodes := 0
	var max_intensity := 0
	var hazard_profiles := 0
	var boss_profiles := 0
	var escape_profiles := 0
	var combo_profiles := 0
	for stage_id in range(1, 121):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _chaos3d_arena_phase_hazard_profile(stage)
		var family: String = str(profile.get("family", "destruction_crack_path"))
		var mission_type: String = str(profile.get("mission_type", "destruction"))
		var map_id: int = int(profile.get("map_id", 1))
		family_seen[family] = true
		mission_seen[mission_type] = true
		map_seen[str(map_id)] = true
		sample_count += 1
		total_nodes += int(profile.get("node_count", 0))
		max_intensity = maxi(max_intensity, int(profile.get("intensity", 0)))
		if str(profile.get("hazard_type", "none")) != "none":
			hazard_profiles += 1
		if family == "boss_shock_ring":
			boss_profiles += 1
		if family == "escape_blockade":
			escape_profiles += 1
		if family == "combo_booster_lane":
			combo_profiles += 1
	var families: Array[String] = []
	for family_key in family_seen.keys():
		families.append(str(family_key))
	families.sort()
	var missions: Array[String] = []
	for mission_key in mission_seen.keys():
		missions.append(str(mission_key))
	missions.sort()
	return {
		"passed": families.size() >= CHAOS3D_ARENA_PHASE_FAMILIES.size() and total_nodes >= MIN_CHAOS3D_ARENA_PHASE_HAZARDS * 70 and mission_seen.size() >= 6 and boss_profiles > 0 and escape_profiles > 0 and combo_profiles > 0,
		"families": families,
		"family_count": families.size(),
		"missions": missions,
		"mission_count": missions.size(),
		"map_count": map_seen.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"max_intensity": max_intensity,
		"hazard_profiles": hazard_profiles,
		"boss_profiles": boss_profiles,
		"escape_profiles": escape_profiles,
		"combo_profiles": combo_profiles,
	}


func _visible_chaos3d_district_skyline_count() -> int:
	var count := 0
	for node in chaos3d_district_skyline_nodes:
		var skyline_node: MeshInstance3D = node
		if skyline_node.visible:
			count += 1
	return count


func _smoke_chaos3d_district_skyline_sample() -> Dictionary:
	var family_seen := {}
	var mission_seen := {}
	var map_seen := {}
	var sample_count := 0
	var total_nodes := 0
	var max_intensity := 0
	var hazard_profiles := 0
	var boss_profiles := 0
	for stage_id in range(1, 121):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _chaos3d_district_skyline_profile(stage)
		var family: String = str(profile.get("family", "neon_shopfront"))
		var mission_type: String = str(profile.get("mission_type", "destruction"))
		var map_id: int = int(profile.get("map_id", 1))
		family_seen[family] = true
		mission_seen[mission_type] = true
		map_seen[str(map_id)] = true
		sample_count += 1
		total_nodes += int(profile.get("node_count", 0))
		max_intensity = maxi(max_intensity, int(profile.get("intensity", 0)))
		if str(profile.get("hazard_type", "none")) != "none":
			hazard_profiles += 1
		if mission_type == "boss":
			boss_profiles += 1
	var families: Array[String] = []
	for family_key in family_seen.keys():
		families.append(str(family_key))
	families.sort()
	var missions: Array[String] = []
	for mission_key in mission_seen.keys():
		missions.append(str(mission_key))
	missions.sort()
	return {
		"passed": families.size() >= CHAOS3D_DISTRICT_SKYLINE_FAMILIES.size() and total_nodes >= MIN_CHAOS3D_DISTRICT_SKYLINE_NODES * 40 and map_seen.size() >= 6,
		"families": families,
		"family_count": families.size(),
		"missions": missions,
		"mission_count": missions.size(),
		"map_count": map_seen.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"max_intensity": max_intensity,
		"hazard_profiles": hazard_profiles,
		"boss_profiles": boss_profiles,
	}


func _visible_chaos3d_sandbox_interactable_count() -> int:
	var count := 0
	for node in chaos3d_sandbox_interactable_nodes:
		var interactable_node: MeshInstance3D = node
		if interactable_node.visible:
			count += 1
	return count


func _smoke_chaos3d_sandbox_interactable_sample() -> Dictionary:
	var family_seen := {}
	var mission_seen := {}
	var sample_count := 0
	var total_nodes := 0
	var max_intensity := 0
	var hazard_profiles := 0
	var boss_profiles := 0
	for stage_id in range(1, 121):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _chaos3d_sandbox_interactable_profile(stage)
		var family: String = str(profile.get("family", "traffic_van"))
		var mission_type: String = str(profile.get("mission_type", "destruction"))
		family_seen[family] = true
		mission_seen[mission_type] = true
		sample_count += 1
		total_nodes += int(profile.get("node_count", 0))
		max_intensity = maxi(max_intensity, int(profile.get("intensity", 0)))
		if str(profile.get("hazard_type", "none")) != "none":
			hazard_profiles += 1
		if family == "boss_limo":
			boss_profiles += 1
	var families: Array[String] = []
	for family_key in family_seen.keys():
		families.append(str(family_key))
	families.sort()
	var missions: Array[String] = []
	for mission_key in mission_seen.keys():
		missions.append(str(mission_key))
	missions.sort()
	return {
		"passed": families.size() >= CHAOS3D_SANDBOX_INTERACTABLE_FAMILIES.size() and total_nodes >= MIN_CHAOS3D_SANDBOX_INTERACTABLES * 40,
		"families": families,
		"family_count": families.size(),
		"missions": missions,
		"mission_count": missions.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"max_intensity": max_intensity,
		"hazard_profiles": hazard_profiles,
		"boss_profiles": boss_profiles,
	}


func _visible_chaos3d_city_traffic_count() -> int:
	var count := 0
	for node in chaos3d_city_traffic_nodes:
		var traffic_node: MeshInstance3D = node
		if traffic_node.visible:
			count += 1
	return count


func _smoke_chaos3d_city_traffic_sample() -> Dictionary:
	var family_seen := {}
	var mission_seen := {}
	var map_seen := {}
	var sample_count := 0
	var total_nodes := 0
	var max_intensity := 0
	var hazard_profiles := 0
	var boss_profiles := 0
	var escape_profiles := 0
	var flight_profiles := 0
	var moving_profiles := 0
	for stage_id in range(1, 121):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _chaos3d_city_traffic_profile(stage)
		var family: String = str(profile.get("family", "patrol_cart"))
		var mission_type: String = str(profile.get("mission_type", "destruction"))
		var map_id: int = int(profile.get("map_id", 1))
		family_seen[family] = true
		mission_seen[mission_type] = true
		map_seen[str(map_id)] = true
		sample_count += 1
		total_nodes += int(profile.get("node_count", 0))
		max_intensity = maxi(max_intensity, int(profile.get("intensity", 0)))
		if str(profile.get("hazard_type", "none")) != "none":
			hazard_profiles += 1
		if mission_type == "boss":
			boss_profiles += 1
		if mission_type == "escape":
			escape_profiles += 1
		if bool(profile.get("flight", false)):
			flight_profiles += 1
		if float(profile.get("speed", 0.0)) > 0.08:
			moving_profiles += 1
	var families: Array[String] = []
	for family_key in family_seen.keys():
		families.append(str(family_key))
	families.sort()
	var missions: Array[String] = []
	for mission_key in mission_seen.keys():
		missions.append(str(mission_key))
	missions.sort()
	return {
		"passed": families.size() >= CHAOS3D_CITY_TRAFFIC_FAMILIES.size() and total_nodes >= MIN_CHAOS3D_CITY_TRAFFIC_NODES * 70 and mission_seen.size() >= 6 and flight_profiles > 0 and moving_profiles > 0,
		"families": families,
		"family_count": families.size(),
		"missions": missions,
		"mission_count": missions.size(),
		"map_count": map_seen.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"max_intensity": max_intensity,
		"hazard_profiles": hazard_profiles,
		"boss_profiles": boss_profiles,
		"escape_profiles": escape_profiles,
		"flight_profiles": flight_profiles,
		"moving_profiles": moving_profiles,
	}


func _visible_chaos3d_sandbox_encounter_count() -> int:
	var count := 0
	for node in chaos3d_sandbox_encounter_nodes:
		var encounter_node: MeshInstance3D = node
		if encounter_node.visible:
			count += 1
	return count


func _smoke_chaos3d_sandbox_encounter_sample() -> Dictionary:
	var family_seen := {}
	var mission_seen := {}
	var map_seen := {}
	var sample_count := 0
	var total_nodes := 0
	var max_intensity := 0
	var max_pressure := 0
	var boss_profiles := 0
	var escape_profiles := 0
	var combo_profiles := 0
	var hazard_profiles := 0
	var crowd_profiles := 0
	var raid_profiles := 0
	for stage_id in range(1, 121):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _chaos3d_sandbox_encounter_profile(stage)
		var family: String = str(profile.get("family", "raid_van_corridor"))
		var mission_type: String = str(profile.get("mission_type", "destruction"))
		var map_id: int = int(profile.get("map_id", 1))
		family_seen[family] = true
		mission_seen[mission_type] = true
		map_seen[str(map_id)] = true
		sample_count += 1
		total_nodes += int(profile.get("node_count", 0))
		max_intensity = maxi(max_intensity, int(profile.get("intensity", 0)))
		max_pressure = maxi(max_pressure, int(profile.get("live_pressure", 0)))
		if bool(profile.get("boss_focus", false)):
			boss_profiles += 1
		if bool(profile.get("escape_focus", false)):
			escape_profiles += 1
		if bool(profile.get("combo_focus", false)):
			combo_profiles += 1
		if bool(profile.get("hazard_focus", false)):
			hazard_profiles += 1
		if bool(profile.get("crowd_focus", false)):
			crowd_profiles += 1
		if bool(profile.get("raid_focus", false)):
			raid_profiles += 1
	var families: Array[String] = []
	for family_key in family_seen.keys():
		families.append(str(family_key))
	families.sort()
	var missions: Array[String] = []
	for mission_key in mission_seen.keys():
		missions.append(str(mission_key))
	missions.sort()
	return {
		"passed": families.size() >= CHAOS3D_SANDBOX_ENCOUNTER_FAMILIES.size() and total_nodes >= MIN_CHAOS3D_SANDBOX_ENCOUNTER_NODES * 70 and mission_seen.size() >= 6 and map_seen.size() >= 6 and boss_profiles > 0 and escape_profiles > 0 and combo_profiles > 0 and hazard_profiles > 0 and crowd_profiles > 0 and raid_profiles > 0,
		"families": families,
		"family_count": families.size(),
		"missions": missions,
		"mission_count": missions.size(),
		"map_count": map_seen.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"max_intensity": max_intensity,
		"max_pressure": max_pressure,
		"boss_profiles": boss_profiles,
		"escape_profiles": escape_profiles,
		"combo_profiles": combo_profiles,
		"hazard_profiles": hazard_profiles,
		"crowd_profiles": crowd_profiles,
		"raid_profiles": raid_profiles,
	}


func _visible_chaos3d_mission_setpiece_count() -> int:
	var count := 0
	for node in chaos3d_mission_setpiece_nodes:
		var mission_node: MeshInstance3D = node
		if mission_node.visible:
			count += 1
	return count


func _visible_chaos3d_prop_detail_count() -> int:
	var count := 0
	for node in chaos3d_prop_nodes:
		var prop_node: MeshInstance3D = node
		if not prop_node.visible:
			continue
		for child in prop_node.get_children():
			if child is MeshInstance3D:
				var child_mesh: MeshInstance3D = child
				if child_mesh.visible:
					count += 1
	return count


func _visible_chaos3d_npc_detail_count() -> int:
	var count := 0
	for node in chaos3d_npc_nodes:
		var npc_node: MeshInstance3D = node
		if not npc_node.visible:
			continue
		for child in npc_node.get_children():
			if child is MeshInstance3D:
				var child_mesh: MeshInstance3D = child
				if child_mesh.visible:
					count += 1
	return count


func _visible_chaos3d_player_stunt_rig_count() -> int:
	var count := 0
	if chaos3d_player == null or not chaos3d_player.visible:
		return count
	for child in chaos3d_player.get_children():
		if child is MeshInstance3D:
			var child_mesh: MeshInstance3D = child
			if child_mesh.visible and str(child_mesh.name).begins_with("PlayerStunt"):
				count += 1
	return count


func _visible_chaos3d_npc_action_rig_count() -> int:
	var count := 0
	for node in chaos3d_npc_nodes:
		var npc_node: MeshInstance3D = node
		if not npc_node.visible:
			continue
		for child in npc_node.get_children():
			if child is MeshInstance3D:
				var child_mesh: MeshInstance3D = child
				if child_mesh.visible and str(child_mesh.name).begins_with("NpcAction"):
					count += 1
	return count


func _visible_chaos3d_combat_telegraph_count() -> int:
	var count := 0
	for node in chaos3d_combat_telegraph_nodes:
		var telegraph_node: MeshInstance3D = node
		if telegraph_node.visible:
			count += 1
	return count


func _visible_chaos3d_attack_phase_trail_count() -> int:
	var count := 0
	for node in chaos3d_attack_phase_trail_nodes:
		var trail_node: MeshInstance3D = node
		if trail_node.visible:
			count += 1
	return count


func _smoke_chaos3d_player_stunt_rig_sample() -> Dictionary:
	var families := {}
	var total_nodes := 0
	var max_urgency := 0.0
	var hurt_profiles := 0
	var attack_profiles := 0
	var grab_profiles := 0
	var combo_profiles := 0
	var dash_profiles := 0
	var throw_profiles := 0
	var sample_payloads := [
		{"health": 5, "attack_cd": 0.0, "held_prop": false, "combo": 1, "score": 12, "mission": "escape", "moving": true, "hit_cd": 0.0, "destroyed": 0, "defeated": 0},
		{"health": 5, "attack_cd": 0.42, "held_prop": false, "combo": 2, "score": 18, "mission": "brawl", "moving": false, "hit_cd": 0.0, "destroyed": 0, "defeated": 0},
		{"health": 5, "attack_cd": 0.0, "held_prop": true, "combo": 3, "score": 30, "mission": "destruction", "moving": false, "hit_cd": 0.0, "destroyed": 0, "defeated": 0},
		{"health": 5, "attack_cd": 0.0, "held_prop": false, "combo": 3, "score": 44, "mission": "combo", "moving": false, "hit_cd": 0.0, "destroyed": 2, "defeated": 1},
		{"health": 1, "attack_cd": 0.0, "held_prop": false, "combo": 0, "score": 8, "mission": "survive", "moving": false, "hit_cd": 0.28, "destroyed": 0, "defeated": 0},
		{"health": 4, "attack_cd": 0.0, "held_prop": false, "combo": 8, "score": 120, "mission": "boss", "moving": true, "hit_cd": 0.0, "destroyed": 4, "defeated": 3},
	]
	for index in range(sample_payloads.size()):
		var payload: Dictionary = sample_payloads[index]
		var profile := _chaos3d_player_stunt_profile(payload)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "player stunt rig sample missing family", "profile": profile}
		families[family] = true
		total_nodes += int(profile.get("node_count", 0))
		max_urgency = maxf(max_urgency, float(profile.get("urgency", 0.0)))
		if bool(profile.get("hurt_focus", false)):
			hurt_profiles += 1
		if bool(profile.get("attack_focus", false)):
			attack_profiles += 1
		if bool(profile.get("grab_focus", false)):
			grab_profiles += 1
		if bool(profile.get("combo_focus", false)):
			combo_profiles += 1
		if bool(profile.get("dash_focus", false)):
			dash_profiles += 1
		if bool(profile.get("throw_focus", false)):
			throw_profiles += 1
	var family_list := families.keys()
	family_list.sort()
	return {
		"passed": families.size() >= CHAOS3D_PLAYER_STUNT_FAMILIES.size() and total_nodes >= MIN_CHAOS3D_PLAYER_STUNT_RIG_NODES * sample_payloads.size(),
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_payloads.size(),
		"total_nodes": total_nodes,
		"max_urgency": max_urgency,
		"hurt_profiles": hurt_profiles,
		"attack_profiles": attack_profiles,
		"grab_profiles": grab_profiles,
		"combo_profiles": combo_profiles,
		"dash_profiles": dash_profiles,
		"throw_profiles": throw_profiles,
	}


func _smoke_chaos3d_attack_phase_trail_sample() -> Dictionary:
	var families := {}
	var total_nodes := 0
	var max_urgency := 0.0
	var boss_profiles := 0
	var attack_profiles := 0
	var sample_payloads := [
		{"archetype": "guard", "state": "hostile", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(-110.0, 0.0), "attack_cd": 0.35},
		{"archetype": "thrower", "state": "hostile", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(150.0, -20.0), "attack_cd": 0.95},
		{"archetype": "referee", "state": "hostile", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(80.0, 26.0), "attack_cd": 0.45},
		{"archetype": "panicker", "state": "panic", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(-64.0, 40.0), "attack_cd": 0.0},
		{"archetype": "runner", "state": "escape", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(14.0, -44.0), "attack_cd": 0.0},
		{"archetype": "boss", "state": "hostile", "boss": true, "pos": ARENA_RECT.get_center() + Vector2(172.0, 0.0), "attack_cd": 1.08},
		{"archetype": "hype", "state": "cheer", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(-180.0, -18.0), "attack_cd": 0.0},
	]
	for index in range(sample_payloads.size()):
		var payload: Dictionary = sample_payloads[index]
		var profile := _chaos3d_attack_phase_profile(payload, index)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "attack phase trail sample missing family", "profile": profile}
		families[family] = true
		total_nodes += int(profile.get("node_count", 0))
		max_urgency = maxf(max_urgency, float(profile.get("urgency", 0.0)))
		if bool(profile.get("is_boss", false)):
			boss_profiles += 1
		if float(profile.get("attack_cd", 0.0)) > 0.0:
			attack_profiles += 1
	var family_list := families.keys()
	family_list.sort()
	return {
		"passed": families.size() >= 5 and total_nodes >= MIN_CHAOS3D_ATTACK_PHASE_TRAILS,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_payloads.size(),
		"total_nodes": total_nodes,
		"max_urgency": max_urgency,
		"boss_profiles": boss_profiles,
		"attack_profiles": attack_profiles,
	}


func _smoke_chaos3d_npc_action_rig_sample() -> Dictionary:
	var families := {}
	var total_nodes := 0
	var max_urgency := 0.0
	var boss_profiles := 0
	var attack_profiles := 0
	var sample_payloads := [
		{"archetype": "panicker", "state": "panic", "boss": false, "attack_cd": 0.0, "health": 1},
		{"archetype": "runner", "state": "escape", "boss": false, "attack_cd": 0.0, "health": 1},
		{"archetype": "hype", "state": "cheer", "boss": false, "attack_cd": 0.0, "health": 1},
		{"archetype": "guard", "state": "hostile", "boss": false, "attack_cd": 0.44, "health": 2},
		{"archetype": "thrower", "state": "hostile", "boss": false, "attack_cd": 1.12, "health": 1},
		{"archetype": "referee", "state": "hostile", "boss": false, "attack_cd": 0.30, "health": 2},
		{"archetype": "boss", "state": "hostile", "boss": true, "attack_cd": 1.08, "health": 8},
		{"archetype": "camera_fan", "state": "cheer", "boss": false, "attack_cd": 0.0, "health": 1},
	]
	for index in range(sample_payloads.size()):
		var payload: Dictionary = sample_payloads[index]
		var profile := _chaos3d_npc_action_rig_profile(
			payload,
			str(payload.get("archetype", "panicker")),
			str(payload.get("state", "idle")),
			bool(payload.get("boss", false)),
			index
		)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "npc action rig sample missing family", "profile": profile}
		families[family] = true
		total_nodes += int(profile.get("action_nodes", 0))
		max_urgency = maxf(max_urgency, float(profile.get("urgency", 0.0)))
		if bool(profile.get("is_boss", false)):
			boss_profiles += 1
		if float(profile.get("attack_cd", 0.0)) > 0.0:
			attack_profiles += 1
	var family_list := families.keys()
	family_list.sort()
	return {
		"passed": families.size() >= 5 and total_nodes >= MIN_CHAOS3D_NPC_ACTION_RIG_NODES,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_payloads.size(),
		"total_nodes": total_nodes,
		"max_urgency": max_urgency,
		"boss_profiles": boss_profiles,
		"attack_profiles": attack_profiles,
	}


func _smoke_chaos3d_combat_telegraph_sample() -> Dictionary:
	var families := {}
	var total_nodes := 0
	var max_urgency := 0.0
	var sample_payloads := [
		{"archetype": "guard", "state": "hostile", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(-120.0, 0.0), "attack_cd": 0.25},
		{"archetype": "thrower", "state": "hostile", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(140.0, -20.0), "attack_cd": 0.95},
		{"archetype": "referee", "state": "hostile", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(80.0, 24.0), "attack_cd": 0.45},
		{"archetype": "panicker", "state": "panic", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(-60.0, 34.0), "attack_cd": 0.0},
		{"archetype": "runner", "state": "escape", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(10.0, -40.0), "attack_cd": 0.0},
		{"archetype": "boss", "state": "hostile", "boss": true, "pos": ARENA_RECT.get_center() + Vector2(180.0, 0.0), "attack_cd": 1.08},
		{"archetype": "hype", "state": "hostile", "boss": false, "pos": ARENA_RECT.get_center() + Vector2(-180.0, -18.0), "attack_cd": 0.12},
	]
	for index in range(sample_payloads.size()):
		var payload: Dictionary = sample_payloads[index]
		var profile := _chaos3d_combat_telegraph_profile(payload, index)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "combat telegraph sample missing family", "profile": profile}
		families[family] = true
		total_nodes += int(profile.get("node_count", 0))
		max_urgency = maxf(max_urgency, float(profile.get("urgency", 0.0)))
	var family_list := families.keys()
	family_list.sort()
	return {
		"passed": families.size() >= 5 and total_nodes >= MIN_CHAOS3D_COMBAT_TELEGRAPHS,
		"families": family_list,
		"family_count": families.size(),
		"sample_count": sample_payloads.size(),
		"total_nodes": total_nodes,
		"max_urgency": max_urgency,
	}


func _smoke_chaos3d_mission_setpiece_sample() -> Dictionary:
	var family_seen := {}
	var mission_seen := {}
	var sample_count := 0
	var total_nodes := 0
	var max_intensity := 0
	var boss_profiles := 0
	var hazard_profiles := 0
	for stage_id in range(1, 121):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _chaos3d_mission_setpiece_profile(stage)
		var family: String = str(profile.get("family", "wreck_stack"))
		var mission_type: String = str(profile.get("mission_type", "destruction"))
		family_seen[family] = true
		mission_seen[mission_type] = true
		sample_count += 1
		total_nodes += int(profile.get("node_count", 0))
		max_intensity = maxi(max_intensity, int(profile.get("intensity", 0)))
		if family == "boss_throne":
			boss_profiles += 1
		if str(profile.get("hazard_type", "none")) != "none":
			hazard_profiles += 1
	var families: Array[String] = []
	for family_key in family_seen.keys():
		families.append(str(family_key))
	families.sort()
	var missions: Array[String] = []
	for mission_key in mission_seen.keys():
		missions.append(str(mission_key))
	missions.sort()
	return {
		"families": families,
		"family_count": families.size(),
		"missions": missions,
		"mission_count": missions.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"max_intensity": max_intensity,
		"boss_profiles": boss_profiles,
		"hazard_profiles": hazard_profiles,
	}


func _chaos3d_dressing_color(family: String, seed: int, accent: Color, trim: Color, horizon: Color, floor_base: Color) -> Color:
	match family:
		"floor_tile":
			return floor_base.lerp(accent.darkened(0.18), 0.18 + float(seed % 3) * 0.06)
		"bleacher":
			return Color("1d2735").lerp(horizon, 0.10 + float(seed % 4) * 0.035)
		"crowd_card":
			var crowd_colors: Array[Color] = [accent, trim, horizon, Color("b8ff65"), Color("ff6b57")]
			return crowd_colors[seed % crowd_colors.size()].darkened(0.10)
		"poster_stack":
			var poster_colors: Array[Color] = [Color("57e3ff"), Color("ff5fd2"), Color("ffc857"), Color("b8ff65")]
			return poster_colors[seed % poster_colors.size()]
		"truss":
			return Color("d0d7e6").darkened(0.36).lerp(trim, 0.18)
		"drop_light":
			return trim.lightened(0.08) if seed % 2 == 0 else accent.lightened(0.08)
		"gate":
			return Color("273448").lerp(accent, 0.16)
		"gate_sign":
			return horizon.lightened(0.05)
		_:
			return Color("273448")


func _chaos3d_dressing_emission(family: String, seed: int, pulse: float, intensity_boost: float) -> float:
	match family:
		"floor_tile":
			return 0.05 + float(seed % 2) * 0.03 + intensity_boost * 0.08
		"crowd_card":
			return 0.10 + pulse * 0.10 + intensity_boost * 0.16
		"poster_stack":
			return 0.22 + pulse * 0.18 + intensity_boost * 0.18
		"drop_light":
			return 0.54 + pulse * 0.42 + intensity_boost * 0.34
		"gate_sign":
			return 0.32 + pulse * 0.22 + intensity_boost * 0.24
		_:
			return 0.03 + intensity_boost * 0.05


func _visible_chaos3d_dressing_count() -> int:
	var count := 0
	for node in chaos3d_dressing_nodes:
		var dressing_node: MeshInstance3D = node
		if dressing_node.visible:
			count += 1
	return count


func _sync_chaos3d_debris(force: bool = false) -> void:
	for index in range(chaos3d_debris_nodes.size()):
		var debris_node := chaos3d_debris_nodes[index]
		if index >= debris_shards.size():
			debris_node.visible = false
			continue
		var shard: Dictionary = debris_shards[index]
		var life := clampf(float(shard.get("life", 0.0)), 0.0, 1.0)
		var material := str(shard.get("material", "generic"))
		if life <= 0.025:
			debris_node.visible = false
			continue
		if force or str(debris_node.get_meta("debris_material", "")) != material:
			debris_node.mesh = _chaos3d_debris_mesh(material)
			debris_node.set_meta("debris_material", material)
		var pos2: Vector2 = shard.get("pos", Vector2.ZERO)
		var shard_velocity: Vector2 = shard.get("vel", Vector2.ZERO)
		var lift := clampf(life * 0.78 + absf(shard_velocity.y) / 760.0, 0.08, 0.96)
		debris_node.visible = true
		debris_node.position = _arena_to_3d(pos2, lift)
		debris_node.rotation = Vector3(
			float(shard.get("rotation", 0.0)) * 0.16,
			float(shard.get("rotation", 0.0)) + float(index) * 0.31,
			float(shard.get("spin", 0.0)) * 0.14 + mission_time
		)
		var size := clampf(float(shard.get("size", 12.0)) / 18.0, 0.36, 1.34)
		debris_node.scale = _chaos3d_debris_scale(material, size, life)
		var shard_color: Color = shard.get("color", Color("f5f7fc"))
		var secondary: Color = shard.get("secondary_color", Color(0.0, 0.0, 0.0, 0.0))
		if secondary.a > 0.0 and index % 3 == 1:
			shard_color = shard_color.lerp(secondary, 0.42)
		debris_node.material_override = _chaos3d_material("debris_%s_%s" % [material, index % 9], _chaos3d_debris_color(material, shard_color, life), 0.62, _chaos3d_debris_emission(material, life))


func _visible_chaos3d_debris_count() -> int:
	var count := 0
	for node in chaos3d_debris_nodes:
		var debris_node: MeshInstance3D = node
		if debris_node.visible:
			count += 1
	return count


func _arena_to_3d(position: Vector2, y_height: float = 0.0) -> Vector3:
	var nx := clampf((position.x - ARENA_RECT.position.x) / ARENA_RECT.size.x, 0.0, 1.0)
	var nz := clampf((position.y - ARENA_RECT.position.y) / ARENA_RECT.size.y, 0.0, 1.0)
	return Vector3((nx - 0.5) * 15.2, y_height, (nz - 0.5) * 6.8)


func _chaos3d_prop_height(kind: String) -> float:
	match kind:
		"street_sign", "lamp":
			return 0.88
		"vending", "speaker_box", "screen", "arcade_cabinet", "neon_totem", "camera_tripod":
			return 0.62
		"bench", "cart", "food_tray", "laundry_cart", "office_chair":
			return 0.36
		"gym_bag", "toy_block":
			return 0.34
		_:
			return 0.42


func _chaos3d_prop_mesh(kind: String) -> Mesh:
	if chaos3d_prop_meshes.has(kind):
		return chaos3d_prop_meshes[kind]
	var mesh: Mesh
	match kind:
		"barrel", "trashcan":
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.34
			cylinder.bottom_radius = 0.34
			cylinder.height = 0.86
			cylinder.radial_segments = 18
			mesh = cylinder
		"bench":
			var box := BoxMesh.new()
			box.size = Vector3(1.52, 0.34, 0.54)
			mesh = box
		"screen", "street_sign":
			var panel := BoxMesh.new()
			panel.size = Vector3(0.82, 0.92, 0.16)
			mesh = panel
		"cone":
			var cone := CylinderMesh.new()
			cone.top_radius = 0.06
			cone.bottom_radius = 0.36
			cone.height = 0.78
			cone.radial_segments = 16
			mesh = cone
		"vending", "speaker_box", "arcade_cabinet":
			var cabinet := BoxMesh.new()
			cabinet.size = Vector3(0.72, 1.12, 0.48)
			mesh = cabinet
		"office_chair":
			var chair := CylinderMesh.new()
			chair.top_radius = 0.38
			chair.bottom_radius = 0.30
			chair.height = 0.46
			chair.radial_segments = 10
			mesh = chair
		"gym_bag":
			var bag := SphereMesh.new()
			bag.radius = 0.42
			bag.height = 0.58
			bag.radial_segments = 12
			bag.rings = 6
			mesh = bag
		"food_tray":
			var tray := BoxMesh.new()
			tray.size = Vector3(0.92, 0.16, 0.58)
			mesh = tray
		"laundry_cart":
			var laundry := BoxMesh.new()
			laundry.size = Vector3(1.16, 0.74, 0.78)
			mesh = laundry
		"neon_totem", "camera_tripod":
			var totem := CylinderMesh.new()
			totem.top_radius = 0.14
			totem.bottom_radius = 0.24
			totem.height = 1.26
			totem.radial_segments = 12
			mesh = totem
		"lamp":
			var lamp := CylinderMesh.new()
			lamp.top_radius = 0.09
			lamp.bottom_radius = 0.12
			lamp.height = 1.52
			lamp.radial_segments = 12
			mesh = lamp
		"plant":
			var sphere := SphereMesh.new()
			sphere.radius = 0.42
			sphere.height = 0.62
			sphere.radial_segments = 14
			sphere.rings = 7
			mesh = sphere
		"cart":
			var cart := BoxMesh.new()
			cart.size = Vector3(1.08, 0.56, 0.74)
			mesh = cart
		"foam_cube":
			var foam := BoxMesh.new()
			foam.size = Vector3(0.72, 0.72, 0.72)
			mesh = foam
		"toy_block":
			var block := BoxMesh.new()
			block.size = Vector3(0.82, 0.82, 0.82)
			mesh = block
		_:
			var crate := BoxMesh.new()
			crate.size = Vector3(0.62, 0.62, 0.62)
			mesh = crate
	chaos3d_prop_meshes[kind] = mesh
	return mesh


func _chaos3d_npc_mesh(archetype: String, is_boss: bool) -> Mesh:
	var key := "boss" if is_boss else archetype
	if chaos3d_npc_meshes.has(key):
		return chaos3d_npc_meshes[key]
	var mesh: Mesh
	if is_boss:
		var boss := CylinderMesh.new()
		boss.top_radius = 0.46
		boss.bottom_radius = 0.58
		boss.height = 1.22
		boss.radial_segments = 18
		mesh = boss
	else:
		match archetype:
			"runner":
				var capsule := CapsuleMesh.new()
				capsule.radius = 0.22
				capsule.height = 1.12
				mesh = capsule
			"hype":
				var sphere := SphereMesh.new()
				sphere.radius = 0.34
				sphere.height = 0.84
				sphere.radial_segments = 14
				sphere.rings = 7
				mesh = sphere
			"guard":
				var guard := CylinderMesh.new()
				guard.top_radius = 0.28
				guard.bottom_radius = 0.34
				guard.height = 1.08
				guard.radial_segments = 14
				mesh = guard
			"thrower":
				var thrower := CylinderMesh.new()
				thrower.top_radius = 0.24
				thrower.bottom_radius = 0.32
				thrower.height = 1.06
				thrower.radial_segments = 12
				mesh = thrower
			"vendor":
				var vendor := BoxMesh.new()
				vendor.size = Vector3(0.54, 0.92, 0.42)
				mesh = vendor
			"referee":
				var referee := CapsuleMesh.new()
				referee.radius = 0.30
				referee.height = 1.18
				mesh = referee
			"camera_fan":
				var fan := SphereMesh.new()
				fan.radius = 0.30
				fan.height = 0.92
				fan.radial_segments = 14
				fan.rings = 7
				mesh = fan
			_:
				var default_capsule := CapsuleMesh.new()
				default_capsule.radius = 0.26
				default_capsule.height = 1.04
				mesh = default_capsule
	chaos3d_npc_meshes[key] = mesh
	return mesh


func _chaos3d_hazard_mesh(hazard_type: String) -> Mesh:
	if chaos3d_hazard_meshes.has(hazard_type):
		return chaos3d_hazard_meshes[hazard_type]
	var mesh: Mesh
	match hazard_type:
		"security_beam":
			var beam := BoxMesh.new()
			beam.size = Vector3(2.6, 0.12, 0.18)
			mesh = beam
		"spill_zone":
			var spill := CylinderMesh.new()
			spill.top_radius = 0.82
			spill.bottom_radius = 0.82
			spill.height = 0.08
			spill.radial_segments = 28
			mesh = spill
		"hype_speaker":
			var speaker := BoxMesh.new()
			speaker.size = Vector3(0.78, 0.34, 0.78)
			mesh = speaker
		"shockwave_pad":
			var pad := CylinderMesh.new()
			pad.top_radius = 0.68
			pad.bottom_radius = 0.80
			pad.height = 0.16
			pad.radial_segments = 20
			mesh = pad
		_:
			var sphere := SphereMesh.new()
			sphere.radius = 0.8
			sphere.height = 1.6
			mesh = sphere
	chaos3d_hazard_meshes[hazard_type] = mesh
	return mesh


func _chaos3d_debris_mesh(material: String) -> Mesh:
	if chaos3d_debris_meshes.has(material):
		return chaos3d_debris_meshes[material]
	var mesh: Mesh
	match material:
		"glass":
			var glass := BoxMesh.new()
			glass.size = Vector3(0.36, 0.025, 0.12)
			mesh = glass
		"metal":
			var metal := BoxMesh.new()
			metal.size = Vector3(0.30, 0.055, 0.22)
			mesh = metal
		"wood":
			var wood := BoxMesh.new()
			wood.size = Vector3(0.48, 0.045, 0.13)
			mesh = wood
		"rubber":
			var rubber := SphereMesh.new()
			rubber.radius = 0.16
			rubber.height = 0.22
			rubber.radial_segments = 8
			rubber.rings = 4
			mesh = rubber
		_:
			var generic := BoxMesh.new()
			generic.size = Vector3(0.24, 0.08, 0.18)
			mesh = generic
	chaos3d_debris_meshes[material] = mesh
	return mesh


func _chaos3d_prop_scale(kind: String, prop: Dictionary) -> Vector3:
	var hp_ratio := clampf(float(prop.get("hp", 1)) / maxf(float(prop.get("max_hp", 1)), 1.0), 0.45, 1.15)
	var base := Vector3.ONE * hp_ratio
	match kind:
		"bench":
			base *= Vector3(1.5, 0.42, 0.58)
		"screen":
			base *= Vector3(0.82, 0.94, 0.28)
		"cone":
			base *= Vector3(0.48, 0.78, 0.48)
		"vending":
			base *= Vector3(0.82, 1.42, 0.56)
		"street_sign", "lamp":
			base *= Vector3(0.34, 1.82, 0.34)
		"cart":
			base *= Vector3(1.18, 0.68, 0.76)
		"foam_cube":
			base *= Vector3(0.72, 0.72, 0.72)
		"arcade_cabinet":
			base *= Vector3(0.88, 1.28, 0.58)
		"office_chair":
			base *= Vector3(0.72, 0.64, 0.72)
		"gym_bag":
			base *= Vector3(1.0, 0.66, 0.72)
		"food_tray":
			base *= Vector3(1.14, 0.22, 0.70)
		"laundry_cart":
			base *= Vector3(1.22, 0.78, 0.82)
		"neon_totem":
			base *= Vector3(0.40, 1.54, 0.40)
		"toy_block":
			base *= Vector3(0.86, 0.86, 0.86)
		"camera_tripod":
			base *= Vector3(0.34, 1.28, 0.34)
	return base


func _chaos3d_damage_scale(prop: Dictionary) -> Vector3:
	var damage_ratio := _prop_damage_ratio(prop)
	if damage_ratio <= 0.01:
		return Vector3.ONE
	return Vector3(1.0 + damage_ratio * 0.10, 1.0 - damage_ratio * 0.16, 1.0 + damage_ratio * 0.06)


func _chaos3d_debris_scale(material: String, size: float, life: float) -> Vector3:
	var fade := clampf(life, 0.18, 1.0)
	match material:
		"glass":
			return Vector3(size * 1.25, maxf(size * 0.18, 0.08), size * 0.56) * fade
		"metal":
			return Vector3(size * 0.95, size * 0.35, size * 0.78) * fade
		"wood":
			return Vector3(size * 1.45, size * 0.26, size * 0.42) * fade
		"rubber":
			return Vector3.ONE * size * 0.68 * fade
		_:
			return Vector3(size, size * 0.42, size * 0.72) * fade


func _chaos3d_debris_color(material: String, base_color: Color, life: float) -> Color:
	var color := base_color
	match material:
		"glass":
			color = Color("a7f3ff").lerp(base_color.lightened(0.2), 0.36)
		"metal":
			color = Color("d0d7e6").lerp(base_color, 0.34)
		"wood":
			color = Color("b8ff65").lerp(base_color, 0.40)
		"rubber":
			color = Color("ffc857").lerp(base_color, 0.48)
		_:
			pass
	return color.darkened((1.0 - clampf(life, 0.0, 1.0)) * 0.36)


func _chaos3d_debris_emission(material: String, life: float) -> float:
	match material:
		"glass":
			return 0.32 * clampf(life, 0.0, 1.0)
		"metal":
			return 0.18 * clampf(life, 0.0, 1.0)
		"rubber":
			return 0.12 * clampf(life, 0.0, 1.0)
		_:
			return 0.04 * clampf(life, 0.0, 1.0)


func _chaos3d_prop_color(kind: String, prop: Dictionary) -> Color:
	var base := Color("ffc857")
	match kind:
		"barrel":
			base = Color("ff6b57")
		"bench":
			base = Color("b8ff65")
		"screen":
			base = Color("57e3ff")
		"cone":
			base = Color("ff8a57")
		"trashcan":
			base = Color("8ca4b7")
		"vending":
			base = Color("ff5fd2")
		"speaker_box":
			base = Color("8c78ff")
		"street_sign", "lamp":
			base = Color("f5f7fc")
		"plant":
			base = Color("4bd86f")
		"foam_cube":
			base = Color("b8ff65")
		"arcade_cabinet":
			base = Color("8c78ff")
		"office_chair":
			base = Color("d0d7e6")
		"gym_bag":
			base = Color("ff6b57")
		"food_tray":
			base = Color("ffc857")
		"laundry_cart":
			base = Color("57e3ff")
		"neon_totem":
			base = Color("ff5fd2")
		"toy_block":
			base = Color("b8ff65")
		"camera_tripod":
			base = Color("f5f7fc")
	var max_hp := maxf(float(prop.get("max_hp", 1)), 1.0)
	var damage_ratio := clampf(1.0 - float(prop.get("hp", 1)) / max_hp, 0.0, 0.72)
	base = base.darkened(damage_ratio * 0.32).lerp(Color("ff6b57"), damage_ratio * 0.22)
	if bool(prop.get("carried", false)):
		base = base.lightened(0.18)
	if bool(prop.get("thrown", false)):
		base = base.lerp(Color("f5f7fc"), 0.22)
	return base


func _hazard_center_2d(hazard: Dictionary) -> Vector2:
	var hazard_type := str(hazard.get("type", "none"))
	if hazard_type == "security_beam":
		return Vector2(ARENA_RECT.get_center().x, float(hazard.get("beam_y", 522.0)))
	if hazard_type == "spill_zone":
		var zone: Rect2 = hazard.get("rect", Rect2())
		return zone.get_center()
	return hazard.get("pos", ARENA_RECT.get_center())


func _hazard_color_3d(hazard_type: String) -> Color:
	match hazard_type:
		"blast_barrel":
			return Color("ff6b57")
		"security_beam":
			return Color("57e3ff")
		"hype_speaker":
			return Color("b8ff65")
		"alarm_pulse":
			return Color("ffc857")
		"spill_zone":
			return Color("57e3ff")
		"shockwave_pad":
			return Color("ff5fd2")
	return Color("f5f7fc")


func _draw() -> void:
	var stage_ref := _display_stage()
	var palette := _map_palette(int(stage_ref.get("map_id", 1)))
	var sky: Color = palette.get("sky", Color("10141f"))
	var accent: Color = palette.get("accent", Color("57e3ff"))
	var trim: Color = palette.get("trim", Color("ffc857"))
	PremiumCanvas.draw_vertical_gradient(self, Rect2(Vector2.ZERO, Vector2(1280, 720)), sky.darkened(0.18), sky.lightened(0.08), 28)
	PremiumCanvas.draw_radial_glow(self, Vector2(1018, 118), 250.0, Color(trim.r, trim.g, trim.b, 0.16), 8)
	PremiumCanvas.draw_radial_glow(self, ARENA_RECT.get_center(), 440.0, Color(accent.r, accent.g, accent.b, 0.09), 8)
	PremiumCanvas.draw_light_beams(self, Vector2(720, 0), Color(trim.r, trim.g, trim.b, 0.045), 360.0, 520.0, 4)
	PremiumCanvas.draw_fine_noise(self, Vector2(1280, 720), Color(1.0, 1.0, 1.0, 0.025), 32.0, 1.0)
	PremiumCanvas.draw_depth_particles(self, Rect2(40.0, 78.0, 1200.0, 560.0), Color(trim.r, trim.g, trim.b, 0.065), mission_time, 42, 2.0)
	PremiumCanvas.draw_halftone_field(self, Rect2(824.0, 84.0, 348.0, 222.0), Color(accent.r, accent.g, accent.b, 0.062), mission_time, 12, 6, 7.0)
	PremiumCanvas.draw_confetti_stream(self, Rect2(44.0, 76.0, 1188.0, 540.0), [accent, trim, Color("ff6b57"), Color("b8ff65")], mission_time * 0.44, 50)
	PremiumCanvas.draw_neon_rain(self, Rect2(36.0, 72.0, 1208.0, 548.0), Color(accent.r, accent.g, accent.b, 0.065), mission_time * 0.74, 28)
	PremiumCanvas.draw_sticker_bomb(self, Rect2(54.0, 82.0, 1172.0, 520.0), [accent, trim, Color("ff6b57"), Color("b8ff65")], mission_time * 0.62, 30, 0.72)
	_draw_director_cinematic_pulse(accent, trim)
	PremiumCanvas.draw_parallax_silhouette(self, Rect2(0.0, 230.0, 1280.0, 190.0), Color(trim.r, trim.g, trim.b, 0.26), mission_time * 0.26, 3, 18)
	for band in range(5):
		var band_y := 92.0 + band * 40.0
		draw_rect(Rect2(70.0 + band * 18.0, band_y, 1020.0 - band * 36.0, 10.0), Color(accent.r, accent.g, accent.b, 0.04 + band * 0.012))
	for crowd in range(18):
		var x := 64.0 + float(crowd) * 66.0
		var y := 350.0 + sin(mission_time * 0.9 + crowd) * 5.0
		draw_circle(Vector2(x, y), 11.0, Color(0.0, 0.0, 0.0, 0.20))
		draw_rect(Rect2(x - 9.0, y + 10.0, 18.0, 28.0), Color(0.0, 0.0, 0.0, 0.15))
	var shake_offset := Vector2.ZERO
	if mode == "play" and screen_shake > 0.0:
		shake_offset = Vector2(sin(mission_time * 47.0), cos(mission_time * 41.0)) * screen_shake
	var highlighted_prop_index := -1
	if mode == "play" and not _has_held_prop():
		highlighted_prop_index = _nearest_grabbable_prop_index()
	draw_set_transform(shake_offset, 0.0, Vector2.ONE)
	if chaos3d_ready:
		var sandbox_rect := Rect2(ARENA_RECT.position - Vector2(34.0, 132.0), ARENA_RECT.size + Vector2(68.0, 164.0))
		_draw_chaos_3d_layer(sandbox_rect, accent, trim)
		draw_rect(sandbox_rect, Color("101821", 0.08))
		draw_rect(sandbox_rect, Color(accent.r, accent.g, accent.b, 0.42), false, 4.0)
		PremiumCanvas.draw_gloss_sweep(self, sandbox_rect, Color(1.0, 1.0, 1.0, 0.03), mission_time * 0.85, 360.0)
	else:
		PremiumCanvas.draw_neon_panel(self, ARENA_RECT.grow(8.0), Color("101821"), accent, Color(accent.r, accent.g, accent.b, 0.5), 4.0)
		PremiumCanvas.draw_marquee_lights(self, ARENA_RECT.grow(8.0), Color(trim.r, trim.g, trim.b, 0.20), mission_time, 32, 3.4)
		PremiumCanvas.draw_gloss_sweep(self, ARENA_RECT.grow(8.0), Color(1.0, 1.0, 1.0, 0.055), mission_time * 0.85, 310.0)
		PremiumCanvas.draw_corner_brackets(self, ARENA_RECT.grow(8.0), Color(trim.r, trim.g, trim.b, 0.24), 66.0, 5.0)
	draw_rect(Rect2(ARENA_RECT.position.x, ARENA_RECT.position.y - 14.0, ARENA_RECT.size.x, 14.0), Color("1d2735"))
	draw_rect(Rect2(ARENA_RECT.position.x - 14.0, ARENA_RECT.position.y, 14.0, ARENA_RECT.size.y), Color("1d2735"))
	draw_rect(Rect2(ARENA_RECT.end.x, ARENA_RECT.position.y, 14.0, ARENA_RECT.size.y), Color("1d2735"))
	if chaos3d_ready:
		PremiumCanvas.draw_depth_particles(self, ARENA_RECT.grow(20.0), Color(trim.r, trim.g, trim.b, 0.085), mission_time * 0.82, 22, 1.6)
	else:
		_draw_map_dressing(stage_ref)
		_draw_stage_setpiece_dressing(stage_ref, accent, trim)
		_draw_freeplay_preset_blueprints(accent, trim)
		_draw_director_milestone_slate(accent, trim)
		_draw_director_note_cards(accent, trim)
		_draw_store_showcase_marker(stage_ref, accent, trim)
		_draw_story_arc_card(stage_ref, accent, trim)
		_draw_mastery_contract_card(stage_ref, accent, trim)
		_draw_progression_map_strip(stage_ref, accent, trim)

	for hazard in hazards:
		if not bool(hazard.get("active", true)):
			continue
		_draw_hazard(hazard)

	for index in range(props.size()):
		var prop: Dictionary = props[index]
		if not bool(prop.get("active", false)):
			continue
		var prop_rect := _prop_rect(prop)
		_draw_prop(prop, prop_rect)
		if bool(prop.get("carried", false)):
			draw_rect(prop_rect.grow(5.0), Color(0.72, 1.0, 0.4, 0.26), false, 3.0)
			draw_line(player_pos + player_facing * 14.0, prop_rect.get_center(), Color(0.72, 1.0, 0.4, 0.22), 2.0)
		elif index == highlighted_prop_index:
			var highlight_alpha := 0.16 + 0.12 * (0.5 + 0.5 * sin(mission_time * 7.0))
			draw_rect(prop_rect.grow(6.0), Color(0.72, 1.0, 0.4, highlight_alpha), false, 4.0)
			draw_arc(prop_rect.get_center(), 26.0 + sin(mission_time * 6.0) * 2.0, 0.0, TAU, 24, Color(0.72, 1.0, 0.4, highlight_alpha * 0.9), 2.0)
		if bool(prop.get("thrown", false)):
			draw_rect(prop_rect.grow(4.0), Color(1.0, 1.0, 1.0, 0.18))

	for npc in npcs:
		if not bool(npc.get("active", false)):
			continue
		_draw_npc(npc)

	_draw_boss_focus()

	for ring in impact_rings:
		var ring_color: Color = ring.get("color", Color.WHITE)
		ring_color.a = minf(float(ring.get("life", 0.0)), 0.8)
		draw_arc(ring.get("pos", Vector2.ZERO), float(ring.get("radius", 0.0)), 0.0, TAU, 24, ring_color, 4.0)
	for shard in debris_shards:
		_draw_debris_shard(shard)
	_draw_break_material_feedback()
	_draw_style_rank_flare()

	var player_palette: Dictionary = _active_player_palette()
	PremiumCanvas.draw_shadow(self, player_pos + Vector2(0.0, 18.0), Vector2(74.0, 18.0), 0.28)
	PremiumCanvas.draw_radial_glow(self, player_pos, 72.0, Color(player_palette.get("accent", Color("ff5fd2")).r, player_palette.get("accent", Color("ff5fd2")).g, player_palette.get("accent", Color("ff5fd2")).b, 0.14), 5)
	if mode == "play" and player_facing.length() > 0.01:
		PremiumCanvas.draw_action_trails(self, player_pos, -player_facing, Color(player_palette.get("accent", Color("ff5fd2")).r, player_palette.get("accent", Color("ff5fd2")).g, player_palette.get("accent", Color("ff5fd2")).b, 0.19), mission_time, 3, 52.0)
		PremiumCanvas.draw_star_sparkle(self, player_pos + player_facing * 34.0 + Vector2(0.0, -18.0), 10.0, Color("b8ff65", 0.24), mission_time * 1.8, 4)
	PremiumCanvas.draw_capsule(self, player_pos + Vector2(-24.0, -1.0), Vector2(12.0, 42.0), player_palette.get("accent", Color("ff5fd2")), Color("10141f"), 2.0)
	PremiumCanvas.draw_capsule(self, player_pos + Vector2(24.0, 3.0), Vector2(12.0, 42.0), player_palette.get("accent", Color("ff5fd2")).darkened(0.08), Color("10141f"), 2.0)
	draw_rect(Rect2(player_pos.x - 18.0, player_pos.y - 20.0, 36.0, 40.0), player_palette.get("body", Color("57e3ff")))
	PremiumCanvas.draw_gloss_sweep(self, Rect2(player_pos.x - 18.0, player_pos.y - 20.0, 36.0, 40.0), Color(1.0, 1.0, 1.0, 0.14), mission_time * 1.7, 28.0)
	draw_rect(Rect2(player_pos.x - 18.0, player_pos.y - 20.0, 36.0, 40.0), Color("10141f"), false, 3.0)
	draw_rect(Rect2(player_pos.x - 10.0, player_pos.y - 5.0, 20.0, 5.0), Color(1.0, 1.0, 1.0, 0.16))
	draw_rect(Rect2(player_pos.x - 18.0, player_pos.y + 18.0, 18.0, 7.0), player_palette.get("accent", Color("ff5fd2")).darkened(0.18))
	draw_rect(Rect2(player_pos.x, player_pos.y + 18.0, 18.0, 7.0), player_palette.get("accent", Color("ff5fd2")).darkened(0.12))
	draw_circle(player_pos + Vector2(0.0, -26.0), 14.0, player_palette.get("accent", Color("ff5fd2")))
	draw_circle(player_pos + Vector2(0.0, -26.0), 16.0, Color("10141f"), false, 3.0)
	draw_circle(player_pos + Vector2(-5.0, -28.0), 2.4, Color("f5f7fc"))
	draw_circle(player_pos + Vector2(5.0, -28.0), 2.4, Color("f5f7fc"))
	draw_line(player_pos, player_pos + player_facing * 28.0, Color("b8ff65"), 3.0)

	if _mission_type() == "escape":
		var exit_color := Color("ffc857") if chaos_score >= int(active_stage.get("escape_threshold", 0)) else Color("666a78")
		draw_rect(EXIT_RECT, exit_color)

	_draw_runtime_gauges()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	PremiumCanvas.draw_letterbox_vignette(self, Vector2(1280, 720), Color(0.0, 0.0, 0.0, 0.16))
	_draw_store_portrait_showcase_tail(stage_ref, accent, trim)

	if flash_alpha > 0.0:
		var overlay := flash_color
		overlay.a = flash_alpha
		draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), overlay)
	_draw_critical_feedback()


func _draw_store_portrait_showcase_tail(stage: Dictionary, accent: Color, trim: Color) -> void:
	if not store_capture_enabled:
		return
	var viewport_size := get_viewport_rect().size
	if viewport_size.y <= 760.0:
		return
	var tail_rect := Rect2(0.0, 720.0, 1280.0, viewport_size.y - 720.0)
	var palette := _map_palette(int(stage.get("map_id", 1)))
	var base: Color = palette.get("base", Color("10141f"))
	var tail_bottom := Color("1d2735").lerp(base.lightened(0.12), 0.45)
	PremiumCanvas.draw_vertical_gradient(self, tail_rect, base.darkened(0.10), tail_bottom, 28)
	PremiumCanvas.draw_floor_grid(self, tail_rect, Color(1.0, 1.0, 1.0, 0.018), Color(accent.r, accent.g, accent.b, 0.055), 112.0)
	PremiumCanvas.draw_radial_glow(self, Vector2(188.0, tail_rect.position.y + 238.0), 330.0, Color(accent.r, accent.g, accent.b, 0.13), 7)
	PremiumCanvas.draw_radial_glow(self, Vector2(1050.0, tail_rect.position.y + 590.0), 420.0, Color(trim.r, trim.g, trim.b, 0.12), 7)
	PremiumCanvas.draw_depth_particles(self, tail_rect.grow(-30.0), Color(trim.r, trim.g, trim.b, 0.06), mission_time * 0.68, 52, 2.0)
	PremiumCanvas.draw_neon_rain(self, tail_rect.grow(-24.0), Color(accent.r, accent.g, accent.b, 0.055), mission_time * 0.42, 30)
	for rail in range(6):
		var bottom_x := 78.0 + float(rail) * 224.0
		draw_line(Vector2(640.0, 722.0), Vector2(bottom_x, viewport_size.y - 74.0), Color(accent.r, accent.g, accent.b, 0.070), 2.6)
	var signal_colors: Array[Color] = [accent, trim, Color("ff6b57"), Color("b8ff65"), Color("ffc857")]
	for lane in range(5):
		var lane_y := tail_rect.position.y + 84.0 + float(lane) * 214.0
		var width := 1030.0 - float(lane % 2) * 120.0
		var deck_rect := Rect2(640.0 - width * 0.5, lane_y, width, 116.0)
		draw_rect(Rect2(deck_rect.position + Vector2(10.0, 12.0), deck_rect.size), Color(0.0, 0.0, 0.0, 0.18))
		draw_rect(deck_rect, Color(0.04, 0.06, 0.10, 0.56))
		draw_rect(deck_rect, Color(accent.r, accent.g, accent.b, 0.24), false, 3.0)
		PremiumCanvas.draw_gloss_sweep(self, deck_rect, Color(1.0, 1.0, 1.0, 0.065), mission_time + float(lane), 260.0)
		for slot in range(5):
			var slot_rect := Rect2(deck_rect.position.x + 32.0 + float(slot) * ((deck_rect.size.x - 154.0) / 4.0), deck_rect.position.y + 20.0, 90.0, 76.0)
			var signal_color := signal_colors[(lane + slot) % signal_colors.size()]
			draw_rect(Rect2(slot_rect.position + Vector2(5.0, 6.0), slot_rect.size), Color(0.0, 0.0, 0.0, 0.16))
			draw_rect(slot_rect, Color(signal_color.r, signal_color.g, signal_color.b, 0.14))
			draw_rect(slot_rect, Color(signal_color.r, signal_color.g, signal_color.b, 0.26), false, 2.0)
			draw_circle(slot_rect.get_center(), 24.0, Color(signal_color.r, signal_color.g, signal_color.b, 0.12))
			draw_arc(slot_rect.get_center(), 34.0 + sin(mission_time * 1.8 + slot + lane) * 2.0, 0.0, TAU, 24, Color(signal_color.r, signal_color.g, signal_color.b, 0.22), 2.0)
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				(current_stage_id * 19 + lane * 31 + slot * 13) % 180,
				slot_rect.grow(-14.0),
				Color(1.0, 1.0, 1.0, 0.34)
			)
		for pulse in range(4):
			var pulse_center := deck_rect.position + Vector2(deck_rect.size.x - 92.0 + float(pulse % 2) * 34.0, 28.0 + float(int(pulse / 2)) * 46.0)
			draw_circle(pulse_center, 7.0, Color(trim.r, trim.g, trim.b, 0.34 + 0.16 * sin(mission_time * 2.0 + pulse)))
			draw_circle(pulse_center, 13.0, Color(accent.r, accent.g, accent.b, 0.12), false, 2.0)
	var control_panel := Rect2(74.0, viewport_size.y - 300.0, 1132.0, 206.0)
	draw_rect(Rect2(control_panel.position + Vector2(10.0, 12.0), control_panel.size), Color(0.0, 0.0, 0.0, 0.22))
	draw_rect(control_panel, Color(0.04, 0.06, 0.10, 0.68))
	draw_rect(control_panel, Color(trim.r, trim.g, trim.b, 0.24), false, 3.0)
	PremiumCanvas.draw_radial_glow(self, control_panel.position + Vector2(170.0, 102.0), 138.0, Color(accent.r, accent.g, accent.b, 0.12), 5)
	draw_circle(control_panel.position + Vector2(172.0, 104.0), 58.0, Color(accent.r, accent.g, accent.b, 0.13))
	draw_circle(control_panel.position + Vector2(172.0, 104.0), 58.0, Color(accent.r, accent.g, accent.b, 0.32), false, 4.0)
	draw_circle(control_panel.position + Vector2(172.0, 104.0) + Vector2(cos(mission_time * 1.4), sin(mission_time * 1.2)) * 18.0, 20.0, Color("f5f7fc", 0.28))
	var button_colors: Array[Color] = [accent, trim, Color("ff6b57"), Color("b8ff65")]
	for button in range(4):
		var button_center := control_panel.position + Vector2(812.0 + float(button % 2) * 92.0, 70.0 + float(int(button / 2)) * 78.0)
		var color := button_colors[button]
		draw_circle(button_center + Vector2(5.0, 7.0), 31.0, Color(0.0, 0.0, 0.0, 0.22))
		draw_circle(button_center, 31.0, Color(color.r, color.g, color.b, 0.35))
		draw_circle(button_center, 43.0, Color(color.r, color.g, color.b, 0.16), false, 3.0)
	for meter in range(8):
		var meter_rect := Rect2(control_panel.position.x + 336.0 + float(meter) * 46.0, control_panel.position.y + 58.0, 22.0, 92.0)
		var fill_height := 24.0 + float((meter * 17 + current_stage_id * 9) % 56)
		draw_rect(meter_rect, Color(1.0, 1.0, 1.0, 0.055))
		draw_rect(Rect2(meter_rect.position.x, meter_rect.end.y - fill_height, meter_rect.size.x, fill_height), Color(accent.r, accent.g, accent.b, 0.22 + float(meter % 3) * 0.05))
		draw_rect(meter_rect, Color(trim.r, trim.g, trim.b, 0.16), false, 1.6)


func _draw_prop(prop: Dictionary, prop_rect: Rect2) -> void:
	var kind := str(prop.get("kind", "crate"))
	var color := _prop_color(kind)
	if bool(prop.get("carried", false)):
		color = color.lightened(0.15)
	PremiumCanvas.draw_shadow(self, prop_rect.get_center() + Vector2(5.0, 9.0), Vector2(prop_rect.size.x + 20.0, prop_rect.size.y + 12.0), 0.22)
	if bool(prop.get("carried", false)) or bool(prop.get("thrown", false)):
		PremiumCanvas.draw_radial_glow(self, prop_rect.get_center(), maxf(prop_rect.size.x, prop_rect.size.y) * 0.9, Color(color.r, color.g, color.b, 0.14), 4)
		PremiumCanvas.draw_action_trails(self, prop_rect.get_center(), Vector2(1.0, -0.15), Color(color.r, color.g, color.b, 0.18), mission_time, 3, 46.0)
		PremiumCanvas.draw_star_sparkle(self, prop_rect.position + Vector2(prop_rect.size.x * 0.78, prop_rect.size.y * 0.16), 9.0, Color(1.0, 1.0, 1.0, 0.22), mission_time + prop_rect.position.x * 0.01, 4)
	match kind:
		"barrel":
			draw_rect(prop_rect, color)
			draw_rect(Rect2(prop_rect.position.x + 6.0, prop_rect.position.y + 10.0, prop_rect.size.x - 12.0, 8.0), Color(0.06, 0.08, 0.12, 0.22))
			draw_rect(Rect2(prop_rect.position.x + 6.0, prop_rect.end.y - 18.0, prop_rect.size.x - 12.0, 8.0), Color(0.06, 0.08, 0.12, 0.22))
			draw_circle(prop_rect.get_center(), 5.0, Color(1.0, 1.0, 1.0, 0.20))
		"bench":
			draw_rect(Rect2(prop_rect.position.x, prop_rect.position.y + 12.0, prop_rect.size.x, 18.0), color)
			draw_rect(Rect2(prop_rect.position.x + 10.0, prop_rect.position.y + 28.0, 10.0, 24.0), color.darkened(0.18))
			draw_rect(Rect2(prop_rect.end.x - 20.0, prop_rect.position.y + 28.0, 10.0, 24.0), color.darkened(0.18))
			draw_rect(Rect2(prop_rect.position.x + 8.0, prop_rect.position.y + 17.0, prop_rect.size.x - 16.0, 5.0), Color(1.0, 1.0, 1.0, 0.18))
		"screen":
			draw_rect(prop_rect, color)
			draw_rect(prop_rect.grow(-8.0), Color("0f141c"))
			draw_rect(prop_rect.grow(-16.0), Color(0.34, 0.88, 1.0, 0.24))
			PremiumCanvas.draw_gloss_sweep(self, prop_rect.grow(-12.0), Color(1.0, 1.0, 1.0, 0.14), mission_time * 1.2, 30.0)
		"cone":
			var points := PackedVector2Array([
				Vector2(prop_rect.position.x + prop_rect.size.x * 0.5, prop_rect.position.y),
				Vector2(prop_rect.end.x, prop_rect.end.y),
				Vector2(prop_rect.position.x, prop_rect.end.y),
			])
			draw_colored_polygon(points, color)
			draw_rect(Rect2(prop_rect.position.x + 6.0, prop_rect.position.y + 22.0, prop_rect.size.x - 12.0, 6.0), Color(0.96, 0.97, 0.99, 0.35))
			draw_rect(Rect2(prop_rect.position.x + 4.0, prop_rect.end.y - 7.0, prop_rect.size.x - 8.0, 5.0), Color("10141f", 0.28))
		"trashcan":
			draw_rect(Rect2(prop_rect.position + Vector2(4.0, 0.0), prop_rect.size - Vector2(8.0, 0.0)), color.darkened(0.08))
			draw_rect(Rect2(prop_rect.position.x + 4.0, prop_rect.position.y + 2.0, prop_rect.size.x - 8.0, 7.0), Color("f5f7fc", 0.28))
			for rib in range(3):
				var rib_x := prop_rect.position.x + 10.0 + float(rib) * maxf(prop_rect.size.x / 4.0, 6.0)
				draw_line(Vector2(rib_x, prop_rect.position.y + 9.0), Vector2(rib_x - 2.0, prop_rect.end.y - 5.0), Color("10141f", 0.20), 2.0)
		"vending":
			draw_rect(prop_rect, color)
			draw_rect(Rect2(prop_rect.position.x + 6.0, prop_rect.position.y + 8.0, prop_rect.size.x - 16.0, prop_rect.size.y * 0.42), Color("0f141c"))
			draw_rect(Rect2(prop_rect.end.x - 13.0, prop_rect.position.y + 10.0, 7.0, prop_rect.size.y - 20.0), Color("ffc857", 0.58))
			for slot in range(3):
				draw_rect(Rect2(prop_rect.position.x + 10.0, prop_rect.position.y + 12.0 + float(slot) * 8.0, prop_rect.size.x - 30.0, 3.0), Color("57e3ff", 0.28))
		"speaker_box":
			draw_rect(prop_rect, color.darkened(0.08))
			draw_circle(prop_rect.get_center() + Vector2(0.0, -8.0), minf(prop_rect.size.x, prop_rect.size.y) * 0.22, Color("10141f", 0.52))
			draw_circle(prop_rect.get_center() + Vector2(0.0, 11.0), minf(prop_rect.size.x, prop_rect.size.y) * 0.28, Color("10141f", 0.58))
			draw_circle(prop_rect.get_center() + Vector2(0.0, 11.0), minf(prop_rect.size.x, prop_rect.size.y) * 0.12, Color("b8ff65", 0.32))
		"street_sign":
			draw_rect(Rect2(prop_rect.get_center().x - 3.0, prop_rect.position.y + 8.0, 6.0, prop_rect.size.y - 4.0), Color("f5f7fc", 0.72))
			draw_rect(Rect2(prop_rect.position.x, prop_rect.position.y + 4.0, prop_rect.size.x, 15.0), color)
			draw_rect(Rect2(prop_rect.position.x + 4.0, prop_rect.position.y + 8.0, prop_rect.size.x - 8.0, 3.0), Color("10141f", 0.24))
		"cart":
			draw_rect(Rect2(prop_rect.position.x + 4.0, prop_rect.position.y + 8.0, prop_rect.size.x - 8.0, prop_rect.size.y - 16.0), color.darkened(0.08), false, 3.0)
			for bar in range(3):
				var y := prop_rect.position.y + 12.0 + float(bar) * 8.0
				draw_line(Vector2(prop_rect.position.x + 7.0, y), Vector2(prop_rect.end.x - 7.0, y), color.lightened(0.2), 2.0)
			draw_line(prop_rect.position + Vector2(3.0, 10.0), prop_rect.position + Vector2(-9.0, 2.0), color.lightened(0.12), 3.0)
			draw_circle(prop_rect.position + Vector2(10.0, prop_rect.size.y - 4.0), 4.0, Color("10141f", 0.72))
			draw_circle(prop_rect.end - Vector2(10.0, 4.0), 4.0, Color("10141f", 0.72))
		"lamp":
			draw_rect(Rect2(prop_rect.get_center().x - 3.0, prop_rect.position.y + 12.0, 6.0, prop_rect.size.y - 10.0), color.darkened(0.2))
			draw_circle(prop_rect.position + Vector2(prop_rect.size.x * 0.5, 10.0), 10.0, Color("ffc857", 0.78))
			PremiumCanvas.draw_radial_glow(self, prop_rect.position + Vector2(prop_rect.size.x * 0.5, 10.0), 38.0, Color("ffc857", 0.18), 4)
		"plant":
			draw_rect(Rect2(prop_rect.position.x + 8.0, prop_rect.end.y - 18.0, prop_rect.size.x - 16.0, 16.0), color.darkened(0.24))
			for leaf in range(5):
				var angle := -1.2 + float(leaf) * 0.6
				var leaf_start := prop_rect.get_center() + Vector2(0.0, 2.0)
				draw_line(leaf_start, leaf_start + Vector2(cos(angle), sin(angle)) * 22.0, Color("b8ff65", 0.78), 5.0)
		"foam_cube":
			draw_rect(prop_rect, color)
			draw_rect(prop_rect.grow(-5.0), color.lightened(0.18))
			draw_line(prop_rect.position + Vector2(8.0, 8.0), prop_rect.end - Vector2(8.0, 8.0), Color("10141f", 0.14), 2.0)
		"arcade_cabinet":
			draw_rect(prop_rect, color.darkened(0.05))
			draw_rect(Rect2(prop_rect.position.x + 7.0, prop_rect.position.y + 8.0, prop_rect.size.x - 14.0, prop_rect.size.y * 0.36), Color("10141f"))
			draw_circle(prop_rect.position + Vector2(prop_rect.size.x * 0.32, prop_rect.size.y * 0.72), 4.0, Color("ffc857", 0.82))
			draw_circle(prop_rect.position + Vector2(prop_rect.size.x * 0.58, prop_rect.size.y * 0.70), 4.0, Color("ff5fd2", 0.82))
		"office_chair":
			draw_circle(prop_rect.get_center() + Vector2(0.0, -3.0), minf(prop_rect.size.x, prop_rect.size.y) * 0.34, color)
			draw_rect(Rect2(prop_rect.position.x + 7.0, prop_rect.get_center().y, prop_rect.size.x - 14.0, 8.0), color.darkened(0.18))
			for wheel in range(3):
				draw_circle(prop_rect.position + Vector2(9.0 + float(wheel) * 9.0, prop_rect.end.y - 3.0), 3.0, Color("10141f", 0.62))
		"gym_bag":
			draw_rect(prop_rect.grow(-2.0), color, false, 5.0)
			draw_arc(prop_rect.get_center() + Vector2(0.0, -2.0), prop_rect.size.x * 0.32, PI, TAU, 14, Color("ffc857", 0.54), 3.0)
		"food_tray":
			draw_rect(prop_rect, color.darkened(0.05))
			draw_rect(prop_rect.grow(-5.0), Color("ff6b57", 0.22))
			for cup in range(3):
				draw_circle(prop_rect.position + Vector2(12.0 + float(cup) * 12.0, prop_rect.size.y * 0.5), 4.0, Color("f5f7fc", 0.42))
		"laundry_cart":
			draw_rect(prop_rect, color.darkened(0.10), false, 3.0)
			for bar in range(4):
				var x := prop_rect.position.x + 8.0 + float(bar) * maxf(prop_rect.size.x / 5.0, 7.0)
				draw_line(Vector2(x, prop_rect.position.y + 5.0), Vector2(x - 3.0, prop_rect.end.y - 7.0), Color("f5f7fc", 0.30), 2.0)
			draw_circle(prop_rect.position + Vector2(9.0, prop_rect.size.y - 4.0), 4.0, Color("10141f", 0.70))
			draw_circle(prop_rect.end - Vector2(9.0, 4.0), 4.0, Color("10141f", 0.70))
		"neon_totem":
			draw_rect(Rect2(prop_rect.get_center().x - 4.0, prop_rect.position.y + 4.0, 8.0, prop_rect.size.y - 8.0), color)
			for pip in range(4):
				draw_circle(prop_rect.position + Vector2(prop_rect.size.x * 0.5, 10.0 + float(pip) * 12.0), 5.0, Color("b8ff65", 0.52))
			PremiumCanvas.draw_radial_glow(self, prop_rect.get_center(), 42.0, Color(color.r, color.g, color.b, 0.16), 4)
		"toy_block":
			draw_rect(prop_rect, color)
			draw_rect(prop_rect.grow(-6.0), color.lightened(0.15))
			draw_circle(prop_rect.get_center(), 7.0, Color("57e3ff", 0.30))
		"camera_tripod":
			draw_rect(Rect2(prop_rect.get_center().x - 7.0, prop_rect.position.y + 4.0, 14.0, 12.0), Color("10141f", 0.74))
			for leg in [-1.0, 0.0, 1.0]:
				draw_line(prop_rect.get_center() + Vector2(0.0, 12.0), prop_rect.position + Vector2(prop_rect.size.x * (0.5 + leg * 0.32), prop_rect.size.y - 3.0), color, 2.4)
		_:
			draw_rect(prop_rect, color)
			draw_rect(prop_rect.grow(-8.0), Color(0.06, 0.08, 0.12, 0.16))
			draw_line(prop_rect.position + Vector2(8.0, 8.0), prop_rect.end - Vector2(8.0, 8.0), Color(1.0, 1.0, 1.0, 0.16), 3.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		_chaos_prop_atlas_cell(kind, prop),
		prop_rect.grow(-4.0),
		Color(1.0, 1.0, 1.0, 0.46)
	)
	if kind != "cone":
		PremiumCanvas.draw_gloss_sweep(self, prop_rect, Color(1.0, 1.0, 1.0, 0.10), mission_time + prop_rect.position.x * 0.01, maxf(28.0, prop_rect.size.x * 0.6))
		draw_rect(prop_rect, Color("10141f"), false, 2.0)
	_draw_prop_damage_overlay(prop, prop_rect)


func _draw_prop_damage_overlay(prop: Dictionary, prop_rect: Rect2) -> void:
	var kind := str(prop.get("kind", "crate"))
	var max_hp: int = max(1, int(prop.get("max_hp", prop.get("hp", 1))))
	var hp: int = int(prop.get("hp", max_hp))
	var damage_ratio := clampf(1.0 - float(hp) / float(max_hp), 0.0, 1.0)
	if damage_ratio <= 0.01:
		return
	var crack_color := Color("10141f", 0.22 + damage_ratio * 0.28)
	var center := prop_rect.get_center()
	for crack in range(3 + int(damage_ratio * 3.0)):
		var seed := float(crack) + prop_rect.position.x * 0.013 + prop_rect.position.y * 0.017
		var start := center + Vector2(sin(seed * 2.1), cos(seed * 1.7)).normalized() * minf(prop_rect.size.x, prop_rect.size.y) * 0.18
		var end := start + Vector2(cos(seed * 1.3), sin(seed * 1.9)) * (12.0 + 18.0 * damage_ratio)
		draw_line(start, end, crack_color, 2.0 + damage_ratio * 2.0)
	match _prop_material(kind):
		"glass":
			for glitch in range(3):
				var y := prop_rect.position.y + 9.0 + float(glitch) * 8.0
				draw_line(Vector2(prop_rect.position.x + 5.0, y), Vector2(prop_rect.end.x - 5.0, y + sin(mission_time * 8.0 + glitch) * 3.0), Color("57e3ff", 0.16 + damage_ratio * 0.26), 1.5)
			draw_rect(prop_rect.grow(-13.0), Color(1.0, 1.0, 1.0, damage_ratio * 0.07))
		"metal":
			for dent in range(2 + int(damage_ratio * 3.0)):
				var dent_center := prop_rect.position + Vector2(8.0 + float(dent % 3) * 10.0, 10.0 + float(dent / 3) * 12.0)
				draw_arc(dent_center, 5.0 + damage_ratio * 3.0, 0.0, PI, 12, Color("10141f", 0.18 + damage_ratio * 0.25), 2.0)
			draw_line(prop_rect.position + Vector2(5.0, prop_rect.size.y * 0.35), prop_rect.end - Vector2(5.0, prop_rect.size.y * 0.45), Color(1.0, 1.0, 1.0, damage_ratio * 0.12), 1.4)
		"wood":
			for splinter in range(2 + int(damage_ratio * 3.0)):
				var x := prop_rect.position.x + 7.0 + float(splinter) * maxf(prop_rect.size.x / 6.0, 4.0)
				draw_line(Vector2(x, prop_rect.position.y + 6.0), Vector2(x + sin(splinter) * 7.0, prop_rect.end.y - 5.0), Color("10141f", 0.12 + damage_ratio * 0.20), 1.5)
		"rubber":
			var squish := prop_rect.grow(4.0 + damage_ratio * 2.0)
			draw_arc(squish.get_center(), maxf(squish.size.x, squish.size.y) * 0.46, PI * 0.15, PI * 0.85, 18, Color(1.0, 1.0, 1.0, damage_ratio * 0.22), 2.0)
		_:
			pass
	if damage_ratio > 0.48:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			180 + int(prop_rect.position.x + prop_rect.position.y) % 36,
			prop_rect.grow(-8.0),
			Color(1.0, 1.0, 1.0, 0.20 + damage_ratio * 0.18)
		)


func _draw_debris_shard(shard: Dictionary) -> void:
	var pos: Vector2 = shard.get("pos", Vector2.ZERO)
	var shard_size: float = float(shard.get("size", 12.0))
	var color: Color = shard.get("color", Color("ffc857"))
	var life: float = clampf(float(shard.get("life", 0.0)), 0.0, 1.0)
	color.a = minf(color.a, life * 0.92)
	var rotation: float = float(shard.get("rotation", 0.0))
	var material := str(shard.get("material", "generic"))
	var dir := Vector2(cos(rotation), sin(rotation))
	var normal := Vector2(-dir.y, dir.x)
	var points := PackedVector2Array()
	match material:
		"wood":
			points = PackedVector2Array([
				pos + dir * shard_size * 1.35,
				pos + normal * shard_size * 0.20,
				pos - dir * shard_size * 1.0,
				pos - normal * shard_size * 0.16,
			])
		"metal":
			points = PackedVector2Array([
				pos + dir * shard_size * 0.92,
				pos + normal * shard_size * 0.66,
				pos - dir * shard_size * 0.84,
				pos - normal * shard_size * 0.52,
			])
		"glass":
			points = PackedVector2Array([
				pos + dir * shard_size * 1.1,
				pos + normal * shard_size * 0.34,
				pos - dir * shard_size * 0.46,
			])
		"rubber":
			points = PackedVector2Array([
				pos + dir * shard_size,
				pos + normal * shard_size * 0.48,
				pos - dir * shard_size * 0.72,
				pos - normal * shard_size * 0.30,
			])
		_:
			points = PackedVector2Array([
				pos + dir * shard_size,
				pos + normal * shard_size * 0.52,
				pos - dir * shard_size * 0.74,
				pos - normal * shard_size * 0.38,
			])
	draw_colored_polygon(points, color)
	for index in range(points.size()):
		draw_line(points[index], points[(index + 1) % points.size()], Color("10141f", color.a * 0.55), 1.5)
	if material == "glass":
		draw_line(pos - dir * shard_size * 0.35, pos + dir * shard_size * 0.82, Color(1.0, 1.0, 1.0, color.a * 0.50), 1.2)
	elif material == "metal":
		draw_line(pos - normal * shard_size * 0.35, pos + normal * shard_size * 0.48, Color(1.0, 1.0, 1.0, color.a * 0.30), 1.5)
	elif material == "wood":
		draw_line(pos - dir * shard_size * 0.72, pos + dir * shard_size * 0.95, Color("10141f", color.a * 0.24), 1.0)
	elif material == "rubber":
		draw_line(pos - normal * shard_size * 0.20, pos + normal * shard_size * 0.26, Color(1.0, 1.0, 1.0, color.a * 0.34), 1.6)
	if production_atlas != null and shard_size > 13.0:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			180 + int(shard.get("atlas_seed", 0)) % 36,
			Rect2(pos.x - shard_size * 0.75, pos.y - shard_size * 0.75, shard_size * 1.5, shard_size * 1.5),
			Color(1.0, 1.0, 1.0, color.a * 0.44)
		)


func _draw_break_material_feedback() -> void:
	if break_feedback_timer <= 0.0:
		return
	var t := clampf(break_feedback_timer / 0.86, 0.0, 1.0)
	var center := break_feedback_pos
	var color := break_feedback_color
	PremiumCanvas.draw_radial_glow(self, center, 112.0 + (1.0 - t) * 68.0, Color(color.r, color.g, color.b, 0.18 * t), 6)
	draw_arc(center, 36.0 + (1.0 - t) * 84.0, 0.0, TAU, 36, Color(color.r, color.g, color.b, 0.42 * t), 5.0)
	match break_feedback_material:
		"glass":
			for shard in range(9):
				var angle := float(shard) * TAU / 9.0 + mission_time * 0.08
				var start := center + Vector2(cos(angle), sin(angle)) * 18.0
				var end := center + Vector2(cos(angle), sin(angle)) * (72.0 + (1.0 - t) * 54.0)
				draw_line(start, end, Color(1.0, 1.0, 1.0, 0.30 * t), 2.0)
				draw_line(end, end + Vector2(-sin(angle), cos(angle)) * 10.0, Color("57e3ff", 0.24 * t), 1.5)
		"metal":
			for spark in range(8):
				var angle := -PI * 0.85 + float(spark) * PI * 0.24
				draw_line(center, center + Vector2(cos(angle), sin(angle)) * (64.0 + float(spark % 3) * 16.0), Color("ffc857", 0.28 * t), 3.0)
			draw_rect(Rect2(center.x - 52.0, center.y - 20.0, 104.0, 40.0), Color("ff6b57", 0.08 * t), false, 3.0)
		"wood":
			for splinter in range(7):
				var angle := -PI * 0.64 + float(splinter) * PI * 0.22
				var end := center + Vector2(cos(angle), sin(angle)) * (54.0 + (1.0 - t) * 46.0)
				draw_line(center + Vector2(0.0, 8.0), end, Color("b8ff65", 0.22 * t), 4.0)
				draw_line(end, end + Vector2(cos(angle + 0.7), sin(angle + 0.7)) * 13.0, Color("10141f", 0.18 * t), 1.6)
		"rubber":
			for wave in range(3):
				draw_arc(center, 34.0 + float(wave) * 18.0 + (1.0 - t) * 34.0, PI * 0.08, PI * 0.92, 28, Color("ffc857", 0.24 * t), 4.0)
			draw_circle(center + Vector2(0.0, 8.0), 22.0 + (1.0 - t) * 16.0, Color("ff5fd2", 0.12 * t))
		_:
			PremiumCanvas.draw_comic_burst(self, center, 28.0, 94.0 + (1.0 - t) * 38.0, Color(color.r, color.g, color.b, 0.14 * t), 14, mission_time)


func _draw_style_rank_flare() -> void:
	if style_rank_timer <= 0.0:
		return
	var t := clampf(style_rank_timer / 0.72, 0.0, 1.0)
	var center := style_rank_pos
	var rank_color: Color = Color("b8ff65").lerp(Color("ffc857"), clampf(float(style_rank_level - 2) / 5.0, 0.0, 1.0))
	PremiumCanvas.draw_radial_glow(self, center, 96.0 + (1.0 - t) * 60.0, Color(rank_color.r, rank_color.g, rank_color.b, 0.18 * t), 5)
	PremiumCanvas.draw_comic_burst(self, center, 30.0, 92.0 + (1.0 - t) * 42.0, Color(rank_color.r, rank_color.g, rank_color.b, 0.18 * t), 12, mission_time * 1.3)
	for pip in range(style_rank_level):
		var angle := -PI * 0.82 + float(pip) * PI / maxf(float(style_rank_level - 1), 1.0)
		var pip_pos := center + Vector2(cos(angle), sin(angle)) * (48.0 + (1.0 - t) * 20.0)
		draw_circle(pip_pos, 5.0 + float(pip % 2) * 1.8, Color(rank_color.r, rank_color.g, rank_color.b, 0.40 * t))
		draw_line(center, pip_pos, Color("57e3ff", 0.11 * t), 2.0)
	if production_atlas != null:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			216 + style_rank_level % 36,
			Rect2(center.x - 28.0, center.y - 64.0, 56.0, 56.0),
			Color(1.0, 1.0, 1.0, 0.34 * t)
		)


func _draw_npc(npc: Dictionary) -> void:
	var npc_pos: Vector2 = npc.get("pos", Vector2.ZERO)
	var archetype := str(npc.get("archetype", "panicker"))
	var state := str(npc.get("state", "idle"))
	var body_color := _npc_color(state, archetype)
	PremiumCanvas.draw_shadow(self, npc_pos + Vector2(0.0, 20.0), Vector2(54.0, 13.0), 0.22)
	if state in ["hostile", "panic", "cheer"]:
		PremiumCanvas.draw_radial_glow(self, npc_pos, 46.0, Color(body_color.r, body_color.g, body_color.b, 0.10), 4)
	var npc_sprite_size := Vector2(76.0, 86.0) if bool(npc.get("boss", false)) else Vector2(56.0, 70.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		_chaos_npc_atlas_cell(archetype, npc),
		Rect2(npc_pos - npc_sprite_size * 0.5 + Vector2(0.0, -8.0), npc_sprite_size),
		Color(1.0, 1.0, 1.0, 0.36)
	)
	PremiumCanvas.draw_capsule(self, npc_pos + Vector2(-18.0, 8.0), Vector2(10.0, 30.0), body_color.darkened(0.05), Color("10141f"), 1.8)
	PremiumCanvas.draw_capsule(self, npc_pos + Vector2(18.0, 8.0), Vector2(10.0, 30.0), body_color.darkened(0.10), Color("10141f"), 1.8)
	draw_rect(Rect2(npc_pos.x - 14.0, npc_pos.y - 10.0, 28.0, 32.0), body_color)
	PremiumCanvas.draw_gloss_sweep(self, Rect2(npc_pos.x - 14.0, npc_pos.y - 10.0, 28.0, 32.0), Color(1.0, 1.0, 1.0, 0.10), mission_time + npc_pos.x * 0.01, 24.0)
	draw_rect(Rect2(npc_pos.x - 14.0, npc_pos.y - 10.0, 28.0, 32.0), Color("10141f"), false, 2.0)
	draw_rect(Rect2(npc_pos.x - 10.0, npc_pos.y - 2.0, 20.0, 6.0), Color(0.06, 0.08, 0.12, 0.18))
	match archetype:
		"guard":
			draw_rect(Rect2(npc_pos.x - 16.0, npc_pos.y - 14.0, 32.0, 6.0), Color(0.96, 0.97, 0.99, 0.22))
		"hype":
			draw_line(npc_pos + Vector2(-12.0, -4.0), npc_pos + Vector2(-24.0, -20.0), Color("b8ff65"), 3.0)
			draw_line(npc_pos + Vector2(12.0, -4.0), npc_pos + Vector2(24.0, -20.0), Color("b8ff65"), 3.0)
		"runner":
			draw_line(npc_pos + Vector2(-12.0, 22.0), npc_pos + Vector2(-24.0, 34.0), Color("f5f7fc", 0.3), 3.0)
			draw_line(npc_pos + Vector2(12.0, 22.0), npc_pos + Vector2(24.0, 34.0), Color("f5f7fc", 0.3), 3.0)
		"thrower":
			draw_line(npc_pos + Vector2(12.0, -2.0), npc_pos + Vector2(28.0, -16.0), Color("ffc857"), 4.0)
			draw_circle(npc_pos + Vector2(33.0, -19.0), 6.0, Color("ff5fd2", 0.82))
		"vendor":
			draw_rect(Rect2(npc_pos.x - 18.0, npc_pos.y + 2.0, 36.0, 8.0), Color("ffc857", 0.54))
			draw_circle(npc_pos + Vector2(-10.0, 3.0), 4.0, Color("ff6b57", 0.72))
			draw_circle(npc_pos + Vector2(10.0, 3.0), 4.0, Color("b8ff65", 0.72))
		"referee":
			for stripe in range(3):
				draw_line(npc_pos + Vector2(-12.0 + float(stripe) * 12.0, -10.0), npc_pos + Vector2(-18.0 + float(stripe) * 12.0, 18.0), Color("f5f7fc", 0.38), 2.0)
			draw_rect(Rect2(npc_pos.x - 17.0, npc_pos.y - 17.0, 34.0, 5.0), Color("ff6b57", 0.62))
		"camera_fan":
			draw_rect(Rect2(npc_pos.x + 12.0, npc_pos.y - 18.0, 18.0, 12.0), Color("10141f", 0.72))
			draw_circle(npc_pos + Vector2(21.0, -12.0), 4.0, Color("57e3ff", 0.56))
			draw_line(npc_pos + Vector2(10.0, -3.0), npc_pos + Vector2(25.0, -13.0), Color("57e3ff", 0.42), 2.0)
		"boss":
			draw_rect(Rect2(npc_pos.x - 22.0, npc_pos.y - 20.0, 44.0, 44.0), body_color)
		_:
			pass
	draw_circle(npc_pos + Vector2(0.0, -24.0), 11.0, Color("f5f7fc"))
	draw_circle(npc_pos + Vector2(-4.0, -26.0), 1.8, Color("10141f"))
	draw_circle(npc_pos + Vector2(4.0, -26.0), 1.8, Color("10141f"))
	if bool(npc.get("boss", false)):
		draw_rect(Rect2(npc_pos.x - 20.0, npc_pos.y - 44.0, 40.0, 6.0), Color("10141f"))
		var boss_health: int = int(npc.get("health", 0))
		var boss_max_health: int = max(1, int(active_stage.get("boss_health", 1)))
		var ratio: float = clampf(float(boss_health) / float(boss_max_health), 0.0, 1.0)
		draw_rect(Rect2(npc_pos.x - 20.0, npc_pos.y - 44.0, 40.0 * ratio, 6.0), Color("ff6b57"))


func _chaos_prop_atlas_cell(kind: String, prop: Dictionary) -> int:
	var kind_index := PROP_TYPES.find(kind)
	if kind_index < 0:
		kind_index = 0
	var pos: Vector2 = prop.get("pos", Vector2.ZERO)
	var seed := int(absf(pos.x * 0.17 + pos.y * 0.11 + float(current_stage_id)))
	return (kind_index * 24 + seed) % 120


func _chaos_npc_atlas_cell(archetype: String, npc: Dictionary) -> int:
	if bool(npc.get("boss", false)) or archetype == "boss":
		return 144 + current_stage_id % 36
	var archetype_index := NPC_ATLAS_KEYS.find(archetype)
	if archetype_index < 0:
		archetype_index = 0
	var pos: Vector2 = npc.get("pos", Vector2.ZERO)
	var seed := int(absf(pos.x * 0.09 + pos.y * 0.13 + mission_time))
	return 120 + (archetype_index * 5 + seed) % 24


func _display_stage() -> Dictionary:
	if mode in ["play", "pause"] and not active_stage.is_empty():
		return active_stage
	if not preview_stage.is_empty():
		return preview_stage
	return {"map_id": 1}


func _draw_map_dressing(stage: Dictionary) -> void:
	var map_id: int = int(stage.get("map_id", 1))
	var palette := _map_palette(map_id)
	var base_color: Color = palette.get("base", Color("1b2533"))
	var accent_color: Color = palette.get("accent", Color("57e3ff"))
	var trim_color: Color = palette.get("trim", Color("ffc857"))
	var setpiece_style := str(stage.get("setpiece_style", ""))
	var inner_rect := ARENA_RECT.grow(-22.0)
	PremiumCanvas.draw_vertical_gradient(self, inner_rect, base_color.darkened(0.12), base_color.lightened(0.08), 10)
	PremiumCanvas.draw_floor_grid(self, inner_rect, Color(1.0, 1.0, 1.0, 0.018), Color(accent_color.r, accent_color.g, accent_color.b, 0.055), 84.0)
	if kenney_platformer_tilemap != null:
		draw_texture_rect(kenney_platformer_tilemap, inner_rect, true, Color(1.0, 1.0, 1.0, 0.035))
	PremiumCanvas.draw_slanted_stripes(self, inner_rect, Color(trim_color.r, trim_color.g, trim_color.b, 0.018), 10)
	PremiumCanvas.draw_halftone_field(self, Rect2(inner_rect.position.x + inner_rect.size.x * 0.60, inner_rect.position.y + 28.0, inner_rect.size.x * 0.30, inner_rect.size.y * 0.56), Color(trim_color.r, trim_color.g, trim_color.b, 0.040), mission_time, 9, 5, 5.0)
	PremiumCanvas.draw_speed_lines(self, inner_rect.grow(-14.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.030), mission_time * 0.82, 14, Vector2.RIGHT)
	PremiumCanvas.draw_sticker_bomb(self, inner_rect.grow(-18.0), [accent_color, trim_color, Color("ff6b57"), Color("b8ff65")], mission_time * 0.48, 18, 0.48)
	PremiumCanvas.draw_marquee_lights(self, inner_rect, Color(trim_color.r, trim_color.g, trim_color.b, 0.13), mission_time * 0.88, 24, 2.7)

	for lane in range(6):
		var stripe_alpha := 0.05 if lane % 2 == 0 else 0.025
		draw_rect(
			Rect2(inner_rect.position.x + float(lane) * inner_rect.size.x / 6.0, inner_rect.position.y, 18.0, inner_rect.size.y),
			Color(accent_color.r, accent_color.g, accent_color.b, stripe_alpha)
		)

	for decal in range(4):
		var center_x := inner_rect.position.x + 150.0 + float(decal) * 230.0
		var center_y := inner_rect.position.y + 122.0 + sin(float(decal) + mission_time * 0.8) * 6.0
		draw_circle(Vector2(center_x, center_y), 42.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.06))
		draw_circle(Vector2(center_x, center_y), 14.0, Color(accent_color.r, accent_color.g, accent_color.b, 0.1))

	match map_id:
		1:
			for awning in range(4):
				var awning_rect := Rect2(inner_rect.position.x + 48.0 + float(awning) * 210.0, inner_rect.position.y + 12.0, 120.0, 20.0)
				draw_rect(awning_rect, Color(trim_color.r, trim_color.g, trim_color.b, 0.34))
				draw_rect(awning_rect.grow(-6.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.18))
		2:
			for table in range(3):
				draw_circle(Vector2(inner_rect.position.x + 200.0 + float(table) * 250.0, inner_rect.position.y + 76.0), 26.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.16))
				draw_circle(Vector2(inner_rect.position.x + 200.0 + float(table) * 250.0, inner_rect.position.y + 76.0), 10.0, Color(accent_color.r, accent_color.g, accent_color.b, 0.28))
		3:
			for tile in range(5):
				draw_rect(Rect2(inner_rect.position.x + 70.0 + float(tile) * 180.0, inner_rect.position.y + 24.0, 86.0, inner_rect.size.y - 48.0), Color(1.0, 1.0, 1.0, 0.04))
		4:
			for light in range(7):
				draw_circle(Vector2(inner_rect.position.x + 110.0 + float(light) * 140.0, inner_rect.position.y + 28.0 + sin(float(light)) * 9.0), 8.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.56))
		5:
			for band in range(4):
				draw_rect(Rect2(inner_rect.position.x + 90.0 + float(band) * 220.0, inner_rect.position.y + 34.0, 112.0, 16.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.18))
				draw_circle(Vector2(inner_rect.position.x + 146.0 + float(band) * 220.0, inner_rect.position.y + 80.0), 18.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.16))
		6:
			for slot in range(5):
				draw_rect(Rect2(inner_rect.position.x + 74.0 + float(slot) * 180.0, inner_rect.position.y + 42.0, 92.0, 6.0), Color(1.0, 1.0, 1.0, 0.22))
				draw_rect(Rect2(inner_rect.position.x + 74.0 + float(slot) * 180.0, inner_rect.end.y - 48.0, 92.0, 6.0), Color(1.0, 1.0, 1.0, 0.12))
		7:
			for cabinet in range(6):
				draw_rect(Rect2(inner_rect.position.x + 44.0 + float(cabinet) * 156.0, inner_rect.position.y + 28.0, 84.0, 36.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.16))
				draw_rect(Rect2(inner_rect.position.x + 52.0 + float(cabinet) * 156.0, inner_rect.position.y + 36.0, 68.0, 20.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.18))
		8:
			for slash in range(6):
				draw_line(
					Vector2(inner_rect.position.x + 40.0 + float(slash) * 160.0, inner_rect.position.y + 40.0),
					Vector2(inner_rect.position.x + 110.0 + float(slash) * 160.0, inner_rect.position.y + 100.0),
					Color(trim_color.r, trim_color.g, trim_color.b, 0.22),
					4.0
				)
		9:
			for cubicle in range(4):
				draw_rect(Rect2(inner_rect.position.x + 70.0 + float(cubicle) * 220.0, inner_rect.position.y + 30.0, 128.0, 52.0), Color(1.0, 1.0, 1.0, 0.08))
				draw_rect(Rect2(inner_rect.position.x + 70.0 + float(cubicle) * 220.0, inner_rect.position.y + 30.0, 128.0, 8.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.22))
		10:
			for sign in range(5):
				draw_rect(Rect2(inner_rect.position.x + 64.0 + float(sign) * 192.0, inner_rect.position.y + 26.0, 102.0, 18.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.24))
				draw_rect(Rect2(inner_rect.position.x + 88.0 + float(sign) * 192.0, inner_rect.position.y + 58.0, 54.0, 10.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.24))

	match setpiece_style:
		"fruit_signs":
			for icon in range(5):
				draw_circle(Vector2(inner_rect.position.x + 104.0 + float(icon) * 180.0, inner_rect.end.y - 42.0), 16.0, Color(trim_color.r, trim_color.g, trim_color.b, 0.18))
		"tray_lights":
			for light in range(6):
				draw_rect(Rect2(inner_rect.position.x + 70.0 + float(light) * 150.0, inner_rect.position.y + 14.0, 88.0, 8.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.16))
		"mailbox_grid":
			for box in range(7):
				draw_rect(Rect2(inner_rect.position.x + 42.0 + float(box) * 132.0, inner_rect.end.y - 58.0, 84.0, 24.0), Color(1.0, 1.0, 1.0, 0.08))
		"party_rig":
			for beam in range(4):
				draw_line(Vector2(inner_rect.position.x + 130.0 + float(beam) * 220.0, inner_rect.position.y + 24.0), Vector2(inner_rect.position.x + 160.0 + float(beam) * 220.0, inner_rect.end.y - 24.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.14), 3.0)
		"foam_mats":
			for mat in range(5):
				draw_rect(Rect2(inner_rect.position.x + 58.0 + float(mat) * 180.0, inner_rect.end.y - 62.0, 108.0, 18.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.12))
		"barrier_rows":
			for post in range(5):
				draw_rect(Rect2(inner_rect.position.x + 76.0 + float(post) * 178.0, inner_rect.position.y + 24.0, 10.0, inner_rect.size.y - 48.0), Color(1.0, 1.0, 1.0, 0.04))
		"cabinet_wall":
			for cabinet in range(5):
				draw_rect(Rect2(inner_rect.position.x + 66.0 + float(cabinet) * 178.0, inner_rect.end.y - 72.0, 92.0, 40.0), Color(accent_color.r, accent_color.g, accent_color.b, 0.12))
		"dumpster_lane":
			for scuff in range(6):
				draw_line(Vector2(inner_rect.position.x + 60.0 + float(scuff) * 150.0, inner_rect.position.y + 44.0), Vector2(inner_rect.position.x + 112.0 + float(scuff) * 150.0, inner_rect.position.y + 96.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.15), 3.0)
		"cubicle_maze":
			for lane in range(4):
				draw_rect(Rect2(inner_rect.position.x + 110.0 + float(lane) * 210.0, inner_rect.end.y - 66.0, 136.0, 26.0), Color(1.0, 1.0, 1.0, 0.06))
		"club_fronts":
			for neon in range(5):
				draw_rect(Rect2(inner_rect.position.x + 78.0 + float(neon) * 188.0, inner_rect.position.y + 18.0, 94.0, 10.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.18))

	for sign in range(3):
		var sign_rect := Rect2(inner_rect.position.x + 96.0 + float(sign) * 290.0, inner_rect.position.y + 28.0 + float(sign % 2) * 22.0, 160.0, 42.0)
		PremiumCanvas.draw_holo_billboard(self, sign_rect, Color(base_color.r, base_color.g, base_color.b, 0.68), trim_color if sign % 2 == 0 else accent_color, accent_color, mission_time + sign, 3)
		PremiumCanvas.draw_star_sparkle(self, sign_rect.position + Vector2(132.0, 12.0), 9.0, Color(1.0, 1.0, 1.0, 0.20), mission_time + sign, 4)

	draw_rect(Rect2(inner_rect.position.x + 8.0, inner_rect.end.y - 18.0, inner_rect.size.x - 16.0, 8.0), Color(trim_color.r, trim_color.g, trim_color.b, 0.12))


func _draw_stage_setpiece_dressing(stage: Dictionary, accent: Color, trim: Color) -> void:
	if stage.is_empty():
		return
	var hook_hash: int = abs(str(stage.get("setpiece_hook", "")).hash())
	var visual_hash: int = abs(str(stage.get("visual_hook", "")).hash())
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var icon_seed: int = int(stage.get("setpiece_icon_seed", hook_hash))
	var palette_slot: int = int(stage.get("setpiece_palette_slot", 1))
	var pattern: String = str(stage.get("setpiece_pattern_id", "prop_lane"))
	var signal_colors: Array[Color] = [accent, trim, Color("ff6b57"), Color("b8ff65"), Color("ffc857"), Color("57e3ff")]
	var signal_color: Color = signal_colors[(palette_slot - 1) % signal_colors.size()]
	for marker in range(5):
		var x := ARENA_RECT.position.x + 86.0 + float((hook_hash + marker * 173) % int(ARENA_RECT.size.x - 172.0))
		var y := ARENA_RECT.position.y + 38.0 + float((visual_hash + marker * 97) % int(ARENA_RECT.size.y - 76.0))
		var center := Vector2(x, y)
		PremiumCanvas.draw_radial_glow(self, center, 42.0 + float(intensity) * 3.0, Color(signal_color.r, signal_color.g, signal_color.b, 0.09), 4)
		draw_arc(center, 26.0 + sin(mission_time * 2.0 + marker) * 2.0, 0.0, TAU, 22, Color(signal_color.r, signal_color.g, signal_color.b, 0.22), 2.0)
		if marker % 2 == 0:
			draw_rect(Rect2(center.x - 28.0, center.y - 12.0, 56.0, 24.0), Color(accent.r, accent.g, accent.b, 0.10))
			draw_rect(Rect2(center.x - 28.0, center.y - 12.0, 56.0, 24.0), Color(trim.r, trim.g, trim.b, 0.22), false, 2.0)
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				(icon_seed + marker * 29) % 180,
				Rect2(center.x - 17.0, center.y - 17.0, 34.0, 34.0),
				Color(1.0, 1.0, 1.0, 0.25)
			)
		else:
			PremiumCanvas.draw_comic_burst(self, center, 13.0, 31.0, Color(trim.r, trim.g, trim.b, 0.09), 9, mission_time + marker)
		if pattern == "crowd_ring":
			draw_arc(center, 34.0, 0.0, TAU, 24, Color(trim.r, trim.g, trim.b, 0.14), 2.0)
		elif pattern == "hazard_flash":
			draw_line(center + Vector2(-34.0, -18.0), center + Vector2(34.0, 18.0), Color("ff6b57", 0.22), 3.0)
			draw_line(center + Vector2(-34.0, 18.0), center + Vector2(34.0, -18.0), Color("ffc857", 0.18), 2.0)
		elif pattern == "boss_frame":
			draw_rect(Rect2(center.x - 34.0, center.y - 24.0, 68.0, 48.0), Color(signal_color.r, signal_color.g, signal_color.b, 0.12), false, 2.0)
	var rail_rect := Rect2(ARENA_RECT.position.x + 360.0, ARENA_RECT.position.y + 38.0, 232.0, 40.0)
	draw_rect(Rect2(rail_rect.position + Vector2(4.0, 5.0), rail_rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rail_rect, Color(0.04, 0.06, 0.10, 0.56))
	draw_rect(rail_rect, Color(signal_color.r, signal_color.g, signal_color.b, 0.28), false, 2.0)
	for pip in range(6):
		var filled := pip < intensity
		var center := rail_rect.position + Vector2(22.0 + float(pip) * 34.0, 20.0)
		draw_circle(center, 6.0, Color(signal_color.r, signal_color.g, signal_color.b, 0.34 if filled else 0.10))
		draw_line(center + Vector2(9.0, 0.0), center + Vector2(21.0, 0.0), Color(trim.r, trim.g, trim.b, 0.16), 2.0)


func _draw_freeplay_preset_blueprints(accent: Color, trim: Color) -> void:
	var presets := _saved_array("saved_freeplay_presets")
	if presets.is_empty():
		return
	var origin := ARENA_RECT.position + Vector2(26.0, ARENA_RECT.size.y - 72.0)
	for index in range(mini(presets.size(), 5)):
		var preset: Dictionary = presets[presets.size() - 1 - index]
		var rect := Rect2(origin + Vector2(float(index) * 82.0, sin(mission_time + index) * 3.0), Vector2(62.0, 46.0))
		var count: int = int(preset.get("count", 0))
		draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.16))
		draw_rect(rect, Color(0.04, 0.06, 0.10, 0.62))
		draw_rect(rect, Color(accent.r, accent.g, accent.b, 0.34), false, 2.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(int(preset.get("stage", 1)) * 13 + count * 7 + index * 5) % 180,
			rect.grow(-9.0),
			Color(1.0, 1.0, 1.0, 0.34)
		)
		draw_circle(rect.position + Vector2(rect.size.x - 10.0, 10.0), 5.0, Color(trim.r, trim.g, trim.b, 0.52))


func _draw_director_milestone_slate(accent: Color, trim: Color) -> void:
	var milestones := _saved_string_array("director_milestones")
	if milestones.is_empty():
		return
	var slate_rect := Rect2(ARENA_RECT.end.x - 256.0, ARENA_RECT.end.y - 70.0, 224.0, 48.0)
	draw_rect(Rect2(slate_rect.position + Vector2(5.0, 6.0), slate_rect.size), Color(0.0, 0.0, 0.0, 0.16))
	draw_rect(slate_rect, Color(0.04, 0.06, 0.10, 0.62))
	draw_rect(slate_rect, Color(trim.r, trim.g, trim.b, 0.30), false, 2.0)
	for index in range(mini(milestones.size(), 5)):
		var milestone := str(milestones[milestones.size() - 1 - index])
		var seed: int = abs(milestone.hash())
		var chip_center := slate_rect.position + Vector2(24.0 + float(index) * 40.0, 24.0)
		PremiumCanvas.draw_radial_glow(self, chip_center, 20.0, Color(accent.r, accent.g, accent.b, 0.08), 4)
		draw_circle(chip_center, 11.0, Color(accent.r, accent.g, accent.b, 0.22 + float(index) * 0.02))
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(seed + index * 29) % 180,
			Rect2(chip_center.x - 10.0, chip_center.y - 10.0, 20.0, 20.0),
			Color(1.0, 1.0, 1.0, 0.34)
		)
	PremiumCanvas.draw_star_sparkle(self, slate_rect.position + Vector2(202.0, 12.0), 8.0, Color(trim.r, trim.g, trim.b, 0.22), mission_time, 4)


func _draw_director_note_cards(accent: Color, trim: Color) -> void:
	var notes := _saved_string_array("director_notes")
	if notes.is_empty():
		return
	for index in range(mini(notes.size(), 4)):
		var note_id := str(notes[notes.size() - 1 - index])
		var seed: int = abs(note_id.hash())
		var rect := Rect2(ARENA_RECT.position.x + 28.0 + float(index) * 144.0, ARENA_RECT.position.y + 38.0, 112.0, 36.0)
		var fill := accent if index % 2 == 0 else trim
		draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
		draw_rect(rect, Color(0.04, 0.06, 0.10, 0.58))
		draw_rect(rect, Color(fill.r, fill.g, fill.b, 0.28), false, 1.8)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(seed + index * 43) % 180,
			Rect2(rect.position.x + 7.0, rect.position.y + 5.0, 26.0, 26.0),
			Color(1.0, 1.0, 1.0, 0.32)
		)
		draw_line(rect.position + Vector2(42.0, 16.0), rect.position + Vector2(94.0, 16.0), Color(trim.r, trim.g, trim.b, 0.20), 3.0)
		draw_line(rect.position + Vector2(42.0, 26.0), rect.position + Vector2(82.0, 26.0), Color(1.0, 1.0, 1.0, 0.12), 2.4)


func _draw_story_arc_card(stage: Dictionary, accent: Color, trim: Color) -> void:
	if stage.is_empty():
		return
	var chapter_index: int = int(stage.get("story_chapter_index", 1))
	var seed: int = int(stage.get("story_card_icon_seed", chapter_index * 167))
	var rect := Rect2(ARENA_RECT.position.x + 28.0, ARENA_RECT.position.y + 84.0, 300.0, 38.0)
	draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.16))
	draw_rect(rect, Color(0.04, 0.06, 0.10, 0.60))
	draw_rect(rect, Color(accent.r, accent.g, accent.b, 0.28), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 180,
		Rect2(rect.position.x + 7.0, rect.position.y + 5.0, 28.0, 28.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for beat in range(6):
		var filled := beat < clampi(chapter_index % 7, 1, 6)
		var center := rect.position + Vector2(54.0 + float(beat) * 36.0, 19.0)
		draw_circle(center, 6.0, Color(trim.r, trim.g, trim.b, 0.34 if filled else 0.10))
		draw_line(center + Vector2(10.0, 0.0), center + Vector2(24.0, 0.0), Color(accent.r, accent.g, accent.b, 0.18), 2.0)
	PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(278.0, 10.0), 7.0, Color(trim.r, trim.g, trim.b, 0.22), mission_time + chapter_index, 4)


func _draw_mastery_contract_card(stage: Dictionary, accent: Color, trim: Color) -> void:
	if stage.is_empty():
		return
	var difficulty: int = clampi(int(stage.get("mastery_difficulty", 2)), 1, 6)
	var slots: int = clampi(int(stage.get("mastery_meter_slots", 5)), 4, 6)
	var seed: int = int(stage.get("mastery_icon_seed", int(stage.get("stage_id", 1)) * 43))
	var pattern: String = str(stage.get("mastery_pattern_id", "combo_riser"))
	var rect := Rect2(ARENA_RECT.position.x + 340.0, ARENA_RECT.position.y + 84.0, 250.0, 38.0)
	draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.16))
	draw_rect(rect, Color(0.04, 0.06, 0.10, 0.60))
	draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.28), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 180,
		Rect2(rect.position.x + 7.0, rect.position.y + 5.0, 28.0, 28.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for beat in range(slots):
		var filled := beat < difficulty
		var center := rect.position + Vector2(52.0 + float(beat) * 30.0, 19.0)
		draw_circle(center, 6.0, Color(accent.r, accent.g, accent.b, 0.34 if filled else 0.10))
		draw_line(center + Vector2(9.0, 0.0), center + Vector2(20.0, 0.0), Color(trim.r, trim.g, trim.b, 0.18), 2.0)
		if pattern == "prop_chain" and filled:
			draw_rect(Rect2(center.x - 7.0, center.y - 7.0, 14.0, 14.0), Color(trim.r, trim.g, trim.b, 0.14), false, 1.8)
		elif pattern == "director_stamp" and filled:
			draw_arc(center, 11.0, 0.0, TAU, 16, Color(trim.r, trim.g, trim.b, 0.20), 1.8)
	if pattern == "combo_riser":
		for riser in range(3):
			draw_line(rect.position + Vector2(216.0 + float(riser) * 8.0, 29.0), rect.position + Vector2(216.0 + float(riser) * 8.0, 12.0 - float(riser) * 3.0), Color(accent.r, accent.g, accent.b, 0.18), 2.0)


func _draw_progression_map_strip(stage: Dictionary, accent: Color, trim: Color) -> void:
	if stage.is_empty():
		return
	var progress_value: float = clampf(float(stage.get("progression_arc_progress", 0.0)), 0.0, 1.0)
	var seed: int = int(stage.get("progression_node_seed", int(stage.get("stage_id", 1)) * 61))
	var tier: int = clampi(int(stage.get("progression_node_tier", 1)), 1, 6)
	var pattern: String = str(stage.get("progression_pattern_id", "scene_ladder"))
	var rect := Rect2(ARENA_RECT.position.x + 608.0, ARENA_RECT.position.y + 84.0, 246.0, 38.0)
	draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.16))
	draw_rect(rect, Color(0.04, 0.06, 0.10, 0.60))
	draw_rect(rect, Color(accent.r, accent.g, accent.b, 0.26), false, 2.0)
	draw_line(rect.position + Vector2(18.0, 19.0), rect.position + Vector2(rect.size.x - 18.0, 19.0), Color(trim.r, trim.g, trim.b, 0.18), 4.0)
	for node in range(6):
		var ratio := float(node) / 5.0
		var center := rect.position + Vector2(18.0 + ratio * (rect.size.x - 36.0), 19.0)
		var reached := ratio <= progress_value
		draw_circle(center, 5.5, Color(trim.r, trim.g, trim.b, 0.34 if reached else 0.10))
		if pattern == "prop_route" and reached:
			draw_rect(Rect2(center.x - 5.0, center.y - 13.0, 10.0, 6.0), Color(accent.r, accent.g, accent.b, 0.18))
		elif pattern == "hazard_path" and reached:
			draw_line(center + Vector2(-7.0, -9.0), center + Vector2(7.0, 9.0), Color("ff6b57", 0.18), 2.0)
	var active_x := rect.position.x + 18.0 + progress_value * (rect.size.x - 36.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 180,
		Rect2(active_x - 13.0, rect.position.y + 6.0, 26.0, 26.0),
		Color(1.0, 1.0, 1.0, 0.26 + float(tier) * 0.02)
	)


func _draw_store_showcase_marker(stage: Dictionary, accent: Color, trim: Color) -> void:
	if stage.is_empty():
		return
	var slot: int = int(stage.get("store_showcase_slot", 1))
	var priority: int = int(stage.get("store_showcase_priority", 0))
	var rect := Rect2(ARENA_RECT.position.x + 608.0, ARENA_RECT.position.y + 38.0, 246.0, 40.0)
	draw_rect(Rect2(rect.position + Vector2(4.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(rect, Color(0.04, 0.06, 0.10, 0.58))
	draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.42 if priority > 0 else 0.24), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		(int(stage.get("stage_id", 1)) * 19 + slot * 37) % 180,
		Rect2(rect.position.x + 8.0, rect.position.y + 5.0, 30.0, 30.0),
		Color(1.0, 1.0, 1.0, 0.32)
	)
	for pip in range(5):
		var filled := pip < slot
		var center := rect.position + Vector2(58.0 + float(pip) * 32.0, 20.0)
		draw_circle(center, 6.0, Color(accent.r, accent.g, accent.b, 0.34 if filled else 0.10))
	if priority > 0:
		PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(224.0, 11.0), 7.0, Color(trim.r, trim.g, trim.b, 0.24), mission_time, 4)


func _draw_director_cinematic_pulse(accent: Color, trim: Color) -> void:
	if director_pulse_timer <= 0.0:
		return
	var t := clampf(director_pulse_timer, 0.0, 1.0)
	var pulse_color := director_pulse_color
	var center := ARENA_RECT.get_center()
	if mode == "play":
		center = player_pos
	if director_pulse_kind == "fail":
		pulse_color = Color("ff6b57")
	elif director_pulse_kind == "freeplay":
		pulse_color = Color("57e3ff")
	elif director_pulse_kind == "clear":
		pulse_color = Color("b8ff65")
	PremiumCanvas.draw_radial_glow(self, center, 190.0 + (1.0 - t) * 120.0, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.18 * t), 9)
	PremiumCanvas.draw_comic_burst(self, center, 52.0, 184.0 + (1.0 - t) * 96.0, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.16 * t), 20, mission_time * 1.5)
	for ring in range(3):
		var radius := 72.0 + float(ring) * 48.0 + (1.0 - t) * 82.0
		var ring_color := accent if ring % 2 == 0 else trim
		draw_arc(center, radius, 0.0, TAU, 36, Color(ring_color.r, ring_color.g, ring_color.b, 0.18 * t), 4.0)
	for slash in range(8):
		var angle := float(slash) * TAU / 8.0 + mission_time * 0.28
		var p0 := center + Vector2(cos(angle), sin(angle)) * 74.0
		var p1 := center + Vector2(cos(angle), sin(angle)) * (180.0 + (1.0 - t) * 86.0)
		draw_line(p0, p1, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.16 * t), 5.0)
	for cell in range(6):
		var angle_cell := float(cell) * TAU / 6.0 + mission_time * 0.34
		var pos := center + Vector2(cos(angle_cell), sin(angle_cell)) * (118.0 + (1.0 - t) * 76.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(current_stage_id * 17 + cell * 29) % 180,
			Rect2(pos - Vector2(24.0, 24.0), Vector2(48.0, 48.0)),
			Color(1.0, 1.0, 1.0, 0.26 * t)
		)


func _draw_runtime_gauges() -> void:
	if mode != "play":
		return
	var combo_ratio := clampf(combo_timer / maxf(combo_window_value, 0.001), 0.0, 1.0)
	var combo_bg := Rect2(ARENA_RECT.position.x + 22.0, ARENA_RECT.position.y + 18.0, 196.0, 12.0)
	draw_rect(combo_bg, Color(0.0, 0.0, 0.0, 0.32))
	draw_rect(Rect2(combo_bg.position, Vector2(combo_bg.size.x * combo_ratio, combo_bg.size.y)), Color("b8ff65"))
	if not hazards.is_empty():
		var hazard: Dictionary = hazards[0]
		var interval: float = maxf(float(hazard.get("interval", 1.0)), 0.01)
		var hazard_ratio := 0.0
		var hazard_color := Color("57e3ff")
		if bool(hazard.get("live", false)):
			var live_time: float = maxf(float(hazard.get("live_time", 0.0)), 0.0)
			hazard_ratio = clampf(live_time / maxf(float(hazard.get("interval", 1.0)) * 0.6, 0.4), 0.0, 1.0)
			hazard_color = Color("ff6b57")
		else:
			hazard_ratio = clampf(1.0 - (float(hazard.get("timer", 0.0)) / interval), 0.0, 1.0)
		var hazard_bg := Rect2(ARENA_RECT.end.x - 218.0, ARENA_RECT.position.y + 18.0, 196.0, 12.0)
		draw_rect(hazard_bg, Color(0.0, 0.0, 0.0, 0.32))
		draw_rect(Rect2(hazard_bg.position, Vector2(hazard_bg.size.x * hazard_ratio, hazard_bg.size.y)), hazard_color)


func _show_menu() -> void:
	mode = "menu"
	player_health = PLAYER_MAX_HEALTH
	attack_cd = 0.0
	attack_cd_cap = 0.45
	buffered_attack_kind = ""
	buffered_attack_timer = 0.0
	player_hit_cd = 0.0
	combo_count = 0
	combo_timer = 0.0
	style_rank_timer = 0.0
	style_rank_level = 0
	style_rank_pos = Vector2.ZERO
	held_prop_index = -1
	freeplay_panel_open = false
	props.clear()
	npcs.clear()
	hazards.clear()
	impact_rings.clear()
	debris_shards.clear()
	break_feedback_timer = 0.0
	stage_intro_timer = 0.0
	escape_exit_notice_shown = false
	critical_notice_shown = false
	_clear_runtime_notice()
	_hide_pause_overlay()
	_set_touch_controls_visible(false)
	stage_selector.visible = true
	start_button.visible = true
	retry_button.visible = false
	pause_button.visible = false
	_update_preview_stage()
	_sync_music()
	_apply_locale()


func _start_stage(stage_id: int) -> void:
	active_stage = library.get_stage(stage_id)
	if active_stage.is_empty():
		return
	current_stage_id = stage_id
	preview_stage_id = stage_id
	preview_stage = active_stage.duplicate(true)
	SaveBus.set_value("last_stage", stage_id)
	player_pos = Vector2(240.0, 520.0)
	player_facing = Vector2.RIGHT
	player_health = PLAYER_MAX_HEALTH
	attack_cd = 0.0
	attack_cd_cap = 0.45
	buffered_attack_kind = ""
	buffered_attack_timer = 0.0
	player_hit_cd = 0.0
	mission_time = 0.0
	chaos_score = 0
	destroyed_props = 0
	defeated_npcs = 0
	combo_count = 0
	combo_timer = 0.0
	combo_peak = 0
	style_rank_timer = 0.0
	style_rank_level = 0
	style_rank_pos = Vector2.ZERO
	freeplay_panel_open = false
	stage_intro_timer = stage_intro_duration_value
	escape_exit_notice_shown = false
	critical_notice_shown = false
	held_prop_index = -1
	props = _build_props(active_stage)
	npcs = _build_npcs(active_stage)
	hazards = _build_hazards(active_stage)
	impact_rings.clear()
	debris_shards.clear()
	break_feedback_timer = 0.0
	_clear_runtime_notice()
	_hide_pause_overlay()
	_hide_result_card()
	mode = "play"
	_set_touch_controls_visible(true)
	stage_selector.visible = false
	start_button.visible = false
	retry_button.visible = true
	pause_button.visible = true
	_sync_music()
	_play_stage_start_stinger(active_stage)
	_show_runtime_notice(
		"chaos.notice.brief.title",
		"chaos.notice.brief.body",
		{
			"mission_type": _translate_mission_type(_mission_type()),
			"goal": _mission_goal_text(active_stage, true),
		},
		2.4
	)
	_apply_locale()
	queue_redraw()


func _build_props(stage: Dictionary) -> Array[Dictionary]:
	var built: Array[Dictionary] = []
	var count: int = int(stage.get("prop_count", 8))
	var seed: int = int(stage.get("arena_seed", 0))
	for index in range(count):
		var kind: String = PROP_TYPES[(seed + index) % PROP_TYPES.size()]
		var hp: int = _prop_max_hp(kind)
		built.append(
			{
				"kind": kind,
				"pos": Vector2(220.0 + float(index % 5) * 164.0, 448.0 + float(index / 5) * 86.0 + float((seed + index) % 2) * 22.0),
				"hp": hp,
				"max_hp": hp,
				"active": true,
				"carried": false,
				"thrown": false,
				"vel": Vector2.ZERO,
				"impact_timer": 0.0,
			}
		)
	return built


func _build_npcs(stage: Dictionary) -> Array[Dictionary]:
	var built: Array[Dictionary] = []
	var count: int = int(stage.get("npc_count", 4))
	var mix: Array = stage.get("npc_mix", ["panicker", "guard"])
	for index in range(count):
		var archetype: String = str(mix[index % mix.size()])
		var state := "idle"
		if _mission_type_from(stage) in ["brawl", "boss"] and archetype == "guard":
			state = "hostile"
		built.append(
			{
				"archetype": archetype,
				"state": state,
				"pos": Vector2(480.0 + float(index % 4) * 134.0, 460.0 + float(index / 4) * 88.0),
				"vel": Vector2.ZERO,
				"health": 3,
				"attack_cd": 0.0,
				"bonus_cd": 0.0,
				"hit_recovery_timer": 0.0,
				"panic_seed": float(index) * 0.9,
				"active": true,
				"boss": false,
			}
		)

	if _mission_type_from(stage) == "boss":
		built.append(
			{
				"archetype": "boss",
				"state": "hostile",
				"pos": Vector2(840.0, 520.0),
				"vel": Vector2.ZERO,
				"health": int(stage.get("boss_health", 9)),
				"attack_cd": 0.0,
				"bonus_cd": 0.0,
				"hit_recovery_timer": 0.0,
				"panic_seed": 0.0,
				"active": true,
				"boss": true,
			}
		)
	return built


func _store_freeplay_prop(prop: Dictionary) -> int:
	for index in range(props.size()):
		var existing: Dictionary = props[index]
		if bool(existing.get("freeplay_spawned", false)) and not bool(existing.get("active", false)):
			props[index] = prop
			return index
	props.append(prop)
	return props.size() - 1


func _store_freeplay_npc(npc: Dictionary) -> int:
	for index in range(npcs.size()):
		var existing: Dictionary = npcs[index]
		if bool(existing.get("freeplay_spawned", false)) and not bool(existing.get("active", false)):
			npcs[index] = npc
			return index
	npcs.append(npc)
	return npcs.size() - 1


func _store_freeplay_hazard(hazard: Dictionary) -> int:
	for index in range(hazards.size()):
		var existing: Dictionary = hazards[index]
		if bool(existing.get("freeplay_spawned", false)) and not bool(existing.get("active", false)):
			hazards[index] = hazard
			return index
	hazards.append(hazard)
	return hazards.size() - 1


func _npc_max_health(archetype: String) -> int:
	match archetype:
		"guard", "referee":
			return 4
		"thrower":
			return 3
		"vendor", "camera_fan":
			return 2
		_:
			return 3


func _freeplay_npc_start_state(archetype: String) -> String:
	match archetype:
		"guard", "thrower", "referee":
			return "hostile"
		"hype", "vendor", "camera_fan":
			return "cheer"
		"runner":
			return "escape"
		_:
			return "panic"


func _freeplay_hazard_template(hazard_type: String) -> Dictionary:
	var spawn_pos := player_pos + player_facing.normalized() * 148.0
	if player_facing == Vector2.ZERO:
		spawn_pos = player_pos + Vector2.RIGHT * 148.0
	spawn_pos.x = clampf(spawn_pos.x, ARENA_RECT.position.x + 72.0, ARENA_RECT.end.x - 72.0)
	spawn_pos.y = clampf(spawn_pos.y, ARENA_RECT.position.y + 54.0, ARENA_RECT.end.y - 54.0)
	var power := 2 + int(current_stage_id % 3)
	var hazard := {
		"type": hazard_type,
		"active": true,
		"interval": 2.2,
		"timer": 0.42,
		"tick": 0.0,
		"power": power,
		"phase": 0.0,
		"live": false,
		"live_time": 0.0,
		"pos": spawn_pos,
		"radius": 102.0 + float(power) * 8.0,
		"rect": Rect2(spawn_pos.x - 96.0, spawn_pos.y - 36.0, 192.0, 72.0),
		"beam_y": spawn_pos.y,
		"freeplay_spawned": true,
	}
	match hazard_type:
		"security_beam":
			hazard["radius"] = 300.0
			hazard["beam_y"] = spawn_pos.y
			hazard["pos"] = Vector2(ARENA_RECT.get_center().x, spawn_pos.y)
		"hype_speaker":
			hazard["radius"] = 136.0
		"alarm_pulse":
			hazard["radius"] = 158.0 + float(power) * 9.0
		"spill_zone":
			hazard["rect"] = Rect2(spawn_pos.x - 110.0, spawn_pos.y - 38.0, 220.0, 76.0)
			hazard["radius"] = 112.0
		"shockwave_pad":
			hazard["radius"] = 104.0 + float(power) * 8.0
		_:
			pass
	return hazard


func _spawn_freeplay_prop(kind_override: String = "", with_feedback: bool = true) -> bool:
	if mode != "play" or _active_prop_count() >= MAX_FREEPLAY_PROPS:
		return false
	var kind: String = PROP_TYPES[(props.size() + current_stage_id + destroyed_props) % PROP_TYPES.size()]
	if kind_override in PROP_TYPES:
		kind = kind_override
	var hp: int = _prop_max_hp(kind)
	var spawn_pos := player_pos + player_facing.normalized() * 94.0 + Vector2(0.0, sin(mission_time * 2.4 + float(props.size())) * 30.0)
	spawn_pos.x = clampf(spawn_pos.x, ARENA_RECT.position.x + 34.0, ARENA_RECT.end.x - 34.0)
	spawn_pos.y = clampf(spawn_pos.y, ARENA_RECT.position.y + 34.0, ARENA_RECT.end.y - 34.0)
	var prop := {
		"kind": kind,
		"pos": spawn_pos,
		"hp": hp,
		"max_hp": hp,
		"active": true,
		"carried": false,
		"thrown": false,
		"vel": Vector2.ZERO,
		"impact_timer": 0.0,
		"freeplay_spawned": true,
	}
	_store_freeplay_prop(prop)
	_spawn_prop_debris_burst(prop, false)
	_spawn_impact_ring(spawn_pos, Color("ffc857"))
	if with_feedback:
		_play_sfx("chaos_traversal")
		_trigger_flash(Color("ffc857"), 0.045)
	_refresh_touch_action_buttons()
	queue_redraw()
	return true


func _spawn_freeplay_npc(archetype_override: String = "", with_feedback: bool = true) -> bool:
	if mode != "play" or _active_npc_count() >= MAX_FREEPLAY_NPCS:
		return false
	var archetype: String = NPC_ARCHETYPES[(npcs.size() + current_stage_id + defeated_npcs) % NPC_ARCHETYPES.size()]
	if archetype_override in NPC_ARCHETYPES:
		archetype = archetype_override
	var spawn_pos := player_pos - player_facing.normalized() * 112.0 + Vector2(sin(mission_time * 3.1 + float(npcs.size())) * 42.0, 0.0)
	spawn_pos.x = clampf(spawn_pos.x, ARENA_RECT.position.x + 28.0, ARENA_RECT.end.x - 28.0)
	spawn_pos.y = clampf(spawn_pos.y, ARENA_RECT.position.y + 28.0, ARENA_RECT.end.y - 28.0)
	var spawn_state := _freeplay_npc_start_state(archetype)
	var npc := {
		"archetype": archetype,
		"state": spawn_state,
		"pos": spawn_pos,
		"vel": Vector2.ZERO,
		"health": _npc_max_health(archetype),
		"attack_cd": 0.0,
		"bonus_cd": 0.0,
		"hit_recovery_timer": 0.0,
		"panic_seed": float(npcs.size()) * 0.9,
		"active": true,
		"boss": false,
		"freeplay_spawned": true,
	}
	_store_freeplay_npc(npc)
	_spawn_debris_burst(spawn_pos, _npc_color(spawn_state, archetype), _chaos_npc_atlas_cell(archetype, npc), 7)
	_spawn_impact_ring(spawn_pos, Color("ff6b57"))
	if with_feedback:
		_play_sfx("chaos_alarm" if archetype in ["guard", "thrower", "referee"] else "chaos_traversal")
		_trigger_flash(Color("ff6b57"), 0.045)
	_refresh_touch_action_buttons()
	queue_redraw()
	return true


func _spawn_freeplay_hazard(hazard_override: String = "", with_feedback: bool = true) -> bool:
	if mode != "play" or _active_hazard_count() >= MAX_FREEPLAY_HAZARDS:
		return false
	var hazard_type: String = FREEPLAY_HAZARD_TYPES[(hazards.size() + current_stage_id) % FREEPLAY_HAZARD_TYPES.size()]
	if hazard_override in FREEPLAY_HAZARD_TYPES:
		hazard_type = hazard_override
	var hazard := _freeplay_hazard_template(hazard_type)
	_store_freeplay_hazard(hazard)
	var hazard_center := _hazard_center_2d(hazard)
	_spawn_impact_ring(hazard_center, _hazard_color_3d(hazard_type))
	if with_feedback:
		_show_runtime_notice(
			"chaos.freeplay.hazard_notice.title",
			"chaos.freeplay.hazard_notice.body",
			{
				"hazard": _hazard_name_by_type(hazard_type),
			},
			1.65
		)
		_play_sfx("chaos_alarm")
		_trigger_flash(_hazard_color_3d(hazard_type), 0.052)
		_pulse_haptic(24)
	_refresh_touch_action_buttons()
	queue_redraw()
	return true


func _clear_freeplay_spawns() -> void:
	if mode != "play":
		return
	var cleared := 0
	for index in range(props.size()):
		var prop: Dictionary = props[index]
		if not bool(prop.get("freeplay_spawned", false)):
			continue
		if bool(prop.get("active", false)):
			cleared += 1
			_spawn_prop_debris_burst(prop, false)
		if held_prop_index == index:
			held_prop_index = -1
		prop["active"] = false
		prop["carried"] = false
		prop["thrown"] = false
		props[index] = prop
	for index in range(npcs.size()):
		var npc: Dictionary = npcs[index]
		if not bool(npc.get("freeplay_spawned", false)):
			continue
		if bool(npc.get("active", false)):
			cleared += 1
			_spawn_debris_burst(Vector2(npc.get("pos", player_pos)), _npc_color(str(npc.get("state", "panic")), str(npc.get("archetype", "panicker"))), _chaos_npc_atlas_cell(str(npc.get("archetype", "panicker")), npc), 4)
		npc["active"] = false
		npcs[index] = npc
	for index in range(hazards.size()):
		var hazard: Dictionary = hazards[index]
		if not bool(hazard.get("freeplay_spawned", false)):
			continue
		if bool(hazard.get("active", false)):
			cleared += 1
			_spawn_impact_ring(_hazard_center_2d(hazard), _hazard_color_3d(str(hazard.get("type", "none"))))
		hazard["active"] = false
		hazard["live"] = false
		hazards[index] = hazard
	if cleared <= 0:
		_refresh_touch_action_buttons()
		return
	_spawn_impact_ring(player_pos, Color("f5f7fc"))
	_show_runtime_notice("chaos.freeplay.clear_notice.title", "chaos.freeplay.clear_notice.body", {"count": cleared}, 1.8)
	_play_sfx("ui_back")
	_trigger_flash(Color("f5f7fc"), 0.04)
	_refresh_touch_action_buttons()
	queue_redraw()


func _spawn_freeplay_preset() -> void:
	if mode != "play":
		return
	var spawned := 0
	var prop_plan: Array[String] = []
	var npc_plan: Array[String] = []
	var hazard_plan: Array[String] = []
	for kind in ["crate", "vending", "arcade_cabinet", "office_chair", "neon_totem", "laundry_cart", "food_tray", "camera_tripod"]:
		if _spawn_freeplay_prop(kind, false):
			spawned += 1
			prop_plan.append(kind)
	for archetype in ["panicker", "runner", "thrower", "camera_fan", "referee"]:
		if _spawn_freeplay_npc(archetype, false):
			spawned += 1
			npc_plan.append(archetype)
	for hazard_type in ["hype_speaker", "shockwave_pad"]:
		if _spawn_freeplay_hazard(hazard_type, false):
			spawned += 1
			hazard_plan.append(hazard_type)
	if spawned <= 0:
		_refresh_touch_action_buttons()
		return
	_record_freeplay_preset(spawned, prop_plan, npc_plan, hazard_plan)
	_spawn_impact_ring(player_pos, Color("57e3ff"))
	_show_runtime_notice("chaos.freeplay.preset_notice.title", "chaos.freeplay.preset_notice.body", {"count": spawned}, 1.9)
	_play_sfx("chaos_traversal")
	_trigger_flash(Color("57e3ff"), 0.06)
	_refresh_touch_action_buttons()
	queue_redraw()


func _record_freeplay_preset(spawned: int, prop_plan: Array[String], npc_plan: Array[String], hazard_plan: Array[String]) -> void:
	var presets := _saved_array("saved_freeplay_presets")
	presets.append(
		{
			"stage": current_stage_id,
			"map": int(active_stage.get("map_id", 1)),
			"mission_type": str(active_stage.get("mission_type", "destruction")),
			"count": spawned,
			"props": prop_plan.duplicate(),
			"npcs": npc_plan.duplicate(),
			"hazards": hazard_plan.duplicate(),
		}
	)
	while presets.size() > 16:
		presets.remove_at(0)
	SaveBus.set_value("saved_freeplay_presets", presets)
	_add_string_unlock("director_milestones", "sandbox_blueprint")
	_push_limited_string("director_notes", "sandbox_setup", 8)
	_start_director_pulse("freeplay", Color("57e3ff"), 0.86)
	_refresh_freeplay_panel()


func _build_hazards(stage: Dictionary) -> Array[Dictionary]:
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	if hazard_type == "none":
		return []
	var interval: float = float(stage.get("hazard_interval_seconds", 2.6))
	var power: int = int(stage.get("hazard_power", 1))
	var hazard := {
		"type": hazard_type,
		"active": true,
		"interval": interval,
		"timer": interval,
		"tick": 0.0,
		"power": power,
		"phase": 0.0,
		"live": false,
		"live_time": 0.0,
		"pos": Vector2(680.0, 522.0),
		"radius": 96.0,
		"rect": Rect2(880.0, 514.0, 176.0, 84.0),
		"beam_y": 522.0,
	}
	match hazard_type:
		"blast_barrel":
			hazard["pos"] = Vector2(652.0, 522.0)
			hazard["radius"] = 108.0 + power * 12.0
		"security_beam":
			hazard["beam_y"] = 492.0
			hazard["live_time"] = 0.0
		"hype_speaker":
			hazard["pos"] = Vector2(648.0, 468.0)
			hazard["radius"] = 132.0
		"alarm_pulse":
			hazard["pos"] = Vector2(640.0, 520.0)
			hazard["radius"] = 168.0 + power * 10.0
		"spill_zone":
			hazard["rect"] = Rect2(864.0, 522.0, 194.0, 70.0)
		"shockwave_pad":
			hazard["pos"] = Vector2(846.0, 520.0)
			hazard["radius"] = 98.0 + power * 10.0
	return [hazard]


func _update_props(delta: float) -> void:
	for index in range(props.size()):
		var prop: Dictionary = props[index]
		if not bool(prop.get("active", false)):
			continue
		prop["impact_timer"] = maxf(float(prop.get("impact_timer", 0.0)) - delta, 0.0)
		if bool(prop.get("carried", false)):
			prop["pos"] = player_pos + player_facing * PROP_HOLD_OFFSET
			props[index] = prop
			continue
		if not bool(prop.get("thrown", false)):
			props[index] = prop
			continue

		var velocity: Vector2 = prop.get("vel", Vector2.ZERO)
		var new_pos: Vector2 = prop.get("pos", Vector2.ZERO) + velocity * delta
		velocity *= 0.92
		prop["vel"] = velocity
		prop["pos"] = new_pos
		if not ARENA_RECT.has_point(new_pos):
			prop["thrown"] = false
			prop["vel"] = Vector2.ZERO
		else:
			if bool(prop.get("hostile_thrown", false)) and player_pos.distance_to(new_pos) <= 34.0:
				_hit_player(1, velocity.normalized() if velocity.length() > 0.0 else Vector2.LEFT)
				_spawn_impact_ring(new_pos, Color("ff5fd2"))
				_spawn_prop_debris_burst(prop, true)
				_play_prop_break_sfx(str(prop.get("kind", "crate")), true)
				prop["active"] = false
				prop["thrown"] = false
				props[index] = prop
				continue
			for npc_index in range(npcs.size()):
				var npc: Dictionary = npcs[npc_index]
				if not bool(npc.get("active", false)):
					continue
				var npc_pos: Vector2 = npc.get("pos", Vector2.ZERO)
				if npc_pos.distance_to(new_pos) > 32.0:
					continue
				_damage_npc(npc_index, 2, velocity.normalized() if velocity.length() > 0.0 else player_facing)
				_spawn_impact_ring(new_pos, Color("ffc857"))
				_spawn_prop_debris_burst(prop, true)
				_pulse_haptic(36)
				_play_sfx("chaos_hit")
				_play_prop_break_sfx(str(prop.get("kind", "crate")), true)
				prop["active"] = false
				prop["thrown"] = false
				props[index] = prop
				break
		props[index] = prop


func _update_hazards(delta: float) -> void:
	for index in range(hazards.size()):
		var hazard: Dictionary = hazards[index]
		if not bool(hazard.get("active", true)):
			continue

		hazard["phase"] = float(hazard.get("phase", 0.0)) + delta
		hazard["timer"] = float(hazard.get("timer", 0.0)) - delta

		if bool(hazard.get("live", false)):
			hazard["live_time"] = maxf(float(hazard.get("live_time", 0.0)) - delta, 0.0)
			hazard["tick"] = maxf(float(hazard.get("tick", 0.0)) - delta, 0.0)

			var hazard_type: String = str(hazard.get("type", "none"))
			var hazard_pos: Vector2 = hazard.get("pos", Vector2.ZERO)
			var hazard_radius: float = float(hazard.get("radius", 96.0))

			match hazard_type:
				"security_beam":
					var beam_base := 488.0 + float(int(active_stage.get("map_id", 1)) % 3) * 18.0
					var sweep_amplitude := 42.0 + float(hazard.get("power", 1)) * 8.0
					var beam_y := clampf(
						beam_base + sin(float(hazard.get("phase", 0.0)) * 3.1) * sweep_amplitude,
						ARENA_RECT.position.y + 24.0,
						ARENA_RECT.end.y - 24.0
					)
					hazard["beam_y"] = beam_y
					if float(hazard.get("tick", 0.0)) <= 0.0 and abs(player_pos.y - beam_y) <= 15.0 and player_pos.x >= ARENA_RECT.position.x + 250.0:
						hazard["tick"] = 0.2
						_hit_player(1, Vector2.LEFT)
					_push_npcs_to_state(Vector2(ARENA_RECT.position.x + ARENA_RECT.size.x * 0.7, beam_y), "panic", 116.0, false)
				"hype_speaker":
					if float(hazard.get("tick", 0.0)) <= 0.0:
						hazard["tick"] = 0.34
						if player_pos.distance_to(hazard_pos) <= hazard_radius:
							chaos_score += 2 + int(hazard.get("power", 1))
							_spawn_impact_ring(player_pos, Color("b8ff65"))
						_push_npcs_to_state(hazard_pos, "cheer", hazard_radius + 20.0, false)
				"alarm_pulse":
					if player_pos.distance_to(hazard_pos) <= hazard_radius * 0.78:
						var alarm_push := (player_pos - hazard_pos).normalized()
						if alarm_push == Vector2.ZERO:
							alarm_push = Vector2.UP
						_hit_player(1, alarm_push)
				"shockwave_pad":
					if player_pos.distance_to(hazard_pos) <= hazard_radius:
						var shock_dir := (player_pos - hazard_pos).normalized()
						if shock_dir == Vector2.ZERO:
							shock_dir = Vector2.RIGHT
						player_pos += shock_dir * 54.0 * delta
					_push_npcs_to_state(hazard_pos, "panic", hazard_radius + 24.0, true)

			if float(hazard.get("live_time", 0.0)) <= 0.0:
				hazard["live"] = false
				hazard["tick"] = 0.0

		if float(hazard.get("timer", 0.0)) <= 0.0:
			hazard = _trigger_hazard(hazard)

		hazards[index] = hazard


func _trigger_hazard(hazard: Dictionary) -> Dictionary:
	var hazard_type: String = str(hazard.get("type", "none"))
	var hazard_pos: Vector2 = hazard.get("pos", Vector2.ZERO)
	var hazard_radius: float = float(hazard.get("radius", 96.0))
	var hazard_rect: Rect2 = hazard.get("rect", Rect2())
	var interval: float = float(hazard.get("interval", 2.6))
	var power: int = int(hazard.get("power", 1))

	hazard["timer"] = interval
	hazard["phase"] = 0.0
	hazard["live"] = true
	hazard["tick"] = 0.0

	match hazard_type:
		"blast_barrel":
			hazard["live_time"] = 0.34
			if player_pos.distance_to(hazard_pos) <= hazard_radius:
				var blast_dir := (player_pos - hazard_pos).normalized()
				if blast_dir == Vector2.ZERO:
					blast_dir = Vector2.RIGHT
				_hit_player(1 + int(power / 3), blast_dir)
			for prop_index in range(props.size()):
				var prop: Dictionary = props[prop_index]
				if not bool(prop.get("active", false)):
					continue
				if hazard_pos.distance_to(prop.get("pos", Vector2.ZERO)) <= hazard_radius:
					_damage_prop(prop_index, 1 + int(power / 2), false)
			for npc_index in range(npcs.size()):
				var npc: Dictionary = npcs[npc_index]
				if not bool(npc.get("active", false)):
					continue
				var npc_pos: Vector2 = npc.get("pos", Vector2.ZERO)
				if hazard_pos.distance_to(npc_pos) > hazard_radius:
					continue
				var push_dir := (npc_pos - hazard_pos).normalized()
				if push_dir == Vector2.ZERO:
					push_dir = Vector2.RIGHT
				_damage_npc(npc_index, 1 + int(power / 2), push_dir, false)
			_push_npcs_to_state(hazard_pos, "panic", hazard_radius + 18.0, true)
			_add_shake(8.0)
			_play_sfx("chaos_break")
			_trigger_flash(Color("ff6b57"), 0.08)
			_spawn_impact_ring(hazard_pos, Color("ff6b57"))
		"security_beam":
			hazard["live_time"] = 1.25 + float(power) * 0.12
			hazard["tick"] = 0.18
			hazard["beam_y"] = clampf(
				float(hazard.get("beam_y", 522.0)) + 26.0 + float(power) * 6.0,
				ARENA_RECT.position.y + 24.0,
				ARENA_RECT.end.y - 24.0
			)
			_add_shake(4.0)
			_play_sfx("chaos_alarm")
			_trigger_flash(Color("57e3ff"), 0.05)
			_spawn_impact_ring(Vector2(ARENA_RECT.end.x - 90.0, float(hazard.get("beam_y", 522.0))), Color("57e3ff"))
		"hype_speaker":
			hazard["live_time"] = 1.8 + float(power) * 0.1
			hazard["tick"] = 0.28
			chaos_score += 5 + power * 2
			_push_npcs_to_state(hazard_pos, "cheer", hazard_radius + 20.0, false)
			_play_sfx("ui_select")
			_trigger_flash(Color("b8ff65"), 0.05)
			_spawn_impact_ring(hazard_pos, Color("b8ff65"))
		"alarm_pulse":
			hazard["live_time"] = 0.82
			_push_npcs_to_state(hazard_pos, "panic", hazard_radius, true)
			if player_pos.distance_to(hazard_pos) <= hazard_radius * 0.82:
				var pulse_dir := (player_pos - hazard_pos).normalized()
				if pulse_dir == Vector2.ZERO:
					pulse_dir = Vector2.UP
				_hit_player(1, pulse_dir)
			_add_shake(5.0)
			_play_sfx("chaos_alarm")
			_trigger_flash(Color("ffc857"), 0.06)
			_spawn_impact_ring(hazard_pos, Color("ffc857"))
		"spill_zone":
			hazard["live_time"] = interval * 0.9
			_push_npcs_to_state(hazard_rect.get_center(), "panic", maxf(hazard_rect.size.x, hazard_rect.size.y), false)
			_spawn_impact_ring(hazard_rect.get_center(), Color("57e3ff"))
		"shockwave_pad":
			hazard["live_time"] = 0.7
			if player_pos.distance_to(hazard_pos) <= hazard_radius:
				var pad_dir := (player_pos - hazard_pos).normalized()
				if pad_dir == Vector2.ZERO:
					pad_dir = Vector2.LEFT
				_hit_player(1 + int(power / 3), pad_dir)
			for npc_index in range(npcs.size()):
				var npc: Dictionary = npcs[npc_index]
				if not bool(npc.get("active", false)):
					continue
				var npc_pos: Vector2 = npc.get("pos", Vector2.ZERO)
				if hazard_pos.distance_to(npc_pos) > hazard_radius:
					continue
				var shock_push := (npc_pos - hazard_pos).normalized()
				if shock_push == Vector2.ZERO:
					shock_push = Vector2.RIGHT
				_damage_npc(npc_index, 1, shock_push, false)
			_add_shake(6.0)
			_play_sfx("chaos_alarm")
			_trigger_flash(Color("ff5fd2"), 0.06)
			_spawn_impact_ring(hazard_pos, Color("ff5fd2"))
		_:
			hazard["live"] = false
			hazard["live_time"] = 0.0

	return hazard


func _push_npcs_to_state(center: Vector2, target_state: String, radius: float, include_boss: bool = false) -> void:
	for index in range(npcs.size()):
		var npc: Dictionary = npcs[index]
		if not bool(npc.get("active", false)):
			continue
		if not include_boss and bool(npc.get("boss", false)):
			continue
		var npc_pos: Vector2 = npc.get("pos", Vector2.ZERO)
		if npc_pos.distance_to(center) > radius:
			continue
		var archetype: String = str(npc.get("archetype", "panicker"))
		if target_state == "panic":
			if archetype == "guard" or bool(npc.get("boss", false)):
				npc["state"] = "hostile"
			elif archetype == "hype":
				npc["state"] = "cheer"
			elif archetype == "runner":
				npc["state"] = "escape"
			else:
				npc["state"] = "panic"
		else:
			npc["state"] = target_state
		npcs[index] = npc


func _spawn_vendor_drop(origin: Vector2) -> void:
	if _active_prop_count() >= MAX_FREEPLAY_PROPS:
		return
	var kind := "food_tray"
	var hp := _prop_max_hp(kind)
	var drop_pos := origin + Vector2(cos(mission_time * 1.7), sin(mission_time * 1.3)) * 34.0
	drop_pos.x = clampf(drop_pos.x, ARENA_RECT.position.x + 32.0, ARENA_RECT.end.x - 32.0)
	drop_pos.y = clampf(drop_pos.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 32.0)
	var prop := {
		"kind": kind,
		"pos": drop_pos,
		"hp": hp,
		"max_hp": hp,
		"active": true,
		"carried": false,
		"thrown": false,
		"vel": Vector2.ZERO,
		"freeplay_spawned": true,
	}
	_store_freeplay_prop(prop)
	_spawn_prop_debris_burst(prop, false)
	_spawn_impact_ring(drop_pos, Color("ffc857"))


func _spawn_thrower_projectile(origin: Vector2, direction: Vector2) -> void:
	if direction == Vector2.ZERO or _active_prop_count() >= MAX_FREEPLAY_PROPS:
		return
	var kind := "foam_cube"
	var hp := _prop_max_hp(kind)
	var prop := {
		"kind": kind,
		"pos": origin + direction * 26.0,
		"hp": hp,
		"max_hp": hp,
		"active": true,
		"carried": false,
		"thrown": true,
		"vel": direction * THROW_SPEED * 0.74,
		"freeplay_spawned": true,
		"hostile_thrown": true,
	}
	_store_freeplay_prop(prop)
	_spawn_impact_ring(origin, Color("ff5fd2"))
	_play_sfx("chaos_throw")


func _movement_multiplier_at(position: Vector2, for_npc: bool) -> float:
	var multiplier := 1.0
	for hazard in hazards:
		if not bool(hazard.get("active", true)) or not bool(hazard.get("live", false)):
			continue
		var hazard_type: String = str(hazard.get("type", "none"))
		if hazard_type == "spill_zone":
			var slow_rect: Rect2 = hazard.get("rect", Rect2())
			if slow_rect.has_point(position):
				multiplier = minf(multiplier, 0.62 if for_npc else 0.7)
		elif hazard_type == "hype_speaker":
			var speaker_pos: Vector2 = hazard.get("pos", Vector2.ZERO)
			var speaker_radius: float = float(hazard.get("radius", 96.0))
			if not for_npc and position.distance_to(speaker_pos) <= speaker_radius:
				multiplier = maxf(multiplier, 1.06)
	return multiplier


func _boss_position() -> Vector2:
	for npc in npcs:
		if bool(npc.get("active", false)) and bool(npc.get("boss", false)):
			return npc.get("pos", Vector2.ZERO)
	return Vector2(ARENA_RECT.position.x + ARENA_RECT.size.x * 0.72, ARENA_RECT.position.y + ARENA_RECT.size.y * 0.48)


func _draw_hazard(hazard: Dictionary) -> void:
	var hazard_type: String = str(hazard.get("type", "none"))
	var live := bool(hazard.get("live", false))
	var phase: float = float(hazard.get("phase", 0.0))
	var warning_ratio := 0.0
	if not live:
			warning_ratio = clampf(1.0 - (maxf(float(hazard.get("timer", 0.0)), 0.0) / maxf(hazard_warning_window_value, 0.001)), 0.0, 1.0)
	match hazard_type:
		"blast_barrel":
			var blast_pos: Vector2 = hazard.get("pos", Vector2.ZERO)
			var blast_radius: float = float(hazard.get("radius", 96.0))
			draw_circle(blast_pos, 18.0, Color("ff6b57"))
			var blast_color := Color("ff6b57")
			blast_color.a = 0.22 if not live else 0.4
			draw_arc(blast_pos, blast_radius * (1.0 + (0.08 * sin(phase * 10.0) if live else 0.0)), 0.0, TAU, 42, blast_color, 4.0)
			if warning_ratio > 0.0:
				draw_arc(blast_pos, blast_radius * (0.86 + warning_ratio * 0.18), 0.0, TAU, 28, Color(1.0, 0.78, 0.34, 0.18 + warning_ratio * 0.18), 6.0)
		"security_beam":
			var beam_y: float = float(hazard.get("beam_y", 522.0))
			var beam_color := Color("57e3ff")
			beam_color.a = 0.14 if not live else 0.34
			draw_rect(Rect2(ARENA_RECT.position.x + 236.0, beam_y - 7.0, ARENA_RECT.size.x - 296.0, 14.0), beam_color)
			draw_circle(Vector2(ARENA_RECT.end.x - 88.0, beam_y), 20.0, Color("57e3ff"))
			if warning_ratio > 0.0:
				draw_rect(Rect2(ARENA_RECT.position.x + 236.0, beam_y - 12.0, ARENA_RECT.size.x - 296.0, 24.0), Color(0.34, 0.88, 1.0, 0.08 + warning_ratio * 0.14))
		"hype_speaker":
			var speaker_pos: Vector2 = hazard.get("pos", Vector2.ZERO)
			var speaker_radius: float = float(hazard.get("radius", 132.0))
			var speaker_color := Color("b8ff65")
			speaker_color.a = 0.18 if not live else 0.32
			draw_circle(speaker_pos, 20.0, Color("b8ff65"))
			draw_arc(speaker_pos, speaker_radius * (1.0 + (0.06 * sin(phase * 8.0) if live else 0.0)), 0.0, TAU, 36, speaker_color, 5.0)
			if warning_ratio > 0.0:
				draw_arc(speaker_pos, speaker_radius * (0.82 + warning_ratio * 0.12), 0.0, TAU, 28, Color(0.72, 1.0, 0.4, 0.14 + warning_ratio * 0.14), 6.0)
		"alarm_pulse":
			var alarm_pos: Vector2 = hazard.get("pos", Vector2.ZERO)
			var alarm_radius: float = float(hazard.get("radius", 168.0))
			draw_circle(alarm_pos, 16.0, Color("ffc857"))
			var alarm_color := Color("ffc857")
			alarm_color.a = 0.12 if not live else 0.28
			draw_arc(alarm_pos, alarm_radius * (0.72 + (0.22 * sin(phase * 12.0) if live else 0.0)), 0.0, TAU, 36, alarm_color, 5.0)
			if warning_ratio > 0.0:
				draw_arc(alarm_pos, alarm_radius * (0.64 + warning_ratio * 0.1), 0.0, TAU, 28, Color(1.0, 0.78, 0.34, 0.15 + warning_ratio * 0.12), 6.0)
		"spill_zone":
			var spill_rect: Rect2 = hazard.get("rect", Rect2())
			var spill_color := Color("57e3ff")
			spill_color.a = 0.1 if not live else 0.22
			draw_rect(spill_rect, spill_color)
			draw_rect(spill_rect.grow(-6.0), Color(0.05, 0.28, 0.35, 0.24 if live else 0.1))
			if warning_ratio > 0.0:
				draw_rect(spill_rect.grow(6.0), Color(0.34, 0.88, 1.0, 0.06 + warning_ratio * 0.08), false, 4.0)
		"shockwave_pad":
			var shock_pos: Vector2 = hazard.get("pos", Vector2.ZERO)
			var shock_radius: float = float(hazard.get("radius", 98.0))
			draw_circle(shock_pos, 16.0, Color("ff5fd2"))
			var shock_color := Color("ff5fd2")
			shock_color.a = 0.12 if not live else 0.34
			draw_arc(shock_pos, shock_radius * (0.94 + (0.1 * sin(phase * 11.0) if live else 0.0)), 0.0, TAU, 36, shock_color, 4.0)
			if warning_ratio > 0.0:
				draw_arc(shock_pos, shock_radius * (0.82 + warning_ratio * 0.12), 0.0, TAU, 28, Color(1.0, 0.37, 0.82, 0.14 + warning_ratio * 0.16), 6.0)


func _update_npcs(delta: float) -> void:
	var boss_anchor := _boss_position()
	var exit_target := EXIT_RECT.get_center()
	for index in range(npcs.size()):
		var npc: Dictionary = npcs[index]
		if not bool(npc.get("active", false)):
			continue

		var npc_pos: Vector2 = npc.get("pos", Vector2.ZERO)
		var state: String = str(npc.get("state", "idle"))
		var archetype: String = str(npc.get("archetype", "panicker"))
		var attack_cd_value: float = maxf(float(npc.get("attack_cd", 0.0)) - delta, 0.0)
		var bonus_cd_value: float = maxf(float(npc.get("bonus_cd", 0.0)) - delta, 0.0)
		var hit_recovery_value: float = maxf(float(npc.get("hit_recovery_timer", 0.0)) - delta, 0.0)
		npc["attack_cd"] = attack_cd_value
		npc["bonus_cd"] = bonus_cd_value
		npc["hit_recovery_timer"] = hit_recovery_value
		var direction := Vector2.ZERO
		var speed := NPC_SPEED
		var to_player := player_pos - npc_pos
		var distance_to_player: float = to_player.length()
		var phase: float = mission_time + float(npc.get("panic_seed", 0.0)) + float(index) * 0.22
		var boss_phase_level := _boss_phase_level_from_npc(npc)

		if state == "idle":
			match archetype:
				"guard":
					var guard_anchor := boss_anchor if _boss_alive() else Vector2(ARENA_RECT.position.x + ARENA_RECT.size.x * 0.72, ARENA_RECT.position.y + ARENA_RECT.size.y * 0.48)
					direction = (guard_anchor - npc_pos).normalized() + Vector2(cos(phase * 1.2), sin(phase * 0.8)) * 0.24
					if chaos_score > 80 or destroyed_props >= 2:
						npc["state"] = "hostile"
				"hype":
					direction = Vector2(cos(phase * 1.8), sin(phase * 1.5)).normalized() * 0.42
					if chaos_score > 60:
						npc["state"] = "cheer"
				"runner":
					direction = (Vector2(ARENA_RECT.end.x - 56.0, npc_pos.y + sin(phase * 1.4) * 28.0) - npc_pos).normalized()
					speed *= 1.08
					if chaos_score > 56 or destroyed_props > 0:
						npc["state"] = "escape"
				"thrower":
					direction = (Vector2(ARENA_RECT.position.x + ARENA_RECT.size.x * 0.64, npc_pos.y + sin(phase * 1.3) * 36.0) - npc_pos).normalized()
					if chaos_score > 44 or player_pos.distance_to(npc_pos) < 190.0:
						npc["state"] = "hostile"
				"vendor":
					direction = Vector2(cos(phase * 0.7), sin(phase * 1.1)).normalized() * 0.25
					speed *= 0.72
					if destroyed_props > 0:
						npc["state"] = "panic"
				"referee":
					direction = (ARENA_RECT.get_center() - npc_pos).normalized() * 0.42 + Vector2(cos(phase), sin(phase * 0.9)) * 0.20
					if combo_count >= 3:
						npc["state"] = "hostile"
				"camera_fan":
					direction = (player_pos + Vector2(cos(phase), sin(phase)) * 88.0 - npc_pos).normalized()
					speed *= 0.84
					if chaos_score > 32:
						npc["state"] = "cheer"
				_:
					direction = Vector2(cos(phase), sin(phase * 0.7)).normalized() * 0.45
					if chaos_score > 72:
						npc["state"] = "panic"
		elif state == "panic":
			if archetype == "runner":
				npc["state"] = "escape"
				direction = (exit_target - npc_pos).normalized()
				speed *= 1.28
			elif archetype == "hype":
				npc["state"] = "cheer"
				direction = Vector2(cos(phase * 1.7), sin(phase * 1.3)).normalized() * 0.36
			else:
				direction = (npc_pos - player_pos).normalized()
				speed *= 1.2 if archetype == "panicker" else 1.08
		elif state == "cheer":
			var cheer_center := Vector2(ARENA_RECT.position.x + ARENA_RECT.size.x * 0.5, ARENA_RECT.position.y + ARENA_RECT.size.y * 0.42)
			direction = (cheer_center - npc_pos).normalized() * 0.25 + Vector2(cos(phase * 2.0), sin(phase * 1.8)).normalized() * 0.54
			speed *= 0.7
			if archetype == "hype" and bonus_cd_value <= 0.0:
				npc["bonus_cd"] = 1.55
				chaos_score += 5 + int(active_stage.get("map_id", 1))
				_spawn_impact_ring(npc_pos, Color("b8ff65"))
			elif archetype == "camera_fan" and bonus_cd_value <= 0.0:
				npc["bonus_cd"] = 1.25
				chaos_score += 3 + combo_count
				_spawn_impact_ring(npc_pos, Color("57e3ff"))
			elif archetype == "vendor" and bonus_cd_value <= 0.0:
				npc["bonus_cd"] = 3.2
				_spawn_vendor_drop(npc_pos)
		elif state == "escape":
			direction = (exit_target - npc_pos).normalized()
			speed *= 1.34
			if npc_pos.distance_to(exit_target) <= 28.0:
				npc["active"] = false
				chaos_score = max(chaos_score - 18, 0)
				_spawn_impact_ring(exit_target, Color("666a78"))
				npcs[index] = npc
				continue
		else:
			direction = to_player.normalized()
			if archetype == "guard" or archetype == "referee":
				var strafe := Vector2(-direction.y, direction.x) * (1.0 if index % 2 == 0 else -1.0)
				direction = (direction * 0.82 + strafe * 0.48).normalized()
				speed *= 1.04
			elif archetype == "thrower":
				if distance_to_player > 72.0 and distance_to_player < 230.0 and attack_cd_value <= 0.0:
					npc["attack_cd"] = 1.35
					_spawn_thrower_projectile(npc_pos, to_player.normalized())
				direction = (-to_player.normalized() * 0.62 + Vector2(-direction.y, direction.x) * 0.44).normalized()
				speed *= 0.92
			elif bool(npc.get("boss", false)):
				direction = (direction * 0.92 + Vector2(cos(phase * 0.9), sin(phase * 0.7)) * 0.15).normalized()
				speed *= 0.82 + float(boss_phase_level) * 0.05
			var hit_distance := 36.0
			if bool(npc.get("boss", false)):
				hit_distance = 54.0 + float(boss_phase_level) * 9.0
			if distance_to_player < hit_distance and attack_cd_value <= 0.0:
				npc["attack_cd"] = 0.85
				if bool(npc.get("boss", false)):
					npc["attack_cd"] = maxf(0.68, 1.08 - float(boss_phase_level) * 0.13)
					if boss_phase_level >= 2:
						_spawn_impact_ring(npc_pos, Color("ff5fd2"))
						_add_shake(3.5 + float(boss_phase_level))
				_hit_player(1 if not bool(npc.get("boss", false)) else 2, direction if direction != Vector2.ZERO else Vector2.RIGHT)

		if direction != Vector2.ZERO:
			direction = direction.normalized()
		if boss_phase_level > 0:
			speed *= 1.0 + float(boss_phase_level) * 0.08
		npc_pos += direction * speed * _movement_multiplier_at(npc_pos, true) * delta
		npc_pos.x = clampf(npc_pos.x, ARENA_RECT.position.x + 18.0, ARENA_RECT.position.x + ARENA_RECT.size.x - 18.0)
		npc_pos.y = clampf(npc_pos.y, ARENA_RECT.position.y + 18.0, ARENA_RECT.position.y + ARENA_RECT.size.y - 18.0)
		npc["pos"] = npc_pos
		npcs[index] = npc


func _try_attack(attack_kind: String) -> void:
	if attack_cd > 0.0:
		return
	var damage := 1
	var range_value := 56.0
	var score_gain := 10
	attack_cd_cap = 0.28
	attack_cd = 0.28
	if attack_kind == "kick":
		damage = 2
		range_value = 82.0
		score_gain = 18
		attack_cd_cap = 0.45
		attack_cd = 0.45

	var hit_any := false
	for npc_index in range(npcs.size()):
		var npc: Dictionary = npcs[npc_index]
		if not bool(npc.get("active", false)):
			continue
		var npc_pos: Vector2 = npc.get("pos", Vector2.ZERO)
		if not _within_attack_arc(npc_pos, range_value):
			continue
		_damage_npc(npc_index, damage, (npc_pos - player_pos).normalized())
		hit_any = true

	for prop_index in range(props.size()):
		var prop: Dictionary = props[prop_index]
		if not bool(prop.get("active", false)) or bool(prop.get("carried", false)):
			continue
		var prop_pos: Vector2 = prop.get("pos", Vector2.ZERO)
		if not _within_attack_arc(prop_pos, range_value):
			continue
		_damage_prop(prop_index, damage)
		hit_any = true

	if hit_any:
		chaos_score += score_gain
		_add_shake(2.5 if attack_kind == "punch" else 4.0)
		_play_sfx("chaos_hit")
		_trigger_flash(Color("ffc857"), 0.06)
		_spawn_impact_ring(player_pos + player_facing * range_value * 0.55, Color("57e3ff"))


func _request_attack(attack_kind: String) -> void:
	if mode != "play":
		return
	if stage_intro_timer > 0.0:
		return
	if attack_cd <= 0.0:
		buffered_attack_kind = ""
		buffered_attack_timer = 0.0
		_try_attack(attack_kind)
		return
	if attack_cd <= attack_buffer_window_value:
		buffered_attack_kind = attack_kind
		buffered_attack_timer = attack_buffer_window_value
		_refresh_touch_action_buttons()


func _within_attack_arc(target_pos: Vector2, range_value: float) -> bool:
	var offset: Vector2 = target_pos - player_pos
	if offset.length() > range_value:
		return false
	return offset.normalized().dot(player_facing) >= 0.15


func _try_grab_or_throw() -> void:
	if stage_intro_timer > 0.0:
		return
	if _has_held_prop():
		_throw_held_prop()
		return
	var nearest_index := _nearest_grabbable_prop_index()
	if nearest_index >= 0:
		var prop_to_hold: Dictionary = props[nearest_index]
		prop_to_hold["carried"] = true
		prop_to_hold["thrown"] = false
		prop_to_hold["vel"] = Vector2.ZERO
		props[nearest_index] = prop_to_hold
		held_prop_index = nearest_index
		_play_sfx("ui_select")
		_trigger_flash(Color("57e3ff"), 0.05)
		_spawn_impact_ring(player_pos, Color("57e3ff"))


func _throw_held_prop() -> void:
	if held_prop_index < 0 or held_prop_index >= props.size():
		held_prop_index = -1
		return
	var prop: Dictionary = props[held_prop_index]
	prop["carried"] = false
	prop["thrown"] = true
	prop["pos"] = player_pos + player_facing * 34.0
	prop["vel"] = player_facing * THROW_SPEED
	props[held_prop_index] = prop
	held_prop_index = -1
	chaos_score += 12
	_add_shake(2.0)
	_play_sfx("chaos_throw")
	_trigger_flash(Color("b8ff65"), 0.06)
	_spawn_impact_ring(player_pos + player_facing * 24.0, Color("b8ff65"))


func _damage_prop(prop_index: int, amount: int, count_for_combo: bool = true) -> void:
	var prop: Dictionary = props[prop_index]
	var kind := str(prop.get("kind", "crate"))
	var hp: int = int(prop.get("hp", 1)) - amount
	prop["hp"] = hp
	prop["impact_timer"] = 0.48
	if hp <= 0:
		break_feedback_timer = 0.86
		break_feedback_pos = prop.get("pos", Vector2.ZERO)
		break_feedback_material = _prop_material(kind)
		break_feedback_color = _prop_break_ring_color(kind)
		_spawn_prop_debris_burst(prop, true)
		prop["active"] = false
		prop["carried"] = false
		prop["thrown"] = false
		if held_prop_index == prop_index:
			held_prop_index = -1
		destroyed_props += 1
		chaos_score += 18
		_pulse_npcs()
		if count_for_combo:
			_register_combo(4)
		_add_shake(_prop_break_shake(kind, true))
		_play_prop_break_sfx(kind, true)
		_spawn_impact_ring(prop.get("pos", Vector2.ZERO), _prop_break_ring_color(kind))
	elif count_for_combo:
		_spawn_prop_debris_burst(prop, false)
		_add_shake(_prop_break_shake(kind, false))
		_register_combo(1)
	props[prop_index] = prop


func _damage_npc(npc_index: int, amount: int, push_direction: Vector2, count_for_combo: bool = true) -> void:
	var npc: Dictionary = npcs[npc_index]
	var health: int = int(npc.get("health", 1)) - amount
	npc["health"] = health
	npc["hit_recovery_timer"] = 0.48
	var npc_pos: Vector2 = npc.get("pos", Vector2.ZERO)
	npc_pos += push_direction * ATTACK_PUSH * (0.22 if bool(npc.get("boss", false)) else 0.34)
	npc_pos.x = clampf(npc_pos.x, ARENA_RECT.position.x + 18.0, ARENA_RECT.position.x + ARENA_RECT.size.x - 18.0)
	npc_pos.y = clampf(npc_pos.y, ARENA_RECT.position.y + 18.0, ARENA_RECT.position.y + ARENA_RECT.size.y - 18.0)
	npc["pos"] = npc_pos
	if bool(npc.get("boss", false)) or str(npc.get("archetype", "")) == "guard":
		npc["state"] = "hostile"
	else:
		npc["state"] = "panic"
	if health <= 0:
		npc["active"] = false
		defeated_npcs += 1
		chaos_score += 28 if not bool(npc.get("boss", false)) else 80
		if count_for_combo:
			_register_combo(4)
		_add_shake(7.0 if bool(npc.get("boss", false)) else 4.5)
		_spawn_debris_burst(npc_pos, Color("ff5fd2"), _chaos_npc_atlas_cell(str(npc.get("archetype", "panicker")), npc), 12 if bool(npc.get("boss", false)) else 7)
		_spawn_impact_ring(npc_pos, Color("ff5fd2"))
	else:
		chaos_score += 8
		if count_for_combo:
			_register_combo(2)
		_add_shake(2.5)
		_spawn_debris_burst(npc_pos, Color("ffc857"), _chaos_npc_atlas_cell(str(npc.get("archetype", "panicker")), npc), 4)
		_spawn_impact_ring(npc_pos, Color("ffc857"))
	npcs[npc_index] = npc


func _hit_player(amount: int, push_direction: Vector2) -> void:
	if player_hit_cd > 0.0:
		return
	player_hit_cd = 0.7
	player_health = max(player_health - amount, 0)
	player_pos -= push_direction * 26.0
	player_pos.x = clampf(player_pos.x, ARENA_RECT.position.x, ARENA_RECT.position.x + ARENA_RECT.size.x)
	player_pos.y = clampf(player_pos.y, ARENA_RECT.position.y, ARENA_RECT.position.y + ARENA_RECT.size.y)
	_break_combo()
	_add_shake(6.0 + amount)
	_play_sfx("chaos_alarm")
	_trigger_flash(Color("ff6b57"), 0.1)
	_spawn_impact_ring(player_pos, Color("ff6b57"))


func _pulse_npcs() -> void:
	for index in range(npcs.size()):
		var npc: Dictionary = npcs[index]
		if not bool(npc.get("active", false)):
			continue
		var archetype: String = str(npc.get("archetype", "panicker"))
		if archetype in ["panicker", "runner"]:
			npc["state"] = "panic"
		elif archetype == "guard":
			npc["state"] = "hostile"
		elif archetype == "hype":
			npc["state"] = "cheer"
		npcs[index] = npc


func _mission_complete() -> bool:
	match _mission_type():
		"destruction":
			return destroyed_props >= int(active_stage.get("destruction_target", 0))
		"brawl":
			return defeated_npcs >= int(active_stage.get("brawl_target", 0))
		"combo":
			return chaos_score >= int(active_stage.get("chaos_target", 0))
		"survive":
			return mission_time >= float(active_stage.get("survive_seconds", 20))
		"escape":
			return chaos_score >= int(active_stage.get("escape_threshold", 0)) and EXIT_RECT.has_point(player_pos)
		"boss":
			return not _boss_alive()
		_:
			return false


func _boss_alive() -> bool:
	for npc in npcs:
		if bool(npc.get("active", false)) and bool(npc.get("boss", false)):
			return true
	return false


func _boss_phase_level_from_npc(npc: Dictionary) -> int:
	if not bool(npc.get("boss", false)):
		return 0
	var max_health: int = max(1, int(active_stage.get("boss_health", int(npc.get("health", 1)))))
	var health: int = clampi(int(npc.get("health", max_health)), 0, max_health)
	var health_ratio: float = clampf(float(health) / float(max_health), 0.0, 1.0)
	if health_ratio <= 0.33:
		return 3
	if health_ratio <= 0.58:
		return 2
	if health_ratio <= 0.78:
		return 1
	return 0


func _current_boss_phase_level() -> int:
	for npc in npcs:
		var npc_dict: Dictionary = npc
		if bool(npc_dict.get("active", false)) and bool(npc_dict.get("boss", false)):
			return _boss_phase_level_from_npc(npc_dict)
	return 0


func _mission_type() -> String:
	return _mission_type_from(active_stage)


func _mission_type_from(stage: Dictionary) -> String:
	return str(stage.get("mission_type", "destruction"))


func _tick_runtime_events() -> void:
	if player_health <= 1 and not critical_notice_shown:
		critical_notice_shown = true
		_show_runtime_notice("chaos.notice.critical.title", "chaos.notice.critical.body", {}, 1.8)
		_trigger_flash(Color("ff6b57"), 0.12)
		_play_sfx("chaos_alarm")
	if _mission_type() == "escape" and not escape_exit_notice_shown and chaos_score >= int(active_stage.get("escape_threshold", 0)):
		escape_exit_notice_shown = true
		_show_runtime_notice("chaos.notice.escape.title", "chaos.notice.escape.body", {}, 1.9)
		_trigger_flash(Color("ffc857"), 0.1)
		_play_sfx("ui_confirm")


func _win_stage() -> void:
	var medal: int = _calculate_medal(chaos_score, active_stage.get("medal_score_targets", []))
	var base_reward: int = int(active_stage.get("chaos_target", 0)) / 10 + 20
	base_reward = int(active_stage.get("bonus_style_reward", 20)) + int(active_stage.get("map_id", 1)) * 4
	var medal_bonus: int = medal * 10
	var best_delta: String = _best_delta_text(chaos_score, current_stage_id)
	SaveBus.set_value("style_points", int(SaveBus.get_value("style_points", 0)) + base_reward + medal_bonus)
	_store_stage_result(current_stage_id, medal, chaos_score)
	_unlock_chaos_director_milestones(active_stage, medal)
	var next_note: String = _record_chaos_director_note(active_stage, true, medal)
	var unlocked_rewards: Array = _claim_completed_map_rewards()
	SaveBus.bump_to_stage(min(current_stage_id + 1, library.stage_count()))

	if unlocked_rewards.is_empty():
		menu_notice_key = "chaos.info.cleared"
		menu_notice_params = {
			"medal": _medal_name(medal),
			"score": chaos_score,
			"reward": base_reward,
			"bonus": medal_bonus,
			"next": next_note,
		}
	else:
		var reward_info: Dictionary = unlocked_rewards[0]
		menu_notice_key = "chaos.info.map_reward"
		menu_notice_params = {
			"map": _map_text(int(reward_info.get("map_id", active_stage.get("map_id", 1)))),
			"medal": _medal_name(medal),
			"score": chaos_score,
			"reward": base_reward,
			"bonus": medal_bonus,
			"costume": _costume_name(str(reward_info.get("costume", ""))),
			"next": next_note,
		}

	_present_result_card(
		"chaos.result.win.title",
		"chaos.result.win.summary",
		"chaos.result.win.hint",
			{
				"medal": _medal_name(medal),
				"score": chaos_score,
				"combo": combo_peak,
				"reward": base_reward,
				"bonus": medal_bonus,
				"best": _best_summary(current_stage_id),
				"delta": best_delta,
				"destroyed": destroyed_props,
				"defeated": defeated_npcs,
				"next": next_note,
			}
		)
	_play_sfx("chaos_clear")
	_start_director_pulse("clear", Color("b8ff65"), 1.0)
	_add_shake(9.0)
	_refresh_stage_selector(min(current_stage_id + 1, library.stage_count()))
	_show_menu()


func _fail_stage() -> void:
	var fail_reason: String = _fail_reason_text()
	var next_note: String = _record_chaos_director_note(active_stage, false, 0)
	menu_notice_key = "chaos.info.failed"
	menu_notice_params = {
		"time": _format_time(mission_time),
		"score": chaos_score,
		"goal": _mission_goal_text(active_stage, false),
		"next": next_note,
	}
	_present_result_card(
		"chaos.result.fail.title",
		"chaos.result.fail.summary",
		"chaos.result.fail.hint",
			{
				"time": _format_time(mission_time),
				"score": chaos_score,
				"combo": combo_peak,
				"goal": _mission_goal_text(active_stage, false),
				"reason": fail_reason,
				"destroyed": destroyed_props,
				"defeated": defeated_npcs,
				"hazard": _hazard_text(active_stage),
				"next": next_note,
			}
			)
	_play_sfx("chaos_fail")
	_start_director_pulse("fail", Color("ff6b57"), 1.0)
	_add_shake(11.0)
	_refresh_stage_selector(current_stage_id)
	_show_menu()


func _refresh_stage_selector(preferred_stage_id: int = -1) -> void:
	suppress_selector_sfx = true
	stage_selector.clear()
	var unlocked: int = int(SaveBus.get_value("highest_stage", 1))
	var progression_key := "progression_node_label_tr" if LocaleBus.get_locale() == "tr" else "progression_node_label_en"
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		var stage_id: int = int(stage_dict.get("stage_id", 1))
		if stage_id > unlocked:
			break
		stage_selector.add_item(
			"%s | %s | %s | %s"
			% [
				stage_dict.get("display_name", ""),
				_translate_mission_type(str(stage_dict.get("mission_type", "destruction"))),
				_medal_badge(_get_best_medal(stage_id)),
				stage_dict.get(progression_key, ""),
			],
			stage_id
		)

	var fallback_stage_id := preferred_stage_id
	if fallback_stage_id < 1:
		fallback_stage_id = int(SaveBus.get_value("last_stage", 1))
	_select_stage_selector_id(fallback_stage_id)
	suppress_selector_sfx = false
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
	if not suppress_selector_sfx:
		_play_sfx("ui_select")
	preview_stage_id = stage_selector.get_item_id(index)
	preview_stage = library.get_stage(preview_stage_id)
	if mode == "menu":
		_apply_locale()


func _on_start_pressed() -> void:
	if stage_selector.get_item_count() == 0:
		return
	_play_sfx("ui_confirm")
	_start_stage(stage_selector.get_selected_id())


func _on_retry_pressed() -> void:
	_play_sfx("ui_confirm")
	_start_stage(current_stage_id)


func _on_language_pressed() -> void:
	_play_sfx("ui_select")
	LocaleBus.toggle_locale()


func _on_pause_pressed() -> void:
	_pause_game()


func _on_pause_resume_pressed() -> void:
	_resume_game()


func _on_pause_restart_pressed() -> void:
	if mode != "pause":
		return
	_play_sfx("ui_confirm")
	_pulse_haptic(18)
	_hide_pause_overlay()
	_start_stage(current_stage_id)


func _on_pause_sfx_pressed() -> void:
	if mode != "pause":
		return
	_set_sfx_enabled(not sfx_enabled)


func _on_pause_shake_pressed() -> void:
	if mode != "pause":
		return
	_set_shake_enabled(not shake_enabled)


func _on_pause_haptics_pressed() -> void:
	if mode != "pause":
		return
	_set_haptics_enabled(not haptics_enabled)


func _on_pause_exit_pressed() -> void:
	_hide_pause_overlay()
	_show_menu()
	_play_sfx("ui_back")


func _on_touch_punch_pressed() -> void:
	if mode == "play":
		_request_attack("punch")


func _on_touch_kick_pressed() -> void:
	if mode == "play":
		_request_attack("kick")


func _on_touch_grab_pressed() -> void:
	if mode == "play":
		_try_grab_or_throw()


func _on_spawn_prop_pressed() -> void:
	if mode == "play":
		_spawn_freeplay_prop()


func _on_spawn_npc_pressed() -> void:
	if mode == "play":
		_spawn_freeplay_npc()


func _on_freeplay_button_pressed() -> void:
	if mode != "play":
		return
	freeplay_panel_open = not freeplay_panel_open
	_play_sfx("ui_select")
	_refresh_touch_action_buttons()
	queue_redraw()


func _on_freeplay_spawn_prop_pressed() -> void:
	if mode == "play":
		_spawn_freeplay_prop(_selected_option_metadata(freeplay_prop_selector, "crate"))


func _on_freeplay_spawn_npc_pressed() -> void:
	if mode == "play":
		_spawn_freeplay_npc(_selected_option_metadata(freeplay_npc_selector, "panicker"))


func _on_freeplay_spawn_hazard_pressed() -> void:
	if mode == "play":
		_spawn_freeplay_hazard(_selected_option_metadata(freeplay_hazard_selector, "blast_barrel"))


func _on_freeplay_clear_pressed() -> void:
	_clear_freeplay_spawns()


func _on_freeplay_preset_pressed() -> void:
	_spawn_freeplay_preset()


func _on_locale_changed(_locale: String) -> void:
	_apply_locale()


func _apply_locale() -> void:
	start_button.text = _t("common.button.start_stage")
	retry_button.text = _t("common.button.retry")
	language_button.text = _t(
		"common.language_toggle",
		{"locale": _t("common.locale.%s" % LocaleBus.get_locale())}
	)
	pause_button.text = _t("chaos.pause.button")
	touch_move_label.text = _t("chaos.touch.move")
	title_label.text = _t("chaos.title")
	_populate_freeplay_selectors()
	_refresh_freeplay_panel()
	_refresh_pause_overlay()
	_refresh_runtime_notice()
	_refresh_intro_overlay()
	_refresh_touch_action_buttons()
	if mode == "menu":
		_refresh_stage_selector(preview_stage_id)
	if mode in ["play", "pause"] and not active_stage.is_empty():
		_update_play_labels()
	else:
		status_label.text = _t(
			"chaos.menu.status",
			{
				"style_points": int(SaveBus.get_value("style_points", 0)),
				"maps": _completed_map_count(),
				"total": int(library.config.get("map_count", 10)),
				"costumes": _saved_string_array("unlocked_costumes").size(),
				"presets": _saved_array("saved_freeplay_presets").size(),
				"milestones": _saved_string_array("director_milestones").size(),
			}
		)
		info_label.text = _t(menu_notice_key, menu_notice_params)
		detail_label.text = _build_menu_detail()
	_refresh_result_card()
	queue_redraw()


func _draw_boss_focus() -> void:
	if mode != "play" or _mission_type() != "boss" or not _boss_alive():
		return
	var boss_pos := _boss_position()
	if boss_pos == Vector2.ZERO:
		return
	var pulse := 0.22 + 0.14 * (0.5 + 0.5 * sin(mission_time * 5.0))
	draw_arc(boss_pos, 32.0 + sin(mission_time * 4.0) * 2.0, 0.0, TAU, 32, Color(1.0, 0.42, 0.34, pulse), 3.0)
	if player_pos.distance_to(boss_pos) > 180.0:
		var color := Color(1.0, 0.42, 0.34, 0.22 + pulse * 0.32)
		draw_line(player_pos, boss_pos, color, 2.0)
		var direction := (boss_pos - player_pos).normalized()
		var tip := player_pos + direction * 56.0
		draw_line(tip, tip - direction.rotated(0.42) * 16.0, color, 2.0)
		draw_line(tip, tip - direction.rotated(-0.42) * 16.0, color, 2.0)


func _draw_critical_feedback() -> void:
	if mode != "play" or player_health > 1:
		return
	var pulse := 0.08 + 0.08 * (0.5 + 0.5 * sin(mission_time * 8.0))
	var rect := Rect2(Vector2.ZERO, get_viewport_rect().size)
	draw_rect(rect, Color(1.0, 0.2, 0.2, pulse), false, 8.0)
	draw_rect(rect.grow(-14.0), Color(1.0, 0.42, 0.34, pulse * 0.55), false, 3.0)


func _update_play_labels() -> void:
	status_label.text = _t(
		"chaos.status.play",
		{
			"stage": active_stage.get("display_name", "C1-01"),
			"health": player_health,
			"score": chaos_score,
			"combo": combo_count,
			"time": _format_time(mission_time),
		}
	)
	info_label.text = _t(
		"chaos.info.play",
		{
			"goal": _mission_goal_text(active_stage, false),
			"carry": _carry_text(),
			"exit_state": _escape_state_text(),
			"boss": _boss_status_text(),
			"threat": _hazard_runtime_text(),
		}
	)
	info_label.text += "\n" + _stage_brief_text(active_stage)
	detail_label.text = _t(
		"chaos.info.goals",
		{
			"best": _best_summary(current_stage_id),
			"reward": int(active_stage.get("bonus_style_reward", 0)),
			"npcs": _npc_mix_text(active_stage),
			"hazard": _hazard_text(active_stage),
			"controls": _t("chaos.controls"),
		}
	)


func _build_menu_detail() -> String:
	if preview_stage.is_empty():
		return ""
	var lines: Array[String] = []
	lines.append(
		_t(
			"chaos.preview.detail",
			{
				"stage": preview_stage.get("display_name", "C1-01"),
				"map": _map_text(int(preview_stage.get("map_id", 1))),
				"mission_type": _translate_mission_type(str(preview_stage.get("mission_type", "destruction"))),
				"goal": _mission_goal_text(preview_stage, true),
				"npcs": _npc_mix_text(preview_stage),
				"hazard": _hazard_text(preview_stage),
				"best": _best_summary(int(preview_stage.get("stage_id", 1))),
			}
		)
		)
	lines.append(_preview_reward_line(preview_stage))
	lines.append(_menu_loadout_line())
	lines.append(_freeplay_preset_line())
	lines.append(_director_milestone_line())
	lines.append(_director_note_line())
	lines.append(_stage_brief_text(preview_stage))
	return "\n".join(lines)


func _mission_goal_text(stage: Dictionary, preview_mode: bool) -> String:
	var mission_type: String = _mission_type_from(stage)
	match mission_type:
		"destruction":
			return _t(
				"chaos.goal.destruction",
				{
					"target": int(stage.get("destruction_target", 0)),
					"progress": 0 if preview_mode else destroyed_props,
				}
			)
		"brawl":
			return _t(
				"chaos.goal.brawl",
				{
					"target": int(stage.get("brawl_target", 0)),
					"progress": 0 if preview_mode else defeated_npcs,
				}
			)
		"combo":
			return _t(
				"chaos.goal.combo",
				{
					"target": int(stage.get("chaos_target", 0)),
					"progress": 0 if preview_mode else chaos_score,
				}
			)
		"survive":
			return _t(
				"chaos.goal.survive",
				{
					"target": int(stage.get("survive_seconds", 0)),
					"progress": 0 if preview_mode else int(mission_time),
				}
			)
		"escape":
			return _t(
				"chaos.goal.escape",
				{
					"target": int(stage.get("escape_threshold", 0)),
					"progress": 0 if preview_mode else chaos_score,
					"exit_state": _t("chaos.exit.preview") if preview_mode else _escape_state_text(),
				}
			)
		"boss":
			return _t(
				"chaos.goal.boss",
				{
					"progress": int(stage.get("boss_health", 0)) if preview_mode else _boss_health(),
				}
			)
		_:
			return ""


func _boss_health() -> int:
	for npc in npcs:
		if bool(npc.get("active", false)) and bool(npc.get("boss", false)):
			return int(npc.get("health", 0))
	return 0


func _escape_state_text() -> String:
	if _mission_type() != "escape":
		return _t("chaos.exit.none")
	if chaos_score >= int(active_stage.get("escape_threshold", 0)):
		return _t("chaos.exit.open")
	return _t("chaos.exit.locked")


func _boss_status_text() -> String:
	if _mission_type() != "boss":
		return _t("chaos.boss.none")
	if _boss_alive():
		return _t("chaos.boss.alive", {"hp": _boss_health()})
	return _t("chaos.boss.down")


func _carry_text() -> String:
	if held_prop_index < 0 or held_prop_index >= props.size():
		return _t("chaos.carry.none")
	var prop: Dictionary = props[held_prop_index]
	return _t("chaos.carry.holding", {"prop": _prop_name(str(prop.get("kind", "crate")))})


func _npc_mix_text(stage: Dictionary) -> String:
	var mix: Array = stage.get("npc_mix", [])
	var translated: Array[String] = []
	for archetype in mix:
		translated.append(_t("chaos.npc.%s" % str(archetype)))
	if _mission_type_from(stage) == "boss":
		translated.append(_t("chaos.npc.boss"))
	return ", ".join(translated)


func _hazard_text(stage: Dictionary) -> String:
	var hazard_type: String = str(stage.get("hazard_type", "none"))
	return _hazard_name_by_type(hazard_type)


func _hazard_name_by_type(hazard_type: String) -> String:
	return _t("chaos.hazard.%s" % hazard_type)


func _hazard_runtime_text() -> String:
	if mode != "play" or active_stage.is_empty():
		return _t("chaos.hazard.runtime.none")
	if hazards.is_empty():
		return _t("chaos.hazard.runtime.none")
	var hazard: Dictionary = hazards[0]
	var hazard_name: String = _hazard_text(active_stage)
	if str(hazard.get("type", "none")) == "none":
		return _t("chaos.hazard.runtime.none")
	if bool(hazard.get("live", false)):
		return _t("chaos.hazard.runtime.live", {"hazard": hazard_name})
	if float(hazard.get("timer", 0.0)) <= hazard_warning_window_value:
		return _t("chaos.hazard.runtime.incoming", {"hazard": hazard_name})
	return _t(
		"chaos.hazard.runtime.cooldown",
		{
			"hazard": hazard_name,
			"time": _format_time(maxf(float(hazard.get("timer", 0.0)), 0.0)),
		}
	)


func _calculate_medal(score: int, medal_targets: Array) -> int:
	if medal_targets.size() < 3:
		return 0
	var earned := 0
	for target in medal_targets:
		if score >= int(target):
			earned += 1
	return earned


func _medal_name(medal: int) -> String:
	match medal:
		3:
			return _t("chaos.medal.gold")
		2:
			return _t("chaos.medal.silver")
		1:
			return _t("chaos.medal.bronze")
		_:
			return _t("chaos.medal.none")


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


func _store_stage_result(stage_id: int, medal: int, score: int) -> void:
	var best_scores: Dictionary = _saved_dict("best_scores")
	var stage_key := str(stage_id)
	best_scores[stage_key] = max(int(best_scores.get(stage_key, 0)), score)
	SaveBus.set_value("best_scores", best_scores)

	var best_medals: Dictionary = _saved_dict("best_medals")
	best_medals[stage_key] = max(int(best_medals.get(stage_key, 0)), medal)
	SaveBus.set_value("best_medals", best_medals)

	var cleared_missions: Dictionary = _saved_dict("cleared_missions")
	cleared_missions[stage_key] = true
	SaveBus.set_value("cleared_missions", cleared_missions)


func _unlock_chaos_director_milestones(stage: Dictionary, medal: int) -> void:
	_add_string_unlock("director_milestones", "first_clear")
	if destroyed_props >= max(1, int(stage.get("destruction_target", 1)) / 2):
		_add_string_unlock("director_milestones", "prop_director")
	if combo_peak >= 4 or chaos_score >= int(stage.get("chaos_target", 0)):
		_add_string_unlock("director_milestones", "combo_editor")
	if defeated_npcs >= max(1, int(stage.get("brawl_target", 1)) / 2):
		_add_string_unlock("director_milestones", "crowd_control")
	if medal >= 3:
		_add_string_unlock("director_milestones", "gold_scene")
	if str(stage.get("mission_type", "")) == "boss":
		_add_string_unlock("director_milestones", "boss_scene")


func _add_string_unlock(key: String, value: String) -> bool:
	var values: Array[String] = _saved_string_array(key)
	if values.has(value):
		return false
	values.append(value)
	SaveBus.set_value(key, values)
	return true


func _get_best_score(stage_id: int) -> int:
	return int(_saved_dict("best_scores").get(str(stage_id), 0))


func _get_best_medal(stage_id: int) -> int:
	return int(_saved_dict("best_medals").get(str(stage_id), 0))


func _best_summary(stage_id: int) -> String:
	var best_score: int = _get_best_score(stage_id)
	var best_medal: int = _get_best_medal(stage_id)
	if best_score <= 0:
		return _t("chaos.best.none")
	return _t(
		"chaos.best.value",
		{
			"score": best_score,
			"medal": _medal_name(best_medal),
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


func _claim_completed_map_rewards() -> Array:
	var claimed_maps: Array[String] = _saved_string_array("claimed_map_rewards")
	var unlocked_costumes: Array[String] = _saved_string_array("unlocked_costumes")
	var unlocked_rewards: Array = []
	var changed := false

	for map_id in range(1, int(library.config.get("map_count", 10)) + 1):
		var map_key := str(map_id)
		if claimed_maps.has(map_key):
			continue
		if not _is_map_complete(map_id):
			continue
		var reward: Dictionary = _map_reward(map_id)
		claimed_maps.append(map_key)
		if not unlocked_costumes.has(str(reward.get("costume", ""))):
			unlocked_costumes.append(str(reward.get("costume", "")))
		unlocked_rewards.append(
			{
				"map_id": map_id,
				"costume": str(reward.get("costume", "")),
			}
		)
		changed = true

	if changed:
		SaveBus.set_value("claimed_map_rewards", claimed_maps)
		SaveBus.set_value("unlocked_costumes", unlocked_costumes)
	return unlocked_rewards


func _completed_map_count() -> int:
	var cleared := 0
	for map_id in range(1, int(library.config.get("map_count", 10)) + 1):
		if _is_map_complete(map_id):
			cleared += 1
	return cleared


func _is_map_complete(map_id: int) -> bool:
	var cleared_missions: Dictionary = _saved_dict("cleared_missions")
	var start_stage := (map_id - 1) * MAP_MISSION_COUNT + 1
	for stage_id in range(start_stage, start_stage + MAP_MISSION_COUNT):
		if not bool(cleared_missions.get(str(stage_id), false)):
			return false
	return true


func _map_clear_count(map_id: int) -> int:
	var cleared_missions: Dictionary = _saved_dict("cleared_missions")
	var start_stage := (map_id - 1) * MAP_MISSION_COUNT + 1
	var cleared := 0
	for stage_id in range(start_stage, start_stage + MAP_MISSION_COUNT):
		if bool(cleared_missions.get(str(stage_id), false)):
			cleared += 1
	return cleared


func _preview_reward_line(stage: Dictionary) -> String:
	var map_id: int = int(stage.get("map_id", 1))
	var reward: Dictionary = _map_reward(map_id)
	if reward.is_empty():
		return ""
	var params := {
		"map": _map_text(map_id),
		"cleared": _map_clear_count(map_id),
		"total": MAP_MISSION_COUNT,
		"costume": _costume_name(str(reward.get("costume", ""))),
	}
	if _is_map_complete(map_id):
		return _t("chaos.preview.reward_done", params)
	return _t("chaos.preview.reward_progress", params)


func _menu_loadout_line() -> String:
	var active_costume: String = _latest_unlock_id("unlocked_costumes", "starter_streetwear")
	var next_map: int = _next_locked_map_id()
	if next_map <= 0:
		return _t("chaos.menu.loadout_complete", {"costume": _costume_name(active_costume)})
	var reward: Dictionary = _map_reward(next_map)
	return _t(
		"chaos.menu.loadout",
		{
			"costume": _costume_name(active_costume),
			"map": _map_text(next_map),
			"next_costume": _costume_name(str(reward.get("costume", "starter_streetwear"))),
		}
	)


func _freeplay_preset_line() -> String:
	var presets := _saved_array("saved_freeplay_presets")
	if presets.is_empty():
		return _t("chaos.freeplay.saved.none")
	var latest: Dictionary = presets[presets.size() - 1]
	return _t(
		"chaos.freeplay.saved.status",
		{
			"presets": presets.size(),
			"map": _map_text(int(latest.get("map", 1))),
			"count": int(latest.get("count", 0)),
			"type": _translate_mission_type(str(latest.get("mission_type", "destruction"))),
		}
	)


func _director_milestone_line() -> String:
	var milestones := _saved_string_array("director_milestones")
	if milestones.is_empty():
		return _t("chaos.director.none")
	var latest := str(milestones[milestones.size() - 1])
	return _t(
		"chaos.director.status",
		{
			"count": milestones.size(),
			"latest": _chaos_director_name(latest),
			"next": _chaos_next_director_goal(milestones),
		}
	)


func _chaos_next_director_goal(milestones: Array[String]) -> String:
	for id in ["sandbox_blueprint", "prop_director", "combo_editor", "crowd_control", "gold_scene", "boss_scene"]:
		if not milestones.has(id):
			return _chaos_director_name(id)
	return _t("chaos.director.next.complete")


func _chaos_director_name(id: String) -> String:
	return _t("chaos.director.%s" % id)


func _record_chaos_director_note(stage: Dictionary, won: bool, medal: int) -> String:
	var note_id := "prop_weapon"
	if won:
		if medal < 3:
			note_id = "score_scene"
		elif destroyed_props < max(1, int(stage.get("destruction_target", 1)) / 2):
			note_id = "break_props"
		elif combo_peak < 4:
			note_id = "chain_combo"
		elif str(stage.get("mission_type", "")) == "boss":
			note_id = "boss_replay"
		else:
			note_id = "next_map"
	else:
		match str(stage.get("mission_type", "destruction")):
			"escape":
				note_id = "open_exit"
			"survive":
				note_id = "create_space"
			"boss":
				note_id = "boss_pressure"
			_:
				note_id = "prop_weapon"
	_push_limited_string("director_notes", note_id, 8)
	return _chaos_note_name(note_id)


func _push_limited_string(key: String, value: String, limit: int) -> void:
	var values: Array[String] = _saved_string_array(key)
	values.append(value)
	while values.size() > limit:
		values.remove_at(0)
	SaveBus.set_value(key, values)


func _director_note_line() -> String:
	var notes := _saved_string_array("director_notes")
	if notes.is_empty():
		return _t("chaos.note.none")
	var latest := str(notes[notes.size() - 1])
	return _t("chaos.note.status", {"count": notes.size(), "latest": _chaos_note_name(latest)})


func _chaos_note_name(id: String) -> String:
	return _t("chaos.note.%s" % id)


func _next_locked_map_id() -> int:
	for map_id in range(1, int(library.config.get("map_count", 10)) + 1):
		if not _is_map_complete(map_id):
			return map_id
	return -1


func _map_reward(map_id: int) -> Dictionary:
	return MAP_REWARD_TRACK.get(map_id, MAP_REWARD_TRACK.get(((map_id - 1) % MAP_REWARD_TRACK.size()) + 1, {}))


func _latest_unlock_id(key: String, fallback: String) -> String:
	var values: Array[String] = _saved_string_array(key)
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


func _saved_bool(key: String, fallback: bool) -> bool:
	var payload = SaveBus.get_value(key, fallback)
	if payload is bool:
		return payload
	if payload is int:
		return int(payload) != 0
	if payload is String:
		var normalized := str(payload).strip_edges().to_lower()
		return normalized in ["1", "true", "yes", "on"]
	return fallback


func _best_delta_text(score: int, stage_id: int) -> String:
	var best_scores := _saved_dict("best_scores")
	var stage_key := str(stage_id)
	if not best_scores.has(stage_key):
		return _t("chaos.best.delta.first")
	var previous_best: int = int(best_scores.get(stage_key, 0))
	if score > previous_best:
		return _t("chaos.best.delta.up", {"delta": score - previous_best})
	if score == previous_best:
		return _t("chaos.best.delta.tie")
	return _t("chaos.best.delta.down", {"delta": previous_best - score})


func _fail_reason_text() -> String:
	match _mission_type():
		"boss":
			return _t("chaos.fail_reason.boss")
		"escape":
			if chaos_score >= int(active_stage.get("escape_threshold", 0)):
				return _t("chaos.fail_reason.escape_open")
			return _t("chaos.fail_reason.escape_locked")
		"survive":
			return _t("chaos.fail_reason.survive")
		_:
			return _t("chaos.fail_reason.hp")


func _set_sfx_enabled(enabled: bool, with_feedback: bool = true) -> void:
	if sfx_enabled == enabled:
		return
	if with_feedback and sfx_enabled and not enabled:
		_play_sfx("ui_select")
	sfx_enabled = enabled
	SaveBus.set_value("sfx_enabled", sfx_enabled)
	_refresh_pause_overlay()
	if with_feedback and sfx_enabled:
		_play_sfx("ui_select")
	if with_feedback:
		_pulse_haptic(12)


func _set_shake_enabled(enabled: bool, with_feedback: bool = true) -> void:
	if shake_enabled == enabled:
		return
	shake_enabled = enabled
	SaveBus.set_value("shake_enabled", shake_enabled)
	if not shake_enabled:
		screen_shake = 0.0
	_refresh_pause_overlay()
	queue_redraw()
	if with_feedback:
		_play_sfx("ui_select")
		_pulse_haptic(14)


func _set_haptics_enabled(enabled: bool, with_feedback: bool = true) -> void:
	if haptics_enabled == enabled:
		return
	haptics_enabled = enabled
	SaveBus.set_value("haptics_enabled", haptics_enabled)
	_refresh_pause_overlay()
	if with_feedback:
		_play_sfx("ui_select")
		_pulse_haptic(18, true)


func _pulse_haptic(duration_ms: int, force: bool = false) -> void:
	if not haptics_enabled or duration_ms <= 0:
		return
	if haptic_cooldown > 0.0 and not force:
		return
	haptic_cooldown = 0.08 if not force else 0.14
	Input.vibrate_handheld(duration_ms)


func _map_text(map_id: int) -> String:
	return _t("chaos.map.%s" % map_id)


func _translate_mission_type(mission_type: String) -> String:
	return _t("chaos.mission_type.%s" % mission_type)


func _costume_name(costume_id: String) -> String:
	return _t("chaos.costume.%s" % costume_id)


func _prop_name(prop_kind: String) -> String:
	return _t("chaos.prop.%s" % prop_kind)


func _prop_rect(prop: Dictionary) -> Rect2:
	var pos: Vector2 = prop.get("pos", Vector2.ZERO)
	var kind: String = str(prop.get("kind", "crate"))
	var size := Vector2(32.0, 32.0)
	if kind == "bench":
		size = Vector2(46.0, 18.0)
	elif kind == "screen":
		size = Vector2(28.0, 38.0)
	elif kind == "cone":
		size = Vector2(22.0, 22.0)
	elif kind == "trashcan":
		size = Vector2(30.0, 38.0)
	elif kind == "vending":
		size = Vector2(42.0, 58.0)
	elif kind == "speaker_box":
		size = Vector2(34.0, 44.0)
	elif kind == "street_sign":
		size = Vector2(42.0, 46.0)
	elif kind == "cart":
		size = Vector2(50.0, 34.0)
	elif kind == "lamp":
		size = Vector2(26.0, 56.0)
	elif kind == "plant":
		size = Vector2(38.0, 42.0)
	elif kind == "foam_cube":
		size = Vector2(34.0, 34.0)
	elif kind == "arcade_cabinet":
		size = Vector2(44.0, 58.0)
	elif kind == "office_chair":
		size = Vector2(36.0, 34.0)
	elif kind == "gym_bag":
		size = Vector2(42.0, 28.0)
	elif kind == "food_tray":
		size = Vector2(48.0, 24.0)
	elif kind == "laundry_cart":
		size = Vector2(52.0, 38.0)
	elif kind == "neon_totem":
		size = Vector2(30.0, 60.0)
	elif kind == "toy_block":
		size = Vector2(38.0, 38.0)
	elif kind == "camera_tripod":
		size = Vector2(34.0, 54.0)
	return Rect2(pos - size * 0.5, size)


func _prop_damage_ratio(prop: Dictionary) -> float:
	var max_hp := maxf(float(prop.get("max_hp", prop.get("hp", 1))), 1.0)
	return clampf(1.0 - float(prop.get("hp", max_hp)) / max_hp, 0.0, 1.0)


func _prop_max_hp(prop_kind: String) -> int:
	match prop_kind:
		"cone", "foam_cube", "plant", "food_tray", "gym_bag":
			return 2
		"vending", "cart", "arcade_cabinet", "laundry_cart", "neon_totem":
			return 4
		_:
			return 3


func _prop_color(prop_kind: String) -> Color:
	match prop_kind:
		"barrel":
			return Color("ff6b57")
		"bench":
			return Color("b8ff65")
		"screen":
			return Color("57e3ff")
		"cone":
			return Color("ffc857")
		"trashcan":
			return Color("9aa4b7")
		"vending":
			return Color("ff5fd2")
		"speaker_box":
			return Color("1d2735")
		"street_sign":
			return Color("57e3ff")
		"cart":
			return Color("d0d7e6")
		"lamp":
			return Color("ffc857")
		"plant":
			return Color("79d65f")
		"foam_cube":
			return Color("ff8bdc")
		"arcade_cabinet":
			return Color("8c78ff")
		"office_chair":
			return Color("d0d7e6")
		"gym_bag":
			return Color("ff6b57")
		"food_tray":
			return Color("ffc857")
		"laundry_cart":
			return Color("57e3ff")
		"neon_totem":
			return Color("ff5fd2")
		"toy_block":
			return Color("b8ff65")
		"camera_tripod":
			return Color("f5f7fc")
		_:
			return Color("f5f7fc")


func _prop_material(prop_kind: String) -> String:
	match prop_kind:
		"barrel", "trashcan", "vending", "speaker_box", "street_sign", "cart", "arcade_cabinet", "office_chair", "laundry_cart", "neon_totem", "camera_tripod":
			return "metal"
		"bench", "crate", "toy_block":
			return "wood"
		"screen", "lamp":
			return "glass"
		"cone", "foam_cube", "gym_bag", "food_tray":
			return "rubber"
		"plant":
			return "wood"
		_:
			return "generic"


func _prop_secondary_color(prop_kind: String) -> Color:
	match prop_kind:
		"barrel", "trashcan", "cart":
			return Color("f5f7fc", 0.72)
		"vending":
			return Color("57e3ff", 0.72)
		"speaker_box":
			return Color("b8ff65", 0.72)
		"street_sign":
			return Color("ffc857", 0.72)
		"bench":
			return Color("6be47d", 0.72)
		"screen", "lamp":
			return Color("f5f7fc", 0.80)
		"cone", "foam_cube":
			return Color("f5f7fc", 0.72)
		"arcade_cabinet":
			return Color("57e3ff", 0.72)
		"office_chair":
			return Color("10141f", 0.45)
		"gym_bag":
			return Color("ffc857", 0.72)
		"food_tray":
			return Color("ff6b57", 0.58)
		"laundry_cart":
			return Color("f5f7fc", 0.72)
		"neon_totem":
			return Color("b8ff65", 0.76)
		"toy_block":
			return Color("57e3ff", 0.72)
		"camera_tripod":
			return Color("ff5fd2", 0.60)
		"plant":
			return Color("b8ff65", 0.72)
		"crate":
			return Color("ffc857", 0.72)
		_:
			return Color(0.0, 0.0, 0.0, 0.0)


func _prop_break_ring_color(prop_kind: String) -> Color:
	match _prop_material(prop_kind):
		"metal":
			return Color("ff6b57")
		"glass":
			return Color("57e3ff")
		"rubber":
			return Color("ffc857")
		"wood":
			return Color("b8ff65")
		_:
			return Color("f5f7fc")


func _prop_break_shake(prop_kind: String, destroyed: bool) -> float:
	var base := 4.2 if destroyed else 1.8
	match _prop_material(prop_kind):
		"metal":
			return base + 1.4
		"glass":
			return base + 0.6
		"rubber":
			return maxf(base - 0.9, 0.8)
		_:
			return base


func _prop_debris_count(prop_kind: String, destroyed: bool) -> int:
	var base := 12 if destroyed else 5
	match _prop_material(prop_kind):
		"glass":
			return base + 8
		"metal":
			return base + 4
		"wood":
			return base + 2
		"rubber":
			return max(base - 2, 3)
		_:
			return base


func _spawn_prop_debris_burst(prop: Dictionary, destroyed: bool) -> void:
	var kind := str(prop.get("kind", "crate"))
	_spawn_debris_burst(
		prop.get("pos", Vector2.ZERO),
		_prop_color(kind),
		_chaos_prop_atlas_cell(kind, prop),
		_prop_debris_count(kind, destroyed),
		_prop_material(kind),
		_prop_secondary_color(kind)
	)


func _play_prop_break_sfx(prop_kind: String, destroyed: bool) -> void:
	match _prop_material(prop_kind):
		"glass":
			_play_sfx("chaos_glass_break" if destroyed else "ui_select")
		"metal":
			_play_sfx("chaos_metal_break" if destroyed else "chaos_break")
		"rubber":
			_play_sfx("chaos_rubber_break" if destroyed else "ui_select")
		_:
			_play_sfx("chaos_wood_break" if destroyed else "chaos_break")


func _npc_color(state: String, archetype: String) -> Color:
	if archetype == "boss":
		return Color("ff6b57")
	if archetype == "thrower" and state == "hostile":
		return Color("ffc857")
	if archetype == "vendor":
		return Color("ff6b57" if state == "panic" else "ffc857")
	if archetype == "referee" and state == "hostile":
		return Color("f5f7fc")
	if archetype == "camera_fan":
		return Color("57e3ff" if state == "cheer" else "b8ff65")
	match state:
		"panic":
			return Color("ffc857")
		"hostile":
			return Color("ff5fd2")
		"cheer":
			return Color("b8ff65")
		_:
			return Color("57e3ff")


func _map_palette(map_id: int) -> Dictionary:
	match map_id:
		1:
			return {"sky": Color("171d22"), "base": Color("23302a"), "accent": Color("57e3ff"), "trim": Color("ffc857")}
		2:
			return {"sky": Color("1d1724"), "base": Color("2d2432"), "accent": Color("ff5fd2"), "trim": Color("ffc857")}
		3:
			return {"sky": Color("1c2330"), "base": Color("28303c"), "accent": Color("f5f7fc"), "trim": Color("57e3ff")}
		4:
			return {"sky": Color("1a182b"), "base": Color("1f2434"), "accent": Color("ff5fd2"), "trim": Color("b8ff65")}
		5:
			return {"sky": Color("18211d"), "base": Color("203127"), "accent": Color("b8ff65"), "trim": Color("ff6b57")}
		6:
			return {"sky": Color("202227"), "base": Color("2c2f36"), "accent": Color("f5f7fc"), "trim": Color("ffc857")}
		7:
			return {"sky": Color("18152a"), "base": Color("221f38"), "accent": Color("57e3ff"), "trim": Color("b8ff65")}
		8:
			return {"sky": Color("1d1719"), "base": Color("2a2326"), "accent": Color("ff6b57"), "trim": Color("ffc857")}
		9:
			return {"sky": Color("1b2632"), "base": Color("26313d"), "accent": Color("57e3ff"), "trim": Color("f5f7fc")}
		10:
			return {"sky": Color("190f22"), "base": Color("241c30"), "accent": Color("ff5fd2"), "trim": Color("57e3ff")}
		_:
			return {"sky": Color("10141f"), "base": Color("1b2533"), "accent": Color("57e3ff"), "trim": Color("ffc857")}


func _format_time(value: float) -> String:
	return "%.1f" % value


func _active_player_palette() -> Dictionary:
	var costume_id: String = _latest_unlock_id("unlocked_costumes", "starter_streetwear")
	return COSTUME_PALETTES.get(costume_id, COSTUME_PALETTES["starter_streetwear"])


func _spawn_impact_ring(position: Vector2, color: Color) -> void:
	if impact_rings.size() >= max_impact_rings_value:
		impact_rings.remove_at(0)
	if mode == "play":
		_start_director_pulse("impact", color, 0.24)
	impact_rings.append(
		{
			"pos": position,
			"radius": 14.0,
			"life": 0.42,
			"color": color,
		}
	)


func _spawn_debris_burst(position: Vector2, color: Color, atlas_seed: int, count: int, material: String = "generic", secondary_color: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	for shard_index in range(max(1, count)):
		if debris_shards.size() >= MAX_DEBRIS_SHARDS:
			debris_shards.remove_at(0)
		var seed := float(atlas_seed + shard_index * 17)
		var angle := seed * 1.618 + mission_time * 2.0
		var speed := 92.0 + fposmod(seed * 31.0, 164.0)
		var lift := 0.58 + fposmod(seed, 5.0) * 0.08
		var shard_color := color
		if secondary_color.a > 0.0 and shard_index % 3 == 1:
			shard_color = secondary_color
		debris_shards.append(
			{
				"pos": position + Vector2(cos(angle), sin(angle)) * fposmod(seed, 12.0),
				"vel": Vector2(cos(angle) * speed, sin(angle) * speed * 0.38 - speed * lift),
				"life": 0.46 + fposmod(seed, 7.0) * 0.045,
				"size": 7.0 + fposmod(seed, 13.0),
				"rotation": angle,
				"spin": -5.0 + fposmod(seed, 10.0),
				"color": Color(shard_color.r, shard_color.g, shard_color.b, 0.84),
				"atlas_seed": atlas_seed + shard_index,
				"material": material,
				"secondary_color": secondary_color,
			}
		)


func _trigger_flash(color: Color, alpha: float) -> void:
	flash_color = color
	flash_alpha = maxf(flash_alpha, alpha)
	queue_redraw()


func _start_director_pulse(kind: String, color: Color, strength: float) -> void:
	if strength >= director_pulse_timer:
		director_pulse_kind = kind
		director_pulse_color = color
	director_pulse_timer = maxf(director_pulse_timer, strength)
	_refresh_touch_action_buttons()
	queue_redraw()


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
