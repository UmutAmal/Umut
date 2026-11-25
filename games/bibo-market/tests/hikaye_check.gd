extends SceneTree
## HİKÂYE İLERLEMESİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — SESSİZ BİR TAŞMA HATASI
## ═══════════════════════════════════════════════════════════════════════════
##
## İlerleme eskiden bit maskesiyle tutuluyordu: `mask & (1 << ch)`.
## 20 bölümde kusursuz çalışır. Hedef **160 bölüm**; `1 << 159` 64 bitlik tam
## sayıyı TAŞIRIR. Sonuç ekranda hata olarak görünmez — yalnız hikâye bozulur:
## 63. bölümden sonrası ya hiç açılmaz ya her gün yeniden açılır.
##
## Bu hatanın en kötü yanı, bölümler YAZILANA KADAR ORTAYA ÇIKMAMASI.
## 140 bölüm yazıldıktan sonra fark edilseydi, sebebi aramak günler alırdı.
##
## Maske sayaçla değişti. Bu test sayacın 63'ün ötesinde çalıştığını
## bölümler yazılmadan ÖNCE kanıtlar: 200 sentetik bölümle sınar.

var _f := 0
var _m: Node
var _hatalar: Array[String] = []

func _initialize() -> void:
	_kaydi_sil()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)

func _kaydi_sil() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)

func _process(_d: float) -> bool:
	_f += 1
	if _f < 8:
		return false
	var sb := root.get_node("/root/SaveBus")

	# ── 1) GERÇEK VERİ SAĞLAM MI ───────────────────────────────────────────
	if _m.STORY.size() < 20:
		_hatalar.append("hikaye.json'dan %d bölüm yüklendi — en az 20 olmalı"
			% _m.STORY.size())
	for i in _m.STORY.size():
		var h: Dictionary = _m.STORY[i]
		if String(h.get("t", "")).strip_edges() == "":
			_hatalar.append("bölüm %d başlıksız" % i)
		var l: Array = h.get("l", [])
		if l.is_empty():
			_hatalar.append("bölüm %d ('%s') satırsız" % [i, String(h.get("t", ""))])
		for satir in l:
			if String(satir).strip_edges() == "":
				_hatalar.append("bölüm %d'de boş satır var" % i)
				break

	# ── 2) ASIL SINAV — 63'ÜN ÖTESİ ────────────────────────────────────────
	# 200 sentetik bölüm kur. Maske modeli burada kesin çökerdi.
	var sentetik: Array = []
	for i2 in 200:
		sentetik.append({"bolge": i2 / 25, "sira": i2,
			"t": "SINAV %d" % i2, "l": ["satır"]})
	_m.STORY = sentetik
	_m.bolge = 0
	sb.set_value("hikaye_ilerleme", 0)
	sb.set_value("hikaye_gun", -1)

	var acilan := 0
	var son_baslik := ""
	for gun in range(1, 260):
		_m.day = gun
		if _m._story_layer:
			_m._story_layer.queue_free()
			_m._story_layer = null
		_m.maybe_show_story()
		if _m._story_layer != null:
			acilan += 1
			son_baslik = "SINAV %d" % (int(sb.get_value("hikaye_ilerleme", 0)) - 1)
	if _m._story_layer:
		_m._story_layer.queue_free()
		_m._story_layer = null

	# 200 bölümün HEPSİ açılabilmeli.
	if acilan != 200:
		_hatalar.append("200 bölümden yalnız %d açıldı — 63'ten sonra taşma var" % acilan)
	if son_baslik != "SINAV 199":
		_hatalar.append("son açılan bölüm '%s' — 'SINAV 199' olmalıydı" % son_baslik)

	# ── 3) GÜNDE EN ÇOK BİR BÖLÜM ──────────────────────────────────────────
	sb.set_value("hikaye_ilerleme", 0)
	sb.set_value("hikaye_gun", -1)
	_m.day = 5
	_m.maybe_show_story()
	var once := int(sb.get_value("hikaye_ilerleme", 0))
	if _m._story_layer:
		_m._story_layer.queue_free()
		_m._story_layer = null
	_m.maybe_show_story()          # aynı gün ikinci çağrı
	if int(sb.get_value("hikaye_ilerleme", 0)) != once:
		_hatalar.append("aynı günde ikinci bölüm açıldı — günde bir olmalı")
	if _m._story_layer != null:
		_hatalar.append("aynı günde ikinci panel açıldı")
		_m._story_layer.queue_free()
		_m._story_layer = null

	# ── 4) KAPSAMA — OYUNCU KAÇ BÖLÜM GÖRÜYOR ──────────────────────────────
	#
	# GENİŞLEMENİN EN SİNSİ BAŞARISIZLIĞI BURADA ÖLÇÜLÜR.
	# 160 bölüm yazmak yetmez; oyuncunun onlara ULAŞMASI gerekir. İlk
	# takvimde sekiz bölge 43 günde açılıyordu ve bölge hikâyeyi geçtiği için
	# oyuncu ~45 bölüm görüp kalan 115'i hiç görmüyordu. İçerik sayacı "160"
	# der, oyuncu 45 görür. Sayı hedefi tutar, iş tutmaz.
	#
	# Bu ölçüt gerçek veriyle, gerçek takvimle, gün gün oynayarak sayar.
	_m._hikaye_yukle()
	var toplam: int = (_m.STORY as Array).size()
	sb.set_value("hikaye_ilerleme", 0)
	sb.set_value("hikaye_gun", -1)
	_m.bolge = 0
	var gorulen := 0
	var son_bolge := 0
	for gun in range(1, 400):
		_m.day = gun
		_m.bolge = int(_m._gunun_bolgesi())
		son_bolge = maxi(son_bolge, _m.bolge)
		if _m._story_layer:
			_m._story_layer.queue_free()
			_m._story_layer = null
		_m.maybe_show_story()
		if _m._story_layer != null:
			gorulen += 1
	if _m._story_layer:
		_m._story_layer.queue_free()
		_m._story_layer = null
	if gorulen < toplam:
		_hatalar.append("400 günde %d/%d bölüm görülebildi — %d bölüm oyuncuya HİÇ ulaşmıyor"
			% [gorulen, toplam, toplam - gorulen])
	if son_bolge < 7:
		_hatalar.append("400 günde son bölgeye ulaşılmadı: %d" % son_bolge)
	# Her bölgenin bölümleri gerçekten okunabilmeli.
	var bolge_sayilari: Dictionary = {}
	for h in _m.STORY:
		var bb := int((h as Dictionary).get("bolge", 0))
		bolge_sayilari[bb] = int(bolge_sayilari.get(bb, 0)) + 1
	for bb2 in bolge_sayilari.keys():
		if int(bolge_sayilari[bb2]) < 5:
			_hatalar.append("bölge %d yalnız %d bölüm taşıyor" % [int(bb2), int(bolge_sayilari[bb2])])

	# ── 5) SINIR DIŞI ÇÖKMÜYOR ─────────────────────────────────────────────
	_m.show_story(-1)
	_m.show_story(99999)
	if _m._story_layer != null:
		_hatalar.append("sınır dışı bölüm indeksi panel açtı")
		_m._story_layer.queue_free()
		_m._story_layer = null

	if _hatalar.is_empty():
		print("[hikaye] PASS — %d bölüm · 200 sentetik (63 sınırı yok) · günde bir · KAPSAMA %d/%d bölüm, son bölge %d"
			% [_hikaye_sayisi(), gorulen, toplam, son_bolge])
		quit(0)
	else:
		for h in _hatalar:
			print("[hikaye] HATA: %s" % h)
		quit(1)
	return true

func _hikaye_sayisi() -> int:
	var f := FileAccess.open("res://data/content/hikaye.json", FileAccess.READ)
	if f == null:
		return 0
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	return (v as Array).size() if v is Array else 0
