extends SceneTree
## Market L-2b: ürün adları tek kapıdan, hikâye satırları ve HUD formatları çevriliyor.
var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 6:
		TranslationServer.set_locale("en")
		var c1: bool = _m._item_name(0, 0) == "Carrot" and _m._item_name(1, 9) == "Grand Bouquet"
		var c2: bool = _m._shell.tr("KÖŞEDEKİ DÜKKÂN") == "THE CORNER SHOP"
		var c3: bool = _m._shell.tr("BİBO: Bu tezgah yeniden dolacak, söz!").contains("promise")
		TranslationServer.set_locale("fr")
		var c4: bool = _m._item_name(2, 9) == "Horloge Dorée"
		var c5: bool = _m._shell.tr("MKT_GOAL").contains("JOUR")
		TranslationServer.set_locale("tr")
		var ok := c1 and c2 and c3 and c4 and c5
		print("[mloc] ürün-en=%s başlık-en=%s diyalog-en=%s ürün-fr=%s hud-fr=%s -> %s" % [
			c1, c2, c3, c4, c5, "PASS" if ok else "FAIL"])
		quit(0 if ok else 1)
		return true
	return false

## TESTİ İDEMPOTENT YAP — kendi ön koşulunu kur.
## NEDEN: kayıt kalıcı olduğu için testler ardışık koşularda BİRİKEN durumla karşılaşıyordu.
## Ölçüldü (bibo-market/smoke_boot, aynı sanal-kutuda 6 koşu):
##   coins=135 → 300 → 495 → 820(FAIL) → 1075 → çöküş
## Yani test ilk üç koşuda yeşil, dördüncüde kırmızı. Bir test kendi ön koşulunu
## kurmuyorsa verdiği yeşil bilgi taşımaz.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
