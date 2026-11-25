extends SceneTree
## PASİF TESTİ — pasifler gerçekten işliyor mu? Çıkış 0 = PASS.
##
## ── KİMLİK DEĞİL TÜR ARANIYOR ──────────────────────────────────────────────
## İlk sürüm sabit karakter kimliklerine bakıyordu (`character-f` Turbo,
## `character-b` Koko). Kadro 6'dan 24'e çıkıp veriye taşınınca o kimlikler
## kayboldu ve test kırıldı — ama oyunda bozulan bir şey yoktu.
##
## Bu, motorda düzeltilen hatanın test tarafındaki aynadaki hâliydi: pasifler
## `if _perk == "character-c"` diye kimliğe bağlıydı. Test de aynı hatayı
## yapıyordu. Artık kadroda ARANAN ŞEY PASİF TÜRÜ: "hız pasifi taşıyan en
## güçlü karakter" ve "çörek ikramiyesi taşıyan karakter". Katalog yeniden
## üretilse de test doğru kalır.
var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		var hizli := _bul("hiz", true)
		if hizli.is_empty():
			print("[perk] kadroda 'hiz' pasifi yok -> FAIL")
			quit(1)
			return true
		SaveBus_set("equipped", String(hizli["id"]))
		_m.begin_run()
		return false
	if _f == 10:
		# Hız pasifi taban ve tavan hızı YÜKSELTMELİ. Sabit sayı yerine
		# pasifin kendi değerinden beklenen eşik hesaplanıyor: katalog
		# dengelenirse test kendiliğinden uyum sağlar.
		var hizli := _bul("hiz", true)
		var bek_cap: float = 16.2 * float(hizli["pasif_deger"])
		var turbo_ok: bool = _m.player.speed_cap >= bek_cap - 0.05 \
			and _m.player.speed > 7.6
		var ikram := _bul("corek_ikramiye", false)
		if ikram.is_empty():
			print("[perk] kadroda 'corek_ikramiye' pasifi yok -> FAIL")
			quit(1)
			return true
		SaveBus_set("equipped", String(ikram["id"]))
		_m.begin_run()   # pasif yeniden okunur
		var her: int = int(ikram["pasif_deger"])
		_m.coins = her - 1
		var coin: Node3D = _m._fit_model("res://assets/models/props/donut.glb", Vector3(0.8, 0.8, 0.8))
		coin.position = Vector3(0.0, 1.0, _m.player.position.z)
		_m.add_child(coin)
		_m._coins.append({"node": coin, "lane": _m.player.lane, "z": _m.player.position.z, "got": false})
		_m._check_collisions()
		# her-N'inci çörek toplandı → ikramiye +1 → toplam her+1
		var koko_ok: bool = _m.coins == her + 1
		var ok := turbo_ok and koko_ok
		print("[perk] hız=%s (tavan %.1f, beklenen %.1f) · ikramiye=%s (her %d) -> %s"
			% [turbo_ok, _m.player.speed_cap, bek_cap, koko_ok, her,
			   "PASS" if ok else "FAIL"])
		quit(0 if ok else 1)
		return true
	return false

## Kadroda bu pasif türünü taşıyan karakteri bul. `en_guclu` ise en yüksek
## kademeyi seçer.
func _bul(tur: String, en_guclu: bool) -> Dictionary:
	var en: Dictionary = {}
	for k in _m.ROSTER:
		var kd: Dictionary = k
		if String(kd.get("pasif_tur", "")) != tur:
			continue
		if en.is_empty():
			en = kd
		elif en_guclu and int(kd.get("kademe", 1)) > int(en.get("kademe", 1)):
			en = kd
	return en


func SaveBus_set(k: String, v) -> void:
	root.get_node("/root/SaveBus").set_value(k, v)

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
