extends SceneTree
## KAYIP DURUMU. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — OYUN KAYBEDİLEMİYORDU
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLEN KUSUR: `player.health` tanımlıydı ve depoda **hiçbir yerde
## azalmıyordu**. Çarpışma katmanları da hiç karşılaşmıyordu (oyuncu katman 2 /
## maske 1, düşman uzvu katman 4 / maske 1). Düşman oyuncunun İÇİNDEN geçip
## sola doğru sonsuza kadar yürüyordu. `audio.gd`'de tanımlı `oyun_sonu`
## sesinin çağıranı bile yoktu.
##
## Bu yalnız bir eksik değil, DİĞER İKİ SİSTEMİ TIKAYAN eksikti: kaybedilemeyen
## bir nişancıda dalga baskısı da yetenek değeri de yoktur — "kalkan" neyi
## engelleyecek, "can" neyi koruyacak?
##
## Dört ölçüt: hasar iniyor mu · dokunulmazlık çalışıyor mu · ölüm tetikleniyor
## mu · ölü oyuncu donuyor mu.

const OYUNCU := preload("res://scripts/entities/player.gd")

func _initialize() -> void:
	var hatalar: Array[String] = []

	var p = OYUNCU.new()
	root.add_child(p)

	# ── 1) HASAR GERÇEKTEN İNİYOR MU ───────────────────────────────────────
	var bas: float = float(p.health)
	if bas <= 0.0:
		hatalar.append("başlangıç canı %.1f" % bas)
	p.hasar_al(12.0)
	if absf(float(p.health) - (bas - 12.0)) > 0.01:
		hatalar.append("hasar inmedi: %.1f (%.1f olmalıydı)" % [float(p.health), bas - 12.0])

	# ── 2) DOKUNULMAZLIK — tek karede ölüm tuzağı ──────────────────────────
	# Pencere olmadan tek düşman saniyede 60 kez vurur ve oyuncu bir karede
	# ölür: ceza değil, kaza olur.
	var ara: float = float(p.health)
	for _i in 20:
		p.hasar_al(12.0)
	if float(p.health) < ara - 0.01:
		hatalar.append("dokunulmazlık penceresi yok — 20 temas art arda işledi, oyuncu tek karede ölür")

	# ── 3) PENCERE DOLUNCA YENİDEN HASAR ALINIYOR MU ───────────────────────
	# Pencere hiç kapanmazsa oyuncu ölümsüz olur — kusurun öbür ucu.
	var d: float = float(p.get("DOKUNULMAZLIK"))
	p._physics_process(d + 0.05)
	var once3: float = float(p.health)
	p.hasar_al(12.0)
	if absf(float(p.health) - (once3 - 12.0)) > 0.01:
		hatalar.append("dokunulmazlık penceresi hiç kapanmıyor — oyuncu ölümsüz")

	# ── 4) ÖLÜM TETİKLENİYOR MU ────────────────────────────────────────────
	var oldu := [false]
	p.oldu.connect(func() -> void: oldu[0] = true)
	for _j in 60:
		p._physics_process(1.0)
		p.hasar_al(50.0)
		if bool(p.get("down")):
			break
	if not bool(p.get("down")):
		hatalar.append("can sıfırlandı ama oyuncu DÜŞMEDİ — oyun kaybedilemiyor")
	if not oldu[0]:
		hatalar.append("`oldu` sinyali yayılmadı — main oyun sonunu duyamaz")
	if float(p.health) > 0.0:
		hatalar.append("can sıfırın altına inmedi: %.1f" % float(p.health))

	# ── 5) ÖLÜ OYUNCU DONUYOR MU ───────────────────────────────────────────
	# Ölümden sonra hareket/ateş sürerse ölüm bir durum değil, bir bildirim olur.
	var kaynak := FileAccess.get_file_as_string("res://scripts/entities/player.gd")
	var kod := ""
	for satir in kaynak.split("\n"):
		kod += satir.split("#")[0] + "\n"
	if not kod.contains("if down:"):
		hatalar.append("ölü oyuncu donmuyor — ölümden sonra hareket ve ateş sürer")

	# ── 6) MAIN TARAFI BAĞLI MI ────────────────────────────────────────────
	var mk := FileAccess.get_file_as_string("res://scripts/main.gd")
	var mkod := ""
	for s2 in mk.split("\n"):
		mkod += s2.split("#")[0] + "\n"
	if not mkod.contains("_temas_hasari()"):
		hatalar.append("temas hasarı hiç çağrılmıyor — düşman oyuncunun içinden geçer")
	if not mkod.contains("player.oldu.connect"):
		hatalar.append("ölüm sinyali bağlanmamış — oyuncu ölür, oyun devam eder")
	if not mkod.contains('"oyun_sonu"'):
		hatalar.append("`oyun_sonu` sesi hâlâ çağrılmıyor")

	if hatalar.is_empty():
		print("[kayip] PASS — hasar iniyor · dokunulmazlık %.2f sn · ölüm tetikleniyor · main bağlı" % d)
		quit(0)
	else:
		for h in hatalar:
			print("[kayip] HATA: %s" % h)
		quit(1)
