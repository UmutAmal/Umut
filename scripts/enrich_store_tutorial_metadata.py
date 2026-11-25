#!/usr/bin/env python3
"""Add store screenshot and tutorial-tip metadata to all Godot stages."""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


GAMES = {
    "meme-dash-arena": {
        "path": ROOT / "games/meme-dash-arena/godot/data/stages.json",
        "roles": [
            ("Lane Read Hero", "Serit Okuma Kahramani"),
            ("Token Route Chase", "Token Rotasi Kovalamasi"),
            ("Mutator Timing", "Degistirici Zamanlamasi"),
            ("Finish Card Push", "Finish Karti Hamlesi"),
        ],
        "tips": [
            ("Read the safe lane before chasing the token line.", "Token cizgisine kosmadan once guvenli seridi oku."),
            ("Slide gates reward early commitment, not last-frame panic.", "Slide gecitleri son an panigi degil erken karari odullendirir."),
            ("Route tokens can be worth more than raw speed.", "Rota tokenlari ham hizdan daha degerli olabilir."),
            ("A clean jump line builds the best finish-card pace.", "Temiz ziplama cizgisi en iyi finish-card temposunu kurar."),
        ],
    },
    "merge-shitpost-market": {
        "path": ROOT / "games/merge-shitpost-market/godot/data/stages.json",
        "roles": [
            ("Receipt Combo Shelf", "Fis Kombo Rafi"),
            ("Album Page Unlock", "Album Sayfasi Acilisi"),
            ("Shop Upgrade Moment", "Shop Gelistirme Ani"),
            ("Rush Order Board", "Hizli Siparis Tahtasi"),
        ],
        "tips": [
            ("Plan one merge pair ahead before spending the last moves.", "Son hamleleri harcamadan once bir merge cifti ilerisini planla."),
            ("Every third merge can turn a weak run into a cash run.", "Her ucuncu merge zayif kosuyu nakit kosusuna cevirebilir."),
            ("Shop upgrades make later album pages easier to stamp.", "Shop gelistirmeleri sonraki album sayfalarini basmayi kolaylastirir."),
            ("Locked cells are tempo puzzles, not dead slots.", "Kilitli hucreler olu alan degil tempo bulmacasidir."),
        ],
    },
    "parkur-fail-simulator": {
        "path": ROOT / "games/parkur-fail-simulator/godot/data/stages.json",
        "roles": [
            ("Clean Medal Line", "Temiz Madalya Hatti"),
            ("Fail Gallery Clip", "Fail Galeri Klibi"),
            ("Checkpoint Recovery", "Checkpoint Toparlanmasi"),
            ("Fake Finish Read", "Sahte Bitis Okumasi"),
        ],
        "tips": [
            ("Use the first platform to learn the rhythm before sprinting.", "Sprint atmadan once ilk platformla ritmi oku."),
            ("A saved fail clip should teach the next jump timing.", "Kayitli fail klibi sonraki ziplama zamanini ogretmeli."),
            ("Checkpoint routes reward calm recovery after a miss.", "Checkpoint rotalari hatadan sonra sakin toparlanmayi odullendirir."),
            ("Fake finishes punish autopilot; read the final marker.", "Sahte bitisler otomatik pilota ceza verir; son isareti oku."),
        ],
    },
    "chaos-street-arena": {
        "path": ROOT / "games/chaos-street-arena/godot/data/stages.json",
        "roles": [
            ("Prop Break Showcase", "Esya Kirma Vitrini"),
            ("Freeplay Blueprint", "Freeplay Blueprint"),
            ("NPC Crowd Panic", "NPC Kalabalik Panigi"),
            ("Hazard Combo Shot", "Tuzak Kombo Karesi"),
        ],
        "tips": [
            ("Carry a prop before the crowd compresses the arena.", "Kalabalik arenayi daraltmadan once bir esya tasimaya al."),
            ("Freeplay presets are safe sandbox toys, not mission blockers.", "Freeplay presetleri gorev engeli degil guvenli sandbox oyuncaklaridir."),
            ("Kick space open before chasing a high combo.", "Yuksek komboya kosmadan once tekmeyle alan ac."),
            ("Hazards become score tools when timed into prop breaks.", "Tuzaklar esya kirmaya zamanlaninca skor aracina donusur."),
        ],
    },
}


def enrich_game(slug: str, config: dict) -> int:
    path: Path = config["path"]
    payload = json.loads(path.read_text(encoding="utf-8"))
    stages = payload.get("stages", [])
    changed = 0
    for stage in stages:
        stage_id = int(stage.get("stage_id", 1))
        role_en, role_tr = config["roles"][(stage_id - 1) % len(config["roles"])]
        tip_en, tip_tr = config["tips"][(stage_id - 1) % len(config["tips"])]
        desired = {
            "store_screenshot_role_en": role_en,
            "store_screenshot_role_tr": role_tr,
            "tutorial_tip_en": tip_en,
            "tutorial_tip_tr": tip_tr,
        }
        for key, value in desired.items():
            if stage.get(key) != value:
                stage[key] = value
                changed += 1
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{slug}: enriched {changed} store/tutorial fields")
    return changed


def main() -> int:
    total = 0
    for slug, config in GAMES.items():
        total += enrich_game(slug, config)
    print(f"total: {total}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
