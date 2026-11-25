extends SceneTree
## BOŞLUKLAR: asların oyundan çıkması, dört boşluk, satır başı kuralı,
## "solundakinin aynı takımdan bir üstü" kuralı, PAPAZIN SAĞI ÖLÜ ve kazanma.
##
## KRİTİK NOKTA — BOŞLUĞU DOLDURAN KART TEKTİR. Kural gevşetilirse (takım
## gözetilmezse ya da herhangi bir büyük kabul edilirse) bulmaca kaybolur ve
## tahta kendiliğinden çözülür. Testte her gevşemenin KARŞI SINAMASI var.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/Bosluklar.tscn").instantiate()
	root.add_child(_v)

func _clear() -> void:
	for id in _v._pile_ids():
		_v.pile(id).cards.clear()

func _put(pid: String, cid: String) -> void:
	var c = _v.find(cid)
	c.face_up = true
	_v.pile(pid).cards.append(c)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_v.new_game(31337, false)
	var kart := 0
	var bos := 0
	for r in 4:
		for c in 13:
			if _v.pile("g%d_%d" % [r, c]).is_empty():
				bos += 1
			else:
				kart += 1
	# Aslar hiç dağıtılmadı: 48 kart, 4 boşluk.
	var dagitim: bool = kart == 48 and bos == 4 and _v.find("0_1") == null

	# SATIR BAŞI: boşluğa yalnız 2 girer.
	_clear()
	_put("g1_0", "2_9")
	_v._layout(false)
	var basa_iki_olmaz: bool = not _v.do_move("g1_0", 0, "g0_0")
	_clear()
	_put("g1_0", "2_2")
	_v._layout(false)
	var basa_iki_olur: bool = _v.do_move("g1_0", 0, "g0_0") and _v.pile("g0_0").size() == 1

	# SOLDAKİNİN AYNI TAKIMDAN BİR ÜSTÜ: ♦6 sağına ♦7 girer.
	_clear()
	_put("g0_3", "2_6")           # ♦6
	_put("g2_0", "2_7")           # ♦7
	_put("g2_1", "1_7")           # ♥7  (yanlış takım)
	_put("g2_2", "2_8")           # ♦8  (yanlış rütbe)
	_v._layout(false)
	var dogru_kart: bool = _v.do_move("g2_0", 0, "g0_4") and _v.pile("g0_4").size() == 1
	_clear()
	_put("g0_3", "2_6")
	_put("g2_1", "1_7")
	_put("g2_2", "2_8")
	_v._layout(false)
	var yanlis_takim_yok: bool = not _v.do_move("g2_1", 0, "g0_4")
	var yanlis_rutbe_yok: bool = not _v.do_move("g2_2", 0, "g0_4")

	# PAPAZIN SAĞI ÖLÜ: papazdan büyük kart yoktur, hiçbir kart giremez.
	_clear()
	_put("g0_3", "0_13")          # ♠K
	_put("g2_0", "0_2")
	_put("g2_1", "1_13")
	_v._layout(false)
	var papaz_sagi_olu: bool = not _v.do_move("g2_0", 0, "g0_4") \
		and not _v.do_move("g2_1", 0, "g0_4")

	# YENİDEN DAĞITIM: doğru ön ek YERİNDE KALIR.
	_v.new_game(31337, false)
	_clear()
	for c in 3:
		_put("g0_%d" % c, "0_%d" % (2 + c))        # ♠2 ♠3 ♠4 — doğru ön ek
	var havuz: Array = _v._all.values()
	var hi := 0
	for r in 4:
		for c in 13:
			if r == 0 and c < 4:
				continue
			while hi < havuz.size() and havuz[hi].rank <= 4 and havuz[hi].suit == 0:
				hi += 1
			if hi >= havuz.size():
				break
			_v.pile("g%d_%d" % [r, c]).cards.append(havuz[hi])
			hi += 1
	_v._layout(false)
	var hak_once: int = _v._kalan_hak
	_v.yeniden_dagit()
	var onek_korundu := true
	for c in 3:
		var k = _v.pile("g0_%d" % c).top()
		if k == null or k.suit != 0 or k.rank != 2 + c:
			onek_korundu = false
	var hak_azaldi: bool = _v._kalan_hak == hak_once - 1

	# KAZANMA: her satır 2→K aynı takım, son göz boş.
	_clear()
	for r in 4:
		for c in 12:
			var cc = _v.find("%d_%d" % [r, 2 + c])
			if cc != null:
				cc.face_up = true
				_v.pile("g%d_%d" % [r, c]).cards.append(cc)
	var kazanma: bool = _v.is_won()

	var ok: bool = dagitim and basa_iki_olmaz and basa_iki_olur and dogru_kart \
		and yanlis_takim_yok and yanlis_rutbe_yok and papaz_sagi_olu \
		and onek_korundu and hak_azaldi and kazanma
	print("[bosluklar] dağıtım=%s başİkiYok=%s başİki=%s doğru=%s takımYok=%s rütbeYok=%s papazÖlü=%s önek=%s hak=%s kazanma=%s -> %s" % [
		str(dagitim), str(basa_iki_olmaz), str(basa_iki_olur), str(dogru_kart),
		str(yanlis_takim_yok), str(yanlis_rutbe_yok), str(papaz_sagi_olu),
		str(onek_korundu), str(hak_azaldi), str(kazanma), ("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
