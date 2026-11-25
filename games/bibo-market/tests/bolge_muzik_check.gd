extends SceneTree
## BÖLGE MÜZİĞİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Müzik, atmosferin en büyük koludur. Sekiz bölge kurulup hepsinde aynı parça
## çalarsa bölge mimarisi KULAKTA hiç duyulmaz ve yapılan işin yarısı görünmez
## kalır.
##
## Test üç şeyi ayrı ayrı ölçer:
##   1. Her bölgenin çözülebilir bir parçası var mı (dosya gerçekten diskte mi)
##   2. Kaç bölge KENDİ parçasına sahip — bu sayı DÜŞERSE gerileme var demektir
##   3. Pazar günü bölgeden ÖNCE gelir mi (olay ayrıcalığı bölgeye göre
##      değişmemeli)
##
## ── EŞİK 6'DAN 8'E ÇEKİLDİ (2026-08-20) ───────────────────────────────────
## Bir süre Fırın ve Deniz'in kendi parçası yoktu ve ana temaya düşüyorlardı;
## eksik SAHTE ÇEŞİTLİLİKLE kapatılmak yerine işaretli bırakılmış, eşik 6'da
## tutulmuştu. İki CC0 parça daha eklenince boşluk gerçekten kapandı ve eşik
## 8'e çekildi — artık her bölgenin kendi parçası var ve bir gerileme
## (parça silinmesi, yanlış eşleme) anında yakalanır.
const EN_AZ_BENZERSIZ := 8

var _f := 0
var _m: Node
var _hatalar: Array[String] = []

func _initialize() -> void:
	var d := DirAccess.open("user://")
	if d != null:
		for f in d.get_files():
			if f.ends_with(".save"):
				d.remove(f)
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false

	var bolge_sayisi: int = (_m._bolgeler as Array).size()
	if bolge_sayisi < 8:
		_hatalar.append("%d bölge yüklendi — 8 olmalı" % bolge_sayisi)

	# ── 1) HER BÖLGENİN PARÇASI ÇÖZÜLÜYOR MU ───────────────────────────────
	var parcalar: Dictionary = {}
	for b in bolge_sayisi:
		_m.bolge = b
		_m._bolge_uygula()
		var y := String(_m._bolge_muzigi())
		if y == "":
			_hatalar.append("bölge %d müziği çözülemedi (dosya yok ya da tanımsız)" % b)
			continue
		if not ResourceLoader.exists(y):
			_hatalar.append("bölge %d · müzik dosyası yok: %s" % [b, y])
			continue
		parcalar[y] = int(parcalar.get(y, 0)) + 1

	# ── 2) KAÇ BÖLGE KENDİ PARÇASINA SAHİP ─────────────────────────────────
	if parcalar.size() < EN_AZ_BENZERSIZ:
		_hatalar.append("8 bölgede yalnız %d benzersiz parça — en az %d olmalı (gerileme)"
			% [parcalar.size(), EN_AZ_BENZERSIZ])

	# ── 3) PAZAR GÜNÜ BÖLGEDEN ÖNCE GELİR Mİ ───────────────────────────────
	# Olay ayrıcalığı bölgeye göre değişmemeli: pazar günü her bölgede aynı
	# özel parçayı çalar.
	_m.day = 7            # 7 % 7 == 0 → etkinlik günü
	var pazar_parcalari: Dictionary = {}
	for b2 in bolge_sayisi:
		_m.bolge = b2
		_m._bolge_uygula()
		_m._pick_music()
		pazar_parcalari[String(_m._track)] = true
	if pazar_parcalari.size() != 1:
		_hatalar.append("pazar günü bölgeye göre değişiyor (%d farklı parça) — olay ayrıcalığı bölgeden önce gelmeli"
			% pazar_parcalari.size())
	elif not String(pazar_parcalari.keys()[0]).contains("sunday"):
		_hatalar.append("pazar günü sunday parçası çalmıyor: %s"
			% String(pazar_parcalari.keys()[0]))

	# ── 4) NORMAL GÜNDE BÖLGE PARÇASI ÇALIYOR MU ───────────────────────────
	_m.day = 3            # etkinlik günü değil
	var normal: Dictionary = {}
	for b3 in bolge_sayisi:
		_m.bolge = b3
		_m._bolge_uygula()
		_m._pick_music()
		normal[String(_m._track)] = true
	if normal.size() < EN_AZ_BENZERSIZ:
		_hatalar.append("normal günde 8 bölge yalnız %d farklı parça çalıyor — %d beklenirdi"
			% [normal.size(), EN_AZ_BENZERSIZ])

	if _hatalar.is_empty():
		print("[bolge_muzik] PASS — %d bölge · %d benzersiz parça · pazar günü bölgeden bağımsız"
			% [bolge_sayisi, parcalar.size()])
		quit(0)
	else:
		for h in _hatalar:
			print("[bolge_muzik] HATA: %s" % h)
		quit(1)
	return true
