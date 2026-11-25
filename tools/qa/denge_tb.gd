extends SceneTree
## BIBO-TUMBLE EĞLENCE KAPISI — CESARET TAHSİSİ BİR KARAR MI?
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — `bravado_test.gd` takası KURUYOR, ÖLÇMÜYOR
## ═══════════════════════════════════════════════════════════════════════════
##
## O test takasın YAPISAL olarak gerçek olduğunu kanıtlıyor: takla cesaret
## harcıyor, cesaret kurtarışı besliyor, yani gösteri güvenlikten çalıyor.
## Gerekli ve iyi bir test. Ama "takas var" ile "takas ÖNEMLİ" ayrı şeyler:
## night-hunt'ta uzuv çarpanları da vardı, ayrışmıştı ve ölçünce karar
## SAHTE çıktı (kafa her durumda doğru cevaptı).
##
## Bu araç sonuç DAĞILIMINA bakar. `flip_pressed()` bağlama duyarlı: düşüyorsan
## kurtarır, yerdeysen takla atar — aynı jest, aynı kaynak, iki kullanım.
## Oyuncunun asıl kararı budur: cesareti şimdi gösteriye mi harcayayım,
## düşersem diye saklayayım mı?
##
##   gosteris : fırsat buldukça takla — kaynak biterse kurtarış yok
##   koruma   : asla takla atma, cesaret yalnız kurtarışa
##   karma    : yalnız cesaret DOLUYKEN takla (fazlasını harca, yedeği koru)
##
## Üçü aynı pilot beyniyle koşar (kenarda zıpla); değişen TEK şey cesaretin
## nereye gittiği. Sıralama her parkurda aynıysa karar yoktur.
##
## ÖLÇÜM ZEMİNİ `course_bot.gd`den DEVRALINDI ve sebebi onun başlığında yazıyor:
## `time_scale=3` + `max_physics_steps_per_frame=128` + kararı `_physics_process`
## içinde vermek. Karar `_process`te verilirse bot yük altında saniyelerce kör
## kalır ve ölçüm makine yüküne göre değişir.

## HANGİ PARKURLAR — İLK 12 FAZLA KOLAYDI, ÖLÇÜM BİLGİ TAŞIMIYORDU.
## İlk koşuda `koruma` politikası 12/12 bitirdi ve **0 düşüş** aldı: kurtarış
## hiç tetiklenmedi, yani cesaret kaynağı hiç sınanmadı. Kaynağın sınanmadığı
## yerde tahsis kararı da ölçülemez. Katalogda ileri parkurlar seçiliyor.
const PARKUR_BAS := 120
const PARKUR_ADIM := 16
const PARKUR_SAYI := 12
## ── PİLOTUN İNSAN HATASI — KUSURSUZ BOT YANLIŞ ŞEYİ ÖLÇER ──────────────────
##
## İlk iki koşuda `koruma` politikası 12/12 bitirdi ve **0 düşüş** aldı: pilot
## platform geometrisini DOĞRUDAN okuduğu için insandan iyi zıplıyor. Düşüş
## olmayınca kurtarış hiç tetiklenmiyor ve "gösteriye mi harcayayım, kurtarışa
## mı saklayayım" sorusunun iki tarafından biri yok hükmünde kalıyor.
## (night-hunt'ta kusursuz nişanın yarattığı sorunun aynısı: bot politikanın
## TAVANINI ölçer, insanın ulaşacağını değil.)
##
## Model: zıplama fırsatı doğduğunda pilot HEMEN basmaz, 0–TEPKI_GECIKME fizik
## adımı arası rastgele gecikir. Geç zıplama kenarı kaçırır ve düşüş üretir —
## insanın gerçekten yaptığı hata da budur. Gecikme aynı tohumla üretildiği
## için üç politika da AYNI hata dizisini yaşar; değişen tek şey cesaretin
## nereye gittiğidir.
const TEPKI_GECIKME := 9
const SURE_TAVAN := 150.0
const DUSUS_TAVAN := 12

var _m: Node
var _pol := ""
var _li := 0
var _course := -1
var _t := 0.0
var _sonuc: Array = []
var _takla := 0
var _kurtaris := 0
var _bekle := -1
var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_pol = OS.get_environment("TB_POL")
	var d := DirAccess.open("user://")
	if d != null:
		for f in d.get_files():
			if f.ends_with(".save"):
				d.remove(f)
	Engine.time_scale = 3.0
	Engine.max_physics_steps_per_frame = 128
	seed(778899)
	_rng.seed = 778899      # hata dizisi politikadan BAĞIMSIZ olmalı
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _start(i: int) -> void:
	var bus: Node = root.get_node("/root/SaveBus")
	bus.set_value("course_unlocked", 9)
	_m._load_course(i)
	_m.state = "run"
	_m.player.running = true
	_course = i
	_t = 0.0


func _ground_at(x: float) -> bool:
	for row in _m.plats:
		if x >= float(row[0]) and x <= float(row[0]) + float(row[2]):
			return true
	return false


func _on_pad(x: float) -> bool:
	for row in _m.plats:
		if row.size() == 4 and typeof(row[3]) == TYPE_STRING and String(row[3]) == "b":
			if x >= float(row[0]) and x <= float(row[0]) + float(row[2]):
				return true
	return false


## Cesaret politikası — TEK farklılaşan yer.
func _cesaret(p: Node) -> void:
	var brv: int = int(p.get("bravado"))
	var kurtar: bool = bool(p.call("_kurtaris_penceresi"))
	if brv <= 0:
		return
	match _pol:
		"koruma":
			# Yalnız düşerken: cesaret bir sigortadır, gösteri değil.
			if kurtar:
				p.flip_pressed()
				_kurtaris += 1
		"gosteris":
			# Fırsat buldukça harca. Düşerken de basar (aynı jest kurtarır),
			# ama çoğu zaman kaynak çoktan bitmiş olur — karar tam da bu.
			if kurtar:
				p.flip_pressed()
				_kurtaris += 1
			elif not p.is_on_floor():
				p.flip_pressed()
				_takla += 1
		"karma":
			# Fazlasını harca, yedeği koru: yalnız cesaret DOLUYKEN takla.
			if kurtar:
				p.flip_pressed()
				_kurtaris += 1
			elif not p.is_on_floor() and brv >= int(p.get("bravado_max")):
				p.flip_pressed()
				_takla += 1
		_:
			if kurtar:
				p.flip_pressed()
				_kurtaris += 1


func _physics_process(delta: float) -> bool:
	if _m == null or _m.player == null:
		return false
	if _course == -1:
		_start(PARKUR_BAS)
		return false
	_t += delta
	var p = _m.player

	if _m.state == "done":
		_sonuc.append({"c": _course, "t": float(_m.time_run), "f": int(_m.fails),
			"stil": int(_m.get("_style")), "bitti": true,
			# MADALYA EŞİĞİ PARKURDAN OKUNUR — sabit yazılmaz (bkz. `sov`).
			"gold": float(_m.get("gold_t")), "silver": float(_m.get("silver_t"))})
		if _li + 1 >= PARKUR_SAYI:
			_yaz()
			return true
		_li += 1
		_start(PARKUR_BAS + _li * PARKUR_ADIM)
		return false
	if _t > SURE_TAVAN or int(_m.fails) > DUSUS_TAVAN:
		_sonuc.append({"c": _course, "t": _t, "f": int(_m.fails),
			"stil": int(_m.get("_style")), "bitti": false,
			"gold": float(_m.get("gold_t")), "silver": float(_m.get("silver_t"))})
		if _li + 1 >= PARKUR_SAYI:
			_yaz()
			return true
		_li += 1
		_start(PARKUR_BAS + _li * PARKUR_ADIM)
		return false

	# ── PİLOT BEYNİ — üç politikada AYNI ───────────────────────────────────
	var px: float = p.global_position.x
	var need := false
	if p.is_on_floor():
		for cx in _m.crates_x:
			var d := float(cx) - px
			if d > 0.4 and d < 2.1:
				need = true
	if not _ground_at(px + 1.6) and _ground_at(px + 0.4):
		need = true
	if _on_pad(px):
		need = false
	# TEPKİ GECİKMESİ: fırsat doğduğunda sayaç kurulur, dolunca basılır.
	if need:
		if _bekle < 0:
			_bekle = _rng.randi_range(0, TEPKI_GECIKME)
		if _bekle == 0:
			p.jump_pressed()
			_bekle = -1
		else:
			_bekle -= 1
	else:
		_bekle = -1
	_cesaret(p)
	return false


func _yaz() -> void:
	var bitti := 0
	var dusus := 0
	var sure := 0.0
	var stil := 0
	for r in _sonuc:
		if bool(r["bitti"]):
			bitti += 1
			sure += float(r["t"])
		dusus += int(r["f"])
		stil += int(r["stil"])
	# ŞOV PUANI: oyuncunun sonuç kartında GÖRDÜĞÜ sayı. Düşüş ve stil burada
	# birleşir; politikaları ayrı ayrı "düşüş" ve "takla" ile karşılaştırmak
	# takası göstermez, tek sayıda birleştirmek gösterir.
	var sov := 0
	for r in _sonuc:
		if not bool(r["bitti"]):
			continue
		# ── MADALYA EŞİĞİ OYUNDAN GELİR, SONDADAN DEĞİL ──────────────────
		#
		# BULUNDU (2026-10-12, araç körlük taraması — DOĞRULANDI): eşikler
		# **12,0 / 16,0 saniyeye SABİT yazılmıştı**. Oyun ise madalyayı
		# PARKUR BAŞINA veriyor (`main.gd:447` `gold_t = float(def["gold"])`)
		# ve sondanın koştuğu 12 parkurda bu değerler altın 10,6–17,9 ·
		# gümüş 14,3–24,1 arasında değişiyor.
		#
		# Künye "ŞOV PUANI: oyuncunun sonuç kartında GÖRDÜĞÜ sayı" diyordu;
		# değildi. Kapının yargıladığı TEK sayı, oyuncunun gördüğünden
		# başka bir ölçekten geliyordu.
		#
		# ÖLÇÜLEN ETKİ — hüküm DEĞİŞİYOR:
		#   sabit 12/16 : politikalar arası fark 167 puan (%13,7) → PASS
		#   parkurdan   : politikalar arası fark  93 puan (%7,4) → FAIL
		# Yani kapı, yanlış ölçekte ölçtüğü için yeşil görünüyordu.
		var g: float = float(r.get("gold", 12.0))
		var sv: float = float(r.get("silver", 16.0))
		var m: int = 98 if float(r["t"]) <= g else (85 if float(r["t"]) <= sv else 70)
		sov += maxi(m - int(r["f"]) * 5, 35) + mini(int(r["stil"]) / 60, 25)
	print("[DENGE_TB] pol=%s parkur=%d bitti=%d dusus=%d ort_sure=%.1f takla=%d kurtaris=%d stil=%d sov=%d"
		% [_pol, _sonuc.size(), bitti, dusus,
		   (sure / float(bitti) if bitti > 0 else 0.0), _takla, _kurtaris, stil, sov])
	quit()
