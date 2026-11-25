extends Node

class_name ImpactFeedback
## The core of "juice" (playbook §4.1). One call drives every feedback channel
## from a single impulse scalar, so the whole feel is tuned from one number.
## Reserved: hitstop only fires above a threshold — never on trivial events.

const ZAMAN := preload("res://addons/umuty_engine/scripts/zaman_kapisi.gd")

const IMPULSE_MAX := 12.0
const HITSTOP_THRESHOLD := 7.0


func _ready() -> void:
	add_to_group("impact")

## impulse: how big the hit is (0..IMPULSE_MAX). position: world point. tags: e.g. ["break","kill"].
func emit_impact(impulse: float, position: Vector3, tags: Array = []) -> void:
	var t := clampf(impulse / IMPULSE_MAX, 0.0, 1.0)

	# Screen shake (trauma) + FOV kick — always, scaled.
	get_tree().call_group("camera_rig", "add_trauma", 0.18 + t * 0.55)
	get_tree().call_group("camera_rig", "fov_kick", 2.0 + t * 9.0)

	# Audio joins the same stack (layered + pitch-varied).
	get_tree().call_group("audio", "play_impact", impulse, tags)

	# Particle flourish at the point of impact.
	var parent := get_parent()
	if parent:
		var kind := "spark"
		if tags.has("break"):
			kind = "dust"
		elif tags.has("kill") or tags.has("slam"):
			kind = "star"
		Vfx.burst(parent, position, _impact_color(tags), kind)

	# ── HAPTİK: AYARA SAYGILI + ÖLÇEĞE BAĞLI (2026-10-31) ───────────────────
	#
	# ESKİ HÂLİ: `Input.vibrate_handheld(int(lerpf(12.0, 45.0, t)))` — ayarı
	# ATLIYORDU (nöbetçi yok) ve iki ms değeri elle yazılmıştı. Eşik üstü HER
	# darbede çalıyor; bibo-bash'te bu saniyede birkaç kez demek, yani
	# "TİTREŞİM: KAPALI" diyen oyuncu için en gürültülü denetimsiz yol.
	#
	# Sürekli rampa ÜÇ KADEMEYE yuvarlandı; eski rampanın değerleri korunarak:
	#   t ≤ 0,50 → eski 12,0–28,5 ms (ortası 21) → "orta"  (20 ms)
	#   t ≤ 0,80 → eski 28,5–38,4 ms (ortası 33) → "sert"  (35 ms)
	#   t > 0,80 → eski 38,4–45,0 ms (ortası 42) → "agir"  (45 ms)
	# Yani kademeler rampadan TÜRETİLDİ, ölçeğin içinden seçilmedi.
	#
	# YUVARLAMANIN SEBEBİ iOS: `vibrate_handheld` orada SÜREYİ YOK SAYAR
	# (docs/INSAN_ARASTIRMASI.md F11), yani sürekli rampa o platformda zaten
	# tek davranışa çöküyordu — özen ölçülebilir bir fark üretmiyordu. Kademe
	# ileride Core Haptics light/medium/heavy'ye eşlenebilir; ham ms eşlenemez.
	#
	# ⚠ TUZAK: `t > 0.3` eşiği KASITLI olarak değiştirilmedi. Aynı araştırma
	# eşiği 0,12'ye indirmeyi öneriyor ki iniş (t=0,167) de haptik alsın — ama
	# o bir HİS değişikliğidir, bu göç ise "denetimsiz yolu kapat" göçü. İkisi
	# aynı değişiklikte karışırsa ölçüm hangisinin işe yaradığını söyleyemez.
	if t > 0.3:
		Hareket.dokun("orta" if t <= 0.5 else ("sert" if t <= 0.8 else "agir"))

	# Hitstop — only for big, meaningful hits.
	if impulse >= HITSTOP_THRESHOLD:
		_hitstop(lerpf(0.04, 0.11, t))
		if tags.has("kill") or tags.has("slam"):
			_slowmo(0.35, 0.25)

## ── ZAMAN ETKİLERİ ARTIK TEK KAPIDAN ────────────────────────────────────────
##
## ESKİ HÂLİ İKİ AYRI KUSUR TAŞIYORDU:
##
## 1. `_restoring` mandalı yüzünden, bir hit-stop sürerken gelen İKİNCİ vuruş
##    HİÇ hit-stop üretmiyordu. Yoğun anda — yani en çok his gereken anda —
##    kanal sessizce kapanıyordu.
## 2. Süre dolunca **koşulsuz `Engine.time_scale = 1.0`** yazıyordu. O sırada
##    patron yavaş çekimi (`boss_actor.gd`, 0.30) ya da kombo yavaşlaması
##    (`hype_system.gd`, 0.55) sürüyorsa, küçük bir hit-stop onları KESİYORDU.
##    Oyunun en görkemli anı, en sıradan anı tarafından iptal ediliyordu.
##
## Zaman kapısı ikisini de çözer: her etki kendi kaydını bırakır, en güçlüsü
## uygulanır, hiçbiri başkasının işini bitirmez.
func _hitstop(seconds: float) -> void:
	ZAMAN.al(self).hit_stop(seconds * 1000.0, 0.0)


func _slowmo(scale: float, seconds: float) -> void:
	# Donma çözüldükten sonra kısa yavaş çekim (KO / gösterişli an).
	# Gecikme gerçek zamanda ölçülür; ölçekli zamanla ölçseydik donmanın
	# içinde hiç ilerlemezdi.
	var start := get_tree().create_timer(0.12, true, false, true)
	start.timeout.connect(func() -> void:
		ZAMAN.al(self).yavas(seconds * 1000.0, scale))
func _impact_color(tags: Array) -> Color:
	if tags.has("kill") or tags.has("slam"):
		return Color("#FF6B57")
	if tags.has("break"):
		return Color("#FFC857")
	return Color("#57E3FF")
