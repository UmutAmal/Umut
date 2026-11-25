extends SceneTree
## KURBAN TASARIMI — MAĞAZA GÜVENLİĞİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — YAYIN ENGELİ OLABİLECEK TEK MADDE
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLEN DURUM (2026-08-20): `npc_actor.gd` **bütün** NPC'lere 11 gerçekçi
## insan modelinden birini takıyordu — robot ve drone arketipleri dahil.
## `npc_bystander` savunmasız bir yayaydı ve ona vurmak `cosmetics.json`
## içinde `per_bop: 20` ile ÖDÜLLENDİRİLİYORDU.
##
## İki ayrı sorun:
##   1. **Mizah ölüyor.** McGraw & Warren iyicil-ihlal kuramı: bir şey komik
##      olabilmek için hem ihlal hem ZARARSIZ olmalı. Gerçekçi bir insanın
##      acı çekmesi ihlali "iyicil" olmaktan çıkarır.
##   2. **Derecelendirme riski.** Mağaza kurulları gerçekçi insana yönelik
##      ödüllendirilmiş şiddeti yaş sınırı yükselten etken sayar.
##
## Bu test o durumun geri gelmesini kalıcı olarak engeller. Düşerse
## yayınlanmamalıdır — bu yüzden kapıya bağlı.

const ARKETIP := "res://data/content/npc_archetypes.json"
const IZINLI := ["robot", "balon", "sisme", "kukla"]

func _initialize() -> void:
	var hatalar: Array[String] = []

	# ── 1) HER ARKETİPİN RİG'İ VAR VE İNSAN DEĞİL ──────────────────────────
	var f := FileAccess.open(ARKETIP, FileAccess.READ)
	if f == null:
		print("[kurban] HATA: npc_archetypes.json yok")
		quit(1)
		return
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	var liste: Array = []
	if v is Dictionary and (v as Dictionary).has("archetypes"):
		liste = (v as Dictionary)["archetypes"]
	elif v is Array:
		liste = v
	if liste.is_empty():
		print("[kurban] HATA: arketip listesi boş")
		quit(1)
		return

	for a in liste:
		var ad := String((a as Dictionary).get("id", "?"))
		var rig := String((a as Dictionary).get("rig", ""))
		if rig == "":
			hatalar.append("'%s' rig alanı YOK — varsayılana düşer ve kimliği kaybolur" % ad)
		elif not IZINLI.has(rig):
			hatalar.append("'%s' izinli olmayan rig kullanıyor: '%s' (izinli: %s)"
				% [ad, rig, str(IZINLI)])

	# ── 2) KOD İNSAN RİG'İNİ ÇAĞIRMIYOR — testin çekirdeği ─────────────────
	# Veri doğru olsa bile kod hâlâ insan takıyor olabilir. Kaynak okunur.
	var kf := FileAccess.open("res://scripts/entities/npc_actor.gd", FileAccess.READ)
	if kf == null:
		hatalar.append("npc_actor.gd okunamadı")
	else:
		var kaynak := kf.get_as_text()
		kf.close()
		# Yorum satırlarını at: gerekçe yorumunda "HumanRig" geçiyor ve
		# niyet beyanını çalışan kod sanmak sahte alarm üretir.
		var kod := ""
		for satir in kaynak.split("\n"):
			var temiz := satir.split("#")[0]
			kod += temiz + "\n"
		if kod.contains("human_rig") or kod.contains("HumanRig") or kod.contains("HUMAN_RIG"):
			hatalar.append("npc_actor.gd hâlâ insan rig'i çağırıyor — yumruklanan NPC insan görünür")
		if not kod.contains("hedef_rig"):
			hatalar.append("npc_actor.gd hedef rig'ini kullanmıyor")

	# ── 3) İKİ DOĞUM YOLU DA RİG'İ TAŞIYOR MU ──────────────────────────────
	# Biri unutulursa o yoldan doğan NPC'ler varsayılana düşer ve arketipin
	# kimliği sessizce kaybolur — ekranda hata yok, yalnız yanlış figür.
	for yol in ["res://scripts/systems/scene_composer.gd",
			"res://scripts/systems/arena_builder.gd"]:
		var sf := FileAccess.open(yol, FileAccess.READ)
		if sf == null:
			hatalar.append("%s okunamadı" % yol)
			continue
		var st := sf.get_as_text()
		sf.close()
		if not st.contains("rig_turu"):
			hatalar.append("%s NPC doğururken rig türünü taşımıyor" % yol.get_file())

	# ── 4) HEDEF RİG'İ DÖRT TÜRÜ DE KURABİLİYOR MU ─────────────────────────
	var HR = load("res://scripts/systems/hedef_rig.gd")
	if HR == null:
		hatalar.append("hedef_rig.gd yüklenemedi")
	else:
		for t in IZINLI:
			var kok := Node3D.new()
			root.add_child(kok)
			var r = HR.attach(kok, t, 1.0)
			if r == null:
				hatalar.append("'%s' rig'i kurulamadı" % t)
				continue
			# Görünür bir şey üretmiş olmalı; boş rig sahnede hiçbir şey
			# göstermez ve NPC görünmez bir hayalete döner.
			var mesh_sayisi := 0
			for c in r.get_children():
				if c is MeshInstance3D:
					mesh_sayisi += 1
			if mesh_sayisi < 2:
				hatalar.append("'%s' rig'i yalnız %d parça üretti — görünmez NPC riski"
					% [t, mesh_sayisi])

	if hatalar.is_empty():
		print("[kurban] PASS — %d arketip · hepsi cansız hedef (%s) · insan rig'i çağrısı yok · iki doğum yolu da taşıyor"
			% [liste.size(), ", ".join(IZINLI)])
		quit(0)
	else:
		for h in hatalar:
			print("[kurban] HATA: %s" % h)
		quit(1)
