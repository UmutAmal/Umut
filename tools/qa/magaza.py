#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Umuty QA — MAĞAZA HAZIRLIK DENETİMİ.

`icerik.py` "kaç tane" der, `release_gate.py` "kod yayınlanabilir mi" der.
Bu araç üçüncü soruyu sorar: **mağaza sayfası hazır mı?**

Google Play ve App Store'un istediği şeyler kodda değil, `games/<oyun>/store/`
dizininde durur: ikon, öne çıkan görsel, ekran görüntüleri, beş dilde
listeleme metni. Bunların hiçbiri derlemeyi ya da testi düşürmez — yani
depodaki hiçbir yeşil, mağaza sayfasının eksik olduğunu göstermez.

## EN SİNSİ KUSUR: LİSTELEME ÜRÜNÜ YANLIŞ ANLATIYOR

Bu araç yazılırken bulunan şey tam olarak buydu. bibo-dash'in İngilizce
listelemesi şunu diyordu:

    "20 obstacles, 6 biomes"  ·  "⚡ 4 POWER-UPS"  ·  "🎭 6 RUNNERS"

Oysa oyunda 227 engel türü, 8 bölge, 12 güç ve 24 karakter var. Listeleme
yalan söylemiyordu — ESKİMİŞTİ. İçerik büyüdükçe kimse listelemeye dönmedi.

Bu, mağazada iki yönlü zarar verir: oyunu olduğundan küçük gösterir ve
"6 karakter" diye indiren oyuncu 24 bulunca listelemenin güvenilirliğini
sorgular. Bu yüzden araç, listelemedeki SAYILARI kataloğun gerçek
sayılarıyla karşılaştırır.

## ÖLÇÜLENLER

    ikon              512×512 PNG
    öne çıkan görsel  1024×500 PNG (Play zorunlu)
    ekran görüntüsü   en az 4 · en az 320 px · en çok 3840 px
    listeleme         5 dil · kısa açıklama ≤ 80 · uzun ≤ 4000 karakter
    listeleme sayıları  kataloğun gerisinde kalmamalı
    gizlilik          metin var mı, oyun içinde bağlantı var mı
    paket             uygulama kimliği, sürüm kodu, parola sızıntısı

## NE DEMEZ

"Mağazaya yüklenebilir" demez. İmza anahtarı, gizlilik politikası ADRESİ,
Apple Ekip Kimliği ve IARC yaş derecelendirmesi sahibinin işidir ve bu
araç onları göremez (bkz. `docs/RELEASE_RUNBOOK.md`).
"""

import json
import re
import struct
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
# ⚠ LİSTE İKİ OYUN EKSİKTİ (2026-11-19). payanda ve ilmek burada YOKTU,
# yani ikisinin mağaza hazırlığı HİÇ DENETLENMEDİ — ve payanda yayına hazır
# sayılıyordu. Ölçülmeyen oyun, hazır olduğu BİLİNMEYEN oyundur; eksik
# olduğu bile bilinmiyordu çünkü kapı onlar hakkında hiçbir şey demiyordu.
OYUNLAR = ["aurora-2048", "bibo-bash", "bibo-dash", "bibo-market",
           "bibo-tumble", "card-royale", "ilmek", "night-hunt",
           "okey-classic", "payanda", "sudoku-mozaik"]
DILLER = ["TR", "EN", "DE", "ES", "FR"]

## ── PLAY VE APP STORE ALAN SINIRLARI ─────────────────────────────────────
## 2026-11-08'de ölçüldü: bu araç BAŞLIĞI ve App Store alanlarını HİÇ
## denetlemiyordu. Sonuç: 40 listeleme hücresinin 36'sında Play başlığı,
## 40'ında App Store alt başlık/tanıtım/anahtar kelime YOKTU ve kapı
## "0 eksik · 0 uyarı" diyordu. Kapının yeşili, sorduğu soru kadardır.
BASLIK_SINIR = 30
ALT_BASLIK_SINIR = 30
TANITIM_SINIR = 170
ANAHTAR_SINIR = 100
KISA_SINIR = 80        # Play: kısa açıklama en çok 80 karakter
UZUN_SINIR = 4000      # Play: uzun açıklama en çok 4000 karakter
EKRAN_EN_AZ = 4        # önerilen pratik alt sınır (UYARI eşiği)
PLAY_EN_AZ = 2         # Play'in telefon için gerçek zorunlu alt sınırı (HATA eşiği)
EKRAN_MIN_PX = 320
EKRAN_MAKS_PX = 3840


def kare_ayrinti(yol: Path) -> float:
    """Karede NE KADAR İÇERİK var (kenar yoğunluğu 0..1).

    ── NEDEN BU KAPIDA DA VAR ────────────────────────────────────────────
    2026-10-15'te `magaza_kare.py` ile çekilen 32 karenin **14'ü açılış
    ekranıydı** (üç oyunun tamamı). Bu kapı hepsine "0 eksik · 0 uyarı"
    dedi — çünkü yalnız SAYIYI ve ÖLÇÜYÜ denetliyordu, karenin bir şey
    GÖSTERİP göstermediğini değil.

    Çekim aracına içerik denetimi eklendi, ama kapı da bilmeli: elle
    konan ya da başka bir yoldan gelen boş kare yine geçerdi. Aynı kuralın
    iki yerde olması gerekiyor çünkü iki ayrı yoldan boş kare girebiliyor.

    Eşik ölçümle kondu: açılış %1,27-1,44 · gerçek oynanış %10,79-20,11.
    """
    try:
        from PIL import Image, ImageFilter
    except ImportError:
        return 1.0          # PIL yoksa denetim YAPILMAZ, ama YANLIŞ da demez
    im = Image.open(yol).convert("L").resize((200, 200))
    h = im.filter(ImageFilter.FIND_EDGES).crop((2, 2, 198, 198)).histogram()
    return sum(h[18:]) / sum(h)


ASGARI_KARE_AYRINTI = 0.04

def png_boyut(p: Path):
    """PNG genişlik/yükseklik — üçüncü parti kütüphane yok."""
    try:
        d = p.open("rb").read(33)
        if d[:8] != b"\x89PNG\r\n\x1a\n":
            return None
        return struct.unpack(">II", d[16:24])
    except Exception:
        return None


def _oku(p: Path) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except Exception:
        return ""


## ── KATALOGDA OLMAK ≠ OYUNCUYA ULAŞMAK ───────────────────────────────────
##
## Bu denetim yıllardır TEK YÖNLÜ idi: listeleme katalogdan AZ söylüyorsa
## "eskimiş" diyordu. Fazla söylemesini hiç görmüyordu — oysa mağazayı ihlal
## eden yön odur ("Misleading claims", Play Geliştirici Politikası).
##
## 2026-11-08'de ölçüldü: bibo-bash'in beş dildeki metni **"80 arena, 1600
## görev"** diyor. `arenas.json` gerçekten 80 arena taşıyor, yani katalog
## ölçütü YEŞİL. Ama kampanya `main.gd`de arena 9'da kilitli
## (`clampi(..., 0, 9)`), yani oyuncunun ulaşabildiği **10 arena ve 200
## görev**. Metin, var olan ama OYNANAMAYAN içeriği reklam ediyordu.
##
## Ders: bir kapı "veri var mı" diye soruyorsa, "oyuncu ulaşabiliyor mu"
## sorusunu sormuş olmaz. Aşağıdaki tablo o farkı kapatır.
ULASILABILIR = {
    # (oyun, kategori) -> ulaşılabilir sayıyı hesaplayan işlev
    ("bibo-bash", "arena"): lambda: _bash_ulasilabilir()[0],
    ("bibo-bash", "görev"): lambda: _bash_ulasilabilir()[1],
}

## Metin, ulaşılabilirin bu katını aşarsa ABARTI sayılır. 1.2 pay bırakıldı:
## "yaklaşık 10" demek için 12 yazmak abartı değildir; 80 yazmak öyledir.
ABARTI_PAYI = 1.2


def _bash_ulasilabilir() -> tuple[int, int]:
    """bibo-bash'te oyuncunun ulaşabildiği (arena, görev) sayısı."""
    import json
    import re as _re
    kok = REPO / "games" / "bibo-bash"
    try:
        # ⚠ `[^,]+` KULLANMA: ilk argüman `int(SaveBus.get_value("bash_arena",
        # arena_index))` biçiminde ve İÇİNDE VİRGÜL var; dar kalıp eşleşmez,
        # kapak 0 okunur ve denetim sessizce yanlış sayı üretir (2026-11-08'de
        # "10 arena" yerine "1 arena" dedi). Açgözlü `.*` son iki argümana
        # kadar gider.
        m = _re.search(r'arena_index\s*=\s*clampi\(.*,\s*0\s*,\s*(\d+)\s*\)',
                       (kok / "scripts" / "main.gd").read_text(encoding="utf-8"))
        kapak = int(m.group(1)) if m else 0
        arenalar = json.loads((kok / "data/content/arenas.json").read_text(encoding="utf-8"))["arenas"]
        gorevler = json.loads((kok / "data/content/campaign_missions.json").read_text(encoding="utf-8"))["arenas"]
    except (OSError, ValueError, KeyError):
        return (0, 0)
    acik = arenalar[:kapak + 1]
    return (len(acik),
            sum(len(gorevler.get(str(a.get("id", "")), [])) for a in acik))


# ── LİSTELEME SAYISI ↔ KATALOG ─────────────────────────────────────────────
# Listelemede geçen "N <şey>" kalıpları hangi içerik kategorisine denk düşüyor.
# Beş dilde de aranıyor çünkü eskime her dilde ayrı ayrı oluyor.
## Kalıbın SAYI kısmını ayırıp yalnız İSİM kısmını bırakır.
_SAYI_ONEKI = re.compile(r"^\(\\d\+\)\\s\*")


def _iddia_sayilari(metin: str, kalip: str) -> list:
    """Metinde bir kategoriye ait sayı iddialarını toplar.

    NEDEN PENCEREYLE ARANIYOR: ilk sürüm sayıyı isme YAPIŞIK arıyordu
    (`(\d+)\s*tema`). Diller kelimeleri aynı sırada dizmez ve bu ölçüm üç
    ayrı yerde sessizce körleşti:

        "8 salonda 48 masa teması"   TR — araya iki kelime giriyor
        "48 table themes across 8 lounges"  EN — aynı
        "24 types d'ennemis"         FR — araya bir kelime ve kesme işareti

    Üçünde de sayı DOĞRUYDU ama araç hiçbir iddia görmedi ve "denetlendi"
    dedi. Ölçemediğini ölçmüş saymak, ölçmemekten daha kötüdür: metin
    eskidiğinde de aynı sessizlikle geçerdi.

    Şimdi isim aranır, ismin ÖNÜNDEKİ 30 karakterlik pencerede son sayı
    iddia sayılır. Pencere dar tutuldu: geniş pencere komşu cümlenin
    sayısını bu kategoriye yazardı.

    ── BAŞLIK SATIRLARI İDDİA DEĞİLDİR ───────────────────────────────────
    Markdown başlıkları alan SINIRINI taşıyor: "## Kısa açıklama (80
    karakter)", "## App Store — anahtar kelimeler (≤100)". Bunlar mağazaya
    gitmez, yazara nottur. 2026-11-08'de App Store alanları eklendiğinde
    `(≤100)` başlığı bir sonraki satırdaki "arena" kelimesiyle eşleşti ve
    araç "100 arena yazıyor" diye SAHTE bir abartı bildirdi. Başlıklar
    taramadan çıkarıldı — sınır sayısını iddia saymak, aracı kendi
    belgelendirmesine karşı çalıştırmaktır.
    """
    metin = "\n".join(l for l in metin.splitlines() if not l.lstrip().startswith("#"))
    isim = _SAYI_ONEKI.sub("", kalip)
    out = []
    for m in re.finditer(isim, metin, re.I):
        pencere = metin[max(0, m.start() - 30):m.start()]
        bulunan = re.findall(r"(\d+)", pencere)
        if bulunan:
            out.append(int(bulunan[-1]))
    return out


SAYI_ESLEME = {
    "bibo-dash": [
        (r"(\d+)\s*(?:street\s+)?(?:obstacles?|engel|Hindernisse?|obstáculos?|obstacles)",
         "engel türü"),
        (r"(\d+)\s*(?:biomes?|bölge|Biome|biomas?|biomes)", "bölge"),
        (r"(\d+)\s*(?:power-?ups?|güç|Power-?Ups?|potenciadores?|bonus)", "güç"),
        # ⚠ "koşucu" EKSİKTİ: Türkçe metin "24 koşucu" diyor, kalıpta yalnız
        # "karakter" vardı. Araç TR'de hiçbir iddia görmüyor ve "diller
        # çelişiyor" uyarısı veriyordu — oysa metinler aynıydı, kalıp eksikti.
        (r"(\d+)\s*(?:runners?|karakter|koşucu|Läufer|corredores?|coureurs?)",
         "karakter"),
    ],
    "bibo-tumble": [
        (r"(\d+)\s*(?:courses?|parkur|kurs|Parcours|parcours|Strecken?|recorridos?)", "parkur"),
        (r"(\d+)\s*(?:worlds?|dünya|Welten|mundos?|mondes?)", "dünya"),
    ],
    "night-hunt": [
        (r"(\d+)\s*(?:weapons?|silah|Waffen|armas?|armes?)", "silah"),
        (r"(\d+)\s*(?:maps?|harita|Karten|mapas?|cartes?)", "harita"),
        (r"(\d+)\s*(?:abilit(?:y|ies)|yetenek|Fähigkeiten|habilidades?|capacités?)",
         "yetenek"),
        (r"(\d+)\s*(?:enem(?:y|ies)|düşman|Gegner|enemigos?|ennemis?|enemigo)", "düşman türü"),
    ],
    "card-royale": [
        (r"(\d+)\s*(?:games?|oyun|Spiele|juegos?|jeux)", "kart oyunu"),
        (r"(\d+)\s*(?:themes?|tema|Themen|temas?|thèmes?)", "tema"),
        (r"(\d+)\s*(?:card\s+backs?|kart arkası|Kartenrücken|reversos?|dos de cartes?)",
         "kart arkası"),
    ],
    "okey-classic": [
        (r"(\d+)\s*(?:variants?|varyant|Varianten|variantes?)", "varyant"),
        (r"(\d+)\s*(?:tile\s+sets?|taş takımı|Steinsätze|juegos de fichas|jeux de tuiles)",
         "taş takımı"),
    ],
    "bibo-bash": [
        (r"(\d+)\s*(?:arenas?|arena|Arenen|arènes?)", "arena"),
        (r"(\d+)\s*(?:bosses|patron|Bosse|jefes?|boss)", "patron"),
        (r"(\d+)\s*(?:missions?|görev|Missionen|misiones?)", "görev"),
    ],
    "bibo-market": [
        (r"(\d+)\s*(?:chains?|zincir|Ketten|cadenas?|chaînes?)", "ürün zinciri"),
        (r"(\d+)\s*(?:chapters?|bölüm|Kapitel|capítulos?|chapitres?)", "hikâye bölümü"),
    ],
}


def icerik_sayilari():
    """`icerik.py`yi içe aktarmadan onun saydığı sayıları al.

    Ayrı süreç olarak çağrılıyor: `icerik.py` modül olarak içe aktarılmaya
    uygun yazılmamış ve onu değiştirmek bu aracın işi değil."""
    import subprocess
    r = subprocess.run([sys.executable, str(REPO / "tools/qa/icerik.py")],
                       capture_output=True, text=True)
    out = {}
    oyun = None
    for satir in r.stdout.splitlines():
        m = re.match(r"── ([\w-]+) ──", satir)
        if m:
            oyun = m.group(1)
            out[oyun] = {}
            continue
        if oyun:
            m2 = re.match(r"\s{2}(.+?)\s{2,}(\d+)\s+(\d+)\s+(\d+)%", satir)
            if m2:
                out[oyun][m2.group(1).strip()] = int(m2.group(2))
    return out


def denetle(oyun: str, sayilar: dict):
    kok = REPO / "games" / oyun
    st = kok / "store"
    hata, uyari, tamam = [], [], []

    # ── İKON ──────────────────────────────────────────────────────────────
    ikon = st / "icon-512.png"
    b = png_boyut(ikon) if ikon.exists() else None
    if b == (512, 512):
        tamam.append("ikon 512×512")
    elif b:
        hata.append("ikon %dx%d — 512×512 olmalı" % b)
    else:
        hata.append("ikon yok (store/icon-512.png)")

    # ── ÖNE ÇIKAN GÖRSEL ──────────────────────────────────────────────────
    fg = st / "feature-graphic.png"
    b = png_boyut(fg) if fg.exists() else None
    if b == (1024, 500):
        tamam.append("öne çıkan görsel 1024×500")
    elif b:
        hata.append("öne çıkan görsel %dx%d — 1024×500 olmalı" % b)
    else:
        hata.append("öne çıkan görsel yok (Play ZORUNLU)")

    # ── EKRAN GÖRÜNTÜLERİ ─────────────────────────────────────────────────
    # ── KARELER ARTIK `screenshots/<dil>/` ALTINDA ───────────────────────
    #
    # BULUNDU (2026-10-14, kapı bataryası): burada `screenshots/*.png`
    # KÖKÜ taranıyordu. Depo `store/screenshots/<dil>/` yapısına geçmişti
    # (bkz. KALAN_ISLER §1) ve kök boşaldığı için araç sekiz oyunun
    # sekizinde de "ekran görüntüsü 0 (en az 4)" diyordu — **8 eksik,
    # hepsi sahte.** `release_gate.py:1222` aynı yapıyı doğru tanıyor;
    # bu araca taşınmamıştı.
    #
    # Kural `release_gate` ile aynı: her dil klasörü kendi başına
    # değerlendirilir. Varsayılan dil (tr) pratik alt sınırı (4) tutmalı;
    # öteki diller Play'in sert alt sınırını (2) tutmalı.
    sdir = st / "screenshots"
    duz = sorted(sdir.glob("*.png")) if sdir.is_dir() else []
    diller = sorted(d for d in (sdir.iterdir() if sdir.is_dir() else [])
                    if d.is_dir() and not d.name.startswith("_"))
    sslar = list(duz)
    if diller:
        for d in diller:
            kare = sorted(d.glob("*.png"))
            sslar.extend(kare)
            # İÇERİK DENETİMİ — boş/açılış karesi sayılmaz (bkz. `kare_ayrinti`)
            for k in kare:
                a = kare_ayrinti(k)
                if a < ASGARI_KARE_AYRINTI:
                    hata.append(
                        "%s/%s — kare İÇERİKSİZ (ayrıntı %%%.2f < %%%.0f): "
                        "oyun yüklenmeden çekilmiş olabilir"
                        % (d.name, k.name, a * 100, ASGARI_KARE_AYRINTI * 100))
            # ── KÜNYE İLE KOD AYNI ŞEYİ SÖYLEMELİ (2026-10-31) ─────────────
            #
            # Dosya başı "ekran görüntüsü en az 4" diyordu; bu satır ise
            # Türkçe dışındaki her dile taban 2 veriyordu. Ölçüldü:
            #   tr: 4,4,4,7,4,4,4,7   en: 3,4,5,3,3,3,2,3
            # Yani 6/8 oyunun İngilizce klasörü kendi künyesinin eşiğinin
            # ALTINDAYKEN kapı "0 eksik" basıyordu. Kapının yanlış soru
            # sorması, kapı olmamasından beterdir: güven verir.
            #
            # ⚠ AMA HATA YAPMAK DA DOĞRU DEĞİL. Play'in gerçek kuralı
            # telefon için EN AZ 2 karedir ve eksik dilde VARSAYILAN DİLİN
            # kareleri gösterilir — yani 3 kare yayını BLOKLAMAZ, yalnız
            # listelemeyi zayıflatır. Kırmızı yanan bir kapı iki haftada
            # yok sayılır (hafıza: "kırmızı bir kapı, kapı değildir").
            # Bu yüzden: Play tabanının (2) altı HATA, künye tabanının (4)
            # altı UYARI, hiç klasörü olmayan dil BİLGİ.
            if len(kare) < PLAY_EN_AZ:
                hata.append("ekran görüntüsü %s/ %d (Play en az %d ister)"
                            % (d.name, len(kare), PLAY_EN_AZ))
            elif len(kare) < EKRAN_EN_AZ:
                uyari.append("ekran görüntüsü %s/ %d — önerilen en az %d "
                             "(yayını bloklamaz, listelemeyi zayıflatır)"
                             % (d.name, len(kare), EKRAN_EN_AZ))
            else:
                tamam.append("%d ekran görüntüsü (%s)" % (len(kare), d.name))
        if duz:
            hata.append("%d kare dil klasörü dışında — `screenshots/<dil>/` "
                        "altına taşı" % len(duz))
    elif len(sslar) < EKRAN_EN_AZ:
        hata.append("ekran görüntüsü %d (en az %d)" % (len(sslar), EKRAN_EN_AZ))
    else:
        tamam.append("%d ekran görüntüsü" % len(sslar))
    for s in sslar:
        bb = png_boyut(s)
        if not bb:
            hata.append("%s okunamadı" % s.name)
            continue
        if min(bb) < EKRAN_MIN_PX or max(bb) > EKRAN_MAKS_PX:
            hata.append("%s %dx%d — kenar %d-%d px arasında olmalı"
                        % (s.name, bb[0], bb[1], EKRAN_MIN_PX, EKRAN_MAKS_PX))

    # ── LİSTELEME METİNLERİ ───────────────────────────────────────────────
    for dil in DILLER:
        f = st / ("LISTING_%s.md" % dil)
        if not f.exists():
            hata.append("LISTING_%s.md yok" % dil)
            continue
        t = _oku(f)
        # BAŞLIK DİLE GÖRE DEĞİŞİYOR. İlk sürüm yalnız İngilizce ve
        # Türkçe başlığı arıyordu ve üç dilde "başlık bulunamadı" uyarısı
        # üretiyordu — kusur listelemede değil ARAÇTAYDI. Bir denetim
        # aracının kendi körlüğünü kusur diye raporlaması, gerçek kusurları
        # gürültüye gömer.
        # ⚠ AYNI KÖRLÜK İKİNCİ KEZ (2026-11-19). Yukarıdaki künye ilk
        # sürümün yalnız iki dili tanıdığını anlatıyor. Bu kez eksik olan
        # dil değil, aynı dilin İKİNCİ GEÇERLİ BİÇİMİydi: iki oyun
        # "Descripción BREVE" yazıyor — ki Google Play'in İspanyolca
        # konsolunda alanın GERÇEK adı budur; "corta" bir çeviri.
        # Çözüm metni araca uydurmak değil, aracın iki biçimi de tanıması:
        # kapı alanı BULMAKLA görevli, nasıl adlandırılacağını dikte
        # etmekle değil. Almanca ve Fransızca eşdeğerleri de eklendi,
        # aynı sınıf uyarı üçüncü kez çıkmasın.
        m = re.search(r"##\s*(?:Short description|Kısa açıklama"
                      r"|Kurzbeschreibung|Kurze Beschreibung"
                      r"|Descripci[óo]n (?:corta|breve)"
                      r"|Description (?:courte|br[èe]ve))[^\n]*\n+(.+)", t)
        if not m:
            uyari.append("LISTING_%s: kısa açıklama başlığı bulunamadı" % dil)
        elif len(m.group(1).strip()) > KISA_SINIR:
            hata.append("LISTING_%s: kısa açıklama %d karakter (en çok %d)"
                        % (dil, len(m.group(1).strip()), KISA_SINIR))
        if len(t) > UZUN_SINIR + 600:      # başlıklar + kısa açıklama payı
            uyari.append("LISTING_%s: metin uzun olabilir (%d karakter)" % (dil, len(t)))

    # ── LİSTELEME SAYILARI KATALOĞUN GERİSİNDE Mİ ─────────────────────────
    # En sinsi kusur: içerik büyür, listeleme eskir. Oyunu olduğundan
    # KÜÇÜK gösterir ve indirdikten sonra oyuncunun güvenini sarsar.
    # ── BAŞLIK VE APP STORE ALANLARI ──────────────────────────────────────
    for dil in DILLER:
        t = _oku(st / ("LISTING_%s.md" % dil))
        if not t:
            continue
        for ad, desen, sinir in (
            ("başlık", r'^##\s*(?:Uygulama adı|App name|App-Name|'
                       r'Nombre de la app|Nom de l\'app)[^\n]*\n+([^\n]+)', BASLIK_SINIR),
            ("App Store alt başlık", r'^##\s*App Store[^\n]*(?:alt başlık|subtitle|'
                                     r'Untertitel|subtítulo|sous-titre)[^\n]*\n+([^\n]+)',
             ALT_BASLIK_SINIR),
            ("App Store tanıtım", r'^##\s*App Store[^\n]*(?:tanıtım|promotional|'
                                  r'Werbetext|promocional|promotionnel)[^\n]*\n+([^\n]+)',
             TANITIM_SINIR),
            ("App Store anahtar", r'^##\s*App Store[^\n]*(?:anahtar|keywords|'
                                  r'Schlüsselwörter|palabras clave|mots-clés)[^\n]*\n+([^\n]+)',
             ANAHTAR_SINIR),
        ):
            m = re.search(desen, t, re.M)
            if not m:
                hata.append("LISTING_%s: `%s` alanı YOK — mağaza bu alanı ZORUNLU "
                            "tutuyor" % (dil, ad))
            elif len(m.group(1).strip()) > sinir:
                hata.append("LISTING_%s: `%s` %d karakter, sınır %d"
                            % (dil, ad, len(m.group(1).strip()), sinir))

    for kalip, kategori in SAYI_ESLEME.get(oyun, []):
        gercek = sayilar.get(oyun, {}).get(kategori)
        if gercek is None:
            continue
        sessiz, konusan = [], []
        for dil in DILLER:
            t = _oku(st / ("LISTING_%s.md" % dil))
            if not t:
                continue
            # ── EN BÜYÜK İDDİAYA BAK, HER SAYIYA DEĞİL ────────────────────
            # İlk sürüm metindeki HER eşleşmeyi ayrı ayrı denetliyordu ve
            # card-royale'de yanlış alarm verdi: listeleme başlıkta
            # "48 kart oyunu" diyor, sonra kategorilere ayırıyor
            # ("KLASİK SOLITAIRE (10 oyun)"). Araç o 10'u gördü ve
            # "eskimiş" dedi — oysa metin doğruydu.
            #
            # Bir listeleme toplamı parçalara ayırabilir; bu bir kusur
            # değil, iyi yazımdır. Eskime ölçütü metnin EN BÜYÜK iddiası
            # olmalı: en büyük sayı bile katalogun gerisindeyse metin
            # gerçekten eskimiştir.
            #
            # Yanlış ölçüme göre doğru metni "düzeltmek", içeriği bozmanın
            # en sessiz yoludur.
            sayilar_yazan = _iddia_sayilari(t, kalip)
            if not sayilar_yazan:
                sessiz.append(dil)
                continue
            konusan.append(dil)
            en_buyuk = max(sayilar_yazan)
            # ── REFERANS: KAPAK VARSA ULAŞILABİLİR, YOKSA KATALOG ─────────
            #
            # İlk denememde iki kural yan yana duruyordu ve BİRBİRİNİ
            # yalanlıyordu: "80 yazma, 10'a ulaşılıyor" (abartı) ile
            # "10 yazma, katalogda 80 var" (eskimiş) aynı metin için aynı
            # anda ateşliyordu. Hangi sayıyı yazarsanız yazın kırmızı —
            # yani kapı kullanılamaz.
            #
            # Doğru çözüm iki eşik değil, DOĞRU REFERANS: listeleme
            # oyuncunun ELİNE GEÇENİ anlatır. İçerik bir kapağın ardındaysa
            # ölçüt ulaşılabilir sayıdır; katalog sayısı bilgi olarak kalır.
            ulas_fn = ULASILABILIR.get((oyun, kategori))
            ulas = ulas_fn() if ulas_fn is not None else None
            olcut = ulas if (ulas is not None and ulas > 0) else gercek
            kaynak = ("oyuncunun ulaşabildiği" if olcut != gercek else "katalogda")
            if en_buyuk < olcut * 0.8:
                hata.append("LISTING_%s: en çok '%d %s' yazıyor, %s %d var — ESKİMİŞ"
                            % (dil, en_buyuk, kategori, kaynak, olcut))
            elif ulas is not None and ulas > 0 and en_buyuk > ulas * ABARTI_PAYI:
                hata.append(
                    "LISTING_%s: '%d %s' yazıyor ama oyuncu yalnız %d "
                    "tanesine ULAŞABİLİYOR (katalogda %d var, gerisi "
                    "kapalı) — ABARTILI İDDİA, Play 'yanıltıcı beyan' "
                    "sayar" % (dil, en_buyuk, kategori, ulas, gercek))

        # ── DİLLER BİRBİRİYLE ÇELİŞİYOR MU ────────────────────────────────
        # "Hiç sayı yazmayan" listeleme sessizce geçiyordu ve gerçek bir
        # kusuru sakladı: card-royale'in FR/ES metinleri "48 tema" derken
        # TR/EN/DE metinleri "6 masa teması" diyordu — tek salonun temasını
        # sayıyorlardı, katalogda 48 vardı. Kalıp "6 masa teması"na uymadığı
        # için araç üç dilde HİÇBİR ŞEY görmedi ve TEMİZ dedi.
        #
        # Tek bir dilin sustuğunu bilmek yetmez; ama BİR KISMI konuşup bir
        # kısmı susuyorsa metinler birbirini yalanlıyordur ve susanlar
        # okunmalıdır. Bu uyarı, ölçemediğini ölçüyormuş gibi yapmadan
        # bakılacak yeri gösterir.
        if konusan and sessiz:
            uyari.append("%s sayısı %s metninde geçiyor, %s metninde GEÇMİYOR — "
                         "dillerden biri eskimiş olabilir"
                         % (kategori, "/".join(konusan), "/".join(sessiz)))

    # ── GİZLİLİK: TEK KAYNAK ──────────────────────────────────────────────
    # 2026-08-12 denetiminde depoda SEKİZ ayrı ve çelişebilen gizlilik
    # belgesi bulunmuş; ikisi (aurora-2048 ve card-royale) 2026-08-22'de
    # hâlâ duruyordu ve kendi başlıklarında "GEÇERSİZ KOPYA" yazıyordu.
    #
    # Ölçüldüğünde kopyaların merkezî metinden gerçekten saptığı görüldü:
    # 35 ve 48 satıra karşı merkezî 138 satır. Kopyalar KVKK/GDPR hakları
    # ve çocuklar maddelerini TAŞIMIYORDU. Zayıf bir gizlilik metnini
    # güçlünün yanında tutmak hukuki bir yüktür — mağaza ya da düzenleyici
    # zayıf olanı okuyabilir.
    #
    # Karar: tek geçerli metin `docs/PRIVACY_POLICY.md`. Bu kontrol kararı
    # bir yoruma değil ARACA yazıyor, yoksa kopyalar yine türer.
    merkez = REPO / "docs/PRIVACY_POLICY.md"
    if not merkez.exists():
        hata.append("merkezî gizlilik metni yok (docs/PRIVACY_POLICY.md)")
    else:
        tamam.append("gizlilik metni (merkezî)")
    yerel = st / "PRIVACY.md"
    if yerel.exists():
        hata.append("oyuna özel PRIVACY.md var — tek kaynak docs/PRIVACY_POLICY.md; "
                    "kopya zamanla sapar ve çelişen iki metinle mağazaya çıkılır")
    kaynak = " ".join(_oku(p) for p in (kok / "scripts").rglob("*.gd"))
    if "GİZLİLİK" in kaynak.upper() or "PRIVACY" in kaynak.upper():
        tamam.append("oyun içi gizlilik bağlantısı")
    else:
        uyari.append("oyun içinde gizlilik bağlantısı yok (Play beklenen davranış)")

    # ── PAKET AYARLARI ────────────────────────────────────────────────────
    ep = _oku(kok / "export_presets.cfg")
    if ep:
        if not re.search(r'unique_name="[\w.]+\.[\w.]+"', ep):
            hata.append("export_presets: uygulama kimliği (unique_name) yok")
        if re.search(r'(keystore/\w*password)="[^"]+"', ep):
            hata.append("export_presets: PAROLA AÇIK YAZILMIŞ — depoya sızıyor")
        m = re.search(r'version/code=(\d+)', ep)
        if not m or int(m.group(1)) < 1:
            uyari.append("export_presets: sürüm kodu tanımsız")
    else:
        hata.append("export_presets.cfg yok")

    return hata, uyari, tamam


def main() -> int:
    sayilar = icerik_sayilari()
    top_h = top_u = 0
    print("MAĞAZA HAZIRLIK DENETİMİ")
    print("=" * 72)
    for oyun in OYUNLAR:
        if not (REPO / "games" / oyun).is_dir():
            continue
        h, u, t = denetle(oyun, sayilar)
        top_h += len(h)
        top_u += len(u)
        durum = "HAZIR" if not h else "%d EKSİK" % len(h)
        print("\n── %-14s %s" % (oyun, durum))
        for x in t:
            print("     ✓ %s" % x)
        for x in h:
            print("     ✗ %s" % x)
        for x in u:
            print("     ⚠ %s" % x)
    print("\n" + "=" * 72)
    print("[mağaza] %d eksik · %d uyarı" % (top_h, top_u))
    print("[mağaza] NOT: bu araç 'sayfa hazır mı' der, 'yüklenebilir mi' DEMEZ.")
    print("[mağaza]      İmza anahtarı, gizlilik ADRESİ, Apple Ekip Kimliği ve")
    print("[mağaza]      IARC derecelendirmesi sahibinin işi (bkz. RELEASE_RUNBOOK).")
    return 1 if top_h else 0


if __name__ == "__main__":
    raise SystemExit(main())
