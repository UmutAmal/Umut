#!/usr/bin/env python3
"""ADB HEDEF CİHAZ SEÇİCİ — iki cihaz listelendiğinde araçlar düşmesin.

NEDEN VAR
─────────
`adb`, listede BİRDEN ÇOK cihaz varsa hedef belirtilmeden çalışmayı
REDDEDİYOR — ve bunu, cihazlardan biri `offline` olsa bile yapıyor.
Ölçüldü (2026-11-20):

    $ adb devices
    emulator-5554   offline     ← bir gündür `UE` durumunda kilitli ölü süreç
    emulator-5556   device      ← çalışan emülatör
    $ adb shell getprop ro.product.model
    adb: more than one device/emulator

Yani tek bir takılı emülatör bütün cihaz hattını (oyna.py, magaza_kare.py)
kullanılamaz hâle getiriyor. Hata mesajı da yanıltıcı: "birden çok cihaz"
diyor, oysa KULLANILABİLİR olan tek.

NE YAPIYOR
──────────
`adb devices` çıktısını okuyup durumu **`device`** olan cihazları seçiyor:
  · tam bir tane varsa onun seri numarasını döndürüyor,
  · hiç yoksa ya da birden çoksa GÜRÜLTÜLÜ hata veriyor.

⚠ `ANDROID_SERIAL` ORTAM DEĞİŞKENİ ÖNCELİKLİDİR. adb onu kendisi okur;
kullanıcı açıkça bir hedef verdiyse araç ona karışmaz.

⚠ SESSİZCE İLK CİHAZI SEÇMİYOR. İki cihaz da çevrimiçiyse hangisinde
ölçüm yapıldığı bir KARAR'dır ve araç onu kullanıcıya bırakır — yanlış
cihazda alınan bir mağaza karesi, alınmamış kareden beterdir.
"""
from __future__ import annotations

import os
import subprocess
from pathlib import Path

ADB = Path.home() / "Library/Android/sdk/platform-tools/adb"


def cevrimici() -> list[str]:
    """Durumu `device` olan seri numaraları."""
    try:
        r = subprocess.run([str(ADB), "devices"], capture_output=True,
                           text=True, timeout=30)
    except Exception:
        return []
    out = []
    for satir in r.stdout.splitlines()[1:]:
        p = satir.split()
        if len(p) >= 2 and p[1] == "device":
            out.append(p[0])
    return out


def sec() -> str:
    """Hedef seri numarası; seçilemezse boş dize ve ekrana sebep."""
    elle = os.environ.get("ANDROID_SERIAL", "").strip()
    if elle:
        return elle
    c = cevrimici()
    if len(c) == 1:
        return c[0]
    if not c:
        print("[cihaz] çevrimiçi cihaz YOK. `adb devices` ile bak; "
              "emülatör `offline` görünüyorsa süreç ölü olabilir "
              "(ps -o stat → `UE` ise SIGKILL bile düşmez).")
        return ""
    print("[cihaz] %d cihaz çevrimiçi: %s\n"
          "        Hangisinde ölçüleceği bir KARAR — "
          "`ANDROID_SERIAL=<seri>` ile açıkça seç." % (len(c), " · ".join(c)))
    return ""


def onek() -> list[str]:
    """adb komutunun başına eklenecek `-s <seri>` (gerekiyorsa)."""
    s = sec()
    return ["-s", s] if s else []


if __name__ == "__main__":
    c = cevrimici()
    print("çevrimiçi: %s" % (" · ".join(c) if c else "yok"))
    s = sec()
    print("seçilen  : %s" % (s or "(seçilemedi)"))
