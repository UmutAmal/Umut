#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-dash GÜÇ KATALOĞU — 4'ten 12'ye.

## NEDEN BU EKSEN

Bir güç, koşuya bir SÜRE İÇİN başka bir kural getirir. "+%20 puan" bir güç
değil, bir çarpandır; oyuncu onu aldığında oynayışı değişmez. Bu yüzden 12
gücün her biri farklı bir FİİLE karşılık geliyor:

    çörekler sana gelir · bir vuruşu yutar · üstünden uçarsın ·
    puanı ikiye katlar · zamanı yavaşlatır · içinden geçersin ·
    çörek yağar · engel sana dokunmaz · daha yükseğe zıplarsın ·
    şeridin boşalır · can verir · coşkuyu doldurur

Sekizi yeni; hepsi oyunda ZATEN VAR OLAN bir mekaniğe bağlanıyor
(`_zaman` yavaşlatma kapısı, `_atilim_t` atılım, `fever`/`buzz`, `player.hp`,
`player.start_flight`). Var olmayan bir mekanik için güç uydurmak, veride
duran ama oyunda hiçbir şey yapmayan bir alan üretmek olurdu — bu depoda
`yetenek.gd` tam olarak öyle ölü kalmıştı.

## KAP

12 güç katalogda ama bir koşuda hepsi düşmez. Her segmentte en çok bir güç
doğar ve havuz BÖLGEYE göre daralır: her bölge 5-6 güç taşır. Böylece bölge
kendi ritmini öğretir ve oyuncu "bu bölgede ne düşer" bilgisini kurar.

Nadirlik de kap: güçlü olanlar (roket, atılım, coşku) daha seyrek düşer.
"""

import json
import os

CIKTI = os.path.join(os.path.dirname(__file__), "..", "..",
                     "games", "bibo-dash", "data", "content", "gucler.json")

# etki: main.gd'nin `match` ettiği anahtar — KİMLİK DEĞİL DAVRANIŞ.
# Yeni güç eklemek için main.gd'ye tek bir `match` kolu yazmak yeter.
GUCLER = [
    {"id": "miknatis", "ad": "Mıknatıs", "etki": "miknatis", "sure": 8.0,
     "renk": "#57E3FF", "nadirlik": 1.0,
     "mesaj": "MIKNATIS! Çörekler sana koşuyor",
     "fiil": "çörekler sana gelir"},
    {"id": "kalkan", "ad": "Kalkan", "etki": "kalkan", "sure": 0.0,
     "renk": "#7CF5A0", "nadirlik": 1.0,
     "mesaj": "KALKAN! Bir vuruş bedava",
     "fiil": "bir vuruşu yutar"},
    {"id": "roket", "ad": "Roket", "etki": "ucus", "sure": 5.0,
     "renk": "#FF9E4A", "nadirlik": 0.55,
     "mesaj": "ROKET! Sokağın üstündesin",
     "fiil": "üstünden uçarsın"},
    {"id": "cift_puan", "ad": "Çift Puan", "etki": "cift_puan", "sure": 10.0,
     "renk": "#FFD166", "nadirlik": 1.0,
     "mesaj": "ÇİFT PUAN! Her metre iki sayıyor",
     "fiil": "puanı ikiye katlar"},
    # ── YENİ SEKİZ ────────────────────────────────────────────────────────
    {"id": "yavaslat", "ad": "Ağır Çekim", "etki": "yavaslat", "sure": 4.0,
     "renk": "#B58CFF", "nadirlik": 0.75, "olcek": 0.62,
     "mesaj": "AĞIR ÇEKİM! Her şey yavaşladı",
     "fiil": "zamanı yavaşlatır"},
    {"id": "atilim", "ad": "Atılım", "etki": "atilim", "sure": 3.0,
     "renk": "#FF6B9E", "nadirlik": 0.55,
     "mesaj": "ATILIM! İçinden geçiyorsun",
     "fiil": "engelleri parçalarsın"},
    {"id": "corek_yagmuru", "ad": "Çörek Yağmuru", "etki": "corek_yagmuru",
     "sure": 6.0, "renk": "#FFC857", "nadirlik": 0.85,
     "mesaj": "ÇÖREK YAĞMURU!",
     "fiil": "çörek yağar"},
    {"id": "hayalet", "ad": "Hayalet", "etki": "hayalet", "sure": 4.5,
     "renk": "#9EC5FF", "nadirlik": 0.70,
     "mesaj": "HAYALET! Engel sana dokunmuyor",
     "fiil": "engel sana dokunmaz"},
    {"id": "yay", "ad": "Yay", "etki": "yay", "sure": 9.0, "olcek": 1.35,
     "renk": "#8CF5D8", "nadirlik": 0.90,
     "mesaj": "YAY! Daha yükseğe zıplıyorsun",
     "fiil": "daha yükseğe zıplarsın"},
    {"id": "serit_kilidi", "ad": "Şerit Kilidi", "etki": "serit_kilidi",
     "sure": 7.0, "renk": "#FF8CE0", "nadirlik": 0.65,
     "mesaj": "ŞERİT KİLİDİ! Şeridin boşaldı",
     "fiil": "şeridin boşalır"},
    {"id": "can", "ad": "Can", "etki": "can", "sure": 0.0, "deger": 1.0,
     "renk": "#FF7A6B", "nadirlik": 0.60,
     "mesaj": "CAN! Bir kalp geri geldi",
     "fiil": "can verir"},
    {"id": "cosku", "ad": "Coşku", "etki": "cosku", "sure": 0.0,
     "renk": "#FFE14D", "nadirlik": 0.45,
     "mesaj": "COŞKU! Ateş başlıyor",
     "fiil": "coşkuyu doldurur"},
]

# Bölge paletleri: hangi bölgede hangi güçler düşer. `miknatis` ve `kalkan`
# her bölgede — temel dilbilgisi her yerde geçerli olmalı, yoksa oyuncu
# bölge değişince sıfırdan öğrenir.
BOLGE_PALET = [
    ["miknatis", "kalkan", "cift_puan", "yay"],                        # Sokak
    ["miknatis", "kalkan", "cift_puan", "corek_yagmuru", "can"],       # Çarşı
    ["miknatis", "kalkan", "roket", "corek_yagmuru", "yay"],           # Liman
    ["miknatis", "kalkan", "atilim", "yavaslat", "can"],               # Fabrika
    ["miknatis", "kalkan", "corek_yagmuru", "cosku", "yay"],           # Park
    ["miknatis", "kalkan", "roket", "hayalet", "serit_kilidi"],        # Çatılar
    ["miknatis", "kalkan", "yavaslat", "hayalet", "can"],              # Tünel
    ["miknatis", "kalkan", "atilim", "serit_kilidi", "cosku", "roket"],  # Otoyol
]


def dogrula(gucler):
    hata = []
    if len(gucler) != 12:
        hata.append("güç sayısı %d, 12 bekleniyor" % len(gucler))
    ids = [g["id"] for g in gucler]
    if len(ids) != len(set(ids)):
        hata.append("tekrarlayan kimlik")
    etkiler = [g["etki"] for g in gucler]
    if len(etkiler) != len(set(etkiler)):
        hata.append("iki güç aynı etkiyi kullanıyor — biri gereksiz")
    # HER GÜÇ EN AZ BİR BÖLGEDE DÜŞMELİ. Düşmeyen güç, katalogda görünen
    # ama oyuncunun asla bulamayacağı içeriktir.
    dusen = set()
    for palet in BOLGE_PALET:
        dusen.update(palet)
    oksuz = [g["id"] for g in gucler if g["id"] not in dusen]
    if oksuz:
        hata.append("%d güç hiçbir bölgede düşmüyor: %s" % (len(oksuz), oksuz))
    # Palet adları katalogda var mı (yazım hatası sessizce güç düşürmesin)
    bilinen = set(ids)
    for bi, palet in enumerate(BOLGE_PALET):
        for p in palet:
            if p not in bilinen:
                hata.append("bölge %d paletinde bilinmeyen güç: %s" % (bi, p))
        if len(palet) < 4:
            hata.append("bölge %d yalnız %d güç taşıyor (en az 4)" % (bi, len(palet)))
    return hata


def main():
    hata = dogrula(GUCLER)
    if hata:
        for h in hata:
            print("HATA: " + h)
        raise SystemExit(1)
    yol = os.path.normpath(CIKTI)
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with open(yol, "w", encoding="utf-8") as f:
        json.dump({"gucler": GUCLER, "bolge_palet": BOLGE_PALET}, f,
                  ensure_ascii=False, indent=1)
    print("[güç] %d güç · %d bölge paleti" % (len(GUCLER), len(BOLGE_PALET)))
    for g in GUCLER:
        print("  %-14s %-16s %5.1f sn  nadirlik %.2f  — %s"
              % (g["id"], g["ad"], g["sure"], g["nadirlik"], g["fiil"]))
    print("[güç] kap: bölge başına %d-%d güç"
          % (min(len(p) for p in BOLGE_PALET), max(len(p) for p in BOLGE_PALET)))


if __name__ == "__main__":
    main()
