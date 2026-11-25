class_name OkeyBot
extends RefCounted
## BOT — dört zorluk seviyesi, HER BOT AYRI AYARLANABİLİR.
##
## Kullanıcı isteği: "acemi / normal / zor / uzman şeklinde botlara karşı olacak ve
## zorluklar ayrı ayrı ayarlanabilecek". Bu yüzden zorluk oyuna değil BOT BAŞINA
## verilir; masada acemi ile uzman aynı anda oturabilir.
##
## ZORLUK NE DEĞİŞTİRİR — asıl eksen DEĞERLENDİRME KALİTESİ:
##   1. DERİN BAKIŞ : üst seviyeler eli GERÇEKTEN perlere bölerek değerlendirir
##                    (kaç taş bir pere giriyor); alt seviyeler yalnız komşuluk sayar.
##                    Okeydeki gerçek beceri farkı budur.
##   2. GÖRÜŞ       : değerlendirmenin gürültüsü — acemi yanlış taşı atabilir
##   3. HAFIZA/RİSK : atılanları takip edip rakibe yarayan taşı tutma
##
## İLK SÜRÜM BURADA YANILDI: zorluğu yalnız hafıza+risk ekseninde kurmuştum ve
## ölçüm merdivenin KIRIK olduğunu gösterdi —
##     Normal vs Acemi %69.8 ✓ · Zor vs Normal %49.3 ✗ · Uzman vs Zor %45.7 ✗
## Sebep: risk cezası (±2.0) el kalitesi farkından (~1–3 puan) büyüktü ve üst
## seviye botun İYİ hamlesini eziyordu. Risk ağırlığı kısıldı, asıl fark derin
## değerlendirmeye taşındı.

enum Level { ACEMI, KOLAY, NORMAL, ZOR, UZMAN }

const LEVEL_NAMES := ["Acemi", "Kolay", "Normal", "Zor", "Uzman"]

## seviye → {görüş, hafıza, risk}
## BEŞ SEVİYE. Kullanıcı "fark büyüyecekse 5 zorluk olabilir" dedi; beş kademe
## hem daha ince ayar hem daha belirgin merdiven verir. Eksenler:
##   deep  : eli GERÇEKTEN perlere bölerek değerlendiriyor mu (asıl beceri)
##   vision: değerlendirmenin gürültüsü (1.0 = gürültüsüz)
##   memory: atılan taşları takip oranı
##   risk  : rakibe yarayacak taşı tutma eğilimi
const PROFILE := {
	Level.ACEMI:  {"vision": 0.30, "memory": 0.0,  "risk": 0.0,  "keep_pair": false, "deep": false},
	Level.KOLAY:  {"vision": 0.55, "memory": 0.15, "risk": 0.05, "keep_pair": false, "deep": false},
	Level.NORMAL: {"vision": 0.80, "memory": 0.40, "risk": 0.15, "keep_pair": true,  "deep": false},
	Level.ZOR:    {"vision": 0.94, "memory": 0.75, "risk": 0.25, "keep_pair": true,  "deep": true},
	# UZMAN RİSKİ 0,35 → 0,25 (ZOR ile aynı), ÖLÇÜMLE. Derin dal düzeltilince
	# (bkz. `_hand_score`) risk cezası yeniden baskın hâle geldi ve **Uzman
	# Zor'a kaybetmeye başladı: %48,2.** Bu, bu dosyanın başlığında anlatılan
	# kusurun aynısının geri gelmesiydi — o zaman da "risk cezası el kalitesi
	# farkından büyüktü". 0,25'e çekilince merdiven düzeldi (%55,8).
	# 0,25 ile 0,20 ONDALIĞINA KADAR aynı sonucu verdi, yani bu aralıkta risk
	# ölçülebilir bir fark yaratmıyor; tavan 0,25'tir ve risk artık ZOR'dan
	# sonra YÜKSELMEZ — beceri ekseni `vision`/`memory`/`deep`, risk değil.
	Level.UZMAN:  {"vision": 1.00, "memory": 1.00, "risk": 0.25, "keep_pair": true,  "deep": true},
}

## ═══════════════════════════════════════════════════════════════════════════
## KİŞİLİK — BECERİDEN AYRI, VERİDEN GELİR
## ═══════════════════════════════════════════════════════════════════════════
##
## ÇEKİRDEK FİİL KUSURU: okeyde asıl oyun "rakibi okumak"tır, ama kişilik
## taşıyan tek durum `level` idi — beş seviyelik bir GÜÇ MERDİVENİ. Aynı
## seviyedeki iki bot birebir aynı politikayı izliyordu; ayrıldıkları tek şey
## RNG tohumuydu. Varsayılan masa üç NORMAL bot, yani oyuncu **üç klonla**
## oynuyordu. Okunacak bir şey yoksa okuma fiili de yoktur.
##
## BECERİ ≠ KİŞİLİK. `vision`/`deep` beceri eksenidir ve `ladder_test.gd` onu
## koruyor. Kişilik AYNI BECERİDE farklı tercih demektir; aşağıdaki alanlar
## `PROFILE`'ı EZMEZ, üstüne SAPMA uygular. Merdiven bozulmaz.
##
## Beş alanın beşi de ZATEN VAR OLAN karar noktalarının sabitleridir.
var kisilik: Dictionary = {}

## Kişilikten bir alan; yoksa varsayılan. Tek okuma kapısı olması şart:
## iki ayrı yol olsaydı biri kişiliği unutur ve bot sessizce varsayılana dönerdi.
func _k(alan: String, varsayilan: float) -> float:
	return float(kisilik.get(alan, varsayilan))


## ═══════════════════════════════════════════════════════════════════════════
## KURAL SETİ — BOT HANGİ OYUNU OYNADIĞINI BİLMELİ
## ═══════════════════════════════════════════════════════════════════════════
##
## `_hand_score` ve `_melded_tiles` KLASİK OKEYE göre yazılmıştı: seri de küme
## de sayıyor, üçlü peri geçerli varsayıyordu. On altı varyantta bu sessizce
## yanlış oynatır ve fark ölçülebilir:
##   · Renk Okeyi'nde küme per DEĞİLDİR — bot küme toplayıp eli bitiremez
##   · Sayı Okeyi'nde seri per DEĞİLDİR — bot seri toplayıp eli bitiremez
##   · Dörtlü Okey'de üçlü per DEĞİLDİR — bot "tam per" sanıp taş atar
##   · Yedi Çift'te per HİÇ yoktur — bot çift toplamak yerine per kovalar
## Bunların hiçbiri çökme üretmez; el hiç bitmez, o kadar. En pahalı hata türü.
##
## `kural` BOŞSA KLASİK OKEYDİR — eski çağrılar (ve altı eski test) aynen çalışır.
var kural: Dictionary = {}

func _kb(alan: String, varsayilan: bool) -> bool:
	return bool(kural.get(alan, varsayilan))

func _ki(alan: String, varsayilan: int) -> int:
	return int(kural.get(alan, varsayilan))

## Bu varyantta el YALNIZ çiftle mi bitiyor? (Yedi Çift, Çift 101)
## Öyleyse per aramak boşa emektir; bot çift toplamalı.
func _cift_modu() -> bool:
	return not _kb("per_bitis", true) and _ki("cift_bitis", 0) > 0

var level: int = Level.NORMAL
var _rng := RandomNumberGenerator.new()
var _seen: Dictionary = {}      # hafıza: hangi taşlar masada görüldü

func _init(lv := Level.NORMAL, seed_value := 0) -> void:
	level = lv
	_rng.seed = seed_value if seed_value != 0 else lv * 7717 + 13

func profile() -> Dictionary:
	return PROFILE[level]

## Çekme kararı: soldakinin attığı taş işime yarıyor mu?
func want_discard(hand: Array, tile: OkeyTile, indicator: OkeyTile) -> bool:
	if tile == null:
		return false
	if tile.is_joker(indicator):
		return true                       # joker HER seviyede alınır
	var before := _hand_score(hand, indicator)
	var after := _hand_score(hand + [tile], indicator)
	var gain: float = after - before
	# GÖRÜŞ: düşük seviyede kazanç bazen fark edilmez
	if _rng.randf() > float(profile()["vision"]):
		return false
	# 101 AÇILMA İŞTAHI: açılmamış bot yüksek taşı DAHA İSTEKLİ alır.
	# Ölçüldü: botlar 101 barajına takılıyordu (%33'ü 76-100 arasında kalıyor) ve
	# sebebi kısmen atılan yüksek taşları reddetmeleriydi. Açılmamak 202 ceza
	# demek olduğu için o taşı almak neredeyse her zaman kârlıdır.
	if hoard_high and tile.number >= 9:
		return gain > -0.6
	# ÇEKME EŞİĞİ kişilikten: toplayıcı bot her turda atıktan alır (0,05),
	# seçici bot çoğunu reddeder (1,35). Oyuncunun GÖRDÜĞÜ fark budur —
	# soldakinin attığını kimin aldığı her turda ekranda.
	return gain > _k("cekme_esigi", 0.5)

## Atılacak taşın elindeki indeksi.
## 101'de bot açılmadıysa YÜKSEK taşları tutar. Sebebi kural: açılmak 101 puan
## ister ve hiç açılmamak 202 ceza demektir; düşük taşları elde tutmak iki kez
## kaybettirir. Bu bayrak açık değilken bot normal okey gibi oynar.
var hoard_high := false

func choose_discard(hand: Array, indicator: OkeyTile) -> int:
	# AMAÇ: atıldıktan sonra GERİYE EN İYİ EL kalan taşı seç.
	#
	# İLK SÜRÜMDE BU TERSTİ (`if v < best_val`): kalan eli en KÖTÜ yapan taşı
	# seçiyordu, yani bot işine yarayan taşı atıp çöpü tutuyordu. Ölçüldü: 40 elin
	# 40'ı yığın bitimiyle berabere kapandı ve el sonunda taşların yalnız 1.9/14'ü
	# perlenmişti. Amaç fonksiyonunu çevirmek bu davranışı tamamen değiştirir.
	var best := 0
	var best_val := -INF
	for i in hand.size():
		var t: OkeyTile = hand[i]
		if t.is_joker(indicator):
			continue                      # joker asla atılmaz
		var rest: Array = hand.duplicate()
		rest.remove_at(i)
		var v: float = _hand_score(rest, indicator)
		# RİSK: rakibe yarayacak taşı atmak puanı DÜŞÜRÜR (yüksek seviyede daha çok)
		# BESLEME/OKUMA: düşük besleyen bot rakibe yarayan taşı vermez.
		# "Bu bot bana taş vermiyor" hissi buradan doğar.
		v -= _danger(t) * float(profile()["risk"]) * 0.6 \
			* (0.4 + _k("besleme", 0.5) * 1.6)
		# GÖRÜŞ: düşük seviyede değerlendirme gürültülü — acemi yanlış taş atabilir
		v += _rng.randf_range(-1.0, 1.0) * (1.0 - float(profile()["vision"])) * 4.0
		# 101 AÇILMA BASKISI: açılmamışken yüksek taş atmak barajı uzaklaştırır
		if hoard_high and not t.is_false_joker:
			v -= float(t.number) * 0.22
		# ── ATIŞ CESARETİ ─────────────────────────────────────────────────
		# Attığı taşların büyüklüğü. Atık yığını herkese açıktır — okeyin
		# gerçek kanıt tahtası budur, kişiliğin en görünür kanalı.
		#
		# ── ÖLÇEK ÖLÇÜLEREK SEÇİLDİ ───────────────────────────────────────
		# İlk katsayı 0,40 idi ve test "bu eksen davranışı değiştirmiyor —
		# ölü alan" dedi. Sebep ölçüldü: aynı elde `_hand_score(rest)`
		# yayılması **4,00 puan**, benim terimim en fazla 2,34 çıkıyordu.
		# Yani eksen yalnız uçlarda (0,05 ve 0,95) bir şey değiştiriyor,
		# aradaki 22 kişilik için hiçbir etkisi yoktu.
		#
		# 0,55: 13 numaralı taşta ±3,2 puan — el puanı yayılmasının (4,00)
		# üstünde, yani seçimi gerçekten çevirebiliyor. Gürültüden
		# (NORMAL'de ±0,8, ACEMİ'de ±2,8) de büyük, yani görünür.
		v -= float(t.number) * (_k("atis_cesareti", 0.5) - 0.5) * 0.55
		if v > best_val:
			best_val = v
			best = i
	return best

## Masada bir taş göründü — hafızaya yaz (seviyeye göre).
func note_seen(tile: OkeyTile) -> void:
	if tile == null or _rng.randf() > float(profile()["memory"]):
		return
	var k := "%d-%d" % [tile.color, tile.number]
	_seen[k] = int(_seen.get(k, 0)) + 1

## Bu taşı atmak ne kadar tehlikeli? (rakip topluyorsa yüksek)
func _danger(t: OkeyTile) -> float:
	if t.is_false_joker:
		return 10.0
	var k := "%d-%d" % [t.color, t.number]
	# komşu sayılar masada az görüldüyse rakip o seriyi topluyor olabilir
	var near := 0
	for d in [-1, 1]:
		var kk := "%d-%d" % [t.color, t.number + d]
		near += int(_seen.get(kk, 0))
	return 1.0 if near == 0 else 0.0

## Elin "iyilik" puanı — kaç taş bir perin parçası durumunda.
## Tam çözümleme pahalı olurdu; burada UCUZ ama anlamlı bir yaklaşım kullanılır:
## ikili/üçlü komşuluklar sayılır.
func _hand_score(hand: Array, indicator: OkeyTile) -> float:
	var jokers := 0
	var by_color := {}
	var by_num := {}
	for t in hand:
		var ot := t as OkeyTile
		if ot.is_joker(indicator):
			jokers += 1
			continue
		var ck := ot.color
		if not by_color.has(ck):
			by_color[ck] = []
		(by_color[ck] as Array).append(ot.number)
		var nk := ot.number
		if not by_num.has(nk):
			by_num[nk] = []
		(by_num[nk] as Array).append(ot.color)
	# DERİN DEĞERLENDİRME (Zor/Uzman): eli gerçekten perlere böl ve perlenen taş
	# sayısını puanla. Komşuluk saymak "2 ve 3 yan yana" der ama "bu üçlü zaten
	# tam bir per" ile "iki taş boşta" arasındaki farkı göremez — asıl beceri odur.
	# ÇİFT KİPİ: per yolu kapalıysa elin iyiliği ÇİFT SAYISIDIR. Komşuluk saymak
	# bu varyantta tamamen yanlış sinyal verir (5-6-7 hiçbir işe yaramaz).
	if _cift_modu():
		return float(OkeyMeld.cift_sayisi(hand, indicator)) * 3.0
	# ── DERİN DEĞERLENDİRME KISMİ İLERLEMEYİ SİLMİYOR, ÜSTÜNE EKLİYOR ───────
	#
	# ÖLÇÜLDÜ (2026-09-30): eskiden derin dal YALNIZ tamamlanmış perleri
	# döndürüyordu (`_melded_tiles * 2.0 + jokers * 1.5`) ve aşağıdaki komşuluk
	# puanını hiç kullanmıyordu. Sonuç bir BASAMAK FONKSİYONU: "pere bir taş
	# kalmış" ile "elimde çöp var" derin bot için AYNI puan. Tırmanacak eğim
	# olmayınca bot aday atışlar arasında rastgele dolaşıyor ve eli bitiremiyordu.
	#
	# Ekranda görünen sonuç: dört Zor botun masasında ellerin **%40'ı**, dört
	# Uzman botunkinde **%42'si** kazananı olmadan kapanıyordu — oysa dört
	# Normal botta bu oran **%3**. Yani oyuncunun zorluğu yükseltmesinin ödülü,
	# oyunlarının sonuçlanmaması oluyordu. (`deep` kapatılınca %40 → %0 düştü;
	# sebebin bu dal olduğu böyle kanıtlandı.)
	#
	# Hipotez eleme notu: önce `risk` ekseninden şüphelendim (0,25/0,35 →
	# 0,15 denendi) ve beraberlik %40 → %38, yani sebep O DEĞİLDİ.
	#
	# Düzeltme silmek değil TOPLAMAK: tam perler ağır basar (taş başına 2,0),
	# kısmi ilerleme yarı ağırlıkla eğimi verir. Böylece derin bot hem "bu
	# üçlü zaten tam bir per" der hem "bu ikili tamamlanmaya yakın" görür.
	var derin: bool = bool(profile().get("deep", false))
	var kismi: float = 0.5 if derin else 1.0
	var score := float(jokers) * (1.5 if derin else 3.0)
	if derin:
		score += float(_melded_tiles(hand, indicator)) * 2.0
	var min_per := _ki("min_per", 3)
	var seri_ac := _kb("seri_var", true)
	var kume_ac := _kb("kume_var", true)
	# seriler
	for c in (by_color if seri_ac else {}):
		var nums: Array = (by_color[c] as Array).duplicate()
		nums.sort()
		var run := 1
		for i in range(1, nums.size()):
			if nums[i] == nums[i - 1] + 1:
				run += 1
				# TAM PER OLMAYA NE KADAR YAKIN: eşik `min_per`den türetilir.
				# Sabit "3'te 2 puan" yazmak Dörtlü Okey'de üçlüyü tam per gibi
				# ödüllendirir ve bot eli asla bitiremez.
				score += (1.0 if run < min_per else 2.0) * kismi
			elif nums[i] != nums[i - 1]:
				run = 1
	# kümeler
	for n in (by_num if kume_ac else {}):
		var cols: Array = by_num[n]
		var uniq := {}
		for c in cols:
			uniq[c] = true
		var k: int = uniq.size()
		if k >= 2:
			score += (1.0 if k < min_per else 2.5) * kismi
	# ÇİFT TUTMA: 7 çift ihtimalini kollamak orta seviyeden itibaren
	if bool(profile()["keep_pair"]):
		for n in by_num:
			var cols2: Array = by_num[n]
			var seen := {}
			for c in cols2:
				if seen.has(c):
					score += 0.6 * kismi
				seen[c] = true
	return score


## Elde kaç taş TAM bir perin parçası?
##
## HIZ NOTU: ilk sürüm taş NESNELERİ üzerinde dörtlü iç içe döngüyle tarıyordu —
## O(n⁴). Bu, her aday atış için (15 kez) her turda çağrıldığından merdiven testi
## zaman aşımına uğradı. Burada sayaç sözlüğü üzerinde açgözlü tarama yapılır:
## önce kümeler (aynı sayı, farklı renk), sonra seriler (aynı renk, ardışık).
## Kesin en iyi bölümleme değil ama SIRALAMA için tutarlı ve ~50 kat hızlı.
func _melded_tiles(hand: Array, indicator: OkeyTile) -> int:
	var jokers := 0
	var c := {}
	for t in hand:
		var ot := t as OkeyTile
		if ot.is_joker(indicator):
			jokers += 1
			continue
		var k: int = ot.color * 100 + ot.number
		c[k] = int(c.get(k, 0)) + 1
	var total := 0
	# PER TANIMI VARYANTTAN GELİR: en az taş sayısı ve hangi per türlerinin
	# geçerli olduğu. Sabit 3 yazmak Dörtlü Okey'de botu kandırırdı.
	var min_per := maxi(_ki("min_per", 3), 2)
	var kume_ac := _kb("kume_var", true)
	var seri_ac := _kb("seri_var", true)

	# 1) KÜMELER — aynı sayıdan `min_per`+ farklı renk
	for n in (range(1, 14) if kume_ac else []):
		var cols: Array = []
		for col in 4:
			if int(c.get(col * 100 + n, 0)) > 0:
				cols.append(col * 100 + n)
		if cols.size() >= min_per:
			for k in cols:
				c[k] = int(c[k]) - 1
				if int(c[k]) == 0:
					c.erase(k)
			total += cols.size()
		elif cols.size() == min_per - 1 and jokers > 0 and cols.size() > 0:
			for k in cols:
				c[k] = int(c[k]) - 1
				if int(c[k]) == 0:
					c.erase(k)
			jokers -= 1
			total += min_per

	# 2) SERİLER — aynı renkte ardışık `min_per`+
	for col in (range(4) if seri_ac else []):
		var run: Array = []
		for n in range(1, 15):
			var k: int = col * 100 + n
			if n <= 13 and int(c.get(k, 0)) > 0:
				run.append(k)
			else:
				if run.size() >= min_per:
					for kk in run:
						c[kk] = int(c[kk]) - 1
						if int(c[kk]) == 0:
							c.erase(kk)
					total += run.size()
				elif run.size() == min_per - 1 and jokers > 0 and run.size() > 0:
					for kk in run:
						c[kk] = int(c[kk]) - 1
						if int(c[kk]) == 0:
							c.erase(kk)
					jokers -= 1
					total += min_per
				run = []
	return total


# ── 101 OKEY DAVRANIŞI ───────────────────────────────────────────────────────
##
## BOTLAR 101'İ HİÇ OYNAMIYORDU: `game.open_melds` ve `add_to_meld` çağrılmıyordu,
## yani botlar açılmıyor, işlemiyor, sadece taş çekip atıyorlardı. Sonuç: 101'de
## insan tek başına açılıyor, rakipler hiç açılmadığı için her el 202 ceza yiyor
## ve oyun anlamsızlaşıyordu. Bu bir denge sorunu değil, EKSİK OYUNCU sorunuydu.
##
## SEVİYEYE GÖRE AÇILMA EŞİĞİ: uzman bot 101'i görür görmez açar (açılmamak 202
## ceza demektir); acemi bot fazladan bekler ve fırsatı kaçırır — gerçek acemi
## oyuncunun en sık hatası budur.

## Bot 101'de açılmayı denemeli mi, deneyecekse hangi perlerle?
## Döner: {"kind": "seri"/"cift"/"", "groups": [...]}
## BARAJ VE ÇİFT EŞİĞİ DIŞARIDAN GELİR: 51 · 101 · 151 · 30 · 1 — beş ayrı
## varyantta beş ayrı sayı. 101'i sabit yazmak diğer dördünde botu ya hiç
## açtırmaz (30'luk masada 101 bekler) ya da geçersiz açılış denettirir.
func plan_open(hand: Array, indicator: OkeyTile, meld_value: Callable,
		baraj := 101, cift_esik := 5) -> Dictionary:
	# ÇİFT KİPİNDE SERİ ARAMA: Çift 101'de seri yolu KAPALI, aramak boşa iş.
	if _cift_modu() or baraj <= 0:
		var only_pairs := _collect_pairs(hand, indicator)
		if cift_esik > 0 and only_pairs.size() >= cift_esik:
			return {"kind": "cift", "groups": only_pairs}
		return {"kind": "", "groups": []}
	var runs := _collect_runs(hand, indicator)
	var total := 0
	for g in runs:
		total += int(meld_value.call(g))
	# eşik: uzman tam 101'de açar, acemi ekstra pay bekler (fırsat kaçırır)
	# UZMAN PAY BEKLEMEZ: vision 1.0 → margin 0, yani 101'i tam görünce açar.
	# Ölçümde %1'lik bir grup 101'i geçtiği hâlde açılamıyordu; sebebi bu paydı.
	# AÇILIŞ İŞTAHI: 101'i görür görmez mi açıyor, yoksa 130+ mi bekliyor.
	# 101'de en güçlü kanal — masaya per ne zaman ve kaç puanla çıktığı.
	# PAY BARAJLA ÖLÇEKLENİR: 101'de 18 puanlık pay makul, 30'luk masada aynı pay
	# barajı %60 büyütürdü. Oran sabit, sayı değil.
	var margin := int((1.0 - float(profile()["vision"])) * 18.0 * float(baraj) / 101.0) \
		+ int(_k("acilis_payi", 0.0) * float(baraj) / 101.0)
	if total >= baraj + margin and runs.size() > 0:
		return {"kind": "seri", "groups": runs}
	var pairs := _collect_pairs(hand, indicator)
	if cift_esik > 0 and pairs.size() >= cift_esik:
		return {"kind": "cift", "groups": pairs}
	return {"kind": "", "groups": []}

## Açılmış bot, elindeki hangi taşı masaya işleyebilir? Döner: elindeki indeks veya -1.
## Sadece DERİN gören seviyeler işler — işleme, elini eritmenin en hızlı yolu ve
## acemi oyuncu bunu fark etmez.
func plan_meld(hand: Array, indicator: OkeyTile, can_add: Callable) -> int:
	if not bool(profile().get("deep", false)):
		return -1
	for i in hand.size():
		if bool(can_add.call(i)):
			return i
	return -1

## Per topla — ÖNCE UZUN olanlar.
##
## İLK SÜRÜM YALNIZ 3'LÜ ARIYORDU ve bu 101 barajını fiilen ulaşılmaz yapıyordu:
## ölçüldü, botların yalnız %8'i açılabildi. 10-11-12-13 serisi 46 puan eder ama
## 3'lü arayan algoritma onu 10-11-12 (33) olarak alıp 13'ü boşa atıyordu. Uzun
## perleri önce toplamak toplam değeri belirgin yükseltir.
## Eldeki TAM PERLER (açma, sonradan serme ve "DİZ" düğmesi bunu kullanır).
##
## KAMUYA AÇIK: `main.gd` aynı işi ayrı bir üçlü tarayıcıyla yapıyordu ve o
## tarayıcı YALNIZ ÜÇLÜ buluyordu (dörtlü dalı `continue` ile ölüydü). İki ayrı
## per toplayıcı olması demek, biri kural setini unutunca oyuncunun elinin
## botunkinden başka dizilmesi demek. Tek kapı.
func perleri_topla(hand: Array, indicator: OkeyTile) -> Array:
	return _collect_runs(hand, indicator)

func _collect_runs(hand: Array, indicator: OkeyTile) -> Array:
	var pool: Array = hand.duplicate()
	var out: Array = []
	# EN KISA PER VARYANTTAN GELİR: Dörtlü Okey'de 3'lü toplamak geçersiz per
	# üretir, `open_melds` onu reddeder ve bot hiç açılamaz.
	var min_per := maxi(_ki("min_per", 3), 2)
	var boylar: Array = []
	for w in range(5, min_per - 1, -1):
		boylar.append(w)
	for want in boylar:
		var changed := true
		while changed:
			changed = false
			var found := _find_meld(pool, indicator, want)
			if not found.is_empty():
				out.append(found)
				for t in found:
					pool.erase(t)
				changed = true
	return out

## `want` uzunluğunda geçerli bir per bul (yoksa boş dizi).
func _find_meld(pool: Array, indicator: OkeyTile, want: int) -> Array:
	var n: int = pool.size()
	if n < want:
		return []
	var idx: Array = []
	return _combo_search(pool, indicator, want, 0, idx)

func _combo_search(pool: Array, indicator: OkeyTile, want: int, start: int,
		cur: Array) -> Array:
	if cur.size() == want:
		var g: Array = []
		for i in cur:
			g.append(pool[i])
		return g if OkeyMeld.is_valid_meld(g, indicator, kural) else []
	for i in range(start, pool.size()):
		cur.append(i)
		var r := _combo_search(pool, indicator, want, i + 1, cur)
		cur.pop_back()
		if not r.is_empty():
			return r
	return []

func _collect_pairs(hand: Array, indicator: OkeyTile) -> Array:
	var pool: Array = hand.duplicate()
	var out: Array = []
	var i := 0
	while i < pool.size():
		var a := pool[i] as OkeyTile
		var found := -1
		for j in range(i + 1, pool.size()):
			var b := pool[j] as OkeyTile
			if a.is_joker(indicator) or b.is_joker(indicator):
				continue
			if a.color == b.color and a.number == b.number:
				found = j
				break
		if found >= 0:
			out.append([pool[i], pool[found]])
			pool.remove_at(found)
			pool.remove_at(i)
		else:
			i += 1
	return out
