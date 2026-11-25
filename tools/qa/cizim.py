#!/usr/bin/env python3
"""ÇİZİM ÇAĞRISI KOMPOZİSYONU — bütçe nerede tükeniyor.

`perf.py` bütçenin aşıldığını söyler, bu araç NEREDE aşıldığını söyler:
aynı (ağ + malzeme) çiftini paylaşan görünür yüzey kümelerini bulur ve her
kümenin toplu çizimle (MultiMesh) kazandıracağı çağrı sayısını yazar.

KAMERA KIRPMASI: yalnız KADRAJDAKİ yüzeyler sayılır. Ağaç görünürlüğüne
    bakmak açık dünyada yanıltıyordu (bibo-bash: 6897 "görünür" yüzey, motor
    458 çağrı). Kadraj dışındaki nesneyi MultiMesh'e almak sonucu KÖTÜLEŞTİRİR:
    toplu çizim nesne başına kırpmayı da kaldırır.

KRİTİK AYRIM — GÜVENLİ KAZANÇ:
    Işık ALMAYAN kümeler (unshaded/yayıcı) güvenle birleştirilir.
    Işık ALAN kümeler birleştirilemez varsayılır: bu motor yapılandırmasında
    ışık listesi NESNE başına, dolayısıyla N ayrı nesneyi tek nesneye
    indirmek aydınlatmayı DEĞİŞTİRİR. Ölçüldü (bibo-market tahta karoları):
    çizim 498→404 ama figür/zemin başarısızlığı 5/16 → 16/16.
    Işık alan bir kümeyi birleştirmek isteyen, `figureground.py` ile
    ÖNCE-SONRA ölçmek zorundadır.

Kullanım:
    python3 tools/qa/cizim.py                 # tüm 3B oyunlar
    python3 tools/qa/cizim.py bibo-market     # tek oyun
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

# 2B oyunlar (okey-classic, card-royale, aurora-2048) bu ölçümün dışında:
# `MeshInstance3D` kullanmıyorlar, kümeleme onlarda anlamsız.
#
# ── NIGHT-HUNT DE SAF 2B — AMA LİSTEDE KALIYOR, GEREKÇELİ MUAF OLARAK ────
#
# BULUNDU (2026-10-11): night-hunt bu 3B listesindeydi ve orada ölçüm şöyle
# çıkıyordu: `kadrajdaki yüzey=0 · kamera=YOK · açıklanamayan: 283` — yani
# araç hiçbir şey ölçemediğini KENDİ ÇIKTISINDA söylüyor, sonra hüküm
# olarak **TAMAM** basıyordu. Kusur ailesinin ders kitabı örneği.
#
# Doğrulandı: `grep -rl Camera3D games/night-hunt/` → sıfır sonuç;
# `scenes/Main.tscn` kökü `Node2D`. `MeshInstance3D` yalnız PAYLAŞILAN
# eklenti dosyalarında geçiyor (surface_kit · fx_library · varyant), yani
# dışlanan üç 2B oyunun da sahip olduğu dosyalarda.
#
# Listeden SİLMEK yerine muaf tutuluyor: silinseydi kapsam sessizce
# küçülürdü ve "neden yok?" sorusu çıktıdan cevaplanamazdı. Muafiyet
# greplenebilir: grep -n "CIZIM_MUAF" tools/qa/cizim.py
OYUNLAR = ["bibo-bash", "bibo-dash", "bibo-market", "bibo-tumble", "night-hunt"]

CIZIM_MUAF = {
    "night-hunt": "saf 2B (Camera3D yok, sahne kökü Node2D); çizim kümeleme "
                  "3B yüzeylere dayanır. 283 çizimin tamamı 2B; o eksen "
                  "`perf.py --exp` aile ayrıştırmasıyla ölçülür.",
}


def kosu(oyun: str) -> tuple[list[str], str]:
    proj = REPO / "games" / oyun
    if not proj.is_dir():
        return [], "proje yok"
    gecici = proj / "_qa_cizim.gd"
    shutil.copy(Path(__file__).resolve().parent / "cizim.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-cizim-home-")
    # Telefon profili: masaüstü sayısına bakıp telefon için karar verilemez
    # (perf.gd tuzak 4 — aynı sahne 6150 ve 2217 çağrı verebiliyor).
    env = dict(os.environ, HOME=kum, QA_MOBILE="1", NH_SEED="20260810",
               DASH_SEED="20260810")   # bibo-dash pisti de sabit olmalı — bkz. main.gd
    try:
        r = subprocess.run([str(GODOT), "--path", str(proj), "-s", "res://_qa_cizim.gd"],
                           capture_output=True, text=True, timeout=420, env=env)
    except subprocess.TimeoutExpired:
        return [], "zaman aşımı"
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    cikti = (r.stdout or "") + (r.stderr or "")
    satir = [s.strip() for s in cikti.splitlines() if s.strip().startswith("[CIZIM]")]
    if not satir:
        return [], "çıktı yok"
    if any("GECERSIZ" in s for s in satir):
        return [], next(s for s in satir if "GECERSIZ" in s)
    return satir, ""


def _alan(s: str, ad: str) -> str:
    for p in s.split():
        if p.startswith(ad + "="):
            return p[len(ad) + 1:]
    return ""


def main() -> int:
    hedef = [a for a in sys.argv[1:] if not a.startswith("--")] or OYUNLAR
    print("[cizim] görünür yüzey kümeleri · telefon profili")
    print("        GÜVENLİ kazanç = ışık ALMAYAN kümeler; ışık alanı")
    print("        birleştirmek aydınlatmayı değiştirir (bkz. modül başlığı).")
    kusur = 0
    olculemeyen: list[str] = []
    muaf: list[str] = []
    for oyun in hedef:
        satir, hata = kosu(oyun)
        if hata:
            print(f"\n── {oyun}: ÖLÇÜLEMEDİ — {hata}")
            kusur += 1
            continue
        bas = next((s for s in satir if s.startswith("[CIZIM] motor=")), "")
        son = next((s for s in satir if "guvenli_kazanc=" in s), "")
        motor = _alan(bas, "motor") or "?"
        yuzey = _alan(bas, "yuzey") or "?"
        guvenli = int(_alan(son, "guvenli_kazanc") or 0)
        bed = next((s for s in satir if "golgesiz_yapilabilir=" in s), "")
        bedava = int(_alan(bed, "golgesiz_yapilabilir") or 0)
        disi = _alan(bas, "kadraj_disi") or "0"
        kam = _alan(bas, "kamera") or "?"
        print(f"\n── {oyun}  motor={motor} çağrı · kadrajdaki yüzey={yuzey}"
              f" · kadraj dışı={disi} · kamera={kam}")
        # ── SIFIR YÜZEY / KAMERASIZ SAHNE "TAMAM" DEĞİLDİR ───────────────
        # Araç kümeleme yapamadıysa hüküm veremez. Eskiden bu durumda da
        # TAMAM basıyordu — ölçüm yapılmamış bir koşu, kusursuz bir koşudan
        # ayırt edilemiyordu.
        if yuzey == 0 or kam.upper() in ("YOK", "?"):
            if oyun in CIZIM_MUAF:
                muaf.append(oyun)
                print(f"   ÖLÇÜLMEDİ (muaf) — {CIZIM_MUAF[oyun]}")
            else:
                olculemeyen.append(oyun)
                print("   ÖLÇÜLEMEDİ — kadrajda 3B yüzey yok ya da kamera "
                      "bulunamadı; kümeleme hükmü verilemez.")
            continue
        gol = next((s for s in satir if "golge_cizdiren=" in s), "")
        gc = _alan(gol, "golge_cizdiren") or "?"
        fark = _alan(gol, "fark").rstrip(")") if "fark=" in gol else "?"
        print(f"   gölge çizdiren yüzey: {gc}  ·  yüzey+gölge ile motor arası"
              f" açıklanamayan: {fark}")
        print(f"   gölgesi kapatılabilir (ışık almayan): {bedava} çağrı"
              f"  ·  toplu çizimle güvenli kazanç: {guvenli} çağrı")
        kumeler = [s for s in satir if " kume " in s]
        if not kumeler:
            print("   (3'ten büyük küme yok — kazanç toplu çizimden gelmez)")
            continue
        print(f"   {'adet':>5} {'kazanç':>7} {'ışık':>5} {'gölge':>6}  örnek / ağ")
        for s in kumeler[:12]:
            print(f"   {_alan(s,'adet'):>5} {_alan(s,'kazanc'):>7} "
                  f"{_alan(s,'isik'):>5} {_alan(s,'golge'):>6}  "
                  f"{_alan(s,'ornek')} / {_alan(s,'ag')}")
    parcalar = []
    if kusur:
        parcalar.append(f"{kusur} oyun sondası düştü")
    if olculemeyen:
        parcalar.append(f"{len(olculemeyen)} oyun ÖLÇÜLEMEDİ "
                        f"({' · '.join(olculemeyen)})")
    if muaf:
        parcalar.append(f"{len(muaf)} muaf (gerekçeli)")
    print("\n[cizim] -> " + (" · ".join(parcalar) if parcalar else "TAMAM"))
    return 1 if (kusur or olculemeyen) else 0


if __name__ == "__main__":
    sys.exit(main())
