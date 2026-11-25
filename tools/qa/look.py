#!/usr/bin/env python3
"""Umuty QA — SANAT YÖNÜ ÖLÇERİ.

NEDEN VAR: "berbat görünüyor" bir his; düzeltilip düzeltilmediği ancak SAYIYLA
kanıtlanır. Bu araç bir kareden dört sanat yönü göstergesi çıkarır:

  parlaklık_std : ışıklandırma FORMU üretiyor mu? Düz aydınlatmada bir yüzeyin
                  her yeri aynı parlaklıkta olur → std düşer. Diorama/oyuncak
                  görünümünde 0.16+ beklenir.
  doygunluk     : renk kimliği var mı? Yıkanmış gri-beyaz sahnede 0.15 altına
                  düşer. Neşeli kentsel stilde 0.28+ hedef.
  golge_orani   : nesneler ZEMİNE OTURUYOR mu? Temas gölgesi olmayan sahnede
                  nesneler yüzer gibi durur. Yerel ortalamanın %22 altındaki
                  piksel oranı; 0.10+ sağlıklı.
  ufuk_kesigi   : gökyüzü ile zemin arasında SERT çizgi var mı? Hava perspektifi
                  (sis) yoksa ufuk bıçakla kesilmiş gibi durur. Satır bazlı en
                  büyük parlaklık sıçraması; 0.30 altı iyi.

⚠ HANGİ KARE ÖLÇÜLMELİ: yalnız `tools/qa/play.py` ile alınan GERÇEK OYUN VİDEOSUNDAN
çıkarılan kareler. `inspect.gd` + QA_KEEPCAM ile alınan kareler oyunu doğru
çerçevelemeyebilir (bibo-dash'te alt %70'i boş gösterdi ve yanlış teşhise yol açtı).

Kullanım: python3 tools/qa/look.py kare1.png kare2.png ...
"""
import sys, colorsys
from PIL import Image, ImageFilter

def analyze(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    # HUD şeritleri ölçümü kirletir (üstte banner, altta kontroller): orta bandı al
    im = im.crop((0, int(h * 0.30), w, int(h * 0.92)))
    small = im.resize((320, int(320 * im.size[1] / im.size[0])))
    px = list(small.getdata())
    n = len(px)
    lum = [(0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0 for r, g, b in px]
    mean = sum(lum) / n
    std = (sum((x - mean) ** 2 for x in lum) / n) ** 0.5
    sat = sum(colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)[1] for r, g, b in px) / n

    # temas gölgesi: yerel ortalamaya göre belirgin koyu pikseller
    blur = small.filter(ImageFilter.GaussianBlur(9))
    bl = [(0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0 for r, g, b in blur.getdata()]
    dark = sum(1 for a, b in zip(lum, bl) if b > 0.02 and a < b * 0.78) / n

    # ── UFUK KESİĞİ, HUD'SUZ KAREDE ÖLÇÜLÜR ──────────────────────────────
    #
    # BULUNDU (2026-10-12, araç körlük taraması — DOĞRULANDI): bu gösterge
    # KIRPILMAMIŞ kareyi yeniden açıyordu (`Image.open(path)`), oysa 32.
    # satırdaki kırpma tam da "HUD şeritleri ölçümü kirletir" diye var.
    # Beş göstergeden dördü kırpılmış karede, biri kırpılmamışta ölçülüyordu.
    #
    # Bedeli ölçüldü (bibo-dash oynanış karesi):
    #   · kırpılmamış: en büyük sıçrama satır 22 (%24) = **0,347** → eşiği
    #     (0,30) AŞIYOR. Ama %24, "SAĞA/SOLA KAYDIR" HUD şeridinin ALT
    #     KENARI — ufuk değil.
    #   · kırpılmış bölgede: satır 29 (%32) = **0,222** → eşiğin altında.
    # Yani araç bir HUD kenarını "sert ufuk" kusuru diye raporluyordu.
    #
    # Artık öteki dört göstergeyle AYNI kareden ölçülüyor. Sınır dürüstçe
    # yazılı: ufuk kırpmanın üstünde (%30'un yukarısında) kalırsa bu
    # gösterge onu göremez — ama HUD kenarını ufuk sanmaktan iyidir.
    kn = small.size[1]
    rows = []
    for y in range(kn):
        acc = 0.0
        for x in range(small.size[0]):
            r, g, b = small.getpixel((x, y))
            acc += (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0
        rows.append(acc / small.size[0])
    ust = max(1, int(kn * 0.02))
    alt = max(ust + 1, int(kn * 0.70))
    jump = max(abs(rows[y + 1] - rows[y]) for y in range(ust, alt))
    # PATLAMA: parlaklığı 0.94 üstünde olan piksel oranı. Fazla pozlanan sahnede
    # açık yüzeyler beyaza yapışır, renk ve detay ölür. 0.08 üstü aşırı pozlamadır.
    blown = sum(1 for x in lum if x > 0.94) / n
    return std, sat, dark, jump, blown

print(f"{'kare':<26}{'parlaklık_std':>14}{'doygunluk':>11}{'gölge_oranı':>13}{'ufuk_kesiği':>13}{'patlama':>10}")
for p in sys.argv[1:]:
    std, sat, dark, jump, blown = analyze(p)
    name = p.rsplit("/", 1)[-1]
    def m(v, lo): return "✓" if v >= lo else "✗"
    print(f"{name:<26}{std:>10.3f} {m(std,0.16)}{sat:>9.3f} {m(sat,0.28)}"
          f"{dark:>11.3f} {m(dark,0.10)}{jump:>11.3f} {'✓' if jump<0.30 else '✗'}"
          f"{blown:>8.3f} {'✓' if blown<0.08 else '✗'}")
