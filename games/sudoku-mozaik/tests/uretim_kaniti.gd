extends SceneTree
## ÜRETİM KANITI — "içerik bot-kanıtlı olmadan VAR sayılmaz" kuralının
## Sudoku karşılığı.
##
## ═══════════════════════════════════════════════════════════════════════════
## NE KANITLIYOR
## ═══════════════════════════════════════════════════════════════════════════
## Her varyantın her derecesi için üretilen bulmaca:
##   · TEK çözümü var (iki çözümlü bulmaca bulmaca değildir),
##   · o tek çözüm üreticinin sakladığı çözümle AYNI,
##   · hiçbir ipucu çözümle çelişmiyor,
##   · etiketlenen zorluk ÖLÇÜLEN zorluk (etiket uydurulmuyor).
##
## ⚠ ÖNCE KARŞI TESTLER KOŞAR. Bu depoda en pahalı kusur sınıfı "hiçbir şey
## denetlemeyen denetim"dir: killer toplamını hiç okumayan bir çözücü bütün
## killer bulmacalarını "tek çözümlü" diye onaylar ve kapı yeşil yanar.
## Bu yüzden ölçümden önce ölçüm aracının KIRILABİLDİĞİ gösterilir: her ek
## kısıt tek tek bozulur ve kanıt aracı bozulmayı GÖRMEK ZORUNDADIR.

const KOMSU := [[-1, 0], [1, 0], [0, -1], [0, 1]]

var _ok := 0
var _fail := 0


func _say(ad: String, kosul: bool) -> void:
	if kosul:
		_ok += 1
	else:
		_fail += 1
		print("  ✗ %s" % ad)


func _initialize() -> void:
	print("[kanıt] karşı testler — ölçüm aracı kırılabiliyor mu")
	_karsi_testler()
	if _fail > 0:
		print("[kanıt] KARŞI TESTLER DÜŞTÜ — ölçüm güvenilmez, üretim ölçülmedi")
		print("[kanıt] %d geçti · %d BAŞARISIZ" % [_ok, _fail])
		quit(1)
		return
	print("[kanıt] üretim matrisi")
	_uretim_matrisi()
	print("[kanıt] %d geçti · %d başarısız" % [_ok, _fail])
	if _fail > 0:
		quit(1)
	else:
		print("[kanıt] PASS")
		quit(0)


# ══════════════════════════════════════════════════════════════════════════
# KARŞI TESTLER
# ══════════════════════════════════════════════════════════════════════════
func _karsi_testler() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242

	# ── 1. geçerlilik denetimi tekrarı GÖRÜYOR MU ─────────────────────────
	var k := SudokuVaryant.kural("klasik", 4242)
	var c := SudokuCozucu.new(k)
	var tam := c.tam_coz(rng)
	_say("boş tahtadan tam çözüm kuruldu", not tam.is_empty())
	_say("tam çözüm geçerli", k.gecerli_mi(tam))
	var bozuk := tam.duplicate()
	# aynı satırda iki hücreyi eşitle → satır tekrarı
	bozuk[1] = bozuk[0]
	_say("satır tekrarı YAKALANDI", not k.gecerli_mi(bozuk))
	var bozuk2 := tam.duplicate()
	bozuk2[0] = 0
	_say("eksik değer (0) YAKALANDI", not k.gecerli_mi(bozuk2))

	# ── 2. çözüm SAYACI birden fazlayı görüyor mu ─────────────────────────
	var bos := PackedInt32Array()
	bos.resize(k.hucre_sayisi)
	_say("boş tahta çok çözümlü sayıldı", c.coz(bos, 2)["sayi"] >= 2)
	var tek_ipucu := PackedInt32Array()
	tek_ipucu.resize(k.hucre_sayisi)
	tek_ipucu[40] = 5
	_say("tek ipuçlu tahta çok çözümlü sayıldı", c.coz(tek_ipucu, 2)["sayi"] >= 2)
	_say("tam çözüm TEK çözüm sayıldı", c.coz(tam, 2)["sayi"] == 1)

	# ── 3. derece ölçeri uçlarda doğru mu ─────────────────────────────────
	var dtam: Dictionary = c.derece(tam)
	_say("dolu tahta çözülmüş sayılır", bool(dtam["cozuldu"]))
	var dbos: Dictionary = c.derece(bos)
	_say("boş tahta insan tekniğiyle çözülemez sayılır", not bool(dbos["cozuldu"]))

	# ── 4. jigsaw bölgeleri gerçekten bölge mi ────────────────────────────
	for tohum in [1, 2, 3, 7, 11]:
		var kj := SudokuVaryant.kural("jigsaw", tohum)
		# satır+sütun+bölge = 27 grup
		_say("jigsaw(%d) 27 grup" % tohum, kj.gruplar.size() == 27)
		var kapsam := PackedInt32Array()
		kapsam.resize(81)
		var hepsi_dokuz := true
		var hepsi_bitisik := true
		for gi in range(18, kj.gruplar.size()):
			var g: PackedInt32Array = kj.gruplar[gi]
			if g.size() != 9:
				hepsi_dokuz = false
			for h in g:
				kapsam[h] += 1
			if not _bitisik(g, 9):
				hepsi_bitisik = false
		var tam_kapsam := true
		for i in 81:
			if kapsam[i] != 1:
				tam_kapsam = false
		_say("jigsaw(%d) her bölge 9 hücre" % tohum, hepsi_dokuz)
		_say("jigsaw(%d) her hücre TAM BİR bölgede" % tohum, tam_kapsam)
		_say("jigsaw(%d) bölgeler BİTİŞİK" % tohum, hepsi_bitisik)

	# ── 4b. JIGSAW GERÇEKTEN JIGSAW MI — DÜZENLİ KUTU DEĞİL ──────────────
	# ⚠ BU DENETİM BİR KUSURUN ÜSTÜNE YAZILDI (2026-11-12). Yukarıdaki üç
	# ölçüt (27 grup · 9 hücre · tam kapsam · bitişik) DÜZENLİ 3×3 KUTU
	# düzeniyle de SAĞLANIR. Bölge üretici 200/200 tohumda yedek yola
	# düşüyordu ve "PARÇALI" varyantı oyuncuya klasik sudoku veriyordu;
	# testler yeşildi. Ölçüt çözümü göremiyordu.
	var kutu_kume := {}
	for by in [0, 3, 6]:
		for bx in [0, 3, 6]:
			var kg: Array = []
			for dy in 3:
				for dx in 3:
					kg.append((by + dy) * 9 + (bx + dx))
			kg.sort()
			kutu_kume[str(kg)] = true
	var duzenli_tohum := 0
	var denenen := 0
	for tohum2 in range(1, 41):
		var kj2 := SudokuVaryant.kural("jigsaw", tohum2)
		denenen += 1
		var hepsi_kutu := true
		for gi2 in range(kj2.bolge_bas, kj2.bolge_son):
			var g2: Array = Array(kj2.gruplar[gi2])
			g2.sort()
			if not kutu_kume.has(str(g2)):
				hepsi_kutu = false
				break
		if hepsi_kutu:
			duzenli_tohum += 1
	_say("jigsaw bölgeleri DÜZENLİ KUTU DEĞİL (%d/%d tohum kutuya düştü)"
			% [duzenli_tohum, denenen], duzenli_tohum == 0)

	# ── 5. EK KISITLAR GERÇEKTEN DENETLENİYOR MU ──────────────────────────
	# Her birinde: üretilen bulmacanın ek kısıtı BOZULUR, saklanan çözüm artık
	# geçersiz SAYILMALIDIR. Sayılmıyorsa o kısıt hiç okunmuyor demektir.

	# killer: bir kafes toplamını +1 kaydır
	var rk := SudokuUretici.uret("killer", 1, 909)
	if _uretildi("killer", rk):
		var kk: SudokuKural = rk["kural"]
		_say("killer kafes üretildi", kk.kafesler.size() > 0)
		var toplam_hucre := 0
		var tekrar_yok := true
		for kf in kk.kafesler:
			var hc: PackedInt32Array = kf["hucreler"]
			toplam_hucre += hc.size()
			var gor := {}
			var t: int = 0
			for h in hc:
				t += rk["cozum"][h]
				if gor.has(rk["cozum"][h]):
					tekrar_yok = false
				gor[rk["cozum"][h]] = true
			if t != int(kf["toplam"]):
				_say("killer kafes toplamı çözümle uyuşuyor", false)
		_say("killer kafesleri TÜM hücreleri kaplıyor", toplam_hucre == 81)
		_say("killer kafeslerinde değer tekrarı YOK", tekrar_yok)
		var eski: int = int(kk.kafesler[0]["toplam"])
		kk.kafesler[0]["toplam"] = eski + 1
		_say("bozuk kafes toplamı YAKALANDI", not kk.gecerli_mi(rk["cozum"]))
		kk.kafesler[0]["toplam"] = eski
		_say("toplam geri alındı, çözüm yine geçerli", kk.gecerli_mi(rk["cozum"]))
		# DİZİN KURULDU MU: `ek_dizinle()` çağrılmazsa kurallar doğru ama
		# üretim ölçülemez kadar yavaş kalır — ve bu sessizce olur.
		var dizin_tam := true
		for ki2 in kk.kafesler.size():
			for h3 in kk.kafesler[ki2]["hucreler"]:
				if kk._kafes_of[h3] != ki2:
					dizin_tam = false
		_say("kafes dizini kısıt listesiyle tutarlı", dizin_tam)

	# sandviç: bir ipucunu +1 kaydır
	var rs := SudokuUretici.uret("sandvic", 1, 909)
	if _uretildi("sandvic", rs):
		var ks: SudokuKural = rs["kural"]
		_say("sandviç ipucu üretildi", ks.sandvicli_mi())
		var s_i := -1
		for s in ks.n:
			if ks.sandvic_satir[s] >= 0:
				s_i = s
				break
		if s_i >= 0:
			var e: int = ks.sandvic_satir[s_i]
			ks.sandvic_satir[s_i] = e + 1
			_say("bozuk sandviç ipucu YAKALANDI", not ks.gecerli_mi(rs["cozum"]))
			ks.sandvic_satir[s_i] = e
		else:
			_say("sandviç satır ipucu var", false)

	# çift-tek: bir işareti ters çevir
	var rc := SudokuUretici.uret("cifttek", 1, 909)
	if _uretildi("cifttek", rc):
		var kc: SudokuKural = rc["kural"]
		var c_i := -1
		for i in kc.hucre_sayisi:
			if kc.cift_tek[i] != 0:
				c_i = i
				break
		_say("çift-tek işareti üretildi", c_i >= 0)
		if c_i >= 0:
			var e2: int = kc.cift_tek[c_i]
			kc.cift_tek[c_i] = 2 if e2 == 1 else 1
			_say("ters parite işareti YAKALANDI", not kc.gecerli_mi(rc["cozum"]))
			kc.cift_tek[c_i] = e2

	# ardışık: bir işareti SİL → çift yönlü kural artık çözümü reddetmeli
	var ra := SudokuUretici.uret("ardisik", 1, 909)
	if _uretildi("ardisik", ra):
		var ka: SudokuKural = ra["kural"]
		_say("ardışık işareti üretildi", ka.ardisik.size() > 0)
		if ka.ardisik.size() > 0:
			var silinen = ka.ardisik[0]
			ka.ardisik.remove_at(0)
			_say("silinen ardışık işareti YAKALANDI (çift yönlü kural)",
				not ka.gecerli_mi(ra["cozum"]))
			ka.ardisik.insert(0, silinen)
			_say("işaret geri gelince çözüm geçerli", ka.gecerli_mi(ra["cozum"]))
			var ad_dizin := true
			for ci2 in ka.ardisik:
				if not ka._ardisik_kume.has(int(ci2[0]) * ka.hucre_sayisi + int(ci2[1])):
					ad_dizin = false
			_say("ardışık dizini kısıt listesiyle tutarlı", ad_dizin)

	# termo: bir yolu TERS çevir
	var rt := SudokuUretici.uret("termo", 1, 909)
	if _uretildi("termo", rt):
		var kt: SudokuKural = rt["kural"]
		_say("termometre üretildi", kt.termolar.size() > 0)
		if kt.termolar.size() > 0:
			var yol: PackedInt32Array = kt.termolar[0]
			var ters := PackedInt32Array()
			for i in range(yol.size() - 1, -1, -1):
				ters.append(yol[i])
			kt.termolar[0] = ters
			_say("ters çevrilen termometre YAKALANDI", not kt.gecerli_mi(rt["cozum"]))
			kt.termolar[0] = yol

	# ── 6. ÖLÇÜM ARACI İPUCUYU GERÇEKTEN OKUYOR MU ────────────────────────
	# Üretilen bir klasik bulmacanın tek ipucunu YANLIŞ bir değere çevir:
	# çözüm sayısı 0 olmalı. 1 kalırsa ipuçları hiç okunmuyor demektir.
	var rr := SudokuUretici.uret("klasik", 1, 909)
	if _uretildi("klasik", rr):
		var kr: SudokuKural = rr["kural"]
		var cr := SudokuCozucu.new(kr)
		var th: PackedInt32Array = (rr["tahta"] as PackedInt32Array).duplicate()
		var yer := -1
		for i in kr.hucre_sayisi:
			if th[i] != 0:
				yer = i
				break
		if yer >= 0:
			var dogru: int = th[yer]
			th[yer] = 1 + (dogru % 9)
			_say("yanlış ipucu çözümsüz bırakıyor", cr.coz(th, 2)["sayi"] == 0)
			th[yer] = dogru
			_say("ipucu düzeltilince yine tek çözüm", cr.coz(th, 2)["sayi"] == 1)


func _uretildi(ad: String, r: Dictionary) -> bool:
	var t: bool = r.get("tamam", false)
	_say("%s üretimi tamamlandı (%s)" % [ad, r.get("hata", "-")], t)
	return t


## Bir hücre kümesi 4-komşuluk üzerinden bitişik mi?
func _bitisik(g: PackedInt32Array, n: int) -> bool:
	if g.is_empty():
		return false
	var kume := {}
	for h in g:
		kume[h] = true
	var yigin: Array = [g[0]]
	var gorulen := {g[0]: true}
	while not yigin.is_empty():
		var h2: int = yigin.pop_back()
		var s := h2 / n
		var t := h2 % n
		for d in KOMSU:
			var s2: int = s + int(d[0])
			var t2: int = t + int(d[1])
			if s2 < 0 or s2 >= n or t2 < 0 or t2 >= n:
				continue
			var kom: int = s2 * n + t2
			if kume.has(kom) and not gorulen.has(kom):
				gorulen[kom] = true
				yigin.append(kom)
	return gorulen.size() == g.size()


# ══════════════════════════════════════════════════════════════════════════
# ÜRETİM MATRİSİ
# ══════════════════════════════════════════════════════════════════════════
func _uretim_matrisi() -> void:
	var toplam_ms := 0
	for v in SudokuVaryant.ADLAR:
		var satir := "  %-9s" % v
		for hedef in 4:
			var t0 := Time.get_ticks_msec()
			var r := SudokuUretici.uret_hedefli(v, hedef, 1000 + hedef * 31, 3)
			var ms := Time.get_ticks_msec() - t0
			toplam_ms += ms
			if not r.get("tamam", false):
				_say("%s/%d üretildi" % [v, hedef], false)
				satir += "   ----"
				continue
			var k: SudokuKural = r["kural"]
			var c := SudokuCozucu.new(k)
			var tahta: PackedInt32Array = r["tahta"]
			var cozum: PackedInt32Array = r["cozum"]

			_say("%s/%d çözüm geçerli" % [v, hedef], k.gecerli_mi(cozum))
			var sonuc := c.coz(tahta, 2)
			_say("%s/%d TEK çözüm" % [v, hedef], int(sonuc["sayi"]) == 1)
			_say("%s/%d bulunan çözüm saklanan çözümle aynı" % [v, hedef],
				(sonuc["cozum"] as PackedInt32Array) == cozum)
			var ipucu_dogru := true
			var ipucu := 0
			for i in k.hucre_sayisi:
				if tahta[i] == 0:
					continue
				ipucu += 1
				if tahta[i] != cozum[i]:
					ipucu_dogru = false
			_say("%s/%d ipuçları çözümle uyuşuyor" % [v, hedef], ipucu_dogru)
			# ⚠ EŞİK VARYANTA GÖRE DEĞİŞİR, VE BU ÖLÇÜLDÜ.
			# İlk yazım "ipucu > 0" diyordu ve `killer/uzman` düştü: üretici
			# SIFIR rakam ipucuyla tek çözümlü bir killer üretti. Bu bir kusur
			# DEĞİL — basılı killer sudoku'ların çoğu hiç rakam vermez, bilgi
			# kafes toplamlarında taşınır. Eşik yanlıştı, içerik doğruydu.
			# Rakam dışı bilgi taşıyan varyantlarda ipucu 0 olabilir; yalnız
			# grup kuralıyla çalışan varyantlarda 0 ipucu ASLA tek çözümlü
			# olamaz, orada eşik > 0 kalır.
			var bilgili: bool = not k.kafesler.is_empty() or k.sandvicli_mi() \
				or k.ardisik_acik or not k.termolar.is_empty()
			var alt_sinir: int = 0 if bilgili else 1
			_say("%s/%d ipucu sayısı anlamlı (%d<=n<%d)" % [
					v, hedef, alt_sinir, k.hucre_sayisi],
				ipucu >= alt_sinir and ipucu < k.hucre_sayisi)
			# ETİKET = ÖLÇÜM: dereceyi yeniden ölç, kayıtla aynı olmalı
			var d2: Dictionary = c.derece(tahta)
			_say("%s/%d etiket ölçümle aynı" % [v, hedef],
				int(d2["derece"]) == int(r["derece"]))
			satir += "  %d/%d%s" % [int(r["derece"]), hedef,
				"" if r["hedefe_ulasti"] else "*"]
		print(satir)
	print("  (ölçülen derece/hedef · * = hedefe ulaşılamadı, etiket GERÇEĞİ söyler)")
	print("  toplam üretim süresi: %.1f sn" % (toplam_ms / 1000.0))
