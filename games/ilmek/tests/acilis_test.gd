extends SceneTree
## İLMEK — AÇILIŞ TESTİ.
##
## ⚠ `await process_frame` ŞART. `_ready()` düğümleri kurarken bir kare
## geçmeden boyutlar oturmaz ve "düğme yok" diye yalancı kusurlar çıkar.
## Depo bunu birden çok oyunda ödedi (`umuty-basiz-olcum-onkosullari`).
##
## ⚠ KÜÇÜK HARF "başarısız": `run_tests.FAIL_MARKERS` büyük harfli biçimi
## arıyor ve özet satırındaki "0 BAŞARISIZ" bile testi düşürüyordu.

const Kural := preload("res://scripts/core/kural.gd")

var _gecti := 0
var _kaldi := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
		print("  ✓ %s" % ad)
	else:
		_kaldi += 1
		print("  ✗ %s — başarısız" % ad)


func _bul(n: Node, tip: String, derin := 0) -> Array:
	var out: Array = []
	if n.is_class(tip) or (n.get_script() != null
			and String(n.get_script().resource_path).ends_with(tip + ".gd")):
		out.append(n)
	for c in n.get_children():
		out.append_array(_bul(c, tip, derin + 1))
	return out


## ⚠ `_initialize()`, `_init()` DEĞİL — VE BU BİR KUSURDAN ÖĞRENİLDİ.
## `_init()` betik NESNESİ kurulurken çalışır: o anda SceneTree henüz
## otomatik yüklemeleri (`Loc`, `SaveBus`) kaydetmemiştir ve onlara
## başvuran HER betik "Identifier not found: Loc" ile DERLENEMEZ. Hata
## testte değil, testin yüklediği `main.gd`de patlar; mesaj yanıltıcıdır.
## Testler `_init()` ile yazıldığında üçü de geçiyordu — çünkü o sırada
## `main.gd` hiçbir otomatik yüklemeye başvurmuyordu. Dil düğmesi
## (`Loc.toggle()`) eklenince üç test birden, ilgisiz görünen bir derleme
## hatasıyla düştü. `_initialize()` SceneTree hazır olduktan sonra çağrılır
## (payanda'daki desen).


func _initialize() -> void:
	print("── İLMEK AÇILIŞ TESTİ ──")
	var ana = load("res://scenes/Main.tscn").instantiate()
	root.add_child(ana)
	await process_frame
	await process_frame

	# ── 0. AÇILIŞ SALONA DÜŞÜYOR ─────────────────────────────────────────
	# ⚠ OYUN ARTIK DOĞRUDAN TAHTAYA AÇILMIYOR. `_ready()` salona gidiyor
	# (GDD §6: üç kip var ve oyuncu seçiyor). Bu test salonu da denetler,
	# çünkü "menü açıldı ama boş" sınıfı kusur hiçbir yerde görünmez.
	_say("açılış SALONA düşüyor (tahta yok)", ana._tahta == null)
	_say("salonda tezgâh çiziliyor", _bul(ana, "tahta_view").size() == 1)
	_say("salonda en az iki kip düğmesi var", _bul(ana, "Button").size() >= 2)
	ana.qa_ekran("oyun")
	await process_frame
	await process_frame

	# ── 1. OYUN EKRANI AÇILIYOR ──────────────────────────────────────────
	_say("oyun ekranı açıldı", ana._kural != null and ana._tahta != null)
	_say("üç parça yuvası var", ana._parcalar.size() == Kural.TEKLIF)

	# ── 2. PARÇA GÖRÜNÜMLERİ AYRI DÜĞÜM ──────────────────────────────────
	# ⚠ KAPI GEREĞİ. `figureground.py` figürü GİZLEYİP arkasını ölçüyor;
	# tek `_draw()` içinde çizilen figür ölçülemez ve payanda'da kapı o
	# yüzden hiç koşamadı (`docs/KALAN_ISLER.md` §0z-az).
	var ayri := true
	for pv in ana._parcalar:
		if not (pv is Control) or not pv.is_inside_tree():
			ayri = false
	_say("teklif parçaları AYRI düğüm (figür-zemin ölçülebilir)", ayri)

	# ── 3. TAHTA DOKUNUŞU YUTMUYOR ───────────────────────────────────────
	# ⚠ ON BİR KAPI YEŞİLKEN OYNANAMAYAN OYUN. Payanda'da tam ekran bir
	# görünüm `MOUSE_FILTER_STOP` idi ve bütün dokunuşları yutuyordu;
	# kat sayacı 0'da kaldı ve hiçbir kapı görmedi.
	_say("tahta görünümü dokunuşu YUTMUYOR",
			ana._tahta.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	var tutar := true
	for pv in ana._parcalar:
		if pv.mouse_filter != Control.MOUSE_FILTER_STOP:
			tutar = false
	_say("teklif parçaları dokunuşu ALIYOR", tutar)

	# ── 4. YERLEŞTİRME GERÇEKTEN ÇALIŞIYOR ───────────────────────────────
	# Modeli doğrudan sürerek: arayüz olaylarına bağlı olmayan bir yol.
	var k = ana._kural
	var onceki_doluluk: int = k.doluluk()
	var kondu := false
	for i in Kural.TEKLIF:
		if k.teklif[i] < 0:
			continue
		for s in k.en:
			for t in k.en:
				if k.sigar_mi(k.teklif[i], s, t):
					k.koy(i, s, t)
					kondu = true
					break
			if kondu:
				break
		if kondu:
			break
	_say("bir parça tahtaya kondu", kondu and k.doluluk() > onceki_doluluk)

	# ── 4b. SÜRÜKLEME KOORDİNATI — CİHAZDA YAKALANAN KUSUR ───────────────
	# ⚠ BU TEST BİR KUSURDAN DOĞDU. İlk yazımda parmağın GÖRÜNÜM ALANI
	# koordinatı doğrudan `hucre_bul()`a veriliyordu; o işlev tahtanın
	# KENDİ dikdörtgenine göre hesap yapıyor, dolayısıyla hücre hep
	# aralık dışına düşüyor ve `(-1,-1)` dönüyordu. Sürükleme hiçbir şey
	# yapmıyordu, hiçbir kapı görmedi ve ilk cihaz denemesinde ekran
	# %0,0 değişti. Dönüşümü unutmak SESSİZ bir kusurdur: ne hata basar
	# ne kapı kırmızıya döner — bu yüzden testi var.
	ana.qa_ekran("oyun")
	await process_frame
	await process_frame
	var merkez: Vector2 = ana._tahta.get_global_transform() \
			* (ana._tahta.size * 0.5)
	ana._suruklenen = 0
	var hc: Vector2i = ana._hedef_hucre(merkez)
	_say("tahtanın ORTASINA sürüklemek geçerli bir hücre veriyor",
			hc.x >= 0 and hc.x < ana._kural.en
			and hc.y >= 0 and hc.y < ana._kural.en)
	# Tahtanın çok uzağı geçersiz olmalı — dönüşüm "her yere geçerli"
	# diyecek kadar da gevşek olmamalı.
	var uzak: Vector2 = ana._tahta.get_global_transform() \
			* (ana._tahta.size * Vector2(0.5, 6.0))
	var hu: Vector2i = ana._hedef_hucre(uzak)
	_say("tahtanın çok uzağı geçersiz", hu.x < 0 or hu.x >= ana._kural.en)
	ana._suruklenen = -1

	# ── 5. ÖLÇÜM KANCASI BOOL DÖNDÜRÜYOR ─────────────────────────────────
	# ⚠ `shoot.gd` dönüşe bakıyor; void dönen kanca "ekran açılamadı"
	# sayılıyor ve kare HİÇ alınmıyor.
	var d1 = ana.qa_ekran("oyun")
	var d2 = ana.qa_ekran("tikali")
	var d3 = ana.qa_ekran("olmayan_ekran")
	_say("qa_ekran('oyun') true döndürüyor", typeof(d1) == TYPE_BOOL and d1)
	_say("qa_ekran('tikali') true döndürüyor", typeof(d2) == TYPE_BOOL and d2)
	_say("bilinmeyen ekran false döndürüyor", typeof(d3) == TYPE_BOOL and not d3)
	await process_frame
	await process_frame

	# ── 6. TIKALI EKRAN GERÇEKTEN TIKALI ─────────────────────────────────
	# ⚠ BOŞ KARE TUZAĞI: "ekran açıldı" demek "ekranda bir şey var" demek
	# değil. Referans karesi oyunun TEK CÜMLESİNİ göstermek zorunda
	# (`umuty-bos-kare-tuzagi`).
	ana.qa_ekran("tikali")
	await process_frame
	var tik: Array = ana._kural.tikali_hatlar()
	_say("tıkalı referans ekranında DOLU AMA GİTMEYEN hat var",
			tik.size() >= 1)
	if tik.size() >= 1:
		_say("eksik ipliğin kimliği bildiriliyor",
				ana._kural.eksik_iplikler(tik[0]).size() >= 1)
	else:
		_say("eksik ipliğin kimliği bildiriliyor", false)

	# ── 7. PALET GERÇEKTEN BAĞLI ─────────────────────────────────────────
	# ⚠ YAZMAK BAĞLAMAK DEĞİLDİR. Sudoku'da palet dosyası yazılmış,
	# ölçülmüş ve OYUNDA HİÇ KULLANILMAMIŞTI; UiKit kendi yedek morunu
	# çiziyordu (`umuty-karar-dosyasi-baglanmali`).
	_say("palet UiKit'e bağlı", UiKit.palet != null)

	print("\n%d geçti · %d kaldı" % [_gecti, _kaldi])
	if _kaldi == 0:
		print("PASS")
	quit(0 if _kaldi == 0 else 1)
