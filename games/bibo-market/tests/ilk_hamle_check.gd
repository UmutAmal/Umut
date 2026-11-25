extends SceneTree
## AÇILIŞTA HER ZAMAN EN AZ BİR HAMLE VAR. Exit 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## 2026-08-19'a kadar birleşme için iki eşyanın YAN YANA olması gerekiyordu
## (`_adjacent`, Manhattan mesafesi 1). Açılış tahtası 6 eşyayı 25 hücreye
## rastgele dağıttığı ve her eşyanın zinciri 3'ten rastgele seçildiği için,
## 400.000 denemelik benzetim şunu verdi:
##
##     komşuluk şartı VARKEN → oyunların %49,3'ü SIFIR HAMLEYLE açılıyordu
##
## Yani yeni oyuncuların yarısı, oyunu ilk açtığında yapabileceği hiçbir şey
## bulamıyordu. Tür standardı bunun tam tersi: ilk hamle GARANTİDİR.
##
## Komşuluk şartı kaldırıldı. Garanti artık şansa değil güvercin yuvası
## ilkesine dayanıyor: 6 eşya 3 zincire dağıtılırsa en az ikisi aynı zincirde
## olmak ZORUNDADIR, ve hepsi kademe 0 olduğu için o ikisi birleşebilir.
##
## ── NEDEN TEK BOOT YETMEZ ──────────────────────────────────────────────────
##
## Tek açılış sabit tohumla çalışır ve hep aynı tahtayı verir; %49'luk bir
## kusuru tek örnekle yakalama ihtimali yazı-turadır. Bu yüzden test GERÇEK
## tohumlama yolunu (`spawn_new()`) yüzlerce kez yeniden koşturur.
##
## ── SINIRI ─────────────────────────────────────────────────────────────────
## Bu test "hamle var mı" der, "hamle KOLAY mı" demez. Oyuncunun o hamleyi
## görmesi ayrı bir mesele (öğretici/ipucu) ve burada ölçülmez.

const TUR := 300

var _f := 0
var _m: Node


func _initialize() -> void:
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false
	var hatalar: Array[String] = []
	# 1) GERÇEK AÇILIŞ: oyunun kendi kurduğu tahta hamle içeriyor mu?
	if not bool(_m._any_merge_possible()):
		hatalar.append("gerçek açılış tahtasında hiç birleşme yok")
	# 2) HAMLE SAYACI: oyuncu daha dokunmadan artmış olmamalı.
	if int(_m.moves) != 0:
		hatalar.append("açılışta HAMLE %d — oyuncu henüz dokunmadı" % int(_m.moves))
	# 3) TEKRARLI TOHUMLAMA: aynı yol yüzlerce kez koşturulur.
	var bos := 0
	for tur in TUR:
		for i in _m.grid.size():
			if _m.grid[i] != null:
				(_m.grid[i]["node"] as Node).queue_free()
				_m.grid[i] = null
		for k in 6:
			_m.spawn_new()
		if not bool(_m._any_merge_possible()):
			bos += 1
	if bos > 0:
		hatalar.append("%d/%d tohumlamada hiç hamle yok (garanti bozuldu)" % [bos, TUR])
	# 4) UZAK BİRLEŞME GERÇEKTEN ÇALIŞIYOR MU — kuralın kendisi.
	for i in _m.grid.size():
		if _m.grid[i] != null:
			(_m.grid[i]["node"] as Node).queue_free()
			_m.grid[i] = null
	_m.spawn_at(0, 1, 0)
	_m.spawn_at(24, 1, 0)        # tahtanın iki zıt köşesi
	if not bool(_m._birlesebilir(0, 24)):
		hatalar.append("zıt köşelerdeki aynı ürün birleşemiyor — komşuluk şartı geri gelmiş")
	# 5) FARKLI ZİNCİR HÂLÂ REDDEDİLMELİ — kural gevşetildi, YOK EDİLMEDİ.
	_m.spawn_at(12, 1, 1)
	if bool(_m._birlesebilir(0, 12)):
		hatalar.append("farklı zincirdeki ürünler birleşiyor — kural fazla gevşedi")

	if hatalar.is_empty():
		print("[ilk_hamle] PASS — açılış garantili, %d tohumlamanın hepsinde hamle var" % TUR)
		quit(0)
	else:
		for h in hatalar:
			print("[ilk_hamle] HATA: %s" % h)
		quit(1)
	return true
