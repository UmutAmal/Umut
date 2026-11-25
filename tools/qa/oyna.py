#!/usr/bin/env python3
"""Umuty — İNSAN GİBİ OYNA VE GÖZLE (sözleşme §2.2'nin kendi başıma koşulabilen hâli).

Sahibi 2026-10-14: *"ben sana izlenen oturum veremem, bunu kendin yapabilmelisin,
bir insan gibi algıla izle hatta oyna."*

BU ARAÇ BİR ÖLÇÜM ARACI DEĞİL. Hüküm vermez, eşik tutmaz, PASS/FAIL yazmaz.
Tek işi **kanıt akışı üretmek**: gerçek dokunuş gönderir, sonucun karesini
alır, kareyi benim GÖREBİLECEĞİM boyuta indirir. Hükmü ben kendi gözümle
bakarak veririm.

AYRIM NEDEN ÖNEMLİ: deponun 44 ölçüm aracı *"kusur var mı"* sorusunu
cevaplıyor ve hepsi yeşilken oyun sıkıcı olabiliyor. O boşluk bir araç daha
yazmakla kapanmaz — kapanması için **bakmam** gerekiyor. Bu dosya bakmamı
mümkün kılar, bakmanın yerine geçmez.

DÖNGÜ — insanın yaptığının aynısı:
    kareye BAK  →  ne yapacağına KARAR VER  →  DOKUN  →  sonuca BAK
Her adımda kararı ben veririm. Önceden yazılmış dokunuş dizisi bu değildir;
o `play.py`dir ve oynanış hakkında hiçbir şey söylemez.

`play.py` İLE FARKI: orada girdi `Input.parse_input_event` ile motorun içine
basılır (masaüstü, sentetik). Burada dokunuş **cihazın kendi girdi hattından**
(`adb input`) geçer — yani oyun, insan parmağıyla ayırt edilemeyen bir olay
görür. Dokunma hedefi küçükse, buton görünmezse, HUD parmağın altında
kalıyorsa **burada çıkar, orada çıkmaz.**

DEĞİŞİM SAYISI BİR İPUCUDUR, HÜKÜM DEĞİL. Her kare için öncekinden ne kadar
farklı olduğu yazılır. "Dokundum ve hiçbir şey olmadı" oynatma testinin en
değerli gözlemidir ve nesnel olarak saptanabilir. Ama sayının küçük olması
"kusur" demek değildir (menüde bekleyen oyun doğru davranıyordur) ve büyük
olması "iyi" demek değildir (ekranın titremesi de büyük sayı verir).
SAYIYA DEĞİL KAREYE BAK.

Kullanım:
    python3 tools/qa/oyna.py --baslat bibo-market
    python3 tools/qa/oyna.py --eylem "bekle:2; dokun:540,1500; bekle:1; ekran"
    python3 tools/qa/oyna.py --izgara          # koordinat ızgarası bindirilmiş kare
    python3 tools/qa/oyna.py --kendini-sina
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import time
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))

ADB = Path.home() / "Library/Android/sdk/platform-tools/adb"

## ⚠ HEDEF CİHAZ AÇIKÇA VERİLİR. `adb`, listede birden çok cihaz varsa —
## biri `offline` OLSA BİLE — hedefsiz çalışmayı reddediyor ("more than
## one device/emulator"). Tek bir takılı emülatör bütün cihaz hattını
## kullanılamaz hâle getiriyordu (ölçüldü 2026-11-20). Künyesi
## `tools/qa/cihaz.py` içinde.
from cihaz import onek as _hedef  # noqa: E402
KOK = Path("/Volumes/ZA/.umuty-qa/oyna")       # önyükleme diski dar: depo dışı
BAKIS_GENISLIK = 620                            # bakacağım karenin genişliği
DURUM = KOK / "oturum.json"

PAKETLER = {
    "bibo-market": "com.umuty.bibomarket",
    "bibo-bash": "com.umuty.bibobash",
    "bibo-dash": "com.umuty.bibodash",
    "bibo-tumble": "com.umuty.bibotumble",
    "night-hunt": "com.umuty.nighthunt",
    "okey-classic": "com.umuty.okey",
    "aurora-2048": "com.umuty.aurora2048",
    "card-royale": "com.umuty.cardroyale",
    # ⚠ DOKUZUNCU VE ONUNCU OYUN LİSTEDE YOKTU. Listeye eklenmeyen oyun
    # bu araçla OYNANAMAZ — ve bu aracın bütün varlık sebebi "kapılar
    # yeşilken elle oynayıp bakmak" (`kapi-acik-yanilticidir`). Kapsam
    # dışı oyun, elle sınanmamış oyundur.
    "sudoku-mozaik": "com.umuty.mozaiksudoku",
    "payanda": "com.umuty.payanda",
    "ilmek": "com.umuty.ilmek",
}


# ── SAF MANTIK (sınanabilir, cihaz gerektirmez) ─────────────────────────

class EylemHatasi(ValueError):
    """Ayrıştırılamayan eylem. SESSİZCE YUTULMAZ: yanlış yazılmış bir
    dokunuş atlanırsa, hiç dokunmadan 'dokundum' sanırım."""


def eylem_ayristir(spec: str) -> list[tuple]:
    """"dokun:540,960; bekle:2" → [("dokun",540,960), ("bekle",2.0)]

    Tanınmayan hiçbir şeyi atlamaz — hata fırlatır."""
    out: list[tuple] = []
    for ham in spec.split(";"):
        p = ham.strip()
        if not p:
            continue
        if m := re.fullmatch(r"dokun\s*:\s*(-?\d+)\s*,\s*(-?\d+)", p):
            out.append(("dokun", int(m[1]), int(m[2])))
        elif m := re.fullmatch(r"uzun\s*:\s*(-?\d+)\s*,\s*(-?\d+)(?:@(\d+))?", p):
            out.append(("uzun", int(m[1]), int(m[2]), int(m[3] or 700)))
        elif m := re.fullmatch(
                r"surukle\s*:\s*(-?\d+)\s*,\s*(-?\d+)\s*>\s*(-?\d+)\s*,\s*(-?\d+)(?:@(\d+))?", p):
            out.append(("surukle", int(m[1]), int(m[2]), int(m[3]), int(m[4]), int(m[5] or 12)))
        elif m := re.fullmatch(
                r"kaydir\s*:\s*(-?\d+)\s*,\s*(-?\d+)\s*>\s*(-?\d+)\s*,\s*(-?\d+)(?:@(\d+))?", p):
            out.append(("kaydir", int(m[1]), int(m[2]), int(m[3]), int(m[4]), int(m[5] or 300)))
        elif m := re.fullmatch(r"bekle\s*:\s*([\d.]+)", p):
            out.append(("bekle", float(m[1])))
        elif m := re.fullmatch(r"bas\s*:\s*(-?\d+)\s*,\s*(-?\d+)", p):
            out.append(("bas", int(m[1]), int(m[2])))
        elif m := re.fullmatch(r"tasi\s*:\s*(-?\d+)\s*,\s*(-?\d+)", p):
            out.append(("tasi", int(m[1]), int(m[2])))
        elif m := re.fullmatch(r"birak\s*:\s*(-?\d+)\s*,\s*(-?\d+)", p):
            out.append(("birak", int(m[1]), int(m[2])))
        elif p == "ekran":
            out.append(("ekran",))
        elif p == "geri":
            out.append(("geri",))
        else:
            raise EylemHatasi(f"anlaşılmayan eylem: {p!r}")
    return out


def olcek(gen: int, yuk: int, hedef_gen: int = BAKIS_GENISLIK) -> tuple[int, int, float]:
    """Kareyi benim bakacağım boyuta indirir ve ÖLÇEĞİ döndürür.

    Ölçek kritik: ben küçültülmüş kareye bakıp koordinat söylüyorum, dokunuş
    ise CİHAZ koordinatında gidiyor. Ölçeği raporlamazsam her dokunuşum
    sistematik olarak yanlış yere gider ve sebebini göremem."""
    if gen <= 0 or yuk <= 0:
        raise ValueError("geçersiz kare boyutu")
    k = hedef_gen / gen
    return max(1, round(gen * k)), max(1, round(yuk * k)), k


def degisim_yuzdesi(a: bytes, b: bytes) -> float:
    """İki gri kare arasındaki ortalama mutlak fark, %0-100."""
    if not a or not b or len(a) != len(b):
        return 100.0
    return sum(abs(x - y) for x, y in zip(a, b)) / len(a) / 255.0 * 100.0


def surukle_yolu(x1: int, y1: int, x2: int, y2: int, adim: int = 10) -> list[tuple[int, int]]:
    """Gerçek parmak sürüklemesinin ara noktaları: BAS → n×HAREKET → BIRAK.

    NEDEN `input swipe` YETMEDİ (2026-10-14, bibo-market canlı oturumu):
    `swipe` ile çekilen hiçbir ürün yerinden oynamadı — boş hücreye bile.
    Dokunuş (`tap`) aynı oyunda sorunsuz çalışıyordu, yani olay oyuna
    ULAŞIYOR ama sürükleme tanınmıyordu. `motionevent` ile basma, hareket ve
    bırakma AYRI AYRI gönderilir; aradaki süre gerçek parmağınki gibi olur.

    Uç noktalar DAHİLDİR: ilk nokta basma, son nokta bırakma yeridir."""
    if adim < 2:
        raise ValueError("adım en az 2 olmalı (basma + bırakma)")
    return [(round(x1 + (x2 - x1) * i / (adim - 1)),
             round(y1 + (y2 - y1) * i / (adim - 1))) for i in range(adim)]


def etiketle(e: tuple) -> str:
    """Eylemi günlüğe yazılacak metne çevirir.

    İŞLEV OLARAK AYRI DURUYOR, sözlük literali olarak DEĞİL: sözlük
    literalindeki her değer peşin hesaplanır, dolayısıyla argümansız bir
    eylem (`("ekran",)`) gelince kullanılmayacak dalın `e[1]`i patlar.
    Bu kusur 2026-10-14'te ilk canlı koşuda çıktı; saf işlev olmadığı için
    kendini sınama onu göremiyordu."""
    ad = e[0]
    if ad == "dokun":
        return f"dokun {e[1]},{e[2]}"
    if ad == "uzun":
        return f"uzun bas {e[1]},{e[2]} ({e[3]} ms)"
    if ad == "surukle":
        return f"SÜRÜKLE {e[1]},{e[2]} → {e[3]},{e[4]} ({e[5]} adım)"
    if ad == "kaydir":
        return f"kaydır {e[1]},{e[2]} → {e[3]},{e[4]}"
    if ad == "bas":
        return f"BAS ve TUT {e[1]},{e[2]}"
    if ad == "tasi":
        return f"tutarken taşı {e[1]},{e[2]}"
    if ad == "birak":
        return f"BIRAK {e[1]},{e[2]}"
    if ad == "geri":
        return "geri tuşu"
    if ad == "ekran":
        return "(sadece kare)"
    return ad


# ── KENDİNİ SINAMA ──────────────────────────────────────────────────────

def kendini_sina() -> int:
    g = b = 0

    def s(ad, olan, bek):
        nonlocal g, b
        if olan == bek:
            g += 1
        else:
            b += 1
            print(f"  ✗ {ad}\n      olan={olan!r}\n      beklenen={bek!r}")

    def patlar(ad, fn):
        nonlocal g, b
        try:
            fn()
        except (EylemHatasi, ValueError):
            g += 1
            return
        b += 1
        print(f"  ✗ {ad}: hata fırlatmalıydı, fırlatmadı")

    s("dokun", eylem_ayristir("dokun:540,960"), [("dokun", 540, 960)])
    s("boşluklu dokun", eylem_ayristir(" dokun : 10 , 20 "), [("dokun", 10, 20)])
    s("kaydır varsayılan süre", eylem_ayristir("kaydir:1,2>3,4"),
      [("kaydir", 1, 2, 3, 4, 300)])
    s("kaydır verilen süre", eylem_ayristir("kaydir:1,2>3,4@800"),
      [("kaydir", 1, 2, 3, 4, 800)])
    s("uzun basma", eylem_ayristir("uzun:5,6@1200"), [("uzun", 5, 6, 1200)])
    s("dizi", eylem_ayristir("bekle:2; dokun:1,1; ekran; geri"),
      [("bekle", 2.0), ("dokun", 1, 1), ("ekran",), ("geri",)])
    s("boş parça atlanır", eylem_ayristir("ekran;;  ;ekran"), [("ekran",), ("ekran",)])

    # KARŞI SINAMA: yanlış yazılmış eylem sessizce atlanmamalı
    patrs = [("yazım hatası", "dokunn:1,2"), ("eksik koordinat", "dokun:540"),
             ("sayı değil", "bekle:abc"), ("uydurma eylem", "zıpla")]
    for ad, sp in patrs:
        patlar(ad, lambda sp=sp: eylem_ayristir(sp))

    s("etiket: dokun", etiketle(("dokun", 540, 960)), "dokun 540,960")
    s("etiket: kaydır", etiketle(("kaydir", 1, 2, 3, 4, 300)), "kaydır 1,2 → 3,4")
    s("etiket: ARGÜMANSIZ eylem patlamaz", etiketle(("ekran",)), "(sadece kare)")
    s("etiket: geri", etiketle(("geri",)), "geri tuşu")

    s("ön plan: yeni alan", on_plan_paketi(
        "topResumedActivity=ActivityRecord{1 u0 com.umuty.bibomarket/.GodotApp t1}"),
      "com.umuty.bibomarket")
    s("ön plan: okunamazsa BOŞ (oyun ön planda SAYILMAZ)",
      on_plan_paketi("alakasiz"), "")

    s("sürükle yolu uçları dahil", surukle_yolu(0, 0, 100, 0, 3),
      [(0, 0), (50, 0), (100, 0)])
    s("sürükle yolu adım sayısı", len(surukle_yolu(5, 5, 9, 9, 12)), 12)
    s("sürükle yolu köşegen biter", surukle_yolu(0, 0, 90, 30, 4)[-1], (90, 30))
    s("sürükle eylemi ayrıştırılır", eylem_ayristir("surukle:1,2>3,4@6"),
      [("surukle", 1, 2, 3, 4, 6)])
    s("sürükle varsayılan adım", eylem_ayristir("surukle:1,2>3,4")[0][5], 12)
    s("etiket: sürükle", etiketle(("surukle", 1, 2, 3, 4, 12)),
      "SÜRÜKLE 1,2 → 3,4 (12 adım)")

    s("bas eylemi", eylem_ayristir("bas:10,20"), [("bas", 10, 20)])
    s("tasi eylemi", eylem_ayristir("tasi:30,40"), [("tasi", 30, 40)])
    s("birak eylemi", eylem_ayristir("birak:50,60"), [("birak", 50, 60)])
    s("tut-bak-bırak dizisi", len(eylem_ayristir(
        "bas:1,1; tasi:2,2; ekran; birak:2,2")), 4)
    s("etiket: bas", etiketle(("bas", 1, 2)), "BAS ve TUT 1,2")

    # Test SABİTE bağlanır, sayıya değil: `BAKIS_GENISLIK` ayarlanabilir bir
    # tercih (yatay oyunlarda 440 çok küçüktü, 620 yapıldı) ve testin onu
    # dondurmaması gerekir. Sınanan şey ORAN KORUNUYOR MU.
    _g, _y, _k = olcek(1080, 1920)
    s("ölçek genişliği hedefe oturur", _g, BAKIS_GENISLIK)
    # TOLERANSLA sınanır: hedef boyut tam sayıya yuvarlanıyor, dolayısıyla
    # oran piksel altı sapar. Tam eşitlik istemek, var olmayan bir kusuru
    # kırmızı gösterirdi.
    s("ölçek en-boy oranını korur (±%0.5)",
      abs(_g / _y - 1080 / 1920) / (1080 / 1920) < 0.005, True)
    s("ölçek katsayısı tutarlı", round(_k, 5), round(BAKIS_GENISLIK / 1080, 5))
    _yg, _yy, _ = olcek(1920, 1080)   # YATAY da doğru olmalı
    s("yatay kare de hedef genişlikte", _yg, BAKIS_GENISLIK)
    s("yatay en-boy korunur (±%0.5)",
      abs(_yg / _yy - 1920 / 1080) / (1920 / 1080) < 0.005, True)
    patlar("tek adımlı sürükle reddedilir", lambda: surukle_yolu(0, 0, 1, 1, 1))
    patlar("sıfır boyut reddedilir", lambda: olcek(0, 100))

    s("aynı kare %0 değişim", degisim_yuzdesi(b"\x10\x20", b"\x10\x20"), 0.0)
    s("siyah→beyaz %100", degisim_yuzdesi(b"\x00", b"\xff"), 100.0)
    s("boyut uyuşmazlığı %100 (ölçülemeyen 'değişmedi' sayılmaz)",
      degisim_yuzdesi(b"\x00", b"\x00\x00"), 100.0)

    print(f"\nkendini sınama: {g} geçti, {b} düştü")
    return 0 if b == 0 else 1


# ── CİHAZ ───────────────────────────────────────────────────────────────

def sh(*a: str) -> subprocess.CompletedProcess:
    return subprocess.run([str(ADB), *_hedef(), *a], capture_output=True, text=True)


def on_plan_paketi(dumpsys: str) -> str:
    """Ön plandaki paket adı. Okunamazsa BOŞ döner; çağıran bunu
    'oyun ön planda' saymamalıdır."""
    import re as _re
    for alan in ("topResumedActivity", "mResumedActivity"):
        m = _re.search(alan + r"=ActivityRecord\{[^ ]+ \S+ ([\w.]+)/", dumpsys)
        if m:
            return m.group(1)
    return ""


def on_plan() -> str:
    return on_plan_paketi(sh("shell", "dumpsys", "activity", "activities").stdout)


def ekran_boyutu() -> tuple[int, int]:
    """Koordinat uzayı GERÇEK KAREDEN okunur, `wm size`'dan DEĞİL.

    NEDEN (2026-10-14, bibo-bash): `wm size` mantıksal dik ekranı bildiriyor
    (1080x1920) ama oyun YATAY çalışıyor ve kare 1920x1080 geliyor. İki uzay
    birbirinin devriği; `wm size`'a güvenen her koordinat 90 derece dönük
    gider. Bu, bibo-market'te bulduğum kusurun aynısıdır — bir yerde okunan
    değerle başka yerde kullanılan değerin AYRIŞMASI — ve bu kez kusur
    BENİM ARACIMDAYDI.

    Gördüğüm kare ile dokunduğum uzay aynı olmalı: ikisi de buradan gelir."""
    raw = subprocess.run([str(ADB), *_hedef(), "exec-out", "screencap", "-p"],
                         capture_output=True).stdout
    if raw[:4] != b"\x89PNG":
        raise RuntimeError("kare alınamadı — koordinat uzayı belirlenemez")
    import io
    return Image.open(io.BytesIO(raw)).size


def durum_oku() -> dict:
    return json.loads(DURUM.read_text()) if DURUM.exists() else {}


def durum_yaz(d: dict) -> None:
    DURUM.parent.mkdir(parents=True, exist_ok=True)
    DURUM.write_text(json.dumps(d, indent=1))


def kare_al(klasor: Path, n: int, izgara: bool, onceki_gri: bytes | None):
    raw = subprocess.run([str(ADB), *_hedef(), "exec-out", "screencap", "-p"],
                         capture_output=True).stdout
    if raw[:4] != b"\x89PNG":
        return None, onceki_gri, -1.0
    tam = klasor / f"ham-{n:03d}.png"
    tam.write_bytes(raw)
    im = Image.open(tam).convert("RGB")
    gw, gh, k = olcek(*im.size)
    kucuk = im.resize((gw, gh), Image.LANCZOS)
    if izgara:
        d = ImageDraw.Draw(kucuk)
        for i in range(1, 10):                       # cihaz koordinatı yazılı ızgara
            x = gw * i // 10
            y = gh * i // 10
            d.line([(x, 0), (x, gh)], fill=(255, 220, 0), width=1)
            d.line([(0, y), (gw, y)], fill=(255, 220, 0), width=1)
            d.text((x + 2, 2), str(round(im.size[0] * i / 10)), fill=(255, 220, 0))
            d.text((2, y + 2), str(round(im.size[1] * i / 10)), fill=(255, 220, 0))
    yol = klasor / f"k-{n:03d}.png"
    kucuk.save(yol)
    # ── SABİT AD: HER ZAMAN SON KARE ────────────────────────────────────
    # 2026-10-14'te bir kareyi adını TAHMİN EDEREK okudum; dosya bir saat
    # öncesindendi ve ekranda olmayan bir şeyi "gördüm". Birkaç adımı
    # olmayan bir çelişkiyi kovalayarak harcadım.
    #
    # Numaralı ad sırayı korur ama okunacak adı tahmine açar. `son.png`
    # tahmini ortadan kaldırır: bakılacak kare her zaman buradadır.
    kucuk.save(klasor / "son.png")
    tam.unlink()                                      # 1 MB ham kare tutulmaz
    gri = im.convert("L").resize((64, 114)).tobytes()
    fark = degisim_yuzdesi(onceki_gri, gri) if onceki_gri else -1.0
    # ── TABAN ÇAĞRILAR ARASINDA KORUNUR ─────────────────────────────────
    #
    # ÖNCEKİ KUSUR (bu araçta, 2026-10-15): her çağrının İLK karesi
    # "ilk kare" diye işaretleniyor ve karşılaştırma tabanı olmuyordu.
    # Yani bir toplu çağrının İLK EYLEMİNİN ETKİSİ HİÇ ÖLÇÜLMÜYORDU.
    #
    # Bu beni bu oturumda defalarca yanılttı: aurora'da tema panelini
    # açtım, araç "%0.0 değişim" dedi, ben "açılmadı" sandım — oysa panel
    # ilk karede ZATEN AÇIKTI ve ikinci kare onunla aynıydı.
    #
    # Taban artık oturum klasöründe duruyor; bir sonraki çağrının ilk
    # karesi öncekinin son karesiyle karşılaştırılır.
    (klasor / "_taban.gri").write_bytes(gri)
    return yol, gri, fark


def yakinlas(bolge: str, cikti: Path, hedef_gen: int = 520) -> Path | None:
    """Cihaz koordinatındaki bir dikdörtgeni TAM ÇÖZÜNÜRLÜKTEN kırpar.

    NEDEN GEREKLİ: 1080 piksel genişliği 440'a indirince ince hatalar
    (kesik ayak, iki nesnenin birbirine girmesi, okunmayan yazı) kaybolur.
    İnsan da bütüne bakıp sonra bir yere YAKLAŞIR; o ikinci bakış olmadan
    'baktım' demek, kareyi gördüm ama incelemedim demektir."""
    import re as _re
    m = _re.fullmatch(r"\s*(\d+),(\d+),(\d+),(\d+)\s*", bolge)
    if not m:
        raise ValueError(f"bölge 'x1,y1,x2,y2' olmalı: {bolge!r}")
    x1, y1, x2, y2 = (int(v) for v in m.groups())
    if x2 <= x1 or y2 <= y1:
        raise ValueError("bölge genişliği ve yüksekliği pozitif olmalı")
    raw = subprocess.run([str(ADB), *_hedef(), "exec-out", "screencap", "-p"],
                         capture_output=True).stdout
    if raw[:4] != b"\x89PNG":
        return None
    gecici = cikti.parent / "_ham.png"
    gecici.write_bytes(raw)
    im = Image.open(gecici).convert("RGB")
    x1, y1 = max(0, x1), max(0, y1)
    x2, y2 = min(im.size[0], x2), min(im.size[1], y2)
    kirp = im.crop((x1, y1, x2, y2))
    k = hedef_gen / kirp.size[0]
    kirp = kirp.resize((hedef_gen, max(1, round(kirp.size[1] * k))), Image.LANCZOS)
    kirp.save(cikti)
    kirp.save(cikti.parent / "son_yakin.png")   # bkz. `son.png` gerekçesi
    gecici.unlink()
    return cikti


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--baslat", default="")
    ap.add_argument("--eylem", default="")
    ap.add_argument("--izgara", action="store_true")
    ap.add_argument("--yakinlas", default="", metavar="x1,y1,x2,y2")
    ap.add_argument("--kendini-sina", action="store_true")
    a = ap.parse_args()
    if a.kendini_sina:
        return kendini_sina()

    if a.baslat:
        if a.baslat not in PAKETLER:
            print(f"✗ bilinmeyen oyun. Seçenekler: {', '.join(PAKETLER)}")
            return 1
        pkg = PAKETLER[a.baslat]
        klasor = KOK / f"{a.baslat}-{time.strftime('%Y%m%d-%H%M%S')}"
        klasor.mkdir(parents=True, exist_ok=True)
        sh("shell", "am", "force-stop", pkg)
        # `monkey` BU EMÜLATÖRDE SESSİZCE BAŞARISIZ (çıkış -5, ana ekranda kalır)
        # ve hiçbir hata döndürmez. 2026-10-14'te ilk canlı koşuda yakalandı:
        # araç "başlatıldı" yazdı, kare çekildi, ekranda Android ana ekranı
        # vardı. Doğrudan LAUNCHER aktivitesi çözülüp `am start` ile açılır.
        akt = sh("shell", "cmd", "package", "resolve-activity", "--brief",
                 "-c", "android.intent.category.LAUNCHER", pkg).stdout.strip().splitlines()
        hedef = next((x for x in akt if x.startswith(pkg + "/")), "")
        if not hedef:
            print(f"✗ {pkg} için LAUNCHER aktivitesi çözülemedi.")
            return 1
        sh("shell", "am", "start", "-n", hedef)
        time.sleep(7)
        # AÇILIŞ DOĞRULAMASI — başlatma komutunun başarılı GÖRÜNMESİ yetmez.
        on = on_plan()
        if on != pkg:
            print(f"✗ Oyun ön planda değil (ön planda: {on or 'okunamadı'}).")
            print("  Kare çekilmedi — ana ekranın karesi 'oturum' sayılmaz.")
            return 1
        durum_yaz({"oyun": a.baslat, "paket": pkg, "klasor": str(klasor), "n": 0})
        print(f"▶ {a.baslat} açıldı ve ön planda DOĞRULANDI → {klasor}")
        a.eylem = a.eylem or "ekran"

    if a.yakinlas:
        d0 = durum_oku()
        if not d0:
            print("✗ açık oturum yok.")
            return 1
        kl = Path(d0["klasor"])
        hedef = kl / f"yakin-{len(list(kl.glob('yakin-*.png'))) + 1:02d}.png"
        try:
            y = yakinlas(a.yakinlas, hedef)
        except ValueError as e:
            print(f"✗ {e}")
            return 1
        print(f"yakınlaştırıldı {a.yakinlas} → {y}" if y else "✗ kare alınamadı")
        return 0

    d = durum_oku()
    if not d:
        print("✗ açık oturum yok. Önce --baslat <oyun>")
        return 1
    klasor = Path(d["klasor"])
    n = d["n"]
    # Önceki çağrının son karesi taban olur (bkz. `kare_al` notu).
    _tb = klasor / "_taban.gri"
    gri = _tb.read_bytes() if _tb.exists() else None
    cw, ch = ekran_boyutu()
    gw, gh, k = olcek(cw, ch)
    yon = "YATAY" if cw > ch else "dikey"
    print(f"cihaz {cw}x{ch} ({yon}) → bakış {gw}x{gh} (ölçek {k:.3f})")
    print("KOORDİNATLAR CİHAZ UZAYINDA verilir.\n")

    try:
        eylemler = eylem_ayristir(a.eylem) or [("ekran",)]
    except EylemHatasi as e:
        print(f"✗ {e}\n  Hiçbir dokunuş gönderilmedi — yanlış eylem sessizce atlanmaz.")
        return 1

    for e in eylemler:
        ad = e[0]
        if ad == "dokun":
            sh("shell", "input", "tap", str(e[1]), str(e[2]))
        elif ad == "uzun":
            sh("shell", "input", "swipe", str(e[1]), str(e[2]), str(e[1]), str(e[2]), str(e[3]))
        elif ad == "surukle":
            yol = surukle_yolu(e[1], e[2], e[3], e[4], e[5])
            kom = [f"input motionevent DOWN {yol[0][0]} {yol[0][1]}"]
            kom += [f"input motionevent MOVE {x} {y}" for x, y in yol[1:-1]]
            kom.append(f"input motionevent UP {yol[-1][0]} {yol[-1][1]}")
            sh("shell", "; ".join(kom))
        elif ad == "kaydir":
            sh("shell", "input", "swipe", str(e[1]), str(e[2]), str(e[3]), str(e[4]), str(e[5]))
        elif ad in ("bas", "tasi", "birak"):
            # PARMAĞI EKRANDA TUTMAK — aksiyon oyunu bunsuz oynanamaz.
            # `surukle` bas-hareket-bırak'ı tek seferde yapar ve bıraktığı an
            # yön çubuğu merkeze döner; o yüzden "hareket ediyor muyum"
            # sorusu KARE ÇEKİLDİĞİNDE zaten bitmiş olur. Burada basma,
            # taşıma ve bırakma AYRI eylemlerdir: arada kare alınabilir.
            _ev = {"bas": "DOWN", "tasi": "MOVE", "birak": "UP"}[ad]
            sh("shell", f"input motionevent {_ev} {e[1]} {e[2]}")
        elif ad == "geri":
            sh("shell", "input", "keyevent", "4")
        elif ad == "bekle":
            time.sleep(e[1])
            continue
        time.sleep(0.6)
        n += 1
        yol, gri, fark = kare_al(klasor, n, a.izgara, gri)
        etiket = etiketle(e)
        fs = "taban yok" if fark < 0 else f"değişim %{fark:.1f}"
        # Oyun ön plandan düşerse (çökme, ana ekran, izin penceresi) kareler
        # dolu görünmeye devam eder. Her karede denetlenir — çünkü bu tam
        # olarak bu oturumun ilk dakikasında başıma geldi.
        simdi = on_plan()
        dis = "" if simdi == d["paket"] else f"  ⚠ OYUN DIŞI: {simdi or 'okunamadı'}"
        print(f"  {n:03d}  {etiket:<28} {fs:<16} {yol}{dis}")
        (klasor / "gunluk.txt").open("a").write(f"{n:03d}\t{etiket}\t{fs}{dis}\n")

    d["n"] = n
    durum_yaz(d)
    print(f"\n{len(eylemler)} eylem. ŞİMDİ KARELERE BAK — sayıya değil.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
