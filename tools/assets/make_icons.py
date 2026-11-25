#!/usr/bin/env python3
"""Umuty — UYGULAMA İKONU ÜRETİCİSİ (Android + iOS).

NEDEN VAR: altı projenin export preset'lerinde tek bir `launcher_icons/*` anahtarı
tanımlı değildi; yani KURULU UYGULAMALARIN İKONU GODOT'UN STOK ROBOT LOGOSUYDU.
App Store 1024×1024 ikon olmadan gönderim kabul etmez, Play ise uyarlanabilir
(adaptive) ikon ister. Ayrıca `branding/games/*.svg` dosyaları ESKİ oyun adlarıyla
yapılmış KELİME logolarıdır — 60 px'lik ikonda okunmaz, kullanılamaz.

TASARIM KARARI: portföy tutarlılığı + mağazada ayırt edilebilirlik.
  · Ortak iskelet: Umuty'nin yuvarlatılmış kare çerçevesi (logo-app-icon.svg ile aynı
    geometri: 1024 kutu, r=240 dış, 124 iç kenar boşluğu, r=188 iç)
  · Oyuna özgü: gradyan renkleri + tek bir kalın geometrik amblem
  Böylece altı ikon aynı aileden görünür ama telefonda karıştırılmaz.

DÖNÜŞTÜRÜCÜ: macOS QuickLook (`qlmanage`). ImageMagick'in yerleşik MSVG çizicisi
GRADYANLARI DÜŞÜRÜYOR — ölçüldü: coral→cyan gradyanlı ikon siyah üstüne siyah çıktı
(1024 px'te yalnız 90 farklı renk). QuickLook WebKit kullanır: aynı dosya 658 renkle
ve gradyanı yerinde çizilir.

ÜRETİLEN BOYUTLAR
  · Android launcher      192×192
  · Android adaptive fg   432×432  (güvenli alan: içerik merkezdeki %66'da kalır)
  · Android adaptive bg   432×432  (düz gradyan)
  · Android monochrome    432×432  (tema uyumlu: tek renk siluet)
  · iOS App Store       1024×1024  (alfa YOK — Apple şeffaflığı reddeder)
  · Godot proje ikonu     256×256

Kullanım: python3 tools/assets/make_icons.py [--only <oyun>]
"""
from __future__ import annotations

import argparse
import glob
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]

# Her oyun: (gradyan başlangıç, gradyan bitiş, amblem SVG parçası)
# Amblemler 1024'lük tuvalde, koyu #10141F ile "oyulmuş" gibi çizilir.
DARK = "#10141F"

GAMES: dict[str, dict] = {
    "aurora-2048": {
        "a": "#7C5CFF", "b": "#57E3FF",
        # iç içe iki kare — birleşen taşlar
        "mark": f'''
  <rect x="286" y="286" width="300" height="300" rx="58" fill="{DARK}"/>
  <rect x="438" y="438" width="300" height="300" rx="58" fill="{DARK}" opacity="0.55"/>''',
    },
    "card-royale": {
        "a": "#1E7A4C", "b": "#FFD166",
        # maça ucu + taban: kart simgesi
        "mark": f'''
  <path d="M512 268 L700 470 Q740 516 700 560 Q660 604 600 566 L588 558
           L610 700 L414 700 L436 558 L424 566 Q364 604 324 560
           Q284 516 324 470 Z" fill="{DARK}"/>''',
    },
    "bibo-dash": {
        "a": "#FFB45E", "b": "#FF6B57",
        # üç ileri chevron — hız
        "mark": f'''
  <path d="M300 330 L300 470 L430 512 L300 554 L300 694 L560 512 Z" fill="{DARK}"/>
  <path d="M560 330 L560 470 L690 512 L560 554 L560 694 L820 512 Z" fill="{DARK}" opacity="0.6"/>''',
    },
    "bibo-tumble": {
        "a": "#57E3FF", "b": "#B8FF65",
        # devrilen blok kulesi
        "mark": f'''
  <rect x="360" y="600" width="304" height="120" rx="26" fill="{DARK}"/>
  <rect x="392" y="452" width="240" height="120" rx="26" fill="{DARK}"/>
  <g transform="rotate(-18 512 360)">
    <rect x="424" y="300" width="176" height="120" rx="26" fill="{DARK}"/>
  </g>''',
    },
    "bibo-market": {
        "a": "#FFC857", "b": "#FF6B57",
        # alışveriş sepeti gövdesi + sap
        "mark": f'''
  <path d="M330 430 L694 430 L660 740 Q656 780 616 780 L408 780
           Q368 780 364 740 Z" fill="{DARK}"/>
  <path d="M420 430 L420 350 Q420 262 512 262 Q604 262 604 350 L604 430
           L544 430 L544 350 Q544 322 512 322 Q480 322 480 350 L480 430 Z" fill="{DARK}"/>''',
    },
    "bibo-bash": {
        "a": "#FF6B57", "b": "#57E3FF",
        # darbe yıldızı
        "mark": f'''
  <path d="M512 250 L578 404 L742 372 L640 502 L760 620 L596 646 L560 800
           L466 682 L336 762 L358 604 L214 552 L352 462 L292 316 L444 372 Z"
        fill="{DARK}"/>''',
    },
    # ── SONRADAN EKLENEN İKİ OYUN ───────────────────────────────────────────
    # okey-classic ve night-hunt bu sözlükte YOKTU; sonuç olarak ikisinde de
    # yalnız 256 px'lik Godot proje ikonu vardı — uyarlanabilir Android ikonu ve
    # App Store'un zorunlu tuttuğu 1024 px'lik ikon üretilmiyordu. Sayıyla:
    # diğer altı oyunda 4 ikon dosyası, bu ikisinde 2.
    "okey-classic": {
        # Yeşil çuha → fildişi taş. card-royale da yeşil ailede ama SİLUET ayırır:
        # orada maça ucu, burada dikdörtgen taş. Renk değil şekil ayırt ettirir.
        "a": "#2E7D5B", "b": "#EDE3CF",
        # iki okey taşı — biri önde, biri arkada hafif eğik
        "mark": f'''
  <g transform="rotate(9 640 540)">
    <rect x="536" y="352" width="232" height="344" rx="40" fill="{DARK}" opacity="0.62"/>
    <circle cx="652" cy="606" r="34" fill="url(#g)" opacity="0.62"/>
  </g>
  <g transform="rotate(-8 430 520)">
    <rect x="300" y="322" width="248" height="368" rx="42" fill="{DARK}"/>
    <circle cx="424" cy="586" r="37" fill="url(#g)"/>
  </g>''',
    },
    # ── DOKUZUNCU OYUN: MOZAİK SUDOKU (2026-11-12) ──────────────────────
    # Renk ailesi ÇAMGÖBEĞİ: sekiz ikonun hiçbirinde soğuk bir birincil yok
    # (mor, yeşil, turuncu, sarı, mavi-cyan ikincil olarak var ama birincil
    # değil). Rafta ayrışmanın en ucuz yolu kullanılmamış bandı almaktır.
    #
    # Amblem: ÜÇ HÜCRELİ BİR MOZAİK KÖŞESİ + bir rakam değil bir BOŞLUK.
    # Rakam çizmedik ve bu bilinçli: "9" ya da "5" çizen onlarca sudoku
    # ikonu var ve 60 px'te hepsi aynı görünüyor. Ayırt eden şey ızgaranın
    # KIRILMIŞ olması — mozaik, düzgün ızgara değil.
    "sudoku-mozaik": {
        "a": "#1F776E", "b": "#69D6CC",
        "mark": f'''
  <rect x="268" y="268" width="216" height="216" rx="34" fill="{DARK}"/>
  <rect x="540" y="268" width="216" height="216" rx="34" fill="{DARK}" opacity="0.52"/>
  <rect x="268" y="540" width="216" height="216" rx="34" fill="{DARK}" opacity="0.52"/>
  <g transform="rotate(-11 648 648)">
    <rect x="540" y="540" width="216" height="216" rx="34" fill="{DARK}"/>
  </g>''',
    },
    # ── ONUNCU OYUN: PAYANDA (2026-11-12) ───────────────────────────────
    # Renk ailesi KEHRİBAR/GECE: dokuz ikonun hiçbirinde "koyu gece +
    # sıcak ışık" ikilisi yok. Oyunun kendi paleti de bu (bkz.
    # `games/payanda/assets/palet.tres`): ışık ancak karanlıkta ışıktır.
    #
    # Amblem: ÜST ÜSTE ÜÇ KAT + bir tanesi KAYMIŞ. Bir kule silueti
    # çizmedik ve bu bilinçli — "kule" çizen onlarca ikon var ve 60 px'te
    # hepsi aynı dikdörtgen. Ayırt eden şey KAYMA: oyunun tek konusu
    # hizalama, ikon da onu söylüyor. En üstteki kat ayrıca ışıklı
    # (pencere), yani "bina" okuması siluetten değil IŞIKTAN geliyor.
    "payanda": {
        "a": "#20262F", "b": "#E0A33E",
        "mark": f'''
  <rect x="250" y="620" width="524" height="152" rx="26" fill="{DARK}"/>
  <rect x="286" y="446" width="452" height="152" rx="26" fill="{DARK}"
        opacity="0.78"/>
  <g transform="rotate(-7 512 330)">
    <rect x="322" y="254" width="380" height="152" rx="26" fill="{DARK}"/>
    <rect x="372" y="300" width="42" height="60" rx="10" fill="url(#g)"/>
    <rect x="452" y="300" width="42" height="60" rx="10" fill="url(#g)"/>
    <rect x="532" y="300" width="42" height="60" rx="10" fill="url(#g)"/>
    <rect x="612" y="300" width="42" height="60" rx="10" fill="url(#g)"/>
  </g>''',
    },
    "ilmek": {
        # Arka plan KOYU TEZGAH, amblem IPLIKLERIN KENDISI.
        #
        # ⚠ İLK DENEMEDE AMBLEM GÖRÜNMEDİ VE SEBEP ÖĞRETİCİ: şeritleri
        # `url(#g)` ile boyamıştım, yani ARKA PLANIN GRADYANIYLA. Zemin de
        # o gradyandı; amblem zemine karıştı ve 60 px'te yalnız iki koyu
        # çubuk ("H" harfi) okunuyordu. Bunu ancak ikonu 60 px'e küçültüp
        # BAKMAK gösterdi — dosya üretildi, araç "7 ikon üretildi" dedi,
        # hiçbir şey kırmızıya dönmedi.
        #
        # Deponun öteki ikonları `{DARK}` leke + `url(#g)` vurgu düzenini
        # kullanıyor. Burada farklı bir yol gerekti çünkü amblemin kendisi
        # RENKLİ olmak zorunda: oyunun tek cümlesi "üç iplik bir arada" ve
        # iplikleri tek renge indirmek o cümleyi siler. Çözüm gradyanı
        # KOYULAŞTIRMAK (tezgâh gölgesi → ceviz) ve şeritleri ipliklerin
        # gerçek renkleriyle boyamak.
        #
        # ⚠ ALT-ÜST GEÇİŞİ ÇİZİM SIRASIYLA DEĞİL, YAMA İLE KURULUYOR.
        # Yalnız sıra kullanılsaydı bütün dikeyler bütün yatayların
        # üstünde kalırdı ve ortaya örgü değil ÜST ÜSTE İKİ ÇUBUK çıkardı.
        # İki kesişim yatay iplikle yeniden boyanıyor; bezayağı ancak
        # böyle doğuyor.
        #
        # Renk ailesi KÖK BOYA + ÇİVİT + SAFRAN: on ikonun hiçbirinde bu
        # üçlü yok (night-hunt mor→kırmızı, payanda gece→kehribar,
        # sudoku teal, aurora mor).
        "a": "#1A1310", "b": "#3C2A1F",
        "mark": """
  <!-- BEZAYAGI: iki civit dikey, iki kok boya yatay, GERCEK alt-ust. -->
  <rect x="236" y="306" width="552" height="126" rx="26" fill="#CB6855"/>
  <rect x="236" y="592" width="552" height="126" rx="26" fill="#CB6855"/>
  <rect x="306" y="236" width="126" height="552" rx="26" fill="#6C98C5"/>
  <rect x="592" y="236" width="126" height="552" rx="26" fill="#6C98C5"/>
  <rect x="306" y="592" width="126" height="126" rx="8" fill="#CB6855"/>
  <rect x="592" y="306" width="126" height="126" rx="8" fill="#CB6855"/>
  <rect x="432" y="432" width="160" height="160" rx="34" fill="#D9A441"/>
""",
    },
    "night-hunt": {
        # Gece moru → kan kırmızısı. Tür: gece avı (kurtadam/vampir).
        "a": "#241540", "b": "#FF5C6B",
        # hilal + üç pençe izi. Hilal tek başına genel bir "gece" uygulaması gibi
        # okunurdu; pençe onu AVA bağlıyor. 60 px'te ikisi de ayırt edilebilir
        # çünkü ikisi de kalın ve tek parça.
        "mark": f'''
  <circle cx="470" cy="500" r="212" fill="{DARK}"/>
  <circle cx="566" cy="440" r="182" fill="url(#g)"/>
  <g fill="{DARK}">
    <path d="M300 742 L352 468 L392 476 L344 748 Z"/>
    <path d="M392 768 L444 452 L486 460 L438 774 Z"/>
    <path d="M486 754 L538 480 L578 488 L530 760 Z"/>
  </g>''',
    },
}

TEMPLATE = '''<svg width="1024" height="1024" viewBox="0 0 1024 1024" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="g" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="%A%"/>
      <stop offset="100%" stop-color="%B%"/>
    </linearGradient>
  </defs>
  %BASE%
  %MARK%
</svg>
'''
# Tam ikon: koyu dış çerçeve + gradyanlı iç kare (logo-app-icon.svg ile aynı geometri)
FULL_BASE = f'''<rect width="1024" height="1024" rx="240" fill="{DARK}"/>
  <rect x="124" y="124" width="776" height="776" rx="188" fill="url(#g)"/>'''
# Adaptive arka plan: kenardan kenara gradyan (Android kendi maskesini uygular)
BG_BASE = '<rect width="1024" height="1024" fill="url(#g)"/>'


def _zemin_ekle(svg: str, renk: str) -> str:
    """SVG gövdesinin EN BAŞINA opak bir zemin koyar.

    `</defs>`den hemen sonra ekleniyor: gradyan tanımları korunur, zemin
    bütün çizimin altında kalır.
    """
    im = svg.index("</defs>") + len("</defs>")
    return (svg[:im]
            + '\n  <rect width="1024" height="1024" fill="%s"/>' % renk
            + svg[im:])


def _ql(svg: str, tmp: pathlib.Path, ad: str):
    """Tek bir qlmanage geçişi — opak PNG döndürür."""
    src = tmp / ("%s.svg" % ad)
    src.write_text(svg)
    subprocess.run(["qlmanage", "-t", "-s", "1024", "-o", str(tmp), str(src)],
                   capture_output=True)
    yol = tmp / ("%s.svg.png" % ad)
    if not yol.exists():
        got = glob.glob(str(tmp / ("%s*.png" % ad)))
        if not got:
            raise RuntimeError("qlmanage PNG üretmedi (%s)" % ad)
        yol = pathlib.Path(got[0])
    return Image.open(yol).convert("RGB")


def render(svg: str, size: int, out: pathlib.Path, keep_alpha: bool) -> None:
    """SVG → PNG.

    ═══════════════════════════════════════════════════════════════════════
    ⚠ `qlmanage` SAYDAMLIĞI KORUMAZ — VE BU, BEŞ OYUNUN TEMA İKONUNU
      SESSİZCE BEYAZ KAREYE ÇEVİRMİŞTİ (bulundu 2026-11-19)
    ═══════════════════════════════════════════════════════════════════════
    macOS QuickLook SVG'yi OPAK BEYAZ zemine basar. Araç bunu hiç fark
    etmiyordu çünkü dosya üretiliyor, boyut doğru, çıkış kodu 0 ve ekrana
    "7 ikon üretildi" yazıyordu. Ölçüldüğünde beş oyunun da
    `icon_adaptive_mono.png` dosyası %100 BEYAZ, %0 saydam çıktı:
    Android 13+ tema ikonu tek renk SİLUET bekler, sistem onu kendi
    renklendirir — beyaz kare hiçbir şey göstermez. Aynı kusur
    `icon_adaptive_fg.png`i de vuruyordu: adaptive ön plan saydam olmak
    zorunda, yoksa başlatıcı arka plan katmanını TAMAMEN örten bir beyaz
    kare çiziyor.

    ⚠ IMAGEMAGICK DOĞRUDAN ÇÖZÜM DEĞİL. Alfayı koruyor ama kendi SVG
    çizicisi `linearGradient` DESTEKLEMİYOR: ikonların iç karesi düz siyah
    çıkıyor (ölçüldü, yan yana bakıldı). Yani "rasterizer değiştir" demek
    bir kusuru başkasıyla takas etmek olurdu.

    ÇÖZÜM — İKİ ZEMİN, ANALİTİK ALFA: aynı SVG bir kez SİYAH bir kez BEYAZ
    zemine basılıyor. Alfa karışım denkleminden birebir çıkıyor:
        P_siyah = C·a                P_beyaz = C·a + (1 − a)
        ⇒ a = 1 − (P_beyaz − P_siyah)        ⇒ C = P_siyah / a
    Kenar yumuşatması dâhil doğru sonuç verir (yarı saydam piksel de
    çözülür) ve qlmanage'ın DOĞRU çizimi korunur. Bedeli: alfa isteyen
    çıktı başına iki geçiş.
    """
    tmp = pathlib.Path(tempfile.mkdtemp())
    try:
        if not keep_alpha:
            # APP STORE ALFA KABUL ETMEZ: zemin koyu renkle düzleştirilir.
            im = _ql(_zemin_ekle(svg, DARK), tmp, "duz")
        else:
            siyah = np.asarray(_ql(_zemin_ekle(svg, "#000000"), tmp, "siyah"),
                               dtype=np.float64) / 255.0
            beyaz = np.asarray(_ql(_zemin_ekle(svg, "#FFFFFF"), tmp, "beyaz"),
                               dtype=np.float64) / 255.0
            if siyah.shape != beyaz.shape:
                raise RuntimeError("iki geçişin boyutu tutmadı")
            a = np.clip(1.0 - (beyaz - siyah).mean(axis=2), 0.0, 1.0)
            guvenli = np.maximum(a, 1e-6)[..., None]
            c = np.clip(siyah / guvenli, 0.0, 1.0)
            rgba = np.concatenate([c, a[..., None]], axis=2)
            im = Image.fromarray((rgba * 255.0 + 0.5).astype(np.uint8))
        im = im.resize((size, size), Image.LANCZOS)
        out.parent.mkdir(parents=True, exist_ok=True)
        im.save(out)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


## Bu aracın ÜRETTİĞİ klasörü işaretleyen damga.
DAMGA = ".make_icons"


def sahibi_miyiz(dest: pathlib.Path) -> bool:
    """Bu klasördeki ikonları BU araç mı üretti?

    ═══════════════════════════════════════════════════════════════════════
    ⚠ BU KORUMA GERÇEK BİR KAZADAN SONRA KONDU (2026-11-19)
    ═══════════════════════════════════════════════════════════════════════
    `GAMES` sözlüğünde ON BİR oyun var ama bu araç bunların yalnız BEŞİNİN
    ikonlarını üretiyor (ilmek · night-hunt · okey-classic · payanda ·
    sudoku-mozaik). Kalan altısının (aurora-2048, card-royale, dört bibo)
    ikonları BAŞKA bir yoldan geldi ve çok daha zengin: aurora'da gerçek
    512/1024/2048 karoları ve ışıma, card-royale'de çizilmiş iskambiller,
    bibo-bash'te kahramanın 3B portresi.

    `python3 tools/assets/make_icons.py` (--only vermeden) koşturulduğunda
    araç o altı oyunun ikonlarını da ÜSTÜNE YAZDI ve yerine düz SVG
    amblemler koydu. Hiçbir şey uyarmadı: "7 ikon üretildi" yazdı, çıkış
    kodu 0 oldu. Kusur ancak `git` indeksiyle piksel karşılaştırması
    yapılınca görüldü (%100 piksel farkı) ve geri alındı.

    Koruma: araç kendi yazdığı klasöre bir damga bırakıyor. Damgası
    olmayan ama içinde ikon bulunan klasöre YAZMIYOR. `--zorla` bilerek
    geçmek isteyen için duruyor.
    """
    if not (dest / "icon_512.png").exists():
        return True                      # boş klasör — serbest
    return (dest / DAMGA).exists()


def build(game: str, zorla: bool = False) -> list[str]:
    cfg = GAMES[game]
    proj = ROOT / "games" / game
    dest = proj / "assets" / "branding"
    if not zorla and not sahibi_miyiz(dest):
        raise PermissionError(
            "%s: klasörde bu aracın damgası yok — ikonlar BAŞKA bir yoldan "
            "geldi ve üstlerine yazmak onları siler. Bilerek değiştirmek "
            "için --zorla." % game)
    made = []

    full = TEMPLATE.replace("%A%", cfg["a"]).replace("%B%", cfg["b"]) \
                   .replace("%BASE%", FULL_BASE).replace("%MARK%", cfg["mark"])
    # ADAPTIVE ÖN PLAN: Android ikonun kenarlarını kırpar; amblem merkezdeki güvenli
    # alanda kalmalı. 1024 tuvalde %66 → amblemi 0.66 ölçekle merkeze küçültüyoruz.
    fg = TEMPLATE.replace("%A%", cfg["a"]).replace("%B%", cfg["b"]) \
                 .replace("%BASE%", "") \
                 .replace("%MARK%",
                          f'<g transform="translate(174 174) scale(0.66)">{cfg["mark"]}</g>')
    bg = TEMPLATE.replace("%A%", cfg["a"]).replace("%B%", cfg["b"]) \
                 .replace("%BASE%", BG_BASE).replace("%MARK%", "")
    # MONOCHROME: Android 13+ tema ikonu — tek renk siluet, sistem renklendirir.
    # ⚠ MONO BÜTÜN DOLGULARI BEYAZA ÇEVİRİR, YALNIZ `DARK` VE GRADYANI
    # DEĞİL. Eski hâli `cfg["mark"].replace(DARK, "#FFFFFF")` idi ve
    # deponun o günkü on ikonu için yetiyordu, çünkü hepsinin amblemi ya
    # `{DARK}` ya `url(#g)` ile boyanıyordu. ilmek'in amblemi İPLİKLERİN
    # GERÇEK RENKLERİNİ kullanıyor (gerekçesi o oyunun künyesinde) ve
    # mono çıktısı RENKLİ üretiliyordu — Android 13+ tema ikonu tek renk
    # siluet bekler, sistem onu kendi renklendirir. Hiçbir şey hata
    # vermiyordu: dosya üretiliyor, araç "7 ikon" diyordu.
    # Düzeltme genel: amblemdeki HER `fill="#..."` beyaza çevriliyor.
    mono_mark = re.sub(r'fill="#[0-9A-Fa-f]{3,8}"', 'fill="#FFFFFF"',
                       cfg["mark"].replace(DARK, "#FFFFFF"))
    mono = TEMPLATE.replace("%A%", "#FFFFFF").replace("%B%", "#FFFFFF") \
                   .replace("%BASE%", "") \
                   .replace("%MARK%",
                            '<g transform="translate(174 174) scale(0.66)">'
                            + mono_mark + '</g>')

    for svg, size, name, alpha in [
        (full, 1024, "icon_1024.png", False),      # iOS App Store (alfa yok)
        (full, 512, "icon_512.png", False),        # Play mağaza listesi
        (full, 256, "icon.png", True),             # Godot proje ikonu
        (full, 192, "icon_192.png", True),         # Android launcher
        (fg, 432, "icon_adaptive_fg.png", True),
        (bg, 432, "icon_adaptive_bg.png", True),
        (mono, 432, "icon_adaptive_mono.png", True),
    ]:
        p = dest / name
        render(svg, size, p, alpha)
        made.append(name)
    # Godot proje ikonu kökte de dursun (project.godot buna bakar)
    shutil.copy(dest / "icon.png", proj / "icon.png")
    # Damgayı BİZ yazdığımızı işaretle (künyesi `sahibi_miyiz` içinde).
    (dest / DAMGA).write_text(
        "Bu klasördeki ikonlar tools/assets/make_icons.py ile üretildi.\n"
        "Damga silinirse araç bir daha YAZMAZ (üstüne yazma koruması).\n")
    return made


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--only")
    ap.add_argument("--zorla", action="store_true",
                    help="bu aracın üretmediği ikonların da üstüne yaz")
    a = ap.parse_args()
    names = [a.only] if a.only else list(GAMES)
    atlanan = 0
    for g in names:
        if g not in GAMES:
            print(f"bilinmeyen oyun: {g}")
            return 2
        try:
            made = build(g, a.zorla)
        except PermissionError as e:
            # ⚠ SESSİZCE ATLAMIYORUZ. Atlanan oyun, ölçülmemiş oyundur;
            # ekrana yazılmazsa "hepsi üretildi" sanılır.
            print(f"{g:<14} ATLANDI — {e}")
            atlanan += 1
            continue
        print(f"{g:<14} {len(made)} ikon üretildi -> games/{g}/assets/branding/")
    if atlanan:
        print(f"\n[ikon] {atlanan} oyun KORUMA nedeniyle atlandı.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
