#!/usr/bin/env python3
from __future__ import annotations

import json
import math
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SAMPLE_RATE = 24000

GAMES = {
    "meme-dash-arena": {
        "game_id": "meme_dash_arena",
        "cues": {
            "dash_jump": (520.0, 0.16, 150.0),
            "dash_coin": (960.0, 0.10, 220.0),
            "dash_near_miss": (1320.0, 0.18, -260.0),
            "dash_world_event": (740.0, 0.34, 320.0, "event"),
            "dash_surface_splash": (280.0, 0.18, -90.0, "rubber"),
            "dash_weather_whoosh": (520.0, 0.38, 260.0, "traversal"),
            "dash_contact_deform": (210.0, 0.16, -80.0, "wood"),
            "dash_clear": (1040.0, 0.30, 260.0),
            "dash_fail": (210.0, 0.22, -120.0),
        },
    },
    "merge-shitpost-market": {
        "game_id": "merge_meme_market",
        "cues": {
            "merge_pop": (720.0, 0.15, 130.0),
            "merge_combo": (1180.0, 0.22, 260.0),
            "merge_event_booth": (640.0, 0.30, 210.0, "booth"),
            "merge_conveyor_tick": (360.0, 0.11, 40.0, "metal"),
            "merge_package_unwrap": (430.0, 0.20, -70.0, "rubber"),
            "merge_receipt_print": (880.0, 0.18, 120.0, "booth"),
            "merge_win": (900.0, 0.28, 210.0),
            "ui_confirm": (820.0, 0.12, 90.0),
        },
    },
    "parkur-fail-simulator": {
        "game_id": "parkour_fail_simulator",
        "cues": {
            "parkour_jump": (460.0, 0.15, 120.0),
            "parkour_fail": (190.0, 0.25, -130.0),
            "parkour_clean_land": (760.0, 0.18, 180.0),
            "parkour_venue": (540.0, 0.32, 240.0, "venue"),
            "parkour_wall_scrape": (330.0, 0.24, -40.0, "metal"),
            "parkour_foot_plant": (240.0, 0.13, -60.0, "rubber"),
            "parkour_cable_tension": (690.0, 0.28, 170.0, "traversal"),
            "parkour_goal": (980.0, 0.28, 180.0),
        },
    },
    "chaos-street-arena": {
        "game_id": "chaos_street_arena",
        "cues": {
            "chaos_hit": (420.0, 0.11, 190.0),
            "chaos_throw": (260.0, 0.18, 210.0),
            "chaos_break": (150.0, 0.26, -80.0),
            "chaos_alarm": (720.0, 0.18, -180.0),
            "chaos_style_rank": (860.0, 0.24, 320.0),
            "chaos_traversal": (360.0, 0.34, 300.0, "traversal"),
            "chaos_clear": (980.0, 0.32, 230.0),
            "chaos_fail": (170.0, 0.28, -140.0),
            "chaos_wood_break": (190.0, 0.20, -110.0, "wood"),
            "chaos_metal_break": (260.0, 0.34, -40.0, "metal"),
            "chaos_glass_break": (1420.0, 0.18, 260.0, "glass"),
            "chaos_rubber_break": (130.0, 0.22, -70.0, "rubber"),
            "chaos_shell_split": (310.0, 0.26, -70.0, "metal"),
            "chaos_armor_rattle": (520.0, 0.20, 30.0, "metal"),
            "chaos_brace_lock": (460.0, 0.15, 90.0, "metal"),
        },
    },
}


def write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


def pseudo_noise(index: int, variant: int) -> float:
    value = math.sin((index + variant * 101) * 12.9898) * 43758.5453
    return (value - math.floor(value)) * 2.0 - 1.0


def synth_variant(freq: float, duration: float, bend: float, variant: int, profile: str = "tone") -> list[int]:
    frames = int(SAMPLE_RATE * duration)
    samples: list[int] = []
    variant_shift = 1.0 + (variant - 2) * 0.045
    noise_period = 9 + variant * 2
    for index in range(frames):
        t = index / SAMPLE_RATE
        phase = index / max(1, frames - 1)
        current_freq = freq * variant_shift + bend * phase
        attack = min(phase / 0.08, 1.0)
        decay = max(0.0, 1.0 - phase) ** (1.45 + variant * 0.18)
        envelope = attack * decay
        body = math.sin(math.tau * current_freq * t)
        overtone = math.sin(math.tau * current_freq * (1.5 + variant * 0.12) * t) * 0.34
        grit = (1.0 if (index // noise_period) % 2 == 0 else -1.0) * 0.055
        if profile == "wood":
            knock = math.sin(math.tau * (freq * 0.58) * t) * (1.0 - phase) ** 3.2
            crackle = pseudo_noise(index, variant) * (1.0 - phase) ** 2.1
            sample = (knock * 0.9 + body * 0.28 + crackle * 0.42) * envelope * 0.52
        elif profile == "metal":
            ring = math.sin(math.tau * (freq * 3.1 + variant * 19.0) * t) * (1.0 - phase) ** 1.1
            scrape = pseudo_noise(index // 2, variant) * (1.0 - phase) ** 1.7
            sample = (body * 0.45 + ring * 0.55 + scrape * 0.22) * envelope * 0.46
        elif profile == "glass":
            sparkle = math.sin(math.tau * (freq * 2.6 + bend * phase) * t) * (1.0 - phase) ** 0.8
            splinter = pseudo_noise(index * 3, variant) * (1.0 - phase) ** 2.4
            sample = (sparkle * 0.7 + overtone * 0.4 + splinter * 0.30) * envelope * 0.38
        elif profile == "rubber":
            wobble = math.sin(math.tau * (freq * (1.0 - phase * 0.28)) * t + math.sin(phase * math.tau * 5.0) * 0.55)
            thud = math.sin(math.tau * (freq * 0.42) * t) * (1.0 - phase) ** 3.0
            sample = (wobble * 0.58 + thud * 0.36 + grit * 0.20) * envelope * 0.42
        elif profile == "event":
            riser = math.sin(math.tau * (current_freq * (1.0 + phase * 0.7)) * t)
            crowd = pseudo_noise(index // 3, variant) * math.sin(phase * math.pi) ** 2.0
            sparkle = math.sin(math.tau * (freq * 2.8 + bend * 0.5) * t) * (1.0 - phase) ** 0.7
            sample = (riser * 0.62 + sparkle * 0.30 + crowd * 0.18 + grit * 0.08) * envelope * 0.36
        elif profile == "booth":
            register = 1.0 if int(phase * 18 + variant) % 4 == 0 else -0.45
            chime = math.sin(math.tau * (current_freq * 2.0) * t) * (1.0 - phase) ** 1.25
            chatter = pseudo_noise(index // 4, variant) * math.sin(phase * math.pi) ** 1.6
            sample = (body * 0.35 + chime * 0.42 + register * 0.16 + chatter * 0.14) * envelope * 0.34
        elif profile == "venue":
            air = math.sin(math.tau * (current_freq * 0.72) * t + math.sin(phase * math.tau * 2.0) * 0.35)
            camera_tick = 1.0 if int(phase * 22 + variant) % 7 == 0 else 0.0
            crowd = pseudo_noise(index // 5, variant) * math.sin(phase * math.pi) ** 1.8
            sample = (air * 0.55 + overtone * 0.24 + camera_tick * 0.18 + crowd * 0.14) * envelope * 0.38
        elif profile == "traversal":
            swoosh = math.sin(math.tau * (current_freq + bend * phase * 1.4) * t) * math.sin(phase * math.pi)
            zipline = math.sin(math.tau * (freq * 3.4 - bend * phase) * t) * (1.0 - phase) ** 0.85
            footstep = (1.0 if int(phase * 16 + variant) % 5 == 0 else -0.35) * (1.0 - phase) ** 1.7
            sample = (swoosh * 0.50 + zipline * 0.32 + footstep * 0.12 + grit * 0.10) * envelope * 0.37
        else:
            sample = (body + overtone + grit) * envelope * (0.34 + variant * 0.025)
        samples.append(int(max(-1.0, min(1.0, sample)) * 32767))
    return samples


def write_wav(path: Path, samples: list[int]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(SAMPLE_RATE)
        wav_file.writeframes(b"".join(sample.to_bytes(2, "little", signed=True) for sample in samples))


def upsert_manifest(slug: str, entries: list[dict]) -> None:
    manifest_path = ROOT / "games" / slug / "godot" / "data" / "asset_manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    existing = [
        entry
        for entry in manifest.get("audio", [])
        if not str(entry.get("asset_id", "")).startswith(f"{manifest.get('game_id')}_audio_variant_")
    ]
    manifest["audio"] = existing + entries
    write_json(manifest_path, manifest)


def main() -> None:
    for slug, config in GAMES.items():
        variant_entries: list[dict] = []
        game_root = ROOT / "games" / slug / "godot"
        for cue_name, cue_config in config["cues"].items():
            if len(cue_config) == 3:
                freq, duration, bend = cue_config
                profile = "tone"
            else:
                freq, duration, bend, profile = cue_config
            source_path = game_root / "data" / "audio_sources" / f"{cue_name}_variants.json"
            source_payload = {
                "schema_version": 1,
                "asset_id": f"{cue_name}_variants",
                "generator": "scripts/generate_sfx_variants.py",
                "sample_rate": SAMPLE_RATE,
                "license_status": "internal_original",
                "base_frequency": freq,
                "duration_seconds": duration,
                "bend": bend,
                "synthesis_profile": profile,
                "variants": [],
            }
            for variant in range(1, 4):
                variant_id = f"{cue_name}_v{variant:02d}"
                export_path = game_root / "audio" / "internal" / "variants" / cue_name / f"{variant_id}.wav"
                write_wav(export_path, synth_variant(freq, duration, bend, variant, profile))
                source_payload["variants"].append(
                    {
                        "variant_id": variant_id,
                        "export_target": str(export_path.relative_to(ROOT)).replace("\\", "/"),
                    }
                )
                variant_entries.append(
                    {
                        "asset_id": f"{config['game_id']}_audio_variant_{variant_id}",
                        "source_path": str(source_path.relative_to(ROOT)).replace("\\", "/"),
                        "export_target": str(export_path.relative_to(ROOT)).replace("\\", "/"),
                        "license_status": "internal_original",
                        "usage": "runtime_audio_sfx_variant",
                    }
                )
            write_json(source_path, source_payload)
        upsert_manifest(slug, variant_entries)
        print(f"Generated SFX variants for {slug}: {len(variant_entries)} files")


if __name__ == "__main__":
    main()
