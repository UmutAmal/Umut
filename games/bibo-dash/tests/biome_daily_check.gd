extends SceneTree
## Biyom 6'lı yolculuk: yağmurda _rain açık + sis yoğun; festivalde konfeti açık.
## Günlük mod: seed tarihten, daily_top listesi yazılır. Exit 0 = PASS.

var _f := 0
var _m: Node
var _rain_ok := false
var _fest_ok := false
var _fog_ok := false
var _daily_ok := false

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 5:
		root.get_node("/root/SaveBus").set_value("daily_next", true)
		_m.begin_run()
		return false
	if _f == 10:
		# YAĞMUR biyomu (1350-1800m)
		_m.player.distance = 1400.0
		_m._tick_biome()
		_rain_ok = _m._rain.emitting and not _m._confetti.emitting and _m._biome_idx == 3
		_fog_ok = _m._env.fog_density > 0.017
		return false
	if _f == 15:
		# FESTİVAL biyomu (2250m+)
		_m.player.distance = 2400.0
		_m._tick_biome()
		_fest_ok = _m._confetti.emitting and not _m._rain.emitting and _m._biome_idx == 5
		# günlük modda düş -> tablo yazılmalı
		_m.daily_mode = _m.daily_mode   # (begin_run daily_next'i tüketti)
		_m._on_downed()
		return false
	if _f == 20:
		var day: String = Time.get_date_string_from_system()
		var top: Array = root.get_node("/root/SaveBus").get_value("daily_top_" + day, [])
		_daily_ok = _m.daily_mode and top.size() == 1 and int(top[0]) == _m.score()
		var ok := _rain_ok and _fog_ok and _fest_ok and _daily_ok
		print("[biome] yağmur=%s sis=%s festival=%s günlük=%s -> %s" % [
			_rain_ok, _fog_ok, _fest_ok, _daily_ok, "PASS" if ok else "FAIL"])
		quit(0 if ok else 1)
		return true
	return false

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
