extends Node
## PAYANDA — YERELLEŞTİRME (autoload "Loc").
##
## Depo deseni: kaynak dil Türkçe, anahtar = Türkçe metnin KENDİSİ. Çevirisi
## olmayan dize Türkçe kalır.
##
## ⚠ TUZAK — "tr" İÇİN KİMLİK ÇEVİRİSİ ŞART: yalnız yabancı diller kayıtlıyken
## Godot, locale "tr" olsa bile geri-düşüşle başka bir dili uygular ve Türkçe
## kipte arayüz yabancı dilde çıkar (card-royale'de yaşandı).
##
## ⚠ TUZAK — BİÇİM BELİRTECİ: `%d`/`%s` sayısı ve SIRASI argümanla uyuşmazsa
## GDScript dizeyi HAM basar ve bozuk ekran referansa kaydedilir.
## `tools/qa/i18n.py` bunu denetler.
##
## ⚠ "Payanda" ÇEVRİLMEZ: markanın kendisi. Anlamı (yapıyı ayakta tutan
## destek) künye ekranında her dilde AÇIKLANIR — ad çevrilmeden anlamı
## aktarılmış olur.

const LANGS := {
"en": {
	# ── Salon ─────────────────────────────────────────────────────────────
	"SONSUZ": "ENDLESS",
	"HEDEFLİ": "GOALS",
	"GÜNLÜK": "DAILY",
	"SÜRDÜR": "CONTINUE",
	"AYARLAR": "SETTINGS",
	"KÜNYE": "CREDITS",
	"KAPAT": "CLOSE",
	"VERİLERİ SIFIRLA": "RESET DATA",
	"EMİN MİSİN? DOKUN": "SURE? TAP AGAIN",
	"◄ GERİ": "◄ BACK",
	"EN İYİ": "BEST",
	"BUGÜN OYNANDI": "PLAYED TODAY",
	"SERİ": "STREAK",
	"gün": "days",
	# ── Oyun ──────────────────────────────────────────────────────────────
	"KAT": "FLOORS",
	"ALAN": "AREA",
	"DENGE": "BALANCE",
	"KONUT": "HOMES",
	"ASANSÖR": "LIFTS",
	"SU": "WATER",
	"DURAKLAT": "PAUSE",
	"DEVAM": "RESUME",
	"YENİDEN": "RESTART",
	"ÇIK": "QUIT",
	"BIRAK": "DROP",
	# ── Çöküş ─────────────────────────────────────────────────────────────
	"DEVRİLDİ": "IT FELL",
	"Son kat %s birim kaydı.": "Last floor slipped %s units.",
	"Kesilen genişlik: %s": "Width lost: %s",
	"TEKRAR DENE": "TRY AGAIN",
	"YENİ REKOR": "NEW BEST",
	# ── Hedefli kip ───────────────────────────────────────────────────────
	"HEDEF": "GOAL",
	"%d kata çık": "Reach %d floors",
	"%s alan topla": "Collect %s area",
	"Dengeyi %d%% üstünde tut": "Keep balance above %d%%",
	"TAMAMLANDI": "COMPLETE",
	"KİLİTLİ": "LOCKED",
	# ── Ayarlar ───────────────────────────────────────────────────────────
	"SES": "SOUND",
	"MÜZİK": "MUSIC",
	"TİTREŞİM": "HAPTICS",
	"DİL": "LANGUAGE",
	"AÇIK": "ON",
	"KAPALI": "OFF",
	# ── Öğretici ──────────────────────────────────────────────────────────
	"Dokun ve katı bırak.": "Tap to drop the floor.",
	"Tam ortaya denk gelirse kule GENİŞ kalır.": "A centred drop keeps the tower WIDE.",
	"Üç işlevi dengele: pencereler yanar.": "Balance the three functions: the windows light up.",
	# ── Kat tipleri ───────────────────────────────────────────────────────
	"KAT_BETON": "CONCRETE",
	"KAT_AHSAP": "TIMBER",
	"KAT_CAM": "GLASS",
	"KAT_CELIK": "STEEL",
	"KAT_BAHCE": "GARDEN",
	"KAT_PANO": "BILLBOARD",
	"KAT_CATI": "PENTHOUSE",
	"KAT_DEPO": "WATER TANK",
	# ── Künye ─────────────────────────────────────────────────────────────
	"\"Payanda\" bir yapıyı ayakta tutan destektir.":
		"\"Payanda\" is the buttress that keeps a building standing.",
	"Tüm ses ve görseller bu depoda üretildi.":
		"All audio and visuals were produced in this repository.",
	# ── Gizlilik (KVKK md. 10: veri sorumlusunun KİMLİĞİ) ─────────────────
	# Anahtarlar sudoku-mozaik ve ilmek ile BİREBİR aynı; karşılıklar da
	# oradan geldi, yeniden çevrilmedi.
	"— GİZLİLİK —":
		"— PRIVACY —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.":
		"This game collects NO personal data.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"No internet connection is used; there is no analytics.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Your saves stay on your device and go when you delete the game.",
	"Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz.":
		"No ads. No in-app purchases. No data collected.",
	"Veri sorumlusu: Umut Amal · Türkiye":
		"Data controller: Umut Amal · Türkiye",
},
"de": {
	"SONSUZ": "ENDLOS",
	"HEDEFLİ": "ZIELE",
	"GÜNLÜK": "TÄGLICH",
	"SÜRDÜR": "WEITER",
	"AYARLAR": "EINSTELLUNGEN",
	"KÜNYE": "IMPRESSUM",
	"KAPAT": "SCHLIESSEN",
	"VERİLERİ SIFIRLA": "DATEN LÖSCHEN",
	"EMİN MİSİN? DOKUN": "SICHER? NOCHMAL",
	"◄ GERİ": "◄ ZURÜCK",
	"EN İYİ": "BESTE",
	"BUGÜN OYNANDI": "HEUTE GESPIELT",
	"SERİ": "SERIE",
	"gün": "Tage",
	"KAT": "ETAGEN",
	"ALAN": "FLÄCHE",
	"DENGE": "BALANCE",
	"KONUT": "WOHNEN",
	"ASANSÖR": "AUFZUG",
	"SU": "WASSER",
	"DURAKLAT": "PAUSE",
	"DEVAM": "FORTSETZEN",
	"YENİDEN": "NEU STARTEN",
	"ÇIK": "BEENDEN",
	"BIRAK": "ABWERFEN",
	"DEVRİLDİ": "EINGESTÜRZT",
	"Son kat %s birim kaydı.": "Letzte Etage rutschte %s Einheiten.",
	"Kesilen genişlik: %s": "Verlorene Breite: %s",
	"TEKRAR DENE": "NOCHMAL",
	"YENİ REKOR": "NEUER REKORD",
	"HEDEF": "ZIEL",
	"%d kata çık": "Erreiche %d Etagen",
	"%s alan topla": "Sammle %s Fläche",
	"Dengeyi %d%% üstünde tut": "Halte die Balance über %d%%",
	"TAMAMLANDI": "GESCHAFFT",
	"KİLİTLİ": "GESPERRT",
	"SES": "TON",
	"MÜZİK": "MUSIK",
	"TİTREŞİM": "VIBRATION",
	"DİL": "SPRACHE",
	"AÇIK": "AN",
	"KAPALI": "AUS",
	"Dokun ve katı bırak.": "Tippe, um die Etage abzuwerfen.",
	"Tam ortaya denk gelirse kule GENİŞ kalır.":
		"Mittig abgeworfen bleibt der Turm BREIT.",
	"Üç işlevi dengele: pencereler yanar.":
		"Bringe die drei Funktionen ins Gleichgewicht: die Fenster leuchten.",
	"KAT_BETON": "BETON",
	"KAT_AHSAP": "HOLZ",
	"KAT_CAM": "GLAS",
	"KAT_CELIK": "STAHL",
	"KAT_BAHCE": "GARTEN",
	"KAT_PANO": "PLAKAT",
	"KAT_CATI": "PENTHOUSE",
	"KAT_DEPO": "WASSERTANK",
	"\"Payanda\" bir yapıyı ayakta tutan destektir.":
		"\"Payanda\" ist der Strebepfeiler, der ein Gebäude stützt.",
	"Tüm ses ve görseller bu depoda üretildi.":
		"Alle Klänge und Grafiken entstanden in diesem Repository.",
	# ── Gizlilik (KVKK md. 10: veri sorumlusunun KİMLİĞİ) ─────────────────
	# Anahtarlar sudoku-mozaik ve ilmek ile BİREBİR aynı; karşılıklar da
	# oradan geldi, yeniden çevrilmedi.
	"— GİZLİLİK —":
		"— DATENSCHUTZ —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.":
		"Dieses Spiel erhebt KEINE personenbezogenen Daten.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"Es wird keine Internetverbindung genutzt; keine Analyse.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Spielstände bleiben auf dem Gerät und verschwinden beim Löschen.",
	"Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz.":
		"Keine Werbung. Keine In-App-Käufe. Keine Datenerfassung.",
	"Veri sorumlusu: Umut Amal · Türkiye":
		"Verantwortlicher: Umut Amal · Türkiye",
},
"es": {
	"SONSUZ": "INFINITO",
	"HEDEFLİ": "OBJETIVOS",
	"GÜNLÜK": "DIARIO",
	"SÜRDÜR": "CONTINUAR",
	"AYARLAR": "AJUSTES",
	"KÜNYE": "CRÉDITOS",
	"KAPAT": "CERRAR",
	"VERİLERİ SIFIRLA": "BORRAR DATOS",
	"EMİN MİSİN? DOKUN": "¿SEGURO? TOCA OTRA VEZ",
	"◄ GERİ": "◄ ATRÁS",
	"EN İYİ": "MEJOR",
	"BUGÜN OYNANDI": "JUGADO HOY",
	"SERİ": "RACHA",
	"gün": "días",
	"KAT": "PISOS",
	"ALAN": "ÁREA",
	"DENGE": "EQUILIBRIO",
	"KONUT": "VIVIENDA",
	"ASANSÖR": "ASCENSOR",
	"SU": "AGUA",
	"DURAKLAT": "PAUSA",
	"DEVAM": "REANUDAR",
	"YENİDEN": "REINICIAR",
	"ÇIK": "SALIR",
	"BIRAK": "SOLTAR",
	"DEVRİLDİ": "SE DERRUMBÓ",
	"Son kat %s birim kaydı.": "El último piso se desplazó %s unidades.",
	"Kesilen genişlik: %s": "Anchura perdida: %s",
	"TEKRAR DENE": "REINTENTAR",
	"YENİ REKOR": "NUEVO RÉCORD",
	"HEDEF": "OBJETIVO",
	"%d kata çık": "Alcanza %d pisos",
	"%s alan topla": "Reúne %s de área",
	"Dengeyi %d%% üstünde tut": "Mantén el equilibrio sobre %d%%",
	"TAMAMLANDI": "COMPLETADO",
	"KİLİTLİ": "BLOQUEADO",
	"SES": "SONIDO",
	"MÜZİK": "MÚSICA",
	"TİTREŞİM": "VIBRACIÓN",
	"DİL": "IDIOMA",
	"AÇIK": "SÍ",
	"KAPALI": "NO",
	"Dokun ve katı bırak.": "Toca para soltar el piso.",
	"Tam ortaya denk gelirse kule GENİŞ kalır.":
		"Soltar en el centro mantiene la torre ANCHA.",
	"Üç işlevi dengele: pencereler yanar.":
		"Equilibra las tres funciones: las ventanas se encienden.",
	"KAT_BETON": "HORMIGÓN",
	"KAT_AHSAP": "MADERA",
	"KAT_CAM": "CRISTAL",
	"KAT_CELIK": "ACERO",
	"KAT_BAHCE": "JARDÍN",
	"KAT_PANO": "CARTEL",
	"KAT_CATI": "ÁTICO",
	"KAT_DEPO": "DEPÓSITO",
	"\"Payanda\" bir yapıyı ayakta tutan destektir.":
		"\"Payanda\" es el contrafuerte que sostiene un edificio.",
	"Tüm ses ve görseller bu depoda üretildi.":
		"Todo el audio y los gráficos se crearon en este repositorio.",
	# ── Gizlilik (KVKK md. 10: veri sorumlusunun KİMLİĞİ) ─────────────────
	# Anahtarlar sudoku-mozaik ve ilmek ile BİREBİR aynı; karşılıklar da
	# oradan geldi, yeniden çevrilmedi.
	"— GİZLİLİK —":
		"— PRIVACIDAD —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.":
		"Este juego NO recoge datos personales.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"No se usa conexión a internet; no hay analítica.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Tus partidas se guardan solo en tu dispositivo y se borran con el juego.",
	"Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz.":
		"Sin anuncios. Sin compras. Sin recopilar datos.",
	"Veri sorumlusu: Umut Amal · Türkiye":
		"Responsable de datos: Umut Amal · Türkiye",
},
"fr": {
	"SONSUZ": "INFINI",
	"HEDEFLİ": "OBJECTIFS",
	"GÜNLÜK": "QUOTIDIEN",
	"SÜRDÜR": "CONTINUER",
	"AYARLAR": "RÉGLAGES",
	"KÜNYE": "CRÉDITS",
	"KAPAT": "FERMER",
	"VERİLERİ SIFIRLA": "EFFACER LES DONNÉES",
	"EMİN MİSİN? DOKUN": "SÛR ? RETOUCHE",
	"◄ GERİ": "◄ RETOUR",
	"EN İYİ": "MEILLEUR",
	"BUGÜN OYNANDI": "JOUÉ AUJOURD'HUI",
	"SERİ": "SÉRIE",
	"gün": "jours",
	"KAT": "ÉTAGES",
	"ALAN": "SURFACE",
	"DENGE": "ÉQUILIBRE",
	"KONUT": "LOGEMENT",
	"ASANSÖR": "ASCENSEUR",
	"SU": "EAU",
	"DURAKLAT": "PAUSE",
	"DEVAM": "REPRENDRE",
	"YENİDEN": "RECOMMENCER",
	"ÇIK": "QUITTER",
	"BIRAK": "LÂCHER",
	"DEVRİLDİ": "EFFONDRÉ",
	"Son kat %s birim kaydı.": "Le dernier étage a glissé de %s unités.",
	"Kesilen genişlik: %s": "Largeur perdue : %s",
	"TEKRAR DENE": "RÉESSAYER",
	"YENİ REKOR": "NOUVEAU RECORD",
	"HEDEF": "OBJECTIF",
	"%d kata çık": "Atteins %d étages",
	"%s alan topla": "Accumule %s de surface",
	"Dengeyi %d%% üstünde tut": "Garde l'équilibre au-dessus de %d%%",
	"TAMAMLANDI": "TERMINÉ",
	"KİLİTLİ": "VERROUILLÉ",
	"SES": "SON",
	"MÜZİK": "MUSIQUE",
	"TİTREŞİM": "VIBRATION",
	"DİL": "LANGUE",
	"AÇIK": "OUI",
	"KAPALI": "NON",
	"Dokun ve katı bırak.": "Touche pour lâcher l'étage.",
	"Tam ortaya denk gelirse kule GENİŞ kalır.":
		"Un lâcher centré garde la tour LARGE.",
	"Üç işlevi dengele: pencereler yanar.":
		"Équilibre les trois fonctions : les fenêtres s'allument.",
	"KAT_BETON": "BÉTON",
	"KAT_AHSAP": "BOIS",
	"KAT_CAM": "VERRE",
	"KAT_CELIK": "ACIER",
	"KAT_BAHCE": "JARDIN",
	"KAT_PANO": "PANNEAU",
	"KAT_CATI": "PENTHOUSE",
	"KAT_DEPO": "RÉSERVOIR",
	"\"Payanda\" bir yapıyı ayakta tutan destektir.":
		"« Payanda » est le contrefort qui soutient un bâtiment.",
	"Tüm ses ve görseller bu depoda üretildi.":
		"Tous les sons et visuels ont été produits dans ce dépôt.",
	# ── Gizlilik (KVKK md. 10: veri sorumlusunun KİMLİĞİ) ─────────────────
	# Anahtarlar sudoku-mozaik ve ilmek ile BİREBİR aynı; karşılıklar da
	# oradan geldi, yeniden çevrilmedi.
	"— GİZLİLİK —":
		"— CONFIDENTIALITÉ —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.":
		"Ce jeu ne collecte AUCUNE donnée personnelle.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"Aucune connexion internet n'est utilisée ; pas d'analytique.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Vos sauvegardes restent sur l'appareil et disparaissent avec le jeu.",
	"Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz.":
		"Pas de pubs. Pas d'achats. Aucune donnée collectée.",
	"Veri sorumlusu: Umut Amal · Türkiye":
		"Responsable des données : Umut Amal · Türkiye",
},
}

var locale := "tr"

const LOCALES := ["tr", "en", "de", "es", "fr"]
const LOCALE_NAMES := {"tr": "TÜRKÇE", "en": "ENGLISH", "de": "DEUTSCH",
	"es": "ESPAÑOL", "fr": "FRANÇAIS"}

## İşlev anahtarı → arayüz adı.
const ISLEV_AD := ["KONUT", "ASANSÖR", "SU"]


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


func islev_ad(i: int) -> String:
	if i < 0 or i >= ISLEV_AD.size():
		return ""
	return tr(String(ISLEV_AD[i]))


func kat_ad(tip: int) -> String:
	if tip < 0 or tip >= PayandaKat.ANAHTAR.size():
		return ""
	return tr(String(PayandaKat.ANAHTAR[tip]))
