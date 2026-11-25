#!/usr/bin/env python3
"""Umuty QA — SES YÜKSEKLİĞİ ÖLÇERİ (ITU-R BS.1770 / EBU R128).

NEDEN VAR
─────────
`docs/STUDYO_STANDARDI.md` §5 ses bütçesini sabitledi:

    mobil hedef  −16 LUFS ±1        gerçek tepe  ≤ −1 dBTP

Bu iki sayı sektör standardı (AES mobil tavsiyesi + EBU R128 üretim sınırı)
ama depoda **hiçbir ses varlığında LUFS ölçümü yoktu**; `muzik.py` yalnız
tepe ve RMS bakıyordu. Sahibinin "sesimiz çok zayıf / cılız" şikâyetinin
ölçülebilir kısmının burada olduğundan şüpheleniyoruz: RMS'i doğru ama
algılanan yüksekliği düşük bir dosya "tepe 0.72" diye TEMİZ görünür.

RMS ile LUFS aynı şey DEĞİLDİR. LUFS insan kulağının frekans duyarlılığını
(K-ağırlıklama) ve sessiz bölümleri dışlayan bir kapılama (gating) uygular;
"ne kadar gürültülü ÖLÇÜLÜYOR" değil "ne kadar gürültülü DUYULUYOR" der.

UYGULAMA NOTU — neden frekans alanında süzüyoruz
────────────────────────────────────────────────
BS.1770 iki biquad ister (yüksek raf + yüksek geçiren). Bu makinede `scipy`
yok, saf Python'da örnek örnek IIR döngüsü 600+ dosyada kabul edilemez yavaş.
Çevrimdışı ölçümde süzgeç frekans alanında uygulanır: biquad'ın transfer
işlevi H(z) her FFT kovasında değerlendirilip spektrumla çarpılır. Doğrusal
süzgeç için sonuç matematiksel olarak aynıdır, maliyet O(n log n).

Kullanım:
    python3 tools/qa/ses_olcum.py <dosya.ogg> [...]
    python3 tools/qa/ses_olcum.py --hepsi          # depodaki tüm ses varlıkları
"""
from __future__ import annotations

import argparse
import math
import pathlib
import sys

import numpy as np

KOK = pathlib.Path(__file__).resolve().parents[2]

# ── HEDEFLER KATEGORİ BAŞINA — tek sayı YANLIŞTI ───────────────────────────
#
# İlk sürüm tüm dosyalara −16 LUFS uyguluyordu. Yanlış: −16 LUFS **program**
# (müzik/miks) hedefidir; 200 ms'lik bir tık sesini oraya çekmek sağır eder.
# Doğru standart bir KARMA HİYERARŞİSİDİR: geri bildirim en önde, müzik
# altında, ambiyans en altta.
#
# Sayılar aurora-2048'den TÜRETİLDİ — sahibinin "işleyen tek oyun" dediği
# başlık. Ölçüldü: sfx −14,5 · jingle −15,7 · müzik −20,3 LUFS. Diğer
# oyunların SFX'i −23…−25,6; yani aurora'nın geri bildirimi ~9-11 LU daha
# gür. "Sesimiz cılız" şikâyetinin ölçülebilir karşılığı bu fark.
HEDEFLER = {
    ## ── HEDEFLER YENİDEN TÜRETİLDİ (2026-09-28) ──────────────────────────
    ## Önceki değerler (-15/-15/-19/-25) bu dosyanın KUSURLU `lufs()`
    ## ölçümüyle aurora'dan türetilmişti: kanallar ortalanıyordu, oysa
    ## BS.1770 kanal güçlerini toplar. Stereo malzemede 3-4 LU kısık
    ## okunuyordu; mono SFX etkilenmiyordu (o yüzden -15 değişmedi).
    ## Araç düzeltilip ffmpeg `ebur128` ile doğrulandı (fark ≤0,05 LU) ve
    ## aurora yeniden ölçüldü: jingle -12,0 · müzik -16,1 · sfx -15,0.
    "sfx":      (-15.0, 2.0),
    "jingle":   (-12.0, 2.0),
    "müzik":    (-16.0, 2.0),
    ## Aurora'da ambiyans yok; değer öteki kategorilerle aynı 3 LU kaymayla
    ## düzeltildi (-25 → -22). Ambiyans yatağı müziğin ~6 LU altında kalır.
    "ambiyans": (-22.0, 2.0),
}
VARSAYILAN = (-16.0, 2.0)
TEPE_SINIR = -1.0         # dBTP (EBU R128 üretim sınırı) — her kategoride aynı


def kategori(p: pathlib.Path) -> str:
    """Dosyanın karma hiyerarşisindeki yeri. Yol ve ada göre."""
    s = str(p).lower()
    if "/music" in s:
        return "müzik"
    if "amb_" in p.name.lower() or "/ambien" in s:
        return "ambiyans"
    if "/jingle" in s:
        return "jingle"
    return "sfx"


def _biquad_yuksek_raf(fs: float) -> tuple[list[float], list[float]]:
    """BS.1770 1. aşama — kafa/gövde gölgelemesini taklit eden yüksek raf."""
    f0, G, Q = 1681.974450955533, 3.999843853973347, 0.7071752369554196
    K = math.tan(math.pi * f0 / fs)
    Vh = 10.0 ** (G / 20.0)
    Vb = Vh ** 0.4996667741545416
    a0 = 1.0 + K / Q + K * K
    b = [(Vh + Vb * K / Q + K * K) / a0,
         2.0 * (K * K - Vh) / a0,
         (Vh - Vb * K / Q + K * K) / a0]
    a = [1.0,
         2.0 * (K * K - 1.0) / a0,
         (1.0 - K / Q + K * K) / a0]
    return b, a


def _biquad_yuksek_gecir(fs: float) -> tuple[list[float], list[float]]:
    """BS.1770 2. aşama — RLB yüksek geçiren (düşük frekans katkısını keser)."""
    f0, Q = 38.13547087602444, 0.5003270373238773
    K = math.tan(math.pi * f0 / fs)
    a0 = 1.0 + K / Q + K * K
    b = [1.0, -2.0, 1.0]
    a = [1.0, 2.0 * (K * K - 1.0) / a0, (1.0 - K / Q + K * K) / a0]
    return b, a


def _suz(x: np.ndarray, b: list[float], a: list[float], fs: float) -> np.ndarray:
    """Biquad'ı frekans alanında uygula (bkz. dosya başı gerekçe).

    DOLGU DAR TUTULUR. İlk sürüm sinyali 2× uzunluğa dolduruyordu; 117 sn'lik
    bir müzik dosyasında bu birkaç GB istedi ve süreç SIGSEGV ile öldü
    (2026-09-27, aurora_ambient_loop.ogg yazılırken — dosya bozuldu, yedekten
    geri alındı). Dairesel sarmayı önlemek için süzgecin dürtü kuyruğu kadar
    dolgu yeter; bu süzgeçlerin kuyruğu birkaç milisaniyedir.
    """
    n = int(2 ** math.ceil(math.log2(max(x.size + 8192, 16))))
    X = np.fft.rfft(x, n)
    w = 2.0 * np.pi * np.fft.rfftfreq(n, 1.0 / fs) / fs
    z1 = np.exp(-1j * w)
    z2 = z1 * z1
    H = (b[0] + b[1] * z1 + b[2] * z2) / (a[0] + a[1] * z1 + a[2] * z2)
    return np.fft.irfft(X * H, n)[:x.size]


def lufs(x: np.ndarray, fs: float) -> float:
    """Bütünleşik yükseklik (LUFS), BS.1770 çift kapılamayla."""
    ## ── KANALLAR ORTALANMAZ, GÜÇLERİ TOPLANIR ───────────────────────────
    ## Burada `x.mean(axis=1)` yazıyordu ve ölçüm ffmpeg'in referans
    ## `ebur128` uygulamasından **3,0–4,1 LU KISIK** okuyordu (ölçüldü:
    ## müzik -20,5 ↔ -16,4 · ambiyans -35,2 ↔ -32,2). BS.1770 kanalların
    ## ÖRNEKLERİNİ ortalamaz; her kanalı ayrı K-ağırlıklar, blok güçlerini
    ## ağırlıkla ÇARPIP TOPLAR. İki özdeş kanalda fark tam 3,01 dB; geniş
    ## stereoda daha fazla, çünkü ortalama faz farkını da yok eder.
    ##
    ## Bu, aynı oturumda `gercek_tepe_db` için ZATEN düzeltilmiş hatanın
    ## kardeşiydi: tepe ölçümü mono indirgemeden kurtarılmış, yükseklik
    ## ölçümü unutulmuştu. Bir deseni bir yerde düzeltip kardeşini
    ## aramamak bu depodaki en sık kusur.
    ##
    ## Kanal ağırlıkları (BS.1770-4): L, R, C = 1,0 · arka kanallar = 1,41.
    if x.ndim == 1:
        x = x[:, None]
    kanal = int(x.shape[1])
    agirlik = [1.0, 1.0, 1.0, 1.41, 1.41, 1.41][:kanal]
    while len(agirlik) < kanal:
        agirlik.append(1.0)
    yk = [_suz(_suz(x[:, c].astype(np.float64), *_biquad_yuksek_raf(fs), fs=fs),
               *_biquad_yuksek_gecir(fs), fs=fs) for c in range(kanal)]
    y = yk[0]                               # kısa-dosya yedeği için ilk kanal
    blok = int(0.400 * fs)                 # 400 ms
    adim = int(0.100 * fs)                 # %75 örtüşme
    if y.size < blok:
        # ── KISA SESLER: BÜTÜNLEŞİK LUFS TANIMSIZDIR ──────────────────────
        # BS.1770 400 ms'lik bloklar üzerinden çalışır; daha kısa bir ses
        # için bütünleşik yükseklik hesaplanamaz. İlk sürüm burada -inf
        # döndürüyordu ve çağıran taraf bunu "kusurlu" sayıyordu — 691 kısa
        # SFX yanlışlıkla bütçe dışı raporlandı ve "SFX 8-10 LU kısık" gibi
        # YANLIŞ bir sonuç üretti. Gerçek fark ölçülünce ~4,5 dB RMS çıktı.
        #
        # Kısa sesler için doğru ölçü, K-ağırlıklı sinyalin TÜM dosya
        # üzerindeki kapılanmamış yüksekliğidir. Karşılaştırma için geçerli,
        # bütünleşik LUFS ile aynı şey olmadığı burada yazılı.
        kisa = sum(g * float(np.mean(yc ** 2)) for g, yc in zip(agirlik, yk))
        return float(-0.691 + 10.0 * np.log10(max(kisa, 1e-20)))
    basla = range(0, y.size - blok + 1, adim)
    z = np.array([sum(g * float(np.mean(yc[i:i + blok] ** 2))
                      for g, yc in zip(agirlik, yk)) for i in basla])
    z = np.maximum(z, 1e-20)
    l = -0.691 + 10.0 * np.log10(z)
    mutlak = l > -70.0                     # mutlak kapı
    if not mutlak.any():
        return -math.inf
    esik = -0.691 + 10.0 * np.log10(np.mean(z[mutlak])) - 10.0   # göreli kapı
    tut = mutlak & (l > esik)
    if not tut.any():
        tut = mutlak
    return float(-0.691 + 10.0 * np.log10(np.mean(z[tut])))


def gercek_tepe_db(x: np.ndarray, kat: int = 4, parca: int = 1 << 19) -> float:
    """dBTP — 4× aşırı örnekleyip tepe arar (örnekler arası tepeyi kaçırmamak için).

    PARÇALI ÇALIŞIR. Tüm dosyayı birden 4× aşırı örneklemek uzun müzikte
    belleği patlatıyordu (bkz. `_suz` künyesi). Tepe aramak yerel bir işlem
    olduğu için sinyal örtüşmeli parçalara bölünür; sonuç aynıdır.
    """
    # ── TEPE HER KANALDA AYRI ARANIR ──────────────────────────────────────
    # İlk sürüm mono indirgemeden ölçüyordu. Yanlış: birbirinden bağımsız iki
    # kanalın ortalaması tepeyi DÜŞÜRÜR, dosya ise o kanalları ayrı çalar.
    # Ölçüldü (2026-09-27): normalizasyondan sonra bibo-bash SFX'inde tepe
    # ihlali 64 → 100'e ÇIKTI, çünkü emniyet denetimi indirgemeye bakıyordu.
    if x.ndim > 1:
        return max(gercek_tepe_db(x[:, k], kat, parca) for k in range(x.shape[1]))
    if x.size == 0:
        return -120.0
    ortusme = 256
    tepe = 0.0
    for bas in range(0, x.size, parca):
        dilim = x[max(0, bas - ortusme):min(x.size, bas + parca + ortusme)]
        if dilim.size < 8:
            tepe = max(tepe, float(np.max(np.abs(dilim))) if dilim.size else 0.0)
            continue
        X = np.fft.rfft(dilim)
        Y = np.zeros(dilim.size * kat // 2 + 1, dtype=complex)
        Y[:X.size] = X
        y = np.fft.irfft(Y, dilim.size * kat) * kat
        tepe = max(tepe, float(np.max(np.abs(y))))
    return 20.0 * math.log10(max(tepe, 1e-12))


def olc(yol: pathlib.Path) -> dict | None:
    try:
        import soundfile as sf
        x, fs = sf.read(str(yol), dtype="float64", always_2d=False)
    except Exception as e:                 # bozuk/desteklenmeyen dosya
        return {"yol": yol, "hata": str(e)[:60]}
    if x.size == 0:
        return {"yol": yol, "hata": "boş"}
    L = lufs(x, float(fs))
    tp = gercek_tepe_db(x)
    return {"yol": yol, "lufs": L, "dbtp": tp, "sure": x.shape[0] / fs}


## Tepe tavanına bu kadar dB yaklaşmış dosya daha yüksek YAPILAMAZ.
## 2 dB: ölçülen başarısızların ortanca tepesi −1,7 dBTP, yani pay 0,7 dB.
TEPE_PAYI = 2.0


def rapor(m: dict) -> list[str]:
    if "hata" in m:
        return [f"okunamadı: {m['hata']}"]
    u = []
    hedef, tol = HEDEFLER.get(kategori(m["yol"]), VARSAYILAN)
    if not math.isfinite(m["lufs"]):
        u.append("sessiz (ölçülemedi)")
    elif abs(m["lufs"] - hedef) > tol:
        fark = m["lufs"] - hedef
        ## ── TEPE TAVANINA DAYANMIŞ DOSYA "KISIK" DEĞİLDİR ────────────────
        ##
        ## ÖLÇÜLDÜ (2026-10-02): bütçe dışı 522 dosyanın ortanca süresi
        ## **0,34 sn**, %60'ı 0,4 sn'nin altında — yani BS.1770'in kendi
        ## 400 ms'lik blok boyutundan kısa. Daha önemlisi: "kısık" denenlerin
        ## **%98'i zaten −1,7 dBTP'de tepe yapıyor**, yani −1 dBTP tavanına
        ## dayanmış durumda. Hem kısa hem uzun başarısızlarda aynı tablo
        ## (ortanca tepe −1,74 ve −1,69 dBTP).
        ##
        ## Sebep TEPE FAKTÖRÜ: geçici seslerin (tıklama, vuruş) tepe/yükseklik
        ## oranı yüksektir. −15 LUFS'a çıkarmak ~3 LU limitleme ister ve o da
        ## tıklamanın net hissini veren transienti ezer. Yani hedef bu varlık
        ## sınıfı için ULAŞILAMAZ ve kovalamak ZARARLIDIR.
        ##
        ## Kural: bir dosya ancak DAHA YÜKSEK OLABİLECEK YERİ VARSA kısıktır.
        ## Tepesi tavana `TEPE_PAYI` kadar yaklaşmışsa yükseltilemez; LUFS
        ## değeri raporlanır ama kusur SAYILMAZ. Yüksek olanlar (fark > 0)
        ## her zaman kusurdur — onlar kısılabilir.
        pay = TEPE_SINIR - m["dbtp"]          # tavana kalan dB
        if fark < 0 and pay < TEPE_PAYI:
            pass                              # tavana dayanmış: kusur değil
        else:
            u.append(f"{m['lufs']:.1f} LUFS — {kategori(m['yol'])} hedefi "
                     f"{hedef:+.0f}, fark {fark:+.1f} LU "
                     f"({'kısık' if fark < 0 else 'yüksek'})")
    if m["dbtp"] > TEPE_SINIR:
        u.append(f"gerçek tepe {m['dbtp']:+.2f} dBTP > {TEPE_SINIR:+.0f}")
    return u


def _ses_dosyalari() -> list[pathlib.Path]:
    o = []
    for g in sorted((KOK / "games").iterdir()):
        d = g / "assets" / "audio"
        if not d.is_dir():
            continue
        for p in sorted(d.rglob("*")):
            if p.suffix.lower() in (".ogg", ".wav", ".mp3") and "/build/" not in str(p):
                o.append(p)
    return o


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("dosyalar", nargs="*")
    ap.add_argument("--hepsi", action="store_true")
    ap.add_argument("--ozet", action="store_true", help="oyun başına özet")
    a = ap.parse_args()

    yollar = ([pathlib.Path(d) for d in a.dosyalar] if a.dosyalar
              else _ses_dosyalari() if a.hepsi else [])
    if not yollar:
        print("[ses] dosya ver ya da --hepsi")
        return 2

    kusurlu = 0
    oyun_ozet: dict[tuple[str, str], list[tuple[float, float]]] = {}
    for p in yollar:
        m = olc(p)
        if m is None:
            continue
        u = rapor(m)
        oyun = p.relative_to(KOK).parts[1] if p.is_relative_to(KOK) else "?"
        if "lufs" in m and math.isfinite(m["lufs"]):
            oyun_ozet.setdefault((oyun, kategori(p)), []).append((m["lufs"], m["dbtp"]))
        if u:
            kusurlu += 1
            if not a.ozet:
                ad = p.relative_to(KOK) if p.is_relative_to(KOK) else p
                print(f"  ✗ {ad}  —  " + " · ".join(u))

    if a.ozet:
        # Özet KATEGORİ kırılımıyla verilir; tek ortanca karma hiyerarşisini
        # gizler (aurora'nın müziği de kısık ama SFX'i hedefte — fark orada).
        print(f"  {'oyun':<15}{'kategori':<10}{'adet':>5}"
              f"{'ortanca':>9}{'hedef':>7}{'fark':>7}{'tepe>-1':>9}")
        for (oyun, kat) in sorted(oyun_ozet):
            v = oyun_ozet[(oyun, kat)]
            L = sorted(x[0] for x in v)
            ort = L[len(L) // 2]
            hedef, _tol = HEDEFLER.get(kat, VARSAYILAN)
            kirik = sum(1 for x in v if x[1] > TEPE_SINIR)
            print(f"  {oyun:<15}{kat:<10}{len(v):>5}{ort:>9.1f}"
                  f"{hedef:>7.0f}{ort - hedef:>+7.1f}{kirik:>9}")

    print(f"\n[ses] {len(yollar)} dosya · {kusurlu} tanesi bütçe dışı")
    print("      hedefler: " + " · ".join(
        f"{k} {v[0]:+.0f}±{v[1]:.0f}" for k, v in HEDEFLER.items())
        + f" · tepe ≤{TEPE_SINIR:+.0f} dBTP")
    return 1 if kusurlu else 0


if __name__ == "__main__":
    sys.exit(main())
