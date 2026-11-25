extends SceneTree
## Phase 10: faz meld tespiti (2 set, set+dizi, dizi, renk).
var _v: Node
var _f := 0
func _c(r: int, s: int) -> PlayingCard: return PlayingCard.new(r, s)
func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/OnAsama.tscn").instantiate()
	root.add_child(_v)
func _process(_d: float) -> bool:
	_f += 1
	if _f < 3: return false
	# Faz 0: 2 üçlü set → 3''lü 5''ler + 3''lü 9''lar
	var h0 := [_c(5,0),_c(5,1),_c(5,2),_c(9,0),_c(9,1),_c(9,3),_c(2,0)]
	var f0_ok: bool = _v._phase_met(h0, 0)
	var f0_no: bool = not _v._phase_met([_c(5,0),_c(5,1),_c(9,0),_c(9,1),_c(2,0)], 0)
	# Faz 1: set3 + dizi4
	var h1 := [_c(7,0),_c(7,1),_c(7,2),_c(3,0),_c(4,1),_c(5,2),_c(6,3)]
	var f1_ok: bool = _v._phase_met(h1, 1)
	# Faz 3: dizi7
	var h3 := [_c(2,0),_c(3,1),_c(4,2),_c(5,3),_c(6,0),_c(7,1),_c(8,2)]
	var f3_ok: bool = _v._phase_met(h3, 3)
	var f3_no: bool = not _v._phase_met([_c(2,0),_c(3,1),_c(4,2),_c(5,3),_c(6,0),_c(7,1)], 3)
	# Faz 7: 7 aynı renk (suit)
	var h7 := [_c(2,0),_c(4,0),_c(6,0),_c(8,0),_c(10,0),_c(12,0),_c(13,0)]
	var f7_ok: bool = _v._phase_met(h7, 7)
	var ok: bool = f0_ok and f0_no and f1_ok and f3_ok and f3_no and f7_ok
	print("[onasama] 2set=%s/%s set+dizi=%s dizi7=%s/%s renk=%s -> %s" % [str(f0_ok),str(f0_no),str(f1_ok),str(f3_ok),str(f3_no),str(f7_ok),("PASS" if ok else "FAIL")])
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
