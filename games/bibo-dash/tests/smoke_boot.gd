extends SceneTree
## Bibo Dash smoke: corridor spawns, steering works, coins collect, hits hurt,
## game over fires, distance grows. Exit 0 = PASS (CI-ready).

var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f == 3:
		# session flow: boots into MENU (player frozen), start_run unfreezes
		var menu_ok: bool = _m.state == "menu" and not _m.player.is_processing()
		_m._menus.start_run()
		var flow_ok: bool = _m.state == "run" and _m.player.is_processing()
		if not (menu_ok and flow_ok):
			print("[smoke] session flow FAIL (menu=%s run=%s)" % [str(menu_ok), str(flow_ok)])
			quit(1)
			return true
		return false
	if _f < 30: # let the runner run a bit
		return false

	var p = _m.player
	var graph_ok: bool = p != null and _m._segments.size() >= 8 and _m._obstacles.size() >= 1 and _m._coins.size() >= 1
	var ran_ok: bool = p.distance > 0.5 # auto-run advances (headless deltas vary)

	# steering
	p.steer(-1)
	var lane_ok: bool = p.lane == 0
	p.steer(1)

	# coin collect: teleport a coin onto the player
	var c: Dictionary = _m._coins[0]
	c["lane"] = p.lane
	c["z"] = p.position.z
	_m._check_collisions()
	var coin_ok: bool = _m.coins >= 1 and c["got"]

	# obstacle hit: teleport obstacle onto player
	var o: Dictionary = _m._obstacles[0]
	o["lane"] = p.lane
	o["z"] = p.position.z
	_m._check_collisions()
	var hit_ok: bool = p.hp() == p.max_hp - 1

	# drain to game over (clear i-frames between hits)
	p._iframe = 0.0
	p.take_hit()
	p._iframe = 0.0
	p.take_hit()
	var down_ok: bool = p.is_down()

	# RIG İSİMLE DEĞİL REFERANSLA BULUNUR.
	#
	# Eskiden `get("_rig") as Node   # İSİMLE DEĞİL REFERANSLA: sınıf değişince isim araması sessizce kırılıyor` ile aranıyordu. Karakter `HumanRig`e
	# geçince test kırıldı — ama rig gayet çalışıyordu, yalnız ADI farklıydı.
	# İsme göre arama, sınıf değiştiği anda sessizce başarısız olur ve testi
	# yanlış yere baktırır. Oyuncunun kendi referansı her zaman doğrudur.
	var rig: Node = p.get("_rig") as Node
	var anim_ok: bool = rig != null and String(rig.state) == "down"

	# DASH IDENTITY checks: slide clears a hurdle; skill-clear fills buzz.
	#
	# TASARIM DEĞİŞTİ: ölçer 100'e ulaşınca FEVER ARTIK KENDİLİĞİNDEN BAŞLAMIYOR.
	# Eski davranış oyuncuya hiçbir karar bırakmıyordu (kullanıcının "güçler
	# kendiliğinden tetikleniyor, aktif yetenek yok" şikâyeti). Yeni tasarımda
	# dolu ölçer HAZIR olur ve oyuncu iki farklı şekilde harcar. Bu yüzden test
	# artık "otomatik ateşlendi mi" yerine ŞUNU sınıyor:
	#   1. ölçer dolunca gerçekten HAZIR duruma geçiyor mu,
	#   2. harcama gerçekten bir ETKİ üretiyor mu,
	#   3. iki harcama BİRBİRİNDEN FARKLI sonuç veriyor mu (yoksa seçim sahte olur).
	p._down = false
	p._hp = 3
	var hurdle: Dictionary = {"node": Node3D.new(), "lane": p.lane, "z": p.position.z, "hit": false, "kind": "hurdle", "passed": false}
	_m.add_child(hurdle["node"])
	_m._obstacles.append(hurdle)
	p._slide_t = 0.5
	_m._check_collisions()
	var slide_ok: bool = not hurdle["hit"] and p.hp() == 3
	hurdle["z"] = p.position.z + 2.0 # now behind -> passed
	_m._check_collisions()
	var buzz_ok: bool = _m.buzz >= 19.0 and hurdle["passed"]
	_m._add_buzz(100.0)
	var hazir_ok: bool = bool(_m.hazir_mi()) and _m.buzz >= 100.0 and _m.fever_t <= 0.0
	# ATILIM: dokunulmazlık + engel parçalama süresi başlar
	var atilim_ok: bool = bool(_m.harca("atilim")) and _m._atilim_t > 0.0 and p.fever
	# harcandıktan sonra ölçer boşalmalı, ikinci kez harcanamamalı
	var bosaldi_ok: bool = _m.buzz <= 0.01 and not bool(_m.hazir_mi())
	_m._atilim_t = 0.0
	p.fever = false
	# ZİYAFET: aynı kaynağı harcar ama BAŞKA bir şey verir (mıknatıs + çift skor)
	_m._add_buzz(100.0)
	var ziyafet_ok: bool = bool(_m.harca("ziyafet")) and _m._pu_magnet > 0.0 \
		and _m._pu_x2 > 0.0 and _m._atilim_t <= 0.0
	_m._pu_magnet = 0.0
	_m._pu_x2 = 0.0
	# KAT BİRİKİMİ: harcamadan beklemek gücü büyütmeli, yoksa "ne zaman" kararı
	# olmaz ve hemen harcamak tek doğru cevap hâline gelir.
	_m.buzz = 0.0
	_m._kat = 0
	_m._kat_dolum = 0.0
	_m._add_buzz(100.0)
	_m._add_buzz(100.0)
	var kat_ok: bool = _m._kat >= 1
	_m._kat = 0
	_m._kat_dolum = 0.0
	_m.buzz = 0.0
	var fever_ok: bool = hazir_ok and atilim_ok and bosaldi_ok and ziyafet_ok and kat_ok

	# mission tracker: events progress + full-set completion levels up
	var tr = _m.tracker
	var lvl0: int = tr.level
	var jobs: Array = [] # snapshot types/targets BEFORE events (deal mutates in place)
	for m in tr.active:
		jobs.append([String(m["type"]), int(m["target"])])
	for j in jobs:
		tr.on_event(j[0], j[1]) # one full-amount event completes each
	var track_ok: bool = tr.level == lvl0 + 1 and tr.score_multiplier() > 1.0

	# authored pattern spawner: deterministic content
	var ob0: int = _m._obstacles.size()
	var co0: int = _m._coins.size()
	_m._spawn_pattern(4, -200.0) # double crate + coin line
	# HAYALET KAYITLARI SAYMA: çift şeritlik bir engel komşu şeride görünmez
	# bir çarpışma izdüşümü bırakır (`hayalet`). Desen hâlâ İKİ engel doğuruyor;
	# kayıt sayısı engel sayısı değildir.
	var yeni_engel := 0
	for oi in range(ob0, _m._obstacles.size()):
		if not bool((_m._obstacles[oi] as Dictionary).get("hayalet", false)):
			yeni_engel += 1
	var pat_ok: bool = yeni_engel == 2 and _m._coins.size() == co0 + 3

	# ── MAĞAZA: PARA YETMEZSE REDDET, YETERSE SAT VE KUŞAN ─────────────────
	# İlk sürüm sabit kimliklerle yazılmıştı ("character-a" bedava,
	# "character-b" 100 çörek). Kadro 6'dan 24'e çıkıp veriye taşınınca o
	# kimlikler kayboldu ve test kırıldı — oyunda bozulan bir şey yokken.
	# Artık ilk (bedava) ve ikinci karakter KADRODAN okunuyor; fiyat da
	# katalogdan geliyor, teste sabit yazılmıyor.
	var sb := root.get_node("/root/SaveBus")
	var k0: Dictionary = _m.ROSTER[0]
	var k1: Dictionary = _m.ROSTER[1]
	var fiyat: int = int(k1.get("price", 100))
	sb.set_value("total_donuts", maxi(fiyat - 50, 0))
	sb.set_value("owned", [String(k0["id"])])
	sb.set_value("equipped", String(k0["id"]))
	_m._menus._buy_or_equip(1) # para yetmiyor -> reddedilmeli
	var refuse_ok: bool = not (sb.get_value("owned", []) as Array).has(String(k1["id"]))
	sb.set_value("total_donuts", fiyat + 50)
	_m._menus._buy_or_equip(1) # şimdi yetiyor
	var buy_ok: bool = (sb.get_value("owned", []) as Array).has(String(k1["id"])) \
		and String(sb.get_value("equipped", "")) == String(k1["id"]) \
		and int(sb.get_value("total_donuts", -1)) == 50
	var shop_ok := refuse_ok and buy_ok

	# results banking: downed -> state results + donuts banked
	sb.set_value("total_donuts", 10)
	_m.coins = 7
	_m.state = "run"
	_m.fever_t = 0.0
	p.fever = false # fever invincibility off (game logic correctly blocks hits in fever)
	p._down = false
	p._hp = 1
	p._iframe = 0.0
	p.take_hit()
	var bank_ok: bool = _m.state == "results" and int(sb.get_value("total_donuts", 0)) == 17

	# daily gift: first claim pays +50, same-day second claim is a no-op
	sb.set_value("last_gift", "")
	sb.set_value("total_donuts", 100)
	_m._menus.claim_gift()
	_m._menus.claim_gift()
	var gift_ok: bool = int(sb.get_value("total_donuts", 0)) == 150

	var ok := graph_ok and ran_ok and lane_ok and coin_ok and hit_ok and down_ok and anim_ok \
		and slide_ok and buzz_ok and fever_ok and track_ok and pat_ok and shop_ok and bank_ok and gift_ok
	print("[smoke] yetenek: hazır=%s atılım=%s boşaldı=%s ziyafet=%s kat=%s"
		% [str(hazir_ok), str(atilim_ok), str(bosaldi_ok), str(ziyafet_ok), str(kat_ok)])
	print("[smoke] segs=%d obs=%d coins=%d | lane=%s coin=%s hit=%s down=%s anim=%s | slide=%s buzz=%s fever=%s | track=%s pat=%s shop=%s bank=%s gift=%s -> %s" % [
		_m._segments.size(), _m._obstacles.size(), _m._coins.size(),
		str(lane_ok), str(coin_ok), str(hit_ok), str(down_ok), str(anim_ok),
		str(slide_ok), str(buzz_ok), str(fever_ok), str(track_ok), str(pat_ok),
		str(shop_ok), str(bank_ok), str(gift_ok), ("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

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
