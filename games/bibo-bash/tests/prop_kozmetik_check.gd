extends SceneTree
## PROP AİLESİ + KOZMETİK BÜTÜNLÜĞÜ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — İKİ SESSİZ KUSUR
## ═══════════════════════════════════════════════════════════════════════════
##
## **1. TAKMA AD AYRIŞMASI.** Prop aileleri 8'den 64'e çıkarıldığında
## `content_db.gd`'deki `PROP_ALIAS` sabiti eski kimlikleri tutmaya devam etti:
## yedi takma addan **altısı** var olmayan kimliğe işaret etti. Arenaların
## prop kimliği sessizce kayboldu — `resolve_prop` boş sözlük döndürüp yedeğe
## düşüyor, smoke testi yine geçiyor, ekranda hata yok. Yalnız bütün arenalar
## birbirine benziyor.
##
## **2. AYIRT EDİLEMEZ KOZMETİK.** 104 kostümü yalnız renkle ayırmak
## imkânsızdır ve bu sayıyla kanıtlanır: 104 ton × 360° = 3,46° aralık, ama
## `varyant.gd` eşiği 0,04 ton = **14,4°**. Renkle en çok 25 kostüm ayrılır.
## 104 renk üretmek "104 kozmetik var" demek olurdu, oyuncu ~25 görürdü.
## Çözüm ikinci algı ekseni (yüzey işlemi). Test eşiği ölçerek dayatır.

const ESIK_TON := 0.04     ## varyant.gd ile aynı: ~14,4°

func _initialize() -> void:
	var hatalar: Array[String] = []

	# ── PROP AİLELERİ ──────────────────────────────────────────────────────
	var fam := _json("res://data/content/prop_families.json")
	var aileler: Array = fam.get("families", [])
	if aileler.size() < 64:
		hatalar.append("%d prop ailesi — 64 olmalı" % aileler.size())
	var aile_id: Dictionary = {}
	var modeller: Dictionary = {}
	for a in aileler:
		var d: Dictionary = a
		var id := String(d.get("id", ""))
		if id == "":
			hatalar.append("kimliksiz aile")
			continue
		if aile_id.has(id):
			hatalar.append("aile kimliği yineleniyor: %s" % id)
		aile_id[id] = true
		# Her ailenin KENDİ modeli olmalı; paylaşılan model "aynı kutunun
		# rengi değişmiş" hissi verir ve 64 aile 8 gibi görünür.
		var m := String(d.get("model", ""))
		if m == "":
			hatalar.append("'%s' modelsiz" % id)
		elif not ResourceLoader.exists(m):
			hatalar.append("'%s' modeli diskte yok: %s" % [id, m])
		elif modeller.has(m):
			hatalar.append("'%s' ve '%s' AYNI modeli kullanıyor" % [String(modeller[m]), id])
		else:
			modeller[m] = id
		if int(d.get("health", 0)) < 1:
			hatalar.append("'%s' canı %d" % [id, int(d.get("health", 0))])

	# ── TAKMA AD HARİTASI GEÇERLİ Mİ — testin çekirdeği ────────────────────
	var setler: Dictionary = _json("res://data/content/prop_setleri.json").get("setler", {})
	if setler.is_empty():
		hatalar.append("prop_setleri.json boş — arenalar takma adı çözemez")
	for sad in setler.keys():
		var ids: Array = setler[sad]
		if ids.is_empty():
			hatalar.append("prop seti boş: %s" % String(sad))
		for i in ids:
			if not aile_id.has(String(i)):
				hatalar.append("'%s' seti VAR OLMAYAN aileye işaret ediyor: %s"
					% [String(sad), String(i)])

	# ── ARENALARIN İSTEDİĞİ HER SET TANIMLI MI ─────────────────────────────
	var ar: Array = _json("res://data/content/arenas.json").get("arenas", [])
	var istenen: Dictionary = {}
	for a2 in ar:
		for pm in (a2 as Dictionary).get("prop_mix", []):
			istenen[String((pm as Dictionary).get("family", ""))] = true
	for s2 in istenen.keys():
		if not setler.has(String(s2)) and not aile_id.has(String(s2)):
			hatalar.append("arenalar '%s' setini istiyor ama tanımlı değil" % String(s2))

	# ── KOZMETİK AYIRT EDİLEBİLİRLİĞİ ──────────────────────────────────────
	var koz: Array = _json("res://data/content/cosmetics.json").get("costumes", [])
	if koz.size() < 104:
		hatalar.append("%d kostüm — 104 olmalı" % koz.size())
	var kid: Dictionary = {}
	# Ton ekseninde olanlar YÜZEYE göre gruplanır: ayırt edilemezlik ancak
	# AYNI yüzeydeki komşu tonlar arasında olur.
	var yuzey_tonlar: Dictionary = {}
	for k in koz:
		var kd: Dictionary = k
		var id2 := String(kd.get("id", ""))
		if kid.has(id2):
			hatalar.append("kostüm kimliği yineleniyor: %s" % id2)
		kid[id2] = true
		var ti := int(kd.get("ton_indeks", -1))
		if ti < 0:
			continue                      # özel kostüm — ton ekseninde değil
		var y := String(kd.get("yuzey", ""))
		if y == "":
			hatalar.append("'%s' yüzeysiz — ikinci algı ekseni yok" % id2)
			continue
		if not yuzey_tonlar.has(y):
			yuzey_tonlar[y] = []
		(yuzey_tonlar[y] as Array).append(Color(String(kd.get("tint_hex", "#FFFFFF"))).h)

	for y2 in yuzey_tonlar.keys():
		var tonlar: Array = yuzey_tonlar[y2]
		var en_yakin := 1.0
		for i2 in tonlar.size():
			for j2 in range(i2 + 1, tonlar.size()):
				var dd: float = absf(float(tonlar[i2]) - float(tonlar[j2]))
				dd = minf(dd, 1.0 - dd)          # ton bir ÇEMBERDİR
				en_yakin = minf(en_yakin, dd)
		if en_yakin < ESIK_TON - 0.001:
			hatalar.append("'%s' yüzeyinde en yakın iki ton %.3f (%.1f°) — eşik %.3f (%.1f°); ayırt edilemezler"
				% [String(y2), en_yakin, en_yakin * 360.0, ESIK_TON, ESIK_TON * 360.0])

	# ── ÖZEL KOSTÜMLER DE AYIRT EDİLEBİLİR OLMALI ──────────────────────────
	#
	# Özeller ton ekseninden muaf tutuluyor (`ton_indeks = -1`) çünkü DEĞER ve
	# KROMA ekseninde ayrılıyorlar. Ama bu muafiyet denetimsiz kalırsa "özel"
	# etiketi, birbirine benzeyen sekiz rengi eşikten kaçırmanın yolu olur.
	# Bu yüzden özeller kendi eksenlerinde ölçülür: ikisi hem değerde hem
	# doygunlukta yakınsa ayırt edilemezler.
	var ozel: Array = []
	for k2 in koz:
		if int((k2 as Dictionary).get("ton_indeks", -1)) < 0:
			ozel.append(Color(String((k2 as Dictionary).get("tint_hex", "#FFFFFF"))))
	for i3 in ozel.size():
		for j3 in range(i3 + 1, ozel.size()):
			var c1: Color = ozel[i3]
			var c2: Color = ozel[j3]
			var dv: float = absf(c1.v - c2.v)
			var ds: float = absf(c1.s - c2.s)
			var dh: float = absf(c1.h - c2.h)
			dh = minf(dh, 1.0 - dh)
			# En az BİR eksende belirgin fark olmalı.
			if dv < 0.10 and ds < 0.15 and dh < ESIK_TON:
				hatalar.append("iki özel kostüm ayırt edilemiyor: %s ve %s (Δdeğer %.2f, Δdoygunluk %.2f, Δton %.3f)"
					% [c1.to_html(false), c2.to_html(false), dv, ds, dh])

	if hatalar.is_empty():
		print("[prop_kozmetik] PASS — %d aile (hepsi ayrı model) · %d set geçerli · %d kostüm · %d yüzey, ton eşiği tutuyor"
			% [aileler.size(), setler.size(), koz.size(), yuzey_tonlar.size()])
		quit(0)
	else:
		for h in hatalar:
			print("[prop_kozmetik] HATA: %s" % h)
		quit(1)


func _json(yol: String) -> Dictionary:
	var f := FileAccess.open(yol, FileAccess.READ)
	if f == null:
		return {}
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	return v if v is Dictionary else {}
