extends Node
## İLMEK — YERELLEŞTİRME (autoload "Loc").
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
## ⚠ "İlmek" ÇEVRİLMEZ: markanın kendisi. Anlamı (dokumanın en küçük
## birimi — halının düğümü) künye ekranında her dilde AÇIKLANIR.
##
## ⚠ KURAL CÜMLESİ EN ÖNEMLİ DİZE. "Bir sıra ancak üç ipliği de taşıyorsa
## gider" oyunun tek cümlesi; çevirisi yanlışsa oyun anlaşılmaz. Beş dilde
## de FİİL ETKEN ve cümle KISA olmalı.

const LOCALES := ["tr", "en", "de", "es", "fr"]
const LOCALE_NAMES := {
	"tr": "TÜRKÇE", "en": "ENGLISH", "de": "DEUTSCH",
	"es": "ESPAÑOL", "fr": "FRANÇAIS",
}

## İplik adları — arayüz rengi değil ADI söyler (renk körlüğü).
const IPLIK_AD := ["KIRMIZI İPLİK", "MAVİ İPLİK", "SARI İPLİK"]

const LANGS := {
"en": {
	# ── Salon ─────────────────────────────────────────────────────────────
	"SONSUZ": "ENDLESS",
	"GÜNLÜK": "DAILY",
	"BÖLÜM": "LEVELS",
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
	"Dokun, sürükle, dokumayı tamamla.":
		"Tap, drag, finish the weave.",
	# ── Oyun ──────────────────────────────────────────────────────────────
	"PUAN": "SCORE",
	"HAMLE": "MOVES",
	"DURAKLAT": "PAUSE",
	"DEVAM": "RESUME",
	"YENİDEN": "RESTART",
	"ÇIK": "QUIT",
	# ── Kural — EN ÖNEMLİ DİZELER ─────────────────────────────────────────
	"Bir sıra ancak üç ipliği de taşıyorsa gider.":
		"A line only clears if it carries all three threads.",
	"%s eksik": "%s missing",
	"KIRMIZI İPLİK": "RED THREAD",
	"MAVİ İPLİK": "BLUE THREAD",
	"SARI İPLİK": "YELLOW THREAD",
	# ── Bitiş ─────────────────────────────────────────────────────────────
	"TIKANDI": "NO MOVES LEFT",
	"Hiçbir parça sığmıyor.": "No piece fits anywhere.",
	"TEKRAR DENE": "TRY AGAIN",
	"YENİ REKOR": "NEW BEST",
	"%d sıra dokundu": "%d lines woven",
	# ── Ayarlar ───────────────────────────────────────────────────────────
	"SES": "SOUND",
	"MÜZİK": "MUSIC",
	"TİTREŞİM": "HAPTICS",
	"DİL": "LANGUAGE",
	"AÇIK": "ON",
	"KAPALI": "OFF",
	"IZGARA": "GRID",
	# ── Künye ─────────────────────────────────────────────────────────────
	"Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz.":
		"No ads. No in-app purchases. No data collected.",
	"İlmek: dokumanın en küçük birimi — halının düğümü.":
		"İlmek: the smallest unit of weaving — the knot in a carpet.",
	# ── Bölüm kipi ────────────────────────────────────────────────────────
	"TAMAMLANDI": "COMPLETE",
	"HEDEF": "GOAL",
	"KİLİTLİ": "LOCKED",
	"BÖLÜM %d": "LEVEL %d",
	"HAMLE BİTTİ": "OUT OF MOVES",
	"SONRAKİ": "NEXT",
	"%d / %d sıra": "%d / %d lines",
	"Tahta hazır. Kaç hamlede çözersin?": "The board is set. How few moves?",
	# ── Künye ve gizlilik ─────────────────────────────────────────────────
	"— GİZLİLİK —":
		"— PRIVACY —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.":
		"This game collects NO personal data.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"No internet connection is used; there is no analytics.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Your saves stay on your device and go when you delete the game.",
	"Veri sorumlusu: Umut Amal · Türkiye":
		"Data controller: Umut Amal · Türkiye",
	"Motor: Godot Engine (MIT)":
		"Engine: Godot Engine (MIT)",
	"Yazı tipi ve sesler: ayrıntılar lisans dosyasında.":
		"Typeface and sounds: details in the licence file.",
	"Müzik ve ses efektleri: Umuty (özgün)":
		"Music and sound effects: Umuty (original)",
	"Sekiz bölümün çözülebilirliği oyunun kendi modeliyle kanıtlandı.":
		"All eight levels are proven solvable by the game's own model.",
},
"de": {
	"SONSUZ": "ENDLOS",
	"GÜNLÜK": "TÄGLICH",
	"BÖLÜM": "LEVELS",
	"SÜRDÜR": "FORTSETZEN",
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
	"Dokun, sürükle, dokumayı tamamla.":
		"Tippen, ziehen, das Gewebe vollenden.",
	"PUAN": "PUNKTE",
	"HAMLE": "ZÜGE",
	"DURAKLAT": "PAUSE",
	"DEVAM": "WEITER",
	"YENİDEN": "NEU STARTEN",
	"ÇIK": "BEENDEN",
	"Bir sıra ancak üç ipliği de taşıyorsa gider.":
		"Eine Reihe verschwindet nur mit allen drei Fäden.",
	"%s eksik": "%s fehlt",
	"KIRMIZI İPLİK": "ROTER FADEN",
	"MAVİ İPLİK": "BLAUER FADEN",
	"SARI İPLİK": "GELBER FADEN",
	"TIKANDI": "KEIN ZUG MEHR",
	"Hiçbir parça sığmıyor.": "Kein Teil passt mehr.",
	"TEKRAR DENE": "NOCHMAL",
	"YENİ REKOR": "NEUER REKORD",
	"%d sıra dokundu": "%d Reihen gewebt",
	"SES": "TON",
	"MÜZİK": "MUSIK",
	"TİTREŞİM": "VIBRATION",
	"DİL": "SPRACHE",
	"AÇIK": "AN",
	"KAPALI": "AUS",
	"IZGARA": "GITTER",
	"Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz.":
		"Keine Werbung. Keine In-App-Käufe. Keine Datenerfassung.",
	"İlmek: dokumanın en küçük birimi — halının düğümü.":
		"İlmek: die kleinste Einheit des Webens — der Knoten im Teppich.",
	# ── Bölüm kipi ────────────────────────────────────────────────────────
	"TAMAMLANDI": "GESCHAFFT",
	"HEDEF": "ZIEL",
	"KİLİTLİ": "GESPERRT",
	"BÖLÜM %d": "LEVEL %d",
	"HAMLE BİTTİ": "KEINE ZÜGE MEHR",
	"SONRAKİ": "WEITER",
	"%d / %d sıra": "%d / %d Reihen",
	"Tahta hazır. Kaç hamlede çözersin?": "Das Brett steht. Mit wie wenigen Zügen?",
	# ── Künye ve gizlilik ─────────────────────────────────────────────────
	"— GİZLİLİK —":
		"— DATENSCHUTZ —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.":
		"Dieses Spiel erhebt KEINE personenbezogenen Daten.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"Es wird keine Internetverbindung genutzt; keine Analyse.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Spielstände bleiben auf dem Gerät und verschwinden beim Löschen.",
	"Veri sorumlusu: Umut Amal · Türkiye":
		"Verantwortlicher: Umut Amal · Türkiye",
	"Motor: Godot Engine (MIT)":
		"Engine: Godot Engine (MIT)",
	"Yazı tipi ve sesler: ayrıntılar lisans dosyasında.":
		"Schrift und Klänge: Details in der Lizenzdatei.",
	"Müzik ve ses efektleri: Umuty (özgün)":
		"Musik und Klänge: Umuty (eigene Produktion)",
	"Sekiz bölümün çözülebilirliği oyunun kendi modeliyle kanıtlandı.":
		"Alle acht Level sind durch das eigene Spielmodell als lösbar bewiesen.",
},
"es": {
	"SONSUZ": "SIN FIN",
	"GÜNLÜK": "DIARIO",
	"BÖLÜM": "NIVELES",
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
	"Dokun, sürükle, dokumayı tamamla.":
		"Toca, arrastra, completa el tejido.",
	"PUAN": "PUNTOS",
	"HAMLE": "JUGADAS",
	"DURAKLAT": "PAUSA",
	"DEVAM": "SEGUIR",
	"YENİDEN": "REINICIAR",
	"ÇIK": "SALIR",
	"Bir sıra ancak üç ipliği de taşıyorsa gider.":
		"Una línea solo se limpia si lleva los tres hilos.",
	"%s eksik": "falta %s",
	"KIRMIZI İPLİK": "HILO ROJO",
	"MAVİ İPLİK": "HILO AZUL",
	"SARI İPLİK": "HILO AMARILLO",
	"TIKANDI": "SIN JUGADAS",
	"Hiçbir parça sığmıyor.": "Ninguna pieza cabe.",
	"TEKRAR DENE": "REINTENTAR",
	"YENİ REKOR": "NUEVO RÉCORD",
	"%d sıra dokundu": "%d líneas tejidas",
	"SES": "SONIDO",
	"MÜZİK": "MÚSICA",
	"TİTREŞİM": "VIBRACIÓN",
	"DİL": "IDIOMA",
	"AÇIK": "SÍ",
	"KAPALI": "NO",
	"IZGARA": "TABLERO",
	"Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz.":
		"Sin anuncios. Sin compras. Sin recopilar datos.",
	"İlmek: dokumanın en küçük birimi — halının düğümü.":
		"İlmek: la unidad mínima del tejido — el nudo de la alfombra.",
	# ── Bölüm kipi ────────────────────────────────────────────────────────
	"TAMAMLANDI": "COMPLETADO",
	"HEDEF": "OBJETIVO",
	"KİLİTLİ": "BLOQUEADO",
	"BÖLÜM %d": "NIVEL %d",
	"HAMLE BİTTİ": "SIN MOVIMIENTOS",
	"SONRAKİ": "SIGUIENTE",
	"%d / %d sıra": "%d / %d líneas",
	"Tahta hazır. Kaç hamlede çözersin?": "El tablero está listo. ¿En cuántos movimientos?",
	# ── Künye ve gizlilik ─────────────────────────────────────────────────
	"— GİZLİLİK —":
		"— PRIVACIDAD —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.":
		"Este juego NO recoge datos personales.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"No se usa conexión a internet; no hay analítica.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Tus partidas se guardan solo en tu dispositivo y se borran con el juego.",
	"Veri sorumlusu: Umut Amal · Türkiye":
		"Responsable de datos: Umut Amal · Türkiye",
	"Motor: Godot Engine (MIT)":
		"Motor: Godot Engine (MIT)",
	"Yazı tipi ve sesler: ayrıntılar lisans dosyasında.":
		"Tipografía y sonidos: detalles en el archivo de licencia.",
	"Müzik ve ses efektleri: Umuty (özgün)":
		"Música y efectos de sonido: Umuty (originales)",
	"Sekiz bölümün çözülebilirliği oyunun kendi modeliyle kanıtlandı.":
		"Los ocho niveles están probados como resolubles por el propio modelo del juego.",
},
"fr": {
	"SONSUZ": "SANS FIN",
	"GÜNLÜK": "QUOTIDIEN",
	"BÖLÜM": "NIVEAUX",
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
	"Dokun, sürükle, dokumayı tamamla.":
		"Touche, glisse, termine le tissage.",
	"PUAN": "SCORE",
	"HAMLE": "COUPS",
	"DURAKLAT": "PAUSE",
	"DEVAM": "REPRENDRE",
	"YENİDEN": "RECOMMENCER",
	"ÇIK": "QUITTER",
	"Bir sıra ancak üç ipliği de taşıyorsa gider.":
		"Une ligne ne part que si elle porte les trois fils.",
	"%s eksik": "%s manque",
	"KIRMIZI İPLİK": "FIL ROUGE",
	"MAVİ İPLİK": "FIL BLEU",
	"SARI İPLİK": "FIL JAUNE",
	"TIKANDI": "AUCUN COUP",
	"Hiçbir parça sığmıyor.": "Aucune pièce ne rentre.",
	"TEKRAR DENE": "RÉESSAYER",
	"YENİ REKOR": "NOUVEAU RECORD",
	"%d sıra dokundu": "%d lignes tissées",
	"SES": "SON",
	"MÜZİK": "MUSIQUE",
	"TİTREŞİM": "VIBRATION",
	"DİL": "LANGUE",
	"AÇIK": "OUI",
	"KAPALI": "NON",
	"IZGARA": "GRILLE",
	"Reklam yok. Uygulama içi satın alma yok. Veri toplanmaz.":
		"Pas de pubs. Pas d'achats. Aucune donnée collectée.",
	"İlmek: dokumanın en küçük birimi — halının düğümü.":
		"İlmek : la plus petite unité du tissage — le nœud du tapis.",
	# ── Bölüm kipi ────────────────────────────────────────────────────────
	"TAMAMLANDI": "TERMINÉ",
	"HEDEF": "OBJECTIF",
	"KİLİTLİ": "VERROUILLÉ",
	"BÖLÜM %d": "NIVEAU %d",
	"HAMLE BİTTİ": "PLUS DE COUPS",
	"SONRAKİ": "SUIVANT",
	"%d / %d sıra": "%d / %d lignes",
	"Tahta hazır. Kaç hamlede çözersin?": "Le métier est prêt. En combien de coups ?",
	# ── Künye ve gizlilik ─────────────────────────────────────────────────
	"— GİZLİLİK —":
		"— CONFIDENTIALITÉ —",
	"Bu oyun HİÇBİR kişisel veri toplamaz.":
		"Ce jeu ne collecte AUCUNE donnée personnelle.",
	"İnternet bağlantısı kullanılmaz; analiz yoktur.":
		"Aucune connexion internet n'est utilisée ; pas d'analytique.",
	"Kayıtlarınız yalnız cihazınızda tutulur ve oyunu silince gider.":
		"Vos sauvegardes restent sur l'appareil et disparaissent avec le jeu.",
	"Veri sorumlusu: Umut Amal · Türkiye":
		"Responsable des données : Umut Amal · Türkiye",
	"Motor: Godot Engine (MIT)":
		"Moteur : Godot Engine (MIT)",
	"Yazı tipi ve sesler: ayrıntılar lisans dosyasında.":
		"Police et sons : détails dans le fichier de licence.",
	"Müzik ve ses efektleri: Umuty (özgün)":
		"Musique et sons : Umuty (originaux)",
	"Sekiz bölümün çözülebilirliği oyunun kendi modeliyle kanıtlandı.":
		"Les huit niveaux sont prouvés solubles par le modèle du jeu lui-même.",
},
}

var locale := "tr"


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


## İpliğin ADI — rengi değil. Renk körlüğünde tek taşıyıcı bu.
func iplik_ad(i: int) -> String:
	if i < 0 or i >= IPLIK_AD.size():
		return ""
	return tr(String(IPLIK_AD[i]))
