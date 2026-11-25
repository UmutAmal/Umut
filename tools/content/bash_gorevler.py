#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-bash KAMPANYA GÖREV ÜRETECİ — 80 arena × 20 görev.

═══════════════════════════════════════════════════════════════════════════
NEDEN GEREKLİ — 70 ARENA ULAŞILAMIYORDU
═══════════════════════════════════════════════════════════════════════════

Arena sayısı 10'dan 80'e çıkarıldı ama kampanya hâlâ yalnız 10 arenaya görev
dağıtıyordu. `arena_yuva_check.gd` ölçtü:

    70/80 arena ULAŞILAMAZ — hiç görevi yok

İçerik sayacı "arena 80/80 %100" diyordu, oyuncu **10 arena** görüyordu.
Bu, bu depoda daha önce hikâyede yakalanan kusurun aynısı: 160 bölüm
yazılmış ama takvim yüzünden 98'i oyuncuya hiç ulaşmıyordu. Sayı hedefi
tutar, iş tutmaz.

═══════════════════════════════════════════════════════════════════════════
ÜRETİM DOLGU DEĞİL — YAPI MEVCUT EĞRİDEN ÖĞRENİLDİ
═══════════════════════════════════════════════════════════════════════════

Elle yazılmış 20 görevlik referans arena çözümlendi ve şu yapı çıkarıldı:

  · TÜR SIRASI sabit bir ritim izliyor: yıkım ile açılır, combo/brawl ile
    çeşitlenir, her 5 görevde bir BOSS gelir, arada survive/escape nefes
    aldırır. Rastgele sıralamak bu ritmi yok ederdi.
  · HEDEF EĞRİSİ artıyor ama düz değil: survive/escape görevlerinde hedef
    1'e düşüyor (onlar "dayan" görevi, sayı görevi değil).
  · MADALYA bronz = hedef, gümüş ≈ ×1.4, altın ≈ ×1.8. Boss görevlerinde
    üçü de eşit (bitirdin ya da bitirmedin).
  · SÜRE tür başına farklı ve görev ilerledikçe hafif kısalıyor.

Bölge ilerledikçe zorluk artar: bölge çarpanı hedefleri ve NPC yoğunluğunu
yükseltir. Böylece 8. bölge 1. bölgenin kopyası olmaz.
"""
import json, os, sys, collections

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "bibo-bash"))
DATA = os.path.join(KOK, "data", "content")

# Referans arenadan çıkarılan tür ritmi — 20 görevlik bir bölüm.
RITIM = ["destruction", "destruction", "combo", "brawl", "escape", "survive",
         "destruction", "combo", "brawl", "boss",
         "destruction", "escape", "combo", "brawl", "boss",
         "survive", "destruction", "combo", "brawl", "boss"]

# Tür başına taban hedef ve süre. survive/escape sayı görevi değildir.
TUR = {
    "destruction": {"hedef": 8,  "sure": 120, "artis": 1.6},
    "combo":       {"hedef": 8,  "sure": 90,  "artis": 1.4},
    "brawl":       {"hedef": 10, "sure": 100, "artis": 1.5},
    "boss":        {"hedef": 12, "sure": 160, "artis": 1.3},
    "escape":      {"hedef": 15, "sure": 95,  "artis": 1.5},
    "survive":     {"hedef": 1,  "sure": 45,  "artis": 1.0},
}

# Bölge kimliğine göre brifing sözcükleri — görev metni arenanın YERİNE
# değinmezse kampanya jenerik hisseder.
BOLGE_SOZ = {
    0: ("meydanda", "kasaları"),
    1: ("rıhtımda", "sandıkları"),
    2: ("fabrikada", "varilleri"),
    3: ("kampüste", "masaları"),
    4: ("sahilde", "şezlongları"),
    5: ("dar sokakta", "tezgâhları"),
    6: ("terminalde", "bagajları"),
    7: ("neon caddede", "panoları"),
}

BASLIK = {
    "destruction": ["DAĞIT", "PARÇALA", "TOZ DUMAN", "YIKIM GÜNÜ", "KIRIK CAM"],
    "combo":       ["ZİNCİR", "ARA VERME", "AKIŞTA KAL", "TEK NEFES"],
    "brawl":       ["TEMİZLİK", "KARŞILAŞMA", "SIRA SENDE", "MEYDAN OKUMA"],
    "boss":        ["ŞEFİN SINAVI", "AĞIR TOP", "SON SÖZ"],
    "escape":      ["KAÇ", "ÇIKIŞ NEREDE"],
    "survive":     ["DAYAN", "SIKIŞTIN"],
}


def uret():
    ayol = os.path.join(DATA, "arenas.json")
    arenalar = json.load(open(ayol, encoding="utf-8"))["arenas"]
    kyol = os.path.join(DATA, "campaign_missions.json")
    mevcut = json.load(open(kyol, encoding="utf-8"))
    eski = mevcut.get("arenas", {})

    hatalar = []
    cikti = {}
    korunan = 0
    for a in arenalar:
        aid = a["id"]
        bolge = int(a.get("bolge", 0))
        # ── BÖLGE 0 ELLE YAZILMIŞ, DOKUNULMAZ ─────────────────────────────
        # O 200 görevin metinleri elle yazıldı ve kampanyanın sesini kuran
        # asıl metin odur. Üretilmiş metinle değiştirmek kaliteyi düşürürdü.
        if aid in eski and bolge == 0:
            cikti[aid] = eski[aid]
            korunan += 1
            continue

        yer, nesne = BOLGE_SOZ.get(bolge, BOLGE_SOZ[0])
        # Bölge çarpanı: 1. bölge 1.00, 8. bölge 1.70. Zorluk kademeli artar.
        bcarpan = 1.0 + bolge * 0.10
        gorevler = []
        for i, tur in enumerate(RITIM):
            t = TUR[tur]
            # Bölüm içi artış: 20 görev boyunca taban hedefin `artis` katına.
            ic = 1.0 + (t["artis"] - 1.0) * (i / float(len(RITIM) - 1))
            hedef = max(1, int(round(t["hedef"] * ic * bcarpan)))
            if tur == "survive":
                hedef = 1              # "dayan" görevinde sayı yoktur
            sure = int(round(t["sure"] * (1.0 - 0.12 * (i / float(len(RITIM) - 1)))))
            baslik = BASLIK[tur][i % len(BASLIK[tur])]
            if tur == "boss":
                madalya = (hedef, hedef, hedef)     # bitirdin ya da bitirmedin
            else:
                madalya = (hedef, int(round(hedef * 1.4)), int(round(hedef * 1.8)))
            brief = {
                "destruction": "%s %s paramparça et — kamera sende!" % (yer.capitalize(), nesne),
                "combo":       "Zinciri kırma. %s akışta kal." % yer.capitalize(),
                "brawl":       "%s bütün Tidy Bot'ları devir." % yer.capitalize(),
                "boss":        "Ağır bir Foreman Bot %s seni bekliyor." % yer,
                "escape":      "Ortalığı karıştır, sonra %s çıkışa koş." % yer,
                "survive":     "Daralan alanda %s ayakta kal." % yer,
            }[tur]
            gorevler.append({
                "index": i + 1,
                "name": baslik,
                "brief": brief,
                "mission_type": tur,
                "target": hedef,
                "time_limit_sec": sure,
                "npc_density": min(3 + bolge // 2 + i // 7, 8),
                "hazard_on": i >= 5,
                "medal_bronze": madalya[0],
                "medal_silver": madalya[1],
                "medal_gold": madalya[2],
            })
        cikti[aid] = gorevler

    # ── DENETİM ────────────────────────────────────────────────────────────
    arena_idler = set(a["id"] for a in arenalar)
    for aid in cikti:
        if aid not in arena_idler:
            hatalar.append("var olmayan arenaya görev: %s" % aid)
    for a in arenalar:
        if a["id"] not in cikti:
            hatalar.append("arena görevsiz kaldı: %s" % a["id"])
    for aid, gl in cikti.items():
        if len(gl) != 20:
            hatalar.append("%s: %d görev — 20 olmalı" % (aid, len(gl)))
        for m in gl:
            if int(m["target"]) < 1:
                hatalar.append("%s #%d: hedef %d" % (aid, m["index"], m["target"]))
            if int(m["medal_bronze"]) > int(m["medal_gold"]):
                hatalar.append("%s #%d: bronz altından büyük" % (aid, m["index"]))
            if int(m["time_limit_sec"]) < 20:
                hatalar.append("%s #%d: süre %d sn — çok kısa" % (aid, m["index"], m["time_limit_sec"]))

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    mevcut["arenas"] = cikti
    json.dump(mevcut, open(kyol, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    toplam = sum(len(v) for v in cikti.values())
    turler = collections.Counter(m["mission_type"] for v in cikti.values() for m in v)
    print("[gorev] %d arena · %d görev · korunan(elle yazılmış): %d arena"
          % (len(cikti), toplam, korunan))
    print("[gorev] tür dağılımı: %s" % dict(turler))
    return 0


if __name__ == "__main__":
    sys.exit(uret())
