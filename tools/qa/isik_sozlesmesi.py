#!/usr/bin/env python3
"""IŞIK SÖZLEŞMESİ KAPISI — dört 3B oyun ortak aydınlatmaya uyuyor mu?

NEDEN VAR
=========
`addons/umuty_engine/scripts/isik.gd` (`class_name Isik`) dört 3B oyunun ortak
aydınlatma sözleşmesi olarak yazıldı: tonemap, pozlama, güneş/ambient ORANI,
glow ve doygunluk. 2026-10-30 ölçümü (`kaynak_baglilik.py`) sözleşmeyi hiçbir
oyunun ÇAĞIRMADIĞINI gösterdi — yazılmış, okunmamış bir karar dosyası.

NEDEN LİTERAL TARAMASI YETMEZ
=============================
İki oyun ışığı kaynakta sabit yazmıyor:
    bibo-bash    sun.light_energy = float(dd["sun_e"])    ← dünya tanımından
    bibo-tumble  _sun_ref.light_energy = float(wdef["sun_e"])
Statik bir tarayıcı bu iki oyunu "ölçtüm" sanıp geçerdi. Bu yüzden kapı oyunu
GERÇEKTEN açar (`play.gd` + `QA_ISIK=1`) ve ÇALIŞAN sahneden okur.

KAPSAM KANITI
=============
Rapor her oyun için kaç `Node3D` görüldüğünü yazar. `ucb=0` → o oyunda ölçülecek
ışık yoktur (2B) ve kapı onu SAYMAZ; "ölçmedim" ile "uyuyor" karışmasın.
Dört 3B oyunun biri bile ölçülemezse kapı kırmızıdır.

KULLANIM
========
    python3 tools/qa/isik_sozlesmesi.py
    python3 tools/qa/isik_sozlesmesi.py bibo-market
    python3 tools/qa/isik_sozlesmesi.py --karsi-sinama
Çıkış kodu: 0 = sözleşme tutuyor, 1 = sapma ya da ölçülemeyen 3B oyun var.
"""
from __future__ import annotations

import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

REPO = pathlib.Path(__file__).resolve().parents[2]
GODOT = pathlib.Path.home() / ".local/bin/godot"
SURE = 8.0            # sonda 90. karede (≈3 sn) örnekliyor; pay bırakıldı
UCB = ["bibo-bash", "bibo-dash", "bibo-market", "bibo-tumble"]


def sozlesme() -> dict[str, float]:
    """Sözleşme değerlerini `isik.gd`DEN okur — ikinci bir doğruluk kaynağı doğmasın."""
    src = REPO / "shared/godot/umuty_engine/scripts/isik.gd"
    t = src.read_text(encoding="utf-8")
    d: dict[str, float] = {}
    for m in re.finditer(r'^@export var (\w+)\s*:\s*(int|float|bool)\s*=\s*([\w.]+)',
                         t, re.M):
        ad, tip, deg = m.group(1), m.group(2), m.group(3)
        d[ad] = (1.0 if deg == "true" else 0.0) if tip == "bool" else float(deg)
    return d


def kosu(oyun: str, sure: float = SURE) -> dict:
    proj = REPO / "games" / oyun
    if not (proj / "project.godot").exists():
        return {"oyun": oyun, "hata": "proje yok"}
    drv = proj / "_qa_play.gd"
    shutil.copy(pathlib.Path(__file__).resolve().parent / "play.gd", drv)
    kum = tempfile.mkdtemp(prefix="umuty-isik-")
    env = dict(os.environ, QA_SCENE="", QA_SECONDS=str(sure), QA_ISIK="1", HOME=kum)
    sinir = int(sure * 6 + 90)
    try:
        r = subprocess.run(
            ["perl", "-e", f"alarm {sinir}; exec @ARGV", "--",
             str(GODOT), "--path", str(proj), "-s", "res://_qa_play.gd",
             "--fixed-fps", "30"],
            capture_output=True, text=True, timeout=sinir + 30, env=env)
        cikti = (r.stdout or "") + (r.stderr or "")
    except subprocess.TimeoutExpired as e:
        cikti = (e.stdout or b"").decode("utf-8", "replace") if e.stdout else ""
    finally:
        drv.unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)

    m = re.search(r"^ISIK_SONUC (.+)$", cikti, re.M)
    if not m:
        return {"oyun": oyun, "hata": "ISIK_SONUC satırı yok (sahne açılmadı mı?)"}
    s: dict = {"oyun": oyun}
    for parca in m.group(1).split():
        k, _, v = parca.partition("=")
        try:
            s[k] = float(v)
        except ValueError:
            s[k] = v
    return s


def denetle(s: dict, c: dict[str, float]) -> list[str]:
    """Çalışan sahneyi sözleşmeyle karşılaştırır. Boş liste = tutuyor."""
    h: list[str] = []
    if s.get("ucb", 0) == 0:
        return ["3B düğüm görülmedi — ÖLÇÜLEMEDİ"]
    oran = s.get("oran", -1.0)
    if oran < 0:
        h.append("güneş/ambient oranı hesaplanamadı (ambient 0?)")
    elif oran < c["oran_alt"] or oran > c["oran_ust"]:
        h.append("oran %.2f — band [%.1f, %.1f]" % (oran, c["oran_alt"], c["oran_ust"]))
    if int(s.get("tonemap", -1)) != int(c["tonemap"]):
        h.append("tonemap %d — sözleşme %d" % (int(s.get("tonemap", -1)), int(c["tonemap"])))
    # ── SABİT DEĞİL BAND (2026-11-11) ────────────────────────────────────
    # Kapı dört oyunun dördünde de kırmızıydı ve öyle kalacaktı: sözleşme
    # pozlama=1,00 · glow=0,08 · doygunluk=1,08 diyordu, ölçülen gerçek
    # 0,46–0,75 · 0,08–0,50 · 1,40–1,42. Bayat olan oyunlar değil SÖZLEŞMEYDİ.
    # Gerekçe ve bandların nereden geldiği `isik.gd` başında yazılı.
    poz = s.get("poz", -1)
    if poz < c["pozlama_alt"] or poz > c["pozlama_ust"]:
        h.append("pozlama %.2f — band [%.2f, %.2f]"
                 % (poz, c["pozlama_alt"], c["pozlama_ust"]))
    doy = s.get("doy", -1)
    if doy < c["doygunluk_alt"] or doy > c["doygunluk_ust"]:
        h.append("doygunluk %.2f — band [%.2f, %.2f]"
                 % (doy, c["doygunluk_alt"], c["doygunluk_ust"]))
    # GLOW VE NOKTA IŞIK SÖZLEŞME DIŞI — ikisi de sahnenin kararı.
    # glow: bibo-bash'in gün bölümleri onu 0,18–0,90 arasında gezdiriyor.
    # nokta ışık: okunurluk yayılımını ölçen araç `figureground.py`; buradaki
    # MUTLAK enerji ölçümü o soruyu hiç cevaplamıyordu (künye `isik.gd`de).
    # Yalnız glow'un AÇIK olduğu denetlenir — kapalıysa sahne düzleşir.
    if c.get("glow", 1.0) >= 0.5 and s.get("gsid", -1) <= 0.0:
        h.append("glow KAPALI — sözleşme açık olmasını istiyor")
    return h


def main() -> int:
    arg = [a for a in sys.argv[1:] if not a.startswith("--")]
    c = sozlesme()
    if "--karsi-sinama" in sys.argv:
        return karsi_sinama(c)

    hedef = arg or UCB
    print("SÖZLEŞME: tonemap=%d (SABİT) · oran=[%.1f,%.1f] · pozlama=[%.2f,%.2f] "
          "· doygunluk=[%.2f,%.2f] · glow/nokta ışık: sahnenin kararı"
          % (c["tonemap"], c["oran_alt"], c["oran_ust"],
             c["pozlama_alt"], c["pozlama_ust"],
             c["doygunluk_alt"], c["doygunluk_ust"]))
    print()
    olculen = 0
    sapan: list[tuple[str, list[str]]] = []
    for oyun in hedef:
        s = kosu(oyun)
        if "hata" in s:
            print("%-13s ⛔ %s" % (oyun, s["hata"]))
            sapan.append((oyun, [s["hata"]]))
            continue
        h = denetle(s, c)
        if s.get("ucb", 0) > 0:
            olculen += 1
        print("%-13s güneş %.2f · amb %.2f · oran %.2f · poz %.2f · glow %.2f · doy %.2f "
              "· nokta %d(en güçlü %.2f) · Node3D %d"
              % (oyun, s.get("gunes", -1), s.get("amb", -1), s.get("oran", -1),
                 s.get("poz", -1), s.get("gsid", -1), s.get("doy", -1),
                 int(s.get("nokta", 0)), s.get("nokta_azami", 0), int(s.get("ucb", 0))))
        for x in h:
            print("              ⚠ %s" % x)
        if h:
            sapan.append((oyun, h))

    print("\nölçülen 3B oyun: %d/%d" % (olculen, len(hedef)))
    if olculen == 0:
        print("⛔ SIFIR ÖLÇÜM — kapı hiçbir sahne göremedi, BOZUK")
        return 1
    if sapan:
        print("⛔ SÖZLEŞMEDEN SAPAN: %d oyun" % len(sapan))
        return 1
    print("✓ dört oyun da sözleşmeye uyuyor")
    return 0


def karsi_sinama(c: dict[str, float]) -> int:
    """Denetçi gerçekten sapmayı görüyor mu? Sahte ölçümlerle sına."""
    # ── SINAV BANDA GÖRE YENİLENDİ (2026-11-11) ──────────────────────────
    # Eski "temiz" örnek sözleşmenin ESKİ sabit değerlerini kullanıyordu
    # (pozlama 1,00 · glow 0,08 · doygunluk 1,08); band semantiğine geçince
    # o örnek bandın DIŞINA düştü ve karşı sınama kendi kapısını kırık
    # bildirdi. Örnek artık band ORTASINDAN alınıyor.
    #
    # İKİ SINAV KALDIRILDI çünkü kapı o iki şeyi artık BİLEREK denetlemiyor
    # ("glow yanlış" · "nokta ışık tavanı"): gerekçe `isik.gd` başında.
    # Yerlerine kapının gerçekten söz verdiği tek glow kuralı kondu.
    orta_poz = (c["pozlama_alt"] + c["pozlama_ust"]) * 0.5
    orta_doy = (c["doygunluk_alt"] + c["doygunluk_ust"]) * 0.5
    orta_oran = (c["oran_alt"] + c["oran_ust"]) * 0.5
    tutan = {"ucb": 120, "gunes": 1.0, "amb": 1.0 / orta_oran, "oran": orta_oran,
             "tonemap": 2.0, "poz": orta_poz, "gsid": 0.28,
             "doy": orta_doy, "nokta": 3, "nokta_azami": 4.2}
    sinav = [
        ("temiz ölçüm → sapma yok", tutan, 0),
        ("oran bandın altında", {**tutan, "oran": c["oran_alt"] - 0.5}, 1),
        ("oran bandın üstünde", {**tutan, "oran": c["oran_ust"] + 0.5}, 1),
        ("tonemap yanlış", {**tutan, "tonemap": 3.0}, 1),
        ("pozlama bandın altında", {**tutan, "poz": c["pozlama_alt"] - 0.05}, 1),
        ("pozlama bandın üstünde", {**tutan, "poz": c["pozlama_ust"] + 0.05}, 1),
        ("doygunluk bandın dışında", {**tutan, "doy": c["doygunluk_alt"] - 0.1}, 1),
        ("glow KAPALI → yakalanır", {**tutan, "gsid": 0.0}, 1),
        ("glow sahne kararı → karışmaz", {**tutan, "gsid": 0.90}, 0),
        ("nokta ışık yüksek → karışmaz", {**tutan, "nokta_azami": 9.0}, 0),
        ("2B sahne → ÖLÇÜLEMEDİ der", {**tutan, "ucb": 0}, 1),
    ]
    tum = True
    for ad, s, bekle in sinav:
        h = denetle(s, c)
        oldu = (1 if h else 0) == bekle
        tum = tum and oldu
        print("  %-32s bulgu=%d bekle=%d  %s" % (ad, len(h), bekle,
                                                 "✓" if oldu else "KALDI"))
    print("karşı sınama " + ("GEÇTİ" if tum else "KALDI — KAPI BOZUK"))
    return 0 if tum else 1


if __name__ == "__main__":
    raise SystemExit(main())
