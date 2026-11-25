#!/usr/bin/env python3
"""Add bilingual progression-map metadata to every Godot stage/mission."""

from __future__ import annotations

import json
from collections import Counter
from hashlib import sha1
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


GAMES = {
    "meme-dash-arena": {
        "path": ROOT / "games/meme-dash-arena/godot/data/stages.json",
        "chapter_key": "world_id",
        "chapter_name_key": "world_name",
        "index_key": "stage_index",
        "title_en": "Runner Map",
        "title_tr": "Runner Haritasi",
        "node_en": "Run node",
        "node_tr": "Kosucu dugumu",
        "hint_en": "This node links the current route to {setpiece} without hiding the lane-read lesson.",
        "hint_tr": "Bu dugum mevcut rotayi {setpiece} beatine baglar ve serit okuma dersini gizlemez.",
        "unlock_en": "Clear the previous run to open the next boardwalk marker.",
        "unlock_tr": "Sonraki boardwalk isaretini acmak icin onceki kosuyu temizle.",
        "patterns": ["lane_ladder", "token_path", "finish_gate"],
    },
    "merge-shitpost-market": {
        "path": ROOT / "games/merge-shitpost-market/godot/data/stages.json",
        "chapter_key": "district_id",
        "chapter_name_key": "district_name",
        "index_key": "mission_index",
        "title_en": "Market Route",
        "title_tr": "Market Rotasi",
        "node_en": "Order node",
        "node_tr": "Siparis dugumu",
        "hint_en": "This node moves the counter route toward {setpiece} while the board economy stays readable.",
        "hint_tr": "Bu dugum kasa rotasini {setpiece} beatine tasir ve board ekonomisi okunur kalir.",
        "unlock_en": "Clear the previous receipt to unlock the next shelf stop.",
        "unlock_tr": "Sonraki raf duragini acmak icin onceki fisi temizle.",
        "patterns": ["receipt_lane", "shelf_steps", "coupon_path"],
    },
    "parkur-fail-simulator": {
        "path": ROOT / "games/parkur-fail-simulator/godot/data/stages.json",
        "chapter_key": "zone_id",
        "chapter_name_key": "zone_name",
        "index_key": "stage_index",
        "title_en": "Stunt Route",
        "title_tr": "Stunt Rotasi",
        "node_en": "Stunt node",
        "node_tr": "Stunt dugumu",
        "hint_en": "This node marks the next roof beat toward {setpiece} while the fail lesson stays fair.",
        "hint_tr": "Bu dugum sonraki cati beatini {setpiece} yonune isaretler ve fail dersi adil kalir.",
        "unlock_en": "Clear the previous roof to open the next stunt marker.",
        "unlock_tr": "Sonraki stunt isaretini acmak icin onceki catiyi temizle.",
        "patterns": ["roof_steps", "medal_path", "checkpoint_chain"],
    },
    "chaos-street-arena": {
        "path": ROOT / "games/chaos-street-arena/godot/data/stages.json",
        "chapter_key": "map_id",
        "chapter_name_key": "map_name",
        "index_key": "mission_index",
        "title_en": "Director Map",
        "title_tr": "Director Haritasi",
        "node_en": "Scene node",
        "node_tr": "Sahne dugumu",
        "hint_en": "This node frames the arena route toward {setpiece} while sandbox readability stays intact.",
        "hint_tr": "Bu dugum arena rotasini {setpiece} beatine cerceveler ve sandbox okunurlugu korunur.",
        "unlock_en": "Clear the previous scene to open the next street marker.",
        "unlock_tr": "Sonraki sokak isaretini acmak icin onceki sahneyi temizle.",
        "patterns": ["scene_ladder", "prop_route", "hazard_path"],
    },
}


def progression_seed(slug: str, stage_id: int, chapter_id: int, node_index: int) -> int:
    digest = sha1(f"progression:{slug}:{chapter_id}:{stage_id}:{node_index}".encode("utf-8")).hexdigest()
    return int(digest[:8], 16)


def enrich_game(slug: str, config: dict) -> int:
    path: Path = config["path"]
    payload = json.loads(path.read_text(encoding="utf-8"))
    stages = payload.get("stages", [])
    counts = Counter(int(stage.get(config["chapter_key"], 1)) for stage in stages)
    changed = 0
    for stage in stages:
        stage_id = int(stage.get("stage_id", 1))
        chapter_id = int(stage.get(config["chapter_key"], 1))
        chapter_name = str(stage.get(config["chapter_name_key"], "Map %02d" % chapter_id))
        node_index = int(stage.get(config["index_key"], 1))
        total_nodes = int(counts[chapter_id])
        seed = progression_seed(slug, stage_id, chapter_id, node_index)
        progress = round(float(node_index) / float(max(total_nodes, 1)), 4)
        pattern = config["patterns"][seed % len(config["patterns"])]
        setpiece = str(stage.get("setpiece_hook", "setpiece beat"))
        desired = {
            "progression_map_title_en": "%s / %s" % (config["title_en"], chapter_name),
            "progression_map_title_tr": "%s / %s" % (config["title_tr"], chapter_name),
            "progression_node_label_en": "%s %02d/%02d" % (config["node_en"], node_index, total_nodes),
            "progression_node_label_tr": "%s %02d/%02d" % (config["node_tr"], node_index, total_nodes),
            "progression_route_hint_en": config["hint_en"].format(setpiece=setpiece),
            "progression_route_hint_tr": config["hint_tr"].format(setpiece=setpiece),
            "progression_unlock_hint_en": config["unlock_en"],
            "progression_unlock_hint_tr": config["unlock_tr"],
            "progression_node_seed": seed % 10_000,
            "progression_path_index": node_index,
            "progression_total_nodes": total_nodes,
            "progression_arc_progress": progress,
            "progression_node_tier": 1 + min(5, (node_index - 1) // 10),
            "progression_pattern_id": pattern,
        }
        for key, value in desired.items():
            if stage.get(key) != value:
                stage[key] = value
                changed += 1
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{slug}: enriched {changed} progression map fields")
    return changed


def main() -> int:
    total = 0
    for slug, config in GAMES.items():
        total += enrich_game(slug, config)
    print(f"total: {total}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
