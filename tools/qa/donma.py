#!/usr/bin/env python3
"""DONMA KAPISI — oyun ilerliyor mu, yoksa sessizce durmuş mu?

Derleme temiz, testler yeşil, oyun açılıyor olabilir ve ekranda yine hiçbir
şey olmuyor olabilir. Bu oturumda üç biçimi ölçüldü ve HİÇBİRİNİ mevcut
kapılar görmedi:

  · night-hunt dalga 2'de kilitleniyordu (yükseliş kartı ağacı duraklatıyor,
    kart seçilmeyince beş düşman 702 px'te donuyor);
  · bibo-bash kabuk menüsüyle duraklı açılıyordu;
  · okey-classic oyuncunun sırasında girdi bekleyip hiç tur ilerletmiyordu.

Üçü de ÇÖKÜŞ değil SESSİZ DURUŞ. Bu kapı onu yakalar.

★ KAPI KENDİSİ DE DONAMAZ. Her oyun sert bir duvar saati sınırıyla koşar
  (`alarm`); süre dolarsa süreç öldürülür ve o oyun "YANIT YOK" sayılır —
  bekleyen bir kabuk bırakılmaz. (Bu oturumda beş bekleyici kabuk kendi
  `pgrep` desenlerini eşleyip sonsuza kilitlendi; ders `docs/qa/README.md`de.)

Kullanım:
    python3 tools/qa/donma.py              # on bir oyun
    python3 tools/qa/donma.py night-hunt
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402

## ⚠ ALFABETİK VE TAM. Donma kapısının listesinde olmayan oyun hakkında
## araç tek kelime etmez; "donmuyor" ile "hiç denenmedi" aynı sessizliği
## üretir (bkz. `tools/qa/kapsam.py`). ilmek · payanda · sudoku-mozaik
## 2026-11-20'de eklendi.
OYUNLAR = ["aurora-2048", "bibo-bash", "bibo-dash", "bibo-market",
           "bibo-tumble", "card-royale", "ilmek", "night-hunt",
           "okey-classic", "payanda", "sudoku-mozaik"]

# Duvar saati: sonda ~15 sn ölçüyor; 120 sn fazlasıyla yeter. Aşarsa DONMUŞTUR.
DUVAR_SN = 120


def kosu(oyun: str) -> tuple[dict | None, str]:
    proj = REPO / "games" / oyun
    if not proj.is_dir():
        return None, "proje yok"
    gecici = proj / "_qa_donma.gd"
    shutil.copy(Path(__file__).resolve().parent / "donma.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-donma-home-")
    env = dict(os.environ, HOME=kum, NH_SEED="20260810")
    try:
        # PENCERELİ KOŞU ŞART. İlk sürüm `--headless` kullanıyordu ve sekiz
        # oyunun sekizi de "hiç çizim yok — ekran boş" verdi: başsız modda
        # çizim zaten olmaz, yani o ölçüt orada TANIMSIZDIR. Kapının kendi
        # yanlış alarmı, ölçtüğü kusurla aynı sınıftandı.
        r = subprocess.run(
            [str(GODOT), "--path", str(proj), "-s", "res://_qa_donma.gd"],
            capture_output=True, text=True, timeout=DUVAR_SN, env=env)
    except subprocess.TimeoutExpired:
        # Süreç kendi kendine bitmedi: motor döngüsü ilerlemiyor demektir.
        return None, f"YANIT YOK — {DUVAR_SN} sn içinde çıkmadı"
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    cikti = (r.stdout or "") + (r.stderr or "")
    for s in cikti.splitlines():
        if s.strip().startswith("[DONMA] GECERSIZ"):
            return None, s.strip()
        if s.strip().startswith("[DONMA]"):
            d = {}
            for p in s.split()[1:]:
                if "=" in p:
                    k, v = p.split("=", 1)
                    d[k] = v
            return d, ""
    return None, "çıktı yok — sonda hiç konuşmadı"


def _oran(s: str) -> tuple[int, int]:
    a, _, b = s.partition("/")
    return int(a or 0), int(b or 1)


def main() -> int:
    hedef = [a for a in sys.argv[1:] if not a.startswith("--")] or OYUNLAR
    print("[donma] oyun ilerliyor mu — ağaç · fizik · sahne · çizim")
    kusur = 0
    # ÖLÇÜLEMEDİ ≠ OYUN DURDU. İkisi aynı sayaca girince özet "N oyunda
    # duruş" diyordu — oysa menüde kalınan koşuda oyunun ilerleyip
    # ilerlemediği HİÇ ölçülmemişti. Rapor okuyan özete bakar.
    olculemeyen: list[str] = []
    for oyun in hedef:
        d, hata = kosu(oyun)
        if d is None:
            print(f"  {oyun:<14} ✗ {hata}")
            olculemeyen.append(oyun)
            continue
        dur, n = _oran(d.get("duraklı", "0/1"))
        sabit, _ = _oran(d.get("dugum_sabit", "0/1"))
        bos, _ = _oran(d.get("cizim_sifir", "0/1"))
        fizik = int(d.get("fizik_ilerleme", "0"))
        sorun = []
        # Ölçüm penceresinin TAMAMI duraklıysa oyun durmuştur. Kısmi duraklama
        # normaldir (menüden oynanışa geçiş).
        if dur == n:
            sorun.append("ağaç ölçüm boyunca DURAKLI")
        if fizik <= 0:
            sorun.append("fizik hiç ilerlemedi")
        if bos == n:
            sorun.append("hiç çizim yok — ekran boş")
        # Sahne hiç değişmiyorsa UYARI: sıra tabanlı oyunlar girdi bekler,
        # bu tek başına kusur değildir ama görülmesi gerekir.
        uyari = "  ⚠ sahne hiç değişmedi (girdi bekliyor olabilir)" if sabit == n else ""
        if sorun:
            print(f"  {oyun:<14} ✗ {' · '.join(sorun)}")
            kusur += 1
        else:
            print(f"  {oyun:<14} ✓ fizik +{fizik} · duraklı {dur}/{n} · düğüm {d.get('dugum','?')}{uyari}")
    parcalar = []
    if kusur:
        parcalar.append(f"{kusur} oyunda duruş")
    if olculemeyen:
        parcalar.append(f"{len(olculemeyen)} oyun ÖLÇÜLEMEDİ "
                        f"({' · '.join(olculemeyen)})")
    print("\n[donma] -> " + (" · ".join(parcalar) if parcalar else "PASS"))
    return 1 if (kusur or olculemeyen) else 0


if __name__ == "__main__":
    sys.exit(main())
