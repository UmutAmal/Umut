#!/usr/bin/env python3
"""İLMEK — SES EFEKTLERİ ÜRETECİ.

ÜÇÜNCÜ TARAF SES DOSYASI YOK. Mozaik Sudoku'da kurulan, payanda'da süren
desen devam ediyor: efektlerin tamamı burada sentezleniyor.

════════════════════════════════════════════════════════════════════════
SES KURALI ÖĞRETİR — VE ÖĞRETTİĞİ ÖLÇÜLÜR
════════════════════════════════════════════════════════════════════════
Bu oyunun tek büyük UX riski GDD §7'de yazılı: *oyuncu neden
temizlenmediğini anlamazsa oyun bozuk sanılır.* Metin çözüm değil (mobilde
kimse okumaz). Üç kanal var ve üçü de aynı şeyi söylüyor; bu dosya SES
kanalıdır.

Taşıyıcı fikir: **her ipliğin kendi notası VE kendi zaman yuvası var.**

    iplik 0 (kök boya kırmızısı) → C4  261,63 Hz → 1. yuva
    iplik 1 (çivit mavisi)       → E4  329,63 Hz → 2. yuva
    iplik 2 (safran sarısı)      → G4  392,00 Hz → 3. yuva

  · Hat GİTTİ   → üç yuva da çalar. Majör üçlü tamamlanır: ÇÖZÜLDÜ.
  · Hat GİTMEDİ → eksik ipliğin YUVASI SESSİZ kalır; yerinde yalnız kuru
    bir tık (mekik boşa çarpar) duyulur. Akort tamamlanmaz.

Oyuncu iki duyma sonrasında şunu öğrenir: "sarı yuva susuyorsa sarı
eksik". Görsel katman (eksik ipliğin renginde nabız) aynı cümleyi kurar;
iki kanal birbirini doğrular.

⚠ BU AYRIM UMUT EDİLMİYOR, ÖLÇÜLÜYOR. Aşağıdaki `yuva_enerji()` her
yuvada o ipliğin KENDİ frekansındaki enerjiyi Goertzel ile ölçüyor:

    POZİTİF KONTROL  `akort` → ÜÇ yuvanın üçünde de nota VAR olmalı.
    ASIL ÖLÇÜM       `tikali_i` → i. yuvada nota `ESIK_EKSIK` kat ZAYIF,
                     öteki iki yuva ise akorttakiyle KARŞILAŞTIRILABİLİR
                     (yoksa "sustu" değil "ses kısıldı" olurdu).

Pozitif kontrol olmadan "eksik nota ölçülemedi" ile "ölçüm çalışmıyor"
ayırt edilemez; depo bu dersi özgünlük kapısında üç kez ödedi
(`docs/YENI_PROJELER_ARGE.md`).

⚠ EŞİKLER SONUÇTAN ÖNCE YAZILDI. Geçene kadar eşik indirmek kapıyı onay
makinesine çevirir (`umuty-olculmus-karari-bozma`).

Kullanım:
    python3 tools/assets/ilmek_ses.py --olc     # üret ve ölç, yazma
    python3 tools/assets/ilmek_ses.py           # üret ve yaz
"""
from __future__ import annotations

import argparse
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from muzik import SR, fm_can, tel, zarf, _tek_kutuplu, kaydet  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
CIKTI = KOK / "games" / "ilmek" / "assets" / "audio"

# ── ÖLÇÜLEN SABİTLER ───────────────────────────────────────────────────────
## İpliklerin notaları. ⚠ MAJÖR ÜÇLÜ (4:5:6) KASITLI: üçü birlikte
## ÇÖZÜLMÜŞ duyulmalı, çünkü oyunun ödül anı "hat gitti"dir. İki nota
## tek başına (eksik akort) çözülmemiş kalır — tam olarak istenen his.
IPLIK_HZ = [261.63, 329.63, 392.00]   # C4 · E4 · G4
IPLIK_AD = ["kırmızı", "mavi", "sarı"]

YUVA = 0.088          ## yuvalar arası (s) — iplik sırası zamanda da var
YUVA_BOY = 0.075      ## ölçüm penceresi (s)

## Eksik ipliğin yuvasındaki nota en az bu kat zayıf olmalı.
ESIK_EKSIK = 6.0
## Duran ipliklerin yuvası akorttakinin en az bu kadarı olmalı
## (yoksa "o yuva sustu" değil "ses kısıldı" demektir).
ESIK_DURAN = 0.35


def _gurultu(n: int, kesim: float, tohum: int = 3) -> np.ndarray:
    rng = np.random.default_rng(tohum)
    return _tek_kutuplu(rng.standard_normal(n), np.full(n, kesim))


def _yuksek(n: int, kesim: float, tohum: int = 5) -> np.ndarray:
    rng = np.random.default_rng(tohum)
    g = rng.standard_normal(n)
    return g - _tek_kutuplu(g, np.full(n, kesim))


def _sine(f0: float, f1: float, n: int) -> np.ndarray:
    f = np.linspace(f0, f1, n)
    return np.sin(2.0 * np.pi * np.cumsum(f) / SR)


def _norm(x: np.ndarray, hedef: float) -> np.ndarray:
    t = float(np.max(np.abs(x))) or 1.0
    return (x / t) * hedef


def _yaz(hedef: np.ndarray, parca: np.ndarray, konum: int,
         kazanc: float) -> None:
    son = min(konum + parca.size, hedef.size)
    if son > konum:
        hedef[konum:son] += parca[:son - konum] * kazanc


# ── İPLİĞİN SESİ ───────────────────────────────────────────────────────────
def _iplik_notasi(f: float, sure: float, parlak: float = 0.46) -> np.ndarray:
    """Tek bir ipliğin sesi — ÇEKİLEN TEL (Karplus–Strong).

    ⚠ ÇAN DEĞİL TEL. Oyunun kimliği tezgâh; çan tınısı (FM) onu arcade'e
    çeker ve tam da sahibin "jenerik" dediği yere düşer. Karplus–Strong
    fiziksel olarak gerilmiş bir telin kendisi: dokuma sesi oradan geliyor.
    """
    n = int(SR * sure)
    x = tel(f, n, 0.9968, parlak)
    return x * zarf(n, 0.0008, 0.12, 0.30, 0.56)


def _mekik_tiki(sure: float = 0.030, tohum: int = 17) -> np.ndarray:
    """Mekik boşa çarpar — KURU, PERDESİZ tık.

    ⚠ FREKANSI KASITLI OLARAK ÜÇ NOTANIN ÜSTÜNDE (yüksek geçiren 1800 Hz).
    Eksik ipliğin yuvasında çalan bu ses, ÖLÇÜLEN frekanslara (262 · 330 ·
    392 Hz) enerji sızdırmamalı; sızdırsaydı ölçüm "nota var" derdi ve
    ayrımı kendi sesimizle yok etmiş olurduk.
    """
    n = int(SR * sure)
    x = _yuksek(n, 1800.0, tohum) * zarf(n, 0.0006, 0.10, 0.02, 0.30)
    return _norm(x, 0.625)


def _tezgah_nefesi(n: int, tohum: int = 11) -> np.ndarray:
    """Altta gezen mekik hışırtısı — dokuma hareketinin havası."""
    x = _gurultu(n, 1300.0, tohum)
    zarf_h = np.concatenate([
        np.linspace(0.0, 1.0, int(n * 0.18), endpoint=False),
        np.linspace(1.0, 0.0, n - int(n * 0.18)),
    ])[:n]
    return x * zarf_h


# ── HAT GİTTİ: ÜÇ YUVA DA ÇALAR ────────────────────────────────────────────
def akort(v: int = 0) -> np.ndarray:
    """Hat dokundu ve GİTTİ — üç iplik, üç yuva, tamamlanan akort."""
    n = int(SR * (0.72 + 0.02 * v))
    x = np.zeros(n)
    k = 1.0 + 0.004 * v           # varyantlar arası mikro perde farkı
    for i, f in enumerate(IPLIK_HZ):
        _yaz(x, _iplik_notasi(f * k, 0.62 - 0.10 * i), int(SR * YUVA * i),
             0.92 - 0.05 * i)
    _yaz(x, _tezgah_nefesi(int(SR * 0.34), 11 + v * 3), 0, 0.17)
    return _norm(x, 0.875)


# ── HAT GİTMEDİ: EKSİK İPLİĞİN YUVASI SUSAR ────────────────────────────────
def tikali(eksik: int) -> np.ndarray:
    """Hat DOLU ama gitmedi — eksik ipliğin yuvasında yalnız kuru tık.

    ⚠ BU SES BİR CEZA DEĞİL BİR BİLGİ. Oyuncu hata yapmadı; kural böyle.
    Sert, alaycı ya da "buzzer" tınısı YOK — akort sadece TAMAMLANMIYOR.
    Çözülmemişlik duygusu eksiklikten geliyor, gürültüden değil.
    """
    n = int(SR * 0.66)
    x = np.zeros(n)
    for i, f in enumerate(IPLIK_HZ):
        konum = int(SR * YUVA * i)
        if i == eksik:
            _yaz(x, _mekik_tiki(0.030, 17 + i * 5), konum, 0.30)
            continue
        _yaz(x, _iplik_notasi(f, 0.54 - 0.08 * i, 0.40), konum, 0.80)
    # Gerilmiş ama dokunmamış çözgü: çok alçak, sabit bir gerilim.
    _yaz(x, _sine(146.0, 143.0, int(SR * 0.42))
         * zarf(int(SR * 0.42), 0.04, 0.30, 0.42, 0.40), 0, 0.14)
    return _norm(x, 0.775)


def _tikali_bozuk(eksik: int) -> np.ndarray:
    """YALNIZ ÖLÇÜM İÇİN — oyunda KULLANILMAZ.

    Eksik ipliğin notasını kaldırmak yerine sesini kısan "makul" kusur.
    Negatif kontrolün sinyali budur; ölçüm bunu reddetmek zorunda.
    """
    n = int(SR * 0.66)
    x = np.zeros(n)
    for i, f in enumerate(IPLIK_HZ):
        konum = int(SR * YUVA * i)
        kaz = 0.80 if i != eksik else 0.80 / 3.0     # "kıstım" kusuru
        _yaz(x, _iplik_notasi(f, 0.54 - 0.08 * i, 0.40), konum, kaz)
    return _norm(x, 0.775)


# ── OYUNCU EYLEMLERİ ───────────────────────────────────────────────────────
def al(v: int = 0) -> np.ndarray:
    """Parça tepsiden alındı — ipliğin tezgâhtan kalkışı. ÇOK kısa."""
    n = int(SR * 0.042)
    k = 1.0 + 0.08 * v
    x = _yuksek(n, 2900.0 * k, 23 + v * 7) * zarf(n, 0.0005, 0.10, 0.02, 0.30)
    x += fm_can(1240.0 * k, n, oran=3.4, derinlik=0.7) \
        * zarf(n, 0.0005, 0.12, 0.02, 0.26) * 0.34
    return _norm(x, 0.500)


def yerlesti(v: int = 0) -> np.ndarray:
    """Parça tahtaya kondu — tahta tezgâha TOK bir "tak".

    Oyuncunun bir oturumda yüzlerce kez duyacağı ses: kısa, alçak,
    yolu kapatmayan. Uzun ya da parlak olsaydı matkaba dönerdi.
    """
    n = int(SR * (0.105 + 0.006 * v))
    k = 1.0 + 0.045 * v
    x = _sine(196.0 * k, 104.0 * k, n) * zarf(n, 0.0008, 0.08, 0.10, 0.40)
    x += _gurultu(n, 1150.0 * k, 29 + v * 4) \
        * zarf(n, 0.0006, 0.06, 0.03, 0.22) * 0.44
    x += tel(131.0 * k, n, 0.976, 0.18) \
        * zarf(n, 0.001, 0.10, 0.06, 0.34) * 0.26
    return _norm(x, 0.675)


def gecersiz(v: int = 0) -> np.ndarray:
    """Buraya konmaz — BOĞUK (GDD §7).

    ⚠ TİZ BİR "HATA" SESİ DEĞİL. Oyuncu bir şeyi deniyor, suç işlemiyor;
    parça sığmıyorsa ses de sönüyor. Alçak geçiren 520 Hz: yolu hiç
    açmayan, kendini geri çeken bir tınısı var.
    """
    n = int(SR * (0.085 + 0.005 * v))
    x = _gurultu(n, 520.0, 37 + v * 6) * zarf(n, 0.004, 0.22, 0.08, 0.60)
    x += _sine(138.0, 116.0, n) * zarf(n, 0.006, 0.20, 0.10, 0.56) * 0.6
    return _norm(x, 0.375)


def dugme(v: int = 0) -> np.ndarray:
    """Arayüz tıkı — kısa, nötr."""
    n = int(SR * 0.050)
    k = 1.0 + 0.07 * v
    x = fm_can(760.0 * k, n, oran=4.3, derinlik=0.8) \
        * zarf(n, 0.0006, 0.012, 0.02, 0.12)
    x += _yuksek(n, 3200.0 * k, 83 + v * 3) \
        * zarf(n, 0.0004, 0.008, 0.01, 0.08) * 0.28
    return _norm(x, 0.500)


# ── TEKİL OLAYLAR ──────────────────────────────────────────────────────────
def bitti() -> np.ndarray:
    """Tıkandı — akort SÖNER (GDD §7).

    Üç nota birlikte girer ve birlikte perdesini kaybeder: dokuma
    gevşiyor. ⚠ Alçalma var ama "fail" tınısı yok; oyun biterken
    oyuncuyla dalga geçilmez.
    """
    n = int(SR * 1.45)
    x = np.zeros(n)
    for i, f in enumerate(IPLIK_HZ):
        _yaz(x, _iplik_notasi(f * 0.5, 1.35, 0.30), int(SR * 0.045 * i),
             0.70 - 0.08 * i)
    # Gevşeyen gerginlik: alçalan bir kaydırma, çok alçak.
    _yaz(x, _sine(196.0, 72.0, n) * zarf(n, 0.02, 0.34, 0.26, 0.60), 0, 0.42)
    _yaz(x, _tezgah_nefesi(int(SR * 0.9), 47), int(SR * 0.1), 0.10)
    return _norm(x, 0.750)


def rekor() -> np.ndarray:
    """Yeni rekor — akort bir OKTAV yukarıdan, parlak ve YÜKSELEN."""
    n = int(SR * 1.05)
    x = np.zeros(n)
    diziler = [IPLIK_HZ[0], IPLIK_HZ[1], IPLIK_HZ[2],
               IPLIK_HZ[0] * 2.0, IPLIK_HZ[1] * 2.0, IPLIK_HZ[2] * 2.0]
    for i, f in enumerate(diziler):
        _yaz(x, _iplik_notasi(f, 0.42, 0.52), int(SR * 0.082 * i),
             0.52 + 0.07 * i)
    return _norm(x, 0.800)


def seri() -> np.ndarray:
    """Zincirleme temizlik (kesişen satır+sütun) — akort iki kez, ikincisi
    daha tiz. Oyuncu kombonun BÜYÜDÜĞÜNÜ duyar."""
    n = int(SR * 0.95)
    x = np.zeros(n)
    for i, f in enumerate(IPLIK_HZ):
        _yaz(x, _iplik_notasi(f, 0.50, 0.46), int(SR * 0.070 * i), 0.80)
    for i, f in enumerate(IPLIK_HZ):
        _yaz(x, _iplik_notasi(f * 1.5, 0.46, 0.54),
             int(SR * (0.30 + 0.070 * i)), 0.72)
    return _norm(x, 0.825)


# ── ÖLÇÜM ──────────────────────────────────────────────────────────────────
def yuva_enerji(x: np.ndarray, f: float, yuva_no: int) -> float:
    """`yuva_no` penceresinde `f` frekansındaki enerji (Goertzel).

    ⚠ FFT ZİRVESİ DEĞİL, HEDEF FREKANSTA KORELASYON. Zirve aramak "en
    yüksek bileşen hangisi" sorusunu cevaplar; bizim sorumuz "TAM OLARAK
    bu nota çaldı mı". Komşu notanın harmoniği zirveyi kaçırtabilir,
    korelasyon kaçırtamaz.
    """
    bas = int(SR * YUVA * yuva_no)
    son = min(bas + int(SR * YUVA_BOY), x.size)
    if son - bas < 256:
        return 0.0
    y = x[bas:son] * np.hanning(son - bas)
    t = np.arange(y.size) / SR
    return float(np.abs(np.sum(y * np.exp(-2j * np.pi * f * t))) / y.size)


def baskin_tepe(x: np.ndarray) -> float:
    if x.size < 128:
        return 0.0
    pen = np.abs(np.fft.rfft(x * np.hanning(x.size)))
    frek = np.fft.rfftfreq(x.size, 1.0 / SR)
    g = frek >= 60.0
    if not np.any(g):
        return 0.0
    return float(frek[g][int(np.argmax(pen[g]))])


def olc(ad: str, x: np.ndarray, azami_sure: float = 2.0) -> list[str]:
    uyari: list[str] = []
    tepe = float(np.max(np.abs(x)))
    rms = float(np.sqrt(np.mean(x ** 2)))
    kirpik = int(np.sum(np.abs(x) > 0.999))
    sure = x.size / SR
    if tepe > 0.95:
        uyari.append("tepe %.2f — sınırlayıcıya çok yakın" % tepe)
    if kirpik > 0:
        uyari.append("%d örnek kırpık" % kirpik)
    if rms < 0.01:
        uyari.append("RMS %.4f — neredeyse sessiz" % rms)
    if sure > azami_sure:
        uyari.append("%.2f sn — bu olay için uzun" % sure)
    print("  %-24s %5.2f sn · tepe %.2f · RMS %.3f · F %.0f Hz"
          % (ad, sure, tepe, rms, baskin_tepe(x)))
    return uyari


HAVUZLU = {
    "al": (al, 2),
    "yerlesti": (yerlesti, 3),
    "gecersiz": (gecersiz, 2),
    "dugme": (dugme, 2),
    "akort": (akort, 2),
}
TEKIL = {
    "sfx/bitti.ogg": (bitti, "tıkandı — akort söner", 2.0),
    "sfx/rekor.ogg": (rekor, "yeni rekor — YÜKSELEN", 1.5),
    "sfx/seri.ogg": (seri, "zincirleme temizlik", 1.5),
}


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--olc", action="store_true", help="üret ve ölç, yazma")
    a = ap.parse_args()

    kusur = 0
    print("[ses] havuzlu efektler (tekrar eden olaylar)")
    for ad, (uret, kac) in sorted(HAVUZLU.items()):
        for v in range(kac):
            x = uret(v).astype(np.float32)
            yol = "sfx/%s_%d.ogg" % (ad, v + 1)
            for u in olc(yol, x):
                print("      ⚠ %s" % u)
                kusur += 1
            if not a.olc:
                kaydet(x, CIKTI / yol)

    print("[ses] tıkalı hat — eksik ipliğe göre ÜÇ ayrı ses")
    tik = {}
    for i in range(3):
        x = tikali(i).astype(np.float32)
        tik[i] = x
        yol = "sfx/tikali_%d.ogg" % i
        for u in olc("%s (%s eksik)" % (yol, IPLIK_AD[i]), x):
            print("      ⚠ %s" % u)
            kusur += 1
        if not a.olc:
            kaydet(x, CIKTI / yol)

    print("[ses] tekil efektler")
    for yol, (uret, _aciklama, azami) in sorted(TEKIL.items()):
        x = uret().astype(np.float32)
        for u in olc(yol, x, azami):
            print("      ⚠ %s" % u)
            kusur += 1
        if not a.olc:
            kaydet(x, CIKTI / yol)

    # ── ASIL ÖLÇÜM: EKSİK İPLİK GERÇEKTEN SUSUYOR MU ──────────────────────
    print("\n[ses] ═══ KURAL SESTE DUYULUYOR MU ═══")
    taban = akort(0).astype(np.float32)

    print("  POZİTİF KONTROL — `akort` üç yuvada da nota taşımalı:")
    ref = []
    for i, f in enumerate(IPLIK_HZ):
        e = yuva_enerji(taban, f, i)
        ref.append(e)
        print("    yuva %d · %-8s %6.1f Hz → %.5f" % (i, IPLIK_AD[i], f, e))
    zayif = min(ref)
    if zayif <= 0.0 or max(ref) / max(zayif, 1e-12) > 20.0:
        print("      ⚠ akortun üç yuvası ÇOK DENGESİZ (oran %.1f) — ölçüm "
              "tabanı güvenilmez, yargı verilemez." % (max(ref) / max(zayif, 1e-12)))
        kusur += 1

    print("  ASIL ÖLÇÜM — `tikali_i` i. yuvada SUSMALI:")
    for i in range(3):
        x = tik[i]
        kendi = yuva_enerji(x, IPLIK_HZ[i], i)
        oran = ref[i] / max(kendi, 1e-12)
        durum = "✓" if oran >= ESIK_EKSIK else "✗"
        print("    %s %s eksik → kendi yuvası akorttan ×%.1f zayıf "
              "(eşik ×%.1f)" % (durum, IPLIK_AD[i], oran, ESIK_EKSIK))
        if oran < ESIK_EKSIK:
            print("      ⚠ eksik iplik DUYULMUYOR değil, DUYULUYOR. Oyuncu "
                  "hangi ipliğin eksik olduğunu sesten ayırt edemez.")
            kusur += 1
        for j in range(3):
            if j == i:
                continue
            e = yuva_enerji(x, IPLIK_HZ[j], j)
            p = e / max(ref[j], 1e-12)
            if p < ESIK_DURAN:
                print("      ⚠ %s ipliği de zayıfladı (akortun %%%.0f'i) — "
                      "bu 'yuva sustu' değil 'ses kısıldı' demek."
                      % (IPLIK_AD[j], p * 100.0))
                kusur += 1

    # ── NEGATİF KONTROL: ÖLÇÜM BOZUK BİR SESİ REDDEDİYOR MU ───────────────
    # ⚠ İLK KOŞUDA ÜÇ ÖLÇÜM DE GEÇTİ. Geçen bir ölçüm, ÇALIŞAN bir ölçüm
    # demek değildir: `yuva_enerji` her zaman sıfıra yakın dönseydi de üç
    # oran sonsuz çıkar ve kapı yeşil yanardı.
    #
    # ⚠ İLK NEGATİF KONTROLÜM TOTOLOJİYDİ. Tam akortu ölçüye verip
    # `ref[i]/ref[i]` hesaplıyordu; sonuç tanımı gereği ×1,00 ve hiçbir
    # şey kanıtlamıyordu. Aynı sinyali kendine bölmek ölçüm değildir.
    #
    # Gerçek karşıt test BAŞKA bir sinyal ister: `_tikali_bozuk(i)` akla
    # gelen en olası kusuru taklit ediyor — "notayı kaldırmak yerine
    # SESİNİ KISTIM". Oyuncu açısından bu kusur ÖLÜMCÜL (yuva susmuyor,
    # yalnız kısılıyor; eksik iplik ayırt edilemiyor) ama kodda masum
    # görünür. Ölçüm üçünü de REDDETMEK zorunda; etmezse yukarıdaki üç
    # yeşil yargı değildir (`umuty-karsit-test-kapisi`).
    print("  NEGATİF KONTROL — 'notayı kaldırmadım, kıstım' kusuru "
          "reddedilmeli:")
    yanlis_gecen = 0
    for i in range(3):
        bozuk = _tikali_bozuk(i).astype(np.float32)
        oran = ref[i] / max(yuva_enerji(bozuk, IPLIK_HZ[i], i), 1e-12)
        gecti = oran >= ESIK_EKSIK
        print("    %s %s yuvası kısık çalıyor → ×%.2f "
              "(eşiği geçerse ÖLÇÜM BOZUK)"
              % ("✗" if gecti else "✓", IPLIK_AD[i], oran))
        if gecti:
            yanlis_gecen += 1
    if yanlis_gecen:
        print("      ⚠ ÖLÇÜM BOZUK: kısılmış notayı 'yok' sayıyor. "
              "Yukarıdaki üç yeşil YARGI DEĞİL.")
        kusur += 10

    if kusur:
        print("\n[ses] %d ölçülebilir uyarı" % kusur)
    else:
        print("\n[ses] ✓ ölçülebilir kusur yok (kulak yargısı dinleyende)")
    if not a.olc:
        print("[ses] -> %s" % CIKTI.relative_to(KOK))
    return 1 if kusur else 0


if __name__ == "__main__":
    sys.exit(main())
