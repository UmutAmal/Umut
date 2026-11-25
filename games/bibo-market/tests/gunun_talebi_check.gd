extends SceneTree
## M2 — GÜNÜN TALEBİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — BİR TASARIMI ÇÜRÜTEN ÖLÇÜMÜN KALICI HÂLİ
## ═══════════════════════════════════════════════════════════════════════════
##
## GDD'nin ilk M2 tasarımı "üç rakip sipariş, farklı zincir, farklı vade"
## diyordu. `tools/qa/denge.py` ile ölçüldü ve çürüdü: üç sipariş üç ayrı
## zincirdeyse üç ayrı jeneratör besler, rekabet etmezler. Süresiz ve beş
## zincirli hâlde ÜÇ farklı oynama politikası da siparişlerin **%100'ünü**
## teslim ediyordu — politikalar arası yayılım 0,0 puan, yani hiç karar yok.
##
## Havuz tek zincire indirilip sabır 300 hamleye çekilince yayılım 9,1 puana
## çıktı (1.500 oturum). Bu test o yapıyı korur: biri ileride siparişleri
## yeniden farklı zincirlere dağıtır ya da sabrı kaldırırsa test düşer.

var _f := 0
var _m: Node
var _hatalar: Array[String] = []

func _initialize() -> void:
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false

	# ── 1) ÜÇ MÜŞTERİ DE GÜNÜN TALEBİNİ İSTİYOR ────────────────────────────
	var talep: int = int(_m._gunun_talebi())
	if not (_m._aktif as Array).has(talep):
		_hatalar.append("günün talebi (%d) aktif zincirlerde değil: %s"
			% [talep, str(_m._aktif)])
	for slot in (_m.customers as Array).size():
		var c = _m.customers[slot]
		if c == null:
			_hatalar.append("müşteri %d yok" % slot)
			continue
		for it in c["items"]:
			if int(it["chain"]) != talep:
				_hatalar.append("müşteri %d zincir %d istiyor — günün talebi %d; siparişler AYNI zinciri paylaşmalı"
					% [slot, int(it["chain"]), talep])

	# ── 2) TALEP GÜNE GÖRE DÖNÜYOR ─────────────────────────────────────────
	var gorulen: Dictionary = {}
	var d0: int = int(_m.day)
	for g in 10:
		_m.day = d0 + g
		gorulen[int(_m._gunun_talebi())] = true
	_m.day = d0
	if gorulen.size() < 2:
		_hatalar.append("talep dönmüyor: 10 günde yalnız %d zincir istendi" % gorulen.size())

	# ── 3) SABIR HAMLEYLE AZALIYOR VE BİTİNCE MÜŞTERİ DEĞİŞİYOR ────────────
	var c0 = _m.customers[0]
	var s0: int = int(c0.get("sabir", -1))
	if s0 <= 0:
		_hatalar.append("müşteri sabırsız doğdu (%d)" % s0)
	_m._hamle()
	if int(_m.customers[0].get("sabir", -1)) != s0 - 1:
		_hatalar.append("sabır hamleyle azalmıyor: %d → %d"
			% [s0, int(_m.customers[0].get("sabir", -1))])
	# sabrı bitir: müşteri değişmeli
	_m.customers[0]["sabir"] = 1
	var eski_node = _m.customers[0]["node"]
	_m._hamle()
	if _m.customers[0] == null:
		_hatalar.append("sabrı biten müşterinin yerine yenisi gelmedi")
	elif _m.customers[0]["node"] == eski_node:
		_hatalar.append("sabrı biten müşteri AYNI kaldı — ayrılma çalışmıyor")
	elif int(_m.customers[0].get("sabir", 0)) < int(_m.MUSTERI_SABRI):
		_hatalar.append("yeni müşteri tam sabırla gelmedi: %d" % int(_m.customers[0]["sabir"]))

	# ── 4) HAMLE TEK GİRİŞ NOKTASINDAN GEÇİYOR ─────────────────────────────
	# `moves += 1` doğrudan yazılırsa sabır sayılmaz ve mekanik sessizce ölür.
	# Tek meşru yer `_hamle()`'nin gövdesi; başka her yer sabrı atlar.
	var kaynak := FileAccess.get_file_as_string("res://scripts/main.gd")
	var son_func := ""
	var disarida := 0
	var icerde := 0
	for satir in kaynak.split("\n"):
		var kirp := satir.strip_edges()
		if kirp.begins_with("func "):
			son_func = kirp.substr(5).split("(")[0]
		elif kirp == "moves += 1":
			if son_func == "_hamle":
				icerde += 1
			else:
				disarida += 1
	if disarida > 0:
		_hatalar.append("%d yerde `_hamle()` DIŞINDA `moves += 1` var — sabır sayılmaz" % disarida)
	if icerde != 1:
		_hatalar.append("`_hamle()` içinde %d kez `moves += 1` — tam olarak 1 olmalı" % icerde)

	if _hatalar.is_empty():
		print("[gunun_talebi] PASS — talep zinciri %d · sabır %d hamle · 10 günde %d farklı talep"
			% [talep, int(_m.MUSTERI_SABRI), gorulen.size()])
		quit(0)
	else:
		for h in _hatalar:
			print("[gunun_talebi] HATA: %s" % h)
		quit(1)
	return true
