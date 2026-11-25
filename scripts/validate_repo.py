#!/usr/bin/env python3
# ═══════════════════════════════════════════════════════════════════════════
# BU BETİK ÖLÜ — 2026-08-13 denetiminde tespit edildi. YERİNE:
#     python3 tools/qa/release_gate.py
# ═══════════════════════════════════════════════════════════════════════════
# Aşağıdaki kod `meme-dash-arena`, `merge-shitpost-market`,
# `parkur-fail-simulator`, `chaos-street-arena` adlı DÖRT oyunu denetliyor.
# Bu oyunlar depoda YOK; yayınlanacak sekiz oyunun hiçbiri burada geçmiyor.
# Yani "yayın öncesi doğrulama var" kaydı vardı ama doğrulama gerçek ürünü
# hiç görmemişti — belgenin varlığı denetimin yerine geçmişti.
#
# Silinmedi çünkü içindeki manifest/lisans şeması ileride işe yarayabilir.
# Ama ÇALIŞTIRILMAMALI: sonucu ne olursa olsun bugünkü ürün hakkında hiçbir
# şey söylemiyor.
# ═══════════════════════════════════════════════════════════════════════════
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAME_SLUGS = [
    "meme-dash-arena",
    "merge-shitpost-market",
    "parkur-fail-simulator",
    "chaos-street-arena",
]
ALLOWED_LICENSES = {"internal_original", "cc0_1_0", "public_domain", "ofl_1_1"}
IGNORED_RUNTIME_FILES = {".gitkeep", ".DS_Store"}


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def validate_stage_counts() -> list[str]:
    errors = []
    targets = [
        (
            ROOT / "games/meme-dash-arena/godot/data/stages.json",
            ROOT / "games/meme-dash-arena/godot/data/game_config.json",
        ),
        (
            ROOT / "games/merge-shitpost-market/godot/data/stages.json",
            ROOT / "games/merge-shitpost-market/godot/data/game_config.json",
        ),
        (
            ROOT / "games/parkur-fail-simulator/godot/data/stages.json",
            ROOT / "games/parkur-fail-simulator/godot/data/game_config.json",
        ),
        (
            ROOT / "games/chaos-street-arena/godot/data/stages.json",
            ROOT / "games/chaos-street-arena/godot/data/game_config.json",
        ),
    ]
    for stage_path, config_path in targets:
        stages = load_json(stage_path).get("stages", [])
        expected = int(load_json(config_path).get("primary_stage_count", 0))
        if expected <= 0:
            errors.append(f"{config_path}: primary_stage_count must be a positive integer")
            continue
        if len(stages) != expected:
            errors.append(f"{stage_path}: expected {expected} stages from {config_path.name}, found {len(stages)}")
    return errors


def validate_stage_metadata() -> list[str]:
    errors = []
    requirements = {
        ROOT / "games/meme-dash-arena/godot/data/stages.json": [
            "theme_id",
            "skyline_style",
            "decal_style",
            "light_band",
            "music_cue",
        ],
        ROOT / "games/merge-shitpost-market/godot/data/stages.json": [
            "theme_id",
            "shelf_style",
            "poster_motif",
            "counter_prop",
            "music_cue",
        ],
        ROOT / "games/parkur-fail-simulator/godot/data/stages.json": [
            "theme_id",
            "skyline_style",
            "deco_pattern",
            "horizon_glow",
            "music_cue",
        ],
        ROOT / "games/chaos-street-arena/godot/data/stages.json": [
            "theme_id",
            "setpiece_style",
            "lighting_mode",
            "music_cue",
        ],
    }
    for path, keys in requirements.items():
        stages = load_json(path).get("stages", [])
        for stage in stages:
            missing = [key for key in keys if key not in stage]
            if missing:
                errors.append(f"{path}: stage {stage.get('stage_id')} missing metadata keys {missing}")
    return errors


def validate_manifest(path: Path) -> list[str]:
    errors = []
    manifest = load_json(path).get("assets", [])
    for asset in manifest:
        if asset.get("license_status") not in ALLOWED_LICENSES:
            errors.append(f"{path}: asset {asset.get('asset_id')} has unsupported license status")
        source = ROOT / asset.get("source_path", "")
        export_target = ROOT / asset.get("export_target", "")
        if not source.exists():
            errors.append(f"{path}: missing source file {source}")
        if not export_target.exists():
            errors.append(f"{path}: missing export target {export_target}")
    return errors


def validate_game_asset_manifest(slug: str) -> list[str]:
    errors = []
    manifest_path = ROOT / "games" / slug / "godot" / "data" / "asset_manifest.json"
    if not manifest_path.exists():
        return [f"{manifest_path}: missing per-game asset manifest"]
    manifest = load_json(manifest_path)
    for key in ["schema_version", "game_id", "runtime_roots", "allowed_license_status", "assets", "audio"]:
        if key not in manifest:
            errors.append(f"{manifest_path}: missing key '{key}'")
    unsupported = sorted(set(manifest.get("allowed_license_status", [])) - ALLOWED_LICENSES)
    if unsupported:
        errors.append(f"{manifest_path}: unsupported allowed license states {unsupported}")

    manifest_entries = manifest.get("assets", []) + manifest.get("audio", [])
    registered_paths = set()
    for entry in manifest_entries:
        license_status = entry.get("license_status")
        if license_status not in ALLOWED_LICENSES:
            errors.append(f"{manifest_path}: entry {entry.get('asset_id')} has unsupported license status")
        for path_key in ["source_path", "export_target"]:
            value = entry.get(path_key)
            if not value:
                continue
            resolved = ROOT / value
            registered_paths.add(resolved.resolve())
            if not resolved.exists():
                errors.append(f"{manifest_path}: entry {entry.get('asset_id')} missing {path_key} {resolved}")

    for root_key in ["assets", "audio"]:
        runtime_root = ROOT / "games" / slug / "godot" / root_key
        runtime_root.mkdir(parents=True, exist_ok=True)
        for file_path in runtime_root.rglob("*"):
            if not file_path.is_file() or file_path.name in IGNORED_RUNTIME_FILES or file_path.suffix == ".import":
                continue
            if file_path.resolve() not in registered_paths:
                errors.append(f"{manifest_path}: unmanifested runtime file {file_path}")
    return errors


def validate_content_catalog(slug: str) -> list[str]:
    errors = []
    catalog_path = ROOT / "games" / slug / "godot" / "data" / "content_catalog.json"
    config_path = ROOT / "games" / slug / "godot" / "data" / "game_config.json"
    if not catalog_path.exists():
        return [f"{catalog_path}: missing content catalog"]
    catalog = load_json(catalog_path)
    config = load_json(config_path)
    target_stage_count = int(catalog.get("target_stage_count", 0))
    primary_stage_count = int(config.get("primary_stage_count", 0))
    if target_stage_count != primary_stage_count:
        errors.append(f"{catalog_path}: target_stage_count must match game_config primary_stage_count")
    catalogs = catalog.get("catalogs", {})
    minimums = {
        "meme-dash-arena": {"obstacle_variants": 36, "mutator_cards": 30, "cosmetics": 100, "audio_variants": 48},
        "merge-shitpost-market": {"item_icons": 180, "board_skins": 40, "order_cards": 80, "audio_variants": 48},
        "parkur-fail-simulator": {"obstacle_variants": 70, "costumes": 40, "fail_gallery_cards": 80, "audio_variants": 48},
        "chaos-street-arena": {"breakable_props": 120, "npc_archetypes": 24, "boss_phase_cards": 36, "audio_variants": 72},
    }[slug]
    for key, minimum in minimums.items():
        values = catalogs.get(key, [])
        if not isinstance(values, list) or len(values) < minimum:
            errors.append(f"{catalog_path}: '{key}' must contain at least {minimum} entries")
    return errors


def validate_localization_files() -> list[str]:
    errors = []
    targets = [
        ROOT / "shared/godot/umuty_core/resources/localization/common.json",
        ROOT / "games/meme-dash-arena/godot/data/localization.json",
        ROOT / "games/merge-shitpost-market/godot/data/localization.json",
        ROOT / "games/parkur-fail-simulator/godot/data/localization.json",
        ROOT / "games/chaos-street-arena/godot/data/localization.json",
    ]
    for target in targets:
        payload = load_json(target)
        locales = payload.get("locales", {})
        for locale_code in ("en", "tr"):
            if locale_code not in locales:
                errors.append(f"{target}: missing locale bucket '{locale_code}'")
            elif not isinstance(locales[locale_code], dict) or not locales[locale_code]:
                errors.append(f"{target}: locale bucket '{locale_code}' is empty")
        if "en" in locales and "tr" in locales and isinstance(locales["en"], dict) and isinstance(locales["tr"], dict):
            en_keys = set(locales["en"].keys())
            tr_keys = set(locales["tr"].keys())
            missing_in_tr = sorted(en_keys - tr_keys)
            missing_in_en = sorted(tr_keys - en_keys)
            if missing_in_tr:
                errors.append(f"{target}: missing Turkish keys {missing_in_tr}")
            if missing_in_en:
                errors.append(f"{target}: missing English keys {missing_in_en}")
    return errors


def validate_expansion_blueprints() -> list[str]:
    errors = []
    targets = [
        (
            ROOT / "games/meme-dash-arena/godot/data/content_expansion.json",
            ROOT / "games/meme-dash-arena/godot/data/game_config.json",
        ),
        (
            ROOT / "games/merge-shitpost-market/godot/data/content_expansion.json",
            ROOT / "games/merge-shitpost-market/godot/data/game_config.json",
        ),
        (
            ROOT / "games/parkur-fail-simulator/godot/data/content_expansion.json",
            ROOT / "games/parkur-fail-simulator/godot/data/game_config.json",
        ),
        (
            ROOT / "games/chaos-street-arena/godot/data/content_expansion.json",
            ROOT / "games/chaos-street-arena/godot/data/game_config.json",
        ),
    ]
    required_lists = [
        "expansion_targets",
        "production_slices",
        "mechanic_backlog",
        "visual_backlog",
        "audio_backlog",
        "legal_safety_rules",
    ]
    for blueprint_path, config_path in targets:
        blueprint = load_json(blueprint_path)
        config = load_json(config_path)
        current_count = int(config.get("primary_stage_count", 0))
        if current_count != 360:
            errors.append(f"{config_path}: primary_stage_count must be 360 for the mega-content target")
        if int(blueprint.get("current_v1_stage_count", 0)) != current_count:
            errors.append(f"{blueprint_path}: current_v1_stage_count must match {config_path.name}")
        for key in required_lists:
            value = blueprint.get(key, [])
            if not isinstance(value, list) or not value:
                errors.append(f"{blueprint_path}: '{key}' must be a non-empty list")
        previous_count = current_count
        for target in blueprint.get("expansion_targets", []):
            target_count = int(target.get("primary_stage_count", 0))
            if target_count <= previous_count:
                errors.append(f"{blueprint_path}: expansion target counts must increase above {previous_count}")
            previous_count = target_count
    return errors


def main() -> int:
    errors = []
    errors.extend(validate_stage_counts())
    errors.extend(validate_stage_metadata())
    errors.extend(validate_manifest(ROOT / "assets/manifest/visual_assets.json"))
    errors.extend(validate_manifest(ROOT / "audio/manifest/audio_assets.json"))
    errors.extend(validate_localization_files())
    errors.extend(validate_expansion_blueprints())
    for slug in GAME_SLUGS:
        errors.extend(validate_game_asset_manifest(slug))
        errors.extend(validate_content_catalog(slug))
    if errors:
        for error in errors:
            print(error)
        return 1
    print("Validation passed: 360-stage data, manifests, localization files, expansion blueprints, and per-game content catalogs are consistent.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
