extends SceneTree
## MALZEMEYE GÖRE KIRILMA SESİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLEN KUSUR: `audio_director.play_impact()` her kırılmada `break_wood`
## çalıyordu — **64 prop ailesinin hepsi tahta sesi çıkarıyordu.** Cam şişe de
## tahta gibi çatırdıyor, metal panel de. Kırmak bu oyunun ÇEKİRDEK FİİLİ;
## en çok tekrarlanan anın tek sesi olması en pahalı kusurdur.
##
## Aynı kusur bibo-market'te zincir sesleri için ölçülüp düzeltilmişti.
##
## Üç sessiz hata ölçülüyor:
##   1. Bir malzemenin bankası hiç tanımlı değil → o malzeme tahta sesi çıkarır
##   2. Bankadaki dosya diskte yok → o malzeme SESSİZ kırılır
##   3. İki doğum yolundan biri malzemeyi taşımıyor → kusur YARI düzelmiş olur

const MALZEMELER := ["tahta", "metal", "cam", "kumas", "tas", "plastik"]

func _initialize() -> void:
	var hatalar: Array[String] = []

	# ── 1) HER MALZEMENİN BANKASI TANIMLI MI ───────────────────────────────
	var f := FileAccess.open("res://scripts/systems/audio_director.gd", FileAccess.READ)
	if f == null:
		print("[malzeme_sesi] HATA: audio_director.gd okunamadı")
		quit(1)
		return
	var kaynak := f.get_as_text()
	f.close()
	for m in MALZEMELER:
		if not kaynak.contains('_bank("kir_%s"' % m):
			hatalar.append("'%s' malzemesinin bankası yok — tahta sesi çıkarır" % m)

	# ── 2) BANKADAKİ DOSYALAR DİSKTE VAR MI ────────────────────────────────
	# Banka tanımlı ama dosya yoksa o malzeme SESSİZ kırılır: ekranda parça
	# uçar, kulakta hiçbir şey yok. Sessiz kırılma, yanlış sesten kötüdür.
	var toplam := 0
	for m2 in MALZEMELER:
		var i := kaynak.find('_bank("kir_%s"' % m2)
		if i < 0:
			continue
		var son := kaynak.find("])", i)
		var parca := kaynak.substr(i, son - i)
		var adlar := 0
		for satir in parca.split('"'):
			if satir.begins_with("impact") or satir.begins_with("footstep"):
				adlar += 1
				toplam += 1
				var yol := "res://assets/audio/sfx/%s.ogg" % satir
				if not ResourceLoader.exists(yol):
					hatalar.append("'%s' bankasındaki dosya diskte yok: %s — SESSİZ kırılır"
						% [m2, satir])
		if adlar < 2:
			hatalar.append("'%s' bankasında %d dosya — en az 2 olmalı (tekrar yorgunluğu)"
				% [m2, adlar])

	# ── 3) MALZEMELER BİRBİRİNDEN FARKLI AİLE KULLANIYOR MU ────────────────
	# İki malzeme aynı ses ailesini kullanıyorsa kulakta ayırt edilemezler ve
	# altı malzeme pratikte beşe iner.
	var aile: Dictionary = {}
	for m3 in MALZEMELER:
		var i2 := kaynak.find('_bank("kir_%s"' % m3)
		if i2 < 0:
			continue
		var son2 := kaynak.find("])", i2)
		var p2 := kaynak.substr(i2, son2 - i2)
		var ilk := ""
		for s2 in p2.split('"'):
			if s2.begins_with("impact") or s2.begins_with("footstep"):
				# aile adı = son "_NNN" ekini at
				var parcalar := s2.rsplit("_", true, 1)
				ilk = parcalar[0] if parcalar.size() > 1 else s2
				break
		if ilk == "":
			continue
		if aile.has(ilk):
			hatalar.append("'%s' ve '%s' AYNI ses ailesini kullanıyor ('%s') — kulakta ayrılmazlar"
				% [String(aile[ilk]), m3, ilk])
		aile[ilk] = m3

	# ── 4) İKİ DOĞUM YOLU DA MALZEMEYİ TAŞIYOR MU — çekirdek ───────────────
	# Biri unutulursa o yoldan doğan proplar varsayılana düşer: kusur YARI
	# düzelmiş olur, ki en aldatıcı hâlidir. Aynı tuzak NPC rig'inde yaşandı.
	for yol2 in ["res://scripts/systems/arena_builder.gd",
			"res://scripts/systems/scene_composer.gd"]:
		var sf := FileAccess.open(yol2, FileAccess.READ)
		if sf == null:
			hatalar.append("%s okunamadı" % yol2)
			continue
		var st := sf.get_as_text()
		sf.close()
		# ── YORUM DEĞİL, GERÇEK ATAMA ARANIR ──────────────────────────────
		# İlk sürüm `st.contains("malzeme")` diyordu ve GEREKÇE YORUMUNDA
		# geçen kelimeyi de sayıyordu: atamayı silsem bile yorum kalıyor ve
		# test geçiyordu. `his.py` aynı hatayı yapıp "titreşim" kelimesini
		# yorumdan okumuştu — kanal sayımı yalnız ÇALIŞAN KODA bakmalı.
		var kod2 := ""
		for satir2 in st.split("\n"):
			kod2 += satir2.split("#")[0] + "\n"
		if not kod2.contains(".malzeme ="):
			hatalar.append("%s prop doğururken malzemeyi ATAMIYOR — o yoldan doğan proplar tahta sesi çıkarır"
				% yol2.get_file())

	# ── 5) PROP AİLELERİNİN MALZEMESİ TANIMLI KÜMEDEN Mİ ───────────────────
	var pf := FileAccess.open("res://data/content/prop_families.json", FileAccess.READ)
	if pf != null:
		var pv = JSON.parse_string(pf.get_as_text())
		pf.close()
		var kullanilan: Dictionary = {}
		for a in (pv as Dictionary).get("families", []):
			var mm := String((a as Dictionary).get("malzeme", ""))
			if mm == "":
				hatalar.append("'%s' malzemesiz" % String((a as Dictionary).get("id", "?")))
			elif not MALZEMELER.has(mm):
				hatalar.append("'%s' tanımsız malzeme: '%s' — bankası yok, sessiz kırılır"
					% [String((a as Dictionary).get("id", "?")), mm])
			else:
				kullanilan[mm] = true
		# Kullanılmayan malzeme = ölü banka.
		for m4 in MALZEMELER:
			if not kullanilan.has(m4):
				hatalar.append("'%s' bankası var ama hiçbir prop ailesi kullanmıyor — ölü banka" % m4)

	if hatalar.is_empty():
		print("[malzeme_sesi] PASS — %d malzeme · %d ses dosyası · hepsi ayrı aile · iki doğum yolu da taşıyor"
			% [MALZEMELER.size(), toplam])
		quit(0)
	else:
		for h in hatalar:
			print("[malzeme_sesi] HATA: %s" % h)
		quit(1)
