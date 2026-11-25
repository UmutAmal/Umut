extends Node
## Card Royale — YERELLEŞTİRME (autoload "Loc").
##
## Tasarım: KAYNAK DİL TÜRKÇE, anahtarlar Türkçe dizelerin KENDİSİ. Böylece kodda
## `tr("YENİ")` yazmak yeterli — ayrı anahtar sözlüğü uydurmak ve 500+ çağrı yerini
## yeniden adlandırmak gerekmez. Çevirisi olmayan bir dize İngilizce modda Türkçe kalır
## (zarif bozulma: uygulama çalışır, o satır çevrilmemiştir).
##
## Çeviri .translation IMPORT ETMEDEN, çalışma anında Translation nesnesiyle kurulur —
## headless/CI'da ek adım yok.
##
## KAPSAM (dürüst): hub vitrini (kategori + 48 oyun adı + 48 açıklama), kabuk/ayarlar/
## krediler ve ortak oyun kroması TAM. Oyun-içi özel HUD dizeleri (skor satırları, ipuçları)
## kısmen — çevrilmeyenler Türkçe görünür.

const LANGS := {
"en": {
	# ── Künye (perde) ─────────────────────────────────────────────────────
	# Gizlilik satırları sudoku-mozaik ile BİREBİR aynı anahtar/karşılık.
	"— GİZLİLİK —": "— PRIVACY —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "This game collects NO personal data.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Data controller: Umut Amal · Türkiye",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.": "Your saves stay on your device and go when you delete the game.",
	"MÜZİK — © Umuty, özgün": "MUSIC — © Umuty, original",
	"Kod ile bestelendi (tools/assets/muzik.py)": "Composed in code (tools/assets/muzik.py)",
	"SES EFEKTLERİ — Kenney.nl (CC0)": "SOUND EFFECTS — Kenney.nl (CC0)",
	"YAZI TİPLERİ — Sora, Space Grotesk (OFL)": "FONTS — Sora, Space Grotesk (OFL)",
	"MOTOR — Godot Engine (MIT) · godotengine.org": "ENGINE — Godot Engine (MIT) · godotengine.org",
	"KART GÖRSELLERİ — %100 özgün, kod-çizimli": "CARD ART — 100% original, drawn in code",
	"İnternet bağlantısı kullanılmaz; reklam ve analiz yoktur.": "No internet connection is used; there are no ads and no analytics.",
	"%d ROZET": "%d BADGES",
	"KİLİTLİ — %d ROZET GEREKLİ (şu an %d)": "LOCKED — NEEDS %d BADGES (you have %d)",
	"yok": "none",
	"DÜŞMAN": "ENEMY",
	"DÜŞMAN %d": "ENEMY %d",
	"NÖBETÇİ": "GUARD",
	"niyet": "intent",
	"tetikte": "alert",
	"konum:%s": "stance:%s",
	"DEF": "DEF",
	"ATK": "ATK",
	"enerji:%s": "energy:%s",
	"hazir": "ready",
	"kullanildi": "used",
	"arazi:%s": "land:%s",
	"kondu": "played",
	"bos": "none",
	"%d mermi": "%d ammo",
	"TÜM %d": "ALL %d",
	"EL ALMAZ": "NO TRICKS",
	"KUPA ALMAZ": "NO HEARTS",
	"KIZ ALMAZ": "NO QUEENS",
	"RIFKI": "KING OF HEARTS",
	"BACCARAT": "BACCARAT",
	"Baccarat": "Baccarat",
	"CASINO": "CASINO",
	"Casino": "Casino",
	"MANA ARENASI": "MANA ARENA",
	"CRAZY EIGHTS": "CRAZY EIGHTS",
	"Crazy Eights": "Crazy Eights",
	"GIN RUMMY": "GIN RUMMY",
	"Gin Rummy": "Gin Rummy",
	"RUMMY 500": "RUMMY 500",
	"TEXAS HOLD'EM": "TEXAS HOLD'EM",
	"TRIPLE MATCH": "TRIPLE MATCH",
	"Triple Match": "Triple Match",
	"VIDEO POKER": "VIDEO POKER",
	"Video Poker": "Video Poker",
	"RAKİP ♥ %d": "ENEMY ♥ %d",
	"minyon seç → hedef; alan boşsa üstte kahraman": "pick a minion → target; if the board is empty, hit the hero",
	# ---- kabuk / ayarlar / krediler ----
	"AYARLAR": "SETTINGS", "MÜZİK": "MUSIC", "SES EFEKTLERİ": "SOUND FX",
	"TİTREŞİM": "VIBRATION", "AÇIK": "ON", "KAPALI": "OFF",
	"KÜNYE": "CREDITS", "VERİYİ SIFIRLA": "RESET DATA", "DEVAM ET": "RESUME",
	"‹ ANA MENÜ": "‹ MAIN MENU", "KAPAT": "CLOSE", "VAZGEÇ": "CANCEL", "SİL": "DELETE",
	"TÜM İLERLEME SİLİNSİN Mİ?": "ERASE ALL PROGRESS?",
	"Rekorlar, kazanımlar ve tema seçimi sıfırlanır.":
		"Best scores, wins and theme choice will be reset.",
	"DİL": "LANGUAGE", "KART YÜZÜ": "CARD FACE",
	# ---- hub ----
	"TÜM KART OYUNLARI · %d OYUN": "EVERY CARD GAME · %d GAMES",
	"BÖLÜM İLERLEMESİ · %d/%d ★": "CHAPTER PROGRESS · %d/%d ★",
	"SIRADAKİ: %s": "NEXT: %s",
	"TEMA — ": "THEME — ", "KATEGORİLER": "CATEGORIES", "‹ KATEGORİLER": "‹ CATEGORIES",
	"%d oyun  ›": "%d games  ›", "OYNA  ▶": "PLAY  ▶", "YAKINDA": "SOON",
	"‹ kaydır ›": "‹ swipe ›",
	# ---- kategoriler ----
	"Klasik Solitaire": "Classic Solitaire", "Eşleştirme / Bulmaca": "Matching / Puzzle",
	"Strateji": "Strategy", "Deck Builder / Roguelike": "Deck Builder / Roguelike",
	"Kart Savaşı (CCG)": "Card Battler (CCG)", "Kule Savunma + Kart": "Tower Defence + Cards",
	"Casual": "Casual",
	# ---- temalar ----
	"Klasik Yeşil": "Classic Green", "Gece Mavisi": "Midnight Blue",
	"Bordo Kadife": "Burgundy Velvet", "Kömür & Altın": "Charcoal & Gold",
	"Mor Alacakaranlık": "Purple Dusk", "Ahşap Masa": "Wooden Table",
	# <URETILEN_TEMA_ADLARI_EN>
	"Klasik Salon": "Classic Room", "Dokuma Loca": "Weave Lounge",
	"Cilalı Ahşap": "Polished Oak", "Fırçalı Metal": "Brushed Steel",
	"Mermer Kule": "Marble Tower", "Deri Kulüp": "Leather Club",
	"Kadife Gece": "Velvet Night", "Neon Cam": "Neon Glass",
	"Zümrüt Dokuma": "Emerald Weave", "Safir Dokuma": "Sapphire Weave",
	"Menekşe Dokuma": "Violet Weave", "Yakut Dokuma": "Ruby Weave",
	"Bakır Dokuma": "Copper Weave", "Zeytin Dokuma": "Olive Weave",
	"Ametist Ahşap": "Amethyst Oak", "Mercan Ahşap": "Coral Oak",
	"Amber Ahşap": "Amber Oak", "Yosun Ahşap": "Moss Oak",
	"Turkuaz Ahşap": "Turquoise Oak", "Kobalt Ahşap": "Cobalt Oak",
	"Zeytin Metal": "Olive Steel", "Zümrüt Metal": "Emerald Steel",
	"Safir Metal": "Sapphire Steel", "Menekşe Metal": "Violet Steel",
	"Yakut Metal": "Ruby Steel", "Bakır Metal": "Copper Steel",
	"Kobalt Mermer": "Cobalt Marble", "Ametist Mermer": "Amethyst Marble",
	"Mercan Mermer": "Coral Marble", "Amber Mermer": "Amber Marble",
	"Yosun Mermer": "Moss Marble", "Turkuaz Mermer": "Turquoise Marble",
	"Bakır Deri": "Copper Leather", "Zeytin Deri": "Olive Leather",
	"Zümrüt Deri": "Emerald Leather", "Safir Deri": "Sapphire Leather",
	"Menekşe Deri": "Violet Leather", "Yakut Deri": "Ruby Leather",
	"Turkuaz Kadife": "Turquoise Velvet", "Kobalt Kadife": "Cobalt Velvet",
	"Ametist Kadife": "Amethyst Velvet", "Mercan Kadife": "Coral Velvet",
	"Amber Kadife": "Amber Velvet", "Yosun Kadife": "Moss Velvet",
	"Yakut Neon": "Ruby Neon", "Bakır Neon": "Copper Neon",
	"Zeytin Neon": "Olive Neon", "Zümrüt Neon": "Emerald Neon",
	"Safir Neon": "Sapphire Neon", "Menekşe Neon": "Violet Neon",
	# </URETILEN_TEMA_ADLARI_EN>
	# ---- oyun adları (yalnız Türkçeleşmiş olanlar; özel adlar çevrilmez) ----
	"Hafıza Eşi": "Memory Match", "Kart Çifti": "Card Pairs", "Match-3 Kart": "Card Match-3",
	"Kule Tırmanışı": "Tower Climb", "Mana Arenası": "Mana Arena",
	"Sıra Düellosu": "Turn Duel", "Canavar Arenası": "Monster Arena",
	"Diyar Büyücüleri": "Realm Wizards", "Enerji Ustaları": "Energy Masters",
	"Gizem Yolu": "Mystery Path", "Renk Kaçışı": "Color Escape",
	"Sıra Yığını": "Sequence Stack", "On Aşama": "Ten Phases",
	"ENERJİ USTALARI": "ENERGY MASTERS",
	"GİZEM YOLU": "MYSTERY PATH",
	"ÇANTA ZİNDANI": "SATCHEL DUNGEON",
	"Çanta Zindanı": "Satchel Dungeon",
	"KALKAN DESTESİ": "SHIELD DECK",
	"Kalkan Destesi": "Shield Deck",
	"GÖLGE HIRSIZI": "SHADOW THIEF",
	"Gölge Hırsızı": "Shadow Thief",
	"ZİNDAN IZGARASI": "DUNGEON GRID",
	"Zindan Izgarası": "Dungeon Grid",
	"ÜÇ YALAN": "THREE LIES",
	"Üç Yalan": "Three Lies",
	"GÖKTAŞI SEFERİ": "METEOR RUN",
	"Göktaşı Seferi": "Meteor Run",
	"ON AŞAMA": "TEN PHASES",
	"KORSAN DESTESİ": "PIRATE DECK",
	"Korsan Destesi": "Pirate Deck",
	"KAÇAK SEFER": "OUTLAW RUN",
	"Kaçak Sefer": "Outlaw Run",
	"SIRA YIĞINI": "SEQUENCE STACK",
	"CANAVAR ARENASI": "MONSTER ARENA",
	"DİYAR BÜYÜCÜLERİ": "REALM WIZARDS",
	"SIRA DÜELLOSU": "TURN DUEL",
	"Texas Hold'em": "Texas Hold'em", "Pişti": "Pişti", "Batak": "Batak",
	# ---- ortak oyun kroması ----
	"YENİ": "NEW", "GERİ AL": "UNDO", "TUR BİTİR": "END TURN", "DALGA / TUR BİTİR": "WAVE / END TURN",
	"KAZANDIN!": "YOU WIN!", "YENİLDİN": "YOU LOSE", "KAYBETTİN": "YOU LOST",
	"BERABERE": "DRAW", "TAMAM!": "DONE!", "DEVAM": "CONTINUE", "OYNA": "PLAY",
	"DAĞIT": "DEAL", "ÇEK": "HIT", "DUR": "STAND", "AT + ÇEK": "DISCARD + DRAW",
	"DESTE": "STOCK", "ATIK": "DISCARD", "SERİ AÇ": "MELD", "KAPA": "KNOCK",
	"YANIV": "YANIV", "STOK ÇEK": "DRAW STOCK", "YERLEŞTİR": "PLACE",
	"OYUNCU": "PLAYER", "BANKO": "BANKER", "RAKİP": "OPPONENT", "SEN": "YOU",
	"KRUPİYE": "DEALER", "SEN OYNA": "YOUR TURN", "EL ALINDI": "TRICK TAKEN", "RAKİP KAZANDI": "OPPONENT WINS",
	"AI KAZANDI": "AI WINS", "YAKALANDIN": "CAUGHT!", "KART OYNA": "PLAY A CARD",
	"BİR KART OYNA": "PLAY A CARD", "BİR KART AT": "DISCARD A CARD",
	"BİR KART SEÇ": "PICK A CARD", "KULE DİZ": "PLACE TOWERS",
	"KART SEÇ → KAREYE TUZAK KUR": "PICK A CARD → SET A TRAP",
	"KART SEÇ → ŞERİDE KUR": "PICK A CARD → DEPLOY TO LANE",
	"MİNYON OYNA": "PLAY A MINION", "HEDEF SEÇ + KART OYNA": "PICK TARGET + PLAY CARD",
	"SÜRE DOLDU": "TIME UP", "HAMLE": "MOVES", "SÜRE": "TIME",
	"SEN OYNA   KOZ: ": "YOUR TURN   TRUMP: ",
	# ---- 48 oyun açıklaması (vitrinin ana metni) ----
	"Klasik tek-el solitaire. Renk sırasına diz, dört temeli tamamla.": "The classic one-deck solitaire. Build down in colour, complete four foundations.",
	"Sekiz sütun. Aynı takımdan K'dan A'ya dizileri topla.": "Eight columns. Collect K-to-A runs in a single suit.",
	"Tüm kartlar açık, dört boş hücre. Neredeyse her dağıtım çözülür.": "All cards face up, four free cells. Almost every deal is solvable.",
	"Piramidi erit: toplamı 13 eden kart çiftlerini kaldır.": "Melt the pyramid: remove pairs that add up to 13.",
	"Üç tepe. Bir üstü ya da altı olan kartları zincirle süpür.": "Three peaks. Chain cards one rank above or below to sweep the board.",
	"Tek vuruşla masayı temizle. Sıralı kartları zincirle.": "Clear the table in one long chain of consecutive cards.",
	"Klondike'ın cesur akrabası — kapalıların üstündeki grupları bile taşı.": "Klondike's bolder cousin — move groups even off face-down cards.",
	"İki deste, iki sıra. Sabır isteyen zorlu klasik.": "Two decks, two rows. A demanding classic that rewards patience.",
	"Rezervden beslen, temelleri kur. Hızlı ve bağımlılık yapan.": "Feed from the reserve, build the foundations. Fast and addictive.",
	"Örümceğin akrabası. Kapalılar arasından K–A dizileri çıkar.": "A Spider relative. Dig K-to-A runs out from under face-down cards.",
	"Kapalı kartları çevir, eşleri bul. Hafızanı sına.": "Flip cards, find the pairs. Test your memory.",
	"Üçlü eşleştir. Katmanları temizle, kombolar yap.": "Match three. Clear the layers, chain combos.",
	"Üç veya fazlasını hizala, tahtayı patlat.": "Line up three or more and blow up the board.",
	"Hızlı çift bulma. Zamana karşı reflekslerin.": "Fast pair-hunting. Your reflexes against the clock.",
	"Kupa toplama! En az ceza puanı kazandırır — ya da ayı vur.": "Avoid the hearts! Fewest penalty points wins — or shoot the moon.",
	"Maça koz. İhalede söz verdiğin el sayısını tuttur.": "Spades are trump. Make exactly the tricks you bid.",
	"Dört kişilik hızlı koz oyunu. Ortağınla yarış.": "A fast four-player trump game. Race with your partner.",
	"Türk klasiği. 10 ve valeye dikkat, pişti yakala.": "The Turkish classic. Mind the 10s and jacks — catch a pişti.",
	"Koz maça. İhale ver, elleri topla, sözünü tut.": "Spades trump. Bid, take tricks, keep your word.",
	"On el, on farklı ceza. En düşük toplam kazanır.": "Ten hands, ten different penalties. Lowest total wins.",
	"Elini 7'nin altına indir, 'Yaniv!' de. Blöf riskli.": "Get your hand under 7 and call 'Yaniv!'. Bluffing is risky.",
	"Masadaki kartları yakala, build yap, puan topla.": "Capture table cards, make builds, collect points.",
	"Setler ve diziler kur, elini kapat. Klasik rummy.": "Form sets and runs, then knock. The rummy classic.",
	"Diziler ve gruplarla 500 puana ilk ulaşan kazanır.": "First to 500 points with runs and groups wins.",
	"Kule tırman, desteni büyüt. Her savaş yeni kartlar.": "Climb the tower, grow your deck. Every fight brings new cards.",
	"Tek zindan ızgarası. Kartlarını akıllıca oyna, hayatta kal.": "A single dungeon grid. Play your cards wisely and survive.",
	"Gölgelerde ilerle, muhafızları atlat, hazineyi çal.": "Move through shadows, slip past guards, steal the treasure.",
	"6 düşmanlık gauntlet. Kazandıkça deste güçlensin.": "A six-enemy gauntlet. Each win makes your deck stronger.",
	"Deste kur, canavarları devir, patronla yüzleş.": "Build a deck, fell the monsters, face the boss.",
	"Kahraman seç, kombolar kur, kaderi bük.": "Pick a hero, build combos, bend fate.",
	"Korsan roguelike. Ganimet topla, mürettebatını yönet.": "A pirate roguelike. Take loot, manage your crew.",
	"Mana harca, minyon çağır, rakip kahramanı devir.": "Spend mana, summon minions, take down the rival hero.",
	"Sıra sıra saldır ve savun. Nexus'u koru.": "Attack and defend in turns. Protect the Nexus.",
	"Canavar çağır, tuzak kur, can puanını sıfırla.": "Summon monsters, set traps, drain their life points.",
	"Arazi bas, büyü yap, kudretli yaratıklar çağır.": "Play lands, cast spells, summon mighty creatures.",
	"Enerji bağla, evrimleş, rakibi bayılt.": "Attach energy, evolve, knock the rival out.",
	"Şeritleri savun, birim çağır, dalgaları püskürt.": "Defend the lanes, summon units, break the waves.",
	"Koridora tuzak kur, canavarları üsse varmadan durdur.": "Trap the corridor, stop monsters before they reach the base.",
	"Kuleler diz, odak ateşiyle akını kes.": "Line up towers, cut the assault with focused fire.",
	"21'e en yakın ol, kasayı geç. Kumarhane klasiği.": "Get closest to 21 and beat the house. The casino classic.",
	"Beş kart çek, en iyi poker elini tut, öde.": "Draw five, hold the best poker hand, get paid.",
	"İki gizli, beş ortak kart. Blöf ve strateji.": "Two hole cards, five community cards. Bluff and strategy.",
	"Oyuncu mu banker mi? En yalın kumarhane oyunu.": "Player or banker? The purest casino game.",
	"En yüksek kart kazanır. Savaşta şansını dene.": "Highest card wins. Try your luck at War.",
	"Renk ya da sayı uydur, elini ilk bitir. Renk-atma oyunlarının atası.": "Match colour or number, empty your hand first. The ancestor of shedding games.",
	"Renk-sayı eşle, +2/+4 fırlat, son kartta seslen.": "Match colour and number, throw +2/+4, call it on your last card.",
	"Sıralı yığınları temizle, stok desteni ilk bitir.": "Clear the sequence piles, empty your stock first.",
	"On aşamayı sırayla tamamla. Setler ve diziler yarışı.": "Complete ten phases in order. A race of sets and runs.",
	# --- denetimde eklendi: oyun içi durum satırları ve oyun başlıkları ---
	# Bunlar kodda SABİT Türkçe dizeydi; İngilizce modda bile Türkçe görünüyorlardı.
	"EL  SEN:%d  R1:%d  R2:%d  R3:%d": "TRICKS  YOU:%d  R1:%d  R2:%d  R3:%d",
	"RAKİP ♥ %d   (minyon seç → hedef; alan boşsa üstte kahraman)": "OPPONENT ♥ %d   (pick a minion → target; hero on top if board is empty)",
	"TÜRKÇE": "TURKISH",
	"ALARM: %d/10   ·   nöbetçi tetikte: %d": "ALARM: %d/10   ·   guards alert: %d",
	"DÜŞMAN ♥ %d/44   NİYET ⚔%d": "ENEMY ♥ %d/44   INTENT ⚔%d",
	"ZAFER — ÖDÜL SEÇ": "VICTORY — PICK A REWARD",
	"SEN ♥ %d/40   ·   deste %d kart": "YOU ♥ %d/40   ·   deck %d cards",
	"DÜŞMAN %d/%d   niyet ⚔%d": "ENEMY %d/%d   intent ⚔%d",
	"EŞ  %d/%d      HAMLE  %d      SÜRE  %d:%02d": "PAIRS  %d/%d      MOVES  %d      TIME  %d:%02d",
	"HAFIZA EŞİ": "MEMORY MATCH",
	"BAHİS: %s": "BET: %s",
	"BANKA: %d      BAHİS: %d": "BANK: %d      BET: %d",
	"SEN: %d kart  AI: %d kart  DESTE: %d": "YOU: %d cards  AI: %d cards  DECK: %d",
	"ÜS ♥ %d   ·   DALGA %d/%d   ·   💧 %d/%d": "BASE ♥ %d   ·   WAVE %d/%d   ·   💧 %d/%d",
	"EL DEĞERİ: %d      DESTE: %d": "HAND VALUE: %d      DECK: %d",
	"RENK KAÇIŞI": "COLOR ESCAPE",
	"MATCH-3 KART": "MATCH-3 CARDS",
	"KULE TIRMANIŞI": "TOWER CLIMB",
	"DÜŞMAN  ♥ %d/%d      NİYET: ⚔ %d": "ENEMY  ♥ %d/%d      INTENT: ⚔ %d",
	"BİZ:%d  RAKİP:%d  ·  KOZ %s": "US:%d  THEM:%d  ·  TRUMP %s",
	"%s\nKRUPİYE: %s      SEN: %d": "%s\nDEALER: %s      YOU: %d",
	"SEN Faz %d (%s)  ·  RAKİP Faz %d": "YOU Phase %d (%s)  ·  OPPONENT Phase %d",
	"SAVAŞ": "WAR",
	"Savaş": "War",
	"SEN: %d      KRUPİYE: %d": "YOU: %d      DEALER: %d",
	"DÜŞMAN ♥ %d/46   NİYET ⚔%d   ·   RELİK: %s": "ENEMY ♥ %d/46   INTENT ⚔%d   ·   RELIC: %s",
	"♥ %d/20      🗡 %s      ZİNDAN: %d": "♥ %d/20      🗡 %s      DUNGEON: %d",
	"EŞLEŞME  %d      STOK  %d": "MATCHES  %d      STOCK  %d",
	"DÜŞMAN KAHRAMAN  ♥ %d": "ENEMY HERO  ♥ %d",
	"PİŞTİ": "PISHTI",
	"SEN: %d kart      AI: %d kart      DESTE: %d": "YOU: %d cards      AI: %d cards      DECK: %d",
	# denetimde eklendi: tr() ile sarılı ama karşılığı olmayan metinler
	"ARAZI KOY (+1)": "PLAY LAND (+1)",
	"ENERJI TAK": "ATTACH ENERGY",
	"KONUM DEGISTIR": "CHANGE POSITION",
	"TUT": "HOLD",
	"TUT + ÇEK": "HOLD + DRAW",
	"ŞARJÖR": "MAGAZINE",
	"FAZ TAMAM! → %d": "PHASE DONE! → %d",
	"CALL": "CALL",
	"FOLD": "FOLD",
	# denetimde eklendi: veri tablosu adları ve oyun başlıkları
	"OKÇU": "ARCHER",
	"İMP": "IMP",
	"KLONDİKE": "KLONDIKE",
	"BÜYÜCÜ": "MAGE",
	"ŞÖVALYE": "KNIGHT",
	# denetimde eklendi: birim/aksiyon/kalıntı/tema adları ve poker elleri
	"GOBLİN": "GOBLIN",
	"ZOMBİ": "ZOMBIE",
	"GRİFON": "GRIFFIN",
	"TİTAN": "TITAN",
	"SÖVALYE": "KNIGHT",
	"BÖCEK": "BEETLE",
	"MAKİNE": "MACHINE",
	"OBELİSK": "OBELISK",
	"NİŞANCI": "MARKSMAN",
	"ÖNCÜ": "VANGUARD",
	"ÇAYLAK": "ROOKIE",
	"VAHŞİ": "FERAL",
	"UÇAN": "FLYER",
	"AĞIR": "HEAVY",
	"PSİŞİK": "PSYCHIC",
	"PIÇU": "PICHU",
	"YANKESİCİ": "PICKPOCKET",
	"VURUŞ": "STRIKE",
	"KESİK": "CUT",
	"DÜRT": "JAB",
	"ÖFKE": "RAGE",
	"SAVUŞTUR": "PARRY",
	"SÖNDÜR": "DOUSE",
	"İNFAZ": "EXECUTE",
	"ÇAL": "STEAL",
	"BÜYÜ": "SPELL",
	"ŞİMŞEK": "LIGHTNING",
	"ATEŞ": "FIRE",
	"DİKEN": "THORNS",
	"ÇUKUR": "PIT",
	"DELİK": "HOLE",
	"ENERJİ HALKASI (+1 enerji)": "ENERGY RING (+1 energy)",
	"KABUK (+8 başlangıç kalkanı)": "CARAPACE (+8 starting shield)",
	"KESKİN DİŞ (+2 vuruş hasarı)": "SHARP FANG (+2 strike damage)",
	"YÜREK (+10 can)": "HEART (+10 HP)",
	"DÖRTLÜ": "FOUR OF A KIND",
	"ÜÇLÜ": "THREE OF A KIND",
	"Klasik": "Classic",
	"İri İndeks": "Large Index",
	"Dört Köşe": "Four Corners",
	"Minimal": "Minimal",
	"Çerçeve": "Framed",
	"Dört Renk": "Four Colour",
	"Dev Orta": "Giant Centre",
	"Dizgi": "Typeset",
	"KENT": "STRAIGHT",
	"VALE+": "JACKS OR BETTER",
	"ROYAL FLUSH": "ROYAL FLUSH",
	"STRAIGHT FLUSH": "STRAIGHT FLUSH",
	"FULL HOUSE": "FULL HOUSE",
	"FLUSH": "FLUSH",
	"İKİ ÇİFT": "TWO PAIR",
	"KART ÇİFTİ": "CARD PAIRS",
	# denetimde eklendi: oyun durum mesajları ve faz/kart adları
	"Kartların — CALL ile flop": "Your cards — CALL to see the flop",
	"Senin sıran — ÇEK": "Your turn — DRAW",
	"DESTE çek": "Draw from the DECK",
	"DESTE ya da ATIK çek": "Draw from DECK or DISCARD",
	"DÜŞMAN %d/%d": "ENEMY %d/%d",
	"2 ÜÇLÜ SET": "2 SETS OF 3",
	"SET3 + DİZİ4": "SET3 + RUN4",
	"SET4 + DİZİ4": "SET4 + RUN4",
	"SAVUN": "DEFEND",
	"EZ": "BASH",
	# denetimde eklendi: oyun içi durum ve sonuç mesajları
	"%s bitti — sıradaki: %s": "%s done — next: %s",
	"AI KNOCK kazandı": "AI won the knock",
	"AL-DÖN! AI +%d": "PICK-UP! AI +%d",
	"ALARM! Yakalandın": "ALARM! You were caught",
	"ATEŞ ET / PALA / ŞARJÖR": "FIRE / CUTLASS / MAGAZINE",
	"BERABERE — pot bölüşüldü": "TIE — pot split",
	"Bir kart AT (kart seç → STOK ÇEK yerine tekrar dokun)": "DISCARD a card (pick a card → tap again instead of DRAW STOCK)",
	"BİZ %d  ·  RAKİP %d el": "US %d  ·  THEM %d tricks",
	"DALGA %d — KULE DİZ": "WAVE %d — PLACE TOWERS",
	"DÜŞMAN KAHRAMAN DÜŞTÜ!": "ENEMY HERO HAS FALLEN!",
	"DÜŞMAN YENİLDİ!": "ENEMY DEFEATED!",
	"DÜŞMAN İNDİRİLDİ!": "ENEMY TAKEN DOWN!",
	"DÜŞTÜN": "YOU FELL",
	"Faz henüz tamam değil: %s": "Phase not complete yet: %s",
	"GEÇERSİZ GRUP": "INVALID GROUP",
	"GEÇERSİZ MELD": "INVALID MELD",
	"GRUP SEÇ + AT": "PICK GROUP + DISCARD",
	"HEPSİ YENİLDİ!": "ALL DEFEATED!",
	"KAHRAMANIN DÜŞTÜ": "YOUR HERO HAS FALLEN",
	"KAYBETTİN  -%d": "YOU LOST  -%d",
	"KRUPİYE KAZANDI": "DEALER WINS",
	"RAKİP KAHRAMAN DÜŞTÜ!": "OPPONENT HERO HAS FALLEN!",
	"RELİK: %s": "RELIC: %s",
	"SAVAŞ!": "WAR!",
	"SOYGUN TAMAM! %d altın": "HEIST COMPLETE! %d gold",
	"STOK'U BİTİR": "EMPTY THE STOCK",
	"Senin sıran — ÇEK  (Faz: %s)": "Your turn — DRAW  (Phase: %s)",
	"TÜM DALGALAR PÜSKÜRTÜLDÜ!": "ALL WAVES REPELLED!",
	"ZAFER! 1 kart seç — deste büyür": "VICTORY! Pick 1 card — your deck grows",
	"ZİNDAN SAVUNULDU!": "DUNGEON DEFENDED!",
	"ZİNDAN TEMİZ!": "DUNGEON CLEARED!",
	"ÖLDÜN": "YOU DIED",
	"ÜS DÜŞTÜ": "BASE DESTROYED",
	"ŞARJÖR DOLDU": "MAGAZINE RELOADED",
	# denetimde eklendi: On Aşama faz adları
	"DİZİ 7": "RUN OF 7",
	"DİZİ 8": "RUN OF 8",
	"DİZİ 9": "RUN OF 9",
	"2 DÖRTLÜ SET": "2 SETS OF 4",
	"7 AYNI RENK": "7 OF ONE COLOR",
	"SET5 + SET2": "SET5 + SET2",
	"SET5 + SET3": "SET5 + SET3",
	"BAHİS SEÇ + DAĞIT": "PICK A BET + DEAL",
	# ── YENİ OYUNLAR: As Yukarı · Kuşatılmış Kale · Güzel Lucie · Boşluklar ──
	# "DAĞITIM" = kalan yeniden-dağıtım hakkı (Güzel Lucie / Boşluklar).
	"As Yukarı":
		"Aces Up",
	"Kuşatılmış Kale":
		"Beleaguered Castle",
	"Güzel Lucie":
		"La Belle Lucie",
	"Boşluklar":
		"Gaps",
	"AS YUKARI":
		"ACES UP",
	"KUŞATILMIŞ KALE":
		"BELEAGUERED CASTLE",
	"GÜZEL LUCIE":
		"LA BELLE LUCIE",
	"BOŞLUKLAR":
		"GAPS",
	"Temel yok — kartları at. Aynı takımın büyüğü küçüğü siler.":
		"No foundations — you discard instead. A higher card of the same suit clears the lower.",
	"Deste yok, şans yok. Kırk sekiz kart açık; sıralama sende.":
		"No stock, no luck. Forty-eight cards face up; finding the order is on you.",
	"On sekiz yelpaze, takımına göre diz. Tıkanınca iki kez karıştır.":
		"Eighteen fans, build down in suit. Stuck? Reshuffle — but only twice.",
	"Dört boşluk, tek doğru kart. Her satırı 2'den papaza diz.":
		"Four gaps, exactly one card fits each. Order every row from the 2 up to the king.",
	"DAĞITIM":
		"REDEALS",
	# ── YENİ OYUNLAR: Budala · Scopa · Krible · Kanasta ──────────────
	# Oyun adları uluslararası karşılıklarıyla verildi (Budala→Durak,
	# Krible→Cribbage, Kanasta→Canasta); Scopa her dilde aynı.
	"Budala":
		"Durak",
	"Scopa":
		"Scopa",
	"Krible":
		"Cribbage",
	"Kanasta":
		"Canasta",
	"BUDALA":
		"DURAK",
	"SCOPA":
		"SCOPA",
	"KRİBLE":
		"CRIBBAGE",
	"KANASTA":
		"CANASTA",
	"Saldır, savun, kartları yak. Elinde kart kalan son kişi kaybeder.":
		"Attack, defend, burn the cards. The last player still holding cards loses.",
	"Attığın kartın değeri masadaki toplama eşitse hepsini al. 11 puana koş.":
		"If your card's value equals a sum on the table, take them all. Race to 11.",
	"15'ler, çiftler, diziler — aynı el üç kez sayılır. 121 puana ilk ulaşan.":
		"Fifteens, pairs, runs — the same hand scores three times over. First to 121.",
	"Yedi kartlık perler kur. İki kanasta olmadan elini bitiremezsin.":
		"Build seven-card melds. You cannot go out without two canastas.",
	"AL":
		"TAKE",
	"AT":
		"DISCARD",
	"AÇILIŞ BARAJI YETMİYOR":
		"OPENING THRESHOLD NOT MET",
	"BOT":
		"BOT",
	"BOT KAZANDI":
		"BOT WINS",
	"BOT MASAYI ALDI":
		"BOT TOOK THE TABLE",
	"BUDALA SENSİN":
		"YOU ARE THE FOOL",
	"BİTİRMEK İÇİN 2 KANASTA GEREK":
		"GOING OUT NEEDS 2 CANASTAS",
	"EKLE ya da PAS":
		"ADD or PASS",
	"EL":
		"HAND",
	"GO — sen devam":
		"GO — you continue",
	"KART":
		"CARDS",
	"KARTLAR YANDI":
		"CARDS BURNED",
	"KOZ":
		"TRUMP",
	"KRİB":
		"CRIB",
	"KRİBE İKİ KART AT":
		"DISCARD TWO TO THE CRIB",
	"MASAYI ALDIN":
		"YOU TOOK THE TABLE",
	"PAS":
		"PASS",
	"PER":
		"SERİ AÇ",
	"PER KURULDU":
		"MELD LAID DOWN",
	"PER kur ya da AT":
		"MELD or DISCARD",
	"PERLERİN":
		"YOUR MELDS",
	"PUAN":
		"SCORE",
	"SAVUN ya da AL":
		"DEFEND or TAKE",
	"SAYMA TURU":
		"PEGGING",
	"SEN SALDIR":
		"YOUR ATTACK",
	"TOPLAM":
		"TOTAL",
	"YENİ EL":
		"NEW HAND",
	"YIĞIN":
		"PILE",
	"YIĞIN AL":
		"TAKE PILE",
	"YIĞIN SIFIRLANDI":
		"PILE RESET",
	"YIĞINI ALDIN":
		"YOU TOOK THE PILE",
	"ÇEK ile başla":
		"start by drawing",
	"ÇEK ya da YIĞIN AL":
		"DRAW or TAKE PILE",
	"SON KARTINI PERLEYEMEZSİN — 2 KANASTA GEREK":
		"YOU CANNOT MELD YOUR LAST CARD — 2 CANASTAS NEEDED",
	"YENİDEN DAĞIT":
		"REDEAL",
	"DÜŞMAN ♥ %d/46   ·   NİYET ⚔%d":
		"ENEMY ♥ %d/46   ·   INTENT ⚔%d",
	# ── PAYLAŞIM KARTI ───────────────────────────────────────────
	"PAYLAŞ":
		"SHARE",
	"%d hamle · %d:%02d":
		"%d moves · %d:%02d",
	"KAYDEDİLEMEDİ":
		"COULD NOT SAVE",
	"İNDİRİLENLER klasörüne kaydedildi":
		"Saved to your DOWNLOADS folder",
	"%s KAZANDI  (%d-%d)%s":
		"%s WON  (%d-%d)%s",
	"%s KAZANDI! +%d":
		"%s WON! +%d",
	"AI KAZANDI  %d-%d":
		"AI WON  %d-%d",
	"AI KNOCK — SEN %d, AI %d":
		"AI KNOCKS — YOU %d, AI %d",
	"AI YANIV — AI %d, SEN %d":
		"AI YANIV — AI %d, YOU %d",
	"ARAZI — mana tavani %d":
		"LAND — mana cap %d",
	"ASSAF! AI %d ≤ %d":
		"ASSAF! AI %d ≤ %d",
	"BLACKJACK!  +%d":
		"BLACKJACK!  +%d",
	"CEZA — SEN:%d  R1:%d  R2:%d  R3:%d":
		"PENALTY — YOU:%d  O1:%d  O2:%d  O3:%d",
	"DALGA %d":
		"WAVE %d",
	"EL 7'DEN FAZLA":
		"HAND OVER 7",
	"EL — SEN %d  R1 %d  R2 %d  R3 %d":
		"HAND — YOU %d  O1 %d  O2 %d  O3 %d",
	"ENERJI takildi":
		"ENERGY stalled",
	"FLOP":
		"FLOP",
	"GAUNTLET TAMAM!":
		"GAUNTLET CLEARED!",
	"KAZANDIN":
		"YOU WON",
	"KAZANDIN  %d-%d":
		"YOU WON  %d-%d",
	"KAZANDIN  +%d":
		"YOU WON  +%d",
	"KNOCK yapabilirsin":
		"You can KNOCK",
	"KNOCK! +%d (sen %d, AI %d)":
		"KNOCK! +%d (you %d, AI %d)",
	"KONTRAT: %s":
		"CONTRACT: %s",
	"KONUM: %s":
		"POSITION: %s",
	"KOZ: %s":
		"TRUMP: %s",
	"MANA %d — MİNYON OYNA":
		"MANA %d — PLAY A MINION",
	"MANA %d/%d":
		"MANA %d/%d",
	"MELD yap veya bir kart AT":
		"MELD or DISCARD a card",
	"OYNA'ya bas":
		"Press PLAY",
	"OYUNU KAZANDIN!":
		"YOU WON THE GAME!",
	"PAS — pot rakibe (%d)":
		"FOLD — pot to opponent (%d)",
	"RIVER":
		"RIVER",
	"Rakip oynuyor...":
		"Opponent is playing...",
	"Rakip: %s — kaybettin":
		"Opponent: %s — you lost",
	"SEN %d  ·  R1 %d  ·  R2 %d  ·  R3 %d puan":
		"YOU %d  ·  O1 %d  ·  O2 %d  ·  O3 %d points",
	"TEKRAR OYNA":
		"PLAY AGAIN",
	"TURN":
		"TURN",
	"YANIV! SEN %d, AI %d":
		"YANIV! YOU %d, AI %d",
	"ALEV":
		"FLAME",
	"MELEK":
		"ANGEL",
	"AYI":
		"BEAR",
	"BALYOZ":
		"SLEDGE",
	"BASKINCI":
		"RAIDER",
	"DEV":
		"GIANT",
	"DUMAN":
		"SMOKE",
	"EFSANE":
		"LEGEND",
	"EJDER":
		"DRAGON",
	"ELF":
		"ELF",
	"GOLEM":
		"GOLEM",
	"HARPİ":
		"HARPY",
	"HİDRA":
		"HYDRA",
	"KALKAN":
		"SHIELD",
	"KARA EJDER":
		"BLACK DRAGON",
	"KARANLIK":
		"DARKNESS",
	"KURIBOH":
		"KURIBOH",
	"KURT":
		"WOLF",
	"MIZRAK":
		"SPEAR",
	"PALA":
		"CUTLASS",
	"PATLAMA":
		"BLAST",
	"SAVUR":
		"SWING",
	"SEK-KES":
		"SKIP-CUT",
	"SET":
		"SET",
	"SIN":
		"LURK",
	"SOLUK":
		"PALE",
	"SOYGUN":
		"HEIST",
	"SU":
		"WATER",
	"SUR":
		"RAMPART",
	"TABANCA":
		"PISTOL",
	"TOP":
		"CANNON",
	"USTA":
		"MASTER",
	"VUR-KAP":
		"HIT-GRAB",
	"YAR":
		"CLEAVE",
	"YAYLIM":
		"VOLLEY",
	"%s   KOZ: %s":
		"%s   TRUMP: %s",
	"%s  ·  CEZA SEN:%d":
		"%s  ·  PENALTY YOU:%d",
	"BLACKJACK":
		"BLACKJACK",
	"DEADWOOD: %d      DESTE: %d":
		"DEADWOOD: %d      DECK: %d",
	"KASA: %d  ·  POT: %d":
		"BANK: %d  ·  POT: %d",
	"SEN  ♥ %d/%d   🛡 %d   ⚡ %d/3":
		"YOU  ♥ %d/%d   🛡 %d   ⚡ %d/3",
	"SEN ♥ %d/%d   🛡 %d   ⚡ %d/%d":
		"YOU ♥ %d/%d   🛡 %d   ⚡ %d/%d",
	"SEN ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d":
		"YOU ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d",
	"SEN ♥ %d/34   🛡 %d   ⚡ %d/3   ·   hedef #%d":
		"YOU ♥ %d/34   🛡 %d   ⚡ %d/3   ·   target #%d",
	"SEN ♥ %d/40   🛡 %d   ⚡ %d/3   ·   deste %d":
		"YOU ♥ %d/40   🛡 %d   ⚡ %d/3   ·   deck %d",
	"SEN: %d      AI: %d      STOK: %d":
		"YOU: %d      AI: %d      STOCK: %d",
	"SEN: %d  AI: %d  DESTE: %d":
		"YOU: %d  AI: %d  DECK: %d",
	"SKOR  %d":
		"SCORE  %d",
	"STOK: %d      DESTE: %d":
		"STOCK: %d      DECK: %d",
	"SEN  ♥ %d      MANA %d/%d":
		"YOU  ♥ %d      MANA %d/%d",
	"GERÇEK PARA YOK": "NO REAL MONEY",
	"Bu oyun bir kumarhane oyununun BENZETİMİDİR. Gerçek para kullanılmaz, jeton satın alınamaz ve kazanılan hiçbir şeyin maddi karşılığı yoktur. Buradaki başarı, gerçek kumarda başarı anlamına GELMEZ.": "This game is a SIMULATION of a casino game. No real money is used, chips cannot be purchased, and nothing won here has any monetary value. Success here does NOT indicate success in real gambling.",
	"ANLADIM": "I UNDERSTAND",
},
"de": {
	# ── Künye (perde) ─────────────────────────────────────────────────────
	# Gizlilik satırları sudoku-mozaik ile BİREBİR aynı anahtar/karşılık.
	"— GİZLİLİK —": "— DATENSCHUTZ —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "Dieses Spiel erhebt KEINE personenbezogenen Daten.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Verantwortlicher: Umut Amal · Türkiye",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.": "Spielstände bleiben auf dem Gerät und verschwinden beim Löschen.",
	"MÜZİK — © Umuty, özgün": "MUSIK — © Umuty, eigen",
	"Kod ile bestelendi (tools/assets/muzik.py)": "Mit Code komponiert (tools/assets/muzik.py)",
	"SES EFEKTLERİ — Kenney.nl (CC0)": "SOUNDEFFEKTE — Kenney.nl (CC0)",
	"YAZI TİPLERİ — Sora, Space Grotesk (OFL)": "SCHRIFTARTEN — Sora, Space Grotesk (OFL)",
	"MOTOR — Godot Engine (MIT) · godotengine.org": "ENGINE — Godot Engine (MIT) · godotengine.org",
	"KART GÖRSELLERİ — %100 özgün, kod-çizimli": "KARTENGRAFIK — 100% eigen, im Code gezeichnet",
	"İnternet bağlantısı kullanılmaz; reklam ve analiz yoktur.": "Es wird keine Internetverbindung genutzt; keine Werbung, keine Analyse.",
	"%d ROZET": "%d ABZEICHEN",
	"KİLİTLİ — %d ROZET GEREKLİ (şu an %d)": "GESPERRT — %d ABZEICHEN NÖTIG (du hast %d)",
	"yok": "keine",
	"DÜŞMAN": "GEGNER",
	"DÜŞMAN %d": "GEGNER %d",
	"NÖBETÇİ": "WACHE",
	"niyet": "Absicht",
	"tetikte": "alarmiert",
	"konum:%s": "Haltung:%s",
	"DEF": "VER",
	"ATK": "ANG",
	"enerji:%s": "Energie:%s",
	"hazir": "bereit",
	"kullanildi": "genutzt",
	"arazi:%s": "Land:%s",
	"kondu": "gelegt",
	"bos": "keins",
	"%d mermi": "%d Schuss",
	"TÜM %d": "ALLE %d",
	"EL ALMAZ": "KEINE STICHE",
	"KUPA ALMAZ": "KEINE HERZEN",
	"KIZ ALMAZ": "KEINE DAMEN",
	"RIFKI": "HERZ-KÖNIG",
	"BACCARAT": "BACCARA",
	"Baccarat": "Baccara",
	"CASINO": "CASSINO",
	"Casino": "Cassino",
	"MANA ARENASI": "MANA-ARENA",
	"CRAZY EIGHTS": "MAU-MAU",
	"Crazy Eights": "Mau-Mau",
	"GIN RUMMY": "GIN ROMMÉ",
	"Gin Rummy": "Gin Rommé",
	"RUMMY 500": "ROMMÉ 500",
	"TEXAS HOLD'EM": "TEXAS HOLD'EM",
	"TRIPLE MATCH": "DREIERPAAR",
	"Triple Match": "Dreierpaar",
	"VIDEO POKER": "VIDEOPOKER",
	"Video Poker": "Videopoker",
	"RAKİP ♥ %d": "GEGNER ♥ %d",
	"minyon seç → hedef; alan boşsa üstte kahraman": "Diener wählen → Ziel; ist das Feld leer, triff den Helden",
	"AYARLAR": "EINSTELLUNGEN",
	"MÜZİK": "MUSIK",
	"SES EFEKTLERİ": "SOUNDEFFEKTE",
	"TİTREŞİM": "VIBRATION",
	"AÇIK": "AN",
	"KAPALI": "AUS",
	"KÜNYE": "MITWIRKENDE",
	"VERİYİ SIFIRLA": "DATEN LÖSCHEN",
	"DEVAM ET": "WEITER",
	"‹ ANA MENÜ": "‹ HAUPTMENÜ",
	"KAPAT": "SCHLIESSEN",
	"VAZGEÇ": "ABBRECHEN",
	"SİL": "LÖSCHEN",
	"TÜM İLERLEME SİLİNSİN Mİ?": "GESAMTEN FORTSCHRITT LÖSCHEN?",
	"Rekorlar, kazanımlar ve tema seçimi sıfırlanır.": "Rekorde, Erfolge und Themenwahl werden zurückgesetzt.",
	"DİL": "SPRACHE", "KART YÜZÜ": "KARTENVORDERSEITE",
	"TÜM KART OYUNLARI · %d OYUN": "ALLE KARTENSPIELE · %d SPIELE",
	"BÖLÜM İLERLEMESİ · %d/%d ★": "KAPITELFORTSCHRITT · %d/%d ★",
	"SIRADAKİ: %s": "ALS NÄCHSTES: %s",
	"TEMA — ": "THEMA — ",
	"KATEGORİLER": "KATEGORIEN",
	"‹ KATEGORİLER": "‹ KATEGORIEN",
	"%d oyun  ›": "%d Spiele  ›",
	"OYNA  ▶": "SPIELEN  ▶",
	"YAKINDA": "DEMNÄCHST",
	"‹ kaydır ›": "‹ wischen ›",
	"Klasik Solitaire": "Klassische Solitaire",
	"Eşleştirme / Bulmaca": "Paare / Puzzle",
	"Strateji": "Strategie",
	"Deck Builder / Roguelike": "Deckbau / Roguelike",
	"Kart Savaşı (CCG)": "Kartenduell (CCG)",
	"Kule Savunma + Kart": "Tower Defense + Karten",
	"Casual": "Casual",
	"Klasik Yeşil": "Klassisches Grün",
	"Gece Mavisi": "Mitternachtsblau",
	"Bordo Kadife": "Bordeaux-Samt",
	"Kömür & Altın": "Anthrazit & Gold",
	"Mor Alacakaranlık": "Purpurne Dämmerung",
	"Ahşap Masa": "Holztisch",
	# <URETILEN_TEMA_ADLARI_DE>
	"Klasik Salon": "Klassik-Salon", "Dokuma Loca": "Gewebe-Loge",
	"Cilalı Ahşap": "Poliertes Holz", "Fırçalı Metal": "Gebürsteter Stahl",
	"Mermer Kule": "Marmorturm", "Deri Kulüp": "Leder-Klub",
	"Kadife Gece": "Samtnacht", "Neon Cam": "Neonglas",
	"Zümrüt Dokuma": "Smaragd-Gewebe", "Safir Dokuma": "Saphir-Gewebe",
	"Menekşe Dokuma": "Veilchen-Gewebe", "Yakut Dokuma": "Rubin-Gewebe",
	"Bakır Dokuma": "Kupfer-Gewebe", "Zeytin Dokuma": "Oliven-Gewebe",
	"Ametist Ahşap": "Amethyst-Holz", "Mercan Ahşap": "Korallen-Holz",
	"Amber Ahşap": "Bernstein-Holz", "Yosun Ahşap": "Moos-Holz",
	"Turkuaz Ahşap": "Türkis-Holz", "Kobalt Ahşap": "Kobalt-Holz",
	"Zeytin Metal": "Oliven-Stahl", "Zümrüt Metal": "Smaragd-Stahl",
	"Safir Metal": "Saphir-Stahl", "Menekşe Metal": "Veilchen-Stahl",
	"Yakut Metal": "Rubin-Stahl", "Bakır Metal": "Kupfer-Stahl",
	"Kobalt Mermer": "Kobalt-Marmor", "Ametist Mermer": "Amethyst-Marmor",
	"Mercan Mermer": "Korallen-Marmor", "Amber Mermer": "Bernstein-Marmor",
	"Yosun Mermer": "Moos-Marmor", "Turkuaz Mermer": "Türkis-Marmor",
	"Bakır Deri": "Kupfer-Leder", "Zeytin Deri": "Oliven-Leder",
	"Zümrüt Deri": "Smaragd-Leder", "Safir Deri": "Saphir-Leder",
	"Menekşe Deri": "Veilchen-Leder", "Yakut Deri": "Rubin-Leder",
	"Turkuaz Kadife": "Türkis-Samt", "Kobalt Kadife": "Kobalt-Samt",
	"Ametist Kadife": "Amethyst-Samt", "Mercan Kadife": "Korallen-Samt",
	"Amber Kadife": "Bernstein-Samt", "Yosun Kadife": "Moos-Samt",
	"Yakut Neon": "Rubin-Neon", "Bakır Neon": "Kupfer-Neon",
	"Zeytin Neon": "Oliven-Neon", "Zümrüt Neon": "Smaragd-Neon",
	"Safir Neon": "Saphir-Neon", "Menekşe Neon": "Veilchen-Neon",
	# </URETILEN_TEMA_ADLARI_DE>
	"Hafıza Eşi": "Memory-Paare",
	"Kart Çifti": "Kartenpaare",
	"Match-3 Kart": "Match-3-Karten",
	"Kule Tırmanışı": "Turmaufstieg",
	"Mana Arenası": "Mana-Arena",
	"Sıra Düellosu": "Zug-Duell",
	"Canavar Arenası": "Monster-Arena",
	"Diyar Büyücüleri": "Reich-Magier",
	"Enerji Ustaları": "Energie-Meister",
	"Gizem Yolu": "Mysterienpfad",
	"Renk Kaçışı": "Farbflucht",
	"Sıra Yığını": "Reihenstapel",
	"On Aşama": "Zehn Phasen",
	"ENERJİ USTALARI": "ENERGIE-MEISTER",
	"GİZEM YOLU": "MYSTERIENPFAD",
	"ÇANTA ZİNDANI": "TASCHEN-VERLIES",
	"Çanta Zindanı": "Taschen-Verlies",
	"KALKAN DESTESİ": "SCHILD-DECK",
	"Kalkan Destesi": "Schild-Deck",
	"GÖLGE HIRSIZI": "SCHATTENDIEB",
	"Gölge Hırsızı": "Schattendieb",
	"ZİNDAN IZGARASI": "VERLIES-GITTER",
	"Zindan Izgarası": "Verlies-Gitter",
	"ÜÇ YALAN": "DREI LÜGEN",
	"Üç Yalan": "Drei Lügen",
	"GÖKTAŞI SEFERİ": "METEORLAUF",
	"Göktaşı Seferi": "Meteorlauf",
	"ON AŞAMA": "ZEHN PHASEN",
	"KORSAN DESTESİ": "PIRATEN-DECK",
	"Korsan Destesi": "Piraten-Deck",
	"KAÇAK SEFER": "GESETZLOSEN-LAUF",
	"Kaçak Sefer": "Gesetzlosen-Lauf",
	"SIRA YIĞINI": "REIHENSTAPEL",
	"CANAVAR ARENASI": "MONSTER-ARENA",
	"DİYAR BÜYÜCÜLERİ": "REICH-MAGIER",
	"SIRA DÜELLOSU": "ZUG-DUELL",
	"Texas Hold'em": "Texas Hold'em",
	"Pişti": "Pişti",
	"Batak": "Batak",
	"YENİ": "NEU",
	"GERİ AL": "RÜCKGÄNGIG",
	"TUR BİTİR": "ZUG BEENDEN",
	"DALGA / TUR BİTİR": "WELLE / ZUG BEENDEN",
	"KAZANDIN!": "GEWONNEN!",
	"YENİLDİN": "BESIEGT",
	"KAYBETTİN": "VERLOREN",
	"BERABERE": "REMIS",
	"TAMAM!": "FERTIG!",
	"DEVAM": "WEITER",
	"OYNA": "SPIELEN",
	"DAĞIT": "GEBEN",
	"ÇEK": "ZIEHEN",
	"DUR": "HALTEN",
	"AT + ÇEK": "ABLEGEN + ZIEHEN",
	"DESTE": "STAPEL",
	"ATIK": "ABLAGE",
	"SERİ AÇ": "AUSLEGEN",
	"KAPA": "KLOPFEN",
	"YANIV": "YANIV",
	"STOK ÇEK": "VOM VORRAT ZIEHEN",
	"YERLEŞTİR": "PLATZIEREN",
	"OYUNCU": "SPIELER",
	"BANKO": "BANK",
	"RAKİP": "GEGNER",
	"SEN": "DU",
	"KRUPİYE": "GEBER",
	"SEN OYNA": "DU BIST DRAN",
	"EL ALINDI": "STICH GEHOLT",
	"RAKİP KAZANDI": "GEGNER GEWINNT",
	"AI KAZANDI": "KI GEWINNT",
	"YAKALANDIN": "ERWISCHT",
	"KART OYNA": "KARTE SPIELEN",
	"BİR KART OYNA": "SPIELE EINE KARTE",
	"BİR KART AT": "LEGE EINE KARTE AB",
	"BİR KART SEÇ": "WÄHLE EINE KARTE",
	"KULE DİZ": "TÜRME SETZEN",
	"KART SEÇ → KAREYE TUZAK KUR": "KARTE WÄHLEN → FALLE AUFS FELD",
	"KART SEÇ → ŞERİDE KUR": "KARTE WÄHLEN → AUF DIE BAHN",
	"MİNYON OYNA": "DIENER SPIELEN",
	"HEDEF SEÇ + KART OYNA": "ZIEL WÄHLEN + KARTE SPIELEN",
	"SÜRE DOLDU": "ZEIT UM",
	"HAMLE": "ZÜGE",
	"SÜRE": "ZEIT",
	"SEN OYNA   KOZ: ": "DU BIST DRAN   TRUMPF: ",
	"Klasik tek-el solitaire. Renk sırasına diz, dört temeli tamamla.": "Klassisches Solitaire. Nach Farbe ordnen, vier Fundamente füllen.",
	"Sekiz sütun. Aynı takımdan K'dan A'ya dizileri topla.": "Acht Spalten. Sammle Folgen von K bis A derselben Farbe.",
	"Tüm kartlar açık, dört boş hücre. Neredeyse her dağıtım çözülür.": "Alle Karten offen, vier freie Zellen. Fast jede Verteilung ist lösbar.",
	"Piramidi erit: toplamı 13 eden kart çiftlerini kaldır.": "Schmilz die Pyramide: entferne Kartenpaare mit Summe 13.",
	"Üç tepe. Bir üstü ya da altı olan kartları zincirle süpür.": "Drei Gipfel. Räume Karten eins höher oder tiefer in Ketten ab.",
	"Tek vuruşla masayı temizle. Sıralı kartları zincirle.": "Räume den Tisch in einem Zug. Verkette aufeinanderfolgende Karten.",
	"Klondike'ın cesur akrabası — kapalıların üstündeki grupları bile taşı.": "Der mutige Verwandte von Klondike — verschiebe sogar Gruppen über verdeckten Karten.",
	"İki deste, iki sıra. Sabır isteyen zorlu klasik.": "Zwei Decks, zwei Reihen. Ein Klassiker, der Geduld verlangt.",
	"Rezervden beslen, temelleri kur. Hızlı ve bağımlılık yapan.": "Nähre dich aus der Reserve, baue die Fundamente. Schnell und fesselnd.",
	"Örümceğin akrabası. Kapalılar arasından K–A dizileri çıkar.": "Ein Verwandter von Spider. Ziehe K–A-Folgen aus den verdeckten Karten.",
	"Kapalı kartları çevir, eşleri bul. Hafızanı sına.": "Decke Karten auf, finde die Paare. Teste dein Gedächtnis.",
	"Üçlü eşleştir. Katmanları temizle, kombolar yap.": "Bilde Dreiergruppen. Räume Schichten ab, baue Kombos.",
	"Üç veya fazlasını hizala, tahtayı patlat.": "Reihe drei oder mehr auf und lass das Brett platzen.",
	"Hızlı çift bulma. Zamana karşı reflekslerin.": "Schnelles Paarefinden. Deine Reflexe gegen die Uhr.",
	"Kupa toplama! En az ceza puanı kazandırır — ya da ayı vur.": "Herzen sammeln! Die wenigsten Strafpunkte gewinnen — oder hol dir alles.",
	"Maça koz. İhalede söz verdiğin el sayısını tuttur.": "Pik ist Trumpf. Halte die angesagte Stichzahl.",
	"Dört kişilik hızlı koz oyunu. Ortağınla yarış.": "Schnelles Trumpfspiel zu viert. Kämpfe mit deinem Partner.",
	"Türk klasiği. 10 ve valeye dikkat, pişti yakala.": "Türkischer Klassiker. Achte auf 10 und Bube, fang ein Pişti.",
	"Koz maça. İhale ver, elleri topla, sözünü tut.": "Pik als Trumpf. Biete, sammle Stiche, halte dein Wort.",
	"On el, on farklı ceza. En düşük toplam kazanır.": "Zehn Runden, zehn Strafen. Die niedrigste Summe gewinnt.",
	"Elini 7'nin altına indir, 'Yaniv!' de. Blöf riskli.": "Bring dein Blatt unter 7 und sag „Yaniv!“. Bluffen ist riskant.",
	"Masadaki kartları yakala, build yap, puan topla.": "Fange Karten vom Tisch, baue Builds, sammle Punkte.",
	"Setler ve diziler kur, elini kapat. Klasik rummy.": "Bilde Sätze und Folgen, schließ dein Blatt. Klassisches Rommé.",
	"Diziler ve gruplarla 500 puana ilk ulaşan kazanır.": "Wer mit Folgen und Gruppen zuerst 500 Punkte erreicht, gewinnt.",
	"Kule tırman, desteni büyüt. Her savaş yeni kartlar.": "Erklimme den Turm, vergrößere dein Deck. Jeder Kampf bringt neue Karten.",
	"Tek zindan ızgarası. Kartlarını akıllıca oyna, hayatta kal.": "Ein Verlies-Raster. Spiel deine Karten klug und überlebe.",
	"Gölgelerde ilerle, muhafızları atlat, hazineyi çal.": "Schleich durch die Schatten, umgeh die Wachen, stiehl den Schatz.",
	"6 düşmanlık gauntlet. Kazandıkça deste güçlensin.": "Ein Parcours mit 6 Gegnern. Mit jedem Sieg wird dein Deck stärker.",
	"Deste kur, canavarları devir, patronla yüzleş.": "Bau dein Deck, besiege Monster, stell dich dem Boss.",
	"Kahraman seç, kombolar kur, kaderi bük.": "Wähle einen Helden, baue Kombos, beuge das Schicksal.",
	"Korsan roguelike. Ganimet topla, mürettebatını yönet.": "Piraten-Roguelike. Sammle Beute, führe deine Crew.",
	"Mana harca, minyon çağır, rakip kahramanı devir.": "Gib Mana aus, rufe Diener, besiege den gegnerischen Helden.",
	"Sıra sıra saldır ve savun. Nexus'u koru.": "Greif an und verteidige im Wechsel. Schütze den Nexus.",
	"Canavar çağır, tuzak kur, can puanını sıfırla.": "Beschwöre Monster, stell Fallen, bring die Lebenspunkte auf null.",
	"Arazi bas, büyü yap, kudretli yaratıklar çağır.": "Spiel Länder, wirke Zauber, rufe mächtige Kreaturen.",
	"Enerji bağla, evrimleş, rakibi bayılt.": "Lege Energie an, entwickle dich, setz den Gegner außer Gefecht.",
	"Şeritleri savun, birim çağır, dalgaları püskürt.": "Verteidige die Bahnen, rufe Einheiten, schlag die Wellen zurück.",
	"Koridora tuzak kur, canavarları üsse varmadan durdur.": "Stell Fallen im Gang, stopp die Monster vor der Basis.",
	"Kuleler diz, odak ateşiyle akını kes.": "Setz Türme, brich den Ansturm mit gebündeltem Feuer.",
	"21'e en yakın ol, kasayı geç. Kumarhane klasiği.": "Komm 21 am nächsten, schlag die Bank. Casino-Klassiker.",
	"Beş kart çek, en iyi poker elini tut, öde.": "Zieh fünf Karten, halte das beste Pokerblatt, kassiere.",
	"İki gizli, beş ortak kart. Blöf ve strateji.": "Zwei verdeckte, fünf offene Karten. Bluff und Strategie.",
	"Oyuncu mu banker mi? En yalın kumarhane oyunu.": "Spieler oder Bank? Das schlichteste Casino-Spiel.",
	"En yüksek kart kazanır. Savaşta şansını dene.": "Die höchste Karte gewinnt. Versuch dein Glück im Krieg.",
	"Renk ya da sayı uydur, elini ilk bitir. Renk-atma oyunlarının atası.": "Passe Farbe oder Zahl an, leg zuerst ab. Der Urahn der Ablegespiele.",
	"Renk-sayı eşle, +2/+4 fırlat, son kartta seslen.": "Farbe/Zahl anpassen, +2/+4 werfen, bei der letzten Karte ansagen.",
	"Sıralı yığınları temizle, stok desteni ilk bitir.": "Räum die Reihenstapel ab, leere zuerst deinen Vorrat.",
	"On aşamayı sırayla tamamla. Setler ve diziler yarışı.": "Schließ zehn Phasen der Reihe nach ab. Wettlauf der Sätze und Folgen.",
	"EL  SEN:%d  R1:%d  R2:%d  R3:%d": "STICHE  DU:%d  G1:%d  G2:%d  G3:%d",
	"RAKİP ♥ %d   (minyon seç → hedef; alan boşsa üstte kahraman)": "GEGNER ♥ %d   (Diener wählen → Ziel; bei leerem Feld der Held oben)",
	"TÜRKÇE": "TÜRKISCH",
	"ALARM: %d/10   ·   nöbetçi tetikte: %d": "ALARM: %d/10   ·   Wachen alarmiert: %d",
	"DÜŞMAN ♥ %d/44   NİYET ⚔%d": "GEGNER ♥ %d/44   ABSICHT ⚔%d",
	"ZAFER — ÖDÜL SEÇ": "SIEG — BELOHNUNG WÄHLEN",
	"SEN ♥ %d/40   ·   deste %d kart": "DU ♥ %d/40   ·   Deck %d Karten",
	"DÜŞMAN %d/%d   niyet ⚔%d": "GEGNER %d/%d   Absicht ⚔%d",
	"EŞ  %d/%d      HAMLE  %d      SÜRE  %d:%02d": "PAARE  %d/%d      ZÜGE  %d      ZEIT  %d:%02d",
	"HAFIZA EŞİ": "MEMORY-PAARE",
	"BAHİS: %s": "EINSATZ: %s",
	"BANKA: %d      BAHİS: %d": "BANK: %d      EINSATZ: %d",
	"SEN: %d kart  AI: %d kart  DESTE: %d": "DU: %d Karten  KI: %d Karten  STAPEL: %d",
	"ÜS ♥ %d   ·   DALGA %d/%d   ·   💧 %d/%d": "BASIS ♥ %d   ·   WELLE %d/%d   ·   💧 %d/%d",
	"EL DEĞERİ: %d      DESTE: %d": "BLATTWERT: %d      STAPEL: %d",
	"RENK KAÇIŞI": "FARBFLUCHT",
	"MATCH-3 KART": "MATCH-3-KARTEN",
	"KULE TIRMANIŞI": "TURMAUFSTIEG",
	"DÜŞMAN  ♥ %d/%d      NİYET: ⚔ %d": "GEGNER  ♥ %d/%d      ABSICHT: ⚔ %d",
	"BİZ:%d  RAKİP:%d  ·  KOZ %s": "WIR:%d  SIE:%d  ·  TRUMPF %s",
	"%s\nKRUPİYE: %s      SEN: %d": "%s\nGEBER: %s      DU: %d",
	"SEN Faz %d (%s)  ·  RAKİP Faz %d": "DU Phase %d (%s)  ·  GEGNER Phase %d",
	"SAVAŞ": "KRIEG",
	"Savaş": "Krieg",
	"SEN: %d      KRUPİYE: %d": "DU: %d      GEBER: %d",
	"DÜŞMAN ♥ %d/46   NİYET ⚔%d   ·   RELİK: %s": "GEGNER ♥ %d/46   ABSICHT ⚔%d   ·   RELIKT: %s",
	"♥ %d/20      🗡 %s      ZİNDAN: %d": "♥ %d/20      🗡 %s      VERLIES: %d",
	"EŞLEŞME  %d      STOK  %d": "PAARE  %d      VORRAT  %d",
	"DÜŞMAN KAHRAMAN  ♥ %d": "GEGNERISCHER HELD  ♥ %d",
	"PİŞTİ": "PISHTI",
	"SEN: %d kart      AI: %d kart      DESTE: %d": "DU: %d Karten      KI: %d Karten      STAPEL: %d",
	"ARAZI KOY (+1)": "LAND SPIELEN (+1)",
	"ENERJI TAK": "ENERGIE ANLEGEN",
	"KONUM DEGISTIR": "POSITION WECHSELN",
	"TUT": "HALTEN",
	"TUT + ÇEK": "HALTEN + ZIEHEN",
	"ŞARJÖR": "MAGAZIN",
	"FAZ TAMAM! → %d": "PHASE GESCHAFFT! → %d",
	"CALL": "MITGEHEN",
	"FOLD": "PASSEN",
	"OKÇU": "BOGENSCHÜTZE",
	"İMP": "IMP",
	"KLONDİKE": "KLONDIKE",
	"BÜYÜCÜ": "MAGIER",
	"ŞÖVALYE": "RITTER",
	"GOBLİN": "GOBLIN",
	"ZOMBİ": "ZOMBIE",
	"GRİFON": "GREIF",
	"TİTAN": "TITAN",
	"SÖVALYE": "RITTER",
	"BÖCEK": "KÄFER",
	"MAKİNE": "MASCHINE",
	"OBELİSK": "OBELISK",
	"NİŞANCI": "SCHÜTZE",
	"ÖNCÜ": "VORHUT",
	"ÇAYLAK": "NEULING",
	"VAHŞİ": "WILD",
	"UÇAN": "FLIEGER",
	"AĞIR": "SCHWER",
	"PSİŞİK": "PSYCHO",
	"PIÇU": "PICHU",
	"YANKESİCİ": "TASCHENDIEB",
	"VURUŞ": "SCHLAG",
	"KESİK": "SCHNITT",
	"DÜRT": "STOSS",
	"ÖFKE": "WUT",
	"SAVUŞTUR": "PARIEREN",
	"SÖNDÜR": "LÖSCHEN",
	"İNFAZ": "HINRICHTUNG",
	"ÇAL": "STEHLEN",
	"BÜYÜ": "ZAUBER",
	"ŞİMŞEK": "BLITZ",
	"ATEŞ": "FEUER",
	"DİKEN": "DORNEN",
	"ÇUKUR": "GRUBE",
	"DELİK": "LOCH",
	"ENERJİ HALKASI (+1 enerji)": "ENERGIERING (+1 Energie)",
	"KABUK (+8 başlangıç kalkanı)": "PANZER (+8 Startschild)",
	"KESKİN DİŞ (+2 vuruş hasarı)": "SCHARFZAHN (+2 Schlagschaden)",
	"YÜREK (+10 can)": "HERZ (+10 Leben)",
	"DÖRTLÜ": "VIERLING",
	"ÜÇLÜ": "DRILLING",
	"Klasik": "Klassisch",
	"İri İndeks": "Großer Index",
	"Dört Köşe": "Vier Ecken",
	"Minimal": "Minimal",
	"Çerçeve": "Gerahmt",
	"Dört Renk": "Vierfarbig",
	"Dev Orta": "Riesiges Zentrum",
	"Dizgi": "Satzbild",
	"KENT": "STRASSE",
	"VALE+": "BUBEN ODER BESSER",
	"ROYAL FLUSH": "ROYAL FLUSH",
	"STRAIGHT FLUSH": "STRAIGHT FLUSH",
	"FULL HOUSE": "FULL HOUSE",
	"FLUSH": "FLUSH",
	"İKİ ÇİFT": "ZWEI PAARE",
	"KART ÇİFTİ": "KARTENPAARE",
	"Kartların — CALL ile flop": "Deine Karten — mit MITGEHEN zum Flop",
	"Senin sıran — ÇEK": "Du bist dran — ZIEHEN",
	"DESTE çek": "Vom STAPEL ziehen",
	"DESTE ya da ATIK çek": "Von STAPEL oder ABLAGE ziehen",
	"DÜŞMAN %d/%d": "GEGNER %d/%d",
	"2 ÜÇLÜ SET": "2 DRILLINGE",
	"SET3 + DİZİ4": "SATZ3 + FOLGE4",
	"SET4 + DİZİ4": "SATZ4 + FOLGE4",
	"SAVUN": "VERTEIDIGEN",
	"EZ": "ZERSCHMETTERN",
	"%s bitti — sıradaki: %s": "%s beendet — als Nächstes: %s",
	"AI KNOCK kazandı": "KI gewinnt durch Klopfen",
	"AL-DÖN! AI +%d": "AUFNEHMEN! KI +%d",
	"ALARM! Yakalandın": "ALARM! Du wurdest erwischt",
	"ATEŞ ET / PALA / ŞARJÖR": "FEUERN / SÄBEL / MAGAZIN",
	"BERABERE — pot bölüşüldü": "UNENTSCHIEDEN — Pot geteilt",
	"Bir kart AT (kart seç → STOK ÇEK yerine tekrar dokun)": "Lege eine Karte AB (Karte wählen → statt VORRAT erneut tippen)",
	"BİZ %d  ·  RAKİP %d el": "WIR %d  ·  SIE %d Stiche",
	"DALGA %d — KULE DİZ": "WELLE %d — TÜRME SETZEN",
	"DÜŞMAN KAHRAMAN DÜŞTÜ!": "GEGNERISCHER HELD GEFALLEN!",
	"DÜŞMAN YENİLDİ!": "GEGNER BESIEGT!",
	"DÜŞMAN İNDİRİLDİ!": "GEGNER AUSGESCHALTET!",
	"DÜŞTÜN": "DU BIST GEFALLEN",
	"Faz henüz tamam değil: %s": "Phase noch nicht geschafft: %s",
	"GEÇERSİZ GRUP": "UNGÜLTIGE GRUPPE",
	"GEÇERSİZ MELD": "UNGÜLTIGES MELD",
	"GRUP SEÇ + AT": "GRUPPE WÄHLEN + ABLEGEN",
	"HEPSİ YENİLDİ!": "ALLE BESIEGT!",
	"KAHRAMANIN DÜŞTÜ": "DEIN HELD IST GEFALLEN",
	"KAYBETTİN  -%d": "VERLOREN  -%d",
	"KRUPİYE KAZANDI": "GEBER GEWINNT",
	"RAKİP KAHRAMAN DÜŞTÜ!": "GEGNERISCHER HELD GEFALLEN!",
	"RELİK: %s": "RELIKT: %s",
	"SAVAŞ!": "KRIEG!",
	"SOYGUN TAMAM! %d altın": "RAUB GESCHAFFT! %d Gold",
	"STOK'U BİTİR": "LEERE DEN VORRAT",
	"Senin sıran — ÇEK  (Faz: %s)": "Du bist dran — ZIEHEN  (Phase: %s)",
	"TÜM DALGALAR PÜSKÜRTÜLDÜ!": "ALLE WELLEN ABGEWEHRT!",
	"ZAFER! 1 kart seç — deste büyür": "SIEG! Wähle 1 Karte — dein Deck wächst",
	"ZİNDAN SAVUNULDU!": "VERLIES VERTEIDIGT!",
	"ZİNDAN TEMİZ!": "VERLIES GESÄUBERT!",
	"ÖLDÜN": "DU BIST GESTORBEN",
	"ÜS DÜŞTÜ": "BASIS ZERSTÖRT",
	"ŞARJÖR DOLDU": "MAGAZIN GELADEN",
	"DİZİ 7": "FOLGE 7",
	"DİZİ 8": "FOLGE 8",
	"DİZİ 9": "FOLGE 9",
	"2 DÖRTLÜ SET": "2 VIERLINGE",
	"7 AYNI RENK": "7 GLEICHE FARBE",
	"SET5 + SET2": "SATZ5 + SATZ2",
	"SET5 + SET3": "SATZ5 + SATZ3",
	"BAHİS SEÇ + DAĞIT": "EINSATZ WÄHLEN + GEBEN",
	# ── YENİ OYUNLAR: As Yukarı · Kuşatılmış Kale · Güzel Lucie · Boşluklar ──
	# "DAĞITIM" = kalan yeniden-dağıtım hakkı (Güzel Lucie / Boşluklar).
	"As Yukarı":
		"Asse hoch",
	"Kuşatılmış Kale":
		"Belagerte Burg",
	"Güzel Lucie":
		"La Belle Lucie",
	"Boşluklar":
		"Lücken",
	"AS YUKARI":
		"ASSE HOCH",
	"KUŞATILMIŞ KALE":
		"BELAGERTE BURG",
	"GÜZEL LUCIE":
		"LA BELLE LUCIE",
	"BOŞLUKLAR":
		"LÜCKEN",
	"Temel yok — kartları at. Aynı takımın büyüğü küçüğü siler.":
		"Keine Basis — du wirfst ab. Eine höhere Karte derselben Farbe räumt die niedrigere weg.",
	"Deste yok, şans yok. Kırk sekiz kart açık; sıralama sende.":
		"Kein Talon, kein Glück. Achtundvierzig offene Karten; die Reihenfolge findest du.",
	"On sekiz yelpaze, takımına göre diz. Tıkanınca iki kez karıştır.":
		"Achtzehn Fächer, in der Farbe absteigend. Steckst du fest? Neu mischen — nur zweimal.",
	"Dört boşluk, tek doğru kart. Her satırı 2'den papaza diz.":
		"Vier Lücken, in jede passt genau eine Karte. Ordne jede Reihe von der 2 bis zum König.",
	"DAĞITIM":
		"NEUGEBEN",
	# ── YENİ OYUNLAR: Budala · Scopa · Krible · Kanasta ──────────────
	# Oyun adları uluslararası karşılıklarıyla verildi (Budala→Durak,
	# Krible→Cribbage, Kanasta→Canasta); Scopa her dilde aynı.
	"Budala":
		"Durak",
	"Scopa":
		"Scopa",
	"Krible":
		"Cribbage",
	"Kanasta":
		"Canasta",
	"BUDALA":
		"DURAK",
	"SCOPA":
		"SCOPA",
	"KRİBLE":
		"CRIBBAGE",
	"KANASTA":
		"CANASTA",
	"Saldır, savun, kartları yak. Elinde kart kalan son kişi kaybeder.":
		"Angreifen, verteidigen, Karten abwerfen. Wer zuletzt Karten hält, verliert.",
	"Attığın kartın değeri masadaki toplama eşitse hepsini al. 11 puana koş.":
		"Entspricht dein Kartenwert einer Summe auf dem Tisch, nimm alles. Bis 11.",
	"15'ler, çiftler, diziler — aynı el üç kez sayılır. 121 puana ilk ulaşan.":
		"Fünfzehner, Paare, Läufe — dieselbe Hand zählt dreifach. Wer zuerst 121 hat.",
	"Yedi kartlık perler kur. İki kanasta olmadan elini bitiremezsin.":
		"Baue Kombinationen aus sieben Karten. Ohne zwei Canastas kein Beenden.",
	"AL":
		"NEHMEN",
	"AT":
		"ABWERFEN",
	"AÇILIŞ BARAJI YETMİYOR":
		"ERÖFFNUNGSSCHWELLE NICHT ERREICHT",
	"BOT":
		"BOT",
	"BOT KAZANDI":
		"BOT GEWINNT",
	"BOT MASAYI ALDI":
		"BOT NIMMT DEN TISCH",
	"BUDALA SENSİN":
		"DU BIST DER DURAK",
	"BİTİRMEK İÇİN 2 KANASTA GEREK":
		"ZUM BEENDEN BRAUCHST DU 2 CANASTAS",
	"EKLE ya da PAS":
		"ANLEGEN oder PASSEN",
	"EL":
		"HAND",
	"GO — sen devam":
		"GO — du machst weiter",
	"KART":
		"KARTEN",
	"KARTLAR YANDI":
		"KARTEN ABGEWORFEN",
	"KOZ":
		"TRUMPF",
	"KRİB":
		"CRIB",
	"KRİBE İKİ KART AT":
		"ZWEI KARTEN IN DEN CRIB",
	"MASAYI ALDIN":
		"DU NIMMST DEN TISCH",
	"PAS":
		"PASSEN",
	"PER":
		"AUSLEGEN",
	"PER KURULDU":
		"KOMBINATION AUSGELEGT",
	"PER kur ya da AT":
		"AUSLEGEN oder ABWERFEN",
	"PERLERİN":
		"DEINE KOMBINATIONEN",
	"PUAN":
		"PUNKTE",
	"SAVUN ya da AL":
		"VERTEIDIGEN oder NEHMEN",
	"SAYMA TURU":
		"ZÄHLRUNDE",
	"SEN SALDIR":
		"DU GREIFST AN",
	"TOPLAM":
		"SUMME",
	"YENİ EL":
		"NEUE RUNDE",
	"YIĞIN":
		"STAPEL",
	"YIĞIN AL":
		"STAPEL NEHMEN",
	"YIĞIN SIFIRLANDI":
		"STAPEL ZURÜCKGESETZT",
	"YIĞINI ALDIN":
		"DU NIMMST DEN STAPEL",
	"ÇEK ile başla":
		"beginne mit ZIEHEN",
	"ÇEK ya da YIĞIN AL":
		"ZIEHEN oder STAPEL NEHMEN",
	"SON KARTINI PERLEYEMEZSİN — 2 KANASTA GEREK":
		"DU DARFST DEINE LETZTE KARTE NICHT AUSLEGEN — 2 CANASTAS NÖTIG",
	"YENİDEN DAĞIT":
		"NEU GEBEN",
	"DÜŞMAN ♥ %d/46   ·   NİYET ⚔%d":
		"GEGNER ♥ %d/46   ·   ABSICHT ⚔%d",
	# ── PAYLAŞIM KARTI ───────────────────────────────────────────
	"PAYLAŞ":
		"TEILEN",
	"%d hamle · %d:%02d":
		"%d Züge · %d:%02d",
	"KAYDEDİLEMEDİ":
		"SPEICHERN FEHLGESCHLAGEN",
	"İNDİRİLENLER klasörüne kaydedildi":
		"Im Ordner DOWNLOADS gespeichert",
	"%s KAZANDI  (%d-%d)%s":
		"%s GEWINNT  (%d-%d)%s",
	"%s KAZANDI! +%d":
		"%s GEWINNT! +%d",
	"AI KAZANDI  %d-%d":
		"KI GEWINNT  %d-%d",
	"AI KNOCK — SEN %d, AI %d":
		"KI KLOPFT — DU %d, KI %d",
	"AI YANIV — AI %d, SEN %d":
		"KI YANIV — KI %d, DU %d",
	"ARAZI — mana tavani %d":
		"LAND — Mana-Grenze %d",
	"ASSAF! AI %d ≤ %d":
		"ASSAF! KI %d ≤ %d",
	"BLACKJACK!  +%d":
		"BLACKJACK!  +%d",
	"CEZA — SEN:%d  R1:%d  R2:%d  R3:%d":
		"STRAFE — DU:%d  G1:%d  G2:%d  G3:%d",
	"DALGA %d":
		"WELLE %d",
	"EL 7'DEN FAZLA":
		"HAND ÜBER 7",
	"EL — SEN %d  R1 %d  R2 %d  R3 %d":
		"HAND — DU %d  G1 %d  G2 %d  G3 %d",
	"ENERJI takildi":
		"ENERGIE stockt",
	"FLOP":
		"FLOP",
	"GAUNTLET TAMAM!":
		"GAUNTLET GESCHAFFT!",
	"KAZANDIN":
		"DU GEWINNST",
	"KAZANDIN  %d-%d":
		"DU GEWINNST  %d-%d",
	"KAZANDIN  +%d":
		"DU GEWINNST  +%d",
	"KNOCK yapabilirsin":
		"Du kannst KLOPFEN",
	"KNOCK! +%d (sen %d, AI %d)":
		"KLOPF! +%d (du %d, KI %d)",
	"KONTRAT: %s":
		"KONTRAKT: %s",
	"KONUM: %s":
		"POSITION: %s",
	"KOZ: %s":
		"TRUMPF: %s",
	"MANA %d — MİNYON OYNA":
		"MANA %d — DIENER SPIELEN",
	"MANA %d/%d":
		"MANA %d/%d",
	"MELD yap veya bir kart AT":
		"MELDE oder LEGE eine Karte ab",
	"OYNA'ya bas":
		"Drücke SPIELEN",
	"OYUNU KAZANDIN!":
		"DU HAST DAS SPIEL GEWONNEN!",
	"PAS — pot rakibe (%d)":
		"PASSEN — Pot an Gegner (%d)",
	"RIVER":
		"RIVER",
	"Rakip oynuyor...":
		"Gegner ist am Zug...",
	"Rakip: %s — kaybettin":
		"Gegner: %s — du hast verloren",
	"SEN %d  ·  R1 %d  ·  R2 %d  ·  R3 %d puan":
		"DU %d  ·  G1 %d  ·  G2 %d  ·  G3 %d Punkte",
	"TEKRAR OYNA":
		"NOCHMAL SPIELEN",
	"TURN":
		"TURN",
	"YANIV! SEN %d, AI %d":
		"YANIV! DU %d, KI %d",
	"ALEV":
		"FLAMME",
	"MELEK":
		"ENGEL",
	"AYI":
		"BÄR",
	"BALYOZ":
		"VORSCHLAG",
	"BASKINCI":
		"PLÜNDERER",
	"DEV":
		"RIESE",
	"DUMAN":
		"RAUCH",
	"EFSANE":
		"LEGENDE",
	"EJDER":
		"DRACHE",
	"ELF":
		"ELF",
	"GOLEM":
		"GOLEM",
	"HARPİ":
		"HARPYIE",
	"HİDRA":
		"HYDRA",
	"KALKAN":
		"SCHILD",
	"KARA EJDER":
		"SCHWARZDRACHE",
	"KARANLIK":
		"DUNKELHEIT",
	"KURIBOH":
		"KURIBOH",
	"KURT":
		"WOLF",
	"MIZRAK":
		"SPEER",
	"PALA":
		"ENTERMESSER",
	"PATLAMA":
		"EXPLOSION",
	"SAVUR":
		"SCHWUNG",
	"SEK-KES":
		"SPRUNG-SCHNITT",
	"SET":
		"SET",
	"SIN":
		"LAUERN",
	"SOLUK":
		"BLASS",
	"SOYGUN":
		"RAUBZUG",
	"SU":
		"WASSER",
	"SUR":
		"WALL",
	"TABANCA":
		"PISTOLE",
	"TOP":
		"KANONE",
	"USTA":
		"MEISTER",
	"VUR-KAP":
		"SCHLAG-GRIFF",
	"YAR":
		"SPALTEN",
	"YAYLIM":
		"SALVE",
	"%s   KOZ: %s":
		"%s   TRUMPF: %s",
	"%s  ·  CEZA SEN:%d":
		"%s  ·  STRAFE DU:%d",
	"BLACKJACK":
		"BLACKJACK",
	"DEADWOOD: %d      DESTE: %d":
		"DEADWOOD: %d      STAPEL: %d",
	"KASA: %d  ·  POT: %d":
		"BANK: %d  ·  POT: %d",
	"SEN  ♥ %d/%d   🛡 %d   ⚡ %d/3":
		"DU  ♥ %d/%d   🛡 %d   ⚡ %d/3",
	"SEN ♥ %d/%d   🛡 %d   ⚡ %d/%d":
		"DU ♥ %d/%d   🛡 %d   ⚡ %d/%d",
	"SEN ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d":
		"DU ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d",
	"SEN ♥ %d/34   🛡 %d   ⚡ %d/3   ·   hedef #%d":
		"DU ♥ %d/34   🛡 %d   ⚡ %d/3   ·   Ziel #%d",
	"SEN ♥ %d/40   🛡 %d   ⚡ %d/3   ·   deste %d":
		"DU ♥ %d/40   🛡 %d   ⚡ %d/3   ·   Stapel %d",
	"SEN: %d      AI: %d      STOK: %d":
		"DU: %d      KI: %d      STAPEL: %d",
	"SEN: %d  AI: %d  DESTE: %d":
		"DU: %d  KI: %d  STAPEL: %d",
	"SKOR  %d":
		"PUNKTE  %d",
	"STOK: %d      DESTE: %d":
		"STAPEL: %d      NACHZIEHSTAPEL: %d",
	"SEN  ♥ %d      MANA %d/%d":
		"DU  ♥ %d      MANA %d/%d",
	"GERÇEK PARA YOK": "KEIN ECHTES GELD",
	"Bu oyun bir kumarhane oyununun BENZETİMİDİR. Gerçek para kullanılmaz, jeton satın alınamaz ve kazanılan hiçbir şeyin maddi karşılığı yoktur. Buradaki başarı, gerçek kumarda başarı anlamına GELMEZ.": "Dieses Spiel ist eine SIMULATION eines Casinospiels. Es wird kein echtes Geld verwendet, Chips können nicht gekauft werden, und Gewinne haben keinen Geldwert. Erfolg hier bedeutet KEINEN Erfolg beim echten Glücksspiel.",
	"ANLADIM": "VERSTANDEN",
},
"es": {
	# ── Künye (perde) ─────────────────────────────────────────────────────
	# Gizlilik satırları sudoku-mozaik ile BİREBİR aynı anahtar/karşılık.
	"— GİZLİLİK —": "— PRIVACIDAD —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "Este juego NO recoge datos personales.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Responsable de datos: Umut Amal · Türkiye",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.": "Tus partidas se guardan solo en tu dispositivo y se borran con el juego.",
	"MÜZİK — © Umuty, özgün": "MÚSICA — © Umuty, original",
	"Kod ile bestelendi (tools/assets/muzik.py)": "Compuesta con código (tools/assets/muzik.py)",
	"SES EFEKTLERİ — Kenney.nl (CC0)": "EFECTOS DE SONIDO — Kenney.nl (CC0)",
	"YAZI TİPLERİ — Sora, Space Grotesk (OFL)": "TIPOGRAFÍAS — Sora, Space Grotesk (OFL)",
	"MOTOR — Godot Engine (MIT) · godotengine.org": "MOTOR — Godot Engine (MIT) · godotengine.org",
	"KART GÖRSELLERİ — %100 özgün, kod-çizimli": "ARTE DE CARTAS — 100% original, dibujado con código",
	"İnternet bağlantısı kullanılmaz; reklam ve analiz yoktur.": "No se usa conexión a internet; no hay anuncios ni analítica.",
	"%d ROZET": "%d INSIGNIAS",
	"KİLİTLİ — %d ROZET GEREKLİ (şu an %d)": "BLOQUEADO — NECESITA %d INSIGNIAS (tienes %d)",
	"yok": "ninguna",
	"DÜŞMAN": "ENEMIGO",
	"DÜŞMAN %d": "ENEMIGO %d",
	"NÖBETÇİ": "GUARDIA",
	"niyet": "intención",
	"tetikte": "en alerta",
	"konum:%s": "postura:%s",
	"DEF": "DEF",
	"ATK": "ATQ",
	"enerji:%s": "energía:%s",
	"hazir": "lista",
	"kullanildi": "usada",
	"arazi:%s": "tierra:%s",
	"kondu": "jugada",
	"bos": "ninguna",
	"%d mermi": "%d balas",
	"TÜM %d": "TODOS %d",
	"EL ALMAZ": "SIN BAZAS",
	"KUPA ALMAZ": "SIN CORAZONES",
	"KIZ ALMAZ": "SIN DAMAS",
	"RIFKI": "REY DE CORAZONES",
	"BACCARAT": "BACARÁ",
	"Baccarat": "Bacará",
	"CASINO": "CASSINO",
	"Casino": "Cassino",
	"MANA ARENASI": "ARENA DE MANÁ",
	"CRAZY EIGHTS": "OCHO LOCO",
	"Crazy Eights": "Ocho Loco",
	"GIN RUMMY": "GIN RUMMY",
	"Gin Rummy": "Gin Rummy",
	"RUMMY 500": "RUMMY 500",
	"TEXAS HOLD'EM": "TEXAS HOLD'EM",
	"TRIPLE MATCH": "TRÍO",
	"Triple Match": "Trío",
	"VIDEO POKER": "VIDEOPÓQUER",
	"Video Poker": "Videopóquer",
	"RAKİP ♥ %d": "RIVAL ♥ %d",
	"minyon seç → hedef; alan boşsa üstte kahraman": "elige un esbirro → objetivo; si el tablero está vacío, ataca al héroe",
	"AYARLAR": "AJUSTES",
	"MÜZİK": "MÚSICA",
	"SES EFEKTLERİ": "EFECTOS DE SONIDO",
	"TİTREŞİM": "VIBRACIÓN",
	"AÇIK": "SÍ",
	"KAPALI": "NO",
	"KÜNYE": "CRÉDITOS",
	"VERİYİ SIFIRLA": "BORRAR DATOS",
	"DEVAM ET": "CONTINUAR",
	"‹ ANA MENÜ": "‹ MENÚ PRINCIPAL",
	"KAPAT": "CERRAR",
	"VAZGEÇ": "CANCELAR",
	"SİL": "BORRAR",
	"TÜM İLERLEME SİLİNSİN Mİ?": "¿BORRAR TODO EL PROGRESO?",
	"Rekorlar, kazanımlar ve tema seçimi sıfırlanır.": "Se reiniciarán récords, logros y el tema elegido.",
	"DİL": "IDIOMA", "KART YÜZÜ": "CARA DE LA CARTA",
	"TÜM KART OYUNLARI · %d OYUN": "TODOS LOS JUEGOS DE CARTAS · %d JUEGOS",
	"BÖLÜM İLERLEMESİ · %d/%d ★": "PROGRESO DE CAPÍTULO · %d/%d ★",
	"SIRADAKİ: %s": "SIGUIENTE: %s",
	"TEMA — ": "TEMA — ",
	"KATEGORİLER": "CATEGORÍAS",
	"‹ KATEGORİLER": "‹ CATEGORÍAS",
	"%d oyun  ›": "%d juegos  ›",
	"OYNA  ▶": "JUGAR  ▶",
	"YAKINDA": "PRÓXIMAMENTE",
	"‹ kaydır ›": "‹ desliza ›",
	"Klasik Solitaire": "Solitario clásico",
	"Eşleştirme / Bulmaca": "Parejas / Puzle",
	"Strateji": "Estrategia",
	"Deck Builder / Roguelike": "Constructor de mazos / Roguelike",
	"Kart Savaşı (CCG)": "Duelo de cartas (CCG)",
	"Kule Savunma + Kart": "Defensa de torres + cartas",
	"Casual": "Casual",
	"Klasik Yeşil": "Verde clásico",
	"Gece Mavisi": "Azul medianoche",
	"Bordo Kadife": "Terciopelo burdeos",
	"Kömür & Altın": "Carbón y oro",
	"Mor Alacakaranlık": "Crepúsculo púrpura",
	"Ahşap Masa": "Mesa de madera",
	# <URETILEN_TEMA_ADLARI_ES>
	"Klasik Salon": "Salón Clásico", "Dokuma Loca": "Sala Tejida",
	"Cilalı Ahşap": "Roble Pulido", "Fırçalı Metal": "Acero Cepillado",
	"Mermer Kule": "Torre de Mármol", "Deri Kulüp": "Club de Cuero",
	"Kadife Gece": "Noche de Terciopelo", "Neon Cam": "Vidrio Neón",
	"Zümrüt Dokuma": "Tejido Esmeralda", "Safir Dokuma": "Tejido Zafiro",
	"Menekşe Dokuma": "Tejido Violeta", "Yakut Dokuma": "Tejido Rubí",
	"Bakır Dokuma": "Tejido Cobre", "Zeytin Dokuma": "Tejido Oliva",
	"Ametist Ahşap": "Roble Amatista", "Mercan Ahşap": "Roble Coral",
	"Amber Ahşap": "Roble Ámbar", "Yosun Ahşap": "Roble Musgo",
	"Turkuaz Ahşap": "Roble Turquesa", "Kobalt Ahşap": "Roble Cobalto",
	"Zeytin Metal": "Acero Oliva", "Zümrüt Metal": "Acero Esmeralda",
	"Safir Metal": "Acero Zafiro", "Menekşe Metal": "Acero Violeta",
	"Yakut Metal": "Acero Rubí", "Bakır Metal": "Acero Cobre",
	"Kobalt Mermer": "Mármol Cobalto", "Ametist Mermer": "Mármol Amatista",
	"Mercan Mermer": "Mármol Coral", "Amber Mermer": "Mármol Ámbar",
	"Yosun Mermer": "Mármol Musgo", "Turkuaz Mermer": "Mármol Turquesa",
	"Bakır Deri": "Cuero Cobre", "Zeytin Deri": "Cuero Oliva",
	"Zümrüt Deri": "Cuero Esmeralda", "Safir Deri": "Cuero Zafiro",
	"Menekşe Deri": "Cuero Violeta", "Yakut Deri": "Cuero Rubí",
	"Turkuaz Kadife": "Terciopelo Turquesa", "Kobalt Kadife": "Terciopelo Cobalto",
	"Ametist Kadife": "Terciopelo Amatista", "Mercan Kadife": "Terciopelo Coral",
	"Amber Kadife": "Terciopelo Ámbar", "Yosun Kadife": "Terciopelo Musgo",
	"Yakut Neon": "Neón Rubí", "Bakır Neon": "Neón Cobre",
	"Zeytin Neon": "Neón Oliva", "Zümrüt Neon": "Neón Esmeralda",
	"Safir Neon": "Neón Zafiro", "Menekşe Neon": "Neón Violeta",
	# </URETILEN_TEMA_ADLARI_ES>
	"Hafıza Eşi": "Parejas de memoria",
	"Kart Çifti": "Parejas de cartas",
	"Match-3 Kart": "Cartas Match-3",
	"Kule Tırmanışı": "Ascenso a la Torre",
	"Mana Arenası": "Arena de Maná",
	"Sıra Düellosu": "Duelo por Turnos",
	"Canavar Arenası": "Arena de Monstruos",
	"Diyar Büyücüleri": "Magos del Reino",
	"Enerji Ustaları": "Maestros de Energía",
	"Gizem Yolu": "Senda del Misterio",
	"Renk Kaçışı": "Fuga de Colores",
	"Sıra Yığını": "Pila de Secuencia",
	"On Aşama": "Diez Fases",
	"ENERJİ USTALARI": "MAESTROS DE ENERGÍA",
	"GİZEM YOLU": "SENDA DEL MISTERIO",
	"ÇANTA ZİNDANI": "MAZMORRA DE BOLSA",
	"Çanta Zindanı": "Mazmorra de Bolsa",
	"KALKAN DESTESİ": "MAZO ESCUDO",
	"Kalkan Destesi": "Mazo Escudo",
	"GÖLGE HIRSIZI": "LADRÓN DE SOMBRAS",
	"Gölge Hırsızı": "Ladrón de Sombras",
	"ZİNDAN IZGARASI": "REJILLA DE MAZMORRA",
	"Zindan Izgarası": "Rejilla de Mazmorra",
	"ÜÇ YALAN": "TRES MENTIRAS",
	"Üç Yalan": "Tres Mentiras",
	"GÖKTAŞI SEFERİ": "CARRERA DE METEOROS",
	"Göktaşı Seferi": "Carrera de Meteoros",
	"ON AŞAMA": "DIEZ FASES",
	"KORSAN DESTESİ": "MAZO PIRATA",
	"Korsan Destesi": "Mazo Pirata",
	"KAÇAK SEFER": "CARRERA FORAJIDA",
	"Kaçak Sefer": "Carrera Forajida",
	"SIRA YIĞINI": "PILA DE SECUENCIA",
	"CANAVAR ARENASI": "ARENA DE MONSTRUOS",
	"DİYAR BÜYÜCÜLERİ": "MAGOS DEL REINO",
	"SIRA DÜELLOSU": "DUELO POR TURNOS",
	"Texas Hold'em": "Texas Hold'em",
	"Pişti": "Pişti",
	"Batak": "Batak",
	"YENİ": "NUEVO",
	"GERİ AL": "DESHACER",
	"TUR BİTİR": "TERMINAR TURNO",
	"DALGA / TUR BİTİR": "OLEADA / TERMINAR TURNO",
	"KAZANDIN!": "¡GANASTE!",
	"YENİLDİN": "DERROTADO",
	"KAYBETTİN": "PERDISTE",
	"BERABERE": "EMPATE",
	"TAMAM!": "¡LISTO!",
	"DEVAM": "CONTINUAR",
	"OYNA": "JUGAR",
	"DAĞIT": "REPARTIR",
	"ÇEK": "ROBAR",
	"DUR": "PLANTARSE",
	"AT + ÇEK": "DESCARTAR + ROBAR",
	"DESTE": "MAZO",
	"ATIK": "DESCARTE",
	"SERİ AÇ": "BAJARSE",
	"KAPA": "CERRAR",
	"YANIV": "YANIV",
	"STOK ÇEK": "ROBAR DEL STOCK",
	"YERLEŞTİR": "COLOCAR",
	"OYUNCU": "JUGADOR",
	"BANKO": "BANCA",
	"RAKİP": "RIVAL",
	"SEN": "TÚ",
	"KRUPİYE": "CRUPIER",
	"SEN OYNA": "TU TURNO",
	"EL ALINDI": "BAZA GANADA",
	"RAKİP KAZANDI": "GANA EL RIVAL",
	"AI KAZANDI": "GANA LA IA",
	"YAKALANDIN": "TE ATRAPARON",
	"KART OYNA": "JUGAR CARTA",
	"BİR KART OYNA": "JUEGA UNA CARTA",
	"BİR KART AT": "DESCARTA UNA CARTA",
	"BİR KART SEÇ": "ELIGE UNA CARTA",
	"KULE DİZ": "COLOCAR TORRES",
	"KART SEÇ → KAREYE TUZAK KUR": "ELIGE CARTA → PON TRAMPA EN LA CASILLA",
	"KART SEÇ → ŞERİDE KUR": "ELIGE CARTA → DESPLIEGA EN EL CARRIL",
	"MİNYON OYNA": "JUGAR ESBIRRO",
	"HEDEF SEÇ + KART OYNA": "ELIGE OBJETIVO + JUEGA CARTA",
	"SÜRE DOLDU": "TIEMPO AGOTADO",
	"HAMLE": "MOVIMIENTOS",
	"SÜRE": "TIEMPO",
	"SEN OYNA   KOZ: ": "TU TURNO   TRIUNFO: ",
	"Klasik tek-el solitaire. Renk sırasına diz, dört temeli tamamla.": "Solitario clásico. Ordena por color y completa los cuatro cimientos.",
	"Sekiz sütun. Aynı takımdan K'dan A'ya dizileri topla.": "Ocho columnas. Reúne secuencias de K a A del mismo palo.",
	"Tüm kartlar açık, dört boş hücre. Neredeyse her dağıtım çözülür.": "Todas las cartas visibles y cuatro celdas libres. Casi todo reparto tiene solución.",
	"Piramidi erit: toplamı 13 eden kart çiftlerini kaldır.": "Derrite la pirámide: retira parejas que sumen 13.",
	"Üç tepe. Bir üstü ya da altı olan kartları zincirle süpür.": "Tres picos. Encadena cartas una arriba o una abajo.",
	"Tek vuruşla masayı temizle. Sıralı kartları zincirle.": "Limpia la mesa de una tacada. Encadena cartas consecutivas.",
	"Klondike'ın cesur akrabası — kapalıların üstündeki grupları bile taşı.": "El pariente audaz del Klondike: mueve incluso grupos sobre cartas tapadas.",
	"İki deste, iki sıra. Sabır isteyen zorlu klasik.": "Dos barajas, dos filas. Un clásico exigente que pide paciencia.",
	"Rezervden beslen, temelleri kur. Hızlı ve bağımlılık yapan.": "Aliméntate de la reserva y levanta los cimientos. Rápido y adictivo.",
	"Örümceğin akrabası. Kapalılar arasından K–A dizileri çıkar.": "Pariente del Spider. Extrae secuencias de K a A entre las tapadas.",
	"Kapalı kartları çevir, eşleri bul. Hafızanı sına.": "Voltea cartas y encuentra las parejas. Pon a prueba tu memoria.",
	"Üçlü eşleştir. Katmanları temizle, kombolar yap.": "Empareja de tres en tres. Limpia capas y encadena combos.",
	"Üç veya fazlasını hizala, tahtayı patlat.": "Alinea tres o más y haz estallar el tablero.",
	"Hızlı çift bulma. Zamana karşı reflekslerin.": "Encuentra parejas a toda prisa. Tus reflejos contra el reloj.",
	"Kupa toplama! En az ceza puanı kazandırır — ya da ayı vur.": "¡A recoger corazones! Gana quien menos penalice… o quien se lleve todo.",
	"Maça koz. İhalede söz verdiğin el sayısını tuttur.": "Picas es triunfo. Cumple las bazas que apostaste.",
	"Dört kişilik hızlı koz oyunu. Ortağınla yarış.": "Juego de triunfo rápido para cuatro. Compite con tu pareja.",
	"Türk klasiği. 10 ve valeye dikkat, pişti yakala.": "Clásico turco. Ojo al 10 y a la jota; caza un pişti.",
	"Koz maça. İhale ver, elleri topla, sözünü tut.": "Picas como triunfo. Apuesta, recoge bazas y cumple tu palabra.",
	"On el, on farklı ceza. En düşük toplam kazanır.": "Diez manos, diez penalizaciones. Gana el total más bajo.",
	"Elini 7'nin altına indir, 'Yaniv!' de. Blöf riskli.": "Baja tu mano de 7 y di «¡Yaniv!». Farolear es arriesgado.",
	"Masadaki kartları yakala, build yap, puan topla.": "Captura cartas de la mesa, haz builds y suma puntos.",
	"Setler ve diziler kur, elini kapat. Klasik rummy.": "Forma tríos y escaleras, y cierra tu mano. Rummy clásico.",
	"Diziler ve gruplarla 500 puana ilk ulaşan kazanır.": "Gana quien llegue primero a 500 puntos con escaleras y grupos.",
	"Kule tırman, desteni büyüt. Her savaş yeni kartlar.": "Escala la torre y agranda tu mazo. Cada combate trae cartas nuevas.",
	"Tek zindan ızgarası. Kartlarını akıllıca oyna, hayatta kal.": "Una rejilla de mazmorra. Juega bien tus cartas y sobrevive.",
	"Gölgelerde ilerle, muhafızları atlat, hazineyi çal.": "Avanza entre sombras, esquiva a los guardias y roba el tesoro.",
	"6 düşmanlık gauntlet. Kazandıkça deste güçlensin.": "Un desafío de 6 enemigos. Cada victoria refuerza tu mazo.",
	"Deste kur, canavarları devir, patronla yüzleş.": "Construye tu mazo, derriba monstruos y enfréntate al jefe.",
	"Kahraman seç, kombolar kur, kaderi bük.": "Elige héroe, encadena combos y dobla el destino.",
	"Korsan roguelike. Ganimet topla, mürettebatını yönet.": "Roguelike pirata. Reúne botín y dirige a tu tripulación.",
	"Mana harca, minyon çağır, rakip kahramanı devir.": "Gasta maná, invoca esbirros y derriba al héroe rival.",
	"Sıra sıra saldır ve savun. Nexus'u koru.": "Ataca y defiende por turnos. Protege el Nexo.",
	"Canavar çağır, tuzak kur, can puanını sıfırla.": "Invoca monstruos, tiende trampas y deja los puntos de vida a cero.",
	"Arazi bas, büyü yap, kudretli yaratıklar çağır.": "Juega tierras, lanza hechizos e invoca criaturas poderosas.",
	"Enerji bağla, evrimleş, rakibi bayılt.": "Asigna energía, evoluciona y debilita al rival.",
	"Şeritleri savun, birim çağır, dalgaları püskürt.": "Defiende los carriles, invoca unidades y repele las oleadas.",
	"Koridora tuzak kur, canavarları üsse varmadan durdur.": "Pon trampas en el pasillo y frena a los monstruos antes de la base.",
	"Kuleler diz, odak ateşiyle akını kes.": "Coloca torres y corta la avalancha con fuego concentrado.",
	"21'e en yakın ol, kasayı geç. Kumarhane klasiği.": "Acércate a 21 y gana a la banca. Clásico de casino.",
	"Beş kart çek, en iyi poker elini tut, öde.": "Roba cinco cartas, conserva la mejor mano de póquer y cobra.",
	"İki gizli, beş ortak kart. Blöf ve strateji.": "Dos cartas ocultas y cinco comunitarias. Farol y estrategia.",
	"Oyuncu mu banker mi? En yalın kumarhane oyunu.": "¿Jugador o banca? El juego de casino más simple.",
	"En yüksek kart kazanır. Savaşta şansını dene.": "Gana la carta más alta. Prueba tu suerte en la guerra.",
	"Renk ya da sayı uydur, elini ilk bitir. Renk-atma oyunlarının atası.": "Haz coincidir color o número y quédate sin cartas. El antepasado de los juegos de descarte.",
	"Renk-sayı eşle, +2/+4 fırlat, son kartta seslen.": "Empareja color y número, lanza +2/+4 y avisa en la última.",
	"Sıralı yığınları temizle, stok desteni ilk bitir.": "Limpia las pilas en orden y vacía tu stock el primero.",
	"On aşamayı sırayla tamamla. Setler ve diziler yarışı.": "Completa diez fases en orden. Carrera de tríos y escaleras.",
	"EL  SEN:%d  R1:%d  R2:%d  R3:%d": "BAZAS  TÚ:%d  R1:%d  R2:%d  R3:%d",
	"RAKİP ♥ %d   (minyon seç → hedef; alan boşsa üstte kahraman)": "RIVAL ♥ %d   (elige esbirro → objetivo; con mesa vacía, el héroe arriba)",
	"TÜRKÇE": "TURCO",
	"ALARM: %d/10   ·   nöbetçi tetikte: %d": "ALARMA: %d/10   ·   guardias en alerta: %d",
	"DÜŞMAN ♥ %d/44   NİYET ⚔%d": "ENEMIGO ♥ %d/44   INTENCIÓN ⚔%d",
	"ZAFER — ÖDÜL SEÇ": "VICTORIA — ELIGE RECOMPENSA",
	"SEN ♥ %d/40   ·   deste %d kart": "TÚ ♥ %d/40   ·   mazo %d cartas",
	"DÜŞMAN %d/%d   niyet ⚔%d": "ENEMIGO %d/%d   intención ⚔%d",
	"EŞ  %d/%d      HAMLE  %d      SÜRE  %d:%02d": "PAREJAS  %d/%d      MOV.  %d      TIEMPO  %d:%02d",
	"HAFIZA EŞİ": "PAREJAS DE MEMORIA",
	"BAHİS: %s": "APUESTA: %s",
	"BANKA: %d      BAHİS: %d": "BANCA: %d      APUESTA: %d",
	"SEN: %d kart  AI: %d kart  DESTE: %d": "TÚ: %d cartas  IA: %d cartas  MAZO: %d",
	"ÜS ♥ %d   ·   DALGA %d/%d   ·   💧 %d/%d": "BASE ♥ %d   ·   OLEADA %d/%d   ·   💧 %d/%d",
	"EL DEĞERİ: %d      DESTE: %d": "VALOR DE MANO: %d      MAZO: %d",
	"RENK KAÇIŞI": "FUGA DE COLORES",
	"MATCH-3 KART": "CARTAS MATCH-3",
	"KULE TIRMANIŞI": "ASCENSO A LA TORRE",
	"DÜŞMAN  ♥ %d/%d      NİYET: ⚔ %d": "ENEMIGO  ♥ %d/%d      INTENCIÓN: ⚔ %d",
	"BİZ:%d  RAKİP:%d  ·  KOZ %s": "NOSOTROS:%d  ELLOS:%d  ·  TRIUNFO %s",
	"%s\nKRUPİYE: %s      SEN: %d": "%s\nCRUPIER: %s      TÚ: %d",
	"SEN Faz %d (%s)  ·  RAKİP Faz %d": "TÚ Fase %d (%s)  ·  RIVAL Fase %d",
	"SAVAŞ": "GUERRA",
	"Savaş": "Guerra",
	"SEN: %d      KRUPİYE: %d": "TÚ: %d      CRUPIER: %d",
	"DÜŞMAN ♥ %d/46   NİYET ⚔%d   ·   RELİK: %s": "ENEMIGO ♥ %d/46   INTENCIÓN ⚔%d   ·   RELIQUIA: %s",
	"♥ %d/20      🗡 %s      ZİNDAN: %d": "♥ %d/20      🗡 %s      MAZMORRA: %d",
	"EŞLEŞME  %d      STOK  %d": "PAREJAS  %d      STOCK  %d",
	"DÜŞMAN KAHRAMAN  ♥ %d": "HÉROE ENEMIGO  ♥ %d",
	"PİŞTİ": "PISHTI",
	"SEN: %d kart      AI: %d kart      DESTE: %d": "TÚ: %d cartas      IA: %d cartas      MAZO: %d",
	"ARAZI KOY (+1)": "JUGAR TIERRA (+1)",
	"ENERJI TAK": "ASIGNAR ENERGÍA",
	"KONUM DEGISTIR": "CAMBIAR POSICIÓN",
	"TUT": "CONSERVAR",
	"TUT + ÇEK": "CONSERVAR + ROBAR",
	"ŞARJÖR": "CARGADOR",
	"FAZ TAMAM! → %d": "¡FASE COMPLETA! → %d",
	"CALL": "IGUALAR",
	"FOLD": "RETIRARSE",
	"OKÇU": "ARQUERO",
	"İMP": "DIABLILLO",
	"KLONDİKE": "KLONDIKE",
	"BÜYÜCÜ": "MAGO",
	"ŞÖVALYE": "CABALLERO",
	"GOBLİN": "GOBLIN",
	"ZOMBİ": "ZOMBI",
	"GRİFON": "GRIFO",
	"TİTAN": "TITÁN",
	"SÖVALYE": "CABALLERO",
	"BÖCEK": "ESCARABAJO",
	"MAKİNE": "MÁQUINA",
	"OBELİSK": "OBELISCO",
	"NİŞANCI": "TIRADOR",
	"ÖNCÜ": "VANGUARDIA",
	"ÇAYLAK": "NOVATO",
	"VAHŞİ": "SALVAJE",
	"UÇAN": "VOLADOR",
	"AĞIR": "PESADO",
	"PSİŞİK": "PSÍQUICO",
	"PIÇU": "PICHU",
	"YANKESİCİ": "CARTERISTA",
	"VURUŞ": "GOLPE",
	"KESİK": "CORTE",
	"DÜRT": "PINCHAZO",
	"ÖFKE": "FURIA",
	"SAVUŞTUR": "PARAR",
	"SÖNDÜR": "APAGAR",
	"İNFAZ": "EJECUCIÓN",
	"ÇAL": "ROBAR",
	"BÜYÜ": "HECHIZO",
	"ŞİMŞEK": "RELÁMPAGO",
	"ATEŞ": "FUEGO",
	"DİKEN": "ESPINAS",
	"ÇUKUR": "FOSO",
	"DELİK": "AGUJERO",
	"ENERJİ HALKASI (+1 enerji)": "ANILLO DE ENERGÍA (+1 energía)",
	"KABUK (+8 başlangıç kalkanı)": "CAPARAZÓN (+8 escudo inicial)",
	"KESKİN DİŞ (+2 vuruş hasarı)": "COLMILLO AFILADO (+2 daño de golpe)",
	"YÜREK (+10 can)": "CORAZÓN (+10 vida)",
	"DÖRTLÜ": "PÓQUER",
	"ÜÇLÜ": "TRÍO",
	"Klasik": "Clásico",
	"İri İndeks": "Índice grande",
	"Dört Köşe": "Cuatro esquinas",
	"Minimal": "Minimalista",
	"Çerçeve": "Con marco",
	"Dört Renk": "Cuatro colores",
	"Dev Orta": "Centro gigante",
	"Dizgi": "Tipográfico",
	"KENT": "ESCALERA",
	"VALE+": "JOTAS O MEJOR",
	"ROYAL FLUSH": "ESCALERA REAL",
	"STRAIGHT FLUSH": "ESCALERA DE COLOR",
	"FULL HOUSE": "FULL",
	"FLUSH": "COLOR",
	"İKİ ÇİFT": "DOBLE PAREJA",
	"KART ÇİFTİ": "PAREJAS DE CARTAS",
	"Kartların — CALL ile flop": "Tus cartas — IGUALA para ver el flop",
	"Senin sıran — ÇEK": "Tu turno — ROBA",
	"DESTE çek": "Roba del MAZO",
	"DESTE ya da ATIK çek": "Roba del MAZO o del DESCARTE",
	"DÜŞMAN %d/%d": "ENEMIGO %d/%d",
	"2 ÜÇLÜ SET": "2 TRÍOS",
	"SET3 + DİZİ4": "TRÍO3 + ESCALERA4",
	"SET4 + DİZİ4": "TRÍO4 + ESCALERA4",
	"SAVUN": "DEFENDER",
	"EZ": "APLASTAR",
	"%s bitti — sıradaki: %s": "%s terminado — siguiente: %s",
	"AI KNOCK kazandı": "La IA ganó al golpear",
	"AL-DÖN! AI +%d": "¡RECOGER! IA +%d",
	"ALARM! Yakalandın": "¡ALARMA! Te atraparon",
	"ATEŞ ET / PALA / ŞARJÖR": "DISPARAR / SABLE / CARGADOR",
	"BERABERE — pot bölüşüldü": "EMPATE — bote repartido",
	"Bir kart AT (kart seç → STOK ÇEK yerine tekrar dokun)": "DESCARTA una carta (elige carta → toca otra vez en vez de ROBAR)",
	"BİZ %d  ·  RAKİP %d el": "NOSOTROS %d  ·  ELLOS %d bazas",
	"DALGA %d — KULE DİZ": "OLEADA %d — COLOCA TORRES",
	"DÜŞMAN KAHRAMAN DÜŞTÜ!": "¡EL HÉROE ENEMIGO HA CAÍDO!",
	"DÜŞMAN YENİLDİ!": "¡ENEMIGO DERROTADO!",
	"DÜŞMAN İNDİRİLDİ!": "¡ENEMIGO ABATIDO!",
	"DÜŞTÜN": "HAS CAÍDO",
	"Faz henüz tamam değil: %s": "La fase aún no está completa: %s",
	"GEÇERSİZ GRUP": "GRUPO NO VÁLIDO",
	"GEÇERSİZ MELD": "COMBINACIÓN NO VÁLIDA",
	"GRUP SEÇ + AT": "ELIGE GRUPO + DESCARTA",
	"HEPSİ YENİLDİ!": "¡TODOS DERROTADOS!",
	"KAHRAMANIN DÜŞTÜ": "TU HÉROE HA CAÍDO",
	"KAYBETTİN  -%d": "PERDISTE  -%d",
	"KRUPİYE KAZANDI": "GANA EL CRUPIER",
	"RAKİP KAHRAMAN DÜŞTÜ!": "¡EL HÉROE RIVAL HA CAÍDO!",
	"RELİK: %s": "RELIQUIA: %s",
	"SAVAŞ!": "¡GUERRA!",
	"SOYGUN TAMAM! %d altın": "¡ROBO COMPLETADO! %d de oro",
	"STOK'U BİTİR": "VACÍA EL STOCK",
	"Senin sıran — ÇEK  (Faz: %s)": "Tu turno — ROBA  (Fase: %s)",
	"TÜM DALGALAR PÜSKÜRTÜLDÜ!": "¡TODAS LAS OLEADAS REPELIDAS!",
	"ZAFER! 1 kart seç — deste büyür": "¡VICTORIA! Elige 1 carta — tu mazo crece",
	"ZİNDAN SAVUNULDU!": "¡MAZMORRA DEFENDIDA!",
	"ZİNDAN TEMİZ!": "¡MAZMORRA DESPEJADA!",
	"ÖLDÜN": "HAS MUERTO",
	"ÜS DÜŞTÜ": "BASE DESTRUIDA",
	"ŞARJÖR DOLDU": "CARGADOR RECARGADO",
	"DİZİ 7": "ESCALERA 7",
	"DİZİ 8": "ESCALERA 8",
	"DİZİ 9": "ESCALERA 9",
	"2 DÖRTLÜ SET": "2 PÓQUERES",
	"7 AYNI RENK": "7 DEL MISMO COLOR",
	"SET5 + SET2": "SET5 + SET2",
	"SET5 + SET3": "SET5 + SET3",
	"BAHİS SEÇ + DAĞIT": "ELIGE APUESTA + REPARTE",
	# ── YENİ OYUNLAR: As Yukarı · Kuşatılmış Kale · Güzel Lucie · Boşluklar ──
	# "DAĞITIM" = kalan yeniden-dağıtım hakkı (Güzel Lucie / Boşluklar).
	"As Yukarı":
		"Ases arriba",
	"Kuşatılmış Kale":
		"Castillo sitiado",
	"Güzel Lucie":
		"La Belle Lucie",
	"Boşluklar":
		"Huecos",
	"AS YUKARI":
		"ASES ARRIBA",
	"KUŞATILMIŞ KALE":
		"CASTILLO SITIADO",
	"GÜZEL LUCIE":
		"LA BELLE LUCIE",
	"BOŞLUKLAR":
		"HUECOS",
	"Temel yok — kartları at. Aynı takımın büyüğü küçüğü siler.":
		"Sin cimientos: aquí se descarta. Una carta más alta del mismo palo elimina a la menor.",
	"Deste yok, şans yok. Kırk sekiz kart açık; sıralama sende.":
		"Sin mazo, sin suerte. Cuarenta y ocho cartas a la vista; el orden lo pones tú.",
	"On sekiz yelpaze, takımına göre diz. Tıkanınca iki kez karıştır.":
		"Dieciocho abanicos, desciende en el palo. ¿Atascado? Baraja, pero solo dos veces.",
	"Dört boşluk, tek doğru kart. Her satırı 2'den papaza diz.":
		"Cuatro huecos, en cada uno cabe una sola carta. Ordena cada fila del 2 al rey.",
	"DAĞITIM":
		"REPARTOS",
	# ── YENİ OYUNLAR: Budala · Scopa · Krible · Kanasta ──────────────
	# Oyun adları uluslararası karşılıklarıyla verildi (Budala→Durak,
	# Krible→Cribbage, Kanasta→Canasta); Scopa her dilde aynı.
	"Budala":
		"Durak",
	"Scopa":
		"Scopa",
	"Krible":
		"Cribbage",
	"Kanasta":
		"Canasta",
	"BUDALA":
		"DURAK",
	"SCOPA":
		"SCOPA",
	"KRİBLE":
		"CRIBBAGE",
	"KANASTA":
		"CANASTA",
	"Saldır, savun, kartları yak. Elinde kart kalan son kişi kaybeder.":
		"Ataca, defiende, quema las cartas. Pierde quien se queda con cartas.",
	"Attığın kartın değeri masadaki toplama eşitse hepsini al. 11 puana koş.":
		"Si el valor de tu carta iguala una suma de la mesa, te las llevas. Hasta 11.",
	"15'ler, çiftler, diziler — aynı el üç kez sayılır. 121 puana ilk ulaşan.":
		"Quinces, parejas, escaleras: la misma mano puntúa tres veces. Primero a 121.",
	"Yedi kartlık perler kur. İki kanasta olmadan elini bitiremezsin.":
		"Forma combinaciones de siete cartas. Sin dos canastas no puedes cerrar.",
	"AL":
		"TOMAR",
	"AT":
		"DESCARTAR",
	"AÇILIŞ BARAJI YETMİYOR":
		"NO LLEGAS AL UMBRAL DE APERTURA",
	"BOT":
		"BOT",
	"BOT KAZANDI":
		"GANA EL BOT",
	"BOT MASAYI ALDI":
		"EL BOT SE LLEVÓ LA MESA",
	"BUDALA SENSİN":
		"TÚ ERES EL TONTO",
	"BİTİRMEK İÇİN 2 KANASTA GEREK":
		"PARA CERRAR HACEN FALTA 2 CANASTAS",
	"EKLE ya da PAS":
		"AÑADE o PASA",
	"EL":
		"MANO",
	"GO — sen devam":
		"GO — sigues tú",
	"KART":
		"CARTAS",
	"KARTLAR YANDI":
		"CARTAS QUEMADAS",
	"KOZ":
		"TRIUNFO",
	"KRİB":
		"CRIB",
	"KRİBE İKİ KART AT":
		"DESCARTA DOS AL CRIB",
	"MASAYI ALDIN":
		"TE LLEVASTE LA MESA",
	"PAS":
		"PASAR",
	"PER":
		"COMBINAR",
	"PER KURULDU":
		"COMBINACIÓN BAJADA",
	"PER kur ya da AT":
		"COMBINA o DESCARTA",
	"PERLERİN":
		"TUS COMBINACIONES",
	"PUAN":
		"PUNTOS",
	"SAVUN ya da AL":
		"DEFIENDE o TOMA",
	"SAYMA TURU":
		"RONDA DE CONTEO",
	"SEN SALDIR":
		"TÚ ATACAS",
	"TOPLAM":
		"TOTAL",
	"YENİ EL":
		"NUEVA MANO",
	"YIĞIN":
		"MONTÓN",
	"YIĞIN AL":
		"TOMAR MONTÓN",
	"YIĞIN SIFIRLANDI":
		"MONTÓN REINICIADO",
	"YIĞINI ALDIN":
		"TE LLEVASTE EL MONTÓN",
	"ÇEK ile başla":
		"empieza robando",
	"ÇEK ya da YIĞIN AL":
		"ROBA o TOMA EL MONTÓN",
	"SON KARTINI PERLEYEMEZSİN — 2 KANASTA GEREK":
		"NO PUEDES BAJAR TU ÚLTIMA CARTA — HACEN FALTA 2 CANASTAS",
	"YENİDEN DAĞIT":
		"REPARTIR",
	"DÜŞMAN ♥ %d/46   ·   NİYET ⚔%d":
		"ENEMIGO ♥ %d/46   ·   INTENCIÓN ⚔%d",
	# ── PAYLAŞIM KARTI ───────────────────────────────────────────
	"PAYLAŞ":
		"COMPARTIR",
	"%d hamle · %d:%02d":
		"%d movimientos · %d:%02d",
	"KAYDEDİLEMEDİ":
		"NO SE PUDO GUARDAR",
	"İNDİRİLENLER klasörüne kaydedildi":
		"Guardado en tu carpeta DESCARGAS",
	"%s KAZANDI  (%d-%d)%s":
		"%s GANÓ  (%d-%d)%s",
	"%s KAZANDI! +%d":
		"¡%s GANÓ! +%d",
	"AI KAZANDI  %d-%d":
		"LA IA GANÓ  %d-%d",
	"AI KNOCK — SEN %d, AI %d":
		"LA IA LLAMA — TÚ %d, IA %d",
	"AI YANIV — AI %d, SEN %d":
		"IA YANIV — IA %d, TÚ %d",
	"ARAZI — mana tavani %d":
		"TIERRA — tope de maná %d",
	"ASSAF! AI %d ≤ %d":
		"¡ASSAF! IA %d ≤ %d",
	"BLACKJACK!  +%d":
		"¡BLACKJACK!  +%d",
	"CEZA — SEN:%d  R1:%d  R2:%d  R3:%d":
		"CASTIGO — TÚ:%d  R1:%d  R2:%d  R3:%d",
	"DALGA %d":
		"OLEADA %d",
	"EL 7'DEN FAZLA":
		"MANO MAYOR QUE 7",
	"EL — SEN %d  R1 %d  R2 %d  R3 %d":
		"MANO — TÚ %d  R1 %d  R2 %d  R3 %d",
	"ENERJI takildi":
		"ENERGÍA atascada",
	"FLOP":
		"FLOP",
	"GAUNTLET TAMAM!":
		"¡GUANTELETE SUPERADO!",
	"KAZANDIN":
		"GANASTE",
	"KAZANDIN  %d-%d":
		"GANASTE  %d-%d",
	"KAZANDIN  +%d":
		"GANASTE  +%d",
	"KNOCK yapabilirsin":
		"Puedes LLAMAR",
	"KNOCK! +%d (sen %d, AI %d)":
		"¡LLAMADA! +%d (tú %d, IA %d)",
	"KONTRAT: %s":
		"CONTRATO: %s",
	"KONUM: %s":
		"POSICIÓN: %s",
	"KOZ: %s":
		"TRIUNFO: %s",
	"MANA %d — MİNYON OYNA":
		"MANÁ %d — JUGAR ESBIRRO",
	"MANA %d/%d":
		"MANÁ %d/%d",
	"MELD yap veya bir kart AT":
		"COMBINA o DESCARTA una carta",
	"OYNA'ya bas":
		"Pulsa JUGAR",
	"OYUNU KAZANDIN!":
		"¡GANASTE LA PARTIDA!",
	"PAS — pot rakibe (%d)":
		"RETIRARSE — bote al rival (%d)",
	"RIVER":
		"RIVER",
	"Rakip oynuyor...":
		"El rival está jugando...",
	"Rakip: %s — kaybettin":
		"Rival: %s — perdiste",
	"SEN %d  ·  R1 %d  ·  R2 %d  ·  R3 %d puan":
		"TÚ %d  ·  R1 %d  ·  R2 %d  ·  R3 %d puntos",
	"TEKRAR OYNA":
		"JUGAR OTRA VEZ",
	"TURN":
		"TURN",
	"YANIV! SEN %d, AI %d":
		"¡YANIV! TÚ %d, IA %d",
	"ALEV":
		"LLAMA",
	"MELEK":
		"ÁNGEL",
	"AYI":
		"OSO",
	"BALYOZ":
		"MAZO",
	"BASKINCI":
		"ASALTANTE",
	"DEV":
		"GIGANTE",
	"DUMAN":
		"HUMO",
	"EFSANE":
		"LEYENDA",
	"EJDER":
		"DRAGÓN",
	"ELF":
		"ELFO",
	"GOLEM":
		"GÓLEM",
	"HARPİ":
		"ARPÍA",
	"HİDRA":
		"HIDRA",
	"KALKAN":
		"ESCUDO",
	"KARA EJDER":
		"DRAGÓN NEGRO",
	"KARANLIK":
		"OSCURIDAD",
	"KURIBOH":
		"KURIBOH",
	"KURT":
		"LOBO",
	"MIZRAK":
		"LANZA",
	"PALA":
		"ALFANJE",
	"PATLAMA":
		"EXPLOSIÓN",
	"SAVUR":
		"BLANDIR",
	"SEK-KES":
		"SALTO-CORTE",
	"SET":
		"SET",
	"SIN":
		"ACECHAR",
	"SOLUK":
		"PÁLIDO",
	"SOYGUN":
		"ATRACO",
	"SU":
		"AGUA",
	"SUR":
		"MURALLA",
	"TABANCA":
		"PISTOLA",
	"TOP":
		"CAÑÓN",
	"USTA":
		"MAESTRO",
	"VUR-KAP":
		"GOLPE-AGARRE",
	"YAR":
		"HENDIR",
	"YAYLIM":
		"DESCARGA",
	"%s   KOZ: %s":
		"%s   TRIUNFO: %s",
	"%s  ·  CEZA SEN:%d":
		"%s  ·  CASTIGO TÚ:%d",
	"BLACKJACK":
		"BLACKJACK",
	"DEADWOOD: %d      DESTE: %d":
		"DEADWOOD: %d      MAZO: %d",
	"KASA: %d  ·  POT: %d":
		"BANCA: %d  ·  BOTE: %d",
	"SEN  ♥ %d/%d   🛡 %d   ⚡ %d/3":
		"TÚ  ♥ %d/%d   🛡 %d   ⚡ %d/3",
	"SEN ♥ %d/%d   🛡 %d   ⚡ %d/%d":
		"TÚ ♥ %d/%d   🛡 %d   ⚡ %d/%d",
	"SEN ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d":
		"TÚ ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d",
	"SEN ♥ %d/34   🛡 %d   ⚡ %d/3   ·   hedef #%d":
		"TÚ ♥ %d/34   🛡 %d   ⚡ %d/3   ·   objetivo #%d",
	"SEN ♥ %d/40   🛡 %d   ⚡ %d/3   ·   deste %d":
		"TÚ ♥ %d/40   🛡 %d   ⚡ %d/3   ·   mazo %d",
	"SEN: %d      AI: %d      STOK: %d":
		"TÚ: %d      IA: %d      MAZO: %d",
	"SEN: %d  AI: %d  DESTE: %d":
		"TÚ: %d  IA: %d  MAZO: %d",
	"SKOR  %d":
		"PUNTOS  %d",
	"STOK: %d      DESTE: %d":
		"MAZO: %d      RESERVA: %d",
	"SEN  ♥ %d      MANA %d/%d":
		"TÚ  ♥ %d      MANÁ %d/%d",
	"GERÇEK PARA YOK": "SIN DINERO REAL",
	"Bu oyun bir kumarhane oyununun BENZETİMİDİR. Gerçek para kullanılmaz, jeton satın alınamaz ve kazanılan hiçbir şeyin maddi karşılığı yoktur. Buradaki başarı, gerçek kumarda başarı anlamına GELMEZ.": "Este juego es una SIMULACIÓN de un juego de casino. No se usa dinero real, no se pueden comprar fichas y nada de lo ganado tiene valor monetario. El éxito aquí NO indica éxito en el juego con dinero real.",
	"ANLADIM": "ENTENDIDO",
},
"fr": {
	# ── Künye (perde) ─────────────────────────────────────────────────────
	# Gizlilik satırları sudoku-mozaik ile BİREBİR aynı anahtar/karşılık.
	"— GİZLİLİK —": "— CONFIDENTIALITÉ —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "Ce jeu ne collecte AUCUNE donnée personnelle.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Responsable des données : Umut Amal · Türkiye",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.": "Vos sauvegardes restent sur l'appareil et disparaissent avec le jeu.",
	"MÜZİK — © Umuty, özgün": "MUSIQUE — © Umuty, originale",
	"Kod ile bestelendi (tools/assets/muzik.py)": "Composée par le code (tools/assets/muzik.py)",
	"SES EFEKTLERİ — Kenney.nl (CC0)": "EFFETS SONORES — Kenney.nl (CC0)",
	"YAZI TİPLERİ — Sora, Space Grotesk (OFL)": "POLICES — Sora, Space Grotesk (OFL)",
	"MOTOR — Godot Engine (MIT) · godotengine.org": "MOTEUR — Godot Engine (MIT) · godotengine.org",
	"KART GÖRSELLERİ — %100 özgün, kod-çizimli": "VISUELS DES CARTES — 100% originaux, dessinés par le code",
	"İnternet bağlantısı kullanılmaz; reklam ve analiz yoktur.": "Aucune connexion internet n'est utilisée ; pas de publicité ni d'analytique.",
	"%d ROZET": "%d INSIGNES",
	"KİLİTLİ — %d ROZET GEREKLİ (şu an %d)": "VERROUILLÉ — %d INSIGNES REQUIS (tu en as %d)",
	"yok": "aucune",
	"DÜŞMAN": "ENNEMI",
	"DÜŞMAN %d": "ENNEMI %d",
	"NÖBETÇİ": "GARDE",
	"niyet": "intention",
	"tetikte": "en alerte",
	"konum:%s": "posture:%s",
	"DEF": "DÉF",
	"ATK": "ATQ",
	"enerji:%s": "énergie:%s",
	"hazir": "prête",
	"kullanildi": "utilisée",
	"arazi:%s": "terrain:%s",
	"kondu": "posé",
	"bos": "aucun",
	"%d mermi": "%d balles",
	"TÜM %d": "TOUS %d",
	"EL ALMAZ": "SANS PLIS",
	"KUPA ALMAZ": "SANS CŒURS",
	"KIZ ALMAZ": "SANS DAMES",
	"RIFKI": "ROI DE CŒUR",
	"BACCARAT": "BACCARA",
	"Baccarat": "Baccara",
	"CASINO": "CASSINO",
	"Casino": "Cassino",
	"MANA ARENASI": "ARÈNE DE MANA",
	"CRAZY EIGHTS": "HUIT AMÉRICAIN",
	"Crazy Eights": "Huit Américain",
	"GIN RUMMY": "GIN-RAMI",
	"Gin Rummy": "Gin-Rami",
	"RUMMY 500": "RAMI 500",
	"TEXAS HOLD'EM": "TEXAS HOLD'EM",
	"TRIPLE MATCH": "TRIPLÉ",
	"Triple Match": "Triplé",
	"VIDEO POKER": "VIDÉO POKER",
	"Video Poker": "Vidéo Poker",
	"RAKİP ♥ %d": "ADVERSAIRE ♥ %d",
	"minyon seç → hedef; alan boşsa üstte kahraman": "choisis un serviteur → cible ; si le plateau est vide, frappe le héros",
	"AYARLAR": "RÉGLAGES",
	"MÜZİK": "MUSIQUE",
	"SES EFEKTLERİ": "EFFETS SONORES",
	"TİTREŞİM": "VIBRATION",
	"AÇIK": "ACTIVÉ",
	"KAPALI": "DÉSACTIVÉ",
	"KÜNYE": "CRÉDITS",
	"VERİYİ SIFIRLA": "EFFACER LES DONNÉES",
	"DEVAM ET": "CONTINUER",
	"‹ ANA MENÜ": "‹ MENU PRINCIPAL",
	"KAPAT": "FERMER",
	"VAZGEÇ": "ANNULER",
	"SİL": "EFFACER",
	"TÜM İLERLEME SİLİNSİN Mİ?": "EFFACER TOUTE LA PROGRESSION ?",
	"Rekorlar, kazanımlar ve tema seçimi sıfırlanır.": "Records, succès et thème choisi seront réinitialisés.",
	"DİL": "LANGUE", "KART YÜZÜ": "FACE DE LA CARTE",
	"TÜM KART OYUNLARI · %d OYUN": "TOUS LES JEUX DE CARTES · %d JEUX",
	"BÖLÜM İLERLEMESİ · %d/%d ★": "PROGRESSION DU CHAPITRE · %d/%d ★",
	"SIRADAKİ: %s": "SUIVANT : %s",
	"TEMA — ": "THÈME — ",
	"KATEGORİLER": "CATÉGORIES",
	"‹ KATEGORİLER": "‹ CATÉGORIES",
	"%d oyun  ›": "%d jeux  ›",
	"OYNA  ▶": "JOUER  ▶",
	"YAKINDA": "BIENTÔT",
	"‹ kaydır ›": "‹ glisser ›",
	"Klasik Solitaire": "Solitaire classique",
	"Eşleştirme / Bulmaca": "Paires / Puzzle",
	"Strateji": "Stratégie",
	"Deck Builder / Roguelike": "Deck-building / Roguelike",
	"Kart Savaşı (CCG)": "Duel de cartes (CCG)",
	"Kule Savunma + Kart": "Tower defense + cartes",
	"Casual": "Casual",
	"Klasik Yeşil": "Vert classique",
	"Gece Mavisi": "Bleu nuit",
	"Bordo Kadife": "Velours bordeaux",
	"Kömür & Altın": "Anthracite & or",
	"Mor Alacakaranlık": "Crépuscule pourpre",
	"Ahşap Masa": "Table en bois",
	# <URETILEN_TEMA_ADLARI_FR>
	"Klasik Salon": "Salon Classique", "Dokuma Loca": "Loge Tissée",
	"Cilalı Ahşap": "Chêne Poli", "Fırçalı Metal": "Acier Brossé",
	"Mermer Kule": "Tour de Marbre", "Deri Kulüp": "Club de Cuir",
	"Kadife Gece": "Nuit de Velours", "Neon Cam": "Verre Néon",
	"Zümrüt Dokuma": "Tissage Émeraude", "Safir Dokuma": "Tissage Saphir",
	"Menekşe Dokuma": "Tissage Violette", "Yakut Dokuma": "Tissage Rubis",
	"Bakır Dokuma": "Tissage Cuivre", "Zeytin Dokuma": "Tissage Olive",
	"Ametist Ahşap": "Chêne Améthyste", "Mercan Ahşap": "Chêne Corail",
	"Amber Ahşap": "Chêne Ambre", "Yosun Ahşap": "Chêne Mousse",
	"Turkuaz Ahşap": "Chêne Turquoise", "Kobalt Ahşap": "Chêne Cobalt",
	"Zeytin Metal": "Acier Olive", "Zümrüt Metal": "Acier Émeraude",
	"Safir Metal": "Acier Saphir", "Menekşe Metal": "Acier Violette",
	"Yakut Metal": "Acier Rubis", "Bakır Metal": "Acier Cuivre",
	"Kobalt Mermer": "Marbre Cobalt", "Ametist Mermer": "Marbre Améthyste",
	"Mercan Mermer": "Marbre Corail", "Amber Mermer": "Marbre Ambre",
	"Yosun Mermer": "Marbre Mousse", "Turkuaz Mermer": "Marbre Turquoise",
	"Bakır Deri": "Cuir Cuivre", "Zeytin Deri": "Cuir Olive",
	"Zümrüt Deri": "Cuir Émeraude", "Safir Deri": "Cuir Saphir",
	"Menekşe Deri": "Cuir Violette", "Yakut Deri": "Cuir Rubis",
	"Turkuaz Kadife": "Velours Turquoise", "Kobalt Kadife": "Velours Cobalt",
	"Ametist Kadife": "Velours Améthyste", "Mercan Kadife": "Velours Corail",
	"Amber Kadife": "Velours Ambre", "Yosun Kadife": "Velours Mousse",
	"Yakut Neon": "Néon Rubis", "Bakır Neon": "Néon Cuivre",
	"Zeytin Neon": "Néon Olive", "Zümrüt Neon": "Néon Émeraude",
	"Safir Neon": "Néon Saphir", "Menekşe Neon": "Néon Violette",
	# </URETILEN_TEMA_ADLARI_FR>
	"Hafıza Eşi": "Paires de mémoire",
	"Kart Çifti": "Paires de cartes",
	"Match-3 Kart": "Cartes Match-3",
	"Kule Tırmanışı": "Ascension de la Tour",
	"Mana Arenası": "Arène de Mana",
	"Sıra Düellosu": "Duel au Tour",
	"Canavar Arenası": "Arène des Monstres",
	"Diyar Büyücüleri": "Mages du Royaume",
	"Enerji Ustaları": "Maîtres de l'Énergie",
	"Gizem Yolu": "Voie du Mystère",
	"Renk Kaçışı": "Fuite des Couleurs",
	"Sıra Yığını": "Pile de Séquence",
	"On Aşama": "Dix Phases",
	"ENERJİ USTALARI": "MAÎTRES DE L'ÉNERGIE",
	"GİZEM YOLU": "VOIE DU MYSTÈRE",
	"ÇANTA ZİNDANI": "DONJON DE POCHE",
	"Çanta Zindanı": "Donjon de Poche",
	"KALKAN DESTESİ": "DECK BOUCLIER",
	"Kalkan Destesi": "Deck Bouclier",
	"GÖLGE HIRSIZI": "VOLEUR D'OMBRE",
	"Gölge Hırsızı": "Voleur d'Ombre",
	"ZİNDAN IZGARASI": "GRILLE DU DONJON",
	"Zindan Izgarası": "Grille du Donjon",
	"ÜÇ YALAN": "TROIS MENSONGES",
	"Üç Yalan": "Trois Mensonges",
	"GÖKTAŞI SEFERİ": "COURSE DE MÉTÉORES",
	"Göktaşı Seferi": "Course de Météores",
	"ON AŞAMA": "DIX PHASES",
	"KORSAN DESTESİ": "DECK PIRATE",
	"Korsan Destesi": "Deck Pirate",
	"KAÇAK SEFER": "COURSE HORS-LA-LOI",
	"Kaçak Sefer": "Course Hors-la-loi",
	"SIRA YIĞINI": "PILE DE SÉQUENCE",
	"CANAVAR ARENASI": "ARÈNE DES MONSTRES",
	"DİYAR BÜYÜCÜLERİ": "MAGES DU ROYAUME",
	"SIRA DÜELLOSU": "DUEL AU TOUR",
	"Texas Hold'em": "Texas Hold'em",
	"Pişti": "Pişti",
	"Batak": "Batak",
	"YENİ": "NOUVEAU",
	"GERİ AL": "ANNULER",
	"TUR BİTİR": "FIN DU TOUR",
	"DALGA / TUR BİTİR": "VAGUE / FIN DU TOUR",
	"KAZANDIN!": "GAGNÉ !",
	"YENİLDİN": "VAINCU",
	"KAYBETTİN": "PERDU",
	"BERABERE": "ÉGALITÉ",
	"TAMAM!": "TERMINÉ !",
	"DEVAM": "CONTINUER",
	"OYNA": "JOUER",
	"DAĞIT": "DISTRIBUER",
	"ÇEK": "PIOCHER",
	"DUR": "RESTER",
	"AT + ÇEK": "DÉFAUSSE + PIOCHE",
	"DESTE": "PIOCHE",
	"ATIK": "DÉFAUSSE",
	"SERİ AÇ": "POSER",
	"KAPA": "FRAPPER",
	"YANIV": "YANIV",
	"STOK ÇEK": "PIOCHER AU STOCK",
	"YERLEŞTİR": "PLACER",
	"OYUNCU": "JOUEUR",
	"BANKO": "BANQUE",
	"RAKİP": "ADVERSAIRE",
	"SEN": "TOI",
	"KRUPİYE": "CROUPIER",
	"SEN OYNA": "À TOI",
	"EL ALINDI": "PLI REMPORTÉ",
	"RAKİP KAZANDI": "L'ADVERSAIRE GAGNE",
	"AI KAZANDI": "L'IA GAGNE",
	"YAKALANDIN": "REPÉRÉ",
	"KART OYNA": "JOUER UNE CARTE",
	"BİR KART OYNA": "JOUE UNE CARTE",
	"BİR KART AT": "DÉFAUSSE UNE CARTE",
	"BİR KART SEÇ": "CHOISIS UNE CARTE",
	"KULE DİZ": "PLACER DES TOURS",
	"KART SEÇ → KAREYE TUZAK KUR": "CHOISIS UNE CARTE → PIÈGE SUR LA CASE",
	"KART SEÇ → ŞERİDE KUR": "CHOISIS UNE CARTE → DÉPLOIE SUR LA VOIE",
	"MİNYON OYNA": "JOUER UN SERVITEUR",
	"HEDEF SEÇ + KART OYNA": "CHOISIS UNE CIBLE + JOUE UNE CARTE",
	"SÜRE DOLDU": "TEMPS ÉCOULÉ",
	"HAMLE": "COUPS",
	"SÜRE": "TEMPS",
	"SEN OYNA   KOZ: ": "À TOI   ATOUT : ",
	"Klasik tek-el solitaire. Renk sırasına diz, dört temeli tamamla.": "Solitaire classique. Range par couleur et complète les quatre fondations.",
	"Sekiz sütun. Aynı takımdan K'dan A'ya dizileri topla.": "Huit colonnes. Rassemble des suites du R à l'As dans la même couleur.",
	"Tüm kartlar açık, dört boş hücre. Neredeyse her dağıtım çözülür.": "Toutes les cartes visibles, quatre cellules libres. Presque toute donne est jouable.",
	"Piramidi erit: toplamı 13 eden kart çiftlerini kaldır.": "Fais fondre la pyramide : retire les paires dont la somme fait 13.",
	"Üç tepe. Bir üstü ya da altı olan kartları zincirle süpür.": "Trois pics. Enchaîne les cartes d'une valeur au-dessus ou en dessous.",
	"Tek vuruşla masayı temizle. Sıralı kartları zincirle.": "Vide la table d'un seul élan. Enchaîne les cartes consécutives.",
	"Klondike'ın cesur akrabası — kapalıların üstündeki grupları bile taşı.": "Le cousin audacieux du Klondike : déplace même des groupes posés sur des cartes face cachée.",
	"İki deste, iki sıra. Sabır isteyen zorlu klasik.": "Deux jeux, deux rangées. Un classique exigeant qui demande de la patience.",
	"Rezervden beslen, temelleri kur. Hızlı ve bağımlılık yapan.": "Puise dans la réserve et bâtis les fondations. Rapide et addictif.",
	"Örümceğin akrabası. Kapalılar arasından K–A dizileri çıkar.": "Cousin du Spider. Dégage des suites R–As parmi les cartes cachées.",
	"Kapalı kartları çevir, eşleri bul. Hafızanı sına.": "Retourne les cartes et trouve les paires. Teste ta mémoire.",
	"Üçlü eşleştir. Katmanları temizle, kombolar yap.": "Associe par trois. Dégage les couches et enchaîne les combos.",
	"Üç veya fazlasını hizala, tahtayı patlat.": "Aligne trois cartes ou plus et fais exploser le plateau.",
	"Hızlı çift bulma. Zamana karşı reflekslerin.": "Trouve les paires à toute vitesse. Tes réflexes contre le chrono.",
	"Kupa toplama! En az ceza puanı kazandırır — ya da ayı vur.": "Ramasse les cœurs ! Le moins de points de pénalité gagne — ou rafle tout.",
	"Maça koz. İhalede söz verdiğin el sayısını tuttur.": "Pique est atout. Tiens le nombre de plis annoncé.",
	"Dört kişilik hızlı koz oyunu. Ortağınla yarış.": "Jeu d'atout rapide à quatre. Fais équipe avec ton partenaire.",
	"Türk klasiği. 10 ve valeye dikkat, pişti yakala.": "Classique turc. Attention au 10 et au valet, attrape un pişti.",
	"Koz maça. İhale ver, elleri topla, sözünü tut.": "Pique comme atout. Annonce, ramasse les plis, tiens parole.",
	"On el, on farklı ceza. En düşük toplam kazanır.": "Dix manches, dix pénalités. Le total le plus bas gagne.",
	"Elini 7'nin altına indir, 'Yaniv!' de. Blöf riskli.": "Descends ta main sous 7 et annonce « Yaniv ! ». Bluffer est risqué.",
	"Masadaki kartları yakala, build yap, puan topla.": "Capture les cartes de la table, fais des builds, marque des points.",
	"Setler ve diziler kur, elini kapat. Klasik rummy.": "Forme brelans et suites, puis ferme ta main. Rami classique.",
	"Diziler ve gruplarla 500 puana ilk ulaşan kazanır.": "Le premier à 500 points avec suites et groupes l'emporte.",
	"Kule tırman, desteni büyüt. Her savaş yeni kartlar.": "Gravis la tour et étoffe ton deck. Chaque combat apporte des cartes.",
	"Tek zindan ızgarası. Kartlarını akıllıca oyna, hayatta kal.": "Une grille de donjon. Joue tes cartes avec finesse et survis.",
	"Gölgelerde ilerle, muhafızları atlat, hazineyi çal.": "Avance dans l'ombre, évite les gardes et vole le trésor.",
	"6 düşmanlık gauntlet. Kazandıkça deste güçlensin.": "Un gantelet de 6 ennemis. Chaque victoire renforce ton deck.",
	"Deste kur, canavarları devir, patronla yüzleş.": "Construis ton deck, abats les monstres et affronte le boss.",
	"Kahraman seç, kombolar kur, kaderi bük.": "Choisis un héros, enchaîne les combos et infléchis le destin.",
	"Korsan roguelike. Ganimet topla, mürettebatını yönet.": "Roguelike pirate. Amasse du butin et dirige ton équipage.",
	"Mana harca, minyon çağır, rakip kahramanı devir.": "Dépense du mana, invoque des serviteurs, abats le héros adverse.",
	"Sıra sıra saldır ve savun. Nexus'u koru.": "Attaque et défends tour à tour. Protège le Nexus.",
	"Canavar çağır, tuzak kur, can puanını sıfırla.": "Invoque des monstres, pose des pièges, réduis les points de vie à zéro.",
	"Arazi bas, büyü yap, kudretli yaratıklar çağır.": "Joue des terrains, lance des sorts, invoque de puissantes créatures.",
	"Enerji bağla, evrimleş, rakibi bayılt.": "Attache de l'énergie, évolue et mets l'adversaire K.-O.",
	"Şeritleri savun, birim çağır, dalgaları püskürt.": "Défends les voies, invoque des unités, repousse les vagues.",
	"Koridora tuzak kur, canavarları üsse varmadan durdur.": "Piège le couloir et arrête les monstres avant la base.",
	"Kuleler diz, odak ateşiyle akını kes.": "Place des tours et brise l'assaut par un tir concentré.",
	"21'e en yakın ol, kasayı geç. Kumarhane klasiği.": "Approche 21 au plus près et bats la banque. Classique du casino.",
	"Beş kart çek, en iyi poker elini tut, öde.": "Pioche cinq cartes, garde la meilleure main de poker et encaisse.",
	"İki gizli, beş ortak kart. Blöf ve strateji.": "Deux cartes cachées, cinq communes. Bluff et stratégie.",
	"Oyuncu mu banker mi? En yalın kumarhane oyunu.": "Joueur ou banque ? Le plus simple des jeux de casino.",
	"En yüksek kart kazanır. Savaşta şansını dene.": "La carte la plus forte gagne. Tente ta chance à la bataille.",
	"Renk ya da sayı uydur, elini ilk bitir. Renk-atma oyunlarının atası.": "Assortis couleur ou chiffre et vide ta main. L'ancêtre des jeux de défausse.",
	"Renk-sayı eşle, +2/+4 fırlat, son kartta seslen.": "Assortis couleur/chiffre, balance +2/+4 et annonce à la dernière.",
	"Sıralı yığınları temizle, stok desteni ilk bitir.": "Dégage les piles ordonnées et vide ton stock le premier.",
	"On aşamayı sırayla tamamla. Setler ve diziler yarışı.": "Complète dix phases dans l'ordre. Course aux brelans et aux suites.",
	"EL  SEN:%d  R1:%d  R2:%d  R3:%d": "PLIS  TOI:%d  A1:%d  A2:%d  A3:%d",
	"RAKİP ♥ %d   (minyon seç → hedef; alan boşsa üstte kahraman)": "ADVERSAIRE ♥ %d   (choisis un serviteur → cible ; plateau vide, le héros au-dessus)",
	"TÜRKÇE": "TURC",
	"ALARM: %d/10   ·   nöbetçi tetikte: %d": "ALERTE : %d/10   ·   gardes en alerte : %d",
	"DÜŞMAN ♥ %d/44   NİYET ⚔%d": "ENNEMI ♥ %d/44   INTENTION ⚔%d",
	"ZAFER — ÖDÜL SEÇ": "VICTOIRE — CHOISIS UNE RÉCOMPENSE",
	"SEN ♥ %d/40   ·   deste %d kart": "TOI ♥ %d/40   ·   deck %d cartes",
	"DÜŞMAN %d/%d   niyet ⚔%d": "ENNEMI %d/%d   intention ⚔%d",
	"EŞ  %d/%d      HAMLE  %d      SÜRE  %d:%02d": "PAIRES  %d/%d      COUPS  %d      TEMPS  %d:%02d",
	"HAFIZA EŞİ": "PAIRES DE MÉMOIRE",
	"BAHİS: %s": "MISE : %s",
	"BANKA: %d      BAHİS: %d": "BANQUE : %d      MISE : %d",
	"SEN: %d kart  AI: %d kart  DESTE: %d": "TOI : %d cartes  IA : %d cartes  PIOCHE : %d",
	"ÜS ♥ %d   ·   DALGA %d/%d   ·   💧 %d/%d": "BASE ♥ %d   ·   VAGUE %d/%d   ·   💧 %d/%d",
	"EL DEĞERİ: %d      DESTE: %d": "VALEUR DE MAIN : %d      PIOCHE : %d",
	"RENK KAÇIŞI": "FUITE DES COULEURS",
	"MATCH-3 KART": "CARTES MATCH-3",
	"KULE TIRMANIŞI": "ASCENSION DE LA TOUR",
	"DÜŞMAN  ♥ %d/%d      NİYET: ⚔ %d": "ENNEMI  ♥ %d/%d      INTENTION : ⚔ %d",
	"BİZ:%d  RAKİP:%d  ·  KOZ %s": "NOUS:%d  EUX:%d  ·  ATOUT %s",
	"%s\nKRUPİYE: %s      SEN: %d": "%s\nCROUPIER : %s      TOI : %d",
	"SEN Faz %d (%s)  ·  RAKİP Faz %d": "TOI Phase %d (%s)  ·  ADVERSAIRE Phase %d",
	"SAVAŞ": "BATAILLE",
	"Savaş": "Bataille",
	"SEN: %d      KRUPİYE: %d": "TOI : %d      CROUPIER : %d",
	"DÜŞMAN ♥ %d/46   NİYET ⚔%d   ·   RELİK: %s": "ENNEMI ♥ %d/46   INTENTION ⚔%d   ·   RELIQUE : %s",
	"♥ %d/20      🗡 %s      ZİNDAN: %d": "♥ %d/20      🗡 %s      DONJON : %d",
	"EŞLEŞME  %d      STOK  %d": "PAIRES  %d      STOCK  %d",
	"DÜŞMAN KAHRAMAN  ♥ %d": "HÉROS ENNEMI  ♥ %d",
	"PİŞTİ": "PISHTI",
	"SEN: %d kart      AI: %d kart      DESTE: %d": "TOI : %d cartes      IA : %d cartes      PIOCHE : %d",
	"ARAZI KOY (+1)": "JOUER UN TERRAIN (+1)",
	"ENERJI TAK": "ATTACHER DE L'ÉNERGIE",
	"KONUM DEGISTIR": "CHANGER DE POSITION",
	"TUT": "GARDER",
	"TUT + ÇEK": "GARDER + PIOCHER",
	"ŞARJÖR": "CHARGEUR",
	"FAZ TAMAM! → %d": "PHASE RÉUSSIE ! → %d",
	"CALL": "SUIVRE",
	"FOLD": "SE COUCHER",
	"OKÇU": "ARCHER",
	"İMP": "DIABLOTIN",
	"KLONDİKE": "KLONDIKE",
	"BÜYÜCÜ": "MAGE",
	"ŞÖVALYE": "CHEVALIER",
	"GOBLİN": "GOBELIN",
	"ZOMBİ": "ZOMBIE",
	"GRİFON": "GRIFFON",
	"TİTAN": "TITAN",
	"SÖVALYE": "CHEVALIER",
	"BÖCEK": "SCARABÉE",
	"MAKİNE": "MACHINE",
	"OBELİSK": "OBÉLISQUE",
	"NİŞANCI": "TIREUR",
	"ÖNCÜ": "AVANT-GARDE",
	"ÇAYLAK": "BLEU",
	"VAHŞİ": "SAUVAGE",
	"UÇAN": "VOLANT",
	"AĞIR": "LOURD",
	"PSİŞİK": "PSY",
	"PIÇU": "PICHU",
	"YANKESİCİ": "PICKPOCKET",
	"VURUŞ": "FRAPPE",
	"KESİK": "ENTAILLE",
	"DÜRT": "COUP SEC",
	"ÖFKE": "RAGE",
	"SAVUŞTUR": "PARER",
	"SÖNDÜR": "ÉTEINDRE",
	"İNFAZ": "EXÉCUTION",
	"ÇAL": "VOLER",
	"BÜYÜ": "SORT",
	"ŞİMŞEK": "ÉCLAIR",
	"ATEŞ": "FEU",
	"DİKEN": "ÉPINES",
	"ÇUKUR": "FOSSE",
	"DELİK": "TROU",
	"ENERJİ HALKASI (+1 enerji)": "ANNEAU D'ÉNERGIE (+1 énergie)",
	"KABUK (+8 başlangıç kalkanı)": "CARAPACE (+8 bouclier initial)",
	"KESKİN DİŞ (+2 vuruş hasarı)": "CROC ACÉRÉ (+2 dégâts de frappe)",
	"YÜREK (+10 can)": "CŒUR (+10 PV)",
	"DÖRTLÜ": "CARRÉ",
	"ÜÇLÜ": "BRELAN",
	"Klasik": "Classique",
	"İri İndeks": "Grand index",
	"Dört Köşe": "Quatre coins",
	"Minimal": "Minimal",
	"Çerçeve": "Encadré",
	"Dört Renk": "Quatre couleurs",
	"Dev Orta": "Centre géant",
	"Dizgi": "Typographié",
	"KENT": "SUITE",
	"VALE+": "VALETS OU MIEUX",
	"ROYAL FLUSH": "QUINTE ROYALE",
	"STRAIGHT FLUSH": "QUINTE FLUSH",
	"FULL HOUSE": "FULL",
	"FLUSH": "COULEUR",
	"İKİ ÇİFT": "DOUBLE PAIRE",
	"KART ÇİFTİ": "PAIRES DE CARTES",
	"Kartların — CALL ile flop": "Tes cartes — SUIVRE pour voir le flop",
	"Senin sıran — ÇEK": "À toi — PIOCHE",
	"DESTE çek": "Pioche dans la PIOCHE",
	"DESTE ya da ATIK çek": "Pioche dans la PIOCHE ou la DÉFAUSSE",
	"DÜŞMAN %d/%d": "ENNEMI %d/%d",
	"2 ÜÇLÜ SET": "2 BRELANS",
	"SET3 + DİZİ4": "BRELAN3 + SUITE4",
	"SET4 + DİZİ4": "CARRÉ4 + SUITE4",
	"SAVUN": "DÉFENDRE",
	"EZ": "ÉCRASER",
	"%s bitti — sıradaki: %s": "%s terminé — au suivant : %s",
	"AI KNOCK kazandı": "L'IA gagne en frappant",
	"AL-DÖN! AI +%d": "RAMASSAGE ! IA +%d",
	"ALARM! Yakalandın": "ALERTE ! Tu as été repéré",
	"ATEŞ ET / PALA / ŞARJÖR": "TIRER / SABRE / CHARGEUR",
	"BERABERE — pot bölüşüldü": "ÉGALITÉ — pot partagé",
	"Bir kart AT (kart seç → STOK ÇEK yerine tekrar dokun)": "DÉFAUSSE une carte (choisis-la → retouche au lieu de PIOCHER)",
	"BİZ %d  ·  RAKİP %d el": "NOUS %d  ·  EUX %d plis",
	"DALGA %d — KULE DİZ": "VAGUE %d — PLACE DES TOURS",
	"DÜŞMAN KAHRAMAN DÜŞTÜ!": "LE HÉROS ENNEMI EST TOMBÉ !",
	"DÜŞMAN YENİLDİ!": "ENNEMI VAINCU !",
	"DÜŞMAN İNDİRİLDİ!": "ENNEMI ABATTU !",
	"DÜŞTÜN": "TU ES TOMBÉ",
	"Faz henüz tamam değil: %s": "Phase pas encore complète : %s",
	"GEÇERSİZ GRUP": "GROUPE INVALIDE",
	"GEÇERSİZ MELD": "COMBINAISON INVALIDE",
	"GRUP SEÇ + AT": "CHOISIS UN GROUPE + DÉFAUSSE",
	"HEPSİ YENİLDİ!": "TOUS VAINCUS !",
	"KAHRAMANIN DÜŞTÜ": "TON HÉROS EST TOMBÉ",
	"KAYBETTİN  -%d": "PERDU  -%d",
	"KRUPİYE KAZANDI": "LE CROUPIER GAGNE",
	"RAKİP KAHRAMAN DÜŞTÜ!": "LE HÉROS ADVERSE EST TOMBÉ !",
	"RELİK: %s": "RELIQUE : %s",
	"SAVAŞ!": "BATAILLE !",
	"SOYGUN TAMAM! %d altın": "CASSE RÉUSSI ! %d d'or",
	"STOK'U BİTİR": "VIDE LE STOCK",
	"Senin sıran — ÇEK  (Faz: %s)": "À toi — PIOCHE  (Phase : %s)",
	"TÜM DALGALAR PÜSKÜRTÜLDÜ!": "TOUTES LES VAGUES REPOUSSÉES !",
	"ZAFER! 1 kart seç — deste büyür": "VICTOIRE ! Choisis 1 carte — ton deck grandit",
	"ZİNDAN SAVUNULDU!": "DONJON DÉFENDU !",
	"ZİNDAN TEMİZ!": "DONJON NETTOYÉ !",
	"ÖLDÜN": "TU ES MORT",
	"ÜS DÜŞTÜ": "BASE DÉTRUITE",
	"ŞARJÖR DOLDU": "CHARGEUR RECHARGÉ",
	"DİZİ 7": "SUITE 7",
	"DİZİ 8": "SUITE 8",
	"DİZİ 9": "SUITE 9",
	"2 DÖRTLÜ SET": "2 CARRÉS",
	"7 AYNI RENK": "7 DE LA MÊME COULEUR",
	"SET5 + SET2": "BRELAN5 + BRELAN2",
	"SET5 + SET3": "BRELAN5 + BRELAN3",
	"BAHİS SEÇ + DAĞIT": "CHOISIS UNE MISE + DISTRIBUE",
	# ── YENİ OYUNLAR: As Yukarı · Kuşatılmış Kale · Güzel Lucie · Boşluklar ──
	# "DAĞITIM" = kalan yeniden-dağıtım hakkı (Güzel Lucie / Boşluklar).
	"As Yukarı":
		"As en haut",
	"Kuşatılmış Kale":
		"Château assiégé",
	"Güzel Lucie":
		"La Belle Lucie",
	"Boşluklar":
		"Trous",
	"AS YUKARI":
		"AS EN HAUT",
	"KUŞATILMIŞ KALE":
		"CHÂTEAU ASSIÉGÉ",
	"GÜZEL LUCIE":
		"LA BELLE LUCIE",
	"BOŞLUKLAR":
		"TROUS",
	"Temel yok — kartları at. Aynı takımın büyüğü küçüğü siler.":
		"Pas de fondation — ici on défausse. Une carte plus haute de la même couleur élimine la plus basse.",
	"Deste yok, şans yok. Kırk sekiz kart açık; sıralama sende.":
		"Pas de pioche, pas de chance. Quarante-huit cartes visibles ; l'ordre, c'est à toi de le trouver.",
	"On sekiz yelpaze, takımına göre diz. Tıkanınca iki kez karıştır.":
		"Dix-huit éventails, décroissant par couleur. Bloqué ? Rebats — deux fois seulement.",
	"Dört boşluk, tek doğru kart. Her satırı 2'den papaza diz.":
		"Quatre trous, une seule carte convient à chacun. Range chaque rangée du 2 au roi.",
	"DAĞITIM":
		"DONNES",
	# ── YENİ OYUNLAR: Budala · Scopa · Krible · Kanasta ──────────────
	# Oyun adları uluslararası karşılıklarıyla verildi (Budala→Durak,
	# Krible→Cribbage, Kanasta→Canasta); Scopa her dilde aynı.
	"Budala":
		"Durak",
	"Scopa":
		"Scopa",
	"Krible":
		"Cribbage",
	"Kanasta":
		"Canasta",
	"BUDALA":
		"DURAK",
	"SCOPA":
		"SCOPA",
	"KRİBLE":
		"CRIBBAGE",
	"KANASTA":
		"CANASTA",
	"Saldır, savun, kartları yak. Elinde kart kalan son kişi kaybeder.":
		"Attaque, défends, brûle les cartes. Le dernier qui a des cartes perd.",
	"Attığın kartın değeri masadaki toplama eşitse hepsini al. 11 puana koş.":
		"Si la valeur de ta carte égale une somme sur la table, prends tout. Jusqu'à 11.",
	"15'ler, çiftler, diziler — aynı el üç kez sayılır. 121 puana ilk ulaşan.":
		"Quinze, paires, suites — la même main compte trois fois. Premier à 121.",
	"Yedi kartlık perler kur. İki kanasta olmadan elini bitiremezsin.":
		"Construis des combinaisons de sept cartes. Pas de sortie sans deux canastas.",
	"AL":
		"PRENDRE",
	"AT":
		"DÉFAUSSER",
	"AÇILIŞ BARAJI YETMİYOR":
		"SEUIL D'OUVERTURE NON ATTEINT",
	"BOT":
		"BOT",
	"BOT KAZANDI":
		"LE BOT GAGNE",
	"BOT MASAYI ALDI":
		"LE BOT A PRIS LA TABLE",
	"BUDALA SENSİN":
		"C'EST TOI LE DURAK",
	"BİTİRMEK İÇİN 2 KANASTA GEREK":
		"IL FAUT 2 CANASTAS POUR SORTIR",
	"EKLE ya da PAS":
		"AJOUTE ou PASSE",
	"EL":
		"MAIN",
	"GO — sen devam":
		"GO — tu continues",
	"KART":
		"CARTES",
	"KARTLAR YANDI":
		"CARTES BRÛLÉES",
	"KOZ":
		"ATOUT",
	"KRİB":
		"CRIB",
	"KRİBE İKİ KART AT":
		"DÉFAUSSE DEUX AU CRIB",
	"MASAYI ALDIN":
		"TU AS PRIS LA TABLE",
	"PAS":
		"PASSER",
	"PER":
		"COMBINER",
	"PER KURULDU":
		"COMBINAISON POSÉE",
	"PER kur ya da AT":
		"COMBINE ou DÉFAUSSE",
	"PERLERİN":
		"TES COMBINAISONS",
	"PUAN":
		"POINTS",
	"SAVUN ya da AL":
		"DÉFENDS ou PRENDS",
	"SAYMA TURU":
		"TOUR DE COMPTE",
	"SEN SALDIR":
		"À TOI D'ATTAQUER",
	"TOPLAM":
		"TOTAL",
	"YENİ EL":
		"NOUVELLE MAIN",
	"YIĞIN":
		"PIOCHE",
	"YIĞIN AL":
		"PRENDRE LE TAS",
	"YIĞIN SIFIRLANDI":
		"TAS REMIS À ZÉRO",
	"YIĞINI ALDIN":
		"TU AS PRIS LE TAS",
	"ÇEK ile başla":
		"commence par piocher",
	"ÇEK ya da YIĞIN AL":
		"PIOCHE ou PRENDS LE TAS",
	"SON KARTINI PERLEYEMEZSİN — 2 KANASTA GEREK":
		"TU NE PEUX PAS POSER TA DERNIÈRE CARTE — IL FAUT 2 CANASTAS",
	"YENİDEN DAĞIT":
		"REDONNER",
	"DÜŞMAN ♥ %d/46   ·   NİYET ⚔%d":
		"ENNEMI ♥ %d/46   ·   INTENTION ⚔%d",
	# ── PAYLAŞIM KARTI ───────────────────────────────────────────
	"PAYLAŞ":
		"PARTAGER",
	"%d hamle · %d:%02d":
		"%d coups · %d:%02d",
	"KAYDEDİLEMEDİ":
		"ENREGISTREMENT IMPOSSIBLE",
	"İNDİRİLENLER klasörüne kaydedildi":
		"Enregistré dans ton dossier TÉLÉCHARGEMENTS",
	"%s KAZANDI  (%d-%d)%s":
		"%s GAGNE  (%d-%d)%s",
	"%s KAZANDI! +%d":
		"%s GAGNE ! +%d",
	"AI KAZANDI  %d-%d":
		"L'IA GAGNE  %d-%d",
	"AI KNOCK — SEN %d, AI %d":
		"L'IA FRAPPE — TOI %d, IA %d",
	"AI YANIV — AI %d, SEN %d":
		"IA YANIV — IA %d, TOI %d",
	"ARAZI — mana tavani %d":
		"TERRAIN — plafond de mana %d",
	"ASSAF! AI %d ≤ %d":
		"ASSAF ! IA %d ≤ %d",
	"BLACKJACK!  +%d":
		"BLACKJACK !  +%d",
	"CEZA — SEN:%d  R1:%d  R2:%d  R3:%d":
		"PÉNALITÉ — TOI:%d  A1:%d  A2:%d  A3:%d",
	"DALGA %d":
		"VAGUE %d",
	"EL 7'DEN FAZLA":
		"MAIN AU-DESSUS DE 7",
	"EL — SEN %d  R1 %d  R2 %d  R3 %d":
		"MAIN — TOI %d  A1 %d  A2 %d  A3 %d",
	"ENERJI takildi":
		"ÉNERGIE bloquée",
	"FLOP":
		"FLOP",
	"GAUNTLET TAMAM!":
		"GANTELET TERMINÉ !",
	"KAZANDIN":
		"TU GAGNES",
	"KAZANDIN  %d-%d":
		"TU GAGNES  %d-%d",
	"KAZANDIN  +%d":
		"TU GAGNES  +%d",
	"KNOCK yapabilirsin":
		"Tu peux FRAPPER",
	"KNOCK! +%d (sen %d, AI %d)":
		"FRAPPE ! +%d (toi %d, IA %d)",
	"KONTRAT: %s":
		"CONTRAT : %s",
	"KONUM: %s":
		"POSITION : %s",
	"KOZ: %s":
		"ATOUT : %s",
	"MANA %d — MİNYON OYNA":
		"MANA %d — JOUE UN SERVITEUR",
	"MANA %d/%d":
		"MANA %d/%d",
	"MELD yap veya bir kart AT":
		"COMBINE ou DÉFAUSSE une carte",
	"OYNA'ya bas":
		"Appuie sur JOUER",
	"OYUNU KAZANDIN!":
		"TU AS GAGNÉ LA PARTIE !",
	"PAS — pot rakibe (%d)":
		"SE COUCHER — pot à l'adversaire (%d)",
	"RIVER":
		"RIVER",
	"Rakip oynuyor...":
		"L'adversaire joue...",
	"Rakip: %s — kaybettin":
		"Adversaire : %s — tu as perdu",
	"SEN %d  ·  R1 %d  ·  R2 %d  ·  R3 %d puan":
		"TOI %d  ·  A1 %d  ·  A2 %d  ·  A3 %d points",
	"TEKRAR OYNA":
		"REJOUER",
	"TURN":
		"TURN",
	"YANIV! SEN %d, AI %d":
		"YANIV ! TOI %d, IA %d",
	"ALEV":
		"FLAMME",
	"MELEK":
		"ANGE",
	"AYI":
		"OURS",
	"BALYOZ":
		"MASSE",
	"BASKINCI":
		"PILLARD",
	"DEV":
		"GÉANT",
	"DUMAN":
		"FUMÉE",
	"EFSANE":
		"LÉGENDE",
	"EJDER":
		"DRAGON",
	"ELF":
		"ELFE",
	"GOLEM":
		"GOLEM",
	"HARPİ":
		"HARPIE",
	"HİDRA":
		"HYDRE",
	"KALKAN":
		"BOUCLIER",
	"KARA EJDER":
		"DRAGON NOIR",
	"KARANLIK":
		"TÉNÈBRES",
	"KURIBOH":
		"KURIBOH",
	"KURT":
		"LOUP",
	"MIZRAK":
		"LANCE",
	"PALA":
		"COUTELAS",
	"PATLAMA":
		"EXPLOSION",
	"SAVUR":
		"BALAYER",
	"SEK-KES":
		"SAUT-COUPE",
	"SET":
		"SET",
	"SIN":
		"TAPIR",
	"SOLUK":
		"PÂLE",
	"SOYGUN":
		"BRAQUAGE",
	"SU":
		"EAU",
	"SUR":
		"REMPART",
	"TABANCA":
		"PISTOLET",
	"TOP":
		"CANON",
	"USTA":
		"MAÎTRE",
	"VUR-KAP":
		"FRAPPE-PRISE",
	"YAR":
		"FENDRE",
	"YAYLIM":
		"VOLÉE",
	"%s   KOZ: %s":
		"%s   ATOUT : %s",
	"%s  ·  CEZA SEN:%d":
		"%s  ·  PÉNALITÉ TOI:%d",
	"BLACKJACK":
		"BLACKJACK",
	"DEADWOOD: %d      DESTE: %d":
		"DEADWOOD : %d      PIOCHE : %d",
	"KASA: %d  ·  POT: %d":
		"BANQUE : %d  ·  POT : %d",
	"SEN  ♥ %d/%d   🛡 %d   ⚡ %d/3":
		"TOI  ♥ %d/%d   🛡 %d   ⚡ %d/3",
	"SEN ♥ %d/%d   🛡 %d   ⚡ %d/%d":
		"TOI ♥ %d/%d   🛡 %d   ⚡ %d/%d",
	"SEN ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d":
		"TOI ♥ %d/30   🛡 %d   ⚡ %d/3   🔫 %d/%d",
	"SEN ♥ %d/34   🛡 %d   ⚡ %d/3   ·   hedef #%d":
		"TOI ♥ %d/34   🛡 %d   ⚡ %d/3   ·   cible #%d",
	"SEN ♥ %d/40   🛡 %d   ⚡ %d/3   ·   deste %d":
		"TOI ♥ %d/40   🛡 %d   ⚡ %d/3   ·   pioche %d",
	"SEN: %d      AI: %d      STOK: %d":
		"TOI : %d      IA : %d      PIOCHE : %d",
	"SEN: %d  AI: %d  DESTE: %d":
		"TOI : %d  IA : %d  PIOCHE : %d",
	"SKOR  %d":
		"SCORE  %d",
	"STOK: %d      DESTE: %d":
		"PIOCHE : %d      RÉSERVE : %d",
	"SEN  ♥ %d      MANA %d/%d":
		"TOI  ♥ %d      MANA %d/%d",
	"GERÇEK PARA YOK": "AUCUN ARGENT RÉEL",
	"Bu oyun bir kumarhane oyununun BENZETİMİDİR. Gerçek para kullanılmaz, jeton satın alınamaz ve kazanılan hiçbir şeyin maddi karşılığı yoktur. Buradaki başarı, gerçek kumarda başarı anlamına GELMEZ.": "Ce jeu est une SIMULATION de jeu de casino. Aucun argent réel n'est utilisé, les jetons ne peuvent pas être achetés et aucun gain n'a de valeur monétaire. Réussir ici ne signifie PAS réussir aux jeux d'argent.",
	"ANLADIM": "J'AI COMPRIS",
},
}

var locale := "tr"

## Desteklenen diller — arayüzde bu SIRAYLA döner.
const LOCALES := ["tr", "en", "de", "es", "fr"]
const LOCALE_NAMES := {"tr": "TÜRKÇE", "en": "ENGLISH", "de": "DEUTSCH",
	"es": "ESPAÑOL", "fr": "FRANÇAIS"}

func _ready() -> void:
	# Her dil için ayrı Translation. Anahtar = TÜRKÇE metnin kendisi.
	for code in LANGS:
		var t := Translation.new()
		t.locale = code
		var d: Dictionary = LANGS[code]
		for k in d:
			t.add_message(k, String(d[k]))
		TranslationServer.add_translation(t)
	# TÜRKÇE İÇİN KİMLİK ÇEVİRİSİ ŞART: yalnız yabancı diller kayıtlıyken Godot, locale "tr"
	# olsa bile geri-düşüşle başka bir dili uyguluyor → Türkçe modda arayüz yabancı dilde
	# çıkıyordu. Anahtar→anahtar eşlemesi bu geri-düşüşü keser.
	var tr_t := Translation.new()
	tr_t.locale = "tr"
	for k in LANGS["en"]:
		tr_t.add_message(k, k)
	TranslationServer.add_translation(tr_t)
	# İLK AÇILIŞTA CİHAZIN DİLİNİ KULLAN: kayıtlı tercih yoksa koşulsuz "tr" seçmek,
	# beş dilde yayımlanan bir oyunu yabancı oyuncu için Türkçe açmak demekti.
	var saved := String(Save.get_value("locale", ""))
	if saved == "":
		var sys_lang := OS.get_locale_language()
		saved = sys_lang if sys_lang in LOCALES else "en"
	set_locale(saved)

func set_locale(loc: String) -> void:
	locale = loc if loc in LOCALES else "tr"
	TranslationServer.set_locale(locale)
	Save.set_value("locale", locale)

## Sıradaki dile geçer (tr → en → de → es → fr → tr).
func toggle() -> String:
	var i := LOCALES.find(locale)
	set_locale(String(LOCALES[(i + 1) % LOCALES.size()]))
	return locale

func locale_name() -> String:
	return String(LOCALE_NAMES.get(locale, locale.to_upper()))

## Çeviri kapsamı raporu (test/denetim için).
func coverage() -> int:
	return LANGS["en"].size()
