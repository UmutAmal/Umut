extends SceneTree
## Dalga-1 doğrulama: çapraz-zincir merge REDDİ, saksı zaman-şarjı, fırın coin
## ekonomisi, çoklu-kalem sipariş (eksikse red, tamsa öde), VIP 2×. Exit 0 = PASS.

var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false
	# tahtayı temizle (jeneratörler dahil — sonra yeniden koyacağız)
	for i in _m.grid.size():
		if _m.grid[i] != null:
			(_m.grid[i]["node"] as Node).queue_free()
			_m.grid[i] = null
	# Jeneratörleri geri koy: kayıt hücreyi hatırlıyor ama tahta boşaltıldı.
	_m._jenler_tamamla()
	# 1) ÇAPRAZ-ZİNCİR MERGE REDDİ: gıda-2 + çiçek-2 komşu birleşmemeli
	_m.spawn_at(0, 2, 0)
	_m.spawn_at(1, 2, 1)
	_m.tap_cell(0)
	_m.tap_cell(1)
	var cross_ok: bool = _m.grid[0] != null and _m.grid[1] != null
	# SEÇİMİ TEMİZLE — YENİ KURALIN GEREĞİ. Yukarıdaki başarısız denemeden sonra
	# hücre 1 SEÇİLİ kalıyor (çiçek-2). Komşuluk şartı varken bu zararsızdı:
	# aşağıda hücre 5'e dokunulunca uzak oldukları için birleşmiyordu. Şart
	# kalkınca hücre 1 ile hücre 5 eşleşir hâle geldi ve test kendi kurduğu
	# senaryo yerine artık seçimi birleştiriyordu. Senaryolar birbirinden
	# yalıtılmalı; oyunun kendi davranışı doğru.
	_m._select(-1)
	# aynı zincir birleşir: çiçek-2 + çiçek-2
	_m.spawn_at(5, 2, 1)
	_m.spawn_at(6, 2, 1)
	_m.tap_cell(5)
	_m.tap_cell(6)
	var same_ok: bool = _m.grid[5] == null and _m.grid[6] != null \
		and int(_m.grid[6]["tier"]) == 3 and int(_m.grid[6]["chain"]) == 1
	# 2) SAKSI: tap -> çiçek doğar + şarj düşer; zaman -> şarj artar
	var pi: int = _m._jen_bul("saksi")
	var pj: Dictionary = _m._jenler[pi] if pi >= 0 else {}
	var pz: int = int(_m._aktif[int(pj.get("yuva", 1)) % _m._aktif.size()])
	pj["sarj"] = 1
	var items0: int = _m._count_items()
	_m.tap_cell(int(pj.get("cell", -1)))
	var flower_cell := -1
	for i in _m.grid.size():
		if _m.grid[i] != null and not _m.grid[i].has("gen") and int(_m.grid[i]["chain"]) == pz and int(_m.grid[i]["tier"]) == 0:
			flower_cell = i
	var planter_ok: bool = pi >= 0 and _m._count_items() == items0 + 1 \
		and int(pj["sarj"]) == 0 and flower_cell >= 0
	pj["t"] = _m.PLANTER_REGEN + 0.1
	_m._physics_process(0.016)
	var regen_ok: bool = int(pj["sarj"]) == 1
	# 3) FIRIN: parasızken red; paralıyken coin düşer + zanaat doğar
	var ki: int = _m._jen_bul("firin")
	var kj: Dictionary = _m._jenler[ki] if ki >= 0 else {}
	var kz: int = int(_m._aktif[int(kj.get("yuva", 2)) % _m._aktif.size()])
	var kc: int = int(kj.get("cell", -1))
	_m.total_coins = 3
	var items1: int = _m._count_items()
	_m.tap_cell(kc)
	var kiln_refuse: bool = _m._count_items() == items1 and _m.total_coins == 3
	_m.total_coins = 20
	_m.tap_cell(kc)
	var craft_found := false
	for i in _m.grid.size():
		if _m.grid[i] != null and not _m.grid[i].has("gen") and int(_m.grid[i]["chain"]) == kz and int(_m.grid[i]["tier"]) == 0:
			craft_found = true
	var kiln_ok: bool = ki >= 0 and kiln_refuse \
		and _m.total_coins == 20 - _m.KILN_COST and craft_found
	# 4) ÇOKLU-KALEM: tier-4 kalemler (tahtada YOK); teki varken RED, ikisi varken öde.
	# Ödül formülü 12×2^kademe (eskiden (kademe+1)×15 idi — bkz. main.gd).
	_m.customers[0]["items"] = [{"chain": 0, "tier": 4}, {"chain": 1, "tier": 4}]
	_m.customers[0]["vip"] = false
	var free1: int = _free_cells()[0]
	_m.spawn_at(free1, 4, 0)
	var served0: int = _m.served
	var multi_refuse: bool = not _m.try_serve(0) and _m.served == served0
	var free2: int = _free_cells()[0]
	_m.spawn_at(free2, 4, 1)
	var coins0: int = _m.total_coins
	var kalem_4: int = 12 * (1 << 4)
	var multi_ok: bool = _m.try_serve(0) and _m.total_coins == coins0 + kalem_4 * 2
	# 5) VIP 2×: tek kalem zanaat-4 -> iki katı
	_m.customers[1]["items"] = [{"chain": 2, "tier": 4}]
	_m.customers[1]["vip"] = true
	var free3: int = _free_cells()[0]
	_m.spawn_at(free3, 4, 2)
	var coins1: int = _m.total_coins
	var vip_ok: bool = _m.try_serve(1) and _m.total_coins == coins1 + kalem_4 * 2
	var ok := cross_ok and same_ok and planter_ok and regen_ok and kiln_ok and multi_refuse and multi_ok and vip_ok
	print("[market] çapraz-red=%s aynı-zincir=%s saksı=%s saksı-dolum=%s fırın=%s çoklu-red=%s çoklu-öde=%s vip2x=%s -> %s" % [
		cross_ok, same_ok, planter_ok, regen_ok, kiln_ok, multi_refuse, multi_ok, vip_ok, "PASS" if ok else "FAIL"])
	quit(0 if ok else 1)
	return true

func _free_cells() -> Array:
	var out: Array = []
	for i in _m.grid.size():
		if _m.grid[i] == null:
			out.append(i)
	return out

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
