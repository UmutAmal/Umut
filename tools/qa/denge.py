#!/usr/bin/env python3
"""Umuty QA — EĞLENCE KAPISI: karar genişliği ve ilerleme benzetimi.

NEDEN VAR
─────────
Sahibi 2026-09-27'de haklı bir itiraz yaptı: *"60 saniyelik oynanışla hiçbir
şey anlayamazsın."* Doğru. Bir oyunun eğlenceli olup olmadığı 20. dakikada,
5. koşuda, 3. günde belli olur — ilk dakikada değil.

Bu araç o boşluğu kapatır: oyunun KENDİ sabitlerini okuyup **20.000 oturum**
benzetir ve `docs/STUDYO_STANDARDI.md` §2'deki altı ölçütü raporlar.

ÖLÇTÜĞÜ ŞEY — Sid Meier ölçütü
──────────────────────────────
*"Oyun, ilginç kararlar dizisidir."* Bir karar ancak hiçbir seçenek açıkça en
iyi değilse, seçenekler eşit çekicilikte değilse ve oyuncu bilgili seçim
yapabiliyorsa ilginçtir. Bunun ölçülebilir ilk basamağı **seçenek genişliği**:
oyuncunun önünde herhangi bir anda kaç FARKLI yapılabilir hamle var?

İlk koşum (2026-09-27, bibo-market): ortalama 0,05 · **en çok 1,00**.
Yani oyuncunun önünde hiçbir zaman ikiden fazla hamle olmuyor — ekranda tek
mümkün birleştirme var, onu yapıyor. Bu bir oyun değil, sıra takibi.

SABİTLER OYUNDAN OKUNUR
───────────────────────
Elle yazılan sayı kayar. `SIZE`, `CHAIN_LEN`, `GEN_MAX`, `gen_max()` formülü,
`PLANTER_MAX`, `ENERJI_MAX`, `ENERJI_SANDIK` doğrudan kaynaktan ayrıştırılır;
oyun değişince araç kendiliğinden güncel kalır.

SINIRI — dürüst beyan
─────────────────────
Bu benzetim bir OYUNCU MODELİDİR, oyuncu değil. İki uç model koşulur:
"açgözlü" (birleşebiliyorsa hemen birleştirir) ve "sabırlı" (seçenek
biriktirir). Gerçek oyuncu ikisinin arasındadır. Araç eğlenceyi ÖLÇMEZ;
eğlencenin ön koşulu olan **karar alanının var olup olmadığını** ölçer.
Eğlence yargısı oynayanındır.

Kullanım:
    python3 tools/qa/denge.py --oyun bibo-market
    python3 tools/qa/denge.py --oyun bibo-market --tahta 49 --zincir 7
    python3 tools/qa/denge.py --oyun bibo-market --oturum 50000
"""
from __future__ import annotations

import argparse
import json
import pathlib
import random
import re
import statistics
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]

# ── EŞİKLER — docs/STUDYO_STANDARDI.md §2 ─────────────────────────────────
# ── KAPI ÖLÇÜTLERİ — hangisi bağlayıcı, hangisi bilgi ─────────────────────
#
# "Ortalama eşzamanlı seçenek" bağlayıcı ölçüt OLMAKTAN ÇIKARILDI. Ölçüldü ki
# oyuncu modeline aşırı duyarlı: açgözlü oyuncu oluşan her çifti anında
# tükettiği için ortalama her yapılandırmada 0,5 civarında kalıyor (25→49
# hücre, 3→12 zincir, arz ×1→×20 — hiçbiri değiştirmiyor). Tasarımı değil
# oyuncu davranışını ölçüyor.
#
# Bağlayıcı olanlar tasarımın KENDİSİNİ ölçüyor:
#   · maks seçenek  → tahta hiç seçenek SUNUYOR mu
#   · sıfır açılış  → geri dönen oyuncu hemen oynayabiliyor mu
#   · tıkanma       → oyun kilitleniyor mu
#   · ödül mesafesi → hedef görünür uzaklıkta mı
#   · doluluk       → Travel Town değişmezi (%75-80 dolu)
ESIK = {
    "maks_secenek":  (4.0,  "≥", "en çok eşzamanlı seçenek"),
    "sifir_acilis":  (0.0,  "≤", "sıfır hamleyle açılan oturum"),
    "tikanma":       (0.05, "≤", "tıkanma yaşayan oturum"),
    ## Ödül hızı BANT olmalı, tavan değil. Tek yönlü eşik "çok yavaş"ı
    ## yakalıyordu ama "çok hızlı"yı kaçırıyordu: arz yükseltilince 7 kademeli
    ## zincir tepe ödülü günde beş kez veriyordu (0,19 gün) ve kapı yine
    ## yeşildi. Günde beş kez gelen tepe ödülü ödül değil, sarf malzemesidir.
    "odul_gun":      (3.0,  "≤", "ilk tepe ödüle süre — üst sınır (gün)"),
    "odul_gun_alt":  (0.5,  "≥", "ilk tepe ödüle süre — alt sınır (gün)"),
    ## "oturum doluluğu ≥%70 (Travel Town)" BURADAN KALDIRILDI — kategori
    ## hatasıydı. Travel Town'ın %20-25 boşluk değişmezi GERİ DÖNÜLEN tahta
    ## içindir. Oynarken her birleştirme tahtadan bir eşya siler, dolayısıyla
    ## HİÇBİR birleştirme oyununda oturum ortalaması o bandı tutamaz; doğru
    ## modelde sağlanamayan eşik tasarımın değil eşiğin yanlışlığını gösterir.
    ## Değişmezin korumak istediği iki şey ayrı ayrı ölçülüyor:
    "bitis_doluluk": (0.25, "≥", "çoraklık: bitişte kalan (açgözlü)"),
    "tavan_ani":     (0.10, "≤", "sıkışma: tahtanın tavanda olduğu an (sabırlı)"),
    ## KARAR YAYILIMI — Sid Meier'in ölçütünün doğrudan hâli.
    ## Üç makul oynama politikası (açgözlü · yayılan · odaklı) koşulur;
    ## sonuçları arasındaki fark ölçülür. Hepsi aynı yere çıkıyorsa ortada
    ## seçim yoktur. Bu ölçüt olmadan bibo-market'in sipariş sistemi
    ## "çalışıyor" görünüyordu — oysa üç politika da %100 teslim ediyordu,
    ## yani sistem hiçbir karar içermiyordu (bkz. GDD §4d).
    "karar_yayilimi": (5.0, "≥", "karar yayılımı: politikalar arası fark (puan)"),
}
BILGI = ("ort_secenek", "secim_ani", "sabirli_ort", "sabirli_maks")


def _sabit(metin: str, ad: str, vars: float) -> float:
    m = re.search(rf'^const\s+{re.escape(ad)}\s*:?=\s*([0-9.]+)', metin, re.M)
    return float(m.group(1)) if m else vars


def sabitleri_oku(oyun: str) -> dict:
    ana = (KOK / "games" / oyun / "scripts" / "main.gd")
    eko = (KOK / "games" / oyun / "addons" / "umuty_engine" / "scripts" / "ekonomi.gd")
    t = ana.read_text(encoding="utf-8") if ana.exists() else ""
    e = eko.read_text(encoding="utf-8") if eko.exists() else ""
    # gen_max() formülü: GEN_MAX + K * (day - 1)
    k = 0.0
    m = re.search(r'func gen_max\(\)[^\n]*\n\s*return\s+GEN_MAX\s*\+\s*([0-9.]+)\s*\*', t)
    if m:
        k = float(m.group(1))
    yan = int(_sabit(t, "SIZE", 5))
    # ── JENERATÖRLER VERİDEN SAYILIR, SABİT YAZILMAZ ──────────────────────
    # Önceki sürüm 3 yazıyordu. Bölge başına jeneratör sayısı 5'e çıkınca
    # (bkz. GDD §4c) sabit sayı hem kullanılır hücreyi hem arzı yanlış
    # hesaplardı — ve kapı yine yeşil görünürdü.
    jen = _jeneratorleri_say(oyun)
    return dict(
        hucre=yan * yan,
        zincir_boy=int(_sabit(t, "CHAIN_LEN", 10)),
        gen_taban=int(_sabit(t, "GEN_MAX", 6)),
        gen_artis=k,
        saksi=int(_sabit(t, "PLANTER_MAX", 3)),
        gen_regen=_sabit(t, "GEN_REGEN", 0.0),
        saksi_regen=_sabit(t, "PLANTER_REGEN", 0.0),
        enerji_max=int(_sabit(e, "ENERJI_MAX", 100)),
        enerji_sandik=int(_sabit(t, "ENERJI_SANDIK", 5)),
        jeneratör=jen["toplam"],
        siparis_sabri=int(_sabit(t, "MUSTERI_SABRI", 0)),
        siparis_havuzu=int(_sabit(t, "TALEP_HAVUZU", 0)),
        sandik_sayi=jen["sandik"],
        saksi_sayi=jen["saksi"],
    )


## ── AKTİF ZİNCİR DE VERİDEN SAYILIR ──────────────────────────────────────
##
## BULUNDU (2026-10-11, araç körlük taraması — DOĞRULANDI): `--zincir-aktif`
## varsayılanı **3**'tü. Oysa `data/content/bolgeler.json` her bölge için
## **5 zincir** veriyor ve GDD'de açıkça yazıyor:
##     | aynı anda aktif zincir | 3 | **5** | kararın tamamı bu |
## Yani bir çekirdek sabit tasarımda 3→5 değişmiş, benzetimde değişmemişti.
##
## Etkisi ölçüldü: doğru sayıyla "karar yayılımı" ölçütü 3,1p çıkıyor ve
## eşiği (≥5,0p) TUTMUYOR — kapı 3 zincirle gerçekte olduğundan İYİ
## görünüyordu. Jeneratör sayısı için zaten yazılmış olan kural ("VERİDEN
## SAYILIR, SABİT YAZILMAZ") aktif zincire uygulanmamıştı.
def _aktif_zincirleri_say(oyun: str) -> int:
    """Etkin bölgenin (bölge 0) zincir sayısı; veri yoksa 3."""
    yol = KOK / "games" / oyun / "data" / "content" / "bolgeler.json"
    if not yol.is_file():
        return 3
    try:
        d = json.loads(yol.read_text(encoding="utf-8"))
    except Exception:
        return 3
    bolgeler = d if isinstance(d, list) else d.get("bolgeler", [])
    if not bolgeler:
        return 3
    z = (bolgeler[0] or {}).get("zincirler", [])
    return max(len(z), 1) if z else 3


def _jeneratorleri_say(oyun: str) -> dict:
    """Etkin bölgenin (bölge 0) jeneratörleri — mekaniğe göre sayılır."""
    yol = KOK / "games" / oyun / "data" / "content" / "jeneratorler.json"
    say = {"toplam": 3, "sandik": 1, "saksi": 1}
    if not yol.exists():
        return say
    try:
        veri = json.loads(yol.read_text(encoding="utf-8"))
    except (ValueError, OSError):
        return say
    if isinstance(veri, dict):
        veri = veri.get("jeneratorler", [])
    b0 = [j for j in veri if isinstance(j, dict) and int(j.get("bolge", -1)) == 0]
    if not b0:
        return say
    return {"toplam": len(b0),
            "sandik": sum(1 for j in b0 if j.get("mekanik") == "sandik") or 1,
            "saksi": sum(1 for j in b0 if j.get("mekanik") == "saksi") or 1}


## Günde kaç dakika AKTİF oynanıyor varsayımı. Zamanlı yenileme yalnız oyun
## açıkken akar; kapalıyken kapasite dolar. Üç oturum × 20 dakika kabul edildi
## — mobil birleştirme oyunlarının tipik günlük etkileşimi. Varsayım burada
## YAZILI olsun ki sonuç okunurken bilinsin.
AKTIF_DK = 60.0
OTURUM = 3


def arz(s: dict, gun: int) -> int:
    """Bir günde tahtaya girebilecek taban eşya sayısı.

    Üç kanal: (a) oturum başına dolu gelen kapasite, (b) oynarken zamanla
    biriken şarj, (c) enerjiyle satın alınan sandık. Eski model yalnız
    "günlük hak" sayıyordu ve gün-1'de 26 eşya veriyordu; tahta o arzla
    %42 dolulukta kalıp oturumların %100'ünde tıkanıyordu (bkz. GDD §4b).
    """
    ## Her jeneratör ÖRNEĞİ kendi kapasitesini ve kendi ritmini taşır.
    ## Tek örnek varsayan önceki sürüm, bölge başına iki sandık + iki saksı
    ## olunca arzı yarı yarıya eksik sayardı.
    ns = int(s.get("sandik_sayi", 1))
    np = int(s.get("saksi_sayi", 1))
    kapasite = (s["gen_taban"] * ns + s["saksi"] * np) * OTURUM
    yenileme = 0
    if s.get("gen_regen", 0.0) > 0.0:
        yenileme += int(AKTIF_DK * 60.0 / s["gen_regen"]) * ns
    if s.get("saksi_regen", 0.0) > 0.0:
        yenileme += int(AKTIF_DK * 60.0 / s["saksi_regen"]) * np
    gunluk_buyume = int(s["gen_artis"] * max(gun - 1, 0))
    enerjiyle = s["enerji_max"] // max(s["enerji_sandik"], 1)
    return kapasite + yenileme + gunluk_buyume + enerjiyle


def oturum(s: dict, gun: int, aktif_zincir: int, sabir: int,
           rng: random.Random, tur: int = 0, m1: bool = False,
           baslangic_doluluk: float = 0.6, siparis_sabri: int = 0,
           siparis_odakli: int = 0, siparis_zincir: int = 0) -> dict:
    """m1=True: 3'lü birleşme bir kademe ATLAR, 5'li iki kademe atlar.

    Neden modelleniyor: ilk ölçüm gösterdi ki tahtayı büyütmek seçenek
    genişliğini değiştirmiyor (25→63 hücre: 0,24→0,25). Belirleyici olan
    BEKLEMENİN DEĞERİ. M1 tam olarak onu verir — oyuncu "şimdi mi
    birleştireyim, üçüncüyü bekleyip kademe mi atlayayım?" diye karar verir.
    Bu benzetim o kararın seçenek genişliğine etkisini oyuna dokunmadan ölçer.
    """
    kullanilir = s["hucre"] - s["jeneratör"]
    # ── GERİ DÖNEN OYUNCU ─────────────────────────────────────────────────
    # İlk sürüm BOŞ tahtayla başlıyordu ve "ilk hamle var mı" sorusunu ilk iki
    # eşya yerleşince soruyordu. Yanlış soru: Travel Town'ın %20-25 boşluk
    # değişmezi GERİ DÖNEN oyuncu içindir — kayıtlı, dolu bir tahtaya dönersin
    # ve ilk birleştirme saniyeler içinde olur. Boş tahtada ölçmek arzı
    # artırdıkça sonucu KÖTÜLEŞTİRİYORDU (%66 → %87), çünkü hızlı gelen ilk
    # iki eşyanın eşleşme ihtimali düşük. Artık tahta denge dolulukta
    # tohumlanır ve soru doğru yerden sorulur.
    ## Kademe dağılımı ZİNCİR BOYUNA bağlı olmalı. Önceki sürüm
    ## `randrange(min(4, boy))` yazıyordu: 7, 8 ve 10 kademeli zincir aynı
    ## dört kutuya düşüyordu, dolayısıyla "zincir uzadıkça kutu sayısı artar,
    ## eşleşme olasılığı düşer" iddiası bu araçla HİÇ sınanmamıştı. Tarama
    ## boy 7/8/10 için birebir aynı sayıları verince ortaya çıktı.
    ##
    ## Gerçekçi dağılım düzgün değil geometriktir: her kademe bir üstündekinin
    ## iki katı kadar bulunur (iki eşya bir üst kademeyi yapar). Tepe kademe
    ## tahtada durmaz — sipariş onu hemen tüketir — bu yüzden boy-1 hariç.
    tahta: list[tuple[int, int]] = []
    kademeler = list(range(max(1, s["zincir_boy"] - 1)))
    agirlik = [2.0 ** -k for k in kademeler]
    for _ in range(int(kullanilir * baslangic_doluluk)):
        tahta.append((rng.randrange(aktif_zincir),
                      rng.choices(kademeler, weights=agirlik)[0]))

    ## Oturum bir GÜNÜN tamamı değil. Önceki sürüm günlük arzın hepsini tek
    ## oturuma verip 600 tur koşuyordu; arz biter, açgözlü oyuncu tahtayı
    ## boşaltana kadar birleştirir, ölçülen "doluluk" oturum doluluğu değil
    ## maraton kalıntısı olurdu. Arzı 1,0 ve 1,5 ile çarpmak sonucu HİÇ
    ## değiştirmeyince görüldü. Artık arz oturumlara bölünür ve tur sayısı
    ## arzdan türer: her eşya için bir koyma + bir birleştirme, artı pay.
    sarj = max(arz(s, gun) // OTURUM, 1)
    if tur <= 0:
        tur = sarj * 3

    ## ── M2: ÜÇ RAKİP SİPARİŞ ─────────────────────────────────────────────
    ## Sorulan: oyuncu üçünü birden kovalayabiliyor mu? Kovalayabiliyorsa
    ## ortada SEÇİM yoktur — üç sipariş üç kuyruktan ibarettir. Sid Meier'in
    ## ölçütü "kaç seçenek var" değil, "vazgeçmek zorunda mı".
    ## Siparişler kaç FARKLI zincirden çekiliyor. Üçü üç ayrı zincirdeyse
    ## üç ayrı jeneratör besler; rekabet etmezler, üç bağımsız iş olurlar.
    ## Ölçüm bunu doğruladı: beceri kaldıracı her koşulda ≤3 puan.
    def _yeni_siparis(_r):
        return {"z": _r.randrange(min(siparis_zincir, aktif_zincir)
                                  if siparis_zincir > 0 else aktif_zincir),
                "k": _r.randrange(1, max(2, min(6, s["zincir_boy"]))),
                "sabir": siparis_sabri}
    siparisler = [_yeni_siparis(rng) for _ in range(3)] if siparis_sabri > 0 else []
    sip_tamam = 0
    sip_kacan = 0

    ## ── ARZ BİR SEÇİMDİR: HANGİ JENERATÖRE DOKUNUYORUM ───────────────────
    ## İlk sürüm arzı "rastgele aktif zincirden bir eşya" diye modelliyordu.
    ## O modelde oyuncunun arz üzerinde HİÇ kararı yok; dolayısıyla siparişe
    ## oynamanın değeri ölçülemiyordu ve beceri farkı her koşulda 0,0 çıktı.
    ## Gerçekte her jeneratör BELİRLİ bir zinciri besler ve şarjı ayrıdır:
    ## Kasa'ya dokunmak Sandık'a dokunmamak demektir. Tahsis kararı budur.
    # ── JENERATÖR SAYISI AKTİF ZİNCİRE KIRPILMAZ ─────────────────────────
    #
    # BULUNDU (2026-10-11, araç körlük taraması — DOĞRULANDI): burada
    # `min(aktif_zincir, ...)` vardı ve veriden gelen 5 jeneratörü, aktif
    # zincir varsayılanı 3 olduğu için 3'e KIRPIYORDU. Yani 115. satırdaki
    # künye ("JENERATÖRLER VERİDEN SAYILIR, SABİT YAZILMAZ — önceki sürüm
    # 3 yazıyordu") doğru niyeti anlatıyor ama etkin sayı yine 3'te
    # kilitliydi: künye düzeltilmiş, kod düzeltilmemişti.
    #
    # Kırpmaya gerek yok: aşağıdaki `i % aktif_zincir` zaten jeneratörleri
    # aktif zincirlere dağıtıyor (5 jeneratör / 3 zincir → 2+2+1). Toplam
    # şarj `pay = sarj // jen_sayi` ile bölündüğü için ARZ DEĞİŞMEZ;
    # değişen şey tahsis kararının çözünürlüğüdür — ki aracın ölçtüğü şey
    # tam olarak o karardır.
    jen_sayi = max(int(s.get("jeneratör", 3)), 1)
    pay = max(sarj // jen_sayi, 1)
    jenler = [{"z": i % aktif_zincir, "sarj": pay} for i in range(jen_sayi)]
    genislik: list[int] = []
    doluluk_dizi: list[float] = []
    tavan = 0
    tikandi = False
    ilk_hamle_var = None
    for _ in range(tur):
        ## Sipariş teslimi turun BAŞINDA. İlk sürümde `sayim` kurulduktan
        ## SONRA tahtadan eşya siliyordu; birleşme listesi bayatlıyor ve
        ## `tahta.remove` artık olmayan eşyayı arıyordu. Tahtayı değiştiren
        ## her adım, ondan türetilen her listeden ÖNCE gelmeli.
        for si in range(len(siparisler)):
            sp = siparisler[si]
            anahtar = (sp["z"], sp["k"])
            if anahtar in tahta:
                tahta.remove(anahtar)
                sip_tamam += 1
                siparisler[si] = _yeni_siparis(rng)
                continue
            sp["sabir"] -= 1
            if sp["sabir"] <= 0:
                sip_kacan += 1
                siparisler[si] = _yeni_siparis(rng)
        sayim: dict[tuple[int, int], int] = {}
        for it in tahta:
            sayim[it] = sayim.get(it, 0) + 1
        mumkun = [k for k, v in sayim.items() if v >= 2]
        genislik.append(len(mumkun))
        doluluk_dizi.append(len(tahta) / kullanilir)
        dolu = len(tahta) >= kullanilir
        if dolu:
            tavan += 1
        if ilk_hamle_var is None:
            ilk_hamle_var = bool(mumkun)      # oturumun İLK anı
        # M1: üçlü/beşli varsa onları TERCİH et — bekleme ödüllendiriliyor
        besli = [k for k, v in sayim.items() if v >= 5] if m1 else []
        uclu = [k for k, v in sayim.items() if v >= 3] if m1 else []
        if m1 and (besli or uclu):
            if besli:
                hedef = max(besli, key=lambda k: k[1])
                adet, atlama = 5, 2
            else:
                hedef = max(uclu, key=lambda k: k[1])
                adet, atlama = 3, 1
            for _ in range(adet):
                tahta.remove(hedef)
            yeni_kademe = hedef[1] + atlama
            if yeni_kademe < s["zincir_boy"]:
                tahta.append((hedef[0], yeni_kademe))
        elif mumkun and (len(mumkun) >= sabir or dolu or sarj <= 0):
            ## ── HEDEF SEÇİMİ: AÇGÖZLÜ Mİ, SİPARİŞE ODAKLI MI ──────────────
            ## Açgözlü oyuncu en yüksek kademeyi birleştirir. Siparişe odaklı
            ## oyuncu, bekleyen bir siparişin zincirinde ve o siparişin
            ## kademesinin ALTINDA kalan en yüksek kutuyu seçer — yani
            ## birleştirmeleri hedefe doğru harcar. İkisi aynı sonucu
            ## veriyorsa sipariş sisteminin karar değeri yoktur.
            hedef = None
            if siparis_odakli and siparisler:
                adaylar = [k for k in mumkun
                           if any(sp["z"] == k[0] and k[1] < sp["k"]
                                  for sp in siparisler)]
                if adaylar:
                    def _yakinlik(k):
                        uzak = min(sp["k"] - k[1] for sp in siparisler
                                   if sp["z"] == k[0] and k[1] < sp["k"])
                        return (uzak, -k[1])
                    hedef = min(adaylar, key=_yakinlik)
            if hedef is None:
                hedef = max(mumkun, key=lambda k: k[1])
            tahta.remove(hedef)
            tahta.remove(hedef)
            if hedef[1] + 1 < s["zincir_boy"]:
                tahta.append((hedef[0], hedef[1] + 1))
        elif sarj > 0 and not dolu:
            ## Hangi jeneratör? Açgözlü oyuncu eline geleni, siparişe odaklı
            ## oyuncu bekleyen siparişin zincirini besleyeni seçer.
            hazir = [g for g in jenler if g["sarj"] > 0]
            if not hazir:
                tikandi = False
                break
            sec = None
            if siparis_odakli and siparisler:
                if siparis_odakli == 2:
                    ## ODAKLANMA: tasarımın iddiası "üçünü birden kovalamak
                    ## imkânsız, birini seç". Tüm arzı TEK siparişe — en
                    ## yakın olana — akıtır. Yayılma politikasıyla farkı,
                    ## vazgeçmenin gerçekten kazandırıp kazandırmadığıdır.
                    en_iyi_sp = None
                    en_iyi_uzak = 1 << 30
                    for sp in siparisler:
                        elde = max((k[1] for k in sayim if k[0] == sp["z"]
                                    and k[1] < sp["k"]), default=-1)
                        uzak = sp["k"] - elde
                        if uzak < en_iyi_uzak:
                            en_iyi_uzak = uzak
                            en_iyi_sp = sp
                    if en_iyi_sp is not None:
                        odak = [g for g in hazir if g["z"] == en_iyi_sp["z"]]
                        if odak:
                            sec = odak[rng.randrange(len(odak))]
                else:
                    istek = {sp["z"] for sp in siparisler}
                    oncelikli = [g for g in hazir if g["z"] in istek]
                    if oncelikli:
                        sec = oncelikli[rng.randrange(len(oncelikli))]
            if sec is None:
                sec = hazir[rng.randrange(len(hazir))]
            sec["sarj"] -= 1
            tahta.append((sec["z"], 0))
            sarj -= 1
        else:
            ## Buraya yalnız birleşebilir çift KALMAYINCA gelinir (üstteki iki
            ## dal diğer tüm halleri yakalar). İki ayrı durum var ve önceki
            ## sürüm ikisini de "tıkanma" sayıyordu:
            ##
            ##   • tahta DOLU + çift yok  → gerçek kilit. Oyuncu sıkışmıştır.
            ##   • tahta boşalmış + arz bitmiş → oturumun DOĞAL sonu. Enerji
            ##     tükendi, yarın gelinir; tasarımın kendisi budur.
            ##
            ## İkincisini kilit saymak her oturumu %100 tıkanmış gösteriyordu.
            if dolu:
                tikandi = True
            break
    # ── ASIL SORU: OYUNCU ANLARIN KAÇINDA SEÇİM YAPIYOR? ──────────────────
    # Ortalama seçenek sayısı yanıltıcı: açgözlü oyuncu her fırsatta
    # birleştirdiği için "az önce birleştirdim, henüz yeni çift yok" anları
    # ortalamayı sıfıra çeker. Sid Meier'in sorusu "kaç seçenek var" değil,
    # "SEÇİM yapıyor mu" — yani ≥2 seçeneğin bulunduğu anların oranı.
    secim_ani = (sum(1 for g in genislik if g >= 2) / len(genislik)
                 if genislik else 0.0)
    return dict(
        ort=statistics.mean(genislik) if genislik else 0.0,
        maks=max(genislik) if genislik else 0,
        secim_ani=secim_ani,
        tikandi=tikandi,
        ilk_hamle=bool(ilk_hamle_var),
        ## Oturum boyunca ORTALAMA doluluk — BİLGİ, kapı değil (aşağıya bak).
        doluluk=(statistics.mean(doluluk_dizi) if doluluk_dizi else 0.0),
        ## Oturum biterken tahtada kalan. Taban olmalı: sıfıra yakın bitiyorsa
        ## oyuncu çorak bir tahta bırakır ve ertesi gün bakacak bir şey bulmaz.
        bitis_doluluk=len(tahta) / kullanilir,
        ## Turların kaçında tahta TIKA BASA doluydu. Tavan olmalı: sürekli
        ## doluysa oyuncu yer açmak için istemediği birleştirmeleri yapar.
        tavan_ani=(tavan / len(doluluk_dizi) if doluluk_dizi else 0.0),
        sip_tamam=sip_tamam,
        sip_kacan=sip_kacan,
        ## Teslim edilen siparişlerin oranı. 1,0 = hiçbiri kaçmıyor, yani
        ## oyuncu üçünü birden kovalayabiliyor ve SEÇİM yok.
        sip_oran=(sip_tamam / max(sip_tamam + sip_kacan, 1)),
    )


def kos(s: dict, aktif_zincir: int, oturum_sayisi: int,
        tohum: int = 20260927, m1: bool = False) -> dict:
    rng = random.Random(tohum)
    # ── İKİ OYUNCU MODELİ AYRI KOŞULUR ────────────────────────────────────
    # İlk sürüm açgözlü ve sabırlı oyuncunun sonuçlarını ORTALIYORDU; çıkan
    # sayı ikisini de tarif etmiyordu. Kapı AÇGÖZLÜ oyuncuya göre değerlendirilir
    # çünkü o TABANDIR: en aceleci oyuncu bile seçenek görüyorsa tasarım
    # gerçekten seçenek sunuyor demektir. Sabırlı sonuç bilgi olarak yazılır.
    gruplar: dict[int, list] = {0: [], 5: []}
    for sabir in (0, 5):
        for i in range(oturum_sayisi // 2):
            gruplar[sabir].append(
                oturum(s, (i % 30) + 1, aktif_zincir, sabir, rng, m1=m1))
    acgozlu, sabirli = gruplar[0], gruplar[5]
    tepe = 2 ** (s["zincir_boy"] - 1)
    gunluk = arz(s, 1)
    hepsi = acgozlu + sabirli

    ## ── KARAR YAYILIMI ───────────────────────────────────────────────────
    ## Üç politika ayrı koşulur. Maliyeti sınırlamak için oturum sayısı
    ## kırpılır; yayılım oranlar arası FARK olduğu için gürültüye görece
    ## dayanıklıdır, ama 400'ün altında güvenilmez (ölçüldü: 400'de aynı
    ## nokta 6,0 ve 9,4 p okunabiliyordu, 1.500'de 9,1'e oturdu).
    yayilim = 0.0
    if s.get("siparis_sabri", 0) > 0:
        n_pol = max(min(oturum_sayisi // 4, 1500), 400)
        oranlar = []
        for pol in (0, 1, 2):
            r2 = random.Random(tohum + 101)
            ov = [oturum(s, (i % 30) + 1, aktif_zincir, 0, r2, m1=m1,
                         siparis_sabri=int(s["siparis_sabri"]),
                         siparis_odakli=pol,
                         siparis_zincir=int(s.get("siparis_havuzu", 0)))
                  for i in range(n_pol)]
            oranlar.append(statistics.mean(x["sip_oran"] for x in ov))
        yayilim = (max(oranlar) - min(oranlar)) * 100.0

    return dict(
        karar_yayilimi=yayilim,
        ort_secenek=statistics.mean(x["ort"] for x in acgozlu),
        maks_secenek=statistics.mean(x["maks"] for x in acgozlu),
        sifir_acilis=sum(1 for x in hepsi if not x["ilk_hamle"]) / len(hepsi),
        tikanma=sum(1 for x in hepsi if x["tikandi"]) / len(hepsi),
        odul_gun=tepe / max(gunluk, 1),
        odul_gun_alt=tepe / max(gunluk, 1),   # aynı değer, bandın alt ucu
        doluluk=statistics.mean(x["doluluk"] for x in hepsi),
        ## Her eşik, onu TETİKLEYECEK oyuncuya karşı ölçülür. İkisini
        ## ortalamak `maks_secenek`'te zaten düzeltilmiş olan hatanın
        ## tekrarı olurdu: çıkan sayı iki oyuncunun hiçbirini tarif etmez.
        ##   • çoraklık → AÇGÖZLÜ oyuncu. Her fırsatta birleştirdiği için
        ##     tahtayı en hızlı o boşaltır; en kötü hâli o üretir.
        ##   • sıkışma  → SABIRLI oyuncu. Beşinci seçeneği bekleyip eşya
        ##     biriktirdiği için tavana en çok o dayanır.
        bitis_doluluk=statistics.mean(x["bitis_doluluk"] for x in acgozlu),
        tavan_ani=statistics.mean(x["tavan_ani"] for x in sabirli),
        bitis_sabirli=statistics.mean(x["bitis_doluluk"] for x in sabirli),
        tavan_acgozlu=statistics.mean(x["tavan_ani"] for x in acgozlu),
        secim_ani=statistics.mean(x["secim_ani"] for x in acgozlu),
        sabirli_ort=statistics.mean(x["ort"] for x in sabirli),
        sabirli_maks=statistics.mean(x["maks"] for x in sabirli),
    )


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--oyun", default="bibo-market")
    ap.add_argument("--oturum", type=int, default=20000)
    ap.add_argument("--zincir-aktif", type=int, default=0,
                    help="aynı anda aktif zincir (bölge başına jeneratör)")
    ap.add_argument("--tahta", type=int, default=0, help="hücre sayısını geçersiz kıl")
    ap.add_argument("--zincir", type=int, default=0, help="zincir boyunu geçersiz kıl")
    ap.add_argument("--arz-carpan", type=float, default=1.0,
                    help="jeneratör arzını ölçekle (tasarım denemesi)")
    ap.add_argument("--m1", action="store_true",
                    help="M1: 3'lü bir kademe atlar, 5'li iki kademe atlar")
    a = ap.parse_args()

    s = sabitleri_oku(a.oyun)
    if a.tahta:
        s["hucre"] = a.tahta
    if a.zincir:
        s["zincir_boy"] = a.zincir
    if a.arz_carpan != 1.0:
        # Saksı da bir jeneratör; önceki sürüm onu atlıyordu, dolayısıyla
        # "arzı ×2 yap" denemesi arzın ancak bir kısmını ölçekliyordu.
        s["gen_taban"] = int(s["gen_taban"] * a.arz_carpan)
        s["saksi"] = int(s["saksi"] * a.arz_carpan)
        s["enerji_max"] = int(s["enerji_max"] * a.arz_carpan)

    print(f"[denge] {a.oyun} · {a.oturum} oturum"
          + ("  ·  M1 AÇIK (3'lü/5'li kademe atlama)" if a.m1 else ""))
    print(f"        tahta {s['hucre']} hücre ({s['hucre'] - s['jeneratör']} kullanılır) · "
          f"zincir {s['zincir_boy']} kademe · gün-1 arzı {arz(s, 1)} eşya")

    # 0 = veriden oku (varsayılan). Elle verilen değer üstün gelir ki
    # tasarım uzayı taranabilsin.
    aktif = a.zincir_aktif or _aktif_zincirleri_say(a.oyun if hasattr(a, "oyun")
                                                    else "bibo-market")
    r = kos(s, aktif, a.oturum, m1=a.m1)
    kusur = 0
    print(f"\n  {'ölçüt':<42}{'değer':>10}{'eşik':>10}")
    print("  " + "─" * 62)
    for ad, (esik, yon, etiket) in ESIK.items():
        v = r[ad]
        gecti = (v >= esik) if yon == "≥" else (v <= esik)
        if not gecti:
            kusur += 1
        YUZDE = ("sifir_acilis", "tikanma", "secim_ani",
                 "doluluk", "bitis_doluluk", "tavan_ani")
        if ad == "karar_yayilimi":
            print(f"  {etiket:<42}{v:>9.1f}p{yon + '%.1f' % esik + 'p':>10}"
                  f"  {'✓' if gecti else '✗'}")
            continue
        bicim = f"{v*100:.1f}%" if ad in YUZDE else f"{v:.2f}"
        esik_b = f"{esik*100:.0f}%" if ad in YUZDE else f"{esik:.1f}"
        print(f"  {etiket:<42}{bicim:>10}{yon + esik_b:>10}  {'✓' if gecti else '✗'}")
    print(f"\n  BİLGİ (kapı değil — oyuncu modeline duyarlı):")
    print(f"    açgözlü ortalama seçenek {r['ort_secenek']:.2f} · "
          f"seçim anı %{r['secim_ani']*100:.0f}")
    print(f"    sabırlı ortalama {r['sabirli_ort']:.2f} · maks {r['sabirli_maks']:.2f}")
    print(f"    öteki model: bitiş doluluğu sabırlıda "
          f"%{r['bitis_sabirli']*100:.0f} · tavan anı açgözlüde "
          f"%{r['tavan_acgozlu']*100:.0f}")
    print(f"    oturum ortalama doluluk %{r['doluluk']*100:.0f} — birleştirme oyununda")
    print(f"      oynadıkça DÜŞER; Travel Town'ın %20-25 boşluk değişmezi geri")
    print(f"      dönülen tahta içindir, oturum ortalaması için değil.")

    print(f"\n[denge] -> {'KAPI AÇIK' if kusur == 0 else f'KAPI KAPALI — {kusur} ölçüt tutmuyor'}")
    print("[denge] NOT: bu araç eğlenceyi ölçmez; eğlencenin ÖN KOŞULU olan")
    print("        karar alanının var olup olmadığını ölçer. Yargı oynayanındır.")
    return 1 if kusur else 0


if __name__ == "__main__":
    sys.exit(main())
