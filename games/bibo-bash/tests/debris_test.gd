extends SceneTree
## ENKAZ ÇEŞİTLİLİĞİ TESTİ — "her prop aynı enkaz veriyor" şikâyetinin ölçüsü.
##
## Kullanıcı bunu defalarca söyledi. Sebep koddaydı: sekiz malzemelik `BreakLab`
## profili yazılmış ama `shatter()` DEPODA HİÇBİR YERDEN ÇAĞRILMIYORDU;
## `BreakableProp` kendi genel yolunu kullanıp her prop için aynı 0.3³ küpten
## `debris_count` tane üretiyordu. Yani çeşitlilik yazılmış ama bağlanmamıştı.
## Bu test o durumun sessizce geri gelmesini engeller.
##
## ÖLÇÜT: oyundaki prop modelleri birden çok malzemeye dağılmalı, her malzeme
## çiftinin enkaz imzası (şekil, parça sayısı, yerçekimi, sekme, ömür, saçılma)
## ayrışmalı ve kırılma yolu BreakLab'den geçmeli.

func _initialize() -> void:
	var hata := 0
	var db := load("res://scripts/data/content_db.gd")
	var models: Dictionary = {}
	for k in ["PROP_MODELS", "MODELS", "PROP_MODEL", "PROPS"]:
		var v = db.get(k)
		if typeof(v) == TYPE_DICTIONARY and not (v as Dictionary).is_empty():
			models = v
			break
	print("prop modeli sayısı: %d" % models.size())
	var sayim := {}
	for k in models.keys():
		var yol: String = String(models[k])
		if not yol.ends_with(".glb") and not yol.ends_with(".gltf"):
			continue
		var m: String = BreakLab.guess_material(yol)
		sayim[m] = int(sayim.get(m, 0)) + 1
		print("  %-22s → %-10s (%s)" % [String(k), m, BreakLab.label_of(m)])
	print("malzeme dağılımı: %s" % str(sayim))
	if sayim.size() < 3:
		print("  ✗ proplar en az 3 farklı malzemeye dağılmalı")
		hata += 1
	else:
		print("  ✓ %d farklı malzeme kullanılıyor" % sayim.size())

	# ── BİLİNEN DOSYA ADLARI DOĞRU SINIFLANIYOR MU ─────────────────────────
	# İlk sürümde "car" anahtarı "CARdboardBoxClosed" içinde eşleşiyor ve karton
	# kutu METAL çıkıyordu. Anahtar listesi bir metin eşleşmesi olduğu için bu
	# hata sınıfı sessizce geri gelebilir; birkaç bilinen dosya sabitlenir.
	var beklenen := {
		"cardboardBoxClosed.glb": "cardboard",
		"cardboardBoxOpen.glb": "cardboard",
		"plantSmall1.glb": "foliage",
		"chairRounded.glb": "wood",
		"desk.glb": "wood",
		"planter.glb": "stone",
		"lampRoundFloor.glb": "glass",
		"bench.glb": "wood",
		"trashcan.glb": "metal",
		"carSedan.glb": "metal",
	}
	for f in beklenen.keys():
		var got: String = BreakLab.guess_material("res://assets/models/props/" + String(f))
		if got != String(beklenen[f]):
			print("  ✗ %-26s → %s (beklenen %s)" % [f, got, beklenen[f]])
			hata += 1
	if hata == 0:
		print("  ✓ bilinen %d dosya adı doğru sınıflanıyor" % beklenen.size())

	# ── PROFİLLER GERÇEKTEN AYRIŞIYOR MU ────────────────────────────────────
	# İki malzemenin profili birbirinin aynısıysa, ikisi arasında seçim yapmak
	# oyuncu için görünmez bir fark demektir — yani çeşitlilik kâğıt üstünde kalır.
	var alanlar := ["shape", "chunks", "grav", "bounce", "life", "scatter"]
	var mats: Array = BreakLab.PROFILES.keys()
	var en_yakin := 99
	var en_yakin_cift := ""
	for i in mats.size():
		for j in range(i + 1, mats.size()):
			var a: Dictionary = BreakLab.PROFILES[mats[i]]
			var b: Dictionary = BreakLab.PROFILES[mats[j]]
			var farkli := 0
			for f in alanlar:
				if typeof(a[f]) == TYPE_STRING:
					if String(a[f]) != String(b[f]):
						farkli += 1
				elif absf(float(a[f]) - float(b[f])) / maxf(absf(float(a[f])), 0.001) > 0.20:
					farkli += 1
			if farkli < en_yakin:
				en_yakin = farkli
				en_yakin_cift = "%s ↔ %s" % [mats[i], mats[j]]
	print("profil sayısı: %d · en az ayrışan çift: %s (%d/%d alan)"
		% [mats.size(), en_yakin_cift, en_yakin, alanlar.size()])
	if en_yakin < 2:
		print("  ✗ iki malzeme profili birbirine fazla benziyor")
		hata += 1
	else:
		print("  ✓ her malzeme çiftinde en az %d alan farklı" % en_yakin)

	# ── KÜP ENKAZ YOLU GERİ GELMESİN ────────────────────────────────────────
	var src := FileAccess.get_file_as_string("res://scripts/entities/breakable_prop.gd")
	if src.find("BreakLab.shatter") < 0:
		print("  ✗ BreakableProp artık BreakLab.shatter çağırmıyor —"
			+ " genel küp enkaz yolu geri gelmiş")
		hata += 1
	else:
		print("  ✓ prop kırılması BreakLab üzerinden geçiyor")
	if src.find("BoxMesh.new()") >= 0:
		print("  ✗ eski küp enkaz kodu hâlâ duruyor")
		hata += 1

	# ── SAYI POP'U: kırınca kazanç havada belirmeli ─────────────────────────
	if src.find("SCORE_POP") < 0:
		print("  ✗ kırılmada sayı pop'u yok — oyuncu kazancı olayın yerinde görmüyor")
		hata += 1
	else:
		print("  ✓ kırılmada sayı pop'u var")

	# ── KOMBO GÖSTERGESİ EZİLMESİN ─────────────────────────────────────────
	var hud := FileAccess.get_file_as_string("res://scripts/ui/hud.gd")
	var fp := hud.find("func flash_pickup")
	var govde := hud.substr(fp, 700) if fp >= 0 else ""
	if fp < 0:
		print("  ✗ flash_pickup bulunamadı")
		hata += 1
	elif govde.find("_combo_label") >= 0:
		print("  ✗ toplama bildirimi hâlâ KOMBO etiketine yazıyor —"
			+ " jeton toplayınca kombo siliniyor")
		hata += 1
	else:
		print("  ✓ toplama bildirimi kombodan ayrı satırda")

	print("\nHATA: %d" % hata)
	quit(hata)
