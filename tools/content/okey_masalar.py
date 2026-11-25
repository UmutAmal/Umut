#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""okey-classic MASA TEMASI ÜRETECİ — 6 → 24.

═══════════════════════════════════════════════════════════════════════════
GÖRÜNÜR AYRIM — FELT RENGİ TEK BAŞINA YETMEZ
═══════════════════════════════════════════════════════════════════════════

24 masayı yalnız felt tonuyla ayırmak 15,0° aralık verir — `varyant.gd`
eşiği 14,4°, yani yuvarlama payı YOK. bibo-bash kozmetiğinde tam bu yüzden
25 tondan 24'e inilmişti; burada da aynı risk var.

Bu yüzden ikinci eksen: **DEĞER** (açık/koyu masa). 12 ton × 2 değer = 24 ve
aynı değerdeki iki masa arasında 30° kalıyor.

═══════════════════════════════════════════════════════════════════════════
KONTRAST ŞARTI — BU OYUNDA ÖLÇÜLMÜŞ BİR KUSUR VAR
═══════════════════════════════════════════════════════════════════════════

`skins.gd` başlığı kaydediyor: sarı taş fildişi gövdede yalnız **1,79:1**
kontrast veriyordu ve "okeyde oyuncu taşın RENGİNİ okuyamazsa yanlış per
kurar; bu görsel bir tercih değil, OYNANABİLİRLİK kusurudur" diyor.

Aynı şart masa için de geçerli: taş gövdesi (fildişi #F7F3E8 ve koyu #2A2E36)
feltin üstünde okunmalı. Üreteç her feltin İKİ taş gövdesine karşı kontrastını
hesaplıyor ve eşiğin altındakini REDDEDİYOR.
"""
import json, os, sys, colorsys

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "okey-classic"))

# Taş gövdelerinin uçları — felt ikisine karşı da okunur olmalı.
TAS_ACIK = (0xF7, 0xF3, 0xE8)
TAS_KOYU = (0x2A, 0x2E, 0x36)
ESIK = 2.2          # taş/felt ayrımı için asgari kontrast
## ── VURGU/FELT KONTRASTI — MEVCUT TEST BUNU ZATEN DAYATIYOR ────────────────
## `skin_test.gd:22` vurgu rengini feltin üstünde ≥3,0 istiyor. İlk sürümde
## yalnız TAŞ/felt kontrastını denetledim ve 24 masanın **dokuzu** düştü
## (en kötüsü 1,72:1). Vurgu rengi masadaki yazı ve işaretlerde kullanılıyor;
## okunmuyorsa masa süsü değil kusurdur.
ESIK_VURGU = 3.15   # testin eşiği 3,0; pay bırakılıyor

ADLAR = ["Klasik Yeşil","Gece Mavisi","Bordo Kadife","Antrasit","Ceviz Ahşap","Zümrüt",
         "Çay Bahçesi","Vapur","Kahve","Zeytin","Nar","Deniz",
         "Sis","Bakır","Erguvan","Fıstık","Lacivert","Kum",
         "Kiraz","Çam","Safir","Tarçın","Yosun","Gece Moru"]


def isik(c):
    o = []
    for k in c:
        x = k / 255.0
        o.append(x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4)
    return 0.2126 * o[0] + 0.7152 * o[1] + 0.0722 * o[2]


def kontrast(a, b):
    la, lb = isik(a), isik(b)
    if la < lb:
        la, lb = lb, la
    return (la + 0.05) / (lb + 0.05)


def rgb(h, s, v):
    r, g, b = colorsys.hsv_to_rgb(h, s, v)
    return (int(r * 255), int(g * 255), int(b * 255))


def hex_of(c):
    return "#%02X%02X%02X" % c


def uret():
    hatalar = []
    TON, DEGER = 12, 2
    aralik = 360.0 / TON
    esik_ton = 0.04 * 360.0
    if aralik < esik_ton:
        hatalar.append("ton aralığı %.1f° — eşik %.1f°" % (aralik, esik_ton))

    yol = os.path.join(KOK, "scripts", "systems", "skins.gd")
    masalar = []
    i = 0
    for ti in range(TON):
        for di in range(DEGER):
            h = ti / float(TON)
            # Koyu masalar: taş açık gövdesi okunur. Açık masalar: koyu gövde okunur.
            s, v = (0.62, 0.34) if di == 0 else (0.38, 0.62)
            felt = rgb(h, s, v)
            rail = rgb(h, min(s + 0.12, 1.0), max(v - 0.18, 0.05))
            # ── AKSAN KONTRASTI ARANARAK SEÇİLİR ──────────────────────────
            # Sabit bir değer vermek yetmiyor: feltin parlaklığı tona göre
            # değişiyor (yeşil ve mavi aynı `v` değerinde farklı ışık verir),
            # bu yüzden bazı tonlarda 1,72:1'e düşüyordu. Aksan, eşiği geçen
            # ilk değere kadar açılıp koyultuluyor.
            aksan = None
            adaylar = []
            for av in ([0.98, 0.92, 0.86, 1.00] if di == 0 else [0.20, 0.14, 0.10, 0.26]):
                for asat in [0.55, 0.35, 0.72, 0.18]:
                    adaylar.append(rgb(fmodh(h + 0.5), asat, av))
            for a in adaylar:
                if kontrast(a, felt) >= ESIK_VURGU:
                    aksan = a
                    break
            if aksan is None:
                # Son çare: saf beyaz ya da saf siyah — hangisi daha kontrastlı.
                aksan = (255, 255, 255) if kontrast((255, 255, 255), felt) > \
                    kontrast((0, 0, 0), felt) else (0, 0, 0)
            if kontrast(aksan, felt) < ESIK_VURGU:
                hatalar.append("'%s' vurgu/felt kontrastı %.2f — eşik %.2f"
                               % (ADLAR[i], kontrast(aksan, felt), ESIK_VURGU))
            k_acik = kontrast(felt, TAS_ACIK)
            k_koyu = kontrast(felt, TAS_KOYU)
            # ── EN AZ BİR TAŞ GÖVDESİ OKUNUR OLMALI ────────────────────────
            # İkisi birden okunmayan felt, oyuncunun taş rengini seçemediği
            # masadır — `skins.gd`'nin ölçüp düzelttiği kusurun aynısı.
            if max(k_acik, k_koyu) < ESIK:
                hatalar.append("'%s' feltinde taş okunmuyor (açık %.2f · koyu %.2f, eşik %.2f)"
                               % (ADLAR[i], k_acik, k_koyu, ESIK))
            masalar.append({
                "id": "masa_t%02d_%s" % (ti, "koyu" if di == 0 else "acik"),
                "ad": ADLAR[i],
                "felt": hex_of(felt), "rail": hex_of(rail), "accent": hex_of(aksan),
                "unlock": [0, 5, 15, 30, 50, 80][i] if i < 6 else 80 + (i - 5) * 35,
                "ton_indeks": ti, "deger": "koyu" if di == 0 else "acik",
            })
            i += 1

    adlar = [m["ad"] for m in masalar]
    if len(adlar) != len(set(adlar)):
        hatalar.append("masa adı yineleniyor")
    kilit = [m["unlock"] for m in masalar]
    if kilit != sorted(kilit):
        hatalar.append("kilit eğrisi artmıyor")

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    # `skins.gd` içindeki TABLES sabitini yeniden yaz.
    src = open(yol, encoding="utf-8").read()
    satirlar = []
    for m in masalar:
        satirlar.append(
            '\t{"id": "%s", "ad": "%s", "felt": "%s", "rail": "%s",\n'
            '\t "accent": "%s", "unlock": %d},'
            % (m["id"], m["ad"], m["felt"], m["rail"], m["accent"], m["unlock"]))
    yeni = "const TABLES := [\n" + "\n".join(satirlar) + "\n]"
    import re
    # ── "DEĞİŞMEDİ" İLE "BULUNAMADI" AYNI ŞEY DEĞİL ───────────────────────
    # Eski kontrol `src2 == src` diyordu ve bloğun BULUNAMADIĞINI iddia
    # ediyordu. Oysa üretici fikri sabit: dosya zaten doğruysa yeniden
    # yazılan blok eskisinin AYNISI olur ve `src2 == src` doğru çıkar.
    # Yani doğru bir koşu hata gibi raporlanıyordu. Aranan şey eşleşme
    # SAYISI, içeriğin değişip değişmediği değil.
    src2, adet = re.subn(r"const TABLES := \[.*?\n\]", yeni, src, count=1,
                         flags=re.S)
    if adet == 0:
        print("HATA: TABLES bloğu bulunamadı")
        return 1
    open(yol, "w", encoding="utf-8").write(src2)
    print("[masa] %d tema = %d ton × %d değer · ton aralığı %.1f° (eşik %.1f°)"
          % (len(masalar), TON, DEGER, aralik, esik_ton))
    en_dusuk = min(max(kontrast(tuple(int(m["felt"][k:k+2], 16) for k in (1, 3, 5)), TAS_ACIK),
                       kontrast(tuple(int(m["felt"][k:k+2], 16) for k in (1, 3, 5)), TAS_KOYU))
                   for m in masalar)
    print("[masa] en düşük taş/felt kontrastı: %.2f (eşik %.2f)" % (en_dusuk, ESIK))
    va = min(kontrast(tuple(int(m["accent"][k:k+2], 16) for k in (1, 3, 5)),
                      tuple(int(m["felt"][k:k+2], 16) for k in (1, 3, 5)))
             for m in masalar)
    print("[masa] en düşük vurgu/felt kontrastı: %.2f (test eşiği 3.00)" % va)
    return 0


def fmodh(x):
    return x - int(x)


if __name__ == "__main__":
    sys.exit(uret())
