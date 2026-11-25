extends Node
## Okey Classic — YERELLEŞTİRME (autoload "Loc").
##
## Aurora, Card Royale ve Night Hunt ile AYNI desen: kaynak dil Türkçe,
## anahtar = Türkçe metnin KENDİSİ. Çevirisi olmayan dize Türkçe kalır.
##
## TUZAK — "tr" İÇİN KİMLİK ÇEVİRİSİ ŞART: yalnız yabancı diller kayıtlıyken
## Godot, locale "tr" olsa bile geri-düşüşle başka bir dili uygular ve Türkçe
## modda arayüz yabancı dilde çıkar (Card Royale'de yaşandı).
##
## OYUN TERİMLERİ — ÇEVİRİ DEĞİL KARŞILIK ARANDI:
##   GÖSTERGE  → gösterge taşı (indicator), okeyi belirleyen taş
##   İŞLE      → açılmış perlere taş ekleme (meld/lay off)
##   DİZ       → elini otomatik sırala (sort)
##   SERİ AÇ / ÇİFT AÇ → 101 puanla ya da 5 çiftle açılış
##   OKEY      → ÇEVRİLMEDİ: oyunun adı ve taşın adı, Rummikub gibi özel ad.

const LANGS := {
"en": {
	# bot adları — data/content/botlar.json'dan gelir, ekranda masa
	# levhalarında ve skor tablosunda görünür
	"Kartal": "Eagle",
	"Sabırlı Nedim": "Patient Nedim",
	"Fırsatçı": "Opportunist",
	"Temkinli Ayla": "Cautious Ayla",
	"Rüzgâr": "Windy",
	"Cimri Halit": "Stingy Halit",
	"Cesur Deniz": "Bold Deniz",
	"Ölçülü Sema": "Measured Sema",
	"Kilit Nur": "Locked-Up Nur",
	"Cömert Baki": "Generous Baki",
	"Hafızalı Efe": "Sharp-Memory Efe",
	"Dalgın Suat": "Absent-Minded Suat",
	"Toplayıcı": "Collector",
	"Seçici Pınar": "Picky Pinar",
	"Açgözlü Kaan": "Greedy Kaan",
	"Kanaatkâr": "Content",
	"Şimşek": "Lightning",
	"Ağır Abi": "Slow Coach",
	"Tetikte": "On Guard",
	"Düşünen Melek": "Thoughtful Melek",
	"Usta Cem": "Master Cem",
	"Çaylak Ozan": "Rookie Ozan",
	"Kurnaz Leyla": "Cunning Leyla",
	"Sakin Rıza": "Calm Riza",
	"ISTAKAN": "RACK",
	"TAŞ ÇEK": "DRAW A TILE",
	"SOLDAKİNİN ATTIĞI": "LEFT PLAYER'S DISCARD",
	"PER YAP": "MAKE A MELD",
	"Bu taşın BİR ÜSTÜ o elin okeyidir. Okey her taşın yerine geçer.": "The tile ONE ABOVE this one is the okey for the hand. The okey stands in for any tile.",
	"Taşların burada. Sürükleyerek dizebilir, DİZ düğmesiyle otomatik dizdirebilirsin.": "Your tiles live here. Drag to sort them, or use SORT to arrange them automatically.",
	"Sıran gelince ortadaki desteye dokunarak taş çek.": "When it is your turn, tap the stack in the middle to draw a tile.",
	"Yalnız SOLUNDAKİ oyuncunun attığı taşı alabilirsin. Altın çerçeveli olan odur.": "You may only take the tile discarded by the player on your LEFT — the one with the gold frame.",
	"Aynı renkten ardışık üç taş (5-6-7) ya da aynı sayıdan farklı renk üç taş (7-7-7). Hepsini perleyince bitirirsin.": "Three consecutive tiles of one colour (5-6-7), or three of the same number in different colours (7-7-7). Meld them all to go out.",
	"%d / %d  ·  devam için dokun": "%d / %d  ·  tap to continue",
	"DİL": "LANGUAGE",
	# ── oyun akışı ──
	"SENİN SIRAN": "YOUR TURN", "taş at": "discard a tile", "taş çek": "draw a tile",
	"EL BİTTİ": "HAND OVER", "EL BİTTİ — kazanan: %s": "HAND OVER — winner: %s",
	"Eli sen kazandın": "You won the hand", "Bot %d kazandı": "Bot %d won",
	"BERABERE": "DRAW", "SÜRE DOLDU — otomatik oynandı": "TIME UP — played automatically",
	"Yığın bitti": "Stack empty", "GÖSTERGE": "INDICATOR", "SEN": "YOU", "TOPLAM": "TOTAL",
	"ÖNCE İŞLENECEK TAŞI SEÇ": "FIRST PICK THE TILE TO LAY OFF",
	"BU TAŞ MASADAKİ HİÇBİR PERE UYMUYOR": "THIS TILE FITS NO MELD ON THE TABLE",
	"kırmızı": "red", "sarı": "yellow", "mavi": "blue", "siyah": "black",
	# ── düğmeler ──
	"DİZ": "SORT", "İŞLE": "LAY OFF", "GERİ AL": "UNDO",
	"SERİ AÇ": "OPEN WITH RUNS", "ÇİFT AÇ": "OPEN WITH PAIRS", "5 çift": "5 pairs",
	"ATLA ✕": "SKIP ✕", "KAPAT": "CLOSE", "DEVAM ET": "RESUME", "ÇETELE": "SCORES",
	"İSTATİSTİK": "STATS", "SES: AÇIK": "SOUND: ON", "SES: KAPALI": "SOUND: OFF",
	"ANA MENÜ": "MAIN MENU", "YENİ OYUN": "NEW GAME",
	"KALDIĞIN YERDEN DEVAM": "CONTINUE WHERE YOU LEFT OFF",
	"DURAKLATILDI": "PAUSED", "KÜNYE & GİZLİLİK": "CREDITS & PRIVACY",
	# ── menü ──
	"MASA": "TABLE", "TAŞ": "TILES", "OYUN": "GAME",
	# ── KADRO SATIRI (menü) ─────────────────────────────────────────────
	# `okey_masa` anahtarı yazılmadığı için 8 kadronun 7'si erişilemezdi;
	# seçici eklendi ve kadro ADLARI ekrana çıkmaya başladı. `masalar.json`
	# Türkçe duruyor — çeviri olmasa dört dilde Türkçe mekân adları görünür
	# (`tools/qa/i18n.py` bunu sızıntı sayar). Sekiz kadronun yedisi burada;
	# "Çay Bahçesi" masa temasıyla AYNI dize olduğu için bu sözlükte aşağıda
	# zaten çevrili — aynı anahtarı ikinci kez yazmak ayrıştırma hatasıdır.
	"KADRO": "LINEUP",
	"TİTREŞİM": "VIBRATION",
	"AÇIK": "ON",
	"KAPALI": "OFF",
	"Kahvehane": "Coffeehouse",
	"Emekli Kulübü": "Retirees' Club",
	"Sahil Kıraathanesi": "Seaside Tea House",
	"Kışlık Salon": "Winter Parlour",
	"Vapur Salonu": "Ferry Saloon",
	"Mahalle Odası": "Neighbourhood Room",
	"Gece Masası": "Midnight Table",
	"Klasik Yeşil": "Classic Green", "Ceviz Ahşap": "Walnut Wood",
	"Fildişi": "Ivory", "Kâğıt": "Paper", "Zümrüt": "Emerald",
	# ── istatistik ──
	"Kazanılan el": "Hands won", "Masada geçen süre": "Time at the table",
	"Şu anki seri": "Current streak", "SERİ": "STREAK",
	"Çiftten bitirme": "Finished with pairs", "kapatmak için dokun": "tap to close",
	"%d puana ulaşan elenir  ·  kapatmak için dokun":
		"reaching %d points knocks you out  ·  tap to close",
	# ── ilerleme ──
	"AÇMAK İÇİN %d PUAN GEREK — elinde %d": "OPENING NEEDS %d POINTS — you have %d",
	"ÇİFTTEN AÇMAK İÇİN %d ÇİFT GEREK — elinde %d":
		"OPENING WITH PAIRS NEEDS %d PAIRS — you have %d",
	"Sonraki taş skini «%s» — %d el sonra": "Next tile skin «%s» — in %d hands",
	"%s — %s   ·   yığın %d": "%s — %s   ·   stack %d",
	"🎁 GÜNLÜK BONUS  ·  %d gün üst üste  ·  +%d el":
		"🎁 DAILY BONUS  ·  %d-day streak  ·  +%d hands",
	# ── künye & gizlilik ──
	"— GİZLİLİK —": "— PRIVACY —", "— MOTOR —": "— ENGINE —",
	"— SES —": "— AUDIO —", "— OYUN —": "— GAME —", "— YAZI TİPİ —": "— FONT —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "This game collects NO personal data.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"No internet connection is used; there are no analytics.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Your saves stay on your device and are removed with the game.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Data controller: Umut Amal · Türkiye",
	"Kenney.nl — CC0 1.0 (atıf gerekmez)": "Kenney.nl — CC0 1.0 (no attribution required)",
	"Arayüz, jeton, çarpma ve ortam sesleri.":
		"Interface, chip, impact and ambience sounds.",
	"Tam lisans metinleri uygulamayla birlikte gelir:":
		"Full license texts ship with the app:",
	"© Umuty — kural motoru, botlar ve görseller özgün.":
		"© Umuty — rule engine, bots and visuals are original.",
	# ── okey varyantları (16 kural seti + 4 öğrenme kademesi) ──
	"TEMEL": "BASICS",
	"SAYILI OKEY": "POINT OKEY",
	"PER KURALLARI": "MELD RULES",
	"MASA USTALIĞI": "TABLE MASTERY",
	"14 taş · seri ve küme · 7 çiftle de biter": "14 tiles · runs and sets · 7 pairs also wins",
	"Masaya açmak için 101 puan · işleme serbest": "101 points to open · laying off allowed",
	"11 taşlık el · en kısa oyun": "11-tile hand · the shortest game",
	"Okey taşı yok · yalnız sahte okeyler joker": "No okey tile · only false jokers are wild",
	"Yalnız 7 birebir çiftle bitilir · per yolu kapalı": "Win only with 7 exact pairs · melds not allowed",
	"Açılış barajı 51 · 101'in yumuşak girişi": "Opening threshold 51 · a gentle way into 101",
	"Açılış barajı 151 · uzun per avı": "Opening threshold 151 · a long hunt for melds",
	"Yalnız çiftten açılır ve çiftten bitilir": "Open with pairs and finish with pairs only",
	"Yalnız SERİ geçerli · küme yok": "Runs only · no sets",
	"Yalnız KÜME geçerli · 12 taşla oynanır": "Sets only · played with 12 tiles",
	"Perler en az 4 taş · 12 taşlık el": "Melds need at least 4 tiles · 12-tile hand",
	"Joker yok · 104 taş · 6 çiftle de biter": "No jokers · 104 tiles · 6 pairs also wins",
	"30 puanla açılır · masa sürekli büyür": "Open with 30 points · the table keeps growing",
	"Her el ayrı sözleşme · 7 elde bir tur": "A different contract each hand · a round is 7 hands",
	"Artık 7 puanın altına inince VUR ve bitir": "When your leftovers drop below 7, KNOCK and end it",
	"Açtığın perin değeri sana yazılır · 500'e ilk ulaşan": "Melds you lay down score for you · first to 500 wins",
	# ── VARYANT KURAL METİNLERİ ───────────────────────────────────
	# Sayısal eşikler (101 · 51 · 151 · 500 · 7 çift · taş sayıları)
	# ÇEVRİLMEDİ, olduğu gibi taşındı: kuralın sayısını değiştirmek
	# oyuncuya YANLIŞ kural öğretir.
	# Klasik Okey
	"DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.":
		"DEAL: 106 tiles; the starter takes 15, everyone else 14.",
	"GÖSTERGE: açılan taşın bir üstü o elin OKEY'idir; sahte okeyler onun yerine geçer.":
		"INDICATOR: the tile one above the turned one is that hand's OKEY; false jokers stand in for it.",
	"PER: aynı renkte 3+ ardışık (12-13-1 sarması geçerli) ya da aynı sayıdan 3-4 farklı renk.":
		"MELD: 3+ consecutive in one colour (the 12-13-1 wrap counts) or 3-4 different colours of the same number.",
	"BİTİŞ: 14 taş perlere bölünürse ya da 7 birebir çift olursa, 15.'yi atarak bitirilir.":
		"GOING OUT: if the 14 tiles split into melds, or form 7 exact pairs, you finish by discarding the 15th.",
	"PUAN: kazanan 1 el yazar; okeyi atarak bitirdiyse 2 el. 5 el kazanan maçı alır.":
		"SCORING: the winner takes 1 hand; 2 if they went out by discarding the okey. First to 5 hands wins the match.",
	"CEZA: yok — yığın biterse el berabere kapanır.":
		"PENALTY: none — if the stack runs out, the hand ends in a draw.",
	# 101 Okey
	"AÇILIŞ: masaya serilen perlerin toplamı en az 101 olmalı; ya da en az 5 ÇİFT.":
		"OPENING: the melds you lay down must total at least 101; or at least 5 PAIRS.",
	"İŞLEME: açıldıktan sonra kendi ve rakip perlerine taş eklenir.":
		"LAYING OFF: once open, you may add tiles to your own and your opponents' melds.",
	"BİTİŞ: açılmadan bitirilemez. Çiftten açan 8 çiftle biter.":
		"GOING OUT: you cannot finish without opening. If you opened with pairs, you finish with 8 pairs.",
	"PUAN: kazananın puanından 101 DÜŞÜLÜR — amaç puanı düşük tutmaktır.":
		"SCORING: 101 is SUBTRACTED from the winner's score — the aim is to keep your score low.",
	"CEZA: hiç açmayan 202 · elde kalan taş sayı değeri · joker 25 · çiftten açan iki kat.":
		"PENALTY: never opened 202 · leftover tiles at face value · joker 25 · double if you opened with pairs.",
	"ELEME: 101 cezaya ulaşan elenir; üç kişi elenince maç biter.":
		"ELIMINATION: reaching 101 penalty points knocks you out; the match ends when three players are out.",
	# Hızlı Okey
	"DAĞITIM: 106 taş, başlayan 12 diğerleri 11 taş alır — yığın uzun sürer.":
		"DEAL: 106 tiles; the starter takes 12, everyone else 11 — the stack lasts longer.",
	"GÖSTERGE: klasikle aynı; okey ve sahte okeyler joker.":
		"INDICATOR: same as classic; the okey and the false jokers are wild.",
	"PER: aynı renkte 3+ ardışık ya da aynı sayıdan 3-4 farklı renk.":
		"MELD: 3+ consecutive in one colour, or 3-4 different colours of the same number.",
	"BİTİŞ: 11 taş perlere bölünürse 12.'yi atarak bitirilir. Çift yolu YOK (11 tek sayıdır).":
		"GOING OUT: if the 11 tiles split into melds you finish by discarding the 12th. NO pair route (11 is odd).",
	"PUAN: kazanan 1 el, okeyle 2 el. 3 el kazanan maçı alır.":
		"SCORING: the winner takes 1 hand, 2 with the okey. First to 3 hands wins the match.",
	"CEZA: yok.":
		"PENALTY: none.",
	# Kör Okey
	"GÖSTERGE: açılır ama OKEY TÜRETMEZ — gösterge yalnız bir taştır.":
		"INDICATOR: it is turned but DERIVES NO OKEY — here the indicator is just a tile.",
	"JOKER: yalnız iki sahte okey (yıldızlı taş). Elde 106'da 2 joker kalır.":
		"JOKERS: only the two false okeys (the starred tiles). Out of 106 tiles, 2 jokers remain.",
	"PER: klasikle aynı; seri ve küme geçerli, sarma serbest.":
		"MELD: same as classic; runs and sets both count, wrapping allowed.",
	"BİTİŞ: 14 taş perlere bölünür ya da 7 çift olur.":
		"GOING OUT: the 14 tiles split into melds, or form 7 pairs.",
	"PUAN: kazanan 1 el. Okey olmadığı için okey çarpanı yoktur.":
		"SCORING: the winner takes 1 hand. With no okey there is no okey multiplier.",
	# Yedi Çift Okeyi
	"PER: masaya per SERİLMEZ; seri ve küme bu varyantta bitirmez.":
		"MELD: nothing is LAID DOWN; runs and sets do not end the hand in this variant.",
	"BİTİŞ: elde 7 birebir aynı taş çifti olmalı (aynı renk aynı sayı).":
		"GOING OUT: your hand must hold 7 exact pairs (same colour, same number).",
	"JOKER: okey ve sahte okey tek kalan taşı çifte tamamlar; iki joker bir çift sayılır.":
		"JOKERS: the okey and false okey complete a lone tile into a pair; two jokers count as one pair.",
	# 51 Okey
	"AÇILIŞ: perlerin toplamı en az 51 · ya da en az 4 ÇİFT.":
		"OPENING: melds totalling at least 51 · or at least 4 PAIRS.",
	"İŞLEME: açıldıktan sonra masadaki perlere taş eklenir.":
		"LAYING OFF: once open, you may add tiles to the melds on the table.",
	"BİTİŞ: açılmadan bitirilemez. Çiftten açan 7 çiftle biter.":
		"GOING OUT: you cannot finish without opening. If you opened with pairs, you finish with 7 pairs.",
	"PUAN: kazananın puanından 51 düşülür.":
		"SCORING: 51 is subtracted from the winner's score.",
	"CEZA: hiç açmayan 101 · elde kalan taş değeri · joker 20 · çiftten açan iki kat.":
		"PENALTY: never opened 101 · leftover tiles at value · joker 20 · double if you opened with pairs.",
	"ELEME: 151 cezaya ulaşan elenir.":
		"ELIMINATION: reaching 151 penalty points knocks you out.",
	# 151 Okey
	"AÇILIŞ: perlerin toplamı en az 151 · ya da en az 6 ÇİFT.":
		"OPENING: melds totalling at least 151 · or at least 6 PAIRS.",
	"SONRADAN AÇMA: baraj geçildikten sonra yeni perler tek tek serilebilir.":
		"LATER MELDS: once past the threshold, new melds may be laid down one at a time.",
	"İŞLEME: masadaki perlere taş eklenir.":
		"LAYING OFF: tiles may be added to the melds on the table.",
	"PUAN: kazananın puanından 151 düşülür.":
		"SCORING: 151 is subtracted from the winner's score.",
	"CEZA: hiç açmayan 302 · joker 30 · çiftten açan iki kat.":
		"PENALTY: never opened 302 · joker 30 · double if you opened with pairs.",
	# Çift 101 Okey
	"AÇILIŞ: SERİ YOLU KAPALI — yalnız 5 ÇİFT masaya serilerek açılır.":
		"OPENING: THE RUN ROUTE IS CLOSED — you open only by laying down 5 PAIRS.",
	"BİTİŞ: açılan oyuncu 8 çifte ulaşınca biter; perlerle bitiş yoktur.":
		"GOING OUT: an opened player finishes on reaching 8 pairs; there is no finish by melds.",
	"JOKER: tek kalan taşı çifte tamamlar.":
		"JOKER: completes a lone tile into a pair.",
	"PUAN: kazananın puanından 101 düşülür.":
		"SCORING: 101 is subtracted from the winner's score.",
	"CEZA: hiç açmayan 202 · elde kalan taş değeri · joker 25.":
		"PENALTY: never opened 202 · leftover tiles at value · joker 25.",
	"ELEME: 101 cezaya ulaşan elenir.":
		"ELIMINATION: reaching 101 penalty points knocks you out.",
	# Renk Okeyi
	"PER: yalnız SERİ — aynı renkte 3+ ardışık sayı. Sarma (12-13-1) geçerli.":
		"MELD: RUNS ONLY — 3+ consecutive numbers in one colour. The wrap (12-13-1) counts.",
	"KÜME GEÇERSİZ: 7-7-7 farklı renk bu varyantta per SAYILMAZ.":
		"SETS INVALID: 7-7-7 in different colours does NOT count as a meld here.",
	"BİTİŞ: 14 taşın tamamı serilere bölünmeli.":
		"GOING OUT: all 14 tiles must divide into runs.",
	# Sayı Okeyi
	"DAĞITIM: 106 taş, başlayan 13 diğerleri 12 taş alır.":
		"DEAL: 106 tiles; the starter takes 13, everyone else 12.",
	"PER: yalnız KÜME — aynı sayıdan 3 ya da 4 FARKLI renk.":
		"MELD: SETS ONLY — 3 or 4 DIFFERENT colours of the same number.",
	"SERİ GEÇERSİZ: 5-6-7 aynı renk bu varyantta per SAYILMAZ.":
		"RUNS INVALID: 5-6-7 in one colour does NOT count as a meld here.",
	"EL BOYU 12: 12 taş yalnız 3+3+3+3 ya da 4+4+4 olarak bölünebilir.":
		"HAND OF 12: twelve tiles can only split as 3+3+3+3 or 4+4+4.",
	# Dörtlü Okey
	"PER: en az DÖRT taş. Üçlü seri ve üçlü küme geçersizdir.":
		"MELD: at least FOUR tiles. Three-tile runs and three-tile sets are invalid.",
	"KÜME: dört taşlı küme sayının dört renginin tamamıdır.":
		"SET: a four-tile set is all four colours of a number.",
	"BİTİŞ: 12 taş 4+4+4 ya da 4+8 / 5+7 / 6+6 biçiminde bölünmeli.":
		"GOING OUT: the 12 tiles must split as 4+4+4 or 4+8 / 5+7 / 6+6.",
	# Jokersiz Okey
	"DAĞITIM: sahte okeyler desteden ÇIKARILIR — 104 taş. Başlayan 13, diğerleri 12 alır.":
		"DEAL: the false okeys are REMOVED from the set — 104 tiles. The starter takes 13, the others 12.",
	"JOKER: hiç yok. Gösterge okey türetmez.":
		"JOKERS: none at all. The indicator derives no okey.",
	"PER: seri ve küme geçerli, sarma serbest.":
		"MELD: runs and sets both count, wrapping allowed.",
	"BİTİŞ: 12 taş perlere bölünür ya da 6 birebir çift olur.":
		"GOING OUT: the 12 tiles split into melds, or form 6 exact pairs.",
	"PUAN: kazanan 1 el. Okey olmadığı için çarpan yoktur.":
		"SCORING: the winner takes 1 hand. With no okey there is no multiplier.",
	# Masa Okeyi
	"AÇILIŞ: yalnız 30 puan gerekir — herkes erken açılır, masa hızla büyür.":
		"OPENING: only 30 points are needed — everyone opens early and the table grows fast.",
	"SONRADAN AÇMA: açıldıktan sonra yeni perler tek tek serilir.":
		"LATER MELDS: once open, new melds are laid down one at a time.",
	"İŞLEME: kendi ve rakip perlerine taş eklenir; asıl oyun budur.":
		"LAYING OFF: you add tiles to your own and your opponents' melds; this is the real game here.",
	"BİTİŞ: açılmış olmak şart; elde taş kalmayınca ya da 14 taş perlenince biter.":
		"GOING OUT: you must have opened; the hand ends when your rack empties or all 14 tiles are melded.",
	"CEZA: hiç açmayan 60 · elde kalan taş değeri · joker 25. Kazanan -30.":
		"PENALTY: never opened 60 · leftover tiles at value · joker 25. The winner gets -30.",
	"MAÇ: 5 el sonunda en düşük puan kazanır.":
		"MATCH: after 5 hands, the lowest score wins.",
	# Kontrat Okeyi
	"SÖZLEŞME: her el farklıdır — 1. el 2 küme · 2. el 1 küme 1 seri · 3. el 2 seri ·":
		"CONTRACT: every hand differs — hand 1: 2 sets · hand 2: 1 set 1 run · hand 3: 2 runs ·",
	"  4. el 3 küme · 5. el 2 küme 1 seri · 6. el 1 küme 2 seri · 7. el 3 seri.":
		"  hand 4: 3 sets · hand 5: 2 sets 1 run · hand 6: 1 set 2 runs · hand 7: 3 runs.",
	"BİTİŞ: 14 taşın bölünüşü o elin sözleşmesini KARŞILAMALI; fazladan per serbest.":
		"GOING OUT: how the 14 tiles divide must MEET that hand's contract; extra melds are allowed.",
	"CEZA: elde kalan taş değeri; joker 25. Kazanan ceza almaz.":
		"PENALTY: leftover tiles at value; joker 25. The winner takes no penalty.",
	"MAÇ: 7 el (bir tam sözleşme turu) sonunda en düşük puan kazanır.":
		"MATCH: after 7 hands (one full contract round), the lowest score wins.",
	# Vuruş Okeyi
	"VURUŞ: perlere girmeyen taşların toplam değeri 7 veya altıysa el bitirilebilir.":
		"KNOCK: if the tiles outside your melds total 7 or less, you may end the hand.",
	"TAM VURUŞ: artık 0 ise (bütün el perlenmişse) puan iki katı yazılır.":
		"FULL KNOCK: with 0 deadwood (the whole hand melded), the score counts double.",
	"PUAN: vuran, rakiplerin artık toplamından kendi artığını düşerek yazar.":
		"SCORING: the knocker scores the opponents' total deadwood minus their own.",
	"JOKER: elde kalan joker 25 artık değeri sayılır — vuruşu pahalılaştırır.":
		"JOKER: a joker left in hand counts as 25 deadwood — it makes knocking expensive.",
	"MAÇ: 100 puana ilk ulaşan kazanır.":
		"MATCH: first to 100 points wins.",
	# 500 Okey
	"AÇILIŞ: baraj yok — geçerli her per hemen masaya serilebilir.":
		"OPENING: no threshold — any valid meld can go straight onto the table.",
	"SONRADAN AÇMA ve İŞLEME serbest; masaya taş koymak puandır.":
		"LATER MELDS and LAYING OFF are free; putting tiles on the table is what scores.",
	"PUAN: el bitince masandaki perlerin değeri sana YAZILIR, elde kalan taşlar DÜŞÜLÜR.":
		"SCORING: when the hand ends, your melds on the table are ADDED and the tiles left in hand SUBTRACTED.",
	"BİTİREN: 50 puan ek alır.":
		"GOING OUT: earns a 50-point bonus.",
	"JOKER: elde kalırsa 25 puan düşer.":
		"JOKER: left in hand, it costs 25 points.",
	"MAÇ: 500 puana ilk ulaşan kazanır.":
		"MATCH: first to 500 points wins.",
	# ── VARYANT ADLARI ────────────────────────────────────────────
	# `tr()`den geçiyorlardı ama karşılıkları YOKTU: on altı varyantın
	# adı beş dilde de Türkçe görünüyordu. Çeviri sondası bunu göremez —
	# yalnız masa sahnesini yakalıyor, varyant seçici menüde.
	"Klasik Okey": "Classic Okey",
	"101 Okey": "Okey 101",
	"Hızlı Okey": "Fast Okey",
	"Kör Okey": "Blind Okey",
	"Yedi Çift Okeyi": "Seven Pairs Okey",
	"51 Okey": "Okey 51",
	"151 Okey": "Okey 151",
	"Çift 101 Okey": "Double 101 Okey",
	"Renk Okeyi": "Colour Okey",
	"Sayı Okeyi": "Number Okey",
	"Dörtlü Okey": "Four-Tile Okey",
	"Jokersiz Okey": "Jokerless Okey",
	"Masa Okeyi": "Table Okey",
	"Kontrat Okeyi": "Contract Okey",
	"Vuruş Okeyi": "Knock Okey",
	"500 Okey": "Okey 500",
	"Bot %d oynuyor":
		"Bot %d is playing",
	"berabere":
		"draw",
	"Bot %d":
		"Bot %d",
	"otomatik":
		"automatic",
	"BOT %d":
		"BOT %d",
	"Acemi":
		"Novice",
	"Kolay":
		"Easy",
	"Normal":
		"Normal",
	"Zor":
		"Hard",
	"Uzman":
		"Expert",
	"Oynanan el":
		"Hands played",
	"En iyi puan":
		"Best score",
	"En uzun seri":
		"Longest streak",
	"%d dk":
		"%d min",
	"PUAN %d":
		"SCORE %d",
	"%s grubundan %d varyantta el kazan":
		"From the %s group, win a hand in %d variants",
	"KURALLAR":
		"RULES",
	"🔒 %d kural seti kilitli — %s":
		"🔒 %d rule sets locked — %s",
	"Ayrık":
		"High Contrast",
	"Bordo Kadife":
		"Burgundy Velvet",
	"Deniz":
		"Sea",
	"Erguvan":
		"Redbud",
	"Fıstık":
		"Pistachio",
	"Gece":
		"Night",
	"Gece Mavisi":
		"Night Blue",
	"Gece Moru":
		"Night Purple",
	"Gül Kurusu":
		"Dusty Rose",
	"Koyu Kiraz":
		"Dark Cherry",
	"Kum":
		"Sand",
	"Lacivert":
		"Navy",
	"Lavanta":
		"Lavender",
	"Leylak":
		"Lilac",
	"Mermer":
		"Marble",
	"Mürdüm":
		"Damson",
	"Nane":
		"Mint",
	"Neon":
		"Neon",
	"Safir":
		"Sapphire",
	"Sis":
		"Mist",
	"Sıcak Kâğıt":
		"Warm Paper",
	"Tarçın":
		"Cinnamon",
	"Yosun":
		"Moss",
	"Zeytin":
		"Olive",
	"Çam":
		"Pine",
	"Çay Bahçesi":
		"Tea Garden",
	"İri Rakam":
		"Big Numerals",
	"Şarap Gülü":
		"Wine Rose",
	"%d çift":
		"%d pairs",
	"BU OYUNDA ÇİFTTEN AÇILMAZ":
		"THIS GAME HAS NO PAIR OPENING",
	"SERİLECEK TAM PER YOK":
		"NO COMPLETE MELD TO LAY",
	"kapalı":
		"closed",
	"VERİLERİ SIFIRLA": "RESET DATA",
	"EMİN MİSİN? DOKUN": "SURE? TAP AGAIN",
	"SERİ KORUNDU: %d ★": "STREAK SAVED: %d ★",
	"DONDURMA KAZANDIN ★": "YOU EARNED A FREEZE ★",
	"%d GÜNLÜK SERİ! 🎉": "%d-DAY STREAK! 🎉",
	"HAFTALIK ÖDÜL: +%d": "WEEKLY REWARD: +%d",
	"HAFTANIN GÖREVİ TAMAM! ★": "WEEKLY MISSION DONE! ★",
},
"de": {
	# bot adları — data/content/botlar.json'dan gelir, ekranda masa
	# levhalarında ve skor tablosunda görünür
	"Kartal": "Adler",
	"Sabırlı Nedim": "Geduldiger Nedim",
	"Fırsatçı": "Opportunist",
	"Temkinli Ayla": "Vorsichtige Ayla",
	"Rüzgâr": "Windig",
	"Cimri Halit": "Geiziger Halit",
	"Cesur Deniz": "Mutiger Deniz",
	"Ölçülü Sema": "Besonnene Sema",
	"Kilit Nur": "Zugeknöpfte Nur",
	"Cömert Baki": "Grosszügiger Baki",
	"Hafızalı Efe": "Gedächtnis-Efe",
	"Dalgın Suat": "Zerstreuter Suat",
	"Toplayıcı": "Sammler",
	"Seçici Pınar": "Wählerische Pinar",
	"Açgözlü Kaan": "Gieriger Kaan",
	"Kanaatkâr": "Genügsam",
	"Şimşek": "Blitz",
	"Ağır Abi": "Langsamer Bruder",
	"Tetikte": "Wachsam",
	"Düşünen Melek": "Grüblerin Melek",
	"Usta Cem": "Meister Cem",
	"Çaylak Ozan": "Neuling Ozan",
	"Kurnaz Leyla": "Schlaue Leyla",
	"Sakin Rıza": "Ruhiger Riza",
	"ISTAKAN": "ABLAGE",
	"TAŞ ÇEK": "STEIN ZIEHEN",
	"SOLDAKİNİN ATTIĞI": "WURF DES LINKEN",
	"PER YAP": "SÄTZE BILDEN",
	"Bu taşın BİR ÜSTÜ o elin okeyidir. Okey her taşın yerine geçer.": "Der Stein EINS ÜBER diesem ist der Okey dieser Runde. Der Okey ersetzt jeden Stein.",
	"Taşların burada. Sürükleyerek dizebilir, DİZ düğmesiyle otomatik dizdirebilirsin.": "Hier liegen deine Steine. Zieh sie zum Sortieren oder nutze ORDNEN für die automatische Ordnung.",
	"Sıran gelince ortadaki desteye dokunarak taş çek.": "Wenn du dran bist, tippe auf den Stapel in der Mitte, um einen Stein zu ziehen.",
	"Yalnız SOLUNDAKİ oyuncunun attığı taşı alabilirsin. Altın çerçeveli olan odur.": "Du darfst nur den Stein nehmen, den der Spieler LINKS von dir abgeworfen hat — den mit dem goldenen Rahmen.",
	"Aynı renkten ardışık üç taş (5-6-7) ya da aynı sayıdan farklı renk üç taş (7-7-7). Hepsini perleyince bitirirsin.": "Drei aufeinanderfolgende Steine einer Farbe (5-6-7) oder drei gleiche Zahlen in verschiedenen Farben (7-7-7). Lege alle aus, um hinauszugehen.",
	"%d / %d  ·  devam için dokun": "%d / %d  ·  zum Fortfahren tippen",
	"DİL": "SPRACHE",
	"SENİN SIRAN": "DU BIST DRAN", "taş at": "Stein ablegen", "taş çek": "Stein ziehen",
	"EL BİTTİ": "RUNDE VORBEI", "EL BİTTİ — kazanan: %s": "RUNDE VORBEI — Sieger: %s",
	"Eli sen kazandın": "Du hast die Runde gewonnen", "Bot %d kazandı": "Bot %d hat gewonnen",
	"BERABERE": "UNENTSCHIEDEN", "SÜRE DOLDU — otomatik oynandı": "ZEIT ABGELAUFEN — automatisch gespielt",
	"Yığın bitti": "Stapel leer", "GÖSTERGE": "ANZEIGER", "SEN": "DU", "TOPLAM": "GESAMT",
	"ÖNCE İŞLENECEK TAŞI SEÇ": "WÄHLE ZUERST DEN STEIN ZUM ANLEGEN",
	"BU TAŞ MASADAKİ HİÇBİR PERE UYMUYOR": "DIESER STEIN PASST ZU KEINER AUSLAGE",
	"kırmızı": "rot", "sarı": "gelb", "mavi": "blau", "siyah": "schwarz",
	"DİZ": "ORDNEN", "İŞLE": "ANLEGEN", "GERİ AL": "ZURÜCK",
	"SERİ AÇ": "MIT REIHEN ÖFFNEN", "ÇİFT AÇ": "MIT PAAREN ÖFFNEN", "5 çift": "5 Paare",
	"ATLA ✕": "ÜBERSPRINGEN ✕", "KAPAT": "SCHLIESSEN", "DEVAM ET": "FORTSETZEN",
	"ÇETELE": "PUNKTE", "İSTATİSTİK": "STATISTIK", "SES: AÇIK": "TON: AN",
	"SES: KAPALI": "TON: AUS", "ANA MENÜ": "HAUPTMENÜ", "YENİ OYUN": "NEUES SPIEL",
	"KALDIĞIN YERDEN DEVAM": "DORT WEITERMACHEN, WO DU AUFGEHÖRT HAST",
	"DURAKLATILDI": "PAUSIERT", "KÜNYE & GİZLİLİK": "IMPRESSUM & DATENSCHUTZ",
	"MASA": "TISCH", "TAŞ": "STEINE", "OYUN": "SPIEL",
	# ── KADRO SATIRI (menü) ─────────────────────────────────────────────
	# `okey_masa` anahtarı yazılmadığı için 8 kadronun 7'si erişilemezdi;
	# seçici eklendi ve kadro ADLARI ekrana çıkmaya başladı. `masalar.json`
	# Türkçe duruyor — çeviri olmasa dört dilde Türkçe mekân adları görünür
	# (`tools/qa/i18n.py` bunu sızıntı sayar). Sekiz kadronun yedisi burada;
	# "Çay Bahçesi" masa temasıyla AYNI dize olduğu için bu sözlükte aşağıda
	# zaten çevrili — aynı anahtarı ikinci kez yazmak ayrıştırma hatasıdır.
	"KADRO": "AUFSTELLUNG",
	"TİTREŞİM": "VIBRATION",
	"AÇIK": "EIN",
	"KAPALI": "AUS",
	"Kahvehane": "Kaffeehaus",
	"Emekli Kulübü": "Rentnerclub",
	"Sahil Kıraathanesi": "Teehaus am Meer",
	"Kışlık Salon": "Wintersalon",
	"Vapur Salonu": "Fährsalon",
	"Mahalle Odası": "Nachbarschaftsstube",
	"Gece Masası": "Mitternachtstisch",
	"Klasik Yeşil": "Klassisches Grün", "Ceviz Ahşap": "Nussbaumholz",
	"Fildişi": "Elfenbein", "Kâğıt": "Papier", "Zümrüt": "Smaragd",
	"Kazanılan el": "Gewonnene Runden", "Masada geçen süre": "Zeit am Tisch",
	"Şu anki seri": "Aktuelle Serie", "SERİ": "SERIE",
	"Çiftten bitirme": "Mit Paaren beendet", "kapatmak için dokun": "zum Schließen tippen",
	"%d puana ulaşan elenir  ·  kapatmak için dokun":
		"wer %d Punkte erreicht, scheidet aus  ·  zum Schließen tippen",
	"AÇMAK İÇİN %d PUAN GEREK — elinde %d": "ÖFFNEN BRAUCHT %d PUNKTE — du hast %d",
	"ÇİFTTEN AÇMAK İÇİN %d ÇİFT GEREK — elinde %d":
		"ÖFFNEN MIT PAAREN BRAUCHT %d PAARE — du hast %d",
	"Sonraki taş skini «%s» — %d el sonra": "Nächstes Stein-Design «%s» — in %d Runden",
	"%s — %s   ·   yığın %d": "%s — %s   ·   Stapel %d",
	"🎁 GÜNLÜK BONUS  ·  %d gün üst üste  ·  +%d el":
		"🎁 TAGESBONUS  ·  Serie %d  ·  +%d Runden",
	"— GİZLİLİK —": "— DATENSCHUTZ —", "— MOTOR —": "— ENGINE —",
	"— SES —": "— AUDIO —", "— OYUN —": "— SPIEL —", "— YAZI TİPİ —": "— SCHRIFT —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.":
		"Dieses Spiel sammelt KEINE personenbezogenen Daten.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"Keine Internetverbindung; keine Analyse.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Spielstände bleiben auf dem Gerät und werden mit dem Spiel gelöscht.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Verantwortlicher: Umut Amal · Türkiye",
	"Kenney.nl — CC0 1.0 (atıf gerekmez)": "Kenney.nl — CC0 1.0 (keine Namensnennung nötig)",
	"Arayüz, jeton, çarpma ve ortam sesleri.":
		"Interface-, Chip-, Aufprall- und Umgebungsgeräusche.",
	"Tam lisans metinleri uygulamayla birlikte gelir:":
		"Die vollständigen Lizenztexte liegen der App bei:",
	"© Umuty — kural motoru, botlar ve görseller özgün.":
		"© Umuty — Regelwerk, Bots und Grafiken sind eigenständig.",
	# ── okey varyantları (16 kural seti + 4 öğrenme kademesi) ──
	"TEMEL": "GRUNDLAGEN",
	"SAYILI OKEY": "PUNKTE-OKEY",
	"PER KURALLARI": "KOMBINATIONSREGELN",
	"MASA USTALIĞI": "TISCHMEISTERSCHAFT",
	"14 taş · seri ve küme · 7 çiftle de biter": "14 Steine · Läufe und Sätze · 7 Paare gewinnen auch",
	"Masaya açmak için 101 puan · işleme serbest": "101 Punkte zum Auslegen · Anlegen erlaubt",
	"11 taşlık el · en kısa oyun": "11 Steine auf der Hand · kürzestes Spiel",
	"Okey taşı yok · yalnız sahte okeyler joker": "Kein Okey-Stein · nur falsche Joker sind wild",
	"Yalnız 7 birebir çiftle bitilir · per yolu kapalı": "Nur mit 7 exakten Paaren gewinnen · keine Kombinationen",
	"Açılış barajı 51 · 101'in yumuşak girişi": "Eröffnungsgrenze 51 · sanfter Einstieg in 101",
	"Açılış barajı 151 · uzun per avı": "Eröffnungsgrenze 151 · lange Jagd nach Kombinationen",
	"Yalnız çiftten açılır ve çiftten bitilir": "Nur mit Paaren eröffnen und beenden",
	"Yalnız SERİ geçerli · küme yok": "Nur Läufe · keine Sätze",
	"Yalnız KÜME geçerli · 12 taşla oynanır": "Nur Sätze · mit 12 Steinen gespielt",
	"Perler en az 4 taş · 12 taşlık el": "Kombinationen mit mindestens 4 Steinen · 12 Steine auf der Hand",
	"Joker yok · 104 taş · 6 çiftle de biter": "Keine Joker · 104 Steine · 6 Paare gewinnen auch",
	"30 puanla açılır · masa sürekli büyür": "Eröffnung mit 30 Punkten · der Tisch wächst ständig",
	"Her el ayrı sözleşme · 7 elde bir tur": "Jede Runde ein anderer Vertrag · 7 Runden pro Durchgang",
	"Artık 7 puanın altına inince VUR ve bitir": "Sinkt dein Rest unter 7, KLOPFE und beende die Runde",
	"Açtığın perin değeri sana yazılır · 500'e ilk ulaşan": "Ausgelegte Kombinationen zählen für dich · wer zuerst 500 hat, gewinnt",
	# ── VARYANT KURAL METİNLERİ ───────────────────────────────────
	# Sayısal eşikler (101 · 51 · 151 · 500 · 7 çift · taş sayıları)
	# ÇEVRİLMEDİ, olduğu gibi taşındı: kuralın sayısını değiştirmek
	# oyuncuya YANLIŞ kural öğretir.
	# Klasik Okey
	"DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.":
		"GEBEN: 106 Steine; der Startspieler nimmt 15, alle anderen 14.",
	"GÖSTERGE: açılan taşın bir üstü o elin OKEY'idir; sahte okeyler onun yerine geçer.":
		"INDIKATOR: der Stein eins über dem aufgedeckten ist der OKEY dieser Runde; falsche Joker vertreten ihn.",
	"PER: aynı renkte 3+ ardışık (12-13-1 sarması geçerli) ya da aynı sayıdan 3-4 farklı renk.":
		"KOMBINATION: 3+ aufeinanderfolgende in einer Farbe (der Übergang 12-13-1 zählt) oder 3-4 verschiedene Farben derselben Zahl.",
	"BİTİŞ: 14 taş perlere bölünürse ya da 7 birebir çift olursa, 15.'yi atarak bitirilir.":
		"BEENDEN: teilen sich die 14 Steine in Kombinationen oder bilden 7 exakte Paare, beendest du mit dem Abwurf des 15.",
	"PUAN: kazanan 1 el yazar; okeyi atarak bitirdiyse 2 el. 5 el kazanan maçı alır.":
		"PUNKTE: der Gewinner erhält 1 Runde; 2, wenn er mit dem Okey-Abwurf beendet hat. Wer 5 Runden gewinnt, gewinnt das Match.",
	"CEZA: yok — yığın biterse el berabere kapanır.":
		"STRAFE: keine — geht der Stapel aus, endet die Runde unentschieden.",
	# 101 Okey
	"AÇILIŞ: masaya serilen perlerin toplamı en az 101 olmalı; ya da en az 5 ÇİFT.":
		"ERÖFFNUNG: die ausgelegten Kombinationen müssen zusammen mindestens 101 ergeben; oder mindestens 5 PAARE.",
	"İŞLEME: açıldıktan sonra kendi ve rakip perlerine taş eklenir.":
		"ANLEGEN: nach der Eröffnung darfst du an eigene und gegnerische Kombinationen anlegen.",
	"BİTİŞ: açılmadan bitirilemez. Çiftten açan 8 çiftle biter.":
		"BEENDEN: ohne Eröffnung kein Ende. Wer mit Paaren eröffnet hat, beendet mit 8 Paaren.",
	"PUAN: kazananın puanından 101 DÜŞÜLÜR — amaç puanı düşük tutmaktır.":
		"PUNKTE: dem Gewinner werden 101 ABGEZOGEN — Ziel ist eine niedrige Punktzahl.",
	"CEZA: hiç açmayan 202 · elde kalan taş sayı değeri · joker 25 · çiftten açan iki kat.":
		"STRAFE: nie eröffnet 202 · übrige Steine zum Zahlenwert · Joker 25 · doppelt bei Paar-Eröffnung.",
	"ELEME: 101 cezaya ulaşan elenir; üç kişi elenince maç biter.":
		"AUSSCHEIDEN: bei 101 Strafpunkten scheidest du aus; das Match endet, wenn drei Spieler ausgeschieden sind.",
	# Hızlı Okey
	"DAĞITIM: 106 taş, başlayan 12 diğerleri 11 taş alır — yığın uzun sürer.":
		"GEBEN: 106 Steine; der Startspieler nimmt 12, alle anderen 11 — der Stapel hält länger.",
	"GÖSTERGE: klasikle aynı; okey ve sahte okeyler joker.":
		"INDIKATOR: wie im Klassiker; Okey und falsche Joker sind Joker.",
	"PER: aynı renkte 3+ ardışık ya da aynı sayıdan 3-4 farklı renk.":
		"KOMBINATION: 3+ aufeinanderfolgende in einer Farbe oder 3-4 verschiedene Farben derselben Zahl.",
	"BİTİŞ: 11 taş perlere bölünürse 12.'yi atarak bitirilir. Çift yolu YOK (11 tek sayıdır).":
		"BEENDEN: teilen sich die 11 Steine in Kombinationen, beendest du mit dem Abwurf des 12. KEIN Paarweg (11 ist ungerade).",
	"PUAN: kazanan 1 el, okeyle 2 el. 3 el kazanan maçı alır.":
		"PUNKTE: der Gewinner erhält 1 Runde, 2 mit dem Okey. Wer 3 Runden gewinnt, gewinnt das Match.",
	"CEZA: yok.":
		"STRAFE: keine.",
	# Kör Okey
	"GÖSTERGE: açılır ama OKEY TÜRETMEZ — gösterge yalnız bir taştır.":
		"INDIKATOR: wird aufgedeckt, ERZEUGT ABER KEINEN OKEY — hier ist der Indikator nur ein Stein.",
	"JOKER: yalnız iki sahte okey (yıldızlı taş). Elde 106'da 2 joker kalır.":
		"JOKER: nur die zwei falschen Okeys (Steine mit Stern). Von 106 Steinen bleiben 2 Joker.",
	"PER: klasikle aynı; seri ve küme geçerli, sarma serbest.":
		"KOMBINATION: wie im Klassiker; Läufe und Sätze zählen, Übergang erlaubt.",
	"BİTİŞ: 14 taş perlere bölünür ya da 7 çift olur.":
		"BEENDEN: die 14 Steine teilen sich in Kombinationen oder bilden 7 Paare.",
	"PUAN: kazanan 1 el. Okey olmadığı için okey çarpanı yoktur.":
		"PUNKTE: der Gewinner erhält 1 Runde. Ohne Okey gibt es keinen Okey-Multiplikator.",
	# Yedi Çift Okeyi
	"PER: masaya per SERİLMEZ; seri ve küme bu varyantta bitirmez.":
		"KOMBINATION: es wird NICHTS ausgelegt; Läufe und Sätze beenden hier die Runde nicht.",
	"BİTİŞ: elde 7 birebir aynı taş çifti olmalı (aynı renk aynı sayı).":
		"BEENDEN: deine Hand muss 7 exakte Paare enthalten (gleiche Farbe, gleiche Zahl).",
	"JOKER: okey ve sahte okey tek kalan taşı çifte tamamlar; iki joker bir çift sayılır.":
		"JOKER: Okey und falscher Okey ergänzen einen einzelnen Stein zum Paar; zwei Joker gelten als ein Paar.",
	# 51 Okey
	"AÇILIŞ: perlerin toplamı en az 51 · ya da en az 4 ÇİFT.":
		"ERÖFFNUNG: Kombinationen von mindestens 51 · oder mindestens 4 PAARE.",
	"İŞLEME: açıldıktan sonra masadaki perlere taş eklenir.":
		"ANLEGEN: nach der Eröffnung darfst du an die Kombinationen auf dem Tisch anlegen.",
	"BİTİŞ: açılmadan bitirilemez. Çiftten açan 7 çiftle biter.":
		"BEENDEN: ohne Eröffnung kein Ende. Wer mit Paaren eröffnet hat, beendet mit 7 Paaren.",
	"PUAN: kazananın puanından 51 düşülür.":
		"PUNKTE: dem Gewinner werden 51 abgezogen.",
	"CEZA: hiç açmayan 101 · elde kalan taş değeri · joker 20 · çiftten açan iki kat.":
		"STRAFE: nie eröffnet 101 · übrige Steine zum Wert · Joker 20 · doppelt bei Paar-Eröffnung.",
	"ELEME: 151 cezaya ulaşan elenir.":
		"AUSSCHEIDEN: bei 151 Strafpunkten scheidest du aus.",
	# 151 Okey
	"AÇILIŞ: perlerin toplamı en az 151 · ya da en az 6 ÇİFT.":
		"ERÖFFNUNG: Kombinationen von mindestens 151 · oder mindestens 6 PAARE.",
	"SONRADAN AÇMA: baraj geçildikten sonra yeni perler tek tek serilebilir.":
		"SPÄTER AUSLEGEN: ist die Schwelle überschritten, dürfen neue Kombinationen einzeln ausgelegt werden.",
	"İŞLEME: masadaki perlere taş eklenir.":
		"ANLEGEN: an die Kombinationen auf dem Tisch darf angelegt werden.",
	"PUAN: kazananın puanından 151 düşülür.":
		"PUNKTE: dem Gewinner werden 151 abgezogen.",
	"CEZA: hiç açmayan 302 · joker 30 · çiftten açan iki kat.":
		"STRAFE: nie eröffnet 302 · Joker 30 · doppelt bei Paar-Eröffnung.",
	# Çift 101 Okey
	"AÇILIŞ: SERİ YOLU KAPALI — yalnız 5 ÇİFT masaya serilerek açılır.":
		"ERÖFFNUNG: DER LAUF-WEG IST GESPERRT — eröffnet wird nur mit 5 ausgelegten PAAREN.",
	"BİTİŞ: açılan oyuncu 8 çifte ulaşınca biter; perlerle bitiş yoktur.":
		"BEENDEN: ein eröffneter Spieler beendet bei 8 Paaren; ein Ende über Kombinationen gibt es nicht.",
	"JOKER: tek kalan taşı çifte tamamlar.":
		"JOKER: ergänzt einen einzelnen Stein zum Paar.",
	"PUAN: kazananın puanından 101 düşülür.":
		"PUNKTE: dem Gewinner werden 101 abgezogen.",
	"CEZA: hiç açmayan 202 · elde kalan taş değeri · joker 25.":
		"STRAFE: nie eröffnet 202 · übrige Steine zum Wert · Joker 25.",
	"ELEME: 101 cezaya ulaşan elenir.":
		"AUSSCHEIDEN: bei 101 Strafpunkten scheidest du aus.",
	# Renk Okeyi
	"PER: yalnız SERİ — aynı renkte 3+ ardışık sayı. Sarma (12-13-1) geçerli.":
		"KOMBINATION: NUR LÄUFE — 3+ aufeinanderfolgende Zahlen in einer Farbe. Der Übergang (12-13-1) zählt.",
	"KÜME GEÇERSİZ: 7-7-7 farklı renk bu varyantta per SAYILMAZ.":
		"SÄTZE UNGÜLTIG: 7-7-7 in verschiedenen Farben gilt hier NICHT als Kombination.",
	"BİTİŞ: 14 taşın tamamı serilere bölünmeli.":
		"BEENDEN: alle 14 Steine müssen sich in Läufe teilen.",
	# Sayı Okeyi
	"DAĞITIM: 106 taş, başlayan 13 diğerleri 12 taş alır.":
		"GEBEN: 106 Steine; der Startspieler nimmt 13, alle anderen 12.",
	"PER: yalnız KÜME — aynı sayıdan 3 ya da 4 FARKLI renk.":
		"KOMBINATION: NUR SÄTZE — 3 oder 4 VERSCHIEDENE Farben derselben Zahl.",
	"SERİ GEÇERSİZ: 5-6-7 aynı renk bu varyantta per SAYILMAZ.":
		"LÄUFE UNGÜLTIG: 5-6-7 in einer Farbe gilt hier NICHT als Kombination.",
	"EL BOYU 12: 12 taş yalnız 3+3+3+3 ya da 4+4+4 olarak bölünebilir.":
		"HAND MIT 12: zwölf Steine lassen sich nur als 3+3+3+3 oder 4+4+4 teilen.",
	# Dörtlü Okey
	"PER: en az DÖRT taş. Üçlü seri ve üçlü küme geçersizdir.":
		"KOMBINATION: mindestens VIER Steine. Dreier-Läufe und Dreier-Sätze sind ungültig.",
	"KÜME: dört taşlı küme sayının dört renginin tamamıdır.":
		"SATZ: ein Vierer-Satz sind alle vier Farben einer Zahl.",
	"BİTİŞ: 12 taş 4+4+4 ya da 4+8 / 5+7 / 6+6 biçiminde bölünmeli.":
		"BEENDEN: die 12 Steine müssen sich als 4+4+4 oder 4+8 / 5+7 / 6+6 teilen.",
	# Jokersiz Okey
	"DAĞITIM: sahte okeyler desteden ÇIKARILIR — 104 taş. Başlayan 13, diğerleri 12 alır.":
		"GEBEN: die falschen Okeys werden ENTFERNT — 104 Steine. Der Startspieler nimmt 13, die anderen 12.",
	"JOKER: hiç yok. Gösterge okey türetmez.":
		"JOKER: gar keine. Der Indikator erzeugt keinen Okey.",
	"PER: seri ve küme geçerli, sarma serbest.":
		"KOMBINATION: Läufe und Sätze zählen, Übergang erlaubt.",
	"BİTİŞ: 12 taş perlere bölünür ya da 6 birebir çift olur.":
		"BEENDEN: die 12 Steine teilen sich in Kombinationen oder bilden 6 exakte Paare.",
	"PUAN: kazanan 1 el. Okey olmadığı için çarpan yoktur.":
		"PUNKTE: der Gewinner erhält 1 Runde. Ohne Okey gibt es keinen Multiplikator.",
	# Masa Okeyi
	"AÇILIŞ: yalnız 30 puan gerekir — herkes erken açılır, masa hızla büyür.":
		"ERÖFFNUNG: nur 30 Punkte nötig — alle eröffnen früh, der Tisch wächst schnell.",
	"SONRADAN AÇMA: açıldıktan sonra yeni perler tek tek serilir.":
		"SPÄTER AUSLEGEN: nach der Eröffnung werden neue Kombinationen einzeln ausgelegt.",
	"İŞLEME: kendi ve rakip perlerine taş eklenir; asıl oyun budur.":
		"ANLEGEN: du legst an eigene und gegnerische Kombinationen an; das ist hier das eigentliche Spiel.",
	"BİTİŞ: açılmış olmak şart; elde taş kalmayınca ya da 14 taş perlenince biter.":
		"BEENDEN: du musst eröffnet haben; die Runde endet, wenn deine Hand leer ist oder alle 14 Steine kombiniert sind.",
	"CEZA: hiç açmayan 60 · elde kalan taş değeri · joker 25. Kazanan -30.":
		"STRAFE: nie eröffnet 60 · übrige Steine zum Wert · Joker 25. Der Gewinner erhält -30.",
	"MAÇ: 5 el sonunda en düşük puan kazanır.":
		"MATCH: nach 5 Runden gewinnt die niedrigste Punktzahl.",
	# Kontrat Okeyi
	"SÖZLEŞME: her el farklıdır — 1. el 2 küme · 2. el 1 küme 1 seri · 3. el 2 seri ·":
		"VERTRAG: jede Runde ist anders — Runde 1: 2 Sätze · Runde 2: 1 Satz 1 Lauf · Runde 3: 2 Läufe ·",
	"  4. el 3 küme · 5. el 2 küme 1 seri · 6. el 1 küme 2 seri · 7. el 3 seri.":
		"  Runde 4: 3 Sätze · Runde 5: 2 Sätze 1 Lauf · Runde 6: 1 Satz 2 Läufe · Runde 7: 3 Läufe.",
	"BİTİŞ: 14 taşın bölünüşü o elin sözleşmesini KARŞILAMALI; fazladan per serbest.":
		"BEENDEN: die Aufteilung der 14 Steine muss den Vertrag der Runde ERFÜLLEN; zusätzliche Kombinationen sind erlaubt.",
	"CEZA: elde kalan taş değeri; joker 25. Kazanan ceza almaz.":
		"STRAFE: übrige Steine zum Wert; Joker 25. Der Gewinner erhält keine Strafe.",
	"MAÇ: 7 el (bir tam sözleşme turu) sonunda en düşük puan kazanır.":
		"MATCH: nach 7 Runden (eine volle Vertragsrunde) gewinnt die niedrigste Punktzahl.",
	# Vuruş Okeyi
	"VURUŞ: perlere girmeyen taşların toplam değeri 7 veya altıysa el bitirilebilir.":
		"KLOPFEN: liegt der Wert der Steine außerhalb deiner Kombinationen bei 7 oder darunter, darfst du die Runde beenden.",
	"TAM VURUŞ: artık 0 ise (bütün el perlenmişse) puan iki katı yazılır.":
		"VOLLER KLOPFER: bei 0 Restwert (die ganze Hand kombiniert) zählt die Punktzahl doppelt.",
	"PUAN: vuran, rakiplerin artık toplamından kendi artığını düşerek yazar.":
		"PUNKTE: der Klopfer schreibt den Restwert der Gegner abzüglich des eigenen an.",
	"JOKER: elde kalan joker 25 artık değeri sayılır — vuruşu pahalılaştırır.":
		"JOKER: ein in der Hand verbliebener Joker zählt 25 Restwert — das macht das Klopfen teuer.",
	"MAÇ: 100 puana ilk ulaşan kazanır.":
		"MATCH: wer zuerst 100 Punkte erreicht, gewinnt.",
	# 500 Okey
	"AÇILIŞ: baraj yok — geçerli her per hemen masaya serilebilir.":
		"ERÖFFNUNG: keine Schwelle — jede gültige Kombination darf sofort ausgelegt werden.",
	"SONRADAN AÇMA ve İŞLEME serbest; masaya taş koymak puandır.":
		"SPÄTER AUSLEGEN und ANLEGEN sind frei; Steine auf den Tisch zu legen bringt die Punkte.",
	"PUAN: el bitince masandaki perlerin değeri sana YAZILIR, elde kalan taşlar DÜŞÜLÜR.":
		"PUNKTE: am Rundenende werden deine ausgelegten Kombinationen ADDIERT und die Handsteine ABGEZOGEN.",
	"BİTİREN: 50 puan ek alır.":
		"BEENDEN: bringt 50 Bonuspunkte.",
	"JOKER: elde kalırsa 25 puan düşer.":
		"JOKER: bleibt er in der Hand, kostet er 25 Punkte.",
	"MAÇ: 500 puana ilk ulaşan kazanır.":
		"MATCH: wer zuerst 500 Punkte erreicht, gewinnt.",
	# ── VARYANT ADLARI ────────────────────────────────────────────
	# `tr()`den geçiyorlardı ama karşılıkları YOKTU: on altı varyantın
	# adı beş dilde de Türkçe görünüyordu. Çeviri sondası bunu göremez —
	# yalnız masa sahnesini yakalıyor, varyant seçici menüde.
	"Klasik Okey": "Klassisches Okey",
	"101 Okey": "Okey 101",
	"Hızlı Okey": "Schnelles Okey",
	"Kör Okey": "Blindes Okey",
	"Yedi Çift Okeyi": "Sieben-Paare-Okey",
	"51 Okey": "Okey 51",
	"151 Okey": "Okey 151",
	"Çift 101 Okey": "Doppel-101-Okey",
	"Renk Okeyi": "Farben-Okey",
	"Sayı Okeyi": "Zahlen-Okey",
	"Dörtlü Okey": "Vierer-Okey",
	"Jokersiz Okey": "Okey ohne Joker",
	"Masa Okeyi": "Tisch-Okey",
	"Kontrat Okeyi": "Kontrakt-Okey",
	"Vuruş Okeyi": "Klopf-Okey",
	"500 Okey": "Okey 500",
	"Bot %d oynuyor":
		"Bot %d ist am Zug",
	"berabere":
		"unentschieden",
	"Bot %d":
		"Bot %d",
	"otomatik":
		"automatisch",
	"BOT %d":
		"BOT %d",
	"Acemi":
		"Anfänger",
	"Kolay":
		"Leicht",
	"Normal":
		"Normal",
	"Zor":
		"Schwer",
	"Uzman":
		"Experte",
	"Oynanan el":
		"Gespielte Runden",
	"En iyi puan":
		"Beste Punktzahl",
	"En uzun seri":
		"Längste Serie",
	"%d dk":
		"%d Min",
	"PUAN %d":
		"PUNKTE %d",
	"%s grubundan %d varyantta el kazan":
		"Gewinne in der Gruppe %s eine Runde in %d Varianten",
	"KURALLAR":
		"REGELN",
	"🔒 %d kural seti kilitli — %s":
		"🔒 %d Regelsätze gesperrt — %s",
	"Ayrık":
		"Hoher Kontrast",
	"Bordo Kadife":
		"Burgunder Samt",
	"Deniz":
		"Meer",
	"Erguvan":
		"Judasbaum",
	"Fıstık":
		"Pistazie",
	"Gece":
		"Nacht",
	"Gece Mavisi":
		"Nachtblau",
	"Gece Moru":
		"Nachtviolett",
	"Gül Kurusu":
		"Altrosa",
	"Koyu Kiraz":
		"Dunkle Kirsche",
	"Kum":
		"Sand",
	"Lacivert":
		"Marineblau",
	"Lavanta":
		"Lavendel",
	"Leylak":
		"Flieder",
	"Mermer":
		"Marmor",
	"Mürdüm":
		"Damaszener",
	"Nane":
		"Minze",
	"Neon":
		"Neon",
	"Safir":
		"Saphir",
	"Sis":
		"Nebel",
	"Sıcak Kâğıt":
		"Warmes Papier",
	"Tarçın":
		"Zimt",
	"Yosun":
		"Moos",
	"Zeytin":
		"Olive",
	"Çam":
		"Kiefer",
	"Çay Bahçesi":
		"Teegarten",
	"İri Rakam":
		"Große Ziffern",
	"Şarap Gülü":
		"Weinrose",
	"%d çift":
		"%d Paare",
	"BU OYUNDA ÇİFTTEN AÇILMAZ":
		"IN DIESEM SPIEL KEIN PAAR-ÖFFNEN",
	"SERİLECEK TAM PER YOK":
		"KEIN VOLLSTÄNDIGES MELD",
	"kapalı":
		"zu",
	"VERİLERİ SIFIRLA": "DATEN LÖSCHEN",
	"EMİN MİSİN? DOKUN": "SICHER? NOCHMAL",
	"SERİ KORUNDU: %d ★": "SERIE GERETTET: %d ★",
	"DONDURMA KAZANDIN ★": "EINFRIEREN ERHALTEN ★",
	"%d GÜNLÜK SERİ! 🎉": "%d TAGE SERIE! 🎉",
	"HAFTALIK ÖDÜL: +%d": "WOCHENBELOHNUNG: +%d",
	"HAFTANIN GÖREVİ TAMAM! ★": "WOCHENAUFGABE GESCHAFFT! ★",
},
"es": {
	# bot adları — data/content/botlar.json'dan gelir, ekranda masa
	# levhalarında ve skor tablosunda görünür
	"Kartal": "Águila",
	"Sabırlı Nedim": "Nedim el Paciente",
	"Fırsatçı": "Oportunista",
	"Temkinli Ayla": "Ayla la Cauta",
	"Rüzgâr": "Viento",
	"Cimri Halit": "Halit el Tacaño",
	"Cesur Deniz": "Deniz el Audaz",
	"Ölçülü Sema": "Sema la Medida",
	"Kilit Nur": "Nur la Cerrada",
	"Cömert Baki": "Baki el Generoso",
	"Hafızalı Efe": "Efe el Memorioso",
	"Dalgın Suat": "Suat el Distraído",
	"Toplayıcı": "Coleccionista",
	"Seçici Pınar": "Pinar la Selectiva",
	"Açgözlü Kaan": "Kaan el Ávido",
	"Kanaatkâr": "Conformista",
	"Şimşek": "Relámpago",
	"Ağır Abi": "El Lento",
	"Tetikte": "Alerta",
	"Düşünen Melek": "Melek la Pensativa",
	"Usta Cem": "Maestro Cem",
	"Çaylak Ozan": "Ozan el Novato",
	"Kurnaz Leyla": "Leyla la Astuta",
	"Sakin Rıza": "Riza el Tranquilo",
	"ISTAKAN": "ATRIL",
	"TAŞ ÇEK": "ROBA UNA FICHA",
	"SOLDAKİNİN ATTIĞI": "DESCARTE DE LA IZQUIERDA",
	"PER YAP": "FORMA GRUPOS",
	"Bu taşın BİR ÜSTÜ o elin okeyidir. Okey her taşın yerine geçer.": "La ficha UNA POR ENCIMA de esta es el okey de la mano. El okey sustituye a cualquier ficha.",
	"Taşların burada. Sürükleyerek dizebilir, DİZ düğmesiyle otomatik dizdirebilirsin.": "Aquí están tus fichas. Arrástralas para ordenarlas o usa ORDENAR para hacerlo automáticamente.",
	"Sıran gelince ortadaki desteye dokunarak taş çek.": "Cuando sea tu turno, toca el mazo del centro para robar una ficha.",
	"Yalnız SOLUNDAKİ oyuncunun attığı taşı alabilirsin. Altın çerçeveli olan odur.": "Solo puedes tomar la ficha que descartó el jugador a tu IZQUIERDA: la del marco dorado.",
	"Aynı renkten ardışık üç taş (5-6-7) ya da aynı sayıdan farklı renk üç taş (7-7-7). Hepsini perleyince bitirirsin.": "Tres fichas consecutivas del mismo color (5-6-7) o tres del mismo número en colores distintos (7-7-7). Fórmalas todas para cerrar.",
	"%d / %d  ·  devam için dokun": "%d / %d  ·  toca para continuar",
	"DİL": "IDIOMA",
	"SENİN SIRAN": "TU TURNO", "taş at": "descarta una ficha", "taş çek": "roba una ficha",
	"EL BİTTİ": "MANO TERMINADA", "EL BİTTİ — kazanan: %s": "MANO TERMINADA — ganador: %s",
	"Eli sen kazandın": "Ganaste la mano", "Bot %d kazandı": "El bot %d ganó",
	"BERABERE": "EMPATE", "SÜRE DOLDU — otomatik oynandı": "TIEMPO AGOTADO — jugado automáticamente",
	"Yığın bitti": "Mazo agotado", "GÖSTERGE": "INDICADOR", "SEN": "TÚ", "TOPLAM": "TOTAL",
	"ÖNCE İŞLENECEK TAŞI SEÇ": "PRIMERO ELIGE LA FICHA A COLOCAR",
	"BU TAŞ MASADAKİ HİÇBİR PERE UYMUYOR": "ESTA FICHA NO ENCAJA EN NINGÚN GRUPO",
	"kırmızı": "rojo", "sarı": "amarillo", "mavi": "azul", "siyah": "negro",
	"DİZ": "ORDENAR", "İŞLE": "COLOCAR", "GERİ AL": "DESHACER",
	"SERİ AÇ": "ABRIR CON ESCALERAS", "ÇİFT AÇ": "ABRIR CON PAREJAS", "5 çift": "5 parejas",
	"ATLA ✕": "SALTAR ✕", "KAPAT": "CERRAR", "DEVAM ET": "CONTINUAR",
	"ÇETELE": "PUNTOS", "İSTATİSTİK": "ESTADÍSTICAS", "SES: AÇIK": "SONIDO: SÍ",
	"SES: KAPALI": "SONIDO: NO", "ANA MENÜ": "MENÚ PRINCIPAL", "YENİ OYUN": "NUEVA PARTIDA",
	"KALDIĞIN YERDEN DEVAM": "CONTINUAR DONDE LO DEJASTE",
	"DURAKLATILDI": "EN PAUSA", "KÜNYE & GİZLİLİK": "CRÉDITOS Y PRIVACIDAD",
	"MASA": "MESA", "TAŞ": "FICHAS", "OYUN": "JUEGO",
	# ── KADRO SATIRI (menü) ─────────────────────────────────────────────
	# `okey_masa` anahtarı yazılmadığı için 8 kadronun 7'si erişilemezdi;
	# seçici eklendi ve kadro ADLARI ekrana çıkmaya başladı. `masalar.json`
	# Türkçe duruyor — çeviri olmasa dört dilde Türkçe mekân adları görünür
	# (`tools/qa/i18n.py` bunu sızıntı sayar). Sekiz kadronun yedisi burada;
	# "Çay Bahçesi" masa temasıyla AYNI dize olduğu için bu sözlükte aşağıda
	# zaten çevrili — aynı anahtarı ikinci kez yazmak ayrıştırma hatasıdır.
	"KADRO": "ALINEACIÓN",
	"TİTREŞİM": "VIBRACIÓN",
	"AÇIK": "ACTIVADA",
	"KAPALI": "DESACTIVADA",
	"Kahvehane": "Casa de Café",
	"Emekli Kulübü": "Club de Jubilados",
	"Sahil Kıraathanesi": "Salón de Té Costero",
	"Kışlık Salon": "Salón de Invierno",
	"Vapur Salonu": "Salón del Vapor",
	"Mahalle Odası": "Sala del Barrio",
	"Gece Masası": "Mesa de Medianoche",
	"Klasik Yeşil": "Verde Clásico", "Ceviz Ahşap": "Madera de Nogal",
	"Fildişi": "Marfil", "Kâğıt": "Papel", "Zümrüt": "Esmeralda",
	"Kazanılan el": "Manos ganadas", "Masada geçen süre": "Tiempo en la mesa",
	"Şu anki seri": "Racha actual", "SERİ": "RACHA",
	"Çiftten bitirme": "Cierre con parejas", "kapatmak için dokun": "toca para cerrar",
	"%d puana ulaşan elenir  ·  kapatmak için dokun":
		"quien llegue a %d puntos queda eliminado  ·  toca para cerrar",
	"AÇMAK İÇİN %d PUAN GEREK — elinde %d": "ABRIR REQUIERE %d PUNTOS — tienes %d",
	"ÇİFTTEN AÇMAK İÇİN %d ÇİFT GEREK — elinde %d":
		"ABRIR CON PAREJAS REQUIERE %d PAREJAS — tienes %d",
	"Sonraki taş skini «%s» — %d el sonra": "Próximo diseño de ficha «%s» — en %d manos",
	"%s — %s   ·   yığın %d": "%s — %s   ·   mazo %d",
	"🎁 GÜNLÜK BONUS  ·  %d gün üst üste  ·  +%d el":
		"🎁 BONO DIARIO  ·  racha de %d  ·  +%d manos",
	"— GİZLİLİK —": "— PRIVACIDAD —", "— MOTOR —": "— MOTOR —",
	"— SES —": "— AUDIO —", "— OYUN —": "— JUEGO —", "— YAZI TİPİ —": "— TIPOGRAFÍA —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "Este juego NO recopila datos personales.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"No se usa conexión a internet; sin analíticas.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Tus partidas quedan en el dispositivo y se borran con el juego.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Responsable: Umut Amal · Türkiye",
	"Kenney.nl — CC0 1.0 (atıf gerekmez)": "Kenney.nl — CC0 1.0 (no requiere atribución)",
	"Arayüz, jeton, çarpma ve ortam sesleri.":
		"Sonidos de interfaz, fichas, impactos y ambiente.",
	"Tam lisans metinleri uygulamayla birlikte gelir:":
		"Los textos completos de licencia se incluyen con la app:",
	"© Umuty — kural motoru, botlar ve görseller özgün.":
		"© Umuty — motor de reglas, bots y gráficos son originales.",
	# ── okey varyantları (16 kural seti + 4 öğrenme kademesi) ──
	"TEMEL": "BÁSICOS",
	"SAYILI OKEY": "OKEY DE PUNTOS",
	"PER KURALLARI": "REGLAS DE COMBINACIÓN",
	"MASA USTALIĞI": "MAESTRÍA DE MESA",
	"14 taş · seri ve küme · 7 çiftle de biter": "14 fichas · escaleras y grupos · 7 parejas también gana",
	"Masaya açmak için 101 puan · işleme serbest": "101 puntos para abrir · permitido añadir",
	"11 taşlık el · en kısa oyun": "mano de 11 fichas · la partida más corta",
	"Okey taşı yok · yalnız sahte okeyler joker": "Sin ficha okey · solo los comodines falsos son wild",
	"Yalnız 7 birebir çiftle bitilir · per yolu kapalı": "Solo se gana con 7 parejas exactas · sin combinaciones",
	"Açılış barajı 51 · 101'in yumuşak girişi": "Umbral de apertura 51 · entrada suave al 101",
	"Açılış barajı 151 · uzun per avı": "Umbral de apertura 151 · larga caza de combinaciones",
	"Yalnız çiftten açılır ve çiftten bitilir": "Abrir y terminar solo con parejas",
	"Yalnız SERİ geçerli · küme yok": "Solo escaleras · sin grupos",
	"Yalnız KÜME geçerli · 12 taşla oynanır": "Solo grupos · se juega con 12 fichas",
	"Perler en az 4 taş · 12 taşlık el": "Las combinaciones requieren 4 fichas · mano de 12",
	"Joker yok · 104 taş · 6 çiftle de biter": "Sin comodines · 104 fichas · 6 parejas también gana",
	"30 puanla açılır · masa sürekli büyür": "Se abre con 30 puntos · la mesa crece sin parar",
	"Her el ayrı sözleşme · 7 elde bir tur": "Un contrato distinto por mano · una vuelta son 7 manos",
	"Artık 7 puanın altına inince VUR ve bitir": "Cuando tu resto baje de 7, GOLPEA y termina",
	"Açtığın perin değeri sana yazılır · 500'e ilk ulaşan": "Las combinaciones que bajas te puntúan · gana quien llegue antes a 500",
	# ── VARYANT KURAL METİNLERİ ───────────────────────────────────
	# Sayısal eşikler (101 · 51 · 151 · 500 · 7 çift · taş sayıları)
	# ÇEVRİLMEDİ, olduğu gibi taşındı: kuralın sayısını değiştirmek
	# oyuncuya YANLIŞ kural öğretir.
	# Klasik Okey
	"DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.":
		"REPARTO: 106 fichas; quien empieza toma 15, los demás 14.",
	"GÖSTERGE: açılan taşın bir üstü o elin OKEY'idir; sahte okeyler onun yerine geçer.":
		"INDICADOR: la ficha una por encima de la descubierta es el OKEY de esa mano; los comodines falsos la sustituyen.",
	"PER: aynı renkte 3+ ardışık (12-13-1 sarması geçerli) ya da aynı sayıdan 3-4 farklı renk.":
		"COMBINACIÓN: 3+ consecutivas del mismo color (la vuelta 12-13-1 vale) o 3-4 colores distintos del mismo número.",
	"BİTİŞ: 14 taş perlere bölünürse ya da 7 birebir çift olursa, 15.'yi atarak bitirilir.":
		"CIERRE: si las 14 fichas se dividen en combinaciones o forman 7 parejas exactas, terminas descartando la 15.ª.",
	"PUAN: kazanan 1 el yazar; okeyi atarak bitirdiyse 2 el. 5 el kazanan maçı alır.":
		"PUNTOS: el ganador anota 1 mano; 2 si terminó descartando el okey. Quien gane 5 manos gana la partida.",
	"CEZA: yok — yığın biterse el berabere kapanır.":
		"PENALIZACIÓN: ninguna — si se acaba la pila, la mano queda en empate.",
	# 101 Okey
	"AÇILIŞ: masaya serilen perlerin toplamı en az 101 olmalı; ya da en az 5 ÇİFT.":
		"APERTURA: las combinaciones que bajes deben sumar al menos 101; o al menos 5 PAREJAS.",
	"İŞLEME: açıldıktan sonra kendi ve rakip perlerine taş eklenir.":
		"AÑADIR: una vez abierto, puedes añadir fichas a tus combinaciones y a las de los rivales.",
	"BİTİŞ: açılmadan bitirilemez. Çiftten açan 8 çiftle biter.":
		"CIERRE: no puedes terminar sin abrir. Quien abrió con parejas termina con 8 parejas.",
	"PUAN: kazananın puanından 101 DÜŞÜLÜR — amaç puanı düşük tutmaktır.":
		"PUNTOS: al ganador se le RESTAN 101 — el objetivo es tener pocos puntos.",
	"CEZA: hiç açmayan 202 · elde kalan taş sayı değeri · joker 25 · çiftten açan iki kat.":
		"PENALIZACIÓN: no abrir 202 · fichas restantes a su valor · comodín 25 · el doble si abriste con parejas.",
	"ELEME: 101 cezaya ulaşan elenir; üç kişi elenince maç biter.":
		"ELIMINACIÓN: al llegar a 101 puntos de penalización quedas eliminado; la partida acaba con tres eliminados.",
	# Hızlı Okey
	"DAĞITIM: 106 taş, başlayan 12 diğerleri 11 taş alır — yığın uzun sürer.":
		"REPARTO: 106 fichas; quien empieza toma 12, los demás 11 — la pila dura más.",
	"GÖSTERGE: klasikle aynı; okey ve sahte okeyler joker.":
		"INDICADOR: igual que en el clásico; el okey y los comodines falsos son wild.",
	"PER: aynı renkte 3+ ardışık ya da aynı sayıdan 3-4 farklı renk.":
		"COMBINACIÓN: 3+ consecutivas del mismo color, o 3-4 colores distintos del mismo número.",
	"BİTİŞ: 11 taş perlere bölünürse 12.'yi atarak bitirilir. Çift yolu YOK (11 tek sayıdır).":
		"CIERRE: si las 11 fichas se dividen en combinaciones terminas descartando la 12.ª. SIN vía de parejas (11 es impar).",
	"PUAN: kazanan 1 el, okeyle 2 el. 3 el kazanan maçı alır.":
		"PUNTOS: el ganador anota 1 mano, 2 con el okey. Quien gane 3 manos gana la partida.",
	"CEZA: yok.":
		"PENALIZACIÓN: ninguna.",
	# Kör Okey
	"GÖSTERGE: açılır ama OKEY TÜRETMEZ — gösterge yalnız bir taştır.":
		"INDICADOR: se descubre pero NO GENERA OKEY — aquí el indicador es solo una ficha.",
	"JOKER: yalnız iki sahte okey (yıldızlı taş). Elde 106'da 2 joker kalır.":
		"COMODINES: solo los dos okeys falsos (fichas con estrella). De 106 fichas quedan 2 comodines.",
	"PER: klasikle aynı; seri ve küme geçerli, sarma serbest.":
		"COMBINACIÓN: igual que en el clásico; escaleras y grupos valen, la vuelta permitida.",
	"BİTİŞ: 14 taş perlere bölünür ya da 7 çift olur.":
		"CIERRE: las 14 fichas se dividen en combinaciones o forman 7 parejas.",
	"PUAN: kazanan 1 el. Okey olmadığı için okey çarpanı yoktur.":
		"PUNTOS: el ganador anota 1 mano. Sin okey no hay multiplicador de okey.",
	# Yedi Çift Okeyi
	"PER: masaya per SERİLMEZ; seri ve küme bu varyantta bitirmez.":
		"COMBINACIÓN: no se BAJA nada; escaleras y grupos no cierran la mano en esta variante.",
	"BİTİŞ: elde 7 birebir aynı taş çifti olmalı (aynı renk aynı sayı).":
		"CIERRE: tu mano debe tener 7 parejas exactas (mismo color, mismo número).",
	"JOKER: okey ve sahte okey tek kalan taşı çifte tamamlar; iki joker bir çift sayılır.":
		"COMODINES: el okey y el okey falso completan una ficha suelta en pareja; dos comodines cuentan como una pareja.",
	# 51 Okey
	"AÇILIŞ: perlerin toplamı en az 51 · ya da en az 4 ÇİFT.":
		"APERTURA: combinaciones que sumen al menos 51 · o al menos 4 PAREJAS.",
	"İŞLEME: açıldıktan sonra masadaki perlere taş eklenir.":
		"AÑADIR: una vez abierto, puedes añadir fichas a las combinaciones de la mesa.",
	"BİTİŞ: açılmadan bitirilemez. Çiftten açan 7 çiftle biter.":
		"CIERRE: no puedes terminar sin abrir. Quien abrió con parejas termina con 7 parejas.",
	"PUAN: kazananın puanından 51 düşülür.":
		"PUNTOS: al ganador se le restan 51.",
	"CEZA: hiç açmayan 101 · elde kalan taş değeri · joker 20 · çiftten açan iki kat.":
		"PENALIZACIÓN: no abrir 101 · fichas restantes a su valor · comodín 20 · el doble si abriste con parejas.",
	"ELEME: 151 cezaya ulaşan elenir.":
		"ELIMINACIÓN: al llegar a 151 puntos de penalización quedas eliminado.",
	# 151 Okey
	"AÇILIŞ: perlerin toplamı en az 151 · ya da en az 6 ÇİFT.":
		"APERTURA: combinaciones que sumen al menos 151 · o al menos 6 PAREJAS.",
	"SONRADAN AÇMA: baraj geçildikten sonra yeni perler tek tek serilebilir.":
		"BAJAR DESPUÉS: superado el umbral, pueden bajarse nuevas combinaciones de una en una.",
	"İŞLEME: masadaki perlere taş eklenir.":
		"AÑADIR: pueden añadirse fichas a las combinaciones de la mesa.",
	"PUAN: kazananın puanından 151 düşülür.":
		"PUNTOS: al ganador se le restan 151.",
	"CEZA: hiç açmayan 302 · joker 30 · çiftten açan iki kat.":
		"PENALIZACIÓN: no abrir 302 · comodín 30 · el doble si abriste con parejas.",
	# Çift 101 Okey
	"AÇILIŞ: SERİ YOLU KAPALI — yalnız 5 ÇİFT masaya serilerek açılır.":
		"APERTURA: LA VÍA DE ESCALERAS ESTÁ CERRADA — solo se abre bajando 5 PAREJAS.",
	"BİTİŞ: açılan oyuncu 8 çifte ulaşınca biter; perlerle bitiş yoktur.":
		"CIERRE: quien ha abierto termina al llegar a 8 parejas; no hay cierre por combinaciones.",
	"JOKER: tek kalan taşı çifte tamamlar.":
		"COMODÍN: completa una ficha suelta en pareja.",
	"PUAN: kazananın puanından 101 düşülür.":
		"PUNTOS: al ganador se le restan 101.",
	"CEZA: hiç açmayan 202 · elde kalan taş değeri · joker 25.":
		"PENALIZACIÓN: no abrir 202 · fichas restantes a su valor · comodín 25.",
	"ELEME: 101 cezaya ulaşan elenir.":
		"ELIMINACIÓN: al llegar a 101 puntos de penalización quedas eliminado.",
	# Renk Okeyi
	"PER: yalnız SERİ — aynı renkte 3+ ardışık sayı. Sarma (12-13-1) geçerli.":
		"COMBINACIÓN: SOLO ESCALERAS — 3+ números consecutivos del mismo color. La vuelta (12-13-1) vale.",
	"KÜME GEÇERSİZ: 7-7-7 farklı renk bu varyantta per SAYILMAZ.":
		"GRUPOS NO VÁLIDOS: 7-7-7 de colores distintos NO cuenta como combinación aquí.",
	"BİTİŞ: 14 taşın tamamı serilere bölünmeli.":
		"CIERRE: las 14 fichas deben dividirse todas en escaleras.",
	# Sayı Okeyi
	"DAĞITIM: 106 taş, başlayan 13 diğerleri 12 taş alır.":
		"REPARTO: 106 fichas; quien empieza toma 13, los demás 12.",
	"PER: yalnız KÜME — aynı sayıdan 3 ya da 4 FARKLI renk.":
		"COMBINACIÓN: SOLO GRUPOS — 3 o 4 colores DISTINTOS del mismo número.",
	"SERİ GEÇERSİZ: 5-6-7 aynı renk bu varyantta per SAYILMAZ.":
		"ESCALERAS NO VÁLIDAS: 5-6-7 del mismo color NO cuenta como combinación aquí.",
	"EL BOYU 12: 12 taş yalnız 3+3+3+3 ya da 4+4+4 olarak bölünebilir.":
		"MANO DE 12: doce fichas solo se dividen en 3+3+3+3 o 4+4+4.",
	# Dörtlü Okey
	"PER: en az DÖRT taş. Üçlü seri ve üçlü küme geçersizdir.":
		"COMBINACIÓN: al menos CUATRO fichas. Escaleras y grupos de tres no valen.",
	"KÜME: dört taşlı küme sayının dört renginin tamamıdır.":
		"GRUPO: un grupo de cuatro son los cuatro colores de un número.",
	"BİTİŞ: 12 taş 4+4+4 ya da 4+8 / 5+7 / 6+6 biçiminde bölünmeli.":
		"CIERRE: las 12 fichas deben dividirse en 4+4+4 o 4+8 / 5+7 / 6+6.",
	# Jokersiz Okey
	"DAĞITIM: sahte okeyler desteden ÇIKARILIR — 104 taş. Başlayan 13, diğerleri 12 alır.":
		"REPARTO: los okeys falsos se RETIRAN — 104 fichas. Quien empieza toma 13, los demás 12.",
	"JOKER: hiç yok. Gösterge okey türetmez.":
		"COMODINES: ninguno. El indicador no genera okey.",
	"PER: seri ve küme geçerli, sarma serbest.":
		"COMBINACIÓN: escaleras y grupos valen, la vuelta permitida.",
	"BİTİŞ: 12 taş perlere bölünür ya da 6 birebir çift olur.":
		"CIERRE: las 12 fichas se dividen en combinaciones o forman 6 parejas exactas.",
	"PUAN: kazanan 1 el. Okey olmadığı için çarpan yoktur.":
		"PUNTOS: el ganador anota 1 mano. Sin okey no hay multiplicador.",
	# Masa Okeyi
	"AÇILIŞ: yalnız 30 puan gerekir — herkes erken açılır, masa hızla büyür.":
		"APERTURA: bastan 30 puntos — todos abren pronto y la mesa crece deprisa.",
	"SONRADAN AÇMA: açıldıktan sonra yeni perler tek tek serilir.":
		"BAJAR DESPUÉS: una vez abierto, las nuevas combinaciones se bajan de una en una.",
	"İŞLEME: kendi ve rakip perlerine taş eklenir; asıl oyun budur.":
		"AÑADIR: añades fichas a tus combinaciones y a las de los rivales; ese es el juego aquí.",
	"BİTİŞ: açılmış olmak şart; elde taş kalmayınca ya da 14 taş perlenince biter.":
		"CIERRE: hay que haber abierto; la mano acaba al quedarte sin fichas o al combinar las 14.",
	"CEZA: hiç açmayan 60 · elde kalan taş değeri · joker 25. Kazanan -30.":
		"PENALIZACIÓN: no abrir 60 · fichas restantes a su valor · comodín 25. El ganador -30.",
	"MAÇ: 5 el sonunda en düşük puan kazanır.":
		"PARTIDA: tras 5 manos gana la puntuación más baja.",
	# Kontrat Okeyi
	"SÖZLEŞME: her el farklıdır — 1. el 2 küme · 2. el 1 küme 1 seri · 3. el 2 seri ·":
		"CONTRATO: cada mano es distinta — mano 1: 2 grupos · mano 2: 1 grupo 1 escalera · mano 3: 2 escaleras ·",
	"  4. el 3 küme · 5. el 2 küme 1 seri · 6. el 1 küme 2 seri · 7. el 3 seri.":
		"  mano 4: 3 grupos · mano 5: 2 grupos 1 escalera · mano 6: 1 grupo 2 escaleras · mano 7: 3 escaleras.",
	"BİTİŞ: 14 taşın bölünüşü o elin sözleşmesini KARŞILAMALI; fazladan per serbest.":
		"CIERRE: la división de las 14 fichas debe CUMPLIR el contrato de esa mano; se permiten combinaciones extra.",
	"CEZA: elde kalan taş değeri; joker 25. Kazanan ceza almaz.":
		"PENALIZACIÓN: fichas restantes a su valor; comodín 25. El ganador no penaliza.",
	"MAÇ: 7 el (bir tam sözleşme turu) sonunda en düşük puan kazanır.":
		"PARTIDA: tras 7 manos (una vuelta completa de contratos) gana la puntuación más baja.",
	# Vuruş Okeyi
	"VURUŞ: perlere girmeyen taşların toplam değeri 7 veya altıysa el bitirilebilir.":
		"GOLPE: si las fichas fuera de tus combinaciones suman 7 o menos, puedes cerrar la mano.",
	"TAM VURUŞ: artık 0 ise (bütün el perlenmişse) puan iki katı yazılır.":
		"GOLPE COMPLETO: con 0 de resto (toda la mano combinada) la puntuación es el doble.",
	"PUAN: vuran, rakiplerin artık toplamından kendi artığını düşerek yazar.":
		"PUNTOS: quien golpea anota el resto total de los rivales menos el suyo.",
	"JOKER: elde kalan joker 25 artık değeri sayılır — vuruşu pahalılaştırır.":
		"COMODÍN: un comodín que te quede cuenta 25 de resto — encarece el golpe.",
	"MAÇ: 100 puana ilk ulaşan kazanır.":
		"PARTIDA: gana quien llegue primero a 100 puntos.",
	# 500 Okey
	"AÇILIŞ: baraj yok — geçerli her per hemen masaya serilebilir.":
		"APERTURA: sin umbral — cualquier combinación válida puede bajarse de inmediato.",
	"SONRADAN AÇMA ve İŞLEME serbest; masaya taş koymak puandır.":
		"BAJAR DESPUÉS y AÑADIR son libres; poner fichas en la mesa es lo que puntúa.",
	"PUAN: el bitince masandaki perlerin değeri sana YAZILIR, elde kalan taşlar DÜŞÜLÜR.":
		"PUNTOS: al acabar la mano se SUMAN tus combinaciones en mesa y se RESTAN las fichas en mano.",
	"BİTİREN: 50 puan ek alır.":
		"CERRAR: otorga 50 puntos extra.",
	"JOKER: elde kalırsa 25 puan düşer.":
		"COMODÍN: si te queda en mano, resta 25 puntos.",
	"MAÇ: 500 puana ilk ulaşan kazanır.":
		"PARTIDA: gana quien llegue primero a 500 puntos.",
	# ── VARYANT ADLARI ────────────────────────────────────────────
	# `tr()`den geçiyorlardı ama karşılıkları YOKTU: on altı varyantın
	# adı beş dilde de Türkçe görünüyordu. Çeviri sondası bunu göremez —
	# yalnız masa sahnesini yakalıyor, varyant seçici menüde.
	"Klasik Okey": "Okey Clásico",
	"101 Okey": "Okey 101",
	"Hızlı Okey": "Okey Rápido",
	"Kör Okey": "Okey Ciego",
	"Yedi Çift Okeyi": "Okey de Siete Parejas",
	"51 Okey": "Okey 51",
	"151 Okey": "Okey 151",
	"Çift 101 Okey": "Okey 101 Doble",
	"Renk Okeyi": "Okey de Colores",
	"Sayı Okeyi": "Okey de Números",
	"Dörtlü Okey": "Okey de Cuatro",
	"Jokersiz Okey": "Okey sin Comodines",
	"Masa Okeyi": "Okey de Mesa",
	"Kontrat Okeyi": "Okey de Contrato",
	"Vuruş Okeyi": "Okey de Golpe",
	"500 Okey": "Okey 500",
	"Bot %d oynuyor":
		"El bot %d está jugando",
	"berabere":
		"empate",
	"Bot %d":
		"Bot %d",
	"otomatik":
		"automático",
	"BOT %d":
		"BOT %d",
	"Acemi":
		"Novato",
	"Kolay":
		"Fácil",
	"Normal":
		"Normal",
	"Zor":
		"Difícil",
	"Uzman":
		"Experto",
	"Oynanan el":
		"Manos jugadas",
	"En iyi puan":
		"Mejor puntuación",
	"En uzun seri":
		"Racha más larga",
	"%d dk":
		"%d min",
	"PUAN %d":
		"PUNTOS %d",
	"%s grubundan %d varyantta el kazan":
		"Del grupo %s, gana una mano en %d variantes",
	"KURALLAR":
		"REGLAS",
	"🔒 %d kural seti kilitli — %s":
		"🔒 %d conjuntos de reglas bloqueados — %s",
	"Ayrık":
		"Alto Contraste",
	"Bordo Kadife":
		"Terciopelo Burdeos",
	"Deniz":
		"Mar",
	"Erguvan":
		"Ciclamor",
	"Fıstık":
		"Pistacho",
	"Gece":
		"Noche",
	"Gece Mavisi":
		"Azul Nocturno",
	"Gece Moru":
		"Púrpura Nocturna",
	"Gül Kurusu":
		"Rosa Palo",
	"Koyu Kiraz":
		"Cereza Oscura",
	"Kum":
		"Arena",
	"Lacivert":
		"Azul Marino",
	"Lavanta":
		"Lavanda",
	"Leylak":
		"Lila",
	"Mermer":
		"Mármol",
	"Mürdüm":
		"Ciruela",
	"Nane":
		"Menta",
	"Neon":
		"Neón",
	"Safir":
		"Zafiro",
	"Sis":
		"Niebla",
	"Sıcak Kâğıt":
		"Papel Cálido",
	"Tarçın":
		"Canela",
	"Yosun":
		"Musgo",
	"Zeytin":
		"Oliva",
	"Çam":
		"Pino",
	"Çay Bahçesi":
		"Jardín de Té",
	"İri Rakam":
		"Números Grandes",
	"Şarap Gülü":
		"Rosa Vino",
	"%d çift":
		"%d parejas",
	"BU OYUNDA ÇİFTTEN AÇILMAZ":
		"ESTE JUEGO NO ABRE CON PAREJAS",
	"SERİLECEK TAM PER YOK":
		"NO HAY COMBINACIÓN COMPLETA",
	"kapalı":
		"cerrado",
	"VERİLERİ SIFIRLA": "BORRAR DATOS",
	"EMİN MİSİN? DOKUN": "¿SEGURO? TOCA OTRA VEZ",
	"SERİ KORUNDU: %d ★": "RACHA SALVADA: %d ★",
	"DONDURMA KAZANDIN ★": "GANASTE UN CONGELADO ★",
	"%d GÜNLÜK SERİ! 🎉": "¡RACHA DE %d DÍAS! 🎉",
	"HAFTALIK ÖDÜL: +%d": "PREMIO SEMANAL: +%d",
	"HAFTANIN GÖREVİ TAMAM! ★": "¡MISIÓN SEMANAL HECHA! ★",
},
"fr": {
	# bot adları — data/content/botlar.json'dan gelir, ekranda masa
	# levhalarında ve skor tablosunda görünür
	"Kartal": "Aigle",
	"Sabırlı Nedim": "Nedim le Patient",
	"Fırsatçı": "Opportuniste",
	"Temkinli Ayla": "Ayla la Prudente",
	"Rüzgâr": "Vent",
	"Cimri Halit": "Halit l'Avare",
	"Cesur Deniz": "Deniz le Hardi",
	"Ölçülü Sema": "Sema la Mesurée",
	"Kilit Nur": "Nur la Fermée",
	"Cömert Baki": "Baki le Généreux",
	"Hafızalı Efe": "Efe la Mémoire",
	"Dalgın Suat": "Suat le Distrait",
	"Toplayıcı": "Collectionneur",
	"Seçici Pınar": "Pinar la Sélective",
	"Açgözlü Kaan": "Kaan l'Avide",
	"Kanaatkâr": "Sobre",
	"Şimşek": "Éclair",
	"Ağır Abi": "Le Lent",
	"Tetikte": "Aux Aguets",
	"Düşünen Melek": "Melek la Pensive",
	"Usta Cem": "Maître Cem",
	"Çaylak Ozan": "Ozan le Bleu",
	"Kurnaz Leyla": "Leyla la Rusée",
	"Sakin Rıza": "Riza le Calme",
	"ISTAKAN": "CHEVALET",
	"TAŞ ÇEK": "PIOCHER UNE TUILE",
	"SOLDAKİNİN ATTIĞI": "DÉFAUSSE DE GAUCHE",
	"PER YAP": "FORMER DES COMBINAISONS",
	"Bu taşın BİR ÜSTÜ o elin okeyidir. Okey her taşın yerine geçer.": "La tuile JUSTE AU-DESSUS de celle-ci est l'okey de la manche. L'okey remplace n'importe quelle tuile.",
	"Taşların burada. Sürükleyerek dizebilir, DİZ düğmesiyle otomatik dizdirebilirsin.": "Tes tuiles sont ici. Fais-les glisser pour les trier ou utilise TRIER pour un rangement automatique.",
	"Sıran gelince ortadaki desteye dokunarak taş çek.": "À ton tour, touche la pioche au centre pour prendre une tuile.",
	"Yalnız SOLUNDAKİ oyuncunun attığı taşı alabilirsin. Altın çerçeveli olan odur.": "Tu ne peux prendre que la tuile défaussée par le joueur à ta GAUCHE — celle au cadre doré.",
	"Aynı renkten ardışık üç taş (5-6-7) ya da aynı sayıdan farklı renk üç taş (7-7-7). Hepsini perleyince bitirirsin.": "Trois tuiles consécutives d'une même couleur (5-6-7) ou trois du même chiffre en couleurs différentes (7-7-7). Combine-les toutes pour terminer.",
	"%d / %d  ·  devam için dokun": "%d / %d  ·  touche pour continuer",
	"DİL": "LANGUE",
	"SENİN SIRAN": "À TOI DE JOUER", "taş at": "défausse une tuile", "taş çek": "pioche une tuile",
	"EL BİTTİ": "MANCHE TERMINÉE", "EL BİTTİ — kazanan: %s": "MANCHE TERMINÉE — vainqueur : %s",
	"Eli sen kazandın": "Tu as gagné la manche", "Bot %d kazandı": "Le bot %d a gagné",
	"BERABERE": "ÉGALITÉ", "SÜRE DOLDU — otomatik oynandı": "TEMPS ÉCOULÉ — joué automatiquement",
	"Yığın bitti": "Pioche épuisée", "GÖSTERGE": "INDICATEUR", "SEN": "TOI", "TOPLAM": "TOTAL",
	"ÖNCE İŞLENECEK TAŞI SEÇ": "CHOISIS D'ABORD LA TUILE À POSER",
	"BU TAŞ MASADAKİ HİÇBİR PERE UYMUYOR": "CETTE TUILE NE VA AVEC AUCUNE COMBINAISON",
	"kırmızı": "rouge", "sarı": "jaune", "mavi": "bleu", "siyah": "noir",
	"DİZ": "TRIER", "İŞLE": "POSER", "GERİ AL": "ANNULER",
	"SERİ AÇ": "OUVRIR SUITES", "ÇİFT AÇ": "OUVRIR PAIRES", "5 çift": "5 paires",
	"ATLA ✕": "PASSER ✕", "KAPAT": "FERMER", "DEVAM ET": "REPRENDRE",
	"ÇETELE": "SCORES", "İSTATİSTİK": "STATISTIQUES", "SES: AÇIK": "SON : ACTIVÉ",
	"SES: KAPALI": "SON : COUPÉ", "ANA MENÜ": "MENU PRINCIPAL", "YENİ OYUN": "NOUVELLE PARTIE",
	"KALDIĞIN YERDEN DEVAM": "REPRENDRE OÙ TU T'ES ARRÊTÉ",
	"DURAKLATILDI": "EN PAUSE", "KÜNYE & GİZLİLİK": "CRÉDITS & CONFIDENTIALITÉ",
	"MASA": "TABLE", "TAŞ": "TUILES", "OYUN": "JEU",
	# ── KADRO SATIRI (menü) ─────────────────────────────────────────────
	# `okey_masa` anahtarı yazılmadığı için 8 kadronun 7'si erişilemezdi;
	# seçici eklendi ve kadro ADLARI ekrana çıkmaya başladı. `masalar.json`
	# Türkçe duruyor — çeviri olmasa dört dilde Türkçe mekân adları görünür
	# (`tools/qa/i18n.py` bunu sızıntı sayar). Sekiz kadronun yedisi burada;
	# "Çay Bahçesi" masa temasıyla AYNI dize olduğu için bu sözlükte aşağıda
	# zaten çevrili — aynı anahtarı ikinci kez yazmak ayrıştırma hatasıdır.
	"KADRO": "ÉQUIPE",
	"TİTREŞİM": "VIBRATION",
	"AÇIK": "ACTIVÉE",
	"KAPALI": "DÉSACTIVÉE",
	"Kahvehane": "Café Traditionnel",
	"Emekli Kulübü": "Club des Retraités",
	"Sahil Kıraathanesi": "Salon de Thé du Littoral",
	"Kışlık Salon": "Salon d'Hiver",
	"Vapur Salonu": "Salon du Vapeur",
	"Mahalle Odası": "Salle de Quartier",
	"Gece Masası": "Table de Minuit",
	"Klasik Yeşil": "Vert Classique", "Ceviz Ahşap": "Bois de Noyer",
	"Fildişi": "Ivoire", "Kâğıt": "Papier", "Zümrüt": "Émeraude",
	"Kazanılan el": "Manches gagnées", "Masada geçen süre": "Temps à la table",
	"Şu anki seri": "Série en cours", "SERİ": "SÉRIE",
	"Çiftten bitirme": "Fini avec des paires", "kapatmak için dokun": "touche pour fermer",
	"%d puana ulaşan elenir  ·  kapatmak için dokun":
		"atteindre %d points élimine  ·  touche pour fermer",
	"AÇMAK İÇİN %d PUAN GEREK — elinde %d": "OUVRIR DEMANDE %d POINTS — tu en as %d",
	"ÇİFTTEN AÇMAK İÇİN %d ÇİFT GEREK — elinde %d":
		"OUVRIR AVEC DES PAIRES DEMANDE %d PAIRES — tu en as %d",
	"Sonraki taş skini «%s» — %d el sonra": "Prochain style de tuile «%s» — dans %d manches",
	"%s — %s   ·   yığın %d": "%s — %s   ·   pioche %d",
	"🎁 GÜNLÜK BONUS  ·  %d gün üst üste  ·  +%d el":
		"🎁 BONUS QUOTIDIEN  ·  série de %d  ·  +%d manches",
	"— GİZLİLİK —": "— CONFIDENTIALITÉ —", "— MOTOR —": "— MOTEUR —",
	"— SES —": "— AUDIO —", "— OYUN —": "— JEU —", "— YAZI TİPİ —": "— POLICE —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "Ce jeu ne collecte AUCUNE donnée personnelle.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"Aucune connexion internet ; aucune analyse.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Vos sauvegardes restent sur l'appareil et disparaissent avec le jeu.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Responsable du traitement : Umut Amal · Türkiye",
	"Kenney.nl — CC0 1.0 (atıf gerekmez)": "Kenney.nl — CC0 1.0 (aucune attribution requise)",
	"Arayüz, jeton, çarpma ve ortam sesleri.":
		"Sons d'interface, de jetons, d'impacts et d'ambiance.",
	"Tam lisans metinleri uygulamayla birlikte gelir:":
		"Les textes de licence complets sont fournis avec l'application :",
	"© Umuty — kural motoru, botlar ve görseller özgün.":
		"© Umuty — moteur de règles, bots et graphismes sont originaux.",
	# ── okey varyantları (16 kural seti + 4 öğrenme kademesi) ──
	"TEMEL": "BASES",
	"SAYILI OKEY": "OKEY À POINTS",
	"PER KURALLARI": "RÈGLES DE COMBINAISON",
	"MASA USTALIĞI": "MAÎTRISE DE TABLE",
	"14 taş · seri ve küme · 7 çiftle de biter": "14 tuiles · suites et groupes · 7 paires gagnent aussi",
	"Masaya açmak için 101 puan · işleme serbest": "101 points pour ouvrir · pose autorisée",
	"11 taşlık el · en kısa oyun": "main de 11 tuiles · partie la plus courte",
	"Okey taşı yok · yalnız sahte okeyler joker": "Pas de tuile okey · seuls les faux jokers sont libres",
	"Yalnız 7 birebir çiftle bitilir · per yolu kapalı": "On gagne seulement avec 7 paires exactes · pas de combinaisons",
	"Açılış barajı 51 · 101'in yumuşak girişi": "Seuil d'ouverture 51 · entrée douce vers le 101",
	"Açılış barajı 151 · uzun per avı": "Seuil d'ouverture 151 · longue chasse aux combinaisons",
	"Yalnız çiftten açılır ve çiftten bitilir": "Ouvrir et finir uniquement avec des paires",
	"Yalnız SERİ geçerli · küme yok": "Suites uniquement · pas de groupes",
	"Yalnız KÜME geçerli · 12 taşla oynanır": "Groupes uniquement · joué avec 12 tuiles",
	"Perler en az 4 taş · 12 taşlık el": "Combinaisons d'au moins 4 tuiles · main de 12",
	"Joker yok · 104 taş · 6 çiftle de biter": "Pas de jokers · 104 tuiles · 6 paires gagnent aussi",
	"30 puanla açılır · masa sürekli büyür": "Ouverture à 30 points · la table ne cesse de grandir",
	"Her el ayrı sözleşme · 7 elde bir tur": "Un contrat différent par manche · un tour fait 7 manches",
	"Artık 7 puanın altına inince VUR ve bitir": "Quand ton reste passe sous 7, FRAPPE et termine",
	"Açtığın perin değeri sana yazılır · 500'e ilk ulaşan": "Les combinaisons posées te rapportent · premier à 500 gagne",
	# ── VARYANT KURAL METİNLERİ ───────────────────────────────────
	# Sayısal eşikler (101 · 51 · 151 · 500 · 7 çift · taş sayıları)
	# ÇEVRİLMEDİ, olduğu gibi taşındı: kuralın sayısını değiştirmek
	# oyuncuya YANLIŞ kural öğretir.
	# Klasik Okey
	"DAĞITIM: 106 taş, başlayan 15 diğerleri 14 taş alır.":
		"DISTRIBUTION : 106 tuiles ; celui qui commence en prend 15, les autres 14.",
	"GÖSTERGE: açılan taşın bir üstü o elin OKEY'idir; sahte okeyler onun yerine geçer.":
		"INDICATEUR : la tuile juste au-dessus de celle retournée est l'OKEY de la manche ; les faux jokers la remplacent.",
	"PER: aynı renkte 3+ ardışık (12-13-1 sarması geçerli) ya da aynı sayıdan 3-4 farklı renk.":
		"COMBINAISON : 3+ consécutives d'une même couleur (l'enchaînement 12-13-1 compte) ou 3-4 couleurs différentes du même chiffre.",
	"BİTİŞ: 14 taş perlere bölünürse ya da 7 birebir çift olursa, 15.'yi atarak bitirilir.":
		"FIN : si les 14 tuiles se divisent en combinaisons ou forment 7 paires exactes, tu termines en défaussant la 15e.",
	"PUAN: kazanan 1 el yazar; okeyi atarak bitirdiyse 2 el. 5 el kazanan maçı alır.":
		"POINTS : le gagnant marque 1 manche ; 2 s'il a fini en défaussant l'okey. Le premier à 5 manches gagne le match.",
	"CEZA: yok — yığın biterse el berabere kapanır.":
		"PÉNALITÉ : aucune — si la pioche s'épuise, la manche est nulle.",
	# 101 Okey
	"AÇILIŞ: masaya serilen perlerin toplamı en az 101 olmalı; ya da en az 5 ÇİFT.":
		"OUVERTURE : les combinaisons posées doivent totaliser au moins 101 ; ou au moins 5 PAIRES.",
	"İŞLEME: açıldıktan sonra kendi ve rakip perlerine taş eklenir.":
		"POSE : une fois ouvert, tu peux ajouter des tuiles à tes combinaisons et à celles des adversaires.",
	"BİTİŞ: açılmadan bitirilemez. Çiftten açan 8 çiftle biter.":
		"FIN : impossible de finir sans avoir ouvert. Qui a ouvert avec des paires finit avec 8 paires.",
	"PUAN: kazananın puanından 101 DÜŞÜLÜR — amaç puanı düşük tutmaktır.":
		"POINTS : on RETIRE 101 au gagnant — le but est d'avoir peu de points.",
	"CEZA: hiç açmayan 202 · elde kalan taş sayı değeri · joker 25 · çiftten açan iki kat.":
		"PÉNALITÉ : jamais ouvert 202 · tuiles restantes à leur valeur · joker 25 · double si ouverture par paires.",
	"ELEME: 101 cezaya ulaşan elenir; üç kişi elenince maç biter.":
		"ÉLIMINATION : à 101 points de pénalité tu es éliminé ; le match s'arrête quand trois joueurs sont éliminés.",
	# Hızlı Okey
	"DAĞITIM: 106 taş, başlayan 12 diğerleri 11 taş alır — yığın uzun sürer.":
		"DISTRIBUTION : 106 tuiles ; celui qui commence en prend 12, les autres 11 — la pioche dure plus longtemps.",
	"GÖSTERGE: klasikle aynı; okey ve sahte okeyler joker.":
		"INDICATEUR : comme en classique ; l'okey et les faux jokers sont libres.",
	"PER: aynı renkte 3+ ardışık ya da aynı sayıdan 3-4 farklı renk.":
		"COMBINAISON : 3+ consécutives d'une même couleur, ou 3-4 couleurs différentes du même chiffre.",
	"BİTİŞ: 11 taş perlere bölünürse 12.'yi atarak bitirilir. Çift yolu YOK (11 tek sayıdır).":
		"FIN : si les 11 tuiles se divisent en combinaisons, tu termines en défaussant la 12e. PAS de voie des paires (11 est impair).",
	"PUAN: kazanan 1 el, okeyle 2 el. 3 el kazanan maçı alır.":
		"POINTS : le gagnant marque 1 manche, 2 avec l'okey. Le premier à 3 manches gagne le match.",
	"CEZA: yok.":
		"PÉNALITÉ : aucune.",
	# Kör Okey
	"GÖSTERGE: açılır ama OKEY TÜRETMEZ — gösterge yalnız bir taştır.":
		"INDICATEUR : il est retourné mais NE DONNE AUCUN OKEY — ici l'indicateur n'est qu'une tuile.",
	"JOKER: yalnız iki sahte okey (yıldızlı taş). Elde 106'da 2 joker kalır.":
		"JOKERS : uniquement les deux faux okeys (tuiles étoilées). Sur 106 tuiles, il reste 2 jokers.",
	"PER: klasikle aynı; seri ve küme geçerli, sarma serbest.":
		"COMBINAISON : comme en classique ; suites et groupes comptent, l'enchaînement autorisé.",
	"BİTİŞ: 14 taş perlere bölünür ya da 7 çift olur.":
		"FIN : les 14 tuiles se divisent en combinaisons ou forment 7 paires.",
	"PUAN: kazanan 1 el. Okey olmadığı için okey çarpanı yoktur.":
		"POINTS : le gagnant marque 1 manche. Sans okey, pas de multiplicateur d'okey.",
	# Yedi Çift Okeyi
	"PER: masaya per SERİLMEZ; seri ve küme bu varyantta bitirmez.":
		"COMBINAISON : rien n'est POSÉ ; suites et groupes ne terminent pas la manche dans cette variante.",
	"BİTİŞ: elde 7 birebir aynı taş çifti olmalı (aynı renk aynı sayı).":
		"FIN : ta main doit contenir 7 paires exactes (même couleur, même chiffre).",
	"JOKER: okey ve sahte okey tek kalan taşı çifte tamamlar; iki joker bir çift sayılır.":
		"JOKERS : l'okey et le faux okey complètent une tuile isolée en paire ; deux jokers valent une paire.",
	# 51 Okey
	"AÇILIŞ: perlerin toplamı en az 51 · ya da en az 4 ÇİFT.":
		"OUVERTURE : combinaisons totalisant au moins 51 · ou au moins 4 PAIRES.",
	"İŞLEME: açıldıktan sonra masadaki perlere taş eklenir.":
		"POSE : une fois ouvert, tu peux ajouter des tuiles aux combinaisons sur la table.",
	"BİTİŞ: açılmadan bitirilemez. Çiftten açan 7 çiftle biter.":
		"FIN : impossible de finir sans avoir ouvert. Qui a ouvert avec des paires finit avec 7 paires.",
	"PUAN: kazananın puanından 51 düşülür.":
		"POINTS : on retire 51 au gagnant.",
	"CEZA: hiç açmayan 101 · elde kalan taş değeri · joker 20 · çiftten açan iki kat.":
		"PÉNALITÉ : jamais ouvert 101 · tuiles restantes à leur valeur · joker 20 · double si ouverture par paires.",
	"ELEME: 151 cezaya ulaşan elenir.":
		"ÉLIMINATION : à 151 points de pénalité tu es éliminé.",
	# 151 Okey
	"AÇILIŞ: perlerin toplamı en az 151 · ya da en az 6 ÇİFT.":
		"OUVERTURE : combinaisons totalisant au moins 151 · ou au moins 6 PAIRES.",
	"SONRADAN AÇMA: baraj geçildikten sonra yeni perler tek tek serilebilir.":
		"POSER PLUS TARD : une fois le seuil franchi, de nouvelles combinaisons peuvent être posées une à une.",
	"İŞLEME: masadaki perlere taş eklenir.":
		"POSE : des tuiles peuvent être ajoutées aux combinaisons sur la table.",
	"PUAN: kazananın puanından 151 düşülür.":
		"POINTS : on retire 151 au gagnant.",
	"CEZA: hiç açmayan 302 · joker 30 · çiftten açan iki kat.":
		"PÉNALITÉ : jamais ouvert 302 · joker 30 · double si ouverture par paires.",
	# Çift 101 Okey
	"AÇILIŞ: SERİ YOLU KAPALI — yalnız 5 ÇİFT masaya serilerek açılır.":
		"OUVERTURE : LA VOIE DES SUITES EST FERMÉE — on ouvre uniquement en posant 5 PAIRES.",
	"BİTİŞ: açılan oyuncu 8 çifte ulaşınca biter; perlerle bitiş yoktur.":
		"FIN : un joueur ouvert termine en atteignant 8 paires ; pas de fin par combinaisons.",
	"JOKER: tek kalan taşı çifte tamamlar.":
		"JOKER : complète une tuile isolée en paire.",
	"PUAN: kazananın puanından 101 düşülür.":
		"POINTS : on retire 101 au gagnant.",
	"CEZA: hiç açmayan 202 · elde kalan taş değeri · joker 25.":
		"PÉNALITÉ : jamais ouvert 202 · tuiles restantes à leur valeur · joker 25.",
	"ELEME: 101 cezaya ulaşan elenir.":
		"ÉLIMINATION : à 101 points de pénalité tu es éliminé.",
	# Renk Okeyi
	"PER: yalnız SERİ — aynı renkte 3+ ardışık sayı. Sarma (12-13-1) geçerli.":
		"COMBINAISON : SUITES UNIQUEMENT — 3+ chiffres consécutifs d'une même couleur. L'enchaînement (12-13-1) compte.",
	"KÜME GEÇERSİZ: 7-7-7 farklı renk bu varyantta per SAYILMAZ.":
		"GROUPES INVALIDES : 7-7-7 de couleurs différentes NE compte PAS comme combinaison ici.",
	"BİTİŞ: 14 taşın tamamı serilere bölünmeli.":
		"FIN : les 14 tuiles doivent toutes se diviser en suites.",
	# Sayı Okeyi
	"DAĞITIM: 106 taş, başlayan 13 diğerleri 12 taş alır.":
		"DISTRIBUTION : 106 tuiles ; celui qui commence en prend 13, les autres 12.",
	"PER: yalnız KÜME — aynı sayıdan 3 ya da 4 FARKLI renk.":
		"COMBINAISON : GROUPES UNIQUEMENT — 3 ou 4 couleurs DIFFÉRENTES du même chiffre.",
	"SERİ GEÇERSİZ: 5-6-7 aynı renk bu varyantta per SAYILMAZ.":
		"SUITES INVALIDES : 5-6-7 d'une même couleur NE compte PAS comme combinaison ici.",
	"EL BOYU 12: 12 taş yalnız 3+3+3+3 ya da 4+4+4 olarak bölünebilir.":
		"MAIN DE 12 : douze tuiles ne se divisent qu'en 3+3+3+3 ou 4+4+4.",
	# Dörtlü Okey
	"PER: en az DÖRT taş. Üçlü seri ve üçlü küme geçersizdir.":
		"COMBINAISON : au moins QUATRE tuiles. Les suites et groupes de trois sont invalides.",
	"KÜME: dört taşlı küme sayının dört renginin tamamıdır.":
		"GROUPE : un groupe de quatre, ce sont les quatre couleurs d'un chiffre.",
	"BİTİŞ: 12 taş 4+4+4 ya da 4+8 / 5+7 / 6+6 biçiminde bölünmeli.":
		"FIN : les 12 tuiles doivent se diviser en 4+4+4 ou 4+8 / 5+7 / 6+6.",
	# Jokersiz Okey
	"DAĞITIM: sahte okeyler desteden ÇIKARILIR — 104 taş. Başlayan 13, diğerleri 12 alır.":
		"DISTRIBUTION : les faux okeys sont RETIRÉS — 104 tuiles. Celui qui commence en prend 13, les autres 12.",
	"JOKER: hiç yok. Gösterge okey türetmez.":
		"JOKERS : aucun. L'indicateur ne donne pas d'okey.",
	"PER: seri ve küme geçerli, sarma serbest.":
		"COMBINAISON : suites et groupes comptent, l'enchaînement autorisé.",
	"BİTİŞ: 12 taş perlere bölünür ya da 6 birebir çift olur.":
		"FIN : les 12 tuiles se divisent en combinaisons ou forment 6 paires exactes.",
	"PUAN: kazanan 1 el. Okey olmadığı için çarpan yoktur.":
		"POINTS : le gagnant marque 1 manche. Sans okey, pas de multiplicateur.",
	# Masa Okeyi
	"AÇILIŞ: yalnız 30 puan gerekir — herkes erken açılır, masa hızla büyür.":
		"OUVERTURE : 30 points suffisent — tout le monde ouvre tôt et la table grandit vite.",
	"SONRADAN AÇMA: açıldıktan sonra yeni perler tek tek serilir.":
		"POSER PLUS TARD : une fois ouvert, les nouvelles combinaisons se posent une à une.",
	"İŞLEME: kendi ve rakip perlerine taş eklenir; asıl oyun budur.":
		"POSE : tu ajoutes des tuiles à tes combinaisons et à celles des adversaires ; c'est là tout le jeu.",
	"BİTİŞ: açılmış olmak şart; elde taş kalmayınca ya da 14 taş perlenince biter.":
		"FIN : il faut avoir ouvert ; la manche s'achève quand ta main est vide ou que les 14 tuiles sont combinées.",
	"CEZA: hiç açmayan 60 · elde kalan taş değeri · joker 25. Kazanan -30.":
		"PÉNALITÉ : jamais ouvert 60 · tuiles restantes à leur valeur · joker 25. Le gagnant -30.",
	"MAÇ: 5 el sonunda en düşük puan kazanır.":
		"MATCH : après 5 manches, le score le plus bas l'emporte.",
	# Kontrat Okeyi
	"SÖZLEŞME: her el farklıdır — 1. el 2 küme · 2. el 1 küme 1 seri · 3. el 2 seri ·":
		"CONTRAT : chaque manche diffère — manche 1 : 2 groupes · manche 2 : 1 groupe 1 suite · manche 3 : 2 suites ·",
	"  4. el 3 küme · 5. el 2 küme 1 seri · 6. el 1 küme 2 seri · 7. el 3 seri.":
		"  manche 4 : 3 groupes · manche 5 : 2 groupes 1 suite · manche 6 : 1 groupe 2 suites · manche 7 : 3 suites.",
	"BİTİŞ: 14 taşın bölünüşü o elin sözleşmesini KARŞILAMALI; fazladan per serbest.":
		"FIN : la division des 14 tuiles doit REMPLIR le contrat de la manche ; les combinaisons en plus sont permises.",
	"CEZA: elde kalan taş değeri; joker 25. Kazanan ceza almaz.":
		"PÉNALITÉ : tuiles restantes à leur valeur ; joker 25. Le gagnant n'a pas de pénalité.",
	"MAÇ: 7 el (bir tam sözleşme turu) sonunda en düşük puan kazanır.":
		"MATCH : après 7 manches (un tour complet de contrats), le score le plus bas l'emporte.",
	# Vuruş Okeyi
	"VURUŞ: perlere girmeyen taşların toplam değeri 7 veya altıysa el bitirilebilir.":
		"FRAPPE : si les tuiles hors combinaisons totalisent 7 ou moins, tu peux terminer la manche.",
	"TAM VURUŞ: artık 0 ise (bütün el perlenmişse) puan iki katı yazılır.":
		"FRAPPE COMPLÈTE : avec 0 de reste (toute la main combinée), le score compte double.",
	"PUAN: vuran, rakiplerin artık toplamından kendi artığını düşerek yazar.":
		"POINTS : celui qui frappe marque le reste total des adversaires moins le sien.",
	"JOKER: elde kalan joker 25 artık değeri sayılır — vuruşu pahalılaştırır.":
		"JOKER : un joker resté en main compte 25 de reste — cela rend la frappe coûteuse.",
	"MAÇ: 100 puana ilk ulaşan kazanır.":
		"MATCH : le premier à 100 points gagne.",
	# 500 Okey
	"AÇILIŞ: baraj yok — geçerli her per hemen masaya serilebilir.":
		"OUVERTURE : pas de seuil — toute combinaison valide peut être posée aussitôt.",
	"SONRADAN AÇMA ve İŞLEME serbest; masaya taş koymak puandır.":
		"POSER PLUS TARD et POSE sont libres ; mettre des tuiles sur la table, c'est ce qui rapporte.",
	"PUAN: el bitince masandaki perlerin değeri sana YAZILIR, elde kalan taşlar DÜŞÜLÜR.":
		"POINTS : à la fin de la manche, tes combinaisons posées sont AJOUTÉES et les tuiles en main RETIRÉES.",
	"BİTİREN: 50 puan ek alır.":
		"TERMINER : rapporte 50 points bonus.",
	"JOKER: elde kalırsa 25 puan düşer.":
		"JOKER : resté en main, il coûte 25 points.",
	"MAÇ: 500 puana ilk ulaşan kazanır.":
		"MATCH : le premier à 500 points gagne.",
	# ── VARYANT ADLARI ────────────────────────────────────────────
	# `tr()`den geçiyorlardı ama karşılıkları YOKTU: on altı varyantın
	# adı beş dilde de Türkçe görünüyordu. Çeviri sondası bunu göremez —
	# yalnız masa sahnesini yakalıyor, varyant seçici menüde.
	"Klasik Okey": "Okey Classique",
	"101 Okey": "Okey 101",
	"Hızlı Okey": "Okey Rapide",
	"Kör Okey": "Okey Aveugle",
	"Yedi Çift Okeyi": "Okey des Sept Paires",
	"51 Okey": "Okey 51",
	"151 Okey": "Okey 151",
	"Çift 101 Okey": "Okey 101 Double",
	"Renk Okeyi": "Okey des Couleurs",
	"Sayı Okeyi": "Okey des Chiffres",
	"Dörtlü Okey": "Okey à Quatre",
	"Jokersiz Okey": "Okey sans Joker",
	"Masa Okeyi": "Okey de Table",
	"Kontrat Okeyi": "Okey à Contrat",
	"Vuruş Okeyi": "Okey à Frappe",
	"500 Okey": "Okey 500",
	"Bot %d oynuyor":
		"Le bot %d joue",
	"berabere":
		"égalité",
	"Bot %d":
		"Bot %d",
	"otomatik":
		"automatique",
	"BOT %d":
		"BOT %d",
	"Acemi":
		"Novice",
	"Kolay":
		"Facile",
	"Normal":
		"Normal",
	"Zor":
		"Difficile",
	"Uzman":
		"Expert",
	"Oynanan el":
		"Manches jouées",
	"En iyi puan":
		"Meilleur score",
	"En uzun seri":
		"Plus longue série",
	"%d dk":
		"%d min",
	"PUAN %d":
		"POINTS %d",
	"%s grubundan %d varyantta el kazan":
		"Dans le groupe %s, gagne une manche dans %d variantes",
	"KURALLAR":
		"RÈGLES",
	"🔒 %d kural seti kilitli — %s":
		"🔒 %d jeux de règles verrouillés — %s",
	"Ayrık":
		"Fort Contraste",
	"Bordo Kadife":
		"Velours Bordeaux",
	"Deniz":
		"Mer",
	"Erguvan":
		"Gainier",
	"Fıstık":
		"Pistache",
	"Gece":
		"Nuit",
	"Gece Mavisi":
		"Bleu Nuit",
	"Gece Moru":
		"Pourpre Nocturne",
	"Gül Kurusu":
		"Vieux Rose",
	"Koyu Kiraz":
		"Cerise Sombre",
	"Kum":
		"Sable",
	"Lacivert":
		"Bleu Marine",
	"Lavanta":
		"Lavande",
	"Leylak":
		"Lilas",
	"Mermer":
		"Marbre",
	"Mürdüm":
		"Prune",
	"Nane":
		"Menthe",
	"Neon":
		"Néon",
	"Safir":
		"Saphir",
	"Sis":
		"Brume",
	"Sıcak Kâğıt":
		"Papier Chaud",
	"Tarçın":
		"Cannelle",
	"Yosun":
		"Mousse",
	"Zeytin":
		"Olive",
	"Çam":
		"Pin",
	"Çay Bahçesi":
		"Jardin de Thé",
	"İri Rakam":
		"Grands Chiffres",
	"Şarap Gülü":
		"Rose de Vin",
	"%d çift":
		"%d paires",
	"BU OYUNDA ÇİFTTEN AÇILMAZ":
		"PAS D'OUVERTURE PAR PAIRES ICI",
	"SERİLECEK TAM PER YOK":
		"AUCUNE COMBINAISON COMPLÈTE",
	"kapalı":
		"fermé",
	"VERİLERİ SIFIRLA": "EFFACER LES DONNÉES",
	"EMİN MİSİN? DOKUN": "SÛR ? RETOUCHE",
	"SERİ KORUNDU: %d ★": "SÉRIE SAUVÉE : %d ★",
	"DONDURMA KAZANDIN ★": "GEL GAGNÉ ★",
	"%d GÜNLÜK SERİ! 🎉": "SÉRIE DE %d JOURS ! 🎉",
	"HAFTALIK ÖDÜL: +%d": "RÉCOMPENSE HEBDOMADAIRE : +%d",
	"HAFTANIN GÖREVİ TAMAM! ★": "MISSION DE LA SEMAINE RÉUSSIE ! ★",
},
}

var locale := "tr"

const LOCALES := ["tr", "en", "de", "es", "fr"]
const LOCALE_NAMES := {"tr": "TÜRKÇE", "en": "ENGLISH", "de": "DEUTSCH",
	"es": "ESPAÑOL", "fr": "FRANÇAIS"}


func _ready() -> void:
	for code in LANGS:
		var t := Translation.new()
		t.locale = code
		var d: Dictionary = LANGS[code]
		for k in d:
			t.add_message(k, String(d[k]))
		TranslationServer.add_translation(t)
	var tr_t := Translation.new()
	tr_t.locale = "tr"
	for k in LANGS["en"]:
		tr_t.add_message(k, k)
	TranslationServer.add_translation(tr_t)
	var kayitli := ""
	var sb := get_node_or_null("/root/SaveBus")
	if sb and sb.has_method("get_value"):
		kayitli = String(sb.call("get_value", "locale", ""))
	if kayitli == "":
		var sys_lang := OS.get_locale_language()
		kayitli = sys_lang if sys_lang in LOCALES else "en"
	set_locale(kayitli)


func set_locale(loc: String) -> void:
	locale = loc if loc in LOCALES else "tr"
	TranslationServer.set_locale(locale)
	var sb := get_node_or_null("/root/SaveBus")
	if sb and sb.has_method("set_value"):
		sb.call("set_value", "locale", locale)


func toggle() -> String:
	var i := LOCALES.find(locale)
	set_locale(String(LOCALES[(i + 1) % LOCALES.size()]))
	return locale


func locale_name() -> String:
	return String(LOCALE_NAMES.get(locale, locale.to_upper()))
