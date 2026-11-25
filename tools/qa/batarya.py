#!/usr/bin/env python3
"""UMUTY KAPI BATARYASI — tek komutla koşan statik kapılar.

NEDEN VAR
=========
2026-10-31'de ölçüldü: `tools/qa/` altında **59 python aracı** var.
`docs/qa/README.md` 16'sını anıyor, `release_gate.py` 25'ini çağırıyor ve
**24'ü hiçbirinde yok** — yani yazıldılar ve bir daha koşmadılar. Depoda
**CI yok, Makefile yok**; her kapı elle hatırlanmak zorunda. Hatırlanmayan
kapı, olmayan kapıdır.

Örnek bedeli: `olu_varlik.py` bibo-dash'te 599 ölü dosya / 73 MB raporluyor
ve `docs/BUTUNLUK_OLCUMU.md` aynı anda "0 ölü varlık" diyor — çünkü araç
hiçbir koşucuya bağlı olmadığı için 22 Ekim'den beri hiç koşmadı.

ÇIRÇIR ≠ HEDEF — BU AYRIM BU ARACIN VAR OLMA SEBEBİ
===================================================
Hafızadaki kural: *kırmızı bir kapı, kapı değildir.* Bu depoda bazı kapılar
BUGÜN kırmızı ve yakında yeşil olmayacak (`tema.py` 763 override, hedef ~0).
Hepsini tek sütunda "FAIL" göstermek bataryayı okunmaz ve işe yaramaz yapar;
iki hafta sonra kimse bakmaz.

Bu yüzden kapılar iki sınıfta koşar:

  ÇIRÇIR  — ölçülen en iyi değeri saklar, yalnız GERİLEMEDE kırmızı yanar.
            Bunlar BUGÜN yeşil olmalı. Biri kırmızıysa bir şey bozulmuştur.
  HEDEF   — mutlak bir hedefe bakar ve bugün uzak olabilir. Kırmızılığı bir
            BOZULMA değil, bir İŞ KALEMİdir. Sayısı raporlanır, batarya
            bundan dolayı başarısız SAYILMAZ.

Batarya yalnız ÇIRÇIR sınıfı kırmızıysa 1 döndürür. Hedef sınıfı için
sayıyı basar ve "açık iş" der.

MOTOR ARAÇLARI BURADA KOŞMAZ
============================
26 araç Godot başlatıyor, 5'i cihaz/emülatör istiyor. Bu depoda **eş zamanlı
Godot koşumu kararsız** (`.qa-work/.qa.lock` o yüzden var). Batarya onları
LİSTELER ama çağırmaz; `--motor` verilirse TEK TEK, sırayla çağırır.

⚠ `python3 -I` BU ARAÇLARI KIRIYOR
==================================
Yalıtılmış kip (`-I`) kullanıcı `site-packages`'ını görmez ve **numpy** orada:

    python3 -I -c "import numpy"   → ModuleNotFoundError
    python3    -c "import numpy"   → 2.0.2

Etkilenen dört araç: `audio.py` · `ses_olcum.py` · `standards.py` ·
`visual.py` (+ onları içe aktaran `muzik_dongusu.py`). Bu bataryanın ilk
sürümü `-I` ile koşuyordu ve `muzik_dongusu.py` "ModuleNotFoundError" diye
KIRMIZI yanıyordu — araçta kusur yok, koşturma kipinde vardı. Yalıtılmış kip
GÜVENİLMEYEN dizinler için doğru; `tools/qa/` deponun kendi kodu, o yüzden
burada düz `python3` kullanılır.

KULLANIM
========
    python3 tools/qa/batarya.py              # statik kapılar
    python3 tools/qa/batarya.py --motor      # + motor araçları (sırayla, yavaş)
    python3 tools/qa/batarya.py --liste      # ne koşacağını yaz, koşma
"""
from __future__ import annotations

import pathlib
import subprocess
import sys
import time

KOK = pathlib.Path(__file__).resolve().parents[2]
PY = sys.executable or "python3"

## (ad, komut, sınıf, not)
## sınıf: "circir" → bugün yeşil olmalı · "hedef" → kırmızılığı iş kalemidir
STATIK: list[tuple[str, list[str], str, str]] = [
    ("kaynak bağlılığı", ["tools/qa/kaynak_baglilik.py"], "circir",
     "karar dosyalarının çağrılma oranı; circir docs/qa/baselines/_kaynak_baglilik.json"),
    ("palet kabuğu", ["tools/qa/palet.py", "--kapi"], "circir",
     "oyun başına kabuk renk kümesi; circir _palet_kabuk.json"),
    ("kontrast (WCAG AA)", ["tools/qa/kontrast.py"], "circir",
     "palet rollerinde yazı/zemin kontrast oranı; 4.5:1 normal, 3:1 büyük metin"),
    ("hareket eğrisi", ["tools/qa/hareket_egrisi.py"], "circir",
     "eğrisiz (doğrusal) tween sayısı; circir _hareket_egrisi.json"),
    ("ölü kayıt anahtarı", ["tools/qa/olu_anahtar.py"], "hedef",
     "okunan ama yazılmayan anahtar; arkasındaki içerik oyuncuya ulaşmıyor"),
    ("ölü üye", ["tools/qa/olu_deger.py"], "hedef",
     "yazılan ama okunmayan üye; yanlış pozitif beklenir, İNCELEME listesi"),
    ("ölü varlık", ["tools/qa/olu_varlik.py"], "hedef",
     "pakete giren ama kullanılmayan dosya; --tasi ile taşınır, SİLİNMEZ"),
    ("tema override", ["tools/qa/tema.py", "--kapi"], "hedef",
     "add_theme_*_override sayısı; hedef oyun başına ≤8"),
    ("türkçe metin", ["tools/qa/turkish.py"], "hedef",
     "çevrilmemiş/yanlış terim; iki mekanizma (ui.csv + loc.gd) birden taranır"),
    ("ses-anlam eşlemesi", ["tools/qa/ses_anlam.py"], "circir",
     "birleşen şey neyse o sesi çıkarsın"),
    ("müzik döngüsü", ["tools/qa/muzik_dongusu.py"], "hedef",
     "çok kısa döngü ve sarmada sessizliğe soluma"),
    ("içerik sayacı", ["tools/qa/icerik.py"], "circir",
     "8× genişleme hedefi; 'kaç tane' der, 'iyi mi' DEMEZ"),
    ("biçim belirteçleri", ["tools/qa/bicim.py"], "circir",
     "çeviri dizelerindeki %s/%d tutarlılığı"),
    # 2026-11-08: ölçü ve kenar yoğunluğu yeşilken 14 mağaza setinin 8'inde
    # birbirinin aynısı kareler vardı — night-hunt'ta üç kare aynı ölüm
    # paneliydi. Kapı ucuz (yalnız PNG okur) ve pahalı kusuru yakalıyor.
    ("mağaza karesi aynılığı", ["tools/qa/kare_benzerlik.py"], "hedef",
     "bir sette iki kare aynıysa tarifin o adımı iş yapmıyor"),
    # 2026-11-08: `bicim.py` diller arası tutarlılığa bakıyor ama çağrının kaç
    # argüman geçtiğine bakmıyordu. Uyuşmazlıkta GDScript dizeyi HAM basar ve
    # oyuncu ekranda `%d` görür — bu hâl bir görsel referansa kaydedildi ve
    # kapı "73/73 PASS" dedi.
    ("biçim ↔ çağrı argümanı", ["tools/qa/bicim_cagri.py"], "circir",
     "çeviri belirteci sayısı çağrının argüman sayısıyla eşleşmeli"),
]

## Bunlar Godot ya da cihaz istiyor — batarya onları TEK TEK koşar (--motor).
## Sıra ucuzdan pahalıya: erken kırmızı, pahalı koşumu boşa harcamasın.
MOTOR: list[tuple[str, list[str]]] = [
    ("derleme", ["tools/qa/derleme.py"]),
    ("eksik anahtar", ["tools/qa/anahtar.py"]),
    ("testler", ["tools/qa/run_tests.py"]),
    ("görsel regresyon", ["tools/qa/visual.py"]),
    ("yayın kapısı", ["tools/qa/release_gate.py"]),
]


def kos(komut: list[str], sure_siniri: int = 900) -> tuple[int, str]:
    """Aracı koş, (çıkış kodu, son satırlar) döndür. macOS'ta `timeout` yok."""
    try:
        # `-I` DEĞİL: yalıtılmış kip numpy'yi göremiyor (künyedeki uyarı).
        p = subprocess.run([PY, *komut], cwd=KOK, capture_output=True,
                           text=True, timeout=sure_siniri)
    except subprocess.TimeoutExpired:
        return 124, f"ZAMAN AŞIMI ({sure_siniri}s)"
    except OSError as e:
        return 125, f"ÇALIŞTIRILAMADI: {e}"
    ciktilar = (p.stdout or "") + (p.stderr or "")
    satirlar = [s for s in ciktilar.splitlines() if s.strip()]
    return p.returncode, satirlar[-1] if satirlar else "(çıktı yok)"


def main() -> int:
    yalniz_liste = "--liste" in sys.argv
    motor_da = "--motor" in sys.argv

    print("=" * 78)
    print("UMUTY KAPI BATARYASI")
    print("=" * 78)
    print(f"statik kapı: {len(STATIK)}  ·  motor aracı: {len(MOTOR)}"
          f"{'  (koşulacak)' if motor_da else '  (koşulmayacak — --motor ver)'}")
    print("ÇIRÇIR kırmızıysa BİR ŞEY BOZULDU · HEDEF kırmızıysa AÇIK İŞ\n")

    if yalniz_liste:
        for ad, komut, sinif, nt in STATIK:
            print(f"  [{sinif:6}] {ad:<22} {' '.join(komut)}")
            print(f"            {nt}")
        print("\n  motor araçları (--motor ile, SIRAYLA):")
        for ad, komut in MOTOR:
            print(f"  [motor ] {ad:<22} {' '.join(komut)}")
        return 0

    circir_kirmizi: list[str] = []
    hedef_kirmizi: list[str] = []
    print(f"{'kapı':<24}{'sınıf':<9}{'kod':<6}{'süre':<8}son satır")
    print("-" * 78)
    for ad, komut, sinif, _nt in STATIK:
        t0 = time.monotonic()
        kod, son = kos(komut)
        gecen = time.monotonic() - t0
        isaret = "✓" if kod == 0 else "✗"
        if kod != 0:
            (circir_kirmizi if sinif == "circir" else hedef_kirmizi).append(ad)
        print(f"{ad:<24}{sinif:<9}{isaret} {kod:<3} {gecen:5.1f}s  {son[:120]}")

    if motor_da:
        print("\n" + "-" * 78)
        print("MOTOR ARAÇLARI — tek tek, sırayla (eş zamanlı Godot kararsız)")
        print("-" * 78)
        for ad, komut in MOTOR:
            t0 = time.monotonic()
            kod, son = kos(komut, sure_siniri=3600)
            gecen = time.monotonic() - t0
            isaret = "✓" if kod == 0 else "✗"
            if kod != 0:
                circir_kirmizi.append(f"{ad} (motor)")
            print(f"{ad:<24}{'motor':<9}{isaret} {kod:<3} {gecen:5.1f}s  {son[:120]}")

    print("\n" + "=" * 78)
    if hedef_kirmizi:
        print(f"AÇIK İŞ ({len(hedef_kirmizi)}): " + " · ".join(hedef_kirmizi))
        print("  → bunlar BOZULMA değil, hedeften uzaklık. İş kalemi olarak izlenir.")
    if circir_kirmizi:
        print(f"⛔ GERİLEME ({len(circir_kirmizi)}): " + " · ".join(circir_kirmizi))
        print("  → bir şey BOZULDU. Önce bunu onar.")
        return 1
    print("✓ gerileme yok — çırçırlı kapıların hepsi yeşil")
    return 0


if __name__ == "__main__":
    sys.exit(main())
