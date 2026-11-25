#!/usr/bin/env python3
"""Umuty QA — A/B PERFORMANS KARŞILAŞTIRMASI (döndürülmüş sıra + en-düşük-N).

NEDEN AYRI BİR ARAÇ: bu depoda "değişikliği yap, ölç, karşılaştır" yöntemi SESSİZCE YANLIŞ
sonuç veriyor. Ölçüldü (bibo-bash, dört render ayarı, sabit sırayla üç tur):

    yapılandırma      en iyi ms   sonuç
    temel (1. ölçülen)     6.07    %0
    sis kapalı (2.)        6.30   -%4
    gökyüzü düz (3.)       7.38  -%22
    glow kapalı (4.)       7.33  -%21

Yani ÖZELLİK KAPATMAK oyunu "yavaşlatıyordu" — fiziksel olarak imkânsız. Sonucu belirleyen
şey yapılandırma değil ÖLÇÜM SIRASIYDI: makine tur boyunca ısınıyor ve her turda ilk ölçülen
kazanıyor. Serpiştirme tek başına yetmedi çünkü sıra her turda AYNIYDI.

Sırayı her turda döndürünce (her yapılandırma ortalama aynı konumda ölçülür) tablo düzeldi:
sis %4, gökyüzü %3, glow -%11 — hepsi gürültü bandında, yani gerçek kaldıraç yok.

KURAL: performans A/B'si yaparken (1) her yapılandırmayı birden çok kez ölç, (2) sırayı
döndür, (3) EN DÜŞÜK değeri al, (4) yayılımı raporla. Bu araç dördünü de yapar.

DRIFT'E BAĞIŞIK SİNYALLER: çizim çağrısı ve üçgen sayısı zamanlamadan etkilenmez. Bir
iddiayı mümkünse bunlarla destekleyin — kart atlası kazancı (821 → 10 çizim) bu yüzden
tartışmasızdı, bibo render ayarları ise (hepsi 320 çizim) yalnız zamanlamaya kalıyordu.

Kullanım (yapılandırmalar bir JSON dosyasında: {"ad": [["eski","yeni"], ...]}):
    python3 tools/qa/ab.py --project games/bibo-bash --file scripts/main.gd \\
        --configs '{"sis kapalı": [["env.fog_enabled = true","env.fog_enabled = false"]]}' \\
        --rounds 4 --play
"""

from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import REPO  # noqa: E402
from standards import FRAME_BUDGET_MS, probe  # noqa: E402


def run(project: str, rel_file: str, configs: dict, rounds: int, play: bool,
        scene: str) -> int:
    src = REPO / project / rel_file
    if not src.exists():
        print(f"dosya yok: {src}")
        return 2
    base_text = src.read_text()

    names = ["temel"] + list(configs.keys())
    best: dict[str, float] = {n: float("inf") for n in names}
    worst: dict[str, float] = {n: 0.0 for n in names}
    calls: dict[str, int] = {n: 0 for n in names}
    pos_sum: dict[str, int] = {n: 0 for n in names}

    try:
        for rnd in range(rounds):
            # SIRAYI DÖNDÜR — bu aracın var olma sebebi.
            k = rnd % len(names)
            order = names[k:] + names[:k]
            for pos, name in enumerate(order):
                text = base_text
                if name != "temel":
                    for old, new in configs[name]:
                        if old not in text:
                            print(f"  UYARI: desen bulunamadı ({name}): {old[:50]}")
                        text = text.replace(old, new)
                src.write_text(text)
                time.sleep(2.0)          # soğuma; sürüklenmeyi azaltır
                d = probe(project, scene, play)
                if d is None:
                    continue
                ms = d["perf"]["avg_ms"]
                best[name] = min(best[name], ms)
                worst[name] = max(worst[name], ms)
                calls[name] = d["perf"]["draw_calls"]
                pos_sum[name] += pos
    finally:
        src.write_text(base_text)        # HER DURUMDA geri yükle

    b = best["temel"]
    print(f"\n{'yapılandırma':22} {'en iyi ms':>10} {'yayılım':>8} {'kazanç':>8} "
          f"{'çizim':>7} {'ort.sıra':>9}")
    for n in names:
        if best[n] == float("inf"):
            print(f"{n:22} ÖLÇÜLEMEDİ")
            continue
        spread = (worst[n] - best[n]) / max(0.001, best[n]) * 100
        gain = (b - best[n]) / max(0.001, b) * 100
        print(f"{n:22} {best[n]:10.2f} {spread:7.0f}% {gain:7.0f}% "
              f"{calls[n]:7d} {pos_sum[n] / max(1, rounds):9.1f}")
    print(f"\n60 fps bütçesi {FRAME_BUDGET_MS:.2f} ms · temel pay {FRAME_BUDGET_MS / b:.1f}×")
    print("NOT: |kazanç| yayılımdan küçükse GÜRÜLTÜDÜR — kaldıraç saymayın.")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="Döndürülmüş sıralı A/B perf ölçümü")
    ap.add_argument("--project", required=True)
    ap.add_argument("--file", required=True, help="proje içi göreli yol (yamalanacak)")
    ap.add_argument("--configs", required=True, help='JSON: {"ad": [["eski","yeni"]]}')
    ap.add_argument("--rounds", type=int, default=4)
    ap.add_argument("--scene", default="")
    ap.add_argument("--play", action="store_true")
    a = ap.parse_args()
    return run(a.project, a.file, json.loads(a.configs), a.rounds, a.play, a.scene)


if __name__ == "__main__":
    sys.exit(main())
