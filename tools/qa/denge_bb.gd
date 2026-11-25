extends SceneTree
## BIBO-BASH EĞLENCE KAPISI — HEDEF SEÇİMİ BİR KARAR MI?
##
## ═══════════════════════════════════════════════════════════════════════════
## SINANAN HİPOTEZ — ÇARPAN, TABAN DEĞERİ EZİYOR OLABİLİR
## ═══════════════════════════════════════════════════════════════════════════
##
## `hype_system.award()` şunu yapıyor: `combo += 1` ve `score += base * combo`.
## Kombo penceresi 2 sn; vurmayı kesersen zincir sıfırlanır.
##
## Veride hedefler ayrışmış: NPC arketipleri 15–50 hype, kırılabilirler 50
## civarı. Ama çarpan zincirle büyüdüğü için 15 puanlık bir hedef kombo 10'da
## **150**, 50 puanlık bir hedef kombo 1'de **50** ediyor. Yani "en yakını vur"
## baskın olabilir ve hedef değeri ayrımı DEKOR olabilir.
##
## Üç politika, aynı sürede, aynı arena:
##   yakin   : her zaman en yakın hedef — zincir hiç kopmasın
##   degerli : her zaman en yüksek puanlı hedef — mesafeye bakma
##   kombo   : zincir yaşıyorsa en yakını, zincir ÖLÜYSE en değerlisi
##             (yol masrafını yalnız kaybedecek çarpan yokken öde)
##
## Üçü de aynı pilot gövdesini kullanır (joystick'i hedefe çevir, menzile
## girince yumruk at); değişen tek şey HANGİ hedefin seçildiğidir.

const SURE := 60.0          # sabit pencere — politikalar aynı süreyi alır
const MENZIL := 2.6         # punch_range 3.0; biraz içeride dur
## ── POLİTİKALAR MAKUL OLMAK ZORUNDA ────────────────────────────────────────
##
## İlk sürümde `degerli` hedefi TÜM arenadan seçiyordu. Arenada 2273 kırılabilir
## ve 329 NPC var; "en değerli"si neredeyse her zaman haritanın öbür ucunda
## oluyor ve bot 60 saniye boyunca yürüyüp **sıfır vuruş** yapıyordu. Ölçülen
## şey oyunun kararı değil, benim tanımladığım saçma politikaydı.
##
## Bir politika, bir insanın gerçekten oynayabileceği şey olmalı. Değer arayışı
## YAKIN ÇEVREDE yapılır; kimse tek bir varil için haritayı geçmez.
const ARAMA_YARICAP := 14.0

var _m: Node
var _pol := ""
var _t := 0.0
var _vurus := 0
var _basladi := false
var _kabuk: Node = null
var _menu_deneme := 0


## Menü görünür mü? `GameShell._menu` bir `Control`; `qa_play()` onu gizler.
func _menude_mi() -> bool:
	if _kabuk == null or not is_instance_valid(_kabuk):
		return false
	var m = _kabuk.get("_menu")
	if m is Control:
		return (m as Control).is_visible_in_tree()
	return false


func _initialize() -> void:
	_pol = OS.get_environment("BB_POL")
	var d := DirAccess.open("user://")
	if d != null:
		for f in d.get_files():
			if f.ends_with(".save"):
				d.remove(f)
	seed(424242)
	_m = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(_m)


func _hedefler() -> Array:
	return get_nodes_in_group("breakable") + get_nodes_in_group("npc")


func _deger(n: Node) -> float:
	var v = n.get("hype_value")
	return float(v) if v != null else 1.0


## Politikaya göre hedef. Tek farklılaşan yer burası.
func _sec(p: Node3D, hype: Node) -> Node3D:
	var aday := _hedefler()
	var en: Node3D = null
	var en_iyi := -INF
	var kombo: int = int(hype.get("combo")) if hype != null else 0
	for t in aday:
		if not (t is Node3D) or not is_instance_valid(t):
			continue
		var n := t as Node3D
		var d: float = n.global_position.distance_to(p.global_position)
		if d < 0.05:
			continue
		var puan := 0.0
		match _pol:
			"yakin":
				puan = -d
			"degerli":
				# YAKIN ÇEVREDEKİ en değerli — yarıçap dışı aday sayılmaz.
				if d > ARAMA_YARICAP:
					continue
				puan = _deger(n)
			"kombo":
				# Zincir yaşıyorsa çarpanı koru (en yakın); ölüyse yol masrafı
				# bedava sayılır, yakın çevrenin en değerlisine git.
				if kombo > 0:
					puan = -d
				else:
					if d > ARAMA_YARICAP:
						continue
					puan = _deger(n)
			"hava":
				# ── KONTROL POLİTİKASI — SIFIR HİPOTEZİ ───────────────────
				# Hiç yaklaşma, hiç hedefe vurma: yerinde dur ve havayı dövmeye
				# devam et. Sağlıklı bir puanlama sisteminde bu ~0 puan almalı.
				# Yüksek puan alıyorsa, skor oynamayı değil DÜĞMEYE BASMAYI
				# ölçüyor demektir.
				continue
			_:
				puan = -d
		if puan > en_iyi:
			en_iyi = puan
			en = n
	return en


func _physics_process(delta: float) -> bool:
	if _m == null:
		return false
	# ── KABUK MENÜSÜ AĞACI DURAKLATIYOR ────────────────────────────────────
	#
	# ÖLÇÜLDÜ: sonda 30 saniye koştu ve oyuncu HİÇ kıpırdamadı — konum sabit,
	# `is_on_floor()` false, `_punch_lock` 0,28'de DONMUŞ. Donmuş sayaç,
	# oyuncunun `_physics_process`inin hiç koşmadığının imzasıdır. Sebep
	# `game_shell.gd:288`: `pause_on_menu` bibo-bash'te açık, oyun kabuk
	# menüsüyle açılıyor ve ağaç duraklı başlıyor.
	#
	# Bu night-hunt'taki yükseliş kartının aynısı: menüyü geçmeyen her uzun
	# ölçüm DURMUŞ bir oyunu ölçer ve bunu söylemez. `qa_play()` kabuğun
	# kendi çıkış kapısı.
	#
	# ÇAĞIRMAK YETMEZ, SONUCU DOĞRULANIR (2026-10-10, desen taraması).
	# `figureground.gd`'de ölçüldü: `qa_play()` bir kez çağrılıp
	# doğrulanmadığında koşuların bir kısmı menüde kalıyor ve araç bunu
	# söylemiyor. Burada bedeli daha ağır olurdu — menüde geçen saniyeler
	# "oyuncu hiçbir şey yapmadı" diye DENGE verisine karışırdı.
	# `GameShell` menüyü gizlediği için görünürlüğü doğrudan sinyal.
	if not _basladi:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				_kabuk = n
				if OS.get_environment("QA_NO_PLAY") == "":
					n.call("qa_play")
				break
		if _menude_mi():
			_menu_deneme += 1
			if _menu_deneme > 180:
				print("[DENGE] HATA: menude kalindi — oynanis baslamadi")
				quit(1)
				return true
			return false
		_basladi = true
		return false
	var p := get_first_node_in_group("player") as Node3D
	var joy := get_first_node_in_group("joystick")
	var hype := get_first_node_in_group("hype")
	if p == null or joy == null:
		return false
	_t += delta
	if _t >= SURE:
		_yaz(hype)
		return true

	# Kontrol politikası hedefe gitmez; yerinde durup havayı döver.
	if _pol == "hava":
		joy.set("value", Vector2.ZERO)
		if p.has_method("punch") and float(p.get("_punch_lock")) <= 0.0:
			p.call("punch")
			_vurus += 1
		return false
	var hedef := _sec(p, hype)
	if hedef == null:
		joy.set("value", Vector2.ZERO)
		return false
	var fark: Vector3 = hedef.global_position - p.global_position
	fark.y = 0.0
	if fark.length() <= MENZIL:
		joy.set("value", Vector2.ZERO)
		# ── YUMRUĞU SPAM ETME — İNSAN DOKUNUR, BASILI TUTMAZ ───────────────
		#
		# İlk sürüm her fizik karesinde `punch()` çağırıyordu: 60 saniyede
		# 3600 çağrı, **skor 0, tek bir kırık bile yok**. Sebep: `punch()`
		# her çağrıda `_hazirlik = PUNCH_HAZIRLIK` kuruyor ve asıl vuruş
		# (`_vurusu_indir`) o geri sayım DOLUNCA iniyor. Her kare yeniden
		# kurunca geri sayım hiç dolmuyor — bot havayı dövüyor ve bunu
		# "oyun zor" diye okumak kolay olurdu.
		#
		# Botun insan gibi davranması ölçümün ön koşulu: `_punch_lock`
		# bitmeden yeni yumruk yok.
		if p.has_method("punch") and float(p.get("_punch_lock")) <= 0.0:
			p.call("punch")
			_vurus += 1
	else:
		# joystick x → dünya x, y → dünya z (kamera dönüşümü YOK, ölçüldü)
		var yon := Vector2(fark.x, fark.z).normalized()
		joy.set("value", yon)
	return false


func _yaz(hype: Node) -> void:
	var gorev := get_first_node_in_group("mission")
	print("[DENGE_BB] pol=%s skor=%d tepe_kombo=%d kirik=%d bop=%d vurus=%d ilerleme=%d/%d"
		% [_pol,
		   int(hype.get("score")) if hype else -1,
		   int(hype.get("peak_combo")) if hype else -1,
		   int(hype.get("breaks")) if hype else -1,
		   int(hype.get("bops")) if hype else -1,
		   _vurus,
		   int(gorev.get("progress")) if gorev else -1,
		   int(gorev.get("target")) if gorev else -1])
	quit()
