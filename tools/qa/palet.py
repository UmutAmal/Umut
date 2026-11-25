#!/usr/bin/env python3
"""PALET ÜRETİCİ VE KAPISI — dağınık renk literallerinden tek bir palet kaynağı.

NEDEN VAR
=========
2026-10-16 ölçümü: sekiz oyunda **1828 benzersiz renk**, ΔE<6 ile **904 ayırt
edilebilir küme**, bunların **705'i tek kullanımlık** — yani hiçbir yerde ikinci
kez kullanılmamış, o satırda verilmiş tek seferlik kararlar. Stüdyo karşılığı
oyun başına 8+2 renk.

Sebep yapısal: depoda paylaşılan tek bir renk kaynağı YOK (0 adet .tres).
Her dosya kendi rengini yazıyor; aynı "altın" altı farklı RGB değerinde.

NE YAPAR
========
1. Bir oyunun tüm renk literallerini BAĞLAMIYLA çıkarır (hangi role atanıyor).
2. Ton (hue) ailelerine kümeler; kullanım sayısına göre baskın aileleri seçer.
3. Her aile için HEDEF DEĞER BANDINA yerleşik 5 kademeli bir rampa üretir.
   Band tür başına ayrıdır (sahibin 2026-10-16 kararı: tek ev bandı değil,
   tür başına bant — merge/koşu aydınlık, nişancı karanlık).
4. Eski renk → yeni belirteç eşlemesini raporlar (göç için).
5. `--yaz` ile `games/<oyun>/assets/palet.tres` üretir.

DEĞER RENKTEN ÖNCE GELİR
========================
Riot'un kılavuz sırası: Gameplay → **Value** → Color → Shapes → Timing.
Okunabilirlik hatalarının çoğu değer hatasıdır. Ölçülen farkımız da renk değil
değer: rakip %8 koyu / %59 açık, biz %49 koyu / %9 açık; orta ton ve doygunluk
zaten uyuyor. Bu yüzden rampa ÖNCE değer bandına yerleştirilir, ton sonra gelir.

KULLANIM
========
    python3 tools/qa/palet.py bibo-market              # öneri raporu
    python3 tools/qa/palet.py bibo-market --yaz        # palet.tres üret
    python3 tools/qa/palet.py --kapi                   # tüm oyunlar: küme sayısı
"""
from __future__ import annotations

import collections
import colorsys
import math
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]

# Tür başına hedef değer bandı — rakip ham oynanış karelerinden ölçüldü
# (docs/lookdev/README.md §5). (koyu_oran, acik_oran, rampa_min_v, rampa_max_v)
BANT = {
    "bibo-market": ("aydinlik", 0.08, 0.59, 0.42, 0.97),   # Travel Town
    "bibo-dash":   ("aydinlik", 0.08, 0.59, 0.40, 0.96),   # Subway Surfers
    "bibo-tumble": ("aydinlik", 0.08, 0.59, 0.42, 0.97),   # Stumble Guys
    "bibo-bash":   ("orta",     0.15, 0.45, 0.34, 0.94),   # parti/kaos
    "aurora-2048": ("orta",     0.20, 0.45, 0.30, 0.94),   # premium cam
    "card-royale": ("orta",     0.18, 0.45, 0.32, 0.94),   # masa/salon
    "okey-classic":("orta",     0.18, 0.45, 0.32, 0.94),   # çuha masa
    "night-hunt":  ("karanlik", 0.21, 0.35, 0.22, 0.88),   # Dead Trigger 2
    # ── 9. OYUN: MOZAİK SUDOKU (2026-11-12) ──────────────────────────────
    # Band "orta" — card-royale/okey ile aynı: KOYU GECEDE DURAN AYDINLIK
    # TAHTA. Masa oyunu bandı ve mantık bulmacası tam olarak bir masa
    # oyunudur: uzun oturum, sabit ekran, okunurluk her şeyin önünde.
    # Tam koyu band (night-hunt) tahtayı okunmaz yapardı; tam aydınlık band
    # (bibo) yarım saatlik oturumda gözü yorar ve markanın "zemin koyu
    # kalır" kuralını bozardı.
    "sudoku-mozaik": ("orta", 0.18, 0.45, 0.32, 0.94),
}
KADEME = ["k900", "k800", "k700", "k600", "k500", "k400", "k300", "k200", "k100"]  # koyudan açığa
CAPA_I = 4          # çapa k500 — Tailwind/Material yerleşimi
ADLI = {"WHITE": (1, 1, 1), "BLACK": (0, 0, 0), "RED": (1, 0, 0), "GREEN": (0, 1, 0),
        "BLUE": (0, 0, 1), "YELLOW": (1, 1, 0), "CYAN": (0, 1, 1), "MAGENTA": (1, 0, 1),
        "GRAY": (.745,) * 3, "ORANGE": (1, .647, 0), "GOLD": (1, .843, 0),
        "TRANSPARENT": (1, 1, 1)}
NUM = re.compile(r'-?\d+\.?\d*')
LIT = re.compile(r'Color8?\(\s*([^)]*)\)|Color\.([A-Z_]+)')
HEX = re.compile(r'"(#[0-9A-Fa-f]{3,8})"')
ROL = [(r'bg_color|background|arka|zemin|_bg\b', 'zemin'),
       (r'font_color|text_color|yazi|label|metin|_fg\b', 'metin'),
       (r'border|kenar|outline|kontur', 'kenar'),
       (r'accent|vurgu|highlight|parla|glow', 'vurgu'),
       (r'panel|card|kart|dialog|pencere', 'panel'),
       (r'button|dugme|btn', 'dugme'),
       (r'shadow|golge', 'golge')]


def _hx(h: str):
    h = h.strip('"\'# ')
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    if len(h) == 8:
        h = h[:6]
    if len(h) != 6:
        return None
    try:
        return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    except ValueError:
        return None


def _coz(ic: str, c8: bool = False):
    s = ic.strip()
    if s.startswith(('"', "'")):
        return _hx(s)
    n = NUM.findall(s)
    if len(n) < 3:
        return None
    v = [float(x) for x in n[:3]]
    if c8 or any(x > 1.001 for x in v):
        v = [x / 255 for x in v]
    return tuple(max(0.0, min(1.0, x)) for x in v)


def _hex(c) -> str:
    return "#%02X%02X%02X" % tuple(round(max(0.0, min(1.0, x)) * 255) for x in c)


def _lab(rgb):
    def lin(c):
        return c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4
    r, g, b = (lin(max(0.0, min(1.0, v))) for v in rgb)
    x, y, z = (r * .4124 + g * .3576 + b * .1805,
               r * .2126 + g * .7152 + b * .0722,
               r * .0193 + g * .1192 + b * .9505)

    def f(t):
        return t ** (1 / 3) if t > .008856 else 7.787 * t + 16 / 116
    fx, fy, fz = f(x / .95047), f(y / 1.0), f(z / 1.08883)
    return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz))


def _de(a, b):
    return math.sqrt(sum((x - y) ** 2 for x, y in zip(a, b)))


## ── KATALOG AÇILIŞI: LİTERAL ATAMASI, SARILMIŞ ÇAĞRI DEĞİL ───────────────
##
## Eski kalıp yalnız `const`/`var` ÜST DÜZEY bildirimlerini tanıyordu ve
## aurora'nın 12 temalı kataloğunu KAÇIRIYORDU: o katalog bir `static func`
## içinde `_themes = [` ile açılıyor. Eski kod bunu kazara yakalıyordu çünkü
## sınıflandırma `derinlik > 0` idi — yani HER çok satırlı parantez katalog
## sayılıyordu, sarılmış bir arayüz çağrısı bile (2026-11-08'de bu yüzden
## iki renk içerikten kabuğa geçti ve çırçır sahte "gerileme" verdi).
##
## Ayırt edici işaret ŞU: katalog, sağ tarafı bir LİTERAL ile BAŞLAYAN ve
## satırı o açılış parantezinde BİTEN bir atamadır. Sarılmış çağrıda satır
## argümanlarla devam eder.
##     _themes = [                   ← katalog (sağ taraf literalle BAŞLIYOR)
##     const T := {"a": Color(...),   ← katalog
##     _res_label(panel, x % [a, b,   ← ÇAĞRI: `name =` ile başlamıyor
##
## Satır sonu şartı KONMADI ve bu bilinçli: `const P := [Color("#a"),` gibi
## ilk ögesi aynı satırda duran katalog da yakalanmalı.
KATALOG_BAS = re.compile(
    r'^\s*(?:(?:const|static\s+var|var|@export\s+var)\s+)?'
    r'\w+\s*(?::\s*[\w\[\], ]+?)?\s*:?=\s*[\[{]')
URETILEN = re.compile(r'#\s*<(/?)URETILEN_')


def topla(oyun: str, katman: str = "hepsi"):
    """(renk, rol, dosya, satir) kayitlari.

    ── KABUK İLE İÇERİK AYRI SAYILIR (2026-10-30) ──────────────────────────
    Kapı "oyun başına ≤12 küme" diyor. Bu bir KABUK bütçesidir: panel, düğme,
    yazı, kenar, perde. Ama sayım kabuk + içeriği topluyordu ve card-royale'in
    `theme_store.gd` dosyasındaki 48 temalık katalog (369 renk literali, bir
    ÜRETEÇLE yazılmış ve kontrastı ölçülmüş) tek başına kapıyı kırmızıya
    çiviliyordu. Uymanın bedeli oyunu yoksullaştırmak olurdu — yani eşik
    doğru, POPÜLASYON yanlıştı.

    İÇERİK sayılan iki şey, ikisi de sözdiziminden ölçülebilir:
      1. `# <URETILEN_...>` ile işaretli blokların içi (üretilmiş katalog),
      2. üst düzey bir `const`/`var` dizi/sözlük literalinin GÖVDESİ
         (tema · dünya · skin · prop tablosu).
    Kalan her şey KABUK'tur.
    """
    kok = KOK / "games" / oyun
    kayit = []
    for f in sorted(kok.rglob("*.gd")):
        s = str(f)
        if "/android/" in s or "/.godot/" in s:
            continue
        try:
            t = f.read_text(errors="ignore")
        except OSError:
            continue
        derinlik = 0          # genel parantez derinliği
        katalog_derinlik = False   # ÜST DÜZEY katalog literalinin içinde miyiz
        uretilen = False
        for i, satir in enumerate(t.splitlines(), 1):
            mu = URETILEN.search(satir)
            if mu:
                uretilen = not mu.group(1)
                continue
            if satir.lstrip().startswith("#"):
                continue
            # ── "İÇERİK" SATIR SARMASINA GÖRE DEĞİL, LİTERALE GÖRE ────────
            #
            # BULUNAN KUSUR (2026-11-08): `derinlik > 0` koşulu, ÜST DÜZEY
            # katalog literalinin içini işaretlemek için yazılmıştı; ama
            # parantez derinliği her çok satırlı çağrıda da artıyor. Sonuç:
            # sıradan bir arayüz satırı
            #
            #     _res_label(panel, tr("X") % [a, b,
            #         c], Vector2(0, 150), 19, Color("#9FE8C8"))
            #
            # ikinci satırında "katalog içi" sayılıyor ve o rengi KABUK
            # bütçesinden düşürüyordu. Yani ölçüm, kodun SARMA BİÇİMİNE
            # bağlıydı: aynı çağrıyı tek satıra almak kabuk sayısını
            # artırıyor, üç satıra yaymak azaltıyordu.
            #
            # Nasıl yakalandı: bibo-bash'te bir argüman listesine dördüncü
            # alan eklendi, satır sarması değişti ve İKİ renk içerikten
            # kabuğa geçti (395→397) — kod hiçbir renk EKLEMEDİĞİ hâlde
            # çırçır kapısı "gerileme" dedi.
            #
            # Artık yalnız KATALOG literalinin açtığı derinlik sayılıyor:
            # `katalog_derinlik` yalnız `KATALOG_BAS` üst düzeyde eşleşince
            # kurulur ve derinlik 0'a dönünce düşer.
            katalog_ici = uretilen or katalog_derinlik
            if derinlik == 0 and KATALOG_BAS.match(satir):
                katalog_ici = True
                katalog_derinlik = True
            derinlik += satir.count("[") + satir.count("{")
            derinlik -= satir.count("]") + satir.count("}")
            derinlik = max(0, derinlik)
            if derinlik == 0:
                katalog_derinlik = False
            bu = "icerik" if katalog_ici else "kabuk"
            if katman != "hepsi" and bu != katman:
                continue
            low = satir.lower()
            rol = next((ad for pat, ad in ROL if re.search(pat, low)), "genel")
            for m in LIT.finditer(satir):
                c = ADLI.get(m.group(2)) if m.group(2) else _coz(m.group(1), "Color8(" in m.group(0))
                if c:
                    kayit.append((c, rol, f.name, i))
            for m in HEX.finditer(satir):
                c = _hx(m.group(1))
                if c:
                    kayit.append((c, rol, f.name, i))
    return kayit


def kume_say(renkler, esik: float = 6.0) -> int:
    u = sorted(set(renkler))
    labs = [_lab(c) for c in u]
    ebeveyn = list(range(len(labs)))

    def kok(i):
        while ebeveyn[i] != i:
            ebeveyn[i] = ebeveyn[ebeveyn[i]]
            i = ebeveyn[i]
        return i
    for i in range(len(labs)):
        for j in range(i + 1, len(labs)):
            if _de(labs[i], labs[j]) < esik:
                a, b = kok(i), kok(j)
                if a != b:
                    ebeveyn[a] = b
    return len({kok(i) for i in range(len(labs))})


def aile_bul(kayit, en_fazla: int = 5):
    """Baskin ton ailelerini kullanim agirligiyla sec (notrler ayri)."""
    agirlik = collections.Counter()
    for c, *_ in kayit:
        h, s, v = colorsys.rgb_to_hsv(*c)
        if s < 0.12:
            agirlik["notr"] += 1
            continue
        agirlik[int(h * 360) // 20 * 20] += 1
    aileler = [k for k, _ in agirlik.most_common() if k != "notr"][:en_fazla]
    return aileler, agirlik


def rampa_uret(capa, vmin: float, vmax: float):
    """ÇAPA k500'de, 9 kademeli rampa — aşağısı shade, yukarısı tint.

    Üç tur denendi ve her biri ölçülerek elendi:
      1) Sıfırdan üretilen rampa → imza altını #FFC857 ΔE=25 kaydırdı, kimliği ezdi.
      2) Çapa en açık kademede → üstünde yer kalmadı, açık kremler ΔE=19 kaydı.
      3) Çapa ortada ama 5 kademe → aradaki boşluklar büyük kaldı
         (#E05858 ΔE=14,4 · #F0A030 ΔE=17,6).
      4) **Çapa ortada, 9 kademe** → Tailwind/Material yerleşimi; boşluklar kapanır.

    Çapa = ailenin EN ÇOK KULLANILAN rengi, aynen korunur (ΔE=0).
    Aşağı: değer vmin'e iner, doygunluk hafif artar (gölgede renk doyar).
    Yukarı: beyaza karışır (tint) — doygunluk düşer, değer tavana yaklaşır.
    """
    ch, cs, cv = colorsys.rgb_to_hsv(*capa)
    n = len(KADEME)
    out = []
    for i in range(n):
        if i == CAPA_I:
            out.append(tuple(capa))
            continue
        if i < CAPA_I:                                   # shade
            k = (CAPA_I - i) / CAPA_I
            v = cv + (vmin - cv) * k
            s = min(1.0, cs * (1.0 + 0.18 * k))
        else:                                            # tint
            k = (i - CAPA_I) / (n - 1 - CAPA_I)
            v = cv + (min(1.0, vmax + 0.03) - cv) * k
            s = cs * (1.0 - 0.62 * k)
        out.append(colorsys.hsv_to_rgb(ch, max(0.0, min(1.0, s)), max(0.0, min(1.0, v))))
    return out


AKSAN_DESEN = re.compile(
    r'"accent"\s*:\s*Color\("(#[0-9A-Fa-f]{6})"\)'
    r'|\b_accent\s*:?=\s*Color\("(#[0-9A-Fa-f]{6})"\)')


def _ilan_edilen_aksan(oyun: str):
    """Oyunun kendi kaynağında ilan ettiği marka aksanı, yoksa None.

    ⚠ PAYLAŞILAN DOSYA SAYILMAZ. `game_shell.gd` dört oyuna KOPYALANMIŞTIR ve
    içinde `var _accent := Color("#FFC857")` yazar — yani dört oyunun üçüne
    bibo-market'in altınını varsayılan olarak dağıtır. Onu "ilan" saymak,
    ölçülen kusuru paletin içine taşırdı. Yalnız oyunun KENDİ `scripts/`
    ağacındaki, paylaşılmayan dosyalar okunur.
    """
    kok = KOK / "games" / oyun / "scripts"
    if not kok.is_dir():
        return None
    paylasilan = {"game_shell.gd", "ui_kit.gd", "menus_dash.gd"}
    bulgu: dict[str, int] = {}
    for f in sorted(kok.rglob("*.gd")):
        if f.name in paylasilan:
            continue
        try:
            metin = f.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        for sat in metin.splitlines():
            if sat.lstrip().startswith("#"):
                continue
            m = AKSAN_DESEN.search(sat)
            if m:
                h = (m.group(1) or m.group(2)).upper()
                bulgu[h] = bulgu.get(h, 0) + 1
    if not bulgu:
        return None
    # Birden çok ilan varsa en çok geçeni al; eşitlikte ilk alfabetik.
    en = max(sorted(bulgu), key=lambda h: bulgu[h])
    return _hx(en.lstrip("#"))


def rapor(oyun: str, yaz: bool = False) -> int:
    if oyun not in BANT:
        print(f"{oyun}: bant tanimli degil")
        return 1
    tur, koyu_h, acik_h, vmin, vmax = BANT[oyun]
    kayit = topla(oyun)
    if not kayit:
        print(f"{oyun}: renk bulunamadi")
        return 1
    renkler = [k[0] for k in kayit]
    kume_once = kume_say(renkler)
    aileler, agirlik = aile_bul(kayit)

    print(f"### {oyun}  —  bant: {tur} (hedef koyu ≤%{koyu_h*100:.0f} · açık ≥%{acik_h*100:.0f})")
    print(f"    {len(kayit)} kullanım · {len(set(renkler))} benzersiz · "
          f"**{kume_once} küme (ΔE<6)** · hedef ≤12\n")

    _ilan = _ilan_edilen_aksan(oyun)
    palet = {}
    print(f"{'aile':<10}{'kullanım':>9}  rampa (k900 → k100)")
    for h in aileler:
        ilgili = [c for c, *_ in kayit
                  if colorsys.rgb_to_hsv(*c)[1] >= 0.12
                  and int(colorsys.rgb_to_hsv(*c)[0] * 360) // 20 * 20 == h]
        capa = collections.Counter(ilgili).most_common(1)[0][0]   # en çok kullanılan = imza
        # ── MARKA RENGİ SAYIMI YENER ─────────────────────────────────────
        # Çapa normalde ailenin EN ÇOK kullanılan rengidir. Ama oyun bir
        # marka aksanı ilan etmişse ve o renk BU ailenin kovasına düşüyorsa,
        # çapa odur. bibo-tumble ölçümü: ilan #FFC857 (12 kullanım), en çok
        # kullanılan #FFD166 (24). Sıklığa uyulunca `vurgu` rolü markadan
        # ΔE=6 kayıyordu — yani palet, oyunun kimliğini "daha sık yazılmış"
        # olan bir komşusuyla değiştiriyordu. Kimlik oy birliğiyle değil
        # BEYANLA belirlenir.
        if _ilan is not None:
            ih, ihs, _iv = colorsys.rgb_to_hsv(*_ilan)
            if ihs >= 0.12 and int(ih * 360) // 20 * 20 == h:
                capa = _ilan
        ramp = rampa_uret(capa, vmin, vmax)
        ad = f"h{h:03d}"
        palet[ad] = ramp
        print(f"{ad:<10}{agirlik[h]:>9}  " + " ".join(_hex(c) for c in ramp))
    n = len(KADEME)
    notr = [colorsys.hsv_to_rgb(0, 0, vmin * 0.42 + (1.0 - vmin * 0.42) * (i / (n - 1)))
            for i in range(n)]
    palet["notr"] = notr
    print(f"{'notr':<10}{agirlik['notr']:>9}  " + " ".join(_hex(c) for c in notr))

    tum = [c for r in palet.values() for c in r]
    print(f"\nüretilen belirteç: {len(tum)} · ΔE<6 küme: {kume_say(tum)}")

    # eski renk -> en yakin belirtec
    print(f"\nEN ÇOK KULLANILAN 12 RENGİN EŞLEŞMESİ:")
    say = collections.Counter(renkler)
    for c, n in say.most_common(12):
        c_s = colorsys.rgb_to_hsv(*c)[1]
        en_iyi, mesafe = None, 1e9
        for ad, r in palet.items():
            # doygun bir renk nötr rampaya, nötr bir renk doygun rampaya düşmesin
            if (ad == "notr") != (c_s < 0.12):
                continue
            for i, p in enumerate(r):
                d = _de(_lab(c), _lab(p))
                if d < mesafe:
                    mesafe, en_iyi = d, f"{ad}.{KADEME[i]}"
        print(f"   {_hex(c)} ×{n:<4} → {en_iyi:<14} ΔE={mesafe:.1f}")

    # GÖÇ ETKİSİ — kullanım sayısıyla ağırlıklı ΔE dağılımı.
    # "Palet uygulanınca oyun ne kadar değişir?" sorusunun tek cevabı budur.
    kova = collections.Counter(); kayan = []
    for c, n in say.items():
        c_s = colorsys.rgb_to_hsv(*c)[1]
        mesafe = 1e9; hedef = None
        for ad, r in palet.items():
            if (ad == "notr") != (c_s < 0.12):
                continue
            for i, pc in enumerate(r):
                d = _de(_lab(c), _lab(pc))
                if d < mesafe:
                    mesafe, hedef = d, f"{ad}.{KADEME[i]}"
        b = ("0  görünmez" if mesafe < 2 else
             "1  ΔE 2-6 fark edilmez" if mesafe < 6 else
             "2  ΔE 6-12 hafif" if mesafe < 12 else
             "3  ΔE 12-25 görünür" if mesafe < 25 else
             "4  ΔE >25 AĞIR")
        kova[b] += n
        if mesafe >= 12:
            kayan.append((mesafe, c, n, hedef))
    tk = sum(kova.values())
    print(f"\nGÖÇ ETKİSİ ({tk} kullanım, ΔE kullanımla ağırlıklı):")
    for b in sorted(kova):
        print(f"   {b:<26}{kova[b]:>5}  %{100*kova[b]/tk:>4.1f}")
    if kayan:
        print(f"\n   görünür kayan {len(kayan)} renk (en ağır 6):")
        for d, c, n, h in sorted(kayan, reverse=True)[:6]:
            print(f"      {_hex(c)} ×{n:<4} → {h:<14} ΔE={d:.1f}")

    # ── ANLAMSAL ROLLER ────────────────────────────────────────────────
    # Kod ilkel rampayı DEĞİL bunları kullanır. Tema değişince eşleme değişir,
    # rampa kalır. Aydınlık bantta zemin açık/metin koyu; karanlıkta ters.
    aile_list = [a for a in palet if a != "notr"]
    capalar = {a: palet[a][CAPA_I] for a in aile_list}

    def _hsv(c):
        return colorsys.rgb_to_hsv(*c)

    def _ton_farki(a, b):
        d = abs(a - b) % 360
        return min(d, 360 - d)

    def _en_yakin(hedef_h, asgari_s=0.30, varsayilan=None):
        """Çapası hedef tona EN YAKIN ve yeterince doygun aile.

        İlk sürüm ton kovasının ADINA bakıyordu ("h020" 0-20 aralığına düşer)
        ve `tehlike` rolünü kırmızı yerine soluk kreme bağlıyordu. Doğrusu
        kovanın adına değil ÇAPANIN gerçek tonuna ve doygunluğuna bakmaktır.
        """
        adaylar = [(a, _hsv(c)) for a, c in capalar.items()]
        uygun = [(a, hsv) for a, hsv in adaylar if hsv[1] >= asgari_s]
        if not uygun:
            uygun = adaylar
        if not uygun:
            return varsayilan or "notr"
        return min(uygun, key=lambda x: _ton_farki(x[1][0] * 360, hedef_h))[0]

    # ── VURGU: ÖNCE OYUNUN İLAN ETTİĞİ AKSAN, SONRA SEZGİ ────────────────
    #
    # Sezgi ("en doygun belirgin aile") 2026-10-30'da ÖLÇÜLDÜ ve beş oyunun
    # dördünde oyunun KENDİ ilan ettiği aksanla çelişiyordu:
    #     bibo-bash  ilan #FF6B57 (mercan)  ↔ sezgi #FFC857 (altın)
    #     bibo-dash  ilan #FFD166 (altın)   ↔ sezgi #FF6B57 (mercan)
    # İkisi resmen TAKAS olmuştu. Sezgi bir kimlik kararı veremez: kimlik
    # kodda ilan edilmiştir, palet onu OKUMALIDIR. Aksan bulunursa k500'ü o
    # renge en yakın aile seçilir — değer birebir tutar, göç sıfır piksel
    # değiştirir. Bulunamazsa (aurora · card-royale · night-hunt ilan etmiyor)
    # eski sezgiye düşülür.
    ilan = _ilan
    vurgu_ailesi = ""
    if ilan is not None and aile_list:
        vurgu_ailesi = min(aile_list, key=lambda a: _de(_lab(capalar[a]), _lab(ilan)))
        if _de(_lab(capalar[vurgu_ailesi]), _lab(ilan)) > 12.0:
            vurgu_ailesi = ""        # hiçbir aile yakın değil — sezgiye dön
    if not vurgu_ailesi:
        if aile_list:
            vurgu_ailesi = max(
                aile_list,
                key=lambda a: _hsv(capalar[a])[1] * math.log1p(agirlik[int(a[1:])]))
        else:
            vurgu_ailesi = "notr"

    aydinlik = tur != "karanlik"
    roller = {
        "zemin":       f"notr.{'k200' if aydinlik else 'k900'}",
        "zemin_alt":   f"notr.{'k100' if aydinlik else 'k800'}",
        "panel":       f"notr.{'k100' if aydinlik else 'k800'}",
        "metin":       f"notr.{'k900' if aydinlik else 'k100'}",
        "metin_soluk": f"notr.{'k600' if aydinlik else 'k400'}",
        "kenar":       f"notr.{'k600' if aydinlik else 'k700'}",
        "golge":       "notr.k900",
        # PERDENİN ÜSTÜNDEKİ YAZI BANDA BAĞLI DEĞİLDİR. `metin` uygulama
        # yüzeyine (`zemin`/`panel`) göre tanımlıdır; aydınlık bir oyunda
        # koyu olur. Ama perde HER BANTTA koyudur (saf siyah × alfa), yani
        # onun üstündeki yazı her zaman açık olmalı. Aynı rolü kullanmak
        # aydınlık oyunlarda koyu-üstüne-koyu üretirdi.
        "metin_perde": "notr.k100",
        "vurgu":       f"{vurgu_ailesi}.k500",
        "vurgu_koyu":  f"{vurgu_ailesi}.k700",
        "vurgu_acik":  f"{vurgu_ailesi}.k300",
        "basari":      f"{_en_yakin(120)}.k500",
        "tehlike":     f"{_en_yakin(5)}.k500",
        "bilgi":       f"{_en_yakin(205)}.k500",
        # İKİNCİL DÜĞME — nötrün en açığı DEĞİL, vurgu ailesinin derin tonu.
        # Önce `zemin_alt` (notr.k100 = beyaz) kullanılmıştı ve koyu sahnede
        # saf beyaz düğmeler bağırıyordu. İkincil düğme birincil ile AYNI
        # AİLEDEN olmalı (tek renk ailesi kuralı) ama değer olarak net ayrışmalı.
        "dugme_ikincil":      f"{vurgu_ailesi}.k800",
        "dugme_ikincil_ust":  f"{vurgu_ailesi}.k700",
        # ── YAZI NÖTR, DOLGU AKSAN AİLESİNDEN ────────────────────────────
        # Eskiden yazı da aksan ailesindendi (`k200`) ve 2026-10-30'da
        # bibo-bash karesinde GÖZLE görüldü: dolgu #812C20 (koyu mercan),
        # yazı #F7C1B9 (açık pembe) — ölçülen oran 7,34:1 olmasına rağmen
        # pembe-üstüne-pembe DÜZ okunuyor ve ucuz duruyor. Oran ton farkını
        # saymaz; aynı ailede ayrışmayı tek başına parlaklık taşır.
        #
        # Kontrast eşiğini yükseltmek bunu ÇÖZMEZ, çünkü sorun parlaklık
        # değil kroma. Doğrusu yapısal: dolgu kimliği taşır (aksan ailesi),
        # yazı okunurluğu taşır (nötr). Stüdyo düğmelerinin tamamı böyledir.
        "dugme_ikincil_yazi": "notr.k100",
    }

    # ── KONTRAST DENETİMİ — üretim anında, sonradan değil ────────────────
    def _rel_l(c):
        def f(x):
            return x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4
        r, g, b = (f(v) for v in c)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b

    def _oran(a, b):
        la, lb = _rel_l(a), _rel_l(b)
        lo, hi = min(la, lb), max(la, lb)
        return (hi + 0.05) / (lo + 0.05)

    def _coz_yol(yol):
        a, k = yol.split(".")
        return palet[a][KADEME.index(k)]

    # ── DENETLENEN ÇİFTLER ───────────────────────────────────────────────
    # `dugme_ikincil_yazi / dugme_ikincil` 2026-10-30'a kadar DENETLENMİYORDU
    # ve üreteç k800 dolgu + k200 yazı yazıyordu → beş oyunda 3,79–5,19:1,
    # yani AA'nın altı. Hata .tres dosyalarında ELLE düzeltilmişti; üreteç
    # düzelmediği için bir sonraki `--yaz` düzeltmeyi SESSİZCE geri alacaktı.
    # Artefakt düzeltilip üreteci düzeltmemek, kusuru zamana yaymaktır.
    # Üçüncü alan: ZEMİN DE OYNATILABİLİR Mİ. Uygulama zemini (`zemin`,
    # `panel`) oynatılamaz — onu değiştirmek bütün ekranı değiştirir. Ama bir
    # DÜĞMENİN dolgusu o bileşene aittir; yazıyı okunur kılmak için dolgunun
    # koyulaştırılması meşrudur. bibo-market'te bu şarttı: altın ailesinin
    # HİÇBİR kademesi k800 dolgu üstünde AA vermiyor (azami 3,79), çünkü
    # rampa krem tarafında sıkışık. Yalnız yazıyı arayan bir düzeltici orada
    # "RAMPA YETMİYOR" deyip pes ediyordu.
    # Dördüncü alan: HEDEF ORAN. Çıkarımla belirlenmiyor, çift başına yazılı.
    #
    # 4,5 — metnin UYGULAMA ZEMİNİ üstündeki hâli. WCAG'in kanonik durumu ve
    #       ölçülmüş cevabı. Buraya pay eklemek `metin_soluk`u `metin`e bir
    #       kademe yaklaştırır ve SOLUK OLMA işini bitirir: erişilebilirlik
    #       tabanı uğruna görsel hiyerarşiyi yemiş oluruz.
    # 5,5 — bir BİLEŞENİN kendi dolgusu ile kendi yazısı. İkisi aynı ton
    #       ailesinden geldiği için ayrışmayı taşıyan tek kanal parlaklıktır;
    #       oran, ton farkının olmadığı yerde vaat ettiğinden düz okunur.
    #       Pay ayrıca rampa nicemlemesine ve ekran gamasına tampondur.
    CIFTLER = (("metin", "zemin", False, 4.5), ("metin", "panel", False, 4.5),
               ("metin_soluk", "zemin", False, 4.5),
               ("dugme_ikincil_yazi", "dugme_ikincil", True, 5.5))

    print("\nKONTRAST (zemin üstü metin 4,5:1 · bileşen dolgu/yazı 5,5:1):")
    duzeltme = 0
    for ust, alt, alt_oynar, hedef in CIFTLER:
        o = _oran(_coz_yol(roller[ust]), _coz_yol(roller[alt]))
        if o < hedef:
            # ── YÖN TAHMİN EDİLMEZ, RAMPA TARANIR ────────────────────────
            # Eski kod yönü türün bandından türetiyordu (`aydinlik`). Bu,
            # ZEMİNİ rampanın kendisinden gelen bir çift için yanlış: ikincil
            # düğmenin dolgusu KOYU (k800), yani aydınlık bir oyunda bile
            # yazının AÇILMASI gerekir. Doğrusu: AA'yı sağlayan kademeler
            # arasından ÖZGÜNE EN YAKIN olanı seç — en küçük görsel değişiklik.
            a, k = roller[ust].split(".")
            i0 = KADEME.index(k)
            alt_renk = _coz_yol(roller[alt])
            uygun = [(abs(i - i0), i, _oran(palet[a][i], alt_renk))
                     for i in range(len(KADEME))
                     if _oran(palet[a][i], alt_renk) >= hedef]
            if uygun:
                _, i, o2 = min(uygun)
                roller[ust] = f"{a}.{KADEME[i]}"
                duzeltme += 1
                print(f"   {ust}/{alt}: {o:.2f} → {o2:.2f}  (kademe {k}→{KADEME[i]})")
            elif alt_oynar:
                # Yazı tek başına yetmedi — DOLGUYU da ara. İki kademe çifti
                # taranır, özgün çifte en yakın AA çözümü seçilir.
                b, bk = roller[alt].split(".")
                j0 = KADEME.index(bk)
                aday = [(abs(i - i0) + abs(j - j0), i, j,
                         _oran(palet[a][i], palet[b][j]))
                        for i in range(len(KADEME)) for j in range(len(KADEME))
                        if _oran(palet[a][i], palet[b][j]) >= hedef]
                if aday:
                    _, i, j, o2 = min(aday)
                    roller[ust] = f"{a}.{KADEME[i]}"
                    roller[alt] = f"{b}.{KADEME[j]}"
                    # Üst kenar dolgunun bir kademe AÇIĞI kalmalı (hacim ipucu).
                    ust_rol = alt + "_ust"
                    if ust_rol in roller:
                        roller[ust_rol] = f"{b}.{KADEME[min(j + 1, len(KADEME) - 1)]}"
                    duzeltme += 1
                    print(f"   {ust}/{alt}: {o:.2f} → {o2:.2f}  "
                          f"(yazı {k}→{KADEME[i]} · dolgu {bk}→{KADEME[j]})")
                else:
                    print(f"   {ust}/{alt}: {o:.2f}  ⚠ RAMPA YETMİYOR")
            else:
                print(f"   {ust}/{alt}: {o:.2f}  ⚠ RAMPA YETMİYOR")
        else:
            print(f"   {ust}/{alt}: {o:.2f}  ✓")

    print("\nANLAMSAL ROLLER:")
    for r, y in roller.items():
        print(f"   {r:<13}{y:<14}{_hex(_coz_yol(y))}")

    if yaz:
        def _col(c):
            return f"Color({c[0]:.5f}, {c[1]:.5f}, {c[2]:.5f}, 1)"
        ramp_sat = ", ".join(
            f'"{ad}": [{", ".join(_col(c) for c in r)}]' for ad, r in palet.items())
        rol_sat = ", ".join(f'"{k}": "{v}"' for k, v in roller.items())
        metin = (
            '[gd_resource type="Resource" script_class="Palet" load_steps=2 format=3]\n\n'
            '[ext_resource type="Script" '
            'path="res://addons/umuty_engine/scripts/palet.gd" id="1"]\n\n'
            "[resource]\n"
            'script = ExtResource("1")\n'
            f'tur_bandi = "{tur}"\n'
            f"hedef_koyu = {koyu_h}\n"
            f"hedef_acik = {acik_h}\n"
            f"rampalar = {{{ramp_sat}}}\n"
            f"roller = {{{rol_sat}}}\n")
        hedef = KOK / "games" / oyun / "assets" / "palet.tres"
        hedef.parent.mkdir(parents=True, exist_ok=True)
        hedef.write_text(metin)
        print(f"\nyazildi: {hedef.relative_to(KOK)}  ({len(metin)} bayt)")
    return 0


CIRCIR_KABUK = KOK / "docs/qa/baselines/_palet_kabuk.json"


def kapi(yaz: bool = False) -> int:
    """KABUK kümelerini sayar; içerik ayrı sütunda BİLGİ olarak durur.

    ── NEDEN İKİ SÜTUN ─────────────────────────────────────────────────────
    Eski kapı tek sayı veriyordu ve sekiz oyunu da kırmızı gösteriyordu
    (70–186 küme, hedef 12). Sayı doğru, soru yanlıştı: 12 bir KABUK
    bütçesidir, sayılan ise kabuk + içerikti. card-royale'in 554 içerik
    rengi üreteçle yazılmış 48 temalık bir katalog; onları 12'ye indirmek
    oyunu yoksullaştırırdı. Bkz. BUTUNLUK_OLCUMU §33.

    ── TABAN 2026-11-08'DE YENİDEN KURULDU ─────────────────────────────────
    Sınıflandırma kusuru düzeltildikten SONRA. Eski taban bozuk bir ölçütle
    ölçülmüştü: "içerik" kararı PARANTEZ DERİNLİĞİNE bakıyordu, yani çok
    satıra sarılmış sıradan bir arayüz çağrısının ikinci satırı da katalog
    sayılıyor ve oradaki renk KABUK bütçesinden düşüyordu. Ölçüm kodun
    SARMA BİÇİMİNE bağlıydı — bir argüman listesine alan eklenince iki renk
    içerikten kabuğa geçti ve kapı sahte "gerileme" verdi.

    Düzeltilince dört oyun aynı kaldı (market · tumble · aurora · okey),
    dördü +1 çıktı (dash · bash · card-royale · night-hunt): sarılmış
    çağrılardaki renkler artık doğru yerde sayılıyor. Yeni taban bu DÜRÜST
    sayıdır; eskisi bir ölçüm kusurunun ürünüydü.

    ── TABAN 2026-11-08 (ikinci kez) ───────────────────────────────────────
    bibo-dash +1 ve bibo-tumble +1: marka kılavuzundaki aksanlara dönüldü
    (`Dash Lime #B8FF65` ve `Fail Magenta #FF5FD2`). Dört bibo oyununun ÜÇÜ
    aynı altındaydı; yeni tonlar kabukta gerçekten yeni birer küme açıyor.
    Bu bir SAPMA DEĞİL, hedeflenen ayrışma — oyunlar ilk bakışta ayırt
    edilebilsin diye. Aynı turda okey ve night-hunt'a eklenen sıfırlama
    düğmeleri ise yeni ton AÇMADI (her biri oyunun zaten kullandığı rengi
    kullanıyor) ve ikisi de taban değerinde kaldı.

    ── VE NEDEN CİRCİR ─────────────────────────────────────────────────────
    Kabuk kümesi bugün 24–76; hedef 12'ye inmek aşamalı bir göç. Sabit
    eşikli bir kapı o yol boyunca kırmızı kalır ve okunmaz hâle gelir
    (hafızadaki kural: kırmızı bir kapı, kapı değildir). Bu yüzden kapı
    YÖNLÜDÜR: ölçülen en iyi kabuk kümesini saklar, yalnız ARTIŞTA kırmızı
    yanar. Hedef 12 ayrı sütunda durur ve nereye gidildiğini söyler.
    """
    import json
    taban = json.loads(CIRCIR_KABUK.read_text()) if CIRCIR_KABUK.exists() else {}
    yeni_taban = {}
    print(f"{'oyun':<15}{'kabuk':>7}{'küme':>6}{'taban':>7}{'hedef':>7}"
          f"{'içerik':>8}{'küme':>6}  durum")
    kotu = 0
    for oyun in BANT:
        kabuk = [k[0] for k in topla(oyun, "kabuk")]
        icerik = [k[0] for k in topla(oyun, "icerik")]
        if not kabuk and not icerik:
            continue
        kk = kume_say(kabuk) if kabuk else 0
        ik = kume_say(icerik) if icerik else 0
        yeni_taban[oyun] = kk
        eski_t = taban.get(oyun)
        if eski_t is None:
            durum = "· taban yok"
        elif kk > eski_t:
            durum = f"⛔ GERİLEME ({eski_t} → {kk})"
            kotu += 1
        elif kk < eski_t:
            durum = f"↑ iyileşme ({eski_t} → {kk})"
        else:
            durum = "✓" if kk > 12 else "✓ hedefte"
        print(f"{oyun:<15}{len(kabuk):>7}{kk:>6}{(eski_t if eski_t is not None else '—'):>7}"
              f"{12:>7}{len(icerik):>8}{ik:>6}  {durum}")
    if yaz:
        CIRCIR_KABUK.parent.mkdir(parents=True, exist_ok=True)
        CIRCIR_KABUK.write_text(json.dumps(yeni_taban, indent=1, sort_keys=True) + "\n")
        print(f"\ncircir kuruldu: {CIRCIR_KABUK.relative_to(KOK)} ({len(yeni_taban)} giriş)")
        return 0
    print("\n" + ("⛔ kabuk kümesi arttı" if kotu else "✓ gerileme yok"))
    print("içerik sütunu BİLGİDİR, kapıya girmez — üretilmiş katalog "
          "(tema/dünya/skin) tutarsızlık değil, yönetilen çeşitliliktir.")
    return 1 if kotu else 0


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    if "--kapi" in sys.argv:
        raise SystemExit(kapi("--yaz" in sys.argv))
    raise SystemExit(rapor(a[0] if a else "bibo-market", "--yaz" in sys.argv))
