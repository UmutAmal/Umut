extends Node2D

const SIMGE_YEDEGI := preload("res://addons/umuty_engine/scripts/simge_yedegi.gd")
## Card Royale — iki ekranlı premium ana menü.
## Ekran 1: KATEGORİLER (renkli tile listesi + tema seçici).
## Ekran 2: oyun CAROUSEL'i — her oyun kapak-görseli + açıklama + OYNA; sağa/sola kaydır.
## Atmosferik temalı arka plan + süzülen parıltı her iki ekranda kalıcı. Sıfır asset.

const SAFE_AREA := preload("res://addons/umuty_engine/scripts/safe_area.gd")
const DESIGN := Vector2(720, 1280)
## Dokunma hedefi tabanı: Material 48dp ≈ 88 px (720 px taban ≈ 393 dp cihaz genişliği).
const TOUCH_MIN_PX := 88.0

const SCENES := {
	"Klondike": "res://scenes/Klondike.tscn", "FreeCell": "res://scenes/FreeCell.tscn",
	"Yukon": "res://scenes/Yukon.tscn", "Golf": "res://scenes/Golf.tscn",
	"Scorpion": "res://scenes/Scorpion.tscn", "Spider": "res://scenes/Spider.tscn",
	"Forty Thieves": "res://scenes/FortyThieves.tscn", "Canfield": "res://scenes/Canfield.tscn",
	"TriPeaks": "res://scenes/TriPeaks.tscn", "Pyramid": "res://scenes/Pyramid.tscn",
	"Hafıza Eşi": "res://scenes/Memory.tscn", "Blackjack": "res://scenes/Blackjack.tscn",
	"Kart Çifti": "res://scenes/Pairs.tscn", "Savaş": "res://scenes/War.tscn",
	"Video Poker": "res://scenes/VideoPoker.tscn", "Baccarat": "res://scenes/Baccarat.tscn",
	"Triple Match": "res://scenes/TripleMatch.tscn", "Crazy Eights": "res://scenes/CrazyEights.tscn",
	"Pişti": "res://scenes/Pisti.tscn", "Renk Kaçışı": "res://scenes/RenkKacisi.tscn",
	"Match-3 Kart": "res://scenes/Match3.tscn", "Sıra Yığını": "res://scenes/SiraYigini.tscn",
	"Hearts": "res://scenes/Hearts.tscn", "Spades": "res://scenes/Spades.tscn",
	"Batak": "res://scenes/Batak.tscn", "Gin Rummy": "res://scenes/GinRummy.tscn",
	"Yaniv": "res://scenes/Yaniv.tscn", "Casino": "res://scenes/Casino.tscn",
	"Rummy 500": "res://scenes/Rummy500.tscn", "Kule Tırmanışı": "res://scenes/KuleTirmanisi.tscn",
	"Mana Arenası": "res://scenes/Ccg.tscn", "Çanta Zindanı": "res://scenes/CantaZindani.tscn",
	"Euchre": "res://scenes/Euchre.tscn", "King": "res://scenes/King.tscn",
	"Texas Hold'em": "res://scenes/Holdem.tscn", "On Aşama": "res://scenes/OnAsama.tscn",
	"Gölge Hırsızı": "res://scenes/GolgeHirsizi.tscn", "Göktaşı Seferi": "res://scenes/GoktasiSeferi.tscn",
	"Kaçak Sefer": "res://scenes/RogueAdv.tscn", "Üç Yalan": "res://scenes/IndiesLies.tscn",
	"Korsan Destesi": "res://scenes/Pirates.tscn", "Sıra Düellosu": "res://scenes/SiraDuellosu.tscn",
	"Canavar Arenası": "res://scenes/CanavarArenasi.tscn", "Diyar Büyücüleri": "res://scenes/DiyarBuyuculeri.tscn",
	"Enerji Ustaları": "res://scenes/EnerjiUstalari.tscn", "Gizem Yolu": "res://scenes/GizemYolu.tscn",
	"Zindan Izgarası": "res://scenes/DungeonCards.tscn", "Kalkan Destesi": "res://scenes/Guardians.tscn",
	"As Yukarı": "res://scenes/AsYukari.tscn",
	"Kuşatılmış Kale": "res://scenes/KusatilmisKale.tscn",
	"Güzel Lucie": "res://scenes/GuzelLucie.tscn",
	"Boşluklar": "res://scenes/Bosluklar.tscn",
	"Budala": "res://scenes/Budala.tscn",
	"Scopa": "res://scenes/Scopa.tscn",
	"Krible": "res://scenes/Krible.tscn",
	"Kanasta": "res://scenes/Kanasta.tscn",
}

const DESC := {
	"Budala": "Saldır, savun, kartları yak. Elinde kart kalan son kişi kaybeder.",
	"Scopa": "Attığın kartın değeri masadaki toplama eşitse hepsini al. 11 puana koş.",
	"Krible": "15'ler, çiftler, diziler — aynı el üç kez sayılır. 121 puana ilk ulaşan.",
	"Kanasta": "Yedi kartlık perler kur. İki kanasta olmadan elini bitiremezsin.",
	"As Yukarı": "Temel yok — kartları at. Aynı takımın büyüğü küçüğü siler.",
	"Kuşatılmış Kale": "Deste yok, şans yok. Kırk sekiz kart açık; sıralama sende.",
	"Güzel Lucie": "On sekiz yelpaze, takımına göre diz. Tıkanınca iki kez karıştır.",
	"Boşluklar": "Dört boşluk, tek doğru kart. Her satırı 2'den papaza diz.",
	"Klondike": "Klasik tek-el solitaire. Renk sırasına diz, dört temeli tamamla.",
	"Spider": "Sekiz sütun. Aynı takımdan K'dan A'ya dizileri topla.",
	"FreeCell": "Tüm kartlar açık, dört boş hücre. Neredeyse her dağıtım çözülür.",
	"Pyramid": "Piramidi erit: toplamı 13 eden kart çiftlerini kaldır.",
	"TriPeaks": "Üç tepe. Bir üstü ya da altı olan kartları zincirle süpür.",
	"Golf": "Tek vuruşla masayı temizle. Sıralı kartları zincirle.",
	"Yukon": "Klondike'ın cesur akrabası — kapalıların üstündeki grupları bile taşı.",
	"Forty Thieves": "İki deste, iki sıra. Sabır isteyen zorlu klasik.",
	"Canfield": "Rezervden beslen, temelleri kur. Hızlı ve bağımlılık yapan.",
	"Scorpion": "Örümceğin akrabası. Kapalılar arasından K–A dizileri çıkar.",
	"Hafıza Eşi": "Kapalı kartları çevir, eşleri bul. Hafızanı sına.",
	"Triple Match": "Üçlü eşleştir. Katmanları temizle, kombolar yap.",
	"Match-3 Kart": "Üç veya fazlasını hizala, tahtayı patlat.",
	"Kart Çifti": "Hızlı çift bulma. Zamana karşı reflekslerin.",
	"Hearts": "Kupa toplama! En az ceza puanı kazandırır — ya da ayı vur.",
	"Spades": "Maça koz. İhalede söz verdiğin el sayısını tuttur.",
	"Euchre": "Dört kişilik hızlı koz oyunu. Ortağınla yarış.",
	"Pişti": "Türk klasiği. 10 ve valeye dikkat, pişti yakala.",
	"Batak": "Koz maça. İhale ver, elleri topla, sözünü tut.",
	"King": "On el, on farklı ceza. En düşük toplam kazanır.",
	"Yaniv": "Elini 7'nin altına indir, 'Yaniv!' de. Blöf riskli.",
	"Casino": "Masadaki kartları yakala, build yap, puan topla.",
	"Gin Rummy": "Setler ve diziler kur, elini kapat. Klasik rummy.",
	"Rummy 500": "Diziler ve gruplarla 500 puana ilk ulaşan kazanır.",
	"Kule Tırmanışı": "Kule tırman, desteni büyüt. Her savaş yeni kartlar.",
	"Çanta Zindanı": "Tek zindan ızgarası. Kartlarını akıllıca oyna, hayatta kal.",
	"Gölge Hırsızı": "Gölgelerde ilerle, muhafızları atlat, hazineyi çal.",
	"Göktaşı Seferi": "6 düşmanlık gauntlet. Kazandıkça deste güçlensin.",
	"Kaçak Sefer": "Deste kur, canavarları devir, patronla yüzleş.",
	"Üç Yalan": "Kahraman seç, kombolar kur, kaderi bük.",
	"Korsan Destesi": "Korsan roguelike. Ganimet topla, mürettebatını yönet.",
	"Mana Arenası": "Mana harca, minyon çağır, rakip kahramanı devir.",
	"Sıra Düellosu": "Sıra sıra saldır ve savun. Nexus'u koru.",
	"Canavar Arenası": "Canavar çağır, tuzak kur, can puanını sıfırla.",
	"Diyar Büyücüleri": "Arazi bas, büyü yap, kudretli yaratıklar çağır.",
	"Enerji Ustaları": "Enerji bağla, evrimleş, rakibi bayılt.",
	"Gizem Yolu": "Şeritleri savun, birim çağır, dalgaları püskürt.",
	"Zindan Izgarası": "Koridora tuzak kur, canavarları üsse varmadan durdur.",
	"Kalkan Destesi": "Kuleler diz, odak ateşiyle akını kes.",
	"Blackjack": "21'e en yakın ol, kasayı geç. Kumarhane klasiği.",
	"Video Poker": "Beş kart çek, en iyi poker elini tut, öde.",
	"Texas Hold'em": "İki gizli, beş ortak kart. Blöf ve strateji.",
	"Baccarat": "Oyuncu mu banker mi? En yalın kumarhane oyunu.",
	"Savaş": "En yüksek kart kazanır. Savaşta şansını dene.",
	"Crazy Eights": "Renk ya da sayı uydur, elini ilk bitir. Renk-atma oyunlarının atası.",
	"Renk Kaçışı": "Renk-sayı eşle, +2/+4 fırlat, son kartta seslen.",
	"Sıra Yığını": "Sıralı yığınları temizle, stok desteni ilk bitir.",
	"On Aşama": "On aşamayı sırayla tamamla. Setler ve diziler yarışı.",
}

## Oyun-başına kapak motifi. Kart oyunları → o oyunu çağrıştıran GERÇEK kartlar [rütbe,takım]
## (S0 H1 D2 C3). Savaş oyunları → dramatik emblem ikonu.
const COVER := {
	"Budala": {"cards": [[1, 0], [13, 1], [6, 2]]},
	"Scopa": {"cards": [[7, 2], [5, 1], [3, 0]]},
	"Krible": {"cards": [[5, 1], [5, 2], [11, 0]]},
	"Kanasta": {"cards": [[2, 1], [3, 1], [1, 3]]},
	"As Yukarı": {"cards": [[1, 0], [1, 1], [1, 3]]},
	"Kuşatılmış Kale": {"cards": [[13, 0], [1, 3], [12, 2]]},
	"Güzel Lucie": {"cards": [[11, 1], [10, 1], [9, 1]]},
	"Boşluklar": {"cards": [[2, 2], [3, 2], [4, 2]]},
	"Klondike": {"cards": [[13, 0], [12, 1], [11, 3]]},
	"Spider": {"cards": [[13, 0], [12, 0], [11, 0]]},
	"FreeCell": {"cards": [[1, 0], [1, 1], [1, 2], [1, 3]]},
	"Pyramid": {"cards": [[6, 1], [7, 0], [13, 2]]},
	"TriPeaks": {"cards": [[13, 0], [1, 1], [13, 2]]},
	"Golf": {"cards": [[7, 1], [8, 0], [9, 2]]},
	"Yukon": {"cards": [[13, 2], [12, 3], [11, 1]]},
	"Forty Thieves": {"cards": [[13, 0], [13, 1], [13, 2], [13, 3]]},
	"Canfield": {"cards": [[1, 2], [2, 2], [3, 2]]},
	"Scorpion": {"cards": [[13, 3], [12, 2], [11, 0]]},
	"Hafıza Eşi": {"cards": [[12, 1], [12, 1]]},
	"Triple Match": {"cards": [[7, 1], [7, 0], [7, 2]]},
	"Match-3 Kart": {"cards": [[9, 1], [9, 0], [9, 2]]},
	"Kart Çifti": {"cards": [[12, 1], [12, 2]]},
	"Hearts": {"cards": [[12, 0], [1, 1]]},
	"Spades": {"cards": [[1, 0], [13, 0]]},
	"Euchre": {"cards": [[11, 0], [11, 3]]},
	"Pişti": {"cards": [[10, 2], [11, 1]]},
	"Batak": {"cards": [[1, 0], [13, 0], [12, 0]]},
	"King": {"cards": [[13, 1], [13, 0]]},
	"Yaniv": {"cards": [[1, 2], [2, 3], [3, 1]]},
	"Casino": {"cards": [[1, 0], [10, 2]]},
	"Gin Rummy": {"cards": [[7, 1], [8, 1], [9, 1]]},
	"Rummy 500": {"cards": [[5, 3], [5, 2], [5, 1]]},
	"Blackjack": {"cards": [[1, 0], [13, 1]]},
	"Video Poker": {"cards": [[10, 1], [11, 1], [12, 1], [13, 1], [1, 1]]},
	"Texas Hold'em": {"cards": [[1, 0], [1, 2]]},
	"Baccarat": {"cards": [[9, 1], [13, 0]]},
	"Savaş": {"cards": [[1, 0], [13, 1]]},
	"Crazy Eights": {"cards": [[8, 1], [8, 0]]},
	"Renk Kaçışı": {"cards": [[13, 2], [13, 1]]},
	"Sıra Yığını": {"cards": [[1, 3], [2, 3], [3, 3]]},
	"On Aşama": {"cards": [[10, 1], [10, 0], [10, 2]]},
	"Kule Tırmanışı": {"emblem": "tower"}, "Çanta Zindanı": {"emblem": "skull"},
	"Gölge Hırsızı": {"emblem": "eye"}, "Göktaşı Seferi": {"emblem": "rocket"},
	"Kaçak Sefer": {"emblem": "sword"}, "Üç Yalan": {"emblem": "aura"},
	"Korsan Destesi": {"emblem": "gun"}, "Mana Arenası": {"emblem": "flame"},
	"Sıra Düellosu": {"emblem": "bolt"}, "Canavar Arenası": {"emblem": "eye"},
	"Diyar Büyücüleri": {"emblem": "aura"}, "Enerji Ustaları": {"emblem": "bolt"},
	"Gizem Yolu": {"emblem": "tower"}, "Zindan Izgarası": {"emblem": "skull"},
	"Kalkan Destesi": {"emblem": "shield"},
}

## ── KATEGORİ VURGULARI TEK AİLEYE ALINDI (2026-11-11) ────────────────────
##
## Yedi kategori rengi ayrı ayrı seçilmişti ve HSV'de dağınıktı:
## doygunluk 0,57–0,82 · parlaklık 0,64–0,88 (ikisinde de 0,24 fark). Göz
## bunu "yedi ayrı karar" diye okur, "bir sistem" diye değil — sahibinin
## sorduğu bütünlük tam olarak budur. TON değişmedi (kategori kimliği
## renkte yaşıyor); yalnız doygunluk 0,72 ve parlaklık 0,78'de eşitlendi.
##
## KONTRAST ÖNCE ÖLÇÜLDÜ: döşeme başlıkları beyaz ve bugünkü oranlar
## 5,53–10,45:1. Parlaklığı 0,78'de sabitlemek en parlak ikisini (Casual
## 0,85 · Deck Builder 0,88) KOYULAŞTIRIR, en koyu ikisini (Solitaire 0,64 ·
## Kule Savunma 0,66) açar; hiçbiri WCAG AA eşiğinin (4,5) altına inmez.
## Değişiklik sonrası yeniden ölçüldü.
const CATS := [
	{"cat": "Klasik Solitaire", "accent": "#38C76F", "icon": "shield", "games": [
		"Klondike", "Spider", "FreeCell", "Pyramid", "TriPeaks",
		"Golf", "Yukon", "Forty Thieves", "Canfield", "Scorpion",
		"As Yukarı",
		"Kuşatılmış Kale",
		"Güzel Lucie"]},
	{"cat": "Eşleştirme / Bulmaca", "accent": "#8738C7", "icon": "aura", "games": [
		"Hafıza Eşi", "Triple Match", "Match-3 Kart", "Kart Çifti",
		"Boşluklar"]},
	{"cat": "Strateji", "accent": "#3883C7", "icon": "crown", "games": [
		"Hearts", "Spades", "Euchre", "Pişti", "Batak", "King",
		"Yaniv", "Casino", "Gin Rummy", "Rummy 500",
		"Budala", "Scopa", "Krible", "Kanasta"]},
	{"cat": "Deck Builder / Roguelike", "accent": "#C76B38", "icon": "flame", "games": [
		"Kule Tırmanışı", "Çanta Zindanı", "Gölge Hırsızı", "Göktaşı Seferi",
		"Kaçak Sefer", "Üç Yalan", "Korsan Destesi"]},
	{"cat": "Kart Savaşı (CCG)", "accent": "#C74538", "icon": "sword", "games": [
		"Mana Arenası", "Sıra Düellosu", "Canavar Arenası",
		"Diyar Büyücüleri", "Enerji Ustaları"]},
	{"cat": "Kule Savunma + Kart", "accent": "#38C7B8", "icon": "tower", "games": [
		"Gizem Yolu", "Zindan Izgarası", "Kalkan Destesi"]},
	{"cat": "Casual", "accent": "#C79538", "icon": "coin", "games": [
		"Blackjack", "Video Poker", "Texas Hold'em", "Baccarat", "Savaş",
		"Crazy Eights", "Renk Kaçışı", "Sıra Yığını", "On Aşama"]},
]

var _ui_font: Font
var _t := 0.0
var _title: Label
var _content: Node2D          # ekran-özel içerik (kategoriler / carousel)
## Çentik / ana ekran çubuğu payı (sol, üst, sağ, alt — tuval birimi).
## iPhone 18 Pro / iOS 27'de ölçüldü: dikeyde üst 111.0, alt 60.9.
var _guvenli := Vector4.ZERO
## ── TABLET: TASARIM ŞERİDİ ORTALANIR ───────────────────────────────────────
## Tasarım kutusu 720 geniş ve gerdirme `expand`. Telefonda görüntü alanı da
## 720 geniş kalır (oran daha uzun), ama İPAD'DE 4:3 olduğu için alan ~966
## birime çıkıyor. Ölçüldü (iPad Pro 13" / iOS 27): içerik 720 birimlik
## şeritte SOLA yapışık duruyor, sağda ~246 birim boş kalıyordu — üstelik
## zemin `DESIGN.x` genişliğinde olduğu için o bant SİMSİYAHTI ve tema
## pilleri siyahın üstünde havada duruyordu.
## Şerit ortalanır; zemin gerçek genişliği kaplar.
var _yatay_orta := 0.0
var _kilit_lbl: Label = null
## Başlığın ölçülen altı (tasarım birimi, çentik payı HARİÇ — `_content` zaten
## o payı taşıyor). Alt başlık / tema satırı / liste buradan türetilir.
var _ust_blok := 108.0

# carousel durumu
var _in_carousel := false
var _cat_idx := 0
var _game_idx := 0
var _holder: Node2D
var _dots: Array = []
var _card_w := 560.0
var _step := 478.0          # < card_w → komşular kenardan görünür (cover-flow peek)
var _drag_active := false
var _drag_start := 0.0
var _holder_base := 0.0
var _htween: Tween          # aktif holder animasyonu (giriş/snap) — yenisinden önce öldürülür

func _ready() -> void:
	# ── SİMGE YEDEĞİ ────────────────────────────────────────────────────
	# Android 15+ renkli emoji yazı tipini Godot çizemiyor; simgeler
	# ekranda SESSİZCE kayboluyor. Pakete konan tek-renk simge yüzü her
	# yazı tipine yedek olarak bağlanır. (bkz. simge_yedegi.gd)
	SIMGE_YEDEGI.kur()
	# ── TİPOGRAFİ ÖLÇEĞİ BAĞLANIR ───────────────────────────────────────
	# Değerler `UiKit.PUNTO` sabitiyle BİREBİR aynı, yani bu satır tek pikseli
	# değiştirmez; kattığı şey ölçeğin oyun başına DEĞİŞTİRİLEBİLİR olması.
	# Kaynak atanmayan bir sahne sabitle çalışmaya devam eder (`_punto` düşer),
	# bu yüzden kısmi bağlama güvenlidir.
	# Palet 2026-10-30'da bu iki oyun için de üretildi. Kapsamı DAR ve
	# bilinir: `UiKit` paleti yalnız ikincil düğmede, perde/gölge/kontur
	# ve pasif düğme yüzeyinde okur. Tema kataloğu (THEMES) dokunulmaz.
	UiKit.palet = load("res://assets/palet.tres")
	UiKit.tipografi = load("res://assets/tipografi.tres")
	Hareket.etkin = load("res://assets/hareket.tres")
	_ui_font = _weighted("res://assets/fonts/spacegrotesk/SpaceGrotesk.ttf", 640)
	_guvenli = SAFE_AREA.paylar(self)
	_yatay_orta = maxf(0.0, (get_viewport().get_visible_rect().size.x - DESIGN.x) * 0.5)
	_build_bg()
	_build_sparkles()
	_build_persistent_header()
	_content = Node2D.new()
	# Başlık ve tüm ekran içeriği çentiğin altından başlar. Zemin ve parıltılar
	# KAYDIRILMAZ — onlar ekranın tamamını boyamalı, yoksa üstte boş bant kalır.
	_content.position = Vector2(_yatay_orta, _guvenli.y)
	add_child(_content)
	RoyaleShell.attach(self, "")        # ⚙ ayarlar/krediler menüde de erişilebilir
	AudioBus.play_family("casual")      # hub = caz lounge teması
	show_categories()

func total_games() -> int:
	var n := 0
	for c in CATS:
		n += (c["games"] as Array).size()
	return n

# ---- atmospheric background + sparkles (persistent) ----

func _build_bg() -> void:
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	# ── ZEMİN TASARIM KUTUSUNA DEĞİL EKRANA GÖRE ───────────────────────────
	# `r.size = DESIGN` çapaların hesabını EZİYORDU: zemin 1280 tasarım
	# biriminde bitiyor, gerdirme `expand` olduğu için 18.5:9 telefonda görüntü
	# alanı ~1480 birim ve ALTTAKİ FARK HİÇ BOYANMIYORDU.
	#
	# CİHAZDA ÖLÇÜLDÜ (1080×2220): yeşil zemin tasarım birimi 1279'da bitiyor
	# (= DESIGN.y), ekranın alt **%13,6'sı** boyasız koyu bant olarak kalıyor.
	# Bu, `_alt_yazi`de görülen tuzağın aynısı: çapa varken `size` atamak.
	# GENİŞLİK DE GERÇEK ALANDAN. Yükseklik bir kez düzeltilmişti (yukarıdaki
	# not), genişlik `DESIGN.x`te kalmıştı; telefonda ikisi eşit olduğu için
	# hiç görünmedi, iPad'de sağda simsiyah bir bant olarak çıktı.
	var _va := get_viewport().get_visible_rect().size
	r.size = Vector2(maxf(DESIGN.x, _va.x), maxf(DESIGN.y, _va.y))
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ThemeStore.style_hub_bg(r)
	add_child(r)

func _build_sparkles() -> void:
	var glow := ThemeStore.glow_color()
	_sparkle_layer(20, 7.0, Vector2(3.0, 6.0), Color(glow.r, glow.g, glow.b, 0.45), -16.0)
	_sparkle_layer(28, 5.0, Vector2(1.5, 3.5), Color(1.0, 0.94, 0.72, 0.65), -28.0)

func _sparkle_layer(amount: int, life: float, scale_rng: Vector2, col: Color, rise: float) -> void:
	var p := CPUParticles2D.new()
	p.position = Vector2(360, 700)
	p.amount = amount
	p.lifetime = life
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(380, 640)
	p.gravity = Vector2(0, rise)
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 12.0
	p.scale_amount_min = scale_rng.x
	p.scale_amount_max = scale_rng.y
	p.color = col
	var g := Gradient.new()
	g.set_color(0, Color(col.r, col.g, col.b, 0.0))
	g.set_color(1, Color(col.r, col.g, col.b, 0.0))
	g.add_point(0.5, col)
	p.color_ramp = g
	p.z_index = 1
	add_child(p)

func _build_persistent_header() -> void:
	_title = Label.new()
	_title.text = "CARD ROYALE"
	_title.size = Vector2(DESIGN.x, 80)
	_title.position = Vector2(_yatay_orta, 40 + _guvenli.y)
	_title.pivot_offset = Vector2(DESIGN.x * 0.5, 40)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 58)
	# ── ÜST BLOK ARTIK ÖLÇÜLEN YÜKSEKLİKTEN TÜRETİLİYOR ────────────────────
	# Alt başlık, tema pilleri ve liste y=108/150/200/250 diye SABİT yazılmıştı.
	# 58 puntoluk başlığın gerçek satır yüksekliği yazı tipine bağlı ve kutuya
	# (80) sığmıyor: iOS karesinde "CARD ROYALE" ile "TÜM KART OYUNLARI · 56
	# OYUN" iç içe geçmiş görünüyordu. Sabiti 128'e itmek de işe yaramadı,
	# bu sefer alt başlık TEMA PİLLERİNİN altında kaldı — sabit sayı, sabit
	# sayıyla kavga eder.
	# Ölçüp türetmek üçünü birden çözer ve yazı tipi değişirse kendini düzeltir.
	var _bf: Font = _ui_font if _ui_font else ThemeDB.fallback_font
	_ust_blok = 40.0 + _bf.get_height(58) + 10.0
	_title.add_theme_color_override("font_color", Color("#FBE9C0"))
	_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	_title.add_theme_constant_override("shadow_offset_y", 5)
	_title.add_theme_color_override("font_outline_color", Color("#8A6A22"))
	_title.add_theme_constant_override("outline_size", 2)
	_title.z_index = 3
	add_child(_title)

func _process(delta: float) -> void:
	_t += delta
	if _title:
		var pulse := 0.5 + 0.5 * sin(_t * 1.6)
		_title.modulate = Color(1, 1, 1).lerp(Color(1.16, 1.09, 0.85), pulse * 0.5)
	# carousel derinlik efekti: ortadaki kart tam, yanlar küçülür+soluklaşır (sürükledikçe canlı)
	if _in_carousel and _holder != null:
		for c in _holder.get_children():
			var scx: float = _holder.position.x + c.position.x + _card_w * 0.5
			var t := clampf(absf(scx - DESIGN.x * 0.5) / _step, 0.0, 1.0)
			var s := lerpf(1.0, 0.84, t)
			c.scale = Vector2(s, s)
			c.modulate.a = lerpf(1.0, 0.42, t)

# ============================================================ CATEGORIES
func show_categories() -> void:
	_in_carousel = false
	_clear_content()
	# Üst blok ölçülen başlık yüksekliğinden türetiliyor (bkz.
	# `_build_persistent_header`). Aradaki 42/92/142 boşlukları özgün
	# 108/150/200/250 düzeninin birebir aynısı.
	var sub := _label(tr("TÜM KART OYUNLARI · %d OYUN") % total_games(), _ust_blok, 22, Color("#CFE6C6"))
	_content.add_child(sub)
	# ── BÖLÜM İLERLEMESİ + SIRADAKİ OYUN ────────────────────────────────
	# Hub 56 oyunu tek ızgarada gösteriyordu: sıralama yok, ilerleme yok,
	# bitiş yok. Oyuncu ilk birkaç oyunu oynayıp kalanı "daha var" diye
	# erteliyordu. Bu satır "sırada ne var" sorusunun tek cevabını verir
	# (bkz. systems/bolum.gd künyesi).
	var bl: Dictionary = BOLUM.toplam(Save)
	var sirada: String = BOLUM.siradaki(Save)
	if int(bl["azami"]) > 0:
		var ilerleme := _label(
			tr("BÖLÜM İLERLEMESİ · %d/%d ★") % [int(bl["yildiz"]), int(bl["azami"])],
			_ust_blok + 34.0, 20, Color("#FBE9C0"))
		_content.add_child(ilerleme)
	if sirada != "":
		var ad := _oyun_adi(sirada)
		var sonraki := _label(tr("SIRADAKİ: %s") % ad, _ust_blok + 62.0, 20, Color("#9FE0B0"))
		_content.add_child(sonraki)
	_build_theme_row()
	# kategori tile listesi (kaydırılabilir)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(28, _ust_blok + 142.0)
	# ── LİSTE GERÇEK EKRAN YÜKSEKLİĞİNİ KULLANIR ───────────────────────────
	# `DESIGN.y` (1280) TASARIM KUTUSUDUR. Gerdirme `canvas_items` + `expand`
	# olduğu için 18.5:9 bir telefonda görüntü alanı ~1480 TASARIM BİRİMİ olur.
	# Liste 1280'e göre boyutlanınca 1256'da bitiyor ve altında ~%15 boş alan
	# kalıyordu (cihazda koyu bir bant olarak görülüyor). Aynı kök `solitaire_view`
	# HUD'unda da vardı.
	#
	# Gerçek yükseklikten türetilince uzun telefonlarda daha çok kategori
	# kaydırmadan görünür; 16:9'da değer 1280'e eşit olur ve davranış korunur.
	var _gercek_h: float = maxf(DESIGN.y, get_viewport().get_visible_rect().size.y)
	# `_content` zaten üst payı kadar aşağıda; liste hem o payı hem de alttaki
	# ana ekran çubuğunu düşmeli, yoksa son kategori çubuğun altında kalır.
	scroll.size = Vector2(DESIGN.x - 56,
		_gercek_h - (_ust_blok + 142.0) - 24.0 - _guvenli.y - _guvenli.w)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_content.add_child(scroll)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(DESIGN.x - 56, 0)
	col.add_theme_constant_override("separation", 14)
	scroll.add_child(col)
	# ── YEDİ KATEGORİ UZUN TELEFONU DOLDURMUYORDU ──────────────────────────
	# Kaydırma alanı gerçek yüksekliği kullanıyor (yukarıdaki not), ama YEDİ
	# döşeme × (116 + 14) = 910 birim; 20:9 bir telefonda alan ~1206 birim.
	# Aradaki ~300 birim boş koyu bant olarak kalıyordu (cihazda görüldü,
	# 1080×2400). Liste kaydırılabilir olduğu için kusur "içerik eksik" değil
	# "yerleşim uzun ekranı kullanmıyor".
	#
	# Döşeme boyu alandan türetiliyor: yedi tanesi alanı doldurana kadar
	# büyüyor, üst sınır 168 (daha büyüğü "az içerik, iri düğme" hissi verir).
	# 16:9'da hesap 116'yı verir ve eski davranış korunur.
	var _alan: float = scroll.size.y
	var _ara := 14.0
	var _boy: float = clampf((_alan - _ara * (CATS.size() - 1)) / float(CATS.size()),
		116.0, 168.0)
	for i in CATS.size():
		col.add_child(_cat_tile(i, _boy))
	_fade_in_content()

func _cat_tile(i: int, boy := 116.0) -> Control:
	var entry: Dictionary = CATS[i]
	var accent := Color(String(entry["accent"]))
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, boy)
	var st := StyleBoxFlat.new()
	# KONTRAST (WCAG 2.1 AA, 4.5:1 normal metin) — ÖLÇÜLDÜ, tahmin değil.
	# darkened(0.18) ile beyaz başlık zemine göre yalnız 3.2–4.5:1 çıkıyordu; en kötüsü
	# "Casual" altını (#D9A441) 3.0:1. Beyaz metin için zemin bağıl parlaklığı ≤ 0.183
	# olmalı; yedi aksanın hepsini geçiren en küçük ortak katsayı 0.40 (başlık ≥ 5.5:1).
	# Ton korunur — yalnız derinleşir; 0.45+ kategori kimliğini soldurmaya başlıyordu.
	st.bg_color = accent.darkened(0.40)
	st.set_corner_radius_all(20)
	st.border_color = accent.lightened(0.25)
	st.set_border_width_all(2)
	st.shadow_color = Color(0, 0, 0, 0.35)
	st.shadow_size = 6
	st.shadow_offset = Vector2(0, 4)
	st.content_margin_left = 20
	var hov := st.duplicate()
	# üzerine gelince belirgin ama hâlâ kontrastlı kalsın (0.05 çok açıktı → 2.8:1)
	hov.bg_color = accent.darkened(0.30)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("pressed", st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func(): show_carousel(i))
	# derinlik: üst gloss + sağda faint ikon filigranı
	var deco := _TileDraw.new()
	deco.accent = accent
	deco.icon = String(entry["icon"])
	deco.tsize = Vector2(DESIGN.x - 56, 116)
	b.add_child(deco)
	# içerik: ikon rozeti + metin (overlay draw)
	var badge := _BadgeDraw.new()
	badge.icon = String(entry["icon"])
	badge.accent = accent.lightened(0.15)
	badge.dia = 66.0
	badge.position = Vector2(26, 25)
	b.add_child(badge)
	var nm := _label(tr(String(entry["cat"])).to_upper(), 26, 27, Color("#FFFDF4"))
	nm.position = Vector2(112, 26); nm.size = Vector2(DESIGN.x - 220, 34)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_child(nm)
	# lightened(0.5) zemine göre yalnız 2.2–3.3:1 veriyordu (ölçüldü) — sayfadaki en
	# düşük kontrastlı metindi. 0.78 tonu korur ve yeni zeminde ≥ 4.7:1 sağlar.
	var cnt := _label(tr("%d oyun  ›") % (entry["games"] as Array).size(), 66, 21, accent.lightened(0.78))
	cnt.position = Vector2(112, 64); cnt.size = Vector2(DESIGN.x - 220, 30)
	cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_child(cnt)
	return b

# ============================================================ CAROUSEL
func show_carousel(cat_idx: int) -> void:
	_cat_idx = cat_idx
	_game_idx = 0
	_in_carousel = true
	_clear_content()
	var entry: Dictionary = CATS[cat_idx]
	var accent := Color(String(entry["accent"]))
	# geri butonu
	var back := Button.new()
	back.text = tr("‹ KATEGORİLER")
	# ── GERİ DÜĞMESİ BAŞLIĞIN ALTINA BİNİYORDU ─────────────────────────────
	# y=108 sabitti; 58 puntoluk başlığın harfleri ~119'a kadar iniyor. Cihaz
	# karesinde "‹ KATEGORİLER" hapının üstü "CARD ROYALE"in alt kenarını
	# kesiyordu. Kategori ekranındaki alt başlıkla aynı kusur, aynı çözüm:
	# ölçülen başlık altından (`_ust_blok`) türet.
	back.position = Vector2(24, _ust_blok)
	back.size = Vector2(280, 56)
	back.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
	back.add_theme_color_override("font_color", Color("#EAF2E6"))
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(0, 0, 0, 0.28)
	bst.set_corner_radius_all(14)
	bst.border_color = Color(1, 1, 1, 0.12)
	bst.set_border_width_all(1)
	back.add_theme_stylebox_override("normal", bst)
	back.add_theme_stylebox_override("hover", bst)
	back.add_theme_stylebox_override("pressed", bst)
	back.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	back.pressed.connect(func(): show_categories())
	_content.add_child(back)
	var chead := _label(tr(String(entry["cat"])).to_upper(), _ust_blok + 60.0, 26, accent.lightened(0.4))
	_content.add_child(chead)
	# carousel kartları
	_holder = Node2D.new()
	_holder.position = Vector2(_holder_x(0), 0)
	_content.add_child(_holder)
	var games: Array = entry["games"]
	for i in games.size():
		var card := _game_card(String(games[i]), accent)
		card.position = Vector2(i * _step, 232)
		_holder.add_child(card)
	# sayfa noktaları
	_dots = []
	var n := games.size()
	var dw := 14.0
	var dgap := 12.0
	var x0 := (DESIGN.x - (n * dw + (n - 1) * dgap)) * 0.5
	for i in n:
		var d := _DotDraw.new()
		d.position = Vector2(x0 + i * (dw + dgap), 1090)
		d.accent = accent
		d.on = i == 0
		_dots.append(d)
		_content.add_child(d)
	var hint := _label("‹ kaydır ›", 1120, 20, Color(1, 1, 1, 0.4))
	_content.add_child(hint)
	# giriş: hafif kayma + ekran fade
	_holder.position.x = _holder_x(0) + 60.0
	_htween = _holder.create_tween()
	_htween.tween_property(_holder, "position:x", _holder_x(0), Hareket.sure("tasima")) \
		.set_trans(Hareket.gecis("tasima")).set_ease(Hareket.yumusama("tasima"))
	_fade_in_content()

func _holder_x(idx: int) -> float:
	return (DESIGN.x - _card_w) * 0.5 - idx * _step

## Bir oyun için kapak-kartı: aksan gradyan + büyük emblem + isim + açıklama + OYNA.

const MASTERY := preload("res://scripts/systems/mastery.gd")
const BOLUM := preload("res://scripts/systems/bolum.gd")

## Hub'daki görünen ad → kayıt anahtarı. `game_key()` oyun sahnesinde tanımlı
## ama hub sahneyi açmadan okuyamaz; ad ASCII'ye indirgenir.
##
## TÜRKÇE KÜÇÜK HARF TUZAĞI: `"KLONDİKE".to_lower()` = "klondi̇ke"
## (i + birleşen nokta) ≠ "klondike". Bu depoda tam bu hata yaşandı ve
## bütün oyunlar yanlış müzik ailesini almıştı. Bu yüzden dönüşüm elle
## yapılıyor.
## Oyunun KENDİ kaydettiği anahtar döşeme adından türetilenden farklıysa
## burada yazar. Tek kalem: "Kart Çifti" döşemesi `pairs` yazıyor (sahne ve
## klasör adı İngilizce kalmış), yani türetilen `kartcifti` hiçbir şey okumaz.
## Harita BOŞ KALMALI — yeni kalem eklemek yerine oyunun anahtarını hizalamak
## tercih edilir; burası yalnız geriye dönük kayıt uyumu için var.
## ⚠ GÖRÜNEN AD → KAYIT ANAHTARI İSTİSNALARI.
##
## Normal yol: anahtar, oyunun TÜRKÇE görünen adından türüyor
## (`MASTERY.anahtar("Hafıza Eşi")` → "hafizaesi"). Ama bazı oyun
## görünümleri kendi *_wins anahtarını İNGİLİZCE kimlikle yazıyor
## (`memory_wins`, `pirates_wins` …). İkisi eşleşmeyince `MASTERY.ozet()`
## her zaman "" dönüyor ve **hub kartında ustalık satırı HİÇ çizilmiyor** —
## oyuncu o oyunu kaç kez kazanırsa kazansın.
##
## Ölçüldü (2026-11-22): on bir görünüm `*_wins` yazıyor, BEŞİ uyumlu,
## ALTISI değil. Eşleşmeyen altısı aşağıda. Kusurun adı deponun
## künyesinde var: okunan ama yazılmayan anahtar
## (`umuty-olu-kayit-anahtari`) — bu, onun ters yönü: YAZILAN ama
## OKUNMAYAN anahtar. Maliyet ödenir, karşılığı alınmaz.
##
## ⚠ ÇÖZÜM NEDEN BURADA, GÖRÜNÜMLERDE DEĞİL: görünümlerin yazdığı anahtarı
## değiştirmek, oyuncuların DİSKTEKİ kayıtlı zaferlerini sıfırlardı.
## Eşleme tablosu kaydı korur.
const ANAHTAR_ISTISNA := {
	"Kart Çifti": "pairs",
	"Hafıza Eşi": "memory",
	"Kaçak Sefer": "rogueadv",
	"Üç Yalan": "indieslies",
	"Korsan Destesi": "pirates",
	"Zindan Izgarası": "dungeoncards",
	"Kalkan Destesi": "guardians",
}

func _oyun_anahtari(game: String) -> String:
	if ANAHTAR_ISTISNA.has(game):
		return String(ANAHTAR_ISTISNA[game])
	# Normalleştirme `mastery.gd`de TEK yerde duruyor (künyesi orada):
	# iki kopya er geç ayrışır ve ayrıştığında kayıt sessizce ölür.
	return MASTERY.anahtar(game)


## Anahtardan görünen ada ters arama. `SCENES` tablosu ad → sahne tutar;
## burada ters yön gerekir çünkü `Bolum.siradaki()` anahtar döner.
## Eşleşme bulunamazsa anahtarın kendisi gösterilir — boş satır çizilmez.
func _oyun_adi(anahtar: String) -> String:
	for ad in SCENES.keys():
		if _oyun_anahtari(str(ad)) == anahtar:
			return str(ad)
	return anahtar


func _game_card(game: String, accent: Color) -> Control:
	var card := Control.new()
	card.custom_minimum_size = Vector2(_card_w, 820)
	card.size = Vector2(_card_w, 820)
	card.pivot_offset = Vector2(_card_w * 0.5, 410.0)   # derinlik efekti merkezden ölçeklensin
	# görsel kapak: panel + oyuna-özel motif (gerçek kartlar / emblem)
	var art := _CoverPanel.new()
	art.accent = accent
	art.size = Vector2(_card_w, 820)
	card.add_child(art)
	var motif: Dictionary = COVER.get(game, {})
	if motif.has("cards"):
		_fan_real_cards(card, motif["cards"], Vector2(_card_w * 0.5, 218))
	else:
		var em := _BattleCover.new()
		em.accent = accent
		em.icon = String(motif.get("emblem", _cat_icon()))
		em.center = Vector2(_card_w * 0.5, 218)
		em.z_index = 1
		card.add_child(em)
	# isim
	var nm := _label(game, 470, 40, Color("#FFFDF4"))
	nm.position = Vector2(30, 470); nm.size = Vector2(_card_w - 60, 60)
	card.add_child(nm)
	# açıklama (sarmalı)
	# AÇIKLAMA — RichTextLabel: Label'in minimum-boyutu uzun metinde `size`'ı EZİP genişletiyor
	# ve metin kartın dışına taşıyordu (İngilizce metinler Türkçeden uzun olduğu için görünür
	# oldu). RichTextLabel kendi dikdörtgenine göre sarar, minimum boyutu dayatmaz.
	var ds := RichTextLabel.new()
	ds.bbcode_enabled = true
	ds.fit_content = false
	ds.scroll_active = false
	ds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ds.position = Vector2(56, 540)
	ds.size = Vector2(_card_w - 112, 156)
	if _ui_font:
		ds.add_theme_font_override("normal_font", _ui_font)
	ds.add_theme_font_size_override("normal_font_size", 23)
	ds.add_theme_color_override("default_color", Color("#DCEBD6"))
	ds.text = "[center]%s[/center]" % tr(String(DESC.get(game, "")))
	card.add_child(ds)
	# ── USTALIK SATIRI — ÖLÜ VERİ GÖRÜNÜR OLDU (2026-08-20) ────────────────
	#
	# ÖLÇÜLDÜ: `solitaire_view.gd:458-465` her zaferde üç değer yazıyor
	# (`_wins`, `_best_moves`, `_best_time`) ve bu dosyada **tek bir
	# `Save.get_value` çağrısı yoktu**. 48 oyunun ilerlemesi yıllardır
	# kaydediliyor, hiçbir yerde gösterilmiyordu.
	#
	# Ölü veri, hiç veri olmamasından KÖTÜDÜR: kaydetme maliyeti ödenir,
	# karşılığı alınmaz. Aynı kalıp bibo-bash kostümlerinde de çıkmıştı.
	#
	# Hiç oynanmamış oyunda satır ÇİZİLMEZ: sıfırlarla dolu bir hub
	# ilerleme değil boşluk gösterir.
	var ust := MASTERY.ozet(Save, _oyun_anahtari(game))
	if ust != "":
		var k := MASTERY.kademe(Save, _oyun_anahtari(game))
		var ul := _label(ust, 700, 22, MASTERY.kademe_rengi(k))
		ul.position = Vector2(30, 700)
		ul.size = Vector2(_card_w - 60, 30)
		ul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(ul)
	# OYNA butonu
	var scene := String(SCENES.get(game, ""))
	var play := Button.new()
	play.text = tr("OYNA  ▶") if scene != "" else tr("YAKINDA")
	play.position = Vector2(_card_w * 0.5 - 130, 712); play.size = Vector2(260, 74)
	play.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	play.add_theme_color_override("font_color", Color("#12210F") if scene != "" else Color("#9FB59A"))
	var pst := StyleBoxFlat.new()
	pst.bg_color = accent.lightened(0.35) if scene != "" else Color(1, 1, 1, 0.06)
	pst.set_corner_radius_all(18)
	pst.border_color = Color(1, 1, 1, 0.5) if scene != "" else Color(1, 1, 1, 0.1)
	pst.set_border_width_all(2)
	pst.shadow_color = Color(0, 0, 0, 0.4)
	pst.shadow_size = 6
	play.add_theme_stylebox_override("normal", pst)
	var phov := pst.duplicate()
	phov.bg_color = accent.lightened(0.5) if scene != "" else pst.bg_color
	play.add_theme_stylebox_override("hover", phov)
	play.add_theme_stylebox_override("pressed", pst)
	play.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	# ── ⚠ TUZAK: `disabled` YUVASI BOŞ BIRAKILAMAZ (2026-10-31) ────────────
	# NEDEN VAR: `gui/theme/custom` kaydedildi ve üretilen tema AÇIK —
	# `Button/styles/disabled` bembeyaz bir kutu. "YAKINDA" döşemelerinde
	# `play.disabled = true`, yani yuva boş kalsaydı sahnesi olmayan her
	# oyunun kapağında koyu kartın ortasında beyaz bir dikdörtgen çıkardı.
	#
	# ÖLÇÜLEN İKİNCİ BULGU: `scene == ""` dalı için ZATEN soluk bir `pst`
	# yazılmış (bg 1,1,1,0.06 · kenar 1,1,1,0.1) ama o stil `normal` yuvasına
	# konuyor ve düğme kapalı olduğu için Godot NORMAL'i hiç çizmiyordu —
	# yani "YAKINDA"nın soluk görünümü bugüne dek SESSİZCE ölüydü, ekranda
	# Godot'un varsayılan kapalı kutusu duruyordu. Stil doğru yuvaya bağlanır.
	play.add_theme_stylebox_override("disabled", pst)
	play.add_theme_color_override(
		"font_disabled_color", Color("#9FB59A") if scene == "" else Color("#12210F"))
	if scene != "":
		play.pressed.connect(func() -> void: _oyunu_ac(scene))
	else:
		play.disabled = true
	card.add_child(play)
	return card

## Gerçek iskambil kartlarını yelpaze halinde kapak görseline yerleştirir (temalı, gölgeli).
func _fan_real_cards(parent: Control, cards: Array, center: Vector2) -> void:
	var n := cards.size()
	var mw := 98.0 if n <= 3 else 74.0
	var mh := mw * 1.4
	var spread := 64.0 if n <= 3 else 50.0
	var rot_step := 0.15 if n <= 3 else 0.11
	for k in n:
		var f := float(k) - float(n - 1) * 0.5
		var a := CardArt.new()
		a.size = Vector2(mw, mh)
		a.pivot_offset = Vector2(mw * 0.5, mh)
		a.rotation = f * rot_step
		a.position = Vector2(center.x - mw * 0.5 + f * spread, center.y - mh * 0.5 + absf(f) * 10.0)
		a.z_index = 1 + k
		a.set_card(PlayingCard.new(int(cards[k][0]), int(cards[k][1]), true))
		parent.add_child(a)

func _cat_icon() -> String:
	return String(CATS[_cat_idx]["icon"])

# ---- swipe input (carousel only) ----
func _input(event: InputEvent) -> void:
	if not _in_carousel or _holder == null:
		return
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if event.pressed:
			# sadece carousel bandında (y 232..1052) başlat
			if event.position.y > 220 and event.position.y < 1060:
				_drag_active = true
				_drag_start = event.position.x
				_holder_base = _holder.position.x
		else:
			if _drag_active:
				_drag_active = false
				_snap_nearest()
	elif event is InputEventScreenDrag or (event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT)):
		if _drag_active:
			_holder.position.x = _holder_base + (event.position.x - _drag_start)

func _snap_nearest() -> void:
	var n: int = (CATS[_cat_idx]["games"] as Array).size()
	var idx := int(round((_holder_x(0) - _holder.position.x) / _step))
	idx = clampi(idx, 0, n - 1)
	_game_idx = idx
	if _htween and _htween.is_valid():
		_htween.kill()                    # giriş/önceki snap tween'ini durdur (çakışma yok)
	_htween = _holder.create_tween()
	_htween.tween_property(_holder, "position:x", _holder_x(idx), Hareket.sure("tasima")) \
		.set_trans(Hareket.gecis("tasima")).set_ease(Hareket.yumusama("tasima"))
	for i in _dots.size():
		_dots[i].on = i == idx
		_dots[i].queue_redraw()

# ---- helpers ----
func _clear_content() -> void:
	for c in _content.get_children():
		c.queue_free()
	_holder = null
	_dots = []

## Ekran geçiş fade'i — içerik 0→1 yumuşak belirir.
func _fade_in_content() -> void:
	_content.modulate.a = 0.0
	var tw := _content.create_tween()
	tw.tween_property(_content, "modulate:a", 1.0, Hareket.sure("belirme")) \
		.set_trans(Hareket.gecis("belirme")).set_ease(Hareket.yumusama("belirme"))

func _label(text: String, y: float, fs: int, col: Color) -> Label:
	var l := Label.new()
	l.text = tr(text)      # YERELLEŞTİRME: hub'ın tüm etiketleri buradan geçer
	l.position = Vector2(0, y)
	l.size = Vector2(DESIGN.x, fs + 14)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	return l

func _build_theme_row() -> void:
	var n := ThemeStore.count()
	# DOKUNMA HEDEFİ: eskiden 44×44 kare, 12 px aralık → 24 dp (ölçüldü, standards.py) —
	# menüdeki EN KÖTÜ hedefti. Alanı büyütmek tek başına yetmez: 56 px'lik adımda 88 px'lik
	# alanlar KOMŞUYLA ÇAKIŞIR. Bu yüzden kare yerine 68 px GENİŞ pil + 20 px aralık = 88 px
	# adım; alan tam 88×88 olur, çakışma yok, 48 dp sağlanır.
	# Yükseklik 44'te BIRAKILDI: görünen alt kenar 194'te kalsın ki altındaki tema adı
	# etiketi (y=200) kaymasın — düzenin geri kalanına dokunulmaz.
	var sw := 68.0
	var sh := 44.0
	var gap := 20.0
	var pad := Vector2(maxf(0.0, (TOUCH_MIN_PX - sw) * 0.5), maxf(0.0, (TOUCH_MIN_PX - sh) * 0.5))
	# ── 48 TEMA TEK SIRAYA DİZİLİYORDU: 4204 BİRİMLİK ŞERİT, 720'LİK EKRAN ──
	#
	# `n = ThemeStore.count()` = 48. Genişlik 48×68 + 47×20 = **4204 birim**,
	# ekran 720. `x0 = (720 - 4204) / 2 = -1742` → şerit iki yandan da ekranın
	# DIŞINA taşıyor ve oyuncu yalnız ortaya denk gelen ~8 tanesini görüyor.
	# Kalan 40 tema ERİŞİLEMEZ; kaydırma da yok, ipucu da yok. Mağaza metni
	# "48 masa teması" diyor. (iPad karesinde 14 pil görünüyordu — ekran
	# genişledikçe farklı bir dilim çıkıyor; kusur orada gözle yakalandı.)
	#
	# Oysa doğru API ZATEN VARDI ve kullanılmıyordu: `ThemeStore.aktif_kume()`
	# künyesinde "görüntülenen salonun 6 global tema indeksi — hub'ın çizdiği
	# AKTİF KÜME" yazıyor. `set_salon` / `salon_adi` / `salon_sayisi` ile
	# birlikte DÖRT fonksiyonun da SIFIR çağrısı vardı: yazılmış, belgelenmiş,
	# hiç bağlanmamış bir sistem (bkz. sessiz yol kusurları).
	#
	# Artık salon başına 6 pil çiziliyor (6×68 + 5×20 = 508 birim, rahat sığar)
	# ve iki yanda ‹ › ile sekiz salon gezilebiliyor.
	var kume := ThemeStore.aktif_kume()
	n = kume.size()
	var total := n * sw + (n - 1) * gap
	var x0 := (DESIGN.x - total) * 0.5
	for k in n:
		var i: int = kume[k]
		var t := ThemeStore.theme_at(i)
		var selected := i == ThemeStore.index()
		# ── KİLİTLİ TEMA, AÇIK TEMADAN AYIRT EDİLEMİYORDU ─────────────────
		# `set_index()` kilitli temada `false` döner ve HİÇBİR ŞEY yapmaz —
		# ama hub dönüşü yok sayıp `reload_current_scene()` çağırıyordu.
		# Yani oyuncu kilitli pile basınca ekran bir titriyor, tema
		# değişmiyor ve sebebini söyleyen hiçbir şey yok. Pilin görüntüsü de
		# açık olanla birebir aynıydı. Salon gezinmesi eklendiğinden beri
		# (§108) oyuncu kilitli salonlara kolayca girebiliyor, yani bu sessiz
		# yol artık sık karşılaşılan bir yol.
		var kilit := ThemeStore.kilitli(i)
		var b := Button.new()
		b.position = Vector2(x0 + k * (sw + gap), _ust_blok + 42.0) - pad
		b.size = Vector2(sw, sh) + pad * 2.0
		# `tema_adi()` ZATEN VARDI ve künyesinde "hub bunu kullanır" yazıyordu;
		# hub ham `t["name"]` basıyordu, yani ipucu hiçbir dilde çevrilmiyordu.
		b.tooltip_text = ThemeStore.tema_adi(i)
		if kilit:
			b.tooltip_text += "  🔒 %d" % ThemeStore.rozet_esigi(i)
			b.icon = UiKit.ikon("kilit", 26, Color(1, 1, 1, 0.85))
			b.expand_icon = false
		var st := StyleBoxFlat.new()
		st.bg_color = Color(String(t["felt_top"]))
		if kilit:
			# Kilitli olan SOLUK: renk kimliği kalsın ama "henüz senin değil"
			# okunsun. Tamamen griye çevirmek temayı önizlemeyi de yok ederdi.
			st.bg_color = st.bg_color.darkened(0.45)
			st.bg_color.a = 0.55
		st.set_corner_radius_all(11)
		st.border_color = Color("#FFE07A") if selected else Color(String(t["back_accent"]))
		if kilit:
			st.border_color = Color(1, 1, 1, 0.22)
		st.set_border_width_all(4 if selected else 2)
		# negatif marj: kutu eski boyutunda çizilir, tıklama alanı büyük kalır
		st.expand_margin_left = -pad.x
		st.expand_margin_right = -pad.x
		st.expand_margin_top = -pad.y
		st.expand_margin_bottom = -pad.y
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_stylebox_override("pressed", st)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var idx := i
		b.pressed.connect(func():
			# DÖNÜŞ DEĞERİ OKUNUR. Eskiden yok sayılıyordu ve kilitli temada
			# anlamsız bir sahne yeniden yüklemesi oluyordu.
			if ThemeStore.set_index(idx):
				get_tree().reload_current_scene()
			else:
				_kilit_uyar(ThemeStore.rozet_esigi(idx)))
		_content.add_child(b)
	# lightened(0.25) altı temanın üçünde 4.5:1'in altında kalıyordu (ölçüldü: Ahşap Masa
	# 2.9:1, Mor Alacakaranlık 3.5:1, Klasik Yeşil 3.9:1). 0.65 hepsini geçirir (en düşük 4.9:1)
	# ve aksan tonunu korur — düz beyaz yapmak tema kimliğini siliyordu.
	# ── SALON GEZİNMESİ ────────────────────────────────────────────────────
	# Sekiz salon var; okları koymazsak yalnız içinde bulunulan salonun altı
	# teması görünür ve kalan 42'si yine erişilemez kalırdı.
	# ── OK KENAR BOŞLUĞU 20 → 8: UÇ KUTULARIN DOKUNMA ALANINI YİYORDU ─────
	#
	# ÖLÇÜLDÜ (`tools/qa/ortusme.py`, 2026-10-11): iki okun her biri komşu
	# renk kutusunun dokunma alanıyla **12 × 88 = 1056 px²** örtüşüyordu
	# (küçük olanın %14'ü). Hesap: şerit 6×68 + 5×20 = 508, dokunma payıyla
	# (±10) 528; okların arasında kalan boşluk 720 − 2×(20+88) = **504**.
	# Fark 24, yani iki yanda 12'şer px.
	#
	# Yukarıdaki künye bu kusuru KUTULAR ARASINDA düşünmüş ("56 px'lik
	# adımda 88 px'lik alanlar KOMŞUYLA ÇAKIŞIR") ve 88 px adımla çözmüş —
	# ama şeridin UÇLARINDAKİ okları hesaba katmamış. Örtüşen bölgede üstte
	# duran denetim dokunuşu alır; oklar sonra eklendiği için uç kutuların
	# 88 px'lik alanı 76 px'e düşüyordu, yani dokunma eşiğinin altına.
	#
	# 8'de ok [8,96] ile biter, ilk kutunun dokunma alanı tam 96'da başlar:
	# bitişik, örtüşme sıfır. Sağda simetrik (624 ↔ 624). Dikey ekranda
	# sol/sağ güvenli alan payı 0 olduğu için 8 px kenar boşluğu güvenli.
	var ok_kenar := 8.0
	var oy := _ust_blok + 42.0 - pad.y
	_content.add_child(_salon_oku("‹", Vector2(ok_kenar, oy), -1))
	_content.add_child(_salon_oku("›",
		Vector2(DESIGN.x - ok_kenar - TOUCH_MIN_PX, oy), 1))
	# lightened(0.25) altı temanın üçünde 4.5:1'in altında kalıyordu (ölçüldü: Ahşap Masa
	# 2.9:1, Mor Alacakaranlık 3.5:1, Klasik Yeşil 3.9:1). 0.65 hepsini geçirir (en düşük 4.9:1)
	# ve aksan tonunu korur — düz beyaz yapmak tema kimliğini siliyordu.
	# Salon adı da yazılır: oyuncu sekiz salondan hangisinde olduğunu bilmeli.
	# Salonun TAMAMI kilitliyse bunu söyle: `salon_kilitli` ve `salon_esigi`
	# de künyelerinde "hub kilit rozetini basar" diyordu ve ikisinin de sıfır
	# çağrısı vardı. Oyuncu okla kilitli bir salona girip altı soluk pil
	# görüyor ve neden olduğunu bilmiyordu.
	var _s := ThemeStore.salon()
	var _satir := ThemeStore.salon_adi(_s) + " — " + ThemeStore.tema_adi(ThemeStore.index())
	if ThemeStore.salon_kilitli(_s):
		_satir = "🔒 " + ThemeStore.salon_adi(_s) + " — " + (tr("%d ROZET") % ThemeStore.salon_esigi(_s))
	var name_lbl := _label(_satir, _ust_blok + 92.0, 19,
		ThemeStore.accent_color().lightened(0.65))
	_content.add_child(name_lbl)
	_kilit_lbl = _label("", _ust_blok + 116.0, 17, Color("#FFD9A0"))
	_kilit_lbl.visible = false
	_content.add_child(_kilit_lbl)


## Kilitli temaya basılınca sebebi SÖYLENİR. Sessiz başarısızlık yerine
## eşiği göstermek, oyuncuya hedef verir.
func _kilit_uyar(esik: int) -> void:
	if _kilit_lbl == null or not is_instance_valid(_kilit_lbl):
		return
	_kilit_lbl.text = tr("KİLİTLİ — %d ROZET GEREKLİ (şu an %d)") % [
		esik, ThemeStore.kazanilan_rozet()]
	_kilit_lbl.visible = true
	var tw := _kilit_lbl.create_tween()
	tw.tween_interval(Hareket.okuma(_kilit_lbl.text))
	tw.tween_property(_kilit_lbl, "modulate:a", 0.0, Hareket.sure("solma")) \
		.set_trans(Hareket.gecis("solma")).set_ease(Hareket.yumusama("solma"))
	tw.tween_callback(func() -> void:
		if is_instance_valid(_kilit_lbl):
			_kilit_lbl.visible = false
			_kilit_lbl.modulate.a = 1.0)


## Salon oku — basınca görüntülenen salon değişir ve kategori ekranı yeniden
## kurulur. Tema SEÇİLMEZ: gezinmek seçmek değildir.
func _salon_oku(isaret: String, konum: Vector2, yon: int) -> Button:
	var b := Button.new()
	b.text = isaret
	b.position = konum
	b.size = Vector2(TOUCH_MIN_PX, TOUCH_MIN_PX)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", UiKit.PUNTO["body"])
	b.add_theme_color_override("font_color", Color("#EAF2E6"))
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0, 0, 0, 0.30)
	st.set_corner_radius_all(14)
	st.border_color = Color(1, 1, 1, 0.14)
	st.set_border_width_all(1)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func() -> void:
		ThemeStore.set_salon(ThemeStore.salon() + yon)
		show_categories())
	return b

func _weighted(path: String, wght: int) -> Font:
	if not ResourceLoader.exists(path):
		return null
	var fv := FontVariation.new()
	fv.base_font = load(path)
	fv.variation_opentype = {0x77676874: float(wght)}
	return fv

# ---- procedural drawers ----
class _BadgeDraw extends Node2D:
	var icon := "shield"
	var accent := Color("#2FA35C")
	var dia := 30.0
	func _draw() -> void:
		var c := Vector2(dia, dia) * 0.5
		draw_circle(c, dia * 0.5, accent.darkened(0.2))
		draw_circle(c, dia * 0.5 - 3.0, accent)
		BattleArt.draw_icon(self, c, dia * 0.30, icon, Color(1, 1, 1, 0.95))

## Kategori tile derinliği: üst cam gloss + sağda büyük faint ikon filigranı.
class _TileDraw extends Node2D:
	var accent := Color("#2FA35C")
	var icon := "shield"
	var tsize := Vector2(664, 116)
	func _draw() -> void:
		var rad := 20.0
		var gl := PackedVector2Array([Vector2(rad, 2), Vector2(tsize.x - rad, 2),
			Vector2(tsize.x - rad, tsize.y * 0.5), Vector2(rad, tsize.y * 0.5)])
		draw_polygon(gl, PackedColorArray([Color(1, 1, 1, 0.13), Color(1, 1, 1, 0.13), Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.0)]))
		BattleArt.draw_icon(self, Vector2(tsize.x - 70, tsize.y * 0.5), 52.0, icon, Color(1, 1, 1, 0.07))

class _DotDraw extends Node2D:
	var accent := Color("#FFD98A")
	var on := false
	func _draw() -> void:
		if on:
			draw_circle(Vector2(7, 7), 7.0, accent.lightened(0.3))
		else:
			draw_circle(Vector2(7, 7), 5.0, Color(1, 1, 1, 0.22))

## Kapak panelinin arka planı: aksan gradyan + üst görsel bölge + radyal ışıltı + çerçeve +
## ayraç. Motif (gerçek kartlar / emblem) ayrıca çocuk olarak üstüne eklenir.
class _CoverPanel extends Node2D:
	var accent := Color("#2FA35C")
	var size := Vector2(600, 820)
	func _draw() -> void:
		var w := size.x
		var art_h := 452.0
		# gölge + gövde
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0.32); sb.set_corner_radius_all(28)
		draw_style_box(sb, Rect2(6, 8, w, size.y))
		var body := StyleBoxFlat.new()
		body.bg_color = accent.darkened(0.58); body.set_corner_radius_all(26)
		body.border_color = accent.lightened(0.3); body.set_border_width_all(3)
		draw_style_box(body, Rect2(0, 0, w, size.y))
		# üst görsel bölge gradyanı (dramatik)
		var pts := PackedVector2Array([Vector2(4, 4), Vector2(w - 4, 4), Vector2(w - 4, art_h), Vector2(4, art_h)])
		draw_polygon(pts, PackedColorArray([accent.lightened(0.18), accent.lightened(0.05), accent.darkened(0.42), accent.darkened(0.42)]))
		# üst köşe cam parlaması
		var gl := PackedVector2Array([Vector2(4, 4), Vector2(w - 4, 4), Vector2(w - 4, 130), Vector2(4, 130)])
		draw_polygon(gl, PackedColorArray([Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.0)]))
		# radyal ışıltı (görsel odağı)
		var ac := Vector2(w * 0.5, art_h * 0.46)
		for i in 6:
			draw_circle(ac, (art_h * 0.55) * (0.92 - i * 0.13), Color(1, 1, 1, 0.045))
		# görsel altı ince ayraç
		draw_rect(Rect2(4, art_h - 3, w - 8, 3), accent.lightened(0.45))

## Savaş oyunu kapak motifi: arka mini savaş kartları + ışıltı disk + büyük parlayan emblem.
class _BattleCover extends Node2D:
	var accent := Color("#C0392B")
	var icon := "sword"
	var center := Vector2(300, 218)
	func _draw() -> void:
		for f in [-1.0, 1.0]:
			_mini(center + Vector2(f * 104.0, 10.0), f * 0.22)
		var glow := accent.lightened(0.35)
		for i in 5:
			draw_circle(center, 158.0 * (0.92 - i * 0.15), Color(glow.r, glow.g, glow.b, 0.07))
		BattleArt.draw_icon3(self, center, 92.0, icon, accent.lightened(0.6))
	func _mini(c: Vector2, rot: float) -> void:
		draw_set_transform(c, rot, Vector2.ONE)
		var sb := StyleBoxFlat.new()
		sb.bg_color = accent.darkened(0.32); sb.set_corner_radius_all(12)
		sb.border_color = accent.lightened(0.4); sb.set_border_width_all(2)
		sb.shadow_color = Color(0, 0, 0, 0.4); sb.shadow_size = 6
		draw_style_box(sb, Rect2(-46, -66, 92, 132))
		BattleArt.draw_icon(self, Vector2(0, -16), 22.0, icon, accent.lightened(0.65))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## ── SİMÜLE KUMARHANE OYUNLARI ─────────────────────────────────────────────
##
## 56 oyunun DÖRDÜ kumarhane mekaniği taşıyor. Gerçek para YOK, jeton SATIN
## ALINAMAZ (`iap_bus.MAGAZA_BAGLI=false`) ve sanal kasa bitince BEDAVA başa
## döner — ama IARC anketinde "Simulated Gambling" cevabı yine de EVET'tir ve
## Google Play'in kumar temalı uygulama politikası oyun içinde açık bir uyarı
## bekler. 2026-11-08'de ölçüldü: depoda böyle bir uyarı ve yaş kapısı YOKTU
## (`grep` → 0 eşleşme).
##
## ⚠ "Casino" ADLI OYUN BU LİSTEDE DEĞİL: adı yanıltıcı, mekaniği kart
## yakalama (build/capture) — kumar değil. Liste ADA göre değil MEKANİĞE göre
## kuruldu; ada göre kurulsaydı hem yanlış oyun uyarı alır hem Texas Hold'em
## kaçardı.
const KUMAR_SAHNELERI := [
	"res://scenes/Blackjack.tscn",
	"res://scenes/Baccarat.tscn",
	"res://scenes/VideoPoker.tscn",
	# ⚠ DOSYA ADI "Holdem.tscn" — ilk yazımda "TexasHoldem.tscn" yazmıştım ve
	# o yol hiçbir şeyle eşleşmeyeceği için Texas Hold'em uyarıyı SESSİZCE
	# atlardı. Yolu listeye elle yazarken hub'ın kendi eşlemesinden (:32)
	# doğrula; uydurulan bir yol hata vermez, yalnız hiç eşleşmez.
	"res://scenes/Holdem.tscn",
]

## Uyarı OTURUM BAŞINA bir kez gösterilir. Her girişte göstermek saatlerce
## oynayan birini yıldırır ve uyarı okunmaz hâle gelir; hiç göstermemek ise
## politikayı karşılamaz. `static` olduğu için sahne değişse de yaşar.
static var _kumar_uyarisi_gosterildi := false


func _oyunu_ac(sahne: String) -> void:
	if sahne in KUMAR_SAHNELERI and not _kumar_uyarisi_gosterildi:
		_kumar_uyarisi(sahne)
		return
	get_tree().change_scene_to_file(sahne)


## ⚠ QA EKRAN KANCASI — NORMAL OYUNDA HİÇ ÇAĞRILMAZ.
##
## Kumar uyarısı perdesi `.tscn` DEĞİL: hub'da kodla kuruluyor ve ancak
## bir kumar masasına DOKUNULUNCA doğuyor. `QA_SCENE` ile yüklenemez,
## dolayısıyla görsel tabanı da yoktu — ve tam o yüzden perdenin tam ekran
## MOR çizdiği aylarca görülmedi (`_kumar_uyarisi` künyesi).
##
## Bu ekranın ölçülmesi KOZMETİK DEĞİL: panelde "gerçek para yok" yasal
## uyarısı duruyor ve metin beş dilde panelden taşarsa uyarı EKRANDA
## karşılanmamış olur. Aynı sınıf kusur aurora-2048'in künyesinde bulundu.
##
## ⚠ İKİNCİ KANCA. Oyunun öteki kancası `royale_shell.gd` içinde
## (ayarlar · künye). `tools/qa/ekranlar.py` önce yalnız İLK dosyayı
## okuyordu ve bu kancanın eklenmesi kabuk ekranlarını listeden
## düşürecekti; araç bu iş sırasında TÜM kancaları birleştirir hâle
## getirildi.
func qa_ekran(ad: String) -> bool:
	if ad != "kumar":
		return false
	# Sabit indis: hangi masanın seçildiği kareyi değiştirmemeli, perde
	# sahneden bağımsız. `[0]` = Blackjack.
	_kumar_uyarisi(KUMAR_SAHNELERI[0])
	return true


func _kumar_uyarisi(sahne: String) -> void:
	var kat := CanvasLayer.new()
	kat.layer = 60
	var perde := ColorRect.new()
	## ⚠ BURASI MOR ÇİZİYORDU — `"perde"` DİYE BİR PALET ROLÜ YOK.
	## `UiKit.renk(rol, yedek)` yedeği YALNIZ palet hiç yüklenmemişken
	## kullanır; `hub.gd:250` paleti yüklüyor, dolayısıyla çağrı
	## `Palet.al("perde")`ye gidiyor ve o da tanımsız rolde
	## `Color.MAGENTA` döndürüyor — üstelik TAM DONUK (alfa 1,0), oysa
	## istenen 0,9'du. Yani kumar uyarısı perdesi tam ekran mor bir
	## duvardı. Hiçbir kapı göremezdi: bu perdenin görsel tabanı yok.
	## Kapı sonradan kuruldu — `tools/qa/rol.py`.
	##
	## Yerine depoda ZATEN VAR OLAN ortak yardımcı kullanılıyor
	## (`ilmek` ve `payanda` da bunu çağırıyor); el yazısı renk sabiti
	## bir kaynak daha doğurur ve `kaynak_baglilik.py` onu "elle yazılmış"
	## sayar.
	perde.color = UiKit.perde_renk(0.9)
	perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde.mouse_filter = Control.MOUSE_FILTER_STOP
	kat.add_child(perde)

	## ⚠ YERLEŞİM ELLE SAYILMIYOR ARTIK — SAYIYORDU VE ÇAKIŞIYORDU.
	##
	## Eski hâl mutlak koordinatlardı: panel 380 px sabit, gövde kutusu
	## y=96'da 180 px, düğme y=296'da 88 px. Türkçe metin DÖRT satıra
	## sarıyor (~200 px) ve düğme metnin ÜSTÜNE biniyordu; dahası düğmenin
	## alt kenarı 296+88 = 384 > 380, yani panelin DIŞINA taşıyordu.
	## İlk kare çekildiğinde ikisi de görüldü (`Main#kumar` tabanı
	## 2026-11-21'de alındı; o güne kadar bu ekranın tabanı YOKTU).
	##
	## Sabit sayı beş dilde çalışamaz: Almanca uyarı metni Türkçeden
	## belirgin uzun. Yerleşim kapsayıcılara bırakıldı — `PanelContainer`
	## içeriğinden büyür, `CenterContainer` ortalar. Böylece `tasma.py`nin
	## beş dilli ölçümü de anlamlı hâle gelir: kutu metne göre büyüyorsa
	## taşma ölçülebilir bir şeydir.
	var ekran := get_viewport().get_visible_rect().size
	var pw: float = minf(620.0, ekran.x - 80.0)

	var orta := CenterContainer.new()
	orta.set_anchors_preset(Control.PRESET_FULL_RECT)
	orta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kat.add_child(orta)

	var pnl := PanelContainer.new()
	pnl.custom_minimum_size = Vector2(pw, 0.0)
	var st := StyleBoxFlat.new()
	st.bg_color = UiKit.renk("panel", Color(0.07, 0.13, 0.09, 0.98))
	st.border_color = UiKit.renk("vurgu", Color("#8CE0A0"))
	st.set_border_width_all(2)
	st.set_corner_radius_all(22)
	st.content_margin_left = 36.0
	st.content_margin_right = 36.0
	st.content_margin_top = 28.0
	st.content_margin_bottom = 28.0
	pnl.add_theme_stylebox_override("panel", st)
	orta.add_child(pnl)

	var kutu := VBoxContainer.new()
	kutu.add_theme_constant_override("separation", 20)
	pnl.add_child(kutu)

	var bas := Label.new()
	bas.text = tr("GERÇEK PARA YOK")
	bas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bas.add_theme_font_size_override("font_size", UiKit.PUNTO["value"])
	bas.add_theme_color_override("font_color", UiKit.renk("vurgu", Color("#8CE0A0")))
	kutu.add_child(bas)

	var govde := Label.new()
	govde.text = tr("Bu oyun bir kumarhane oyununun BENZETİMİDİR. Gerçek para kullanılmaz, jeton satın alınamaz ve kazanılan hiçbir şeyin maddi karşılığı yoktur. Buradaki başarı, gerçek kumarda başarı anlamına GELMEZ.")
	# ⚠ SIRA: `autowrap_mode` ÖLÇÜLERDEN ÖNCE yazılır. Sonra yazılırsa kutu
	# uzun çeviride BÜYÜR ve metin panelden taşar; depo bu kuralı
	# `release_gate.denetim_autowrap_sirasi` ile koruyor ve ilk yazımımda
	# tam bu kuralı çiğnedim. Almanca/İspanyolca uyarı metni Türkçeden
	# belirgin uzun — kural tam bu metin için var.
	govde.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	govde.custom_minimum_size = Vector2(pw - 72.0, 0.0)
	govde.add_theme_font_size_override("font_size", UiKit.PUNTO["caption"])
	govde.add_theme_color_override("font_color", UiKit.renk("metin", Color("#DCEBD6")))
	kutu.add_child(govde)

	var devam := Button.new()
	devam.text = tr("ANLADIM")
	devam.custom_minimum_size = Vector2(260.0, maxf(60.0, UiKit.TOUCH_MIN))
	devam.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	devam.focus_mode = Control.FOCUS_NONE
	UiKit.apply_button(devam, UiKit.renk("vurgu", Color("#8CE0A0")), "primary", null,
		UiKit.PUNTO["label"])
	devam.pressed.connect(func() -> void:
		_kumar_uyarisi_gosterildi = true
		kat.queue_free()
		get_tree().change_scene_to_file(sahne))
	kutu.add_child(devam)
	add_child(kat)
