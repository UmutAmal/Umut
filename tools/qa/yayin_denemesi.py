#!/usr/bin/env python3
"""Umuty — YAYIN DERLEMESİNİ GERÇEKTEN ÇALIŞTIR (on bir oyun, gerçek cihaz).

NEDEN VAR
─────────
2026-11-08'e kadar bu depodaki **her test hata ayıklama derlemesinde** koştu:
birim testleri, görsel regresyon, mağaza kareleri, elle oynama — hepsi.
Oyuncunun indireceği şey ise YAYIN derlemesidir ve ikisi aynı program değildir:

  · `OS.is_debug_build()` yayında **false** döner. Bu depoda o bayrağa bağlı
    EN AZ üç davranış var: reklam yer tutucusu çizilmez, QA kancaları ölür
    (`_qa_kanca`, `--nh-qa-aim`), hata ayıklama sondaları susar.
  · Yayın derlemesi farklı iyileştirme bayraklarıyla ve hata ayıklama
    simgeleri olmadan paketlenir.
  · Paketleme yolu başkadır: AAB → Play'in APK üretimi. Hata ayıklamada hiç
    koşmayan bir adım.

Yani "214/214 test yeşil" cümlesi yayın derlemesi hakkında HİÇBİR ŞEY
söylemiyordu. Depo hafızasındaki kural bunu zaten yazıyor: *kapı AÇIK
yanıltıcıdır* — geçitler yeşilken elle oynayınca kusur çıktı.

NE YAPAR
────────
  1. Yayın AAB'sini `bundletool` ile evrensel APK'ye çevirir,
  2. cihaza kurar ve **DEBUGGABLE bayrağı olmadığını** doğrular,
  3. açar, tarifteki dokunuşları yapar, kare alır,
  4. logcat'te betik hatası / çökme arar,
  5. kareyi içerik denetiminden geçirir (boş ekran yakalanır).

Hüküm vermez: kareleri yan yana dizer, BAKILMASI gerekir. Bu aracın işi
"çalışıyor mu" sorusunu cevaplamak, "iyi mi" sorusunu değil.

KULLANIM
────────
    python3 tools/qa/yayin_denemesi.py --oyun okey-classic
    python3 tools/qa/yayin_denemesi.py --hepsi

⚠ AAB'ler `--export-release` ile ÖNCEDEN üretilmiş olmalı. İmza anahtarı
ortam değişkenlerinden gelir (bkz. docs/RELEASE_RUNBOOK.md §2.1); bu araç
anahtar OLUŞTURMAZ ve parola İSTEMEZ.
"""
from __future__ import annotations

import argparse
import os
import pathlib
import subprocess
import sys
import time

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

## ⚠ ALFABETİK VE TAM OLMALI. `--hepsi` hedefleri BU SÖZLÜKTEN alıyor
## (`sorted(PAKET)`); burada olmayan oyun için araç "yayın derlemesi
## denenmedi" bile DEMİYOR, adını hiç anmıyor — yani denenmemiş bir oyun
## denenmiş gibi görünüyor. Paket adları `games/<oyun>/export_presets.cfg`
## → `package/unique_name` satırından okunur.
PAKET = {
    "aurora-2048": "com.umuty.aurora2048",
    "bibo-bash": "com.umuty.bibobash",
    "bibo-dash": "com.umuty.bibodash",
    "bibo-market": "com.umuty.bibomarket",
    "bibo-tumble": "com.umuty.bibotumble",
    "card-royale": "com.umuty.cardroyale",
    "ilmek": "com.umuty.ilmek",
    "night-hunt": "com.umuty.nighthunt",
    "okey-classic": "com.umuty.okey",
    "payanda": "com.umuty.payanda",
    "sudoku-mozaik": "com.umuty.mozaiksudoku",
}

## Her oyun için: açılış beklemesi, menüden oyuna giren dokunuş, oynanış
## dokunuşları. Mağaza tarifleriyle (magaza_kare.TARIFLER) KASITLI OLARAK
## AYNI DEĞİL: burada amaç vitrin değil, "açılıyor ve oynanıyor mu".
TARIF = {
    "okey-classic":  dict(bekle=34, basla=(960, 990), oyna=[(960, 540)] * 5 + [(600, 760)]),
    "aurora-2048":   dict(bekle=36, basla=None, oyna=[]),
    "card-royale":   dict(bekle=32, basla=(540, 662), oyna=[(540, 1580)]),
    "night-hunt":    dict(bekle=34, basla=(1010, 990), oyna=[]),
    "bibo-dash":     dict(bekle=32, basla=(540, 1680), oyna=[]),
    "bibo-market":   dict(bekle=34, basla=(540, 1700), oyna=[]),
    "bibo-tumble":   dict(bekle=30, basla=(345, 905), oyna=[]),
    "bibo-bash":     dict(bekle=32, basla=(320, 640), oyna=[(959, 954), (1553, 913)]),
    # Salon → ilk varyant karosu → zorluk şeridinde "KOLAY" → tahtada bir
    # hücre seç → rakam tuşuna bas. Amaç vitrin değil: YAYIN derlemesi
    # gerçekten açılıyor ve oynanıyor mu.
    "sudoku-mozaik": dict(bekle=30, basla=(190, 400),
                          oyna=[(540, 900), (540, 1000), (72, 1585)]),
    ## ── ilmek ve payanda: TARİF YOK, BİLEREK ─────────────────────────────
    ## İkisi de `PAKET`te var (yani araç onları artık DENİYOR), ama burada
    ## tarifi yok ve `TARIF.get()` varsayılanı kullanılıyor:
    ##     bekle=32 · basla=None · oyna=[]
    ## yani yalnız "açılıyor mu, ekran boş mu, logcat temiz mi" ölçülüyor.
    ##
    ## SEBEP: bu iki oyunun bütün QA ekranları `--ilmek-ekran=` /
    ## `--payanda-ekran=` bayraklarıyla açılıyor ve o yol
    ## `OS.is_debug_build()` kapısının ARKASINDA — yayın derlemesinde
    ## ÖLÜDÜR (künyesi `games/payanda/scripts/main.gd` §BAYRAK_EKRAN).
    ## Dolayısıyla burada gerçek dokunuş koordinatı gerekiyor ve o
    ## koordinat UYDURULAMAZ: aynı dosyada payanda için görsel tabandan
    ## türetilen (417, 1349) cihazda 55 px şaşmış ve araç iki kareyi aynı
    ## çıkarmıştı (künyesi `magaza_kare.TARIFLER["payanda"]`). Koordinatlar
    ## cihazda ÖLÇÜLDÜĞÜNDE buraya yazılır; o zamana kadar bu araç bu iki
    ## oyun için "açılıyor mu" sorusunu cevaplıyor, "oynanıyor mu"
    ## sorusunu cevapladığını İDDİA ETMİYOR.
}

AAB_DIZIN = pathlib.Path("/Volumes/ZA/.umuty-dogrulama/aab")
CIKTI = pathlib.Path("/Volumes/ZA/.umuty-log/yayin")


def kabuk(*a: str, sure: int = 600) -> str:
    return subprocess.run(["adb", *a], capture_output=True, text=True,
                          timeout=sure).stdout


def tek(oyun: str) -> list[str]:
    """Bir oyunu dener; bulunan kusurların listesini döndürür."""
    kusur: list[str] = []
    paket = PAKET[oyun]
    aab = AAB_DIZIN / f"{oyun}.aab"
    if not aab.is_file():
        # okey'in AAB'si tarihsel olarak `okey.aab` adıyla üretilmişti
        alt = AAB_DIZIN / f"{oyun.split('-')[0]}.aab"
        aab = alt if alt.is_file() else aab
    if not aab.is_file():
        return [f"{oyun}: yayın AAB'si yok ({aab}) — önce --export-release"]

    CIKTI.mkdir(parents=True, exist_ok=True)
    apks = CIKTI / f"{oyun}.apks"
    ks = os.environ.get("GODOT_ANDROID_KEYSTORE_RELEASE_PATH", "")
    kp = os.environ.get("GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD", "")
    ku = os.environ.get("GODOT_ANDROID_KEYSTORE_RELEASE_USER", "")
    if not (ks and kp and ku):
        return [f"{oyun}: imza ortam değişkenleri yok — "
                f"GODOT_ANDROID_KEYSTORE_RELEASE_{{PATH,USER,PASSWORD}}"]
    apks.unlink(missing_ok=True)
    r = subprocess.run(["bundletool", "build-apks", f"--bundle={aab}",
                        f"--output={apks}", "--mode=universal",
                        f"--ks={ks}", f"--ks-key-alias={ku}",
                        f"--ks-pass=pass:{kp}", f"--key-pass=pass:{kp}"],
                       capture_output=True, text=True, timeout=900)
    if not apks.is_file():
        return [f"{oyun}: bundletool başarısız — {r.stderr.strip()[:200]}"]

    import zipfile
    with zipfile.ZipFile(apks) as z:
        z.extract("universal.apk", CIKTI / oyun)
    apk = CIKTI / oyun / "universal.apk"

    kabuk("uninstall", paket)
    kur = kabuk("install", "-r", str(apk))
    if "Success" not in kur:
        return [f"{oyun}: kurulum başarısız — {kur.strip()[:160]}"]

    # ── YAYIN DERLEMESİ Mİ, GERÇEKTEN? ────────────────────────────────────
    # Hata ayıklama APK'sini yanlışlıkla denemek, bu aracın var olma sebebini
    # ortadan kaldırır ve bunu hiçbir şey söylemez.
    bilgi = kabuk("shell", "dumpsys", "package", paket)
    if "DEBUGGABLE" in bilgi:
        kusur.append(f"{oyun}: kurulan paket DEBUGGABLE — bu YAYIN derlemesi "
                     f"DEĞİL, deneme anlamsız")

    t = TARIF.get(oyun, dict(bekle=32, basla=None, oyna=[]))
    kabuk("shell", "wm", "size", "1080x1920")
    kabuk("shell", "wm", "density", "420")
    kabuk("shell", "am", "force-stop", paket)
    kabuk("shell", "pm", "clear", paket)
    kabuk("logcat", "-c")
    etkinlik = kabuk("shell", "cmd", "package", "resolve-activity", "--brief",
                     "-c", "android.intent.category.LAUNCHER", paket).strip().splitlines()
    hedef = etkinlik[-1].strip() if etkinlik else ""
    if "/" not in hedef:
        return kusur + [f"{oyun}: başlatılacak etkinlik bulunamadı"]
    kabuk("shell", "am", "start", "-n", hedef)
    time.sleep(t["bekle"])
    _kare(oyun, "1-acilis", kusur)
    if t["basla"]:
        kabuk("shell", "input", "tap", str(t["basla"][0]), str(t["basla"][1]))
        time.sleep(12)
    for x, y in t["oyna"]:
        kabuk("shell", "input", "tap", str(x), str(y))
        time.sleep(1.2)
    time.sleep(6)
    _kare(oyun, "2-oynanis", kusur)

    # ── LOGCAT: BETİK HATASI / ÇÖKME ──────────────────────────────────────
    gunluk = kabuk("logcat", "-d")
    for damga in ("SCRIPT ERROR", "Parse Error", "FATAL EXCEPTION",
                  "Nonexistent function", "Invalid access"):
        if damga in gunluk:
            ornek = next((s for s in gunluk.splitlines() if damga in s), "")
            kusur.append(f"{oyun}: logcat'te `{damga}` — {ornek.strip()[-120:]}")
    kabuk("shell", "am", "force-stop", paket)
    kabuk("shell", "wm", "size", "reset")
    kabuk("shell", "wm", "density", "reset")
    return kusur


def _kare(oyun: str, ad: str, kusur: list) -> None:
    from magaza_kare import ayrinti_orani, ASGARI_AYRINTI
    yol = CIKTI / f"{oyun}_{ad}.png"
    r = subprocess.run(["adb", "exec-out", "screencap", "-p"], capture_output=True)
    if r.returncode != 0 or len(r.stdout) < 1000:
        kusur.append(f"{oyun}/{ad}: kare alınamadı")
        return
    yol.write_bytes(r.stdout)
    a = ayrinti_orani(yol)
    if a < ASGARI_AYRINTI:
        kusur.append(f"{oyun}/{ad}: ekran BOŞ (ayrıntı %%%.1f) — yayın "
                     f"derlemesi açılmıyor olabilir" % (a * 100))


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--oyun", default="")
    ap.add_argument("--hepsi", action="store_true")
    a = ap.parse_args()
    hedefler = sorted(PAKET) if a.hepsi else ([a.oyun] if a.oyun else [])
    if not hedefler:
        print("[yayın-deneme] --oyun <ad> ya da --hepsi gerekli.")
        return 2
    if not any("\tdevice" in c for c in kabuk("devices").splitlines()[1:]):
        print("[yayın-deneme] bağlı cihaz yok (adb devices).")
        return 1
    tum: list[str] = []
    for o in hedefler:
        print(f"[yayın-deneme] {o}", flush=True)
        k = tek(o)
        for s in k:
            print(f"  ✗ {s}")
        if not k:
            print("  ✓ açıldı, oynandı, betik hatası yok")
        tum += k
    print()
    if tum:
        print(f"[yayın-deneme] {len(tum)} kusur -> HATA")
        return 1
    print(f"[yayın-deneme] {len(hedefler)} oyun yayın derlemesinde koştu -> TAMAM")
    print("[yayın-deneme] NOT: bu araç 'çalışıyor mu' der, 'iyi mi' DEMEZ —")
    print(f"[yayın-deneme]      kareler {CIKTI} altında, BAKILMALI.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
