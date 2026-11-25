#!/usr/bin/env python3
"""Umuty — AÇILIŞ GÖRSELİ (boot splash) ÜRETİCİSİ.

NEDEN VAR: sekiz oyunun HİÇBİRİNDE açılış görseli ayarlı değildi; hepsi
Godot'un varsayılan "GODOT / Game engine" logosuyla açılıyordu. Emülatörde
bibo-dash açılırken tam olarak bu görüldü. Oyuncunun gördüğü İLK KARE motorun
markasıysa, uygulama yayınlanmış bir ürün gibi durmaz — ve bu, mağaza
sayfasına harcanan bütün emeği ilk saniyede zayıflatır.

NE ÜRETİR: oyunun kendi ikon resmini marka renkli bir zemine oturtur ve
`assets/branding/acilis.png` olarak yazar, sonra `project.godot`'a bağlar.
Yeni varlık indirilmez — her oyunun `store/icon-512.png`'si zaten var ve
lisansı temiz.

TASARIM: ikon merkezde, altında ince bir marka çizgisi. Yazı BASILMAZ —
açılış görseli her cihazda farklı oranda gerilir ve metin ilk kırpılan şeydir;
ikon ise merkezde kalır. Godot görseli `bg_color` üstüne ORTALAR.

Kullanım:
    python3 tools/store/acilis.py --hepsi
"""
from __future__ import annotations

import argparse
import pathlib
import re
import sys

from PIL import Image, ImageDraw, ImageFilter

KOK = pathlib.Path(__file__).resolve().parents[2]

## Oyun → (iç renk, dış renk). `store_art.py`'deki marka paletiyle aynı.
PALET = {
    "bibo-bash":    ("#FF9A6B", "#7A2740"),
    "bibo-dash":    ("#FFD36B", "#8A3A18"),
    "bibo-tumble":  ("#8FE8FF", "#173E7A"),
    "bibo-market":  ("#FFDE8F", "#8A4218"),
    "aurora-2048":  ("#9C8BFF", "#1B1440"),
    "card-royale":  ("#4FD08A", "#0E3A2A"),
    "okey-classic": ("#5FD89A", "#0C3A26"),
    "night-hunt":   ("#C0392B", "#1A0E0E"),
}

BOY = 1024          # kare; Godot ortalar ve gerekirse ölçekler
IKON_ORAN = 0.46    # ikonun kenar uzunluğunun görsele oranı


def _hex(s: str) -> tuple[int, int, int]:
    s = s.lstrip("#")
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def _zemin(ic: str, dis: str) -> Image.Image:
    """Radyal geçiş — merkez biraz yukarıda, ikonun arkasında ışık hissi."""
    a, b = _hex(ic), _hex(dis)
    im = Image.new("RGB", (BOY, BOY))
    px = im.load()
    cx, cy = BOY / 2.0, BOY * 0.44
    maxd = (BOY * 0.5 ** 2 + BOY * 0.5 ** 2) ** 0.5 * 1.06
    for y in range(BOY):
        for x in range(BOY):
            d = min((((x - cx) ** 2 + (y - cy) ** 2) ** 0.5) / maxd, 1.0)
            t = d ** 0.85
            px[x, y] = tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))
    return im


def uret(oyun: str) -> bool:
    ikon = KOK / "games" / oyun / "store" / "icon-512.png"
    if not ikon.is_file():
        print("  %-14s ikon yok — atlandı" % oyun)
        return False
    ic, dis = PALET.get(oyun, ("#8A8A8A", "#202020"))
    k = Image.open(ikon).convert("RGBA")

    # ── İKONUN KENDİ ZEMİNİNİ ÖRNEKLE ────────────────────────────────────
    # İkon PNG'leri OPAK kare zeminli. İlk sürüm onları marka geçişinin
    # üstüne olduğu gibi yapıştırdı ve ortada görünür bir KUTU çıktı —
    # kompozisyon değil, üst üste iki görsel gibi duruyordu. İkonun kendi
    # kenar rengini dış renk olarak kullanmak kutuyu görünmez yapar ve
    # ikisi tek bir tasarım gibi okunur.
    kk = k.convert("RGB")
    kose = kk.getpixel((2, 2))
    dis_ornek = "#%02X%02X%02X" % kose
    im = _zemin(ic, dis_ornek)

    yan = int(BOY * IKON_ORAN)
    k = k.resize((yan, yan), Image.LANCZOS)

    # ── KÖŞELERİ YUVARLA ─────────────────────────────────────────────────
    # Kare kenar, zemin rengi eşleşse bile geçiş çizgisi olarak görünüyor.
    # Mobil ikon dilinde köşe yarıçapı kenarın ~%22'sidir; aynı oran burada
    # da uygulanınca görsel "uygulama ikonu" gibi okunuyor.
    maske = Image.new("L", (yan, yan), 0)
    ImageDraw.Draw(maske).rounded_rectangle(
        [0, 0, yan - 1, yan - 1], radius=int(yan * 0.22), fill=255)
    k.putalpha(maske)

    ust = int(BOY * 0.30)
    # yumuşak gölge — ikonu zeminden ayırır
    golge = Image.new("RGBA", (BOY, BOY), (0, 0, 0, 0))
    gd = ImageDraw.Draw(golge)
    gd.rounded_rectangle(
        [(BOY - yan) // 2, ust + int(BOY * 0.012),
         (BOY - yan) // 2 + yan, ust + yan + int(BOY * 0.012)],
        radius=int(yan * 0.22), fill=(0, 0, 0, 70))
    golge = golge.filter(ImageFilter.GaussianBlur(BOY // 90))
    im = Image.alpha_composite(im.convert("RGBA"), golge).convert("RGB")
    im.paste(k, ((BOY - yan) // 2, ust), k)

    # Marka çizgisi: ikonun altında ince bir vurgu. Yazı yerine bu — metin
    # her cihazda farklı gerilir ve ilk kırpılan şeydir.
    cizgi_g, cizgi_y = int(BOY * 0.22), max(4, BOY // 180)
    cizgi = Image.new("RGB", (cizgi_g, cizgi_y), _hex(ic))
    im.paste(cizgi, ((BOY - cizgi_g) // 2, int(BOY * 0.30) + yan + int(BOY * 0.06)))

    hedef = KOK / "games" / oyun / "assets" / "branding" / "acilis.png"
    hedef.parent.mkdir(parents=True, exist_ok=True)
    im.save(hedef, "PNG", optimize=True)

    # project.godot'a bağla
    pg = KOK / "games" / oyun / "project.godot"
    t = pg.read_text(encoding="utf-8")
    if "boot_splash/image" in t:
        print("  %-14s zaten bağlı" % oyun)
        return True
    # ── ZEMİN RENGİ GÖRSELİN KENDİ KENARINDAN ALINIR ─────────────────────
    # `bg_color` paletten alınıyordu, görselin kenarı ise ikondan örneklenmiş
    # renkteydi. Cihazda ölçüldü: 1024×1024'lük görsel, farklı renkteki zeminin
    # üstünde GÖRÜNÜR BİR KUTU olarak duruyordu. Godot görseli zemine ortalar
    # ve gerisini `bg_color` ile doldurur; ikisi eşleşmezse dikdörtgen görünür.
    # Kenar pikselini görselin KENDİSİNDEN almak eşleşmeyi garanti eder.
    zemin_rgb = im.getpixel((2, 2))
    satirlar = [
        'boot_splash/bg_color=Color(%s, %s, %s, 1)'
        % tuple("%.6f" % (c / 255.0) for c in zemin_rgb),
        'boot_splash/image="res://assets/branding/acilis.png"',
        'boot_splash/fullsize=false',
        'boot_splash/use_filter=true',
    ]
    # [application] bölümünün SONUNA ekle — `config/` anahtarlarının arasına
    # girmek dosyayı bozmaz ama okunurluğu düşürür.
    m = re.search(r'(\[application\]\n(?:.*\n)*?)(\n\[)', t)
    if not m:
        print("  %-14s project.godot'ta [application] yok" % oyun)
        return False
    t = t[:m.end(1)] + "\n".join(satirlar) + "\n" + t[m.end(1):]
    pg.write_text(t, encoding="utf-8")
    print("  %-14s açılış görseli üretildi ve bağlandı" % oyun)
    return True


def main() -> int:
    ap = argparse.ArgumentParser(description="Açılış görseli üreticisi")
    ap.add_argument("--oyun", default="")
    ap.add_argument("--hepsi", action="store_true")
    a = ap.parse_args()
    hedefler = list(PALET) if a.hepsi else ([a.oyun] if a.oyun else [])
    if not hedefler:
        ap.print_help()
        return 2
    n = sum(1 for g in hedefler if uret(g))
    print("[açılış] %d/%d oyun" % (n, len(hedefler)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
