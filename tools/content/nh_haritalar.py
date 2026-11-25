#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""night-hunt HARİTA KATALOĞU — 1'den 8'e.

## NEDEN BU EKSEN

night-hunt'ta harita bir arka plan değil, bir TAKTİK ZEMİNDİR. Oyuncu tek
bir eksende koşuyor, düşman iki yandan geliyor ve gece görüşü kısıtlıyor.
Bu üçlüde arazinin biçimi şu soruları belirliyor:

    · Sırtımı dayayacak yer var mı?          (tutunma)
    · Kaçarken zemin beni yavaşlatıyor mu?   (kaçış)
    · Uzağı görebiliyor muyum?               (menzil)
    · Düşman bana tek koridordan mı geliyor? (huni)

Sekiz harita, sekiz kez aynı taktiği ödüllendiriyorsa o SEKİZ HARİTA DEĞİL,
BİR HARİTANIN SEKİZ BOYASIDIR. Bu yüzden her harita bir profil KURALI ve
bir taktik vaadi taşıyor; testi de tam bunu ölçüyor (aynı bot sekiz haritada
farklı hayatta kalma dağılımı vermeli).

## ARAZİ NASIL TANIMLANIR

`systems/terrain.gd` araziyi sütun yükseklikleriyle kuruyor: her sütun 0-4
kademe. Harita, o sütun dizisini üreten KURALDIR:

    duz        sabit yükseklik, sapma yok
    tepeler    yumuşak rastgele yürüyüş (özgün davranış)
    kanyon     kenarlar yüksek, orta düz
    basamak    tek yönlü tırmanış
    cukur      ortada derin çanak
    sirtlar    sırayla yüksek-alçak
    duvar      tek bir yüksek blok, gerisi düz
    adalar     yüksek platformlar, aralarında alçak boşluklar

## GEÇİLEBİLİRLİK ZORUNLU

Bitişik iki sütun arasındaki kademe farkı 1'i aşarsa düşman tırmanamaz ve
oyuncuya ULAŞAMAZ. Ulaşamayan düşman ölmez, dalga bitmez, oyun KİLİTLENİR.
Bu yüzden üretici her profili düzleştirme geçişinden geçirir ve farkı en
çok 1 kademede tutar. Kural iddia değil, çıktı üzerinde DOĞRULANIR.
"""

import json
import os

CIKTI = os.path.join(os.path.dirname(__file__), "..", "..",
                     "games", "night-hunt", "data", "content", "haritalar.json")

GENISLIK = 70          # sütun sayısı — terrain.build(70, ...) ile aynı
EN_YUKSEK = 4
MAKS_FARK = 1          # bitişik sütunlar arası en çok kademe farkı


def _duz(i, n):
    return 1


def _tepeler(i, n):
    # Özgün davranışın deterministik karşılığı: yumuşak dalga + küçük kırılma
    return int(round(1.6 + 1.4 * _sin(i * 0.18)))


def _kanyon(i, n):
    kenar = max(0.0, 1.0 - min(i, n - 1 - i) / (n * 0.18))
    return int(round(kenar * EN_YUKSEK))


def _basamak(i, n):
    return int(i * EN_YUKSEK / max(n - 1, 1))


def _cukur(i, n):
    orta = abs(i - (n - 1) / 2.0) / ((n - 1) / 2.0)
    return int(round(orta * 3.0))


def _sirtlar(i, n):
    return 3 if (i // 5) % 2 == 0 else 0


def _duvar(i, n):
    return 4 if abs(i - int(n * 0.62)) <= 2 else 1


def _adalar(i, n):
    return 3 if (i // 4) % 2 == 0 else 1


def _sin(x):
    # math.sin yerine küçük bir Taylor değil — math kullanmak serbest, ama
    # profilin okunur kalması için ayrı fonksiyon.
    import math
    return math.sin(x)


HARITALAR = [
    {
        "id": "duzluk", "ad": "Düzlük", "profil": "duz",
        "taktik": "menzil — saklanacak yer yok, uzaktan biçmek gerek",
        "varil": 6, "gorus": 1.25, "dogus_mesafe": 700.0, "acilis_dalga": 1,
    },
    {
        "id": "tepeler", "ad": "Tepeler", "profil": "tepeler",
        "taktik": "kaçış — sürekli hareket, sürekli açı değiştirme",
        "varil": 10, "gorus": 1.00, "dogus_mesafe": 620.0, "acilis_dalga": 1,
    },
    {
        "id": "kanyon", "ad": "Kanyon", "profil": "kanyon",
        "taktik": "huni — düşman ortadan geliyor, kenarlar sırt veriyor",
        "varil": 14, "gorus": 0.85, "dogus_mesafe": 560.0, "acilis_dalga": 3,
    },
    {
        "id": "basamak", "ad": "Basamak", "profil": "basamak",
        "taktik": "geri çekilme — yukarı doğru çekilerek yükseklik kazanmak",
        "varil": 8, "gorus": 1.10, "dogus_mesafe": 660.0, "acilis_dalga": 5,
    },
    {
        "id": "cukur", "ad": "Çukur", "profil": "cukur",
        "taktik": "yakın dövüş — ortada sıkışırsın, dibe inen kazanır",
        "varil": 12, "gorus": 0.75, "dogus_mesafe": 500.0, "acilis_dalga": 8,
    },
    {
        "id": "sirtlar", "ad": "Sırtlar", "profil": "sirtlar",
        "taktik": "görüş kesme — sırtın arkasına geçip nefes almak",
        "varil": 9, "gorus": 0.80, "dogus_mesafe": 600.0, "acilis_dalga": 11,
    },
    {
        "id": "duvar", "ad": "Duvar", "profil": "duvar",
        "taktik": "tutunma — duvara sırtını ver, tek yönden karşıla",
        "varil": 7, "gorus": 1.05, "dogus_mesafe": 640.0, "acilis_dalga": 14,
    },
    {
        "id": "adalar", "ad": "Adalar", "profil": "adalar",
        "taktik": "hareket — platformlar arası sıçrayarak kalabalığı bölmek",
        "varil": 11, "gorus": 0.90, "dogus_mesafe": 580.0, "acilis_dalga": 18,
    },
]

PROFILLER = {
    "duz": _duz, "tepeler": _tepeler, "kanyon": _kanyon, "basamak": _basamak,
    "cukur": _cukur, "sirtlar": _sirtlar, "duvar": _duvar, "adalar": _adalar,
}


def duzlestir(cols):
    """Bitişik farkı en çok MAKS_FARK'a indir.

    ULAŞILAMAYAN DÜŞMAN OYUNU KİLİTLER: dalga hiç bitmez, oyuncu sonsuza
    kadar bekler. `sirtlar`, `duvar` ve `adalar` profilleri tanımları gereği
    3-4 kademelik sıçramalar üretiyor; bu geçiş onları yürünebilir rampalara
    çeviriyor. Profilin KİMLİĞİ korunuyor (sırt hâlâ sırt), yalnız kenarları
    yumuşuyor."""
    c = list(cols)
    for _ in range(EN_YUKSEK * 3):
        degisti = False
        for i in range(len(c) - 1):
            if c[i + 1] - c[i] > MAKS_FARK:
                c[i + 1] = c[i] + MAKS_FARK
                degisti = True
            elif c[i] - c[i + 1] > MAKS_FARK:
                c[i] = c[i + 1] + MAKS_FARK
                degisti = True
        if not degisti:
            break
    return c


def uret():
    out = []
    for h in HARITALAR:
        f = PROFILLER[h["profil"]]
        ham = [max(0, min(EN_YUKSEK, f(i, GENISLIK))) for i in range(GENISLIK)]
        cols = duzlestir(ham)
        d = dict(h)
        d["sutunlar"] = cols
        d["genislik"] = GENISLIK
        # Ölçülen karakter: profil ne kadar engebeli, ne kadar açık.
        d["engebe"] = round(sum(abs(cols[i + 1] - cols[i])
                                for i in range(len(cols) - 1)) / float(len(cols)), 3)
        d["ortalama_yukseklik"] = round(sum(cols) / float(len(cols)), 3)
        out.append(d)
    return out


def dogrula(haritalar):
    hata = []
    if len(haritalar) != 8:
        hata.append("harita sayısı %d, 8 bekleniyor" % len(haritalar))
    for h in haritalar:
        c = h["sutunlar"]
        # GEÇİLEBİLİRLİK
        for i in range(len(c) - 1):
            if abs(c[i + 1] - c[i]) > MAKS_FARK:
                hata.append("%s: %d→%d sütununda %d kademelik sıçrama — "
                            "düşman tırmanamaz, dalga hiç bitmez"
                            % (h["id"], i, i + 1, abs(c[i + 1] - c[i])))
                break
        if len(c) != GENISLIK:
            hata.append("%s: %d sütun, %d bekleniyor" % (h["id"], len(c), GENISLIK))
        if h["acilis_dalga"] < 1 or h["acilis_dalga"] > 24:
            hata.append("%s: açılış dalgası %d — ulaşılamaz"
                        % (h["id"], h["acilis_dalga"]))
    # KARAKTER: iki harita aynı profili vermemeli. Aynı sütun dizisi, aynı
    # haritadır — adı ve taktiği farklı olsa bile.
    for i in range(len(haritalar)):
        for j in range(i + 1, len(haritalar)):
            if haritalar[i]["sutunlar"] == haritalar[j]["sutunlar"]:
                hata.append("%s ile %s aynı araziyi veriyor — biri gereksiz"
                            % (haritalar[i]["id"], haritalar[j]["id"]))
    # ENGEBE DAĞILIMI: hepsi aynı engebedeyse "farklı taktik" iddiası boştur.
    eng = sorted(h["engebe"] for h in haritalar)
    if eng[-1] - eng[0] < 0.20:
        hata.append("engebe aralığı çok dar (%.3f-%.3f) — haritalar birbirinin "
                    "aynı, taktik farkı iddiası ölçülemez" % (eng[0], eng[-1]))
    return hata


def main():
    h = uret()
    hata = dogrula(h)
    if hata:
        for x in hata:
            print("HATA: " + x)
        raise SystemExit(1)
    yol = os.path.normpath(CIKTI)
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with open(yol, "w", encoding="utf-8") as f:
        json.dump({"haritalar": h}, f, ensure_ascii=False, indent=1)
    print("[harita] %d harita · geçilebilirlik: her bitişik fark ≤ %d"
          % (len(h), MAKS_FARK))
    print("  %-10s %-9s %7s %7s %7s %7s  taktik"
          % ("ad", "profil", "engebe", "ort.yük", "görüş", "açılış"))
    for x in h:
        print("  %-10s %-9s %7.3f %7.2f %7.2f %7d  %s"
              % (x["ad"], x["profil"], x["engebe"], x["ortalama_yukseklik"],
                 x["gorus"], x["acilis_dalga"], x["taktik"]))


if __name__ == "__main__":
    main()
