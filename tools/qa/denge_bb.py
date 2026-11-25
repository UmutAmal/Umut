#!/usr/bin/env python3
"""BIBO-BASH EĞLENCE KAPISI — hedef seçimi bir karar mı?

Dört politika aynı gövdeyle koşar (joystick'i hedefe çevir, menzile girince
yumruk); değişen tek şey HANGİ hedefin seçildiğidir:

    yakin   : en yakın hedef — zincir hiç kopmasın
    degerli : yakın çevredeki (14 m) en değerli hedef
    kombo   : zincir yaşıyorsa en yakın, ölüyse yakın çevrenin en değerlisi
    hava    : ★ KONTROL — hiç hareket etme, yerinde dur ve yumruk at

★ `hava` SIFIR HİPOTEZİDİR. Sağlıklı bir oyunda oynamayan bir politika
  oynayanla yarışamamalıdır. İlk ölçümde tam tersi çıktı: yerinde duran bot
  1.014.333, düzgün oynayan 1.050.025 puan aldı — **%96,6**. Skor oyunu değil
  düğmeye basmayı ölçüyordu. Kontrol politikası olmasaydı bu görülmezdi;
  üç "gerçek" politika birbirine yakın çıkar, kapı yeşil yanardı.

GEÇME ÖLÇÜTLERİ (stüdyo standardı §2.3c):
  · yayılım      — politikalar farklı sonuç veriyor mu
  · baskınlık    — bir politika ötekileri eziyor mu
  · KONTROL      — `hava` görevi bitiremiyor VE en iyinin belirgin altında
  · gürültü      — politikalar arası fark, politika içi gürültüden büyük mü

Kullanım:
    python3 tools/qa/denge_bb.py               # 4 politika × 2 tekrar
    python3 tools/qa/denge_bb.py --tekrar 3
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

POLITIKALAR = ["yakin", "degerli", "kombo", "hava"]
GERCEK = ["yakin", "degerli", "kombo"]       # kontrol dışındakiler
ESIK_YAYILIM = 15.0
ESIK_BASKIN = 2.50
ESIK_KONTROL = 0.75    # `hava` en iyinin bu oranını geçerse skor oyunu ölçmüyor


def kosu(pol: str) -> dict | None:
    proj = REPO / "games" / "bibo-bash"
    gecici = proj / "_qa_bb.gd"
    shutil.copy(Path(__file__).resolve().parent / "denge_bb.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-dengebb-home-")
    env = dict(os.environ, HOME=kum, BB_POL=pol)
    try:
        r = subprocess.run([str(GODOT), "--headless", "--path", str(proj),
                            "-s", "res://_qa_bb.gd"],
                           capture_output=True, text=True, timeout=600, env=env)
    except subprocess.TimeoutExpired:
        return None
    finally:
        gecici.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    for s in ((r.stdout or "") + (r.stderr or "")).splitlines():
        if s.strip().startswith("[DENGE_BB]"):
            d = {}
            for p in s.split()[1:]:
                if "=" in p:
                    k, v = p.split("=", 1)
                    d[k] = v
            return d
    return None


def main() -> int:
    tekrar = 2
    if "--tekrar" in sys.argv:
        tekrar = int(sys.argv[sys.argv.index("--tekrar") + 1])
    print(f"[denge_bb] {len(POLITIKALAR)} politika × {tekrar} tekrar")
    print("           'hava' bir politika değil KONTROLDÜR — oynamayan bot")
    veri: dict[str, list[dict]] = {}
    for pol in POLITIKALAR:
        veri[pol] = []
        for i in range(tekrar):
            d = kosu(pol)
            if d is None:
                print(f"  {pol:>8} #{i + 1}: ÖLÇÜLEMEDİ")
                continue
            veri[pol].append(d)
            print(f"  {pol:>8} #{i + 1}: skor {int(d['skor']):>7}"
                  f" · kırık {d['kirik']:>3} · bop {d['bop']:>3}"
                  f" · yumruk {d['vurus']:>3} · görev {d['ilerleme']}")

    ozet: dict[str, float] = {}
    print("\n  politika   skor(ortanca)   aralık            görev")
    for pol in POLITIKALAR:
        r = veri[pol]
        if not r:
            continue
        sk = [int(x["skor"]) for x in r]
        ozet[pol] = statistics.median(sk)
        print(f"  {pol:>8}   {ozet[pol]:>12.0f}   {min(sk):>7}–{max(sk):<7}"
              f"  {r[-1]['ilerleme']}")

    gercek = {k: v for k, v in ozet.items() if k in GERCEK}
    if len(gercek) < 2:
        print("\n[denge_bb] -> ÖLÇÜLEMEDİ")
        return 1
    gurultu = max((max(int(x["skor"]) for x in veri[p]) - min(int(x["skor"]) for x in veri[p]))
                  for p in ozet if veri[p])
    sirali = sorted(gercek.items(), key=lambda kv: kv[1], reverse=True)
    fark = sirali[0][1] - sirali[-1][1]
    yayilim = 100.0 * fark / max(sirali[0][1], 1e-9)
    baskinlik = sirali[0][1] / max(sirali[1][1], 1e-9)
    # ── KONTROL ÖLÇÜLEMEDİYSE GEÇMEZ, DÜŞER ──────────────────────────────
    #
    # BULUNDU (2026-10-11, araç körlük taraması — DOĞRULANDI): burada
    # `ozet.get("hava", 0.0)` yazıyordu. 'hava' (oynamayan bot) politikası
    # ölçülemezse — zaman aşımı, çökme, menüde kalma — sözlükte hiç
    # bulunmaz, varsayılan 0.0 döner, `kontrol` 0 çıkar, eşiğin ALTINDA
    # kalır ve araç "✓ oynamayan bot geride kalıyor · PASS" basar.
    #
    # Yani aracın TEK VARLIK SEBEBİ olan kontrol ölçütü, yokluğunda
    # sessizce geçiyordu. Sıfır ölçüm bulgudur (STUDYO_STANDARDI §0.9).
    # KARŞI SINAMA KANCASI: kontrol politikasını bilerek düşürür. Nöbetçi
    # ateşlemiyorsa bu satır olmadan anlaşılmazdı — ve sınanmamış nöbetçi,
    # nöbet tuttuğunu yalnız iddia eder.
    #     QA_EKSIK_KONTROL=1 python3 tools/qa/denge_bb.py
    if os.environ.get("QA_EKSIK_KONTROL"):
        ozet.pop("hava", None)
    kontrol_olculdu = "hava" in ozet
    kontrol = ozet.get("hava", 0.0) / max(sirali[0][1], 1e-9)
    print(f"\n  politika içi gürültü : {gurultu:.0f} puan")
    print(f"  politikalar arası fark: {fark:.0f} puan (%{yayilim:.1f})")
    print(f"  baskınlık            : {baskinlik:.2f}×  ({sirali[0][0]} / {sirali[1][0]})")
    print("  KONTROL ('hava')     : " + (f"en iyinin %{kontrol * 100:.0f}'i"
          if kontrol_olculdu else "ÖLÇÜLEMEDİ"))

    kusur = []
    if not kontrol_olculdu:
        kusur.append("KONTROL politikası ('hava') HİÇ ÖLÇÜLEMEDİ — bu bir "
                     "sonuç değil, ölçümün yapılmadığının itirafıdır; "
                     "kontrol ölçütü hakkında hüküm verilemez")
    if fark <= gurultu:
        kusur.append(f"fark ({fark:.0f}) politika içi gürültüden ({gurultu:.0f}) büyük değil")
    if yayilim < ESIK_YAYILIM:
        kusur.append(f"yayılım %{yayilim:.1f} < %{ESIK_YAYILIM:.0f} — hedef seçimi sonucu değiştirmiyor")
    if baskinlik > ESIK_BASKIN:
        kusur.append(f"baskınlık {baskinlik:.2f}× > {ESIK_BASKIN:.2f}× — '{sirali[0][0]}' baskın strateji")
    if kontrol_olculdu and kontrol > ESIK_KONTROL:
        kusur.append(f"KONTROL: oynamayan bot en iyinin %{kontrol * 100:.0f}'ini alıyor"
                     f" (sınır %{ESIK_KONTROL * 100:.0f}) — skor oyunu değil düğmeye basmayı ölçüyor")
    for x in veri.get("hava", []):
        ilk = str(x["ilerleme"]).split("/")[0]
        if ilk != "0":
            kusur.append(f"KONTROL görevde ilerledi ({x['ilerleme']}) — kontrol geçersiz")
    for k in kusur:
        print(f"  ✗ {k}")
    if not kusur:
        print("  ✓ hedef seçimi sonucu değiştiriyor, baskın strateji yok,"
              " oynamayan bot geride kalıyor")
    print("\n[denge_bb] -> " + ("PASS" if not kusur else "FAIL"))
    return 1 if kusur else 0


if __name__ == "__main__":
    sys.exit(main())
