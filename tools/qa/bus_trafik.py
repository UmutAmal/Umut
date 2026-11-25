#!/usr/bin/env python3
"""BUS TRAFİĞİ KAPISI — hangi ses bus'ı GERÇEKTEN ses taşıyor?

NEDEN AYRI BİR KAPI: `default_bus_layout.tres` altı bus tanımlıyor ve
`bus.py --kapi` her kategorinin hedef LUFS'unda olduğunu söylüyor. İkisi de
bus'ın VAR olduğunu ölçer, KULLANILDIĞINI değil. 2026-10-23'e kadar dört bus
(Ambiyans · Jingle · UI · Vox) tanımlıydı ve HİÇBİRİ ses taşımıyordu: bütün
oynatıcılar "Music" ya da "SFX"e gidiyordu. İki kapı da yeşildi.

Bu araç oyunu GERÇEKTEN oynar (`play.gd`, gerçek girdi hattı) ve her karede
çalan oynatıcıları tarar. Rapor hem bus başına örnek sayısını hem de KAÇ
oynatıcının tarandığını yazar — sıfır örnekle "temiz" demek mümkün olmasın.

Kullanım:
    python3 tools/qa/bus_trafik.py                 # sekiz oyun
    python3 tools/qa/bus_trafik.py bibo-market     # tek oyun
    python3 tools/qa/bus_trafik.py --kapi          # çıkış kodu
"""
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

REPO = pathlib.Path(__file__).resolve().parents[2]
GODOT = pathlib.Path.home() / ".local/bin/godot"
SURE = 22.0          # saniye — ses tetikleyen eylemlerin oluşmasına yeter

# Oyun → açılacak sahne (boş = main_scene). Kart oyunlarında menü sessizdir.
SAHNE = {"card-royale": "Klondike"}


def kosu(oyun: str, sure: float = SURE) -> dict:
    proj = REPO / "games" / oyun
    if not (proj / "project.godot").exists():
        return {"oyun": oyun, "hata": "proje yok"}
    drv = proj / "_qa_play.gd"
    shutil.copy(pathlib.Path(__file__).resolve().parent / "play.gd", drv)
    kum = tempfile.mkdtemp(prefix="umuty-bus-")
    env = dict(os.environ, QA_SCENE=SAHNE.get(oyun, ""), QA_SECONDS=str(sure),
               QA_BUS="1", HOME=kum)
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

    s = {"oyun": oyun, "satir": [], "bos": -1, "yok": -1, "ornek": 0,
         "uyum": 0, "uyumsuz": -1, "taban_sapan": []}
    icinde = False
    for l in cikti.splitlines():
        if l.startswith("=== BUS TRAFİĞİ"):
            icinde = True
        elif l.startswith("BUS_SEVIYE_ILK "):
            s["taban_sapan"] = _taban_sapmasi(oyun, l[len("BUS_SEVIYE_ILK "):])
            if icinde:
                s["satir"].append(l)
        elif icinde and l.startswith("BUS_SONUC"):
            for p in l.split()[1:]:
                k, _, v = p.partition("=")
                s[{"bos": "bos", "yok": "yok", "ornek": "ornek"}.get(k, k)] = int(v)
            icinde = False
        elif icinde:
            s["satir"].append(l)
    if s["bos"] < 0:
        s["hata"] = "sonda rapor üretmedi"
    return s


def _duzen_taban(oyun: str) -> dict:
    """`default_bus_layout.tres`teki volume_db değerleri."""
    lay = REPO / "games" / oyun / "default_bus_layout.tres"
    if not lay.is_file():
        return {}
    txt = lay.read_text(encoding="utf-8")
    out = {}
    # ── `&?` ŞART: Godot StringName'i `&"X"` olarak yazıyor ────────────────
    #
    # 2026-11-08: bu oturumda yapılan dışa aktarmalar sırasında Godot sekiz
    # oyunun `default_bus_layout.tres` dosyasını da yeniden serileştirdi ve
    # `bus/1/name = "SFX"` satırları `bus/1/name = &"SFX"` oldu. Kalıp eski
    # biçimi arıyordu, yani düzen BOŞ okundu — sonuç 14 SAHTE kusur
    # ("düzende OLMAYAN bus'a yazıyor ... Düzendekiler: " ve liste boş).
    #
    # Bu, deponun en sık kusur sınıfının bir örneği daha: ölçüt çözümün bir
    # biçimini tanıyıp ötekini kusur sayıyor. Üstelik yön tehlikeli olabilirdi
    # — düzen boş okunsaydı ve denetim "listede yoksa SORUN DEĞİL" yönünde
    # yazılmış olsaydı, kapı sessizce yeşil kalırdı.
    for i, ad in re.findall(r'bus/(\d+)/name = &?"([^"]+)"', txt):
        m = re.search(rf"bus/{i}/volume_db = (-?[\d.]+)", txt)
        out[ad] = float(m.group(1)) if m else 0.0
    return out


def _taban_sapmasi(oyun: str, satir: str) -> list:
    """Çalışma anındaki bus seviyeleri düzendeki ölçülmüş tabanla uyuşuyor mu?

    ⚠ NEDEN GEREKLİ: sonda bu iki satırı 2026-10-23'ten beri BASIYORDU ama
    kimse karşılaştırmıyordu — gözle bakılıyordu. Yani `SesSeviye`'nin asıl
    vaadi ("kaydırıcı tabanı silmez") otomatik olarak hiç denetlenmiyordu.

    Kaydırıcıların varsayılanı 1.0 değil (müzik 0.6-0.7, efekt 0.9), bu yüzden
    Music ve SFX'te sapma BEKLENİR. Denetlenen, kaydırıcının DOKUNMADIĞI alt
    bus'lar: Ambiyans · Jingle · UI · Vox düzendeki değerinde olmalı.
    """
    taban = _duzen_taban(oyun)
    if not taban:
        return []
    sapan = []
    for parca in satir.split():
        ad, _, deger = parca.partition("=")
        if ad in ("Master", "Music", "SFX") or ad not in taban:
            continue
        if deger.endswith("(sessiz)"):
            deger = deger[: -len("(sessiz)")]
        try:
            v = float(deger)
        except ValueError:
            continue
        if abs(v - taban[ad]) > 0.15:
            sapan.append(f"{ad}: çalışma {v:+.1f} ≠ düzen {taban[ad]:+.1f}")
    return sapan


def main() -> int:
    arg = [a for a in sys.argv[1:] if not a.startswith("--")]
    oyunlar = arg or [g.name for g in sorted((REPO / "games").iterdir())
                      if g.is_dir() and g.name != "Eski" and (g / "project.godot").exists()]
    kapi = "--kapi" in sys.argv
    kotu = 0
    for o in oyunlar:
        s = kosu(o)
        print(f"### {o}")
        if "hata" in s:
            print(f"  ⚠ {s['hata']}")
            kotu += 1
            continue
        for l in s["satir"]:
            print(l)
        # ÖLÇÜT: yanlış bus'a atanan oynatıcı yok · düzende olmayan bus'a yazan
        # yok · hiç oynatıcı almayan bus yok · ve en az bir atama ÖLÇÜLDÜ.
        # Son şart olmazsa boş bir koşu "TEMİZ" derdi.
        # ÖLÇÜT: yanlış bus'a atanan oynatıcı yok · düzende olmayan bus'a yazan
        # yok · ve en az bir atama ÖLÇÜLDÜ (son şart olmazsa boş bir koşu
        # "TEMİZ" derdi — "kapı yeşil ama sıfır şey ölçüldü" tuzağı).
        #
        # "Hiç oynatıcı almayan bus" KAPIYA DAHİL DEĞİL: oyunların çoğu vokal
        # ve zincir oynatıcısını ilk kullanımda kuruyor, 22 saniyelik rastgele
        # oturum her kategoriye ulaşmıyor. Bilgi olarak yazdırılır.
        # ⚠ `uyum` SAYACI ÇALMAYAN OYNATICIYI DA SAYAR (atama doğruluğu çalmadan
        # ölçülebilir, bu kasıtlı). Ama tek başına ölçüt yapılırsa kapı HİÇ SES
        # ÇALMADAN yeşil yanar: oyun açılır, havuzlar kurulur, hiçbir şey
        # çalmaz, `uyum` binlerce olur. `ornek > 0` bunu kapatır.
        for x in s["taban_sapan"]:
            print(f"  ⚠ TABAN EZİLMİŞ  {x}")
        durum = "TEMİZ" if (s["uyumsuz"] == 0 and s["yok"] == 0
                            and s["uyum"] > 0 and s["ornek"] > 0
                            and not s["taban_sapan"]) else "KIRMIZI"
        if durum == "KIRMIZI":
            kotu += 1
        print(f"  → uyumsuz={s['uyumsuz']} uyumlu={s['uyum']} "
              f"taban_sapan={len(s['taban_sapan'])} "
              f"atanmamış_bus={s['bos']} yok_bus={s['yok']} çalma={s['ornek']}  {durum}\n")
    print(f"sonuç: {len(oyunlar) - kotu}/{len(oyunlar)} temiz")
    return (1 if kotu else 0) if kapi else 0


if __name__ == "__main__":
    raise SystemExit(main())
