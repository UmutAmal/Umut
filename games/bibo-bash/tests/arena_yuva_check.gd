extends SceneTree
## HER ARENANIN DÜNYADA BİR YERİ VAR MI. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — KAMPANYANIN FİNALİ BİR KEZ OYNANAMAZ HÂLE GELDİ
## ═══════════════════════════════════════════════════════════════════════════
##
## `world_composer.gd:73-84` bu kusuru ölçmüş ve kaydetmiş:
## `office_floor` ve `final_neon_block` arenaları ne CORE'da ne OUTER_THEMES'te
## vardı. Zincir şöyle işliyordu:
##
##     spawn_point(tema)  → `_theme_spawn`ta kayıt yok → yedek Vector3(0,0,13)
##     district_pos(tema) → Vector3.ZERO               → görev yarıçapı MEYDAN
##
## Meydan bilerek boş tutulduğu için 26 m'lik yarıçapta yalnız 15 kırılabilir
## nesne var (gerçek bölgelerde 54-66). Ölçülen bedel:
##   · **200 görevin 40'ı (%20)** var olmayan bir yerde geçiyordu
##   · bunların **6 yıkım görevi MATEMATİKSEL OLARAK KAZANILAMIYORDU**
##     (hedefler 23/38/66 ve 24/40/69 · mevcut 15)
##
## İki tema listeye eklenerek düzeltildi. Ama düzeltme TEST EDİLMEDİ — yani
## aynı kusur bir sonraki arena eklendiğinde geri gelirdi ve yine ancak
## oynanarak fark edilirdi.
##
## ARENA SAYISI 10'DAN 80'E ÇIKARILACAK. Bu güvence olmadan aynı sessiz kusur
## SEKİZ KATINA çıkar. Test önce yazılıyor, genişleme sonra.

const WC := preload("res://scripts/systems/world_composer.gd")

func _initialize() -> void:
	var hatalar: Array[String] = []

	# ── ARENA LİSTESİ ──────────────────────────────────────────────────────
	var f := FileAccess.open("res://data/content/arenas.json", FileAccess.READ)
	if f == null:
		print("[arena_yuva] HATA: arenas.json yok")
		quit(1)
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	# ── BİÇİM OYUNUN OKUDUĞU BİÇİM OLMALI ─────────────────────────────────
	# Bu test önce iki biçimi de kabul ediyordu (düz liste VE {"arenas":[…]}).
	# Sonuç: üreteç düz liste yazdı, test GEÇTİ, ama oyun `.get("arenas", [])`
	# ile okuduğu için arena listesi BOŞ kaldı — görev yok, `target=0`.
	#
	# Tüketiciden daha hoşgörülü bir test SAHTE GÜVEN verir: yeşil ışık
	# yanar, oyun çalışmaz. Artık yalnız oyunun okuduğu biçim kabul ediliyor.
	var arenalar: Array = []
	if v is Dictionary and (v as Dictionary).has("arenas"):
		arenalar = (v as Dictionary)["arenas"]
	else:
		print("[arena_yuva] HATA: arenas.json {\"arenas\": [...]} biçiminde değil — content_db.gd bunu BOŞ okur")
		quit(1)
		return
	if arenalar.is_empty():
		print("[arena_yuva] HATA: arena listesi boş")
		quit(1)
		return

	# ── İNŞA YUVASI OLAN TEMALAR ───────────────────────────────────────────
	# CORE (meydan çevresi) + OUTER_THEMES (bölge hücreleri).
	var yuvali: Dictionary = {}
	for t in WC.OUTER_THEMES:
		yuvali[String(t)] = true
	for c in WC.CORE:
		yuvali[String((c as Dictionary).get("theme", ""))] = true

	var temalar: Dictionary = {}
	for a in arenalar:
		var ad := String((a as Dictionary).get("id", "?"))
		var tema := String((a as Dictionary).get("theme", ""))
		if tema == "":
			hatalar.append("arena '%s' temasız — dünyada yeri olamaz" % ad)
			continue
		temalar[tema] = ad
		# ── ÖLÇÜT 1: İNŞA YUVASI VAR MI ────────────────────────────────────
		if not yuvali.has(tema):
			hatalar.append("arena '%s' (tema '%s') NE CORE'da NE OUTER_THEMES'te — görevleri boş meydanda geçer, yıkım görevleri kazanılamaz"
				% [ad, tema])
		# ── ÖLÇÜT 2: ZEMİN TONU VAR MI ─────────────────────────────────────
		# Tonu olmayan bölge komşusuyla aynı renkte olur ve oyuncu bölge
		# değiştiğini göremez; ölçülen doygunluk kusurunun kaynağı buydu.
		if not WC.PATCH_TONES.has(tema):
			hatalar.append("arena '%s' (tema '%s') PATCH_TONES'ta yok — zemini komşusundan ayrışmaz"
				% [ad, tema])

	# ── ÖLÇÜT 3: GÖREVLERİN ARENASI GERÇEKTEN VAR MI ───────────────────────
	# Kampanya var olmayan bir arenaya görev dağıtıyorsa o görevler ulaşılamaz.
	var kf := FileAccess.open("res://data/content/campaign_missions.json", FileAccess.READ)
	if kf != null:
		var kv = JSON.parse_string(kf.get_as_text())
		kf.close()
		var arena_idler: Dictionary = {}
		for a2 in arenalar:
			arena_idler[String((a2 as Dictionary).get("id", ""))] = true
		if kv is Dictionary and (kv as Dictionary).has("arenas"):
			var kamp: Dictionary = (kv as Dictionary)["arenas"]
			var yetim := 0
			for k in kamp.keys():
				if not arena_idler.has(String(k)):
					hatalar.append("kampanya '%s' arenasına görev dağıtıyor ama böyle bir arena YOK"
						% String(k))
					yetim += 1
					if yetim >= 3:
						break

	# ── ÖLÇÜT 3b: HER ARENA ULAŞILABİLİR Mİ ───────────────────────────────
	#
	# GENİŞLEMENİN EN SİNSİ BAŞARISIZLIĞI. Arena eklemek kolaydır; oyuncunun
	# ORAYA GİDEBİLMESİ ayrı bir iştir. Görevi olmayan arena veride vardır,
	# oyunda yoktur: içerik sayacı "80 arena %100" der, oyuncu 10 görür.
	#
	# Aynı kusur bu depoda hikâyede ölçülmüştü: 160 bölüm yazılmış ama
	# takvim yüzünden 98'i oyuncuya HİÇ ulaşmıyordu. Sayı hedefi tutuyordu,
	# iş tutmuyordu.
	var gorevli: Dictionary = {}
	var kf2 := FileAccess.open("res://data/content/campaign_missions.json", FileAccess.READ)
	if kf2 != null:
		var kv2 = JSON.parse_string(kf2.get_as_text())
		kf2.close()
		if kv2 is Dictionary and (kv2 as Dictionary).has("arenas"):
			for k2 in ((kv2 as Dictionary)["arenas"] as Dictionary).keys():
				gorevli[String(k2)] = true
	var ulasilmaz := 0
	var ornek := ""
	for a5 in arenalar:
		var aid := String((a5 as Dictionary).get("id", ""))
		if not gorevli.has(aid):
			ulasilmaz += 1
			if ornek == "":
				ornek = aid
	if ulasilmaz > 0:
		hatalar.append("%d/%d arena ULAŞILAMAZ — hiç görevi yok (ör. '%s'). Sayaç %%100 der, oyuncu %d arena görür."
			% [ulasilmaz, arenalar.size(), ornek, arenalar.size() - ulasilmaz])

	# ── ÖLÇÜT 4: KAP = BÖLGE — AYNI ANDA KAÇI İNŞA EDİLİYOR ────────────────
	#
	# Bu ölçüt önce "toplam arena ≤ yuva kapasitesi" diyordu ve 80 arenada
	# düşecekti (kapasite 72). Ama asıl soru TOPLAM değil: dünyada aynı anda
	# kaç arena inşa ediliyor?
	#
	# bibo-market'te ölçülen ders: içerik KAPLARA girer, aynı anda azı aktif
	# olur (24 zincir tek tahtada %67 kilit üretmişti). Burada kap BÖLGE:
	# 8 bölge × 10 arena = 80, ama tek seferde 10'u inşa edilir.
	#
	# Ölçülen şey artık BÖLGE BAŞINA arena sayısının kapasiteye sığması.
	var hucre: int = (WC.CELLS as Array).size()
	var kapasite: int = hucre * hucre + (WC.CORE as Array).size()
	var bolge_say: Dictionary = {}
	for a3 in arenalar:
		var b := int((a3 as Dictionary).get("bolge", 0))
		bolge_say[b] = int(bolge_say.get(b, 0)) + 1
	for b2 in bolge_say.keys():
		if int(bolge_say[b2]) > kapasite:
			hatalar.append("bölge %d'de %d arena var, dünya kapasitesi %d — fazlası inşa edilemez"
				% [int(b2), int(bolge_say[b2]), kapasite])
	if bolge_say.is_empty():
		hatalar.append("hiçbir arenada 'bolge' alanı yok — kap yapısı kurulmamış")

	# ── ÖLÇÜT 5: BÖLGE İÇİNDE TEMA TEKRARI YASAK ───────────────────────────
	#
	# İki arena aynı temayı paylaşırsa dünyada AYNI NOKTAYA düşerler:
	# `spawn_point(tema)` tek bir konum döndürür. Görev yarıçapları üst üste
	# biner ve oyuncu hangi arenada olduğunu anlayamaz. Bölgeler ARASINDA
	# tekrar serbesttir — aynı anda tek bölge inşa edilir.
	var bolge_tema: Dictionary = {}
	for a4 in arenalar:
		var b3 := int((a4 as Dictionary).get("bolge", 0))
		var t3 := String((a4 as Dictionary).get("theme", ""))
		var anahtar := "%d/%s" % [b3, t3]
		if bolge_tema.has(anahtar):
			hatalar.append("bölge %d içinde '%s' teması iki arenada ('%s' ve '%s') — dünyada üst üste binerler"
				% [b3, t3, String(bolge_tema[anahtar]),
				   String((a4 as Dictionary).get("id", "?"))])
		bolge_tema[anahtar] = String((a4 as Dictionary).get("id", "?"))

	if hatalar.is_empty():
		print("[arena_yuva] PASS — %d arena · %d bölge · %d tema · yuva+ton tam · bölge içi tekrar yok · hepsi ulaşılabilir · kapasite %d"
			% [arenalar.size(), bolge_say.size(), temalar.size(), kapasite])
		quit(0)
	else:
		for h in hatalar:
			print("[arena_yuva] HATA: %s" % h)
		quit(1)
