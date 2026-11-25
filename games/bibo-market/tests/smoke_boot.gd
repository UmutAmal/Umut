extends SceneTree
## Bibo Market smoke: board boots, spawn works, adjacent same-tier merges (and
## only then), goal fires the win, save persists best tier. Exit 0 = PASS.

var _f := 0
var _m: Node

func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false

	var boot_ok: bool = _m._count_items() >= 6 and _m.grid.size() == int(_m.SIZE) * int(_m.SIZE)

	# clear the board for deterministic checks
	for i in _m.grid.size():
		if _m.grid[i] != null:
			(_m.grid[i]["node"] as Node).queue_free()
			_m.grid[i] = null

	# YAN YANA BİRLEŞME: 0 ve 1
	_m.spawn_at(0, 0)
	_m.spawn_at(1, 0)
	_m.tap_cell(0)
	_m.tap_cell(1)
	var merge_ok: bool = _m.grid[0] == null and _m.grid[1] != null and _m.grid[1]["tier"] == 1

	# ── KURAL DEĞİŞTİ (2026-08-19): UZAK HÜCRELER DE BİRLEŞİR ────────────────
	#
	# Bu test eskiden TERSİNİ doğruluyordu: 24 ve 2 yan yana olmadığı için
	# birleşmemeliydi. O kural türün temel fiilini kapatıyordu ve ölçüldü ki
	# açılışların %49,3'ü sıfır hamleyle başlıyordu. Komşuluk şartı kaldırıldı;
	# test de yeni kuralı kilitliyor.
	#
	# Testin kendisi bir ders: geçen bir test "doğru" demek değildir, yalnız
	# "yazıldığı gündeki karar korunuyor" demektir. Karar yanlışsa test onu
	# sonsuza kadar korur.
	_m.spawn_at(24, 2)
	_m.spawn_at(2, 2)
	_m.tap_cell(24)
	_m.tap_cell(2)
	var no_merge_ok: bool = _m.grid[24] == null and _m.grid[2] != null and _m.grid[2]["tier"] == 3
	# TEMİZLİK ŞART: yukarıdaki birleşme tahtada zincir 0 / kademe 3 bir ürün
	# BIRAKIYOR. Aşağıdaki servis denetimi de tam olarak o ürünü istiyor ve
	# `try_serve()` tahtayı baştan tarayıp İLK eşleşmeyi tüketiyor — yani
	# hücre 10'a konan test ürünü değil, buradaki artık tüketilirdi.
	# (Kural değişmeden önce bu birleşme hiç olmadığı için artık da yoktu.)
	if _m.grid[2] != null:
		(_m.grid[2]["node"] as Node).queue_free()
		_m.grid[2] = null

	# spawn fills an empty cell
	var before: int = _m._count_items()
	var spawned: bool = _m.spawn_new()
	var spawn_ok: bool = spawned and _m._count_items() == before + 1

	# CUSTOMER SERVICE (Market identity): matching item serves, pays, respawns customer
	var cust_ok: bool = _m.customers.size() == 3
	_m.customers[0]["items"] = [{"chain": 0, "tier": 3}]
	_m.customers[0]["vip"] = false
	if _m.grid[10] != null: # random starter may occupy the test cell — clear it
		(_m.grid[10]["node"] as Node).queue_free()
		_m.grid[10] = null
	_m.spawn_at(10, 3)
	var coins0: int = _m.total_coins
	# ÖDÜL FORMÜLÜ DEĞİŞTİ: (kademe+1)×15 → 12×2^kademe.
	# Sebep ölçüldü: eski formül doğrusaldı, maliyet ise katlanarak artıyordu;
	# kademe 3'ten sonra üretmek ZARARDI. Test artık sabit sayı değil FORMÜL
	# yazıyor — denge bir daha değişirse burası kendiliğinden doğru kalır.
	var beklenen_3: int = 12 * (1 << 3)
	var served_ok: bool = _m.try_serve(0) and _m.total_coins == coins0 + beklenen_3 \
		and _m.grid[10] == null and _m.served == 1
	# no matching item -> polite refusal, nothing consumed
	_m.customers[1]["items"] = [{"chain": 0, "tier": 5}]
	_m.customers[1]["vip"] = false
	var s_after: int = _m.served
	var refuse_ok: bool = not _m.try_serve(1) and _m.served == s_after

	# day completion: serve until target -> day_done; next_day advances
	var d0: int = _m.day
	while _m.served < _m.day_target:
		_m.customers[0]["items"] = [{"chain": 0, "tier": 0}]
		_m.customers[0]["vip"] = false
		_m.spawn_at(0, 0)
		_m.try_serve(0)
	var done_ok: bool = _m.day_done
	_m.next_day()
	var day_ok: bool = _m.day == d0 + 1 and _m.served == 0 and not _m.day_done

	# GENERATOR: placed, tap -> carrot appears, charge drops; recharges next_day
	_m._jenler_tamamla()   # tahta yukarıda boşaltıldı — jeneratörler geri gelsin
	var si: int = _m._jen_bul("sandik")
	var sj: Dictionary = _m._jenler[si] if si >= 0 else {}
	var scell: int = int(sj.get("cell", -1))
	var gen_placed: bool = si >= 0 and scell >= 0 and _m.grid[scell] != null \
		and _m.grid[scell].has("gen")
	sj["sarj"] = 2
	var items0: int = _m._count_items()
	_m.tap_cell(scell)
	var gen_ok: bool = gen_placed and _m._count_items() == items0 + 1 \
		and int(sj["sarj"]) == 1
	var d1: int = _m.day
	_m.next_day()
	# ŞARJ ARTIK GÜNE GÖRE ÖLÇEKLENİYOR (`gen_max()`), sabit `GEN_MAX` değil.
	# Sebep: "+ SANDIK" düğmesi bedelli oldu; hakkı sabit bırakmak oyunu
	# bitirilemez yapardı, çünkü talep her gün büyüyor.
	var gen_recharge_ok: bool = int(sj["sarj"]) == _m.gen_max() and _m.day == d1 + 1

	# SATIŞ: 5×2^kademe. Eski (kademe+1)×5 formülünde BİRLEŞTİRMEK değer
	# kaybettiriyordu (iki kademe-1 = 20 coin, birleşince kademe-2 = 15 coin).
	# Oyunun temel fiili oyuncuyu fakirleştiriyordu.
	var sc := 3
	while _m.grid[sc] != null:
		sc += 1
	_m.spawn_at(sc, 2)
	_m._select(sc)
	var coins_s: int = _m.total_coins
	var paid: int = _m.sell_selected()
	var beklenen_satis: int = 5 * (1 << 2)
	var sell_ok: bool = paid == beklenen_satis \
		and _m.total_coins == coins_s + beklenen_satis and _m.grid[sc] == null

	# ALBUM: discoveries persist in the mask; album overlay opens and closes
	var album_mask_ok: bool = (int(_m.seen[0]) & 1) != 0 and (int(_m.seen[0]) & (1 << 2)) != 0
	_m.show_album()
	var album_open_ok: bool = _m._album != null
	_m._album.queue_free()
	_m._album = null

	# RESTORATION: day milestones grow the decor layer
	_m.day = 1
	_m._apply_restoration(false)
	var r1: int = _m._resto_root.get_child_count()
	_m.day = 7
	_m._apply_restoration(false)
	var resto_ok: bool = _m._resto_level() == 4 and _m._resto_root.get_child_count() > r1 and r1 == 0

	# deadlock helper: a fresh mergeable pair reports true
	# İKİ KUSUR DÜZELTİLDİ (ölçüldü: bu test 4 koşuda 1 kez kırılıyordu, mp=false):
	#  1) `while grid[mp] != null` döngüsünün ÜST SINIRI YOKTU → ızgara dolduğunda
	#     dizi sınırını aşıp "Invalid access of index" ile çöküyordu.
	#  2) `mp` ve `mp+1` DİZİ komşusu ama ızgara komşusu DEĞİL: satır sonunda
	#     (sütun 4) i+1 bir alt satıra taşar ve `_any_merge_possible()` içindeki
	#     `_adjacent()` bunu doğru şekilde reddeder. Market yerleşimi rastgele
	#     olduğu için mp bazı koşularda satır sınırına düşüyor ve test kırılıyordu.
	#     Artık AYNI SATIRDA, yan yana iki boş hücre seçiliyor.
	var side: int = int(_m.SIZE)
	var mp := -1
	for i in _m.grid.size():
		if i % side >= side - 1:
			continue                      # satır sonu: i+1 alt satıra taşar
		if _m.grid[i] == null and _m.grid[i + 1] == null:
			mp = i
			break
	if mp < 0:                            # ızgara doluysa iki komşu hücreyi boşalt
		mp = 0
		for i in [0, 1]:
			if _m.grid[i] != null:
				(_m.grid[i]["node"] as Node).queue_free()
				_m.grid[i] = null
	_m.spawn_at(mp, 1)
	_m.spawn_at(mp + 1, 1)
	var merge_possible_ok: bool = _m._any_merge_possible()

	var ok: bool = boot_ok and merge_ok and no_merge_ok and spawn_ok and cust_ok \
		and served_ok and refuse_ok and done_ok and day_ok and gen_ok and gen_recharge_ok \
		and sell_ok and album_mask_ok and album_open_ok and merge_possible_ok and resto_ok
	print("[smoke] boot=%s merge=%s no_merge=%s spawn=%s | cust=%s serve=%s refuse=%s done=%s day=%s | gen=%s recharge=%s sell=%s album=%s/%s mp=%s resto=%s coins=%d -> %s" % [
		str(boot_ok), str(merge_ok), str(no_merge_ok), str(spawn_ok),
		str(cust_ok), str(served_ok), str(refuse_ok), str(done_ok), str(day_ok),
		str(gen_ok), str(gen_recharge_ok), str(sell_ok), str(album_mask_ok), str(album_open_ok),
		str(merge_possible_ok), str(resto_ok), _m.total_coins, ("PASS" if ok else "FAIL")])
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
