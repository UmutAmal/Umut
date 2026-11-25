#!/usr/bin/env python3
"""Umuty — VARLIK TEMİN HATTI: indir · lisansı doğrula · kaydet · içe aktar.

Kullanıcı izni (2026-07-28): internetten varlık temini serbest, "yasal bir problem
çıkmadıkça". Bu araç o şartı KODA BAĞLAR:

  İZİN VERİLEN LİSANSLAR (ticari kullanım + yeniden dağıtım):
    CC0-1.0 · Public Domain / Unlicense · OFL-1.1 (yazı tipi) · CC-BY-4.0 (atıf zorunlu)
  REDDEDİLEN: NonCommercial, NoDerivatives, "yalnız kişisel kullanım",
  provenansı belirsiz her şey. Kayıtta lisansı yazmayan paket İNDİRİLMEZ.

CC-BY seçilirse `attribution` alanı ZORUNLUDUR ve lisans kaydına "atıf gerekli: EVET"
satırıyla yazılır — oyun içi krediler ekranına eklenmesi gerektiği orada belirtilir.
(Bu depoda CC-BY müzik zaten var ve krediler ekranı yasal yükümlülük olarak duruyor.)

NE YAPAR
  1. Paketin sayfa adresinden gerçek zip bağlantısını çözer (Kenney kalıbı).
  2. `.qa-work/assetcache/` altına indirir (depo dışı, gitignore).
  3. Yalnız İZİN VERİLEN uzantıları çıkarır (.glb/.gltf/.png/.jpg/.ogg/.wav/.ttf/.otf) —
     çalıştırılabilir dosya, betik ve arşiv içi arşiv ÇIKARILMAZ.
  4. Hedef projenin assets/ ağacına yerleştirir.
  5. `assets/LICENSES/README.md`'ye tablo satırını ekler.
  6. `godot --headless --import` ile projeye tanıtır.

AURORA KISITI — SES SERBEST, GERİSİ YASAK: kullanıcı Aurora'yı bitmiş ilan etti ama
"ses efektleri ve seslerini müziğini düzeltebilirsin" dedi. Bu yüzden aurora-2048 hedefi
YALNIZ ses uzantıları (.ogg/.wav/.mp3/.flac) için kabul edilir; model/doku/yazı tipi
içeren bir paket Aurora'ya inemez. Kural `_aurora_ok()` içinde koda bağlı.

Kullanım:
    python3 tools/assets/fetch.py --list
    python3 tools/assets/fetch.py --pack city_roads
    python3 tools/assets/fetch.py --pack city_roads --dry-run
"""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
import urllib.request
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
CACHE = REPO / ".qa-work" / "assetcache"
GODOT = Path.home() / ".local/bin/godot"

ALLOWED_LICENSES = {"CC0-1.0", "Public Domain", "Unlicense", "OFL-1.1", "CC-BY-4.0"}
## Kenney zipleri modelleri "Models/GLB format/..." altında tutuyor (BÜYÜK harfli).
## İlk süzgeç "/models/" arıyordu ve HİÇBİR dosya eşleşmedi (0 çıkarıldı).
## Doku ve OBJ/FBX kopyaları alınmaz: GLB tek başına yeterli, gerisi boşuna yer kaplar.
def _audio_only(n: str) -> bool:
	"""Yalnız ses dosyası. Aurora kısıtının teknik karşılığı."""
	return any(n.lower().endswith(e) for e in AUDIO_EXT)


def _glb_only(n: str) -> bool:
    """GLB modelleri VE yanındaki doku atlası.

    KRİTİK: Kenney GLB'leri dokuyu GÖMMÜYOR; `Models/GLB format/Textures/colormap.png`
    dosyasına GÖREL yolla başvuruyorlar. İlk sürüm yalnız `.glb` alıyordu ve modeller
    DOKUSUZ (bembeyaz) görünüyordu — yol parçaları asfalt değil boş kâğıt gibiydi.
    Doku, modelin beklediği `Textures/` alt klasöründe durmak zorunda.
    """
    low = n.lower()
    if "textures/" in low and low.endswith((".png", ".jpg")):
        return True
    # Kenney paketleri GLB'yi ya "Models/GLB format/" ya da "Models/GLTF format/"
    # altında tutuyor — ikisi de kabul. Yalnız "glb format" aramak nature-kit ve
    # racing-kit paketlerinden SIFIR dosya çıkarmıştı.
    return low.endswith(".glb") and ("glb format" in low or "gltf format" in low)


def _tex_and_glb(n: str) -> bool:
    low = n.lower()
    return _glb_only(n) or (low.endswith(".png") and "texture" in low)


ALLOWED_EXT = {".glb", ".gltf", ".png", ".jpg", ".jpeg", ".ogg", ".wav", ".ttf", ".otf", ".hdr"}
# Aurora'da YALNIZ ses işi serbest — model/doku/yazı tipi kabul edilmez.
AUDIO_ONLY_PROJECTS = {"aurora-2048"}
AUDIO_EXT = {".ogg", ".wav", ".mp3", ".flac"}


def _aurora_ok(pack: dict) -> bool:
	"""Aurora hedefli paket yalnız SES içeriyorsa kabul edilir."""
	kinds = set(pack.get("kinds", []))
	return bool(kinds) and kinds.issubset({"audio"})

# Paket kaydı. Her satır: neyi, nereden, hangi lisansla, hangi projeye, hangi klasöre.
PACKS: dict[str, dict] = {
    "ui_audio": {
        "page": "https://kenney.nl/assets/interface-sounds",
        "license": "CC0-1.0",
        "why": "arayüz tıklama/onay/iptal sesleri — Aurora'nın 10 ms'lik bozuk buton sesi yerine",
        "targets": [("aurora-2048", "assets/audio/ui2"),
                    ("card-royale", "assets/audio/ui2")],
        "kinds": ["audio"],
        "keep": _audio_only,
    },
    "okey_audio": {
        "page": "https://kenney.nl/assets/casino-audio",
        "license": "CC0-1.0",
        "why": "kart/jeton/çevirme sesleri — okey taşı tıkırtısı ve dağıtım için",
        "targets": [("okey-classic", "assets/audio/casino")],
        "kinds": ["audio"],
        "keep": _audio_only,
    },
    "okey_ui_audio": {
        "page": "https://kenney.nl/assets/interface-sounds",
        "license": "CC0-1.0",
        "why": "arayüz sesleri — menü, seçim, onay",
        "targets": [("okey-classic", "assets/audio/ui")],
        "kinds": ["audio"],
        "keep": _audio_only,
    },
    "okey_jingles": {
        "page": "https://kenney.nl/assets/music-jingles",
        "license": "CC0-1.0",
        "why": "kazanma/kaybetme jingle'ları — el sonu",
        "targets": [("okey-classic", "assets/audio/jingles")],
        "kinds": ["audio"],
        "keep": _audio_only,
    },
    "okey_impact": {
        "page": "https://kenney.nl/assets/impact-sounds",
        "license": "CC0-1.0",
        "why": "taş tıkırtısı — ahşap/sert yüzey darbeleri",
        "targets": [("okey-classic", "assets/audio/impact")],
        "kinds": ["audio"],
        "keep": _audio_only,
    },
    "casual_audio": {
        "page": "https://kenney.nl/assets/casino-audio",
        "license": "CC0-1.0",
        "why": "kart/jeton/çevirme sesleri — kart oyunları ve genel ödül sesleri",
        "targets": [("card-royale", "assets/audio/casino")],
        "kinds": ["audio"],
        "keep": _audio_only,
    },
    "digital_audio": {
        "page": "https://kenney.nl/assets/digital-audio",
        "license": "CC0-1.0",
        "why": "yumuşak dijital tonlar — Aurora'nın birleşme/kayıp sesleri için",
        "targets": [("aurora-2048", "assets/audio/digital")],
        "kinds": ["audio"],
        "keep": _audio_only,
    },
    "music_jingles": {
        "page": "https://kenney.nl/assets/music-jingles",
        "license": "CC0-1.0",
        "why": "kazanma/kaybetme jingle'ları — Aurora'nın 0.28 sn'lik zayıf kayıp sesi yerine",
        "targets": [("aurora-2048", "assets/audio/jingles2")],
        "kinds": ["audio"],
        "keep": _audio_only,
    },
    "city_roads": {
        "page": "https://kenney.nl/assets/city-kit-roads",
        "license": "CC0-1.0",
        "why": "ızgaraya oturan yol/kavşak/kaldırım parçaları — düzensiz sokak sorunu için",
        "targets": [("bibo-bash", "assets/models/roads")],
        "keep": _glb_only,
    },
    "city_commercial": {
        "page": "https://kenney.nl/assets/city-kit-commercial",
        "license": "CC0-1.0",
        "why": "ek ticari bina kütleleri — bölge siluetini çeşitlendirir",
        "targets": [("bibo-bash", "assets/models/commercial2")],
        "keep": _glb_only,
    },
    "graveyard_props": {
        "page": "https://kenney.nl/assets/graveyard-kit",
        "license": "CC0-1.0",
        "why": "çit, sütun, tabela gibi engel gövdeleri — koşu engeli çeşitliliği",
        "targets": [("bibo-dash", "assets/models/obstacles")],
        "keep": _glb_only,
    },
    "roadside_props": {
        "page": "https://kenney.nl/assets/racing-kit",
        "license": "CC0-1.0",
        "why": "bariyer, koni, lastik, tabela — koşu engeli gövdeleri",
        "targets": [("bibo-dash", "assets/models/obstacles")],
        "keep": _glb_only,
    },
    "survival_props": {
        "page": "https://kenney.nl/assets/survival-kit",
        "license": "CC0-1.0",
        "why": "varil, sandık, kütük, çadır — kırılabilir çeşitliliği",
        "targets": [("bibo-bash", "assets/models/props2"), ("bibo-dash", "assets/models/obstacles")],
        "keep": _glb_only,
    },
    "holiday_props": {
        "page": "https://kenney.nl/assets/holiday-kit",
        "license": "CC0-1.0",
        "why": "hediye, süs, kardan adam — mevsimlik/festival bölge propları",
        "targets": [("bibo-bash", "assets/models/props2"), ("bibo-market", "assets/models/festive")],
        "keep": _glb_only,
    },
    "arcade_props": {
        "page": "https://kenney.nl/assets/mini-arcade",
        "license": "CC0-1.0",
        "why": "arcade dolabı, oyun masası — game_alley/arcade_hall bölgeleri için",
        "targets": [("bibo-bash", "assets/models/props2")],
        "keep": _glb_only,
    },
    "nature_props": {
        "page": "https://kenney.nl/assets/nature-kit",
        "license": "CC0-1.0",
        "why": "ağaç, kaya, çalı, mantar — green_grove ve parkur dekoru",
        "targets": [("bibo-bash", "assets/models/nature2"), ("bibo-tumble", "assets/models/nature")],
        "keep": _glb_only,
    },
    "castle_props": {
        "page": "https://kenney.nl/assets/castle-kit",
        "license": "CC0-1.0",
        "why": "duvar, kule, kapı parçaları — parkur engel bloğu çeşitliliği",
        "targets": [("bibo-tumble", "assets/models/parkour")],
        "keep": _glb_only,
    },
    "toy_cars": {
        "page": "https://kenney.nl/assets/toy-car-kit",
        "license": "CC0-1.0",
        "why": "araçlar — sokaklara trafik ve kırılabilir hedef",
        "targets": [("bibo-bash", "assets/models/vehicles")],
        "keep": _glb_only,
    },
    "food_extra": {
        "page": "https://kenney.nl/assets/food-kit",
        "license": "CC0-1.0",
        "why": "ek yiyecek modelleri — market/food_court bölgeleri ve dash ödülleri",
        "targets": [("bibo-market", "assets/models/food2"), ("bibo-dash", "assets/models/pickups")],
        "keep": _glb_only,
    },
    "prototype_tex": {
        "page": "https://kenney.nl/assets/prototype-textures",
        "license": "CC0-1.0",
        "why": "ızgaralı zemin dokuları — bomboş beyaz meydan sorununu kırar",
        "targets": [("bibo-bash", "assets/textures/ground2")],
        "keep": lambda n: n.lower().endswith(".png") and "purple" not in n.lower(),
    },
    "platformer_kit": {
        "page": "https://kenney.nl/assets/platformer-kit",
        "license": "CC0-1.0",
        "why": "blok/rampa/platform parçaları — parkur çeşitliliği",
        "targets": [("bibo-tumble", "assets/models/parkour")],
        "keep": _glb_only,
    },
}


def resolve_zip(page: str) -> str | None:
    """Paket sayfasından gerçek zip bağlantısını çıkarır."""
    req = urllib.request.Request(page, headers={"User-Agent": "umuty-asset-fetch/1.0"})
    with urllib.request.urlopen(req, timeout=40) as r:
        html = r.read().decode("utf-8", "ignore")
    m = re.findall(r'https://kenney\.nl/media/pages/assets/[^"\']+\.zip', html)
    return m[0] if m else None


def download(url: str, dest: Path) -> Path:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 0:
        return dest
    req = urllib.request.Request(url, headers={"User-Agent": "umuty-asset-fetch/1.0"})
    with urllib.request.urlopen(req, timeout=180) as r, open(dest, "wb") as f:
        shutil.copyfileobj(r, f)
    return dest


def extract(zip_path: Path, keep, out_dir: Path) -> list[str]:
    """Yalnız izin verilen uzantıları ve `keep` süzgecinden geçenleri çıkarır."""
    out_dir.mkdir(parents=True, exist_ok=True)
    written: list[str] = []
    with zipfile.ZipFile(zip_path) as z:
        for info in z.infolist():
            n = info.filename
            if info.is_dir():
                continue
            ext = Path(n).suffix.lower()
            if ext not in ALLOWED_EXT:
                continue                       # betik/çalıştırılabilir/arşiv ASLA
            if keep and not keep(n):
                continue
            # Doku, modelin GÖREL yoluyla bulunabilmesi için `Textures/` altında kalmalı.
            sub = "Textures/" + Path(n).name if "textures/" in n.lower() else Path(n).name
            # zip-slip koruması: hedef dizinin dışına yazma
            target = (out_dir / sub).resolve()
            target.parent.mkdir(parents=True, exist_ok=True)
            if out_dir.resolve() not in target.parents:
                continue
            with z.open(info) as src, open(target, "wb") as dst:
                shutil.copyfileobj(src, dst)
            written.append(str(target.relative_to(out_dir)))
    return written


def register(project: str, pack_id: str, pack: dict, rel_dir: str, files: list[str]) -> None:
    reg = REPO / "games" / project / "assets" / "LICENSES" / "README.md"
    if not reg.exists():
        # ── KAYIT YOKSA SESSİZCE GEÇME, OLUŞTUR ─────────────────────────────
        #
        # Burada `print(...)` + `return` vardı. Varlık bu noktada ZATEN
        # kopyalanmış oluyor, yani dosya projeye giriyor ama kaydı hiç
        # yazılmıyordu; tek iz, uzun bir çıktıda kaybolan bir `!` satırıydı.
        #
        # 2026-08-13 denetiminde bunun gerçek sonucu bulundu: `okey-classic`
        # 371 ses dosyası sevk ediyordu ve HİÇ lisans kaydı yoktu. Hak vardı
        # (hepsi Kenney CC0 çıktı) ama KANIT yoktu — kaydın varlık sebebi tam
        # olarak bu kanıtı tutmak.
        #
        # Artık kayıt yoksa başlığıyla birlikte oluşturuluyor. Boru hattını
        # durdurmuyor ama sessiz de kalmıyor: her indirilen varlığın satırı olur.
        reg.parent.mkdir(parents=True, exist_ok=True)
        reg.write_text(
            f"# Varlık Lisans Kaydı — {project}\n\n"
            "> Bu dosya `tools/assets/fetch.py` tarafından OTOMATİK oluşturuldu:\n"
            "> projeye dış varlık indirildi ama kayıt dosyası yoktu.\n\n"
            "Sevk edilen her üçüncü taraf varlığın burada satırı OLMALI.\n"
            "Yalnız şu lisanslar kabul edilir: **CC0-1.0, Public Domain/Unlicense,\n"
            "OFL-1.1 (yazı tipi), CC-BY-4.0 (atıf zorunlu)**.\n\n"
            "| asset_id | dosya(lar) | kaynak | lisans | atıf | not |\n"
            "|---|---|---|---|---|---|\n",
            encoding="utf-8")
        print(f"     + lisans kaydı OLUŞTURULDU: {reg}")
    txt = reg.read_text()
    if f"| {pack_id} |" in txt:
        return
    attribution = "**EVET** — krediler ekranına eklenmeli" if pack["license"] == "CC-BY-4.0" else "hayır"
    row = (f"| {pack_id} | {rel_dir}/*{Path(files[0]).suffix if files else '.glb'} | "
           f"{pack['page']} | {pack['license']} | {attribution} | "
           f"{pack['why']} · {len(files)} dosya · tools/assets/fetch.py ile alındı |")
    lines = txt.rstrip("\n").split("\n")
    last = max((i for i, l in enumerate(lines) if l.startswith("|")), default=len(lines) - 1)
    lines.insert(last + 1, row)
    reg.write_text("\n".join(lines) + "\n")


def run(pack_id: str, dry: bool) -> int:
    pack = PACKS.get(pack_id)
    if pack is None:
        print(f"bilinmeyen paket: {pack_id}")
        return 2
    if pack["license"] not in ALLOWED_LICENSES:
        print(f"REDDEDİLDİ — lisans izin listesinde değil: {pack['license']}")
        return 3
    for project, _ in pack["targets"]:
        if project in AUDIO_ONLY_PROJECTS and not _aurora_ok(pack):
            print(f"REDDEDİLDİ — {project} yalnız SES kabul eder "
                  f"(kullanıcı kararı: görsel/oynanış dondurulmuş)")
            return 4

    url = resolve_zip(pack["page"])
    if not url:
        print("indirme bağlantısı çözülemedi")
        return 5
    print(f"  kaynak: {url}")
    if dry:
        print("  (kuru koşu — indirme yapılmadı)")
        return 0

    zp = download(url, CACHE / f"{pack_id}.zip")
    print(f"  indirildi: {zp.stat().st_size / 1048576:.1f} MB")
    total = 0
    for project, rel_dir in pack["targets"]:
        out = REPO / "games" / project / rel_dir
        files = extract(zp, pack.get("keep"), out)
        total += len(files)
        print(f"  {project}/{rel_dir}: {len(files)} dosya")
        if files:
            register(project, pack_id, pack, rel_dir, files)
            subprocess.run(["perl", "-e", "alarm 300; exec @ARGV", "--",
                            str(GODOT), "--headless", "--path",
                            str(REPO / "games" / project), "--import"],
                           capture_output=True, timeout=340)
    print(f"  toplam {total} dosya · lisans kaydı güncellendi · projeye içe aktarıldı")
    return 0 if total else 6


def main() -> int:
    ap = argparse.ArgumentParser(description="CC0/OFL varlık temin hattı")
    ap.add_argument("--pack", default="")
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()
    if a.list or not a.pack:
        print(f"{'paket':18} {'lisans':12} {'hedef':34} açıklama")
        for k, v in PACKS.items():
            tgt = ", ".join(f"{p}" for p, _ in v["targets"])
            print(f"{k:18} {v['license']:12} {tgt:34} {v['why']}")
        return 0
    return run(a.pack, a.dry_run)


if __name__ == "__main__":
    sys.exit(main())
