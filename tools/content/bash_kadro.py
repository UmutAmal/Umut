#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-bash KADRO ÜRETECİ — 48 NPC arketipi · 48 patron.

═══════════════════════════════════════════════════════════════════════════
ÖNCE BULUNAN KUSUR — 80 ARENANIN 74'ÜNDE AYNI PATRON
═══════════════════════════════════════════════════════════════════════════

`main.gd:922-927` patronu arena eşleşmesiyle seçiyor; eşleşme yoksa
**`bosses.keys()[0]`'a düşüyor**. Ölçüldü: altı patronun ikisi (`polish_pete`,
`director_maxwell`) hiç var olmayan arenalara bağlıydı (`gallery_arcade`,
`night_ink_plaza`) — bunlar arena listesinde HİÇ bulunmuyor.

Sonuç: 80 arenanın 74'ü yedek yola düşüyor ve **hep aynı patronu** çıkarıyor.
İçerik sayacı "6 patron" der, oyuncu pratikte 1 patron görür. Bu, bu depoda
defalarca yakalanan kusurun aynısı.

═══════════════════════════════════════════════════════════════════════════
KAPALI FİİL KÜMESİ — 4 PATRON DESENİ, 6 NPC DAVRANIŞI
═══════════════════════════════════════════════════════════════════════════

Kod dört patron deseni tanıyor (`boss_actor.gd`): slam · sweep · charge · spin.
Ve altı NPC davranışı (`npc_actor.gd`): idle_flee · ranged_throw ·
patrol_chase · zone_defender · flying_orbit_buff · cleanup_racer.

48 kod dalı test edilemez; 48 JSON satırı sayılabilir. Bu yüzden:
    48 patron = 8 bölge × 6 patron  (4 deseni dönerek)
    48 NPC    = 8 bölge × 6 davranış (her davranış her bölgede bir kez)

Her bölge kendi kadrosunu alır ve o kadro **o bölgenin arenalarına** bağlanır.

═══════════════════════════════════════════════════════════════════════════
GÖRÜNÜR AYRIM — RENK TEK BAŞINA YETMEZ
═══════════════════════════════════════════════════════════════════════════

`varyant.gd` eşiği: 0,04 ton = 14,4°. Bölge içinde 6 NPC var, yani 60° aralık
— rahat. Ama 48'i tek çemberde dağıtmak 7,5° verirdi ve ayırt edilemezdi.
Bölge kabı bu sorunu da çözüyor: aynı anda yalnız bir bölgenin kadrosu sahnede.
Ayrıca `rig` (robot · balon · şişme · kukla) ikinci algı ekseni olarak duruyor.
"""
import json, os, sys, collections

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "bibo-bash"))
DATA = os.path.join(KOK, "data", "content")

# `npc_actor.gd`'nin tanıdığı davranışlar — kapalı küme.
DAVRANIS = ["idle_flee", "ranged_throw", "patrol_chase",
            "zone_defender", "flying_orbit_buff", "cleanup_racer"]
# `hedef_rig.gd`'nin ürettiği cansız hedefler. İnsan YOK — mağaza güvenliği.
RIG = {"idle_flee": "balon", "ranged_throw": "robot", "patrol_chase": "robot",
       "zone_defender": "sisme", "flying_orbit_buff": "robot",
       "cleanup_racer": "kukla"}
# `boss_actor.gd`'nin tanıdığı desenler — kapalı küme.
DESEN = ["slam", "sweep", "charge", "spin"]

BOLGE_AD = ["Blip Block", "Liman", "Sanayi", "Kampüs",
            "Sahil", "Eski Şehir", "Havalimanı", "Neon Merkez"]

# Bölge başına 6 NPC adı — davranış sırasıyla eşleşir.
NPC_AD = [
 ["Balon Yaya","Çöp Atan","Düzen Botu","Tezgâhtar","Kamera Dronu","Süpürge Botu"],
 ["Şamandıra","Ağ Atan","Rıhtım Botu","Balıkçı","Fener Dronu","Güverte Botu"],
 ["Hava Yastığı","Cıvata Atan","Vardiya Botu","Ustabaşı","Kule Dronu","Pres Botu"],
 ["Balon Öğrenci","Kitap Atan","Kampüs Botu","Kantinci","Anons Dronu","Temizlik Botu"],
 ["Can Simidi","Kum Atan","Sahil Botu","Şezlongcu","Gözcü Dronu","Tarak Botu"],
 ["Balon Satıcı","Taş Atan","Bekçi Botu","Esnaf","Çan Dronu","Arnavut Botu"],
 ["Bagaj Balonu","Etiket Atan","Kontrol Botu","Görevli","Anons Dronu","Bant Botu"],
 ["Neon Balon","Işık Atan","Güvenlik Botu","Kapıcı","Reklam Dronu","Cila Botu"],
]

# Bölge başına 6 patron adı.
PATRON_AD = [
 ["Amir Sib","Koca Paspas","Faraş Dan","Vak-O-Matik","Cilacı Pete","Yönetmen Maxwell"],
 ["Liman Reisi","Vinç Ustası","Ağ Kralı","Çıpa Botu","Fener Bekçisi","Kaptan Pas"],
 ["Vardiya Amiri","Pres Devi","Kaynakçı","Bant Şefi","Kazan Botu","Fabrika Müdürü"],
 ["Rektör Yardımcısı","Kütüphaneci","Beden Hocası","Kantin Şefi","Laborant","Dekan"],
 ["Cankurtaran","Kum Devi","Sörf Kralı","Şemsiyeci","Dalgıç Botu","Sahil Şefi"],
 ["Çarşı Ağası","Bakırcı Usta","Hancı","Saatçi","Sahaf","Muhtar"],
 ["Bagaj Şefi","Kontrol Amiri","Kule Sesi","Güvenlik Botu","Kargo Devi","Terminal Müdürü"],
 ["Kulüp Fedaisi","Neon Devi","DJ Botu","Işıkçı","Pano Devi","Gece Müdürü"],
]


def uret():
    hatalar = []
    arenalar = json.load(open(os.path.join(DATA, "arenas.json"), encoding="utf-8"))["arenas"]
    bolge_arena = collections.defaultdict(list)
    for a in arenalar:
        bolge_arena[int(a.get("bolge", 0))].append(a["id"])
    if len(bolge_arena) != 8:
        hatalar.append("bölge sayısı %d — 8 olmalı" % len(bolge_arena))

    # ── NPC ARKETİPLERİ ────────────────────────────────────────────────────
    npcler = []
    for bi in range(8):
        for di, dav in enumerate(DAVRANIS):
            # Bölge içinde 6 ton, 60° aralık — eşiğin (14,4°) çok üstünde.
            h = di / 6.0
            import colorsys
            r, g, b = colorsys.hsv_to_rgb(h, 0.62, 0.86)
            npcler.append({
                "id": "npc_b%d_%s" % (bi, dav),
                "name": NPC_AD[bi][di],
                "bolge": bi,
                "behavior": dav,
                "rig": RIG[dav],
                "move_speed": [4.5, 3.0, 3.6, 2.4, 5.2, 6.0][di] * (1.0 + bi * 0.03),
                "health": [1, 2, 3, 2, 1, 2][di] + bi // 3,
                "knockback_resist": [1.0, 0.85, 0.6, 0.7, 1.2, 0.9][di],
                "hype_value": [20, 30, 50, 40, 15, 45][di] + bi * 4,
                "tint_hex": "#%02X%02X%02X" % (int(r*255), int(g*255), int(b*255)),
                "ton_indeks": di, "ton_toplam": 6,
                "role": "%s bölgesinin %s davranışlı hedefi. Cansız: %s."
                        % (BOLGE_AD[bi], dav, RIG[dav]),
            })

    # ── PATRONLAR ──────────────────────────────────────────────────────────
    patronlar = []
    for bi in range(8):
        arenas = bolge_arena[bi]
        if len(arenas) < 6:
            hatalar.append("bölge %d'de %d arena — 6 patron bağlanamaz" % (bi, len(arenas)))
            continue
        for pi in range(6):
            desen = DESEN[pi % len(DESEN)]
            patronlar.append({
                "id": "boss_b%d_%d" % (bi, pi),
                "name": PATRON_AD[bi][pi],
                "bolge": bi,
                "health": 40 + pi * 8 + bi * 6,
                "pattern": desen,
                "attack_pattern": {
                    "slam":   "1,2 sn telegraf, sonra yere vurur — uzaklaş.",
                    "sweep":  "Geniş yay çizerek süpürür — yana kaç.",
                    "charge": "Hedefe doğru hızlanır — son anda çekil.",
                    "spin":   "Yerinde döner, yakındaki her şeyi savurur — mesafe koru.",
                }[desen],
                "enrage_at_pct": 30,
                # ★ HER PATRON GERÇEK BİR ARENAYA BAĞLI — yedek yola düşmez.
                "arena_affinity": arenas[pi],
                "reward_style_points": 300 + pi * 120 + bi * 200,
                "tint_hex": ["#C0392E", "#B07A3E", "#3E8FB0", "#6BA84E",
                             "#8E3A9E", "#7C8494"][pi],
            })

    # ── DENETİM ────────────────────────────────────────────────────────────
    arena_id = set(a["id"] for a in arenalar)
    for p in patronlar:
        if p["arena_affinity"] not in arena_id:
            hatalar.append("%s var olmayan arenaya bağlı: %s" % (p["id"], p["arena_affinity"]))
        if p["pattern"] not in DESEN:
            hatalar.append("%s tanımsız desen: %s" % (p["id"], p["pattern"]))
    # AYNI ARENAYA İKİ PATRON OLMAZ — biri hiç seçilmez.
    aff = [p["arena_affinity"] for p in patronlar]
    for x in set(aff):
        if aff.count(x) > 1:
            hatalar.append("'%s' arenasına %d patron bağlı — biri hiç seçilmez" % (x, aff.count(x)))
    for n in npcler:
        if n["behavior"] not in DAVRANIS:
            hatalar.append("%s tanımsız davranış" % n["id"])
        if n["rig"] not in ("robot", "balon", "sisme", "kukla"):
            hatalar.append("%s izinsiz rig: %s" % (n["id"], n["rig"]))
    for lst, ad in ((npcler, "NPC"), (patronlar, "patron")):
        ids = [x["id"] for x in lst]
        if len(ids) != len(set(ids)):
            hatalar.append("%s kimliği yineleniyor" % ad)
        if len(lst) != 48:
            hatalar.append("%s sayısı %d — 48 olmalı" % (ad, len(lst)))

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    json.dump({"archetypes": npcler}, open(os.path.join(DATA, "npc_archetypes.json"), "w",
              encoding="utf-8"), ensure_ascii=False, indent=1)
    json.dump({"bosses": patronlar}, open(os.path.join(DATA, "bosses.json"), "w",
              encoding="utf-8"), ensure_ascii=False, indent=1)
    print("[kadro] %d NPC (8 bölge × %d davranış) · %d patron (8 bölge × 6)"
          % (len(npcler), len(DAVRANIS), len(patronlar)))
    print("[kadro] her patron GERÇEK bir arenaya bağlı · aynı arenaya iki patron yok")
    print("[kadro] rig dağılımı: %s"
          % dict(collections.Counter(n["rig"] for n in npcler)))
    return 0


if __name__ == "__main__":
    sys.exit(uret())
