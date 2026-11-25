extends RefCounted
## BÖLÜM HARİTASI — 56 oyunu yedi bölüme ayırır, yıldız ve kilit verir.
##
## ═══════════════════════════════════════════════════════════════════════════
## NEDEN VAR — "SIRADA NE VAR" CEVABI YOKTU
## ═══════════════════════════════════════════════════════════════════════════
##
## ÖLÇÜLDÜ: hub 56 oyunu TEK bir ızgarada gösteriyor. Oyuncu için sıralama
## yok, ilerleme yok, bitiş yok — hepsi aynı anda açık. Bu, içerik bolluğunun
## ilerleme gibi okunmadığı durumdur: oyuncu ilk 5 oyunu oynar, kalan 51'i
## "daha var" diye erteler ve bırakır. Disney Solitaire'in ayrıştırıcısı tam
## olarak bölüm haritası: aynı oyunlar, sıralı ve kilitli.
##
## ═══════════════════════════════════════════════════════════════════════════
## YILDIZ MEVCUT VERİDEN — UYDURMA "PAR" YOK
## ═══════════════════════════════════════════════════════════════════════════
##
## `solitaire_view.gd` her zaferde `<oyun>_wins`, `_best_moves`, `_best_time`
## yazıyor. Hamle/süre "par" değerleri depoda YOK; uydurulursa yıldız oyuncuya
## haksız görünür. Bu yüzden yıldız yalnız ZAFER SAYISINDAN gelir ve eşikler
## `mastery.gd` ile aynı geometrik dizidir (1 · 3 · 10). Sonradan gerçek par
## değerleri eklenirse `yildiz()` tek yerde değişir.
##
## ═══════════════════════════════════════════════════════════════════════════
## KİLİT KURALI
## ═══════════════════════════════════════════════════════════════════════════
##
## Bir bölüm, önceki bölümün yıldızlarının %40'ı toplanınca açılır. Tamamı
## istenirse oyuncu tek zor oyunda takılır ve ilerleme durur; hiçbiri
## istenmezse bölüm anlamsızlaşır. %40, 8 oyunluk bölümde ~10 yıldız demek:
## yani bölümü "gezmek" yeter, "kusursuzlaştırmak" gerekmez.
##
## İlk bölüm her zaman açıktır.

const BOLUM_BASI := 8
const KILIT_ORANI := 0.40

## Bölümler konuya göre gruplanır, alfabetik değil: oyuncu "klasik iskambil"
## bölümünde klasik iskambil bekler. Anahtarlar `mastery.gd::anahtar()` ile
## aynı biçimde yazılmalı (küçük harf, Türkçe harf ASCII'ye inmiş).
const BOLUMLER := [
	{"ad": "KLASİK İSKAMBİL", "oyunlar": [
		"klondike", "spider", "freecell", "pyramid", "tripeaks",
		"golf", "scorpion", "yukon"]},
	{"ad": "SABIR OYUNLARI", "oyunlar": [
		"canfield", "fortythieves", "indieslies", "king", "busy",
		"bosluklar", "siraduellosu", "sirayigini"]},
	{"ad": "RUMEY AİLESİ", "oyunlar": [
		"rummy500", "ginrummy", "kanasta", "budala", "pisti",
		"batak", "krible", "yaniv"]},
	{"ad": "MASA OYUNLARI", "oyunlar": [
		"blackjack", "holdem", "baccarat", "videopoker", "war",
		"euchre", "hearts", "spades"]},
	{"ad": "EŞLEŞTİRME", "oyunlar": [
		"memory", "pairs", "match3", "triplematch", "onasama",
		"renkkacisi", "guzellucie", "cantazindani"]},
	{"ad": "MACERA", "oyunlar": [
		"dungeoncards", "rogueadv", "gizemyolu", "goktasiseferi",
		"golgehirsizi", "kusatilmiskale", "kuletirmanisi", "pirates"]},
	{"ad": "ARENA", "oyunlar": [
		"canavararenasi", "ccg", "enerjiustalari", "guardians",
		"asyukari", "casino", "scopa", "crazyeights"]},
]

## Bir oyunun yıldızı (0–3). Zafer yoksa 0.
static func yildiz(kayit: Object, oyun: String) -> int:
	if kayit == null:
		return 0
	var z := int(kayit.call("get_value", oyun + "_wins", 0))
	if z >= 10:
		return 3
	if z >= 3:
		return 2
	if z >= 1:
		return 1
	return 0


## Bölümün toplam yıldızı ve oynanmış oyun sayısı.
static func bolum_durum(kayit: Object, idx: int) -> Dictionary:
	if idx < 0 or idx >= BOLUMLER.size():
		return {"yildiz": 0, "azami": 0, "oynanan": 0, "oyun": 0}
	var liste: Array = BOLUMLER[idx]["oyunlar"]
	var y := 0
	var oynanan := 0
	for o in liste:
		var s := yildiz(kayit, str(o))
		y += s
		if s > 0:
			oynanan += 1
	return {"yildiz": y, "azami": liste.size() * 3,
		"oynanan": oynanan, "oyun": liste.size()}


## Bölüm açık mı? İlk bölüm her zaman açık; sonrası öncekinin %40'ını ister.
static func acik(kayit: Object, idx: int) -> bool:
	if idx <= 0:
		return true
	if idx >= BOLUMLER.size():
		return false
	var onceki := bolum_durum(kayit, idx - 1)
	var gerek := int(ceil(float(onceki["azami"]) * KILIT_ORANI))
	return int(onceki["yildiz"]) >= gerek


## Bir sonraki oynanacak oyun: açık bölümlerde yıldızı en düşük, henüz
## oynanmamış ilk oyun. "Sırada ne var" sorusunun tek cevabı.
static func siradaki(kayit: Object) -> String:
	for i in BOLUMLER.size():
		if not acik(kayit, i):
			continue
		for o in BOLUMLER[i]["oyunlar"]:
			if yildiz(kayit, str(o)) == 0:
				return str(o)
	return ""


## Toplam ilerleme: (yıldız, azami).
static func toplam(kayit: Object) -> Dictionary:
	var y := 0
	var a := 0
	for i in BOLUMLER.size():
		var d := bolum_durum(kayit, i)
		y += int(d["yildiz"])
		a += int(d["azami"])
	return {"yildiz": y, "azami": a}
