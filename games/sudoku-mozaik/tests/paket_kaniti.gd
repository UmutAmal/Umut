extends SceneTree
## PAKET KANITI — oyunla gelen HER bulmacayı tek tek doğrular.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN AYRI BİR KANIT
## ═══════════════════════════════════════════════════════════════════════════
## `uretim_kaniti.gd` ÜRETİCİYİ kanıtlar: doğru çalıştığında tek çözümlü ve
## doğru etiketli bulmaca üretir. Ama oyuncunun gördüğü şey üretici değil,
## PAKETTİR. Arada üç şey bozulabilir ve üçü de sessizdir:
##
##   1. base36 kodlaması/kod açması (16×16'da 'g' hanesi)
##   2. `SudokuUretici.kur` ile tohumdan yeniden türetilen ek kısıtların
##      üretimde kullanılanlarla AYNI olmaması — kafesler kayarsa bulmaca
##      çözülemez hâle gelir ve bunu ancak oyuncu fark eder
##   3. paketin bayatlaması (kural değişti, paket eski kaldı)
##
## Bu kanıt paketteki her kaydı YÜKLEYİCİDEN geçirip yeniden çözer. Yani
## oyuncunun göreceği yolu birebir koşar.

var _ok := 0
var _fail := 0
var _ornek := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_ok += 1
	else:
		_fail += 1
		if _fail <= 24:
			print("  ✗ %s" % ad)


func _initialize() -> void:
	var p := SudokuPaket.new()
	if not p.yukle():
		print("[paket] bulmacalar.json YOK ya da bozuk — paket üretilmeli")
		print("[paket] BAŞARISIZ")
		quit(1)
		return
	var vs := p.varyantlar()
	_say("pakette varyant var", not vs.is_empty())
	var toplam := 0
	for v in vs:
		var zs := p.zorluklar(v)
		_say("%s zorluk listesi boş değil" % v, not zs.is_empty())
		var satir := "  %-9s" % v
		for z in zs:
			var n := p.sayi(v, z)
			satir += "  %s=%d" % [z, n]
			_say("%s/%s sayı > 0" % [v, z], n > 0)
			for i in n:
				toplam += 1
				if not _bir(p, v, String(z), i):
					break        # aynı varyantta onlarca aynı hatayı yazdırma
		print(satir)
	print("[paket] %d bulmaca · %d denetim geçti · %d başarısız" % [
		toplam, _ok, _fail])
	if _fail > 0:
		quit(1)
	else:
		print("[paket] PASS")
		quit(0)


func _bir(p: SudokuPaket, v: String, z: String, i: int) -> bool:
	var r := p.bulmaca(v, z, i)
	var ad := "%s/%s#%d" % [v, z, i]
	if not r.get("tamam", false):
		_say("%s kuruldu (%s)" % [ad, r.get("hata", "?")], false)
		return false
	var k: SudokuKural = r["kural"]
	var tahta: PackedInt32Array = r["tahta"]
	var cozum: PackedInt32Array = r["cozum"]
	var c := SudokuCozucu.new(k)
	var iyi := true

	if not k.gecerli_mi(cozum):
		_say("%s saklanan çözüm kuralları sağlıyor" % ad, false)
		iyi = false
	for h in k.hucre_sayisi:
		if tahta[h] != 0 and tahta[h] != cozum[h]:
			_say("%s ipuçları çözümle uyuşuyor" % ad, false)
			iyi = false
			break
	# TEK ÇÖZÜM — bütçe GENİŞ ama sonsuz değil, ve AŞIM BAŞARISIZLIK SAYILIR.
	# Üretici tek-çözümlülüğü hücre hücre kanıtlamıştı; burada tahtanın
	# TAMAMI için yeniden sayılıyor. Bütçe dolarsa "kanıtlandı" demeyiz —
	# kanıtlanamayan bulmaca pakette kalmamalı. (Bütçe yalnız aracın
	# asılmasını engeller; 1962 bulmacanın her biri için sınırsız arama
	# saatler sürerdi ve ilk asılmada rapor hiç çıkmazdı.)
	var s := c.coz(tahta, 2, 20000 * k.n)
	if bool(s["asildi"]):
		_say("%s tek çözüm KANITLANAMADI (bütçe aşıldı)" % ad, false)
		iyi = false
	elif int(s["sayi"]) != 1:
		_say("%s TEK çözümlü (bulunan: %d)" % [ad, int(s["sayi"])], false)
		iyi = false
	elif (s["cozum"] as PackedInt32Array) != cozum:
		_say("%s bulunan çözüm saklananla aynı" % ad, false)
		iyi = false
	# ETİKET = ÖLÇÜM
	var d: Dictionary = c.derece(tahta)
	var olculen: String = String(SudokuCozucu.DERECE_AD[int(d["derece"])])
	if olculen != z:
		_say("%s etiket ölçümle aynı (ölçülen: %s)" % [ad, olculen], false)
		iyi = false
	if iyi:
		_ok += 1
	return iyi
