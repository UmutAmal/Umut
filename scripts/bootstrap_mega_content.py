#!/usr/bin/env python3
from __future__ import annotations

import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TARGET_STAGE_COUNT = 360


def write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def make_ids(prefix: str, count: int) -> list[dict]:
    return [
        {
            "id": f"{prefix}_{index:03d}",
            "status": "planned",
            "license_status": "internal_original_or_vetted_cc0",
        }
        for index in range(1, count + 1)
    ]


GAMES = {
    "meme-dash-arena": {
        "game_id": "meme_dash_arena",
        "public_name": "Meme Dash Arena",
        "groups": "18 worlds x 20 stages",
        "catalog": {
            "obstacle_variants": make_ids("meme_obstacle", 36),
            "mutator_cards": make_ids("meme_mutator", 30),
            "cosmetics": make_ids("meme_cosmetic", 100),
            "audio_variants": make_ids("meme_sfx", 48),
        },
        "localization": {
            "en": {
                "meme.menu_info": "Select a stage and press Start. The first 5 stages act as the focused vertical slice, and stages 6-360 now continue that lesson-and-route structure with authored coin goals.",
                **{f"meme.chunk.{key}": value for key, value in {
                    "zigzag_tunnel": "Zigzag Tunnel",
                    "coin_snake": "Coin Snake",
                    "panic_bridge": "Panic Bridge",
                    "lane_swap": "Lane Swap",
                    "near_miss_row": "Near-Miss Row",
                    "finish_sprint": "Finish Sprint",
                }.items()},
                **{f"meme.lesson.{key}": value for key, value in {
                    "coin_route": "Coin Route",
                    "near_miss": "Near Miss",
                    "final_sprint": "Final Sprint",
                }.items()},
            },
            "tr": {
                "meme.menu_info": "Bir bolum sec ve baslat. Ilk 5 bolum odakli dikey dilim gibi calisir; 6-360 arasi ise ayni ders ve rota yapisini hazirlanmis coin hedefleriyle surdurur.",
                **{f"meme.chunk.{key}": value for key, value in {
                    "zigzag_tunnel": "Zikzak Tunel",
                    "coin_snake": "Coin Yilani",
                    "panic_bridge": "Panik Koprusu",
                    "lane_swap": "Serit Degisimi",
                    "near_miss_row": "Kil Payi Sirasi",
                    "finish_sprint": "Final Sprinti",
                }.items()},
                **{f"meme.lesson.{key}": value for key, value in {
                    "coin_route": "Coin Rotasi",
                    "near_miss": "Kil Payi",
                    "final_sprint": "Final Sprinti",
                }.items()},
            },
        },
    },
    "merge-shitpost-market": {
        "game_id": "merge_meme_market",
        "public_name": "Merge Meme Market",
        "groups": "18 districts x 20 missions",
        "catalog": {
            "item_icons": make_ids("merge_item_icon", 180),
            "board_skins": make_ids("merge_board_skin", 40),
            "order_cards": make_ids("merge_order_card", 80),
            "audio_variants": make_ids("merge_sfx", 48),
        },
        "localization": {
            "en": {
                "merge.menu_info": "Select a mission. The first 5 missions now act as a stronger vertical slice, and all 360 missions carry authored goal rules, reward bonuses, and district unlock targets.",
                **{f"merge.district.{index}": name for index, name in enumerate([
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
                ], start=1)}
            },
            "tr": {
                "merge.menu_info": "Bir gorev sec. Ilk 5 gorev artik daha guclu bir dikey dilim gibi calisir; tum 360 gorev de hazir hedef kurallari, bonus oduller ve district acilim hedefleri tasir.",
                **{f"merge.district.{index}": name for index, name in enumerate([
                    "Sticker Seridi",
                    "Reaksiyon Sirasi",
                    "Kaos Kosesi",
                    "Dongu Meydani",
                    "Lag Pazari",
                    "Trend Sokagi",
                    "Piksel Limani",
                    "Gece Pazari",
                    "Fis Resifi",
                    "Baloncuk Deposu",
                    "Kupon Volkani",
                    "Atistirma Bulutu",
                    "Jeton Tuneli",
                    "Raf Firtinasi",
                    "Mega Sepet Iskelesi",
                    "Tuhaf Outlet",
                    "Gece Vardiyasi Arcade",
                    "Final Kasa Sehri",
                ], start=1)}
            },
        },
    },
    "parkur-fail-simulator": {
        "game_id": "parkour_fail_simulator",
        "public_name": "Parkour Fail Simulator",
        "groups": "18 zones x 20 stages",
        "catalog": {
            "obstacle_variants": make_ids("parkour_obstacle", 70),
            "costumes": make_ids("parkour_costume", 40),
            "fail_gallery_cards": make_ids("parkour_fail_card", 80),
            "audio_variants": make_ids("parkour_sfx", 48),
        },
        "localization": {
            "en": {
                "parkour.subtitle": "360-stage platform ladder with medals, checkpoints, and controlled chaos",
                "parkour.menu_info": "Select a stage and press Start. The first 5 stages now act as a stronger vertical slice, and all 360 stages carry authored lesson, checkpoint, and fail-behavior metadata.",
                **{f"parkour.zone.{index}": name for index, name in enumerate([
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
                ], start=1)}
            },
            "tr": {
                "parkour.subtitle": "Madalya, checkpoint ve kontrollu kaoslu 360 bolumluk parkur",
                "parkour.menu_info": "Bir bolum sec ve baslat. Ilk 5 bolum artik daha guclu bir dikey dilim gibi calisir; tum 360 bolum de hazir ders, checkpoint ve fail davranisi verisi tasir.",
                **{f"parkour.zone.{index}": name for index, name in enumerate([
                    "Isinma Catilari",
                    "Bilboard Bloklari",
                    "Fabrika Havasi",
                    "Eskiz Kuleleri",
                    "Neon Saftlar",
                    "Metro Iskeletleri",
                    "Firtina Raylari",
                    "Final Silueti",
                    "Camasir Sicrama Bolgesi",
                    "Anten Sokagi",
                    "Kopuk Tabela Dokumu",
                    "Bulut Vinc Sirasi",
                    "Sticker Iskelesi",
                    "Sinyal Yigini",
                    "Ay Isikli Su Depolari",
                    "Turbo Havalandirma Tepeleri",
                    "Cam Ray Bahcesi",
                    "Zafer Dusus Kulesi",
                ], start=1)}
            },
        },
    },
    "chaos-street-arena": {
        "game_id": "chaos_street_arena",
        "public_name": "Chaos Street Arena",
        "groups": "18 maps x 20 missions",
        "catalog": {
            "breakable_props": make_ids("chaos_breakable_prop", 120),
            "npc_archetypes": make_ids("chaos_npc_archetype", 24),
            "boss_phase_cards": make_ids("chaos_boss_phase", 36),
            "audio_variants": make_ids("chaos_sfx", 72),
        },
        "localization": {
            "en": {
                "chaos.menu_info": "Select a mission and press Start. The first 5 missions now act as a true vertical slice, and the full 360-mission campaign is generated through the same data pipeline as the other Umuty games.",
                **{f"chaos.map.{index}": name for index, name in enumerate([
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
                ], start=1)}
            },
            "tr": {
                "chaos.menu_info": "Bir gorev sec ve baslat. Ilk 5 gorev artik gercek bir dikey dilim gibi calisir ve tam 360 gorevlik kampanya diger Umuty oyunlariyla ayni veri hattindan uretilir.",
                **{f"chaos.map.{index}": name for index, name in enumerate([
                    "Kose Market",
                    "Yemek Kati",
                    "Apartman Lobisi",
                    "Cati Partisi",
                    "Mini Spor Salonu",
                    "Otopark",
                    "Arcade Salonu",
                    "Arka Sokak Bloku",
                    "Ofis Kati",
                    "Gece Seridi",
                    "Camasir Savas Odasi",
                    "Atistirma Deposu",
                    "Metro Kiosku",
                    "AVM Fiskiyesi",
                    "Oyuncak Avlusu",
                    "Cati Anteni",
                    "Nakliye Sahasi",
                    "Final Neon Bloku",
                ], start=1)}
            },
        },
    },
}

AUDIO_REFS = {
    "meme-dash-arena": [
        "cc0/kenney/common/ui_select.ogg",
        "cc0/kenney/common/ui_confirm.ogg",
        "cc0/kenney/common/ui_back.ogg",
        "cc0/kenney/meme-dash-arena/dash_jump.ogg",
        "cc0/kenney/meme-dash-arena/dash_coin.ogg",
        "cc0/kenney/meme-dash-arena/dash_clear.ogg",
        "cc0/kenney/meme-dash-arena/dash_fail.ogg",
        "meme-dash-arena/meme_loop.wav",
    ],
    "merge-shitpost-market": [
        "cc0/kenney/common/ui_select.ogg",
        "cc0/kenney/common/ui_confirm.ogg",
        "cc0/kenney/common/ui_back.ogg",
        "cc0/kenney/merge-meme-market/merge_pop.ogg",
        "cc0/kenney/merge-meme-market/merge_win.ogg",
        "merge-meme-market/merge_loop.wav",
    ],
    "parkur-fail-simulator": [
        "cc0/kenney/common/ui_select.ogg",
        "cc0/kenney/common/ui_confirm.ogg",
        "cc0/kenney/common/ui_back.ogg",
        "cc0/kenney/parkour-fail-simulator/parkour_jump.ogg",
        "cc0/kenney/parkour-fail-simulator/parkour_fail.ogg",
        "cc0/kenney/parkour-fail-simulator/parkour_goal.ogg",
        "parkour-fail-simulator/parkour_loop.wav",
    ],
    "chaos-street-arena": [
        "cc0/kenney/common/ui_select.ogg",
        "cc0/kenney/common/ui_confirm.ogg",
        "cc0/kenney/common/ui_back.ogg",
        "cc0/kenney/chaos-street-arena/chaos_hit.ogg",
        "cc0/kenney/chaos-street-arena/chaos_throw.ogg",
        "cc0/kenney/chaos-street-arena/chaos_break.ogg",
        "cc0/kenney/chaos-street-arena/chaos_alarm.ogg",
        "cc0/kenney/chaos-street-arena/chaos_clear.ogg",
        "cc0/kenney/chaos-street-arena/chaos_fail.ogg",
        "chaos-street-arena/chaos_loop.wav",
    ],
}


def prepare_runtime_roots(slug_name: str) -> list[dict]:
    game_root = ROOT / "games" / slug_name / "godot"
    audio_root = game_root / "audio"
    if audio_root.is_symlink():
        audio_root.unlink()
    audio_root.mkdir(parents=True, exist_ok=True)
    assets_root = game_root / "assets"
    assets_root.mkdir(parents=True, exist_ok=True)
    for directory in [audio_root, assets_root]:
        keep = directory / ".gitkeep"
        if not keep.exists():
            keep.write_text("", encoding="utf-8")

    manifest_audio: list[dict] = []
    for rel_path in AUDIO_REFS[slug_name]:
        source = ROOT / "audio" / "rendered" / rel_path
        target = audio_root / rel_path
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)
        import_source = Path(str(source) + ".import")
        if import_source.exists():
            shutil.copy2(import_source, Path(str(target) + ".import"))
        license_status = "cc0_1_0" if rel_path.startswith("cc0/") else "internal_original"
        manifest_audio.append(
            {
                "asset_id": f"{slug_name.replace('-', '_')}_audio_{target.stem}",
                "source_path": str(source.relative_to(ROOT)),
                "export_target": str(target.relative_to(ROOT)),
                "license_status": license_status,
                "usage": "runtime_audio",
            }
        )
    return manifest_audio


def asset_manifest(slug_name: str, game: dict, audio_entries: list[dict]) -> dict:
    return {
        "schema_version": 1,
        "game_id": game["game_id"],
        "public_name": game["public_name"],
        "runtime_roots": [
            f"games/{slug_name}/godot/assets",
            f"games/{slug_name}/godot/audio",
        ],
        "allowed_license_status": [
            "internal_original",
            "cc0_1_0",
            "public_domain",
            "ofl_1_1",
        ],
        "banned_material": [
            "brand_logos",
            "real_meme_faces",
            "celebrity_or_streamer_likeness",
            "song_clips",
            "fan_art",
            "social_media_screenshots",
            "unclear_no_copyright_claims",
        ],
        "external_sources": [],
        "assets": [],
        "audio": audio_entries,
    }


def content_catalog(game: dict) -> dict:
    return {
        "schema_version": 1,
        "game_id": game["game_id"],
        "target_stage_count": TARGET_STAGE_COUNT,
        "group_structure": game["groups"],
        "status": "production_backlog",
        "catalogs": game["catalog"],
    }


def expansion_blueprint(game: dict) -> dict:
    return {
        "schema_version": 2,
        "game_id": game["game_id"],
        "current_v1_stage_count": TARGET_STAGE_COUNT,
        "expansion_targets": [
            {
                "milestone": "post_360_quality_pass",
                "primary_stage_count": 540,
                "structure": "27 groups x 20 stages",
                "purpose": "Only expand after every current 360 stage has a visual, audio, reward, and difficulty pass.",
            },
            {
                "milestone": "live_ops_archive",
                "primary_stage_count": 720,
                "structure": "36 groups x 20 stages",
                "purpose": "Long-tail seasonal content after mobile performance and retention are proven.",
            },
            {
                "milestone": "ultimate_collection",
                "primary_stage_count": 1080,
                "structure": "54 groups x 20 stages",
                "purpose": "Archive-scale target, not allowed until tooling can produce and validate content safely.",
            },
        ],
        "production_slices": [
            {
                "slice_id": "vertical_slice_quality_anchor",
                "deliverables": [
                    "one screenshot-ready scene",
                    "one runtime-used atlas family",
                    "one animation or state-feedback family",
                    "at least three SFX variants for the core action",
                ],
            },
            {
                "slice_id": "asset_manifest_pipeline",
                "deliverables": [
                    "per-game source/runtime asset roots",
                    "per-game manifest",
                    "license provenance for every external asset",
                    "runtime-only optimized exports",
                ],
            },
            {
                "slice_id": "360_content_quality_pass",
                "deliverables": [
                    "all 360 stages validated",
                    "difficulty curve reviewed",
                    "reward loop reviewed",
                    "English and Turkish text complete",
                ],
            },
        ],
        "mechanic_backlog": list(game["catalog"].keys()),
        "visual_backlog": [
            "sprite atlases",
            "animated actors",
            "prop/item silhouettes",
            "store screenshot scenes",
            "per-group background kits",
        ],
        "audio_backlog": [
            "core action variants",
            "reward variants",
            "fail variants",
            "ambient loops",
            "mix pass for mobile speakers",
        ],
        "legal_safety_rules": [
            "Only internal_original, cc0_1_0, public_domain, or ofl_1_1 assets are allowed.",
            "Every external asset needs an exact source page and license proof.",
            "No brand logos, real meme faces, copyrighted characters, fan art, celebrity likenesses, song clips, or social media screenshots.",
            "Mixed-license sites require per-asset review; no bulk imports from search results.",
        ],
    }


def patch_localization(slug_name: str, game: dict) -> None:
    path = ROOT / "games" / slug_name / "godot" / "data" / "localization.json"
    payload = load_json(path)
    locales = payload.setdefault("locales", {})
    for locale_code, values in game["localization"].items():
        bucket = locales.setdefault(locale_code, {})
        bucket.update(values)
    write_json(path, payload)


def main() -> None:
    for slug_name, game in GAMES.items():
        game_root = ROOT / "games" / slug_name / "godot"
        audio_entries = prepare_runtime_roots(slug_name)
        write_json(game_root / "data" / "asset_manifest.json", asset_manifest(slug_name, game, audio_entries))
        write_json(game_root / "data" / "content_catalog.json", content_catalog(game))
        write_json(game_root / "data" / "content_expansion.json", expansion_blueprint(game))
        patch_localization(slug_name, game)


if __name__ == "__main__":
    main()
