extends SceneTree
## KURTARIŞ PENCERESİ VE DOKUNMATİK YOL. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — İKİ AYRI FELAKET
## ═══════════════════════════════════════════════════════════════════════════
##
## **1. TELEFONDA KURTARIŞ HİÇ ÇALIŞMIYORDU.**
## `_save()` yalnız `Input.is_action_just_pressed("bt_flip")` ile açılıyordu ve
## o aksiyona **yalnız KEY_F ve KEY_DOWN** bağlı. Dokunmatik ayrı yoldan
## geçiyor ve doğrudan `_try_flip()` çağırıyordu. Sonuç: hedef platformda
## kurtarış yok hükmünde, üstelik deneme cesareti TAKLAYA harcıyordu — yani
## kurtarış için gereken kaynağı yiyordu.
## `bravado_test.gd` bunu göremezdi: `p._save()`'i DOĞRUDAN çağırıyor,
## girdi yolunu hiç sınamıyor. Tüketiciden hoşgörülü test.
##
## **2. KARAR PENCERESİ KUMARDI.**
## Ölçüldü: en kötü **283 ms** (insan eşiği ≥400) ve **yayılma 150 ms**.
## Aynı tuşun penceresi düşüş biçimine göre 150 ms değişiyorsa o bir pencere
## değildir. Düşüş hızı tavanı ikisini de düzeltir.

const G := 24.0
const DT := 1.0 / 60.0

var _f := 0
var _m: Node
var _hatalar: Array[String] = []

func _initialize() -> void:
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 2:
		root.get_tree().paused = false
	if _f < 8:
		return false

	var p: Node3D = get_first_node_in_group("player")
	if p == null:
		_bitir(["oyuncu bulunamadı"])
		return true

	var ky: float = float(p.get("KURTARIS_Y"))
	var tavan: float = float(p.get("DUSUS_HIZ_TAVANI"))

	# ── 1) PENCERE ≥400 ms VE YAYILMA DAR MI ───────────────────────────────
	# Dört gerçek düşüş senaryosu benzetilir. Tavan uygulanır.
	var senaryolar := [[0.0, 0.0], [1.8, 0.0], [1.8, 9.5], [0.4, 13.3]]
	var en_kotu := 99999.0
	var en_iyi := 0.0
	for s in senaryolar:
		var ms: float = _pencere(float(s[0]), float(s[1]), ky, tavan)
		en_kotu = minf(en_kotu, ms)
		en_iyi = maxf(en_iyi, ms)
	if en_kotu < 400.0:
		_hatalar.append("en kötü karar penceresi %.0f ms — insan eşiği 400 ms (İ3)" % en_kotu)
	var yayilma := en_iyi - en_kotu
	if yayilma > 90.0:
		_hatalar.append("pencere yayılması %.0f ms — aynı tuşun penceresi düşüşe göre değişiyor, bu pencere değil kumar"
			% yayilma)

	# ── 2) TAVAN OYNANIŞ GEOMETRİSİNE DOKUNMUYOR MU ────────────────────────
	# Tavan yalnız kurtarış eşiğinin ALTINDA çalışmalı. Orada platform varsa
	# zıplama yayları değişir ve bir okunurluk düzeltmesi oynanışı bozar —
	# yavaş çekim denemesinin geri alınma sebebi tam buydu.
	var kaynak := FileAccess.get_file_as_string("res://scripts/main.gd")
	var en_alcak := 9999.0
	for m in _tum_y(kaynak):
		en_alcak = minf(en_alcak, m)
	if en_alcak < ky:
		_hatalar.append("kurtarış eşiğinin (%.2f) altında platform var (%.2f) — tavan oynanışı bozar"
			% [ky, en_alcak])

	# ── 3) DOKUNMATİK YOL KURTARIŞA GİDİYOR MU — çekirdek ──────────────────
	# Kaynak okunur: `flip_pressed` bağlamı denetlemeden doğrudan `_try_flip`
	# çağırıyorsa telefonda kurtarış yoktur.
	var pk := FileAccess.get_file_as_string("res://scripts/entities/player_tumble.gd")
	var kod := ""
	for satir in pk.split("\n"):
		kod += satir.split("#")[0] + "\n"
	var i := kod.find("func flip_pressed")
	if i < 0:
		_hatalar.append("flip_pressed yok")
	else:
		var govde := kod.substr(i, 400)
		if not govde.contains("_save()"):
			_hatalar.append("flip_pressed kurtarışa hiç gitmiyor — TELEFONDA kurtarış yok, üstelik deneme cesareti taklaya harcar")
		if not govde.contains("_kurtaris_penceresi"):
			_hatalar.append("flip_pressed bağlamı denetlemiyor — yerdeyken de kurtarış çağırabilir")

	# ── 4) DAVRANIŞ: DÜŞERKEN DOKUNMA KURTARIR MI ──────────────────────────
	# Kaynak okumak yetmez; gerçekten çalıştığı ölçülür.
	p.set("bravado", 2)
	p.set("_dead", false)
	p.set("_done", false)
	p.global_position = Vector3(p.global_position.x, ky - 0.5, p.global_position.z)
	var once: int = int(p.get("bravado"))
	var konum_once: Vector3 = p.global_position
	p.call("flip_pressed")
	if int(p.get("bravado")) != once - 1:
		_hatalar.append("düşerken dokunma cesaret harcamadı — kurtarış çalışmıyor")
	elif p.global_position.is_equal_approx(konum_once):
		_hatalar.append("düşerken dokunma cesaret harcadı ama oyuncuyu TAŞIMADI — takla yapılmış, kurtarış değil")

	_bitir(_hatalar)
	return true


## Kurtarış eşiğinden ölüme kadar geçen süre (ms). Tavan uygulanır.
func _pencere(y0: float, vy0: float, ky: float, tavan: float) -> float:
	var y := y0
	var vy := vy0
	var t := 0.0
	var basla := -1.0
	for _i in 2000:
		vy -= G * DT
		if y < ky and vy < -tavan:
			vy = -tavan
		y += vy * DT
		t += DT
		if basla < 0.0 and y < ky:
			basla = t
		if y < -6.0:
			return (t - basla) * 1000.0 if basla >= 0.0 else 0.0
	return 0.0


func _tum_y(kaynak: String) -> Array:
	var o: Array = []
	var re := RegEx.new()
	re.compile("\\\\[\\\\s*-?[\\\\d.]+\\\\s*,\\\\s*(-?[\\\\d.]+)\\\\s*,")
	for m in re.search_all(kaynak):
		o.append(float(m.get_string(1)))
	return o


func _bitir(h: Array) -> void:
	if h.is_empty():
		print("[kurtaris] PASS — pencere ≥400 ms · yayılma dar · dokunmatik kurtarışa gidiyor")
		quit(0)
	else:
		for x in h:
			print("[kurtaris] HATA: %s" % x)
		quit(1)
