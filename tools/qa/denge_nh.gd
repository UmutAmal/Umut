extends SceneTree
## NIGHT-HUNT EĞLENCE KAPISI — NİŞAN POLİTİKASI YAYILIMI.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — `balance_test.gd` adına rağmen dengeyi ÖLÇMÜYOR
## ═══════════════════════════════════════════════════════════════════════════
##
## O testin dört ölçütü de FİZİK doğruluğu: düşman ayakta mı, kafası dik mi,
## oyuncuya doğru yürüyor mu, zemine gömülmüş mü. Hepsi gerekli, ama hiçbiri
## "bu oyunda ilginç karar var mı" sorusuna dokunmuyor. Adı yüzünden kapsandığı
## sanılıyordu — test listesinde "balance_test ✓" görünüyor.
##
## Stüdyo standardı §2.3b bu soruyu şöyle ölçülebilir yapıyor: aynı oyunu
## BİRKAÇ makul politikayla oyna, sonuçlar arasındaki YAYILIMA bak. Bütün
## politikalar aynı sonucu veriyorsa oyuncunun seçimi sonucu değiştirmiyor
## demektir — yani karar yok, dekor var.
##
## night-hunt'ın rakipten üstünlük iddiası tam olarak buraya dayanıyor
## (`DESIGN.md`): uzuv hasarı nişan almayı KARAR haline getirecek. Uzuv
## çarpanları gerçekten ayrışmış (kafa 3,0 · gövde 1,0 · bacak 0,7 · kol 0,6),
## ama ayrışmış sayı otomatik olarak karar üretmez — ölçülmesi gerekir.
##
## ═══════════════════════════════════════════════════════════════════════════
## HARNESS TUZAĞI — OYUN DALGA ARASINDA DURUYOR
## ═══════════════════════════════════════════════════════════════════════════
##
## `hud.yukselis_ac()` `get_tree().paused = true` yapıyor. Kart seçmeyen bir
## bot dalga 2'de KİLİTLENİYOR: ölçümde beş düşman tam 702 px'te donuyor,
## oyuncunun canı 100'de kalıyor, sayaçlar duruyor. Bu bir oyun kusuru değil
## ama ölçüm kusuru: kart seçmeden yapılan her uzun ölçüm DURMUŞ bir oyunu
## ölçer ve bunu söylemez.

const KARE_TAVAN := 36000     # 10 dk; ulaşılırsa sonuçta bildirilir
const MENZIL := 520.0         # tabanca menzili — bundan uzağa ateş boşa gider

var _f := 0
var _n: Node
var _pol := ""
var _kart := 0


func _initialize() -> void:
	var s := OS.get_environment("NH_SEED")
	seed(int(s) if s != "" else 20260730)
	_pol = OS.get_environment("NH_POL")
	_n = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_n)


## Politikaya göre nişan noktası. Uzuvlar `ragdoll.gd`deki Limb sırasıyla:
## 0 kafa · 1 gövde · 2-3 kol · 4-5 bacak.
func _hedef(e: Node) -> Vector2:
	var b: Array = e.get("bodies")
	match _pol:
		"kafa": return (b[0] as RigidBody2D).global_position
		"govde": return (b[1] as RigidBody2D).global_position
		"kol": return (b[2] as RigidBody2D).global_position
		"bacak": return (b[4] as RigidBody2D).global_position
		"karma":
			# KARMA — tasarımın iddia ettiği karar. Düşman UZAKTAYSA kafaya
			# (hızlı öldür), YAKINSA bacağa (yavaşlat, zaman kazan). Saf
			# politikalar ayrışıyor ama sıralamaları hiç çakışmıyorsa karar
			# yoktur; karar varsa karışım saf en iyiyi GEÇMELİDİR.
			var p = _n.get("player")
			var d: float = (e.call("torso_position") as Vector2).distance_to(p.global_position)
			return ((b[4] as RigidBody2D).global_position if d < 220.0
					else (b[0] as RigidBody2D).global_position)
		_: return (b[1] as RigidBody2D).global_position + Vector2(0.0, -26.0)


## Yükseliş kartı açıksa seç. Düğmenin kendi `pressed` işleyicisi hem kaplamayı
## kapatır hem sinyali yayar; sinyali doğrudan yaymak kaplamayı açık bırakırdı.
func _kart_sec() -> bool:
	var hud = _n.get("_hud")
	if hud == null or not is_instance_valid(hud):
		return false
	var kok = hud.get("_yukselis_kok")
	if kok == null or not is_instance_valid(kok):
		return false
	for d in (kok as Node).find_children("*", "Button", true, false):
		(d as Button).pressed.emit()
		_kart += 1
		return true
	return false


func _process(_d: float) -> bool:
	_f += 1
	var p = _n.get("player")
	if p == null:
		return false
	if _kart_sec():
		return false
	var en_yakin: Node = null
	var en_kisa := INF
	for e in (_n.get("enemies") as Array):
		if not is_instance_valid(e) or not bool(e.get("alive")):
			continue
		var d: float = (e.call("torso_position") as Vector2).distance_to(p.global_position)
		if d < en_kisa:
			en_kisa = d
			en_yakin = e
	if en_yakin != null:
		_n.set("_qa_aim", _hedef(en_yakin))
	# HAREKET KURALI BÜTÜN POLİTİKALARDA AYNI — yoksa ölçülen şey nişan değil
	# yürüyüş olurdu. Menzil dışındaysa yaklaş, içindeyse dur.
	p.set("touch_axis", 0.0 if en_kisa <= MENZIL else 1.0)

	var can: float = float(p.get("health"))
	if can > 0.0 and _f < KARE_TAVAN:
		return false
	print("[DENGE_NH] pol=%s tohum=%s kare=%d dalga=%d oldurme=%d skor=%d kart=%d tavan=%s"
		% [_pol, OS.get_environment("NH_SEED"), _f, int(_n.get("wave")),
		   int(_n.get("kills")), int(_n.get("score")), _kart,
		   "evet" if _f >= KARE_TAVAN else "hayir"])
	quit()
	return true
