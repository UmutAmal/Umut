#!/usr/bin/env python3
"""EKRAN METNİ TABANI — piksel kapısının GÖREMEDİĞİ yazı değişimi.

NEDEN VAR — ÖLÇÜLMÜŞ BOŞLUK (2026-11-21)
========================================
payanda HUD'unda "DENGE 74%" → "DENGE —" düzeltmesi yapıldı: KAT 0'da,
yani hiç kat yokken, gösterge %74 denge bildiriyordu. Görsel regresyon
kapısının ölçtüğü fark **RMSE 0,0075**; sahne eşiği 0,0100. Kapı
değişikliği GÜRÜLTÜ saydı.

Eşiği düşürmek yanlış çözüm olurdu — 73 taban oynak hâle gelir ve kapı
okunmaz. Yazı pikselden ayrı ölçülünce gürültü sorunu yok oluyor.

İKİ DENETİM
===========
1. **METİN LİSTESİ (Türkçe)** — ekrandaki tüm görünür yazılar, ağaç
   sırasıyla, tabana karşı. Rakamlar `#` ile normallenir (skor/süre/tarih
   her koşuda değişir), yapı değişimi yine görünür.
2. **HAM BİÇİM BELİRTECİ (beş dil)** — ekranda `%d`/`%s` görünüyorsa
   biçimlendirme çökmüştür. `bicim.py` DİZELERİ denetler; bu araç SONUCU.
   Fark önemli: depo bu kusuru bir kez görsel referansa kaydetti
   (`umuty-ceviri-belirteci`) ve dize kapısı o sırada YEŞİLDİ.

Kullanım:
    python3 tools/qa/metin.py                 # hepsi, karşılaştır
    python3 tools/qa/metin.py payanda         # tek oyun
    python3 tools/qa/metin.py --record        # tabanları yaz
    python3 tools/qa/metin.py --kendini-sina  # ölçümün kendi sınavı
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402
from ekranlar import ekranlar  # noqa: E402
from lock import KosuCakismasi, tek_kosu  # noqa: E402

TABAN = REPO / "docs/qa/baselines/_metin"

## ⚠ OYUN LİSTESİ TÜRETİLİR, ELLE TUTULMAZ. Bu depoda elle tutulan kapsam
## sözlükleri defalarca eskidi (`tools/qa/kapsam.py` künyesinde beş örnek).
def oyunlar() -> list[str]:
    return [p.name for p in sorted((REPO / "games").iterdir())
            if (p / "project.godot").exists()]


## Rakam DİZİLERİNİ tek bir `#`e indirger.
## ⚠ TEK RAKAMI DEĞİL DİZİYİ. İlk sürüm `\d` yazıyordu ve "KAT 5" → "KAT #"
## olurken "KAT 41" → "KAT ##" oluyordu: basamak sayısı değişince kapı
## sahte kırmızı veriyordu. Kendi öz sınavım yakaladı (2. denetim).
## "KAT 5 · ALAN 4.7" ve "KAT 41 · ALAN 51.8" → ikisi de "KAT # · ALAN #.#"
_RAKAM = re.compile(r"\d+")


def normal(s: str) -> str:
    return _RAKAM.sub("#", s)


def kosu(oyun: str, ekran: str = "") -> dict:
    proj = REPO / "games" / oyun
    gecici = proj / "_qa_metin.gd"
    shutil.copy(Path(__file__).resolve().parent / "metin.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-metin-home-")
    js = Path(tempfile.mkdtemp(prefix="umuty-metin-out-")) / "m.json"
    env = dict(os.environ, HOME=kum, QA_METIN=str(js), QA_MOBILE="1",
               QA_EKRAN=ekran, QA_GUN="2026-01-01")
    try:
        subprocess.run(["perl", "-e", "alarm 240; exec @ARGV", "--",
                        str(GODOT), "--path", str(proj),
                        "-s", "res://_qa_metin.gd"],
                       capture_output=True, text=True, timeout=300, env=env)
    except subprocess.TimeoutExpired:
        return {"hata": "SONDA ZAMAN AŞIMI"}
    finally:
        gecici.unlink(missing_ok=True)
        Path(str(gecici) + ".uid").unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    if not js.exists():
        return {"hata": "SONDA ÇALIŞMADI — sahne açılmamış olabilir"}
    return json.loads(js.read_text())


def taban_yolu(oyun: str, ekran: str) -> Path:
    return TABAN / ("%s__%s.json" % (oyun, ekran or "ana"))


def fark(eski: list[str], yeni: list[str]) -> list[str]:
    """Normalleştirilmiş listeler arasındaki fark — eklenen/çıkan satırlar."""
    import difflib
    out: list[str] = []
    for s in difflib.unified_diff([normal(x) for x in eski],
                                  [normal(x) for x in yeni],
                                  lineterm="", n=0):
        if s.startswith(("---", "+++", "@@")):
            continue
        out.append(s)
    return out


# ── ÖLÇÜMÜN KENDİ SINAVI ───────────────────────────────────────────────────
## ⚠ TEK YÖNLÜ GEÇEN ÖLÇÜM YARGI DEĞİLDİR (`umuty-karsit-test-kapisi`).
def kendini_sina() -> int:
    hata: list[str] = []
    # (1) AYNI liste → fark YOK.
    if fark(["KAT 0", "DENGE —"], ["KAT 0", "DENGE —"]):
        hata.append("aynı listede fark bildirildi")
    # (2) RAKAM değişimi → fark YOK (normalleştirme çalışıyor).
    if fark(["KAT 5 · ALAN 4.7"], ["KAT 41 · ALAN 51.8"]):
        hata.append("rakam değişimi fark sayıldı — normalleştirme bozuk")
    # (3) YAPI değişimi → fark VAR. Bu tam olarak piksel kapısının
    #     kaçırdığı değişiklik (RMSE 0,0075 < 0,0100).
    if not fark(["DENGE 74%"], ["DENGE —"]):
        hata.append("'DENGE 74%' → 'DENGE —' YAKALANMADI — aracın tek işi bu")
    # (4) SATIR KAYBI → fark VAR. Bir etiketin hiç çizilmemesi en sessiz
    #     kusur biçimi.
    if not fark(["KAT 0", "ALAN 0.0", "DENGE —"], ["KAT 0", "DENGE —"]):
        hata.append("kaybolan satır yakalanmadı")
    # (5) NORMALLEŞTİRME HAM BELİRTECİ YUTMAMALI. "%d" rakam içermez;
    #     yutulursa "Skor: %d" ile "Skor: 42" aynı görünür ve kapının en
    #     önemli bulgusu (ekranda ham belirteç) kaybolur.
    if normal("Skor: %d") != "Skor: %d":
        hata.append("normalleştirme ham belirteci bozdu: %r"
                    % normal("Skor: %d"))
    if normal("Skor: %d") == normal("Skor: 42"):
        hata.append("ham belirteç ile biçimlenmiş sayı aynı görünüyor")
    for h in hata:
        print("  ✗ " + h)
    print("[metin] kendini-sına -> "
          + ("DÜŞTÜ" if hata else "GEÇTİ (5 denetim, iki yönlü)"))
    return 1 if hata else 0


def main() -> int:
    argv = sys.argv[1:]
    if "--kendini-sina" in argv:
        return kendini_sina()
    kaydet = "--record" in argv
    hedef = [a for a in argv if not a.startswith("-")] or oyunlar()
    bilinmeyen = [h for h in hedef if h not in oyunlar()]
    if bilinmeyen:
        print("metin.py: tanınmayan oyun %s" % ", ".join(bilinmeyen))
        return 2
    TABAN.mkdir(parents=True, exist_ok=True)
    toplam = 0
    yazilan = 0
    for oyun in hedef:
        print("\n── %s ──" % oyun)
        for ekran in [""] + ekranlar(oyun):
            ad = ekran or "ana"
            v = kosu(oyun, ekran)
            if "hata" in v:
                print("  ? %-12s ÖLÇÜLEMEDİ — %s" % (ad, v["hata"]))
                toplam += 1
                continue
            metinler: list[str] = list(v.get("metinler", []))
            ham: list[str] = list(v.get("ham", []))
            for h in ham:
                print("  ✗ %-12s %s" % (ad, h))
            toplam += len(ham)
            t = taban_yolu(oyun, ekran)
            if kaydet:
                t.write_text(json.dumps(metinler, ensure_ascii=False, indent=1),
                             encoding="utf-8")
                yazilan += 1
                print("  … %-12s taban yazıldı (%d satır)" % (ad, len(metinler)))
                continue
            if not t.exists():
                # ⚠ TABANSIZ EKRAN "TEMİZ" DEĞİL. Sessiz geçmek, bu deponun
                # defalarca ödediği "ölçülmedi = temiz" tuzağıdır.
                print("  ? %-12s TABAN YOK (%d satır ölçüldü) — --record"
                      % (ad, len(metinler)))
                toplam += 1
                continue
            eski = json.loads(t.read_text(encoding="utf-8"))
            d = fark(eski, metinler)
            if not d:
                print("  ✓ %-12s %d satır · ham belirteç yok (beş dil)"
                      % (ad, len(metinler)))
                continue
            toplam += len(d)
            print("  ✗ %-12s METİN DEĞİŞTİ:" % ad)
            for s in d[:12]:
                print("      %s" % s)
            if len(d) > 12:
                print("      … +%d satır daha" % (len(d) - 12))
    if kaydet:
        print("\n[metin] %d taban yazıldı -> BAK: taban yenilemek, kusuru "
              "doğru diye sabitlemektir (`umuty-regresyon-davettir`)" % yazilan)
        return 0
    print("\n[metin] toplam %d bulgu" % toplam)
    print("[metin] -> " + ("TEMİZ" if toplam == 0 else "DIKKAT"))
    return 1 if toplam else 0


## ⚠ TEK KOŞU KİLİDİ. Bu araç oyun başına bir Godot süreci doğuruyor ve
## bu depoda eşzamanlı QA koşusu iki kez SAHTE HATAYA sebep oldu
## (`tools/qa/lock.py` künyesi: SIGALRM ve çıkış kodu 1, kod kusuru YOK).
## Deponun kilidi `run_tests.py` · `visual.py` · `sudoku_kanit.py`
## tarafından kullanılıyordu; Godot doğuran öteki araçlar (`tasma.py`,
## `figureground.py`, `release_gate.py`) henüz KULLANMIYOR — AÇIK İŞ.
if __name__ == "__main__":
    try:
        with tek_kosu("metin.py"):
            raise SystemExit(main())
    except KosuCakismasi as e:
        print("[metin] %s" % e)
        raise SystemExit(2)
