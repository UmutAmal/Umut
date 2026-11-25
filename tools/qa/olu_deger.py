#!/usr/bin/env python3
"""ÖLÜ DEĞER TARAYICISI — yazılan ama HİÇ OKUNMAYAN üye değişkenler.

NEDEN VAR: bibo-tumble'da `_style` tanımlanıyor, sıfırlanıyor ve her taklada
zincir bonusuyla artıyordu — ve depoda hiçbir yerde okunmuyordu. Oyuncuya
"TAKLA! +300" gösteriliyor, o puan hiçbir sonuca girmiyordu. Yani oyunun
merkezî takasının ÖDÜL TARAFI yoktu ve `bravado_test.gd` yeşildi, çünkü o
test `_style`in ARTTIĞINI sınıyordu — tüketen olup olmadığını değil.

Bu, derlemenin, testlerin ve kapıların hepsinin birden kaçırdığı bir kusur
sınıfı: kod çalışıyor, sayı üretiyor, sayı çöpe gidiyor.

★ TESTLER OKUYUCU SAYILMAZ. Bir değeri yalnız testin okuması, o değerin oyunda
  bir işe yaradığını göstermez — tam tersine, `_style`te olduğu gibi kusurun
  en net işaretidir. Rapor bunu ayrıca yazar.

★ YANLIŞ POZİTİF BEKLENİR. Godot'ta bir üye dışarıdan `get("ad")`, `set()`,
  sinyal ya da sahne dosyasından okunabilir. Araç bunları da arar ama her
  yolu yakalayamaz; çıktı bir KUSUR LİSTESİ değil İNCELEME LİSTESİDİR.

Kullanım:
    python3 tools/qa/olu_deger.py              # tüm oyunlar
    python3 tools/qa/olu_deger.py bibo-tumble
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
OYUNLAR = ["aurora-2048", "bibo-bash", "bibo-dash", "bibo-market",
           "bibo-tumble", "card-royale", "ilmek", "night-hunt",
           "okey-classic", "payanda", "sudoku-mozaik"]

# Sınıf düzeyinde üye tanımı: girintisiz `var ad` / `@export var ad` /
# `static var ad`.
#
# ── `static var` GÖRÜNMEZDİ (bulundu 2026-10-11, DOĞRULANDI) ─────────────
# Desen yalnız `var` ve `@export ... var` ile BAŞLAYAN satırı görüyordu.
# Depoda **108 `static var` tanımı** var ve hiçbiri inceleniyor, hiçbiri
# sayılıyordu. Ölü değer taraması, sınıf düzeyindeki durumun önemli bir
# bölümünü hiç görmeden "temiz" diyordu.
UYE = re.compile(r'^(?:@export[^\n]*\s+)?(?:static\s+)?var\s+([A-Za-z_]\w*)',
                 re.M)
# Yalnız yazma sayılan biçimler — ada göre derlenir (şablon, desen değil).
#
# BİLEŞİK ATAMA DA YAZMADIR. `_style += 100` teknik olarak değeri okur, ama
# yalnız kendini güncellemek için. Aradığımız kusur tam olarak budur: değer
# birikiyor, kimse TÜKETMİYOR. Bileşik atamayı okuma saymak `_style`i
# gizlerdi.
YAZMA_SABLON = r'^\s*(?:self\.)?{0}\s*(?:=|\+=|-=|\*=|/=|\|=|&=)(?!=)'


## YORUMLAR SOYULUR — KARŞI SINAMA BUNU DAYATTI.
##
## İlk sürüm yorum satırlarını da tarıyordu ve karşı sınama DÜŞTÜ: `_style`in
## okuyucusunu kaldırdım, araç yine "okunuyor" dedi. Sebep, kusuru anlatan
## YORUMUN içinde `_style` adının geçmesiydi. Yani araç tam olarak kurulduğu
## kusuru, o kusuru belgeleyen yorum yüzünden kaçırıyordu.
##
## Sınır: `#` karakteri bir dizgenin içinde de geçebilir (renk kodu "#FF0000").
## Bu yüzden yalnız satır başındaki ya da boşlukla ayrılmış `#` soyulur; renk
## kodları dizge içinde kaldığı için etkilenmez.
_YORUM = re.compile(r'(?:^|\s)#.*$')


def _soy(t: str) -> str:
    return "\n".join(_YORUM.sub("", ln) for ln in t.splitlines())


def _kaynaklar(kok: Path) -> list[Path]:
    out: list[Path] = []
    for alt in ("scripts", "addons", "scenes"):
        d = kok / alt
        if d.is_dir():
            out += [p for p in d.rglob("*") if p.suffix in (".gd", ".tscn")]
    return out


def tara(oyun: str) -> list[tuple[str, str, int, bool]]:
    kok = REPO / "games" / oyun
    if not kok.is_dir():
        return []
    kaynak = _kaynaklar(kok)
    metin = {p: _soy(p.read_text(errors="ignore")) for p in kaynak}
    test_d = kok / "tests"
    test_metin = ""
    if test_d.is_dir():
        for p in test_d.rglob("*.gd"):
            test_metin += _soy(p.read_text(errors="ignore"))

    bulgu: list[tuple[str, str, int, bool]] = []
    for p in kaynak:
        if p.suffix != ".gd":
            continue
        s = metin[p]
        for m in UYE.finditer(s):
            ad = m.group(1)
            if ad.startswith("__") or len(ad) < 3:
                continue
            satir = s[: m.start()].count("\n") + 1
            yaz = re.compile(YAZMA_SABLON.format(re.escape(ad)))
            kelime = re.compile(r'\b' + re.escape(ad) + r'\b')
            okundu = False
            for q, t in metin.items():
                for ln in t.splitlines():
                    if not kelime.search(ln):
                        continue
                    sade = ln.strip()
                    # kendi tanımı okuma değildir
                    if q == p and (sade.startswith("var " + ad)
                                   or sade.startswith("@export")):
                        continue
                    # saf yazma satırı: sağ tarafta kendi adı geçmiyorsa okuma yok
                    m2 = yaz.match(ln)
                    if m2 is not None and not kelime.search(ln[m2.end():]):
                        continue
                    okundu = True
                    break
                if okundu:
                    break
            if okundu:
                continue
            testte = re.search(r'\b' + re.escape(ad) + r'\b', test_metin) is not None
            bulgu.append((str(p.relative_to(REPO)), ad, satir, testte))
    return bulgu


## ── KAÇ ÜYE İNCELENDİ — "TEMİZ" BUNU SÖYLEMEDEN BİLGİ TAŞIMAZ ───────────
##
## BULUNDU (2026-10-11, DOĞRULANDI): `tara()` hem "ölü değer yok" hem "oyun
## dizini yok / kaynak bulunamadı" durumunda BOŞ LİSTE döndürüyordu ve
## `main()` ikisini de "── <oyun>: temiz" diye basıyordu. Rapor hiçbir yerde
## kaç üye incelendiğini yazmıyordu; sıfır aday ile kusursuz tarama ayırt
## edilemiyordu (STUDYO_STANDARDI §0.9).
def kapsam_say(oyun: str) -> tuple[int, int]:
    """(taranan dosya, bulunan sınıf düzeyi üye) — hükümden bağımsız sayım."""
    kok = REPO / "games" / oyun
    if not kok.is_dir():
        return (0, 0)
    dosya = 0
    uye = 0
    for p in kok.rglob("*.gd"):
        sp = str(p)
        if "/android/" in sp or "/build/" in sp or "/.godot/" in sp:
            continue
        try:
            metin = p.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        dosya += 1
        uye += len(UYE.findall(metin))
    return (dosya, uye)


def main() -> int:
    hedef = [a for a in sys.argv[1:] if not a.startswith("--")] or OYUNLAR
    print("[ölü değer] yazılan ama okunmayan üyeler — İNCELEME listesi")
    print("            (testin okuması okuma sayılmaz; bkz. modül başlığı)")
    toplam = 0
    olculemeyen: list[str] = []
    for oyun in hedef:
        b = tara(oyun)
        df, uy = kapsam_say(oyun)
        if df == 0 or uy == 0:
            # SIFIR ÖLÇÜM BULGUDUR: dizin yok ya da hiç üye bulunamadı.
            olculemeyen.append(oyun)
            print(f"\n── {oyun}: ÖLÇÜLEMEDİ — {df} dosya · {uy} üye "
                  f"(dizin yok ya da desen hiçbir şey bulmadı)")
            continue
        if not b:
            print(f"\n── {oyun}: temiz ({uy} üye · {df} dosya incelendi)")
            continue
        print(f"\n── {oyun}: {len(b)} aday ({uy} üye · {df} dosya incelendi)")
        for dosya, ad, satir, testte in b:
            not_ = "  ← YALNIZ TEST OKUYOR" if testte else ""
            print(f"   {dosya}:{satir}  {ad}{not_}")
        toplam += len(b)
    print(f"\n[ölü değer] {toplam} aday")
    return 0


if __name__ == "__main__":
    sys.exit(main())
