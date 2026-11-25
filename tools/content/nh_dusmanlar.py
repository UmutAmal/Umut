#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""night-hunt DÜŞMAN ve DALGA TİPİ ÜRETECİ — 24 + 24.

═══════════════════════════════════════════════════════════════════════════
İKİ SİSTEM DE HİÇ YOKTU
═══════════════════════════════════════════════════════════════════════════

`icerik.py`: düşman türü 2/24 · dalga tipi 0/24. İkisi de gerçek sıfıra yakın:
`main.gd:_spawn_wave()` her şeyi elle kodluyordu — sayı formülü, kurt oranı,
konum, renk, hız, ses. Tek ayrım `kurt: bool`.

═══════════════════════════════════════════════════════════════════════════
GECE EKSENİ 10. DALGADA TÜKENİYORDU — önce bu düzeltildi
═══════════════════════════════════════════════════════════════════════════

`_night_factor() = (wave-1)/9` TEK YÖNLÜ. 10. dalgadan sonra gece 1.0'da
sabitleniyor ve vampir ailesi **bir daha asla görünmüyor**. 24 düşmanın yarısı
gündüze aitse yarısı ölü içerik demektir. Gece artık DÖNGÜ (bkz. main.gd).

═══════════════════════════════════════════════════════════════════════════
KAPALI KÜMELER — 8 DAVRANIŞ, 8 KURAL
═══════════════════════════════════════════════════════════════════════════

24 kod dalı test edilemez; 24 JSON satırı sayılabilir.
  · düşman: 8 davranış × 3 varyant = 24
  · dalga:  8 kural × 3 kayıt = 24

Davranışlar mevcut alanlardan türer (`walk_speed`, `walk_dir`, `LIMB_DAMAGE`,
`olcek`), yeni fizik yazılmaz.

═══════════════════════════════════════════════════════════════════════════
TON DAĞITIMI — RASTGELE DEĞİL
═══════════════════════════════════════════════════════════════════════════

`main.gd:210` bugün `jit = _rng.randf_range(-0.09, 0.09)` yapıyor — bu tam
olarak `varyant.gd`'nin REDDETTİĞİ rastgele kümelenme (doğum günü paradoksu).
Tonlar veride EŞİT DAĞITILMIŞ olarak duruyor.
"""
import json, os, sys, colorsys, collections

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "night-hunt"))
DATA = os.path.join(KOK, "data", "content")

# `ragdoll.gd` / `main.gd` tarafında tanınacak kapalı küme.
DAVRANIS = ["yuru", "kosan", "ziplayan", "surunen",
            "kalkanli", "zirhli", "patlayan", "bolunen"]
# Her davranışın hangi silahı doğru yaptığı — §9.3'ün ölçülebilir karşılığı.
ZAYIF = {"yuru": "isabet", "kosan": "atis_hizi", "ziplayan": "isabet",
         "surunen": "menzil", "kalkanli": "menzil", "zirhli": "menzil",
         "patlayan": "atis_hizi", "bolunen": "atis_hizi"}

AILE = ["vampir", "kurt", "hayalet"]      # gece ağırlığı farklı üç aile
AILE_GECE = {"vampir": 0.20, "kurt": 1.00, "hayalet": 0.60}

ADLAR = [
 "Uşak","Vekil","Efendi", "Yavru","Ergen","Alfa", "Sis","Fısıltı","Gölge",
 "Tırmanan","Sıçrayan","Uçan", "Sürüngen","Kement","Kıvrım",
 "Siperci","Kalkanlı","Duvar", "Zırhlı","Miğfer","Tank",
 "Fitil","Bomba","Yankı",
]

# 8 dalga kuralı — kod tarafında tek `match` ile karşılanır.
KURAL = ["yok", "sis", "karanlik", "cift_yon",
         "sirali", "tek_dev", "varil_bol", "kosan"]
KURAL_AD = {"yok": "Düz", "sis": "Sis", "karanlik": "Karanlık",
            "cift_yon": "İki Yön", "sirali": "Dizi", "tek_dev": "Tek Dev",
            "varil_bol": "Varil Bolluğu", "kosan": "Sürü"}


def uret():
    hatalar = []

    # ── DÜŞMANLAR ──────────────────────────────────────────────────────────
    dusmanlar = []
    i = 0
    for di, dav in enumerate(DAVRANIS):
        for vi in range(3):
            aile = AILE[vi]
            h = i / 24.0                      # EŞİT dağıtım — rastgele değil
            s, v = {"vampir": (0.45, 0.62), "kurt": (0.55, 0.48),
                    "hayalet": (0.30, 0.78)}[aile]
            r, g, b = colorsys.hsv_to_rgb(h, s, v)
            dusmanlar.append({
                "id": "dus_%02d" % i,
                "ad": "%s %s" % (aile.capitalize(), ADLAR[i]),
                "aile": aile,
                "davranis": dav,
                "zayif_eksen": ZAYIF[dav],
                "can": [80, 120, 160][vi] + di * 14,
                "hiz": [58.0, 86.0, 70.0][vi] * (1.0 + di * 0.04),
                "olcek": 1.0 + (0.6 if dav == "zirhli" else 0.0) + vi * 0.05,
                "ton_hex": "#%02X%02X%02X" % (int(r*255), int(g*255), int(b*255)),
                "ton_indeks": i, "ton_toplam": 24,
                "gece_agirlik": AILE_GECE[aile],
                "gunduz_agirlik": 1.0 - AILE_GECE[aile],
            })
            i += 1

    # ── DALGA TİPLERİ ──────────────────────────────────────────────────────
    dalgalar = []
    for ki, kural in enumerate(KURAL):
        for vi in range(3):
            j = ki * 3 + vi
            # Karışım: bu kuralın davranışına yakın düşmanlardan seçilir.
            karisim = [d["id"] for d in dusmanlar
                       if d["davranis"] == DAVRANIS[(ki + vi) % len(DAVRANIS)]][:2]
            dalgalar.append({
                "id": "dalga_%02d" % j,
                "ad": "%s %d" % (KURAL_AD[kural], vi + 1),
                "kural": kural,
                "karisim": karisim,
                "sayi_carpan": [0.8, 1.0, 1.4][vi],
                "aralik": [90.0, 70.0, 55.0][vi],
                "gece_alt": [0.0, 0.30, 0.60][vi],
                "gece_ust": [0.45, 0.75, 1.00][vi],
                "agirlik": 1.0,
            })

    # ── DENETİM ────────────────────────────────────────────────────────────
    for lst, ad, n in ((dusmanlar, "düşman", 24), (dalgalar, "dalga", 24)):
        if len(lst) != n:
            hatalar.append("%s sayısı %d — %d olmalı" % (ad, len(lst), n))
        ids = [x["id"] for x in lst]
        if len(ids) != len(set(ids)):
            hatalar.append("%s kimliği yineleniyor" % ad)
    adlar = [d["ad"] for d in dusmanlar]
    if len(adlar) != len(set(adlar)):
        hatalar.append("düşman adı yineleniyor")
    say = collections.Counter(d["davranis"] for d in dusmanlar)
    for dv in DAVRANIS:
        if say[dv] != 3:
            hatalar.append("'%s' davranışı %d düşmanda — 3 olmalı" % (dv, say[dv]))
    ksay = collections.Counter(d["kural"] for d in dalgalar)
    for kr in KURAL:
        if ksay[kr] != 3:
            hatalar.append("'%s' kuralı %d dalgada — 3 olmalı" % (kr, ksay[kr]))
    # HER SİLAH EKSENİNİN KARŞILIĞI OLMALI — yoksa §9.3 eşleşmesi kurulmaz.
    eks = set(d["zayif_eksen"] for d in dusmanlar)
    for e in ("isabet", "menzil", "atis_hizi"):
        if e not in eks:
            hatalar.append("'%s' ekseninde hiç düşman yok — o silah hiç doğru olmaz" % e)
    # KARIŞIMDAKİ HER KİMLİK GERÇEKTEN VAR MI
    did = set(d["id"] for d in dusmanlar)
    for dl in dalgalar:
        if not dl["karisim"]:
            hatalar.append("'%s' karışımı boş — dalga boş doğar" % dl["id"])
        for k in dl["karisim"]:
            if k not in did:
                hatalar.append("'%s' var olmayan düşmana işaret ediyor: %s" % (dl["id"], k))
    # GECE BANDI TÜM ARALIĞI KAPSIYOR MU — kapsamayan bant = ulaşılamaz dalga
    kapsam = [0.0] * 11
    for dl2 in dalgalar:
        for t in range(11):
            g = t / 10.0
            if dl2["gece_alt"] <= g <= dl2["gece_ust"]:
                kapsam[t] += 1
    for t, c in enumerate(kapsam):
        if c == 0:
            hatalar.append("gece %.1f seviyesinde hiç dalga tipi yok" % (t / 10.0))

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    os.makedirs(DATA, exist_ok=True)
    json.dump({"dusmanlar": dusmanlar}, open(os.path.join(DATA, "dusmanlar.json"), "w",
              encoding="utf-8"), ensure_ascii=False, indent=1)
    json.dump({"dalgalar": dalgalar}, open(os.path.join(DATA, "dalga_tipleri.json"), "w",
              encoding="utf-8"), ensure_ascii=False, indent=1)
    print("[nh] %d düşman = %d davranış × 3 · ton aralığı %.1f°"
          % (len(dusmanlar), len(DAVRANIS), 360.0 / 24))
    print("[nh] %d dalga tipi = %d kural × 3 · gece bandı 0.0-1.0 tam kapsanıyor"
          % (len(dalgalar), len(KURAL)))
    print("[nh] zayıf eksen dağılımı: %s"
          % dict(collections.Counter(d["zayif_eksen"] for d in dusmanlar)))
    return 0


if __name__ == "__main__":
    sys.exit(uret())
