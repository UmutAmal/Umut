#!/usr/bin/env python3
"""VAR OLMAYAN KAYNAK YOLU — kodun gösterdiği dosya diskte yoksa.

NEDEN VAR — ÜRETİLMİŞ KUSUR (bulundu 2026-11-22)
================================================
`games/bibo-market/scripts/main.gd` zincir tepesi ödülünün tabanını
şöyle seçiyordu:

    const ZAFER_TABAN := {
        0: "res://assets/models/food/plate-dinner.glb",
        3: "res://assets/models/food/bowl.glb",
        ...
    }
    if ResourceLoader.exists(taban_yol):
        kok.add_child(_fit_model(taban_yol, ...))

**Yedi yolun yedisi de yanlış dizindeydi** — modeller `food/` altında
değil `food2/` altında. `ResourceLoader.exists()` false dönüyor, `if`
bloğu atlanıyor ve ödülün TABANI (tabak · kâse · kesme tahtası · tava)
hiçbir zincirde çizilmiyordu. Dosyanın kendi künyesi tasarımı
"bir taban üstüne alt kademeleri diz" diye anlatıyor; yarısı sessizce
yok sayılıyordu.

Hata yok, uyarı yok: `exists()` koruması tam olarak çökmeyi önlemek için
var ve işini yapıyor — ama onun arkasındaki içerik oyuncuya HİÇ ulaşmıyor.
Bu, deponun en pahalı kusur sınıfının (`umuty-sessiz-yol-kusurlari`)
varlık katmanındaki hâli.

TERSİ ZATEN ÖLÇÜLÜYOR: `tools/qa/olu_varlik.py` "diskte var, kod
kullanmıyor" yönüne bakıyor. Bu araç ÖTEKİ yönü ölçer: "kod gösteriyor,
diskte yok".

⚠ BİÇİM DİZGİSİYLE KURULAN YOL DENETLENEMEZ — VE BU RAPORDA GÖRÜNÜR.
`"res://assets/models/interior/%s.glb" % ad` gibi yollar çalışma anında
kuruluyor; hangi dosyaya gittiği statik olarak bilinemez. Sessizce
atlamak "ölçülmedi" ile "temiz"i aynı sessizliğe sokardı
(`umuty-kapsam-sozlugu`), bu yüzden sayısı her koşuda yazılır.

Kullanım:
    python3 tools/qa/yol.py                 # on bir oyun
    python3 tools/qa/yol.py bibo-market     # tek oyun
    python3 tools/qa/yol.py --kendini-sina  # ölçümün kendi sınavı
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
OYUN_KOK = KOK / "games"

## Yalnız VARLIK uzantıları. `.gd`/`.tscn` yolları sahne ağacından da
## gelebiliyor ve ayrı bir sınıf; bu araç dosya varlığına bakar.
UZANTI = (".glb", ".gltf", ".obj", ".png", ".jpg", ".jpeg", ".svg", ".webp",
          ".ogg", ".wav", ".mp3", ".ttf", ".otf", ".tres", ".res", ".json",
          ".csv", ".txt", ".shader", ".gdshader")

_YOL = re.compile(r'"(res://[^"\n]+)"')
_BICIM = re.compile(r"%[sdfx]|\{[^}]*\}|\" *\+|\+ *\"")
## VARLIK DENETİMİYLE KORUNAN YOL — 2026-11-25'te eklendi.
## `if FileAccess.file_exists(csv):` / `if ResourceLoader.exists(yol):` gibi
## bir koruma, yolun YOKLUĞUNU beklenen bir durum yapar ve kod yedeğe düşer.
## Bu satırlar "sessiz kusur" değildir; ama sessizce atlanmaları da yanlış
## olurdu — sayıları ayrı sütunda yazılır.
_KORUMA = re.compile(
    r"(FileAccess\.file_exists|ResourceLoader\.exists|DirAccess\.dir_exists"
    r"(_absolute)?)\s*\(")


def _temizle(s: str) -> str:
    """Yorum satırlarını atar — örnek kod sahte bulgu üretmesin."""
    out = []
    for satir in s.splitlines():
        kesim = None
        tek = cift = False
        for i, c in enumerate(satir):
            if c == '"' and not tek:
                cift = not cift
            elif c == "'" and not cift:
                tek = not tek
            elif c == "#" and not tek and not cift:
                kesim = i
                break
        out.append(satir if kesim is None else satir[:kesim])
    return "\n".join(out)


def tara(oyun_kok: Path) -> tuple[list[tuple[str, int, str]], int, int, int]:
    """(bulgular, denetlenen, biçimli, korunan)."""
    bulgu: list[tuple[str, int, str]] = []
    denetlenen = 0
    bicimli = 0
    korunan = 0
    for p in sorted(oyun_kok.rglob("*.gd")):
        if "/.godot/" in str(p):
            continue
        try:
            ham = p.read_text(encoding="utf-8")
        except Exception:
            continue
        satirlar = _temizle(ham).splitlines()
        for satir_no, satir in enumerate(satirlar, 1):
            for m in _YOL.finditer(satir):
                yol = m.group(1)
                if not yol.lower().endswith(UZANTI):
                    continue
                if _BICIM.search(yol):
                    bicimli += 1
                    continue
                # Aynı satırda, hemen önceki ya da hemen sonraki satırda varlık
                # denetimi varsa yol bilerek yoklama tabidir: kod yedeğe düşer,
                # kusur değildir. (`var csv := "..."` + `if FileAccess.file_exists(csv):`)
                onceki = satirlar[satir_no - 2] if satir_no >= 2 else ""
                sonraki = satirlar[satir_no] if satir_no < len(satirlar) else ""
                if (_KORUMA.search(satir) or _KORUMA.search(onceki)
                        or _KORUMA.search(sonraki)):
                    korunan += 1
                    continue
                denetlenen += 1
                hedef = oyun_kok / yol[len("res://"):]
                if not hedef.exists():
                    bulgu.append((str(p.relative_to(oyun_kok)), satir_no, yol))
    return bulgu, denetlenen, bicimli, korunan


# ── ÖLÇÜMÜN KENDİ SINAVI ───────────────────────────────────────────────────
## ⚠ TEK YÖNLÜ GEÇEN ÖLÇÜM YARGI DEĞİLDİR (`umuty-karsit-test-kapisi`).
def kendini_sina() -> int:
    import shutil
    import tempfile

    kum = Path(tempfile.mkdtemp(prefix="umuty-yol-sina-"))
    hata: list[str] = []
    try:
        kok = kum / "oyun"
        (kok / "assets/models").mkdir(parents=True)
        (kok / "scripts").mkdir()
        (kok / "assets/models/var.glb").write_bytes(b"x")

        # (1) VAR OLAN YOL → bulgu yok.
        (kok / "scripts/a.gd").write_text(
            'const A := "res://assets/models/var.glb"\n', encoding="utf-8")
        b, d, f, _k = tara(kok)
        if b or d != 1 or f != 0:
            hata.append("var olan yol: bulgu=%s denetlenen=%d biçimli=%d"
                        " (beklenen 0/1/0)" % (b, d, f))

        # (2) OLMAYAN YOL → RET.
        (kok / "scripts/a.gd").write_text(
            'const A := "res://assets/models/yok.glb"\n', encoding="utf-8")
        b, _, _, _k = tara(kok)
        if [x[2] for x in b] != ["res://assets/models/yok.glb"]:
            hata.append("olmayan yol yakalanmadı: %s" % (b,))

        # (3) BİÇİM DİZGİSİ → denetlenmez ama SAYILIR.
        (kok / "scripts/a.gd").write_text(
            'var A := "res://assets/models/%s.glb" % ad\n', encoding="utf-8")
        b, d, f, _k = tara(kok)
        if b or d != 0 or f != 1:
            hata.append("biçim dizgisi: bulgu=%s denetlenen=%d biçimli=%d"
                        " (beklenen 0/0/1)" % (b, d, f))

        # (4) YORUM SATIRI → sayılmaz.
        (kok / "scripts/a.gd").write_text(
            '# const A := "res://assets/models/yok.glb"\n', encoding="utf-8")
        b, d, _, _k = tara(kok)
        if b or d != 0:
            hata.append("yorumdaki yol sayıldı: bulgu=%s denetlenen=%d" % (b, d))

        # (5) VARLIK OLMAYAN UZANTI (ör. .gd) → kapsam dışı.
        (kok / "scripts/a.gd").write_text(
            'const A := "res://scripts/olmayan.gd"\n', encoding="utf-8")
        b, d, _, _k = tara(kok)
        if b or d != 0:
            hata.append(".gd yolu denetlendi (kapsam dışı olmalı): %s" % (b,))
        # (6) VARLIK DENETİMİYLE KORUNAN YOL → bulgu yok, ayrı sayılır.
        (kok / "scripts/a.gd").write_text(
            'var csv := "res://locale/yok.csv"\n'
            'if FileAccess.file_exists(csv):\n\tpass\n', encoding="utf-8")
        b, d, _, k = tara(kok)
        if b or d != 0 or k != 1:
            hata.append("korunan yol: bulgu=%s denetlenen=%d korunan=%d"
                        " (beklenen 0/0/1)" % (b, d, k))
    finally:
        shutil.rmtree(kum, ignore_errors=True)

    for h in hata:
        print("  ✗ " + h)
    print("[yol] kendini-sına -> "
          + ("DÜŞTÜ" if hata else "GEÇTİ (6 denetim, iki yönlü)"))
    return 1 if hata else 0


def main() -> int:
    argv = sys.argv[1:]
    if "--kendini-sina" in argv:
        return kendini_sina()
    hedef = [a for a in argv if not a.startswith("-")]
    tum = [p.name for p in sorted(OYUN_KOK.iterdir())
           if (p / "project.godot").exists()]
    bilinmeyen = [h for h in hedef if h not in tum]
    if bilinmeyen:
        print("yol.py: tanınmayan oyun %s" % ", ".join(bilinmeyen))
        return 2
    toplam = 0
    bicim_toplam = 0
    for oyun in (hedef or tum):
        b, d, f, k = tara(OYUN_KOK / oyun)
        bicim_toplam += f
        ek = (" · %d yol biçim dizgisiyle kuruluyor (statik denetlenemez)" % f
              if f else "")
        if k:
            ek += " · %d yol varlık denetimiyle korunuyor" % k
        if not b:
            print("  ✓ %-14s %3d yol denetlendi%s" % (oyun, d, ek))
            continue
        toplam += len(b)
        print("  ✗ %-14s %d VAR OLMAYAN YOL (%d denetlendi)%s"
              % (oyun, len(b), d, ek))
        for dosya, satir, yol in b[:12]:
            print("      %s:%d  %s" % (dosya, satir, yol))
        if len(b) > 12:
            print("      … +%d tane daha" % (len(b) - 12))
    print("\n[yol] %d var olmayan yol · %d yol biçim dizgisiyle kuruluyor"
          % (toplam, bicim_toplam))
    print("[yol] -> " + ("TEMİZ" if toplam == 0 else "DIKKAT"))
    return 1 if toplam else 0


if __name__ == "__main__":
    raise SystemExit(main())
