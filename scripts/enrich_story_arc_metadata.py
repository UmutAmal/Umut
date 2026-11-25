#!/usr/bin/env python3
"""Add bilingual story arc metadata to every Godot stage/mission."""

from __future__ import annotations

import json
from hashlib import sha1
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


GAMES = {
    "meme-dash-arena": {
        "path": ROOT / "games/meme-dash-arena/godot/data/stages.json",
        "chapter_key": "world_id",
        "name_key": "world_name",
        "arc_label_en": "Runner Arc",
        "arc_label_tr": "Runner Arki",
        "rivals": [
            ("Static Coach", "Static Coach"),
            ("Wrong-Lane Crew", "Yanlis Serit Ekibi"),
            ("Token Siren", "Token Sireni"),
            ("Finish Card Judge", "Finish Kart Hakemi"),
        ],
        "moods": [
            ("Clean read under noise", "Gurultu altinda temiz okuma"),
            ("Route greed control", "Rota hirsini kontrol"),
            ("Comedy danger rhythm", "Komedi tehlike ritmi"),
            ("Final sprint pressure", "Final sprint baskisi"),
        ],
        "stakes_en": "Keep the route readable through {setpiece} while {focus} stays fair.",
        "stakes_tr": "{setpiece} icinden rotayi okunur tut; {focus} adil kalsin.",
    },
    "merge-shitpost-market": {
        "path": ROOT / "games/merge-shitpost-market/godot/data/stages.json",
        "chapter_key": "district_id",
        "name_key": "district_name",
        "arc_label_en": "Market Arc",
        "arc_label_tr": "Market Arki",
        "rivals": [
            ("Receipt Inspector", "Fis Denetcisi"),
            ("Queue Caller", "Kuyruk Cagirani"),
            ("Shelf Planner", "Raf Plancisi"),
            ("Cash Sprint Clerk", "Nakit Sprint Kasiyeri"),
        ],
        "moods": [
            ("Tidy board pressure", "Duzenli board baskisi"),
            ("Combo cash timing", "Kombo nakit zamanlamasi"),
            ("Album stamp chase", "Album damga kovalamasi"),
            ("Rush order focus", "Hizli siparis odagi"),
        ],
        "stakes_en": "Make {setpiece} feel profitable while {focus} remains readable.",
        "stakes_tr": "{setpiece} karlilik hissi versin; {focus} okunur kalsin.",
    },
    "parkur-fail-simulator": {
        "path": ROOT / "games/parkur-fail-simulator/godot/data/stages.json",
        "chapter_key": "zone_id",
        "name_key": "zone_name",
        "arc_label_en": "Stunt Arc",
        "arc_label_tr": "Stunt Arki",
        "rivals": [
            ("Timing Coach", "Zamanlama Coach"),
            ("Fake Finish Crew", "Sahte Bitis Ekibi"),
            ("Checkpoint Marshal", "Checkpoint Sefi"),
            ("Medal Clock", "Madalya Saati"),
        ],
        "moods": [
            ("Readable fail comedy", "Okunur fail komedisi"),
            ("Recovery route rhythm", "Toparlanma rota ritmi"),
            ("Medal pace tension", "Madalya tempo gerilimi"),
            ("Clean landing proof", "Temiz inis kaniti"),
        ],
        "stakes_en": "Turn {setpiece} into a fair stunt lesson before {focus} breaks the run.",
        "stakes_tr": "{focus} kosuyu bozmadan once {setpiece} adil bir stunt dersine donussun.",
    },
    "chaos-street-arena": {
        "path": ROOT / "games/chaos-street-arena/godot/data/stages.json",
        "chapter_key": "map_id",
        "name_key": "map_name",
        "arc_label_en": "Director Arc",
        "arc_label_tr": "Director Arki",
        "rivals": [
            ("Prop Wrangler", "Esya Yoneticisi"),
            ("Crowd Editor", "Kalabalik Editoru"),
            ("Hazard Caller", "Tuzak Cagirani"),
            ("Combo Director", "Kombo Yonetmeni"),
        ],
        "moods": [
            ("Readable arena mess", "Okunur arena karmasasi"),
            ("Prop-chain pressure", "Esya zinciri baskisi"),
            ("Crowd spacing drama", "Kalabalik mesafe drami"),
            ("Sandbox scene payoff", "Sandbox sahne odulu"),
        ],
        "stakes_en": "Stage {setpiece} as a readable arena beat while {focus} stays under control.",
        "stakes_tr": "{setpiece} okunur bir arena vurusuna donussun; {focus} kontrolde kalsin.",
    },
}


def story_seed(slug: str, stage_id: int, chapter_id: int) -> int:
    digest = sha1(f"{slug}:{chapter_id}:{stage_id}".encode("utf-8")).hexdigest()
    return int(digest[:8], 16) % 10_000


def enrich_game(slug: str, config: dict) -> int:
    path: Path = config["path"]
    payload = json.loads(path.read_text(encoding="utf-8"))
    stages = payload.get("stages", [])
    changed = 0
    for stage in stages:
        stage_id = int(stage.get("stage_id", 1))
        chapter_id = int(stage.get(config["chapter_key"], 1))
        chapter_name = str(stage.get(config["name_key"], "Arc %02d" % chapter_id))
        rival_en, rival_tr = config["rivals"][(chapter_id - 1) % len(config["rivals"])]
        mood_en, mood_tr = config["moods"][(stage_id + chapter_id - 2) % len(config["moods"])]
        setpiece = str(stage.get("setpiece_hook", "setpiece beat"))
        focus = str(stage.get("playtest_focus", "clarity"))
        desired = {
            "story_chapter_index": chapter_id,
            "story_chapter_en": "%s %02d: %s" % (config["arc_label_en"], chapter_id, chapter_name),
            "story_chapter_tr": "%s %02d: %s" % (config["arc_label_tr"], chapter_id, chapter_name),
            "story_rival_en": rival_en,
            "story_rival_tr": rival_tr,
            "story_mood_en": mood_en,
            "story_mood_tr": mood_tr,
            "story_stakes_en": config["stakes_en"].format(setpiece=setpiece, focus=focus),
            "story_stakes_tr": config["stakes_tr"].format(setpiece=setpiece, focus=focus),
            "story_card_title_en": "Arc %02d / %s" % (chapter_id, stage.get("display_name", stage_id)),
            "story_card_title_tr": "Ark %02d / %s" % (chapter_id, stage.get("display_name", stage_id)),
            "story_card_icon_seed": story_seed(slug, stage_id, chapter_id),
        }
        for key, value in desired.items():
            if stage.get(key) != value:
                stage[key] = value
                changed += 1
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{slug}: enriched {changed} story fields")
    return changed


def main() -> int:
    total = 0
    for slug, config in GAMES.items():
        total += enrich_game(slug, config)
    print(f"total: {total}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
