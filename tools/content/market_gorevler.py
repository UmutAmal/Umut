#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-market GÜNLÜK GÖREV HAVUZU.

═══════════════════════════════════════════════════════════════════════════
NEDEN HAVUZ, NEDEN SABİT LİSTE DEĞİL
═══════════════════════════════════════════════════════════════════════════

Travel Town'da günde 9-35 görev var ve zincir hiç bitmiyor. Sabit bir liste
yazmak iki sorun doğurur: (a) liste bitince zincir de biter, (b) her oyuncu
aynı sırayı görür ve ikinci gün tahmin edilebilir olur.

Bunun yerine bir HAVUZ tanımlanır; zincir havuzdan sırayla besleyip döner.
Hedefler `gorev_zinciri.gd::gun_basi()` tarafından oyuncunun birikmiş işine
göre YENİDEN AYARLANIR — bu yüzden buradaki `hedef` bir BAŞLANGIÇ değeridir,
son söz değil.

═══════════════════════════════════════════════════════════════════════════
TÜRLER OYUNUN GERÇEK FİİLLERİNDEN SEÇİLDİ
═══════════════════════════════════════════════════════════════════════════

Görev, oyuncuyu zaten yaptığı şeyi yapmaya davet etmeli; yeni bir angarya
icat etmemeli. bibo-market'in fiilleri: birleştir · servis et · sat ·
jeneratör kullan · üst kademeye çık.

"Üst kademeye çık" bilinçli olarak SEYREK: her gün istenirse ilerleme
zorlaması olur ve oyuncu tahtayı boşaltmaya korkar.
"""
import json, os, sys

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "bibo-market"))
YOL = os.path.join(KOK, "data", "content", "gorevler.json")

# (tur, hedef, ad)
# Hedefler bir GÜNLÜK oturumda ulaşılabilir olmalı: gün hedefi 4+gün müşteri,
# oyuncu tipik olarak 15-40 birleşme yapıyor. 60 birleşme istemek görevi
# "yarın" işine çevirir ve günlük zincir kırılır.
HAVUZ = [
    ("birlesme", 8,  "8 ürün birleştir"),
    ("servis",   3,  "3 müşteriye hizmet et"),
    ("satis",    4,  "4 ürün sat"),
    ("birlesme", 12, "12 ürün birleştir"),
    ("jenerator", 5, "5 kez jeneratör kullan"),
    ("servis",   5,  "5 müşteriye hizmet et"),
    ("birlesme", 16, "16 ürün birleştir"),
    ("satis",    6,  "6 ürün sat"),
    ("kademe",   1,  "1 kez yeni kademe aç"),
    ("servis",   7,  "7 müşteriye hizmet et"),
    ("birlesme", 20, "20 ürün birleştir"),
    ("jenerator", 8, "8 kez jeneratör kullan"),
]

# Ödüller: her görev üç paradan BİRİNİ verir. Hepsini birden vermek
# paraların ayrımını yok eder — "hangisini biriktireyim" sorusu kalmaz.
ODUL_DONGU = [
    {"para": "coin", "adet": 25},
    {"para": "malzeme", "adet": 4},
    {"para": "coin", "adet": 40},
    {"para": "elmas", "adet": 1},
]


def uret():
    hatalar = []
    TURLER = {"birlesme", "servis", "satis", "jenerator", "kademe"}
    cikti = []
    for i, (tur, hedef, ad) in enumerate(HAVUZ):
        if tur not in TURLER:
            hatalar.append("bilinmeyen tür: %s" % tur)
        if hedef < 1:
            hatalar.append("%s: hedef %d — en az 1 olmalı" % (ad, hedef))
        cikti.append({
            "sira": i, "tur": tur, "hedef": hedef, "ad": ad,
            "odul": ODUL_DONGU[i % len(ODUL_DONGU)],
        })

    adlar = [g["ad"] for g in cikti]
    if len(adlar) != len(set(adlar)):
        hatalar.append("görev adı yineleniyor")

    # HER TÜR EN AZ BİR KEZ GEÇMELİ: geçmeyen tür, oyunun bir fiilinin hiç
    # ödüllendirilmemesi demektir.
    for t in TURLER:
        if not any(g["tur"] == t for g in cikti):
            hatalar.append("tür hiç kullanılmamış: %s" % t)

    # ELMAS SEYREK OLMALI: sert para her dört görevde bir. Daha sık olursa
    # "sert para" olmaktan çıkar.
    elmas = sum(1 for g in cikti if g["odul"]["para"] == "elmas")
    if elmas > len(cikti) / 3:
        hatalar.append("elmas ödülü çok sık: %d/%d" % (elmas, len(cikti)))

    if hatalar:
        for h in hatalar:
            print("HATA: %s" % h)
        return 1

    json.dump(cikti, open(YOL, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    from collections import Counter
    print("[gorev] %d görev · türler: %s" % (len(cikti),
          dict(Counter(g["tur"] for g in cikti))))
    print("[gorev] ödüller: %s" % dict(Counter(g["odul"]["para"] for g in cikti)))
    return 0


if __name__ == "__main__":
    sys.exit(uret())
