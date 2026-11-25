extends SceneTree
## BAŞARISIZLIK REPLİKLERİ — KAP DENETİMİ. Exit 0 = PASS.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR
## ═══════════════════════════════════════════════════════════════════════════
##
## Katalogda 40 replik duruyor ve `tools/qa/icerik.py` "40/40 ✓" diyor. O sayı
## HİÇBİR ŞEY KANITLAMAZ: replik seçimi düşme türüne bağlandı, yani 40 metnin
## oyuncuya ulaşması iki ayrı zincirin sağlam olmasına bağlı —
##
##   `player.son_dusme_turu` → `FAIL_TURLERI.find()` → `FAIL_LINES[ti]` → imleç
##   → `tr()` → `_announce()` → `_big.text`
##
## Bu zincirde üç sessiz kırılma mümkün ve üçü de sayıyı bozmaz:
##
## **1. YANLIŞ KÜMEYE BAĞLANMA.** `FAIL_TURLERI` sırası `dusme_turleri.json`
## kimlikleriyle kaymışsa buzda kayan oyuncuya trambolin repliği gelir. Hiçbir
## sayı bunu göstermez; oyun çalışır, şaka tutmaz.
##
## **2. KÜMENİN İÇİNDE ULAŞILAMAZ REPLİK.** Eski kod `fails % 5` kullanıyordu.
## Bu, tür bazlı bir kapla birleşince kalıcı olarak bazı replikleri atlar: araya
## başka tür girince sayaç kayar ve pratikte hep aynı iki üç metin çıkar. Bu
## deponun "6 dalga tipi hiç çıkmıyordu" hatasının tam şekli — ve o hata da
## "sayı doğru" testinden geçmişti. Bu yüzden burada TÜRLER DÖNÜŞÜMLÜ düşürülür
## (gerçek oyunda olduğu gibi) ve her türün 5 repliğinin de çıktığı sayılır.
##
## **3. ÇEVİRİ HATTINA GİRMEME.** `locale/ui.csv`'ye satır yazmak YETMEZ:
## `.translation` dosyaları içe aktarılmadıkça çalışan oyun anahtarı Türkçe
## döndürür. ÖLÇÜLDÜ (2026-08-22): CSV'de 40 replik vardı, derlenmiş çeviride
## yalnız 5'i — beş dilde de 35 replik Türkçe düşüyordu ve hiçbir statik denetim
## bunu görmüyordu. Bu test çalışan oyunda `tr()` çağırarak ölçer.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN KOD OKUMAK YETMEZ
## ═══════════════════════════════════════════════════════════════════════════
##
## Depo kuralı: "kaynak kodu OKUYAN test, oyunu KOŞTURAN testin yerine geçmez."
## Burada oyun gerçekten açılır, gerçek `player._physics_process()` çağrılır,
## gerçek `failed` sinyali `main._on_fail()`u tetikler ve karar ekrandaki
## `_big.text` etiketinden OKUNUR — yani oyuncunun gördüğü yerden.


const AZAMI_KARAKTER := 42          # HUD şeridine sığması gereken üst sınır
const TUR_SAYISI := 8
const REPLIK_PER_TUR := 5
## Yalnız TÜRKÇEYE ÖZGÜ harfler. ü/ö Almanca'da, ç Fransızca'da meşrudur —
## ölçüt `tools/qa/i18n.py` ile aynı (orada "Türkçe karakter" ölçütü Almanca'da
## 31 sahte bulgu üretmişti).
const TR_OZEL := "ğıİş"
const DILLER := ["en", "de", "es", "fr"]

## ── KALKIŞ FOTOĞRAFI TABLOSU ───────────────────────────────────────────────
## Her tür için, o türü seçtirmesi GEREKEN bağlam. Testin varsayımı burada
## açıkça yazılı: bağlam beklenen türü seçmezse test kırılır. Yani bu tablo
## aynı zamanda `dusme_turleri.json` önceliklerinin kilididir.
##
## Tür seçimi ölüm anında değil KALKIŞTA donan fotoğraftan yapılıyor
## (`player_tumble.gd`: `if not was_air and not is_on_floor()`), çünkü ölüm
## çizgisinde bütün düşüşler birbirine benziyor. Test de bu yüzden fotoğrafı
## kurup oyuncuyu boşluğa bırakır — oyunun kendi yolunun aynısı.
const BAGLAM := {
	"kafa_ustu": {"zemin": "duz", "zipladi": true, "sersem": false,
		"takla": false, "kalkis_vy": 9.5, "hava_sure": 0.7},
	"yuvarlanma": {"zemin": "crumble", "zipladi": false, "sersem": false,
		"takla": false, "kalkis_vy": 0.3, "hava_sure": 0.5},
	"kayma": {"zemin": "ice", "zipladi": false, "sersem": false,
		"takla": false, "kalkis_vy": 0.2, "hava_sure": 0.6},
	"savrulma": {"zemin": "conv", "zipladi": false, "sersem": false,
		"takla": false, "kalkis_vy": 0.4, "hava_sure": 0.6},
	"ucma": {"zemin": "bounce", "zipladi": true, "sersem": false,
		"takla": false, "kalkis_vy": 13.3, "hava_sure": 1.1},
	"carpma": {"zemin": "duz", "zipladi": false, "sersem": true,
		"takla": false, "kalkis_vy": 1.2, "hava_sure": 0.5},
	"takilma": {"zemin": "duz", "zipladi": false, "sersem": false,
		"takla": false, "kalkis_vy": 0.1, "hava_sure": 0.4},
	"takla": {"zemin": "duz", "zipladi": true, "sersem": false,
		"takla": true, "kalkis_vy": 9.5, "hava_sure": 0.9},
}

var _f := 0
var _m: Node
var _hatalar: Array[String] = []
## Duyurulan her repliğin sırası — art arda tekrar buradan ölçülür.
var _dizi: Array[String] = []
## Tür → o türde duyurulan replikler.
var _gorulen: Dictionary = {}
var _uretim_replik := ""
var _uretim_tur := "kayma"
var _uretim_running := true
var _bekleme_baslangic := 0
var _asama := 0
var _en_kucuk_punto := 999
## Erişilebilirlik aşamasında ekranda görülen AYRI replik sayısı. Çeviri
## aşaması sonradan İngilizce metinler de duyurduğu için sayı orada
## şişerdi; karar anındaki değer burada dondurulur.
var _ekranda := 0
var _dusus_sayisi := 0


func _initialize() -> void:
	_wipe_save()
	_m = load("res://scenes/Main.tscn").instantiate()
	root.add_child(_m)


## ── OYUNCUYU HAVAYA AL ─────────────────────────────────────────────────────
## Kalkış fotoğrafı YALNIZ zeminden ayrılan karede yeniden çekilir
## (`if not was_air and not is_on_floor()`). Oyuncu zeminde dururken düşüş
## kurarsak fotoğraf üstümüze yazılır ve kurduğumuz bağlam kaybolur —
## `zipladi` her seferinde `false` gelir, "kafa üstü" sessizce "takılma"ya
## dönerdi. Bir kere havaya alınca sonraki tüm kareler `was_air == true`
## olur ve bağlam korunur. (Motorun konvansiyonunu varsayma: tüketen kodu oku.)
func _hava_al() -> void:
	var p = _m.player
	p.set("_dead", false)
	p.set("_done", false)
	p.set("running", true)
	p.global_position = Vector3(40.0, -3.0, 0.0)   # ölüm eşiği -6.0, henüz ölmez
	p._physics_process(0.016)
	if p.is_on_floor():
		_hatalar.append("oyuncu boşlukta hâlâ zeminde görünüyor — bağlam kurulamaz")


## ── TEK DÜŞÜŞ ──────────────────────────────────────────────────────────────
## Oyuncuyu verilen türe uygun kalkış fotoğrafıyla ölüm çizgisinin altına
## bırakır ve GERÇEK `_physics_process` çağrısıyla düşüşü tetikler. Dönen
## değer ekrandaki duyuru metnidir — yani oyuncunun gördüğü şey.
func _dusur(tur: String) -> String:
	var p = _m.player
	var b: Dictionary = (BAGLAM[tur] as Dictionary).duplicate(true)
	# Kalkış fotoğrafını hem doğrudan hem de onu ÜRETEN alanlar üzerinden
	# kurarız: fotoğraf herhangi bir sebeple yeniden çekilse bile bağlam aynı
	# kalsın. (Testin kurulumu üretimin yapmadığı bir şey yapmamalı.)
	p.set("_flipping", bool(b.get("takla", false)))
	p.set("_stun", 0.5 if bool(b.get("sersem", false)) else 0.0)
	p.set("hit_cooldown", 0.0)
	p.set("_son_zemin", String(b.get("zemin", "duz")))
	p.set("_hava_t", float(b.get("hava_sure", 0.5)))
	p.set("_kalkis", b)
	p.set("_dead", false)
	p.set("_done", false)
	p.set("running", true)
	p.global_position = Vector3(40.0, -7.0, 0.0)
	var once: int = _m.fails
	p._physics_process(0.016)
	if _m.fails != once + 1:
		_hatalar.append("'%s': düşüş başarısızlık olarak sayılmadı" % tur)
	var secilen := String(p.son_dusme_turu)
	if secilen != tur:
		_hatalar.append("'%s' bağlamı '%s' türünü seçti — öncelik tablosu kaymış" % [tur, secilen])
	var metin := String(_m._big.text)
	if metin.strip_edges() == "":
		_hatalar.append("'%s': düşüşte hiçbir replik duyurulmadı" % tur)
	_dizi.append(metin)
	return metin


func _process(_d: float) -> bool:
	_f += 1
	if _f < 12:
		return false

	# ── AŞAMA 0: ÜRETİM YOLU ───────────────────────────────────────────────
	# İlk düşüş, `dusus_gosteri_ms` ÜRETİM DEĞERİYLE (650 ms) yapılır. Sonraki
	# 40 düşüş hız için gösteriyi kapatacak; kapatılmış yol üretimin yolu
	# DEĞİLDİR, o yüzden en az bir kez gerçek ayarla geçilir. Aksi hâlde
	# "testin kurulumu üretimin yapmadığı bir şeyi yapıyor" tuzağına düşerdi.
	if _asama == 0:
		if float(_m.player.dusus_gosteri_ms) <= 0.0:
			_hatalar.append("gösteri süresi 0 — üretim yolu sınanamıyor")
		_hava_al()
		_uretim_replik = _dusur(_uretim_tur)
		# Gösteri açıkken oyuncu ANINDA ışınlanmaz: koşma durur, yeniden doğuş
		# zamanlayıcıya kalır. Bunu ölçmek, üretim yolunun gerçekten
		# çalıştığının kanıtı.
		_uretim_running = bool(_m.player.running)
		_bekleme_baslangic = Time.get_ticks_msec()
		_asama = 1
		return false

	# ── AŞAMA 1: YENİDEN DOĞUŞU BEKLE ──────────────────────────────────────
	# Gerçek zamanda beklenir (`Time.get_ticks_msec`): gösteri sırasında
	# `Engine.time_scale` 0.35'e iniyor, kare deltası ölçekli geliyor.
	if _asama == 1:
		if bool(_m.player.running):
			Engine.time_scale = 1.0
			_asama = 2
		elif Time.get_ticks_msec() - _bekleme_baslangic > 4000:
			_hatalar.append("gösteri sonrası yeniden doğuş 4 s içinde gelmedi")
			Engine.time_scale = 1.0
			_asama = 2
		return false

	# Buradan sonrası tek karede biter: her düşüş eşzamanlı bir zincir.
	_m.player.dusus_gosteri_ms = 0.0

	_katalog_denetimi()
	_erisebilirlik_denetimi()
	_hud_sigma_denetimi()
	_ceviri_denetimi()

	if _hatalar.is_empty():
		print("[replik] PASS — %d düşüş · %d/%d ayrı replik ekranda · üretim yolu tamam · en küçük punto %d · %d dilde çeviri"
			% [_dusus_sayisi, _ekranda, TUR_SAYISI * REPLIK_PER_TUR,
				_en_kucuk_punto, DILLER.size()])
		quit(0)
	else:
		for h in _hatalar:
			print("[replik] HATA: %s" % h)
		quit(1)
	return true


## ── 1) KATALOG SAĞLIĞI ─────────────────────────────────────────────────────
func _katalog_denetimi() -> void:
	var turler: Array = _m.FAIL_TURLERI
	var kumeler: Array = _m.FAIL_LINES
	if turler.size() != TUR_SAYISI:
		_hatalar.append("%d tür adı — %d olmalı" % [turler.size(), TUR_SAYISI])
	if kumeler.size() != turler.size():
		_hatalar.append("tür sayısı %d ama küme sayısı %d — biri diğerine kaymış"
			% [turler.size(), kumeler.size()])

	# Tür adları `dusme_turleri.json` kimlikleriyle BİREBİR eşleşmeli. Kaymış
	# bir ad sessizce yanlış kümeyi seçtirir ve hiçbir sayı bunu göstermez.
	var f := FileAccess.open("res://data/content/dusme_turleri.json", FileAccess.READ)
	if f == null:
		_hatalar.append("dusme_turleri.json okunamadı")
	else:
		var v = JSON.parse_string(f.get_as_text())
		f.close()
		var veri: Array = (v as Dictionary).get("turler", []) if v is Dictionary else []
		var json_idler: Array[String] = []
		for t in veri:
			json_idler.append(String((t as Dictionary).get("id", "")))
		for id in json_idler:
			if not turler.has(id):
				_hatalar.append("'%s' türü veride var, replik tablosunda YOK — o düşüşe replik yazılmamış" % id)
		for ad in turler:
			if not json_idler.has(String(ad)):
				_hatalar.append("'%s' replik tablosunda var, veride YOK — ölü küme" % String(ad))

	var tum: Array[String] = []
	for i in range(kumeler.size()):
		var kume: Array = kumeler[i]
		var tur_adi := String(turler[i]) if i < turler.size() else "?"
		if kume.size() != REPLIK_PER_TUR:
			_hatalar.append("'%s' kümesinde %d replik — %d olmalı" % [tur_adi, kume.size(), REPLIK_PER_TUR])
		for r in kume:
			var s := String(r)
			tum.append(s)
			if s.length() > AZAMI_KARAKTER:
				_hatalar.append("'%s' repliği %d karakter (en fazla %d): %s"
					% [tur_adi, s.length(), AZAMI_KARAKTER, s])
			if s.strip_edges() == "":
				_hatalar.append("'%s' kümesinde boş replik" % tur_adi)
	if tum.size() != TUR_SAYISI * REPLIK_PER_TUR:
		_hatalar.append("katalogda %d replik — %d olmalı" % [tum.size(), TUR_SAYISI * REPLIK_PER_TUR])
	# Yinelenen metin: `_son_replik` kilidi ancak iki türde AYNI metin varsa
	# devreye girer. Katalog tekilse o kilit boşta durur — ve boşta duran bir
	# kilit yanlış güven verir. Tekilliği burada ölçüp kilidi dürüstçe
	# "yedek" olarak bırakıyoruz.
	if _benzersiz(tum).size() != tum.size():
		_hatalar.append("katalogda yinelenen replik var — kopyala-yapıştır")

	# Seçim DETERMİNİSTİK olmalı (görsel regresyon + bot tekrarı).
	var kaynak := FileAccess.get_file_as_string("res://scripts/main.gd")
	var i0 := kaynak.find("func _fail_replik()")
	if i0 < 0:
		_hatalar.append("_fail_replik() bulunamadı — replik seçimi kaldırılmış")
	else:
		var govde := kaynak.substr(i0, 900)
		for yasak in ["randf", "randi", "pick_random", "shuffle"]:
			if govde.contains(yasak):
				_hatalar.append("replik seçiminde rastgelelik var (%s)" % yasak)


## ── 2) ERİŞİLEBİLİRLİK — TESTİN ÇEKİRDEĞİ ──────────────────────────────────
##
## Türler DÖNÜŞÜMLÜ düşürülür (tur1, tur2, … tur8, tur1, …) — gerçek oyunda
## düşüşler tek tür hâlinde gelmez. Düz sırayla denemek `fails % 5` hatasını
## GİZLERDİ: peş peşe beş kayma yapan bir test, imleç türe göre tutulmasa bile
## beş ayrı replik görürdü. Araya başka tür girmesi, imlecin gerçekten TÜR
## BAŞINA tutulduğunu zorlayan tek düzendir.
func _erisebilirlik_denetimi() -> void:
	# Aşama 1 boyunca gerçek fizik işledi ve oyuncu yeniden doğup zemine indi;
	# bağlamın korunması için tekrar havaya alınır.
	_hava_al()
	var turler: Array = _m.FAIL_TURLERI
	var kumeler: Array = _m.FAIL_LINES
	for tur in turler:
		_gorulen[String(tur)] = []
	# Aşama 0'daki üretim düşüşü de sayılır: imleç oradan devam eder.
	if _uretim_replik != "":
		(_gorulen[_uretim_tur] as Array).append(_uretim_replik)

	for _tur_no in REPLIK_PER_TUR:
		for tur in turler:
			var metin := _dusur(String(tur))
			(_gorulen[String(tur)] as Array).append(metin)

	for i in range(turler.size()):
		var tur := String(turler[i])
		var kume: Array = kumeler[i]
		var goruldu: Array = _gorulen[tur]
		# a) Duyurulan her replik BU TÜRE ait mi?
		for metin in goruldu:
			if not kume.has(metin):
				_hatalar.append("'%s' düşüşünde başka türün repliği çıktı: %s" % [tur, metin])
		# b) Kümenin BEŞİ DE çıktı mı? (imleç dönüşümlüyken de ilerliyor mu)
		var eksik: Array[String] = []
		for r in kume:
			if not goruldu.has(String(r)):
				eksik.append(String(r))
		if not eksik.is_empty():
			_hatalar.append("'%s': %d/%d replik hiç çıkmadı → %s"
				% [tur, eksik.size(), kume.size(), ", ".join(eksik)])

	# c) Aynı replik ART ARDA gelmemeli.
	for i in range(1, _dizi.size()):
		if _dizi[i] == _dizi[i - 1] and _dizi[i] != "":
			_hatalar.append("%d. düşüşte replik tekrarladı: %s" % [i + 1, _dizi[i]])

	# d) Katalogun TAMAMI oyuncuya ulaştı mı? Asıl bitirme koşulu bu satır.
	_ekranda = _benzersiz(_dizi).size()
	_dusus_sayisi = _dizi.size()
	if _ekranda != TUR_SAYISI * REPLIK_PER_TUR:
		_hatalar.append("oyun içinde yalnız %d ayrı replik göründü — katalog %d"
			% [_ekranda, TUR_SAYISI * REPLIK_PER_TUR])

	# e) Üretim yolu gerçekten üretim gibi davrandı mı?
	if _uretim_running:
		_hatalar.append("gösteri açıkken oyuncu düşüşte durmadı — üretim yolu sınanmamış")


## ── 3) HUD'A SIĞMA — KARAKTERLE DEĞİL, YAZI TİPİYLE ÖLÇÜLÜR ────────────────
## "42 karakter" bir vekil ölçüttür; gerçek ölçüt piksel genişliği ve çeviriler
## Türkçeden uzun olabiliyor (ölçüldü: en uzun Fransızca satır 43 karakter).
## Bu yüzden oyunun kendi punto küçültme yordamı çağrılır ve sonuç ÖLÇÜLÜR.
func _hud_sigma_denetimi() -> void:
	var yazi: Font = _m._big.get_theme_font("font")
	if yazi == null:
		_hatalar.append("duyuru etiketinin yazı tipi yok — sığma ölçülemedi")
		return
	var genislik: float = float(_m._duyuru_genislik)
	for kume in _m.FAIL_LINES:
		for r in kume:
			for dil in (DILLER + ["tr"]):
				TranslationServer.set_locale(dil)
				var metin: String = _m.tr(String(r))
				var punto: int = _m._duyuru_puntosu(metin)
				_en_kucuk_punto = mini(_en_kucuk_punto, punto)
				var px: float = yazi.get_string_size(
					metin, HORIZONTAL_ALIGNMENT_LEFT, -1, punto).x
				if px > genislik:
					_hatalar.append("[%s] HUD'a sığmıyor (%.0f > %.0f px, punto %d): %s"
						% [dil, px, genislik, punto, metin])
	TranslationServer.set_locale("tr")


## ── 4) ÇEVİRİ HATTI — ÇALIŞAN OYUNDA ───────────────────────────────────────
## CSV'ye yazmak yetmez; `.translation` içe aktarılmadıysa `tr()` anahtarı
## aynen döndürür ve oyun beş dilde Türkçe konuşur. Ölçüt `tools/qa/i18n.py`
## ile aynı: metinde TÜRKÇEYE ÖZGÜ harf kalmışsa sızıntı var.
##
## NOT: `tools/qa/i18n.py` TARGETS listesinde bibo-tumble YOK — o araç bu oyunu
## hiç açmıyor, yani orada alınacak "PASS" boş bir ölçüttür. Kapsam dışı
## denetim, olmayan denetimdir; bu yüzden ölçüm buraya taşındı.
func _ceviri_denetimi() -> void:
	for dil in DILLER:
		TranslationServer.set_locale(dil)
		var cevrilmeyen := 0
		var sizan := 0
		var ornek := ""
		for kume in _m.FAIL_LINES:
			for r in kume:
				var anahtar := String(r)
				var metin: String = _m.tr(anahtar)
				if metin == anahtar:
					cevrilmeyen += 1
					if ornek == "":
						ornek = anahtar
					continue
				for c in TR_OZEL:
					if metin.contains(c):
						sizan += 1
						break
		if cevrilmeyen > 0:
			_hatalar.append("[%s] %d replik çevrilmedi (ör. '%s') — CSV yazılmış ama "
				% [dil, cevrilmeyen, ornek] + ".translation içe aktarılmamış olabilir")
		if sizan > 0:
			_hatalar.append("[%s] %d çeviride Türkçeye özgü harf kaldı" % [dil, sizan])

	# GERÇEK DÜŞÜŞTE de çevrilmiş metin mi görünüyor? Sözlükte karşılığın
	# olması yetmez — `_announce` çağrısı `tr()`den geçmiyorsa ekranda yine
	# Türkçe görünür ve sözlük denetimi bunu göremez.
	TranslationServer.set_locale("en")
	var turler: Array = _m.FAIL_TURLERI
	var kumeler: Array = _m.FAIL_LINES
	for i in range(turler.size()):
		var tur := String(turler[i])
		var metin := _dusur(tur)
		var beklenen: Array[String] = []
		for r in kumeler[i]:
			beklenen.append(_m.tr(String(r)))
		if not beklenen.has(metin):
			_hatalar.append("[en] '%s' düşüşünde ekranda '%s' — İngilizce karşılığı değil"
				% [tur, metin])
	TranslationServer.set_locale("tr")


func _benzersiz(a: Array) -> Array:
	var g: Dictionary = {}
	for x in a:
		if String(x) != "":
			g[String(x)] = true
	return g.keys()


## TESTİ İDEMPOTENT YAP — kendi ön koşulunu kur.
## Kayıt kalıcıdır; silinmezse ardışık koşularda biriken durumla karşılaşılır.
func _wipe_save() -> void:
	var d := DirAccess.open("user://")
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".save"):
			d.remove(f)
