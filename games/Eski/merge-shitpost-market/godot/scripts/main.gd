extends Control

const StageLibrary = preload("res://addons/umuty_core/scripts/stage_library.gd")
const PremiumCanvas = preload("res://addons/umuty_core/scripts/premium_canvas.gd")

const BOARD_WIDTH := 5
const BOARD_SIZE := 25
const DISTRICT_MISSION_COUNT := 20
const PRODUCTION_ATLAS_COLUMNS := 15
const PRODUCTION_ATLAS_CELL_SIZE := 72
const DISTRICT_REWARD_TRACK := {
	1: {"skin": "checkout_pop", "badge": "receipt_glow"},
	2: {"skin": "sticker_confetti", "badge": "reaction_stamp"},
	3: {"skin": "chaos_cart", "badge": "panic_seal"},
	4: {"skin": "loop_glass", "badge": "rewind_stamp"},
	5: {"skin": "lag_mint", "badge": "buffer_badge"},
	6: {"skin": "trend_jelly", "badge": "spark_badge"},
	7: {"skin": "pixel_plaid", "badge": "harbor_mark"},
	8: {"skin": "night_bazaar", "badge": "final_receipt"},
}
const DISTRICT_THEME_PALETTES := {
	"sticker_strip": {"bg": Color("f5f1ea"), "panel": Color("fff8f0"), "accent": Color("ff8f57"), "trim": Color("57e3ff"), "ink": Color("10141f")},
	"reaction_row": {"bg": Color("f3eefc"), "panel": Color("fbf7ff"), "accent": Color("ff5fd2"), "trim": Color("57e3ff"), "ink": Color("171022")},
	"chaos_corner": {"bg": Color("fff4ee"), "panel": Color("fffaf6"), "accent": Color("ff6b57"), "trim": Color("ffc857"), "ink": Color("1b1412")},
	"loop_plaza": {"bg": Color("eef7ff"), "panel": Color("f8fcff"), "accent": Color("57e3ff"), "trim": Color("b8ff65"), "ink": Color("122032")},
	"lag_market": {"bg": Color("ecf3f0"), "panel": Color("f8fffb"), "accent": Color("7ad69f"), "trim": Color("57e3ff"), "ink": Color("15211e")},
	"trend_alley": {"bg": Color("fff7f0"), "panel": Color("fffdf8"), "accent": Color("ffc857"), "trim": Color("ff5fd2"), "ink": Color("24170a")},
	"pixel_harbor": {"bg": Color("eef4ff"), "panel": Color("f7fbff"), "accent": Color("57e3ff"), "trim": Color("ffc857"), "ink": Color("122033")},
	"late_night_bazaar": {"bg": Color("15111f"), "panel": Color("20172c"), "accent": Color("ffc857"), "trim": Color("ff5fd2"), "ink": Color("f5f7fc")},
}
const TIER_BADGES := ["POP", "ZIP", "GAG", "WAVE", "LOOP", "GLOW", "RUSH", "MEGA"]
const ITEM_FAMILY_IDS := ["receipt", "snack", "coupon", "cart", "coin", "gem", "spark", "crate"]
const ITEM_FAMILY_ATLAS_COLUMNS := 15
const CUSTOMER_ARCHETYPES := ["coupon_clip", "snack_scout", "cart_critic", "gem_hunter", "spark_planner", "crate_runner"]
const CUSTOMER_MOOD_IDS := ["patient", "curious", "rushed", "premium", "combo", "restock"]
const MIN_MERGE_CUSTOMER_PROFILES := 5
const MERGE_CELEBRATION_FAMILIES := ["receipt_rain", "snack_pop", "coupon_chain", "cart_surge", "gem_spark", "crate_firework"]
const MIN_MERGE_CELEBRATION_FAMILIES := 5
const MIN_MERGE_CELEBRATION_PARTICLES := 6
const MARKET_SHELF_AMBIENCE_FAMILIES := ["receipt_wall", "snack_stack", "coupon_carousel", "cart_lane", "gem_case", "crate_loading"]
const MIN_MARKET_SHELF_AMBIENCE_FAMILIES := 5
const MIN_MARKET_SHELF_AMBIENCE_PROPS := 8
const ORDER_FULFILLMENT_FAMILIES := ["checkout_scan", "rush_bag_lane", "delivery_scooter", "vip_counter", "recipe_spotlight", "district_reward_counter"]
const MIN_ORDER_FULFILLMENT_FAMILIES := 6
const MIN_ORDER_FULFILLMENT_PROPS := 6
const ITEM_CHAIN_SHOWCASE_FAMILIES := ["receipt_starter_chain", "snack_upgrade_path", "coupon_combo_ladder", "cart_delivery_route", "premium_gem_track", "crate_unlock_stack"]
const MIN_ITEM_CHAIN_SHOWCASE_FAMILIES := 6
const MIN_ITEM_CHAIN_SHOWCASE_NODES := 7
const ITEM_EVOLUTION_SHOWROOM_FAMILIES := ["receipt_upgrade_wall", "snack_taste_tower", "coupon_prism_path", "cart_showroom_lane", "gem_vault_display", "crate_reveal_stage"]
const MIN_ITEM_EVOLUTION_SHOWROOM_FAMILIES := 6
const MIN_ITEM_EVOLUTION_SHOWROOM_NODES := 10
const CUSTOMER_REACTION_VIGNETTE_FAMILIES := ["patient_picker", "rush_stack", "combo_cheer", "premium_inspector", "restock_wave", "district_fanfare"]
const MIN_CUSTOMER_REACTION_VIGNETTE_FAMILIES := 6
const MIN_CUSTOMER_REACTION_VIGNETTE_NODES := 8
const DISTRICT_DELIVERY_PARADE_FAMILIES := ["checkout_runner", "scooter_drop", "coupon_baton", "gem_guard", "restock_loader", "district_float"]
const MIN_DISTRICT_DELIVERY_PARADE_FAMILIES := 6
const MIN_DISTRICT_DELIVERY_PARADE_NODES := 9
const DISTRICT_EVENT_MEGABOOTH_FAMILIES := ["coupon_popup_stage", "rush_flash_queue", "premium_case_auction", "restock_crate_fair", "combo_tasting_table", "district_billboard_festival"]
const MIN_DISTRICT_EVENT_MEGABOOTH_FAMILIES := 6
const MIN_DISTRICT_EVENT_MEGABOOTH_NODES := 10

var library := StageLibrary.new()
var current_stage_id := 1
var preview_stage_id := 1
var active_stage: Dictionary = {}
var preview_stage: Dictionary = {}
var board: Array[int] = []
var selected_index := -1
var moves_left := 0
var goal_tier := 3
var run_cash := 0
var orders_completed := 0
var merge_count := 0
var combo_streak := 0
var highest_combo := 0
var max_tier_reached := 1
var notice_key := "merge.menu_info"
var notice_params: Dictionary = {}

var title_label: Label
var status_label: Label
var goal_label: Label
var stage_selector: OptionButton
var grid: GridContainer
var cell_buttons: Array[Button] = []
var start_button: Button
var reset_button: Button
var shop_button: Button
var language_button: Button
var haptics_button: Button
var motion_button: Button
var ui_sfx_player: AudioStreamPlayer
var action_sfx_player: AudioStreamPlayer
var result_sfx_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var audio_streams: Dictionary = {}
var flash_color := Color("ffffff")
var flash_alpha := 0.0
var ambient_phase := 0.0
var merge_feedback_timer := 0.0
var last_merge_index := -1
var last_merge_tier := 0
var combo_feedback_timer := 0.0
var last_combo_bonus := 0
var order_feedback_timer := 0.0
var order_feedback_center := Vector2.ZERO
var last_order_feedback_tier := 0
var run_album_stamps: Dictionary = {}
var album_stamp_timer := 0.0
var album_stamp_center := Vector2.ZERO
var last_album_stamp_tier := 0
var last_album_stamp_family := "receipt"
var market_pulse_timer := 0.0
var market_pulse_kind := ""
var market_pulse_color := Color("ffc857")
var conveyor_audio_timer := 0.0
var haptics_enabled := true
var motion_fx_enabled := true
var haptic_cooldown := 0.0
var kenney_ui_button_texture: Texture2D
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
		"merge_meme_market",
		{
			"highest_stage": 1,
			"cash": 0,
			"tickets": 0,
			"last_stage": 1,
			"best_tiers": {},
			"best_run_cash": {},
			"best_combos": {},
			"collection_album": {},
			"order_milestones": [],
			"order_notes": [],
			"cleared_missions": {},
			"unlocked_board_skins": ["starter_checkout"],
			"unlocked_badges": ["starter_receipt"],
			"claimed_district_rewards": [],
			"shop_level": 0,
			"haptics_enabled": true,
			"motion_fx_enabled": true,
		}
	)
	haptics_enabled = _saved_bool("haptics_enabled", true)
	motion_fx_enabled = _saved_bool("motion_fx_enabled", true)
	library.load_from_files("res://data/game_config.json", "res://data/stages.json")
	_claim_completed_district_rewards()
	_build_ui()
	kenney_ui_button_texture = PremiumCanvas.load_runtime_texture("res://addons/umuty_core/assets/kenney/ui/button_rectangle_depth_gradient.png")
	production_atlas = PremiumCanvas.load_runtime_texture("res://assets/generated/merge_market_production_atlas_v1.png")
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
	if active_stage.is_empty() or board.size() != BOARD_SIZE:
		_smoke_mark_failure("stage 1 did not build a 5x5 board")
		_finish_smoke_test()
		return
	var pair := _smoke_find_adjacent_merge_pair()
	if pair.is_empty():
		board[0] = 1
		board[1] = 1
		pair = [0, 1]
	_on_cell_pressed(int(pair[0]))
	_on_cell_pressed(int(pair[1]))
	if merge_count <= 0 or max_tier_reached < 2:
		_smoke_mark_failure("direct adjacent merge did not update merge state")
		_finish_smoke_test()
		return
	if run_album_stamps.is_empty() or last_album_stamp_tier < 2 or last_album_stamp_family.is_empty():
		_smoke_mark_failure("direct adjacent merge did not create an album discovery stamp")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"adjacent_merge",
		{
			"merge_count": merge_count,
			"max_tier": max_tier_reached,
			"moves_left": moves_left,
			"locale_changed": locale_before != locale_after,
			"haptics_saved_off": haptics_saved_off,
			"motion_saved_off": motion_saved_off,
		}
	)
	_smoke_record_success(
		"item_album_discovery",
		{
			"album_stamps": run_album_stamps.size(),
			"last_album_tier": last_album_stamp_tier,
			"last_album_family": last_album_stamp_family,
			"stamp_keys": run_album_stamps.keys(),
		}
	)

	var customer_sample := _smoke_run_customer_profile_sample()
	if not bool(customer_sample.get("passed", false)):
		_smoke_mark_failure(str(customer_sample.get("reason", "customer profile sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("customer_order_profile_sample", customer_sample)

	var celebration_sample := _smoke_run_merge_celebration_profile_sample()
	if not bool(celebration_sample.get("passed", false)):
		_smoke_mark_failure(str(celebration_sample.get("reason", "merge celebration profile sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("merge_celebration_profile_sample", celebration_sample)

	var shelf_ambience_sample := _smoke_run_market_shelf_ambience_sample()
	if not bool(shelf_ambience_sample.get("passed", false)):
		_smoke_mark_failure(str(shelf_ambience_sample.get("reason", "market shelf ambience sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("market_shelf_ambience_sample", shelf_ambience_sample)

	var order_fulfillment_sample := _smoke_run_order_fulfillment_counter_sample()
	if not bool(order_fulfillment_sample.get("passed", false)):
		_smoke_mark_failure(str(order_fulfillment_sample.get("reason", "order fulfillment counter sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("order_fulfillment_counter_sample", order_fulfillment_sample)

	var item_chain_sample := _smoke_run_item_chain_showcase_sample()
	if not bool(item_chain_sample.get("passed", false)):
		_smoke_mark_failure(str(item_chain_sample.get("reason", "item chain showcase sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("item_chain_showcase_sample", item_chain_sample)

	var item_showroom_sample := _smoke_run_item_evolution_showroom_sample()
	if not bool(item_showroom_sample.get("passed", false)):
		_smoke_mark_failure(str(item_showroom_sample.get("reason", "item evolution showroom sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("item_evolution_showroom_sample", item_showroom_sample)

	var customer_reaction_sample := _smoke_run_customer_reaction_vignette_sample()
	if not bool(customer_reaction_sample.get("passed", false)):
		_smoke_mark_failure(str(customer_reaction_sample.get("reason", "customer reaction vignette sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("customer_reaction_vignette_sample", customer_reaction_sample)

	var delivery_parade_sample := _smoke_run_district_delivery_parade_sample()
	if not bool(delivery_parade_sample.get("passed", false)):
		_smoke_mark_failure(str(delivery_parade_sample.get("reason", "district delivery parade sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("district_delivery_parade_sample", delivery_parade_sample)

	var event_megabooth_sample := _smoke_run_district_event_megabooth_sample()
	if not bool(event_megabooth_sample.get("passed", false)):
		_smoke_mark_failure(str(event_megabooth_sample.get("reason", "district event megabooth sample failed")))
		_finish_smoke_test()
		return
	_smoke_record_success("district_event_megabooth_sample", event_megabooth_sample)

	max_tier_reached = max(max_tier_reached, goal_tier)
	moves_left = max(moves_left, int(active_stage.get("reserve_moves_required", 0)))
	run_cash = max(run_cash, int(active_stage.get("cash_target", 0)))
	orders_completed = max(orders_completed, int(active_stage.get("rush_orders", 0)))
	for index in range(board.size()):
		if board[index] < 0:
			board[index] = max(1, goal_tier - 1)
	_win_stage()
	var cleared := bool(_saved_dict("cleared_missions").get("1", false))
	if not board.is_empty() or not cleared or _get_best_tier(1) < goal_tier:
		_smoke_mark_failure("forced win did not save cleared mission and best tier")
		_finish_smoke_test()
		return
	var saved_album := _saved_dict("collection_album")
	var saved_stamp_total := 0
	for page_id in saved_album.keys():
		var page: Dictionary = saved_album.get(page_id, {})
		var stamps_payload: Variant = page.get("stamps", [])
		if stamps_payload is Array:
			var stamps_array: Array = stamps_payload
			saved_stamp_total += stamps_array.size()
	if saved_stamp_total <= 0:
		_smoke_mark_failure("forced win did not persist album discovery stamps")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"stage_win_save",
		{
			"cleared": cleared,
			"best_tier": _get_best_tier(1),
			"cash": int(SaveBus.get_value("cash", 0)),
			"tickets": int(SaveBus.get_value("tickets", 0)),
			"album_pages": saved_album.size(),
			"album_stamps": saved_stamp_total,
		}
	)

	var goal_checks := {}
	for goal_type in ["target_item", "move_limit", "locked_slots", "rush_order", "economy_push"]:
		var goal_stage_id := _smoke_find_stage_with_goal_type(goal_type)
		if goal_stage_id <= 0:
			_smoke_mark_failure("missing goal type stage for %s" % goal_type)
			_finish_smoke_test()
			return
		_start_stage(goal_stage_id)
		if _goal_type() != goal_type:
			_smoke_mark_failure("goal type %s did not load on stage %s" % [goal_type, goal_stage_id])
			_finish_smoke_test()
			return
		if goal_type == "locked_slots" and _remaining_locked_slots() <= 0:
			_smoke_mark_failure("locked slot goal stage did not create locked slots")
			_finish_smoke_test()
			return
		if goal_type == "rush_order" and int(active_stage.get("rush_orders", 0)) <= 0:
			_smoke_mark_failure("rush order goal stage did not define rush orders")
			_finish_smoke_test()
			return
		if goal_type == "economy_push" and int(active_stage.get("cash_target", 0)) <= 0:
			_smoke_mark_failure("economy goal stage did not define cash target")
			_finish_smoke_test()
			return
		goal_checks[goal_type] = goal_stage_id
	_smoke_record_success("goal_type_samples", {"goals": goal_checks})

	var locked_stage_id := int(goal_checks.get("locked_slots", -1))
	_start_stage(locked_stage_id)
	var locked_before := _remaining_locked_slots()
	merge_count = max(1, int(active_stage.get("unlock_merge_goal", 1)))
	_process_locked_unlocks()
	var locked_after := _remaining_locked_slots()
	if locked_before <= 0 or locked_after >= locked_before:
		_smoke_mark_failure("locked slot mechanic did not unlock a slot")
		_finish_smoke_test()
		return

	var rush_stage_id := int(goal_checks.get("rush_order", -1))
	_start_stage(rush_stage_id)
	max_tier_reached = goal_tier
	orders_completed = int(active_stage.get("rush_orders", 0))
	if not _mission_complete():
		_smoke_mark_failure("rush order completion contract did not complete mission")
		_finish_smoke_test()
		return

	var economy_stage_id := int(goal_checks.get("economy_push", -1))
	_start_stage(economy_stage_id)
	max_tier_reached = goal_tier
	run_cash = int(active_stage.get("cash_target", 0))
	if not _mission_complete():
		_smoke_mark_failure("economy push completion contract did not complete mission")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"goal_mechanic_samples",
		{
			"locked_stage": locked_stage_id,
			"locked_before": locked_before,
			"locked_after": locked_after,
			"rush_stage": rush_stage_id,
			"economy_stage": economy_stage_id,
		}
	)

	_start_stage(economy_stage_id)
	var combo_first := _smoke_perform_pair_merge(1)
	var combo_second := _smoke_perform_pair_merge(1)
	var combo_third := _smoke_perform_pair_merge(1)
	if (
		not bool(combo_first.get("passed", false))
		or not bool(combo_second.get("passed", false))
		or not bool(combo_third.get("passed", false))
		or int(combo_third.get("combo_streak", 0)) < 3
		or int(combo_third.get("combo_bonus", 0)) <= 0
	):
		_smoke_mark_failure("receipt combo bonus did not trigger on the third merge")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"receipt_combo_bonus",
		{
			"stage": economy_stage_id,
			"first_cash_delta": int(combo_first.get("cash_delta", 0)),
			"third_cash_delta": int(combo_third.get("cash_delta", 0)),
			"combo_streak": int(combo_third.get("combo_streak", 0)),
			"combo_bonus": int(combo_third.get("combo_bonus", 0)),
		}
	)

	_start_stage(locked_stage_id)
	var natural_locked_before := _remaining_locked_slots()
	var unlock_goal: int = max(1, int(active_stage.get("unlock_merge_goal", 1)))
	var natural_locked_merge: Dictionary = {}
	for _merge_step in range(unlock_goal):
		natural_locked_merge = _smoke_perform_pair_merge(1)
		if not bool(natural_locked_merge.get("passed", false)):
			_smoke_mark_failure(str(natural_locked_merge.get("reason", "natural locked-slot merge failed")))
			_finish_smoke_test()
			return
	var natural_locked_after := _remaining_locked_slots()
	if natural_locked_before <= 0 or natural_locked_after >= natural_locked_before:
		_smoke_mark_failure("natural locked-slot merges did not unlock a slot")
		_finish_smoke_test()
		return

	_start_stage(rush_stage_id)
	var rush_before := orders_completed
	var rush_merge := _smoke_perform_pair_merge(max(1, goal_tier - 2))
	if not bool(rush_merge.get("passed", false)) or orders_completed <= rush_before:
		_smoke_mark_failure("natural rush-order merge did not increment order progress")
		_finish_smoke_test()
		return

	_start_stage(economy_stage_id)
	var cash_before := run_cash
	var economy_merge := _smoke_perform_pair_merge(2)
	if not bool(economy_merge.get("passed", false)) or run_cash <= cash_before:
		_smoke_mark_failure("natural economy merge did not increase run cash")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"natural_board_action_samples",
		{
			"locked_stage": locked_stage_id,
			"locked_before": natural_locked_before,
			"locked_after": natural_locked_after,
			"locked_merges": unlock_goal,
			"rush_stage": rush_stage_id,
			"rush_before": rush_before,
			"rush_after": orders_completed,
			"economy_stage": economy_stage_id,
			"cash_before": cash_before,
			"cash_after": run_cash,
		}
	)

	var locked_solver := _smoke_solve_goal_with_pair_plan(locked_stage_id, "locked_slots")
	if not bool(locked_solver.get("passed", false)):
		_smoke_mark_failure(str(locked_solver.get("reason", "locked-slot solver failed")))
		_finish_smoke_test()
		return
	var rush_solver := _smoke_solve_goal_with_pair_plan(rush_stage_id, "rush_order")
	if not bool(rush_solver.get("passed", false)):
		_smoke_mark_failure(str(rush_solver.get("reason", "rush-order solver failed")))
		_finish_smoke_test()
		return
	var economy_solver := _smoke_solve_goal_with_pair_plan(economy_stage_id, "economy_push")
	if not bool(economy_solver.get("passed", false)):
		_smoke_mark_failure(str(economy_solver.get("reason", "economy-push solver failed")))
		_finish_smoke_test()
		return
	_smoke_record_success(
		"natural_mission_solver_samples",
		{
			"locked": locked_solver,
			"rush": rush_solver,
			"economy": economy_solver,
		}
	)

	_start_stage(2)
	if board.is_empty():
		_smoke_mark_failure("stage 2 did not start for fail flow")
		_finish_smoke_test()
		return
	moves_left = 0
	max_tier_reached = 1
	_fail_stage()
	if not board.is_empty() or notice_key != "merge.info.failed":
		_smoke_mark_failure("fail flow did not return to menu with failed notice")
		_finish_smoke_test()
		return
	_smoke_record_success(
		"stage_fail_result",
		{
			"notice_key": notice_key,
			"selected_stage": stage_selector.get_selected_id() if stage_selector.get_item_count() > 0 else -1,
		}
	)

	_finish_smoke_test()


func _smoke_find_stage_with_goal_type(goal_type: String) -> int:
	for stage in library.stage_list():
		var stage_dict: Dictionary = stage
		if str(stage_dict.get("goal_type", "target_item")) == goal_type:
			return int(stage_dict.get("stage_id", 0))
	return -1


func _smoke_find_adjacent_merge_pair() -> Array:
	for index in range(board.size()):
		if board[index] < 0:
			continue
		var right := index + 1
		if index % BOARD_WIDTH < BOARD_WIDTH - 1 and right < board.size() and board[right] == board[index]:
			return [index, right]
		var down := index + BOARD_WIDTH
		if down < board.size() and board[down] == board[index]:
			return [index, down]
	return []


func _smoke_perform_pair_merge(tier: int, allow_completion: bool = false) -> Dictionary:
	if board.size() != BOARD_SIZE:
		return {"passed": false, "reason": "board is not active for natural merge"}
	if board[0] < 0 or board[1] < 0:
		return {"passed": false, "reason": "natural merge sample pair is locked"}
	var merge_before := merge_count
	var moves_before := moves_left
	var cash_before := run_cash
	var orders_before := orders_completed
	var combo_before := combo_streak
	board[0] = tier
	board[1] = tier
	selected_index = -1
	_on_cell_pressed(0)
	_on_cell_pressed(1)
	if board.is_empty():
		if not allow_completion:
			return {"passed": false, "reason": "natural merge unexpectedly ended the stage"}
		return {
			"passed": true,
			"completed": true,
			"tier": tier,
			"merged_tier": tier + 1,
			"moves_before": moves_before,
			"moves_after": 0,
			"cash_delta": 0,
			"orders_delta": 0,
			"combo_streak": combo_streak,
			"combo_bonus": 0,
		}
	if merge_count != merge_before + 1:
		return {"passed": false, "reason": "natural merge did not increment merge count"}
	var combo_delta := combo_streak - combo_before
	var base_cash := _merge_cash_value(tier + 1)
	var cash_delta := run_cash - cash_before
	return {
		"passed": true,
		"completed": false,
		"tier": tier,
		"merged_tier": tier + 1,
		"moves_before": moves_before,
		"moves_after": moves_left,
		"cash_delta": cash_delta,
		"orders_delta": orders_completed - orders_before,
		"combo_streak": combo_streak,
		"combo_delta": combo_delta,
		"combo_bonus": max(0, cash_delta - base_cash),
	}


func _smoke_solve_goal_with_pair_plan(stage_id: int, expected_goal_type: String) -> Dictionary:
	_start_stage(stage_id)
	if board.is_empty():
		return {"passed": false, "reason": "solver stage did not start", "stage": stage_id, "goal": expected_goal_type}
	if _goal_type() != expected_goal_type:
		return {"passed": false, "reason": "solver stage loaded wrong goal type", "stage": stage_id, "goal": _goal_type()}
	var solver_tier: int = max(1, goal_tier - 1)
	var merges := 0
	var cash_peak := run_cash
	var orders_peak := orders_completed
	var locked_start := _remaining_locked_slots()
	var max_tier_peak := max_tier_reached
	var completed := false
	while merges < 40:
		var merge_result := _smoke_perform_pair_merge(solver_tier, true)
		if not bool(merge_result.get("passed", false)):
			return merge_result
		merges += 1
		cash_peak = max(cash_peak, run_cash)
		orders_peak = max(orders_peak, orders_completed)
		max_tier_peak = max(max_tier_peak, max_tier_reached)
		if bool(merge_result.get("completed", false)) or board.is_empty():
			completed = true
			break
		if _mission_complete():
			_win_stage()
			completed = true
			break
	var cleared := bool(_saved_dict("cleared_missions").get(str(stage_id), false))
	if not completed or not cleared:
		return {
			"passed": false,
			"reason": "solver did not complete mission",
			"stage": stage_id,
			"goal": expected_goal_type,
			"merges": merges,
			"cleared": cleared,
			"locked_start": locked_start,
			"locked_remaining": _remaining_locked_slots() if not board.is_empty() else 0,
			"cash_peak": cash_peak,
			"orders_peak": orders_peak,
			"max_tier_peak": max_tier_peak,
		}
	return {
		"passed": true,
		"stage": stage_id,
		"goal": expected_goal_type,
		"merges": merges,
		"cleared": cleared,
		"locked_start": locked_start,
		"cash_peak": cash_peak,
		"orders_peak": orders_peak,
		"max_tier_peak": max_tier_peak,
	}


func _smoke_run_customer_profile_sample() -> Dictionary:
	if active_stage.is_empty():
		return {"passed": false, "reason": "customer sample has no active stage"}
	var archetypes := {}
	var moods := {}
	var avatar_cells: Array[int] = []
	var fulfilled_slots := 0
	var progress_peak := 0.0
	var tier_peak := 0
	for slot in range(MIN_MERGE_CUSTOMER_PROFILES):
		var profile := _customer_order_profile(active_stage, slot)
		var archetype := str(profile.get("archetype", ""))
		var mood := str(profile.get("mood", ""))
		if archetype.is_empty() or mood.is_empty():
			return {"passed": false, "reason": "customer profile missing archetype or mood", "slot": slot, "profile": profile}
		archetypes[archetype] = true
		moods[mood] = true
		avatar_cells.append(int(profile.get("avatar_cell", -1)))
		if bool(profile.get("fulfilled", false)):
			fulfilled_slots += 1
		progress_peak = maxf(progress_peak, float(profile.get("progress", 0.0)))
		tier_peak = maxi(tier_peak, int(profile.get("tier", 0)))
	var archetype_list := archetypes.keys()
	archetype_list.sort()
	var mood_list := moods.keys()
	mood_list.sort()
	if archetypes.size() < 4 or moods.size() < 2 or avatar_cells.size() < MIN_MERGE_CUSTOMER_PROFILES:
		return {
			"passed": false,
			"reason": "customer profile variety too low",
			"archetypes": archetype_list,
			"moods": mood_list,
			"avatar_cells": avatar_cells,
		}
	if tier_peak <= 0 or progress_peak <= 0.0:
		return {
			"passed": false,
			"reason": "customer profile target/progress data did not populate",
			"tier_peak": tier_peak,
			"progress_peak": progress_peak,
		}
	return {
		"passed": true,
		"profile_count": MIN_MERGE_CUSTOMER_PROFILES,
		"archetypes": archetype_list,
		"moods": mood_list,
		"avatar_cells": avatar_cells,
		"fulfilled_slots": fulfilled_slots,
		"progress_peak": progress_peak,
		"tier_peak": tier_peak,
	}


func _smoke_run_merge_celebration_profile_sample() -> Dictionary:
	var families := {}
	var goal_types := {}
	var districts := {}
	var sample_count := 0
	var total_particles := 0
	var total_ribbons := 0
	var max_spotlights := 0
	var combo_profiles := 0
	var premium_profiles := 0
	for stage_variant in library.stage_list():
		if not (stage_variant is Dictionary):
			continue
		var stage: Dictionary = stage_variant
		var stage_id := int(stage.get("stage_id", 0))
		if stage_id <= 0:
			continue
		var base_tier: int = int(stage.get("goal_item_tier", 3))
		for combo_value in [1, 3, 6]:
			var tier: int = clampi(base_tier + int(combo_value) % 3, 1, 10)
			var board_index: int = _wrap_index(stage_id + int(combo_value) * 4, BOARD_SIZE)
			var profile := _merge_celebration_profile(stage, tier, int(combo_value), board_index)
			var family := str(profile.get("family", ""))
			if family.is_empty():
				return {"passed": false, "reason": "celebration profile missing family", "stage": stage_id, "profile": profile}
			families[family] = true
			goal_types[str(profile.get("goal_type", ""))] = true
			districts[str(profile.get("district_id", 1))] = true
			total_particles += int(profile.get("particle_count", 0))
			total_ribbons += int(profile.get("ribbon_count", 0))
			max_spotlights = maxi(max_spotlights, int(profile.get("spotlight_count", 0)))
			if bool(profile.get("combo_focus", false)):
				combo_profiles += 1
			if bool(profile.get("premium_focus", false)):
				premium_profiles += 1
			sample_count += 1
			if sample_count >= 144:
				break
		if sample_count >= 144:
			break
	var family_list := families.keys()
	family_list.sort()
	var goal_list := goal_types.keys()
	goal_list.sort()
	if families.size() < MIN_MERGE_CELEBRATION_FAMILIES:
		return {
			"passed": false,
			"reason": "merge celebration family variety too low",
			"families": family_list,
			"family_count": families.size(),
			"sample_count": sample_count,
		}
	if sample_count <= 0 or total_particles < sample_count * MIN_MERGE_CELEBRATION_PARTICLES:
		return {
			"passed": false,
			"reason": "merge celebration particle density too low",
			"total_particles": total_particles,
			"sample_count": sample_count,
		}
	if total_ribbons <= sample_count or max_spotlights < 3 or combo_profiles <= 0 or premium_profiles <= 0:
		return {
			"passed": false,
			"reason": "merge celebration premium/combo signals did not populate",
			"total_ribbons": total_ribbons,
			"max_spotlights": max_spotlights,
			"combo_profiles": combo_profiles,
			"premium_profiles": premium_profiles,
		}
	return {
		"passed": true,
		"sample_count": sample_count,
		"families": family_list,
		"family_count": families.size(),
		"goal_types": goal_list,
		"district_count": districts.size(),
		"total_particles": total_particles,
		"total_ribbons": total_ribbons,
		"max_spotlights": max_spotlights,
		"combo_profiles": combo_profiles,
		"premium_profiles": premium_profiles,
	}


func _smoke_run_market_shelf_ambience_sample() -> Dictionary:
	var families := {}
	var goal_types := {}
	var districts := {}
	var shelf_styles := {}
	var sample_count := 0
	var total_props := 0
	var total_signs := 0
	var max_shelf_rows := 0
	var premium_cases := 0
	for stage_variant in library.stage_list():
		if not (stage_variant is Dictionary):
			continue
		var stage: Dictionary = stage_variant
		var stage_id := int(stage.get("stage_id", 0))
		if stage_id <= 0:
			continue
		var profile := _market_shelf_ambience_profile(stage)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "shelf ambience profile missing family", "stage": stage_id, "profile": profile}
		families[family] = true
		goal_types[str(profile.get("goal_type", ""))] = true
		districts[str(profile.get("district_id", 1))] = true
		shelf_styles[str(profile.get("shelf_style", ""))] = true
		total_props += int(profile.get("prop_count", 0))
		total_signs += int(profile.get("sign_count", 0))
		max_shelf_rows = maxi(max_shelf_rows, int(profile.get("shelf_rows", 0)))
		premium_cases += int(profile.get("premium_cases", 0))
		sample_count += 1
		if sample_count >= 144:
			break
	var family_list := families.keys()
	family_list.sort()
	var goal_list := goal_types.keys()
	goal_list.sort()
	var shelf_style_list := shelf_styles.keys()
	shelf_style_list.sort()
	if families.size() < MIN_MARKET_SHELF_AMBIENCE_FAMILIES:
		return {
			"passed": false,
			"reason": "market shelf ambience family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if sample_count <= 0 or total_props < sample_count * MIN_MARKET_SHELF_AMBIENCE_PROPS:
		return {
			"passed": false,
			"reason": "market shelf ambience prop density too low",
			"total_props": total_props,
			"sample_count": sample_count,
		}
	if total_signs <= sample_count or max_shelf_rows < 4 or premium_cases <= 0 or goal_types.size() < 5 or shelf_styles.size() < 5:
		return {
			"passed": false,
			"reason": "market shelf ambience goal/style/sign coverage missing",
			"total_signs": total_signs,
			"max_shelf_rows": max_shelf_rows,
			"premium_cases": premium_cases,
			"goal_types": goal_list,
			"shelf_styles": shelf_style_list,
		}
	return {
		"passed": true,
		"sample_count": sample_count,
		"families": family_list,
		"family_count": families.size(),
		"goal_types": goal_list,
		"district_count": districts.size(),
		"shelf_styles": shelf_style_list,
		"shelf_style_count": shelf_styles.size(),
		"total_props": total_props,
		"total_signs": total_signs,
		"max_shelf_rows": max_shelf_rows,
		"premium_cases": premium_cases,
	}


func _smoke_run_order_fulfillment_counter_sample() -> Dictionary:
	var families := {}
	var goal_types := {}
	var districts := {}
	var sample_count := 0
	var total_props := 0
	var total_tickets := 0
	var max_badges := 0
	var rush_profiles := 0
	var reward_profiles := 0
	var recipe_profiles := 0
	for stage_variant in library.stage_list():
		if not (stage_variant is Dictionary):
			continue
		var stage: Dictionary = stage_variant
		var stage_id := int(stage.get("stage_id", 0))
		if stage_id <= 0:
			continue
		var profile := _order_fulfillment_counter_profile(stage)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "order fulfillment profile missing family", "stage": stage_id, "profile": profile}
		families[family] = true
		goal_types[str(profile.get("goal_type", ""))] = true
		districts[str(profile.get("district_id", 1))] = true
		total_props += int(profile.get("prop_count", 0))
		total_tickets += int(profile.get("ticket_count", 0))
		max_badges = maxi(max_badges, int(profile.get("badge_count", 0)))
		if bool(profile.get("rush_focus", false)):
			rush_profiles += 1
		if bool(profile.get("reward_focus", false)):
			reward_profiles += 1
		if bool(profile.get("recipe_focus", false)):
			recipe_profiles += 1
		sample_count += 1
		if sample_count >= 144:
			break
	var family_list := families.keys()
	family_list.sort()
	var goal_list := goal_types.keys()
	goal_list.sort()
	if families.size() < MIN_ORDER_FULFILLMENT_FAMILIES:
		return {
			"passed": false,
			"reason": "order fulfillment family variety too low",
			"families": family_list,
			"sample_count": sample_count,
		}
	if sample_count <= 0 or total_props < sample_count * MIN_ORDER_FULFILLMENT_PROPS:
		return {
			"passed": false,
			"reason": "order fulfillment prop density too low",
			"total_props": total_props,
			"sample_count": sample_count,
		}
	if total_tickets <= sample_count or max_badges < 5 or rush_profiles <= 0 or reward_profiles <= 0 or recipe_profiles <= 0 or goal_types.size() < 5:
		return {
			"passed": false,
			"reason": "order fulfillment goal/ticket/rush/reward/recipe coverage missing",
			"total_tickets": total_tickets,
			"max_badges": max_badges,
			"rush_profiles": rush_profiles,
			"reward_profiles": reward_profiles,
			"recipe_profiles": recipe_profiles,
			"goal_types": goal_list,
		}
	return {
		"passed": true,
		"sample_count": sample_count,
		"families": family_list,
		"family_count": families.size(),
		"goal_types": goal_list,
		"district_count": districts.size(),
		"total_props": total_props,
		"total_tickets": total_tickets,
		"max_badges": max_badges,
		"rush_profiles": rush_profiles,
		"reward_profiles": reward_profiles,
		"recipe_profiles": recipe_profiles,
	}


func _smoke_run_item_chain_showcase_sample() -> Dictionary:
	var families := {}
	var goal_types := {}
	var districts := {}
	var sample_count := 0
	var total_nodes := 0
	var total_links := 0
	var max_badges := 0
	var premium_profiles := 0
	var unlock_profiles := 0
	var rush_profiles := 0
	for stage_id in range(1, 145):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _item_chain_showcase_profile(stage)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "item chain showcase profile missing family", "stage": stage_id, "profile": profile}
		families[family] = true
		goal_types[str(profile.get("goal_type", ""))] = true
		districts[str(profile.get("district_id", 1))] = true
		sample_count += 1
		total_nodes += int(profile.get("node_count", 0))
		total_links += int(profile.get("link_count", 0))
		max_badges = maxi(max_badges, int(profile.get("badge_count", 0)))
		if bool(profile.get("premium_focus", false)):
			premium_profiles += 1
		if bool(profile.get("unlock_focus", false)):
			unlock_profiles += 1
		if bool(profile.get("rush_focus", false)):
			rush_profiles += 1
	var family_list := families.keys()
	family_list.sort()
	var goal_list := goal_types.keys()
	goal_list.sort()
	if families.size() < MIN_ITEM_CHAIN_SHOWCASE_FAMILIES:
		return {
			"passed": false,
			"reason": "item chain showcase family variety too low",
			"families": family_list,
			"family_count": families.size(),
		}
	if total_nodes < sample_count * MIN_ITEM_CHAIN_SHOWCASE_NODES or total_links <= sample_count:
		return {
			"passed": false,
			"reason": "item chain showcase node/link density too low",
			"sample_count": sample_count,
			"total_nodes": total_nodes,
			"total_links": total_links,
		}
	if max_badges < 5 or premium_profiles <= 0 or unlock_profiles <= 0 or rush_profiles <= 0 or goal_types.size() < 5:
		return {
			"passed": false,
			"reason": "item chain showcase goal/premium/unlock/rush coverage missing",
			"max_badges": max_badges,
			"premium_profiles": premium_profiles,
			"unlock_profiles": unlock_profiles,
			"rush_profiles": rush_profiles,
			"goal_count": goal_types.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"goal_types": goal_list,
		"goal_count": goal_types.size(),
		"district_count": districts.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_links": total_links,
		"max_badges": max_badges,
		"premium_profiles": premium_profiles,
		"unlock_profiles": unlock_profiles,
		"rush_profiles": rush_profiles,
	}


func _smoke_run_item_evolution_showroom_sample() -> Dictionary:
	var families := {}
	var goal_types := {}
	var districts := {}
	var sample_count := 0
	var total_nodes := 0
	var total_badges := 0
	var max_spotlights := 0
	var premium_profiles := 0
	var rush_profiles := 0
	var reward_profiles := 0
	var vault_profiles := 0
	var crate_profiles := 0
	var coupon_profiles := 0
	for stage_id in range(1, 145):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _item_evolution_showroom_profile(stage)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "item evolution showroom profile missing family", "stage": stage_id, "profile": profile}
		families[family] = true
		goal_types[str(profile.get("goal_type", ""))] = true
		districts[str(profile.get("district_id", 1))] = true
		sample_count += 1
		total_nodes += int(profile.get("showroom_nodes", 0))
		total_badges += int(profile.get("badge_count", 0))
		max_spotlights = maxi(max_spotlights, int(profile.get("spotlight_count", 0)))
		if bool(profile.get("premium_focus", false)):
			premium_profiles += 1
		if bool(profile.get("rush_focus", false)):
			rush_profiles += 1
		if bool(profile.get("reward_focus", false)):
			reward_profiles += 1
		if bool(profile.get("vault_focus", false)):
			vault_profiles += 1
		if bool(profile.get("crate_focus", false)):
			crate_profiles += 1
		if bool(profile.get("coupon_focus", false)):
			coupon_profiles += 1
	var family_list := families.keys()
	family_list.sort()
	var goal_list := goal_types.keys()
	goal_list.sort()
	if families.size() < MIN_ITEM_EVOLUTION_SHOWROOM_FAMILIES:
		return {
			"passed": false,
			"reason": "item evolution showroom family variety too low",
			"families": family_list,
			"family_count": families.size(),
		}
	if total_nodes < sample_count * MIN_ITEM_EVOLUTION_SHOWROOM_NODES or total_badges <= sample_count:
		return {
			"passed": false,
			"reason": "item evolution showroom node/badge density too low",
			"sample_count": sample_count,
			"total_nodes": total_nodes,
			"total_badges": total_badges,
		}
	if max_spotlights < 5 or premium_profiles <= 0 or rush_profiles <= 0 or reward_profiles <= 0 or vault_profiles <= 0 or crate_profiles <= 0 or coupon_profiles <= 0 or goal_types.size() < 5 or districts.size() < 8:
		return {
			"passed": false,
			"reason": "item evolution showroom goal/focus coverage missing",
			"max_spotlights": max_spotlights,
			"premium_profiles": premium_profiles,
			"rush_profiles": rush_profiles,
			"reward_profiles": reward_profiles,
			"vault_profiles": vault_profiles,
			"crate_profiles": crate_profiles,
			"coupon_profiles": coupon_profiles,
			"goal_count": goal_types.size(),
			"district_count": districts.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"goal_types": goal_list,
		"goal_count": goal_types.size(),
		"district_count": districts.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_badges": total_badges,
		"max_spotlights": max_spotlights,
		"premium_profiles": premium_profiles,
		"rush_profiles": rush_profiles,
		"reward_profiles": reward_profiles,
		"vault_profiles": vault_profiles,
		"crate_profiles": crate_profiles,
		"coupon_profiles": coupon_profiles,
	}


func _smoke_run_customer_reaction_vignette_sample() -> Dictionary:
	var families := {}
	var goal_types := {}
	var districts := {}
	var sample_count := 0
	var total_nodes := 0
	var total_bubbles := 0
	var max_spotlights := 0
	var rush_profiles := 0
	var premium_profiles := 0
	var combo_profiles := 0
	var restock_profiles := 0
	var district_profiles := 0
	for stage_id in range(1, 145):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _customer_reaction_vignette_profile(stage)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "customer reaction profile missing family", "stage": stage_id, "profile": profile}
		families[family] = true
		goal_types[str(profile.get("goal_type", ""))] = true
		districts[str(profile.get("district_id", 1))] = true
		sample_count += 1
		total_nodes += int(profile.get("reaction_nodes", 0))
		total_bubbles += int(profile.get("bubble_count", 0))
		max_spotlights = maxi(max_spotlights, int(profile.get("spotlight_count", 0)))
		if bool(profile.get("rush_focus", false)):
			rush_profiles += 1
		if bool(profile.get("premium_focus", false)):
			premium_profiles += 1
		if bool(profile.get("combo_focus", false)):
			combo_profiles += 1
		if bool(profile.get("restock_focus", false)):
			restock_profiles += 1
		if bool(profile.get("district_focus", false)):
			district_profiles += 1
	var family_list := families.keys()
	family_list.sort()
	var goal_list := goal_types.keys()
	goal_list.sort()
	if families.size() < MIN_CUSTOMER_REACTION_VIGNETTE_FAMILIES:
		return {
			"passed": false,
			"reason": "customer reaction family variety too low",
			"families": family_list,
			"family_count": families.size(),
		}
	if total_nodes < sample_count * MIN_CUSTOMER_REACTION_VIGNETTE_NODES or total_bubbles <= sample_count:
		return {
			"passed": false,
			"reason": "customer reaction node/bubble density too low",
			"sample_count": sample_count,
			"total_nodes": total_nodes,
			"total_bubbles": total_bubbles,
		}
	if max_spotlights < 4 or rush_profiles <= 0 or premium_profiles <= 0 or combo_profiles <= 0 or restock_profiles <= 0 or district_profiles <= 0 or goal_types.size() < 5:
		return {
			"passed": false,
			"reason": "customer reaction goal/focus coverage missing",
			"max_spotlights": max_spotlights,
			"rush_profiles": rush_profiles,
			"premium_profiles": premium_profiles,
			"combo_profiles": combo_profiles,
			"restock_profiles": restock_profiles,
			"district_profiles": district_profiles,
			"goal_count": goal_types.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"goal_types": goal_list,
		"goal_count": goal_types.size(),
		"district_count": districts.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_bubbles": total_bubbles,
		"max_spotlights": max_spotlights,
		"rush_profiles": rush_profiles,
		"premium_profiles": premium_profiles,
		"combo_profiles": combo_profiles,
		"restock_profiles": restock_profiles,
		"district_profiles": district_profiles,
	}


func _smoke_run_district_delivery_parade_sample() -> Dictionary:
	var families := {}
	var goal_types := {}
	var districts := {}
	var sample_count := 0
	var total_nodes := 0
	var total_packages := 0
	var total_route_nodes := 0
	var max_couriers := 0
	var rush_profiles := 0
	var premium_profiles := 0
	var restock_profiles := 0
	var reward_profiles := 0
	var checkout_profiles := 0
	for stage_id in range(1, 145):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _district_delivery_parade_profile(stage)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "district delivery parade profile missing family", "stage": stage_id, "profile": profile}
		families[family] = true
		goal_types[str(profile.get("goal_type", ""))] = true
		districts[str(profile.get("district_id", 1))] = true
		sample_count += 1
		total_nodes += int(profile.get("parade_nodes", 0))
		total_packages += int(profile.get("package_count", 0))
		total_route_nodes += int(profile.get("route_node_count", 0))
		max_couriers = maxi(max_couriers, int(profile.get("courier_count", 0)))
		if bool(profile.get("rush_focus", false)):
			rush_profiles += 1
		if bool(profile.get("premium_focus", false)):
			premium_profiles += 1
		if bool(profile.get("restock_focus", false)):
			restock_profiles += 1
		if bool(profile.get("reward_focus", false)):
			reward_profiles += 1
		if bool(profile.get("checkout_focus", false)):
			checkout_profiles += 1
	var family_list := families.keys()
	family_list.sort()
	var goal_list := goal_types.keys()
	goal_list.sort()
	if families.size() < MIN_DISTRICT_DELIVERY_PARADE_FAMILIES:
		return {
			"passed": false,
			"reason": "district delivery parade family variety too low",
			"families": family_list,
			"family_count": families.size(),
		}
	if total_nodes < sample_count * MIN_DISTRICT_DELIVERY_PARADE_NODES or total_route_nodes < sample_count * MIN_DISTRICT_DELIVERY_PARADE_NODES:
		return {
			"passed": false,
			"reason": "district delivery parade route density too low",
			"sample_count": sample_count,
			"total_nodes": total_nodes,
			"total_route_nodes": total_route_nodes,
		}
	if total_packages <= sample_count or max_couriers < 6 or rush_profiles <= 0 or premium_profiles <= 0 or restock_profiles <= 0 or reward_profiles <= 0 or checkout_profiles <= 0 or goal_types.size() < 5 or districts.size() < 8:
		return {
			"passed": false,
			"reason": "district delivery parade goal/focus coverage missing",
			"total_packages": total_packages,
			"max_couriers": max_couriers,
			"rush_profiles": rush_profiles,
			"premium_profiles": premium_profiles,
			"restock_profiles": restock_profiles,
			"reward_profiles": reward_profiles,
			"checkout_profiles": checkout_profiles,
			"goal_count": goal_types.size(),
			"district_count": districts.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"goal_types": goal_list,
		"goal_count": goal_types.size(),
		"district_count": districts.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_packages": total_packages,
		"total_route_nodes": total_route_nodes,
		"max_couriers": max_couriers,
		"rush_profiles": rush_profiles,
		"premium_profiles": premium_profiles,
		"restock_profiles": restock_profiles,
		"reward_profiles": reward_profiles,
		"checkout_profiles": checkout_profiles,
	}


func _smoke_run_district_event_megabooth_sample() -> Dictionary:
	var families := {}
	var goal_types := {}
	var districts := {}
	var sample_count := 0
	var total_nodes := 0
	var total_booths := 0
	var total_shoppers := 0
	var max_sign_count := 0
	var max_spotlights := 0
	var rush_profiles := 0
	var premium_profiles := 0
	var restock_profiles := 0
	var combo_profiles := 0
	var coupon_profiles := 0
	var district_profiles := 0
	for stage_id in range(1, 145):
		var stage := library.get_stage(stage_id)
		if stage.is_empty():
			continue
		var profile := _district_event_megabooth_profile(stage)
		var family := str(profile.get("family", ""))
		if family.is_empty():
			return {"passed": false, "reason": "district event megabooth profile missing family", "stage": stage_id, "profile": profile}
		families[family] = true
		goal_types[str(profile.get("goal_type", ""))] = true
		districts[str(profile.get("district_id", 1))] = true
		sample_count += 1
		total_nodes += int(profile.get("event_nodes", 0))
		total_booths += int(profile.get("booth_count", 0))
		total_shoppers += int(profile.get("shopper_count", 0))
		max_sign_count = maxi(max_sign_count, int(profile.get("sign_count", 0)))
		max_spotlights = maxi(max_spotlights, int(profile.get("spotlight_count", 0)))
		if bool(profile.get("rush_focus", false)):
			rush_profiles += 1
		if bool(profile.get("premium_focus", false)):
			premium_profiles += 1
		if bool(profile.get("restock_focus", false)):
			restock_profiles += 1
		if bool(profile.get("combo_focus", false)):
			combo_profiles += 1
		if bool(profile.get("coupon_focus", false)):
			coupon_profiles += 1
		if bool(profile.get("district_focus", false)):
			district_profiles += 1
	var family_list := families.keys()
	family_list.sort()
	var goal_list := goal_types.keys()
	goal_list.sort()
	if families.size() < MIN_DISTRICT_EVENT_MEGABOOTH_FAMILIES:
		return {
			"passed": false,
			"reason": "district event megabooth family variety too low",
			"families": family_list,
			"family_count": families.size(),
		}
	if total_nodes < sample_count * MIN_DISTRICT_EVENT_MEGABOOTH_NODES or total_booths <= sample_count or total_shoppers <= sample_count * 2:
		return {
			"passed": false,
			"reason": "district event megabooth node/booth/shopper density too low",
			"sample_count": sample_count,
			"total_nodes": total_nodes,
			"total_booths": total_booths,
			"total_shoppers": total_shoppers,
		}
	if max_sign_count < 6 or max_spotlights < 5 or rush_profiles <= 0 or premium_profiles <= 0 or restock_profiles <= 0 or combo_profiles <= 0 or coupon_profiles <= 0 or district_profiles <= 0 or goal_types.size() < 5 or districts.size() < 8:
		return {
			"passed": false,
			"reason": "district event megabooth focus/goal/district coverage missing",
			"max_sign_count": max_sign_count,
			"max_spotlights": max_spotlights,
			"rush_profiles": rush_profiles,
			"premium_profiles": premium_profiles,
			"restock_profiles": restock_profiles,
			"combo_profiles": combo_profiles,
			"coupon_profiles": coupon_profiles,
			"district_profiles": district_profiles,
			"goal_count": goal_types.size(),
			"district_count": districts.size(),
		}
	return {
		"passed": true,
		"families": family_list,
		"family_count": families.size(),
		"goal_types": goal_list,
		"goal_count": goal_types.size(),
		"district_count": districts.size(),
		"sample_count": sample_count,
		"total_nodes": total_nodes,
		"total_booths": total_booths,
		"total_shoppers": total_shoppers,
		"max_sign_count": max_sign_count,
		"max_spotlights": max_spotlights,
		"rush_profiles": rush_profiles,
		"premium_profiles": premium_profiles,
		"restock_profiles": restock_profiles,
		"combo_profiles": combo_profiles,
		"coupon_profiles": coupon_profiles,
		"district_profiles": district_profiles,
	}


func _smoke_record_success(step: String, extra: Dictionary = {}) -> void:
	var payload := {
		"step": step,
		"status": "passed",
		"stage_id": current_stage_id,
		"board_active": not board.is_empty(),
	}
	for key in extra.keys():
		payload[key] = extra[key]
	smoke_results.append(payload)


func _smoke_mark_failure(reason: String) -> void:
	smoke_failures.append(reason)
	smoke_results.append(
		{
			"step": "merge_market_smoke",
			"status": "failed",
			"stage_id": current_stage_id,
			"board_active": not board.is_empty(),
			"reason": reason,
		}
	)


func _finish_smoke_test() -> void:
	var report := {
		"label": smoke_test_label,
		"engine": Engine.get_version_info().get("string", ""),
		"game": "merge-shitpost-market",
		"results": smoke_results,
		"failures": smoke_failures,
	}
	_write_smoke_report(report)
	get_tree().quit(0 if smoke_failures.is_empty() else 1)


func _write_smoke_report(report: Dictionary) -> void:
	var target_path := smoke_test_output_path
	if target_path.strip_edges().is_empty():
		target_path = ProjectSettings.globalize_path("user://merge_meme_market_smoke.json")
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
	if active_stage.is_empty() or board.is_empty():
		return false
	merge_count = maxi(2, int(active_stage.get("unlock_merge_goal", 1)))
	run_cash = maxi(int(float(active_stage.get("cash_target", 0)) * 0.5), int(active_stage.get("reward_cash", 0)))
	orders_completed = mini(maxi(1, int(active_stage.get("rush_orders", 1))), int(active_stage.get("rush_orders", 1)))
	combo_streak = 2
	highest_combo = 2
	max_tier_reached = max(max_tier_reached, int(active_stage.get("goal_item_tier", 3)))
	last_merge_index = 12
	last_merge_tier = max_tier_reached
	_register_run_item_discovery(max_tier_reached, last_merge_index)
	merge_feedback_timer = 0.7
	combo_feedback_timer = 0.85
	album_stamp_timer = 0.86
	market_pulse_timer = 0.9
	market_pulse_kind = "album"
	_refresh_board()
	_apply_store_capture_overlay()
	queue_redraw()
	return true


func _apply_store_capture_overlay() -> void:
	var locale := LocaleBus.get_locale()
	var showcase_key := "store_showcase_title_tr" if locale == "tr" else "store_showcase_title_en"
	var subtitle_key := "store_showcase_subtitle_tr" if locale == "tr" else "store_showcase_subtitle_en"
	status_label.text = "%s | %s" % [active_stage.get("display_name", "D1-01"), active_stage.get(showcase_key, "Receipt Combo Board")]
	goal_label.text = "%s\n%s" % [active_stage.get(showcase_key, "Receipt Combo Board"), active_stage.get(subtitle_key, "Merge pairs, stamp receipts, and chase mission goals.")]
	goal_label.size = Vector2(900, 118)
	stage_selector.visible = false
	start_button.visible = false
	reset_button.visible = false
	shop_button.visible = false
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
			"game": "merge-shitpost-market",
			"stage_id": store_capture_stage_id,
			"locale": store_capture_locale,
			"requested_width": store_capture_width,
			"requested_height": store_capture_height,
			"output_path": store_capture_output_path,
		}
	)
	get_tree().quit(1)


func _finish_store_capture() -> void:
	var output_path := _store_capture_path(store_capture_output_path, "user://merge_meme_market_store_capture.png")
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
			"game": "merge-shitpost-market",
			"engine": Engine.get_version_info().get("string", ""),
			"stage_id": current_stage_id,
			"stage_display_name": active_stage.get("display_name", ""),
			"locale": LocaleBus.get_locale(),
			"output_path": output_path,
			"review_packet_path": review_packet_path,
			"image_width": image.get_width(),
			"image_height": image.get_height(),
			"board_active": not board.is_empty(),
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
		"game": "merge-shitpost-market",
		"engine": Engine.get_version_info().get("string", ""),
		"stage_id": current_stage_id,
		"stage_display_name": active_stage.get("display_name", ""),
		"locale": LocaleBus.get_locale(),
		"output_path": output_path,
		"review_packet_path": review_packet_path,
		"requested_width": store_capture_width,
		"requested_height": store_capture_height,
		"board_active": not board.is_empty(),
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
	title_label = Label.new()
	title_label.position = Vector2(52, 34)
	title_label.label_settings = _label_settings(50, Color("f5f7fc"))
	add_child(title_label)

	status_label = Label.new()
	status_label.position = Vector2(52, 100)
	status_label.label_settings = _label_settings(24, Color("57e3ff"))
	add_child(status_label)

	goal_label = Label.new()
	goal_label.position = Vector2(52, 138)
	goal_label.size = Vector2(960, 210)
	goal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal_label.label_settings = _label_settings(22, Color("f5f7fc"))
	add_child(goal_label)

	stage_selector = OptionButton.new()
	stage_selector.position = Vector2(52, 362)
	stage_selector.size = Vector2(410, 56)
	stage_selector.item_selected.connect(_on_stage_selector_changed)
	add_child(stage_selector)

	start_button = Button.new()
	start_button.position = Vector2(482, 362)
	start_button.size = Vector2(240, 56)
	start_button.pressed.connect(_on_start_pressed)
	add_child(start_button)

	reset_button = Button.new()
	reset_button.position = Vector2(742, 362)
	reset_button.size = Vector2(190, 56)
	reset_button.pressed.connect(_restart_current_stage)
	add_child(reset_button)

	shop_button = Button.new()
	shop_button.position = Vector2(942, 362)
	shop_button.size = Vector2(58, 56)
	shop_button.pressed.connect(_on_shop_pressed)
	add_child(shop_button)

	language_button = Button.new()
	language_button.position = Vector2(780, 34)
	language_button.size = Vector2(202, 48)
	language_button.pressed.connect(_on_language_pressed)
	add_child(language_button)

	haptics_button = Button.new()
	haptics_button.position = Vector2(780, 92)
	haptics_button.size = Vector2(98, 42)
	haptics_button.pressed.connect(_on_haptics_pressed)
	add_child(haptics_button)

	motion_button = Button.new()
	motion_button.position = Vector2(884, 92)
	motion_button.size = Vector2(98, 42)
	motion_button.pressed.connect(_on_motion_pressed)
	add_child(motion_button)

	grid = GridContainer.new()
	grid.columns = BOARD_WIDTH
	grid.position = Vector2(80, 470)
	grid.size = Vector2(920, 920)
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	add_child(grid)

	for index in range(BOARD_SIZE):
		var button := Button.new()
		button.custom_minimum_size = Vector2(164, 164)
		button.text = "-"
		button.pressed.connect(_on_cell_pressed.bind(index))
		grid.add_child(button)
		cell_buttons.append(button)

	_style_button(stage_selector, Color("1e2735"), Color("f5f7fc"), Color("57e3ff"))
	_style_button(start_button, Color("57e3ff"), Color("10141f"), Color("b8ff65"))
	_style_button(reset_button, Color("ffc857"), Color("10141f"), Color("ff8f57"))
	_style_button(shop_button, Color("b8ff65"), Color("10141f"), Color("ffc857"))
	_style_button(language_button, Color("1e2735"), Color("f5f7fc"), Color("ff5fd2"))
	_refresh_feedback_buttons()


func _setup_audio() -> void:
	ui_sfx_player = AudioStreamPlayer.new()
	action_sfx_player = AudioStreamPlayer.new()
	result_sfx_player = AudioStreamPlayer.new()
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -16.0

	add_child(ui_sfx_player)
	add_child(action_sfx_player)
	add_child(result_sfx_player)
	add_child(music_player)

	_register_audio("ui_select", "res://audio/cc0/kenney/common/ui_select.ogg")
	_register_audio("ui_confirm", "res://audio/cc0/kenney/common/ui_confirm.ogg")
	_register_audio("ui_back", "res://audio/cc0/kenney/common/ui_back.ogg")
	_register_audio("merge_pop", "res://audio/cc0/kenney/merge-meme-market/merge_pop.ogg")
	_register_audio("merge_win", "res://audio/cc0/kenney/merge-meme-market/merge_win.ogg")
	_register_audio("merge_loop", "res://audio/merge-meme-market/merge_loop.wav")
	for cue_name in ["merge_pop", "merge_combo", "merge_event_booth", "merge_conveyor_tick", "merge_package_unwrap", "merge_receipt_print", "merge_win", "ui_confirm"]:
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


func _show_menu() -> void:
	board.clear()
	selected_index = -1
	active_stage = {}
	moves_left = 0
	goal_tier = 3
	run_cash = 0
	orders_completed = 0
	merge_count = 0
	combo_streak = 0
	highest_combo = 0
	max_tier_reached = 1
	order_feedback_timer = 0.0
	run_album_stamps.clear()
	album_stamp_timer = 0.0
	last_album_stamp_tier = 0
	last_album_stamp_family = "receipt"
	conveyor_audio_timer = 0.0
	_update_preview_stage()
	_refresh_board()
	_sync_music()


func _process(delta: float) -> void:
	ambient_phase += delta
	if haptic_cooldown > 0.0:
		haptic_cooldown = maxf(haptic_cooldown - delta, 0.0)
	if _tick_store_capture_frame():
		return
	if flash_alpha > 0.0:
		flash_alpha = maxf(flash_alpha - delta * 1.9, 0.0)
	if merge_feedback_timer > 0.0:
		merge_feedback_timer = maxf(merge_feedback_timer - delta, 0.0)
	if combo_feedback_timer > 0.0:
		combo_feedback_timer = maxf(combo_feedback_timer - delta, 0.0)
	if order_feedback_timer > 0.0:
		order_feedback_timer = maxf(order_feedback_timer - delta * 1.15, 0.0)
	if album_stamp_timer > 0.0:
		album_stamp_timer = maxf(album_stamp_timer - delta * 1.08, 0.0)
	if market_pulse_timer > 0.0:
		market_pulse_timer = maxf(market_pulse_timer - delta * 0.96, 0.0)
	if conveyor_audio_timer > 0.0:
		conveyor_audio_timer = maxf(conveyor_audio_timer - delta, 0.0)
	_tick_market_physical_audio()
	_apply_tactile_button_motion()
	queue_redraw()


func _tick_market_physical_audio() -> void:
	if board.is_empty() or moves_left <= 0 or conveyor_audio_timer > 0.0:
		return
	_play_sfx("merge_conveyor_tick")
	conveyor_audio_timer = 1.05 + float((merge_count + selected_index + BOARD_SIZE) % 4) * 0.12


func _draw() -> void:
	var stage_ref := active_stage if not board.is_empty() else preview_stage
	var palette := _district_palette(stage_ref)
	var viewport_size := get_viewport_rect().size
	var bg: Color = palette.get("bg", Color("f5f1ea"))
	var panel: Color = palette.get("panel", Color("fff8f0"))
	var accent: Color = palette.get("accent", Color("ff8f57"))
	var trim: Color = palette.get("trim", Color("57e3ff"))
	var ink: Color = palette.get("ink", Color("10141f"))

	PremiumCanvas.draw_vertical_gradient(self, Rect2(Vector2.ZERO, viewport_size), bg.darkened(0.12), bg.lightened(0.05), 34)
	PremiumCanvas.draw_radial_glow(self, Vector2(944.0, 118.0), 260.0, Color(accent.r, accent.g, accent.b, 0.20), 8)
	PremiumCanvas.draw_radial_glow(self, Vector2(180.0, 1360.0), 340.0, Color(trim.r, trim.g, trim.b, 0.13), 8)
	PremiumCanvas.draw_light_beams(self, Vector2(536.0, 0.0), Color(1.0, 1.0, 1.0, 0.045), 280.0, 560.0, 4)
	PremiumCanvas.draw_fine_noise(self, viewport_size, Color(ink.r, ink.g, ink.b, 0.03), 40.0, 1.0)
	PremiumCanvas.draw_depth_particles(self, Rect2(42.0, 82.0, 980.0, 1280.0), Color(accent.r, accent.g, accent.b, 0.055), ambient_phase, 44, 2.2)
	PremiumCanvas.draw_halftone_field(self, Rect2(676.0, 84.0, 296.0, 270.0), Color(trim.r, trim.g, trim.b, 0.085), ambient_phase, 10, 7, 8.0)
	PremiumCanvas.draw_confetti_stream(self, Rect2(48.0, 54.0, 976.0, 1328.0), [accent, trim, Color("ffc857"), Color("b8ff65")], ambient_phase * 0.38, 54)
	PremiumCanvas.draw_parallax_silhouette(self, Rect2(0.0, 1150.0, 1080.0, 340.0), Color(ink.r, ink.g, ink.b, 0.22), ambient_phase * 0.20, 3, 13)
	PremiumCanvas.draw_sticker_bomb(self, Rect2(40.0, 72.0, 1000.0, 1388.0), [accent, trim, Color("ffc857"), Color("b8ff65")], ambient_phase * 0.7, 34, 0.74)
	PremiumCanvas.draw_neon_rain(self, Rect2(36.0, 60.0, 1008.0, 1350.0), Color(trim.r, trim.g, trim.b, 0.050), ambient_phase * 0.64, 24)
	PremiumCanvas.draw_neon_panel(self, Rect2(52, 58, 948, 370), Color(panel.r, panel.g, panel.b, 0.94), accent, Color(accent.r, accent.g, accent.b, 0.5), 6.0)
	PremiumCanvas.draw_marquee_lights(self, Rect2(52, 58, 948, 370), Color(accent.r, accent.g, accent.b, 0.20), ambient_phase, 26, 3.6)
	_draw_shop_upgrade_awning(accent, trim, ink)
	_draw_collection_album_shelf(accent, trim, ink, panel)
	_draw_album_stamp_feedback(accent, trim, ink)
	_draw_order_coach_counter(accent, trim, ink, panel)
	_draw_order_note_cards(accent, trim, ink, panel)
	_draw_story_arc_card(stage_ref, accent, trim, ink, panel)
	_draw_store_showcase_marker(stage_ref, accent, trim, ink, panel)
	_draw_market_setpiece_identity(stage_ref, accent, trim, ink, panel)
	_draw_mastery_contract_card(stage_ref, accent, trim, ink, panel)
	_draw_progression_map_strip(stage_ref, accent, trim, ink, panel)
	_draw_live_recipe_ticket(stage_ref, accent, trim, ink, panel)
	if kenney_ui_button_texture != null:
		draw_texture_rect(kenney_ui_button_texture, Rect2(712.0, 102.0, 226.0, 76.0), false, Color(1.0, 1.0, 1.0, 0.18))
	PremiumCanvas.draw_gloss_sweep(self, Rect2(52, 58, 948, 370), Color(1.0, 1.0, 1.0, 0.075), ambient_phase, 280.0)
	PremiumCanvas.draw_neon_panel(self, Rect2(80, 470, 920, 920), Color(panel.r, panel.g, panel.b, 0.96), trim, Color(trim.r, trim.g, trim.b, 0.46), 8.0)
	PremiumCanvas.draw_marquee_lights(self, Rect2(80, 470, 920, 920), Color(trim.r, trim.g, trim.b, 0.16), ambient_phase * 0.86, 28, 3.2)
	PremiumCanvas.draw_gloss_sweep(self, Rect2(80, 470, 920, 920), Color(1.0, 1.0, 1.0, 0.055), ambient_phase * 0.72, 330.0)
	PremiumCanvas.draw_corner_brackets(self, Rect2(80, 470, 920, 920), Color(accent.r, accent.g, accent.b, 0.24), 70.0, 5.0)
	_draw_market_tactile_board_depth(accent, trim, ink, panel)
	_draw_market_conveyor_layer(stage_ref, accent, trim, ink, panel)
	_draw_district_packaging_layer(stage_ref, accent, trim, ink, panel)
	draw_rect(Rect2(108, 502, 864, 42), Color(1.0, 1.0, 1.0, 0.14))
	draw_rect(Rect2(108, 1326, 864, 18), Color(ink.r, ink.g, ink.b, 0.08))
	_draw_goal_progress_cards(accent, trim, ink, panel)
	_draw_combo_ladder_meter(accent, trim, ink, panel)
	_draw_combo_bonus_burst(accent, trim, ink)
	_draw_order_completion_burst(accent, trim, ink)
	_draw_market_cinematic_pulse(accent, trim, ink)
	_draw_item_chain_showcase_layer(stage_ref, accent, trim, ink, panel)
	_draw_item_evolution_showroom_layer(stage_ref, accent, trim, ink, panel)
	_draw_district_delivery_parade_layer(stage_ref, accent, trim, ink, panel)
	_draw_district_event_megabooth_layer(stage_ref, accent, trim, ink, panel)
	_draw_district_objective_beacon_layer(stage_ref, accent, trim, ink, panel)
	_draw_board_item_icons(accent, trim, ink)
	_draw_item_transfer_choreography(stage_ref, accent, trim, ink, panel)
	_draw_package_unwrap_consequence(accent, trim, ink, panel)
	_draw_shelf_restock_followthrough(stage_ref, accent, trim, ink, panel)
	_draw_receipt_handoff_chain(stage_ref, accent, trim, ink, panel)
	_draw_merge_celebration_layer(stage_ref, accent, trim, ink, panel)
	_draw_chain_consequence_choreography(stage_ref, accent, trim, ink, panel)
	_draw_customer_order_queue(stage_ref, accent, trim, ink, panel)
	_draw_customer_reaction_vignette_layer(stage_ref, accent, trim, ink, panel)
	_draw_order_fulfillment_counter(stage_ref, accent, trim, ink, panel)
	_draw_district_storefront_diorama(stage_ref, accent, trim, ink, panel)
	_draw_vendor_fixture_population(stage_ref, accent, trim, ink, panel)
	_draw_market_staff_population(stage_ref, accent, trim, ink, panel)
	_draw_service_cart_route(stage_ref, accent, trim, ink, panel)

	for shelf in range(4):
		var y := 178.0 + shelf * 44.0
		draw_rect(Rect2(108.0 + shelf * 20.0, y, 820.0 - shelf * 40.0, 14.0), Color(ink.r, ink.g, ink.b, 0.10))
		draw_rect(Rect2(148.0 + shelf * 18.0, y + 18.0, 760.0 - shelf * 36.0, 7.0), Color(trim.r, trim.g, trim.b, 0.18))
		var shelf_colors: Array[Color] = [accent, trim, Color("ffc857"), Color("b8ff65")]
		for item in range(7):
			var item_x := 140.0 + item * 104.0 + float(shelf % 2) * 18.0
			var item_color: Color = shelf_colors[(shelf + item) % shelf_colors.size()]
			draw_rect(Rect2(item_x, y - 34.0, 46.0, 28.0), Color(item_color.r, item_color.g, item_color.b, 0.26))
			draw_rect(Rect2(item_x + 8.0, y - 26.0, 30.0, 6.0), Color(ink.r, ink.g, ink.b, 0.10))
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_merge_shelf_atlas_cell(shelf, item),
				Rect2(item_x - 4.0, y - 52.0, 58.0, 58.0),
				Color(1.0, 1.0, 1.0, 0.30)
			)
			if item % 3 == 0:
				PremiumCanvas.draw_premium_coin(self, Vector2(item_x + 23.0, y - 20.0), 10.0, item_color, Color(1.0, 1.0, 1.0, 0.62), ambient_phase + item)

	for poster in range(3):
		var poster_rect := Rect2(120.0 + poster * 260.0, 110.0 + float(poster % 2) * 12.0, 196.0, 86.0)
		PremiumCanvas.draw_holo_billboard(self, poster_rect, Color(accent.r, accent.g, accent.b, 0.14), trim, accent, ambient_phase + poster, 4)
		draw_rect(poster_rect.grow(-10.0), Color(trim.r, trim.g, trim.b, 0.14))
		draw_line(poster_rect.position + Vector2(18.0, 20.0), poster_rect.position + Vector2(164.0, 20.0), Color(ink.r, ink.g, ink.b, 0.1), 4.0)
		draw_line(poster_rect.position + Vector2(18.0, 42.0), poster_rect.position + Vector2(140.0, 42.0), Color(ink.r, ink.g, ink.b, 0.08), 4.0)

	for receipt in range(5):
		var x := 92.0 + float(receipt) * 190.0
		var wave := sin(ambient_phase * 1.4 + receipt) * 8.0
		var receipt_rect := Rect2(x, 1398.0 + wave, 132.0, 96.0)
		draw_rect(Rect2(receipt_rect.position + Vector2(8.0, 10.0), receipt_rect.size), Color(0.0, 0.0, 0.0, 0.10))
		draw_rect(receipt_rect, Color(1.0, 1.0, 1.0, 0.50))
		draw_rect(receipt_rect, Color(ink.r, ink.g, ink.b, 0.18), false, 2.0)
		for line in range(4):
			draw_rect(Rect2(receipt_rect.position.x + 18.0, receipt_rect.position.y + 18.0 + line * 16.0, 74.0 + float((line + receipt) % 3) * 12.0, 4.0), Color(accent.r, accent.g, accent.b, 0.18))
		PremiumCanvas.draw_star_sparkle(self, receipt_rect.position + Vector2(112.0, 22.0), 10.0, Color(trim.r, trim.g, trim.b, 0.20), ambient_phase + receipt, 4)

	for decal in range(6):
		var center := Vector2(124.0 + decal * 152.0, 420.0 + sin(ambient_phase * 1.5 + decal) * 6.0)
		PremiumCanvas.draw_radial_glow(self, center, 30.0 + float(decal % 3) * 7.0, Color(accent.r, accent.g, accent.b, 0.12), 4)
		draw_circle(center, 8.0, Color(trim.r, trim.g, trim.b, 0.20))
		PremiumCanvas.draw_comic_burst(self, center, 13.0, 24.0, Color(trim.r, trim.g, trim.b, 0.055), 8, ambient_phase + decal)
	PremiumCanvas.draw_letterbox_vignette(self, viewport_size, Color(0.0, 0.0, 0.0, 0.10))

	if flash_alpha > 0.0:
		var overlay := flash_color
		overlay.a = flash_alpha
		draw_rect(Rect2(Vector2.ZERO, viewport_size), overlay)


func _draw_board_item_icons(accent: Color, trim: Color, ink: Color) -> void:
	var origin := Vector2(80.0, 470.0)
	var cell_size := 164.0
	var gap := 12.0
	for index in range(BOARD_SIZE):
		var row := int(index / BOARD_WIDTH)
		var column := index % BOARD_WIDTH
		var center := origin + Vector2(column * (cell_size + gap) + cell_size * 0.5, row * (cell_size + gap) + cell_size * 0.5)
		if board.is_empty():
			var preview_tier := 1 + (index % 5)
			var preview_color := _tier_color(preview_tier)
			var preview_profile: Dictionary = _merge_item_profile(preview_tier, index)
			PremiumCanvas.draw_merge_item_icon(self, center, 42.0, Color(preview_color.r, preview_color.g, preview_color.b, 0.34), Color(trim.r, trim.g, trim.b, 0.45), Color(ink.r, ink.g, ink.b, 0.62), preview_tier, ambient_phase + index)
			_draw_item_family_treatment(center, preview_tier, index, 42.0, preview_color, trim, ink)
			_draw_item_material_identity(center, preview_tier, index, 42.0, preview_color, accent, trim, ink)
			_draw_item_state_badges(center, preview_tier, index, 42.0, preview_color, accent, trim, ink)
			_draw_item_kinetic_cascade_layer(center, preview_tier, index, 42.0, preview_color, accent, trim, ink)
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				int(preview_profile.get("atlas_cell", 0)),
				Rect2(center.x - 44.0, center.y - 44.0, 88.0, 88.0),
				Color(1.0, 1.0, 1.0, 0.44)
			)
			_draw_item_discovery_frame(center, preview_tier, index, 42.0, preview_profile, preview_color, accent, trim, ink)
			continue
		var value: int = board[index]
		if value < 0:
			var lock_pulse := 0.5 + 0.5 * sin(ambient_phase * 2.1 + float(index))
			PremiumCanvas.draw_radial_glow(self, center, 62.0 + lock_pulse * 8.0, Color(accent.r, accent.g, accent.b, 0.08), 4)
			PremiumCanvas.draw_lock_plate(self, center, 46.0, Color(0.38, 0.40, 0.46, 0.52), Color(ink.r, ink.g, ink.b, 0.72))
			continue
		var tier_color := _tier_color(value)
		var profile: Dictionary = _merge_item_profile(value, index)
		var fill := Color(tier_color.r, tier_color.g, tier_color.b, 0.92)
		var active_trim := trim if index != selected_index else accent.lightened(0.22)
		var icon_radius := clampf(40.0 + float(value) * 3.4, 42.0, 64.0)
		var lift := 0.0
		var squash := 1.0
		if index == last_merge_index and merge_feedback_timer > 0.0:
			var feedback_t := merge_feedback_timer / 0.34
			var ring_color := _tier_color(maxi(last_merge_tier, value))
			lift = -18.0 * feedback_t
			squash = 1.0 + 0.12 * feedback_t
			PremiumCanvas.draw_radial_glow(self, center, icon_radius * (1.15 + feedback_t * 0.55), Color(ring_color.r, ring_color.g, ring_color.b, 0.20 * feedback_t), 5)
			PremiumCanvas.draw_comic_burst(self, center, icon_radius * (0.82 + feedback_t * 0.18), icon_radius * (1.42 + feedback_t * 0.44), Color(ring_color.r, ring_color.g, ring_color.b, 0.18 * feedback_t), 14, ambient_phase)
		if index == selected_index:
			lift = minf(lift, -10.0 - 2.0 * sin(ambient_phase * 5.0))
			squash = maxf(squash, 1.05)
			PremiumCanvas.draw_comic_burst(self, center, icon_radius * 0.84, icon_radius * 1.42, Color(accent.r, accent.g, accent.b, 0.16), 12, ambient_phase)
		if value >= goal_tier:
			PremiumCanvas.draw_star_sparkle(self, center + Vector2(icon_radius * 0.62, -icon_radius * 0.62), 13.0, Color(1.0, 1.0, 1.0, 0.32), ambient_phase + value, 4)
		elif value == goal_tier - 1:
			draw_arc(center, icon_radius + 14.0, -PI * 0.45, PI * 1.35, 28, Color(accent.r, accent.g, accent.b, 0.36), 4.0)
		var lifted_center := center + Vector2(0.0, lift)
		PremiumCanvas.draw_shadow(self, center + Vector2(0.0, icon_radius * 0.62), Vector2(icon_radius * 1.55, icon_radius * 0.32), 0.14 + absf(lift) * 0.006)
		PremiumCanvas.draw_merge_item_icon(self, lifted_center, icon_radius * squash, fill, active_trim, ink, value, ambient_phase + float(index) * 0.19)
		_draw_item_family_treatment(lifted_center, value, index, icon_radius * squash, tier_color, trim, ink)
		_draw_item_material_identity(lifted_center, value, index, icon_radius * squash, tier_color, accent, trim, ink)
		_draw_item_state_badges(lifted_center, value, index, icon_radius * squash, tier_color, accent, trim, ink)
		_draw_item_kinetic_cascade_layer(lifted_center, value, index, icon_radius * squash, tier_color, accent, trim, ink)
		_draw_merge_transformation_fragments(lifted_center, value, index, icon_radius * squash, tier_color, accent, trim, ink)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			int(profile.get("atlas_cell", 0)),
			Rect2(lifted_center.x - icon_radius * 0.78 * squash, lifted_center.y - icon_radius * 0.78 * squash, icon_radius * 1.56 * squash, icon_radius * 1.56 * squash),
			Color(1.0, 1.0, 1.0, 0.56)
		)
		_draw_item_discovery_frame(lifted_center, value, index, icon_radius * squash, profile, tier_color, accent, trim, ink)
		_draw_tier_pip(lifted_center, value, icon_radius * squash, accent, trim, ink)


func _draw_item_state_badges(center: Vector2, value: int, index: int, radius: float, tier_color: Color, accent: Color, trim: Color, ink: Color) -> void:
	var pair_ready := _board_has_adjacent_same_tier(index, value)
	var target_ready := value >= goal_tier - 1
	var selected := index == selected_index
	var just_merged := index == last_merge_index and merge_feedback_timer > 0.0
	var board_peak := value >= _current_board_max_tier()
	var phase := ambient_phase * 1.9 + float(index) * 0.23
	var badge_alpha := 0.18 + (0.12 if pair_ready else 0.0) + (0.10 if target_ready else 0.0)
	if pair_ready:
		var link_left := center + Vector2(-radius * 0.56, radius * 0.44)
		var link_right := center + Vector2(-radius * 0.30, radius * 0.44 + sin(phase) * 2.0)
		draw_circle(link_left, radius * 0.085, Color(trim.r, trim.g, trim.b, 0.42))
		draw_circle(link_right, radius * 0.085, Color(trim.r, trim.g, trim.b, 0.42))
		draw_line(link_left, link_right, Color(trim.r, trim.g, trim.b, 0.26), 2.2)
		draw_arc(center, radius * 0.92 + sin(phase) * 3.0, PI * 0.10, PI * 0.86, 18, Color(trim.r, trim.g, trim.b, 0.16 + badge_alpha), 2.3)
	if target_ready:
		var crown := center + Vector2(radius * 0.50, -radius * 0.52)
		var crown_color := Color("ffc857").lerp(tier_color, 0.20)
		draw_line(crown + Vector2(-11.0, 7.0), crown + Vector2(-5.0, -8.0), Color(crown_color.r, crown_color.g, crown_color.b, 0.34 + badge_alpha), 2.6)
		draw_line(crown + Vector2(-5.0, -8.0), crown + Vector2(0.0, 4.0), Color(crown_color.r, crown_color.g, crown_color.b, 0.34 + badge_alpha), 2.6)
		draw_line(crown + Vector2(0.0, 4.0), crown + Vector2(7.0, -8.0), Color(crown_color.r, crown_color.g, crown_color.b, 0.34 + badge_alpha), 2.6)
		draw_line(crown + Vector2(7.0, -8.0), crown + Vector2(13.0, 7.0), Color(crown_color.r, crown_color.g, crown_color.b, 0.34 + badge_alpha), 2.6)
		PremiumCanvas.draw_star_sparkle(self, crown + Vector2(16.0, -10.0), 5.0, Color("ffc857", 0.28), phase, 4)
	if selected:
		for grip in range(4):
			var angle := -PI * 0.80 + float(grip) * PI * 0.32
			var grip_pos := center + Vector2(cos(angle), sin(angle)) * (radius + 13.0)
			draw_rect(Rect2(grip_pos.x - 5.0, grip_pos.y - 3.0, 10.0, 6.0), Color(accent.r, accent.g, accent.b, 0.30 + badge_alpha))
	if just_merged:
		var feedback_t := clampf(merge_feedback_timer / 0.34, 0.0, 1.0)
		for shard in range(5):
			var angle := float(shard) * TAU / 5.0 + phase
			var shard_pos := center + Vector2(cos(angle), sin(angle)) * (radius * (0.70 + feedback_t * 0.55))
			draw_rect(Rect2(shard_pos.x - 4.0, shard_pos.y - 4.0, 8.0, 8.0), Color(tier_color.r, tier_color.g, tier_color.b, 0.18 + feedback_t * 0.18))
	if board_peak:
		draw_arc(center, radius + 9.0, -PI * 0.42, PI * 1.32, 26, Color(accent.r, accent.g, accent.b, 0.12 + badge_alpha), 2.0)
	for pip in range(clampi(value, 1, 5)):
		var pip_pos := center + Vector2(-radius * 0.44 + float(pip) * radius * 0.22, -radius * 0.66)
		draw_circle(pip_pos, 3.4 + (1.2 if pip == value - 1 and target_ready else 0.0), Color(tier_color.r, tier_color.g, tier_color.b, 0.22 + badge_alpha * 0.40))


func _draw_item_kinetic_cascade_layer(center: Vector2, value: int, index: int, radius: float, tier_color: Color, accent: Color, trim: Color, ink: Color) -> void:
	var profile := _board_cascade_profile(index, value)
	var preview_mode := board.is_empty()
	var pair_count: int = int(profile.get("pair_count", 1 if preview_mode and index % 3 == 0 else 0))
	var cascade_depth: int = int(profile.get("cascade_depth", 2 if preview_mode and index % 7 == 0 else 1))
	var outcome_tier: int = int(profile.get("outcome_tier", value + 1))
	var goal_ready := bool(profile.get("goal_ready", outcome_tier >= goal_tier))
	var targets: Array = profile.get("targets", [])
	var selected := index == selected_index
	var kinetic_strength := clampf(float(pair_count) * 0.24 + float(cascade_depth - 1) * 0.30 + (0.20 if selected else 0.0), 0.0, 1.0)
	if kinetic_strength <= 0.0 and not preview_mode:
		return
	var phase := ambient_phase * (2.8 + kinetic_strength * 2.4) + float(index) * 0.31
	var outcome_color := _tier_color(clampi(outcome_tier, 1, 8))
	var orbit_radius := radius + 15.0 + kinetic_strength * 9.0
	for orbit in range(2 + cascade_depth):
		var orbit_angle := phase + float(orbit) * TAU / float(2 + cascade_depth)
		var orbit_pos := center + Vector2(cos(orbit_angle), sin(orbit_angle)) * orbit_radius
		var orbit_color := outcome_color if orbit % 2 == 0 else trim
		draw_circle(orbit_pos, 4.0 + kinetic_strength * 3.0, Color(orbit_color.r, orbit_color.g, orbit_color.b, 0.12 + kinetic_strength * 0.18))
		draw_line(center + Vector2(cos(orbit_angle), sin(orbit_angle)) * radius * 0.72, orbit_pos, Color(orbit_color.r, orbit_color.g, orbit_color.b, 0.07 + kinetic_strength * 0.08), 1.8)
	if pair_count > 0 or preview_mode:
		draw_arc(center, orbit_radius, phase - PI * 0.72, phase + PI * 0.18, 24, Color(outcome_color.r, outcome_color.g, outcome_color.b, 0.10 + kinetic_strength * 0.14), 2.4 + kinetic_strength * 1.8)
		draw_arc(center, orbit_radius + 8.0, -phase * 0.54, -phase * 0.54 + PI * 0.68, 20, Color(accent.r, accent.g, accent.b, 0.07 + kinetic_strength * 0.10), 1.8)
	var target_limit := mini(2, targets.size())
	for target_slot in range(target_limit):
		var target_index: int = int(targets[target_slot])
		if target_index < 0 or target_index >= BOARD_SIZE:
			continue
		var target_center: Vector2 = _board_cell_center(target_index)
		var direction := (target_center - center).normalized()
		var side := Vector2(-direction.y, direction.x)
		var midpoint := center.lerp(target_center, 0.5) + side * (18.0 + float(target_slot) * 10.0)
		draw_line(center + direction * (radius + 8.0), midpoint, Color(outcome_color.r, outcome_color.g, outcome_color.b, 0.10 + kinetic_strength * 0.14), 3.0)
		draw_line(midpoint, target_center - direction * 48.0, Color(outcome_color.r, outcome_color.g, outcome_color.b, 0.12 + kinetic_strength * 0.16), 3.4)
		var arrow_tip := target_center - direction * 54.0
		draw_line(arrow_tip, arrow_tip - direction * 18.0 + side * 10.0, Color(trim.r, trim.g, trim.b, 0.16 + kinetic_strength * 0.12), 2.2)
		draw_line(arrow_tip, arrow_tip - direction * 18.0 - side * 10.0, Color(trim.r, trim.g, trim.b, 0.16 + kinetic_strength * 0.12), 2.2)
		PremiumCanvas.draw_radial_glow(self, target_center, 54.0 + kinetic_strength * 12.0, Color(outcome_color.r, outcome_color.g, outcome_color.b, 0.04 + kinetic_strength * 0.05), 4)
	if cascade_depth >= 2:
		for spark in range(4):
			var spark_angle := phase * 0.72 + float(spark) * TAU / 4.0
			var spark_pos := center + Vector2(cos(spark_angle), sin(spark_angle)) * (radius + 28.0 + float(spark % 2) * 8.0)
			PremiumCanvas.draw_star_sparkle(self, spark_pos, 5.0 + kinetic_strength * 4.0, Color(outcome_color.r, outcome_color.g, outcome_color.b, 0.16 + kinetic_strength * 0.12), phase + spark, 4)
	var pip_origin := center + Vector2(-18.0, radius + 21.0)
	for depth in range(3):
		var depth_active := depth < cascade_depth
		var depth_color := outcome_color if depth_active else ink
		draw_rect(Rect2(pip_origin.x + float(depth) * 14.0, pip_origin.y, 10.0, 5.0), Color(depth_color.r, depth_color.g, depth_color.b, 0.22 if depth_active else 0.06))
	if goal_ready:
		var goal_center := center + Vector2(radius * 0.72, radius * 0.58)
		draw_rect(Rect2(goal_center.x - 13.0, goal_center.y - 9.0, 26.0, 18.0), Color(outcome_color.r, outcome_color.g, outcome_color.b, 0.20 + kinetic_strength * 0.12))
		draw_rect(Rect2(goal_center.x - 13.0, goal_center.y - 9.0, 26.0, 18.0), Color(trim.r, trim.g, trim.b, 0.26), false, 1.8)
		draw_line(goal_center + Vector2(-7.0, 0.0), goal_center + Vector2(-1.0, 6.0), Color(ink.r, ink.g, ink.b, 0.42), 2.2)
		draw_line(goal_center + Vector2(-1.0, 6.0), goal_center + Vector2(8.0, -6.0), Color(ink.r, ink.g, ink.b, 0.42), 2.2)
	if production_atlas != null and (cascade_depth >= 2 or goal_ready):
		var cell := _wrap_index(outcome_tier * 19 + index * 7 + cascade_depth * 11, PRODUCTION_ATLAS_COLUMNS * 12)
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, cell, Rect2(center.x - 19.0, center.y - radius - 42.0, 38.0, 38.0), Color(1.0, 1.0, 1.0, 0.12 + kinetic_strength * 0.16))


func _board_cascade_profile(index: int, value: int) -> Dictionary:
	var pair_neighbors: Array[int] = []
	var cascade_targets: Array[int] = []
	if board.is_empty() or index < 0 or index >= board.size() or value <= 0:
		return {
			"pair_count": 0,
			"cascade_depth": 1,
			"outcome_tier": value + 1,
			"goal_ready": value + 1 >= goal_tier,
			"targets": cascade_targets,
		}
	for neighbor in _board_neighbor_indices(index):
		if int(board[neighbor]) == value:
			pair_neighbors.append(neighbor)
	var outcome_tier := value + 1
	for pair_neighbor in pair_neighbors:
		for anchor in [index, pair_neighbor]:
			for candidate in _board_neighbor_indices(int(anchor)):
				if candidate == index or candidate == pair_neighbor:
					continue
				if int(board[candidate]) == outcome_tier and not cascade_targets.has(candidate):
					cascade_targets.append(candidate)
	return {
		"pair_count": pair_neighbors.size(),
		"cascade_depth": 2 if not cascade_targets.is_empty() else 1,
		"outcome_tier": outcome_tier,
		"goal_ready": outcome_tier >= goal_tier,
		"targets": cascade_targets,
	}


func _board_neighbor_indices(index: int) -> Array[int]:
	var neighbors: Array[int] = []
	if index < 0 or index >= BOARD_SIZE:
		return neighbors
	if index % BOARD_WIDTH > 0:
		neighbors.append(index - 1)
	if index % BOARD_WIDTH < BOARD_WIDTH - 1:
		neighbors.append(index + 1)
	if index - BOARD_WIDTH >= 0:
		neighbors.append(index - BOARD_WIDTH)
	if index + BOARD_WIDTH < BOARD_SIZE:
		neighbors.append(index + BOARD_WIDTH)
	return neighbors


func _board_has_adjacent_same_tier(index: int, value: int) -> bool:
	if board.is_empty() or value <= 0 or index < 0 or index >= board.size():
		return false
	for neighbor in _board_neighbor_indices(index):
		if int(board[neighbor]) == value:
			return true
	return false


func _draw_item_family_treatment(center: Vector2, value: int, index: int, radius: float, tier_color: Color, trim: Color, ink: Color) -> void:
	var profile: Dictionary = _merge_item_profile(value, index)
	var family: int = int(profile.get("family_index", 0))
	var alpha := 0.42 + minf(float(value) * 0.035, 0.22)
	match family:
		0:
			draw_circle(center + Vector2(-radius * 0.20, -radius * 0.18), radius * 0.22, Color(1.0, 1.0, 1.0, alpha * 0.34))
			draw_circle(center + Vector2(radius * 0.18, -radius * 0.16), radius * 0.16, Color(trim.r, trim.g, trim.b, alpha * 0.30))
			draw_line(center + Vector2(-radius * 0.36, radius * 0.18), center + Vector2(radius * 0.38, radius * 0.20), Color(ink.r, ink.g, ink.b, alpha * 0.36), 3.0)
		1:
			var cup := Rect2(center.x - radius * 0.34, center.y - radius * 0.28, radius * 0.68, radius * 0.56)
			draw_rect(cup, Color(1.0, 1.0, 1.0, alpha * 0.22))
			draw_rect(cup, Color(ink.r, ink.g, ink.b, alpha * 0.34), false, 2.4)
			draw_arc(center + Vector2(radius * 0.35, -radius * 0.02), radius * 0.22, -PI * 0.5, PI * 0.5, 14, Color(trim.r, trim.g, trim.b, alpha * 0.32), 2.2)
		2:
			var tag_points := PackedVector2Array([
				center + Vector2(-radius * 0.42, -radius * 0.18),
				center + Vector2(radius * 0.16, -radius * 0.34),
				center + Vector2(radius * 0.42, -radius * 0.02),
				center + Vector2(-radius * 0.04, radius * 0.34),
				center + Vector2(-radius * 0.42, radius * 0.18),
			])
			draw_colored_polygon(tag_points, Color(trim.r, trim.g, trim.b, alpha * 0.20))
			for p in range(tag_points.size()):
				draw_line(tag_points[p], tag_points[(p + 1) % tag_points.size()], Color(ink.r, ink.g, ink.b, alpha * 0.28), 2.0)
			draw_circle(center + Vector2(radius * 0.10, -radius * 0.12), radius * 0.07, Color(1.0, 1.0, 1.0, alpha * 0.44))
		3:
			draw_rect(Rect2(center.x - radius * 0.40, center.y - radius * 0.18, radius * 0.80, radius * 0.34), Color(1.0, 1.0, 1.0, alpha * 0.18))
			draw_line(center + Vector2(-radius * 0.36, -radius * 0.18), center + Vector2(-radius * 0.18, -radius * 0.40), Color(ink.r, ink.g, ink.b, alpha * 0.30), 3.0)
			for wheel in [-0.24, 0.24]:
				draw_circle(center + Vector2(radius * wheel, radius * 0.26), radius * 0.09, Color(tier_color.r, tier_color.g, tier_color.b, alpha * 0.42))
		4:
			PremiumCanvas.draw_premium_coin(self, center + Vector2(-radius * 0.16, -radius * 0.06), radius * 0.17, Color("ffc857", alpha * 0.64), Color(1.0, 1.0, 1.0, alpha * 0.42), ambient_phase + index)
			PremiumCanvas.draw_premium_coin(self, center + Vector2(radius * 0.18, radius * 0.10), radius * 0.14, Color(tier_color.r, tier_color.g, tier_color.b, alpha * 0.48), Color(1.0, 1.0, 1.0, alpha * 0.34), ambient_phase + value)
		5:
			var gem := PackedVector2Array([
				center + Vector2(0.0, -radius * 0.42),
				center + Vector2(radius * 0.36, -radius * 0.06),
				center + Vector2(radius * 0.18, radius * 0.36),
				center + Vector2(-radius * 0.18, radius * 0.36),
				center + Vector2(-radius * 0.36, -radius * 0.06),
			])
			draw_colored_polygon(gem, Color(1.0, 1.0, 1.0, alpha * 0.18))
			for p in range(gem.size()):
				draw_line(gem[p], gem[(p + 1) % gem.size()], Color(trim.r, trim.g, trim.b, alpha * 0.34), 2.2)
			draw_line(center + Vector2(-radius * 0.22, -radius * 0.04), center + Vector2(radius * 0.22, -radius * 0.04), Color(ink.r, ink.g, ink.b, alpha * 0.22), 2.0)
		6:
			for arm in range(6):
				var angle := float(arm) * TAU / 6.0 + ambient_phase * 0.2
				draw_line(
					center + Vector2(cos(angle), sin(angle)) * radius * 0.10,
					center + Vector2(cos(angle), sin(angle)) * radius * 0.48,
					Color(trim.r, trim.g, trim.b, alpha * 0.30),
					2.4
				)
			PremiumCanvas.draw_star_sparkle(self, center, radius * 0.22, Color(1.0, 1.0, 1.0, alpha * 0.34), ambient_phase + index, 4)
		_:
			var crate := Rect2(center.x - radius * 0.36, center.y - radius * 0.30, radius * 0.72, radius * 0.56)
			draw_rect(crate, Color(1.0, 1.0, 1.0, alpha * 0.18))
			draw_rect(crate, Color(ink.r, ink.g, ink.b, alpha * 0.28), false, 2.2)
			draw_line(crate.position + Vector2(crate.size.x * 0.12, crate.size.y * 0.50), crate.position + Vector2(crate.size.x * 0.88, crate.size.y * 0.50), Color(trim.r, trim.g, trim.b, alpha * 0.28), 2.0)
			draw_line(crate.position + Vector2(crate.size.x * 0.50, crate.size.y * 0.12), crate.position + Vector2(crate.size.x * 0.50, crate.size.y * 0.88), Color(trim.r, trim.g, trim.b, alpha * 0.22), 2.0)
			PremiumCanvas.draw_premium_coin(self, center + Vector2(radius * 0.30, -radius * 0.24), radius * 0.09, Color("ffc857", alpha * 0.56), Color(1.0, 1.0, 1.0, alpha * 0.34), ambient_phase + value)


func _draw_item_material_identity(center: Vector2, value: int, index: int, radius: float, tier_color: Color, accent: Color, trim: Color, ink: Color) -> void:
	var profile := _merge_item_profile(value, index)
	var family := int(profile.get("family_index", 0))
	var rarity := clampi(int(profile.get("rarity", 1)), 1, 6)
	var phase := ambient_phase * (1.6 + float(rarity) * 0.12) + float(index) * 0.37
	var material_alpha := 0.16 + float(value) * 0.018 + float(rarity) * 0.014
	var rim_radius := radius * (0.76 + float(rarity) * 0.025)
	match family:
		0:
			for stitch in range(7):
				var stitch_angle := -PI * 0.78 + float(stitch) * PI * 0.26
				var p0 := center + Vector2(cos(stitch_angle), sin(stitch_angle)) * rim_radius
				var p1 := center + Vector2(cos(stitch_angle), sin(stitch_angle)) * (rim_radius + 6.0)
				draw_line(p0, p1, Color(trim.r, trim.g, trim.b, material_alpha), 2.0)
			draw_arc(center, rim_radius, -PI * 0.82, PI * 1.16, 28, Color(ink.r, ink.g, ink.b, material_alpha * 0.72), 2.4)
		1:
			draw_arc(center + Vector2(0.0, 4.0), rim_radius, -PI * 0.92, PI * 0.18, 26, Color(1.0, 1.0, 1.0, material_alpha * 1.4), 4.0)
			draw_arc(center + Vector2(0.0, 5.0), rim_radius * 0.72, PI * 0.12, PI * 0.92, 22, Color(tier_color.r, tier_color.g, tier_color.b, material_alpha), 2.0)
		2:
			for fold in range(4):
				var fold_angle := phase + float(fold) * TAU / 4.0
				var fold_start := center + Vector2(cos(fold_angle), sin(fold_angle)) * radius * 0.28
				var fold_end := center + Vector2(cos(fold_angle), sin(fold_angle)) * rim_radius
				draw_line(fold_start, fold_end, Color(1.0, 1.0, 1.0, material_alpha * 1.2), 2.0)
			draw_arc(center, rim_radius + 3.0, phase, phase + PI * 1.16, 24, Color(trim.r, trim.g, trim.b, material_alpha * 1.1), 3.0)
		3:
			for rivet in range(5):
				var rivet_angle := float(rivet) * TAU / 5.0 + PI * 0.10
				var rivet_pos := center + Vector2(cos(rivet_angle), sin(rivet_angle)) * rim_radius
				draw_circle(rivet_pos, 3.0 + float(rarity) * 0.35, Color(ink.r, ink.g, ink.b, material_alpha * 1.4))
				draw_circle(rivet_pos + Vector2(-1.0, -1.0), 1.4, Color(1.0, 1.0, 1.0, material_alpha * 1.5))
			draw_arc(center, rim_radius + 2.0, -PI * 0.72, PI * 1.24, 30, Color(trim.r, trim.g, trim.b, material_alpha), 3.4)
		4:
			for coin_ring in range(3):
				draw_arc(center, radius * (0.42 + float(coin_ring) * 0.16), phase * (0.28 + float(coin_ring) * 0.12), phase * 0.4 + PI * 1.35, 24, Color("ffc857", material_alpha * (1.3 - float(coin_ring) * 0.18)), 2.0)
		5:
			for facet in range(6):
				var facet_angle := float(facet) * TAU / 6.0
				draw_line(center, center + Vector2(cos(facet_angle), sin(facet_angle)) * rim_radius, Color(1.0, 1.0, 1.0, material_alpha * 0.92), 1.8)
			draw_arc(center, rim_radius + 4.0, -phase * 0.24, -phase * 0.24 + PI * 1.52, 30, Color(accent.r, accent.g, accent.b, material_alpha * 1.2), 3.0)
		6:
			for energy in range(3 + rarity):
				var energy_angle := phase * (0.58 + float(energy) * 0.04) + float(energy) * TAU / float(3 + rarity)
				var energy_pos := center + Vector2(cos(energy_angle), sin(energy_angle)) * (radius * 0.48 + float(energy % 2) * 7.0)
				draw_circle(energy_pos, 2.8 + float(energy % 3), Color(trim.r, trim.g, trim.b, material_alpha * 1.4))
				draw_line(center, energy_pos, Color(tier_color.r, tier_color.g, tier_color.b, material_alpha * 0.58), 1.5)
		_:
			for grain in range(4):
				var grain_y := center.y - radius * 0.38 + float(grain) * radius * 0.24
				draw_line(Vector2(center.x - radius * 0.50, grain_y), Vector2(center.x + radius * 0.48, grain_y + sin(phase + grain) * 4.0), Color(ink.r, ink.g, ink.b, material_alpha * 0.72), 1.8)
	var label_rect := Rect2(center.x - radius * 0.30, center.y + radius * 0.18, radius * 0.60, radius * 0.20)
	draw_rect(label_rect, Color(1.0, 1.0, 1.0, material_alpha * 0.54))
	draw_rect(label_rect, Color(trim.r, trim.g, trim.b, material_alpha * 0.88), false, 1.4)
	for label_tick in range(clampi(value, 1, 5)):
		var tick_x := label_rect.position.x + 5.0 + float(label_tick) * maxf((label_rect.size.x - 10.0) / 5.0, 3.0)
		draw_line(Vector2(tick_x, label_rect.position.y + 4.0), Vector2(tick_x, label_rect.end.y - 4.0), Color(ink.r, ink.g, ink.b, material_alpha), 1.2)


func _draw_merge_transformation_fragments(center: Vector2, value: int, index: int, radius: float, tier_color: Color, accent: Color, trim: Color, ink: Color) -> void:
	if index != last_merge_index or merge_feedback_timer <= 0.0:
		return
	var t := clampf(merge_feedback_timer / 0.34, 0.0, 1.0)
	var profile := _merge_item_profile(value, index)
	var family := int(profile.get("family_index", 0))
	var fragment_count := clampi(5 + int(profile.get("rarity", 1)), 6, 11)
	for fragment in range(fragment_count):
		var angle := float(fragment) * TAU / float(fragment_count) + ambient_phase * (0.46 + float(fragment % 3) * 0.08)
		var distance := radius * (0.72 + (1.0 - t) * 0.92) + float(fragment % 3) * 8.0
		var fragment_pos := center + Vector2(cos(angle), sin(angle)) * distance + Vector2(0.0, -(1.0 - t) * 18.0)
		var fragment_color := tier_color if fragment % 2 == 0 else trim
		match family:
			1, 3, 7:
				var fragment_rect := Rect2(fragment_pos - Vector2(6.0, 4.0), Vector2(12.0 + float(fragment % 2) * 5.0, 8.0))
				draw_rect(fragment_rect, Color(fragment_color.r, fragment_color.g, fragment_color.b, 0.30 * t))
				draw_rect(fragment_rect, Color(ink.r, ink.g, ink.b, 0.22 * t), false, 1.2)
			2:
				var tab := PackedVector2Array([fragment_pos + Vector2(-7.0, -4.0), fragment_pos + Vector2(6.0, -7.0), fragment_pos + Vector2(8.0, 5.0), fragment_pos + Vector2(-5.0, 7.0)])
				draw_colored_polygon(tab, Color(fragment_color.r, fragment_color.g, fragment_color.b, 0.28 * t))
			5:
				var shard := PackedVector2Array([fragment_pos + Vector2(0.0, -9.0), fragment_pos + Vector2(7.0, 6.0), fragment_pos + Vector2(-6.0, 4.0)])
				draw_colored_polygon(shard, Color(1.0, 1.0, 1.0, 0.28 * t))
			_:
				draw_circle(fragment_pos, 4.0 + float(fragment % 3), Color(fragment_color.r, fragment_color.g, fragment_color.b, 0.30 * t))
		if fragment % 3 == 0:
			PremiumCanvas.draw_star_sparkle(self, fragment_pos, 5.0, Color(accent.r, accent.g, accent.b, 0.24 * t), ambient_phase + fragment, 4)
	draw_arc(center, radius * (1.08 + (1.0 - t) * 0.54), -PI * 0.74, PI * 1.22, 32, Color(tier_color.r, tier_color.g, tier_color.b, 0.28 * t), 4.0)


func _draw_item_discovery_frame(center: Vector2, value: int, index: int, radius: float, profile: Dictionary, tier_color: Color, accent: Color, trim: Color, ink: Color) -> void:
	var stamp_key := str(profile.get("stamp_key", ""))
	var atlas_cell: int = int(profile.get("atlas_cell", 0))
	var rarity: int = clampi(int(profile.get("rarity", 1)), 1, 6)
	var family_index: int = int(profile.get("family_index", 0))
	var known := _is_album_stamp_known(stamp_key)
	var live := run_album_stamps.has(stamp_key)
	var pulse := 0.5 + 0.5 * sin(ambient_phase * 2.8 + float(index))
	var known_bonus := 0.0
	if live:
		known_bonus = 0.18
	elif known:
		known_bonus = 0.08
	var ring_alpha := 0.18 + float(rarity) * 0.018 + known_bonus
	var ring_radius := radius + 10.0
	if live:
		ring_radius += pulse * 4.0
	draw_arc(center, ring_radius, -PI * 0.72, PI * 1.22, 36, Color(accent.r, accent.g, accent.b, ring_alpha), 3.0)
	draw_arc(center, ring_radius + 5.0, PI * 0.18, PI * 1.86, 28, Color(trim.r, trim.g, trim.b, ring_alpha * 0.68), 2.0)
	var badge_rect := Rect2(center.x - radius * 0.92, center.y - radius * 0.92, radius * 0.46, radius * 0.46)
	draw_rect(Rect2(badge_rect.position + Vector2(2.0, 3.0), badge_rect.size), Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(badge_rect, Color(tier_color.r, tier_color.g, tier_color.b, 0.26 + float(family_index % 3) * 0.04))
	draw_rect(badge_rect, Color(ink.r, ink.g, ink.b, 0.22), false, 1.4)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		atlas_cell,
		badge_rect.grow(-4.0),
		Color(1.0, 1.0, 1.0, 0.42 if known or live else 0.28)
	)
	for pip in range(rarity):
		var angle := -PI * 0.92 + float(pip) * PI * 0.35
		var pip_center := center + Vector2(cos(angle), sin(angle)) * (radius + 17.0)
		var pip_color := trim if pip % 2 == 0 else accent
		draw_circle(pip_center, 3.6, Color(pip_color.r, pip_color.g, pip_color.b, 0.40 + (0.18 if live else 0.0)))
	if known or live:
		var stamp_rect := Rect2(center.x + radius * 0.48, center.y + radius * 0.42, radius * 0.42, radius * 0.30)
		draw_rect(stamp_rect, Color(1.0, 1.0, 1.0, 0.30 + (0.14 if live else 0.0)))
		draw_rect(stamp_rect, Color(accent.r, accent.g, accent.b, 0.42), false, 1.6)
		draw_line(stamp_rect.position + Vector2(5.0, stamp_rect.size.y * 0.46), stamp_rect.position + Vector2(stamp_rect.size.x - 5.0, stamp_rect.size.y * 0.46), Color(ink.r, ink.g, ink.b, 0.18), 2.0)
		if live:
			PremiumCanvas.draw_star_sparkle(self, stamp_rect.position + Vector2(stamp_rect.size.x - 4.0, 3.0), 7.0, Color("ffc857", 0.38), ambient_phase + value, 4)


func _draw_item_chain_showcase_layer(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var profile := _item_chain_showcase_profile(stage)
	var family := str(profile.get("family", "receipt_starter_chain"))
	var node_count: int = clampi(int(profile.get("node_count", MIN_ITEM_CHAIN_SHOWCASE_NODES)), MIN_ITEM_CHAIN_SHOWCASE_NODES, 20)
	var badge_count: int = clampi(int(profile.get("badge_count", 3)), 1, 8)
	var atlas_seed: int = int(profile.get("atlas_seed", 0))
	var target_tier: int = int(profile.get("target_tier", goal_tier))
	var chain_color := _item_chain_showcase_color(family, accent, trim, _tier_color(target_tier))
	var board_rect := Rect2(80.0, 470.0, 920.0, 920.0)
	var glow_alpha := 0.055 + float(profile.get("intensity", 1.0)) * 0.016
	PremiumCanvas.draw_radial_glow(self, board_rect.get_center(), 360.0, Color(chain_color.r, chain_color.g, chain_color.b, glow_alpha), 7)
	var previous_pos := Vector2.ZERO
	for node_index in range(node_count):
		var node_pos := _item_chain_showcase_node_position(profile, node_index)
		if node_index > 0:
			var link_alpha := 0.10 + float(node_index % 4) * 0.018
			draw_line(previous_pos, node_pos, Color(chain_color.r, chain_color.g, chain_color.b, link_alpha), 4.0)
			draw_line(previous_pos + Vector2(0.0, 5.0), node_pos + Vector2(0.0, 5.0), Color(ink.r, ink.g, ink.b, 0.045), 2.0)
		_draw_item_chain_showcase_node(node_pos, family, node_index, profile, chain_color, accent, trim, ink)
		previous_pos = node_pos
	for badge in range(badge_count):
		var badge_pos := _item_chain_showcase_badge_position(profile, badge)
		var badge_size := 30.0 + float(badge % 3) * 3.0
		draw_rect(Rect2(badge_pos - Vector2(badge_size * 0.5, badge_size * 0.5) + Vector2(3.0, 4.0), Vector2(badge_size, badge_size)), Color(0.0, 0.0, 0.0, 0.08))
		draw_rect(Rect2(badge_pos - Vector2(badge_size * 0.5, badge_size * 0.5), Vector2(badge_size, badge_size)), Color(chain_color.r, chain_color.g, chain_color.b, 0.20))
		draw_rect(Rect2(badge_pos - Vector2(badge_size * 0.5, badge_size * 0.5), Vector2(badge_size, badge_size)), Color(trim.r, trim.g, trim.b, 0.26), false, 1.4)
		if production_atlas != null:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(atlas_seed + badge * 11, 180),
				Rect2(badge_pos.x - badge_size * 0.42, badge_pos.y - badge_size * 0.42, badge_size * 0.84, badge_size * 0.84),
				Color(1.0, 1.0, 1.0, 0.32)
			)


func _draw_item_chain_showcase_node(position: Vector2, family: String, node_index: int, profile: Dictionary, chain_color: Color, accent: Color, trim: Color, ink: Color) -> void:
	var pulse := 0.5 + 0.5 * sin(ambient_phase * 2.4 + float(node_index) * 0.58)
	var size := 13.0 + float(node_index % 4) * 2.2 + pulse * 2.0
	var target_tier: int = int(profile.get("target_tier", goal_tier))
	match family:
		"snack_upgrade_path":
			draw_circle(position, size + 6.0, Color(chain_color.r, chain_color.g, chain_color.b, 0.08))
			draw_circle(position, size, Color(chain_color.r, chain_color.g, chain_color.b, 0.25))
			draw_circle(position + Vector2(-size * 0.24, -size * 0.20), size * 0.24, Color(1.0, 1.0, 1.0, 0.18))
		"coupon_combo_ladder":
			var tag := Rect2(position.x - size * 0.85, position.y - size * 0.45, size * 1.7, size * 0.9)
			draw_rect(tag, Color(chain_color.r, chain_color.g, chain_color.b, 0.22))
			draw_rect(tag, Color(ink.r, ink.g, ink.b, 0.14), false, 1.5)
			draw_circle(tag.position + Vector2(size * 0.30, size * 0.44), size * 0.12, Color(1.0, 1.0, 1.0, 0.30))
		"cart_delivery_route":
			var cart := Rect2(position.x - size * 0.9, position.y - size * 0.42, size * 1.8, size * 0.82)
			draw_rect(cart, Color(chain_color.r, chain_color.g, chain_color.b, 0.18), false, 2.0)
			draw_line(cart.position + Vector2(0.0, cart.size.y * 0.20), cart.position + Vector2(-size * 0.40, -size * 0.22), Color(ink.r, ink.g, ink.b, 0.16), 2.0)
			draw_circle(cart.position + Vector2(size * 0.38, cart.size.y + 1.0), size * 0.17, Color(trim.r, trim.g, trim.b, 0.28))
			draw_circle(cart.position + Vector2(size * 1.24, cart.size.y + 1.0), size * 0.17, Color(trim.r, trim.g, trim.b, 0.28))
		"premium_gem_track":
			var gem := PackedVector2Array([
				position + Vector2(0.0, -size),
				position + Vector2(size * 0.78, -size * 0.10),
				position + Vector2(size * 0.42, size * 0.82),
				position + Vector2(-size * 0.42, size * 0.82),
				position + Vector2(-size * 0.78, -size * 0.10),
			])
			draw_colored_polygon(gem, Color(chain_color.r, chain_color.g, chain_color.b, 0.18 + pulse * 0.08))
			for point in range(gem.size()):
				draw_line(gem[point], gem[(point + 1) % gem.size()], Color(trim.r, trim.g, trim.b, 0.24), 1.6)
		"crate_unlock_stack":
			var crate := Rect2(position.x - size * 0.62, position.y - size * 0.55, size * 1.24, size * 1.1)
			draw_rect(crate, Color(chain_color.r, chain_color.g, chain_color.b, 0.19))
			draw_rect(crate, Color(ink.r, ink.g, ink.b, 0.16), false, 1.6)
			draw_line(crate.position + Vector2(0.0, crate.size.y * 0.50), crate.position + Vector2(crate.size.x, crate.size.y * 0.50), Color(trim.r, trim.g, trim.b, 0.22), 1.6)
			draw_line(crate.position + Vector2(crate.size.x * 0.50, 0.0), crate.position + Vector2(crate.size.x * 0.50, crate.size.y), Color(trim.r, trim.g, trim.b, 0.18), 1.6)
		_:
			var receipt := Rect2(position.x - size * 0.62, position.y - size * 0.78, size * 1.24, size * 1.56)
			draw_rect(receipt, Color(1.0, 1.0, 1.0, 0.18 + pulse * 0.04))
			draw_rect(receipt, Color(chain_color.r, chain_color.g, chain_color.b, 0.26), false, 1.5)
			for line in range(3):
				draw_line(receipt.position + Vector2(size * 0.22, size * 0.34 + float(line) * size * 0.28), receipt.position + Vector2(size * (0.74 + float(line % 2) * 0.14), size * 0.34 + float(line) * size * 0.28), Color(ink.r, ink.g, ink.b, 0.14), 1.4)
	if node_index % 3 == 0:
		PremiumCanvas.draw_star_sparkle(self, position + Vector2(size * 0.72, -size * 0.70), 6.0 + float(target_tier % 3), Color(1.0, 1.0, 1.0, 0.18), ambient_phase + node_index, 4)


func _item_chain_showcase_profile(stage: Dictionary) -> Dictionary:
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var goal_type := str(stage.get("goal_type", "target_item"))
	var target_tier: int = clampi(int(stage.get("goal_item_tier", goal_tier)), 2, 8)
	var stage_position := _wrap_index(stage_id - 1, DISTRICT_MISSION_COUNT) + 1
	var restoration := float(_district_clear_count(district_id)) / float(DISTRICT_MISSION_COUNT)
	if board.is_empty():
		restoration = maxf(restoration, float(stage_position - 1) / float(DISTRICT_MISSION_COUNT))
	var family := _item_chain_showcase_family(stage)
	var node_count := clampi(MIN_ITEM_CHAIN_SHOWCASE_NODES + target_tier + district_id % 4 + stage_position % 5 + int(restoration * 3.0), MIN_ITEM_CHAIN_SHOWCASE_NODES, 20)
	var badge_count := clampi(2 + target_tier / 2 + district_id % 3 + (1 if goal_type in ["rush_order", "locked_slots", "economy_push"] else 0), 2, 8)
	var lane_count := clampi(2 + district_id % 4 + (1 if goal_type == "move_limit" else 0), 2, 7)
	var atlas_seed := _wrap_index(stage_id * 17 + district_id * 23 + target_tier * 29 + abs(goal_type.hash()), 180)
	return {
		"family": family,
		"stage_id": stage_id,
		"district_id": district_id,
		"goal_type": goal_type,
		"target_tier": target_tier,
		"stage_position": stage_position,
		"restoration": restoration,
		"node_count": node_count,
		"link_count": maxi(0, node_count - 1),
		"badge_count": badge_count,
		"lane_count": lane_count,
		"atlas_seed": atlas_seed,
		"intensity": 1.0 + float(target_tier) * 0.12 + restoration * 0.25 + float(stage_position % 6) * 0.025,
		"premium_focus": goal_type == "economy_push" or target_tier >= 6,
		"unlock_focus": goal_type == "locked_slots",
		"rush_focus": goal_type == "rush_order",
	}


func _item_chain_showcase_family(stage: Dictionary) -> String:
	var goal_type := str(stage.get("goal_type", "target_item"))
	var district_id := int(stage.get("district_id", 1))
	var stage_position := _wrap_index(int(stage.get("stage_id", current_stage_id)) - 1, DISTRICT_MISSION_COUNT) + 1
	match goal_type:
		"locked_slots":
			return "crate_unlock_stack"
		"rush_order":
			return "cart_delivery_route"
		"economy_push":
			return "premium_gem_track"
		"move_limit":
			return "coupon_combo_ladder" if stage_position % 2 == 0 else "snack_upgrade_path"
		_:
			if district_id % 3 == 0:
				return "snack_upgrade_path"
			return "receipt_starter_chain"


func _item_chain_showcase_color(family: String, accent: Color, trim: Color, tier_color: Color) -> Color:
	match family:
		"snack_upgrade_path":
			return Color("ff8f57").lerp(tier_color, 0.24)
		"coupon_combo_ladder":
			return trim.lerp(Color("ffc857"), 0.18)
		"cart_delivery_route":
			return Color("57e3ff").lerp(accent, 0.20)
		"premium_gem_track":
			return Color("ff5fd2").lerp(tier_color, 0.18)
		"crate_unlock_stack":
			return Color("b8ff65").lerp(trim, 0.18)
		_:
			return Color("f5f7fc").lerp(accent, 0.22)


func _item_chain_showcase_node_position(profile: Dictionary, node_index: int) -> Vector2:
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_ITEM_CHAIN_SHOWCASE_NODES)))
	var lane_count: int = maxi(2, int(profile.get("lane_count", 3)))
	var seed: int = int(profile.get("atlas_seed", 0))
	var family := str(profile.get("family", "receipt_starter_chain"))
	var ratio := float(node_index) / maxf(float(node_count - 1), 1.0)
	var lane := _wrap_index(seed + node_index * 3, lane_count)
	match family:
		"coupon_combo_ladder":
			return Vector2(136.0 + ratio * 808.0, 1330.0 - float(lane) * 118.0 + sin(ambient_phase + node_index) * 5.0)
		"cart_delivery_route":
			return Vector2(152.0 + ratio * 770.0, 628.0 + float(lane % 5) * 142.0 + sin(ambient_phase * 1.5 + node_index) * 6.0)
		"premium_gem_track":
			var angle := -PI * 0.88 + ratio * PI * 1.76
			return Vector2(540.0 + cos(angle) * (378.0 - float(lane) * 14.0), 930.0 + sin(angle) * (334.0 - float(lane) * 10.0))
		"crate_unlock_stack":
			return Vector2(146.0 + float(lane % 2) * 794.0 + sin(float(node_index)) * 10.0, 560.0 + ratio * 710.0)
		"snack_upgrade_path":
			return Vector2(176.0 + ratio * 728.0, 600.0 + sin(ratio * TAU * 2.0 + float(seed % 5)) * 250.0 + float(lane % 3) * 18.0)
		_:
			return Vector2(150.0 + ratio * 790.0, 540.0 + float(lane % 5) * 170.0 + sin(ambient_phase + float(node_index)) * 5.0)


func _item_chain_showcase_badge_position(profile: Dictionary, badge_index: int) -> Vector2:
	var seed: int = int(profile.get("atlas_seed", 0))
	var family := str(profile.get("family", "receipt_starter_chain"))
	match family:
		"crate_unlock_stack":
			return Vector2(128.0 + float(badge_index % 2) * 824.0, 596.0 + float(badge_index) * 92.0)
		"premium_gem_track":
			return Vector2(234.0 + float(badge_index) * 92.0, 1288.0 - float(badge_index % 3) * 34.0)
		"cart_delivery_route":
			return Vector2(882.0 - float(badge_index % 4) * 66.0, 576.0 + float(badge_index) * 76.0)
		_:
			return Vector2(138.0 + float((seed + badge_index * 83) % 760), 550.0 + float((seed / 3 + badge_index * 131) % 720))


func _draw_item_evolution_showroom_layer(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var profile := _item_evolution_showroom_profile(stage)
	var family := str(profile.get("family", "receipt_upgrade_wall"))
	var node_count: int = clampi(int(profile.get("node_count", MIN_ITEM_EVOLUTION_SHOWROOM_NODES)), MIN_ITEM_EVOLUTION_SHOWROOM_NODES, 32)
	var badge_count: int = clampi(int(profile.get("badge_count", 3)), 3, 12)
	var spotlight_count: int = clampi(int(profile.get("spotlight_count", 3)), 2, 9)
	var item_stack_count: int = clampi(int(profile.get("item_stack_count", 3)), 3, 10)
	var atlas_seed: int = int(profile.get("atlas_seed", 0))
	var target_tier: int = int(profile.get("target_tier", goal_tier))
	var progress: float = clampf(float(profile.get("progress", 0.0)), 0.0, 1.0)
	var primary := _item_evolution_showroom_color(family, accent, trim, _tier_color(target_tier))
	var board_rect := Rect2(80.0, 470.0, 920.0, 920.0)
	var frame_rect := board_rect.grow(34.0)
	var glow_alpha := 0.045 + float(profile.get("intensity", 1.0)) * 0.010 + progress * 0.035
	PremiumCanvas.draw_radial_glow(self, board_rect.get_center(), 430.0, Color(primary.r, primary.g, primary.b, glow_alpha), 8)
	draw_rect(frame_rect, Color(primary.r, primary.g, primary.b, 0.035 + progress * 0.035), false, 2.6)
	draw_rect(board_rect.grow(13.0), Color(ink.r, ink.g, ink.b, 0.030), false, 1.2)
	for lane in range(4):
		var lane_color := primary if lane % 2 == 0 else trim
		var lane_rect := board_rect.grow(18.0 + float(lane) * 12.0)
		draw_rect(lane_rect, Color(lane_color.r, lane_color.g, lane_color.b, 0.018 + float(lane) * 0.006 + progress * 0.010), false, 1.0 + float(lane) * 0.2)
	for spotlight in range(spotlight_count):
		var ratio := float(spotlight) / maxf(float(spotlight_count - 1), 1.0)
		var sweep := fposmod(ratio + ambient_phase * 0.035 + float(atlas_seed % 11) * 0.003, 1.0)
		var top := Vector2(112.0 + sweep * 856.0, 456.0 + sin(ambient_phase + float(spotlight)) * 5.0)
		var bottom := Vector2(160.0 + fposmod(sweep + 0.18, 1.0) * 760.0, 1406.0)
		draw_line(top, bottom, Color(primary.r, primary.g, primary.b, 0.035 + progress * 0.025), 8.0)
		draw_line(top + Vector2(0.0, 9.0), bottom + Vector2(0.0, -9.0), Color(1.0, 1.0, 1.0, 0.018), 3.0)
		if spotlight % 2 == 0:
			PremiumCanvas.draw_star_sparkle(self, top + Vector2(0.0, 18.0), 8.0 + float(target_tier % 3), Color(primary.r, primary.g, primary.b, 0.19), ambient_phase + spotlight, 4)
	var previous_pos := _item_evolution_showroom_position(profile, 0)
	for node in range(node_count):
		var node_pos := _item_evolution_showroom_position(profile, node)
		if node > 0:
			draw_line(previous_pos, node_pos, Color(primary.r, primary.g, primary.b, 0.080 + progress * 0.045), 3.2)
			draw_line(previous_pos + Vector2(0.0, 4.0), node_pos + Vector2(0.0, 4.0), Color(ink.r, ink.g, ink.b, 0.035), 1.6)
		_draw_item_evolution_showroom_node(node_pos, family, node, profile, primary, accent, trim, ink)
		previous_pos = node_pos
	for item_index in range(item_stack_count):
		var ratio := float(item_index) / maxf(float(item_stack_count - 1), 1.0)
		var side_y := 492.0 if item_index % 2 == 0 else 1370.0
		if family == "crate_reveal_stage":
			side_y = 566.0 + ratio * 690.0
		elif family == "gem_vault_display":
			side_y = 930.0 + sin(ratio * TAU + ambient_phase) * 360.0
		var x_pos := 154.0 + ratio * 772.0
		if family == "crate_reveal_stage":
			x_pos = 126.0 if item_index % 2 == 0 else 954.0
		elif family == "gem_vault_display":
			x_pos = 540.0 + cos(ratio * TAU + ambient_phase * 0.20) * 450.0
		_draw_item_evolution_showroom_podium(Vector2(x_pos, side_y), item_index, profile, primary, accent, trim, ink)
	for badge in range(badge_count):
		var badge_pos := _item_evolution_showroom_badge_position(profile, badge)
		var badge_size := 32.0 + float((badge + target_tier) % 4) * 4.0
		var badge_rect := Rect2(badge_pos - Vector2(badge_size * 0.5, badge_size * 0.5), Vector2(badge_size, badge_size))
		draw_rect(Rect2(badge_rect.position + Vector2(4.0, 5.0), badge_rect.size), Color(0.0, 0.0, 0.0, 0.08))
		draw_rect(badge_rect, Color(primary.r, primary.g, primary.b, 0.18 + progress * 0.10))
		draw_rect(badge_rect, Color(trim.r, trim.g, trim.b, 0.24 + progress * 0.10), false, 1.5)
		if badge % 3 == 0:
			PremiumCanvas.draw_premium_coin(self, badge_rect.get_center(), badge_size * 0.22, primary, Color(1.0, 1.0, 1.0, 0.38), ambient_phase + badge)
		elif production_atlas != null:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(atlas_seed + badge * 17, 180),
				badge_rect.grow(-6.0),
				Color(1.0, 1.0, 1.0, 0.28 + progress * 0.12)
			)


func _draw_item_evolution_showroom_node(position: Vector2, family: String, node_index: int, profile: Dictionary, primary: Color, accent: Color, trim: Color, ink: Color) -> void:
	var pulse := 0.5 + 0.5 * sin(ambient_phase * 2.1 + float(node_index) * 0.64)
	var target_tier: int = int(profile.get("target_tier", goal_tier))
	var atlas_seed: int = int(profile.get("atlas_seed", 0))
	var size := 16.0 + float((node_index + target_tier) % 5) * 2.4 + pulse * 2.0
	match family:
		"snack_taste_tower":
			for stack in range(3):
				var stack_rect := Rect2(position.x - size * 0.52 + float(stack) * size * 0.10, position.y + size * 0.18 - float(stack) * size * 0.44, size * 1.04, size * 0.36)
				draw_rect(stack_rect, Color(primary.r, primary.g, primary.b, 0.20 + pulse * 0.05))
				draw_rect(stack_rect, Color(ink.r, ink.g, ink.b, 0.12), false, 1.2)
				draw_circle(stack_rect.position + Vector2(stack_rect.size.x * 0.22, stack_rect.size.y * 0.48), size * 0.09, Color(1.0, 1.0, 1.0, 0.22))
		"coupon_prism_path":
			var prism := PackedVector2Array([
				position + Vector2(0.0, -size * 0.95),
				position + Vector2(size * 0.88, -size * 0.05),
				position + Vector2(size * 0.22, size * 0.82),
				position + Vector2(-size * 0.92, size * 0.20),
			])
			draw_colored_polygon(prism, Color(primary.r, primary.g, primary.b, 0.16 + pulse * 0.06))
			for point in range(prism.size()):
				draw_line(prism[point], prism[(point + 1) % prism.size()], Color(trim.r, trim.g, trim.b, 0.24), 1.5)
			draw_line(position + Vector2(-size * 0.62, size * 0.24), position + Vector2(size * 0.62, -size * 0.20), Color(1.0, 1.0, 1.0, 0.18), 1.3)
		"cart_showroom_lane":
			var cart := Rect2(position.x - size * 0.90, position.y - size * 0.42, size * 1.80, size * 0.88)
			draw_rect(cart, Color(primary.r, primary.g, primary.b, 0.18 + pulse * 0.05))
			draw_rect(cart, Color(ink.r, ink.g, ink.b, 0.15), false, 1.6)
			draw_line(cart.position + Vector2(0.0, size * 0.05), cart.position + Vector2(-size * 0.48, -size * 0.34), Color(trim.r, trim.g, trim.b, 0.28), 2.0)
			draw_circle(cart.position + Vector2(size * 0.42, cart.size.y + 1.0), size * 0.18, Color(ink.r, ink.g, ink.b, 0.22))
			draw_circle(cart.position + Vector2(size * 1.32, cart.size.y + 1.0), size * 0.18, Color(ink.r, ink.g, ink.b, 0.22))
		"gem_vault_display":
			draw_circle(position, size * 1.05, Color(primary.r, primary.g, primary.b, 0.075 + pulse * 0.025))
			draw_arc(position, size * 0.95, -PI * 0.20, PI * 1.20, 24, Color(trim.r, trim.g, trim.b, 0.22), 2.0)
			for spoke in range(4):
				var angle := float(spoke) * TAU / 4.0 + ambient_phase * 0.12
				draw_line(position, position + Vector2(cos(angle), sin(angle)) * size * 0.72, Color(ink.r, ink.g, ink.b, 0.09), 1.2)
			var gem := PackedVector2Array([
				position + Vector2(0.0, -size * 0.68),
				position + Vector2(size * 0.56, -size * 0.08),
				position + Vector2(size * 0.25, size * 0.58),
				position + Vector2(-size * 0.25, size * 0.58),
				position + Vector2(-size * 0.56, -size * 0.08),
			])
			draw_colored_polygon(gem, Color(primary.r, primary.g, primary.b, 0.25 + pulse * 0.07))
		"crate_reveal_stage":
			var crate := Rect2(position.x - size * 0.68, position.y - size * 0.54, size * 1.36, size * 1.08)
			draw_rect(Rect2(crate.position.x - size * 0.30, crate.position.y - size * 0.60, size * 0.18, size * 1.58), Color(trim.r, trim.g, trim.b, 0.12))
			draw_rect(Rect2(crate.end.x + size * 0.12, crate.position.y - size * 0.60, size * 0.18, size * 1.58), Color(trim.r, trim.g, trim.b, 0.12))
			draw_rect(crate, Color(primary.r, primary.g, primary.b, 0.18 + pulse * 0.05))
			draw_rect(crate, Color(ink.r, ink.g, ink.b, 0.16), false, 1.6)
			draw_line(crate.position, crate.end, Color(trim.r, trim.g, trim.b, 0.19), 1.4)
			draw_line(crate.position + Vector2(crate.size.x, 0.0), crate.position + Vector2(0.0, crate.size.y), Color(trim.r, trim.g, trim.b, 0.16), 1.4)
		_:
			var receipt := Rect2(position.x - size * 0.56, position.y - size * 0.88, size * 1.12, size * 1.76)
			draw_rect(receipt, Color(1.0, 1.0, 1.0, 0.20 + pulse * 0.04))
			draw_rect(receipt, Color(primary.r, primary.g, primary.b, 0.23), false, 1.5)
			for line in range(4):
				draw_line(
					receipt.position + Vector2(size * 0.22, size * 0.34 + float(line) * size * 0.29),
					receipt.position + Vector2(size * (0.68 + float((line + node_index) % 2) * 0.18), size * 0.34 + float(line) * size * 0.29),
					Color(ink.r, ink.g, ink.b, 0.13),
					1.3
				)
	if production_atlas != null and node_index % 2 == 0:
		var icon_size := size * 0.78
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_wrap_index(atlas_seed + node_index * 9, 180),
			Rect2(position.x - icon_size * 0.5, position.y - icon_size * 0.5, icon_size, icon_size),
			Color(1.0, 1.0, 1.0, 0.16 + pulse * 0.08)
		)
	if node_index % 4 == 0:
		PremiumCanvas.draw_star_sparkle(self, position + Vector2(size * 0.74, -size * 0.70), 7.0 + float(target_tier % 3), Color(1.0, 1.0, 1.0, 0.18), ambient_phase + node_index, 4)


func _draw_item_evolution_showroom_podium(center: Vector2, item_index: int, profile: Dictionary, primary: Color, accent: Color, trim: Color, ink: Color) -> void:
	var target_tier: int = int(profile.get("target_tier", goal_tier))
	var atlas_seed: int = int(profile.get("atlas_seed", 0))
	var tier := clampi(1 + _wrap_index(target_tier + item_index, 8), 1, 8)
	var tier_color := _tier_color(tier)
	var pedestal := Rect2(center.x - 36.0, center.y + 30.0, 72.0, 17.0)
	PremiumCanvas.draw_shadow(self, center + Vector2(0.0, 42.0), Vector2(78.0, 14.0), 0.14)
	draw_rect(pedestal, Color(primary.r, primary.g, primary.b, 0.16))
	draw_rect(pedestal, Color(ink.r, ink.g, ink.b, 0.15), false, 1.2)
	PremiumCanvas.draw_radial_glow(self, center, 43.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.11), 4)
	PremiumCanvas.draw_merge_item_icon(self, center, 24.0 + float(tier) * 1.8, Color(tier_color.r, tier_color.g, tier_color.b, 0.44), trim, ink, tier, ambient_phase + item_index)
	_draw_item_family_treatment(center, tier, item_index + atlas_seed, 27.0, tier_color, trim, ink)
	if production_atlas != null:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_wrap_index(atlas_seed + item_index * 19, 180),
			Rect2(center.x - 25.0, center.y - 25.0, 50.0, 50.0),
			Color(1.0, 1.0, 1.0, 0.26)
		)
	if item_index % 3 == 0:
		PremiumCanvas.draw_premium_coin(self, center + Vector2(26.0, -24.0), 9.0, accent, Color(1.0, 1.0, 1.0, 0.42), ambient_phase + item_index)


func _item_evolution_showroom_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "receipt_upgrade_wall",
			"district_id": 1,
			"goal_type": "target_item",
			"target_tier": 2,
			"node_count": MIN_ITEM_EVOLUTION_SHOWROOM_NODES,
			"badge_count": 3,
			"spotlight_count": 3,
			"item_stack_count": 3,
			"showroom_nodes": MIN_ITEM_EVOLUTION_SHOWROOM_NODES + 9,
			"premium_focus": false,
			"rush_focus": false,
			"reward_focus": false,
			"vault_focus": false,
			"crate_focus": false,
			"coupon_focus": false,
			"progress": 0.0,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var stage_position := _wrap_index(stage_id - 1, DISTRICT_MISSION_COUNT) + 1
	var goal_type := str(stage.get("goal_type", "target_item"))
	var target_tier: int = clampi(int(stage.get("goal_item_tier", goal_tier)), 2, 8)
	var rush_target := int(stage.get("rush_orders", 0))
	var restoration := _storefront_restoration_progress(stage)
	if board.is_empty():
		restoration = maxf(restoration, float(stage_position - 1) / float(DISTRICT_MISSION_COUNT))
	var family := _item_evolution_showroom_family(stage_position, goal_type, rush_target, target_tier, district_id, restoration)
	var progress := _goal_card_progress(goal_type, 0, stage)
	var rush_focus := goal_type == "rush_order" or rush_target > 0 or family == "cart_showroom_lane"
	var vault_focus := goal_type == "economy_push" or target_tier >= 7 or family == "gem_vault_display"
	var crate_focus := goal_type == "locked_slots" or family == "crate_reveal_stage"
	var coupon_focus := goal_type == "move_limit" or family == "coupon_prism_path"
	var reward_focus := restoration > 0.48 or district_id >= 7 or stage_position >= DISTRICT_MISSION_COUNT - 2
	var premium_focus := vault_focus or reward_focus or target_tier >= 6
	var node_count := clampi(MIN_ITEM_EVOLUTION_SHOWROOM_NODES + target_tier + district_id % 4 + stage_position % 6 + (2 if premium_focus else 0) + (2 if rush_focus else 0) + (2 if crate_focus else 0), MIN_ITEM_EVOLUTION_SHOWROOM_NODES, 32)
	var badge_count := clampi(3 + int(ceil(float(target_tier) / 2.0)) + district_id % 4 + (1 if reward_focus else 0) + (1 if coupon_focus else 0), 3, 12)
	var spotlight_count := clampi(2 + int(ceil(float(target_tier) / 3.0)) + (2 if premium_focus else 0) + (1 if rush_focus else 0), 2, 9)
	var item_stack_count := clampi(3 + target_tier % 4 + district_id % 3 + (2 if crate_focus else 0) + (1 if reward_focus else 0), 3, 10)
	var atlas_seed := _wrap_index(stage_id * 47 + district_id * 31 + target_tier * 23 + abs(goal_type.hash()), 180)
	return {
		"family": family,
		"stage_id": stage_id,
		"district_id": district_id,
		"stage_position": stage_position,
		"goal_type": goal_type,
		"target_tier": target_tier,
		"node_count": node_count,
		"badge_count": badge_count,
		"spotlight_count": spotlight_count,
		"item_stack_count": item_stack_count,
		"showroom_nodes": node_count + badge_count + spotlight_count + item_stack_count,
		"premium_focus": premium_focus,
		"rush_focus": rush_focus,
		"reward_focus": reward_focus,
		"vault_focus": vault_focus,
		"crate_focus": crate_focus,
		"coupon_focus": coupon_focus,
		"restoration": restoration,
		"progress": progress,
		"atlas_seed": atlas_seed,
		"intensity": 1.0 + float(target_tier) * 0.10 + restoration * 0.28 + float(stage_position % 7) * 0.035,
	}


func _item_evolution_showroom_family(stage_position: int, goal_type: String, rush_target: int, target_tier: int, district_id: int, restoration: float) -> String:
	var featured_family_by_position := {
		2: "receipt_upgrade_wall",
		5: "snack_taste_tower",
		8: "coupon_prism_path",
		11: "cart_showroom_lane",
		14: "gem_vault_display",
		17: "crate_reveal_stage",
	}
	if featured_family_by_position.has(stage_position):
		return str(featured_family_by_position[stage_position])
	if goal_type == "rush_order" or rush_target > 0:
		return "cart_showroom_lane"
	if goal_type == "locked_slots":
		return "crate_reveal_stage"
	if goal_type == "economy_push" or target_tier >= 7:
		return "gem_vault_display"
	if goal_type == "move_limit":
		return "coupon_prism_path"
	if target_tier <= 3:
		return "receipt_upgrade_wall"
	if district_id % 3 == 0:
		return "snack_taste_tower"
	if restoration > 0.58:
		return "gem_vault_display"
	return str(ITEM_EVOLUTION_SHOWROOM_FAMILIES[_wrap_index(stage_position + district_id + target_tier, ITEM_EVOLUTION_SHOWROOM_FAMILIES.size())])


func _item_evolution_showroom_color(family: String, accent: Color, trim: Color, tier_color: Color) -> Color:
	match family:
		"snack_taste_tower":
			return Color("ff8f57").lerp(tier_color, 0.18)
		"coupon_prism_path":
			return trim.lerp(Color("ffc857"), 0.24)
		"cart_showroom_lane":
			return Color("57e3ff").lerp(accent, 0.18)
		"gem_vault_display":
			return Color("ff5fd2").lerp(tier_color, 0.18)
		"crate_reveal_stage":
			return Color("b8ff65").lerp(trim, 0.18)
		_:
			return Color("f5f7fc").lerp(accent, 0.26)


func _district_event_megabooth_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "coupon_popup_stage",
			"district_id": 1,
			"goal_type": "target_item",
			"target_tier": 2,
			"booth_count": 3,
			"sign_count": 4,
			"shopper_count": 8,
			"spotlight_count": 3,
			"item_badge_count": 4,
			"event_nodes": MIN_DISTRICT_EVENT_MEGABOOTH_NODES,
			"rush_focus": false,
			"premium_focus": false,
			"restock_focus": false,
			"combo_focus": false,
			"coupon_focus": false,
			"district_focus": false,
			"progress": 0.0,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var stage_position := _wrap_index(stage_id - 1, DISTRICT_MISSION_COUNT) + 1
	var goal_type := str(stage.get("goal_type", "target_item"))
	var target_tier: int = clampi(int(stage.get("goal_item_tier", goal_tier)), 2, 8)
	var rush_target := int(stage.get("rush_orders", 0))
	var restoration := _storefront_restoration_progress(stage)
	if board.is_empty():
		restoration = maxf(restoration, float(stage_position - 1) / float(DISTRICT_MISSION_COUNT))
	var progress := _goal_card_progress(goal_type, 0, stage)
	var rush_focus := goal_type == "rush_order" or rush_target > 0
	var premium_focus := goal_type == "economy_push" or target_tier >= 7 or restoration > 0.62
	var restock_focus := goal_type == "locked_slots" or stage_position % 5 == 0
	var combo_focus := goal_type == "combo_chain" or combo_streak >= 2 or highest_combo >= 3 or stage_position % 4 == 0
	var coupon_focus := goal_type == "move_limit" or target_tier <= 3
	var district_focus := restoration > 0.45 or district_id >= 7 or stage_position >= DISTRICT_MISSION_COUNT - 2
	var family := _district_event_megabooth_family(stage_position, goal_type, rush_target, target_tier, district_id, restoration, combo_focus)
	var booth_count := clampi(3 + district_id % 3 + int(ceil(float(target_tier) / 3.0)) + (1 if district_focus else 0), 3, 9)
	var sign_count := clampi(4 + stage_position % 5 + (2 if coupon_focus else 0) + (1 if rush_focus else 0), 4, 11)
	var shopper_count := clampi(8 + booth_count + district_id % 5 + (4 if rush_focus else 0) + (3 if combo_focus else 0), 8, 32)
	var spotlight_count := clampi(2 + int(ceil(float(target_tier) / 2.0)) + (2 if premium_focus else 0) + (1 if district_focus else 0), 2, 10)
	var item_badge_count := clampi(4 + target_tier % 5 + (2 if restock_focus else 0) + (2 if combo_focus else 0), 4, 13)
	var atlas_seed := _wrap_index(stage_id * 53 + district_id * 41 + target_tier * 29 + abs(goal_type.hash()), 180)
	return {
		"family": family,
		"stage_id": stage_id,
		"district_id": district_id,
		"stage_position": stage_position,
		"goal_type": goal_type,
		"target_tier": target_tier,
		"booth_count": booth_count,
		"sign_count": sign_count,
		"shopper_count": shopper_count,
		"spotlight_count": spotlight_count,
		"item_badge_count": item_badge_count,
		"event_nodes": booth_count + sign_count + shopper_count + spotlight_count + item_badge_count,
		"rush_focus": rush_focus,
		"premium_focus": premium_focus,
		"restock_focus": restock_focus,
		"combo_focus": combo_focus,
		"coupon_focus": coupon_focus,
		"district_focus": district_focus,
		"restoration": restoration,
		"progress": progress,
		"atlas_seed": atlas_seed,
		"intensity": 1.0 + float(target_tier) * 0.09 + restoration * 0.35 + float(stage_position % 6) * 0.04,
	}


func _district_event_megabooth_family(stage_position: int, goal_type: String, rush_target: int, target_tier: int, district_id: int, restoration: float, combo_focus: bool) -> String:
	var featured_family_by_position := {
		3: "coupon_popup_stage",
		6: "rush_flash_queue",
		9: "premium_case_auction",
		12: "restock_crate_fair",
		15: "combo_tasting_table",
		18: "district_billboard_festival",
	}
	if featured_family_by_position.has(stage_position):
		return str(featured_family_by_position[stage_position])
	if goal_type == "rush_order" or rush_target > 0:
		return "rush_flash_queue"
	if goal_type == "economy_push" or target_tier >= 7:
		return "premium_case_auction"
	if goal_type == "locked_slots":
		return "restock_crate_fair"
	if combo_focus:
		return "combo_tasting_table"
	if goal_type == "move_limit" or target_tier <= 3:
		return "coupon_popup_stage"
	if restoration > 0.55 or district_id >= 7:
		return "district_billboard_festival"
	return str(DISTRICT_EVENT_MEGABOOTH_FAMILIES[_wrap_index(stage_position + district_id + target_tier, DISTRICT_EVENT_MEGABOOTH_FAMILIES.size())])


func _district_event_megabooth_color(family: String, accent: Color, trim: Color, tier_color: Color) -> Color:
	match family:
		"rush_flash_queue":
			return Color("ff6b57").lerp(accent, 0.16)
		"premium_case_auction":
			return Color("ff5fd2").lerp(tier_color, 0.18)
		"restock_crate_fair":
			return Color("b8ff65").lerp(trim, 0.18)
		"combo_tasting_table":
			return Color("ffc857").lerp(tier_color, 0.16)
		"district_billboard_festival":
			return accent.lerp(trim, 0.26)
		_:
			return trim.lerp(Color("ffc857"), 0.24)


func _item_evolution_showroom_position(profile: Dictionary, node_index: int, phase_offset: float = 0.0) -> Vector2:
	var node_count: int = maxi(1, int(profile.get("node_count", MIN_ITEM_EVOLUTION_SHOWROOM_NODES)))
	var family := str(profile.get("family", "receipt_upgrade_wall"))
	var seed: int = int(profile.get("atlas_seed", 0))
	var ratio := fposmod(float(node_index) / maxf(float(node_count), 1.0) + phase_offset, 1.0)
	var center := Vector2(540.0, 930.0)
	match family:
		"snack_taste_tower":
			var tower_side := -1.0 if node_index % 2 == 0 else 1.0
			var local := fposmod(ratio * 2.0 + float(seed % 5) * 0.03, 1.0)
			return Vector2(540.0 + tower_side * (390.0 + sin(ambient_phase + float(node_index)) * 14.0), 548.0 + local * 756.0)
		"coupon_prism_path":
			return Vector2(136.0 + ratio * 808.0, 560.0 + sin(ratio * TAU * 2.8 + float(seed % 7)) * 360.0)
		"cart_showroom_lane":
			var lane := float(_wrap_index(seed + node_index * 3, 5))
			return Vector2(132.0 + ratio * 816.0, 596.0 + lane * 170.0 + sin(ambient_phase * 1.3 + float(node_index)) * 6.0)
		"gem_vault_display":
			var angle := ratio * TAU + float(seed % 9) * 0.07
			return center + Vector2(cos(angle) * (412.0 + sin(ambient_phase + ratio * 3.0) * 18.0), sin(angle) * (386.0 + cos(ambient_phase * 0.7 + ratio * 4.0) * 16.0))
		"crate_reveal_stage":
			var side := -1.0 if ratio < 0.5 else 1.0
			var side_ratio := fposmod(ratio * 2.0, 1.0)
			return Vector2(540.0 + side * (416.0 + sin(side_ratio * TAU + float(seed)) * 9.0), 566.0 + side_ratio * 724.0)
		_:
			var wall_lane := float(_wrap_index(seed + node_index * 5, 4))
			return Vector2(128.0 + ratio * 824.0, 530.0 + wall_lane * 210.0 + sin(ambient_phase + float(node_index)) * 5.0)


func _item_evolution_showroom_badge_position(profile: Dictionary, badge_index: int) -> Vector2:
	var family := str(profile.get("family", "receipt_upgrade_wall"))
	var seed: int = int(profile.get("atlas_seed", 0))
	match family:
		"gem_vault_display":
			var angle := float(badge_index) * TAU / 12.0 + float(seed % 9) * 0.04
			return Vector2(540.0, 930.0) + Vector2(cos(angle) * 468.0, sin(angle) * 448.0)
		"crate_reveal_stage":
			return Vector2(116.0 + float(badge_index % 2) * 848.0, 558.0 + float(badge_index) * 72.0)
		"cart_showroom_lane":
			return Vector2(152.0 + float((seed + badge_index * 97) % 760), 1388.0 - float(badge_index % 3) * 44.0)
		"coupon_prism_path":
			return Vector2(154.0 + float(badge_index) * 74.0, 532.0 + float((badge_index + seed) % 4) * 44.0)
		"snack_taste_tower":
			return Vector2(118.0 + float(badge_index % 2) * 844.0, 540.0 + float((badge_index * 93 + seed) % 760))
		_:
			return Vector2(136.0 + float((seed + badge_index * 79) % 792), 520.0 + float((seed / 2 + badge_index * 113) % 784))


func _board_cell_center(index: int) -> Vector2:
	var origin := Vector2(80.0, 470.0)
	var cell_size := 164.0
	var gap := 12.0
	var row := int(index / BOARD_WIDTH)
	var column := index % BOARD_WIDTH
	return origin + Vector2(column * (cell_size + gap) + cell_size * 0.5, row * (cell_size + gap) + cell_size * 0.5)


func _draw_market_tactile_board_depth(accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	var origin := Vector2(80.0, 470.0)
	var board_rect := Rect2(origin, Vector2(920.0, 920.0))
	var side_color := panel.darkened(0.22)
	draw_colored_polygon(
		PackedVector2Array([
			board_rect.position + Vector2(24.0, board_rect.size.y - 18.0),
			board_rect.end - Vector2(20.0, 18.0),
			board_rect.end + Vector2(-54.0, 46.0),
			board_rect.position + Vector2(56.0, board_rect.size.y + 48.0),
		]),
		Color(side_color.r, side_color.g, side_color.b, 0.70)
	)
	draw_colored_polygon(
		PackedVector2Array([
			board_rect.end - Vector2(18.0, board_rect.size.y - 22.0),
			board_rect.end - Vector2(20.0, 18.0),
			board_rect.end + Vector2(-54.0, 46.0),
			board_rect.end + Vector2(-54.0, -board_rect.size.y + 74.0),
		]),
		Color(ink.r, ink.g, ink.b, 0.08)
	)
	var cell_size := 164.0
	var gap := 12.0
	for index in range(BOARD_SIZE):
		var row := int(index / BOARD_WIDTH)
		var column := index % BOARD_WIDTH
		var cell_rect := Rect2(origin + Vector2(column * (cell_size + gap), row * (cell_size + gap)), Vector2(cell_size, cell_size))
		var bevel_alpha := 0.08 + float((row + column) % 2) * 0.018
		draw_rect(Rect2(cell_rect.position + Vector2(7.0, 9.0), cell_rect.size), Color(0.0, 0.0, 0.0, 0.12))
		draw_rect(cell_rect.grow(-5.0), Color(panel.r, panel.g, panel.b, 0.34))
		draw_line(cell_rect.position + Vector2(10.0, 10.0), cell_rect.position + Vector2(cell_rect.size.x - 12.0, 10.0), Color(1.0, 1.0, 1.0, 0.18), 3.0)
		draw_line(cell_rect.position + Vector2(10.0, cell_rect.size.y - 12.0), cell_rect.end - Vector2(12.0, 12.0), Color(ink.r, ink.g, ink.b, bevel_alpha), 3.0)
		if index == selected_index:
			PremiumCanvas.draw_radial_glow(self, cell_rect.get_center(), 84.0, Color(accent.r, accent.g, accent.b, 0.18), 5)
		elif (index + int(ambient_phase * 2.0)) % 7 == 0:
			PremiumCanvas.draw_star_sparkle(self, cell_rect.position + Vector2(132.0, 24.0), 9.0, Color(trim.r, trim.g, trim.b, 0.18), ambient_phase + index, 4)


func _draw_market_conveyor_layer(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	var board_rect := Rect2(80.0, 470.0, 920.0, 920.0)
	var motion := ambient_phase * (0.72 + float(merge_count) * 0.018 + float(combo_streak) * 0.026)
	for row in range(5):
		var lane_y := board_rect.position.y + 82.0 + float(row) * 176.0
		draw_rect(Rect2(board_rect.position.x + 18.0, lane_y - 9.0, board_rect.size.x - 36.0, 18.0), Color(ink.r, ink.g, ink.b, 0.055))
		for slat in range(13):
			var x := board_rect.position.x + 28.0 + fposmod(float(slat) * 72.0 + motion * 46.0 + float(row % 2) * 31.0, board_rect.size.x - 56.0)
			var slat_color := accent if (slat + row) % 3 == 0 else trim
			draw_rect(Rect2(x - 19.0, lane_y - 5.0, 38.0, 10.0), Color(slat_color.r, slat_color.g, slat_color.b, 0.055 + float(row % 2) * 0.012))
	for roller in range(6):
		var roller_y := board_rect.position.y + 28.0 + float(roller) * 176.0
		for side_value in [-1, 1]:
			var side := int(side_value)
			var roller_x := board_rect.position.x + 12.0 if side < 0 else board_rect.end.x - 12.0
			draw_arc(Vector2(roller_x, roller_y), 13.0, 0.0, TAU, 16, Color(trim.r, trim.g, trim.b, 0.18), 4.0)
			draw_line(Vector2(roller_x, roller_y), Vector2(roller_x + cos(motion * 2.0 + roller) * 10.0, roller_y + sin(motion * 2.0 + roller) * 10.0), Color(accent.r, accent.g, accent.b, 0.22), 3.0)
	var scan_x := board_rect.position.x + 34.0 + fposmod(motion * 88.0, board_rect.size.x - 68.0)
	draw_rect(Rect2(scan_x - 2.0, board_rect.position.y + 24.0, 4.0, board_rect.size.y - 48.0), Color(accent.r, accent.g, accent.b, 0.08 + float(mini(combo_streak, 8)) * 0.008))
	PremiumCanvas.draw_radial_glow(self, Vector2(scan_x, board_rect.get_center().y), 74.0, Color(trim.r, trim.g, trim.b, 0.035), 4)
	if not stage.is_empty():
		for gear in range(4):
			var center := Vector2(board_rect.position.x + 42.0 + float(gear % 2) * (board_rect.size.x - 84.0), board_rect.position.y + 48.0 + float(gear / 2) * (board_rect.size.y - 96.0))
			draw_arc(center, 19.0, motion + gear, motion + gear + PI * 1.65, 18, Color(panel.r, panel.g, panel.b, 0.22), 5.0)


func _draw_district_packaging_layer(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	var district_seed: int = absi((str(stage.get("district_id", stage.get("theme_id", "market"))) + str(stage.get("stage_id", 1))).hash())
	var package_colors: Array[Color] = [accent, trim, Color("ffc857"), Color("b8ff65"), Color("ff5fd2")]
	for package_index in range(12):
		var side := -1 if package_index % 2 == 0 else 1
		var row := int(package_index / 2)
		var x := 58.0 if side < 0 else 1022.0
		var y := 528.0 + float(row) * 140.0 + float((district_seed + package_index * 17) % 26)
		var package_color := package_colors[(district_seed + package_index) % package_colors.size()]
		var size := Vector2(46.0 + float((district_seed + package_index * 7) % 18), 58.0 + float(package_index % 3) * 8.0)
		var rect := Rect2(Vector2(x - size.x * 0.5, y - size.y * 0.5), size)
		draw_rect(Rect2(rect.position + Vector2(4.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.12))
		match (district_seed + package_index) % 4:
			0:
				draw_rect(rect, Color(package_color.r, package_color.g, package_color.b, 0.34))
				draw_rect(Rect2(rect.position + Vector2(7.0, 9.0), Vector2(rect.size.x - 14.0, 12.0)), Color(panel.r, panel.g, panel.b, 0.26))
			1:
				draw_circle(rect.get_center(), rect.size.x * 0.42, Color(package_color.r, package_color.g, package_color.b, 0.30))
				draw_arc(rect.get_center(), rect.size.x * 0.32, 0.0, TAU, 18, Color(ink.r, ink.g, ink.b, 0.18), 3.0)
			2:
				draw_colored_polygon(PackedVector2Array([rect.position + Vector2(4.0, rect.size.y), rect.position + Vector2(10.0, 8.0), rect.position + Vector2(rect.size.x - 10.0, 8.0), rect.end - Vector2(4.0, 0.0)]), Color(package_color.r, package_color.g, package_color.b, 0.32))
				draw_line(rect.position + Vector2(10.0, 18.0), rect.end - Vector2(10.0, 16.0), Color(trim.r, trim.g, trim.b, 0.20), 3.0)
			_:
				draw_rect(rect, Color(panel.r, panel.g, panel.b, 0.22))
				draw_rect(rect, Color(package_color.r, package_color.g, package_color.b, 0.30), false, 3.0)
		for tie in range(2):
			var tie_y := rect.position.y + 12.0 + float(tie) * (rect.size.y - 24.0)
			draw_line(Vector2(rect.position.x, tie_y), Vector2(rect.end.x, tie_y + float(side) * 3.0), Color(ink.r, ink.g, ink.b, 0.12), 2.0)


func _draw_item_transfer_choreography(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if board.is_empty():
		return
	var focus_index := last_merge_index if merge_feedback_timer > 0.0 and last_merge_index >= 0 else selected_index
	if focus_index < 0 or focus_index >= BOARD_SIZE:
		return
	var tier := int(board[focus_index])
	if tier <= 0:
		return
	var source := _board_cell_center(focus_index)
	var target := Vector2(926.0, 1450.0)
	var active_transfer := merge_feedback_timer > 0.0 or combo_feedback_timer > 0.0 or order_feedback_timer > 0.0
	var transfer_t := clampf(1.0 - merge_feedback_timer / 0.34, 0.0, 1.0) if merge_feedback_timer > 0.0 else (0.56 + sin(ambient_phase * 1.8) * 0.08)
	var arc_height := 118.0 + float(mini(tier, 8)) * 7.0
	var path_points := PackedVector2Array()
	for point_index in range(18):
		var t := float(point_index) / 17.0
		var point := source.lerp(target, t) + Vector2(0.0, -sin(t * PI) * arc_height)
		path_points.append(point)
	draw_polyline(path_points, Color(accent.r, accent.g, accent.b, 0.16 if active_transfer else 0.07), 4.0)
	for parcel in range(3):
		var parcel_t := fposmod(transfer_t - float(parcel) * 0.14, 1.0)
		if not active_transfer and parcel > 0:
			continue
		var parcel_pos := source.lerp(target, parcel_t) + Vector2(0.0, -sin(parcel_t * PI) * arc_height)
		var parcel_color := _tier_color(maxi(1, tier - parcel))
		draw_rect(Rect2(parcel_pos - Vector2(16.0, 13.0), Vector2(32.0, 26.0)), Color(parcel_color.r, parcel_color.g, parcel_color.b, 0.44))
		draw_rect(Rect2(parcel_pos - Vector2(16.0, 13.0), Vector2(32.0, 26.0)), Color(ink.r, ink.g, ink.b, 0.30), false, 2.0)
		draw_line(parcel_pos + Vector2(-12.0, -2.0), parcel_pos + Vector2(12.0, 2.0), Color(panel.r, panel.g, panel.b, 0.34), 3.0)
		if parcel == 0:
			PremiumCanvas.draw_star_sparkle(self, parcel_pos + Vector2(18.0, -16.0), 8.0, Color(trim.r, trim.g, trim.b, 0.26), ambient_phase * 2.0, 4)
	var chute_rect := Rect2(target - Vector2(42.0, 18.0), Vector2(84.0, 38.0))
	draw_rect(chute_rect, Color(panel.r, panel.g, panel.b, 0.38))
	draw_rect(chute_rect, Color(trim.r, trim.g, trim.b, 0.30), false, 3.0)
	for roller in range(4):
		draw_circle(chute_rect.position + Vector2(14.0 + float(roller) * 19.0, 30.0), 5.0, Color(accent.r, accent.g, accent.b, 0.28))


func _draw_package_unwrap_consequence(accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if board.is_empty() or last_merge_index < 0 or merge_feedback_timer <= 0.0:
		return
	var t := clampf(merge_feedback_timer / 0.34, 0.0, 1.0)
	var center := _board_cell_center(last_merge_index)
	var tier := maxi(last_merge_tier, 1)
	var package_color := _tier_color(tier)
	var unfold := 1.0 - t
	for flap in range(4):
		var angle := float(flap) * PI * 0.5 + unfold * 0.42
		var direction := Vector2(cos(angle), sin(angle))
		var side := direction.orthogonal()
		var root := center + direction * (24.0 + unfold * 12.0)
		var tip := center + direction * (54.0 + unfold * 42.0)
		var flap_points := PackedVector2Array([root - side * 18.0, root + side * 18.0, tip + side * 12.0, tip - side * 12.0])
		draw_colored_polygon(flap_points, Color(package_color.r, package_color.g, package_color.b, 0.32 * t))
		draw_polyline(PackedVector2Array([root - side * 18.0, root + side * 18.0, tip + side * 12.0]), Color(ink.r, ink.g, ink.b, 0.22 * t), 2.0)
	for paper in range(7):
		var angle := float(paper) * TAU / 7.0 + ambient_phase * 0.6
		var paper_pos := center + Vector2(cos(angle), sin(angle)) * (48.0 + unfold * (28.0 + float(paper % 3) * 9.0))
		var paper_rect := Rect2(paper_pos - Vector2(6.0, 4.0), Vector2(12.0, 8.0))
		draw_rect(paper_rect, Color((accent if paper % 2 == 0 else trim), 0.28 * t))
	if production_atlas != null:
		PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(tier * 17 + last_merge_index, 180), Rect2(center - Vector2(25.0, 25.0), Vector2(50.0, 50.0)), Color(1.0, 1.0, 1.0, 0.30 * t))


func _draw_shelf_restock_followthrough(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var shelf_rect := Rect2(116.0, 1494.0, 848.0, 112.0)
	draw_rect(Rect2(shelf_rect.position + Vector2(7.0, 9.0), shelf_rect.size), Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(shelf_rect, Color(panel.r, panel.g, panel.b, 0.34))
	draw_rect(shelf_rect, Color(trim.r, trim.g, trim.b, 0.20), false, 3.0)
	draw_rect(Rect2(shelf_rect.position.x, shelf_rect.end.y - 14.0, shelf_rect.size.x, 14.0), Color(ink.r, ink.g, ink.b, 0.16))
	var filled_count := clampi(orders_completed + int(floor(_customer_queue_progress(stage, 0) * 4.0)), 1, 10)
	for stock in range(10):
		var column := stock % 5
		var row := int(stock / 5)
		var stock_rect := Rect2(shelf_rect.position + Vector2(28.0 + float(column) * 162.0, 16.0 + float(row) * 42.0), Vector2(118.0, 34.0))
		var stock_color := _tier_color(clampi(_customer_order_tier(stage, stock % 5) - row, 1, 8))
		var alpha := 0.34 if stock < filled_count else 0.08
		draw_rect(Rect2(stock_rect.position + Vector2(3.0, 4.0), stock_rect.size), Color(0.0, 0.0, 0.0, 0.10))
		draw_rect(stock_rect, Color(stock_color.r, stock_color.g, stock_color.b, alpha))
		draw_rect(stock_rect, Color(ink.r, ink.g, ink.b, 0.18), false, 2.0)
		draw_line(stock_rect.position + Vector2(12.0, 17.0), stock_rect.end - Vector2(12.0, 17.0), Color(panel.r, panel.g, panel.b, alpha * 0.72), 3.0)
		if stock == filled_count - 1 and order_feedback_timer > 0.0:
			var lift := clampf(order_feedback_timer / 0.82, 0.0, 1.0)
			PremiumCanvas.draw_star_sparkle(self, stock_rect.position + Vector2(100.0, 4.0 - lift * 12.0), 8.0, Color(accent.r, accent.g, accent.b, 0.30 * lift), ambient_phase * 2.0, 4)


func _draw_receipt_handoff_chain(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty() or order_feedback_timer <= 0.0:
		return
	var t := clampf(order_feedback_timer / 0.82, 0.0, 1.0)
	var source := Vector2(926.0, 1450.0)
	var customer_slot := clampi(_customer_queue_fulfilled_count(stage), 0, 4)
	var target := Vector2(176.0 + float(customer_slot) * 174.0, 1696.0)
	var receipt_path := PackedVector2Array()
	for point_index in range(20):
		var ratio := float(point_index) / 19.0
		receipt_path.append(source.lerp(target, ratio) + Vector2(0.0, -sin(ratio * PI) * 82.0 + sin(ratio * TAU * 2.0 + ambient_phase) * 6.0))
	draw_polyline(receipt_path, Color(trim.r, trim.g, trim.b, 0.20 * t), 3.0)
	for receipt in range(5):
		var ratio := fposmod(1.0 - t + float(receipt) * 0.14, 1.0)
		var pos := source.lerp(target, ratio) + Vector2(0.0, -sin(ratio * PI) * 82.0)
		var rect := Rect2(pos - Vector2(12.0, 18.0), Vector2(24.0, 36.0))
		draw_rect(Rect2(rect.position + Vector2(2.0, 3.0), rect.size), Color(0.0, 0.0, 0.0, 0.12 * t))
		draw_rect(rect, Color(panel.r, panel.g, panel.b, 0.68 * t))
		draw_rect(rect, Color(accent.r, accent.g, accent.b, 0.34 * t), false, 2.0)
		for line_index in range(3):
			draw_rect(Rect2(rect.position + Vector2(5.0, 7.0 + float(line_index) * 8.0), Vector2(14.0 - float(line_index) * 2.0, 2.0)), Color(ink.r, ink.g, ink.b, 0.22 * t))
	draw_line(target + Vector2(-18.0, 8.0), target + Vector2(0.0, -8.0), Color(accent.r, accent.g, accent.b, 0.34 * t), 6.0)
	draw_line(target + Vector2(18.0, 8.0), target + Vector2(0.0, -8.0), Color(trim.r, trim.g, trim.b, 0.34 * t), 6.0)


func _draw_vendor_fixture_population(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var district_seed: int = absi((str(stage.get("district_id", 1)) + str(stage.get("stage_id", 1))).hash())
	for vendor in range(4):
		var side := -1 if vendor % 2 == 0 else 1
		var x := 42.0 if side < 0 else 1038.0
		var y := 1438.0 + float(int(vendor / 2)) * 156.0
		var fixture_color := _tier_color(1 + (district_seed + vendor) % 8)
		var counter_rect := Rect2(x - 40.0, y, 80.0, 54.0)
		draw_rect(Rect2(counter_rect.position + Vector2(5.0, 7.0), counter_rect.size), Color(0.0, 0.0, 0.0, 0.12))
		draw_rect(counter_rect, Color(panel.r, panel.g, panel.b, 0.42))
		draw_rect(counter_rect, Color(fixture_color.r, fixture_color.g, fixture_color.b, 0.34), false, 3.0)
		draw_rect(Rect2(counter_rect.position.x - 6.0, counter_rect.position.y - 14.0, counter_rect.size.x + 12.0, 15.0), Color(fixture_color.r, fixture_color.g, fixture_color.b, 0.38))
		for item in range(3):
			var item_pos := counter_rect.position + Vector2(16.0 + float(item) * 24.0, -22.0 - float(item % 2) * 6.0)
			draw_circle(item_pos, 8.0, Color((accent if item % 2 == 0 else trim), 0.30))
		if production_atlas != null:
			PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(district_seed + vendor * 23, 180), Rect2(counter_rect.position + Vector2(22.0, 10.0), Vector2(36.0, 36.0)), Color(1.0, 1.0, 1.0, 0.22))
		draw_line(counter_rect.position + Vector2(10.0, counter_rect.size.y), counter_rect.position + Vector2(6.0, counter_rect.size.y + 34.0), Color(ink.r, ink.g, ink.b, 0.24), 5.0)
		draw_line(counter_rect.position + Vector2(counter_rect.size.x - 10.0, counter_rect.size.y), counter_rect.position + Vector2(counter_rect.size.x - 6.0, counter_rect.size.y + 34.0), Color(ink.r, ink.g, ink.b, 0.24), 5.0)


func _draw_market_staff_population(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var work_pressure := clampf(float(combo_streak) / 6.0 + float(orders_completed) / 8.0, 0.0, 1.0)
	for staff in range(4):
		var travel := fposmod(ambient_phase * (0.08 + work_pressure * 0.08) + float(staff) * 0.27, 1.0)
		var x := 156.0 + travel * 768.0
		if staff % 2 == 1:
			x = 924.0 - travel * 768.0
		var y := 1424.0 + float(staff % 2) * 214.0
		var uniform := accent if staff % 2 == 0 else trim
		var step := sin(ambient_phase * 7.0 + float(staff)) * 6.0
		draw_circle(Vector2(x, y - 46.0), 12.0, Color(panel.r, panel.g, panel.b, 0.68))
		draw_rect(Rect2(x - 13.0, y - 34.0, 26.0, 34.0), Color(uniform.r, uniform.g, uniform.b, 0.40))
		draw_line(Vector2(x - 8.0, y), Vector2(x - 14.0 + step, y + 28.0), Color(ink.r, ink.g, ink.b, 0.34), 5.0)
		draw_line(Vector2(x + 8.0, y), Vector2(x + 14.0 - step, y + 28.0), Color(ink.r, ink.g, ink.b, 0.34), 5.0)
		var tray_rect := Rect2(x + (-42.0 if staff % 2 == 0 else 18.0), y - 30.0, 34.0, 12.0)
		draw_rect(tray_rect, Color(trim.r, trim.g, trim.b, 0.34))
		for parcel in range(2):
			draw_rect(Rect2(tray_rect.position + Vector2(5.0 + float(parcel) * 15.0, -10.0), Vector2(10.0, 10.0)), Color(_tier_color(1 + (staff + parcel) % 8), 0.34))


func _draw_service_cart_route(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var route_y := 1810.0
	draw_line(Vector2(104.0, route_y + 22.0), Vector2(976.0, route_y + 22.0), Color(ink.r, ink.g, ink.b, 0.10), 4.0)
	var cart_count := clampi(2 + orders_completed / 2, 2, 5)
	for cart in range(cart_count):
		var travel := fposmod(ambient_phase * (0.10 + float(cart) * 0.012) + float(cart) / float(cart_count), 1.0)
		var x := 112.0 + travel * 856.0
		var body_rect := Rect2(x - 42.0, route_y - 24.0, 84.0, 42.0)
		var cart_color := _tier_color(1 + (cart + int(stage.get("district_id", 1))) % 8)
		draw_rect(Rect2(body_rect.position + Vector2(5.0, 6.0), body_rect.size), Color(0.0, 0.0, 0.0, 0.12))
		draw_rect(body_rect, Color(cart_color.r, cart_color.g, cart_color.b, 0.36))
		draw_rect(body_rect, Color(ink.r, ink.g, ink.b, 0.30), false, 2.0)
		for wheel in [-1, 1]:
			draw_circle(Vector2(x + float(wheel) * 26.0, route_y + 22.0), 9.0, Color(ink.r, ink.g, ink.b, 0.42))
			draw_circle(Vector2(x + float(wheel) * 26.0, route_y + 22.0), 4.0, Color(trim.r, trim.g, trim.b, 0.32))
		for crate in range(3):
			draw_rect(Rect2(body_rect.position + Vector2(9.0 + float(crate) * 23.0, -15.0 - float(crate % 2) * 7.0), Vector2(20.0, 20.0)), Color((accent if crate % 2 == 0 else trim), 0.30))


func _draw_goal_progress_cards(accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	var stage := active_stage if not board.is_empty() else preview_stage
	if stage.is_empty():
		return
	var card_origin := Vector2(116.0, 386.0)
	var card_size := Vector2(158.0, 58.0)
	var goal_type := str(stage.get("goal_type", "target_item"))
	for card in range(5):
		var rect := Rect2(card_origin + Vector2(float(card) * 170.0, 0.0), card_size)
		var card_color := Color(panel.r, panel.g, panel.b, 0.86)
		var progress := _goal_card_progress(goal_type, card, stage)
		draw_rect(Rect2(rect.position + Vector2(5.0, 7.0), rect.size), Color(0.0, 0.0, 0.0, 0.12))
		draw_rect(rect, card_color)
		draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.22 + progress * 0.34), false, 2.0)
		var fill_width := clampf((rect.size.x - 18.0) * progress, 0.0, rect.size.x - 18.0)
		draw_rect(Rect2(rect.position + Vector2(9.0, rect.size.y - 15.0), Vector2(rect.size.x - 18.0, 6.0)), Color(ink.r, ink.g, ink.b, 0.10))
		draw_rect(Rect2(rect.position + Vector2(9.0, rect.size.y - 15.0), Vector2(fill_width, 6.0)), Color(accent.r, accent.g, accent.b, 0.58))
		var icon_center := rect.position + Vector2(31.0, 27.0)
		PremiumCanvas.draw_premium_coin(self, icon_center, 13.0, _goal_card_color(card, accent, trim), Color(1.0, 1.0, 1.0, 0.55), ambient_phase + card)
		for tick in range(3):
			var dot_x := rect.position.x + 64.0 + tick * 24.0
			var dot_alpha := 0.18 + (0.30 if progress >= float(tick + 1) / 3.0 else 0.0)
			draw_circle(Vector2(dot_x, rect.position.y + 27.0), 6.0, Color(trim.r, trim.g, trim.b, dot_alpha))


func _draw_live_recipe_ticket(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var rect := Rect2(112.0, 206.0, 234.0, 58.0)
	var target_tier: int = clampi(int(stage.get("goal_item_tier", goal_tier)), 2, 8)
	var peak_tier: int = max_tier_reached if not board.is_empty() else max(1, _get_best_tier(int(stage.get("stage_id", preview_stage_id))))
	var progress := clampf(float(peak_tier) / float(max(1, target_tier)), 0.0, 1.0)
	draw_rect(Rect2(rect.position + Vector2(6.0, 8.0), rect.size), Color(0.0, 0.0, 0.0, 0.13))
	draw_rect(rect, Color(panel.r, panel.g, panel.b, 0.76))
	draw_rect(rect, Color(accent.r, accent.g, accent.b, 0.32 + progress * 0.22), false, 2.0)
	PremiumCanvas.draw_gloss_sweep(self, rect, Color(1.0, 1.0, 1.0, 0.07), ambient_phase, 120.0)
	var node_count := 4
	for node in range(node_count):
		var ratio := float(node) / float(max(1, node_count - 1))
		var tier := clampi(target_tier - (node_count - 1 - node), 1, 8)
		var center := rect.position + Vector2(36.0 + ratio * 154.0, 29.0)
		var node_color := _tier_color(tier)
		var reached := peak_tier >= tier
		draw_line(
			center + Vector2(19.0, 0.0),
			center + Vector2(31.0, 0.0),
			Color(trim.r, trim.g, trim.b, 0.24 if node < node_count - 1 else 0.0),
			3.0
		)
		PremiumCanvas.draw_radial_glow(self, center, 22.0 + progress * 8.0, Color(node_color.r, node_color.g, node_color.b, 0.10 + (0.08 if reached else 0.0)), 4)
		PremiumCanvas.draw_merge_item_icon(self, center, 15.0 + float(tier) * 0.8, Color(node_color.r, node_color.g, node_color.b, 0.54 if reached else 0.22), trim, ink, tier, ambient_phase + node)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_merge_item_atlas_cell(tier, node),
			Rect2(center.x - 14.0, center.y - 14.0, 28.0, 28.0),
			Color(1.0, 1.0, 1.0, 0.26 if reached else 0.14)
		)
	var meter_rect := Rect2(rect.position.x + 18.0, rect.end.y - 10.0, rect.size.x - 36.0, 5.0)
	draw_rect(meter_rect, Color(ink.r, ink.g, ink.b, 0.12))
	draw_rect(Rect2(meter_rect.position, Vector2(meter_rect.size.x * progress, meter_rect.size.y)), Color(trim.r, trim.g, trim.b, 0.62))
	if progress >= 0.95:
		PremiumCanvas.draw_star_sparkle(self, rect.position + Vector2(210.0, 15.0), 10.0, Color("ffc857", 0.34), ambient_phase, 4)


func _customer_order_profile(stage: Dictionary, slot: int) -> Dictionary:
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var goal_type := str(stage.get("goal_type", "target_item"))
	var tier := _customer_order_tier(stage, slot)
	var progress := _customer_queue_progress(stage, slot)
	var fulfilled_count := _customer_queue_fulfilled_count(stage)
	var seed: int = stage_id * 31 + district_id * 47 + slot * 19 + tier * 11
	var archetype := str(CUSTOMER_ARCHETYPES[_wrap_index(seed, CUSTOMER_ARCHETYPES.size())])
	var mood := str(CUSTOMER_MOOD_IDS[_wrap_index(seed + int(round(progress * 10.0)), CUSTOMER_MOOD_IDS.size())])
	match goal_type:
		"rush_order":
			mood = "rushed"
		"economy_push":
			mood = "premium" if slot % 2 == 0 else "curious"
		"locked_slots":
			mood = "restock"
		"move_limit":
			mood = "patient" if progress < 0.55 else "combo"
	var fulfilled := slot < fulfilled_count
	if fulfilled:
		mood = "combo"
	var avatar_cell := _wrap_index(seed + int(archetype.length()) * 7, 180)
	var badge_cell := _merge_item_atlas_cell(tier, slot + 11)
	return {
		"slot": slot,
		"archetype": archetype,
		"mood": mood,
		"tier": tier,
		"progress": progress,
		"fulfilled": fulfilled,
		"avatar_cell": avatar_cell,
		"badge_cell": badge_cell,
		"urgency": clampi(int(ceil((1.0 - progress) * 5.0)) if not fulfilled else 0, 0, 5),
		"seed": seed,
	}


func _draw_customer_order_queue(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var queue_rect := Rect2(84.0, 1508.0, 912.0, 132.0)
	draw_rect(Rect2(queue_rect.position + Vector2(8.0, 10.0), queue_rect.size), Color(0.0, 0.0, 0.0, 0.13))
	draw_rect(queue_rect, Color(panel.r, panel.g, panel.b, 0.76))
	draw_rect(queue_rect, Color(trim.r, trim.g, trim.b, 0.24), false, 3.0)
	PremiumCanvas.draw_gloss_sweep(self, queue_rect, Color(1.0, 1.0, 1.0, 0.06), ambient_phase * 0.8, 260.0)
	for customer in range(5):
		var base := queue_rect.position + Vector2(54.0 + float(customer) * 174.0, 76.0)
		var profile := _customer_order_profile(stage, customer)
		var progress := float(profile.get("progress", 0.0))
		var tier := int(profile.get("tier", 1))
		var tier_color := _tier_color(tier)
		var fulfilled := bool(profile.get("fulfilled", false))
		var bob := sin(ambient_phase * 2.0 + float(customer) * 0.9) * (3.0 if not fulfilled else 1.5)
		_draw_customer_avatar(base, profile, accent, trim, ink, panel, bob)
		var bubble := Rect2(base.x + 24.0, base.y - 60.0 + bob, 88.0, 68.0)
		draw_rect(Rect2(bubble.position + Vector2(5.0, 6.0), bubble.size), Color(0.0, 0.0, 0.0, 0.10))
		draw_rect(bubble, Color(1.0, 1.0, 1.0, 0.52 if not fulfilled else 0.66))
		draw_rect(bubble, Color(tier_color.r, tier_color.g, tier_color.b, 0.34 + progress * 0.22), false, 2.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			int(profile.get("badge_cell", _merge_item_atlas_cell(tier, customer + 11))),
			Rect2(bubble.position.x + 11.0, bubble.position.y + 7.0, 38.0, 38.0),
			Color(1.0, 1.0, 1.0, 0.42 if not fulfilled else 0.60)
		)
		for pip in range(3):
			var filled := progress >= float(pip + 1) / 3.0
			draw_circle(
				bubble.position + Vector2(58.0 + float(pip) * 9.0, 50.0),
				3.0 if filled else 2.1,
				Color(trim.r, trim.g, trim.b, 0.52 if filled else 0.16)
			)
		if fulfilled:
			PremiumCanvas.draw_star_sparkle(self, bubble.position + Vector2(76.0, 12.0), 9.0, Color("b8ff65", 0.42), ambient_phase + customer, 4)
		else:
			draw_arc(base + Vector2(0.0, -14.0 + bob), 22.0, -PI * 0.35, -PI * 0.35 + TAU * progress, 24, Color("ffc857", 0.38), 2.4)


func _draw_customer_avatar(base: Vector2, profile: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color, bob: float) -> void:
	var archetype := str(profile.get("archetype", "coupon_clip"))
	var mood := str(profile.get("mood", "patient"))
	var progress := float(profile.get("progress", 0.0))
	var fulfilled := bool(profile.get("fulfilled", false))
	var tier := int(profile.get("tier", 1))
	var tier_color := _tier_color(tier)
	var portrait_rect := Rect2(base.x - 34.0, base.y - 50.0 + bob, 68.0, 88.0)
	PremiumCanvas.draw_shadow(self, base + Vector2(0.0, 44.0), Vector2(74.0, 14.0), 0.16 + progress * 0.04)
	draw_rect(Rect2(portrait_rect.position + Vector2(5.0, 7.0), portrait_rect.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(portrait_rect, Color(panel.r, panel.g, panel.b, 0.68))
	draw_rect(portrait_rect, Color(tier_color.r, tier_color.g, tier_color.b, 0.28 + progress * 0.20), false, 2.2)
	PremiumCanvas.draw_radial_glow(self, portrait_rect.get_center(), 42.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.08 + progress * 0.06), 4)
	if production_atlas != null:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			int(profile.get("avatar_cell", 0)),
			portrait_rect.grow(-14.0),
			Color(1.0, 1.0, 1.0, 0.12 + progress * 0.18)
		)
	var head_center := base + Vector2(0.0, -26.0 + bob)
	var head_color := accent if archetype in ["coupon_clip", "spark_planner"] else trim
	if archetype in ["gem_hunter", "crate_runner"]:
		head_color = Color("ffc857")
	draw_circle(head_center, 17.0, Color(head_color.r, head_color.g, head_color.b, 0.56 if not fulfilled else 0.72))
	draw_circle(head_center, 18.5, Color(ink.r, ink.g, ink.b, 0.28), false, 2.2)
	var body_rect := Rect2(base.x - 20.0, base.y - 8.0 + bob, 40.0, 44.0)
	draw_rect(body_rect, Color(tier_color.r, tier_color.g, tier_color.b, 0.26 if not fulfilled else 0.42))
	draw_rect(body_rect, Color(ink.r, ink.g, ink.b, 0.16), false, 1.8)
	match archetype:
		"coupon_clip":
			draw_line(head_center + Vector2(-14.0, -14.0), head_center + Vector2(14.0, -20.0), Color(trim.r, trim.g, trim.b, 0.48), 3.0)
			draw_rect(Rect2(body_rect.position.x + 8.0, body_rect.position.y + 10.0, 24.0, 8.0), Color(1.0, 1.0, 1.0, 0.18))
		"snack_scout":
			draw_circle(head_center + Vector2(0.0, -19.0), 7.0, Color("b8ff65", 0.46))
			for bite in range(3):
				draw_circle(body_rect.position + Vector2(9.0 + float(bite) * 10.0, 30.0), 3.0, Color(trim.r, trim.g, trim.b, 0.26))
		"cart_critic":
			draw_line(body_rect.position + Vector2(2.0, 34.0), body_rect.end - Vector2(2.0, 10.0), Color(ink.r, ink.g, ink.b, 0.22), 2.4)
			draw_circle(body_rect.position + Vector2(10.0, 38.0), 3.2, Color(ink.r, ink.g, ink.b, 0.28))
			draw_circle(body_rect.position + Vector2(30.0, 38.0), 3.2, Color(ink.r, ink.g, ink.b, 0.28))
		"gem_hunter":
			var gem := PackedVector2Array([head_center + Vector2(0.0, -27.0), head_center + Vector2(11.0, -15.0), head_center + Vector2(0.0, -5.0), head_center + Vector2(-11.0, -15.0)])
			draw_colored_polygon(gem, Color("57e3ff", 0.36))
		"spark_planner":
			PremiumCanvas.draw_star_sparkle(self, head_center + Vector2(17.0, -17.0), 8.0, Color("ff5fd2", 0.28 + progress * 0.16), ambient_phase, 4)
		"crate_runner":
			draw_rect(Rect2(body_rect.position.x + 6.0, body_rect.position.y + 12.0, 28.0, 20.0), Color(trim.r, trim.g, trim.b, 0.16))
			draw_rect(Rect2(body_rect.position.x + 6.0, body_rect.position.y + 12.0, 28.0, 20.0), Color(ink.r, ink.g, ink.b, 0.18), false, 1.2)
	for eye in [-1, 1]:
		draw_circle(head_center + Vector2(float(eye) * 6.0, -2.0), 2.1, Color(ink.r, ink.g, ink.b, 0.42))
	var mouth_y := head_center.y + 7.0
	if mood == "rushed":
		draw_line(Vector2(head_center.x - 7.0, mouth_y + 2.0), Vector2(head_center.x + 7.0, mouth_y - 1.0), Color(ink.r, ink.g, ink.b, 0.34), 2.0)
	elif mood == "combo" or fulfilled:
		draw_arc(Vector2(head_center.x, mouth_y - 2.0), 7.0, 0.12, PI - 0.12, 12, Color(ink.r, ink.g, ink.b, 0.34), 1.8)
	else:
		draw_line(Vector2(head_center.x - 6.0, mouth_y), Vector2(head_center.x + 6.0, mouth_y), Color(ink.r, ink.g, ink.b, 0.26), 1.8)
	_draw_customer_articulated_reaction(base, head_center, body_rect, archetype, mood, progress, fulfilled, tier_color, accent, trim, ink, bob)
	for mood_pip in range(3):
		var filled := progress >= float(mood_pip + 1) / 3.0 or fulfilled
		var pip_color := Color("b8ff65") if mood == "combo" else tier_color
		draw_circle(portrait_rect.position + Vector2(14.0 + float(mood_pip) * 14.0, portrait_rect.size.y - 10.0), 3.0, Color(pip_color.r, pip_color.g, pip_color.b, 0.36 if filled else 0.12))


func _draw_customer_articulated_reaction(base: Vector2, head_center: Vector2, body_rect: Rect2, archetype: String, mood: String, progress: float, fulfilled: bool, tier_color: Color, accent: Color, trim: Color, ink: Color, bob: float) -> void:
	var phase := ambient_phase * (3.8 if mood == "rushed" else 2.4) + base.x * 0.01
	var shoulder_left := body_rect.position + Vector2(3.0, 10.0)
	var shoulder_right := body_rect.position + Vector2(body_rect.size.x - 3.0, 10.0)
	var elbow_left := shoulder_left + Vector2(-16.0, 15.0 + sin(phase) * 4.0)
	var elbow_right := shoulder_right + Vector2(16.0, 15.0 - sin(phase) * 4.0)
	var hand_left := elbow_left + Vector2(-10.0, 15.0)
	var hand_right := elbow_right + Vector2(10.0, 15.0)
	if mood == "rushed":
		elbow_left = shoulder_left + Vector2(-22.0, -3.0)
		elbow_right = shoulder_right + Vector2(24.0, 2.0)
		hand_left = elbow_left + Vector2(-18.0, -8.0)
		hand_right = elbow_right + Vector2(20.0, -5.0)
	elif mood == "combo" or fulfilled:
		elbow_left = shoulder_left + Vector2(-17.0, -18.0)
		elbow_right = shoulder_right + Vector2(17.0, -18.0)
		hand_left = elbow_left + Vector2(-8.0, -18.0)
		hand_right = elbow_right + Vector2(8.0, -18.0)
	elif mood == "premium":
		elbow_right = shoulder_right + Vector2(22.0, -4.0)
		hand_right = elbow_right + Vector2(16.0, -10.0)
	elif mood == "restock":
		elbow_left = shoulder_left + Vector2(-18.0, 22.0)
		elbow_right = shoulder_right + Vector2(18.0, 22.0)
		hand_left = base + Vector2(-24.0, 30.0 + bob)
		hand_right = base + Vector2(24.0, 30.0 + bob)
	_draw_customer_jointed_limb(shoulder_left, elbow_left, hand_left, tier_color, trim, ink)
	_draw_customer_jointed_limb(shoulder_right, elbow_right, hand_right, tier_color.lightened(0.08), accent, ink)
	if mood == "premium" or archetype in ["gem_hunter", "spark_planner"]:
		var inspect_center := hand_right + Vector2(7.0, -7.0)
		draw_circle(inspect_center, 8.0 + progress * 3.0, Color(trim.r, trim.g, trim.b, 0.40))
		draw_arc(inspect_center, 11.0, phase, phase + PI * 1.35, 16, Color(1.0, 1.0, 1.0, 0.34), 2.0)
		draw_line(inspect_center + Vector2(6.0, 7.0), inspect_center + Vector2(15.0, 17.0), Color(ink.r, ink.g, ink.b, 0.32), 3.0)
	elif mood == "restock" or archetype == "crate_runner":
		var crate_rect := Rect2(base.x - 24.0, base.y + 17.0 + bob, 48.0, 24.0)
		draw_rect(crate_rect, Color(tier_color.r, tier_color.g, tier_color.b, 0.30))
		draw_rect(crate_rect, Color(ink.r, ink.g, ink.b, 0.26), false, 1.6)
		draw_line(crate_rect.position, crate_rect.end, Color(trim.r, trim.g, trim.b, 0.22), 1.4)
	elif mood == "combo" or fulfilled:
		PremiumCanvas.draw_star_sparkle(self, hand_left + Vector2(-4.0, -8.0), 7.0, Color("b8ff65", 0.36), phase, 4)
		PremiumCanvas.draw_star_sparkle(self, hand_right + Vector2(4.0, -8.0), 7.0, Color("ffc857", 0.36), -phase, 4)
	else:
		var token_rect := Rect2(hand_left.x - 8.0, hand_left.y - 6.0, 16.0, 12.0)
		draw_rect(token_rect, Color(1.0, 1.0, 1.0, 0.32))
		draw_rect(token_rect, Color(accent.r, accent.g, accent.b, 0.30), false, 1.2)
	var brow_tilt := -3.0 if mood == "rushed" else (2.0 if mood == "combo" or fulfilled else 0.0)
	draw_line(head_center + Vector2(-10.0, -8.0 - brow_tilt), head_center + Vector2(-3.0, -8.0 + brow_tilt), Color(ink.r, ink.g, ink.b, 0.34), 1.8)
	draw_line(head_center + Vector2(3.0, -8.0 + brow_tilt), head_center + Vector2(10.0, -8.0 - brow_tilt), Color(ink.r, ink.g, ink.b, 0.34), 1.8)


func _draw_customer_jointed_limb(start: Vector2, joint: Vector2, end: Vector2, limb_color: Color, joint_color: Color, ink: Color) -> void:
	draw_line(start, joint, Color(ink.r, ink.g, ink.b, 0.42), 7.0)
	draw_line(joint, end, Color(ink.r, ink.g, ink.b, 0.42), 7.0)
	draw_line(start, joint, Color(limb_color.r, limb_color.g, limb_color.b, 0.58), 4.0)
	draw_line(joint, end, Color(limb_color.r, limb_color.g, limb_color.b, 0.52), 4.0)
	draw_circle(joint, 3.4, Color(joint_color.r, joint_color.g, joint_color.b, 0.62))
	draw_circle(end, 4.2, Color(limb_color.lightened(0.14).r, limb_color.lightened(0.14).g, limb_color.lightened(0.14).b, 0.62))


func _customer_reaction_vignette_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "patient_picker",
			"district_id": 1,
			"goal_type": "target_item",
			"actor_count": 4,
			"bubble_count": 3,
			"spotlight_count": 4,
			"badge_count": 3,
			"reaction_nodes": MIN_CUSTOMER_REACTION_VIGNETTE_NODES,
			"rush_focus": false,
			"premium_focus": false,
			"combo_focus": false,
			"restock_focus": false,
			"district_focus": false,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var stage_position := _wrap_index(stage_id - 1, DISTRICT_MISSION_COUNT) + 1
	var goal_type := str(stage.get("goal_type", "target_item"))
	var target_tier := int(stage.get("goal_item_tier", goal_tier))
	var rush_target := int(stage.get("rush_orders", 0))
	var restoration := float(_district_clear_count(district_id)) / float(DISTRICT_MISSION_COUNT)
	if restoration <= 0.0:
		restoration = maxf(restoration, float(stage_position - 1) / float(DISTRICT_MISSION_COUNT))
	var family := _customer_reaction_vignette_family(stage_position, goal_type, rush_target, target_tier, district_id, restoration)
	var rush_focus := goal_type == "rush_order" or rush_target > 0 or family == "rush_stack"
	var premium_focus := goal_type == "economy_push" or target_tier >= 7 or family == "premium_inspector"
	var combo_focus := goal_type == "move_limit" or stage_position % 5 == 0 or family == "combo_cheer"
	var restock_focus := goal_type == "locked_slots" or family == "restock_wave"
	var district_focus := restoration > 0.45 or district_id >= 7 or family == "district_fanfare"
	var intensity := clampi(1 + district_id % 4 + int(ceil(float(target_tier) / 3.0)) + (1 if rush_focus else 0) + (1 if combo_focus else 0), 1, 9)
	var actor_count := clampi(3 + district_id % 3 + (2 if rush_focus else 0) + (1 if district_focus else 0), 3, 8)
	var bubble_count := clampi(2 + actor_count + (1 if premium_focus else 0) + (1 if restock_focus else 0), 3, 10)
	var spotlight_count := clampi(3 + intensity + (1 if combo_focus else 0), 3, 10)
	var badge_count := clampi(2 + district_id % 4 + (1 if premium_focus else 0) + (1 if district_focus else 0), 2, 8)
	var reaction_nodes := actor_count * 2 + bubble_count + spotlight_count + badge_count
	var atlas_seed := _wrap_index(stage_id * 41 + district_id * 19 + target_tier * 13 + abs(goal_type.hash()), 180)
	return {
		"family": family,
		"district_id": district_id,
		"stage_position": stage_position,
		"goal_type": goal_type,
		"target_tier": target_tier,
		"actor_count": actor_count,
		"bubble_count": bubble_count,
		"spotlight_count": spotlight_count,
		"badge_count": badge_count,
		"reaction_nodes": reaction_nodes,
		"rush_focus": rush_focus,
		"premium_focus": premium_focus,
		"combo_focus": combo_focus,
		"restock_focus": restock_focus,
		"district_focus": district_focus,
		"restoration": restoration,
		"atlas_seed": atlas_seed,
		"intensity": intensity,
	}


func _customer_reaction_vignette_family(stage_position: int, goal_type: String, rush_target: int, target_tier: int, district_id: int, restoration: float) -> String:
	var showcase_family_by_position := {
		1: "patient_picker",
		4: "rush_stack",
		7: "combo_cheer",
		10: "premium_inspector",
		13: "restock_wave",
		16: "district_fanfare",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if goal_type == "rush_order" or rush_target > 0:
		return "rush_stack"
	if goal_type == "locked_slots":
		return "restock_wave"
	if goal_type == "economy_push" or target_tier >= 7:
		return "premium_inspector"
	if goal_type == "move_limit" or stage_position % 5 == 0:
		return "combo_cheer"
	if restoration > 0.50 or district_id >= 7:
		return "district_fanfare"
	return str(CUSTOMER_REACTION_VIGNETTE_FAMILIES[_wrap_index(stage_position + district_id + target_tier, CUSTOMER_REACTION_VIGNETTE_FAMILIES.size())])


func _customer_reaction_vignette_color(family: String, accent: Color, trim: Color, tier_color: Color) -> Color:
	match family:
		"rush_stack":
			return Color("ff6b57").lerp(trim, 0.18)
		"combo_cheer":
			return Color("b8ff65").lerp(accent, 0.20)
		"premium_inspector":
			return Color("ffc857").lerp(tier_color, 0.20)
		"restock_wave":
			return Color("57e3ff").lerp(trim, 0.18)
		"district_fanfare":
			return trim.lerp(Color("ff5fd2"), 0.20)
		_:
			return accent.lerp(tier_color, 0.12)


func _draw_customer_reaction_vignette_layer(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var profile := _customer_reaction_vignette_profile(stage)
	var family := str(profile.get("family", "patient_picker"))
	var actor_count: int = clampi(int(profile.get("actor_count", 4)), 3, 8)
	var bubble_count: int = clampi(int(profile.get("bubble_count", 3)), 3, 10)
	var spotlight_count: int = clampi(int(profile.get("spotlight_count", 4)), 3, 10)
	var badge_count: int = clampi(int(profile.get("badge_count", 3)), 2, 8)
	var atlas_seed: int = int(profile.get("atlas_seed", 0))
	var target_tier: int = int(profile.get("target_tier", goal_tier))
	var primary := _customer_reaction_vignette_color(family, accent, trim, _tier_color(target_tier))
	var scene_rect := Rect2(68.0, 270.0, 944.0, 162.0)
	draw_rect(Rect2(scene_rect.position + Vector2(7.0, 9.0), scene_rect.size), Color(0.0, 0.0, 0.0, 0.08))
	draw_rect(scene_rect, Color(panel.r, panel.g, panel.b, 0.38))
	draw_rect(scene_rect, Color(primary.r, primary.g, primary.b, 0.20), false, 2.5)
	PremiumCanvas.draw_gloss_sweep(self, scene_rect, Color(1.0, 1.0, 1.0, 0.045), ambient_phase * 0.62, 260.0)
	PremiumCanvas.draw_radial_glow(self, scene_rect.get_center(), 250.0, Color(primary.r, primary.g, primary.b, 0.050 + float(profile.get("intensity", 1)) * 0.006), 6)
	for spotlight in range(spotlight_count):
		var ratio := float(spotlight) / maxf(float(spotlight_count - 1), 1.0)
		var x := lerpf(scene_rect.position.x + 34.0, scene_rect.end.x - 34.0, ratio)
		var y := scene_rect.position.y + 18.0 + sin(ambient_phase * 1.4 + float(spotlight)) * 5.0
		var spotlight_color := primary if spotlight % 2 == 0 else trim
		draw_line(Vector2(x, y), Vector2(x + sin(ambient_phase + spotlight) * 18.0, scene_rect.end.y - 18.0), Color(spotlight_color.r, spotlight_color.g, spotlight_color.b, 0.060 + ratio * 0.045), 2.0)
		if family == "combo_cheer" or spotlight % 3 == 0:
			PremiumCanvas.draw_star_sparkle(self, Vector2(x, y + 14.0), 6.0 + float(spotlight % 3) * 2.0, Color(spotlight_color.r, spotlight_color.g, spotlight_color.b, 0.20), ambient_phase + spotlight, 4)
	for actor in range(actor_count):
		var ratio := float(actor) / maxf(float(actor_count - 1), 1.0)
		var base := scene_rect.position + Vector2(60.0 + ratio * (scene_rect.size.x - 120.0), 112.0)
		var customer_profile := _customer_order_profile(stage, actor % 5)
		var bob := sin(ambient_phase * 2.2 + float(actor) * 0.76) * (2.0 + float(actor % 3))
		_draw_customer_avatar(base, customer_profile, accent, trim, ink, panel, bob)
		if actor < bubble_count:
			var tier: int = int(customer_profile.get("tier", 1))
			var tier_color := _tier_color(tier)
			var bubble := Rect2(base.x + 24.0, base.y - 78.0 + bob, 74.0, 50.0)
			draw_rect(Rect2(bubble.position + Vector2(4.0, 5.0), bubble.size), Color(0.0, 0.0, 0.0, 0.08))
			draw_rect(bubble, Color(1.0, 1.0, 1.0, 0.34))
			draw_rect(bubble, Color(primary.r, primary.g, primary.b, 0.22), false, 1.8)
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_merge_item_atlas_cell(tier, actor + 17),
				Rect2(bubble.position.x + 8.0, bubble.position.y + 7.0, 32.0, 32.0),
				Color(1.0, 1.0, 1.0, 0.32)
			)
			for pip in range(3):
				var pip_color := primary if pip % 2 == 0 else tier_color
				draw_circle(bubble.position + Vector2(48.0 + float(pip) * 8.0, 35.0), 2.4 + float((actor + pip) % 2), Color(pip_color.r, pip_color.g, pip_color.b, 0.32))
	for badge in range(badge_count):
		var ratio := float(badge + 1) / float(badge_count + 1)
		var badge_center := scene_rect.position + Vector2(28.0 + ratio * (scene_rect.size.x - 56.0), 24.0 + sin(ambient_phase + badge) * 5.0)
		var size := 24.0 + float(badge % 3) * 3.0
		match family:
			"rush_stack":
				draw_rect(Rect2(badge_center.x - size * 0.65, badge_center.y - size * 0.35, size * 1.3, size * 0.7), Color("ff6b57", 0.16))
				draw_line(badge_center + Vector2(-size * 0.55, -size * 0.18), badge_center + Vector2(size * 0.55, size * 0.22), Color(trim.r, trim.g, trim.b, 0.20), 2.0)
			"premium_inspector":
				PremiumCanvas.draw_premium_coin(self, badge_center, size * 0.34, Color("ffc857", 0.52), Color(1.0, 1.0, 1.0, 0.34), ambient_phase + badge)
				draw_arc(badge_center + Vector2(size * 0.36, -size * 0.08), size * 0.22, 0.0, TAU, 16, Color(primary.r, primary.g, primary.b, 0.22), 1.7)
			"restock_wave":
				draw_rect(Rect2(badge_center.x - size * 0.38, badge_center.y - size * 0.32, size * 0.76, size * 0.64), Color(primary.r, primary.g, primary.b, 0.16))
				draw_line(badge_center + Vector2(-size * 0.34, 0.0), badge_center + Vector2(size * 0.34, 0.0), Color(ink.r, ink.g, ink.b, 0.14), 1.7)
			"district_fanfare":
				draw_line(badge_center + Vector2(0.0, -size * 0.36), badge_center + Vector2(0.0, size * 0.36), Color(primary.r, primary.g, primary.b, 0.22), 2.0)
				draw_rect(Rect2(badge_center.x, badge_center.y - size * 0.34, size * 0.52, size * 0.28), Color(trim.r, trim.g, trim.b, 0.20))
			"combo_cheer":
				PremiumCanvas.draw_star_sparkle(self, badge_center, size * 0.26, Color(primary.r, primary.g, primary.b, 0.30), ambient_phase + badge, 5)
			_:
				draw_circle(badge_center, size * 0.28, Color(primary.r, primary.g, primary.b, 0.20))
		if production_atlas != null and badge % 2 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(atlas_seed + badge * 13, 180),
				Rect2(badge_center.x - size * 0.30, badge_center.y - size * 0.30, size * 0.60, size * 0.60),
				Color(1.0, 1.0, 1.0, 0.22)
			)


func _district_delivery_parade_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "checkout_runner",
			"district_id": 1,
			"goal_type": "target_item",
			"target_tier": 2,
			"courier_count": 4,
			"package_count": 6,
			"route_node_count": MIN_DISTRICT_DELIVERY_PARADE_NODES,
			"sign_count": 3,
			"sparkle_count": 4,
			"parade_nodes": MIN_DISTRICT_DELIVERY_PARADE_NODES + 25,
			"rush_focus": false,
			"premium_focus": false,
			"restock_focus": false,
			"reward_focus": false,
			"checkout_focus": true,
			"atlas_seed": 0,
			"intensity": 1,
			"progress": 0.0,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var stage_position := _wrap_index(stage_id - 1, DISTRICT_MISSION_COUNT) + 1
	var goal_type := str(stage.get("goal_type", "target_item"))
	var target_tier: int = clampi(int(stage.get("goal_item_tier", goal_tier)), 2, 8)
	var rush_target := int(stage.get("rush_orders", 0))
	var restoration := _storefront_restoration_progress(stage)
	if board.is_empty():
		restoration = maxf(restoration, float(stage_position - 1) / float(DISTRICT_MISSION_COUNT))
	var family := _district_delivery_parade_family(stage_position, goal_type, rush_target, target_tier, district_id, restoration)
	var progress := _goal_card_progress(goal_type, 2, stage)
	var rush_focus := goal_type == "rush_order" or rush_target > 0 or family == "scooter_drop"
	var premium_focus := goal_type == "economy_push" or target_tier >= 7 or family == "gem_guard"
	var restock_focus := goal_type == "locked_slots" or family == "restock_loader"
	var reward_focus := restoration > 0.42 or district_id >= 7 or family == "district_float"
	var checkout_focus := goal_type == "target_item" or family == "checkout_runner"
	var intensity := clampi(2 + district_id % 4 + int(ceil(float(target_tier) / 2.0)) + (1 if rush_focus else 0) + (1 if reward_focus else 0), 2, 10)
	var courier_count := clampi(3 + district_id % 3 + int(round(progress * 3.0)) + (2 if rush_focus else 0) + (1 if reward_focus else 0), 3, 9)
	var package_count := clampi(5 + target_tier + stage_position % 6 + (3 if rush_focus else 0) + (2 if restock_focus else 0), 6, 22)
	var route_node_count := clampi(MIN_DISTRICT_DELIVERY_PARADE_NODES + district_id % 4 + target_tier + (2 if reward_focus else 0), MIN_DISTRICT_DELIVERY_PARADE_NODES, 24)
	var sign_count := clampi(2 + district_id % 4 + (1 if premium_focus else 0) + (1 if restock_focus else 0), 2, 8)
	var sparkle_count := clampi(3 + intensity + (2 if reward_focus else 0) + (2 if combo_streak > 0 else 0), 3, 14)
	var atlas_seed := _wrap_index(stage_id * 43 + district_id * 29 + target_tier * 17 + abs(goal_type.hash()), 180)
	return {
		"family": family,
		"district_id": district_id,
		"stage_position": stage_position,
		"goal_type": goal_type,
		"target_tier": target_tier,
		"courier_count": courier_count,
		"package_count": package_count,
		"route_node_count": route_node_count,
		"sign_count": sign_count,
		"sparkle_count": sparkle_count,
		"parade_nodes": route_node_count + courier_count * 3 + package_count + sign_count + sparkle_count,
		"rush_focus": rush_focus,
		"premium_focus": premium_focus,
		"restock_focus": restock_focus,
		"reward_focus": reward_focus,
		"checkout_focus": checkout_focus,
		"restoration": restoration,
		"atlas_seed": atlas_seed,
		"intensity": intensity,
		"progress": progress,
	}


func _district_delivery_parade_family(stage_position: int, goal_type: String, rush_target: int, target_tier: int, district_id: int, restoration: float) -> String:
	var showcase_family_by_position := {
		1: "checkout_runner",
		4: "scooter_drop",
		7: "coupon_baton",
		10: "gem_guard",
		13: "restock_loader",
		16: "district_float",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if goal_type == "rush_order" or rush_target > 0:
		return "scooter_drop"
	if goal_type == "locked_slots":
		return "restock_loader"
	if goal_type == "economy_push" or target_tier >= 7:
		return "gem_guard"
	if goal_type == "move_limit" or stage_position % 5 == 0:
		return "coupon_baton"
	if restoration > 0.50 or district_id >= 7:
		return "district_float"
	return str(DISTRICT_DELIVERY_PARADE_FAMILIES[_wrap_index(stage_position + district_id * 2 + target_tier, DISTRICT_DELIVERY_PARADE_FAMILIES.size())])


func _district_delivery_parade_color(family: String, accent: Color, trim: Color, tier_color: Color) -> Color:
	match family:
		"scooter_drop":
			return Color("57e3ff").lerp(trim, 0.20)
		"coupon_baton":
			return trim.lerp(Color("ffc857"), 0.18)
		"gem_guard":
			return Color("ff5fd2").lerp(tier_color, 0.18)
		"restock_loader":
			return Color("b8ff65").lerp(trim, 0.20)
		"district_float":
			return Color("ffc857").lerp(accent, 0.18)
		_:
			return accent.lerp(tier_color, 0.12)


func _district_delivery_parade_route_position(profile: Dictionary, index: int, phase_offset: float = 0.0) -> Vector2:
	var node_count: int = maxi(1, int(profile.get("route_node_count", MIN_DISTRICT_DELIVERY_PARADE_NODES)))
	var family := str(profile.get("family", "checkout_runner"))
	var seed: int = int(profile.get("atlas_seed", 0))
	var ratio := fposmod(float(index) / maxf(float(node_count), 1.0) + phase_offset, 1.0)
	var center := Vector2(540.0, 930.0)
	if family == "gem_guard":
		var angle := ratio * TAU + float(seed % 7) * 0.11
		return center + Vector2(cos(angle) * 440.0, sin(angle) * 420.0)
	if family == "coupon_baton":
		return Vector2(124.0 + ratio * 832.0, 546.0 + sin(ratio * TAU * 3.0 + float(seed % 5)) * 350.0)
	if family == "restock_loader":
		var side := -1.0 if ratio < 0.5 else 1.0
		var local := fposmod(ratio * 2.0, 1.0)
		return Vector2(540.0 + side * (398.0 + sin(local * TAU + float(seed)) * 18.0), 560.0 + local * 722.0)
	if family == "district_float":
		var angle_float := ratio * TAU
		return center + Vector2(cos(angle_float) * (452.0 + sin(ambient_phase + ratio * 5.0) * 14.0), sin(angle_float) * (442.0 + cos(ambient_phase * 0.8 + ratio * 3.0) * 18.0))
	var rect := Rect2(62.0, 450.0, 956.0, 978.0)
	if ratio < 0.25:
		var top_ratio := ratio / 0.25
		return Vector2(lerpf(rect.position.x + 42.0, rect.end.x - 42.0, top_ratio), rect.position.y + 36.0 + sin(top_ratio * TAU + float(seed)) * 7.0)
	if ratio < 0.50:
		var right_ratio := (ratio - 0.25) / 0.25
		return Vector2(rect.end.x - 36.0 + sin(right_ratio * TAU + float(seed)) * 7.0, lerpf(rect.position.y + 46.0, rect.end.y - 46.0, right_ratio))
	if ratio < 0.75:
		var bottom_ratio := (ratio - 0.50) / 0.25
		return Vector2(lerpf(rect.end.x - 42.0, rect.position.x + 42.0, bottom_ratio), rect.end.y - 38.0 + sin(bottom_ratio * TAU + float(seed)) * 7.0)
	var left_ratio := (ratio - 0.75) / 0.25
	return Vector2(rect.position.x + 36.0 + sin(left_ratio * TAU + float(seed)) * 7.0, lerpf(rect.end.y - 46.0, rect.position.y + 46.0, left_ratio))


func _draw_district_delivery_parade_layer(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var profile := _district_delivery_parade_profile(stage)
	var family := str(profile.get("family", "checkout_runner"))
	var route_node_count: int = clampi(int(profile.get("route_node_count", MIN_DISTRICT_DELIVERY_PARADE_NODES)), MIN_DISTRICT_DELIVERY_PARADE_NODES, 24)
	var courier_count: int = clampi(int(profile.get("courier_count", 4)), 3, 9)
	var package_count: int = clampi(int(profile.get("package_count", 6)), 6, 22)
	var sign_count: int = clampi(int(profile.get("sign_count", 3)), 2, 8)
	var sparkle_count: int = clampi(int(profile.get("sparkle_count", 4)), 3, 14)
	var atlas_seed: int = int(profile.get("atlas_seed", 0))
	var target_tier: int = int(profile.get("target_tier", goal_tier))
	var progress: float = clampf(float(profile.get("progress", 0.0)), 0.0, 1.0)
	var primary := _district_delivery_parade_color(family, accent, trim, _tier_color(target_tier))
	var board_rect := Rect2(80.0, 470.0, 920.0, 920.0)
	draw_rect(Rect2(58.0, 448.0, 964.0, 978.0), Color(primary.r, primary.g, primary.b, 0.045 + progress * 0.030), false, 2.2)
	draw_rect(Rect2(72.0, 462.0, 936.0, 948.0), Color(ink.r, ink.g, ink.b, 0.035), false, 1.4)
	for lane in range(4):
		var lane_inset := 18.0 + float(lane) * 13.0
		var lane_color := primary if lane % 2 == 0 else trim
		draw_rect(board_rect.grow(lane_inset), Color(lane_color.r, lane_color.g, lane_color.b, 0.030 + float(lane) * 0.012), false, 1.3)
	var previous := _district_delivery_parade_route_position(profile, 0)
	for node in range(route_node_count):
		var node_pos := _district_delivery_parade_route_position(profile, node)
		if node > 0:
			draw_line(previous, node_pos, Color(primary.r, primary.g, primary.b, 0.105 + progress * 0.040), 2.1)
		var pulse := 0.5 + 0.5 * sin(ambient_phase * 1.8 + float(node) * 0.61)
		draw_circle(node_pos, 4.0 + pulse * 2.2, Color(primary.r, primary.g, primary.b, 0.13 + progress * 0.06))
		if node % 4 == 0:
			draw_circle(node_pos, 2.4, Color(1.0, 1.0, 1.0, 0.18))
		previous = node_pos
	for package in range(package_count):
		var pos := _district_delivery_parade_route_position(profile, package, 0.12 + float(package % 5) * 0.017)
		var size := 14.0 + float((atlas_seed + package * 7) % 8)
		var package_rect := Rect2(pos.x - size * 0.52, pos.y - size * 0.42, size * 1.04, size * 0.84)
		match family:
			"scooter_drop":
				draw_rect(package_rect, Color("57e3ff", 0.13 + progress * 0.08))
				draw_line(package_rect.position + Vector2(-size * 0.42, size * 0.2), package_rect.position + Vector2(-size * 1.02, size * 0.2), Color(primary.r, primary.g, primary.b, 0.14), 2.0)
			"coupon_baton":
				draw_rect(package_rect, Color(trim.r, trim.g, trim.b, 0.15 + progress * 0.08))
				draw_line(package_rect.position + Vector2(3.0, 4.0), package_rect.end - Vector2(4.0, 5.0), Color(ink.r, ink.g, ink.b, 0.13), 1.3)
			"gem_guard":
				var gem := PackedVector2Array([
					package_rect.get_center() + Vector2(0.0, -size * 0.52),
					package_rect.get_center() + Vector2(size * 0.50, -size * 0.04),
					package_rect.get_center() + Vector2(size * 0.24, size * 0.46),
					package_rect.get_center() + Vector2(-size * 0.24, size * 0.46),
					package_rect.get_center() + Vector2(-size * 0.50, -size * 0.04),
				])
				draw_colored_polygon(gem, Color(primary.r, primary.g, primary.b, 0.16 + progress * 0.08))
				for point in range(gem.size()):
					draw_line(gem[point], gem[(point + 1) % gem.size()], Color(trim.r, trim.g, trim.b, 0.16), 1.2)
			"restock_loader":
				draw_rect(package_rect, Color("b8ff65", 0.13 + progress * 0.08))
				draw_rect(package_rect, Color(ink.r, ink.g, ink.b, 0.12), false, 1.2)
				draw_line(package_rect.position + Vector2(2.0, package_rect.size.y * 0.50), package_rect.position + Vector2(package_rect.size.x - 2.0, package_rect.size.y * 0.50), Color(ink.r, ink.g, ink.b, 0.10), 1.1)
			"district_float":
				PremiumCanvas.draw_star_sparkle(self, package_rect.get_center(), size * 0.34, Color(primary.r, primary.g, primary.b, 0.20 + progress * 0.08), ambient_phase + package, 4)
				draw_circle(package_rect.get_center() + Vector2(0.0, size * 0.22), size * 0.24, Color(trim.r, trim.g, trim.b, 0.12))
			_:
				draw_rect(package_rect, Color(1.0, 1.0, 1.0, 0.16 + progress * 0.08))
				draw_rect(package_rect, Color(primary.r, primary.g, primary.b, 0.20), false, 1.3)
				draw_line(package_rect.position + Vector2(3.0, package_rect.size.y * 0.48), package_rect.position + Vector2(package_rect.size.x - 3.0, package_rect.size.y * 0.48), Color(ink.r, ink.g, ink.b, 0.12), 1.2)
	for courier in range(courier_count):
		var phase_offset := fposmod(ambient_phase * (0.018 + float(courier % 3) * 0.006) + float(courier) / maxf(float(courier_count), 1.0), 1.0)
		var courier_pos := _district_delivery_parade_route_position(profile, courier, phase_offset)
		_draw_district_delivery_courier(courier_pos, family, courier, profile, primary, accent, trim, ink, panel)
	for sign in range(sign_count):
		var sign_pos := _district_delivery_parade_route_position(profile, sign, 0.06 + float(sign) * 0.11)
		var sign_rect := Rect2(sign_pos.x - 25.0, sign_pos.y - 44.0, 50.0, 24.0)
		draw_rect(Rect2(sign_rect.position + Vector2(3.0, 4.0), sign_rect.size), Color(0.0, 0.0, 0.0, 0.08))
		draw_rect(sign_rect, Color(panel.r, panel.g, panel.b, 0.28))
		draw_rect(sign_rect, Color(primary.r, primary.g, primary.b, 0.18 + progress * 0.06), false, 1.4)
		draw_line(sign_rect.position + Vector2(8.0, 9.0), sign_rect.position + Vector2(38.0, 9.0), Color(ink.r, ink.g, ink.b, 0.11), 1.4)
		if production_atlas != null and sign % 2 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(atlas_seed + sign * 17, 180),
				Rect2(sign_rect.position.x + 15.0, sign_rect.position.y - 20.0, 24.0, 24.0),
				Color(1.0, 1.0, 1.0, 0.20)
			)
	for sparkle in range(sparkle_count):
		var sparkle_pos := _district_delivery_parade_route_position(profile, sparkle, 0.025 + float(sparkle) * 0.073)
		var sparkle_color := trim if sparkle % 2 == 0 else primary
		PremiumCanvas.draw_star_sparkle(self, sparkle_pos + Vector2(0.0, -24.0 + sin(ambient_phase + sparkle) * 9.0), 5.0 + float(sparkle % 4), Color(sparkle_color.r, sparkle_color.g, sparkle_color.b, 0.15 + progress * 0.08), ambient_phase + sparkle, 4)


func _draw_district_delivery_courier(position: Vector2, family: String, courier_index: int, profile: Dictionary, primary: Color, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 10)
	var atlas_seed: int = int(profile.get("atlas_seed", 0))
	var size := 17.0 + float((courier_index + intensity) % 5) * 2.0
	var bob := sin(ambient_phase * 2.4 + float(courier_index) * 0.9) * 3.0
	var base := position + Vector2(0.0, bob)
	PremiumCanvas.draw_shadow(self, base + Vector2(0.0, size * 0.84), Vector2(size * 1.55, size * 0.42), 0.11)
	match family:
		"scooter_drop":
			var body := Rect2(base.x - size * 0.88, base.y - size * 0.36, size * 1.60, size * 0.70)
			draw_rect(body, Color(primary.r, primary.g, primary.b, 0.30))
			draw_circle(body.position + Vector2(size * 0.26, body.size.y + 2.0), size * 0.18, Color(ink.r, ink.g, ink.b, 0.20))
			draw_circle(body.position + Vector2(size * 1.24, body.size.y + 2.0), size * 0.18, Color(ink.r, ink.g, ink.b, 0.20))
			draw_line(base + Vector2(-size * 1.10, -size * 0.05), base + Vector2(-size * 1.82, -size * 0.05), Color(trim.r, trim.g, trim.b, 0.16), 2.0)
		"coupon_baton":
			var tag := Rect2(base.x - size * 0.70, base.y - size * 0.36, size * 1.40, size * 0.72)
			draw_rect(tag, Color(trim.r, trim.g, trim.b, 0.25))
			draw_rect(tag, Color(ink.r, ink.g, ink.b, 0.16), false, 1.4)
			draw_line(tag.position + Vector2(4.0, 5.0), tag.end - Vector2(4.0, 5.0), Color(accent.r, accent.g, accent.b, 0.20), 1.5)
			draw_circle(base + Vector2(size * 0.54, -size * 0.30), size * 0.13, Color(1.0, 1.0, 1.0, 0.22))
		"gem_guard":
			var shield := PackedVector2Array([
				base + Vector2(0.0, -size * 0.72),
				base + Vector2(size * 0.62, -size * 0.22),
				base + Vector2(size * 0.34, size * 0.64),
				base + Vector2(-size * 0.34, size * 0.64),
				base + Vector2(-size * 0.62, -size * 0.22),
			])
			draw_colored_polygon(shield, Color(primary.r, primary.g, primary.b, 0.23))
			for point in range(shield.size()):
				draw_line(shield[point], shield[(point + 1) % shield.size()], Color(trim.r, trim.g, trim.b, 0.22), 1.6)
			draw_circle(base, size * 0.18, Color(1.0, 1.0, 1.0, 0.20))
		"restock_loader":
			var cart := Rect2(base.x - size * 0.82, base.y - size * 0.40, size * 1.64, size * 0.80)
			draw_rect(cart, Color(primary.r, primary.g, primary.b, 0.22))
			draw_rect(cart, Color(ink.r, ink.g, ink.b, 0.16), false, 1.4)
			for stack in range(2):
				draw_rect(Rect2(cart.position.x + 5.0 + float(stack) * size * 0.62, cart.position.y - size * 0.36, size * 0.48, size * 0.34), Color("b8ff65", 0.18))
			draw_line(cart.position + Vector2(cart.size.x, cart.size.y * 0.48), cart.position + Vector2(cart.size.x + size * 0.62, cart.size.y * 0.48), Color(ink.r, ink.g, ink.b, 0.16), 2.0)
		"district_float":
			draw_circle(base + Vector2(0.0, -size * 0.54), size * 0.46, Color(primary.r, primary.g, primary.b, 0.18))
			draw_line(base + Vector2(0.0, -size * 0.08), base + Vector2(0.0, size * 0.74), Color(ink.r, ink.g, ink.b, 0.16), 1.6)
			draw_rect(Rect2(base.x, base.y - size * 0.92, size * 0.62, size * 0.30), Color(trim.r, trim.g, trim.b, 0.20))
			PremiumCanvas.draw_star_sparkle(self, base + Vector2(size * 0.42, -size * 0.60), size * 0.22, Color(1.0, 1.0, 1.0, 0.18), ambient_phase + courier_index, 4)
		_:
			draw_circle(base + Vector2(0.0, -size * 0.58), size * 0.30, Color(1.0, 1.0, 1.0, 0.20))
			draw_rect(Rect2(base.x - size * 0.38, base.y - size * 0.26, size * 0.76, size * 0.68), Color(primary.r, primary.g, primary.b, 0.24))
			draw_rect(Rect2(base.x + size * 0.34, base.y - size * 0.12, size * 0.46, size * 0.34), Color(1.0, 1.0, 1.0, 0.18))
			draw_line(base + Vector2(-size * 0.42, size * 0.50), base + Vector2(-size * 0.68, size * 0.90), Color(ink.r, ink.g, ink.b, 0.16), 1.6)
			draw_line(base + Vector2(size * 0.42, size * 0.50), base + Vector2(size * 0.68, size * 0.90), Color(ink.r, ink.g, ink.b, 0.16), 1.6)
	if production_atlas != null and courier_index % 2 == 0:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_wrap_index(atlas_seed + courier_index * 19, 180),
			Rect2(base.x - size * 0.34, base.y - size * 1.02, size * 0.68, size * 0.68),
			Color(1.0, 1.0, 1.0, 0.22)
		)
		var badge_color := Color(panel.r, panel.g, panel.b, 0.18)
		draw_circle(base + Vector2(size * 0.38, -size * 0.72), size * 0.16, badge_color)


func _draw_district_event_megabooth_layer(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var profile := _district_event_megabooth_profile(stage)
	var family := str(profile.get("family", "coupon_popup_stage"))
	var booth_count: int = clampi(int(profile.get("booth_count", 3)), 3, 9)
	var sign_count: int = clampi(int(profile.get("sign_count", 4)), 4, 11)
	var shopper_count: int = clampi(int(profile.get("shopper_count", 8)), 8, 32)
	var spotlight_count: int = clampi(int(profile.get("spotlight_count", 3)), 2, 10)
	var item_badge_count: int = clampi(int(profile.get("item_badge_count", 4)), 4, 13)
	var atlas_seed: int = int(profile.get("atlas_seed", 0))
	var target_tier: int = int(profile.get("target_tier", goal_tier))
	var progress: float = clampf(float(profile.get("progress", 0.0)), 0.0, 1.0)
	var primary := _district_event_megabooth_color(family, accent, trim, _tier_color(target_tier))
	var board_rect := Rect2(80.0, 470.0, 920.0, 920.0)
	var event_rect := Rect2(44.0, 392.0, 992.0, 1064.0)
	PremiumCanvas.draw_radial_glow(self, Vector2(540.0, 930.0), 520.0, Color(primary.r, primary.g, primary.b, 0.040 + progress * 0.035), 6)
	draw_rect(event_rect, Color(primary.r, primary.g, primary.b, 0.035), false, 2.2)
	draw_rect(board_rect.grow(32.0), Color(ink.r, ink.g, ink.b, 0.030), false, 1.5)
	for ring in range(3):
		draw_rect(board_rect.grow(52.0 + float(ring) * 18.0), Color(primary.r, primary.g, primary.b, 0.018 + float(ring) * 0.009), false, 1.2)
	for spotlight in range(spotlight_count):
		var ratio := float(spotlight + 1) / float(spotlight_count + 1)
		var top := Vector2(lerpf(106.0, 974.0, ratio), 400.0 + sin(ambient_phase + spotlight) * 8.0)
		var target := Vector2(lerpf(178.0, 902.0, 1.0 - ratio), 690.0 + float(spotlight % 4) * 128.0)
		var spot_color := primary if spotlight % 2 == 0 else trim
		draw_line(top, target, Color(spot_color.r, spot_color.g, spot_color.b, 0.055 + progress * 0.040), 3.0)
		PremiumCanvas.draw_star_sparkle(self, top + Vector2(0.0, -10.0), 7.0 + float(spotlight % 4), Color(spot_color.r, spot_color.g, spot_color.b, 0.22), ambient_phase + spotlight, 5)
	for booth in range(booth_count):
		var ratio := float(booth) / maxf(float(booth_count - 1), 1.0)
		var anchor := Vector2.ZERO
		var size := Vector2(112.0 + float((atlas_seed + booth * 11) % 36), 62.0 + float(booth % 3) * 12.0)
		if booth % 4 == 0:
			anchor = Vector2(112.0 + ratio * 840.0, 414.0 + sin(ambient_phase + booth) * 5.0)
		elif booth % 4 == 1:
			anchor = Vector2(50.0 + sin(ambient_phase + booth) * 4.0, 548.0 + ratio * 766.0)
			size = Vector2(92.0, 74.0)
		elif booth % 4 == 2:
			anchor = Vector2(938.0 + sin(ambient_phase + booth) * 4.0, 548.0 + ratio * 766.0)
			size = Vector2(92.0, 74.0)
		else:
			anchor = Vector2(130.0 + ratio * 820.0, 1392.0 + sin(ambient_phase + booth) * 6.0)
		var booth_rect := Rect2(anchor.x - size.x * 0.5, anchor.y - size.y * 0.5, size.x, size.y)
		draw_rect(Rect2(booth_rect.position + Vector2(5.0, 7.0), booth_rect.size), Color(0.0, 0.0, 0.0, 0.075))
		match family:
			"rush_flash_queue":
				draw_rect(booth_rect, Color("ff6b57", 0.11 + progress * 0.07))
				draw_rect(booth_rect, Color(primary.r, primary.g, primary.b, 0.24), false, 1.8)
				for stripe in range(3):
					var stripe_y := booth_rect.position.y + 12.0 + float(stripe) * 15.0
					draw_line(Vector2(booth_rect.position.x + 8.0, stripe_y), Vector2(booth_rect.end.x - 8.0, stripe_y + sin(ambient_phase + stripe) * 4.0), Color(trim.r, trim.g, trim.b, 0.16), 2.0)
			"premium_case_auction":
				draw_rect(booth_rect, Color(panel.r, panel.g, panel.b, 0.28))
				draw_rect(booth_rect, Color("ff5fd2", 0.22), false, 2.0)
				PremiumCanvas.draw_gloss_sweep(self, booth_rect, Color(1.0, 1.0, 1.0, 0.08), ambient_phase + booth, 64.0)
				PremiumCanvas.draw_premium_coin(self, booth_rect.get_center() + Vector2(0.0, -8.0), 9.0, Color("ffc857", 0.55), Color(1.0, 1.0, 1.0, 0.42), ambient_phase + booth)
			"restock_crate_fair":
				draw_rect(booth_rect, Color("b8ff65", 0.10 + progress * 0.06))
				draw_rect(booth_rect, Color(primary.r, primary.g, primary.b, 0.22), false, 1.8)
				for crate in range(3):
					var crate_rect := Rect2(booth_rect.position.x + 12.0 + float(crate) * 26.0, booth_rect.end.y - 26.0, 20.0, 18.0)
					draw_rect(crate_rect, Color(primary.r, primary.g, primary.b, 0.20))
					draw_rect(crate_rect, Color(ink.r, ink.g, ink.b, 0.12), false, 1.1)
			"combo_tasting_table":
				draw_rect(booth_rect, Color("ffc857", 0.11 + progress * 0.06))
				draw_rect(booth_rect, Color(primary.r, primary.g, primary.b, 0.22), false, 1.8)
				for sample in range(4):
					var sample_center := booth_rect.position + Vector2(18.0 + float(sample) * (booth_rect.size.x - 36.0) / 3.0, booth_rect.size.y * 0.52)
					PremiumCanvas.draw_merge_item_icon(self, sample_center, 9.0 + float(sample % 2) * 2.0, Color(primary.r, primary.g, primary.b, 0.30), trim, ink, clampi(target_tier - 1 + sample % 3, 1, 8), ambient_phase + sample)
			"district_billboard_festival":
				PremiumCanvas.draw_holo_billboard(self, booth_rect, Color(panel.r, panel.g, panel.b, 0.26), primary, trim, ambient_phase + booth, 3)
				draw_line(booth_rect.position + Vector2(12.0, booth_rect.size.y * 0.42), booth_rect.end - Vector2(12.0, booth_rect.size.y * 0.58), Color(primary.r, primary.g, primary.b, 0.18), 2.5)
				PremiumCanvas.draw_marquee_lights(self, booth_rect.grow(-5.0), Color(trim.r, trim.g, trim.b, 0.15), ambient_phase + booth, 7, 2.0)
			_:
				draw_rect(booth_rect, Color(trim.r, trim.g, trim.b, 0.11 + progress * 0.06))
				draw_rect(booth_rect, Color(primary.r, primary.g, primary.b, 0.22), false, 1.8)
				for coupon in range(3):
					var coupon_rect := Rect2(booth_rect.position.x + 12.0 + float(coupon) * 28.0, booth_rect.position.y + 14.0 + sin(ambient_phase + coupon) * 3.0, 24.0, 18.0)
					draw_rect(coupon_rect, Color(1.0, 1.0, 1.0, 0.18))
					draw_line(coupon_rect.position + Vector2(4.0, 8.0), coupon_rect.end - Vector2(4.0, 8.0), Color(ink.r, ink.g, ink.b, 0.10), 1.1)
		if production_atlas != null and booth % 2 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(atlas_seed + booth * 23, 180),
				Rect2(booth_rect.get_center().x - 18.0, booth_rect.position.y - 22.0, 36.0, 36.0),
				Color(1.0, 1.0, 1.0, 0.20)
			)
	for shopper in range(shopper_count):
		var ratio := float(shopper) / maxf(float(shopper_count - 1), 1.0)
		var side := shopper % 4
		var pos := Vector2.ZERO
		if side == 0:
			pos = Vector2(126.0 + ratio * 820.0, 458.0 + sin(ambient_phase * 1.7 + shopper) * 5.0)
		elif side == 1:
			pos = Vector2(64.0 + sin(ambient_phase + shopper) * 4.0, 520.0 + ratio * 850.0)
		elif side == 2:
			pos = Vector2(1014.0 + sin(ambient_phase + shopper) * 4.0, 520.0 + ratio * 850.0)
		else:
			pos = Vector2(126.0 + ratio * 820.0, 1420.0 + sin(ambient_phase * 1.4 + shopper) * 5.0)
		var shopper_color := primary if shopper % 3 != 0 else trim
		draw_circle(pos + Vector2(0.0, -8.0), 4.0, Color(shopper_color.r, shopper_color.g, shopper_color.b, 0.16))
		draw_rect(Rect2(pos.x - 3.6, pos.y - 4.0, 7.2, 13.0), Color(shopper_color.r, shopper_color.g, shopper_color.b, 0.10))
		if family == "rush_flash_queue" and shopper % 5 == 0:
			draw_line(pos + Vector2(-10.0, 8.0), pos + Vector2(12.0, 8.0), Color("ff6b57", 0.12), 2.0)
	for sign in range(sign_count):
		var ratio := float(sign + 1) / float(sign_count + 1)
		var sign_rect := Rect2(124.0 + ratio * 768.0, 382.0 + sin(ambient_phase + sign) * 5.0, 74.0, 28.0)
		if sign % 3 == 1:
			sign_rect.position = Vector2(28.0, 560.0 + ratio * 742.0)
		elif sign % 3 == 2:
			sign_rect.position = Vector2(978.0, 560.0 + ratio * 742.0)
		draw_rect(Rect2(sign_rect.position + Vector2(3.0, 4.0), sign_rect.size), Color(0.0, 0.0, 0.0, 0.07))
		draw_rect(sign_rect, Color(panel.r, panel.g, panel.b, 0.28))
		draw_rect(sign_rect, Color(primary.r, primary.g, primary.b, 0.18), false, 1.4)
		draw_line(sign_rect.position + Vector2(8.0, sign_rect.size.y * 0.45), sign_rect.position + Vector2(sign_rect.size.x - 8.0, sign_rect.size.y * 0.45), Color(primary.r, primary.g, primary.b, 0.13), 1.8)
		if bool(profile.get("coupon_focus", false)) or family == "coupon_popup_stage":
			draw_line(sign_rect.position + Vector2(8.0, sign_rect.size.y - 8.0), sign_rect.end - Vector2(8.0, 8.0), Color(trim.r, trim.g, trim.b, 0.12), 1.5)
	for badge in range(item_badge_count):
		var angle := float(badge) / maxf(float(item_badge_count), 1.0) * TAU + ambient_phase * 0.08
		var radius := 470.0 + sin(ambient_phase + badge) * 10.0
		var center := Vector2(540.0, 930.0) + Vector2(cos(angle) * radius, sin(angle) * 444.0)
		var tier := clampi(1 + _wrap_index(target_tier + badge, 8), 1, 8)
		var tier_color := _tier_color(tier)
		PremiumCanvas.draw_merge_item_icon(self, center, 12.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.26), trim, ink, tier, ambient_phase + badge)
		if badge % 3 == 0:
			PremiumCanvas.draw_premium_coin(self, center + Vector2(13.0, -13.0), 5.5, primary, Color(1.0, 1.0, 1.0, 0.28), ambient_phase + badge)
	_draw_event_megabooth_audio_signature(stage, profile, primary, trim, ink, panel, board_rect, progress)


func _draw_event_megabooth_audio_signature(stage: Dictionary, profile: Dictionary, primary: Color, trim: Color, ink: Color, panel: Color, board_rect: Rect2, progress: float) -> void:
	var cue := str(stage.get("stage_start_stinger", ""))
	var pattern := str(stage.get("audio_pattern_id", ""))
	var is_booth_cue := cue == "merge_event_booth" or pattern == "megabooth_chime"
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 8)
	var wave_count := 3 + int(ceil(float(intensity) / 2.0)) + (2 if is_booth_cue else 0)
	var center := board_rect.get_center()
	var alpha := 0.030 + progress * 0.030 + (0.040 if is_booth_cue else 0.0)
	for wave in range(wave_count):
		var grow := 40.0 + float(wave) * 24.0 + sin(ambient_phase * 1.8 + float(wave)) * 5.0
		var color := primary if wave % 2 == 0 else trim
		draw_rect(board_rect.grow(grow), Color(color.r, color.g, color.b, alpha * (1.0 - float(wave) / maxf(float(wave_count + 1), 1.0))), false, 1.4 + float(wave % 2) * 0.4)
	for speaker in range(6):
		var side := speaker % 4
		var ratio := float(speaker) / 5.0
		var anchor := Vector2.ZERO
		if side == 0:
			anchor = Vector2(122.0 + ratio * 836.0, 424.0)
		elif side == 1:
			anchor = Vector2(48.0, 548.0 + ratio * 824.0)
		elif side == 2:
			anchor = Vector2(1008.0, 548.0 + ratio * 824.0)
		else:
			anchor = Vector2(122.0 + ratio * 836.0, 1434.0)
		var speaker_rect := Rect2(anchor.x - 13.0, anchor.y - 12.0, 26.0, 24.0)
		draw_rect(Rect2(speaker_rect.position + Vector2(3.0, 4.0), speaker_rect.size), Color(0.0, 0.0, 0.0, 0.08))
		draw_rect(speaker_rect, Color(panel.r, panel.g, panel.b, 0.32))
		draw_rect(speaker_rect, Color(primary.r, primary.g, primary.b, 0.18 + alpha), false, 1.2)
		var bar_count := 3 + (speaker + intensity) % 4
		for bar in range(bar_count):
			var bar_height := 4.0 + float((bar + speaker) % 4) * 3.0 + sin(ambient_phase * 2.2 + float(bar + speaker)) * 2.0
			var bar_x := speaker_rect.position.x + 5.0 + float(bar) * 4.0
			draw_rect(Rect2(bar_x, speaker_rect.end.y - 5.0 - bar_height, 2.4, bar_height), Color(trim.r, trim.g, trim.b, 0.12 + alpha))
			if is_booth_cue and speaker % 2 == 0:
				draw_arc(speaker_rect.get_center(), 22.0 + sin(ambient_phase + speaker) * 3.0, -PI * 0.38, PI * 0.38, 14, Color(primary.r, primary.g, primary.b, 0.13 + alpha * 0.4), 1.3)


func _draw_district_objective_beacon_layer(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var board_rect := Rect2(80.0, 470.0, 920.0, 920.0)
	var goal_type := str(stage.get("goal_type", "target_item"))
	var target_tier := clampi(int(stage.get("goal_item_tier", goal_tier)), 2, 8)
	var primary := _goal_objective_color(goal_type, target_tier, accent, trim)
	var goal_progress := _goal_card_progress(goal_type, 0, stage)
	match goal_type:
		"move_limit":
			goal_progress = _goal_card_progress(goal_type, 1, stage)
		"locked_slots", "rush_order", "economy_push":
			goal_progress = _goal_card_progress(goal_type, 2, stage)
		_:
			goal_progress = maxf(goal_progress, _goal_card_progress(goal_type, 4, stage) * 0.5)
	var pulse := 0.5 + 0.5 * sin(ambient_phase * (1.7 + goal_progress * 0.7))
	PremiumCanvas.draw_radial_glow(self, board_rect.get_center(), 490.0, Color(primary.r, primary.g, primary.b, 0.040 + goal_progress * 0.060), 6)
	for frame in range(5):
		var grow := 14.0 + float(frame) * 22.0 + pulse * 5.0
		var alpha := 0.026 + goal_progress * 0.045 - float(frame) * 0.003
		var frame_color := primary if frame % 2 == 0 else trim
		draw_rect(board_rect.grow(grow), Color(frame_color.r, frame_color.g, frame_color.b, alpha), false, 1.4 + float(frame % 2) * 0.5)
	var tier_pip_count := clampi(target_tier + 2, 4, 10)
	for pip in range(tier_pip_count):
		var ratio := float(pip + 1) / float(tier_pip_count + 1)
		var pos := Vector2(lerpf(board_rect.position.x + 52.0, board_rect.end.x - 52.0, ratio), board_rect.position.y - 34.0 + sin(ambient_phase + float(pip)) * 4.0)
		var reached := goal_progress >= ratio or max_tier_reached >= clampi(pip, 1, target_tier)
		var pip_color := primary if reached else trim
		PremiumCanvas.draw_merge_item_icon(self, pos, 13.0 + (3.0 if reached else 0.0), Color(pip_color.r, pip_color.g, pip_color.b, 0.30 if reached else 0.14), trim, ink, clampi(1 + pip % target_tier, 1, 8), ambient_phase + pip)
		if reached:
			draw_circle(pos + Vector2(14.0, -12.0), 4.2, Color("ffc857", 0.26))
	var objective_cells := _objective_beacon_cells(stage, goal_type, target_tier)
	for cell_index in objective_cells:
		var cell := int(cell_index)
		if cell < 0 or cell >= BOARD_SIZE:
			continue
		var cell_center := _board_cell_center(cell)
		var cell_ratio := float((cell + target_tier) % 9) / 8.0
		var radius := 64.0 + pulse * 9.0 + cell_ratio * 8.0
		draw_arc(cell_center, radius, -PI * 0.20, PI * 1.20, 28, Color(primary.r, primary.g, primary.b, 0.12 + goal_progress * 0.10), 3.0)
		draw_arc(cell_center, radius + 13.0, PI * 0.78, PI * 1.92, 24, Color(trim.r, trim.g, trim.b, 0.090 + goal_progress * 0.080), 2.0)
		if production_atlas != null:
			PremiumCanvas.draw_atlas_cell(self, production_atlas, PRODUCTION_ATLAS_COLUMNS, PRODUCTION_ATLAS_CELL_SIZE, _wrap_index(int(stage.get("stage_id", current_stage_id)) * 23 + cell * 11, 180), Rect2(cell_center.x - 20.0, cell_center.y - 86.0, 40.0, 40.0), Color(1.0, 1.0, 1.0, 0.18 + goal_progress * 0.16))
	_draw_objective_momentum_path(board_rect, objective_cells, primary, trim, ink, panel, goal_progress, target_tier)
	_draw_objective_merge_pair_guides(board_rect, primary, trim, ink, panel, target_tier, goal_progress)
	var ticket_count := clampi(4 + int(stage.get("rush_orders", 0)) + int(ceil(float(target_tier) / 2.0)), 4, 12)
	for ticket in range(ticket_count):
		var ratio := float(ticket) / maxf(float(ticket_count - 1), 1.0)
		var side := ticket % 4
		var pos := Vector2.ZERO
		if side == 0:
			pos = Vector2(board_rect.position.x + ratio * board_rect.size.x, board_rect.position.y - 64.0)
		elif side == 1:
			pos = Vector2(board_rect.end.x + 54.0, board_rect.position.y + ratio * board_rect.size.y)
		elif side == 2:
			pos = Vector2(board_rect.end.x - ratio * board_rect.size.x, board_rect.end.y + 50.0)
		else:
			pos = Vector2(board_rect.position.x - 54.0, board_rect.end.y - ratio * board_rect.size.y)
		var ticket_color := primary if ratio <= goal_progress + 0.08 else panel
		draw_rect(Rect2(pos - Vector2(22.0, 10.0), Vector2(44.0, 20.0)), Color(ticket_color.r, ticket_color.g, ticket_color.b, 0.20 + goal_progress * 0.08))
		draw_rect(Rect2(pos - Vector2(22.0, 10.0), Vector2(44.0, 20.0)), Color(ink.r, ink.g, ink.b, 0.10), false, 1.1)
		draw_line(pos + Vector2(-14.0, 0.0), pos + Vector2(14.0, 0.0), Color(trim.r, trim.g, trim.b, 0.12 + goal_progress * 0.12), 1.5)


func _draw_objective_momentum_path(board_rect: Rect2, objective_cells: Array[int], primary: Color, trim: Color, ink: Color, panel: Color, goal_progress: float, target_tier: int) -> void:
	var momentum := clampf(goal_progress, 0.0, 1.0)
	var phase := ambient_phase * 1.6 + momentum * TAU
	var route_cells: Array[int] = []
	for cell_index in objective_cells:
		if route_cells.size() >= 6:
			break
		var cell := int(cell_index)
		if cell >= 0 and cell < BOARD_SIZE and not route_cells.has(cell):
			route_cells.append(cell)
	if route_cells.size() >= 2:
		for step in range(route_cells.size() - 1):
			var a := _board_cell_center(route_cells[step])
			var b := _board_cell_center(route_cells[step + 1])
			var ratio := float(step + 1) / float(route_cells.size())
			var reached := momentum >= ratio * 0.82
			var color := primary if reached else trim
			var mid := a.lerp(b, 0.5) + Vector2(0.0, sin(phase + float(step)) * 5.0)
			draw_line(a, mid, Color(color.r, color.g, color.b, 0.075 + momentum * 0.070), 4.0 if reached else 2.4)
			draw_line(mid, b, Color(color.r, color.g, color.b, 0.055 + momentum * 0.060), 3.0 if reached else 2.0)
			var arrow_dir := (b - a).normalized()
			var arrow_side := Vector2(-arrow_dir.y, arrow_dir.x)
			var arrow_tip := mid + arrow_dir * 18.0
			draw_line(arrow_tip, mid - arrow_dir * 8.0 + arrow_side * 10.0, Color(color.r, color.g, color.b, 0.14 + momentum * 0.08), 2.2)
			draw_line(arrow_tip, mid - arrow_dir * 8.0 - arrow_side * 10.0, Color(color.r, color.g, color.b, 0.14 + momentum * 0.08), 2.2)
	var active_slot := clampi(int(floor(momentum * float(maxi(route_cells.size() - 1, 1)))), 0, maxi(route_cells.size() - 1, 0))
	var focus_pos := board_rect.get_center()
	if not route_cells.is_empty():
		focus_pos = _board_cell_center(route_cells[active_slot])
	var ghost_rect := Rect2(focus_pos.x - 34.0, focus_pos.y + 42.0, 68.0, 68.0)
	PremiumCanvas.draw_radial_glow(self, ghost_rect.get_center(), 82.0 + momentum * 24.0, Color(primary.r, primary.g, primary.b, 0.065 + momentum * 0.070), 4)
	draw_rect(ghost_rect.grow(8.0), Color(panel.r, panel.g, panel.b, 0.18 + momentum * 0.10))
	draw_rect(ghost_rect.grow(8.0), Color(primary.r, primary.g, primary.b, 0.12 + momentum * 0.14), false, 2.0)
	PremiumCanvas.draw_merge_item_icon(self, ghost_rect.get_center(), 24.0 + momentum * 8.0, Color(primary.r, primary.g, primary.b, 0.32), trim, ink, target_tier, phase)
	for stamp in range(5):
		var ratio := float(stamp) / 4.0
		var pos := Vector2(board_rect.position.x + 74.0 + ratio * (board_rect.size.x - 148.0), board_rect.end.y + 92.0)
		var done := momentum >= ratio - 0.01
		var stamp_color := primary if done else panel
		draw_rect(Rect2(pos.x - 25.0, pos.y - 13.0, 50.0, 26.0), Color(stamp_color.r, stamp_color.g, stamp_color.b, 0.18 + (0.10 if done else 0.0)))
		draw_rect(Rect2(pos.x - 25.0, pos.y - 13.0, 50.0, 26.0), Color(ink.r, ink.g, ink.b, 0.11), false, 1.0)
		draw_circle(pos + Vector2(-14.0 + 28.0 * clampf(momentum - ratio + 0.25, 0.0, 1.0), 0.0), 3.5 + (2.0 if done else 0.0), Color(trim.r, trim.g, trim.b, 0.16 + momentum * 0.10))
	draw_line(Vector2(board_rect.position.x + 54.0, board_rect.end.y + 124.0), Vector2(board_rect.end.x - 54.0, board_rect.end.y + 124.0), Color(panel.r, panel.g, panel.b, 0.18), 5.0)
	draw_line(Vector2(board_rect.position.x + 54.0, board_rect.end.y + 124.0), Vector2(board_rect.position.x + 54.0 + (board_rect.size.x - 108.0) * momentum, board_rect.end.y + 124.0), Color(trim.r, trim.g, trim.b, 0.18 + momentum * 0.16), 6.0)


func _draw_objective_merge_pair_guides(board_rect: Rect2, primary: Color, trim: Color, ink: Color, panel: Color, target_tier: int, goal_progress: float) -> void:
	var pairs := _objective_merge_pair_candidates(target_tier)
	var phase := ambient_phase * 1.75 + goal_progress * TAU
	if pairs.is_empty():
		var center := board_rect.get_center()
		for ring in range(4):
			var radius := 72.0 + float(ring) * 32.0 + sin(phase + ring) * 5.0
			draw_arc(center, radius, -PI * 0.18, PI * 1.18, 32, Color(primary.r, primary.g, primary.b, 0.050 + goal_progress * 0.050 - float(ring) * 0.006), 1.7)
		PremiumCanvas.draw_merge_item_icon(self, center, 32.0, Color(primary.r, primary.g, primary.b, 0.22), trim, ink, clampi(target_tier - 1, 1, 8), phase)
		return
	var guide_count := mini(pairs.size(), 4)
	for guide in range(guide_count):
		var pair: Dictionary = pairs[guide]
		var first := int(pair.get("first", 0))
		var second := int(pair.get("second", 0))
		var tier := int(pair.get("tier", 1))
		var outcome_tier := clampi(tier + 1, 1, 8)
		var start := _board_cell_center(first)
		var end := _board_cell_center(second)
		var mid := start.lerp(end, 0.5) + Vector2(0.0, -18.0 - float(guide) * 6.0 + sin(phase + guide) * 5.0)
		var tier_color := _tier_color(outcome_tier)
		var progress_boost := clampf(goal_progress + float(outcome_tier) / float(maxi(target_tier, 1)) * 0.26, 0.0, 1.0)
		var alpha := 0.085 + progress_boost * 0.105 - float(guide) * 0.010
		draw_line(start, mid, Color(tier_color.r, tier_color.g, tier_color.b, alpha), 4.0)
		draw_line(mid, end, Color(tier_color.r, tier_color.g, tier_color.b, alpha * 0.92), 4.0)
		var direction := (end - start).normalized()
		var side := Vector2(-direction.y, direction.x)
		var arrow_tip := mid + direction * 22.0
		draw_line(arrow_tip, mid - direction * 9.0 + side * 13.0, Color(trim.r, trim.g, trim.b, 0.18 + progress_boost * 0.12), 2.4)
		draw_line(arrow_tip, mid - direction * 9.0 - side * 13.0, Color(trim.r, trim.g, trim.b, 0.18 + progress_boost * 0.12), 2.4)
		for cell_center in [start, end]:
			PremiumCanvas.draw_radial_glow(self, cell_center, 66.0 + progress_boost * 18.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.055 + progress_boost * 0.055), 4)
			draw_arc(cell_center, 58.0 + sin(phase + guide) * 5.0, -PI * 0.32, PI * 1.28, 24, Color(tier_color.r, tier_color.g, tier_color.b, 0.12 + progress_boost * 0.08), 2.4)
		var ghost_offset := Vector2(0.0, 72.0 if guide % 2 == 0 else -72.0)
		var ghost_center := mid + ghost_offset
		var ghost_rect := Rect2(ghost_center.x - 34.0, ghost_center.y - 34.0, 68.0, 68.0)
		draw_rect(ghost_rect.grow(9.0), Color(panel.r, panel.g, panel.b, 0.20 + progress_boost * 0.08))
		draw_rect(ghost_rect.grow(9.0), Color(primary.r, primary.g, primary.b, 0.11 + progress_boost * 0.12), false, 2.0)
		PremiumCanvas.draw_merge_item_icon(self, ghost_center, 24.0 + progress_boost * 6.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.38), trim, ink, outcome_tier, phase + guide)
		if outcome_tier >= target_tier - 1:
			PremiumCanvas.draw_star_sparkle(self, ghost_center + Vector2(28.0, -26.0), 8.0, Color("ffc857", 0.28), phase + guide, 5)


func _objective_merge_pair_candidates(target_tier: int) -> Array[Dictionary]:
	var pairs: Array[Dictionary] = []
	if board.is_empty():
		return pairs
	for index in range(board.size()):
		var value := int(board[index])
		if value <= 0:
			continue
		var neighbors: Array[int] = []
		if index % BOARD_WIDTH < BOARD_WIDTH - 1:
			neighbors.append(index + 1)
		if index + BOARD_WIDTH < board.size():
			neighbors.append(index + BOARD_WIDTH)
		for neighbor in neighbors:
			if int(board[neighbor]) != value:
				continue
			var pair := {
				"first": index,
				"second": neighbor,
				"tier": value,
			}
			if value >= target_tier - 1:
				pairs.insert(0, pair)
			else:
				pairs.append(pair)
			if pairs.size() >= 8:
				return pairs
	return pairs


func _goal_objective_color(goal_type: String, target_tier: int, accent: Color, trim: Color) -> Color:
	match goal_type:
		"rush_order":
			return Color("ff6b57").lerp(accent, 0.16)
		"economy_push":
			return Color("ff5fd2").lerp(_tier_color(target_tier), 0.20)
		"locked_slots":
			return Color("b8ff65").lerp(trim, 0.22)
		"move_limit":
			return Color("ffc857").lerp(accent, 0.20)
		_:
			return _tier_color(target_tier).lerp(trim, 0.18)


func _objective_beacon_cells(stage: Dictionary, goal_type: String, target_tier: int) -> Array[int]:
	var cells: Array[int] = []
	if not board.is_empty():
		for index in range(board.size()):
			var value := int(board[index])
			if value >= target_tier or value == target_tier - 1:
				cells.append(index)
			elif goal_type == "locked_slots" and value < 0:
				cells.append(index)
			if cells.size() >= 8:
				return cells
	var seed: int = int(stage.get("stage_id", current_stage_id)) * 19 + abs(goal_type.hash()) + target_tier * 11
	var desired := clampi(4 + target_tier / 2, 4, 8)
	var guard := 0
	while cells.size() < desired and guard < BOARD_SIZE * 2:
		var cell := _wrap_index(seed + guard * 7, BOARD_SIZE)
		if not cells.has(cell):
			cells.append(cell)
		guard += 1
	return cells


func _order_fulfillment_counter_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "checkout_scan",
			"district_id": 1,
			"goal_type": "target_item",
			"prop_count": MIN_ORDER_FULFILLMENT_PROPS,
			"ticket_count": 3,
			"badge_count": 4,
			"rush_focus": false,
			"reward_focus": false,
			"recipe_focus": true,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var stage_position := _wrap_index(stage_id - 1, DISTRICT_MISSION_COUNT) + 1
	var goal_type := str(stage.get("goal_type", "target_item"))
	var target_tier := clampi(int(stage.get("target_tier", goal_tier)), 1, 12)
	var rush_target := int(stage.get("rush_orders", 0))
	var restoration := _storefront_restoration_progress(stage)
	var family := _order_fulfillment_family(stage_position, goal_type, rush_target, target_tier, district_id, restoration)
	var intensity := clampi(1 + district_id % 4 + int(ceil(float(target_tier) / 3.0)) + (1 if rush_target > 0 else 0), 1, 9)
	var prop_count := clampi(MIN_ORDER_FULFILLMENT_PROPS + intensity + stage_position % 5 + (2 if goal_type in ["rush_order", "economy_push"] else 0), MIN_ORDER_FULFILLMENT_PROPS, 26)
	var ticket_count := clampi(2 + int(ceil(float(target_tier) / 2.0)) + (2 if goal_type == "rush_order" else 0), 2, 10)
	var badge_count := clampi(3 + district_id % 4 + (1 if restoration > 0.35 else 0) + (1 if goal_type == "locked_slots" else 0), 3, 8)
	var atlas_seed := _wrap_index(stage_id * 31 + district_id * 37 + target_tier * 17 + abs(goal_type.hash()), 180)
	return {
		"family": family,
		"district_id": district_id,
		"stage_position": stage_position,
		"goal_type": goal_type,
		"target_tier": target_tier,
		"prop_count": prop_count,
		"ticket_count": ticket_count,
		"badge_count": badge_count,
		"rush_focus": goal_type == "rush_order" or rush_target > 0,
		"reward_focus": family == "district_reward_counter" or restoration > 0.45,
		"recipe_focus": goal_type in ["target_item", "locked_slots", "move_limit"] or family == "recipe_spotlight",
		"atlas_seed": atlas_seed,
		"intensity": intensity,
		"restoration": restoration,
	}


func _order_fulfillment_family(stage_position: int, goal_type: String, rush_target: int, target_tier: int, district_id: int, restoration: float) -> String:
	var showcase_family_by_position := {
		1: "checkout_scan",
		4: "recipe_spotlight",
		7: "rush_bag_lane",
		10: "delivery_scooter",
		13: "vip_counter",
		16: "district_reward_counter",
	}
	if showcase_family_by_position.has(stage_position):
		return str(showcase_family_by_position[stage_position])
	if goal_type == "rush_order" or rush_target > 0:
		return "rush_bag_lane"
	if goal_type == "economy_push":
		return "checkout_scan"
	if goal_type in ["target_item", "locked_slots", "move_limit"]:
		return "recipe_spotlight"
	if restoration > 0.50 or district_id >= 7:
		return "district_reward_counter"
	if target_tier >= 8:
		return "vip_counter"
	return "delivery_scooter"


func _order_fulfillment_color(family: String, accent: Color, trim: Color) -> Color:
	match family:
		"rush_bag_lane":
			return Color("ff6b57").lerp(accent, 0.12)
		"delivery_scooter":
			return Color("57e3ff").lerp(trim, 0.22)
		"vip_counter":
			return Color("ffc857")
		"recipe_spotlight":
			return Color("b8ff65").lerp(trim, 0.18)
		"district_reward_counter":
			return Color("ff5fd2").lerp(Color("ffc857"), 0.22)
		_:
			return accent


func _draw_order_fulfillment_counter(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var profile := _order_fulfillment_counter_profile(stage)
	var family := str(profile.get("family", "checkout_scan"))
	var prop_count := clampi(int(profile.get("prop_count", MIN_ORDER_FULFILLMENT_PROPS)), MIN_ORDER_FULFILLMENT_PROPS, 26)
	var ticket_count := clampi(int(profile.get("ticket_count", 3)), 2, 10)
	var badge_count := clampi(int(profile.get("badge_count", 4)), 3, 8)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 9)
	var seed := int(profile.get("atlas_seed", int(stage.get("stage_id", 1))))
	var primary := _order_fulfillment_color(family, accent, trim)
	var counter_rect := Rect2(96.0, 1438.0, 888.0, 132.0)
	draw_rect(Rect2(counter_rect.position + Vector2(9.0, 12.0), counter_rect.size), Color(0.0, 0.0, 0.0, 0.10))
	draw_rect(counter_rect, Color(panel.r, panel.g, panel.b, 0.74))
	draw_rect(counter_rect, Color(primary.r, primary.g, primary.b, 0.20 + float(intensity) * 0.014), false, 2.4)
	PremiumCanvas.draw_gloss_sweep(self, counter_rect, Color(1.0, 1.0, 1.0, 0.060), ambient_phase * 0.72, 240.0)
	for lane in range(3):
		var y := counter_rect.position.y + 28.0 + float(lane) * 30.0
		draw_line(Vector2(counter_rect.position.x + 26.0, y), Vector2(counter_rect.end.x - 26.0, y + sin(ambient_phase + float(lane)) * 3.0), Color(primary.r, primary.g, primary.b, 0.07 + float(lane) * 0.02), 2.2)
	for prop in range(prop_count):
		var ratio := float(prop) / maxf(float(prop_count - 1), 1.0)
		var x := counter_rect.position.x + 34.0 + ratio * (counter_rect.size.x - 68.0)
		var y := counter_rect.position.y + 68.0 + sin(ambient_phase * 1.7 + float(prop)) * 8.0
		var size := 18.0 + float((seed + prop * 5) % 9)
		var item_rect := Rect2(x - size * 0.5, y - size * 0.5, size, size * 0.72)
		match family:
			"rush_bag_lane":
				draw_rect(item_rect, Color("ff6b57", 0.16 + ratio * 0.08))
				draw_line(item_rect.position + Vector2(3.0, -5.0), item_rect.position + Vector2(item_rect.size.x - 3.0, -5.0), Color(trim.r, trim.g, trim.b, 0.16), 2.0)
			"delivery_scooter":
				draw_rect(item_rect, Color(primary.r, primary.g, primary.b, 0.13 + ratio * 0.08))
				draw_circle(item_rect.position + Vector2(3.0, item_rect.size.y + 3.0), 3.0, Color(ink.r, ink.g, ink.b, 0.16))
				draw_circle(item_rect.end + Vector2(-3.0, 3.0), 3.0, Color(ink.r, ink.g, ink.b, 0.16))
			"vip_counter":
				PremiumCanvas.draw_star_sparkle(self, item_rect.get_center(), 8.0 + ratio * 5.0, Color(primary.r, primary.g, primary.b, 0.18), ambient_phase + prop, 4)
				draw_rect(item_rect, Color(primary.r, primary.g, primary.b, 0.11))
			"recipe_spotlight":
				draw_rect(item_rect, Color("b8ff65", 0.12 + ratio * 0.08))
				draw_arc(item_rect.get_center(), size * 0.45, -PI * 0.3, PI * 1.1, 14, Color(trim.r, trim.g, trim.b, 0.15), 1.8)
			"district_reward_counter":
				draw_rect(item_rect, Color("ff5fd2", 0.12 + ratio * 0.08))
				draw_rect(item_rect.grow(3.0), Color(primary.r, primary.g, primary.b, 0.11), false, 1.6)
			_:
				draw_rect(item_rect, Color(primary.r, primary.g, primary.b, 0.13 + ratio * 0.08))
				draw_line(item_rect.position + Vector2(2.0, item_rect.size.y * 0.45), item_rect.position + Vector2(item_rect.size.x - 2.0, item_rect.size.y * 0.45), Color(ink.r, ink.g, ink.b, 0.12), 1.6)
		if production_atlas != null and prop % 3 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(seed + prop * 13, 180),
				item_rect.grow(5.0),
				Color(1.0, 1.0, 1.0, 0.10 + ratio * 0.10)
			)
	for ticket in range(ticket_count):
		var ratio := float(ticket) / maxf(float(ticket_count - 1), 1.0)
		var ticket_rect := Rect2(counter_rect.position.x + 38.0 + ratio * 790.0, counter_rect.position.y + 18.0 + float(ticket % 2) * 12.0, 42.0, 24.0)
		draw_rect(ticket_rect, Color(1.0, 1.0, 1.0, 0.20))
		draw_rect(ticket_rect, Color(primary.r, primary.g, primary.b, 0.14), false, 1.4)
		draw_line(ticket_rect.position + Vector2(7.0, 9.0), ticket_rect.position + Vector2(ticket_rect.size.x - 8.0, 9.0), Color(ink.r, ink.g, ink.b, 0.12), 1.4)
	for badge in range(badge_count):
		var center := counter_rect.position + Vector2(44.0 + float(badge) * 42.0, counter_rect.size.y - 20.0)
		draw_circle(center, 5.5, Color(primary.r, primary.g, primary.b, 0.20))
		if badge % 2 == 0:
			PremiumCanvas.draw_star_sparkle(self, center, 6.0, Color(trim.r, trim.g, trim.b, 0.14), ambient_phase + badge, 4)


func _draw_district_storefront_diorama(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var rect := Rect2(58.0, 1658.0, 964.0, 214.0)
	var district_id: int = int(stage.get("district_id", 1))
	var restoration := _storefront_restoration_progress(stage)
	draw_colored_polygon(
		PackedVector2Array([
			rect.position + Vector2(42.0, 78.0),
			rect.position + Vector2(rect.size.x - 42.0, 78.0),
			rect.end - Vector2(18.0, 12.0),
			rect.position + Vector2(18.0, rect.size.y - 12.0),
		]),
		Color(panel.r, panel.g, panel.b, 0.42)
	)
	for tile in range(9):
		var x0 := rect.position.x + 38.0 + float(tile) * 96.0
		draw_line(Vector2(x0, rect.position.y + 86.0), Vector2(x0 - 30.0, rect.end.y - 20.0), Color(ink.r, ink.g, ink.b, 0.06), 2.0)
	for aisle in range(5):
		var y := rect.position.y + 102.0 + float(aisle) * 22.0
		draw_line(Vector2(rect.position.x + 36.0, y), Vector2(rect.end.x - 36.0, y + float(aisle) * 3.0), Color(trim.r, trim.g, trim.b, 0.08), 2.0)
	var facade := Rect2(rect.position.x + 92.0, rect.position.y + 12.0, 780.0, 112.0)
	draw_rect(Rect2(facade.position + Vector2(9.0, 11.0), facade.size), Color(0.0, 0.0, 0.0, 0.14))
	draw_rect(facade, Color(panel.r, panel.g, panel.b, 0.80))
	draw_rect(facade, Color(accent.r, accent.g, accent.b, 0.26 + restoration * 0.16), false, 3.0)
	var awning := Rect2(facade.position.x - 18.0, facade.position.y - 18.0, facade.size.x + 36.0, 38.0)
	draw_rect(awning, Color(trim.r, trim.g, trim.b, 0.24 + restoration * 0.20))
	draw_rect(awning, Color(ink.r, ink.g, ink.b, 0.16), false, 2.0)
	for stripe in range(10):
		var stripe_color := accent if stripe % 2 == 0 else trim
		draw_rect(
			Rect2(awning.position.x + float(stripe) * awning.size.x / 10.0, awning.position.y, awning.size.x / 10.0 + 1.0, awning.size.y),
			Color(stripe_color.r, stripe_color.g, stripe_color.b, 0.20 + restoration * 0.14)
		)
	for window in range(4):
		var window_rect := Rect2(facade.position.x + 28.0 + float(window) * 184.0, facade.position.y + 28.0, 128.0, 58.0)
		draw_rect(window_rect, Color(trim.r, trim.g, trim.b, 0.12 + restoration * 0.08))
		draw_rect(window_rect, Color(ink.r, ink.g, ink.b, 0.18), false, 2.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(district_id * 19 + window * 23 + int(restoration * 40.0)) % 180,
			window_rect.grow(-10.0),
			Color(1.0, 1.0, 1.0, 0.24 + restoration * 0.24)
		)
	_draw_market_shelf_ambience(stage, rect, accent, trim, ink, panel, restoration)
	for crate in range(8):
		var crate_tier := 1 + ((district_id + crate) % 6)
		var crate_color := _tier_color(crate_tier)
		var crate_rect := Rect2(rect.position.x + 86.0 + float(crate) * 106.0, rect.position.y + 138.0 + float(crate % 2) * 12.0, 54.0, 38.0)
		draw_rect(Rect2(crate_rect.position + Vector2(5.0, 6.0), crate_rect.size), Color(0.0, 0.0, 0.0, 0.11))
		draw_rect(crate_rect, Color(crate_color.r, crate_color.g, crate_color.b, 0.26 + restoration * 0.16))
		draw_rect(crate_rect, Color(ink.r, ink.g, ink.b, 0.18), false, 1.7)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_merge_shelf_atlas_cell(crate, district_id),
			Rect2(crate_rect.position.x + 9.0, crate_rect.position.y - 16.0, 38.0, 38.0),
			Color(1.0, 1.0, 1.0, 0.26 + restoration * 0.18)
		)
	var meter := Rect2(rect.position.x + 236.0, rect.end.y - 28.0, 608.0, 8.0)
	draw_rect(meter, Color(ink.r, ink.g, ink.b, 0.12))
	draw_rect(Rect2(meter.position, Vector2(meter.size.x * restoration, meter.size.y)), Color("b8ff65", 0.58))
	for star in range(6):
		if restoration < float(star + 1) / 6.0:
			continue
		PremiumCanvas.draw_star_sparkle(self, meter.position + Vector2(float(star) * 112.0, -16.0), 7.0, Color("ffc857", 0.24), ambient_phase + star, 4)


func _market_shelf_ambience_profile(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return {
			"family": "receipt_wall",
			"goal_type": "target_item",
			"district_id": 1,
			"shelf_style": "pegboard_pop",
			"poster_motif": "sticker_burst",
			"counter_prop": "capsule_rack",
			"prop_count": MIN_MARKET_SHELF_AMBIENCE_PROPS,
			"sign_count": 3,
			"shelf_rows": 4,
			"premium_cases": 1,
			"atlas_seed": 0,
			"intensity": 1,
		}
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var goal_type := str(stage.get("goal_type", "target_item"))
	var shelf_style := str(stage.get("shelf_style", "pegboard_pop"))
	var poster_motif := str(stage.get("poster_motif", "sticker_burst"))
	var counter_prop := str(stage.get("counter_prop", "capsule_rack"))
	var target_tier := clampi(int(stage.get("goal_item_tier", goal_tier)), 1, 8)
	var stage_position := _wrap_index(stage_id - 1, DISTRICT_MISSION_COUNT) + 1
	var restoration := _storefront_restoration_progress(stage)
	var family := _market_shelf_ambience_family(goal_type, shelf_style, poster_motif, counter_prop, stage_id, district_id)
	var intensity := clampi(1 + district_id % 3 + stage_position % 4 + int(floor(restoration * 3.0)), 1, 9)
	var shelf_rows := clampi(3 + stage_position % 3 + (1 if shelf_style in ["pegboard_pop", "spotlight_hooks", "glass_spiral"] else 0), 3, 6)
	var prop_count := clampi(MIN_MARKET_SHELF_AMBIENCE_PROPS + target_tier + district_id % 4 + stage_position % 5 + (2 if goal_type in ["rush_order", "locked_slots"] else 0), MIN_MARKET_SHELF_AMBIENCE_PROPS, 28)
	var sign_count := clampi(2 + district_id % 3 + (1 if poster_motif in ["signal_bars", "warning_tape"] else 0) + (1 if goal_type == "move_limit" else 0), 2, 8)
	var premium_cases := 0
	if goal_type == "economy_push" or shelf_style == "glass_spiral" or counter_prop == "mirror_column" or target_tier >= 5:
		premium_cases = clampi(1 + district_id % 3 + int(target_tier / 3), 1, 6)
	var atlas_seed := _wrap_index(stage_id * 17 + district_id * 23 + target_tier * 29 + abs(shelf_style.hash()) + abs(counter_prop.hash()), 180)
	return {
		"family": family,
		"goal_type": goal_type,
		"district_id": district_id,
		"shelf_style": shelf_style,
		"poster_motif": poster_motif,
		"counter_prop": counter_prop,
		"prop_count": prop_count,
		"sign_count": sign_count,
		"shelf_rows": shelf_rows,
		"premium_cases": premium_cases,
		"atlas_seed": atlas_seed,
		"intensity": intensity,
		"target_tier": target_tier,
		"restoration": restoration,
	}


func _market_shelf_ambience_family(goal_type: String, shelf_style: String, poster_motif: String, counter_prop: String, stage_id: int, district_id: int) -> String:
	if shelf_style == "emoji_tower" or counter_prop == "capsule_rack":
		return "snack_stack"
	if shelf_style == "pegboard_pop" or poster_motif == "reaction_bubbles":
		return "coupon_carousel"
	if shelf_style == "glass_spiral" or goal_type == "economy_push" or counter_prop == "mirror_column":
		return "gem_case"
	if goal_type == "rush_order" or counter_prop == "tilted_cart":
		return "cart_lane"
	if goal_type == "locked_slots" or shelf_style == "buffer_crates" or counter_prop == "server_case":
		return "crate_loading"
	if poster_motif == "rewind_rings" or goal_type == "move_limit":
		return "receipt_wall"
	return str(MARKET_SHELF_AMBIENCE_FAMILIES[_wrap_index(stage_id + district_id * 5 + abs(shelf_style.hash()), MARKET_SHELF_AMBIENCE_FAMILIES.size())])


func _market_shelf_ambience_color(family: String, accent: Color, trim: Color, panel: Color) -> Color:
	match family:
		"snack_stack":
			return Color("ff8f57")
		"coupon_carousel":
			return trim
		"cart_lane":
			return Color("57e3ff")
		"gem_case":
			return Color("ff5fd2")
		"crate_loading":
			return Color("b8ff65")
		_:
			return Color(panel.r, panel.g, panel.b, 0.95) if family == "receipt_wall" else accent


func _draw_market_shelf_ambience(stage: Dictionary, rect: Rect2, accent: Color, trim: Color, ink: Color, panel: Color, restoration: float) -> void:
	var profile := _market_shelf_ambience_profile(stage)
	var family := str(profile.get("family", "receipt_wall"))
	var prop_count := clampi(int(profile.get("prop_count", MIN_MARKET_SHELF_AMBIENCE_PROPS)), MIN_MARKET_SHELF_AMBIENCE_PROPS, 28)
	var sign_count := clampi(int(profile.get("sign_count", 3)), 2, 8)
	var shelf_rows := clampi(int(profile.get("shelf_rows", 4)), 3, 6)
	var premium_cases := clampi(int(profile.get("premium_cases", 0)), 0, 6)
	var intensity := clampi(int(profile.get("intensity", 1)), 1, 9)
	var atlas_seed := int(profile.get("atlas_seed", 0))
	var family_color := _market_shelf_ambience_color(family, accent, trim, panel)
	var shelf_rect := Rect2(rect.position.x + 88.0, rect.position.y + 84.0, rect.size.x - 176.0, 78.0)
	draw_rect(Rect2(shelf_rect.position + Vector2(5.0, 7.0), shelf_rect.size), Color(0.0, 0.0, 0.0, 0.08 + restoration * 0.04))
	draw_rect(shelf_rect, Color(panel.r, panel.g, panel.b, 0.22 + restoration * 0.10))
	draw_rect(shelf_rect, Color(family_color.r, family_color.g, family_color.b, 0.18 + restoration * 0.12), false, 2.0)
	for row in range(shelf_rows):
		var row_y := shelf_rect.position.y + 12.0 + float(row) * shelf_rect.size.y / float(shelf_rows)
		draw_line(Vector2(shelf_rect.position.x + 14.0, row_y), Vector2(shelf_rect.end.x - 14.0, row_y + sin(ambient_phase + row) * 1.8), Color(ink.r, ink.g, ink.b, 0.10), 2.0)
		draw_line(Vector2(shelf_rect.position.x + 18.0, row_y + 4.0), Vector2(shelf_rect.end.x - 18.0, row_y + 4.0), Color(family_color.r, family_color.g, family_color.b, 0.09 + restoration * 0.04), 2.0)
	for sign in range(sign_count):
		var ratio := float(sign) / maxf(float(sign_count - 1), 1.0)
		var sign_rect := Rect2(shelf_rect.position.x + 20.0 + ratio * (shelf_rect.size.x - 82.0), shelf_rect.position.y - 25.0 + sin(ambient_phase + sign) * 2.4, 50.0, 22.0)
		draw_rect(Rect2(sign_rect.position + Vector2(3.0, 4.0), sign_rect.size), Color(0.0, 0.0, 0.0, 0.08))
		draw_rect(sign_rect, Color(family_color.r, family_color.g, family_color.b, 0.18 + restoration * 0.08))
		draw_rect(sign_rect, Color(ink.r, ink.g, ink.b, 0.14), false, 1.4)
		draw_line(sign_rect.position + Vector2(8.0, 8.0), sign_rect.position + Vector2(38.0, 8.0), Color(ink.r, ink.g, ink.b, 0.10), 2.0)
		draw_line(sign_rect.position + Vector2(8.0, 15.0), sign_rect.position + Vector2(30.0, 15.0), Color(ink.r, ink.g, ink.b, 0.08), 2.0)
	for prop in range(prop_count):
		var columns := 7
		var row_index := int(prop / columns)
		var col_index := prop % columns
		var x := shelf_rect.position.x + 36.0 + float(col_index) * (shelf_rect.size.x - 72.0) / float(columns - 1)
		var y := shelf_rect.position.y + 22.0 + float(row_index % shelf_rows) * shelf_rect.size.y / float(shelf_rows) + sin(ambient_phase * 1.4 + prop) * 2.2
		var tier := 1 + _wrap_index(atlas_seed + prop, 8)
		var item_color := _tier_color(tier)
		var prop_rect := Rect2(x - 12.0, y - 14.0, 24.0 + float(prop % 3) * 3.0, 22.0)
		match family:
			"receipt_wall":
				draw_rect(prop_rect, Color(1.0, 1.0, 1.0, 0.26 + restoration * 0.10))
				draw_line(prop_rect.position + Vector2(5.0, 6.0), prop_rect.position + Vector2(prop_rect.size.x - 5.0, 6.0), Color(ink.r, ink.g, ink.b, 0.10), 1.6)
				draw_line(prop_rect.position + Vector2(5.0, 13.0), prop_rect.position + Vector2(prop_rect.size.x - 9.0, 13.0), Color(family_color.r, family_color.g, family_color.b, 0.10), 1.6)
			"snack_stack":
				draw_rect(prop_rect, Color(item_color.r, item_color.g, item_color.b, 0.24 + restoration * 0.08))
				draw_circle(prop_rect.get_center() + Vector2(0.0, -10.0), 5.0 + float(prop % 2), Color("ffc857", 0.18 + restoration * 0.08))
			"coupon_carousel":
				draw_rect(prop_rect, Color(family_color.r, family_color.g, family_color.b, 0.20 + restoration * 0.08))
				draw_line(prop_rect.position + Vector2(5.0, 5.0), prop_rect.end - Vector2(5.0, 5.0), Color(ink.r, ink.g, ink.b, 0.10), 1.4)
			"cart_lane":
				draw_rect(prop_rect, Color(family_color.r, family_color.g, family_color.b, 0.18 + restoration * 0.08))
				draw_circle(prop_rect.position + Vector2(6.0, prop_rect.size.y + 2.0), 3.0, Color(ink.r, ink.g, ink.b, 0.16))
				draw_circle(prop_rect.position + Vector2(prop_rect.size.x - 5.0, prop_rect.size.y + 2.0), 3.0, Color(ink.r, ink.g, ink.b, 0.16))
			"gem_case":
				draw_rect(prop_rect.grow(3.0), Color("f5f7fc", 0.14 + restoration * 0.06))
				draw_rect(prop_rect, Color(family_color.r, family_color.g, family_color.b, 0.18 + restoration * 0.09))
				if prop % 4 == 0:
					PremiumCanvas.draw_star_sparkle(self, prop_rect.position + Vector2(prop_rect.size.x * 0.5, -2.0), 5.0, Color("f5f7fc", 0.20 + restoration * 0.10), ambient_phase + prop, 4)
			"crate_loading":
				draw_rect(prop_rect, Color(item_color.r, item_color.g, item_color.b, 0.18 + restoration * 0.10))
				draw_rect(prop_rect, Color(ink.r, ink.g, ink.b, 0.13), false, 1.4)
				draw_line(prop_rect.position + Vector2(3.0, 5.0), prop_rect.end - Vector2(3.0, 5.0), Color(ink.r, ink.g, ink.b, 0.10), 1.2)
		if production_atlas != null and prop % 3 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(atlas_seed + prop * 7, 180),
				Rect2(prop_rect.position.x + 2.0, prop_rect.position.y - 8.0, 22.0, 22.0),
				Color(1.0, 1.0, 1.0, 0.16 + restoration * 0.08)
			)
	if family == "coupon_carousel":
		var carousel_center := shelf_rect.get_center() + Vector2(0.0, -8.0)
		for card in range(8):
			var angle := ambient_phase * 0.45 + float(card) * TAU / 8.0
			var card_pos := carousel_center + Vector2(cos(angle), sin(angle)) * (32.0 + float(intensity))
			draw_rect(Rect2(card_pos.x - 9.0, card_pos.y - 6.0, 18.0, 12.0), Color(family_color.r, family_color.g, family_color.b, 0.14 + restoration * 0.08))
	elif family == "cart_lane":
		for lane in range(3):
			var y_lane := shelf_rect.end.y - 12.0 - float(lane) * 16.0
			draw_line(Vector2(shelf_rect.position.x + 30.0, y_lane), Vector2(shelf_rect.end.x - 30.0, y_lane + sin(ambient_phase + lane) * 2.0), Color(family_color.r, family_color.g, family_color.b, 0.12 + restoration * 0.04), 2.2)
	elif family == "crate_loading":
		for pallet in range(4):
			var pallet_rect := Rect2(shelf_rect.position.x + 68.0 + float(pallet) * 168.0, shelf_rect.end.y - 8.0, 78.0, 10.0)
			draw_rect(pallet_rect, Color(ink.r, ink.g, ink.b, 0.14))
			draw_line(pallet_rect.position + Vector2(9.0, -24.0), pallet_rect.position + Vector2(9.0, 0.0), Color(family_color.r, family_color.g, family_color.b, 0.12 + restoration * 0.04), 4.0)
	for case_index in range(premium_cases):
		var case_rect := Rect2(shelf_rect.position.x + 36.0 + float(case_index) * 118.0, shelf_rect.position.y + 42.0, 72.0, 30.0)
		draw_rect(Rect2(case_rect.position + Vector2(4.0, 5.0), case_rect.size), Color(0.0, 0.0, 0.0, 0.08))
		draw_rect(case_rect, Color("f5f7fc", 0.12 + restoration * 0.08))
		draw_rect(case_rect, Color(family_color.r, family_color.g, family_color.b, 0.18 + restoration * 0.10), false, 1.8)
		PremiumCanvas.draw_star_sparkle(self, case_rect.position + Vector2(55.0, 7.0), 5.0, Color("ffc857", 0.20 + restoration * 0.10), ambient_phase + case_index, 4)


func _customer_order_tier(stage: Dictionary, slot: int) -> int:
	var target_tier: int = clampi(int(stage.get("goal_item_tier", goal_tier)), 2, 8)
	var offset := slot % 3
	if str(stage.get("goal_type", "target_item")) == "rush_order":
		offset = (slot + 1) % 2
	return clampi(target_tier - offset, 1, 8)


func _customer_queue_progress(stage: Dictionary, slot: int) -> float:
	if board.is_empty():
		return clampf(0.20 + float((int(stage.get("stage_id", 1)) + slot) % 5) * 0.13, 0.0, 0.86)
	var goal_type := str(stage.get("goal_type", "target_item"))
	var base := 0.0
	match goal_type:
		"rush_order":
			base = float(orders_completed) / float(max(1, int(stage.get("rush_orders", 1))))
		"economy_push":
			base = float(run_cash) / float(max(1, int(stage.get("cash_target", 1))))
		"locked_slots":
			var locked_start: int = max(1, int(stage.get("locked_slots", 0)))
			base = 1.0 - float(_remaining_locked_slots()) / float(locked_start)
		"move_limit":
			base = 1.0 - float(moves_left) / float(max(1, int(stage.get("move_limit", 20))))
		_:
			base = float(max_tier_reached) / float(max(1, int(stage.get("goal_item_tier", goal_tier))))
	return clampf(base - float(slot) * 0.12 + float(combo_streak % 3) * 0.05, 0.0, 1.0)


func _customer_queue_fulfilled_count(stage: Dictionary) -> int:
	if board.is_empty():
		return 0
	match str(stage.get("goal_type", "target_item")):
		"rush_order":
			return clampi(orders_completed, 0, 5)
		"economy_push":
			return clampi(int(floor(_customer_queue_progress(stage, 0) * 5.0)), 0, 5)
		"locked_slots":
			var locked_start: int = max(1, int(stage.get("locked_slots", 0)))
			return clampi(locked_start - _remaining_locked_slots(), 0, 5)
		_:
			return clampi(max_tier_reached - 1, 0, 5)


func _storefront_restoration_progress(stage: Dictionary) -> float:
	if stage.is_empty():
		return 0.0
	var district_id: int = int(stage.get("district_id", 1))
	var clear_progress := float(_district_clear_count(district_id)) / float(DISTRICT_MISSION_COUNT)
	var shop_progress := clampf(float(_shop_level()) / 8.0, 0.0, 1.0) * 0.18
	var stage_hint := clampf(float(int(stage.get("stage_id", 1)) % DISTRICT_MISSION_COUNT) / float(DISTRICT_MISSION_COUNT), 0.0, 1.0) * 0.08
	return clampf(clear_progress + shop_progress + stage_hint, 0.0, 1.0)


func _goal_card_progress(goal_type: String, card: int, stage: Dictionary) -> float:
	if board.is_empty():
		return 0.18 + float((preview_stage_id + card) % 4) * 0.16
	match card:
		0:
			return clampf(float(max_tier_reached) / float(max(goal_tier, 1)), 0.0, 1.0)
		1:
			return clampf(1.0 - float(moves_left) / float(max(1, int(stage.get("move_limit", 20)))), 0.0, 1.0)
		2:
			if goal_type == "locked_slots":
				var locked_start: int = max(1, int(stage.get("locked_slots", 0)))
				return clampf(1.0 - float(_remaining_locked_slots()) / float(locked_start), 0.0, 1.0)
			if goal_type == "rush_order":
				return clampf(float(orders_completed) / float(max(1, int(stage.get("rush_orders", 1)))), 0.0, 1.0)
			if goal_type == "economy_push":
				return clampf(float(run_cash) / float(max(1, int(stage.get("cash_target", 1)))), 0.0, 1.0)
			return clampf(float(merge_count) / 8.0, 0.0, 1.0)
		3:
			return clampf(float(run_cash) / float(max(1, int(stage.get("cash_target", int(stage.get("reward_cash", 50)))))), 0.0, 1.0)
		_:
			if not board.is_empty():
				return float(combo_streak % 3) / 3.0
			return 1.0 if _mission_complete() else clampf(float(merge_count) / 12.0, 0.0, 1.0)


func _goal_card_color(card: int, accent: Color, trim: Color) -> Color:
	var colors: Array[Color] = [accent, trim, Color("ffc857"), Color("b8ff65"), Color("ff5fd2")]
	return colors[card % colors.size()]


func _draw_tier_pip(center: Vector2, value: int, icon_radius: float, accent: Color, trim: Color, ink: Color) -> void:
	var pip_center := center + Vector2(-icon_radius * 0.72, icon_radius * 0.68)
	var tier_color := _tier_color(value)
	draw_circle(pip_center + Vector2(3.0, 4.0), 16.0, Color(0.0, 0.0, 0.0, 0.18))
	draw_circle(pip_center, 16.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.94))
	draw_arc(pip_center, 16.0, -PI * 0.2, PI * 1.24, 18, Color(trim.r, trim.g, trim.b, 0.66), 3.0)
	var dash_count := clampi(value, 1, 6)
	for dash in range(dash_count):
		var angle := -PI * 0.75 + float(dash) * PI * 1.5 / float(max(1, dash_count - 1))
		var p0 := pip_center + Vector2(cos(angle), sin(angle)) * 7.0
		var p1 := pip_center + Vector2(cos(angle), sin(angle)) * 11.0
		draw_line(p0, p1, Color(ink.r, ink.g, ink.b, 0.58), 2.0)


func _draw_combo_bonus_burst(accent: Color, trim: Color, ink: Color) -> void:
	if combo_feedback_timer <= 0.0 or board.is_empty():
		return
	var t := combo_feedback_timer / 0.58
	var center := Vector2(896.0, 438.0 - (1.0 - t) * 18.0)
	PremiumCanvas.draw_radial_glow(self, center, 96.0 + t * 32.0, Color(accent.r, accent.g, accent.b, 0.16 * t), 6)
	PremiumCanvas.draw_comic_burst(self, center, 34.0, 82.0, Color("ffc857", 0.20 * t), 14, ambient_phase)
	for receipt in range(3):
		var offset := Vector2(float(receipt - 1) * 32.0, sin(ambient_phase * 3.0 + receipt) * 5.0)
		var rect := Rect2(center + offset - Vector2(18.0, 24.0), Vector2(36.0, 48.0))
		draw_rect(Rect2(rect.position + Vector2(3.0, 4.0), rect.size), Color(0.0, 0.0, 0.0, 0.13 * t))
		draw_rect(rect, Color(1.0, 1.0, 1.0, 0.54 * t))
		draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.42 * t), false, 2.0)
		draw_rect(Rect2(rect.position + Vector2(8.0, 12.0), Vector2(20.0, 4.0)), Color(ink.r, ink.g, ink.b, 0.18 * t))
		draw_rect(Rect2(rect.position + Vector2(8.0, 24.0), Vector2(16.0, 4.0)), Color(accent.r, accent.g, accent.b, 0.24 * t))
		PremiumCanvas.draw_premium_coin(self, rect.position + Vector2(28.0, 38.0), 8.0, Color("ffc857", 0.72 * t), Color(1.0, 1.0, 1.0, 0.48 * t), ambient_phase + receipt)


func _draw_chain_consequence_choreography(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if board.is_empty() or last_merge_index < 0 or last_merge_index >= BOARD_SIZE:
		return
	var merge_t := clampf(merge_feedback_timer / 0.34, 0.0, 1.0)
	var combo_t := clampf(combo_feedback_timer / 0.58, 0.0, 1.0)
	var order_t := clampf(order_feedback_timer / 0.82, 0.0, 1.0)
	var t := maxf(merge_t, maxf(combo_t, order_t))
	if t <= 0.0:
		return
	var center := _board_cell_center(last_merge_index)
	var tier := maxi(last_merge_tier, 1)
	var consequence_color := _tier_color(tier)
	var chain_value := maxi(combo_streak, highest_combo if combo_feedback_timer > 0.0 else combo_streak)
	var direction := -1.0 if center.x > 540.0 else 1.0
	var stage_positions: Array[Vector2] = [
		center + Vector2(direction * 96.0, 54.0),
		center + Vector2(direction * 146.0, -12.0),
		center + Vector2(direction * 94.0, -92.0),
	]
	for stage_index in range(stage_positions.size()):
		var stage_tier := clampi(tier - 1 + stage_index, 1, 8)
		var stage_alpha := clampf(t * (0.48 + float(stage_index) * 0.12), 0.0, 0.92)
		_draw_chain_consequence_stage(stage_positions[stage_index], stage_index, stage_tier, stage_alpha, chain_value, consequence_color, accent, trim, ink, panel)
		if stage_index > 0:
			var previous := stage_positions[stage_index - 1]
			var current := stage_positions[stage_index]
			var path_direction := (current - previous).normalized()
			var side := path_direction.orthogonal()
			var midpoint := previous.lerp(current, 0.5) + side * sin(ambient_phase * 3.0 + float(stage_index)) * 10.0
			draw_line(previous, midpoint, Color(consequence_color.r, consequence_color.g, consequence_color.b, 0.20 * t), 3.4)
			draw_line(midpoint, current, Color(trim.r, trim.g, trim.b, 0.26 * t), 4.0)
			var arrow_tip := current - path_direction * 24.0
			draw_line(arrow_tip, arrow_tip - path_direction * 14.0 + side * 8.0, Color(accent.r, accent.g, accent.b, 0.30 * t), 2.2)
			draw_line(arrow_tip, arrow_tip - path_direction * 14.0 - side * 8.0, Color(accent.r, accent.g, accent.b, 0.30 * t), 2.2)
	var cascade_profile := _board_cascade_profile(last_merge_index, int(board[last_merge_index]))
	var targets: Array = cascade_profile.get("targets", [])
	for target_slot in range(mini(3, targets.size())):
		var target_index := int(targets[target_slot])
		if target_index < 0 or target_index >= BOARD_SIZE:
			continue
		var target_center := _board_cell_center(target_index)
		var route_color := _tier_color(clampi(tier + 1, 1, 8))
		var route_mid := center.lerp(target_center, 0.5) + Vector2(0.0, -28.0 - float(target_slot) * 10.0)
		draw_line(center, route_mid, Color(route_color.r, route_color.g, route_color.b, 0.14 * t), 4.0)
		draw_line(route_mid, target_center, Color(accent.r, accent.g, accent.b, 0.20 * t), 3.0)
		draw_arc(target_center, 52.0 + sin(ambient_phase * 4.0 + target_slot) * 5.0, -PI * 0.38, PI * 1.34, 24, Color(route_color.r, route_color.g, route_color.b, 0.22 * t), 3.0)
		PremiumCanvas.draw_star_sparkle(self, route_mid, 8.0, Color(trim.r, trim.g, trim.b, 0.28 * t), ambient_phase + target_slot, 4)
	_draw_chain_customer_reaction_link(stage, center, tier, chain_value, t, consequence_color, accent, trim, ink)


func _draw_chain_consequence_stage(position: Vector2, stage_index: int, tier: int, alpha: float, chain_value: int, consequence_color: Color, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	var stage_color := _tier_color(tier)
	var pulse := 1.0 + sin(ambient_phase * (3.0 + float(stage_index)) + float(stage_index)) * 0.08
	var radius := (25.0 + float(stage_index) * 5.0) * pulse
	PremiumCanvas.draw_radial_glow(self, position, radius * 2.0, Color(stage_color.r, stage_color.g, stage_color.b, 0.12 * alpha), 5)
	draw_circle(position + Vector2(4.0, 6.0), radius + 5.0, Color(0.0, 0.0, 0.0, 0.10 * alpha))
	draw_circle(position, radius + 4.0, Color(panel.r, panel.g, panel.b, 0.48 * alpha))
	draw_arc(position, radius + 6.0, -PI * 0.72, PI * 1.18, 24, Color(stage_color.r, stage_color.g, stage_color.b, 0.42 * alpha), 3.0)
	PremiumCanvas.draw_merge_item_icon(self, position, radius * 0.62, Color(stage_color.r, stage_color.g, stage_color.b, 0.56 * alpha), trim, ink, tier, ambient_phase + stage_index)
	for pip in range(3):
		var active := pip <= stage_index
		var pip_pos := position + Vector2(-16.0 + float(pip) * 16.0, radius + 14.0)
		draw_rect(Rect2(pip_pos.x - 5.0, pip_pos.y - 3.0, 10.0, 6.0), Color(consequence_color.r, consequence_color.g, consequence_color.b, (0.34 if active else 0.08) * alpha))
	if stage_index == 1:
		var orbit_count := clampi(chain_value, 2, 5)
		for orbit in range(orbit_count):
			var angle := ambient_phase * 3.6 + float(orbit) * TAU / float(orbit_count)
			var orbit_pos := position + Vector2(cos(angle), sin(angle)) * (radius + 13.0)
			draw_circle(orbit_pos, 3.5, Color(accent.r, accent.g, accent.b, 0.30 * alpha))
	elif stage_index == 2:
		PremiumCanvas.draw_star_sparkle(self, position + Vector2(radius * 0.72, -radius * 0.72), 10.0, Color(trim.r, trim.g, trim.b, 0.38 * alpha), ambient_phase * 2.0, 4)


func _draw_chain_customer_reaction_link(stage: Dictionary, merge_center: Vector2, tier: int, chain_value: int, t: float, consequence_color: Color, accent: Color, trim: Color, ink: Color) -> void:
	if stage.is_empty():
		return
	var customer_slot := clampi(_customer_queue_fulfilled_count(stage), 0, 4)
	var customer_profile := _customer_order_profile(stage, customer_slot)
	var customer_tier := int(customer_profile.get("tier", goal_tier))
	var matched := tier >= customer_tier - 1 or chain_value >= 3 or order_feedback_timer > 0.0
	if not matched:
		return
	var customer_anchor := Vector2(128.0 + float(customer_slot) * 174.0, 382.0)
	var source := merge_center + Vector2(0.0, -54.0)
	var control := source.lerp(customer_anchor, 0.52) + Vector2(0.0, -88.0)
	draw_line(source, control, Color(consequence_color.r, consequence_color.g, consequence_color.b, 0.12 * t), 3.0)
	draw_line(control, customer_anchor, Color(trim.r, trim.g, trim.b, 0.20 * t), 3.6)
	for receipt in range(4):
		var ratio := float(receipt + 1) / 5.0
		var first_leg := ratio < 0.5
		var local_ratio := ratio * 2.0 if first_leg else (ratio - 0.5) * 2.0
		var receipt_pos := source.lerp(control, local_ratio) if first_leg else control.lerp(customer_anchor, local_ratio)
		var receipt_rect := Rect2(receipt_pos - Vector2(7.0, 10.0), Vector2(14.0, 20.0))
		draw_rect(receipt_rect, Color(1.0, 1.0, 1.0, 0.34 * t))
		draw_rect(receipt_rect, Color(accent.r, accent.g, accent.b, 0.32 * t), false, 1.4)
		draw_line(receipt_rect.position + Vector2(3.0, 7.0), receipt_rect.position + Vector2(11.0, 7.0), Color(ink.r, ink.g, ink.b, 0.18 * t), 1.2)
	PremiumCanvas.draw_radial_glow(self, customer_anchor, 54.0 + float(chain_value) * 3.0, Color(accent.r, accent.g, accent.b, 0.10 * t), 4)
	draw_arc(customer_anchor, 30.0 + sin(ambient_phase * 4.0) * 4.0, -PI * 0.76, PI * 1.18, 22, Color(consequence_color.r, consequence_color.g, consequence_color.b, 0.28 * t), 3.0)
	PremiumCanvas.draw_star_sparkle(self, customer_anchor + Vector2(24.0, -26.0), 9.0, Color(trim.r, trim.g, trim.b, 0.34 * t), ambient_phase * 1.8, 4)


func _draw_merge_celebration_layer(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if board.is_empty():
		return
	var merge_t := clampf(merge_feedback_timer / 0.34, 0.0, 1.0)
	var combo_t := clampf(combo_feedback_timer / 0.58, 0.0, 1.0)
	var t := maxf(merge_t, combo_t * 0.82)
	if t <= 0.0 and combo_streak < 2:
		return
	if t <= 0.0:
		t = 0.22
	var index := last_merge_index
	if index < 0 or index >= BOARD_SIZE:
		index = 12
	var tier := maxi(last_merge_tier, 1)
	if tier <= 1 and board.size() == BOARD_SIZE:
		tier = maxi(board[index], _current_board_max_tier())
	var combo_value := maxi(combo_streak, highest_combo if combo_feedback_timer > 0.0 else combo_streak)
	var profile := _merge_celebration_profile(stage, tier, combo_value, index)
	var family := str(profile.get("family", "receipt_rain"))
	var particle_count: int = int(profile.get("particle_count", MIN_MERGE_CELEBRATION_PARTICLES))
	var ribbon_count: int = int(profile.get("ribbon_count", 2))
	var spotlight_count: int = int(profile.get("spotlight_count", 2))
	var shelf_depth: int = int(profile.get("shelf_depth", 1))
	var atlas_seed: int = int(profile.get("atlas_seed", 0))
	var center := _board_cell_center(index)
	var tier_color := _tier_color(tier)
	var family_color := _merge_celebration_family_color(family, accent, trim, tier_color)
	var alpha := clampf(t * (0.56 + float(profile.get("intensity", 1.0)) * 0.05), 0.16, 0.92)
	PremiumCanvas.draw_radial_glow(self, center, 104.0 + (1.0 - t) * 78.0, Color(family_color.r, family_color.g, family_color.b, 0.22 * alpha), 8)
	PremiumCanvas.draw_comic_burst(self, center, 44.0, 128.0 + (1.0 - t) * 72.0, Color(family_color.r, family_color.g, family_color.b, 0.18 * alpha), 18, ambient_phase * 1.45)
	for spotlight in range(spotlight_count):
		var lane := -1.0 + float(spotlight) * 2.0 / float(maxi(1, spotlight_count - 1))
		var top := Vector2(540.0 + lane * 320.0, 470.0)
		var end := center + Vector2(sin(ambient_phase * 1.6 + spotlight) * 24.0, -10.0)
		draw_line(top, end, Color(family_color.r, family_color.g, family_color.b, 0.055 * alpha), 18.0)
		draw_line(top + Vector2(0.0, 12.0), end, Color(1.0, 1.0, 1.0, 0.040 * alpha), 6.0)
	for ribbon in range(ribbon_count):
		var target_index: int = _wrap_index(index + (ribbon + 1) * maxi(1, shelf_depth) + int(profile.get("district_id", 1)), BOARD_SIZE)
		var target := _board_cell_center(target_index)
		var wave := Vector2(sin(ambient_phase * 2.4 + float(ribbon)) * 18.0, cos(ambient_phase * 1.8 + float(ribbon)) * 12.0)
		var ribbon_alpha := alpha * (0.20 + float(ribbon % 3) * 0.035)
		draw_line(center + wave * 0.20, target + wave, Color(family_color.r, family_color.g, family_color.b, ribbon_alpha), 4.0)
		draw_circle(target + wave, 7.0 + float(ribbon % 2) * 2.0, Color(trim.r, trim.g, trim.b, ribbon_alpha * 1.2))
		if ribbon % 2 == 0:
			PremiumCanvas.draw_atlas_cell(
				self,
				production_atlas,
				PRODUCTION_ATLAS_COLUMNS,
				PRODUCTION_ATLAS_CELL_SIZE,
				_wrap_index(atlas_seed + ribbon * 11, 180),
				Rect2(target.x - 18.0, target.y - 18.0, 36.0, 36.0),
				Color(1.0, 1.0, 1.0, 0.18 * alpha)
			)
	for particle in range(particle_count):
		var angle := float(particle) * TAU / float(maxi(1, particle_count)) + ambient_phase * (0.7 + float(particle % 3) * 0.08)
		var distance := 58.0 + float(particle % 5) * 17.0 + (1.0 - t) * 74.0
		var particle_pos := center + Vector2(cos(angle), sin(angle)) * distance + Vector2(0.0, -22.0 * (1.0 - t))
		_draw_merge_celebration_particle(particle_pos, family, particle, alpha, family_color, accent, trim, ink, atlas_seed)
	var badge_rect := Rect2(center.x - 58.0, center.y - 130.0 - (1.0 - t) * 20.0, 116.0, 72.0)
	draw_rect(Rect2(badge_rect.position + Vector2(6.0, 8.0), badge_rect.size), Color(0.0, 0.0, 0.0, 0.14 * alpha))
	draw_rect(badge_rect, Color(panel.r, panel.g, panel.b, 0.54 * alpha))
	draw_rect(badge_rect, Color(family_color.r, family_color.g, family_color.b, 0.42 * alpha), false, 3.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		_wrap_index(atlas_seed + tier * 7, 180),
		badge_rect.grow(-17.0),
		Color(1.0, 1.0, 1.0, 0.56 * alpha)
	)
	for pip in range(clampi(tier, 1, 6)):
		draw_circle(badge_rect.position + Vector2(18.0 + float(pip) * 14.0, badge_rect.size.y - 11.0), 3.2, Color("ffc857", 0.62 * alpha))


func _draw_merge_celebration_particle(position: Vector2, family: String, seed: int, alpha: float, family_color: Color, accent: Color, trim: Color, ink: Color, atlas_seed: int) -> void:
	match family:
		"receipt_rain":
			var receipt_rect := Rect2(position - Vector2(13.0, 18.0), Vector2(26.0, 36.0))
			draw_rect(Rect2(receipt_rect.position + Vector2(2.0, 3.0), receipt_rect.size), Color(0.0, 0.0, 0.0, 0.10 * alpha))
			draw_rect(receipt_rect, Color(1.0, 1.0, 1.0, 0.58 * alpha))
			draw_rect(receipt_rect, Color(trim.r, trim.g, trim.b, 0.32 * alpha), false, 1.6)
			draw_rect(Rect2(receipt_rect.position + Vector2(6.0, 9.0), Vector2(14.0, 3.0)), Color(ink.r, ink.g, ink.b, 0.18 * alpha))
			draw_rect(Rect2(receipt_rect.position + Vector2(6.0, 19.0), Vector2(10.0, 3.0)), Color(accent.r, accent.g, accent.b, 0.20 * alpha))
		"snack_pop":
			draw_circle(position, 12.0 + float(seed % 3) * 2.0, Color(family_color.r, family_color.g, family_color.b, 0.38 * alpha))
			draw_circle(position + Vector2(4.0, -4.0), 5.0, Color(1.0, 1.0, 1.0, 0.28 * alpha))
			draw_arc(position, 16.0, -PI * 0.2, PI * 1.2, 18, Color(ink.r, ink.g, ink.b, 0.18 * alpha), 2.0)
		"coupon_chain":
			var tag_points := PackedVector2Array([
				position + Vector2(-15.0, -9.0),
				position + Vector2(9.0, -14.0),
				position + Vector2(17.0, 0.0),
				position + Vector2(4.0, 14.0),
				position + Vector2(-16.0, 9.0),
			])
			draw_colored_polygon(tag_points, Color(family_color.r, family_color.g, family_color.b, 0.34 * alpha))
			for edge in range(tag_points.size()):
				draw_line(tag_points[edge], tag_points[(edge + 1) % tag_points.size()], Color(ink.r, ink.g, ink.b, 0.16 * alpha), 1.5)
			draw_circle(position + Vector2(6.0, -5.0), 3.0, Color(1.0, 1.0, 1.0, 0.34 * alpha))
		"cart_surge":
			var cart_rect := Rect2(position - Vector2(17.0, 8.0), Vector2(34.0, 17.0))
			draw_rect(cart_rect, Color(family_color.r, family_color.g, family_color.b, 0.32 * alpha))
			draw_line(cart_rect.position + Vector2(3.0, 0.0), cart_rect.position + Vector2(12.0, -15.0), Color(ink.r, ink.g, ink.b, 0.22 * alpha), 2.4)
			draw_line(cart_rect.position + Vector2(-16.0, 5.0), cart_rect.position + Vector2(-34.0, 4.0), Color(trim.r, trim.g, trim.b, 0.20 * alpha), 2.0)
			draw_circle(cart_rect.position + Vector2(8.0, 20.0), 3.8, Color(ink.r, ink.g, ink.b, 0.30 * alpha))
			draw_circle(cart_rect.position + Vector2(27.0, 20.0), 3.8, Color(ink.r, ink.g, ink.b, 0.30 * alpha))
		"gem_spark":
			var gem_points := PackedVector2Array([
				position + Vector2(0.0, -18.0),
				position + Vector2(17.0, -4.0),
				position + Vector2(9.0, 17.0),
				position + Vector2(-9.0, 17.0),
				position + Vector2(-17.0, -4.0),
			])
			draw_colored_polygon(gem_points, Color(family_color.r, family_color.g, family_color.b, 0.36 * alpha))
			draw_line(position + Vector2(0.0, -16.0), position + Vector2(0.0, 16.0), Color(1.0, 1.0, 1.0, 0.18 * alpha), 1.6)
			PremiumCanvas.draw_star_sparkle(self, position + Vector2(13.0, -13.0), 7.0, Color(1.0, 1.0, 1.0, 0.34 * alpha), ambient_phase + seed, 4)
		"crate_firework":
			var crate_rect := Rect2(position - Vector2(14.0, 14.0), Vector2(28.0, 28.0))
			draw_rect(crate_rect, Color(family_color.r, family_color.g, family_color.b, 0.34 * alpha))
			draw_rect(crate_rect, Color(ink.r, ink.g, ink.b, 0.20 * alpha), false, 1.6)
			draw_line(crate_rect.position, crate_rect.end, Color(ink.r, ink.g, ink.b, 0.16 * alpha), 1.4)
			draw_line(crate_rect.position + Vector2(crate_rect.size.x, 0.0), crate_rect.position + Vector2(0.0, crate_rect.size.y), Color(ink.r, ink.g, ink.b, 0.14 * alpha), 1.4)
			PremiumCanvas.draw_comic_burst(self, position, 10.0, 24.0, Color(trim.r, trim.g, trim.b, 0.12 * alpha), 7, ambient_phase + seed)
		_:
			PremiumCanvas.draw_premium_coin(self, position, 8.0, Color(family_color.r, family_color.g, family_color.b, 0.62 * alpha), Color(1.0, 1.0, 1.0, 0.38 * alpha), ambient_phase + seed)
	if seed % 4 == 0:
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			_wrap_index(atlas_seed + seed * 13, 180),
			Rect2(position.x - 13.0, position.y - 13.0, 26.0, 26.0),
			Color(1.0, 1.0, 1.0, 0.18 * alpha)
		)


func _draw_combo_ladder_meter(accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if board.is_empty():
		return
	var remembered_combo: int = highest_combo if combo_feedback_timer > 0.0 else 0
	var ladder_count: int = mini(8, maxi(combo_streak, remembered_combo))
	if ladder_count < 2:
		return
	var t := clampf(0.42 + combo_feedback_timer / 0.58, 0.0, 1.0)
	var meter_rect := Rect2(146.0, 1352.0, 788.0, 54.0)
	draw_rect(Rect2(meter_rect.position + Vector2(5.0, 7.0), meter_rect.size), Color(0.0, 0.0, 0.0, 0.13 * t))
	draw_rect(meter_rect, Color(panel.r, panel.g, panel.b, 0.58 * t))
	draw_rect(meter_rect, Color(trim.r, trim.g, trim.b, 0.32 * t), false, 2.5)
	PremiumCanvas.draw_gloss_sweep(self, meter_rect, Color(1.0, 1.0, 1.0, 0.08 * t), ambient_phase * 1.2, 220.0)
	for pip in range(8):
		var pip_center := meter_rect.position + Vector2(44.0 + float(pip) * 98.0, 27.0)
		var filled := pip < ladder_count
		var fill_color: Color = Color("ffc857") if filled else Color(ink.r, ink.g, ink.b, 0.10)
		draw_circle(pip_center, 13.0 if filled else 8.0, Color(fill_color.r, fill_color.g, fill_color.b, (0.52 if filled else 0.24) * t))
		if filled:
			draw_arc(pip_center, 20.0 + sin(ambient_phase * 4.0 + pip) * 2.0, 0.0, TAU, 20, Color(accent.r, accent.g, accent.b, 0.22 * t), 2.0)
			if pip % 3 == 2:
				var stamp_rect := Rect2(pip_center.x - 18.0, pip_center.y - 18.0, 36.0, 36.0)
				draw_rect(stamp_rect, Color(1.0, 1.0, 1.0, 0.20 * t))
				draw_rect(stamp_rect, Color(trim.r, trim.g, trim.b, 0.34 * t), false, 1.6)
	if last_combo_bonus > 0 and combo_feedback_timer > 0.0:
		var coin_count: int = mini(5, maxi(1, int(float(last_combo_bonus) / 10.0)))
		for coin in range(coin_count):
			var coin_pos := meter_rect.position + Vector2(meter_rect.size.x - 40.0 - float(coin) * 24.0, 28.0 - sin(ambient_phase * 3.0 + coin) * 6.0)
			PremiumCanvas.draw_premium_coin(self, coin_pos, 7.0, Color("ffc857", 0.66 * t), Color(1.0, 1.0, 1.0, 0.44 * t), ambient_phase + coin)


func _draw_order_completion_burst(accent: Color, trim: Color, ink: Color) -> void:
	if order_feedback_timer <= 0.0 or board.is_empty():
		return
	var t := clampf(order_feedback_timer / 0.82, 0.0, 1.0)
	var center := order_feedback_center + Vector2(0.0, -22.0 - (1.0 - t) * 24.0)
	var tier_color := _tier_color(max(last_order_feedback_tier, 1))
	PremiumCanvas.draw_radial_glow(self, center, 118.0 + (1.0 - t) * 52.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.18 * t), 7)
	PremiumCanvas.draw_comic_burst(self, center, 38.0, 104.0 + (1.0 - t) * 44.0, Color("b8ff65", 0.18 * t), 16, ambient_phase * 1.5)
	var ticket_rect := Rect2(center - Vector2(64.0, 36.0), Vector2(128.0, 72.0))
	draw_rect(Rect2(ticket_rect.position + Vector2(7.0, 9.0), ticket_rect.size), Color(0.0, 0.0, 0.0, 0.16 * t))
	draw_rect(ticket_rect, Color(1.0, 1.0, 1.0, 0.54 * t))
	draw_rect(ticket_rect, Color(trim.r, trim.g, trim.b, 0.46 * t), false, 3.0)
	for line in range(3):
		draw_rect(Rect2(ticket_rect.position.x + 18.0, ticket_rect.position.y + 18.0 + float(line) * 16.0, 58.0 + float(line) * 12.0, 5.0), Color(ink.r, ink.g, ink.b, 0.18 * t))
	for sparkle in range(6):
		var angle := float(sparkle) * TAU / 6.0 + ambient_phase * 0.18
		var sparkle_pos := center + Vector2(cos(angle), sin(angle)) * (70.0 + (1.0 - t) * 36.0)
		PremiumCanvas.draw_premium_coin(self, sparkle_pos, 7.0 + float(sparkle % 2) * 2.0, Color(accent.r, accent.g, accent.b, 0.62 * t), Color(1.0, 1.0, 1.0, 0.42 * t), ambient_phase + sparkle)


func _draw_market_cinematic_pulse(accent: Color, trim: Color, ink: Color) -> void:
	if market_pulse_timer <= 0.0:
		return
	var t := clampf(market_pulse_timer, 0.0, 1.0)
	var pulse_color := market_pulse_color
	var center := Vector2(540.0, 916.0)
	if market_pulse_kind == "shop":
		center = Vector2(828.0, 232.0)
		pulse_color = Color("b8ff65")
	elif market_pulse_kind == "fail":
		center = Vector2(540.0, 838.0)
		pulse_color = Color("ff6b57")
	elif market_pulse_kind == "combo":
		center = Vector2(896.0, 438.0)
		pulse_color = Color("ffc857")
	elif market_pulse_kind == "album":
		center = album_stamp_center if album_stamp_center != Vector2.ZERO else Vector2(540.0, 336.0)
		pulse_color = Color("ff5fd2")
	PremiumCanvas.draw_radial_glow(self, center, 150.0 + (1.0 - t) * 92.0, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.18 * t), 8)
	PremiumCanvas.draw_comic_burst(self, center, 46.0, 150.0 + (1.0 - t) * 84.0, Color(pulse_color.r, pulse_color.g, pulse_color.b, 0.18 * t), 16, ambient_phase * 1.7)
	for receipt in range(6):
		var angle := -PI * 0.82 + float(receipt) * PI / 5.0
		var distance := 70.0 + (1.0 - t) * 130.0 + float(receipt % 2) * 18.0
		var rect := Rect2(center + Vector2(cos(angle), sin(angle)) * distance - Vector2(19.0, 26.0), Vector2(38.0, 52.0))
		draw_rect(Rect2(rect.position + Vector2(3.0, 5.0), rect.size), Color(0.0, 0.0, 0.0, 0.10 * t))
		draw_rect(rect, Color(1.0, 1.0, 1.0, 0.48 * t))
		draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.36 * t), false, 2.0)
		draw_rect(Rect2(rect.position + Vector2(8.0, 12.0), Vector2(22.0, 4.0)), Color(ink.r, ink.g, ink.b, 0.18 * t))
		draw_rect(Rect2(rect.position + Vector2(8.0, 26.0), Vector2(18.0, 4.0)), Color(accent.r, accent.g, accent.b, 0.22 * t))
	for ray in range(8):
		var ray_angle := float(ray) * TAU / 8.0 + ambient_phase * 0.4
		var p0 := center + Vector2(cos(ray_angle), sin(ray_angle)) * 62.0
		var p1 := center + Vector2(cos(ray_angle), sin(ray_angle)) * (132.0 + (1.0 - t) * 62.0)
		var ray_color := accent if ray % 2 == 0 else trim
		draw_line(p0, p1, Color(ray_color.r, ray_color.g, ray_color.b, 0.16 * t), 4.0)


func _draw_shop_upgrade_awning(accent: Color, trim: Color, ink: Color) -> void:
	var level := _shop_level()
	var awning_rect := Rect2(704.0, 196.0, 248.0, 72.0)
	draw_rect(Rect2(awning_rect.position + Vector2(8.0, 10.0), awning_rect.size), Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(awning_rect, Color(trim.r, trim.g, trim.b, 0.18 + minf(float(level) * 0.025, 0.22)))
	draw_rect(awning_rect, Color(accent.r, accent.g, accent.b, 0.40), false, 3.0)
	for flap in range(5):
		var x := awning_rect.position.x + float(flap) * awning_rect.size.x / 5.0
		var flap_color := accent if flap % 2 == 0 else trim
		draw_rect(Rect2(x, awning_rect.end.y - 22.0, awning_rect.size.x / 5.0 + 1.0, 22.0), Color(flap_color.r, flap_color.g, flap_color.b, 0.22 + minf(float(level) * 0.018, 0.16)))
	for lamp in range(clampi(level, 0, 8)):
		var center := awning_rect.position + Vector2(22.0 + float(lamp) * 26.0, 18.0 + sin(ambient_phase * 2.0 + lamp) * 2.0)
		PremiumCanvas.draw_radial_glow(self, center, 18.0, Color("ffc857", 0.16), 4)
		draw_circle(center, 4.0, Color("ffc857", 0.72))
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		(140 + level * 7) % 180,
		Rect2(awning_rect.position.x + 190.0, awning_rect.position.y + 10.0, 44.0, 44.0),
		Color(1.0, 1.0, 1.0, 0.48)
	)


func _draw_collection_album_shelf(accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	var album := _saved_dict("collection_album")
	if album.is_empty() and run_album_stamps.is_empty():
		return
	var page_keys := album.keys()
	var shelf_rect := Rect2(112.0, 274.0, 530.0, 74.0)
	draw_rect(Rect2(shelf_rect.position + Vector2(6.0, 8.0), shelf_rect.size), Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(shelf_rect, Color(panel.r, panel.g, panel.b, 0.70))
	draw_rect(shelf_rect, Color(trim.r, trim.g, trim.b, 0.28), false, 2.0)
	var slot := 0
	var saved_slot_limit := 3 if not run_album_stamps.is_empty() else 6
	var saved_limit: int = mini(page_keys.size(), saved_slot_limit)
	for index in range(saved_limit):
		var page: Dictionary = album.get(page_keys[page_keys.size() - 1 - index], {})
		var tier: int = int(page.get("tier", 1))
		var district: int = int(page.get("district", 1))
		var atlas_cell: int = int(page.get("atlas_cell", (district * 17 + tier * 13 + index * 7) % 180))
		var stamp_count: int = int(page.get("stamp_count", 0))
		var card_rect := Rect2(shelf_rect.position.x + 18.0 + float(slot) * 82.0, shelf_rect.position.y + 10.0, 58.0, 52.0)
		var color := _tier_color(maxi(1, tier))
		draw_rect(Rect2(card_rect.position + Vector2(4.0, 5.0), card_rect.size), Color(0.0, 0.0, 0.0, 0.10))
		draw_rect(card_rect, Color(color.r, color.g, color.b, 0.36))
		draw_rect(card_rect, Color(accent.r, accent.g, accent.b, 0.30), false, 2.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			atlas_cell,
			card_rect.grow(-8.0),
			Color(1.0, 1.0, 1.0, 0.38)
		)
		for pip in range(clampi(maxi(tier, stamp_count), 1, 5)):
			draw_circle(card_rect.position + Vector2(12.0 + float(pip) * 8.0, card_rect.size.y - 8.0), 2.4, Color(ink.r, ink.g, ink.b, 0.38))
		slot += 1
	var live_keys := run_album_stamps.keys()
	var live_limit: int = mini(live_keys.size(), 6 - slot)
	for live_index in range(live_limit):
		var stamp_key := str(live_keys[live_keys.size() - 1 - live_index])
		var stamp: Dictionary = run_album_stamps.get(stamp_key, {})
		var tier: int = int(stamp.get("tier", 1))
		var rarity: int = int(stamp.get("rarity", 1))
		var atlas_cell: int = int(stamp.get("atlas_cell", 0))
		var card_rect := Rect2(shelf_rect.position.x + 18.0 + float(slot) * 82.0, shelf_rect.position.y + 10.0, 58.0, 52.0)
		var color := _tier_color(maxi(1, tier))
		draw_rect(Rect2(card_rect.position + Vector2(4.0, 5.0), card_rect.size), Color(0.0, 0.0, 0.0, 0.12))
		draw_rect(card_rect, Color(color.r, color.g, color.b, 0.42))
		draw_rect(card_rect, Color("ffc857", 0.46), false, 2.4)
		draw_arc(card_rect.get_center(), 30.0 + sin(ambient_phase * 3.0 + float(live_index)) * 2.0, -PI * 0.2, PI * 1.42, 24, Color(trim.r, trim.g, trim.b, 0.38), 2.0)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			atlas_cell,
			card_rect.grow(-7.0),
			Color(1.0, 1.0, 1.0, 0.54)
		)
		for pip in range(clampi(rarity, 1, 5)):
			draw_circle(card_rect.position + Vector2(12.0 + float(pip) * 8.0, card_rect.size.y - 8.0), 2.6, Color("ffc857", 0.58))
		slot += 1


func _draw_album_stamp_feedback(accent: Color, trim: Color, ink: Color) -> void:
	if album_stamp_timer <= 0.0:
		return
	var t := clampf(album_stamp_timer / 0.78, 0.0, 1.0)
	var center := album_stamp_center
	if center == Vector2.ZERO:
		center = Vector2(540.0, 336.0)
	var tier: int = maxi(last_album_stamp_tier, 1)
	var profile: Dictionary = _merge_item_profile(tier, maxi(last_merge_index, 0))
	var tier_color := _tier_color(tier)
	PremiumCanvas.draw_radial_glow(self, center, 112.0 + (1.0 - t) * 54.0, Color(tier_color.r, tier_color.g, tier_color.b, 0.20 * t), 7)
	PremiumCanvas.draw_comic_burst(self, center, 42.0, 126.0 + (1.0 - t) * 52.0, Color(accent.r, accent.g, accent.b, 0.18 * t), 15, ambient_phase)
	var stamp_rect := Rect2(center.x - 56.0, center.y - 98.0 - (1.0 - t) * 22.0, 112.0, 86.0)
	draw_rect(Rect2(stamp_rect.position + Vector2(7.0, 9.0), stamp_rect.size), Color(0.0, 0.0, 0.0, 0.14 * t))
	draw_rect(stamp_rect, Color(1.0, 1.0, 1.0, 0.54 * t))
	draw_rect(stamp_rect, Color(trim.r, trim.g, trim.b, 0.46 * t), false, 3.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		int(profile.get("atlas_cell", 0)),
		stamp_rect.grow(-18.0),
		Color(1.0, 1.0, 1.0, 0.60 * t)
	)
	for ray in range(8):
		var angle := float(ray) * TAU / 8.0 + ambient_phase * 0.3
		var p0 := center + Vector2(cos(angle), sin(angle)) * 64.0
		var p1 := center + Vector2(cos(angle), sin(angle)) * (112.0 + (1.0 - t) * 42.0)
		var ray_color := trim if ray % 2 == 0 else accent
		draw_line(p0, p1, Color(ray_color.r, ray_color.g, ray_color.b, 0.18 * t), 3.0)
	for sparkle in range(5):
		var sparkle_angle := float(sparkle) * TAU / 5.0 - ambient_phase * 0.22
		var sparkle_pos := center + Vector2(cos(sparkle_angle), sin(sparkle_angle)) * (82.0 + float(sparkle % 2) * 15.0)
		PremiumCanvas.draw_star_sparkle(self, sparkle_pos, 8.0, Color("ffc857", 0.40 * t), ambient_phase + sparkle, 4)


func _draw_order_coach_counter(accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	var milestones := _saved_string_array("order_milestones")
	if milestones.is_empty():
		return
	var counter_rect := Rect2(664.0, 282.0, 286.0, 58.0)
	draw_rect(Rect2(counter_rect.position + Vector2(6.0, 8.0), counter_rect.size), Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(counter_rect, Color(panel.r, panel.g, panel.b, 0.76))
	draw_rect(counter_rect, Color(accent.r, accent.g, accent.b, 0.32), false, 2.0)
	for index in range(mini(milestones.size(), 5)):
		var milestone := str(milestones[milestones.size() - 1 - index])
		var seed: int = abs(milestone.hash())
		var ticket_rect := Rect2(counter_rect.position.x + 16.0 + float(index) * 52.0, counter_rect.position.y + 11.0, 38.0, 36.0)
		draw_rect(ticket_rect, Color(trim.r, trim.g, trim.b, 0.20 + float(index) * 0.025))
		draw_rect(ticket_rect, Color(ink.r, ink.g, ink.b, 0.20), false, 1.5)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(seed + index * 19) % 180,
			ticket_rect.grow(-7.0),
			Color(1.0, 1.0, 1.0, 0.34)
		)
		if index == 0:
			PremiumCanvas.draw_star_sparkle(self, ticket_rect.position + Vector2(31.0, 7.0), 7.0, Color(accent.r, accent.g, accent.b, 0.24), ambient_phase, 4)


func _draw_order_note_cards(accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	var notes := _saved_string_array("order_notes")
	if notes.is_empty():
		return
	var note_rect := Rect2(112.0, 352.0, 840.0, 44.0)
	draw_rect(Rect2(note_rect.position + Vector2(5.0, 6.0), note_rect.size), Color(0.0, 0.0, 0.0, 0.10))
	draw_rect(note_rect, Color(panel.r, panel.g, panel.b, 0.66))
	draw_rect(note_rect, Color(trim.r, trim.g, trim.b, 0.24), false, 2.0)
	for index in range(mini(notes.size(), 6)):
		var note_id := str(notes[notes.size() - 1 - index])
		var seed: int = abs(note_id.hash())
		var chip_rect := Rect2(note_rect.position.x + 18.0 + float(index) * 132.0, note_rect.position.y + 8.0, 104.0, 28.0)
		draw_rect(chip_rect, Color(accent.r, accent.g, accent.b, 0.12 + float(index) * 0.018))
		draw_rect(chip_rect, Color(ink.r, ink.g, ink.b, 0.18), false, 1.2)
		PremiumCanvas.draw_atlas_cell(
			self,
			production_atlas,
			PRODUCTION_ATLAS_COLUMNS,
			PRODUCTION_ATLAS_CELL_SIZE,
			(seed + index * 37) % 180,
			Rect2(chip_rect.position.x + 6.0, chip_rect.position.y + 4.0, 20.0, 20.0),
			Color(1.0, 1.0, 1.0, 0.30)
		)
		draw_line(chip_rect.position + Vector2(34.0, 14.0), chip_rect.position + Vector2(88.0, 14.0), Color(trim.r, trim.g, trim.b, 0.22), 3.0)


func _draw_story_arc_card(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var chapter_index: int = int(stage.get("story_chapter_index", 1))
	var seed: int = int(stage.get("story_card_icon_seed", chapter_index * 131))
	var rect := Rect2(112.0, 404.0, 360.0, 52.0)
	draw_rect(Rect2(rect.position + Vector2(5.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.11))
	draw_rect(rect, Color(panel.r, panel.g, panel.b, 0.70))
	draw_rect(rect, Color(accent.r, accent.g, accent.b, 0.28), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 180,
		Rect2(rect.position.x + 9.0, rect.position.y + 7.0, 38.0, 38.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for receipt in range(6):
		var filled := receipt < clampi(chapter_index % 7, 1, 6)
		var x := rect.position.x + 68.0 + float(receipt) * 44.0
		draw_rect(Rect2(x, rect.position.y + 14.0, 26.0, 10.0), Color(trim.r, trim.g, trim.b, 0.32 if filled else 0.10))
		draw_rect(Rect2(x, rect.position.y + 31.0, 32.0, 5.0), Color(ink.r, ink.g, ink.b, 0.12 + float(receipt % 2) * 0.04))
	PremiumCanvas.draw_premium_coin(self, rect.position + Vector2(334.0, 26.0), 10.0, Color("ffc857", 0.48), Color(1.0, 1.0, 1.0, 0.40), ambient_phase + chapter_index)


func _draw_store_showcase_marker(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var slot: int = int(stage.get("store_showcase_slot", 1))
	var priority: int = int(stage.get("store_showcase_priority", 0))
	var marker_rect := Rect2(374.0, 206.0, 286.0, 58.0)
	draw_rect(Rect2(marker_rect.position + Vector2(6.0, 8.0), marker_rect.size), Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(marker_rect, Color(panel.r, panel.g, panel.b, 0.70))
	draw_rect(marker_rect, Color(trim.r, trim.g, trim.b, 0.42 if priority > 0 else 0.26), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		(int(stage.get("stage_id", 1)) * 11 + slot * 23) % 180,
		Rect2(marker_rect.position.x + 12.0, marker_rect.position.y + 8.0, 42.0, 42.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for pip in range(5):
		var filled := pip < slot
		var x := marker_rect.position.x + 76.0 + float(pip) * 36.0
		draw_rect(Rect2(x, marker_rect.position.y + 22.0, 22.0, 10.0), Color(accent.r, accent.g, accent.b, 0.34 if filled else 0.10))
	if priority > 0:
		PremiumCanvas.draw_premium_coin(self, marker_rect.position + Vector2(260.0, 28.0), 11.0, Color("ffc857", 0.64), Color(1.0, 1.0, 1.0, 0.45), ambient_phase)


func _draw_market_setpiece_identity(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var intensity: int = clampi(int(stage.get("setpiece_intensity", 3)), 1, 6)
	var icon_seed: int = int(stage.get("setpiece_icon_seed", int(stage.get("stage_id", 1)) * 23))
	var palette_slot: int = int(stage.get("setpiece_palette_slot", 1))
	var pattern: String = str(stage.get("setpiece_pattern_id", "receipt_ribbon"))
	var signal_colors: Array[Color] = [accent, trim, Color("ffc857"), Color("b8ff65"), Color("ff6b57"), Color("57e3ff")]
	var signal_color: Color = signal_colors[(palette_slot - 1) % signal_colors.size()]
	var rect := Rect2(502.0, 404.0, 434.0, 52.0)
	draw_rect(Rect2(rect.position + Vector2(5.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.11))
	draw_rect(rect, Color(panel.r, panel.g, panel.b, 0.70))
	draw_rect(rect, Color(signal_color.r, signal_color.g, signal_color.b, 0.28), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		icon_seed % 180,
		Rect2(rect.position.x + 10.0, rect.position.y + 7.0, 38.0, 38.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for tag in range(6):
		var filled := tag < intensity
		var tag_rect := Rect2(rect.position.x + 70.0 + float(tag) * 42.0, rect.position.y + 13.0, 26.0, 12.0)
		draw_rect(tag_rect, Color(signal_color.r, signal_color.g, signal_color.b, 0.34 if filled else 0.10))
		draw_rect(Rect2(tag_rect.position.x + 3.0, tag_rect.position.y + 19.0, 20.0, 5.0), Color(ink.r, ink.g, ink.b, 0.13))
		if pattern == "shelf_beacon" and filled:
			draw_line(tag_rect.position + Vector2(13.0, -5.0), tag_rect.position + Vector2(13.0, 17.0), Color(trim.r, trim.g, trim.b, 0.26), 2.0)
		elif pattern == "coupon_glow" and filled:
			draw_circle(tag_rect.get_center(), 7.0, Color(trim.r, trim.g, trim.b, 0.20))
		elif pattern == "queue_stamp" and filled:
			draw_arc(tag_rect.get_center(), 9.0, 0.0, TAU, 16, Color(trim.r, trim.g, trim.b, 0.24), 2.0)
	for ribbon in range(3):
		var y := rect.position.y + 34.0 + float(ribbon) * 4.0
		draw_line(Vector2(rect.position.x + 334.0, y), Vector2(rect.position.x + 402.0, y + sin(ambient_phase * 2.0 + ribbon) * 2.0), Color(signal_color.r, signal_color.g, signal_color.b, 0.16), 2.0)
	PremiumCanvas.draw_premium_coin(self, rect.position + Vector2(410.0, 26.0), 9.0, Color("ffc857", 0.42), Color(1.0, 1.0, 1.0, 0.34), ambient_phase + intensity)


func _draw_mastery_contract_card(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var difficulty: int = clampi(int(stage.get("mastery_difficulty", 2)), 1, 6)
	var slots: int = clampi(int(stage.get("mastery_meter_slots", 5)), 4, 6)
	var seed: int = int(stage.get("mastery_icon_seed", int(stage.get("stage_id", 1)) * 37))
	var pattern: String = str(stage.get("mastery_pattern_id", "receipt_meter"))
	var rect := Rect2(674.0, 206.0, 262.0, 58.0)
	draw_rect(Rect2(rect.position + Vector2(6.0, 8.0), rect.size), Color(0.0, 0.0, 0.0, 0.12))
	draw_rect(rect, Color(panel.r, panel.g, panel.b, 0.70))
	draw_rect(rect, Color(accent.r, accent.g, accent.b, 0.30), false, 2.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 180,
		Rect2(rect.position.x + 10.0, rect.position.y + 8.0, 40.0, 40.0),
		Color(1.0, 1.0, 1.0, 0.34)
	)
	for ticket in range(slots):
		var filled := ticket < difficulty
		var x := rect.position.x + 66.0 + float(ticket) * 30.0
		draw_rect(Rect2(x, rect.position.y + 15.0, 20.0, 13.0), Color(trim.r, trim.g, trim.b, 0.34 if filled else 0.10))
		draw_rect(Rect2(x + 3.0, rect.position.y + 35.0, 16.0, 5.0), Color(ink.r, ink.g, ink.b, 0.12))
		if pattern == "tier_stack" and filled:
			draw_rect(Rect2(x + 5.0, rect.position.y + 9.0, 10.0, 5.0), Color(accent.r, accent.g, accent.b, 0.22))
		elif pattern == "cash_stamp" and filled:
			PremiumCanvas.draw_premium_coin(self, Vector2(x + 10.0, rect.position.y + 10.0), 5.5, Color("ffc857", 0.34), Color(1.0, 1.0, 1.0, 0.28), ambient_phase + ticket)
	if pattern == "receipt_meter":
		for ribbon in range(3):
			draw_line(rect.position + Vector2(214.0, 18.0 + float(ribbon) * 7.0), rect.position + Vector2(246.0, 18.0 + float(ribbon) * 7.0 + sin(ambient_phase + ribbon) * 2.0), Color(accent.r, accent.g, accent.b, 0.18), 2.0)


func _draw_progression_map_strip(stage: Dictionary, accent: Color, trim: Color, ink: Color, panel: Color) -> void:
	if stage.is_empty():
		return
	var progress_value: float = clampf(float(stage.get("progression_arc_progress", 0.0)), 0.0, 1.0)
	var seed: int = int(stage.get("progression_node_seed", int(stage.get("stage_id", 1)) * 53))
	var tier: int = clampi(int(stage.get("progression_node_tier", 1)), 1, 6)
	var pattern: String = str(stage.get("progression_pattern_id", "receipt_lane"))
	var rect := Rect2(112.0, 274.0, 824.0, 34.0)
	draw_rect(Rect2(rect.position + Vector2(5.0, 6.0), rect.size), Color(0.0, 0.0, 0.0, 0.10))
	draw_rect(rect, Color(panel.r, panel.g, panel.b, 0.62))
	draw_rect(rect, Color(trim.r, trim.g, trim.b, 0.24), false, 2.0)
	draw_line(rect.position + Vector2(22.0, 17.0), rect.position + Vector2(rect.size.x - 22.0, 17.0), Color(accent.r, accent.g, accent.b, 0.18), 4.0)
	for node in range(9):
		var ratio := float(node) / 8.0
		var center := rect.position + Vector2(22.0 + ratio * (rect.size.x - 44.0), 17.0)
		var reached := ratio <= progress_value
		draw_rect(Rect2(center.x - 6.0, center.y - 6.0, 12.0, 12.0), Color(trim.r, trim.g, trim.b, 0.34 if reached else 0.10))
		if pattern == "shelf_steps" and reached:
			draw_rect(Rect2(center.x - 8.0, center.y - 13.0, 16.0, 4.0), Color(accent.r, accent.g, accent.b, 0.18))
		elif pattern == "coupon_path" and reached:
			draw_circle(center + Vector2(0.0, -10.0), 3.2, Color("ffc857", 0.24))
	var active_x := rect.position.x + 22.0 + progress_value * (rect.size.x - 44.0)
	PremiumCanvas.draw_atlas_cell(
		self,
		production_atlas,
		PRODUCTION_ATLAS_COLUMNS,
		PRODUCTION_ATLAS_CELL_SIZE,
		seed % 180,
		Rect2(active_x - 14.0, rect.position.y + 3.0, 28.0, 28.0),
		Color(1.0, 1.0, 1.0, 0.26 + float(tier) * 0.02)
	)
	if pattern == "receipt_lane":
		draw_line(rect.position + Vector2(rect.size.x - 62.0, 8.0), rect.position + Vector2(rect.size.x - 26.0, 8.0 + sin(ambient_phase) * 2.0), Color(ink.r, ink.g, ink.b, 0.12), 2.0)
		draw_line(rect.position + Vector2(rect.size.x - 62.0, 24.0), rect.position + Vector2(rect.size.x - 26.0, 24.0 + cos(ambient_phase) * 2.0), Color(ink.r, ink.g, ink.b, 0.10), 2.0)


func _wrap_index(value: int, count: int) -> int:
	if count <= 0:
		return 0
	var wrapped: int = value % count
	if wrapped < 0:
		wrapped += count
	return wrapped


func _merge_item_family_index(value: int, slot: int) -> int:
	var district_id := 1
	if not active_stage.is_empty():
		district_id = int(active_stage.get("district_id", 1))
	elif not preview_stage.is_empty():
		district_id = int(preview_stage.get("district_id", 1))
	var stage_seed := current_stage_id
	if board.is_empty() and preview_stage_id > 0:
		stage_seed = preview_stage_id
	var seed: int = value * 3 + slot * 5 + stage_seed * 7 + district_id * 11
	return _wrap_index(seed, ITEM_FAMILY_IDS.size())


func _merge_item_family_id(value: int, slot: int) -> String:
	return str(ITEM_FAMILY_IDS[_merge_item_family_index(value, slot)])


func _merge_item_profile(value: int, slot: int) -> Dictionary:
	var family_index: int = _merge_item_family_index(value, slot)
	var family_id := str(ITEM_FAMILY_IDS[family_index])
	var district_id := 1
	if not active_stage.is_empty():
		district_id = int(active_stage.get("district_id", 1))
	elif not preview_stage.is_empty():
		district_id = int(preview_stage.get("district_id", 1))
	var rarity: int = clampi(1 + int(floor(float(value) / 2.0)) + district_id % 2, 1, 6)
	var atlas_cell: int = _merge_item_atlas_cell(value, slot)
	var stamp_key := "%s_t%s" % [family_id, value]
	return {
		"family_index": family_index,
		"family_id": family_id,
		"atlas_cell": atlas_cell,
		"rarity": rarity,
		"stamp_key": stamp_key,
	}


func _merge_celebration_profile(stage: Dictionary, tier: int, combo_value: int, board_index: int) -> Dictionary:
	var safe_tier := maxi(tier, 1)
	var safe_combo := maxi(combo_value, 1)
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var goal_type := str(stage.get("goal_type", "target_item"))
	var family := _merge_celebration_family(stage, safe_tier, safe_combo, board_index)
	var stage_position := _wrap_index(stage_id - 1, DISTRICT_MISSION_COUNT) + 1
	var premium_focus := safe_tier >= int(stage.get("goal_item_tier", goal_tier)) or goal_type == "economy_push"
	var combo_focus := safe_combo >= 3
	var intensity := 1.0 + float(safe_tier) * 0.18 + float(safe_combo) * 0.10 + float(district_id) * 0.025
	var particle_count := clampi(MIN_MERGE_CELEBRATION_PARTICLES + safe_tier + safe_combo + stage_position % 4, MIN_MERGE_CELEBRATION_PARTICLES, 22)
	var ribbon_count := clampi(2 + int(floor(float(safe_combo) / 2.0)) + district_id % 3 + (1 if premium_focus else 0), 2, 10)
	var spotlight_count := clampi(2 + district_id % 3 + (1 if combo_focus else 0) + (1 if premium_focus else 0), 2, 7)
	var shelf_depth := clampi(1 + stage_position % 4 + (1 if goal_type == "locked_slots" else 0), 1, 6)
	var atlas_seed := _wrap_index(stage_id * 13 + district_id * 17 + safe_tier * 19 + safe_combo * 23 + board_index * 5, 180)
	return {
		"family": family,
		"particle_count": particle_count,
		"ribbon_count": ribbon_count,
		"spotlight_count": spotlight_count,
		"shelf_depth": shelf_depth,
		"atlas_seed": atlas_seed,
		"district_id": district_id,
		"stage_id": stage_id,
		"goal_type": goal_type,
		"combo_focus": combo_focus,
		"premium_focus": premium_focus,
		"intensity": intensity,
	}


func _merge_celebration_family(stage: Dictionary, tier: int, combo_value: int, board_index: int) -> String:
	var goal_type := str(stage.get("goal_type", "target_item"))
	var stage_id := int(stage.get("stage_id", current_stage_id))
	var district_id := int(stage.get("district_id", 1))
	var stage_position := _wrap_index(stage_id - 1, DISTRICT_MISSION_COUNT) + 1
	if goal_type == "locked_slots":
		return "crate_firework"
	if goal_type == "rush_order":
		return "cart_surge"
	if goal_type == "economy_push":
		return "gem_spark" if combo_value >= 3 else "coupon_chain"
	if goal_type == "move_limit" and combo_value >= 3 and combo_value < 6:
		return "snack_pop"
	if combo_value >= 6:
		return "receipt_rain"
	if stage_position % 5 == 0:
		return "snack_pop"
	if tier >= int(stage.get("goal_item_tier", goal_tier)):
		return "receipt_rain"
	return str(MERGE_CELEBRATION_FAMILIES[_wrap_index(stage_id + district_id * 3 + tier * 5 + combo_value * 7 + board_index, MERGE_CELEBRATION_FAMILIES.size())])


func _merge_celebration_family_color(family: String, accent: Color, trim: Color, tier_color: Color) -> Color:
	match family:
		"receipt_rain":
			return Color("f5f7fc")
		"snack_pop":
			return Color("ff8f57")
		"coupon_chain":
			return trim
		"cart_surge":
			return Color("57e3ff")
		"gem_spark":
			return Color("ff5fd2")
		"crate_firework":
			return Color("b8ff65")
		_:
			return tier_color if tier_color != Color.WHITE else accent


func _merge_item_atlas_cell(value: int, slot: int) -> int:
	var family_index: int = _merge_item_family_index(value, slot)
	var stage_seed := current_stage_id
	if board.is_empty() and preview_stage_id > 0:
		stage_seed = preview_stage_id
	var local_cell: int = _wrap_index(value * 17 + slot * 5 + stage_seed, ITEM_FAMILY_ATLAS_COLUMNS)
	return _wrap_index(family_index * ITEM_FAMILY_ATLAS_COLUMNS + local_cell, 180)


func _merge_shelf_atlas_cell(shelf: int, item: int) -> int:
	return int(abs(current_stage_id * 9 + shelf * 31 + item * 13)) % 180


func _is_album_stamp_known(stamp_key: String) -> bool:
	if stamp_key.is_empty():
		return false
	if run_album_stamps.has(stamp_key):
		return true
	var album := _saved_dict("collection_album")
	for page_id in album.keys():
		var page: Dictionary = album.get(page_id, {})
		if str(page.get("stamp_key", "")) == stamp_key:
			return true
		var stamps_payload: Variant = page.get("stamps", [])
		if stamps_payload is Array:
			for stamp in stamps_payload:
				if str(stamp) == stamp_key:
					return true
	return false


func _register_run_item_discovery(merged_tier: int, board_index: int) -> Dictionary:
	var profile: Dictionary = _merge_item_profile(merged_tier, board_index)
	var stamp_key := str(profile.get("stamp_key", ""))
	if stamp_key.is_empty():
		return profile
	if not run_album_stamps.has(stamp_key):
		run_album_stamps[stamp_key] = {
			"tier": merged_tier,
			"family": str(profile.get("family_id", "receipt")),
			"family_index": int(profile.get("family_index", 0)),
			"atlas_cell": int(profile.get("atlas_cell", 0)),
			"district": int(active_stage.get("district_id", 1)),
			"rarity": int(profile.get("rarity", 1)),
		}
	album_stamp_timer = 0.78
	album_stamp_center = _board_cell_center(board_index)
	last_album_stamp_tier = merged_tier
	last_album_stamp_family = str(profile.get("family_id", "receipt"))
	_start_market_pulse("album", _tier_color(merged_tier), 0.48)
	return profile


func _start_stage(stage_id: int) -> void:
	active_stage = library.get_stage(stage_id)
	if active_stage.is_empty():
		return
	current_stage_id = stage_id
	preview_stage_id = stage_id
	preview_stage = active_stage.duplicate(true)
	SaveBus.set_value("last_stage", stage_id)
	moves_left = int(active_stage.get("move_limit", 20))
	goal_tier = int(active_stage.get("goal_item_tier", 3))
	run_cash = 0
	orders_completed = 0
	merge_count = 0
	combo_streak = 0
	highest_combo = 0
	last_combo_bonus = 0
	combo_feedback_timer = 0.0
	order_feedback_timer = 0.0
	run_album_stamps.clear()
	album_stamp_timer = 0.0
	last_album_stamp_tier = 0
	last_album_stamp_family = "receipt"
	conveyor_audio_timer = 0.18
	selected_index = -1
	board = _build_stage_board(active_stage)
	max_tier_reached = _current_board_max_tier()
	_refresh_stage_selector(stage_id)
	_refresh_board()
	_sync_music()
	_play_stage_start_stinger(active_stage)


func _build_stage_board(stage: Dictionary) -> Array[int]:
	var built: Array[int] = []
	var spawn_cap: int = max(1, int(stage.get("spawn_cap", 2)))
	for index in range(BOARD_SIZE):
		built.append(_spawn_tier_from_seed(int(stage.get("stage_id", 1)), index, 0, spawn_cap))
	for slot in range(int(stage.get("locked_slots", 0))):
		built[BOARD_SIZE - 1 - slot] = -1
	return built


func _spawn_tier(index: int) -> int:
	return _spawn_tier_from_seed(current_stage_id, index, merge_count + moves_left, int(active_stage.get("spawn_cap", 2)))


func _spawn_tier_from_seed(stage_id: int, index: int, salt: int, spawn_cap: int) -> int:
	var bounded_cap: int = max(spawn_cap, 1)
	return 1 + int((stage_id * 11 + index * 7 + salt * 5) % bounded_cap)


func _restart_current_stage() -> void:
	if current_stage_id <= 0:
		return
	_play_sfx("ui_confirm")
	_pulse_haptic(12)
	_start_stage(current_stage_id)


func _on_start_pressed() -> void:
	if stage_selector.get_item_count() == 0:
		return
	_play_sfx("ui_confirm")
	_pulse_haptic(12)
	_start_stage(stage_selector.get_selected_id())


func _on_shop_pressed() -> void:
	if not board.is_empty():
		return
	var cost := _shop_upgrade_cost()
	var cash := int(SaveBus.get_value("cash", 0))
	if cash < cost:
		notice_key = "merge.shop.need_cash"
		notice_params = {
			"cost": cost,
			"cash": cash,
			"level": _shop_level(),
		}
		_play_sfx("ui_back")
		_pulse_haptic(28)
		_trigger_flash(Color("ff6b57"), 0.10)
		_refresh_board()
		return
	SaveBus.set_value("cash", cash - cost)
	SaveBus.set_value("shop_level", _shop_level() + 1)
	notice_key = "merge.shop.upgraded"
	notice_params = {
		"level": _shop_level(),
		"merge_bonus": _shop_merge_bonus(),
		"combo_bonus": _shop_combo_bonus(),
	}
	_play_sfx("merge_event_booth")
	_pulse_haptic(36, true)
	_start_market_pulse("shop", Color("b8ff65"), 0.92)
	_trigger_flash(Color("b8ff65"), 0.14)
	_refresh_board()


func _on_cell_pressed(index: int) -> void:
	if board.is_empty() or board[index] < 0:
		return
	if selected_index == -1:
		selected_index = index
		_pulse_haptic(8)
		_refresh_board()
		return
	if selected_index == index:
		selected_index = -1
		_pulse_haptic(7)
		_refresh_board()
		return
	if not _is_adjacent(selected_index, index):
		selected_index = index
		_pulse_haptic(8)
		_refresh_board()
		return
	if board[selected_index] != board[index]:
		selected_index = index
		_pulse_haptic(10)
		_refresh_board()
		return

	var merged_tier := board[index] + 1
	board[index] = merged_tier
	board[selected_index] = _spawn_tier(selected_index)
	last_merge_index = index
	last_merge_tier = merged_tier
	merge_feedback_timer = 0.34
	selected_index = -1
	moves_left -= 1
	merge_count += 1
	combo_streak += 1
	highest_combo = max(highest_combo, combo_streak)
	max_tier_reached = max(max_tier_reached, merged_tier)
	var discovery_profile: Dictionary = _register_run_item_discovery(merged_tier, index)
	var merge_cash := _merge_cash_value(merged_tier)
	var combo_bonus := _merge_combo_bonus(merged_tier)
	run_cash += merge_cash + combo_bonus
	_pulse_haptic(16)
	_play_sfx("merge_package_unwrap")
	_play_sfx("merge_pop")
	_start_market_pulse("merge", _tier_color(merged_tier), 0.34 + float(int(discovery_profile.get("rarity", 1))) * 0.018)
	_trigger_flash(_tier_color(merged_tier), 0.08)
	if combo_bonus > 0:
		last_combo_bonus = combo_bonus
		combo_feedback_timer = 0.58
		_start_market_pulse("combo", Color("ffc857"), 0.72)
		_trigger_flash(Color("ffc857"), 0.11)
		_pulse_haptic(34, true)
		_play_sfx("merge_event_booth" if combo_streak >= 3 or _goal_type() == "rush_order" else "merge_combo")

	var orders_before := orders_completed
	if _goal_type() == "rush_order" and merged_tier >= max(goal_tier - 1, 2):
		orders_completed = min(orders_completed + 1, int(active_stage.get("rush_orders", 0)))
		if orders_completed > orders_before:
			order_feedback_timer = 0.82
			order_feedback_center = _board_cell_center(index)
			last_order_feedback_tier = merged_tier
			_start_market_pulse("order", Color("b8ff65"), 0.64)
			_pulse_haptic(30)
			_play_sfx("merge_receipt_print")
			if combo_bonus <= 0:
				_play_sfx("merge_event_booth")

	if _goal_type() == "locked_slots":
		_process_locked_unlocks()

	if _mission_complete():
		_win_stage()
		return
	if moves_left <= 0:
		_fail_stage()
		return
	_refresh_board()


func _merge_cash_value(merged_tier: int) -> int:
	return merged_tier * 8 + int(active_stage.get("district_id", 1)) * 3 + _shop_merge_bonus()


func _merge_combo_bonus(merged_tier: int) -> int:
	if combo_streak < 3:
		return 0
	if combo_streak % 3 != 0:
		return 0
	var district_id := int(active_stage.get("district_id", 1))
	return 6 + district_id * 3 + merged_tier * 4 + combo_streak + _shop_combo_bonus()


func _shop_level() -> int:
	return int(SaveBus.get_value("shop_level", 0))


func _shop_upgrade_cost() -> int:
	var level := _shop_level()
	return 120 + level * 85 + int(pow(float(level), 2.0)) * 20


func _shop_merge_bonus() -> int:
	return _shop_level() * 3


func _shop_combo_bonus() -> int:
	return _shop_level() * 5


func _process_locked_unlocks() -> void:
	var unlock_goal: int = max(1, int(active_stage.get("unlock_merge_goal", 2)))
	if merge_count % unlock_goal != 0:
		return
	if _remaining_locked_slots() <= 0:
		return
	_unlock_one_locked_slot()


func _unlock_one_locked_slot() -> void:
	for index in range(board.size() - 1, -1, -1):
		if board[index] == -1:
			board[index] = _spawn_tier_from_seed(current_stage_id, index, merge_count + 9, int(active_stage.get("spawn_cap", 2)))
			return


func _remaining_locked_slots() -> int:
	var locked := 0
	for value in board:
		if value < 0:
			locked += 1
	return locked


func _current_board_max_tier() -> int:
	var best := 1
	for value in board:
		if value > best:
			best = value
	return best


func _mission_complete() -> bool:
	if max_tier_reached < goal_tier:
		return false

	match _goal_type():
		"move_limit":
			return moves_left >= int(active_stage.get("reserve_moves_required", 0))
		"locked_slots":
			return _remaining_locked_slots() == 0
		"rush_order":
			return orders_completed >= int(active_stage.get("rush_orders", 0))
		"economy_push":
			return run_cash >= int(active_stage.get("cash_target", 0))
		_:
			return true


func _goal_type() -> String:
	return str(active_stage.get("goal_type", "target_item"))


func _win_stage() -> void:
	var base_cash_reward := int(active_stage.get("reward_cash", 50))
	var bonus_cash_reward := int(active_stage.get("bonus_cash_reward", 0))
	var ticket_reward := int(active_stage.get("reward_tickets", 0))
	var total_cash_reward := base_cash_reward + bonus_cash_reward
	SaveBus.set_value("cash", int(SaveBus.get_value("cash", 0)) + total_cash_reward)
	SaveBus.set_value("tickets", int(SaveBus.get_value("tickets", 0)) + ticket_reward)
	_store_stage_result(current_stage_id)
	var next_note: String = _record_merge_order_note(active_stage, true)
	var unlocked_rewards := _claim_completed_district_rewards()
	SaveBus.bump_to_stage(min(current_stage_id + 1, library.stage_count()))

	if unlocked_rewards.is_empty():
		notice_key = "merge.info.cleared"
		notice_params = {
			"cash": base_cash_reward,
			"bonus": bonus_cash_reward,
			"tickets": ticket_reward,
			"run_cash": run_cash,
			"max_tier": max_tier_reached,
			"combo": highest_combo,
			"next": next_note,
		}
	else:
		var reward_info: Dictionary = unlocked_rewards[0]
		notice_key = "merge.info.district_reward"
		notice_params = {
			"district": int(reward_info.get("district_id", active_stage.get("district_id", 1))),
			"cash": base_cash_reward,
			"bonus": bonus_cash_reward,
			"tickets": ticket_reward,
			"skin": _reward_board_skin_name(str(reward_info.get("skin", ""))),
			"badge": _reward_badge_name(str(reward_info.get("badge", ""))),
			"combo": highest_combo,
			"next": next_note,
		}

	_refresh_stage_selector(min(current_stage_id + 1, library.stage_count()))
	_play_sfx("merge_receipt_print")
	_play_sfx("merge_win")
	_pulse_haptic(48, true)
	_start_market_pulse("win", Color("b8ff65"), 1.0)
	_trigger_flash(Color("b8ff65"), 0.16)
	_show_menu()


func _fail_stage() -> void:
	var next_note: String = _record_merge_order_note(active_stage, false)
	notice_key = "merge.info.failed"
	notice_params = {
		"max_tier": max_tier_reached,
		"run_cash": run_cash,
		"rush": orders_completed,
		"target": int(active_stage.get("rush_orders", 0)),
		"combo": highest_combo,
		"next": next_note,
	}
	_play_sfx("ui_back")
	_pulse_haptic(62, true)
	_start_market_pulse("fail", Color("ff6b57"), 1.0)
	_trigger_flash(Color("ff6b57"), 0.16)
	_refresh_stage_selector(current_stage_id)
	_show_menu()


func _refresh_stage_selector(preferred_stage_id: int = -1) -> void:
	stage_selector.clear()
	var unlocked := int(SaveBus.get_value("highest_stage", 1))
	var progression_key := "progression_node_label_tr" if LocaleBus.get_locale() == "tr" else "progression_node_label_en"
	for stage in library.stage_list():
		var stage_id := int(stage.get("stage_id", 1))
		if stage_id > unlocked:
			break
		var best_tier := _get_best_tier(stage_id)
		stage_selector.add_item(
			"%s | %s | T%s | %s | %s"
			% [
				stage.get("display_name", ""),
				_translate_goal_type(str(stage.get("goal_type", "target_item"))),
				best_tier,
				_selector_goal_badge(stage),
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
	if board.is_empty():
		_refresh_board()


func _refresh_board() -> void:
	start_button.text = _t("common.button.start_mission")
	reset_button.text = _t("common.button.reset_mission")
	shop_button.text = _t("merge.shop.button")
	shop_button.disabled = not board.is_empty()
	language_button.text = _t(
		"common.language_toggle",
		{"locale": _t("common.locale.%s" % LocaleBus.get_locale())}
	)
	title_label.text = _t("merge.title")
	_apply_ui_theme(active_stage if not board.is_empty() else preview_stage)
	_refresh_feedback_buttons()

	if board.is_empty():
		status_label.text = _t(
			"merge.menu.status",
		{
			"cash": int(SaveBus.get_value("cash", 0)),
			"tickets": int(SaveBus.get_value("tickets", 0)),
			"cleared": _completed_district_count(),
			"total": int(library.config.get("district_count", 8)),
			"boards": _saved_string_array("unlocked_board_skins").size(),
			"badges": _saved_string_array("unlocked_badges").size(),
			"shop": _shop_level(),
			"album": _album_page_count(),
			"milestones": _saved_string_array("order_milestones").size(),
		}
	)
		goal_label.text = _build_menu_text()
	else:
		status_label.text = _t(
			"merge.status.play",
			{
				"cash": int(SaveBus.get_value("cash", 0)),
				"tickets": int(SaveBus.get_value("tickets", 0)),
				"run_cash": run_cash,
				"moves": moves_left,
				"max_tier": max_tier_reached,
				"combo": combo_streak,
			}
		)
		goal_label.text = _build_active_goal_text()

	for index in range(cell_buttons.size()):
		var button := cell_buttons[index]
		if board.is_empty():
			button.text = ""
			button.modulate = Color.WHITE
			button.scale = Vector2.ONE
			_style_cell_button(button, _district_palette(preview_stage), 0, false, false)
			continue
		var value := board[index]
		if value < 0:
			button.text = ""
			button.modulate = Color("666a78")
			_style_cell_button(button, _district_palette(active_stage), 0, false, true)
		else:
			button.text = ""
			button.modulate = _tier_color(value)
			_style_cell_button(button, _district_palette(active_stage), value, index == selected_index, false)
		_apply_cell_button_motion(button, index)
		queue_redraw()


func _build_menu_text() -> String:
	var lines: Array[String] = []
	lines.append(_t(notice_key, notice_params))
	if not preview_stage.is_empty():
		lines.append(
			_t(
				"merge.preview.detail",
				{
					"mission": preview_stage.get("display_name", "D1-01"),
					"district": _district_text(int(preview_stage.get("district_id", 1))),
					"goal_type": _translate_goal_type(str(preview_stage.get("goal_type", "target_item"))),
					"goal": int(preview_stage.get("goal_item_tier", 2)),
					"moves": int(preview_stage.get("move_limit", 25)),
					"spawn_cap": int(preview_stage.get("spawn_cap", 2)),
					"badge": _selector_goal_badge(preview_stage),
					"best": _best_summary(int(preview_stage.get("stage_id", 1))),
				}
			)
		)
		lines.append(_preview_reward_line(preview_stage))
		lines.append(_shop_status_line())
		lines.append(_album_feature_line())
		lines.append(_order_milestone_line())
		lines.append(_order_note_line())
		lines.append(_menu_loadout_line())
		lines.append(_stage_brief_text(preview_stage))
	return "\n".join(lines)


func _build_active_goal_text() -> String:
	var stage := active_stage
	var goal_type := _goal_type()
	var base_lines: Array[String] = []
	base_lines.append(
		_t(
			"merge.play.header",
			{
				"mission": stage.get("display_name", "D1-01"),
				"district": _district_text(int(stage.get("district_id", 1))),
				"goal_type": _translate_goal_type(goal_type),
			}
		)
	)
	base_lines.append(
		_t(
			"merge.goal.active.%s" % goal_type,
			{
				"goal": goal_tier,
				"reserve": int(stage.get("reserve_moves_required", 0)),
				"locked": _remaining_locked_slots(),
				"unlock_goal": int(stage.get("unlock_merge_goal", 0)),
				"progress": orders_completed,
				"target": int(stage.get("rush_orders", 0)),
				"rush_tier": max(goal_tier - 1, 2),
				"cash": run_cash,
				"target_cash": int(stage.get("cash_target", 0)),
				"spawn_cap": int(stage.get("spawn_cap", 2)),
				"bonus": int(stage.get("bonus_cash_reward", 0)),
				"max_tier": max_tier_reached,
				"combo": combo_streak,
				"combo_bonus": last_combo_bonus,
			}
		)
	)
	base_lines.append(
		_t(
			"merge.play.footer",
			{
				"best": _best_summary(current_stage_id),
				"reward": int(stage.get("reward_cash", 0)) + int(stage.get("bonus_cash_reward", 0)),
				"tickets": int(stage.get("reward_tickets", 0)),
				"combo": combo_streak,
			}
		)
	)
	base_lines.append(_stage_brief_text(stage))
	return "\n".join(base_lines)


func _best_summary(stage_id: int) -> String:
	var best_tier := _get_best_tier(stage_id)
	if best_tier <= 0:
		return _t("merge.best.none")
	return _t(
		"merge.best.value",
		{
			"tier": best_tier,
			"cash": _get_best_run_cash(stage_id),
			"combo": _get_best_combo(stage_id),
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


func _selector_goal_badge(stage: Dictionary) -> String:
	match str(stage.get("goal_type", "target_item")):
		"move_limit":
			return "M%s" % int(stage.get("reserve_moves_required", 0))
		"locked_slots":
			return "L%s" % int(stage.get("locked_slots", 0))
		"rush_order":
			return "R%s" % int(stage.get("rush_orders", 0))
		"economy_push":
			return "$%s" % int(stage.get("cash_target", 0))
		_:
			return "T%s" % int(stage.get("goal_item_tier", 2))


func _translate_goal_type(goal_type: String) -> String:
	return _t("merge.goal_type.%s" % goal_type)


func _district_text(district_id: int) -> String:
	return _t("merge.district.%s" % district_id)


func _store_stage_result(stage_id: int) -> void:
	var best_tiers := _saved_dict("best_tiers")
	var stage_key := str(stage_id)
	best_tiers[stage_key] = max(int(best_tiers.get(stage_key, 0)), max_tier_reached)
	SaveBus.set_value("best_tiers", best_tiers)

	var best_run_cash := _saved_dict("best_run_cash")
	best_run_cash[stage_key] = max(int(best_run_cash.get(stage_key, 0)), run_cash)
	SaveBus.set_value("best_run_cash", best_run_cash)

	var best_combos := _saved_dict("best_combos")
	best_combos[stage_key] = max(int(best_combos.get(stage_key, 0)), highest_combo)
	SaveBus.set_value("best_combos", best_combos)
	_update_collection_album(stage_id)
	_unlock_merge_order_milestones(stage_id)

	var cleared_missions := _saved_dict("cleared_missions")
	cleared_missions[stage_key] = true
	SaveBus.set_value("cleared_missions", cleared_missions)


func _get_best_tier(stage_id: int) -> int:
	return int(_saved_dict("best_tiers").get(str(stage_id), 0))


func _get_best_run_cash(stage_id: int) -> int:
	return int(_saved_dict("best_run_cash").get(str(stage_id), 0))


func _get_best_combo(stage_id: int) -> int:
	return int(_saved_dict("best_combos").get(str(stage_id), 0))


func _unlock_merge_order_milestones(stage_id: int) -> void:
	var stage := library.get_stage(stage_id)
	_add_string_unlock("order_milestones", "first_receipt_clear")
	if highest_combo >= 3:
		_add_string_unlock("order_milestones", "combo_cashier")
	if max_tier_reached >= int(stage.get("goal_item_tier", goal_tier)):
		_add_string_unlock("order_milestones", "tier_planner")
	if _shop_level() >= 2:
		_add_string_unlock("order_milestones", "shop_operator")
	if _album_page_count() >= 3:
		_add_string_unlock("order_milestones", "album_stamper")


func _add_string_unlock(key: String, value: String) -> bool:
	var values := _saved_string_array(key)
	if values.has(value):
		return false
	values.append(value)
	SaveBus.set_value(key, values)
	return true


func _order_milestone_line() -> String:
	var milestones := _saved_string_array("order_milestones")
	if milestones.is_empty():
		return _t("merge.order.none")
	var latest := str(milestones[milestones.size() - 1])
	return _t(
		"merge.order.status",
		{
			"count": milestones.size(),
			"latest": _merge_order_name(latest),
			"next": _merge_next_order_goal(milestones),
		}
	)


func _merge_next_order_goal(milestones: Array[String]) -> String:
	for id in ["combo_cashier", "tier_planner", "shop_operator", "album_stamper"]:
		if not milestones.has(id):
			return _merge_order_name(id)
	return _t("merge.order.next.complete")


func _merge_order_name(id: String) -> String:
	return _t("merge.order.%s" % id)


func _record_merge_order_note(stage: Dictionary, won: bool) -> String:
	var note_id := "rebuild_pairs"
	if won:
		if highest_combo < 3:
			note_id = "build_combo"
		elif _shop_level() < 2:
			note_id = "upgrade_shop"
		elif _album_page_count() < 5:
			note_id = "stamp_album"
		else:
			note_id = "next_district"
	else:
		match str(stage.get("goal_type", "target_item")):
			"locked_slots":
				note_id = "unlock_cells"
			"rush_order":
				note_id = "rush_pair"
			"economy_push":
				note_id = "cash_route"
			_:
				note_id = "rebuild_pairs"
	_push_limited_string("order_notes", note_id, 8)
	return _merge_note_name(note_id)


func _push_limited_string(key: String, value: String, limit: int) -> void:
	var values := _saved_string_array(key)
	values.append(value)
	while values.size() > limit:
		values.remove_at(0)
	SaveBus.set_value(key, values)


func _order_note_line() -> String:
	var notes := _saved_string_array("order_notes")
	if notes.is_empty():
		return _t("merge.note.none")
	var latest := str(notes[notes.size() - 1])
	return _t("merge.note.status", {"count": notes.size(), "latest": _merge_note_name(latest)})


func _merge_note_name(id: String) -> String:
	return _t("merge.note.%s" % id)


func _update_collection_album(stage_id: int) -> void:
	var stage := library.get_stage(stage_id)
	if stage.is_empty():
		return
	var album := _saved_dict("collection_album")
	var page_id := "d%s_t%s" % [int(stage.get("district_id", 1)), max_tier_reached]
	var previous: Dictionary = album.get(page_id, {})
	var stamps: Array[String] = []
	var previous_stamps: Variant = previous.get("stamps", [])
	if previous_stamps is Array:
		for stamp in previous_stamps:
			var stamp_id := str(stamp)
			if not stamps.has(stamp_id):
				stamps.append(stamp_id)
	for stamp_key in run_album_stamps.keys():
		var stamp_id := str(stamp_key)
		if not stamps.has(stamp_id):
			stamps.append(stamp_id)
	var profile: Dictionary = _merge_item_profile(max_tier_reached, maxi(last_merge_index, 0))
	if stamps.is_empty():
		stamps.append(str(profile.get("stamp_key", "%s_t%s" % [last_album_stamp_family, max_tier_reached])))
	album[page_id] = {
		"district": int(stage.get("district_id", 1)),
		"tier": max_tier_reached,
		"combo": maxi(highest_combo, int(previous.get("combo", 0))),
		"cash": maxi(run_cash, int(previous.get("cash", 0))),
		"family": str(profile.get("family_id", last_album_stamp_family)),
		"family_index": int(profile.get("family_index", 0)),
		"atlas_cell": int(profile.get("atlas_cell", 0)),
		"stamp_key": str(profile.get("stamp_key", "")),
		"stamps": stamps,
		"stamp_count": stamps.size(),
	}
	SaveBus.set_value("collection_album", album)


func _album_page_count() -> int:
	return _saved_dict("collection_album").size()


func _album_feature_line() -> String:
	var album := _saved_dict("collection_album")
	if album.is_empty():
		return _t("merge.album.none")
	var best_page: Dictionary = {}
	for page_id in album.keys():
		var page: Dictionary = album.get(page_id, {})
		if best_page.is_empty() or int(page.get("tier", 0)) > int(best_page.get("tier", 0)) or int(page.get("combo", 0)) > int(best_page.get("combo", 0)):
			best_page = page
	return _t(
		"merge.album.status",
		{
			"pages": album.size(),
			"district": _district_text(int(best_page.get("district", 1))),
			"tier": int(best_page.get("tier", 0)),
			"combo": int(best_page.get("combo", 0)),
		}
	)


func _claim_completed_district_rewards() -> Array:
	var claimed_districts := _saved_string_array("claimed_district_rewards")
	var unlocked_board_skins := _saved_string_array("unlocked_board_skins")
	var unlocked_badges := _saved_string_array("unlocked_badges")
	var unlocked_rewards: Array = []
	var changed := false

	for district_id in range(1, int(library.config.get("district_count", 8)) + 1):
		var district_key := str(district_id)
		if claimed_districts.has(district_key):
			continue
		if not _is_district_complete(district_id):
			continue
		var reward: Dictionary = _district_reward(district_id)
		claimed_districts.append(district_key)
		if not unlocked_board_skins.has(str(reward.get("skin", ""))):
			unlocked_board_skins.append(str(reward.get("skin", "")))
		if not unlocked_badges.has(str(reward.get("badge", ""))):
			unlocked_badges.append(str(reward.get("badge", "")))
		unlocked_rewards.append(
			{
				"district_id": district_id,
				"skin": str(reward.get("skin", "")),
				"badge": str(reward.get("badge", "")),
			}
		)
		changed = true

	if changed:
		SaveBus.set_value("claimed_district_rewards", claimed_districts)
		SaveBus.set_value("unlocked_board_skins", unlocked_board_skins)
		SaveBus.set_value("unlocked_badges", unlocked_badges)

	return unlocked_rewards


func _completed_district_count() -> int:
	var cleared := 0
	for district_id in range(1, int(library.config.get("district_count", 8)) + 1):
		if _is_district_complete(district_id):
			cleared += 1
	return cleared


func _is_district_complete(district_id: int) -> bool:
	var cleared_missions := _saved_dict("cleared_missions")
	var start_stage := (district_id - 1) * DISTRICT_MISSION_COUNT + 1
	for stage_id in range(start_stage, start_stage + DISTRICT_MISSION_COUNT):
		if not bool(cleared_missions.get(str(stage_id), false)):
			return false
	return true


func _district_clear_count(district_id: int) -> int:
	var cleared_missions := _saved_dict("cleared_missions")
	var start_stage := (district_id - 1) * DISTRICT_MISSION_COUNT + 1
	var cleared := 0
	for stage_id in range(start_stage, start_stage + DISTRICT_MISSION_COUNT):
		if bool(cleared_missions.get(str(stage_id), false)):
			cleared += 1
	return cleared


func _preview_reward_line(stage: Dictionary) -> String:
	var district_id := int(stage.get("district_id", 1))
	var reward: Dictionary = _district_reward(district_id)
	if reward.is_empty():
		return ""
	var params := {
		"district": _district_text(district_id),
		"cleared": _district_clear_count(district_id),
		"total": DISTRICT_MISSION_COUNT,
		"skin": _reward_board_skin_name(str(reward.get("skin", ""))),
		"badge": _reward_badge_name(str(reward.get("badge", ""))),
	}
	if _is_district_complete(district_id):
		return _t("merge.preview.reward_done", params)
	return _t("merge.preview.reward_progress", params)


func _menu_loadout_line() -> String:
	var active_skin := _latest_unlock_id("unlocked_board_skins", "starter_checkout")
	var active_badge := _latest_unlock_id("unlocked_badges", "starter_receipt")
	var next_district := _next_locked_district_id()
	if next_district <= 0:
		return _t(
			"merge.menu.loadout_complete",
			{
				"skin": _reward_board_skin_name(active_skin),
				"badge": _reward_badge_name(active_badge),
			}
		)
	var reward: Dictionary = _district_reward(next_district)
	return _t(
		"merge.menu.loadout",
		{
			"skin": _reward_board_skin_name(active_skin),
			"badge": _reward_badge_name(active_badge),
			"district": _district_text(next_district),
			"next_skin": _reward_board_skin_name(str(reward.get("skin", "starter_checkout"))),
			"next_badge": _reward_badge_name(str(reward.get("badge", "starter_receipt"))),
		}
	)


func _shop_status_line() -> String:
	return _t(
		"merge.shop.status",
		{
			"level": _shop_level(),
			"cost": _shop_upgrade_cost(),
			"merge_bonus": _shop_merge_bonus(),
			"combo_bonus": _shop_combo_bonus(),
		}
	)


func _next_locked_district_id() -> int:
	for district_id in range(1, int(library.config.get("district_count", 8)) + 1):
		if not _is_district_complete(district_id):
			return district_id
	return -1


func _district_reward(district_id: int) -> Dictionary:
	return DISTRICT_REWARD_TRACK.get(district_id, DISTRICT_REWARD_TRACK.get(((district_id - 1) % DISTRICT_REWARD_TRACK.size()) + 1, {}))


func _latest_unlock_id(key: String, fallback: String) -> String:
	var values := _saved_string_array(key)
	if values.is_empty():
		return fallback
	return values[values.size() - 1]


func _reward_board_skin_name(skin_id: String) -> String:
	return _t("merge.unlock.skin.%s" % skin_id)


func _reward_badge_name(badge_id: String) -> String:
	return _t("merge.unlock.badge.%s" % badge_id)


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


func _tier_color(tier: int) -> Color:
	var palette = [
		Color("ffc857"),
		Color("57e3ff"),
		Color("ff5fd2"),
		Color("b8ff65"),
		Color("f5f7fc"),
	]
	return palette[(tier - 1) % palette.size()]


func _tier_badge(tier: int) -> String:
	return TIER_BADGES[(max(tier, 1) - 1) % TIER_BADGES.size()]


func _district_palette(stage: Dictionary) -> Dictionary:
	if stage.is_empty():
		return DISTRICT_THEME_PALETTES.get("sticker_strip", {})
	return DISTRICT_THEME_PALETTES.get(str(stage.get("theme_id", "sticker_strip")), DISTRICT_THEME_PALETTES.get("sticker_strip", {}))


func _apply_ui_theme(stage: Dictionary) -> void:
	var palette := _district_palette(stage)
	var accent: Color = palette.get("accent", Color("ff8f57"))
	var trim: Color = palette.get("trim", Color("57e3ff"))
	var ink: Color = palette.get("ink", Color("10141f"))
	title_label.label_settings = _label_settings(50, ink)
	status_label.label_settings = _label_settings(24, accent)
	goal_label.label_settings = _label_settings(22, ink)
	_style_button(stage_selector, Color("1e2735"), Color("f5f7fc"), trim)
	_style_button(start_button, trim, Color("10141f"), accent)
	_style_button(reset_button, accent, Color("10141f"), trim)
	_style_button(language_button, Color("1e2735"), Color("f5f7fc"), accent)
	_refresh_feedback_buttons()


func _style_button(button: BaseButton, fill: Color, text_color: Color, border: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = fill
	normal.border_color = border
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(18)

	var hover := normal.duplicate()
	hover.bg_color = fill.lightened(0.07)

	var pressed := normal.duplicate()
	pressed.bg_color = fill.darkened(0.12)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_font_size_override("font_size", 18)


func _style_cell_button(button: Button, palette: Dictionary, tier: int, selected: bool, locked: bool) -> void:
	var accent: Color = palette.get("accent", Color("ff8f57"))
	var trim: Color = palette.get("trim", Color("57e3ff"))
	var ink: Color = palette.get("ink", Color("10141f"))
	var base_fill := Color(1.0, 0.99, 0.96, 0.26)
	if tier > 0:
		var tier_color := _tier_color(tier)
		base_fill = Color(tier_color.r, tier_color.g, tier_color.b, 0.16)
	if locked:
		base_fill = Color(0.55, 0.57, 0.64, 0.30)
		accent = Color("666a78")
		trim = Color("666a78")
	var normal := StyleBoxFlat.new()
	normal.bg_color = base_fill
	normal.border_color = trim if selected else accent
	normal.set_border_width_all(5 if selected else 3)
	normal.set_corner_radius_all(18)
	normal.shadow_color = Color(0.0, 0.0, 0.0, 0.24)
	normal.shadow_size = 14

	var hover := normal.duplicate()
	hover.bg_color = base_fill.lightened(0.06)
	var pressed := normal.duplicate()
	pressed.bg_color = base_fill.darkened(0.08)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", ink if not locked else Color("3d414c"))
	button.add_theme_color_override("font_hover_color", ink if not locked else Color("3d414c"))
	button.add_theme_font_size_override("font_size", 20)


func _play_sfx(cue_name: String) -> void:
	var stream = _sfx_stream(cue_name)
	if stream == null:
		return
	match cue_name:
		"ui_select", "ui_confirm", "ui_back":
			ui_sfx_player.stream = stream
			ui_sfx_player.play()
		"merge_pop", "merge_combo", "merge_event_booth", "merge_conveyor_tick", "merge_package_unwrap", "merge_receipt_print":
			action_sfx_player.stream = stream
			action_sfx_player.play()
		_:
			result_sfx_player.stream = stream
			result_sfx_player.play()


func _play_stage_start_stinger(stage: Dictionary) -> void:
	if stage.is_empty():
		return
	var cue_name := str(stage.get("stage_start_stinger", ""))
	if cue_name.is_empty():
		return
	_play_sfx(cue_name)


func _sync_music() -> void:
	var stream = audio_streams.get("merge_loop", null)
	if stream == null:
		return
	var stage_ref := active_stage if not active_stage.is_empty() else preview_stage
	if music_player.stream != stream:
		music_player.stream = stream
	music_player.volume_db = float(stage_ref.get("music_volume_db", -16.0)) if not stage_ref.is_empty() else -16.0
	music_player.pitch_scale = float(stage_ref.get("music_pitch_scale", 1.0)) if not stage_ref.is_empty() else 1.0
	if not music_player.playing:
		music_player.play()


func _trigger_flash(color: Color, alpha: float) -> void:
	flash_color = color
	flash_alpha = maxf(flash_alpha, minf(alpha * _motion_fx_scale(), 0.08 if not motion_fx_enabled else 0.28))


func _start_market_pulse(kind: String, color: Color, strength: float) -> void:
	var scaled_strength := strength * _motion_fx_scale()
	if strength >= market_pulse_timer:
		market_pulse_kind = kind
		market_pulse_color = color
	market_pulse_timer = maxf(market_pulse_timer, scaled_strength)
	_apply_tactile_button_motion()
	queue_redraw()


func _motion_fx_scale() -> float:
	return 1.0 if motion_fx_enabled else 0.35


func _pulse_haptic(duration_ms: int, force: bool = false) -> void:
	if not haptics_enabled or duration_ms <= 0:
		return
	if haptic_cooldown > 0.0 and not force:
		return
	haptic_cooldown = 0.07 if not force else 0.13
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
		market_pulse_timer = minf(market_pulse_timer, 0.22)
		combo_feedback_timer = minf(combo_feedback_timer, 0.18)
		order_feedback_timer = minf(order_feedback_timer, 0.18)
	_refresh_feedback_buttons()
	queue_redraw()
	if with_feedback:
		_play_sfx("ui_select")
		_pulse_haptic(14)


func _refresh_feedback_buttons() -> void:
	if haptics_button == null or motion_button == null:
		return
	haptics_button.text = _t("merge.settings.haptics_on" if haptics_enabled else "merge.settings.haptics_off")
	motion_button.text = _t("merge.settings.motion_full" if motion_fx_enabled else "merge.settings.motion_reduced")
	var stage_ref := active_stage if not board.is_empty() else preview_stage
	var palette := _district_palette(stage_ref)
	var accent: Color = palette.get("accent", Color("ff8f57"))
	var trim: Color = palette.get("trim", Color("57e3ff"))
	var ink: Color = palette.get("ink", Color("10141f"))
	_style_button(haptics_button, trim if haptics_enabled else Color("2d3544"), ink if haptics_enabled else Color("f5f7fc"), accent)
	_style_button(motion_button, accent if motion_fx_enabled else Color("2d3544"), ink if motion_fx_enabled else Color("f5f7fc"), trim)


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


func _apply_tactile_button_motion() -> void:
	for index in range(cell_buttons.size()):
		var button: Button = cell_buttons[index]
		_apply_cell_button_motion(button, index)
	if shop_button != null:
		shop_button.pivot_offset = shop_button.size * 0.5
		var shop_scale := 1.0
		if market_pulse_kind == "shop" and market_pulse_timer > 0.0:
			shop_scale = 1.0 + clampf(market_pulse_timer, 0.0, 1.0) * 0.10
		shop_button.scale = Vector2.ONE * shop_scale
	if reset_button != null:
		reset_button.pivot_offset = reset_button.size * 0.5
		var reset_scale := 1.0
		if market_pulse_kind == "fail" and market_pulse_timer > 0.0:
			reset_scale = 1.0 + clampf(market_pulse_timer, 0.0, 1.0) * 0.06
		reset_button.scale = Vector2.ONE * reset_scale


func _apply_cell_button_motion(button: Button, index: int) -> void:
	button.pivot_offset = button.size * 0.5
	if board.is_empty():
		button.scale = Vector2.ONE
		return
	var scale_value := 1.0
	if index == selected_index:
		scale_value = maxf(scale_value, 1.06)
	if index == last_merge_index and merge_feedback_timer > 0.0:
		scale_value = maxf(scale_value, 1.0 + clampf(merge_feedback_timer / 0.34, 0.0, 1.0) * 0.14)
	if combo_feedback_timer > 0.0 and board.size() == BOARD_SIZE and index >= 0:
		var wave := 0.5 + 0.5 * sin(ambient_phase * 10.0 + float(index % BOARD_WIDTH) * 0.74 + float(index / BOARD_WIDTH) * 0.52)
		scale_value = maxf(scale_value, 1.0 + clampf(combo_feedback_timer / 0.58, 0.0, 1.0) * wave * 0.055)
	button.scale = Vector2.ONE * scale_value


func _is_adjacent(a: int, b: int) -> bool:
	var ax := a % BOARD_WIDTH
	var ay := int(a / BOARD_WIDTH)
	var bx := b % BOARD_WIDTH
	var by := int(b / BOARD_WIDTH)
	return abs(ax - bx) + abs(ay - by) == 1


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


func _on_language_pressed() -> void:
	_play_sfx("ui_select")
	_pulse_haptic(10)
	LocaleBus.toggle_locale()


func _on_haptics_pressed() -> void:
	_set_haptics_enabled(not haptics_enabled)


func _on_motion_pressed() -> void:
	_set_motion_fx_enabled(not motion_fx_enabled)


func _on_locale_changed(_locale: String) -> void:
	_refresh_stage_selector(preview_stage_id if board.is_empty() else current_stage_id)
	_refresh_board()


func _t(key: String, params: Dictionary = {}) -> String:
	return LocaleBus.translate_text(key, params)
