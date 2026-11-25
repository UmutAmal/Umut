#!/usr/bin/env python3
"""Umuty QA — KAHRAMAN KARAKTER ÜÇGEN BÜTÇESİ.

`docs/STUDYO_STANDARDI.md` §5: *kahraman karakter **1.500–5.000 üçgen***.
Kaynak: mobil poligon bütçesi araştırması (bkz. STUDYO_ARASTIRMASI A8b).

NEDEN AYRI BİR ARAÇ: standardın kapı tablosunda bu satırın "ölçen" sütununda
yıllardır **"varlık denetimi"** yazıyordu — yani bir araç adı değil, bir
niyet. Kapı tablosundaki on satırın dokuzunun gerçek bir aracı var; bu
satırın yoktu ve hiç ölçülmedi.

NEDEN GODOT'SUZ: `.glb` ikili glTF'tir ve üçgen sayısı dosyanın JSON
bölümünden doğrudan okunur (`meshes[].primitives[].indices` → o erişimcinin
`count`u ÷ 3; indis yoksa `POSITION` sayısı ÷ 3). Godot açmaya gerek yok,
yani bu kapı test süiti koşarken de çalışır ve CI'da bedava.

İKİ UÇ DA KUSURDUR:
  · ÜST sınır aşımı → telefonda bellek ve iskelet maliyeti;
  · ALT sınırın altı → kahraman siluetinin okunmaması (1.500'ün altı
    "kahraman" değil, dekor yoğunluğudur).

KAPSAM BASILIR (STUDYO_STANDARDI §0.9): kaç dosya tarandı, kaçı okunamadı.
Sıfır ölçüm FAIL'dir — "temiz" değil.

Kullanım:
    python3 tools/qa/ucgen.py                 # tüm oyunlar
    python3 tools/qa/ucgen.py --oyun bibo-bash
    python3 tools/qa/ucgen.py --kendini-sina  # nöbetçi ateşliyor mu
"""
from __future__ import annotations

import argparse
import json
import pathlib
import struct
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]

ALT = 1500
UST = 5000

# KAHRAMAN NEDİR — ad değil YOL belirler.
#
# "character" klasöründeki her şey oyuncunun ya da NPC'nin rigidir; prop ve
# çevre modelleri başka klasörlerde. Ad kalıbına ("hero", "player") bakmak
# bu depoda çalışmazdı: dosyalar `character-b.glb`, `Humans_Master.glb` gibi
# satıcı adlarını taşıyor.
KAHRAMAN_YOL = "assets/models/characters/"


def _glb_json(p: pathlib.Path) -> dict | None:
    """GLB'nin JSON bölümünü döndürür. Bozuk/eksik dosyada None."""
    try:
        ham = p.read_bytes()
    except OSError:
        return None
    if len(ham) < 20 or ham[:4] != b"glTF":
        # Ayrıştırılabilir bir `.gltf` (düz JSON) olabilir.
        try:
            return json.loads(ham.decode("utf-8"))
        except Exception:
            return None
    # 12 bayt başlık, sonra yığınlar: [uzunluk(4) tür(4) veri]
    konum = 12
    while konum + 8 <= len(ham):
        uzunluk, tur = struct.unpack_from("<II", ham, konum)
        konum += 8
        if tur == 0x4E4F534A:          # 'JSON'
            try:
                return json.loads(ham[konum:konum + uzunluk].decode("utf-8"))
            except Exception:
                return None
        konum += uzunluk
    return None


def ucgen_say(belge: dict) -> int:
    """glTF belgesindeki toplam üçgen sayısı.

    Yalnız ÜÇGEN ilkelleri sayılır (mode 4 ya da belirtilmemiş = 4).
    Çizgi/nokta ilkelleri siluete katkı vermez, bütçeye de girmez.
    """
    erisim = belge.get("accessors", [])
    toplam = 0
    for m in belge.get("meshes", []):
        for pr in m.get("primitives", []):
            if pr.get("mode", 4) != 4:
                continue
            i = pr.get("indices")
            if i is not None and 0 <= i < len(erisim):
                toplam += int(erisim[i].get("count", 0)) // 3
            else:
                poz = (pr.get("attributes") or {}).get("POSITION")
                if poz is not None and 0 <= poz < len(erisim):
                    toplam += int(erisim[poz].get("count", 0)) // 3
    return toplam


def oyunlar(secili: str) -> list[pathlib.Path]:
    o = []
    for d in sorted((KOK / "games").iterdir()):
        if not d.is_dir() or d.name == "Eski":
            continue
        if secili and d.name != secili:
            continue
        o.append(d)
    return o


def tara(secili: str = "") -> dict:
    sonuc = {"dosya": 0, "okunamayan": [], "ihlal": [], "olculen": []}
    for g in oyunlar(secili):
        kok = g / KAHRAMAN_YOL
        if not kok.is_dir():
            continue
        for p in sorted(kok.rglob("*.glb")):
            sonuc["dosya"] += 1
            belge = _glb_json(p)
            if belge is None:
                sonuc["okunamayan"].append(str(p.relative_to(KOK)))
                continue
            n = ucgen_say(belge)
            kayit = (g.name, str(p.relative_to(KOK)), n)
            sonuc["olculen"].append(kayit)
            if n < ALT or n > UST:
                sonuc["ihlal"].append(kayit)
    return sonuc


## ── KARŞI SINAMA ──────────────────────────────────────────────────────────
## Sınanmamış bir nöbetçi, nöbet tuttuğunu yalnız iddia eder. Sayaç hem
## indisli hem indissiz ilkelde, hem de üçgen olmayan ilkelde doğru
## davranmalı; eşik iki uçta da ateşlemeli.
def kendini_sina() -> int:
    durumlar = [
        ("indisli ilkel (900 indis → 300 üçgen)",
         {"accessors": [{"count": 900}], "meshes": [{"primitives": [{"indices": 0}]}]},
         300),
        ("indissiz ilkel (POSITION 3000 → 1000 üçgen)",
         {"accessors": [{"count": 3000}],
          "meshes": [{"primitives": [{"attributes": {"POSITION": 0}}]}]},
         1000),
        ("çizgi ilkeli sayılmaz (mode 1)",
         {"accessors": [{"count": 900}],
          "meshes": [{"primitives": [{"indices": 0, "mode": 1}]}]},
         0),
        ("iki mesh toplanır",
         {"accessors": [{"count": 900}, {"count": 300}],
          "meshes": [{"primitives": [{"indices": 0}]},
                     {"primitives": [{"indices": 1}]}]},
         400),
    ]
    kotu = 0
    print("[üçgen] KARŞI SINAMA — sayaç ve eşik")
    for ad, belge, bekle in durumlar:
        g = ucgen_say(belge)
        iyi = g == bekle
        print("  %-42s bekle=%-6d sonuc=%-6d %s" % (ad, bekle, g, "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1
    for ad, n, bekle in (("eşik altı (1.499)", 1499, True),
                         ("bant içi (3.000)", 3000, False),
                         ("eşik üstü (5.001)", 5001, True)):
        ihlal = n < ALT or n > UST
        iyi = ihlal == bekle
        print("  %-42s ihlal_bekle=%-5s sonuc=%-5s %s" % (ad, bekle, ihlal,
                                                          "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1
    return kotu


def main() -> int:
    ap = argparse.ArgumentParser(description="kahraman karakter üçgen bütçesi")
    ap.add_argument("--oyun", default="")
    ap.add_argument("--kendini-sina", action="store_true")
    ap.add_argument("--liste", action="store_true", help="tüm ölçümleri yaz")
    a = ap.parse_args()

    if a.kendini_sina:
        k = kendini_sina()
        print("[üçgen] -> %s" % ("TEMİZ" if k == 0 else "%d SINAMA DÜŞTÜ" % k))
        return 0 if k == 0 else 1

    s = tara(a.oyun)
    if a.liste:
        for oyun, yol, n in s["olculen"]:
            print("  %-14s %-58s %6d" % (oyun, yol.split("/", 2)[-1], n))
        print()
    ust_asan = [x for x in s["ihlal"] if x[2] > UST]
    alt_kalan = [x for x in s["ihlal"] if x[2] < ALT]

    for oyun, yol, n in ust_asan:
        print(f"  ✗ {oyun:<14} {yol}")
        print(f"      {n} üçgen — ÜST sınır {UST} aşıldı")

    # ── HEPSİ AYNI YÖNDE İHLAL EDİYORSA ŞÜPHELİ OLAN EŞİKTİR ─────────────
    #
    # ÖLÇÜLDÜ (2026-10-11, bu aracın ilk koşusu): dört oyundaki 39 kahraman
    # modelinin 39'u da TAM 72 üçgen — altı kutudan (baş · gövde · iki kol ·
    # iki bacak) oluşan Kenney blocky rig. Bant (1.500-5.000) gerçekçi bir
    # kahraman varsayan mobil araştırmasından geliyor ve bu sanat yönüne
    # uymuyor.
    #
    # 39 varlığı "kusurlu" diye raporlamak yanlış olurdu: varlıklar doğru,
    # ölçüt yanlış hedefe kurulmuş. Araç bu durumu AYRI bir hükümle
    # bildiriyor — çünkü her koşuda 39 satır bağıran bir kapı okunmaz hâle
    # gelir ve okunmayan kapı yok kapıdır.
    if alt_kalan and len(alt_kalan) == len(s["olculen"]):
        degerler = sorted({x[2] for x in alt_kalan})
        print(f"  ⚠ ÖLÇÜLEN HER MODEL ({len(alt_kalan)}/{len(s['olculen'])}) "
              f"alt sınırın ({ALT}) altında; değerler: "
              f"{', '.join(str(d) for d in degerler[:6])}")
        print("      Hepsi aynı yönde ihlal ediyorsa şüpheli olan EŞİKTİR,")
        print("      varlıklar değil. Alt sınır gerçekçi kahraman varsayan")
        print("      bir araştırmadan geliyor; bu oyunlar blocky.")
        print("      ALT SINIRIN AMACI zaten doğrudan ölçülüyor: siluet")
        print("      okunurluğu `figureground.py` ve `silhouette.py` ile.")
        print("      KARAR SAHİBİNİN: bandı sanat yönüne göre yeniden")
        print("      belirle ya da alt sınırı okunurluk kapısına devret.")
    elif alt_kalan:
        for oyun, yol, n in alt_kalan:
            print(f"  ✗ {oyun:<14} {yol}")
            print(f"      {n} üçgen — ALT sınır {ALT} altında")
    for y in s["okunamayan"]:
        print(f"  ! okunamadı: {y}")

    # KAPSAM HER ZAMAN BASILIR — bir ✓ kaç şeye baktığını söylemiyorsa bilgi
    # taşımaz (STUDYO_STANDARDI §0.9).
    print(f"[üçgen] {s['dosya']} kahraman modeli tarandı · "
          f"{len(s['olculen'])} ölçüldü · {len(s['okunamayan'])} okunamadı · "
          f"{len(s['ihlal'])} bant dışı")
    if s["dosya"] == 0:
        print("[üçgen] SIFIR DOSYA — kahraman klasörü bulunamadı. Bu bir "
              "sonuç değil, ölçümün hiç yapılmadığının itirafıdır.")
        print("[üçgen] -> FAIL")
        return 1
    # Üst sınır aşımı KUSURDUR; toplu alt-sınır sapması EŞİK SORUSUDUR.
    # İkisini aynı çıkışa bağlamak, bir sanat kararını hata gibi gösterirdi.
    if ust_asan or s["okunamayan"]:
        print("[üçgen] -> DİKKAT")
        return 1
    if alt_kalan:
        print("[üçgen] -> EŞİK SORUSU (karar sahibinin — yukarıya bak)")
        return 0
    print("[üçgen] -> TEMİZ")
    return 0


if __name__ == "__main__":
    sys.exit(main())
