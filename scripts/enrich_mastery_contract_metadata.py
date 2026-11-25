#!/usr/bin/env python3
"""Add bilingual mastery contract metadata to every Godot stage/mission."""

from __future__ import annotations

import json
from hashlib import sha1
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


GOAL_COPY = {
    "coin_route": ("Route %s tokens", "%s token rotala"),
    "near_miss": ("Thread %s near misses", "%s yakin gecis yap"),
    "finish_with_moves": ("Bank %s spare moves", "%s hamle sakla"),
    "max_tier": ("Build tier %s item", "Tier %s esya kur"),
    "gold_time": ("Beat gold time %ss", "Gold zamani %ss gec"),
    "no_fall": ("Clear without falling", "Dusmeden bitir"),
    "combo_peak": ("Peak combo %s", "Kombo zirvesi %s"),
    "prop_breaks": ("Break %s props", "%s esya kir"),
}


GAMES = {
    "meme-dash-arena": {
        "path": ROOT / "games/meme-dash-arena/godot/data/stages.json",
        "chapter_key": "world_id",
        "reward_en": "Perfect contracts turn the route into a collectible finish-card chase.",
        "reward_tr": "Kusursuz kontratlar rotayi koleksiyonluk finish kart kovalamacasina cevirir.",
        "pressure_en": "Hold lane clarity while the token route tempts risky greed.",
        "pressure_tr": "Token rotasi riskli hirs isterken serit okunurlugunu koru.",
        "patterns": ["token_spine", "near_miss_gate", "star_route"],
    },
    "merge-shitpost-market": {
        "path": ROOT / "games/merge-shitpost-market/godot/data/stages.json",
        "chapter_key": "district_id",
        "reward_en": "Perfect contracts make the shelf album feel earned, not accidental.",
        "reward_tr": "Kusursuz kontratlar raf albumunu tesaduf degil kazanilmis hissettirir.",
        "pressure_en": "Balance spare moves against tier greed before the queue turns loud.",
        "pressure_tr": "Kuyruk gurultulenmeden once yedek hamle ile tier hirsini dengele.",
        "patterns": ["receipt_meter", "tier_stack", "cash_stamp"],
    },
    "parkur-fail-simulator": {
        "path": ROOT / "games/parkur-fail-simulator/godot/data/stages.json",
        "chapter_key": "zone_id",
        "reward_en": "Perfect contracts turn clean timing into a replayable stunt postcard.",
        "reward_tr": "Kusursuz kontratlar temiz zamanlamayi tekrar oynanir stunt kartpostalina cevirir.",
        "pressure_en": "Keep medal pace without letting the fail comedy steal the landing.",
        "pressure_tr": "Fail komedisi inisi calmadan madalya temposunu koru.",
        "patterns": ["medal_lane", "no_fall_ring", "ghost_split"],
    },
    "chaos-street-arena": {
        "path": ROOT / "games/chaos-street-arena/godot/data/stages.json",
        "chapter_key": "map_id",
        "reward_en": "Perfect contracts make the arena chaos feel directed and repeatable.",
        "reward_tr": "Kusursuz kontratlar arena kaosunu yonetilmis ve tekrar oynanir hissettirir.",
        "pressure_en": "Build style without burying the prop reads under crowd noise.",
        "pressure_tr": "Kalabalik gurultusu esya okumasini gommeden stil kur.",
        "patterns": ["combo_riser", "prop_chain", "director_stamp"],
    },
}


def contract_seed(slug: str, stage_id: int, chapter_id: int) -> int:
    digest = sha1(f"mastery:{slug}:{chapter_id}:{stage_id}".encode("utf-8")).hexdigest()
    return int(digest[:8], 16)


def goal_line(goal: dict) -> tuple[str, str]:
    goal_type = str(goal.get("type", "goal"))
    target = goal.get("target", 1)
    copy_en, copy_tr = GOAL_COPY.get(goal_type, ("Complete %s", "%s tamamla"))
    if goal_type == "no_fall":
        return copy_en, copy_tr
    return copy_en % target, copy_tr % target


def enrich_game(slug: str, config: dict) -> int:
    path: Path = config["path"]
    payload = json.loads(path.read_text(encoding="utf-8"))
    stages = payload.get("stages", [])
    changed = 0
    for stage in stages:
        stage_id = int(stage.get("stage_id", 1))
        chapter_id = int(stage.get(config["chapter_key"], 1))
        display_name = str(stage.get("display_name", stage_id))
        goals = stage.get("mastery_goals", [])
        primary_en, primary_tr = goal_line(goals[0]) if len(goals) > 0 else ("Clear the stage", "Bolumu bitir")
        secondary_en, secondary_tr = goal_line(goals[1]) if len(goals) > 1 else ("Replay cleanly", "Temiz tekrar oyna")
        seed = contract_seed(slug, stage_id, chapter_id)
        difficulty = max(1, min(6, 1 + chapter_id // 2 + (stage_id % 5)))
        desired = {
            "mastery_contract_title_en": "Mastery Contract / %s" % display_name,
            "mastery_contract_title_tr": "Mastery Kontrati / %s" % display_name,
            "mastery_primary_en": primary_en,
            "mastery_primary_tr": primary_tr,
            "mastery_secondary_en": secondary_en,
            "mastery_secondary_tr": secondary_tr,
            "mastery_reward_en": config["reward_en"],
            "mastery_reward_tr": config["reward_tr"],
            "mastery_pressure_en": config["pressure_en"],
            "mastery_pressure_tr": config["pressure_tr"],
            "mastery_icon_seed": seed % 10_000,
            "mastery_difficulty": difficulty,
            "mastery_meter_slots": 4 + (seed % 3),
            "mastery_pattern_id": config["patterns"][seed % len(config["patterns"])],
        }
        for key, value in desired.items():
            if stage.get(key) != value:
                stage[key] = value
                changed += 1
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{slug}: enriched {changed} mastery contract fields")
    return changed


def main() -> int:
    total = 0
    for slug, config in GAMES.items():
        total += enrich_game(slug, config)
    print(f"total: {total}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
