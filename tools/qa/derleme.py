#!/usr/bin/env python3
"""Umuty QA — DERLEME DENETİMİ (hızlı, testlerden ÖNCE).

═══════════════════════════════════════════════════════════════════════════
NEDEN VAR — BİR DERLEME HATASI TEST TAKIMINI ASTI, DÜŞÜRMEDİ
═══════════════════════════════════════════════════════════════════════════

2026-08-20: `main.gd`'ye tek satırlık bir tip çıkarımı hatası girdi
(`var x := sozluk.get(...)` → Variant, bu depoda uyarılar hata sayılıyor).
Sonuç ekranda şöyle göründü:

    SCRIPT ERROR: Nonexistent function '_count_items' in base 'Node3D'

Yani sahne AÇILDI ama BETİKSİZ açıldı; `smoke_boot` oyunun hazır olmasını
sonsuza kadar bekledi ve test takımı **zaman aşımına düşene kadar astı**.
Gerçek hata (`main.gd:223 Parse Error`) çıktının çok yukarısındaydı.

Teşhis dakikalar aldı ve ilk refleks yanlış yerde aramaktı — tam olarak
`lock.py`'nin belgelediği sınıf hata. Bu araç o refleksi gereksiz kılar:
saniyeler içinde koşar ve hatayı DOSYA:SATIR ile söyler.

KULLANIM
    python3 tools/qa/derleme.py            # tüm oyunlar
    python3 tools/qa/derleme.py bibo-market
"""
from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402

# Godot'un derleme başarısızlığında bastığı damgalar. `SCRIPT ERROR` TEK BAŞINA
# yeterli değil: çalışma-anı hataları da onu basar ve yanlış alarm üretir.
DAMGALAR = [
    r"Parse Error:",
    r"Compile Error:",
    r'Failed to load script "([^"]+)" with error "(?:Parse|Compile) error"',
]


def oyunlar() -> list[str]:
    return sorted(p.name for p in (REPO / "games").iterdir()
                  if p.is_dir() and (p / "project.godot").exists())


def denetle(oyun: str) -> tuple[bool, list[str]]:
    """Projeyi bir kare açar ve derleme hatası arar.

    ── ÇÖZÜLMEYEN HEDEF SESSİZCE "TEMİZ" DİYORDU (2026-08-31) ──────────────
    `main()` `--` ile başlamayan her argümanı bir oyun ADI sanıyor. Ama
    `derleme.py --project games/okey-classic` çağrısında geriye
    `"games/okey-classic"` kalıyor ve yol `games/games/okey-classic` oluyor.
    Godot böyle bir proje bulamıyor, hiçbir damga basmıyor ve araç
    **TEMİZ** diyordu.

    Bu oturumda tam olarak bu yaşandı: `menu_view.gd`de gerçek bir
    `Parse Error` varken `derleme.py --project games/okey-classic` "TEMİZ"
    dedi; hata ancak testi elle koşturunca çıktı. Boşa geçen bir denetim,
    olmayan denetimden kötüdür — yeşil yanar ve koruduğunu sanırsın.

    Artık hedefin `project.godot`u YOKSA açıkça hata veriyor.
    """
    kok = REPO / "games" / oyun
    if not (kok / "project.godot").is_file():
        return False, ["HEDEF YOK — %s altında project.godot bulunamadı" % kok]
    try:
        r = subprocess.run(
            ["perl", "-e", "alarm 90; exec @ARGV", "--", str(GODOT),
             "--headless", "--path", str(kok), "--quit"],
            capture_output=True, text=True, timeout=110)
    except subprocess.TimeoutExpired:
        return False, ["ZAMAN AŞIMI — proje 90 sn'de açılmadı"]
    cikti = (r.stdout or "") + (r.stderr or "")
    bulgular: list[str] = []
    for satir in cikti.splitlines():
        for d in DAMGALAR:
            if re.search(d, satir):
                bulgular.append(satir.strip())
                break
    # Hata satırının hemen ardındaki `at: ...` konumunu da topla — asıl
    # değerli bilgi orada (dosya:satır).
    if bulgular:
        satirlar = cikti.splitlines()
        for i, satir in enumerate(satirlar):
            if any(re.search(d, satir) for d in DAMGALAR):
                for j in range(i + 1, min(i + 3, len(satirlar))):
                    if "at:" in satirlar[j]:
                        bulgular.append("      " + satirlar[j].strip())
                        break
    # Yinelenenleri at, sırayı koru.
    gorulen = set()
    temiz = []
    for b in bulgular:
        if b not in gorulen:
            gorulen.add(b)
            temiz.append(b)
    return not temiz, temiz


def main() -> int:
    hedefler = [a for a in sys.argv[1:] if not a.startswith("--")] or oyunlar()
    kotu = 0
    for oyun in hedefler:
        ok, bulgular = denetle(oyun)
        if ok:
            print("[derleme] %-14s TEMİZ" % oyun)
        else:
            kotu += 1
            print("[derleme] %-14s ✗ DERLENMİYOR" % oyun)
            for b in bulgular[:6]:
                print("   %s" % b)
    print()
    if kotu:
        print("[derleme] %d oyun derlenmiyor -> HATA" % kotu)
        print("[derleme] NOT: derleme hatası testleri DÜŞÜRMEZ, ASAR —")
        print("[derleme]      sahne betiksiz açılır ve test bekler. Önce burayı düzelt.")
        return 1
    print("[derleme] hepsi derleniyor -> TEMİZ")
    return 0


if __name__ == "__main__":
    sys.exit(main())
