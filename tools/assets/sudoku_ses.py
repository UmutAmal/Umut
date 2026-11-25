#!/usr/bin/env python3
"""MOZAİK SUDOKU — ÖZGÜN SES EFEKTLERİ.

NEDEN AYRI BİR ÜRETEÇ
─────────────────────
Bu oyunun ses ihtiyacı hazır paketlerde YOK: dokuz (16×16'da on altı) adet
PERDELİ rakam tonu. Hiçbir CC0 paketi "aynı dizide, art arda basıldığında
uyumlu kalan N nota" vermiyor; Kenney/Freesound'dan toplanan tekil "beep"ler
dizisel değil ve ikisi üst üste gelince kakofoni oluyor.

Bu KOZMETİK bir ayrıntı değil, ölçülebilir bir oynanış kararı: sudoku'da
oyuncu saniyede iki tuşa basabiliyor. Diyatonik ya da rastgele perdelerde
bu gürültüdür. PENTATONİK dizide hangi iki nota üst üste gelirse gelsin
uyumlu kalır — dizi içinde yarım ses ve artık dörtlü yoktur.

Sentez ilkelleri `muzik.py`den gelir (FM çan, Karplus-Strong tel, şekillenmiş
gürültü, zarf). Aynı motor = aynı oda; efektler müzikle aynı dünyadan.

DÜRÜSTLÜK NOTU: bu aracı yazan üretilen sesi DİNLEYEMEZ. Ölçülebilen her şey
burada denetlenir (tepe, RMS, süre, kırpılma, perde YÖNÜ). Kulak yargısı
sahibinindir.

PERDE YÖNÜ ÖLÇÜLÜR, TAHMİN EDİLMEZ
──────────────────────────────────
Yükselen perde başarı, alçalan perde kayıp demektir. Depoda bu bir kez
ölçümle seçildi (`tools/qa/pitchdir.py`, okey kazanma/kaybetme sesleri). Burada
tasarım gereği: grup/bitiş/seri YÜKSELİR, hata ALÇALIR. Araç bunu üretimden
sonra kendi ölçer ve yanlışsa UYARIR.

KULLANIM
────────
    python3 tools/assets/sudoku_ses.py            # üret + ölç + yaz
    python3 tools/assets/sudoku_ses.py --olc      # yalnız ölç, yazma
"""
from __future__ import annotations

import argparse
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from muzik import SR, fm_can, tel, zarf, _tek_kutuplu, kaydet  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
CIKTI = KOK / "games" / "sudoku-mozaik" / "assets" / "audio"

# ── PENTATONİK DİZİ ────────────────────────────────────────────────────────
# Major pentatonik yarım ses aralıkları: 0 2 4 7 9. On altı nota için dizi
# üç oktava sarılır. Kök C4 (MIDI 60) seçildi: telefon hoparlörünün
# verimli bandının ortasında (200–3000 Hz) ve tiz uçta cızırtı yapmıyor.
PENTA = [0, 2, 4, 7, 9]
KOK_MIDI = 60


def perde(i: int) -> float:
    """i. rakamın frekansı (i 0'dan başlar)."""
    okt, basamak = divmod(i, len(PENTA))
    return 440.0 * 2.0 ** ((KOK_MIDI + okt * 12 + PENTA[basamak] - 69) / 12.0)


def _gurultu(n: int, kesim: float, tohum: int = 3) -> np.ndarray:
    rng = np.random.default_rng(tohum)
    g = rng.standard_normal(n)
    return _tek_kutuplu(g, np.full(n, kesim))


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


# ── EFEKTLER ───────────────────────────────────────────────────────────────

def rakam(i: int) -> np.ndarray:
    """Rakam tonu — FM marimba. Kısa, yumuşak, perdesi rakamı gösterir."""
    n = int(SR * 0.34)
    f = perde(i)
    x = fm_can(f, n, oran=3.01, derinlik=2.1) * zarf(n, 0.004, 0.10, 0.22, 0.60)
    x += tel(f * 2.0, n, 0.990, 0.30) * zarf(n, 0.002, 0.05, 0.05, 0.40) * 0.22
    return _norm(x, 0.58)


## ── ÇEŞİTLİLİK HAVUZU: TEKRAR EDEN OLAY TEK ÖRNEKLE MATKAP OLUR ───────────
## Bir oturumda "karo yerleşti" sesi yüzlerce, arayüz tıkı binlerce kez
## çalıyor. Aynı dalga biçimini üst üste duymak kulakta "matkap" etkisi
## yapıyor — depo bunu bir ölçüt olarak tanımlamış (`icerik.py` çeşitlilik
## sütunu) ve haklı. Varyasyon RASTGELE DEĞİL: her varyant kendi tohumundan
## üretiliyor, yani üretim tekrarlanabilir kalıyor; değişen şey gürültü
## çekirdeği ve küçük bir perde kayması.
def koy(v: int = 0) -> np.ndarray:
    """Karoyu yerine oturtma — ahşap/taş tık. Perdesiz, kısa."""
    n = int(SR * (0.13 + 0.008 * v))
    k = 1.0 + 0.055 * v
    x = _gurultu(n, 2400.0 * k, 11 + v * 7) * zarf(n, 0.001, 0.03, 0.08, 0.25) * 0.8
    x += _sine(320.0 * k, 180.0 * k, n) * zarf(n, 0.001, 0.04, 0.05, 0.20) * 0.55
    return _norm(x, 0.62)


def silme() -> np.ndarray:
    """Silgi — aşağı süpürülen sürtünme."""
    n = int(SR * 0.19)
    x = _yuksek(n, 1600.0, 13) * np.linspace(1.0, 0.15, n)
    x *= zarf(n, 0.004, 0.10, 0.40, 0.45)
    x += _sine(620.0, 240.0, n) * zarf(n, 0.004, 0.08, 0.20, 0.40) * 0.30
    return _norm(x, 0.48)


def kalem(v: int = 0) -> np.ndarray:
    """Kalem tıkı — çok kısa, tiz, bilgi taşır ama yormaz."""
    n = int(SR * (0.055 + 0.004 * v))
    x = _yuksek(n, 4200.0 * (1.0 + 0.06 * v), 17 + v * 11) * zarf(n, 0.001, 0.02, 0.02, 0.20)
    return _norm(x, 0.34)


def hata(v: int = 0) -> np.ndarray:
    """Hata — ALÇALAN perde + boğuk gövde. Ceza değil uyarı: sert değil."""
    n = int(SR * (0.30 + 0.02 * v))
    k = 1.0 - 0.05 * v
    x = _sine(300.0 * k, 118.0 * k, n) * zarf(n, 0.004, 0.10, 0.35, 0.55)
    x += _gurultu(n, 700.0, 19 + v * 9) * zarf(n, 0.002, 0.06, 0.12, 0.40) * 0.45
    return _norm(x, 0.60)


def grup() -> np.ndarray:
    """Grup tamamlandı — YÜKSELEN üç nota. Kısa kutlama.

    ⚠ ARALIK VE KAZANÇ ÖLÇÜMLE AYARLANDI. İlk yazımda notalar 55 ms arayla
    ve yukarı doğru GİDEREK SESSİZ geliyordu; üçü neredeyse üst üste
    biniyordu ve kuyrukta en ALÇAK nota baskındı. Ölçülen perde yönü
    0,69× (alçalan) — yani "grup tamam" sesi kayıp sesi gibi duyuluyordu.
    Yükselen bir jest için iki şey şart: notalar AYRILMALI (kuyruk en tiz
    notaya kalsın) ve tiz nota SESSİZ OLMAMALI.
    """
    n = int(SR * 0.58)
    x = np.zeros(n)
    for j, der in enumerate([0, 2, 4]):
        uz = int(SR * 0.26)
        bas = int(SR * 0.145 * j)
        son = min(bas + uz, n)
        x[bas:son] += (fm_can(perde(der + 5), uz, 3.01, 1.8)
                       * zarf(uz, 0.003, 0.09, 0.22, 0.60))[:son - bas] * (0.72 + 0.14 * j)
    return _norm(x, 0.64)


def bitis() -> np.ndarray:
    """Bulmaca bitti — çözülen akor. Dört ses, yukarı doğru, uzun çınlama."""
    n = int(SR * 1.5)
    x = np.zeros(n)
    for j, der in enumerate([0, 2, 4, 7]):
        # ⚠ YÜKSEK NOTA DAHA UZUN ÇINLAR. İlk yazımda tersiydi (her nota
        # bir öncekinden kısa) ve kuyrukta yalnız EN ALÇAK nota kalıyordu;
        # ölçülen perde yönü ALÇALANdı — yani "çözüldü" sesi kayıp sesi gibi
        # bitiyordu. Akorun tepesi en son ölmek zorunda.
        uz = int(SR * (0.90 + 0.10 * j))
        bas = int(SR * 0.235 * j)
        son = min(bas + uz, n)
        g = fm_can(perde(der), uz, 2.01, 2.6) * zarf(uz, 0.006, 0.22, 0.42, 0.75)
        g += tel(perde(der) * 2.0, uz, 0.9985, 0.34) * zarf(uz, 0.004, 0.18, 0.30, 0.70) * 0.4
        # Tiz nota SESSİZ OLAMAZ (künyesi `grup`ta): akorun tepesi hem en son
        # ölmeli hem duyulmalı, yoksa jest yükselmiş sayılmaz.
        x[bas:son] += g[:son - bas] * (0.74 + 0.10 * j)
    return _norm(x, 0.70)


def ipucu() -> np.ndarray:
    """İpucu — tek yumuşak çan + üst harmonikte titreşim. 'Bak' demek."""
    n = int(SR * 0.62)
    f = perde(7)
    x = fm_can(f, n, 2.01, 1.4) * zarf(n, 0.010, 0.20, 0.30, 0.72)
    x += fm_can(f * 1.5, n, 2.01, 0.9) * zarf(n, 0.030, 0.18, 0.20, 0.70) * 0.35
    return _norm(x, 0.52)


def geri() -> np.ndarray:
    """Geri al — ters tık (alçalan kısa gürültü)."""
    n = int(SR * 0.10)
    x = _yuksek(n, 2800.0, 23) * np.linspace(0.25, 1.0, n)
    x *= zarf(n, 0.004, 0.05, 0.50, 0.30)
    return _norm(x, 0.40)


def dugme(v: int = 0) -> np.ndarray:
    """Arayüz tıkı — en sık duyulan ses, bu yüzden en sessizi."""
    n = int(SR * 0.06)
    k = 1.0 + 0.048 * v
    x = _yuksek(n, 3600.0 * k, 29 + v * 13) * zarf(n, 0.001, 0.02, 0.02, 0.22)
    x += _sine(900.0 * k, 760.0 * k, n) * zarf(n, 0.001, 0.02, 0.02, 0.20) * 0.30
    return _norm(x, 0.30)


def seri() -> np.ndarray:
    """Seri uzadı — YÜKSELEN iki nota, parlak."""
    # ⚠ KARPLUS-STRONG BURADA YANLIŞ ÇALGIYDI. Gerilmiş tel modelinde
    # sönüm FREKANSLA ARTAR: tiz nota alçak notadan önce ölür. İki notalı
    # yükselen bir jestte bu, kuyrukta alçak notayı bırakır ve ölçüm
    # "alçalan" der (0,82×) — hem ölçüm hem kulak için yanlış. FM çan
    # sönümü perdeye bağlı değil; tiz nota uzun çınlar.
    n = int(SR * 0.66)
    x = np.zeros(n)
    for j, der in enumerate([4, 7]):
        uz = int(SR * (0.24 + 0.18 * j))
        bas = int(SR * 0.24 * j)
        son = min(bas + uz, n)
        x[bas:son] += (fm_can(perde(der), uz, 3.01, 1.6)
                       * zarf(uz, 0.003, 0.10, 0.26, 0.64))[:son - bas] * (0.74 + 0.26 * j)
    return _norm(x, 0.60)


# ── KATALOG ────────────────────────────────────────────────────────────────
# Oyundaki yol → üretici. Rakam tonları ayrı döngüde (sayısı ızgaraya bağlı).
## Havuzlu olaylar: (üreteç, varyant sayısı). Sayılar OLAYIN SIKLIĞINA göre:
## arayüz tıkı bir oturumda binlerce kez, karo yüzlerce, hata onlarca kez
## duyuluyor. Nadir olaya varyant koymak paketi boşuna büyütür.
HAVUZLU = {"koy": (koy, 3), "dugme": (dugme, 3), "kalem": (kalem, 3),
           "hata": (hata, 2)}

EFEKTLER = {
    "sfx/sil.ogg": (silme, "rakam silindi"),
    "sfx/grup.ogg": (grup, "satır/sütun/bölge tamamlandı — YÜKSELEN"),
    "sfx/bitis.ogg": (bitis, "bulmaca çözüldü — çözülen akor"),
    "sfx/ipucu.ogg": (ipucu, "ipucu verildi"),
    "sfx/geri.ogg": (geri, "geri alındı"),
    "sfx/seri.ogg": (seri, "günlük seri uzadı"),
}
RAKAM_SAYISI = 16          # 16×16 varyantı için de yeter; 6×6 ilk altısını kullanır


def perde_yonu(x: np.ndarray) -> float:
    """Perde yönü oranı — son üçte birin BASKIN TEPESİ / ilk üçte birin.

    ── ÖLÇÜM ARACINI İKİ KEZ DEĞİŞTİRDİM, SESLERİ HİÇ ──────────────────────
    1) İlk yöntem: ilk/son ÇEYREĞİN spektral AĞIRLIK MERKEZİ. Dört sesin
       dördü "yanlış yön" dedi, dördü de doğruydu. Sönümlenen sesin son
       çeyreği kuyruktur; üst harmonikler önce ölür, ağırlık merkezi perde
       ne yaparsa yapsın düşer. `grup`ta son çeyrek neredeyse sessizdi,
       oran 0,00 çıktı.
    2) İkinci yöntem: depodaki `tools/qa/pitchdir.py` ile aynı — sessizliği
       kırp, ilk/son ÜÇTE BİRİN SIFIR GEÇİŞ ORANINA bak. Daha iyiydi ama
       YETMEDİ: `fm_can` modülasyon derinliğini `exp(-t·7)` ile söndürüyor,
       yani tek bir çan notasının parlaklığı (ve ZCR'si) kendi içinde
       çökyor. Notalar zaman içinde AYRIKSA — `seri`de olduğu gibi — ilk
       üçte bir bir notanın PARLAK ATAĞI, son üçte bir başka notanın
       SÖNMÜŞ KUYRUĞU olur ve yükselen bir jest "alçalan" ölçülür (0,77×).
    3) Şimdiki yöntem: BASKIN SPEKTRAL TEPE. Doğrudan temel frekansı
       izler, parlaklık sönümünden etkilenmez.

    ⚠ DEPO NOTU: aynı kör nokta `tools/qa/pitchdir.py`'de de var. O araç
    indirilmiş jingle'lar için yazıldı (geniş bantlı, sabit parlaklıkta) ve
    orada ZCR iyi çalışıyor; SENTEZLENMİŞ FM çanlarında çalışmaz. İki araç
    aynı sesi farklı ölçerse hangisinin haklı olduğunu bilmek için sebebi
    yazılı olmak zorunda — bu yüzden künye burada duruyor.
    """
    esik = float(np.max(np.abs(x))) * 0.06
    if esik <= 0.0:
        return 1.0
    dolu = np.flatnonzero(np.abs(x) >= esik)
    if dolu.size < 2:
        return 1.0
    y = x[dolu[0]:dolu[-1] + 1]
    ucte = max(y.size // 3, 64)

    def tepe(seg: np.ndarray) -> float:
        if seg.size < 64:
            return 0.0
        pen = np.abs(np.fft.rfft(seg * np.hanning(seg.size)))
        frek = np.fft.rfftfreq(seg.size, 1.0 / SR)
        # 60 Hz altını yok say: DC ve süzgeç kuyruğu baskın tepe olabilir
        gecerli = frek >= 60.0
        if not np.any(gecerli):
            return 0.0
        return float(frek[gecerli][int(np.argmax(pen[gecerli]))])
    a = tepe(y[:ucte])
    b = tepe(y[-ucte:])
    if a <= 0.0 or b <= 0.0:
        return 1.0
    return b / a


def olc(ad: str, x: np.ndarray, beklenen_yon: str = "") -> list[str]:
    uyari: list[str] = []
    tepe = float(np.max(np.abs(x)))
    rms = float(np.sqrt(np.mean(x ** 2)))
    kirpik = int(np.sum(np.abs(x) > 0.999))
    sure = x.size / SR
    yon = perde_yonu(x)
    if tepe > 0.95:
        uyari.append("tepe %.2f — sınırlayıcıya çok yakın" % tepe)
    if kirpik > 0:
        uyari.append("%d örnek kırpık" % kirpik)
    if rms < 0.01:
        uyari.append("RMS %.4f — neredeyse sessiz" % rms)
    if sure > 2.0:
        uyari.append("%.2f sn — efekt için uzun" % sure)
    if beklenen_yon == "yukari" and yon < 1.05:
        uyari.append("perde YÜKSELMELİ ama oran %.2f" % yon)
    if beklenen_yon == "asagi" and yon > 0.95:
        uyari.append("perde ALÇALMALI ama oran %.2f" % yon)
    print("  %-22s %5.2f sn · tepe %.2f · RMS %.3f · perde ×%.2f"
          % (ad, sure, tepe, rms, yon))
    return uyari


YON = {"sfx/grup.ogg": "yukari", "sfx/bitis.ogg": "yukari",
       "sfx/seri.ogg": "yukari", "sfx/hata.ogg": "asagi"}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--olc", action="store_true", help="üret ve ölç, yazma")
    a = ap.parse_args()

    kusur = 0
    print("[ses] havuzlu efektler (tekrar eden olaylar)")
    for ad, (uret, kac) in sorted(HAVUZLU.items()):
        for v in range(kac):
            x = uret(v).astype(np.float32)
            yol = "sfx/%s_%d.ogg" % (ad, v + 1)
            for u in olc(yol, x, YON.get("sfx/%s.ogg" % ad, "")):
                print("      ⚠ %s" % u)
                kusur += 1
            if not a.olc:
                kaydet(x, CIKTI / yol)
    print("[ses] tekil efektler")
    for yol, (uret, aciklama) in sorted(EFEKTLER.items()):
        x = uret().astype(np.float32)
        for u in olc(yol, x, YON.get(yol, "")):
            print("      ⚠ %s" % u)
            kusur += 1
        if not a.olc:
            kaydet(x, CIKTI / yol)
    print("[ses] rakam tonları (pentatonik, %d nota)" % RAKAM_SAYISI)
    onceki = 0.0
    for i in range(RAKAM_SAYISI):
        x = rakam(i).astype(np.float32)
        f = perde(i)
        if f <= onceki:
            print("      ⚠ %d. nota öncekinden yüksek değil" % (i + 1))
            kusur += 1
        onceki = f
        if f > 3000.0:
            print("      ⚠ %d. nota %.0f Hz — telefon hoparlöründe cızırdar"
                  % (i + 1, f))
            kusur += 1
        if not a.olc:
            kaydet(x, CIKTI / ("sfx/rakam_%02d.ogg" % (i + 1)))
    print("      %d nota · %.0f–%.0f Hz" % (RAKAM_SAYISI, perde(0),
                                            perde(RAKAM_SAYISI - 1)))
    if kusur:
        print("[ses] %d ölçülebilir uyarı" % kusur)
    else:
        print("[ses] ✓ ölçülebilir kusur yok (kulak yargısı dinleyende)")
    if not a.olc:
        print("[ses] -> %s" % CIKTI.relative_to(KOK))
    return 1 if kusur else 0


if __name__ == "__main__":
    sys.exit(main())
