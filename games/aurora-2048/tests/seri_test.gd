extends SceneTree
## SERİ (STREAK) SINAMASI — takvim kuralı, dondurma ve ödül eşikleri.
##
## Bu test oyunu AÇMAZ: `Seri` saf mantık sınıfıdır. Sınanan şey kuralın
## kendisi — özellikle ay/yıl geçişi ve artık yıl, çünkü elle yazılan takvim
## aritmetiği tam orada kırılır ve kırıldığında seri sessizce sıfırlanır.

var _gecti := 0
var _kaldi := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
	else:
		_kaldi += 1
		print("  ✗ %s" % ad)


func _initialize() -> void:
	var S = load("res://addons/umuty_engine/scripts/seri.gd")
	_say("seri.gd yüklendi", S != null)
	if S == null:
		_bitir()
		return

	# ── TAKVİM ARİTMETİĞİ ────────────────────────────────────────────────
	_say("1970-01-01 = 0", S.gun_no("1970-01-01") == 0)
	_say("1970-01-02 = 1", S.gun_no("1970-01-02") == 1)
	_say("artık yıl 2024-02-29 kabul", S.gun_no("2024-02-29") > 0)
	_say("2026-12-31 → 2027-01-01 fark 1",
		S.gun_no("2027-01-01") - S.gun_no("2026-12-31") == 1)
	_say("2027-02-28 → 2027-03-01 fark 1",
		S.gun_no("2027-03-01") - S.gun_no("2027-02-28") == 1)
	_say("2028-02-28 → 2028-02-29 fark 1 (artık yıl)",
		S.gun_no("2028-02-29") - S.gun_no("2028-02-28") == 1)
	_say("bozuk tarih -1", S.gun_no("2026-13-01") == -1)

	# ── İLK GÜN VE AYNI GÜN ──────────────────────────────────────────────
	var s = S.new()
	var r = s.isle("2026-11-25")
	_say("ilk gün seri 1", r["seri"] == 1 and r["degisti"])
	r = s.isle("2026-11-25")
	_say("aynı gün değişmez", r["seri"] == 1 and not r["degisti"])

	# ── ARDIŞIK GÜNLER ───────────────────────────────────────────────────
	s = S.new()
	s.isle("2026-11-25")
	r = s.isle("2026-11-26")
	_say("ardışık gün seri 2", r["seri"] == 2 and not r["kirildi"])

	# ── DONDURMA: TEK GÜN BOŞLUĞU AFFEDER ────────────────────────────────
	s = S.new()
	s.isle("2026-11-25")
	s.dondurma = 1
	r = s.isle("2026-11-27")
	_say("boşluk 2 + dondurma → seri 2", r["seri"] == 2)
	_say("dondurma tüketildi", r["dondurma_kullanildi"] and s.dondurma == 0)

	# ── DONDURMA YOKSA KIRILIR ───────────────────────────────────────────
	s = S.new()
	s.isle("2026-11-25")
	s.isle("2026-11-26")
	r = s.isle("2026-11-28")
	_say("boşluk 2, dondurma yok → kırıldı", r["kirildi"] and r["seri"] == 1)
	_say("kırılmada önceki seri bildirilir", r["onceki_seri"] == 2)

	s = S.new()
	s.isle("2026-11-01")
	s.isle("2026-11-02")
	r = s.isle("2026-11-20")
	_say("uzun boşluk → seri 1 ve kırıldı", r["seri"] == 1 and r["kirildi"])

	# ── ÖDÜL EŞİĞİ VE DONDURMA KAZANIMI ──────────────────────────────────
	s = S.new()
	var gunler := ["2026-11-01", "2026-11-02", "2026-11-03"]
	var odul := 0
	for g in gunler:
		odul = s.isle(g)["odul"]
	_say("3. gün ödülü", odul == 3 and s.gun == 3)
	s = S.new()
	var kazandi := false
	for i in range(1, 8):
		var g = "2026-11-%02d" % i
		if s.isle(g)["dondurma_kazanildi"]:
			kazandi = true
	_say("7. gün dondurma kazanıldı", kazandi and s.dondurma == 1 and s.gun == 7)
	_say("sonraki eşik 14", s.sonraki_esik() == 14)

	# ── EN İYİ KORUNUR ───────────────────────────────────────────────────
	s = S.new()
	for i in range(1, 6):
		s.isle("2026-11-%02d" % i)
	s.isle("2026-11-20")
	_say("kırılma sonrası en iyi 5 kalır", s.en_iyi == 5 and s.gun == 1)

	# ── GEÇMİŞ TARİH YOK SAYILIR ─────────────────────────────────────────
	s = S.new()
	s.isle("2026-11-25")
	r = s.isle("2026-11-20")
	_say("geçmiş tarih seriyi bozmaz", not r["degisti"] and s.gun == 1
		and s.son_gun == "2026-11-25")

	# ── KAYIT GİDİŞ-DÖNÜŞ ────────────────────────────────────────────────
	s = S.new()
	s.isle("2026-11-25")
	s.isle("2026-11-26")
	var kopya = S.sozlukten(s.sozluk())
	_say("sözlük gidiş-dönüş", kopya.gun == s.gun and kopya.son_gun == s.son_gun
		and kopya.en_iyi == s.en_iyi and kopya.dondurma == s.dondurma)
	_bitir()


func _bitir() -> void:
	print("[seri] %d/%d geçti" % [_gecti, _gecti + _kaldi])
	print("[seri] -> " + ("PASS" if _kaldi == 0 else "FAIL"))
	quit(0 if _kaldi == 0 else 1)
