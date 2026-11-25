extends SceneTree
## ÖLÜM AKIŞI — oyuncu ölünce ne oluyor?
##
## BULUNAN KUSUR (2026-08-31, cihazda oynanarak): `main.gd::_oyuncu_oldu()`
## `if _hud and _hud.has_method("oyun_sonu")` diyordu ama `hud.gd`'de o yöntem
## YOKTU. `has_method()` koruması çağrıyı sessizce yutuyor. Sonuç: oyuncu
## ölünce oyun donuyor ve ekranda HİÇBİR ŞEY belirmiyor — ne skor, ne
## "yeniden başla". Oyuncunun tek çıkışı uygulamayı zorla kapatmak.
##
## Kusur şimdiye kadar GÖRÜNEMEZDİ: temas hasarı da bozuktu (bkz.
## `dusman_takip.gd`), yani oyuncu zaten hiç ölemiyordu. Bir kusur ötekini
## gizliyordu ve kapı ikisinde de yeşil yanıyordu.
##
## Bu test ölümü ZORLAR ve ekranda gerçekten bir şey belirdiğini ölçer:
##   A. sonuç paneli var mı
##   B. içinde dalga ve puan YAZIYOR mu (boş bir panel de "var" sayılırdı)
##   C. basılabilir bir "yeniden başla" düğmesi var mı
##   D. en iyi dalga KAYDEDİLDİ mi (silah ve harita kilitleri buna bakıyor
##      ama hiçbir yer yazmıyordu — açılış sonsuza kadar 1'de kalıyordu)
## Exit 0 = PASS.
var _m: Node
var _f := 0

func _initialize() -> void:
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false
	var hud = _m.get("_hud")
	var oyuncu = _m.get("player")
	if hud == null or oyuncu == null:
		print("[ölüm] hud ya da oyuncu yok"); quit(1); return true

	var sb := root.get_node_or_null("/root/SaveBus")
	if sb:
		sb.call("set_value", "nh_en_iyi_dalga", 1)
	_m.set("wave", 7)
	_m.set("score", 4200)

	# ÖLÜMÜ ZORLA — oyunun kendi yolundan: hasar ver, sinyal zinciri çalışsın.
	oyuncu.call("hasar_al", 100000.0)

	var hata := 0
	# A. panel gerçekten eklendi mi
	var kok = hud.get("_sonuc_kok")
	if kok == null or not is_instance_valid(kok):
		print("[ölüm] SONUÇ PANELİ YOK — oyuncu ölünce ekranda hiçbir şey belirmiyor")
		quit(1)
		return true

	# B/C. panelde ne yazıyor, basılabilir ne var
	var yazilar: Array[String] = []
	var dugmeler: Array[Button] = []
	_tara(kok, yazilar, dugmeler)
	var hepsi := " | ".join(yazilar)
	if not hepsi.contains("7"):
		print("[ölüm] panelde DALGA yazmıyor: %s" % hepsi)
		hata += 1
	if not hepsi.contains("4200"):
		print("[ölüm] panelde PUAN yazmıyor: %s" % hepsi)
		hata += 1
	if dugmeler.is_empty():
		print("[ölüm] YENİDEN BAŞLA düğmesi yok — oyuncu oyuna dönemiyor")
		hata += 1
	else:
		# Düğme gerçekten bağlı mı? Bağlantısız düğme, olmayan düğmedir.
		var bagli := false
		for d in dugmeler:
			if d.pressed.get_connections().size() > 0:
				bagli = true
		if not bagli:
			print("[ölüm] düğme var ama HİÇBİR ŞEYE BAĞLI DEĞİL")
			hata += 1

	# D. en iyi dalga kaydedildi mi
	if sb:
		var kayit := int(sb.call("get_value", "nh_en_iyi_dalga", 1))
		if kayit != 7:
			print("[ölüm] EN İYİ DALGA KAYDEDİLMEDİ: %d (beklenen 7) — silah ve harita kilitleri açılmaz" % kayit)
			hata += 1

	# Oyun gerçekten durdu mu (ölüm sonrası dünya işlemesin)
	if _m.is_processing():
		print("[ölüm] ölümden sonra dünya hâlâ işliyor")
		hata += 1

	if hata > 0:
		print("[ölüm] %d kusur" % hata)
		quit(1)
		return true
	print("[ölüm] panel · %d yazı · %d düğme · en iyi dalga kaydedildi · dünya durdu"
		% [yazilar.size(), dugmeler.size()])
	quit(0)
	return true


func _tara(n: Node, yazilar: Array[String], dugmeler: Array[Button]) -> void:
	if n is Button:
		dugmeler.append(n as Button)
		yazilar.append((n as Button).text)
	elif n is Label and (n as Label).text != "":
		yazilar.append((n as Label).text)
	for c in n.get_children():
		_tara(c, yazilar, dugmeler)
