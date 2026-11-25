extends SceneTree
## DENGE TESTİ — gerçek oyun sahnesinde ölçüm.
##
## `ragdoll_test` ragdoll'u YALITILMIŞ ortamda sınar. Bu test asıl soruyu sorar:
## OYUNUN İÇİNDE düşmanlar ayakta duruyor, kafalarını dik tutuyor ve oyuncuya
## doğru yürüyor mu?
##
## NEDEN KAFA AÇISI ÖLÇÜLÜYOR: ekran görüntüsünde kafalar yana devrikti ama
## "ayakta" ölçütü (gövde-ayak yüksekliği) bunu YAKALAMIYORDU. Gözle gördüğüm
## her kusurun bir sayısı olmalı, yoksa düzeldiğini kanıtlayamam.

var _f := 0
var _n: Node
var _start := {}
## Bkz. damage_test: başsız modda idle kare sayısı gerçek süreyi VERMEZ.
var _p0 := 0

func _initialize() -> void:
	seed(20260730)
	_n = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_n)

func _process(_d: float) -> bool:
	_f += 1
	# 60. karede başlangıç konumlarını al — yürüme mesafesi için taban
	if _f == 60:
		_p0 = Engine.get_physics_frames()
		for e in _n.get("enemies"):
			if is_instance_valid(e) and bool(e.get("alive")):
				_start[e.get_instance_id()] = (e.get("bodies")[1] as RigidBody2D).global_position.x
		return false
	if _f < 240:
		return false

	var enemies: Array = _n.get("enemies")
	var terrain = _n.get("terrain")
	var ayakta := 0
	var cokmus := 0
	var gomulu := 0
	var toplam := 0
	var hsum := 0.0
	var hmax := 0.0
	var yuruyen := 0
	var mesafe := 0.0

	for e in enemies:
		if not is_instance_valid(e) or not bool(e.get("alive")):
			continue
		toplam += 1
		var bodies: Array = e.get("bodies")
		var head: RigidBody2D = bodies[0]
		var torso: RigidBody2D = bodies[1]
		var feet: float = maxf((bodies[4] as RigidBody2D).global_position.y,
							   (bodies[5] as RigidBody2D).global_position.y)
		if feet - torso.global_position.y > 22.0:
			ayakta += 1
		else:
			cokmus += 1
		var gy: float = terrain.call("ground_y", torso.global_position.x)
		if torso.global_position.y > gy + 10.0:
			gomulu += 1
		var a: float = absf(angle_difference(head.rotation, 0.0))
		hsum += a
		hmax = maxf(hmax, a)
		var id: int = e.get_instance_id()
		if _start.has(id):
			var d: float = _start[id] - torso.global_position.x   # sola yürür
			mesafe += d
			if d > 25.0:
				yuruyen += 1

	print("dalga düşmanı: %d" % toplam)
	if toplam == 0:
		print("  ✗ hiç düşman yok")
		quit(1)
		return true
	var havg: float = hsum / float(toplam)
	print("  ayakta: %d · çökmüş: %d · zemine gömülü: %d" % [ayakta, cokmus, gomulu])
	print("  kafa açısı ort %.3f rad (%.1f°) · en kötü %.3f rad (%.1f°)"
		% [havg, rad_to_deg(havg), hmax, rad_to_deg(hmax)])
	var gecen: float = maxf(float(Engine.get_physics_frames() - _p0)
		/ float(Engine.physics_ticks_per_second), 0.001)
	print("  ilerleyen: %d · ortalama %.1f px (%.2f s → %.1f px/s)"
		% [yuruyen, mesafe / float(toplam), gecen,
		   mesafe / float(toplam) / gecen])

	var hata := 0
	var oran: float = float(ayakta) / float(toplam)
	print("  ayakta oranı %%%.0f" % (oran * 100.0))
	if oran < 0.7:
		print("  ✗ düşmanlar oyunun içinde ayakta duramıyor"); hata += 1
	if havg > 0.25 or hmax > 0.60:
		print("  ✗ kafa dik durmuyor (sınır: ort<0.25 · en kötü<0.60 rad)"); hata += 1
	if float(yuruyen) / float(toplam) < 0.7:
		print("  ✗ düşmanlar oyuncuya doğru ilerlemiyor"); hata += 1
	if gomulu > 0:
		print("  ✗ zemine gömülen düşman var"); hata += 1
	if hata == 0:
		print("  ✓ ayakta · kafa dik · oyuncuya doğru yürüyor")
	quit(hata)
	return true
