#!/usr/bin/env python3
"""GÖRÜNÜRLÜK — bir varlık ekranda GERÇEKTEN ne kadar yer kaplıyor.

`figureground.py` bir figürün ZEMİNE karşı okunurluğunu ölçer. Bu araç ondan
önceki soruyu sorar: **görünüyor mu?** İkisi karışırsa yanlış işe gidilir.

NEDEN VAR — ölçüm hatasının bedeli:
    bibo-market'in müşterileri "kadrajın en karanlık yeri" sanıldı çünkü
    parlaklık AABB izdüşümü üzerinden ölçülmüştü ve o kutunun %82'si arka
    plandı. Kutu 0,192 okuyor, karakterin kendisi 0,495. Yanlış teşhisle
    beş ayrı aydınlatma denemesi yapıldı ve beşi de düz çıktı; asıl sorun
    karakterlerin kadrajın yalnız %1,39'unu kaplaması, yani ÖRTÜLME.

    Kural: örtülebilen bir öznenin parlaklığı kutuyla ölçülmez.

Kullanım:
    QA_GRUP=hud python3 tools/qa/gorunurluk.py bibo-market
    python3 tools/qa/gorunurluk.py bibo-market      # oyunun kancasını sorar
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


def kosu(oyun: str, grup: str) -> str:
    proj = REPO / "games" / oyun
    if not proj.is_dir():
        return "proje yok"
    gecici = proj / "_qa_gor.gd"
    shutil.copy(Path(__file__).resolve().parent / "gorunurluk.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-gor-home-")
    env = dict(os.environ, HOME=kum, QA_MOBILE="1", NH_SEED="20260810")
    if grup:
        env["QA_GRUP"] = grup
    try:
        r = subprocess.run([str(GODOT), "--path", str(proj), "-s", "res://_qa_gor.gd"],
                           capture_output=True, text=True, timeout=420, env=env)
    except subprocess.TimeoutExpired:
        return "zaman aşımı"
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    cikti = (r.stdout or "") + (r.stderr or "")
    for s in cikti.splitlines():
        if s.strip().startswith("[GOR]"):
            return s.strip()[6:]
    return "çıktı yok"


def main() -> int:
    hedef = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not hedef:
        print(__doc__)
        return 2
    grup = os.environ.get("QA_GRUP", "")
    print(f"[görünürlük] grup={grup or '(oyunun kancası)'} · telefon profili")
    kusur = 0
    for oyun in hedef:
        s = kosu(oyun, grup)
        print(f"  {oyun:<14} {s}")
        if "HATA" in s or "yok" in s.split()[0:1]:
            kusur += 1
    print("\n[görünürlük] NOT: `ortulme` yüksekse sorun AYDINLATMA DEĞİL")
    print("             KADRAJ'dır — daha çok ışık örtülü özneyi görünür yapmaz.")
    return 1 if kusur else 0


if __name__ == "__main__":
    sys.exit(main())
