#!/usr/bin/env python3
"""MÜZİK DÖNGÜ SIKLIĞI — aynı ezgi bir oturumda kaç kez tekrarlanıyor?

═══════════════════════════════════════════════════════════════════════════
NEDEN AYRI BİR KAPI
═══════════════════════════════════════════════════════════════════════════

`audio.py` seviyeyi ve sürekliliği ölçüyor, `bus.py` yüksekliği, `ses_olcum.py`
LUFS'u. Hiçbiri TEKRAR SIKLIĞINI ölçmüyor — oysa kulak yorgunluğunun en kaba
biçimi budur ve bu depoda zaten bir kez elle yakalandı:

  `docs/ARASTIRMA_2026-10_BUTUNLUK.md` §3705 — night-hunt'ın 10,5 saniyelik
  gece ortam döngüsü: *"10 dakikalık oturumda 57 tık"*, ağırlık **ağır**,
  karar **YENİDEN YAPIM**.

Elle yakalanan bir kusur, ölçülmediği sürece geri gelir. Bu araç aynı ölçütü
(10 dakikalık oturumda tekrar sayısı) her koşuda hesaplar.

═══════════════════════════════════════════════════════════════════════════
OTURUM NEDEN 10 DAKİKA
═══════════════════════════════════════════════════════════════════════════

Uydurulmadı; deponun kendi araştırmasından: `docs/INSAN_ARASTIRMASI.md`
GameAnalytics 2025 ölçümünü aktarıyor — üst %25 projelerde ortalama oturum
8–9 dakika, medyan 5–6 dakika. Birleştirme oyunlarında oturum başına 4,0–4,5
dakika (Gossip Harbor 186 dk/41 oturum, Travel Town 128 dk/32 oturum).
10 dakika üst çeyreğin biraz üstü: tekrar sıklığını EN KÖTÜ makul durumda
ölçer. §3705 de aynı pencereyi kullanmış; birim değiştirmemek için korundu.

═══════════════════════════════════════════════════════════════════════════
EŞİK VERİDEN SEÇİLDİ
═══════════════════════════════════════════════════════════════════════════

Depodaki 30 müzik dosyasının süresi ölçülünce iki küme çıkıyor ve aralarında
geniş bir boşluk var:

    16,6 · 23,0 · 24,1 · 24,9  ‖  51,7 · 67,4 · 67,4 · 80,2 · 87,0 · 97,5 · …

Eşik o boşluğa konuldu: **40 saniye**, yani 10 dakikalık oturumda **15
tekrar**. 24,9 sn → 24 tekrar (eşik altı), 51,7 sn → 11,6 tekrar (üstü).
Eşiği veriye değil kulağa göre koymak mümkün değildi: bu araç sesi duyamaz.

⚠ BU ARAÇ "SIKICI MI" DEMEZ. Yalnız "aynı ezgi şu sıklıkta tekrarlanıyor"
der. Uzun bir parça da sıkıcı olabilir; kısa bir döngü iyi yazılmışsa
taşıyabilir. Sayı bir KARAR değil, bir SORU işaretidir.

KULLANIM
    python3 tools/qa/muzik_dongusu.py            # tüm oyunlar
    python3 tools/qa/muzik_dongusu.py --kapi     # çıkış kodu
"""
from __future__ import annotations

import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
OTURUM_SN = 600.0          # 10 dakika — gerekçesi künyede
AZAMI_TEKRAR = 15.0        # = 40 sn döngü; ölçülen dağılımdaki boşluğa kondu
# ⚠ AMBİYANS MELODİ GİBİ YARGILANMAZ. İlk sürüm tek ölçüt kullanıyordu ve
# 32 ambiyans dosyasının 32'sini birden işaretledi — "hepsi aynı yönde ihlal
# ediyorsa şüpheli olan eşiktir". 9,5 saniyelik bir CROWD MURMUR döngüsü,
# 9,5 saniyelik bir EZGİ döngüsüyle aynı şey değil: ambiyansta kulağı rahatsız
# eden tekrar değil DİKİŞTEKİ TIK'tır. §3705'in şikâyeti de tam buydu.
# Ölçüt kendi kendini normalleştirir: 1,0 = "dikiş dosyanın kendi en sert
# geçişinden kötü değil". Uydurulmuş mutlak bir eşik yok.
AZAMI_DIKIS = 1.0
# KUYRUK: son 0,5 sn'nin RMS'i genel RMS'e oranla. Eşik ölçülen dağılımdaki
# boşluğa kondu: 0,00 · 0,01 ‖ 0,53 · 0,64 · 0,79. Altındakiler sessizliğe
# soluyor, yani döngüde her sarmada ölü bir boşluk var.
KUYRUK_ASGARI = 0.35
SES_UZANTI = (".ogg", ".mp3", ".wav", ".flac")


_BUS = None


def _bus_of(p: pathlib.Path) -> str:
    """`tools/qa/bus.py` sınıflandırması — kopyalanmadan kullanılır."""
    global _BUS
    if _BUS is None:
        import importlib.util                             # noqa: PLC0415
        spec = importlib.util.spec_from_file_location(
            "bus", KOK / "tools" / "qa" / "bus.py")
        _BUS = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(_BUS)
    return _BUS.bus_of(p)


def sure(p: pathlib.Path) -> float:
    """Saniye cinsinden süre; ölçülemezse 0."""
    try:
        r = subprocess.run(
            ["ffprobe", "-v", "error", "-show_entries", "format=duration",
             "-of", "csv=p=0", str(p)],
            capture_output=True, text=True, timeout=30)
        return float((r.stdout or "0").strip() or 0.0)
    except (subprocess.SubprocessError, ValueError, OSError):
        return 0.0


def donguye_giriyor_mu(oyun: pathlib.Path) -> bool:
    """Oyun müziği gerçekten döngüye sokuyor mu?

    İki biçim var: `finished.connect(... .play)` (elle sarma) ve akışın kendi
    `loop = true` bayrağı. Döngüye girmeyen bir parça tekrarlamaz, dolayısıyla
    bu kapının konusu değildir — ölçüp raporlamak yanlış alarm olurdu.
    """
    for f in (oyun / "scripts").rglob("*.gd"):
        t = f.read_text(encoding="utf-8", errors="ignore")
        if "loop = true" in t or ("finished.connect" in t and ".play" in t):
            return True
    return False


def dikis_orani(p: pathlib.Path) -> float:
    """Döngü dikişindeki sıçrama, dosyanın KENDİ en sert geçişine oranla.

    §3705'in ölçütü birebir: *"döngü başı/sonu arasındaki örnek atlaması,
    dosyanın kendi en sert geçişinin 44 katı"*. Kendi kendini normalleştirir,
    yani mutlak bir eşik uydurmak gerekmez — 1,0 "dikiş dosyanın en sert
    yerinden kötü değil" demektir.

    Ölçülemezse -1 döner (sessizce 0 dönmek "dikiş yok" yalanı olurdu).
    """
    try:
        r = subprocess.run(
            ["ffmpeg", "-v", "error", "-i", str(p), "-f", "s16le",
             "-ac", "1", "-ar", "44100", "-"],
            capture_output=True, timeout=120)
        ham = r.stdout
    except (subprocess.SubprocessError, OSError):
        return -1.0
    if len(ham) < 4096:
        return -1.0
    import array
    x = array.array("h")
    x.frombytes(ham[: len(ham) - (len(ham) % 2)])
    if len(x) < 1024:
        return -1.0
    # Dosyanın kendi en sert komşu-örnek farkı
    en_sert = 0
    for i in range(1, len(x)):
        d = x[i] - x[i - 1]
        if d < 0:
            d = -d
        if d > en_sert:
            en_sert = d
    if en_sert == 0:
        return -1.0
    dikis = abs(x[0] - x[-1])
    return dikis / float(en_sert)


def kuyruk_orani(p: pathlib.Path) -> float:
    """Son 0,5 saniyenin RMS'i, dosyanın genel RMS'ine oranla.

    NEDEN AYRI BİR ÖLÇÜT: dikiş oranı bunu GÖREMEZ. Sessizliğe solan bir
    dosyanın dikişi pürüzsüzdür (sessizlik→sessizlik, basamak yok) ama
    DÖNGÜYE SOKULDUĞUNDA her sarmada ölü bir boşluk duyulur: müzik → sessizlik
    → müzik. `market_mutfak.ogg` 16,6 saniyede bir bunu yapıyor.

    Kapanış parçası olarak yazılmış bir dosyayı döngüye sokmak tasarım
    hatasıdır; dosyanın kendisi kusurlu değildir.
    """
    import array
    try:
        r = subprocess.run(
            ["ffmpeg", "-v", "error", "-i", str(p), "-f", "s16le",
             "-ac", "1", "-ar", "44100", "-"],
            capture_output=True, timeout=180)
    except (subprocess.SubprocessError, OSError):
        return -1.0
    ham = r.stdout
    if len(ham) < 44100 * 2:
        return -1.0
    x = array.array("h")
    x.frombytes(ham[: len(ham) - (len(ham) % 2)])
    n = min(22050, len(x))
    son = (sum(float(v) * v for v in x[-n:]) / n) ** 0.5
    gen = (sum(float(v) * v for v in x) / len(x)) ** 0.5
    return son / gen if gen > 0 else -1.0


def tara() -> tuple[list, int, int]:
    satirlar: list = []
    bakilan = 0
    atlanan_oyun = 0
    for g in sorted((KOK / "games").iterdir()):
        if not g.is_dir() or g.name == "Eski" or not (g / "project.godot").is_file():
            continue
        if not donguye_giriyor_mu(g):
            atlanan_oyun += 1
            continue
        kok = g / "assets" / "audio"
        if not kok.is_dir():
            continue
        # ⚠ KAPSAM: yalnız `music/` klasörüne bakmak, bu kapıyı DOĞURAN
        # bulguyu kaçırıyordu. §3705'teki 10,5 saniyelik döngü night-hunt'ın
        # `gece_ortam.ogg`si ve o dosya `music/` altında DEĞİL, `audio/`
        # kökünde. Döngüye giren iki kategori var — müzik ve ambiyans — ve
        # ikisini de `bus.py::bus_of` zaten sınıflandırıyor (orada
        # `gece_ortam.ogg` için açık bir geçersiz kılma da var). Sınıflandırmayı
        # burada yeniden yazmak, kopyalanan ölçütün tüketiciden sapması
        # demekti; aynısı kullanılıyor.
        for p in sorted(kok.rglob("*")):
            if p.suffix.lower() not in SES_UZANTI:
                continue
            if _bus_of(p) not in ("Music", "Ambiyans"):
                continue
            s = sure(p)
            kat = _bus_of(p)
            if s <= 0.0:
                satirlar.append((g.name, p.name, kat, 0.0, -1.0, -1.0, -1.0))
                continue
            bakilan += 1
            # DİKİŞ yalnız ambiyansta ölçülür: müzik zaten melodi tekrarıyla
            # yargılanıyor ve 6 dakikalık bir parçayı ham çözmek pahalı.
            d = dikis_orani(p) if kat == "Ambiyans" else -1.0
            k = kuyruk_orani(p)
            satirlar.append((g.name, p.name, kat, s, OTURUM_SN / s, d, k))
    return satirlar, bakilan, atlanan_oyun


def main() -> int:
    satirlar, bakilan, atlanan = tara()
    if bakilan == 0:
        print("⚠ HİÇBİR müzik dosyası ölçülemedi — bu bir sonuç değil, "
              "ölçümün yapılmadığının itirafıdır (ffprobe yok mu?).")
        return 1
    print(f"{'oyun':<14}{'parça':<30}{'tür':<10}{'süre':>8}"
          f"{'10dk tekrar':>13}{'dikiş':>8}{'kuyruk':>7}  durum")
    kotu = 0
    for oyun, ad, kat, s, tek, dik, kuy in sorted(satirlar, key=lambda r: -r[4]):
        if tek < 0:
            print(f"{oyun:<14}{ad:<30}{kat:<10}{'—':>8}{'ÖLÇÜLEMEDİ':>13}"
                  f"{'—':>8}  ⚠")
            kotu += 1
            continue
        if kat == "Ambiyans":
            kot = dik > AZAMI_DIKIS or dik < 0
            d_s = f"{dik:>8.2f}" if dik >= 0 else f"{'ölçülemedi':>8}"
            not_ = "⚠ DİKİŞTE TIK" if kot else "tamam"
        else:
            kot = tek > AZAMI_TEKRAR
            d_s = f"{'—':>8}"
            not_ = "⚠ ÇOK SIK TEKRAR" if kot else "tamam"
        # ── ÖLÜ BOŞLUK YALNIZ SIK TEKRARLA BİRLEŞİNCE KUSURDUR ───────────
        # İlk sürüm "soluyor mu" diye sordu ve 63 parçanın 29'unu işaretledi.
        # Sebep: bunların çoğu Kevin MacLeod KÜTÜPHANE parçası ve yayımlanmış
        # bir müzik parçasının düzgün bir kapanışı OLUR — kusur değil, normal.
        # Yine 17. tuzak: ihlal oranı yükseldiğinde şüphelenilecek olan eşik.
        #
        # Doğru soru "soluyor mu" değil, "NE SIKLIKTA soluyor". 364 saniyede
        # bir duyulan kapanış sorun değil; 16,6 saniyede bir duyulan matkap.
        # Bu yüzden ölçüt tekrar sıklığıyla BİRLEŞTİRİLDİ: sessizliğe solmak
        # ancak parça zaten sık tekrarlıyorsa bildirilir.
        if 0.0 <= kuy < KUYRUK_ASGARI and tek > AZAMI_TEKRAR:
            kot = True
            not_ = (not_ + " + " if not_ != "tamam" else "") + "⚠ SESSİZLİĞE SOLUYOR"
        kotu += 1 if kot else 0
        print(f"{oyun:<14}{ad:<30}{kat:<10}{s:>7.1f}s{tek:>13.1f}{d_s}"
              f"{kuy:>7.2f}  {not_}")
    print(f"\nölçülen parça: {bakilan}")
    print(f"  MÜZİK ölçütü : 10 dakikada ≤{AZAMI_TEKRAR:.0f} tekrar "
          f"(≥{OTURUM_SN / AZAMI_TEKRAR:.0f} sn döngü)")
    print(f"  AMBİYANS ölçütü: dikiş ≤{AZAMI_DIKIS:.1f}× (dosyanın kendi en "
          f"sert geçişine oranla)")
    if atlanan:
        print(f"müziği döngüye sokmayan oyun (kapsam dışı): {atlanan}")
    print(f"eşik üstü: {kotu}")
    return 1 if (kotu and "--kapi" in sys.argv) else 0


if __name__ == "__main__":
    raise SystemExit(main())
