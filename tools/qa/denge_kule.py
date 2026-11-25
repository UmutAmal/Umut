#!/usr/bin/env python3
"""KULE OYUNU ÖZGÜNLÜK KAPISI — zamanlama dışında bir karar var mı?

NEDEN VAR
─────────
Tower Bloxx / Stack ailesi **çözülmüş** bir tür: vinç sallanır, oyuncu
dokunur, taşan kısım kesilir, kule daralır. Yüzlerce klonun hepsi bu
çekirdeği paylaşıyor ve hiçbirinde oyuncunun ZAMANLAMA dışında bir kararı
yok. Stüdyo standardı §2.3b tek eksenli mekaniği kapıya sokmaz.

Sahibin cümlesi fanteziyi tanımlıyor: *"Binayı YIKMADAN kule dikme oyunu."*
Yani devrilme bir ceza değil, kaçınılan bir son; oyun inşa oyunu.

`docs/YENI_PROJELER_ARGE.md` ekinde üç aday karar ekseni yazıldı. Bu araç
onları kâğıt prototip olarak koşturur. **Üçü de ölebilir.**

ORTAK TABAN
───────────
Tek boyutlu model (tür gerçekte de tek boyutludur: yalnız yatay hizalama
önemli). Kule bir aralık yığını; vinç yatay salınır; bırakılan blok alttaki
blokla ÖRTÜŞTÜĞÜ kadar kalır, taşan kısım kesilir. Örtüşme sıfıra inerse
kule devrilir ve oyun biter. Yükseldikçe vinç hızlanır.

Puan: **yaşanabilir alan** — yerleşen her katın genişliklerinin toplamı.
Yükseklik tek başına puan DEĞİL; sahibinin "bina" vurgusu bunu gerektiriyor
ve tür klonlarının tamamında puan = yükseklik olduğu için ayrışma da burada.

ÜÇ ADAY
───────
  D İKİ VİNÇ   — aynı anda iki blok salınır (geniş-yavaş · dar-hızlı);
                 oyuncu hangisini bırakacağını SEÇER
  E KAT İŞLEVİ — her kat bir işlev taşır (konut · asansör · su); kule ancak
                 işlevler dengeliyse tam puan verir
  F RÜZGÂR     — yükseldikçe yanal rüzgâr artar; blok bırakıldıktan sonra
                 sürüklenir, oyuncu bunu önceden hesaba katmalı

DÖRT POLİTİKA — biri KONTROL
────────────────────────────
  nisanci : altındaki katın merkezine en yakın anda bırak
  genis   : sonuçta EN GENİŞ katı veren seçeneği/anı seç
  plan    : işlev dengesini ve genişliği birlikte gözet (E için anlamlı)
  sabit   : ★ KONTROL — salınımın sabit bir fazında bırak, nişan alma

★ `sabit` SIFIR HİPOTEZİDİR. Nişan almayan politika kazanıyorsa oyun
  zamanlamayı ödüllendirmiyordur (bkz. `denge_bb.py`, yerinde duran botun
  %96,6 puan alması).

GEÇME ÖLÇÜTLERİ: yayılım ≥%5 (gürültünün üstünde) · baskınlık <2,5× ·
kontrol <%85 · tıkanma yok (ortalama kat sayısı tabanın %55'inin altına
düşmesin).

⚠ SINIR: oyuncu modeli, oyuncu değil. Gerçek oyuncunun zamanlama hatası
`DOKUNMA_SAPMASI` ile modelleniyor (ölçülmüş bir insan tepki dağılımı değil,
KABUL EDİLMİŞ bir varsayım — değeri değiştirip duyarlılık bakılabilir).

Kullanım:
    python3 tools/qa/denge_kule.py
    python3 tools/qa/denge_kule.py --oturum 3000 --sadece ruzgar
"""
from __future__ import annotations

import argparse
import math
import random
import statistics
import sys

TABAN_GENISLIK = 1.0
VINC_MENZIL = 1.35          # salınım genliği (blok genişliği birimi)
BASLANGIC_HIZ = 0.055       # faz artışı / adım
HIZ_ARTISI = 0.0022         # kat başına
EN_COK_KAT = 60
## ── ZAMANLAMA HATASI: TEK DEĞER DEĞİL, SÜPÜRME ──────────────────────────
## ⚠ BU SAYI SONUCU DEĞİŞTİRİYOR VE BUNU ÖLÇTÜM. Tek bir değerle koşulduğunda
## kapı güvenle yanlış cevap veriyordu:
##
##   sapma   TABAN yayılım   D       E       F      en iyi politika (E)
##   0,035        4,7%      4,9%   45,0%   41,9%   plan
##   0,090       26,4%     24,8%   43,9%   21,3%   plan
##   0,160       43,2%     52,6%   43,2%   15,4%   nisanci
##
## Yani 0,035'te "taban kaldı, E ve F geçti" diyen kapı, 0,160'ta "taban da
## geçti" diyor — çünkü oyuncu hatası büyüdükçe HAYATTA KALMA baskın hâle
## geliyor ve ölçülen şey artık adayın kattığı karar değil, zamanlama
## becerisi. Tek değerle verilen yargı, uydurulmuş bir sabite dayanırdı.
##
## Çözüm iki parçalı: (1) kapı üç sapma değerini SÜPÜRÜR, (2) aday yalnız
## TABANDAN belirgin fazla yayılım üretir VE en iyi politikayı DEĞİŞTİRİRSE
## geçer. İkincisi asıl soru: kısıt "iyi oynamanın ne demek olduğunu"
## değiştiriyor mu? Değiştirmiyorsa yeni bir eksen eklememiş, var olan
## ekseni ölçeklemiştir.
SAPMA_SUPURME = (0.035, 0.09, 0.16)
DOKUNMA_SAPMASI = 0.09      # koşu sırasında süpürme tarafından yazılır
RUZGAR_KAT = 0.011          # F: kat başına sürüklenme katsayısı
ISLEVLER = ("konut", "asansor", "su")
# E: kule "oturulabilir" sayılmak için her üç işlevden de belli oranda
# istiyor. Oranlar bir TASARIM VARSAYIMI; kapı bunları değil, bunların
# karar üretip üretmediğini ölçüyor.
HEDEF_ORAN = {"konut": 0.60, "asansor": 0.25, "su": 0.15}


class Kule:
    def __init__(self, kisit: str, rng: random.Random):
        self.kisit = kisit
        self.rng = rng
        self.sol = -TABAN_GENISLIK / 2.0
        self.sag = TABAN_GENISLIK / 2.0
        self.kat = 0
        self.alan = 0.0
        self.faz = rng.random() * math.tau
        self.hiz = BASLANGIC_HIZ
        self.sayac = {i: 0 for i in ISLEVLER}
        self.devrildi = False

    # ── SEÇENEKLER ────────────────────────────────────────────────────────
    def secenekler(self) -> list[dict]:
        """Bu katta oyuncunun önündeki seçenekler.

        Taban ve F'de tek blok vardır; seçim yalnız ZAMANLAMADIR ve zamanlama
        örneklenerek seçeneğe çevrilir. D'de ayrıca blok seçimi var.
        """
        bloklar = [{"ad": "normal", "genislik": TABAN_GENISLIK, "hiz_carpan": 1.0}]
        if self.kisit == "iki_vinc":
            bloklar = [
                {"ad": "genis", "genislik": TABAN_GENISLIK * 1.22, "hiz_carpan": 0.78},
                {"ad": "dar", "genislik": TABAN_GENISLIK * 0.72, "hiz_carpan": 1.45},
            ]
        islevler = [None]
        if self.kisit == "kat_islevi":
            islevler = list(ISLEVLER)
        out = []
        # Zamanlama ÖRNEKLENİR: oyuncu salınımın herhangi bir anında
        # dokunabilir; 24 örnek, bir salınım turunu yeterince tarıyor.
        for b in bloklar:
            for adim in range(24):
                faz = self.faz + adim * (math.tau / 24.0)
                for isl in islevler:
                    out.append({"blok": b, "faz": faz, "islev": isl})
        return out

    def _merkez(self, secenek) -> float:
        faz = secenek["faz"] + self.rng.gauss(0.0, DOKUNMA_SAPMASI)
        x = math.sin(faz) * VINC_MENZIL
        if self.kisit == "ruzgar":
            # ⚠ RÜZGÂR GÖRÜNÜR: yön ve şiddet kat numarasından TÜREVSEL
            # olarak belirleniyor, yani oyuncu (ve politika) önceden
            # hesaplayabilir. Görünmez rastgelelik adaletsizdir, karar değil.
            x += math.sin(self.kat * 0.7) * RUZGAR_KAT * self.kat
        return x

    def tahmin(self, secenek) -> float:
        """Sapmasız beklenen genişlik — politikalar bunu kullanır."""
        faz = secenek["faz"]
        x = math.sin(faz) * VINC_MENZIL
        if self.kisit == "ruzgar":
            x += math.sin(self.kat * 0.7) * RUZGAR_KAT * self.kat
        g = secenek["blok"]["genislik"]
        sol = max(self.sol, x - g / 2.0)
        sag = min(self.sag, x + g / 2.0)
        return max(0.0, sag - sol)

    def koy(self, secenek) -> float:
        x = self._merkez(secenek)
        g = secenek["blok"]["genislik"]
        sol = max(self.sol, x - g / 2.0)
        sag = min(self.sag, x + g / 2.0)
        en = sag - sol
        if en <= 0.02:
            self.devrildi = True
            return 0.0
        self.sol, self.sag = sol, sag
        self.kat += 1
        self.hiz = (BASLANGIC_HIZ + HIZ_ARTISI * self.kat) * secenek["blok"]["hiz_carpan"]
        self.faz += self.hiz * 12.0
        if secenek["islev"] is not None:
            self.sayac[secenek["islev"]] += 1
        self.alan += en * self._islev_carpani()
        return en

    def _islev_carpani(self) -> float:
        """E: işlev dengesi puanı ölçekler. Dengesiz kule yaşanmaz."""
        if self.kisit != "kat_islevi" or self.kat == 0:
            return 1.0
        sapma = 0.0
        for isl, hedef in HEDEF_ORAN.items():
            sapma += abs(self.sayac[isl] / float(self.kat) - hedef)
        # sapma 0 → ×1,35 · sapma 1,0 → ×0,55
        return max(0.4, 1.35 - sapma * 0.8)


# ── POLİTİKALAR ────────────────────────────────────────────────────────────
def pol_nisanci(k: Kule, secenekler):
    merkez = (k.sol + k.sag) / 2.0
    return min(secenekler,
               key=lambda s: abs(math.sin(s["faz"]) * VINC_MENZIL - merkez))


def pol_genis(k: Kule, secenekler):
    return max(secenekler, key=k.tahmin)


def pol_plan(k: Kule, secenekler):
    def puan(s):
        g = k.tahmin(s)
        if s["islev"] is None:
            return g
        # hangi işlev en geride, onu seçmek dengeyi düzeltir
        n = max(k.kat, 1)
        acik = HEDEF_ORAN[s["islev"]] - k.sayac[s["islev"]] / float(n)
        return g + acik * 0.55
    return max(secenekler, key=puan)


def pol_sabit(k: Kule, secenekler):
    """★ KONTROL — salınımın sabit fazında bırak, nişan alma."""
    hedef = k.faz
    return min(secenekler, key=lambda s: abs(s["faz"] - hedef))


POLITIKALAR = {"nisanci": pol_nisanci, "genis": pol_genis,
               "plan": pol_plan, "sabit": pol_sabit}
KISITLAR = ["taban", "iki_vinc", "kat_islevi", "ruzgar"]
KISIT_AD = {"taban": "TABAN (kısıtsız)", "iki_vinc": "D · İKİ VİNÇ",
            "kat_islevi": "E · KAT İŞLEVİ", "ruzgar": "F · RÜZGÂR"}


def oturum(kisit: str, politika, tohum: int) -> tuple[float, int]:
    rng = random.Random(tohum)
    k = Kule(kisit, rng)
    while not k.devrildi and k.kat < EN_COK_KAT:
        sec = politika(k, k.secenekler())
        k.koy(sec)
    return k.alan, k.kat


def _matris(kisitlar, oturum_sayisi: int) -> dict:
    out: dict[str, dict[str, dict]] = {}
    for kisit in kisitlar:
        out[kisit] = {}
        for pad, pol in POLITIKALAR.items():
            alanlar, katlar = [], []
            for i in range(oturum_sayisi):
                al, kt = oturum(kisit, pol, tohum=61_879 * i + 29)
                alanlar.append(al)
                katlar.append(kt)
            ort = statistics.fmean(alanlar)
            sh = (statistics.stdev(alanlar) / math.sqrt(len(alanlar))
                  if len(alanlar) > 1 else 0.0)
            out[kisit][pad] = {"alan": ort, "sh": sh,
                               "kat": statistics.fmean(katlar)}
    return out


def _ozet(d: dict) -> dict:
    dusunen = {k: v for k, v in d.items() if k != "sabit"}
    en_iyi_ad = max(dusunen, key=lambda k: dusunen[k]["alan"])
    en_kotu_ad = min(dusunen, key=lambda k: dusunen[k]["alan"])
    en_iyi = dusunen[en_iyi_ad]["alan"]
    en_kotu = dusunen[en_kotu_ad]["alan"]
    sh = max(dusunen[en_iyi_ad]["sh"], dusunen[en_kotu_ad]["sh"], 1e-9)
    return {
        "yayilim": (en_iyi - en_kotu) / max(en_iyi, 1e-9) * 100.0,
        "gurultu": (en_iyi - en_kotu) < 2.0 * sh,
        "baskinlik": en_iyi / max(en_kotu, 1e-9),
        "kontrol": d["sabit"]["alan"] / max(en_iyi, 1e-9) * 100.0,
        "kat": statistics.fmean([v["kat"] for v in d.values()]),
        "en_iyi_ad": en_iyi_ad, "en_iyi": en_iyi,
        "en_kotu_ad": en_kotu_ad, "en_kotu": en_kotu,
    }


## Adayın TABANDAN kazanması gereken en az yayılım farkı (puan).
KAZANC_ESIGI = 8.0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--oturum", type=int, default=600)
    ap.add_argument("--sadece", default="")
    ap.add_argument("--sapma", type=float, default=0.0,
                    help="tek sapma değeriyle koş (süpürmeyi KAPATIR — "
                         "yalnız teşhis için; kapı yargısı süpürmeden gelir)")
    a = ap.parse_args()

    hedefler = [x for x in KISITLAR if not a.sadece or a.sadece in x]
    if "taban" not in hedefler:
        hedefler = ["taban"] + hedefler     # taban olmadan kazanç ölçülemez
    supurme = (a.sapma,) if a.sapma > 0 else SAPMA_SUPURME

    global DOKUNMA_SAPMASI
    tum: dict[float, dict] = {}
    for sapma in supurme:
        DOKUNMA_SAPMASI = sapma
        print("\n" + "=" * 72)
        print("ZAMANLAMA HATASI  σ = %.3f   (%d oturum/politika)" % (sapma, a.oturum))
        print("=" * 72)
        m = _matris(hedefler, a.oturum)
        tum[sapma] = m
        print("  %-15s %9s %9s %9s %9s %9s" %
              ("kısıt", "nisanci", "genis", "plan", "sabit★", "ort kat"))
        for kisit in hedefler:
            d = m[kisit]
            print("  %-15s %9.1f %9.1f %9.1f %9.2f %9.1f" %
                  (KISIT_AD[kisit], d["nisanci"]["alan"], d["genis"]["alan"],
                   d["plan"]["alan"], d["sabit"]["alan"],
                   statistics.fmean([v["kat"] for v in d.values()])))

    # ── KAPI: SÜPÜRME ÇOĞUNLUĞU ───────────────────────────────────────────
    print("\n" + "=" * 72)
    print("KAPI — stüdyo standardı §2.3c + TABANDAN KAZANÇ")
    print("=" * 72)
    print("  Aday ancak şu ikisini birden yaparsa geçer:")
    print("    (1) yayılımı TABANINKİNİ en az %.0f puan aşsın" % KAZANC_ESIGI)
    print("    (2) EN İYİ POLİTİKAYI DEĞİŞTİRSİN — yani 'iyi oynamak' başka")
    print("        bir şey hâline gelsin; yoksa var olan ekseni ölçeklemiş olur")
    print("  ve bunu süpürmenin ÇOĞUNLUĞUNDA yapsın.\n")

    gecen = []
    for kisit in hedefler:
        if kisit == "taban":
            continue
        satirlar = []
        oy = 0
        for sapma in supurme:
            t = _ozet(tum[sapma]["taban"])
            k = _ozet(tum[sapma][kisit])
            kazanc = k["yayilim"] - t["yayilim"]
            degisti = k["en_iyi_ad"] != t["en_iyi_ad"]
            saglam = (k["yayilim"] >= 5.0 and not k["gurultu"]
                      and k["baskinlik"] < 2.5 and k["kontrol"] < 85.0
                      and k["kat"] / max(t["kat"], 1e-9) * 100.0 > 55.0)
            ok = kazanc >= KAZANC_ESIGI and degisti and saglam
            oy += 1 if ok else 0
            satirlar.append("   σ=%.3f  kazanç %+6.1f puan · en iyi %-8s "
                            "(taban: %-8s) %s"
                            % (sapma, kazanc, k["en_iyi_ad"], t["en_iyi_ad"],
                               "✓" if ok else "✗"))
        tum_ok = oy > len(supurme) / 2.0
        if tum_ok:
            gecen.append(kisit)
        print("%s  →  %s   (%d/%d süpürme noktası)"
              % (KISIT_AD[kisit], "GEÇTİ" if tum_ok else "KALDI", oy, len(supurme)))
        for r in satirlar:
            print(r)
        print("")

    print("=" * 72)
    if gecen:
        print("KAZANAN ADAY(LAR): %s" % ", ".join(KISIT_AD[k] for k in gecen))
        print("Birden çok aday geçerse SEÇİM hâlâ bir tasarım kararıdır;")
        print("kapı yalnız hangilerinin KARAR ÜRETTİĞİNİ söyler.")
    else:
        print("HİÇBİR ADAY GEÇMEDİ — mekanik ÖLDÜRÜLÜR, yeni aday yazılır.")
    print("\n⚠ SINIR: oyuncu modeli, oyuncu değil. Zamanlama hatası bir")
    print("   VARSAYIMDIR; bu yüzden tek değerle değil süpürmeyle koşuluyor")
    print("   ve yargı süpürmenin çoğunluğundan geliyor.")
    return 0 if gecen else 1


if __name__ == "__main__":
    sys.exit(main())
