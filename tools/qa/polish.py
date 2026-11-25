#!/usr/bin/env python3
"""Umuty QA — CİLA ÖLÇERİ (look.py'nin bir üst katmanı).

NEDEN AYRI BİR ARAÇ: `look.py` bir TABAN denetimidir — "düz aydınlatılmış,
soluk, yüzen nesneli" bir sahneyi yakalar. Ama o beş ölçütü geçmek bir karenin
"ticari kalitede görünüyor" olduğunu KANITLAMAZ; yalnız bariz kusurların
olmadığını söyler. Kullanıcı çıtayı rakiplerin seviyesine koydu, dolayısıyla
tabanı değil TAVANI ölçen göstergelere ihtiyaç var.

Buradaki altı gösterge, ticari mobil oyun karelerini amatör karelerden ayıran
ölçülebilir özelliklerden seçildi:

  ton_araligi   Histogram gerçekten kullanılıyor mu? Ucuz görünen kareler
                orta tonlara yığılır: ne gerçek siyah ne gerçek beyaz vardır,
                görüntü "sisli" durur. Sağlıklı bir karede gölge/orta/ışık
                bölgelerinin üçü de doludur. 1.0 = mükemmel dağılım.

  detay_yogun   Sobel kenar yoğunluğu. Çok düşükse sahne BOŞ (büyük düz
                alanlar), çok yüksekse GÜRÜLTÜLÜ. Ticari kareler dar bir
                bantta durur; hedef 0.06–0.20.

  detay_egimi   Detay dağılımı. Ticari sahnede kahraman öğe keskin, arka plan
                sadedir (dikkat yönlendirme). Her yerde eşit detay, "her şey
                aynı ölçüde önemli" demektir ve göz nereye bakacağını bilemez.
                Merkez bandın kenar yoğunluğu / çevre bandınki; 1.15+ hedef.

  renk_odagi    Baskın ton sayısı. Ticari sanat yönü 2–3 baskın ton + 1 vurgu
                kullanır. Ton sayısı çoksa palet ÇAMURLU, tekse sahne CANSIZ.
                Hedef 2–4 baskın ton ve vurgu tonunun varlığı.

  vurgu_isik    Parlak vurguların (specular/bloom) varlığı ve oranı. Hiç yoksa
                yüzeyler kâğıt gibi durur — malzeme hissi vurgudan doğar.
                0.004–0.05 arası sağlıklı; üstü patlama, altı mat.

  derinlik      Hava perspektifi. Uzak düzlem yakına göre AÇILMALI ve
                DOYGUNLUĞUNU KAYBETMELİ; bu olmadan sahne katmansız, kartondan
                kesilmiş gibi görünür. Üst bandın doygunluk/parlaklık farkı.

⚠ HANGİ KARE: yalnız `tools/qa/play.py` ile alınan GERÇEK OYUN VİDEOSUNDAN
çıkarılan kareler. `inspect.gd` kareleri çerçevelemeyi yanlış yapabiliyor.

Kullanım: python3 tools/qa/polish.py kare1.png kare2.png ...
"""
from __future__ import annotations

import colorsys
import sys
from pathlib import Path

from PIL import Image, ImageFilter

# (ad, alt_sinir, ust_sinir) — None = o yönde sınır yok
ESIKLER = [
    ("ton_araligi", 0.55, None),
    ("detay_yogun", 0.06, 0.22),
    ("detay_egimi", 1.15, None),
    ("renk_odagi", 2.0, 4.0),
    ("vurgu_isik", 0.004, 0.05),
    ("derinlik", 0.10, None),
]


def _lum_list(im: Image.Image) -> list[float]:
    return [(0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0 for r, g, b in im.getdata()]


def _oyun_alani(path: str) -> Image.Image:
    """HUD şeritlerini dışarıda bırak: üst %28 ve alt %10 arayüz olabilir."""
    im = Image.open(path).convert("RGB")
    w, h = im.size
    return im.crop((0, int(h * 0.28), w, int(h * 0.90)))


def ton_araligi(im: Image.Image) -> float:
    """Gölge/orta/ışık bölgelerinin üçü de dolu mu.

    Basit bir "kontrast" ölçüsü yeterli değil: tek bir parlak nokta standart
    sapmayı şişirir ama görüntü hâlâ sisli olabilir. Bu yüzden histogram üç
    bölgeye ayrılıp EN ZAYIF bölgenin payı ölçülüyor — zincir en zayıf halkası
    kadar güçlüdür.
    """
    lum = _lum_list(im.resize((256, 256)))
    n = len(lum)
    golge = sum(1 for x in lum if x < 0.25) / n
    orta = sum(1 for x in lum if 0.25 <= x < 0.65) / n
    isik = sum(1 for x in lum if x >= 0.65) / n
    # ideal dağılım kabaca 0.30 / 0.45 / 0.25; en zayıf bölgeyi hedefine oranla
    puanlar = [golge / 0.22, orta / 0.35, isik / 0.14]
    return min(1.0, min(puanlar))


def _kenar(im: Image.Image) -> Image.Image:
    """Kenar haritası — PIL'in bıraktığı HAYALİ ÇERÇEVE kırpılarak.

    ── ÖLÇÜLEN KUSUR (2026-10-14, araç körlük taraması — DOĞRULANDI) ──────
    PIL `FIND_EDGES` çekirdeği 1 piksellik ÇERÇEVEYİ kaynak değeriyle
    bırakır; orada gerçek bir kenar olmasa bile. Ölçüldü: tamamen DÜZ
    (tek renk) 200×200 bir görüntüde 796 sıfır-olmayan piksel çıkıyor ve
    **796'sının 796'sı çerçevede**, iç bölge tam 0,0000.

    İki sonucu vardı:
      · `detay_yogun` düz bir karede bile sıfırdan büyük çıkıyordu;
      · hayali kenarların TAMAMI çevre bandına düştüğü için `detay_egimi`
        (merkez/çevre oranı) tek yönlü ve sistematik olarak bozuluyordu —
        ki bu aracın asıl ölçtüğü şey.

    Künye "Sobel" diyordu; `FIND_EDGES` Sobel değil, 3×3 Laplace benzeri
    bir çekirdektir ve kenar davranışı farklıdır. Çerçeveyi kırpmak
    hayali kenarı kaynağında yok eder.
    """
    e = im.convert("L").filter(ImageFilter.FIND_EDGES)
    w, h = e.size
    if w > 2 and h > 2:
        e = e.crop((1, 1, w - 1, h - 1))
    return e


def detay(im: Image.Image) -> tuple[float, float]:
    """Kenar yoğunluğu ve merkez/çevre detay eğimi."""
    small = im.resize((320, 320))
    e = _kenar(small)
    px = list(e.getdata())
    n = len(px)
    yogun = sum(1 for v in px if v > 34) / n
    # merkez bandı (kahraman alan) ile çevre bandını ayır
    merkez = e.crop((80, 80, 240, 240))
    mp = list(merkez.getdata())
    m_yogun = sum(1 for v in mp if v > 34) / max(len(mp), 1)
    cevre_n = n - len(mp)
    c_yogun = (sum(1 for v in px if v > 34) - sum(1 for v in mp if v > 34)) / max(cevre_n, 1)
    egim = m_yogun / max(c_yogun, 1e-4)
    return yogun, egim


def renk_odagi(im: Image.Image) -> float:
    """Baskın ton sayısı (12 dilimlik ton histogramında %8'i aşan dilimler).

    Doygunluğu düşük pikseller SAYILMAZ: gri bir duvarın "tonu" tesadüfidir ve
    palet ölçümünü kirletir.
    """
    small = im.resize((200, 200))
    kova = [0.0] * 12
    toplam = 0.0
    for r, g, b in small.getdata():
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        if s < 0.18 or v < 0.10:
            continue
        w = s * v
        kova[int(h * 12) % 12] += w
        toplam += w
    if toplam <= 0.0:
        return 0.0
    return float(sum(1 for k in kova if k / toplam > 0.08))


def vurgu_isik(im: Image.Image) -> float:
    """Yerel ortalamanın belirgin üstünde kalan parlak piksellerin oranı.

    Mutlak parlaklık kullanılmıyor: gündüz sahnesinde her şey parlaktır ama
    VURGU, çevresinden ayrılan noktadır. Yerel karşılaştırma bunu yakalar.
    """
    small = im.resize((320, 320))
    lum = _lum_list(small)
    blur = _lum_list(small.filter(ImageFilter.GaussianBlur(11)))
    n = len(lum)
    return sum(1 for a, b in zip(lum, blur) if a > b * 1.45 and a > 0.55) / n


def derinlik(path: str) -> float:
    """Hava perspektifi: uzak düzlem açılıp doygunluğunu kaybediyor mu.

    Üst band (uzak) ile alt band (yakın) arasındaki doygunluk farkı + parlaklık
    farkı. Katmansız, kartondan kesilmiş sahnelerde ikisi de sıfıra yakındır.
    """
    im = Image.open(path).convert("RGB")
    w, h = im.size
    uzak = im.crop((0, int(h * 0.30), w, int(h * 0.48))).resize((120, 60))
    yakin = im.crop((0, int(h * 0.66), w, int(h * 0.88))).resize((120, 60))

    def olc(x: Image.Image) -> tuple[float, float]:
        px = list(x.getdata())
        s = sum(colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)[1] for r, g, b in px) / len(px)
        l = sum((0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0 for r, g, b in px) / len(px)
        return s, l

    us, ul = olc(uzak)
    ys, yl = olc(yakin)
    # uzak DAHA AZ doygun ve DAHA AÇIK olmalı; iki etkiyi topluyoruz
    return max(0.0, (ys - us)) + max(0.0, (ul - yl))


def analiz(path: str) -> dict:
    oyun = _oyun_alani(path)
    yogun, egim = detay(oyun)
    return {
        "ton_araligi": ton_araligi(oyun),
        "detay_yogun": yogun,
        "detay_egimi": egim,
        "renk_odagi": renk_odagi(oyun),
        "vurgu_isik": vurgu_isik(oyun),
        "derinlik": derinlik(path),
    }


def _isaret(ad: str, v: float) -> str:
    for nm, alt, ust in ESIKLER:
        if nm != ad:
            continue
        if alt is not None and v < alt:
            return "✗"
        if ust is not None and v > ust:
            return "✗"
        return "✓"
    return " "


# ── TÜRE GÖRE GEÇERSİZ GÖSTERGELER ───────────────────────────────────────────
#
# Her ölçüt her tür için anlamlı değildir. `derinlik` HAVA PERSPEKTİFİNİ ölçer:
# uzak düzlem yakına göre açılıyor ve doygunluğunu kaybediyor mu. Tepeden bakan
# bir MASA oyununda (okey, kart) uzak düzlem YOKTUR — masa tek bir düzlemdir.
# Orada `derinlik` her zaman 0.000 çıkar ve bu bir kusur değil, ölçütün o türe
# uymamasıdır. Ölçütü gevşetmek yanlış olurdu: 3B sahnelerde `derinlik` gerçek
# ve önemli bir eksiği yakalıyor (night-hunt ve tumble'da tam olarak onu yakaladı).
#
# Bu yüzden ölçüt DEĞİŞMİYOR, yalnız uygulanmadığı tür bildiriliyor.
# Kullanım: python3 tools/qa/polish.py --tur masa kare.png
TUR_GECERSIZ = {
    "masa": ["derinlik"],      # okey, kart oyunları — tek düzlem, uzak plan yok
    "arayuz": ["derinlik", "detay_egimi"],   # menü/HUD kareleri — sahne değil
}


def main(argv: list[str]) -> int:
    tur = ""
    if "--tur" in argv:
        i = argv.index("--tur")
        if i + 1 < len(argv):
            tur = argv[i + 1]
            del argv[i:i + 2]
    gecersiz = TUR_GECERSIZ.get(tur, [])
    if tur and tur not in TUR_GECERSIZ:
        print("uyarı: bilinmeyen tür '%s' — bilinenler: %s"
              % (tur, ", ".join(sorted(TUR_GECERSIZ))))
    if not argv:
        print(__doc__)
        return 2
    basliklar = [e[0] for e in ESIKLER]
    print("%-26s %s" % ("kare", "  ".join("%12s" % b for b in basliklar)))
    kotu = 0
    for p in argv:
        if not Path(p).exists():
            print("%-26s (dosya yok)" % Path(p).name)
            kotu += 1
            continue
        a = analiz(p)
        satir = "%-26s" % Path(p).name
        for b in basliklar:
            # Geçersiz gösterge SAKLANMAZ, "—" ile işaretlenir. Gizlemek, sayının
            # neden yok olduğunu altı ay sonra kimseye açıklamaz.
            im = "—" if b in gecersiz else _isaret(b, a[b])
            satir += "  %9.3f %s" % (a[b], im)
        print(satir)
        kotu += sum(1 for b in basliklar
                    if b not in gecersiz and _isaret(b, a[b]) == "✗")
    if gecersiz:
        print("\n(tür '%s': %s göstergesi bu türde geçersiz — sayılmadı)"
              % (tur, ", ".join(gecersiz)))
    print("\ntoplam başarısız gösterge: %d" % kotu)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
