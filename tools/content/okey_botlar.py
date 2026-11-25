#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""okey-classic BOT KİŞİLİĞİ ÜRETECİ — 24 kişilik · 8 masa kadrosu.

═══════════════════════════════════════════════════════════════════════════
ÇEKİRDEK FİİL KUSURU — OKUNACAK BİR ŞEY YOK
═══════════════════════════════════════════════════════════════════════════

Okeyde asıl oyun "rakibi okumak"tır. Ama `bot.gd`'de kişilik taşıyan TEK
durum `level` — beş seviyelik bir GÜÇ MERDİVENİ. Aynı seviyedeki iki bot
birebir aynı politikayı izler; ayrıldıkları tek şey RNG tohumudur.
Varsayılan masa **üç NORMAL bot**, yani oyuncu üç klonla oynuyor.

Okunacak bir şey yoksa okuma fiili de yoktur.

═══════════════════════════════════════════════════════════════════════════
BECERİ ≠ KİŞİLİK — ayrım şart, yoksa merdiven bozulur
═══════════════════════════════════════════════════════════════════════════

`vision`/`deep` BECERİ eksenidir ve `ladder_test.gd` onu koruyor. Kişilik,
aynı beceride FARKLI TERCİH demektir. Bu yüzden her kayıt `beceri` alanıyla
mevcut `Level`'ı seçer, kalan alanlar o seviyenin ÜSTÜNE sapma uygular.

═══════════════════════════════════════════════════════════════════════════
BEŞ FİİL — HEPSİ ZATEN VAR OLAN KARAR NOKTALARI
═══════════════════════════════════════════════════════════════════════════

Yeni karar noktası icat edilmiyor; var olanların sabitleri dışarı alınıyor:

  cekme_esigi   → bot.gd:71  `return gain > 0.5`
  atis_cesareti → bot.gd:101 `v -= float(t.number) * 0.22`
  besleme       → bot.gd:94  `_danger(t) * risk * 0.6`
  acilis_payi   → bot.gd:269 `margin = (1.0 - vision) * 18.0`
  tempo         → main.gd:16 `const BOT_DELAY := 0.75`

KURAL: `bot.gd` ve `main.gd` içinde hiçbir yerde `if kisilik_id == "..."`
geçmeyecek. Altıncı bir fiil isteyen kişilik ya reddedilir ya fiil BİR KEZ
eklenir ve 24'ünün hepsi o alan için değer alır.

═══════════════════════════════════════════════════════════════════════════
ÖLÇEK UYARISI — GÜRÜLTÜNÜN ALTINDA KALAN SAPMA GÖRÜNMEZ
═══════════════════════════════════════════════════════════════════════════

`choose_discard` gürültü terimi ACEMİ'de ±2,8'e kadar çıkıyor
(`randf_range(-1,1) * (1-vision) * 4.0`). Bu gürültünün altında kalan her
kişilik sapması EKRANDA GÖRÜNMEZ. Katsayılar bu ölçeğe göre seçildi:
`atis_cesareti` çarpanı 0,22 tabanı üstünde ±0,9'a kadar oynuyor, yani
13 numaralı taşta ±2,6 puan — gürültüyle aynı büyüklükte ve üstünde.

KAP = MASA. `GENISLEME_PLANI.md` §2: okey'in kabı "masa", şablon
"3 bot kişiliği". **8 masa × 3 sabit bot = 24 kişilik.**
Kadro SABİTTİR: aynı masaya oturursan hep aynı üç yüz. Öğrenilebilirliğin
bedeli budur — her elde yeni üç yabancı, yine okunacak bir şey bırakmaz.
"""
import json, os, sys, collections

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "okey-classic"))
DATA = os.path.join(KOK, "data", "content")

EKSENLER = ["acilis", "atis", "besleme", "cekme", "tempo"]

# (ad, etiket, beceri, baskin_eksen, acilis_payi, atis_cesareti, besleme,
#  cekme_esigi, tempo, ton)
# Her kişiliğin BİR baskın ekseni var, gerisi ılımlı. Her eksende ılımlı olan
# kişilik okunamaz — 24 ılımlı bot, 1 bot demektir.
KISILIKLER = [
 # ── AÇILIŞ İŞTAHI ekseninde uç (4) ────────────────────────────────────────
 ("Kartal","Aceleci",3,"acilis",-10,0.55,0.45,0.45,0.50,"#C0392E"),
 ("Sabırlı Nedim","Bekleyen",3,"acilis", 26,0.45,0.55,0.55,1.05,"#3E6FA0"),
 ("Fırsatçı","Atlayan",2,"acilis", -6,0.60,0.35,0.35,0.60,"#D08A2E"),
 ("Temkinli Ayla","Ölçen",4,"acilis", 18,0.40,0.70,0.60,0.95,"#4E7A5E"),
 # ── ATIŞ CESARETİ ekseninde uç (4) ────────────────────────────────────────
 ("Rüzgâr","Savuran",2,"atis",  4,0.95,0.30,0.50,0.55,"#B0452E"),
 ("Cimri Halit","Tutan",3,"atis",  8,0.08,0.50,0.55,0.90,"#6E5A3E"),
 ("Cesur Deniz","Riskli",3,"atis",  2,0.90,0.40,0.45,0.65,"#2E8FA0"),
 ("Ölçülü Sema","Dengeli",4,"atis", 10,0.35,0.60,0.50,0.85,"#5E6E8E"),
 # ── BESLEME/OKUMA ekseninde uç (4) ────────────────────────────────────────
 ("Kilit Nur","Vermeyen",4,"besleme", 12,0.45,0.95,0.55,0.95,"#4E3E7A"),
 ("Cömert Baki","Besleyen",1,"besleme",  6,0.55,0.05,0.40,0.60,"#8EA02E"),
 ("Hafızalı Efe","Sayan",4,"besleme", 14,0.40,0.85,0.60,1.00,"#3E5E7A"),
 ("Dalgın Suat","Dağınık",1,"besleme",  4,0.88,0.08,0.30,0.72,"#8E7A5E"),
 # ── ÇEKME EŞİĞİ ekseninde uç (4) ──────────────────────────────────────────
 ("Toplayıcı","Biriktiren",2,"cekme",  6,0.50,0.40,0.05,0.70,"#7A5E2E"),
 ("Seçici Pınar","Eleyen",4,"cekme",  6,0.30,0.60,1.60,1.05,"#2E7A6E"),
 ("Açgözlü Kaan","Alan",2,"cekme",  2,0.65,0.30,0.15,0.55,"#A0562E"),
 ("Kanaatkâr","Az Alan",3,"cekme", 10,0.38,0.55,1.10,0.95,"#5E7A4E"),
 # ── TEMPO ekseninde uç (4) ────────────────────────────────────────────────
 ("Şimşek","Hızlı",2,"tempo",  6,0.55,0.35,0.45,0.42,"#C05E2E"),
 ("Ağır Abi","Yavaş",3,"tempo", 10,0.45,0.55,0.55,1.20,"#4E4E6E"),
 ("Tetikte","Çevik",3,"tempo",  8,0.60,0.45,0.40,0.48,"#2EA07A"),
 ("Düşünen Melek","Duraklayan",4,"tempo", 14,0.40,0.70,0.60,1.15,"#6E4E8E"),
 # ── DENGELİ dörtlü — masalarda çeşitliliği tamamlar ───────────────────────
 ("Usta Cem","Usta",4,"besleme", 10,0.50,0.75,0.55,0.80,"#3E7A9E"),
 ("Çaylak Ozan","Acemi",0,"cekme", 20,0.18,0.45,0.12,0.58,"#9E9E7A"),
 ("Kurnaz Leyla","Kurnaz",4,"atis", 22,0.86,0.78,0.40,0.68,"#7A2E5E"),
 ("Sakin Rıza","Sakin",3,"tempo", 12,0.42,0.50,0.55,1.00,"#5E8E7A"),
]

MASALAR = ["Kahvehane","Çay Bahçesi","Emekli Kulübü","Sahil Kıraathanesi",
           "Kışlık Salon","Vapur Salonu","Mahalle Odası","Gece Masası"]


def uret():
    hatalar = []
    if len(KISILIKLER) != 24:
        hatalar.append("kişilik sayısı %d — 24 olmalı" % len(KISILIKLER))

    botlar = []
    for i, k in enumerate(KISILIKLER):
        ad, etiket, beceri, eksen, acilis, atis, besleme, cekme, tempo, ton = k
        botlar.append({
            "id": "bot_%02d" % i,
            "ad": ad, "etiket": etiket,
            "ton_hex": ton,
            "beceri": beceri,
            "acilis_payi": acilis,
            "atis_cesareti": atis,
            "besleme": besleme,
            "cekme_esigi": cekme,
            "tempo": tempo,
            "baskin_eksen": eksen,
            "masa": -1,          # aşağıda kurallı dağıtılır
        })

    # ── MASA DAĞITIMI KURALLI — naif `i // 3` MASALARI TEK TİP YAPTI ──────
    #
    # İlk sürüm kişilikleri sırayla üçerli bölüyordu ve aynı eksendeki dört
    # kişilik aynı masaya düşüyordu: "masa 0 kadrosunda üç 'acilis' botu".
    # Üç cimri bot = yine tek tip masa; kişilik kabı kendi amacını yiyordu.
    # Üreteç bunu kendi kuralıyla yakaladı ve reddetti.
    #
    # Doğrusu: her masaya EN ÇOK KALAN üç ayrı eksenden birer bot. Böylece
    # her masada üç farklı okuma ekseni bulunur ve dağılım da dengeli kalır.
    kuyruk = {e: [b for b in botlar if b["baskin_eksen"] == e] for e in EKSENLER}
    for mi in range(len(MASALAR)):
        secim = sorted(EKSENLER, key=lambda e: -len(kuyruk[e]))[:3]
        if len([e for e in secim if kuyruk[e]]) < 3:
            hatalar.append("masa %d için üç farklı eksen kalmadı" % mi)
            break
        for e in secim:
            kuyruk[e].pop(0)["masa"] = mi

    # ── DENETİM ────────────────────────────────────────────────────────────
    adlar = [b["ad"] for b in botlar]
    if len(adlar) != len(set(adlar)):
        hatalar.append("bot adı yineleniyor")
    say = collections.Counter(b["baskin_eksen"] for b in botlar)
    for e in EKSENLER:
        if say[e] < 4:
            hatalar.append("'%s' ekseninde %d kişilik — en az 4 olmalı" % (e, say[e]))
        if e not in say:
            hatalar.append("'%s' ekseni hiç kullanılmamış" % e)
    for b in botlar:
        if b["baskin_eksen"] not in EKSENLER:
            hatalar.append("%s tanımsız eksen" % b["id"])
        if not (0 <= b["beceri"] <= 4):
            hatalar.append("%s beceri aralık dışı" % b["id"])
        if not (0.40 <= b["tempo"] <= 1.25):
            hatalar.append("%s tempo %.2f — 0.40-1.25 arası olmalı (üstü oyuncuyu bekletir)"
                           % (b["id"], b["tempo"]))

    # ── KADRO İÇİ ÇELİŞKİ ZORUNLU ──────────────────────────────────────────
    # Üç cimri bot = yine tek tip masa. Her masada üç FARKLI baskın eksen.
    masalar = []
    for mi, mad in enumerate(MASALAR):
        kadro = [b["id"] for b in botlar if b["masa"] == mi]
        eks = [b["baskin_eksen"] for b in botlar if b["masa"] == mi]
        if len(kadro) != 3:
            hatalar.append("masa %d'de %d bot — 3 olmalı" % (mi, len(kadro)))
        if len(set(eks)) != len(eks):
            hatalar.append("masa %d kadrosunda aynı eksenden iki bot (%s) — masa tek tip olur"
                           % (mi, eks))
        masalar.append({"id": "masa_%d" % mi, "ad": mad, "sira": mi, "kadro": kadro})

    if hatalar:
        for h in hatalar[:12]:
            print("HATA: %s" % h)
        return 1

    os.makedirs(DATA, exist_ok=True)
    json.dump({"botlar": botlar}, open(os.path.join(DATA, "botlar.json"), "w",
              encoding="utf-8"), ensure_ascii=False, indent=1)
    json.dump({"masalar": masalar}, open(os.path.join(DATA, "masalar.json"), "w",
              encoding="utf-8"), ensure_ascii=False, indent=1)
    print("[bot] %d kişilik · %d masa × 3 · eksen dağılımı %s"
          % (len(botlar), len(masalar), dict(say)))
    print("[bot] her masada üç FARKLI baskın eksen · tempo 0.40-1.25 arasında")
    return 0


if __name__ == "__main__":
    sys.exit(uret())
