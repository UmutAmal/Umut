extends SceneTree
## KADRO BÜTÜNLÜĞÜ — NPC + PATRON. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — İKİ SESSİZ KUSUR ÖLÇÜLDÜ
## ═══════════════════════════════════════════════════════════════════════════
##
## **1. PATRON YEDEK YOLU.** `main.gd` patronu arena eşleşmesiyle seçiyor;
## eşleşme yoksa yedeğe düşüyor. Ölçüldü: altı patronun ikisi **hiç var
## olmayan** arenalara bağlıydı (`gallery_arcade`, `night_ink_plaza`) ve
## 80 arenanın **74'ü** yedek yola düşüp **aynı patronu** çıkarıyordu.
## İçerik sayacı "patron var" der, oyuncu tek patron görür.
##
## **2. TAKMA AD AYRIŞMASI.** `NPC_ALIAS` eski altı KİMLİĞİ tutuyordu; kadro
## 48'e çıkınca yedi takma adın yedisi de boşa düştü. Prop ailelerinde
## yaşanan ayrışmanın aynısı — kimlik yerine DAVRANIŞ eşlenmeliydi.

const IZINLI_RIG := ["robot", "balon", "sisme", "kukla"]
const DESEN := ["slam", "sweep", "charge", "spin"]

func _initialize() -> void:
	var hatalar: Array[String] = []

	var npc: Array = _json("res://data/content/npc_archetypes.json").get("archetypes", [])
	var boss: Array = _json("res://data/content/bosses.json").get("bosses", [])
	var arena: Array = _json("res://data/content/arenas.json").get("arenas", [])

	if npc.size() < 48:
		hatalar.append("%d NPC arketipi — 48 olmalı" % npc.size())
	if boss.size() < 48:
		hatalar.append("%d patron — 48 olmalı" % boss.size())

	var arena_id: Dictionary = {}
	var arena_bolge: Dictionary = {}
	for a in arena:
		var d: Dictionary = a
		arena_id[String(d.get("id", ""))] = true
		arena_bolge[String(d.get("id", ""))] = int(d.get("bolge", 0))

	# ── 1) HER PATRON GERÇEK BİR ARENAYA BAĞLI ─────────────────────────────
	var aff: Dictionary = {}
	for b in boss:
		var bd: Dictionary = b
		var bid := String(bd.get("id", ""))
		var af := String(bd.get("arena_affinity", ""))
		if af == "":
			hatalar.append("'%s' arena bağı yok" % bid)
		elif not arena_id.has(af):
			hatalar.append("'%s' VAR OLMAYAN arenaya bağlı: '%s' — yedek yola düşer ve hep aynı patron çıkar"
				% [bid, af])
		elif aff.has(af):
			hatalar.append("'%s' arenasına iki patron bağlı ('%s' ve '%s') — biri hiç seçilmez"
				% [af, String(aff[af]), bid])
		else:
			aff[af] = bid
			# Patron kendi bölgesinin arenasına bağlı olmalı.
			if int(bd.get("bolge", -1)) != int(arena_bolge.get(af, -1)):
				hatalar.append("'%s' (bölge %d) başka bölgenin arenasına bağlı: '%s' (bölge %d)"
					% [bid, int(bd.get("bolge", -1)), af, int(arena_bolge.get(af, -1))])
		if not DESEN.has(String(bd.get("pattern", ""))):
			hatalar.append("'%s' tanımsız desen: '%s'" % [bid, String(bd.get("pattern", ""))])

	# ── 2) HER BÖLGENİN KENDİ PATRONU VAR MI — yedek yolun şartı ───────────
	var bolge_patron: Dictionary = {}
	for b2 in boss:
		bolge_patron[int((b2 as Dictionary).get("bolge", -1))] = true
	for bi in 8:
		if not bolge_patron.has(bi):
			hatalar.append("bölge %d'nin hiç patronu yok — o bölgede yedek başka bölgeden seçer, kimlik bozulur" % bi)

	# ── 3) NPC: DAVRANIŞ VE RİG GEÇERLİ Mİ ─────────────────────────────────
	var bolge_dav: Dictionary = {}
	for n in npc:
		var nd: Dictionary = n
		var nid := String(nd.get("id", ""))
		var rig := String(nd.get("rig", ""))
		if not IZINLI_RIG.has(rig):
			hatalar.append("'%s' izinsiz rig: '%s' — insan rig'i mağaza riskidir" % [nid, rig])
		var dav := String(nd.get("behavior", ""))
		if dav == "":
			hatalar.append("'%s' davranışsız" % nid)
		var anahtar := "%d/%s" % [int(nd.get("bolge", -1)), dav]
		if bolge_dav.has(anahtar):
			hatalar.append("bölge %d'de '%s' davranışı iki kez — biri seçilmez"
				% [int(nd.get("bolge", -1)), dav])
		bolge_dav[anahtar] = true

	# ── 4) ARENALARIN İSTEDİĞİ HER ROL ÇÖZÜLEBİLİYOR MU — çekirdek ─────────
	# `resolve_npc` rolü DAVRANIŞA eşliyor. Arenaların istediği bir rol
	# hiçbir davranışa eşlenmiyorsa o NPC sessizce varsayılana düşer.
	var CDB := load("res://scripts/data/content_db.gd")
	var rol_dav: Dictionary = CDB.ROL_DAVRANIS
	var istenen: Dictionary = {}
	for a2 in arena:
		for nm in (a2 as Dictionary).get("npc_mix", []):
			istenen[String((nm as Dictionary).get("archetype", ""))] = true
	var mevcut_dav: Dictionary = {}
	for n2 in npc:
		mevcut_dav[String((n2 as Dictionary).get("behavior", ""))] = true
	for r in istenen.keys():
		var rr := String(r)
		if not rol_dav.has(rr):
			hatalar.append("arenalar '%s' rolünü istiyor ama ROL_DAVRANIS'ta yok" % rr)
		elif not mevcut_dav.has(String(rol_dav[rr])):
			hatalar.append("'%s' rolü '%s' davranışına eşleniyor ama o davranışta hiç NPC yok"
				% [rr, String(rol_dav[rr])])

	# ── 5) HER BÖLGE HER ROLÜ KARŞILAYABİLİYOR MU ──────────────────────────
	for bi2 in 8:
		for r2 in istenen.keys():
			var dav2 := String(rol_dav.get(String(r2), ""))
			if dav2 == "":
				continue
			if not bolge_dav.has("%d/%s" % [bi2, dav2]):
				hatalar.append("bölge %d '%s' rolünü karşılayamıyor ('%s' davranışı yok)"
					% [bi2, String(r2), dav2])

	if hatalar.is_empty():
		print("[kadro] PASS — %d NPC · %d patron · hepsi gerçek arenaya bağlı · 8 bölge tüm rolleri karşılıyor"
			% [npc.size(), boss.size()])
		quit(0)
	else:
		for h in hatalar:
			print("[kadro] HATA: %s" % h)
		quit(1)


func _json(yol: String) -> Dictionary:
	var f := FileAccess.open(yol, FileAccess.READ)
	if f == null:
		return {}
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	return v if v is Dictionary else {}
