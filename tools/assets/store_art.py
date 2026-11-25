#!/usr/bin/env python3
"""Umuty — MAĞAZA GÖRSELİ ÜRETİCİSİ (Play feature graphic + ekran görüntüleri).

NEDEN VAR: beş oyunda Play'in zorunlu tuttuğu "öne çıkan görsel" (1024×500) yoktu,
card-royale'de hiç ekran görüntüsü yoktu. İkisi de olmadan mağaza listelemesi
yayınlanamaz.

ÜRETİLEN
  · feature_1024x500.png — Play öne çıkan görsel (ALFA YASAK)
  · phone_<n>.png        — telefon ekran görüntüleri, gerçek oynanış videosundan
                            (Play 9:16 · App Store 6.7" 1290×2796)

TASARIM: ikonla aynı dil — kahraman render'ı + radyal derinlik + ışık huzmesi +
vinyet; üstüne oyun adı ve tek cümlelik vaat. Böylece ikon, öne çıkan görsel ve
oyun içi arayüz tek bir marka gibi okunur.
"""
from __future__ import annotations

import pathlib
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from compose_icon import background  # aynı arka plan dili

ROOT = pathlib.Path(__file__).resolve().parents[2]

## SLOGANA SAYI GÖMME. "48 kart oyunu" yazan bir öne çıkan görsel, katalog
## büyüdüğü gün sessizce yalan söyler ve kimse görsele geri dönmez — bu depoda
## mağaza METİNLERİNDE tam olarak bu oldu (bibo-bash Almanca metni 1600 görev
## yerine 80 diyordu). Sayı yalnız listeleme metninde durur; orayı `magaza.py`
## katalogla karşılaştırıyor, görseli karşılaştıramıyor.
GAMES = {
    "bibo-bash":   ("BIBO BASH",   "Blip City'de tatlı kaos",      "#FF9A6B", "#7A2740"),
    "bibo-dash":   ("BIBO DASH",   "Altın saat koşusu",            "#FFD36B", "#8A3A18"),
    "bibo-tumble": ("BIBO TUMBLE", "Canlı yayında parkur",         "#8FE8FF", "#173E7A"),
    "bibo-market": ("BIBO MARKET", "Ninenin dükkânı",              "#FFDE8F", "#8A4218"),
    "aurora-2048": ("AURORA 2048", "Işıkla birleştir",             "#9C8BFF", "#1B1440"),
    "card-royale": ("CARD ROYALE", "Tüm kart oyunları tek yerde",  "#4FD08A", "#0E3A2A"),
    "okey-classic": ("OKEY", "On altı varyant · beş zorluk seviyesi", "#5FD89A", "#0C3A26"),
    "night-hunt":  ("NIGHT HUNT",  "Gece avı",                     "#C0392B", "#1A0E0E"),
    # Slogan SAYI TAŞIMIYOR — "12 varyant" yazmak, on üçüncü varyant eklendiği
    # gün görselin sessizce yalan söylemesi demek (bu dosyanın kendi künyesi).
    "sudoku-mozaik": ("MOZAİK SUDOKU", "Kanıtlı bulmacalar",        "#2FB5A8", "#0B2E2B"),
    # Slogan oyunun TEK ayırt edici kuralını söylüyor: puan yükseklik
    # değil alan. "Kule dik" yazsaydı raftaki yüzlerce klonla aynı şeyi
    # söylemiş olurdu.
    "payanda":     ("PAYANDA",     "Yükseklik değil alan",         "#E0A33E", "#141821"),
    # Slogan oyunun TEK ayırt edici kuralını söylüyor. "Blok bulmaca" ya
    # da "sıraları temizle" yazsaydı raftaki yüzlerce klonla aynı cümleyi
    # kurmuş olurduk — oysa bu oyunun iddiası tam olarak o refleksin
    # BURADA ÇALIŞMAMASI. Vurgu rengi yaprak boyası (ton 88°): üç iplikten
    # hiçbiri değil, kardeş oyunların hiçbiriyle aynı aile değil.
    "ilmek":       ("İLMEK",       "Dolu sıra kendiliğinden gitmez", "#8FA76B", "#1A1310"),
}

def _font(size: int) -> ImageFont.FreeTypeFont:
    for p in ["/System/Library/Fonts/Supplemental/Impact.ttf",
              "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
              "/System/Library/Fonts/Helvetica.ttc"]:
        if pathlib.Path(p).exists():
            try:
                return ImageFont.truetype(p, size)
            except OSError:
                continue
    return ImageFont.load_default()

def feature(game: str) -> pathlib.Path:
    title, tag, ci, co = GAMES[game]
    W, H = 1024, 500
    # arka plan kare üretilir, sonra bandı kırpılır (radyal merkez korunur)
    bg = background(1024, ci, co).resize((1024, 1024), Image.LANCZOS)
    img = bg.crop((0, 262, 1024, 762)).convert("RGB")

    hero_p = ROOT / f"games/{game}/assets/branding/icon_1024.png"
    hero = Image.open(hero_p).convert("RGB")
    # ikonun kendisini yuvarlatılmış kart olarak sağa yerleştir
    hs = 400
    card = hero.resize((hs, hs), Image.LANCZOS)
    mask = Image.new("L", (hs, hs), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, hs - 1, hs - 1], radius=88, fill=255)
    sh = Image.new("L", (W, H), 0)
    ImageDraw.Draw(sh).rounded_rectangle([W - hs - 46, 46, W - 46, 46 + hs], radius=88, fill=170)
    from PIL import ImageFilter
    sh = sh.filter(ImageFilter.GaussianBlur(18))
    img = Image.composite(Image.new("RGB", (W, H), (8, 6, 16)), img, sh)
    img.paste(card, (W - hs - 62, 50), mask)

    d = ImageDraw.Draw(img)
    ft = _font(78)
    fs = _font(34)
    # başlık: kontur + gövde (arka plan ne olursa olsun okunur)
    x, y = 62, 176
    for dx, dy in [(-3, 0), (3, 0), (0, -3), (0, 3), (-2, -2), (2, 2), (-2, 2), (2, -2)]:
        d.text((x + dx, y + dy), title, font=ft, fill=(10, 8, 20))
    d.text((x, y), title, font=ft, fill=(255, 252, 244))
    for dx, dy in [(-2, 0), (2, 0), (0, -2), (0, 2)]:
        d.text((x + dx, y + 96 + dy), tag, font=fs, fill=(10, 8, 20))
    d.text((x, y + 96), tag, font=fs, fill=(248, 236, 210))

    out = ROOT / f"games/{game}/assets/branding/feature_1024x500.png"
    img.save(out)
    return out

def shots(game: str, count: int = 3) -> list[pathlib.Path]:
    """Gerçek oynanış videosundan telefon ekran görüntüsü."""
    vid = ROOT / f".qa-work/video/{game}__main.avi"
    if not vid.exists():
        return []
    dest = ROOT / f"games/{game}/assets/branding/store"
    dest.mkdir(parents=True, exist_ok=True)
    made = []
    for i, frame in enumerate([260, 380, 500][:count]):
        raw = dest / f"_raw{i}.png"
        subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-i", str(vid),
                        "-vf", f"select='eq(n\\,{frame})'", "-vframes", "1",
                        "-y", str(raw)], check=False)
        if not raw.exists():
            continue
        im = Image.open(raw).convert("RGB")
        # App Store 6.7" oranı 1290×2796 (9:19.5) — yatay oyunlar için 2796×1290
        tw, th = (1290, 2796) if im.size[1] > im.size[0] else (2796, 1290)
        im = im.resize((tw, th), Image.LANCZOS)
        p = dest / f"phone_{i + 1}.png"
        im.save(p)
        raw.unlink(missing_ok=True)
        made.append(p)
    return made

if __name__ == "__main__":
    only = sys.argv[1] if len(sys.argv) > 1 else None
    for g in ([only] if only else list(GAMES)):
        f = feature(g)
        s = shots(g)
        print(f"{g:<14} öne çıkan görsel ✓  ekran görüntüsü {len(s)}")
