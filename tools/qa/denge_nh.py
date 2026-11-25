#!/usr/bin/env python3
"""NIGHT-HUNT EĞLENCE KAPISI — nişan politikası yayılımı.

`games/night-hunt/tests/balance_test.gd` adına rağmen dengeyi ölçmüyor: dört
ölçütü de fizik doğruluğu (ayakta mı, kafa dik mi, yürüyor mu, gömülü mü).
Bu araç stüdyo standardı §2.3b'nin sorusunu soruyor: **birkaç makul politika
farklı sonuç veriyor mu?** Vermiyorsa oyuncunun seçimi sonucu değiştirmiyor.

night-hunt'ın rakipten üstünlük iddiası (`DESIGN.md`) tam buraya dayanıyor:
uzuv hasarı nişan almayı KARAR haline getirecek. Çarpanlar ayrışmış
(kafa 3,0 · gövde 1,0 · bacak 0,7 · kol 0,6) ama ayrışmış sayı otomatik olarak
karar üretmez.

İKİ AYRI KUSUR ARANIR:
  · YAYILIM YOK  → politikalar aynı sonucu veriyor, karar dekor.
  · BASKIN STRATEJİ → bir politika her ölçütte açık ara önde; o zaman da karar
    yok, çünkü doğru cevap hep aynı. "İlginç karar" ikisinin ARASINDADIR.

Kullanım:
    python3 tools/qa/denge_nh.py              # 4 politika × 3 tohum
    python3 tools/qa/denge_nh.py --tohum 5    # daha çok tohum
"""
from __future__ import annotations

import os
import shutil
import statistics
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402

POLITIKALAR = ["kafa", "govde", "kol", "bacak", "karma"]
TOHUMLAR = ["20260730", "20260801", "20260915", "20261103", "20261207"]

# Yayılım eşiği: en iyi ve en kötü politikanın dalga ortancası arasındaki fark,
# en iyinin yüzdesi olarak. 0 = politikalar ayırt edilemiyor.
ESIK_YAYILIM = 20.0
# Baskınlık eşiği: bir politika ikinciyi bu orandan fazla geçiyorsa, seçim
# "hangisi" değil "neden başkası" sorusuna döner.
ESIK_BASKIN = 2.0
# KİLİTLENME: hiç ölmeden tavana çarpıp en iyinin bu oranından az dalgada
# kalan politika, "hayatta kalma stratejisi" değil OYUNU DURDURMA yoludur.
#
# Bu ölçüt sonradan eklendi, çünkü geçit onsuz YANLIŞ YEŞİL verdi: bacak
# topallatması güçlendirilince `bacak` 3/3 hiç ölmedi ve baskınlık 2,17 →
# 1,44'e indi, geçit PASS dedi. Ama bacak dalga 2'de 8 öldürmeyle takılmıştı
# — oyuncu ölümsüz ama ilerleyemiyor. Yayılım ve baskınlık sağlıklı görünürken
# oyun bozulabiliyor; üçüncü ölçüt bunun içindir.
ESIK_KILIT = 0.5


def kosu(pol: str, tohum: str) -> dict | None:
    proj = REPO / "games" / "night-hunt"
    gecici = proj / "_qa_denge_nh.gd"
    shutil.copy(Path(__file__).resolve().parent / "denge_nh.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-dengenh-home-")
    env = dict(os.environ, HOME=kum, NH_QA_AIM="1", NH_SEED=tohum, NH_POL=pol)
    try:
        r = subprocess.run([str(GODOT), "--headless", "--path", str(proj),
                            "-s", "res://_qa_denge_nh.gd"],
                           capture_output=True, text=True, timeout=900, env=env)
    except subprocess.TimeoutExpired:
        return None
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    for s in ((r.stdout or "") + (r.stderr or "")).splitlines():
        if s.strip().startswith("[DENGE_NH]"):
            d = {}
            for p in s.split()[1:]:
                if "=" in p:
                    k, v = p.split("=", 1)
                    d[k] = v
            return d
    return None


def main() -> int:
    tn = 3
    if "--tohum" in sys.argv:
        tn = int(sys.argv[sys.argv.index("--tohum") + 1])
    tohumlar = TOHUMLAR[:tn]
    print(f"[denge_nh] {len(POLITIKALAR)} politika × {len(tohumlar)} tohum")
    print("           aynı hareket kuralı, yalnız NİŞAN değişiyor")
    sonuc: dict[str, list[dict]] = {}
    for pol in POLITIKALAR:
        sonuc[pol] = []
        for t in tohumlar:
            d = kosu(pol, t)
            if d is None:
                print(f"  {pol:>6} · {t}: ÖLÇÜLEMEDİ")
                continue
            sonuc[pol].append(d)
            print(f"  {pol:>6} · {t}: dalga {d['dalga']:>3} · öldürme {d['oldurme']:>4}"
                  f" · skor {d['skor']:>6} · kare {d['kare']:>6}"
                  + ("  (tavana çarptı — ÖLMEDİ)" if d.get("tavan") == "evet" else ""))

    print("\n  politika   dalga(ort)  öldürme(ort)  ölmeden biten")
    ozet = {}
    kilit: dict[str, tuple[int, int]] = {}
    for pol in POLITIKALAR:
        r = sonuc[pol]
        if not r:
            continue
        dalga = statistics.median(int(x["dalga"]) for x in r)
        old = statistics.median(int(x["oldurme"]) for x in r)
        tavan = sum(1 for x in r if x.get("tavan") == "evet")
        ozet[pol] = dalga
        kilit[pol] = (tavan, len(r))
        print(f"  {pol:>8}   {dalga:>9.1f}  {old:>12.1f}  {tavan:>13}/{len(r)}")

    if len(ozet) < 2:
        print("\n[denge_nh] -> ÖLÇÜLEMEDİ")
        return 1
    sirali = sorted(ozet.items(), key=lambda kv: kv[1], reverse=True)
    en_iyi, en_kotu = sirali[0], sirali[-1]
    yayilim = 100.0 * (en_iyi[1] - en_kotu[1]) / max(en_iyi[1], 1e-9)
    baskinlik = en_iyi[1] / max(sirali[1][1], 1e-9)
    print(f"\n  yayılım   : %{yayilim:.0f}  (en iyi {en_iyi[0]} {en_iyi[1]:.1f}"
          f" · en kötü {en_kotu[0]} {en_kotu[1]:.1f})")
    print(f"  baskınlık : {baskinlik:.2f}×  ({en_iyi[0]} / {sirali[1][0]})")

    kusur = []
    if yayilim < ESIK_YAYILIM:
        kusur.append(f"yayılım %{yayilim:.0f} < %{ESIK_YAYILIM:.0f}"
                     " — politikalar ayırt edilemiyor, nişan bir karar değil")
    if baskinlik > ESIK_BASKIN:
        kusur.append(f"baskınlık {baskinlik:.2f}× > {ESIK_BASKIN:.2f}×"
                     f" — '{en_iyi[0]}' baskın strateji, doğru cevap hep aynı")
    # KOŞU BAŞINA bakılır, politika ortancasına değil. Tek bir tohumda bile
    # "hiç ölmeden ilerlemeden takılmak" oyunu durdurabilmek demektir; ortanca
    # onu yutar. İlk sürüm politika düzeyinde bakıyordu ve bacak politikasının
    # 3 koşudan 1'inde dalga 2'de takıldığını GÖRMEDİ.
    for pol in POLITIKALAR:
        for x in sonuc.get(pol, []):
            if x.get("tavan") == "evet" and int(x["dalga"]) < en_iyi[1] * ESIK_KILIT:
                kusur.append(f"'{pol}' tohum {x['tohum']}: hiç ÖLMEDEN dalga"
                             f" {x['dalga']}'de takıldı (en iyi ortanca"
                             f" {en_iyi[1]:.0f}) — oyunu süresiz durduruyor")
    for k in kusur:
        print(f"  ✗ {k}")
    if not kusur:
        print("  ✓ politikalar ayrışıyor ve hiçbiri baskın değil")
    print("\n[denge_nh] -> " + ("PASS" if not kusur else "FAIL"))
    return 1 if kusur else 0


if __name__ == "__main__":
    sys.exit(main())
