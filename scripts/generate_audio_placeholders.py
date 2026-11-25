#!/usr/bin/env python3
from __future__ import annotations

import json
import math
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SAMPLE_RATE = 22050


def ensure_parent(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)


def tone(freq: float, duration: float, volume: float = 0.4, bend: float = 0.0) -> list[int]:
    frame_count = int(SAMPLE_RATE * duration)
    samples = []
    for index in range(frame_count):
        t = index / SAMPLE_RATE
        current_freq = freq + bend * (index / max(frame_count - 1, 1))
        envelope = min(index / max(frame_count * 0.1, 1), 1.0) * max(0.0, 1.0 - (index / frame_count) * 0.85)
        value = math.sin(2 * math.pi * current_freq * t) * volume * envelope
        samples.append(int(max(-1.0, min(1.0, value)) * 32767))
    return samples


def silence(duration: float) -> list[int]:
    return [0 for _ in range(int(SAMPLE_RATE * duration))]


def layer(samples_a: list[int], samples_b: list[int]) -> list[int]:
    frame_count = max(len(samples_a), len(samples_b))
    mixed = []
    for index in range(frame_count):
        a = samples_a[index] if index < len(samples_a) else 0
        b = samples_b[index] if index < len(samples_b) else 0
        mixed.append(max(-32767, min(32767, a + b)))
    return mixed


def loop_phrase(notes: list[tuple[float, float, float, float]], bars: int = 2, bar_duration: float = 1.6) -> list[int]:
    phrase: list[int] = []
    for _ in range(bars):
        bar_samples: list[int] = []
        for freq, duration, volume, bend in notes:
            bar_samples.extend(tone(freq, duration, volume=volume, bend=bend))
            bar_samples.extend(silence(max(0.0, bar_duration / max(len(notes), 1) - duration)))
        phrase.extend(bar_samples)
    return phrase


def write_wav(path: Path, samples: list[int]) -> None:
    ensure_parent(path)
    with wave.open(str(path), "wb") as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(SAMPLE_RATE)
        wav_file.writeframes(b"".join(sample.to_bytes(2, "little", signed=True) for sample in samples))


def write_json(path: Path, payload: dict | list) -> None:
    ensure_parent(path)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


def main() -> None:
    cues = [
        ("common", "ui_select", 620.0, 0.10, 55.0),
        ("common", "ui_confirm", 820.0, 0.14, 85.0),
        ("common", "ui_back", 340.0, 0.11, -35.0),
        ("meme-dash-arena", "dash_jump", 510.0, 0.18, 140.0),
        ("meme-dash-arena", "dash_coin", 960.0, 0.10, 160.0),
        ("meme-dash-arena", "dash_clear", 1080.0, 0.32, 210.0),
        ("meme-dash-arena", "dash_fail", 180.0, 0.22, -60.0),
        ("merge-meme-market", "merge_pop", 740.0, 0.16, 90.0),
        ("merge-meme-market", "merge_win", 920.0, 0.28, 140.0),
        ("parkour-fail-simulator", "parkour_jump", 460.0, 0.16, 75.0),
        ("parkour-fail-simulator", "parkour_fail", 210.0, 0.24, -90.0),
        ("parkour-fail-simulator", "parkour_goal", 980.0, 0.30, 120.0),
        ("chaos-street-arena", "chaos_hit", 430.0, 0.11, 120.0),
        ("chaos-street-arena", "chaos_throw", 260.0, 0.18, 170.0),
        ("chaos-street-arena", "chaos_break", 150.0, 0.24, -45.0),
        ("chaos-street-arena", "chaos_alarm", 760.0, 0.18, -120.0),
        ("chaos-street-arena", "chaos_clear", 990.0, 0.32, 180.0),
        ("chaos-street-arena", "chaos_fail", 170.0, 0.28, -110.0),
    ]

    loop_tracks = [
        (
            "meme-dash-arena",
            "meme_loop",
            layer(
                loop_phrase(
                    [
                        (240.0, 0.18, 0.18, 15.0),
                        (360.0, 0.16, 0.2, 24.0),
                        (480.0, 0.14, 0.17, 12.0),
                        (720.0, 0.12, 0.15, 30.0),
                    ],
                    bars=2,
                    bar_duration=1.6,
                ),
                loop_phrase(
                    [
                        (120.0, 0.42, 0.08, 5.0),
                        (180.0, 0.42, 0.08, 0.0),
                    ],
                    bars=2,
                    bar_duration=1.6,
                ),
            ),
        ),
        (
            "merge-meme-market",
            "merge_loop",
            layer(
                loop_phrase(
                    [
                        (320.0, 0.20, 0.16, 18.0),
                        (402.0, 0.18, 0.14, 12.0),
                        (480.0, 0.18, 0.12, 0.0),
                        (536.0, 0.16, 0.13, -8.0),
                    ],
                    bars=2,
                    bar_duration=1.8,
                ),
                loop_phrase(
                    [
                        (160.0, 0.34, 0.08, 0.0),
                        (210.0, 0.34, 0.07, 0.0),
                    ],
                    bars=2,
                    bar_duration=1.8,
                ),
            ),
        ),
        (
            "parkour-fail-simulator",
            "parkour_loop",
            layer(
                loop_phrase(
                    [
                        (280.0, 0.18, 0.16, 28.0),
                        (420.0, 0.14, 0.12, 16.0),
                        (560.0, 0.12, 0.11, 18.0),
                        (700.0, 0.10, 0.1, 0.0),
                    ],
                    bars=2,
                    bar_duration=1.5,
                ),
                loop_phrase(
                    [
                        (140.0, 0.32, 0.08, 0.0),
                        (188.0, 0.32, 0.08, -4.0),
                    ],
                    bars=2,
                    bar_duration=1.5,
                ),
            ),
        ),
        (
            "chaos-street-arena",
            "chaos_loop",
            layer(
                loop_phrase(
                    [
                        (220.0, 0.18, 0.18, -12.0),
                        (330.0, 0.12, 0.14, 28.0),
                        (270.0, 0.14, 0.16, -18.0),
                        (440.0, 0.10, 0.12, 24.0),
                    ],
                    bars=2,
                    bar_duration=1.7,
                ),
                loop_phrase(
                    [
                        (110.0, 0.38, 0.09, 0.0),
                        (165.0, 0.38, 0.08, -6.0),
                    ],
                    bars=2,
                    bar_duration=1.7,
                ),
            ),
        ),
    ]

    manifest = []
    for game, cue_name, freq, duration, bend in cues:
        source_path = ROOT / "audio/source" / game / f"{cue_name}.json"
        render_path = ROOT / "audio/rendered" / game / f"{cue_name}.wav"
        write_json(
            source_path,
            {
                "asset_id": cue_name,
                "game": game,
                "generator": "scripts/generate_audio_placeholders.py",
                "sample_rate": SAMPLE_RATE,
                "base_frequency": freq,
                "duration_seconds": duration,
                "bend": bend,
                "license_status": "internal_original",
            },
        )
        write_wav(render_path, tone(freq, duration, bend=bend))
        manifest.append(
            {
                "asset_id": cue_name,
                "game": game,
                "created_at": "2026-03-26",
                "source_path": str(source_path.relative_to(ROOT)).replace("\\", "/"),
                "export_target": str(render_path.relative_to(ROOT)).replace("\\", "/"),
                "license_status": "internal_original",
                "notes": "Procedural synth placeholder generated in-repo.",
            }
        )

    for game, cue_name, samples in loop_tracks:
        source_path = ROOT / "audio/source" / game / f"{cue_name}.json"
        render_path = ROOT / "audio/rendered" / game / f"{cue_name}.wav"
        duration = round(len(samples) / SAMPLE_RATE, 3)
        write_json(
            source_path,
            {
                "asset_id": cue_name,
                "game": game,
                "generator": "scripts/generate_audio_placeholders.py",
                "sample_rate": SAMPLE_RATE,
                "duration_seconds": duration,
                "loop": True,
                "license_status": "internal_original",
            },
        )
        write_wav(render_path, samples)
        manifest.append(
            {
                "asset_id": cue_name,
                "game": game,
                "created_at": "2026-04-19",
                "source_path": str(source_path.relative_to(ROOT)).replace("\\", "/"),
                "export_target": str(render_path.relative_to(ROOT)).replace("\\", "/"),
                "license_status": "internal_original",
                "notes": "Procedural loop placeholder generated in-repo.",
            }
        )

    write_json(ROOT / "audio/manifest/audio_assets.json", {"assets": manifest})


if __name__ == "__main__":
    main()
