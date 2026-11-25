class_name IlmekKural
extends RefCounted
## İLMEK — ÇEKİRDEK KURAL. SAF MANTIK, DÜĞÜM YOK.
##
## ═══════════════════════════════════════════════════════════════════════════
## ⚠ BU DOSYA `tools/qa/denge_bp.py` MODELİNİN "mekik_secim" KISITIYLA
## AYNISIDIR. AYRILAMAZ.
## ═══════════════════════════════════════════════════════════════════════════
## Oyunun özgünlük iddiası, o kapının "E3 · MEKİK + RENK SEÇİMİ GEÇTİ
## (3/3)" yargısına dayanıyor. Kapı neyi ölçtüyse oyun onu uygulamak
## zorunda; sayılar ya da kural ayrışırsa kapının verdiği yargı BU OYUN
## İÇİN GEÇERSİZDİR. Bir sabiti değiştirmek isteyen önce
## `python3 tools/qa/denge_bp.py` koşturur.
##
## Ölçülen yargı (çıktı: /Volumes/ZA/.umuty-log/bp_kapi7.txt):
##     E3 → GEÇTİ 3/3 · 7×7 +%67,1 · 8×8 +%56,0 · 9×9 +%54,0
##     ★ pozitif kontrol 3/3 · ★ negatif kontrol 3/3 → kapı iki yönlü kanıtlı
##
## ═══════════════════════════════════════════════════════════════════════════
## TEK CÜMLE
## ═══════════════════════════════════════════════════════════════════════════
## Dolu bir sıra kendiliğinden gitmez — ÜÇ İPLİĞİN ÜÇÜNÜ de taşıyorsa gider.
##
## ⚠ EŞİK PAZARLIK KONUSU DEĞİL. "En az iki renk" (E2) ölçüldü ve DÜŞTÜ:
## kazanç +%13,7 → −%1,5'e çöküyor, yani kural dekora dönüşüyor. Zorluk
## başka kaldıraçlardan gelir (GDD §5), eşikten değil.

## ── ÖLÇÜLMÜŞ SABİTLER — `denge_bp.py` ile birebir ──────────────────────────
const RENK := 3                 ## iplik sayısı
const TEKLIF := 3               ## aynı anda teklif edilen parça
const BOS := -1

## ⚠ TEKLİF SAYISI = RENK SAYISI, VE BU BİR BAĞ.
## Eşitlik bozulursa permütasyon kurulamaz ve oyun SESSİZCE rastgele renge
## (kapıdaki "E" adayı) döner. E'nin ölçülen farkı: mutlak puan tabanın
## %57'si yerine %38'i, tıkalı hat yükü 0,15 yerine 0,48. Yani sessiz
## geri düşüş oyunu ölçülebilir biçimde kötüleştirir ve sebebi görünmez.
## Depo bu kusur sınıfını pahalıya öğrendi (`umuty-sessiz-yol-kusurlari`).

## Tür standardı: Block Blast ailesi parçaları DÖNDÜRMEZ, bu yüzden her
## dönme ayrı bir parça olarak listelenir. Küme yayınlanmış oyunlardaki
## dağılımı taklit eder: tekli ve ikili çok, 3×3 az.
## ⚠ SIRA `denge_bp.py` İLE AYNI OLMAK ZORUNDA: tohumdan üretilen parça
## dizisi indise bağlı; sıra değişirse aynı tohum başka oyun verir ve
## Günlük kip bozulur.
const PARCALAR: Array = [
	[Vector2i(0, 0)],
	[Vector2i(0, 0), Vector2i(0, 1)], [Vector2i(0, 0), Vector2i(1, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)],
	[Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1)],
	[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 0), Vector2i(2, 1)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 1)],
	[Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2)],
	[Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 0), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2),
	 Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2),
	 Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 2)],
]

## ── DURUM ──────────────────────────────────────────────────────────────────
var en := 8                     ## ızgara kenarı (7 · 8 · 9)
var tahta: PackedInt32Array = PackedInt32Array()
var teklif: Array[int] = []     ## parça indisi · −1 = oynandı
var renkler: Array[int] = []    ## teklifin iplikleri (permütasyon)
var puan := 0.0
var hamle := 0
var bitti := false

## Son hamlenin künyesi — his ve okunurluk katmanı bunu okur.
var son_temizlenen: Array = []  ## temizlenen hatların hücre dizileri
var son_tikali: Array = []      ## DOLU AMA GİTMEYEN hatlar (bu hamleden sonra)
## ⚠ `son_puan` DİYE BİR ALAN YOK — ARTIK. Vardı, `koy()` her hamlede
## yazıyordu ve HİÇBİR YERDE OKUNMUYORDU (`olu_deger.py` yakaladı).
## Arayüz hamlenin künyesini `son_temizlenen.size()` üzerinden okuyor
## (kaç HAT gitti), puandan değil — ödül metni de ses de hat sayısına
## bağlı. Yazılıp okunmayan alan, ileride birinin "demek ki bu değer
## güncel" diye güvenebileceği bir tuzaktır.

var _rng := RandomNumberGenerator.new()
var _satirlar: Array = []
var _sutunlar: Array = []


func kur(tohum: int, kenar := 8) -> void:
	en = clampi(kenar, 5, 12)
	_rng.seed = tohum
	tahta = PackedInt32Array()
	tahta.resize(en * en)
	tahta.fill(BOS)
	puan = 0.0
	hamle = 0
	bitti = false
	son_temizlenen = []
	son_tikali = []
	_hatlari_kur()
	_yenile()


func _hatlari_kur() -> void:
	_satirlar = []
	_sutunlar = []
	for s in en:
		var sat: Array[int] = []
		var sut: Array[int] = []
		for t in en:
			sat.append(s * en + t)
			sut.append(t * en + s)
		_satirlar.append(sat)
		_sutunlar.append(sut)


## Üç yeni parça. ⚠ RENKLER PERMÜTASYON: oyuncu her turda üç ipliği de
## görür. Bu kuralı YUMUŞATMAZ, oyuncunun ELİNİ büyütür — ölçüldü, mutlak
## puanı tabanın %38'inden %57'sine çıkarıyor ve kazancı düşürmüyor.
func _yenile() -> void:
	assert(TEKLIF == RENK,
			"İlmek permütasyon istiyor: TEKLIF ile RENK eşit olmalı.")
	teklif = []
	for i in TEKLIF:
		teklif.append(_rng.randi_range(0, PARCALAR.size() - 1))
	renkler = []
	for i in RENK:
		renkler.append(i)
	# Fisher–Yates — `Array.shuffle()` motorun GLOBAL rastgelesini kullanır
	# ve tohumu YOK SAYAR; Günlük kip o yolda herkeste farklı çıkardı.
	for i in range(renkler.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var g: int = renkler[i]
		renkler[i] = renkler[j]
		renkler[j] = g


## ── YERLEŞİM ───────────────────────────────────────────────────────────────
## Parçanın (s, t) köşesine yerleşip yerleşemeyeceği.
func sigar_mi(parca_no: int, s: int, t: int) -> bool:
	for h in PARCALAR[parca_no]:
		var hs: int = s + h.x
		var ht: int = t + h.y
		if hs < 0 or hs >= en or ht < 0 or ht >= en:
			return false
		if tahta[hs * en + ht] != BOS:
			return false
	return true


## Bu teklifin ızgarada yerleşebileceği HERHANGİ bir yer var mı?
func yeri_var_mi(i: int) -> bool:
	if i < 0 or i >= teklif.size() or teklif[i] < 0:
		return false
	for s in en:
		for t in en:
			if sigar_mi(teklif[i], s, t):
				return true
	return false


## Oyun tıkandı mı — ÜÇ teklifin hiçbiri hiçbir yere sığmıyorsa.
func tikandi_mi() -> bool:
	for i in teklif.size():
		if teklif[i] >= 0 and yeri_var_mi(i):
			return false
	return true


## ── TEMİZLİK — OYUNUN TEK CÜMLESİ ──────────────────────────────────────────
## Hat DOLU olmalı VE üç ipliği de taşımalı.
func _hat_dolu(hat: Array) -> bool:
	for h in hat:
		if tahta[h] == BOS:
			return false
	return true


func _hat_uc_iplik(hat: Array) -> bool:
	var g := 0
	for h in hat:
		var v: int = tahta[h]
		if v >= 0:
			g |= 1 << v
	return g == (1 << RENK) - 1


## Şu anda DOLU ama üç ipliği taşımadığı için gitmeyen hatlar.
## ⚠ ARAYÜZ BUNU OKUMAK ZORUNDA. Kuralı öğreten tek şey, tıkalı hattın
## EKSİK İPLİĞİN RENGİNDE nabız atması (GDD §7). Bu liste olmadan oyuncu
## "oyun bozuk" sanır ve sebebi mekanik zannedilir.
func tikali_hatlar() -> Array:
	var out: Array = []
	for hat in _satirlar + _sutunlar:
		if _hat_dolu(hat) and not _hat_uc_iplik(hat):
			out.append(hat)
	return out


## Bir hatta EKSİK olan iplikler (bit maskesi değil, indis dizisi).
func eksik_iplikler(hat: Array) -> Array[int]:
	var g := 0
	for h in hat:
		var v: int = tahta[h]
		if v >= 0:
			g |= 1 << v
	var out: Array[int] = []
	for r in RENK:
		if (g & (1 << r)) == 0:
			out.append(r)
	return out


## ── HAMLE ──────────────────────────────────────────────────────────────────
## Parçayı koy. Döndürür: bu hamlenin puanı (0 = temizlik yok).
## ⚠ GEÇERSİZ HAMLE SESSİZCE YUTULMAZ: −1 döner ve çağıran bunu AYIRT
## edebilir. Sessizce 0 dönmek "hamle oldu ama puan yok" ile aynı görünür.
func koy(i: int, s: int, t: int) -> float:
	if bitti or i < 0 or i >= teklif.size() or teklif[i] < 0:
		return -1.0
	if not sigar_mi(teklif[i], s, t):
		return -1.0
	var renk: int = renkler[i]
	for h in PARCALAR[teklif[i]]:
		tahta[(s + h.x) * en + (t + h.y)] = renk
	teklif[i] = -1
	hamle += 1

	# Zincirleme temizlik: bir temizlik başka bir hattı tamamlamaz ama
	# döngü yine de kuruluyor — kural gelecekte değişirse yapı hazır olsun
	# diye DEĞİL, kesişen satır/sütunun AYNI geçişte sayılması için.
	son_temizlenen = []
	var kazanc := 0.0
	var gider: Dictionary = {}
	for hat in _satirlar + _sutunlar:
		if _hat_dolu(hat) and _hat_uc_iplik(hat):
			son_temizlenen.append(hat)
			kazanc += float(hat.size())
			for h in hat:
				gider[h] = true
	for h in gider:
		tahta[h] = BOS
	puan += kazanc
	son_tikali = tikali_hatlar()

	var kalan := false
	for j in teklif.size():
		if teklif[j] >= 0:
			kalan = true
			break
	if not kalan:
		_yenile()
	bitti = tikandi_mi()
	return kazanc


## Tahtadaki dolu hücre sayısı — doluluk göstergesi ve ölçüm için.
func doluluk() -> int:
	var n := 0
	for h in tahta.size():
		if tahta[h] != BOS:
			n += 1
	return n
