#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-dash ENGEL DESENİ KATALOĞU — 70'ten 560'a.

## DESEN NEDİR

Bir desen, engel TÜRLERİNİN dizilişi değildir — türleri katalog veriyor
(`tools/content/dash_engeller.py`, 227 tür). Desen bir RİTİMDİR: oyuncudan
hangi anda hangi hamlenin isteneceği.

Oyuncu bir deseni önce ezberler, sonra tanır, sonra refleksle geçer. Bu üç
aşama ancak desenin bir ÖLÇÜSÜ varsa mümkündür. Rastgele dizilmiş engeller
ezberlenemez, tanınamaz ve refleks geliştirmez — yalnız tepki testi olur.

## ÖLÇÜ VE BİRİM

Her desen 8 birimlik bir ölçüdür. Her birim ya bir HAMLE ister ya da NEFES
verir:

    .  nefes    — hiçbir şey yok, oyuncu toparlanır
    Z  zıpla    — yer engeli
    K  kay      — üst engel
    S  şerit    — çift şeritlik engel, yan şeride geçmek gerekir

Birim aralığı hıza göre değil MESAFEYE göre sabit (2,2 m): oyuncu hızlandıkça
aynı desen daha az zaman tanır, yani zorluk hızla birlikte kendiliğinden
artar. Ayrı bir "hızlı sürüm" üretmeye gerek yok.

## ZORLUK ÖLÇÜLÜR, ETİKETLENMEZ

    yogunluk = hamle sayısı / birim sayısı
    darlik   = arka arkaya hamle isteyen birim çiftlerinin oranı
    zorluk   = yogunluk ve darlik'ten türetilen 0-3 bandı

Etiket iddia değil hesap. `tests/desen_check.gd` bunu ayrıca DOĞRULUYOR:
bant yükseldikçe botun hata payı daralmalı. Etiket ile ölçüm uyuşmuyorsa
etiket yalan söylüyordur.

## OYNANAMAZ DESEN ÜRETİLMEZ

Üretici şunları REDDEDER ve kaç tane elediğini yazar:
  · Aynı karede iki farklı hamle isteyen birim (zıpla + kay)
  · Zıplamadan hemen sonraki birimde kayma istemek (havadayken kayılamaz)
  · Üç şeridin üçünü birden kapatan birim (kaçış yok)
  · Baştan sona nefessiz ölçü (oyuncu tek hata payı bulamaz)

## KAP

560 desen katalogda. Bir koşuda oyuncu hepsini görmez:
  · bölge kendi engel türleriyle kurar (tür seçimi `_engel_sec`'te)
  · zorluk bandı koşu ilerledikçe açılır
  · aynı desen arka arkaya gelmez (`_son_desen` engeli)
"""

import json
import os

CIKTI = os.path.join(os.path.dirname(__file__), "..", "..",
                     "games", "bibo-dash", "data", "content", "desenler.json")

BIRIM = 8                # ölçü uzunluğu
BIRIM_DZ = 2.2           # birimler arası mesafe (m)
LANE = [0, 1, 2]

# Hamle harfleri ve istedikleri kaçış
HAMLE = {"Z": "jump", "K": "slide", "S": "serit"}


def olcu_uret(kod: int):
    """Sayıdan ölçü üret. Deterministik: aynı sayı aynı ölçü.

    Taban 4: her birim {nefes, zıpla, kay, şerit}. 8 birim → 4^8 = 65536
    olası ölçü; bunların çoğu oynanamaz ve elenecek."""
    harf = [".", "Z", "K", "S"]
    o = []
    n = kod
    for _ in range(BIRIM):
        o.append(harf[n % 4])
        n //= 4
    return o


def elenme_sebebi(o):
    hamleler = [i for i, c in enumerate(o) if c != "."]
    if not hamleler:
        return "hiç hamle istemiyor — desen değil boşluk"
    if len(hamleler) == BIRIM:
        return "hiç nefes yok — oyuncuya hata payı kalmıyor"

    for i in range(len(o) - 1):
        # ZIPLADIKTAN SONRA KAYILAMAZ: zıplama yayı bir sonraki birim
        # boyunca sürüyor, oyuncu havadayken kayma tuşuna basamaz.
        if o[i] == "Z" and o[i + 1] == "K":
            return "zıplamanın hemen ardından kayma — oyuncu havada"
        # ŞERİT DEĞİŞTİRİRKEN ZIPLAMA: iki hamle aynı ana sıkışıyor.
        if o[i] == "S" and o[i + 1] == "S":
            return "arka arkaya iki şerit değişimi — tek şerit kalmıyor"

    # ÜÇ HAMLE ARKA ARKAYA: ölçünün nefes alma ritmi kalmıyor.
    ard = 0
    for c in o:
        ard = ard + 1 if c != "." else 0
        if ard >= 3:
            return "üç birim arka arkaya hamle — ritim değil baskı"
    return None


def zorluk_olc(o):
    hamle_sayisi = sum(1 for c in o if c != ".")
    yogunluk = hamle_sayisi / float(BIRIM)
    ardisik = sum(1 for i in range(len(o) - 1)
                  if o[i] != "." and o[i + 1] != ".")
    darlik = ardisik / float(BIRIM - 1)
    # Şerit değişimi en pahalı hamle: hem yan hem zamanlama.
    serit = sum(1 for c in o if c == "S") / float(BIRIM)
    # ── ŞERİT AĞIRLIĞI DÜŞÜRÜLDÜ ──────────────────────────────────────────
    # İlk sürüm şerit değişimini 1,6 ağırlıkla sayıyordu ve `desen_check`
    # bunu yakaladı: bant 3'ün ortalama "en dar aralığı" 2,54 m, bant 2'nin
    # 2,29 m'sinden GENİŞ çıktı — yani sözde en zor bant, oyuncuya daha çok
    # tepki süresi bırakıyordu.
    #
    # Sebep şuydu: şerit değişimi bir talep ama zamanlamayı SIKIŞTIRMIYOR.
    # Sıçrayarak koşulan bir oyunda asıl baskı iki hamle arasında kalan
    # süredir. Ağırlık 1,6 → 0,8'e indi, darlık 2,4 → 3,0'a çıktı.
    puan = yogunluk * 2.0 + darlik * 3.0 + serit * 0.8
    band = 0
    if puan >= 2.30:
        band = 3
    elif puan >= 1.55:
        band = 2
    elif puan >= 0.90:
        band = 1
    # ── EN ZOR BANT ARDIŞIK HAMLE İSTEMEK ZORUNDA ─────────────────────────
    # Bant 3'ün vaadi "nefes yok"tur. Hamleleri birbirinden uzak duran bir
    # ölçü, kaç hamle isterse istesin o vaadi tutmaz. Ardışık çift yoksa
    # tavan 2'dir — etiket, oyuncunun hissedeceği şeyi anlatmalı.
    if band == 3 and ardisik == 0:
        band = 2
    return band, round(puan, 3)


def desene_cevir(o, idx):
    """Ölçüyü oyunun beklediği desen sözlüğüne çevir.

    `kind` alanı bir TÜR DEĞİL, istenen hamlenin işaretidir: `_spawn_pattern`
    onu bölgenin aktif kümesinden gerçek bir türle değiştiriyor. Buraya
    somut tür yazmak, 227 türlük kataloğu devre dışı bırakırdı."""
    engeller = []
    paralar = []
    orta = (BIRIM - 1) / 2.0
    for i, c in enumerate(o):
        dz = round((i - orta) * BIRIM_DZ, 2)
        if c == ".":
            # NEFES BİRİMİ PARA TAŞIR: nefes boş zaman değil, ödül zamanıdır.
            paralar.append({"lane": LANE[(idx + i) % 3], "dz": dz})
            continue
        if c == "S":
            # Çift şeritlik engel: kaçış şeridi HER ZAMAN açık kalmalı.
            # Şerit 0 ya da 2'ye konur, ortadaki şerit kaçış yoludur.
            lane = 0 if (idx + i) % 2 == 0 else 2
            engeller.append({"lane": lane, "kind": "barrier", "dz": dz})
        elif c == "Z":
            lane = LANE[(idx + i) % 3]
            engeller.append({"lane": lane, "kind": "crate", "dz": dz})
            # ZIPLAMA ÖDÜLLENDİRİLİR: yay boyunca yay şeklinde para.
            paralar.append({"lane": lane, "dz": dz, "y": 1.6})
        else:  # K
            lane = LANE[(idx + i) % 3]
            engeller.append({"lane": lane, "kind": "hurdle", "dz": dz})
    band, puan = zorluk_olc(o)
    return {
        "id": "d%04d" % idx,
        "olcu": "".join(o),
        "diff": band,
        "zorluk_puani": puan,
        "obstacles": engeller,
        "coins": paralar,
    }


def uret(hedef=560):
    """TÜM geçerli ölçüleri say, sonra bantlardan DENGELİ seç.

    İlk sürüm kod sırasına göre ilk 560 geçerli ölçüyü alıyordu ve bu
    sessiz bir yanlılık üretiyordu: taban-4 sayımda düşük kodlar ağırlıklı
    olarak "." (nefes) birimi veriyor, yani seçim kolay desenlere kayıyordu.
    Bant dağılımı {0:129, 1:255, 2:152, 3:24} çıktı — en zor bant katalogun
    yalnız %4'ü, yani pratikte hiç görülmeyecek bir bant.

    Doğrusu: 65536 ölçünün hepsini denetle, geçerli olanları bantlara ayır,
    her banttan eşit pay al. Zorluk eğrisi ancak her bandın DOLU olmasıyla
    vardır.
    """
    bantlar = {0: [], 1: [], 2: [], 3: []}
    elenen = {}
    gorulen = set()
    for kod in range(4 ** BIRIM):
        o = olcu_uret(kod)
        anahtar = "".join(o)
        if anahtar in gorulen:
            continue
        gorulen.add(anahtar)
        sebep = elenme_sebebi(o)
        if sebep:
            elenen[sebep] = elenen.get(sebep, 0) + 1
            continue
        band, _ = zorluk_olc(o)
        bantlar[band].append(o)

    # Her banttan eşit pay; bir bant yetmezse kalanı diğerlerinden tamamla.
    pay = hedef // len(bantlar)
    secilen = []
    for b in sorted(bantlar):
        havuz = bantlar[b]
        # Havuzu ölçü metnine göre sırala: deterministik ve ölçü çeşitliliği
        # yüksek bir dilim verir (kod sırası hep aynı başlangıcı seçiyordu).
        havuz.sort(key=lambda x: ("".join(x)[::-1], "".join(x)))
        adim = max(1, len(havuz) // pay) if pay else 1
        secilen.extend([(b, x) for x in havuz[::adim][:pay]])
    # Eksik kalırsa en dolu banttan tamamla
    i = 0
    tum = [(b, x) for b in sorted(bantlar) for x in bantlar[b]]
    while len(secilen) < hedef and i < len(tum):
        if tum[i] not in secilen:
            secilen.append(tum[i])
        i += 1

    cikti = []
    for idx, (band, o) in enumerate(secilen[:hedef]):
        cikti.append(desene_cevir(o, idx))
    return cikti, elenen


def dogrula(desenler):
    hata = []
    if len(desenler) < 560:
        hata.append("desen sayısı %d, hedef 560" % len(desenler))
    olculer = set()
    for d in desenler:
        if d["olcu"] in olculer:
            hata.append("%s: tekrarlayan ölçü %s" % (d["id"], d["olcu"]))
        olculer.add(d["olcu"])
        if not d["obstacles"]:
            hata.append("%s: hiç engel yok" % d["id"])
        # Her ölçüde en az bir kaçış şeridi açık kalmalı — aynı dz'de üç
        # şerit birden kapanırsa desen geçilemez.
        by_dz = {}
        for e in d["obstacles"]:
            by_dz.setdefault(e["dz"], set()).add(e["lane"])
        for dz, lanes in by_dz.items():
            if len(lanes) >= 3:
                hata.append("%s: dz=%.1f'de üç şerit de kapalı — kaçış yok"
                            % (d["id"], dz))
    # ZORLUK BANDI GERÇEKTEN DAĞILIYOR MU: hepsi tek bantsa "zorluk eğrisi"
    # iddiası boştur ve koşu hep aynı hissedilir.
    bantlar = {}
    for d in desenler:
        bantlar[d["diff"]] = bantlar.get(d["diff"], 0) + 1
    if len(bantlar) < 4:
        hata.append("zorluk yalnız %d bantta (%s) — eğri yok"
                    % (len(bantlar), sorted(bantlar)))
    for b, n in bantlar.items():
        if n < 20:
            hata.append("zorluk bandı %d yalnız %d desen taşıyor — pratikte görülmez"
                        % (b, n))
    return hata, bantlar


def main():
    desenler, elenen = uret()
    hata, bantlar = dogrula(desenler)
    if hata:
        for h in hata[:20]:
            print("HATA: " + h)
        raise SystemExit(1)
    yol = os.path.normpath(CIKTI)
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with open(yol, "w", encoding="utf-8") as f:
        json.dump({"desenler": desenler}, f, ensure_ascii=False, indent=1)
    print("[desen] %d desen · ölçü %d birim × %.1f m" % (len(desenler), BIRIM, BIRIM_DZ))
    print("[desen] eleme sebepleri:")
    for s, n in sorted(elenen.items(), key=lambda kv: -kv[1]):
        print("         %5d × %s" % (n, s))
    print("[desen] zorluk dağılımı: %s" % dict(sorted(bantlar.items())))
    print("[desen] kap: 560 katalogda · bölge kendi türleriyle kurar · "
          "bant koşu ilerledikçe açılır")
    for b in sorted(bantlar):
        ornek = next(d for d in desenler if d["diff"] == b)
        print("         bant %d örnek: %s (puan %.2f)"
              % (b, ornek["olcu"], ornek["zorluk_puani"]))


if __name__ == "__main__":
    main()
