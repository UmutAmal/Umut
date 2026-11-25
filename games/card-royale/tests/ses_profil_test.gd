extends SceneTree
## SES PROFİLİ SINAMASI — filtre takma/çıkarma ve idempotentlik.
##
## Oyun açılmaz; `AudioServer` başsız modda da bus kurar. Sınanan şey:
## (a) hoparlör profili iki efekti de takıyor, (b) kulaklık profili onları
## SİLMİYOR yalnız kapatıyor (çalan sesin ortasında bus yeniden kurulmaz),
## (c) aynı profil iki kez uygulanınca efekt sayısı artmıyor.

var _gecti := 0
var _kaldi := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
	else:
		_kaldi += 1
		print("  ✗ %s" % ad)


func _initialize() -> void:
	var S = load("res://addons/umuty_engine/scripts/ses_profil.gd")
	_say("ses_profil.gd yüklendi", S != null)
	if S == null:
		_bitir()
		return
	var idx := AudioServer.get_bus_index("Master")
	_say("Master bus var", idx >= 0)
	if idx < 0:
		_bitir()
		return

	var bas := AudioServer.get_bus_effect_count(idx)

	# ── HOPARLÖR: İKİ EFEKT TAKILIR ──────────────────────────────────────
	_say("hoparlör döner", S.uygula("hoparlor") == "hoparlor")
	var e1: Array = S.etkin_efektler()
	_say("HP etkin", e1.has(S.AD_HP))
	_say("tepe etkin", e1.has(S.AD_EQ))
	_say("efekt sayısı +2", AudioServer.get_bus_effect_count(idx) == bas + 2)

	# ── İDEMPOTENT: İKİNCİ KEZ TAKMAZ ────────────────────────────────────
	S.uygula("hoparlor")
	_say("ikinci uygulama çoğaltmaz",
		AudioServer.get_bus_effect_count(idx) == bas + 2)

	# ── KULAKLIK: SİLMEZ, KAPATIR ────────────────────────────────────────
	_say("kulaklık döner", S.uygula("kulaklik") == "kulaklik")
	var e2: Array = S.etkin_efektler()
	_say("HP kapandı", not e2.has(S.AD_HP))
	_say("tepe kapandı", not e2.has(S.AD_EQ))
	_say("efekt SİLİNMEDİ", AudioServer.get_bus_effect_count(idx) == bas + 2)

	# ── GERİ DÖNÜŞ ───────────────────────────────────────────────────────
	S.uygula("hoparlor")
	var e3: Array = S.etkin_efektler()
	_say("hoparlöre dönünce yeniden etkin", e3.has(S.AD_HP) and e3.has(S.AD_EQ))
	_say("sayı hâlâ +2", AudioServer.get_bus_effect_count(idx) == bas + 2)

	# ── BİLİNMEYEN PROFİL → DÜZ ──────────────────────────────────────────
	_say("bilinmeyen profil düz döner", S.uygula("xyz") == "kulaklik")
	_say("bilinmeyen profilde filtre kapalı", not S.etkin_efektler().has(S.AD_HP))

	# ── TEMİZLİK: SINAMA SONRASI DÜZ BIRAK ───────────────────────────────
	S.uygula("kulaklik")
	_say("sıfırlanabilir", not S.etkin_efektler().has(S.AD_HP))

	_bitir()


func _bitir() -> void:
	print("[ses_profil] %d/%d geçti" % [_gecti, _gecti + _kaldi])
	print("[ses_profil] -> " + ("PASS" if _kaldi == 0 else "FAIL"))
	quit(0 if _kaldi == 0 else 1)
