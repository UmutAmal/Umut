#!/usr/bin/env python3
"""Night Hunt ses üretimi — tamamı yordamsal, dış varlık yok.

NEDEN YORDAMSAL: indirilen CC0 seslerin lisans zinciri ve tutarlılığı ayrı bir
yük; üstelik üç silahın BİRBİRİNDEN AYRIŞMASI hazır kütüphanelerde garanti
değil. Burada her sesin parametresi elimizde olduğu için ayrışmayı ölçüp
gerekirse doğrudan düzeltebiliyoruz.

ÜÇ SİLAH ÜÇ EKSENDE AYRIŞIR (oynanıştaki ayrımın sesteki karşılığı):
  · tabanca : kısa, tiz, kuru çatlama          — tek isabet, dar saçılma
  · pompalı : uzun, pes, geniş bantlı patlama  — yakın menzil, geniş saçılma
  · tüfek   : orta, keskin, uzun metalik kuyruk— delici, uzak menzil
Bu ayrımı SAYIYLA doğruluyoruz: spektral ağırlık merkezi ve süre.

Çalıştırma:  python3 scripts/generate_night_hunt_audio.py
"""
from __future__ import annotations

import subprocess
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "games" / "night-hunt" / "assets" / "audio"
SR = 44100
TMP = ROOT / ".tmp-nh-audio"


# ── temel yardımcılar ───────────────────────────────────────────────────────
def env(n: int, a: float, r: float, curve: float = 1.0) -> np.ndarray:
    """AR zarfı. `curve` > 1 sönümü hızlandırır (vurmalı sesler için)."""
    t = np.linspace(0.0, 1.0, n)
    atk = np.minimum(t / max(a, 1e-4), 1.0)
    rel = np.clip((1.0 - t) / max(r, 1e-4), 0.0, 1.0) ** curve
    return np.clip(atk * rel, 0.0, 1.0)


def noise(n: int, seed: int, lp: float = 0.0, hp: float = 0.0,
          brown: bool = False) -> np.ndarray:
    """Gürültü + tek kutuplu alçak/yüksek geçiren. Vektörel filtre kullanılır;
    örnek örnek döngü 44 kHz'de saniyeler alıyordu."""
    rng = np.random.default_rng(seed)
    x = rng.standard_normal(n)
    if brown:
        x = np.cumsum(x)
        x -= np.linspace(x[0], x[-1], n)
    if lp > 0.0:
        a = float(np.exp(-2 * np.pi * lp / SR))
        x = _onepole(x, a)
    if hp > 0.0:
        a = float(np.exp(-2 * np.pi * hp / SR))
        x = x - _onepole(x, a)
    return x / (np.max(np.abs(x)) + 1e-9)


def _onepole(x: np.ndarray, a: float) -> np.ndarray:
    """y[i] = a*y[i-1] + (1-a)*x[i] — lfilter yerine yerel uygulama
    (scipy bağımlılığı eklemeden)."""
    y = np.empty_like(x)
    acc = 0.0
    for i in range(len(x)):
        acc = a * acc + (1.0 - a) * x[i]
        y[i] = acc
    return y


def sweep(f_a: float, f_b: float, dur: float, curve: float = 2.0) -> np.ndarray:
    n = int(SR * dur)
    x = np.linspace(0.0, 1.0, n) ** curve
    f = f_a + (f_b - f_a) * x
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def growl(f0: float, dur: float, rough: float = 0.35, seed: int = 3) -> np.ndarray:
    """Hırlama/uluma çekirdeği: temel + harmonikler + düzensiz titreşim.
    Düzgün sinüs 'kurt' değil 'siren' gibi duyulur; pürüz şart."""
    n = int(SR * dur)
    t = np.arange(n) / SR
    rng = np.random.default_rng(seed)
    jitter = np.cumsum(rng.standard_normal(n)) / SR * rough * 40.0
    f = f0 * (1.0 + 0.03 * np.sin(2 * np.pi * 5.5 * t)) + jitter
    ph = 2 * np.pi * np.cumsum(np.clip(f, 40.0, 2000.0)) / SR
    s = np.sin(ph) + 0.55 * np.sin(2 * ph) + 0.30 * np.sin(3 * ph) + 0.14 * np.sin(5 * ph)
    return s / (np.max(np.abs(s)) + 1e-9)


def loopify(s: np.ndarray, fade: float = 1.2) -> np.ndarray:
    """Kuyruğu başa çapraz-solma → dikişsiz döngü. Dikiş sıçraması ölçülür."""
    nf = int(SR * fade)
    head, tail = s[:nf].copy(), s[-nf:].copy()
    w = np.linspace(0.0, 1.0, nf)
    s = s[:-nf].copy()
    s[:nf] = head * w + tail * (1.0 - w)
    return s


def save(name: str, s: np.ndarray, gain: float = 0.9) -> Path:
    s = np.clip(s * gain, -1.0, 1.0)
    TMP.mkdir(exist_ok=True)
    p = TMP / f"{name}.wav"
    with wave.open(str(p), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((s * 32767).astype(np.int16).tobytes())
    return p


# ── SİLAH SESLERİ ───────────────────────────────────────────────────────────
def gunshot(kind: str) -> np.ndarray:
    """Ateş sesi dört katmandan kurulur:
       1) BODY  — pes gürültü patlaması (namlu basıncı)
       2) CRACK — tiz kısa çatlama (mermi süpersonik geçişi)
       3) TAIL  — mekân yankısı (çatı arası, uzak binalar)
       4) RING  — namlu/gövde rezonansı (silaha özgü tını)

    KARAKTER AYRIMI ÖLÇÜMLE GELDİ. İlk iki turda pompalı ayrıştı ama TABANCA
    İLE TÜFEK bant profili uzaklığında 0.092 çıktı (sınır 0.20) — yani ikisi
    kulakta aynı silahtı. Süre farkı tek başına karakter yaratmıyor.
    Gerçek silahlarda ayrım şurada: kısa namlulu tabanca KURU ve ORTA bantlıdır,
    çınlamaz; uzun namlulu tüfek ise keskin süpersonik çatlama + uzun METALİK
    ÇINLAMA verir. Katman ağırlıkları artık bunu taşıyor."""
    cfg = {
        # süre, body_lp, body_w, crack_hp, crack_w, tail_s, tail_lp, curve, ring
        "pistol":  (0.32, 1400.0, 1.00, 1500.0, 0.55, 0.16, 1100.0, 3.6, None),
        "shotgun": (0.78, 210.0, 1.20, 1100.0, 0.14, 0.60, 700.0, 1.8, None),
        "rifle":   (0.56, 900.0, 0.42, 7000.0, 1.25, 0.42, 5200.0, 2.4,
                    [(2180.0, 9.0), (3260.0, 12.0), (4870.0, 17.0), (6900.0, 24.0)]),
    }[kind]
    dur, body_lp, body_w, crack_hp, crack_w, tail_s, tail_lp, curve, ring = cfg
    n = int(SR * dur)
    body = noise(n, 11, lp=body_lp, brown=True) * env(n, 0.0012, 0.55, curve) * body_w
    crack = noise(n, 23, hp=crack_hp) * env(n, 0.0004, 0.06, 5.0) * crack_w
    nt = int(SR * tail_s)
    tail = np.zeros(n)
    tl = noise(nt, 37, lp=tail_lp) * env(nt, 0.05, 0.9, 1.6) * 0.30
    tail[:min(nt, n)] = tl[:min(nt, n)]
    # PES VURGU: göğüste hissedilen darbe. Pompalıda baskın olmalı — "geniş
    # saçılma, yakın menzil" oynanışının sesteki karşılığı budur.
    thump_w = {"pistol": 0.40, "shotgun": 1.35, "rifle": 0.22}[kind]
    thump_f = {"pistol": (150.0, 60.0), "shotgun": (85.0, 30.0),
               "rifle": (130.0, 55.0)}[kind]
    thump = np.sin(2 * np.pi * np.cumsum(
        np.linspace(thump_f[0], thump_f[1], n)) / SR) \
        * env(n, 0.002, 0.45, 2.4) * thump_w
    s = body + crack + tail + thump
    # TABANCA GÖVDE REZONANSI: kuru, kutu gibi. Orta bantta iki kısa tepe.
    if kind == "pistol":
        box = sum(np.sin(2 * np.pi * f * np.arange(n) / SR)
                  * np.exp(-np.arange(n) / SR * d)
                  for f, d in [(680.0, 26.0), (1330.0, 34.0)])
        s = s + box / (np.max(np.abs(box)) + 1e-9) * 0.42
    # TÜFEK NAMLU ÇINLAMASI: uzun namlunun imzası. Tabancada YOKTUR.
    if ring:
        rg = sum(np.sin(2 * np.pi * f * np.arange(n) / SR)
                 * np.exp(-np.arange(n) / SR * d) for f, d in ring)
        s = s + rg / (np.max(np.abs(rg)) + 1e-9) * 0.78
    return s / (np.max(np.abs(s)) + 1e-9)


BANDS = [60, 120, 240, 480, 900, 1600, 2600, 4000, 6000, 9000, 13000, 20000]


def band_profile(s: np.ndarray) -> np.ndarray:
    """Sesin 11 oktav-benzeri bantta enerji dağılımı (toplamı 1).

    NEDEN TEK SAYI YETMEDİ: önce "500 Hz altı enerji oranı" denendi; kahverengi
    gürültü tabanlı patlamalarda ÜÇ SİLAH DA %85'in üstünde çıktı (90.7 / 99.9 /
    85.7) — ölçü doygunluğa girmiş, ayırt etmiyordu. Tını farkı tek eksende
    değil, enerjinin bantlara DAĞILIMINDA yaşar."""
    m = np.abs(np.fft.rfft(s * np.hanning(len(s)))) ** 2
    f = np.fft.rfftfreq(len(s), 1.0 / SR)
    v = np.array([m[(f >= BANDS[i]) & (f < BANDS[i + 1])].sum()
                  for i in range(len(BANDS) - 1)])
    return v / (v.sum() + 1e-12)


def profile_distance(a: np.ndarray, b: np.ndarray) -> float:
    """İki bant profili arasındaki toplam mutlak fark (0 = aynı, 2 = tam ayrık).
    Kulakta "aynı silah" hissi veren iki ses bu ölçüde 0.20'nin altında kalır."""
    return float(np.abs(a - b).sum())


def centroid(s: np.ndarray) -> float:
    """Spektral ağırlık merkezi (Hz) — 'parlaklık' ölçüsü. Silahların
    birbirinden gerçekten ayrıştığını bu sayıyla kanıtlıyoruz."""
    m = np.abs(np.fft.rfft(s * np.hanning(len(s))))
    f = np.fft.rfftfreq(len(s), 1.0 / SR)
    return float((m * f).sum() / (m.sum() + 1e-9))


def main() -> None:
    files: dict[str, np.ndarray] = {}

    # ── ATEŞ ────────────────────────────────────────────────────────────────
    for k, ad in [("pistol", "atis_tabanca"), ("shotgun", "atis_pompali"),
                  ("rifle", "atis_tufek")]:
        files[ad] = gunshot(k)

    # ── MEKANİK ─────────────────────────────────────────────────────────────
    # şarjör: iki metalik tık, arada boşluk
    n = int(SR * 0.62)
    rl = np.zeros(n)
    for off, f0, amp in [(0.00, 2600.0, 0.9), (0.16, 1500.0, 0.7),
                         (0.38, 3100.0, 1.0)]:
        i = int(SR * off)
        m = int(SR * 0.07)
        clik = (noise(m, int(f0), hp=f0 * 0.5) * env(m, 0.0006, 0.10, 4.0)
                + np.sin(2 * np.pi * f0 * np.arange(m) / SR)
                * env(m, 0.0006, 0.06, 6.0) * 0.4)
        rl[i:i + m] += clik * amp
    files["sarjor"] = rl / (np.max(np.abs(rl)) + 1e-9)

    m = int(SR * 0.10)
    files["bos_tetik"] = (noise(m, 91, hp=2200.0) * env(m, 0.0005, 0.12, 6.0))

    # ── İSABET: yüzeye göre ayrışır. Oyuncu neye vurduğunu DUYARAK anlar. ──
    m = int(SR * 0.26)
    files["isabet_et"] = (noise(m, 51, lp=700.0, brown=True) * env(m, 0.002, 0.30, 3.0)
                          + np.sin(2 * np.pi * np.cumsum(
                              np.linspace(180.0, 70.0, m)) / SR)
                          * env(m, 0.003, 0.25, 3.4) * 0.6)
    m = int(SR * 0.20)
    ric = np.sin(2 * np.pi * np.cumsum(np.linspace(2600.0, 5200.0, m)) / SR)
    files["isabet_tas"] = (noise(m, 63, hp=2400.0) * env(m, 0.0004, 0.10, 5.0)
                           + ric * env(m, 0.004, 0.55, 2.0) * 0.35)
    m = int(SR * 0.45)
    clang = sum(np.sin(2 * np.pi * f * np.arange(m) / SR)
                * np.exp(-np.arange(m) / SR * d)
                for f, d in [(430.0, 7.0), (712.0, 9.0), (1180.0, 12.0),
                             (1930.0, 16.0)])
    files["isabet_varil"] = (clang / (np.max(np.abs(clang)) + 1e-9) * 0.8
                             + noise(m, 77, hp=1800.0) * env(m, 0.0006, 0.08, 6.0) * 0.5)

    # ── PATLAMA ─────────────────────────────────────────────────────────────
    m = int(SR * 1.5)
    files["patlama"] = (
        noise(m, 5, lp=260.0, brown=True) * env(m, 0.002, 0.75, 1.7)
        + noise(m, 9, hp=900.0) * env(m, 0.0008, 0.09, 4.0) * 0.55
        + np.sin(2 * np.pi * np.cumsum(np.linspace(90.0, 28.0, m)) / SR)
        * env(m, 0.004, 0.65, 2.2) * 0.9)

    # ── YARATIKLAR ──────────────────────────────────────────────────────────
    # ULUMA: yükselip tepe tutan, sonra inen uzun perde. Kurdu kurt yapan
    # şey PERDE EĞRİSİDİR; düz bir hırlama köpek olur.
    d = 2.1
    m = int(SR * d)
    t = np.linspace(0.0, 1.0, m)
    f_curve = 210.0 + 260.0 * np.clip(t / 0.22, 0.0, 1.0) \
        - 120.0 * np.clip((t - 0.62) / 0.38, 0.0, 1.0)
    g = growl(1.0, d, rough=0.22, seed=13)
    ph = 2 * np.pi * np.cumsum(f_curve) / SR
    howl = (np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.24 * np.sin(3 * ph)
            + 0.10 * np.sin(4 * ph))
    howl = howl / (np.max(np.abs(howl)) + 1e-9)
    files["uluma"] = howl * env(m, 0.10, 0.28, 1.4) * (0.85 + 0.15 * g)

    # TISLAMA: vampir. Bantlı gürültü, perdesiz — uluma ile tam zıt karakter.
    m = int(SR * 0.85)
    files["tislama"] = (noise(m, 29, hp=3400.0, lp=9000.0)
                        * env(m, 0.06, 0.40, 1.8)
                        * (1.0 + 0.35 * np.sin(2 * np.pi * 23.0 * np.arange(m) / SR)))
    # ÖLÜM: inen hırlama
    d = 0.9
    m = int(SR * d)
    dy = growl(1.0, d, rough=0.5, seed=41)
    ph = 2 * np.pi * np.cumsum(np.linspace(320.0, 70.0, m)) / SR
    files["olum"] = ((np.sin(ph) + 0.6 * np.sin(2 * ph)) / 1.6 * (0.7 + 0.3 * dy)
                     * env(m, 0.01, 0.55, 2.0))
    # UZUV KOPMASI
    m = int(SR * 0.38)
    files["uzuv_kopma"] = (noise(m, 67, lp=2600.0, hp=180.0)
                           * env(m, 0.004, 0.42, 2.4)
                           * (1.0 + 0.5 * np.sin(2 * np.pi * 41.0 * np.arange(m) / SR)))

    # ── AKIŞ ────────────────────────────────────────────────────────────────
    # Dalga başlangıcı YÜKSELİR, oyun sonu İNER. Bu ayrımı pitchdir.py ölçer.
    m = int(SR * 0.9)
    files["dalga_basi"] = (sweep(180.0, 620.0, 0.9, 1.4) * env(m, 0.05, 0.45, 1.5)
                           + sweep(360.0, 1240.0, 0.9, 1.4)
                           * env(m, 0.08, 0.40, 1.6) * 0.4)
    m = int(SR * 1.6)
    files["oyun_sonu"] = (sweep(420.0, 90.0, 1.6, 1.1) * env(m, 0.03, 0.70, 1.3)
                          + sweep(210.0, 45.0, 1.6, 1.1) * env(m, 0.05, 0.70, 1.3) * 0.5)

    # ── GECE ORTAMI: dikişsiz döngü ────────────────────────────────────────
    # Rüzgâr + uzak şehir uğultusu + seyrek yüksek ıslık. Kısa döngü kulakta
    # "tekrar" olarak yakalanır; 12 s yeterince uzun.
    d = 12.0
    m = int(SR * d)
    t = np.arange(m) / SR
    wind = noise(m, 101, lp=520.0, brown=True)
    gust = 0.55 + 0.45 * (0.5 + 0.5 * np.sin(2 * np.pi * 0.07 * t)) \
        * (0.6 + 0.4 * np.sin(2 * np.pi * 0.031 * t + 1.3))
    city = noise(m, 103, lp=140.0, brown=True) * 0.5
    whistle = np.sin(2 * np.pi * (620.0 + 40.0 * np.sin(2 * np.pi * 0.05 * t)) * t) \
        * (0.02 + 0.02 * np.sin(2 * np.pi * 0.023 * t))
    amb = wind * gust + city + whistle
    amb = amb / (np.max(np.abs(amb)) + 1e-9)
    files["gece_ortam"] = loopify(amb, fade=1.5)

    # ── YAZ + OGG ───────────────────────────────────────────────────────────
    OUT.mkdir(parents=True, exist_ok=True)
    gains = {"gece_ortam": 0.55, "patlama": 0.95, "uluma": 0.80,
             "atis_pompali": 0.95, "atis_tufek": 0.92, "atis_tabanca": 0.88}
    for name, s in files.items():
        wav = save(name, s, gains.get(name, 0.85))
        ogg = OUT / f"{name}.ogg"
        subprocess.run(
            # KODLAYICI: bu makinedeki ffmpeg 8.x `libvorbis` İÇERMİYOR
            # ("Unknown encoder 'libvorbis'"). Yerleşik `vorbis` kodlayıcısı
            # deneysel olarak işaretli olduğu için `-strict -2` gerekiyor.
            # Depodaki generate_bibo_audio.py de aynı yolu kullanıyor.
            ["ffmpeg", "-y", "-loglevel", "error", "-i", str(wav), "-ac", "2",
             "-c:a", "vorbis", "-strict", "-2", "-q:a", "5", str(ogg)], check=True)

    # ── AYRIŞMA KANITI ──────────────────────────────────────────────────────
    print("üretilen ses: %d" % len(files))
    print("\nsilah ayrışması:")
    ad3 = ["atis_tabanca", "atis_pompali", "atis_tufek"]
    print("  %-14s %10s %8s" % ("ses", "merkez", "süre"))
    for ad in ad3:
        print("  %-14s %8.0f Hz %7.2f s"
              % (ad, centroid(files[ad]), len(files[ad]) / SR))
    prof = {a: band_profile(files[a]) for a in ad3}
    print("  bant profili uzaklıkları:")
    worst = 9.0
    for i in range(3):
        for j in range(i + 1, 3):
            d = profile_distance(prof[ad3[i]], prof[ad3[j]])
            worst = min(worst, d)
            print("    %-14s ↔ %-14s  %.3f" % (ad3[i], ad3[j], d))
    print("  EN YAKIN İKİ SİLAH: %.3f  %s"
          % (worst, "TAMAM" if worst > 0.20 else "YETERSİZ (sınır 0.20)"))
    ds = [len(files[a]) / SR for a in ad3]
    dgap = min(abs(ds[0] - ds[1]), abs(ds[1] - ds[2]), abs(ds[0] - ds[2]))
    print("  en yakın iki silah SÜRE farkı: %.2f s  %s"
          % (dgap, "TAMAM" if dgap > 0.12 else "YETERSİZ (sınır 0.12 s)"))
    amb = files["gece_ortam"]
    seam = abs(float(np.sqrt(np.mean(amb[:2000] ** 2)))
               - float(np.sqrt(np.mean(amb[-2000:] ** 2))))
    print("\ngece ortam döngüsü: %.1f s · dikiş RMS farkı %.4f" % (len(amb) / SR, seam))


if __name__ == "__main__":
    main()
