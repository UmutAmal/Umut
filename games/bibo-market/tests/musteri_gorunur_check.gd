extends SceneTree
## MÜŞTERİLER GÖRÜNÜYOR MU — HUD onları karartmasın. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Müşteri sırası uzun süre "kadrajın en karanlık yeri" sanıldı ve beş ayrı
## AYDINLATMA denemesi yapıldı (önden omni, spot, nişan düzeltmesi, enerji
## 12→70, motorun ışık sınırı 8→16). Beşi de sonucu değiştirmedi.
##
## Gerçek sebep HUD'du: öğretici şeridi ve görev bloğunun yarı saydam koyu
## plakaları tam müşterilerin üstüne düşüyordu. Ölçüm (`gorunurluk.py`):
##   HUD görünürken  11.065 px · ortalama parlaklık 0,405
##   HUD gizliyken   13.268 px · ortalama parlaklık 0,655
## Şerit tahtanın altına alınınca 12.518 px · 0,601 oldu.
##
## Bu test o kazanımı kalıcı kılar. Biri HUD'a yeni bir satır ekler ya da
## şeridi yukarı taşırsa karakterler yeniden kararır ve test düşer.
##
## ÖLÇÜM YÖNTEMİ — kutuyla DEĞİL fark maskesiyle. Karakterin ekran
## dikdörtgeninin %85'i arka plan; kutuyla ölçmek yanlış teşhisin kaynağıydı.

## EŞİKLER AYNI ORTAMDA ÖLÇÜLDÜ. Pencereli koşu, `gorunurluk.py`'nin telefon
## profilinden farklı sayı verir; eşik aracın sayısına göre değil TESTİN
## kendi ortamına göre kalibre edilir, yoksa kapı yanlış yerde durur.
## Tohum sabitlendikten sonra (üç koşuda ±20 px oynuyor):
##   şerit üstteyken (kusurlu):  11.065 px · 0,405
##   şerit alttayken (düzgün):   12.518 px · 0,601
## Eşikler aradaki boşluğa, iyi tarafa paylı konuldu.
const EN_AZ_PIKSEL := 12000
const EN_AZ_PARLAKLIK := 0.50
const ESIK_FARK := 0.06

var _f := 0
var _m: Node
var _a: Image

func _initialize() -> void:
	# TOHUM SAHNE KURULMADAN ÖNCE. Müşteriler rastgele üretiliyor (14.641
	# kombinasyon) ve boyları ekranda kapladıkları pikseli değiştiriyor:
	# tohumsuz iki koşu 11.299 ve 14.388 px verdi. Kararsız bir kapı,
	# kapısızlıktan kötüdür.
	seed(12345)
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _gizle(g: bool) -> void:
	for n in root.get_tree().get_nodes_in_group("musteri"):
		(n as Node3D).visible = not g

func _process(_d: float) -> bool:
	_f += 1
	# MENÜ KAPATILIR: menü perdesi sahneyi karartır ve ölçüm oyunun değil
	# menünün karesini okur. `perf.gd` ve `cizim.gd` de aynı kancayı kullanıyor.
	if _f == 10:
		for n in root.find_children("*", "Node", true, false):
			if n.has_method("qa_play"):
				n.call("qa_play")
				break
		return false
	if _f < 40:
		return false
	if _f == 40:
		if root.get_tree().get_nodes_in_group("musteri").is_empty():
			print("[musteri_gorunur] HATA: 'musteri' grubu boş — ölçüm yapılamaz")
			quit(1)
			return true
		_a = root.get_texture().get_image()
		_gizle(true)
		return false
	if _f == 46:
		var b := root.get_texture().get_image()
		_gizle(false)
		var n := 0
		var top := 0.0
		for y in _a.get_height():
			for x in _a.get_width():
				var ca := _a.get_pixel(x, y)
				var cb := b.get_pixel(x, y)
				if absf(ca.r-cb.r) + absf(ca.g-cb.g) + absf(ca.b-cb.b) < ESIK_FARK:
					continue
				n += 1
				top += 0.2126*ca.r + 0.7152*ca.g + 0.0722*ca.b
		var ort := top / maxf(n, 1)
		var hata: Array[String] = []
		if n < EN_AZ_PIKSEL:
			hata.append("müşteriler yalnız %d piksel görünüyor — en az %d olmalı (HUD örtüyor olabilir)"
				% [n, EN_AZ_PIKSEL])
		if ort < EN_AZ_PARLAKLIK:
			hata.append("müşterilerin ortalama parlaklığı %.3f — en az %.2f olmalı (yarı saydam koyu plaka üstlerine düşüyor olabilir)"
				% [ort, EN_AZ_PARLAKLIK])
		if hata.is_empty():
			print("[musteri_gorunur] PASS — %d px · ortalama parlaklık %.3f" % [n, ort])
			quit(0)
		else:
			for h in hata:
				print("[musteri_gorunur] HATA: %s" % h)
			quit(1)
		return true
	return false
