#!/usr/bin/env python3
"""Umuty — MAĞAZA KARELERİ BİRBİRİNİN AYNISI MI?

NEDEN VAR
─────────
`magaza_kare.py` iki şeyi denetliyordu: ÖLÇÜ (Play'in 2:1 sınırı) ve İÇERİK
VAR MI (kenar yoğunluğu, açılış ekranını yakalamak için). İkisi de yeşildi ve
yine de üretilen set kullanılamazdı:

  · night-hunt — dört karenin ÜÇÜ aynı "AV BİTTİ · DALGA 1 · PUAN 0" ölüm
    paneliydi. Oyunun kendi künyesi bunu zaten yazıyor (touch_controls.gd,
    2026-09-24 ölçümü): dokunulmazsa 28. saniyede ölüm. Tarif hiç dokunmuyordu.
  · okey-classic — dört karenin ÜÇÜ neredeyse aynı masa; üstelik üçünde de
    "REKLAM" yer tutucusu.

Yani mağazada, oyuncunun anında öldüğünü ve puanının sıfır olduğunu REKLAM
EDEN bir set duruyordu. Kenar yoğunluğu ölüm panelini de "içerik" sayar —
ölçüt karenin DOLU olup olmadığına bakıyordu, İYİ olup olmadığına değil.

Bu araç üçüncü ölçütü koyuyor: bir setteki iki kare birbirine fazla
benziyorsa set reddedilir. Aynılık, ölüm ekranı ya da donmuş sahne gibi
"oyun aslında oynanmadı" kusurlarının gözle görülür imzasıdır.

NASIL ÖLÇÜYOR
─────────────
Her kare 64×64 griye indirilir, piksel başına mutlak fark alınır ve 0..1
arası ortalama fark üretilir. Eşik ölçülerek kondu (bkz. ESIK).

KULLANIM
────────
    python3 tools/qa/kare_benzerlik.py            # tüm oyunlar, tüm diller
    python3 tools/qa/kare_benzerlik.py --oyun night-hunt
    python3 tools/qa/kare_benzerlik.py --matris   # tam fark matrisini yaz
"""
from __future__ import annotations

import argparse
import itertools
import pathlib
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]

## ── EŞİK NASIL SEÇİLDİ — VE NEDEN İKİ KATMAN VAR ─────────────────────────
##
## Üç aday ölçüt, depodaki bilinen çiftler üzerinde ölçüldü (2026-11-08):
##
##                               ort64   oran256  karo_max
##   AYNI  market 01/02 ....... 0.0002   0.0005   0.0023
##   AYNI  aurora 02/03 ....... 0.0001   0.0000   0.0034
##   AYNI  card-royale 02/03 .. 0.0001   0.0024   0.0057
##   AYNI  okey 01/02 ......... 0.0011   0.0018   0.0393
##   AYNI  okey 02/03 ......... 0.0015   0.0031   0.0484
##   ——— gri bant ———
##   bash 03/04 .............. 0.0066   0.0151   0.1407
##   night-hunt 01/02 ........ 0.0080   0.0228   0.0993
##   ——— açıkça farklı ———
##   tumble 01/02 ............ 0.0994   0.3454   0.3451
##   night-hunt 02/03 ........ 0.3751   0.9640   0.5875
##
## **HİÇBİRİ temiz ayırmıyor.** `karo_max` (karo bazlı en büyük fark) umut
## vericiydi ama okey'in GERÇEK kopyası 0.0484, night-hunt'ın GERÇEK farkı
## 0.0993 — yalnız iki kat. Tek eşikle ayırmaya çalışmak, bu oturumda bir kez
## daha yapılan hatayı tekrarlamak olurdu: gevşek bir kalıpla yeşil satın alıp
## ölçütün çözümü görememesi.
##
## Dürüst tasarım iki katman:
##
##   1. `AYNI_ESIK` (0.004) — HATA. Bilinen kopyaların en yükseği 0.0015;
##      2,6 kat pay var. Bu bandın altındaki çift "tarifin o adımı hiçbir şey
##      yapmadı" demektir ve tartışmasızdır.
##
##   2. `BAK_ESIK` (0.020) — GÖZ İSTER. Burası ölçütün karar veremediği bant.
##      Araç hüküm vermez, BAKILACAK çifti adıyla yazar ve çıkışı sıfırdan
##      farklı yapar ki görmezden gelinemesin. Bakmanın karşılığı var:
##      bu bandın iki üyesinden biri (bash 03/04) gözle incelendiğinde
##      gerçekten kusurluydu — altı saniye arayla "YIKIM 0/8 · HYPE 0", yani
##      oyun hiç oynanmamış — ötekisi (night-hunt 01/02) ise meşruydu
##      (puan 130 → 290). Sayı ikisini ayıramıyor, göz ayırıyor.
##
## Asıl soru zaten "kareler farklı mı" değil, "OYUN OYNANIYOR MU". Sıfır puan
## gösteren dört FARKLI kare de kötü bir settir. Bunu ölçen bir sayı yok;
## bu yüzden gri bant insana devrediliyor.
AYNI_ESIK = 0.004
BAK_ESIK = 0.020

## ── "BAKILDI" DEFTERİ — KALICI KIRMIZI KAPI, KAPI DEĞİLDİR ───────────────
##
## `BAK` bandı insana devrediliyor; ama devredilen her çift kapıyı KALICI
## kırmızı tutarsa kapı değerini yitirir. Bu depoda ölçülmüş ilke: kırmızı bir
## kapı, kapı değildir — çünkü kimse bakmaz ve gerçek kusur da içinde kaybolur.
##
## Okey'in masa kareleri doğası gereği benzer: kadraj sabit, değişen şey
## yığındaki taş sayısı ve atılanlar. Bu bir kusur değil, OYUNUN BİÇİMİ.
## Bir kez bakıp "bu oyun böyle" dedikten sonra aynı çift her koşuda yeniden
## sorulmamalı.
##
## Defter bunu kaydeder: oyun/dil ve kare çifti. Kayıt, KARELERİN KENDİSİNİ
## değil ÇİFTİN KİMLİĞİNİ tutar — tahtalar her çekimde rastgele kurulduğu
## için ölçülen sayı zaten değişir; sabit olan "bu iki kare aynı sahnenin iki
## anı" olgusudur.
##
## KOPYA bandı deftere BAKMAZ: tartışmasız kusur affedilemez.
BAKILDI_YOL = KOK / "docs/qa/kare_bakildi.json"


def _parmak_izi(yol: pathlib.Path) -> list[int]:
    """64×64 gri örnek. Küçük ölçek gürültüyü siler, yapıyı bırakır."""
    from PIL import Image
    return list(Image.open(yol).convert("L").resize((64, 64)).getdata())


def fark(a: list[int], b: list[int]) -> float:
    return sum(abs(x - y) for x, y in zip(a, b)) / (len(a) * 255.0)


def _bakildi_oku() -> dict:
    import json
    if BAKILDI_YOL.is_file():
        try:
            return json.loads(BAKILDI_YOL.read_text(encoding="utf-8"))
        except ValueError:
            return {}
    return {}


def _anahtar(dizin: pathlib.Path, a: pathlib.Path, b: pathlib.Path) -> str:
    return f"{dizin.parent.parent.parent.name}/{dizin.name}:{a.name}|{b.name}"


def set_denetle(dizin: pathlib.Path, matris: bool = False) -> list[str]:
    kareler = sorted(dizin.glob("*.png"))
    if len(kareler) < 2:
        return []
    izler = {k: _parmak_izi(k) for k in kareler}
    bakildi = _bakildi_oku()
    kusur: list[str] = []
    for a, b in itertools.combinations(kareler, 2):
        d = fark(izler[a], izler[b])
        if matris:
            print(f"      {a.name} ↔ {b.name}  {d:.4f}")
        if d < AYNI_ESIK:
            kusur.append(f"KOPYA · {a.name} ile {b.name} pratikte AYNI KARE "
                         f"(fark {d:.4f}) — tarifin o adımı iş yapmıyor")
        elif d < BAK_ESIK:
            if _anahtar(dizin, a, b) in bakildi:
                continue       # bakıldı ve kabul edildi (bkz. BAKILDI_YOL)
            kusur.append(f"BAK   · {a.name} ile {b.name} benzer "
                         f"(fark {d:.4f}) — sayı karar veremiyor, GÖZLE bak")
    return kusur


## ── KENDİNİ SINAMA ────────────────────────────────────────────────────────
##
## Bu kapının kendisi bir ölçüt ve ölçütler bu depoda defalarca sessizce
## yanlış ölçtü. Karşı sınama, eşiklerin ve `fark()`ın gerçekten iddia
## ettikleri şeyi yaptığını bellekten değil ÖLÇEREK doğrular.
def kendini_sina() -> int:
    from PIL import Image
    g = b = 0

    def s(ad, olan, bek):
        nonlocal g, b
        if olan == bek:
            g += 1
        else:
            b += 1
            print(f"  ✗ {ad}\n      olan={olan!r}\n      beklenen={bek!r}")

    def iz(im):
        return list(im.convert("L").resize((64, 64)).getdata())

    siyah = Image.new("RGB", (200, 200), (0, 0, 0))
    beyaz = Image.new("RGB", (200, 200), (255, 255, 255))
    s("aynı görüntü farkı 0", round(fark(iz(siyah), iz(siyah)), 6), 0.0)
    s("siyah↔beyaz farkı 1", round(fark(iz(siyah), iz(beyaz)), 6), 1.0)

    # Yarısı değişen kare → ~0.5. Ölçüt ORTALAMA olduğu için bu beklenen.
    yari = Image.new("RGB", (200, 200), (0, 0, 0))
    yari.paste(beyaz.crop((0, 0, 200, 100)), (0, 0))
    s("yarısı değişen ~0.5", round(fark(iz(siyah), iz(yari)), 2), 0.5)

    # Eşik sıralaması bozulmasın: KOPYA bandı BAK bandının içinde kalmalı.
    s("AYNI_ESIK < BAK_ESIK", AYNI_ESIK < BAK_ESIK, True)

    # Boyutları farklı kareler karşılaştırılabilmeli (64×64'e indiriliyor).
    buyuk = Image.new("RGB", (1080, 1920), (0, 0, 0))
    s("farklı boyut, aynı renk → 0", round(fark(iz(siyah), iz(buyuk)), 6), 0.0)

    # Tek kareli klasör çift üretmez (yanlış alarm kaynağı).
    import tempfile
    with tempfile.TemporaryDirectory() as t:
        d = pathlib.Path(t)
        siyah.save(d / "a.png")
        s("tek kare → kusur yok", set_denetle(d), [])
        siyah.save(d / "b.png")
        kusur = set_denetle(d)
        s("iki aynı kare → KOPYA", len(kusur) == 1 and kusur[0].startswith("KOPYA"), True)
        beyaz.save(d / "c.png")
        kusur2 = set_denetle(d)
        s("üçüncü kare açıkça farklı → yine tek kusur", len(kusur2), 1)

    print(f"[kare-benzerlik] kendini sınama: {g} geçti, {b} kaldı")
    return 1 if b else 0


## ── TABAKA: BAKMAYI TEKRARLANABİLİR KILAN ÇIKTI ──────────────────────────
##
## Bu kapının kendi künyesi "gri bandı insana devrediyoruz" diyor. Devretmek
## ancak bakmak KOLAYSA işe yarar; sekiz oyunun klasörünü tek tek açmak
## kolay değildir ve o yüzden yapılmaz. `--tabaka` bütün setleri tek bir
## PNG'ye dizer: her satır bir oyun-dil takımı, her kare adıyla etiketli.
##
## Kusurların hepsi böyle bulundu — ölçü kapısı yeşilken gözle bakılarak.
def tabaka_yaz(cikti: pathlib.Path, oyun_suzgec: str = "") -> int:
    from PIL import Image, ImageDraw
    satirlar: list[tuple[str, list[pathlib.Path]]] = []
    for oyun_dizin in sorted((KOK / "games").iterdir()):
        if not oyun_dizin.is_dir():
            continue
        if oyun_suzgec and oyun_suzgec.lower() not in oyun_dizin.name.lower():
            continue
        kok = oyun_dizin / "store" / "screenshots"
        if not kok.is_dir():
            continue
        for dil in sorted(d for d in kok.iterdir()
                          if d.is_dir() and not d.name.startswith("_")):
            kareler = sorted(dil.glob("*.png"))
            if kareler:
                satirlar.append((f"{oyun_dizin.name} · {dil.name}", kareler))
    if not satirlar:
        print("[tabaka] gösterilecek kare yok.")
        return 1

    KARE_EN = 260
    BASLIK = 26
    # Satır yüksekliği o satırın EN YÜKSEK karesine göre: yatay (16:9) ve
    # dikey (9:16) oyunlar aynı tabakada yan yana duruyor.
    olculer = []
    for ad, kareler in satirlar:
        h = max(int(Image.open(k).height * KARE_EN / Image.open(k).width)
                for k in kareler)
        olculer.append(h)
    en = KARE_EN * max(len(k) for _, k in satirlar)
    boy = sum(h + BASLIK for h in olculer)
    tabaka = Image.new("RGB", (en, boy), (18, 18, 22))
    d = ImageDraw.Draw(tabaka)
    y = 0
    for (ad, kareler), h in zip(satirlar, olculer):
        d.text((6, y + 7), ad, fill=(255, 210, 90))
        y += BASLIK
        for i, k in enumerate(kareler):
            im = Image.open(k).convert("RGB")
            kh = int(im.height * KARE_EN / im.width)
            tabaka.paste(im.resize((KARE_EN, kh)), (i * KARE_EN, y))
            d.text((i * KARE_EN + 5, y + 4), k.stem, fill=(120, 255, 180))
        y += h
    cikti.parent.mkdir(parents=True, exist_ok=True)
    tabaka.save(cikti)
    print(f"[tabaka] {len(satirlar)} takım · {sum(len(k) for _, k in satirlar)} "
          f"kare -> {cikti}")
    return 0


def bakildi_yaz(oyun_suzgec: str = "") -> int:
    """O anki BAK çiftlerini deftere işler. KOPYA çiftleri İŞLENMEZ."""
    import itertools
    import json
    defter = _bakildi_oku()
    eklendi = 0
    for oyun_dizin in sorted((KOK / "games").iterdir()):
        if not oyun_dizin.is_dir():
            continue
        if oyun_suzgec and oyun_suzgec.lower() not in oyun_dizin.name.lower():
            continue
        kok = oyun_dizin / "store" / "screenshots"
        if not kok.is_dir():
            continue
        for dil in sorted(d for d in kok.iterdir()
                          if d.is_dir() and not d.name.startswith("_")):
            kareler = sorted(dil.glob("*.png"))
            if len(kareler) < 2:
                continue
            izler = {k: _parmak_izi(k) for k in kareler}
            for a, b in itertools.combinations(kareler, 2):
                d = fark(izler[a], izler[b])
                if AYNI_ESIK <= d < BAK_ESIK:
                    k = _anahtar(dil, a, b)
                    if k not in defter:
                        defter[k] = {"fark": round(d, 4), "tarih": "2026-11-08"}
                        eklendi += 1
    BAKILDI_YOL.parent.mkdir(parents=True, exist_ok=True)
    BAKILDI_YOL.write_text(json.dumps(defter, ensure_ascii=False, indent=2,
                                      sort_keys=True) + "\n", encoding="utf-8")
    print(f"[kare-benzerlik] {eklendi} yeni çift 'bakıldı' defterine yazıldı "
          f"({len(defter)} toplam) -> {BAKILDI_YOL.relative_to(KOK)}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--oyun", default="")
    ap.add_argument("--matris", action="store_true")
    ap.add_argument("--kendini-sina", action="store_true")
    ap.add_argument("--tabaka", default="",
                    help="bütün setleri tek PNG'ye diz (bakmak için)")
    ap.add_argument("--bakildi", action="store_true",
                    help="o anki BAK çiftlerini 'bakıldı' defterine yaz. "
                         "ÖNCE `--tabaka` ile GERÇEKTEN BAK: bu bayrak bir "
                         "yargıyı kaydeder, yargının yerine geçmez.")
    a = ap.parse_args()
    if a.kendini_sina:
        return kendini_sina()
    if a.tabaka:
        return tabaka_yaz(pathlib.Path(a.tabaka), a.oyun)
    if a.bakildi:
        return bakildi_yaz(a.oyun)

    toplam = 0
    bakilan = 0
    for oyun_dizin in sorted((KOK / "games").iterdir()):
        if not oyun_dizin.is_dir():
            continue
        if a.oyun and a.oyun.lower() not in oyun_dizin.name.lower():
            continue
        kok = oyun_dizin / "store" / "screenshots"
        if not kok.is_dir():
            continue
        for dil_dizin in sorted(kok.iterdir()):
            # `_eski/` arşivdir, yayına gitmez.
            if not dil_dizin.is_dir() or dil_dizin.name.startswith("_"):
                continue
            bakilan += 1
            kusur = set_denetle(dil_dizin, a.matris)
            etiket = f"{oyun_dizin.name}/{dil_dizin.name}"
            if kusur:
                print(f"  ✗ {etiket}")
                for k in kusur:
                    print(f"      · {k}")
                toplam += len(kusur)
            else:
                print(f"  ✓ {etiket}")

    if not bakilan:
        print("[kare-benzerlik] bakılacak set bulunamadı — bu bir başarı değil.")
        return 1
    if toplam:
        print(f"[kare-benzerlik] {toplam} çift -> KOPYA düzeltilmeli, "
              f"BAK satırları GÖZLE incelenmeli")
        return 1
    print(f"[kare-benzerlik] {bakilan} set, benzer kare yok -> TAMAM")
    return 0


if __name__ == "__main__":
    sys.exit(main())
