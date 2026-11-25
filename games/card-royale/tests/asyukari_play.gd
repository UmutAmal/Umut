extends SceneTree
## AS YUKARI: dağıtım biçimi, ASIN EN BÜYÜK olması, takım kuralı, boş sütuna
## taşıma, desteden dörtlü dağıtım ve kazanma koşulu.
##
## KRİTİK NOKTA — AS EN BÜYÜKTÜR. Rütbe alanında as 1'dir, yani ham
## karşılaştırma asları EN KÜÇÜK sayar ve hepsi ilk turda atılır: oyun
## kazanılamaz olur ama hiçbir derleme hatası vermez. Bu yüzden test hem
## "papaz asın yanında atılır" hem de "as papazın yanında ATILMAZ" der.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/AsYukari.tscn").instantiate()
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

	_v.new_game(4242, false)
	var dagitim: bool = _v.pile("stock").size() == 48 and _v.pile("cop").is_empty()
	for i in 4:
		if _v.pile("t%d" % i).size() != 1:
			dagitim = false

	# AS BÜYÜK: papaz (13) asın (14) yanında atılır.
	_clear()
	_put("t0", "0_13")            # ♠K
	_put("t1", "0_1")             # ♠A
	_v._layout(false)
	var papaz_atilir: bool = _v.do_move("t0", 0, "cop") and _v.pile("cop").size() == 1

	# KARŞI SINAMA: as papazın yanında ATILAMAZ. Bu satır düşerse as küçük
	# sayılıyordur ve oyun bitirilemez.
	_clear()
	_put("t0", "0_1")             # ♠A
	_put("t1", "0_13")            # ♠K
	_v._layout(false)
	var as_kalir: bool = not _v.do_move("t0", 0, "cop")

	# TAKIM ŞART: farklı takımın büyüğü küçüğü silmez.
	_clear()
	_put("t0", "0_5")             # ♠5
	_put("t1", "1_9")             # ♥9
	_v._layout(false)
	var takim_sart: bool = not _v.do_move("t0", 0, "cop")

	# BOŞ SÜTUNA TAŞIMA serbest, dolu sütuna DEĞİL.
	_clear()
	_put("t0", "2_7")
	_put("t1", "3_4")
	_v._layout(false)
	var bosa_tasi: bool = _v.do_move("t0", 0, "t2") and _v.pile("t2").size() == 1
	var doluya_tasima_yok: bool = not _v.do_move("t2", 0, "t1")

	# DESTE: bir dokunuşta DÖRT sütuna birer kart — boş sütun atlanmaz.
	_clear()
	for i in range(20, 40):
		_v.pile("stock").cards.append(_v._all.values()[i])
	_v._layout(false)
	var once: int = _v.pile("stock").size()
	_v.do_stock()
	var deste_dortlu: bool = _v.pile("stock").size() == once - 4
	for i in 4:
		if _v.pile("t%d" % i).size() != 1:
			deste_dortlu = false

	# ── SÜTUNLAR YELPAZELENİYOR MU ───────────────────────────────────────
	# Kural olarak yalnız üst kart oynanır, yani kartları üst üste YIĞMAK
	# "doğru"ydu ve testler de geçiyordu — ama oyuncu bir sütunda üç mü on üç
	# mü kart olduğunu göremiyordu. Referans görüntü bunu YAKALAYAMAZ: dağıtım
	# anında her sütunda tek kart var, yığınla yelpaze aynı görünür. O yüzden
	# burada desteden dağıtılıp ikinci kartın GERÇEKTEN aşağıda çizildiği
	# ölçülüyor.
	_v.new_game(4242, false)
	_v.do_stock()
	var iki_kart: bool = _v.pile("t0").size() == 2
	var y0: float = _v._card_pos("t0", 0).y
	var y1: float = _v._card_pos("t0", 1).y
	var yelpaze: bool = iki_kart and y1 > y0 + 8.0

	# KAZANMA: 48 kart çöpe gittiğinde biter.
	_clear()
	var havuz: Array = _v._all.values()
	for i in 48:
		_v.pile("cop").cards.append(havuz[i])
	var kazanma: bool = _v.is_won()

	var ok: bool = dagitim and papaz_atilir and as_kalir and takim_sart \
		and bosa_tasi and doluya_tasima_yok and deste_dortlu and yelpaze and kazanma
	print("[asyukari] dağıtım=%s papazAtılır=%s asKalır=%s takım=%s boşa=%s doluyaYok=%s deste4=%s yelpaze=%s kazanma=%s -> %s" % [
		str(dagitim), str(papaz_atilir), str(as_kalir), str(takim_sart),
		str(bosa_tasi), str(doluya_tasima_yok), str(deste_dortlu), str(yelpaze), str(kazanma),
		("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
