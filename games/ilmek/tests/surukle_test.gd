extends SceneTree
## İLMEK — UÇTAN UCA SÜRÜKLEME TESTİ.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN AYRI BİR DOSYA
## ═══════════════════════════════════════════════════════════════════════════
## Oyunun TEK girdisi sürükle-bırak. Açılış testi düğüm bayraklarını
## denetliyor (tahta dokunuşu yutuyor mu, parça STOP mu); bu dosya
## ZİNCİRİN TAMAMINI sınıyor: basma olayı parçaya ulaşıyor mu, kök
## sürüklemeyi izliyor mu, bırakma modele yazıyor mu.
##
## ⚠ BU TESTİN SEBEBİ BİR KUSUR. Cihazda ilk denemede ekran %0,0
## değişti: sürükleme hiçbir şey yapmıyordu. İlk teşhis (global/yerel
## koordinat) DOĞRUYDU ama TEK sebep değildi; ikinci bir sessiz kopukluk
## daha vardı ve onu ancak zinciri uçtan uca süren bir test gösterebildi.
## Elle cihazda denemek pahalı (her deneme yeni APK); bu test saniyeler
## sürüyor ve aynı soruyu soruyor.
##
## ⚠ `push_input` GERÇEK OLAY YOLUNU KULLANIR. `_gui_input` ve `_input`
## çağrıları motor tarafından yapılır — yani test, işlevleri elle
## çağırmıyor, OYUNU OYNUYOR.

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


func _bas(vp: Viewport, nokta: Vector2, basili: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = basili
	e.position = nokta
	e.global_position = nokta
	vp.push_input(e, true)


func _tasi(vp: Viewport, nokta: Vector2, onceki: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = nokta
	e.global_position = nokta
	e.relative = nokta - onceki
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	vp.push_input(e, true)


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
	print("── İLMEK SÜRÜKLEME TESTİ ──")
	var ana = load("res://scenes/Main.tscn").instantiate()
	root.add_child(ana)
	await process_frame
	# ⚠ AÇILIŞ SALONA DÜŞER. Sürükleme testi tahtayı ister; oyuna girmeden
	# `_parcalar` boştur ve test "parça yok" diye yalancı kusur basar.
	ana.qa_ekran("oyun")
	await process_frame
	await process_frame
	await process_frame

	var vp: Viewport = ana.get_viewport()
	var pv = ana._parcalar[0]
	_say("teklif parçası ekranda bir yer kaplıyor",
			pv.size.x > 10.0 and pv.size.y > 10.0)

	var basla: Vector2 = pv.get_global_transform() * (pv.size * 0.5)
	var hedef: Vector2 = ana._tahta.get_global_transform() \
			* (ana._tahta.size * 0.5)

	# ── 1. BASMA PARÇAYA ULAŞIYOR MU ─────────────────────────────────────
	ana._suruklenen = -1
	_bas(vp, basla, true)
	await process_frame
	_say("parçaya basınca sürükleme BAŞLIYOR", ana._suruklenen == 0)

	# ── 2. KÖK SÜRÜKLEMEYİ İZLİYOR MU ────────────────────────────────────
	_tasi(vp, hedef, basla)
	await process_frame
	_say("sürüklerken tahtada ÖN İZLEME beliriyor",
			not ana._tahta.onizleme.is_empty())
	_say("ön izleme GEÇERLİ bir yerleşim gösteriyor",
			bool(ana._tahta.onizleme.get("gecerli", false)))

	# ── 3. BIRAKMA MODELE YAZIYOR MU ─────────────────────────────────────
	var onceki: int = ana._kural.doluluk()
	_bas(vp, hedef, false)
	await process_frame
	_say("bırakınca parça TAHTAYA KONUYOR",
			ana._kural.doluluk() > onceki)
	_say("bırakınca sürükleme bitiyor", ana._suruklenen == -1)
	_say("ön izleme temizleniyor", ana._tahta.onizleme.is_empty())
	_say("o yuva boşalıyor", ana._kural.teklif[0] == -1)

	# ── 4. TAHTA DIŞINA BIRAKMAK HİÇBİR ŞEY YAPMAZ ───────────────────────
	# ⚠ Sessizce kaybolan parça, kaybolan oyundur: oyuncu parçayı yanlış
	# yere bırakınca onu GERİ almalı.
	var yuva := -1
	for i in ana._parcalar.size():
		if ana._kural.teklif[i] >= 0:
			yuva = i
			break
	_say("elde hâlâ parça var", yuva >= 0)
	if yuva >= 0:
		var pv2 = ana._parcalar[yuva]
		var b2: Vector2 = pv2.get_global_transform() * (pv2.size * 0.5)
		var dis := Vector2(b2.x, b2.y + 400.0)
		var d_onceki: int = ana._kural.doluluk()
		_bas(vp, b2, true)
		await process_frame
		_tasi(vp, dis, b2)
		await process_frame
		_bas(vp, dis, false)
		await process_frame
		_say("tahta dışına bırakınca tahta DEĞİŞMİYOR",
				ana._kural.doluluk() == d_onceki)
		_say("parça elde KALIYOR (kaybolmuyor)",
				ana._kural.teklif[yuva] >= 0)

	# ── 5. PARÇA TAM OLARAK ÖN İZLEMENİN GÖSTERDİĞİ YERE DÜŞÜYOR MU ──────
	# ⚠ BU TEST BİR KUSURDAN DOĞDU VE ESKİ TESTLER ONU GÖREMİYORDU.
	# `_birak` ilk işi olarak `_suruklenen = -1` yapıyor, sonra
	# `_hedef_hucre()` çağırıyordu; o işlev de `_parcalar[_suruklenen]`
	# okuyordu. GDScript'te `dizi[-1]` HATA VERMEZ, SON ÖGEYİ döndürür —
	# yani parçanın sınır kutusu ÜÇÜNCÜ YUVADAN alınıyor ve ortalama payı
	# yanlış hesaplanıyordu. Ön izleme doğru yeri gösteriyor, parça BAŞKA
	# yere düşüyordu. Yukarıdaki testler yalnız "tahta DEĞİŞTİ mi" diye
	# sorduğu için hepsi yeşil kalıyordu; soru "NEREYE düştü" olmalıydı.
	ana.qa_ekran("oyun")
	await process_frame
	await process_frame
	var k3 = ana._kural
	# Ölçüsü ÜÇÜNCÜ yuvadakinden FARKLI olan bir parça seç — kusur ancak
	# o zaman görünür.
	var son_olcu: Vector2i = ana._parcalar[ana._parcalar.size() - 1].olcu()
	var sec := -1
	for i in ana._parcalar.size() - 1:
		if ana._parcalar[i].parca >= 0 \
				and ana._parcalar[i].olcu() != son_olcu:
			sec = i
			break
	_say("ölçüsü son yuvadakinden farklı bir parça var", sec >= 0)
	if sec >= 0:
		var pv3 = ana._parcalar[sec]
		var o3: Vector2i = pv3.olcu()
		# Hedef: tahtanın ortasına yakın, parçanın sığdığı bir köşe.
		var hs := 2
		var ht := 2
		while hs < k3.en and not k3.sigar_mi(pv3.parca, hs, ht):
			hs += 1
		_say("seçilen parçaya bir yer bulundu", hs < k3.en)
		if hs < k3.en:
			# `_hedef_hucre`in tersini kur: parmağı o yerleşimi verecek
			# noktaya koy.
			var fs: float = float(hs) + float((o3.x - 1) / 2) + 0.5
			var ft: float = float(ht) + float((o3.y - 1) / 2) + 0.5
			var yerel3 := Vector2(
					ana._tahta._sol + ft * ana._tahta._hucre,
					ana._tahta._ust + fs * ana._tahta._hucre
							+ ana._tahta._hucre * 0.9)
			var kuresel: Vector2 = \
					ana._tahta.get_global_transform() * yerel3
			var iplik3: int = k3.renkler[sec]
			var beklenen: Array = []
			for h in Kural.PARCALAR[pv3.parca]:
				beklenen.append((hs + h.x) * k3.en + (ht + h.y))
			ana._suruklenen = sec
			ana._parmak_no = -1
			ana._birak(kuresel)
			await process_frame
			var dogru := true
			for hh in beklenen:
				if k3.tahta[hh] != iplik3:
					dogru = false
			_say("parça TAM OLARAK hedeflenen hücrelere düştü (%d hücre)"
					% beklenen.size(), dogru)

	print("\n%d geçti · %d kaldı" % [_gecti, _kaldi])
	if _kaldi == 0:
		print("PASS")
	quit(0 if _kaldi == 0 else 1)
