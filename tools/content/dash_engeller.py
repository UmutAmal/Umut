#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-dash ENGEL TÜRÜ KATALOĞU — 18'den 144+'e.

## NEDEN BU EKSEN

bibo-dash sonsuz koşu oyunudur ve bir engelin oyuncu için ne olduğu tek
soruyla belirlenir: **benden ne yapmamı istiyor?** Görünüşü değil, istediği
HAMLE tanımlar onu. `scripts/systems/obstacle_skins.gd` dosyasının başındaki
not bunu zaten söylüyor:

    "varyant yalnız GÖRÜNÜŞÜ değiştirir. Kaçış yönü (zıpla/kay), şerit,
     çarpışma kaydı ve animasyon türü engelin KENDİSİNE bağlıdır"

Bu yüzden 18 engeli 8 renge boyayıp 144 demek, bu oyunda içerik üretmek
DEĞİLDİR — o iş zaten `obstacle_skins.gd` içinde ve doğru yerde yapılmış.
Gerçek genişleme tepki gramerini çarpmakla olur.

## GRAMER (beş eksen)

    kaçış     zıpla | kay                                    2
    hareket   sabit · sürü · mekik · zikzak · dikey salınım
              · yatay salınım · duraksama · zıplayan
              · dalgalanan · hızlı sürü · nabız · daralan   12
    kaplama   tek şerit | çift şerit                         2
    pencere   geniş | dar                                    2
    zincir    tek | çift (ikinci hamle hemen ardından)       2

Ham çarpım 192. Bunların hepsi OYNANABİLİR DEĞİL ve üretici oynanamayanı
üretmez, eler ve kaç tane elediğini söyler. Eleme kuralları aşağıda, her
biri gerekçesiyle.

## KAP

144+ tür katalogda durur ama oyuncu bir koşuda hepsiyle karşılaşmaz.
8 bölgenin her birinin kendi HAREKET PALETİ var (3-4 hareket) ve bölgede
yalnız o paletin türleri doğar. Böylece bölge bir dil öğretir: Liman'da
sallanan şeyler vardır, Fabrika'da duraksayan şeyler. Oyuncu bölgeyi
tanıdıkça ne bekleyeceğini bilir — 144 türlük tek havuzda bu imkânsızdır.

## GÖRSEL AİLE KİMLİĞE DEĞİL DAVRANIŞA BAĞLANIR

Bu depoda alias tabloları ÜÇ KEZ kırıldı (PROP_ALIAS, NPC_ALIAS, PROP_MODEL):
içerik yeniden üretilince koddaki eşleme eski kimliklere bakar kaldı.
Burada `aile` alanı kimlikten değil (kaçış, hareket, kaplama) üçlüsünden
TÜRETİLİR. Katalog yeniden üretilse de eşleme kendiliğinden doğru kalır.
"""

import json
import os

CIKTI = os.path.join(os.path.dirname(__file__), "..", "..",
                     "games", "bibo-dash", "data", "content", "engeller.json")

# ── EKSENLER ────────────────────────────────────────────────────────────────

KACIS = ["jump", "slide"]

# Hareket: (kod_adı, yanal_mı, karmaşıklık)
# `yanal` = engel şeritler arasında yer değiştiriyor mu. Eleme kuralları buna
# bakıyor, çünkü yanal hareket eden çift şeritlik bir engel üç şeridi de
# süpürür ve kaçılamaz hâle gelir.
HAREKETLER = [
    ("",            False, 0),   # sabit
    ("drift",       True,  1),   # sürü: yavaşça yana kayar
    ("lane_slide",  True,  2),   # mekik: şeritler arasında gider gelir
    ("weave",       True,  3),   # zikzak: hızlı mekik
    ("drift_fast",  True,  2),   # hızlı sürü
    ("bob",         False, 1),   # dikey salınım (süzülen kuş)
    ("swing",       False, 1),   # yatay salınım (sarkaç tabela)
    ("stopgo",      False, 2),   # duraksama: ilerle-dur-ilerle
    ("bounce",      False, 2),   # zıplayan top: alçakken tehlike
    ("flap",        False, 1),   # dalgalanan çarşaf
    ("nabiz",       False, 2),   # YENİ — ritmik açılıp kapanır
    ("daralan",     False, 3),   # YENİ — yaklaştıkça genişler
]

KAPLAMA = [1, 2]
PENCERE = ["genis", "dar"]
ZINCIR = ["tek", "cift"]

# ── BOY: hamlenin BÜYÜKLÜĞÜ ────────────────────────────────────────────────
# Aynı hamleyi istemek yetmez; ne kadarını istediği de engeli tanımlar.
# Zıplanacak engelde: kısa engel bir sıçramayla, uzun engel tam zıplamayla
# geçilir — tam zıplama havada daha uzun kalmak, yani bir sonraki hamleye
# daha geç dönmek demektir.
# Kayılacak engelde: alçak engel tam kaymayı zorunlu kılar, yüksek engelin
# altından kayarken erken kalkılabilir.
# Motor tarafında bu tek bir ölçek çarpanıdır; oynanışta bir taahhüt farkıdır.
BOY = ["kisa", "uzun"]

# ── BÖLGELER (kap) ──────────────────────────────────────────────────────────
# Her bölgenin bir hareket paleti var. `sabit` her bölgede duruyor: temel
# dilbilgisi her yerde geçerli olmalı, yoksa oyuncu bölge değişince sıfırdan
# öğrenmek zorunda kalır.
BOLGELER = [
    ("sokak",    "Sokak",        ["", "drift", "bob"]),
    ("carsi",    "Çarşı",        ["", "swing", "stopgo"]),
    ("liman",    "Liman",        ["", "swing", "flap", "bob"]),
    ("fabrika",  "Fabrika",      ["", "stopgo", "nabiz"]),
    ("park",     "Park",         ["", "bounce", "bob"]),
    ("catilar",  "Çatılar",      ["", "lane_slide", "flap"]),
    ("tunel",    "Tünel",        ["", "nabiz", "daralan"]),
    ("otoyol",   "Otoyol",       ["", "weave", "drift_fast", "drift"]),
]

# ── GÖRSEL AİLE: DAVRANIŞTAN TÜRETİLİR ──────────────────────────────────────
# Anahtar: (kaçış, yanal_mı, kaplama). Değer: main.gd içindeki mevcut görsel
# aile adı — hepsinin zaten hem kod-çizimi kurucusu hem `obstacle_skins.gd`
# varyant listesi var.
AILE = {
    ("jump",  False, 1): "crate",
    ("jump",  False, 2): "barrier",
    ("jump",  True,  1): "slider",
    ("jump",  True,  2): "cart",       # eleme kuralı bunu zaten engelliyor
    ("slide", False, 1): "pipe",
    ("slide", False, 2): "laundry",
    ("slide", True,  1): "birds",
    ("slide", True,  2): "sign",       # eleme kuralı bunu zaten engelliyor
}

# ── AİLE SINIFLARI: TEK KAYNAK ─────────────────────────────────────────────
# Bu iki liste hem düzeltmede hem doğrulamada kullanılıyor. İlk sürümde ikisi
# ayrı ayrı yazılmıştı ve `manhole` düzeltme listesinde unutulmuştu: doğrulayıcı
# kırmızı verdi. Aynı bilgiyi iki yere yazmak, ikisinin ayrışmasını beklemektir.
YER_AILELERI = ("crate", "barrier", "ball", "sweeper", "slider", "cart",
                "stand", "manhole", "hurdle", "pothole", "sawhorse", "hydrant")
UST_AILELERI = ("pipe", "laundry", "birds", "sign")

# Hareketi olan türler için aileyi daha da özelleştir: hareketin kendisi
# görsel bir vaattir. Zıplayan bir kutu değil, zıplayan bir TOP olmalı.
AILE_HAREKET = {
    "bounce": "ball",
    "stopgo": "sweeper",
    "weave":  "bike",
    "flap":   "laundry",
    "swing":  "sign",
    "bob":    "birds",
    "nabiz":  "manhole",
    "daralan": "stand",
}


def elenme_sebebi(kacis, hareket, yanal, kaplama, pencere, zincir, boy):
    """Bu kombinasyon oynanamıyorsa sebebini döndür, oynanıyorsa None.

    Her kural bir OYNANABİLİRLİK iddiasıdır ve gerekçesi yazılıdır.
    Kural yazmak kolay; kuralın neden var olduğunu unutmak pahalıdır."""

    # K1 — Yanal hareket eden çift şeritlik engel ÜÇ ŞERİDİ de süpürür.
    # Oyuncunun kaçacak şeridi kalmaz. Bu bir zorluk değil, haksızlıktır.
    if kaplama == 2 and yanal:
        return "çift şerit + yanal hareket = üç şeridi süpürür, kaçılamaz"

    # K2 — Kayarak geçilen zıplayan engel: top yukarıdayken altından
    # geçilir, aşağıdayken geçilmez. Oyuncu kayma tuşuna bastığında topun
    # nerede olduğunu göremez (kayma sabit süreli). Kumar olur.
    if kacis == "slide" and hareket == "bounce":
        return "zıplayan engelin altından kayma zamanlaması görülemez"

    # K3 — Dar pencere + yanal hareket + çift zincir: ilk engel hâlâ şerit
    # değiştirirken ikinci hamleyi yapmak gerekir. Ölçülebilir bir tepki
    # süresi kalmıyor.
    if zincir == "cift" and pencere == "dar" and yanal:
        return "dar pencerede yanal engel + ikinci hamle: tepki süresi yok"

    # K4 — Çift şerit + çift zincir + dar pencere: iki geniş engel arka
    # arkaya ve arada nefes yok.
    if zincir == "cift" and pencere == "dar" and kaplama == 2:
        return "iki çift şeritlik engel arka arkaya, dar pencerede"

    # K5 — `daralan` yaklaştıkça genişler; çift şeritte zaten en geniş
    # hâlinde başlar, genişleyecek yeri yoktur. Hareket anlamını yitirir.
    if hareket == "daralan" and kaplama == 2:
        return "daralan engel çift şeritte genişleyemez, hareket anlamsız"

    # K6 — Uzun zıplama havada uzun kalmaktır; dar pencerede ikinci hamleyi
    # yapacak zaman kalmaz. Oyuncu daha yere inmeden ikinci engel gelir.
    if boy == "uzun" and kacis == "jump" and zincir == "cift" and pencere == "dar":
        return "uzun zıplama + dar pencerede ikinci hamle: yere inilemez"

    # K7 — Yüksek (kısa boylu) kayma engeli zaten şerit değiştirerek de
    # geçilebiliyor; buna bir de nabız/daralan gibi ritim eklemek engeli
    # okunmaz yapar, çünkü iki farklı kaçış yolu iki farklı ritim ister.
    if boy == "kisa" and kacis == "slide" and hareket in ("nabiz", "daralan"):
        return "yüksek kayma engeli + ritim: iki kaçış yolu iki ritim ister"

    return None


def zorluk(hareket_karmasi, kaplama, pencere, zincir, boy):
    """0-3 bandında zorluk. Etiket değil ÖLÇÜ: her terim oyuncudan istenen
    ek işi sayıyor."""
    z = hareket_karmasi                       # 0-3
    z += 1 if kaplama == 2 else 0             # kaçacak şerit azalır
    z += 1 if pencere == "dar" else 0         # tepki süresi kısalır
    z += 2 if zincir == "cift" else 0         # ikinci hamle
    return min(3, z // 2)


def uret():
    turler = []
    elenen = {}
    for kacis in KACIS:
        for hareket, yanal, karmasa in HAREKETLER:
            for kaplama in KAPLAMA:
                for pencere in PENCERE:
                    for zincir in ZINCIR:
                      for boy in BOY:
                        sebep = elenme_sebebi(kacis, hareket, yanal,
                                              kaplama, pencere, zincir, boy)
                        if sebep:
                            elenen[sebep] = elenen.get(sebep, 0) + 1
                            continue
                        aile = AILE_HAREKET.get(hareket)
                        if aile is None:
                            aile = AILE[(kacis, yanal, kaplama)]
                        # Kaçış yönü aileyle çelişmemeli: kayarak geçilen bir
                        # engel yerde duran kutu olamaz, oyuncu yanılır.
                        if kacis == "slide" and aile in YER_AILELERI:
                            aile = "pipe" if kaplama == 1 else "laundry"
                        elif kacis == "jump" and aile in UST_AILELERI:
                            aile = "crate" if kaplama == 1 else "barrier"
                        hid = "%s_%s_%d_%s_%s_%s" % (
                            "z" if kacis == "jump" else "k",
                            hareket or "sabit", kaplama,
                            "g" if pencere == "genis" else "d",
                            "1" if zincir == "tek" else "2",
                            "k" if boy == "kisa" else "u")
                        # İkinci hamle: zincirin ikinci engeli TERS hamleyi
                        # ister. Aynı hamleyi iki kez istemek zincir değil,
                        # tekrardır.
                        ikinci = ""
                        if zincir == "cift":
                            ikinci = "slide" if kacis == "jump" else "jump"
                        turler.append({
                            "id": hid,
                            "kacis": kacis,
                            "hareket": hareket,
                            "kaplama": kaplama,
                            "pencere": pencere,
                            "zincir": zincir,
                            "boy": boy,
                            "ikinci_kacis": ikinci,
                            "aile": aile,
                            "zorluk": zorluk(karmasa, kaplama, pencere, zincir, boy),
                        })

    # ── BÖLGE ATAMASI (kap) ─────────────────────────────────────────────────
    # ── KAP: TÜR HER UYGUN BÖLGEDE DEĞİL, İKİSİNDE DOĞAR ──────────────────
    # İlk sürüm "hareketi paletteyse bölgeye ekle" diyordu. Sonuç: `sabit`
    # hareketi sekiz paletin de içinde olduğu için bütün statik türler sekiz
    # bölgede birden doğuyordu ve bölge başına 56 aktif tür çıkıyordu.
    # 56 tür bir dil değil, gürültüdür — oyuncu bölgenin ne öğrettiğini
    # ayırt edemez.
    #
    # Doğrusu: tür, hareketinin geçtiği bölgeler arasından DETERMİNİSTİK
    # olarak ikisine düşer. Böylece her bölge dar bir sözlük taşır ve
    # bölgeler arası geçiş gerçekten yeni bir şey getirir.
    # 1 = her tür TEK bir bölgede doğar. 2 denendi ve taştı: `swing` yalnız
    # iki palette geçtiği için bütün sallanan türler o iki bölgeye birden
    # düşüyordu (Liman 79 aktif tür). Tek bölge, bölgeler arası geçişi de
    # gerçek bir keşfe çevirir: yeni bölge yeni sözlük demektir.
    BOLGE_BASINA_TUR_TEKRARI = 1
    bolge_ad = []
    for bi, (bid, bad, palet) in enumerate(BOLGELER):
        bolge_ad.append({"id": bid, "ad": bad, "palet": palet})
    for ti, t in enumerate(turler):
        uygun = [bi for bi, (_, _, palet) in enumerate(BOLGELER)
                 if t["hareket"] in palet]
        if not uygun:
            continue
        n = min(BOLGE_BASINA_TUR_TEKRARI, len(uygun))
        # indeksten türet: rastgelelik yok, yeniden üretim aynı sonucu verir
        t["bolgeler"] = sorted(uygun[(ti + k) % len(uygun)] for k in range(n))

    # Hiçbir bölgeye düşmeyen tür = ölü içerik. Bu depoda 98 hikâye bölümü,
    # 70 arena ve 6 dalga tipi tam olarak böyle kaybolmuştu.
    oksuz = [t["id"] for t in turler if not t.get("bolgeler")]
    if oksuz:
        raise SystemExit("HATA: %d tür hiçbir bölgede doğmuyor: %s"
                         % (len(oksuz), oksuz[:8]))

    return turler, elenen, bolge_ad


def dogrula(turler, bolgeler):
    hata = []
    # Her bölgede her iki kaçış hamlesi de bulunmalı; yoksa bölge tek tuşluk
    # olur ve oyun orada kendini kapatır.
    for bi, b in enumerate(bolgeler):
        bt = [t for t in turler if bi in t["bolgeler"]]
        if len(bt) < 8:
            hata.append("%s bölgesinde yalnız %d tür var (en az 8)"
                        % (b["ad"], len(bt)))
        # ÜST SINIR DA BİR KURALDIR. Kap ilkesi "çok içerik" değil "aynı anda
        # sınırlı içerik" demek; sınırı yazmazsan kap kap olmaz.
        if len(bt) > 40:
            hata.append("%s bölgesinde %d tür aktif (en çok 40) — kap taşıyor"
                        % (b["ad"], len(bt)))
        for k in KACIS:
            if not any(t["kacis"] == k for t in bt):
                hata.append("%s bölgesinde '%s' hamlesi hiç istenmiyor"
                            % (b["ad"], k))
        # Zorluk bandı: bölgede hem kolay hem zor tür bulunmalı, yoksa
        # zorluk eğrisi bölge içinde düzleşir.
        zs = set(t["zorluk"] for t in bt)
        if len(zs) < 2:
            hata.append("%s bölgesinde tek zorluk bandı var (%s)" % (b["ad"], zs))
    # Kimlikler tekil mi
    ids = [t["id"] for t in turler]
    if len(ids) != len(set(ids)):
        hata.append("tekrarlayan kimlik var")
    # Görsel aile kaçış yönüyle çelişmemeli
    for t in turler:
        if t["kacis"] == "slide" and t["aile"] in YER_AILELERI:
            hata.append("%s: kayarak geçilecek ama ailesi yer engeli (%s)"
                        % (t["id"], t["aile"]))
        if t["kacis"] == "jump" and t["aile"] in UST_AILELERI:
            hata.append("%s: zıplanacak ama ailesi üst engeli (%s)"
                        % (t["id"], t["aile"]))
    return hata


def main():
    turler, elenen, bolgeler = uret()
    hata = dogrula(turler, bolgeler)
    if hata:
        for h in hata:
            print("HATA: " + h)
        raise SystemExit(1)

    yol = os.path.normpath(CIKTI)
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with open(yol, "w", encoding="utf-8") as f:
        json.dump({"engeller": turler, "bolgeler": bolgeler}, f,
                  ensure_ascii=False, indent=1)

    ham = (len(KACIS) * len(HAREKETLER) * len(KAPLAMA) * len(PENCERE)
           * len(ZINCIR) * len(BOY))
    print("[engel] %d tür · ham çarpım %d · elenen %d"
          % (len(turler), ham, ham - len(turler)))
    print("[engel] eleme sebepleri:")
    for s, n in sorted(elenen.items(), key=lambda kv: -kv[1]):
        print("         %3d × %s" % (n, s))
    print("[engel] bölge başına aktif tür:")
    for bi, b in enumerate(bolgeler):
        bt = [t for t in turler if bi in t["bolgeler"]]
        zb = {}
        for t in bt:
            zb[t["zorluk"]] = zb.get(t["zorluk"], 0) + 1
        print("         %-9s %3d tür · zorluk dağılımı %s"
              % (b["ad"], len(bt), dict(sorted(zb.items()))))
    print("[engel] kap: %d katalogda, bölgede en çok %d aktif"
          % (len(turler), max(len([t for t in turler if bi in t["bolgeler"]])
                              for bi in range(len(bolgeler)))))


if __name__ == "__main__":
    main()
