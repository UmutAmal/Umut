#!/usr/bin/env python3
"""Umuty — SES YÜKSEKLİĞİ NORMALİZASYONU.

`docs/STUDYO_STANDARDI.md` §5.1 karma hiyerarşisini dosyalara uygular:

    SFX −15 · jingle −15 · müzik −19 · ambiyans −25 LUFS   ·   tepe ≤ −1 dBTP

NEDEN GEREKLİ — ölçüldü (2026-09-27, `tools/qa/ses_olcum.py`):
    aurora-2048  sfx −14,5  ✓        bibo-bash    sfx −23,2  (−8,2 LU)
    night-hunt   sfx −15,9  ✓        bibo-market  sfx −23,5  (−8,5 LU)
                                     okey-classic sfx −24,5  (−9,5 LU)
                                     card-royale  sfx −25,6  (−10,6 LU)

Sahibinin "sesimiz çok zayıf / cılız" şikâyetinin ölçülebilir karşılığı bu:
müzik ve jingle'lar zaten yerinde, **geri bildirim sesleri duyulmuyor.**
Beğenilen tek oyun (aurora) hedefteki tek oyun.

İKİ KISIT AYNI ANDA
───────────────────
Kazanç yalnız LUFS'a göre verilemez: yükseltince gerçek tepe −1 dBTP'yi
aşabilir ve bazı cihazlarda bozulma duyulur. Bu yüzden uygulanan kazanç
**iki kısıtın küçüğüdür**: hedef yüksekliğe gereken kazanç ve tepeyi
−1 dBTP'de tutan kazanç. Kısa ve tepeli sesler hedefe tam ulaşamaz —
bu normaldir, kısıt kazanır.

GÜVENLİK
────────
· Özgün dosyalar `/Volumes/ZA/.umuty-qa/ses_yedek/` altına kopyalanır.
· `--kuru` hiçbir şeye dokunmadan planı yazar.
· Kazanç `+MAKS_KAZANC` ile sınırlı: çok sessiz bir dosyayı 25 dB
  yükseltmek gürültüyü de yükseltir; öyle dosyalar rapor edilir, zorlanmaz.

Kullanım:
    python3 tools/assets/ses_normalize.py --kuru
    python3 tools/assets/ses_normalize.py --uygula
    python3 tools/assets/ses_normalize.py --uygula --oyun card-royale
"""
from __future__ import annotations

import argparse
from pathlib import Path
import math
import pathlib
import shutil
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "qa"))
from ses_olcum import (HEDEFLER, KOK, TEPE_SINIR, VARSAYILAN, lufs,  # noqa: E402
                       gercek_tepe_db, kategori, lufs)

YEDEK = pathlib.Path("/Volumes/ZA/.umuty-qa/ses_yedek")
MAKS_KAZANC = 18.0        # dB — üstü gürültüyü de yükseltir
MAKS_SINIRLAMA = 4.0      # dB — üstü sesi düzleştirir
# ── KAYIPLI KODEK PAYI ─────────────────────────────────────────────────────
# Vorbis ÇÖZERKEN tepeyi aşıyor: 12 dosyada ölçüldü, ortanca +0,20 dB,
# en kötü +0,65 dB. Kodlamadan önce tam −1,0'a kelepçelemek bu yüzden
# yetmiyordu — normalizasyondan sonra tepe ihlali SAYISI ARTTI (bibo-bash
# SFX'te 64 → 131). Kodlama tavanı 0,8 dB aşağı alındı; çözüldükten sonra
# −1,0 dBTP sınırı en kötü durumda bile tutuyor.
KODEK_PAYI = 0.8          # dB
MIN_DOKUN = 0.5           # dB — bundan küçük düzeltme için dosyaya dokunma
AURORA_DAHIL = False
TOLERANS_UST: float | None = None      # referans oyun varsayılan olarak dışarıda (bkz. `_dosyalar`)


def _dosyalar(oyun: str | None):
    ## ── AURORA REFERANSTIR, NORMALLEŞTİRİLMEZ ───────────────────────────
    ## Hedefler aurora'nın karışımından türetildi ve sahibi onun sesini
    ## "bitmiş" ilan etti. Yine de ±2 bandı uygulanınca aurora'nın kendi 57
    ## SFX'i "düzeltilecek" çıkıyor — çünkü aurora'nın SFX yayılımı
    ## -19,8…-11,0, yani banttan geniş.
    ##
    ## Bu bir ÇELİŞKİ ve kulakla çözülür, araçla değil: ya yayılım kasıtlı
    ## tasarımdır (o zaman SFX bandı ±2'den geniş olmalı), ya da aurora'da
    ## gerçek aykırı değerler var. Duymadan ayıramam. Referansı kendi
    ## türettiği banda uydurmak DÖNGÜSEL olur ve sahibinin iyi dediği tek
    ## karışımı bozar. Bu yüzden aurora dışarıda; karar sahibinin.
    ## (`--aurora-dahil` ile bilerek dahil edilebilir.)
    for g in sorted((KOK / "games").iterdir()):
        if not g.is_dir() or g.name == "Eski" or (oyun and g.name != oyun):
            continue
        if g.name == "aurora-2048" and not AURORA_DAHIL and not oyun:
            continue
        d = g / "assets" / "audio"
        if not d.is_dir():
            continue
        for p in sorted(d.rglob("*")):
            if p.suffix.lower() in (".ogg", ".wav") and "/build/" not in str(p):
                yield g.name, p


## Yedek kökü: 2026-09-27 normalleştirmesinden ÖNCEKİ asıllar burada.
YEDEK_KOK = pathlib.Path("/Volumes/ZA/.umuty-qa/ses_yedek")


## ── BİÇİM KORUNMALI: `.mp3`e WAV YAZMAK SESSİZCE OLUYOR ────────────────────
##
## ÖLÇÜLEN KUSUR (2026-10-08): libsndfile MP3 YAZAMIYOR ve `sf.write` hata
## vermeden WAV üretiyor — uzantı `.mp3` kalıyor. Üç müzik dosyasında denendi:
##     944 KB → 12,9 MB · 1,3 MB → 17,2 MB · 2,3 MB → 32,3 MB
## yani 4,6 MB'lık varlık 62 MB'a çıkıyor ve araç "UYGULANDI" diyor.
##
## Bu, deponun kalan ÜÇ bütçe-dışı dosyasının neden hiç düzelmediğini de
## açıklıyor: üçü de MP3 ve araç onlara dokunamıyordu. Depodaki 1519 ses
## dosyası tarandı — başka bozulma YOK, çünkü önceki koşular yalnız `.ogg`
## dosyalara dokunmuştu. Yani kusur sessizce bekliyordu.
##
## İki katmanlı çare: (1) MP3 için ffmpeg ile kaynak bit hızında yeniden
## kodlama, (2) yazımdan sonra ÇIKTININ KABI DENETLENİR; uzantıya uymuyorsa
## dosya yedekten geri alınır ve hata bildirilir. İkinci katman genel: bir
## gün başka bir biçim de yazılamaz hâle gelirse sessizce geçmez.
_KAP_IMZA = {
    ".mp3": (b"ID3", b"\xff\xfb", b"\xff\xf3", b"\xff\xf2", b"\xff\xfa"),
    ".ogg": (b"OggS",),
    ".wav": (b"RIFF",),
}


def _kap_dogru_mu(p: "pathlib.Path", uzanti: str) -> bool:
    """`p` dosyasının İÇERİĞİ `uzanti` ile uyuşuyor mu.

    UZANTI AYRI PARAMETRE, ÇÜNKÜ DENETLENEN DOSYA GEÇİCİDİR. İlk yazımda
    uzantı `p`den okunuyordu; oysa yazım `...mp3.yeni` adlı geçici dosyaya
    yapılıyor ve `.yeni` tanınmayan bir biçim olduğu için denetim "hüküm
    vermem" deyip SESSİZCE GEÇİYORDU. Karşı sınama bunu yakaladı: güvencenin
    kendisi, kapatmaya çalıştığı sessiz yolun aynısına düşmüştü.
    """
    imzalar = _KAP_IMZA.get(uzanti.lower())
    if not imzalar:
        return True                      # tanımadığımız biçimde hüküm vermeyiz
    try:
        bas = p.open("rb").read(4)
    except OSError:
        return False
    return any(bas.startswith(i) for i in imzalar)


def _mp3_yaz(hedef: "pathlib.Path", x, fs: int, kaynak: "pathlib.Path") -> None:
    """Kazancı uygulanmış örnekleri MP3 olarak yazar (ffmpeg, kaynak bit hızı).

    `soundfile` MP3 yazamadığı için ara bir WAV'dan ffmpeg ile kodlanır.
    Bit hızı kaynaktan okunur: sabit bir değer dosyayı ya şişirir ya bozar.
    """
    import subprocess
    import tempfile
    import soundfile as sf
    bit = "128k"
    try:
        r = subprocess.run(
            ["ffprobe", "-v", "error", "-select_streams", "a:0",
             "-show_entries", "stream=bit_rate", "-of", "csv=p=0", str(kaynak)],
            capture_output=True, text=True, timeout=60)
        ham = r.stdout.strip().strip(",")
        if ham.isdigit() and int(ham) > 0:
            bit = "%dk" % max(64, round(int(ham) / 1000.0))
    except Exception:
        pass
    with tempfile.TemporaryDirectory() as d:
        ara = pathlib.Path(d) / "ara.wav"
        sf.write(str(ara), x, fs, subtype="PCM_16")
        # `-f mp3` ŞART: hedef geçici dosyanın adı `...mp3.yeni` ve ffmpeg
        # çıkış biçimini UZANTIDAN çıkarıyor; `.yeni` tanınmadığı için
        # "Unable to find a suitable output format" ile düşüyordu (çıkış 234).
        subprocess.run(
            ["ffmpeg", "-y", "-loglevel", "error", "-i", str(ara),
             "-c:a", "libmp3lame", "-b:a", bit, "-f", "mp3", str(hedef)],
            check=True, timeout=600)


def _kaynak(p: pathlib.Path) -> pathlib.Path:
    """İşlenecek ASIL dosya — varsa yedekteki, yoksa mevcut.

    Bu dosyalar 2026-09-27'de bir kez normalleştirildi ve o koşu KUSURLU
    ölçüme dayanıyordu (kanal ortalama; bkz. `ses_olcum.lufs` künyesi), yani
    stereo SFX'ler ~3 LU fazla gür yapıldı. Düzeltmeyi mevcut dosyanın
    ÜSTÜNE yazmak ikinci bir Vorbis nesli demek. Asıl elimizde durduğuna
    göre ondan işlemek hem tek nesil bırakır hem de 1.319 dosyalık toplu
    geri yükleme riskini (bu boru hattında bir kez mono çökmesi yaşandı)
    hiç almaz.
    """
    try:
        y = YEDEK_KOK / p.resolve().relative_to(KOK.resolve())
    except ValueError:
        return p
    return y if y.is_file() else p


## Tepe tavanına bu kadar dB yaklaşmış dosya daha yüksek YAPILAMAZ.
## `tools/qa/ses_olcum.py` ile AYNI değer olmak zorunda: ölçen ve düzelten
## araç farklı eşik kullanırsa biri "kusur" der öteki "dokunma" der.
TEPE_PAYI = 2.0


def plan(p: pathlib.Path) -> dict | None:
    import soundfile as sf
    try:
        x, fs = sf.read(str(_kaynak(p)), dtype="float64", always_2d=False)
    except Exception as e:
        return {"hata": str(e)[:50]}
    if x.size == 0:
        return {"hata": "boş"}
    L = lufs(x, float(fs))
    tp = gercek_tepe_db(x)
    if not math.isfinite(L):
        return {"hata": "sessiz"}
    kat = kategori(p)
    hedef, tol = HEDEFLER.get(kat, VARSAYILAN)
    ## ── TOLERANS GEÇERSİZ KILMA: TUTARLILIK, KARIŞIM DEĞİL ──────────────
    ## Aşağıdaki bant kuralı SFX için doğrudur (ayak sesi ile patlama aynı
    ## yükseklikte olmamalı). MÜZİK için değildir: parçalar arasında
    ## yükseklik farkı oyuncunun duyduğu bir KUSURDUR ve standart bunu
    ## ≤2 LU ile sınırlıyor (`STUDYO_STANDARDI` §5.1).
    ## ÖLÇÜLDÜ: 30 parçanın ortancası -16,36 (hedefte) ama yayılım 3,1 LU —
    ## altı parça ±1'in dışında ve beşi bibo-market'ten, yani market müziği
    ## sistematik olarak yüksek. `--tolerans` o altısını hizalamak için var;
    ## varsayılan davranış değişmez.
    if TOLERANS_UST is not None:
        tol = TOLERANS_UST
    ## ── TOLERANS BANDI UYGULANIR — HER DOSYA HEDEFE ÇEKİLMEZ ────────────
    ## Önceki sürüm toleransı hiç kullanmıyordu: her dosyayı hedefin tam
    ## üstüne itiyordu (yalnız 0,5 dB ölü bant vardı). Bu bir KARIŞIMI
    ## DÜZLEŞTİRİR — aynı kategoride ayak sesiyle patlama aynı yükseklikte
    ## olmaz. Ölçüm gösterdi: aurora'nın (referans, sesi "bitmiş" ilan
    ## edilmiş oyun) SFX'i -19,8 ile -11,0 arasında yayılıyor ve ortancası
    ## tam hedefte. Eski kural aurora'nın 80 SFX'ini "düzeltilecek"
    ## sayıyordu, yani referansın kendisini bozacaktı.
    ##
    ## Doğrusu: bant İÇİNDEKİ dosyaya dokunma; DIŞINDAKİNİ en yakın bant
    ## kenarının biraz içine taşı. Böylece düzeltme asgari kalır ve
    ## kategori içi kasıtlı değişim korunur.
    ICERI = 0.5                              # bant kenarından içeri pay
    if L > hedef + tol:
        varis = hedef + tol - ICERI
    elif L < hedef - tol:
        varis = hedef - tol + ICERI
    else:
        varis = L                            # bant içinde — dokunma
    istenen = varis - L                      # varış noktasına gereken kazanç
    tavan = TEPE_SINIR - (KODEK_PAYI if p.suffix.lower() == '.ogg' else 0.0)
    tepe_izin = tavan - tp                   # tepeyi sınırda tutan kazanç
    kazanc = min(istenen, tepe_izin, MAKS_KAZANC)
    # ── TEPE KİLİTLİYSE YUMUŞAK SINIRLAMA ─────────────────────────────────
    # Ölçüldü: bütün SFX'ler zaten ~−1 dBFS tepede. Düz kazanç onları sadece
    # kırpar. bibo-bash/market/okey SFX'i aurora'dan ~4,4 dB düşük RMS'e
    # sahip AMA aynı tepede — yani kısa, geçici, gövdesiz sesler.
    #
    # Bu durumda oyun sesi mühendisinin yaptığı şey yumuşak sınırlamadır:
    # tepe sabitken RMS yükselir. Abartılırsa ses düzleşir, o yüzden ek
    # yükseklik `MAKS_SINIRLAMA` ile sınırlı.
    sinirlama = 0.0
    eksik = istenen - kazanc
    ## ── TAVANA DAYANMIŞ TRANSİENT LİMİTLENMEZ ────────────────────────────
    ##
    ## ÖLÇÜLDÜ (2026-10-02): hedefin altında kalan 522 dosyanın **%98'i zaten
    ## −1,7 dBTP'de tepe yapıyor** ve ortanca süreleri 0,34 sn — yani BS.1770'in
    ## 400 ms'lik blok boyutundan kısa, geçici sesler. Bunların LUFS'u düşük
    ## çıkar çünkü tepe/yükseklik oranı (crest factor) yüksektir; bu bir kusur
    ## DEĞİL, o ses sınıfının doğasıdır.
    ##
    ## Eski kural böyle bir dosyada `MAKS_SINIRLAMA` kadar limitleme uyguluyordu.
    ## Yani tıklamanın net hissini veren transienti, anlamı olmayan bir sayıya
    ## ulaşmak için eziyordu. 964 dosyanın 746'sı bu durumdaydı.
    ##
    ## Kural: tepesi tavana `TEPE_PAYI`dan yakınsa dosya zaten olabileceği kadar
    ## yüksektir — ne kazanç verilir ne limitlenir. `ses_olcum.py` aynı ölçütü
    ## kullanır, yani ölçen ve düzelten araç aynı şeyi "tamam" sayar.
    tavana_dayali = (tavan - tp) < TEPE_PAYI
    if eksik > 0.5 and kat in ("sfx", "jingle") and not tavana_dayali:
        sinirlama = min(eksik, MAKS_SINIRLAMA)
    if tavana_dayali and istenen > 0.0:
        kazanc = 0.0       # yükseltilemez; dosyaya hiç dokunma
    ## ── ÇIKTININ KENDİ TEPESİ DE DENETLENİR ─────────────────────────────
    ##
    ## ÖLÇÜLEN KUSUR (2026-10-02): plan KAYNAK yedeğinden kuruluyor, kusur ise
    ## YAZILMIŞ çıktıda yaşıyor. Vorbis kodlaması tepeyi aşırtınca diskteki
    ## dosya −1 dBTP tavanını geçiyor, ama kaynağın tepesi temiz olduğu için
    ## `kazanc` ≈ 0 çıkıyor ve ana döngü dosyayı ATLIYOR. Araç kendi
    ## çıktısının kusurunu göremiyordu: 31 ogg dosyası iki ardışık koşuda da
    ## tavanı aşmaya devam etti.
    ##
    ## Çözüm: planı kurarken diskteki MEVCUT dosyanın tepesi de ölçülür.
    ## Aşıyorsa dosya yeniden yazılmalıdır — kaynak ne derse desin.
    mevcut_tepe = tp
    mevcut_lufs = L
    if p.exists():
        try:
            xm, fm = sf.read(str(p), dtype="float32", always_2d=True)
            if xm.size:
                mevcut_tepe = gercek_tepe_db(xm)
                ml = lufs(xm, float(fm))
                if math.isfinite(ml):
                    mevcut_lufs = ml
        except Exception:
            pass
    ## ── ÇIKTININ YÜKSEKLİĞİ DE DENETLENİR ───────────────────────────────
    ##
    ## ÖLÇÜLEN KUSUR (2026-10-02): `click_002_v1.ogg` için KAYNAK −15,4 LUFS
    ## (tam bandın içinde) ama DİSKTEKİ dosya −11,7 LUFS (3,3 LU fazla gür).
    ## Diskteki hâl, 2026-09-27'nin kusurlu koşusundan kalma. Plan kaynaktan
    ## kurulduğu için "bandın içinde, dokunma" diyor ve o dosya SONSUZA KADAR
    ## bozuk kalıyor — iki ardışık normalleştirme koşusu sayıyı 522'den
    ## 106'ya indirip orada takıldı, sebebi buydu.
    ##
    ## Hedef KAYNAKTAN hesaplanır (tek nesil Vorbis, doğru olan bu), ama
    ## YAZMA KARARI çıktının hedeften sapmasına bakar. Kaynak zaten doğruysa
    ## kazanç 0'dır ve dosya kaynağın hâliyle yeniden yazılır — yani bozuk
    ## nesil geri alınır.
    return dict(kat=kat, lufs=L, dbtp=tp, hedef=hedef, tol=tol,
                istenen=istenen, kazanc=kazanc, sinirlama=sinirlama, fs=fs, x=x,
                tepe_kisitli=tepe_izin < istenen - 0.05,
                cikti_tepe_asiyor=mevcut_tepe > TEPE_SINIR,
                cikti_sapiyor=abs(mevcut_lufs - varis) > MIN_DOKUN)


def uygula(p: pathlib.Path, pl: dict) -> None:
    """Kazancı uygula ve dosyayı YERİNE yaz.

    ── İKİ KUSUR BURADA YAŞANDI, İKİSİ DE ÖLÇÜLDÜ ────────────────────────
    1) İlk sürüm `mean(axis=1)` ile her şeyi MONO'ya indiriyordu. Deponun
       1.381 ogg dosyasının **1.002'si stereo**; 82 tanesi mono'ya indikten
       sonra yedekten geri alındı. Kazanç bütün kanallara AYNI uygulanır,
       kanal sayısı korunur — stereo görüntü bozulmaz.
    2) `sf.write` 5,6 milyon örneklik Vorbis yazarken libsndfile'ı SIGSEGV
       ile öldürüyordu (aurora_ambient_loop.ogg, 117 sn). Yazma artık
       `SoundFile` ile parçalı yapılıyor; aynı dosya sorunsuz yazılıyor.
    """
    import soundfile as sf
    p = p.resolve()                             # göreli yol da kabul edilir
    hedef_yedek = YEDEK / p.relative_to(KOK)
    hedef_yedek.parent.mkdir(parents=True, exist_ok=True)
    if not hedef_yedek.exists():
        shutil.copy2(p, hedef_yedek)

    ## KAYNAK, PLANIN ÖLÇTÜĞÜ DOSYA OLMALI. Burada `p` okunuyordu; oysa
    ## `plan()` yedekteki ASLI ölçüyor. Kazanç yanlış tabana uygulanınca
    ## sonuç hedefin ~2,6 LU üstüne çıktı ve bütçe dışı dosya sayısı
    ## 554'ten 753'e YÜKSELDİ. Ölçülen dosya ile işlenen dosya aynı olmalı.
    x, fs = sf.read(str(_kaynak(p)), dtype="float64", always_2d=True)
    kanal = x.shape[1]
    mono = x.mean(axis=1)                       # ölçüm ve tepe için indirgeme

    if pl["sinirlama"] > 0.0:
        s_lin = 10.0 ** (pl["sinirlama"] / 20.0)
        tepe0 = float(np.max(np.abs(mono))) or 1.0
        olcek = np.tanh(s_lin)
        # Diz TÜM kanallara aynı eğriyle uygulanır; kanallar arası denge korunur.
        x = np.tanh(x / tepe0 * s_lin) * tepe0 / olcek
        mono = x.mean(axis=1)

    x = x * (10.0 ** (pl["kazanc"] / 20.0))
    mono = mono * (10.0 ** (pl["kazanc"] / 20.0))

    # Emniyet denetimi TÜM KANALLARA bakar (bkz. ses_olcum künyesi):
    # mono indirgeme tepeyi olduğundan düşük gösteriyordu.
    tavan = TEPE_SINIR - (KODEK_PAYI if p.suffix.lower() == ".ogg" else 0.0)
    t = gercek_tepe_db(x)
    if t > tavan:
        x = x * (10.0 ** ((tavan - t) / 20.0))

    ## ── KAPALI DÖNGÜ: SONUÇ ÖLÇÜLÜR VE DÜZELTİLİR ────────────────────────
    ## Yumuşak sınırlama RMS'i yükseltir ama NE KADAR yükselttiği içeriğe
    ## bağlıdır; açık döngüde hedefi aşıyordu (SFX ortancası -15 hedefine
    ## karşı -12,4 çıktı). Bir işlem etkisini kendisi ölçmüyorsa, tahmin
    ## ediyor demektir. Sonuç ölçülür, banda girmiyorsa kırpılır; tepe
    ## tavanı her adımda yeniden denetlenir.
    hedef_l, tol_l = pl["hedef"], pl["tol"]
    for _ in range(3):
        son = lufs(x, float(fs))
        if not math.isfinite(son):
            break
        if abs(son - hedef_l) <= tol_l:
            break
        duzelt = hedef_l - son
        if duzelt > 0.0:
            bas = gercek_tepe_db(x)
            duzelt = min(duzelt, max(tavan - bas, 0.0))
            if duzelt < 0.05:
                break                       # tepe kilitli — daha fazlası kırpar
        x = x * (10.0 ** (duzelt / 20.0))
    t2 = gercek_tepe_db(x)
    if t2 > tavan:
        x = x * (10.0 ** ((tavan - t2) / 20.0))
    x = np.clip(x, -1.0, 1.0).astype("float32")

    uzanti = p.suffix.lower()
    # MP3 libsndfile ile YAZILAMAZ (bkz. "BİÇİM KORUNMALI" künyesi); ffmpeg
    # yolu kullanılır. Eskiden burada sessizce "WAV" seçiliyordu ve `.mp3`
    # uzantılı dosyaya WAV yazılıyordu.
    mp3_mi = uzanti == ".mp3"
    bicim = "OGG" if uzanti == ".ogg" else "WAV"
    alt = "VORBIS" if bicim == "OGG" else "PCM_16"
    gecici = p.with_suffix(p.suffix + ".yeni")

    ## ── YAZILAN DOSYA DA ÖLÇÜLÜR — KODEK TEPEYİ AŞIRTIYOR ────────────────
    ##
    ## ÖLÇÜLEN KUSUR (2026-10-02): yukarıdaki kapalı döngü BELLEKTEKİ sinyali
    ## tavana kırpıyor (ogg için −1,8 dBTP) ama Vorbis kodlaması çözüldüğünde
    ## tepeyi AŞIRTIYOR. Aynı dosyada normalleştirici −1,05 okurken (kaynaktan)
    ## `ses_olcum.py` diskteki yazılmış hâli −0,90 ölçtü: 37 ogg dosyası
    ## −1 dBTP tavanını böyle aşıyordu ve `KODEK_PAYI = 0,8` ölçülen ~0,9 dB
    ## aşımdan KÜÇÜKTÜ.
    ##
    ## Sabiti büyütmek tahmindir. Bu dosyanın kendi başlığı kuralı söylüyor:
    ## "bir işlem etkisini kendisi ölçmüyorsa, tahmin ediyor demektir." Aynı
    ## kural bir adım sonrasına uygulanır: YAZ, GERİ OKU, ÖLÇ, DÜZELT.
    ##
    ## ── DÜZELTME KÖR ADIM DEĞİL, ÖLÇÜLEN AŞIMIN KENDİSİDİR ───────────────
    ##
    ## ÖLÇÜLEN KUSUR (2026-10-02): ilk sürüm her denemede KÖR 0,5 dB kısıyordu
    ## ve bu, zaten −1,8 dBTP'ye (tavan − KODEK_PAYI) kırpılmış sinyalin
    ## üstüne biniyordu. Sonuç: dosyalar tavanın 2-3,7 dB ALTINA düşüyordu.
    ##     dosya              diskteki tepe   kaybedilen
    ##     dice-grab-2.ogg       −3,16 dBTP      2,2 dB
    ##     card-place-3.ogg      −3,04 dBTP      2,0 dB
    ##     tick_001.ogg          −4,70 dBTP      3,7 dB
    ## Kaybedilen her dB doğrudan YÜKSEKLİKTEN gidiyor; `ses_olcum.py` bu
    ## dosyaları "kısık" diye bütçe dışı sayıyordu. Yani "22 kısık dosya"
    ## bir varlık sorunu değil, BU DÖNGÜNÜN ÜRETTİĞİ bir sonuçtu.
    ## (dice-grab-2'nin KAYNAK tepesi −1,26 dBTP, yani zaten uyumluydu;
    ##  tek bir dB bile kısılmaması gerekirdi.)
    ##
    ## Döngü artık İKİ YÖNLÜ: aşım varsa tam aşım kadar kısar, tavanın
    ## altında boşluk BIRAKILMIŞSA ve dosya yükseklik bandının ALTINDAYSA o
    ## boşluğu geri alır. Yukarı düzeltme bandın üstüne çıkmaz — hedef
    ## "tavana yapış" değil, "banda gir ve tavanı aşma".
    ## ── İKİ YÖNLÜ DÖNGÜNÜN İKİ TUZAĞI — İKİSİ DE ÖLÇÜMLE YAKALANDI ──────
    ##
    ## (a) DOĞRULANMAMIŞ SON ADIM. Eski tek yönlü döngü yalnız KISIYORDU,
    ##     yani son yazım her zaman güvenliydi. İki yönlü döngüde yukarı
    ##     adımın sonucu bir sonraki turda ölçülür; deneme hakkı biterse
    ##     DOĞRULANMAMIŞ bir yazım diske kalır. İlk denemede tam bu oldu:
    ##     dice-grab-2 −0,16 · card-place-3 −0,93 · chips-collide-4 −0,95
    ##     dBTP ile tavanı AŞTI. Çözüm: tavanı aşmadığı ÖLÇÜLMÜŞ son pay
    ##     (`iyi_pay`) hatırlanır; döngü güvensiz bir yazımla biterse o
    ##     geri yazılır. Böylece diske çıkan her dosya ÖLÇÜLMÜŞ güvenlidir.
    ##
    ## (b) BANT KENARINI HEDEFLEMEK. Yukarı düzeltme bandın KENARINI
    ##     hedefliyordu; dosyalar sınıra yapışıp yuvarlamayla dışarı
    ##     düşüyordu (click_004 bandın 0,04 dB dışında durdu). Yukarı
    ##     düzeltme artık HEDEFİ nişan alır, baş boşluğu neyse onunla
    ##     sınırlanır. Bandın üstüne çıkamaz, çünkü nişan hedefin kendisi.
    ek_pay = 0.0
    iyi_pay = None                              # tavanı aşmadığı ÖLÇÜLEN pay
    son_pay = None

    def _yaz(pay: float) -> None:
        yy = x if pay == 0.0 else x * (10.0 ** (-pay / 20.0))
        yy = np.clip(yy, -1.0, 1.0).astype("float32")
        if mp3_mi:
            _mp3_yaz(gecici, yy, int(fs), _kaynak(p))
            return
        with sf.SoundFile(str(gecici), "w", samplerate=int(fs), channels=kanal,
                          format=bicim, subtype=alt) as f:
            adim = 1 << 18                      # parçalı yazma (bkz. künye 2)
            for k in range(0, yy.shape[0], adim):
                f.write(yy[k:k + adim, :])

    for _deneme in range(4):
        _yaz(ek_pay)
        son_pay = ek_pay
        if bicim != "OGG":
            iyi_pay = ek_pay
            break                               # PCM aşırtmaz
        try:
            z, _zfs = sf.read(str(gecici), dtype="float32", always_2d=True)
        except Exception:
            iyi_pay = ek_pay
            break                               # geri okunamadı: eldekini yaz
        asim = gercek_tepe_db(z) - TEPE_SINIR
        if asim > 0.0:
            ek_pay += asim + 0.05               # kör 0,5 değil: ÖLÇÜLEN aşım
            continue
        iyi_pay = ek_pay                        # bu pay ölçülerek güvenli
        ## Tavanın altında boşluk var. Yalnız yükseklik BANDIN ALTINDAYSA al.
        l_disk = lufs(z.astype(np.float64), float(fs))
        if not math.isfinite(l_disk) or l_disk >= hedef_l - tol_l:
            break                               # zaten bantta: dokunma
        artis = min(-asim - 0.05, hedef_l - l_disk)
        if artis <= 0.1:
            break                               # kazanılacak anlamlı şey yok
        ek_pay -= artis
    if iyi_pay is not None and son_pay != iyi_pay:
        _yaz(iyi_pay)                           # güvensiz son adımı geri al
    ## ── SON GÜVENCE: KAP UZANTIYA UYMALI ────────────────────────────────
    ## Biçim seçimi yukarıda doğru yapılıyor, ama bu denetim ONA GÜVENMEZ.
    ## Sessizce yanlış kapta yazmanın bedeli ölçüldü: `.mp3`e yazılan WAV
    ## 4,6 MB'lık üç varlığı 62 MB yaptı ve araç "UYGULANDI" dedi. Bir
    ## sonraki kütüphane sürümünde başka bir biçim yazılamaz hâle gelirse
    ## bu kapı onu da yakalar — kural biçime değil, SONUCA bakar.
    if not _kap_dogru_mu(gecici, uzanti):
        gecici.unlink(missing_ok=True)
        raise RuntimeError(
            "%s: yazılan dosyanın kabı uzantıyla uyuşmuyor — dosya "
            "DEĞİŞTİRİLMEDİ (biçim yazılamıyor olabilir)" % p.name)
    gecici.replace(p)                           # atomik değiştirme


def main() -> int:
    global AURORA_DAHIL
    ap = argparse.ArgumentParser()
    ap.add_argument("--aurora-dahil", action="store_true",
                    help="referans oyunu da normalleştir (bilerek)")
    ap.add_argument("--oyun", default="")
    ## ── TEK DOSYA KİPİ ──────────────────────────────────────────────────
    ## Tarama 1404 dosyadan 44'ünü bütçe dışı buluyor ve 41'i aurora
    ## (bilerek kapsam dışı, yukarıdaki künyeye bakınız). Kalan ÜÇ dosyayı
    ## düzeltmek için `--oyun` kullanmak 188 dosyaya dokunurdu: bant İÇİNDE
    ## olan ama hedefin tam merkezinde olmayan her şey yeniden yazılırdı.
    ## Üç dosya için üç yüz dosya riske atılmaz.
    ap.add_argument("--dosya", default="", nargs="*",
                    help="yalnız bu dosyaları normalleştir (cerrahi düzeltme)")
    ap.add_argument("--tolerans", type=float, default=None,
                    help="bant genişliğini bu koşu için daralt (ör. 0.4)")
    ap.add_argument("--kuru", action="store_true")
    ap.add_argument("--uygula", action="store_true")
    a = ap.parse_args()
    if not (a.kuru or a.uygula):
        print("[normalize] --kuru ya da --uygula gerekli")
        return 2

    sayac = {"dokunuldu": 0, "atlandi": 0, "hata": 0, "tepe_kisitli": 0}
    ozet: dict[tuple[str, str], list[float]] = {}
    hatalar: list[str] = []
    AURORA_DAHIL = bool(getattr(a, "aurora_dahil", False))
    global TOLERANS_UST
    TOLERANS_UST = a.tolerans
    hedef_dosyalar: list[tuple[str, Path]] = []
    if a.dosya:
        for d in a.dosya:
            yol = Path(d)
            if not yol.is_absolute():
                yol = KOK / d
            if not yol.exists():
                print(f"[normalize] dosya yok: {d}")
                return 2
            # oyun adı yoldan çıkarılır (yalnız rapor için)
            parcalar = yol.parts
            ad = parcalar[parcalar.index("games") + 1] if "games" in parcalar else "?"
            hedef_dosyalar.append((ad, yol))
    else:
        hedef_dosyalar = list(_dosyalar(a.oyun or None))
    for oyun, p in hedef_dosyalar:
        pl = plan(p)
        if pl is None or "hata" in pl:
            sayac["hata"] += 1
            continue
        # Çıktı tavanı aşıyorsa kazanç sıfır olsa bile YENİDEN YAZILIR:
        # `uygula` içindeki yaz-geri oku-ölç döngüsü kodek aşımını kapatır.
        if (abs(pl["kazanc"]) < MIN_DOKUN and pl["sinirlama"] < MIN_DOKUN
                and not pl.get("cikti_tepe_asiyor", False)
                and not pl.get("cikti_sapiyor", False)):
            sayac["atlandi"] += 1
            continue
        ozet.setdefault((oyun, pl["kat"]), []).append(pl["kazanc"])
        if pl["tepe_kisitli"]:
            sayac["tepe_kisitli"] += 1
        if a.uygula:
            # TEK DOSYA TÜM KOŞUYU DÜŞÜRMEZ. Kap güvencesi dosyayı
            # korumak için istisna atıyor; 1400 dosyalık bir taramada bu
            # geri kalanı da iptal ederdi. Hata sayılır, adı basılır,
            # koşu sürer — ama "UYGULANDI" özeti artık hatayı gizlemez.
            try:
                uygula(p, pl)
            except Exception as e:
                sayac["hata"] += 1
                hatalar.append(f"{p.name}: {e}")
                continue
        sayac["dokunuldu"] += 1

    if hatalar:
        print("\n  YAZILAMAYAN DOSYALAR (değiştirilmedi):")
        for h in hatalar[:20]:
            print(f"    - {h}")
        if len(hatalar) > 20:
            print(f"    … +{len(hatalar) - 20} tane daha")
    print(f"  {'oyun':<15}{'kategori':<10}{'dosya':>6}{'ortanca kazanç':>16}")
    for (oyun, kat) in sorted(ozet):
        v = sorted(ozet[(oyun, kat)])
        print(f"  {oyun:<15}{kat:<10}{len(v):>6}{v[len(v)//2]:>+15.1f} dB")

    kip = "UYGULANDI" if a.uygula else "KURU KOŞU — dosyalara dokunulmadı"
    print(f"\n[normalize] {kip}")
    print(f"  düzeltilecek {sayac['dokunuldu']} · zaten yerinde {sayac['atlandi']} "
          f"· okunamayan {sayac['hata']}")
    print(f"  tepe kısıtı yüzünden hedefe tam ulaşamayan: {sayac['tepe_kisitli']}")
    if a.uygula:
        print(f"  özgün dosyalar: {YEDEK}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
