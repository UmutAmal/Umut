#!/usr/bin/env python3
"""BIBO-TUMBLE EĞLENCE KAPISI — cesaret tahsisi bir karar mı?

`bravado_test.gd` takasın YAPISAL olarak gerçek olduğunu kanıtlıyor: takla
cesaret harcar, cesaret kurtarışı besler. Bu araç takasın ÖNEMLİ olup
olmadığını sorar — night-hunt'ta uzuv çarpanları da vardı, ayrışmıştı, ve
ölçünce karar sahte çıkmıştı.

Üç politika aynı pilot beyniyle (kenarda zıpla + insan tepki gecikmesi) koşar;
değişen tek şey cesaretin nereye gittiğidir:
    koruma   : asla takla, cesaret yalnız kurtarışa
    gosteris : fırsat buldukça takla — kaynak biterse kurtarış yok
    karma    : yalnız cesaret doluyken takla (fazlasını harca, yedeği koru)

★ ÖLÇÜM UYARISI — BU OYUN DETERMİNİSTİK DEĞİL. Aynı politika, aynı tohum, üç
  koşu: düşüş 16/14/7, şov puanı 1149/1219/1224. Kaotik fizik + `time_scale=3`.
  Politikalar arası fark, politika İÇİ gürültüyle aynı büyüklükte olabiliyor;
  bu yüzden her politika TEKRARLI koşulur ve rapor politika içi yayılımı da
  basar. Tek koşu bu oyunda hiçbir şey kanıtlamaz.

Kullanım:
    python3 tools/qa/denge_tb.py            # 3 politika × 3 tekrar
    python3 tools/qa/denge_tb.py --tekrar 5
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

POLITIKALAR = ["koruma", "gosteris", "karma"]
ESIK_YAYILIM = 8.0     # en iyi ile en kötü politika arasındaki şov farkı (%)
ESIK_BASKIN = 1.60     # en iyi / ikinci — bunun üstü baskın strateji
ESIK_BITIS = 0.90      # her politika parkurların bu kadarını bitirebilmeli


def kosu(pol: str) -> dict | None:
    proj = REPO / "games" / "bibo-tumble"
    gecici = proj / "_qa_tb.gd"
    shutil.copy(Path(__file__).resolve().parent / "denge_tb.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-dengetb-home-")
    env = dict(os.environ, HOME=kum, TB_POL=pol)
    try:
        r = subprocess.run([str(GODOT), "--headless", "--path", str(proj),
                            "-s", "res://_qa_tb.gd"],
                           capture_output=True, text=True, timeout=900, env=env)
    except subprocess.TimeoutExpired:
        return None
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    for s in ((r.stdout or "") + (r.stderr or "")).splitlines():
        if s.strip().startswith("[DENGE_TB]"):
            d = {}
            for p in s.split()[1:]:
                if "=" in p:
                    k, v = p.split("=", 1)
                    d[k] = v
            return d
    return None


def main() -> int:
    tekrar = 3
    if "--tekrar" in sys.argv:
        tekrar = int(sys.argv[sys.argv.index("--tekrar") + 1])
    print(f"[denge_tb] {len(POLITIKALAR)} politika × {tekrar} tekrar")
    print("           aynı pilot, aynı hata dizisi — yalnız CESARET tahsisi değişir")
    print("           (bu oyun deterministik değil; tekrar şart)")
    veri: dict[str, list[dict]] = {}
    for pol in POLITIKALAR:
        veri[pol] = []
        for i in range(tekrar):
            d = kosu(pol)
            if d is None:
                print(f"  {pol:>9} #{i + 1}: ÖLÇÜLEMEDİ")
                continue
            veri[pol].append(d)
            print(f"  {pol:>9} #{i + 1}: bitti {d['bitti']}/{d['parkur']}"
                  f" · düşüş {d['dusus']:>3} · takla {d['takla']:>3}"
                  f" · kurtarış {d['kurtaris']:>2} · şov {d['sov']:>5}")

    print("\n  politika    şov(ortanca)   şov aralığı    bitiş   düşüş(ort)")
    ozet: dict[str, float] = {}
    bitis: dict[str, float] = {}
    for pol in POLITIKALAR:
        r = veri[pol]
        if not r:
            continue
        sov = [int(x["sov"]) for x in r]
        ozet[pol] = statistics.median(sov)
        bo = statistics.median(int(x["bitti"]) / max(int(x["parkur"]), 1) for x in r)
        bitis[pol] = bo
        print(f"  {pol:>9}   {ozet[pol]:>10.0f}   {min(sov):>5}–{max(sov):<5}"
              f"  %{bo * 100:>5.0f}   {statistics.median(int(x['dusus']) for x in r):>8.0f}")

    if len(ozet) < 2:
        print("\n[denge_tb] -> ÖLÇÜLEMEDİ")
        return 1
    # POLİTİKA İÇİ GÜRÜLTÜ, POLİTİKALAR ARASI FARKLA KIYASLANIR. Fark gürültüden
    # küçükse "politikalar ayrışıyor" denemez — bu oyunda tam olarak o riskli.
    gurultu = max((max(int(x["sov"]) for x in veri[p]) - min(int(x["sov"]) for x in veri[p]))
                  for p in ozet)
    sirali = sorted(ozet.items(), key=lambda kv: kv[1], reverse=True)
    fark = sirali[0][1] - sirali[-1][1]
    yayilim = 100.0 * fark / max(sirali[0][1], 1e-9)
    baskinlik = sirali[0][1] / max(sirali[1][1], 1e-9)
    print(f"\n  politika içi gürültü (en geniş): {gurultu} puan")
    print(f"  politikalar arası fark         : {fark:.0f} puan (%{yayilim:.1f})")
    print(f"  baskınlık                      : {baskinlik:.2f}×  ({sirali[0][0]} / {sirali[1][0]})")

    kusur = []
    if fark <= gurultu:
        kusur.append(f"politikalar arası fark ({fark:.0f}) politika içi gürültüden"
                     f" ({gurultu}) BÜYÜK DEĞİL — ayrışma kanıtlanamıyor,"
                     " tekrar sayısını artır ya da karar gerçekten yok")
    if yayilim < ESIK_YAYILIM:
        kusur.append(f"yayılım %{yayilim:.1f} < %{ESIK_YAYILIM:.0f} — cesaret tahsisi sonucu değiştirmiyor")
    if baskinlik > ESIK_BASKIN:
        kusur.append(f"baskınlık {baskinlik:.2f}× > {ESIK_BASKIN:.2f}× — '{sirali[0][0]}' baskın strateji")
    for pol, bo in bitis.items():
        if bo < ESIK_BITIS:
            kusur.append(f"'{pol}' parkurların yalnız %{bo * 100:.0f}'ini bitiriyor"
                         " — politika değil, oynanamaz")
    for k in kusur:
        print(f"  ✗ {k}")
    if not kusur:
        print("  ✓ politikalar gürültünün üstünde ayrışıyor ve hiçbiri baskın değil")
    print("\n[denge_tb] -> " + ("PASS" if not kusur else "FAIL"))
    return 1 if kusur else 0


if __name__ == "__main__":
    sys.exit(main())
