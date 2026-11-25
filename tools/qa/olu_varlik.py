#!/usr/bin/env python3
"""ÖLÜ VARLIK KAPISI — sevk edilen ama hiç kullanılmayan dosyalar.

NEDEN VAR
=========
2026-10-16 ölçümü: oyunların %3-23'ü dışındaki tüm varlıkları ölü ağırlık.
bibo-tumble 566 modelin **15'ini** kullanıyor (%3) · okey-classic 371 sesin
**11'ini** (%3) · card-royale'in `casino` klasörü **0/55** — kumarhane kart
oyununda. Toplam ~2.200 ölü dosya. APK'lar 80–144 MB; Ağustos yedeğindeki
aynı oyunlar 28–32 MB idi.

NASIL SAYAR
===========
Bir varlık, adı oyunun `.gd`/`.tscn`/`.json` dosyalarında geçiyorsa KULLANILIR
sayılır. Dinamik dizin taraması yok — doğrulandı: `DirAccess` yalnız `user://`
ve `assets/fonts` için kullanılıyor, model/ses klasörleri için hiç.

SİLMEZ, TAŞIR
=============
`--tasi` ölü dosyaları depo DIŞINDAKİ sahne kütüphanesine
(`/Volumes/ZA/.umuty-olu/<oyun>/`) taşır. Geri almak tek `mv`. Silmek geri
dönülemez ve bir varlığın gerçekten ölü olduğundan %100 emin olunamaz —
taşımak aynı kazancı verir, riski vermez.

KULLANIM
========
    python3 tools/qa/olu_varlik.py                 # rapor
    python3 tools/qa/olu_varlik.py bibo-tumble --tasi
    python3 tools/qa/olu_varlik.py --karsi-sinama  # kapı ne görüyor
"""
from __future__ import annotations

import json
import pathlib
import re
import shutil
import struct
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
DEPO = pathlib.Path("/Volumes/ZA/.umuty-olu")
VARLIK_UZANTI = {".glb", ".gltf", ".ogg", ".wav", ".mp3", ".png", ".jpg", ".hdr"}
# Bu klasörler ASLA ölü sayılmaz: mağaza/marka varlıkları koda referanssız kullanılır.
KORUNAN = ("/branding/", "/store/", "/fonts/", "/LICENSES/", "/Textures/")
HEDEF_ORAN = 0.80
## oyun → [(klasör, kullanılan, ölü)] — yolu kodda BİRLEŞTİRMEYLE kurulan
## klasörler. Sayıyı değiştirmez, raporda işaretlenir (bkz. `tara`).
BIRLESIK: dict = {}


def _model_bagimliliklari(kok: pathlib.Path) -> set:
    """Her modelin İÇİNDEN referans verdiği doku/tampon dosyaları.

    Bunlar kodda HİÇ geçmez — modelin kendi bağımlılığıdır. İlk sürüm
    bunları ölü sayıp taşıdı ve bibo-dash'in iki testi düştü
    (`billboardLow_tankcoBanner.png`: glb var, dokusu yok).

    ⚠ `.gltf` DE OKUNUR (2026-10-31). Önce yalnız `.glb` (tek dosya, gömülü
    JSON) ayrıştırılıyordu. AYRIK glTF'de (`.gltf` + `.bin` + `.png`) doku
    bağımlılığı aynı yerde — modelin JSON'unda — ama dosya düz metin olduğu
    için glb başlığı aranan döngü onu HİÇ görmüyordu. Depoda bugün tek örnek
    var (`bibo-dash/assets/models/humans/Superhero_Male_FullBody.gltf`) ve o
    model KULLANILMIYOR, yani bugün sahte bulgu üretmiyor — ama kullanılan
    bir ayrık glTF eklendiği gün `--tasi` dokularını depodan ÇIKARIR ve
    model dokusuz kalır. Düşen testle değil, BOZUK GÖRÜNTÜYLE anlaşılır.
    """
    out = set()
    for g in kok.rglob("*.gltf"):
        try:
            j = json.loads(g.read_text(errors="ignore"))
        except Exception:
            continue
        for alan in ("images", "buffers"):
            for im in j.get(alan, []):
                u = im.get("uri")
                if u and not u.startswith("data:"):
                    out.add((g.parent / u).resolve())
    for g in kok.rglob("*.glb"):
        try:
            ham = g.read_bytes()
            if len(ham) < 12:
                continue
            sihir, _v, uz = struct.unpack_from("<III", ham, 0)
            if sihir != 0x46546C67:
                continue
            off = 12
            j = None
            while off + 8 <= min(uz, len(ham)):
                cl, ct = struct.unpack_from("<II", ham, off)
                if ct == 0x4E4F534A:
                    j = json.loads(ham[off + 8:off + 8 + cl].decode("utf-8", "ignore"))
                    break
                off += 8 + cl
            if not j:
                continue
            for im in j.get("images", []):
                u = im.get("uri")
                if u and not u.startswith("data:"):
                    out.add((g.parent / u).resolve())
        except Exception:
            continue
    return out


## ── VARYANT DOSYASI: TABANI ÇAĞRILIYORSA O DA KULLANILIYORDUR ───────────
##
## ÖLÇÜLDÜ (2026-11-01): `assets/audio/` altında `_v1`/`_v2`/`_v3` ekli
## varyantlar var (bibo-dash 24 · bibo-bash 40) ve kod onları adlarıyla
## DEĞİL, tabandan türeterek yüklüyor:
##     dir + n + ek + ".ogg"                    (bibo-bash `_bank`)
##     p.replace(".ogg", ek + ".ogg")           (bibo-dash `_setup_audio`)
## Araç bu iki biçimi de göremediği için varyantları "ölü" sayıyordu —
## oysa her çalışta rastgele biri seçiliyor.
##
## ⚠ KURAL DAR TUTULDU. "Dosyada şu dizge geçiyorsa say" gibi gevşek bir
## desen bu depoda aynı gün 179 SAHTE eşleşme üretti (bkz. `icerik.py`
## havuz dedektörü notu). Burada yalnız TEK bir biçim tanınır: adı
## `<taban>_v<rakam>` olan dosya, `<taban>` çağrılıyorsa kullanılmış sayılır.
## Başka hiçbir ek kabul edilmez.
_VARYANT = re.compile(r'^(.*)_v\d+$')


def _varyant_mi(ad: str, govde: str) -> bool:
    m = _VARYANT.match(ad)
    if not m:
        return False
    taban = m.group(1)
    return bool(re.search(r'[\'"/]' + re.escape(taban) + r'[\'"\.]', govde))


def tara(oyun: str) -> tuple[list[pathlib.Path], list[pathlib.Path]]:
    return _tara_kok(KOK / "games" / oyun, oyun)


## KÖK AYRI PARAMETRE: karşı sınama sahte bir oyunu DEPO DIŞINDA (geçici
## dizinde) kurup ölçüyor. Eski sürüm `games/aurora-2048/scripts/` içine
## geçici dosya yazıyordu; eş zamanlı çalışan başka bir araç o dosyayı
## görebilir ve ölçümü kirlenir — üstelik bu depoda ajanlar paralel çalışıyor.
def _tara_kok(kok: pathlib.Path, oyun: str) -> tuple[list[pathlib.Path], list[pathlib.Path]]:
    adi = kok / "assets"
    if not adi.is_dir():
        return [], []
    metin = []
    for f in list(kok.rglob("*.gd")) + list(kok.rglob("*.tscn")) + list(kok.rglob("*.json")):
        s = str(f)
        if "/android/" in s or "/.godot/" in s:
            continue
        try:
            metin.append(f.read_text(errors="ignore"))
        except OSError:
            pass
    h = "\n".join(metin)

    # ── BİÇİM DİZGİSİYLE KURULAN YOLLAR ─────────────────────────────────
    # İlk sürüm yalnız düz literal arıyordu ve bibo-tumble'ı KIRDI:
    #     load("res://assets/models/nature/tree_%s.glb" % (... "fat"))
    # `tree_fat` kodda hiçbir yerde literal olarak geçmiyor. Bu bir sınıf,
    # tek dosya değil. Çözüm: içinde biçim belirteci (%s/%d) ya da dizgi
    # birleştirme (+) olan bir `res://assets/...` yolu görülürse O KLASÖRÜN
    # TAMAMI kullanılmış sayılır — küçük bir fazlalık, kırılmaya yeğdir.
    dinamik_klasor = set()
    for m in re.finditer(r'res://(assets/[^"\'\s]*)', h):
        yol = m.group(1)
        if "%" not in yol and "+" not in yol:
            continue
        # biçim belirtecinden ÖNCEKİ son klasör sınırı
        kesme = min((yol.index(c) for c in "%+" if c in yol), default=len(yol))
        klasor = yol[:kesme].rsplit("/", 1)[0]
        if klasor.startswith("assets/"):
            dinamik_klasor.add(klasor)

    # ── AD BİRLEŞTİRMESİYLE KURULAN YOLLAR — ÖLÇÜM PREMİSİ ÇÜRÜTTÜ ──────
    #
    # Yukarıdaki kural yalnız BİÇİM DİZGİSİNİ (`%s`/`%d`) görür. Yol
    # `SABIT + ad + uzantı` ile kurulunca dizgide ne `%` ne `+` bulunur:
    #     obstacle_skins.gd:21   const DIR := "res://assets/models/obstacles/"
    #                      :143  var yol: String = DIR + String(v[0]) + ".glb"
    #     main.gd:47             const Q_KOK := "res://assets/models/q_env/"
    #                      :200  var yol := Q_KOK + ad + ".glb"
    #
    # "O KLASÖRÜN TAMAMI KULLANILMIŞ SAYILSIN" denedim ve ÖLÇTÜM —
    # bibo-dash 599 ölü → 238. Sonra 351 dosyanın tek tek nereden geldiğini
    # saydım:
    #     obstacles  280 glb · `VARIANTS` 58 ad  → 222'si HİÇBİR YERDE yok
    #     q_env      147 glb · Q_BINA+Q_DOGA+Q_ARAC 18 ad → 129'u yok
    # Birleştirmenin ad kaynağı AYNI DOSYADAKİ DİZGİ LİTERALLERİ; onları
    # mevcut literal kuralı ZATEN yakalıyor (ölçüldü: obstacles'ta eşleşen
    # tam 59, q_env'de tam 18 — adı geçen hiçbir dosya kaçmıyor).
    #
    # Yani bu klasörlerde SAHTE ÖLÜ YOKTU; klasörü toptan işaretlemek 351
    # GERÇEKTEN ölü modeli (≈44 MB) GÖRÜNMEZ yapardı. Kapı doğru sayıyordu.
    # Hafızadaki kural: bir ölçümü düzeltmeden önce ölçümün YANLIŞ olduğunu
    # ölç — düzeltme de bir varsayımdır.
    #
    # KALAN GERÇEK RİSK, SAYI DEĞİL GÖRÜNÜRLÜK: ad kaynağı bir gün literal
    # olmaktan çıkarsa (JSON'dan türetilen ad, parçalı birleştirme) bu
    # klasörlerin dosyaları sessizce ölü sayılır ve `--tasi` onları depodan
    # ÇIKARIR. Bu yüzden birleştirmeyle adreslenen klasörler artık RAPORDA
    # işaretleniyor: sayıyı değiştirmez, taşımadan önce bakılacak yeri
    # söyler. (bkz. `main`de DİNAMİK ADRESLENEN KLASÖR bölümü)
    birlesik_klasor = set()
    for m in re.finditer(r'const\s+([A-Za-z_][A-Za-z0-9_]*)\s*:?=\s*'
                         r'"res://(assets/[^"\n]*)"', h):
        sabit, yol = m.group(1), m.group(2)
        if not re.search(r'(?:\b%s\s*\+)|(?:\+\s*%s\b)' % (sabit, sabit), h):
            continue
        kl = yol.rstrip("/") if yol.endswith("/") else yol.rsplit("/", 1)[0]
        if kl.startswith("assets/"):
            birlesik_klasor.add(kl)

    glb_doku = _model_bagimliliklari(adi)

    kullanilan, olu = [], []
    for p in sorted(adi.rglob("*")):
        if not p.is_file() or p.suffix.lower() not in VARLIK_UZANTI:
            continue
        if any(k in str(p) for k in KORUNAN):
            continue
        if p.resolve() in glb_doku:
            kullanilan.append(p)
            continue
        bagil = str(p.relative_to(kok).parent)
        if bagil in dinamik_klasor:
            kullanilan.append(p)
        elif re.search(r'[\'"/]' + re.escape(p.stem) + r'[\'"\.]', h):
            kullanilan.append(p)
        elif _varyant_mi(p.stem, h):
            kullanilan.append(p)
        else:
            olu.append(p)

    # ── DİNAMİK ADRESLENEN KLASÖRLERİN SAYIMI ───────────────────────────
    # `tara()`nin dönüş biçimi DEĞİŞTİRİLMEDİ: `batarya.py` aracı komut
    # satırından çağırıyor ama bu modülü içe aktaran bir koşucu çıkarsa
    # üçüncü bir öğe sessizce kırardı. Sayım modül düzeyinde bırakılıyor.
    BIRLESIK[oyun] = []
    for kl in sorted(birlesik_klasor):
        kull = sum(1 for x in kullanilan if str(x.parent).endswith("/" + kl))
        ols = sum(1 for x in olu if str(x.parent).endswith("/" + kl))
        if kull + ols:
            BIRLESIK[oyun].append((kl, kull, ols))
    return kullanilan, olu


def boyut(ps) -> float:
    return sum(p.stat().st_size for p in ps) / 1e6


def karsi_sinama() -> int:
    """KAPI NE GÖRÜYOR, NE GÖRMÜYOR — dördü de sınanır.

    Üçü düzeltmenin kendisini kilitler, DÖRDÜNCÜSÜ DÜZELTMEYİ FRENLER:
    "klasörü toptan kullanılmış say" denemesi bibo-dash'te 351 GERÇEKTEN
    ölü modeli görünmez yapıyordu (222'si `VARIANTS`ta, 129'u `Q_*`da adı
    HİÇ geçmeyen dosyalar). Dördüncü sınama o kolaylığa dönüşü engeller.

    Sahte oyun DEPO DIŞINDA, geçici dizinde kurulur.
    """
    import tempfile
    kok = pathlib.Path(tempfile.mkdtemp(prefix="olu_varlik_sinama_"))
    try:
        (kok / "assets/modeller").mkdir(parents=True)
        (kok / "scripts").mkdir(parents=True)
        for ad in ("adi_gecen", "birlesik_ad", "kimse_anmiyor"):
            (kok / "assets/modeller" / (ad + ".glb")).write_bytes(b"x")
        # Ayrık glTF + dokusu: doku kodda HİÇ geçmez, modelin bağımlılığıdır.
        (kok / "assets/modeller/ayrik.gltf").write_text(
            '{"images":[{"uri":"ayrik_doku.png"}]}')
        (kok / "assets/modeller/ayrik_doku.png").write_bytes(b"x")
        (kok / "scripts/main.gd").write_text(
            'extends Node\n'
            'const DIR := "res://assets/modeller/"\n'
            'const ADLAR := ["birlesik_ad"]\n'
            'func _r():\n'
            '\tvar a = load("res://assets/modeller/adi_gecen.glb")\n'
            '\tvar b = load(DIR + String(ADLAR[0]) + ".glb")\n'
            '\tvar c = load("res://assets/modeller/ayrik.gltf")\n'
            '\treturn [a, b, c]\n')
        k, o = _tara_kok(kok, "_sinama")
        olu_ad = {x.name for x in o}
        kull_ad = {x.name for x in k}
        anilan = "adi_gecen.glb" in kull_ad
        birlesik = "birlesik_ad.glb" in kull_ad
        doku = "ayrik_doku.png" in kull_ad
        anmayan = "kimse_anmiyor.glb" in olu_ad
    finally:
        shutil.rmtree(kok, ignore_errors=True)
    print("karşı sınama:")
    print(f"  düz literal yol görüldü ................ {anilan}")
    print(f"  BİRLEŞTİRMEYLE kurulan yol görüldü ..... {birlesik}")
    print(f"  ayrık .gltf dokusu korundu ............. {doku}")
    print(f"  klasör TOPTAN sayılmadı (adı geçmeyen")
    print(f"    dosya hâlâ ölü) ...................... {anmayan}")
    if anilan and birlesik and doku and anmayan:
        print("karşı sınama GEÇTİ")
        return 0
    print("karşı sınama KALDI — KAPI BOZUK")
    return 1


def main() -> int:
    if "--karsi-sinama" in sys.argv:
        return karsi_sinama()
    arg = [a for a in sys.argv[1:] if not a.startswith("--")]
    tasi = "--tasi" in sys.argv
    hedefler = arg or [g.name for g in sorted((KOK / "games").iterdir())
                       if g.is_dir() and g.name != "Eski"]
    print(f"{'oyun':<15}{'kullanılan':>11}{'ölü':>7}{'oran':>7}{'ölü MB':>9}  durum")
    t_olu = 0
    t_mb = 0.0
    for oyun in hedefler:
        k, o = tara(oyun)
        if not k and not o:
            continue
        oran = len(k) / max(1, len(k) + len(o))
        mb = boyut(o)
        t_olu += len(o)
        t_mb += mb
        print(f"{oyun:<15}{len(k):>11}{len(o):>7}{100*oran:>6.0f}%{mb:>9.1f}  "
              f"{'TEMİZ' if oran >= HEDEF_ORAN else 'KIRMIZI'}")
        if tasi and o:
            hedef = DEPO / oyun
            for p in o:
                d = hedef / p.relative_to(KOK / "games" / oyun)
                d.parent.mkdir(parents=True, exist_ok=True)
                shutil.move(str(p), str(d))
                imp = p.with_suffix(p.suffix + ".import")
                if imp.exists():
                    shutil.move(str(imp), str(d.with_suffix(d.suffix + ".import")))
            print(f"                taşındı → {hedef}")
    print(f"\nTOPLAM ölü: {t_olu} dosya · {t_mb:.0f} MB")
    satirlar = [(o, k, a, b) for o, v in BIRLESIK.items() for k, a, b in v if b]
    if satirlar:
        # ── NEDEN BU BÖLÜM VAR ──────────────────────────────────────────
        # Bu klasörlerin yolu kodda `SABIT + ad + uzantı` ile kuruluyor.
        # Bugün ad kaynağı aynı dosyadaki dizgi literalleri olduğu için
        # literal kuralı yetiyor ve sayı DOĞRU (ölçüldü: obstacles'ta adı
        # geçen 59 dosyanın 59'u, q_env'de 18'in 18'i kullanılmış sayıldı).
        # Ad kaynağı literal olmaktan çıkarsa aynı satırlar sessizce ölüye
        # düşer ve `--tasi` onları depodan çıkarır. Taşımadan önce bakılacak
        # yer burasıdır.
        print("\n⚠ DİNAMİK ADRESLENEN KLASÖR — yol kodda birleştirmeyle "
              "kuruluyor; taşımadan ÖNCE ad kaynağını doğrula:")
        for o, k, a, b in satirlar:
            print(f"   {o:<14}{k:<30}kullanılan {a:>4} · ölü {b:>4}")
    if not tasi:
        print("(rapor — taşımak için --tasi)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
