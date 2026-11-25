extends SceneTree
## AURORA MODLARI: 8 MOD YÜKLENİYOR MU, KURALLARI GERÇEKTEN İŞLİYOR MU?
## Çıkış 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## Aurora'ya üç mod eklendi (SERT · ZİNCİR · SAYILI HAMLE) ve üçü de var olan
## makineye birer KURAL takıyor — yeni sistem yazılmadı. Bu ucuz bir ekleme
## ama iki sessiz kusur riski taşıyor ve ikisi de sayaçta görünmez:
##
##   1. MOD ULAŞILAMAZ OLABİLİR. Seçim paneli 8 kartı çizse de panel
##      tasarım yüksekliğini aşarsa son kartlar ekran dışında kalır.
##      Bu depoda aynı kusur bibo-dash mağazasında yaşandı: 24 karakter
##      vardı, panel 6 kart çiziyordu, 18'i ULAŞILAMAZDI.
##   2. KURAL ETKİSİZ OLABİLİR. `no_undo` alanı veride durup hiçbir yerde
##      okunmazsa "SERT mod" yalnız bir isim olur. Bugün bibo-dash'te
##      `guc_sikligi` pasifi tam olarak böyle ölü doğmuştu — veride vardı,
##      testte "okunuyor" görünüyordu, oyunda hiçbir şey yapmıyordu.
##
## Bu yüzden burada her kural ÇALIŞTIRILARAK ölçülüyor, kaynakta dizge
## aranmıyor.

var _m: Node
var _f := 0
var _hatalar: Array[String] = []


func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 6:
		return false

	_a_sayi_ve_kimlik()
	_b_hepsi_yukleniyor()
	_c_panel_sigiyor()
	_d_kurallar_isliyor()
	_e_kayitlar_ayri()

	if _hatalar.is_empty():
		print("[mod] PASS · %d mod" % _m.MODES.size())
		quit(0)
	else:
		for h in _hatalar:
			print("FAIL: " + h)
		quit(1)
	return true


## ── A) SAYI VE KİMLİK ──────────────────────────────────────────────────────
func _a_sayi_ve_kimlik() -> void:
	var n: int = _m.MODES.size()
	if n < 8:
		_hatalar.append("%d mod var, hedef 8" % n)
	var kimlikler := {}
	for m in _m.MODES:
		var md: Dictionary = m
		var kid := String(md.get("id", ""))
		if kid == "":
			_hatalar.append("kimliksiz mod var")
		if kimlikler.has(kid):
			_hatalar.append("tekrarlayan mod kimliği: %s" % kid)
		kimlikler[kid] = true
		if not md.has("name") or not md.has("size") or not md.has("target"):
			_hatalar.append("%s: ad/boyut/hedef alanı eksik" % kid)


## ── B) HEPSİ YÜKLENİYOR MU ─────────────────────────────────────────────────
## Bir modun yüklenmesi tahtayı yeniden kuruyor. Kurulmayan mod, menüde
## görünen ama açılmayan bir şeydir.
func _b_hepsi_yukleniyor() -> void:
	for i in _m.MODES.size():
		_m._load_mode(i)
		var md: Dictionary = _m.MODES[i]
		if _m._size != int(md["size"]):
			_hatalar.append("%s: tahta boyu %d, beklenen %d"
				% [md["id"], _m._size, int(md["size"])])
		if _m._board == null:
			_hatalar.append("%s: tahta kurulmadı" % md["id"])
			continue
		if (_m._board.grid as Array).size() != int(md["size"]):
			_hatalar.append("%s: tahta ızgarası yanlış boyutta" % md["id"])


## ── C) SEÇİM PANELİ EKRANA SIĞIYOR MU ──────────────────────────────────────
## Panel yüksekliği mod sayısıyla büyüyor (`108 + n*128 + 92`). Tasarım
## yüksekliğini aşarsa son modlar ekran dışında kalır ve ULAŞILAMAZ olur —
## katalogda var, oyuncu için yok.
func _c_panel_sigiyor() -> void:
	var n: int = _m.MODES.size()
	var ph: float = 108.0 + float(n) * 128.0 + 92.0
	var tasarim: float = _m.DESIGN.y
	if ph > tasarim - 24.0:
		_hatalar.append("mod paneli %d px, tasarım %d px — son modlar ekran dışında kalır"
			% [int(ph), int(tasarim)])
	else:
		print("[mod] panel %d px / tasarım %d px — %d mod sığıyor"
			% [int(ph), int(tasarim), n])


## ── D) KURALLAR GERÇEKTEN İŞLİYOR MU ───────────────────────────────────────
## Her yeni mod, oyunun durumunda ÖLÇÜLEBİLİR bir şey değiştirmeli.
## Değiştirmiyorsa mod bir isimden ibarettir.
func _d_kurallar_isliyor() -> void:
	# SERT: geri alma kapalı olmalı ve düğme tahtayı DEĞİŞTİRMEMELİ.
	_m._load_mode(_m._mode_index_of("hard"))
	if not _m._no_undo:
		_hatalar.append("SERT modda `no_undo` açılmıyor")
	_m._board.grid[0][0] = 2
	_m._board.grid[0][1] = 2
	_m._board.move(_m._board.LEFT)          # geri alınabilir bir hamle
	var once := str(_m._board.grid)
	_m._on_undo()
	if str(_m._board.grid) != once:
		_hatalar.append("SERT modda geri alma ÇALIŞTI — kural etkisiz")

	# Karşı sınama: KLASİK'te geri alma çalışmalı. Yalnız "SERT'te çalışmıyor"
	# demek yeterli değil — hiç çalışmıyor olabilirdi ve test yine yeşil verirdi.
	_m._load_mode(_m._mode_index_of("classic"))
	if _m._no_undo:
		_hatalar.append("KLASİK modda `no_undo` açık kalmış")
	_m._board.grid[0][0] = 2
	_m._board.grid[0][1] = 2
	_m._board.move(_m._board.LEFT)
	var once2 := str(_m._board.grid)
	_m._on_undo()
	if str(_m._board.grid) == once2:
		_hatalar.append("KLASİK modda geri alma çalışmıyor — karşı sınama düştü")

	# ZİNCİR: hedefe ulaşınca hedef İKİYE KATLANMALI ve oyun sürmeli.
	_m._load_mode(_m._mode_index_of("chain"))
	if not _m._chain:
		_hatalar.append("ZİNCİR modda `chain` açılmıyor")
	var hedef_once: int = _m._target
	# Hedef taşını tahtaya koy ve bir hamle çözümlet.
	_m._board.grid[0][0] = hedef_once
	_m._board.grid[3][3] = 2
	_m._board.grid[3][2] = 2
	_m._hamle_sonrasi()
	if _m._target <= hedef_once:
		_hatalar.append("ZİNCİR modda hedef katlanmıyor (%d → %d)"
			% [hedef_once, _m._target])
	if _m._won_shown:
		_hatalar.append("ZİNCİR modda oyun kazanılmış sayılıyor — tırmanmalıydı")

	# SAYILI HAMLE: bütçe tanımlı ve azalıyor olmalı.
	_m._load_mode(_m._mode_index_of("moves"))
	if _m._moves_total <= 0:
		_hatalar.append("SAYILI HAMLE modunda bütçe tanımsız")
	var kalan_once: int = _m._moves_left
	_m._board.grid[3][3] = 2
	_m._board.grid[3][2] = 2
	_m._hamle_sonrasi()
	if _m._moves_left >= kalan_once:
		_hatalar.append("SAYILI HAMLE modunda bütçe azalmıyor (%d → %d)"
			% [kalan_once, _m._moves_left])


## ── E) MODLAR BİRBİRİNİN KAYDINI EZMİYOR ───────────────────────────────────
## Kayıt anahtarları mod kimliğiyle ayrılıyor (`_k()`). Ayrılmasaydı bir
## modda oynamak diğerinin tahtasını ve rekorunu bozardı.
func _e_kayitlar_ayri() -> void:
	var gorulen := {}
	for i in _m.MODES.size():
		_m._load_mode(i)
		var anahtar: String = _m._k("grid")
		if gorulen.has(anahtar):
			_hatalar.append("iki mod aynı kayıt anahtarını kullanıyor: %s" % anahtar)
		gorulen[anahtar] = true
