#!/usr/bin/env python3
"""HAREKET EĞRİSİ KAPISI — ekranda ne kadar hareket DOĞRUSAL kalıyor?

NEDEN AYRI BİR KAPI
===================
`kaynak_baglilik.py` "karar kaynağı çağrılıyor mu" diye sorar ve bunu ÇAĞRI
YERİ sayarak yapar. Hareket için bu soru yetersizdir: bir tween'in kusuru
süresinin elle yazılmış olması DEĞİL, EĞRİSİNİN HİÇ OLMAMASIDIR.

2026-10-30 ölçümü: depodaki 139 `tween_property` çağrısının **68'i** ne
`set_trans` ne `set_ease` çağırıyordu. Godot'ta bu sessizce TRANS_LINEAR
demektir — nesne sabit hızla kalkar, sabit hızla durur. Bu, bir oyunun
"ucuz" görünmesinin tek başına en güçlü işaretidir ve hiçbir test görmüyordu:
test geçer, görsel referans tutar (çünkü tek kare), his ölçeri kanal sayar.

NE SAYILIR, NE SAYILMAZ
=======================
HAREKET sayılır: scale · position · rotation · offset · skew · size ·
global_position. Bunlar uzayda yer değiştirir; doğrusal olmaları görünür.

SAYILMAZ:
  · `modulate` / `modulate:a` — saydamlık geçişi doğrusal olabilir, yaygın
    uygulama budur. Ayrı sütunda BİLGİ olarak gösterilir, kapıya girmez.
  · `tween_interval` / `tween_callback` — eğrisi yoktur.
  · `Hareket.gecis(...)` ile kurulan çağrılar — zaten kaynaktan geliyor.
  · Sarsıntı: `"sarsinti"` olay sınıfından geçen çağrılar DOĞRUSALDIR ve bu
    bir karardır (bkz. hareket.gd). Doğrusal ama kaynaktan geçtiği için
    "eğrisiz" sayılmaz — ayrımı yapan şey, kararın yazılı olup olmadığıdır.

CIRCIR
======
`docs/qa/baselines/_hareket_egrisi.json` ölçülen EN İYİ (en düşük) eğrisiz
sayıyı tutar. Kapı yalnız ARTIŞTA kırmızı yanar. Sabit eşik koymak anlamsız
olurdu: bugün 8 oyunda 40 eğrisiz hareket var, sıfıra inmek aşamalı bir iş.

    python3 tools/qa/hareket_egrisi.py            # ölç + kapı
    python3 tools/qa/hareket_egrisi.py --yaz      # circiri bugüne kur
    python3 tools/qa/hareket_egrisi.py --dok      # her çağrıyı tek tek yaz
    python3 tools/qa/hareket_egrisi.py --karsi-sinama
Çıkış kodu: 0 = temiz, 1 = gerileme.
"""
from __future__ import annotations

import json
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
CIRCIR = KOK / "docs/qa/baselines/_hareket_egrisi.json"
ATLA = ("/addons/", "/.godot/", "/android/", "/tests/", "/build/", "/export/")

CAGRI = re.compile(r'\.(tween_property)\s*\(')
# Uzayda yer değiştiren özellikler. `modulate` KASITLI YOK.
HAREKET_OZ = re.compile(
    r'^(scale|position|global_position|rotation|offset|skew|size|'
    r'pivot_offset|quaternion|basis)(:[xyzwa])?$')


def _yorumsuz(metin: str) -> str:
    """Satır başı yorumları boşalt. Satır SAYISI korunur — kusur yeri şaşmasın.

    ⚠ Bu araç kendi kaynağını da tarayabilir; yorumdaki bir `tween_property`
    örneği gerçek çağrı sanılırsa kapı kendi belgesinden kusur üretir
    (hafızadaki "kendi yorumun kendi kapını kandırır" tuzağı)."""
    return "\n".join("" if s.lstrip().startswith("#") else s
                     for s in metin.splitlines())


def _arg_ayikla(metin: str, acilis: int):
    """Dengeli parantezle üst düzey argümanlar + kapanış indeksi."""
    d = 0
    i = acilis
    son = acilis + 1
    parca: list[str] = []
    tirnak = None
    while i < len(metin):
        c = metin[i]
        if tirnak:
            if c == "\\":
                i += 2
                continue
            if c == tirnak:
                tirnak = None
        elif c in "\"'":
            tirnak = c
        elif c in "([{":
            d += 1
        elif c in ")]}":
            d -= 1
            if d == 0:
                parca.append(metin[son:i])
                return parca, i
        elif c == "," and d == 1:
            parca.append(metin[son:i])
            son = i + 1
        i += 1
    return None, -1


def oyunlar() -> list[pathlib.Path]:
    return sorted(p for p in (KOK / "games").iterdir()
                  if p.is_dir() and p.name != "Eski"
                  and (p / "project.godot").exists())


def tara(oyun: pathlib.Path) -> list[dict]:
    bulgu: list[dict] = []
    for f in sorted(oyun.rglob("*.gd")):
        if any(a in str(f) for a in ATLA):
            continue
        ham = f.read_text(encoding="utf-8", errors="replace")
        metin = _yorumsuz(ham)
        # ⚠ SATIR DEVAMI BİRLEŞTİRİLMELİ: göç sonrası eğri `\` ile bir ALT
        # satırda duruyor. Birleştirilmezse kapı kendi düzelttiği 32 çağrıyı
        # "eğrisiz" sayar — ölçüm, düzeltmeyi kusur olarak raporlardı.
        # ⚠ SATIR NUMARASI DÜZLEŞTİRİLMİŞ METİNDEN SAYILAMAZ: birleştirme
        # satır siler, sayım kayar. İlk sürüm card-royale'deki kusuru 171
        # yerine 148'de gösteriyordu — yanlış yeri gösteren kapı, kapı
        # değildir. `esle` düzleştirilmiş konumu özgün konuma çevirir.
        duz_parca: list[str] = []
        esle: list[int] = []
        i = 0
        while i < len(metin):
            m2 = re.compile(r"\\\n[ \t]*").match(metin, i)
            if m2:
                i = m2.end()
                continue
            duz_parca.append(metin[i])
            esle.append(i)
            i += 1
        duz = "".join(duz_parca)
        esle.append(len(metin))
        for m in CAGRI.finditer(duz):
            a, kap = _arg_ayikla(duz, m.end() - 1)
            if a is None or len(a) < 2:
                continue
            oz = a[1].strip().strip('"')
            kuyruk = duz[kap + 1:kap + 220].split("\n")[0]
            # satır numarası: düzleştirilmiş metinden kaba tahmin
            no = metin[:esle[m.start()]].count("\n") + 1
            bulgu.append({
                "dosya": str(f.relative_to(KOK)),
                "satir": no,
                "oz": oz,
                "hareket": bool(HAREKET_OZ.match(oz)),
                "egri": "set_trans" in kuyruk,
                "kaynak": "Hareket." in kuyruk or "Hareket.sure" in (a[-1] or ""),
                "sure": a[-1].strip(),
            })
    return bulgu


def ozet(b: list[dict]) -> dict:
    h = [x for x in b if x["hareket"]]
    return {
        "hareket": len(h),
        "egrisiz": sum(1 for x in h if not x["egri"]),
        "kaynakli": sum(1 for x in h if x["kaynak"]),
        "saydamlik": sum(1 for x in b if not x["hareket"]),
        "saydamlik_egrisiz": sum(1 for x in b if not x["hareket"] and not x["egri"]),
    }


def karsi_sinama() -> int:
    """Kapının kendi varsayımlarını sınar. Dört şey ölçülür."""
    ok = 0
    toplam = 0

    def de(ad: str, kosul: bool) -> None:
        nonlocal ok, toplam
        toplam += 1
        ok += 1 if kosul else 0
        print(("  ✓ " if kosul else "  ✗ ") + ad)

    de("modulate HAREKET sayılmaz", not HAREKET_OZ.match("modulate:a"))
    de("position:y HAREKET sayılır", bool(HAREKET_OZ.match("position:y")))
    de("yorumdaki çağrı sayılmaz",
       "tween_property" not in _yorumsuz("\t# tw.tween_property(a, \"scale\", b, 1)"))
    coklu = 'tw.tween_property(n, "scale", V, 1.0) \\\n\t\t.set_trans(X)'
    de("satır devamı birleştirilir",
       "set_trans" in re.sub(r"\\\n[ \t]*", "", coklu).split("\n")[0])
    ornek = 'a()\nb() \\\n\t.c()\nd()\n'
    duz2 = re.sub(r"\\\n[ \t]*", "", ornek)
    de("düzleştirme satır sayısını azaltır (numara kayar)",
       duz2.count("\n") < ornek.count("\n"))
    print(f"  → {ok}/{toplam}")
    return 0 if ok == toplam else 1


def main() -> int:
    if "--karsi-sinama" in sys.argv:
        return karsi_sinama()
    yaz = "--yaz" in sys.argv
    dok = "--dok" in sys.argv
    taban = json.loads(CIRCIR.read_text()) if CIRCIR.exists() else {}
    yeni: dict[str, int] = {}
    kotu = 0
    t_h = t_e = t_k = t_s = t_se = 0
    print(f"{'oyun':<14} {'hareket':>7} {'eğrisiz':>7} {'kaynaklı':>8} "
          f"{'saydamlık':>9} {'(eğrisiz)':>9}  durum")
    for o in oyunlar():
        b = tara(o)
        z = ozet(b)
        yeni[o.name] = z["egrisiz"]
        t_h += z["hareket"]; t_e += z["egrisiz"]; t_k += z["kaynakli"]
        t_s += z["saydamlik"]; t_se += z["saydamlik_egrisiz"]
        eski = taban.get(o.name)
        if eski is None:
            durum = "· taban yok"
        elif z["egrisiz"] > eski:
            durum = f"⛔ GERİLEME ({eski} → {z['egrisiz']})"
            kotu += 1
        elif z["egrisiz"] < eski:
            durum = f"↑ iyileşme ({eski} → {z['egrisiz']})"
        else:
            durum = "✓"
        print(f"{o.name:<14} {z['hareket']:>7} {z['egrisiz']:>7} {z['kaynakli']:>8} "
              f"{z['saydamlik']:>9} {z['saydamlik_egrisiz']:>9}  {durum}")
        if dok:
            for x in b:
                if x["hareket"] and not x["egri"]:
                    print(f"      {x['dosya']}:{x['satir']}  {x['oz']}  süre={x['sure']}")
    print(f"{'TOPLAM':<14} {t_h:>7} {t_e:>7} {t_k:>8} {t_s:>9} {t_se:>9}")
    if yaz:
        CIRCIR.parent.mkdir(parents=True, exist_ok=True)
        CIRCIR.write_text(json.dumps(yeni, indent=1, sort_keys=True) + "\n")
        print(f"\ncircir kuruldu: {CIRCIR.relative_to(KOK)} ({len(yeni)} giriş)")
        return 0
    print("\n" + ("⛔ eğrisiz hareket arttı" if kotu else "✓ gerileme yok"))
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
