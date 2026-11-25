#!/usr/bin/env python3
"""Add store-showcase metadata used by runtime and screenshot tooling."""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


GAMES = {
    "meme-dash-arena": {
        "path": ROOT / "games/meme-dash-arena/godot/data/stages.json",
        "slots": [
            ("Lane Read Sprint", "Serit Okuma Sprinti", "Dodge, jump, slide, and route tokens in one clean shot.", "Tek karede kac, zipla, kay ve token rotasini oku."),
            ("Mutator Mastery", "Mutator Ustaligi", "Rules bend the lane plan without copying any meme IP.", "Kurallar serit planini degistirir; telifli meme IP yok."),
            ("Finish Card Chase", "Finish Kart Takibi", "Clean runs become collectible finish-card moments.", "Temiz kosular koleksiyonluk finish kart anlarina donusur."),
            ("Coach Ribbon", "Coach Seridi", "Progress, next action, and mastery goals stay visible.", "Ilerleme, siradaki hamle ve ustalik hedefi gorunur kalir."),
            ("360 Stage Path", "360 Bolum Yolu", "A long offline runner campaign built from original data.", "Orijinal veriyle kurulu uzun offline runner kampanyasi."),
        ],
    },
    "merge-shitpost-market": {
        "path": ROOT / "games/merge-shitpost-market/godot/data/stages.json",
        "slots": [
            ("Receipt Combo Board", "Fis Kombo Tahtasi", "Merge pairs, stamp receipts, and chase mission goals.", "Ciftleri birlestir, fis bas, gorev hedefini kovala."),
            ("Shop Upgrade Shot", "Shop Gelistirme Karesi", "Cash upgrades turn short boards into stronger runs.", "Nakit gelistirmeler kisa boardlari guclu kosulara cevirir."),
            ("Album Shelf", "Album Rafi", "Tier, district, and combo pages become collection progress.", "Tier, district ve kombo sayfalari koleksiyon ilerlemesi olur."),
            ("Order Coach", "Order Coach", "The market shows the next useful move after every result.", "Market her sonuctan sonra siradaki faydali hamleyi gosterir."),
            ("360 Mission Market", "360 Gorev Marketi", "Compact merge missions support long-term progression.", "Kisa merge gorevleri uzun ilerlemeyi tasir."),
        ],
    },
    "parkur-fail-simulator": {
        "path": ROOT / "games/parkur-fail-simulator/godot/data/stages.json",
        "slots": [
            ("Medal Line", "Madalya Hatti", "Jump timing and clean landings drive every replay.", "Ziplama zamani ve temiz inis her tekrar kosusunu tasir."),
            ("Fail Clip Gallery", "Fail Klip Galerisi", "Falls become saved lessons, not dead ends.", "Dusmek cikmaz degil, kayitli ders olur."),
            ("Checkpoint Recovery", "Checkpoint Toparlanmasi", "Recover from bad timing and turn it into a medal route.", "Kotu zamanlamadan toparlan, madalya rotasina cevir."),
            ("Fake Finish Read", "Sahte Bitis Okumasi", "Comedy traps stay readable and store-safe.", "Komedi tuzaklari okunur ve store-safe kalir."),
            ("360 Stage Ladder", "360 Bolum Merdiveni", "A big offline parkour ladder with retry momentum.", "Tekrar temposu olan buyuk offline parkur merdiveni."),
        ],
    },
    "chaos-street-arena": {
        "path": ROOT / "games/chaos-street-arena/godot/data/stages.json",
        "slots": [
            ("Breakable Prop Scene", "Kirilan Esya Sahnesi", "Props, debris, impacts, and combos fill the arena.", "Esya, parca, darbe ve kombolar arenayi doldurur."),
            ("Freeplay Blueprint", "Freeplay Blueprint", "Sandbox presets create replayable street moments.", "Sandbox presetleri tekrar oynanabilir sokak anlari kurar."),
            ("Crowd Control", "Kalabalik Kontrolu", "NPC reactions and hazards shape each mission.", "NPC tepkileri ve tuzaklar her gorevi sekillendirir."),
            ("Director Slate", "Director Slate", "The game tracks scene mastery and next actions.", "Oyun sahne ustaligini ve siradaki hamleyi izler."),
            ("360 Arena Campaign", "360 Arena Kampanyasi", "A long offline brawler path with store-safe slapstick.", "Store-safe slapstick tasiyan uzun offline brawler yolu."),
        ],
    },
}

SHOWCASE_STAGE_IDS = [1, 72, 144, 252, 360]


def enrich_game(slug: str, config: dict) -> int:
    path: Path = config["path"]
    payload = json.loads(path.read_text(encoding="utf-8"))
    stages = payload.get("stages", [])
    changed = 0
    stage_to_slot = {stage_id: index + 1 for index, stage_id in enumerate(SHOWCASE_STAGE_IDS)}
    for stage in stages:
        stage_id = int(stage.get("stage_id", 1))
        slot = ((stage_id - 1) % len(config["slots"])) + 1
        title_en, title_tr, sub_en, sub_tr = config["slots"][slot - 1]
        priority = stage_to_slot.get(stage_id, 0)
        desired = {
            "store_showcase_slot": slot,
            "store_showcase_priority": priority,
            "store_showcase_title_en": title_en,
            "store_showcase_title_tr": title_tr,
            "store_showcase_subtitle_en": sub_en,
            "store_showcase_subtitle_tr": sub_tr,
            "store_showcase_stage_badge_en": "Stage %s" % stage.get("display_name", stage_id),
            "store_showcase_stage_badge_tr": "Bolum %s" % stage.get("display_name", stage_id),
        }
        for key, value in desired.items():
            if stage.get(key) != value:
                stage[key] = value
                changed += 1
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{slug}: enriched {changed} showcase fields")
    return changed


def main() -> int:
    total = 0
    for slug, config in GAMES.items():
        total += enrich_game(slug, config)
    print(f"total: {total}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
