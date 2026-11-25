#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Umuty MAĞAZA GÖRSELİ ÜRETİCİSİ — ikon 512×512 ve öne çıkan görsel 1024×500.

## NEDEN ÜRETİLİYOR

`tools/qa/magaza.py` ölçtü: sekiz oyunun beşinde ikon, yedisinde öne çıkan
görsel yok. Öne çıkan görsel Google Play'de ZORUNLU — onsuz mağaza sayfası
yayına alınamaz.

## RENK TAHMİN EDİLMEZ, ÖLÇÜLÜR

İkonun oyuna benzemesi gerekir; benzemezse indiren oyuncu başka bir şey
bulur. Bu yüzden palet elle seçilmiyor: her oyunun KENDİ EKRAN
GÖRÜNTÜLERİNDEN çıkarılıyor. Renk örneklemesi oyunun gerçekten nasıl
göründüğünü söyler, tasarım niyetini değil.

Yöntem: ekran görüntüleri küçültülüp kuantalanır, en sık geçen renkler
doygunluk ve parlaklığa göre elenir. Çıkan üç renk:
  · zemin  — en koyu baskın ton (ikonun arka planı)
  · vurgu  — en doygun ve parlak ton (simgenin rengi)
  · ikinci — vurgudan TONCA uzak ikinci renk (gölge/ikinci katman)

"Tonca uzak" ölçütü bu depodaki kuraldan geliyor: ton farkı 0,04'ün
(14,4°) altındaysa iki renk ayırt edilemez. Aynı tondan iki vurgu seçmek
ikonu tek renkli gösterirdi.

## SİMGE OYUNUN DİLİNDEN

Her oyunun simgesi kendi mekaniğini anlatır — süsleme değil. 48 piksele
indiğinde okunması için kalın ve az parçalı:

    bibo-dash     birleşen üç şerit      (koşu, şerit değiştirme)
    bibo-tumble   dönen figür + kalas    (düşme komedisi)
    bibo-market   2×2 kasa + birleşme oku (birleştirme)
    bibo-bash     çarpma yıldızı          (yıkım)
    okey-classic  okey taşı + rakam       (taş oyunu)
    night-hunt    hilal + nişangâh        (gece avı)

card-royale ve aurora-2048'in ikonu zaten vardı; onlar KORUNUYOR ve
yalnız eksik olan öne çıkan görselleri üretiliyor.
"""

import colorsys
import sys
from collections import Counter
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO = Path(__file__).resolve().parents[2]
FONT_BOLD = REPO / "store/fonts/NotoSans-Bold.ttf"

OYUNLAR = ["aurora-2048", "bibo-bash", "bibo-dash", "bibo-market",
           "bibo-tumble", "card-royale", "night-hunt", "okey-classic"]

# Mağaza adı — listelemedeki başlıkla aynı olmalı.
ADLAR = {
    "aurora-2048": "Aurora 2048", "bibo-bash": "Bibo Bash",
    "bibo-dash": "Bibo Dash", "bibo-market": "Bibo Market",
    "bibo-tumble": "Bibo Tumble", "card-royale": "Card Royale",
    "night-hunt": "Night Hunt", "okey-classic": "Okey Classic",
}
SLOGAN = {
    "aurora-2048": "Kaydır · Birleştir · Parla",
    "bibo-bash": "Kır · Dök · Alkış topla",
    "bibo-dash": "Altın saatte koş",
    "bibo-market": "Birleştir · Büyüt · Sat",
    "bibo-tumble": "Düş · Gül · Yeniden dene",
    "card-royale": "Tüm kart oyunları tek yerde",
    "night-hunt": "Gece avlanır, gündüz beklenir",
    "okey-classic": "Klasik okey, on altı kural",
}


# ── PALET: EKRAN GÖRÜNTÜSÜNDEN ÖLÇ ─────────────────────────────────────────

def _hsv(rgb):
    return colorsys.rgb_to_hsv(rgb[0] / 255.0, rgb[1] / 255.0, rgb[2] / 255.0)


def _ton_mesafesi(a, b):
    d = abs(a - b)
    return min(d, 1.0 - d)


def vurgu_on(renkler):
    """Zemin tabanı için gereken ön-vurgu: en canlı renk. `palet_olc` içinde
    vurgu daha sonra hesaplanıyor, ama zemin düzeltmesi ondan önce gerekli."""
    def canlilik(c):
        h, s, v = _hsv(c)
        return s * v
    return max(renkler, key=canlilik)


def palet_olc(oyun: str):
    """Oyunun ekran görüntülerinden zemin / vurgu / ikinci renk."""
    sdir = REPO / "games" / oyun / "store/screenshots"
    pngler = sorted(sdir.glob("*.png"))[:6] if sdir.is_dir() else []
    if not pngler:
        # Ekran görüntüsü yoksa nötr bir koyu palet — ama bu ölçüm değil
        # TAHMİNDİR ve çağıran bunu bilmeli.
        return (18, 20, 28), (90, 150, 255), (255, 180, 90), False
    sayac = Counter()
    for p in pngler:
        im = Image.open(p).convert("RGB").resize((96, 96))
        # 24'lük kuantalama: yakın tonlar aynı kovaya düşsün, yoksa
        # gradyanlı bir ekran binlerce "farklı" renk üretir.
        for px in im.getdata():
            sayac[(px[0] // 24 * 24, px[1] // 24 * 24, px[2] // 24 * 24)] += 1
    renkler = [c for c, _ in sayac.most_common(40)]

    koyu = min(renkler, key=lambda c: sum(c))
    # ── ZEMİN SAF SİYAH OLAMAZ ────────────────────────────────────────────
    # Ölçüm dürüst çalışıyor ama bazı oyunların baskın rengi gerçekten
    # #000000 çıkıyor (koyu çuha, gece sahnesi). Saf siyah bir ikon mağaza
    # sayfasında DELİK gibi görünür: kenarı belli olmaz, rozet zemine
    # gömülür. Ölçülen tonu koruyup parlaklığa taban koyuyoruz — renk
    # oyunun kendi rengi kalıyor, yalnız görünür hâle geliyor.
    h0, s0, v0 = _hsv(koyu)
    if v0 < 0.10:
        hv, sv, _vv = _hsv(vurgu_on(renkler))
        r, g, b = colorsys.hsv_to_rgb(hv, min(max(sv, 0.35), 0.60), 0.13)
        koyu = (int(r * 255), int(g * 255), int(b * 255))
    # Vurgu: doygun VE parlak. Sıralama ikisinin çarpımına göre — yalnız
    # doygunluğa bakmak koyu ama doygun bir rengi seçerdi ve ikon sönük olurdu.
    def canlilik(c):
        h, s, v = _hsv(c)
        return s * v
    sirali = sorted(renkler, key=canlilik, reverse=True)
    vurgu = sirali[0]
    ikinci = None
    for c in sirali[1:]:
        if _ton_mesafesi(_hsv(c)[0], _hsv(vurgu)[0]) >= 0.08 and canlilik(c) > 0.12:
            ikinci = c
            break
    if ikinci is None:
        # Tonca uzak ikinci renk bulunamadıysa vurgunun tamamlayıcısını üret.
        h, s, v = _hsv(vurgu)
        r, g, b = colorsys.hsv_to_rgb((h + 0.45) % 1.0, max(s, 0.55), max(v, 0.75))
        ikinci = (int(r * 255), int(g * 255), int(b * 255))
    return koyu, vurgu, ikinci, True


# ── ÇİZİM YARDIMCILARI ─────────────────────────────────────────────────────

def _dikey_gradyan(boy, ust, alt):
    im = Image.new("RGB", boy)
    d = ImageDraw.Draw(im)
    for y in range(boy[1]):
        t = y / max(boy[1] - 1, 1)
        d.line([(0, y), (boy[0], y)],
               fill=tuple(int(ust[i] + (alt[i] - ust[i]) * t) for i in range(3)))
    return im


def _koyult(c, k):
    return tuple(max(0, int(x * (1.0 - k))) for x in c)


def _acilt(c, k):
    return tuple(min(255, int(x + (255 - x) * k)) for x in c)


def _squircle_maske(boy, yaricap):
    m = Image.new("L", boy, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, boy[0] - 1, boy[1] - 1],
                                        radius=yaricap, fill=255)
    return m


# ── SİMGELER: HER OYUNUN KENDİ MEKANİĞİ ────────────────────────────────────

def simge_ciz(oyun, d: ImageDraw.ImageDraw, S: int, vurgu, ikinci, koyu):
    """S = tuval kenarı. Simgeler 48 pikselde okunacak kadar kalın."""
    c = S // 2
    if oyun == "bibo-dash":
        # BİRLEŞEN ÜÇ ŞERİT: koşu oyununun tek görsel imzası.
        for i, x in enumerate((-1, 0, 1)):
            ust = c + x * S * 0.055
            alt = c + x * S * 0.30
            renk = vurgu if i == 1 else _koyult(vurgu, 0.30)
            d.polygon([(ust - S * 0.035, S * 0.26), (ust + S * 0.035, S * 0.26),
                       (alt + S * 0.075, S * 0.80), (alt - S * 0.075, S * 0.80)],
                      fill=renk)
        d.ellipse([c - S * 0.11, S * 0.16, c + S * 0.11, S * 0.16 + S * 0.22],
                  fill=ikinci)
    elif oyun == "bibo-tumble":
        # DÖNEN FİGÜR + KALAS: düşme komedisi.
        d.rounded_rectangle([S * 0.12, S * 0.66, S * 0.88, S * 0.76],
                            radius=int(S * 0.05), fill=_koyult(ikinci, 0.15))
        d.rounded_rectangle([S * 0.20, S * 0.80, S * 0.80, S * 0.88],
                            radius=int(S * 0.04), fill=_koyult(ikinci, 0.45))
        gv = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        gd = ImageDraw.Draw(gv)
        gd.rounded_rectangle([c - S * 0.075, S * 0.22, c + S * 0.075, S * 0.56],
                             radius=int(S * 0.075), fill=vurgu + (255,))
        gd.ellipse([c - S * 0.115, S * 0.14, c + S * 0.115, S * 0.14 + S * 0.23],
                   fill=_acilt(vurgu, 0.25) + (255,))
        return gv.rotate(-28, resample=Image.BICUBIC, center=(c, int(S * 0.40)))
    elif oyun == "bibo-market":
        # 2×2 KASA + BİRLEŞME OKU.
        k = S * 0.19
        for i, (gx, gy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
            x = c + gx * S * 0.155
            y = c + gy * S * 0.155
            renk = vurgu if i in (0, 3) else ikinci
            d.rounded_rectangle([x - k / 2, y - k / 2, x + k / 2, y + k / 2],
                                radius=int(S * 0.045), fill=renk)
            d.rounded_rectangle([x - k / 2, y - k / 2, x + k / 2, y - k / 2 + k * 0.34],
                                radius=int(S * 0.035), fill=_acilt(renk, 0.22))
    elif oyun == "bibo-bash":
        # ÇARPMA YILDIZI: yıkımın tek kareye sığan hâli.
        import math
        pts = []
        for i in range(14):
            a = math.pi * 2 * i / 14 - math.pi / 2
            r = S * (0.36 if i % 2 == 0 else 0.17)
            pts.append((c + math.cos(a) * r, c + math.sin(a) * r))
        d.polygon(pts, fill=vurgu)
        d.ellipse([c - S * 0.10, c - S * 0.10, c + S * 0.10, c + S * 0.10], fill=ikinci)
    elif oyun == "okey-classic":
        # OKEY TAŞI: gövde + rakam + nokta.
        d.rounded_rectangle([S * 0.28, S * 0.18, S * 0.72, S * 0.82],
                            radius=int(S * 0.07), fill=_acilt(ikinci, 0.72))
        d.rounded_rectangle([S * 0.30, S * 0.20, S * 0.70, S * 0.80],
                            radius=int(S * 0.06), fill=(250, 248, 240))
        try:
            f = ImageFont.truetype(str(FONT_BOLD), int(S * 0.30))
            d.text((c, S * 0.44), "13", font=f, fill=vurgu, anchor="mm")
        except Exception:
            d.rectangle([c - S * 0.10, S * 0.36, c + S * 0.10, S * 0.52], fill=vurgu)
        d.ellipse([c - S * 0.045, S * 0.60, c + S * 0.045, S * 0.69], fill=vurgu)
    elif oyun == "night-hunt":
        # HİLAL + NİŞANGÂH: gece ve av.
        d.ellipse([c - S * 0.30, c - S * 0.30, c + S * 0.30, c + S * 0.30], fill=ikinci)
        d.ellipse([c - S * 0.13, c - S * 0.36, c + S * 0.37, c + S * 0.14], fill=koyu)
        g = S * 0.055
        for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)):
            d.rectangle([c + dx * S * 0.30 - g / 2, c + dy * S * 0.30 - g / 2,
                         c + dx * S * 0.30 + g / 2, c + dy * S * 0.30 + g / 2],
                        fill=vurgu)
        d.ellipse([c - S * 0.055, c - S * 0.055, c + S * 0.055, c + S * 0.055],
                  fill=vurgu)
    return None


def ikon_uret(oyun, koyu, vurgu, ikinci) -> Image.Image:
    S = 512
    im = _dikey_gradyan((S, S), _acilt(koyu, 0.06), _koyult(koyu, 0.35)).convert("RGBA")
    d = ImageDraw.Draw(im)
    # Köşeden geçen yumuşak süpürme — aurora-2048 ikonunun aile imzası.
    sw = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(sw).polygon([(0, S * 0.72), (S, S * 0.42), (S, S), (0, S)],
                               fill=_acilt(ikinci, 0.10) + (70,))
    im = Image.alpha_composite(im, sw.filter(ImageFilter.GaussianBlur(26)))
    d = ImageDraw.Draw(im)
    ust = simge_ciz(oyun, d, S, vurgu, ikinci, koyu)
    if ust is not None:
        im = Image.alpha_composite(im, ust)
    # Üstten parlama: ikonu "cam" gösterir, aile tarzının parçası.
    gl = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(gl).ellipse([-S * 0.35, -S * 0.85, S * 1.35, S * 0.42],
                               fill=(255, 255, 255, 26))
    im = Image.alpha_composite(im, gl)
    im.putalpha(_squircle_maske((S, S), int(S * 0.225)))
    return im


def one_cikan_uret(oyun, koyu, vurgu, ikinci) -> Image.Image:
    W, H = 1024, 500
    im = _dikey_gradyan((W, H), _acilt(koyu, 0.10), _koyult(koyu, 0.40)).convert("RGBA")
    sw = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(sw).polygon([(0, H * 0.82), (W, H * 0.34), (W, H), (0, H)],
                               fill=_acilt(ikinci, 0.10) + (64,))
    im = Image.alpha_composite(im, sw.filter(ImageFilter.GaussianBlur(40)))

    # ── ROZET: VARSA MEVCUT İKON ──────────────────────────────────────────
    # İlk sürüm burada ikonu YENİDEN ÜRETİYORDU. card-royale ve night-hunt'ın
    # zaten elle yapılmış ikonu vardı; sonuç, mağazada İKİ FARKLI ikon
    # göstermek oldu — biri listeleme ikonunda, biri öne çıkan görselde.
    # Tanınırlık açısından bu, öne çıkan görselin hiç olmamasından kötüdür.
    ikon_dosya = REPO / "games" / oyun / "store/icon-512.png"
    if ikon_dosya.exists():
        rozet = Image.open(ikon_dosya).convert("RGBA").resize((300, 300), Image.LANCZOS)
        # Elle yapılmış ikonlar köşesiz kare; üretilenler yuvarlatılmış.
        # Aynı maskeden geçirmek aileyi tek görünüm altında toplar —
        # mağazada sekiz oyunun yan yana durduğunu unutmayalım.
        rozet.putalpha(_squircle_maske((300, 300), int(300 * 0.225)))
    else:
        rozet = ikon_uret(oyun, koyu, vurgu, ikinci).resize((300, 300), Image.LANCZOS)
    # Rozetin arkasına yumuşak bir halo: koyu zeminde ikonun kenarı
    # kaybolmasın. Halo vurgu renginden, yani oyunun kendi paletinden.
    halo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(halo).ellipse(
        [W - 400, (H - 300) // 2 - 40, W - 20, (H - 300) // 2 + 340],
        fill=_acilt(vurgu, 0.10) + (60,))
    im = Image.alpha_composite(im, halo.filter(ImageFilter.GaussianBlur(48)))
    im.alpha_composite(rozet, (W - 360, (H - 300) // 2))

    d = ImageDraw.Draw(im)
    try:
        fb = ImageFont.truetype(str(FONT_BOLD), 76)
        fs = ImageFont.truetype(str(FONT_BOLD), 32)
    except Exception:
        fb = fs = ImageFont.load_default()
    d.text((64, H * 0.36), ADLAR[oyun], font=fb, fill=(255, 255, 255), anchor="lm")
    d.text((64, H * 0.56), SLOGAN[oyun], font=fs, fill=_acilt(vurgu, 0.35), anchor="lm")
    d.rounded_rectangle([64, H * 0.66, 64 + 150, H * 0.66 + 8], radius=4, fill=vurgu)
    return im.convert("RGB")


def main() -> int:
    yalniz = sys.argv[1:] or OYUNLAR
    for oyun in yalniz:
        st = REPO / "games" / oyun / "store"
        if not st.is_dir():
            print("  ! %s: store dizini yok" % oyun)
            continue
        koyu, vurgu, ikinci, olculdu = palet_olc(oyun)
        kaynak = "ekran görüntüsünden ÖLÇÜLDÜ" if olculdu else "TAHMİN (ekran görüntüsü yok)"
        ikon_yol = st / "icon-512.png"
        if ikon_yol.exists():
            not_ikon = "korundu (zaten vardı)"
        else:
            ikon_uret(oyun, koyu, vurgu, ikinci).save(ikon_yol)
            not_ikon = "üretildi"
        fg_yol = st / "feature-graphic.png"
        if fg_yol.exists():
            not_fg = "korundu (zaten vardı)"
        else:
            one_cikan_uret(oyun, koyu, vurgu, ikinci).save(fg_yol)
            not_fg = "üretildi"
        print("  %-14s palet %s · zemin#%02X%02X%02X vurgu#%02X%02X%02X"
              % (oyun, kaynak, *koyu, *vurgu))
        print("                 ikon: %-24s öne çıkan: %s" % (not_ikon, not_fg))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
