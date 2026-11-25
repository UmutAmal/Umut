#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""night-hunt SİLAH KATALOĞU — 3'ten 24'e.

## NEDEN BU EKSEN

`scripts/core/weapons.gd` dosyasının başındaki not bu oyunun silah felsefesini
zaten yazmış ve o felsefe ölçümle de doğrulanmış:

    "HER SİLAH FARKLI BİR SORUYA CEVAP OLMALI. Referansta silahlar çoğunlukla
     'aynı şey ama daha çok hasar'dır; o tasarım seçim üretmez."

İlk sürümde tabanca üç mesafede de kazanıyordu (etkin DPS 74,4 sabit) ve
`weapon_test` bunu yakaladı: pompalı ile tüfek dekordu. Yani bu oyunda silah
eklemek, sayı büyütmek DEĞİL, TAKAS UZAYINA yeni bir nokta koymaktır.

## KADEME ADIMI HİSSEDİLİR OLMAK ZORUNDA

İlk sürüm 6 aile × 4 kademe kurdu ve `weapon_test` onu reddetti: bitişik
kademeler yedi eksenin yalnız birinde %35'ten fazla ayrışıyordu. Yani
"Tabanca" ile "Uzun Tabanca" oyuncu için AYNI silahtı, sayıları biraz
farklıydı. Bu, tam da bu dosyanın reddettiği "aynı şey ama daha çok hasar"
tasarımının kademe kılığına girmiş hâliydi.

Düzeltme kademe sayısını AZALTIP aile sayısını artırmak oldu: 8 aile × 3
kademe. Sebebi aritmetik: bir kademe adımının hissedilmesi için eksenin
en az %35 oynaması gerekir (m ≤ 0,65 ya da m ≥ 1,54). Dört kademede bu
adımlar üst uçta saçma sayılara varıyordu (dakikada 1900 atış, 5900 piksel
menzil); üç kademede aynı adım makul bir uçta bitiyor. Kaybedilen çeşitlilik
aile ekleyerek geri alındı — ki bu zaten daha iyisi: yeni aile yeni SORU
demek, yeni kademe yalnız aynı sorunun daha uç cevabı.

## GRAMER — ATIŞ, BİR TAKAS DEMETİDİR

Bir silah yedi eksende bir noktadır: hasar · saçma sayısı · saçılma · atış
hızı · delme · şarjör · menzil (artı itki ve patlama yarıçapı). 24 silah bu
uzaya rastgele serpilmez; ALTI AİLE olarak kurulur ve her aile bir soruya
cevap verir:

    NİŞAN     tek isabet, dar saçılma      → uzuv nişanı, seçici öldürme
    SAÇMA     çok saçma, geniş saçılma     → dibindeki kalabalık
    DELİCİ    yüksek delme, uzun menzil    → sıralı gelen hat
    HIZLI     yüksek atış hızı, iri şarjör → sürekli baskı, orta mesafe
    AĞIR      devasa itki                  → yaklaşanı geri atmak, yer açmak
    PATLAYICI alan hasarı                  → dağılmış kümeyi toplamak

## KADEME TAKASTIR, YÜKSELTME DEĞİL

Her ailenin dört kademesi var ama kademe "her yönden daha iyi" DEĞİLDİR.
Kademe, ailenin GÜCÜNÜ artırırken ailenin ZAAFINI da derinleştirir:

    NİŞAN     kademe ↑ → saçılma ↓ hasar ↑   ama atış hızı ↓ şarjör ↓
    SAÇMA     kademe ↑ → saçma ↑ itki ↑      ama menzil ↓ şarjör ↓
    DELİCİ    kademe ↑ → delme ↑ menzil ↑    ama atış hızı ↓ şarjör ↓
    HIZLI     kademe ↑ → atış hızı ↑ şarjör ↑ ama saçılma ↑ hasar ↓
    AĞIR      kademe ↑ → itki ↑ hasar ↑      ama atış hızı ↓ menzil ↓
    PATLAYICI kademe ↑ → yarıçap ↑ hasar ↑   ama atış hızı ↓ şarjör ↓

Bu yüzden 4. kademe 1. kademeyi EZMEZ; farklı bir oyuncuya yarar. Üretici
bunu iddia etmekle kalmaz, PARETO kontrolüyle doğrular: hiçbir silah başka
bir silah tarafından yedi eksenin hepsinde geçilmemeli. Geçiliyorsa o silah
ölü içeriktir — oyuncunun onu seçmesi için hiçbir sebep yoktur.

## KAP

24 silah katalogda, oyuncu bir koşuda İKİ tanesi taşır (birincil + ikincil).
Taşınan çiftin seçimi koşu öncesi verilen karardır; koşu içinde ikisi
arasında geçiş yapılır. Silahlar dalga ilerledikçe açılır, yani ilk koşuda
24 seçenekle karşılaşan bir oyuncu yoktur.
"""

import json
import os

CIKTI = os.path.join(os.path.dirname(__file__), "..", "..",
                     "games", "night-hunt", "data", "content", "silahlar.json")

# ── AİLELER ─────────────────────────────────────────────────────────────────
# taban: kademe 1 değerleri · adim: kademe başına değişim (çarpan ya da toplam)
AILELER = [
    {
        "id": "nisan", "reload": 1.0, "ad": "Nişan", "ses": "atis_tabanca",
        "soru": "seçici öldürme — uzva nişan al",
        "taban": {"damage": 21.0, "pellets": 1, "spread": 0.010, "rpm": 260.0,
                  "pierce": 0, "mag": 14, "range": 520.0, "impulse": 120.0,
                  "recoil": 80.0, "patlama": 0.0},
        # güç: saçılma daralır, hasar artar · zaaf: atış hızı ve şarjör düşer
        "adim": {"spread": 0.60, "damage": 1.55, "rpm": 0.64, "mag": 0.55},
        "adlar": ["Tabanca", "Uzun Tabanca", "Avcı Tabancası"],
    },
    {
        "id": "sacma", "reload": 1.9, "ad": "Saçma", "ses": "atis_pompali",
        "soru": "dibindeki kalabalık",
        "taban": {"damage": 15.0, "pellets": 8, "spread": 0.115, "rpm": 85.0,
                  "pierce": 0, "mag": 8, "range": 300.0, "impulse": 260.0,
                  "recoil": 340.0, "patlama": 0.0},
        # güç: saçma ve itki artar · zaaf: menzil ve şarjör düşer
        "adim": {"pellets": 1.70, "impulse": 1.60, "rpm": 0.58, "mag": 0.50},
        "adlar": ["Pompalı", "Çift Namlu", "Kalabalık Süpürgesi"],
    },
    {
        "id": "delici", "reload": 1.8, "ad": "Delici", "ses": "atis_tufek",
        "soru": "sıralı gelen hat",
        "taban": {"damage": 46.0, "pellets": 1, "spread": 0.004, "rpm": 55.0,
                  "pierce": 2, "mag": 8, "range": 1600.0, "impulse": 430.0,
                  "recoil": 270.0, "patlama": 0.0},
        # güç: delme ve menzil artar · zaaf: atış hızı ve şarjör düşer
        "adim": {"pierce": 2.00, "damage": 1.60, "rpm": 0.62, "mag": 0.50},
        "adlar": ["Tüfek", "Zırh Delen", "Hat Kesen"],
    },
    {
        "id": "hizli", "reload": 2.2, "ad": "Hızlı", "ses": "atis_tabanca",
        "soru": "sürekli baskı, orta mesafe",
        "taban": {"damage": 8.0, "pellets": 1, "spread": 0.030, "rpm": 380.0,
                  "pierce": 0, "mag": 30, "range": 620.0, "impulse": 60.0,
                  "recoil": 60.0, "patlama": 0.0},
        # güç: atış hızı ve şarjör artar · zaaf: saçılma büyür, hasar düşer
        "adim": {"rpm": 1.55, "mag": 1.60, "spread": 1.60, "damage": 0.62},
        "adlar": ["Hafif Makineli", "Seri Ateş", "Fırtına"],
    },
    {
        "id": "agir", "reload": 2.4, "ad": "Ağır", "ses": "atis_pompali",
        "soru": "yaklaşanı geri at, yer aç",
        "taban": {"damage": 28.0, "pellets": 1, "spread": 0.022, "rpm": 70.0,
                  "pierce": 0, "mag": 5, "range": 320.0, "impulse": 900.0,
                  "recoil": 420.0, "patlama": 0.0},
        # güç: itki ve hasar artar · zaaf: atış hızı ve menzil düşer
        "adim": {"impulse": 1.60, "damage": 1.55, "rpm": 0.62, "range": 0.60},
        "adlar": ["Balyoz", "Koç Başı", "Duvar Yıkan"],
    },
    {
        "id": "patlayici", "reload": 2.6, "ad": "Patlayıcı", "ses": "atis_tufek",
        "soru": "dağılmış kümeyi topla",
        "taban": {"damage": 26.0, "pellets": 1, "spread": 0.040, "rpm": 36.0,
                  "pierce": 0, "mag": 4, "range": 700.0, "impulse": 320.0,
                  "recoil": 300.0, "patlama": 110.0},
        # güç: patlama yarıçapı ve hasar artar · zaaf: atış hızı ve şarjör düşer
        "adim": {"patlama": 1.55, "damage": 1.55, "rpm": 0.62, "mag": 0.55},
        "adlar": ["Bombaatar", "Salkım", "Yıkım"],
    },
    {
        "id": "uzun", "reload": 2.8, "ad": "Uzun", "ses": "atis_tufek",
        "soru": "çok uzaktaki tek dayanıklı hedef",
        # `delici` ailesiyle çakışıyordu (ikisi de yavaş, güçlü, uzun).
        # Ayrım keskinleştirildi: `uzun` tek atışta çok daha ağır vurur,
        # çok daha yavaş atar ve DELMEZ. Delici bir HAT keser, uzun bir
        # HEDEF düşürür — iki farklı soru.
        "taban": {"damage": 120.0, "pellets": 1, "spread": 0.0090, "rpm": 16.0,
                  "pierce": 0, "mag": 4, "range": 2600.0, "impulse": 500.0,
                  "recoil": 520.0, "patlama": 0.0},
        # güç: hasar ve isabet · zaaf: atış hızı ve şarjör
        # Kimliği MENZİL. Saçılmayı daraltmıyor: en dar saçılma `nisan`
        # ailesinin imzası ve iki ailenin aynı imzayı taşıması, ikisinden
        # birini gereksiz kılar.
        "adim": {"damage": 1.60, "rpm": 0.62, "mag": 0.50, "impulse": 1.60},
        "adlar": ["Keskin Nişancı", "Uzun Menzil", "Gece Gözü"],
    },
    {
        "id": "hafif", "reload": 1.1, "ad": "Hafif", "ses": "atis_tabanca",
        "soru": "mermi derdi olmadan dibindekini eritmek",
        # İlk sürümde bu aile `hizli`nın kısa menzillisiydi ve test dört çiftte
        # "birbirine benziyor" dedi — haklıydı, aynı sorunun cevabıydı.
        # Kimliği TERSİNE çevrildi: iri tambur ama YAVAŞ tempo. Artık
        # "sürekli baskı" değil "hiç durmadan, ağır ağır" demek.
        "taban": {"damage": 12.0, "pellets": 1, "spread": 0.090, "rpm": 110.0,
                  "pierce": 0, "mag": 120, "range": 160.0, "impulse": 70.0,
                  "recoil": 30.0, "patlama": 0.0},
        # güç: atış hızı ve şarjör · zaaf: hasar ve saçılma
        "adim": {"mag": 1.60, "spread": 1.60, "damage": 0.62, "rpm": 0.62},
        "adlar": ["Tamburlu", "Ağır Tambur", "Değirmen"],
    },
]

KADEME = 3
# Silah açılış eşiği: kaçıncı dalgadan sonra kataloğa girer.
# İlk koşuda 24 seçenekle karşılaşan oyuncu yoktur.
ACILIS = [1, 6, 13]

# TAMSAYI EKSENLERDE YUVARLAMA ADIMI YİYEBİLİR: 6 × 0,60 = 3,6 → 4, yani
# tasarlanan %40'lık adım %33'e iniyor ve "iki silah birbirine benziyor"
# ölçütünün altında kalıyor. Bu yüzden tamsayı eksenlerin adımları daha
# cesur seçildi (0,55 · 1,70 · 2,00) — kâğıttaki oran değil, YUVARLANMIŞ
# sonuç önemli.
TAMSAYI = ("pellets", "pierce", "mag")


def uret():
    silahlar = []
    for aile in AILELER:
        for k in range(KADEME):
            d = dict(aile["taban"])
            # DOLUM SÜRESİ: aile tabanı, kademeyle ağırlaşır. Büyük şarjör ve
            # ağır mekanizma daha yavaş dolar; bu, kademenin bedelinin bir
            # parçası.
            d["reload"] = round(float(aile["reload"]) * (1.15 ** k), 2)
            for alan, carpan in aile["adim"].items():
                d[alan] = d[alan] * (carpan ** k)
            for alan in TAMSAYI:
                d[alan] = max(1 if alan != "pierce" else 0, int(round(d[alan])))
            for alan in ("damage", "rpm", "range", "impulse", "recoil", "patlama"):
                d[alan] = round(d[alan], 1)
            d["spread"] = round(d["spread"], 4)
            d.update({
                "id": "%s_%d" % (aile["id"], k + 1),
                "ad": aile["adlar"][k],
                "aile": aile["id"],
                "aile_ad": aile["ad"],
                "kademe": k + 1,
                "ses": aile["ses"],
                "acilis_dalga": ACILIS[k],
                "not": aile["soru"],
            })
            silahlar.append(d)
    return silahlar


EKSEN = ["damage", "pellets", "spread", "rpm", "pierce", "mag", "range",
         "impulse", "patlama"]
# Saçılma TERS eksendir: küçük olan iyidir. Pareto karşılaştırmasında bunu
# unutmak, dar saçılmalı silahları "kötü" saydırıp yanlış eleme yapardı.
TERS = {"spread"}


def _iyi_mi(a, b, alan):
    """a, b'den bu eksende iyi mi (eşitlik iyi sayılmaz)."""
    if alan in TERS:
        return a[alan] < b[alan]
    return a[alan] > b[alan]


def _esit_mi(a, b, alan):
    return abs(float(a[alan]) - float(b[alan])) < 1e-9


def pareto_ezilenler(silahlar):
    """b, a'yı TÜM eksenlerde geçiyor (ve en az birinde kesin iyi) ise a ezilir.
    Ezilen silahı seçmek için hiçbir sebep yoktur — ölü içeriktir."""
    ezilen = []
    for a in silahlar:
        for b in silahlar:
            if a is b:
                continue
            kotu = False
            en_az_bir = False
            for alan in EKSEN:
                if _esit_mi(a, b, alan):
                    continue
                if _iyi_mi(b, a, alan):
                    en_az_bir = True
                else:
                    kotu = True
                    break
            if not kotu and en_az_bir:
                ezilen.append((a["id"], b["id"]))
                break
    return ezilen


# Oyunun ve testlerin OKUDUĞU alanlar. Biri eksikse Godot tarafında sessiz
# sıfır döner ve ölçüm boşa çıkar: ilk sürümde `reload` unutulmuştu, bütün
# etkin DPS'ler 0 oldu ve `weapon_test` "hiçbir mesafede net kazanan yok"
# dedi — yani veri bozukken tasarım hatası raporladı.
# Boşta kalan ölçüt, olmayan ölçütten kötüdür.
ZORUNLU = ("id", "ad", "damage", "pellets", "spread", "rpm", "recoil",
           "pierce", "mag", "reload", "range", "impulse", "patlama", "ses",
           "aile", "kademe", "acilis_dalga")


def dogrula(silahlar):
    hata = []
    for w in silahlar:
        for alan in ZORUNLU:
            if alan not in w:
                hata.append("%s: zorunlu alan eksik: %s" % (w.get("id", "?"), alan))
    if len(silahlar) != len(AILELER) * KADEME:
        hata.append("silah sayısı %d, beklenen %d"
                    % (len(silahlar), len(AILELER) * KADEME))

    ez = pareto_ezilenler(silahlar)
    for a, b in ez:
        hata.append("%s silahı %s tarafından TÜM eksenlerde eziliyor — "
                    "onu seçmek için sebep yok" % (a, b))

    # Her aile kendi imza ekseninde açık ara önde olmalı; yoksa aile bir
    # soruya cevap vermiyor, yalnız başka bir ailenin soluk kopyası oluyor.
    # HER AİLENİN İMZASI KENDİNE AİT OLMALI. İki aile aynı eksende zirve
    # yaparsa biri diğerinin soluk kopyasıdır ve oyuncunun onu seçmesi için
    # sebep kalmaz. İlk sürümde `uzun` ailesi `nisan`ın saçılmasını, `hafif`
    # ailesi de `hizli`nın atış hızını geçiyordu — ikisi de düzeltildi:
    # `uzun`un kimliği MENZİL, `hafif`in kimliği ŞARJÖR oldu.
    imza = {"nisan": ("spread", False), "sacma": ("pellets", True),
            "delici": ("pierce", True), "hizli": ("rpm", True),
            "agir": ("impulse", True), "patlayici": ("patlama", True),
            "uzun": ("range", True), "hafif": ("mag", True)}
    for aid, (alan, buyuk) in imza.items():
        bizim = [w for w in silahlar if w["aile"] == aid]
        digerleri = [w for w in silahlar if w["aile"] != aid]
        if buyuk:
            en_iyi = max(w[alan] for w in bizim)
            rakip = max(w[alan] for w in digerleri)
            if en_iyi <= rakip:
                hata.append("%s ailesi imza ekseninde (%s) önde değil: %.3f ≤ %.3f"
                            % (aid, alan, en_iyi, rakip))
        else:
            en_iyi = min(w[alan] for w in bizim)
            rakip = min(w[alan] for w in digerleri)
            if en_iyi >= rakip:
                hata.append("%s ailesi imza ekseninde (%s) önde değil: %.4f ≥ %.4f"
                            % (aid, alan, en_iyi, rakip))

    # Kimlikler tekil
    ids = [w["id"] for w in silahlar]
    if len(ids) != len(set(ids)):
        hata.append("tekrarlayan kimlik var")

    # Açılış: her kademe ulaşılabilir bir dalgada açılmalı
    for w in silahlar:
        if w["acilis_dalga"] < 1 or w["acilis_dalga"] > 30:
            hata.append("%s açılış dalgası %d — ulaşılamaz"
                        % (w["id"], w["acilis_dalga"]))
    return hata


def main():
    silahlar = uret()
    hata = dogrula(silahlar)
    if hata:
        for h in hata:
            print("HATA: " + h)
        raise SystemExit(1)
    yol = os.path.normpath(CIKTI)
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with open(yol, "w", encoding="utf-8") as f:
        json.dump({"silahlar": silahlar}, f, ensure_ascii=False, indent=1)
    print("[silah] %d silah = %d aile × %d kademe"
          % (len(silahlar), len(AILELER), KADEME))
    print("[silah] Pareto: ezilen silah yok — her silahın bir sebebi var")
    print("[silah] kap: katalog %d · koşuda taşınan 2 · açılış dalgaları %s"
          % (len(silahlar), ACILIS))
    print("  %-18s %-10s %6s %5s %7s %6s %6s %6s %7s %7s"
          % ("ad", "aile", "hasar", "saçma", "saçılma", "atış", "delme",
             "şarjör", "menzil", "itki"))
    for w in silahlar:
        print("  %-18s %-10s %6.1f %5d %7.4f %6.0f %6d %6d %7.0f %7.0f"
              % (w["ad"], w["aile"], w["damage"], w["pellets"], w["spread"],
                 w["rpm"], w["pierce"], w["mag"], w["range"], w["impulse"]))


if __name__ == "__main__":
    main()
