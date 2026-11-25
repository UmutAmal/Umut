extends SceneTree
## AKTİF RAGDOLL TESTİ — şartnamede yazılan ölçümler.
##
## Üç soru:
##   1. Yaşayan düşman AYAKTA KALIYOR mu? (PD katsayıları yeterli mi)
##   2. Ölünce GERÇEKTEN düşüyor mu? (tork kesiliyor mu)
##   3. Bacak hasarı hızı düşürüyor mu? (uzuv hasarı işe yarıyor mu)
## Bunlar yazılmazsa "aktif ragdoll yaptım" cümlesi doğrulanamaz.

var _f := 0
var _phase := 0
var _live: ActiveRagdoll
var _dead: ActiveRagdoll
var _hurt: ActiveRagdoll
var _live_y0 := 0.0
var _dead_y0 := 0.0
var _hurt_x0 := 0.0
var _live_x0 := 0.0
var _ok := 0
var _fail := 0

## Gövdenin ayaklardan yüksekliği — "ayakta mı" sorusunun ölçülebilir hâli.
func _uprightness(r: ActiveRagdoll) -> float:
	var feet: float = maxf(
		(r.bodies[ActiveRagdoll.Limb.LEG_L] as RigidBody2D).global_position.y,
		(r.bodies[ActiveRagdoll.Limb.LEG_R] as RigidBody2D).global_position.y)
	return feet - r.torso_position().y

func _c(n: String, cond: bool, detay := "") -> void:
	if cond:
		_ok += 1
	else:
		_fail += 1
		print("  ✗ %s  %s" % [n, detay])

func _initialize() -> void:
	var root2 := Node2D.new()
	root.add_child(root2)
	# zemin
	var ground := StaticBody2D.new()
	# DÜZ DİKDÖRTGEN ZEMİN: `WorldBoundaryShape2D`in normal/distance işareti
	# karışıyor ve zeminin nerede olduğu belirsizleşiyor. Dikdörtgen tartışmasız.
	var gc := CollisionShape2D.new()
	var gs := RectangleShape2D.new()
	gs.size = Vector2(4000.0, 80.0)
	gc.shape = gs
	gc.position = Vector2(600.0, 260.0)
	ground.add_child(gc)
	ground.collision_layer = 1
	root2.add_child(ground)

	_live = ActiveRagdoll.new()
	_live.position = Vector2(200.0, 120.0)
	root2.add_child(_live)
	_live.build(Color("#8A6BA8"))

	_dead = ActiveRagdoll.new()
	_dead.position = Vector2(500.0, 120.0)
	root2.add_child(_dead)
	_dead.build(Color("#8A6BA8"))

	_hurt = ActiveRagdoll.new()
	_hurt.position = Vector2(800.0, 120.0)
	root2.add_child(_hurt)
	_hurt.build(Color("#8A6BA8"))
	# iki bacağı da ağır hasarlı
	_hurt.limb_hp[ActiveRagdoll.Limb.LEG_L] = 10.0
	_hurt.limb_hp[ActiveRagdoll.Limb.LEG_R] = 10.0

func _process(_d: float) -> bool:
	_f += 1
	# ÖNCE OTURSUNLAR: ilk sürümde ölçümü 30. karede alıyordum ve o an ikisi de
	# HAVADAYDI — ölçtüğüm şey "ayakta kalma" değil, ortak serbest düşüştü.
	# Doğru ölçüm: yere otur, sonra birini öldür, sonra karşılaştır.
	if _f == 90:
		_live_x0 = _live.torso_position().x
		_hurt_x0 = _hurt.torso_position().x
		_dead.die()
		return false
	if _f < 260:
		return false

	# ── DOĞRU ÖLÇÜT: GÖVDENİN AYAKLARDAN YÜKSEKLİĞİ ──────────────────────────
	# Ayakta duran ragdoll'da gövde ayakların belirgin üstündedir; çöken ragdoll'da
	# her şey aynı hizaya iner. Mutlak y düşüşü değil, bu FARK ölçülmeli.
	var live_h := _uprightness(_live)
	var dead_h := _uprightness(_dead)
	# EŞİK GEOMETRİDEN: duruş pozunda gövde merkezi ayak merkezinin 30 px üstünde.
	# Yürüyüş salınımı birkaç piksel yer, o yüzden 25 px gerçekçi alt sınır.
	_c("yaşayan düşman ayakta duruyor", live_h > 25.0,
	   "gövde ayaklardan %.0f px yukarıda (gerek >25)" % live_h)
	_c("ölü ragdoll çöküyor", dead_h < live_h * 0.6,
	   "yaşayan %.0f px · ölü %.0f px" % [live_h, dead_h])

	# 3) UZUV YAPISI
	_c("6 uzuv", _live.bodies.size() == 6, "%d" % _live.bodies.size())
	_c("5 eklem", _live.joints.size() == 5, "%d" % _live.joints.size())

	# 4) BACAK HASARI HIZI DÜŞÜRÜR
	var live_run: float = absf(_live.torso_position().x - _live_x0)
	var hurt_run: float = absf(_hurt.torso_position().x - _hurt_x0)
	_c("bacak hasarı yürümeyi yavaşlatıyor", hurt_run < live_run * 0.75,
	   "sağlam %.0f px · hasarlı %.0f px" % [live_run, hurt_run])

	# 5) KAFA VURUŞU DAHA ÇOK HASAR
	var a := ActiveRagdoll.new()
	root.add_child(a)
	a.build(Color("#8A6BA8"))
	a.hit(ActiveRagdoll.Limb.HEAD, 10.0, Vector2.ZERO)
	var head_dmg: float = 100.0 - a.health
	var b := ActiveRagdoll.new()
	root.add_child(b)
	b.build(Color("#8A6BA8"))
	b.hit(ActiveRagdoll.Limb.TORSO, 10.0, Vector2.ZERO)
	var torso_dmg: float = 100.0 - b.health
	_c("kafa vuruşu gövdeden çok hasar", head_dmg > torso_dmg * 2.0,
	   "kafa %.0f · gövde %.0f" % [head_dmg, torso_dmg])

	print("\n[ragdoll] %d geçti · %d kaldı" % [_ok, _fail])
	print("  dikeylik: yaşayan %.0f px · ölü %.0f px" % [live_h, dead_h])
	print("  yürüme: sağlam %.0f px · hasarlı bacak %.0f px" % [live_run, hurt_run])
	quit(1 if _fail > 0 else 0)
	return true
