extends SceneTree
## KUŞATILMIŞ KALE: asların başta temelde olması, 8×6 dağıtım, sütunda TAKIM
## GÖZETİLMEMESİ, temelde takımın ŞART olması, boş sütun ve kazanma.
##
## KRİTİK NOKTA — İKİ KURAL BİRBİRİNİN TERSİ. Sütun takım sormaz, temel sorar.
## Tek bir kopyala-yapıştır ikisini de aynı yapar ve oyun ya imkânsız ya
## anlamsız olur; ikisi de ayrı ayrı ölçülüyor.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/KusatilmisKale.tscn").instantiate()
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

	_v.new_game(777, false)
	var dagitim := true
	for i in 4:
		var f = _v.pile("f%d" % i)
		if f.size() != 1 or f.top().rank != 1 or f.top().suit != i:
			dagitim = false
	for i in 8:
		if _v.pile("t%d" % i).size() != 6:
			dagitim = false

	# SÜTUN TAKIM SORMAZ: ♥8 → ♠9 geçerli.
	_clear()
	_put("t0", "0_9")             # ♠9
	_put("t1", "1_8")             # ♥8
	_v._layout(false)
	var sutun_takimsiz: bool = _v.do_move("t1", 0, "t0") and _v.pile("t0").size() == 2

	# KARŞI SINAMA: sütun RÜTBE sorar — ♥9 → ♠9 (eşit) reddedilmeli.
	_clear()
	_put("t0", "0_9")
	_put("t1", "1_9")
	_v._layout(false)
	var esit_rutbe_yok: bool = not _v.do_move("t1", 0, "t0")

	# TEMEL TAKIM SORAR: ♠2 → ♠A olur, ♥2 → ♠A OLMAZ.
	_clear()
	_put("f0", "0_1")             # ♠A
	_put("t0", "0_2")             # ♠2
	_put("t1", "1_2")             # ♥2
	_v._layout(false)
	var temel_takimli: bool = _v.do_move("t0", 0, "f0") and _v.pile("f0").size() == 2
	var temel_yanlis_takim_yok: bool = not _v.do_move("t1", 0, "f0")

	# BOŞ SÜTUN her kartı alır.
	_clear()
	_put("t0", "3_6")
	_v._layout(false)
	var bos_sutun: bool = _v.do_move("t0", 0, "t5") and _v.pile("t5").size() == 1

	# KAZANMA: dört temel 13'er kart.
	_clear()
	var havuz: Array = _v._all.values()
	var i2 := 0
	for fnd in 4:
		for _k in 13:
			_v.pile("f%d" % fnd).cards.append(havuz[i2])
			i2 += 1
	var kazanma: bool = _v.is_won()

	var ok: bool = dagitim and sutun_takimsiz and esit_rutbe_yok and temel_takimli \
		and temel_yanlis_takim_yok and bos_sutun and kazanma
	print("[kusatilmiskale] dağıtım=%s sütunTakımsız=%s eşitYok=%s temelTakımlı=%s yanlışTakımYok=%s boşSütun=%s kazanma=%s -> %s" % [
		str(dagitim), str(sutun_takimsiz), str(esit_rutbe_yok), str(temel_takimli),
		str(temel_yanlis_takim_yok), str(bos_sutun), str(kazanma), ("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
