#!/usr/bin/env python3
"""Umuty — İZLENEN OYNATMA OTURUMU KAYDI (sözleşme §2.2).

Sahibi oyunu oynar, bu araç oturumu kaydeder; ben kareleri okuyup
*oyuncunun neyi anlamadığını* not ederim. `play.py`'den farkı: orada BEN
oynuyorum (motorun girdi hattına sentetik olay basarak), burada İNSAN
oynuyor. Eğlence kapısının ikinci parçası yalnızca bu yolla ölçülebilir.

NEDEN AYRI ARAÇ: `play.py` sentetik girdi üretir ve kendi kaydını alır;
insan oturumunda girdi üretilmez, yalnız gözlenir. İkisini tek araçta
birleştirmek "kim oynadı" bilgisini kaybettirirdi — ve o bilgi kanıtın
TAMAMIDIR: benim oynadığım oturum eğlence hakkında hiçbir şey söylemez.

ÜÇ SESSİZ BAŞARISIZLIK ÖNLENİR:
  1. `screenrecord` tek çağrıda ~180 sn ile sınırlı. 20 dakikalık oturum
     parçalara bölünür; parçalar arası boşluk ÖLÇÜLÜR ve raporlanır
     (gizlenmez — kayıp saniye, görülmemiş saniyedir).
  2. Oyun ön plandan düşerse (çökme, ana ekrana dönüş) kayıt devam eder
     ve dolu görünür. Bellekteki gerçek vaka: okey-classic tekrar oynatması
     Android ana ekranına düşmüştü ve "kayıt alındı" sanılmıştı. Bu yüzden
     ön plandaki uygulama periyodik örneklenir; oyun düşerse OTURUM
     GEÇERSİZ işaretlenir.
  3. Disk: önyükleme diski dar (bkz. bellek). Kayıtlar depo dışı bölüme
     yazılır, cihazdan her parça çekildikten sonra silinir.

Kullanım:
    python3 tools/qa/oynatma_kaydi.py --oyun bibo-market --dakika 20
    python3 tools/qa/oynatma_kaydi.py --kendini-sina
"""
from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

ADB = Path.home() / "Library/Android/sdk/platform-tools/adb"
# Depo dışı bölüm: önyükleme diski dar, 20 dk kayıt ~400 MB.
OUT_KOK = Path("/Volumes/ZA/.umuty-qa/oynatma")
PARCA_SN = 170          # screenrecord tavanı 180; pay bırakıldı
ORNEK_SN = 15           # ön plan uygulaması kaç saniyede bir örneklenir
KARE_ARALIK_SN = 2      # inceleme karesi sıklığı


# ── SAF MANTIK (sınanabilir) ────────────────────────────────────────────

def parcalari_planla(toplam_sn: float, parca_sn: int = PARCA_SN) -> list[int]:
    """Oturumu screenrecord tavanının altında parçalara böler.

    Son parça kalan süre kadardır; 0 uzunlukta parça ÜRETİLMEZ (aksi hâlde
    ffmpeg boş girdiyle düşer ve sebebi kayıtta görünmez)."""
    if toplam_sn <= 0:
        return []
    tam, kalan = divmod(int(round(toplam_sn)), parca_sn)
    plan = [parca_sn] * tam
    if kalan > 0:
        plan.append(kalan)
    return plan


def on_plan_paketi(dumpsys_cikti: str) -> str:
    """`dumpsys activity activities` çıktısından ön plandaki paket adı.

    İki alan da aranır: yeni Android'de `topResumedActivity`, eskide
    `mResumedActivity`. Hiçbiri yoksa boş döner — ÇAĞIRAN BUNU HATA
    SAYMALIDIR, "oyun ön planda" varsaymamalıdır."""
    for alan in ("topResumedActivity", "mResumedActivity"):
        m = re.search(alan + r"=ActivityRecord\{[^ ]+ \S+ ([\w.]+)/", dumpsys_cikti)
        if m:
            return m.group(1)
    return ""


def oturum_gecerli_mi(ornekler: list[str], paket: str) -> tuple[bool, list[int]]:
    """Oyun TÜM örneklerde ön planda mıydı? Değilse hangi örneklerde değil.

    Boş paket adı (okunamadı) da başarısızlık sayılır: ölçülemeyen şey
    "geçti" sayılamaz."""
    kacak = [i for i, p in enumerate(ornekler) if p != paket]
    return (not kacak and bool(ornekler)), kacak


# ── KENDİNİ SINAMA ──────────────────────────────────────────────────────

def kendini_sina() -> int:
    gecen = basarisiz = 0

    def sina(ad: str, olan, beklenen):
        nonlocal gecen, basarisiz
        if olan == beklenen:
            gecen += 1
        else:
            basarisiz += 1
            print(f"  ✗ {ad}\n      olan={olan!r}\n      beklenen={beklenen!r}")

    # Parça planı
    sina("20 dk → 7 parça", parcalari_planla(1200), [170] * 7 + [10])
    sina("tam katı artık parça üretmez", parcalari_planla(340), [170, 170])
    sina("kısa oturum tek parça", parcalari_planla(45), [45])
    sina("sıfır süre boş plan", parcalari_planla(0), [])
    sina("plan toplamı korunur", sum(parcalari_planla(1200)), 1200)

    # Ön plan ayrıştırma
    yeni = "topResumedActivity=ActivityRecord{119889751 u0 com.umuty.market/.GodotApp t2}"
    eski = "mResumedActivity=ActivityRecord{abc u0 com.umuty.bash/.GodotApp t9}"
    sina("yeni alan okunur", on_plan_paketi(yeni), "com.umuty.market")
    sina("eski alan okunur", on_plan_paketi(eski), "com.umuty.bash")
    sina("alan yoksa BOŞ döner", on_plan_paketi("alakasiz cikti"), "")

    # Geçerlilik — asıl karşı sınama: ana ekrana düşen oturum GEÇERSİZ olmalı
    launcher = "com.google.android.apps.nexuslauncher"
    oyun = "com.umuty.market"
    sina("hep ön planda → geçerli",
         oturum_gecerli_mi([oyun] * 5, oyun), (True, []))
    sina("ana ekrana düştü → GEÇERSİZ, indeks bildirilir",
         oturum_gecerli_mi([oyun, oyun, launcher, launcher, oyun], oyun),
         (False, [2, 3]))
    sina("okunamayan örnek de GEÇERSİZ",
         oturum_gecerli_mi([oyun, "", oyun], oyun), (False, [1]))
    sina("hiç örnek yok → GEÇERSİZ (ölçülmeyen geçmez)",
         oturum_gecerli_mi([], oyun), (False, []))

    print(f"\nkendini sınama: {gecen} geçti, {basarisiz} düştü")
    return 0 if basarisiz == 0 else 1


# ── CİHAZ İŞLERİ ────────────────────────────────────────────────────────

def adb(*a: str, **kw) -> subprocess.CompletedProcess:
    return subprocess.run([str(ADB), *a], capture_output=True, text=True, **kw)


def cihaz_var_mi() -> str:
    if not ADB.exists():
        return ""
    r = adb("devices")
    for satir in r.stdout.splitlines()[1:]:
        if "\tdevice" in satir:
            return satir.split("\t")[0]
    return ""


def on_plan() -> str:
    return on_plan_paketi(adb("shell", "dumpsys", "activity", "activities").stdout)


def kaydet(oyun: str, dakika: float) -> int:
    if not cihaz_var_mi():
        print("✗ adb cihazı yok. Emülatörü aç ya da telefonu bağla.")
        return 1

    paket = on_plan()
    if not paket:
        print("✗ Ön plandaki uygulama okunamadı — kayıt başlatılmadı.")
        return 1
    if "launcher" in paket.lower():
        print(f"✗ Ön planda oyun yok ({paket}). ÖNCE oyunu aç, sonra bu komutu koştur.")
        print("  Sebep: ana ekranı kaydetmek 'kayıt alındı' yanılgısı üretir.")
        return 1

    plan = parcalari_planla(dakika * 60)
    out = OUT_KOK / f"{oyun}-{time.strftime('%Y%m%d-%H%M%S')}"
    out.mkdir(parents=True, exist_ok=True)
    print(f"oyun paketi : {paket}")
    print(f"kayıt yeri  : {out}")
    print(f"plan        : {len(plan)} parça / {sum(plan)} sn\n")
    print("▶ ŞİMDİ OYNA. Sana hiçbir şey söylemeyeceğim — protokol bu.\n")

    parcalar: list[Path] = []
    ornekler: list[str] = []
    bosluk = 0.0
    for i, sn in enumerate(plan, 1):
        dev = f"/sdcard/umuty-oynatma-{i}.mp4"
        t0 = time.time()
        p = subprocess.Popen([str(ADB), "shell", "screenrecord",
                              "--time-limit", str(sn), "--bit-rate", "4000000", dev])
        # Kayıt sürerken ön planı örnekle — oyun düşerse yakalanır.
        while p.poll() is None:
            time.sleep(ORNEK_SN)
            if p.poll() is None:
                ornekler.append(on_plan())
        yerel = out / f"parca-{i:02d}.mp4"
        adb("pull", dev, str(yerel))
        adb("shell", "rm", "-f", dev)
        if yerel.exists():
            parcalar.append(yerel)
        gecen = time.time() - t0
        bosluk += max(0.0, gecen - sn)
        print(f"  parça {i}/{len(plan)} alındı ({sn} sn, +{gecen - sn:.1f} sn ek yük)")

    gecerli, kacak = oturum_gecerli_mi(ornekler, paket)

    # Tek dosyaya birleştir
    tam = out / "oturum.mp4"
    if parcalar:
        liste = out / "parcalar.txt"
        liste.write_text("".join(f"file '{p.name}'\n" for p in parcalar))
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat",
                        "-safe", "0", "-i", str(liste), "-c", "copy", str(tam)],
                       check=False)
        # İnceleme kareleri — üzerine saniye yazılır, not alırken referans olur
        kare = out / "kareler"
        kare.mkdir(exist_ok=True)
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(tam),
                        "-vf", f"fps=1/{KARE_ARALIK_SN},"
                               f"drawtext=text='%{{pts\\:hms}}':x=10:y=10:"
                               f"fontsize=28:fontcolor=yellow:box=1:boxcolor=black@0.6",
                        str(kare / "k-%04d.png")], check=False)

    print()
    print(f"{'✓' if gecerli else '✗'} oturum geçerliliği: "
          f"{'oyun hep ön plandaydı' if gecerli else f'OYUN {len(kacak)} ÖRNEKTE ÖN PLANDA DEĞİLDİ → GEÇERSİZ'}")
    print(f"  parça arası kayıp : {bosluk:.1f} sn ({bosluk / max(sum(plan), 1) * 100:.1f}%)")
    print(f"  video             : {tam if tam.exists() else '(üretilemedi)'}")
    print(f"  inceleme karesi   : {len(list((out / 'kareler').glob('*.png'))) if (out / 'kareler').exists() else 0}")
    return 0 if gecerli else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--oyun", default="oyun")
    ap.add_argument("--dakika", type=float, default=20.0)
    ap.add_argument("--kendini-sina", action="store_true")
    a = ap.parse_args()
    if a.kendini_sina:
        return kendini_sina()
    if not shutil.which("ffmpeg"):
        print("✗ ffmpeg yok (brew install ffmpeg)")
        return 1
    return kaydet(a.oyun, a.dakika)


if __name__ == "__main__":
    sys.exit(main())
