extends SceneTree
## DÜŞÜŞ GÖSTERİSİ VE KURTARIŞ PENCERESİ. Exit 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## Oyunun adı "tumble" — düşmek. Ölçüldü ki düşüş **0,71 saniye** sürüyor ama
## ekranda kaldığı süre **0 ms** idi: `failed.emit()` ile `player.respawn()`
## aynı karedeydi. Oyunun imza anı hiç görünmüyordu.
##
## Ayrıca kurtarış penceresi **251 ms** ölçüldü. İnsanın görsel tepki süresi
## ~250 ms. Yani pencere tepki süresine EŞİTTİ: karar değil, yazı-turaydı.
##
## Bu test ikisini de sayıyla kilitler. Sayı bir daha sessizce bozulamaz.

const G := 24.0          # project.godot: physics/3d gravity
const OLUM_Y := 6.0      # düşüş eşiği (mutlak değer)
const TEPKI_SURESI := 0.25   # insan görsel tepki süresi (sn)

var _f := 0
var _m: Node
var _hatalar: Array[String] = []


func _initialize() -> void:
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


## Serbest düşüşte y kadar düşmenin süresi.
func _dusus_suresi(y: float) -> float:
	return sqrt(2.0 * y / G)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 12:
		return false
	var p: Node = _m.player
	# OYUNCU KOŞUYOR OLMALI: `_physics_process` `not running` durumunda hemen
	# dönüyor, yani menüdeyken düşüş hiç algılanmaz. Test oyunu başlatır.
	p.set("running", true)
	p.set("_dead", false)
	p.set("_done", false)

	# ── 1) KURTARIŞ PENCERESİ TEPKİ SÜRESİNDEN GENİŞ Mİ ────────────────────
	var esik: float = absf(float(p.KURTARIS_Y))
	var pencere: float = _dusus_suresi(OLUM_Y) - _dusus_suresi(esik)
	if pencere < TEPKI_SURESI * 1.5:
		_hatalar.append("kurtarış penceresi %d ms — insan tepki süresinin (%d ms) 1,5 katı olmalı"
			% [int(pencere * 1000.0), int(TEPKI_SURESI * 1000.0)])

	# ── 2) KOMEDİ DURAKLAMASI TANIMLI VE ARALIKTA MI ───────────────────────
	# Sahne komedisinde ölçülen aralık 500–800 ms.
	var duraklama: float = float(p.dusus_gosteri_ms)
	if duraklama < 500.0 or duraklama > 800.0:
		_hatalar.append("komedi duraklaması %d ms — 500-800 ms aralığında olmalı" % int(duraklama))

	# ── 3) DÜŞÜNCE HEMEN IŞINLANMIYOR ──────────────────────────────────────
	# Oyuncu eşiğin altına düşürülür; başarısızlık ANINDA sayılmalı ama
	# karakter YERİNDE kalmalı (gösteri sürüyor).
	var fails0: int = _m.fails
	p.global_position = Vector3(40.0, -(OLUM_Y + 1.0), 0.0)
	p._physics_process(0.016)
	if _m.fails != fails0 + 1:
		_hatalar.append("düşüş başarısızlık olarak sayılmadı")
	if p.global_position.y > -OLUM_Y:
		_hatalar.append("karakter ANINDA ışınlandı — düşüş gösterisi yok")

	# ── 4) DÜŞÜŞ KLİBİ ÇAĞRILIYOR MU ───────────────────────────────────────
	# `HumanRig`'de "down" → "Death" klibi TANIMLI ama düşüş yolundan hiç
	# çağrılmıyordu. Varlık depodaydı, kullanılmıyordu.
	var rig = p.get("_rig")
	if rig != null and "state" in rig and String(rig.state) != "down":
		_hatalar.append("düşüşte rig durumu '%s' — 'down' olmalıydı" % String(rig.state))

	# ── 5) ZAMAN KANALI GERÇEKTEN AÇILDI MI ────────────────────────────────
	if Engine.time_scale >= 0.99:
		_hatalar.append("düşüşte zaman ölçeği %.2f — yavaş çekim uygulanmadı" % Engine.time_scale)

	if _hatalar.is_empty():
		print("[fall_show] PASS — pencere %d ms · duraklama %d ms · ışınlanma yok · zaman %.2f"
			% [int(pencere * 1000.0), int(duraklama), Engine.time_scale])
		Engine.time_scale = 1.0
		quit(0)
	else:
		for h in _hatalar:
			print("[fall_show] HATA: %s" % h)
		Engine.time_scale = 1.0
		quit(1)
	return true
