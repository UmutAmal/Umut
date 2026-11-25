extends SceneTree
## KARAR YOĞUNLUĞU ÖLÇÜMÜ — birleştirme oyununun gerilimi gerçek mi?
##
## Birleştirme türünde tur içi karar tek bir kaynaktan doğar: TAHTA ALANI KIT
## OLMALI. Alan bolsa oyuncu her şeyi doğurur, sırayla birleştirir ve hiçbir
## seçim yapmaz — oyun bir "tıkla ve bekle"ye döner. Bu yüzden burada oynanış
## değil, GERİLİMİN KENDİSİ ölçülüyor:
##
##   1. Tahta gerçekten dolabiliyor mu (alan kıt mı)?
##   2. Üç zincir AYNI alanı paylaşıyor mu (yani birini büyütmek diğerinden
##      vazgeçmek anlamına geliyor mu)?
##   3. Kaynak harcamaları birbiriyle yarışıyor mu (fırın parası vs. diğerleri)?
##
## Bu ölçüm bir düzeltme değil, TEŞHİS: bibo-tumble'da aynı soruyu sorduğumda
## cevap "sıfır karar" çıkmıştı ve orada bir katman kurmak gerekti. Burada
## cevabın ne olduğunu varsaymadan görmek istiyorum.

var _m: Node
var _f := 0
var _bitti := false

func _initialize() -> void:
	seed(5150)
	_m = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 10:
		return false
	# TEK ATIŞ: ölçüm başarısız olsa bile `_process` bir daha girmemeli. İlk
	# sürümde bir hata `quit()` öncesinde çıkınca test her karede baştan
	# çalışıp 13 MB çıktı üretti.
	if _bitti:
		return true
	_bitti = true
	var hata := 0
	var kapasite: int = int(_m.SIZE) * int(_m.SIZE)

	# ── 1. ALAN KIT MI: tahtayı doldurmayı dene ─────────────────────────────
	var eklendi := 0
	for i in kapasite * 2:
		if not bool(_m.spawn_new()):
			break
		eklendi += 1
	var dolu: int = int(_m._count_items())
	print("tahta kapasitesi %d · doğurulabilen %d · son doluluk %d"
		% [kapasite, eklendi, dolu])
	if eklendi >= kapasite * 2:
		print("  ✗ tahta hiç dolmuyor — alan kıt değil, gerilim yok")
		hata += 1
	elif dolu < kapasite:
		print("  ✗ tahta kapasitesine ulaşmadan doğurma durdu (%d/%d)" % [dolu, kapasite])
		hata += 1
	else:
		print("  ✓ tahta doluyor: alan gerçekten kıt bir kaynak")

	# ── 2. ÜÇ ZİNCİR AYNI ALANI PAYLAŞIYOR MU ──────────────────────────────
	# Zincirlerin ayrı tahtaları olsaydı "hangisini büyüteyim" sorusu olmazdı.
	var zincirler := {}
	for c in _m.grid:
		if c != null and typeof(c) == TYPE_DICTIONARY:
			zincirler[int(c.get("chain", 0))] = int(zincirler.get(int(c.get("chain", 0)), 0)) + 1
	print("aynı tahtada bulunan zincirler: %s" % str(zincirler))
	if zincirler.size() < 2:
		print("  ✗ tek zincir tahtayı kaplıyor — zincirler arası takas yok")
		hata += 1
	else:
		print("  ✓ %d zincir aynı kıt alan için yarışıyor" % zincirler.size())

	# ── 3. BİRLEŞTİRME ALAN AÇIYOR MU ──────────────────────────────────────
	# Birleştirme yalnız kademe atlatıp alan açmıyorsa, dolu tahta ölü durumdur.
	var once: int = int(_m._count_items())
	var birlestirildi := false
	for a in kapasite:
		for b in kapasite:
			if a == b:
				continue
			var ca = _m.grid[a]
			var cb = _m.grid[b]
			if ca == null or cb == null:
				continue
			# KOMŞULUK ARANMAZ (2026-08-19): oyunun kuralı artık uzaktan
			# birleşmeye izin veriyor. Testin arama ölçütü oyunun kuralıyla
			# aynı kalmazsa test, oyuncunun yapabildiği hamleyi göremez ve
			# "kilit" diye yanlış rapor verir.
			if bool(_m._birlesebilir(a, b)):
				_m._merge(a, b)
				birlestirildi = true
				break
		if birlestirildi:
			break
	var sonra: int = int(_m._count_items())
	print("birleştirme: %d → %d parça" % [once, sonra])
	if not birlestirildi:
		print("  ✗ dolu tahtada birleştirilebilecek çift yok — kilit durumu")
		hata += 1
	elif sonra >= once:
		print("  ✗ birleştirme alan açmıyor")
		hata += 1
	else:
		print("  ✓ birleştirme alan açıyor: dolu tahta çözülebilir")

	# ── 4. HARCAMALAR BİRBİRİYLE YARIŞIYOR MU ──────────────────────────────
	# Tek bir para birimi birden çok işe gidiyorsa, harcamak bir karardır.
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var harcama := 0
	for anahtar in ["KILN_COST", "coins -=", "coin -=", "_spend"]:
		if src.find(anahtar) >= 0:
			harcama += 1
	print("kaynak harcama noktası göstergesi: %d" % harcama)
	if harcama < 2:
		print("  ~ para tek bir işe gidiyor gibi görünüyor — harcama kararı zayıf")

	print("\nHATA: %d" % hata)
	quit(hata)
	return true
