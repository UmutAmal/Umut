class_name SudokuUretici
extends RefCounted
## ÜRETİCİ — her bulmacayı TEK ÇÖZÜMLÜ kurar ve derecesini ÖLÇER.
##
## ═══════════════════════════════════════════════════════════════════════════
## SIRA NEDEN BU
## ═══════════════════════════════════════════════════════════════════════════
##   1. Boş tahtadan rastgele TAM çözüm            (yalnız grup kuralı)
##   2. Varyantın ek kısıtlarını ÇÖZÜMDEN türet    (kafes/sandviç/parite/…)
##   3. İpuçlarını sil — her silme İKİ koşulu birlikte sağlamalı:
##        a) tahta hâlâ TEK çözümlü (kanıtlanmış, tahmin değil)
##        b) ölçülen derece hedefi AŞMIYOR
##
## 2. adım 1.'den sonra gelmek ZORUNDA: killer toplamı ya da sandviç ipucu
## çözüm bilinmeden yazılamaz. Uydurma bir toplam bulmacayı çözülemez yapar.
##
## ═══════════════════════════════════════════════════════════════════════════
## ZORLUĞU NEDEN SİLME SIRASINDA SINIRLIYORUZ
## ═══════════════════════════════════════════════════════════════════════════
## İlk yazım iki aşamalıydı: önce en aza kadar sil (en zor hâl), sonra hedeften
## zorsa ipucu GERİ EKLE. ÖLÇÜLDÜ ve işe yaramadı: `klasik` hedef=orta
## istendiğinde beş ipucu geri eklendi ve bulmaca "çözülemez"den doğrudan
## "kolay"a atladı — orta ve zor basamakları atlandı. Sebep açık: geri eklenen
## tek bir ipucu zincirin tamamını tek-aday adımlarına çevirebiliyor.
##
## Şimdi derece silme ANINDA sınırlanıyor: hedefi aşan silme geri alınır ve
## sıradaki adaya geçilir. Sonuç, "hedefi aşmayan en indirgenmiş tahta"dır —
## yani tam hedefte ya da bir basamak altında durur, asla üstünde.
##
## Hedefin ALTINDA kalırsa (ör. 6×6 Mini'de "uzman" matematiksel olarak
## çıkmayabilir) etiket GERÇEĞİ söyler ve `hedefe_ulasti` false olur.
## Zorluk etiketi asla uydurulmaz — deponun "ölçemediğini iddia etme" kuralı.
##
## ⚠ DÜĞÜM BÜTÇESİ: tek-çözüm kanıtı bütçeyi aşarsa silme REDDEDİLİR. Yani
## "kanıtlayamadığım tek-çözümlülüğü iddia etmem" — bulmacada bir ipucu fazla
## kalır, bu zararsızdır; kanıtlanmamış bulmaca yayınlamak zararlıdır.

const SIMETRIK := ["klasik", "kosegen", "hiper", "merkez", "mini", "dev"]


## ═══════════════════════════════════════════════════════════════════════════
## İKİ BÜTÇE: SİLME BAŞINA VE BULMACA BAŞINA
## ═══════════════════════════════════════════════════════════════════════════
## Yalnız silme başına bütçe koymak üretimi SINIRLAMAZ: 81 silme denemesinin
## her biri bütçeyi sonuna kadar yerse toplam süre yine kontrolsüzdür. ÖLÇÜLDÜ:
## `ardisik` varyantı (tüm ardışık komşular işaretli → bulmaca ipuçsuz da
## çözülebilir) her silmede tam bütçeyi harcıyor ve üretim bitmiyordu.
##
## Çözüm BULMACA BAŞINA toplam düğüm bütçesi. Bütçe dolunca silme DURUR ve
## elde kalan tahta yayınlanır: daha çok ipuçlu, tamamen geçerli, tek çözümü
## KANITLANMIŞ bir bulmaca. Kaybedilen şey yalnız "en aza indirilmişlik"tir;
## kazanılan şey üretimin HER ZAMAN bitmesi.
##
## Bütçe düğüm sayısıdır, süre değil — aynı tohum her makinede AYNI bulmacayı
## verir. Süreye bağlamak üretimi makineye bağlı, yani tekrarlanamaz yapardı.
static func butce(k: SudokuKural) -> int:
	return 4000 * k.n


## ⚠ BÜTÇE DÜĞÜM SAYAR, AMA DÜĞÜMLERİN FİYATI EŞİT DEĞİL (ölçüldü 2026-11-12).
## Ek kısıtlı varyantlarda aday maskesi her düğümde sıfırdan hesaplanmak
## zorunda (kafes toplamı uzak bir hücre dolunca değişir), ucuz varyantlarda
## artırımlı güncellenir. Ölçülen fark yirmi kat:
##     sandvic  163 000 düğüm → 1,1 sn   (0,007 ms/düğüm · artırımlı)
##     ardisik   83 000 düğüm → 11,8 sn  (0,140 ms/düğüm · tam hesap)
## Tek bir düğüm bütçesi ya ucuz varyantı gereksiz kısar ya pahalı varyantı
## on saniyeye salar. Bütçe bu yüzden fiyata göre ölçeklenir — hedef her
## varyantta ~1-3 saniyelik üretim.
static func toplam_butce(k: SudokuKural) -> int:
	return (300 if k.ek_kisit_var() else 1800) * k.hucre_sayisi


## Tek bulmaca üretir.
## hedef_derece: SudokuCozucu.Teknik (0 kolay · 1 orta · 2 zor · 3 uzman)
static func uret(varyant: String, hedef_derece: int, tohum: int) -> Dictionary:
	var k := SudokuVaryant.kural(varyant, tohum)
	var c0 := SudokuCozucu.new(k)
	var cozum := c0.tam_coz(SudokuVaryant._rng(tohum, SudokuVaryant.T_COZUM))
	if cozum.is_empty() and not k.temel_cozum.is_empty():
		# ⚠ JIGSAW'DA BOŞ TAHTADAN ARAMA SIK SIK BÜTÇEYİ AŞAR (ölçüldü:
		# tohumların üçte biri). Bölge düzeni düzensiz olduğu için arama
		# ağacı klasikten çok daha derin. Ama kuralın YAPISI gereği elimizde
		# zaten geçerli bir çözüm var (`kural.temel_cozum`): bölgeler o
		# çözümü BOZMAYACAK takaslarla üretildi. Aramanın başarısız olması
		# "çözüm yok" değil "rastgele arama bulamadı" demektir; tohumu çöpe
		# atmak israf olurdu.
		#
		# ⚠ BEDELİ ÇEŞİTLİLİKTİR VE BİLİNEREK ÖDENİYOR: bu yola düşen
		# bulmacaların çözümü, kanonik kalıbın permütasyonlarından gelen
		# dar bir aileden çıkar. İpucu silme hâlâ rastgele olduğu için
		# bulmacalar birbirine benzemiyor; yine de jigsaw bulmacalarının
		# yaklaşık üçte biri bu ailedendir.
		cozum = k.temel_cozum
	if cozum.is_empty():
		return {"tamam": false, "hata": "tam çözüm kurulamadı", "varyant": varyant}
	SudokuVaryant.ek_kisit(varyant, k, cozum, tohum)
	var c := SudokuCozucu.new(k)
	if not k.gecerli_mi(cozum):
		# Buraya düşmek ek kısıt türetiminin BOZUK olduğunu gösterir; sessizce
		# geçmek bütün bulmacaları çürütür.
		return {"tamam": false, "hata": "ek kısıt çözümle çelişiyor", "varyant": varyant}

	var bt := butce(k)
	var toplam_bt := toplam_butce(k)
	var harcanan := 0
	var tahta := cozum.duplicate()
	var asim := 0
	var derece_reddi := 0
	var butce_bitti := false
	var rng_sil := SudokuVaryant._rng(tohum, SudokuVaryant.T_SILME)
	for grup in _silme_sirasi(k, SIMETRIK.has(varyant), rng_sil):
		if harcanan >= toplam_bt:
			butce_bitti = true
			break
		# Hücreler SIRA İLE boşaltılır; her biri ayrı sınanır. Biri geçmezse
		# gruptaki hepsi geri konur (simetrik desen bozulmasın).
		var yedek := PackedInt32Array()
		var olur := true
		for h in grup:
			yedek.append(tahta[h])
			tahta[h] = 0
			var s := c.tek_mi(tahta, h, yedek[yedek.size() - 1], bt)
			harcanan += int(s["dugum"])
			if bool(s["asildi"]):
				asim += 1
			if not bool(s["tek"]):
				olur = false
				break
		if olur:
			# TEK çözümlü — şimdi zorluk sınırı
			var d0: Dictionary = c.derece(tahta)
			if int(d0["derece"]) > hedef_derece:
				olur = false
				derece_reddi += 1
		if not olur:
			# ⚠ `yedek.size()`, `grup.size()` DEĞİL: erken çıkışta gruptaki
			# hücrelerin yalnız bir kısmı boşaltılmış ve yedeklenmiş olur.
			# `grup.size()` yazmak yedeğin dışına taşar (ölçüldü: dizin hatası).
			for gi in yedek.size():
				tahta[grup[gi]] = yedek[gi]

	var d: Dictionary = c.derece(tahta)
	var ipucu := 0
	for i2 in k.hucre_sayisi:
		if tahta[i2] != 0:
			ipucu += 1
	return {
		"tamam": true,
		"varyant": varyant,
		"kural": k,
		"cozum": cozum,
		"tahta": tahta,
		"derece": int(d["derece"]),
		"insan_cozer": bool(d["cozuldu"]),
		"hedef": hedef_derece,
		"hedefe_ulasti": int(d["derece"]) == hedef_derece,
		"ipucu": ipucu,
		"butce_asimi": asim,
		"derece_reddi": derece_reddi,
		"butce_bitti": butce_bitti,
		"dugum": harcanan,
		"tohum": tohum,
	}


## PAKETTEN YENİDEN KURULUM — arama YOK.
##
## Paket bir bulmacayı yalnız üç alanla saklar: ipuçlu tahta · çözüm · tohum.
## Varyantın ızgarası (jigsaw bölgeleri dâhil) tohumdan, ek kısıtları (kafes,
## sandviç, parite, ardışık, termo) tohum + ÇÖZÜMDEN yeniden türetilir. Hiçbir
## arama koşmaz; maliyet milisaniyeler.
##
## Bu, paketi küçültmekten daha önemli bir şey yapar: oyundaki kural ile
## paketteki veri TEK KAYNAKTAN gelir. İkisi ayrı yazılsa — paket kafesleri
## saklasa, oyun da kafes çizme kuralını kendi bilse — bir gün ayrışırlar ve
## oyuncu çözülemez bir tahta görür. (Deponun iki `ccg_view.gd` kopyasından
## öğrendiği ders.)
static func kur(varyant: String, tohum: int, tahta: PackedInt32Array,
				cozum: PackedInt32Array) -> Dictionary:
	var k := SudokuVaryant.kural(varyant, tohum)
	if cozum.size() != k.hucre_sayisi or tahta.size() != k.hucre_sayisi:
		return {"tamam": false, "hata": "tahta boyu kuralla uyuşmuyor"}
	SudokuVaryant.ek_kisit(varyant, k, cozum, tohum)
	return {"tamam": true, "varyant": varyant, "kural": k, "tohum": tohum,
			"tahta": tahta, "cozum": cozum}


## Hedef dereceye ulaşana kadar tohum dener. Ulaşamazsa EN YAKIN olanı
## döndürür ve `hedefe_ulasti` false kalır — etiket gerçeği söyler.
static func uret_hedefli(varyant: String, hedef_derece: int, tohum: int,
						 en_cok_deneme: int = 4) -> Dictionary:
	var en_iyi: Dictionary = {}
	for i in en_cok_deneme:
		var r := uret(varyant, hedef_derece, tohum + i * 7919)
		if not r.get("tamam", false):
			continue
		if r["hedefe_ulasti"]:
			return r
		if en_iyi.is_empty() \
				or absi(int(r["derece"]) - hedef_derece) < absi(int(en_iyi["derece"]) - hedef_derece):
			en_iyi = r
	if en_iyi.is_empty():
		return {"tamam": false, "hata": "hiçbir tohum üretmedi", "varyant": varyant}
	return en_iyi


## 180° dönme simetrisi: hücre i'nin eşi (hucre_sayisi - 1 - i). Tek merkez
## hücre kendi eşidir, yalnız bir kez verilir.
##
## ⚠ SİMETRİ İPUCU SİLME ÖZGÜRLÜĞÜNÜ KISAR: çift hâlinde silinemeyen bir eş
## yüzünden tek başına silinebilecek ipucu da kalır. Klasik Sudoku'nun
## tanınmış görünümü bu takasa değer. Ek kısıtlı varyantlarda ızgara deseni
## zaten kafes/termo çizgileriyle belirlendiği için simetri aranmaz.
static func _silme_sirasi(k: SudokuKural, simetrik: bool,
						  rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	if simetrik:
		var gorulen := {}
		for i in k.hucre_sayisi:
			if gorulen.has(i):
				continue
			var es: int = k.hucre_sayisi - 1 - i
			gorulen[i] = true
			if es == i:
				out.append(PackedInt32Array([i]))
			else:
				gorulen[es] = true
				out.append(PackedInt32Array([i, es]))
	else:
		for i2 in k.hucre_sayisi:
			out.append(PackedInt32Array([i2]))
	SudokuVaryant._karistir(out, rng)
	return out
