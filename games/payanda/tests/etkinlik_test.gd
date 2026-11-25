extends SceneTree
## HAFTALIK MEYDAN OKUMA SINAMASI — determinizm, ilerleme, idempotent ödül.
##
## Oyun açılmaz: `Etkinlik` saf mantıktır. Sınanan şey kuralın kendisi —
## özellikle (a) aynı haftanın her cihazda aynı görevi vermesi, (b) hafta
## değişince ilerlemenin taşınmaması, (c) ödülün ikinci kez verilmemesi.

var _gecti := 0
var _kaldi := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
	else:
		_kaldi += 1
		print("  ✗ %s" % ad)


func _initialize() -> void:
	var E = load("res://addons/umuty_engine/scripts/etkinlik.gd")
	_say("etkinlik.gd yüklendi", E != null)
	if E == null:
		_bitir()
		return

	# ── ISO HAFTA ────────────────────────────────────────────────────────
	_say("2026-01-01 = W01", E.hafta_no("2026-01-01") == 1)
	_say("2026-11-25 = W48", E.hafta_no("2026-11-25") == 48)
	_say("2026-11-23 (Pzt) = W48", E.hafta_no("2026-11-23") == 48)
	_say("2026-11-29 (Paz) = W48", E.hafta_no("2026-11-29") == 48)
	_say("2026-11-30 (Pzt) = W49", E.hafta_no("2026-11-30") == 49)
	_say("anahtar biçimi", E.hafta_anahtari("2026-11-25") == "2026-W48")
	_say("bozuk tarih -1", E.hafta_no("2026-13-01") == -1)

	# ── DETERMİNİZM ──────────────────────────────────────────────────────
	var a = E.sec("2026-W48")
	var b = E.sec("2026-W48")
	_say("aynı hafta aynı görev", a.kimlik() == b.kimlik() and a.hedef == b.hedef)
	_say("görev kimliği dolu", not a.kimlik().is_empty())
	_say("tür havuzda", E.TURLER.has(a.tur))
	_say("hedef ve ödül pozitif", a.hedef > 0 and a.odul > 0)
	var farkli := 0
	for h in range(1, 53):
		var k := "2026-W%02d" % h
		if E.sec(k).kimlik() != a.kimlik():
			farkli += 1
	_say("52 haftanın çoğu farklı görev", farkli >= 40)

	# ── İLERLEME: kosu ───────────────────────────────────────────────────
	var e = E.sec("2026-W48")
	if e.tur == "kosu":
		var r = e.ekle("kosu", 1)
		_say("kosu ilerler", r["degisti"] and e.ilerleme == 1)
		_say("yanlış tür yok sayılır", not e.ekle("skor", 999)["degisti"])
		_say("negatif yok sayılır", not e.ekle("kosu", -5)["degisti"])
		for i in range(1, e.hedef):
			e.ekle("kosu", 1)
		_say("hedefte tamam", e.tamam_mi() and e.ilerleme == e.hedef)
		_say("hedefte taşmaz", e.ekle("kosu", 50)["degisti"] == false)
	else:
		_say("kosu türü bu hafta yok (atlandı)", true)

	# ── İLERLEME: skor EN İYİ tek koşu ───────────────────────────────────
	var s = E.sec("2026-W48")
	s.tur = "skor"
	s.hedef = 1000
	s.ilerleme = 0
	s.ekle("skor", 400)
	s.ekle("skor", 300)
	_say("skor birikmez, en iyi kalır", s.ilerleme == 400)
	s.ekle("skor", 1000)
	_say("skor hedefe ulaşır", s.tamam_mi())

	# ── İLERLEME: seri DURUMDUR, TOPLANMAZ ───────────────────────────────
	# ÖLÇÜLDÜ: `seri` birikimliydi; aynı gün beş zafer 1+1+1+1+1 = 5 yapıp
	# hedefi (3) dolduruyordu. Seri bir sayaç değil bir durumdur.
	var z = E.sec("2026-W48")
	z.tur = "seri"
	z.hedef = 3
	z.ilerleme = 0
	z.ekle("seri", 1)
	z.ekle("seri", 1)
	z.ekle("seri", 1)
	_say("seri toplanmaz, en iyi kalır", z.ilerleme == 1)
	z.ekle("seri", 3)
	_say("seri 3'e ulaşınca tamam", z.tamam_mi())

	# ── ÖDÜL İDEMPOTENT ──────────────────────────────────────────────────
	var o = E.sec("2026-W48")
	o.tur = "kosu"
	o.hedef = 1
	o.odul = 120
	o.ilerleme = 0
	_say("tamamlanmadan ödül yok", o.odul_al() == 0)
	o.ekle("kosu", 1)
	_say("tamamlanınca ödül", o.odul_al() == 120)
	_say("ikinci ödül 0", o.odul_al() == 0)
	_say("alındıktan sonra ilerleme durur", not o.ekle("kosu", 1)["degisti"])

	# ── HAFTA DEĞİŞİMİ İLERLEMEYİ TAŞIMAZ ────────────────────────────────
	var g = E.sec("2026-W48")
	g.ekle(g.tur, 1)
	var kayit = g.sozluk()
	var yeni = E.sec("2026-W49")
	yeni.yukle(kayit, "2026-W49")
	_say("hafta değişince ilerleme sıfır", yeni.ilerleme == 0 and not yeni.alindi)
	_say("yeni hafta anahtarı", yeni.anahtar == "2026-W49")

	# ── AYNI HAFTA KAYIT GİDİŞ-DÖNÜŞ ─────────────────────────────────────
	var k = E.sec("2026-W48")
	k.ekle(k.tur, 1)
	var kk = E.sec("2026-W48")
	kk.yukle(k.sozluk(), "2026-W48")
	_say("aynı hafta ilerleme korunur", kk.ilerleme == k.ilerleme
		and kk.kimlik() == k.kimlik())

	# ── BOZUK KAYIT ──────────────────────────────────────────────────────
	var bo = E.sec("2026-W48")
	bo.yukle({"anahtar": "2026-W48", "ilerleme": 999999, "alindi": false}, "2026-W48")
	_say("bozuk ilerleme hedefe kırpılır", bo.ilerleme == bo.hedef)

	_bitir()


func _bitir() -> void:
	print("[etkinlik] %d/%d geçti" % [_gecti, _gecti + _kaldi])
	print("[etkinlik] -> " + ("PASS" if _kaldi == 0 else "FAIL"))
	quit(0 if _kaldi == 0 else 1)
