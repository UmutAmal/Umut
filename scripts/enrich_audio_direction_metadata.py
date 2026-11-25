#!/usr/bin/env python3
"""Add bilingual audio direction metadata to every Godot stage/mission."""

from __future__ import annotations

import json
from hashlib import sha1
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


GAMES = {
    "meme-dash-arena": {
        "path": ROOT / "games/meme-dash-arena/godot/data/stages.json",
        "chapter_key": "world_id",
        "base_volume": -14.0,
        "stingers": ["dash_jump", "dash_coin", "dash_world_event", "ui_confirm"],
        "moods": [
            ("Neon sprint pulse", "Neon sprint nabzi"),
            ("Coin-line sparkle", "Coin hatti pariltisi"),
            ("World-event skyline swell", "Dunya etkinligi skyline yukselisi"),
            ("Lane-read tension", "Serit okuma gerilimi"),
        ],
        "layers": [
            ("soft riser under route signs", "rota isaretleri altinda yumusak yukselis"),
            ("short coin tick before the first gap", "ilk bosluktan once kisa coin tiki"),
            ("skyline riser when event props take over the route", "etkinlik dekorlari rotayi devralirken skyline yukselisi"),
            ("bright confirm accent on clean starts", "temiz baslangicta parlak confirm vurgusu"),
        ],
        "events": [
            ("jump stinger cues the first safe read", "ziplama stinger ilk guvenli okumayi isaretler"),
            ("coin stinger pushes token greed without hiding hazards", "coin stinger tehlikeyi gizlemeden token hirsini iter"),
            ("world-event stinger sells drones, billboards, and finish fireworks", "dunya etkinligi stinger drone, billboard ve finish havai fiseklerini satar"),
            ("confirm stinger frames the route like a finish-card setup", "confirm stinger rotayi finish kart kurulumu gibi cerceveler"),
        ],
        "patterns": ["pulse_ticks", "coin_chime", "event_skyline_riser", "route_riser"],
    },
    "merge-shitpost-market": {
        "path": ROOT / "games/merge-shitpost-market/godot/data/stages.json",
        "chapter_key": "district_id",
        "base_volume": -16.0,
        "stingers": ["merge_pop", "merge_event_booth", "ui_confirm", "ui_select"],
        "moods": [
            ("Receipt groove", "Fis groove"),
            ("Shelf-combo bounce", "Raf kombo sekmesi"),
            ("District megabooth shimmer", "Bolge megabooth piriltisi"),
            ("Queue pressure snap", "Kuyruk baski vurgusu"),
        ],
        "layers": [
            ("small register tick under the first merge", "ilk merge altinda kucuk kasa tiki"),
            ("coupon shimmer behind spare moves", "yedek hamlelerin arkasinda kupon piriltisi"),
            ("event booth chime when premium queues open", "premium kuyruklari acilirken event booth chime"),
            ("soft select tick before the rush order", "hizli siparisten once yumusak select tiki"),
        ],
        "events": [
            ("merge pop marks the next profitable pair", "merge pop sonraki karli cifti isaretler"),
            ("megabooth stinger sells rush shoppers, coupon lights, and premium cases", "megabooth stinger rush musterileri, kupon isiklarini ve premium vitrinleri satar"),
            ("confirm stinger keeps shop choices readable", "confirm stinger shop secimini okunur tutar"),
            ("select stinger previews the premium receipt beat", "select stinger premium fis beatini onceden hissettirir"),
        ],
        "patterns": ["receipt_ticks", "megabooth_chime", "coupon_shimmer", "cash_riser"],
    },
    "parkur-fail-simulator": {
        "path": ROOT / "games/parkur-fail-simulator/godot/data/stages.json",
        "chapter_key": "zone_id",
        "base_volume": -15.0,
        "stingers": ["parkour_jump", "parkour_venue", "ui_confirm", "ui_select"],
        "moods": [
            ("Medal pace click", "Madalya tempo tiki"),
            ("Landing breath", "Inis nefesi"),
            ("Venue crowd riser", "Venue kalabalik yukselisi"),
            ("Fail-comedy snap", "Fail komedi vurgusu"),
        ],
        "layers": [
            ("jump tick before the first roof gap", "ilk cati boslugundan once ziplama tiki"),
            ("confirm shimmer behind clean landings", "temiz inislerin arkasinda confirm piriltisi"),
            ("venue camera tick as checkpoints and fakeouts enter frame", "checkpoint ve fakeout kadraja girerken venue kamera tiki"),
            ("short select accent near risky fake finishes", "riskli sahte bitis yakininda kisa select vurgusu"),
        ],
        "events": [
            ("jump stinger teaches the opening rhythm", "jump stinger acilis ritmini ogretir"),
            ("venue stinger makes crowd decks, trusses, and fake finishes feel staged", "venue stinger kalabalik decklerini, trusslari ve sahte bitisleri sahnelenmis hissettirir"),
            ("confirm stinger rewards the clean line without implying a clear", "confirm stinger clear ima etmeden temiz hatti odullendirir"),
            ("select stinger keeps comedy readable instead of harsh", "select stinger komediyi sert degil okunur tutar"),
        ],
        "patterns": ["jump_tick", "venue_camera_tick", "goal_shimmer", "fail_snap"],
    },
    "chaos-street-arena": {
        "path": ROOT / "games/chaos-street-arena/godot/data/stages.json",
        "chapter_key": "map_id",
        "base_volume": -15.0,
        "stingers": ["chaos_hit", "chaos_throw", "chaos_traversal", "chaos_alarm", "ui_confirm"],
        "moods": [
            ("Impact groove", "Darbe groove"),
            ("Prop-chain thump", "Esya zinciri vurgusu"),
            ("Traversal route swoosh", "Traversal rota swish"),
            ("Hazard warning pulse", "Tuzak uyari nabzi"),
            ("Director confirm accent", "Director confirm vurgusu"),
        ],
        "layers": [
            ("hit tick under the first safe impact", "ilk guvenli darbe altinda hit tiki"),
            ("throw accent before prop routes compress", "esya rotalari daralmadan once throw vurgusu"),
            ("zipline swoosh around ramps, rails, and balcony routes", "rampa, ray ve balkon rotalarinda zipline swish"),
            ("alarm pulse while hazards remain fair", "tuzaklar adil kalirken alarm nabzi"),
            ("confirm accent for replayable scene payoff", "tekrar oynanir sahne odulu icin confirm vurgusu"),
        ],
        "events": [
            ("hit stinger marks readable contact", "hit stinger okunur temasi isaretler"),
            ("throw stinger sells sandbox prop routes", "throw stinger sandbox esya rotalarini satar"),
            ("traversal stinger sells rooftops, wallruns, ziplines, and sandbox verticality", "traversal stinger cati, wallrun, zipline ve sandbox dikeyligini satar"),
            ("alarm stinger warns without drowning combat", "alarm stinger dovusu bogmadan uyarir"),
            ("confirm stinger frames the director payoff", "confirm stinger director odulunu cerceveler"),
        ],
        "patterns": ["impact_ticks", "prop_thump", "traversal_swoosh", "hazard_pulse", "director_riser"],
    },
}


def audio_seed(slug: str, stage_id: int, chapter_id: int) -> int:
    digest = sha1(f"audio:{slug}:{chapter_id}:{stage_id}".encode("utf-8")).hexdigest()
    return int(digest[:8], 16)


def enrich_game(slug: str, config: dict) -> int:
    path: Path = config["path"]
    payload = json.loads(path.read_text(encoding="utf-8"))
    stages = payload.get("stages", [])
    changed = 0
    for stage in stages:
        stage_id = int(stage.get("stage_id", 1))
        chapter_id = int(stage.get(config["chapter_key"], 1))
        seed = audio_seed(slug, stage_id, chapter_id)
        cue_index = seed % len(config["stingers"])
        intensity = 1 + seed % 5
        pitch = round(0.96 + (seed % 9) * 0.01, 2)
        volume = round(float(config["base_volume"]) + (intensity - 3) * 0.45, 2)
        mood_en, mood_tr = config["moods"][cue_index % len(config["moods"])]
        layer_en, layer_tr = config["layers"][cue_index % len(config["layers"])]
        event_en, event_tr = config["events"][cue_index % len(config["events"])]
        desired = {
            "audio_card_title_en": "Audio Direction / %s" % stage.get("display_name", stage_id),
            "audio_card_title_tr": "Ses Yonlendirmesi / %s" % stage.get("display_name", stage_id),
            "audio_mood_en": mood_en,
            "audio_mood_tr": mood_tr,
            "audio_layer_en": layer_en,
            "audio_layer_tr": layer_tr,
            "audio_event_cue_en": event_en,
            "audio_event_cue_tr": event_tr,
            "music_intensity": intensity,
            "music_pitch_scale": pitch,
            "music_volume_db": volume,
            "stage_start_stinger": config["stingers"][cue_index],
            "audio_icon_seed": seed % 10_000,
            "audio_pattern_id": config["patterns"][cue_index % len(config["patterns"])],
        }
        for key, value in desired.items():
            if stage.get(key) != value:
                stage[key] = value
                changed += 1
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{slug}: enriched {changed} audio direction fields")
    return changed


def main() -> int:
    total = 0
    for slug, config in GAMES.items():
        total += enrich_game(slug, config)
    print(f"total: {total}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
