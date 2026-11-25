extends SceneTree
## GÖRSEL DOĞRULAMA — enkaz ve sayı pop'u EKRANDA gerçekten görünüyor mu?
##
## Testin geçmesi yetmez: `BreakLab.shatter` çağrılıyor olabilir ama parçalar
## kameranın dışında doğuyor, ömürleri çok kısa ya da Label3D derinlik testine
## takılıyor olabilir. Bu betik kameranın önündeki propları kırar ve kareyi yazar.
## (Adı `shot_` ile başladığı için depo test koşucusu bunu ATLAR — ekran
## görüntüsü üreticisi, geçti/kaldı testi değil.)

## KARE DEĞİL SAAT. Pencere vsync olmadan koştuğu için kare sayısı gerçek
## zamanı VERMİYOR: "kare 144" yakalaması, kırılmadan yalnız ~0.09 s sonrasına
## denk geliyordu ve gecikmeli beliren sayı pop'ları henüz başlamamıştı bile
## (ölçüldü: 7 etiket vardı ama alfaları 0.00'dı, yani tween kusuru sanmıştım).
## Zamanlı olayları ölçen her yakalama gerçek saate bağlanmalı.
var _f := 0
var _t0 := 0
var _menu_ok := false
var _kirdi := false
var _n: Node
var _kirilan := 0

func _initialize() -> void:
	seed(11)
	_n = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_n)

func _process(_d: float) -> bool:
	_f += 1
	# MENÜYÜ KAPAT: açılış paneli sahnenin önünde duruyor ve yakalanan karede
	# enkazın tamamını gizliyor. QA aracındaki (`tools/qa/inspect.gd`) yöntemin
	# aynısı: kabuk `hide_menu()` sağlıyor, ayrıca `on_play` geri çağrısı
	# tetikleniyor ki oyun gerçekten başlasın.
	if not _menu_ok and _f > 20:
		_menu_kapat(_n)
		# DURAKLAMAYI DA KALDIR: `hide_menu()` yalnız paneli gizliyor, ağacı
		# çalıştırmıyor. Duraklamış ağaçta `_process` hiç çağrılmadığı için
		# zamana bağlı HİÇBİR geri bildirim (sayı pop'u, tween, zamanlayıcı)
		# ilerlemiyordu ve ekran görüntüsü onları hiç göstermiyordu.
		_n.get_tree().paused = false
		_menu_ok = true
		_t0 = Time.get_ticks_msec()
		return false
	if not _menu_ok:
		return false
	var t: float = float(Time.get_ticks_msec() - _t0) / 1000.0
	if not _kirdi and t >= 0.6:
		_kirdi = true
		# kameranın önündeki propları bul ve kır
		var cam := root.get_viewport().get_camera_3d()
		if cam == null:
			print("kamera yok"); quit(1); return true
		var cp := cam.global_position
		var ileri := -cam.global_transform.basis.z
		var adaylar: Array = []
		for p in _n.get_tree().get_nodes_in_group("breakable"):
			if not (p is Node3D):
				continue
			var v: Vector3 = (p as Node3D).global_position - cp
			if v.length() < 26.0 and v.normalized().dot(ileri) > 0.55:
				adaylar.append(p)
		adaylar.sort_custom(func(a, b):
			return a.global_position.distance_to(cp) < b.global_position.distance_to(cp))
		for i in mini(9, adaylar.size()):
			var pr = adaylar[i]
			if is_instance_valid(pr) and pr.has_method("take_hit"):
				pr.take_hit(cp, 99.0)
				_kirilan += 1
		print("kırılan prop: %d (aday %d)" % [_kirilan, adaylar.size()])
		_t0 = Time.get_ticks_msec()
		return false
	if not _kirdi:
		return false
	# KIRILMADAN 0.65 s SONRA: sekiz kademeli gecikmenin (0.085 s adım) sonuncusu
	# 0.60 s'de belirir; 0.65 s hepsinin ekranda olduğu tek an.
	if t >= 0.65:      # parçalar havadayken ve pop'lar sıralanmışken yakala
		var out: String = OS.get_environment("QA_OUT")
		if out == "":
			out = "/Volumes/ZA/Umuty/docs/qa/looks/bash_debris.png"
		print("ağaç duraklatılmış mı: %s" % str(_n.get_tree().paused))
		for x in _n.get_tree().get_nodes_in_group("__pop"):
			if is_instance_valid(x):
				print("  pop: bekle=%.3f t=%.3f alfa=%.2f proc=%s"
					% [x.get("_bekle"), x.get("_t"), (x as Label3D).modulate.a,
					   str(x.is_processing())])
				break
		var gorunen := 0
		for x in _n.get_tree().get_nodes_in_group("__pop"):
			if is_instance_valid(x) and (x as Label3D).modulate.a > 0.15:
				gorunen += 1
		root.get_texture().get_image().save_png(out)
		print("görünen sayı pop'u: %d" % gorunen)
		print("kare yazıldı: %s" % out)
		quit(0 if _kirilan > 0 else 1)
		return true
	return false


func _menu_kapat(n: Node) -> bool:
	if n.has_method("hide_menu"):
		n.call("hide_menu")
		var cfg = n.get("_cfg")
		if cfg is Dictionary and cfg.has("on_play"):
			var cb = cfg["on_play"]
			if cb is Callable and (cb as Callable).is_valid():
				(cb as Callable).call()
		return true
	for c in n.get_children():
		if _menu_kapat(c):
			return true
	return false
