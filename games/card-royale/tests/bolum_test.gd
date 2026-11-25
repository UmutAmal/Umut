extends SceneTree
## BÖLÜM HARİTASI SINAMASI — yıldız, kilit ve "sıradaki oyun".
##
## Oyun açılmaz: `Bolum` saf mantıktır. Sahte bir kayıt nesnesi (`get_value`)
## yeter. Sınanan şey kuralın kendisi: kilit eşiği, yıldız eşikleri ve
## sıradaki oyunun kilitli bölümden oyun ÖNERMEMESİ.

var _gecti := 0
var _kaldi := 0


class SahteKayit:
	var d := {}
	func _init(v: Dictionary) -> void:
		d = v
	func get_value(k: String, varsayilan = null):
		return d.get(k, varsayilan)


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
	else:
		_kaldi += 1
		print("  ✗ %s" % ad)


func _initialize() -> void:
	var B = load("res://scripts/systems/bolum.gd")
	_say("bolum.gd yüklendi", B != null)
	if B == null:
		_bitir()
		return

	# ── YAPISAL ──────────────────────────────────────────────────────────
	_say("7 bölüm", B.BOLUMLER.size() == 7)
	var toplam_oyun := 0
	var anahtarlar := {}
	var tekrar := 0
	for b in B.BOLUMLER:
		toplam_oyun += (b["oyunlar"] as Array).size()
		for o in b["oyunlar"]:
			if anahtarlar.has(o):
				tekrar += 1
			anahtarlar[o] = true
	_say("56 oyun", toplam_oyun == 56)
	_say("tekrar yok", tekrar == 0)
	_say("her bölüm 8 oyun", B.BOLUMLER.all(func(b): return (b["oyunlar"] as Array).size() == 8))

	# ── YILDIZ EŞİKLERİ ──────────────────────────────────────────────────
	var bos := SahteKayit.new({})
	_say("zafer yoksa 0 yıldız", B.yildiz(bos, "klondike") == 0)
	_say("1 zafer → 1", B.yildiz(SahteKayit.new({"klondike_wins": 1}), "klondike") == 1)
	_say("3 zafer → 2", B.yildiz(SahteKayit.new({"klondike_wins": 3}), "klondike") == 2)
	_say("10 zafer → 3", B.yildiz(SahteKayit.new({"klondike_wins": 10}), "klondike") == 3)
	_say("99 zafer → 3 (tavan)", B.yildiz(SahteKayit.new({"klondike_wins": 99}), "klondike") == 3)

	# ── KİLİT ────────────────────────────────────────────────────────────
	_say("ilk bölüm açık", B.acik(bos, 0))
	_say("ikinci bölüm kapalı", not B.acik(bos, 1))
	# Bölüm 0 azami 24 yıldız; %40 → 10 yıldız gerekir.
	var d9 := {}
	for o in B.BOLUMLER[0]["oyunlar"].slice(0, 5):
		d9[str(o) + "_wins"] = 10          # 5 oyun × 3 = 15 yıldız
	_say("15 yıldız → bölüm 1 açılır", B.acik(SahteKayit.new(d9), 1))
	var d2 := {}
	for o in B.BOLUMLER[0]["oyunlar"].slice(0, 2):
		d2[str(o) + "_wins"] = 1           # 2 yıldız
	_say("2 yıldız → bölüm 1 kapalı", not B.acik(SahteKayit.new(d2), 1))

	# ── BÖLÜM DURUMU ─────────────────────────────────────────────────────
	var d := {"klondike_wins": 3, "spider_wins": 10}
	var st: Dictionary = B.bolum_durum(SahteKayit.new(d), 0)
	_say("bölüm yıldızı 5", int(st["yildiz"]) == 5)
	_say("azami 24", int(st["azami"]) == 24)
	_say("oynanan 2", int(st["oynanan"]) == 2)

	# ── SIRADAKİ OYUN ────────────────────────────────────────────────────
	var s: String = B.siradaki(bos)
	_say("sıradaki ilk bölümden", s == "klondike")
	var d3 := {"klondike_wins": 1}
	_say("oynanan atlanır", B.siradaki(SahteKayit.new(d3)) == "spider")
	# Kilitli bölümden oyun ÖNERİLMEZ.
	var hepsi := {}
	for o in B.BOLUMLER[0]["oyunlar"]:
		hepsi[str(o) + "_wins"] = 10
	var sonraki: String = B.siradaki(SahteKayit.new(hepsi))
	_say("bölüm 0 bitince bölüm 1'den önerir",
		sonraki == str(B.BOLUMLER[1]["oyunlar"][0]))

	# ── TOPLAM ───────────────────────────────────────────────────────────
	var t: Dictionary = B.toplam(bos)
	_say("toplam azami 168", int(t["azami"]) == 168)
	_say("toplam yıldız 0", int(t["yildiz"]) == 0)

	# ── SINIR DIŞI İNDEKS ÇÖKMEZ ─────────────────────────────────────────
	_say("negatif indeks güvenli", int(B.bolum_durum(bos, -1)["azami"]) == 0)
	_say("büyük indeks güvenli", int(B.bolum_durum(bos, 99)["azami"]) == 0)
	_say("büyük indeks kilitli", not B.acik(bos, 99))

	_bitir()


func _bitir() -> void:
	print("[bolum] %d/%d geçti" % [_gecti, _gecti + _kaldi])
	print("[bolum] -> " + ("PASS" if _kaldi == 0 else "FAIL"))
	quit(0 if _kaldi == 0 else 1)
