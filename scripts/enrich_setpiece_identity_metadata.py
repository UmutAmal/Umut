#!/usr/bin/env python3
"""Add bilingual setpiece identity metadata to every Godot stage/mission."""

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
        "actors": [
            ("Signal Clerk", "Sinyal Katibi"),
            ("Lane Painter", "Serit Boyacisi"),
            ("Token Scout", "Token Gozcusu"),
            ("Finish Herald", "Finish Habercisi"),
        ],
        "actions": [
            ("spins safe-lane arrows before the pack tightens", "paket daralmadan once guvenli serit oklarini dondurur"),
            ("drops decal sparks across the coin route", "coin rotasina decal kivilcimlari serper"),
            ("flashes a jump-read beacon over the crowd noise", "kalabalik gurultusu ustune ziplama okuma isigi yakar"),
            ("marks the slide lane with gloss tape", "kayma seridini parlak bantla isaretler"),
        ],
        "ambient": [
            ("layered poster rails and replay tape", "katmanli poster raylari ve tekrar bandi"),
            ("soft neon guard lines under the route", "rotanin altinda yumusak neon guvenlik cizgileri"),
            ("moving booth lights behind the runner", "runner arkasinda hareketli gise isiklari"),
            ("finish-card confetti caught in the wind", "ruzgarda kalan finish kart konfeti izleri"),
        ],
        "challenge_en": "Read {focus} through {visual} without losing the token line.",
        "challenge_tr": "{visual} icinden {focus} oku ve token hattini kaybetme.",
        "reward_en": "Clean routes turn {setpiece} into a finish-card moment.",
        "reward_tr": "Temiz rotalar {setpiece} beatini finish kart anina cevirir.",
        "patterns": ["arrow_stack", "coin_lane", "jump_beacon", "slide_tape"],
    },
    "merge-shitpost-market": {
        "path": ROOT / "games/merge-shitpost-market/godot/data/stages.json",
        "chapter_key": "district_id",
        "name_key": "district_name",
        "actors": [
            ("Receipt Runner", "Fis Kosucusu"),
            ("Shelf Caller", "Raf Cagirani"),
            ("Queue Stylist", "Kuyruk Stilcisi"),
            ("Combo Cashier", "Kombo Kasiyeri"),
        ],
        "actions": [
            ("tags the next profitable pair before the aisle crowds up", "koridor dolmadan once karli sonraki cifti etiketler"),
            ("lights the shelf row that wants a merge chain", "merge zinciri isteyen raf sirasini aydinlatir"),
            ("stamps rush orders with a readable rhythm", "hizli siparisleri okunur bir ritimle damgalar"),
            ("turns spare moves into a coupon glow", "yedek hamleleri kupon pariltisina cevirir"),
        ],
        "ambient": [
            ("tilted price cards and soft counter shine", "egik fiyat kartlari ve yumusak kasa parlamasi"),
            ("pegboard shadows with tiny album stamps", "kucuk album damgali pegboard golgeleri"),
            ("receipt ribbons sliding behind the board", "board arkasindan kayan fis kurdeleleri"),
            ("shelf-edge lights tuned to combo timing", "kombo zamanlamasina ayarli raf kenari isiklari"),
        ],
        "challenge_en": "Keep {focus} readable while {visual} pushes the counter rhythm.",
        "challenge_tr": "{visual} kasa ritmini iterken {focus} okunur kalsin.",
        "reward_en": "Strong chains make {setpiece} feel like a premium order.",
        "reward_tr": "Guclu zincirler {setpiece} beatini premium siparis gibi hissettirir.",
        "patterns": ["receipt_ribbon", "shelf_beacon", "queue_stamp", "coupon_glow"],
    },
    "parkur-fail-simulator": {
        "path": ROOT / "games/parkur-fail-simulator/godot/data/stages.json",
        "chapter_key": "zone_id",
        "name_key": "zone_name",
        "actors": [
            ("Roof Marshal", "Cati Sefi"),
            ("Medal Spotter", "Madalya Gozcusu"),
            ("Fail Editor", "Fail Editoru"),
            ("Checkpoint Bell", "Checkpoint Zili"),
        ],
        "actions": [
            ("hangs a rhythm flag before the risky gap", "riskli bosluktan once ritim bayragi asar"),
            ("paints a recovery arrow after the landing", "inisten sonra toparlanma oku boyar"),
            ("pulses the medal clock over the stunt line", "stunt hattinin ustunde madalya saatini titreterek yakar"),
            ("marks the fake finish with comedy tape", "sahte bitisi komedi bandiyla isaretler"),
        ],
        "ambient": [
            ("roof vents, foam pads, and small warning lights", "cati havalandirmalari, kopuk pedler ve kucuk uyari isiklari"),
            ("vinyl strips drifting across the skyline", "skyline boyunca kayan vinil seritler"),
            ("ghost trail decals showing the safer arc", "daha guvenli yayi gosteren hayalet rota decallari"),
            ("soft horizon glow behind the landing zone", "inis bolgesi arkasinda yumusak ufuk parlamasi"),
        ],
        "challenge_en": "Land {focus} cleanly while {visual} keeps the fail readable.",
        "challenge_tr": "{visual} faili okunur tutarken {focus} temiz inisle tamamla.",
        "reward_en": "A clean stunt turns {setpiece} into a medal-postcard beat.",
        "reward_tr": "Temiz stunt {setpiece} beatini madalya kartpostali anina cevirir.",
        "patterns": ["rhythm_flag", "recovery_arrow", "medal_clock", "fake_finish_tape"],
    },
    "chaos-street-arena": {
        "path": ROOT / "games/chaos-street-arena/godot/data/stages.json",
        "chapter_key": "map_id",
        "name_key": "map_name",
        "actors": [
            ("Scene Caller", "Sahne Cagirani"),
            ("Prop Captain", "Esya Kaptani"),
            ("Crowd Marker", "Kalabalik Isaretcisi"),
            ("Hazard Runner", "Tuzak Kosucusu"),
        ],
        "actions": [
            ("places breakable props where the combo can breathe", "kirilabilir esyalari kombonun nefes alacagi yere koyar"),
            ("draws crowd lanes around the safest impact path", "en guvenli darbe yolu etrafina kalabalik seritleri cizer"),
            ("flashes hazard timing before the arena compresses", "arena daralmadan once tuzak zamanlamasini yakar"),
            ("frames the boss beat with a readable ring", "boss beatini okunur bir halka ile cerceveler"),
        ],
        "ambient": [
            ("floor stickers, crowd rails, and prop shadows", "zemin stickerlari, kalabalik raylari ve esya golgeleri"),
            ("marquee chips that pulse with impact timing", "darbe zamanlamasiyla atan marquee parcalari"),
            ("soft hazard beams under the arena signs", "arena tabelalari altinda yumusak tuzak huzmeleri"),
            ("sandbox blueprint marks around heavy props", "agir esyalarin etrafinda sandbox plan izleri"),
        ],
        "challenge_en": "Keep {focus} fair while {visual} sells the arena mess.",
        "challenge_tr": "{visual} arena karmasasini satarken {focus} adil kalsin.",
        "reward_en": "Stylish control turns {setpiece} into a replayable scene.",
        "reward_tr": "Stilli kontrol {setpiece} beatini tekrar oynanir sahneye cevirir.",
        "patterns": ["prop_lane", "crowd_ring", "hazard_flash", "boss_frame"],
    },
}


def identity_seed(slug: str, stage_id: int, chapter_id: int) -> int:
    digest = sha1(f"setpiece:{slug}:{chapter_id}:{stage_id}".encode("utf-8")).hexdigest()
    return int(digest[:8], 16)


def pick(values: list[tuple[str, str]], seed: int, offset: int) -> tuple[str, str]:
    return values[(seed + offset) % len(values)]


def enrich_game(slug: str, config: dict) -> int:
    path: Path = config["path"]
    payload = json.loads(path.read_text(encoding="utf-8"))
    stages = payload.get("stages", [])
    changed = 0
    for stage in stages:
        stage_id = int(stage.get("stage_id", 1))
        chapter_id = int(stage.get(config["chapter_key"], 1))
        chapter_name = str(stage.get(config["name_key"], "Setpiece %02d" % chapter_id))
        seed = identity_seed(slug, stage_id, chapter_id)
        actor_en, actor_tr = pick(config["actors"], seed, chapter_id)
        action_en, action_tr = pick(config["actions"], seed, stage_id)
        ambient_en, ambient_tr = pick(config["ambient"], seed, stage_id + chapter_id)
        setpiece = str(stage.get("setpiece_hook", "setpiece beat"))
        visual = str(stage.get("visual_hook", "visual cue"))
        focus = str(stage.get("playtest_focus", "clarity"))
        pattern_id = config["patterns"][seed % len(config["patterns"])]
        intensity = 2 + seed % 5
        desired = {
            "setpiece_identity_en": "%s / %s" % (chapter_name, setpiece),
            "setpiece_identity_tr": "%s / %s" % (chapter_name, setpiece),
            "setpiece_actor_en": actor_en,
            "setpiece_actor_tr": actor_tr,
            "setpiece_action_en": action_en,
            "setpiece_action_tr": action_tr,
            "ambient_detail_en": ambient_en,
            "ambient_detail_tr": ambient_tr,
            "challenge_callout_en": config["challenge_en"].format(focus=focus, visual=visual),
            "challenge_callout_tr": config["challenge_tr"].format(focus=focus, visual=visual),
            "reward_flavor_en": config["reward_en"].format(setpiece=setpiece),
            "reward_flavor_tr": config["reward_tr"].format(setpiece=setpiece),
            "setpiece_intensity": intensity,
            "setpiece_icon_seed": seed % 10_000,
            "setpiece_palette_slot": 1 + (seed % 6),
            "setpiece_pattern_id": pattern_id,
        }
        for key, value in desired.items():
            if stage.get(key) != value:
                stage[key] = value
                changed += 1
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{slug}: enriched {changed} setpiece identity fields")
    return changed


def main() -> int:
    total = 0
    for slug, config in GAMES.items():
        total += enrich_game(slug, config)
    print(f"total: {total}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
