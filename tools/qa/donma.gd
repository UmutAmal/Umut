extends SceneTree
## DONMA DEDEKTÖRÜ — oyun ilerliyor mu, yoksa durmuş mu?
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — "ÇALIŞIYOR" İLE "İLERLİYOR" AYNI ŞEY DEĞİL
## ═══════════════════════════════════════════════════════════════════════════
##
## Derleme temiz, testler yeşil, oyun açılıyor — ve yine de ekranda hiçbir şey
## olmuyor olabilir. Bu oturumda üç ayrı biçimi ölçüldü:
##
##   · night-hunt dalga 2'de KİLİTLENİYORDU: yükseliş kartı `get_tree().paused`
##     yapıyor, kart seçilmeyince beş düşman 702 px'te donuyor, canlar
##     değişmiyor, sayaçlar duruyor. Hiçbir test bunu görmüyordu.
##   · bibo-bash kabuk menüsüyle açılıyor ve ağaç duraklı başlıyor; menüyü
##     geçmeyen her ölçüm DURMUŞ bir oyunu ölçüyordu.
##   · okey-classic oyuncunun sırasında girdi bekliyor ve hiç tur ilerlemiyor.
##
## Üçü de "çöküş" değil, SESSİZ DURUŞ. Bu dedektör onu yakalar.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEYE BAKAR — DÖRT BAĞIMSIZ İŞARET
## ═══════════════════════════════════════════════════════════════════════════
##
## 1. AĞAÇ DURAKLI MI — `get_tree().paused` ölçüm penceresi boyunca sürekli
##    true ise oyun durmuştur. (Menü duraklatması normaldir; `qa_play` ile
##    geçilir. Geçtikten SONRA duraklı kalması kusurdur.)
## 2. FİZİK İLERLİYOR MU — `Engine.get_physics_frames()` artmıyorsa motor
##    duruyor demektir.
## 3. SAHNE DEĞİŞİYOR MU — düğüm sayısı ve nesne sayısı tamamen sabit kalıyorsa
##    (hiç doğum, hiç ölüm, hiç tween) oyun muhtemelen bir şey beklemektedir.
##    TEK BAŞINA kusur sayılmaz: sıra tabanlı oyunlar girdi bekler. Raporlanır.
## 4. ÇİZİM SÜRÜYOR MU — çizim çağrısı sıfıra düşerse ekran boşalmıştır.
##
## Çıktı makine okunur; karar `donma.py`de verilir.

const PENCERE := 900        # kare — ~15 sn @60fps
const ORNEK := 150          # kaç karede bir örnek

var _f := 0
var _basladi := false
var _duraklı_ornek := 0
var _ornek_sayisi := 0
var _fizik_ilk := -1
var _son_dugum := -1
var _dugum_sabit := 0
var _cizim_sifir := 0


func _initialize() -> void:
	seed(20261002)
	var yol := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	if yol == "" or not ResourceLoader.exists(yol):
		print("[DONMA] GECERSIZ: ana sahne yok")
		quit(2)
		return
	root.add_child((load(yol) as PackedScene).instantiate())


## ── MENÜ DOĞRULAMASI — DURAKLAMA DENETİMİ ALTI OYUNDA KORUMUYOR ──────────
##
## Bu araç `qa_play()` çağırıyor ama sonucu doğrulamıyordu. Tek koruma
## `get_tree().paused` denetimiydi ve o YALNIZ menüde ağacı durduran
## oyunlarda çalışır. Ölçüldü (2026-10-11): sekiz oyunun yalnız İKİSİ
## (bibo-bash, bibo-market) `pause_on_menu: true`. Kalan altısında menüde
## kalmak duraklama denetiminden GEÇER ve araç menüyü ölçer.
##
## `GameShell.qa_play()` `hide_menu()` çağırdığı için menünün görünürlüğü
## doğrudan ve oyundan bağımsız sinyaldir. Kusurun gerçek bir araçta
## yaşandığı ölçüldü: `ortusme.gd` 8 oyunun 6'sında menüyü ölçüyordu
## (bkz. KALAN_ISLER 0z-oo).
var _kabuk: Node = null


func _menude_mi() -> bool:
	if _kabuk == null or not is_instance_valid(_kabuk):
		return false
	var mn = _kabuk.get("_menu")
	if mn is Control:
		return (mn as Control).is_visible_in_tree()
	return false


func _process(_d: float) -> bool:
	_f += 1
	# Menü/afiş geçilir: oyunun KENDİ çıkış kapıları kullanılır, zorlama yok.
	if _f == 10:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				_kabuk = n
				# QA_NO_PLAY: nöbetçinin karşı sınaması.
				if OS.get_environment("QA_NO_PLAY") == "":
					n.call("qa_play")
				_basladi = true
				break
	if _f == 14:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_dismiss"):
				n.call("qa_dismiss")
	if _f < 30:
		return false
	if _fizik_ilk < 0:
		_fizik_ilk = Engine.get_physics_frames()

	if _f % ORNEK == 0:
		_ornek_sayisi += 1
		if root.get_tree().paused:
			_duraklı_ornek += 1
		var dugum := root.get_tree().get_node_count()
		if dugum == _son_dugum:
			_dugum_sabit += 1
		_son_dugum = dugum
		if int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)) < 2:
			_cizim_sifir += 1

	if _f < PENCERE:
		return false

	# MENÜDE Mİ? "Oyun ilerliyor" hükmü menüde de verilebilir: menü ağacı
	# durdurmuyorsa fizik işler, düğüm sayısı oynar ve araç PASS der — ama
	# ölçtüğü oynanış değildir. Duraklama denetimi yalnız iki oyunda korur
	# (`pause_on_menu: true`); kalan altısında bu doğrulama şart.
	if _menude_mi():
		print("[DONMA] GECERSIZ: menude kalindi — oynanis baslamadi")
		quit(1)
		return true
	var fizik_fark := Engine.get_physics_frames() - _fizik_ilk
	print("[DONMA] kabuk=%s duraklı=%d/%d fizik_ilerleme=%d dugum_sabit=%d/%d cizim_sifir=%d/%d dugum=%d"
		% [str(_basladi), _duraklı_ornek, _ornek_sayisi, fizik_fark,
		   _dugum_sabit, _ornek_sayisi, _cizim_sifir, _ornek_sayisi, _son_dugum])
	quit(0)
	return true
