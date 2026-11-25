#!/usr/bin/env python3
"""PAYANDA — SES EFEKTLERİ ÜRETECİ.

ÜÇÜNCÜ TARAF SES DOSYASI YOK. Mozaik Sudoku'da kurulan desen sürüyor:
efektlerin tamamı burada sentezleniyor, hiçbir paket indirilmiyor.

════════════════════════════════════════════════════════════════════════
TEMAS SESİ BİLGİ TAŞIR — VE BU BİR OYNANIŞ KARARI, SÜS DEĞİL
════════════════════════════════════════════════════════════════════════
Oyuncunun bilmesi gereken tek şey "ne kadar iyi hizaladım". Ekranda bunun
göstergesi var (çubuk) ama ses de SÖYLEMELİ — GDD §7 her olayda en az üç
kanal istiyor ve üçüncü kanalın dekoratif olmaması gerekiyor.

Karşılığı burada: üç ayrı temas ailesi üretiliyor ve ayrımları ÖLÇÜLEBİLİR:
  · temas_iyi   — ALÇAK, TOK, kısa kuyruk (tam oturdu)
  · temas_orta  — orta perde, hafif sürtünme
  · temas_kotu  — TİZ, sürtünmeli, uzun kuyruk (kaydı)
Oyun ayrıca perdeyi hizalamaya göre ±%13 kaydırıyor (`ses.gd::temas`), yani
üç aile arasında sürekli bir geçiş var.

⚠ BU AYRIM ÖLÇÜLÜYOR, UMUT EDİLMİYOR. Aşağıdaki `olc()` üç ailenin baskın
spektral tepesini karşılaştırıyor; iyi ↔ kötü farkı en az `AYRIM_ESIGI`
kat olmalı. Değilse araç UYARI basar. "Kulağıma öyle geldi" bir ölçüt
değildir.

⚠ PERDE YÖNÜ ÖLÇÜMÜNÜN KÖR NOKTASI: spektral ağırlık merkezi ve ZCR,
sönümlenen seslerde yanlış yön verir (sudoku_ses.py künyesinde üç kez
ölçülerek bulundu). Buradaki ölçüm BASKIN SPEKTRAL TEPEyi izler.

Kullanım:
    python3 tools/assets/payanda_ses.py --olc     # üret ve ölç, yazma
    python3 tools/assets/payanda_ses.py           # üret ve yaz
"""
from __future__ import annotations

import argparse
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from muzik import SR, fm_can, tel, zarf, _tek_kutuplu, kaydet  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
CIKTI = KOK / "games" / "payanda" / "assets" / "audio"

## İyi ve kötü temasın baskın tepesi en az bu kat ayrışmalı.
AYRIM_ESIGI = 1.45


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


# ── BIRAKMA ────────────────────────────────────────────────────────────────
def birak(v: int = 0) -> np.ndarray:
    """Vinç kancası açılır — kısa metalik klik + mandal tıkırtısı.

    Oyuncunun girdisinin ANINDA karşılığı. 60 ms'den uzun olamaz: GDD §7
    "bırak → temas < 80 ms" diyor ve bu ses o pencerenin içinde bitmeli.
    """
    n = int(SR * 0.055)
    k = 1.0 + 0.06 * v
    x = _yuksek(n, 2600.0 * k, 21 + v * 5) * zarf(n, 0.0005, 0.012, 0.02, 0.10)
    x += fm_can(1850.0 * k, n, oran=4.7, derinlik=1.1) \
        * zarf(n, 0.0004, 0.010, 0.02, 0.12) * 0.42
    return _norm(x, 0.52)


# ── TEMAS: ÜÇ AİLE ─────────────────────────────────────────────────────────
def temas_iyi(v: int = 0) -> np.ndarray:
    """Tam oturdu — ALÇAK, TOK, kuyruksuz. Ağır bir şeyin yerine oturması."""
    n = int(SR * (0.17 + 0.01 * v))
    k = 1.0 + 0.04 * v
    x = _sine(165.0 * k, 72.0 * k, n) * zarf(n, 0.001, 0.05, 0.10, 0.30) * 1.0
    x += _gurultu(n, 900.0 * k, 31 + v * 9) \
        * zarf(n, 0.0008, 0.025, 0.04, 0.16) * 0.46
    # Gövdeye bir tutam ahşap/beton rezonansı: saf sinüs "oyuncak" duyulur.
    x += tel(118.0 * k, n, 0.984, 0.22) * zarf(n, 0.001, 0.04, 0.06, 0.26) * 0.30
    return _norm(x, 0.66)


def temas_orta(v: int = 0) -> np.ndarray:
    """Biraz kaydı — orta perde, duyulur bir sürtünme payı."""
    n = int(SR * (0.21 + 0.01 * v))
    k = 1.0 + 0.05 * v
    x = _sine(255.0 * k, 130.0 * k, n) * zarf(n, 0.001, 0.05, 0.12, 0.34) * 0.80
    x += _gurultu(n, 1700.0 * k, 41 + v * 6) \
        * zarf(n, 0.001, 0.05, 0.14, 0.34) * 0.60
    return _norm(x, 0.62)


def temas_kotu(v: int = 0) -> np.ndarray:
    """Kaydı — TİZ, sürtünmeli, uzun kuyruk. Oyuncu bakmadan anlar."""
    n = int(SR * (0.27 + 0.012 * v))
    k = 1.0 + 0.05 * v
    x = _yuksek(n, 1500.0 * k, 51 + v * 8) \
        * zarf(n, 0.002, 0.08, 0.26, 0.48) * 0.95
    x += _sine(430.0 * k, 300.0 * k, n) * zarf(n, 0.002, 0.07, 0.18, 0.40) * 0.42
    return _norm(x, 0.58)


def kesil(v: int = 0) -> np.ndarray:
    """Taşan parça kesilip düşer — kırılma + uzaklaşan düşüş."""
    n = int(SR * (0.34 + 0.02 * v))
    k = 1.0 + 0.06 * v
    x = _yuksek(n, 2200.0 * k, 61 + v * 4) * zarf(n, 0.001, 0.03, 0.08, 0.22) * 0.9
    # Düşen parçanın perdesi ALÇALIR (uzaklaşıyor ve çarpıyor).
    x += _sine(620.0 * k, 110.0 * k, n) * zarf(n, 0.002, 0.10, 0.22, 0.52) * 0.55
    return _norm(x, 0.56)


# ── TEKİL OLAYLAR ──────────────────────────────────────────────────────────
def _arpej(frekanslar: list[float], aralik: float, nota_sure: float,
           oran: float = 3.01, derinlik: float = 1.8,
           kazanc0: float = 0.55, kazanc_artis: float = 0.12) -> np.ndarray:
    """Yükselen arpej — notalar AYRIK, üst üste binmez.

    ════════════════════════════════════════════════════════════════════
    ⚠ NOTALAR NEDEN KISA VE AYRIK — ÖLÇÜM BUNU GEREKTİRDİ
    ════════════════════════════════════════════════════════════════════
    İlk yazımda notalar 75 ms arayla giriyor ve her biri sesin SONUNA
    kadar sönümleniyordu. İlk (en pes) nota hem en uzun hem en gürültülü
    olduğu için sesin son üçte birine o egemendi; iki ayrı ölçü de
    "alçalıyor" dedi (baskın tepe 0,63 · spektral tavan 0,18).
    
    Ölçüyü değiştirmek yerine SESİ düzelttim, çünkü ölçü haklıydı: üst
    üste binen uzun notalar kulakta da yükselen bir JEST değil, giderek
    kalınlaşan bir AKOR olur. Notalar artık kendi süreleri bitmeden bir
    sonraki başlamayacak kadar kısa; jest hem ölçülebilir hem duyulabilir
    biçimde yükseliyor.
    """
    n = int(SR * (aralik * (len(frekanslar) - 1) + nota_sure))
    x = np.zeros(n)
    m = int(SR * nota_sure)
    for i, f in enumerate(frekanslar):
        bas = int(SR * aralik * i)
        son = min(bas + m, n)
        uz = son - bas
        if uz < 64:
            continue
        x[bas:son] += fm_can(f, uz, oran=oran, derinlik=derinlik) \
            * zarf(uz, 0.004, 0.16, 0.14, 0.62) \
            * (kazanc0 + kazanc_artis * i)
    return x


def denge() -> np.ndarray:
    """İşlev dengesi sağlandı — YÜKSELEN üç nota. Pencereler yanıyor."""
    return _norm(_arpej([392.0, 523.25, 659.25], 0.115, 0.145), 0.58)


def devrildi() -> np.ndarray:
    """Kule devrildi — gıcırtı, çöküş, enkaz. ALÇALAN.

    ⚠ Bu bir CEZA sesi değil. Sahibin cümlesi "binayı YIKMADAN kule dikme"
    idi: devrilme kaçınılan bir son, alay edilen bir an değil. Ses ağır ve
    üzgün; komik ya da tiz bir "fail" tınısı YOK.
    """
    n = int(SR * 1.25)
    # Gıcırtı (ilk üçte bir) → gümbürtü → dağılan enkaz
    x = _sine(300.0, 92.0, n) * zarf(n, 0.01, 0.30, 0.22, 0.80) * 0.70
    x += _gurultu(n, 420.0, 71) * zarf(n, 0.02, 0.40, 0.30, 0.90) * 0.85
    rng = np.random.default_rng(73)
    for _ in range(9):
        t0 = int(rng.uniform(0.22, 0.92) * n)
        m = min(int(SR * 0.09), n - t0)
        if m > 64:
            x[t0:t0 + m] += _yuksek(m, 2400.0, int(rng.integers(1, 9999))) \
                * zarf(m, 0.001, 0.02, 0.04, 0.12) * float(rng.uniform(0.12, 0.3))
    return _norm(x, 0.70)


def dugme(v: int = 0) -> np.ndarray:
    """Arayüz tıkı — kısa, nötr, yolu kapatmayan."""
    n = int(SR * 0.055)
    k = 1.0 + 0.07 * v
    x = fm_can(880.0 * k, n, oran=5.1, derinlik=0.9) \
        * zarf(n, 0.0006, 0.012, 0.02, 0.12)
    x += _yuksek(n, 3400.0 * k, 81 + v * 3) * zarf(n, 0.0004, 0.008, 0.01, 0.08) * 0.3
    return _norm(x, 0.42)


def hedef() -> np.ndarray:
    """Hedef tamamlandı — dört nota, YÜKSELEN, kısa kutlama."""
    return _norm(_arpej([392.0, 493.88, 587.33, 783.99], 0.125, 0.155,
                        oran=2.01, derinlik=2.2, kazanc0=0.50,
                        kazanc_artis=0.10), 0.62)


def rekor() -> np.ndarray:
    """Yeni rekor — hedeften daha parlak ve bir oktav geniş."""
    return _norm(_arpej([523.25, 659.25, 783.99, 1046.5, 1318.5], 0.105,
                        0.135, oran=2.01, derinlik=2.4, kazanc0=0.42,
                        kazanc_artis=0.09), 0.64)


HAVUZLU = {
    "birak": (birak, 2),
    "temas_iyi": (temas_iyi, 3),
    "temas_orta": (temas_orta, 2),
    "temas_kotu": (temas_kotu, 2),
    "kesil": (kesil, 2),
    "dugme": (dugme, 2),
}
EFEKTLER = {
    "sfx/denge.ogg": (denge, "işlev dengesi sağlandı — YÜKSELEN"),
    "sfx/devrildi.ogg": (devrildi, "kule devrildi — ALÇALAN"),
    "sfx/hedef.ogg": (hedef, "hedef tamamlandı — YÜKSELEN"),
    "sfx/rekor.ogg": (rekor, "yeni rekor — YÜKSELEN"),
}
## ⚠ ÖLÇÜ TÜRE GÖRE: "yukari" tek sesli kaydırma (baskın tepe izlenir),
## "yukari_arp" çok sesli arpej (spektral tavan izlenir). Gerekçe
## `tavan_yonu` künyesinde; ÖNCEDEN yazılı, sonuca göre değil.
YON = {"sfx/denge.ogg": "yukari", "sfx/hedef.ogg": "yukari",
       "sfx/rekor.ogg": "yukari", "sfx/devrildi.ogg": "asagi"}


def baskin_tepe(x: np.ndarray) -> float:
    """Sesin baskın spektral tepesi (Hz). 60 Hz altı yok sayılır."""
    if x.size < 128:
        return 0.0
    pen = np.abs(np.fft.rfft(x * np.hanning(x.size)))
    frek = np.fft.rfftfreq(x.size, 1.0 / SR)
    gecerli = frek >= 60.0
    if not np.any(gecerli):
        return 0.0
    return float(frek[gecerli][int(np.argmax(pen[gecerli]))])


def perde_yonu(x: np.ndarray) -> float:
    """Perde yönü — son üçte birin baskın tepesi / ilk üçte birin.

    ⚠ AĞIRLIK MERKEZİ YA DA ZCR KULLANILMAZ. İkisi de sönümlenen seste
    yanlış yön verir: üst harmonikler önce ölür, perde ne yaparsa yapsın
    ölçüm "alçaldı" der. Künyenin tamamı `sudoku_ses.py` içinde.
    """
    esik = float(np.max(np.abs(x))) * 0.06
    if esik <= 0.0:
        return 1.0
    dolu = np.flatnonzero(np.abs(x) >= esik)
    if dolu.size < 2:
        return 1.0
    y = x[dolu[0]:dolu[-1] + 1]
    ucte = max(y.size // 3, 64)
    a = baskin_tepe(y[:ucte])
    b = baskin_tepe(y[-ucte:])
    if a <= 0.0 or b <= 0.0:
        return 1.0
    return b / a


def tavan(x: np.ndarray, oran: float = 0.35) -> float:
    """Belirgin en YÜKSEK bileşen (Hz) — tepe genliğin `oran`ı üstündekiler."""
    if x.size < 128:
        return 0.0
    pen = np.abs(np.fft.rfft(x * np.hanning(x.size)))
    frek = np.fft.rfftfreq(x.size, 1.0 / SR)
    gecerli = frek >= 60.0
    if not np.any(gecerli):
        return 0.0
    pen = pen[gecerli]
    frek = frek[gecerli]
    esik = float(np.max(pen)) * oran
    ust = np.flatnonzero(pen >= esik)
    if ust.size == 0:
        return 0.0
    return float(frek[ust[-1]])


def tavan_yonu(x: np.ndarray) -> float:
    """Spektral TAVANIN yönü — çok sesli jestler için doğru ölçü.

    ════════════════════════════════════════════════════════════════════
    ⚠ ÇOK SESLİ ARPEJDE BASKIN TEPE YÖN GÖSTERMEZ — ÖLÇÜLDÜ
    ════════════════════════════════════════════════════════════════════
    `denge`, `hedef` ve `rekor` yükselen arpejlerdir: notalar 75–85 ms
    arayla giriyor ve uzun sönümleniyor. İLK nota hem en uzun çalıyor hem
    en gürültülü; bu yüzden sesin son üçte birinde de BASKIN tepe odur ve
    `perde_yonu` "alçaldı" der (0,63 · 0,32 · 0,66 ölçüldü). Oysa
    oyuncunun duyduğu jest açıkça YÜKSELİYOR.
    
    Kusur seste değil ÖLÇÜMDEYDİ. Tek sesli bir kaydırmada (kesil,
    devrildi) perde = baskın tepe; çok sesli bir arpejde jest, spektrumun
    TAVANINDA yaşar — her yeni (daha tiz) nota tavanı yukarı iter.
    
    ⚠ ÖLÇÜ SESİN TÜRÜNE GÖRE SEÇİLİR, SONUCUNA GÖRE DEĞİL. Hangi sesin
    hangi ölçüyle bakılacağı `YON` tablosunda ÖNCEDEN yazılıdır
    ("yukari" tek sesli · "yukari_arp" arpej). Geçene kadar ölçü
    değiştirmek kapıyı onay makinesine çevirir.
    """
    esik = float(np.max(np.abs(x))) * 0.06
    if esik <= 0.0:
        return 1.0
    dolu = np.flatnonzero(np.abs(x) >= esik)
    if dolu.size < 2:
        return 1.0
    y = x[dolu[0]:dolu[-1] + 1]
    ucte = max(y.size // 3, 64)
    a = tavan(y[:ucte])
    b = tavan(y[-ucte:])
    if a <= 0.0 or b <= 0.0:
        return 1.0
    return b / a


def olc(ad: str, x: np.ndarray, beklenen_yon: str = "") -> list[str]:
    uyari: list[str] = []
    tepe = float(np.max(np.abs(x)))
    rms = float(np.sqrt(np.mean(x ** 2)))
    kirpik = int(np.sum(np.abs(x) > 0.999))
    sure = x.size / SR
    arp = beklenen_yon.endswith("_arp")
    yon = tavan_yonu(x) if arp else perde_yonu(x)
    if tepe > 0.95:
        uyari.append("tepe %.2f — sınırlayıcıya çok yakın" % tepe)
    if kirpik > 0:
        uyari.append("%d örnek kırpık" % kirpik)
    if rms < 0.01:
        uyari.append("RMS %.4f — neredeyse sessiz" % rms)
    if sure > 2.0:
        uyari.append("%.2f sn — efekt için uzun" % sure)
    if beklenen_yon.startswith("yukari") and yon < 1.05:
        uyari.append("%s YÜKSELMELİ ama oran %.2f"
                     % ("tavan" if arp else "perde", yon))
    if beklenen_yon == "asagi" and yon > 0.95:
        uyari.append("perde ALÇALMALI ama oran %.2f" % yon)
    print("  %-22s %5.2f sn · tepe %.2f · RMS %.3f · %s ×%.2f · F %.0f Hz"
          % (ad, sure, tepe, rms, "tavan" if arp else "perde", yon,
             baskin_tepe(x)))
    return uyari


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--olc", action="store_true", help="üret ve ölç, yazma")
    a = ap.parse_args()

    kusur = 0
    tepeler: dict[str, list[float]] = {}
    print("[ses] havuzlu efektler (tekrar eden olaylar)")
    for ad, (uret, kac) in sorted(HAVUZLU.items()):
        for v in range(kac):
            x = uret(v).astype(np.float32)
            yol = "sfx/%s_%d.ogg" % (ad, v + 1)
            for u in olc(yol, x):
                print("      ⚠ %s" % u)
                kusur += 1
            tepeler.setdefault(ad, []).append(baskin_tepe(x))
            if not a.olc:
                kaydet(x, CIKTI / yol)
    print("[ses] tekil efektler")
    for yol, (uret, _aciklama) in sorted(EFEKTLER.items()):
        x = uret().astype(np.float32)
        for u in olc(yol, x, YON.get(yol, "")):
            print("      ⚠ %s" % u)
            kusur += 1
        if not a.olc:
            kaydet(x, CIKTI / yol)

    # ── TEMAS AİLELERİ GERÇEKTEN AYRIŞIYOR MU ─────────────────────────────
    # ⚠ BU DENETİM OLMADAN ÜÇ AİLE "AYNI SESİN ÜÇ KOPYASI" OLABİLİR ve
    # hiçbir test bunu görmez: dosyalar var, oyun onları çalıyor, çökme yok.
    # Depodaki en pahalı kusur sınıfı budur (`umuty-sessiz-yol-kusurlari`).
    print("[ses] temas ailelerinin ayrımı")
    iyi = float(np.mean(tepeler.get("temas_iyi", [0.0])))
    orta = float(np.mean(tepeler.get("temas_orta", [0.0])))
    kotu = float(np.mean(tepeler.get("temas_kotu", [0.0])))
    print("  iyi %.0f Hz · orta %.0f Hz · kötü %.0f Hz  (kötü/iyi = ×%.2f)"
          % (iyi, orta, kotu, (kotu / iyi) if iyi > 0 else 0.0))
    if iyi <= 0.0 or kotu / iyi < AYRIM_ESIGI:
        print("      ⚠ iyi ↔ kötü ayrımı %.2f kat — eşik %.2f. Oyuncu "
              "hizalamasını KULAKTAN anlayamaz." % (kotu / max(iyi, 1e-9),
                                                    AYRIM_ESIGI))
        kusur += 1
    if not (iyi < orta < kotu):
        print("      ⚠ üç aile perde sırasına göre DİZİLMİYOR "
              "(iyi < orta < kötü olmalı)")
        kusur += 1

    if kusur:
        print("[ses] %d ölçülebilir uyarı" % kusur)
    else:
        print("[ses] ✓ ölçülebilir kusur yok (kulak yargısı dinleyende)")
    if not a.olc:
        print("[ses] -> %s" % CIKTI.relative_to(KOK))
    return 1 if kusur else 0


if __name__ == "__main__":
    sys.exit(main())
