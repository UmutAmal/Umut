extends SceneTree
## ÖLÜM SARMALI — düşen oyuncu toparlanabiliyor mu?
##
## CİHAZDA ÖLÇÜLDÜ (2026-08-31, emülatör, 1. görev): HUD kalpleri örneklendi,
## hem DURARAK hem KOŞARAK aynı sonuç çıktı:
##
##     dolu kalp:  2 · 0 · 1 · 2 · 0 · 1 · 2 …   (sonsuz döngü)
##
## Oyuncu bir kez düştükten sonra bir daha 5 cana ÇIKAMIYOR. Sayılar
## çarpışıyordu:
##   · düşman teması 1 hasar / 0.6 sn (oyuncunun dokunulmazlık penceresi)
##   · kalkma 2 canla → tam 1.2 sn ömür
##   · kalkma dokunulmazlığı 1.2 sn · yerde yatma 1.6 sn
## Ve oyunda BAŞKA HİÇBİR İYİLEŞME YOK (can toplanabiliri yok, yenilenme yok).
##
## ÖLÇÜT — üçü de gerçek oynanış koşulu:
##   A. kalkan oyuncu TAM canla kalkmalı (yoksa sarmal geri gelir)
##   B. kalkma dokunulmazlığı, bir temas döngüsünden UZUN olmalı
##   C. can, ardışık iki düşüşten sonra da tavana dönebilmeli
## Exit 0 = PASS.
var _m: Node
var _f := 0

func _initialize() -> void:
	_m = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 20:
		return false
	var p: Node = null
	for n in _m.get_tree().get_nodes_in_group("player"):
		p = n
	if p == null:
		print("[sarmal] oyuncu yok — ölçüm boşa geçiyor"); quit(1); return true
	var azami := int(p.get("max_hp"))
	if azami < 2:
		print("[sarmal] max_hp=%d — ölçüm anlamsız" % azami); quit(1); return true

	var hata := 0
	for tur in 2:
		# Oyuncuyu düşür: oyunun kendi yolundan, temas hasarıyla.
		var guvenlik := 0
		while int(p.call("hp")) > 0 and guvenlik < 40:
			p.set("_iframe", 0.0)
			p.call("take_damage", 1)
			guvenlik += 1
		if not bool(p.call("is_down")):
			print("[sarmal] %d. turda oyuncu düşmedi" % (tur + 1)); hata += 1; break
		# Yerde yatma süresini geçir.
		p.set("_down_t", 0.0)
		p.call("_tick_down", 0.001)
		var can := int(p.call("hp"))
		var iframe := float(p.get("_iframe"))
		if can < azami:
			print("[sarmal] %d. turda EKSİK CANLA KALKTI: %d/%d — sarmal geri gelir"
				% [tur + 1, can, azami])
			hata += 1
		# Bir temas döngüsü 0.6 sn; dokunulmazlık bundan uzun olmalı ki
		# oyuncu kalabalıktan çıkabilsin.
		if iframe <= 0.6:
			print("[sarmal] %d. turda kalkma dokunulmazlığı çok kısa: %.2f sn (temas döngüsü 0.6)"
				% [tur + 1, iframe])
			hata += 1
	if hata > 0:
		print("[sarmal] %d kusur" % hata); quit(1); return true
	print("[sarmal] iki düşüşte de tam canla ve %.1f sn korumayla kalktı (azami %d)"
		% [float(p.get("_iframe")), azami])
	quit(0)
	return true
