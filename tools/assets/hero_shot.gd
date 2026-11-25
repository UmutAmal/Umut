extends SceneTree
## Umuty — İKON KAHRAMAN RENDER'I.
##
## NEDEN VAR: ilk ikon denemem düz vektör siluetleriydi ve kullanıcı haklı olarak
## "çok kötü" dedi. AAA mobil rakipler (Subway Surfers, Clash Royale, Brawl Stars)
## ikonlarında SOYUT ŞEKİL değil, oyunun KENDİ KAHRAMANINI render eder: hacim,
## stüdyo ışığı, kenar ışığı, temas gölgesi. Bu oyunların gerçek bir maskotu var
## (BiboRig: fasulye gövde, koca gözler, anten) — ikon onu göstermeli.
##
## Bu sürücü maskotu stüdyo kurulumunda ŞEFFAF arka plan üzerine render eder;
## kompozisyon (arka plan, ışık huzmesi, gölge) Python tarafında yapılır.
##
## Ortam değişkenleri:
##   QA_CHAR   karakter kimliği (character-a..f)
##   QA_POSE   duruş (punch/run_fast/jump/cheer/idle)
##   QA_OUT    çıktı PNG yolu

var _f := 0
var _rig: Node3D

func _initialize() -> void:
	seed(20260729)
	root.transparent_bg = true

	var world := Node3D.new()
	root.add_child(world)

	var char_id := OS.get_environment("QA_CHAR")
	if char_id == "":
		char_id = "character-a"
	var pose := OS.get_environment("QA_POSE")
	if pose == "":
		pose = "cheer"

	var holder := Node3D.new()
	world.add_child(holder)
	_rig = BiboRig.attach(holder, char_id, 1.0)
	if _rig.has_method("set"):
		_rig.set("state", pose)
	# maskot -Z'ye bakar; hafif çevirip 3/4 kahraman açısı veriyoruz
	# 3/4 KAHRAMAN AÇISI: tam karşıdan bakınca açık renkli göbek yaması kareyi
	# dolduruyor ve karakter beyaz bir yumurtaya benziyordu. Yandan çevirince
	# gövdenin KENDİ RENGİ (kimlik rengi) görünür.
	var yaw := 236.0
	if OS.get_environment("QA_YAW") != "":
		yaw = float(OS.get_environment("QA_YAW"))
	holder.rotation_degrees = Vector3(0.0, yaw, 0.0)

	# ── STÜDYO IŞIĞI (üç nokta) ───────────────────────────────────────────────
	# ANAHTAR: sıcak, güçlü, gölgeli — hacmi bu üretir
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38.0, -42.0, 0.0)
	key.light_energy = 1.25
	key.light_color = Color("#FFF0D6")
	key.shadow_enabled = true
	key.shadow_bias = 0.02
	world.add_child(key)
	# KENAR IŞIĞI: arkadan soğuk — silueti arka plandan ayırır, "pahalı" görünüm
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-12.0, 160.0, 0.0)
	rim.light_energy = 1.15
	rim.light_color = Color("#9FD8FF")
	world.add_child(rim)
	# DOLGU: karşıdan zayıf — gölgeler ölü siyah olmasın
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, 62.0, 0.0)
	fill.light_energy = 0.30
	fill.light_color = Color("#FFD9C0")
	world.add_child(fill)

	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR   # şeffaflığı korur
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#C8D8F0")
	env.ambient_light_energy = 0.26
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.55
	if OS.get_environment("QA_EXPO") != "":
		env.tonemap_exposure = float(OS.get_environment("QA_EXPO"))
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.25
	env.adjustment_contrast = 1.12
	env.glow_enabled = true
	env.glow_intensity = 0.14
	env.glow_bloom = 0.03
	we.environment = env
	world.add_child(we)

	var cam := Camera3D.new()
	cam.fov = 26.0                       # uzun lens: perspektif bozulması olmasın
	world.add_child(cam)
	cam.current = true
	# `look_at` düğüm AĞACA GİRMEDEN çağrılamaz (_initialize sırasında add_child
	# henüz işlenmemiş olabiliyor). `look_at_from_position` konumu ve yönü birlikte
	# kurar ve ağaç durumundan bağımsızdır.
	# Mesafe/pozlama ölçümle kalibre edilir (QA_DIST / QA_EXPO taraması).
	var d := 4.6
	if OS.get_environment("QA_DIST") != "":
		d = float(OS.get_environment("QA_DIST"))
	var eye := Vector3(0.40, 0.46, 1.0).normalized() * d + Vector3(0.0, 0.55, 0.0)
	cam.look_at_from_position(eye, Vector3(0.0, 0.66, 0.0), Vector3.UP)

func _process(_dt: float) -> bool:
	_f += 1
	if _f < 24:
		return false                     # rig'in kendi animasyonu otursun
	var out := OS.get_environment("QA_OUT")
	if out == "":
		out = "res://hero.png"
	root.get_texture().get_image().save_png(out)
	quit(0)
	return true
