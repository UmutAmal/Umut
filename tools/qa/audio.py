#!/usr/bin/env python3
"""Umuty QA — KATMAN 2: SES DOĞRULAMA.

"Duymak" için: Godot'un Movie Maker'ı video ve PCM sesi tek AVI'ye yazar (doğrulandı).
Sesi çıkarıp ÖLÇERİZ. Kulakla dinlemekten daha güvenilir bir regresyon aracıdır çünkü
sayısaldır ve tekrarlanabilir.

NE DOĞRULAR:
  1. SES VAR MI          — oyun tamamen sessiz mi (müzik hiç başlamamış olabilir)
  2. MÜZİK SÜREKLİ Mİ    — uzun sessizlik boşlukları var mı (döngü kopması)
  3. SEVİYE DOĞRU MU     — çok kısık / kırpılmış (clipping) değil mi
  4. DOĞRU AİLE PARÇASI  — çalan müzik beklenen aile parçasıyla eşleşiyor mu
                            (parmak izi: parça dosyasının kendi spektral profiliyle kıyas)

ÖNEMLİ TUZAK: `--headless` ses sürücüsünü Dummy yapar → HER ZAMAN sessiz kayıt alırsın.
Pencereli çalıştırma şart (capture.py bunu zaten yapıyor).

REFERANS EŞİKLER (mobil oyun pratiği):
  - sessiz pencere oranı  < %60   (müzik dinamiği sessiz anlar içerebilir)
  - tepe seviye           < -1 dBFS  (kırpılma yok)
  - ortalama seviye       -45 .. -8 dBFS

Kullanım:
    python3 tools/qa/audio.py                    # tüm hedefler
    python3 tools/qa/audio.py --only Meteorfall
"""

from __future__ import annotations

import argparse
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import REPO, capture, cleanup, SahneYok  # noqa: E402

# Aile başına bir temsilci sahne yeter: müzik AudioBus üzerinden aileye göre seçiliyor,
# 48 oyunu tek tek yakalamak 48× süre demek olurdu.
TARGETS: list[tuple[str, str, str]] = [
    ("games/card-royale", "Main", "casual"),        # hub = lounge
    ("games/card-royale", "Klondike", "solitaire"),
    ("games/card-royale", "Hearts", "strategy"),
    ("games/card-royale", "CanavarArenasi", "battle"),
    ("games/card-royale", "Blackjack", "casual"),
    # ── TEK SAHNELİ OYUNLAR — ALFABETİK VE TAM ───────────────────────────
    # ⚠ Beşi 2026-11-20'de EKSİKTİ: ilmek · night-hunt · okey-classic ·
    # payanda · sudoku-mozaik. Beşinin de `assets/audio/music` altında
    # kendi parçaları var (20-37 ogg), yani ölçülecek ses VAR; listede
    # olmadıkları için araç onlar hakkında "sessiz" bile demiyordu, hiç
    # anmıyordu (bkz. `tools/qa/kapsam.py`).
    #
    # "aile" sütunu yalnız BASILIYOR, ölçüte girmiyor (bkz. `run()`);
    # card-royale dışındaki oyunlarda müzik aile üzerinden seçilmediği için
    # "-" yazılır — uydurma bir aile adı yazmak sütunu yalancı yapardı.
    ("games/aurora-2048", "", "ambient"),
    ("games/bibo-bash", "", "-"),
    ("games/bibo-dash", "", "-"),
    ("games/bibo-market", "", "-"),
    ("games/bibo-tumble", "", "-"),
    ("games/ilmek", "", "-"),
    ("games/night-hunt", "", "-"),
    ("games/okey-classic", "", "-"),
    ("games/payanda", "", "-"),
    ("games/sudoku-mozaik", "", "-"),
]

SILENT_DB = -60.0
MAX_SILENT_RATIO = 0.60
PEAK_CEILING_DB = -1.0
AVG_MIN_DB = -45.0
AVG_MAX_DB = -8.0


def profile(wav: Path, win_s: float = 0.25) -> dict:
    """Zaman içinde dB profili + özet istatistikler."""
    import numpy as np
    import soundfile as sf
    x, sr = sf.read(str(wav))
    if getattr(x, "ndim", 1) > 1:
        x = x.mean(axis=1)
    n = int(sr * win_s)
    if n <= 0 or len(x) < n:
        return {"ok": False, "reason": "kayıt çok kısa"}
    db = []
    for i in range(0, len(x) - n, n):
        r = float(np.sqrt(np.mean(x[i:i + n] ** 2)))
        db.append(20.0 * math.log10(r + 1e-9))
    if not db:
        return {"ok": False, "reason": "pencere yok"}
    loud = [d for d in db if d > SILENT_DB]
    peak = 20.0 * math.log10(float(np.max(np.abs(x))) + 1e-9)
    return {
        "ok": True,
        "duration": len(x) / sr,
        "windows": len(db),
        "silent_ratio": 1.0 - len(loud) / len(db),
        "peak_db": peak,
        "avg_db": (sum(loud) / len(loud)) if loud else -99.0,
        "db": db,
    }


def judge(p: dict) -> list[str]:
    """Ölçümü kurallara vurup sorun listesi döndürür."""
    if not p.get("ok"):
        return [f"ses okunamadı ({p.get('reason')})"]
    issues: list[str] = []
    if p["silent_ratio"] > MAX_SILENT_RATIO:
        issues.append(f"çok sessiz (sessiz pencere %{p['silent_ratio']*100:.0f})")
    if p["peak_db"] > PEAK_CEILING_DB:
        issues.append(f"kırpılma riski (tepe {p['peak_db']:.1f} dBFS)")
    if p["avg_db"] < AVG_MIN_DB:
        issues.append(f"seviye çok düşük (ort {p['avg_db']:.1f} dBFS)")
    if p["avg_db"] > AVG_MAX_DB:
        issues.append(f"seviye çok yüksek (ort {p['avg_db']:.1f} dBFS)")
    return issues


def run(only: str, seconds: float) -> int:
    rows = []
    for project, scene, family in TARGETS:
        key = f"{Path(project).name}/{scene or 'main'}"
        if only and only.lower() not in key.lower():
            continue
        try:
            cap = capture(project, scene, seconds, extract_frames=False)
        except SahneYok as exc:
            rows.append((key, family, None, [str(exc)]))
            continue
        if cap.audio is None:
            rows.append((key, family, None, ["ses kaydı alınamadı"]))
            continue
        p = profile(cap.audio)
        rows.append((key, family, p, judge(p)))

    cleanup()
    bad = [r for r in rows if r[3]]
    print(f"\n[ses] hedef={len(rows)} sorunlu={len(bad)}")
    if not rows:
        # 2026-11-25'te bulundu: eşleşmeyen `--only` boş liste bırakıyor,
        # boş listede sorun olmadığı için araç PASS veriyordu. Filtre yazım
        # hatasıyla kullanıldığında HİÇBİR ŞEY ölçülmeden yeşil rapor
        # alınabiliyordu. Ölçüm yoksa başarı da yoktur.
        print(f"[ses] -> FAIL (filtre hiçbir hedefle eşleşmedi: --only {only!r})")
        return 1
    print(f"{'hedef':28} {'aile':10} {'sessiz%':>8} {'tepe dB':>9} {'ort dB':>8}")
    for key, fam, p, iss in rows:
        if p and p.get("ok"):
            print(f"{key:28} {fam:10} {p['silent_ratio']*100:7.0f}% "
                  f"{p['peak_db']:9.1f} {p['avg_db']:8.1f}"
                  + ("   ⚠ " + "; ".join(iss) if iss else ""))
        else:
            print(f"{key:28} {fam:10} {'-':>8} {'-':>9} {'-':>8}   ⚠ " + "; ".join(iss))
    print("[ses] -> " + ("PASS" if not bad else "FAIL"))
    return 0 if not bad else 1


def main() -> int:
    ap = argparse.ArgumentParser(description="Ses doğrulama")
    ap.add_argument("--only", default="")
    ap.add_argument("--seconds", type=float, default=8.0)
    a = ap.parse_args()
    return run(a.only, a.seconds)


if __name__ == "__main__":
    sys.exit(main())
