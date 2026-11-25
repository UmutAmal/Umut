#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-dash KARAKTER KATALOĞU — 6'dan 24'e.

## SORUN: PASİFLER KİMLİĞE GÖMÜLÜYDÜ

Altı karakterin pasifleri `main.gd` içinde BEŞ AYRI YERE serpiştirilmiş
`if _perk == "character-c"` kontrolleriydi. Bu desen altı karakterde
çalışır, yirmi dörtte çalışmaz: yeni bir karakter eklemek motorun beş ayrı
yerine dokunmak demektir ve bir yeri unutmak pasifi sessizce ölü bırakır.

Aynı hata bu depoda üç kez alias tablolarında yaşandı (PROP_ALIAS,
NPC_ALIAS, PROP_MODEL): içerik yeniden üretilince kod eski kimliklere bakar
kaldı. Ders aynı: **eşlemeyi kimliğe değil DAVRANIŞA bağla.**

Artık her pasif bir `(tur, deger)` çiftidir. Motor `_perk_deger("hiz", 1.0)`
diye sorar; hangi karakterin kuşanıldığını bilmez ve bilmesi de gerekmez.
Yeni karakter eklemek veri eklemektir.

## PASİF TÜRLERİ — HEPSİ BİR OYNAYIŞ KARARI DEĞİŞTİRİR

    hiz            taban ve tavan hız
    zipla          zıplama yüksekliği
    kay_sure       kayma süresi
    can            fazladan kalp
    guc_suresi     güçlerin süresi
    guc_sikligi    güç düşme sıklığı
    corek_ikramiye her N çörekte bir fazladan
    puan_carpani   metre başına puan
    fever_hiz      coşku barının dolma hızı
    siyirma_odul   sıyırma (near-miss) ödülü
    baslangic_kalkan  koşuya kalkanla başlar
    baslangic_hiz  koşuya hızlı başlar

12 tür × 2 kademe = 24 karakter. Kademe 2 daha güçlü ama DAHA PAHALI —
bedelsiz üstünlük yok.

## KAP

24 karakter katalogda; oyuncu bir koşuda BİRİNİ kuşanır. Fiyat basamakları
ilerlemeye yayılıyor: ilk karakter bedava, en pahalısı uzun vadeli hedef.
"""

import json
import os

CIKTI = os.path.join(os.path.dirname(__file__), "..", "..",
                     "games", "bibo-dash", "data", "content", "karakterler.json")

# (pasif türü, kademe1 değeri, kademe2 değeri, kademe1 açıklaması, kademe2 açıklaması)
PASIFLER = [
    ("hiz",              1.00, 1.14, "DENGELİ",              "DAHA HIZLI KOŞAR"),
    ("zipla",            1.12, 1.28, "DAHA YÜKSEK ZIPLAR",   "ÇOK YÜKSEK ZIPLAR"),
    ("kay_sure",         1.20, 1.45, "DAHA UZUN KAYAR",      "ÇOK UZUN KAYAR"),
    ("can",              1.00, 2.00, "+1 KALP",              "+2 KALP"),
    ("guc_suresi",       1.35, 1.70, "GÜÇLER %35 UZUN",      "GÜÇLER %70 UZUN"),
    ("guc_sikligi",      1.30, 1.60, "GÜÇLER SIK DÜŞER",     "GÜÇLER ÇOK SIK DÜŞER"),
    ("corek_ikramiye",  10.00, 5.00, "HER 10. ÇÖREK +1",     "HER 5. ÇÖREK +1"),
    ("puan_carpani",     1.10, 1.22, "PUAN %10 FAZLA",       "PUAN %22 FAZLA"),
    ("fever_hiz",        1.15, 1.35, "COŞKU %15 HIZLI",      "COŞKU %35 HIZLI"),
    ("siyirma_odul",     1.50, 2.20, "SIYIRMA YARIM KAT",    "SIYIRMA İKİ KAT"),
    ("baslangic_kalkan", 1.00, 2.00, "KALKANLA BAŞLAR",      "İKİ KALKANLA BAŞLAR"),
    ("baslangic_hiz",    1.10, 1.25, "HIZLI BAŞLAR",         "ÇOK HIZLI BAŞLAR"),
]

ADLAR = [
    ("Bibo", "Bibo Usta"), ("Zıpzıp", "Zıpzıp Pro"), ("Kayık", "Kayık Kral"),
    ("Yürek", "Çift Yürek"), ("Pixel", "Pixel Plus"), ("Şans", "Bol Şans"),
    ("Koko", "Koko Lüks"), ("Sayı", "Sayı Ustası"), ("Dizzy", "Dizzy Fever"),
    ("Sıyrık", "Sıyrık Kral"), ("Mango", "Mango Zırh"), ("Turbo", "Turbo Jet"),
]

# Fiyat basamakları: kademe 1 ucuz, kademe 2 pahalı. Bedelsiz üstünlük yok.
FIYAT_1 = [0, 120, 200, 300, 420, 560, 720, 900, 1100, 1320, 1560, 1820]
FIYAT_2_CARPAN = 3.4


def uret():
    out = []
    i = 0
    for pi, (tur, d1, d2, a1, a2) in enumerate(PASIFLER):
        for kademe, (deger, aciklama) in enumerate([(d1, a1), (d2, a2)]):
            fiyat = FIYAT_1[pi] if kademe == 0 else int(FIYAT_1[pi] * FIYAT_2_CARPAN) + 400
            out.append({
                "id": "kr_%02d" % i,
                "ad": ADLAR[pi][kademe],
                "pasif_tur": tur,
                "pasif_deger": deger,
                "pasif_ad": aciklama,
                "kademe": kademe + 1,
                "price": fiyat,
                # Görsel: mevcut altı model dönüşümlü kullanılıyor. Model
                # KİMLİĞE değil sıraya bağlı; katalog büyüyünce eşleme
                # kendiliğinden doğru kalır (alias sürüklenmesi olmaz).
                "model": "character-%s" % "abcdef"[i % 6],
            })
            i += 1
    return out


def dogrula(krs):
    hata = []
    if len(krs) != 24:
        hata.append("karakter sayısı %d, 24 bekleniyor" % len(krs))
    ids = [k["id"] for k in krs]
    if len(ids) != len(set(ids)):
        hata.append("tekrarlayan kimlik")
    adlar = [k["ad"] for k in krs]
    if len(adlar) != len(set(adlar)):
        hata.append("tekrarlayan ad — oyuncu iki karakteri ayırt edemez")
    if min(k["price"] for k in krs) != 0:
        hata.append("hiçbir karakter bedava değil — oyuncu başlayamaz")
    # HER PASİF TÜRÜ EN AZ BİR KARAKTERDE OLMALI; motorun okuduğu her tür
    # bir karaktere karşılık gelmezse o okuma noktası ölü koddur.
    turler = set(k["pasif_tur"] for k in krs)
    if len(turler) != len(PASIFLER):
        hata.append("%d pasif türü tanımlı ama %d tanesi kullanılıyor"
                    % (len(PASIFLER), len(turler)))
    # KADEME 2 DAHA PAHALI OLMALI: bedelsiz üstünlük, seçimi karar olmaktan
    # çıkarır (silah tasarımındaki Pareto kuralının aynısı).
    for pi, (tur, _d1, _d2, _a1, _a2) in enumerate(PASIFLER):
        ayni = [k for k in krs if k["pasif_tur"] == tur]
        k1 = next(k for k in ayni if k["kademe"] == 1)
        k2 = next(k for k in ayni if k["kademe"] == 2)
        if k2["price"] <= k1["price"]:
            hata.append("%s kademe 2 daha ucuz — bedelsiz üstünlük" % tur)
        # `corek_ikramiye` TERS eksen: küçük olan iyidir (her 5 > her 10).
        if tur == "corek_ikramiye":
            if k2["pasif_deger"] >= k1["pasif_deger"]:
                hata.append("%s kademe 2 daha zayıf" % tur)
        elif k2["pasif_deger"] <= k1["pasif_deger"]:
            hata.append("%s kademe 2 daha zayıf ama daha pahalı" % tur)
    return hata


def main():
    krs = uret()
    hata = dogrula(krs)
    if hata:
        for h in hata:
            print("HATA: " + h)
        raise SystemExit(1)
    yol = os.path.normpath(CIKTI)
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with open(yol, "w", encoding="utf-8") as f:
        json.dump({"karakterler": krs, "pasif_turleri": [p[0] for p in PASIFLER]},
                  f, ensure_ascii=False, indent=1)
    print("[karakter] %d karakter = %d pasif türü × 2 kademe"
          % (len(krs), len(PASIFLER)))
    print("  %-10s %-14s %-18s %8s %8s" % ("id", "ad", "pasif", "değer", "fiyat"))
    for k in krs:
        print("  %-10s %-14s %-18s %8.2f %8d"
              % (k["id"], k["ad"], k["pasif_tur"], k["pasif_deger"], k["price"]))
    print("[karakter] kap: 24 katalogda · koşuda 1 kuşanılır · fiyat 0-%d çörek"
          % max(k["price"] for k in krs))


if __name__ == "__main__":
    main()
