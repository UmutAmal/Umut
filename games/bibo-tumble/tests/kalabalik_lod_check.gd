extends SceneTree
## KALABALIK ANİMASYON LOD'U GERÇEKTEN İLERLİYOR MU.
##
## `AnimLod` tribün oynatıcılarını MANUAL kipe alıyor: artık kendi kendilerine
## ilerlemezler, sürücü onları `advance()` ile iter. Sürücü kurulmazsa ya da
## grup boş kalırsa **kalabalık DONAR ve hiçbir hata çıkmaz** — bu deponun en
## pahalı kusur sınıfı (bkz. sessiz yol notları). O yüzden kayıt eden fonksiyon
## sürücüyü kendi kuruyor ve bu test o zincirin ucunu ölçüyor.
##
## Üç şey doğrulanır:
##   1. Kalabalık kaydı BOŞ DEĞİL (yoksa LOD hiç uygulanmamış demektir ve
##      kare kazancı da yoktur — sessizce "temiz" görünmemeli).
##   2. Kalabalık oynatıcılarının animasyon konumu İLERLİYOR.
##   3. Oyuncunun rig'i kalabalığa KARIŞMAMIŞ (tam hızda kalmalı).
##
## Exit 0 = PASS.
var _f := 0
var _m: Node
var _ilk := {}

func _initialize() -> void:
	var yol: String = ProjectSettings.get_setting("application/run/main_scene", "")
	_m = (load(yol) as PackedScene).instantiate()
	root.add_child(_m)

func _oyna(n: Node) -> bool:
	if n.has_method("hide_menu"):
		n.call("hide_menu")
		var cfg = n.get("_cfg")
		if cfg is Dictionary and cfg.has("on_play"):
			var cb = cfg["on_play"]
			if cb is Callable and (cb as Callable).is_valid():
				(cb as Callable).call()
		return true
	for c in n.get_children():
		if _oyna(c):
			return true
	return false

func _oyuncunun_mu(n: Node) -> bool:
	var p := n
	while p != null:
		if p is CharacterBody3D or p is RigidBody3D:
			return true
		p = p.get_parent()
	return false

func _process(_d: float) -> bool:
	_f += 1
	if _f == 4:
		_oyna(_m)
		return false
	if _f < 40:
		return false
	var grup := get_nodes_in_group(AnimLod.GRUP)
	if _f == 40:
		if grup.is_empty():
			print("[kalabalik] grup BOŞ — `AnimLod.kalabalik_yap()` hiç "
				+ "çağrılmamış ya da oynatıcı bulamamış; LOD uygulanmıyor")
			quit(1)
			return true
		for n in grup:
			var ap := n as AnimationPlayer
			if ap != null:
				_ilk[ap.get_instance_id()] = ap.current_animation_position
		return false
	# 20 Hz'de birkaç adım atması için pay
	if _f < 70:
		return false
	var donmus := 0
	var oyuncu_kacak := 0
	for n in grup:
		var ap := n as AnimationPlayer
		if ap == null or not is_instance_valid(ap):
			continue
		if _oyuncunun_mu(ap):
			oyuncu_kacak += 1
		var id := ap.get_instance_id()
		if _ilk.has(id) and is_equal_approx(_ilk[id], ap.current_animation_position):
			donmus += 1
	var hata := 0
	if donmus > 0:
		print("[kalabalik] %d/%d oynatıcı DONMUŞ — MANUAL kipteler ama sürücü "
			% [donmus, grup.size()] + "onları ilerletmiyor; tribün taş kesilir")
		hata += 1
	if oyuncu_kacak > 0:
		print("[kalabalik] %d oynatıcı OYUNCUYA ait ama kalabalığa alınmış — "
			% oyuncu_kacak + "oyuncu animasyonu 20 Hz'e düşer, bu görünür")
		hata += 1
	if hata > 0:
		quit(1)
		return true
	print("[kalabalik] %d tribün oynatıcısı LOD altında ve ilerliyor -> PASS"
		% grup.size())
	quit(0)
	return true
