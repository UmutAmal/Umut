extends SceneTree
## HUD KARE YAKALAYICI — kombo göstergesinin EZİLİP EZİLMEDİĞİNİ ekran karesinden ölçmek için.
##
## NEDEN AYRI BİR YAKALAYICI: "kombo görünüyor mu" sorusunun tek dürüst cevabı PİKSELDİR.
## `flash_pickup()` eskiden komboyla AYNI etikete yazıyordu; hangi metnin ekranda kaldığını
## ancak çizilmiş kareye bakarak kanıtlayabiliriz. Bu betik HUD'u kurar, komboyu doldurur,
## hemen ardından jeton bildirimini tetikler ve kareyi PNG'ye yazar.
##
## Dosya adında "shot" geçer → `tools/qa/run_tests.py` bunu test olarak KOŞMAZ (pencere ister).
##
## Kullanım:
##   QA_OUT=/tmp/hud.png godot --path games/bibo-bash -s res://tests/hud_frame_shot.gd

var _f := 0
var _hud: CanvasLayer
var _hype: Node

func _initialize() -> void:
	# HUD sinyalleri "hype" grubundaki düğüme bağlanır; gerçek sistemi kur ki
	# kare gerçek veri yolundan geçsin (elle etiket doldurmak yalancı kanıt olurdu).
	_hype = load("res://scripts/systems/hype_system.gd").new()
	root.add_child(_hype)
	_hud = (load("res://scenes/ui/HUD.tscn") as PackedScene).instantiate()
	root.add_child(_hud)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 6:
		# 7'li kombo + yüksek skor: oyuncunun en çok görmek istediği an
		for i in 7:
			_hype.award(30)
		return false
	if _f == 10:
		# Jeton toplandı — ESKİDEN bu çağrı kombo satırını siliyordu.
		_hud.flash_pickup(12)
		return false
	if _f == 16:
		RenderingServer.frame_post_draw.connect(_grab, CONNECT_ONE_SHOT)
		return false
	return false

func _grab() -> void:
	var img := root.get_texture().get_image()
	var out := OS.get_environment("QA_OUT")
	if out == "":
		out = "/tmp/bibo_hud.png"
	img.save_png(out)
	# KARENİN YANINDA ANLAMI DA YAZ: hangi etikette hangi metin var, nerede duruyor.
	# Piksel ölçümü "bir sarı satır var" der; hangi OKUMA olduğunu ancak metin söyler.
	for l in _labels(_hud):
		print("QA_HUD_LABEL name=%s rect=%d,%d,%d,%d text=%s" % [
			l.name, int(l.position.x), int(l.position.y),
			int(l.size.x), int(l.size.y), l.text])
	print("QA_HUD_SHOT " + out)
	quit(0)

func _labels(n: Node) -> Array:
	var out: Array = []
	if n is Label:
		out.append(n)
	for c in n.get_children():
		out += _labels(c)
	return out
