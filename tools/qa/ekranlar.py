#!/usr/bin/env python3
"""OYUNUN KENDİ `qa_ekran()` KANCASINDAN EKRAN LİSTESİ.

NEDEN ELLE TUTULAN SÖZLÜK DEĞİL: bu depoda kapı kapsamı elle tutulan
sözlüklerde duruyordu ve her yeni oyun/ekran sessizce kapsam dışında kaldı
(`i18n.py` TARGETS üç kez, `run_tests.py` PROJECTS iki kez, `tasma.py`
OYUNLAR bir kez). Listede olmayan ekran için "ölçülmedi" ile "temiz" aynı
görünür.

Tek doğru kaynak oyunun KENDİSİ: `qa_ekran(ad)` hangi adları tanıyorsa
ekran listesi odur. Yeni ekran eklendiğinde kapı KENDİLİĞİNDEN büyür.

⚠ `visual.py` TARGETS'ı bunun yerine geçmez: ölçüldü (2026-11-20), orada
olmayan ekranlar var — payanda `kule_tam`/`oyun`, sudoku-mozaik
`ilk`/`rekor`/`seri`/`yildiz`. Yani o liste de eksik.
"""
from __future__ import annotations

import re
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent


## ⚠ BİR OYUNDA BİRDEN ÇOK KANCA OLABİLİR — İLKİNİ ALMAK ÖTEKİNİ GİZLER.
## İlk sürüm `return` ile İLK eşleşen dosyada duruyordu. card-royale'de
## kanca `scripts/systems/royale_shell.gd` içinde (ayarlar · künye); hub'a
## ikinci bir kanca eklendiği anda sıralamada ÖNE geçecek
## (`scripts/hub/...` < `scripts/systems/...`) ve kabuk ekranları listeden
## sessizce DÜŞECEKTİ. Kapı büyürken küçülmesi tam da bu aracın kapatmak
## için yazıldığı körlük. Artık TÜM kancalar birleştiriliyor.
def _kaynaklar(oyun: str) -> list[tuple[Path, str]]:
    kok = KOK / "games" / oyun
    out: list[tuple[Path, str]] = []
    for p in sorted(kok.rglob("*.gd")):
        if "/.godot/" in str(p) or "/addons/" in str(p):
            continue
        try:
            s = p.read_text(encoding="utf-8")
        except Exception:
            continue
        if "func qa_ekran" in s:
            out.append((p, s))
    return out


def ekranlar(oyun: str) -> list[str]:
    """`qa_ekran()` içindeki `match` dallarının adları (kaynak sırasıyla).

    Oyunun BÜTÜN kancaları birleştirilir (bkz. `_kaynaklar` künyesi).
    """
    adlar: list[str] = []

    def ekle(ad: str) -> None:
        if ad not in adlar:
            adlar.append(ad)

    for _yol, s in _kaynaklar(oyun):
        _bir_kanca(s, ekle)
    return adlar


def _bir_kanca(s: str, ekle) -> None:
    i = s.index("func qa_ekran")
    j = s.find("\nfunc ", i + 5)
    govde = s[i:j if j > 0 else len(s)]

    # (a) `match ad:` dalları — `"ad":` ya da `"ad", "ad2":`, satır sonunda.
    #     Satır sonu şartı ÖNEMLİ: `_bitis_ac({"yildiz": 3})` gibi SÖZLÜK
    #     anahtarlarını ekran sanmayı önlüyor (ölçüldü: gevşek desen
    #     sudoku-mozaik'te dört sahte ekran üretti).
    for dal in re.findall(r'^\t+((?:"[a-z0-9_]+"\s*,\s*)*"[a-z0-9_]+")\s*:\s*$',
                          govde, re.M):
        for ad in re.findall(r'"([a-z0-9_]+)"', dal):
            ekle(ad)
    # (b) `if ad == "x"` / `if ad != "x"` — card-royale `match` kullanmıyor.
    for ad in re.findall(r'\bad\s*[!=]=\s*"([a-z0-9_]+)"', govde):
        ekle(ad)


if __name__ == "__main__":
    import sys
    hedef = sys.argv[1:] or [p.name for p in sorted((KOK / "games").iterdir())
                             if (p / "project.godot").exists()]
    for oyun in hedef:
        e = ekranlar(oyun)
        print("%-15s %2d  %s" % (oyun, len(e), ", ".join(e) or "— yok —"))
