extends SceneTree
## SES ÇEŞİTLİLİĞİ HAVUZU — dosyalar yüklendi mi, tekrar gerçekten önleniyor mu?
##
## NEDEN BU TEST VAR: "çeşitlilik ekledim" demek kolay, DUYULUR olduğunu
## göstermek başka. İki sessiz kusur mümkün ve ikisi de derleme hatası vermez:
##
##   1. HAVUZ BOŞ KALIR. `_havuz()` olmayan yolu sessizce atlıyor (doğru
##      davranış — eksik varlık oyunu çökertmemeli). Ama yol yanlış yazılırsa
##      havuz tek dosyaya düşer ve hiçbir şey değişmez.
##   2. TEKRAR ÖNLENMEZ. Saf rastgele seçimde dört sesli havuzda arka arkaya
##      aynı dosya %25 ihtimalle gelir; kulak tam o tekrarı yakalar. Çeşitlilik
##      "var" görünür ama duyulmaz.
##
## Ayrıca havuza giren dosyaların KARDEŞ olduğu ffmpeg ile ölçüldü ve ölçüm
## `juice.gd` başında yazılı; bu test o kararın kod tarafını korur.

var _j: Juice
var _f := 0
var _hata: Array[String] = []


func _initialize() -> void:
	_j = Juice.new()
	root.add_child(_j)


func _process(_d: float) -> bool:
	_f += 1
	if _f < 3:
		return false

	_boyut("place", 4)      # en çok çalan ses — en çok çeşitlilik
	_boyut("deal", 4)
	_boyut("flip", 3)
	# Bilerek TEK bırakılanlar: ölçümde kardeş çıkmadılar.
	_boyut("stock", 1)
	_boyut("invalid", 1)
	_boyut("win", 1)

	# Havuzdaki akışların hepsi GERÇEKTEN yüklenmiş olmalı (null yok).
	for kimlik in ["place", "deal", "flip"]:
		for a in (_j._bank.get(kimlik, []) as Array):
			if a == null:
				_hata.append("%s havuzunda null akış var" % kimlik)

	# ── TEKRAR ÖNLENİYOR MU ──────────────────────────────────────────────
	# 200 çalışta arka arkaya aynı indeks HİÇ gelmemeli.
	var onceki := -1
	var tekrar := 0
	var gorulen := {}
	for i in 200:
		_j.play("place", 1.0, -60.0)      # sessize yakın: test kulak için değil
		var s: int = int(_j._son.get("place", -1))
		gorulen[s] = true
		if s == onceki:
			tekrar += 1
		onceki = s
	# BU ÖLÇÜM BOŞ DEĞİL: saf rastgele seçimde dört sesli havuzda ardışık
	# tekrar olasılığı 1/4'tür; 199 fırsatta HİÇ tekrar görmeme olasılığı
	# 0.75^199 ≈ 10^-25. Yani test yalnız tekrar-önleme GERÇEKTEN çalışıyorsa
	# geçebilir — rastgelelik onu kazara geçiremez.
	if tekrar > 0:
		_hata.append("place: 200 çalıştan %d'inde aynı örnek arka arkaya geldi" % tekrar)
	if gorulen.size() < 4:
		_hata.append("place: 200 çalışta yalnız %d farklı örnek kullanıldı (4 olmalı)"
			% gorulen.size())

	if _hata.is_empty():
		print("[juice] PASS · havuzlar dolu, 200 çalışta 0 ardışık tekrar, 4/4 örnek kullanıldı")
		quit(0)
	else:
		for h in _hata:
			print("FAIL: " + h)
		quit(1)
	return true


func _boyut(kimlik: String, beklenen: int) -> void:
	var n: int = (_j._bank.get(kimlik, []) as Array).size()
	if n != beklenen:
		_hata.append("%s havuzu %d dosya, beklenen %d" % [kimlik, n, beklenen])
