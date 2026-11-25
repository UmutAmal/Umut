extends SceneTree
## Umuty QA — HEDEFLİ İNCELEME ÇEKİMİ.
##
## NEDEN VAR: oynama videosundan çıkan kareler her zaman KAMERANIN baktığı yeri gösterir.
## bibo-bash'te kamera oyuncuyu takip ettiği için 408 yol parçasının hiçbiri kareye
## girmedi (en yakını 32 m uzakta) ve "yollar düzeldi mi?" sorusu ölçülemedi.
## Bu sürücü sahneyi açar, KENDİ kamerasını istenen noktaya koyar ve oraya baktırır —
## böylece dünyanın herhangi bir yeri incelenebilir.
##
## Kullanım:
##   QA_EYE="0,26,0" QA_LOOK="60,0,60" QA_OUT=/tmp/x.png godot --path <proje> -s res://_qa_inspect.gd
##
## ⚠ SINIR — QA_KEEPCAM=1 (oyunun KENDİ kamerasını koru) GÜVENİLİR DEĞİL.
## bibo-dash'te bu kip karenin alt %70'ini boş gökyüzü olarak gösterdi; "dünyanın
## yarısı eksik" diye teşhis koydum. Oysa AYNI poza kendi kameramı koyunca sahne
## eksiksiz çıktı, gerçek oyun videosunda da kusursuzdu. Yani kusur oyunda değil,
## `-s` SceneTree sürücüsünde oyunun kendi kamerasının çerçevelenmesindeydi.
## KURAL: "oyun nasıl görünüyor?" sorusunun tek geçerli kanıtı `tools/qa/play.py`
## ile alınan GERÇEK OYUN VİDEOSUDUR. Bu sürücü yalnız KENDİ kamerasıyla
## (QA_EYE/QA_LOOK) hedefli inceleme için kullanılır.

var _f := 0
## Kaç kare beklenip çekileceği. Varsayılan 60; koşu/oynanış hâlini görmek için
## yükseltilir (menü kapandıktan sonra oyunun gerçekten başlaması zaman alır).
var _shoot_at := 60
var _node: Node
var _cam: Camera3D

func _initialize() -> void:
	seed(20260728)
	if OS.get_environment("QA_FRAMES") != "":
		_shoot_at = int(OS.get_environment("QA_FRAMES"))
	var path: String = ProjectSettings.get_setting("application/run/main_scene", "")
	_node = load(path).instantiate()
	root.add_child(_node)

func _v(name_: String, fallback: Vector3) -> Vector3:
	var raw := OS.get_environment(name_)
	if raw == "":
		return fallback
	var parts := raw.split(",")
	if parts.size() != 3:
		return fallback
	return Vector3(float(parts[0]), float(parts[1]), float(parts[2]))

func _process(_dt: float) -> bool:
	_f += 1
	if _f == 5 and OS.get_environment("QA_KEEPMENU") == "1":
		# MENÜ EKRANINI ÖLÇMEK İÇİN: menüyü kapatma, olduğu gibi bırak.
		paused = false
		return false
	if _f == 5:
		# MENÜYÜ KAPAT: menü perdesi (a=0.72) dünyayı örtüyor ve inceleme karesi
		# oyunu değil arayüzü gösteriyordu.
		_hide_menu(_node)
		paused = false
		return false
	if _f == 30:
		# oyunun kendi kameralarını devre dışı bırak, kendi kameramızı kur
		for c in _cams(_node):
			(c as Camera3D).current = false
		_cam = Camera3D.new()
		root.add_child(_cam)
		_cam.current = true
		_cam.fov = float(OS.get_environment("QA_FOV")) if OS.get_environment("QA_FOV") != "" else 60.0
		_cam.global_position = _v("QA_EYE", Vector3(0.0, 30.0, 30.0))
		_cam.look_at(_v("QA_LOOK", Vector3.ZERO), Vector3.UP)
		return false
	if _f == _shoot_at - 5 and OS.get_environment("QA_NOHUD") == "1":
		# HUD'SIZ KARE: sanat yönü ölçeri (look.py) "ufuk kesiği"ni satır bazlı
		# parlaklık sıçramasından bulur. Ekrandaki HUD plakalarının keskin kenarları
		# bu ölçüyü kirletiyordu — ölçülen 0.54'ün kaynağı gökyüzü değil, görev
		# banner'ının kendi kenarıydı. Dünya ölçülecekse arayüz kaldırılmalı.
		# KÖKTEN TARA: ilk sürüm yalnız ana sahnenin altını geziyordu. Oysa oyun kabuğu
		# (game_shell) kendi CanvasLayer'ını AĞACIN KÖKÜNE ekleyebiliyor; o zaman gizlenmiyor
		# ve ölçüm dünyayı değil arayüzü ölçüyordu. bibo-dash'te karenin alt %70'ini
		# kaplayan "boşluk" tam olarak buydu.
		for cl in _layers(root):
			(cl as CanvasLayer).visible = false
		return false
	if _f < _shoot_at:
		return false
	var out := OS.get_environment("QA_OUT")
	if out == "":
		out = "res://inspect.png"
	root.get_texture().get_image().save_png(out)
	quit(0)
	return true

func _layers(n: Node) -> Array:
	var o := []
	if n is CanvasLayer:
		o.append(n)
	for c in n.get_children():
		o += _layers(c)
	return o

func _cams(n: Node) -> Array:
	var o := []
	if n is Camera3D:
		o.append(n)
	for c in n.get_children():
		o += _cams(c)
	return o

func _hide_menu(n: Node) -> bool:
	if n.has_method("hide_menu"):
		n.call("hide_menu")
		# DURAKLAMAYI DA KALDIR.
		# `hide_menu()` yalnız paneli gizliyor; ağaç DURAKLI kalıyordu. Duraklı
		# ağaçta `_process` hiç çağrılmıyor, yani zamana bağlı her şey donuyor:
		# tween'ler, zamanlayıcılar, parçacıklar, sayı pop'ları, animasyonlar.
		# Bu araçla çekilen kareler bu yüzden oyunun DONMUŞ bir hâlini
		# gösteriyordu ve "geri bildirim yok" gibi yanlış teşhislere yol açtı
		# (bibo-bash'te sayı pop'u çalıştığı hâlde alfası hep 0.00 ölçüldü).
		# Gerçek oyunda OYNA'ya basmak ağacı çalıştırır; araç da aynısını yapmalı.
		if n.get_tree():
			n.get_tree().paused = false
		var cfg = n.get("_cfg")
		if cfg is Dictionary and cfg.has("on_play"):
			var cb = cfg["on_play"]
			if cb is Callable and (cb as Callable).is_valid():
				(cb as Callable).call()
		return true
	for c in n.get_children():
		if _hide_menu(c):
			return true
	return false
