extends SceneTree
## USTALIK YOLU. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — ÖLÜ VERİ KALIBI
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLDÜ: `solitaire_view.gd:458-465` her zaferde üç değer yazıyordu
## (`_wins`, `_best_moves`, `_best_time`) ve `hub.gd`'de **tek bir
## `Save.get_value` çağrısı yoktu**. 48 oyunun ilerlemesi yıllardır
## kaydediliyor, hiçbir yerde gösterilmiyordu.
##
## Ölü veri hiç veri olmamasından KÖTÜDÜR: kaydetme maliyeti ödenir,
## karşılığı alınmaz. Aynı kalıp bibo-bash kostümlerinde de çıkmıştı.
##
## Test iki yönü birden kilitler: kademe matematiği doğru mu, VE hub
## gerçekten okuyor mu. İkincisi olmadan sistem yine ölü kalır.

const M := preload("res://scripts/systems/mastery.gd")

func _initialize() -> void:
	var hatalar: Array[String] = []
	var k := _SahteKayit.new()

	# ── 1) KADEME MATEMATİĞİ ───────────────────────────────────────────────
	if M.kademe(k, "x") != 0:
		hatalar.append("hiç zafer yokken kademe %d — 0 olmalı" % M.kademe(k, "x"))
	var beklenen := [[0, 0], [1, 1], [2, 1], [3, 2], [9, 2], [10, 3],
		[24, 3], [25, 4], [59, 4], [60, 5], [999, 5]]
	for b in beklenen:
		k.d["x_wins"] = int(b[0])
		if M.kademe(k, "x") != int(b[1]):
			hatalar.append("%d zaferde kademe %d — %d olmalıydı"
				% [int(b[0]), M.kademe(k, "x"), int(b[1])])

	# ── 2) KADEME GERİ GİTMİYOR ────────────────────────────────────────────
	# Zafer sayısı arttıkça kademe asla düşmemeli; düşerse oyuncu kazandıkça
	# geriliyor demektir.
	var onceki := -1
	for z in range(0, 120):
		k.d["x_wins"] = z
		var kk := M.kademe(k, "x")
		if kk < onceki:
			hatalar.append("%d zaferde kademe GERİ gitti (%d → %d)" % [z, onceki, kk])
			break
		onceki = kk

	# ── 3) KALAN DOĞRU MU ──────────────────────────────────────────────────
	k.d["x_wins"] = 5
	if M.kalan(k, "x") != 5:          # 10'a 5 kaldı
		hatalar.append("5 zaferde kalan %d — 5 olmalıydı" % M.kalan(k, "x"))
	k.d["x_wins"] = 999
	if M.kalan(k, "x") != 0:
		hatalar.append("son kademede kalan sıfır değil")

	# ── 4) HİÇ OYNANMAMIŞ OYUN SATIR ÇİZDİRMEZ ─────────────────────────────
	# Sıfırlarla dolu bir hub ilerleme değil BOŞLUK gösterir.
	k.d["y_wins"] = 0
	if M.ozet(k, "y") != "":
		hatalar.append("hiç oynanmamış oyun için özet üretildi: '%s'" % M.ozet(k, "y"))
	k.d["y_wins"] = 4
	if M.ozet(k, "y") == "":
		hatalar.append("oynanmış oyun için özet boş")

	# ── 5) TOPLAM ROZET — hedef 240 (48 oyun × 5 kademe) ───────────────────
	var anahtarlar: Array = []
	for i in 48:
		var a := "g%d" % i
		anahtarlar.append(a)
		k.d[a + "_wins"] = 999        # hepsi son kademede
	if M.toplam_rozet(k, anahtarlar) != 240:
		hatalar.append("48 oyun tam kademede %d rozet — 240 olmalı"
			% M.toplam_rozet(k, anahtarlar))

	# ── 6) HUB GERÇEKTEN OKUYOR MU — çekirdek ──────────────────────────────
	# Matematik doğru olsa da hub göstermiyorsa sistem YİNE ölüdür.
	var hub := FileAccess.get_file_as_string("res://scripts/hub/hub.gd")
	var kod := ""
	for satir in hub.split("\n"):
		kod += satir.split("#")[0] + "\n"
	if not kod.contains("MASTERY.ozet"):
		hatalar.append("hub ustalık özetini hiç okumuyor — veri yine ölü kalır")
	if not kod.contains("_oyun_anahtari"):
		hatalar.append("hub oyun anahtarını üretmiyor — kayıt bulunamaz")

	# ── 7) TÜRKÇE KÜÇÜK HARF TUZAĞI ────────────────────────────────────────
	# `"KLONDİKE".to_lower()` = "klondi̇ke" (i + birleşen nokta) ≠ "klondike".
	# Bu depoda tam bu hata yaşandı ve BÜTÜN oyunlar yanlış müzik ailesini
	# aldı. Anahtar üretimi bu tuzağa düşmemeli.
	if kod.contains("game.to_lower()"):
		hatalar.append("anahtar `to_lower()` ile üretiliyor — Türkçe İ tuzağı (İ→i̇)")

	if hatalar.is_empty():
		print("[mastery] PASS — 5 kademe · 48 oyun = 240 rozet · hub okuyor · Türkçe tuzağı yok")
		quit(0)
	else:
		for h in hatalar:
			print("[mastery] HATA: %s" % h)
		quit(1)


class _SahteKayit extends RefCounted:
	var d: Dictionary = {}
	func get_value(key: String, fb = null):
		return d.get(key, fb)
	func set_value(key: String, v) -> void:
		d[key] = v
