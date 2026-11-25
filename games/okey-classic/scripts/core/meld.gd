class_name OkeyMeld
extends RefCounted
## PER ÇÖZÜMLEYİCİ — bir el geçerli perlere bölünebiliyor mu?
##
## Okey uygulamalarının en çok bozulduğu yer burasıdır, çünkü problem basit bir
## kontrol değil ARAMA problemidir: jokerler herhangi bir taşın yerine geçebildiği
## için "hangi joker nereye" kombinatorik olarak denenmelidir.
##
## GEÇERLİ PER TÜRLERİ (KLASİK)
##   SERİ  : aynı renkte 3+ ardışık sayı. 1-2-3 ve 11-12-13 geçerli.
##           12-13-1 DE GEÇERLİDİR — Türk okeyinde 1, 13'ün üstüne gelebilir.
##           Ama 13-1-2 GEÇERSİZDİR: sarma yalnız bir kez, 1 dizinin SONUNDA olabilir.
##   KÜME  : aynı sayı, 3 veya 4 FARKLI renk. Aynı renkten iki taş kümede olamaz.
##
## JOKER: sahte okey ve o elin okeyi. İkisi de herhangi bir taşın yerine geçer.
##
## ── KURAL SÖZLÜĞÜ (16 VARYANT) ─────────────────────────────────────────────
## Bu dosya artık "klasik okey"i değil, VERİLEN KURAL SETİNİ uygular. Tüm giriş
## noktaları isteğe bağlı bir `kural` sözlüğü alır; BOŞ SÖZLÜK KLASİK OKEYDİR,
## yani eski çağrılar (ve eski testler) aynen çalışır.
##   seri_var / kume_var : per türlerini kapatır ("Renk Okeyi" yalnız seri,
##                         "Sayı Okeyi" yalnız küme)
##   sarma               : 12-13-1 sarmasını kapatır
##   min_per             : perin en az taş sayısı ("Dörtlü Okey" 4)
##   el_boyu             : bitiş elindeki taş sayısı (11 / 12 / 14)
##   cift_bitis          : N birebir çiftle bitiş ("Yedi Çift Okeyi" 7)
##   per_bitis           : perlerle bitişi tamamen kapatır
##   kontrat             : o elin sözleşmesi [en az küme, en az seri]
##                         ("Kontrat Okeyi" — el el değişir)

const MIN_RUN := 3

## Kural sözlüğünü eksiksiz hâle getirir. TEK KAPI OLMASI ŞART: iki ayrı yerde
## varsayılan yazılsaydı biri unutulur ve kural sessizce başka bir varyantınki
## olurdu — bu depoda tam bu sınıf hata (test tüketiciden gevşek) daha önce
## arenaları sessizce boş bıraktı.
static func _norm(kural: Dictionary) -> Dictionary:
	return {
		"el_boyu": int(kural.get("el_boyu", 14)),
		"seri_var": bool(kural.get("seri_var", true)),
		"kume_var": bool(kural.get("kume_var", true)),
		"sarma": bool(kural.get("sarma", true)),
		"min_per": maxi(int(kural.get("min_per", MIN_RUN)), 2),
		"per_bitis": bool(kural.get("per_bitis", true)),
		"cift_bitis": int(kural.get("cift_bitis", 7 if kural.is_empty() else 0)),
		"kontrat": (kural.get("kontrat_el", []) as Array),
		"joker_cezasi": int(kural.get("joker_cezasi", 25)),
	}

## Bir el (el_boyu taş) perlere bölünebiliyor mu?
##
## `kural` boşsa KLASİK OKEY: 14 taş, seri+küme, sarma serbest, 7 çift geçerli.
static func can_finish(tiles: Array, indicator: OkeyTile, kural := {}) -> bool:
	var K := _norm(kural)
	if tiles.size() != int(K["el_boyu"]):
		return false
	# ÇİFTTEN BİTİŞ: yalnız o yolu açan varyantlarda. Klasikte 7 çift geçerlidir;
	# "Yedi Çift Okeyi"nde TEK yoldur; 101'de bu yol `game.gd` üzerinden gider.
	if int(K["cift_bitis"]) > 0 and _cift_bitis(tiles, indicator, int(K["cift_bitis"])):
		return true
	if not bool(K["per_bitis"]):
		return false
	var jokers := 0
	var normal: Array = []
	for t in tiles:
		if (t as OkeyTile).is_joker(indicator):
			jokers += 1
		else:
			normal.append(t)
	var kontrat: Array = K["kontrat"]
	var need_k: int = int(kontrat[0]) if kontrat.size() >= 2 else 0
	var need_s: int = int(kontrat[1]) if kontrat.size() >= 2 else 0
	return _partition(_counts(normal), jokers, K, 0, 0, need_k, need_s)

## Verilen taş kümesi TEK BAŞINA geçerli bir per mi? (açılan perler ve işleme için)
static func is_valid_meld(tiles: Array, indicator: OkeyTile, kural := {}) -> bool:
	var K := _norm(kural)
	if tiles.size() < int(K["min_per"]):
		return false
	var jokers := 0
	var normal: Array = []
	for t in tiles:
		if (t as OkeyTile).is_joker(indicator):
			jokers += 1
		else:
			normal.append(t)
	if bool(K["seri_var"]) and _is_run(normal, jokers, K):
		return true
	return bool(K["kume_var"]) and _is_group(normal, jokers, K)

## Bu per bir KÜME mi? (sözleşme sayımı ve arayüz için)
static func is_group_meld(tiles: Array, indicator: OkeyTile, kural := {}) -> bool:
	var K := _norm(kural)
	var jokers := 0
	var normal: Array = []
	for t in tiles:
		if (t as OkeyTile).is_joker(indicator):
			jokers += 1
		else:
			normal.append(t)
	return bool(K["kume_var"]) and normal.size() > 0 and _is_group(normal, jokers, K)

# ── iç yardımcılar ───────────────────────────────────────────────────────────

## renk-sayı → adet sözlüğü
static func _counts(normal: Array) -> Dictionary:
	var c := {}
	for t in normal:
		var k: int = (t as OkeyTile).color * 100 + (t as OkeyTile).number
		c[k] = int(c.get(k, 0)) + 1
	return c

static func _total(counts: Dictionary) -> int:
	var s := 0
	for v in counts.values():
		s += int(v)
	return s

## GERİ İZLEMELİ BÖLÜMLEME: kalan en küçük taştan başlayarak seri ya da küme kur.
## En küçükten başlamak arama uzayını daraltır — o taş MUTLAKA bir perde yer almalı,
## dolayısıyla ondan başlamayan dallar zaten çözümsüzdür.
##
## `kume_say`/`seri_say` KONTRAT OKEYİ için taşınır: bölünüş bulmak yetmez,
## bölünüşün TÜRÜ de o elin sözleşmesini karşılamalıdır. Sözleşmesiz
## varyantlarda ikisi de 0 istenir ve ek maliyet getirmez.
static func _partition(counts: Dictionary, jokers: int, K: Dictionary,
		kume_say: int, seri_say: int, need_k: int, need_s: int) -> bool:
	var min_per: int = int(K["min_per"])
	var left := _total(counts)
	if left == 0:
		# Kalan jokerler ancak kendi başlarına bir per oluşturacak kadar çoksa
		# geçerli (bu destede en çok 2 joker var, yani pratikte hepsi kullanılmalı).
		if jokers != 0 and jokers < min_per:
			return false
		var ek := 1 if jokers >= min_per else 0
		# Yalnız jokerden kurulu per hem küme hem seri sayılabilir; eksik olanı kapatır.
		return kume_say + ek >= need_k and seri_say + ek >= need_s \
			if ek == 0 or need_k + need_s == 0 \
			else (kume_say + ek >= need_k and seri_say >= need_s) \
				or (kume_say >= need_k and seri_say + ek >= need_s)
	if left + jokers < min_per:
		return false

	var keys: Array = counts.keys()
	keys.sort()
	var k: int = keys[0]
	var col: int = int(k / 100.0)
	var num: int = k % 100

	# ── A) KÜME denemeleri: aynı sayı, farklı renkler ────────────────────────
	if bool(K["kume_var"]):
		var same_num: Array = []
		for c in 4:
			var kk := c * 100 + num
			if int(counts.get(kk, 0)) > 0:
				same_num.append(kk)
		# min_per..4 taşlı kümeleri dene; eksikleri jokerle tamamla
		for size in range(min_per, 5):
			for use_j in range(0, mini(jokers, size - 1) + 1):
				var need: int = size - use_j
				if need < 1 or need > same_num.size():
					continue
				# `need` kadar farklı renk seç — en küçük anahtarlı taş MUTLAKA içinde olmalı
				var chosen := _pick_with_first(same_num, k, need)
				for combo in chosen:
					var nc := counts.duplicate()
					for kk2 in combo:
						nc[kk2] = int(nc[kk2]) - 1
						if int(nc[kk2]) == 0:
							nc.erase(kk2)
					if _partition(nc, jokers - use_j, K, kume_say + 1, seri_say,
							need_k, need_s):
						return true

	if not bool(K["seri_var"]):
		return false

	# ── B) SERİ denemeleri: aynı renk, ardışık sayılar ───────────────────────
	# En küçük taş serinin BAŞI olmak zorunda değildir (12-13-1 sarmasında 1 sondadır),
	# ama sıralama renk-sonra-sayı olduğu için o renkteki en küçük sayıdır; seri ondan
	# başlar. Sarma durumu ayrıca ele alınır.
	for length in range(min_per, 14):
		for use_j in range(0, mini(jokers, length - 1) + 1):
			var nc2 := counts.duplicate()
			var ok := true
			var jleft := use_j
			for step in length:
				var n2 := num + step
				if n2 > 13:
					ok = false
					break
				var kk3 := col * 100 + n2
				if int(nc2.get(kk3, 0)) > 0:
					nc2[kk3] = int(nc2[kk3]) - 1
					if int(nc2[kk3]) == 0:
						nc2.erase(kk3)
				elif jleft > 0:
					jleft -= 1
				else:
					ok = false
					break
			if ok and jleft == 0 and _partition(nc2, jokers - use_j, K,
					kume_say, seri_say + 1, need_k, need_s):
				return true
	# ── C) SARMALI SERİ: ...12-13-1 (1 dizinin SONUNDA) ──────────────────────
	if num == 1 and bool(K["sarma"]):
		for length in range(min_per, 14):
			for use_j in range(0, mini(jokers, length - 1) + 1):
				var nc3 := counts.duplicate()
				var ok3 := true
				var jl3 := use_j
				# 1'i al, sonra 13'ten geriye doğru length-1 taş
				var k1 := col * 100 + 1
				if int(nc3.get(k1, 0)) > 0:
					nc3[k1] = int(nc3[k1]) - 1
					if int(nc3[k1]) == 0:
						nc3.erase(k1)
				elif jl3 > 0:
					jl3 -= 1
				else:
					ok3 = false
				if ok3:
					for step in range(1, length):
						var n3 := 14 - step        # 13, 12, 11 …
						if n3 < 1:
							ok3 = false
							break
						var kk4 := col * 100 + n3
						if int(nc3.get(kk4, 0)) > 0:
							nc3[kk4] = int(nc3[kk4]) - 1
							if int(nc3[kk4]) == 0:
								nc3.erase(kk4)
						elif jl3 > 0:
							jl3 -= 1
						else:
							ok3 = false
							break
				if ok3 and jl3 == 0 and _partition(nc3, jokers - use_j, K,
						kume_say, seri_say + 1, need_k, need_s):
					return true
	return false

## `first` mutlaka içinde olacak şekilde `need` boyutlu tüm alt kümeler.
static func _pick_with_first(pool: Array, first: int, need: int) -> Array:
	var rest: Array = []
	for x in pool:
		if x != first:
			rest.append(x)
	var out: Array = []
	_combos(rest, need - 1, 0, [], out)
	var res: Array = []
	for c in out:
		var v: Array = [first]
		v.append_array(c)
		res.append(v)
	return res

static func _combos(pool: Array, need: int, start: int, cur: Array, out: Array) -> void:
	if cur.size() == need:
		out.append(cur.duplicate())
		return
	for i in range(start, pool.size()):
		cur.append(pool[i])
		_combos(pool, need, i + 1, cur, out)
		cur.pop_back()

static func _is_run(normal: Array, jokers: int, K: Dictionary) -> bool:
	var min_per: int = int(K["min_per"])
	if normal.is_empty():
		return jokers >= min_per
	var col: int = (normal[0] as OkeyTile).color
	var nums: Array = []
	for t in normal:
		if (t as OkeyTile).color != col:
			return false
		var n: int = (t as OkeyTile).number
		if nums.has(n):
			return false            # aynı sayı seride iki kez olamaz
		nums.append(n)
	nums.sort()
	# düz seri
	var gaps := 0
	for i in range(1, nums.size()):
		gaps += nums[i] - nums[i - 1] - 1
	if gaps <= jokers and nums.size() + jokers >= min_per and nums[-1] <= 13:
		return true
	# sarmalı seri: 1'i 13'ün üstüne taşı
	if nums.has(1) and bool(K["sarma"]):
		var alt: Array = []
		for n in nums:
			alt.append(14 if n == 1 else n)
		alt.sort()
		var g2 := 0
		for i in range(1, alt.size()):
			g2 += alt[i] - alt[i - 1] - 1
		return g2 <= jokers and alt.size() + jokers >= min_per
	return false

static func _is_group(normal: Array, jokers: int, K: Dictionary) -> bool:
	var min_per: int = int(K["min_per"])
	if normal.is_empty():
		return jokers >= min_per
	var num: int = (normal[0] as OkeyTile).number
	var cols: Array = []
	for t in normal:
		if (t as OkeyTile).number != num:
			return false
		var c: int = (t as OkeyTile).color
		if cols.has(c):
			return false            # aynı renk kümede iki kez olamaz
		cols.append(c)
	var total: int = normal.size() + jokers
	return total >= min_per and total <= 4

## N ÇİFTLE BİTİŞ: `n` adet birebir aynı taş çifti. Perlerle karışmaz.
## Joker tek kalan taşı çifte tamamlar; artan jokerler kendi aralarında eşleşir.
static func _cift_bitis(tiles: Array, indicator: OkeyTile, n: int) -> bool:
	return cift_sayisi(tiles, indicator) >= n

## Eldeki çift sayısı — jokerler dâhil. Ayrı fonksiyon çünkü 101 ailesinde
## masaya açılmış çiftlerle toplanır (`game.gd`).
static func cift_sayisi(tiles: Array, indicator: OkeyTile) -> int:
	var jokers := 0
	var c := {}
	for t in tiles:
		var ot := t as OkeyTile
		if ot.is_joker(indicator):
			jokers += 1
			continue
		var k := ot.color * 100 + ot.number
		c[k] = int(c.get(k, 0)) + 1
	var pairs := 0
	var singles := 0
	for v in c.values():
		pairs += int(v) / 2
		singles += int(v) % 2
	var use := mini(jokers, singles)
	pairs += use
	jokers -= use
	pairs += jokers / 2
	return pairs


## ── ARTIK DEĞERİ (VURUŞ OKEYİ) ─────────────────────────────────────────────
##
## "Vuruş Okeyi"nde el, TAM perlenmeden de bitirilebilir: perlere girmeyen
## taşların toplam değeri eşiğin altındaysa oyuncu vurur. Bu yüzden "bölünüyor
## mu" sorusunun yanında "EN AZ NE KADAR ARTAR" sorusunun da yanıtı gerekir.
##
## AÇGÖZLÜ ÇÖZÜM YETMEZ: açgözlü tarama artığı FAZLA hesaplayabilir ve oyuncunun
## kurala göre HAKKI OLAN vuruşu reddederdi. Sessiz ret, oyuncuya "oyun bozuk"
## dedirten türden bir kusurdur. Bu yüzden gerçek en küçük artık aranır;
## hatırlama (memo) sözlüğü ile 15 taşta rahat koşar.
static func artik_degeri(tiles: Array, indicator: OkeyTile, kural := {}) -> int:
	var K := _norm(kural)
	var jokers := 0
	var normal: Array = []
	for t in tiles:
		if (t as OkeyTile).is_joker(indicator):
			jokers += 1
		else:
			normal.append(t)
	var memo := {}
	return _min_artik(_counts(normal), jokers, K, memo)

static func _anahtar(counts: Dictionary, jokers: int) -> String:
	var keys: Array = counts.keys()
	keys.sort()
	var parts: Array = []
	for k in keys:
		parts.append("%d:%d" % [k, int(counts[k])])
	return "|".join(PackedStringArray(parts)) + "#%d" % jokers

static func _min_artik(counts: Dictionary, jokers: int, K: Dictionary,
		memo: Dictionary) -> int:
	var min_per: int = int(K["min_per"])
	if _total(counts) == 0:
		return jokers * int(K["joker_cezasi"])
	var ak := _anahtar(counts, jokers)
	if memo.has(ak):
		return int(memo[ak])
	var keys: Array = counts.keys()
	keys.sort()
	var k: int = keys[0]
	var col: int = int(k / 100.0)
	var num: int = k % 100

	# a) bu taşı ARTIK bırak
	var nc0 := counts.duplicate()
	nc0[k] = int(nc0[k]) - 1
	if int(nc0[k]) == 0:
		nc0.erase(k)
	var best: int = num + _min_artik(nc0, jokers, K, memo)

	# b) bu taşı bir KÜMEYE koy
	if bool(K["kume_var"]):
		var same_num: Array = []
		for c in 4:
			if int(counts.get(c * 100 + num, 0)) > 0:
				same_num.append(c * 100 + num)
		for size in range(min_per, 5):
			for use_j in range(0, mini(jokers, size - 1) + 1):
				var need: int = size - use_j
				if need < 1 or need > same_num.size():
					continue
				for combo in _pick_with_first(same_num, k, need):
					var nc := counts.duplicate()
					for kk in combo:
						nc[kk] = int(nc[kk]) - 1
						if int(nc[kk]) == 0:
							nc.erase(kk)
					best = mini(best, _min_artik(nc, jokers - use_j, K, memo))

	# c) bu taşı bir SERİYE koy
	if bool(K["seri_var"]):
		for length in range(min_per, 14):
			for use_j in range(0, mini(jokers, length - 1) + 1):
				var nc2 := counts.duplicate()
				var ok := true
				var jleft := use_j
				for step in length:
					var n2 := num + step
					if n2 > 13:
						ok = false
						break
					var kk2 := col * 100 + n2
					if int(nc2.get(kk2, 0)) > 0:
						nc2[kk2] = int(nc2[kk2]) - 1
						if int(nc2[kk2]) == 0:
							nc2.erase(kk2)
					elif jleft > 0:
						jleft -= 1
					else:
						ok = false
						break
				if ok and jleft == 0:
					best = mini(best, _min_artik(nc2, jokers - use_j, K, memo))
		if num == 1 and bool(K["sarma"]):
			for length2 in range(min_per, 14):
				for use_j2 in range(0, mini(jokers, length2 - 1) + 1):
					var nc3 := counts.duplicate()
					var ok3 := true
					var jl3 := use_j2
					nc3[k] = int(nc3[k]) - 1
					if int(nc3[k]) == 0:
						nc3.erase(k)
					for step2 in range(1, length2):
						var n3 := 14 - step2
						if n3 < 1:
							ok3 = false
							break
						var kk4 := col * 100 + n3
						if int(nc3.get(kk4, 0)) > 0:
							nc3[kk4] = int(nc3[kk4]) - 1
							if int(nc3[kk4]) == 0:
								nc3.erase(kk4)
						elif jl3 > 0:
							jl3 -= 1
						else:
							ok3 = false
							break
					if ok3 and jl3 == 0:
						best = mini(best, _min_artik(nc3, jokers - use_j2, K, memo))
	memo[ak] = best
	return best
