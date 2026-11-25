#!/usr/bin/env python3
"""YAYIN KAPISI — on bir oyunu yayına çıkmadan önce denetler.

    python3 tools/qa/release_gate.py

NEDEN BU DOSYA VAR
──────────────────
Depoda iki yayın öncesi doğrulayıcı vardı (`scripts/validate_repo.py`,
`scripts/validate_mobile_exports.py`) ve **İKİSİ DE ÖLÜYDÜ**: `meme-dash-arena`,
`merge-shitpost-market`, `parkur-fail-simulator`, `chaos-street-arena` adlı
dört oyunu denetliyorlar — bu oyunlar depoda YOK. Biri dosya bulunamadı diye
çöküyor, öteki dördü için de "eksik" deyip çıkıyor. Yani "yayın öncesi denetim
var" kaydı vardı ama denetim gerçek ürünü hiç görmemişti.

Bu dosya onların yerine geçer ve 2026-08-12/13 güvenlik-hukuk denetiminde
BULUNAN GERÇEK KUSURLARI kalıcı denetime çevirir. Amaç aynı hataların sessizce
geri gelmesini engellemek: her denetim bir kez yaşanmış bir olaya dayanıyor.

Bu bir test değil, KAPIDIR: geçmeden yayına çıkılmaz.
"""
from __future__ import annotations

import csv
import json
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
OYUNLAR = ["card-royale", "aurora-2048", "bibo-dash", "bibo-tumble",
           "bibo-market", "bibo-bash", "okey-classic", "night-hunt",
           # DOKUZUNCU OYUN (2026-11-12). Listeye eklenmeyen oyun için kapı
           # hiçbir şey söylemez — ve "hiçbir şey söylemedi" ile "temiz" aynı
           # çıktıyı veremez (bu dosyanın `denetim_derleme` künyesindeki ders).
           "sudoku-mozaik",
           # ONUNCU OYUN (2026-11-12). Aynı künye, aynı ders.
           "payanda",
           # ON BİRİNCİ OYUN (2026-11-20). Aynı künye, aynı ders — ve bu
           # oturumda o dersin bedeli bir kez daha ölçüldü: `i18n.py`nin
           # hedef listesinde ilmek YOKTU ve kapı oyunu hiç açmadan
           # "PASS" basıyordu. Listeye eklenmeyen oyun için kapı hiçbir
           # şey söylemez; "hiçbir şey söylemedi" ile "temiz" aynı
           # çıktıyı VEREMEZ.
           "ilmek"]

# Kullanıcıya görünen metinde geçmemesi gereken markalar. Hepsi 2026-08-12'de
# `card-royale` kataloğunda GERÇEKTEN bulundu ve temizlendi.
MARKALAR = [
    "Pokémon", "Pokemon", "Yu-Gi-Oh", "YUGIOH", "Hearthstone", "Runeterra",
    "Magic: The", "Skip-Bo", "Phase 10", "Card Crawl", "Card Thief",
    "Meteorfall", "Pirates Outlaws", "Arcanium", "Slay the Spire",
]

# ── BÜYÜK/KÜÇÜK HARFE DUYARLI, TAM KELİME ARANANLAR ────────────────────────
#
# "UNO" yukarıdaki listede DEĞİL, çünkü orası büyük/küçük harf ayırmadan ve
# alt dize olarak arıyor — İspanyolca metinde "cada uno" (her biri), İtalyanca
# "uno" (bir) yanlış alarm üretiyor. Gerçekten yakalandı: bibo-bash İspanyolca
# listelemesinde "cada uno con su" satırı marka ihlali diye bildirildi.
#
# Mattel markası olarak "UNO" ürün adıdır ve metinde BÜYÜK HARFLE, tam kelime
# olarak geçer. Bu yüzden ayrı ve dar bir kuralla aranıyor: eşleşme kaybı
# yaşamadan yanlış alarm kesiliyor.
MARKALAR_TAM_KELIME = ["UNO"]

# ── TANIMLAYICI BİÇİMLERİ: BİTİŞİK YAZILANLAR ──────────────────────────────
#
# `MARKALAR` listesi markaları OKUNUR biçimde tutuyor ("Magic: The",
# "Skip-Bo", "Phase 10", "Card Crawl"). Bu, mağaza metnini denetlemek için
# doğru; ama KOD TANIMLAYICILARI boşluksuz yazılır:
#
#     scenes/Magic.tscn · scenes/SkipBo.tscn · scenes/Phase10.tscn
#     scripts/games/cardcrawl/ · scenes/Spire.tscn
#
# Yani araç "Magic: The Gathering" yazan bir satırı yakalıyor ama
# `Magic.tscn` dosyasını GÖRMÜYORDU. Bu dizgiler dışa aktarılan pakete
# giriyor ve bir marka şikâyetinde tam olarak "kasıtlı kopya" delili
# olarak gösterilir.
#
# Büyük/küçük harfe DUYARLI ve TAM SÖZCÜK aranıyor: "magic" sözcüğü bir
# yorumda geçebilir, `Magic` bir dosya adıdır. Dar arama, yanlış alarmı
# kesip gerçek riski yakalar.
MARKALAR_TANIMLAYICI = ["Magic", "SkipBo", "Phase10", "CardCrawl",
                        "CardThief", "Spire", "PokemonTcg", "YuGiOh",
                        "UnoLike", "Meteorfall", "Runeterra", "Arcanium"]

sorunlar: list[str] = []      # kod kusuru — düzeltilebilir, yayını engeller
sahip_isi: list[str] = []     # yalnız sahibinin doldurabileceği — yayını engeller
bilgi: list[str] = []         # iç tanımlayıcı — düşük risk, engellemez


## ── KAPSAM SAYACI — "GEÇTİ" KAÇ ŞEYE BAKTIĞINI SÖYLEMELİ ──────────────────
##
## Kapı "[kapı] tüm denetimler geçti · -> AÇIK" basıyordu ama HİÇBİR denetim
## kaç adaya baktığını bildirmiyordu. Onlarca denetim dosya/klasör yoksa
## sessizce `continue`/`return` ediyor; o durumda da çıktı AYNI. Bu, deponun
## dokuzuncu tuzağı (`docs/STUDYO_STANDARDI.md` §0.9) ve yayın kapısında
## görülebilecek en pahalı yeri.
_KAPSAM: dict[str, int] = {}
_SESSIZ: list[str] = []


def kapsam(ad: str, adet: int = 1) -> None:
    _KAPSAM[ad] = _KAPSAM.get(ad, 0) + adet


def hata(mesaj: str) -> None:
    sorunlar.append(mesaj)


def sahibine(mesaj: str) -> None:
    sahip_isi.append(mesaj)


def bilgilendir(mesaj: str) -> None:
    bilgi.append(mesaj)


def _ic_tanimlayici(dize: str) -> bool:
    """Bu dize ekrana çıkan metin mi, yoksa iç tanımlayıcı mı?

    İÇ TANIMLAYICI SAYILANLAR — ekranda görünmedikleri için marka denetiminin
    dışında tutulur (ama tümüyle susulmaz; "bilgi" başlığında listelenirler):
      · kaynak/kayıt yolları:  res://scenes/UnoLike.tscn, user://...
      · kayıt anahtarları:     meteorfall_wins, arcanium_wins
      · ses/sahne anahtarları: "meteorfall", "runeterra"
    Ölçüt: yol öneki, ya da boşluksuz ve tümü küçük harf/rakam/alt tire.

    NEDEN BU AYRIM SAVUNULABİLİR: marka ihlali, markanın TİCARETTE ürünü
    tanımlamak için kullanılmasıdır. Oyuncunun hiç görmediği bir sahne dosyası
    adı bunu yapmaz; mağaza incelemesi de PCK açıp dosya adı okumaz. Yine de
    sıfır risk değil, o yüzden rapordan tümüyle silinmiyorlar.
    """
    if dize.startswith("res://") or dize.startswith("user://"):
        return True
    return " " not in dize and dize == dize.lower() and re.fullmatch(r"[a-z0-9_\-\.]+", dize) is not None


def _marka_dizeleri(satir: str, terim: str,
                    tam_kelime: bool = False) -> tuple[bool, bool]:
    """(görünen dizede var mı, iç tanımlayıcıda var mı)

    ── `tam_kelime` NEDEN VAR (2026-08-29'da bulundu) ──────────────────────
    `MARKALAR_TAM_KELIME` listesi ve onu açıklayan yorum dosyada VARDI, ama
    eşleştirici hiçbir zaman farklı davranmıyordu: her terim için
    `terim.lower() in parca.lower()` yapılıyordu. Yani "UNO" markası,
    İspanyolca "uno" (= bir) kelimesinin GEÇTİĞİ her cümleyi yakalıyordu.
    Yayın kapısı bu yüzden iki sahte kusurla DURDU:

        "Cuatro huecos, en cada uno cabe una sola carta."   (card-royale)
        "…el doble si abriste con parejas."                 (okey-classic)

    İkisi de benim yazdığım İspanyolca çevirilerdi ve markayla ilgisi yoktu.
    Yorum düzeltmenin YAPILDIĞINI söylüyordu; kod yapmamıştı. Belgelenmiş
    ama uygulanmamış bir kural, hiç olmayandan daha tehlikelidir — okuyan
    kişi korunduğunu sanır.

    Mattel markası "UNO" metinde BÜYÜK HARFLE ve tam kelime olarak geçer;
    ölçüt budur.
    """
    if satir.lstrip().startswith("#"):
        return (False, False)
    gorunen = False
    icsel = False
    kalip = re.compile(r'(?<![A-Za-z0-9])%s(?![A-Za-z0-9])' % re.escape(terim))
    ## ⚠ AYNI KUSUR İKİNCİ KEZ (2026-11-08) — bu kez "Spire".
    ## Yukarıdaki künye `tam_kelime`nin NEDEN eklendiğini anlatıyor (marka
    ## "UNO", İspanyolca "uno" kelimesini yakalıyordu) ve `MARKALAR_TANIMLAYICI`
    ## listesinin yorumu da "büyük/küçük harfe DUYARLI ve TAM SÖZCÜK aranıyor"
    ## diyor — ama o liste çağrı yerinde `tam_kelime=False` ile geçiliyordu.
    ## Sonuç: Fransızca "res·spire·r" (nefes almak) markayı tetikledi ve
    ## yayın kapısı SAHTE BİR HUKUKİ KUSURLA durdu:
    ##     night-hunt/loc.gd:1641 "briser la vue — … et respirer"
    ##
    ## Tanımlayıcı markalar artık HEM tam sözcük HEM büyük-küçük duyarlı
    ## aranıyor — zaten künyelerinin söylediği buydu. `MARKALAR` (okunur
    ## biçim, "Slay the Spire" gibi çok sözcüklü) eskisi gibi gevşek kalır;
    ## orada alt dize eşleşmesi doğru davranıştır.
    ## Ders yine aynı: belgelenmiş ama uygulanmamış kural, hiç olmayandan
    ## tehlikelidir — okuyan korunduğunu sanır.
    ## ⚠ ÜÇÜNCÜ KEZ OLMASIN: `tam_kelime` bayrağı ÇAĞIRANA bırakılmıştı.
    ## `MARKALAR_TANIMLAYICI`yı iki kez ısıran kusur tam olarak buydu —
    ## kural listenin yorumunda yazılıydı, çağrı yerinde uygulanmıyordu.
    ## Artık kural VERİNİN YANINDA duruyor: `MARKALAR_TAM_KELIME` üyeliği
    ## bayrağı kendi açar. Parametre yalnız KARŞI TESTLER için override
    ## olarak kalıyor (bir terimi listede olmadan tam-kelime sınamak).
    tam_kelime = tam_kelime or terim in MARKALAR_TAM_KELIME
    tanimlayici = terim in MARKALAR_TANIMLAYICI
    for parca in re.findall(r'"([^"]*)"', satir):
        if tam_kelime or tanimlayici:
            if not kalip.search(parca):
                continue
        elif terim.lower() not in parca.lower():
            continue
        if _ic_tanimlayici(parca):
            icsel = True
        else:
            gorunen = True
    return (gorunen, icsel)


def denetim_imzalama_parolasi() -> None:
    """Keystore parolası dışa aktarım dosyasına yazılmış mı?

    OLAY: `docs/RELEASE_RUNBOOK.md` parolayı `export_presets.cfg` içine yazmayı
    ANA yöntem olarak öneriyordu; o dosya git tarafından İZLENİYOR ve depoda
    gerçek bir GitHub uzak adresi var. Kılavuz düzeltildi, ama asıl güvence
    burada: dolu bir parola alanı görülürse yayın DURDURULUR.
    Git geçmişine giren parola geri alınamaz.
    """
    for oyun in OYUNLAR:
        f = KOK / "games" / oyun / "export_presets.cfg"
        if not f.is_file():
            continue
        kapsam("imzalama_parolasi")
        for i, satir in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
            m = re.match(r'\s*keystore/(release_password|release_user|release)\s*=\s*"(.+)"', satir)
            if m and m.group(2).strip():
                hata(f"{oyun}/export_presets.cfg:{i} — imzalama bilgisi dosyaya yazılmış "
                     f"({m.group(1)}). Ortam değişkeni kullan (bkz. docs/RELEASE_RUNBOOK.md).")


def denetim_paket_iceriği() -> None:
    """Geliştirme klasörleri pakete giriyor mu?

    OLAY: `docs/` ve `store/` klasörleri proje kökünün içinde ve süzgeç boştu;
    259 ekran görüntüsü kaynak olarak içe aktarılmış ve pakete giriyordu
    (kaynak toplam ~84 MB). Oyuncu bunu indirme boyutu olarak ödüyordu.
    """
    for oyun in OYUNLAR:
        f = KOK / "games" / oyun / "export_presets.cfg"
        if not f.is_file():
            continue
        kapsam("paket_iceriği")
        metin = f.read_text(encoding="utf-8")
        if 'exclude_filter=""' in metin:
            hata(f"{oyun}/export_presets.cfg — `exclude_filter` boş; docs/store/tests "
                 f"pakete girer. Beklenen: \"tests/*,docs/*,store/*,*.md\"")



def denetim_lisans_metni_pakette() -> None:
    """Yazı tipi lisans metinleri PAKETE giriyor mu?

    OLAY (2026-08-13, ölçülerek bulundu): `assets/fonts/*/OFL.txt` dosyaları
    depoda duruyordu ama APK'da HİÇ lisans dosyası yoktu. Sebep: Godot
    `export_filter="all_resources"` ile yalnız tanıdığı KAYNAKLARI paketler;
    düz `.txt` dosyaları `include_filter` olmadan atlanır.

    NEDEN ÖNEMLİ: SIL Open Font License (madde 2) yazı tipi yeniden
    dağıtılırken lisans metninin BİRLİKTE gitmesini şart koşar. Yazı tipini
    APK'ya koyup lisans metnini koymamak bu şartı karşılamaz.

    Kanıt: PCK dışa aktarımı iki kez alındı —
      include_filter="*.txt" ile : assets/fonts/bangers/OFL.txt PAKETTE
      include_filter=""     ile : yok
    """
    for oyun in OYUNLAR:
        kok = KOK / "games" / oyun
        fontlar = kok / "assets" / "fonts"
        if not fontlar.is_dir():
            continue
        kapsam("lisans_metni_pakette")
        f = kok / "export_presets.cfg"
        if not f.is_file():
            continue
        # ÖN AYAR BAŞINA bakılır, dosya geneline değil. İlk sürüm "dosyada bir
        # yerde var mı" diye bakıyordu; üç ön ayardan biri bozulduğunda
        # yakalamıyordu (sınandı, kaçırdı). Bir ön ayarın bozuk kalması, o
        # ön ayarla üretilen paketin lisanssız çıkması demektir.
        metin = f.read_text(encoding="utf-8")
        on_ayar = ""
        for i, satir in enumerate(metin.splitlines(), 1):
            m = re.match(r'\s*name\s*=\s*"(.+)"', satir)
            if m:
                on_ayar = m.group(1)
            # DESENİ TAM EŞLEŞMEYLE ARAMA: filtre birden çok desen taşıyabilir
            # (`"*.txt,*.json"`). Tam eşleşme arayan eski denetim, `.json`
            # eklenince SAHTE ALARM verdi — denetimin kendisi kırılgandı.
            desenler = satir.split("=", 1)[1].strip().strip('"').split(",") \
                if "=" in satir else []
            if satir.strip().startswith("include_filter=") \
                    and "*.txt" not in [d.strip() for d in desenler]:
                hata(f"{oyun}/export_presets.cfg:{i} [{on_ayar}] — `include_filter` "
                     f"`.txt` almıyor; OFL lisans metni pakete girmez "
                     f"(SIL OFL madde 2).")



def denetim_android_sablonu() -> None:
    """AAB üretmeye ayarlı ön ayarın derleme şablonu var mı?

    OLAY: `okey-classic` ve `night-hunt` ön ayarları `use_gradle_build=true` +
    `export_format=1` (AAB) diyordu ama `android/build/` klasörü YOKTU. Gradle
    derlemesi o klasörü kullanır; şablonsuz AAB üretilemez. İkisine de kuruldu
    (`godot --path <oyun> --install-android-build-template`).

    NOT — AYRI VE ÇÖZÜLMEMİŞ BİR SORUN: şablon kurulduktan sonra bile bu iki
    oyunun Android dışa aktarımı "configuration errors" verip çıkıyor ve Godot
    gerekçeyi BOŞ basıyor. Elenenler: ön ayar anahtar/değerleri (bibo-bash ile
    birebir aynı), ikonlar, mimariler, dışa aktarım şablonları, `build/android`
    çıktı klasörü, içe aktarma önbelleği, ETC2/ASTC ayarı, işleyici seçimi.
    bibo-bash AYNI ORTAMDA sorunsuz 61 MB APK üretiyor, yani ortam sağlam.
    Bu denetim şablonun varlığını garanti eder; dışa aktarımın kendisi hâlâ
    açık bir madde (bkz. docs/KALAN_ISLER.md §2f).
    """
    for oyun in OYUNLAR:
        f = KOK / "games" / oyun / "export_presets.cfg"
        if not f.is_file():
            continue
        kapsam("android_sablonu")
        metin = f.read_text(encoding="utf-8")
        if "gradle_build/use_gradle_build=true" not in metin:
            continue
        if not (KOK / "games" / oyun / "android" / "build").is_dir():
            hata(f"{oyun} — ön ayar gradle/AAB istiyor ama `android/build/` yok. "
                 f"Kur: godot --headless --path games/{oyun} "
                 f"--install-android-build-template --export-debug \"Android Debug\" /tmp/x.apk")



def denetim_android_doku_ayari() -> None:
    """Android dışa aktarımının şart koştuğu doku sıkıştırma ayarı var mı?

    OLAY: `okey-classic` ve `night-hunt` Android dışa aktarımı "configuration
    errors" verip çıkıyordu ve Godot GEREKÇEYİ BOŞ BASIYORDU. Saatlerce yanlış
    yerde arandı. Sebep tek satırdı: `project.godot` içinde
    `textures/vram_compression/import_etc2_astc=true` YOKTU. Diğer altı oyunda
    vardı.

    KANIT (aynı projede iki koşu):  ayar varken ✅ · ayar yokken ❌

    İKİNCİ DERS — `project.godot`ta YORUM KARAKTERİ `;`, `#` DEĞİL.
    Ayarı ilk eklerken yanına `#` ile Türkçe açıklama yazılmıştı. Godot dosyayı
    yeniden yazarken o satırları bir sonraki anahtarın ADINA emdi ve ortaya
    `"...açıklama...textures/vram_compression/import_etc2_astc"=true` gibi bozuk
    bir anahtar çıktı. Ayar doğruydu ama hiç işlemedi; bu yüzden "ETC2 çözmedi"
    diye yanlış sonuca varıldı. `project.godot` dosyasına yorum yazma.
    """
    for oyun in OYUNLAR:
        p = KOK / "games" / oyun / "project.godot"
        if not p.is_file():
            continue
        kapsam("android_doku_ayari")
        metin = p.read_text(encoding="utf-8")
        if "textures/vram_compression/import_etc2_astc=true" not in metin:
            hata(f"{oyun}/project.godot — `textures/vram_compression/"
                 f"import_etc2_astc=true` yok; Android dışa aktarımı başarısız olur.")
        for i, satir in enumerate(metin.splitlines(), 1):
            if satir.startswith('"') and "=" in satir:
                hata(f"{oyun}/project.godot:{i} — anahtar adı bozuk (tırnakla "
                     f"başlıyor). Muhtemelen `#` ile yazılmış bir yorum anahtara "
                     f"karışmış; project.godot'ta yorum karakteri `;`.")



def denetim_motor_lisansi() -> None:
    """Godot MIT telif bildirimi pakette mi?

    MIT lisansı telif bildiriminin "yazılımın TÜM KOPYALARINDA" yer almasını
    şart koşar. Denetimde ölçüldü ki APK'da hiçbir lisans dosyası yoktu; ayrıca
    okey-classic ve night-hunt'ta oyun içi künye ekranı da yok (diğer altısında
    var). `THIRD_PARTY_LICENSES.txt` her oyunun kökünde durur ve
    `include_filter="*.txt"` sayesinde pakete girer (PCK'da doğrulandı).
    """
    for oyun in OYUNLAR:
        kapsam("motor_lisansi")
        if not (KOK / "games" / oyun / "THIRD_PARTY_LICENSES.txt").is_file():
            hata(f"{oyun} — THIRD_PARTY_LICENSES.txt yok; Godot MIT telif "
                 f"bildirimi pakete girmez.")



def denetim_yonelim() -> None:
    """Ekran yönelimi SAYI olarak ve tasarım oranıyla uyumlu mu?

    OLAY: `bibo-bash`ta değer `"landscape"` yazıyordu — bir METİN. Godot 4'te
    bu ayar sayısal seçenektir (0=yatay, 1=dikey); metin Godot 3 kalıntısıdır
    ve motor onu beklenen tipte okumaz. `okey-classic`te ise anahtar HİÇ YOKTU,
    varsayılana düşüyordu.

    NEDEN CİHAZ SORUNU: yönelim kilitlenmezse oyun telefonda tasarlanmadığı
    yöne dönebilir — dikey tasarlanmış oyun yatayda, yatay tasarlanmış oyun
    dikeyde açılır ve arayüz anlamsızlaşır.
    """
    for oyun in OYUNLAR:
        p = KOK / "games" / oyun / "project.godot"
        if not p.is_file():
            continue
        kapsam("yonelim")
        metin = p.read_text(encoding="utf-8")
        g = h = 0
        yon = None
        for satir in metin.splitlines():
            if satir.startswith("window/size/viewport_width="):
                g = int(satir.split("=")[1])
            elif satir.startswith("window/size/viewport_height="):
                h = int(satir.split("=")[1])
            elif satir.startswith("window/handheld/orientation="):
                yon = satir.split("=", 1)[1].strip()
        if yon is None:
            hata(f"{oyun}/project.godot — `window/handheld/orientation` yok; "
                 f"yönelim açıkça yazılmalı (0=yatay, 1=dikey).")
            continue
        if yon.startswith('"'):
            hata(f"{oyun}/project.godot — yönelim METİN ({yon}); Godot 4 sayı "
                 f"bekler (0=yatay, 1=dikey).")
            continue
        # ── YATAY OYUN İKİ YÖNE DE DÖNMELİ (2026-09-25'te eklendi) ─────────
        # Değer 0 ("landscape") iOS'te yalnız TEK yön yazıyor:
        #     UISupportedInterfaceOrientations = [LandscapeLeft]
        # Yani oyuncu telefonu ters çevirince oyun dönmüyor, baş aşağı kalıyor.
        # Dört yatay oyunda da böyleydi. Doğru değer 4 = SENSOR_LANDSCAPE;
        # dışa aktarılan plist'ten doğrulandı, ikisini birden yazıyor.
        # Dikeyde 1 doğru: iPhone'da baş aşağı dikey Apple'ın kendi
        # uygulamalarında da yok, açmak kazanç değil.
        beklenen = "4" if g > h else "1"
        if yon != beklenen:
            aciklama = ("yatay oyun iki yöne de dönmeli → 4 (sensor_landscape)"
                        if g > h else "dikey oyun → 1 (portrait)")
            hata(f"{oyun}/project.godot — yönelim {yon} ama tasarım {g}x{h}; "
                 f"{aciklama}.")



def denetim_listeleme_dilleri() -> None:
    """Her oyunun mağaza metni beş dilde var mı?

    NEDEN ÖNEMLİ: reklam tarifesini OYUNCUNUN ülkesi belirler, yayıncının değil.
    Oyunlar beş dile çevrildi (2026-08-13) ama mağaza sayfası yalnız TR+EN
    olsaydı Almanya/İspanya/Fransa gibi yüksek tarifeli pazarlarda arama
    sonuçlarına düşmezdi — çeviri emeği yarıda kalırdı.

    Eksik bir dil sessizce fark edilmez: mağaza o dilde İngilizce metni gösterir
    ve her şey "çalışıyor" görünür.
    """
    for oyun in OYUNLAR:
        d = KOK / "games" / oyun / "store"
        if not d.is_dir():
            continue
        kapsam("listeleme_dilleri")
        for dil in ["TR", "EN", "DE", "ES", "FR"]:
            if not (d / f"LISTING_{dil}.md").is_file():
                hata(f"{oyun}/store — LISTING_{dil}.md yok; o pazarda listeleme eksik.")


def denetim_marka() -> None:
    """Kullanıcıya görünen metinde başkasının markası var mı?

    OLAY: `card-royale` kataloğunda 18 oyun adı tescilli markaydı — menüde,
    oyun içi başlıkta, beş dilde çeviride ve MAĞAZA METNİNDE. Yaptırımı
    uygulama kaldırma ve geliştirici hesabı kapatmadır. "tarzı"/"-like" eki
    korumaz; markayı kendi ürününü tanımlamak için kullanmak ticari kullanımdır.
    """
    hedefler: list[Path] = []
    for oyun in OYUNLAR:
        kok = KOK / "games" / oyun
        hedefler += list((kok / "scripts").rglob("*.gd")) if (kok / "scripts").is_dir() else []
        hedefler += list((kok / "store").glob("*.md")) if (kok / "store").is_dir() else []
    for f in hedefler:
        try:
            satirlar = f.read_text(encoding="utf-8").splitlines()
        except UnicodeDecodeError:
            continue
        kapsam("marka_dosyasi")
        icinde_yorum_blogu = False
        for i, satir in enumerate(satirlar, 1):
            if f.suffix == ".md":
                # Markdown'da HTML yorumu içindeki uyarı metinleri sayılmaz.
                if "<!--" in satir:
                    icinde_yorum_blogu = True
                if "-->" in satir:
                    icinde_yorum_blogu = False
                    continue
                if icinde_yorum_blogu:
                    continue
                for terim in MARKALAR:
                    if terim.lower() in satir.lower():
                        hata(f"{f.relative_to(KOK)}:{i} — mağaza metninde marka: {terim}")
                continue
            for terim in MARKALAR + MARKALAR_TAM_KELIME + MARKALAR_TANIMLAYICI:
                gorunen, icsel = _marka_dizeleri(
                    satir, terim, terim in MARKALAR_TAM_KELIME)
                if gorunen:
                    hata(f"{f.relative_to(KOK)}:{i} — görünen dizede marka: {terim}")
                elif icsel:
                    bilgilendir(f"{f.relative_to(KOK)}:{i} — iç tanımlayıcıda marka: {terim}")


def denetim_gizlilik() -> None:
    """Gizlilik politikasında şablon yer tutucusu kalmış mı?

    OLAY: `[VERİ SORUMLUSU]`, `[ÜLKE]`, `[E-POSTA]` doldurulmamıştı. Boş
    kalırsa KVKK aydınlatma yükümlülüğü karşılanmaz ve mağaza incelemesi
    reddedebilir. Bu alanları YALNIZ SAHİBİ doldurabilir.
    """
    f = KOK / "docs" / "PRIVACY_POLICY.md"
    if not f.is_file():
        hata("docs/PRIVACY_POLICY.md yok")
        return
    metin = f.read_text(encoding="utf-8")
    kapsam("gizlilik_yer_tutucu", 3)
    for tutucu in ["[VERİ SORUMLUSU]", "[ÜLKE]", "[E-POSTA]"]:
        if tutucu in metin:
            sahibine(f"docs/PRIVACY_POLICY.md — {tutucu} doldurulmalı")


def denetim_lisans_kaydi() -> None:
    """Üçüncü taraf varlık sevk eden her oyunun lisans kaydı var mı?

    OLAY: `okey-classic` 371 ses dosyası sevk ediyordu ve HİÇ lisans kaydı
    yoktu; dört oyunda Quaternius modelleri kayıtsızdı. İkisi de CC0 çıktı —
    yani ihlal yoktu ama KANIT yoktu. Kayıt tam da bunun için var.
    """
    for oyun in OYUNLAR:
        varlik = KOK / "games" / oyun / "assets"
        if not varlik.is_dir():
            continue
        kapsam("lisans_kaydi")
        kayit = varlik / "LICENSES" / "README.md"
        if not kayit.is_file():
            hata(f"{oyun} — assets/ var ama assets/LICENSES/README.md yok")


def _gizlilik_kapsam_blogu(metin: str) -> str | None:
    """Gizlilik belgesinin KAPSAM BLOĞU — ya da ayrıştırılamadıysa None.

    Blok `**Kapsam:**` ile başlar ve ilk boş satıra ya da bir sonraki
    `**Alan:**` satırına (`**Sürüm:**`) kadar sürer; kapsam listesi iki
    satıra taşabildiği için devam satırları bloğa dahildir.

    PARÇA OLARAK AYRILMASININ SEBEBİ: nöbetçinin kendisi `kendini_sina()`
    içinde sınanabilsin. Aşağıdaki olay tam da sınanmamış bir nöbetçinin
    sessizce boşa düşmesiydi.
    """
    satirlar = metin.splitlines()
    for i, s in enumerate(satirlar):
        if not s.startswith("**Kapsam:**"):
            continue
        blok = [s]
        for devam in satirlar[i + 1:]:
            if not devam.strip() or devam.startswith("**"):
                break
            blok.append(devam)
        return "\n".join(blok)
    return None


def denetim_gizlilik_kapsami() -> None:
    """Her oyun gizlilik politikasının KAPSAMINDA mı?

    ═══════════════════════════════════════════════════════════════════════
    OLAY (2026-11-12): `docs/PRIVACY_POLICY.md` kapsam satırı SEKİZ oyun
    sayıyordu; dokuzuncu oyun (Mozaik Sudoku) bu kapıdan **AÇIK** notuyla
    geçmiş ve mağazaya hazır sayılmıştı. Belgenin kendi içindeki not
    2026-08-02'de aynı hatayı anlatıp şunu yazmıştı: *"Kapsamda olmayan bir
    oyunu bu politikayla yayına vermek mağaza reddi sebebidir."*
    Ders yazılıydı, nöbetçi yoktu.
    ═══════════════════════════════════════════════════════════════════════

    Bu denetim o nöbetçidir: `games/` altındaki her oyunun MAĞAZA ADI
    gizlilik belgesinin kapsam satırında geçmeli. Ad eşlemesi dizin adından
    değil `export_presets.cfg`teki `package/name` alanından okunuyor —
    kapsam satırı oyuncunun gördüğü adı taşır, dizin adını değil.

    ═══════════════════════════════════════════════════════════════════════
    NÖBETÇİ BOŞA DÜŞÜYORDU (ölçüldü 2026-11-21) — ve kendi künyesi yüzünden.

    İlk sürüm adı BELGENİN TAMAMINDA arıyordu (`if ad not in metin`). Oysa
    belgedeki HTML künyeleri, kapsam satırından daha önce düşmüş oyunların
    adını zaten taşıyor:
        satır 73  "...DOKUZUNCU oyun (Mozaik Sudoku) yayın kapısından..."
        satır 89  "`İlmek` (11. oyun) kapsam satırında YOKTU; bugün eklendi."
    Yani bir oyun kapsam satırından çıkarılsa bile adı o künyede geçtiği
    için kapı YEŞİL kalıyordu. Karşıt test (üç senaryo, aynı belge):
        A  belge olduğu gibi                      → 0 hata   (doğru)
        B  "İlmek" YALNIZ kapsam satırından silindi → 0 hata  ✗ KUSUR
        C  "İlmek" belgenin her yerinden silindi   → 1 hata   (doğru)
    B ile C'nin ayrışması kapının kapsamı değil BELGEYİ ölçtüğünün kanıtıdır.
    Kusurun ironisi kaydedilmeye değer: olayı ANLATAN künye, olayın
    tekrarını GÖRÜNMEZ kılıyordu.

    Düzeltme: arama yalnız kapsam bloğunda yapılıyor ve blok ayrıştırıcısı
    `kendini_sina()` içinde sınanıyor. İki yeni kendini-geçersiz-ilan yolu:
      · kapsam bloğu ayrıştırılamazsa (belge yeniden biçimlendiyse) kapı
        "ölçemedim" diye HATA verir — sessizce geçmez;
      · `package/name` boşsa boş dize her metnin içindedir, yani eski kod
        o oyun için her zaman geçerdi. Artık boş ad da hatadır.
    ═══════════════════════════════════════════════════════════════════════
    """
    belge = KOK / "docs" / "PRIVACY_POLICY.md"
    if not belge.is_file():
        hata("docs/PRIVACY_POLICY.md yok — hiçbir oyun yayımlanamaz")
        return
    metin = belge.read_text(encoding="utf-8", errors="ignore")
    blok = _gizlilik_kapsam_blogu(metin)
    if blok is None:
        hata("docs/PRIVACY_POLICY.md — `**Kapsam:**` bloğu bulunamadı; "
             "kapsam ÖLÇÜLEMEDİ (belge yeniden biçimlendirildiyse bu "
             "denetim güncellenmeli). Ölçülemeyen kapsam temiz sayılmaz.")
        return
    for oyun in OYUNLAR:
        kapsam("gizlilik_kapsami")
        on = KOK / "games" / oyun / "export_presets.cfg"
        ad = ""
        if on.is_file():
            for satir in on.read_text(encoding="utf-8",
                                      errors="ignore").splitlines():
                if satir.startswith("package/name="):
                    ad = satir.split("=", 1)[1].strip().strip('"')
                    break
        if not ad:
            hata(f"{oyun} — export_presets.cfg'de `package/name` boş ya da "
                 f"yok; gizlilik kapsamı ÖLÇÜLEMEDİ (boş ad her metinde "
                 f"geçer, yani sessizce geçerdi).")
            continue
        if ad not in blok:
            hata(f"{oyun} — \"{ad}\" gizlilik politikasının KAPSAM "
                 f"SATIRINDA yok (docs/PRIVACY_POLICY.md). Kapsam dışı "
                 f"oyunu yayına vermek mağaza reddi sebebidir.")

def denetim_servis_bayraklari() -> None:
    """Mağaza/reklam bayrakları ile mağaza metni tutarlı mı?

    OLAY: reklamsız sürüm ödeme almadan veriliyordu ve yayın derlemesinde tam
    ekran "REKLAM YERİ" yer tutucusu çıkıyordu. `MAGAZA_BAGLI`/`SERVIS_BAGLI`
    bayrakları bunu kapattı. Bayraklar `true` yapıldığında MAĞAZA METNİ de
    güncellenmiş olmalı — yoksa yanlış beyan doğar.
    """
    for oyun in OYUNLAR:
        kok = KOK / "games" / oyun / "addons" / "umuty_engine" / "scripts"
        iap = kok / "iap_bus.gd"
        ad = kok / "ad_bus.gd"
        magaza = iap.is_file() and "const MAGAZA_BAGLI := true" in iap.read_text(encoding="utf-8")
        servis = ad.is_file() and "const SERVIS_BAGLI := true" in ad.read_text(encoding="utf-8")
        if iap.is_file() or ad.is_file():
            kapsam("servis_bayraklari")
        if not (magaza or servis):
            continue
        for liste in (KOK / "games" / oyun / "store").glob("LISTING*.md"):
            # ── BEŞ DİLİN HEPSİ ─────────────────────────────────────────
            #
            # Bu denetim yalnız TÜRKÇE ve İNGİLİZCE kalıp arıyordu. Listeleme
            # metinleri ise beş dilde (tr/en/de/es/fr) ve 2026-11-08'de
            # sekizinin de beş hücresi "reklam yok / satın alma yok" demeye
            # başladı. Eski hâliyle `SERVIS_BAGLI` açıldığı gün kapı 16
            # hücreyi yakalar, 24'ünü KAÇIRIRDI — ve kaçırdıkları sessizce
            # yanlış beyan olarak yayında kalırdı.
            #
            # Kalıplar küçük harfe indirilip aranıyor; "Reklam yok" ile
            # "reklam yok, uygulama içi satın alma yok" aynı iddiadır.
            metin = liste.read_text(encoding="utf-8").lower()
            REKLAM_YOK = ("reklam yok", "reklamsız", "no ads", "keine werbung",
                          "werbefrei", "sin anuncios", "sans pub",
                          "aucune publicité")
            SATIN_YOK = ("satın alma yok", "no in-app purchases", "no purchases",
                         "keine in-app-käufe", "keine käufe",
                         "sin compras integradas", "sin compras",
                         "sans achat intégré", "sans achat")
            if servis and any(k in metin for k in REKLAM_YOK):
                hata(f"{liste.relative_to(KOK)} — SERVIS_BAGLI açık ama metin hâlâ "
                     f"'reklam yok' diyor (yanlış beyan)")
            if magaza and any(k in metin for k in SATIN_YOK):
                hata(f"{liste.relative_to(KOK)} — MAGAZA_BAGLI açık ama metin hâlâ "
                     f"'satın alma yok' diyor (yanlış beyan)")
        gizlilik = (KOK / "docs" / "PRIVACY_POLICY.md").read_text(encoding="utf-8")
        if servis and "reklam ya da analitik SDK'sı **yok**" in gizlilik:
            hata("docs/PRIVACY_POLICY.md — reklam servisi açık ama politika hâlâ "
                 "'reklam SDK'sı yok' diyor. Reklam kimliği (AAID/IDFA) eklenmeli.")


QA_KANCALARI = ["QA_EXPO", "QA_SUN", "QA_MOBILE", "DASH_DIST", "TUMBLE_COURSE",
                "NH_QA_AIM", "NH_SEED", "NH_WAVE"]
_QA_KANCA_DESENI = re.compile(
    r'OS\.get_environment\("(' + "|".join(QA_KANCALARI) + r')"\)')


def _qa_kanca_korumasiz(satir: str) -> bool:
    """Bu satır KORUMASIZ bir QA kancası mı?

    ── YORUM SATIRI KOD DEĞİLDİR ──────────────────────────────────────────
    2026-11-08: bu denetim DOKUZ sahte kusur üretti. Sebep, kancanın neden
    cihazda çalışmadığını anlatan bir künye satırıydı:
        # Sonucu şu: depodaki `OS.get_environment("NH_QA_AIM")` türü kancaların
    Yani kancanın tehlikesini AÇIKLAYAN yorum, kancanın kendisi sayıldı.

    Aynı körlük depoda daha önce de çıktı: `simge_cizilebilir` bir YORUMDAKİ
    `◄` işaretini görüp dört testi kırmıştı. `_marka_dizeleri` bu korumayı
    zaten taşıyor; burada eksikti.

    Künye yazmayı cezalandıran bir kapı, künye yazılmamasına yol açar — ve
    bu depoda künye, kusurun tekrarlanmamasının başlıca yolu.

    SINIR: satır içi yorum (`kod()  # ... OS.get_environment("NH_SEED")`)
    hâlâ kusur sayılır. Kasıtlı: tek tırnak/çift tırnak ve dize içindeki `#`
    ayrıştırmadan satır içi yorumu kesmek yeni bir yanlış-negatif kaynağıdır
    ve bu denetimin yanlış-NEGATİFİ, yanlış-pozitifinden pahalıdır.
    """
    if satir.lstrip().startswith("#"):
        return False
    return bool(_QA_KANCA_DESENI.search(satir)) and "is_debug_build" not in satir


def denetim_qa_kancalari() -> None:
    """Oyun kodundaki QA kancaları hata ayıklamaya bağlı mı?

    OLAY: `TUMBLE_COURSE` kayda `course_unlocked` yazıp tüm bölümleri kalıcı
    açıyordu, `NH_QA_AIM` nişanı devralıyordu, `DASH_DIST` mesafeyi ileri
    sarıyordu — hepsi yayın kodunda. Telefonda ortam değişkeni geçirmek zor
    ama masaüstü dışa aktarımında tek satırlık komutla çalışır.
    """
    desen = _QA_KANCA_DESENI
    for oyun in OYUNLAR:
        kok = KOK / "games" / oyun
        for altyol in ("scripts", "addons"):
            d = kok / altyol
            if not d.is_dir():
                continue
            kapsam("qa_kancalari")
            for f in d.rglob("*.gd"):
                for i, satir in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
                    # ── YORUM SATIRI KOD DEĞİLDİR ──────────────────────────
                    #
                    # 2026-11-08: bu denetim DOKUZ sahte kusur üretti. Sebep,
                    # kancanın neden cihazda çalışmadığını anlatan bir künye
                    # satırıydı:
                    #     # Sonucu şu: depodaki `OS.get_environment("NH_QA_AIM")`…
                    # Yani kancanın tehlikesini AÇIKLAYAN yorum, kancanın
                    # kendisi sayıldı.
                    #
                    # Aynı körlük depoda daha önce de çıktı: `simge_cizilebilir`
                    # bir YORUMDAKİ `◄` işaretini görüp dört testi kırmıştı.
                    # `_marka_dizeleri` bu korumayı zaten taşıyor; burada
                    # eksikti. Künye yazmayı cezalandıran bir kapı, künye
                    # yazılmamasına yol açar.
                    if _qa_kanca_korumasiz(satir):
                        hata(f"{f.relative_to(KOK)}:{i} — QA kancası yayın derlemesinde "
                             f"açık; `OS.is_debug_build()` koşuluna bağlanmalı")


def denetim_autowrap_sirasi() -> None:
    """`Label.size` SATIR SIRASI — autowrap'tan ÖNCE yazılırsa kutu büyür.

    OLAY (2026-08-31, night-hunt yükseliş kartı, Fransızca): açıklama kartın
    sağ kenarından taşıp iki kartın arasına yazıyordu. `Control.set_size()`
    verilen değeri `get_combined_minimum_size()` ile ALTTAN KIRPAR; autowrap
    KAPALIYKEN bir `Label`ın en küçük genişliği metnin TEK SATIRLIK
    genişliğidir. Kod `size`ı önce yazıyordu:

        acik.text = tr(...)                        # uzun Fransızca metin
        acik.size = Vector2(268, 90)               # 268 istendi
        acik.autowrap_mode = AUTOWRAP_WORD_SMART   # ARTIK ÇOK GEÇ

    Ölçüldü: istenen 268, gerçek 346. Sonradan autowrap açmak en küçük boyu
    1'e indirir ama BOYUTU GERİ KÜÇÜLTMEZ.

    NEDEN KAPIDA: kusur DİLE BAĞLI. Türkçe metin kutuya sığdığı için geliştirme
    sırasında hiç görünmez; yalnız çeviri uzayınca patlar. Kaynakta yakalamak,
    beş dilde ekran çizip bakmaktan çok daha ucuz.
    """
    boyut = re.compile(r"^\s*(\w+)\.size\s*=")
    sar = re.compile(r"^\s*(\w+)\.autowrap_mode\s*=")
    for oyun in OYUNLAR:
        kok = KOK / "games" / oyun
        for altyol in ("scripts", "addons"):
            d = kok / altyol
            if not d.is_dir():
                continue
            kapsam("autowrap_sirasi")
            for f in sorted(d.rglob("*.gd")):
                satirlar = f.read_text(encoding="utf-8").splitlines()
                ilk_boyut: dict[str, int] = {}
                for i, satir in enumerate(satirlar):
                    m = boyut.match(satir)
                    if m and m.group(1) not in ilk_boyut:
                        ilk_boyut[m.group(1)] = i
                    m = sar.match(satir)
                    if m:
                        j = ilk_boyut.get(m.group(1))
                        # 25 satırlık pencere: aynı düğümün kurulum bloğu.
                        if j is not None and 0 < i - j < 25:
                            hata(f"{f.relative_to(KOK)}:{i + 1} — `{m.group(1)}.autowrap_mode` "
                                 f"`.size`dan (satır {j + 1}) SONRA yazılıyor; kutu uzun "
                                 f"çeviride büyür ve metin dışarı taşar")


def denetim_kok_sondalari() -> None:
    """PROJE KÖKÜNDEKİ TEK SEFERLİK QA SONDALARI APK'YE SIZIYOR MU?

    OLAY (2026-08-31): iki oyunun kökünde beş `_*.gd` sondası duruyordu ve
    **hepsi yayımlanan APK'nin içine girmişti**:

        card-royale.apk : assets/_qa_probe.gdc, assets/_probe_sig.gdc
        bibo-dash.apk   : assets/_dash_metric.gdc, assets/_probe.gdc,
                          assets/_aabb.gdc

    `export_filter="all_resources"` kökteki her `.gd`yi toplar; `exclude_filter`
    yalnız `tests/*, docs/*, store/*, *.md` diyor. Sondalar oyuna hiçbir yerden
    bağlı değil — ölü ağırlık ve QA kancalarının sevkiyata sızması.

    NEDEN BİRİKİYORLAR: `standards.py` ölçüm için `probe.gd`yi kökе
    `_qa_probe.gd` adıyla KOPYALAR ve `finally` ile siler; süreç öldürülürse
    (alarm/SIGKILL) `finally` çalışmaz ve dosya kalır. Ayrıca elle yazılmış
    tek seferlik sondalar da temizlenmemişti. Bu depoda aynı sınıf bir artık
    (`_zz_freed_probe.gd`) test süitini saatlerce askıda bırakmıştı.
    """
    for oyun in OYUNLAR:
        kok = KOK / "games" / oyun
        if kok.is_dir():
            kapsam("kok_sondalari")
        for f in sorted(kok.glob("_*.gd")):
            hata(f"{f.relative_to(KOK)} — proje kökünde QA sondası; "
                 f"`all_resources` ile APK'ye giriyor, silinmeli")


def denetim_icerik_verisi() -> None:
    """İÇERİK JSON'U PAKETE GİRİYOR MU + BOZUK MU?

    İKİ AYRI TUZAK, ikisi de sessiz:

    1. **PAKETE GİRMEME.** Godot, içe aktarıcısı olmayan dosyaları (`.json`,
       `.txt`) yalnız `include_filter` eşleşirse pakete koyar. Sekiz oyunun
       hepsinde filtre `"*.txt"` idi — yani içerik verisi masaüstünde
       çalışırken YAYINLANMIŞ derlemede HİÇ YOKTU. Oyun çökmezdi bile:
       yedek tabloya düşer ve kimse fark etmezdi. Bu tam olarak en tehlikeli
       hata türü — yanlış çalışmak.

    2. **BOZUK JSON.** İçerik büyüdükçe elle yazılan veride hata kaçınılmaz.
       `icerik_db.gd` hataları toplayıp devam ediyor (oyun çökmesin diye);
       o hataların GÖRÜLECEĞİ yer burasıdır.
    """
    for oyun in OYUNLAR:
        ep = KOK / "games" / oyun / "export_presets.cfg"
        if ep.is_file():
            metin = ep.read_text(encoding="utf-8", errors="ignore")
            for i, satir in enumerate(metin.splitlines(), 1):
                if satir.startswith("include_filter=") and ".json" not in satir:
                    hata(f"{oyun}/export_presets.cfg:{i} — include_filter'da "
                         f"'*.json' yok; içerik verisi PAKETE GİRMEZ ve oyun "
                         f"sessizce yedek tabloya düşer")
        icerik = KOK / "games" / oyun / "data" / "content"
        if not icerik.is_dir():
            continue
        kapsam("icerik_verisi")
        for j in sorted(icerik.glob("*.json")):
            try:
                import json as _json
                _json.loads(j.read_text(encoding="utf-8"))
            except Exception as ex:
                hata(f"{oyun}/data/content/{j.name} — bozuk JSON: {ex}")


def denetim_listeleme_uzunlugu() -> None:
    """MAĞAZA KISA AÇIKLAMASI 80 KARAKTERİ AŞMAMALI.

    NEDEN KUSUR GRUBUNDA: Play Console kısa açıklamayı 80 karakterle sınırlıyor
    ve aşan metni yükleme anında REDDEDİYOR ya da kesiyor. Yani bu, tek başına
    gönderim engelidir.

    ÖLÇÜLDÜ (2026-08-20): 40 listeleme dosyasının **11'i** sınırı aşıyordu —
    biri 87 karakterdi. Dosyaların kendi başlığı "80 karakter" diyordu ama
    kimse saymamıştı. Kapı da yalnız dosyanın VAR olduğuna bakıyordu.

    Bu denetim ayrıca listelemelerin İÇERİKLE birlikte bayatladığını hatırlatır:
    bibo-market açıklaması "3 zincir, 30 ürün" diyordu, oysa katalog 24 zincir
    240 ürüne çıkmıştı. Uzunluk makineyle ölçülebilir; güncellik ölçülemez,
    o yüzden içerik değişince listeleme de elden geçirilmeli.
    """
    import re as _re
    kotu: list[str] = []
    baslik = (r"(?:Kısa açıklama|Short description|Kurzbeschreibung|"
              r"Descripción corta|Description courte)")
    for yol in sorted((KOK / "games").glob("*/store/LISTING_*.md")):
        try:
            t = yol.read_text(encoding="utf-8")
        except Exception:
            continue
        m = _re.search(baslik + r"[^\n]*\n+([^\n]+)", t, _re.I)
        if not m:
            continue
        satir = m.group(1).strip()
        if len(satir) > 80:
            kotu.append("%s: kısa açıklama %d karakter (sınır 80)"
                        % (yol.relative_to(KOK), len(satir)))
    if kotu:
        for k in kotu:
            hata(k)
        hata("mağaza kısa açıklaması 80 karakteri aşıyor — yükleme anında reddedilir")
    else:
        bilgilendir("listeleme: tüm kısa açıklamalar 80 karakter sınırında")


def denetim_kurban_tasarimi() -> None:
    """KURBAN TASARIMI — bibo-bash'in tek açık yayın engeli.

    ÖLÇÜLEN DURUM (2026-08-20): `npc_actor.gd` bütün NPC'lere 11 gerçekçi insan
    modelinden birini takıyordu ve `npc_bystander` savunmasız bir yayaydı;
    ona vurmak `cosmetics.json` içinde `per_bop: 20` ile ÖDÜLLENDİRİLİYORDU.

    Bu KUSUR grubunda, bilgi grubunda değil: mağaza kurulları gerçekçi insana
    yönelik ödüllendirilmiş şiddeti yaş sınırını yükselten etken sayar. Ayrıca
    mizahın kendisi de ölür (McGraw & Warren iyicil-ihlal kuramı: ihlal
    zararsız değilse komik değildir).

    Denetim, oyunun kendi testini çalıştırır — mantık tek yerde dursun diye.
    """
    oyun = KOK / "games" / "bibo-bash"
    test = oyun / "tests" / "kurban_check.gd"
    if not test.is_file():
        hata("bibo-bash kurban tasarımı testi YOK — mağaza riski ölçülmüyor")
        return
    try:
        from capture import GODOT  # noqa: E402
        r = subprocess.run(
            ["perl", "-e", "alarm 120; exec @ARGV", "--", str(GODOT), "--headless",
             "--path", str(oyun), "-s", "res://tests/kurban_check.gd"],
            capture_output=True, text=True, timeout=150)
    except Exception as ex:
        bilgilendir(f"kurban tasarımı denetimi çalıştırılamadı: {ex}")
        return
    cikti = (r.stdout or "") + (r.stderr or "")
    if r.returncode != 0:
        for l in cikti.splitlines():
            if "[kurban] HATA" in l:
                hata(l.strip())
        hata("kurban tasarımı denetimi DÜŞTÜ — gerçekçi insana yönelik "
             "ödüllendirilmiş şiddet yaş sınırını yükseltir")
    else:
        bilgilendir("kurban tasarımı: tüm NPC'ler cansız hedef")


def denetim_derleme() -> None:
    """HER OYUN DERLENİYOR MU — kapının en ucuz ve en sert denetimi.

    NEDEN KUSUR GRUBUNDA (bilgi değil): derlenmeyen oyun AÇILMAZ. Bundan
    daha kesin bir yayın engeli yok.

    NEDEN AYRI BİR DENETİM: 2026-08-20'de `main.gd`'ye tek satırlık bir tip
    çıkarımı hatası girdi. Test takımı bunu DÜŞÜRMEDİ — **ASTI**. Sahne
    betiksiz açıldı, `smoke_boot` oyunun hazır olmasını sonsuza kadar bekledi
    ve gerçek hata çıktının çok yukarısında kaldı. Teşhis dakikalar aldı.

    `derleme.py` aynı hatayı saniyeler içinde ve DOSYA:SATIR ile söylüyor.
    Kapıda testlerden ayrı durması şart: testler asılırsa kapı hiç sonuca
    varamaz, bu denetim ise varır.
    """
    ## ── "DOĞRULAYAMADIM" ≠ "GEÇTİ" ────────────────────────────────────────
    ##
    ## BULUNDU (2026-10-11, araç körlük taraması): bu denetim İKİ yoldan da
    ## kapıyı AÇIK bırakıyordu — hem de kapının en kesin denetimi olduğu
    ## hâlde ("derlenmeyen oyun AÇILMAZ"):
    ##   · `derleme.py` yoksa HİÇBİR İZ BIRAKMADAN `return`;
    ##   · 900 sn zaman aşımı ya da herhangi bir istisna yalnız
    ##     ENGELLEMEYEN bir `bilgilendir()` notu.
    ## Her iki durumda da kapı "[kapı] tüm denetimler geçti · -> AÇIK"
    ## basıyordu. Yani "derlemeyi doğrulayamadım" ile "derleme geçti" aynı
    ## çıktıyı veriyordu — deponun dokuzuncu tuzağının yayın kapısındaki
    ## hâli ve olabilecek en pahalı yeri.
    yol = KOK / "tools" / "qa" / "derleme.py"
    if not yol.is_file():
        hata("derleme denetimi YAPILAMADI — `tools/qa/derleme.py` yok. "
             "Derlemeyi doğrulamadan kapı açılmaz.")
        return
    try:
        r = subprocess.run([sys.executable, str(yol)], capture_output=True,
                           text=True, timeout=900)
    except Exception as ex:
        hata(f"derleme denetimi ÇALIŞTIRILAMADI ({ex}) — derlemeyi "
             f"doğrulamadan kapı açılmaz.")
        return
    kapsam("derleme")
    if r.returncode != 0:
        for l in (r.stdout or "").splitlines():
            if "DERLENMİYOR" in l or l.strip().startswith("SCRIPT ERROR") \
                    or l.strip().startswith("at:") or "Failed to load" in l:
                hata(l.strip())
        hata("bir ya da daha çok oyun DERLENMİYOR — açılmayan oyun yayınlanamaz")
    else:
        bilgilendir("derleme: tüm oyunlar derleniyor")


def denetim_his_ve_icerik() -> None:
    """OYNANIŞ HİSSİ VE İÇERİK HACMİ — kapının kör noktalarıydı.

    Kapı bugüne kadar yalnız YAYINA ENGEL şeyleri denetliyordu: imza, lisans,
    marka, izin. Hepsi gerekli ama hiçbiri "oyun iyi mi" sorusuna dokunmuyor.
    İki ölçüm aracı o boşluğu doldurdu:

      · `his.py`    — bir olay olduğunda kaç geri bildirim kanalı tepki veriyor
      · `icerik.py` — her kategoride kaç içerik var, hedefin ne kadarı

    NEDEN "BİLGİ" GRUBUNDA, "KUSUR" DEĞİL: zayıf his ya da eksik içerik
    yayını ENGELLEMEZ — mağazaya gitmesine teknik bir engel yoktur. Ama
    görünmez de kalmamalı. Kapı çalıştığında sahibi durumu görür.

    Araçlar çökerse kapı DURMAZ: ölçüm aracının arızası yayını engellememeli,
    yalnız bildirilmeli.
    """
    for arac, etiket in (("his.py", "his"), ("icerik.py", "içerik"),
                         ("motor.py", "motor")):
        yol = KOK / "tools" / "qa" / arac
        if not yol.is_file():
            continue
        try:
            r = subprocess.run([sys.executable, str(yol)], capture_output=True,
                               text=True, timeout=120)
        except Exception as ex:
            bilgilendir(f"{etiket} ölçümü çalıştırılamadı: {ex}")
            continue
        son = [l.strip() for l in (r.stdout or "").splitlines() if l.strip()]
        ozet = ""
        for l in son:
            if arac == "his.py" and l.startswith("[his] ->"):
                ozet = l
            elif arac == "icerik.py" and "GENEL:" in l:
                ozet = l
            elif arac == "motor.py" and "ÇAĞRILMAYAN MODÜL" in l:
                ozet = l
        if ozet:
            bilgilendir(f"{etiket}: {ozet}")
        if arac == "his.py":
            zayif = [l for l in son if "✗ ZAYIF" in l]
            for z in zayif[:6]:
                bilgilendir(f"his zayıf → {z}")


def denetim_eksik_anahtar() -> None:
    """`tr("...")` çağrılan her anahtar sözlükte VAR MI?

    NEDEN KAPIDA: anahtar yoksa `tr()` HAM DİZEYİ döndürür — sessizce. Ne
    derleme ne test görür; oyun çalışır, yalnız o metin BEŞ DİLDE DE Türkçe
    kalır. 2026-08-30'da cihazda görüldü: CCG ekranında
    `tr("MANA %d — MINION OYNA")` çağrılıyordu ama sözlükte yalnız PARÇASI
    ("MINION OYNA") vardı. İlk taramada 8 oyunda **52 eksik anahtar** çıktı.

    Tek başına koşumu: `python3 tools/qa/anahtar.py`.
    """
    import importlib.util
    yol = KOK / "tools" / "qa" / "anahtar.py"
    if not yol.is_file():
        sorunlar.append("anahtar.py bulunamadı — eksik çeviri anahtarı denetimi koşamıyor")
        return
    spec = importlib.util.spec_from_file_location("anahtar", yol)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    import io
    import contextlib
    tampon = io.StringIO()
    with contextlib.redirect_stdout(tampon):
        kod = mod.denetle()
    # KAPSAM: alt araç gerçekten koştu. Sayı bildirmiyorsa 1 iz yeter —
    # önemli olan "bu denetim HİÇ bakmadı mı" sorusunun cevaplanması.
    kapsam("eksik_anahtar")
    if kod != 0:
        son = [s for s in tampon.getvalue().splitlines() if s.startswith("[anahtar] toplam")]
        sorunlar.append(
            "%s — `python3 tools/qa/anahtar.py` ile bak"
            % (son[0].replace("[anahtar] ", "") if son else "eksik çeviri anahtarı var"))


def denetim_bicim_belirtecleri() -> None:
    """Çeviri BİÇİM BELİRTEÇLERİ kaynakla aynı sırada ve türde mi?

    NEDEN KAPIDA: `tr("%s grubundan %d varyantta el kazan") % [ad, sayi]`
    çağrısında argümanlar SIRAYLA doldurulur. Çeviri sırayı değiştirirse ilk
    yer tutucu yanlış türde değer alır, biçimlendirme ÇÖKER ve ekranda HAM
    kalıp görünür. 2026-08-30'da tam olarak bu CİHAZDA yakalandı: İngilizce
    menüde "win a hand in %d variant... from the %s group" yazıyordu.

    Derleme de testler de sessizdi — hata çalışma anında ve YALNIZ o dilde
    oluşuyor. Kapıda olmayan denetim unutulur; bu yüzden buraya bağlandı.
    Ayrıntı ve tek başına koşumu: `tools/qa/bicim.py`.
    """
    import importlib.util
    yol = KOK / "tools" / "qa" / "bicim.py"
    if not yol.is_file():
        sorunlar.append("bicim.py bulunamadı — çeviri biçim denetimi koşamıyor")
        return
    spec = importlib.util.spec_from_file_location("bicim", yol)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    import io
    import contextlib
    tampon = io.StringIO()
    with contextlib.redirect_stdout(tampon):
        kod = mod.denetle()
    # KAPSAM: alt aracın kendi saydığı çeviri sayısı okunur ("… N çeviri
    # denetlendi"); okunamazsa koştuğunu bildiren tek iz bırakılır.
    _say = 0
    for _s in tampon.getvalue().splitlines():
        _m = re.search(r"(\d+)\s+çeviri denetlendi", _s)
        if _m:
            _say = int(_m.group(1))
            break
    kapsam("bicim_belirteci", _say if _say else 1)
    if kod != 0:
        satirlar = [s for s in tampon.getvalue().splitlines() if s.startswith("[biçim]")]
        sorunlar.append(
            "çeviri biçim belirteçleri uyuşmuyor (%d satır) — `python3 tools/qa/bicim.py` ile bak"
            % max(len(satirlar) - 1, 1))



def denetim_yazitipi_kapsami() -> None:
    """Ekranda basılan HER KARAKTER, o oyunun yazı tipinde GERÇEKTEN var mı?

    OLAY: bibo-bash'in Almanca alt başlığı ekranda "SÜRES CHAOS" diye okunuyordu.
    CSV doğruydu — "süßes Chaos". Eksik anahtar yoktu, biçim belirteci tutuyordu,
    `i18n.py` temizdi. Kusur çeviride değil YAZI TİPİNDEYDİ: Bangers tümü-büyük
    bir afiş yazı tipi; küçük harfleri de BÜYÜK çiziyor. Ama `ß`nin büyük biçimi
    o yuvada yok, dolayısıyla tek o harf x-yüksekliğinde, el yazısı gibi kalıyor.
    Büyük harflerin arasında `ß` göz tarafından `R` ya da `B` diye okunuyor.

    İKİNCİ OLAY: LilitaOne'da `Ğ ğ İ Ş ş`, TitanOne'da `İ` HİÇ YOK. O yazı
    tipleri ile Türkçe basılsa her `ş` ayrı bir yazı tipinden gelirdi.

    Bu iki kusur da hiçbir metin aracının göremeyeceği yerde: dize doğru, anahtar
    var, çeviri var. Yalnız GLİF düzeyinde bakınca görünüyor. Üstelik ikisi de
    oyunun AÇILIŞ EKRANINDA duruyordu.

    DENETİM İKİ SORU SORAR:
      1. Kapsam — metindeki her harf/rakam yazı tipinde var mı? (Ok, onay imi ve
         emoji hariç: onları motor bilerek yedek yazı tipinden alır, kusur değil.)
      2. Tümü-büyük tuzağı — yazı tipi tümü-büyükse (x-yüksekliği/BÜYÜK ≥ 0.95),
         metinde kullanılan her küçük harfin glifi de BÜYÜK boyunda mı? Değilse
         o harf cümlenin ortasında cüce kalır.

    Ölçüm, listeye güvenmez: yazı tipinin kendisi açılıp glif yükseklikleri
    ölçülür. Yarın başka bir afiş yazı tipi eklenirse elle liste güncellemek
    gerekmez.
    """
    try:
        from fontTools.ttLib import TTFont
        from fontTools.pens.boundsPen import BoundsPen
    except ImportError:
        bilgilendir("yazı tipi kapsamı denetlenemedi: fontTools kurulu değil "
                    "(pip3 install fonttools)")
        return

    def _yukseklik(gs, cm, kod_nok):
        ad = cm.get(kod_nok)
        if ad is None:
            return None
        bp = BoundsPen(gs)
        try:
            gs[ad].draw(bp)
        except Exception:
            return None
        return None if bp.bounds is None else bp.bounds[3] - bp.bounds[1]

    for oyun_dizin in sorted((KOK / "games").iterdir()):
        if not oyun_dizin.is_dir():
            continue
        oyun = oyun_dizin.name
        # Oyunun GERÇEKTEN kullandığı yazı tipleri: koda/sahneye yazılmış yollar.
        # Diskteki klasörleri taramak yanıltır — kullanılmayan yazı tipi de sayılır.
        kullanilan: set = set()
        for uzanti in ("*.gd", "*.tscn", "*.tres"):
            for f in oyun_dizin.rglob(uzanti):
                try:
                    metin = f.read_text(encoding="utf-8", errors="ignore")
                except OSError:
                    continue
                for parca in re.findall(r"res://assets/fonts/([^\"'\)]+\.[ot]tf)", metin):
                    yol = oyun_dizin / "assets" / "fonts" / parca
                    if yol.exists():
                        kullanilan.add(yol)
        # ── YEDEK YAZI TİPİ HARF KAPSAMINDAN MUAF ─────────────────────────
        # `UmutySymbols.ttf` bir SİMGE yedeği: tasarımı gereği yalnız 56
        # simge taşır, harf taşımaz. Onu birincil yüz gibi denetlemek
        # "0 1 2 3 A B C… yok" diye 100 sahte hata üretiyor. Hangi dosyanın
        # yedek olduğu tahmin edilmez, `simge_yedegi.gd`nin kendi YOL
        # sabitinden OKUNUR — yol değişirse denetim kendiliğinden uyar.
        yedek_yol = ""
        sy = oyun_dizin / "addons" / "umuty_engine" / "scripts" / "simge_yedegi.gd"
        if sy.exists():
            my = re.search(r'const YOL := "res://([^"]+)"',
                           sy.read_text(encoding="utf-8", errors="ignore"))
            if my:
                yedek_yol = my.group(1)
        if yedek_yol:
            kullanilan = {y for y in kullanilan
                          if str(y.relative_to(oyun_dizin)) != yedek_yol}

        if not kullanilan:
            continue
        kapsam("yazitipi_kapsami", len(kullanilan))

        # Oyunun ekrana basacağı metinler: ui.csv'nin tüm dil sütunları ya da
        # loc.gd sözlüğü. Hangisi varsa.
        metinler: list = []
        csv_yol = oyun_dizin / "locale" / "ui.csv"
        if csv_yol.exists():
            with csv_yol.open(encoding="utf-8") as fh:
                for satir in csv.reader(fh):
                    metinler.extend(satir[1:])
        for loc in oyun_dizin.rglob("loc.gd"):
            metinler.extend(re.findall(r'"((?:[^"\\]|\\.)*)"',
                                       loc.read_text(encoding="utf-8", errors="ignore")))
        if not metinler:
            continue
        harfler = {c for m in metinler for c in m
                   if c.strip() and (c.isalpha() or c.isdigit())}

        for yol in sorted(kullanilan):
            try:
                tf = TTFont(str(yol), fontNumber=0)
                cm = tf.getBestCmap()
                gs = tf.getGlyphSet()
            except Exception as ex:
                bilgilendir(f"{oyun}: {yol.name} okunamadı ({ex})")
                continue

            eksik = sorted(c for c in harfler if ord(c) not in cm)
            if eksik:
                hata(f"{oyun}/{yol.name} — metinde geçen {len(eksik)} harf yazı "
                     f"tipinde YOK, yedek yazı tipinden gelir ve tek harf farklı "
                     f"görünür: {' '.join(eksik[:12])}")

            oranlar = []
            for kucuk, buyuk in (("x", "X"), ("o", "O"), ("n", "N")):
                a = _yukseklik(gs, cm, ord(kucuk))
                b = _yukseklik(gs, cm, ord(buyuk))
                if a and b:
                    oranlar.append(a / b)
            if not oranlar or sum(oranlar) / len(oranlar) < 0.95:
                continue                      # normal yazı tipi, küçük harfi var

            # ── ÖLÇÜM VARSAYIMI ÇÜRÜTTÜ ───────────────────────────────────
            # İlk varsayımım: `ß` küçük çizildiği için cüce kalıyor. Bangers'ta
            # gliflerin sınır kutusu ölçüldü:  X = 739 birim,  ß = 752 birim.
            # `ß` büyük harften DAHA UZUN. Yani sorun BOYUT DEĞİL, BİÇİM: bu
            # yazı tipinde `ß`nin büyük harf karşılığı yok, el yazısı biçimi
            # büyük harflerin arasında `R`/`B` diye okunuyor. Ölçülebilir bir
            # kusur değil, okunurluk kararı.
            #
            # Bu yüzden ölçüme dayalı bir eşik KURULAMAZ. Kural açıkça yazılır:
            # tümü-büyük yazı tipi kullanan oyunda Almanca metin `ß` içermez,
            # "ss" yazılır (Duden, ß bulunmadığında bunu kabul eder). Kuralın
            # HANGİ oyuna uygulanacağı yine de ölçülür — yazı tipinin tümü-büyük
            # olduğu yukarıda glif yüksekliklerinden bulunuyor, elle liste yok.
            esler = sorted(c for c in harfler if c in "ß")
            if esler:
                hata(f"{oyun}/{yol.name} — TÜMÜ-BÜYÜK yazı tipi, ama metinde "
                     f"{' '.join(esler)} geçiyor. Bu yazı tipinde büyük biçimi "
                     f"yok; büyük harflerin arasında yanlış okunur. Almanca "
                     f"sütununda 'ss' yaz.")



def denetim_yabanci_ceviri() -> None:
    """Bir oyunun sözlüğünde BAŞKA oyunun metni duruyor mu?

    OLAY: bibo-market'in `ui.csv`sinde `BSH_SUB` vardı — bibo-bash'in alt
    başlığı. Üstelik ESKİ hâliyle: "80 Missionen, 4 Bezirke". Bash'te aynı
    anahtar "1600 Missionen, 8 Bezirke" diyordu. Market bu satırı hiç
    okumuyor, yani ekranda bir kusur göstermiyordu — ama yanlış veri orada
    duruyor ve doğru görünüyordu.

    TEHLİKE ŞU: dört oyunun sözlüğü birbirinin kopyasıydı. Bash'in rakamı
    güncellenince market/dash/tumble'daki üç kopya eskide kaldı. Bir sonraki
    kişi (ya da ben) yanlış kopyayı düzeltirse hiçbir şey değişmez; doğru
    kopyayı düzeltirse üç yanlış kopya hâlâ orada durur. `anahtar.py` buna
    "0 eksik anahtar" der, çünkü eksik yok — FAZLA var.

    Tarama sırasında dört oyunda toplam 1045 satırın başka oyuna ait olduğu
    çıktı (tumble'ın 778 satırının 290'ı, dash'in 449 satırının 326'sı).
    Silindi. Bu denetim geri gelmelerini engelliyor.

    ÖLÇÜT: anahtar, KENDİ oyununun hiçbir dosyasında geçmiyor ama BAŞKA bir
    bibo oyununun dosyalarında birebir geçiyorsa, o satır oraya ait değildir.
    "Hiçbirinde geçmiyor" olanlara dokunulmaz: onlar kodda `%d` ile kurulan
    dizeler olabilir (ör. "YUMRUK USTASI +%25 güç"), silinirse çeviri kaybolur.
    """
    oyunlar = [d for d in sorted((KOK / "games").iterdir())
               if d.is_dir() and (d / "locale" / "ui.csv").exists()]
    if len(oyunlar) < 2:
        return
    kapsam("yabanci_ceviri", len(oyunlar))

    def _govde(d: Path) -> str:
        parca = []
        for f in d.rglob("*"):
            if not f.is_file():
                continue
            sp = str(f)
            if "android/build" in sp or "/locale/" in sp or "/.godot/" in sp:
                continue
            if f.suffix.lower() in (".png", ".jpg", ".jpeg", ".ttf", ".otf",
                                    ".ogg", ".wav", ".glb", ".import",
                                    ".webp", ".svg", ".res", ".scn"):
                continue
            try:
                parca.append(f.read_text(encoding="utf-8", errors="ignore"))
            except OSError:
                pass
        return "\n".join(parca)

    govde = {d.name: _govde(d) for d in oyunlar}
    kucuk = {k: v.lower() for k, v in govde.items()}

    for d in oyunlar:
        yabanci = []
        with (d / "locale" / "ui.csv").open(encoding="utf-8") as fh:
            for i, satir in enumerate(csv.reader(fh)):
                if i == 0 or not satir or not satir[0]:
                    continue
                k = satir[0]
                if k in govde[d.name] or k.lower() in kucuk[d.name]:
                    continue
                sahip = [o.name for o in oyunlar if o.name != d.name
                         and (k in govde[o.name] or k.lower() in kucuk[o.name])]
                if sahip:
                    yabanci.append(f"{k[:40]} ({sahip[0]})")
        if yabanci:
            hata(f"{d.name}/locale/ui.csv — {len(yabanci)} satır BAŞKA oyuna ait, "
                 f"bu oyun hiç okumuyor; zamanla birbirinden sapıyorlar: "
                 + ", ".join(yabanci[:4]))



def denetim_yazitipi_kaydi() -> None:
    """Pakete giren her yazı tipi lisans kaydında yazıyor mu — ve tersi?

    OLAY: `docs/THIRD_PARTY_CC0_ASSETS.md` "Bungee" ve "Fredoka" yazı tiplerini
    sayıyordu. İkisi de depoda YOK. Aynı belge o sırada depoda GERÇEKTEN olan
    Sora, Space Grotesk, Bangers ve Baloo 2'yi hiç anmıyordu. Yani lisans kaydı
    hem var olmayanı sayıyor hem kullanılanı atlıyordu.

    Bu bir OFL ihlali değil (şart, lisans metninin yazı tipiyle BİRLİKTE
    dağıtılması ve `OFL.txt` her klasörde duruyor) ama lisans kaydı yanlış
    bilgi veriyorsa denetlenemez; mağaza ya da hukuk sorduğunda elde doğru
    liste olmuyor. Aynı kusur oyunun künye ekranında da vardı (§67).

    İKİ YÖNLÜ DENETİM:
      · diskte olup belgede olmayan → kayıt eksik
      · belgede olup diskte olmayan → kayıt hayalet
      · klasörde `OFL.txt` yok → OFL'in tek şartı ihlal ediliyor
    """
    belge = KOK / "docs" / "THIRD_PARTY_CC0_ASSETS.md"
    if not belge.exists():
        # ENGELLEYİCİ, BİLGİ DEĞİL. Eskiden `bilgilendir()` idi: kayıt yoksa
        # kapı "tüm denetimler geçti" deyip AÇILIYORDU. Ama bu denetimin
        # konusu yazı tipi atfı — CC-BY ve OFL'de atıf HUKUKİ YÜKÜMLÜLÜK,
        # tercih değil. "Kaydı bulamadım" ile "atıf tamam" aynı çıktıyı
        # veremez (bkz. 0z-mm, aynı sınıf kusur `denetim_derleme`de de vardı).
        hata("lisans kaydı YOK: docs/THIRD_PARTY_CC0_ASSETS.md — yazı tipi "
             "atfı doğrulanamadı; CC-BY/OFL atfı hukuki yükümlülüktür.")
        return
    kapsam("yazitipi_kaydi")
    metin = belge.read_text(encoding="utf-8", errors="ignore")

    diskte: set = set()
    for d in sorted((KOK / "games").glob("*/assets/fonts/*")):
        if not d.is_dir():
            continue
        dosyalar = [f for f in d.iterdir()
                    if f.suffix.lower() in (".ttf", ".otf")]
        if not dosyalar:
            continue
        if not (d / "OFL.txt").exists():
            hata(f"{d.relative_to(KOK)} — yazı tipi var ama OFL.txt YOK. "
                 f"OFL'in tek şartı lisans metninin eserle birlikte dağıtılması.")
        for f in dosyalar:
            diskte.add(f.name)
            if f.name not in metin:
                hata(f"{f.relative_to(KOK)} pakete giriyor ama "
                     f"docs/THIRD_PARTY_CC0_ASSETS.md'de geçmiyor — "
                     f"lisans kaydı eksik.")

    # Belgedeki tabloda adı geçip diskte olmayan dosyalar
    for ad in re.findall(r"`([A-Za-z0-9_\[\]-]+\.[ot]tf)`", metin):
        if ad not in diskte:
            hata(f"docs/THIRD_PARTY_CC0_ASSETS.md `{ad}` diyor ama o dosya "
                 f"depoda yok — kayıt hayalet bir esere atıf veriyor.")



def denetim_magaza_gorselleri() -> None:
    """Mağazaya yüklenecek görseller Play'in kabul ettiği ölçülerde mi?

    OLAY: bibo-dash'in BEŞ ekran görüntüsünün beşi de 1080×2220. Play telefon
    ekran görüntüsünde uzun kenarın kısa kenarın iki katını AŞMASINA izin
    vermiyor; 2220/1080 = 2.06. Yani beşi de reddedilir ve bibo-dash'in
    yükleyebileceği **sıfır** geçerli görseli kalır — Play en az iki tane
    istiyor. Oyun yayımlanamaz. bibo-bash'te dörtte üçü aynı durumda; geriye
    bir tane kalıyor, o da alt sınırın altında.

    Kusurun kaynağı belli: bu kareler emülatörden alındı. Emülatör 1080×2220
    (20:9) bir telefon — gerçek bir cihaz oranı, ama Play'in ekran görüntüsü
    kuralı 16:9 ile 9:16 arasını istiyor ve 20:9 bunun dışında.

    AYRICA: aurora-2048'in öne çıkan görselinde alfa kanalı vardı. Play öne
    çıkan görselde saydamlık kabul etmiyor.

    Play kuralları (developer.android.com, Eylül 2026):
      · ekran görüntüsü: PNG/JPEG · her kenar 320–3840 px · en/boy 16:9–9:16
        arası · her biçim için en az 2, en çok 8 adet
      · öne çıkan görsel: tam 1024×500 · saydamlık YOK
      · simge: tam 512×512
    """
    for oyun_dizin in sorted((KOK / "games").iterdir()):
        magaza = oyun_dizin / "store"
        if not magaza.is_dir():
            continue
        oyun = oyun_dizin.name
        kapsam("magaza_gorselleri")

        one_cikan = magaza / "feature-graphic.png"
        if one_cikan.exists():
            b = _resim_bilgi(one_cikan)
            if b is None:
                hata(f"{oyun}/store/feature-graphic.png okunamadı")
            else:
                en, boy, kip = b
                if (en, boy) != (1024, 500):
                    hata(f"{oyun}/store/feature-graphic.png {en}×{boy} — "
                         f"Play tam 1024×500 istiyor")
                if kip in ("RGBA", "LA") or kip == "P":
                    hata(f"{oyun}/store/feature-graphic.png alfa kanalı var "
                         f"({kip}) — Play öne çıkan görselde saydamlık kabul "
                         f"etmiyor")

        simge = magaza / "icon-512.png"
        if simge.exists():
            b = _resim_bilgi(simge)
            if b and (b[0], b[1]) != (512, 512):
                hata(f"{oyun}/store/icon-512.png {b[0]}×{b[1]} — tam 512×512 olmalı")

        # ── KARELER DİLE GÖRE AYRILIR ─────────────────────────────────────
        # Play ekran görüntülerini DİL BAŞINA alır. Bu depoda hepsi tek bir
        # klasördeydi ve büyük çoğunluğu TÜRKÇEYDİ: card-royale'in sekizi de,
        # okey'in dördü de, aurora'nın onu da. Varsayılan listeleme dili
        # İngilizceyken İngilizce mağazada Türkçe arayüz gösteriliyordu.
        # Daha kötüsü karışıktı: bugün çektiğim İngilizce kareler aynı klasöre
        # düşünce tumble'da 1 İngilizce + 4 Türkçe oldu.
        #
        # Yapı artık `store/screenshots/<dil>/`. Her dil klasörü kendi başına
        # denetlenir; "en" klasörü YAYIN İÇİN ZORUNLUDUR çünkü varsayılan
        # listeleme dili odur.
        kok_dizin = magaza / "screenshots"
        if not kok_dizin.is_dir():
            continue
        duz = sorted(kok_dizin.glob("*.png"))
        if duz:
            hata(f"{oyun}/store/screenshots — {len(duz)} kare dil klasörü "
                 f"OLMADAN duruyor. Play kareleri dile göre alır; "
                 f"`screenshots/<dil>/` altına taşı.")
        # `_eski/` bir DİL değil, arşiv (bkz. `magaza_kare.py`). Denetim onu
        # dil sanıp "0 geçerli kare" diye sekiz oyunda birden gürültü
        # üretiyordu; gürültü kapının değerini yiyen şeydir.
        for dil_dizin in sorted(d for d in kok_dizin.iterdir()
                                if d.is_dir() and not d.name.startswith("_")):
            dil = dil_dizin.name
            kareler = sorted(dil_dizin.glob("*.png"))
            gecerli = 0
            for k in kareler:
                b = _resim_bilgi(k)
                if b is None:
                    hata(f"{k.relative_to(KOK)} okunamadı")
                    continue
                en, boy, _ = b
                uzun, kisa = max(en, boy), min(en, boy)
                sorun = []
                if kisa < 320 or uzun > 3840:
                    sorun.append(f"kenar {kisa}–{uzun} px, izin 320–3840")
                if uzun > kisa * 2:
                    sorun.append(f"en/boy {uzun / kisa:.2f}:1 — üst sınır "
                                 f"2.00:1 (16:9 / 9:16)")
                if sorun:
                    hata(f"{k.relative_to(KOK)} {en}×{boy} — " + " · ".join(sorun))
                else:
                    gecerli += 1
            if gecerli < 2:
                seviye = hata if dil == "en" else bilgilendir
                seviye(f"{oyun}/store/screenshots/{dil} — Play en az 2 geçerli "
                       f"kare istiyor, {gecerli} tane var ({len(kareler)} "
                       f"dosyadan)" + (". VARSAYILAN LİSTELEME DİLİ — BU OYUN "
                       "YAYIMLANAMAZ." if dil == "en" else "."))
            if gecerli > 8:
                bilgilendir(f"{oyun}/store/screenshots/{dil} — {gecerli} geçerli "
                            f"kare var, Play en fazla 8 tanesini alır")

            # ── AYNI KARE ──────────────────────────────────────────────────
            #
            # Ölçü denetimi yeşilken (2026-11-08) 14 setin 8'inde birbirinin
            # aynısı kareler vardı; night-hunt'ın dördünün ÜÇÜ aynı "AV BİTTİ
            # · DALGA 1 · PUAN 0" ölüm paneliydi. Yani mağazada oyuncunun
            # anında öldüğü reklam ediliyordu ve kapı "geçerli" diyordu.
            # Ölçü, karenin DOLU olduğunu söyler; AYNI olmadığını söylemez.
            try:
                sys.path.insert(0, str(KOK / "tools" / "qa"))
                from kare_benzerlik import set_denetle   # noqa: E402
                for b in set_denetle(dil_dizin):
                    (hata if b.startswith("KOPYA") else bilgilendir)(
                        f"{oyun}/store/screenshots/{dil} — {b}")
            except ImportError:
                bilgilendir("kare_benzerlik yüklenemedi (Pillow yok mu?) — "
                            "aynı kare denetimi ATLANDI")


def _resim_bilgi(yol: Path):
    """(en, boy, kip) — PNG başlığından, kütüphane gerektirmeden.

    `Pillow` her ortamda kurulu olmayabilir; kapı bir kütüphane yüzünden
    sessizce atlanmamalı. PNG'nin IHDR parçası sabit yerdedir: 16. bayttan
    itibaren dört bayt en, dört bayt boy, sonra bit derinliği ve renk tipi.
    Renk tipi 4 = gri+alfa, 6 = RGB+alfa, 3 = paletli (tRNS parçası varsa
    saydam).
    """
    try:
        ham = yol.read_bytes()
    except OSError:
        return None
    if len(ham) < 33 or ham[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    en = int.from_bytes(ham[16:20], "big")
    boy = int.from_bytes(ham[20:24], "big")
    renk_tipi = ham[25]
    kip = {0: "L", 2: "RGB", 3: "P", 4: "LA", 6: "RGBA"}.get(renk_tipi, "?")
    if kip == "P" and b"tRNS" not in ham[:4096]:
        kip = "RGB"                     # paletli ama saydam parçası yok
    return en, boy, kip



def denetim_uygulama_adi() -> None:
    """Telefonda görünen ad ile mağaza başlığı aynı mı?

    OLAY: okey-classic'in `project.godot`unda `config/name="Okey"` yazıyordu;
    beş dildeki mağaza metninin hepsi "Okey Classic" diyor. Oyuncu mağazada
    "Okey Classic" indirip telefonunda "Okey" görüyor. Diğer yedi oyunda ikisi
    birebir aynı — yani bu bir tercih değil, gözden kaçmış bir sapma.

    Play bu iki adın aynı olmasını ŞART koşmuyor ama farklı olması indirme
    sonrası "yanlış uygulamayı mı indirdim" duraksaması yaratıyor; mağaza
    listelemesi ile simgenin altındaki ad kullanıcının tek bağlantısı.
    """
    for oyun_dizin in sorted((KOK / "games").iterdir()):
        pg = oyun_dizin / "project.godot"
        listeleme = oyun_dizin / "store" / "LISTING_TR.md"
        if not pg.exists() or not listeleme.exists():
            continue
        m = re.search(r'config/name="([^"]*)"', pg.read_text(encoding="utf-8"))
        if not m:
            continue
        kapsam("uygulama_adi")
        uygulama = m.group(1).strip()
        ilk = listeleme.read_text(encoding="utf-8").splitlines()[0]
        baslik = ilk.lstrip("# ").split("—")[0].strip()
        if uygulama and baslik and uygulama != baslik:
            hata(f"{oyun_dizin.name} — telefonda \"{uygulama}\" görünüyor ama "
                 f"mağaza başlığı \"{baslik}\"; ikisi aynı olmalı")



def denetim_hedef_sdk() -> None:
    """Hedef API düzeyi Play'in BUGÜNKÜ eşiğini karşılıyor mu — ve ÇIKTIDA da?

    OLAY: sekiz oyun da `targetSdk 35` idi. Play 31 Ağustos 2026'dan beri yeni
    uygulama ve güncellemelerde **API 36** (Android 16) istiyor; sekizi de
    yüklenemezdi.

    İKİNCİ OLAY — asıl sinsi olan: ayarı düzeltmek YETMEDİ. `config.gradle`de
    `targetSdk: 36` yazmasına rağmen üretilen APK hâlâ 35 çıkıyordu. Sebep:
    Godot'un dışa aktarma eklentisi ön ayarda `target_sdk` BOŞSA gradle'a
    "hiçbir şey" geçirmiyor — KENDİ varsayılanını (35) geçiriyor. Yedi oyunun
    hata ayıklama ön ayarında o alan hiç yoktu. Yani dosyada 36 yazıyor,
    pakette 35 duruyordu.

    Bu yüzden denetim DOSYAYA DEĞİL ÇIKTIYA bakar: `aapt2 dump badging` ile
    gerçekten üretilmiş APK'nın manifesti okunur. Elde APK yoksa denetim bunu
    "bilgi" olarak söyler ve ayar dosyalarını yine de denetler — ama "ayar
    doğru" demek "paket doğru" demek değildir ve metin bunu açıkça yazar.
    """
    ESIK = 36          # Play, 31.08.2026'dan beri (telefon/tablet/katlanabilir)

    for oyun_dizin in sorted((KOK / "games").iterdir()):
        on_ayar = oyun_dizin / "export_presets.cfg"
        if not on_ayar.exists():
            continue
        oyun = oyun_dizin.name
        kapsam("hedef_sdk")
        metin = on_ayar.read_text(encoding="utf-8")

        # Her Android bölümünde target_sdk AÇIKÇA yazmalı. Boş bırakmak
        # "varsayılanı kullan" değil, "Godot'un 35'ini kullan" demek.
        bolumler = re.split(r'^name="', metin, flags=re.M)
        for b in bolumler:
            if not b.startswith("Android"):
                continue
            ad = b.split('"')[0]
            m = re.search(r'gradle_build/target_sdk="([^"]*)"', b)
            if m is None or m.group(1) == "":
                hata(f"{oyun}/export_presets.cfg [{ad}] — `gradle_build/"
                     f"target_sdk` boş ya da yok. Godot boş alanı kendi "
                     f"varsayılanıyla (35) dolduruyor; pakette {ESIK} çıkmaz.")
            elif int(m.group(1)) < ESIK:
                hata(f"{oyun}/export_presets.cfg [{ad}] — target_sdk "
                     f"{m.group(1)}, Play en az {ESIK} istiyor")

        yapilandirma = oyun_dizin / "android" / "build" / "config.gradle"
        if yapilandirma.exists():
            g = yapilandirma.read_text(encoding="utf-8")
            for anahtar in ("compileSdk", "targetSdk"):
                mm = re.search(anahtar + r"\s*:\s*(\d+)", g)
                if mm and int(mm.group(1)) < ESIK:
                    hata(f"{oyun}/android/build/config.gradle — {anahtar} "
                         f"{mm.group(1)}, en az {ESIK} olmalı")

    # ── ÇIKTI DENETİMİ ────────────────────────────────────────────────────
    aapt = _aapt2()
    if aapt is None:
        bilgilendir("aapt2 bulunamadı: paketlerin GERÇEK hedef API'si "
                    "denetlenemedi, yalnız ayar dosyaları bakıldı")
        return
    paketler = sorted((KOK.parent / ".umuty-qa" / "build").glob("*.apk")) \
        if (KOK.parent / ".umuty-qa" / "build").is_dir() else []
    if not paketler:
        bilgilendir("elde derlenmiş APK yok: ayar doğru görünüyor ama "
                    "ÜRETİLEN paketin hedefi doğrulanmadı")
        return
    kapsam("hedef_sdk_paket", len(paketler))
    for apk in paketler:
        r = subprocess.run([aapt, "dump", "badging", str(apk)],
                           capture_output=True, text=True)
        m = re.search(r"targetSdkVersion:'(\d+)'", r.stdout)
        if m is None:
            continue
        if int(m.group(1)) < ESIK:
            hata(f"{apk.name} — ÜRETİLEN pakette targetSdkVersion "
                 f"{m.group(1)} (ayar ne derse desin). Play en az {ESIK} "
                 f"istiyor.")


def _aapt2():
    kokler = [Path.home() / "Library" / "Android" / "sdk" / "build-tools"]
    for k in kokler:
        if not k.is_dir():
            continue
        for s in sorted(k.iterdir(), reverse=True):
            y = s / "aapt2"
            if y.exists():
                return str(y)
    return None





def denetim_magaza_tazeligi() -> None:
    """Bir dilin kareleri AYNI koşumdan mı geliyor?

    BULUNDU (2026-09-25): `store/screenshots/tr/` altında taze ve bayat
    kareler yan yana duruyordu. aurora-2048'de 4 Temmuz tarihli sekiz dosya
    vardı — 1 Ağustos'taki insan-karakter geçişinden ÖNCE çekilmiş, yani
    artık var olmayan bir oyunu gösteren kareler. Altı oyunda aynı durum.

    `denetim_magaza_gorselleri` bunu göremez: o yalnız ÖLÇÜ bakıyor ve bayat
    bir kare de geçerli ölçüde olabilir.

    Mutlak tarihe bakmak kırılgan olurdu (depo kopyalanınca mtime sıfırlanır).
    Bunun yerine **aynı klasördeki kareler arasındaki yaş farkına** bakılıyor:
    hepsi tek bir `magaza_kare.py` koşumundan geliyorsa fark dakikalarla
    ölçülür. Haftaları bulan fark, klasörün karışık olduğunu söyler.

    Bilgi düzeyinde: sinyal kırılgan, yayını durdurmamalı — ama görünmeli.
    """
    ESIK = 7 * 24 * 3600.0
    for oyun_dizin in sorted((KOK / "games").iterdir()):
        kok_dizin = oyun_dizin / "store" / "screenshots"
        if not kok_dizin.is_dir():
            continue
        for dil_dizin in sorted(d for d in kok_dizin.iterdir() if d.is_dir()):
            if dil_dizin.name.startswith("_"):
                continue          # `_eski/` arşivi denetim dışı
            kareler = sorted(dil_dizin.glob("*.png"))
            if len(kareler) < 2:
                continue
            kapsam("magaza_tazeligi", len(kareler))
            yaslar = [k.stat().st_mtime for k in kareler]
            fark = max(yaslar) - min(yaslar)
            if fark > ESIK:
                gun = int(fark / 86400)
                bilgilendir(f"{oyun_dizin.name}/{dil_dizin.name} — kareler "
                            f"{gun} gün ara ile üretilmiş; klasörde bayat kare "
                            f"olabilir (`magaza_kare.py --dil {dil_dizin.name}` "
                            f"klasörü baştan üretir)")


## YATAY OYUN SOL/SAĞ PAYI OKUYOR MU — karar verilebilir kısım, ayrı tutuldu
## ki KARŞI SINANABİLSİN (`--kendini-sina`). Gövdeye gömülü bir kural,
## çalıştığı görülmeden yalnız iddia edilmiş olur.
##
## `paylar()` bir `Vector4` döndürür (sol·üst·sağ·alt) ve sonucun atandığı
## değişkenin adı oyundan oyuna değişiyor (`_pay`, `_guvenli`) — ad KODDAN
## okunur, varsayılmaz.
def _yanlar_okunuyor_mu(govdeler: list[str]) -> bool:
    birlesik = "\n".join(govdeler)
    if "sol_bosluk(" in birlesik or "sag_bosluk(" in birlesik:
        return True
    adlar: set[str] = set()
    # `:=` VE TÜR BİLDİRİMİ DE EŞLEŞMELİ. İlk yazımım yalnız düz `=` görüyordu;
    # karşı sınama yakaladı: `var _pay := SAFE_AREA.paylar(self)` — GDScript'in
    # EN YAYGIN biçimi — hiç eşleşmiyordu. Gerçek dosyalarda düz `=` kullanıldığı
    # için denetim "çalışıyor" görünürdü ve `:=` kullanan yeni bir oyun yanlış
    # yere kusurlu damgalanırdı. Sınanmamış bir kural, çalıştığını yalnız iddia
    # eder.
    for m in re.finditer(r"(\w+)\s*(?::\s*\w*)?\s*=\s*[\w.]*paylar\s*\(",
                         birlesik):
        adlar.add(m.group(1))
    for ad in adlar:
        if re.search(r"\b%s\.(x|z)\b" % re.escape(ad), birlesik):
            return True
    return False


def kendini_sina() -> int:
    """Nöbetçiler gerçekten ateşliyor mu? Kusuru kurup düştüğünü gör."""
    durumlar = [
        ("yan payı okunuyor (.x)",
         ["var _pay := SAFE_AREA.paylar(self)", "k.position.x = _pay.x + 8.0"], True),
        ("yan payı okunuyor (.z, başka ad)",
         ["_guvenli = SAFE_AREA.paylar(self)", "w -= _guvenli.z"], True),
        ("yardımcıyla okunuyor",
         ["var s := SafeArea.sol_bosluk(self)"], True),
        ("İHLAL: yalnız üst okunuyor",
         ["var _pay := SAFE_AREA.paylar(self)", "k.position.y = _pay.y + 8.0"], False),
        ("İHLAL: pay alınmış hiç okunmamış",
         ["var _pay := SAFE_AREA.paylar(self)"], False),
    ]
    kotu = 0
    # ── ARENA KAPAĞI NÖBETÇİSİ ─────────────────────────────────────────
    # Bu nöbetçi BUGÜN yeşil (kapak 9, eksik 0) ve sınanmamış bir yeşil
    # bilgi taşımaz. Kapak kaldırıldığında ateşlediği ÖLÇÜLDÜ:
    #     kapak  9 → 0 eksik · 10 → 35 · 19 → 350 · 39 → 1030 · 79 → 2350
    # Aşağıdaki sınama kapak AYRIŞTIRICISINI doğrular; kapak okunamazsa
    # denetim koruma sağlamadığını kendisi bildirir (hata verir).
    print("[kapı] KARŞI SINAMA — bibo-bash arena kapağı ayrıştırıcısı")
    import re as _re

    def _kapak_coz(metin: str) -> int:
        d = []
        m = _re.search(r'arena_index\s*=\s*clampi\(.*,\s*0\s*,\s*(\d+)\s*\)', metin)
        if m:
            d.append(int(m.group(1)))
        m2 = _re.search(r'\bai\s*=\s*mini\(\s*ai\s*\+\s*1\s*,\s*(\d+)\s*\)', metin)
        if m2:
            d.append(int(m2.group(1)))
        return max(d) if d else -1

    for ad, metin, bek in [
        ("bugünkü kapak (9)",
         "\tarena_index = clampi(int(x), 0, 9)\n\tai = mini(ai + 1, 9)", 9),
        ("kapak kaldırılmış (79)",
         "\tarena_index = clampi(int(x), 0, 79)\n\tai = mini(ai + 1, 79)", 79),
        ("iki kapak farklı — YÜKSEĞİ geçerli",
         "\tarena_index = clampi(int(x), 0, 9)\n\tai = mini(ai + 1, 39)", 39),
        ("kapak yok — denetim kendini geçersiz ilan etmeli",
         "\tarena_index = 0", -1),
    ]:
        olan = _kapak_coz(metin)
        iyi = olan == bek
        print("  %-46s bekle=%-4s sonuc=%-4s %s" % (ad, bek, olan, "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1
    # Gerçek dosyada bugün 9 olmalı; değilse ya kapak kalktı ya ayrıştırıcı bozuldu.
    _gercek = _bash_kapak()
    print("  %-46s bekle=9    sonuc=%-4s %s"
          % ("depodaki gerçek kapak", _gercek, "✓" if _gercek == 9 else "⚠ DEĞİŞMİŞ"))

    print("[kapı] KARŞI SINAMA — QA kancası nöbetçisi")
    for ad, satir, bekle in [
        ("İHLAL: korumasız kanca",
         '\tvar s := OS.get_environment("NH_SEED")', True),
        ("korumalı: aynı satırda is_debug_build",
         '\tvar s := (OS.get_environment("NH_SEED") if OS.is_debug_build() else "")', False),
        ("YORUM: kancayı AÇIKLAYAN künye kusur değildir",
         '\t# depodaki `OS.get_environment("NH_QA_AIM")` türü kancaların', False),
        ("YORUM: ## ile başlayan künye de kusur değildir",
         '## `OS.get_environment("TUMBLE_COURSE")` bölümleri kalıcı açıyor', False),
        ("kanca adı geçmeyen satır",
         '\tvar s := OS.get_environment("PATH")', False),
    ]:
        sonuc = _qa_kanca_korumasiz(satir)
        iyi = sonuc == bekle
        print("  %-46s bekle=%-5s sonuc=%-5s %s"
              % (ad, bekle, sonuc, "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1

    # ── GİZLİLİK KAPSAMI NÖBETÇİSİ ─────────────────────────────────────────
    #
    # NEDEN SONRADAN EKLENDİ: `denetim_gizlilik_kapsami` 2026-11-20'de kapıya
    # girdi ve SINANMADI. Sınanmamış yeşil bilgi taşımaz: ertesi gün karşıt
    # test, nöbetçinin adı belgenin TAMAMINDA aradığını gösterdi — ve
    # belgedeki HTML künyeleri, kapsamdan düşmüş oyunların adını zaten
    # taşıdığı için kusur görünmez oluyordu (ayrıntı denetimin künyesinde).
    # Aşağıdaki sınama o yolu kapatır: blok ayrıştırıcısı artık hem bugünkü
    # biçimde hem de kusur biçiminde ölçülüyor.
    print("[kapı] KARŞI SINAMA — gizlilik kapsamı ayrıştırıcısı")
    _bugun = ("# Başlık\n\n"
              "**Kapsam:** Card Royale · Aurora 2048 ·\n"
              "Payanda · İlmek\n"
              "**Sürüm:** 1.3.0 · **Son güncelleme:** 2026-11-20\n\n"
              "<!-- `İlmek` kapsam satırında YOKTU; bugün eklendi. -->\n")
    _kusur = _bugun.replace("Payanda · İlmek", "Payanda")
    for ad, metin, aranan, bekle in [
        ("bugünkü biçim — ilk satırdaki ad bulunur", _bugun, "Card Royale", True),
        ("bugünkü biçim — DEVAM satırındaki ad bulunur", _bugun, "İlmek", True),
        ("blok `**Sürüm:**` satırında BİTER", _bugun, "1.3.0", False),
        ("KUSUR BİÇİMİ: ad yalnız künyede — kapsamda SAYILMAZ",
         _kusur, "İlmek", False),
        ("kusur biçiminde öteki adlar hâlâ bulunur", _kusur, "Payanda", True),
    ]:
        blok = _gizlilik_kapsam_blogu(metin)
        sonuc = blok is not None and aranan in blok
        iyi = sonuc == bekle
        print("  %-52s bekle=%-5s sonuc=%-5s %s"
              % (ad, bekle, sonuc, "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1
    for ad, metin in [("`**Kapsam:**` satırı yok", "# Başlık\n\nmetin\n"),
                      ("belge boş", "")]:
        blok = _gizlilik_kapsam_blogu(metin)
        iyi = blok is None
        print("  %-52s bekle=None  sonuc=%-5s %s"
              % (ad + " — kapı kendini geçersiz ilan etmeli",
                 "None" if blok is None else "blok", "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1
    # Gerçek belge: on bir oyunun hepsi kapsam BLOĞUNDA olmalı.
    _belge = KOK / "docs" / "PRIVACY_POLICY.md"
    if _belge.is_file():
        _blok = _gizlilik_kapsam_blogu(
            _belge.read_text(encoding="utf-8", errors="ignore"))
        _yok = []
        for _oyun in OYUNLAR:
            _on = KOK / "games" / _oyun / "export_presets.cfg"
            _ad = ""
            if _on.is_file():
                for _s in _on.read_text(encoding="utf-8",
                                        errors="ignore").splitlines():
                    if _s.startswith("package/name="):
                        _ad = _s.split("=", 1)[1].strip().strip('"')
                        break
            if not _ad or _blok is None or _ad not in _blok:
                _yok.append(_oyun)
        print("  %-52s bekle=0     sonuc=%-5s %s"
              % ("depodaki gerçek belge — kapsam dışı oyun sayısı",
                 len(_yok), "✓" if not _yok else "✗ " + ", ".join(_yok)))
        if _yok:
            kotu += 1

    print("[kapı] KARŞI SINAMA — güvenli alan nöbetçisi")
    for ad, govde, bekle in durumlar:
        sonuc = _yanlar_okunuyor_mu(govde)
        iyi = sonuc == bekle
        print("  %-36s bekle=%-5s sonuc=%-5s %s"
              % (ad, bekle, sonuc, "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1

    # ── SALON YÜZEYİ NÖBETÇİSİ ─────────────────────────────────────────────
    #
    # NEDEN SONRADAN EKLENDİ: `denetim_salon_yuzeyi` 2026-10-23'te kapıya
    # bağlandı ama karşı sınaması YAZILMADI; `main()`in kendi künyesi
    # (STUDYO_STANDARDI §0.9) "nöbetçilerin ateşlediğini kanıtlamadan asıl
    # taramanın 'geçti'si bilgi taşımaz" diyor. O denetim bu depoda sekiz
    # salonun yüzey kimliğinin ekrana ulaşmasının TEK bekçisi — 230 satırlık
    # `YuzeyAlani` ikizi kaldırıldığında (2026-10-30) başka bekçi kalmadı.
    # Sınanmamış tek bekçi, bekçisizlikten ayırt edilemez.
    #
    # SEKİZ SALON · SEKİZ DAL: gerçek tablonun kendisi de bir durum olarak
    # koşulur, çünkü nöbetçinin YANLIŞ ALARM vermediği de kanıtlanmalı.
    sekiz = [(f"s{i}", str(i)) for i in range(8)]
    dal8 = "\n".join(f"\tif (kind == {i}) {{ return 0.0; }}" for i in range(1, 8))
    tam = "uniform int pattern : hint_range(0, 7) = 0;\n" + dal8
    yuzey_durumlar = [
        # (ad, salonlar, shader metni, bekle_eksik, bekle_kelepce)
        ("sekiz salon · sekiz dal · range 0-7", sekiz, tam, 0, False),
        ("İHLAL: 6 ve 7 dalı yok (2026-10-23 kusuru)", sekiz,
         "uniform int pattern : hint_range(0, 7) = 0;\n"
         + "\n".join(f"\tif (kind == {i}) {{ return 0.0; }}" for i in range(1, 6)),
         2, False),
        ("İHLAL: dal var ama hint_range(0, 5) kelepçesi", sekiz,
         "uniform int pattern : hint_range(0, 5) = 0;\n" + dal8, 0, True),
        ("İHLAL: hiç dal yok — hepsi varsayılana düşer", sekiz,
         "uniform int pattern : hint_range(0, 7) = 0;", 7, False),
        ("dal fazlası sorun değil (9 dal, 8 salon)", sekiz,
         "uniform int pattern : hint_range(0, 8) = 0;\n" + dal8
         + "\n\tif (kind == 8) { return 0.0; }", 0, False),
    ]
    print("[kapı] KARŞI SINAMA — salon yüzeyi nöbetçisi")
    for ad, salonlar, metin, bek_eksik, bek_kelepce in yuzey_durumlar:
        eksik, kelepce, _dallar = _yuzey_bosluklari(salonlar, metin)
        iyi = len(eksik) == bek_eksik and (kelepce >= 0) == bek_kelepce
        print("  %-42s eksik=%d/%d kelepçe=%-5s %s"
              % (ad, len(eksik), bek_eksik, kelepce >= 0, "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1

    # ── İZİN BEYANI NÖBETÇİSİ ──────────────────────────────────────────────
    #
    # Bu nöbetçi 2026-10-31'de, gizlilik metninin VAR OLDUĞUNU SÖYLEDİĞİ ama
    # olmayan bir denetim yüzünden yazıldı. Sınanmamış hâliyle bırakmak aynı
    # hatayı tekrarlamak olurdu: metin yine var olmayan bir güvenceye
    # dayanırdı. Durumlar hem yakalamayı hem YANLIŞ ALARM VERMEMEYİ sınar.
    # ÖRNEK METİN GERÇEK BELGENİN BİÇİMİNİ TAŞIR (ölçüldü 2026-11-21):
    # gerçekten talep edilen izin KESME İŞARETLERİ arasında yazılıyor
    # (`VIBRATE`), reddedilen izinler ise DÜZ SÖZCÜKLE ("internet
    # bağlantısı istemezler", "No camera ... is requested"). Örnek metin
    # eskiden ikisini de düz yazıyordu — yani ölçütün kendisi, çözümün
    # gerçek biçimini tanımıyordu.
    metin_ornek = ("- Android paketleri **tek bir izin** talep eder: "
                   "`VIBRATE` (titreşim).\n"
                   "Oyunlar internet bağlantısı istemezler; kamera, konum, "
                   "rehber, depolama ya da mikrofon izni talep edilmez.\n"
                   "<!-- Reklam eklenirse `INTERNET` ve `ACCESS_NETWORK_STATE` "
                   "gerekir; o gün bu metin güncellenmeli. -->")
    izin_durumlar = [
        ("beyan tam (`VIBRATE`)", {"x": ["VIBRATE"]}, metin_ornek, 0),
        ("küçük harf ön ayarda da tutar", {"x": ["vibrate"]}, metin_ornek, 0),
        ("İHLAL: beyan edilmemiş izin", {"x": ["ACCESS_FINE_LOCATION"]},
         metin_ornek, 1),
        ("İHLAL: iki oyunda birden",
         {"x": ["RECORD_AUDIO"], "y": ["ACCESS_FINE_LOCATION"]}, metin_ornek, 2),
        # ── İKİ YENİ KÖR NOKTA (ikisi de gerçek belgede ÖLÇÜLDÜ) ──────────
        ("İHLAL: İNKÂR cümlesi beyan değildir (internet)",
         {"x": ["INTERNET"]}, metin_ornek, 1),
        ("İHLAL: İNKÂR cümlesi beyan değildir (kamera)",
         {"x": ["CAMERA"]}, metin_ornek, 1),
        ("İHLAL: yalnız HTML künyesinde geçen izin",
         {"x": ["ACCESS_NETWORK_STATE"]}, metin_ornek, 1),
        ("izin yoksa bulgu da yok", {}, metin_ornek, 0),
        ("İHLAL: metin boş, izin var", {"x": ["VIBRATE"]}, "", 1),
        ("İHLAL: metnin TAMAMI künye — yayımlanan kısım boş",
         {"x": ["VIBRATE"]}, "<!-- `VIBRATE` talep edilir -->", 1),
    ]
    # ── MARKA NÖBETÇİSİ ────────────────────────────────────────────────────
    #
    # Bu nöbetçi İKİ KEZ aynı biçimde kusurluydu ve ikisinde de yayın kapısı
    # SAHTE bir hukuki kusurla durdu:
    #   2026-08-29  marka "UNO"  ↔ İspanyolca "uno" (= bir)
    #   2026-11-08  marka "Spire" ↔ Fransızca "respirer" (= nefes almak)
    # İkisinde de künye düzeltmenin yapıldığını söylüyordu, kod yapmamıştı.
    # Karşı sınama artık HEM yanlış alarmı HEM gerçek yakalamayı sınıyor;
    # biri olmadan öteki anlamsızdır.
    marka_durumlar = [
        ("FR 'respirer' marka DEĞİL",
         '\t\t"briser la vue — passer derrière la crête et respirer",',
         "Spire", False),
        ("İsp. 'uno' marka DEĞİL",
         '\t"Cuatro huecos, en cada uno cabe una sola carta."', "UNO", False),
        ("'mesire' marka DEĞİL", '\t"akşam mesire yolu"', "Spire", False),
        ("GERÇEK tanımlayıcı yakalanır",
         '\tvar s := "res://scenes/Spire.tscn"', "Spire", True),
        ("GERÇEK okunur marka yakalanır",
         '\t"Slay the Spire benzeri"', "Slay the Spire", True),
        ("GERÇEK UNO tam sözcük yakalanır", '\t"UNO kuralları"', "UNO", True),
    ]
    print("[kapı] KARŞI SINAMA — marka nöbetçisi")
    for ad, sat, terim, bekle in marka_durumlar:
        g, i = _marka_dizeleri(sat, terim, terim in MARKALAR_TAM_KELIME)
        iyi = (g or i) == bekle
        print("  %-36s bekle=%-5s sonuc=%-5s %s"
              % (ad, bekle, (g or i), "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1

    print("[kapı] KARŞI SINAMA — izin beyanı nöbetçisi")
    for ad, izinler, metin, bek in izin_durumlar:
        bulunan = _beyan_edilmeyen_izinler(izinler, metin)
        iyi = len(bulunan) == bek
        print("  %-38s eksik=%d/%d %s" % (ad, len(bulunan), bek, "✓" if iyi else "✗"))
        if not iyi:
            kotu += 1
    return kotu


## ── İZİN BEYANI NÖBETÇİSİ ───────────────────────────────────────────────────
##
## NEDEN VAR: `docs/PRIVACY_POLICY.md` 2026-09-24'te YANLIŞ BEYANA döndü —
## dokunsal geri bildirim için sekiz oyunun ikişer Android ön ayarına
## `permissions/vibrate=true` eklendi, metin güncellenmedi. Bir tarama
## yakaladı. Metin o günden beri "`release_gate.denetim_izin_beyani` artık
## ikisini karşılaştırıyor — manifestteki izin metinde yazmıyorsa kapı durur"
## diyordu.
##
## ⚠ **ÖYLE BİR FONKSİYON YOKTU.** 2026-10-31'de ölçüldü: `grep -rn
## 'izin_beyani' tools/` → 0 eşleşme; 34 `denetim_` fonksiyonundan hiçbiri
## izin denetlemiyordu. Yani gizlilik metni, kendisini koruduğunu söylediği
## bekçiyi UYDURMUŞTU. Beyan doğruydu ama aynı hata bir daha yapılabilir ve
## yine hiçbir kapı görmezdi.
##
## Bu, deponun en pahalı kusur sınıfı: var olmayan bir nöbetçiye güvenmek.
## Fonksiyon şimdi gerçekten var.
##
## KARAR SAF BİR İŞLEVDE: gövdeye gömülü bir kural karşı sınanamaz.
def _canli_metin(metin: str) -> str:
    """HTML künyeleri çıkarılmış metin — yayımlanan belge bu kadarıdır.

    `<!-- ... -->` içindeki her şey oyuncuya ve mağaza incelemecisine
    GÖRÜNMEZ. Künyeyi beyan sayan bir denetim, kusuru ANLATAN notu kusurun
    YOKLUĞU sanır; bu depoda iki ayrı nöbetçide ölçüldü (bkz.
    `denetim_gizlilik_kapsami` ve `_beyan_edilmeyen_izinler` künyeleri).
    """
    return re.sub(r"<!--.*?-->", "", metin, flags=re.S)


def _beyan_edilmeyen_izinler(izinler: dict[str, list[str]], metin: str) -> list[str]:
    """{oyun: [izin...]} + gizlilik metni → beyan edilmeyen "oyun/izin" listesi.

    İzin BEYAN EDİLMİŞ sayılır ancak ve ancak adı, gizlilik belgesinin
    KÜNYESİZ (yayımlanan) kısmında KESME İŞARETLERİ ARASINDA geçerse:
    `` `VIBRATE` ``. Büyük-küçük harf önemsiz.

    ═══════════════════════════════════════════════════════════════════════
    NEDEN BU KADAR DAR — ÖLÇÜLDÜ (2026-11-21)
    ═══════════════════════════════════════════════════════════════════════
    Önceki sürüm adı belgenin TAMAMINDA, ham alt dize olarak arıyordu
    (`if izin.upper() not in ust`). İki yolla boşa düşüyordu:

    1· KÜNYE BEYAN SAYILIYORDU. `ACCESS_NETWORK_STATE` belgede YALNIZ bir
       HTML künyesinde geçiyor (reklam eklenirse ne olacağını anlatan not).
       Bir oyun o izni açsa kapı "beyan edildi" diyecekti — oysa yayımlanan
       politikada o izin HİÇ yazmıyor.

    2· İNKÂR CÜMLESİ BEYAN SAYILIYORDU — bu daha pahalısı. Belgenin canlı
       metni şöyle diyor:
           "...internet bağlantısı istemezler, reklam ve analitik içermezler."
           "No camera, location, contacts, storage, microphone ... is requested"
       Yani `INTERNET` ve `CAMERA` sözcükleri belgede GEÇİYOR ama tam tersini
       söyleyen cümlelerde. Bir oyun internet iznini açsa eski kapı onu
       "beyan edilmiş" sayar ve gerekçe olarak izni REDDEDEN cümleyi
       gösterirdi. Mağaza incelemesi ve KVKK açısından bu, beyanın
       bulunmaması ile aynı şeydir.

    ÖLÇÜM (aynı belge, künyeler çıkarılmış): kesme işaretli izin adı olarak
    yalnız `VIBRATE` geçiyor — ve depoda da 11/11 oyun yalnız `VIBRATE`
    talep ediyor. Yani bu kural bugünü doğru sayıyor ve yarın açılacak her
    yeni izin için ısırıyor. Künyesi `kendini_sina()` içinde sınanıyor.

    Kural neden "kesme işareti": belge GERÇEKTEN talep edilen izni kod
    gösterimiyle yazıyor (`VIBRATE`), inkâr cümlelerinde ise düz sözcük
    kullanıyor (camera, internet). Ayrım belgenin kendi yazım alışkanlığı
    değil, bilinçli bir biçim: izin adı bir Android SABİTİDİR.
    ═══════════════════════════════════════════════════════════════════════
    """
    eksik: list[str] = []
    kesmeli = {m.upper()
               for m in re.findall(r"`([A-Za-z_][A-Za-z0-9_]{2,})`",
                                   _canli_metin(metin))}
    for oyun in sorted(izinler):
        for izin in sorted(set(izinler[oyun])):
            if izin.upper() not in kesmeli:
                eksik.append(f"{oyun}/{izin}")
    return eksik

def denetim_paket_izinleri() -> None:
    """ÜRÜNÜN kendi izinleri — önayarın değil.

    ── NEDEN AYRI BİR DENETİM ────────────────────────────────────────────
    `denetim_izin_beyani` (yukarısı) `export_presets.cfg`'yi okur: yani
    BİZİM İSTEDİĞİMİZ izinleri. Paketlenen manifest başka bir şeydir —
    Gradle, Godot şablonunun ve her AndroidX kütüphanesinin manifestini
    BİRLEŞTİRİR. Bir şablon güncellemesi ya da yeni bir bağımlılık izin
    ekleyebilir ve önayar dosyası bunu hiç görmez.

    Ölçüldü (2026-11-08, ilk yayın AAB'si üretildiğinde): paket manifestinde
    `android.permission.DUMP` göründü ve bir an gerçek kusur sanıldı. Değilmiş:
    `uses-permission` DEĞİL, AndroidX `profileinstaller`ın kendi alıcısına
    koyduğu `android:permission=` KORUMASI — o alıcıyı yalnız DUMP yetkisi
    olan (kabuk/sistem) çağırabilsin diye. Yani izin İSTENMİYOR, veriliyor.
    Bu denetim o ayrımı yapar: yalnız `uses-permission` sayılır.

    ⚠ `android:permission=` ile `uses-permission` karıştırılırsa kapı sahte
    kusur üretir; düz metin araması tam olarak bunu yapıyordu.

    Yayın derlemesi yoksa denetim ATLANIR ve bunu SÖYLER — sessizce geçmez,
    çünkü "denetlenmedi" ile "temiz" aynı şey değildir.
    """
    kapsam("paket_izinleri")
    beyan = _beyan_edilen_izinler()
    hic = True
    for oyun in OYUNLAR:
        kok = KOK / "games" / oyun / "android" / "build" / "build" / "intermediates"
        if not kok.is_dir():
            continue
        adaylar = sorted(kok.glob("merged_manifest/*/*/AndroidManifest.xml"))
        if not adaylar:
            continue
        hic = False
        t = adaylar[-1].read_text(encoding="utf-8", errors="ignore")
        # YALNIZ `uses-permission` — `android:permission=` niteliği DEĞİL.
        paket = set(re.findall(r'<uses-permission\s+android:name="([^"]+)"', t))
        fazla = sorted(paket - beyan)
        if fazla:
            hata(f"{oyun}: paketlenen manifestte BEYAN EDİLMEYEN izin var: "
                 + " · ".join(fazla)
                 + ". Önayarda yok ama ürüne giriyor — bir şablon/kütüphane "
                   "eklemiş olmalı. Play Veri Güvenliği formu ÜRÜNE bakar.")
        else:
            bilgilendir(f"{oyun}: paket izinleri beyanla uyumlu "
                        f"({', '.join(sorted(paket)) or 'izin yok'})")
    if hic:
        bilgilendir("paket izinleri DENETLENMEDİ — hiçbir oyunda yayın "
                    "derlemesi yok. 'denetlenmedi' ile 'temiz' aynı şey "
                    "değildir; bir kez `--export-release` koşturulmalı.")


def _beyan_edilen_izinler() -> set:
    """`export_presets.cfg`'de true olan izinlerin tam Android adları."""
    beyan: set = set()
    for oyun in OYUNLAR:
        cfg = KOK / "games" / oyun / "export_presets.cfg"
        if not cfg.exists():
            continue
        for satir in cfg.read_text(encoding="utf-8", errors="ignore").splitlines():
            t = satir.strip()
            if t.startswith("permissions/") and t.partition("=")[2].strip().lower() == "true":
                ad = t.partition("=")[0].split("/", 1)[1].strip()
                beyan.add("android.permission." + ad.upper())
    return beyan


def denetim_izin_beyani() -> None:
    izinler: dict[str, list[str]] = {}
    for oyun in OYUNLAR:
        cfg = KOK / "games" / oyun / "export_presets.cfg"
        if not cfg.exists():
            continue
        bulunan: list[str] = []
        for satir in cfg.read_text(encoding="utf-8", errors="ignore").splitlines():
            t = satir.strip()
            if not t.startswith("permissions/"):
                continue
            ad, _, deger = t.partition("=")
            if deger.strip().lower() == "true":
                bulunan.append(ad.split("/", 1)[1].strip())
        if bulunan:
            izinler[oyun] = bulunan
        kapsam("izin_beyani", 1)

    pol = KOK / "docs" / "PRIVACY_POLICY.md"
    if not pol.exists():
        hata("izin beyanı: docs/PRIVACY_POLICY.md yok — izinler beyan edilemez")
        return
    metin = pol.read_text(encoding="utf-8", errors="ignore")

    eksik = _beyan_edilmeyen_izinler(izinler, metin)
    for e in eksik:
        hata(f"izin beyanı: `{e}` ön ayarda AÇIK ama gizlilik metninde yazmıyor")
    if izinler:
        tum = sorted({i for v in izinler.values() for i in v})
        bilgilendir("izin beyanı: %d oyunda açık izin — %s (beyan: %s)"
                    % (len(izinler), ", ".join(tum),
                       "eksik %d" % len(eksik) if eksik else "tam"))
    else:
        bilgilendir("izin beyanı: hiçbir oyunda açık Android izni yok")


def denetim_ucgen_butcesi() -> None:
    """Kahraman karakterlerin üçgen bütçesi (STUDYO_STANDARDI §5).

    KAPIYA NEDEN BAĞLANDI: `tools/qa/ucgen.py` 2026-10-11'de yazıldı ama
    kimsenin koşmadığı bir kapı kapı değildir. Burada koşuyor.

    YALNIZ ÜST SINIR ENGELLER. İlk ölçümde 39 kahraman modelinin 39'u da
    alt sınırın altında çıktı (72 üçgen — blocky rig) ve bu bir varlık
    kusuru değil, eşiğin bu sanat yönüne kurulmamış olması (bkz.
    STUDYO_STANDARDI §0.13 ve KALAN_ISLER 0z-nn). Toplu alt sapmayı kapıda
    hata saymak, bir sanat kararını yayın engeline çevirirdi.
    """
    yol = KOK / "tools" / "qa" / "ucgen.py"
    if not yol.is_file():
        hata("üçgen bütçesi denetimi YAPILAMADI — `tools/qa/ucgen.py` yok.")
        return
    sys.path.insert(0, str(KOK / "tools" / "qa"))
    try:
        import ucgen                                    # noqa: PLC0415
        s = ucgen.tara()
    except Exception as ex:
        hata(f"üçgen bütçesi denetimi ÇALIŞTIRILAMADI ({ex}) — "
             f"doğrulamadan kapı açılmaz.")
        return
    if s["dosya"] == 0:
        hata("üçgen bütçesi: HİÇ kahraman modeli bulunamadı — bu bir sonuç "
             "değil, ölçümün yapılmadığının itirafıdır.")
        return
    kapsam("ucgen", s["dosya"])
    for oyun, p2, n in s["ihlal"]:
        if n > ucgen.UST:
            hata(f"{oyun} — {p2}: {n} üçgen, üst sınır {ucgen.UST} aşıldı.")
    for y in s["okunamayan"]:
        hata(f"üçgen bütçesi: okunamayan kahraman modeli — {y}")
    alt = [x for x in s["ihlal"] if x[2] < ucgen.ALT]
    if alt and len(alt) == len(s["olculen"]):
        bilgilendir(f"üçgen bütçesi: ölçülen {len(alt)} modelin TAMAMI alt "
                    f"sınırın ({ucgen.ALT}) altında — eşik sorusu, varlık "
                    f"kusuru değil (STUDYO_STANDARDI §0.13).")
    elif alt:
        for oyun, p2, n in alt:
            hata(f"{oyun} — {p2}: {n} üçgen, alt sınır {ucgen.ALT} altında.")


def denetim_guvenli_alan() -> None:
    """Her oyun çentik/ana ekran çubuğu payını GERÇEKTEN uyguluyor mu?

    OLAY (§99–§100): `safe_area.gd` sekiz oyunun sekizinde de duruyordu ama
    yalnız dördü çağırıyordu — ve o dördü de sadece `ust_bosluk()` kullanıyordu.
    YATAY oyunlarda üst pay SIFIR; tehlike yanlarda (iPhone 18 Pro / iOS 27'de
    ölçüldü: sol 111.0, sağ 111.0, alt 35.8 tuval birimi). Yani "çentik payı
    var" diye yazılı kod, iki yatay oyunda hiçbir şey yapmıyordu.

    İki şey aranır:
      1. Oyunun kendi betiklerinde en az bir `paylar(` çağrısı var mı.
      2. YATAY bir oyun `paylar()` çağırıp SOL/SAĞ bileşenini hiç okumuyorsa
         pay alınmış ama kullanılmamıştır — tehlike tam oradadır.

    ── İKİNCİ DENETİM ÖLÜ KODDU (bulundu 2026-10-11) ───────────────────────
    Eski hâli `elif yatay and ust_only and not paylar:` idi. Hemen üstündeki
    `if not paylar:` o durumu ZATEN tüketiyor, yani `elif` dalı HİÇBİR ZAMAN
    çalışmıyordu. Künye "iki şey aranır" diyordu; aranan tek şey vardı.

    Yerine konan denetim karar verilebilir: `paylar()` bir `Vector4` döndürür
    (sol·üst·sağ·alt). Yatay bir oyun onu alıp yalnız `.y` (üst) okuyorsa —
    ki yatayda üst pay sıfırdır — sol/sağ kenar korumasız demektir.

    BUGÜN ATEŞLEMİYOR ve bu bilerek: dört yatay oyunun dördü de `.x` ve `.z`
    okuyor (ölçüldü). Denetim bir GERİLEME NÖBETÇİSİ — kusuru bir daha
    sessizce geri getirmemek için var. Karşı sınaması `--kendini-sina`.

    Statik denetimin sınırı açık: çağrının DOĞRU YERDE olduğunu kanıtlamaz.
    Onu kare doğrular (`tools/qa/ios_sim.py` + ekran görüntüsü). Buradaki
    denetim yalnız "hiç çağrılmıyor" durumunu bir daha sessizce geri
    getirmemek için var.
    """
    for oyun in OYUNLAR:
        kok = KOK / "games" / oyun
        pg = kok / "project.godot"
        if not pg.is_file():
            continue
        metin = pg.read_text(encoding="utf-8")
        g = h = 0
        for satir in metin.splitlines():
            if satir.startswith("window/size/viewport_width="):
                g = int(satir.split("=")[1])
            elif satir.startswith("window/size/viewport_height="):
                h = int(satir.split("=")[1])
        yatay = g > h
        paylar = False
        yanlar = False
        # `paylar()` sonucunun atandığı değişken oyundan oyuna değişiyor
        # (`_pay`, `_guvenli`); adı KODDAN okunur, varsayılmaz.
        govdeler: list[str] = []
        for gd in kok.glob("scripts/**/*.gd"):
            icerik = gd.read_text(encoding="utf-8", errors="ignore")
            govdeler.append(icerik)
            if "paylar(" in icerik:
                paylar = True
            if "sol_bosluk(" in icerik or "sag_bosluk(" in icerik:
                yanlar = True
        if not yanlar:
            yanlar = _yanlar_okunuyor_mu(govdeler)
        if not paylar:
            hata(f"{oyun} — hiçbir betik `SafeArea.paylar()` çağırmıyor; "
                 f"çentik ve ana ekran çubuğu payı uygulanmıyor demektir.")
        elif yatay and not yanlar:
            hata(f"{oyun} — YATAY oyun `paylar()` çağırıyor ama SOL/SAĞ "
                 f"bileşenini (`.x` / `.z` ya da `sol_bosluk()` / "
                 f"`sag_bosluk()`) hiç okumuyor; yatayda üst pay 0'dır, "
                 f"tehlike yan kenarlardadır — pay alınmış ama kullanılmamış.")
        kapsam("guvenli_alan")



# ── BIBO-BASH ARENA KAPAĞI ────────────────────────────────────────────────
TR_HARF_SETI = set("ıİğĞşŞçÇöÖüÜ")


def _bash_sozluk() -> set:
    """bibo-bash'in çeviri anahtarları (ui.csv + loc.gd)."""
    anahtarlar: set = set()
    kok = KOK / "games" / "bibo-bash"
    csv_yol = kok / "locale" / "ui.csv"
    if csv_yol.is_file():
        with csv_yol.open(encoding="utf-8") as fh:
            for satir in csv.reader(fh):
                if satir:
                    anahtarlar.add(satir[0])
    for loc in kok.rglob("loc.gd"):
        anahtarlar |= set(re.findall(
            r'"((?:[^"\\]|\\.)*)"\s*:',
            loc.read_text(encoding="utf-8", errors="ignore")))
    return anahtarlar


def _bash_kapak() -> int:
    """Kampanyanın ulaşabildiği EN YÜKSEK arena indeksi (-1 = bulunamadı)."""
    f = KOK / "games" / "bibo-bash" / "scripts" / "main.gd"
    if not f.is_file():
        return -1
    t = f.read_text(encoding="utf-8")
    deger = []
    # ⚠ `[^,]+` KULLANMA: ilk argüman `int(SaveBus.get_value("bash_arena",
    # arena_index))` biçiminde ve İÇİNDE VİRGÜL var; dar kalıp eşleşmez,
    # kapak 0 okunur ve denetim sessizce yanlış sayı üretir (2026-11-08'de
    # "10 arena" yerine "1 arena" dedi). Açgözlü `.*` son iki argümana
    # kadar gider.
    m = re.search(r'arena_index\s*=\s*clampi\(.*,\s*0\s*,\s*(\d+)\s*\)', t)
    if m:
        deger.append(int(m.group(1)))
    m2 = re.search(r'\bai\s*=\s*mini\(\s*ai\s*\+\s*1\s*,\s*(\d+)\s*\)', t)
    if m2:
        deger.append(int(m2.group(1)))
    return max(deger) if deger else -1


def denetim_bash_arena_kapagi() -> None:
    """Arena kapağı kalkarsa ÇEVRİLMEMİŞ görev metni ekrana çıkar mı?

    ── NEDEN VAR ─────────────────────────────────────────────────────────
    `denetim_veri_cevirisi` bibo-bash için "2648 veri dizesi Türkçe görünüyor
    ama sözlükte yok" diyor ve bunu BİLGİ olarak veriyor — doğru karar,
    çünkü bugün o dizelere hiç girilmiyor. Girilmemesinin sebebi künyede
    yazmıyordu ve 2026-11-08'de ölçüldü: kampanya **arena 9'da kilitli**
    (`main.gd` → `clampi(..., 0, 9)` ve `mini(ai + 1, 9)`), yani
    `arenas.json`taki 80 arenanın 70'i ve 1600 görevin 1400'ü hiç açılmıyor.

    Ölçüm arena bazında ayrıldığında bu birebir doğrulandı: ULAŞILIR 10
    arenanın 200 görevinde eksik dize **0** (400 name+brief dizesinin hepsi
    beş dilde ui.csv'de), ULAŞILMAZ 70 arenada **2350**.

    Yani bu bir "ölü veri" değil, KAPIYLA KAPATILMIŞ içerik — ve risk TERS
    yönde: `main.gd:224` `tr(String(mrow["name"]))` çağırıyor, Godot sözlükte
    olmayan anahtarı AYNEN döndürür. Kapağı kaldıran tek satırlık değişiklik,
    İngilizce cihazda 2350 Türkçe dizeyi ekrana basar ve bugün hiçbir kapı
    bunu görmez. `games/bibo-bash/tests/arena_yuva_check.gd` kapağın
    kalkacağını zaten yazıyor.

    Bu denetim o anı yakalar: kapak NEREDEYSE oraya kadar olan arenaların
    metni sözlükte OLMALI. Bugün yeşil; kapak kalktığı gün kırmızı.
    """
    kok = KOK / "games" / "bibo-bash"
    gorev_yol = kok / "data" / "content" / "campaign_missions.json"
    arena_yol = kok / "data" / "content" / "arenas.json"
    if not (gorev_yol.is_file() and arena_yol.is_file()):
        return
    kapsam("bash_arena_kapagi")
    kapak = _bash_kapak()
    if kapak < 0:
        hata("bibo-bash: kampanya arena kapağı main.gd'de BULUNAMADI — "
             "kapak kaldırıldıysa çevrilmemiş görev metni ekrana çıkabilir; "
             "bu denetim artık koruma sağlamıyor.")
        return
    try:
        arenalar = json.loads(arena_yol.read_text(encoding="utf-8")).get("arenas", [])
        gorevler = json.loads(gorev_yol.read_text(encoding="utf-8")).get("arenas", {})
    except (OSError, ValueError) as e:
        hata(f"bibo-bash: kampanya verisi okunamadı ({e})")
        return
    sozluk = _bash_sozluk()
    eksik: list = []
    for i, a in enumerate(arenalar):
        if i > kapak:
            break
        aid = str(a.get("id", ""))
        for g in (gorevler.get(aid) or []):
            for alan in ("name", "brief"):
                v = str(g.get(alan, ""))
                if len(v) > 2 and (set(v) & TR_HARF_SETI) and v not in sozluk:
                    eksik.append(f"{aid}/{alan}={v[:30]}")
    if eksik:
        hata(f"bibo-bash: arena kapağı {kapak}, yani {kapak + 1} arena "
             f"OYNANABİLİR — ama bu arenaların {len(eksik)} görev metni "
             f"sözlükte YOK. `tr()` anahtarı aynen döndürür: İngilizce "
             f"cihazda Türkçe metin görünür. Ör. " + " · ".join(eksik[:3]))
    else:
        bilgilendir(f"bibo-bash: arena kapağı {kapak} "
                    f"({kapak + 1}/{len(arenalar)} arena oynanabilir) — "
                    f"ulaşılabilir görev metinlerinin tamamı sözlükte.")


def denetim_veri_cevirisi() -> None:
    """`data/content/*.json` içindeki TÜRKÇE metinler sözlüğe girmiş mi?

    OLAY: bibo-bash'in kostüm paneli — ana menüden İKİ dokunuş ötede —
    İngilizce cihazda baştan sona Türkçeydi: "MAT KIZIL", "DOKUN → KUŞAN",
    "KİLİT: 250 STİL P.". Perk sütunu daha da kötüydü: "BALANCED" (sözlükte
    olan) ile "HIZ", "KOMBO", "MENZİL" (olmayan) YAN YANA duruyordu.

    Aynı sınıf bibo-dash'te de vardı: 24 karakterin 20'sinin yeteneği
    (`pasif_ad`) ve 24 binek adının hepsi. Kadro 6'dan 24'e çıkarken içerik
    veri dosyasına taşınmış, çeviri hattı geride kalmıştı.

    NEDEN HİÇBİR ARAÇ GÖRMEDİ: `anahtar.py` koddaki `tr("düz dize")`
    çağrılarını tarar, `i18n.py` sözlükleri karşılaştırır. Burada ekrana giden
    dize kodda değil JSON'da; `tr()`ye DEĞİŞKEN olarak geliyor. İkisi de
    doğru çalışıyordu ve ikisi de kör noktadaydı.

    ÖLÇÜT: veri dosyasındaki bir dize Türkçeye özgü harf içeriyorsa
    (ı İ ğ Ğ ş Ş ç Ç ö Ö ü Ü) ve o oyunun sözlüğünde anahtar olarak yoksa,
    ya çevrilmemiş ya da hiç görünmüyor demektir. İkisi de kayda değer:
    görünüyorsa kusur, görünmüyorsa ölü veri.

    Sonuç BİLGİ olarak verilir, kapıyı durdurmaz: bir dize sözlükte yoksa ya
    çevrilmemiştir ya da hiç görünmüyordur, ve bunu ayırmak KOD OKUMAYI
    gerektirir. 2026-09-24'te kalan beş kalemin her biri tek tek izlendi:

      bibo-bash    2648  arena/görev adları — hiçbir yerden ekrana gitmiyor
      card-royale    90  kart arkası adları — seçici arayüz henüz yok
      bibo-dash      43  engel adları + `gucler.json` (sözlük yükleniyor ama
                         `_gucler` HİÇ OKUNMUYOR — ölü veri)
      okey-classic   13  bot `etiket` alanı — kodda hiç kullanılmıyor
      night-hunt      8  `taktik` alanı — yalnız yorum satırlarında geçiyor

    Yani bugün hepsi ÖLÜ VERİ. Sayı BÜYÜRSE ya da bir kalem ekranda görünmeye
    başlarsa aynı izleme tekrarlanmalı; bu liste o zaman referans olur.
    """
    TR_HARF = set("ıİğĞşŞçÇöÖüÜ")
    for oyun_dizin in sorted((KOK / "games").iterdir()):
        icerik = oyun_dizin / "data" / "content"
        if not icerik.is_dir():
            continue
        anahtarlar: set = set()
        csv_yol = oyun_dizin / "locale" / "ui.csv"
        if csv_yol.exists():
            with csv_yol.open(encoding="utf-8") as fh:
                for satir in csv.reader(fh):
                    if satir:
                        anahtarlar.add(satir[0])
        for loc in oyun_dizin.rglob("loc.gd"):
            anahtarlar |= set(re.findall(
                r'"((?:[^"\\]|\\.)*)"\s*:',
                loc.read_text(encoding="utf-8", errors="ignore")))

        eksik: list = []

        def _gez(x) -> None:
            if isinstance(x, dict):
                for k, v in x.items():
                    if isinstance(v, str):
                        if len(v) > 2 and (set(v) & TR_HARF) and v not in anahtarlar:
                            eksik.append(f"{k}={v[:34]}")
                    else:
                        _gez(v)
            elif isinstance(x, list):
                for v in x:
                    _gez(v)

        for j in sorted(icerik.glob("*.json")):
            try:
                _gez(json.loads(j.read_text(encoding="utf-8")))
            except (OSError, ValueError):
                continue
        if eksik:
            bilgilendir(f"{oyun_dizin.name}: {len(eksik)} veri dizesi Türkçe "
                        f"görünüyor ama sözlükte yok — ör. " + " · ".join(eksik[:3]))


_OA = None


def _olu_anahtar():
    """`tools/qa/olu_anahtar.py`'yi tek sefer yükler (yorum soyucu için)."""
    global _OA
    if _OA is None:
        import importlib.util                             # noqa: PLC0415
        spec = importlib.util.spec_from_file_location(
            "olu_anahtar", KOK / "tools" / "qa" / "olu_anahtar.py")
        _OA = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(_OA)
    return _OA


def denetim_ses_bus_yonlendirme() -> None:
    """Her ses oynatıcısı DÜZENDE VAR OLAN bir bus'a mı gidiyor?

    KAPIYA NEDEN BAĞLANDI: 2026-10-23'e kadar altı bus tanımlıydı ve dördü
    (Ambiyans · Jingle · UI · Vox) hiç ses taşımıyordu — bütün oynatıcılar
    "Music" ya da "SFX"e gidiyordu. `bus.py --kapi` yine de yeşildi, çünkü o
    dosyaların LUFS'unu ölçer, oynatıcıların nereye gittiğini değil.

    BU DENETİM STATİK. Gerçek trafik ölçümü `tools/qa/bus_trafik.py`
    (gerçek girdiyle oynanan oturum, GUI gerektirir); burada ucuz olanı
    yapılır: koddaki her `bus = "X"` değişmezi o oyunun düzeninde var mı?
    Olmayan bir bus'a yazmak Godot'ta sesi sessizce Master'a düşürür ve
    ölçülmüş trim atlanır — hata vermez, test düşmez.
    """
    import re                                             # noqa: PLC0415
    # ── ÜÇ AYRI DESEN ─────────────────────────────────────────────────────
    # İlk sürüm yalnız (1)'e bakıyordu ve bu, 2026-10-23 yönlendirmesinin
    # GETİRDİĞİ yolların hiçbirini görmüyordu: yeni atamaların çoğu değişmez
    # dizgi değil, `SesBus.bus(...)` çağrısı. Daha kötüsü, bus'ı HİÇ
    # atanmamış bir oynatıcı — sessizce Master'a giden, trim'i ve kaydırıcıyı
    # tamamen atlayan asıl kusur sınıfı — hiçbir desene uymuyordu.
    DEGISMEZ = re.compile(r'\.bus\s*=\s*"([^"]+)"')
    DINAMIK = re.compile(r'\.bus\s*=\s*SesBus\.bus\(|SesBus\.yonlendir\(')
    # HERHANGİ: değişmez, SesBus çağrısı ya da bir DEĞİŞKEN — üçü de bilinçli
    # bir yönlendirmedir. `ses_katmani.gd` bus'ı parametreden atıyor
    # (`p.bus = bus`) ve ilk sürüm bunu "atamasız" sayıp sekiz yanlış alarm
    # üretti. Aranan kusur "hiç atama yok", "tanımadığım biçimde atama" değil.
    HERHANGI = re.compile(r'\.bus\s*=')
    YARAT = re.compile(r'\bAudioStreamPlayer(?:2D|3D)?\.new\(\)')
    sabit = dinamik = yarat = 0
    for g in sorted((KOK / "games").iterdir()):
        if not g.is_dir() or g.name == "Eski" or not (g / "project.godot").is_file():
            continue
        duzen = g / "default_bus_layout.tres"
        if not duzen.is_file():
            hata(f"{g.name}: `default_bus_layout.tres` yok — ses bus'ları "
                 f"ölçülmemiş, trim uygulanamaz.")
            continue
        # ── `&?` ŞART: Godot StringName'i `&"X"` olarak yazıyor ────────────────
        #
        # 2026-11-08: bu oturumda yapılan dışa aktarmalar sırasında Godot sekiz
        # oyunun `default_bus_layout.tres` dosyasını da yeniden serileştirdi ve
        # `bus/1/name = "SFX"` satırları `bus/1/name = &"SFX"` oldu. Kalıp eski
        # biçimi arıyordu, yani düzen BOŞ okundu — sonuç 14 SAHTE kusur
        # ("düzende OLMAYAN bus'a yazıyor ... Düzendekiler: " ve liste boş).
        #
        # Bu, deponun en sık kusur sınıfının bir örneği daha: ölçüt çözümün bir
        # biçimini tanıyıp ötekini kusur sayıyor. Üstelik yön tehlikeli olabilirdi
        # — düzen boş okunsaydı ve denetim "listede yoksa SORUN DEĞİL" yönünde
        # yazılmış olsaydı, kapı sessizce yeşil kalırdı.
        adlar = set(re.findall(r'bus/\d+/name = &?"([^"]+)"',
                               duzen.read_text(encoding="utf-8")))
        for gd in sorted(g.rglob("*.gd")):
            s = str(gd)
            if "/Eski/" in s or "/android/" in s:
                continue
            # addons TARANIYOR (ilk sürümde atlanıyordu): motor kodu da ses
            # çalıyor ve oradaki bir yanlış atama aynı zararı verir.
            try:
                ham = gd.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            # ⚠ YORUMLAR SOYULUR. İlk sürüm soymuyordu ve kendi künyemdeki
            # ÖRNEK (`## atamayı (ör. `_vox.bus = "Vox"`) ...`) dört oyunda
            # sahte bulgu üretti. Bu tuzak depoda İKİNCİ kez yaşandı —
            # `olu_anahtar.py` aynı kusuru `save_bus.gd` yorumundaki `owned`
            # örneğiyle çözmüştü. Onun çözücüsü tekrar yazılmadan kullanılıyor.
            metin = _olu_anahtar().yorumsuz(ham)
            for m in DEGISMEZ.finditer(metin):
                sabit += 1
                if m.group(1) not in adlar:
                    satir = metin[:m.start()].count("\n") + 1
                    hata(f"{g.name}: {gd.relative_to(g)}:{satir} — "
                         f'düzende OLMAYAN bus\'a yazıyor: "{m.group(1)}". '
                         f"Godot sesi Master'a düşürür, ölçülmüş trim atlanır. "
                         f"Düzendekiler: {', '.join(sorted(adlar))}")
            dinamik += len(DINAMIK.findall(metin))
            # YÖNLENDİRİLMEMİŞ OYNATICI: bir dosya oynatıcı yaratıyor ama o
            # dosyada ne değişmez atama ne de SesBus çağrısı varsa, yarattığı
            # her oynatıcı Master'a gider.
            n_yarat = len(YARAT.findall(metin))
            if n_yarat:
                yarat += n_yarat
                if not HERHANGI.search(metin) and not DINAMIK.search(metin):
                    satir = metin[:YARAT.search(metin).start()].count("\n") + 1
                    hata(f"{g.name}: {gd.relative_to(g)}:{satir} — "
                         f"{n_yarat} ses oynatıcısı yaratıyor ama HİÇBİRİNİN "
                         f"bus'ı atanmıyor; hepsi Master'a gider ve "
                         f"`default_bus_layout.tres`teki ölçülmüş trim ile "
                         f"ses ayarı kaydırıcısının ikisini de atlar.")
    if sabit == 0 and dinamik == 0:
        hata("ses bus yönlendirmesi: HİÇ bus ataması bulunamadı — bu bir "
             "sonuç değil, taramanın hiçbir şeye bakmadığının itirafıdır.")
        return
    kapsam("ses_bus", sabit + dinamik)
    bilgilendir(f"ses bus: {sabit} değişmez atama · {dinamik} SesBus çağrısı · "
              f"{yarat} oynatıcı yaratma yeri denetlendi")


def _yuzey_bosluklari(salonlar: list[tuple[str, str]],
                      shader_metni: str) -> tuple[list, int, list]:
    """Dalı olmayan salonlar · `hint_range` kelepçesi · mevcut dallar.

    SAF: dosya okumaz, `hata()` çağırmaz. Böylece KARŞI SINAMA kusuru elle
    kurup nöbetçinin ateşlediğini görebiliyor; `denetim_salon_yuzeyi`
    2026-10-23'te eklendiğinde bu ayrım yoktu ve denetim sınanamıyordu.
    """
    dallar = {0} | {int(k) for k in re.findall(r"if \(kind == (\d+)\)", shader_metni)}
    eksik = [(ad, int(y)) for ad, y in salonlar if int(y) not in dallar]
    azami = max((int(y) for _a, y in salonlar), default=0)
    m = re.search(r"uniform int pattern : hint_range\((\d+), (\d+)\)", shader_metni)
    kelepce = int(m.group(2)) if m and int(m.group(2)) < azami else -1
    return eksik, kelepce, sorted(dallar)


def denetim_salon_yuzeyi() -> None:
    """Her salonun yüzey deseninin gölgelendiricide bir DALI var mı?

    KAPIYA NEDEN BAĞLANDI (2026-10-23): `SALONLAR` sekiz salon tanımlayıp
    `yuzey` alanına 0–7 yazıyordu; `felt.gdshader::surface()` ise yalnız 0–5
    dalını taşıyordu. 6 ve 7 sessizce son `return`e, yani VARSAYILAN ÇUHAYA
    düşüyordu. Düşen iki salon kataloğun en üst iki ödülü: Kadife Gece
    (rozet 68) ve Neon Cam (rozet 90) — rozet 90'a kadar oynayan oyuncu
    başlangıç masasını görüyordu.

    Ne hata verir ne uyarı: değer uniform'a ulaşır, dal yoktur. Bu, bir üst
    katmanda 2026-10-01'de yakalanan kusurun (`set_shader_parameter` olmayan
    uniform'a sessizce yazıyor) tam kardeşi. Statik olarak ucuza denetlenir.
    """
    ts = KOK / "games" / "card-royale" / "scripts" / "systems" / "theme_store.gd"
    if not ts.is_file():
        hata("salon yüzeyi denetimi YAPILAMADI — `theme_store.gd` yok.")
        return
    salonlar = re.findall(r'\{"ad": "([^"]+)", "yuzey": (\d+)',
                          ts.read_text(encoding="utf-8"))
    if not salonlar:
        hata("salon yüzeyi: `SALONLAR` tablosu okunamadı — bu bir sonuç "
             "değil, taramanın hiçbir şeye bakmadığının itirafıdır.")
        return
    azami = max(int(y) for _a, y in salonlar)
    # ⚠ İKİ GÖLGELENDİRİCİ DE DENETLENİR. İlk sürüm yalnız `felt.gdshader`e
    # bakıyordu; `hub_bg.gdshader` AYNI `pattern` değerini alıyor ve o da 0–5
    # taşıyordu. Yani kapı TEMİZ derken aynı salon masada görünüp ana menüde
    # görünmüyordu. Bir kusuru düzeltince aynı deseni kardeş dosyada ara.
    bakilan = 0
    for sad in ("felt.gdshader", "hub_bg.gdshader"):
        sh = KOK / "games" / "card-royale" / "shaders" / sad
        if not sh.is_file():
            hata(f"card-royale: `{sad}` yok — salon yüzeyi denetlenemedi.")
            continue
        sht = sh.read_text(encoding="utf-8")
        eksik, kelepce, dallar = _yuzey_bosluklari(salonlar, sht)
        bakilan += len(salonlar)
        for ad, y in eksik:
            hata(f"card-royale: \"{ad}\" salonu yüzey {y} istiyor ama "
                 f"`{sad}` o dalı taşımıyor — yüzey sessizce varsayılan "
                 f"desene düşer, salonun kimliği o ekranda GÖRÜNMEZ. "
                 f"Mevcut dallar: {dallar}")
        if kelepce >= 0:
            hata(f"card-royale: `{sad}` içinde `pattern` hint_range(0, "
                 f"{kelepce}) ama salonlar {azami}'e kadar yüzey istiyor.")
    kapsam("salon_yuzeyi", bakilan)


def main() -> int:
    # KARŞI SINAMA AYRI KAPI: nöbetçilerin ateşlediğini kanıtlamadan asıl
    # taramanın "geçti"si bilgi taşımaz (bkz. STUDYO_STANDARDI §0.9).
    if "--kendini-sina" in sys.argv:
        k = kendini_sina()
        print("[kapı] -> %s" % ("TEMİZ" if k == 0 else "%d SINAMA DÜŞTÜ" % k))
        return 0 if k == 0 else 1
    for fn in (denetim_imzalama_parolasi, denetim_paket_iceriği,
               denetim_lisans_metni_pakette, denetim_android_sablonu,
               denetim_android_doku_ayari, denetim_motor_lisansi,
               denetim_yonelim, denetim_listeleme_dilleri,
               denetim_marka,
               denetim_gizlilik, denetim_gizlilik_kapsami,
               denetim_lisans_kaydi, denetim_servis_bayraklari,
               denetim_qa_kancalari, denetim_icerik_verisi,
               denetim_autowrap_sirasi, denetim_kok_sondalari,
               denetim_derleme, denetim_kurban_tasarimi,
               denetim_listeleme_uzunlugu,
               denetim_his_ve_icerik, denetim_bicim_belirtecleri,
               denetim_eksik_anahtar, denetim_yazitipi_kapsami,
               denetim_yabanci_ceviri, denetim_yazitipi_kaydi,
               denetim_magaza_gorselleri, denetim_uygulama_adi,
               denetim_hedef_sdk, denetim_veri_cevirisi,
               denetim_bash_arena_kapagi, denetim_paket_izinleri,
               denetim_guvenli_alan, denetim_magaza_tazeligi,
               denetim_ucgen_butcesi, denetim_ses_bus_yonlendirme,
               denetim_salon_yuzeyi, denetim_izin_beyani):
        # ── SESSİZ DENETİM BULGUDUR ───────────────────────────────────────
        #
        # 31 denetimin hiçbiri kaç adaya baktığını bildirmiyordu ve onlarca
        # tanesi dosya/klasör yoksa sessizce `continue`/`return` ediyor.
        # O durumda çıktı, her şeyin denetlendiği durumla BİREBİR AYNI:
        # `[kapı] tüm denetimler geçti · -> AÇIK`.
        #
        # Her denetime tek tek sayaç koymak 31 ayrı elle değişiklik demekti
        # ve her biri yanlış yere konabilirdi. Genel ve ucuz vekil: denetim
        # HİÇ İZ bırakmadıysa (ne hata, ne sahip işi, ne bilgi) o denetim
        # ya hiçbir şeye bakmadı ya da baktığını söylemiyor. İkisi de
        # raporlanmalı — "geçti" sanılmamalı.
        # KAPSAM KAYDI DA BİR İZDİR. İlk sürüm yalnız bulgulara bakıyordu;
        # sayaç eklenen bir denetim hiç kusur bulmadığında yine "sessiz"
        # sayılıyordu — oysa artık kaç adaya baktığını SÖYLÜYOR. Sessiz
        # listesi gerçekten konuşmayanlara daralsın ki okunur kalsın.
        _once = (len(sorunlar), len(sahip_isi), len(bilgi), sum(_KAPSAM.values()))
        fn()
        if (len(sorunlar), len(sahip_isi), len(bilgi),
                sum(_KAPSAM.values())) == _once:
            _SESSIZ.append(fn.__name__.replace("denetim_", ""))
    if _SESSIZ:
        print(f"[kapı] {len(_SESSIZ)} denetim HİÇ İZ BIRAKMADI — ne bulgu "
              f"ne kapsam bildirdi; 'geçti' sayma:")
        print("  " + " · ".join(_SESSIZ))
        print()
    if bilgi:
        print(f"[kapı] bilgi — {len(bilgi)} madde (yayını engellemez):")
        for b in bilgi[:14]:
            print(f"  · {b}")
        if len(bilgi) > 14:
            print(f"  · ... ve {len(bilgi) - 14} tane daha")
        print()
    if sorunlar:
        print(f"[kapı] {len(sorunlar)} KOD KUSURU — düzeltilmeli:")
        for x in sorunlar:
            print(f"  ✗ {x}")
        print()
    if sahip_isi:
        print(f"[kapı] {len(sahip_isi)} madde SENİ BEKLİYOR (kimse senin yerine dolduramaz):")
        for x in sahip_isi:
            print(f"  ▸ {x}")
        print()
    if sorunlar or sahip_isi or _SESSIZ:
        if _SESSIZ and not sorunlar and not sahip_isi:
            print("[kapı] tek sorun sessiz denetimler: doğrulanamayan şey 'geçti' sayılmaz")
        print("[kapı] -> DURDU")
        return 1
    if _KAPSAM:
        ozet = " · ".join(f"{k}={v}" for k, v in sorted(_KAPSAM.items()))
        print(f"[kapı] kapsam: {ozet}")
    print("[kapı] tüm denetimler geçti")
    print("[kapı] -> AÇIK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
