#!/usr/bin/env python3
"""METİN TAŞMASI — kutusundan çıkan yazıyı on bir oyunda, beş dilde arar.

NEDEN: taşma ölçütü deponun YALNIZ BİR oyununda vardı ve tek bir karta
bakıyordu. Punto değiştiren her değişiklik yedi oyunda kör yapılıyordu —
arayüz kitinin etiket merdivenini bağlamanın önkoşulu bu ağ.

Kullanım:
    python3 tools/qa/tasma.py            # hepsi
    python3 tools/qa/tasma.py bibo-dash  # tek oyun

Ana sahne tek ekran değil: `EKRANLAR` sözlüğündeki oyunlarda ayarlar ·
künye · duraklat · bitiş perdeleri de ayrı koşularla ölçülür (QA_EKRAN).
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from capture import GODOT, REPO  # noqa: E402

# ⚠ LİSTEYE EKLENMEYEN OYUN HİÇ ÖLÇÜLMEZ (2026-11-20'de iki oyun eksikti).
# `payanda` ve `ilmek` bu listede YOKTU: çıplak `python3 tools/qa/tasma.py`
# ikisini de atlıyordu ve çıktıda bunu söyleyen hiçbir satır yoktu.
# "Ölçülmedi" ile "temiz" aynı sessizliği üretiyordu. Aynı sınıf körlük
# bu oturumda `i18n.py`, `magaza.py`, `figureground.py` ve
# `release_gate.py` listelerinde de bulundu — kapsamı ELLE tutulan her
# sözlük bu tuzağı taşıyor. YENİ OYUN EKLEYEN BURAYA DA EKLEMELİ.
OYUNLAR = ["aurora-2048", "bibo-bash", "bibo-dash", "bibo-market",
           "bibo-tumble", "card-royale", "ilmek", "night-hunt",
           "okey-classic", "payanda", "sudoku-mozaik"]

# ── ÖLÇÜLECEK EKRANLAR — ANA SAHNE TEK EKRAN DEĞİL ─────────────────────
#
# Araç yalnız ana sahneyi açıyordu. Oyunların ayarlar · künye · duraklat ·
# bitiş perdeleri `.tscn` DEĞİL, KODLA kuruluyor: menüde o düğümler ağaçta
# hiç yok. Somut boşluk: `games/ilmek` künye perdesinde beş dilli 16
# satırlık gizlilik metni var ve "✓ taşma yok (beş dil)" raporu onu
# KAPSAMIYORDU. Punto ya da çeviri uzasa hiçbir kapı uyarmazdı.
#
# Desen uydurulmadı: `figureground.py` bu sorunu 2026-11-19'da `EKRAN`
# sözlüğü + `QA_EKRAN` ortam değişkeniyle çözdü; `shoot.gd` ve
# `capture.py` de aynı değişkeni okuyor. Oyunun `main.gd::_ready()` onu
# görüp `qa_ekran(ad)` çağırıyor, `tasma.gd` de ağaçta aynı yöntemi
# arayıp bir kez daha çağırıyor (açılmazsa ÖLÇÜLEMEDİ der, sessiz geçmez).
#
# `""` = ana sahne, yani bugünkü davranış.
#
# ── ELLE TUTULAN SÖZLÜK KALDIRILDI (2026-11-20) ────────────────────────
# Liste önce `{"ilmek": [...]}` idi: ilmek dışındaki ON oyunun perdeleri
# yine ölçülmüyordu. Somut boşluk — payanda künyesine yedi satırlık
# gizlilik metni eklendi ve araç yine "✓ taşma yok (beş dil)" dedi; o
# metin ölçülen yerde YOKTU. Yani bu dosyanın yukarıdaki künyesinde
# anlatılan kusur, sözlüğe tek oyun yazılarak yalnız BİR oyunda
# kapatılmıştı.
#
# Bu depoda kapsam sözlükleri defalarca aynı şekilde eskidi (`i18n.py`
# TARGETS üç kez, `run_tests.py` PROJECTS iki kez). Artık liste oyunun
# KENDİ `qa_ekran()` kancasından türetiliyor: yeni ekran eklendiğinde kapı
# kendiliğinden büyür, kimsenin bir sözlüğe satır eklemesi gerekmez.
from ekranlar import ekranlar  # noqa: E402


def ekran_listesi(oyun: str) -> list[str]:
    return [""] + ekranlar(oyun)


def kosu(oyun: str, ekran: str = "") -> tuple[list[str], int]:
    proj = REPO / "games" / oyun
    gecici = proj / "_qa_tasma.gd"
    shutil.copy(Path(__file__).resolve().parent / "tasma.gd", gecici)
    kum = tempfile.mkdtemp(prefix="umuty-tasma-home-")
    js = Path(tempfile.mkdtemp(prefix="umuty-tasma-out-")) / "t.json"
    env = dict(os.environ, HOME=kum, QA_TASMA=str(js), QA_MOBILE="1",
               QA_EKRAN=ekran)
    try:
        subprocess.run(["perl", "-e", "alarm 240; exec @ARGV", "--",
                        str(GODOT), "--path", str(proj), "-s", "res://_qa_tasma.gd"],
                       capture_output=True, text=True, timeout=300, env=env)
    except subprocess.TimeoutExpired:
        return ["SONDA ZAMAN AŞIMI"], 0
    finally:
        gecici.unlink(missing_ok=True)
        Path(str(gecici) + ".uid").unlink(missing_ok=True)
        shutil.rmtree(kum, ignore_errors=True)
    if not js.exists():
        return ["SONDA ÇALIŞMADI — sahne açılmamış olabilir"], 0
    j = json.loads(js.read_text())
    return list(j.get("bulgular", [])), int(j.get("olculen", 0))


def main() -> int:
    # ⚠ `--only` SESSİZCE YOK SAYILIYORDU. Eski satır tire ile başlayan her
    # argümanı atıyordu; `--only ilmek` yalnız "ilmek" konumsal olarak
    # kaldığı için TESADÜFEN çalışıyordu. `--only=ilmek` yazan biri bütün
    # oyunları ölçtüğünü sanırdı. Bilinmeyen bayrak artık GÜRÜLTÜLÜ
    # patlıyor: sessizce yanlış şeyi ölçmektense durmak iyidir.
    argv = sys.argv[1:]
    hedef: list[str] = []
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == "--only" and i + 1 < len(argv):
            hedef.append(argv[i + 1])
            i += 2
            continue
        if a.startswith("--only="):
            hedef.append(a.split("=", 1)[1])
            i += 1
            continue
        if a.startswith("-"):
            print("tasma.py: bilinmeyen bayrak %r\n"
                  "kullanım: tasma.py [oyun ...] | tasma.py --only <oyun>" % a)
            return 2
        hedef.append(a)
        i += 1
    bilinmeyen = [h for h in hedef if h not in OYUNLAR]
    if bilinmeyen:
        print("tasma.py: tanınmayan oyun %s\ntanımlı: %s"
              % (", ".join(bilinmeyen), " · ".join(OYUNLAR)))
        return 2
    hedef = hedef or OYUNLAR
    toplam = 0
    olculen = 0
    bos: list[str] = []
    for oyun in hedef:
        print(f"\n── {oyun} ──")
        # ⚠ HANGİ EKRANIN ÖLÇÜLDÜĞÜ ÇIKTIDA GÖRÜNMELİ. Etiketsiz "taşma
        # yok" satırı, altı ekranı da ölçmüş olsa bile hangisini kapsadığını
        # söylemez; bu araç tam o belirsizlik yüzünden kapsama boşluğu
        # taşıyordu.
        for ekran in ekran_listesi(oyun):
            ad = ekran or "ana"
            b, yazi = kosu(oyun, ekran)
            olculen += 1
            if not b:
                # ⚠ SIFIR YAZI ÖLÇÜLDÜYSE BU BİR ONAY DEĞİL (2026-11-22).
                # "✓ taşma yok" ile "bakacak bir şey bulamadım" aynı satırı
                # paylaşamaz. Ölçüldü: night-hunt `donatim` ekranında 119
                # görünür yazı var ama 112'si KIRPAN bir kabın içinde
                # (kırpma bilinçli karardır, atlanır) ve 7'sinin hiç kutu
                # atası yok; araç sıfır yazı ölçüp "✓ taşma yok" diyordu.
                # Aynı oyunun ana ekranında ise ekranda tek bir yazı var.
                # Sayı artık her satırda; boş yeşil diye bir şey kalmadı.
                if yazi == 0:
                    print(f"  ⚠ {ad}: ÖLÇÜLMEDİ — 0 yazı ölçüldü "
                          f"(kırpan kap ya da kutu atası olmayan metin)")
                    bos.append(f"{oyun}/{ad}")
                else:
                    print(f"  ✓ {ad}: taşma yok ({yazi} yazı, beş dil)")
                continue
            toplam += len(b)
            for s in b[:14]:
                print(f"  ✗ {ad}: {s}")
            if len(b) > 14:
                print(f"  … +{len(b) - 14} tane daha ({ad})")
    print(f"\n[tasma] {olculen} ekran koşusu · toplam {toplam} bulgu")
    if bos:
        print(f"[tasma] ⚠ {len(bos)} ekranda HİÇ yazı ölçülmedi: {' · '.join(bos)}")
        print("[tasma]   bu ekranlarda 'taşma yok' demek DEĞİL, 'ölçemedim' demektir")
    print("[tasma] -> " + ("TEMİZ" if toplam == 0 else "DIKKAT"))
    return 1 if toplam else 0


if __name__ == "__main__":
    raise SystemExit(main())
