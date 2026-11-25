#!/usr/bin/env python3
"""MALZEME SAYIMI — stilize geçişini kaçıran yüzeyleri bulur.

`stylize.gd` sahneyi TEK SEFERDE toon yüzeye çevirir, kurulumun en sonunda.
O andan sonra doğan her mesh çevrilmeden kalır ve sahnede iki farklı yüzey
modeli bulunur — `stylize.gd`in kendi başlığının "tutarsızlığın en görünür
hâli" dediği durum. Kod bunu bildirmez: geçiş çağrıldı, sayı yazdırıldı, geçti.

İKİNCİ KUSUR BİÇİMİ (bibo-tumble'da ölçüldü): çevrilmiş bir mesh'e sonradan
`StandardMaterial3D` yazan kod SESSİZCE ölür — `as StandardMaterial3D` null
döner, atama hiç olmaz. 32 dünyanın 31'inde arka plan yanlış palette kalmıştı.

GEÇİT: stilize kullanan bir oyunda "kaçak" yüzey sayısı 0 olmalıdır. Kaçak =
geçiş çalıştırılsaydı çevrilecekti ama hâlâ `StandardMaterial3D`. Geçişin
KASITLI atladıkları (yayımlı, saydam, `no_stylize` grubu) kaçak sayılmaz;
onları saymak geçidi tasarım gereği kırmızıda tutardı.

Kullanım:
    python3 tools/qa/malzeme.py                 # tüm 3B oyunlar
    python3 tools/qa/malzeme.py bibo-market     # tek oyun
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

OYUNLAR = ["bibo-bash", "bibo-dash", "bibo-market", "bibo-tumble", "night-hunt"]


def kosu(oyun: str) -> tuple[list[str], str]:
    proj = REPO / "games" / oyun
    if not proj.is_dir():
        return [], "proje yok"
    gecici = proj / "_qa_malzeme.gd"
    shutil.copy(Path(__file__).resolve().parent / "malzeme.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-malzeme-home-")
    env = dict(os.environ, HOME=kum, NH_SEED="20260810")
    try:
        r = subprocess.run([str(GODOT), "--path", str(proj), "-s", "res://_qa_malzeme.gd"],
                           capture_output=True, text=True, timeout=420, env=env)
    except subprocess.TimeoutExpired:
        return [], "zaman aşımı"
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    cikti = (r.stdout or "") + (r.stderr or "")
    satir = [s.strip() for s in cikti.splitlines() if s.strip().startswith("[MALZEME]")]
    if not satir:
        return [], "çıktı yok"
    if any("GECERSIZ" in s for s in satir):
        return [], next(s for s in satir if "GECERSIZ" in s)
    return satir, ""


def _alan(s: str, ad: str) -> str:
    for p in s.replace("(", " ").replace(")", " ").split():
        if p.startswith(ad + "="):
            return p[len(ad) + 1:]
    return ""


def main() -> int:
    hedef = [a for a in sys.argv[1:] if not a.startswith("--")] or OYUNLAR
    print("[malzeme] stilize geçişini kaçıran yüzeyler")
    print("          kaçak = geçiş çevirecekti ama hâlâ StandardMaterial3D")
    kusur = 0
    # ÖLÇÜLEMEDİ ≠ KUSUR BULUNDU. İkisi aynı sayaca girince özet satırı
    # "N oyunda kaçak yüzey" diyordu — oysa o oyunda hiçbir şey ölçülmemişti.
    # Satır bazında doğru yazılıyordu, özet yanlıştı; rapor okuyan özete bakar.
    olculemeyen: list[str] = []
    for oyun in hedef:
        satir, hata = kosu(oyun)
        if hata:
            print(f"\n── {oyun}: ÖLÇÜLEMEDİ — {hata}")
            olculemeyen.append(oyun)
            continue
        bas = next((s for s in satir if s.startswith("[MALZEME] stilize=")), "")
        atl = next((s for s in satir if "atlanan" in s), "")
        stil = int(_alan(bas, "stilize") or 0)
        kacak = int(_alan(bas, "kacak") or 0)
        if stil == 0:
            print(f"\n── {oyun}: stilize geçişi KULLANMIYOR — sayım bilgi amaçlı")
            print(f"   {bas.split('sinif')[-1].strip()}")
            continue
        durum = "TEMİZ" if kacak == 0 else f"{kacak} KAÇAK"
        print(f"\n── {oyun}  stilize={stil} yüzey · {durum}")
        print(f"   atlanan (kasıtlı): yayımlı={_alan(atl,'yayim')}"
              f" saydam={_alan(atl,'saydam')} gölgesiz={_alan(atl,'golgesiz')}"
              f" no_stylize={_alan(atl,'grup')}")
        if kacak:
            kusur += 1
            for s in [x for x in satir if "kacak dugum=" in x][:15]:
                print(f"   {_alan(s,'adet'):>5} × {_alan(s,'dugum')}   {_alan(s,'yol')}")
    parcalar = []
    if kusur:
        parcalar.append(f"{kusur} oyunda kaçak yüzey")
    if olculemeyen:
        parcalar.append(f"{len(olculemeyen)} oyun ÖLÇÜLEMEDİ "
                        f"({' · '.join(olculemeyen)})")
    print("\n[malzeme] -> " + (" · ".join(parcalar) if parcalar else "PASS"))
    return 1 if (kusur or olculemeyen) else 0


if __name__ == "__main__":
    sys.exit(main())
