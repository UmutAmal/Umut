extends SceneTree
## İLMEK — BÖLÜM ÇÖZÜLEBİLİRLİK TESTİ (GDD §9 `solvable` kapısı).
##
## ═══════════════════════════════════════════════════════════════════════════
## BU TEST BİR DAMGAYI TAZELİYOR, BİR DOSYAYI OKUMUYOR
## ═══════════════════════════════════════════════════════════════════════════
## `bolumler.gd` her bölüm için bir `kanit` sayısı taşıyor: üretim sırasında
## BULUNMUŞ bir çözümün hamle sayısı. O sayıyı okuyup "tamam" demek hiçbir
## şey kanıtlamaz — kanıt üretildiği ANA aittir. `kural.gd`de bir sabit,
## parça listesinde bir sıra ya da temizlik koşulu değişirse eski kanıt
## sessizce geçersizleşir ve oyuncu ÇÖZÜLEMEYEN bir bölümle karşılaşır.
## Bu, oyunun bozulmasıdır ve fark etmenin başka yolu yoktur.
##
## Bu yüzden test her koşuda sekiz bölümü YENİDEN ÇÖZÜYOR — oyunun kendi
## modeliyle, oyuncunun yapabileceği hamlelerle.
##
## ⚠ `_initialize()`, `_init()` DEĞİL — otomatik yüklemeler `_init()`
## sırasında henüz kayıtlı değil (künyesi `acilis_test.gd` içinde).

const Kural := preload("res://scripts/core/kural.gd")
const Bolumler := preload("res://scripts/core/bolumler.gd")

## Işın genişliği — arayıcıdakiyle aynı. Dar olursa test, oyunun değil
## ARAMANIN sınırını ölçer ve yalancı kırmızı üretir.
const ISIN := 900

var _gecti := 0
var _kaldi := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_gecti += 1
		print("  ✓ %s" % ad)
	else:
		_kaldi += 1
		print("  ✗ %s — başarısız" % ad)


func _kopya(k: IlmekKural) -> IlmekKural:
	var y := Kural.new()
	y.en = k.en
	y.tahta = k.tahta.duplicate()
	y.teklif = k.teklif.duplicate()
	y.renkler = k.renkler.duplicate()
	y.puan = k.puan
	y.hamle = k.hamle
	y.bitti = k.bitti
	y._rng = RandomNumberGenerator.new()
	y._rng.seed = k._rng.seed
	y._rng.state = k._rng.state
	y._hatlari_kur()
	return y


## Çözüm bulunursa hamle sayısı, bulunamazsa −1.
func _coz(bas: IlmekKural, hedef: int, azami: int) -> int:
	var kat: Array = [{"d": bas, "hat": 0}]
	for derinlik in azami:
		var sonraki: Array = []
		for durum in kat:
			var k: IlmekKural = durum["d"]
			if k.bitti:
				continue
			for i in k.teklif.size():
				if k.teklif[i] < 0:
					continue
				for s in k.en:
					for t in k.en:
						if not k.sigar_mi(k.teklif[i], s, t):
							continue
						var y := _kopya(k)
						if y.koy(i, s, t) < 0.0:
							continue
						var hat: int = int(durum["hat"]) + y.son_temizlenen.size()
						if hat >= hedef:
							return derinlik + 1
						sonraki.append({"d": y, "hat": hat})
		if sonraki.is_empty():
			break
		sonraki.sort_custom(func(a, b):
			if int(a["hat"]) != int(b["hat"]):
				return int(a["hat"]) > int(b["hat"])
			return (a["d"] as IlmekKural).doluluk() \
					< (b["d"] as IlmekKural).doluluk())
		kat = sonraki.slice(0, ISIN)
	return -1


func _bolum_kur(no: int) -> IlmekKural:
	var kunye: Dictionary = Bolumler.kunye(no)
	var k := Kural.new()
	k.kur(int(kunye["tohum"]), Bolumler.IZGARA)
	Bolumler.tahtayi_yaz(k, no)
	return k


func _initialize() -> void:
	print("── İLMEK BÖLÜM TESTİ ──")
	_say("bölüm tablosu ile desen listesi AYNI uzunlukta",
			Bolumler.BOLUMLER.size() == Bolumler.DESENLER.size())
	_say("en az altı bölüm var", Bolumler.sayi() >= 6)

	var tikali_bolum := 0
	for no in Bolumler.sayi():
		var kunye: Dictionary = Bolumler.kunye(no)
		var k := _bolum_kur(no)

		# ── 1. TAHTA GERÇEKTEN BİR PROBLEM Mİ ────────────────────────────
		# ⚠ BOŞ TAHTA DA "ÇÖZÜLEBİLİR"DİR. Bölüm, oyuncunun karşısına
		# KURULMUŞ bir durum koymalı; yoksa Sonsuz kipin kopyasıdır.
		_say("bölüm %d tahtası DOLU başlıyor (%d hücre)"
				% [no + 1, k.doluluk()], k.doluluk() >= 6)

		# ── 2. PROBLEM BAŞTAN GÖRÜNÜYOR MU ──────────────────────────────
		# ⚠ İLK YAZIMDA BU SATIR "başlangıçta TIKALI hat olmalı" diyordu
		# ve ilk dört bölümde kırmızı yandı. Kusur tasarımda değil
		# ÖLÇÜTTEYDİ: "tıkalı hat" DOLU ama gitmeyen hattır; bölüm 1'in
		# alt sırası `rbrbrb..`, yani dolu DEĞİL — dolmaya yakın. İki boş
		# hücresi var ve oyuncunun göreceği problem tam olarak budur.
		# Tıkalı hattı her bölümde şart koşmak, bölüm 1'i bölüm 5'ten
		# SERT yapardı (`umuty-olcut-cozumu-goremez`: ölçüt çözümün bir
		# biçimini tanıyıp ötekini kusur sayıyor).
		#
		# Ölçülen doğru şey: GDD §6'nın sözü — "problem BAŞTAN GÖRÜNÜR".
		# Yani en az bir hat gözle seçilecek kadar dolmuş olmalı.
		var en_dolu := 0
		for s2 in k.en:
			var sat := 0
			var sut := 0
			for t in k.en:
				if k.tahta[s2 * k.en + t] != Kural.BOS:
					sat += 1
				if k.tahta[t * k.en + s2] != Kural.BOS:
					sut += 1
			en_dolu = maxi(en_dolu, maxi(sat, sut))
		var oran := float(en_dolu) / float(k.en)
		_say("bölüm %d: problem BAŞTAN görünüyor (en dolu hat %%%d)"
				% [no + 1, int(oran * 100.0)], oran >= 0.6)
		if not k.tikali_hatlar().is_empty():
			tikali_bolum += 1

		# ── 2b. BEDAVA HAT OLMAMALI ─────────────────────────────────────
		# ⚠ BU DENETİM BİR KUSURDAN DOĞDU. İlk desen kümesinde bölüm 4'ün
		# 2. sütunu başlangıçta DOLU ve ÜÇ İPLİKLİ idi: oyuncunun ilk
		# hamlesi nereye gelirse gelsin o sütun BEDAVA temizleniyordu ve
		# "3 hat" hedefinin biri hediyeydi. Kanıt da o hediyeye
		# dayanıyordu. Tahta kurulurken `koy()` çağrılmadığı için hiçbir
		# şey uyarmıyordu — klasik sessiz yol.
		var bedava := 0
		for s3 in k.en:
			for dikey in [false, true]:
				var maske := 0
				var dolu_mu := true
				for t in k.en:
					var v: int = k.tahta[(t * k.en + s3) if dikey
							else (s3 * k.en + t)]
					if v == Kural.BOS:
						dolu_mu = false
						break
					maske |= 1 << v
				if dolu_mu and maske == (1 << Kural.RENK) - 1:
					bedava += 1
		_say("bölüm %d: başlangıçta BEDAVA temizlenecek hat yok" % (no + 1),
				bedava == 0)

		# ── 3. ASIL KANIT: BÜTÇE İÇİNDE ÇÖZÜLÜYOR MU ─────────────────────
		var hedef: int = int(kunye["hedef"])
		var butce: int = int(kunye["hamle"])
		var n := _coz(k, hedef, butce)
		_say("bölüm %d: %d hat, %d hamle bütçesiyle ÇÖZÜLDÜ (%d hamlede)"
				% [no + 1, hedef, butce, n], n > 0)

		# ── 4. KÜNYEDEKİ KANIT HÂLÂ DOĞRU MU — İKİ YÖNDE ─────────────────
		# ⚠ İLK YAZIMDA DAMGA TEK YÖNLÜYDÜ (`n <= kanit`) ve yalnız bölümün
		# ZORLAŞMASINI yakalıyordu. Oysa `bolumler.gd` künyesinin anlattığı
		# TARİHSEL KUSUR tam tersiydi: bölüm beş hamlelik bütçede BİR
		# hamlede bitiyordu, yani TRIVIALLEŞMİŞTİ. Bir kural değişikliği
		# çözümü KISALTIRSA eski damga yine yeşil kalırdı ve bulmaca
		# sessizce kolaylaşırdı — kapı kendi tarihinin dersini ölçmüyordu.
		# Artık iki yön de denetleniyor: kanıt BİREBİR tutmalı.
		if n > 0:
			_say("bölüm %d: kanıt künyedekiyle BİREBİR (%d = %d)"
					% [no + 1, n, int(kunye["kanit"])], n == int(kunye["kanit"]))
			# Bütçe de kanıta bağlı kalmalı: gevşerse bulmaca kaybolur.
			_say("bölüm %d: bütçe kanıt + 1 (%d = %d + 1)"
					% [no + 1, int(kunye["hamle"]), int(kunye["kanit"])],
					int(kunye["hamle"]) == int(kunye["kanit"]) + 1)

	# ── 4b. KURAL EN AZ ÜÇ BÖLÜMDE BAŞTAN ÖĞRETİLİYOR MU ─────────────────
	# "Tıkalı hat" (DOLU ama gitmeyen) oyunun tek cümlesinin en net hâli.
	# Her bölümde şart değil — ilk bölümler daha yumuşak bir problemle
	# başlıyor — ama hiçbirinde yoksa mod kuralı hiç göstermiyor demektir.
	_say("en az üç bölüm TIKALI hatla başlıyor (%d bölüm)" % tikali_bolum,
			tikali_bolum >= 3)

	# ── 5. KARŞIT SINAMA: TEST "HAYIR" DİYEBİLİYOR MU ────────────────────
	# ⚠ SEKİZ YEŞİL, ÇALIŞAN BİR TEST DEMEK DEĞİL. `_coz` her zaman pozitif
	# dönseydi de sekiz satır yeşil yanardı. Bu yüzden ÇÖZÜLEMEZ olduğunu
	# bildiğimiz bir durum veriliyor: bütçe SIFIR. Test onu reddetmezse
	# yukarıdaki sekiz yeşil yargı değildir (`umuty-karsit-test-kapisi`).
	# ⚠ İLK KARŞIT SINAMAM BOŞ KOŞUYORDU: bütçe 0 verilince
	# `for derinlik in azami` döngüsü gövdeye HİÇ GİRMİYOR ve `_coz`
	# aramanın tek satırını çalıştırmadan −1 dönüyordu. Yani "arama hayır
	# diyebiliyor" değil "döngü boş" kanıtlanmıştı. Artık bütçe, kanıtın
	# BİR EKSİĞİ: arama gerçekten koşuyor, bütün dalları geziyor ve
	# çözümü bulamadan tükenmek zorunda.
	var zor := _bolum_kur(7)
	var kanit7: int = int(Bolumler.kunye(7)["kanit"])
	_say("KARŞIT SINAMA — kanıttan BİR KISA bütçe (%d) REDDEDİLİYOR"
			% (kanit7 - 1),
			_coz(zor, int(Bolumler.kunye(7)["hedef"]), kanit7 - 1) < 0)
	var sahte := _bolum_kur(0)
	_say("KARŞIT SINAMA — sıfır hamlelik bütçe REDDEDİLİYOR",
			_coz(sahte, 1, 0) < 0)
	# İkinci karşıt sinyal: ulaşılamaz hedef (bütün tahtayı temizlemek).
	var sahte2 := _bolum_kur(0)
	_say("KARŞIT SINAMA — ulaşılamaz hedef (99 hat) REDDEDİLİYOR",
			_coz(sahte2, 99, 3) < 0)

	print("\n%d geçti · %d kaldı" % [_gecti, _kaldi])
	if _kaldi == 0:
		print("PASS")
	quit(0 if _kaldi == 0 else 1)
