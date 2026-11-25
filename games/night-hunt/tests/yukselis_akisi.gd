extends SceneTree
## YÜKSELİŞ AKIŞI — oyuncu gerçekten yetenek KUŞANABİLİYOR MU?
##
## BULUNAN KUSUR: 24 yetenekli, 430 satırlık, testli sistem vardı; etkileri
## `guc()`/`etkin()` ile 24 çağrı yerine bağlıydı; ama `sec()`/`birak()`
## HİÇBİR YERDEN çağrılmıyordu. Dalga sonunda `call_group("hud","yukselis_ac")`
## çağrılıyordu ama ne grup üyesi ne de o yöntem vardı — `call_group` sessizce
## düşüyordu. Yani ilerleme sistemi ÖLÜYDÜ: oyuncu tek yetenek alamıyordu.
##
## `tests/yetenek_check.gd` sistemi YALITILMIŞ olarak sınıyor ve geçiyordu;
## bu test ise UÇTAN UCA yolu sınar: teklif → arayüz → seçim → kuşanma.
## Exit 0 = PASS.
var _f := 0
var _m: Node

func _initialize() -> void:
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	var yet = _m.get("yetenek")
	var hud = _m.get("_hud")
	if yet == null or hud == null:
		print("[yükseliş] yetenek ya da hud yok"); quit(1); return true

	# 1) HUD gruba üye mi ve yöntemi var mı
	if not hud.is_in_group("hud"):
		print("[yükseliş] HUD 'hud' grubunda DEĞİL — call_group sessizce düşer")
		quit(1); return true
	if not hud.has_method("yukselis_ac"):
		print("[yükseliş] HUD'da yukselis_ac() yok"); quit(1); return true

	# 2) Teklif üretiliyor mu
	var teklif: Array = yet.yukselis()
	if teklif.is_empty():
		print("[yükseliş] teklif üretilmedi"); quit(1); return true

	# 3) Arayüz açılıyor ve KART üretiyor mu
	var kayitlar: Array = []
	for a in teklif:
		kayitlar.append(yet.kayit(String(a)))
	hud.yukselis_ac(kayitlar)
	var kok = hud.get("_yukselis_kok")
	if kok == null or not is_instance_valid(kok):
		print("[yükseliş] seçim ekranı açılmadı"); quit(1); return true
	var kart_sayisi := 0
	for c in (kok as Node).get_children():
		if c is Button:
			kart_sayisi += 1
	if kart_sayisi != teklif.size():
		print("[yükseliş] %d teklif ama %d kart" % [teklif.size(), kart_sayisi])
		quit(1); return true

	# 3b) Kartlar EKRANA SIĞIYOR MU (çapa ortalı; dar görüntü alanında taşabilir)
	var ekran := root.get_visible_rect().size
	for c in (kok as Node).get_children():
		var ct := c as Control
		if ct == null or not (c is Button):
			continue
		var g := ct.get_global_rect()
		if g.position.x < -0.5 or g.end.x > ekran.x + 0.5:
			print("[yükseliş] kart ekran dışı: %.1f..%.1f (en=%.0f)" % [
				g.position.x, g.end.x, ekran.x])
			quit(1); return true

	# 4) Seçim gerçekten KUŞANIYOR mu
	var once: int = (yet.tasinan as Array).size()
	hud.yukselis_secildi.emit(String(teklif[0]))
	var sonra: int = (yet.tasinan as Array).size()
	if sonra != once + 1:
		print("[yükseliş] seçimden sonra taşınan %d → %d (artmadı)" % [once, sonra])
		quit(1); return true
	if not yet.var_mi(String(teklif[0])):
		print("[yükseliş] seçilen yetenek taşınmıyor"); quit(1); return true

	# 5) Yuva dolunca BIRAKMA yolu çalışıyor mu
	var slot: int = yet.SLOT
	var sayac := 0
	while (yet.tasinan as Array).size() < slot and sayac < 40:
		sayac += 1
		var t2: Array = yet.yukselis()
		if t2.is_empty():
			break
		for a in t2:
			if yet.sec(String(a)):
				break
	if (yet.tasinan as Array).size() == slot:
		var t3: Array = yet.yukselis()
		if not t3.is_empty():
			var yeni := ""
			for a in t3:
				if not yet.var_mi(String(a)):
					yeni = String(a); break
			if yeni != "":
				var basarili: bool = yet.sec(yeni)
				if basarili:
					print("[yükseliş] yuva doluyken sec() true döndü — bekleyen yolu atlandı")
					quit(1); return true
				var birakilan := String((yet.tasinan as Array)[0])
				if not yet.birak(birakilan):
					print("[yükseliş] birak() başarısız"); quit(1); return true
				if yet.var_mi(birakilan) or not yet.var_mi(yeni):
					print("[yükseliş] değiş tokuş yanlış: %s gitmedi ya da %s gelmedi" % [birakilan, yeni])
					quit(1); return true
	print("[yükseliş] teklif→ekran→seçim→kuşanma ve dolu yuvada değiş tokuş ÇALIŞIYOR")
	quit(0)
	return true
