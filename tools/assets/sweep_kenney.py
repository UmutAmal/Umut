#!/usr/bin/env python3
"""Kenney CC0 3B varlık süpürgesi — katalogun TAMAMINI tarar ve indirir.

NEDEN AYRI ARAÇ: `tools/assets/fetch.py` elle yazılmış bir paket listesi
kullanıyor ve yalnız ses/birkaç model çekiyordu. Burada amaç farklı: kataloğu
KEŞFETMEK ve ticari kullanıma uygun her 3B paketi almak.

LİSANS: kenney.nl'deki tüm varlıklar CC0'dır (kamu malı) — ticari kullanımda
atıf bile zorunlu değildir. Yine de her paket için kaynak, tarih ve lisans
`docs/THIRD_PARTY_CC0_ASSETS.md` dosyasına yazılır; hukuki izlenebilirlik
"gerek yok" denilerek atlanmaz.

Sayfa yapısı: /assets sayfası son eklenenleri gösterir ve `page:N` ile sayfalanır.
Her paket sayfasından gerçek zip bağlantısı çıkarılır (fetch.py ile aynı desen).

Kullanım:
    python3 tools/assets/sweep_kenney.py            # keşfet + indir
    python3 tools/assets/sweep_kenney.py --list     # yalnız listele
"""
from __future__ import annotations

import re
import shutil
import sys
import urllib.request
import zipfile
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
INDIRME = KOK / ".asset-cache" / "kenney"
HEDEF = KOK / "assets" / "kenney"
UA = {"User-Agent": "umuty-asset-fetch/1.0"}
# 3B model uzantıları — doku ve lisans dosyaları da alınır
UZANTI = {".glb", ".gltf", ".obj", ".mtl", ".fbx", ".png", ".jpg", ".txt", ".md"}
# Bu paketler oyunlarımıza uymuyor; indirip disk şişirmenin anlamı yok.
ATLA = {"input-prompts", "skyboxes", "light-masks", "retro-textures-fantasy"}


def _al(url: str) -> str:
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read().decode("utf-8", "ignore")


def kesfet(max_sayfa: int = 40) -> list[str]:
    """Katalogu sayfa sayfa tara, tüm paket adlarını topla."""
    bulunan: set[str] = set()
    for n in range(1, max_sayfa + 1):
        url = "https://kenney.nl/assets" if n == 1 else "https://kenney.nl/assets/page:%d" % n
        try:
            html = _al(url)
        except Exception:
            break
        yeni = set(re.findall(r'/assets/([a-z0-9][a-z0-9\-]{3,60})(?:["/?])', html))
        yeni -= {"page"}
        onceki = len(bulunan)
        bulunan |= yeni
        # SAYFA SONU: yeni ad gelmiyorsa katalog bitti.
        if len(bulunan) == onceki:
            break
    return sorted(bulunan)


def zip_baglantisi(slug: str) -> tuple[str | None, bool]:
    """Paket sayfasından zip bağlantısı + 3B içeriyor mu bilgisi."""
    try:
        html = _al("https://kenney.nl/assets/" + slug)
    except Exception:
        return None, False
    m = re.findall(r'https://kenney\.nl/media/pages/assets/[^"\']+\.zip', html)
    # 3B TESPİTİ: sayfa metninde model biçimleri geçiyor mu.
    ucboyut = any(k in html for k in ("glTF", "GLTF", ".glb", "OBJ", "FBX", "3D"))
    return (m[0] if m else None), ucboyut


def indir(url: str, dest: Path) -> Path | None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 1000:
        return dest
    try:
        req = urllib.request.Request(url, headers=UA)
        with urllib.request.urlopen(req, timeout=300) as r, open(dest, "wb") as f:
            shutil.copyfileobj(r, f)
        return dest
    except Exception:
        if dest.exists():
            dest.unlink()
        return None


def ac(zip_yolu: Path, out: Path) -> int:
    """Yalnız izin verilen uzantıları çıkar. Dizin geçişine karşı korumalı."""
    out.mkdir(parents=True, exist_ok=True)
    n = 0
    try:
        with zipfile.ZipFile(zip_yolu) as z:
            for isim in z.namelist():
                if isim.endswith("/"):
                    continue
                p = Path(isim)
                # GÜVENLİK: zip içinde "../" ile dizin dışına yazma denemesi.
                if p.is_absolute() or ".." in p.parts:
                    continue
                if p.suffix.lower() not in UZANTI:
                    continue
                hedef = out / p.name
                if hedef.exists():
                    continue
                with z.open(isim) as src, open(hedef, "wb") as dst:
                    shutil.copyfileobj(src, dst)
                n += 1
    except zipfile.BadZipFile:
        return 0
    return n


def main(argv: list[str]) -> int:
    sadece_liste = "--list" in argv
    print("katalog taranıyor …", flush=True)
    slugs = kesfet()
    print("bulunan paket: %d" % len(slugs), flush=True)

    kayitlar: list[tuple[str, int, str]] = []
    toplam = 0
    for slug in slugs:
        if slug in ATLA:
            continue
        url, ucb = zip_baglantisi(slug)
        if url is None or not ucb:
            continue
        if sadece_liste:
            print("  %-34s %s" % (slug, url.split("/")[-1]))
            continue
        z = indir(url, INDIRME / (slug + ".zip"))
        if z is None:
            print("  %-34s İNDİRİLEMEDİ" % slug, flush=True)
            continue
        n = ac(z, HEDEF / slug)
        toplam += n
        kayitlar.append((slug, n, url))
        print("  %-34s %4d dosya" % (slug, n), flush=True)

    if sadece_liste:
        return 0

    # ── LİSANS KAYDI ────────────────────────────────────────────────────────
    # CC0 atıf gerektirmez ama kaynağı kayıt altına almak ayrı bir şey:
    # hangi dosyanın nereden geldiğini altı ay sonra kimse hatırlamaz.
    doc = KOK / "docs" / "THIRD_PARTY_CC0_ASSETS.md"
    if doc.exists() and kayitlar:
        s = doc.read_text()
        if "## Kenney toplu 3B süpürgesi" not in s:
            satirlar = ["", "## Kenney toplu 3B süpürgesi", "",
                        "Kaynak: https://kenney.nl · Lisans: **CC0 1.0** (kamu malı, ticari",
                        "kullanım serbest, atıf zorunlu değil). `tools/assets/sweep_kenney.py`",
                        "ile indirildi; hedef `assets/kenney/<paket>/`.", "",
                        "| paket | dosya |", "|---|---|"]
            for slug, n, _ in kayitlar:
                satirlar.append("| %s | %d |" % (slug, n))
            satirlar.append("")
            satirlar.append("Toplam: **%d dosya**, %d paket." % (toplam, len(kayitlar)))
            doc.write_text(s.rstrip("\n") + "\n" + "\n".join(satirlar) + "\n")

    print("\nindirilen paket: %d · toplam dosya: %d" % (len(kayitlar), toplam))
    print("hedef: %s" % HEDEF)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
