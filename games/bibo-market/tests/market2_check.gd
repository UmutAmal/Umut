extends SceneTree
## Dalga-2: hikâye bölümleri + tek-gösterim SAYACI (maske değil); resto 12 kademe (gün 30);
## PAZAR günü ödeme 1.5x. Exit 0 = PASS.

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
	# HİKÂYE: bölümler var; boot ilk bölümü gösterdi (sayaç 1) ve panel açık
	# ── HİKÂYE ARTIK VERİDEN VE SAYAÇLI (2026-08-20) ────────────────────────
	# Eskiden 20 bölüm koddaydı ve ilerleme BİT MASKESİYLE tutuluyordu.
	# Hedef 160 bölüm; `1 << 159` 64 biti taşırır ve maske sessizce bozulur.
	# Maske sayaçla değişti. Test de sayacı denetliyor.
	# Sabit 20 yerine ALT SINIR: bölüm yazıldıkça test kendiliğinden geçerli
	# kalır, ama bölümler kaybolursa yakalar.
	var story_n_ok: bool = _m.STORY.size() >= 20
	root.get_tree().paused = false
	_m.maybe_show_story()   # kabuk akışında OYNA tetikler
	var ilerleme_1: int = int(root.get_node("/root/SaveBus").get_value("hikaye_ilerleme", 0))
	var story_boot_ok: bool = ilerleme_1 >= 1 and _m._story_layer != null
	# aynı bölüm ikinci kez GÖSTERİLMEZ
	_m._story_layer.queue_free()
	_m._story_layer = null
	_m.maybe_show_story()
	var story_once_ok: bool = _m._story_layer == null
	# gün 14'e atla -> next_day bölüm 15'i (indeks 14) açar
	_m.day = 14
	_m.next_day()
	var ilerleme_2: int = int(root.get_node("/root/SaveBus").get_value("hikaye_ilerleme", 0))
	var story_next_ok: bool = _m._story_layer != null and ilerleme_2 > ilerleme_1
	if _m._story_layer:
		_m._story_layer.queue_free()
		_m._story_layer = null
	# RESTO: gün 30 -> 12 kademe, dekor sayısı artar
	_m.day = 9
	_m._apply_restoration(false)
	var c9: int = _m._resto_root.get_child_count()
	_m.day = 30
	_m._apply_restoration(false)
	var resto_ok: bool = _m._resto_level() == 12 and _m._resto_root.get_child_count() > c9
	# PAZAR: day=14 (14%7==0) etkinlik günü; ödeme 1.5× (tam sayıya kırpılır).
	# Ödül formülü 12×2^kademe (eskiden (kademe+1)×15) — sabit sayı yerine
	# formül yazılıyor ki denge değişince test kendiliğinden doğru kalsın.
	_m.day = 14
	var ev_ok: bool = _m._is_event_day()
	_m.day_done = false
	_m.customers[0]["items"] = [{"chain": 0, "tier": 4}]
	_m.customers[0]["vip"] = false
	var target := -1
	for i in _m.grid.size():
		if _m.grid[i] == null:
			target = i
			break
	_m.spawn_at(target, 4, 0)
	var coins0: int = _m.total_coins
	var taban_4: int = 12 * (1 << 4)
	var pay_ok: bool = _m.try_serve(0) \
		and _m.total_coins == coins0 + int(float(taban_4) * 1.5)
	# normal gün 1.5× YOK: day=15, tier-4 → taban ödül
	_m.day = 15
	_m.customers[1]["items"] = [{"chain": 1, "tier": 4}]
	_m.customers[1]["vip"] = false
	for i in _m.grid.size():
		if _m.grid[i] == null:
			target = i
			break
	_m.spawn_at(target, 4, 1)
	var coins1: int = _m.total_coins
	var normal_ok: bool = _m.try_serve(1) and _m.total_coins == coins1 + taban_4
	var ok := story_n_ok and story_boot_ok and story_once_ok and story_next_ok and resto_ok and ev_ok and pay_ok and normal_ok
	print("[market2] bölüm20=%s boot-göster=%s tek-göster=%s gün-göster=%s resto12=%s pazar=%s pazar-öde=%s normal-öde=%s -> %s" % [
		story_n_ok, story_boot_ok, story_once_ok, story_next_ok, resto_ok, ev_ok, pay_ok, normal_ok, "PASS" if ok else "FAIL"])
	quit(0 if ok else 1)
	return true

## TESTİ İDEMPOTENT YAP — kaydı sıfırla.
## NEDEN: bu test "ilk kez" davranışını doğruluyor (hikâye bölümü açılır / günlük tablo
## bir satır olur / seçili parkur varsayılan). Kayıt kalıcı olduğu için İKİNCİ koşuda
## varsayım bozuluyordu ve test ÇÖKÜYORDU — yani taze kurulumda yeşil, oynanmış cihazda
## kırmızı: en kötü türden sahte güven. (Ölçüldü: tools/qa/run_tests.py --twice)
## Oyun DOĞRU çalışıyordu; yanlış olan testin varsayımıydı.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
