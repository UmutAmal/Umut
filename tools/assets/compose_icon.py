#!/usr/bin/env python3
"""Umuty — İKON KOMPOZİSYONU (kahraman render'ı + sahne arka planı).

NEDEN VAR: ilk ikon denemem düz vektör siluetleriydi; kullanıcı haklı olarak
"çok kötü, rakiplerimiz gibi özenli olsun" dedi. AAA mobil ikonlarının ortak dili:
  1. Oyunun KENDİ kahramanı, hacimli ve stüdyo ışıklı (soyut şekil değil)
  2. Derinlikli arka plan: merkezde parlak, kenarlara doğru koyulaşan radyal geçiş
  3. Işık huzmesi — kahramanın arkasından çıkan yumuşak ışınlar
  4. TEMAS GÖLGESİ — kahraman yüzmesin, bir yere bassın
  5. Kenar ışığı — silueti arka plandan ayırsın
Bu araç 3B render'ı (şeffaf PNG) alıp bu dört katmanı ekler.

App Store kuralı: 1024×1024 ikon ALFA İÇEREMEZ ve köşeleri yuvarlatılmamalıdır
(Apple maskeyi kendisi uygular). Android uyarlanabilir ikonda ön plan içeriği
merkezdeki güvenli %66'da kalmalıdır.
"""
from __future__ import annotations

import math
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter


def _hex(h: str) -> tuple[int, int, int]:
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def background(size: int, c_in: str, c_out: str) -> Image.Image:
    """Radyal geçiş + ışık huzmeleri + vinyet."""
    a, b = _hex(c_in), _hex(c_out)
    bg = Image.new("RGB", (size, size))
    px = bg.load()
    cx = cy = size / 2.0
    # merkez biraz yukarıda: kahramanın arkasında ışık kaynağı hissi
    cy = size * 0.42
    maxd = math.hypot(size * 0.5, size * 0.5) * 1.06
    for y in range(size):
        for x in range(size):
            d = min(math.hypot(x - cx, y - cy) / maxd, 1.0)
            t = d ** 0.85
            px[x, y] = (int(a[0] + (b[0] - a[0]) * t),
                        int(a[1] + (b[1] - a[1]) * t),
                        int(a[2] + (b[2] - a[2]) * t))
    # IŞIK HUZMELERİ: merkezden çıkan geniş açık kamalar, çok düşük opaklıkta
    rays = Image.new("L", (size, size), 0)
    rd = ImageDraw.Draw(rays)
    for i in range(12):
        a0 = i * 30.0 + 8.0
        a1 = a0 + 11.0
        p = [(cx, cy)]
        for ang in (a0, a1):
            r = math.radians(ang)
            p.append((cx + math.cos(r) * size, cy + math.sin(r) * size))
        rd.polygon(p, fill=30)   # huzmeler hafif kalsın
    rays = rays.filter(ImageFilter.GaussianBlur(size * 0.02))
    bg = Image.composite(Image.new("RGB", (size, size), (255, 255, 255)), bg, rays)
    # VİNYET: kenarları koyulaştır, göz merkeze gitsin
    vig = Image.new("L", (size, size), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse([-size * 0.18, -size * 0.18, size * 1.18, size * 1.18], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(size * 0.09))
    dark = Image.new("RGB", (size, size), (0, 0, 0))
    bg = Image.composite(bg, Image.blend(bg, dark, 0.38), vig)
    return bg


def place_hero(bg: Image.Image, hero: Image.Image, fill: float = 0.72,
               y_bias: float = 0.03) -> Image.Image:
    """Kahramanı kırp, ölçekle, temas gölgesi + kenar parıltısıyla yerleştir."""
    size = bg.size[0]
    h = hero.convert("RGBA")
    bb = h.getbbox()
    if bb:
        h = h.crop(bb)
    scale = (size * fill) / max(h.size)
    h = h.resize((max(1, int(h.size[0] * scale)), max(1, int(h.size[1] * scale))),
                 Image.LANCZOS)
    x = (size - h.size[0]) // 2
    y = int((size - h.size[1]) * 0.5 + size * y_bias)

    out = bg.convert("RGBA")
    # TEMAS GÖLGESİ: karakterin altına bulanık koyu elips — "bir yere basıyor" hissi
    sh = Image.new("L", (size, size), 0)
    sd = ImageDraw.Draw(sh)
    w = h.size[0] * 0.78
    sd.ellipse([size / 2 - w / 2, y + h.size[1] - size * 0.06,
                size / 2 + w / 2, y + h.size[1] + size * 0.045], fill=150)
    sh = sh.filter(ImageFilter.GaussianBlur(size * 0.035))
    out = Image.composite(Image.new("RGBA", (size, size), (12, 10, 24, 255)), out, sh)

    # KENAR PARILTISI: siluetin dışına yumuşak açık hale — arka plandan ayırır
    glow = Image.new("L", (size, size), 0)
    glow.paste(h.split()[3], (x, y))
    glow = glow.filter(ImageFilter.GaussianBlur(size * 0.018))
    out = Image.composite(Image.new("RGBA", (size, size), (255, 252, 240, 255)),
                          out, glow.point(lambda v: int(v * 0.42)))
    out.alpha_composite(h, (x, y))
    return out.convert("RGB")


def save_set(dest: pathlib.Path, hero_path: pathlib.Path, c_in: str, c_out: str) -> None:
    hero = Image.open(hero_path).convert("RGBA")
    dest.mkdir(parents=True, exist_ok=True)
    S = 1024
    full = place_hero(background(S, c_in, c_out), hero, 0.80, 0.02)
    full.save(dest / "icon_1024.png")                      # App Store (alfa YOK)
    full.resize((512, 512), Image.LANCZOS).save(dest / "icon_512.png")
    full.resize((192, 192), Image.LANCZOS).save(dest / "icon_192.png")
    full.resize((256, 256), Image.LANCZOS).save(dest / "icon.png")

    # ANDROID UYARLANABİLİR — ön plan güvenli %66'da
    fg = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    h = hero.crop(hero.getbbox())
    sc = (432 * 0.52) / max(h.size)
    h2 = h.resize((int(h.size[0] * sc), int(h.size[1] * sc)), Image.LANCZOS)
    fg.alpha_composite(h2, ((432 - h2.size[0]) // 2, (432 - h2.size[1]) // 2))
    fg.save(dest / "icon_adaptive_fg.png")
    background(432, c_in, c_out).save(dest / "icon_adaptive_bg.png")
    # MONOKROM: tema ikonu — tek renk siluet
    mono = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    sil = Image.new("RGBA", h2.size, (255, 255, 255, 255))
    sil.putalpha(h2.split()[3])
    mono.alpha_composite(sil, ((432 - h2.size[0]) // 2, (432 - h2.size[1]) // 2))
    mono.save(dest / "icon_adaptive_mono.png")


if __name__ == "__main__":
    dest, hero, ci, co = sys.argv[1:5]
    save_set(pathlib.Path(dest), pathlib.Path(hero), ci, co)
    print(f"  ikon seti -> {dest}")
