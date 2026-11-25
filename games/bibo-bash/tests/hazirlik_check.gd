extends SceneTree
## YUMRUĞUN HAZIRLIK KARESİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLEN KUSUR: `punch()` hedefe `take_hit()` çağrısını AYNI ÇAĞRIDA
## yapıyordu — düğmeye basılan kare, temas karesiydi. Hazırlık yok, bekleyiş
## yok, darbe yok; yalnız sonuç. Dövüş oyununda vuruşun ağır hissetmesi
## HAZIRLIK → TEMAS → TOPARLANMA üçlüsünden doğar; ortadaki olmadan vuruş bir
## olay değil, bir anahtar değişimidir.
##
## Bu test İKİ ŞEYİ BİRDEN kanıtlar ve ikisi de gerekli:
##   1. Temas basılan karede OLMUYOR (hazırlık gerçekten var)
##   2. Temas SONRA geliyor (hazırlık vuruşu yutmuyor)
##
## Yalnız birincisi ölçülseydi, `take_hit`'i tümüyle silmek de testi geçerdi.
## Yalnız ikincisi ölçülseydi, hazırlığı sıfıra indirmek testi geçerdi.

var _f := 0
var _main: Node
var _asama := 0
var _hedef: Node3D
var _vuruldu_kare := -1
var _basildi_kare := -1
var _hatalar: Array[String] = []

func _initialize() -> void:
	var d := DirAccess.open("user://")
	if d != null:
		for f in d.get_files():
			if f.ends_with(".save"):
				d.remove(f)
	_main = load("res://scenes/main/Main.tscn").instantiate()
	root.add_child(_main)

func _process(delta: float) -> bool:
	_f += 1
	if _f == 2:
		root.get_tree().paused = false
	if _f < 6:
		return false

	if _asama == 0:
		_asama = 1
		var players: Array = get_nodes_in_group("player")
		if players.is_empty():
			_bitir(["oyuncu bulunamadı"])
			return true
		var p: Node3D = players[0]

		# ── SABİTLER MAKUL MU ───────────────────────────────────────────────
		# 90 ms altı fark edilmez; 120 ms üstü "oyun geç tepki veriyor" der ki
		# en kötü suçlamadır. Plan §6.5 aralığı bu.
		var h: float = float(p.get("PUNCH_HAZIRLIK"))
		if h < 0.09 or h > 0.12:
			_hatalar.append("hazırlık %.3f sn — 0.09-0.12 arasında olmalı (plan §6.5)" % h)

		# ── SAHTE HEDEF: yumruk menzilinin İÇİNE, tam önüne ─────────────────
		var facing: Vector3 = -p.global_transform.basis.z
		_hedef = _SahteHedef.new()
		# ÖNCE AĞACA EKLE, SONRA KONUMLANDIR: `global_position` ağaç dışında
		# yazılamaz ("Condition !is_inside_tree() is true") ve sessizce
		# yutulur — hedef başlangıçta (0,0,0)'da kalır, yumruk menzilinin
		# dışında olur ve test SAHTE geçerdi.
		root.add_child(_hedef)
		_hedef.global_position = p.global_position + facing * 1.2
		_hedef.add_to_group("breakable")

		_basildi_kare = _f
		p.punch()

		# ── ÖLÇÜT 1: BASILAN KAREDE TEMAS YOK ───────────────────────────────
		if _hedef.vuruldu:
			_hatalar.append("temas BASILAN KAREDE oldu — hazırlık karesi yok")
		return false

	# ── ÖLÇÜT 2: TEMAS SONRA GELİYOR ───────────────────────────────────────
	if _hedef != null and _hedef.vuruldu and _vuruldu_kare < 0:
		_vuruldu_kare = _f

	# Hazırlığın birkaç katı kadar bekle; gelmezse vuruş yutulmuş demektir.
	if _f - _basildi_kare > 40:
		if _vuruldu_kare < 0:
			_hatalar.append("40 kare sonra hâlâ temas yok — hazırlık vuruşu YUTUYOR")
		_bitir(_hatalar)
		return true
	return false


func _bitir(hatalar: Array) -> void:
	if hatalar.is_empty():
		print("[hazirlik] PASS — temas basılan karede DEĞİL, %d kare sonra geldi"
			% (_vuruldu_kare - _basildi_kare))
		quit(0)
	else:
		for h in hatalar:
			print("[hazirlik] HATA: %s" % h)
		quit(1)


## En küçük sahte hedef: yalnız `take_hit` alır ve işaretler.
class _SahteHedef extends Node3D:
	var vuruldu := false
	func take_hit(_from: Vector3, _power: float) -> void:
		vuruldu = true
