extends SceneTree
## ZİNCİR BAŞINA MALZEME SESİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Birleşme, bu oyunun EN ÇOK TEKRARLANAN anı. 24 zincirin hepsi aynı sesi
## çıkarırsa 240 ürünlük bir oturum kulakta tek bir sese iner — görsel
## çeşitlilik ne olursa olsun oyun tekdüze hissettirir.
##
## Testin yakaladığı üç sessiz hata:
##   1. İki zincir aynı malzemeyi paylaşır → ikisi ayırt edilemez
##   2. Haritadaki dosya diskte yoktur → o zincir SESSİZ birleşir
##   3. Bir zincir haritada hiç yoktur → eski tekdüze havuza düşer
##
## Üçü de ekranda hata vermez. Yalnız oyun daha kötü olur.

const HARITA := "res://data/content/sesler.json"

func _initialize() -> void:
	var hatalar: Array[String] = []

	var f := FileAccess.open(HARITA, FileAccess.READ)
	if f == null:
		print("[zincir_sesi] HATA: sesler.json yok")
		quit(1)
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if not (v is Array):
		print("[zincir_sesi] HATA: sesler.json dizi değil")
		quit(1)
		return
	var harita: Array = v

	# ── 1) KATALOGDAKİ HER ZİNCİR HARİTADA MI ──────────────────────────────
	var uf := FileAccess.open("res://data/content/urunler.json", FileAccess.READ)
	var zincirler: Dictionary = {}
	if uf != null:
		var u = JSON.parse_string(uf.get_as_text())
		uf.close()
		for satir in u:
			zincirler[int((satir as Dictionary).get("zincir", -1))] = true
	var haritada: Dictionary = {}
	for z in harita:
		haritada[int((z as Dictionary).get("zincir", -1))] = true
	for zk in zincirler.keys():
		if not haritada.has(zk):
			hatalar.append("zincir %d haritada yok — eski tekdüze havuza düşer" % int(zk))

	# ── 2) AİLELER BENZERSİZ Mİ — testin çekirdeği ─────────────────────────
	var aileler: Dictionary = {}
	for z2 in harita:
		var zz: Dictionary = z2
		var aile := String(zz.get("aile", ""))
		if aile == "":
			hatalar.append("zincir %d ailesiz" % int(zz.get("zincir", -1)))
			continue
		if aileler.has(aile):
			hatalar.append("zincir %d ve %d AYNI malzemeyi kullanıyor ('%s') — kulakta ayırt edilemezler"
				% [int(aileler[aile]), int(zz.get("zincir", -1)), aile])
		aileler[aile] = int(zz.get("zincir", -1))

	# ── 3) DOSYALAR GERÇEKTEN VAR MI ───────────────────────────────────────
	var toplam := 0
	for z3 in harita:
		var zz3: Dictionary = z3
		var dosyalar: Array = zz3.get("dosyalar", [])
		if dosyalar.is_empty():
			hatalar.append("zincir %d için dosya listesi boş — SESSİZ birleşir"
				% int(zz3.get("zincir", -1)))
		for d in dosyalar:
			toplam += 1
			if not ResourceLoader.exists(String(d)):
				hatalar.append("zincir %d · dosya yok: %s"
					% [int(zz3.get("zincir", -1)), String(d)])

	# ── 4) HER ZİNCİRDE EN AZ İKİ VARYANT ──────────────────────────────────
	# Tek dosya varsa aynı ses üst üste çalar ve tekrar yorgunluğu yapar.
	for z4 in harita:
		var zz4: Dictionary = z4
		if (zz4.get("dosyalar", []) as Array).size() < 2:
			hatalar.append("zincir %d tek varyantlı — tekrar yorgunluğu yapar"
				% int(zz4.get("zincir", -1)))

	if hatalar.is_empty():
		print("[zincir_sesi] PASS — %d zincir · %d benzersiz malzeme · %d dosya, hepsi mevcut"
			% [harita.size(), aileler.size(), toplam])
		quit(0)
	else:
		for h in hatalar:
			print("[zincir_sesi] HATA: %s" % h)
		quit(1)
