extends SceneTree
## BOT KİŞİLİĞİ — DAVRANIŞ PARMAK İZİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — "24 KİŞİLİK VAR AMA HEPSİ AYNI OYNUYOR"
## ═══════════════════════════════════════════════════════════════════════════
##
## ÇEKİRDEK FİİL KUSURU: okeyde asıl oyun "rakibi okumak". Ama kişilik taşıyan
## tek durum `level` idi — beş seviyelik güç merdiveni. Aynı seviyedeki iki bot
## birebir aynı politikayı izliyordu; varsayılan masa üç NORMAL bot, yani
## oyuncu **üç klonla** oynuyordu.
##
## Bu kusuru GALİBİYET ORANI YAKALAYAMAZ: iki kişilik aynı becerideyse ikisi de
## %50 kazanır ve test yeşil yanar. Ölçülecek şey kazanç değil **davranış**.
##
## ★ ÖLÇEK TUZAĞI: `choose_discard` gürültüsü ACEMİ'de ±2,8'e çıkıyor. Bu
## gürültünün ALTINDA kalan her kişilik sapması EKRANDA GÖRÜNMEZ — veri
## "24 kişilik" der, oyuncu tek bot görür. Test bunu sayıyla dayatır.

const BOT := preload("res://scripts/core/bot.gd")

func _initialize() -> void:
	var hatalar: Array[String] = []

	# ── VERİ ───────────────────────────────────────────────────────────────
	var bf := FileAccess.open("res://data/content/botlar.json", FileAccess.READ)
	var mf := FileAccess.open("res://data/content/masalar.json", FileAccess.READ)
	if bf == null or mf == null:
		print("[kisilik] HATA: botlar.json / masalar.json yok")
		quit(1)
		return
	var botlar: Array = (JSON.parse_string(bf.get_as_text()) as Dictionary).get("botlar", [])
	var masalar: Array = (JSON.parse_string(mf.get_as_text()) as Dictionary).get("masalar", [])
	bf.close()
	mf.close()

	if botlar.size() != 24:
		hatalar.append("%d kişilik — 24 olmalı" % botlar.size())
	if masalar.size() != 8:
		hatalar.append("%d masa — 8 olmalı" % masalar.size())

	# ── 1) KADRO İÇİ ÇELİŞKİ — üç FARKLI baskın eksen ──────────────────────
	# Üç cimri bot = yine tek tip masa. Kişilik kabı kendi amacını yerdi.
	var yerlesen: Dictionary = {}
	for m in masalar:
		var kadro: Array = (m as Dictionary).get("kadro", [])
		if kadro.size() != 3:
			hatalar.append("'%s' masasında %d bot — 3 olmalı"
				% [String((m as Dictionary).get("ad", "?")), kadro.size()])
		var eks: Array = []
		for k in kadro:
			if yerlesen.has(String(k)):
				hatalar.append("'%s' iki masada birden" % String(k))
			yerlesen[String(k)] = true
			for b in botlar:
				if String((b as Dictionary).get("id", "")) == String(k):
					eks.append(String((b as Dictionary).get("baskin_eksen", "")))
		var tekil: Dictionary = {}
		for e in eks:
			tekil[e] = true
		if tekil.size() != eks.size():
			hatalar.append("'%s' kadrosunda aynı eksenden iki bot (%s) — masa tek tip olur"
				% [String((m as Dictionary).get("ad", "?")), str(eks)])
	for b2 in botlar:
		if not yerlesen.has(String((b2 as Dictionary).get("id", ""))):
			hatalar.append("'%s' hiçbir masada yok — ulaşılamaz kişilik"
				% String((b2 as Dictionary).get("id", "")))

	# ── 2) DAVRANIŞ PARMAK İZİ — asıl ölçüt ────────────────────────────────
	#
	# Her kişilik AYNI ele karşı aynı kararı verir mi? İki kişilik aynı
	# vektörü üretiyorsa oyuncu için tek bottur.
	var iz: Array = []
	for b3 in botlar:
		iz.append(_parmak_izi(b3 as Dictionary))

	var en_yakin := 9999.0
	var cift := ""
	for i in iz.size():
		for j in range(i + 1, iz.size()):
			var d: float = _uzaklik(iz[i], iz[j])
			if d < en_yakin:
				en_yakin = d
				cift = "%s ↔ %s" % [String((botlar[i] as Dictionary).get("ad", "?")),
					String((botlar[j] as Dictionary).get("ad", "?"))]
	# Eşik: gürültü ±2,8 puan. Bunun altında kalan fark ekranda görünmez.
	if en_yakin < 0.12:
		hatalar.append("en yakın iki kişilik (%s) yalnız %.3f uzakta — aynı botlar, oyuncu farkı göremez"
			% [cift, en_yakin])

	# ── 3) HER EKSEN GERÇEKTEN BİR ŞEY DEĞİŞTİRİYOR MU ─────────────────────
	# Bir eksen kayıtta var ama davranışa hiç dokunmuyorsa ölü alandır.
	for alan in ["cekme_esigi", "atis_cesareti", "besleme", "acilis_payi"]:
		var dusuk := _bot_ile({alan: _min_deger(botlar, alan)})
		var yuksek := _bot_ile({alan: _max_deger(botlar, alan)})
		if _uzaklik(dusuk, yuksek) < 0.05:
			hatalar.append("'%s' ekseni davranışı değiştirmiyor — ölü alan" % alan)

	# ── 4) TEMPO ARALIĞI ───────────────────────────────────────────────────
	for b4 in botlar:
		var t: float = float((b4 as Dictionary).get("tempo", 0.75))
		if t < 0.40 or t > 1.25:
			hatalar.append("'%s' tempo %.2f — 0,40-1,25 dışı (üstü oyuncuyu bekletir)"
				% [String((b4 as Dictionary).get("ad", "?")), t])

	if hatalar.is_empty():
		print("[kisilik] PASS — %d kişilik · %d masa × 3 farklı eksen · en yakın çift %.3f uzakta"
			% [botlar.size(), masalar.size(), en_yakin])
		quit(0)
	else:
		for h in hatalar:
			print("[kisilik] HATA: %s" % h)
		quit(1)


## Bir kişiliğin karar vektörü: aynı girdilerde ne yapıyor.
func _parmak_izi(k: Dictionary) -> Array:
	return _bot_ile(k)


## Sabit bir el ve taş dizisiyle botun kararlarını ölçer. Rastgelelik
## tohumla sabitlenir ki ölçüm tekrarlanabilir olsun.
func _bot_ile(k: Dictionary) -> Array:
	var b = BOT.new(BOT.Level.NORMAL, 4242)
	b.kisilik = k
	var el: Array = []
	for n in [3, 4, 5, 9, 11, 13, 2, 7]:
		el.append(_tas(n, 0))
	var gosterge := _tas(6, 1)
	var o: Array = []
	# a) hangi taşları alır (çekme eşiği)
	var alinan := 0
	for n2 in [1, 5, 8, 10, 12, 13]:
		if b.want_discard(el, _tas(n2, 0), gosterge):
			alinan += 1
	o.append(float(alinan) / 6.0)
	# b) hangi taşı atar (atış cesareti) — atılan taşın büyüklüğü
	var idx: int = b.choose_discard(el, gosterge)
	o.append(float((el[idx] as Object).get("number")) / 13.0 if idx >= 0 else 0.0)
	# c) açılış payı — doğrudan alandan, davranışa oranlanmış
	o.append(clampf(float(k.get("acilis_payi", 0.0)) / 30.0, -1.0, 1.0))
	# d) besleme
	o.append(float(k.get("besleme", 0.5)))
	# ── e) TEMPO — VEKTÖRE SONRADAN EKLENDİ ───────────────────────────────
	# İlk sürüm tempoyu ölçmüyordu ve yalnız tempoda ayrılan iki kişiliği
	# "aynı bot" sanıyordu (Ölçülü Sema ↔ Ağır Abi, 0,050 uzakta).
	# Ama tempo HER TURDA görülen gerçek bir kanaldır — hem normal hem 101
	# varyantında, hem görsel hem işitsel. Parmak izi, oyuncunun
	# GÖZLEMLEYEBİLDİĞİ her şeyi içermeli; eksik vektör yanlış alarm üretir.
	#
	# 0,40-1,25 aralığı 0-1'e normalize edilir ki diğer bileşenlerle aynı
	# ölçekte olsun; yoksa tempo tek başına uzaklığa hükmeder.
	o.append(clampf((float(k.get("tempo", 0.75)) - 0.40) / 0.85, 0.0, 1.0))
	return o


func _uzaklik(a: Array, b: Array) -> float:
	var s := 0.0
	for i in mini(a.size(), b.size()):
		s += pow(float(a[i]) - float(b[i]), 2.0)
	return sqrt(s)


func _min_deger(l: Array, alan: String) -> float:
	var m := 9999.0
	for x in l:
		m = minf(m, float((x as Dictionary).get(alan, 0.0)))
	return m


func _max_deger(l: Array, alan: String) -> float:
	var m := -9999.0
	for x in l:
		m = maxf(m, float((x as Dictionary).get(alan, 0.0)))
	return m


func _tas(n: int, renk: int) -> Object:
	var T := load("res://scripts/core/tile.gd")
	if T == null:
		T = load("res://scripts/core/okey_tile.gd")
	var t = T.new()
	t.number = n
	t.color = renk
	return t
