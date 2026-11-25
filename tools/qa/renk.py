#!/usr/bin/env python3
"""Umuty QA — KIRMIZI-YEŞİL TEK BAŞINA BİLGİ TAŞIYOR MU?

`docs/STUDYO_STANDARDI.md` §5: *renk daima ikinci bir işaretle (biçim, simge,
yazı) birlikte kullanılır.* Kaynak Xbox Accessibility Guidelines: kırmızı ve
yeşil, belirli renk körlüğü türlerinde ayırt edilemez; durum yalnız renkle
anlatılıyorsa o oyuncu için bilgi YOKTUR.

Erkeklerin yaklaşık %8'i kırmızı-yeşil renk körü. Mobil oyunda bu, hedef
kitlenin on ikide biri demek.

NE ARAR: koşullu renk seçimi — `Color(kırmızı) if x else Color(yeşil)` gibi.
Bulunca aynı ifadede/yakınında METİN ya da SİMGE de değişiyor mu diye bakar.
Yalnız renk değişiyorsa aday olarak bildirir.

ARAÇ ADAY ÜRETİR, KARAR VERMEZ. Her aday gözle doğrulanır; yanlış alarmın
neden yanlış olduğu koda not düşülür (bkz. `desen.py` aynı disiplin).

Kullanım: python3 tools/qa/renk.py [--oyun <ad>]
"""
from __future__ import annotations

import argparse
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]

# ── RENK AİLESİ RGB'DEN BELİRLENİR ─────────────────────────────────────────
# İlk sürüm hex'i karakter aralığıyla sınıflandırmaya çalıştı ve hem kırılgandı
# hem de `re.I` ile geçersiz aralık ürettiği için çalışmadı. Doğrusu: rengi
# ayrıştır, RGB'ye bak. Ölçüt basit ve savunulabilir — baskın kanal ve fark.
HEX = re.compile(r'Color\(\s*"#?([0-9A-Fa-f]{6})(?:[0-9A-Fa-f]{2})?"\s*\)')
ADLI = re.compile(r'Color\.(RED|GREEN|CRIMSON|LIME|FOREST_GREEN|DARK_RED|'
                  r'LIGHT_GREEN|SEA_GREEN|FIREBRICK|TOMATO)\b')
ADLI_AILE = {"RED": "k", "CRIMSON": "k", "DARK_RED": "k", "FIREBRICK": "k",
             "TOMATO": "k", "GREEN": "y", "LIME": "y", "FOREST_GREEN": "y",
             "LIGHT_GREEN": "y", "SEA_GREEN": "y"}


def _aile(rgb: tuple[int, int, int]) -> str | None:
    """'k' kırmızı ailesi · 'y' yeşil ailesi · None ayırt edici değil."""
    r, g, b = rgb
    if max(r, g, b) < 60:               # neredeyse siyah — renk bilgisi taşımaz
        return None
    if r > g + 40 and r > b + 20:
        return "k"
    if g > r + 40 and g > b + 20:
        return "y"
    return None


def _aileler(satir: str) -> set[str]:
    o = set()
    for h in HEX.findall(satir):
        a = _aile((int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)))
        if a:
            o.add(a)
    for ad in ADLI.findall(satir):
        o.add(ADLI_AILE[ad])
    return o


# İkinci işaret: metin, simge, biçim, kalınlık değişimi
# ── İKİNCİ İŞARET: RENKTEN BAŞKA NE BİLGİ TAŞIYOR ─────────────────────────
#
# Beş aday gözle doğrulandı (2026-10-10) ve BEŞİ DE temiz çıktı; beşinin de
# ikinci işareti bu listede YOKTU:
#   · çubuk UZUNLUĞU bilgiyi taşır (`scale`, `size.x * oran`, `Rect2(... * frac`)
#     — renk yalnız pekiştiriyor (market:509 künyesi bunu açıkça yazıyor)
#   · sayı yazılıyor (`draw_string` ile "%d/%d") — card-royale can çubuğu
#   · işaret HER ZAMAN basılıyor (`"%+d"`) — okey puan tablosu
#   · eşik altında ÇERÇEVE çiziliyor (`draw_rect(..., false, ...)`) — night-hunt
#
# Liste bunlarla genişletildi. Fazla geniş olup olmadığı KARŞI SINAMAYLA
# denetlenir (`--kendini-sina`): saf bir ihlal hâlâ yakalanmalı.
IKINCI_ISARET = re.compile(
    r'\btr\(|\.text\b|ikon\(|icon\b|texture\b|\bshape\b|border_width|'
    r'outline|underline|italic|bold|font_size|scale\b|rotation\b|✓|✗|●|○|'
    r'draw_string|%\+d|%d|size\.x|size\.y|\bfrac\b|\boran\b|'
    r'draw_rect\([^)]*false', re.I)


## ── MUAFİYET AÇIK VE GREPLENEBİLİR OLMALI ────────────────────────────────
##
## Yanlış alarmı susturmanın iki kötü yolu var: (a) kuralı gevşetmek —
## gerçek ihlalleri de kaçırır; (b) yorum yazıp aracın yine bağırmasına
## katlanmak — kapı hiçbir zaman yeşile dönmez ve zamanla okunmaz olur.
##
## Üçüncü yol: muafiyet KODA YAZILIR, araç tanır, ve `grep -rn
## "renk-denetimi:"` ile tamamı bir bakışta denetlenir. İşaretin yanına
## gerekçe yazmak zorunludur (işaretten sonra en az bir sözcük aranır).
##
## İŞARET BİTİŞİK OLMALI — bloğun penceresi içinde (en çok 3 satır yukarıda).
## Pencereyi genişletmek, bir muafiyetin KOMŞU bloğu da sessizce susturmasına
## yol açardı; muafiyet sessiz olursa denetimden beter olur.
MUAF = re.compile(r'renk-denetimi:\s*\S+')


def _betikler(oyun: str | None):
    for g in sorted((KOK / "games").iterdir()):
        if not g.is_dir() or (oyun and g.name != oyun):
            continue
        if g.name == "Eski":
            continue          # arşiv — sevk edilmiyor, denetim dışı
        for p in sorted(g.rglob("*.gd")):
            s = str(p)
            if "/android/" in s or "/build/" in s or "/.godot/" in s:
                continue
            yield g.name, p


## ── ÇOK SATIRLI `if/else` KÖR NOKTASIYDI — ÖLÇÜLDÜ (2026-10-10) ──────────
##
## Araç `" if "` ile `"Color"`ın AYNI SATIRDA olmasını şart koşuyordu, yani
## yalnız tek satırlık üçlü işleci görüyordu. GDScript'te durum rengi çoğu
## kez çok satırlı yazılır:
##
##     if oran > 0.5:
##         ct = Color("#4CAF50")
##     else:
##         ct = Color("#E5484D")
##
## Ölçüldü: aracın evreni 82 tek satırlık aday (yalnız 1'i kırmızı-yeşil),
## görmediği ise 5 çok satırlı kırmızı-yeşil bloktu. Araç "bulunamadı"
## diyordu — beşine hiç BAKMAMIŞTI. Bu, deponun dördüncü tuzağı: kalıbı
## eşleşmeyen denetim "sorun yok" der, "bakamadım" demez.
def _bloklar(satirlar: list[str]):
    """Tek satırlık ifadeleri ve çok satırlı if/elif/else zincirlerini verir."""
    i = 0
    n = len(satirlar)
    while i < n:
        ham = satirlar[i]
        s = ham.lstrip()
        if s.startswith("#"):
            i += 1
            continue
        if s.startswith(("if ", "elif ")):
            girinti = len(ham) - len(s)
            j = i + 1
            # Zincir: girintisi büyük olan gövde satırları + else/elif başları.
            while j < n and j < i + 16:
                cur = satirlar[j]
                if cur.strip():
                    g = len(cur) - len(cur.lstrip())
                    if g <= girinti and not cur.lstrip().startswith(("elif", "else")):
                        break
                j += 1
            # ── GERİYE BAKIŞ KALDIRILDI: SESSİZ KAÇIRMA ÜRETİYORDU ────
            #
            # Önce `i-3`ten başlatmıştım ki okey'in `"%+d"`si (ifden üç
            # satır önce) ikinci işaret sayılsın ve yanlış alarm üretmesin.
            # KARŞI SINAMA bunun bedelini gösterdi: iç içe bir ihlalde
            # DIŞ bloktaki ilgisiz bir `.text` geriye bakışa giriyor ve
            # içteki gerçek ihlali SUSTURUYOR ("iç içe ihlal" sınaması
            # düştü).
            #
            # İkisi arasında seçim: yanlış alarm mı, sessiz kaçırma mı.
            # Bu depoda sessiz kaçırma çok daha pahalı — araç zaten "aday
            # üretir, karar vermez" diye tasarlandı ve yanlış alarmın
            # gerekçesi `# renk-denetimi:` ile koda yazılıp greplenebiliyor.
            # Pencere artık YALNIZ bloğun kendisi.
            yield i, "\n".join(satirlar[i:j])
            # İÇ İÇE BLOKLAR ATLANMAZ. Önce `i = j` yazmıştım: dış blok
            # tüketilince içindeki `if`ler hiç yield edilmiyordu ve dış
            # bloğun HERHANGİ bir yerindeki ikinci işaret, içteki gerçek
            # bir ihlali susturabilirdi. Kendi düzeltmem yeni bir kör nokta
            # üretiyordu — karşı sınama bunu yakaladı (`--kendini-sina`
            # içindeki "iç içe ihlal" durumu).
            i += 1
            continue
        if " if " in ham and "Color" in ham:
            yield i, "\n".join(satirlar[max(0, i - 2):i + 3])
        i += 1


## Son taramanın KAPSAMI — 9. kural: bir ✓ kaç şey ölçtüğünü söylemiyorsa
## bilgi taşımaz. "Bulunamadı" cümlesi, hiç bakılmadığında da aynı görünür.
KAPSAM = {"blok": 0, "kirmizi_yesil": 0, "ikinci_isaret": 0, "muaf": 0}


def tara(oyun: str | None = None, govde: str | None = None
         ) -> list[tuple[str, str, int, str]]:
    for k in KAPSAM:
        KAPSAM[k] = 0
    adaylar = []
    kaynaklar = ([("sinama", None, govde)] if govde is not None
                 else [(ad, p, None) for ad, p in _betikler(oyun)])
    for ad, p, metin in kaynaklar:
        if metin is None:
            metin = p.read_text(encoding="utf-8", errors="replace")
        satirlar = metin.split("\n")
        for i, blok in _bloklar(satirlar):
            KAPSAM["blok"] += 1
            if "Color" not in blok:
                continue
            if _aileler(blok) != {"k", "y"}:
                continue
            KAPSAM["kirmizi_yesil"] += 1
            if IKINCI_ISARET.search(blok):
                KAPSAM["ikinci_isaret"] += 1
                continue
            # MUAFİYET İÇİN BİR SATIRLIK PENCERE — ikinci işaret için DEĞİL.
            # Geriye bakış ikinci işaret için kaldırıldı (sessiz kaçırma
            # üretiyordu), ama muafiyet işareti doğal olarak bloğun ÜSTÜNE
            # yazılır. Tek satır güvenli: bir satır yukarısı başka bir
            # bloğa ait olamaz. İki satır olsaydı bir muafiyet komşu bloğu
            # da susturabilirdi.
            onceki = satirlar[i - 1] if i > 0 else ""
            if MUAF.search(blok) or MUAF.search(onceki):
                KAPSAM["muaf"] += 1
                continue          # gerekçesi koda yazılmış muafiyet
            yol = "(sınama)" if p is None else str(p.relative_to(KOK))
            kayit = (ad, yol, i + 1, satirlar[i].strip()[:95])
            if kayit not in adaylar:
                adaylar.append(kayit)   # pencereler örtüşüyor, satır tekrarlamasın
    return adaylar


## ── KARŞI SINAMA: NÖBETÇİ ATEŞ EDİYOR MU ─────────────────────────────────
## İkinci-işaret listesi genişletildi; fazla geniş olursa araç HİÇBİR ŞEYİ
## yakalamaz ve yine "temiz" der. Saf bir ihlal (yalnız renk değişiyor,
## başka hiçbir işaret yok) hem tek satırlık hem çok satırlı biçimde
## sınanır. Bu, "sınanmamış nöbetçi nöbet tuttuğunu yalnız iddia eder"
## kuralının bu araçtaki karşılığı.
SINAMA_IHLAL_COK = """
func _durum(iyi):
\tvar c: Color
\tif iyi:
\t\tc = Color("#22C55E")
\telse:
\t\tc = Color("#EF4444")
\tplaka.modulate = c
"""

SINAMA_IHLAL_TEK = """
func _durum(iyi):
\tplaka.modulate = Color("#22C55E") if iyi else Color("#EF4444")
"""

SINAMA_TEMIZ = """
func _durum(iyi):
\tvar c: Color
\tif iyi:
\t\tc = Color("#22C55E")
\t\tplaka.text = "TAMAM"
\telse:
\t\tc = Color("#EF4444")
\t\tplaka.text = "HATA"
\tplaka.modulate = c
"""


## İÇ İÇE İHLAL: dış blokta ikinci işaret VAR (`.text`), içteki renk
## koşulunda YOK. Dış blok tüketilirse bu ihlal görünmez olur.
SINAMA_IHLAL_ICICE = '''
func _durum(iyi, sayi):
\tif sayi > 0:
\t\tplaka.text = "%d" % sayi
\t\tvar c: Color
\t\tif iyi:
\t\t\tc = Color("#22C55E")
\t\telse:
\t\t\tc = Color("#EF4444")
\t\tsimge.modulate = c
'''


def kendini_sina() -> int:
    hata = 0
    for ad, govde, bekle in (("çok satırlı ihlal", SINAMA_IHLAL_COK, True),
                             ("tek satırlık ihlal", SINAMA_IHLAL_TEK, True),
                             ("iç içe ihlal", SINAMA_IHLAL_ICICE, True),
                             ("ikinci işaretli temiz", SINAMA_TEMIZ, False)):
        bulundu = len(tara(govde=govde)) > 0
        iyi = bulundu == bekle
        print("  %-24s bekle=%-5s bulundu=%-5s %s"
              % (ad, bekle, bulundu, "✓" if iyi else "✗"))
        if not iyi:
            hata += 1
    return hata


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--oyun", default="")
    ap.add_argument("--kendini-sina", action="store_true",
                    help="aracı kendi üzerinde sına (karşı sınama)")
    a = ap.parse_args()
    if a.kendini_sina:
        print("[renk] KARŞI SINAMA — nöbetçi ateş ediyor mu?")
        h = kendini_sina()
        print("[renk] -> %s" % ("TEMİZ" if h == 0 else "%d SINAMA DÜŞTÜ" % h))
        return 0 if h == 0 else 1
    adaylar = tara(a.oyun or None)
    for ad, yol, n, metin in adaylar:
        print(f"  ✗ {yol}:{n}")
        print(f"      {metin}")
    if adaylar:
        print(f"\n[renk] {len(adaylar)} aday — durum YALNIZ kırmızı/yeşil ile "
              f"anlatılıyor olabilir.")
        print("[renk] Her birine ikinci bir işaret ekle (metin · simge · biçim).")
        print("[renk] Yanlış alarmsa koda gerekçesini yaz — araç aday üretir, karar vermez.")
        return 1
    print("[renk] %d koşullu blok tarandı · %d'si kırmızı+yeşil · "
          "%d'si ikinci işaret taşıyor · %d muaf (gerekçeli)"
          % (KAPSAM["blok"], KAPSAM["kirmizi_yesil"],
             KAPSAM["ikinci_isaret"], KAPSAM["muaf"]))
    if KAPSAM["kirmizi_yesil"] == 0:
        # SIFIR ADAY BULGUDUR. Hiç kırmızı-yeşil koşullu blok bulunmadıysa
        # ya gerçekten yok ya da tarayıcı kör; ikisi aynı çıktıyı verir.
        print("[renk] UYARI: hiç kırmızı+yeşil blok bulunamadı — tarayıcı "
              "kör olabilir. `--kendini-sina` ile nöbetçiyi doğrula.")
    print("[renk] kırmızı-yeşil tek başına bilgi taşıyan koşullu renk bulunamadı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
