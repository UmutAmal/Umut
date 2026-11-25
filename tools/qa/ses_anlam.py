#!/usr/bin/env python3
"""SES-ANLAM EŞLEMESİ — birleşen şey neyse o sesi çıkarsın.

NEDEN VAR
=========
`bibo-market/data/content/sesler.json` 24 birleşme zincirinin her birine bir
Kenney ses ailesi atıyor. 2026-10-21'de denetlendi: 24'ün **15'i malzeme
olarak doğru** (Kaşık→impactMetal_light · Cam Bardak→impactGlass_heavy ·
Boş Kutu→impactTin_medium · Kıyma→impactPunch_heavy), ama **8'i yanlış** ve
sebebi yapısal:

    HER ZİNCİRE BENZERSİZ BİR AİLE ZORLANMIŞ.

26 aile 24 zincire yetmeyince sebzelere ayak sesi düşmüş:
    Tohum → footstep_grass · Turp → footstep_carpet · Kereviz → footstep_snow
    Kar Tanesi → footstep_wood (karda değil!)
İki turbu birleştirince **halıda yürüyen biri** duyuluyordu.

ÇÖZÜM
=====
Benzersizlik kısıtı KALDIRILDI. İki zincir aynı malzemedense aynı aileyi
paylaşabilir — bu tutarsızlık değil, TUTARLILIKTIR. Eşleme artık ürünün
malzemesinden türüyor.

Çıktı şeması DEĞİŞMEDİ (`{zincir, aile, dosyalar}`), bu yüzden `main.gd`de
kod değişikliği gerekmiyor — okuyucu diziyi olduğu gibi alıyor.

KULLANIM
========
    python3 tools/qa/ses_anlam.py            # fark raporu
    python3 tools/qa/ses_anlam.py --yaz      # sesler.json'u güncelle
"""
from __future__ import annotations

import json
import pathlib
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
OYUN = KOK / "games" / "bibo-market"

# ── MALZEME TABLOSU ───────────────────────────────────────────────────────
# Zincir indeksi → malzeme. Ürün adlarından (kademe 0 ve 9) elle türetildi;
# anahtar kelime tahmini DEĞİL, açık karar — gözden geçirilebilir olsun diye.
# ── ZİNCİR → SES AİLESİ ───────────────────────────────────────────────────
#
# İKİ KISIT BİRDEN SAĞLANIR:
#   1. ANLAM — birleşen şey neyse o sesi çıkarsın.
#   2. BENZERSİZLİK — her zincir AYRI aile. `tests/zincir_sesi_check.gd` bunu
#      şart koşuyor: "kulakta ayırt edilemezler". Merge oyununda oyuncu hangi
#      zincirin birleştiğini SESTEN anlamalı; bu bir tutarlılık değil
#      OKUNURLUK kısıtıdır.
#
# İlk sürümüm benzersizlik kısıtını "gereksiz" diye kaldırmıştı ve testi
# düşürdü (zincir 7 ve 10 aynı aileye düşmüştü). Kısıt gereksiz değil;
# ESKİ EŞLEME KÖTÜYDÜ — 26 aile 24 zincire yeter, yeter ki iyi dağıtılsın.
#
# `footstep_carpet` ve `footstep_concrete` BİLEREK KULLANILMIYOR: bir yiyecek
# zincirinin halıda/betonda ayak sesi çıkarmasının hiçbir okuması yok.
# Kalan üç ayak sesi savunulabilir: tohum→çim, çubuk→tahta, kar tanesi→kar.
MALZEME = {
    0:  ("Havuç",         "impactSoft_heavy",    "sert sebze, tok düşüş"),
    1:  ("Tohum",         "footstep_grass",      "tohum/bitki — çim ailesi"),
    2:  ("Yumak",         "impactSoft_medium",   "yumuşak yün"),
    3:  ("Çilek",         "impactGeneric_light", "küçük ve yumuşak"),
    4:  ("Turp",          "impactPlank_medium",  "sebze kasası tahtası"),
    5:  ("Kereviz Sapı",  "impactWood_light",    "gevrek kırılma"),
    6:  ("Kurabiye",      "impactPlate_light",   "tabakta gevrek"),
    7:  ("Dilim Ekmek",   "impactPunch_medium",  "yumuşak hamur tokluğu"),
    8:  ("Lolipop",       "impactGlass_light",   "sert şeker tıkırtısı"),
    9:  ("Kıyma",         "impactPunch_heavy",   "et"),
    10: ("Peynir Dilimi", "impactPlate_medium",  "tabakta peynir"),
    11: ("Boş Kutu",      "impactTin_medium",    "teneke"),
    12: ("Kılçık",        "impactWood_medium",   "kuru, çıtırtılı"),
    13: ("Çubuk",         "footstep_wood",       "tahta üstünde çubuk"),
    14: ("Yumurta",       "impactGlass_medium",  "kabuk çatlaması camsıdır"),
    15: ("Bardak",        "impactGlass_heavy",   "cam"),
    16: ("Cam Bardak",    "impactBell_heavy",    "ince kristal çınlaması"),
    17: ("Tuzluk",        "impactMining",        "taneli"),
    18: ("Kaşık",         "impactMetal_light",   "ince metal"),
    19: ("Tava",          "impactMetal_medium",  "ağır metal"),
    20: ("Tabak",         "impactPlate_heavy",   "seramik"),
    21: ("Küçük Kutu",    "impactWood_heavy",    "ahşap sandık"),
    22: ("Kar Tanesi",    "footstep_snow",       "kar"),
    23: ("Düz Ray",       "impactMetal_heavy",   "çelik ray"),
}

SES_KOK = "res://assets/audio/impact"


def ad_tablosu() -> dict[int, tuple[str, str]]:
    u = json.loads((OYUN / "data" / "content" / "urunler.json").read_text())
    z: dict[int, list] = {}
    for it in u:
        c = it.get("zincir")
        if c is None:
            continue
        z.setdefault(c, []).append((it.get("kademe", 0), it.get("ad", "?")))
    return {c: (sorted(v)[0][1], sorted(v)[-1][1]) for c, v in z.items()}


def main() -> int:
    yaz = "--yaz" in sys.argv
    eski = {e["zincir"]: e["aile"]
            for e in json.loads((OYUN / "data" / "content" / "sesler.json").read_text())}
    adlar = ad_tablosu()
    klasor = OYUN / "assets" / "audio" / "impact"
    mevcut = {p.name.rsplit("_", 1)[0] for p in klasor.glob("*.ogg")}

    yeni = []
    degisen = 0
    print(f"{'z':>2}  {'ürün':<16}{'yeni aile':<22}{'eski aile':<22} gerekçe")
    for c in sorted(MALZEME):
        _ad, aile, gerekce = MALZEME[c]
        if aile not in mevcut:
            print(f"   ⚠ {aile} diskte yok — zincir {c} atlandı")
            continue
        dosyalar = sorted(f"{SES_KOK}/{p.name}" for p in klasor.glob(f"{aile}_*.ogg"))
        yeni.append({"zincir": c, "aile": aile, "dosyalar": dosyalar})
        e = eski.get(c, "—")
        if e != aile:
            degisen += 1
        print(f"{c:>2}  {adlar.get(c, ('?', '?'))[0][:15]:<16}{aile:<22}{e:<22} {gerekce}")

    # BENZERSİZLİK DENETİMİ — testin şart koştuğu kısıt
    aileler = [e["aile"] for e in yeni]
    cakisma = {a for a in aileler if aileler.count(a) > 1}
    if cakisma:
        print(f"\n⛔ BENZERSİZLİK İHLALİ: {sorted(cakisma)}")
        return 1
    print(f"\n✓ benzersizlik: {len(set(aileler))}/{len(aileler)} aile ayrı")

    paylasim: dict[str, int] = {}
    for e in yeni:
        paylasim[e["aile"]] = paylasim.get(e["aile"], 0) + 1
    coklu = {k: v for k, v in paylasim.items() if v > 1}
    print(f"\n{len(yeni)} zincir · {len(paylasim)} ayrı aile · {degisen} değişti")
    print(f"paylaşılan aile: {coklu if coklu else 'yok'}")
    print("(paylaşım kasıtlı: aynı malzeme aynı sesi çıkarmalı)")
    ayak = [e for e in yeni if e["aile"].startswith("footstep")]
    print(f"kalan ayak sesi: {[(e['zincir'], e['aile']) for e in ayak] or 'yok'}"
          f"   ← yalnız Kar Tanesi için footstep_snow doğru")

    if yaz:
        h = OYUN / "data" / "content" / "sesler.json"
        h.write_text(json.dumps(yeni, ensure_ascii=False, indent=1) + "\n")
        print(f"\nyazildi: {h.relative_to(KOK)}  ({len(yeni)} zincir)")
    else:
        print("\n(kuru koşu — yazmak için --yaz)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
