extends SceneTree
## HASAR TESTİ — "vurduğun yer önemli" vaadi gerçekten tutuyor mu?
##
## Bu oyunun tek cümlelik vaadi bu. Vaat tutmuyorsa oyun, referanstaki
## "her mermi aynı" tasarımına düşer ve bir farkı kalmaz. Bu yüzden vaadin
## her parçası burada SAYIYLA sınanır:
##   1. bacağa isabet → yürüme hızı ölçülebilir biçimde düşer (topallama)
##   2. kafaya isabet → hasar çarpanı gerçekten 3x
##   3. uzuv canı sıfırlanınca `limb_broken` BİR KEZ tetiklenir
##   4. ölünce ragdoll'a geçilir (gövde donu kalkar, uzuvlar savrulur)
##   5. hasar GÖRÜNÜR olur (LimbArt.damage yazılır)

var _f := 0
var _phase := 0
## FİZİK ADIMI SAYACI. `_process` (idle) başsız modda vsync olmadığı için
## `_physics_process`ten ÇOK daha sık çağrılır — "120 idle kare = 2 saniye"
## varsayımı yanlıştı ve px/s değerlerini üçte birine düşürüyordu.
## Gerçek geçen süre yalnız fizik adımından hesaplanabilir.
var _p0 := 0
var _rag: ActiveRagdoll
var _x0 := 0.0
var _saglam_hiz := 0.0
var _kirik_sayaci := 0
var _hata := 0

func _initialize() -> void:
	seed(4242)
	# zemin
	var g := StaticBody2D.new()
	g.collision_layer = 1
	var cs := CollisionShape2D.new()
	var rc := RectangleShape2D.new()
	rc.size = Vector2(6000.0, 200.0)
	cs.shape = rc
	cs.position = Vector2(0.0, 100.0)
	g.add_child(cs)
	root.add_child(g)

	_rag = ActiveRagdoll.new()
	_rag.kind = 1
	_rag.walk_dir = -1.0
	_rag.position = Vector2(1200.0, -60.0)
	root.add_child(_rag)
	_rag.build(Color("#7A5A3A"), 400.0)   # yüksek can: ölmeden ölçüm yapalım
	_rag.limb_broken.connect(func(_l): _kirik_sayaci += 1)

## `_p0`dan bu yana geçen GERÇEK saniye (fizik adımı üzerinden).
func _gecen() -> float:
	var d: int = Engine.get_physics_frames() - _p0
	return maxf(float(d) / float(Engine.physics_ticks_per_second), 0.001)

func _torso() -> RigidBody2D:
	return _rag.bodies[ActiveRagdoll.Limb.TORSO] as RigidBody2D

func _process(_d: float) -> bool:
	_f += 1
	# ── 1. AŞAMA: sağlam yürüme hızını ölç ───────────────────────────────────
	if _phase == 0:
		if _f == 40:
			_x0 = _torso().global_position.x
			_p0 = Engine.get_physics_frames()
		elif _f == 160:
			_saglam_hiz = absf(_torso().global_position.x - _x0) / _gecen()
			print("sağlam yürüme hızı      : %.1f px/s" % _saglam_hiz)
			# ── BACAĞA İSABET ────────────────────────────────────────────────
			for i in 3:
				_rag.hit(ActiveRagdoll.Limb.LEG_L, 30.0, Vector2(-40.0, 0.0))
			print("sol bacak canı          : %.0f" % float(_rag.limb_hp[ActiveRagdoll.Limb.LEG_L]))
			_x0 = _torso().global_position.x
			_phase = 1
			_f = 0
		return false

	# ── 2. AŞAMA: hasarlı yürüme hızı ────────────────────────────────────────
	if _phase == 1:
		if _f == 20:
			_x0 = _torso().global_position.x
			_p0 = Engine.get_physics_frames()
		elif _f == 140:
			var hasarli: float = absf(_torso().global_position.x - _x0) / _gecen()
			print("bacak vurulduktan sonra : %.1f px/s" % hasarli)
			var dusus: float = 1.0 - hasarli / maxf(_saglam_hiz, 0.001)
			print("  hız düşüşü            : %%%.0f" % (dusus * 100.0))
			if dusus < 0.15:
				print("  ✗ bacak isabeti yürümeyi etkilemiyor (sınır %15)")
				_hata += 1
			else:
				print("  ✓ topallama ölçüldü")

			# ── HASAR GÖRÜNÜR MÜ ─────────────────────────────────────────────
			var la: LimbArt = null
			for ch in (_rag.bodies[ActiveRagdoll.Limb.LEG_L] as Node).get_children():
				if ch is LimbArt:
					la = ch
			if la == null or la.damage <= 0.01:
				print("  ✗ uzuv hasarı ÇİZİME yansımıyor (LimbArt.damage = %s)"
					% ("yok" if la == null else str(la.damage)))
				_hata += 1
			else:
				print("  ✓ hasar çizime yansıyor (damage = %.2f)" % la.damage)

			# ── KAFA ÇARPANI ─────────────────────────────────────────────────
			var c0: float = _rag.health
			_rag.hit(ActiveRagdoll.Limb.TORSO, 10.0, Vector2.ZERO)
			var govde_hasar: float = c0 - _rag.health
			c0 = _rag.health
			_rag.hit(ActiveRagdoll.Limb.HEAD, 10.0, Vector2.ZERO)
			var kafa_hasar: float = c0 - _rag.health
			var oran: float = kafa_hasar / maxf(govde_hasar, 0.001)
			print("kafa/gövde hasar oranı  : %.2fx (gövde %.0f, kafa %.0f)"
				% [oran, govde_hasar, kafa_hasar])
			if absf(oran - 3.0) > 0.15:
				print("  ✗ kafa çarpanı 3.0 değil"); _hata += 1
			else:
				print("  ✓ kafa çarpanı doğru")

			# ── UZUV KIRILMA SİNYALİ TEK KEZ ─────────────────────────────────
			var once: int = _kirik_sayaci
			for i in 4:
				_rag.hit(ActiveRagdoll.Limb.LEG_L, 40.0, Vector2.ZERO)
			print("uzuv kırılma sinyali    : %d kez (sıfırlanmadan önce %d)"
				% [_kirik_sayaci, once])
			if _kirik_sayaci != 1:
				print("  ✗ `limb_broken` tam olarak 1 kez tetiklenmeli"); _hata += 1
			else:
				print("  ✓ sinyal tekrarlamıyor")

			# ── ÖLÜM → RAGDOLL ───────────────────────────────────────────────
			_rag.hit(ActiveRagdoll.Limb.HEAD, 900.0, Vector2(-200.0, -160.0))
			_phase = 2
			_f = 0
		return false

	# ── 3. AŞAMA: ceset gerçekten savruluyor mu ──────────────────────────────
	if _phase == 2:
		if _f == 2:
			_x0 = _torso().global_position.y
			if _rag.alive:
				print("  ✗ düşman ölmedi"); _hata += 1
			if _torso().freeze:
				print("  ✗ ölümde gövde donu kalkmadı — ragdoll'a geçilmiyor")
				_hata += 1
			else:
				print("ölüm: gövde donu kalktı ✓")
		elif _f == 90:
			var dus: float = _torso().global_position.y - _x0
			var acilar := 0.0
			for b in _rag.bodies:
				acilar += absf((b as RigidBody2D).rotation)
			print("ceset düşüşü            : %.1f px · toplam uzuv dönmesi %.2f rad"
				% [dus, acilar])
			if acilar < 0.5:
				print("  ✗ ceset manken gibi duruyor, ragdoll savrulmuyor"); _hata += 1
			else:
				print("  ✓ ceset ragdoll gibi savruluyor")
			print("")
			print("HATA: %d" % _hata)
			quit(_hata)
			return true
	return false
