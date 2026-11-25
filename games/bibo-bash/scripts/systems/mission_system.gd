extends Node
class_name MissionSystem
## Runs one mission from data: tracks a type-appropriate progress metric vs target
## + a timer, then awards a medal. Metric per type:
##   destruction -> props broken · combo -> peak combo · brawl -> npc bops
##   escape -> breaks+bops (chaos quota) · boss -> boss hits
##   survive -> survive the full timer.
##
## (Başlıktaki "boss -> props broken (until boss entity lands)" notu BAYATTI:
##  patron varlığı indi, ölçüt `boss_hits`. Bayat yorum, kodun ne yaptığını
##  yanlış anlatarak denetimi yanlış yere bakmaya iter.)

signal updated(progress: int, target: int, time_left: float)
signal finished(won: bool, medal: String)

var mission_type := ""
var target := 0
var time_left := 0.0
var progress := 0
var active := false
var hazard_on := false
var origin := Vector3.ZERO       # mission district centre
var radius := 26.0               # events only count inside this
var location_label := ""         # e.g. "BIBO MARKET" for the HUD
var _s_breaks := 0               # district-scoped counters
var _s_bops := 0

var _bronze := 0
var _silver := 0
var _gold := 0
var boss_hits := 0
var boss_down := false

func _ready() -> void:
	add_to_group("mission")

func register_boss_hit() -> void:
	boss_hits += 1

func register_boss_down() -> void:
	boss_down = true

func start(row: Dictionary) -> void:
	mission_type = String(row.get("mission_type", "destruction"))
	target = int(row.get("target", 8))
	time_left = float(row.get("time_limit_sec", 60))
	_bronze = int(row.get("medal_bronze", target))
	_silver = int(row.get("medal_silver", target))
	_gold = int(row.get("medal_gold", target))
	hazard_on = bool(row.get("hazard_on", false))
	progress = 0
	_s_breaks = 0
	_s_bops = 0
	active = true

## District-scoped events (called by props/NPCs with their world position).
func on_break(pos: Vector3) -> void:
	if active and Vector2(pos.x - origin.x, pos.z - origin.z).length() <= radius:
		_s_breaks += 1

func on_bop(pos: Vector3) -> void:
	if active and Vector2(pos.x - origin.x, pos.z - origin.z).length() <= radius:
		_s_bops += 1

## Player HP hit zero. Missions where survival matters fail; smash-only missions ignore it.
func on_player_downed() -> void:
	if not active:
		return
	if mission_type == "survive" or mission_type == "escape" \
		or mission_type == "boss" or mission_type == "brawl":
		_finish(false)

func _process(delta: float) -> void:
	if not active:
		return
	time_left = maxf(0.0, time_left - delta)
	progress = _metric()
	updated.emit(progress, target, time_left)
	if mission_type == "survive":
		if time_left <= 0.0:
			_finish(true)
	elif mission_type == "boss" and boss_down:
		# ── KAZANMA KOŞULU AÇIKÇA "PATRON DÜŞTÜ" ───────────────────────────
		# `boss_down` yazılıyor ama HİÇBİR YERDE okunmuyordu (yalnız
		# `smoke_boot.gd` testi okuyordu — bir değeri yalnız testin okuması,
		# kusurun en net işaretidir; bkz. `tools/qa/olu_deger.py`).
		#
		# Bugün davranış değişmiyor: patron canı görev hedefine EŞİT kuruluyor
		# (`main.gd:_spawn_boss(arena_def, _mission.target)`), yani 8. vuruşta
		# hem patron ölüyor hem `boss_hits >= target` oluyor. Ama bu bir
		# TESADÜF: biri patron canını değiştirdiği anda görev sessizce
		# bitirilemez hâle gelirdi (patron ölür, vuracak şey kalmaz, sayaç
		# hedefe ulaşmaz, zaman dolar). Niyet artık kodda yazılı.
		_finish(true)
	elif progress >= target:
		_finish(true)
	elif time_left <= 0.0:
		_finish(progress >= _bronze)

func _metric() -> int:
	var hype := get_tree().get_first_node_in_group("hype")
	if not hype:
		return 0
	match mission_type:
		"boss":
			return boss_hits
		"destruction":
			return _s_breaks # only the mission district counts
		"brawl":
			return _s_bops
		"combo":
			return hype.peak_combo
		"escape":
			return _s_breaks + _s_bops
		_:
			return hype.score

func medal_for(value: int) -> String:
	if value >= _gold:
		return "gold"
	if value >= _silver:
		return "silver"
	if value >= _bronze:
		return "bronze"
	return "none"

## ── BOSS MADALYASI SÜREYE GÖRE VERİLİR, VURUŞA GÖRE DEĞİL ────────────────
##
## ÖLÇÜLEN KUSUR: boss ölçütü `boss_hits`; patron canı görev hedefine EŞİT
## kuruluyor (`main.gd:_spawn_boss(arena_def, _mission.target)`), yani
## `boss_hits` hedefin ÜSTÜNE ÇIKAMAZ. Eski eşikler vuruş cinsindendi ve
## hedefin 1,5 ile 2,4 katıydı:
##     hedef  8 → gümüş 12 · altın 19
##     hedef 14 → gümüş 21 · altın 34
##     hedef 19 → gümüş 28 · altın 46
##     hedef 24 → gümüş 36 · altın 58
## Dört boss görevinin dördünde de gümüş ve altın MATEMATİKSEL OLARAK
## İMKÂNSIZDI: kusursuz oynayan da zar zor bitiren de bronz alıyordu.
##
## NEDEN SÜRE — ÜÇ SEÇENEK ARASINDAN:
##   (a) patron canını altın eşiği yapmak → patronu öldüren herkes altın alır,
##       madalya yine kademelenmez;
##   (c) ALINAN HASARA göre vermek → daha ince ama HUD'da hasar göstergesi
##       yok; oyuncunun göremediği ölçüt, oyuncu için ölçüt değildir;
##   (b) KALAN SÜREYE göre vermek → patron dövüşünün doğal ölçüsü ("ne kadar
##       hızlı indirdin"), `time_limit_sec` veride zaten var ve saat ekranda
##       duruyor, yani oyuncu madalyasının nasıl gittiğini OYNARKEN görüyor.
## Seçilen: (b).
##
## EŞİKLER TAHMİN DEĞİL, ESKİ VERİDEN TÜRETİLDİ: eski ladder tasarımcının
## amaçladığı BECERİ ORANINI taşıyordu — gümüş = taban hızın 1,5 katı,
## altın ≈ 2,4 katı. Aynı oran süreye çevrilir: taban hız limiti tam
## doldurursa, 1,5 kat hız süreyi 1/1,5'e indirir, yani limitin %33'ü artar.
##     kalan_eşik = T × (1 − taban_vuruş / eşik_vuruş)
## Böylece yeni rakam uydurulmadı; var olan niyet ölçülebilir boyuta taşındı.
## Boss satırlarında `medal_silver`/`medal_gold` artık KALAN SANİYE demektir.
func boss_madalyasi(kalan: float) -> String:
	if not boss_down:
		return "none"      # patron inmediyse madalya yok
	if kalan >= float(_gold):
		return "gold"
	if kalan >= float(_silver):
		return "silver"
	return "bronze"

func _finish(won: bool) -> void:
	active = false
	var madalya := boss_madalyasi(time_left) if mission_type == "boss" \
		else medal_for(progress)
	finished.emit(won, madalya)
