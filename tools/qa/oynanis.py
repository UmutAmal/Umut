#!/usr/bin/env python3
"""Umuty — İLK 60 SANİYE OYNANIŞ: menüden sonra ne oluyor, GÖZLE bak.

NEDEN VAR
─────────
Depodaki "ilk 30 saniye" denetimi MENÜDE duruyordu: "tek bir belirgin birincil
eylem var mı?" Sekiz oyunun sekizinde de vardı ve denetim orada bitti. Ama
oyuncunun kalıp kalmayacağını belirleyen yer menü değil, **OYNA'ya bastıktan
sonraki ilk dakika**. O dakikaya bugüne kadar yalnız night-hunt'ta bakıldı
(§74) ve bakılır bakılmaz ciddi bir kusur çıktı: oyuncu ne yapacağını
bilmediği için sıfır atışla ölüyordu.

Bu araç o dakikayı yakalar: oyunu temiz kurulumla açar, birincil düğmeye
basar ve iki saniyede bir kare alıp KONTAKT SAYFASI üretir. Sayfaya bakmak
otomatik bir ölçütün göremeyeceği şeyi gösterir — "burada ne oluyor,
anlaşılıyor mu, güzel mi?"

ÖLÇÜM DİSİPLİNİ (bu depoda pahalıya mal olan iki kusur)
───────────────────────────────────────────────────────
1. `monkey` Android 16 imajında sessizce ölüyor; başlatma `am start` +
   `cmd package resolve-activity` ile yapılır.
2. Kare almadan önce oyunun GERÇEKTEN ön planda olduğu doğrulanır
   (`mCurrentFocus`). Bir kez başka oyunun ekranı kaydedilip "TAMAM" dendi.

KULLANIM
────────
    python3 tools/qa/oynanis.py --oyun bibo-dash --dokun 540,2180
    python3 tools/qa/oynanis.py --oyun aurora-2048          # dokunuşsuz
    python3 tools/qa/oynanis.py --oyun okey-classic --dokun 960,990 --bekle 34

Kareler `/Volumes/ZA/.umuty-qa/oynanis/<oyun>/` altına, kontakt sayfası
`<oyun>-sayfa.png` olarak yazılır.
"""
from __future__ import annotations

import argparse
import pathlib
import subprocess
import sys
import time

KOK = pathlib.Path(__file__).resolve().parents[2]
CIKTI = pathlib.Path("/Volumes/ZA/.umuty-qa/oynanis")

## ⚠ ALFABETİK — `--oyun` seçenekleri bu sözlükten geliyor
## (`choices=sorted(PAKET)`), yani BURADA OLMAYAN OYUN HİÇ DENENEMEZ:
## araç "o oyun temiz" demez, oyunun adını tanımaz. Paket adları
## uydurulmuyor, `games/<oyun>/export_presets.cfg` → `package/unique_name`
## satırından okunuyor.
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


def kabuk(*args: str) -> str:
    return subprocess.run(["adb", *args], capture_output=True, text=True).stdout


def kare_al(yol: pathlib.Path) -> bool:
    ham = subprocess.run(["adb", "exec-out", "screencap", "-p"], capture_output=True)
    if ham.returncode != 0 or len(ham.stdout) < 1000:
        return False
    yol.write_bytes(ham.stdout)
    return True


def kos(oyun: str, dokun: tuple[int, int] | None, bekle: float,
        adet: int, ara: float, temiz: bool) -> int:
    paket = PAKET[oyun]
    dizin = CIKTI / oyun
    dizin.mkdir(parents=True, exist_ok=True)
    for eski in dizin.glob("*.png"):
        eski.unlink()

    kabuk("shell", "am", "force-stop", paket)
    if temiz:
        # TEMİZ KURULUM: ilk kez açan oyuncunun gördüğü şey ölçülüyor.
        # Kayıt duruyorsa öğretici çıkmaz ve denetim asıl sorusunu kaçırır.
        kabuk("shell", "pm", "clear", paket)
    satir = kabuk("shell", "cmd", "package", "resolve-activity", "--brief",
                  "-c", "android.intent.category.LAUNCHER", paket).strip().splitlines()
    hedef = satir[-1].strip() if satir else ""
    if "/" not in hedef:
        print(f"  ✗ {oyun} — başlatılacak etkinlik bulunamadı")
        return 1
    kabuk("shell", "am", "start", "-n", hedef)
    time.sleep(bekle)

    if "ImmersiveModeConfirmation" in kabuk("shell", "dumpsys", "window"):
        kabuk("shell", "input", "tap", "925", "600")
        time.sleep(3)
    odak = kabuk("shell", "dumpsys", "window")
    if paket not in odak.split("mCurrentFocus")[-1][:200]:
        print(f"  ✗ {oyun} — ön planda değil ({bekle} sn sonra); kare alınmadı")
        return 1

    # ── İSTENEN KARE SAYISI DEĞİL, YAZILAN KARE SAYISI BASILIR ───────────
    #
    # BULUNDU (2026-10-12, DOĞRULANDI): `kare_al()` başarı/başarısızlık
    # döndürüyor ama iki çağrı yerinde de SONUÇ ATILIYORDU; başarı satırı
    # `adet + 1` yazıyordu — yani İSTENEN sayıyı. `screencap` her seferinde
    # boş dönse (cihaz düşmesi, izin, <1000 bayt) tek PNG yazılmaz ve araç
    # yine "✓ oyun — 31 kare" derdi.
    yazilan = 1 if kare_al(dizin / "00-menu.png") else 0
    if dokun is not None:
        kabuk("shell", "input", "tap", str(dokun[0]), str(dokun[1]))
    for i in range(1, adet + 1):
        time.sleep(ara)
        if kare_al(dizin / f"{i:02d}.png"):
            yazilan += 1
    kabuk("shell", "am", "force-stop", paket)
    istenen = adet + 1
    if yazilan == 0:
        print(f"  ✗ {oyun} — HİÇ KARE YAZILMADI ({istenen} istendi); "
              f"bu bir sonuç değil, ölçümün yapılmadığının itirafıdır")
        return 1
    if yazilan < istenen:
        print(f"  ⚠ {oyun} — {yazilan}/{istenen} kare yazıldı "
              f"({istenen - yazilan} kare ALINAMADI) -> {dizin}")
    else:
        print(f"  ✓ {oyun} — {yazilan} kare -> {dizin}")
    return 0


def sayfala(oyun: str, sutun: int = 6) -> None:
    dizin = CIKTI / oyun
    kareler = sorted(dizin.glob("*.png"))
    if not kareler:
        return
    hedef = CIKTI / f"{oyun}-sayfa.png"
    satirlar = []
    for i in range(0, len(kareler), sutun):
        grup = [str(k) for k in kareler[i:i + sutun]]
        ara = dizin / f"_satir{i}.png"
        subprocess.run(["magick", *grup, "-resize", "x300", "-background", "#111",
                        "+append", str(ara)], capture_output=True)
        satirlar.append(str(ara))
    r = subprocess.run(["magick", *satirlar, "-background", "#111",
                        "-gravity", "west", "-append", str(hedef)],
                       capture_output=True)
    for s in satirlar:
        pathlib.Path(s).unlink(missing_ok=True)
    # ── DOSYA GERÇEKTEN OLUŞTU MU ────────────────────────────────────────
    # BULUNDU (2026-10-12, DOĞRULANDI): iki `magick` çağrısının da dönüş
    # kodu atılıyor, sonra dosya yolu KOŞULSUZ basılıyordu. ImageMagick
    # kurulu değilse ya da hata verirse hiçbir dosya oluşmaz, araç yine
    # "kontakt sayfası: <yol>" derdi — var olmayan bir dosyayı gösteren
    # bir rapor.
    if r.returncode != 0 or not hedef.is_file():
        hata = (r.stderr or b"").decode("utf-8", "replace").strip()[:160]
        print(f"  ✗ kontakt sayfası ÜRETİLEMEDİ ({hata or 'magick yok'})")
        return
    print(f"  · kontakt sayfası: {hedef}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--oyun", required=True, choices=sorted(PAKET))
    ap.add_argument("--dokun", default="", help="x,y — birincil düğme (boşsa dokunulmaz)")
    ap.add_argument("--bekle", type=float, default=32.0, help="menü gelene kadar")
    ap.add_argument("--adet", type=int, default=30)
    ap.add_argument("--ara", type=float, default=2.0)
    ap.add_argument("--kirli", action="store_true", help="kaydı silme")
    a = ap.parse_args()
    d = None
    if a.dokun:
        x, y = a.dokun.split(",")
        d = (int(x), int(y))
    sonuc = kos(a.oyun, d, a.bekle, a.adet, a.ara, not a.kirli)
    sayfala(a.oyun)
    return sonuc


if __name__ == "__main__":
    sys.exit(main())
