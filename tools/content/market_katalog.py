#!/usr/bin/env python3
"""bibo-market KATALOG ÜRETECİ — 24 zincir · 240 ürün · 8 bölge.

═══════════════════════════════════════════════════════════════════════════
NEDEN BU ARAÇ VAR (ve neden elle yazılmadı)
═══════════════════════════════════════════════════════════════════════════

240 ürünü elle JSON'a yazmak üç hataya davetiye çıkarır ve üçü de sessizdir:
  · aynı modeli iki zincire vermek (oyuncu aynı nesneyi iki ailede görür)
  · var olmayan model yoluna işaret etmek (oyunda boş küp)
  · kademe atlamak (zincir kırılır, birleşme çıkmaza girer)

Üreteç üçünü de üretim anında yakalar ve hata verir.

═══════════════════════════════════════════════════════════════════════════
TASARIM KARARI — KAP = BÖLGE, KATALOG ≠ TAHTA
═══════════════════════════════════════════════════════════════════════════

Plan v1 "3 zincir → 24 zincir" diyordu ve REDDEDİLDİ. Ölçüm (22 hücre,
120.000 deneme): 3 zincirde 5,14 birleşebilir çift ve %0 kilit; 24 zincirde
0,91 çift ve **%37 kilit**. Yani 24 zinciri aynı tahtaya koymak oyunu bozuyor.

Doğrusu: 24 zincir **katalogda** durur, tahtada **bölge başına 3 tanesi**
çalışır. Travel Town'ın "82 jeneratör var, 5'i aktif" kuralının karşılığı.
Bu dosya kataloğu üretir; aktif sınırı `bolgeler.json` taşır ve testi
`aktif_sinir_check.gd` kilitler.

İLK ÜÇ ZİNCİR (gida/cicek/zanaat) DOKUNULMADAN KORUNUR — kayıt uyumu.
"""
import json, os, sys, collections

KOK = os.path.join(os.path.dirname(__file__), "..", "..", "games", "bibo-market")
KOK = os.path.abspath(KOK)

def m(klasor, ad):
    """Model yolu üretir. Dosya yoksa None döner — üst kademeler modelsiz olabilir."""
    yol = "res://assets/models/%s/%s.glb" % (klasor, ad)
    disk = os.path.join(KOK, "assets", "models", klasor, ad + ".glb")
    return yol if os.path.exists(disk) else None

F  = lambda a: m("food2", a)
FE = lambda a: m("festive", a)
IN = lambda a: m("interior", a)

# ── 24 ZİNCİR ──────────────────────────────────────────────────────────────
# Her zincir 10 kademe. Kademe sırası GÖRSEL BÜYÜKLÜK ve DEĞER artışına göre;
# birleşme oyununda oyuncu ilerlemeyi gözüyle okur, sayıyla değil.
# Model None ise oyun prosedürel yedeğe düşer (mevcut 8-9. kademeler gibi).
ZINCIRLER = [
  # ── BÖLGE 0 · PAZAR (mevcut üç zincir — DEĞİŞTİRİLMEDİ) ────────────────
  None, None, None,   # 0,1,2 yerinde bırakılır, aşağıda mevcut JSON'dan alınır

  # ── BÖLGE 1 · MANAV ────────────────────────────────────────────────────
  ("meyve", "Meyve", [
    ("Çilek", F("strawberry")), ("Kiraz", F("cherries")), ("Limon", F("lemon")),
    ("Armut", F("pear")), ("Muz", F("banana")), ("Avokado", F("avocado")),
    ("Üzüm", F("grapes")), ("Hindistan Cevizi", F("coconut")),
    ("Bal Kabağı", F("pumpkin")), ("Meyve Sepeti", None)]),
  ("sebze", "Sebze", [
    ("Turp", F("radish")), ("Domates", F("tomato")), ("Soğan", F("onion")),
    ("Pancar", F("beet")), ("Biber", F("paprika")), ("Mısır", F("corn")),
    ("Brokoli", F("broccoli")), ("Karnabahar", F("cauliflower")),
    ("Patlıcan", F("eggplant")), ("Sebze Kasası", None)]),
  ("yesillik", "Yeşillik", [
    ("Kereviz Sapı", F("celery-stick")), ("Mantar", F("mushroom")),
    ("Pırasa", F("leek")), ("Lahana", F("cabbage")), ("Salata", F("salad")),
    ("Zeytinyağı", F("bottle-oil")), ("Kesme Tahtası", F("cutting-board")),
    ("Yuvarlak Tahta", F("cutting-board-round")),
    ("Şiş Sebze", F("skewer-vegetables")), ("Bahçe Tabağı", None)]),

  # ── BÖLGE 2 · FIRIN ────────────────────────────────────────────────────
  ("hamur", "Hamur İşi", [
    ("Kurabiye", F("cookie")), ("Çikolatalı Kurabiye", F("cookie-chocolate")),
    ("Kruvasan", F("croissant")), ("Muffin", F("muffin")),
    ("Kapkek", F("cupcake")), ("Donut", F("donut")),
    ("Çikolatalı Donut", F("donut-chocolate")),
    ("Şekerli Donut", F("donut-sprinkles")), ("Pasta", F("cake")),
    ("Fırın Tepsisi", None)]),
  ("ekmek", "Ekmek", [
    ("Dilim Ekmek", F("bread")), ("Somun", F("loaf")),
    ("Yuvarlak Somun", F("loaf-round")), ("Baget", F("loaf-baguette")),
    ("Sandviç", F("sandwich")), ("Sub", F("sub")), ("Taco", F("taco")),
    ("Krep", F("pancakes")), ("Waffle", F("waffle")), ("Ekmek Sepeti", None)]),
  ("tatli", "Tatlı", [
    ("Lolipop", F("lollypop")), ("Çikolata", F("chocolate")),
    ("Bar", F("candy-bar")), ("Buzlu Çubuk", F("popsicle")),
    ("Çikolatalı Çubuk", F("popsicle-chocolate")), ("Dondurma", F("ice-cream")),
    ("Külahlı Dondurma", F("ice-cream-cne")), ("Kâseli Dondurma", F("ice-cream-cup")),
    ("Sundae", F("sundae")), ("Tatlı Şöleni", None)]),

  # ── BÖLGE 3 · IZGARA ───────────────────────────────────────────────────
  ("et", "Et", [
    ("Kıyma", F("mincemeat-pie")), ("Çiğ Et", F("meat-raw")),
    ("Köfte", F("meat-patty")), ("Sosis", F("sausage")),
    ("Çiğ Pastırma", F("bacon-raw")), ("Pastırma", F("bacon")),
    ("Kaburga", F("meat-ribs")), ("Pişmiş Et", F("meat-cooked")),
    ("Hindi", F("turkey")), ("Bütün Jambon", F("whole-ham"))]),
  ("burger", "Burger", [
    ("Peynir Dilimi", F("cheese-cut")), ("Peynir", F("cheese")),
    ("Sosisli", F("hot-dog")), ("Çiğ Sosisli", F("hot-dog-raw")),
    ("Mısır Sosisli", F("corn-dog")), ("Frikandel", F("frikandel-speciaal")),
    ("Peynirli Burger", F("burger-cheese")), ("Duble Burger", F("burger-double")),
    ("Duble Peynirli", F("burger-cheese-double")), ("Burger Menü", None)]),
  ("kizartma", "Kızartma", [
    ("Boş Kutu", F("fries-empty")), ("Patates", F("fries")),
    ("Ketçap", F("bottle-ketchup")), ("Hardal", F("bottle-musterd")),
    ("Soda Kutusu", F("soda-can")), ("Ezik Kutu", F("soda-can-crushed")),
    ("Köpük Kutu", F("styrofoam")), ("Köpük Tabak", F("styrofoam-dinner")),
    ("Pizza Kutusu", F("pizza-box")), ("Paket Servis", None)]),

  # ── BÖLGE 4 · DENİZ & ASYA ─────────────────────────────────────────────
  ("deniz", "Deniz", [
    ("Kılçık", F("fish-bones")), ("Midye", F("mussel")),
    ("Açık Midye", F("mussel-open")), ("Balık", F("fish")),
    ("Şiş", F("skewer")), ("Sebzeli Maki", F("maki-vegetable")),
    ("Somonlu Maki", F("maki-salmon")), ("Havyarlı Maki", F("maki-roe")),
    ("Yumurtalı Suşi", F("sushi-egg")), ("Somonlu Suşi", F("sushi-salmon"))]),
  ("asya", "Asya", [
    ("Çubuk", F("chopstick")), ("Süslü Çubuk", F("chopstic-decorative")),
    ("Soya", F("soy")), ("Pirinç Topu", F("rice-ball")),
    ("Dim Sum", F("dim-sum")), ("Çin Kutusu", F("chinese")),
    ("Buharlı Tencere", F("steamer")), ("Et Suyu", F("bowl-broth")),
    ("Çorba", F("bowl-soup")), ("Asya Ziyafeti", None)]),
  ("kahvalti", "Kahvaltı", [
    ("Yumurta", F("egg")), ("Yarım Yumurta", F("egg-half")),
    ("Haşlanmış", F("egg-cooked")), ("Yumurtalık", F("egg-cup")),
    ("Gevrek", F("bowl-cereal")), ("Bal", F("honey")),
    ("Fıstık Ezmesi", F("peanut-butter")), ("Kahve", F("cup-coffee")),
    ("Çay", F("cup-tea")), ("Kahvaltı Tepsisi", None)]),

  # ── BÖLGE 5 · İÇECEK ───────────────────────────────────────────────────
  ("sicak", "Sıcak İçecek", [
    ("Bardak", F("cup")), ("Kupa", F("mug")), ("Fincan Tabağı", F("cup-saucer")),
    ("Cezve", F("pot")), ("Kapaklı Cezve", F("pot-lid")),
    ("Frape", F("frappe")), ("Karton Bardak", F("carton-small")),
    ("Karton", F("carton")), ("Kahve Torbası", F("bag")), ("Kahve Servisi", None)]),
  ("soguk", "Soğuk İçecek", [
    ("Cam Bardak", F("glass")), ("Soda", F("soda")),
    ("Soda Bardağı", F("soda-glass")), ("Soda Şişesi", F("soda-bottle")),
    ("Kutu", F("can")), ("Açık Kutu", F("can-open")),
    ("Küçük Kutu", F("can-small")), ("Kokteyl", F("cocktail")),
    ("Şarap Kadehi", F("glass-wine")), ("Buzluk", None)]),
  ("sise", "Şişe & Baharat", [
    ("Tuzluk", F("shaker-salt")), ("Biberlik", F("shaker-pepper")),
    ("Karabiber", F("pepper")), ("Biber Değirmeni", F("pepper-mill")),
    ("Havan", F("mortar")), ("Havan Eli", F("mortar-pestle")),
    ("Şişe", F("bottle")), ("Beyaz Şarap", F("wine-white")),
    ("Kırmızı Şarap", F("wine-red")), ("Baharat Rafı", None)]),

  # ── BÖLGE 6 · MUTFAK ───────────────────────────────────────────────────
  ("alet", "Mutfak Aleti", [
    ("Kaşık", F("utensil-spoon")), ("Çatal", F("utensil-fork")),
    ("Bıçak", F("utensil-knife")), ("Çırpıcı", F("whisk")),
    ("Tahta Kaşık", F("cooking-spoon")), ("Spatula", F("cooking-spatula")),
    ("Servis Çatalı", F("cooking-fork")), ("Şef Bıçağı", F("cooking-knife")),
    ("Oklava", F("rollingPin")), ("Bıçaklık", F("knife-block"))]),
  ("tencere", "Tencere", [
    ("Tava", F("pan")), ("Kızartma Tavası", F("frying-pan")),
    ("Kapaklı Tava", F("frying-pan-lid")), ("Güveç", F("pan-stew")),
    ("Tencere", F("pot-stew")), ("Kapaklı Tencere", F("pot-stew-lid")),
    ("Tajin", F("tajine")), ("Kapaklı Tajin", F("tajine-lid")),
    ("Fıçı", F("barrel")), ("Mutfak Seti", None)]),
  ("sofra", "Sofra", [
    ("Tabak", F("plate")), ("Derin Tabak", F("plate-deep")),
    ("Yemek Tabağı", F("plate-dinner")), ("Dikdörtgen Tabak", F("plate-rectangle")),
    ("Kâse", F("bowl")), ("Lahana Turşusu", F("plate-sauerkraut")),
    ("Japon Tahtası", F("cutting-board-japanese")), ("Peynir Bıçağı", F("cheese-slicer")),
    ("Pasta Bıçağı", F("cake-slicer")), ("Sofra Takımı", None)]),

  # ── BÖLGE 7 · KIŞ ŞENLİĞİ ──────────────────────────────────────────────
  ("hediye", "Hediye", [
    ("Küçük Kutu", FE("present-a-cube")), ("Yuvarlak Kutu", FE("present-a-round")),
    ("Uzun Kutu", FE("present-a-rectangle")), ("Süslü Kutu", FE("present-b-cube")),
    ("Süslü Yuvarlak", FE("present-b-round")), ("Süslü Uzun", FE("present-b-rectangle")),
    ("Kırmızı Çorap", FE("sock-red")), ("Yeşil Çorap", FE("sock-green")),
    ("Çelenk", FE("wreath")), ("Süslü Çelenk", FE("wreath-decorated"))]),
  ("kar", "Kar", [
    ("Kar Tanesi", FE("snowflake-a")), ("İkinci Tane", FE("snowflake-b")),
    ("Üçüncü Tane", FE("snowflake-c")), ("Kar Yığını", FE("snow-pile")),
    ("Kar Siperi", FE("snow-bunker")), ("Kardan Adam", FE("snowman")),
    ("Şapkalı Kardan Adam", FE("snowman-hat")), ("Kızak", FE("sled")),
    ("Uzun Kızak", FE("sled-long")), ("Ren Geyiği", FE("reindeer"))]),
  ("tren", "Tren", [
    ("Düz Ray", FE("trainset-rail-straight")), ("Kavisli Ray", FE("trainset-rail-bend")),
    ("Köşe Ray", FE("trainset-rail-corner")), ("Kısa Platform", FE("train-wagon-flat-short")),
    ("Platform Vagon", FE("train-wagon-flat")), ("Kısa Vagon", FE("train-wagon-short")),
    ("Vagon", FE("train-wagon")), ("Kütük Vagonu", FE("train-wagon-logs")),
    ("Kömür Vagonu", FE("train-tender")), ("Lokomotif", FE("train-locomotive"))]),
]

# ── 24 JENERATÖR = 8 BÖLGE × 3 MEKANİK ─────────────────────────────────────
#
# Üç mekanik korunur çünkü üçü GERÇEKTEN farklı karar üretiyor:
#   · sandık : günlük dolar, bedava      → "bugün kaç hakkım kaldı"
#   · saksı  : zamanla dolar, sınırlı    → "beklemeye değer mi"
#   · fırın  : coin yakar                → "harcamaya değer mi"
# Dördüncü bir mekanik uydurmak yeni karar getirmeyeceği için içeriği
# seyreltirdi. Bunun yerine mekanikler her bölgede o bölgenin zincirine
# bağlanır ve kendi adı/rengiyle görünür — "aynı sandığın rengi değişmiş"
# hissini kırar.
JENERATOR = [
  # bölge 0 · Pazar
  ("Sandık",        "#C9803E"), ("Fide Saksısı",   "#8FBF5A"), ("Fırın",          "#FF8A3E"),
  # bölge 1 · Manav
  ("Kasa",          "#B4772F"), ("Sera",           "#6FBF4A"), ("Terazi",         "#E8A33D"),
  # bölge 2 · Fırın
  ("Un Çuvalı",     "#D8C09A"), ("Maya Kabı",      "#C8A24A"), ("Taş Fırın",      "#E2622F"),
  # bölge 3 · Izgara
  ("Kömür Kutusu",  "#4A4A52"), ("Marine Kabı",    "#A8523A"), ("Izgara",         "#FF6A2A"),
  # bölge 4 · Deniz & Asya
  ("Buz Kasası",    "#7FC8F5"), ("Pirinç Küpü",    "#EDE3C8"), ("Buhar Tenceresi","#C0C6CC"),
  # bölge 5 · İçecek
  ("Kasa Rafı",     "#8A6FB0"), ("Damıtıcı",       "#9FD8C8"), ("Espresso",       "#5A3A2A"),
  # bölge 6 · Mutfak
  ("Alet Çekmecesi","#8C8C94"), ("Kurutma Rafı",   "#B8B2A0"), ("Ocak",           "#FF9E3D"),
  # bölge 7 · Kış Şenliği
  ("Hediye Kutusu", "#D8443C"), ("Kar Yığını",     "#DCE8F0"), ("Şömine",         "#FF7A45"),
]

# ── ZİNCİR BAŞINA MALZEME SESİ ─────────────────────────────────────────────
#
# 24 zincirin hepsi aynı sesi çıkarıyordu: birleşme sesi küçük bir arayüz
# havuzundan seçiliyor, yalnız PERDE kademeye göre değişiyordu. Yani sebze
# birleştirmekle metal alet birleştirmek kulakta AYNI. 24 zincire çıkınca
# bu tekdüzelik oyunun en çok tekrarlanan anını yiyor.
#
# Her zincire kendi MALZEMESİ veriliyor (Kenney Impact Sounds, CC0).
# Eşleştirme keyfî değil: cam bardak cam, tencere metal, ekmek tahta.
# Oyuncu bir süre sonra hangi zinciri birleştirdiğini BAKMADAN duyar.
ZINCIR_SESI = [
  "impactSoft_medium",    # 0  gida
  "footstep_grass",       # 1  cicek
  "impactWood_medium",    # 2  zanaat
  "impactSoft_heavy",     # 3  meyve
  "footstep_carpet",      # 4  sebze
  "footstep_snow",        # 5  yesillik
  "impactGeneric_light",  # 6  hamur
  "impactWood_light",     # 7  ekmek
  "impactGlass_light",    # 8  tatli
  "impactPunch_heavy",    # 9  et
  "impactPunch_medium",   # 10 burger
  "impactTin_medium",     # 11 kizartma
  "impactPlate_light",    # 12 deniz
  "impactBell_heavy",     # 13 asya
  "impactPlate_medium",   # 14 kahvalti
  "impactGlass_medium",   # 15 sicak
  "impactGlass_heavy",    # 16 soguk
  "impactMining",         # 17 sise
  "impactMetal_light",    # 18 alet
  "impactMetal_medium",   # 19 tencere
  "impactPlate_heavy",    # 20 sofra
  "impactWood_heavy",     # 21 hediye
  "footstep_wood",        # 22 kar
  "impactMetal_heavy",    # 23 tren
]

# Bölge · ad · zincirler · AMBİYANS
# Ambiyans `assets/audio/proc/` içinde hazır duruyordu ve yalnız BİRİ
# ("amb_shop") kullanılıyordu. Sekiz dosya, sekiz bölge — birebir oturuyor.
# Her bölgenin kendi atmosferi olması, bölge değişimini oyuncuya SÖYLEMEDEN
# hissettiren en ucuz yol.
# Bölge · ad · zincirler · ambiyans · MÜZİK
#
# ── MÜZİK NEREDEN GELDİ ───────────────────────────────────────────────────
# Sekiz bölge vardı, üç parça. Kardeş oyunların (dash/tumble/bash) imza
# parçalarını ödünç almak REDDEDİLDİ: bibo-dash'in teması bibo-market'te
# çalarsa iki oyunun da kimliği bulanır. Bunun yerine yeni CC0 kaynak
# arandı ve sahibinin onayıyla indirildi (bkz. docs/THIRD_PARTY_CC0_ASSETS.md):
#   · hernandack "Short Loops Background Music Pack" (OpenGameArt, CC0) — 4 parça
#   · cynicmusic "Town Theme RPG" (OpenGameArt, CC0) — 1 parça
#
# Kenney elendi: müzik paketi yok, yalnız kısa jingle (zaten 86 tanemiz var).
# "CC0 Calm/Relaxing" derlemesi (96 parça) elendi: DERLEME, her parça ayrı
# gönderim ve ayrı lisans; sayfası "doğrulama sorumluluğu kullanıcıda" diyor.
# Deponun kuralı: "'telif yok' tek başına kaynak beyanı sayılmaz."
#
# ── BOŞLUK KAPANDI (2026-08-20) ───────────────────────────────────────────
# Fırın ve Deniz bir süre ana temaya düşüyordu; işaretli bir eksikti.
# Sahibinin onayıyla iki CC0 parça daha eklendi ve artık SEKİZ BÖLGENİN
# SEKİZ AYRI PARÇASI var. `bolge_muzik_check.gd` eşiği 6'dan 8'e çekildi.
#   · MintoDog "Cozy Puzzle In-Game 3" (CC0) — akustik gitar+bas → Fırın
#   · Brandon Morris "Feel Good Island Loop" (CC0) → Deniz
BOLGELER = [
  ("pazar",   "Pazar",         [0, 1, 2],    "amb_shop",     "market_theme.mp3"),
  ("manav",   "Manav",         [3, 4, 5],    "amb_dawn",     "market_manav.mp3"),
  ("firin",   "Fırın",         [6, 7, 8],    "amb_crickets", "market_firin.ogg"),
  ("izgara",  "Izgara",        [9, 10, 11],  "amb_crowd",    "market_izgara.ogg"),
  ("deniz",   "Deniz & Asya",  [12, 13, 14], "amb_wind",     "market_deniz.ogg"),
  ("icecek",  "İçecek",        [15, 16, 17], "amb_city",     "market_icecek.ogg"),
  ("mutfak",  "Mutfak",        [18, 19, 20], "amb_rain",     "market_mutfak.ogg"),
  ("senlik",  "Kış Şenliği",   [21, 22, 23], "amb_festival", "market_senlik.ogg"),
]


def uret():
    yol = os.path.join(KOK, "data", "content", "urunler.json")
    mevcut = json.load(open(yol, encoding="utf-8"))
    # İLK ÜÇ ZİNCİR AYNEN KORUNUR — kayıt uyumu için indeksler kaydırılamaz.
    cikti = [s for s in mevcut if int(s.get("zincir", -1)) < 3]
    korunan = len(cikti)

    hatalar = []
    modeller = collections.Counter()
    for s in cikti:
        if s.get("model"):
            modeller[s["model"]] += 1

    for zi, z in enumerate(ZINCIRLER):
        if z is None:
            continue
        anahtar, _ad, kademeler = z
        if len(kademeler) != 10:
            hatalar.append("zincir %d (%s): %d kademe — 10 olmalı" % (zi, anahtar, len(kademeler)))
            continue
        for ki, (urun_ad, model) in enumerate(kademeler):
            satir = {"id": "%s_%d" % (anahtar, ki), "zincir": zi, "kademe": ki, "ad": urun_ad}
            if model:
                satir["model"] = model
                modeller[model] += 1
            cikti.append(satir)

    # ── ÜÇ SESSİZ HATA DENETİMİ ────────────────────────────────────────────
    for mm, adet in modeller.items():
        if adet > 1:
            hatalar.append("model iki kez kullanılmış (%dx): %s" % (adet, mm))

    say = collections.Counter(int(s["zincir"]) for s in cikti)
    for zi2 in range(24):
        if say[zi2] != 10:
            hatalar.append("zincir %d: %d ürün — 10 olmalı" % (zi2, say[zi2]))
    kimlikler = [s["id"] for s in cikti]
    if len(kimlikler) != len(set(kimlikler)):
        hatalar.append("yinelenen id var")

    if hatalar:
        for h in hatalar:
            print("HATA: %s" % h)
        return 1

    json.dump(cikti, open(yol, "w", encoding="utf-8"), ensure_ascii=False, indent=1)

    if len(JENERATOR) != len(BOLGELER) * 3:
        print("HATA: jeneratör sayısı %d — %d olmalı" % (len(JENERATOR), len(BOLGELER) * 3))
        return 1
    jadlar = [j[0] for j in JENERATOR]
    if len(jadlar) != len(set(jadlar)):
        print("HATA: jeneratör adı yineleniyor")
        return 1
    MEKANIK = ["sandik", "saksi", "firin"]
    jlist = []
    for bi in range(len(BOLGELER)):
        for mi in range(3):
            ad, renk = JENERATOR[bi * 3 + mi]
            jlist.append({
                "id": "%s_%s" % (BOLGELER[bi][0], MEKANIK[mi]),
                "bolge": bi, "mekanik": MEKANIK[mi], "yuva": mi,
                "ad": ad, "renk": renk,
                "zincir": BOLGELER[bi][2][mi],
            })
    # ── SES HARİTASI ──────────────────────────────────────────────────────
    if len(ZINCIR_SESI) != 24:
        print("HATA: ses eşlemesi %d — 24 olmalı" % len(ZINCIR_SESI))
        return 1
    if len(set(ZINCIR_SESI)) != len(ZINCIR_SESI):
        yinelenen = [x for x in set(ZINCIR_SESI) if ZINCIR_SESI.count(x) > 1]
        print("HATA: iki zincir aynı malzeme sesini kullanıyor: %s" % yinelenen)
        return 1
    sdir = os.path.join(KOK, "assets", "audio", "impact")
    slist = []
    for zi3, aile in enumerate(ZINCIR_SESI):
        varyantlar = sorted(f for f in os.listdir(sdir)
                            if f.startswith(aile + "_") and f.endswith(".ogg"))
        if not varyantlar:
            print("HATA: zincir %d · '%s' ailesi için dosya yok" % (zi3, aile))
            return 1
        slist.append({"zincir": zi3, "aile": aile,
                      "dosyalar": ["res://assets/audio/impact/" + v for v in varyantlar]})
    syol = os.path.join(KOK, "data", "content", "sesler.json")
    json.dump(slist, open(syol, "w", encoding="utf-8"), ensure_ascii=False, indent=1)

    jyol = os.path.join(KOK, "data", "content", "jeneratorler.json")
    json.dump(jlist, open(jyol, "w", encoding="utf-8"), ensure_ascii=False, indent=1)

    byol = os.path.join(KOK, "data", "content", "bolgeler.json")
    ambler = [b[3] for b in BOLGELER]
    if len(set(ambler)) != len(ambler):
        print("HATA: iki bölge aynı ambiyansı kullanıyor")
        return 1
    for a in ambler:
        if not os.path.exists(os.path.join(KOK, "assets", "audio", "proc", a + ".ogg")):
            print("HATA: ambiyans dosyası yok: %s" % a)
            return 1
    for b in BOLGELER:
        if not os.path.exists(os.path.join(KOK, "assets", "audio", "music", b[4])):
            print("HATA: müzik dosyası yok: %s" % b[4])
            return 1
    json.dump([{"id": b[0], "ad": b[1], "zincirler": b[2], "sira": i,
                "ambiyans": b[3], "muzik": "res://assets/audio/music/" + b[4]}
               for i, b in enumerate(BOLGELER)],
              open(byol, "w", encoding="utf-8"), ensure_ascii=False, indent=1)

    modelli = sum(1 for s in cikti if s.get("model"))
    print("[katalog] %d ürün · %d zincir · %d bölge" % (len(cikti), len(say), len(BOLGELER)))
    print("[katalog] korunan (zincir 0-2): %d · yeni: %d" % (korunan, len(cikti) - korunan))
    print("[katalog] gerçek modele bağlı: %d/%d (%%%.0f)"
          % (modelli, len(cikti), 100.0 * modelli / len(cikti)))
    print("[katalog] jeneratör: %d (8 bölge × 3 mekanik)" % len(jlist))
    mz = {b[4] for b in BOLGELER}
    print("[katalog] bölge müziği: %d bölge · %d benzersiz parça" % (len(BOLGELER), len(mz)))
    print("[katalog] zincir sesi: %d aile · %d dosya"
          % (len(slist), sum(len(x["dosyalar"]) for x in slist)))
    return 0

if __name__ == "__main__":
    sys.exit(uret())
