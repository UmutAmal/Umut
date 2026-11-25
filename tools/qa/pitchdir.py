#!/usr/bin/env python3
"""Umuty QA — SES PERDE YÖNÜ ÖLÇERİ.

NEDEN VAR: "kazanma sesi" ile "kaybetme sesi" seçimi kulakla yapılırsa tekrar
edilemez ve savunulamaz. Oysa aradaki fark ÖLÇÜLEBİLİR: kazanma jingle'ı perdesi
YÜKSELİR, kaybetme jingle'ı ALÇALIR. Perdeyi tam çözmeye gerek yok — sıfır geçiş
oranı (zero-crossing rate) frekansla doğru orantılıdır ve saf Python'la hesaplanır.

Çıktı: ilk üçte bir ve son üçte bir ZCR'si + yön.
  yükselen  → zafer/kilometre taşı sesi
  alçalan   → kayıp/başarısızlık sesi
  düz       → nötr tıklama/onay

Kullanım: python3 tools/qa/pitchdir.py dosya.ogg ...
"""
import subprocess, sys, struct, array

def zcr(samples):
    if len(samples) < 2:
        return 0.0
    c = 0
    for i in range(1, len(samples)):
        if (samples[i - 1] < 0) != (samples[i] < 0):
            c += 1
    return c / float(len(samples))

def analyze(path):
    raw = subprocess.run(
        ["ffmpeg", "-nostdin", "-v", "error", "-i", path,
         "-f", "s16le", "-acodec", "pcm_s16le", "-ac", "1", "-ar", "22050", "-"],
        capture_output=True).stdout
    a = array.array("h")
    a.frombytes(raw[: len(raw) // 2 * 2])
    n = len(a)
    if n < 2205:                    # 0.1 sn altı: yön anlamsız
        return None
    # sessiz baş/son kırp
    thr = max(abs(x) for x in a) * 0.06 if a else 0
    lo, hi = 0, n - 1
    while lo < n and abs(a[lo]) < thr: lo += 1
    while hi > lo and abs(a[hi]) < thr: hi -= 1
    a = a[lo:hi + 1]
    n = len(a)
    if n < 2205:
        return None
    third = n // 3
    return zcr(a[:third]), zcr(a[-third:]), n / 22050.0

print(f"{'dosya':<30}{'baş ZCR':>9}{'son ZCR':>9}{'süre':>7}  yön")
for p in sys.argv[1:]:
    r = analyze(p)
    if r is None:
        continue
    a0, a1, dur = r
    ratio = (a1 + 1e-6) / (a0 + 1e-6)
    yon = "YÜKSELEN" if ratio > 1.25 else ("ALÇALAN" if ratio < 0.8 else "düz")
    print(f"{p.rsplit('/',1)[-1]:<30}{a0:>9.4f}{a1:>9.4f}{dur:>6.2f}s  {yon} ({ratio:.2f}×)")
