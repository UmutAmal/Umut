extends SceneTree
## Reachability pilot: a dumb "human" that jumps at edges and crates must be
## able to FINISH every course (checkpoint retries allowed). Proves the level
## design is completable — the honest half of a difficulty playtest.

## ── HANGİ PARKURLAR KOŞULUYOR ──────────────────────────────────────────────
## Katalog 320 parkur (40 elle yazılmış + 280 üretilmiş). Hepsini bir botla
## baştan sona oynatmak ~50 dakika sürüyor ve süit koşucusunun zaman aşımına
## takılıyordu (SIGALRM). Koşulamayan test, olmayan testtir: kimse bir saat
## bekleyip suite çalıştırmaz, test çürür.
##
## Bu yüzden süit TEMSİLÎ ama anlamlı bir küme koşuyor:
##   · 40 elle yazılmış parkurun HEPSİ — tasarım referansı bunlar; üretici
##     kurallarını onlardan öğrendi, bozulmaları en pahalı regresyon olur.
##   · Her dünyanın SON parkuru (32 dünya) — dünyanın en zor parkuru ve o
##     dünyanın zemin türünü (buz/konveyör/çark/trambolin) taşıyan örnek.
## Toplam 72 parkur, ~11 dakika.
##
## TAM TARAMA KAYBOLMADI: `tests/_pt_parkur_tarama.gd` 320 parkurun hepsini
## dener, İLK HATADA DURMAZ ve tüm hataları düşüş yeri + geometrisiyle
## listeler. Üretici (`tools/content/tumble_parkurlar.py`) her değiştiğinde
## O çalıştırılmalı — süit onun yerini tutmaz, kapıyı tutar.
## KÜMEYİ VERİDEN KUR, İNDEKS ARİTMETİĞİNDEN DEĞİL.
## İlk sürüm "40 elle + her dünyanın 10'ar parkuru" varsayıp dünya sonunu
## `40 + w*10 + 9` diye hesaplıyordu. Ama elle yazılmış 40 parkur ilk dört
## dünyanın İÇİNDE duruyor (yerlerini alıyor, sonuna eklenmiyor), yani
## formül son dört dünyayı katalog dışına taşıyordu: test 72 parkur
## koştuğunu sanarken 68 koşuyordu ve DÖRT DÜNYA HİÇ SINANMIYORDU.
##
## Sessizce eksik kapsayan bir test, kapsamadığı yerde yeşil verir. Bu
## yüzden küme artık verinin kendi `dunya` alanından kuruluyor: kaç dünya
## varsa o kadar, kaçıncı sıradaysa o.
var _liste: Array[int] = []

func _liste_kur() -> void:
	_liste.clear()
	var dunya_son := {}          # dünya -> o dünyanın en yüksek sıralı parkuru
	for i in _m.COURSES.size():
		var c: Dictionary = _m.COURSES[i]
		if bool(c.get("elle", false)):
			_liste.append(i)     # elle yazılanların HEPSİ
			continue
		var d := int(c.get("dunya", -1))
		var sira := int(c.get("sira", 0))
		if not dunya_son.has(d) or sira > int((dunya_son[d] as Array)[0]):
			dunya_son[d] = [sira, i]
	var dizi: Array = dunya_son.keys()
	dizi.sort()
	for d in dizi:
		_liste.append(int((dunya_son[d] as Array)[1]))
	# ── HER DÜNYA KAPSANIYOR MU: İDDİA DEĞİL KONTROL ───────────────────────
	# Elle yazılmış 40 parkur ilk DÖRT dünyayı bütünüyle kaplıyor (4×10),
	# kalan 28 dünya birer parkurla temsil ediliyor: 40 + 28 = 68. Sayı
	# ilk bakışta eksik görünür ("32 dünya vardı, neden 28?") — bu yüzden
	# kapsama burada ölçülüyor. Bir dünya listeden düşerse test yeşil
	# vermemeli, çünkü o dünyanın geometri kuralları hiç sınanmamış olur.
	var kapsanan := {}
	for i in _liste:
		kapsanan[int((_m.COURSES[i] as Dictionary).get("dunya", -1))] = true
	var tum := {}
	for c2 in _m.COURSES:
		tum[int((c2 as Dictionary).get("dunya", -1))] = true
	if kapsanan.size() != tum.size():
		print("[bot] -> FAIL: %d dünyanın yalnız %d'i kapsanıyor — kalanı hiç sınanmıyor"
			% [tum.size(), kapsanan.size()])
		quit(1)
	_dunya_sayisi = tum.size()

var _dunya_sayisi := 0

var _m: Node
var course := -1
var _li := -1
var t := 0.0
var results: Array = []
var _last_fails := 0
var _fall_x := 0.0

func _initialize() -> void:
	_wipe_save()
	Engine.time_scale = 3.0 # simulate fast, physics stays 60Hz-per-sim-second
	# ── YÜK ALTINDA SİMÜLASYON ZAMANI KAYBOLUYORDU (2026-08-30) ────────────
	#
	# ÖLÇÜLDÜ: bu test aynı depoda arka arkaya koşulduğunda BİR KOŞUDA kurs 18,
	# BAŞKA KOŞUDA kurs 32 "STUCK" veriyordu. Kurs üretimi tohumlu (rng.seed 42
	# / 7+course_idx), yani parkurlar belirlenimci — kararsızlık FİZİK
	# ZAMANLAMASINDAN geliyor.
	#
	# SEBEP: `time_scale = 3.0` her gerçek saniyede 3 simülasyon saniyesi ister,
	# yani kare başına ~3× fizik adımı. Godot bunu `max_physics_steps_per_frame`
	# ile SINIRLAR (varsayılan 8). Makine yüklüyken kare uzuyor, gereken adım
	# sayısı 8'i aşıyor ve FAZLASI ATILIYOR: dünya, botun beklediğine göre
	# ileri sıçrıyor, bot kenarı ıskalıyor, düşüyor. Kod kusuru yok — ÖLÇÜM
	# kusuru; ve "kod kusuru olmadan düşen test" en pahalı test türüdür.
	#
	# İLK DENEME YANLIŞTI, KAYDA GEÇİYOR: yalnız sınırı 128'e çıkarmak yetmedi,
	# hatta DAHA ERKEN düşürdü (kurs 11 → kurs 4). Sebep: sınır yükselince Godot
	# tek karede 128 fizik adımı koşabiliyor, ama botun beyni `_process`'te
	# olduğu için o 2 simülasyon saniyesi boyunca HİÇ KARAR VEREMİYOR. Bir yük
	# artefaktı başka bir yük artefaktıyla değiştirilmiş oluyordu.
	#
	# GERÇEK ÇÖZÜM: bot her FİZİK ADIMINDA karar versin. `_physics_process`
	# sabit adımda koşar, render kare hızından ve makine yükünden BAĞIMSIZDIR.
	# O zaman yüksek sınır zararsız — hatta yararlı: kare başına çok adım koşulur
	# (hızlı) ve bot her adımı görür (belirlenimci).
	Engine.max_physics_steps_per_frame = 128
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _start_index(li: int) -> void:
	_li = li
	_start(_liste[li])


func _start(i: int) -> void:
	var bus: Node = root.get_node("/root/SaveBus")
	bus.set_value("course_unlocked", 9)
	_m._load_course(i)
	_m.state = "run"
	_m.player.running = true
	course = i
	t = 0.0
	_last_fails = 0

func _on_pad(x: float) -> bool:
	for row in _m.plats:
		if row.size() == 4 and typeof(row[3]) == TYPE_STRING and String(row[3]) == "b":
			if x >= float(row[0]) and x <= float(row[0]) + float(row[2]):
				return true
	return false

func _ground_at(x: float) -> bool:
	# static rows
	for row in _m.plats:
		if row.size() < 6 and x >= float(row[0]) and x <= float(row[0]) + float(row[2]):
			return true
	# movers: match plats mover-rows to _movers in append order
	var k := 0
	for row in _m.plats:
		if row.size() >= 6:
			if k >= _m._movers.size():
				break
			var mv: Dictionary = _m._movers[k]
			var body: Node3D = mv["body"]
			var base: Vector3 = mv["base"]
			var w := float(row[2])
			var cx := body.position.x
			if x >= cx - w * 0.5 and x <= cx + w * 0.5:
				return true
			k += 1
	return false

## BOTUN BEYNİ FİZİK ADIMINDA. `_process` render karesine bağlıydı; yük
## altında kare uzayınca bot saniyede daha az karar veriyor ve kenarları
## ıskalıyordu. ÖLÇÜLDÜ: aynı depoda üç koşu, üç FARKLI kursta "STUCK"
## (32 · 18 · 11) — kurs üretimi tohumlu olduğu hâlde. Kod kusuru yoktu,
## ÖLÇÜM kusuru vardı.
func _physics_process(delta: float) -> bool:
	if _m == null or _m.player == null:
		return false
	if course == -1:
		_liste_kur()
		_start_index(0)
		return false
	t += delta
	var p = _m.player
	if _m.fails > _last_fails:
		print("[bot] fall #%d at x=%.1f (course %d)" % [_m.fails, _fall_x, course])
		_last_fails = _m.fails
	_fall_x = p.global_position.x if p.global_position.y > -1.0 else _fall_x
	if _m.state == "done":
		results.append({"c": course, "t": _m.time_run, "f": _m.fails})
		print("[bot] course %d FINISHED time=%.1fs falls=%d" % [course, _m.time_run, _m.fails])
		if _li + 1 >= _liste.size():
			print("[bot] -> PASS (%d parkur bitirilebilir · %d dünyanın HEPSİ kapsandı · elle yazılanların tamamı + her dünyanın son parkuru)"
				% [results.size(), _dunya_sayisi])
			print("[bot] TAM TARAMA: tests/_pt_parkur_tarama.gd (320 parkur, ilk hatada durmaz)")
			quit(0)
			return true
		_start_index(_li + 1)
		return false
	if t > 150.0 or _m.fails > 12:
		print("[bot] course %d STUCK sim_t=%.0f falls=%d x=%.1f -> FAIL" % [course, t, _m.fails, p.global_position.x])
		quit(1)
		return true
	# --- pilot brain: jump at crates and at platform edges ---
	var px: float = p.global_position.x
	var need := false
	if p.is_on_floor(): # humans vault crates from the ground, not mid-flight
		for cx in _m.crates_x:
			var d := float(cx) - px
			if d > 0.4 and d < 2.1:
				need = true
	# kenar penceresi: başlangıç aynı (erken zıplama YOK), bitiş 0.4'e esnetildi —
	# time_scale=3 kaba örneklemede kaçan pencereyi geç-yönlü telafi eder
	if not _ground_at(px + 1.6) and _ground_at(px + 0.4):
		need = true # approaching an edge (grounded ahead-of-toe, gap past it)
	if _on_pad(px):
		need = false # trambolin fırlatır — insan da pad üstünde zıplamaz
	if need:
		p.jump_pressed() # buffered: lands+coyote combine, just like a human mash
	return false

## TESTİ İDEMPOTENT YAP — kendi ön koşulunu kur.
## NEDEN: kayıt kalıcı olduğu için testler ardışık koşularda BİRİKEN durumla karşılaşıyordu.
## Ölçüldü (bibo-market/smoke_boot, aynı sanal-kutuda 6 koşu):
##   coins=135 → 300 → 495 → 820(FAIL) → 1075 → çöküş
## Yani test ilk üç koşuda yeşil, dördüncüde kırmızı. Bir test kendi ön koşulunu
## kurmuyorsa verdiği yeşil bilgi taşımaz.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
