#!/usr/bin/env python3
"""OKEY VARYANT ÜRETİCİSİ — 16 kural seti tek kaynaktan.

    python3 tools/content/okey_varyantlar.py

NEDEN VERİ, NEDEN ÜRETİCİ
─────────────────────────
Okey bir KURAL oyunudur: varyant demek yeni bir tema değil, yeni bir KURAL SETİ
demektir. İki varyant motorun içinde `if variant == OKEY_101` zinciriyle
taşınabiliyordu; on altı varyantta o zincir okunmaz hâle gelir ve her yeni
varyant motorun her yerine dokunmayı gerektirir.

Kural bir SÖZLÜK olunca motor TEK YOL izler: `game.gd` alanları okur, `meld.gd`
per tanımını alandan alır, `bot.gd` aynı sözlükle oynar. Varyant eklemek veri
eklemekten ibaret kalır.

ÜRETİCİ DETERMİNİSTİKTİR: rastgelelik yok, sıra tablodaki sırasıyla aynı.
İki kez koşmak birebir aynı dosyayı verir (görsel regresyon ve bot tekrarı için).

KAP İLKESİ — 16 VAR, HEPSİ AYNI ANDA MENÜDE DEĞİL
─────────────────────────────────────────────────
Dört öğrenme kademesi var; her kademe bir öncekinden İKİ FARKLI varyantta el
kazanınca açılır (bkz. `scripts/core/variants.gd`):

    grup 0 TEMEL          baştan açık             →  4 aktif
    grup 1 SAYILI OKEY    TEMEL'den 2 galibiyet   →  8 aktif
    grup 2 PER KURALLARI  SAYILI'dan 2 galibiyet  → 12 aktif
    grup 3 MASA USTALIĞI  PER'den 2 galibiyet     → 16 aktif

On altı kural setini ilk ekranda yan yana dizmek içerik değil gürültüdür:
oyuncu "101 Okey" ile "Çift 101 Okey" arasındaki farkı ancak ikisini de
oynayacak kadar kural bildiğinde görebilir.

SIRA KAYIT UYUMLUDUR
────────────────────
`index` 0 = Klasik, 1 = 101. Eski kayıtlarda `okey_variant` 0/1 yazıyor;
sırayı bozmak oyuncunun seçimini sessizce başka bir oyuna çevirirdi.
Öğrenme kademesi `grup` alanında tutulur, sırada DEĞİL.

ALAN SÖZLÜĞÜ (motorun okuduğu her alan)
───────────────────────────────────────
  el_boyu         bitiş elindeki taş sayısı (başlayan bir fazla alır)
  sahte_okey      destedeki yıldızlı taş sayısı (Jokersiz Okey'de 0 → 104 taş)
  okey_var        gösterge okey türetir mi (Kör Okey'de hayır)
  seri_var        seri geçerli mi (Sayı Okeyi'nde hayır)
  kume_var        küme geçerli mi (Renk Okeyi'nde hayır)
  sarma           12-13-1 sarması geçerli mi
  min_per         perin en az taş sayısı (Dörtlü Okey'de 4)
  per_bitis       perlerle bitiş açık mı (Yedi Çift'te hayır)
  cift_bitis      N birebir çiftle bitiş (0 = yol kapalı)
  vurus_esigi     artık bu değerin altındaysa VUR ve bitir (0 = vuruş yok)
  acilis_baraji   masaya açmak için gereken en az puan (0 = açılış yok)
  cift_acilis     çiftten açmak için gereken en az çift (0 = yol kapalı)
  acan_cift_bitis çiftten açanın bitirmek için ulaşması gereken çift
  acilma_sart     açılmadan el bitirilebilir mi (101 ailesinde hayır)
  isleme          açılmış perlere taş eklenebilir mi
  sonradan_acma   açıldıktan sonra yeni per serilebilir mi
  kontrat         el el değişen sözleşme [[küme, seri], ...]
  puanlama        "el" | "ceza" | "vurus" | "acilan"
  acmayan_cezasi  hiç açmayanın sabit cezası
  kazanan_bonusu  kazananın puanına eklenen (ceza kipinde negatif)
  joker_cezasi    elde kalan jokerin ceza/artık değeri
  cift_carpani    çiftten açanın ceza çarpanı
  okey_carpani    okeyi atarak bitirenin el çarpanı
  bitiren_bonusu  "acilan" kipinde bitirene ek puan
  eleme           bu ceza toplamına ulaşan elenir (0 = eleme yok)
  hedef_el        maçı bitiren el sayısı ("el" ve "ceza" kipi)
  hedef_puan      maçı bitiren puan ("vurus" ve "acilan" kipi)

DÜRÜST SINIR
────────────
Bu dosya kuralın NE OLDUĞUNU söyler, OYNANABİLİR olduğunu söylemez. Onu
`tests/varyant_test.gd` her varyant için 200 tam el simüle ederek kanıtlar.
"""
from __future__ import annotations

import json
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / "games" / "okey-classic" / "data" / "content" / "varyantlar.json"

# ── ÖĞRENME KADEMELERİ ──────────────────────────────────────────────────────
GRUPLAR = [
    {"no": 0, "ad": "TEMEL",
     "aciklama": "Baştan açık. Okeyin çekirdek kuralları.",
     "gereken_galibiyet": 0},
    {"no": 1, "ad": "SAYILI OKEY",
     "aciklama": "Açılış barajı ailesi. TEMEL'den 2 varyantta el kazan.",
     "gereken_galibiyet": 2},
    {"no": 2, "ad": "PER KURALLARI",
     "aciklama": "Per tanımı değişir. SAYILI'dan 2 varyantta el kazan.",
     "gereken_galibiyet": 2},
    {"no": 3, "ad": "MASA USTALIĞI",
     "aciklama": "Masa oyunu ve alternatif puanlama. PER'den 2 varyantta el kazan.",
     "gereken_galibiyet": 2},
]

# ── 16 KURAL SETİ ───────────────────────────────────────────────────────────
VARYANTLAR = [
    {
        "index": 0,
        "id": "klasik",
        "ad": "Klasik Okey",
        "grup": 0,
        "ozet": "14 taş · seri ve küme · 7 çiftle de biter",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "GÖSTERGE: açılan taşın bir üstü o elin OKEY'idir; sahte okeyler onun yerine geçer.",
            "PER: aynı renkte 3+ ardışık (12-13-1 sarması geçerli) ya da aynı sayıdan 3-4 farklı renk.",
            "BİTİŞ: 14 taş perlere bölünürse ya da 7 birebir çift olursa, 15.'yi atarak bitirilir.",
            "PUAN: kazanan 1 el yazar; okeyi atarak bitirdiyse 2 el. 5 el kazanan maçı alır.",
            "CEZA: yok — yığın biterse el berabere kapanır.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 7,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "el",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 0,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 5,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 1,
        "id": "okey101",
        "ad": "101 Okey",
        "grup": 1,
        "ozet": "Masaya açmak için 101 puan · işleme serbest",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "AÇILIŞ: masaya serilen perlerin toplamı en az 101 olmalı; ya da en az 5 ÇİFT.",
            "İŞLEME: açıldıktan sonra kendi ve rakip perlerine taş eklenir.",
            "BİTİŞ: açılmadan bitirilemez. Çiftten açan 8 çiftle biter.",
            "PUAN: kazananın puanından 101 DÜŞÜLÜR — amaç puanı düşük tutmaktır.",
            "CEZA: hiç açmayan 202 · elde kalan taş sayı değeri · joker 25 · çiftten açan iki kat.",
            "ELEME: 101 cezaya ulaşan elenir; üç kişi elenince maç biter.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 101,
        "cift_acilis": 5,
        "acan_cift_bitis": 8,
        "isleme": True,
        "sonradan_acma": False,
        "acilma_sart": True,
        "kontrat": [],
        "puanlama": "ceza",
        "acmayan_cezasi": 202,
        "kazanan_bonusu": -101,
        "joker_cezasi": 25,
        "cift_carpani": 2,
        "okey_carpani": 2,
        "eleme": 101,
        "hedef_el": 5,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 2,
        "id": "hizli",
        "ad": "Hızlı Okey",
        "grup": 0,
        "ozet": "11 taşlık el · en kısa oyun",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 12 diğerleri 11 taş alır — yığın uzun sürer.",
            "GÖSTERGE: klasikle aynı; okey ve sahte okeyler joker.",
            "PER: aynı renkte 3+ ardışık ya da aynı sayıdan 3-4 farklı renk.",
            "BİTİŞ: 11 taş perlere bölünürse 12.'yi atarak bitirilir. Çift yolu YOK (11 tek sayıdır).",
            "PUAN: kazanan 1 el, okeyle 2 el. 3 el kazanan maçı alır.",
            "CEZA: yok.",
        ],
        "el_boyu": 11,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "el",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 0,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 3,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 3,
        "id": "korgosterge",
        "ad": "Kör Okey",
        "grup": 0,
        "ozet": "Okey taşı yok · yalnız sahte okeyler joker",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "GÖSTERGE: açılır ama OKEY TÜRETMEZ — gösterge yalnız bir taştır.",
            "JOKER: yalnız iki sahte okey (yıldızlı taş). Elde 106'da 2 joker kalır.",
            "PER: klasikle aynı; seri ve küme geçerli, sarma serbest.",
            "BİTİŞ: 14 taş perlere bölünür ya da 7 çift olur.",
            "PUAN: kazanan 1 el. Okey olmadığı için okey çarpanı yoktur.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": False,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 7,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "el",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 0,
        "cift_carpani": 1,
        "okey_carpani": 1,
        "eleme": 0,
        "hedef_el": 5,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 4,
        "id": "yedicift",
        "ad": "Yedi Çift Okeyi",
        "grup": 0,
        "ozet": "Yalnız 7 birebir çiftle bitilir · per yolu kapalı",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "PER: masaya per SERİLMEZ; seri ve küme bu varyantta bitirmez.",
            "BİTİŞ: elde 7 birebir aynı taş çifti olmalı (aynı renk aynı sayı).",
            "JOKER: okey ve sahte okey tek kalan taşı çifte tamamlar; iki joker bir çift sayılır.",
            "PUAN: kazanan 1 el, okeyle 2 el. 3 el kazanan maçı alır.",
            "CEZA: yok.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": False,
        "cift_bitis": 7,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "el",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 0,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 3,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 5,
        "id": "okey51",
        "ad": "51 Okey",
        "grup": 1,
        "ozet": "Açılış barajı 51 · 101'in yumuşak girişi",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "AÇILIŞ: perlerin toplamı en az 51 · ya da en az 4 ÇİFT.",
            "İŞLEME: açıldıktan sonra masadaki perlere taş eklenir.",
            "BİTİŞ: açılmadan bitirilemez. Çiftten açan 7 çiftle biter.",
            "PUAN: kazananın puanından 51 düşülür.",
            "CEZA: hiç açmayan 101 · elde kalan taş değeri · joker 20 · çiftten açan iki kat.",
            "ELEME: 151 cezaya ulaşan elenir.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 51,
        "cift_acilis": 4,
        "acan_cift_bitis": 7,
        "isleme": True,
        "sonradan_acma": False,
        "acilma_sart": True,
        "kontrat": [],
        "puanlama": "ceza",
        "acmayan_cezasi": 101,
        "kazanan_bonusu": -51,
        "joker_cezasi": 20,
        "cift_carpani": 2,
        "okey_carpani": 2,
        "eleme": 151,
        "hedef_el": 5,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 6,
        "id": "okey151",
        "ad": "151 Okey",
        "grup": 1,
        "ozet": "Açılış barajı 151 · uzun per avı",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "AÇILIŞ: perlerin toplamı en az 151 · ya da en az 6 ÇİFT.",
            "SONRADAN AÇMA: baraj geçildikten sonra yeni perler tek tek serilebilir.",
            "İŞLEME: masadaki perlere taş eklenir.",
            "BİTİŞ: açılmadan bitirilemez. Çiftten açan 8 çiftle biter.",
            "PUAN: kazananın puanından 151 düşülür.",
            "CEZA: hiç açmayan 302 · joker 30 · çiftten açan iki kat.",
            "ELEME: 151 cezaya ulaşan elenir.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 151,
        "cift_acilis": 6,
        "acan_cift_bitis": 8,
        "isleme": True,
        "sonradan_acma": True,
        "acilma_sart": True,
        "kontrat": [],
        "puanlama": "ceza",
        "acmayan_cezasi": 302,
        "kazanan_bonusu": -151,
        "joker_cezasi": 30,
        "cift_carpani": 2,
        "okey_carpani": 2,
        "eleme": 151,
        "hedef_el": 5,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 7,
        "id": "cift101",
        "ad": "Çift 101 Okey",
        "grup": 1,
        "ozet": "Yalnız çiftten açılır ve çiftten bitilir",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "AÇILIŞ: SERİ YOLU KAPALI — yalnız 5 ÇİFT masaya serilerek açılır.",
            "BİTİŞ: açılan oyuncu 8 çifte ulaşınca biter; perlerle bitiş yoktur.",
            "JOKER: tek kalan taşı çifte tamamlar.",
            "PUAN: kazananın puanından 101 düşülür.",
            "CEZA: hiç açmayan 202 · elde kalan taş değeri · joker 25.",
            "ELEME: 101 cezaya ulaşan elenir.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": False,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 5,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": True,
        "kontrat": [],
        "puanlama": "ceza",
        "acmayan_cezasi": 202,
        "kazanan_bonusu": -101,
        "joker_cezasi": 25,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 101,
        "hedef_el": 5,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 8,
        "id": "renk",
        "ad": "Renk Okeyi",
        "grup": 2,
        "ozet": "Yalnız SERİ geçerli · küme yok",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "PER: yalnız SERİ — aynı renkte 3+ ardışık sayı. Sarma (12-13-1) geçerli.",
            "KÜME GEÇERSİZ: 7-7-7 farklı renk bu varyantta per SAYILMAZ.",
            "BİTİŞ: 14 taşın tamamı serilere bölünmeli.",
            "PUAN: kazanan 1 el, okeyle 2 el. 3 el kazanan maçı alır.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": False,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "el",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 0,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 3,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 9,
        "id": "sayi",
        "ad": "Sayı Okeyi",
        "grup": 2,
        "ozet": "Yalnız KÜME geçerli · 12 taşla oynanır",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 13 diğerleri 12 taş alır.",
            "PER: yalnız KÜME — aynı sayıdan 3 ya da 4 FARKLI renk.",
            "SERİ GEÇERSİZ: 5-6-7 aynı renk bu varyantta per SAYILMAZ.",
            "EL BOYU 12: 12 taş yalnız 3+3+3+3 ya da 4+4+4 olarak bölünebilir.",
            "PUAN: kazanan 1 el, okeyle 2 el. 3 el kazanan maçı alır.",
        ],
        "el_boyu": 12,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": False,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "el",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 0,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 3,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 10,
        "id": "dortlu",
        "ad": "Dörtlü Okey",
        "grup": 2,
        "ozet": "Perler en az 4 taş · 12 taşlık el",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 13 diğerleri 12 taş alır.",
            "PER: en az DÖRT taş. Üçlü seri ve üçlü küme geçersizdir.",
            "KÜME: dört taşlı küme sayının dört renginin tamamıdır.",
            "BİTİŞ: 12 taş 4+4+4 ya da 4+8 / 5+7 / 6+6 biçiminde bölünmeli.",
            "PUAN: kazanan 1 el, okeyle 2 el. 3 el kazanan maçı alır.",
        ],
        "el_boyu": 12,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 4,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "el",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 0,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 3,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 11,
        "id": "jokersiz",
        "ad": "Jokersiz Okey",
        "grup": 2,
        "ozet": "Joker yok · 104 taş · 6 çiftle de biter",
        "metin": [
            "DAĞITIM: sahte okeyler desteden ÇIKARILIR — 104 taş. Başlayan 13, diğerleri 12 alır.",
            "JOKER: hiç yok. Gösterge okey türetmez.",
            "PER: seri ve küme geçerli, sarma serbest.",
            "BİTİŞ: 12 taş perlere bölünür ya da 6 birebir çift olur.",
            "PUAN: kazanan 1 el. Okey olmadığı için çarpan yoktur.",
        ],
        "el_boyu": 12,
        "sahte_okey": 0,
        "okey_var": False,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 6,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "el",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 0,
        "cift_carpani": 1,
        "okey_carpani": 1,
        "eleme": 0,
        "hedef_el": 3,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 12,
        "id": "masa30",
        "ad": "Masa Okeyi",
        "grup": 3,
        "ozet": "30 puanla açılır · masa sürekli büyür",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "AÇILIŞ: yalnız 30 puan gerekir — herkes erken açılır, masa hızla büyür.",
            "SONRADAN AÇMA: açıldıktan sonra yeni perler tek tek serilir.",
            "İŞLEME: kendi ve rakip perlerine taş eklenir; asıl oyun budur.",
            "BİTİŞ: açılmış olmak şart; elde taş kalmayınca ya da 14 taş perlenince biter.",
            "CEZA: hiç açmayan 60 · elde kalan taş değeri · joker 25. Kazanan -30.",
            "MAÇ: 5 el sonunda en düşük puan kazanır.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 30,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": True,
        "sonradan_acma": True,
        "acilma_sart": True,
        "kontrat": [],
        "puanlama": "ceza",
        "acmayan_cezasi": 60,
        "kazanan_bonusu": -30,
        "joker_cezasi": 25,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 5,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 13,
        "id": "kontrat",
        "ad": "Kontrat Okeyi",
        "grup": 3,
        "ozet": "Her el ayrı sözleşme · 7 elde bir tur",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "SÖZLEŞME: her el farklıdır — 1. el 2 küme · 2. el 1 küme 1 seri · 3. el 2 seri ·",
            "  4. el 3 küme · 5. el 2 küme 1 seri · 6. el 1 küme 2 seri · 7. el 3 seri.",
            "BİTİŞ: 14 taşın bölünüşü o elin sözleşmesini KARŞILAMALI; fazladan per serbest.",
            "CEZA: elde kalan taş değeri; joker 25. Kazanan ceza almaz.",
            "MAÇ: 7 el (bir tam sözleşme turu) sonunda en düşük puan kazanır.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [[2, 0], [1, 1], [0, 2], [3, 0], [2, 1], [1, 2], [0, 3]],
        "puanlama": "ceza",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 25,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 7,
        "hedef_puan": 0,
        "bitiren_bonusu": 0,
    },
    {
        "index": 14,
        "id": "vurus",
        "ad": "Vuruş Okeyi",
        "grup": 3,
        "ozet": "Artık 7 puanın altına inince VUR ve bitir",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "VURUŞ: perlere girmeyen taşların toplam değeri 7 veya altıysa el bitirilebilir.",
            "TAM VURUŞ: artık 0 ise (bütün el perlenmişse) puan iki katı yazılır.",
            "PUAN: vuran, rakiplerin artık toplamından kendi artığını düşerek yazar.",
            "JOKER: elde kalan joker 25 artık değeri sayılır — vuruşu pahalılaştırır.",
            "MAÇ: 100 puana ilk ulaşan kazanır.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 7,
        "acilis_baraji": 0,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": False,
        "sonradan_acma": False,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "vurus",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 25,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 5,
        "hedef_puan": 100,
        "bitiren_bonusu": 0,
    },
    {
        "index": 15,
        "id": "besyuz",
        "ad": "500 Okey",
        "grup": 3,
        "ozet": "Açtığın perin değeri sana yazılır · 500'e ilk ulaşan",
        "metin": [
            "DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.",
            "AÇILIŞ: baraj yok — geçerli her per hemen masaya serilebilir.",
            "SONRADAN AÇMA ve İŞLEME serbest; masaya taş koymak puandır.",
            "PUAN: el bitince masandaki perlerin değeri sana YAZILIR, elde kalan taşlar DÜŞÜLÜR.",
            "BİTİREN: 50 puan ek alır.",
            "JOKER: elde kalırsa 25 puan düşer.",
            "MAÇ: 500 puana ilk ulaşan kazanır.",
        ],
        "el_boyu": 14,
        "sahte_okey": 2,
        "okey_var": True,
        "seri_var": True,
        "kume_var": True,
        "sarma": True,
        "min_per": 3,
        "per_bitis": True,
        "cift_bitis": 0,
        "vurus_esigi": 0,
        "acilis_baraji": 1,
        "cift_acilis": 0,
        "acan_cift_bitis": 8,
        "isleme": True,
        "sonradan_acma": True,
        "acilma_sart": False,
        "kontrat": [],
        "puanlama": "acilan",
        "acmayan_cezasi": 0,
        "kazanan_bonusu": 0,
        "joker_cezasi": 25,
        "cift_carpani": 1,
        "okey_carpani": 2,
        "eleme": 0,
        "hedef_el": 5,
        "hedef_puan": 500,
        "bitiren_bonusu": 50,
    },
]


def dogrula() -> list[str]:
    """Tabloyu YAZMADAN ÖNCE tutarlılık denetimi.

    Bozuk kural sessizce oynanamaz bir varyant üretir; bunu oyun içinde
    yakalamak yerine üretim anında yakalamak ucuzdur. Sayısal denetim
    OYNANABİLİRLİK KANITI DEĞİLDİR — o `tests/varyant_test.gd` işi.
    """
    hata: list[str] = []
    idler = set()
    for i, v in enumerate(VARYANTLAR):
        ad = v["id"]
        if v["index"] != i:
            hata.append(f"{ad}: index {v['index']} sıra {i} ile uyuşmuyor")
        if ad in idler:
            hata.append(f"{ad}: id tekrar ediyor")
        idler.add(ad)
        if not v["seri_var"] and not v["kume_var"]:
            hata.append(f"{ad}: ne seri ne küme geçerli — per kurulamaz")
        # BİTİŞ YOLU OLMAYAN VARYANT OYNANAMAZ. Üç yoldan en az biri açık olmalı.
        if not v["per_bitis"] and v["cift_bitis"] <= 0 \
                and v["vurus_esigi"] <= 0 and v["cift_acilis"] <= 0:
            hata.append(f"{ad}: hiçbir bitiş yolu yok")
        # AÇILMA ŞARTI VARSA AÇILMA YOLU DA OLMALI — yoksa el hiç bitmez.
        if v["acilma_sart"] and v["acilis_baraji"] <= 0 and v["cift_acilis"] <= 0:
            hata.append(f"{ad}: açılma şart ama açılma yolu yok")
        if v["el_boyu"] % v["min_per"] != 0 and v["cift_bitis"] <= 0 \
                and v["vurus_esigi"] <= 0 and v["min_per"] > 3:
            # min_per 4 iken 12 taş 4+4+4 olur; 14 taş 4+4+6 olur — ikisi de mümkün,
            # yalnız min_per elin tamamını aşarsa imkânsızdır.
            pass
        if v["min_per"] > v["el_boyu"]:
            hata.append(f"{ad}: min_per el boyundan büyük")
        if v["puanlama"] not in ("el", "ceza", "vurus", "acilan"):
            hata.append(f"{ad}: bilinmeyen puanlama {v['puanlama']}")
        if v["puanlama"] in ("vurus", "acilan") and v["hedef_puan"] <= 0:
            hata.append(f"{ad}: puan hedefi tanımsız")
        if v["puanlama"] in ("el", "ceza") and v["hedef_el"] <= 0 and v["eleme"] <= 0:
            hata.append(f"{ad}: maç bitiş koşulu tanımsız")
        if v["grup"] not in (0, 1, 2, 3):
            hata.append(f"{ad}: geçersiz grup {v['grup']}")
        for k in v["kontrat"]:
            if len(k) != 2:
                hata.append(f"{ad}: sözleşme satırı [küme, seri] olmalı")
    # HER GRUPTA EN AZ 'gereken_galibiyet' KADAR VARYANT OLMALI — yoksa bir
    # sonraki kademe MATEMATİKSEL OLARAK açılamaz. Bu depoda tam bu sınıf hata
    # (98 hikâye bölümü hiç açılmıyordu) daha önce yaşandı.
    for g in GRUPLAR:
        say = sum(1 for v in VARYANTLAR if v["grup"] == g["no"])
        if say == 0:
            hata.append(f"grup {g['no']}: hiç varyant yok")
        sonraki = next((x for x in GRUPLAR if x["no"] == g["no"] + 1), None)
        if sonraki and say < sonraki["gereken_galibiyet"]:
            hata.append(f"grup {g['no']}: {say} varyant var ama sonraki kademe "
                        f"{sonraki['gereken_galibiyet']} galibiyet istiyor")
    return hata


def main() -> int:
    hata = dogrula()
    if hata:
        for h in hata:
            print("  ✗ " + h)
        print("[okey/varyant] TABLO BOZUK — dosya YAZILMADI")
        return 1
    HEDEF.parent.mkdir(parents=True, exist_ok=True)
    HEDEF.write_text(
        json.dumps({"varyantlar": VARYANTLAR, "gruplar": GRUPLAR},
                   ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    dagilim = {g["no"]: 0 for g in GRUPLAR}
    for v in VARYANTLAR:
        dagilim[v["grup"]] += 1
    print(f"[okey/varyant] {len(VARYANTLAR)} varyant → {HEDEF.relative_to(KOK)}")
    for g in GRUPLAR:
        print("  grup %d %-14s %2d varyant" % (g["no"], g["ad"], dagilim[g["no"]]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
