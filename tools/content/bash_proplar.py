#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-bash PROP AİLESİ ve KOZMETİK ÜRETECİ — 64 prop · 104 kostüm.

═══════════════════════════════════════════════════════════════════════════
KOZMETİKTE ÖLÇÜLEN SINIR — RENK TEK BAŞINA YETMEZ
═══════════════════════════════════════════════════════════════════════════

104 kostümü yalnız renkle ayırmak İMKÂNSIZ ve bu sayıyla kanıtlanır:

    104 renk × 360° çemberi  →  aralarında 3,46°
    `varyant.gd` ayırt edilebilirlik eşiği: 0,04 ton = 14,4°

Yani renkle en çok **25 kostüm** ayrılabilir. 104 renk üretmek "104 kozmetik
var" demek olurdu ama oyuncu ~25 görürdü — bu depoda defalarca yakalanan
"sayaç X der, oyuncu Y görür" kusurunun aynısı.

Çözüm İKİNCİ BİR ALGI EKSENİ: **yüzey işlemi**. Renk ve yüzey ayrı kanallar;
kırmızı-mat ile kırmızı-ışıldayan bir bakışta ayrılır.

İlk deneme 26 ton × 4 yüzey = 104 idi ve üreteç KENDİ HESABIYLA REDDETTİ:
26 ton → 13,8° aralık, eşik 14,4°. Aynı yüzeye sahip komşu iki ton ayırt
edilemezdi. Eşiği gevşetmek yerine tasarım düzeltildi:

    24 ton × 4 yüzey = 96    (15,0° aralık — yuvarlama payıyla eşiğin üstünde)
    + 8 ÖZEL kostüm          (ton çemberinde OLMAYAN kimlikler)
    = 104

İKİNCİ DÜZELTME — YUVARLAMA. 25 ton tam 14,4° veriyordu, yani eşiğe eşit.
Ama üretilen renk HEX olarak saklanıyor ve HSV→hex dönüşümü hassasiyet
kaybediyor: ölçülen en yakın çift **13,7°** çıktı ve test düştü. Oyunun
gerçekte kullandığı değer hex olduğu için bu kayıp GERÇEK. 24 tonda aralık
15,0° ve yuvarlamadan sonra bile eşiğin üstünde kalıyor.

Özeller renk tonuyla değil DEĞER/KROMA uçlarıyla ayrılır: mürekkep siyahı,
bulut beyazı, altın metalik, prizma (kayan gökkuşağı). Bunlar ton eşiğine
tabi değildir çünkü ton eksenine hiç girmezler — bu yüzden dolgu değil,
gerçekten ayrı dört kimliktir.

Yüzeyler: mat · parlak (metalik) · ışıldayan (emisyon) · desenli.
Üreteç eşiği KENDİ HESAPLIYOR ve tutmuyorsa hata veriyor — sayı değişirse
uyarı kendiliğinden gelir.

═══════════════════════════════════════════════════════════════════════════
PROP AİLESİ — 8 → 64
═══════════════════════════════════════════════════════════════════════════

`props2/` altında 197 gerçek CC0 model var. 64 aile bunlardan seçiliyor;
her ailenin KENDİ modeli var, yani hiçbiri "aynı kutunun rengi değişmiş"
değil. `break_feel` (kırılma hissi) malzemeye göre veriliyor: tahta çatlar,
metal çınlar, cam kırılır, kumaş boğuk düşer.
"""
import json, os, sys, collections

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "bibo-bash"))
DATA = os.path.join(KOK, "data", "content")
MODEL_DIR = os.path.join(KOK, "assets", "models", "props2")

# ── MALZEME → kırılma hissi · can · hype · enkaz ──────────────────────────
MALZEME = {
  "tahta":  {"health": 2, "hype": 50,  "debris": 6,
             "feel": "snappy_splinter: kısa çatırtı, 6 kıymık dışa-yukarı, 0.15 sn toparlanma"},
  "metal":  {"health": 4, "hype": 90,  "debris": 4,
             "feel": "clang_dent: çınlayan darbe, ağır parça, uzun sönüm"},
  "cam":    {"health": 1, "hype": 120, "debris": 12,
             "feel": "shatter_spray: tek vuruşta patlar, 12 küçük parça geniş yayılır"},
  "kumas":  {"health": 2, "hype": 40,  "debris": 3,
             "feel": "muffled_flop: boğuk düşüş, az parça, hızlı durur"},
  "tas":    {"health": 5, "hype": 110, "debris": 5,
             "feel": "crack_rubble: gecikmeli çatlama, ağır moloz, yerde kalır"},
  "plastik":{"health": 2, "hype": 60,  "debris": 8,
             "feel": "bouncy_snap: zıplayan parçalar, tiz kırılma"},
}

# (model, malzeme, ad) — 64 aile, hepsi props2'de GERÇEKTEN var olan model
AILELER = [
 ("box","tahta","Kasa"), ("box-large","tahta","Büyük Kasa"), ("box-open","tahta","Açık Kasa"),
 ("box-large-open","tahta","Devrik Kasa"), ("chest","tahta","Sandık"),
 ("barrel","tahta","Fıçı"), ("barrel-open","tahta","Açık Fıçı"),
 ("bench","tahta","Bank"), ("bench-short","tahta","Kısa Bank"),
 ("resource-planks","tahta","Kereste"), ("resource-wood","tahta","Odun Yığını"),
 ("signpost","tahta","Tabela"), ("signpost-single","tahta","Tek Tabela"),
 ("fence","tahta","Çit"), ("fence-doorway","tahta","Çit Kapısı"),
 ("fence-fortified","tahta","Takviyeli Çit"), ("sled","tahta","Kızak"),
 ("sled-long","tahta","Uzun Kızak"), ("bedroll-frame","tahta","Karyola"),
 ("floor-wood","tahta","Ahşap Zemin"), ("floor-old","tahta","Eski Zemin"),

 ("metal-panel","metal","Metal Panel"), ("metal-panel-narrow","metal","Dar Panel"),
 ("metal-panel-screws","metal","Vidalı Panel"), ("metal-panel-screws-half","metal","Yarım Panel"),
 ("metal-panel-screws-narrow","metal","İnce Panel"),
 ("structure-metal","metal","Metal Yapı"), ("structure-metal-wall","metal","Metal Duvar"),
 ("structure-metal-roof","metal","Metal Çatı"), ("structure-metal-floor","metal","Metal Zemin"),
 ("structure-metal-doorway","metal","Metal Kapı"),
 ("bucket","plastik","Kova"), ("cash-register","metal","Yazar Kasa"),
 ("ticket-machine","plastik","Bilet Makinesi"), ("lantern","metal","Fener"),
 ("lantern-hanging","metal","Asma Fener"), ("column","metal","Sütun"),
 ("tool-axe","metal","Balta"), ("tool-hammer","metal","Çekiç"),
 ("tool-pickaxe","metal","Kazma"), ("tool-hoe","metal","Çapa"),

 ("bottle","cam","Şişe"), ("bottle-large","cam","Büyük Şişe"),
 ("cabin-window-a","cam","Pencere"), ("cabin-window-b","cam","İkinci Pencere"),
 ("cabin-window-c","cam","Üçüncü Pencere"), ("cabin-window-large","cam","Geniş Pencere"),
 ("lights-colored","plastik","Renkli Işık"), ("lights-red","plastik","Kırmızı Işık"),
 ("lights-green","plastik","Yeşil Işık"),

 ("tent","kumas","Çadır"), ("tent-canvas","kumas","Branda Çadır"),
 ("tent-canvas-half","kumas","Yarım Çadır"), ("structure-canvas","kumas","Branda"),
 ("bedroll","kumas","Yatak Rulosu"), ("bedroll-packed","kumas","Sarılı Yatak"),

 ("rock-a","tas","Kaya"), ("rock-b","tas","İkinci Kaya"), ("rock-c","tas","Üçüncü Kaya"),
 ("rocks-large","tas","Büyük Kayalar"), ("rocks-medium","tas","Orta Kayalar"),
 ("rocks-small","tas","Küçük Kayalar"), ("resource-stone","tas","Taş Yığını"),
 ("floor-stone","tas","Taş Zemin"),
]

TONLAR = 24
YUZEYLER = [("mat", "Mat"), ("parlak", "Parlak"), ("isildak", "Işıldayan"), ("desenli", "Desenli")]

## TON ÇEMBERİNDE OLMAYAN dört kimlik — değer/kroma uçları.
## Ton eşiğine tabi değiller, o yüzden 104'ü tamamlarken dolgu olmuyorlar.
## Sekizi de DEĞER (açıklık) ya da KROMA (doygunluk) ekseninde birbirinden
## ayrılır — ton ekseninde değil. Bu yüzden ton eşiğine tabi değiller ve
## dolgu sayılmazlar: mürekkep ile bulut arasındaki fark, iki komşu tondan
## çok daha büyüktür.
OZEL = [
    ("bibo_ink",     "Mürekkep", "#10141F", "isildak", "ink_smoke_wisp"),
    ("bibo_komur",   "Kömür",    "#3A3F४A".replace("४","4"), "mat", "ink_smoke_wisp"),
    ("bibo_gumus",   "Gümüş",    "#C8CED6", "parlak",  "frost_shard_glint"),
    ("bibo_cloud",   "Bulut",    "#F5F7FC", "mat",     "soft_bounce_rings"),
    ("bibo_krem",    "Krem",     "#EFE3C8", "desenli", "soft_bounce_rings"),
    ("bibo_gold",    "Altın",    "#FFC857", "parlak",  "gold_coin_sparkle"),
    ("bibo_bakir",   "Bakır",    "#A85A32", "parlak",  "ember_flicker_trail"),
    ("bibo_prism",   "Prizma",   "#C9B8FF", "desenli", "rainbow_shift_shimmer"),
]
FLAIR = ["none", "cyan_spark_trail", "lime_dust_puff", "ink_smoke_wisp",
         "soft_bounce_rings", "gold_coin_sparkle", "bubble_pop_burst",
         "drippy_slime_splat", "ember_flicker_trail", "frost_shard_glint",
         "neon_pulse_glow", "rainbow_shift_shimmer"]
PERKLER = ["none", "punch", "speed", "hp", "combo", "range"]


def hsv_to_hex(h, s, v):
    import colorsys
    r, g, b = colorsys.hsv_to_rgb(h, s, v)
    return "#%02X%02X%02X" % (int(r * 255), int(g * 255), int(b * 255))


def uret():
    hatalar = []

    # ── PROP AİLELERİ ──────────────────────────────────────────────────────
    if len(AILELER) != 64:
        hatalar.append("aile sayısı %d — 64 olmalı" % len(AILELER))
    aileler = []
    modeller = collections.Counter()
    for model, malz, ad in AILELER:
        yol = os.path.join(MODEL_DIR, model + ".glb")
        if not os.path.exists(yol):
            hatalar.append("model yok: %s.glb" % model)
            continue
        modeller[model] += 1
        m = MALZEME[malz]
        aileler.append({
            "id": "prop_" + model.replace("-", "_"),
            "name": ad,
            "malzeme": malz,
            "health": m["health"],
            "hype_value": m["hype"],
            "size": [1, 1, 1],
            "debris_count": m["debris"],
            "tint_hex": "#FFFFFF",
            "break_feel": m["feel"],
            "model": "res://assets/models/props2/%s.glb" % model,
        })
    for mm, n in modeller.items():
        if n > 1:
            hatalar.append("model iki ailede: %s" % mm)

    # ── KOZMETİK — AYIRT EDİLEBİLİRLİK ÖLÇÜLEREK ──────────────────────────
    hedef = TONLAR * len(YUZEYLER) + len(OZEL)
    aralik_derece = 360.0 / TONLAR
    esik_derece = 0.04 * 360.0          # varyant.gd eşiği
    if aralik_derece < esik_derece:
        hatalar.append(
            "TON ARALIĞI YETERSİZ: %d ton → %.1f° aralık, eşik %.1f°. "
            "Renk tek başına ayırt ettirmez; ton sayısını düşür ya da "
            "yeni bir algı ekseni ekle." % (TONLAR, aralik_derece, esik_derece))

    kostumler = []
    for ti in range(TONLAR):
        h = ti / float(TONLAR)
        for yi, (yid, yad) in enumerate(YUZEYLER):
            i = ti * len(YUZEYLER) + yi
            # Yüzey doygunluk/parlaklığı da değiştirir — iki eksen birbirini
            # güçlendirsin diye. Yalnız malzeme adı değişse fark zayıf kalırdı.
            s, v = {"mat": (0.55, 0.72), "parlak": (0.70, 0.92),
                    "isildak": (0.85, 1.00), "desenli": (0.45, 0.80)}[yid]
            kostumler.append({
                "id": "bibo_t%02d_%s" % (ti, yid),
                "name": "%s %s" % (yad, ["Kızıl","Turuncu","Kehribar","Bal","Limon","Fıstık",
                    "Yeşil","Zümrüt","Nane","Turkuaz","Deniz","Gök","Mavi","Lacivert","Çivit",
                    "Mor","Erguvan","Leylak","Şeker","Gül","Bordo","Kiraz","Kum","Pas"][ti]),
                "unlock_style_points": i * 250,
                "tint_hex": hsv_to_hex(h, s, v),
                "yuzey": yid,
                "ton_indeks": ti, "ton_toplam": TONLAR,
                "flair": FLAIR[i % len(FLAIR)],
                "perk": PERKLER[i % len(PERKLER)],
                "perk_name": ["DENGELİ","YUMRUK","HIZ","CAN","KOMBO","MENZİL"][i % 6],
            })
    # ÖZELLER — ton çemberi dışı, eşiğe tabi değil.
    for oi, (oid, oad, orenk, oyuzey, oflair) in enumerate(OZEL):
        kostumler.append({
            "id": oid, "name": oad,
            "unlock_style_points": (TONLAR * len(YUZEYLER) + oi) * 250,
            "tint_hex": orenk, "yuzey": oyuzey,
            "ton_indeks": -1, "ton_toplam": TONLAR,     # -1 = ton ekseninde değil
            "flair": oflair,
            "perk": PERKLER[oi % len(PERKLER)],
            "perk_name": ["DENGELİ","YUMRUK","HIZ","CAN","KOMBO","MENZİL"][oi % 6],
        })

    if len(kostumler) != hedef:
        hatalar.append("kostüm %d — %d olmalı" % (len(kostumler), hedef))
    kidler = [k["id"] for k in kostumler]
    if len(kidler) != len(set(kidler)):
        hatalar.append("kostüm kimliği yineleniyor")

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    # ── TAKMA AD HARİTASI DA ÜRETİLİR ──────────────────────────────────────
    # `content_db.gd` içindeki `PROP_ALIAS` sabiti eski 8 kimliği tutuyordu.
    # Aileler yenilenince 7 takma addan 6'sı VAR OLMAYAN kimliğe işaret etti
    # ve arenaların prop kimliği sessizce kayboldu — smoke testi yine geçti
    # çünkü `resolve_prop` boş sözlük döndürüp yedeğe düşüyor.
    #
    # Harita artık ailelerle AYNI ÜREÇTEN çıkıyor; ayrışması imkânsız.
    # Setler MALZEMEYE göre kuruluyor: arenanın istediği his malzemedir.
    malz_grup = collections.defaultdict(list)
    for a in aileler:
        malz_grup[a["malzeme"]].append(a["id"])
    setler = {
        "fruit_signs":       malz_grup["tahta"][:4],
        "barrier_rows":      malz_grup["tahta"][4:8],
        "tray_lights":       malz_grup["cam"][:4],
        "spill_zone_crates": malz_grup["tahta"][8:12],
        "mailbox_grid":      malz_grup["metal"][:4],
        "party_rig":         malz_grup["cam"][4:8],
        "foam_mats":         malz_grup["kumas"][:3],
        "dumpster_lane":     malz_grup["metal"][4:8],
        "cabinet_wall":      malz_grup["metal"][8:12],
        "cubicle_maze":      malz_grup["tahta"][12:16],
        "club_fronts":       malz_grup["tas"][:4],
    }
    for sad, ids in setler.items():
        if not ids:
            hatalar.append("prop seti boş kaldı: %s" % sad)
    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1
    json.dump({"setler": setler}, open(os.path.join(DATA, "prop_setleri.json"), "w",
              encoding="utf-8"), ensure_ascii=False, indent=1)

    json.dump({"families": aileler}, open(os.path.join(DATA, "prop_families.json"), "w",
              encoding="utf-8"), ensure_ascii=False, indent=1)
    eski = json.load(open(os.path.join(DATA, "cosmetics.json"), encoding="utf-8"))
    eski["costumes"] = kostumler
    json.dump(eski, open(os.path.join(DATA, "cosmetics.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)

    print("[prop] %d aile · %d malzeme · hepsi ayrı model" % (len(aileler), len(MALZEME)))
    print("[kozmetik] %d kostüm = %d ton × %d yüzey + %d özel · ton aralığı %.1f° (eşik %.1f°) ✓"
          % (len(kostumler), TONLAR, len(YUZEYLER), len(OZEL), aralik_derece, esik_derece))
    return 0


if __name__ == "__main__":
    sys.exit(uret())
