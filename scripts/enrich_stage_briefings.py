#!/usr/bin/env python3
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


GAME_BRIEFS = {
    "meme-dash-arena": {
        "group_key": "world_id",
        "index_key": "stage_index",
        "group_name_key": "world_name",
        "en": [
            "The boardwalk signal is jammed with fake arrows; prove the route can still read clean at speed.",
            "A sticker storm rolls across the lanes and turns every coin line into a dare.",
            "Metro lights flicker in patterns; the run is about timing, not panic.",
            "Heat leak signs bend the horizon and make late jumps feel louder.",
            "Mono overdrive strips the scene down to pure rhythm and lane discipline.",
            "Royal circuit billboards turn the finish into a neon tunnel challenge.",
        ],
        "tr": [
            "Boardwalk sinyali sahte oklarla dolu; rota hizliyken de temiz okunabildigini kanitla.",
            "Sticker firtinasi seritlere yayiliyor ve her coin cizgisi cesaret testine donuyor.",
            "Metro isiklari desen desen yanip sonuyor; bu kosu panik degil zamanlama istiyor.",
            "Heat leak tabelalari ufku bukuyor ve gec ziplamalari daha sert hissettiriyor.",
            "Mono overdrive sahneyi saf ritme ve serit disiplinine indiriyor.",
            "Royal circuit panolari bitisi neon tunel meydan okumasina ceviriyor.",
        ],
        "setpieces": ["glitch billboard", "coin snake bridge", "neon toll gate", "sticker tunnel", "finish camera arch"],
        "visual_hooks": ["lane glow pulse", "horizon speed lines", "poster parallax", "road decal sweep", "coin sparkle trail"],
        "playtest": ["lane read", "jump timing", "slide timing", "mutator clarity", "reward readability"],
    },
    "merge-shitpost-market": {
        "group_key": "district_id",
        "index_key": "mission_index",
        "group_name_key": "district_name",
        "en": [
            "The first counter shift is all about making absurd items feel valuable before the queue gets loud.",
            "Reaction Row customers ask for faster chains and cleaner board planning.",
            "Chaos Corner adds pressure receipts; every merge should feel like a tiny checkout win.",
            "Loop Plaza turns repeats into strategy with combo receipts and better shelf reads.",
            "Lag Market hides value in awkward slots; unlocks and cash targets matter more here.",
            "Trend Alley wants flashy chains, but the best route is still readable and deliberate.",
        ],
        "tr": [
            "Ilk kasa vardiyasi, kuyruk gurultulenmeden once absurt esyalari degerli hissettirmekle ilgili.",
            "Reaksiyon Sirasi daha hizli zincir ve daha temiz board plani ister.",
            "Kaos Kosesi baskili fisler ekler; her merge kucuk bir kasa zaferi gibi hissettirmeli.",
            "Dongu Meydani tekrari stratejiye cevirir; fis kombolari ve raf okuma one cikar.",
            "Lag Pazari degeri tuhaf slotlara saklar; acilimlar ve nakit hedefleri burada daha onemlidir.",
            "Trend Sokagi parlak zincirler ister ama en iyi rota hala okunur ve kasitlidir.",
        ],
        "setpieces": ["receipt carousel", "shelf stamp wall", "coupon fan", "combo register", "locked crate stack"],
        "visual_hooks": ["sticker peel pop", "receipt bonus burst", "shelf glow", "counter sparkle", "tier badge pulse"],
        "playtest": ["merge cadence", "combo economy", "locked slot clarity", "order pressure", "cash sink pacing"],
    },
    "parkur-fail-simulator": {
        "group_key": "zone_id",
        "index_key": "stage_index",
        "group_name_key": "zone_name",
        "en": [
            "Warmup roofs teach clean movement before the city starts laughing at bad timing.",
            "Billboard blocks turn signs into stepping stones and mistakes into readable fail cards.",
            "Factory air asks for bounce confidence and fast recovery after ugly landings.",
            "Sketch towers hide thin platforms inside busy silhouettes; read shape before color.",
            "Neon shafts reward controlled speed and punish greedy late jumps.",
            "Metro frames make checkpoints feel like a promise, not a shortcut.",
        ],
        "tr": [
            "Warmup catilari, sehir kotu zamanlamaya gulmeden once temiz hareket ogretir.",
            "Billboard bloklari tabelalari basamak, hatalari okunur fail kartina cevirir.",
            "Factory air ziplamaya guven ve cirkin inisten sonra hizli toparlanma ister.",
            "Sketch kuleleri yogun siluet icine ince platform saklar; renkten once sekli oku.",
            "Neon saftlari kontrollu hizi odullendirir ve acgozlu gec ziplamayi cezalandirir.",
            "Metro frame'leri checkpoint'i kisayol degil soz gibi hissettirir.",
        ],
        "setpieces": ["water tank hop", "billboard bounce", "foam crane", "fake finish banner", "checkpoint flag"],
        "visual_hooks": ["danger stripe edge", "fail camera flash", "medal shimmer", "ghost trail marker", "bounce pad glow"],
        "playtest": ["jump arc", "landing read", "fake finish comedy", "checkpoint value", "medal timing"],
    },
    "chaos-street-arena": {
        "group_key": "map_id",
        "index_key": "mission_index",
        "group_name_key": "map_name",
        "en": [
            "Corner Market starts small: props should break clearly and NPCs should react before chaos piles up.",
            "Food Court turns clutter into combo routing and makes every thrown object matter.",
            "Apartment Lobby uses tight lanes so guard pressure and escape reads stay sharp.",
            "Rooftop Party makes crowd energy visible through hazards, reactions, and setpiece noise.",
            "Tiny Gym asks for heavier hits, cleaner boss reads, and readable debris.",
            "Parking Lot opens space for throws, chase lines, and sandbox-style mission improvisation.",
        ],
        "tr": [
            "Corner Market kucuk baslar: esyalar net kirilmali, NPC'ler kaos yigilmadan tepki vermeli.",
            "Food Court kalabaligi kombo rotasina cevirir ve firlatilan her esyayi onemli yapar.",
            "Apartman lobisi dar hatlar kullanir; guard baskisi ve kacis okuma keskin kalir.",
            "Rooftop Party kalabalik enerjisini hazard, tepki ve setpiece gurultusuyle gorunur yapar.",
            "Tiny Gym daha agir vurus, temiz boss okuma ve okunur parca dagilimi ister.",
            "Parking Lot firlatma, takip cizgisi ve sandbox gorev dogaclamasi icin alan acar.",
        ],
        "setpieces": ["fruit sign crash", "tray avalanche", "lobby rope line", "speaker stack", "boss mat circle"],
        "visual_hooks": ["impact ring", "debris fountain", "crowd pulse", "hazard warning beam", "combo rank flash"],
        "playtest": ["prop readability", "npc reaction", "combo clarity", "hazard fairness", "sandbox density"],
    },
}


def enrich_game(slug: str, spec: dict) -> int:
    path = ROOT / "games" / slug / "godot" / "data" / "stages.json"
    payload = json.loads(path.read_text(encoding="utf-8"))
    stages = payload["stages"]
    changed = 0
    for stage in stages:
        group_id = int(stage.get(spec["group_key"], 1))
        index = int(stage.get(spec["index_key"], 1))
        group_name = str(stage.get(spec["group_name_key"], "Stage Group"))
        beat_index = (group_id - 1) % len(spec["en"])
        setpiece = spec["setpieces"][(index + group_id) % len(spec["setpieces"])]
        visual_hook = spec["visual_hooks"][(index * 2 + group_id) % len(spec["visual_hooks"])]
        playtest_focus = spec["playtest"][(index + group_id * 2) % len(spec["playtest"])]
        production_slice = "vertical_anchor" if bool(stage.get("vertical_slice", False)) else ("campaign_escalation" if index % 5 == 0 else "campaign_core")
        new_fields = {
            "story_beat_en": f"{group_name}: {spec['en'][beat_index]}",
            "story_beat_tr": f"{group_name}: {spec['tr'][beat_index]}",
            "setpiece_hook": setpiece,
            "visual_hook": visual_hook,
            "playtest_focus": playtest_focus,
            "production_slice": production_slice,
            "brief_audio_stinger": str(stage.get("music_cue", "loop")).replace("_loop", "_brief"),
        }
        for key, value in new_fields.items():
            if stage.get(key) != value:
                stage[key] = value
                changed += 1
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return changed


def main() -> None:
    total = 0
    for slug, spec in GAME_BRIEFS.items():
        changed = enrich_game(slug, spec)
        total += changed
        print(f"{slug}: enriched {changed} stage fields")
    print(f"total enriched fields: {total}")


if __name__ == "__main__":
    main()
