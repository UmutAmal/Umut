extends Node
## MOZAİK SUDOKU — YERELLEŞTİRME (autoload "Loc").
##
## Depo deseni: kaynak dil Türkçe, anahtar = Türkçe metnin KENDİSİ. Çevirisi
## olmayan dize Türkçe kalır.
##
## ⚠ TUZAK — "tr" İÇİN KİMLİK ÇEVİRİSİ ŞART: yalnız yabancı diller kayıtlıyken
## Godot, locale "tr" olsa bile geri-düşüşle başka bir dili uygular ve Türkçe
## kipte arayüz yabancı dilde çıkar (card-royale'de yaşandı).
##
## ⚠ TUZAK — `%d` BİÇİM BELİRTECİ: sayı argümanla uyuşmazsa GDScript dizeyi
## HAM basar ("%d hata" ekranda böyle görünür) ve bozuk ekran referansa
## kaydedilir. Çeviriler belirteç SAYISINI ve SIRASINI korur; `tools/qa/i18n.py`
## bunu denetler.
##
## VARYANT ADLARI ÇEVİRİ DEĞİL KARŞILIK:
##   Jigsaw → PARÇALI    · Killer → KAFES   · Windoku/Hyper → HİPER
##   Sandwich → SANDVİÇ  · Thermo → TERMOMETRE
## "Sudoku" çevrilmez: türün adı, özel ad gibi davranır.

const LANGS := {
"en": {
	# ── Salon ────────────────────────────────────────────────────────────
	"MOZAİK": "MOSAIC",
	"GÜNÜN MOZAİĞİ": "MOSAIC OF THE DAY",
	"SÜRDÜR": "CONTINUE",
	"USTALIK": "MASTERY",
	"AYARLAR": "SETTINGS",
	"KÜNYE": "CREDITS",
	"KAPAT": "CLOSE",
	"VERİLERİ SIFIRLA": "RESET DATA",
	"EMİN MİSİN? DOKUN": "SURE? TAP AGAIN",
	"◄ GERİ": "◄ BACK",
	"SERİ": "STREAK",
	"gün": "days",
	"EN İYİ SERİ": "BEST STREAK",
	"BUGÜN OYNANDI": "PLAYED TODAY",
	"%d/%d yıldız": "%d/%d stars",
	"bulmaca yok": "no puzzles",
	# ── Varyantlar ───────────────────────────────────────────────────────
	"KLASİK": "CLASSIC",
	"PARÇALI": "JIGSAW",
	"KÖŞEGEN": "DIAGONAL",
	"KAFES": "KILLER",
	"SANDVİÇ": "SANDWICH",
	"HİPER": "HYPER",
	"ÇİFT-TEK": "EVEN-ODD",
	"ARDIŞIK": "CONSECUTIVE",
	"TERMOMETRE": "THERMO",
	"MERKEZ": "CENTRE",
	"MİNİ": "MINI",
	"DEV": "GIANT",
	# ── Varyant kuralları (tek satır) ────────────────────────────────────
	"Her satır, sütun ve 3×3 kutu 1–9 rakamlarını birer kez içerir.":
		"Every row, column and 3×3 box contains 1–9 exactly once.",
	"Kutular yok; dokuz düzensiz bölge var. Her bölge 1–9'u birer kez içerir.":
		"No boxes — nine irregular regions. Each region holds 1–9 once.",
	"Klasik kurallara ek olarak iki köşegen de 1–9'u birer kez içerir.":
		"On top of classic rules, both diagonals hold 1–9 once.",
	"Kesikli kafeslerin toplamı verilir. Kafes içinde rakam tekrar etmez.":
		"Dashed cages give their sum. No digit repeats inside a cage.",
	"Kenardaki sayı, 1 ile 9 ARASINDA kalan hücrelerin toplamıdır.":
		"The outside number is the sum of cells BETWEEN 1 and 9.",
	"Klasik kurallara ek olarak dört ek 3×3 bölge daha 1–9'u birer kez içerir.":
		"Four extra 3×3 regions also hold 1–9 once.",
	"İşaretli hücreler çift, halkalı hücreler tek rakam alır.":
		"Marked cells take even digits, ringed cells take odd digits.",
	"Noktalı komşular 1 fark eder. Noktasız komşular ETMEZ.":
		"Dotted neighbours differ by 1. Undotted neighbours DO NOT.",
	"Termometre boyunca rakamlar ampulden uca doğru artar.":
		"Digits increase along each thermometer, from bulb to tip.",
	"Dokuz kutunun merkez hücresi de 1–9'u birer kez içerir.":
		"The nine box centres also hold 1–9 once.",
	"6×6 ızgara, 3×2 kutular, 1–6 rakamları. Isınma turu.":
		"6×6 grid, 3×2 boxes, digits 1–6. The warm-up.",
	"16×16 ızgara, 4×4 kutular, 1–9 ve A–G. Uzun oturum.":
		"16×16 grid, 4×4 boxes, 1–9 and A–G. A long sitting.",
	# ── Zorluk ───────────────────────────────────────────────────────────
	"KOLAY": "EASY",
	"ORTA": "MEDIUM",
	"ZOR": "HARD",
	"UZMAN": "EXPERT",
	"Yalnız tek aday yeter.": "Single candidates are enough.",
	"Gizli tek gerekir.": "Hidden singles required.",
	"Çift ve işaretçi teknikleri gerekir.": "Pairs and pointing required.",
	"Bu teknikler yetmez.": "Those techniques are not enough.",
	# ── Tahta ────────────────────────────────────────────────────────────
	"KALEM": "PENCIL",
	"KALEM ✓": "PENCIL ✓",
	"OTO NOT": "AUTO NOTE",
	"SİL": "ERASE",
	"GERİ AL": "UNDO",
	"İPUCU": "HINT",
	"DURAKLAT": "PAUSE",
	"DEVAM": "RESUME",
	"YENİDEN BAŞLA": "RESTART",
	"SALONA DÖN": "BACK TO HALL",
	"%d hata": "%d mistakes",
	"%d ipucu": "%d hints",
	"%d boş": "%d empty",
	# ── İpucu metinleri ──────────────────────────────────────────────────
	"Bu hücrede tek bir rakam mümkün: TEK ADAY.":
		"Only one digit fits this cell: SINGLE CANDIDATE.",
	"Bu grupta bu rakam yalnız burada olabilir: GİZLİ TEK.":
		"In this group the digit can only go here: HIDDEN SINGLE.",
	"Önce %s tekniğiyle aday eledik.": "First we eliminated with %s.",
	"Mantık buraya kadar; bu rakamı açıyoruz.":
		"Logic goes no further — revealing this digit.",
	"Tahtada hatalı bir rakam var; onu temizledik.":
		"There is a wrong digit on the board — cleared it.",
	"çıplak çift": "naked pair",
	"gizli çift": "hidden pair",
	"işaretçi": "pointing",
	# ── Bitiş ────────────────────────────────────────────────────────────
	"TAMAMLANDI": "SOLVED",
	"SÜRE": "TIME",
	"HATA": "MISTAKES",
	"YENİ REKOR": "NEW RECORD",
	"SIRADAKİ": "NEXT",
	"İLK KEZ": "FIRST TIME",
	# ── Ayarlar ──────────────────────────────────────────────────────────
	"SES": "SOUND",
	"MÜZİK": "MUSIC",
	"TİTREŞİM": "VIBRATION",
	"DİL": "LANGUAGE",
	"NOTLARI OTOMATİK TEMİZLE": "AUTO-CLEAR NOTES",
	"HATAYI ANINDA GÖSTER": "SHOW MISTAKES AT ONCE",
	"AÇIK": "ON",
	"KAPALI": "OFF",
	# ── Künye ────────────────────────────────────────────────────────────
	"Motor: Godot Engine (MIT)": "Engine: Godot Engine (MIT)",
	"Bulmacaların tamamı bu oyunun üreticisiyle kuruldu ve tek çözümlü olduğu makineyle kanıtlandı.":
		"Every puzzle was built by this game's own generator and machine-proved to have exactly one solution.",
	"Yazı tipi ve sesler: ayrıntılar lisans dosyasında.":
		"Typeface and sounds: details in the licence file.",
	"İçerik paketi yüklenemedi:": "Content pack could not be loaded:",
	"— GİZLİLİK —": "— PRIVACY —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "This game collects NO personal data.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.": "No internet connection is used; there is no analytics.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.": "Your saves stay on your device and go when you delete the game.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Data controller: Umut Amal · Türkiye",
	"Müzik ve ses efektleri: Umuty (özgün)": "Music and sound effects: Umuty (original)",
},
"de": {
	"MOZAİK": "MOSAIK",
	"GÜNÜN MOZAİĞİ": "MOSAIK DES TAGES",
	"SÜRDÜR": "FORTSETZEN",
	"USTALIK": "MEISTERSCHAFT",
	"AYARLAR": "EINSTELLUNGEN",
	"KÜNYE": "IMPRESSUM",
	"KAPAT": "SCHLIESSEN",
	"VERİLERİ SIFIRLA": "DATEN LÖSCHEN",
	"EMİN MİSİN? DOKUN": "SICHER? NOCHMAL",
	"◄ GERİ": "◄ ZURÜCK",
	"SERİ": "SERIE",
	"gün": "Tage",
	"EN İYİ SERİ": "BESTE SERIE",
	"BUGÜN OYNANDI": "HEUTE GESPIELT",
	"%d/%d yıldız": "%d/%d Sterne",
	"bulmaca yok": "keine Rätsel",
	"KLASİK": "KLASSISCH",
	"PARÇALI": "JIGSAW",
	"KÖŞEGEN": "DIAGONAL",
	"KAFES": "KILLER",
	"SANDVİÇ": "SANDWICH",
	"HİPER": "HYPER",
	"ÇİFT-TEK": "GERADE-UNGERADE",
	"ARDIŞIK": "BENACHBART",
	"TERMOMETRE": "THERMO",
	"MERKEZ": "ZENTRUM",
	"MİNİ": "MINI",
	"DEV": "RIESE",
	"Her satır, sütun ve 3×3 kutu 1–9 rakamlarını birer kez içerir.":
		"Jede Zeile, Spalte und 3×3-Box enthält 1–9 genau einmal.",
	"Kutular yok; dokuz düzensiz bölge var. Her bölge 1–9'u birer kez içerir.":
		"Keine Boxen — neun unregelmäßige Regionen, jede mit 1–9.",
	"Klasik kurallara ek olarak iki köşegen de 1–9'u birer kez içerir.":
		"Zusätzlich enthalten beide Diagonalen 1–9 genau einmal.",
	"Kesikli kafeslerin toplamı verilir. Kafes içinde rakam tekrar etmez.":
		"Gestrichelte Käfige nennen ihre Summe; keine Ziffer doppelt.",
	"Kenardaki sayı, 1 ile 9 ARASINDA kalan hücrelerin toplamıdır.":
		"Die Zahl am Rand ist die Summe der Felder ZWISCHEN 1 und 9.",
	"Klasik kurallara ek olarak dört ek 3×3 bölge daha 1–9'u birer kez içerir.":
		"Vier zusätzliche 3×3-Regionen enthalten ebenfalls 1–9.",
	"İşaretli hücreler çift, halkalı hücreler tek rakam alır.":
		"Markierte Felder sind gerade, umringte ungerade.",
	"Noktalı komşular 1 fark eder. Noktasız komşular ETMEZ.":
		"Felder mit Punkt unterscheiden sich um 1 — ohne Punkt NICHT.",
	"Termometre boyunca rakamlar ampulden uca doğru artar.":
		"Entlang des Thermometers steigen die Ziffern an.",
	"Dokuz kutunun merkez hücresi de 1–9'u birer kez içerir.":
		"Die neun Box-Mittelfelder enthalten ebenfalls 1–9.",
	"6×6 ızgara, 3×2 kutular, 1–6 rakamları. Isınma turu.":
		"6×6-Gitter, 3×2-Boxen, Ziffern 1–6. Zum Aufwärmen.",
	"16×16 ızgara, 4×4 kutular, 1–9 ve A–G. Uzun oturum.":
		"16×16-Gitter, 4×4-Boxen, 1–9 und A–G. Für lange Sitzungen.",
	"KOLAY": "LEICHT",
	"ORTA": "MITTEL",
	"ZOR": "SCHWER",
	"UZMAN": "EXPERTE",
	"Yalnız tek aday yeter.": "Einzelkandidaten genügen.",
	"Gizli tek gerekir.": "Versteckte Einer nötig.",
	"Çift ve işaretçi teknikleri gerekir.": "Paare und Pointing nötig.",
	"Bu teknikler yetmez.": "Diese Techniken genügen nicht.",
	"KALEM": "STIFT",
	"KALEM ✓": "STIFT ✓",
	"OTO NOT": "AUTO-NOTIZ",
	"SİL": "LÖSCHEN",
	"GERİ AL": "ZURÜCK",
	"İPUCU": "TIPP",
	"DURAKLAT": "PAUSE",
	"DEVAM": "WEITER",
	"YENİDEN BAŞLA": "NEU STARTEN",
	"SALONA DÖN": "ZUR HALLE",
	"%d hata": "%d Fehler",
	"%d ipucu": "%d Tipps",
	"%d boş": "%d leer",
	"Bu hücrede tek bir rakam mümkün: TEK ADAY.":
		"Nur eine Ziffer passt hier: EINZELKANDIDAT.",
	"Bu grupta bu rakam yalnız burada olabilir: GİZLİ TEK.":
		"In dieser Gruppe passt die Ziffer nur hier: VERSTECKTE EINS.",
	"Önce %s tekniğiyle aday eledik.": "Zuerst mit %s ausgeschlossen.",
	"Mantık buraya kadar; bu rakamı açıyoruz.":
		"Weiter reicht die Logik nicht — Ziffer wird aufgedeckt.",
	"Tahtada hatalı bir rakam var; onu temizledik.":
		"Eine Ziffer ist falsch — sie wurde entfernt.",
	"çıplak çift": "nacktes Paar",
	"gizli çift": "verstecktes Paar",
	"işaretçi": "Pointing",
	"TAMAMLANDI": "GELÖST",
	"SÜRE": "ZEIT",
	"HATA": "FEHLER",
	"YENİ REKOR": "NEUER REKORD",
	"SIRADAKİ": "WEITER",
	"İLK KEZ": "ERSTES MAL",
	"SES": "TON",
	"MÜZİK": "MUSIK",
	"TİTREŞİM": "VIBRATION",
	"DİL": "SPRACHE",
	"NOTLARI OTOMATİK TEMİZLE": "NOTIZEN AUTOM. LÖSCHEN",
	"HATAYI ANINDA GÖSTER": "FEHLER SOFORT ZEIGEN",
	"AÇIK": "EIN",
	"KAPALI": "AUS",
	"Motor: Godot Engine (MIT)": "Engine: Godot Engine (MIT)",
	"Bulmacaların tamamı bu oyunun üreticisiyle kuruldu ve tek çözümlü olduğu makineyle kanıtlandı.":
		"Alle Rätsel stammen aus dem eigenen Generator und sind maschinell auf genau eine Lösung geprüft.",
	"Yazı tipi ve sesler: ayrıntılar lisans dosyasında.":
		"Schrift und Klänge: Details in der Lizenzdatei.",
	"İçerik paketi yüklenemedi:": "Inhaltspaket konnte nicht geladen werden:",
	"— GİZLİLİK —": "— DATENSCHUTZ —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "Dieses Spiel erhebt KEINE personenbezogenen Daten.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.": "Es wird keine Internetverbindung genutzt; keine Analyse.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.": "Spielstände bleiben auf dem Gerät und verschwinden beim Löschen.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Verantwortlicher: Umut Amal · Türkiye",
	"Müzik ve ses efektleri: Umuty (özgün)": "Musik und Soundeffekte: Umuty (eigen)",
},
"es": {
	"MOZAİK": "MOSAICO",
	"GÜNÜN MOZAİĞİ": "MOSAICO DEL DÍA",
	"SÜRDÜR": "CONTINUAR",
	"USTALIK": "MAESTRÍA",
	"AYARLAR": "AJUSTES",
	"KÜNYE": "CRÉDITOS",
	"KAPAT": "CERRAR",
	"VERİLERİ SIFIRLA": "BORRAR DATOS",
	"EMİN MİSİN? DOKUN": "¿SEGURO? TOCA OTRA VEZ",
	"◄ GERİ": "◄ ATRÁS",
	"SERİ": "RACHA",
	"gün": "días",
	"EN İYİ SERİ": "MEJOR RACHA",
	"BUGÜN OYNANDI": "JUGADO HOY",
	"%d/%d yıldız": "%d/%d estrellas",
	"bulmaca yok": "sin puzles",
	"KLASİK": "CLÁSICO",
	"PARÇALI": "JIGSAW",
	"KÖŞEGEN": "DIAGONAL",
	"KAFES": "KILLER",
	"SANDVİÇ": "SÁNDWICH",
	"HİPER": "HIPER",
	"ÇİFT-TEK": "PAR-IMPAR",
	"ARDIŞIK": "CONSECUTIVO",
	"TERMOMETRE": "TERMO",
	"MERKEZ": "CENTRO",
	"MİNİ": "MINI",
	"DEV": "GIGANTE",
	"Her satır, sütun ve 3×3 kutu 1–9 rakamlarını birer kez içerir.":
		"Cada fila, columna y caja 3×3 contiene 1–9 una sola vez.",
	"Kutular yok; dokuz düzensiz bölge var. Her bölge 1–9'u birer kez içerir.":
		"Sin cajas: nueve regiones irregulares, cada una con 1–9.",
	"Klasik kurallara ek olarak iki köşegen de 1–9'u birer kez içerir.":
		"Además, ambas diagonales contienen 1–9 una sola vez.",
	"Kesikli kafeslerin toplamı verilir. Kafes içinde rakam tekrar etmez.":
		"Las jaulas discontinuas dan su suma; sin dígitos repetidos.",
	"Kenardaki sayı, 1 ile 9 ARASINDA kalan hücrelerin toplamıdır.":
		"El número del borde suma las casillas ENTRE el 1 y el 9.",
	"Klasik kurallara ek olarak dört ek 3×3 bölge daha 1–9'u birer kez içerir.":
		"Cuatro regiones 3×3 extra también contienen 1–9.",
	"İşaretli hücreler çift, halkalı hücreler tek rakam alır.":
		"Las casillas marcadas son pares; las con anillo, impares.",
	"Noktalı komşular 1 fark eder. Noktasız komşular ETMEZ.":
		"Vecinas con punto difieren en 1; sin punto, NO.",
	"Termometre boyunca rakamlar ampulden uca doğru artar.":
		"Los dígitos crecen a lo largo del termómetro.",
	"Dokuz kutunun merkez hücresi de 1–9'u birer kez içerir.":
		"Los nueve centros de caja también contienen 1–9.",
	"6×6 ızgara, 3×2 kutular, 1–6 rakamları. Isınma turu.":
		"Rejilla 6×6, cajas 3×2, dígitos 1–6. Para calentar.",
	"16×16 ızgara, 4×4 kutular, 1–9 ve A–G. Uzun oturum.":
		"Rejilla 16×16, cajas 4×4, 1–9 y A–G. Sesión larga.",
	"KOLAY": "FÁCIL",
	"ORTA": "MEDIO",
	"ZOR": "DIFÍCIL",
	"UZMAN": "EXPERTO",
	"Yalnız tek aday yeter.": "Basta con candidatos únicos.",
	"Gizli tek gerekir.": "Hacen falta únicos ocultos.",
	"Çift ve işaretçi teknikleri gerekir.": "Hacen falta parejas y pointing.",
	"Bu teknikler yetmez.": "Esas técnicas no bastan.",
	"KALEM": "LÁPIZ",
	"KALEM ✓": "LÁPIZ ✓",
	"OTO NOT": "AUTO NOTA",
	"SİL": "BORRAR",
	"GERİ AL": "DESHACER",
	"İPUCU": "PISTA",
	"DURAKLAT": "PAUSA",
	"DEVAM": "SEGUIR",
	"YENİDEN BAŞLA": "REINICIAR",
	"SALONA DÖN": "AL VESTÍBULO",
	"%d hata": "%d errores",
	"%d ipucu": "%d pistas",
	"%d boş": "%d vacías",
	"Bu hücrede tek bir rakam mümkün: TEK ADAY.":
		"Solo cabe un dígito aquí: CANDIDATO ÚNICO.",
	"Bu grupta bu rakam yalnız burada olabilir: GİZLİ TEK.":
		"En este grupo el dígito solo cabe aquí: ÚNICO OCULTO.",
	"Önce %s tekniğiyle aday eledik.": "Primero eliminamos con %s.",
	"Mantık buraya kadar; bu rakamı açıyoruz.":
		"La lógica no llega más lejos: revelamos el dígito.",
	"Tahtada hatalı bir rakam var; onu temizledik.":
		"Hay un dígito erróneo en el tablero: lo hemos borrado.",
	"çıplak çift": "pareja desnuda",
	"gizli çift": "pareja oculta",
	"işaretçi": "pointing",
	"TAMAMLANDI": "RESUELTO",
	"SÜRE": "TIEMPO",
	"HATA": "ERRORES",
	"YENİ REKOR": "NUEVO RÉCORD",
	"SIRADAKİ": "SIGUIENTE",
	"İLK KEZ": "PRIMERA VEZ",
	"SES": "SONIDO",
	"MÜZİK": "MÚSICA",
	"TİTREŞİM": "VIBRACIÓN",
	"DİL": "IDIOMA",
	"NOTLARI OTOMATİK TEMİZLE": "BORRAR NOTAS AUTOM.",
	"HATAYI ANINDA GÖSTER": "MOSTRAR ERRORES YA",
	"AÇIK": "SÍ",
	"KAPALI": "NO",
	"Motor: Godot Engine (MIT)": "Motor: Godot Engine (MIT)",
	"Bulmacaların tamamı bu oyunun üreticisiyle kuruldu ve tek çözümlü olduğu makineyle kanıtlandı.":
		"Todos los puzles los creó el generador del juego y se probó por máquina que tienen una sola solución.",
	"Yazı tipi ve sesler: ayrıntılar lisans dosyasında.":
		"Tipografía y sonidos: detalles en el archivo de licencia.",
	"İçerik paketi yüklenemedi:": "No se pudo cargar el paquete de contenido:",
	"— GİZLİLİK —": "— PRIVACIDAD —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "Este juego NO recoge datos personales.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.": "No se usa conexión a internet; no hay analítica.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.": "Tus partidas se guardan solo en tu dispositivo y se borran con el juego.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Responsable de datos: Umut Amal · Türkiye",
	"Müzik ve ses efektleri: Umuty (özgün)": "Música y efectos de sonido: Umuty (originales)",
},
"fr": {
	"MOZAİK": "MOSAÏQUE",
	"GÜNÜN MOZAİĞİ": "MOSAÏQUE DU JOUR",
	"SÜRDÜR": "REPRENDRE",
	"USTALIK": "MAÎTRISE",
	"AYARLAR": "RÉGLAGES",
	"KÜNYE": "CRÉDITS",
	"KAPAT": "FERMER",
	"VERİLERİ SIFIRLA": "EFFACER LES DONNÉES",
	"EMİN MİSİN? DOKUN": "SÛR ? RETOUCHE",
	"◄ GERİ": "◄ RETOUR",
	"SERİ": "SÉRIE",
	"gün": "jours",
	"EN İYİ SERİ": "MEILLEURE SÉRIE",
	"BUGÜN OYNANDI": "JOUÉ AUJOURD'HUI",
	"%d/%d yıldız": "%d/%d étoiles",
	"bulmaca yok": "aucune grille",
	"KLASİK": "CLASSIQUE",
	"PARÇALI": "JIGSAW",
	"KÖŞEGEN": "DIAGONALE",
	"KAFES": "KILLER",
	"SANDVİÇ": "SANDWICH",
	"HİPER": "HYPER",
	"ÇİFT-TEK": "PAIR-IMPAIR",
	"ARDIŞIK": "CONSÉCUTIF",
	"TERMOMETRE": "THERMO",
	"MERKEZ": "CENTRE",
	"MİNİ": "MINI",
	"DEV": "GÉANT",
	"Her satır, sütun ve 3×3 kutu 1–9 rakamlarını birer kez içerir.":
		"Chaque ligne, colonne et boîte 3×3 contient 1–9 une seule fois.",
	"Kutular yok; dokuz düzensiz bölge var. Her bölge 1–9'u birer kez içerir.":
		"Pas de boîtes : neuf régions irrégulières, chacune avec 1–9.",
	"Klasik kurallara ek olarak iki köşegen de 1–9'u birer kez içerir.":
		"De plus, les deux diagonales contiennent 1–9 une seule fois.",
	"Kesikli kafeslerin toplamı verilir. Kafes içinde rakam tekrar etmez.":
		"Les cages en pointillés donnent leur somme ; pas de doublon.",
	"Kenardaki sayı, 1 ile 9 ARASINDA kalan hücrelerin toplamıdır.":
		"Le nombre en marge somme les cases ENTRE le 1 et le 9.",
	"Klasik kurallara ek olarak dört ek 3×3 bölge daha 1–9'u birer kez içerir.":
		"Quatre régions 3×3 supplémentaires contiennent aussi 1–9.",
	"İşaretli hücreler çift, halkalı hücreler tek rakam alır.":
		"Les cases marquées sont paires, les cases cerclées impaires.",
	"Noktalı komşular 1 fark eder. Noktasız komşular ETMEZ.":
		"Les voisines à point diffèrent de 1 ; sans point, NON.",
	"Termometre boyunca rakamlar ampulden uca doğru artar.":
		"Les chiffres croissent le long du thermomètre.",
	"Dokuz kutunun merkez hücresi de 1–9'u birer kez içerir.":
		"Les neuf centres de boîte contiennent aussi 1–9.",
	"6×6 ızgara, 3×2 kutular, 1–6 rakamları. Isınma turu.":
		"Grille 6×6, boîtes 3×2, chiffres 1–6. L'échauffement.",
	"16×16 ızgara, 4×4 kutular, 1–9 ve A–G. Uzun oturum.":
		"Grille 16×16, boîtes 4×4, 1–9 et A–G. Longue séance.",
	"KOLAY": "FACILE",
	"ORTA": "MOYEN",
	"ZOR": "DIFFICILE",
	"UZMAN": "EXPERT",
	"Yalnız tek aday yeter.": "Les candidats uniques suffisent.",
	"Gizli tek gerekir.": "Il faut des uniques cachés.",
	"Çift ve işaretçi teknikleri gerekir.": "Il faut paires et pointing.",
	"Bu teknikler yetmez.": "Ces techniques ne suffisent pas.",
	"KALEM": "CRAYON",
	"KALEM ✓": "CRAYON ✓",
	"OTO NOT": "AUTO-NOTE",
	"SİL": "EFFACER",
	"GERİ AL": "ANNULER",
	"İPUCU": "INDICE",
	"DURAKLAT": "PAUSE",
	"DEVAM": "REPRENDRE",
	"YENİDEN BAŞLA": "RECOMMENCER",
	"SALONA DÖN": "VERS LE HALL",
	"%d hata": "%d erreurs",
	"%d ipucu": "%d indices",
	"%d boş": "%d vides",
	"Bu hücrede tek bir rakam mümkün: TEK ADAY.":
		"Un seul chiffre convient ici : CANDIDAT UNIQUE.",
	"Bu grupta bu rakam yalnız burada olabilir: GİZLİ TEK.":
		"Dans ce groupe le chiffre ne va qu'ici : UNIQUE CACHÉ.",
	"Önce %s tekniğiyle aday eledik.": "D'abord éliminé avec %s.",
	"Mantık buraya kadar; bu rakamı açıyoruz.":
		"La logique s'arrête là : on révèle le chiffre.",
	"Tahtada hatalı bir rakam var; onu temizledik.":
		"Un chiffre est faux sur la grille : il a été effacé.",
	"çıplak çift": "paire nue",
	"gizli çift": "paire cachée",
	"işaretçi": "pointing",
	"TAMAMLANDI": "RÉSOLU",
	"SÜRE": "TEMPS",
	"HATA": "ERREURS",
	"YENİ REKOR": "NOUVEAU RECORD",
	"SIRADAKİ": "SUIVANT",
	"İLK KEZ": "PREMIÈRE FOIS",
	"SES": "SON",
	"MÜZİK": "MUSIQUE",
	"TİTREŞİM": "VIBRATION",
	"DİL": "LANGUE",
	"NOTLARI OTOMATİK TEMİZLE": "EFFACER NOTES AUTO",
	"HATAYI ANINDA GÖSTER": "MONTRER LES ERREURS",
	"AÇIK": "OUI",
	"KAPALI": "NON",
	"Motor: Godot Engine (MIT)": "Moteur : Godot Engine (MIT)",
	"Bulmacaların tamamı bu oyunun üreticisiyle kuruldu ve tek çözümlü olduğu makineyle kanıtlandı.":
		"Toutes les grilles viennent du générateur du jeu et il est prouvé par machine qu'elles ont une seule solution.",
	"Yazı tipi ve sesler: ayrıntılar lisans dosyasında.":
		"Police et sons : détails dans le fichier de licence.",
	"İçerik paketi yüklenemedi:": "Le pack de contenu n'a pas pu être chargé :",
	"— GİZLİLİK —": "— CONFIDENTIALITÉ —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.": "Ce jeu ne collecte AUCUNE donnée personnelle.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.": "Aucune connexion internet n'est utilisée ; pas d'analytique.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.": "Vos sauvegardes restent sur l'appareil et disparaissent avec le jeu.",
	"Veri sorumlusu: Umut Amal · Türkiye": "Responsable des données : Umut Amal · Türkiye",
	"Müzik ve ses efektleri: Umuty (özgün)": "Musique et effets sonores : Umuty (originaux)",
},
}

var locale := "tr"

const LOCALES := ["tr", "en", "de", "es", "fr"]
const LOCALE_NAMES := {"tr": "TÜRKÇE", "en": "ENGLISH", "de": "DEUTSCH",
	"es": "ESPAÑOL", "fr": "FRANÇAIS"}

## Varyant anahtarı → arayüz adı ve tek satır kuralı.
const VARYANT_AD := {
	"klasik": "KLASİK", "jigsaw": "PARÇALI", "kosegen": "KÖŞEGEN",
	"killer": "KAFES", "sandvic": "SANDVİÇ", "hiper": "HİPER",
	"cifttek": "ÇİFT-TEK", "ardisik": "ARDIŞIK", "termo": "TERMOMETRE",
	"merkez": "MERKEZ", "mini": "MİNİ", "dev": "DEV",
}
const VARYANT_KURAL := {
	"klasik": "Her satır, sütun ve 3×3 kutu 1–9 rakamlarını birer kez içerir.",
	"jigsaw": "Kutular yok; dokuz düzensiz bölge var. Her bölge 1–9'u birer kez içerir.",
	"kosegen": "Klasik kurallara ek olarak iki köşegen de 1–9'u birer kez içerir.",
	"killer": "Kesikli kafeslerin toplamı verilir. Kafes içinde rakam tekrar etmez.",
	"sandvic": "Kenardaki sayı, 1 ile 9 ARASINDA kalan hücrelerin toplamıdır.",
	"hiper": "Klasik kurallara ek olarak dört ek 3×3 bölge daha 1–9'u birer kez içerir.",
	"cifttek": "İşaretli hücreler çift, halkalı hücreler tek rakam alır.",
	"ardisik": "Noktalı komşular 1 fark eder. Noktasız komşular ETMEZ.",
	"termo": "Termometre boyunca rakamlar ampulden uca doğru artar.",
	"merkez": "Dokuz kutunun merkez hücresi de 1–9'u birer kez içerir.",
	"mini": "6×6 ızgara, 3×2 kutular, 1–6 rakamları. Isınma turu.",
	"dev": "16×16 ızgara, 4×4 kutular, 1–9 ve A–G. Uzun oturum.",
}
const ZORLUK_AD := {"kolay": "KOLAY", "orta": "ORTA", "zor": "ZOR", "uzman": "UZMAN"}
const ZORLUK_KURAL := {
	"kolay": "Yalnız tek aday yeter.",
	"orta": "Gizli tek gerekir.",
	"zor": "Çift ve işaretçi teknikleri gerekir.",
	"uzman": "Bu teknikler yetmez.",
}


func _ready() -> void:
	for code in LANGS:
		var t := Translation.new()
		t.locale = code
		var d: Dictionary = LANGS[code]
		for k in d:
			t.add_message(k, String(d[k]))
		TranslationServer.add_translation(t)
	# ⚠ "tr" KİMLİK ÇEVİRİSİ — künyesi dosya başında.
	var tr_t := Translation.new()
	tr_t.locale = "tr"
	for k2 in LANGS["en"]:
		tr_t.add_message(k2, k2)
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


## Varyantın arayüz adı (çevrilmiş).
func varyant_ad(v: String) -> String:
	return tr(String(VARYANT_AD.get(v, v.to_upper())))


func varyant_kural(v: String) -> String:
	var s := String(VARYANT_KURAL.get(v, ""))
	return tr(s) if not s.is_empty() else ""


func zorluk_ad(z: String) -> String:
	return tr(String(ZORLUK_AD.get(z, z.to_upper())))


func zorluk_kural(z: String) -> String:
	var s := String(ZORLUK_KURAL.get(z, ""))
	return tr(s) if not s.is_empty() else ""
