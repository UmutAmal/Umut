#!/usr/bin/env python3
"""Umuty QA — KATMAN 4: ÖLÇÜLEBİLİR EMSAL VEKİLLERİ.

SORUN: "emsal oyunlar kadar iyi mi?" sorusu otomatik ölçülemez — bu bir YARGIDIR ve
kıyas için o oyunların kaynak/kayıt materyaline erişim gerekir (elimizde yok, olmayacak).

ÇÖZÜM: emsalin sağladığı ama BİZİM ölçebileceğimiz nesnel eşikleri ölçmek. Bunlar sektörün
yayımlanmış standartları — "iyi görünüyor mu" değil, "standardı geçiyor mu":

  1. KARE BÜTÇESİ    60 fps = 16.7 ms/kare. Serbest koşuda (vsync kapalı) ölçülen gerçek
                     kare süresi, bu bütçenin kaç katı hızlı olduğumuzu verir (headroom).
                     Telefon bu Mac'ten yavaştır → en az 6× pay istenir.
  2. DOKUNMA HEDEFİ  Material 48dp / iOS HIG 44pt. 720 px taban genişlik ≈ 393 dp
                     (1080 px @ 2.75x, yaygın Android) → 1 dp ≈ 1.83 px.
  3. METİN KONTRASTI WCAG 2.1: normal metin 4.5:1, büyük metin 3:1.
  4. SES YÜKSEKLİĞİ  müzik -16 LUFS (STUDYO_STANDARDI §5.1); fark ≤ 2 LU.
  5. VARLIK TAZELİĞİ Godot çalışma anında `.godot/imported/` okur. Kaynak dosya daha yeniyse
                     oyun ESKİ varlığı çalar/çizer. (Ölçüldü: normalize edilen müzikler
                     yeniden içe aktarılana kadar oyuna hiç ulaşmadı.)

Kullanım:
    python3 tools/qa/standards.py                 # tüm denetimler
    python3 tools/qa/standards.py --only Klondike
    python3 tools/qa/standards.py --skip-probe    # yalnız ses + tazelik (hızlı)
"""

from __future__ import annotations

import argparse
import json
import math
import os
import shutil
import hashlib
import pathlib
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import FPS, GODOT, REPO, WORK  # noqa: E402

# --- eşikler -----------------------------------------------------------------
FRAME_BUDGET_MS = 1000.0 / 60.0     # 16.67
MIN_HEADROOM = 6.0                  # telefon payı: masaüstünde en az 6× hızlı olmalı
PX_PER_DP = 720.0 / 393.0           # 1.832 — 720 px taban ≈ 393 dp cihaz genişliği
MIN_TOUCH_DP = 44.0                 # iOS HIG tabanı (Material 48; 44 = kırmızı çizgi)
WARN_TOUCH_DP = 48.0
MIN_CONTRAST = 4.5                  # WCAG AA normal metin
# WCAG "büyük metin" = 18pt (24 dp). Taban çözünürlükte 24 dp × 1.832 ≈ 44 px.
# DİKKAT: kutu yüksekliği DEĞİL, YAZI TİPİ BOYUTU ölçülür — 40 px'lik bir etikette
# 22 px'lik yazı olabilir; kutuya bakmak yanlış eşiği seçtirirdi.
LARGE_TEXT_PX = 44.0
MIN_CONTRAST_LARGE = 3.0
# ── -16 DOĞRUYMUŞ; KISA SÜRE -19 YAPILDI VE GERİ ALINDI ──────────────────
# Bu satırı -19'a çektim çünkü `docs/STUDYO_STANDARDI.md` §5.1 öyle diyordu.
# Sonra iki aracın ÇELİŞTİĞİ görüldü ve sebebi bulundu: standardın -19'u,
# `ses_olcum.py`'nin KUSURLU ölçümünden türetilmişti (kanalları ortalıyordu,
# BS.1770 ise kanal güçlerini toplar — stereo müzikte 3-4 LU kısık okuyordu).
# Araç düzeltilip ffmpeg `ebur128` ile doğrulandıktan sonra (fark ≤0,05 LU)
# aurora'nın gerçek müzik ortancası -16,1 çıktı. Yani buradaki -16 baştan
# doğruydu; belge düzeltildi, araç geri alındı.
LUFS_TARGET = -16.0
LUFS_SPREAD = 2.0

PROJECTS = ["games/card-royale", "games/aurora-2048", "games/bibo-dash",
            "games/bibo-tumble", "games/bibo-market", "games/bibo-bash"]

# Sonda hedefleri: her projeden temsilciler + card-royale'de tür başına bir oyun.
# 49 sahnenin hepsini gerçek zamanlı sondalamak ~10 dk sürerdi; tür temsilcisi yeter
# çünkü aynı tür aynı görünüm/çizim yolunu paylaşıyor.
PROBE_TARGETS: list[tuple[str, str]] = [
    ("games/card-royale", "Main"),
    ("games/card-royale", "Klondike"),      # solitaire ailesi
    ("games/card-royale", "Spider"),
    ("games/card-royale", "Hearts"),        # el-alma ailesi
    ("games/card-royale", "Meteorfall"),    # savaş — en yoğun parçacık
    ("games/card-royale", "Ccg"),
    ("games/card-royale", "Blackjack"),     # kumarhane
    ("games/card-royale", "Match3"),        # en çok düğüm
    ("games/aurora-2048", ""),
    ("games/bibo-dash", ""),
    ("games/bibo-tumble", ""),
    ("games/bibo-market", ""),
    ("games/bibo-bash", ""),
]


# --- 1) sonda ----------------------------------------------------------------
def probe(project: str, scene: str, play: bool = True) -> dict | None:
    """Sahneyi GERÇEK ZAMANLI çalıştırıp perf + arayüz geometrisi ölçer.

    play=True → menüyü kapatıp oyunu başlatır. Kare bütçesi için ASIL ölçUM budur;
    açılış ekranı oynanışı temsil etmez.

    ── VARSAYILAN NEDEN AÇIK ──────────────────────────────────────────────
    Bu bayrak eklendi, "asıl ölçüm budur" diye belgelendi ve HİÇBİR ZAMAN
    KULLANILMADI: tek çağrı yeri varsayılanı (False) alıyordu, yani bütün
    standart taraması aylardır yalnız ANA MENÜYÜ ölçüyordu. Kare bütçesi,
    çizim çağrısı, dokunma hedefi ve kontrast — dördü de menü hakkında
    konuşuyordu.
    Açıldığı anda bibo-market oynanışında dört düğme kontrast kapısında
    kaldı (⚡ELMAS 1,8:1 · 🧱HAK 2,1:1 · ALBÜM 2,7:1 · +SANDIK 2,8:1).
    `shoot.gd` tam aynı tuzağa düşmüş ve aynı sonuca varmıştı: "menüyü
    atlamak her durumda daha doğru ölçüm olduğu için koşulsuz hâle
    getirildi". O ders buraya taşınmamıştı — desen taraması atlanmış.
    Kapatmak için: `probe(..., play=False)` (menü ekranı denetimi).
    """
    proj = REPO / project
    WORK.mkdir(parents=True, exist_ok=True)
    key = f"{proj.name}__{scene or 'main'}" + ("__play" if play else "")
    out = WORK / f"{key}__probe.json"
    shot = WORK / f"{key}__probe.png"
    out.unlink(missing_ok=True)
    shot.unlink(missing_ok=True)
    tmp = proj / "_qa_probe.gd"
    shutil.copy(Path(__file__).resolve().parent / "probe.gd", tmp)
    sandbox = tempfile.mkdtemp(prefix="umuty-qa-home-")
    env = dict(os.environ, QA_SCENE=scene, QA_OUT=str(out), QA_SHOT=str(shot), HOME=sandbox,
               QA_PLAY=("1" if play else ""), QA_RES=os.environ.get("QA_RES", ""),
               # SEVK EDİLEN YAPILANDIRMAYI ÖLÇ.
               # Oyunlar render kalitesini `DeviceProfile.is_mobile()` ile dallandırıyor.
               # Masaüstünde bu bayrak false olduğu için sonda TELEFONA GİTMEYEN, daha ağır
               # bir kurulumu ölçüyordu. ÖLÇÜLDÜ (bibo-bash oynanış): masaüstü dalı 12.46 ms
               # / 2936 çizim, mobil dal 6.73 ms / 394 çizim — %46 fark. Bu bayrak olmadan
               # perf raporu ürünle ilgisiz bir kurulum hakkında konuşuyordu.
               QA_MOBILE="1")
    try:
        # DİKKAT: --fixed-fps YOK. Sabit-fps kare süresini yapay kılar ve ölçümü geçersizler.
        subprocess.run(["perl", "-e", "alarm 90; exec @ARGV", "--",
                        str(GODOT), "--path", str(proj), "-s", "res://_qa_probe.gd"],
                       capture_output=True, text=True, timeout=120, env=env)
    except subprocess.TimeoutExpired:
        pass
    finally:
        tmp.unlink(missing_ok=True)
        shutil.rmtree(sandbox, ignore_errors=True)
    if not out.exists():
        return None
    d = json.loads(out.read_text())
    d["_shot"] = str(shot) if shot.exists() else ""
    d["_key"] = key
    return d


# --- 2) kontrast -------------------------------------------------------------
def _rel_lum(rgb) -> float:
    """WCAG 2.1 bağıl parlaklık (sRGB → doğrusal)."""
    c = [v / 255.0 for v in rgb]
    c = [(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4) for v in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]


def contrast_of_rect(img, r: dict) -> float | None:
    """GERÇEK yazı tipi rengi ile dikdörtgenin BASKIN (medyan) zemin rengi arasında
    WCAG 2.1 kontrast oranı.

    NEDEN PİKSEL YÜZDELİĞİ DEĞİL: ilk sürüm zemin/yazı uçlarını p5/p95 ile tahmin
    ediyordu ve YANLIŞ ölçüyordu — 180×74 bir düğmede yazı piksellerin ancak ~%10'u
    olduğu için p95 bile hâlâ ARKA PLANI okuyor, kontrast 1.6:1 çıkıyordu; oysa aynı
    kırpmanın gerçek uçları [6,26,15] ve [234,242,230] (≈15:1) idi.
    Bu yüzden yazı rengini SONDA doğrudan temadan okur; burada yalnız zemin kestirilir.

    Zemin için MEDYAN kullanılır: yazı azınlıktadır, medyan zemine düşer. (Yazının
    dikdörtgenin yarısından fazlasını kapladığı durum bu arayüzlerde yok.)
    """
    import numpy as np
    x0, y0 = max(0, int(r["x"])), max(0, int(r["y"]))
    x1, y1 = int(r["x"] + r["w"]), int(r["y"] + r["h"])
    x1, y1 = min(img.shape[1], x1), min(img.shape[0], y1)
    if x1 - x0 < 3 or y1 - y0 < 3:
        return None
    crop = img[y0:y1, x0:x1].reshape(-1, 3).astype(float)
    if len(crop) < 8:
        return None
    bg = np.median(crop, axis=0)
    fg = np.array([r.get("fr", 255), r.get("fg", 255), r.get("fb", 255)], dtype=float)
    # saydam yazı zeminle harmanlanır — görünen renk budur
    alpha = float(r.get("fa", 1.0))
    if alpha < 1.0:
        fg = fg * alpha + bg * (1.0 - alpha)
    l1, l2 = _rel_lum(fg), _rel_lum(bg)
    if l1 < l2:
        l1, l2 = l2, l1
    return (l1 + 0.05) / (l2 + 0.05)


# --- 3) varlık tazeliği ------------------------------------------------------
def freshness(project: str) -> list[str]:
    """Kaynak varlık, içe aktarılmış sürümüyle AYNI İÇERİKTE mi.

    ── BU DENETİM İKİ KEZ DÜZELTİLDİ, ÇÜNKÜ GERÇEK BİR İŞİ KAÇIRDI ────────
    (1) İlk sürüm her kaynağı `.godot/imported` içindeki EN YENİ dosyayla
        kıyaslıyordu. Tek bir varlık yeniden aktarılınca ölçüt ileri kayıyor
        ve geri kalan bütün bayat varlıklar GİZLENİYORDU. Üstelik dosya
        dosya satır bastığı için çıktı 938 satır gürültüydü ve içindeki
        gerçek uyarı okunmuyordu.

        Bedeli ölçüldü: bibo-market'in 251 ses dosyası 2026-09-27'de yeniden
        normalleştirilmişti, `.godot/imported` ise **21 Ağustos** tarihliydi.
        ~1.400 dosyalık ses yüksekliği çalışması ÇALIŞAN OYUNA HİÇ
        GİRMEMİŞTİ (yeniden aktarınca boyut 7.177 → 6.658 bayt değişti).

    (2) İkinci sürüm mtime karşılaştırıyordu ve YANLIŞ ALARM veriyordu:
        içerik değişmemişse Godot hedefi yeniden YAZMAZ, dolayısıyla hedefin
        mtime'ı eski kalır ama varlık tazedir. Ayrıca hedef yolunu `.import`
        dosyasından regex'le çıkarmak, adında köşeli parantez olan dosyada
        (`Baloo2[wght].ttf`) kırılıyordu.

    Doğru ölçüt Godot'un KENDİ kaydı: her hedefin yanındaki `.md5` dosyası
    `source_md5` tutar. Kaynağın md5'i onunla aynıysa varlık tazedir —
    zaman damgasından bağımsız.
    """
    proj = REPO / project
    imported = proj / ".godot/imported"
    if not imported.exists():
        return [f"{proj.name}: .godot/imported yok — proje hiç içe aktarılmamış"]

    # ── EŞLEME DOSYA ADIYLA DEĞİL HEDEF YOLUYLA ───────────────────────────
    # İlk denemede anahtar dosya adıydı ve ÇAKIŞIYORDU: `icon.png` her
    # oyunda birden çok yerde, `colormap.png` bibo-bash'te iki kez var.
    # Çakışan adlar birbirini eziyor ve taze varlıklar "uyuşmuyor" çıkıyordu.
    # Her kaynağın hedefi zaten kendi `.import` dosyasında yazılı; md5 kaydı
    # da hedefin yanında aynı kökle duruyor.
    def _hedef_md5(imp_yolu: pathlib.Path) -> str | None:
        try:
            govde = imp_yolu.read_text(encoding="utf-8", errors="replace")
        except OSError:
            return None
        for satir in govde.splitlines():
            satir = satir.strip()
            if not satir.startswith("path="):
                continue
            ic = satir.split("=", 1)[1].strip().strip('"')
            if not ic.startswith("res://"):
                continue
            hedef = proj / ic[len("res://"):]
            md5y = hedef.with_suffix(".md5")
            if not md5y.is_file():
                return None
            g2 = re.search(r'source_md5="([0-9a-f]+)"',
                           md5y.read_text(encoding="utf-8", errors="replace"))
            return g2.group(1) if g2 else None
        return None

    bayat = 0
    aktarilmamis = 0
    ornek: list[str] = []
    for src in (proj / "assets").rglob("*"):
        if src.suffix.lower() not in (".mp3", ".ogg", ".wav", ".png", ".jpg", ".svg", ".ttf"):
            continue
        imp = src.with_suffix(src.suffix + ".import")
        if not imp.is_file():
            continue
        beklenen = _hedef_md5(imp)
        if beklenen is None:
            aktarilmamis += 1
            if len(ornek) < 3:
                ornek.append(f"{src.name} (hiç aktarılmamış)")
            continue
        if hashlib.md5(src.read_bytes()).hexdigest() != beklenen:
            bayat += 1
            if len(ornek) < 3:
                ornek.append(src.name)
    if bayat == 0 and aktarilmamis == 0:
        return []
    ek = (" · örnek: " + ", ".join(ornek)) if ornek else ""
    return [f"{proj.name}: {bayat} varlık içeriği içe aktarımla UYUŞMUYOR"
            f"{f', {aktarilmamis} hiç aktarılmamış' if aktarilmamis else ''} — "
            f"oyun ESKİSİNİ kullanır; `godot --headless --path games/{proj.name} "
            f"--import` gerekiyor{ek}"]


# --- 4) ses yüksekliği -------------------------------------------------------
def loudness(path: Path) -> float | None:
    # -nostdin ŞART: ffmpeg stdin'i tüketip çağıran döngünün girdisini bozuyor (ölçüldü)
    r = subprocess.run(["ffmpeg", "-nostdin", "-hide_banner", "-nostats", "-i", str(path),
                        "-filter_complex", "ebur128", "-f", "null", "-"],
                       capture_output=True, text=True, timeout=180)
    tail = (r.stderr or "").splitlines()
    for i, line in enumerate(tail):
        if "Integrated loudness" in line:
            for nxt in tail[i:i + 4]:
                if nxt.strip().startswith("I:"):
                    try:
                        return float(nxt.split()[1])
                    except (IndexError, ValueError):
                        return None
    return None


def check_loudness() -> tuple[list[str], list[tuple[str, float]]]:
    vals: list[tuple[str, float]] = []
    for p in PROJECTS:
        for f in sorted((REPO / p / "assets/audio/music").glob("*")):
            if f.suffix.lower() not in (".mp3", ".ogg"):
                continue
            lu = loudness(f)
            if lu is not None:
                vals.append((f.name, lu))
    issues: list[str] = []
    if vals:
        lo = min(v for _, v in vals)
        hi = max(v for _, v in vals)
        if hi - lo > LUFS_SPREAD:
            issues.append(f"müzik yüksekliği tutarsız: {hi - lo:.1f} LU fark "
                          f"(hedef ≤ {LUFS_SPREAD})")
        for n, v in vals:
            if abs(v - LUFS_TARGET) > LUFS_SPREAD:
                issues.append(f"{n}: {v:.1f} LUFS (hedef {LUFS_TARGET:g}±{LUFS_SPREAD:g})")
    return issues, vals


# --- rapor -------------------------------------------------------------------
## ── HIZ SINIRINA YAPIŞMIŞ ÖLÇÜM ────────────────────────────────────────────
##
## Gürültülü ölçümün AYNASI. Sonda vsync'i kapatıp `max_fps = 0` yapıyor, ama
## oynanışa geçince kare süresi 16,60 ms'de, EN KÖTÜ kare tam 16,6667 ms'de
## (= 1/60 sn) kilitlendi ve üç koşuda yayılım %0 çıktı. Çözünürlüğü 720×1280
## → 320×568 düşürmek (≈5× daha az piksel) hiçbir şeyi değiştirmedi: 16,53 →
## 16,60 ms. Aynı binary'de MENÜ serbest koşuyor — 184 fps, 396 çizim; oynanış
## 61 fps, 394 çizim. Yani aynı işi 3× yavaş yapıyor görünüyor.
##
## EN KÖTÜ KARENİN TAM OLARAK TAZELEME PERİYODUNA EŞİT OLMASI belirleyici:
## gerçekten CPU'ya bağlı bir yük bazı kareleri o eşiğin ÜSTÜNE taşırdı.
## Taşımıyorsa döngü pacing altındadır ve ölçülen sayı maliyeti DEĞİL, sınırı
## gösterir. Bu sayıdan "60 fps bütçesine 1,0× pay — telefonda riskli" sonucu
## çıkarmak SAHTE BULGU üretirdi.
##
## Böyle bir ölçümden hüküm verilmez; ne geçer ne kalır — "bilinmiyor" denir.
_TAZELEME_MS = (1000.0 / 60.0, 1000.0 / 120.0, 1000.0 / 144.0, 1000.0 / 240.0)


def hiz_sinirina_yapismis(p: dict) -> float | None:
    """Kare süresi bir tazeleme periyoduna kilitlenmişse o periyodu döndürür."""
    worst = float(p.get("worst_ms") or p.get("p95_ms") or 0.0)
    avg = float(p.get("avg_ms") or 0.0)
    if worst <= 0.0 or avg <= 0.0:
        return None
    for per in _TAZELEME_MS:
        # En kötü kare periyoda yapışık (±%0,5) VE ortalama ona çok yakın
        # (≥%95): yük olsaydı kuyruk periyodu aşardı.
        if abs(worst - per) / per <= 0.005 and avg >= per * 0.95:
            return per
    return None


## ── ARAYÜZ DENETİMİ: TEK GÖVDE, İKİ EKRAN ─────────────────────────────────
##
## Oynanış ve menü aynı kuralla denetlenir. Ayrı iki kopya yazmak, birinde
## düzeltilen bir kusurun diğerinde yaşamaya devam etmesi demekti — bu depoda
## tam olarak böyle olmuştu (bkz. `probe()` künyesi: oynanış sondası hiç
## koşmadığı için menü kuralları yıllarca tek gerçek sayıldı).
def _arayuz_denetle(d: dict, key: str, issues: dict, touch_rows: list,
                    np, Image) -> int:
    """Dokunma hedefi + çakışma + kontrast. Döndürdüğü: örtülü metin sayısı."""
    ortulu = 0
    # dokunma hedefleri
    worst: tuple[str, float] | None = None
    for it in d["interactive"]:
        if it.get("occluded"):
            continue      # modal örtü altında — dokunulması beklenmiyor
        dp = min(it["w"], it["h"]) / PX_PER_DP
        if worst is None or dp < worst[1]:
            worst = (it["name"], dp)
        if dp < MIN_TOUCH_DP:
            issues["touch"].append(
                f"{key}/{it['name']} ({it['type']}): "
                f"{it['w']:.0f}×{it['h']:.0f} px = {dp:.0f} dp "
                f"(< {MIN_TOUCH_DP:g} dp)")
    if worst:
        touch_rows.append((key, worst[0], worst[1], len(d["interactive"])))

    # ÇAKIŞMA: dokunma alanını büyütmenin doğal yan etkisi, komşu hedefin üstüne
    # binmektir — üstteki düğüm tıklamayı yer, alttaki o bölgede ÖLÜ olur.
    # Düzeltmenin KENDİSİNİN ürettiği hata sınıfı olduğu için denetlenir.
    #
    # ORAN eşiği, çıplak kesişim DEĞİL: liste üstünde yüzen ⚙ gibi kasıtlı kalıplar
    # her zaman biraz kesişir (mobilde standart FAB davranışı) ve ham kesişim bunları
    # yanlış-pozitif olarak bildiriyordu. Asıl hata, alttaki hedefin KAYDA DEĞER bir
    # kısmının yenmesidir. Ağaç sırası = çizim sırası → sonraki indeks ÜSTTEDİR.
    iv = d["interactive"]
    for i in range(len(iv)):
        for j in range(i + 1, len(iv)):
            under, over = iv[i], iv[j]     # j sonra eklendi → üstte
            ox = (min(under["x"] + under["w"], over["x"] + over["w"])
                  - max(under["x"], over["x"]))
            oy = (min(under["y"] + under["h"], over["y"] + over["h"])
                  - max(under["y"], over["y"]))
            if ox <= 2.0 or oy <= 2.0:
                continue
            lost = (ox * oy) / max(1.0, under["w"] * under["h"])
            if lost > 0.25:
                issues["touch"].append(
                    f"{key}: {over['name']} üstüne binerek {under['name']} "
                    f"hedefinin %{lost * 100:.0f}'ini yiyor")

    # kontrast
    if d["_shot"]:
        img = np.asarray(Image.open(d["_shot"]).convert("RGB"))
        olculen = 0
        for t in d["texts"]:
            if t.get("occluded"):
                ortulu += 1
                continue   # modal örtü altında — okunması beklenmiyor
            cr = contrast_of_rect(img, t)
            if cr is None:
                continue
            olculen += 1
            need = (MIN_CONTRAST_LARGE if t.get("font_size", 0) >= LARGE_TEXT_PX
                    else MIN_CONTRAST)
            if cr < need:
                # İKİ HANE: tek hane ile sınırdaki bir değer "4.5:1 (gerekli
                # 4.5:1)" diye basılıyor ve bulgu KENDİ KENDİNİ hatalı
                # gösteriyor — oysa ölçüm 4,47 gibi bir sayı.
                issues["contrast"].append(
                    f"{key}/{t['name']} \"{t['text'][:22]}\": "
                    f"{cr:.2f}:1 (gerekli {need:g}:1)")
        # ── SIFIR ÖLÇÜM "TEMİZ" DEĞİLDİR ──────────────────────────
        # Boş sonda için zaten bir koruma var (yukarıda); ama sahne
        # metinle DOLUYKEN hepsi "örtülü" işaretlenirse denetim yine
        # hiçbir şey ölçmez ve yine ✓ basar. GERÇEK OLAY: `ScreenGlow`
        # tam ekran, görünmez bir ColorRect; eski örtü kuralı onu modal
        # karartma sanıyordu → bibo-market menüsünde 8 metnin 8'i
        # atlandı ve kontrast kapısı BOŞ KÜME üzerinden yeşil verdi.
        # Üç oyun (bash · market · tumble) bu overlay'i kullanıyor.
        # Körlük, bulgusuzluktan ayırt edilebilir olmalı.
        if d["texts"] and olculen == 0:
            issues["contrast"].append(
                f"{key}: {len(d['texts'])} metnin HEPSİ ölçüm dışı kaldı "
                f"(örtülü/okunamaz) — kontrast denetimi bu sahnede "
                f"hiçbir şey ölçmedi; 'temiz' sayılmaz")
    return ortulu


def run(only: str, skip_probe: bool, repeat: int = 3) -> int:
    import numpy as np
    from PIL import Image

    issues: dict[str, list[str]] = {"perf": [], "touch": [], "contrast": [],
                                    "audio": [], "assets": []}
    perf_rows: list[tuple[str, float, float, float, int, int, float, float]] = []
    occluded = 0
    noisy: list[str] = []
    touch_rows: list[tuple[str, str, float, float]] = []

    # ── ISINMA SÜRÜKLENMESİ KALİBRASYONU ─────────────────────────────────
    # Tek bir sahnenin KOŞULARI arasındaki gürültü zaten yakalanıyor
    # (`spread`), ama TARAMA BOYUNCA yukarı sürüklenme yakalanmıyordu — ve o
    # sürüklenme sistematik: `PROBE_TARGETS` sırası sabit, ağır bibo oyunları
    # hep SONDA, yani hep en ısınmış hâlde ölçülüyorlar.
    # ÖLÇÜLDÜ (2026-10-03): bibo-bash'e hiç dokunulmamışken iki tarama arasında
    # 8,32 → 13,38 ms okudu (+%61). Yani tablonun mutlak sayıları, sahnenin
    # maliyeti kadar makinenin o andaki durumunu da anlatıyor.
    # Çare: İLK hedef, taramanın SONUNDA bir kez daha ölçülür. Aynı sahnenin
    # baştaki ve sondaki okuması arasındaki fark, tablonun şişme payıdır.
    kalib_anahtar = ""
    kalib_ilk = 0.0
    kalib_proje = ""
    kalib_sahne = ""

    if not skip_probe:
        for project, scene in PROBE_TARGETS:
            key = f"{Path(project).name}/{scene or 'main'}"
            if only and only.lower() not in key.lower():
                continue
            # PERF İÇİN N KOŞUNUN EN DÜŞÜĞÜ — tek koşu GEÇERSİZ.
            # ÖLÇÜLDÜ: aynı sahnenin ardışık koşuları arasında %40–80 fark var
            # (Match3 4.04→5.65 ms, Hearts 3.23→5.80 ms) ve diziler boyunca YUKARI
            # sürükleniyor (ısınma + arka arkaya Godot başlatmanın yükü). Tek koşuyla
            # "3.6 ms" demek, aynı sahne için 5.8 ms de diyebileceğim anlamına gelir.
            # En düşük değer, en az çekişmeli koşudur ve gerçek maliyete en yakın olanıdır
            # — perf ölçümünde standart yaklaşım budur.
            runs = []
            d = None
            for _i in range(max(1, repeat)):
                if _i:
                    # SOĞUMA: ardışık Godot başlatmaları makineyi ısıtıyor ve ölçüm koşu
                    # boyunca YUKARI sürükleniyor (ölçüldü: 4.04 → 5.65 ms, 4 koşuda %40).
                    # Kısa bir ara sürüklenmeyi azaltır; en-düşük seçimiyle birlikte
                    # kalan gürültüyü de büyük ölçüde eler.
                    time.sleep(2.0)
                r = probe(project, scene)
                if r is None:
                    continue
                runs.append(r)
                if d is None or r["perf"]["avg_ms"] < d["perf"]["avg_ms"]:
                    d = r
            if d is None:
                issues["perf"].append(f"{key}: sonda çalışmadı")
                continue
            spread = 0.0
            if len(runs) > 1:
                ms = [r["perf"]["avg_ms"] for r in runs]
                spread = (max(ms) - min(ms)) / max(0.001, min(ms))
            # BOŞ SONDA = HATA, "temiz" DEĞİL.
            # GERÇEK OLAY: yeni bir `class_name` eklendi ama proje yeniden içe aktarılmadı;
            # sınıf çözülemeyince main.gd derlenemedi ve OYUN TAMAMEN AÇILMADI. Sonda yine
            # de çalıştı, hiç etiket/düğme bulamadı ve rapor "0 bulgu → PASS" dedi.
            # Yani en ağır arıza en temiz sonucu üretiyordu. Ölçülecek bir şey bulunamaması
            # artık açıkça bulgudur.
            if not d["texts"] and not d["interactive"]:
                issues["perf"].append(
                    f"{key}: sahnede HİÇ arayüz öğesi yok — büyük olasılıkla betik "
                    f"derlenmedi ya da sahne açılmadı (boş sonda 'temiz' sayılmaz)")
                continue
            p = d["perf"]
            head = FRAME_BUDGET_MS / max(0.001, p["avg_ms"])
            perf_rows.append((key, p["avg_ms"], p["p95_ms"], head,
                              p["draw_calls"], p["node_count"], spread,
                              float(p.get("worst_ms", 0.0))))
            if kalib_anahtar == "":
                kalib_anahtar, kalib_ilk = key, float(p["avg_ms"])
                kalib_proje, kalib_sahne = project, scene
            # GÜVEN FARKINDALIĞI: yayılım büyükse hüküm VERME.
            # ÖLÇÜLDÜ: tam tarama sırasında aynı sahnenin koşuları arasında %345'e varan
            # fark oluşabiliyor (Hearts). Böyle bir ölçümden "telefonda riskli" sonucu
            # çıkarmak, olmayan bir soruna kaynak harcatır — ya da gerçek bir sorunu
            # gürültüye yorup kaçırtır. Güvenilmez ölçüm, bulgu değil UYARIDIR.
            kilit = hiz_sinirina_yapismis(p)
            if spread > 0.25:
                noisy.append(f"{key}: ölçüm gürültülü (yayılım %{spread * 100:.0f}) — "
                             f"hüküm verilmedi; tek başına ölçün "
                             f"(`--only {key.split('/')[-1]} --repeat 5`)")
            elif kilit is not None:
                noisy.append(
                    f"{key}: kare süresi {1000.0 / kilit:.0f} Hz tazelemeye YAPIŞMIŞ "
                    f"(ort {p['avg_ms']:.2f} ms, en kötü {p['worst_ms']:.2f} ms = "
                    f"tam periyot) — ölçülen sayı maliyeti değil SINIRI gösteriyor, "
                    f"gerçek kare maliyeti bilinmiyor; düşük çözünürlük deneyiyle "
                    f"doğrulayın (`QA_RES=320x568`)")
            elif head < MIN_HEADROOM:
                issues["perf"].append(
                    f"{key}: kare {p['avg_ms']:.2f} ms — 60 fps bütçesine yalnız "
                    f"{head:.1f}× pay (< {MIN_HEADROOM:g}×, telefonda riskli)")
            if p["p95_ms"] > p["avg_ms"] * 3.0 and p["p95_ms"] > 4.0:
                issues["perf"].append(
                    f"{key}: takılma — p95 {p['p95_ms']:.2f} ms, ort {p['avg_ms']:.2f} ms")

            # ── MENÜ EKRANI DA DENETLENİR ─────────────────────────────────
            # Perf artık OYNANIŞI ölçüyor (doğrusu bu), ama ana menü de
            # oyuncunun gördüğü gerçek bir ekran; arayüz denetimi dışında
            # kalmamalı. Tek koşu yeter: geometri ve renk koşular arası
            # değişmez, yalnız kare süresi gürültülüdür.
            # SESSİZCE ATLAMA YOK: oynanış sondası için zaten bir "boş sonda
            # = hata" koruması var (yukarıda); menü sondası da aynı kurala
            # tabi, yoksa bu denetim de sessizce yok olabilir — düzelttiğim
            # kusurun aynısını yeni koda yazmış olurdum.
            d_menu = probe(project, scene, play=False)
            if d_menu is None:
                issues["perf"].append(
                    f"{key} (menü): sonda çalışmadı — menü ekranı denetlenmedi")
            elif not d_menu["texts"] and not d_menu["interactive"]:
                issues["perf"].append(
                    f"{key} (menü): menüde HİÇ arayüz öğesi yok — sahne "
                    f"açılmamış olabilir (boş sonda 'temiz' sayılmaz)")
            else:
                occluded += _arayuz_denetle(d_menu, key + " (menü)", issues,
                                            touch_rows, np, Image)

            occluded += _arayuz_denetle(d, key, issues, touch_rows, np, Image)

    # Kalibrasyon: ilk sahne, taramanın sonunda bir kez daha.
    if kalib_anahtar != "" and len(perf_rows) > 1:
        son = probe(kalib_proje, kalib_sahne)
        if son is not None and son["perf"]["avg_ms"] > 0.0 and kalib_ilk > 0.0:
            surukleme = son["perf"]["avg_ms"] / kalib_ilk - 1.0
            if surukleme > 0.15:
                noisy.append(
                    f"TARAMA ŞİŞMİŞ: {kalib_anahtar} başta {kalib_ilk:.2f} ms, "
                    f"sonda {son['perf']['avg_ms']:.2f} ms okudu (+%"
                    f"{surukleme * 100:.0f}) — sahne değişmedi, makine ısındı. "
                    f"Bu oran bir ALT SINIR, tavan değil: kalibrasyon sahnesi "
                    f"listenin en hafifi ve ısınmadan en az etkilenen. Ağır "
                    f"sahneler daha çok şişer (ölçüldü: bibo-bash hiç "
                    f"değişmemişken iki tarama arasında +%62). Tablodaki "
                    f"MUTLAK sayılar karşılaştırma için KULLANILAMAZ; "
                    f"önce-sonra için tek oyunu ayrı ölçün (`--only <oyun>`).")
            else:
                print(f"\n(ısınma kalibrasyonu: {kalib_anahtar} "
                      f"{kalib_ilk:.2f} → {son['perf']['avg_ms']:.2f} ms, "
                      f"sürüklenme %{surukleme * 100:.0f})")

    a_iss, lufs = check_loudness()
    issues["audio"] = a_iss
    for p in PROJECTS:
        issues["assets"] += freshness(p)

    # --- yazdır ---
    if perf_rows:
        # ── EN KÖTÜ KARE DE BASILIR (bulgu DEĞİL, bilgi) ─────────────────
        # Ölçülüyordu ama hiçbir yerde görünmüyordu; takılma denetimi yalnız
        # p95'e bakıyor ve ~240 örnekte TEK bir 143 ms'lik donma p95'in
        # altında kalıyor. Oyuncunun "dondu" dediği şey tam olarak budur.
        # Bulgu YAPILMADI bilerek: tek örnek, bu deponun kendi standardına
        # göre kanıt değildir (bkz. gürültü/yayılım kuralı). Ama gözden
        # saklanmasının da savunması yok — insan görsün, şüphelenirse
        # tekrarlı ölçsün.
        print("\n=== KARE BÜTÇESİ (serbest koşu, vsync kapalı) ===")
        print(f"{'sahne':26} {'en iyi ms':>10} {'yayılım':>8} {'60fps payı':>11} "
              f"{'çizim':>6} {'düğüm':>6} {'en kötü':>9}")
        for k, a, p95, h, dc, nc, sp, w in sorted(perf_rows, key=lambda r: -r[1]):
            flag = "  ⚠" if h < MIN_HEADROOM else ""
            # 5× ortalama VE 60 ms üstü: gözle fark edilen donma eşiği
            wf = " !" if w > max(60.0, a * 5.0) else "  "
            print(f"{k:26} {a:10.2f} {sp*100:7.0f}% {h:10.1f}× {dc:6d} {nc:6d} "
                  f"{w:7.1f}{wf}{flag}")
    if touch_rows:
        print("\n=== EN KÜÇÜK DOKUNMA HEDEFİ (sahne başına) ===")
        for k, n, dp, cnt in sorted(touch_rows, key=lambda r: r[2]):
            flag = "  ⚠" if dp < MIN_TOUCH_DP else ""
            print(f"{k:26} {n:22} {dp:5.0f} dp   ({cnt} etkileşimli){flag}")
    if lufs:
        lo, hi = min(v for _, v in lufs), max(v for _, v in lufs)
        print(f"\n=== SES YÜKSEKLİĞİ === {len(lufs)} parça, "
              f"{lo:.1f} .. {hi:.1f} LUFS (fark {hi - lo:.1f} LU)")

    if noisy:
        print("\nGÜVENİLMEZ ÖLÇÜMLER (hüküm verilmedi):")
        for m in noisy:
            print(f"   - {m}")
    if occluded:
        print(f"\n(modal örtü altında olduğu için atlanan metin: {occluded})")
    total = sum(len(v) for v in issues.values())
    print(f"\n[standart] toplam bulgu = {total}")
    ## ── ÖLÇÜLMEYEN KATEGORİ ✓ BASAMAZ ──────────────────────────────────
    ## `--skip-probe` sonda koşmaz; perf, dokunma ve kontrast hiçbir şey
    ## ölçmez ve eski kod onlara ✓ basıyordu. Bu, bu dosyanın kendi
    ## eklediği "sıfır ölçüm temiz değildir" kuralının ihlaliydi — ve
    ## kuralı yazan ben bir koşuda ona kandım. Araç kendi kuralından muaf
    ## değildir (`STUDYO_STANDARDI` §0 kural 9).
    sondasiz = {"perf", "touch", "contrast"} if skip_probe else set()
    for cat, lst in issues.items():
        if not lst:
            if cat in sondasiz:
                print(f"   {cat:10} — ölçülmedi (--skip-probe)")
            else:
                print(f"   {cat:10} ✓")
            continue
        print(f"   {cat:10} {len(lst)} bulgu")
        for m in lst[:12]:
            print(f"      - {m}")
        if len(lst) > 12:
            print(f"      … +{len(lst) - 12} tane daha")
    kapsam = " (yalnız ses + tazelik — sonda koşmadı)" if skip_probe else ""
    print("[standart] -> " + ("PASS" if total == 0 else "FAIL") + kapsam)
    return 0 if total == 0 else 1


def main() -> int:
    ap = argparse.ArgumentParser(description="Ölçülebilir standart denetimleri")
    ap.add_argument("--only", default="")
    ap.add_argument("--skip-probe", action="store_true")
    ap.add_argument("--repeat", type=int, default=3,
                    help="perf için koşu sayısı; en düşüğü alınır (gürültü %40-80)")
    a = ap.parse_args()
    return run(a.only, a.skip_probe, a.repeat)


if __name__ == "__main__":
    sys.exit(main())
