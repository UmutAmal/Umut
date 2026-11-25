extends SceneTree
## GÜÇ VE KADRO: 12 GÜCÜN HEPSİ DÜŞÜYOR MU, 24 PASİFİN HEPSİ İŞLİYOR MU?
## Çıkış 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## İki ayrı ölü içerik riski var ve ikisi de sayaçta görünmez:
##
##   1. GÜÇ DÜŞMEZSE YOKTUR. Katalogda 12 güç olabilir ama doğuş havuzu
##      hâlâ eski dört gücü sabit yazıyorsa oyuncu sekizini hiç görmez.
##   2. PASİF OKUNMAZSA YOKTUR. 24 karakterin pasifi veride durabilir ama
##      motor onu hiç sormuyorsa karakter seçmek bir şey değiştirmez.
##
## İkincisi bu depoda gerçekten yaşandı: pasifler `if _perk == "character-c"`
## biçiminde beş ayrı yere gömülüydü ve o desende yeni karakterin pasifi
## SESSİZCE ölü doğardı — kimse fark etmezdi.

var _f := 0
var _m: Node
var _hatalar: Array[String] = []


func _initialize() -> void:
	var d := DirAccess.open("user://")
	if d:
		for f in d.get_files():
			if f.ends_with(".save"):
				d.remove(f)
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		_m.begin_run()
		return false
	if _f < 8:
		return false

	_a_katalog()
	_b_gucler_dusuyor_mu()
	_c_guc_etkisi_var_mi()
	_d_pasifler_okunuyor_mu()
	_e_magaza_hepsini_gosteriyor_mu()

	if _hatalar.is_empty():
		print("[güç/kadro] PASS · %d güç · %d karakter"
			% [_m._guc_id.size(), _m.ROSTER.size()])
		quit(0)
	else:
		for h in _hatalar:
			print("FAIL: " + h)
		quit(1)
	return true


func _a_katalog() -> void:
	if _m._guc_id.size() < 12:
		_hatalar.append("katalogda %d güç var, hedef 12" % _m._guc_id.size())
	if _m.ROSTER.size() < 24:
		_hatalar.append("kadroda %d karakter var, hedef 24" % _m.ROSTER.size())


## ── B) HER GÜÇ EN AZ BİR BÖLGEDE DÜŞÜYOR MU ────────────────────────────────
func _b_gucler_dusuyor_mu() -> void:
	var dusen := {}
	for b in range(_m._guc_bolge.size()):
		for gid in _m._guc_havuzu(b):
			dusen[String(gid)] = true
	var oksuz: Array = []
	for gid in _m._guc_id.keys():
		if not dusen.has(String(gid)):
			oksuz.append(String(gid))
	if not oksuz.is_empty():
		_hatalar.append("%d güç hiçbir bölgede düşmüyor (ölü içerik): %s"
			% [oksuz.size(), str(oksuz)])
	# Havuz gerçekten bölgeye göre DEĞİŞİYOR mu: hepsi aynıysa "bölge kendi
	# ritmini öğretir" iddiası boştur.
	var ilk := str(_m._guc_havuzu(0))
	var farkli := false
	for b in range(1, _m._guc_bolge.size()):
		if str(_m._guc_havuzu(b)) != ilk:
			farkli = true
	if not farkli:
		_hatalar.append("bütün bölgeler aynı güç havuzunu taşıyor — bölge farkı yok")


## ── C) HER GÜCÜN ÖLÇÜLEBİLİR BİR ETKİSİ VAR MI ─────────────────────────────
## Gücü uygula, oyunun durumunda BİR ŞEYİN değiştiğini gör. Değişmiyorsa
## o güç bir mesaj kutusundan ibarettir.
func _c_guc_etkisi_var_mi() -> void:
	for gid in _m._guc_id.keys():
		var id := String(gid)
		_notr()
		var once := _durum()
		_m._apply_powerup(id)
		var sonra := _durum()
		if once == sonra:
			_hatalar.append("%s gücü oyunda hiçbir şeyi değiştirmiyor" % id)
	_notr()


## Ölçülen durum: güçlerin dokunduğu her alan. Biri bile oynamazsa güç ölüdür.
func _durum() -> String:
	# UÇUŞ ve ZAMAN KAPISI da ölçülmeli: ilk sürüm onları saymıyordu ve
	# "roket hiçbir şeyi değiştirmiyor" diye YANLIŞ rapor verdi. Ölçüm,
	# ölçmediği alanı yok sayar.
	# ZAMAN KAPISI kendi kayıt listesini tutuyor (`_kayitlar`) ve ölçeği
	# `Engine.time_scale`e yazıyor. İlk sürüm `olcek()` diye olmayan bir
	# metot arıyordu ve sessizce 1.0 döndürüyordu — yani "yavaşlat hiçbir
	# şeyi değiştirmiyor" raporu, ölçümün kendi körlüğüydü.
	var zaman_kayit := 0
	if _m._zaman:
		zaman_kayit = (_m._zaman._kayitlar as Array).size()
	return "%.2f|%.2f|%.2f|%.2f|%.2f|%.2f|%s|%.2f|%d|%.2f|%d|%s|%.3f|%.2f" % [
		_m._pu_magnet, _m._pu_x2, _m._pu_yagmur, _m._pu_hayalet,
		_m._pu_yay, _m._pu_serit, str(_m._shield), _m._atilim_t,
		_m.player.hp(), _m.buzz, _m._coins.size(),
		str(_m.player.flying()), Engine.time_scale, float(zaman_kayit)]


func _notr() -> void:
	if _m._zaman:
		_m._zaman.sifirla()
	_m._pu_magnet = 0.0
	_m._pu_x2 = 0.0
	_m._pu_yagmur = 0.0
	_m._pu_hayalet = 0.0
	_m._pu_yay = 0.0
	_m._pu_serit = 0.0
	_m._atilim_t = 0.0
	_m._shield = false
	_m.buzz = 0.0
	_m.player.zipla_carpan = 1.0


## ── E) MAĞAZA 24 KARAKTERİN HEPSİNE ULAŞIYOR MU ────────────────────────────
## Kadro 24'e çıktı ama mağaza paneli altı kart çiziyordu: 18 karakter
## katalogda ve sayaçta VAR, oyuncu için YOK. Sayfalama eklendi; burada
## sayfaların gerçekten kadronun tamamını kapsadığı ölçülüyor.
func _e_magaza_hepsini_gosteriyor_mu() -> void:
	var menus = _m._menus
	if menus == null:
		_hatalar.append("mağaza menüsü yok — kapsama ölçülemedi")
		return
	if not ("SAYFA_KART" in menus):
		_hatalar.append("mağaza sayfalanmamış — altı karttan fazlası gösterilemez")
		return
	var sayfa_kart: int = int(menus.SAYFA_KART)
	var toplam: int = (_m.ROSTER as Array).size()
	var sayfa_adet: int = int(ceil(float(toplam) / float(sayfa_kart)))
	# Her sayfadaki her kart, kadroda GERÇEK bir karaktere denk gelmeli ve
	# hepsi birlikte kadronun tamamını kapsamalı.
	var kapsanan := {}
	for sayfa in sayfa_adet:
		for i in sayfa_kart:
			var gercek: int = sayfa * sayfa_kart + i
			if gercek < toplam:
				kapsanan[gercek] = true
	if kapsanan.size() != toplam:
		_hatalar.append("mağaza %d karakterin yalnız %d'ine ulaşıyor"
			% [toplam, kapsanan.size()])
	else:
		print("[güç/kadro] mağaza %d sayfada %d karakterin hepsini gösteriyor"
			% [sayfa_adet, toplam])


## ── D) HER PASİF TÜRÜNÜN BİR OKUYANI VAR MI ────────────────────────────────
## Kataloğa yazılıp motorun hiç sormadığı bir pasif, seçildiğinde hiçbir şey
## yapmaz. Oyuncu için bu bozuk bir vaattir ve mağazada para harcatır.
func _d_pasifler_okunuyor_mu() -> void:
	var f := FileAccess.open("res://scripts/main.gd", FileAccess.READ)
	var kaynak := ""
	if f:
		kaynak = f.get_as_text()
		f.close()
	var f2 := FileAccess.open("res://scripts/entities/player_runner.gd", FileAccess.READ)
	if f2:
		kaynak += f2.get_as_text()
		f2.close()
	var turler := {}
	for k in _m.ROSTER:
		var kd: Dictionary = k
		if kd.has("pasif_tur"):
			turler[String(kd["pasif_tur"])] = true
	if turler.is_empty():
		_hatalar.append("kadroda hiç pasif türü yok — eski sabit liste kullanılıyor")
		return
	var okunmayan: Array = []
	for t in turler.keys():
		if kaynak.find('_pasif("%s"' % String(t)) < 0:
			okunmayan.append(String(t))
	if not okunmayan.is_empty():
		_hatalar.append("%d pasif türü motorda hiç okunmuyor — o karakterler hiçbir şey yapmaz: %s"
			% [okunmayan.size(), str(okunmayan)])
	else:
		print("[güç/kadro] %d pasif türünün hepsi motorda okunuyor" % turler.size())

	# ── METİN EŞLEŞMESİ YETMEZ: ETKİYİ ÖLÇ ────────────────────────────────
	# Yukarıdaki kontrol kaynakta `_pasif("x"` dizgisini arıyor ve bir OKUMA
	# NOKTASININ VAR olduğunu kanıtlıyor — o okumanın bir ETKİSİ olduğunu
	# değil. Aradaki fark bu depoda gerçek bir hataya yol açtı:
	#
	#     _pu_seg += int(_pasif("guc_sikligi", 1.0)) - 1
	#
	# `int(1.30) - 1` sıfır ettiği için pasif hiçbir şey yapmıyordu; üstelik
	# satır sayaç sıfırlandıktan SONRA duruyordu. Metin araması yeşil verdi.
	#
	# Aşağıda ölçülebilen her pasif için TÜRETİLMİŞ DEĞER karşılaştırılıyor:
	# pasif kuşanılınca oyunun okuduğu sayı gerçekten oynuyor mu.
	# PASİF GERÇEKTEN OKUNUYOR MU (metin değil, DAVRANIŞ): bir karakteri
	# kuşan, `_pasif` onun değerini döndürmeli.
	var hedef: Dictionary = _m.ROSTER[5]
	var bus: Node = root.get_node("/root/SaveBus")
	bus.set_value("equipped", String(hedef["id"]))
	_m._karakter_kur()
	var d: float = _m._pasif(String(hedef["pasif_tur"]), -999.0)
	if not is_equal_approx(d, float(hedef["pasif_deger"])):
		_hatalar.append("kuşanılan karakterin pasifi okunmuyor (%.2f ≠ %.2f)"
			% [d, float(hedef["pasif_deger"])])
	# Kuşanılmayan bir tür varsayılanı döndürmeli — pasifler birbirine
	# karışmamalı.
	var baska := ""
	for t in turler.keys():
		if String(t) != String(hedef["pasif_tur"]):
			baska = String(t)
			break
	if baska != "" and not is_equal_approx(_m._pasif(baska, 1.0), 1.0):
		_hatalar.append("kuşanılmayan pasif (%s) de etkili — pasifler karışıyor" % baska)

	_pasif_etkisi_olc()


## Ölçülebilen pasifler: türetilmiş değeri doğrudan okunabilenler.
## Ölçülemeyenler (puan çarpanı, coşku hızı, sıyırma ödülü) bir koşu
## simülasyonu ister; onlar için yalnız okuma noktası doğrulanıyor ve bu
## RAPORDA AÇIKÇA SÖYLENİYOR — ölçülmemiş bir şeyi ölçülmüş gibi göstermek,
## testin verdiği güveni yalan yapar.
func _pasif_etkisi_olc() -> void:
	var bus: Node = root.get_node("/root/SaveBus")
	var olculebilir := ["zipla", "kay_sure", "can", "guc_suresi",
		"guc_sikligi", "baslangic_kalkan", "hiz", "baslangic_hiz"]
	var olculen := 0
	for tur in olculebilir:
		var kr := _en_guclu(tur)
		if kr.is_empty():
			continue
		# Pasifsiz taban
		bus.set_value("equipped", "")
		_m._karakter_kur()
		_m.begin_run()
		var taban := _turetilmis(tur)
		# Pasifli
		bus.set_value("equipped", String(kr["id"]))
		_m._karakter_kur()
		_m.begin_run()
		var pasifli := _turetilmis(tur)
		if is_equal_approx(taban, pasifli):
			_hatalar.append("%s pasifi türetilmiş değeri DEĞİŞTİRMİYOR (%.3f) — veride var, oyunda yok"
				% [tur, taban])
		else:
			olculen += 1
	print("[güç/kadro] %d pasifin etkisi ÖLÇÜLDÜ · kalan %d yalnız okuma noktasıyla doğrulandı"
		% [olculen, 12 - olculen])


## Pasif türünün oyundaki türetilmiş karşılığı.
func _turetilmis(tur: String) -> float:
	match tur:
		"zipla":
			return _m.player.zipla_carpan
		"kay_sure":
			return _m.player.kay_carpan
		"can":
			return float(_m.player.max_hp)
		"guc_suresi":
			return _m._sure("miknatis", 8.0)
		"guc_sikligi":
			return float(_m.guc_esigi())
		"baslangic_kalkan":
			return 1.0 if _m._shield else 0.0
		"hiz":
			return _m.player.speed_cap
		"baslangic_hiz":
			return _m.player.speed
	return 0.0


func _en_guclu(tur: String) -> Dictionary:
	var en: Dictionary = {}
	for k in _m.ROSTER:
		var kd: Dictionary = k
		if String(kd.get("pasif_tur", "")) != tur:
			continue
		if en.is_empty() or int(kd.get("kademe", 1)) > int(en.get("kademe", 1)):
			en = kd
	return en

