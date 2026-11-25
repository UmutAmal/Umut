#!/usr/bin/env python3
"""FAZ S — Bibo prosedürel ses ailesi (özgün, sıfır-varlık).

Üretilenler (44.1kHz mono → ffmpeg ile ogg):
  VOKALLER (13): Bibo'nun robotik-sevimli sesi — sine+harmonik+vibrato çekirdeği.
    vox_jump ×3 · vox_hit ×3 · vox_cheer ×3 · vox_sad ×2 · vox_curious ×2
  AMBİYANSLAR (8): 10 sn dikişsiz loop'lar (başlangıç/bitiş çapraz-solmalı).
    amb_wind amb_crowd amb_crickets amb_rain amb_city amb_festival amb_shop amb_dawn

Dört oyunun assets/audio/proc/ klasörüne dağıtılır.
"""
from __future__ import annotations

import subprocess
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
SR = 44100
GAMES = ["bibo-tumble", "bibo-dash", "bibo-market", "bibo-bash"]


def env(n: int, a: float, r: float) -> np.ndarray:
    """Basit AR zarfı (attack/release oranları)."""
    t = np.linspace(0.0, 1.0, n)
    e = np.minimum(t / max(a, 1e-4), 1.0) * np.minimum((1.0 - t) / max(r, 1e-4), 1.0)
    return np.clip(e, 0.0, 1.0)


def voice(f0: np.ndarray, vib_hz: float = 6.0, vib_amt: float = 0.012) -> np.ndarray:
    """Bibo ses çekirdeği: temel + 2 harmonik + hafif vibrato = yumuşak robot."""
    n = len(f0)
    t = np.arange(n) / SR
    vib = 1.0 + vib_amt * np.sin(2 * np.pi * vib_hz * t)
    phase = 2 * np.pi * np.cumsum(f0 * vib) / SR
    s = np.sin(phase) + 0.42 * np.sin(2 * phase) + 0.18 * np.sin(3 * phase)
    return s / np.max(np.abs(s))


def chirp(f_a: float, f_b: float, dur: float, curve: float = 2.0) -> np.ndarray:
    n = int(SR * dur)
    x = np.linspace(0.0, 1.0, n) ** curve
    return f_a + (f_b - f_a) * x


def loopify(s: np.ndarray, fade: float = 0.5) -> np.ndarray:
    """Sonun kuyruğunu başa çapraz-solmala → dikişsiz loop."""
    nf = int(SR * fade)
    head, tail = s[:nf].copy(), s[-nf:].copy()
    w = np.linspace(0.0, 1.0, nf)
    s = s[:-nf]
    s[:nf] = head * w + tail * (1.0 - w)
    return s


def noise_shaped(n: int, lp: float = 0.0, brown: bool = False) -> np.ndarray:
    """Beyaz/kahverengi gürültü + tek kutuplu alçak geçiren."""
    rng = np.random.default_rng(7)
    x = rng.standard_normal(n)
    if brown:
        x = np.cumsum(x)
        x -= np.linspace(x[0], x[-1], n)  # DC kaymasını al
    if lp > 0.0:
        a = np.exp(-2 * np.pi * lp / SR)
        y = np.empty(n)
        acc = 0.0
        for i in range(n):
            acc = a * acc + (1 - a) * x[i]
            y[i] = acc
        x = y
    return x / (np.max(np.abs(x)) + 1e-9)


def save(name: str, s: np.ndarray, gain: float = 0.9) -> Path:
    s = np.clip(s * gain, -1.0, 1.0)
    out = ROOT / ".tmp-audio" / f"{name}.wav"
    out.parent.mkdir(exist_ok=True)
    with wave.open(str(out), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((s * 32767).astype(np.int16).tobytes())
    return out


def main() -> None:
    files: list[Path] = []

    # ---- VOKALLER ----
    for i, p in enumerate([0.9, 1.0, 1.15]):
        f = chirp(380 * p, 760 * p, 0.22, 1.6)
        files.append(save(f"vox_jump_{i}", voice(f) * env(len(f), 0.10, 0.30)))
        f = chirp(480 * p, 235 * p, 0.18, 1.2)
        s = voice(f, 5.0, 0.02)
        s = np.tanh(s * 2.2)  # hafif ezik = "ouch"
        files.append(save(f"vox_hit_{i}", s * env(len(f), 0.03, 0.45)))
        f = np.concatenate([chirp(520 * p, 880 * p, 0.16, 1.4), chirp(880 * p, 660 * p, 0.22, 1.0)])
        files.append(save(f"vox_cheer_{i}", voice(f, 7.0, 0.02) * env(len(f), 0.06, 0.35)))
    for i, p in enumerate([0.95, 1.1]):
        f = chirp(420 * p, 290 * p, 0.5, 1.0)
        files.append(save(f"vox_sad_{i}", voice(f, 4.5, 0.018) * env(len(f), 0.15, 0.5)))
        f = chirp(350 * p, 505 * p, 0.25, 2.4)
        files.append(save(f"vox_curious_{i}", voice(f) * env(len(f), 0.20, 0.25)))

    # ---- AMBİYANSLAR (10 sn loop) ----
    n = SR * 10
    t = np.arange(n) / SR
    lfo = 0.55 + 0.45 * np.sin(2 * np.pi * 0.13 * t) * np.sin(2 * np.pi * 0.07 * t + 1.3)
    files.append(save("amb_wind", loopify(noise_shaped(n, lp=420, brown=True) * lfo), 0.5))

    crowd = noise_shaped(n, lp=900) * (0.5 + 0.3 * np.sin(2 * np.pi * 0.21 * t))
    rng = np.random.default_rng(11)
    for _ in range(24):  # uzak mırıltı kabarcıkları
        i0 = rng.integers(0, n - SR // 3)
        seg = int(SR * rng.uniform(0.12, 0.3))
        f = chirp(rng.uniform(180, 320), rng.uniform(160, 300), seg / SR, 1.0)
        crowd[i0:i0 + len(f)] += voice(f, 5.0, 0.03) * env(len(f), 0.3, 0.4) * 0.08
    files.append(save("amb_crowd", loopify(crowd), 0.45))

    cr = np.zeros(n)
    for _ in range(90):  # cırcır böcekleri: 4.2kHz kısa trenler
        i0 = rng.integers(0, n - SR // 4)
        seg = int(SR * 0.04)
        burst = np.sin(2 * np.pi * rng.uniform(3900, 4500) * np.arange(seg) / SR)
        burst *= env(seg, 0.2, 0.3) * (0.5 + 0.5 * np.sin(2 * np.pi * 38 * np.arange(seg) / SR))
        cr[i0:i0 + seg] += burst * 0.5
    files.append(save("amb_crickets", loopify(cr + noise_shaped(n, lp=200, brown=True) * 0.06), 0.4))

    rain = noise_shaped(n, lp=3800) * 0.8
    for _ in range(160):  # damla tıkları
        i0 = rng.integers(0, n - 800)
        seg = 700
        rain[i0:i0 + seg] += np.sin(2 * np.pi * rng.uniform(900, 2200) * np.arange(seg) / SR) * env(seg, 0.02, 0.9) * 0.12
    files.append(save("amb_rain", loopify(rain), 0.45))

    city = noise_shaped(n, lp=140, brown=True) * 0.7
    for _ in range(7):  # geçen araç süpürmeleri
        i0 = rng.integers(0, n - SR * 2)
        seg = int(SR * rng.uniform(1.0, 1.8))
        sw = noise_shaped(seg, lp=700) * env(seg, 0.5, 0.5) * 0.25
        city[i0:i0 + seg] += sw
    files.append(save("amb_city", loopify(city), 0.5))

    beat = np.zeros(n)
    for b in range(int(10 / 0.5)):  # uzak festival ritmi 120bpm
        i0 = int(b * 0.5 * SR)
        seg = int(SR * 0.09)
        if i0 + seg < n:
            beat[i0:i0 + seg] += np.sin(2 * np.pi * chirp(150, 55, seg / SR, 1.4) * np.arange(seg) / SR) * env(seg, 0.02, 0.6)
    files.append(save("amb_festival", loopify(crowd * 0.8 + beat * 0.3), 0.45))

    shop = noise_shaped(n, lp=260, brown=True) * 0.35
    tick = np.zeros(n)
    for b in range(10):  # duvar saati
        i0 = int(b * SR)
        seg = 900
        tick[i0:i0 + seg] += np.sin(2 * np.pi * 1900 * np.arange(seg) / SR) * env(seg, 0.01, 0.9) * 0.1
    files.append(save("amb_shop", loopify(shop + tick), 0.4))

    dawn = noise_shaped(n, lp=350, brown=True) * 0.3
    for _ in range(14):  # seyrek kuşlar
        i0 = rng.integers(0, n - SR // 2)
        seg = int(SR * rng.uniform(0.15, 0.35))
        f = chirp(rng.uniform(1800, 2600), rng.uniform(2200, 3400), seg / SR, rng.uniform(0.8, 2.2))
        dawn[i0:i0 + seg] += np.sin(2 * np.pi * np.cumsum(f) / SR) * env(seg, 0.25, 0.35) * 0.16
    files.append(save("amb_dawn", loopify(dawn), 0.45))

    # ---- OGG'a çevir + 4 oyuna dağıt ----
    total = 0
    for wav in files:
        ogg = wav.with_suffix(".ogg")
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(wav), "-ac", "2",
                        "-c:a", "vorbis", "-strict", "-2", "-q:a", "5", str(ogg)], check=True)
        for g in GAMES:
            dest = ROOT / "games" / g / "assets" / "audio" / "proc"
            dest.mkdir(parents=True, exist_ok=True)
            (dest / ogg.name).write_bytes(ogg.read_bytes())
            total += 1
    print(f"üretilen: {len(files)} ses × {len(GAMES)} oyun = {total} dosya")


if __name__ == "__main__":
    main()
