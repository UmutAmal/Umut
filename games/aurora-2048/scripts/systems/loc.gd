extends Node
## Aurora 2048 — YERELLEŞTİRME (autoload "Loc").
##
## Card Royale'deki desenle aynı: KAYNAK DİL TÜRKÇE, anahtarlar Türkçe dizelerin KENDİSİ
## (`tr("YENİ")` yeterli — 500 çağrı yerini yeniden adlandırmaya gerek yok). Çevirisi olmayan
## dize İngilizce modda Türkçe kalır (zarif bozulma).
##
## TUZAK (Card Royale'de yakalandı, burada baştan doğru): yalnız "en" çevirisi kayıtlıyken
## Godot locale "tr" olsa bile GERİ-DÜŞÜŞLE "en"i uygular → Türkçe modda arayüz İngilizce
## çıkar. Bu yüzden "tr" için de KİMLİK çevirisi (anahtar→anahtar) kaydedilir.

const LANGS := {
"en": {
	# başlık + HUD
	"SKOR": "SCORE", "EN İYİ": "BEST", "YENİ": "NEW", "GERİ": "UNDO",
	"MOD": "MODE", "TEMA": "THEME", "SES": "SOUND", "İSTATİSTİK": "STATS",
	"PARMAĞINI KAYDIR": "SWIPE TO PLAY", "REKOR!": "RECORD!", "COMBO ×%d": "COMBO ×%d",
	# modlar
	"KLASİK 4×4": "CLASSIC 4×4", "MİNİ 3×3": "MINI 3×3", "BÜYÜK 5×5": "BIG 5×5",
	"ZAMANA KARŞI": "TIME ATTACK", "ENGELLİ 4×4": "BLOCKED 4×4", "OYUN MODU": "GAME MODE",
	# sonuç / modal
	"OYUN BİTTİ": "GAME OVER", "DEVAM ET": "CONTINUE", "KAPAT": "CLOSE",
	"YENİDEN": "RESTART", "TEKRAR": "RETRY",
	"Muhteşem — hedefe ulaştın!": "Brilliant — you reached the goal!",
	"SÜRE DOLDU": "TIME UP",
	# istatistik + başarımlar
	"BAŞARIMLAR": "ACHIEVEMENTS", "Kazanma": "Wins", "Oynanan el": "Games played",
	"Toplam hamle": "Total moves",
	"Toplam birleşme": "Total merges",
	"%d gün": "%d days",
	"En yüksek taş": "Highest tile", "Günlük seri": "Daily streak",
	"En iyi: %d": "Best: %d", "Bir el kazan": "Win a game",
	"512 taşına ulaş": "Reach the 512 tile", "2048 taşına ulaş": "Reach the 2048 tile",
	"500 birleşme yap": "Make 500 merges", "7 gün seri yap": "Keep a 7-day streak",
	"Tüm temaları aç": "Unlock every theme",
	"Rekor 4×4": "Best 4×4", "Rekor 3×3": "Best 3×3", "Rekor 5×5": "Best 5×5",
	"Bugün %d taşına ulaş": "Reach the %d tile today",
	"Bugün %d birleşme yap": "Make %d merges today",
	"GÜNLÜK TAMAM!  %d GÜN": "DAILY DONE!  %d DAYS",
	# künye (TERİM: 'kredi' finansal; jeneriğin Türkçesi KÜNYE)
	"KÜNYE": "CREDITS", "DİL": "LANGUAGE",
	# denetimde eklendi: kodda görünen ama sözlükte olmayan metinler
	"TEMA SEÇ": "PICK A THEME", "YENİ OYUN": "NEW GAME", "Şeker": "Candy", "Skor: %d   ·   En iyi: %d": "Score: %d   ·   Best: %d",
	# tema adları
	"Aurora": "Aurora", "Okyanus": "Ocean", "Orman": "Forest", "Günbatımı": "Sunset",
	"Lav": "Lava", "Buz": "Ice", "Neon": "Neon", "Oniks": "Onyx", "Altın": "Gold",
	"Prizma": "Prism",
	# künye gövdesi — satır satır çevrilir
	"MÜZİK": "MUSIC", "CC-BY 4.0 lisansı ile": "licensed under CC-BY 4.0", "SES EFEKTLERİ": "SOUND EFFECTS", "YAZI TİPLERİ": "FONTS", "OYUN KODU VE GÖRSELLERİ": "GAME CODE AND VISUALS", "© Umuty — %100 özgün": "© Umuty — 100% original",
	"MOTOR": "ENGINE", "Parçalar oyun için kırpılmış/döngülenmiştir.": "Tracks were trimmed/looped for this game.",
	# ── yeni modlar + gizlilik (2026-08-22) ──
	"SERT 4×4": "HARD 4×4",
	"ZİNCİR 4×4": "CHAIN 4×4",
	"SAYILI HAMLE": "MOVE BUDGET",
	"SERT MOD: geri alma yok": "HARD MODE: no undo",
	"ZİNCİR %d — yeni hedef %d": "CHAIN %d — new goal %d",
	"HAMLE BİTTİ": "OUT OF MOVES",
	"GİZLİLİK": "PRIVACY",
	"Hesap yok, analitik yok, reklam SDK'sı yok.": "No accounts, no analytics, no ad SDKs.",
	"Skorun ve ayarların yalnızca cihazında saklanır.": "Your score and settings stay only on your device.",
	# ── SES VE TİTREŞİM AYARLARI (2026-10-31) ─────────────────────────────
	# "MÜZİK" ve "SES EFEKTLERİ" zaten yukarıda var (krediler bölümünde
	# kullanılıyor); ayarlar ekranı AYNI anahtarları yeniden kullanıyor.
	# Aşağıdaki dördünün karşılıkları card-royale loc.gd'den AYNEN alındı:
	# aynı ayar iki oyunda farklı çevrilirse oyuncu iki ayrı şey sanır.
	"AYARLAR": "SETTINGS", "TİTREŞİM": "VIBRATION",
	"AÇIK": "ON", "KAPALI": "OFF",
	"SESSİZ":
		"MUTED",
	"© Umuty — özgün, kod ile bestelendi.": "© Umuty — original, composed in code.",
	"VERİLERİ SIFIRLA": "RESET DATA",
	"EMİN MİSİN? DOKUN": "SURE? TAP AGAIN",
},
"de": {
	"SKOR": "PUNKTE",
	"EN İYİ": "BESTE",
	"YENİ": "NEU",
	"GERİ": "ZURÜCK",
	"MOD": "MODUS",
	"TEMA": "THEMA",
	"SES": "TON",
	"İSTATİSTİK": "STATISTIK",
	"PARMAĞINI KAYDIR": "WISCHEN ZUM SPIELEN",
	"REKOR!": "REKORD!",
	"COMBO ×%d": "COMBO ×%d",
	"KLASİK 4×4": "KLASSISCH 4×4",
	"MİNİ 3×3": "MINI 3×3",
	"BÜYÜK 5×5": "GROSS 5×5",
	"ZAMANA KARŞI": "ZEITRENNEN",
	"ENGELLİ 4×4": "BLOCKIERT 4×4",
	"OYUN MODU": "SPIELMODUS",
	"OYUN BİTTİ": "SPIEL VORBEI",
	"DEVAM ET": "WEITER",
	"KAPAT": "SCHLIESSEN",
	"YENİDEN": "NEU STARTEN",
	"TEKRAR": "NOCHMAL",
	"Muhteşem — hedefe ulaştın!": "Großartig — Ziel erreicht!",
	"SÜRE DOLDU": "ZEIT UM",
	"BAŞARIMLAR": "ERFOLGE",
	"Kazanma": "Siege",
	"Oynanan el": "Gespielte Runden",
	"Toplam hamle": "Züge gesamt",
	"Toplam birleşme": "Verschmelzungen gesamt",
	"%d gün": "%d Tage",
	"En yüksek taş": "Höchster Stein",
	"Günlük seri": "Tagesserie",
	"En iyi: %d": "Beste: %d",
	"Bir el kazan": "Gewinne eine Runde",
	"512 taşına ulaş": "Erreiche den 512er-Stein",
	"2048 taşına ulaş": "Erreiche den 2048er-Stein",
	"500 birleşme yap": "Führe 500 Verschmelzungen aus",
	"7 gün seri yap": "Halte eine 7-Tage-Serie",
	"Tüm temaları aç": "Schalte alle Themen frei",
	"Rekor 4×4": "Beste 4×4",
	"Rekor 3×3": "Beste 3×3",
	"Rekor 5×5": "Beste 5×5",
	"Bugün %d taşına ulaş": "Erreiche heute den %der-Stein",
	"Bugün %d birleşme yap": "Führe heute %d Verschmelzungen aus",
	"GÜNLÜK TAMAM!  %d GÜN": "TAGESZIEL ERREICHT!  %d TAGE",
	"KÜNYE": "MITWIRKENDE",
	"DİL": "SPRACHE",
	"TEMA SEÇ": "THEMA WÄHLEN",
	"YENİ OYUN": "NEUES SPIEL",
	"Şeker": "Bonbon",
	"Skor: %d   ·   En iyi: %d": "Punkte: %d   ·   Beste: %d",
	"Aurora": "Aurora",
	"Okyanus": "Ozean",
	"Orman": "Wald",
	"Günbatımı": "Sonnenuntergang",
	"Lav": "Lava",
	"Buz": "Eis",
	"Neon": "Neon",
	"Oniks": "Onyx",
	"Altın": "Gold",
	"Prizma": "Prisma",
	"MÜZİK": "MUSIK",
	"MOTOR": "ENGINE", "Parçalar oyun için kırpılmış/döngülenmiştir.": "Die Titel wurden für das Spiel gekürzt/geloopt.",
	"CC-BY 4.0 lisansı ile": "lizenziert unter CC-BY 4.0",
	"SES EFEKTLERİ": "SOUNDEFFEKTE",
	"YAZI TİPLERİ": "SCHRIFTARTEN",
	"OYUN KODU VE GÖRSELLERİ": "SPIELCODE UND GRAFIK",
	"© Umuty — %100 özgün": "© Umuty — 100% original",
	# ── yeni modlar + gizlilik (2026-08-22) ──
	"SERT 4×4": "HART 4×4",
	"ZİNCİR 4×4": "KETTE 4×4",
	"SAYILI HAMLE": "ZUGBUDGET",
	"SERT MOD: geri alma yok": "HART-MODUS: kein Rückgängig",
	"ZİNCİR %d — yeni hedef %d": "KETTE %d — neues Ziel %d",
	"HAMLE BİTTİ": "KEINE ZÜGE MEHR",
	"GİZLİLİK": "DATENSCHUTZ",
	"Hesap yok, analitik yok, reklam SDK'sı yok.": "Keine Konten, keine Analytik, keine Werbe-SDKs.",
	"Skorun ve ayarların yalnızca cihazında saklanır.": "Punktzahl und Einstellungen bleiben nur auf deinem Gerät.",
	# ── ses ve titreşim ayarları (2026-10-31) — karşılıklar card-royale'den ──
	"AYARLAR": "EINSTELLUNGEN",
	"TİTREŞİM": "VIBRATION",
	"AÇIK": "AN",
	"KAPALI": "AUS",
	"SESSİZ":
		"STUMM",
	"© Umuty — özgün, kod ile bestelendi.": "© Umuty — original, im Code komponiert.",
	"VERİLERİ SIFIRLA": "DATEN LÖSCHEN",
	"EMİN MİSİN? DOKUN": "SICHER? NOCHMAL",
},
"es": {
	"SKOR": "PUNTOS",
	"EN İYİ": "MEJOR",
	"YENİ": "NUEVO",
	"GERİ": "DESHACER",
	"MOD": "MODO",
	"TEMA": "TEMA",
	"SES": "SONIDO",
	"İSTATİSTİK": "ESTADÍSTICAS",
	"PARMAĞINI KAYDIR": "DESLIZA PARA JUGAR",
	"REKOR!": "¡RÉCORD!",
	"COMBO ×%d": "COMBO ×%d",
	"KLASİK 4×4": "CLÁSICO 4×4",
	"MİNİ 3×3": "MINI 3×3",
	"BÜYÜK 5×5": "GRANDE 5×5",
	"ZAMANA KARŞI": "CONTRARRELOJ",
	"ENGELLİ 4×4": "BLOQUEADO 4×4",
	"OYUN MODU": "MODO DE JUEGO",
	"OYUN BİTTİ": "FIN DE LA PARTIDA",
	"DEVAM ET": "CONTINUAR",
	"KAPAT": "CERRAR",
	"YENİDEN": "REINICIAR",
	"TEKRAR": "OTRA VEZ",
	"Muhteşem — hedefe ulaştın!": "¡Brillante — alcanzaste la meta!",
	"SÜRE DOLDU": "TIEMPO AGOTADO",
	"BAŞARIMLAR": "LOGROS",
	"Kazanma": "Victorias",
	"Oynanan el": "Partidas jugadas",
	"Toplam hamle": "Movimientos totales",
	"Toplam birleşme": "Fusiones totales",
	"%d gün": "%d días",
	"En yüksek taş": "Ficha más alta",
	"Günlük seri": "Racha diaria",
	"En iyi: %d": "Mejor: %d",
	"Bir el kazan": "Gana una partida",
	"512 taşına ulaş": "Alcanza la ficha 512",
	"2048 taşına ulaş": "Alcanza la ficha 2048",
	"500 birleşme yap": "Haz 500 fusiones",
	"7 gün seri yap": "Mantén una racha de 7 días",
	"Tüm temaları aç": "Desbloquea todos los temas",
	"Rekor 4×4": "Mejor 4×4",
	"Rekor 3×3": "Mejor 3×3",
	"Rekor 5×5": "Mejor 5×5",
	"Bugün %d taşına ulaş": "Alcanza hoy la ficha %d",
	"Bugün %d birleşme yap": "Haz hoy %d fusiones",
	"GÜNLÜK TAMAM!  %d GÜN": "¡DIARIO COMPLETADO!  %d DÍAS",
	"KÜNYE": "CRÉDITOS",
	"DİL": "IDIOMA",
	"TEMA SEÇ": "ELIGE UN TEMA",
	"YENİ OYUN": "NUEVA PARTIDA",
	"Şeker": "Caramelo",
	"Skor: %d   ·   En iyi: %d": "Puntos: %d   ·   Mejor: %d",
	"Aurora": "Aurora",
	"Okyanus": "Océano",
	"Orman": "Bosque",
	"Günbatımı": "Atardecer",
	"Lav": "Lava",
	"Buz": "Hielo",
	"Neon": "Neón",
	"Oniks": "Ónix",
	"Altın": "Oro",
	"Prizma": "Prisma",
	"MÜZİK": "MÚSICA",
	"MOTOR": "MOTOR", "Parçalar oyun için kırpılmış/döngülenmiştir.": "Las pistas se recortaron/pusieron en bucle para el juego.",
	"CC-BY 4.0 lisansı ile": "con licencia CC-BY 4.0",
	"SES EFEKTLERİ": "EFECTOS DE SONIDO",
	"YAZI TİPLERİ": "TIPOGRAFÍAS",
	"OYUN KODU VE GÖRSELLERİ": "CÓDIGO Y GRÁFICOS DEL JUEGO",
	"© Umuty — %100 özgün": "© Umuty — 100% original",
	# ── yeni modlar + gizlilik (2026-08-22) ──
	"SERT 4×4": "DIFÍCIL 4×4",
	"ZİNCİR 4×4": "CADENA 4×4",
	"SAYILI HAMLE": "MOVIMIENTOS CONTADOS",
	"SERT MOD: geri alma yok": "MODO DIFÍCIL: sin deshacer",
	"ZİNCİR %d — yeni hedef %d": "CADENA %d — nueva meta %d",
	"HAMLE BİTTİ": "SIN MOVIMIENTOS",
	"GİZLİLİK": "PRIVACIDAD",
	"Hesap yok, analitik yok, reklam SDK'sı yok.": "Sin cuentas, sin analítica, sin SDK de anuncios.",
	"Skorun ve ayarların yalnızca cihazında saklanır.": "Tu puntuación y ajustes se quedan solo en tu dispositivo.",
	# ── ses ve titreşim ayarları (2026-10-31) — karşılıklar card-royale'den ──
	"AYARLAR": "AJUSTES",
	"TİTREŞİM": "VIBRACIÓN",
	"AÇIK": "SÍ",
	"KAPALI": "NO",
	"SESSİZ":
		"SILENCIO",
	"© Umuty — özgün, kod ile bestelendi.": "© Umuty — original, compuesta en código.",
	"VERİLERİ SIFIRLA": "BORRAR DATOS",
	"EMİN MİSİN? DOKUN": "¿SEGURO? TOCA OTRA VEZ",
},
"fr": {
	"SKOR": "SCORE",
	"EN İYİ": "MEILLEUR",
	"YENİ": "NOUVEAU",
	"GERİ": "ANNULER",
	"MOD": "MODE",
	"TEMA": "THÈME",
	"SES": "SON",
	"İSTATİSTİK": "STATISTIQUES",
	"PARMAĞINI KAYDIR": "GLISSE POUR JOUER",
	"REKOR!": "RECORD !",
	"COMBO ×%d": "COMBO ×%d",
	"KLASİK 4×4": "CLASSIQUE 4×4",
	"MİNİ 3×3": "MINI 3×3",
	"BÜYÜK 5×5": "GRAND 5×5",
	"ZAMANA KARŞI": "CONTRE LA MONTRE",
	"ENGELLİ 4×4": "BLOQUÉ 4×4",
	"OYUN MODU": "MODE DE JEU",
	"OYUN BİTTİ": "PARTIE TERMINÉE",
	"DEVAM ET": "CONTINUER",
	"KAPAT": "FERMER",
	"YENİDEN": "RECOMMENCER",
	"TEKRAR": "ENCORE",
	"Muhteşem — hedefe ulaştın!": "Brillant — objectif atteint !",
	"SÜRE DOLDU": "TEMPS ÉCOULÉ",
	"BAŞARIMLAR": "SUCCÈS",
	"Kazanma": "Victoires",
	"Oynanan el": "Parties jouées",
	"Toplam hamle": "Coups au total",
	"Toplam birleşme": "Fusions au total",
	"%d gün": "%d jours",
	"En yüksek taş": "Tuile la plus haute",
	"Günlük seri": "Série quotidienne",
	"En iyi: %d": "Meilleur : %d",
	"Bir el kazan": "Gagne une partie",
	"512 taşına ulaş": "Atteins la tuile 512",
	"2048 taşına ulaş": "Atteins la tuile 2048",
	"500 birleşme yap": "Réalise 500 fusions",
	"7 gün seri yap": "Tiens une série de 7 jours",
	"Tüm temaları aç": "Débloque tous les thèmes",
	"Rekor 4×4": "Meilleur 4×4",
	"Rekor 3×3": "Meilleur 3×3",
	"Rekor 5×5": "Meilleur 5×5",
	"Bugün %d taşına ulaş": "Atteins aujourd'hui la tuile %d",
	"Bugün %d birleşme yap": "Réalise %d fusions aujourd'hui",
	"GÜNLÜK TAMAM!  %d GÜN": "DÉFI DU JOUR RÉUSSI !  %d JOURS",
	"KÜNYE": "CRÉDITS",
	"DİL": "LANGUE",
	"TEMA SEÇ": "CHOISIR UN THÈME",
	"YENİ OYUN": "NOUVELLE PARTIE",
	"Şeker": "Bonbon",
	"Skor: %d   ·   En iyi: %d": "Score : %d   ·   Meilleur : %d",
	"Aurora": "Aurore",
	"Okyanus": "Océan",
	"Orman": "Forêt",
	"Günbatımı": "Coucher de soleil",
	"Lav": "Lave",
	"Buz": "Glace",
	"Neon": "Néon",
	"Oniks": "Onyx",
	"Altın": "Or",
	"Prizma": "Prisme",
	"MÜZİK": "MUSIQUE",
	"MOTOR": "MOTEUR", "Parçalar oyun için kırpılmış/döngülenmiştir.": "Les morceaux ont été coupés/bouclés pour le jeu.",
	"CC-BY 4.0 lisansı ile": "sous licence CC-BY 4.0",
	"SES EFEKTLERİ": "EFFETS SONORES",
	"YAZI TİPLERİ": "POLICES",
	"OYUN KODU VE GÖRSELLERİ": "CODE ET GRAPHISMES DU JEU",
	"© Umuty — %100 özgün": "© Umuty — 100% original",
	# ── yeni modlar + gizlilik (2026-08-22) ──
	"SERT 4×4": "DUR 4×4",
	"ZİNCİR 4×4": "CHAÎNE 4×4",
	"SAYILI HAMLE": "COUPS COMPTÉS",
	"SERT MOD: geri alma yok": "MODE DUR : pas d'annulation",
	"ZİNCİR %d — yeni hedef %d": "CHAÎNE %d — nouvel objectif %d",
	"HAMLE BİTTİ": "PLUS DE COUPS",
	"GİZLİLİK": "CONFIDENTIALITÉ",
	"Hesap yok, analitik yok, reklam SDK'sı yok.": "Pas de comptes, pas d'analytique, pas de SDK publicitaire.",
	"Skorun ve ayarların yalnızca cihazında saklanır.": "Ton score et tes réglages restent uniquement sur ton appareil.",
	# ── ses ve titreşim ayarları (2026-10-31) — karşılıklar card-royale'den ──
	"AYARLAR": "RÉGLAGES",
	"TİTREŞİM": "VIBRATION",
	"AÇIK": "ACTIVÉ",
	"KAPALI": "DÉSACTIVÉ",
	"SESSİZ":
		"MUET",
	"© Umuty — özgün, kod ile bestelendi.": "© Umuty — originale, composée en code.",
	"VERİLERİ SIFIRLA": "EFFACER LES DONNÉES",
	"EMİN MİSİN? DOKUN": "SÛR ? RETOUCHE",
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
	# KİMLİK ÇEVİRİSİ ŞART (bkz. üstteki tuzak notu): "tr" kayıtlı olmazsa Godot
	# geri-düşüşle başka bir dili uygular ve Türkçe modda arayüz yabancı dilde çıkar.
	var tr_t := Translation.new()
	tr_t.locale = "tr"
	for k in LANGS["en"]:
		tr_t.add_message(k, k)
	TranslationServer.add_translation(tr_t)
	# İLK AÇILIŞTA CİHAZIN DİLİNİ KULLAN (bkz. bibo game_shell'deki aynı gerekçe).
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
