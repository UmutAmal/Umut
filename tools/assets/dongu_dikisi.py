#!/usr/bin/env python3
"""DÖNGÜ DİKİŞİNİ ONAR — kuyruğu başa çapraz-soldurur.

NEDEN: `tools/qa/muzik_dongusu.py` iki ambiyans dosyasında dikiş tıkı ölçtü
(`amb_wind.ogg` 2,17× · `gece_ortam.ogg` 1,57×). Döngüye giren bir dosyanın
son örneği ile ilk örneği arasındaki basamak, her sarmada duyulur bir tık
üretir — 9,5 saniyelik bir döngüde 10 dakikada 63 tık.

YÖNTEM: son `pay` saniye, ilk `pay` saniyenin ÜSTÜNE eşit-güç (equal-power)
çapraz-soldurulur ve kuyruk atılır. Sonuç: dosyanın sonu ile başı aynı
dalgaya oturur. Dosya `pay` kadar kısalır.

⚠ LUFS KORUNMALI: bus trim'leri (`default_bus_layout.tres`) dosya LUFS'undan
türetildi. Çapraz-solma yüksekliği kaydırırsa o trim bayatlar. Araç önce/sonra
LUFS'u yazdırır; sapma 0,5 LU'yu geçerse UYARIR.

Orijinaller `/Volumes/ZA/.umuty-olu/ses_dikis_<tarih>/` altına yedeklenir —
bu depoda ses varlığı silinmez.

KULLANIM
    python3 tools/assets/dongu_dikisi.py <dosya> [...]      # ölç ve ONAR
    python3 tools/assets/dongu_dikisi.py --kuru <dosya>     # yalnız ölç
"""
from __future__ import annotations

import pathlib
import shutil
import subprocess
import sys

# ÇAPRAZ-SOLMA PENCERESİ. 0,25 sn dikişi kapatır ama dosyanın KENDİ
# kapanış solmasını yutmaz: `amb_wind.ogg` 0,25 ile tık'tan kurtuldu
# (2,17 → 0,30) ama kuyruğu 0,17'de kaldı, yani döngüde hâlâ ölü boşluk
# vardı. Süpürüldü (0,25 · 0,5 · 1,0 · 1,5 · 2,0 · 2,5): 1,0 sn ikisini
# birden çözen en kısa pencere (dikiş 0,17 · kuyruk 0,68). Daha uzun pencere
# daha iyi kuyruk verir ama dosyayı kısaltıp tekrar sıklığını artırır.
# `--pay <sn>` ile geçersiz kılınır.
PAY_SN = 0.25          # varsayılan; solması olan dosyalarda 1,0 kullanın
SR = 44100
YEDEK = pathlib.Path("/Volumes/ZA/.umuty-olu/ses_dikis_2026-10-30")


def _oku(p: pathlib.Path):
    import numpy as np
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", str(p), "-f", "f32le",
                        "-ac", "2", "-ar", str(SR), "-"],
                       capture_output=True, timeout=180)
    x = np.frombuffer(r.stdout, dtype="<f4")
    return x.reshape(-1, 2).copy()


def _lufs(p: pathlib.Path) -> float:
    r = subprocess.run(["ffmpeg", "-v", "info", "-i", str(p),
                        "-af", "ebur128=framelog=quiet", "-f", "null", "-"],
                       capture_output=True, text=True, timeout=180)
    for satir in reversed((r.stderr or "").splitlines()):
        if "I:" in satir and "LUFS" in satir:
            try:
                return float(satir.split("I:")[1].split("LUFS")[0].strip())
            except (IndexError, ValueError):
                pass
    return float("nan")


def dikis(x) -> float:
    import numpy as np
    m = x.mean(axis=1)
    d = np.abs(np.diff(m))
    en_sert = float(d.max()) if d.size else 0.0
    if en_sert <= 0.0:
        return -1.0
    return float(abs(m[0] - m[-1])) / en_sert


def onar(p: pathlib.Path, kuru: bool = False) -> None:
    import numpy as np
    x = _oku(p)
    n = int(PAY_SN * SR)
    if x.shape[0] < n * 3:
        print(f"{p.name}: çok kısa, atlandı")
        return
    once_d, once_l = dikis(x), _lufs(p)
    # eşit güç: toplam enerji sabit kalsın, ortada çukur olmasın
    t = np.linspace(0.0, 1.0, n, dtype="float32")[:, None]
    giren, cikan = np.sqrt(t), np.sqrt(1.0 - t)
    y = x[:-n].copy()
    y[:n] = x[:n] * giren + x[-n:] * cikan
    # ⚠ BELLEKTEKİ DİZİ DEĞİL YAZILAN DOSYA ÖLÇÜLÜR. İlk sürüm `y`yi, yani
    # kodlamadan ÖNCEKİ float diziyi ölçüp "0,05" diyordu; Vorbis kayıplı
    # olduğu için çözülen dosya 0,30 çıkıyor. Yani araç kendi sonucunu
    # 6 kat iyi gösteriyordu. Niyeti değil ÜRÜNÜ ölç.
    print(f"{p.name:<20} dikiş {once_d:.2f} → ", end="")
    if kuru:
        print(f"{dikis(y):.2f}*  süre {x.shape[0]/SR:.2f}s → {y.shape[0]/SR:.2f}s"
              f"   (kuru koşu — * kodlama ÖNCESİ, gerçek sonuç biraz yüksek çıkar)")
        return
    YEDEK.mkdir(parents=True, exist_ok=True)
    # ⚠ YEDEK ADI OYUN ADINI TAŞIMALI. İlk sürüm `p.parts[-4]` kullanıyordu;
    # `games/<oyun>/assets/audio/proc/x.ogg` yolunda bu "assets" demek ve
    # dört oyunun aynı adlı dosyası TEK yedeğe yazılıp üçü eziliyordu
    # (ölçüldü: 5 dosya onarıldı, 2 yedek kaldı). Oyun adı yolun `games/`
    # bileşeninden SONRAKİ parçadır; yoksa tam yol düzleştirilir.
    parcalar = list(p.parts)
    if "games" in parcalar and parcalar.index("games") + 1 < len(parcalar):
        oyun = parcalar[parcalar.index("games") + 1]
    else:
        oyun = "_".join(parcalar[:-1])[-40:].strip("/_") or "bilinmeyen"
    hedef = YEDEK / f"{oyun}__{p.name}"
    shutil.copy(p, hedef)
    # ⚠ KODLAYICI: bu makinedeki ffmpeg'de `libvorbis` YOK (yalnız deneysel
    # yerel `vorbis`, kalitesi düşük). `soundfile` libsndfile üzerinden gerçek
    # libvorbis'e yazıyor — jenerasyon kaybı en aza iner. Kodlama başarısız
    # olursa dosyaya DOKUNULMAZ: yarım yazılmış bir ses varlığı, hiç
    # düzeltilmemiş olandan kötüdür.
    gecici = p.with_suffix(".tmp.ogg")
    try:
        import soundfile as sf                            # noqa: PLC0415
        sf.write(str(gecici), y, SR, format="OGG", subtype="VORBIS")
    except Exception as ex:                               # noqa: BLE001
        print(f"   ⚠ KODLAMA BAŞARISIZ ({ex}), dosyaya dokunulmadı")
        gecici.unlink(missing_ok=True)
        return
    if not gecici.exists() or gecici.stat().st_size < 1024:
        print("   ⚠ ÇIKTI ÇOK KÜÇÜK, dosyaya dokunulmadı")
        gecici.unlink(missing_ok=True)
        return
    gecici.replace(p)
    sonra_d = dikis(_oku(p))          # YAZILAN dosyadan
    print(f"{sonra_d:.2f}   süre {x.shape[0]/SR:.2f}s → {y.shape[0]/SR:.2f}s",
          end="")
    if sonra_d >= 1.0:
        print("   ⚠ HÂLÂ EŞİK ÜSTÜ", end="")
    sonra_l = _lufs(p)
    sap = abs(sonra_l - once_l) if once_l == once_l and sonra_l == sonra_l else 99.0
    print(f"   LUFS {once_l:.1f} → {sonra_l:.1f}"
          f"{'  ⚠ 0,5 LU ÜSTÜ SAPMA — bus trimini yenile' if sap > 0.5 else ''}")


if __name__ == "__main__":
    for i, a in enumerate(sys.argv):
        if a == "--pay" and i + 1 < len(sys.argv):
            PAY_SN = float(sys.argv[i + 1])
    kuru = "--kuru" in sys.argv
    yollar = [pathlib.Path(a) for a in sys.argv[1:]
              if not a.startswith("--") and not a.replace(".", "", 1).isdigit()]
    if not yollar:
        print(__doc__)
        raise SystemExit(2)
    for y in yollar:
        onar(y, kuru)
