class_name PayandaDurum
extends RefCounted
## OTURUM DURUMU — kip, sıradaki kat, kayıt.
##
## ⚠ MODEL (`kule.gd`) OYUNU BİLMEZ, OYUN MODELİ BİLİR. Bu sınıf ikisinin
## arasında durur: hangi kip oynanıyor, sıradaki katın tipi ve işlevi ne,
## hedef tutuldu mu. Model saf kalsın ki kapı aracıyla karşılaştırılabilsin
## (`tests/model_kaniti.gd`).

enum Kip { SONSUZ, HEDEFLI, GUNLUK }

## ⚠ HEDEFLER KÜÇÜKTEN BÜYÜĞE VE HER BİRİ TEK BİR ŞEY ÖĞRETİR.
## Üçüncü sütun işlev dengesini ancak DÖRDÜNCÜ hedefte istiyor: kapı
## ölçtü ki zamanlaması dağınık oyuncuda plan katmanı hiçbir şey
## kazandırmıyor (σ=0,160'ta kazanç +0,0). Yani denge GEÇ OYUN katmanıdır
## ve ilk hedeflerde istenmez (GDD §2).
const HEDEFLER := [
	{"kat": 8, "alan": 0.0, "denge": 0.0},
	{"kat": 14, "alan": 0.0, "denge": 0.0},
	{"kat": 18, "alan": 12.0, "denge": 0.0},
	{"kat": 20, "alan": 0.0, "denge": 0.85},
	{"kat": 26, "alan": 20.0, "denge": 0.90},
	{"kat": 32, "alan": 28.0, "denge": 1.00},
]

var kip := Kip.SONSUZ
var hedef_no := 0
var tohum := 0
var kule := PayandaKule.new()
var vinc := PayandaVinc.new()
var siradaki_tip := 0
var siradaki_islev := 0
var _rng := RandomNumberGenerator.new()
var _onceki_tip := -1


func basla(k: int, hedef := 0, t := 0) -> void:
	kip = k
	hedef_no = clampi(hedef, 0, HEDEFLER.size() - 1)
	tohum = t if t != 0 else _tohum_uret()
	_rng.seed = tohum
	kule.kur(tohum)
	vinc.kur(kule.faz, kule.hiz)
	_onceki_tip = -1
	_siradaki_uret()


## Günlük kipte tohum GÜNDEN gelir: herkes aynı kuleyi diker.
## ⚠ TOHUM GÖRÜNÜR OLMALI (okey-classic ve aurora-2048 ile aynı desen) —
## oyuncular aynı günün kulesini karşılaştırabilmeli.
func _tohum_uret() -> int:
	if kip == Kip.GUNLUK:
		if OS.get_environment("QA_GUN") != "":
			return 20260101
		var g := Time.get_date_dict_from_system(true)
		return int(g["year"]) * 10000 + int(g["month"]) * 100 + int(g["day"])
	return int(Time.get_unix_time_from_system()) ^ (randi() & 0xFFFF)


## Günlük kipin ekranda yazan tarihi.
##
## ⚠ ÖLÇÜM İÇİN SABİTLENEBİLİR OLMAK ZORUNDA. Bu yazı görsel tabana
## giriyor; sistem saatinden okunursa referans HER GÜN kendiliğinden
## kırmızıya döner. Sudoku'da tam olarak bu oldu ("GÜNÜN MOZAİĞİ —
## <varyant>" yazısı bir hafta sonra yalancı alarm üretti) ve aynı
## çözüm oraya da kondu. Oyun `QA_GUN`u normal koşuda hiç görmez;
## yalnız `capture.py` kurar.
func gun_etiketi() -> String:
	if OS.get_environment("QA_GUN") != "":
		return "2026-01-01"
	var g := Time.get_date_dict_from_system(true)
	return "%04d-%02d-%02d" % [int(g["year"]), int(g["month"]), int(g["day"])]


func _siradaki_uret() -> void:
	siradaki_tip = PayandaKat.tip_sec(_rng, _onceki_tip)
	_onceki_tip = siradaki_tip
	# ⚠ İŞLEV RASTGELE DEĞİL, OYUNCUNUN SEÇİMİDİR. Burada yalnız VARSAYILAN
	# kuruluyor; oyuncu bırakmadan önce değiştirebilir. İşlevi rastgele
	# vermek, kapının ölçtüğü kararı (plan kurma) ortadan kaldırırdı —
	# `plan` politikası tam olarak bu seçim üzerinden kazanıyordu.
	siradaki_islev = _onerilen_islev()


## Dengeyi en çok düzeltecek işlev — VARSAYILAN olarak seçili gelir.
## ⚠ Bu bir TAVSİYE DEĞİL kolaylıktır: oyuncu tek dokunuşla oynamak
## isterse makul bir şey olsun diye. Üç işlev de her zaman seçilebilir ve
## arayüz hangisinin "doğru" olduğunu SÖYLEMEZ (GDD §4).
func _onerilen_islev() -> int:
	if kule.kat == 0:
		return 0
	var en_iyi := 0
	var en_fark := -1.0
	for i in 3:
		var fark: float = PayandaKule.HEDEF_ORAN[i] - kule.oran(i)
		if fark > en_fark:
			en_fark = fark
			en_iyi = i
	return en_iyi


## Son bırakma temelin TAMAMEN dışına mı düştü (kule yokken)?
var son_bosa_dustu := false


func birak(x: float) -> float:
	var en := kule.koy(x, siradaki_islev, PayandaKule.TABAN_GENISLIK,
			siradaki_tip)
	# ── İLK KATTA "DEVRİLDİ" YOKTUR ──────────────────────────────────────
	# ⚠ BU BİR KOLAYLAŞTIRMA DEĞİL, BİR TUTARLILIK DÜZELTMESİDİR.
	# Emülatörde ilk oynayışta çıktı: zamanlamayı ıskalayan ilk dokunuş
	# "KAT 0 · DEVRİLDİ" ekranı açıyordu. Henüz kurulmamış bir binayı
	# devirmek anlatı olarak da yanlış — ortada devrilecek bir şey yok,
	# blok temelin yanına düşüyor. Sahibin cümlesi de bunu söylüyordu:
	# oyun YIKMA değil İNŞA oyunu; devrilme kaçınılan bir son, ilk
	# dokunuşta verilen bir ceza değil.
	#
	# ⚠ MODEL DOSYASINA (`kule.gd`) DOKUNULMADI ve dokunulamaz: oyunun
	# özgünlük iddiası `denge_kule.py` kapısının o modeli ölçmesine
	# dayanıyor ve `tests/model_kaniti.gd` ikisinin aynı sayıları
	# ürettiğini kanıtlıyor. Buradaki kural OYUN katmanında duruyor;
	# kule hiç kurulmamışken (kat == 0) ıskalanan blok KAYBEDİLİR, vinç
	# yenisini getirir. Kat 1'den itibaren kural kapının ölçtüğü kuraldır.
	son_bosa_dustu = false
	if kule.devrildi and kule.kat == 0:
		kule.devrildi = false
		son_bosa_dustu = true
	if not kule.devrildi:
		vinc.kur(kule.faz, kule.hiz)
		_siradaki_uret()
	return en


## Hedefli kipte bu tur tamamlandı mı?
func hedef_tamam() -> bool:
	if kip != Kip.HEDEFLI:
		return false
	var h: Dictionary = HEDEFLER[hedef_no]
	if kule.kat < int(h["kat"]):
		return false
	if float(h["alan"]) > 0.0 and kule.alan < float(h["alan"]):
		return false
	if float(h["denge"]) > 0.0 and kule.islev_carpani() < float(h["denge"]):
		return false
	return true


func hedef_metni() -> String:
	var h: Dictionary = HEDEFLER[hedef_no]
	var p: Array = []
	p.append(tr("%d kata çık") % int(h["kat"]))
	if float(h["alan"]) > 0.0:
		p.append(tr("%s alan topla") % ("%.0f" % float(h["alan"])))
	if float(h["denge"]) > 0.0:
		p.append(tr("Dengeyi %d%% üstünde tut") % int(float(h["denge"]) * 100.0))
	return " · ".join(p)
