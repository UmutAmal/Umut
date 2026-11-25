#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-bash ARENA ÜRETECİ — 8 bölge × 10 arena = 80.

═══════════════════════════════════════════════════════════════════════════
NEDEN KAP = BÖLGE (ve neden 80 arena tek dünyaya konmaz)
═══════════════════════════════════════════════════════════════════════════

`arena_yuva_check.gd` dünyanın yuva kapasitesini ölçtü: **72** (8×8 hücre +
8 çekirdek). Hedef 80 — sekiz fazla. Üstelik dünyada şu an 1076 prop ve
329 NPC var; 80 arenayı aynı anda inşa etmek performans açısından da yanlış.

Ve daha temel bir sınır var: **20 tema** mevcut, 10'u zaten arena. Aynı temayı
iki arenaya vermek, iki arenayı dünyada AYNI NOKTAYA koyar; görev yarıçapları
üst üste biner ve hangi arenada olduğun belirsizleşir.

Çözüm bibo-market'te kanıtlandı: içerik KAPLARA girer, aynı anda azı aktiftir.
Her bölge kendi dünyasını kurar; temalar bölgeler ARASINDA tekrar edebilir
çünkü aynı anda yalnız bir bölge inşa edilir. Bölge İÇİNDE tekrar YASAK.

═══════════════════════════════════════════════════════════════════════════
ÜRETEÇ NEYİ YAKALAR
═══════════════════════════════════════════════════════════════════════════

Elle 80 arena yazmak dört sessiz hataya davetiye çıkarır:
  · aynı temayı bir bölgede iki arenaya vermek (üst üste binen görev alanı)
  · var olmayan prop ailesine / NPC rolüne / tehlikeye işaret etmek
  · kimlik yinelemek (kampanya görevleri yanlış arenaya gider)
  · bir bölgeyi eksik doldurmak
Dördü de üretim anında hata verir.

BÖLGE 0 (mevcut 10 arena) DOKUNULMADAN KORUNUR — kayıt ve kampanya uyumu.
"""
import json, os, sys, collections

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "bibo-bash"))
DATA = os.path.join(KOK, "data", "content")

# `content_db.gd` PROP_ALIAS anahtarları — başka ad geçersizdir.
PROP_SETS = ["fruit_signs", "barrier_rows", "tray_lights", "spill_zone_crates",
             "mailbox_grid", "party_rig", "foam_mats", "dumpster_lane",
             "cabinet_wall", "cubicle_maze", "club_fronts"]
# `content_db.gd` NPC_ALIAS anahtarları.
NPC_ROLES = ["panicker", "guard", "runner", "hype", "shopkeep", "hurler"]
HAZARDS = ["blast_barrel", "spill_zone", "security_beam", "shockwave_pad",
           "alarm_pulse", "hype_speaker"]
# `world_composer.gd` OUTER_THEMES — dünyada inşa yuvası olan temalar.
THEMES = ["sweet_stand", "construction_yard", "pizza_stop", "book_nook",
          "plant_bazaar", "box_depot", "juice_annex", "game_alley",
          "office_floor", "food_court", "arcade_hall", "final_neon_block",
          "tiny_gym", "back_alley_block", "parking_lot", "rooftop_party",
          "apartment_lobby", "corner_market", "green_grove", "bus_stop"]

# ── SEKİZ BÖLGE — her biri kendi kimliğiyle ────────────────────────────────
# Renk ve müzik havası bölgeyi taşır: oyuncu yeni bölgeye geldiğini ZEMİNDEN
# ve SESTEN anlamalı, menüden değil.
BOLGELER = [
    ("blip_block",   "Blip Block",      "#FF6B57", "bouncy"),
    ("liman",        "Liman",           "#3E8FB0", "salty"),
    ("sanayi",       "Sanayi",          "#B07A3E", "clanky"),
    ("kampus",       "Kampüs",          "#6BA84E", "cheery"),
    ("sahil",        "Sahil",           "#E8C25A", "breezy"),
    ("eski_sehir",   "Eski Şehir",      "#A0603E", "dusty"),
    ("havalimani",   "Havalimanı",      "#7C8494", "sleek"),
    ("neon_merkez",  "Neon Merkez",     "#8E3A9E", "neon"),
]

# Bölge başına 10 arena adı. Tema ataması aşağıda kurallı yapılır.
ARENA_ADLARI = {
 1: ["Balıkçı Rıhtımı","Konteyner Sırası","Ağ Deposu","Vinç Altı","Feribot İskelesi",
     "Buz Fabrikası","Halat Atölyesi","Deniz Feneri Yolu","Kayık Tamiri","Liman Kantini"],
 2: ["Boya Hangarı","Pres Salonu","Vardiya Kantini","Hurda Avlusu","Kazan Dairesi",
     "Ambar Rampası","Elektrik Odası","Boru Koridoru","Yükleme Rampası","Bekçi Kulübesi"],
 3: ["Kütüphane Girişi","Amfi Merdiveni","Yemekhane","Spor Salonu","Laboratuvar Koridoru",
     "Öğrenci Kulübü","Bisiklet Parkı","Kampüs Bahçesi","Yurt Lobisi","Kafeterya Terası"],
 4: ["Şezlong Sırası","Dondurma Standı","İskele Ucu","Sörf Kulübesi","Kum Voleybolu",
     "Sahil Kafesi","Duş Sırası","Cankurtaran Kulesi","Palmiye Yolu","Gece Ateşi"],
 5: ["Kemeraltı","Bakırcılar","Han Avlusu","Tarihi Çeşme","Dar Sokak",
     "Sahaf Sırası","Kahvehane","Taş Merdiven","Eski Sur","Saat Kulesi"],
 6: ["Bagaj Bandı","Check-in Sırası","Duty Free","Bekleme Salonu","Körük Koridoru",
     "Pist Kenarı","Kule Altı","Kargo Ambarı","Otopark Katı","Transit Otel"],
 7: ["Neon Geçit","Kulüp Girişi","Çatı Barı","Işıklı Vitrin","Reklam Panosu",
     "Metro Çıkışı","Arcade Sokağı","Gece Pazarı","Köprü Altı","Final Sahnesi"],
}

MOODS = ["bouncy_bodega", "greasy_synth_shuffle", "muzak_tension_creep",
         "pumped_workout_beat", "engine_hum_chase", "chiptune_frenzy",
         "grimy_bass_prowl", "festival_drop_loop", "corporate_panic_jingle",
         "neon_boss_anthem"]


def uret():
    yol = os.path.join(DATA, "arenas.json")
    mevcut = json.load(open(yol, encoding="utf-8"))
    eski = mevcut if isinstance(mevcut, list) else mevcut.get("arenas", [])
    if not eski:
        print("HATA: mevcut arenas.json okunamadı ya da boş")
        return 1

    # ── ÜRETEÇ İDEMPOTENT OLMALI ──────────────────────────────────────────
    # İlk sürüm mevcut dosyanın TAMAMINI bölge 0 sayıyordu; ikinci koşuda
    # kendi ürettiği 80 arenayı okuyup "bölge 0'da 80 arena var" diye
    # düştü. Bir üreteç her koşuda aynı sonucu vermeli, yoksa yeniden
    # üretmek imkânsızlaşır ve dosya elle onarılmak zorunda kalır.
    # Zaten `bolge` alanı olan satırlarda o alana güvenilir.
    cikti = []
    for a in eski:
        a = dict(a)
        if int(a.get("bolge", 0)) != 0:
            continue                 # önceki koşunun ürettiği bölge — atılır
        a["bolge"] = 0
        cikti.append(a)
    korunan = len(cikti)
    if korunan != 10:
        print("HATA: bölge 0'da %d arena var, 10 bekleniyordu" % korunan)
        return 1

    hatalar = []
    for bi in range(1, 8):
        adlar = ARENA_ADLARI[bi]
        if len(adlar) != 10:
            hatalar.append("bölge %d: %d ad — 10 olmalı" % (bi, len(adlar)))
            continue
        bid, bad, brenk, _bmood = BOLGELER[bi]
        for ai, ad in enumerate(adlar):
            # TEMA: bölge içinde ASLA tekrar etmesin diye kaydırmalı dağıtım.
            # Bölgeler arası tekrar serbest — aynı anda tek bölge inşa edilir.
            tema = THEMES[(bi * 3 + ai) % len(THEMES)]
            cikti.append({
                "id": "%s_%d" % (bid, ai),
                "bolge": bi,
                "name": ad,
                "accent_hex": brenk,
                "size": [24, 24],
                "theme": tema,
                "prop_mix": [
                    {"family": PROP_SETS[(bi + ai) % len(PROP_SETS)], "count": 8 + (ai % 5)},
                    {"family": PROP_SETS[(bi + ai + 4) % len(PROP_SETS)], "count": 4 + (ai % 3)},
                ],
                "hazard": HAZARDS[(bi + ai) % len(HAZARDS)],
                "npc_mix": [
                    {"archetype": NPC_ROLES[(ai) % len(NPC_ROLES)], "count": 3 + (ai % 4)},
                    {"archetype": NPC_ROLES[(ai + 2) % len(NPC_ROLES)], "count": 2 + (ai % 3)},
                ],
                "music_mood": MOODS[ai % len(MOODS)],
            })

    # ── DÖRT SESSİZ HATA DENETİMİ ──────────────────────────────────────────
    idler = [a["id"] for a in cikti]
    for i in set(idler):
        if idler.count(i) > 1:
            hatalar.append("kimlik yineleniyor: %s" % i)

    bolge_say = collections.Counter(a["bolge"] for a in cikti)
    for bi in range(8):
        if bolge_say[bi] != 10:
            hatalar.append("bölge %d: %d arena — 10 olmalı" % (bi, bolge_say[bi]))

    # BÖLGE İÇİNDE TEMA TEKRARI YASAK — iki arena aynı dünya noktasına düşer.
    for bi in range(8):
        t = [a["theme"] for a in cikti if a["bolge"] == bi]
        for x in set(t):
            if t.count(x) > 1:
                hatalar.append("bölge %d içinde '%s' teması %d kez — arenalar üst üste biner"
                               % (bi, x, t.count(x)))

    for a in cikti:
        if a["theme"] not in THEMES:
            hatalar.append("%s: dünyada yuvası olmayan tema '%s'" % (a["id"], a["theme"]))
        if a.get("hazard") and a["hazard"] not in HAZARDS:
            hatalar.append("%s: tanımsız tehlike '%s'" % (a["id"], a["hazard"]))
        for pm in a.get("prop_mix", []):
            if pm["family"] not in PROP_SETS:
                hatalar.append("%s: tanımsız prop ailesi '%s'" % (a["id"], pm["family"]))
        for nm in a.get("npc_mix", []):
            if nm["archetype"] not in NPC_ROLES + ["boss"]:
                hatalar.append("%s: tanımsız NPC rolü '%s'" % (a["id"], nm["archetype"]))

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    # ── BİÇİM: {"arenas": [...]} ──────────────────────────────────────────
    # `content_db.gd:56` şöyle okuyor:
    #     arenas = _json("arenas.json").get("arenas", [])
    # Düz liste yazmak sessizce BOŞ arena listesi üretir: oyun açılır, görev
    # yoktur, `mission= target=0` olur. İlk denemede tam bu oldu.
    json.dump({"arenas": cikti}, open(yol, "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)

    byol = os.path.join(DATA, "bolgeler.json")
    json.dump([{"id": b[0], "ad": b[1], "sira": i, "renk": b[2], "ton": b[3],
                "arenalar": [a["id"] for a in cikti if a["bolge"] == i]}
               for i, b in enumerate(BOLGELER)],
              open(byol, "w", encoding="utf-8"), ensure_ascii=False, indent=1)

    print("[arena] %d arena · %d bölge · korunan(bölge 0): %d · yeni: %d"
          % (len(cikti), len(BOLGELER), korunan, len(cikti) - korunan))
    print("[arena] bölge içi tema tekrarı: yok · tüm referanslar geçerli")
    return 0


if __name__ == "__main__":
    sys.exit(uret())
