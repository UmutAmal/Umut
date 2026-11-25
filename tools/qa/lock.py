#!/usr/bin/env python3
"""Umuty QA — TEK KOŞU KİLİDİ.

═══════════════════════════════════════════════════════════════════════════
NEDEN VAR — İKİ KEZ SAHTE HATAYA SEBEP OLDU
═══════════════════════════════════════════════════════════════════════════

`run_tests.py` ve `visual.py` onlarca Godot süreci doğurur. İkisi (ya da aynısı
iki kez) AYNI ANDA koşarsa süreçler CPU, GPU ve dosya kilidi için yarışır ve
testler KOD KUSURU OLMADAN düşer.

2026-08-10'da tam olarak bu yaşandı ve teşhisi saatlerce geciktirdi:
  · `bibo-market/smoke_boot` çıkış **−14 (SIGALRM)** — test çökmedi, ASILDI.
    Tek başına 0.83 sn sürüyor; izole 15 koşuda 0 kez düştü.
  · `bibo-bash/smoke_boot` çıkış **1** — iki test takımı eşzamanlı koşuyordu.
    İzole 3 koşuda 3 geçti, ardından tek temiz koşuda 102/102.

Her iki vakada da ilk refleks "hangi değişiklik bunu bozdu?" diye kodu aramaktı
ve her ikisinde de yanlış olurdu. Bu kilit o refleksi gereksiz kılar: ikinci
koşu BAŞLAMAZ ve sebebini açıkça söyler.

═══════════════════════════════════════════════════════════════════════════
TASARIM
═══════════════════════════════════════════════════════════════════════════

Kilit dosyası PID taşır. Süreç ölmüşse (çökme, Ctrl-C, kill) kilit BAYAT sayılır
ve devralınır — yoksa bir kez çöken koşu aracı kalıcı olarak kilitlerdi.
`os.kill(pid, 0)` süreç canlı mı diye sorar, sinyal göndermez.

Kullanım:
    from lock import tek_kosu
    with tek_kosu("run_tests"):
        ...
"""
from __future__ import annotations

import contextlib
import os
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
KILIT = KOK / ".qa-work" / ".qa.lock"


class KosuCakismasi(RuntimeError):
    pass


def _canli(pid: int) -> bool:
    """PID'li süreç hâlâ çalışıyor mu."""
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except PermissionError:
        return True          # başka kullanıcının süreci — var demektir
    return True


@contextlib.contextmanager
def tek_kosu(ad: str):
    KILIT.parent.mkdir(parents=True, exist_ok=True)
    icerik = "%d %s\n" % (os.getpid(), ad)
    # ── ATOMİK OLUŞTURMA ──────────────────────────────────────────────────
    # 2026-11-25'te bulundu: kilit önce `exists()` ile kontrol ediliyor, sonra
    # `write_text` ile yazılıyordu. İki süreç aynı anda kontrol aşamasından
    # geçerse ikisi de yazıyor ve kilit yalnız birinin PID'ini tutuyordu —
    # yani kilit tam da engellemesi gereken yarışı engellemiyordu.
    # `O_CREAT|O_EXCL` oluşturmayı tek atomik adıma indirir: aynı anda yalnız
    # bir süreç dosyayı yaratabilir, öteki `FileExistsError` alır.
    for _deneme in range(2):
        try:
            fd = os.open(KILIT, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o644)
        except FileExistsError:
            try:
                metin = KILIT.read_text().strip()
                eski_pid, eski_ad = metin.split(None, 1)
                eski_pid = int(eski_pid)
            except Exception:
                eski_pid, eski_ad = -1, "?"
            if eski_pid > 0 and _canli(eski_pid):
                raise KosuCakismasi(
                    "BAŞKA BİR QA KOŞUSU SÜRÜYOR: %s (pid %d)\n"
                    "İkisini aynı anda koşturmak testleri KOD KUSURU OLMADAN düşürür\n"
                    "(ölçüldü: SIGALRM ve çıkış kodu 1). Bitmesini bekleyin.\n"
                    "Süreç gerçekten ölmüşse kilidi silin: rm %s"
                    % (eski_ad, eski_pid, KILIT)
                )
            # BAYAT KİLİT: süreç ölmüş — devral, kalıcı tıkanma olmasın.
            KILIT.unlink(missing_ok=True)
            continue
        else:
            with os.fdopen(fd, "w") as f:
                f.write(icerik)
            break
    else:
        raise KosuCakismasi(
            "KİLİT ALINAMADI: %s iki denemede de başkası tarafından tutuluyor.\n"
            "Kilidi elle silin: rm %s" % (KILIT, KILIT)
        )
    try:
        yield
    finally:
        # Yalnız KENDİ kilidimizi sil: bayat kilidi devralan başka bir koşunun
        # kilidini silmek iki koşunun aynı anda ilerlemesine yol açardı.
        try:
            if KILIT.exists() and KILIT.read_text().split()[0] == str(os.getpid()):
                KILIT.unlink()
        except Exception:
            pass
