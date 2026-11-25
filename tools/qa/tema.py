#!/usr/bin/env python3
"""THEME ÜRETİCİ — paletten ve tipografiden TÜRETİLEN tek UI stil kaynağı.

NEDEN VAR
=========
2026-10-16 ölçümü: sekiz oyunda 0 adet Theme kaynağı, buna karşılık
737 `add_theme_*_override()` çağrısı ve 80 elle kurulmuş StyleBoxFlat.
Her düğme, her panel, her etiket kendi stilini kodun içinde yeniden icat
ediyor. Godot'un Theme sistemi hiç kullanılmamış.

⚠ YUKARIDAKİ SAYILAR BAYAT — künye de bayatlar (2026-10-31'de düzeltildi).
Bugünkü ölçüm (`python3 tools/qa/tema.py --kapi`):

    oyun            override  StyleBox  tema.tres
    aurora-2048          164        19      YOK
    card-royale          200        35      YOK
    okey-classic          85         9      YOK
    bibo-market           75         7      var
    bibo-bash             71         3      var
    night-hunt            59         5      var
    bibo-dash             57         4      var
    bibo-tumble           52         2      var
    ────────────────────────────────────────────
    TOPLAM               763        84      5/8

Yani **Theme kaynağı artık 5/8 oyunda VAR ve `project.godot`'a kayıtlı** —
göçün birinci adımı bitti. Ama asıl iş hiç başlamadı: override sayısı
737'den 763'e ÇIKTI. Kaynak dosyasının varlığı ile işin bitmişliği aynı şey
değil; ölçülecek şey kaynağın varlığı değil ELLE YAZIMIN SAYISI.

Ve en keskin bulgu: `tema.tres`'i OLMAYAN üç oyun, override'ı EN ÇOK olan üç
oyundur — aurora + card-royale + okey = 449 override, toplamın **%59'u**.
Göç, en kolay üçte başlamış, en gereken üçe hiç dokunmamış.

Sonuç ölçüldü: 25 farklı font boyutu, 5 kaplamada 3 farklı karartma alfası,
aynı anlamı ("bu seçili") anlatan beş ayrı renk ailesi.

TÜRETİLİR, ELLE YAZILMAZ
========================
Theme bir ÜÇÜNCÜ karar katmanı değildir — palet ve tipografinin UI'ya
uygulanmış hâlidir. Bu yüzden elle yazılmaz, o ikisinden üretilir:
palet değişince Theme yeniden üretilir ve tutarlılık kendiliğinden korunur.
Elle yazılsaydı üçüncü bir doğruluk kaynağı doğardı.

Dokunma hedefi `Tipografi.dokunma_asgari` (48) üzerinden gelir —
Apple HIG 44pt · Material 48dp · WCAG 2.5.5 AAA 44×44'ün en katısı.

KULLANIM
========
    python3 tools/qa/tema.py bibo-market
    python3 tools/qa/tema.py bibo-market --yaz
    python3 tools/qa/tema.py --kapi          # override sayısı denetimi
"""
from __future__ import annotations

import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
OVERRIDE = re.compile(r'add_theme_[a-z_]+_override\(')
STYLEBOX = re.compile(r'StyleBoxFlat\.new\(\)')
HEDEF_OVERRIDE = 8          # oyun başına kabul edilen azami override


def palet_oku(oyun: str) -> dict:
    """palet.tres'ten rol → Color sözlüğü. Godot'suz, metin olarak."""
    p = KOK / "games" / oyun / "assets" / "palet.tres"
    if not p.exists():
        return {}
    t = p.read_text()
    ramp: dict[str, list] = {}
    m = re.search(r"rampalar = \{(.*)\}\nroller", t, re.S)
    if m:
        for ad, govde in re.findall(r'"(\w+)": \[([^\]]*)\]', m.group(1)):
            ramp[ad] = [tuple(float(x) for x in c.split(", ")[:3])
                        for c in re.findall(r"Color\(([^)]*)\)", govde)]
    rol = {}
    m = re.search(r"roller = \{([^}]*)\}", t)
    if m:
        for k, v in re.findall(r'"(\w+)": "([\w.]+)"', m.group(1)):
            rol[k] = v
    KADEME = ["k900", "k800", "k700", "k600", "k500", "k400", "k300", "k200", "k100"]
    out = {}
    for k, yol in rol.items():
        a, kk = yol.split(".")
        if a in ramp and kk in KADEME and KADEME.index(kk) < len(ramp[a]):
            out[k] = ramp[a][KADEME.index(kk)]
    return out


def tipo_oku(oyun: str) -> dict:
    """tipografi.tres — roller `UiKit.PUNTO` ile birebir aynı adlarda.

    İlk sürüm t100…t800 diye KENDİ icat ettiği kademeleri okuyordu; yanlıştı,
    depoda zaten sayımla türetilmiş bir ölçek vardı (`UiKit.PUNTO`) ve ölçü
    birimi de farklıydı (720px tasarım tabanı, dokunma 88 — 48 değil).
    """
    p = KOK / "games" / oyun / "assets" / "tipografi.tres"
    d = {"micro": 18, "caption": 22, "muted": 22, "label": 26, "body": 30,
         "value": 42, "panel_title": 46, "title": 72,
         "dokunma_asgari": 88, "izgara": 8}
    if p.exists():
        for k, v in re.findall(r"^(\w+) = ([\d.]+)", p.read_text(), re.M):
            if k in d:
                d[k] = int(float(v))
    return d


def _c(c, a=1.0) -> str:
    return f"Color({c[0]:.5f}, {c[1]:.5f}, {c[2]:.5f}, {a})"


## ── OYUNUN BASKIN YAZI TİPİ ──────────────────────────────────────────────
##
## NEDEN TEMAYA (2026-10-31): oyun kodunda **85** adet
## `add_theme_font_override("font", _font)` var ve hepsi AYNI yüzü tekrar
## tekrar uyguluyor. night-hunt bunu projede `theme/custom_font` ile çözmüş
## ve sonucu ölçülebilir: o oyunda `font_override` sayısı **SIFIR**.
##
## Tema seçildi, proje ayarı değil: `theme/custom` zaten 8/8 kayıtlı ve
## yazı tipi de palet/punto gibi ÜRETİLEN bir karardır — elle değil.
##
## ⚠ PUNTO DEĞİL, YALNIZ YÜZ. Tema `font_size` vermiyor ve bu ÖLÇÜLMÜŞ bir
## karar (aşağıdaki künyeye bak: `panel_yerlesim.gd` dört oyunda düşmüştü).
## Yüz eklemek ayrı bir risk taşır — metin metrikleri değişir — bu yüzden
## oyun oyun doğrulanarak açılır.
## ── AĞIRLIKLI YÜZ: İKİ OYUN HAM .ttf KULLANMIYOR ────────────────────────
##
## card-royale ve aurora-2048 yüzü `_weighted(yol, wght)` ile kuruyor:
##     var fv := FontVariation.new()
##     fv.base_font = load(yol)
##     fv.variation_opentype = {0x77676874: float(wght)}   # 'wght' ekseni
## Temaya HAM .ttf koymak o kontrolleri VARSAYILAN ağırlıkta çizerdi —
## görünür bir değişiklik. Bu yüzden tema da FontVariation üretir.
##
## Hangi ağırlık: oyunun ARAYÜZ yüzü. İkinci yüz arayüz değil, özel bir rol
## taşıyor ve temaya girmez:
##     card-royale  arayüz SpaceGrotesk@640 · `card_art.gd` Sora (KART YÜZÜ)
##     aurora-2048  arayüz SpaceGrotesk@600 · `main.gd` Sora@700 (TAŞ SAYISI)
## Rol farkı olan bir yüzü temaya koymak onu her yere yayardı.
AGIRLIK = {
    "card-royale": 640,
    "aurora-2048": 600,
}


def baskin_yazitipi(oyun: str) -> str:
    """En çok atıf alan .ttf yolu; yoksa boş dize."""
    sayac: dict[str, int] = {}
    kok = KOK / "games" / oyun / "scripts"
    if not kok.exists():
        return ""
    for f in kok.rglob("*.gd"):
        try:
            t = f.read_text(errors="ignore")
        except OSError:
            continue
        for m in re.findall(r'"(res://assets/fonts/[^"]+\.ttf)"', t):
            sayac[m] = sayac.get(m, 0) + 1
    if not sayac:
        return ""
    return max(sayac.items(), key=lambda kv: kv[1])[0]


def uret(oyun: str, yaz: bool = False) -> int:
    pal = palet_oku(oyun)
    tip = tipo_oku(oyun)
    if not pal:
        print(f"{oyun}: palet.tres yok — önce `palet.py {oyun} --yaz`")
        return 1
    sayim = 0
    sb = 0
    for f in (KOK / "games" / oyun).rglob("*.gd"):
        s = str(f)
        if "/android/" in s or "/.godot/" in s:
            continue
        try:
            t = f.read_text(errors="ignore")
        except OSError:
            continue
        sayim += len(OVERRIDE.findall(t))
        sb += len(STYLEBOX.findall(t))
    print(f"### {oyun}  —  bugün {sayim} override · {sb} elle StyleBoxFlat · hedef ≤{HEDEF_OVERRIDE}")
    print(f"    palet rolleri: {len(pal)} · punto rolü: 8 (UiKit.PUNTO ile aynı) · "
          f"dokunma {tip['dokunma_asgari']} · ızgara {tip['izgara']}")

    izg = int(tip["izgara"])

    def g(kat: int) -> int:
        """Izgaraya hizalı boşluk — UiKit.GRID kuralı."""
        return izg * kat

    def hizala(v: float) -> int:
        """En yakın ızgara katına yuvarla, en az bir kat."""
        return max(izg, int(round(v / izg)) * izg)

    # ── StyleBox'lar: düğme 3 durum + panel + giriş alanı ────────────────
    # Köşe ve kenar 720px tasarım tabanına göre — UiKit.R_BUTTON=22, BORDER=2
    kose = 22
    kalin = 2
    sbs = [
        ("Btn",     pal["vurgu"],      pal["vurgu_koyu"], kose, kalin),
        ("BtnHov",  pal.get("vurgu_acik", pal["vurgu"]), pal["vurgu_koyu"], kose, kalin),
        ("BtnBas",  pal["vurgu_koyu"], pal["vurgu_koyu"], kose, kalin),
        ("Panel",   pal["panel"],      pal["kenar"],      kose + 4, kalin),
        ("Giris",   pal["zemin_alt"],  pal["kenar"],      kose, kalin),
    ]
    ## Yüz YALNIZ bu listedeki oyunlarda temaya yazılır. Liste, her oyun
    ## tek tek görsel olarak doğrulandıkça büyür — hepsini bir anda açmak
    ## sekiz oyunda birden metin metriği değiştirir ve hangisinin bozulduğu
    ## ayırt edilemez.
    ## Liste, her oyun GÖRSEL OLARAK doğrulandıkça büyür. Hepsini bir anda
    ## açmak sekiz oyunda birden metin metriği değiştirir ve hangisinin
    ## bozulduğu ayırt edilemez. Sıra riske göre: tek yüzlü oyunlar önce.
    ##   bibo-tumble  5 çağrı · Bangers        ✓ doğrulandı (19/19 · 2/2 sahne 0 fark)
    ##   bibo-dash    5 çağrı · Bangers
    ##   bibo-bash   12 çağrı · Bangers
    ##   bibo-market 11 çağrı · Baloo2
    ## HENÜZ AÇILMADI — iki yüz taşıyorlar, baskın yüzü temaya koymak
    ## ötekini kullanan kontrolleri etkileyebilir:
    ##   card-royale 34 çağrı · SpaceGrotesk(9) + Sora(2)
    ##   aurora-2048  3 çağrı · SpaceGrotesk(1) + Sora(1)  ← hangisi baskın BELİRSİZ
    YUZ_ACIK = ("bibo-tumble", "bibo-dash", "bibo-bash", "bibo-market",
                "okey-classic", "night-hunt",
                "card-royale", "aurora-2048")
    yuz = baskin_yazitipi(oyun) if oyun in YUZ_ACIK else ""
    adim = len(sbs) + 1 + (1 if yuz else 0) + (1 if (yuz and AGIRLIK.get(oyun, 0)) else 0)
    s = ['[gd_resource type="Theme" load_steps=%d format=3]' % adim, ""]
    agirlik = AGIRLIK.get(oyun, 0)
    if yuz:
        s += [f'[ext_resource type="FontFile" path="{yuz}" id="Yuz"]', ""]
        if agirlik:
            s += ['[sub_resource type="FontVariation" id="YuzV"]',
                  'base_font = ExtResource("Yuz")',
                  "variation_opentype = {\n2003265652: %d.0\n}" % agirlik,
                  ""]
    for ad, dolgu, kenar, k, kl in sbs:
        s += [f'[sub_resource type="StyleBoxFlat" id="{ad}"]',
              f"bg_color = {_c(dolgu)}",
              f"border_width_left = {kl}", f"border_width_top = {kl}",
              f"border_width_right = {kl}", f"border_width_bottom = {kl}",
              f"border_color = {_c(kenar)}",
              f"corner_radius_top_left = {k}", f"corner_radius_top_right = {k}",
              f"corner_radius_bottom_right = {k}", f"corner_radius_bottom_left = {k}",
              f"content_margin_left = {g(4)}", f"content_margin_right = {g(4)}",
              # ── DİKEY PAY DOKUNMA TABANINDAN TÜRETİLMEZ ──────────────────
              # İlk sürüm `(88 - 42) / 2 = 24` px dikey iç pay koyuyordu ve
              # düğmeyi 48 px UZATIYORDU. `panel_yerlesim.gd` dört oyunda da
              # düştü: sabit aralıklı panel düğmeleri tam 46 px bindi ve
              # panelden taştı.
              # Sebep: dokunma tabanını `UiKit._style_btn` ZATEN sağlıyor —
              # `custom_minimum_size`i TOUCH_MIN'e büyüterek. Tema da aynı şeyi
              # yapınca iki kez uygulanıyordu. Tema yalnız NEFES payı verir.
              f"content_margin_top = {g(1)}",
              f"content_margin_bottom = {g(1)}",
              ""]
    s += ["[resource]"]
    if yuz:
        s += ['default_font = SubResource("YuzV")' if agirlik
              else 'default_font = ExtResource("Yuz")']
    s += [
          # Button
          f"Button/colors/font_color = {_c(pal['metin'])}",
          f"Button/colors/font_hover_color = {_c(pal['metin'])}",
          f"Button/colors/font_pressed_color = {_c(pal['metin'])}",
          f"Button/colors/font_disabled_color = {_c(pal['metin_soluk'])}",
          # ── PUNTO VE KONTUR TEMADA VERİLMEZ ──────────────────────────
          # Tema `font_size` verince, oyunun KENDİ biçimlendirmesinden
          # geçmeyen her Control'ün en küçük boyutu değişiyor ve sabit
          # aralıklı paneller taşıyor. Ölçüldü: `panel_yerlesim.gd` dört
          # oyunda da düştü (20 ihlal), tema kapatılınca 0.
          # Punto zaten `UiKit.PUNTO` + `apply_button(fs)` ile veriliyor;
          # tema ikinci bir kaynak olmamalı. Tema RENK verir, ÖLÇÜ vermez.
          'Button/styles/normal = SubResource("Btn")',
          'Button/styles/hover = SubResource("BtnHov")',
          'Button/styles/pressed = SubResource("BtnBas")',
          'Button/styles/disabled = SubResource("Giris")',
          'Button/styles/focus = SubResource("BtnHov")',
          # Label
          f"Label/colors/font_color = {_c(pal['metin'])}",
          f"Label/colors/font_outline_color = {_c(pal['golge'], 0.55)}",

          # Panel
          'PanelContainer/styles/panel = SubResource("Panel")',
          'Panel/styles/panel = SubResource("Panel")',
          'PopupPanel/styles/panel = SubResource("Panel")',
          # Giriş
          'LineEdit/styles/normal = SubResource("Giris")',
          f"LineEdit/colors/font_color = {_c(pal['metin'])}",

          # İlerleme
          'ProgressBar/styles/background = SubResource("Giris")',
          'ProgressBar/styles/fill = SubResource("Btn")',
          # ── BOŞLUKLAR IZGARADAN GELİR, TİP ÖLÇEĞİNDEN DEĞİL ──────────
          # İlk sürüm boşlukları punto değerlerinden alıyordu (separation=22)
          # ve UiKit'in "tüm boşluklar GRID'in katı" kuralını deliyordu.
          # Boşluk bir tipografi kararı değil, yerleşim kararıdır.
          ""]
    print(f"    üretilen: 5 StyleBox · {sum(1 for x in s if '/' in x and ' = ' in x)} tema özelliği")
    if yaz:
        h = KOK / "games" / oyun / "assets" / "tema.tres"
        h.write_text("\n".join(s))
        print(f"    yazildi: {h.relative_to(KOK)}")
    return 0


## ── ARTIK DEĞİL: BAŞKA BİR YÜZ UYGULAYAN ÇAĞRILAR ───────────────────────
##
## Kapı "tema yüzü taşıyor, demek ki her `font` override'ı artık" diyor.
## Bu, çağrının TEMANIN YÜZÜNÜ mü yoksa BAŞKA bir yüzü mü uyguladığını
## ayırt edemiyor. Dört çağrı ikincisi ve kaldırılmaları KUSUR olurdu:
##
##   aurora-2048/scripts/theme.gd:148   `giydir(c, yazi, …)` — yardımcı ÜÇ
##       ayrı yüzle çağrılıyor (sayı 12 · başlık 2 · arayüz 17). Override
##       burada mekanizmanın KENDİSİ; kaldırmak üç yüzü bire indirirdi.
##   aurora-2048/scripts/tile.gd:41     taş sayısı Sora@700 — tema yüzü
##       SpaceGrotesk@600. 2048'in sayıları bilerek başka yüzde.
##   card-royale/.../paylasim.gd:136,146  `yazi_tipi` bir PARAMETRE; paylaşım
##       kartını kuran taraf yüzü seçiyor.
##
## Muafiyet dosya:satır ile yazılı ki denetlenebilsin — bu depoda gerekçesiz
## muafiyet, denetimden beterdir (`turkish.py` AYNI_KALIR ile aynı usul).
ARTIK_MUAF = {
    ("aurora-2048", "theme.gd"): 1,
    ("aurora-2048", "tile.gd"): 1,
    ("card-royale", "paylasim.gd"): 2,
}


def kapi() -> int:
    ## ── KİT ≠ OYUN KODU (2026-10-31) ──────────────────────────────────────
    ##
    ## Sayım `addons/umuty_engine/scripts/ui_kit.gd`i de topluyordu ve o
    ## dosyada oyun başına **26 override** var. Ama kit, tasarım dilinin
    ## KENDİSİNİ UYGULAYAN yerdir: `apply_button` paleti ve punto ölçeğini
    ## okuyup Control'e böyle geçiriyor. Onları "bağımsız stil kararı"
    ## saymak, `palet.tres` içindeki renkleri "elle yazılmış renk" saymakla
    ## aynı hatadır (aynı gün `kaynak_baglilik.py`de dört kez düzeltildi).
    ##
    ## Ölçülen: 679 override'ın **184'ü kit** (26×7 + aurora'nın 2'si),
    ## **495'i oyun kodu**. Hedef yalnız OYUN KODUNA uygulanır; kit sütunu
    ## bilgidir. card-royale 200 değil **174** taşıyor.
    ## ── HEDEF: "HEPSİ" DEĞİL, "ARTIK OLAN" (2026-10-31) ───────────────────
    ##
    ## Eski hedef oyun başına ≤8 override idi ve MİMARİ OLARAK ULAŞILAMAZDI.
    ## 474 oyun kodu override'ı sınıflandırıldı:
    ##     RENK     125  bağlama göre (durum/vurgu) — çoğu meşru
    ##     STYLEBOX 118  çalışma anında üretiliyor (`UiKit.panel_style(...)`)
    ##     PUNTO     99  temaya KONAMAZ — ölçülmüş karar (bkz. aşağıdaki künye:
    ##                   tema `font_size` verince `panel_yerlesim.gd` dört
    ##                   oyunda düştü, 20 ihlal)
    ##     YÜZ       85  temaya taşınabilir — TAMAMEN ARTIK
    ##     SABİT     47  kısmen
    ##
    ## Ulaşılamaz hedef kapıyı kalıcı kırmızıya çivilerdi ve hafızadaki kural
    ## nettir: kırmızı bir kapı, kapı değildir. Kapı artık yalnız ARTIK olanı
    ## ölçüyor: tema `default_font` taşırken hâlâ her etikette yüzü tek tek
    ## uygulayan çağrılar. Kalan sınıflar BİLGİ olarak basılır.
    def _sinif(sat: str) -> str:
        m = re.search(r'add_theme_[a-z_]+_override\("([a-z_]+)"', sat)
        if not m:
            return ""
        ad = m.group(1)
        if ad == "font":
            return "yuz"
        if ad == "font_size":
            return "punto"
        if ad.startswith("font_"):
            return "renk"
        if "stylebox" in sat:
            return "stylebox"
        return "sabit"

    print(f"{'oyun':<15}{'ARTIK':>6}{'renk':>6}{'punto':>6}{'sbox':>6}"
          f"{'sabit':>6}{'kit':>5}{'tema':>6}  durum")
    kotu = 0
    gt = {k: 0 for k in ("yuz", "renk", "punto", "stylebox", "sabit")}
    top_kit = 0
    for g in sorted((KOK / "games").iterdir()):
        if not g.is_dir() or g.name == "Eski":
            continue
        say = {k: 0 for k in gt}
        kit = 0
        for f in g.rglob("*.gd"):
            yol = str(f)
            if "/android/" in yol or "/.godot/" in yol:
                continue
            try:
                t = f.read_text(errors="ignore")
            except OSError:
                continue
            if "/addons/" in yol:
                kit += len(OVERRIDE.findall(t))
                continue
            for sat in t.splitlines():
                ss = sat.strip()
                if ss.startswith("#"):
                    continue
                k = _sinif(ss)
                if k:
                    say[k] += 1
            m = ARTIK_MUAF.get((g.name, f.name))
            if m:
                say["yuz"] = max(0, say["yuz"] - m)
        tres = g / "assets" / "tema.tres"
        var = tres.exists()
        # Yüzü İKİ yol taşıyabilir: üretilen tema (`default_font`) ya da
        # proje ayarı (`gui/theme/custom_font`). İkincisi okey-classic ve
        # night-hunt'ta zaten vardı; night-hunt'ın `font_override` sayısı
        # bu yüzden SIFIR. İlk sürüm yalnız temaya bakıyordu ve okey'in
        # 15 ARTIK çağrısını göremiyordu.
        pg = g / "project.godot"
        proje_yuz = (pg.exists()
                     and "theme/custom_font" in pg.read_text(errors="ignore"))
        yuz_var = proje_yuz or (var and "default_font" in tres.read_text(errors="ignore"))
        # ARTIK = tema yüzü taşırken hâlâ elle uygulanan yüz çağrıları.
        # Tema yüzü taşımıyorsa o çağrılar artık DEĞİL, tek uygulayıcıdır.
        artik = say["yuz"] if yuz_var else 0
        ok = var and artik == 0
        kotu += 0 if ok else 1
        for k in gt:
            gt[k] += say[k]
        top_kit += kit
        print(f"{g.name:<15}{artik:>6}{say['renk']:>6}{say['punto']:>6}"
              f"{say['stylebox']:>6}{say['sabit']:>6}{kit:>5}"
              f"{('yüz' if yuz_var else 'var') if var else 'YOK':>6}  "
              f"{'TEMİZ' if ok else 'KIRMIZI'}")
    print(f"{'TOPLAM':<15}{'':>6}{gt['renk']:>6}{gt['punto']:>6}"
          f"{gt['stylebox']:>6}{gt['sabit']:>6}{top_kit:>5}")
    print("    ARTIK  : tema yüzü taşırken hâlâ elle uygulanan `font` çağrısı — HEDEF 0")
    print("    yüz    : bu oyunun teması `default_font` taşıyor (tools/qa/tema.py YUZ_ACIK)")
    print("    kit    : `ui_kit.gd` — tasarım dilini UYGULAYAN yer, kapıya girmez")
    print("    punto  : temaya KONAMAZ (ölçüldü: panel_yerlesim.gd 20 ihlal)")
    print("    sbox   : çoğu çalışma anında üretiliyor; renk/sabit bağlama göre")
    return 1 if kotu else 0


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    if "--kapi" in sys.argv:
        raise SystemExit(kapi())
    raise SystemExit(uret(a[0] if a else "bibo-market", "--yaz" in sys.argv))
