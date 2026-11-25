extends SceneTree
## GÜZEL LUCIE: 17×3 + 1 dağıtımı, sütunda TAKIM şartı, BOŞ YELPAZENİN
## DOLDURULAMAMASI, iki yeniden dağıtım hakkının tükenmesi ve kazanma.
##
## KRİTİK NOKTA — BOŞ YELPAZE DOLDURULAMAZ. Bu tek satır oyunun kimliği;
## `true` dönerse Güzel Lucie kolay bir Klondike türevine düşer ve katalogda
## yeni bir şey kalmaz. Ayrıca yeniden dağıtımın HAKKI tükenmeli: tükenmezse
## oyuncu sonsuz karıştırabilir ve oyun bir bulmaca olmaktan çıkar.

var _v: Node
var _f := 0

func _initialize() -> void:
	_wipe_save()
	_v = load("res://scenes/GuzelLucie.tscn").instantiate()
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

	_v.new_game(9090, false)
	var toplam := 0
	var ucluler := 0
	for i in 18:
		var n: int = _v.pile("y%d" % i).size()
		toplam += n
		if n == 3:
			ucluler += 1
	var dagitim: bool = toplam == 52 and ucluler == 17 and _v.pile("y17").size() == 1

	# SÜTUN TAKIM SORAR: ♥5 → ♥6 olur, ♠5 → ♥6 OLMAZ.
	_clear()
	_put("y0", "1_6")             # ♥6
	_put("y1", "1_5")             # ♥5
	_put("y2", "0_5")             # ♠5
	_v._layout(false)
	var takimli_iner: bool = _v.do_move("y1", 0, "y0") and _v.pile("y0").size() == 2
	var yanlis_takim_yok: bool = not _v.do_move("y2", 0, "y0")

	# BOŞ YELPAZE DOLDURULAMAZ — oyunun kimlik kuralı.
	_clear()
	_put("y0", "2_7")
	_v._layout(false)
	var bos_yelpaze_kapali: bool = not _v.do_move("y0", 0, "y5")

	# TEMEL: ♠A açar, ♠2 üstüne gelir; ♥2 gelmez.
	_clear()
	_put("y0", "0_1")
	_put("y1", "0_2")
	_put("y2", "1_2")
	_v._layout(false)
	var temel: bool = _v.do_move("y0", 0, "f0") and _v.do_move("y1", 0, "f0") \
		and _v.pile("f0").size() == 2 and not _v.do_move("y2", 0, "f0")

	# YENİDEN DAĞITIM: iki hak, üçüncüsü reddedilir; temeller korunur.
	_v.new_game(9090, false)
	# Temele bir kart ÇIKAR (silme, taşı): yelpazeyi boşaltıp ayrıca kart
	# eklemek desteyi 52'nin dışına taşır ve "kart kaybolmadı" ölçümü
	# oyunun değil testin hatasını gösterirdi.
	var _as = _v.find("0_1")
	for i in 18:
		var p = _v.pile("y%d" % i)
		var idx: int = p.cards.find(_as)
		if idx >= 0:
			p.cards.remove_at(idx)
			break
	_v.pile("f0").cards.append(_as)
	var hak1: bool = _v.yeniden_dagit()
	var hak2: bool = _v.yeniden_dagit()
	var hak3_yok: bool = not _v.yeniden_dagit()
	var temel_korundu: bool = _v.pile("f0").size() == 1
	var kart_kaybolmadi := 0
	for i in 18:
		kart_kaybolmadi += _v.pile("y%d" % i).size()
	var sayi_tutar: bool = kart_kaybolmadi + _v.pile("f0").size() == 52

	# KAZANMA: dört temel dolu.
	_clear()
	var havuz: Array = _v._all.values()
	var i2 := 0
	for fnd in 4:
		for _k in 13:
			_v.pile("f%d" % fnd).cards.append(havuz[i2])
			i2 += 1
	var kazanma: bool = _v.is_won()

	var ok: bool = dagitim and takimli_iner and yanlis_takim_yok and bos_yelpaze_kapali \
		and temel and hak1 and hak2 and hak3_yok and temel_korundu and sayi_tutar and kazanma
	print("[guzellucie] dağıtım=%s takımlı=%s yanlışYok=%s boşKapalı=%s temel=%s hak(1,2,3yok)=%s,%s,%s temelKorundu=%s sayı=%s kazanma=%s -> %s" % [
		str(dagitim), str(takimli_iner), str(yanlis_takim_yok), str(bos_yelpaze_kapali),
		str(temel), str(hak1), str(hak2), str(hak3_yok), str(temel_korundu),
		str(sayi_tutar), str(kazanma), ("PASS" if ok else "FAIL")])
	quit(0 if ok else 1)
	return true

func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
