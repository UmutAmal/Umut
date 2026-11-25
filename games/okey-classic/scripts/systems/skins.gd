class_name OkeySkins
extends RefCounted
## MASA VE TAŞ SKİNLERİ — veri güdümlü, sıfır varlık.
##
## Kullanıcı isteği: "masa skinleri taş skinleri olacak".
##
## TASARIM KARARI — SIFIR VARLIK: skinler PNG olarak değil, renk/biçim verisi olarak
## tutulur ve taş yüzeyi kodla çizilir. Card Royale'de aynı yolu izledik ve üç şey
## kazandırdı:
##   1. Paket boyutu — 20 skin, 20 doku demek değil; birkaç yüz bayt veri demek.
##   2. Çözünürlük — her cihazda keskin; 2x/3x varyant üretmek gerekmiyor.
##   3. Erişilebilirlik — kontrast ölçülüp gerekirse rakam rengi otomatik düzeltilebilir.
##
## KİLİT: her skinin `unlock` alanı vardır — 0 baştan açık, diğerleri ilerlemeyle.

## ── MASA SKİNLERİ ────────────────────────────────────────────────────────────
## felt: masa çuhası · rail: kenar bandı · accent: vurgu · unlock: gereken el sayısı
const TABLES := [
	{"id": "masa_t00_koyu", "ad": "Koyu Kiraz", "felt": "#562020", "rail": "#280A0A",
	 "accent": "#70F9F9", "unlock": 0},
	{"id": "masa_t00_acik", "ad": "Gül Kurusu", "felt": "#9E6262", "rail": "#703838",
	 "accent": "#102323", "unlock": 5},
	{"id": "masa_t01_koyu", "ad": "Ceviz Ahşap", "felt": "#563B20", "rail": "#28190A",
	 "accent": "#70B5F9", "unlock": 15},
	{"id": "masa_t01_acik", "ad": "Tarçın", "felt": "#9E8062", "rail": "#705438",
	 "accent": "#162433", "unlock": 30},
	{"id": "masa_t02_koyu", "ad": "Zeytin", "felt": "#565620", "rail": "#28280A",
	 "accent": "#A2A2F9", "unlock": 50},
	{"id": "masa_t02_acik", "ad": "Kum", "felt": "#9E9E62", "rail": "#707038",
	 "accent": "#161633", "unlock": 80},
	{"id": "masa_t03_koyu", "ad": "Yosun", "felt": "#3B5620", "rail": "#19280A",
	 "accent": "#CEA2F9", "unlock": 115},
	{"id": "masa_t03_acik", "ad": "Fıstık", "felt": "#809E62", "rail": "#547038",
	 "accent": "#241633", "unlock": 150},
	{"id": "masa_t04_koyu", "ad": "Klasik Yeşil", "felt": "#205620", "rail": "#0A280A",
	 "accent": "#F970F9", "unlock": 185},
	{"id": "masa_t04_acik", "ad": "Çay Bahçesi", "felt": "#629E62", "rail": "#387038",
	 "accent": "#331633", "unlock": 220},
	{"id": "masa_t05_koyu", "ad": "Çam", "felt": "#20563B", "rail": "#0A2819",
	 "accent": "#F970B5", "unlock": 255},
	{"id": "masa_t05_acik", "ad": "Nane", "felt": "#629E80", "rail": "#387054",
	 "accent": "#331624", "unlock": 290},
	{"id": "masa_t06_koyu", "ad": "Deniz", "felt": "#205656", "rail": "#0A2828",
	 "accent": "#F9A2A2", "unlock": 325},
	{"id": "masa_t06_acik", "ad": "Sis", "felt": "#629E9E", "rail": "#387070",
	 "accent": "#331616", "unlock": 360},
	{"id": "masa_t07_koyu", "ad": "Lacivert", "felt": "#203B56", "rail": "#0A1928",
	 "accent": "#F9B570", "unlock": 395},
	{"id": "masa_t07_acik", "ad": "Gece Mavisi", "felt": "#62809E", "rail": "#385470",
	 "accent": "#332416", "unlock": 430},
	{"id": "masa_t08_koyu", "ad": "Safir", "felt": "#202056", "rail": "#0A0A28",
	 "accent": "#F9F970", "unlock": 465},
	{"id": "masa_t08_acik", "ad": "Lavanta", "felt": "#62629E", "rail": "#383870",
	 "accent": "#19190B", "unlock": 500},
	{"id": "masa_t09_koyu", "ad": "Gece Moru", "felt": "#3B2056", "rail": "#190A28",
	 "accent": "#B5F970", "unlock": 535},
	{"id": "masa_t09_acik", "ad": "Erguvan", "felt": "#80629E", "rail": "#543870",
	 "accent": "#192310", "unlock": 570},
	{"id": "masa_t10_koyu", "ad": "Mürdüm", "felt": "#562056", "rail": "#280A28",
	 "accent": "#70F970", "unlock": 605},
	{"id": "masa_t10_acik", "ad": "Leylak", "felt": "#9E629E", "rail": "#703870",
	 "accent": "#102310", "unlock": 640},
	{"id": "masa_t11_koyu", "ad": "Bordo Kadife", "felt": "#56203B", "rail": "#280A19",
	 "accent": "#70F9B5", "unlock": 675},
	{"id": "masa_t11_acik", "ad": "Şarap Gülü", "felt": "#9E6280", "rail": "#703854",
	 "accent": "#102319", "unlock": 710},
]

## ── TAŞ SKİNLERİ ─────────────────────────────────────────────────────────────
## body: taş gövdesi · edge: kenar/gölge · back: sırt · colors: dört okey rengi
const TILES := [
	# SARI, AÇIK GÖVDEDE OKUNMUYORDU — skin testi yakaladı: #E0A82E fildişi üstünde
	# yalnız 1.79:1 (gerek 3.0). Okeyde oyuncu taşın RENGİNİ okuyamazsa yanlış per
	# kurar; bu görsel bir tercih değil, oynanabilirlik kusurudur. Ton korunarak
	# koyultuldu (kehribar), kontrast 3.07:1.
	{"id": "fildisi", "ad": "Fildişi", "body": "#F7F3E8", "edge": "#C9BFA6", "back": "#2A5C42",
	 "colors": ["#B7810E", "#2E6BC0", "#22262E", "#C0392E"],
	 "joker": "#2E9E56", "unlock": 0},
	# GECE'DE "SİYAH" AÇIK OLMAK ZORUNDA (koyu gövdede okunması için) ama ilk
	# değerler onu sarı ve maviden ayrılamaz yapmıştı: #C8D2E0 doygunluğu
	# düşük olduğu için TONU yok, parlaklığı da sarıya çok yakındı
	# (1,06:1). Oyuncu rakamı okuyor ama rengini karıştırıyordu — okeyde
	# bu doğrudan yanlış per demektir.
	# Sarı koyulaştırıldı, "siyah" beyaza yaklaştırıldı: ayrım artık
	# parlaklıktan geliyor ve üç renk çifti de eşiği geçiyor.
	{"id": "gece",    "ad": "Gece",    "body": "#242833", "edge": "#12151C", "back": "#1B2436",
	 "colors": ["#E8A82E", "#6BB8FF", "#EFF3F8", "#FF7A6B"],
	 "joker": "#6BE39A", "unlock": 10},
	{"id": "kagit",   "ad": "Kâğıt",   "body": "#FBF7F0", "edge": "#D8D0C2", "back": "#7A6A52",
	 "colors": ["#BC840F", "#2A5FA8", "#1A1D24", "#B0301F"],
	 "joker": "#2E9E56", "unlock": 25},
	{"id": "mermer",  "ad": "Mermer",  "body": "#E8EAF0", "edge": "#B8BCC8", "back": "#4A4E5A",
	 "colors": ["#AF7B0E", "#25539B", "#20242C", "#A82A22"],
	 "joker": "#2A8F52", "unlock": 45},
	{"id": "neon",    "ad": "Neon",    "body": "#1A1030", "edge": "#0C0820", "back": "#2A1A50",
	 "colors": ["#FFE14D", "#4DD2FF", "#E0E0FF", "#FF4D8A"],
	 "joker": "#7DFFB0", "unlock": 70},
	# ── AŞAĞIDAKİ ÜÇÜ ERİŞİLEBİLİRLİK KAZANCIDIR ───────────────────────────
	# Okey taşı OKUNMAK zorundadır: oyuncu elinde 14-15 taş tutar ve rakamı
	# ile rengini bir bakışta ayırmalıdır. Bu bir tipografi ve kontrast işi,
	# süsleme işi değil. Üç yeni takımın her biri farklı bir okuma güçlüğüne
	# cevap veriyor ve hepsi `rakam` alanıyla İKİNCİ BİR EKSEN taşıyor —
	# yalnız renge yaslanan ayrım renk körü oyuncu için ayrım değildir.
	{"id": "iri",     "ad": "İri Rakam", "body": "#FFFFFF", "edge": "#9AA0AA", "back": "#1E3A5F",
	 "colors": ["#8A5B00", "#0B4FA8", "#000000", "#A31212"],
	 "joker": "#0A6B33", "unlock": 100, "rakam": "iri",
	 "okuma": "az gören oyuncu: en yüksek kontrast + en büyük rakam"},
	{"id": "sicak",   "ad": "Sıcak Kâğıt", "body": "#F2E4CC", "edge": "#C4AE8C", "back": "#5A3E22",
	 "colors": ["#7A4E00", "#1B4F86", "#241A10", "#8E2216"],
	 "joker": "#2A6B3A", "unlock": 130, "rakam": "kalin",
	 "okuma": "gece okuması: mavi ışık düşük, kontrast korunmuş"},
	{"id": "ayrik",   "ad": "Ayrık",    "body": "#FAFAFA", "edge": "#B0B0B0", "back": "#333333",
	 # RENK KÖRÜ GÜVENLİ PALET: kırmızı-yeşil ayrımı yerine mavi-turuncu
	 # ekseni kullanılıyor (deuteranopi ve protanopide ayrılan çift).
	 # Dördüncü renk siyah, ikincisi koyu mavi — ton sırası da farklı.
	 "colors": ["#B36B00", "#0057B8", "#111111", "#7A1FA2"],
	 "joker": "#006D5B", "unlock": 165, "rakam": "genis",
	 "okuma": "renk körlüğü: mavi-turuncu ekseni + geniş rakam"},
]

## ── ÇİFT TONLU KENARLIK: TAŞ HER MASADA GÖRÜNMELİ ──────────────────────────
## ÖLÇÜLDÜ (8 takım × 24 masa = 192 kombinasyon): koyu takımlar koyu masalarda
## kayboluyordu. En kötüsü Gece/Lacivert **1,02:1** — yani taş ile çuha
## neredeyse aynı parlaklıkta, taşın sınırı hiç görünmüyor. Oyuncu rakamı
## okuyabilir ama taşın NEREDE bittiğini göremez.
##
## İki çözüm vardı: kötü kombinasyonları yasaklamak ya da taşa her zeminde
## görünen bir sınır vermek. Yasaklamak oyuncudan seçim alır — 8 takımın
## bazıları bazı masalarda "yok" olurdu. Bunun yerine ÇİFT TONLU kenarlık:
## bir koyu, bir açık ton iç içe. Zemin açıksa koyu ton, koyu ise açık ton
## sınırı çizer. Hangi çuha olursa olsun biri mutlaka ayrışır.
##
## Bu, kontur çizmenin bilinen çözümü (açık-koyu çift kontur) ve tasarımdan
## bir şey eksiltmiyor: kenarlık 1 pikselden ince, taşın kimliği korunuyor.
static func rim_tones(skin: Dictionary) -> Array:
	var body := Color(String(skin.get("body", "#F5F1E6")))
	# Tonlar gövdeden türetiliyor ki takımın kimliğiyle uyumlu kalsın; ama
	# uçlara zorlanıyor ki her zeminde biri işe yarasın.
	return [body.darkened(0.72), body.lightened(0.82)]


## Bu taş/masa çiftinde taşın sınırı görünüyor mu? İki kenarlık tonundan
## EN İYİSİ ölçülür — biri yeterliyse taş ayrışıyordur.
static func rim_contrast(skin: Dictionary, felt_hex: String) -> float:
	var t: Array = rim_tones(skin)
	var a := contrast(_hex(t[0]), felt_hex)
	var b := contrast(_hex(t[1]), felt_hex)
	return maxf(a, b)


static func _hex(c: Color) -> String:
	return "#" + c.to_html(false)


## ── İKİ RENK BİRBİRİNDEN AYRILIYOR MU ──────────────────────────────────────
## DİKKAT: burada WCAG kontrastı KULLANILMAZ ve bu bilinçli.
##
## WCAG kontrastı bir metnin ZEMİN ÜSTÜNDE okunurluğunu ölçer — parlaklık
## oranıdır. İki rengin BİRBİRİNDEN ayırt edilebilirliği başka bir sorudur:
## mavi ile kırmızı aynı parlaklıkta olabilir (oran 1.0) ve yine de bir
## bakışta ayrılır. İlk denemede bu iki soru karıştırıldı ve test "Fildişi
## takımında mavi ile kırmızı ayrılmıyor" dedi — oysa fark ediliyorlar.
## Yanlış ölçüte göre içerik düzeltmek, içeriği bozmanın en emin yoludur.
##
## Doğru ölçüt bu depoda zaten ölçülmüş: **ton farkı 0,04'ün (14,4°) altında
## ayırt edilemez.** Parlaklık ikinci bir yoldur: aynı tonun koyusu ile açığı
## da ayrılır. Biri yeterlidir.
static func ayrilir_mi(hex_a: String, hex_b: String) -> bool:
	return ton_mesafesi(hex_a, hex_b) >= 0.04 or contrast(hex_a, hex_b) >= 1.5


## Renk çemberinde en kısa ton mesafesi (0-0,5). Doygunluk çok düşükse ton
## anlamını yitirir (gri bir rengin tonu yoktur) — o durumda 0 döner ve
## ayrım tamamen parlaklığa kalır.
static func ton_mesafesi(hex_a: String, hex_b: String) -> float:
	var a := Color(hex_a)
	var b := Color(hex_b)
	if minf(a.s, b.s) < 0.12 or minf(a.v, b.v) < 0.10:
		return 0.0
	var d: float = absf(a.h - b.h)
	return minf(d, 1.0 - d)


## Erişilebilirlik denetimi: taş rakamı gövdenin üstünde okunuyor mu?
## WCAG AA büyük metin sınırı 3:1. Bir skin bunu geçemiyorsa OYUNA GİRMEMELİ —
## "güzel ama okunmayan" skin, oyuncunun taşını yanlış okumasına yol açar.
static func contrast(hex_a: String, hex_b: String) -> float:
	var la := _lum(hex_a)
	var lb := _lum(hex_b)
	var hi: float = maxf(la, lb)
	var lo: float = minf(la, lb)
	return (hi + 0.05) / (lo + 0.05)

static func _lum(hex: String) -> float:
	var c := Color(hex)
	var v := [c.r, c.g, c.b]
	var out := [0.0, 0.0, 0.0]
	for i in 3:
		var x: float = v[i]
		out[i] = x / 12.92 if x <= 0.03928 else pow((x + 0.055) / 1.055, 2.4)
	return 0.2126 * out[0] + 0.7152 * out[1] + 0.0722 * out[2]

static func table_by_id(id: String) -> Dictionary:
	for t in TABLES:
		if String(t["id"]) == id:
			return t
	return TABLES[0]

static func tile_by_id(id: String) -> Dictionary:
	for t in TILES:
		if String(t["id"]) == id:
			return t
	return TILES[0]

## Oynanan el sayısına göre açık skinler.
static func unlocked_tables(hands_played: int) -> Array:
	return TABLES.filter(func(t): return int(t["unlock"]) <= hands_played)

static func unlocked_tiles(hands_played: int) -> Array:
	return TILES.filter(func(t): return int(t["unlock"]) <= hands_played)
