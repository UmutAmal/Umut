extends Node
## Card Royale — uygulama geneli TEMA deposu (autoload). Her tema masanın feltini, kartın
## kenar/arka rengini ve arka amblem aksanını belirler. Kart YÜZÜ krem + kırmızı/siyah takım
## renkleri okunabilirlik için sabit kalır (istenirse tema override edebilir). Seçim Save'de
## kalıcı; boot'ta uygulanır. Felt-tabanlı yüzeyler (hub, solitaire, casual, trick) etkilenir;
## savaş oyunları kendi imza atmosferlerini (battle_bg) korur.
##
## ═══════════════════════════════════════════════════════════════════════════
## KAP: 48 TEMA KATALOGDA · AYNI ANDA 6 AKTİF
## ═══════════════════════════════════════════════════════════════════════════
##
## 48 pulu tek sıraya dizmek içerik değil GÜRÜLTÜDÜR: 720 px genişlikte 48 pul
## ya 12 px'e iner (dokunulamaz) ya da yatay kaydırmaya mahkûm olur, ve oyuncu
## hiçbirini hatırlamaz. Bu yüzden katalog SALONLARA bölündü:
##
##   · 8 salon × 6 tema = 48
##   · hub'da AYNI ANDA yalnız bir salonun 6 pulu görünür (mevcut düzen korunur)
##   · aktif küme salon okuyla değişir; salonlar USTALIK ROZETİYLE açılır
##
## Aynı kalıp depoda zaten var: bibo-market 24 zincir taşır, bölge başına 3
## aktif; bibo-bash 80 arena taşır, bölge başına 10 aktif.
##
## ═══════════════════════════════════════════════════════════════════════════
## İKİ ALGISAL EKSEN — TON TEK BAŞINA YETMEZ
## ═══════════════════════════════════════════════════════════════════════════
##
## Bu depoda 104 kozmetik ilk üretimde birbirinden AYIRT EDİLEMEDİ çünkü hepsi
## tek eksende (ton) türetilmişti. 48 tema aynı tuzağa düşmesin diye eksen iki:
##
##   1. TON        — 12 taş adı hue çemberine yayılmış (salon içi adım ≈ 55–70°).
##   2. YÜZEY/IŞIK — salonun kendi felt DESENİ (`yuzey`, felt.gdshader),
##                   kendi IŞIK kurulumu (`spot`, `vinyet`, `isik`) ve kendi
##                   KART ARKASI MOTİFİ (`motif`, card_art.gd) var.
##
## İkinci eksen renk değil BİÇİM taşıdığı için gri tonda bile ayırır: dokuma
## çapraz örgü, ahşap uzun damar, metal yatay fırça izi, mermer geniş damar,
## deri gözenek beneği, kadife radyal hav, neon ince ızgara.
##
## Tablolar ELLE YAZILMAZ — `tools/tema_uret.py` üretir (deterministik, indeksten
## türer) ve her rengi hedef parlaklığa ikili aramayla oturtup bütün kontrast
## oranlarını ölçer. İşaretli blokların (`# <URETILEN_...>`) arasını elle
## değiştirme; üretici bir sonraki koşuda üzerine yazar.

const MASTERY := preload("res://scripts/systems/mastery.gd")

## Salonlar — İKİNCİ EKSEN. `yuzey` felt deseni, `motif` kart arkası deseni,
## `spot`/`vinyet`/`isik` ışık kurulumu, `rozet` salonun ilk temasının eşiği.
const SALONLAR := [
	# <URETILEN_SALONLAR>
	{"ad": "Klasik Salon", "yuzey": 0, "motif": 0, "spot": 0.07, "vinyet": 0.42, "isik": Vector2(0.50, 0.30), "rozet": 0},
	{"ad": "Dokuma Loca", "yuzey": 1, "motif": 1, "spot": 0.10, "vinyet": 0.30, "isik": Vector2(0.50, 0.26), "rozet": 6},
	{"ad": "Cilalı Ahşap", "yuzey": 2, "motif": 2, "spot": 0.13, "vinyet": 0.46, "isik": Vector2(0.50, 0.22), "rozet": 14},
	{"ad": "Fırçalı Metal", "yuzey": 3, "motif": 3, "spot": 0.16, "vinyet": 0.50, "isik": Vector2(0.50, 0.18), "rozet": 24},
	{"ad": "Mermer Kule", "yuzey": 4, "motif": 4, "spot": 0.05, "vinyet": 0.24, "isik": Vector2(0.50, 0.34), "rozet": 36},
	{"ad": "Deri Kulüp", "yuzey": 5, "motif": 5, "spot": 0.11, "vinyet": 0.55, "isik": Vector2(0.30, 0.42), "rozet": 50},
	{"ad": "Kadife Gece", "yuzey": 6, "motif": 6, "spot": 0.18, "vinyet": 0.62, "isik": Vector2(0.50, 0.34), "rozet": 68},
	{"ad": "Neon Cam", "yuzey": 7, "motif": 7, "spot": 0.09, "vinyet": 0.38, "isik": Vector2(0.50, 0.28), "rozet": 90},
	# </URETILEN_SALONLAR>
]

const SALON_TEMA := 6            ## Salon başına tema — hub'da aynı anda görünen küme.

const THEMES := [
	# <URETILEN_TEMALAR>
	{"name": "Klasik Yeşil", "salon": 0, "rozet": 0,
		"felt_top": "#175030", "felt_bot": "#082414", "border": "#E3DCCC",
		"back": "#12414F", "back_accent": "#46C2D2"},
	{"name": "Gece Mavisi", "salon": 0, "rozet": 0,
		"felt_top": "#14315C", "felt_bot": "#071426", "border": "#CBD8E8",
		"back": "#0E2A4A", "back_accent": "#4A90D9"},
	{"name": "Bordo Kadife", "salon": 0, "rozet": 0,
		"felt_top": "#5A1A22", "felt_bot": "#240A0E", "border": "#E8CFA8",
		"back": "#3A0E14", "back_accent": "#D9A441", "face": "#FBF6EC"},
	{"name": "Kömür & Altın", "salon": 0, "rozet": 0,
		"felt_top": "#2B2E33", "felt_bot": "#121316", "border": "#D9C48A",
		"back": "#1A1C20", "back_accent": "#E0B84A", "face": "#F6F3EC"},
	{"name": "Mor Alacakaranlık", "salon": 0, "rozet": 0,
		"felt_top": "#3A1E5C", "felt_bot": "#160A26", "border": "#DCC9E8",
		"back": "#2A123F", "back_accent": "#B44AD9"},
	{"name": "Ahşap Masa", "salon": 0, "rozet": 0,
		"felt_top": "#5C3A1E", "felt_bot": "#26160A", "border": "#E8D2A8",
		"back": "#4A2E14", "back_accent": "#C0782E", "face": "#FBF6EC"},
	{"name": "Zümrüt Dokuma", "salon": 1, "rozet": 6,
		"felt_top": "#2F4C40", "felt_bot": "#101D18", "border": "#DED7C8",
		"back": "#1F3936", "back_accent": "#52B59B", "face": "#FAF7F0", "red": "#D83A34", "black": "#23262E"},
	{"name": "Safir Dokuma", "salon": 1, "rozet": 8,
		"felt_top": "#354855", "felt_bot": "#121B22", "border": "#DED7C8",
		"back": "#29334D", "back_accent": "#6CA5EF", "face": "#FAF7F0", "red": "#D83A34", "black": "#23262E"},
	{"name": "Menekşe Dokuma", "salon": 1, "rozet": 10,
		"felt_top": "#4D3F66", "felt_bot": "#1E172B", "border": "#DED7C8",
		"back": "#442B50", "back_accent": "#BB73FF", "face": "#FAF7F0", "red": "#D83A34", "black": "#23262E"},
	{"name": "Yakut Dokuma", "salon": 1, "rozet": 12,
		"felt_top": "#623D43", "felt_bot": "#281619", "border": "#DED7C8",
		"back": "#4B2D28", "back_accent": "#FF7375", "face": "#FAF7F0", "red": "#D83A34", "black": "#23262E"},
	{"name": "Bakır Dokuma", "salon": 1, "rozet": 14,
		"felt_top": "#544234", "felt_bot": "#211912", "border": "#DED7C8",
		"back": "#3A331F", "back_accent": "#C79959", "face": "#FAF7F0", "red": "#D83A34", "black": "#23262E"},
	{"name": "Zeytin Dokuma", "salon": 1, "rozet": 16,
		"felt_top": "#40492D", "felt_bot": "#181C0F", "border": "#DED7C8",
		"back": "#28381E", "back_accent": "#80AF4F", "face": "#FAF7F0", "red": "#D83A34", "black": "#23262E"},
	{"name": "Ametist Ahşap", "salon": 2, "rozet": 14,
		"felt_top": "#573260", "felt_bot": "#221126", "border": "#E9DAC3",
		"back": "#3B244C", "back_accent": "#C64CFF", "face": "#FBF6EA", "red": "#D2372F", "black": "#241F1A"},
	{"name": "Mercan Ahşap", "salon": 2, "rozet": 16,
		"felt_top": "#59372E", "felt_bot": "#22130F", "border": "#E9DAC3",
		"back": "#4A2425", "back_accent": "#FF5B4C", "face": "#FBF6EA", "red": "#D2372F", "black": "#241F1A"},
	{"name": "Amber Ahşap", "salon": 2, "rozet": 18,
		"felt_top": "#473D25", "felt_bot": "#1A160B", "border": "#E9DAC3",
		"back": "#39291C", "back_accent": "#C88D3C", "face": "#FBF6EA", "red": "#D2372F", "black": "#241F1A"},
	{"name": "Yosun Ahşap", "salon": 2, "rozet": 20,
		"felt_top": "#2B4524", "felt_bot": "#0E190B", "border": "#E9DAC3",
		"back": "#223117", "back_accent": "#5BAE34", "face": "#FBF6EA", "red": "#D2372F", "black": "#241F1A"},
	{"name": "Turkuaz Ahşap", "salon": 2, "rozet": 22,
		"felt_top": "#244445", "felt_bot": "#0B1919", "border": "#E9DAC3",
		"back": "#18322D", "back_accent": "#34AFA4", "face": "#FBF6EA", "red": "#D2372F", "black": "#241F1A"},
	{"name": "Kobalt Ahşap", "salon": 2, "rozet": 24,
		"felt_top": "#343C64", "felt_bot": "#121528", "border": "#E9DAC3",
		"back": "#202D42", "back_accent": "#4C7FFF", "face": "#FBF6EA", "red": "#D2372F", "black": "#241F1A"},
	{"name": "Zeytin Metal", "salon": 3, "rozet": 24,
		"felt_top": "#33382A", "felt_bot": "#12140F", "border": "#D9E2EA",
		"back": "#252A1F", "back_accent": "#A7BB86", "face": "#F7F9FC", "red": "#CE3540", "black": "#1E2229"},
	{"name": "Zümrüt Metal", "salon": 3, "rozet": 26,
		"felt_top": "#2B3A33", "felt_bot": "#0F1512", "border": "#D9E2EA",
		"back": "#1F2A27", "back_accent": "#8ABFAC", "face": "#F7F9FC", "red": "#CE3540", "black": "#1E2229"},
	{"name": "Safir Metal", "salon": 3, "rozet": 28,
		"felt_top": "#2E383E", "felt_bot": "#101417", "border": "#D9E2EA",
		"back": "#23292F", "back_accent": "#98B7D3", "face": "#F7F9FC", "red": "#CE3540", "black": "#1E2229"},
	{"name": "Menekşe Metal", "salon": 3, "rozet": 30,
		"felt_top": "#3A3345", "felt_bot": "#151219", "border": "#D9E2EA",
		"back": "#2C2633", "back_accent": "#C3A8E9", "face": "#F7F9FC", "red": "#CE3540", "black": "#1E2229"},
	{"name": "Yakut Metal", "salon": 3, "rozet": 32,
		"felt_top": "#443235", "felt_bot": "#191213", "border": "#D9E2EA",
		"back": "#322526", "back_accent": "#E4A4AC", "face": "#F7F9FC", "red": "#CE3540", "black": "#1E2229"},
	{"name": "Bakır Metal", "salon": 3, "rozet": 34,
		"felt_top": "#3E352E", "felt_bot": "#161310", "border": "#D9E2EA",
		"back": "#2C2721", "back_accent": "#CCAE93", "face": "#F7F9FC", "red": "#CE3540", "black": "#1E2229"},
	{"name": "Kobalt Mermer", "salon": 4, "rozet": 36,
		"felt_top": "#494C5B", "felt_bot": "#1D1E25", "border": "#E9E5DB",
		"back": "#333844", "back_accent": "#91A8F2", "face": "#FCFAF6", "red": "#D33A38", "black": "#22252C"},
	{"name": "Ametist Mermer", "salon": 4, "rozet": 38,
		"felt_top": "#57485A", "felt_bot": "#231D25", "border": "#E9E5DB",
		"back": "#403545", "back_accent": "#DA92F3", "face": "#FCFAF6", "red": "#D33A38", "black": "#22252C"},
	{"name": "Mercan Mermer", "salon": 4, "rozet": 40,
		"felt_top": "#584A46", "felt_bot": "#241D1C", "border": "#E9E5DB",
		"back": "#443534", "back_accent": "#E9988C", "face": "#FCFAF6", "red": "#D33A38", "black": "#22252C"},
	{"name": "Amber Mermer", "salon": 4, "rozet": 42,
		"felt_top": "#514C41", "felt_bot": "#211F19", "border": "#E9E5DB",
		"back": "#3E372F", "back_accent": "#C2A675", "face": "#FCFAF6", "red": "#D33A38", "black": "#22252C"},
	{"name": "Yosun Mermer", "salon": 4, "rozet": 44,
		"felt_top": "#445040", "felt_bot": "#1B2019", "border": "#E9E5DB",
		"back": "#323B2D", "back_accent": "#83B96F", "face": "#FCFAF6", "red": "#D33A38", "black": "#22252C"},
	{"name": "Turkuaz Mermer", "salon": 4, "rozet": 46,
		"felt_top": "#405050", "felt_bot": "#192020", "border": "#E9E5DB",
		"back": "#2D3B3A", "back_accent": "#6EB8B6", "face": "#FCFAF6", "red": "#D33A38", "black": "#22252C"},
	{"name": "Bakır Deri", "salon": 5, "rozet": 50,
		"felt_top": "#3D2E23", "felt_bot": "#18110B", "border": "#E1CFB8",
		"back": "#2B2316", "back_accent": "#BF8849", "face": "#F8F2E6", "red": "#CE3B33", "black": "#221E1C"},
	{"name": "Zeytin Deri", "salon": 5, "rozet": 52,
		"felt_top": "#2C341E", "felt_bot": "#101309", "border": "#E1CFB8",
		"back": "#1D2714", "back_accent": "#749F3C", "face": "#F8F2E6", "red": "#CE3B33", "black": "#221E1C"},
	{"name": "Zümrüt Deri", "salon": 5, "rozet": 54,
		"felt_top": "#1F362D", "felt_bot": "#0A1410", "border": "#E1CFB8",
		"back": "#152824", "back_accent": "#40A786", "face": "#F8F2E6", "red": "#CE3B33", "black": "#221E1C"},
	{"name": "Safir Deri", "salon": 5, "rozet": 56,
		"felt_top": "#24333E", "felt_bot": "#0C1318", "border": "#E1CFB8",
		"back": "#1B2534", "back_accent": "#5598DF", "face": "#F8F2E6", "red": "#CE3B33", "black": "#221E1C"},
	{"name": "Menekşe Deri", "salon": 5, "rozet": 58,
		"felt_top": "#372C4B", "felt_bot": "#150F20", "border": "#E1CFB8",
		"back": "#2E1E3A", "back_accent": "#AB61FF", "face": "#F8F2E6", "red": "#CE3B33", "black": "#221E1C"},
	{"name": "Yakut Deri", "salon": 5, "rozet": 60,
		"felt_top": "#482A2F", "felt_bot": "#1E0E11", "border": "#E1CFB8",
		"back": "#381E1D", "back_accent": "#FF616B", "face": "#F8F2E6", "red": "#CE3B33", "black": "#221E1C"},
	{"name": "Turkuaz Kadife", "salon": 6, "rozet": 68,
		"felt_top": "#183132", "felt_bot": "#061011", "border": "#E2D8C5",
		"back": "#10251F", "back_accent": "#3AB4A4", "face": "#FBF7EF", "red": "#DC3C39", "black": "#201F27"},
	{"name": "Kobalt Kadife", "salon": 6, "rozet": 70,
		"felt_top": "#242B4C", "felt_bot": "#0B0E1D", "border": "#E2D8C5",
		"back": "#15222F", "back_accent": "#528BFF", "face": "#FBF7EF", "red": "#DC3C39", "black": "#201F27"},
	{"name": "Ametist Kadife", "salon": 6, "rozet": 72,
		"felt_top": "#412348", "felt_bot": "#180A1B", "border": "#E2D8C5",
		"back": "#2A1A3C", "back_accent": "#BF52FF", "face": "#FBF7EF", "red": "#DC3C39", "black": "#201F27"},
	{"name": "Mercan Kadife", "salon": 6, "rozet": 74,
		"felt_top": "#422720", "felt_bot": "#180C09", "border": "#E2D8C5",
		"back": "#39191D", "back_accent": "#FF5752", "face": "#FBF7EF", "red": "#DC3C39", "black": "#201F27"},
	{"name": "Amber Kadife", "salon": 6, "rozet": 76,
		"felt_top": "#342C19", "felt_bot": "#110E07", "border": "#E2D8C5",
		"back": "#2E1D14", "back_accent": "#D39044", "face": "#FBF7EF", "red": "#DC3C39", "black": "#201F27"},
	{"name": "Yosun Kadife", "salon": 6, "rozet": 78,
		"felt_top": "#1D3218", "felt_bot": "#081106", "border": "#E2D8C5",
		"back": "#1A2410", "back_accent": "#65B239", "face": "#FBF7EF", "red": "#DC3C39", "black": "#201F27"},
	{"name": "Yakut Neon", "salon": 7, "rozet": 90,
		"felt_top": "#362427", "felt_bot": "#130B0C", "border": "#D9E8EE",
		"back": "#271B18", "back_accent": "#FF4E47", "face": "#F4F8FF", "red": "#E0424A", "black": "#1B1F2A"},
	{"name": "Bakır Neon", "salon": 7, "rozet": 92,
		"felt_top": "#2F261F", "felt_bot": "#100C09", "border": "#D9E8EE",
		"back": "#201E13", "back_accent": "#FFBC47", "face": "#F4F8FF", "red": "#E0424A", "black": "#1B1F2A"},
	{"name": "Zeytin Neon", "salon": 7, "rozet": 94,
		"felt_top": "#252A1C", "felt_bot": "#0C0E08", "border": "#D9E8EE",
		"back": "#172114", "back_accent": "#8DE640", "face": "#F4F8FF", "red": "#E0424A", "black": "#1B1F2A"},
	{"name": "Zümrüt Neon", "salon": 7, "rozet": 96,
		"felt_top": "#1D2B25", "felt_bot": "#080E0C", "border": "#D9E8EE",
		"back": "#132020", "back_accent": "#43EEC9", "face": "#F4F8FF", "red": "#E0424A", "black": "#1B1F2A"},
	{"name": "Safir Neon", "salon": 7, "rozet": 98,
		"felt_top": "#202930", "felt_bot": "#090D10", "border": "#D9E8EE",
		"back": "#1A1D2B", "back_accent": "#478EFF", "face": "#F4F8FF", "red": "#E0424A", "black": "#1B1F2A"},
	{"name": "Menekşe Neon", "salon": 7, "rozet": 100,
		"felt_top": "#2C2538", "felt_bot": "#0F0B14", "border": "#D9E8EE",
		"back": "#271A2B", "back_accent": "#AF47FF", "face": "#F4F8FF", "red": "#E0424A", "black": "#1B1F2A"},
	# </URETILEN_TEMALAR>
]

var _idx := 0
var _salon := 0                  ## hub'da GÖRÜNTÜLENEN salon (seçili temanınkinden bağımsız)

func _ready() -> void:
	_idx = clampi(int(Save.get_value("theme_idx", 0)), 0, THEMES.size() - 1)
	# KİLİTLİ TEMAYA DÜŞMEYİ ENGELLE: oyuncu "veriyi sıfırla" derse rozetler
	# gider ama `theme_idx` kalır; o hâlde açılmamış bir temayla oynanırdı.
	if kilitli(_idx):
		_idx = 0
	_salon = int(THEMES[_idx].get("salon", 0))
	apply()

func count() -> int:
	return THEMES.size()

func salon_sayisi() -> int:
	return SALONLAR.size()

func index() -> int:
	return _idx

func current() -> Dictionary:
	return THEMES[clampi(_idx, 0, THEMES.size() - 1)]

func theme_at(i: int) -> Dictionary:
	return THEMES[clampi(i, 0, THEMES.size() - 1)]

func salon_at(i: int) -> Dictionary:
	return SALONLAR[clampi(i, 0, SALONLAR.size() - 1)]

## Seçili temanın salonu (görüntülenen salon DEĞİL).
func tema_salonu(i: int) -> int:
	return int(theme_at(i).get("salon", 0))

# ── GÖRÜNTÜLENEN SALON (KAP PENCERESİ) ──────────────────────────────────────

func salon() -> int:
	return _salon

func set_salon(i: int) -> void:
	_salon = posmod(i, SALONLAR.size())

## Görüntülenen salonun 6 global tema indeksi — hub'ın çizdiği AKTİF KÜME.
func aktif_kume() -> PackedInt32Array:
	var o := PackedInt32Array()
	for i in THEMES.size():
		if int(THEMES[i].get("salon", 0)) == _salon:
			o.append(i)
	return o

# ── KİLİT: USTALIK ROZETİNE BAĞLI AÇILIŞ ────────────────────────────────────

## Bu temanın istediği toplam rozet.
func rozet_esigi(i: int) -> int:
	return int(theme_at(i).get("rozet", 0))

## KAZANILAN ROZET — kayıttaki bütün `*_wins` anahtarları taranır.
##
## NEDEN OYUN LİSTESİ TAŞINMIYOR: liste `hub.gd::CATS`'te yaşıyor ve oyunların
## bir kısmı kaydı BAŞKA anahtarla yazıyor (`ccg_view.gd` `game_title().to_lower()`
## kullanıyor — Türkçe küçük harf tuzağı yüzünden hub'ın ürettiği anahtarla
## eşleşmiyor). Listeyi burada da tutmak o uyumsuzluğu ikinci kez kopyalardı.
## Kaydın KENDİSİNİ taramak, oyunların gerçekten yazdığını sayar.
func kazanilan_rozet() -> int:
	var t := 0
	for k in Save.keys():
		if k.ends_with("_wins"):
			t += MASTERY.kademe(Save, k.substr(0, k.length() - 5))
	return t

func kilitli(i: int) -> bool:
	var e := rozet_esigi(i)
	if e <= 0:
		return false
	return kazanilan_rozet() < e

## Şu an açık tema sayısı — ilerleme göstergesi ve testler için.
func acik_sayisi() -> int:
	var r := kazanilan_rozet()
	var n := 0
	for i in THEMES.size():
		if rozet_esigi(i) <= r:
			n += 1
	return n

## Bir salonun tamamı kilitliyse hub kilit rozetini basar.
func salon_kilitli(s: int) -> bool:
	for i in THEMES.size():
		if int(THEMES[i].get("salon", 0)) == s and not kilitli(i):
			return false
	return true

## Salonun ilk temasının eşiği — kilit metninde gösterilir.
func salon_esigi(s: int) -> int:
	return int(salon_at(s).get("rozet", 0))

## Tema adı — yerelleştirilmiş. Hub ve testler bunu kullanır.
func tema_adi(i: int) -> String:
	return tr(String(theme_at(i)["name"]))

func salon_adi(s: int) -> String:
	return tr(String(salon_at(s)["ad"]))

# ── SEÇİM ───────────────────────────────────────────────────────────────────

## Temayı seçer. KİLİTLİYSE SEÇMEZ ve `false` döner — çağıran arayüz bunu
## "eşik metnini göster" olarak yorumlar. Sessizce seçmek, kilidi anlamsız
## kılardı; sessizce hiçbir şey yapmamak ise oyuncuya sebebini söylemezdi.
func set_index(i: int) -> bool:
	i = clampi(i, 0, THEMES.size() - 1)
	if kilitli(i):
		return false
	_idx = i
	_salon = int(THEMES[_idx].get("salon", 0))
	Save.set_value("theme_idx", _idx)
	apply()
	return true

## Kart paletini (statik) seçili temaya göre günceller. Boot + tema değişiminde çağrılır.
func apply() -> void:
	var t := current()
	CardArt.FACE_BG = Color(String(t.get("face", "#FBF8F0")))
	CardArt.BORDER = Color(String(t["border"]))
	CardArt.BACK = Color(String(t["back"]))
	CardArt.BACK_ACCENT = Color(String(t["back_accent"]))
	CardArt.RED = Color(String(t.get("red", "#D83A34")))
	CardArt.BLACK = Color(String(t.get("black", "#23262E")))
	# İKİNCİ EKSEN: kart arkası motifi salondan gelir. Atlas parmak izine de
	# girer (bkz. `CardArt._palette_stamp`), yoksa motif değişince eski atlas
	# kullanılmaya devam ederdi — tam olarak tema renklerinde yaşanan hata.
	CardArt.BACK_MOTIF = int(salon_at(int(t.get("salon", 0)))["motif"])
	CardArt.BACK_DENSITY = 1.0
	# ── KUŞANILMIŞ KART ARKASI TEMANIN ÜSTÜNE YAZAR ────────────────────────
	# Tema masayı ve kart yüzünü belirliyor; kart ARKASI ayrı bir koleksiyon.
	# Motif salona bağlı kaldığı sürece arka sayısı tema sayısına kilitliydi
	# (48). Ayırınca 120 oldu: 8 geometri × 5 yoğunluk × 3 renk ailesi.
	# Hiçbir arka kuşanılmamışsa tema kendi arkasını çizmeye devam eder.
	# ── KART YÜZÜ BİÇİMİ ──────────────────────────────────────────────────
	# Arkadan bağımsız bir seçim: yüz OKUNURLUK, arka KİMLİK sorusudur.
	# Az gören bir oyuncu "iri indeks" yüzünü seçip istediği arkayı
	# kullanabilmeli; ikisini birbirine bağlamak erişilebilirliği bir
	# kozmetik tercihin rehinesi yapardı.
	CardArt.FACE_STYLE = clampi(int(Save.get_value("kart_yuzu", 0)), 0,
		YUZLER.size() - 1)
	var a := kusanilan_arka()
	if not a.is_empty():
		CardArt.BACK = Color(String(a["back"]))
		CardArt.BACK_ACCENT = Color(String(a["accent"]))
		CardArt.BACK_MOTIF = int(a["motif"])
		CardArt.BACK_DENSITY = float(a["yogunluk_olcek"])


## ── KART YÜZLERİ ───────────────────────────────────────────────────────────
## Sekiz biçim, sekiz OKUMA kararı. Üçü doğrudan erişilebilirlik kazancı:
## `iri` (büyük köşe rakamı), `dort_kose` (yelpaze hangi yöne açılırsa
## açılsın okunur) ve `dort_renk` (kupa ile karo aynı kırmızıyı paylaşmaz).
const YUZLER := [
	{"id": "klasik",    "ad": "Klasik",     "not": "iki köşe indeks, klasik pip"},
	{"id": "iri",       "ad": "İri İndeks", "not": "büyük köşe rakamı — az gören oyuncu"},
	{"id": "dort_kose", "ad": "Dört Köşe",  "not": "dört köşede indeks — her yelpaze yönü"},
	{"id": "minimal",   "ad": "Minimal",    "not": "pip yok, ortada rütbe ve tür"},
	{"id": "cerceve",   "ad": "Çerçeve",    "not": "indeks çerçeve içinde"},
	{"id": "dort_renk", "ad": "Dört Renk",  "not": "her tür ayrı renk — kupa/karo karışmaz"},
	{"id": "dev_orta",  "ad": "Dev Orta",   "not": "devasa tür simgesi, uzaktan okunur"},
	{"id": "dizgi",     "ad": "Dizgi",      "not": "iri rakam, küçük tür"},
]


func yuzler() -> Array:
	return YUZLER


func yuz_sec(i: int) -> void:
	Save.set_value("kart_yuzu", clampi(i, 0, YUZLER.size() - 1))
	apply()


# ── KART ARKASI KOLEKSİYONU ─────────────────────────────────────────────────
## Katalog `data/content/kart_arkalari.json` içinde; üreticisi
## `tools/content/cr_kart_arkalari.py`. Üç eksen: geometri (8) × yoğunluk (5)
## × renk ailesi (3). Renk EN ZAYIF eksen — çıkarılsa bile 40 farklı biçim
## kalır. Bu depoda "104 kozmetik tondan ayırt edilemiyordu" hatası tam
## bunun eksikliğinden çıkmıştı.
var _arkalar: Array = []


func arkalar() -> Array:
	if not _arkalar.is_empty():
		return _arkalar
	var f := FileAccess.open("res://data/content/kart_arkalari.json", FileAccess.READ)
	if f == null:
		return []
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v is Dictionary:
		_arkalar = (v as Dictionary).get("arkalar", [])
	return _arkalar


## Bu rozet sayısıyla açılmış arkalar. KAP: 120 arka menüde birden durmaz,
## rozet biriktikçe gelir (`systems/mastery.gd`, oyunda 240 rozet var).
func acik_arkalar(rozet: int) -> Array:
	var o: Array = []
	for a in arkalar():
		if int((a as Dictionary).get("rozet", 0)) <= rozet:
			o.append(a)
	return o


const VARYANT := preload("res://addons/umuty_engine/scripts/varyant.gd")


## ── ÖDÜL OLARAK ARKA ÖNER ──────────────────────────────────────────────────
## Rozet eşiği aşıldığında oyuncuya yeni bir arka sunulur. Rastgele seçmek
## kötü bir ödül üretir: kuşanılana çok benzeyen bir arka "yeni bir şey
## kazandım" hissi vermez, oyuncu farkı bile göremez.
##
## Bu yüzden aday, kuşanılan arkadan ALGISAL OLARAK EN UZAK olan seçilir.
## Mesafe `addons/umuty_engine/scripts/varyant.gd::gorunur_mesafe` ile
## ölçülüyor — doygunluğu da hesaba katan bir ton mesafesi: iki soluk renk
## arasındaki "ton farkı" ekranda yoktur ve o fonksiyon onu saymaz.
##
## Biçim farkı (geometri + yoğunluk) tondan ÖNCE gelir: aynı geometriden
## kaçmak, tonu değiştirmekten daha güçlü bir "yeni" sinyalidir.
func arka_oner(rozet: int) -> Dictionary:
	var acik: Array = acik_arkalar(rozet)
	if acik.is_empty():
		return {}
	var simdi := kusanilan_arka()
	if simdi.is_empty():
		return acik[0]
	var s_renk := Color(String(simdi["back"]))
	var s_kimlik := Vector2(s_renk.h, s_renk.s)
	var en_iyi: Dictionary = {}
	var en_iyi_puan := -1.0
	for a in acik:
		var ad: Dictionary = a
		if String(ad["id"]) == String(simdi["id"]):
			continue
		var c := Color(String(ad["back"]))
		var puan: float = VARYANT.gorunur_mesafe(s_kimlik, Vector2(c.h, c.s))
		# Biçim farkı ağır basar: farklı geometri +0,5, farklı yoğunluk +0,2.
		if int(ad["motif"]) != int(simdi["motif"]):
			puan += 0.5
		if int(ad["yogunluk"]) != int(simdi["yogunluk"]):
			puan += 0.2
		if puan > en_iyi_puan:
			en_iyi_puan = puan
			en_iyi = ad
	return en_iyi


func kusanilan_arka() -> Dictionary:
	var id := String(Save.get_value("kart_arkasi", ""))
	if id == "":
		return {}
	for a in arkalar():
		if String((a as Dictionary)["id"]) == id:
			return a
	return {}


## Arkayı kuşan. Açılmamış bir arka kuşanılamaz — kilit gerçek olmalı,
## yoksa "rozetle açılıyor" bir vaat değil süs olur.
func arka_kusan(id: String, rozet: int) -> bool:
	for a in acik_arkalar(rozet):
		if String((a as Dictionary)["id"]) == id:
			Save.set_value("kart_arkasi", id)
			apply()
			return true
	return false

## Bir ColorRect'i seçili temanın feltiyle giydirir. felt.gdshader uniform'ları vec3 →
## Color DEĞİL Vector3 geçilir (Color vec3'e sessizce uygulanmaz → felt temasız kalırdı).
func style_felt(rect: ColorRect) -> void:
	var t := current()
	var s := salon_at(int(t.get("salon", 0)))
	if ResourceLoader.exists("res://shaders/felt.gdshader"):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/felt.gdshader")
		m.set_shader_parameter("top_col", _v3(String(t["felt_top"])))
		m.set_shader_parameter("bot_col", _v3(String(t["felt_bot"])))
		m.set_shader_parameter("pattern", int(s["yuzey"]))
		m.set_shader_parameter("spot", float(s["spot"]))
		m.set_shader_parameter("vignette", float(s["vinyet"]))
		m.set_shader_parameter("light_at", s["isik"])
		rect.material = m
	else:
		rect.color = Color(String(t["felt_bot"]))

## Ana menü premium arka planı (hub_bg.gdshader, vec4 source_color → Color-native).
func style_hub_bg(rect: ColorRect) -> void:
	var t := current()
	var s := salon_at(int(t.get("salon", 0)))
	if not ResourceLoader.exists("res://shaders/hub_bg.gdshader"):
		style_felt(rect)
		return
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/hub_bg.gdshader")
	var top := Color(String(t["felt_top"]))
	m.set_shader_parameter("top_col", top)
	m.set_shader_parameter("bot_col", Color(String(t["felt_bot"])))
	m.set_shader_parameter("glow_col", top.lightened(0.5))
	m.set_shader_parameter("pattern", int(s["yuzey"]))
	# HUB IŞIĞI FELTTEN GÜÇLÜDÜR (0.42 / 0.55 taban). Salonun ışık karakterini
	# ORAN olarak taşırız, mutlak değer olarak değil; sonra kelepçelenir çünkü
	# Kadife (spot 0.18) doğrudan taşınsa hub başlığın ardını beyaza yıkardı.
	m.set_shader_parameter("spot", clampf(0.42 * float(s["spot"]) / 0.07, 0.20, 0.62))
	m.set_shader_parameter("vignette", clampf(0.55 * float(s["vinyet"]) / 0.42, 0.35, 0.72))
	rect.material = m

## Isıl parıltı (parçacık/vurgu) rengi — feltin aydınlatılmış tonu.
func glow_color() -> Color:
	return Color(String(current()["felt_top"])).lightened(0.55)

func accent_color() -> Color:
	return Color(String(current()["back_accent"]))

static func _v3(hex: String) -> Vector3:
	var c := Color(hex)
	return Vector3(c.r, c.g, c.b)
