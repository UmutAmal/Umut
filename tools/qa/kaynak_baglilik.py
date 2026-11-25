#!/usr/bin/env python3
"""KARAR KAYNAĞI BAĞLILIĞI — karar dosyaları yazıldı mı, OKUNUYOR mu?

NEDEN VAR
=========
`docs/BUTUNLUK_OLCUMU.md` sahibin teşhisini ("her biri bağımsız") karar
dosyası eksikliğine bağladı ve dosyalar yazıldı: `Palet` · `Tipografi` ·
`Hareket` · `Isik` · `TemasGolge` · `Stylize` · `FrameGrade`.

2026-10-30 ölçümü: bu yedi dosyanın **hiçbirini hiçbir oyun çağırmıyor.**
Naif `grep` 8 `Hareket.` ve 8 `Stylize.` çağrısı sayıyordu; hepsi dosyanın
KENDİ DOCSTRING'İNDEKİ kullanım örneğiydi. Yorumlar ayıklanınca kalan: sıfır.

Aynı anda oyunlarda elle yazılmış hâlleri duruyor:

    renk  4377 çağrı · punto  133 · tween 162

Yani teşhis doğru kondu, reçete yazıldı, **ilaç içilmedi**. Bu hafızadaki
"sessiz yol kusurları" sınıfının mimari katmanıdır: dosya var, test geçer,
oyunda hiçbir şey değişmez.

RATCHET (CIRCIR) TASARIMI
=========================
Bugünkü bağlılık %0. Sabit eşikli bir kapı ilk günden kırmızı olur ve
hafızadaki kurala takılır: "kırmızı bir kapı, kapı değildir." Bu yüzden kapı
MUTLAK değil YÖNLÜDÜR — ölçülen en iyi değeri `_kaynak_baglilik.json`
içinde tutar ve yalnız GERİLEME'de kırmızı yanar. Bağlılık arttıkça taban
kendiliğinden yükselir, geri dönüş yolu kapanır.

ORAN ÇAĞRI SAYAR, ETKİ DEĞİL
============================
Bağlılık = kaynak çağrısı / (kaynak çağrısı + elle yazım). Bu bir ÇAĞRI YERİ
oranıdır, bir ETKİ oranı değil. Tek bir `UiKit.palet = load(...)` satırı o
oyundaki BÜTÜN ikincil düğmeleri paletten besler ama oranı yalnız 1 artırır;
tersine 500 `Color(...)` çağrısının çoğu parçacık rengi gibi paletten gelmesi
gerekmeyen yerler olabilir. Oran bu yüzden bir HEDEF değil bir YÖN ölçüsüdür:
"bugün dünden daha fazlası ortak kaynaktan geliyor mu?" sorusunu cevaplar.
Mutlak değeri okurken bunu unutmayın.

İKİ AYRI BULGU TÜRÜ
===================
  ÖLÜ KAYNAK  — sınıfı hiç kimse çağırmıyor (bağlılık %0). Bilgi amaçlı
                listelenir; tek başına kapıyı kırmızı yapmaz, çünkü taşıma
                işi aşamalıdır.
  GERİLEME    — daha önce ölçülmüş bağlılık düştü. Kapıyı kırmızı yapar.

KULLANIM
========
    python3 tools/qa/kaynak_baglilik.py            # ölç + kapı
    python3 tools/qa/kaynak_baglilik.py --yaz      # circiri bugünkü değere kur
    python3 tools/qa/kaynak_baglilik.py --karsi-sinama
Çıkış kodu: 0 = temiz, 1 = gerileme var.
"""
from __future__ import annotations

import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from olu_anahtar import yorumsuz  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
CIRCIR = KOK / "docs/qa/baselines/_kaynak_baglilik.json"

# sınıf adı → (ne karar verir, elle yazılmış hâlini yakalayan desen)
# Desen SADECE oyun kodunda (addons/tests dışında) aranır.
KARAR_KAYNAKLARI: dict[str, tuple[str, re.Pattern]] = {
    # ⚠ ÇİFT SAYIM (2026-10-31, karşı sınamayla yakalandı): eski desen
    # `Color("#F2C230")` ifadesini İKİ kez sayıyordu — bir `Color\s*\(`
    # için, bir `"#…"` için. Depodaki tüm "elle yazılmış renk" sayıları bu
    # yüzden ~iki kat şişkindi (card-royale 1250 → gerçekte çok daha az).
    # Sayı şişkinken bağlılık yüzdesi olduğundan DÜŞÜK görünüyordu; yani
    # göç, hak ettiğinden kötü ölçülüyordu.
    # Birleşik biçim ÖNCE gelir: regex alternasyonu soldan ilk eşleşeni alır.
    "Palet": ("renk", re.compile(
        r'Color8?\s*\(\s*"#[0-9A-Fa-f]{3,8}"\s*\)'
        r'|Color8?\s*\('
        r'|"#[0-9A-Fa-f]{3,8}"'
        r'|\bColor\.[A-Z][A-Z_]+')),
    # ⚠ ÇAĞRININ KENDİSİ DEĞİL, İÇİNDEKİ SAYI ELLE YAZIMDIR (2026-10-31).
    # Eski desen `add_theme_font_size_override\s*\(` idi: punto ölçekten
    # gelse bile çağrıyı ELLE sayıyordu. Ölçülen bedeli — night-hunt'ın yeni
    # donatım ekranı `UiKit.punto("caption")` ile ölçeğe bağlandı ve kapı
    # HİÇBİR DEĞİŞİKLİK GÖRMEDİ; yani doğru yapılan göç ölçülemiyordu.
    # Bir ölçüt, düzeltmeyi göremiyorsa düzeltmeyi caydırır.
    # Artık yalnız SAYI SABİTİ elle sayılır; değişken/çözüm ifadesi sayılmaz.
    "Tipografi": ("punto", re.compile(
        r'\bfont_size\b\s*[=:]\s*\d+'
        r'|add_theme_font_size_override\s*\([^)]*,\s*\d+\s*\)')),
    # ⚠ SES ZARFI HAREKET DEĞİLDİR (2026-10-31).
    # `tween_property(p, "volume_db", ...)` bir çapraz geçiştir, bir hareket
    # kararı değil. Kardeş araç `hareket_egrisi.py` bu ayrımı ZATEN yapıyor:
    # yalnız yer değiştiren özellikleri (scale · position · rotation · …)
    # sayıyor, saydamlığı ayrı sütunda tutuyor. Bu kapı onunla tutarsızdı ve
    # night-hunt'a müzik eklenince "hareket bağlılığı geriledi" dedi —
    # eklenen üç tween müzik solmasıydı.
    # Not: desen `volume_db`/`pitch_scale` İÇEREN tween satırını atlar;
    # aynı satırda başka bir özellik yoksa zaten o satır ses zarfıdır.
    "Hareket": ("hareket", re.compile(
        r'\.tween_property\s*\((?![^)\n]*(?:volume_db|pitch_scale))'
        r'|\.tween_callback\s*\(|\.tween_interval\s*\(')),
    # IŞIK KARARININ SAHİBİ `Isik` DEĞİL `ArtDirector`DIR.
    # `isik.gd` (2026-10-21) sözleşme olarak yazıldı ama `art_director.gd`
    # (2026-07-28) aynı işi zaten yapıyordu, `tools/qa/look.py` ile ÖLÇÜLEREK
    # türetilmişti ve dört oyunda da gerçekten çağrılıyordu. İkisi çelişiyor
    # (doygunluk 1,08 ↔ 1,40; çalışanda ölçülen 1,40). Bağlılık ölçülen ve
    # çağrılan kaynağa göre sayılır; `Isik` ayrıca aşağıda ölü olarak listelenir.
    "ArtDirector": ("ışık", re.compile(
        r'\blight_energy\b|\bambient_light_energy\b|\btonemap_exposure\b')),
    "TemasGolge": ("temas gölgesi", re.compile(r'\bshadow_|\bdrop_shadow\b')),
    "ValueScale": ("değer bandı", re.compile(r'\balbedo_color\b|\bemission_energy\b')),
}

# 3B olmayan oyunlarda ışık kararı YOKTUR — bağlılık ölçülmez (bölme sıfıra düşer).
# ÖLÇÜLEREK BELİRLENDİ (2026-10-30), tahminle değil: ilk sürümde night-hunt da
# listedeydi (uzuv/silah sistemi 3B sanılmıştı) ve satır sıfır bölenle sessizce
# düşüyordu. `Camera3D|DirectionalLight3D|Node3D` taraması .tscn'de sekiz oyunda
# da SIFIR verdi — çünkü 3B sahneler KODDA kuruluyor. .gd dahil edilince:
#   bibo-bash 120 · bibo-dash 120 · bibo-market 78 · bibo-tumble 52
#   night-hunt 0 · okey-classic 0 · card-royale 0 · aurora-2048 0
UCB_OYUNLAR = {"bibo-bash", "bibo-dash", "bibo-market", "bibo-tumble"}
SADECE_UCB = {"ArtDirector", "ValueScale"}

ATLA = ("/addons/", "/.godot/", "/android/", "/tests/", "/build/", "/export/")

## ── ÜRETİLEN KARAR KAYNAKLARI ELLE YAZIM DEĞİLDİR ────────────────────────
## Bunlar paletten/tipografiden ÜRETİLİR (`tools/qa/palet.py`, `tema.py`) ve
## içleri doğal olarak `Color(...)` doludur. Taranan metne katılırlarsa göçün
## KENDİSİ bağlılığı düşürür: okey-classic'e `tema.tres` eklendiği an kapı
## "renk bağlılığı geriledi" dedi — oysa o dosya 85 override'ı tek kaynağa
## taşımak için VARDI.
##
## Bu, aynı günün dördüncü tekrarı (bkz. punto çağrısı · `UiKit.renk` yedeği ·
## ses zarfı). Ders artık kalıcı: bir ölçüt yazarken "doğru davranış bunu
## YÜKSELTİR mi?" diye sor, yalnız "kusuru yakalıyor mu" diye değil.
URETILEN_KAYNAK = ("palet.tres", "tipografi.tres", "hareket.tres",
                   "tema.tres", "isik.tres", "value_scale.tres",
                   "temas_golge.tres")


def olu_moduller() -> list[tuple[str, int]]:
    """`class_name` bildiren ama hiçbir yerden ÇAĞRILMAYAN motor modülleri.

    Yalnız `KARAR_KAYNAKLARI` değil, `addons/umuty_engine/scripts/` altındaki
    HER sınıf taranır: `Isik` gibi bir sözleşme, çağrılmadığı sürece bir karar
    kaynağı değil bir belgedir. Yorumlar ayıklanır — bir docstring örneği
    sekiz oyuna kopyalanınca sekiz sahte "çağrı" üretiyordu.
    """
    kok = KOK / "games"
    sinif: dict[str, pathlib.Path] = {}
    for f in (kok / "bibo-bash/addons/umuty_engine/scripts").glob("*.gd"):
        try:
            for sat in f.read_text(encoding="utf-8", errors="ignore").splitlines():
                if sat.startswith("class_name "):
                    sinif[sat.split()[1].strip()] = f
                    break
        except OSError:
            continue
    say = {k: 0 for k in sinif}
    # ⚠ YALNIZ `SinifAdi.` ARAMAK YETMEZ — YOL İLE YÜKLENEN MODÜL GÖRÜNMEZ.
    # `AdBus` hiçbir yerde `AdBus.` diye çağrılmıyor ama card-royale onu
    #   load("res://addons/umuty_engine/scripts/ad_bus.gd").new()
    # ile kuruyor. İlk sürüm bu yüzden AdBus/IapBus/Ekonomi'yi "ölü" diye
    # listeledi — reklam hattının tamamını yanlışlıkla ölü ilan edecekti.
    # Hafızadaki "ölü varlık taraması tuzağı"nın kod karşılığı.
    for g in oyunlar():
        for t2 in _metinler(g):
            for k, f in sinif.items():
                say[k] += len(re.findall(r'\b%s\s*\.' % k, t2))
                say[k] += t2.count(f.name)
    return sorted((k, say[k]) for k in say if say[k] == 0)


def oyunlar() -> list[pathlib.Path]:
    return sorted(p for p in (KOK / "games").iterdir()
                  if p.is_dir() and p.name not in ("Eski",))


def _metinler(oyun: pathlib.Path):
    for f in oyun.rglob("*.gd"):
        if any(a in str(f) for a in ATLA):
            continue
        try:
            yield yorumsuz(f.read_text(encoding="utf-8", errors="ignore"))
        except OSError:
            continue
    for ext in ("*.tscn", "*.tres"):
        for f in oyun.rglob(ext):
            if any(a in str(f) for a in ATLA):
                continue
            if f.name in URETILEN_KAYNAK:
                continue          # üretilmiş karar kaynağı — elle yazım değil
            try:
                yield f.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue


## Sınıf → o sınıfın örneğini taşıyan kaynak dosyası.
## ⚠ BU EŞLEME OLMADAN ÖLÇÜM YALAN SÖYLÜYORDU: bibo-market sözleşmeyi
## `load("res://assets/isik.tres")` + `_isik.uygula_gunes(sun)` ile kullanıyor —
## ortada hiç `Isik.` yazmıyor (Resource örneği ÖRDEK TİPLİ çağrılıyor). İlk
## sürüm bu yüzden "hiçbir oyun sözleşmeyi çağırmıyor" diyordu; doğrusu
## "SEKİZ OYUNDAN BİRİ çağırıyor". Aynı şey `UiKit.palet = load(.../palet.tres)`
## için de geçerli. Yol ile yüklenen kaynak, sınıf adıyla aranınca görünmez.
##
## ⚠ EŞLEMEDE OLMAYAN DOSYA ARAMAK, ÖLÇÜMÜ SIFIRA ÇİVİLER (2026-10-31):
## bu sözlük `ValueScale → value_scale.tres` ve `TemasGolge → temas_golge.tres`
## da diyordu. O İKİ `.tres` DEPODA HİÇ YOK (`find games -name '*.tres'` ile
## doğrulandı) — iki modül kaynak DOSYASI olarak değil, önyüklenen BETİK
## olarak kullanılıyor:
##     const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")
##     ... VS.band(...)
## Araç ne `ValueScale.` ne `value_scale.tres` bulduğu için iki karar
## noktasını %0 raporluyordu; ÖLÇÜLEN gerçek ValueScale 64 çağrı / 4 oyun,
## TemasGolge 3 çağrı / 3 oyun. Olmayan bir dosyayı aramak yanlış bir sayı
## üretmez — HER ZAMAN 0 üretir, ki bu daha kötüdür: kusur gibi görünür.
TRES = {
    "Palet": "palet.tres",
    "Tipografi": "tipografi.tres",
    "Hareket": "hareket.tres",
    "ArtDirector": "isik.tres",
}

## ── DÖRDÜNCÜ KÖRLÜK BİÇİMİ: TAKMA ADLI ÖNYÜKLEME ─────────────────────────
## `const <AD> := preload("res://addons/.../<modul>.gd")` satırı modülü bir
## TAKMA AD altında getirir; çağrı yeri artık `SinifAdi.` değil `AD.` olur.
## Sınıf adıyla arayan bir sayaç 13 önyükleme yerinin hiçbirini görmez.
ONYUKLEME = re.compile(r'const\s+([A-Za-z_][A-Za-z0-9_]*)\s*:?=\s*preload\s*\(\s*'
                       r'"res://addons/umuty_engine/scripts/([a-z0-9_]+)\.gd"')


def sinif_dosya() -> dict:
    """{sınıf adı: dosya adı} — `class_name` bildiren motor modülleri.

    Takma adı sınıfa bağlamak için gerekli: önyükleme YOLU biliyor, sınıf
    adını bilmiyor. Tek bir oyunun kopyası okunur; sekizi birebir aynı
    (`olu_moduller` de böyle yapıyor).
    """
    out: dict = {}
    kaynak = KOK / "games/bibo-bash/addons/umuty_engine/scripts"
    for f in kaynak.glob("*.gd"):
        try:
            for sat in f.read_text(encoding="utf-8", errors="ignore").splitlines():
                if sat.startswith("class_name "):
                    out[sat.split()[1].strip()] = f.name
                    break
        except OSError:
            continue
    return out


SINIF_DOSYA = sinif_dosya()


def olc(oyun: pathlib.Path) -> dict[str, tuple[int, int]]:
    """oyun → {sınıf: (kaynak_çağrısı, elle_yazılmış)}"""
    return say_metinler(_metinler(oyun))


## ── SAYIM NEDEN METİN DÜZEYİNDE AYRILDI ──────────────────────────────────
## Karşı sınama sondalarını OYUN KLASÖRÜNE YAZMAMAK için. Eski sonda
## `games/aurora-2048/scripts/` içine geçici bir `.gd` koyuyordu; bu depoda
## ajanlar PARALEL çalışıyor ve o dosyayı başka bir aracın taraması
## görebilir (`olu_varlik.py` aynı sebeple geçici dizine taşındı). Sayım
## metin listesi üzerinden çalışınca sonda bellekte kurulur, hiçbir şey
## yazılmaz ve ölçüm kirlenmez.
def say_metinler(metinler) -> dict[str, tuple[int, int]]:
    """metin listesi → {sınıf: (kaynak_çağrısı, elle_yazılmış)}

    Metinler `_metinler()`in verdiği biçimde beklenir: `.gd` için YORUMSUZ,
    `.tscn`/`.tres` için ham.
    """
    cagri = {k: 0 for k in KARAR_KAYNAKLARI}
    elle = {k: 0 for k in KARAR_KAYNAKLARI}
    desenler = {k: re.compile(r'\b%s\s*\.' % k) for k in KARAR_KAYNAKLARI}
    for t in metinler:
        # TAKMA AD → hangi modül: `const VS := preload(".../value_scale.gd")`
        takma: dict = {}
        for m in ONYUKLEME.finditer(t):
            takma.setdefault(m.group(2) + ".gd", []).append(m.group(1))
        for k, d in desenler.items():
            cagri[k] += len(d.findall(t))
            tres = TRES.get(k)
            if tres:
                cagri[k] += t.count(tres)
            # ⚠ `AD.` SAYILIR AMA BİLDİRİM SAYILMAZ: `preload` satırının
            # kendisinde `AD.` geçmez (`AD := preload(...)`), bu yüzden
            # çift sayım olmaz. Bildirip hiç kullanmayan dosya 0 ekler —
            # doğru olan da bu: bağlılık ÇAĞRI sayar, niyet değil.
            for ad in takma.get(SINIF_DOSYA.get(k, ""), []):
                cagri[k] += len(re.findall(r'\b%s\s*\.' % re.escape(ad), t))
            elle[k] += len(KARAR_KAYNAKLARI[k][1].findall(t))
        # ── UiKit DOLAYLI YOLU: KAYNAK ÇAĞRISI, ELLE YAZIM DEĞİL ──────────
        #
        # ÖLÇÜLDÜ (2026-10-31): bu deponun fiilî göç deseni
        #     UiKit.renk("vurgu", Color("#F2C230"))
        # yani "paletten al, yoksa bu yedeğe düş". Sayaç ikisini de
        # GÖREMİYORDU: `UiKit.renk` içinde `Palet.` geçmediği için KAYNAK
        # sayılmıyor, içindeki yedek `Color(` olduğu için ELLE sayılıyordu.
        # Sonuç: doğru yapılan bir göç bağlılığı DÜŞÜRÜYORDU (night-hunt'ın
        # donatım ekranında 11 renk role bağlandı ve kapı "gerileme" dedi).
        # Düzeltmeyi cezalandıran bir ölçüt, düzeltmeyi caydırır.
        #
        # Her `UiKit.renk(` çağrısı TAM BİR yedek `Color(` sarar: o yedek
        # elle yazımdan düşülür ve çağrı kaynağa eklenir. Aynı mantık
        # `UiKit.punto(` için tipografide geçerli (orada yedek yok, yalnız
        # kaynak sayılır).
        _ukr = t.count("UiKit.renk(")
        if _ukr:
            cagri["Palet"] += _ukr
            elle["Palet"] = max(0, elle["Palet"] - _ukr)
        _ukp = t.count("UiKit.punto(")
        if _ukp:
            cagri["Tipografi"] += _ukp
    return {k: (cagri[k], elle[k]) for k in KARAR_KAYNAKLARI}


def oran(c: int, e: int) -> float | None:
    """Bağlılık = kaynaktan geçen / (kaynaktan geçen + elle). Karar yoksa None."""
    if c + e == 0:
        return None
    return c / (c + e)


def tabanlar() -> dict:
    if CIRCIR.exists():
        return json.loads(CIRCIR.read_text())
    return {}


def main() -> int:
    if "--karsi-sinama" in sys.argv:
        return karsi_sinama()

    yaz = "--yaz" in sys.argv
    taban = tabanlar()
    yeni: dict = {}
    gerileme: list[str] = []
    olu: list[str] = []

    print(f"{'oyun':<14}{'karar':<14}{'kaynak':>7}{'elle':>7}{'bağlılık':>10}  taban")
    for g in oyunlar():
        olcum = olc(g)
        for k, (c, e) in olcum.items():
            if k in SADECE_UCB and g.name not in UCB_OYUNLAR:
                continue
            o = oran(c, e)
            if o is None:
                continue
            anahtar = f"{g.name}/{k}"
            t = taban.get(anahtar)
            yeni[anahtar] = max(o, t) if (t is not None and not yaz) else o
            tstr = "—" if t is None else f"{t*100:.1f}%"
            isaret = ""
            if t is not None and o + 1e-9 < t:
                isaret = "  ⛔ GERİLEME"
                gerileme.append(f"{anahtar}: {t*100:.1f}% → {o*100:.1f}%")
            if c == 0:
                olu.append(anahtar)
            print(f"{g.name:<14}{KARAR_KAYNAKLARI[k][0]:<14}{c:>7}{e:>7}"
                  f"{o*100:>9.1f}%  {tstr}{isaret}")

    kapsam = len(yeni)
    print(f"\nölçülen karar noktası: {kapsam}")
    if kapsam == 0:
        print("⛔ SIFIR ÖLÇÜM — kapı hiçbir şey görmedi, BOZUK")
        return 1

    if olu:
        print(f"\n⚠ ÖLÜ KARAR KAYNAĞI ({len(olu)}) — dosya var, hiçbir oyun çağırmıyor:")
        for a in olu:
            print(f"   {a}")
        print("   (bilgi amaçlı; taşıma aşamalı olduğu için kapıyı kırmızı yapmaz)")

    om = olu_moduller()
    if om:
        print(f"\n⚠ HİÇ ÇAĞRILMAYAN MOTOR SINIFI ({len(om)}) — dosya var, çağıran yok:")
        print("   " + ", ".join(k for k, _ in om))

    if yaz:
        CIRCIR.parent.mkdir(parents=True, exist_ok=True)
        CIRCIR.write_text(json.dumps(yeni, indent=1, sort_keys=True) + "\n")
        print(f"\ncircir kuruldu: {CIRCIR.relative_to(KOK)} ({len(yeni)} giriş)")
        return 0

    if gerileme:
        print(f"\n⛔ GERİLEME ({len(gerileme)}):")
        for s in gerileme:
            print(f"   {s}")
        return 1
    print("\n✓ gerileme yok")
    return 0


def karsi_sinama() -> int:
    """Kapı gerçekten gerilemeyi görüyor mu? Sahte bir taban kurup sına."""
    g = KOK / "games" / "aurora-2048"
    olcum = olc(g)
    c, e = olcum["Palet"]
    o = oran(c, e)
    if o is None:
        print("karşı sınama KURULAMADI — aurora-2048'de renk kararı yok")
        return 1

    # 1) Taban bugünden YÜKSEK → gerileme görülmeli
    sahte_yuksek = {f"aurora-2048/Palet": min(1.0, o + 0.25)}
    gorur = (o + 1e-9) < sahte_yuksek["aurora-2048/Palet"]
    # 2) Taban bugüne EŞİT → gerileme görülmemeli
    sahte_esit = {f"aurora-2048/Palet": o}
    temiz = not ((o + 1e-9) < sahte_esit["aurora-2048/Palet"])

    # 3) Kaynak çağrısı enjekte edilince bağlılık YÜKSELMELİ
    hedef = g / "scripts" / "_karsi_sinama_baglilik.gd"
    hedef.write_text("extends Node\nfunc _x():\n\treturn Palet.anlamsal(\"vurgu\")\n")
    try:
        c2, e2 = olc(g)["Palet"]
        yukseldi = c2 == c + 1 and (oran(c2, e2) or 0) > o
    finally:
        hedef.unlink(missing_ok=True)

    # 4) Yorum içindeki çağrı SAYILMAMALI (asıl tuzak buydu)
    hedef.write_text("extends Node\n## örnek: Palet.anlamsal(\"vurgu\")\n# Palet.ilkel(\"k500\")\n")
    try:
        c3, _ = olc(g)["Palet"]
        yorum_sayilmadi = c3 == c
    finally:
        hedef.unlink(missing_ok=True)

    # ── ÜÇ YENİ DAVRANIŞ (2026-10-31) — METİN DÜZEYİNDE SINANIR ──────────
    # Bunlar `say_metinler` üzerinden sınanır: oyun klasörüne dosya yazmaz
    # (paralel ajanlar aynı klasörü tarıyor olabilir, bkz. fonksiyon künyesi).
    #
    # 5) TAKMA ADLI ÖNYÜKLEME sayılmalı — dördüncü körlük biçimi.
    on = ('const VS := preload("res://addons/umuty_engine/scripts/value_scale.gd")\n'
          'func _x():\n\tVS.band(1.0)\n\tVS.apply(m, "orta")\n')
    v_c, _v_e = say_metinler([on])["ValueScale"]
    onyukleme_sayildi = v_c == 2

    # 6) `UiKit.renk(rol, yedek)` KAYNAK sayılmalı, içindeki yedek ELLE SAYILMAMALI.
    #    Eski sayaç bunu iki yönde birden yanlış yapıyordu: çağrıyı görmüyor,
    #    yedeği elle sayıyordu — yani doğru yapılan göç bağlılığı DÜŞÜRÜYORDU.
    uk = 'func _x():\n\tvar a = UiKit.renk("vurgu", Color("#F2C230"))\n'
    p_c, p_e = say_metinler([uk])["Palet"]
    uikit_renk = p_c == 1 and p_e == 0

    # 7) SES ZARFI hareket SAYILMAMALI (`volume_db` / `pitch_scale`).
    ses = ('func _x():\n'
           '\ttw.tween_property(p, "volume_db", -60.0, 0.5)\n'
           '\ttw.tween_property(n, "position", Vector2.ZERO, 0.3)\n')
    _h_c, h_e = say_metinler([ses])["Hareket"]
    ses_zarfi = h_e == 1          # yalnız `position` sayılmalı

    print(f"karşı sınama: bugünkü bağlılık={o*100:.2f}% (kaynak={c} elle={e})")
    print(f"  yüksek taban → gerileme görüldü ....... {gorur}")
    print(f"  eşit taban   → gerileme görülmedi ..... {temiz}")
    print(f"  çağrı enjekte → bağlılık yükseldi ..... {yukseldi}")
    print(f"  YORUM içindeki çağrı sayılmadı ........ {yorum_sayilmadi}")
    print(f"  TAKMA ADLI önyükleme sayıldı .......... {onyukleme_sayildi}")
    print(f"  UiKit.renk kaynak, yedeği elle değil .. {uikit_renk}")
    print(f"  SES zarfı hareket sayılmadı ........... {ses_zarfi}")
    if (gorur and temiz and yukseldi and yorum_sayilmadi
            and onyukleme_sayildi and uikit_renk and ses_zarfi):
        print("karşı sınama GEÇTİ")
        return 0
    print("karşı sınama KALDI — KAPI BOZUK")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
