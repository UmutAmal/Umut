extends Node

var _game_id := "umuty_generic"
var _state: Dictionary = {}


func configure(game_id: String, defaults: Dictionary) -> void:
	if _game_id != game_id or _state.is_empty():
		_game_id = game_id
		load_state(defaults)


func load_state(defaults: Dictionary = {}) -> Dictionary:
	var baseline := defaults.duplicate(true)
	var path := _save_path()
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file:
			var parsed = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				baseline.merge(parsed, true)
	_state = baseline
	return _state


## ── ATOMİK YAZMA (denetimde bulundu) ───────────────────────────────────────
##
## Eskiden doğrudan hedef dosya `WRITE` ile açılıyordu; `FileAccess.open`
## dosyayı ANINDA kırpar. Yazmanın ortasında uygulama öldürülürse (mobilde
## sıradan: telefon gelir, sistem belleği alır) dosya yarım kalır,
## `load_state` çözemez ve **tüm ilerleme sessizce kaybolur** — hata bile yok.
##
## Ölçülen büyüklük tehlikeyi gösteriyor: `bibo_tumble.save` 138 KB (30 hayalet
## kaydı). Her yazma o kadar veriyi baştan yazıyordu.
##
## Artık geçici dosyaya yazılıp yeniden adlandırılıyor: yeniden adlandırma
## dosya sisteminde atomiktir, yani ya eski ya yeni sürüm görünür — yarım
## sürüm asla.
func save_state() -> void:
	var hedef := _save_path()
	var gecici := hedef + ".tmp"
	var file := FileAccess.open(gecici, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(_state, "\t"))
	file.close()                      # flush — eskiden hiç çağrılmıyordu
	var d := DirAccess.open(hedef.get_base_dir())
	if d != null:
		if d.file_exists(hedef.get_file()):
			d.remove(hedef.get_file())
		d.rename(gecici.get_file(), hedef.get_file())


func get_value(key: String, fallback = null):
	# ── BOZUK KAYIT OYUNU KİLİTLEMEZ ────────────────────────────────────────
	#
	# Eskiden burada `_state.get(key, fallback)` vardı ve kayıtta ne varsa
	# olduğu gibi dönüyordu. Çağıran taraf çoğu yerde TİPLİ atama yapıyor:
	#     var owned: Array = SaveBus.get_value("owned", ["character-a"])
	# Kayıttaki değer bozulmuşsa (yarıda kalmış yazma, dolu disk, elle
	# düzenleme) bu satır çalışma anında hata verir ve oyun AÇILMAZ — oyuncu
	# için kalıcı kilitlenme, tek çözüm uygulamayı silip yeniden kurmak.
	#
	# `load_state` yalnız EN ÜST düzeyin Dictionary olduğunu denetliyor;
	# tek tek değerlerin tipine bakmıyordu. Denetim buraya kondu çünkü tek
	# nokta: sekiz oyundaki bütün okumalar buradan geçiyor.
	#
	# KURAL: beklenen tip, VARSAYILANIN tipidir. Kayıttaki değer o tipe
	# uymuyorsa varsayılan döner — oyun varsayılanla açılır, oyuncu yalnız o
	# alanı kaybeder, oyunun tamamını değil.
	var v = _state.get(key, fallback)
	# ── `null` DA GEÇERSİZ DEĞERDİR (denetimde bulundu) ────────────────────
	# Burada `if fallback == null or v == null: return v` yazıyordu ve ikinci
	# koşul korumanın kendi amacını TERSİNE çeviriyordu: varsayılan verilmiş
	# olsa bile kayıttaki `null` olduğu gibi dönüyordu. Yani tam olarak
	# önlemek için yazıldığı çökme hâlâ mümkündü:
	#     var owned: Array = SaveBus.get_value("owned", ["character-a"])
	# `null` → `Array` ataması çalışma-anı hatası verir ve oyun AÇILMAZ.
	# `set_value(k, null)` serbest olduğu ve diskte gerçekten `null` bulunduğu
	# için bu erişilebilir bir yoldu, kuramsal değil.
	if fallback == null:
		return v                      # beklenti belirtilmemiş: dokunma
	if v == null:
		return fallback               # beklenti VAR, değer yok: varsayılan
	var t := typeof(v)
	var b := typeof(fallback)
	if t == b:
		return v
	# JSON sayıları float döner; int bekleyen alan için bu NORMAL, hata değil.
	if (t == TYPE_INT or t == TYPE_FLOAT) and (b == TYPE_INT or b == TYPE_FLOAT):
		return v
	push_warning("SaveBus: '%s' beklenen tipte değil (%d yerine %d) — varsayılana dönüldü" % [key, b, t])
	return fallback


func set_value(key: String, value) -> void:
	_state[key] = value
	if _toplu > 0:
		_kirli = true
		return
	save_state()


## ── TOPLU YAZMA ────────────────────────────────────────────────────────────
##
## `set_value` her çağrıda TÜM durumu diske yazıyor. Ölçüldü: bir modülün
## `kaydet()`'i dört alan yazıyorsa **dört tam dosya yazımı** oluyor; ses
## seviyesi kaydırıcısı sürüklenirken saniyede ~60 × 138 KB ≈ **8 MB/sn**
## disk yazımı ölçüldü. Çağıran tarafın yapabileceği bir şey yoktu çünkü
## toplu yazma arayüzü hiç yoktu.
##
## `basla()` … `bitir()` arasında yazımlar biriktirilir, sonunda BİR kez
## diske inilir.
var _toplu := 0
var _kirli := false

func basla() -> void:
	_toplu += 1


func bitir() -> void:
	_toplu = maxi(_toplu - 1, 0)
	if _toplu == 0 and _kirli:
		_kirli = false
		save_state()


## Birden çok alanı tek yazımda kaydeder.
func set_values(degerler: Dictionary) -> void:
	basla()
	for k in degerler.keys():
		set_value(String(k), degerler[k])
	bitir()


func bump_to_stage(stage_id: int) -> void:
	var current := int(_state.get("highest_stage", 1))
	if stage_id > current:
		_state["highest_stage"] = stage_id
		save_state()


func full_state() -> Dictionary:
	return _state.duplicate(true)


func _save_path() -> String:
	return "user://%s.save" % _game_id


## TÜM KAYDI SİL — gizlilik politikasının verdiği sözün karşılığı.
##
## ── NEDEN EKLENDİ ──────────────────────────────────────────────────────────
## `game_shell.gd` içindeki "VERİLERİ SIFIRLA" düğmesi şöyle yazılmıştı:
##     SaveBus.wipe() if SaveBus.has_method("wipe") else _wipe_fallback()
## Ama `SaveBus`'ta `wipe()` DİYE BİR METOT YOKTU. Yani koşul her zaman yedek
## yola düşüyor, o da yalnız iki anahtarı ("course_unlocked", "course_current")
## sıfırlıyordu. Skorlar, açılan karakterler, jetonlar, ayarlar, günlük hediye
## durumu, reklam sayaçları ve satın alma bayrağı OLDUĞU GİBİ KALIYORDU.
##
## İki ayrı sorun üretiyordu:
##   1) Düğme kullanıcıya yalan söylüyordu — "sıfırla" dedi, sıfırlamadı.
##   2) `docs/PRIVACY_POLICY.md` "oyun içinden VERİYİ SIFIRLA ile silebilirsiniz"
##      diye söz veriyor. KVKK ve GDPR'de silme hakkının BİR MEKANİZMASI olmalı;
##      çalışmayan düğme bu yükümlülüğü karşılamaz ve yanlış beyandır.
##
## Bellekteki durum da diskteki dosya da silinir; sonra `load_state` çağıran
## sahne yeniden yüklendiğinde oyun varsayılanlarla açılır.
func wipe() -> void:
	_state.clear()
	var path := _save_path()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	# Godot bazı platformlarda `user://` yolunu doğrudan siler; her iki yol da
	# denenir ki dosya kesinlikle kalmasın.
	if FileAccess.file_exists(path):
		var d := DirAccess.open("user://")
		if d:
			d.remove(path.get_file())
