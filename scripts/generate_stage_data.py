#!/usr/bin/env python3
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

GROUP_COUNT = 18
STAGES_PER_GROUP = 20
TARGET_STAGE_COUNT = GROUP_COUNT * STAGES_PER_GROUP


def slug(value: str) -> str:
    return (
        value.lower()
        .replace("&", "and")
        .replace("-", " ")
        .replace("/", " ")
        .replace("'", "")
        .replace("  ", " ")
        .strip()
        .replace(" ", "_")
    )


def write_json(path: Path, payload: dict | list) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


MEME_WORLD_NAMES = [
    "Trashwave Boardwalk",
    "Glitch Metro",
    "Sticker Storm",
    "Heat Leak",
    "Mono Overdrive",
    "Royal Circuit",
    "Bubble Hack Pier",
    "Signal Soup Station",
    "Cardboard Cosmos",
    "Turbo Snack Tunnel",
    "Emoji Static Mall",
    "Late Lag Boulevard",
    "Sticker Moon Port",
    "Viral Vapor Yard",
    "Pixel Panic Loop",
    "Coin Fever Arcade",
    "Neon Cringe Canyon",
    "Final Jolt Skyline",
]
MEME_CHUNK_PROFILES = [
    "intro_lane",
    "hurdle_hall",
    "double_gate",
    "low_arch",
    "split_coin",
    "tight_dash",
    "zigzag_tunnel",
    "coin_snake",
    "panic_bridge",
    "lane_swap",
    "near_miss_row",
    "finish_sprint",
]
MEME_MUTATOR_BANK = [
    [],
    ["double_score"],
    ["low_gravity"],
    ["single_lane_only"],
    ["jump_disabled"],
    ["double_score", "low_gravity"],
    ["single_lane_only", "double_score"],
    ["low_gravity", "jump_disabled"],
]
MEME_LESSONS = [
    "lane_read",
    "campaign_mix",
    "hurdle_jump",
    "float_gate",
    "slide_timing",
    "no_jump_route",
    "tight_dash",
    "coin_route",
    "near_miss",
    "final_sprint",
]


MERGE_DISTRICT_NAMES = [
    "Sticker Strip",
    "Reaction Row",
    "Chaos Corner",
    "Loop Plaza",
    "Lag Market",
    "Trend Alley",
    "Pixel Harbor",
    "Late Night Bazaar",
    "Receipt Reef",
    "Bubble Warehouse",
    "Coupon Volcano",
    "Snack Cloud",
    "Token Tunnel",
    "Shelf Storm",
    "Mega Cart Pier",
    "Oddball Outlet",
    "Night Shift Arcade",
    "Final Checkout City",
]
MERGE_GOAL_TYPES = [
    "target_item",
    "move_limit",
    "locked_slots",
    "rush_order",
    "economy_push",
]


PARKOUR_ZONE_NAMES = [
    "Warmup Roofs",
    "Billboard Blocks",
    "Factory Air",
    "Sketch Towers",
    "Neon Shafts",
    "Metro Frames",
    "Storm Rails",
    "Final Skyline",
    "Laundry Leap District",
    "Antenna Alley",
    "Foam Sign Foundry",
    "Cloud Crane Row",
    "Sticker Scaffold",
    "Signal Stack",
    "Moonlit Water Tanks",
    "Turbo Vent Heights",
    "Glass Rail Garden",
    "Victory Drop Spire",
]
PARKOUR_PACKS = [
    "short_gap",
    "swing_bar",
    "timed_drop",
    "bounce_box",
    "narrow_step",
    "fake_finish",
]
PARKOUR_FAIL_STYLES = ["dust", "bonk", "slide", "spin"]


CHAOS_MAP_NAMES = [
    "Corner Market",
    "Food Court",
    "Apartment Lobby",
    "Rooftop Party",
    "Tiny Gym",
    "Parking Lot",
    "Arcade Hall",
    "Back Alley Block",
    "Office Floor",
    "Night Strip",
    "Laundry War Room",
    "Snack Warehouse",
    "Subway Kiosk",
    "Mall Fountain",
    "Toy Court",
    "Rooftop Antenna",
    "Shipping Yard",
    "Final Neon Block",
]
CHAOS_MISSION_TYPES = [
    "destruction",
    "brawl",
    "combo",
    "survive",
    "escape",
    "boss",
]
CHAOS_NPC_ARCHETYPES = ["panicker", "guard", "hype", "runner"]
CHAOS_HAZARDS = [
    "blast_barrel",
    "security_beam",
    "hype_speaker",
    "alarm_pulse",
    "spill_zone",
    "shockwave_pad",
]


def theme_entry(name: str, extra: dict[str, str]) -> dict[str, str]:
    return {"name": name, "theme_id": slug(name), **extra}


def cyclic(values: list[str], index: int) -> str:
    return values[index % len(values)]


def build_meme_dash() -> tuple[dict, list[dict]]:
    config = {
        "game_id": "meme_dash_arena",
        "public_name": "Meme Dash Arena",
        "world_count": GROUP_COUNT,
        "stages_per_world": STAGES_PER_GROUP,
        "primary_stage_count": TARGET_STAGE_COUNT,
        "default_unlock_stage": 1,
        "target_orientation": "portrait",
        "progression": {
            "stars_per_stage": 3,
            "bonus_mode_unlock_stage": 360,
            "endless_mode_unlock_stage": 360,
            "currencies": ["coins"],
            "unlock_tracks": ["skins", "emotes", "trails", "finish_cards"],
        },
    }
    stages: list[dict] = []
    for world in range(1, GROUP_COUNT + 1):
        world_name = MEME_WORLD_NAMES[world - 1]
        theme_id = slug(world_name)
        for stage in range(1, STAGES_PER_GROUP + 1):
            stage_id = (world - 1) * STAGES_PER_GROUP + stage
            chunk_profile = cyclic(MEME_CHUNK_PROFILES, stage_id - 1)
            lesson_key = "lane_read" if stage_id == 1 else cyclic(MEME_LESSONS, stage_id + world)
            duration = 44 + world * 2 + (stage % 6) * 3
            density = round(min(0.18 + world * 0.035 + stage * 0.012, 0.94), 2)
            stages.append(
                {
                    "stage_id": stage_id,
                    "world_id": world,
                    "world_name": world_name,
                    "stage_index": stage,
                    "display_name": f"W{world}-{stage:02d}",
                    "theme_id": theme_id,
                    "skyline_style": cyclic(["billboard_rush", "train_rails", "poster_forest", "vent_stack", "wire_cage", "crown_lights"], world - 1),
                    "decal_style": cyclic(["tape_arrows", "signal_bars", "sticker_blast", "heat_zigzag", "mono_chevrons", "confetti_darts"], stage_id - 1),
                    "light_band": cyclic(["mint_fizz", "cyan_pulse", "bubble_sugar", "sunset_burn", "silver_glow", "victory_gold"], world + stage),
                    "objective_distance": 170 + world * 28 + stage * 10,
                    "target_duration_seconds": duration,
                    "obstacle_density": density,
                    "mutators": MEME_MUTATOR_BANK[(stage_id - 1) % len(MEME_MUTATOR_BANK)],
                    "chunk_profile": chunk_profile,
                    "lesson_key": lesson_key,
                    "route_goal_tokens": min(16, 2 + world // 2 + stage // 4),
                    "bonus_coin_reward": 10 + world * 3 + stage,
                    "coin_reward": 28 + world * 10 + stage * 3,
                    "star_time_goals": [duration + 10, duration + 4, max(duration - 2, 18)],
                    "mastery_goals": [
                        {"type": "coin_route", "target": min(60, 12 + world * 2 + stage)},
                        {"type": "near_miss", "target": min(12, 2 + world // 3 + stage // 6)},
                    ],
                    "music_cue": "meme_loop",
                    "vertical_slice": stage_id <= 5,
                }
            )
    return config, stages


def build_merge_market() -> tuple[dict, list[dict]]:
    config = {
        "game_id": "merge_meme_market",
        "public_name": "Merge Meme Market",
        "district_count": GROUP_COUNT,
        "stages_per_district": STAGES_PER_GROUP,
        "primary_stage_count": TARGET_STAGE_COUNT,
        "target_orientation": "portrait",
        "board": {"width": 5, "height": 5},
        "item_catalog_target": 180,
        "progression": {
            "currencies": ["cash", "tickets"],
            "unlock_tracks": ["board_skins", "badge_frames", "album_pages", "shop_upgrades"],
        },
    }
    stages: list[dict] = []
    for district in range(1, GROUP_COUNT + 1):
        district_name = MERGE_DISTRICT_NAMES[district - 1]
        theme_id = slug(district_name)
        for mission in range(1, STAGES_PER_GROUP + 1):
            stage_id = (district - 1) * STAGES_PER_GROUP + mission
            goal_type = cyclic(MERGE_GOAL_TYPES, stage_id - 1)
            goal_item_tier = 2 + ((stage_id + district) % 10)
            spawn_cap = max(1, min(goal_item_tier - 1, 2 + district // 3 + mission // 7))
            stages.append(
                {
                    "stage_id": stage_id,
                    "district_id": district,
                    "district_name": district_name,
                    "mission_index": mission,
                    "display_name": f"D{district}-{mission:02d}",
                    "theme_id": theme_id,
                    "shelf_style": cyclic(["pegboard_pop", "emoji_tower", "panic_bins", "glass_spiral", "buffer_crates", "spotlight_hooks"], district - 1),
                    "poster_motif": cyclic(["sticker_burst", "reaction_bubbles", "warning_tape", "rewind_rings", "signal_bars", "spark_stamps"], stage_id),
                    "counter_prop": cyclic(["capsule_rack", "mirror_column", "tilted_cart", "loop_terminal", "server_case", "photo_booth"], district + mission),
                    "board_size": [5, 5],
                    "goal_type": goal_type,
                    "goal_item_tier": goal_item_tier,
                    "move_limit": 22 + district + (mission % 5),
                    "locked_slots": min(8, 2 + district // 3 + mission // 8) if goal_type == "locked_slots" else 0,
                    "rush_orders": 1 + (district // 6 if goal_type == "rush_order" else 0),
                    "spawn_cap": spawn_cap,
                    "reserve_moves_required": min(8, mission // 5) if goal_type == "move_limit" else 0,
                    "cash_target": 95 + district * 18 + mission * 7 if goal_type == "economy_push" else 0,
                    "unlock_merge_goal": min(5, 2 + district // 5) if goal_type == "locked_slots" else 0,
                    "bonus_cash_reward": 12 + district * 5 + mission * 2,
                    "reward_cash": 40 + district * 15 + mission * 4,
                    "reward_tickets": 1 if stage_id % 10 == 0 else 0,
                    "mastery_goals": [
                        {"type": "finish_with_moves", "target": min(10, 2 + mission // 4)},
                        {"type": "max_tier", "target": min(12, goal_item_tier + 1)},
                    ],
                    "music_cue": "merge_loop",
                    "vertical_slice": stage_id <= 5,
                }
            )
    return config, stages


def build_parkour() -> tuple[dict, list[dict]]:
    config = {
        "game_id": "parkour_fail_simulator",
        "public_name": "Parkour Fail Simulator",
        "zone_count": GROUP_COUNT,
        "stages_per_zone": STAGES_PER_GROUP,
        "primary_stage_count": TARGET_STAGE_COUNT,
        "target_orientation": "landscape",
        "progression": {
            "medals": ["bronze", "silver", "gold"],
            "unlock_tracks": ["costumes", "fail_poses", "ghost_cards"],
        },
    }
    stages: list[dict] = []
    for zone in range(1, GROUP_COUNT + 1):
        zone_name = PARKOUR_ZONE_NAMES[zone - 1]
        theme_id = slug(zone_name)
        for stage in range(1, STAGES_PER_GROUP + 1):
            stage_id = (zone - 1) * STAGES_PER_GROUP + stage
            target = 21 + zone + (stage % 6)
            obstacle_pack = cyclic(PARKOUR_PACKS, stage_id - 1)
            platform_count = 5 + min(14, zone) + (stage % 4)
            has_checkpoint = stage % 4 == 0
            stages.append(
                {
                    "stage_id": stage_id,
                    "zone_id": zone,
                    "zone_name": zone_name,
                    "stage_index": stage,
                    "display_name": f"Z{zone}-{stage:02d}",
                    "theme_id": theme_id,
                    "skyline_style": cyclic(["water_tanks", "ad_panels", "smoke_stacks", "scribble_frames", "tube_trails", "train_trusses"], zone - 1),
                    "deco_pattern": cyclic(["laundry_lines", "vinyl_strips", "pipe_grid", "marker_strokes", "laser_marks", "platform_bands"], stage_id),
                    "horizon_glow": cyclic(["apricot_mist", "poster_lime", "rust_orange", "paper_blush", "magenta_fizz", "station_teal"], zone + stage),
                    "layout_seed": stage_id * 17,
                    "obstacle_pack": obstacle_pack,
                    "fail_style": cyclic(PARKOUR_FAIL_STYLES, stage_id - 1),
                    "lesson_key": "warmup_line" if stage_id == 1 else cyclic(["steady_stride", "bar_timing", "quick_feet", "bounce_read", "balance_line", "decoy_finish"], stage_id),
                    "target_duration_seconds": target,
                    "medal_targets": [target + 8, target + 3, max(target - 2, 10)],
                    "platform_count": platform_count,
                    "checkpoint": has_checkpoint,
                    "checkpoint_index": max(2, platform_count // 2) if has_checkpoint else 0,
                    "respawn_grace": 1 if has_checkpoint else 0,
                    "fake_finish_index": max(2, platform_count - 1) if obstacle_pack == "fake_finish" else 0,
                    "style_bonus_reward": 8 + zone * 4 + stage,
                    "reward": 35 + zone * 11 + stage * 2,
                    "mastery_goals": [
                        {"type": "gold_time", "target": max(target - 2, 10)},
                        {"type": "no_fall", "target": 1},
                    ],
                    "music_cue": "parkour_loop",
                    "vertical_slice": stage_id <= 5,
                }
            )
    return config, stages


def build_chaos_street() -> tuple[dict, list[dict]]:
    config = {
        "game_id": "chaos_street_arena",
        "public_name": "Chaos Street Arena",
        "map_count": GROUP_COUNT,
        "missions_per_map": STAGES_PER_GROUP,
        "primary_stage_count": TARGET_STAGE_COUNT,
        "target_orientation": "landscape",
        "progression": {
            "medals": ["bronze", "silver", "gold"],
            "currencies": ["style_points"],
            "unlock_tracks": ["costumes", "freeplay_spawns", "boss_cards"],
        },
    }
    stages: list[dict] = []
    for map_id in range(1, GROUP_COUNT + 1):
        map_name = CHAOS_MAP_NAMES[map_id - 1]
        theme_id = slug(map_name)
        for mission in range(1, STAGES_PER_GROUP + 1):
            stage_id = (map_id - 1) * STAGES_PER_GROUP + mission
            mission_type = cyclic(CHAOS_MISSION_TYPES, stage_id - 1)
            chaos_target = 140 + map_id * 24 + mission * 12
            npc_start = (stage_id - 1) % len(CHAOS_NPC_ARCHETYPES)
            npc_mix = [
                CHAOS_NPC_ARCHETYPES[npc_start],
                CHAOS_NPC_ARCHETYPES[(npc_start + 1) % len(CHAOS_NPC_ARCHETYPES)],
            ]
            if mission_type == "boss":
                npc_mix.append("boss")
            stages.append(
                {
                    "stage_id": stage_id,
                    "map_id": map_id,
                    "map_name": map_name,
                    "mission_index": mission,
                    "display_name": f"C{map_id}-{mission:02d}",
                    "theme_id": theme_id,
                    "setpiece_style": cyclic(["fruit_signs", "tray_lights", "mailbox_grid", "party_rig", "foam_mats", "barrier_rows", "cabinet_wall", "dumpster_lane", "cubicle_maze", "club_fronts"], map_id - 1),
                    "lighting_mode": cyclic(["warm_stall", "soft_neon", "marble_glow", "sunset_punch", "protein_spot", "sodium_lamp", "rgb_flicker", "moon_graffiti"], stage_id),
                    "mission_type": mission_type,
                    "arena_seed": stage_id * 23,
                    "prop_count": 7 + min(map_id, 14) + (mission % 4),
                    "npc_count": 3 + map_id // 2 + (mission % 3),
                    "npc_mix": npc_mix,
                    "destruction_target": 3 + map_id // 2 + mission // 4,
                    "brawl_target": 2 + map_id // 3 + mission // 5,
                    "chaos_target": chaos_target,
                    "survive_seconds": 18 + map_id + (mission % 5) * 3,
                    "escape_threshold": 120 + map_id * 18 + mission * 8,
                    "boss_health": 7 + map_id + mission // 4,
                    "bonus_style_reward": 18 + map_id * 5 + mission * 2,
                    "medal_score_targets": [chaos_target // 2, int(chaos_target * 0.8), chaos_target],
                    "hazard_type": cyclic(CHAOS_HAZARDS, stage_id - 1),
                    "hazard_interval_seconds": round(max(1.1, 3.4 - map_id * 0.06 - mission * 0.035), 2),
                    "hazard_power": min(6, 1 + map_id // 4 + mission // 6),
                    "mastery_goals": [
                        {"type": "combo_peak", "target": min(20, 3 + mission // 2)},
                        {"type": "prop_breaks", "target": min(28, 4 + map_id + mission // 2)},
                    ],
                    "music_cue": "chaos_loop",
                    "vertical_slice": stage_id <= 5,
                }
            )
    return config, stages


def main() -> None:
    game_builders = {
        ROOT / "games/meme-dash-arena/godot/data": build_meme_dash(),
        ROOT / "games/merge-shitpost-market/godot/data": build_merge_market(),
        ROOT / "games/parkur-fail-simulator/godot/data": build_parkour(),
        ROOT / "games/chaos-street-arena/godot/data": build_chaos_street(),
    }
    for base, (config, stages) in game_builders.items():
        write_json(base / "game_config.json", config)
        write_json(base / "stages.json", {"stages": stages})


if __name__ == "__main__":
    main()
