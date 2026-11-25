extends SceneTree
## MODEL KANITI — oyun modeli ile KAPI modeli aynı sayıları üretiyor mu?
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN BU TEST VAR — VE NEDEN BAŞKA HİÇBİR TEST BUNUN YERİNE GEÇMEZ
## ═══════════════════════════════════════════════════════════════════════════
## Bu oyunun özgünlük iddiası tek bir yargıya dayanıyor: `denge_kule.py`
## kapısının "E · KAT İŞLEVİ GEÇTİ" sonucu. O yargı PYTHON'DAKİ bir modeli
## ölçtü. Oyun GDScript'te yazılıyor. İki model bir gün sessizce ayrışırsa
## kapı yeşil kalır ama ARTIK BU OYUNU ÖLÇMÜYORDUR — depodaki en pahalı
## kusur sınıfının (`umuty-sessiz-yol-kusurlari`) tam bir örneği.
##
## Bu yüzden referans sayılar Python modelinden ÜRETİLDİ ve buraya gömüldü.
## Bir sabit değişirse bu test kırmızıya döner ve değiştiren kişi kapıyı
## yeniden koşmak zorunda kalır.
##
## ⚠ REFERANS ELLE DÜZELTİLMEZ. Test kırmızıysa iki ihtimal var: ya oyun
## modeli kapıdan ayrıştı (düzeltilecek olan oyun), ya da kapı modeli
## bilerek değişti (o zaman kapı YENİDEN KOŞULUR ve referans
## `tools/kule_ref.py` ile yeniden üretilir). "Sayıyı güncelleyip geçmek"
## üçüncü bir seçenek DEĞİLDİR — bkz. `umuty-regresyon-davettir`.
##
## Referans üretimi: sapma SIFIR, faz seçimi deterministik (her katta 24
## örnek arasından alt katın merkezine en yakını — nişancı politikası).

const EPS := 1.0e-6

## Python referansından üretildi (tools/kule_ref.py · tohum 12345 · faz 0,5)
const ADIM := [10, 7, 17, 14, 11, 8, 5, 2, 10, 19, 3, 12, 8, 16]
const ISLEV := [0, 1, 2, 0, 1, 2, 0, 1, 2, 0, 1, 2, 0, 1]
const REF := [
	[0.968144610, -0.468144610, 0.500000000, 0.687382673, 1.186400000],
	[0.834908413, -0.334908413, 0.500000000, 1.480545666, 1.899200000],
	[0.834908413, -0.334908413, 0.500000000, 2.251444434, 2.638400000],
	[0.834908413, -0.334908413, 0.500000000, 3.244985446, 3.404000000],
	[0.834908413, -0.334908413, 0.500000000, 4.104941112, 4.196000000],
	[0.834908413, -0.334908413, 0.500000000, 4.875839880, 5.014400000],
	[0.834908413, -0.334908413, 0.500000000, 5.773962788, 5.859200000],
	[0.834908413, -0.334908413, 0.500000000, 6.600522117, 6.730400000],
	[0.834908413, -0.334908413, 0.500000000, 7.371420885, 7.628000000],
	[0.834908413, -0.334908413, 0.500000000, 8.231376551, 8.552000000],
	[0.834908413, -0.334908413, 0.500000000, 9.042755727, 9.502400000],
	[0.834908413, -0.334908413, 0.500000000, 9.813654495, 10.479200000],
	[0.834908413, -0.334908413, 0.500000000, 10.653058569, 11.482400000],
	[0.834908413, -0.334908413, 0.500000000, 11.455763373, 12.512000000],
]

var _gecti := 0
var _kaldi := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
	else:
		_kaldi += 1
		print("  ✗ %s" % ad)


func _yakin(ad: String, a: float, b: float) -> void:
	_say("%s (%.9f ≈ %.9f)" % [ad, a, b], absf(a - b) < EPS)


func _init() -> void:
	# ── 1. SABİTLER KAPIDAKİYLE AYNI MI ───────────────────────────────────
	_yakin("TABAN_GENISLIK", PayandaKule.TABAN_GENISLIK, 1.0)
	_yakin("VINC_MENZIL", PayandaKule.VINC_MENZIL, 1.35)
	_yakin("BASLANGIC_HIZ", PayandaKule.BASLANGIC_HIZ, 0.055)
	_yakin("HIZ_ARTISI", PayandaKule.HIZ_ARTISI, 0.0022)
	_yakin("DEVRILME_ESIGI", PayandaKule.DEVRILME_ESIGI, 0.02)
	_say("EN_COK_KAT", PayandaKule.EN_COK_KAT == 60)
	_yakin("hedef konut", PayandaKule.HEDEF_ORAN[0], 0.60)
	_yakin("hedef asansör", PayandaKule.HEDEF_ORAN[1], 0.25)
	_yakin("hedef su", PayandaKule.HEDEF_ORAN[2], 0.15)

	# ── 2. ADIM ADIM AYNI SAYILAR ─────────────────────────────────────────
	var k := PayandaKule.new()
	k.kur(1)
	k.faz = 0.5          # referans ile aynı başlangıç
	var sapti := false
	for i in REF.size():
		var faz: float = k.faz + float(ADIM[i]) * (TAU / 24.0)
		var x: float = sin(faz) * PayandaKule.VINC_MENZIL
		var en: float = k.koy(x, ISLEV[i])
		var r: Array = REF[i]
		if absf(en - r[0]) >= EPS or absf(k.sol - r[1]) >= EPS \
				or absf(k.sag - r[2]) >= EPS or absf(k.alan - r[3]) >= EPS \
				or absf(k.faz - r[4]) >= EPS:
			sapti = true
			print("  ✗ kat %d SAPTI" % i)
			print("     en   %.9f  (ref %.9f)" % [en, r[0]])
			print("     sol  %.9f  (ref %.9f)" % [k.sol, r[1]])
			print("     sag  %.9f  (ref %.9f)" % [k.sag, r[2]])
			print("     alan %.9f  (ref %.9f)" % [k.alan, r[3]])
			print("     faz  %.9f  (ref %.9f)" % [k.faz, r[4]])
			break
	_say("14 katın tamamı kapı modeliyle AYNI", not sapti)
	_say("kule devrilmedi", not k.devrildi)
	_say("kat sayısı 14", k.kat == 14)
	_yakin("son çarpan", k.islev_carpani(), 0.961428571)

	# ── 3. ÇARPAN FORMÜLÜ UÇLARDA ─────────────────────────────────────────
	# ⚠ Formülün KENDİSİ sınanıyor, bir örneği değil: sapma 0 ve sapma
	# büyük uçları, taban değeri. Bir örnekle sınamak formülü değil o
	# örneği doğrular (bkz. STUDYO_STANDARDI §2.3e).
	var m := PayandaKule.new()
	m.kur(1)
	m.kat = 20
	m.sayac = [12, 5, 3]                    # tam hedef oran: 0,60/0,25/0,15
	_yakin("sapma 0 → 1,35", m.islev_carpani(), 1.35)
	m.sayac = [20, 0, 0]                    # sapma = 0,40+0,25+0,15 = 0,80
	_yakin("sapma 0,80 → 0,71", m.islev_carpani(), 1.35 - 0.80 * 0.80)
	m.sayac = [0, 0, 20]                    # sapma = 0,60+0,25+0,85 = 1,70
	_yakin("taban 0,40", m.islev_carpani(), 0.40)

	# ── 4. DEVRİLME VE ÇÖKÜŞ KÜNYESİ ──────────────────────────────────────
	var d := PayandaKule.new()
	d.kur(1)
	var en0: float = d.koy(10.0, 0)         # tamamen ıskala
	_say("ıskalayan kat kuleyi devirir", d.devrildi and en0 == 0.0)
	_say("çöküş sebebi KAYDEDİLDİ (kayma)", absf(d.son_kayma - 10.0) < EPS)
	_say("çöküş sebebi KAYDEDİLDİ (kesilen)", d.son_kesilen > 0.99)
	_say("devrilmiş kuleye kat KONMAZ", d.koy(0.0, 0) == 0.0 and d.kat == 0)

	# ── 5. AYNI TOHUM AYNI KULE (Günlük kip) ──────────────────────────────
	var a := PayandaKule.new()
	var b := PayandaKule.new()
	a.kur(77)
	b.kur(77)
	_yakin("aynı tohum aynı başlangıç fazı", a.faz, b.faz)
	var c := PayandaKule.new()
	c.kur(78)
	_say("farklı tohum farklı faz", absf(c.faz - a.faz) > 1.0e-4)

	# ⚠ "BAŞARISIZ" SÖZCÜĞÜ BÜYÜK HARFLE YAZILAMAZ. `run_tests.py`
	# `FAIL_MARKERS` içinde "BAŞARISIZ" arıyor; "0 BAŞARISIZ" yazan bir
	# test GEÇERKEN BİLE düşük raporlanıyor. Depo deseni: başarısızlık
	# sayısını küçük harfle yaz, geçerken ayrıca "PASS" bas.
	print("[model] %d geçti · %d başarısız" % [_gecti, _kaldi])
	if _kaldi > 0:
		quit(1)
	print("[model] PASS")
	quit(0)
