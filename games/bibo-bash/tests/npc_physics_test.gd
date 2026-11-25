extends SceneTree
## NPC FİZİK VE DAVRANIŞ TESTİ — "havada uçanlar, üst üste çıkanlar, daire çizenler".
##
## Kullanıcı bu üç saçmalığı ekranda gördü ve bildirdi. Üçünün de kökü koddaydı:
##
##   1) HAVADA DONMA — `_physics_process` içinde uzak NPC için koşulsuz `return`
##      vardı ve bu satır YERÇEKİMİNDEN ÖNCE geliyordu. Yumrukla havalanan bir
##      yaya, oyuncu 45 m uzaklaşınca havada asılı kalıyordu.
##
##   2) DAİRE ÇİZME / UÇMA — `flying_orbit_buff` arketipi vatandaşı oyuncunun
##      7 m çevresinde 3 m YÜKSEKTE sürekli döndürüyor, `velocity.y` doğrudan
##      yazıldığı için yerçekimi hiç uygulanmıyordu.
##
##   3) ÜST ÜSTE BİNME — ayrışma yarıçapı ve çarpışma kapsülü KUTU FİGÜRÜN
##      ölçülerine göre ayarlanmıştı; kalabalık insan modeline geçince gövde
##      genişliği ~0.50 m'ye düştü ve eski değerler gövdeye uymaz oldu.
##
## Bu test üçünü de sayıyla bağlar. Gözle yakalanan bir kusurun sessizce geri
## dönmesini engellemenin tek yolu ölçüye çevirmektir.

const YERCEKIMI_TOLERANS := 0.05   # m — bu kadar hareketsizlik "donmuş" sayılır


func _initialize() -> void:
	var hata := 0
	var kod := load("res://scripts/entities/npc_actor.gd")
	var kaynak: String = FileAccess.get_file_as_string(
		"res://scripts/entities/npc_actor.gd")

	# ── 1) UZAK NPC YERÇEKİMİNDEN MUAF OLAMAZ ────────────────────────────────
	# Kaynak denetimi: `if _far:` bloğunun içinde `_gravity` geçmeli. Çalışma
	# zamanında bunu kurmak tam bir sahne + oyuncu + 45 m mesafe gerektirir;
	# hatanın kendisi ise tek bir yapısal koşuldur — orada ölçmek doğrusu.
	var i_far := kaynak.find("if _far:")
	var i_match := kaynak.find("match _state:")
	if i_far < 0 or i_match < 0 or i_far > i_match:
		print("✗ `if _far:` bloğu bulunamadı — test kaynakla uyumsuz")
		hata += 1
	else:
		var blok := kaynak.substr(i_far, i_match - i_far)
		if not blok.contains("_gravity"):
			print("✗ UZAK NPC DÜŞMÜYOR: `if _far:` bloğu yerçekimi uygulamadan dönüyor")
			hata += 1
		elif not blok.contains("move_and_slide"):
			print("✗ UZAK NPC DÜŞMÜYOR: yerçekimi var ama `move_and_slide` yok")
			hata += 1
		else:
			print("✓ uzak NPC yerçekimine tabi (blokta _gravity + move_and_slide var)")

	# ── 2) HİÇBİR DAVRANIŞ VATANDAŞI UÇURAMAZ ────────────────────────────────
	# `velocity.y` yalnız yerçekimi satırında yazılmalı. Bir davranışın dikey
	# hızı doğrudan sürmesi, o NPC'nin zeminden kopması demektir.
	var dikey_yazim := 0
	for satir in kaynak.split("\n"):
		var s := satir.strip_edges()
		if s.begins_with("#") or s.begins_with("##"):
			continue
		if s.begins_with("velocity.y") and not s.contains("_gravity"):
			dikey_yazim += 1
			print("   şüpheli dikey hız yazımı: %s" % s)
	if dikey_yazim > 0:
		print("✗ UÇAN NPC: %d yerde `velocity.y` yerçekimi dışında sürülüyor" % dikey_yazim)
		hata += 1
	else:
		print("✓ dikey hız yalnız yerçekimiyle sürülüyor — uçan vatandaş yok")

	# ── 3) GÖVDE ÖLÇÜLERİ İNSAN MODELİNE UYMALI ──────────────────────────────
	# Kalabalık `HumanRig` kullanıyor. Kapsül ve ayrışma yarıçapı hâlâ kutu
	# figürün ölçülerinde kalırsa yayalar birbirinden metrelerce uzakta durur.
	if not kaynak.contains("HUMAN_RIG.attach"):
		print("✗ kalabalık insan rig'i kullanmıyor")
		hata += 1
	else:
		print("✓ kalabalık HumanRig kullanıyor")

	var sep: float = float(kod.get("SEP_RADIUS"))
	if sep > 2.0:
		print("✗ AYRIŞMA YARIÇAPI KUTU FİGÜRE AİT: %.2f (insan gövdesi için ≤ 2.0)" % sep)
		hata += 1
	else:
		print("✓ ayrışma yarıçapı insan gövdesine uygun: %.2f" % sep)

	var sahne: String = FileAccess.get_file_as_string("res://scenes/npc/Bystander.tscn")
	var yaricap := _tscn_sayi(sahne, "radius")
	var yukseklik := _tscn_sayi(sahne, "height")
	# İnsan figürü rig 1.05 ≈ 1.89 m boy, ~0.50 m genişlik.
	if yaricap > 0.40:
		print("✗ ÇARPIŞMA KAPSÜLÜ FAZLA GENİŞ: yarıçap %.2f (insan için ≤ 0.40)" % yaricap)
		hata += 1
	elif yukseklik > 2.0:
		print("✗ ÇARPIŞMA KAPSÜLÜ FAZLA UZUN: %.2f m (gövde 1.89 m)" % yukseklik)
		hata += 1
	else:
		print("✓ çarpışma kapsülü gövdeye uygun: r=%.2f h=%.2f" % [yaricap, yukseklik])

	# ── 4) IZGARA HÜCRESİ AYRIŞMA YARIÇAPINDAN BÜYÜK KALMALI ─────────────────
	# Değilse komşu taraması eksik kalır ve ayrışma sessizce çalışmaz.
	var hucre: float = float(kod.get("CELL"))
	if hucre < sep:
		print("✗ IZGARA HÜCRESİ (%.2f) AYRIŞMA YARIÇAPINDAN (%.2f) KÜÇÜK" % [hucre, sep])
		hata += 1
	else:
		print("✓ ızgara hücresi yarıçaptan büyük: %.2f ≥ %.2f" % [hucre, sep])

	print("\n[npc_physics] hata: %d -> %s" % [hata, "PASS" if hata == 0 else "FAIL"])
	quit(hata)


## `.tscn` içindeki `anahtar = sayı` satırından değeri oku.
func _tscn_sayi(metin: String, anahtar: String) -> float:
	for satir in metin.split("\n"):
		var s := satir.strip_edges()
		if s.begins_with(anahtar + " ="):
			return float(s.split("=")[1].strip_edges())
	return -1.0
