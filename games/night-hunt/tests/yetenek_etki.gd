extends SceneTree
## YETENEK ÖLÇÜM SAYAÇLARI: BEŞİ DE OKUNUYOR VE GERÇEKTEN ARTIYOR MU?
## Çıkış 0 = PASS.
##
## ── NEDEN BU TEST VAR ──────────────────────────────────────────────────────
##
## `systems/yetenek.gd` beş ölçüm sayacı tanımlıyor (`sayac_savurma`,
## `sayac_ters_tepki`, `sayac_mermi_iadesi`, `sayac_can_iadesi`,
## `sayac_nefes`) ve künyesi "etki testi ve HUD bunları okur" diyordu.
## ÖLÇÜLDÜ (2026-10-31): İKİSİ DE YANLIŞTI.
##   · Depoda bu beş alanı OKUYAN hiçbir yer yoktu — ne test, ne HUD.
##   · `sayac_ters_tepki` hiç ARTIRILMIYORDU bile; yeteneğin KENDİSİ
##     çalışıyordu (`player.gd` + `main.gd` bağlı), yalnız sayım yoktu.
## Yani künye olmayan iki okuyucuyu varmış gibi anlatıyordu. Bu, bu deponun
## en pahalı kusur sınıfının (hiçbir şey yapmayan çağrı yolları) BELGE
## biçimidir: ölçüm var görünür, yoktur.
##
## OKUYUCU NEDEN TEST, NEDEN HUD DEĞİL: "savurma: 3" oyuncunun bir karar
## vermesine yaramaz, yalnız ekranı kalabalıklaştırır — bu oyunun HUD'u zaten
## mermi · can · dalga · skor taşıyor. Sayaçların işi yeteneğin GERÇEKTEN
## çalıştığını kanıtlamak; onu okuyan şey bir testtir.
##
## ── DÖRT SORU ──────────────────────────────────────────────────────────────
##   A. ARTIYOR MU   — her sayacın yolu tetiklendiğinde sayı yükseliyor mu?
##                     Alanı okumak yetmez; okunup hiç değişmeyen sayaç da
##                     ölüdür, üstelik "ölçtüm" diye yanıltır.
##   B. SIFIRLANIYOR — `kur()` beşini de sıfırlıyor mu? Sıfırlamayan sayaç
##                     bir SONRAKİ koşuda önceki koşunun sayısını raporlar.
##   C. ARTIRIMI VAR — kaynakta her sayacın canlı bir `+=` yeri var mı?
##                     `sayac_ters_tepki` tam bu yüzden ölüydü; artırım
##                     silinirse A şıkkı yakalar, ama bu şık NEDENİ söyler.
##   D. SENARYO      — katalogdaki `senaryo` alanının da okuyucusu yoktu
##                     (üretici `tools/content/nh_yetenekler.py` yazıyor).
##                     24 kaydın hepsinde kullanılabilir mi?
##
## ⚠ SAHNE KURULMUYOR. `Yetenek` tek başına yaşayabilen bir `Node` ve
## katalogu diskten okuyor; `Main.tscn` kurmak dalga doğurup arazi üretirdi
## ve test saniyeler yerine dakikalar sürerdi. Kimse koşturmadığı için çüren
## test, olmayan testten daha kötüdür (yeşil görünür).

## ⚠ TİPLİ (`Yetenek`), `Node` DEĞİL. Tipsiz bırakıp `_y.kur(...)`
## yazmak çalışırdı, ama yöntem adını yanlış yazan bir satır ancak KOŞU ANINDA
## görülürdü — testin kendisi sessizce yanlış şeyi ölçerdi. Tiple yazılınca
## aynı hata `Parse Error` olur ve süit onu kusur sayar (`run_tests.py`
## FAIL_MARKERS). `class_name Yetenek` bu projede kayıtlı: `main.gd:300`
## `Yetenek.new()` ile kuruyor.

const SAYACLAR: Array[String] = [
	"sayac_savurma", "sayac_ters_tepki", "sayac_mermi_iadesi",
	"sayac_can_iadesi", "sayac_nefes",
]

var _hatalar: Array[String] = []
var _y: Yetenek


func _initialize() -> void:
	_y = Yetenek.new()
	root.add_child(_y)


## ⚠ İŞ `_process`TE, `_initialize()`DA DEĞİL. Kardeş testler (örn.
## `yetenek_check.gd`) de böyle: `quit()` ana döngüye ait bir karardır ve
## `_initialize()` içinde çağrılınca motorun kapanış sırası sürüm/platform
## bağımlı oluyor. Bir kare beklemek ayrıca `_ready()` zincirinin bitmesini
## garanti eder — `Yetenek._ready()` katalogu diskten okuyan yer.
##
## Dönüş `true` = ana döngü bitsin. `false` dönüp `quit()` çağırmayan bir
## dosya SÜİTİ ASAR (2026-08-30'da yaşandı, bkz. run_tests.py SKIP künyesi).
func _process(_delta: float) -> bool:
	if _y.katalog.size() < 24:
		_hatalar.append("katalog yüklenemedi (%d kayıt) — data/content/yetenekler.json okunuyor mu?"
			% _y.katalog.size())
		_bitir()
		return true
	_y.kur(20261031)
	_a_artiyor_mu()
	_b_sifirlaniyor_mu()
	_c_artirimi_var_mi()
	_d_senaryo()
	_bitir()
	return true


func _bitir() -> void:
	if _hatalar.is_empty():
		print("[yetenek-etki] PASS — 5 sayaç okundu, beşi de arttı")
		quit(0)
	else:
		for h in _hatalar:
			print("FAIL: " + h)
		quit(1)


## Sayacı oku. `get()` ile okunuyor çünkü ad dizgiden geliyor: beş sayacı tek
## döngüde denetlemek, beş kez kopyalanmış bir blok yazmaktan iyidir.
func _oku(ad: String) -> int:
	# Burada `get()` KALIYOR: ad dizgiden geliyor ve beş sayacı tek döngüde
	# denetlemek, beş kez kopyalanmış bir blok yazmaktan iyidir. Dizgiler
	# `SAYACLAR` sabitinde ve C şıkkı onların kaynakta GERÇEKTEN var olduğunu
	# ayrıca denetliyor — yani yazım hatası sessiz kalmıyor.
	return int(_y.get(ad))


## Temiz koşu: tek yetenek taşınır. SLOT 4 olduğu için beşini birden kuşanmak
## son seçimi `bekleyen`e düşürür ve o yetenek HİÇ açılmaz — sayaç da artmaz.
## Kusur testte olurdu, kodda değil; bu yüzden her sayaç kendi koşusunda.
func _tek_kosu(anahtar: String, tohum: int) -> bool:
	_y.kur(tohum)
	if not bool(_y.sec(anahtar)):
		_hatalar.append("'%s' yeteneği seçilemedi — katalogda yok mu?" % anahtar)
		return false
	if not bool(_y.var_mi(anahtar)):
		_hatalar.append("'%s' seçildi ama taşınanlara girmedi" % anahtar)
		return false
	return true


## ── A) HER SAYAÇ GERÇEKTEN ARTIYOR MU ──────────────────────────────────────
func _a_artiyor_mu() -> void:
	# 1) SAVURMA — eşik dolunca kullanılır.
	if _tek_kosu("savurma", 1):
		var esik := int(_y.guc("savurma", "esik_dusman", 3.0))
		if not bool(_y.savurma_hazir(esik)):
			_hatalar.append("savurma eşik dolu (%d düşman) olmasına rağmen hazır değil" % esik)
		_y.savurma_kullanildi()
		if _oku("sayac_savurma") != 1:
			_hatalar.append("savurma_kullanildi() çağrıldı, sayac_savurma %d (1 bekleniyor)"
				% _oku("sayac_savurma"))
		# BEKLEME GERÇEK Mİ: sayaç artsın ama yetenek her karede patlamasın.
		if bool(_y.savurma_hazir(esik)):
			_hatalar.append("savurma kullanıldıktan hemen sonra yine hazır — bekleme işlemiyor")

	# 2) TERS TEPKİ — sayımın hiç yapılmadığı sayaç. Önce olay bildirilir.
	if _tek_kosu("ters_tepki", 2):
		_y.ters_tepki_bildir()
		_y.ters_tepki_bildir()
		if _oku("sayac_ters_tepki") != 2:
			_hatalar.append("ters_tepki_bildir() iki kez çağrıldı, sayac_ters_tepki %d (2 bekleniyor)"
				% _oku("sayac_ters_tepki"))

	# 3) MERMİ İADESİ — `her_kac`ıncı ölümde ödül. Sayaç mermi ADEDİNİ sayar.
	if _tek_kosu("geri_kazanim", 3):
		var her := int(_y.guc("geri_kazanim", "her_kac", 2.0))
		var mermi := int(_y.guc("geri_kazanim", "mermi", 3.0))
		var odul_geldi := false
		for i in maxi(her, 1):
			var od: Array = _y.olum_bildir()
			if not od.is_empty():
				odul_geldi = true
		if not odul_geldi:
			_hatalar.append("geri_kazanim: %d ölümde hiç ödül dönmedi (her_kac=%d)" % [her, her])
		if _oku("sayac_mermi_iadesi") != mermi:
			_hatalar.append("sayac_mermi_iadesi %d, %d bekleniyor (mermi adedi sayılmalı)"
				% [_oku("sayac_mermi_iadesi"), mermi])

	# 4) CAN İADESİ — adet sayar (mermiden farkı KASITLI: can ondalık).
	if _tek_kosu("kan_bedeli", 4):
		var her2 := int(_y.guc("kan_bedeli", "her_kac", 3.0))
		for i in maxi(her2, 1):
			_y.olum_bildir()
		if _oku("sayac_can_iadesi") != 1:
			_hatalar.append("kan_bedeli: %d ölümde sayac_can_iadesi %d (1 bekleniyor)"
				% [her2, _oku("sayac_can_iadesi")])

	# 5) İKİNCİ NEFES — koşuda BİR KEZ. İkinci çağrı false dönmeli.
	if _tek_kosu("ikinci_nefes", 5):
		if not bool(_y.ikinci_nefes_kullan()):
			_hatalar.append("ikinci_nefes taşınıyor ama ikinci_nefes_kullan() false döndü")
		if _oku("sayac_nefes") != 1:
			_hatalar.append("sayac_nefes %d, 1 bekleniyor" % _oku("sayac_nefes"))
		if bool(_y.ikinci_nefes_kullan()):
			_hatalar.append("ikinci_nefes İKİ KEZ kullanıldı — koşuda bir kez olmalı")
		if _oku("sayac_nefes") != 1:
			_hatalar.append("ikinci başarısız çağrı sayacı artırdı (%d) — sayaç GERÇEKLEŞEN olayı saymalı"
				% _oku("sayac_nefes"))


## ── B) `kur()` BEŞİNİ DE SIFIRLIYOR MU ─────────────────────────────────────
## Sıfırlanmayan sayaç, bir sonraki koşuda ÖNCEKİ koşunun sayısını raporlar:
## ölçüm yanlış çıkmaz, SESSİZCE şişer. En zor görülen biçim.
func _b_sifirlaniyor_mu() -> void:
	_y.kur(6)
	_y.sec("ters_tepki")
	_y.ters_tepki_bildir()
	if _oku("sayac_ters_tepki") == 0:
		_hatalar.append("B şıkkı kurulamadı: sayaç artırılamadı")
		return
	_y.kur(7)
	for ad in SAYACLAR:
		if _oku(ad) != 0:
			_hatalar.append("kur() sonrası %s = %d — sıfırlanmıyor, sonraki koşuya taşar"
				% [ad, _oku(ad)])


## ── C) KAYNAKTA CANLI BİR ARTIRIM YERİ VAR MI ──────────────────────────────
## A şıkkı "artmıyor" der, bu şık NEDENİNİ söyler: artırım satırı hiç yok mu,
## yoksa koşul mu tutmuyor? `sayac_ters_tepki` tam olarak birinci durumdaydı.
##
## ⚠ YORUM SATIRLARI AYIKLANIYOR. Bu dosyanın ve `yetenek.gd`in künyeleri
## sayaç adlarını ANLATIYOR; ham metinde arama yapmak yorumda geçen adı
## artırım sanardı — kapı doğru sayıp YANLIŞ SORUYOR olurdu.
func _c_artirimi_var_mi() -> void:
	var f := FileAccess.open("res://scripts/systems/yetenek.gd", FileAccess.READ)
	if f == null:
		_hatalar.append("yetenek.gd okunamadı — C şıkkı ölçülemedi")
		return
	var satirlar := f.get_as_text().split("\n")
	f.close()
	var kod: Array[String] = []
	for s in satirlar:
		var t := String(s).strip_edges()
		if t.begins_with("#"):
			continue
		kod.append(t)
	for ad in SAYACLAR:
		var bulundu := false
		for t in kod:
			if t.begins_with(ad + " +=") or t.begins_with(ad + " ="):
				if t.begins_with(ad + " = 0"):
					continue            # `kur()`un sıfırlaması artırım değil
				bulundu = true
				break
		if not bulundu:
			_hatalar.append("%s kaynakta hiç artırılmıyor — alan var, ölçüm yok" % ad)


## ── D) `senaryo` ALANININ OKUYUCUSU ────────────────────────────────────────
## Üretici (`tools/content/nh_yetenekler.py`) 24 kaydın hepsine bir etki
## senaryosu yazıyordu ve depoda onu OKUYAN hiçbir yer yoktu — yani üretilen
## veri ölüydü. Burada okunuyor ve kullanılabilir olduğu denetleniyor.
func _d_senaryo() -> void:
	var eksik: Array[String] = []
	var bozuk: Array[String] = []
	for k in _y.katalog:
		var kd: Dictionary = k
		var anahtar := String(kd.get("anahtar", ""))
		var sen = kd.get("senaryo", null)
		if not (sen is Dictionary) or (sen as Dictionary).is_empty():
			eksik.append(anahtar)
			continue
		var sd: Dictionary = sen
		# KARE SAYISI ve DÜŞMAN olmadan senaryo koşturulamaz: ölçütün
		# üzerinde çalışacağı bir durum yok demektir.
		if int(sd.get("kare", 0)) <= 0 or int(sd.get("dusman", 0)) <= 0:
			bozuk.append(anahtar)
		# ÖLÇÜT ve EŞİK de senaryonun parçası — hangi sayının hangi yöne
		# gitmesi beklendiğini onlar söylüyor.
		if String(kd.get("olcut", "")).is_empty():
			bozuk.append(anahtar + "(ölçüt yok)")
	if not eksik.is_empty():
		_hatalar.append("%d yetenekte `senaryo` yok: %s" % [eksik.size(), str(eksik)])
	if not bozuk.is_empty():
		_hatalar.append("%d yetenekte `senaryo` koşturulamaz: %s" % [bozuk.size(), str(bozuk)])
	if eksik.is_empty() and bozuk.is_empty():
		print("[yetenek-etki] 24 senaryo okunabilir (kare · düşman · ölçüt dolu)")
