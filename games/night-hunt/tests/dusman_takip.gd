extends SceneTree
## DÜŞMAN OYUNCUYU TAKİP EDİYOR MU — yoksa yanından geçip sonsuza mı yürüyor?
##
## CİHAZDA BULUNDU (2026-08-31, Android emülatör, 1. dalga): dört vampir
## göründü, oyuncunun yanından geçti ve EKRANDAN KAYBOLDU. Sonra:
##   · "0 erlegt" — hiç ölüm sayılmadı
##   · "WELLE 1 · 4 Gegner" — dalga hiç ilerlemedi
##   · oyuncunun canı tam — kimse ona vurmadı
## Yani oyun 1. dalgada SONSUZA KADAR KİLİTLENDİ: kazanılamaz da kaybedilemez
## de. Elle oynanmasa görülmezdi; hiçbir başsız ölçüm bunu tutmuyordu.
##
## İKİ AYRI KUSUR ÇIKTI, ikisi de burada ölçülür:
##
## 1. **DONUK KONUM.** Ragdoll düğümünün kendi dönüşümü doğuş yerinde donuk
##    kalır; yürüyen şey GÖVDEDİR. `main.gd` on yerde düğümün konumunu
##    okuyordu — temas hasarı, otomatik ateş, savurma, geri itme. Ölçüldü:
##    9.9 s sonra düğümler 700/790/880/970 px'te dururken gövdeler
##    315/219/495/399 px'teydi.
## 2. **TAKİP YOK.** `walk_dir` doğuşta -1 atanıp bir daha değişmiyordu.
##
## Bu test ÜÇ şeyi birden ölçer ve üçü de gerçek oynanış ölçütüdür:
##   A. düşmanın gövdesi oyuncuya YAKLAŞIYOR mu
##   B. hayatta hiçbir düşman oyuncunun çok GERİSİNDE kalmıyor mu
##   C. oyuncu temas hasarı ALIYOR mu (düşman içinden geçmiyor)
## Exit 0 = PASS.
const KARE := 2600          ## ~18 s benzetim — 700 px doğuş + geçiş + dönüş
const GERI_SINIR := 400.0   ## oyuncunun bu kadar solunda kalan düşman = kaçak

var _n: Node
var _f := 0
var _en_geri := 0.0
var _ilk_mesafe := -1.0
var _son_mesafe := -1.0
var _can_dustu := false

func _initialize() -> void:
	seed(31337)
	_n = load(ProjectSettings.get_setting("application/run/main_scene", "")).instantiate()
	root.add_child(_n)
	var r = _n.get("_rng")
	if r != null:
		r.seed = 31337


func _process(_d: float) -> bool:
	_f += 1
	if _f == 3:
		# Oyuncu ÖLMESİN: ölünce `set_process(false)` çalışır ve ölçüm biter.
		# Canı büyütmek hasarı gizlemez — `_can_dustu` canın AZALDIĞINI
		# gözler, tükendiğini değil.
		var p = _n.get("player")
		if p != null:
			p.set("health", 100000.0)
	if _f > 60:
		_gozle()
	if _f < KARE:
		return false

	var canli := 0
	for e in _n.get("enemies"):
		if is_instance_valid(e) and bool(e.get("alive")):
			canli += 1
	print("[takip] %d kare · canlı=%d · ilk mesafe=%.0f · son mesafe=%.0f · en geride=%.0f · can düştü=%s"
		% [_f, canli, _ilk_mesafe, _son_mesafe, _en_geri, str(_can_dustu)])

	if canli == 0:
		# Kimse ateş etmiyor: düşman ölmüş olamaz. Ölçüm yanlış kurulmuş.
		print("[takip] hiç canlı düşman yok — ölçüm boşa geçiyor")
		quit(1)
		return true
	var hata := 0
	if _son_mesafe >= _ilk_mesafe:
		print("[takip] YAKLAŞMIYOR: en yakın düşman %.0f px'ten %.0f px'e gitti"
			% [_ilk_mesafe, _son_mesafe])
		hata += 1
	if _en_geri > GERI_SINIR:
		print("[takip] TAKİP ETMİYOR: %.0f px geride kaldı (sınır %.0f)"
			% [_en_geri, GERI_SINIR])
		hata += 1
	if not _can_dustu:
		print("[takip] TEMAS HASARI YOK: düşman oyuncunun içinden geçiyor")
		hata += 1
	if hata > 0:
		quit(1)
		return true
	print("[takip] takip · yaklaşma · temas hasarı — üçü de çalışıyor")
	quit(0)
	return true


func _gozle() -> void:
	var p = _n.get("player")
	if p == null:
		return
	if float(p.get("health")) < 100000.0:
		_can_dustu = true
	var px: float = float(p.get("global_position").x)
	var yakin := INF
	for e in _n.get("enemies"):
		if not is_instance_valid(e) or not bool(e.get("alive")):
			continue
		var ex: float = float(e.call("torso_position").x)
		_en_geri = maxf(_en_geri, px - ex)
		yakin = minf(yakin, absf(px - ex))
	if yakin == INF:
		return
	if _ilk_mesafe < 0.0:
		_ilk_mesafe = yakin
	_son_mesafe = yakin
