extends SceneTree
## Hold''em: 7''den en iyi 5 (flush > çift), kazanan doğru seçilir.
var _v: Node
var _f := 0
func _c(r: int, s: int) -> PlayingCard: return PlayingCard.new(r, s)
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Holdem.tscn").instantiate()
	root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	# flush (5 maça) 7 karttan bulunmalı
	var seven := [_c(2,0),_c(5,0),_c(9,0),_c(12,0),_c(1,0),_c(13,3),_c(4,2)]
	var best: Dictionary = _v._best7(seven)
	var flush_ok: bool = String(best["name"]) == "FLUSH"
	# çift AS > çift Kral
	var aa: Dictionary = _v._best7([_c(1,0),_c(1,1),_c(7,2),_c(9,3),_c(4,0),_c(6,1),_c(2,2)])
	var kk: Dictionary = _v._best7([_c(13,0),_c(13,1),_c(7,2),_c(9,3),_c(4,0),_c(6,1),_c(2,2)])
	var pair_ok: bool = _v._cmp_key(aa["key"], kk["key"]) > 0
	# straight tespiti
	var st: Dictionary = _v._best7([_c(5,0),_c(6,1),_c(7,2),_c(8,3),_c(9,0),_c(2,1),_c(13,2)])
	var straight_ok: bool = String(st["name"]) == "KENT"
	var ok: bool = flush_ok and pair_ok and straight_ok
	print("[holdem] flush=%s pairAAvsKK=%s straight=%s -> %s" % [str(flush_ok),str(pair_ok),str(straight_ok),("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

## TESTİ İDEMPOTENT YAP — kendi ön koşulunu kur.
## NEDEN: kayıt kalıcı olduğu için testler ardışık koşularda BİRİKEN durumla karşılaşıyordu.
## Ölçüldü (bibo-market/smoke_boot, aynı sanal-kutuda 6 koşu):
##   coins=135 → 300 → 495 → 820(FAIL) → 1075 → çöküş
## Yani test ilk üç koşuda yeşil, dördüncüde kırmızı. Bir test kendi ön koşulunu
## kurmuyorsa verdiği yeşil bilgi taşımaz.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
