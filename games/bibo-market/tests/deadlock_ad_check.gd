extends SceneTree
## SIKIŞMA MANDALI: aynı kilitlenme YALNIZ BİR KEZ "kayıp" sayılmalı. Exit 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## `_check_deadlock()` DÖRT yerden çağrılıyor (satış, yerleştirme, birleştirme,
## gün akışı). Mandal yokken tahta bir kez dolup kilitlendiğinde oyuncunun her
## hamlesi `AdBus.kayip_oldu()` çağırıyor ve KAYIP SAYACINI artırıyordu.
##
## Bunun sonucu doğrudan gelir kuralını bozuyor: kural "ilk 3 kayıp muaf, sonra
## her 3 kayıpta bir, iki reklam arası en az 90 sn". 90 sn kuralı o anda
## GÖSTERİMİ engelliyor ama sayaç şişmeye devam ediyor — oyuncu sıkışmadan
## çıkıp bir süre sonra yeniden sıkıştığında reklam anında geliyor. Yani
## "bıktırmadan" şartı kâğıt üstünde kalıyor.
##
## Test doğrudan sayacı ölçer: kilitli tahtada `_check_deadlock()` beş kez
## çağrılır, kayıp sayacının YALNIZ BİR artması beklenir. Sonra sıkışma
## çözülür ve yeniden kurulur; ikinci sıkışmanın da sayılması beklenir —
## mandal "bir daha hiç sayma" demek değil, "aynı sıkışmayı tekrar sayma".

var _f := 0
var _m: Node


func _initialize() -> void:
	# Kayıt izolasyonu: sayaç kalıcı, önceki koşudan kirlenmesin.
	var yol := "user://reklam.cfg"
	if FileAccess.file_exists(yol):
		var d := DirAccess.open("user://")
		if d:
			d.remove("reklam.cfg")
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _sayac() -> int:
	## AdBus kayıp sayacını oku (SaveBus varsa oradan, yoksa cfg dosyasından).
	## ANAHTAR ADI `ad_kayip_sayisi` — ad_bus.gd:46 (`K_KAYIP`). İlk sürümde
	## "reklam_kayip" yazılmıştı ve test sayacı hep 0 okuyup yanlış yere
	## "mandal çalışmıyor" diyordu; testin kendi hatasıydı.
	var sb := root.get_node_or_null("/root/SaveBus")
	if sb and sb.has_method("get_value"):
		return int(sb.call("get_value", "ad_kayip_sayisi", 0))
	var cf := ConfigFile.new()
	if cf.load("user://reklam.cfg") != OK:
		return 0
	return int(cf.get_value("reklam", "ad_kayip_sayisi", 0))


func _tahtayi_kilitle() -> void:
	## Tahtayı DOLU ve birleştirilemez hâle getir.
	##
	## KURGU DEĞİŞTİ (2026-08-19). Eski kurgu yalnız KOMŞULARIN farklı olmasını
	## sağlıyordu (zincir = i%3, kademe = 1+(i/3)%2) — yani tahtada aynı
	## (zincir, kademe) ikilisinden onlarca vardı, sadece yan yana değillerdi.
	## Komşuluk şartı kalkınca o tahta artık KİLİTLİ DEĞİL; test de kilitli
	## sanıp yanlış rapor veriyordu.
	##
	## Gerçek kilit: hiçbir ikili TEKRAR ETMEMELİ. 3 zincir × 10 kademe = 30
	## ayrık ikili var, 25 hücreye fazlasıyla yeter.
	for i in _m.grid.size():
		if _m.grid[i] != null:
			(_m.grid[i]["node"] as Node).queue_free()
			_m.grid[i] = null
	for i in _m.grid.size():
		var zincir: int = i / 10          # 0,0,..,0, 1,1,..,1, 2,2,..
		var kademe: int = i % 10          # her zincir içinde 0..9 — tekrar yok
		_m.spawn_at(i, kademe, zincir)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false

	var hatalar: Array[String] = []

	_tahtayi_kilitle()
	if not (_m._count_items() >= _m.grid.size()):
		hatalar.append("kurulum: tahta dolmadı")
	if _m._any_merge_possible():
		hatalar.append("kurulum: tahta kilitli değil, birleştirme var")

	var once := _sayac()
	for i in 5:
		_m._check_deadlock()
	var sonra := _sayac()
	var artis := sonra - once
	if artis != 1:
		hatalar.append("aynı sıkışma 5 çağrıda %d kez sayıldı (1 bekleniyordu)" % artis)

	# SIKIŞMA ÇÖZÜLÜNCE MANDAL AÇILMALI: bir hücre boşalt, kontrol et, yeniden kilitle.
	if _m.grid[0] != null:
		(_m.grid[0]["node"] as Node).queue_free()
		_m.grid[0] = null
	_m._check_deadlock()          # sıkışma yok → mandal sıfırlanır
	_tahtayi_kilitle()
	var once2 := _sayac()
	_m._check_deadlock()
	if _sayac() - once2 != 1:
		hatalar.append("çözülüp yeniden kurulan sıkışma sayılmadı (mandal takılı kalmış)")

	if hatalar.is_empty():
		print("[deadlock_ad] PASS — aynı sıkışma 1 kez sayıldı, yeni sıkışma yeniden sayıldı")
		quit(0)
	else:
		for h in hatalar:
			print("[deadlock_ad] HATA: %s" % h)
		quit(1)
	return true
