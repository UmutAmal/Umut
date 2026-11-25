#!/usr/bin/env python3
"""Umuty — ÇEVİRİ BELİRTECİ ↔ ÇAĞRI ARGÜMANI SAYISI.

NEDEN VAR
─────────
`tools/qa/bicim.py` çeviri dizelerindeki `%s`/`%d` belirteçlerinin DİLLER
ARASINDA tutarlı olmasını denetliyor — doğru ve gerekli. Denetlemediği şey:
o dizeyi KULLANAN çağrının kaç argüman geçtiği.

2026-11-08'de tam bu kusur üretildi ve neredeyse yayına gidiyordu:

    # ui.csv (eski)
    MKT_SCORE,🪙 %d   HAMLE %d   EN İYİ ÜRÜN T%d, ...        ← ÜÇ belirteç
    # hud_market.gd (yeni)
    tr("MKT_SCORE") % [w.score, w.total_coins, w.moves, w.best_tier + 1]  ← DÖRT

GDScript'te sayı uyuşmazsa `%` biçimlendirmeyi YAPMAZ ve dizeyi OLDUĞU GİBİ
döndürür. Oyuncu ekranda şunu görür:

    🪙 %d   HAMLE %d   EN İYİ ÜRÜN T%d

Üstelik bu hâl bir GÖRSEL REFERANSA KAYDEDİLDİ — yani kapı "73/73 PASS" dedi
ve bozuk ekranı "doğru" diye sabitledi. `bicim.py` yeşildi (beş dilde de üç
belirteç vardı), testler yeşildi, yayın kapısı AÇIK'tı.

⚠ İKİNCİ TUZAK: `locale/*.csv` değiştirmek YETMEZ. Godot onu `.translation`
ikilisine derler; yeniden içe aktarılmadan oyun ESKİ dizeyi kullanır. Yani
CSV'de dört belirteç yazmak, çalışan oyunda üç belirteç demektir.
Bkz. hafıza: "bayat içe aktarma".

NE ÖLÇER
────────
`tr("ANAHTAR") % [...]` ve `tr("ANAHTAR") % deger` çağrılarını bulur,
anahtarın sözlükteki belirteç sayısıyla karşılaştırır.

SINIR: yalnız `tr("sabit")` biçimini görür. Anahtar bir değişkense
(`tr(anahtar)`) sayılamaz ve SAYILMADIĞI bildirilir — sessizce geçilmez.

KULLANIM
────────
    python3 tools/qa/bicim_cagri.py
    python3 tools/qa/bicim_cagri.py --kendini-sina
"""
from __future__ import annotations

import argparse
import csv
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]

## `%%` kaçıştır, belirteç değildir. `%.2f`, `%03d`, `%-5s` da birer belirteç.
BELIRTEC = re.compile(r'%(?!%)[-+ #0]*[\d.*]*[sdfxXo]')
## `tr("X") % [a, b]` ya da `tr("X") % deger`
CAGRI = re.compile(r'tr\(\s*"([A-Za-z0-9_]+)"\s*\)\s*%\s*(\[|[A-Za-z_])')


def belirtec_say(metin: str) -> int:
    return len(BELIRTEC.findall(metin))


def sozluk(oyun: pathlib.Path) -> dict:
    d: dict = {}
    csv_yol = oyun / "locale" / "ui.csv"
    if csv_yol.is_file():
        with csv_yol.open(encoding="utf-8") as fh:
            for i, satir in enumerate(csv.reader(fh)):
                if i == 0 or len(satir) < 2:
                    continue
                d[satir[0]] = satir[1:]
    return d


def _argumanlari_say(metin: str, i: int) -> int | None:
    """`% [` konumundan başlayıp ÜST DÜZEY virgülleri sayar. Dizi değilse None."""
    if metin[i] != "[":
        return None
    derinlik = 0
    n = 1
    for k in range(i, len(metin)):
        c = metin[k]
        if c in "([{":
            derinlik += 1
        elif c in ")]}":
            derinlik -= 1
            if derinlik == 0:
                return n
        elif c == "," and derinlik == 1:
            n += 1
        elif c == '"':
            k2 = metin.find('"', k + 1)
            if k2 < 0:
                return None
    return None


def denetle() -> tuple[list, list]:
    kusur: list = []
    olculemeyen: list = []
    for oyun in sorted((KOK / "games").iterdir()):
        if not oyun.is_dir():
            continue
        d = sozluk(oyun)
        if not d:
            continue
        for f in sorted((oyun / "scripts").rglob("*.gd")):
            try:
                t = f.read_text(encoding="utf-8")
            except OSError:
                continue
            for m in CAGRI.finditer(t):
                anahtar = m.group(1)
                if anahtar not in d:
                    continue
                n_arg = _argumanlari_say(t, m.end() - 1)
                if n_arg is None:
                    n_arg = 1          # `% deger` — tek argüman
                satir = t[:m.start()].count("\n") + 1
                for j, ceviri in enumerate(d[anahtar]):
                    n_bel = belirtec_say(ceviri)
                    if n_bel != n_arg:
                        kusur.append(
                            f"{f.relative_to(KOK)}:{satir} — `{anahtar}` çağrısı "
                            f"{n_arg} argüman geçiyor, sözlükteki {j + 1}. dil "
                            f"{n_bel} belirteç taşıyor. GDScript biçimlendirmeyi "
                            f"YAPMAZ, dizeyi ham basar: oyuncu ekranda `%d` görür.")
                        break
            for m in re.finditer(r'tr\(\s*[A-Za-z_][A-Za-z0-9_.]*\s*\)\s*%', t):
                satir = t[:m.start()].count("\n") + 1
                olculemeyen.append(f"{f.relative_to(KOK)}:{satir} — anahtar değişken")
    return kusur, olculemeyen


def kendini_sina() -> int:
    g = b = 0

    def s(ad, olan, bek):
        nonlocal g, b
        if olan == bek:
            g += 1
        else:
            b += 1
            print(f"  ✗ {ad}: olan={olan!r} beklenen={bek!r}")

    s("üç belirteç", belirtec_say("🪙 %d  HAMLE %d  T%d"), 3)
    s("%% kaçıştır", belirtec_say("%100 %d"), 1)
    s("genişlikli belirteç", belirtec_say("%03d ve %.2f"), 2)
    s("belirteç yok", belirtec_say("düz metin"), 0)
    s("iki argüman", _argumanlari_say('x % [a, b]', 4), 2)
    s("iç içe virgül TEK argüman sayılmaz",
      _argumanlari_say('x % [f(a, b), c]', 4), 2)
    s("tek elemanlı dizi", _argumanlari_say('x % [a]', 4), 1)
    s("dizi değil", _argumanlari_say('x % deger', 4), None)
    print(f"[biçim-çağrı] kendini sınama: {g} geçti, {b} kaldı")
    return 1 if b else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--kendini-sina", action="store_true")
    a = ap.parse_args()
    if a.kendini_sina:
        return kendini_sina()
    kusur, olculemeyen = denetle()
    for k in kusur:
        print(f"  ✗ {k}")
    if olculemeyen:
        print(f"\n  ⚠ {len(olculemeyen)} çağrının anahtarı DEĞİŞKEN — sayılamadı "
              f"(ölçülmedi, 'temiz' değil):")
        for o in olculemeyen[:4]:
            print(f"      {o}")
    if kusur:
        print(f"\n[biçim-çağrı] {len(kusur)} uyuşmazlık -> HATA")
        return 1
    print("[biçim-çağrı] çeviri belirteçleri çağrı argümanlarıyla uyumlu -> TAMAM")
    return 0


if __name__ == "__main__":
    sys.exit(main())
